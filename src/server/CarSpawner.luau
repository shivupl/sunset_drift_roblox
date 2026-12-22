--!strict
-- One car per player. Owns choosing the car, building its rig (RigBuilder;
-- every client mounts the body itself, see client/CarBodies), seating, network ownership handoff, driverless simulation
-- (plugged in by VehicleSim), anchoring of settled cars, exit, and config
-- reload.
--
-- Players start on foot. The spawn menu (client) fires SpawnCar with a
-- catalog id; the server replaces the player's car with that one in their
-- bay slot and seats them in it. spawn.autoSpawnOnJoin brings back the old
-- parked-car-at-join behaviour.
--
-- Which car a respawn builds: the player's "CarId" attribute if the catalog
-- has it, else CarConfig.spawn.carId, else the catalog default. Changing the
-- attribute swaps an existing car (at once if parked, on getting out if
-- driving).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarConfig = require(Shared.CarConfig)
local ConfigLoader = require(Shared.ConfigLoader)
local Types = require(Shared.Types)
local VehicleRig = require(Shared.VehicleRig)
local ExitSpot = require(Shared.ExitSpot)
local RigBuilder = require(script.Parent.RigBuilder)
local Remotes = require(script.Parent.Remotes)

type Config = CarConfig.Config

-- Minimal interface the spawner needs from a sim (VehicleSim satisfies it).
export type Sim = {
	step: (self: Sim, input: Types.InputState, dt: number) -> Types.VehicleState,
	setConfig: (self: Sim, config: Config) -> (),
}
export type SimFactory = (model: Model, config: Config) -> Sim

type Entry = {
	model: Model,
	carId: string,
	config: Config, -- this car's handling: shared CarConfig + its rig + its tuning
	chassis: BasePart,
	seat: VehicleSeat,
	prompt: ProximityPrompt,
	owner: Player,
	driver: Player?,
	sim: Sim?,
	stillTime: number,
	slotX: number,
}

local CarSpawner = {}

-- Set by whoever needs to follow the driver (ScoreService). model is nil
-- when the player gets out.
CarSpawner.driverChanged = nil :: ((player: Player, model: Model?) -> ())?
-- Fired after a live CarConfig reload, so other services pick up the new
-- tunables without each of them listening to the remote.
CarSpawner.configChanged = nil :: ((config: Config) -> ())?

