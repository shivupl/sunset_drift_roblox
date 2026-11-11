--!strict
-- The store's rules, pure (ShopConfig; Shop.spec): car prices and
-- ownership, the VIP's discount, packs by id, and granting a receipt once.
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

function Shop.pack(id: string): ShopConfig.CashPack?
	for _, p in ShopConfig.cashPacks do
		if p.id == id then
			return p
		end
	end
	return nil
end

function Shop.packByProduct(productId: number): ShopConfig.CashPack?
	if productId == 0 then
		return nil
	end
	for _, p in ShopConfig.cashPacks do
		if p.productId == productId then
			return p
		end
	end
	return nil
end

-- Grants a pack's cash on a profile once per purchase id. Mutates `p`
-- (cash, receipts) and returns "granted", or "duplicate" with `p`
-- unchanged.
function Shop.grant(p: { cash: number, receipts: { string } }, purchaseId: string, pack: ShopConfig.CashPack): string
	if table.find(p.receipts, purchaseId) then
		return "duplicate"
	end
	p.cash += pack.cash
	table.insert(p.receipts, purchaseId)
	while #p.receipts > ShopConfig.receiptsKept do
		table.remove(p.receipts, 1)
	end
	return "granted"
end

return Shop
