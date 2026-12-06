--!strict
-- Side variants of the arcade drive (CarConfig.arcade), for comparing feel by
-- driving: the owner decides by driving, not from a description, so the main
-- tune ships with a few others beside it (keep-design-variations). Studio's I
-- cycles them (client DriftStyle); the LocalPlayer attribute ArcadeFeel names
-- one. Each is a partial config merged over the car's styled config: its
-- `arcade` numbers and how the camera frames its slides (`camera`, which
-- CameraRig takes from the driven car's config). Once the owner picks, the
-- rest go.
local ArcadeFeels = {}

export type Feel = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

local function with(base: { [string]: any }, over: { [string]: any }): { [string]: any }
	local out = table.clone(base)
	for k, v in over do
		out[k] = v
	end
	return out
end

-- The tune before the weave (CarConfig.arcade until 2026-11-27), number for
-- number: 55 degree slides that settle over a second and run on down the
-- road. The main tune since 2026-12-05 is this with more control; the older
-- feels below were variants of it, so each is this plus its own numbers.
local HAJWALA = {
	maxYawRateDegPerSec = 75,
	steerAsk = 3.5,
	slideFromSteer = 0.5,
	yawResponseSeconds = 0.12,
	driftYawResponseSeconds = 0.2,
	maxYawAccelDegPerSec2 = 400,
	driftAngleDeg = 55,
	angleStartShare = 1,
	flickDipShare = 0,
	liftAngleScale = 0.65,
	angleResponseSeconds = 0.4,
	swingRateDegPerSec = 0,
	driftDragG = 0.3,
	lineG = 0,
	steerPathG = 0,
	yawBrakeShare = 0,
	slideStartDeg = 9,
	slideKeepDeg = 5,
	slideAtSteer = 2,
	gripReturnSeconds = 0.4,
}

-- ...and its camera: part of the way round with the nose, and back and up
-- for a slide past 25 degrees (CarConfig.camera's profiles again since
-- 2026-12-05).
local HAJWALA_CAMERA = {
	profiles = {
		normal = { driftSwing = 0.3, noseLook = 0 },
		drift = { distance = 8.5, height = 3.0, driftSwing = 0.7, noseLook = 0, baseFov = 74, fovPerKmh = 0.1, maxFov = 98 },
	},
}

-- The weave (CarConfig.arcade 2026-11-27 to 12-05, off the owner's clips of a
-- sim car cutting through traffic, ig_vids; TUNING.md "arcade"), as it was
-- last: 34 degree slides that swing evenly, the wheel steering the path. The
-- owner, after it: "still sucks. literally i want the old hajwala feel i had
-- before this with more control". Its feels below are this plus their own.
local WEAVE = {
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
}

-- ...and the weave's camera profiles (the CLIP view on the CAM button is the
-- clips' own camera; these frame it in the others).
local WEAVE_CAMERA = {
	profiles = {
		normal = { driftSwing = 1.0, noseLook = 0.4 },
		drift = { distance = 7.5, height = 2.6, driftSwing = 1.0, noseLook = 0.4, baseFov = 70, fovPerKmh = 0.11, maxFov = 96 },
	},
}

-- The weave as it was on 2026-11-28, before the wheel steered the path: the
-- path bends toward the nose at driftG and the line holds a highway slide in
-- its lane.
local WEAVE28 = with(WEAVE, { steerPathG = 0, lineG = 1.0, driftDragG = 0.5, driftAngleDeg = 40, angleResponseSeconds = 0.2, swingRateDegPerSec = 85 })

ArcadeFeels.feels = {
	-- Hajwala with more control (2026-12-05): the old tune's 55 degree
	-- slides, swing and camera, but the arrows are answered sooner and the
	-- wheel steers the path, so a tap turns the car and stops turning it.
	main = {
		name = "Hajwala",
		blurb = "The tune in CarConfig.arcade",
		over = {},
	},
	-- More of the same: the wheel steers the path harder and the nose
	-- answers quicker still.
	more = {
		name = "Hajwala More",
		blurb = "Hajwala, more control",
		over = { arcade = { steerPathG = 0.65, steerPathGSlow = 1.0, angleResponseSeconds = 0.2, driftYawResponseSeconds = 0.1, maxYawAccelDegPerSec2 = 800 } },
	},
	-- The drive until 2026-11-27, exactly.
	hajwala = {
		name = "Hajwala Old",
		blurb = "The drive before the weave",
		over = { arcade = with(HAJWALA, {}), camera = HAJWALA_CAMERA },
	},
	-- The weave, as last built (2026-12-05).
	weave = {
		name = "Weave",
		blurb = "The clips' weave",
		over = { arcade = with(WEAVE, {}), camera = WEAVE_CAMERA },
	},
	-- More path for the same wheel, and the nose a little quicker.
	sharp = {
		name = "Weave Sharp",
		blurb = "The weave, steering harder",
		over = { arcade = with(WEAVE, { steerPathG = 0.75, steerPathGSlow = 1.05, angleResponseSeconds = 0.15, swingRateDegPerSec = 110 }), camera = WEAVE_CAMERA },
	},
	-- The weave's slide before its gentler one: 40 degrees, quicker.
	quick = {
		name = "Weave Quick",
		blurb = "Bigger, quicker slides",
		over = { arcade = with(WEAVE, { driftAngleDeg = 40, angleResponseSeconds = 0.2, swingRateDegPerSec = 85 }), camera = WEAVE_CAMERA },
	},
	-- Clip 4's S2000: smaller, softer slides (about 20 in the frame).
	tight = {
		name = "Weave Tight",
		blurb = "Clip 4: smaller, softer slides",
		over = { arcade = with(WEAVE, { driftAngleDeg = 28, swingRateDegPerSec = 55 }), camera = WEAVE_CAMERA },
	},
	-- Clip 2's Supra: bigger slides (about 30 in the frame), quicker.
	wild = {
		name = "Weave Wide",
		blurb = "Clip 2: bigger, quicker slides",
		over = { arcade = with(WEAVE, { driftAngleDeg = 44, angleResponseSeconds = 0.2, swingRateDegPerSec = 100 }), camera = WEAVE_CAMERA },
	},
	-- The weave of 2026-11-28 (the line on, the wheel not steering the path).
	weave28 = {
		name = "Weave 28 Nov",
		blurb = "The weave before it steered the path",
		over = { arcade = with(WEAVE28, {}), camera = WEAVE_CAMERA },
	},
	-- The 28 Nov weave with more carve: each slide takes the car across a
	-- lane, so a left-right is a lane change and back.
	carve = {
		name = "Weave Carve",
		blurb = "The 28 Nov weave, crossing lanes",
		over = { arcade = with(WEAVE28, { driftG = 0.45, lineG = 0.5, lineFullDeg = 4 }), camera = WEAVE_CAMERA },
	},
	-- The weave as it was on 2026-11-27, read off the car's outline alone:
	-- slides that land near 25 and open to 41, and the camera looking
	-- straight down the road.
	weave27 = {
		name = "Weave 27 Nov",
		blurb = "The first weave",
		over = {
			arcade = with(WEAVE, {
				steerPathG = 0,
				lineG = 1.0,
				driftDragG = 0.5,
				driftAngleDeg = 42,
				angleStartShare = 0.62,
				angleBuildSeconds = 0.3,
				flickDipShare = 0.55,
				angleResponseSeconds = 0.2,
				swingRateDegPerSec = 125,
			}),
			camera = { profiles = { normal = { driftSwing = 0.85, noseLook = 0 }, drift = { driftSwing = 0.85, noseLook = 0 } } },
		},
	},
	-- Bigger angles that settle slower and run straighter: the long
	-- one-sided hajwala slide.
	wide = {
		name = "Wide",
		blurb = "Bigger, floatier slides",
		over = { arcade = with(HAJWALA, { driftAngleDeg = 70, angleResponseSeconds = 0.55, driftG = 0.22, handbrakeSpinDegPerSec = 170 }), camera = HAJWALA_CAMERA },
	},
	-- Smaller angles that come quicker and let go sooner: twitchy and
	-- precise.
	snappy = {
		name = "Snappy",
		blurb = "Quick, tight slides",
		over = { arcade = with(HAJWALA, { driftAngleDeg = 45, angleResponseSeconds = 0.25, driftYawResponseSeconds = 0.14, gripReturnSeconds = 0.25 }), camera = HAJWALA_CAMERA },
	},
	-- The tyre model with its assists, as it was before the arcade drive.
	classic = {
		name = "Old tyres",
		blurb = "The drive before the arcade one",
		over = { arcade = { enabled = false }, camera = HAJWALA_CAMERA },
	},
} :: { [string]: Feel }

ArcadeFeels.order = { "main", "more", "hajwala", "weave", "sharp", "quick", "tight", "wild", "weave28", "carve", "weave27", "wide", "snappy", "classic" }

-- The phone's switch: a DRIFT tab on the top row while driving on a phone
-- (TopBar), cycling the feels as I does in Studio, but in any server, so
-- the owner can compare them on their phone (2026-11-07: "make a switch
-- drift mode button for mobile first"). Players see it too while it is on;
-- false takes the tab away once a feel is picked.
ArcadeFeels.phoneButton = true

function ArcadeFeels.resolve(id: any): string
	if type(id) == "string" and ArcadeFeels.feels[id] then
		return id
	end
	return "main"
end

return ArcadeFeels
