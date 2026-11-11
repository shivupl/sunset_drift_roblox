--!strict
-- The store's server half (docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Store"; ShopConfig, Shop).
--
--   * Robux cash packs: MarketplaceService.ProcessReceipt grants a pack in
--     one durable profile write with the purchase id recorded (Shop.grant),
--     so a receipt Roblox sends again is answered PurchaseGranted without a
--     second grant, and a profile not loaded or not savable answers
--     NotProcessedYet (Roblox retries later). Nothing is granted before it
--     is saved.
--   * Passes (2x Cash, VIP): read on join and on a purchase in the session,
--     published as the attributes PassDouble and PassVip, which ScoreService,
--     CosmeticsService, CaseService and this read (attributes the server
--     sets cannot be forged by a client). The VIP's paint is granted to the
--     profile while the pass is seen.
--   * Cars for cash: ShopAction ("buyCar", carId), the price from Shop
--     (VIP's discount applied), in one durable write.
--   * Policy: PolicyService's ArePaidRandomItemsRestricted and
--     IsPaidItemTradingAllowed kept as attributes (PolicyRandomRestricted,
--     PolicyTradingAllowed). Nothing paid is random, so nothing is gated by
--     them yet; trading must check the second before it ships.
--   * Studio only: ("testBuy", packId) grants a pack through the same grant
--     as a receipt, and ("testPass", "double" | "vip") toggles a pass, so the
--     flows can be tried before the products exist.
--
-- ShopAction replies { status }: done | owned | cash | unavailable | busy |
-- unknown.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Shop = require(Shared:WaitForChild("Shop"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local Economy = require(script.Parent.Economy)
local Remotes = require(script.Parent.Remotes)

type Reply = { status: string }

local ShopService = {}

local budget: { [Player]: { at: number, n: number } } = {}
local busy: { [Player]: boolean } = {}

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

local function setPass(player: Player, key: string, owned: boolean)
	if key == "double" then
		player:SetAttribute("PassDouble", owned)
	elseif key == "vip" then
		player:SetAttribute("PassVip", owned)
		if owned then
			Economy.grantCosmetic(player, ShopConfig.vip.paint)
		end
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
		if pass.passId ~= 0 then
			local ok, owned = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.passId)
			end)
			if ok then
				setPass(player, key, owned == true)
			else
				warn(`[Shop] pass check failed for {player.Name}: {tostring(owned)}`)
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

-- Grants a pack once per purchase id. "ok" (granted now), "refused" (this
-- purchase was granted before), or "error" (not saved: try again later).
function ShopService.grantPack(player: Player, purchaseId: string, pack: ShopConfig.CashPack): string
	return Economy.transact(player, function(p: any): boolean
		return Shop.grant(p, purchaseId, pack) == "granted"
	end)
end

local function processReceipt(info: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local pack = Shop.packByProduct(info.ProductId)
	if not pack then
		warn(`[Shop] receipt for an unknown product {tostring(info.ProductId)}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local outcome = ShopService.grantPack(player, tostring(info.PurchaseId), pack)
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
		return { status = "done" }
	elseif outcome == "refused" then
		return { status = if Economy.ownsCar(player, carId) then "owned" else "cash" }
	end
	return { status = "unavailable" }
end

local function action(player: Player, what: any, a: any): Reply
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
		elseif what == "testBuy" and RunService:IsStudio() then
			local pack = if type(a) == "string" then Shop.pack(a) else nil
			if not pack then
				return { status = "unknown" }
			end
			local outcome = ShopService.grantPack(player, "studio_" .. HttpService:GenerateGUID(false), pack)
			return { status = if outcome == "ok" then "done" else "unavailable" }
		elseif what == "testPass" and RunService:IsStudio() then
			if type(a) ~= "string" or not ShopConfig.passes[a] then
				return { status = "unknown" }
			end
			local attr = if a == "double" then "PassDouble" else "PassVip"
			setPass(player, a, player:GetAttribute(attr) ~= true)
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
			setPass(player, key, true)
		end
	end)
	remotes.ShopAction.OnServerInvoke = function(player: Player, what: any, a: any): any
		local ok, reply = pcall(action, player, what, a)
		return if ok then reply else { status = "unavailable" }
	end
	local previous = Economy.onLoaded
	Economy.onLoaded = function(player: Player, canSave: boolean)
		if previous then
			task.spawn(previous, player, canSave)
		end
		-- After the profile, so the VIP's paint lands on the loaded one.
		checkPasses(player)
	end
	local function joined(player: Player)
		player:SetAttribute("PassDouble", false)
		player:SetAttribute("PassVip", false)
		task.spawn(checkPolicy, player)
	end
	Players.PlayerAdded:Connect(joined)
	for _, player in Players:GetPlayers() do
		joined(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		budget[player] = nil
		busy[player] = nil
	end)
end

return ShopService
