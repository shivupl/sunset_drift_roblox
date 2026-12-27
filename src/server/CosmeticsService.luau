--!strict
-- The server half of the garage (docs/superpowers/specs/2026-09-28-garage-design.md §5).
--
-- Remote CosmeticsAction (RemoteFunction), each returning { status }:
--   ("buy", id)                  buy a cosmetic at CosmeticsConfig's price
--   ("equip", carId, slot, id)   fit an owned cosmetic to one car (stock id or nil clears);
--                                a tyre only to a car of its drivetrain (garage-tyres-flames)
--   ("plate", carId, plateKey?)  pick one of my plates for one car (nil clears)
-- status: done | owned | cash | unavailable | busy | unknown | notowned |
-- notforsale (a case-only, VIP-only or Robux item, monetization 2026-11-05)
-- | notinstock (a drop on a day the store's shelf does not have it; the
-- store, 2026-11-11).
--
-- Same discipline as PlateService: nothing the client says is trusted (every
-- argument is type-checked, the price always comes from CosmeticsConfig),
-- actions are rate-limited, one at a time per player, and refused until the
-- player's profile has loaded and can be saved.
--
-- Each car carries its owner's look for that car as the Model attribute
-- "Look" (CarLook.encode), stamped on spawn and again after any change.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local CarCosmeticMounts = require(Shared:WaitForChild("CarCosmeticMounts"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local Store = require(Shared:WaitForChild("Store"))
local StoreConfig = require(Shared:WaitForChild("StoreConfig"))
local Economy = require(script.Parent.Economy)
local PlateService = require(script.Parent.PlateService)
local Remotes = require(script.Parent.Remotes)
local Analytics = require(script.Parent.Analytics)

type Reply = { status: string }

local CosmeticsService = {}

-- Longest id or plate key accepted from a client before any lookup.
local MAX_ARG_LENGTH = 64

local ready: { [Player]: boolean } = {}
local busy: { [Player]: boolean } = {}
local budget: { [Player]: { at: number, n: number } } = {}

local function allowed(player: Player): boolean
	local now = os.clock()
	local b = budget[player]
	if not b or now - b.at >= 1 then
		budget[player] = { at = now, n = 1 }
		return true
	end
	b.n += 1
	return b.n <= CosmeticsConfig.actionsPerSecond
end

local function isText(v: any): boolean
	return type(v) == "string" and #v > 0 and #v <= MAX_ARG_LENGTH
end

local function carOf(player: Player): Model?
	local cars = Workspace:FindFirstChild("Cars")
	if not cars then
		return nil
	end
	for _, m in cars:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("OwnerUserId") == player.UserId then
			return m
		end
	end
	return nil
end

local function stampCar(owner: Player, car: Model)
	local carId = car:GetAttribute("CarId")
	if type(carId) == "string" then
		car:SetAttribute(CarLook.ATTRIBUTE, CarLook.encode(Economy.look(owner, carId)))
	end
end

-- After a change to carId's look: re-stamp the owner's car if it is that car.
local function restamp(player: Player, carId: string?)
	local car = carOf(player)
	if car and (carId == nil or car:GetAttribute("CarId") == carId) then
		stampCar(player, car)
	end
end

-- Runs fn as this player's only cosmetics action. False if one is already
-- running (fn did not run). The second return is false if fn raised.
local function exclusive(player: Player, fn: () -> ()): (boolean, boolean)
	if busy[player] then
		return false, false
	end
	busy[player] = true
	local ok, err = pcall(function()
		fn()
	end)
	busy[player] = nil
	if not ok then
		warn(`[Cosmetics] {player.Name}: {tostring(err)}`)
	end
	return true, ok
end

local function buy(player: Player, id: any): Reply
	if not isText(id) then
		return { status = "unknown" }
	end
	local item = CosmeticsConfig.find(id)
	if not item then
		return { status = "unknown" }
	end
	if Economy.owns(player, id) then
		return { status = "owned" }
	end
	if not ready[player] then
		return { status = "unavailable" }
	end
	-- From the daily case, the VIP pass or for Robux only (monetization,
	-- 2026-11-05; the store, 2026-11-11): never for cash.
	-- StoreConfig.sellAll lifts both this and the shelf check for now, but
	-- never for the VIP pack's own: they are what the pack is bought for.
	local source: string = Store.source(item)
	if StoreConfig.sellAll and source ~= "vip" then
		source = "permanent"
	end
	if source == "case" or source == "vip" or source == "robux" then
		return { status = "notforsale" }
	end
	-- A drop is sold only while the store's shelf has it (Store.inStock:
	-- the server's clock, with the grace after a reset).
	if source == "drop" and not Store.inStock(id, os.time()) then
		return { status = "notinstock" }
	end
	-- (The VIP's discount is off cars alone since 2026-12-22.)
	local price = item.price
	local outcome = Economy.buyCosmetic(player, id, price)
	if outcome == "ok" then
		Analytics.spent(player, price, id)
		return { status = "done" }
	elseif outcome == "refused" then
		return { status = if Economy.owns(player, id) then "owned" else "cash" }
	end
	return { status = "unavailable" }
end

local function isCar(carId: any): boolean
	-- ConfigLoader.entry falls back to the default car for an unknown id, so
	-- ask the catalog itself.
	return isText(carId) and ConfigLoader.catalog().cars[carId] ~= nil
end

-- The car's own drift kit or rear bumper, on (nil) or off. Free, so only the
-- car is checked.
local function setExtra(player: Player, carId: string, slot: string, value: any): Reply
	local mounts = CarCosmeticMounts.cars[carId]
	if not mounts or not mounts.extra or mounts.extra.slot ~= slot or (value ~= nil and value ~= CarLook.OFF) then
		return { status = "unknown" }
	end
	if not ready[player] or not Economy.setLook(player, carId, slot, value) then
		return { status = "unavailable" }
	end
	restamp(player, carId)
	return { status = "done" }
end

-- The car's body mods, the whole set at once (nil: none). Free for now, so
-- only checked against the car's kit; saved as the kit itself writes it.
local function setMods(player: Player, carId: string, word: any): Reply
	if not CarMods.kitOf(carId) or (word ~= nil and not CarMods.isWord(word)) then
		return { status = "unknown" }
	end
	if not ready[player] or not Economy.setLook(player, carId, CarLook.MODS, CarMods.clean(carId, word)) then
		return { status = "unavailable" }
	end
	restamp(player, carId)
	return { status = "done" }
end

local function equip(player: Player, carId: any, slot: any, id: any): Reply
	if slot == CarLook.MODS and isCar(carId) then
		return setMods(player, carId, id)
	end
	if type(slot) == "string" and table.find(CarLook.EXTRAS, slot) and isCar(carId) then
		return setExtra(player, carId, slot, id)
	end
	if not isCar(carId) or type(slot) ~= "string" or not table.find(CarLook.SLOTS, slot :: any) then
		return { status = "unknown" }
	end
	if id ~= nil then
		if not isText(id) then
			return { status = "unknown" }
		end
		local item = CosmeticsConfig.find(id)
		if not item or (item.category :: string) ~= slot then
			return { status = "unknown" }
		end
		-- A tyre is a drift mode of one drivetrain (DriftStyles): it goes
		-- only on a car that drives the same wheels.
		local layout = ConfigLoader.driftStyles().layoutOf(ConfigLoader.forCar(carId))
		if not CosmeticsConfig.fits(item, layout) then
			return { status = "unknown" }
		end
		if not Economy.owns(player, id) then
			return { status = "notowned" }
		end
	end
	if not ready[player] then
		return { status = "unavailable" }
	end
	if not Economy.setLook(player, carId, slot, id) then
		return { status = "unavailable" }
	end
	restamp(player, carId)
	return { status = "done" }
end

local function plate(player: Player, carId: any, key: any): Reply
	if not isCar(carId) then
		return { status = "unknown" }
	end
	if key ~= nil then
		if not isText(key) then
			return { status = "unknown" }
		end
		if not PlateService.owns(player, key) then
			return { status = "notowned" }
		end
	end
	if not ready[player] then
		return { status = "unavailable" }
	end
	if not Economy.setLook(player, carId, "plate", key) then
		return { status = "unavailable" }
	end
	restamp(player, carId)
	PlateService.refresh(player)
	return { status = "done" }
end

local function action(player: Player, what: any, a: any, b: any, c: any): Reply
	if not allowed(player) then
		return { status = "busy" }
	end
	if what ~= "buy" and what ~= "equip" and what ~= "plate" then
		return { status = "unknown" }
	end
	local reply: Reply = { status = "busy" }
	local ran, ok = exclusive(player, function()
		if what == "buy" then
			reply = buy(player, a)
		elseif what == "equip" then
			reply = equip(player, a, b, c)
		else
			reply = plate(player, a, b)
		end
	end)
	if ran and not ok then
		reply = { status = "unavailable" }
	end
	return reply
end

function CosmeticsService.start(remotes: Remotes.RemoteTable)
	-- Economy.onLoaded is a single slot and PlateService has already set it
	-- (init.server.luau starts PlateService first): chain after it rather
	-- than replace it. The previous handler runs on its own thread, since
	-- its join recovery yields and cosmetics need not wait for plates.
	local previous = Economy.onLoaded
	Economy.onLoaded = function(player: Player, canSave: boolean)
		if previous then
			task.spawn(previous, player, canSave)
		end
		ready[player] = canSave
		-- The car may have spawned before the stored looks arrived.
		restamp(player, nil)
	end

	remotes.CosmeticsAction.OnServerInvoke = function(player: Player, what: any, a: any, b: any, c: any): any
		local ok, reply = pcall(action, player, what, a, b, c)
		return if ok then reply else { status = "unavailable" }
	end

	Players.PlayerRemoving:Connect(function(player)
		ready[player] = nil
		busy[player] = nil
		budget[player] = nil
	end)

	-- A new car takes its owner's look for that car. ChildAdded is connected
	-- before the existing children are stamped, for the reason given in
	-- PlateService.start (the first car can land in the same call that
	-- creates workspace.Cars).
	local function stamp(child: Instance)
		local uid = child:GetAttribute("OwnerUserId")
		local owner = if type(uid) == "number" then Players:GetPlayerByUserId(uid) else nil
		if owner and child:IsA("Model") then
			stampCar(owner, child)
		end
	end
	task.spawn(function()
		local cars = Workspace:WaitForChild("Cars", math.huge)
		cars.ChildAdded:Connect(stamp)
		for _, child in cars:GetChildren() do
			stamp(child)
		end
	end)
end

return CosmeticsService
