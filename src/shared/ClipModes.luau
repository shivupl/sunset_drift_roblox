--!strict
-- The recordings' mode our own car's TAKHMEES drive puts over its feel
-- (Shared.DriveChoices: TAKHMEES is the feel Hajwala Control with Kit Tap
-- over it). While one is on, the arcade feel (ArcadeFeels) is not applied.
--
-- History. The owner, 2026-12-12, after the front-wheel-drive modes: "again
-- no good. please look at all the videos i have uploaded to this folder and
-- create a drift mode for each type i uploaded". So a mode for each kind of
-- driving in the recordings, on the top row's CLIPS tab (arcade tunes:
-- Hajwala Game, Cut Up, Street Racer, City Grip), then the kit game's car
-- on the physical drive (Kit Hajwala, below as Kit Tap's base), three
-- variations of it (Kit Hold, Kit Glide, Kit Spin) and three tap modes
-- (Kit Tap, Tap Whip, Tap Calm). The drive menu offers Kit Tap alone; the
-- others and the CLIPS tab were removed 2026-12-16, by the owner's "ok trim
-- all step by step" (on the branch backup/hajwala-main-2026-12-16).
-- TUNING.md "The recordings' modes", "The kit mode", "The kit variations"
-- and "The tap modes" have what each was measured to do.
--
-- A mode is a partial config merged over the car's own.
local ClipModes = {}

export type Mode = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

-- Kit Tap's base: the kit game's car (Kit Hajwala, a mode of its own
-- until 2026-12-16).
-- The kit game (the 12 December recording, a popular Roblox hajwala
-- game; the owner: "analyse it and see what they are using what base
-- what tweaks what settings etc and try to replicate it exactly. remove
-- all previous bias while building this one out"). Its dash is the
-- A-Chassis kit's (gear, km/h, rpm, Automatic / TCS / ABS), and the
-- numbers on it give the kit's stock gearbox away: 51.5 rpm per km/h in
-- first and 32.7 in second (the stock 3.927 and 2.454 ratios, 1.60
-- apart), the limiter at 7,500, the 2-1 shift at 108 km/h (5,600 rpm in
-- first). So this one is not the arcade drive: it is the physical drive
-- (Roblox's own wheels and friction, as the kit's are) set up the way
-- the recording reads. TUNING.md "The kit mode" has every reading and
-- the game against it.
local kit: { [string]: any } = {
	physical = {
		enabled = true,
		-- All four driven (the kit's stock Config). Two readings say so:
		-- the launch on spinning wheels is 4.0 m/s2, which is the grip
		-- of a stock kit wheel on asphalt (0.41) on all four tyres, and
		-- the car holds 184 km/h through an 80 degree slide. Tried as a
		-- front-driver (0.8 front, 0.6 rear) it turned in the same but
		-- lost 15 km/h in that slide.
		layout = "AWD",
		-- A kit wheel keeps the part's own friction, 0.3 at weight 1;
		-- on asphalt (0.8 at weight 0.3) Roblox makes that 0.415.
		frontFriction = 0.41,
		rearFriction = 0.41,
		powerScale = 1,
		-- Full lock at every speed. The kit's stock lock fades to a
		-- quarter by 195 km/h; with that (9.5 degrees) a 0.43 s press
		-- at 185 km/h did nothing here, and in the recording it swings
		-- the car 80 degrees, so their game has taken the fade out.
		steerAtSpeedDeg = 38,
		steerFadeFromKmh = 0,
		steerFadeToKmh = 195,
		-- The kit's rack (SteerSpeed .05 and ReturnSpeed .1 a tick) and
		-- its counter-steer at the stock 100%.
		steerFracPerSec = 3,
		steerReturnFracPerSec = 6,
		counterSteerAmt = 1,
		casterAlign = 0,
		yawDampNms = 0,
		shiftOnSpeed = true,
		downshiftLowerRpm = 5600,
		turboKmh = 171,
		turboRechargeSeconds = 1.8,
		-- The weight sits in a small block and the wheels are the kit's
		-- 22 kg: the recording's car goes from straight to 200 degrees
		-- a second in under half a second, which four 0.41 tyres can
		-- only do to a car that is easy to turn. Wheels at 40 kg gave
		-- half that rate; at 12 kg the car over-rotated to 127 degrees.
		shellMassShare = 0.02,
		wheelMassKg = 22,
	},
	drivetrain = {
		-- The car's own 1.6 times engine is off: with it the wheels
		-- spun in second on the straight, and the recording's hook up.
		powerScale = 1,
		-- The kit's stock ratios; the final drive is what puts first
		-- at 51.5 rpm per km/h on the Kamri's 0.391 m wheels (the
		-- recording's reading; stock would be far shorter).
		gearRatios = { 3.927, 2.454, 1.785, 1.413, 1.101, 0.893 },
		finalDrive = 1.933,
		-- 47% front. The stock split (40%) let a 0.3 s tap at 180 km/h
		-- start a slide the recording's car does not start; 50% held
		-- the second slide (199 km/h) to 60 degrees where theirs goes
		-- side-on. TUNING.md "The kit mode" has both tables.
		frontShare = 0.47,
		idleRpm = 1000,
		redlineRpm = 7500,
		upshiftRpm = 6800,
		shiftTime = 0.2,
		-- Read off the recording's pulls with the wheels gripping, for
		-- the Kamri's 1,772 kg: 12 km/h a second at 1,400 rpm in first,
		-- the wheels letting go at 1,850, 10 to 11 km/h a second at
		-- 5,800 in second.
		torqueCurve = { { 1000, 320 }, { 1400, 350 }, { 1850, 421 }, { 3000, 490 }, { 5800, 520 }, { 7500, 550 } },
	},
	-- The kit has no air drag: the recording pulls as hard at
	-- 195 km/h as at 175.
	body = { dragCoefficient = 0 },
	camera = {
		swingMaxDeg = 180,
		profiles = {
			normal = { distance = 7.2, height = 3.9, driftSwing = 1, noseLook = 0, baseFov = 70, fovPerKmh = 0, maxFov = 70 },
			drift = { distance = 7.2, height = 3.9, driftSwing = 1, noseLook = 0, baseFov = 70, fovPerKmh = 0, maxFov = 70 },
		},
	},
}

-- A mode's numbers over its base: tables merged key by key, lists replaced.
local function merged(base: { [string]: any }, patch: { [string]: any }): { [string]: any }
	local out = table.clone(base)
	for k, v in patch do
		local was = out[k]
		if type(v) == "table" and type(was) == "table" and #v == 0 then
			out[k] = merged(was, v)
		else
			out[k] = v
		end
	end
	return out
end

-- The tap modes (the owner, 2026-12-12, of the three variations above: "u
-- are showing too much bias and incluence from our other modes we made
-- before with the rubber banding etc. i want you to create some new ones
-- with no influence from our previous desisions. just based on the a chasis
-- and the ScreenRecording_12-12-2026 00-54-35_1.mov video. look at not only
-- the car but also how the left/right steering is being tapped").
-- Nothing of ours is in them: no rack that reads the slide's angle, no
-- hold, no catch. Each is the kit mode's car with the kit's own steering
-- (its rack, its sine counter-steer with the hands off) and two things read
-- off the recording's arrows:
--   - The arrows reach the rack as pressed (physical.rawArrows). The
--     player feathers them, 0.08 to 0.12 s taps about six a second, and in
--     the kit each tap is the whole ask while it is down and the
--     counter-steer's ask between taps.
--   - Their numbers come from playing the recording's own 27 presses of
--     9.4 to 19.4 s into the car at its 177 km/h and reading the slide's
--     angle against the recording's (TUNING.md "The tap modes"). The kit
--     mode whips to the recording's angle on the recording's clock and then
--     cannot stop: 107 to 113 degrees where the recording stops at 85,
--     straight again 1.2 s late. The drive's split decides that, within a
--     few hundredths: at 47% to the front the car runs on, at 55% the first
--     press no longer breaks it loose. The replay is only good for that
--     first swing: the same car on the same presses differs by 20 degrees
--     from run to run, and after one swing the recording's presses no
--     longer fit where our car is.
-- The rack's two speeds are the kit's own knobs (its SteerSpeed and
-- ReturnSpeed) at 4 and 10 a second where the stock tune has 3 and 6: with
-- the stock return the hands-off counter-steer arrives late and each swing
-- is bigger than the last (Tap Whip's car, a 1 s press then hands off: 76
-- degrees, then 101 the other way); at 10 it is 62 to 80, then 42 to 58,
-- then 22, and the car straightens.
-- All three still spin if an arrow is held into a slide: so does the kit.

-- Tap: the kit mode with the drive split evenly (the kit mode: 47% to the
-- front), a 44 degree lock and the quicker rack. On the recording's
-- presses, five runs: the first swing stops at 78 to 106 degrees (the
-- recording: 85) and the car is straight again at 12.0 to 12.6 s on the
-- recording's clock (the recording: 12.1). The lock is the argued-for
-- exception to the 38 degree rule: at 38 the same car stopped at 69 and did
-- not cross back over straight (one run); the recording's crosses to 57.
ClipModes.modes = {
	kitTap = {
		name = "Kit Tap",
		blurb = "The recording's car: tap the arrows",
		over = merged(kit, {
			physical = {
				rawArrows = true,
				maxSteerDeg = 44,
				steerAtSpeedDeg = 44,
				steerFracPerSec = 4,
				steerReturnFracPerSec = 10,
			},
			drivetrain = { frontShare = 0.50 },
		}),
	},
} :: { [string]: Mode }

-- The mode an attribute's value names, or nil for off.
function ClipModes.resolve(id: any): string?
	if type(id) == "string" and ClipModes.modes[id] then
		return id
	end
	return nil
end

return ClipModes
