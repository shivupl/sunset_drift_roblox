--!strict
-- SUNSET's flat art (Versions.luau), drawn by tools/concepts/hud_art.swift
-- into assets/generated/ui/hud/final and uploaded from Studio on 2026-11-12:
-- white, for ImageColor3 to tint. Re-draw and re-upload to change one.
return {
	chevron = "rbxassetid://82662539512780", -- chevron, 256: a thick <; the right arrow is this, turned
	pedalGas = "rbxassetid://96419032433325", -- pedal_gas, 400x1000: a plate with drilled holes
	pedalBrake = "rbxassetid://122650201800219", -- pedal_brake, 640x404: a plate with slanted slots
	arcMain = "rbxassetid://101985127111190", -- arc_main, 1024x200: the start bar and the ticks up to the redline
	arcRed = "rbxassetid://76421597840300", -- arc_red, 1024x200: the redline's ticks, on the same canvas
	gaugeMain = "rbxassetid://75889944412551", -- gauge_main, 512: the round dial's rim and ticks, -140 to 50 degrees
	gaugeRed = "rbxassetid://90729076982477", -- gauge_red, 512: its redline, 50 to 100 degrees, same canvas
	-- The arc as hud_art.swift draws it, in its canvas's pixels (y down):
	-- tick centres on a circle of radius `r` about (cx, cy), from `from` to
	-- `to` degrees off straight up; the redline's ticks start at `red`.
	arc = { w = 1024, h = 200, cx = 512, cy = 1014.6, r = 973.6, from = -29, to = 29, red = 18.5, tickW = 5 },
}
