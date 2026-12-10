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

-- One of the cars a new player picks their first from (ShopConfig.starters).
function Shop.isStarter(carId: string): boolean
	return table.find(ShopConfig.starters, carId) ~= nil
end

-- `owned` is the profile's cars: the starter picked and the ones bought.
-- A car priced 0 is everyone's (the hidden generated Kamri).
function Shop.ownsCar(owned: { string }, carId: string): boolean
	return ShopConfig.cars[carId] == 0 or table.find(owned, carId) ~= nil
end

-- A cash price with the VIP's discount, rounded down to 100.
function Shop.price(base: number, vip: boolean): number
	if not vip or base <= 0 then
		return base
	end
	return math.floor(base * (1 - ShopConfig.vip.discount) / 100) * 100
end

-- What renting a car of this cash price costs (ShopConfig.rent): its share,
-- rounded, never under the least, the VIP's discount on top. 0 for a free car.
function Shop.rentPrice(base: number, vip: boolean): number
	if base <= 0 then
		return 0
	end
	local r = ShopConfig.rent
	local price = math.max(math.floor(base * r.share / r.round + 0.5) * r.round, r.least)
	if vip then
		price = math.max(math.floor(price * (1 - ShopConfig.vip.discount) / 50) * 50, 50)
	end
	return price
end

-- The rentals as the server publishes them (the player attribute Rentals):
-- "carId:until" pairs, `until` in os.time seconds, comma separated.
function Shop.rentalsText(rentals: { [string]: number }): string
	local parts = {}
	for id, untilT in rentals do
		table.insert(parts, `{id}:{math.floor(untilT)}`)
	end
	table.sort(parts)
	return table.concat(parts, ",")
end

function Shop.rentals(text: string): { [string]: number }
	local out: { [string]: number } = {}
	for _, pair in string.split(text, ",") do
		local id, t = string.match(pair, "^([%w_]+):(%d+)$")
		if id and t then
			out[id] = tonumber(t) :: number
		end
	end
	return out
end

-- Whether `carId` is rented at `now` (os.time seconds).
function Shop.rented(rentals: { [string]: number }, carId: string, now: number): boolean
	local t = rentals[carId]
	return t ~= nil and now < t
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
