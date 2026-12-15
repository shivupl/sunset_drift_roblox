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
	-- The move its picture drives (client DriveDemo, `demo` below): a
	-- weave, a spin, or a long sideways slide.
	move: string,
}

local DriveChoices = {
	-- In the menu's order: the two ready-made ones, then the one you tune.
	choices = {
		-- Weaving side to side down the road: the steadier drive.
		{ id = "tanteel", name = "TANTEEL", arabic = "تنطيل", feel = "control", level = 1, emblem = "drift", tier = "EASY", about = "Smooth side to side slides down the road. The steady one to learn on.", move = "weave" },
		-- Spinning round: the quick swing on a tap of the arrow.
		{ id = "takhmees", name = "TAKHMEES", arabic = "تخميس", feel = "control", clip = "kitTap", level = 2, emblem = "tyre", tier = "MEDIUM", about = "Tap an arrow and the back swings round. Quick spins and donuts.", move = "spin" },
		-- The sport's own name for the full car: the A-Chassis kit car.
		{ id = "hajwala", name = "HAJWALA", arabic = "هجولة", kit = "loose16Swing", level = 3, emblem = "engine", tier = "PRO", about = "The full loose car, nothing held for you. Tune its grip, weight and steering.", move = "slide" },
	} :: { Choice },
	-- What a car is on before anything is picked. (An unpicked car's feel
	-- resolves to Main, which is not one of the three.)
	-- The owner, 2026-12-15: "can you make the default/strarting mode the
	-- hajwala mode" ("tanteel" before). A kit drive here is taken once a
	-- session, the first time the player's own car is driven (client
	-- DriveMenu.takeStart); `startOwn` is what their own car is on under
	-- it, and where the place has no kit.
	start = "hajwala",
	startOwn = "tanteel",
	-- The change into a kit start is not seen: the screen is black from the
	-- moment the player's own car arrives until they are in the kit car
	-- (the owner, 2026-12-15, picking it from three ways to end the visible
	-- change of car: "do 1 then for now"). The server needs the own car to
	-- stand somewhere before it can build the kit car there, about 3 s.
	-- `settleSeconds`: in the kit car this long before the black clears;
	-- `fadeOutSeconds`: the clearing; `maxSeconds`: it clears anyway after
	-- this (no kit car came).
	startCover = { settleSeconds = 0.4, fadeOutSeconds = 0.4, maxSeconds = 8 },
	-- The menu's title, as every screen's: English and Arabic.
	title = "DRIVE",
	titleArabic = "القيادة",
	-- The top row's button.
	button = "DRIVE",
	-- The kit car's sliders, from its card.
	tune = "TUNE",
	-- `moves`' button: it takes the drive looked at; on the one the car
	-- has already it reads as the car menu's card does.
	go = "DRIVE",
	inUse = "IN USE",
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
	--
	-- Then the owner, 2026-12-14, of all six: "these are too quick and
	-- baseless and unpolished. i nned you to think of easy to understand
	-- asthetically pleasing menu options with neuance". What was wrong,
	-- seen beside the settled Settings screen: they floated over the
	-- driving HUD, which read through them; nothing lined up on one
	-- frame; and a drive was an icon and a word, where Settings' tiles
	-- show the thing they choose (its sky, its dial). So three more, first
	-- in the order, each a page as Settings is (the HUD and the top row
	-- away, the road blurred, BACK in its corner, one panel on the page's
	-- frame), and each drive a picture of its move: a road from above, a
	-- car driving the move and the marks it leaves (client DriveDemo).
	-- What sets the third drive apart (it is the one you tune) is said by
	-- a gold TUNABLE tag, and in `split` by the page's own two halves:
	--   moves   three tall strips of road side by side, the car driving
	--           up each as it does in the game; the picked one outlined
	--           and ticked as Settings' tile is, its move playing; its
	--           line and TUNE under them
	--   stage   the three as raised blocks down the left (the picked one
	--           the light block, as Settings' language is), its move
	--           playing large on the right over its line
	--   split   two panels, as Settings has: READY TO DRIVE with the two
	--           tunes of your own car, YOUR OWN TUNE with the tuned car
	--           and its TUNE; every drive's line always there
	-- The six before stay after them (none deleted unasked).
	--
	-- Then the owner, 2026-12-14, shown thirteen generated concepts for
	-- this menu in three rounds (assets/generated/ui/screens/drive, A to
	-- M): "implement k j and f. also make the animation way way better".
	-- Those three, first in the order, each a page and each on `moves`'
	-- rule (a tap looks, DRIVE takes it):
	--   tabs    K: three tabs along the panel's head, the light block
	--           sliding to the one looked at; under them one wide picture
	--           of its move, its line and DRIVE on the picture's foot
	--   thirds  J: no panel; three tall leaning pictures side by side as a
	--           character select is, each drive's words on its foot, the
	--           one looked at bright and outlined with DRIVE inside it
	--   slider  F: one wide picture with the drive's name large on it,
	--           and under it one slider with three stops (EASY, MEDIUM,
	--           PRO), its knob dragged or a stop tapped; DRIVE beside it
	-- (The owner, 2026-12-14: "remove layouts 7 and onwards for now":
	-- the six they had called quick and unpolished are off the button,
	-- `parked`; their code stays in client DriveMenu. Move a name back to
	-- `looks` to offer it again.)
	-- Then `drop` first (the owner, 2026-12-15, of the HUD's button: "it
	-- should be a smaller more simple menu ui than in the settings itself",
	-- six generated concepts N to S, then "for the hud drive menu go
	-- implement N for me to try"): three short rows hanging under the
	-- DRIVE button, the driving screen left as it is behind them; a tap on
	-- a row takes that drive and the menu shuts. A LAYOUT chip under it
	-- steps to the six pages, whose LAYOUT button steps back round to it
	-- ("let me switch between that one and the other ones").
	-- Then the pick (the owner, 2026-12-15, the dropdown tried beside the
	-- six pages on a LAYOUT chip: "lets narrow doewn to layout 3, icon 1"):
	-- `thirds`, third of the seven then on the chip, and the first icon,
	-- the steering wheel. The other six are parked with their code kept,
	-- and the LAYOUT and ICON buttons are off (`choosing`; true brings
	-- them back over whatever `looks` holds).
	-- Then a second to compare (2026-12-15: "make a variation of the same
	-- thing where the pannels are not slanted but straight"): `upright` is
	-- `thirds` with no lean (`DriveChoices.upright`). The LAYOUT button is
	-- back for the two; the icon stays picked (`icons.choosing`).
	-- (The owner, 2026-12-15, of the two: "go with layout 1/2". `upright`
	-- is parked and the LAYOUT button off again.)
	looks = { "thirds" },
	parked = { "upright", "drop", "tabs", "slider", "moves", "stage", "split", "posters", "gate", "tiles", "list", "steps", "detail" },
	choosing = false,
	-- The looks that are a page.
	pages = { upright = true, tabs = true, thirds = true, slider = true, moves = true, stage = true, split = true } :: { [string]: boolean },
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
		-- False since the pick: the ICON button is off and the attribute
		-- is not read.
		choosing = false,
		attribute = "DriveIcon",
		word = "ICON",
		-- The drawing as a share of its disc's width.
		size = 0.62,
	},
	-- The bars: each one's width, the gap, their heights.
	level = { width = 5, gap = 3, heights = { 7, 11, 15 } },
	-- The versions of the pictures' animation, for the owner to pick (the
	-- owner, 2026-12-15: "the animations themselves- let me see all you
	-- have generated and pick which is best"): the four it went through on
	-- 2026-12-14 (client DriveDemoPast V1 to V4, each with the numbers it
	-- had) and the one in use (client DriveDemo, `demo` below), last. The
	-- menu's ANIM button steps the LocalPlayer attribute `attribute`
	-- (unset: `pick`). The four older ones do not lean, so with one of
	-- them the slanted layout is drawn straight.
	-- When the pictures move, for the owner to pick (2026-12-15: "make a
	-- variation where the car only moves when u select that tile... make
	-- it asthetic and really nice looking. if you want make a couple
	-- variations of it and put the switch button next to layout switch
	-- button"). `all`: every picture drives, as it has. `picked`: only
	-- the one looked at drives, the others stand as they were left.
	-- `eased`: the same, but a picture pulls away over `ease` seconds
	-- when it is looked at and rolls to a stand when it is left, and the
	-- standing ones are drawn deeper into the dusk (`still`, against the
	-- layout's own `back`). The MOTION button beside LAYOUT steps the
	-- LocalPlayer attribute `attribute` (unset: `pick`).
	motions = {
		attribute = "DriveMotion",
		word = "MOTION",
		-- The owner, 2026-12-15: "polish motion 3/3 it looks good". `eased`
		-- is the pick and the MOTION button off; `all` and `picked` stay
		-- in the code. Polished: it pulls away over `ease` and takes
		-- `stand` to roll to a stand (0.7 both ways before: it stopped as
		-- briskly as it left), and its smoke clears as it slows (`clear`:
		-- the smoke left is the pace to this power), so a standing
		-- picture is the car and its marks on a clean road, not smoke
		-- hung still in the air.
		choosing = false,
		pick = 3,
		names = { "all", "picked", "eased" },
		ease = 0.7,
		stand = 1.1,
		clear = 1.5,
		still = Color3.fromRGB(112, 104, 132),
	},
	-- The mark on the drive the car has, for the owner to pick (2026-12-15:
	-- "the tick mark for currently selected make it different, the icon",
	-- then "make a couple variants for the tick and have a color option
	-- for white/green"; a first round with the DRIVE icon and a radio dot
	-- among them was not it: "like actuall tick icons... also make other
	-- green variations"). So every one is a tick, drawn (two round-ended
	-- strokes, `thick` of the mark's size; the font's ✓ until then):
	-- `disc` on a filled disc, `ring` in a ring, `bare` alone, `square`
	-- on a filled round-cornered square (`round` of its size), `box` in
	-- an outlined one. In white or one of four greens (`color.values`:
	-- the UI's owned green first). The TICK and colour buttons stand in
	-- the title's row (LocalPlayer attributes `attribute`,
	-- `color.attribute`). `size`: the tick's share of the mark; `line`: an
	-- outline's thickness.
	ticks = {
		attribute = "DriveTick",
		word = "TICK",
		-- The owner, 2026-12-15: "tick 1 green". The disc in the UI's owned
		-- green is the mark; the two buttons are off, the other shapes
		-- and greens stay here.
		choosing = false,
		pick = 1,
		names = { "disc", "ring", "bare", "square", "box" },
		size = { disc = 0.62, ring = 0.56, bare = 0.95, square = 0.62, box = 0.56 },
		thick = 0.2,
		round = 0.28,
		line = 2,
		color = {
			attribute = "DriveTickColor",
			pick = 2,
			names = { "white", "green", "emerald", "lime", "mint" },
			values = {
				Color3.fromRGB(255, 244, 232),
				Color3.fromRGB(76, 208, 139),
				Color3.fromRGB(34, 178, 102),
				Color3.fromRGB(150, 226, 84),
				Color3.fromRGB(140, 236, 196),
			},
		},
	},
	anims = {
		attribute = "DriveAnim",
		word = "ANIM",
		-- False since the owner, 2026-12-15: "narrow down to anim 6". The
		-- ANIM button is off and the attribute is not read; the five
		-- older ones stay in DriveDemoPast, parked.
		choosing = false,
		pick = 6,
		-- 6 (2026-12-15, after the owner looked at the five: "how it
		-- looked in 3 or 4 was good without the camera jerk either...
		-- work on imrpoving allthe animations - not the movement but
		-- the animation as a whole"): 4's movement on a still camera,
		-- drawn better and lighter (`demo` below). `leans`: the first
		-- version that can lean.
		leans = 5,
		names = { "first", "detailed", "endless", "calm and wild", "camera", "steady" },
	},
	-- The dropdown (concept N), reference pixels: `under` the DRIVE
	-- button's foot; rows `row` high (a finger's 44 with the gap between
	-- them), `gap` apart, `pad` in from the panel's edge; the names
	-- `name` high; `edge`: kept this far inside the screen's sides.
	-- `chip`: the LAYOUT chip under it while the owner chooses.
	drop = { width = 176, row = 40, gap = 4, pad = 6, under = 8, name = 17, edge = 8, chip = Vector2.new(112, 30) },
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
	-- A page: how far the road behind is blurred and dimmed (Settings
	-- leaves its own clear to show the sky; the store's is 14 and 0.45),
	-- the panel's gap from BACK's edge and from the screen's top and foot,
	-- its padding, and the room for the picked drive's line under the
	-- pictures.
	page = {
		-- `titleMargin`: the title's least distance from the screen's left.
		titleMargin = 14,
		-- The ✕: how far under the page's top, and its size on a phone,
		-- so that it stands where Settings' does and as large (Settings'
		-- measured at 647, 14 and 34 px on the emulated phone; this one
		-- beside the pictures' top was 19 px lower, at the page's top 9
		-- higher, and 37 px at the kit's own 42).
		close = { drop = 10, height = 39 },
		-- The title row's buttons (LAYOUT, MOTION) are this share of a
		-- corner button's width: two of them stand before the cash.
		rowButton = 0.86,
		blur = 14, dim = 0.45, beside = 12, top = 6, foot = 12, pad = 14, gap = 10, info = 64, about = 16, tune = 132, chip = 22, tick = 26, name = 23, arabic = 20, heading = 16,
		-- (`info` 64 with `stripPad` 5: TUNE in the said strip is 50, 44
		-- px on the emulated phone; at 62 and 6 it measured 41.)
		-- `moves`: the dark under a strip's names and under its pills,
		-- the said strip's fill (0 solid) and the room round its TUNE,
		-- and how the strips come up as the page opens (reference pixels,
		-- seconds between one and the next).
		shade = 84, headShade = 44, stripAlpha = 0.45, stripPad = 5, rise = 12, stagger = 0.045,
		-- (The said strip held the drive's bars and tier again, a second
		-- time on one screen, and a wide empty middle: it is the line
		-- alone now. A light bar on its edge under the picked drive was
		-- tried and ran into TUNE, captured.) The tint and outline of a
		-- drive not picked, how far a strip dips under a finger (the UI's
		-- 0.94 is a button's: on a block this size it jumped), and what
		-- the tick and the strip pop from when picked.
		-- `act`: the widths of TUNE and of the page's button at the said
		-- strip's end, and the gap between them. (The owner, 2026-12-14:
		-- "as usable and easy to understand the entire way it works": a
		-- tap used to take the drive at once, the kit car swapped in
		-- under the page for a look at its line, and only BACK left.)
		act = { 100, 118 }, actGap = 6,
		back = Color3.fromRGB(188, 182, 198), rimOff = 0.25, rimOver = 0.3, dip = 0.975, tickFrom = 0.4,
		-- The strip looked at grows to this (the UI's picked card is 1.06:
		-- here that lapped its neighbours across the 10 gap).
		grow = 1.03,
		-- A page's panel opens from this size, and where one picture
		-- gives way to another (`tabs`, `slider`) they pass this far.
		openFrom = 0.97, swap = 36,
	},
	-- `tabs` (concept K): a tab's height and the gap between two, its
	-- name's and its Arabic's size; the picture's car this many times its
	-- usual size and the road's middle this far down it (the line and the
	-- buttons stand on the foot's dark, `shade` tall).
	-- (At 0.42 the road's far edge line ran through the foot's words and
	-- the sand under it read as a footer strip; at 0.62 the sand filled
	-- the picture's top third: both captured. In the middle, the foot's
	-- dark deep enough that the edge line under the words is gone.)
	-- `size`: the panel, at most (the owner, 2026-12-14, of the three
	-- concept layouts filling the page: "make the animaitons smaller and
	-- overall make the whole menu smaller. this should be a simple kind
	-- of menu where a user can easily switch modes seemlessly"; it was
	-- the whole page, about 619 by 410 on their phone). `about`: its
	-- line's size (the page's 16 ran to three rows here).
	tabs = { size = Vector2.new(520, 256), tall = 50, gap = 6, name = 18, arabic = 15, about = 14, zoom = 1.1, mid = 0.5, shade = 104 },
	-- `thirds` (concept J): how far the pictures lean (degrees: the UI's
	-- slanted block leans 13, which left a column's words 116 wide) and
	-- the gap between two; a name's and its Arabic's size, the line's;
	-- the words' room from a column's sides and foot, the dark under
	-- them; the tint of the two not looked at; TUNE's width at the tuned
	-- column's head and the outline's weight.
	thirds = {
		-- (`size` as `tabs` has it; the name was 25 on the whole page.)
		size = Vector2.new(560, 280),
		-- `down`: how far under Settings' body's top the pictures start
		-- (the owner, 2026-12-15, after they were moved up to it: "move
		-- the pannels a tint tiny bit lower").
		down = 6,
		lean = 8, gap = 8, name = 21, arabic = 17, about = 13, pad = 12, foot = 12, shade = 190,
		-- The car keeps this far up a column (at the usual 0.6 the words
		-- of the one looked at, stepped up, came to its tail: captured).
		along = 0.66,
		back = Color3.fromRGB(166, 160, 180), tune = 96, line = 2,
	},
	-- `slider` (concept F): the room under the picture for the slider,
	-- the track's thickness, the knob's width and how far the end stops
	-- stand in from the track's ends; the name's and its Arabic's size on
	-- the picture, the width its line wraps in; the picture's car and the
	-- road's middle as `tabs` has them.
	-- (`size` as `tabs` has it: the name was 38 and its Arabic 26 on the
	-- whole page.)
	slider = { size = Vector2.new(520, 284), zone = 116, track = 10, knob = 34, inset = 44, name = 28, arabic = 20, about = 14, aboutWide = 240, stop = 15, zoom = 1.1, mid = 0.5, held = 1.12,
		-- The car keeps this far along the picture (its name is on the
		-- right: at the middle the car drove under the words).
		along = 0.36,
	},
	-- The tag on the drive you tune, and `split`'s two headings.
	tunable = "TUNABLE",
	ready = "READY TO DRIVE",
	own = "YOUR OWN TUNE",
	stage = { side = 196, name = 21, arabic = 19 },
	-- `split`: the left panel's share of the page, a row's picture.
	split = { left = 0.6, picture = 150, about = 14, name = 20, arabic = 17 },
	-- A drive's picture (client DriveDemo). Lengths are shares of the
	-- strip's length or breadth, or reference pixels times the car's
	-- scale (the strip's breadth over `car.per`, between `least` and
	-- `most`). Drawn, not measured off the game: they say the move, they
	-- do not replay a recording.
	demo = {
		-- The owner, 2026-12-14, of the first detailed pictures (the car
		-- drove up the strip once, stood, its marks faded, and it began
		-- again; only the picked one moved): "needs to be way way
		-- better... the animations and everything". So the view follows
		-- the car and the road runs under it, a move without an end, and
		-- all three play at once.
		-- How fast the road runs under the car (pixels a second, times
		-- the car's scale), where along the picture the car keeps
		-- (`up`: from its foot, the names stand on the foot's dark), how
		-- many seconds of marks are already on the road when it is first
		-- seen, and the longest step one frame may take.
		speed = 50,
		anchor = { up = 0.6, across = 0.5 },
		-- The owner, 2026-12-14, with the three concepts they took: "also
		-- make the animation way way better". The road was clamped under
		-- the car, which stood on one spot of the picture and turned;
		-- now the view is a camera's: it goes across the road after the
		-- car `lag` seconds late and `follow` of the way, and the car
		-- runs `ride` of its length ahead of its place while its tyres
		-- hold, back at it once it slides `rideAt` radians.
		-- (follow 0.32, lag 0.16, ride 0.42 until the owner, 2026-12-15,
		-- of the versions before it: "how it looked in 3 or 4 was good
		-- without the camera jerk either". The camera stands still on
		-- the road again; DriveDemoPast/V5 keeps the moving one.)
		cam = { follow = 0, lag = 0, ride = 0, rideAt = 0.3 },
		-- Scrub and stones in the sand going by (the sand stood still
		-- beside a running road): `count` a side every `lap` of road,
		-- `clear` of the asphalt, `small` to `large`, one in `stones` a
		-- pale stone.
		scrub = { lap = 230, count = 4, clear = 3, small = 1.4, large = 3.4, stones = 0.3, color = Color3.fromRGB(70, 56, 70), stone = Color3.fromRGB(196, 168, 150), alpha = 0.45 },
		warm = 4,
		longest = 0.1,
		-- The ground (the owner, 2026-12-14, picking this layout: "polish
		-- it more and make it 100x more deatailed cleaner and better"): a
		-- desert highway at dusk. Sand at both sides (nearer the low sun,
		-- then away from it), the asphalt between out to `tar` of the
		-- breadth each way, darker at its edges and where wheels have worn
		-- it (two ruts `rut` either side of each lane's middle, `lane`; at
		-- 0.86 see-through they striped the road, captured),
		-- a yellow line at its left edge and a white at its right, white
		-- dashes down its middle, and the sun's light from the left
		-- (`sunReach` of the way across; at 0.7 and 0.8 see-through, on
		-- sand of 178, 126, 92, it was an orange stripe down the
		-- picture's side).
		road = {
			-- The owner, 2026-12-15, of the six versions: "general ambience
			-- and lighting wise anim 2 is the best.... try to combine
			-- that". So the second version's ground and light again: its
			-- warm sand, asphalt, lines and the sun reaching 0.7 of the
			-- way across (the toning down noted above was mine, not
			-- asked for). Before: sand 150, 112, 98 and 110, 90, 102, tar
			-- 0.42 of 84, 76, 98 and 66, 58, 80, lane 0.2, wornAlpha 0.95,
			-- edge 0.385 at 0.25, dash 13 gap 17 at 0.3, line 1.2, sunAlpha
			-- 0.86, sunReach 0.45.
			sand = Color3.fromRGB(178, 126, 92), sandFar = Color3.fromRGB(142, 104, 92),
			tar = 0.44, tarMid = Color3.fromRGB(80, 71, 94), tarEdge = Color3.fromRGB(62, 54, 75),
			lane = 0.21, rut = 0.07, rutWide = 0.05, worn = Color3.fromRGB(30, 23, 40), wornAlpha = 0.94,
			paint = Color3.fromRGB(255, 244, 232), yellow = Color3.fromRGB(232, 184, 109),
			edge = 0.4, edgeAlpha = 0.3, dash = 12, gap = 16, dashAlpha = 0.35, line = 1.3,
			-- Road studs on both edge lines, one a dash's stride, going by
			-- with the road: the edges stood still while the middle ran.
			stud = 2.2, studAlpha = 0.35,
			sun = Color3.fromRGB(255, 122, 61), sunAlpha = 0.8, sunReach = 0.7,
		},
		-- A tyre's mark: none where the car slides less than `from`
		-- (radians between its nose and its way), `least` of its width
		-- there, all of it from `full`. (See-through as one sheet, 0
		-- solid: at 2.6 wide and 0.22 they outweighed the car.) A stroke
		-- every `step` pixels of the tyre's way, lapping the next by `lap`
		-- of its width; `keep` picture-lengths of them are kept for each
		-- tyre; a front tyre's is `front` as wide; nothing is drawn
		-- across more than `jump` steps at once.
		-- (2026-12-15, "make sure they arent to heavy": 1.6
		-- picture-lengths of strokes kept, 2.3 before, the marks reaching
		-- as far as the picture shows. A stroke every 3.2 px was tried
		-- with it and put back to 2.6 when the owner picked the third
		-- version for smoothness: its marks' curves are 2.6's.)
		mark = { color = Color3.fromRGB(16, 11, 22), alpha = 0.32, wide = 2.3, front = 0.6, from = 0.1, full = 0.6, least = 0.5, step = 2.6, lap = 0.8, keep = 1.6, jump = 6 },
		-- The smoke off the back tyres while it slides more than `from`:
		-- a disc every `every` seconds, left on the road, swelling from
		-- `small` to `large` over `life` (fast at first: `swell` under 1)
		-- and clearing.
		-- (Sixteen discs a second apart stood where they were left and
		-- read as a row of bubbles; two plain discs one in the other, to
		-- thicken a puff's middle, read as rings: captured.) Now each is
		-- the UI's soft spot (Make.art.spot: no edge), thrown back along
		-- the car at `throw` and up to `spread` aside, slowing to a stop;
		-- sizes run from `even` to twice less that of the usual; it is
		-- thickest (`alpha` see-through) from a slide of `full` radians,
		-- `least` of that at `from`; it clears slowly at first (`fade`
		-- over 1).
		smoke = {
			-- (2026-12-15, "improving... the animation as a whole" and
			-- "make sure they arent to heavy": fewer, larger and longer
			-- puffs, so the smoke hangs behind the car as one soft cloud
			-- at two thirds of the discs: every 0.035 s, 36 of them,
			-- large 48, life 1.15 and alpha 0.52 before. `warm` to
			-- `color`: a puff is the sun's colour as it leaves the tyre
			-- and pales as it clears.)
			color = Color3.fromRGB(255, 244, 232), warm = Color3.fromRGB(255, 206, 170), alpha = 0.46, small = 11, large = 58, life = 1.3, swell = 0.5, every = 0.055, count = 24, from = 0.22,
			throw = 30, spread = 12, even = 0.7, full = 0.75, least = 0.45, fade = 1.5,
		},
		car = {
			-- (`per` 110 made a car a quarter of the road's width long: a
			-- real one is over half.)
			per = 92, least = 0.9, most = 2,
			long = 27, wide = 12.5, round = 3.2,
			-- The axles and the tyres' track, as shares of its length and
			-- width from its middle.
			axle = 0.3, track = 0.42,
			-- Paint, darker down its sides; the glass, the roof over it
			-- (so a windscreen, a rear window and two side windows show).
			body = Color3.fromRGB(255, 246, 236), bodyEdge = Color3.fromRGB(214, 200, 190),
			glass = Color3.fromRGB(34, 26, 46), cabin = { 0.25, 0.73 }, inset = 0.11,
			roofColor = Color3.fromRGB(244, 233, 222), roof = { 0.37, 0.6 }, roofIn = 0.2,
			-- Tyres (their length and width as shares of the car's, their
			-- middle this far in from its side) and how far the front pair
			-- steers into a slide, degrees.
			rubber = Color3.fromRGB(20, 14, 26), tyre = { 0.2, 0.17 }, tyreOut = 0.03, lock = 38,
			-- Lamps (length, width, how far in from the side), their light
			-- on the road ahead (a share of the car's length), mirrors.
			tail = Color3.fromRGB(255, 61, 84), head = Color3.fromRGB(255, 214, 150), lamp = { 0.07, 0.2 }, lampIn = 0.07,
			beam = 0.55, beamAlpha = 0.8,
			mirror = { 0.06, 0.09 }, mirrorAt = 0.62,
			shadow = Color3.fromRGB(13, 9, 18), shadowAlpha = 0.6, drop = 2,
			-- 2026-12-15, the picture drawn better: a soft dark under
			-- the car (`under` see-through at its middle, `underGrow`
			-- times the car's size) so it sits on the road, and the low
			-- sun on its paint from the screen's left whichever way it
			-- is turned (`lit` see-through at the lit edge, gone by
			-- `litReach` of the way across; `shade` the same on the far
			-- side, dark).
			under = 0.45, underGrow = { 1.5, 2.1 },
			lit = 0.35, litColor = Color3.fromRGB(255, 190, 130), litReach = 0.5, shade = 0.72, shadeColor = Color3.fromRGB(60, 44, 78),
			-- How far its cabin leans the way it slides, a share of its
			-- width at a full sideways slide.
			roll = 0.055,
		},
		-- Each move comes round every `period` seconds; `rest` is where
		-- in it the car is first seen (and stands, where it does not
		-- play).
		-- TANTEEL: side to side, `swing` of the breadth each way; the
		-- nose turned `nose` times as far as the car travels, `lead` of a
		-- period ahead of it.
		-- (At 2.3 s, 0.17 and 1.3 its nose swung 50 degrees: the easy one
		-- looked as wild as the hard one, captured.)
		-- `speed`: how fast its road runs, against the others' (the hard
		-- one is the quick one).
		-- The owner, 2026-12-15, of the six versions: "anim 3 got the best
		-- animations in terms of smoothness - use those for ours". So
		-- the third version's moves: this one period 2.3, swing 0.17,
		-- nose 1.3 (2.9, 0.15 and 1.2 since the fourth, made calmer on
		-- my own reading of a capture), and HAJWALA's below.
		weave = { period = 2.3, swing = 0.17, nose = 1.3, lead = 0.07, rest = 0.1, speed = 1 },
		-- TAKHMEES: down its lane, then once right round a ring `radius`
		-- of the breadth between `from` and `to` of the period, the nose
		-- up to `nose` degrees inside the ring (`sharp` under 1 holds it
		-- there longer); the road slows by `slow` of its speed meanwhile.
		spin = { period = 3.4, from = 0.2, to = 0.84, radius = 0.19, slow = 0.85, nose = 56, sharp = 0.7, rest = 0.5, speed = 1 },
		-- HAJWALA: all but straight (`swing`), the car thrown sideways
		-- one way and then the other (`nose` degrees) and held there
		-- (`hold`: 1 a smooth swing, more a held slide and a quick
		-- change), `phase` radians ahead of where it is on the road.
		-- The owner, 2026-12-15: "for the hajwala one make it less jerkey
		-- it was actually better before when it wasnt so jerky". At
		-- period 2.5, nose 72, hold 2.6 and speed 1.3 its nose snapped
		-- from one side to the other at up to 476 degrees a second (the
		-- first versions, a plain swing, 160 to 180). Now a plain swing
		-- again, slower and a little less far: 178 degrees a second at
		-- most.
		-- (That was not it: "how it looked in 3 or 4 was good without the
		-- camera jerk either". So the fourth version's move again, held
		-- and thrown, at the others' road speed as it was then; the
		-- camera was the jerk, `cam` above. The plain swing was period
		-- 3.1, nose 64, hold 1.1, speed 1.15.)
		-- (Then the third version's, by the owner's pick of it for
		-- smoothness: period 2.8, nose 66, hold 2.4; the fourth's were
		-- 2.5, 72 and 2.6.)
		slide = { period = 2.8, swing = 0.14, nose = 66, hold = 2.4, phase = 0.3, rest = 0.2, speed = 1 },
		-- The moves that mark the road with all four tyres. (Sideways, a
		-- car's two back tyres run in one line: the slide's marks were a
		-- single thin stroke, captured 2026-12-14.)
		fronts = { slide = true } :: { [string]: boolean },
	},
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

-- `upright`: `thirds` with its pictures standing straight.
do
	local straight = table.clone(DriveChoices.thirds)
	straight.lean = 0
	(DriveChoices :: any).upright = straight
end

return DriveChoices
