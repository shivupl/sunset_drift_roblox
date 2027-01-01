--!strict
-- The shop's rules (Shop, ShopConfig; the monetization design, "Economy"
-- and "Store"): what cars cost, the VIP's discount, no cash for sale, and
-- a receipt granted once.
local Shared = script.Parent.Parent
local Shop = require(Shared.Shop)
local ShopConfig = require(Shared.ShopConfig)
local ConfigLoader = require(Shared.ConfigLoader)
local CosmeticsConfig = require(Shared.CosmeticsConfig)
local CarLook = require(Shared.CarLook)
local Store = require(Shared.Store)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	-- Starters (the owner, 2026-11-11: "chose starter car"): three to pick
	-- from, all in the catalog and on the menu, the catalog's default car
	-- among them, each with a price for whoever did not pick it. Nobody
	-- owns a car before picking; the one picked is owned like a bought one.
	local cars = ConfigLoader.catalog().cars
	t.eq(#ShopConfig.starters, 3, "starters: three to pick from")
	t.ok(table.find(ShopConfig.starters, ConfigLoader.resolveCarId(nil)) ~= nil, "starters: the catalog's default car is one")
	for _, id in ShopConfig.starters do
		t.ok(cars[id] ~= nil and not (cars[id] :: any).hidden, `starters: {id} is a car on the menu`)
		t.ok(Shop.isStarter(id), `starters: {id} can be picked`)
		t.ok(Shop.carPrice(id) > 0, `starters: {id} has a price for the others`)
		t.ok(not Shop.ownsCar({}, id), `starters: {id} is nobody's before the pick`)
	end
	t.ok(not Shop.isStarter("batrol"), "starters: the top car is not one")
	-- Every car on the menu is priced here, and no price is for a car that
	-- is gone (the 5 Nov table still had the old catalog's hatch and pickup).
	for id, entry in cars do
		t.ok(ShopConfig.cars[id] ~= nil, `cars: {id} is priced`)
		if not (entry :: any).hidden then
			t.ok(Shop.carPrice(id) > 0, `cars: {id} on the menu costs something`)
		end
	end
	for id in ShopConfig.cars do
		t.ok(cars[id] ~= nil, `cars: {id} is in the catalog`)
	end
	t.eq(Shop.carPrice("batrol"), 250000, "cars: the Batrol is the top car")
	-- The classes: every one has a car, and the dearest are the top's.
	local seen: { [string]: number } = {}
	for id, price in ShopConfig.cars do
		if price > 0 and not Shop.packOf(id) then
			local class = Shop.carClass(id)
			seen[class] = (seen[class] or 0) + 1
			t.ok(Shop.carPrice("batrol") >= price, `cars: {id} costs no more than the top car`)
		end
	end
	for _, c in ShopConfig.carClasses do
		t.ok((seen[c.id] or 0) > 0, `classes: some car is {c.id}`)
	end
	t.eq(Shop.carClass("batrol"), "legendary", "classes: the top car's")
	t.eq(Shop.carClass("sonatta"), "common", "classes: a starter's")
	-- The dealership's orders: a pack's cars first and one's own last in all.
	local lot: { any } = {
		{ id = "mine", price = 10, owned = true },
		{ id = "dear", price = 300 },
		{ id = "cheap", price = 20 },
		{ id = "packed", price = 90, pack = "VIP" },
		{ id = "mid", price = 100 },
	}
	local function order(how: string): string
		local ids: { string } = {}
		for _, c in Shop.sortCars(lot, how) do
			table.insert(ids, c.id)
		end
		return table.concat(ids, " ")
	end
	t.eq(order("low"), "packed cheap mid dear mine", "sort: the cheapest first")
	t.eq(order("high"), "packed dear mid cheap mine", "sort: the dearest first")
	t.eq(#Shop.sortCars({}, "low"), 0, "sort: nothing to sort")
	-- The garage's: by class, a pack's over them all, then by price.
	local function ranked(how: string): string
		local ids: { string } = {}
		for _, c in Shop.rankCars({ { id = "sonatta" }, { id = "krownvikfleet" }, { id = "ghawwasa" }, { id = "batrol" }, { id = "lekzas" }, { id = "kruzer300" } }, how) do
			table.insert(ids, c.id)
		end
		return table.concat(ids, " ")
	end
	local down = string.split(ranked("high"), " ")
	t.eq(down[1], "ghawwasa", "rank: a pack's car first")
	t.eq(down[2], "batrol", "rank: then the top car")
	t.eq(down[#down], "sonatta", "rank: a starter last")
	for i = 3, #down do
		t.ok(Shop.carPrice(down[i - 1]) >= Shop.carPrice(down[i]), `rank: {down[i]} costs no more than the one before`)
	end
	local up = string.split(ranked("low"), " ")
	t.eq(up[1], "sonatta", "rank: the plainest first the other way")
	t.eq(up[#up], "ghawwasa", "rank: a pack's car last the other way")
	t.eq(Shop.firstCar(lot, 150), "mid", "first car: the best the cash buys")
	t.eq(Shop.firstCar(lot, 100), "mid", "first car: to the last coin")
	t.eq(Shop.firstCar(lot, 5), "cheap", "first car: none in reach, the nearest")
	t.eq(Shop.firstCar({ lot[1] }, 5), "mine", "first car: all owned, the first listed")
	t.eq(Shop.firstCar({}, 5), nil, "first car: none")

	t.eq(Shop.carPrice("some_new_car"), ShopConfig.newCarPrice, "cars: a car not listed costs the default")
	t.ok(not Shop.ownsCar({}, "batrol"), "cars: nobody owns the rest at first")
	t.ok(Shop.ownsCar({ "batrol" }, "batrol"), "cars: a bought car is owned")
	t.ok(Shop.ownsCar({}, "kamri"), "cars: the hidden generated Kamri stays free")

	t.eq(Shop.price(10000, false), 10000, "vip: no pass, full price")
	t.eq(Shop.price(10000, true), 8000, "vip: 20 % off")
	t.eq(Shop.price(0, true), 0, "vip: free stays free")

	-- Renting (the owner, 2026-12-10: "add a buy rent and test drive
	-- option"): a share of the car's price, rounded, never under the least,
	-- the VIP's discount on top; the starters and free cars are never rented.
	local r = ShopConfig.rent
	t.ok(r.share > 0 and r.share < 0.5, "rent: a small share of the price")
	t.ok(r.minutes > 0, "rent: for some minutes")
	t.eq(Shop.rentPrice(250000, false), math.max(math.floor(250000 * r.share / r.round + 0.5) * r.round, r.least), "rent: the Batrol's share, rounded")
	t.ok(Shop.rentPrice(250000, true) < Shop.rentPrice(250000, false), "rent: the VIP pays less")
	t.ok(Shop.rentPrice(1000, false) >= r.least, "rent: never under the least")
	t.eq(Shop.rentPrice(0, false), 0, "rent: a free car is not rented")
	for id, price in ShopConfig.cars do
		if price > 0 then
			t.ok(Shop.rentPrice(price, false) < price, `rent: {id} rents for less than it costs`)
		end
	end
	t.ok(ShopConfig.testDrive.seconds > 0 and ShopConfig.testDrive.seconds <= 300, "test drive: a few minutes at most")
	t.ok(ShopConfig.testDrive.again >= 0, "test drive: a wait before the same car again")
	-- The rentals' attribute: "id:until" pairs, read back the same; a pair
	-- past its time is not a rental; junk is skipped.
	local text = Shop.rentalsText({ batrol = 1000, tahu = 2000 })
	local back = Shop.rentals(text)
	t.eq(back.batrol, 1000, "rentals: read back")
	t.eq(back.tahu, 2000, "rentals: both")
	t.eq(next(Shop.rentals("")), nil, "rentals: none")
	t.eq(next(Shop.rentals("x,:5,tahu:soon")), nil, "rentals: junk skipped")
	t.ok(Shop.rented(back, "batrol", 999), "rentals: rented before its time")
	t.ok(not Shop.rented(back, "batrol", 1000), "rentals: over at its time")
	t.ok(not Shop.rented(back, "lekzas", 0), "rentals: a car not rented")

	-- Cash is never sold (the owner, 2026-11-11: "Direct items and passes").
	t.eq((ShopConfig :: any).cashPacks, nil, "no cash packs")
	for key, pass in ShopConfig.passes do
		t.ok(pass.robux > 0, `passes: {key} priced`)
	end

	-- The packs (the owner's sheet, 2026-12-22): each has its pass, a car
	-- on the menu that is nobody's starter, and parts that are real, each in
	-- its own slot. The Kabris is the Starter's one exclusive.
	t.eq(#ShopConfig.packOrder, 2, "packs: two")
	t.eq(ShopConfig.passes.starter.robux, 149, "packs: the Starter's price")
	t.eq(ShopConfig.passes.vip.robux, 499, "packs: the VIP's price")
	for _, id in ShopConfig.packOrder do
		local pack = ShopConfig.packs[id]
		t.ok(pack ~= nil and ShopConfig.passes[id] ~= nil, `packs: {id} has its pass`)
		t.ok(cars[pack.car] ~= nil and not (cars[pack.car] :: any).hidden, `packs: {id}'s car is on the menu`)
		t.ok(not Shop.isStarter(pack.car), `packs: {id}'s car is not free to a new player`)
		t.eq(Shop.packOf(pack.car), id, `packs: {id}'s car knows its pack`)
		t.ok(not Shop.forCash(pack.car) and not Shop.isAside(pack.car), `packs: {id}'s car is not for cash`)
		t.ok(pack.boost > 0, `packs: {id} has 2x time`)
		for slot, itemId in pack.look do
			local item = CosmeticsConfig.find(itemId)
			t.ok(item ~= nil and (item.category :: string) == slot, `packs: {id}'s {itemId} goes in {slot}`)
			t.ok(table.find(CarLook.SLOTS, slot :: any) ~= nil, `packs: {slot} is a slot`)
			if item and id == "starter" then
				t.ok(Store.source(item) ~= "vip", `packs: the Starter's {itemId} can be bought too`)
			end
		end
	end
	for _, item in CosmeticsConfig.items do
		if item.vipOnly then
			t.eq(ShopConfig.packs.vip.look[item.category], item.id, `packs: {item.id} is in the VIP pack`)
		end
	end
	t.eq(Shop.packOf("batrol"), nil, "packs: the top car is bought for cash")
	t.ok(Shop.forCash("batrol") and Shop.forCash("kamri07"), "cars: the others are for cash")
	-- The Kamri Lux is set aside: no pack's, nor for cash, but still a car.
	for _, id in ShopConfig.aside do
		t.ok(cars[id] ~= nil and not Shop.isStarter(id), `aside: {id} is a car, and nobody's first`)
		t.ok(Shop.isAside(id) and not Shop.forCash(id) and Shop.packOf(id) == nil, `aside: {id} is not sold`)
		t.ok(Shop.ownsCar({ id }, id), `aside: {id} stays its owner's`)
	end
	t.ok(table.find(ShopConfig.aside, "kamrilux") ~= nil, "aside: the Kamri Lux")

	-- Granted once: the car, the parts, the look and the 2x time; again, and
	-- nothing moves; a part missing later is made good without more time.
	local vip = ShopConfig.packs.vip
	local q = { cars = { "kamri07" }, cosmetics = { "tint_limo" }, looks = {} :: { [string]: any }, packs = {} :: { string }, boostUntil = 0 }
	t.ok(Shop.grantPack(q, "vip", 1000), "grant: the first changes the profile")
	t.ok(Shop.ownsCar(q.cars, vip.car), "grant: the car")
	for _, itemId in vip.look do
		t.ok(table.find(q.cosmetics, itemId) ~= nil, `grant: {itemId}`)
	end
	t.eq(#q.cosmetics, 5, "grant: a part owned already is not doubled")
	t.eq(q.looks[vip.car].paint, vip.look.paint, "grant: the car wears the pack")
	-- A piece the car comes without is no part to own.
	local bare = Shop.packLook({ car = "kamrilux", look = { paint = "paint_silver" }, off = { "bumper" }, boost = 1 })
	t.eq(bare.bumper, CarLook.OFF, "grant: a piece it comes without is off")
	-- Whoever bought the Starter with the Lux in it keeps the Lux and gets the
	-- Kabris too, without more time.
	local early = { cars = { "kamrilux" }, cosmetics = {}, looks = {} :: { [string]: any }, packs = { "starter" }, boostUntil = 500 }
	t.ok(Shop.grantPack(early, "starter", 1000), "grant: the pack's new car is made good")
	t.ok(Shop.ownsCar(early.cars, "kamrilux") and Shop.ownsCar(early.cars, "kabris"), "grant: both of the Starter's cars")
	t.eq(early.boostUntil, 500, "grant: no second 2x for it")
	t.eq(early.looks.kabris and early.looks.kabris.paint, ShopConfig.packs.starter.look.paint, "grant: the new car comes dressed")
	early.looks.kabris = { paint = "paint_white" }
	Shop.grantPack(early, "starter", 2000)
	t.eq(early.looks.kabris.paint, "paint_white", "grant: and is left as its owner has it after that")
	t.eq(q.boostUntil, 1000 + vip.boost, "grant: 2x from now")
	t.ok(not Shop.grantPack(q, "vip", 5000), "grant: again changes nothing")
	t.eq(q.boostUntil, 1000 + vip.boost, "grant: no more time from a second look")
	table.remove(q.cosmetics, table.find(q.cosmetics, "flame_blue") :: number)
	q.looks[vip.car].paint = "paint_red"
	t.ok(Shop.grantPack(q, "vip", 9000), "grant: a missing part comes back")
	t.eq(q.boostUntil, 1000 + vip.boost, "grant: without more time")
	t.eq(q.looks[vip.car].paint, "paint_red", "grant: a look since changed is left")
	t.ok(Shop.grantPack(q, "starter", 2000), "grant: the other pack")
	t.eq(q.boostUntil, 1000 + vip.boost + ShopConfig.packs.starter.boost, "grant: its time goes on the end")
	t.ok(vip.look.paint == "paint_royalblack", "grant: the config is not the profile's")
	t.ok(not Shop.grantPack(q, "nothing", 1), "grant: an unknown pack")
	-- A tester gives one back: all of it goes, the rest stays, and it can be
	-- bought again.
	t.ok(Shop.dropPack(q, "vip"), "drop: the pack was there")
	t.ok(table.find(q.packs, "vip") == nil and not Shop.ownsCar(q.cars, vip.car), "drop: the pack and its car")
	for _, itemId in vip.look do
		t.ok(table.find(q.cosmetics, itemId) == nil, `drop: {itemId}`)
	end
	t.ok(q.looks[vip.car] == nil and q.boostUntil == 0, "drop: the car's look and the 2x time")
	t.ok(Shop.ownsCar(q.cars, "kamri07") and Shop.ownsCar(q.cars, ShopConfig.packs.starter.car), "drop: the other cars stay")
	t.ok(not Shop.dropPack(q, "vip"), "drop: again changes nothing")
	t.ok(Shop.grantPack(q, "vip", 3000) and q.boostUntil == 3000 + vip.boost, "drop: bought again, whole")

	t.ok(Shop.doubled(true, 0, 10), "2x: the pass")
	t.ok(Shop.doubled(false, 11, 10), "2x: a pack's time running")
	t.ok(not Shop.doubled(false, 10, 10), "2x: over at its time")

	-- A receipt is granted once, and never takes away or doubles an item.
	local p = { cosmetics = { "paint_pearl" }, receipts = {} :: { string } }
	t.eq(Shop.grant(p, "r1", { "paint_lagoon", "paint_pearl" }), "granted", "receipt: first time granted")
	t.eq(#p.cosmetics, 2, "receipt: the new item, the owned one once")
	t.ok(table.find(p.cosmetics, "paint_lagoon") ~= nil, "receipt: the item")
	t.eq(Shop.grant(p, "r1", { "rims_rosegold" }), "duplicate", "receipt: the same purchase again is not")
	t.eq(#p.cosmetics, 2, "receipt: nothing from the repeat")
	for i = 1, ShopConfig.receiptsKept + 10 do
		Shop.grant(p, "x" .. i, { "paint_lagoon" })
	end
	t.eq(#p.receipts, ShopConfig.receiptsKept, "receipt: only the last ones kept")
	t.eq(p.receipts[#p.receipts], "x" .. (ShopConfig.receiptsKept + 10), "receipt: the newest last")
end
