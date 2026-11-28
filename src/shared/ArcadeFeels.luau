--!strict
-- Side variants of the arcade drive (CarConfig.arcade), for comparing feel by
-- driving: the owner decides by driving, not from a description, so the main
-- tune ships with a few others beside it (keep-design-variations). Studio's I
-- cycles them (client DriftStyle); the LocalPlayer attribute ArcadeFeel names
-- one. Each is a partial config merged over the car's styled config: its
-- `arcade` numbers and, since the weave, how the camera frames its slides
-- (`camera`, which CameraRig takes from the driven car's config). Once the
-- owner picks, the rest go.
local ArcadeFeels = {}

export type Feel = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

-- The tune before the weave (CarConfig.arcade until 2026-11-27), number for
-- number: 55 degree slides that settle over a second and run on down the
-- road. The older feels below were variants of it, so each is this plus its
-- own numbers.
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
	slideStartDeg = 9,
	slideKeepDeg = 5,
	slideAtSteer = 2,
	gripReturnSeconds = 0.4,
}

-- ...and its camera: part of the way round with the nose, and back and up
-- for a slide past 25 degrees.
local HAJWALA_CAMERA = {
	profiles = {
		normal = { driftSwing = 0.3, noseLook = 0 },
		drift = { distance = 8.5, height = 3.0, driftSwing = 0.7, noseLook = 0, baseFov = 74, fovPerKmh = 0.1, maxFov = 98 },
	},
}

local function hajwala(over: { [string]: any }): { [string]: any }
	local out = table.clone(HAJWALA)
	for k, v in over do
		out[k] = v
	end
	return out
end

ArcadeFeels.feels = {
	-- The weave (the owner's clips of a sim car cutting through traffic,
	-- 2026-11-27, read again 2026-11-28 with the camera's own turn taken
	-- out): 40 degree slides, about 26 in the frame with the camera turning
	-- toward the nose, the car running on down its lane.
	main = {
		name = "Weave",
		blurb = "The tune in CarConfig.arcade",
		over = {},
	},
	-- The same swing with more carve: each slide takes the car across a
	-- lane, so a left-right is a lane change and back.
	carve = {
		name = "Weave Carve",
		blurb = "The weave, crossing lanes",
		over = { arcade = { driftG = 0.45, lineG = 0.5, lineFullDeg = 4 } },
	},
	-- Clip 4's S2000: 33 degree slides, 20 to 22 in the frame, coming in
	-- over half a second.
	tight = {
		name = "Weave Tight",
		blurb = "Clip 4: smaller, softer slides",
		over = { arcade = { driftAngleDeg = 33, swingRateDegPerSec = 70 } },
	},
	-- Clip 2's Supra: 47 degree slides, 30 to 32 in the frame, quicker.
	wild = {
		name = "Weave Wide",
		blurb = "Clip 2: bigger, quicker slides",
		over = { arcade = { driftAngleDeg = 47, angleResponseSeconds = 0.17, swingRateDegPerSec = 120 } },
	},
	-- The weave as it was on 2026-11-27, read off the car's outline alone:
	-- slides that land near 25 and open to 41, and the camera looking
	-- straight down the road. Kept to compare (the owner: "still doesnt
	-- seem the same as the video").
	weave27 = {
		name = "Weave 27 Nov",
		blurb = "The first weave",
		over = {
			arcade = {
				driftAngleDeg = 42,
				angleStartShare = 0.62,
				angleBuildSeconds = 0.3,
				flickDipShare = 0.55,
				angleResponseSeconds = 0.2,
				swingRateDegPerSec = 125,
			},
			camera = { profiles = { normal = { driftSwing = 0.85, noseLook = 0 }, drift = { driftSwing = 0.85, noseLook = 0 } } },
		},
	},
	-- The drive until 2026-11-27.
	hajwala = {
		name = "Hajwala",
		blurb = "The drive before the weave",
		over = { arcade = hajwala({}), camera = HAJWALA_CAMERA },
	},
	-- Bigger angles that settle slower and run straighter: the long
	-- one-sided hajwala slide.
	wide = {
		name = "Wide",
		blurb = "Bigger, floatier slides",
		over = { arcade = hajwala({ driftAngleDeg = 70, angleResponseSeconds = 0.55, driftG = 0.22, handbrakeSpinDegPerSec = 170 }), camera = HAJWALA_CAMERA },
	},
	-- Smaller angles that come quicker and let go sooner: twitchy and
	-- precise.
	snappy = {
		name = "Snappy",
		blurb = "Quick, tight slides",
		over = { arcade = hajwala({ driftAngleDeg = 45, angleResponseSeconds = 0.25, driftYawResponseSeconds = 0.14, gripReturnSeconds = 0.25 }), camera = HAJWALA_CAMERA },
	},
	-- The tyre model with its assists, as it was before the arcade drive.
	classic = {
		name = "Old tyres",
		blurb = "The drive before the arcade one",
		over = { arcade = { enabled = false }, camera = HAJWALA_CAMERA },
	},
} :: { [string]: Feel }

ArcadeFeels.order = { "main", "tight", "wild", "carve", "weave27", "hajwala", "wide", "snappy", "classic" }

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
