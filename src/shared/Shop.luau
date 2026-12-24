--!strict
-- The shop's rules, pure (ShopConfig; Shop.spec): car prices and
-- ownership, the VIP's discount, and granting a Robux receipt once. What
-- is on the store's shelf is Store's.
local CarLook = require(script.Parent.CarLook)
local ShopConfig = require(script.Parent.ShopConfig)

local Shop = {}

function Shop.carPrice(carId: string): number
	local p = ShopConfig.cars[carId]
	return if p == nil then ShopConfig.newCarPrice else p
end

-- common | rare | epic | legendary, by what it costs.
function Shop.carClass(carId: string): string
	local price = Shop.carPrice(carId)
	local out = "common"
	for _, c in ShopConfig.carClasses do
		if price >= c.from then
			out = c.id
		end
	end
	return out
end

-- A car as the dealership lists it: `price` what this player pays.
export type Listed = { id: string, price: number, pack: string?, owned: boolean? }

-- The dealership's list in an order, a new table: `low` the cheapest first,
-- `high` the dearest, `reach` what the cash in hand buys (the best of it
-- first), then the nearest to it (Shop.forYou's).
-- Whatever the order: the cars only a pack has lead it (nothing else shows
-- them), and the player's own come last (the owner, 2026-12-16: "show the
-- ones i already own but at the end of the menu").
-- (`T` is a Listed with more of its own.)
function Shop.sortCars<T>(cars: { T }, how: string, cash: number): { T }
	local out: { any } = table.clone(cars) :: any
	local at: { [string]: number } = {}
	for i, c in out do
		at[c.id] = i
	end
	local function group(c: Listed): number
		return if c.owned then 3 elseif c.pack then 1 else 2
	end
	table.sort(out, function(a: Listed, b: Listed)
		local ga, gb = group(a), group(b)
		if ga ~= gb then
			return ga < gb
		end
		if a.price ~= b.price and ga ~= 1 then
			if how == "high" then
				return a.price > b.price
			end
			if how == "reach" then
				local ha, hb = a.price <= cash, b.price <= cash
				if ha ~= hb then
					return ha
				end
				if ha then
					return a.price > b.price
				end
			end
			return a.price < b.price
		end
		return at[a.id] < at[b.id]
	end)
	return out
end

-- The dealership's list cut into shelves, dearest class first: the packs'
-- cars, then legendary down to common, then the player's own. Empty ones are
-- left out; within one, the dearest first.
export type Shelf<T> = { id: string, cars: { T } }
function Shop.shelves<T>(cars: { T }): { Shelf<T> }
	local by: { [string]: { T } } = {}
	for _, c in Shop.sortCars(cars, "high", 0) do
		local car: any = c
		local id = if car.owned then "owned" elseif car.pack then "pack" else Shop.carClass(car.id)
		local shelf = by[id]
		if not shelf then
			shelf = {}
			by[id] = shelf
		end
		table.insert(shelf, c)
	end
	local out: { Shelf<T> } = {}
	local order = { "pack" }
	for i = #ShopConfig.carClasses, 1, -1 do
		table.insert(order, ShopConfig.carClasses[i].id)
	end
	table.insert(order, "owned")
	for _, id in order do
		if by[id] then
			table.insert(out, { id = id, cars = by[id] })
		end
	end
	return out
end

-- What to show a player with `cash`: the cars it buys, the best first; the
-- next few past it, the nearest first; the packs' cars.
function Shop.forYou<T>(cars: { T }, cash: number): { Shelf<T> }
	local can: { T }, near: { T }, pack: { T } = {}, {}, {}
	for _, c in Shop.sortCars(cars, "reach", cash) do
		local car: any = c
		if car.owned then
			continue
		elseif car.pack then
			table.insert(pack, c)
		elseif car.price <= cash then
			if #can < ShopConfig.bestBuys then
				table.insert(can, c)
			end
		elseif #near < ShopConfig.nextUp then
			table.insert(near, c)
		end
	end
	local out: { Shelf<T> } = {}
	local function add(id: string, list: { T })
		if #list > 0 then
			table.insert(out, { id = id, cars = list })
		end
	end
	add("can", can)
	add("near", near)
	add("pack", pack)
	return out
end

-- The car the dealership opens on: the best the cash in hand buys, else the
-- nearest to it, so what is on the platform is always the next car to have.
-- Not a pack's (it has no cash price), and one's own only when nothing else
-- is left.
function Shop.firstCar(list: { any }, cash: number): string?
	local cars: { Listed } = list
	local best: Listed? = nil
	for _, c in cars do
		if c.owned or c.pack then
			continue
		end
		local b = best
		if not b then
			best = c
		elseif c.price <= cash then
			if b.price > cash or c.price > b.price then
				best = c
			end
		elseif b.price > cash and c.price < b.price then
			best = c
		end
	end
	local b = best or cars[1]
	return if b then b.id else nil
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

-- The pack a car comes with, when only a pack has it (ShopConfig.packs).
function Shop.packOf(carId: string): string?
	for id, pack in ShopConfig.packs do
		if pack.car == carId then
			return id
		end
	end
	return nil
end

-- Whether cash earned at `now` (os.time seconds) counts double: the 2x Cash
-- pass, or a pack's time still running. Never more than double.
function Shop.doubled(pass: boolean, boostUntil: number, now: number): boolean
	return pass or now < boostUntil
end

-- What a pack's car arrives wearing: its parts, and the pieces it comes
-- without.
function Shop.packLook(pack: ShopConfig.Pack): { [string]: string }
	local look = table.clone(pack.look)
	local off: { string } = pack.off or {}
	for _, slot in off do
		look[slot] = CarLook.OFF
	end
	return look
end

-- Puts a pack on a profile. The car and the parts are made good whenever
-- one is missing (a pack that gains a part later gives it to its owners);
-- the 2x time and the car's look come once, with the pack itself. Mutates
-- `p` and returns whether anything changed.
type PackProfile = { cars: { string }, cosmetics: { string }, looks: { [string]: any }, packs: { string }, boostUntil: number }
function Shop.grantPack(p: PackProfile, packId: string, now: number): boolean
	local pack = ShopConfig.packs[packId]
	if not pack then
		return false
	end
	local changed = false
	if not table.find(p.cars, pack.car) then
		table.insert(p.cars, pack.car)
		changed = true
	end
	for _, id in pack.look do
		if not table.find(p.cosmetics, id) then
			table.insert(p.cosmetics, id)
			changed = true
		end
	end
	if not table.find(p.packs, packId) then
		table.insert(p.packs, packId)
		p.boostUntil = math.max(p.boostUntil, now) + pack.boost
		if p.looks[pack.car] == nil then
			p.looks[pack.car] = Shop.packLook(pack)
		end
		changed = true
	end
	return changed
end

-- Takes a pack back off a profile, so that buying it can be tried again
-- (testers and Studio only: ShopService). Whether anything was there.
function Shop.dropPack(p: PackProfile, packId: string): boolean
	local pack = ShopConfig.packs[packId]
	if not pack or not table.find(p.packs, packId) then
		return false
	end
	local function drop(list: { string }, id: string)
		local at = table.find(list, id)
		if at then
			table.remove(list, at)
		end
	end
	drop(p.packs, packId)
	drop(p.cars, pack.car)
	for _, id in pack.look do
		drop(p.cosmetics, id)
	end
	p.looks[pack.car] = nil
	p.boostUntil = 0
	return true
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
