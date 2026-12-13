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

-- The kit variations (the owner, 2026-12-12, of the kit mode: "closer but
-- still not great, stick with the a chasis but create some more unique non
-- biased modes for this type of hajwala gameplay. make it as satisfying and
-- rewarding as possible and do any forum research or anything you want make
-- a couple perfect variations"). Each is the kit mode above (its gearbox,
-- all-wheel drive, Turbo, weight block and camera) with the numbers below
-- over it. What the kit mode did under fixed presses at 185 km/h, measured
-- that day, is what they are built against: a wheel held 1.6 s span the car
-- round for good (459 degrees in 5 s, 185 down to 156 km/h), and a 0.45 s
-- press made a 29 degree slide that wagged 18 degrees back the other way.
-- Two things are behind both. The kit's counter-steer only works with the
-- hands off and fades again past side-on, so nothing stops a held wheel.
-- And the front tyres only steer a sliding car by pulling along the way
-- they point (sideways they drag the same whichever way they are turned),
-- so the car's turning is slow to start and slow to stop. The variations
-- give the rack the slide's angle to steer by (CarConfig.physical
-- counterSteerAngleDeg and the three numbers after it) and, in two of
-- them, more to pull with. TUNING.md "The kit variations" has each one
-- against the kit mode on the same presses.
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
local kit = ClipModes.modes.kitHajwala.over
-- All three leave the wheel to the driver under 40 km/h (the kit's rule
-- starts at 10). The rack reads how fast the slide's angle is changing, and
-- at a walking pace on spinning wheels that reading is noise: from 10 km/h
-- it turned the car 3.6 degrees in the first second of a launch and the car
-- was 13 m off its line by 142 km/h; from 40 it was 0.1 m off.
local RACK_FROM_KMH = 40

