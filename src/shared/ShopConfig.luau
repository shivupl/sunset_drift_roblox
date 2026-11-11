--!strict
-- What cars cost and the passes
-- (docs/superpowers/specs/2026-11-05-monetization-design.md; the store's
-- shelf is StoreConfig, docs/superpowers/specs/2026-11-11-store-design.md).
-- TUNING.md "Shop" says which way to move each. Tune with testers before
-- launch: a price is easy to lower and hard to raise.
local ShopConfig = {}

-- Cars, in cash (the owner's guide, 2026-11-05: "Second car 25,000 ~1.5 h,
-- mid-tier 80,000 ~5 h, top car 250,000 ~15 h"; a good hour earns about
-- 16,000). 0 is a starter: everyone owns it. Before this every car was free.
-- The Kamri players see is kamri07, the catalog's default (the first car a
-- player spawns in); kamri is the hidden generated body, kept free too.
ShopConfig.cars = {
	kamri07 = 0,
	kamri = 0,
	hatch = 0,
	pickup = 25_000,
	krownvik = 45_000,
	krownvikfleet = 60_000,
	cruiser = 80_000,
	kruzer80 = 120_000,
	lekzas = 160_000,
	batrol = 250_000,
} :: { [string]: number }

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
	double = { id = "double", name = "2x Cash", blurb = "Every slide banks double, forever", robux = 129, passId = 0 },
	-- "VIP", not the guide's "Premium": Premium is Roblox's own subscription.
	vip = {
		id = "vip",
		name = "VIP",
		blurb = "VIP tag in chat, 15% off cars and parts, +1,500 cash with every daily case, the VIP paint",
		robux = 449,
		passId = 0,
	},
} :: { [string]: Pass }

-- The VIP's perks. None touches the daily case's roll: a paid change to a
-- random reward makes it a paid random item (Roblox's policy: odds and the
-- restricted-user rules).
ShopConfig.vip = {
	discount = 0.15, -- off cash prices of cars and cosmetics (not plates)
	dailyCash = 1_500, -- added to each daily case claimed
	paint = "paint_vip",
	tag = "VIP",
}

ShopConfig.doubleCashMultiplier = 2

-- Purchase ids remembered per profile, so a receipt Roblox sends again is
-- not granted twice. Roblox retries an unanswered receipt for days; the
-- newest are what matter.
ShopConfig.receiptsKept = 100

-- Remote calls a player may make per second.
ShopConfig.actionsPerSecond = 2

return ShopConfig
