--!strict
-- The shop's server half (docs/superpowers/specs/2026-11-05-monetization-design.md
-- "Store" and docs/superpowers/specs/2026-11-11-store-design.md; ShopConfig,
-- Shop, StoreConfig, Store).
--
--   * Robux looks: a Robux item or a Robux set is one developer product
--     (CosmeticsConfig `productId`, StoreConfig.sets). ProcessReceipt
--     grants its items in one durable profile write with the purchase id
--     recorded (Shop.grant), so a receipt Roblox sends again is answered
--     PurchaseGranted without a second grant, and a profile not loaded or
--     not savable answers NotProcessedYet (Roblox retries later). Nothing
--     is granted before it is saved. A paid receipt is always granted,
--     whatever the shelf shows by then. No product sells cash.
--   * Passes (the Starter and VIP packs; 2x Cash, no longer sold): read on
--     join and on a purchase in the session, published as the attributes
--     PassStarter, PassVip and PassDouble, which ScoreService, CaseService,
--     Rentals and this read (attributes the server sets cannot be forged by
--     a client). A pack's car, parts and 2x time (ShopConfig.packs) are
--     granted to the profile once, whenever the pass is seen
--     (Economy.grantPack).
--   * Cars for cash: ShopAction ("buyCar", carId), the price from Shop
--     (VIP's discount applied), in one durable write. A pack's car is
--     "notforsale".
--   * Renting a car and test driving it at the dealership: ("rentCar",
--     carId) and ("testDrive", carId), answered by Rentals.
--   * The featured set for cash: ("buySet", setId), only while it is the
--     week's set (Store.setFeatured), for the parts not owned yet at
--     Store.setPrice, in one durable write. (A drop alone is bought through
--     CosmeticsAction "buy", which checks the shelf.)
--   * The wishlist: ("wish", itemId, on) stars or unstars a drop.
--   * The starter car: ("starter", carId) picks one of ShopConfig.starters,
--     free, once (Economy.chooseStarter; the welcome, 2026-11-11).
--   * Policy: PolicyService's ArePaidRandomItemsRestricted and
--     IsPaidItemTradingAllowed kept as attributes (PolicyRandomRestricted,
--     PolicyTradingAllowed). Nothing paid is random, so nothing is gated by
--     them yet; trading must check the second before it ships.
--   * Studio only: ("testBuy", itemId | setId) grants a Robux item or set
--     through the same grant as a receipt, so the flow can be tried before
--     the products exist.
--   * Studio, and the live accounts in AdminConfig.testers: ("testPass",
--     "starter" | "vip" | "double") gives a pass free or takes it back.
--   * StoreSeen (client -> server: "open" | "view"): the store's funnel
--     for analytics (Analytics), rate-limited; it changes nothing.
--
-- ShopAction replies { status }: done | owned | cash | unavailable | busy |
-- notforsale | unknown | notinstock (a set that is not the week's) | again (a test drive
-- of the same car too soon; `wait` says how many seconds).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Shop = require(Shared:WaitForChild("Shop"))
local StoreConfig = require(Shared:WaitForChild("StoreConfig"))
local Store = require(Shared:WaitForChild("Store"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local Admin = require(Shared:WaitForChild("Admin"))
local AdminConfig = require(Shared:WaitForChild("AdminConfig"))
local Economy = require(script.Parent.Economy)
local Remotes = require(script.Parent.Remotes)
local Analytics = require(script.Parent.Analytics)
local Rentals = require(script.Parent.Rentals)

type Reply = { status: string, wait: number? }

local ShopService = {}

local budget: { [Player]: { at: number, n: number } } = {}
local busy: { [Player]: boolean } = {}
-- The funnel: each player's store visit (a new id each time it opens) and
-- their StoreSeen budget.
local visit: { [Player]: string } = {}
local seenBudget: { [Player]: { at: number, n: number } } = {}

-- The store's clock (os.time: UTC seconds, as CaseService's).
ShopService.now = function(): number
	return os.time()
end

local function allowed(player: Player): boolean
	local now = os.clock()
	local b = budget[player]
	if not b or now - b.at >= 1 then
		budget[player] = { at = now, n = 1 }
		return true
	end
	b.n += 1
	return b.n <= ShopConfig.actionsPerSecond
end

local PASS_ATTRIBUTE: { [string]: string } = { double = "PassDouble", starter = "PassStarter", vip = "PassVip" }
-- Passes bought this session. Roblox may go on answering "not owned" for a
-- while after a purchase, and one can finish while the profile is still
-- loading: what was bought here is owned here.
local bought: { [Player]: { [string]: boolean } } = {}
-- A pack whose write failed is tried again after each of these seconds;
-- after the last, at the next join.
local GRANT_RETRY = { 2, 6, 20 }

-- Who may take a pack free: anyone in Studio, and on a live server the
-- accounts in AdminConfig.testers until the pack has a real pass.
local function mayTest(player: Player, key: string): boolean
	if RunService:IsStudio() then
		return true
	end
	return ShopConfig.passes[key].passId == 0 and Admin.tester(player.UserId, AdminConfig)
end

local function setPass(player: Player, key: string, owned: boolean)
	player:SetAttribute(PASS_ATTRIBUTE[key], owned)
	if owned and ShopConfig.packs[key] then
		if Economy.grantPack(player, key) ~= "error" then
			return
		end
		for _, seconds in GRANT_RETRY do
			task.wait(seconds)
			if not player.Parent or Economy.grantPack(player, key) ~= "error" then
				return
			end
		end
		warn(`[Shop] the {key} pack is not saved for {player.Name}; given again at the next join`)
	end
end

local function passKeyOf(passId: number): string?
	if passId == 0 then
		return nil
	end
	for key, pass in ShopConfig.passes do
		if pass.passId == passId then
			return key
		end
	end
	return nil
end

local function checkPasses(player: Player)
	for key, pass in ShopConfig.passes do
		if (bought[player] or {})[key] then
			task.spawn(setPass, player, key, true)
		elseif pass.passId ~= 0 then
			local ok, owned = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.passId)
			end)
			if ok then
				task.spawn(setPass, player, key, owned == true)
			else
				warn(`[Shop] pass check failed for {player.Name}: {tostring(owned)}`)
			end
		elseif ShopConfig.packs[key] and mayTest(player, key) then
			-- A tester's free pack, saved on their profile: still theirs.
			local p = Economy.profile(player)
			if p and table.find(p.packs, key) then
				task.spawn(setPass, player, key, true)
			end
		end
	end
