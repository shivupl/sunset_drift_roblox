--!strict
-- Side variants of the arcade drive (CarConfig.arcade), for comparing feel by
-- driving: the owner decides by driving, not from a description, so the main
-- tune ships with a few others beside it (keep-design-variations). Studio's I
-- cycles them (client DriftStyle); the LocalPlayer attribute ArcadeFeel names
-- one. Each is a partial config merged over the car's styled config: its
-- `arcade` numbers and how the camera frames its slides (`camera`, which
-- CameraRig takes from the driven car's config). Once the owner picks, the
-- rest go: on 2026-12-05 the owner narrowed them to the three hajwala ones
-- ("narrow it down to these 3 now"); the weave's feels, Wide, Snappy and
-- the old tyres are in git (this file at 0356564).
local ArcadeFeels = {}

export type Feel = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

-- The tune before the weave (CarConfig.arcade until 2026-11-27), number for
-- number: 55 degree slides that settle over a second and run on down the
-- road. The main tune since 2026-12-05 is this with more control.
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
		over = { arcade = table.clone(HAJWALA), camera = HAJWALA_CAMERA },
	},
} :: { [string]: Feel }

ArcadeFeels.order = { "main", "more", "hajwala" }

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
