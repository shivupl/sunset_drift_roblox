--!strict
-- The kit cars (branch drive-test, 2026-12-12): a real A-Chassis car to
-- drive, in the three drive layouts the popular hajwala game offers.
--
-- The owner, after every copy of that game made on our own drives was turned
-- down (Kit Hajwala, the kit variations, the tap modes, the Tuner modes),
-- and after I had read its car as all-wheel drive, with a screenshot of its
-- drive panel: "it is definately FWD only ... tcs appears to be red". Asked
-- whether to put the real kit on a test car instead of imitating it: "ok yes
-- rebuild these with no previous bias - only using this new info and maybe
-- the screen recording a bit. and make another switch button(make it blue)
-- and remove the tuner modes altogether."
--
-- So nothing here comes from our own drives or from the earlier kit copies.
-- The car is the official A-Chassis 1.7.2 kit (Creator Store asset
-- 13999609938, kept in ServerStorage as KIT; its scripts are not in this
-- repo), run by its own scripts, with its own numbers. Only what the
-- screenshot or the recording shows is changed, each with the kit's own
-- value beside it:
--   * the screenshot's panel ("In front of me" / "Behind me" / "Quadruple",
--     the first one lit): the three modes below, front first;
--   * the screenshot's dash: TCS in red, which in the kit's dash code is
--     "fitted, switched off by the driver" (`tcsOff`);
--   * the recording's dash (`ScreenRecording_12-12-2026 00-54-35_1.mov`):
--     see `tune`.
-- TUNING.md "The kit cars" has what was measured against the recording.
--
-- The values reach the kit as attributes on its two Tune modules (server
-- KitCar sets them; scripts/kit_patch.luau added the few lines that read
-- them), so a value is a number, a string or a true/false; `Ratios` is a
-- comma list (reverse, neutral, first, second ...).
local KitTune = {}

-- The kit's name in ServerStorage (the place holds it, not git). Missing,
-- the blue button is not drawn.
KitTune.KIT = "AChassis172_Official"

-- The top row's blue KIT tab, and Z on a keyboard: each mode in turn, then
-- back to your own car.
KitTune.KEY = Enum.KeyCode.Z

-- How far ahead of the car you are in the kit car is put down, metres.
KitTune.aheadM = 9

-- The kit's traction control is switched off as the car is entered, the way
-- the screenshot's driver has it (the kit's own toggle, sent through its own
-- input hook). The kit's stability control goes with it: its one key steps
-- from both on, to stability off, to both off.
KitTune.tcsOff = true

