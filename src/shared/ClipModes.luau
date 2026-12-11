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
ClipModes.order = { "hajwalaGame", "cutUp", "streetRacer", "cityGrip" }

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
