--!strict
-- The daily case's reel, pure (CaseConfig.reel; CaseReel.spec): which cards
-- are on it and how it runs (the owner, 2026-12-25: "have it open and then
-- spin through the options kind of above the case - like a csgo case but in
-- 3d over the case"). client/CaseWheel draws it, client/CaseFx sounds it.
--
-- The server has rolled and granted before any of this (CaseService): the
-- reel is told what was won and runs to it. Every other card on it is drawn
-- at the day's own odds, tier then item, exactly as the server rolls, so
-- what goes by is what the case holds and how often. Nothing is placed to
-- look like a near miss: the cards beside the winner are drawn like the rest.
--
-- A place on the reel is a number in cards: 1 is the first card's middle,
-- 1.5 the seam between the first and the second.
local Cases = require(script.Parent.Cases)
local CaseConfig = require(script.Parent.CaseConfig)

local CaseReel = {}

export type Reel = {
	-- The items' ids, first to last.
	items: { string },
	-- Where the pointer stands before the spin, and the winner's place.
	from: number,
	win: number,
	-- Where in the winner's card the spin stops, before the card settles
	-- under the pointer (in cards from its middle).
	off: number,
}

-- `odds`: the day's, by tier (Cases.odds). `random`: a uniform in [0, 1).
function CaseReel.build(winner: string, odds: { [string]: number }, random: () -> number): Reel
	local R = CaseConfig.reel
	local from = R.before + 1
	local win = from + R.travel
	local items: { string } = {}
	-- An item does not come round again within `apart` cards of itself, nor
	-- of the winner: the same card twice in view reads as a fault.
	local function near(id: string, i: number): boolean
		if id == winner and math.abs(i - win) <= R.apart then
			return true
		end
		for j = math.max(1, i - R.apart), i - 1 do
			if items[j] == id then
				return true
			end
		end
		return false
	end
	for i = 1, win + R.after do
		local id = winner
		if i ~= win then
			-- (The tier is drawn once and kept, so skipping a repeat never
			-- changes how often a tier goes by.)
			local tier = Cases.rollTier(odds, random())
			for _ = 1, 12 do
				id = Cases.pick(tier, random()) or winner
				if not near(id, i) then
					break
				end
			end
		end
		items[i] = id
	end
	return { items = items, from = from, win = win, off = (random() * 2 - 1) * R.off }
end

-- The pointer's place `s` seconds into the spin: up to speed over
-- `accelerate`, then slowing all the way to a stop at `seconds`, then the
-- card drawn to its middle over `settle`.
function CaseReel.at(reel: Reel, s: number): number
	local R = CaseConfig.reel
	if s <= 0 then
		return reel.from
	end
	local stop = reel.win + reel.off
	if s >= R.seconds then
		local a = math.clamp((s - R.seconds) / R.settle, 0, 1)
		return stop - reel.off * a * a * (3 - 2 * a)
	end
	local a, slow = R.accelerate, R.seconds - R.accelerate
	-- distance = v x a / 2 while speeding up, v x slow / (power + 1) after
	local v = (stop - reel.from) / (a / 2 + slow / (R.power + 1))
	if s < a then
		return reel.from + v * s * s / (2 * a)
	end
	local left = 1 - (s - a) / slow
	return stop - v * slow / (R.power + 1) * left ^ (R.power + 1)
end

-- How many cards' edges the pointer has passed at a place: a tick each time
-- it grows.
function CaseReel.edges(place: number): number
	return math.floor(place + 0.5)
end

return CaseReel
