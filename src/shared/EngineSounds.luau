--!strict
-- The engine: its recordings, and how it behaves (temp-sound, 2026-12-29; the
-- owner: "really work on the exhuast and overall sounds making the engine
-- exhaust etc sound way better and act way better and more satisfying").
-- Client EngineVoice plays it, EngineAudio drives it.
--
-- One engine, the owner's own pick (2026-09-23, RedfieldBSAA's free "240sx"
-- set, a petrol four), on every car, as HAJWALA always had it. For a day each
-- kind of car had other recordings (a V6, a turbo six, two V8s). The owner,
-- 2026-12-30: "why does the camry sound like it has a supercharger in it",
-- "even the kruzer 300 sounds like it has a turbo in it. make sure you dont
-- alter the sounds themselves just upgraded how they sound/woork. stuff like
-- adding turbos, superchargers etc dont do that". So: no other engines, no
-- turbo, no added parts. (Those sets are in git, ba5efc5.)
--
-- The engine is a ladder of recordings at different revs, one on the gas and
-- one off it, so the note is stretched less than from one loop. This set's own
-- recordings at 6,000 and 7,000 are left out, as they were before: over 600 Hz
-- the 6,000 one has 36% of its sound in a single tone (the ones here 7 to
-- 19%, the V6 that was a "supercharger" 25%), and a slide holds the revs right
-- there, so it whined.
--
-- `rpm` and `rms` are measured, not the file's name: the revs from each loop's
-- own repeat (an engine repeats every two turns, so 120 / rpm seconds). `rms`
-- is how loud the file is; a loop plays at `level / rms`, so no step of the
-- ladder jumps out.

local EngineSounds = {}

export type Loop = { id: string, rpm: number, rms: number }
export type Set = { on: { Loop }, off: { Loop } }

local function loop(id: number, rpm: number, rms: number): Loop
	return { id = `rbxassetid://{id}`, rpm = rpm, rms = rms }
end

EngineSounds.engine = {
	on = {
		loop(18964098649, 988, 0.040),
		loop(18964097758, 2000, 0.059),
		loop(18964096825, 3952, 0.107),
		loop(18964096622, 4955, 0.103),
	},
	off = {
		loop(18964098392, 988, 0.022),
		loop(18964098088, 2000, 0.028),
		loop(18964097591, 3952, 0.053),
	},
} :: Set
-- An uneven idle, rpm up and down.
EngineSounds.lope = 12

-- How loud a loop comes out (rms), on and off the gas, at idle and at the
-- top. The four-cylinder before was about 0.02 at idle and 0.05 flat out.
EngineSounds.level = {
	on = { 0.032, 0.074 },
	off = { 0.026, 0.040 },
}
-- The tone: dB low / mid / high with the foot off and flat out. The gas opens
-- it up. The middle is lifted because a phone's speaker plays next to nothing
-- under 500 Hz, and 40 to 85% of an engine is under 400.
EngineSounds.tone = {
	off = { 0, 1, -5 },
	on = { -1, 3, 1 },
}
-- Warmth: a little distortion that grows with the gas (0 none, 1 broken). Its
-- own loudness is taken back out (EngineMix.driveGain).
EngineSounds.drive = { off = 0.04, on = 0.18 }
-- Inside the car (first person): the outside is muffled.
EngineSounds.cabin = { withinStuds = 7, gain = 0.8, tone = { 2, -2, -9 }, seconds = 0.15 }
-- Loops quieter than this share are paused: two to four play at a time.
EngineSounds.silentUnder = 0.01

-- What the engine does, beyond following the revs.
EngineSounds.acts = {
	-- Started, it flares over idle and settles.
	startFlareRpm = 900,
	startFlareSeconds = 0.45,
	-- A shift on the gas: the drop (CarConfig shiftDip*), then the revs shiver
	-- as the clutch bites.
	shiverRpm = 130,
	shiverHz = 7,
	shiverSeconds = 0.16,
	-- Held on the gas at high revs the exhaust gets hot, and letting go then
	-- pops for longer: `heatSeconds` over `heatRpm` to full, `heatMore` extra.
	heatRpm = 4800,
	heatSeconds = 1.8,
	coolSeconds = 1.5,
	heatMore = 0.7,
	-- Slowing from speed with the foot off, the box drops a gear with a blip
	-- and, this often, one pop. (Still the owner's rule of 2026-09-22: pops
	-- "only when going fast and letting off".) 0 turns it off.
	downshiftPop = 0.6,
	downshiftPopKmh = 80,
}

-- Other players' cars: how many are heard at once (fewer on a phone), from
-- how near, and how loud next to your own.
EngineSounds.others = { most = 3, mostTouch = 2, withinStuds = 115, gain = 0.8, lookEverySeconds = 0.4 }

return EngineSounds
