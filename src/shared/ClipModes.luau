--!strict
-- One drift mode for each kind of driving in the owner's recordings (the
-- owner, 2026-12-12, after the front-wheel-drive modes: "again no good.
-- please look at all the videos i have uploaded to this folder and create a
-- drift mode for each type i uploaded"). The top row's CLIPS tab while
-- driving, or N: off, then each in turn. While one is on, the arcade feel
-- (ArcadeFeels) and the front-wheel-drive mode (PhysicsModes) are not
-- applied.
--
-- The six recordings are four kinds of driving, read again that day frame
-- by frame (TUNING.md "The recordings' modes" has the readings):
--   * ScreenRecording_11-04 (repo root), a Roblox hajwala game: the car
--     turns side-on in half a second at an even pace, rides there, and
--     swings through straight to side-on the other way in a second, at
--     100 to 115 km/h the whole time, the camera staying behind the way it
--     travels.
--   * ig_vids/ (three clips), a sim car cutting through highway traffic:
--     slides near 30 degrees thrown one way and the other, the car running
--     on down its lane at 155 to 180 km/h.
--   * ScreenRecording_11-11 15-10, a Roblox night street racer: no drifts
--     as such; the hatchback's tail steps out some 30 degrees in a bend,
--     the car goes round the bend, and it pays for it in speed (102 to 76
--     km/h through the sharpest one).
--   * ScreenRecording_11-11 15-17, a Roblox city driving game: a planted
--     car, the tail a little out on a junction taken at 90 km/h (92 to 85),
--     straight to 155 km/h.
--
-- All four are tunes of the arcade drive (VehicleSim/Arcade.luau), which
-- sets how the nose swings directly; the tyre-physics drives could not be
-- made to turn side-on in half a second and hold it. Each is a partial
-- config merged over the car's own: `arcade` numbers and the camera's two
-- chase profiles. What each number does is beside it in CarConfig.arcade.
local ClipModes = {}

export type Mode = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