-- Hold: the wheel asks for the slide. Held, the car turns side-on in about
-- a second and rides there for as long as it is held; let go, it is
-- straight again in under a second; pressed the other way, it swings
-- across. It cannot be spun.
ClipModes.modes.kitHold = {
	name = "Kit Hold",
	blurb = "Hold the wheel to ride side-on, let go to straighten",
	over = merged(kit, {
		physical = {
			-- A held wheel is an 80 degree slide (it rides between 76 and
			-- 92). At 85 with no stopping distance a swing across ran on
			-- to 117.
			counterSteerHoldDeg = 80,
			counterSteerFromKmh = RACK_FROM_KMH,
			-- Full lock until the car is within 30 degrees of what is
			-- asked, then easing off.
			counterSteerAmt = 1,
			counterSteerAngleDeg = 30,
			counterSteerLeadSeconds = 0.1,
			-- At 300 the swing across was slower (30 degrees past straight
			-- 1.1 s after the other key; 49 at 450) and stopped no cleaner.
			counterSteerStopDegPerSec2 = 450,
			-- A quicker rack than the kit's 3 and 6, and not slowed with
			-- speed: the rack steers for the angle now, so its own delay
			-- is only lag (on the kit's car, half a second into a press:
			-- 11 degrees of slide with the kit's rack, 19 with this one).
			steerFracPerSec = 8,
			steerReturnFracPerSec = 10,
			steerSpeedMin = 1,
			-- Lighter wheels and a third more grip, with the engine up by
			-- the same third so the wheels still spin in a slide: each on
			-- its own put the car side-on sooner (kit car 58 degrees a
			-- second into the press; 12 kg wheels 80; 0.55 tyres 70), and
			-- the grip is what the front tyres pull the car straight with.
			-- A wider lock (50 degrees for 38) changed nothing, so the lock
			-- stays.
			wheelMassKg = 12,
			frontFriction = 0.55,
			rearFriction = 0.55,
		},
		drivetrain = { powerScale = 1.34 },
	}),
}

-- Glide: Hold's rule on the kit's own car (its 0.41 tyres, its engine, its
-- 22 kg wheels), asked for a shallower slide. The swing is slower and the
-- car loses no speed in it.
ClipModes.modes.kitGlide = {
	name = "Kit Glide",
	blurb = "Long shallow slides on the kit's own grip",
	over = merged(kit, {
		physical = {
			-- A held wheel is a 55 degree slide (it rides between 51 and 64).
			counterSteerHoldDeg = 55,
			counterSteerFromKmh = RACK_FROM_KMH,
			counterSteerAmt = 1,
			counterSteerAngleDeg = 30,
			counterSteerLeadSeconds = 0.15,
			-- The kit's car turns more slowly than Hold's, so the rack
			-- counts on less to stop a swing with.
			counterSteerStopDegPerSec2 = 250,
			steerFracPerSec = 5,
			steerReturnFracPerSec = 8,
			steerSpeedMin = 1,
		},
	}),
}

-- Spin: the wheel turns the car, as in the kit, and keeps turning it for
-- as long as it is held: about 1.6 s of wheel is one full turn. Let go and
-- the rack catches the car at the next straight, from any angle. A short
-- press is a slide that catches itself. Hold's car (grip, engine, wheels).
ClipModes.modes.kitSpin = {
	name = "Kit Spin",
	blurb = "Hold the wheel round for a 360, let go and it catches",
	over = merged(kit, {
		physical = {
			-- Hands off only (counterSteerHands stays the kit's 0.1): the
			-- full lock from 30 degrees of slide (45 / 1.5), all the way
			-- round.
			counterSteerAmt = 1.5,
			counterSteerAngleDeg = 45,
			counterSteerFromKmh = RACK_FROM_KMH,
			counterSteerLeadSeconds = 0.1,
			counterSteerStopDegPerSec2 = 450,
			steerFracPerSec = 8,
			steerReturnFracPerSec = 10,
			steerSpeedMin = 1,
			wheelMassKg = 12,
			frontFriction = 0.55,
			rearFriction = 0.55,
		},
		drivetrain = { powerScale = 1.34 },
	}),
}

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
ClipModes.modes.kitTap = {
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
}

-- Tap Whip: a little more of the drive to the front (52%) and a 47 degree
-- lock. A tap from straight barely moves it (4 degrees; Tap: 11 to 15), so
-- it takes a longer press to break loose. Sideways it comes back sooner
-- (the first swing stops at 76 to 95 degrees, straight again at 12.0 to
-- 12.3 s), and an arrow still down when it gets there throws it across:
-- 130 to 170 degrees the other way in two runs of five, 30 to 37 in three.
ClipModes.modes.kitTapWhip = {
	name = "Kit Tap Whip",
	blurb = "Comes back across harder",
	over = merged(kit, {
		physical = {
			rawArrows = true,
			maxSteerDeg = 47,
			steerAtSpeedDeg = 47,
			steerFracPerSec = 4,
			steerReturnFracPerSec = 10,
		},
		drivetrain = { frontShare = 0.52 },
	}),
}

-- Tap Calm: the kit mode's car with the one stock rule the kit mode left
-- out, the kit's steering fade (its SteerDecay and MinSteer: less lock the
-- faster the car goes). Here the lock falls from 38 degrees to 20 by 195
-- km/h; the stock tune's 25% (9.5 degrees) was tried too and a tap barely
-- turns the car. Slides build slowly, stay under about 85 degrees and come
-- back slowly: a 1 s press is a 65 degree slide that is straight again 2.5
-- s after the arrow is let go.
ClipModes.modes.kitTapCalm = {
	name = "Kit Tap Calm",
	blurb = "Less lock at speed: long slow slides",
	over = merged(kit, {
		physical = { rawArrows = true, steerAtSpeedDeg = 20, steerReturnFracPerSec = 10 },
	}),
}

-- The button's order; off comes before the first and after the last.
ClipModes.order = {
	"kitTap",
	-- Then: "lets narrow it down to 3: hajwala control, kit tap. and then
	-- the kit button with the a chasis". The other six Kit modes are parked
	-- below with the four before them.
	-- The owner, 2026-12-14, narrowing the buttons down: "remove the
	-- following buttons: ... city drift, street racer, city grip, cut up,
	-- hajwala game". hajwalaGame, cutUp, streetRacer and cityGrip stay
	-- defined above, off the list; put an id back here to bring one back.
	-- (No mode is called City Drift.)
}

-- Defined and kept, off the buttons on purpose (the four above).
ClipModes.parked = { "kitTapWhip", "kitTapCalm", "kitHold", "kitGlide", "kitSpin", "kitHajwala", "hajwalaGame", "cutUp", "streetRacer", "cityGrip" }

-- The button (the top row's CLIPS tab while driving, and N): false takes it
-- away once a mode is picked or dropped.
-- The owner, 2026-12-13: "remove all the irrelevant drift options for right now" (the work is on the kit cars).
-- Back on, 2026-12-13 late: the owner wants "the other modes we were
-- shuffling though" beside the settled kit car, to narrow down from.
-- Off again, 2026-12-14: the drive menu (Shared.DriveChoices) offers the
-- drives; the owner, "cleanup the reamining test UI".
ClipModes.button = false

-- The mode an attribute's value names, or nil for off.
function ClipModes.resolve(id: any): string?
	if type(id) == "string" and ClipModes.modes[id] then
		return id
	end
	return nil
end

return ClipModes
