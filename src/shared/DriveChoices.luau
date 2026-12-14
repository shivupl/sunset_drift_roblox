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
	-- How much it asks of the driver, 1 to 3, drawn as bars (the owner: "it
	-- is kind of like easy medium and hard"). Not measured: it follows how
	-- the three were built.
	level: number,
	-- Its picture, large and faint behind its name: one of `icons.names`.
	emblem: string,
	-- The word beside its bars, and what the menu says of it once it is
	-- the picked one. The owner, 2026-12-14, of the second round: "still
	-- not fully there in terms of what it conveys. think of the words u
	-- can couple easy middle pro or something. also a short desc about
	-- each somehow maybe after you click it". (Their ask: the UI's rule is
	-- otherwise no descriptive lines.) The words are a first wording, not
	-- measured against each other: theirs to change.
	tier: string,
	about: string,
}

local DriveChoices = {
	-- In the menu's order: the two ready-made ones, then the one you tune.
	choices = {
		-- Weaving side to side down the road: the steadier drive.
		{ id = "tanteel", name = "TANTEEL", arabic = "تنطيل", feel = "control", level = 1, emblem = "drift", tier = "EASY", about = "Smooth side to side slides down the road. The steady one to learn on." },
		-- Spinning round: the quick swing on a tap of the arrow.
		{ id = "takhmees", name = "TAKHMEES", arabic = "تخميس", feel = "control", clip = "kitTap", level = 2, emblem = "tyre", tier = "MEDIUM", about = "Tap an arrow and the back swings round. Quick spins and donuts." },
		-- The sport's own name for the full car: the A-Chassis kit car.
		{ id = "hajwala", name = "HAJWALA", arabic = "هجولة", kit = "loose16Swing", level = 3, emblem = "engine", tier = "PRO", about = "The full loose car, nothing held for you. Set its grip, weight and steering in TUNE." },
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
	-- attribute DriveMenuLook, stepped by the menu's LAYOUT button). The
	-- first round (cards, rail, ladder: plain rounded boxes) the owner
	-- called "really bad", then, 2026-12-14: "delete layout 4,5,6. for the
	-- ones we have further polish them. then make more menu options as
	-- well that are more polished and simple and easy to understand as a
	-- whole with the descriptions also". All six are built from the UI's
	-- own pieces (the slanted card, the glass panel with its gold rim,
	-- raised blocks over a lip, the orange fade):
	--   posters three slanted posters over a dimmed road, the Arabic large
	--           on each; the picked one the raised light block, its line
	--           and TUNE on a strip under them
	--   gate    a gear lever's gate on a glass panel: a knob that slides
	--           to the drive you tap, the tuned car's socket apart
	--   tiles   raised tiles in the top right corner under the cash, the
	--           left menu's kind, nothing dimmed: the three drives and
	--           TUNE in one row (a column there covered the gas pedal:
	--           captured 2026-12-14, the pedal's top 168 px down)
	--   list    the plain one: three rows on a glass panel, each with its
	--           tier, its names and its line, nothing to tap to learn
	--   steps   the bars themselves, large: three raised blocks, each
	--           taller than the one before, the picked one's line under
	--   detail  names down the left, the picked one large on the right
	looks = { "posters", "gate", "tiles", "list", "steps", "detail" },
	layout = "LAYOUT",
	-- The top row's button is an icon on a disc, as its other tools are.
	-- The owner: "for the icons actually put some and let me choose" (and,
	-- 2026-12-06, of the row's icons: "dont make the icons - find already
	-- existing ones out there"). Six from open sets, white, a 256 px cell
	-- each, three across (assets/generated/ui/toprow/final/drive_icons.png,
	-- its SVGs in src/): Tabler's steering-wheel, manual-gearbox, gauge and
	-- engine (MIT), Material Design Icons' car-traction-control and tire
	-- (Apache 2.0). The menu's ICON button steps them (the LocalPlayer's
	-- attribute DriveIcon, 1 to 6); `pick` shows until one is chosen.
	icons = {
		sheet = "rbxassetid://119300928675176",
		cell = 256,
		across = 3,
		names = { "wheel", "shifter", "drift", "tyre", "gauge", "engine" },
		pick = 1,
		attribute = "DriveIcon",
		word = "ICON",
		-- The drawing as a share of its disc's width.
		size = 0.62,
	},
	-- The bars: each one's width, the gap, their heights.
	level = { width = 5, gap = 3, heights = { 7, 11, 15 } },
	posters = {
		tall = 150, wide = { 196, 236 }, gap = 8, apart = 22, head = 36,
		arabic = 42, name = 22, grow = 1.05,
		-- The picked drive's line under the posters: its height.
		info = 60,
		-- The emblem: its side as a share of the poster's height, how
		-- see-through on the picked light poster and on a dark one (0
		-- solid .. 1 clear; at 0.9 on the dark ones it fought the Arabic
		-- over it, captured 2026-12-14).
		emblem = 0.74, emblemAlpha = 0.9, emblemDark = 0.95,
	},
	gate = {
		size = Vector2.new(640, 312), pad = 20, about = 40, head = 36, at = { 120, 290, 520 },
		arabic = 32, name = 16, slot = 28, knob = 38, socket = 48, slotY = 146,
	},
	tiles = { tile = 82, gap = 6, apart = 12, head = 38, side = 12, top = 4, arabic = 26, name = 14, radius = 12, about = 46 },
	-- The tier word's size beside its bars, and the description's.
	tierSize = 12, aboutSize = 14,
	-- On a strip that says the picked drive: the room a letter of its
	-- tier word takes, and TUNE's width.
	tierAdvance = 13, tuneWide = 150,
	list = { width = 620, pad = 16, head = 36, row = 58, gap = 6, nameX = 108, arabic = 19, about = 13, tune = 120 },
	-- (The shortest step at 96 crowded its tier and its Arabic: captured.)
	steps = { wide = 184, tall = { 112, 134, 156 }, gap = 8, head = 36, info = 60, arabic = 30, name = 20 },
	detail = { width = 640, pad = 16, head = 36, tab = Vector2.new(196, 52), gap = 6, arabic = 40, about = 15, emblem = 0.7 },
	-- Sizes in the UI's reference pixels (Theme.ref). `press` is the
	-- height of every button: 50 is 44 px on the emulated phone (scale
	-- 0.89), the UI's smallest target; at 30 to 44 they read 27 to 39 px.
	press = 50,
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
	-- 0.6 at first: the driving HUD (the dial, the pedals, the arrows)
	-- read through it as clutter round the menu (captured 2026-12-14).
	scrim = 0.28,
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