ClipModes.modes = {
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
	kitHajwala = {
		name = "Kit Hajwala",
		blurb = "The kit game's car: wheelspin slides, Turbo on T",
		over = {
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
		},
	},
	-- The hajwala game. The wheel turns the car at an even 220 deg/s to
	-- side-on and holds it there (opening to 110 degrees on a long hold, as
	-- the recording's 2.5 s one does); letting go brings it back at the
	-- same pace. Side-on the car keeps its speed and its path (no scrub, no
	-- slide drag, a fifth of the main tune's slide grip): the engine's push
	-- along the nose is what walks it toward the nose's side, as the
	-- recording's car walks off the road onto the sand. Under 60 degrees
	-- the wheel pushes the path too, so a short press still moves the car
	-- over. The camera stays behind the way the car travels, side-on
	-- and past it too (swingMaxDeg).
	hajwalaGame = {
		name = "Hajwala Game",
		blurb = "Side-on in half a second, speed kept",
		over = {
			arcade = {
				enabled = true,
				driftAngleDeg = 110,
				angleStartShare = 0.84,
				angleBuildSeconds = 1.5,
				liftAngleScale = 0.85,
				angleResponseSeconds = 0.15,
				swingRateDegPerSec = 220,
				driftYawResponseSeconds = 0.06,
				maxYawAccelDegPerSec2 = 2000,
				yawBrakeShare = 0.8,
				finishTurnFromDeg = 150,
				slideAtSteer = 0.5,
				slideStartDeg = 6,
				slideKeepDeg = 4,
				driftG = 0.06,
				driftGSlow = 0.4,
				scrubShare = 0,
				driftDragG = 0,
				keepSpeed = 1,
				steerPathG = 0.35,
				steerPathGSlow = 0.8,
				lineG = 0,
			},
			camera = {
				swingMaxDeg = 135,
				profiles = {
					normal = { driftSwing = 1, noseLook = 0 },
					drift = { distance = 7.5, height = 3.2, driftSwing = 1, noseLook = 0, baseFov = 72, fovPerKmh = 0.08, maxFov = 92 },
				},
			},
		},
	},
	-- The sim clips' traffic cut-up: the weave as it was last measured
	-- against them (ArcadeFeels at 0356564, 2026-12-05). 34 degree slides
	-- that swing evenly, the wheel pushing the path so right, beat, left is
	-- one lane over, slide drag holding the speed in the clips' band; the
	-- camera turns with the nose as the clips' does.
	cutUp = {
		name = "Cut-Up",
		blurb = "Shallow slides, lane to lane",
		over = {
			arcade = {
				enabled = true,
				maxYawRateDegPerSec = 110,
				steerAsk = 8,
				slideFromSteer = 0.3,
				yawResponseSeconds = 0.1,
				driftYawResponseSeconds = 0.07,
				maxYawAccelDegPerSec2 = 700,
				driftAngleDeg = 34,
				angleStartShare = 1,
				angleBuildSeconds = 0.3,
				flickDipShare = 0,
				liftAngleScale = 0.7,
				angleResponseSeconds = 0.25,
				swingRateDegPerSec = 65,
				spinRateDegPerSec = 360,
				driftDragG = 0.9,
				lineG = 0,
				steerPathG = 0.55,
				steerPathGSlow = 0.9,
				yawBrakeShare = 0,
				slideStartDeg = 5,
				slideKeepDeg = 3,
				slideAtSteer = 0.6,
				gripReturnSeconds = 0.3,
			},
			camera = {
				profiles = {
					normal = { driftSwing = 1.0, noseLook = 0.4 },
					drift = { distance = 7.5, height = 2.6, driftSwing = 1.0, noseLook = 0.4, baseFov = 70, fovPerKmh = 0.11, maxFov = 96 },
				},
			},
		},
	},
	-- The night street racer: a car that grips and goes round its bends.
	-- Only the full wheel steps the tail out, to 30 degrees; the slide's
	-- path follows the nose nearly as a gripping tyre's would (so the car
	-- takes the bend), and it costs speed while it lasts. Quick to grip
	-- again.
	streetRacer = {
		name = "Street Racer",
		blurb = "Grips, slides shallow, pays in speed",
		over = {
			arcade = {
				enabled = true,
				driftAngleDeg = 30,
				angleStartShare = 1,
				angleResponseSeconds = 0.3,
				swingRateDegPerSec = 0,
				steerAsk = 2.6,
				slideFromSteer = 0.7,
				slideAtSteer = 2,
				driftG = 0.8,
				driftGSlow = 1.0,
				driftAlignRate = 4,
				driftDragG = 2.0,
				keepSpeed = 0.5,
				steerPathG = 0,
				lineG = 0,
				gripReturnSeconds = 0.25,
				handbrakeSpinDegPerSec = 150,
			},
			camera = {
				profiles = {
					normal = { driftSwing = 0.6, noseLook = 0 },
					drift = { distance = 7.5, height = 2.6, driftSwing = 0.6, noseLook = 0, baseFov = 70, fovPerKmh = 0.11, maxFov = 96 },
				},
			},
		},
	},
	-- The city driving game: planted. The wheel alone asks for no more than
	-- the tyres give, so the tail only shows on the limit (some 15 degrees)
	-- and is caught at once; the lever is what slides it.
	cityGrip = {
		name = "City Grip",
		blurb = "Planted, the lever slides it",
		over = {
			arcade = {
				enabled = true,
				gripG = 1.2,
				driftAngleDeg = 18,
				angleStartShare = 1,
				angleResponseSeconds = 0.3,
				swingRateDegPerSec = 0,
				steerAsk = 1.6,
				slideFromSteer = 0.8,
				slideAtSteer = 2,
				driftG = 0.95,
				driftGSlow = 1.1,
				driftAlignRate = 6,
				driftDragG = 0.6,
				keepSpeed = 0.4,
				steerPathG = 0,
				lineG = 0,
				gripReturnSeconds = 0.2,
				handbrakeSpinDegPerSec = 130,
			},
			camera = {
				profiles = {
					normal = { driftSwing = 0.8, noseLook = 0 },
					drift = { distance = 7.5, height = 2.6, driftSwing = 0.8, noseLook = 0, baseFov = 70, fovPerKmh = 0.11, maxFov = 96 },
				},
			},
		},
	},
} :: { [string]: Mode }

-- The button's order; off comes before the first and after the last.
ClipModes.order = { "kitHajwala", "hajwalaGame", "cutUp", "streetRacer", "cityGrip" }

-- The button (the top row's CLIPS tab while driving, and N): false takes it
-- away once a mode is picked or dropped.
ClipModes.button = true

-- The mode an attribute's value names, or nil for off.
function ClipModes.resolve(id: any): string?
	if type(id) == "string" and ClipModes.modes[id] then
		return id
	end
	return nil
end

return ClipModes
