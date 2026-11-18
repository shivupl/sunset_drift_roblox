--!strict
-- The free daily case (Cases; docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Daily case"). The owner, 2026-11-05: "Daily case with streak. Straight
-- D1/D7 mechanic". Free and earned, so Roblox's paid-random-item rules do
-- not apply; the odds are shown in the case all the same. Nothing paid may
-- ever change them. TUNING.md "CaseConfig".
local CaseConfig = {}

CaseConfig.tiers = { "common", "uncommon", "rare", "epic", "legendary" }

CaseConfig.tierNames = {
	common = "COMMON",
	uncommon = "UNCOMMON",
	rare = "RARE",
	epic = "EPIC",
	legendary = "LEGENDARY",
} :: { [string]: string }

-- Desert colours, not the usual grey-green-blue: green means "yours" in
-- this UI (UI_SYSTEM.md), so no tier is green; legendary is the sodium of
-- prices and the chosen thing.
CaseConfig.tierColors = {
	common = Color3.fromHex("#B9AE9C"),
	uncommon = Color3.fromHex("#5FB3B3"),
	rare = Color3.fromHex("#5C8FE0"),
	epic = Color3.fromHex("#B06CE0"),
	legendary = Color3.fromHex("#FFBA5C"),
} :: { [string]: Color3 }

-- Percentages on day 1 of the streak (the owner's guide).
CaseConfig.baseOdds = { common = 60, uncommon = 25, rare = 11, epic = 3.5, legendary = 0.5 } :: { [string]: number }

-- Each streak day after the first multiplies every tier above common by
-- 1 + streakStep x (day - 1); common takes what is left (the guide: "day 2
-- +10%, day 3 +20%"). Up: a streak is worth more.
CaseConfig.streakStep = 0.1
CaseConfig.cycleDays = 7
-- The last day of the cycle draws only from this tier up, in the base ratio.
CaseConfig.floorTier = "rare"

-- The day turns at midnight in Riyadh.
CaseConfig.resetUtcOffsetHours = 3

-- Testing (the owner, 2026-11-18: "for testing purposes make the daily cases
-- unlimited"): in Studio the free case opens as often as you like. The day is
-- not marked as claimed and the streak does not move, so OPEN stays ready;
-- the roll, the grant and the scrap are as ever. Studio only: a live server
-- keeps one a day whatever this says. false brings the limit back to Studio.
CaseConfig.unlimitedInStudio = true

-- A duplicate's scrap by tier, and crafting a chosen item costs this many
-- duplicates of its tier (the guide: "10 duplicates -> 1 chosen Rare").
CaseConfig.scrap = { common = 5, uncommon = 15, rare = 50, epic = 150, legendary = 500 } :: { [string]: number }
CaseConfig.craftDuplicates = 10

-- Drops at this tier and up are told to the whole server in chat.
CaseConfig.announceTier = "legendary"

-- Every item the case can drop, by tier: every cosmetic but the stock ones,
-- the tyres (drift styles change the handling) and the VIP's paint. Graded
-- by the old cash price and the rare flag; three paints exist only here.
CaseConfig.items = {
	-- Common
	paint_pearl = "common",
	paint_sand = "common",
	paint_black = "common",
	paint_silver = "common",
	paint_gunmetal = "common",
	paint_olive = "common",
	finish_gloss = "common",
	rims_black = "common",
	rims_gunmetal = "common",
	rims_white = "common",
	head_xenon = "common",
	head_yellow = "common",
	tail_deep = "common",
	tint_light = "common",
	exhaust_single = "common",
	-- Uncommon
	paint_sodium = "uncommon",
	paint_green = "uncommon",
	paint_red = "uncommon",
	paint_blue = "uncommon",
	paint_clay = "uncommon",
	paint_teal = "uncommon",
	paint_gulf = "uncommon",
	finish_matte = "uncommon",
	rims_red = "uncommon",
	rims_chrome = "uncommon",
	head_amber = "uncommon",
	head_ice = "uncommon",
	tail_smoked = "uncommon",
	decal_hajwala = "uncommon",
	decal_sunset = "uncommon",
	decal_tarat = "uncommon",
	decal_natl = "uncommon",
	decal_white = "uncommon",
	tint_dark = "uncommon",
	exhaust_twin = "uncommon",
	flame_crackle = "uncommon",
	-- Rare
	paint_gold = "rare",
	paint_violet = "rare",
	paint_rose = "rare",
	finish_metallic = "rare",
	rims_bronze = "rare",
	rims_champagne = "rare",
	decal_gradient = "rare",
	exhaust_oval = "rare",
	exhaust_quad = "rare",
	tint_limo = "rare",
	flame_twostep = "rare",
	-- Epic
	rims_gold = "epic",
	exhaust_titanium = "epic",
	flame_blue = "epic",
	paint_frost = "epic", -- case only
	paint_oud = "epic", -- case only
	-- Legendary
	finish_chrome = "legendary",
	paint_mirage = "legendary", -- case only
} :: { [string]: string }

-- Remote calls a player may make per second.
CaseConfig.actionsPerSecond = 2

return CaseConfig
