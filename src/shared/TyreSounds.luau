--!strict
-- The tyres (client TyreVoice): a slide's scrub and squeal, sand, and the
-- chirps (temp-sound, 2026-12-29; the owner: "also add tire skretch noises on
-- drifts albeit not too loud and annoying").
--
-- The one loop before was a 1.7 s recording at one pitch, which is what made
-- it a "screechy tire noise" (the owner, 2026-09-22) and then, turned down to
-- a third, hardly there. Two things keep this one from grating. The louder
-- half is a low, broad scrub (a third of it under 700 Hz, no one tone over a
-- third of it), and the squeal above it only comes with real angle and speed.
-- And the pitch and level drift a little all the time, on loops of different
-- lengths, so it never repeats.

local TyreSounds = {}

export type Loop = { id: string, rms: number, level: number }

-- The settings' TIRES volume (LocalPlayer attribute `AudioTyres`, 0 to 1) where
-- the player has not moved it. The levels below are what is heard there; all
-- the way up is twice that. The owner, 2026-12-30: "the tire scretches are a
-- bit too soft, add another volume konb to the settings for it and default it
-- to 50%".
TyreSounds.attribute = "AudioTyres"
TyreSounds.defaultVolume = 0.5

-- `level` is how loud each comes out (rms) at its most, next to the engine's
-- 0.074 flat out. These are the knobs for louder or softer. Raised with the
-- slider: the first set's scrub was 0.030, its squeal 0.016, sand 0.026, the
-- chirp 0.10.
TyreSounds.sand = { id = "rbxassetid://136328830019913", rms = 0.171, level = 0.036 } :: Loop

-- The sounds to choose from (the owner, 2026-12-30: "make some options for the
-- tire sounds im not a fan of this one, make a toggle button on the hud for
-- them"). The HUD's TYRES button (client TyreSwitch) steps through them, on
-- the LocalPlayer attribute `TyreSound`. Once one is picked the rest go, and
-- the button with them.
-- `scrub` is there all through a slide, `squeal` (where there is one) comes
-- on top with angle and speed. `pitch`: at the least and the most speed.
-- `tone`: dB low / mid / high. `chirp`: how much of the bite on a swap.
export type Set = {
	name: string,
	scrub: Loop,
	squeal: Loop?,
	scrubPitch: { number },
	squealPitch: { number },
	tone: { number },
	chirp: number,
}
TyreSounds.choice = "TyreSound"
TyreSounds.sets = {
	-- 1: the first build, a broad scrub with a dry squeal over it.
	{
		name = "NOW",
		scrub = { id = "rbxassetid://88741859649592", rms = 0.156, level = 0.048 },
		squeal = { id = "rbxassetid://127635581289128", rms = 0.451, level = 0.036 },
		scrubPitch = { 0.84, 1.0 },
		squealPitch = { 0.86, 0.98 },
		tone = { 1, -1, -10 },
		chirp = 1,
	},
	-- 2: low rubber, no squeal at all (strongest at 460 Hz, two thirds of it
	-- under 700).
	{
		name = "DEEP",
		scrub = { id = "rbxassetid://103922979659462", rms = 0.271, level = 0.064 },
		scrubPitch = { 0.86, 1.06 },
		squealPitch = { 1, 1 },
		tone = { 2, 0, -8 },
		chirp = 0,
	},
	-- 3: a slide that rises and falls by itself (620 Hz, its level swinging
	-- between a half and one and a third).
	{
		name = "STREET",
		scrub = { id = "rbxassetid://79377891769567", rms = 0.097, level = 0.058 },
		scrubPitch = { 0.92, 1.1 },
		squealPitch = { 1, 1 },
		tone = { 1, 0, -6 },
		chirp = 0.5,
	},
	-- 4: the loop the game had before this branch, with a clear squeal on the
	-- big angles.
	{
		name = "CLASSIC",
		scrub = { id = "rbxassetid://4842084452", rms = 0.119, level = 0.046 },
		squeal = { id = "rbxassetid://109487442763183", rms = 0.214, level = 0.026 },
		scrubPitch = { 0.9, 1.06 },
		squealPitch = { 0.84, 0.98 },
		tone = { 0, 0, -6 },
		chirp = 0.7,
	},
	-- 5: the kit car's own (the A-Chassis road sound), which hajwala games on
	-- that kit play. The kit runs it at 1.2.
	{
		name = "KIT",
		scrub = { id = "rbxassetid://2458731104", rms = 0.365, level = 0.048 },
		scrubPitch = { 1.05, 1.25 },
		squealPitch = { 1, 1 },
		tone = { 0, 0, -3 },
		chirp = 0,
	},
	-- 6: the long clean squeal of a video, low rubber under it.
	{
		name = "SQUEAL",
		scrub = { id = "rbxassetid://103922979659462", rms = 0.271, level = 0.034 },
		squeal = { id = "rbxassetid://87205889491249", rms = 0.361, level = 0.042 },
		scrubPitch = { 0.86, 1.06 },
		squealPitch = { 0.86, 1.04 },
		tone = { 1, 0, -5 },
		chirp = 0.5,
	},
	-- 7: airy, a burnout's hiss (a fifth of it over 3,500 Hz, no strong tone).
	{
		name = "SMOKY",
		scrub = { id = "rbxassetid://131503712975155", rms = 0.119, level = 0.044 },
		scrubPitch = { 0.8, 0.98 },
		squealPitch = { 1, 1 },
		tone = { 3, 0, -2 },
		chirp = 0,
	},
} :: { Set }

-- The set an attribute's value means (nil or nonsense: the first).
function TyreSounds.set(choice: any): (Set, number)
	local n = if type(choice) == "number" and TyreSounds.sets[choice] then choice else 1
	return TyreSounds.sets[n], n
end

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
-- Sand's pitch at the least and the most speed, and how far every pitch wanders.
TyreSounds.sandPitch = { 0.84, 1.0 }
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
	volume = 0.18,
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
	return v / TyreSounds.defaultVolume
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
