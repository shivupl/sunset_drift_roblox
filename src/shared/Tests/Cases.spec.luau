--!strict
-- The daily case's rules (Cases, CaseConfig;
-- docs/superpowers/specs/2026-11-05-monetization-design.md, "Daily case"):
-- the day it counts by, the streak and its grace, the odds by streak day
-- (always 100 %, day 7 Rare or better), the roll, what can drop (no
-- tyres, no stock), and scrap.
local Shared = script.Parent.Parent
local Cases = require(Shared.Cases)
local CaseConfig = require(Shared.CaseConfig)
local CosmeticsConfig = require(Shared.CosmeticsConfig)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	-- The day: midnight in Riyadh (UTC+3) starts it.
	local d0 = Cases.day(21 * 3600 - 1) -- 23:59:59 Riyadh
	local d1 = Cases.day(21 * 3600) -- 00:00 Riyadh
	t.eq(d1, d0 + 1, "day: a new day at midnight Riyadh time")
	t.eq(Cases.day(21 * 3600 + 86399), d1, "day: the same until the next midnight")

	-- The streak.
	local s = Cases.newState()
	local ok, s1 = Cases.claim(s, 100)
	t.ok(ok and s1.streak == 1 and s1.last == 100, "streak: the first claim is day 1")
	local again = Cases.claim(s1, 100)
	t.ok(not again, "streak: one case a day")
	local _, s2 = Cases.claim(s1, 101)
	t.eq(s2.streak, 2, "streak: the next day adds one")
	local _, s3 = Cases.claim(s2, 103)
	t.ok(s3.streak == 3 and not s3.grace, "streak: one missed day uses the grace and keeps the streak")
	local _, s4 = Cases.claim(s3, 105)
	t.eq(s4.streak, 1, "streak: a second miss with the grace gone starts again")
	t.ok(s4.grace, "streak: a new streak has its grace back")
	local _, gone = Cases.claim(s2, 104)
	t.eq(gone.streak, 1, "streak: two missed days start again")
	-- The grace comes back on day 7.
	local run = Cases.newState()
	local day = 200
	_, run = Cases.claim(run, day)
	day += 2 -- a miss: grace used
	_, run = Cases.claim(run, day)
	t.ok(not run.grace, "streak: grace spent")
	for _i = 3, 7 do
		day += 1
		_, run = Cases.claim(run, day)
	end
	t.eq(Cases.cycleDay(run.streak), 7, "streak: on day 7")
	t.ok(run.grace, "streak: day 7 gives the grace back")
	day += 1
	_, run = Cases.claim(run, day)
	t.eq(Cases.cycleDay(run.streak), 1, "streak: day 8 is day 1 of the next week")
	t.eq(run.streak, 8, "streak: the count itself keeps going")

	-- The odds.
	for d = 1, 7 do
		local o = Cases.odds(d)
		local sum = 0
		for _, tier in CaseConfig.tiers do
			sum += o[tier]
			t.ok(o[tier] >= 0, `odds: day {d} {tier} not negative`)
		end
		t.near(sum, 100, 1e-6, `odds: day {d} sums to 100`)
	end
	t.near(Cases.odds(1).common, 85, 1e-9, "odds: day 1 is the base")
	t.near(Cases.odds(1).legendary, 0.5, 1e-9, "odds: day 1 legendary 0.5 %")
	t.near(Cases.odds(6).rare, 16.5, 1e-9, "odds: day 6 is +50 % on every tier above common")
	t.near(Cases.odds(6).common, 77.5, 1e-9, "odds: day 6 common takes what is left")
	t.ok(Cases.odds(3).rare > Cases.odds(2).rare, "odds: the streak raises them day by day")
	local o7 = Cases.odds(7)
	t.eq(o7.common, 0, "odds: day 7 no common")
	t.near(o7.rare + o7.epic + o7.legendary, 100, 1e-6, "odds: day 7 rare or better")
	t.near(o7.legendary, 0.5 / 15 * 100, 1e-6, "odds: day 7 in the base ratio")

	-- The roll: u walks the tiers in order.
	local o = Cases.odds(1)
	t.eq(Cases.rollTier(o, 0), "common", "roll: the bottom is common")
	t.eq(Cases.rollTier(o, 0.8499), "common", "roll: under 85 % is common")
	t.eq(Cases.rollTier(o, 0.85), "rare", "roll: from 85 % rare")
	t.eq(Cases.rollTier(o, 0.9999), "legendary", "roll: the top is legendary")
	t.eq(Cases.rollTier(o7, 0), "rare", "roll: day 7 never under rare")

	-- A rarity that is only shown never puts its item in the case.
	for id, tier in CaseConfig.shown do
		t.ok(CosmeticsConfig.find(id) ~= nil, `shown: {id} is a real cosmetic`)
		t.ok(table.find(CaseConfig.tiers, tier) ~= nil, `shown: {id} has a real tier`)
		t.ok(Cases.tierOf(id) == nil, `shown: {id} is not a case drop`)
	end

	-- What can drop.
	local all = 0
	for _, tier in CaseConfig.tiers do
		local pool = Cases.pool(tier)
		t.ok(#pool > 0, `pool: {tier} has items`)
		all += #pool
		for _, id in pool do
			local item = CosmeticsConfig.find(id)
			t.ok(item ~= nil, `pool: {id} is a real cosmetic`)
			if item then
				t.ok(item.category ~= "tyre", `pool: {id} is not a tyre (tyres are handling)`)
				t.ok(not CosmeticsConfig.isStock(id), `pool: {id} is not stock`)
				t.ok(not item.vipOnly, `pool: {id} is not the VIP's`)
			end
			t.eq(Cases.tierOf(id), tier, `pool: {id} knows its tier`)
		end
		t.eq(Cases.pick(tier, 0), pool[1], `pick: {tier} u=0 is the first`)
		t.eq(Cases.pick(tier, 0.99999), pool[#pool], `pick: {tier} u~1 is the last`)
	end
	t.ok(all >= 40, `pool: the case holds the cosmetics ({all})`)
	t.eq(Cases.tierOf("rims_stock"), nil, "pool: stock is not in the case")

	for name, ids in (CaseConfig.front :: any) :: { [string]: { string } } do
		for _, id in ids do
			t.ok(Cases.tierOf(id) ~= nil, `front: the case holds {id} ({name})`)
		end
	end

	-- Scrap.
	t.eq(Cases.scrapFor("common"), 5, "scrap: a common duplicate")
	t.eq(Cases.scrapFor("legendary"), 500, "scrap: a legendary duplicate")
	t.eq(Cases.craftCost("rare"), 500, "craft: ten rare duplicates make a rare")
end