end

local function checkPolicy(player: Player)
	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if ok and type(info) == "table" then
		player:SetAttribute("PolicyRandomRestricted", info.ArePaidRandomItemsRestricted == true)
		player:SetAttribute("PolicyTradingAllowed", info.IsPaidItemTradingAllowed == true)
	else
		-- Unknown: assume the strict case until it is known.
		player:SetAttribute("PolicyRandomRestricted", true)
		player:SetAttribute("PolicyTradingAllowed", false)
	end
end

-- Grants a Robux purchase's items once per purchase id. "ok" (granted
-- now), "refused" (this purchase was granted before), or "error" (not
-- saved: try again later).
function ShopService.grant(player: Player, purchaseId: string, items: { string }): string
	return Economy.transact(player, function(p: any): boolean
		return Shop.grant(p, purchaseId, items) == "granted"
	end)
end

local function funnelPurchase(player: Player)
	local v = visit[player]
	if v then
		Analytics.funnel(player, "Store", v, 3, "Purchased")
	end
end

local function processReceipt(info: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local product = Store.product(info.ProductId)
	if not product then
		warn(`[Shop] receipt for an unknown product {tostring(info.ProductId)}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local outcome = ShopService.grant(player, tostring(info.PurchaseId), product.items)
	if outcome == "ok" then
		funnelPurchase(player)
	end
	if outcome == "ok" or outcome == "refused" then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	return Enum.ProductPurchaseDecision.NotProcessedYet
end

local function buyCar(player: Player, carId: any): Reply
	if type(carId) ~= "string" or #carId > 64 or not ConfigLoader.catalog().cars[carId] then
		return { status = "unknown" }
	end
	if Economy.ownsCar(player, carId) then
		return { status = "owned" }
	end
	if not Shop.forCash(carId) then
		return { status = "notforsale" }
	end
	local price = Shop.price(Shop.carPrice(carId), player:GetAttribute("PassVip") == true)
	local outcome = Economy.transact(player, function(p: any): boolean
		if table.find(p.cars, carId) or p.cash < price then
			return false
		end
		p.cash -= price
		table.insert(p.cars, carId)
		return true
	end)
	if outcome == "ok" then
		Analytics.spent(player, price, "car_" .. carId)
		return { status = "done" }
	elseif outcome == "refused" then
		return { status = if Economy.ownsCar(player, carId) then "owned" else "cash" }
	end
	return { status = "unavailable" }
end

-- The week's featured set, for cash: the parts not owned yet, at the set's
-- price, in one write. The price is worked out from the profile inside the
-- write, so it is what the profile being written owes.
local function buySet(player: Player, setId: any): Reply
	local set = if type(setId) == "string" and #setId <= 64 then Store.set(setId) else nil
	if not set or set.robux ~= nil then
		return { status = "unknown" }
	end
	if not Store.setFeatured(set.id, ShopService.now()) then
		return { status = "notinstock" }
	end
	local paid = 0
	local outcome = Economy.transact(player, function(p: any): boolean
		local function owns(id: string): boolean
			return CosmeticsConfig.isStock(id) or table.find(p.cosmetics, id) ~= nil
		end
		local missing = Store.setMissing(set, owns)
		local price = Store.setPrice(set, owns)
		if #missing == 0 or p.cash < price then
			return false
		end
		p.cash -= price
		for _, id in missing do
			table.insert(p.cosmetics, id)
		end
		paid = price
		return true
	end)
	if outcome == "ok" then
		Analytics.spent(player, paid, set.id)
		funnelPurchase(player)
		return { status = "done" }
	elseif outcome == "refused" then
		local all = #Store.setMissing(set, function(id: string): boolean
			return Economy.owns(player, id)
		end) == 0
		return { status = if all then "owned" else "cash" }
	end
	return { status = "unavailable" }
end

-- The starter car: one of ShopConfig.starters, free, once. "owned": a
-- starter was picked before.
local function starter(player: Player, carId: any): Reply
	if type(carId) ~= "string" or not Shop.isStarter(carId) or not ConfigLoader.catalog().cars[carId] then
		return { status = "unknown" }
	end
	local outcome = Economy.chooseStarter(player, carId)
	if outcome == "ok" then
		return { status = "done" }
	elseif outcome == "refused" then
		return { status = "owned" }
	end
	return { status = "unavailable" }
end

-- Stars or unstars a drop (a cash drop or a Robux item) to be told when
-- it is back on the shelf.
local function wish(player: Player, id: any, on: any): Reply
	local item = if type(id) == "string" and #id <= 64 then CosmeticsConfig.find(id) else nil
	if not item or type(on) ~= "boolean" then
		return { status = "unknown" }
	end
	local src = Store.source(item)
	if src ~= "drop" and src ~= "robux" then
		return { status = "unknown" }
	end
	if on and Economy.owns(player, item.id) then
		return { status = "owned" }
	end
	return { status = if Economy.setWish(player, item.id, on) then "done" else "unavailable" }
end

local function action(player: Player, what: any, a: any, b: any): Reply
	if not allowed(player) then
		return { status = "busy" }
	end
	if busy[player] then
		return { status = "busy" }
	end
	busy[player] = true
	local ok, reply = pcall(function(): Reply
		if what == "buyCar" then
			return buyCar(player, a)
		elseif what == "rentCar" then
			return Rentals.rent(player, a)
		elseif what == "testDrive" then
			return Rentals.testDrive(player, a)
		elseif what == "buySet" then
			return buySet(player, a)
		elseif what == "wish" then
			return wish(player, a, b)
		elseif what == "starter" then
			return starter(player, a)
		elseif what == "testBuy" and RunService:IsStudio() then
			-- A Robux item or set, as its receipt would grant it.
			local items: { string }? = nil
			if type(a) == "string" then
				local item = CosmeticsConfig.find(a)
				local set = Store.set(a)
				if item and item.robux then
					items = { item.id }
				elseif set and set.robux then
					items = table.clone(set.items)
				end
			end
			if not items then
				return { status = "unknown" }
			end
			local outcome = ShopService.grant(player, "studio_" .. HttpService:GenerateGUID(false), items)
			return { status = if outcome == "ok" then "done" else "unavailable" }
		elseif what == "testPass" then
			if type(a) ~= "string" or not ShopConfig.passes[a] or not mayTest(player, a) then
				return { status = "unknown" }
			end
			-- (Not before the profile is here: the pack would not be saved.)
			if player:GetAttribute("ProfileReady") ~= true then
				return { status = "unavailable" }
			end
			local on = player:GetAttribute(PASS_ATTRIBUTE[a]) ~= true
			if not on and ShopConfig.packs[a] and Economy.dropPack(player, a) == "error" then
				return { status = "unavailable" }
			end
			setPass(player, a, on)
			return { status = "done" }
		end
		return { status = "unknown" }
	end)
	busy[player] = nil
	if not ok then
		warn(`[Shop] {player.Name}: {tostring(reply)}`)
		return { status = "unavailable" }
	end
	return reply
end

function ShopService.start(remotes: Remotes.RemoteTable)
	MarketplaceService.ProcessReceipt = processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, purchased: boolean)
		local key = passKeyOf(passId)
		if key and purchased then
			local mine = bought[player] or {}
			mine[key] = true
			bought[player] = mine
			funnelPurchase(player)
			-- (Before the profile is here, its load does this: checkPasses.)
			if player:GetAttribute("ProfileReady") == true then
				setPass(player, key, true)
			end
		end
	end)
	remotes.ShopAction.OnServerInvoke = function(player: Player, what: any, a: any, b: any): any
		local ok, reply = pcall(action, player, what, a, b)
		return if ok then reply else { status = "unavailable" }
	end
	-- The funnel's first two steps: the store opened, an item looked at.
	remotes.StoreSeen.OnServerEvent:Connect(function(player: Player, what: any)
		local now = os.clock()
		local sb = seenBudget[player]
		if not sb or now - sb.at >= 1 then
			seenBudget[player] = { at = now, n = 1 }
		else
			sb.n += 1
			if sb.n > StoreConfig.seenPerSecond then
				return
			end
		end
		if what == "open" then
			local id = HttpService:GenerateGUID(false)
			visit[player] = id
			Analytics.funnel(player, "Store", id, 1, "Opened")
		elseif what == "view" then
			local id = visit[player]
			if id then
				Analytics.funnel(player, "Store", id, 2, "ItemViewed")
			end
		end
	end)
	local previous = Economy.onLoaded
	Economy.onLoaded = function(player: Player, canSave: boolean)
		if previous then
			task.spawn(previous, player, canSave)
		end
		-- After the profile, so a pack lands on the loaded one.
		checkPasses(player)
	end
	local function joined(player: Player)
		for _, name in PASS_ATTRIBUTE do
			player:SetAttribute(name, false)
		end
		task.spawn(checkPolicy, player)
	end
	Players.PlayerAdded:Connect(joined)
	for _, player in Players:GetPlayers() do
		joined(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		budget[player] = nil
		busy[player] = nil
		visit[player] = nil
		seenBudget[player] = nil
		bought[player] = nil
	end)
end

return ShopService