local cars: { [Player]: Entry } = {}
-- Cars kept anchored through a seating until the driver's client is
-- simulating them (GarageService's drive-out, see CarSpawner.seatOwner).
-- The value is the hold's token, so a stale timer cannot end a later hold.
local held: { [Model]: number } = {}
local holdCounter = 0
local slotOf: { [Player]: number } = {} -- each player keeps one bay slot for the session
local lastSpawnRequest: { [Player]: number } = {}
local spawning: { [Player]: boolean } = {}
local config: Config = ConfigLoader.current()
local simFactory: SimFactory? = nil
local remotes: Remotes.RemoteTable
local road: Model
local slotCounter = 0
local zeroInput = Types.newInput()

local FALL_CHECK_SECONDS = 1

local function s(m: number): number
	return m / config.units.metersPerStud
end

-- Forward declared: getting out can swap the car, which respawns it.
local spawnFor: (Player, CFrame?, ((Model) -> ())?) -> ()
local despawn: (Player) -> ()

local function carIdFor(player: Player): string
	local wanted = player:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	local fromConfig = config.spawn.carId
	local id = if type(wanted) == "string" and ConfigLoader.catalog().cars[wanted] then wanted else fromConfig
	return ConfigLoader.resolveCarId(id)
end

local function unseat(entry: Entry)
	local hum = entry.seat.Occupant
	if hum then
		hum.Sit = false
	end
	local weld = entry.seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
end

local function onOccupantChanged(entry: Entry)
	-- A replaced or removed car can still report its driver leaving, after
	-- the model is gone. Nothing to hand back then.
	if cars[entry.owner] ~= entry then
		return
	end
	local hum = entry.seat.Occupant
	if hum then
		local character = hum.Parent
		local player = if character then Players:GetPlayerFromCharacter(character) else nil
		if not player then
			unseat(entry)
			return
		end
		entry.driver = player
		entry.prompt.Enabled = false
		-- A held car (seatOwner with hold) stays anchored and the server's
		-- until letGo: nothing holds a free car up until the new driver's
		-- client runs its suspension.
		if not held[entry.model] then
			entry.chassis.Anchored = false
			entry.chassis:SetNetworkOwner(player)
		end
		-- The name too: a car spawned a moment ago may not have reached the
		-- client yet, and an instance that has not arrives as nil.
		remotes.DriveStart:FireClient(player, entry.model, entry.model.Name)
		if CarSpawner.driverChanged then
			CarSpawner.driverChanged(player, entry.model)
		end
	else
		local prev = entry.driver
		entry.driver = nil
		entry.prompt.Enabled = true
		entry.stillTime = 0
		-- Out of a held car before it was let go: it stays anchored, parked
		-- like any settled car, and the next seat un-anchors it as usual
		-- (without this the prompt's seat left it free but server-owned).
		held[entry.model] = nil
		if not entry.chassis.Anchored then
			entry.chassis:SetNetworkOwner(nil)
		end
		if prev then
			-- A car change asked for while driving happens now.
			if carIdFor(entry.owner) ~= entry.carId then
				task.delay(0.5, function()
					if cars[entry.owner] == entry and entry.driver == nil then
						despawn(entry.owner)
						spawnFor(entry.owner)
					end
				end)
			end
			if CarSpawner.driverChanged then
				CarSpawner.driverChanged(prev, nil)
			end
			remotes.DriveStop:FireClient(prev)
			local character = prev.Character
			if character then
				task.defer(function()
					local spot = ExitSpot.cframe(entry.model, config.spawn.exitGapM, config.spawn.exitLiftM, config.units.metersPerStud)
					if spot then
						character:PivotTo(spot)
					end
				end)
			end
		end
	end
end

local function carsFolder(): Folder
	local f = workspace:FindFirstChild("Cars")
	if f and f:IsA("Folder") then
		return f
	end
	local folder = Instance.new("Folder")
	folder.Name = "Cars"
	folder.Parent = workspace
	return folder
end

-- How far over the ground a car's pivot is put: a little high, to settle.
local function restLift(carConfig: Config): number
	return s(carConfig.body.bodySize[2] / 2 + config.spawn.spawnHeightM)
end

local function bayPose(slotX: number, carConfig: Config): CFrame
	local bay = road:GetAttribute("BayCFrame") :: CFrame
	return bay * CFrame.new(slotX, restLift(carConfig), 0)
end

-- The ground under a car, facing the way it faces, upright: where a car
-- that replaces it is put (the owner, 2026-12-11: "spawning a new car
-- should happen in place and not move you to the start of map"). nil when
-- there is no ground within spawn.swapRayM under it (it is falling off the
-- world) or it is held for the garage: the new car goes to the bay then.
local function groundPose(entry: Entry): CFrame?
	if held[entry.model] then
		return nil
	end
	local pivot = entry.model:GetPivot()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { carsFolder() }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local reach = s(config.spawn.swapRayM)
	local hit = workspace:Raycast(pivot.Position + Vector3.new(0, s(2), 0), Vector3.new(0, -reach, 0), params)
	if not hit then
		return nil
	end
	-- Its heading on the flat; a car standing on its nose or tail has none,
	-- so its roof's or floor's direction is used.
	local look = pivot.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.2 then
		look = pivot.UpVector * Vector3.new(1, 0, 1)
	end
	if look.Magnitude < 0.01 then
		return nil
	end
	return CFrame.lookAt(hit.Position, hit.Position + look.Unit)
end

-- Put the car back in its bay slot, upright, still. Keeps the driver seated;
-- the server briefly takes the assembly back so the move is authoritative.
local function repark(entry: Entry)
	local driver = entry.driver
	if not entry.chassis.Anchored then
		entry.chassis:SetNetworkOwner(nil)
	end
	entry.model:PivotTo(bayPose(entry.slotX, entry.config))
	entry.chassis.AssemblyLinearVelocity = Vector3.zero
	entry.chassis.AssemblyAngularVelocity = Vector3.zero
	entry.stillTime = 0
	if driver and not entry.chassis.Anchored then
		entry.chassis:SetNetworkOwner(driver)
	end
end

spawnFor = function(player: Player, at: CFrame?, beforeShown: ((Model) -> ())?)
	if cars[player] then
		return
	end
	local carId = carIdFor(player)
	local catalogEntry = ConfigLoader.entry(carId)
	local problems = VehicleRig.validate(carId, catalogEntry)
	if #problems > 0 then
		warn(`[Hajwala] car "{carId}" breaks the rig contract:\n  {table.concat(problems, "\n  ")}`)
		local fallback = ConfigLoader.resolveCarId(nil)
		if fallback == carId then
			return
		end
		carId = fallback
		catalogEntry = ConfigLoader.entry(carId)
	end
	local carConfig = ConfigLoader.forCar(carId)
	local model = RigBuilder.build(carConfig, catalogEntry, "Car_" .. player.Name)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute(VehicleRig.CAR_ID_ATTRIBUTE, carId)
	local handles = VehicleRig.handles(model)
	local chassis = handles.chassis
	local seat = handles.seat
	local prompt = handles.prompt

	local slot = slotOf[player]
	if not slot then
		slot = slotCounter % 10
		slotCounter += 1
		slotOf[player] = slot
	end
	local slotX = s(config.spawn.slotStartM) + slot * s(config.spawn.slotSpacingM)
	model:PivotTo(if at then at * CFrame.new(0, restLift(carConfig), 0) else bayPose(slotX, carConfig))
	if beforeShown then
		beforeShown(model)
	end
	model.Parent = carsFolder()

	local entry: Entry = {
		model = model,
		carId = carId,
		config = carConfig,
		chassis = chassis,
		seat = seat,
		prompt = prompt,
		owner = player,
		driver = nil,
		sim = if simFactory then simFactory(model, carConfig) else nil,
		stillTime = 0,
		slotX = slotX,
	}
	cars[player] = entry

	-- If the chassis ever gets destroyed (fell past FallenPartsDestroyHeight,
	-- deleted in Studio), give the player a fresh car.
	chassis:GetPropertyChangedSignal("Parent"):Connect(function()
		if chassis.Parent == nil and cars[player] == entry then
			cars[player] = nil
			entry.model:Destroy()
			if player.Parent then
				task.delay(0.5, spawnFor, player)
			end
		end
	end)

	-- With no sim the car stays anchored where it spawned; one held out of
	-- sight (`beforeShown`) stays held too.
	chassis.Anchored = entry.sim == nil or beforeShown ~= nil

	prompt.Triggered:Connect(function(who: Player)
		if entry.driver ~= nil then
			return
		end
		local character = who.Character
		local hum = if character then character:FindFirstChildOfClass("Humanoid") else nil
		if not hum or hum.Health <= 0 then
			return
		end
		chassis.Anchored = false
		seat:Sit(hum)
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		onOccupantChanged(entry)
	end)
end

despawn = function(player: Player)
	local entry = cars[player]
	if not entry then
		return
	end
	cars[player] = nil
	held[entry.model] = nil
	-- Taking a car away from under its driver: tell the scoring and the
	-- client the drive is over, the way getting out would.
	local driver = entry.driver
	entry.driver = nil
	if driver then
		if CarSpawner.driverChanged then
			CarSpawner.driverChanged(driver, nil)
		end
		remotes.DriveStop:FireClient(driver)
		local hum = entry.seat.Occupant
		if hum then
			hum.Sit = false
		end
	end
	entry.model:Destroy()
end

-- Seats a player in their car, waiting briefly for a character that is still
-- loading. Returns whether they ended up in the seat.
local function seatIn(entry: Entry, player: Player): boolean
	local character = player.Character
	local deadline = os.clock() + 10
	while not character and os.clock() < deadline and player.Parent do
		task.wait(0.1)
		character = player.Character
	end
	if not character then
		return false
	end
	local hum = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5) :: Humanoid?
	if not hum or not hum:IsA("Humanoid") or hum.Health <= 0 or cars[player] ~= entry then
		return false
	end
	-- Out of the old seat first, and wait until the humanoid has really left
	-- it: a Sit = false that lands after the new seat takes throws the
	-- player straight back out (seen swapping cruiser -> pickup, seated for
	-- 0.03 s then standing beside the car).
	if hum.SeatPart then
		hum.Sit = false
	end
	local clearBy = os.clock() + 1
	while (hum.SeatPart or hum:GetState() == Enum.HumanoidStateType.Seated) and os.clock() < clearBy do
		task.wait()
	end
	if not held[entry.model] then
		entry.chassis.Anchored = false
	end
	-- Then sit, and check it held; a late unseat gets another go.
	for _ = 1, 3 do
		if cars[player] ~= entry or hum.Health <= 0 or not entry.seat.Parent then
			return false
		end
		character:PivotTo(entry.seat.CFrame * CFrame.new(0, s(1.5), 0))
		entry.seat:Sit(hum)
		task.wait(0.3)
		if entry.seat.Occupant == hum then
			return true
		end
	end
	return entry.seat.Occupant == hum
end

-- The player's current car, if any (GarageService checks a parked car is
-- still this one).
function CarSpawner.carOf(player: Player): Model?
	local entry = cars[player]
	return if entry then entry.model else nil
end

-- Seats a player in their current car where it stands (GarageService's
-- drive-out), the way a spawn seats them. False if there is no car or the
-- seat did not hold.
--
-- hold: the car stays anchored (and the server's) through the seating,
-- until letGo. Un-anchored at the seat, a parked car fell freely until the
-- driver's client started its sim a network trip later: 20 to 75 ms, a
-- 0.02 to 0.29 m drop, and the first suspension step on that compression
-- threw it up to 4.6 m/s and onto its side (measured in Play, 2026-09-28).
function CarSpawner.seatOwner(player: Player, hold: boolean?): boolean
	local entry = cars[player]
	if not entry then
		return false
	end
	if hold then
		holdCounter += 1
		held[entry.model] = holdCounter
	end
	local ok = seatIn(entry, player)
	if not ok then
		held[entry.model] = nil
	end
	return ok
end

-- The current hold on this player's car, if any (its token).
function CarSpawner.holdToken(player: Player): number?
	local entry = cars[player]
	return if entry then held[entry.model] else nil
end

-- Ends a hold: the car is un-anchored and handed to its driver, as a seat
-- does. Returns "released", "none" (no hold, or token is not the current
-- one) or "waiting": the owner is not its driver yet (a "go" that raced
-- ahead of the seat), so the hold stays. `expire` (the server's timer)
-- ends a driverless hold instead: the car stays anchored and parked.
function CarSpawner.letGo(player: Player, token: number?, expire: boolean?): string
	local entry = cars[player]
	local current = if entry then held[entry.model] else nil
	if not entry or not current or (token and token ~= current) then
		return "none"
	end
	if entry.driver ~= player then
		if expire then
			held[entry.model] = nil
			return "none"
		end
		return "waiting"
	end
	held[entry.model] = nil
	entry.chassis.Anchored = false
	entry.chassis.AssemblyLinearVelocity = Vector3.zero
	entry.chassis.AssemblyAngularVelocity = Vector3.zero
	entry.chassis:SetNetworkOwner(player)
	return "released"
end

-- A borrowed car's time is up (Rentals): the car is taken away, from under
-- its driver if need be, and `backId` (a car the player owns) is set as
-- theirs again, unbuilt, so they stand on foot where it was.
-- The kit car wearing it goes first (`dropDriven`, set by KitCar): without
-- that the car of ours went and the kit car stayed under its driver, a
-- borrowed car kept for good (seen 2026-12-22 on the VIP pack's test drive).
CarSpawner.dropDriven = nil :: ((player: Player) -> ())?
function CarSpawner.takeBack(player: Player, backId: string?)
	local drop = CarSpawner.dropDriven
	if drop then
		drop(player)
	end
	despawn(player)
	if backId then
		player:SetAttribute(VehicleRig.CAR_ID_ATTRIBUTE, backId)
	end
end

-- The spawn menu's request: replace this player's car with catalog car
-- carId and put them in it. Everything from the client is checked: an id
-- the catalog does not have, a request while one is still building, or one
-- inside the cooldown is ignored.
-- Whether a player may drive a car (monetization, 2026-11-05: cars cost
-- cash; the server's init sets this to Economy.ownsCar). nil: every car.
CarSpawner.canDrive = nil :: ((player: Player, carId: string) -> boolean)?

-- The kit car as the car a player drives (server KitCar sets both; nil:
-- our own car is the one driven, as before).
--   spawnAt: where a new car of ours goes when the player drives something
--     that is not in `cars` (the kit car): the ground under it.
--   seatFirst: seats the player in what they drive in place of the car of
--     ours just built; true when it did.
--   bodyOnly: true when the car about to be built is only the body of the
--     car the player drives; `hide` is then given the new car before it is
--     parented, to hold it out of sight (the owner, 2026-12-15: "when i
--     switch cars ... it seems to spawn the non hajwala variant first and
--     then the other one").
CarSpawner.spawnAt = nil :: ((player: Player) -> CFrame?)?
CarSpawner.seatFirst = nil :: ((player: Player, ours: Model) -> boolean)?
CarSpawner.bodyOnly = nil :: ((player: Player) -> boolean)?
CarSpawner.hide = nil :: ((player: Player, ours: Model) -> ())?

-- True while a spawn for this player is still running (its kit car being
-- built takes 2 to 3 s; GarageService waits for it).
function CarSpawner.isSpawning(player: Player): boolean
	return spawning[player] == true
end

function CarSpawner.requestSpawn(player: Player, carId: any)
	if type(carId) ~= "string" or #carId > 64 or not ConfigLoader.catalog().cars[carId] then
		return
	end
	local can = CarSpawner.canDrive
	if can and not can(player, carId) then
		return
	end
	local now = os.clock()
	local last = lastSpawnRequest[player]
	if spawning[player] or (last and now - last < config.spawn.spawnCooldownSeconds) then
		return
	end
	lastSpawnRequest[player] = now
	spawning[player] = true
	-- The new car stands where the old one did (groundPose); with no car
	-- yet, in the bay.
	local old = cars[player]
	local elsewhere = CarSpawner.spawnAt
	local at = if elsewhere then elsewhere(player) else nil
	if not at and old then
		at = groundPose(old)
	end
	-- Remove the old car before setting the attribute, so the attribute
	-- watcher finds no car to swap and leaves this to us.
	despawn(player)
	player:SetAttribute(VehicleRig.CAR_ID_ATTRIBUTE, carId)
	local only = CarSpawner.bodyOnly
	local hide = CarSpawner.hide
	local hideIt = if hide and only and only(player)
		then function(model: Model)
			hide(player, model)
		end
		else nil
	local ok, err = pcall(function()
		spawnFor(player, at, hideIt)
	end)
	if not ok then
		warn(`[Hajwala] spawning "{carId}" for {player.Name} failed: {err}`)
	end
	local entry = cars[player]
	if entry then
		local first = CarSpawner.seatFirst
		if not (first and first(player, entry.model)) then
			seatIn(entry, player)
		end
	end
	spawning[player] = nil
end

local fallCheckTimer = 0
local function checkFallen(dt: number)
	fallCheckTimer += dt
	if fallCheckTimer < FALL_CHECK_SECONDS then
		return
	end
	fallCheckTimer = 0
	local surfaceY = (road:GetAttribute("SurfaceY") :: number) or 0
	for _, entry in cars do
		if entry.chassis.Position.Y < surfaceY - s(config.spawn.fallBelowM) then
			warn("[Hajwala] car fell off the world, re-parking:", entry.model.Name)
			repark(entry)
		end
	end
end

local function stepDriverless(dt: number)
	checkFallen(dt)
	for _, entry in cars do
		if entry.driver ~= nil or entry.sim == nil or entry.chassis.Anchored then
			continue
		end
		entry.sim:step(zeroInput, dt)
		if entry.chassis.AssemblyLinearVelocity.Magnitude < s(config.spawn.settleSpeedMps) then
			entry.stillTime += dt
			if entry.stillTime >= config.spawn.settleSeconds then
				entry.chassis.Anchored = true
			end
		else
			entry.stillTime = 0
		end
	end
end

function CarSpawner.setSimFactory(factory: SimFactory)
	simFactory = factory
end

-- newConfig is the shared CarConfig; each car gets its own merged copy.
-- Handling changes apply live. A change to a car's rig geometry or body
-- only shows on a fresh car, because those are built into the model.
function CarSpawner.setConfig(newConfig: Config)
	config = newConfig
	for _, entry in cars do
		entry.config = ConfigLoader.forCar(entry.carId)
		if entry.sim then
			entry.sim:setConfig(entry.config)
		end
	end
	if CarSpawner.configChanged then
		CarSpawner.configChanged(newConfig)
	end
end

function CarSpawner.start(startConfig: Config, startRoad: Model, startRemotes: Remotes.RemoteTable)
	config = startConfig
	road = startRoad
	remotes = startRemotes

	-- Every catalog entry is checked once at start, so a broken new car is
	-- reported in the output before anyone tries to drive it.
	for id, carEntry in ConfigLoader.catalog().cars do
		local problems = VehicleRig.validate(id, carEntry)
		if #problems > 0 then
			warn(`[Hajwala] car "{id}" breaks the rig contract:\n  {table.concat(problems, "\n  ")}`)
		end
	end

	local function watch(player: Player)
		player:GetAttributeChangedSignal(VehicleRig.CAR_ID_ATTRIBUTE):Connect(function()
			local entry = cars[player]
			if entry and entry.driver == nil and carIdFor(player) ~= entry.carId then
				despawn(player)
				spawnFor(player)
			end
		end)
		if config.spawn.autoSpawnOnJoin then
			spawnFor(player)
		end
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		despawn(player)
		slotOf[player] = nil
		lastSpawnRequest[player] = nil
		spawning[player] = nil
	end)
	for _, p in Players:GetPlayers() do
		task.spawn(watch, p)
	end

	RunService.PreSimulation:Connect(stepDriverless)

	remotes.SpawnCar.OnServerEvent:Connect(function(player: Player, carId: any)
		CarSpawner.requestSpawn(player, carId)
	end)

	remotes.ExitCar.OnServerEvent:Connect(function(player: Player)
		for _, entry in cars do
			if entry.driver == player then
				unseat(entry)
			end
		end
	end)

	remotes.ReloadConfig.OnServerEvent:Connect(function()
		local newConfig, err = ConfigLoader.reload()
		if err then
			warn("[Hajwala] config reload failed:", err)
		end
		CarSpawner.setConfig(newConfig)
	end)
end

return CarSpawner
