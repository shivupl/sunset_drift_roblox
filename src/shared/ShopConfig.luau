--!strict
-- What cars cost and the passes
-- (docs/superpowers/specs/2026-11-05-monetization-design.md; the store's
-- shelf is StoreConfig, docs/superpowers/specs/2026-11-11-store-design.md).
-- TUNING.md "Shop" says which way to move each. Tune with testers before
-- launch: a price is easy to lower and hard to raise.
local ShopConfig = {}

-- Cars, in cash (the owner's guide, 2026-11-05: "Second car 25,000 ~1.5 h,
-- mid-tier 80,000 ~5 h, top car 250,000 ~15 h"; a good hour earns about
-- 16,000 by the guide, two to three times that measured: TUNING.md "Shop").
-- Before 5 Nov every car was free.
--
-- Re-priced for today's catalog, 2026-11-11 (the 5 Nov table still named
-- the old catalog's hatch, pickup and cruiser, and left the five cars of
-- the first-person search at newCarPrice): the same ladder, cheapest to
-- dearest by how much car it is. The builder's first guesses between the
-- guide's three anchors, for the owner to set. Shop.spec holds every car
-- on the menu to a price here.
--
-- 0: free to everyone, not a pick (the hidden generated Kamri only).
ShopConfig.cars = {
	kamri = 0,
	-- The three starters (below): free to whoever picks it, this to the rest.
	kamri07 = 20_000,
	sonatta = 20_000,
	akord = 20_000,
	kamri12 = 35_000,
	krownvik = 45_000,
	-- The owner's pick from the store, 2026-12-21: a first guess beside the
	-- Krown Vik Fleet (a newer police saloon), for the owner to set.
	kabris = 55_000,
	-- The owner's picks from the wider store search, 2026-12-22: first
	-- guesses for the owner to set. The Karolla beside the starters (a light
	-- old saloon), the Kamri Lux over the Kamri for its cabin, the Altema
	-- beside the Krown Vik, the Shabah (id ghawwasa) under the Kruzer 80 (a classic
	-- flagship).
	karolla = 25_000,
	kamrilux = 30_000,
	altema = 40_000,
	ghawwasa = 95_000,
	krownvikfleet = 60_000,
	-- The owner's pick from the store, 2026-12-21: a first guess under the
	-- Tahu (a working pickup, not a big SUV), for the owner to set.
	hailuks = 75_000,
	tahu = 90_000,
	kruzer80 = 120_000,
	lekzas = 160_000,
	kruzer300 = 200_000,
	batrol = 250_000,
} :: { [string]: number }

-- The starter cars: a new player picks one of these, free, before
-- anything else (client Welcome; ShopAction "starter"). The owner,
-- 2026-11-11, of Driving Empire's "Choose a starter vehicle to begin!":
-- "i like a lot of the aspects of these games - some examples are the
-- 'chose your starter car' type stuff. for mine i want ... 1. chose
-- starter car". Three sedans, the cars hajwala is done in, the catalog's
-- default (the Kamri) among them. The two not picked are bought at their
-- price above, like any car. Order: as the welcome shows them.
ShopConfig.starters = { "kamri07", "sonatta", "akord" }

