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
-- the old tyres are in git (this file at 0356564). The same day "Hajwala
-- More" made way for "Hajwala Quick", the main tune going smoother.
local ArcadeFeels = {}

export type Feel = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

-- Branch drive-test (2026-12-11; the owner: "let me test drive rework in
-- game so add those variants to the current variants we have on main"):
-- main's four feels as they are on main (the main tune is the old hajwala
-- drive again, CarConfig.arcade), and drive-rework's two beside them.
-- drive-rework's third, "Hajwala Old", is the main tune here, number for
-- number, so it is not listed twice.

-- Hajwala with control (drive-rework's main tune, 2026-12-05): the old
-- tune's 55 degree slides, swing, camera and nose pace, the wheel steering
-- the path so a tap turns the car and stops turning it, the nose slowing
-- in time to land. (The first "with control" answered quicker, at 0.25 /
-- 0.12 / 650; the owner: "its to snappy ... not as fluid as my other
-- one".) What each number does is beside it in CarConfig.arcade.
ArcadeFeels.CONTROL = {
	steerPathG = 0.6,
	yawBrakeShare = 0.8,
	driftDragG = 0.6,
}

local function control(more: { [string]: any }): { [string]: any }
	local out = table.clone(ArcadeFeels.CONTROL) :: { [string]: any }
	for k, v in more do
		out[k] = v
	end
	return out
end

ArcadeFeels.feels = {
	main = {
		name = "Main",
		blurb = "The tune in CarConfig.arcade",
		over = {},
	},
	-- Bigger angles that settle slower and run straighter: the long
	-- one-sided hajwala slide.
	wide = {
		name = "Wide",
		blurb = "Bigger, floatier slides",
		over = { arcade = { driftAngleDeg = 70, angleResponseSeconds = 0.55, driftG = 0.22, handbrakeSpinDegPerSec = 170 } },
	},
	-- Smaller angles that come quicker and let go sooner: twitchy and
	-- precise.
	snappy = {
		name = "Snappy",
		blurb = "Quick, tight slides",
		over = { arcade = { driftAngleDeg = 45, angleResponseSeconds = 0.25, driftYawResponseSeconds = 0.14, gripReturnSeconds = 0.25 } },
	},
	-- The tyre model with its assists, as it was before the arcade drive.
	classic = {
		name = "Old tyres",
		blurb = "The drive before the arcade one",
		over = { arcade = { enabled = false } },
	},
	-- drive-rework's main tune.
	control = {
		name = "Hajwala Control",
		blurb = "Hajwala, the wheel steers the slide",
		over = { arcade = control({}) },
	},
	-- drive-rework's "Hajwala Quick": the same, the nose a little quicker.
	quick = {
		name = "Hajwala Quick",
		blurb = "Hajwala Control, a little quicker",
		over = { arcade = control({ angleResponseSeconds = 0.32, driftYawResponseSeconds = 0.16, maxYawAccelDegPerSec2 = 520 }) },
	},
} :: { [string]: Feel }

ArcadeFeels.order = { "main", "wide", "snappy", "classic", "control", "quick" }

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
