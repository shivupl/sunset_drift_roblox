--!strict
-- The drives a player chooses between, and the menu that offers them
-- (client DriveMenu; the top row's DRIVE button opens it while driving).
--
-- The owner, 2026-12-14, after narrowing every test mode down to three
-- ("hajwala control, kit tap. and then the kit button with the a chasis"):
-- "if i wanted to allow the user to chose between these how should i like
-- section them into a menu"; "it is kind of like easy medium and hard but i
-- wanna make kit achasis different from the other 2 ... as u can tune".
-- Of the names offered they took the moves' ("this i think sould be cool
-- but switch taakmees and tanteel"), then: "i want to make this its own
-- menu. have one menu button for it at the top ... make a couple unique
-- variations that are aligned with the rest of our overall UI. cleanup the
-- reamining test UI".
--
-- Two of the three are tunes of our own car (an arcade feel, and one of the
-- recordings' modes over it); the third is another car, the A-Chassis kit
-- car, which is the one with TUNE (KitTune.sliders).
export type Choice = {
	id: string,
	-- The move it is named for, as the menu writes it, and in Arabic.
	name: string,
	arabic: string,
	-- Our own car: the feel (ArcadeFeels) and, over it, one of the
	-- recordings' modes (ClipModes) or none.
	feel: string?,
	clip: string?,
	-- The kit car instead (a KitTune mode on KitTune.order).
	kit: string?,
}

local DriveChoices = {
	-- In the menu's order: the two ready-made ones, then the one you tune.
	choices = {
		-- Weaving side to side down the road: the steadier drive.
		{ id = "tanteel", name = "TANTEEL", arabic = "تنطيل", feel = "control" },
		-- Spinning round: the quick swing on a tap of the arrow.
		{ id = "takhmees", name = "TAKHMEES", arabic = "تخميس", feel = "control", clip = "kitTap" },
		-- The sport's own name for the full car: the A-Chassis kit car.
		{ id = "hajwala", name = "HAJWALA", arabic = "هجولة", kit = "loose16Swing" },
	} :: { Choice },
	-- What a car is on before anything is picked. (An unpicked car's feel
	-- resolves to Main, which is not one of the three.)
	start = "tanteel",
	-- The menu's title, as every screen's: English and Arabic.
	title = "DRIVE",
	titleArabic = "القيادة",
	-- The top row's button.
	button = "DRIVE",
	-- The kit car's sliders, from its card.
	tune = "TUNE",
	back = "BACK",
	-- The menu's layouts, for the owner to pick from (the LocalPlayer's
	-- attribute DriveMenuLook, stepped by the menu's LAYOUT button):
	--   cards   a panel in the middle: two cards, a line, the tuned car's
	--           wider card with TUNE on it; the Arabic large on each
	--   rail    a strip under the top row, nothing over the road: three
	--           slanted blocks and TUNE, English only
	--   ladder  a panel at the right edge: three rows stacked, English and
	--           Arabic on each, TUNE under the last
	looks = { "cards", "rail", "ladder" },
	layout = "LAYOUT",
	-- Sizes in the UI's reference pixels (Theme.ref). `press` is the
	-- height of every button: 50 is 44 px on the emulated phone (scale
	-- 0.89), the UI's smallest target; at 30 to 44 they read 27 to 39 px.
	press = 50,
	cards = { panel = Vector2.new(560, 288), card = Vector2.new(150, 160), wide = 186, pad = 16, gap = 12, head = 34 },
	rail = { top = 6, block = 140, tune = 96, gap = 4, group = 14 },
	ladder = { width = 250, pad = 10, gap = 8, head = 34, side = 10 },
	-- Over the driving controls and the kit's panels (KitTune.touch
	-- .displayOrder is 20).
	displayOrder = 40,
	-- The menu shuts when you leave the car. Swapping the kit car in or out
	-- puts the driver out of the seat for a few seconds (measured: the
	-- menu shut at 1.5 s, before the kit car was ready): after a pick it
	-- waits this long for the new seat, otherwise `leaveSeconds`.
	swapSeconds = 10,
	leaveSeconds = 1.5,
	-- How dark the road goes behind the middle panel (0 solid .. 1 clear).
	scrim = 0.6,
}

function DriveChoices.find(id: string?): Choice?
	for _, c in DriveChoices.choices do
		if c.id == id then
			return c
		end
	end
	return nil
end

-- The choice a car is on: the kit car's if it is that one, else the one
-- whose recordings' mode is on, else the one with no mode over its feel.
function DriveChoices.current(kitId: string?, clipId: string?): Choice
	for _, c in DriveChoices.choices do
		if kitId ~= nil and c.kit == kitId then
			return c
		end
	end
	if kitId == nil then
		for _, c in DriveChoices.choices do
			if c.kit == nil and c.clip ~= nil and c.clip == clipId then
				return c
			end
		end
	end
	for _, c in DriveChoices.choices do
		if c.kit == nil and c.clip == nil then
			return c
		end
	end
	return DriveChoices.choices[1]
end

return DriveChoices
