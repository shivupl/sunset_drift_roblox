--!strict
-- The daily case's reel (CaseReel, CaseConfig.reel): it lands on what the
-- server rolled, its other cards come at the day's odds, and it runs one way
-- and stops where it says.
local Shared = script.Parent.Parent
local Cases = require(Shared.Cases)
local CaseConfig = require(Shared.CaseConfig)
local CaseReel = require(Shared.CaseReel)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	local R = CaseConfig.reel
	local rng = Random.new(7)
	local function random(): number
		return rng:NextNumber()
	end

	local wrong, repeats, unknown, short = 0, 0, 0, 0
	local seen: { [string]: number } = {}
	local cards = 0
	local odds = Cases.odds(1)
	for _ = 1, 300 do
		local tier = Cases.rollTier(odds, random())
		local winner = Cases.pick(tier, random()) :: string
		local reel = CaseReel.build(winner, odds, random)
		if reel.items[reel.win] ~= winner or CaseReel.at(reel, 1e3) ~= reel.win then
			wrong += 1
		end
		if #reel.items < reel.win + R.after or reel.from <= R.before then
			short += 1
		end
		for i, id in reel.items do
			local of = Cases.tierOf(id)
			if not of then
				unknown += 1
			elseif i ~= reel.win then
				cards += 1
				seen[of] = (seen[of] or 0) + 1
			end
			if i > 1 and reel.items[i - 1] == id then
				repeats += 1
			end
		end
	end
	t.eq(wrong, 0, "reel: it ends on the item the server rolled")
	t.eq(short, 0, "reel: cards stand on both sides of the pointer at both ends")
	t.eq(unknown, 0, "reel: every card is an item the case holds")
	t.eq(repeats, 0, "reel: no item twice in a row")
	for _, tier in CaseConfig.tiers do
		local share = (seen[tier] or 0) / cards * 100
		t.ok(math.abs(share - odds[tier]) < 1.5, `reel: {tier} goes by as often as it drops ({string.format("%.1f", share)} of {odds[tier]})`)
	end

	-- Day 7 has nothing common.
	local best = Cases.odds(CaseConfig.cycleDays)
	local seventh = CaseReel.build(Cases.pick("rare", 0) :: string, best, random)
	local common = 0
	for _, id in seventh.items do
		common += if Cases.tierOf(id) == "common" then 1 else 0
	end
	t.eq(common, 0, "reel: day 7's shows nothing it cannot give")

	-- The run.
	local reel = CaseReel.build(Cases.pick("epic", 0) :: string, odds, random)
	t.eq(CaseReel.at(reel, 0), reel.from, "run: it starts at its first card")
	local back, last, fastest, late = 0, reel.from, 0, 0
	for i = 1, math.floor(R.seconds * 60) do
		local p = CaseReel.at(reel, i / 60)
		if p < last then
			back += 1
		end
		fastest = math.max(fastest, (p - last) * 60)
		if i / 60 > R.seconds - 1 then
			late = math.max(late, (p - last) * 60)
		end
		last = p
	end
	t.eq(back, 0, "run: it never goes back while it spins")
	t.ok(late < fastest / 10, "run: its last second is a crawl")
	t.ok(math.abs(CaseReel.at(reel, R.seconds) - reel.win) <= R.off + 1e-6, "run: it stops on the winner's card")
	t.ok(R.off < 0.5, "run: never on its edge")
	t.eq(CaseReel.edges(3.49), 3, "ticks: none inside a card")
	t.eq(CaseReel.edges(3.5), 4, "ticks: one at the seam")
end
