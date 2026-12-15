--!strict
-- The kit cars (branch drive-test, 2026-12-12): real old A-Chassis cars to
-- drive: one set to the owner's two recordings of the other game, and three
-- free hajwala uploads from the Creator Store as published (KitTune has the
-- owner's words and what is set). Without their models in ServerStorage
-- this does nothing and the top row has no KIT tab.
--
-- The drive menu's HAJWALA (the KIT tab, Z on a keyboard) asks for a kit
-- car: it is built under the road out of sight, then put where the car you
-- drive stands, at its speed, and you are seated in it; your own car waits
-- under the road and comes back where the kit car stands when you ask for
-- it (`switch`, KitTune.swap).
--
-- The car is the official kit, cloned whole and run by its own scripts,
-- sandboxed as Studio inserted them. What is ours:
--   * its numbers: KitTune, laid over the kit's Tune module and its tyre
--     script as attributes (`lay`; scripts/kit_patch.luau added the lines that read
--     them);
--   * its size: the kit's wheels moved to where the wheels of your own car
--     are, and made as big, and that car's collision box put on;
--   * its look: that car's body and wheels, copied onto it by client KitCar
--     (our bodies are built on each client);
--   * where it stands.
-- Our sim, HUD, camera, scoring and effects do not run on it: the client
-- only drives a car the server sends DriveStart for, and this one is not.
-- The dash and the camera are the kit's and Roblox's. This kit has no
-- phone buttons: it is driven from a keyboard.
--
-- Taken from the test of 2026-11-11 (branch achassis-test, scrapped unseen,
-- commit 6547322): how the kit is cloned, fitted and dressed. None of that
-- test's numbers.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarLook = require(Shared.CarLook)
local KitTune = require(Shared.KitTune)
local DriveChoices = require(Shared.DriveChoices)
local CarConfig = require(Shared.CarConfig)
local ConfigLoader = require(Shared.ConfigLoader)
local VehicleRig = require(Shared.VehicleRig)
local CarSpawner = require(script.Parent.CarSpawner)

local KitCar = {}

KitCar.REMOTE = "KitCar"
KitCar.CAR_NAME = "KitCar"
KitCar.LAB_ATTRIBUTE = "KitLab"
-- Asked by the client in place of a mode: out of the kit car, on foot.
KitCar.OUT = "out"
-- The part the drift score is read from (the box that stands where the
-- chassis of the car of ours does); a kit car without one: its seat.
KitCar.SCORE_PART = "TestBox"
-- Set by the server's init: a kit car's driver sat (`on`) or went.
KitCar.onDriving = nil :: ((player: Player, part: BasePart, on: boolean) -> ())?
-- The body's box and the kit's running gear never collide: the box is the
-- whole car's, wheels included.
local GROUP_BODY = "KitBody"
local GROUP_RUN = "KitRun"
-- With no car of ours to take a body from: a plain sedan's box, metres
-- (width, height, length) and its floor above the road.
local PLAIN_BOX_M = Vector3.new(1.9, 1.1, 4.9)
local PLAIN_FLOOR_M = 0.25
-- A wheel's size, metres, for a car of ours the catalog cannot answer for
-- (the kit's own are a 2.6 stud ball, 0.36 m in radius).
local WHEEL_WIDTH_M = 0.26
local WHEEL_RADIUS_M = 0.34

local cars: { [Player]: Model } = {}
-- Bumped by every request, so a build that a newer press has overtaken
-- stops where it is.
local asks: { [Player]: number } = {}
-- A kit car built and waiting out of sight (KitTune.swap): every part of
-- it that the kit let go (`loose`) is held again until it is swapped in.
-- `key`: what it was built from, so one built for other numbers or for
-- another car of ours is not used.
type Spare = { car: Model, seat: VehicleSeat, modeId: string, key: string, loose: { BasePart }, done: boolean }
local spares: { [Player]: Spare } = {}
-- Our own car, put away under the road while its owner drives the kit car
-- that stands in its place.
-- `inFrame`: its pivot in its frame on the road, read while it stood on
-- one (under the road there is no ground to measure it from: it came back
-- where it was left, 43 studs from the kit car, measured 2026-12-14).
local stashed: { [Player]: { model: Model, inFrame: CFrame? } } = {}

local function studs(m: number): number
	return m / CarConfig.units.metersPerStud
end

-- A mode's car model in ServerStorage, or nil with the reason.
local function kit(modeId: string): (Model?, string?)
	local mode = KitTune.modes[modeId]
	local name = if mode then mode.kit else "?"
	local root = ServerStorage:FindFirstChild(name)
	if not root then
		return nil, `no {name} in ServerStorage`
	end
	local car = if root:FindFirstChild("A-Chassis Tune") then root else root:FindFirstChildWhichIsA("Model")
	if not car or not car:IsA("Model") or not car:FindFirstChild("A-Chassis Tune") then
		return nil, `{name} holds no A-Chassis car`
	end
	if not car:FindFirstChild("DriveSeat") or not car:FindFirstChild("Wheels") or not car:FindFirstChild("Body") then
		return nil, `{name} is not a whole A-Chassis car`
	end
	return car, nil
end

-- Lays a table of KitTune over one of the kit's Tune modules, as
-- attributes on the module: the kit's copy in the place has a few lines at
-- its end that read them (a number, a string or a true/false under the
-- value's own name; a key of Controls as Controls_<Name>, by the KeyCode's
-- name). Attributes, not a module of ours, because the kit's scripts are
-- sandboxed as they were inserted and a sandboxed script may not require a
-- module that is not.
local function lay(module: Instance, values: { [string]: any })
	for key, value in values do
		if key == "Controls" and type(value) == "table" then
			for name, code in value do
				module:SetAttribute("Controls_" .. name, if type(code) == "string" then code else (code :: EnumItem).Name)
			end
		elseif type(value) == "number" or type(value) == "string" or type(value) == "boolean" then
			module:SetAttribute(key, value)
		else
			warn(`[KitCar] {key} is not a value an attribute can carry; left as the kit has it`)
		end
	end
end

-- A car's frame on the road: between the axles, at the ground, -Z ahead.
-- From the wheels' centres and their radius.
local function frameOf(front: Vector3, rear: Vector3, radius: number, up: Vector3): CFrame
	local mid = (front + rear) / 2 - up * radius
	return CFrame.lookAt(mid, mid + (front - rear), up)
end

local function kitFrame(car: Model): CFrame
	local f, r, nf, nr, radius = Vector3.zero, Vector3.zero, 0, 0, 1
	for _, w in (car:FindFirstChild("Wheels") :: Instance):GetChildren() do
		if w:IsA("BasePart") then
			radius = w.Size.Y / 2
			if string.sub(w.Name, 1, 1) == "F" then
				f += w.Position
				nf += 1
			else
				r += w.Position
				nr += 1
			end
		end
	end
	return frameOf(f / math.max(nf, 1), r / math.max(nr, 1), radius, Vector3.yAxis)
end

-- The ground under a point, looking past cars and characters.
local function groundUnder(at: Vector3, ignore: { Instance }): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(at + Vector3.new(0, studs(3), 0), Vector3.new(0, -studs(30), 0), params)
	return if hit then hit.Position else nil
end

-- Everything a ray for the road must look past: every car of ours, every
-- kit car, every character.
local function notRoad(): { Instance }
	local ignore: { Instance } = {}
	local folder = workspace:FindFirstChild("Cars")
	if folder then
		table.insert(ignore, folder)
	end
	for _, car in cars do
		table.insert(ignore, car)
	end
	for _, spare in spares do
		table.insert(ignore, spare.car)
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(ignore, p.Character)
		end
	end
	return ignore
end

-- Where the test car goes, and the car of ours to dress it as (if any):
-- ahead of that car along its nose, or ahead of the player on foot.
-- `ahead`: metres ahead of it (0: where it stands).
local function place(player: Player, ahead: number): (CFrame?, Model?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local ours = CarSpawner.carOf(player)
	local kitCar = cars[player]
	local kitSeat = kitCar and kitCar:FindFirstChild("DriveSeat")
	local from: CFrame
	if kitSeat and kitSeat:IsA("BasePart") then
		-- Switching from one kit car to the next: where that one stands.
		from = kitSeat.CFrame
	elseif ours and ours.PrimaryPart then
		from = ours.PrimaryPart.CFrame
		-- A car of ours built held under the road (CarSpawner.hide): where
		-- it was to stand, over it.
		local held = stashed[player]
		if held and held.model == ours then
			from += Vector3.new(0, studs(KitTune.swap.underM), 0)
		end
	elseif root and root:IsA("BasePart") then
		from = root.CFrame
	else
		return nil, nil
	end
	local look = from.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.1 then
		look = -Vector3.zAxis
	end
	look = look.Unit
	local at = from.Position + look * (if kitSeat then 0 else studs(ahead))
	local ground = groundUnder(at, notRoad())
	if not ground then
		return nil, ours
	end
	return CFrame.lookAt(ground, ground + look), ours
end

-- One of our cars as the test car needs it: its frame on the road (the same
-- way the kit's is measured), where its wheels are, how big they are, and
-- its collision box.
type Shape = { frame: CFrame, stand: CFrame, hubs: { [string]: Vector3 }, radius: number, width: number, chassis: BasePart }

local function shapeOf(ours: Model): Shape?
	local chassis = ours.PrimaryPart
	local rig = ours:FindFirstChild(VehicleRig.RIG)
	if not chassis or not rig then
		return nil
	end
	local hubs: { [string]: Vector3 } = {}
	local f, r, nf, nr = Vector3.zero, Vector3.zero, 0, 0
	for _, w in VehicleRig.WHEELS do
		local hub = rig:FindFirstChild(VehicleRig.hubName(w.name))
		if hub and hub:IsA("BasePart") then
			hubs[w.name] = hub.Position
			if w.front then
				f += hub.Position
				nf += 1
			else
				r += hub.Position
				nr += 1
			end
		end
	end
	if nf == 0 or nr == 0 then
		return nil
	end
	f /= nf
	r /= nr
	local mid = (f + r) / 2
	-- Past the driver too: with only the car left out, the ray stopped on
	-- the character sitting in it (3.06 studs up on the Kamri), the box was
	-- put that much too low, and the kit car stood on its box with its
	-- wheels in the air (2026-12-12).
	-- A car of ours waiting under the road has no ground under it: the
	-- road it stood on, from how it was put away. (Without this a kit car
	-- built again from the TUNE panel got no box and no look of ours: a
	-- bare chassis, the owner saw it 2026-12-14.)
	local ground: Vector3? = nil
	for _, was in stashed do
		if was.model == ours and was.inFrame then
			ground = (ours:GetPivot() * was.inFrame:Inverse()).Position
		end
	end
	ground = ground or groundUnder(mid, notRoad())
	if not ground then
		return nil
	end
	-- The wheel's size from the catalog, not from how high the hubs stand:
	-- on the server a hub stays where the rig was built (the driver's client
	-- moves it with the springs), which read 0.26 m on the Krown Vik.
	local radius, width = studs(WHEEL_RADIUS_M), studs(WHEEL_WIDTH_M)
	local id = ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	local entry = if type(id) == "string" then ConfigLoader.catalog().cars[id] else nil
	if entry then
		local k = VehicleRig.scaleOf(entry)
		radius = studs(entry.rig.wheelRadiusM * k)
		width = studs(entry.rig.wheelWidthM * k)
	end
	local at = Vector3.new(mid.X, ground.Y, mid.Z)
	-- The road under our car as it stands at rest, whatever it is doing
	-- now: the body is drawn on the kit car from this. From the road under
	-- it this instant (`frame`), a car still dropping onto its springs
	-- after spawning, or in the air, gave a body that much too high over
	-- the wheels (the owner's picture, 2026-12-15: both wheels hanging
	-- under their arches; measured that day: dressed 4.18 studs over the
	-- road where the Kamri stands 3.58).
	local cfg = ConfigLoader.forCar(if type(id) == "string" then id else nil)
	local standAt = Vector3.new(mid.X, chassis.Position.Y - studs(VehicleRig.restHeightM(cfg)), mid.Z)
	return {
		frame = CFrame.lookAt(at, at + (f - r) * Vector3.new(1, 0, 1)),
		stand = CFrame.lookAt(standAt, standAt + (f - r) * Vector3.new(1, 0, 1)),
		hubs = hubs,
		radius = radius,
		width = width,
		chassis = chassis,
	}
end

-- Makes the kit's wheels ours: moved along and across to where our wheels
-- are, and (`resize`) made as big. Before the car is put on the road, in the kit's own
-- place: a wheel keeps its height on the kit (its arms and spring go with
-- it), so a bigger wheel lifts the whole car rather than sinking its body.
local function fitWheels(car: Model, shape: Shape, resize: boolean)
	local at = kitFrame(car)
	for _, w in (car:FindFirstChild("Wheels") :: Instance):GetChildren() do
		local hubAt = shape.hubs[w.Name]
		if w:IsA("BasePart") and hubAt then
			local rel = shape.frame:PointToObjectSpace(hubAt)
			local target = at:PointToWorldSpace(Vector3.new(rel.X, 0, rel.Z))
			local delta = Vector3.new(target.X - w.Position.X, 0, target.Z - w.Position.Z)
			if resize then
				-- The old kit's wheel is a ball, which has one size.
				w.Size = if w:IsA("Part") and w.Shape == Enum.PartType.Ball
					then Vector3.one * shape.radius * 2
					else Vector3.new(shape.width, shape.radius * 2, shape.radius * 2)
			end
			w.CFrame += delta
			for _, d in w:GetDescendants() do
				if d:IsA("BasePart") then
					d.CFrame += delta
				end
			end
		end
	end
end

-- Grows the kit by k where it stands in its own place, before it builds
-- itself: each wheel k times as far from the middle of the car (along and
-- across) and k times as big, standing on the same ground; whatever a
-- wheel carries (its rim's pieces) grows round it. The kit then builds its
-- arms, springs and weight from where the wheels are (KitTune.kitScale).
local function growWheels(car: Model, k: number)
	local at = kitFrame(car)
	for _, w in (car:FindFirstChild("Wheels") :: Instance):GetChildren() do
		if not w:IsA("BasePart") then
			continue
		end
		local rel = at:PointToObjectSpace(w.Position)
		local target = at:PointToWorldSpace(rel * k)
		local from = w.Position
		for _, d in w:GetDescendants() do
			if d:IsA("BasePart") then
				d.Size *= k
				d.CFrame = d.CFrame.Rotation + (target + (d.Position - from) * k)
			elseif d:IsA("Attachment") then
				d.Position *= k
			end
		end
		w.Size *= k
		w.CFrame = w.CFrame.Rotation + target
	end
end

-- Puts our collision box on the car where it now stands (or a plain box),
-- and says how the two cars line up. The look is the client's (our bodies
-- are built on each client, so the server has none to copy): the attributes
-- tell client KitCar which car to copy and where each piece goes.
local function fitBox(car: Model, pose: CFrame, ours: Model?, shape: Shape?)
	local body = car:FindFirstChild("Body") :: Instance
	local seat = car:FindFirstChild("DriveSeat") :: BasePart
	local box = Instance.new("Part")
	box.Name = KitCar.SCORE_PART
	box.Transparency = 1
	box.Anchored = true
	box.CastShadow = false
	box.TopSurface = Enum.SurfaceType.Smooth
	box.BottomSurface = Enum.SurfaceType.Smooth
	box.CollisionGroup = GROUP_BODY
	-- Slides along a wall or a fence, as our own chassis does.
	box.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0.3, 0.05)
	if ours and shape then
		box.Size = shape.chassis.Size
		box.CFrame = pose * shape.stand:ToObjectSpace(shape.chassis.CFrame)
		car:SetAttribute("DressFrom", ours.Name)
		car:SetAttribute("OursFrameInChassis", shape.chassis.CFrame:ToObjectSpace(shape.stand))
		car:SetAttribute("FrameInSeat", seat.CFrame:ToObjectSpace(pose))
	else
		local size = PLAIN_BOX_M
		box.Size = Vector3.new(studs(size.X), studs(size.Y), studs(size.Z))
		box.CFrame = pose * CFrame.new(0, studs(PLAIN_FLOOR_M) + box.Size.Y / 2, 0)
		box.Transparency = 0.4
		box.Color = Color3.fromRGB(200, 200, 205)
	end
	box.Parent = body
end

-- Numbers to try without stopping Play: the player's attribute KitLab, JSON
-- like {"tune":{"MinSteer":30},"tires":{"RMaxFriction":1.5},"wheels":{"rear":0.14}}, laid over
-- KitTune for the next kit car built. "" is none.
-- The TUNE panel's numbers (KitTune.sliders), kept per player while they
-- stay in one kit car: laid over the lab's, which are laid over the mode's.
local sliders: { [Player]: { rear: number?, front: number?, grip: number? }? } = {}

local function slid(player: Player, tune: { [string]: any }, tires: { [string]: any }): { [string]: any }
	local mine = sliders[player]
	if mine then
		if mine.rear then
			tires.RMaxFriction = mine.rear
		end
		if mine.front then
			tune.WeightDist = mine.front
		end
		-- The drive menu's CATCH, its `front` (KitTune.catch).
		if mine.grip then
			tires.FMaxFriction = mine.grip
		end
	end
	return tune
end

-- What the client sent for the panel, kept to the panel's own ranges.
local function sliderValues(given: any): { rear: number?, front: number?, grip: number? }?
	if type(given) ~= "table" then
		return nil
	end
	local out: { rear: number?, front: number?, grip: number? } = {}
	if type(given.grip) == "number" and given.grip == given.grip then
		out.grip = math.clamp(given.grip, KitTune.catch.gripMin, KitTune.catch.gripMax)
	end
	for _, item in KitTune.sliders.items do
		local v = given[item.key]
		if type(v) == "number" and v == v then
			local kept = math.clamp(v, item.min, item.max)
			if item.key == "rear" then
				out.rear = kept
			elseif item.key == "front" then
				out.front = kept
			end
		end
	end
	return out
end

local function lab(player: Player): ({ [string]: any }, { [string]: any }, { [string]: any })
	local raw = player:GetAttribute(KitCar.LAB_ATTRIBUTE)
	if type(raw) ~= "string" or raw == "" then
		local tires = {}
		return slid(player, {}, tires), tires, {}
	end
	local ok, parsed = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(parsed) ~= "table" then
		warn(`[KitCar] {KitCar.LAB_ATTRIBUTE} is not JSON; ignored`)
		local tires = {}
		return slid(player, {}, tires), tires, {}
	end
	local tune = if type(parsed.tune) == "table" then parsed.tune else {}
	local tires = if type(parsed.tires) == "table" then parsed.tires else {}
	local wheels = if type(parsed.wheels) == "table" then parsed.wheels else {}
	return slid(player, tune, tires), tires, wheels
end

-- A car with no grip plugin (the store sedan) drives on its wheels' own
-- Roblox friction, the same whether a wheel grips or spins. A mode's
-- `wheels` sets it, front and rear, at a weight that makes the number
-- literal; `"wheels":{"rear":0.14}` in KitLab is laid over it. After the
-- kit has built itself, which is when its wheels have their last say.
-- The front tyres' road smoke off (KitTune.frontRoadSmoke): the kit finds a
-- wheel's "Smoke_road" emitter by name each step and skips a missing one,
-- so taking the emitter away is all it needs. The kit makes a wheel's
-- SmokePart itself, a moment after the car is built.
local function quietFrontSmoke(car: Model)
	local wheels = car:FindFirstChild("Wheels")
	if not wheels then
		return
	end
	for _, wheel in wheels:GetChildren() do
		if string.sub(wheel.Name, 1, 1) ~= "F" then
			continue
		end
		task.spawn(function()
			local smokePart = wheel:WaitForChild("SmokePart", 15)
			local smoke = smokePart and smokePart:WaitForChild("Smoke_road", 5)
			if smoke then
				smoke:Destroy()
			end
		end)
	end
end

-- A grown kit turns harder for the same tyre forces: its wheels are k times
-- as far from its middle, so they turn it with k times the leverage. The
-- weight the kit turns is its weight block (made by the kit when it builds
-- itself) and what hangs at the wheels, which went k times further out
-- with them (k squared the resistance). The block is made longer and wider
-- at the same weight until the whole car resists turning k times as much
-- as the kit's own did, so the same tyre forces turn it at the same rate.
-- Measured 2026-12-13 on 1.6 Big Kit at 1.2: the block 1.077 times as long
-- and wide (TUNING.md "The kit and our cars' size").
local function widenWeight(car: Model, k: number)
	local brick = car:FindFirstChild("#Weight", true)
	local seat = car:FindFirstChild("DriveSeat")
	if not brick or not brick:IsA("BasePart") or not seat or not seat:IsA("BasePart") then
		return
	end
	local com = seat.AssemblyCenterOfMass
	local rest = 0
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") and not d.Massless and d ~= brick then
			local r = d.Position - com
			rest += d.Mass * (r.X * r.X + r.Z * r.Z) + d.Mass / 12 * (d.Size.X ^ 2 + d.Size.Z ^ 2)
		end
	end
	local own = brick.Mass / 12 * (brick.Size.X ^ 2 + brick.Size.Z ^ 2)
	if own <= 0 then
		return
	end
	-- k * (own + rest / k^2) is wanted of s2 * own + rest.
	local s2 = k - rest / own * (1 - 1 / k)
	if s2 <= 1 then
		return
	end
	local s = math.sqrt(s2)
	local was = brick.CurrentPhysicalProperties
	brick.Size = Vector3.new(brick.Size.X * s, brick.Size.Y, brick.Size.Z * s)
	brick.CustomPhysicalProperties =
		PhysicalProperties.new(was.Density / s2, was.Friction, was.Elasticity, was.FrictionWeight, was.ElasticityWeight)
end

-- A mode's swingShare: the whole car made `share` times as hard to swing
-- round (about the upright axis through its centre of mass), by the weight
-- block alone: shorter and narrower at the same weight, in the same place,
-- so the weight on each wheel is what it was. Returns before and after for
-- the report line.
local function swingWeight(car: Model, share: number): (number, number)
	local brick = car:FindFirstChild("#Weight", true)
	local seat = car:FindFirstChild("DriveSeat")
	if not brick or not brick:IsA("BasePart") or not seat or not seat:IsA("BasePart") then
		return 0, 0
	end
	local com = seat.AssemblyCenterOfMass
	local rest = 0
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") and not d.Massless and d ~= brick then
			local r = d.Position - com
			rest += d.Mass * (r.X * r.X + r.Z * r.Z) + d.Mass / 12 * (d.Size.X ^ 2 + d.Size.Z ^ 2)
		end
	end
	local own = brick.Mass / 12 * (brick.Size.X ^ 2 + brick.Size.Z ^ 2)
	if own <= 0 then
		return 0, 0
	end
	-- share * (own + rest) is wanted of s2 * own + rest. The block cannot
	-- give back more than itself: floored at a tenth of its size.
	local s2 = math.max(share - (1 - share) * rest / own, 0.01)
	local s = math.sqrt(s2)
	local was = brick.CurrentPhysicalProperties
	brick.Size = Vector3.new(brick.Size.X * s, brick.Size.Y, brick.Size.Z * s)
	brick.CustomPhysicalProperties =
		PhysicalProperties.new(was.Density / s2, was.Friction, was.Elasticity, was.FrictionWeight, was.ElasticityWeight)
	return own + rest, s2 * own + rest
end

local function gripWheels(player: Player, car: Model, modeId: string)
	local mode = KitTune.modes[modeId]
	local grip = mode and mode.wheels
	local wheels = car:FindFirstChild("Wheels")
	if not grip or not wheels then
		return
	end
	local _, _, labWheels = lab(player)
	local front = if type(labWheels.front) == "number" then labWheels.front else grip.front
	local rear = if type(labWheels.rear) == "number" then labWheels.rear else grip.rear
	for _, w in wheels:GetChildren() do
		if w:IsA("BasePart") then
			local was = w.CustomPhysicalProperties or PhysicalProperties.new(w.Material)
			local friction = if string.sub(w.Name, 1, 1) == "F" then front else rear
			w.CustomPhysicalProperties =
				PhysicalProperties.new(was.Density, friction, was.Elasticity, grip.weight, was.ElasticityWeight)
		end
	end
end

local function build(player: Player, modeId: string, pose: CFrame, ours: Model?): (Model?, string?)
	local source, why = kit(modeId)
	if not source then
		return nil, why
	end
	local mode = KitTune.modes[modeId]
	local car = source:Clone()
	car.Name = KitCar.CAR_NAME
	-- Sent to a client whole or not at all: the kit's client scripts read
	-- car.DriveSeat the moment its interface arrives, and a store car's
	-- 1,200 instances were still streaming in then ("DriveSeat is not a
	-- valid member", and no dash or controls; 2026-12-12).
	car.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	car:SetAttribute("KitMode", modeId)
	-- Roblox's own speed bar for a seat ("Speed", a number and a yellow to
	-- red bar over our odometer) off, as on our own cars (RigBuilder): the
	-- 1.6 kit ships its DriveSeat with it on (the owner, 2026-12-16: "this
	-- speed thing sometimes randomly appears ... over the odometer").
	for _, d in car:GetDescendants() do
		if d:IsA("VehicleSeat") then
			d.HeadsUpDisplay = false
		end
	end
	local tune = car:FindFirstChild("A-Chassis Tune") :: Instance
	local plugins = tune:FindFirstChild("Plugins")
	local tireTune: Instance? = plugins
	local tiresAt = mode.tiresAt
	if tiresAt then
		for _, name in tiresAt do
			tireTune = tireTune and tireTune:FindFirstChild(name)
		end
	else
		tireTune = nil
	end
	local labTune, labTires = lab(player)
	-- A stock car (mode.stock) is the kit as it ships: nothing laid on its
	-- tune or tyres, its own body colliding, its wheels where and as big
	-- as the kit has them, no box and no look of ours (the owner,
	-- 2026-12-12: "use a car that has this chassis in it and work on it
	-- through that first"). Only placed, and anchored for the kit to
	-- build itself as it does anywhere.
	local stock = mode.stock == true
	-- `bare` is the same car physically (body, wheels, box) with a tune
	-- laid on it: the stock car with numbers changed one at a time.
	local bare = stock or mode.bare == true
	-- Not a drive number, so the stock cars get it too (KitTune.tiresCommon:
	-- the tyre-slip buzz off).
	if tireTune then
		lay(tireTune, KitTune.tiresCommon)
	end
	if not stock and KitTune.ignitionKey == false then
		for _, d in tune:GetDescendants() do
			if d.Name == "Ignition" and d:IsA("LocalScript") then
				d.Enabled = false
			end
		end
	end
	if not stock then
		for _, name in mode.dropPlugins do
			local plugin = plugins and plugins:FindFirstChild(name)
			if plugin then
				plugin:Destroy()
			end
		end
		if tireTune then
			lay(tireTune, mode.tires)
			lay(tireTune, labTires)
		end
		lay(tune, KitTune.common)
		lay(tune, mode.tune)
		lay(tune, labTune)
		-- A grown kit: its lengths and wheel torques grow with it.
		local k = mode.kitScale
		if k then
			local sized: { [string]: any } = {}
			for key, kits in KitTune.sizeNumbers16 do
				local base = labTune[key] or mode.tune[key] or (KitTune.common :: any)[key] or kits
				if type(base) == "number" then
					sized[key] = base * k
				end
			end
			lay(tune, sized)
			growWheels(car, k)
		end
	end
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			if not bare then
				d.CollisionGroup = GROUP_RUN
			end
		end
	end
	local shape = if ours and not bare then shapeOf(ours) else nil
	if shape then
		-- A mode's gearing is set on the kit's own wheel: on a wheel of
		-- another size the final drive goes with it, so the dash reads
		-- the same rpm at the same road speed.
		local kitWheel = (car:FindFirstChild("Wheels") :: Instance):FindFirstChildWhichIsA("BasePart")
		local final = labTune.FinalDrive or mode.tune.FinalDrive
		if mode.fitWheelSize and kitWheel and type(final) == "number" then
			tune:SetAttribute("FinalDrive", final * shape.radius * 2 / kitWheel.Size.Y)
		end
		fitWheels(car, shape, mode.fitWheelSize)
	end
	car:PivotTo(pose * kitFrame(car):ToObjectSpace(car:GetPivot()))
	if not bare then
		fitBox(car, pose, ours, shape)
	else
		-- The official kits ship with no body to see (six invisible
		-- markers; a seat on four wheels), so a stock car still gets our
		-- car's look from the client: copies that weigh nothing and touch
		-- nothing. No box, and the wheels are not moved or resized, so the
		-- look's wheels sit where the kit's are, not where ours were.
		local look = if ours then shapeOf(ours) else nil
		local seat = car:FindFirstChild("DriveSeat")
		if ours and look and seat and seat:IsA("BasePart") then
			car:SetAttribute("DressFrom", ours.Name)
			car:SetAttribute("OursFrameInChassis", look.chassis.CFrame:ToObjectSpace(look.stand))
			car:SetAttribute("FrameInSeat", seat.CFrame:ToObjectSpace(pose))
			-- Where our car's driver sits, on this car (KitTune.driverSeat):
			-- the top of our seat, kept where it is in the body the client
			-- draws (at real size for a trueSizeLook mode).
			local rig = ours:FindFirstChild(VehicleRig.RIG)
			local ourSeat = rig and rig:FindFirstChild(VehicleRig.SEAT)
			if KitTune.driverSeat and ourSeat and ourSeat:IsA("BasePart") then
				local k = 1
				local id = ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
				local entry = if type(id) == "string" then ConfigLoader.catalog().cars[id] else nil
				if mode.trueSizeLook and entry then
					k = 1 / VehicleRig.scaleOf(entry)
				end
				local top = ourSeat.CFrame * Vector3.new(0, ourSeat.Size.Y / 2, 0)
				local inOurs = look.stand:PointToObjectSpace(top) * k
				car:SetAttribute("DriverInSeat", seat.CFrame:PointToObjectSpace(pose * inOurs))
			end
		end
	end
	return car, nil
end

local function remove(player: Player)
	local car = cars[player]
	cars[player] = nil
	if car then
		car:Destroy()
	end
end

-- Out of whatever seat the player is in, the way our own exit does it (the
-- weld goes, and the seat's own handlers do the rest).
local function unseat(player: Player)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	local weld = seat and seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
end

-- A waiting car that will not be used.
local function drop(player: Player)
	local spare = spares[player]
	spares[player] = nil
	if spare then
		spare.car:Destroy()
	end
end

-- What a waiting car was built from: the mode, the car of ours it wears,
-- the panel's numbers and the lab's.
local function keyOf(player: Player, modeId: string, ours: Model?): string
	-- The car of ours by what it is and how it looks, not by its name (every
	-- car a player has is named the same): a kit car kept through a garage
	-- visit is used again only while both are as they were (its wheels and
	-- box are fitted to that car, and each client's copy of the body was
	-- made from that look).
	local carId = if ours then ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) else nil
	local look = if ours then ours:GetAttribute(CarLook.ATTRIBUTE) else nil
	return table.concat({
		modeId,
		if ours then ours:GetFullName() else "",
		tostring(carId or ""),
		tostring(look or ""),
		HttpService:JSONEncode(sliders[player] or {}),
		tostring(player:GetAttribute(KitCar.LAB_ATTRIBUTE) or ""),
	}, "|")
end

-- Until the driver has really left a seat (a seat taken before that threw
-- them straight back out: CarSpawner's seatIn).
local function clearOfSeat(hum: Humanoid)
	local by = os.clock() + KitTune.swap.clearS
	while (hum.SeatPart or hum:GetState() == Enum.HumanoidStateType.Seated) and os.clock() < by do
		task.wait()
	end
end

-- Builds a kit car under the road where the player's car stands, and holds
-- it there, ready: nothing of it is seen, and the player drives on in the
-- car they have. Yields until it is ready; nil if it could not be built.
local function prepare(player: Player, modeId: string): Spare?
	local pose, ours = place(player, 0)
	if not pose then
		warn("[KitCar] nowhere to put the kit car (no ground under the car)")
		return nil
	end
	drop(player)
	local key = keyOf(player, modeId, ours)
	local car, why = build(player, modeId, pose - Vector3.new(0, studs(KitTune.swap.underM), 0), ours)
	if not car then
		warn(`[KitCar] {why}`)
		return nil
	end
	-- The kit builds itself and unanchors the car as its last step (it was
	-- anchored in `build`), then wires its seat up.
	local seat = car:FindFirstChild("DriveSeat") :: VehicleSeat
	-- Shut until it is swapped in: a driver standing where the car appears
	-- sat on touch at once, before the kit had wired its seat, and got no
	-- dash and no controls (2026-12-12).
	seat.Disabled = true
	-- The driver sits where our car's driver does, not in the kit's middle
	-- (KitTune.driverSeat). The kit sets the weld itself as it appears (its
	-- lean back, and the character made weightless, so the drive is the
	-- same wherever they sit): ours goes on after, keeping the lean.
	local driverAt = car:GetAttribute("DriverInSeat")
	if typeof(driverAt) == "Vector3" then
		seat.ChildAdded:Connect(function(child)
			if child.Name == "SeatWeld" and child:IsA("Weld") then
				task.wait()
				if child.Parent == seat then
					child.C0 = child.C0.Rotation + driverAt
				end
			end
		end)
	end
	local spare: Spare = { car = car, seat = seat, modeId = modeId, key = key, loose = {}, done = false }
	spares[player] = spare
	-- Held again the moment the kit lets it go (it would fall from under
	-- the road).
	local function hold()
		if #spare.loose > 0 or seat.Anchored then
			return
		end
		for _, d in car:GetDescendants() do
			if d:IsA("BasePart") and not d.Anchored then
				d.Anchored = true
				table.insert(spare.loose, d)
			end
		end
	end
	local let = seat:GetPropertyChangedSignal("Anchored"):Connect(hold)
	car.Parent = workspace
	local deadline = os.clock() + 15
	while seat.Parent and #spare.loose == 0 and os.clock() < deadline do
		task.wait(0.1)
		hold()
	end
	let:Disconnect()
	if not seat.Parent or #spare.loose == 0 then
		warn("[KitCar] the kit car never finished building itself")
		if spares[player] == spare then
			drop(player)
		else
			car:Destroy()
		end
		return nil
	end
	task.wait(KitTune.seatWaitS)
	gripWheels(player, car, modeId)
	local grown = KitTune.modes[modeId].kitScale
	if grown then
		widenWeight(car, grown)
	end
	local share = KitTune.modes[modeId].swingShare
	if share and share ~= 1 then
		local before, after = swingWeight(car, share)
		print(string.format("[KitCar] swing weight %.0f -> %.0f (share %.2f)", before, after, share))
	end
	if not (KitTune.frontRoadSmoke or KitTune.modes[modeId].frontRoadSmoke) then
		quietFrontSmoke(car)
	end
	spare.done = true
	return if car.Parent then spare else nil
end

-- Our own car back from under the road, standing at `pose` (nil: straight
-- up from where it is), still held: a seat lets it go.
local function unstash(player: Player, pose: CFrame?)
	local was = stashed[player]
	stashed[player] = nil
	local ours = was and was.model
	if not was or not ours or not ours.Parent then
		return
	end
	if pose and was.inFrame then
		ours:PivotTo(pose * was.inFrame)
	else
		ours:PivotTo(ours:GetPivot() + Vector3.new(0, studs(KitTune.swap.underM), 0))
	end
end

-- A kit car's seat as it is taken: the prompt to get back in after an
-- EXIT, and the drift score told who drives.
local function wire(player: Player, car: Model, seat: VehicleSeat)
	local scored = car:FindFirstChild(KitCar.SCORE_PART, true)
	local part: BasePart = if scored and scored:IsA("BasePart") then scored else seat
	-- Back in after an EXIT: its driver alone, by the prompt (the seat is
	-- shut while it is empty, so nobody sits by walking into it).
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "KitEnter"
	prompt.ActionText = KitTune.exit.promptText
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.MaxActivationDistance = studs(KitTune.exit.promptM)
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.Enabled = false
	prompt.Parent = seat
	prompt.Triggered:Connect(function(who: Player)
		local c = who.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if who ~= player or cars[player] ~= car or not h or h.Health <= 0 or h.SeatPart or seat.Occupant then
			return
		end
		seat.Disabled = false
		seat:Sit(h)
	end)
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occupant = seat.Occupant
		local who = if occupant and occupant.Parent then Players:GetPlayerFromCharacter(occupant.Parent) else nil
		if cars[player] == car then
			seat.Disabled = occupant == nil
			prompt.Enabled = occupant == nil
		end
		if who == player and KitCar.onDriving then
			KitCar.onDriving(player, part, true)
		elseif KitCar.onDriving then
			KitCar.onDriving(player, part, false)
		end
	end)
	car.Destroying:Connect(function()
		if KitCar.onDriving then
			KitCar.onDriving(player, part, false)
		end
	end)
end

-- The player's ask: a mode's id for that kit car, "" for their own car back.
-- The kit car is built out of sight and put where the car they drive
-- stands, at its speed, and that car is taken away in the same step (the
-- owner, 2026-12-14: "make the transfer of cars more seemless/quick so the
-- user doesnt notice its a different car kind of"; it was built 9 m ahead
-- while the driver stood beside their car).
local function switch(player: Player, modeId: string)
	local ask = (asks[player] or 0) + 1
	asks[player] = ask
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if modeId == "" then
		drop(player)
		local kitCar = cars[player]
		if kitCar then
			local pose = place(player, 0)
			local seat = kitCar:FindFirstChild("DriveSeat")
			local speed = if seat and seat:IsA("BasePart") then seat.AssemblyLinearVelocity else Vector3.zero
			unseat(player)
			if hum then
				clearOfSeat(hum)
			end
			-- Where the kit car stands now (it rolled on meanwhile).
			pose = place(player, 0) or pose
			local ours = if stashed[player] then stashed[player].model else nil
			unstash(player, pose)
			remove(player)
			if asks[player] == ask then
				CarSpawner.seatOwner(player)
				local chassis = ours and ours.PrimaryPart
				if KitTune.swap.keepSpeed and chassis and not chassis.Anchored then
					chassis.AssemblyLinearVelocity = speed
				end
			end
		end
		return
	end
	-- The one waiting, if it is this car; or one built now.
	local _, oursNow = place(player, 0)
	local spare: Spare? = spares[player]
	if spare and spare.key ~= keyOf(player, modeId, oursNow) then
		drop(player)
		spare = nil
	end
	if spare then
		local by = os.clock() + 20
		while not spare.done and spare.car.Parent and os.clock() < by do
			task.wait(0.05)
		end
		if not spare.done or not spare.car.Parent then
			spare = nil
		end
	else
		spare = prepare(player, modeId)
	end
	if not spare or asks[player] ~= ask or spares[player] ~= spare then
		return
	end
	character = player.Character
	hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 then
		return
	end
	spares[player] = nil
	local car, seat = spare.car, spare.seat
	local driven = cars[player]
	-- Its speed while it is still driven (our car is stopped by the server
	-- once its driver is out: read after that, 69 km/h came out as 2,
	-- measured 2026-12-14).
	local from = if driven then driven:FindFirstChild("DriveSeat") else (oursNow and oursNow.PrimaryPart)
	local speed = if from and from:IsA("BasePart") then from.AssemblyLinearVelocity else Vector3.zero
	unseat(player)
	clearOfSeat(hum)
	local pose, ours = place(player, 0)
	if not pose then
		car:Destroy()
		return
	end
	-- The car driven goes (a kit car for good, ours under the road), and
	-- this one stands in its place.
	local held = stashed[player]
	if driven then
		remove(player)
	elseif ours and ours.PrimaryPart and not (held and held.model == ours) then
		local shape = shapeOf(ours)
		local inFrame = if shape then shape.frame:ToObjectSpace(ours:GetPivot()) else nil
		ours.PrimaryPart.Anchored = true
		ours.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
		ours.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
		ours:PivotTo(ours:GetPivot() - Vector3.new(0, studs(KitTune.swap.underM), 0))
		stashed[player] = { model = ours, inFrame = inFrame }
	end
	car:PivotTo(pose * kitFrame(car):ToObjectSpace(car:GetPivot()))
	for _, d in spare.loose do
		d.Anchored = false
	end
	-- Its speed. The driver's client has the car from the moment they sit
	-- and starts it from what it has seen of it, a held car standing still
	-- (set here alone, 69 km/h came out as 2, measured 2026-12-14): so the
	-- client is told the speed and sets it itself (client KitCar).
	if KitTune.swap.keepSpeed and speed.Magnitude > studs(KitTune.swap.keepOverMs) then
		for _, d in spare.loose do
			d.AssemblyLinearVelocity = speed
		end
		car:SetAttribute("EnterSpeed", speed)
	end
	cars[player] = car
	seat.Disabled = false
	-- The drift score (ScoreService samples the part handed over): from
	-- the moment its driver sits to the moment they are gone.
	-- (Once for a car: one kept through a garage visit has them already.)
	if not seat:FindFirstChild("KitEnter") then
		wire(player, car, seat)
	end
	-- The first seating of a session did not hold once (the driver was
	-- left standing beside the car): asked again until it does.
	for _ = 1, 6 do
		if asks[player] ~= ask or cars[player] ~= car or not seat.Parent or hum.SeatPart == seat then
			break
		end
		character:PivotTo(seat.CFrame * CFrame.new(0, studs(1.5), 0))
		seat:Sit(hum)
		task.wait(KitTune.swap.sitAgainS)
	end
end

-- The kit car as the car a player drives (branch hajwala-main, 2026-12-15;
-- the owner: "if i want to make hajwala my main mode does it make sense to
-- just redo everything for it", then "ok go head and do just that"). The
-- car of ours is no longer driven first and swapped: it is the body the
-- kit car wears, kept under the road, and the garage's car.

-- The kit cars this place can build (set by `start`).
local available: { string } = {}
-- Who picked one of our own drives (TANTEEL, TAKHMEES): their spawns and
-- garage visits use the car of ours until they pick the kit car again.
local ownByChoice: { [Player]: boolean? } = {}

-- The mode of the kit car this player sits in; nil when they do not.
function KitCar.driving(player: Player): string?
	local car = cars[player]
	local seat = car and car:FindFirstChild("DriveSeat")
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if car and seat and hum and hum.SeatPart == seat then
		local mode = car:GetAttribute("KitMode")
		return if type(mode) == "string" then mode else nil
	end
	return nil
end

-- Where this player's kit car is (its seat); nil without one.
function KitCar.seatOf(player: Player): BasePart?
	local car = cars[player]
	local seat = car and car:FindFirstChild("DriveSeat")
	return if seat and seat:IsA("BasePart") then seat else nil
end

-- The kit car a spawn puts this player in: nil where the place has no kit
-- or they picked one of our own drives.
function KitCar.startMode(player: Player): string?
	if ownByChoice[player] then
		return nil
	end
	local c = DriveChoices.find(DriveChoices.start)
	local id = c and c.kit
	return if id and table.find(available, id) then id else nil
end

-- The kit car just driven, held under the road as a waiting car, so the
-- way out of the garage or the dealership is the same car put back and not
-- one built again (the owner, 2026-12-15, of the wait and the black: "why
-- is there such an extensive paude between clicking dealership and getting
-- to the dealership now", "remove the black screens also now where they
-- arent needed"; a new one took 2.7 s to build itself under the black).
-- False when it cannot be held: it is destroyed then, as before.
local function keep(player: Player, kitCar: Model, ours: Model?): boolean
	local seat = kitCar:FindFirstChild("DriveSeat")
	local modeId = kitCar:GetAttribute("KitMode")
	if not KitTune.swap.keepThroughVisit or not seat or not seat:IsA("VehicleSeat") or type(modeId) ~= "string" or seat.Occupant then
		return false
	end
	local loose: { BasePart } = {}
	for _, d in kitCar:GetDescendants() do
		if d:IsA("BasePart") and not d.Anchored then
			d.Anchored = true
			table.insert(loose, d)
		end
	end
	if #loose == 0 then
		return false
	end
	seat.Disabled = true
	local prompt = seat:FindFirstChild("KitEnter")
	if prompt and prompt:IsA("ProximityPrompt") then
		prompt.Enabled = false
	end
	kitCar:SetAttribute("EnterSpeed", nil)
	kitCar:PivotTo(kitCar:GetPivot() - Vector3.new(0, studs(KitTune.swap.underM), 0))
	cars[player] = nil
	spares[player] = { car = kitCar, seat = seat, modeId = modeId, key = keyOf(player, modeId, ours), loose = loose, done = true }
	return true
end

-- The kit car goes and the car of ours stands where it stood, held and
-- empty: nobody is seated in it (the garage parks it). nil when the player
-- has no kit car or no car of ours under it.
function KitCar.giveBack(player: Player): Model?
	local kitCar = cars[player]
	if not kitCar then
		return nil
	end
	asks[player] = (asks[player] or 0) + 1
	drop(player)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	unseat(player)
	if hum then
		clearOfSeat(hum)
	end
	local pose = place(player, 0)
	local ours = if stashed[player] then stashed[player].model else nil
	unstash(player, pose)
	if not keep(player, kitCar, ours) then
		remove(player)
	end
	return if ours and ours.Parent then ours else nil
end

-- Into the kit car `modeId`, where the car of ours (or the kit car driven)
-- stands; that car of ours goes under the road. True once seated.
function KitCar.take(player: Player, modeId: string): boolean
	if not table.find(available, modeId) then
		return false
	end
	local ok, err = pcall(switch :: any, player, modeId)
	if not ok then
		warn(`[KitCar] {err}`)
	end
	return KitCar.driving(player) ~= nil
end

-- A kit car made ready under the road for `take` (the garage, as the
-- player starts to leave).
function KitCar.readyFor(player: Player, modeId: string)
	if not table.find(available, modeId) or cars[player] then
		return
	end
	-- The car kept through the visit, if it is still this car as it looks
	-- now; one built now if the car or its look changed inside.
	local _, ours = place(player, 0)
	local spare = spares[player]
	if spare and spare.key == keyOf(player, modeId, ours) then
		return
	end
	local ok, err = pcall(prepare :: any, player, modeId)
	if not ok then
		warn(`[KitCar] {err}`)
	end
end

function KitCar.start()
	-- The cars the place has, in the switch's order: the client steps
	-- through these (the remote's attribute Modes).
	local here: { string } = {}
	for _, id in KitTune.order do
		local _, why = kit(id)
		if why then
			print(`[KitCar] {id} off: {why}`)
		else
			table.insert(here, id)
		end
	end
	if #here == 0 then
		return
	end
	available = here
	-- A spawn from the kit car: the new car of ours goes where the kit car
	-- stands. Driving on in the kit car, it stays driven until the new one
	-- (built in `seatFirst`) takes its place in one step, as a drive taken
	-- from the menu does; otherwise it goes (its body was the old car's).
	CarSpawner.spawnAt = function(player: Player): CFrame?
		if not cars[player] then
			return nil
		end
		if KitCar.startMode(player) then
			return (place(player, 0))
		end
		asks[player] = (asks[player] or 0) + 1
		drop(player)
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		unseat(player)
		if hum then
			clearOfSeat(hum)
		end
		local pose = place(player, 0)
		stashed[player] = nil
		remove(player)
		return pose
	end
	-- A spawn seats the player in the kit car, built from the car of ours
	-- just made; that car is held where it stands until then, never driven.
	CarSpawner.seatFirst = function(player: Player, ours: Model): boolean
		local modeId = KitCar.startMode(player)
		if not modeId then
			return false
		end
		local chassis = ours.PrimaryPart
		if chassis then
			chassis.Anchored = true
		end
		if KitCar.take(player, modeId) then
			return true
		end
		-- No kit car to be had: the car of ours is driven after all, up
		-- where it was to stand (and a kit car still driven goes).
		if cars[player] then
			unseat(player)
			remove(player)
		end
		unstash(player, nil)
		return false
	end
	-- That car of ours is only the kit car's body: it is built held under
	-- the road and never seen (it stood on the road for the 2 to 3 s the
	-- kit car took to build, seen before the kit car: the owner,
	-- 2026-12-15, "when i switch cars for some reason it seems to spawn
	-- the non hajwala variant first and then the other one").
	CarSpawner.bodyOnly = function(player: Player): boolean
		return KitCar.startMode(player) ~= nil
	end
	CarSpawner.hide = function(player: Player, ours: Model)
		local chassis = ours.PrimaryPart
		if not chassis then
			return
		end
		local shape = shapeOf(ours)
		local inFrame = if shape then shape.frame:ToObjectSpace(ours:GetPivot()) else nil
		chassis.Anchored = true
		ours:PivotTo(ours:GetPivot() - Vector3.new(0, studs(KitTune.swap.underM), 0))
		stashed[player] = { model = ours, inFrame = inFrame }
	end
	PhysicsService:RegisterCollisionGroup(GROUP_BODY)
	PhysicsService:RegisterCollisionGroup(GROUP_RUN)
	PhysicsService:CollisionGroupSetCollidable(GROUP_BODY, GROUP_RUN, false)
	local remote = Instance.new("RemoteEvent")
	remote.Name = KitCar.REMOTE
	remote:SetAttribute("Modes", table.concat(here, ","))
	remote.Parent = ReplicatedStorage
	remote.OnServerEvent:Connect(function(player: Player, modeId: any, panel: any, ahead: any)
		-- EXIT: out of the kit car, on foot beside it (the client stands
		-- its own character there). The car stays, shut to everyone, with
		-- a prompt for its driver to get back in.
		if modeId == KitCar.OUT then
			local car = cars[player]
			local seat = car and car:FindFirstChild("DriveSeat")
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			if seat and hum and hum.SeatPart == seat then
				unseat(player)
			end
			return
		end
		if type(modeId) ~= "string" or (modeId ~= "" and table.find(here, modeId) == nil) then
			return
		end
		-- `ahead`: the drive menu is open, and the kit car is made ready
		-- before it is asked for ("": the menu shut without it).
		if ahead == true then
			if modeId == "" then
				drop(player)
			elseif not spares[player] and not cars[player] then
				local ok, err = pcall(prepare :: any, player, modeId)
				if not ok then
					warn(`[KitCar] {err}`)
				end
			end
			return
		end
		-- A car picked without the panel's numbers drives as it is set.
		sliders[player] = if modeId ~= "" then sliderValues(panel) else nil
		ownByChoice[player] = if modeId == "" then true else nil
		local ok, err = pcall(switch :: any, player, modeId)
		if not ok then
			warn(`[KitCar] {err}`)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		remove(player)
		drop(player)
		stashed[player] = nil
		asks[player] = nil
		sliders[player] = nil
		ownByChoice[player] = nil
	end)
	print("[KitCar] ready: the KIT tab builds a kit car")
end

return KitCar