-- Renting and test drives at the dealership (the owner, 2026-12-10: "add a
-- buy rent and test drive option"). A rental is the car to drive, as if
-- owned, for `minutes` of real time from the moment it is paid (it runs on
-- while you are away, so a rental is never held over); renting it again
-- before then adds the minutes on. It costs `share` of the car's price,
-- rounded to `round`, never under `least`, with the VIP's discount. The
-- builder's guesses for the owner to set: 5 % for half an hour is the
-- Batrol for 12,500, about 45 minutes of the guide's earning rate
-- (16,000 an hour), a Kamri SE for 1,750. Raise `share` if renting the top
-- car beats saving for it; lower `minutes` to make it a taste.
ShopConfig.rent = {
	share = 0.05,
	minutes = 30,
	round = 250,
	least = 1_000,
}
-- A test drive: free, the car for `seconds`, then it is taken back and the
-- dealership opens on it again (as GTA's do). The same car may be tried
-- again `again` seconds after its last drive ended (others at once).
ShopConfig.testDrive = {
	seconds = 120,
	again = 300,
}

-- A car the catalog gains before it is priced here.
ShopConfig.newCarPrice = 50_000

-- Robux passes. passId 0: not created yet in the Creator Dashboard; the
-- store hides it in a live game, and in Studio it can be test-bought.
--
-- No cash packs (the owner, 2026-11-11, of the 5 Nov build's five packs
-- against ref/STORE_DESIGN.md's "one earned currency, plus Robux priced
-- directly": "Direct items and passes"). Cash is only ever earned, so
-- nothing cash buys (plates, tyres, cars) can be bought with Robux through
-- it, and no cash-priced thing counts as paid. Robux buys looks (the
-- store's Robux drops and sets: CosmeticsConfig `robux`, StoreConfig.sets)
-- and these passes.
export type Pass = { id: string, name: string, blurb: string, robux: number, passId: number }
ShopConfig.passes = {
	-- Not sold since 2026-12-22: the packs carry 2x cash for a time, and a
	-- 2x for good would undercut them and the timed boosts to come. The
	-- server still honours it (PassDouble).
	double = { id = "double", name = "2x Cash", blurb = "Every slide banks double", robux = 129, passId = 0 },
	starter = { id = "starter", name = "Starter", blurb = "Kamri Lux, dressed, and 3 days of 2x cash", robux = 149, passId = 0 },
	-- "VIP", not the guide's "Premium": Premium is Roblox's own subscription.
	vip = {
		id = "vip",
		name = "VIP",
		blurb = "The Shabah, dressed, 2 weeks of 2x cash, 20% off all cars, +1,500 cash with every daily case",
		robux = 499,
		passId = 0,
	},
} :: { [string]: Pass }

-- The VIP's perks. None touches the daily case's roll: a paid change to a
-- random reward makes it a paid random item (Roblox's policy: odds and the
-- restricted-user rules).
ShopConfig.vip = {
	-- Off the cash price of cars and of renting them. The owner, 2026-12-22:
	-- "what about 20% off all cars"; 15 % off cars and parts until then.
	-- The chat tag went the same day ("vip chat tag dont matter").
	discount = 0.2,
	dailyCash = 1_500, -- added to each daily case claimed
}

-- What the two packs hold (the owner's sheet of 2026-12-22, "yes please
-- build both packs"). A pack is a pass bought once: its car, its parts and
-- its 2x cash time land together, once (Shop.grantPack), and the car
-- arrives wearing the parts, as the pack's showroom shows it.
--   car    only this pack has it: the dealership neither sells nor rents
--          it (a test drive stays free)
--   look   a slot's item each; the parts are the player's for every car
--   off    the pieces its car comes without (CarLook.EXTRAS; free to put back
--          in the garage): the Lux's rear bumper, the owner, 2026-12-22, "it
--          could be cool without it" and, of the pack, "the missing bumper"
--   boost  seconds of 2x cash, real time from the purchase, added to any
--          still running, never multiplied with it
-- Items only VIP has are marked `vipOnly` in CosmeticsConfig.
export type Pack = { car: string, look: { [string]: string }, off: { string }?, boost: number }
ShopConfig.packs = {
	starter = {
		car = "kamrilux",
		look = { paint = "paint_silver", finish = "finish_metallic", rims = "rims_chrome", exhaust = "exhaust_twin" },
		off = { "bumper" },
		boost = 3 * 86400,
	},
	vip = {
		car = "ghawwasa",
		look = { paint = "paint_royalblack", rims = "rims_champagne", exhaust = "exhaust_titanium", tint = "tint_limo", flame = "flame_blue" },
		boost = 14 * 86400,
	},
} :: { [string]: Pack }
-- As the store lists them.
ShopConfig.packOrder = { "starter", "vip" }

ShopConfig.doubleCashMultiplier = 2

-- Purchase ids remembered per profile, so a receipt Roblox sends again is
-- not granted twice. Roblox retries an unanswered receipt for days; the
-- newest are what matter.
ShopConfig.receiptsKept = 100

-- Remote calls a player may make per second.
ShopConfig.actionsPerSecond = 2

return ShopConfig