-- Plugins of the kit left off the car (by name, under its Tune's Plugins).
-- Aerodynamics: it pushes on the body's parts by the area they show the
-- wind, so a car side-on to its travel is braked hard (measured with it on:
-- 205 to 50 km/h in 1.5 s at 50 to 75 degrees), where the recording's car
-- holds 178 to 192 km/h through side-on slides. Its wind sound goes with it.
KitTune.dropPlugins = { "Aerodynamics" }

-- Laid over the kit's "A-Chassis Tune" in every mode.
KitTune.tune = {
	LoadDelay = 0.5, -- 3: the wait before the chassis builds itself
	-- No stalling: the game in the recording has no ignition to restart
	-- with (its dash row is Horn / Automatic / TCS / ABS / Exit).
	Stall = false,
	-- The automatic picks drive and reverse by itself from a stop. The kit
	-- does this on a phone on its own (its Drive script sets "Old" for touch
	-- input, and the recording is a phone: first gear at 9 km/h with no
	-- shift button on screen); on a keyboard its default "New" sits in
	-- neutral until E is pressed.
	AutoShiftVers = "Old",

	-- The recording's dash: 51.5 rpm for each km/h in first gear and 32.7 in
	-- second (the kit's stock ratios, 3.927 and 2.454, are that far apart),
	-- first to 146 km/h at the 7,500 limiter. On the Kamri's 0.39 m wheels
	-- that is this final drive (kit: 3.621, which is 78 km/h in first).
	-- Measured: 32.1 rpm per km/h in second.
	FinalDrive = 1.93,
	-- The whole lock at every speed (kit: down to 25% of it by 260 km/h).
	-- The recording's 0.3 to 0.4 s presses at 185 km/h swing the car 20 to
	-- 85 degrees; with the kit's fade the same presses did nothing here
	-- (0 degrees, and 12 from a 1.1 s hold).
	MinSteer = 100,
	-- The kit's counter-steer, which works only with the arrows let go: it
	-- turns the fronts toward the way the car is travelling by this much of
	-- the lock for a car fully side-on (kit: 100). The recording's car
	-- stays at the angle a press leaves it (22 degrees, then 57) with the
	-- arrows up. At 100 the fronts stop short of the travel line (38
	-- degrees of lock times the sideways share) and keep pulling the nose
	-- in: the angle grew by itself to a spin (5 to 70 degrees in 2 s). At
	-- 180 a 0.32 s press leaves the car 22 to 26 degrees out for 1.3 s.
	CSAmt = 180,
	-- Keys only, merged into the kit's own: three of its keys are ones this
	-- game uses (M opens our GARAGE, U and R are row keys), and its lever is
	-- on Space as in our own cars (the kit: P, a toggle that lets go with
	-- the key while the car is moving). Client KitCar stops Space jumping
	-- the driver out of the seat.
	Controls = {
		PBrake = Enum.KeyCode.Space,
		ToggleTransMode = Enum.KeyCode.LeftBracket,
		ToggleMouseDrive = Enum.KeyCode.RightBracket,
		ToggleCS = Enum.KeyCode.BackSlash,
	},
} :: { [string]: any }

-- Laid over the kit's tyre tune (Plugins.Tires.Tune) in every mode.
KitTune.tires = {
	-- No tyre heat or wear (kit: on, where a spinning tyre's grip changes as
	-- it warms and then overheats). The other game's dash is an older kit's
	-- and shows none of it, and with it off a number measured here is the
	-- number driven. My call, not something the recording shows.
	TireWearOn = false,
	-- Front grip from the recording's launch: 14.5 km/h a second on
	-- spinning front wheels. Kit 1.7: 20 km/h a second here; 1.2: 17.4;
	-- 1.0: 14.0.
	FMaxFriction = 1.0,
	-- Rear grip from the recording's first move, a 0.32 s arrow at 185 km/h
	-- that leaves the car 22 degrees out (kit: 2.0, a rear that never
	-- lets go). 0.6: 3 degrees and straight again. 0.5: 12 to 14, straight
	-- in 1.5 s. 0.45: 22 to 26, held 1.3 s. 0.4: 53 and growing. 0.25:
	-- side-on from the one press.
	RMaxFriction = 0.45,
	-- The kit brakes a car whose tyres are on sand, hard (20: with it on,
	-- 200 km/h to 10 in about a second on our shoulder), and shakes it
	-- (100). Our highway's shoulders are sand and the recording's road has
	-- none, so both are off.
	SandForce = 0,
	DirtBumps = 0,
} :: { [string]: any }

export type Mode = { name: string, blurb: string, tune: { [string]: any }, tires: { [string]: any } }

-- The three choices on the other game's panel. `name` is shown when the
-- mode is switched to.
KitTune.modes = {
	front = {
		name = "Kit Front",
		blurb = "front-wheel drive, as the screenshot",
		tune = { Config = "FWD" }, -- kit: AWD
		tires = {},
	},
	rear = {
		name = "Kit Rear",
		blurb = "rear-wheel drive",
		tune = { Config = "RWD" },
		tires = {},
	},
	all = {
		name = "Kit All",
		blurb = "four-wheel drive",
		tune = { Config = "AWD" },
		tires = {},
	},
} :: { [string]: Mode }

KitTune.order = { "front", "rear", "all" }

return KitTune
