--!strict
-- The sums behind an engine's sound (client EngineVoice): which recordings of
-- a ladder play at these revs and how loud. Nothing here touches a Sound.
local EngineSounds = require(script.Parent.EngineSounds)

local EngineMix = {}

local HALF_PI = math.pi / 2

-- The two neighbours around `rpm` in a ladder (lowest first) and how much of
-- each: the squares sum to 1, so the level does not dip between two. At or
-- past an end only that end plays.
function EngineMix.pair(ladder: { EngineSounds.Loop }, rpm: number): (number, number, number, number)
	local n = #ladder
	if n == 0 then
		return 0, 0, 0, 0
	end
	if rpm <= ladder[1].rpm then
		return 1, 1, 1, 0
	end
	for i = 2, n do
		local a, b = ladder[i - 1].rpm, ladder[i].rpm
		if rpm < b then
			local u = (rpm - a) / (b - a) * HALF_PI
			return i - 1, math.cos(u), i, math.sin(u)
		end
	end
	return n, 1, n, 0
end

-- How loud (rms) a side should come out, `u` 0 at idle to 1 at the top.
function EngineMix.level(side: { number }, u: number): number
	return side[1] + (side[2] - side[1]) * math.clamp(u, 0, 1)
end

-- What a distortion of `d` does to a quiet signal's loudness, taken back out.
function EngineMix.driveGain(d: number): number
	local k = 2 * d / math.max(1 - d, 1e-3)
	return 1 / (1 + k)
end

-- Every loop's volume, by its key, for these revs and this load (0 off the
-- gas, 1 flat out). A recording on both ladders (an idle) is one entry.
function EngineMix.volumes(set: EngineSounds.Set, rpm: number, load: number, u: number, out: { [string]: number }): { [string]: number }
	table.clear(out)
	local l = math.clamp(load, 0, 1) * HALF_PI
	local function side(ladder: { EngineSounds.Loop }, share: number, level: { number })
		local loud = EngineMix.level(level, u) * share
		local i, wi, j, wj = EngineMix.pair(ladder, rpm)
		local function add(at: number, w: number)
			local loop = ladder[at]
			if loop and w > 0 then
				local v = loud * w / loop.rms
				local had = out[loop.id] or 0
				out[loop.id] = math.sqrt(had * had + v * v)
			end
		end
		add(i, wi)
		if j ~= i then
			add(j, wj)
		end
	end
	side(set.on, math.sin(l), EngineSounds.level.on)
	side(set.off, math.cos(l), EngineSounds.level.off)
	return out
end

return EngineMix
