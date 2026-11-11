--!strict
-- The shop's rules, pure (ShopConfig; Shop.spec): car prices and
-- ownership, the VIP's discount, and granting a Robux receipt once. What
-- is on the store's shelf is Store's.
local ShopConfig = require(script.Parent.ShopConfig)

local Shop = {}

function Shop.carPrice(carId: string): number
	local p = ShopConfig.cars[carId]
	return if p == nil then ShopConfig.newCarPrice else p
end

function Shop.isStarter(carId: string): boolean
	return ShopConfig.cars[carId] == 0
end

-- `owned` is the profile's bought cars; the starters are everyone's.
function Shop.ownsCar(owned: { string }, carId: string): boolean
	return Shop.isStarter(carId) or table.find(owned, carId) ~= nil
end

-- A cash price with the VIP's discount, rounded down to 100.
function Shop.price(base: number, vip: boolean): number
	if not vip or base <= 0 then
		return base
	end
	return math.floor(base * (1 - ShopConfig.vip.discount) / 100) * 100
end

-- Grants a Robux purchase's items on a profile once per purchase id.
-- Mutates `p` (cosmetics, receipts) and returns "granted", or "duplicate"
-- with `p` unchanged. An item owned already is left as it is (the purchase
-- still counts as granted: Roblox must be told it was).
function Shop.grant(p: { cosmetics: { string }, receipts: { string } }, purchaseId: string, items: { string }): string
	if table.find(p.receipts, purchaseId) then
		return "duplicate"
	end
	for _, id in items do
		if not table.find(p.cosmetics, id) then
			table.insert(p.cosmetics, id)
		end
	end
	table.insert(p.receipts, purchaseId)
	while #p.receipts > ShopConfig.receiptsKept do
		table.remove(p.receipts, 1)
	end
	return "granted"
end

return Shop
