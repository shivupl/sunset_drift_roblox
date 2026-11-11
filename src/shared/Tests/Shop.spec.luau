--!strict
-- The store's rules (Shop, ShopConfig; the monetization design, "Economy"
-- and "Store"): what cars cost, the VIP's discount, the packs, and a
-- receipt granted once.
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

	-- Every pack and pass has a price, and the packs grow with the Robux.
	local last = 0
	for _, pack in ShopConfig.cashPacks do
		t.ok(pack.robux > 0 and pack.cash > 0, `packs: {pack.id} priced`)
		t.ok(pack.cash / pack.robux >= last, `packs: {pack.id} at least as much cash per Robux as the one before`)
		last = pack.cash / pack.robux
		t.eq(Shop.pack(pack.id), pack, `packs: {pack.id} found by id`)
	end
	t.eq(Shop.pack("nope"), nil, "packs: an unknown id is nil")

	-- A receipt is granted once.
	local p = { cash = 100, receipts = {} }
	local pack = ShopConfig.cashPacks[1]
	t.eq(Shop.grant(p, "r1", pack), "granted", "receipt: first time granted")
	t.eq(p.cash, 100 + pack.cash, "receipt: the cash")
	t.eq(Shop.grant(p, "r1", pack), "duplicate", "receipt: the same purchase again is not")
	t.eq(p.cash, 100 + pack.cash, "receipt: the cash once")
	for i = 1, ShopConfig.receiptsKept + 10 do
		Shop.grant(p, "x" .. i, pack)
	end
	t.eq(#p.receipts, ShopConfig.receiptsKept, "receipt: only the last ones kept")
	t.eq(p.receipts[#p.receipts], "x" .. (ShopConfig.receiptsKept + 10), "receipt: the newest last")
end
