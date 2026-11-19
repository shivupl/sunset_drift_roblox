--!strict
-- The daily case's rules, pure (CaseConfig; Cases.spec): the day, the
-- streak and its grace, the odds by streak day, the roll, the pools, scrap.
-- CaseService (server) rolls with its own Random and writes the result;
-- the client only shows what it is told.
local CaseConfig = require(script.Parent.CaseConfig)
local CosmeticsConfig = require(script.Parent.CosmeticsConfig)

local Cases = {}

export type State = {
	streak: number, -- days claimed in a row (0 before the first)
	last: number?, -- the day index of the last claim
	grace: boolean, -- one missed day may still keep the streak
}

function Cases.newState(): State
	return { streak = 0, last = nil, grace = true }
end

-- The day index of a unix time, turning at midnight in Riyadh.
function Cases.day(unixTime: number): number
	return math.floor((unixTime + CaseConfig.resetUtcOffsetHours * 3600) / 86400)
end

-- Seconds from a unix time to the next day.
function Cases.untilNext(unixTime: number): number
	local shifted = unixTime + CaseConfig.resetUtcOffsetHours * 3600
	return 86400 - shifted % 86400
end

-- 1..cycleDays: where a streak sits in its week.
function Cases.cycleDay(streak: number): number
	return (math.max(streak, 1) - 1) % CaseConfig.cycleDays + 1
end

-- Whether today's case is still to open (always, while CaseConfig.unlimited
-- holds the limit off for testing).
function Cases.ready(st: State, today: number): boolean
	return CaseConfig.unlimited or st.last ~= today
end

-- A claim today: (false, st) if today's is already claimed, else (true, the
-- new state). Claimed yesterday: the streak grows. One day missed with the
-- grace unused: it grows and the grace is spent. Otherwise it starts again
-- (with the grace back). Reaching the cycle's last day gives the grace back.
function Cases.claim(st: State, today: number): (boolean, State)
	if st.last == today then
		return false, st
	end
	local nxt: State = { streak = 1, last = today, grace = true }
	local gap = if st.last then today - st.last else nil
	if gap == 1 then
		nxt.streak = st.streak + 1
		nxt.grace = st.grace
	elseif gap == 2 and st.grace then
		nxt.streak = st.streak + 1
		nxt.grace = false
	end
	if Cases.cycleDay(nxt.streak) == CaseConfig.cycleDays then
		nxt.grace = true
	end
	return true, nxt
end

-- The percentages on a cycle day, every tier, summing to 100.
function Cases.odds(cycleDay: number): { [string]: number }
	local base = CaseConfig.baseOdds
	local out: { [string]: number } = {}
	if cycleDay >= CaseConfig.cycleDays then
		local from = table.find(CaseConfig.tiers, CaseConfig.floorTier) or 1
		local sum = 0
		for i, tier in CaseConfig.tiers do
			if i >= from then
				sum += base[tier]
			end
		end
		for i, tier in CaseConfig.tiers do
			out[tier] = if i >= from then base[tier] / sum * 100 else 0
		end
		return out
	end
	local k = 1 + CaseConfig.streakStep * (math.max(cycleDay, 1) - 1)
	local above = 0
	for i, tier in CaseConfig.tiers do
		if i > 1 then
			out[tier] = base[tier] * k
			above += out[tier]
		end
	end
	out[CaseConfig.tiers[1]] = 100 - above
	return out
end

-- The tier a uniform u in [0, 1) lands on, the tiers in order.
function Cases.rollTier(odds: { [string]: number }, u: number): string
	local acc = 0
	local x = u * 100
	local last = CaseConfig.tiers[1]
	for _, tier in CaseConfig.tiers do
		local p = odds[tier] or 0
		if p > 0 then
			last = tier
			acc += p
			if x < acc then
				return tier
			end
		end
	end
	return last
end

local pools: { [string]: { string } }? = nil

-- The items a tier can drop, sorted by id (cosmetics the catalog knows).
local function buildPools(): { [string]: { string } }
	local b: { [string]: { string } } = {}
	for _, t in CaseConfig.tiers do
		b[t] = {}
	end
	for id, t in CaseConfig.items do
		local item = CosmeticsConfig.find(id)
		if item and b[t] and item.category ~= "tyre" and not CosmeticsConfig.isStock(id) then
			table.insert(b[t], id)
		end
	end
	for _, list in b do
		table.sort(list)
	end
	return b
end

function Cases.pool(tier: string): { string }
	local built: { [string]: { string } } = pools or buildPools()
	pools = built
	return built[tier] or {}
end

-- The item a uniform u in [0, 1) picks from a tier.
function Cases.pick(tier: string, u: number): string?
	local pool = Cases.pool(tier)
	if #pool == 0 then
		return nil
	end
	return pool[math.clamp(math.floor(u * #pool) + 1, 1, #pool)]
end

function Cases.tierOf(id: string): string?
	local t = CaseConfig.items[id]
	if t and table.find(Cases.pool(t), id) then
		return t
	end
	return nil
end

function Cases.scrapFor(tier: string): number
	return CaseConfig.scrap[tier] or 0
end

function Cases.craftCost(tier: string): number
	return (CaseConfig.scrap[tier] or 0) * CaseConfig.craftDuplicates
end

-- Whether a tier is told to the server.
function Cases.announces(tier: string): boolean
	local at = table.find(CaseConfig.tiers, CaseConfig.announceTier) or #CaseConfig.tiers
	local i = table.find(CaseConfig.tiers, tier) or 0
	return i >= at
end

return Cases
