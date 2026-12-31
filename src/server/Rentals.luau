--!strict
-- Cars you drive without owning them (the owner, 2026-12-10, of the
-- dealership: "add a buy rent and test drive option"; ShopConfig.rent and
-- ShopConfig.testDrive, TUNING.md "Renting and test drives").
--
--   rent        ShopAction ("rentCar", carId): paid in cash, in one durable
--               profile write (Economy.rentCar); the car is yours to drive
--               until a time, saved with the profile, so it is still yours
--               after a rejoin while the time lasts. Published as the
--               attribute Rentals ("id:until", os.time seconds).
--   test drive  ShopAction ("testDrive", carId): free, for this session
--               only, `seconds` from the ask; the same car again only
--               `again` seconds after its last drive. Published as the
--               attributes TestDrive (the car's id, "" for none) and
--               TestDriveEnds (os.time seconds).
--
-- CarSpawner asks Rentals.allows before it builds a car the player does not
-- own. Once a second every borrowed car being driven is checked: when its
-- time is up it is taken away (CarSpawner.takeBack) and the car the player
-- had before is set as theirs again, unbuilt, so they stand on foot where
-- it was. A test drive taken back says so (attribute TestDriveBack, the
-- car's id and a count), and the client opens the dealership on it.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Shop = require(Shared:WaitForChild("Shop"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Economy = require(script.Parent.Economy)
local CarSpawner = require(script.Parent.CarSpawner)
local Analytics = require(script.Parent.Analytics)

type Reply = { status: string, wait: number? }

local Rentals = {}

-- This session's test drives: the car and when it ends (os.time), and
-- when each car's last drive ended.
local trials: { [Player]: { car: string, ends: number } } = {}
local tried: { [Player]: { [string]: number } } = {}
-- The car the player drove before a borrowed one, to give back to them.
local before: { [Player]: string } = {}
local backs: { [Player]: number } = {}

local function known(carId: any): boolean
	return type(carId) == "string" and #carId <= 64 and ConfigLoader.catalog().cars[carId] ~= nil
end

local function publishTrial(player: Player)
	local t = trials[player]
	player:SetAttribute("TestDrive", if t then t.car else "")
	player:SetAttribute("TestDriveEnds", if t then t.ends else 0)
end

-- The car the player is driving (or was given) now, before a borrowed one.
local function remember(player: Player)
	local cur = player:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	if type(cur) == "string" and Economy.ownsCar(player, cur) then
		before[player] = cur
	end
end

function Rentals.allows(player: Player, carId: string): boolean
	local t = trials[player]
	if t and t.car == carId and os.time() < t.ends then
		return true
	end
	return Economy.renting(player, carId)
end

-- Whether the player may drive it: owned, rented or on a test drive.
function Rentals.canDrive(player: Player, carId: string): boolean
	return Economy.ownsCar(player, carId) or Rentals.allows(player, carId)
end

function Rentals.rent(player: Player, carId: any): Reply
	if not known(carId) then
		return { status = "unknown" }
	end
	if Economy.ownsCar(player, carId) then
		return { status = "owned" }
	end
	-- A pack's own car is bought with its pack, never lent.
	if not Shop.forCash(carId) then
		return { status = "notforsale" }
	end
	local price = Shop.rentPrice(Shop.carPrice(carId), player:GetAttribute("PassVip") == true)
	if price <= 0 then
		return { status = "unknown" }
	end
	remember(player)
	local outcome = Economy.rentCar(player, carId, price, ShopConfig.rent.minutes * 60)
	if outcome == "ok" then
		Analytics.spent(player, price, "rent_" .. carId)
		return { status = "done" }
	elseif outcome == "refused" then
		return { status = "cash" }
	end
	return { status = "unavailable" }
end

function Rentals.testDrive(player: Player, carId: any): Reply
	if not known(carId) then
		return { status = "unknown" }
	end
	if Economy.ownsCar(player, carId) then
		return { status = "owned" }
	end
	-- (The owner, 2026-12-22: "remove test drive for passes".)
	if not Shop.forCash(carId) then
		return { status = "notforsale" }
	end
	local now = os.time()
	local last = (tried[player] or {})[carId]
	if last and now - last < ShopConfig.testDrive.again then
		return { status = "again", wait = ShopConfig.testDrive.again - (now - last) }
	end
	local running = trials[player]
	if running and now < running.ends then
		if running.car == carId then
			-- Asked again mid-drive: the clock runs on, never starts over
			-- (seen in Play 2026-12-10: a car kept for good by asking again).
			return { status = "done" }
		end
		-- Another car: this one's drive is over, and it waits its turn.
		local seen = tried[player] or {}
		seen[running.car] = now
		tried[player] = seen
	end
	remember(player)
	trials[player] = { car = carId, ends = now + ShopConfig.testDrive.seconds }
	publishTrial(player)
	return { status = "done" }
end

-- A borrowed car's time is up: the car goes, and the player's own car is
-- theirs again (unbuilt: they stand where it was).
local function takeBack(player: Player, carId: string, trial: boolean)
	local back: string? = before[player]
	if not back or not Economy.ownsCar(player, back) then
		back = nil
		local p = Economy.profile(player)
		if p then
			if p.starter and Economy.ownsCar(player, p.starter) then
				back = p.starter
			else
				for _, id in p.cars do
					if Economy.ownsCar(player, id) then
						back = id
						break
					end
				end
			end
		end
	end
	CarSpawner.takeBack(player, back)
	if trial then
		backs[player] = (backs[player] or 0) + 1
		player:SetAttribute("TestDriveBack", `{carId}:{backs[player]}`)
	end
end

local function borrowed(player: Player, carId: string): boolean
	if (tried[player] or {})[carId] then
		return true
	end
	local p = Economy.profile(player)
	return p ~= nil and p.rentals[carId] ~= nil
end

local function check()
	local now = os.time()
	for _, player in Players:GetPlayers() do
		local t = trials[player]
		if t and now >= t.ends then
			trials[player] = nil
			local seen = tried[player] or {}
			seen[t.car] = now
			tried[player] = seen
			publishTrial(player)
		end
		local car = CarSpawner.carOf(player)
		local id = if car then car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) else nil
		-- Only a car that was borrowed: a car the player does not own for
		-- another reason (the default car before the welcome's pick, a
		-- profile still loading) is not this module's to take.
		if type(id) == "string" and borrowed(player, id) and not Rentals.canDrive(player, id) then
			takeBack(player, id, t ~= nil and t.car == id)
		end
	end
end

function Rentals.start()
	CarSpawner.canDrive = Rentals.canDrive
	local acc = 0
	RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc >= 1 then
			acc = 0
			check()
		end
	end)
	local function joined(player: Player)
		publishTrial(player)
	end
	Players.PlayerAdded:Connect(joined)
	for _, p in Players:GetPlayers() do
		joined(p)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		trials[player] = nil
		tried[player] = nil
		before[player] = nil
		backs[player] = nil
	end)
end

return Rentals
