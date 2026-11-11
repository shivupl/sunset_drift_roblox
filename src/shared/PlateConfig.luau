--!strict
-- Number plates: prices, timings and limits
-- (docs/superpowers/specs/2026-09-26-number-plates-design.md). TUNING.md,
-- "PlateConfig", says which way to move each.
local PlateConfig = {
	-- Price by style, then by how many digits the number has. First guesses,
	-- for the owner to set against how fast cash is earned. Saudi: spec §5,
	-- 2026-09-26. Dubai: higher, as Dubai numbers are the prestige market
	-- (docs/superpowers/specs/2026-09-27-dubai-plates-design.md).
	--
	-- Monetization (2026-11-05), with cash earned 10x faster: Saudi as the
	-- owner's guide ("4-digit 20,000 ~1.2 h, everyone gets one; 3-digit
	-- 60,000 ~4 h; 2-digit 180,000 ~11 h, status; 1-digit 500,000 ~31 h, the
	-- flex"), the other styles by the same ratios (2 digits x0.9, 3 x0.8).
	prices = {
		SA = { [1] = 500_000, [2] = 180_000, [3] = 60_000, [4] = 20_000 },
		DU = { [1] = 1_000_000, [2] = 360_000, [3] = 120_000, [4] = 40_000, [5] = 15_000 },
		-- Abu Dhabi and Kuwait: 2026-09-27-abu-dhabi-kuwait-plates-design.md.
		AD = { [1] = 900_000, [2] = 315_000, [3] = 100_000, [4] = 35_000, [5] = 12_000 },
		KW = { [1] = 600_000, [2] = 225_000, [3] = 72_000, [4] = 30_000, [5] = 10_000 },
	} :: { [string]: { [number]: number } },
	-- Three identical letters (Saudi AAA) or all digits identical (77, 7777) cost this many times the price.
	repeatMultiplier = 2,
	-- Seconds a purchase holds a plate while the cash is taken; after this
	-- anyone may claim it (spec §4). Long enough for a slow profile write.
	pendingSeconds = 120,
	-- A server remembers whether a plate is free for this long, so typing
	-- in the search box does not read the store on every key (spec §4).
	availabilityCacheSeconds = 30,
	-- The availability cache is cleared once it holds this many entries
	-- (fix 2, 2026-09-27 review): a player cycling through plate strings
	-- while searching would otherwise grow it for the life of the server,
	-- since entries only expire on the next read of that same key.
	availabilityCacheMax = 2000,
	-- Lines of ownership history kept on a plate key.
	historyLength = 5,
	-- Longest plate text a player may send, in bytes (Arabic is 2 per letter).
	maxInputBytes = 64,
	-- Remote calls a player may make per second; more get "busy". The client
	-- only asks PlateQuery after typing pauses, so 2/s is plenty (down from
	-- 4/s, controller's ruling 2026-09-27: pair with minReadBudget below).
	queriesPerSecond = 2,
	actionsPerSecond = 1,
	-- PlateQuery backs off to "busy" below this GetRequestBudgetForRequestType
	-- (GetAsync), on a live store only: keeps read budget for profile loads
	-- and plate settlement (buy/release/recover), which cannot wait for a
	-- search box (controller's ruling, 2026-09-27).
	minReadBudget = 30,
	-- Tries at a default plate nobody owns before keeping the last one
	-- (a default is never registered, so a clash is only cosmetic).
	defaultPicks = 3,
	-- How often an unfinished plate transaction is retried (seconds).
	retrySeconds = 30,
	-- The first plate's roll (client Welcome, PlateAction "roll"; the owner,
	-- 2026-11-11: "a license plate 'roll', a user selects what country plate
	-- they want for their first plate and then its like an rng thing to get
	-- a plate ... it rolls"). Free, once per player, never sold and never
	-- re-rolled for anything: a paid roll would be a paid random item.
	--   digits  by style, the share (%) of rolls that give a plate with that
	--           many digits. Mostly the style's cheapest tier, the one
	--           "everyone gets" (PlateConfig.prices), with a one in ten
	--           chance of the next tier up; the short plates stay things to
	--           buy. The welcome shows these shares. Each style's add to 100.
	--   tries   plates tried before giving up when a rolled one is taken.
	--   spinSeconds, spinPlates  the reel: how long it spins and how many
	--           plates pass (the won one is the last to stop).
	roll = {
		digits = {
			SA = { [4] = 90, [3] = 10 },
			DU = { [5] = 90, [4] = 10 },
			AD = { [5] = 90, [4] = 10 },
			KW = { [5] = 90, [4] = 10 },
		} :: { [string]: { [number]: number } },
		tries = 6,
		spinSeconds = 3.4,
		spinPlates = 26,
	},
	-- Cash a new profile starts with in Studio's fake store, so buying can
	-- be tried there. Never used on a live server.
	studioCash = 2_000_000,
	-- The plate sits this far out from its spot, so it never fights the
	-- body's recess for the same pixels (metres, before the car's scale).
	standoffM = 0.006,
	-- Plate part thickness (metres, before the car's scale).
	thicknessM = 0.01,
	-- Plates further than this from the camera are not drawn (studs).
	drawDistanceStuds = 150,
}

return PlateConfig
