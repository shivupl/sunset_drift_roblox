--!strict
-- The arcade drive's feels (CarConfig.arcade underneath): partial configs
-- merged over the car's styled config, named by the LocalPlayer attribute
-- ArcadeFeel (client DriftStyle). The drive menu's TANTEEL and TAKHMEES are
-- both on Hajwala Control (Shared.DriveChoices); `main` is the plain tune,
-- for a car no drive was picked for.
--
-- History. The feels were side variants for the owner to compare by
-- driving (keep-design-variations), cycled by Studio's I and a phone DRIFT
-- tab: Wide, Snappy, the old tyres, Hajwala Quick, and on drive-test
-- (2026-12-11) three on the physical drive (Physics Raw, Grip, Hajwala).
-- The owner narrowed them on 2026-12-14 ("lets narrow it down to 3: hajwala
-- control, kit tap. and then the kit button with the a chasis"); the others
-- and their switches were removed 2026-12-16 (on the branch
-- backup/hajwala-main-2026-12-16). TUNING.md has what each measured.
local ArcadeFeels = {}

export type Feel = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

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
	-- drive-rework's main tune.
	control = {
		name = "Hajwala Control",
		blurb = "Hajwala, the wheel steers the slide",
		over = { arcade = control({}) },
	},
} :: { [string]: Feel }

-- The feel an attribute's value names; `main` for none.
function ArcadeFeels.resolve(id: any): string
	if type(id) == "string" and ArcadeFeels.feels[id] then
		return id
	end
	return "main"
end

return ArcadeFeels
