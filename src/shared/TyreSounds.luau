--!strict
-- The tyres (client TyreVoice): a slide's scrub and squeal, sand, and the
-- chirps (temp-sound, 2026-12-29; the owner: "also add tire skretch noises on
-- drifts albeit not too loud and annoying").
--
-- The first build here (a broad scrub under a dry squeal) was "not a fan of
-- this one"; of seven to choose from the owner took CLASSIC (2026-12-30: "go
-- with classic tire squeal, start at 70% volume"): the loop the game had
-- before, low in every slide, with a clear squeal on top that only comes with
-- real angle and speed. What keeps it from the "screechy tire noise" of
-- 2026-09-22: the squeal is the smaller half, the top is turned down, and the
-- pitch and level drift a little all the time, on loops of different lengths.
-- (The other six are in git, c880353.)

local TyreSounds = {}

export type Loop = { id: string, rms: number, level: number }

-- The settings' TIRES volume (LocalPlayer attribute `AudioTyres`, 0 to 1).
-- `defaultVolume` is where it stands until the player moves it; at
-- `levelsAt` the levels below are what is heard, all the way up is twice that.
-- The owner, 2026-12-30: "add another volume konb to the settings for it and
-- default it to 50%", then "start at 70% volume" (1.4 times as loud as 50%).
TyreSounds.attribute = "AudioTyres"
TyreSounds.defaultVolume = 0.7
TyreSounds.levelsAt = 0.5

-- `level` is how loud each comes out (rms) at its most, next to the engine's
-- 0.074 flat out. These are the knobs for louder or softer: `scrub` is there
-- all through a slide, `squeal` is the shrill half on top (turn it down
-- first).
TyreSounds.scrub = { id = "rbxassetid://4842084452", rms = 0.119, level = 0.046 } :: Loop
TyreSounds.squeal = { id = "rbxassetid://109487442763183", rms = 0.214, level = 0.026 } :: Loop
TyreSounds.sand = { id = "rbxassetid://136328830019913", rms = 0.171, level = 0.036 } :: Loop
-- The pitch of each at the least and the most speed.
TyreSounds.scrubPitch = { 0.9, 1.06 }
TyreSounds.squealPitch = { 0.84, 0.98 }
TyreSounds.sandPitch = { 0.84, 1.0 }
-- The tone of all of it: dB low / mid / high.
TyreSounds.tone = { 0, 0, -6 }

-- How far sideways (degrees) and how fast (km/h) each starts and is full.
TyreSounds.scrubDeg = { 12, 38 }
TyreSounds.scrubKmh = { 12, 60 }
TyreSounds.squealDeg = { 24, 60 }
TyreSounds.squealKmh = { 35, 110 }
-- Wheelspin pulling away: the front wheels this much faster than the road.
TyreSounds.spinKmh = { 10, 45 }
TyreSounds.spinScrub = 0.6
TyreSounds.spinSqueal = 0.25
-- Rolling on sand is heard a little without a slide.
TyreSounds.sandRoll = 0.35
TyreSounds.sandRollKmh = 90
-- How far every pitch and level wanders.
TyreSounds.wander = 0.025
TyreSounds.levelWander = 0.14
-- How fast it comes and goes, seconds.
TyreSounds.attack = 0.09
TyreSounds.release = 0.22

-- The chirp: one short bite as the car swaps sides, or spins up from rest.
-- Two bites are cut from Roblox's own licensed library (from, to seconds).
TyreSounds.chirp = {
	id = "rbxassetid://9126103903",
	cuts = { { 0.66, 0.93 }, { 1.36, 1.74 } },
	volume = 0.126,
	pitch = { 0.82, 0.96 },
	everySeconds = 1.1,
	-- A swap: from this far one way to this far the other, inside `withinS`.
	swapDeg = 16,
	withinS = 0.9,
	fromKmh = 40,
	launchSpinKmh = 14,
	launchUnderKmh = 14,
}

local function ramp(range: { number }, v: number): number
	local u = math.clamp((v - range[1]) / (range[2] - range[1]), 0, 1)
	return u * u * (3 - 2 * u)
end

-- What the player's TIRES volume does to the levels above (nil: not moved).
function TyreSounds.gain(volume: any): number
	local v = if type(volume) == "number" then math.clamp(volume, 0, 1) else TyreSounds.defaultVolume
	return v / TyreSounds.levelsAt
end

-- How much of each, 0 to 1: scrub, squeal, sand. `spinKmh`: how much faster
-- than the road the driven wheels turn.
function TyreSounds.levels(angleDeg: number, kmh: number, spinKmh: number, onSand: boolean): (number, number, number)
	-- Going backwards the tyres roll again: 170 degrees is 10.
	local a = math.abs(angleDeg)
	a = math.min(a, math.max(0, 180 - a))
	local scrub = ramp(TyreSounds.scrubDeg, a) * ramp(TyreSounds.scrubKmh, kmh)
	local squeal = ramp(TyreSounds.squealDeg, a) * ramp(TyreSounds.squealKmh, kmh)
	local spin = ramp(TyreSounds.spinKmh, spinKmh) * math.clamp(1 - kmh / 70, 0, 1)
	scrub = math.max(scrub, spin * TyreSounds.spinScrub)
	squeal = math.max(squeal, spin * TyreSounds.spinSqueal)
	if onSand then
		return 0, 0, math.max(scrub, TyreSounds.sandRoll * math.clamp(kmh / TyreSounds.sandRollKmh, 0, 1))
	end
	return scrub, squeal, 0
end

return TyreSounds
