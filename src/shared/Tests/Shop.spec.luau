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
	-- The Kamri players see is kamri07, the catalog's default car (kamri is
	-- the hidden generated body); a player spawns in it, so it must be free.
	t.eq(Shop.carPrice("kamri07"), 0, "cars: the Kamri (kamri07) is a starter")
	t.eq(Shop.carPrice(ConfigLoader.resolveCarId(nil)), 0, "cars: the catalog's default car is a starter")
	t.eq(Shop.carPrice("hatch"), 0, "cars: the Hatch is a starter")
	t.eq(Shop.carPrice("batrol"), 250000, "cars: the Batrol is the top car")
	t.eq(Shop.carPrice("some_new_car"), ShopConfig.newCarPrice, "cars: a car not listed costs the default")
	t.ok(Shop.ownsCar({}, "kamri07"), "cars: everyone owns the starters")
	t.ok(not Shop.ownsCar({}, "batrol"), "cars: nobody owns the rest at first")
	t.ok(Shop.ownsCar({ "batrol" }, "batrol"), "cars: a bought car is owned")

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
