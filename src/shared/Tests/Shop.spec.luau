--!strict
-- The shop's rules (Shop, ShopConfig; the monetization design, "Economy"
-- and "Store"): what cars cost, the VIP's discount, no cash for sale, and
-- a receipt granted once.
local Shared = script.Parent.Parent
local Shop = require(Shared.Shop)
local ShopConfig = require(Shared.ShopConfig)
local ConfigLoader = require(Shared.ConfigLoader)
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
	t.eq(Shop.carPrice("some_new_car"), ShopConfig.newCarPrice, "cars: a car not listed costs the default")
	t.ok(not Shop.ownsCar({}, "batrol"), "cars: nobody owns the rest at first")
	t.ok(Shop.ownsCar({ "batrol" }, "batrol"), "cars: a bought car is owned")
	t.ok(Shop.ownsCar({}, "kamri"), "cars: the hidden generated Kamri stays free")

	t.eq(Shop.price(10000, false), 10000, "vip: no pass, full price")
	t.eq(Shop.price(10000, true), 8500, "vip: 15 % off")
	t.eq(Shop.price(0, true), 0, "vip: free stays free")

	-- Cash is never sold (the owner, 2026-11-11: "Direct items and passes").
	t.eq((ShopConfig :: any).cashPacks, nil, "no cash packs")
	for key, pass in ShopConfig.passes do
		t.ok(pass.robux > 0, `passes: {key} priced`)
	end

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
