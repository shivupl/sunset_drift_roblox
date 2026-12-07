--!strict
-- The phone's top row (the owner, 2026-10-11: "format the top button bar
-- with the new setup ... garage, view, style, settings buttons keep 'view'
-- icon as a regular camera"; asked, they kept RESET and let EXIT and UI go):
-- one row right of Roblox's own buttons. Phones first (the owner: "still
-- only working on mobile"; a desktop kept a CARS button and the keys);
-- since desktop-ui (2026-10-14: "the buttons and everything needs to be
-- redone and spaced for pc") a desktop has the same row, sized by its
-- desktop's tabs 44 tall (DESK_TAB_H), each tab that has a
-- key wearing it as a keycap (KeyGuide.cap: GARAGE M, EXIT F, CAMERA V,
-- STYLE U), CAMERA and STYLE on the row while driving, and the CARS
-- button gone.
--
-- The row is the kit's slanted tabs as glass (the owner, 2026-10-13, of
-- the TABS row on their phone: "i am a big fan of this one but i think it
-- needs some work"; the canvas's row L): STORE (the store's pages, TODAY
-- first; it was the plates page until the store, 2026-11-11), GARAGE (the
-- car menu, ringed green) and SETTINGS, then
-- CAMERA and STYLE while you drive (RESET left the row: "store, garage,
-- settings then camera, style buttons"). Sized to Roblox's pill: the tab
-- 44 tall, the icon 18, the word 11 ("make sure the text and icon sizes
-- are also proportionate"). The places carry their words, the tools their
-- icons alone (the canvas's L1; of the four takes tried, the owner,
-- 2026-10-13: "just implement this version but fix the spacing").
--
-- SETTINGS is the gear alone (the owner, 2026-10-13, of four takes, full
-- or compact and the word or the gear: "go with this one"), and CAMERA and
-- STYLE are off the row for now ("forget the style and camera buttons for
-- now"; TOOLS, the code kept). The icons were then made bigger and the
-- pair leaned left to read centred ("make sure the icons are big enough
-- and the text is centered well ... a little less room on the right").
--
-- The row stays up while the menu is open, which hangs under it, and the
-- button of the page showing is lit; tapping it again closes the menu
-- ("when clicking settings or garage the options should stay there and
-- the tabs/menu should just show below"). The row draws over the menu's
-- dim, so the lit button stays crisp, and shades its other buttons itself
-- while the menu is open ("it should darken the other buttons on top"),
-- all of them while a confirm sheet is up. With CLEAR UI on (ClearUi) the
-- row goes and one small round gear stands in its place, on a phone or a
-- desktop, the way to SETTINGS and the switch that brings everything back.
--
-- The row fits the room it has, between Roblox's buttons and the cash
-- (the owner's phone, 2026-10-13: the row ran into the coin; "make sure
-- you are making all these changes so that they adjust dynamically"): it
-- measures what it would need, and if that is more than the room, scales
-- down to fit, never past 0.7, keeping every word. Nothing is sized to a
-- particular screen: the row takes its height from Roblox's top bar
-- inset and its room from where the cash is drawn (any "Cash" frame on
-- screen, the HUD's or a menu's, and its hanging "Coin").
--
-- The icons are art/topbar (one sheet, 128 px cells).
--
-- Since the overhaul (the owner, 2026-11-12, of the HUD concepts: "top menu
-- like this", a crop of STORE, GARAGE, a gear and EXIT as flat dark slanted
-- blocks, "with a camera icon also for views") the row is the overhaul's
-- own blocks, not glass: each tab the slanted block every screen's title
-- and cash wear (Theme.color.block inside a hairline), STORE, GARAGE and
-- EXIT their words alone in the display face, SETTINGS the gear, the views
-- a camera (back on a phone's row, while driving), DRIFT its circling arrow.
-- The tab of the page showing is the light block with dark words (UI_SYSTEM.md
-- "selection is inversion"); GARAGE's green went. STYLE cycles the older
-- HUD versions' finishes, so it is up only with one of those on a desktop.
-- While SUNSET's HUD is up the row also keeps room before the cash for the
-- drift score's block (setReserve; SunsetHud places it by rowEnd).
--
-- Since 2026-11-22 the row has three looks the owner picked together from
-- the topbar4 concepts ("implement these 3 in game 1:1"; of the row above:
-- "the other and main need a lot of work", "the buttons should be
-- sepperate"), and that row kept as a fourth (LOOKS, the LocalPlayer
-- attribute TopRow, walked by the ROW chip under Roblox's buttons while
-- driving). What the three share, taken from other games' rows: the two
-- places carry an icon, the tools are smaller, and the buttons stand in
-- groups (places, tools, EXIT) with a gap between.
--
-- The same day the two places left the row on a phone. The owner, of a left
-- column in those concepts: "something like this would also be great", then
-- of its rounds: "be mindful of size", "make more of this square tiles
-- variations", "do more in the gradiant type style", and of three of those
-- (gradtiles D, E and A): "implement this 1:1". So three more looks, the
-- first of them the default: STORE and GARAGE are two small square tiles
-- stacked at the screen's near edge under Roblox's round button (TILES), and
-- the row keeps the tools and EXIT as discs. The tiles show with nothing
-- over the game (a menu page or a sheet takes them down: they stand on the
-- screen, not in the top bar). A desktop has no column: there a tile look is
-- the "finished" row, keycaps and all.
--
-- Then, with those in the game: "cool make some more variations in game for
-- the side tiles one, clean an non distracting, sepperating store from my
-- cars/garage maybe". Four quieter looks follow the three, with no paint:
-- the tiles as the dark glass the cash and the score are, the same with a
-- line of each place's colour, the two as bare discs the kind of Roblox's own
-- button, and one that parts them: GARAGE alone under Roblox's button, STORE
-- as a dark leaning chip beside the cash it spends (`wallet`).
--
-- 2026-11-23, the owner, of the ROW chip's eleven: "narrow main menu hud down
-- to layout 1, and 1+ 9(only for the in store buttons)". So the chip walks
-- two (WALK): look 1, the dark-foot tiles, and the same with the store's tabs
-- as look 9 ("colours") has them, apart and painted. Then: "sorry put the
-- other left column layouts also", so the six other tile looks follow those
-- two on the chip. The four row looks stay in LOOKS, reached by the TopRow
-- attribute alone.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local Hover = require(script.Parent:WaitForChild("Hover"))
local ClearUi = require(script.Parent:WaitForChild("ClearUi"))
local KeyGuide = require(script.Parent:WaitForChild("HudLab"):WaitForChild("KeyGuide"))
local Versions = require(script.Parent:WaitForChild("HudLab"):WaitForChild("Versions"))

local TopBar = {}

export type Actions = {
	store: () -> (),
	garage: () -> (),
	-- The wrench: to the garage with the car being driven.
	customize: () -> (),
	exit: () -> (),
	view: () -> (),
	style: () -> (),
	settings: () -> (),
	-- The phone's drift mode switch (ArcadeFeels.phoneButton); nil: no tab.
	drift: (() -> ())?,
}

-- art/topbar/out/topbar_icons.png: GARAGE, RESET, VIEW, STYLE, SETTINGS, EXIT.
local ICONS = "rbxassetid://112507017361383"
-- The garage's sheet (Parts.ICONS): STORE is its plates cell, 3.
local GARAGE_ICONS = "rbxassetid://71924428072059"
-- tools/concepts/row_icons.swift (assets/generated/ui/toprow/final): a
-- shopping bag, a car side on, a cross; filled, as the picked concepts'.
-- Then the tiles' bag (two dots, a heavier handle) and car (ring wheels),
-- cells 3 and 4: only EXIT's cross is drawn since 2026-12-07. (The three-cell sheet was 100841325250393.)
local ROW_ICONS = "rbxassetid://136971088146220"
-- STORE's and GARAGE's icons (the owner, 2026-12-06: "dont make the icons -
-- find already existing ones out there"; their picks of 2026-12-07, "store -
-- s21 , garage - g5"): Ionicons' `storefront` and Phosphor's filled `car`,
-- both MIT, white, a 256 px cell each
-- (assets/generated/ui/toprow/final/place_icons.png, its SVGs in src/).
-- `size`: the cell as a share of a tile's side (the drawings fill 0.89 of
-- its width; the shop is taller than the car, so it stands a little smaller).
local PLACE_ICONS = "rbxassetid://131602547593398"
local PLACE_CELL = 256
local PLACES: { [string]: { cell: number, size: number } } = {
	store = { cell = 0, size = 0.6 },
	garage = { cell = 1, size = 0.61 },
	-- The wrench (the owner, 2026-12-07: "add a button with this icon also ...
	-- that takes you straight to customize garage with the current car you're
	-- driving"): Font Awesome Free's, CC BY 4.0, which asks for a credit.
	customize = { cell = 2, size = 0.56 },
}
local ICON_CELL = 128

-- `page`: the menu's group of pages this button opens (Menu.group; lit
-- while one of them shows); `driving`: only while driving; `words`: the tab
-- is its word (a place, EXIT), else its icon alone; `key`: the keyboard
-- key, worn as a keycap on a desktop's tab; `phone`: on a phone's row only.
-- `group`: what the button is for (a place to go, a tool, the way out of
-- the car): the looks since 2026-11-22 stand each group apart; `mark`: its
-- cell in ROW_ICONS, the icon a place wears beside its word in those looks
-- (EXIT's is the cross it becomes as a disc).
type Group = "place" | "tool" | "exit"
type Spec = { id: string, label: string, icon: number, sheet: string, page: string?, driving: boolean, words: boolean, key: string?, phone: boolean?, group: Group, mark: number? }
local SPECS: { Spec } = {
	{ id = "store", label = "STORE", icon = 3, sheet = GARAGE_ICONS, page = "store", driving = false, words = true, group = "place" },
	{ id = "garage", label = "GARAGE", icon = 0, sheet = ICONS, page = "cars", driving = false, words = true, key = "M", group = "place" },
	-- The wrench, under GARAGE (after it on the row, no word), while driving.
	{ id = "customize", label = "CUSTOMIZE", icon = 2, sheet = PLACE_ICONS, driving = true, words = false, group = "place" },
	{ id = "settings", label = "SETTINGS", icon = 4, sheet = ICONS, page = "settings", driving = false, words = false, group = "tool" },
	-- The driving view (the owner, 2026-11-12: "with a camera icon also for
	-- views"; it was off the phone's row since 2026-10-13).
	{ id = "view", label = "CAMERA", icon = 2, sheet = ICONS, driving = true, words = false, key = "V", group = "tool" },
	-- Out of the car (the owner, 2026-10-14: "on mobile - need an exit car
	-- button"; a desktop has F).
	{ id = "exit", label = "EXIT", icon = 5, sheet = ICONS, driving = true, words = true, key = "F", group = "exit", mark = 2 },
	-- The drift mode switch (the owner, 2026-11-07: "make a switch drift
	-- mode button for mobile first"): the arcade feels in turn, the new one
	-- named on screen. RESET's circling arrow, alone since the overhaul (the
	-- row has the drift score to leave room for). A phone's only for now
	-- (Studio's keyboard has I).
	{ id = "drift", label = "DRIFT", icon = 1, sheet = ICONS, driving = true, words = false, phone = true, group = "tool" },
	-- The older HUD versions' finishes (up()).
	{ id = "style", label = "STYLE", icon = 3, sheet = ICONS, driving = true, words = false, key = "U", group = "tool" },
}
local SETTINGS_SPEC = SPECS[4]

-- The row's looks. `icons`: a place wears its icon before its word.
-- `wash`: the places whose block is painted with their two colours and not
-- dark. `foot`: a line of the place's colour along its block's foot.
-- `discs`: the tools and EXIT are round, as Roblox's own button beside
-- them, EXIT a cross and no word. `second`: GARAGE's size as a share of
-- STORE's. `grouped`: places, tools, EXIT, a gap between (else the row in
-- SPECS' order, edge to edge). `score`: how SUNSET's drift score is drawn
-- with it (SunsetHud): "block" its dark block with the multiplier on a
-- light chip, "plain" the block with the multiplier bare beside the
-- points, "bare" no block at all, the points large on the scene. `tabs`:
-- the store's tabs (UI/Screens/Store): "feet" joined as they were with a
-- line of sunset under each, "apart" separate blocks painted in turn,
-- "joined" as they were.
--   finished  concept topbar4 H: the dark blocks every title and the cash
--             are, finished. The default: the nearest to the block and the
--             cash the owner called "perfectly fine".
--   colours   concept topbar4 C: STORE orange, GARAGE rose to violet.
--   sizes     concept topbar4 G: sized by what matters, STORE biggest and
--             orange, the tools and EXIT small discs.
--   plain     the row as it was until 2026-11-22.
-- `tiles`: on a phone the two places stand as square tiles in a column
-- under Roblox's round button, drawn this way (TILES), and the row is the
-- tools and EXIT:
--   tile_foot   concept gradtiles D: the paint holds the icon, the word on
--               a dark foot. The default: the first of the owner's three.
--   tile_foot_apart  tile_foot with the store's tabs as "colours" has them
--               (the owner, 2026-11-23: "1+ 9(only for the in store
--               buttons)"); nothing else of "colours".
--   tile_ring   concept gradtiles E: dark, the paint as the tile's edge.
--   tile_clean  concept gradtiles A: painted top to foot, a thin gold edge.
--   tile_glass  no paint: the dark glass block the cash and the score are.
--   tile_line   that glass with a line of the place's colour along its foot
--               (the "finished" row's blocks, as tiles).
--   tile_discs  no words: two discs the kind of Roblox's own button.
--   tile_split  `wallet`: GARAGE alone in the column as glass, STORE a dark
--               leaning chip in the top bar beside the cash.
-- Then (the owner, 2026-12-06: "make more variations" of the left side),
-- five more, each from something the game already draws:
--   tile_cream  the picked tab's inversion: cream, the icon and word dark.
--   tile_gold   the glass with a sand-gold edge and a gold icon (the picked
--               thing's colour), the word cream.
--   tile_accent STORE in the one primary action's orange, GARAGE glass: the
--               store first.
--   tile_wide   the glass as two wide short blocks, the icon before the word
--               (the row's own blocks, stood in the column).
--   tile_widepaint  those wide blocks in tile_foot's paint.
-- Then the owner's picks of 2026-12-07, built to the page's mockups (with
-- tile_discs, its B11):
--   tile_painted  B25: small round-cornered squares in the sunset paint, no
--               edge, the icon white. The default.
--   tile_dark   B26: the same squares in the dark glass, the icon cream.
export type TileKind = "foot" | "ring" | "clean" | "glass" | "line" | "disc" | "cream" | "gold" | "accent" | "wide" | "widepaint" | "painted" | "dark"
export type Look = {
	id: string,
	icons: boolean,
	wash: { [string]: boolean },
	foot: boolean,
	discs: boolean,
	second: number,
	grouped: boolean,
	score: "block" | "plain" | "bare",
	tabs: "feet" | "apart" | "joined",
	tiles: TileKind?,
	wallet: boolean?,
}
local LOOK_ATTRIBUTE = "TopRow"
local WORDS_ATTRIBUTE = "TileWords"
-- The looks the ROW chip walks, in turn: the owner's three of 2026-12-07
-- ("ok implement these ones in game": B25, B26 and B11 of the picks page).
-- The first is what an unset TopRow draws. The rest are reached by TopRow.
local WALK: { string } = {
	"tile_painted",
	"tile_dark",
	"tile_discs",
}
-- What a tile look draws on a desktop (no column there).
local DESK_LOOK = "finished"
local LOOKS: { Look } = {
	{ id = "tile_painted", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "painted" },
	{ id = "tile_dark", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dark" },
	{ id = "tile_foot", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "foot" },
	{ id = "tile_foot_apart", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "apart", tiles = "foot" },
	{ id = "tile_ring", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "ring" },
	{ id = "tile_clean", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "clean" },
	{ id = "tile_glass", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "glass" },
	{ id = "tile_line", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "line" },
	{ id = "tile_discs", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "disc" },
	{ id = "tile_split", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "glass", wallet = true },
	{ id = "tile_cream", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "cream" },
	{ id = "tile_gold", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "gold" },
	{ id = "tile_accent", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "accent" },
	{ id = "tile_wide", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "wide" },
	{ id = "tile_widepaint", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "widepaint" },
	{ id = "finished", icons = true, wash = {}, foot = true, discs = false, second = 1, grouped = true, score = "block", tabs = "feet" },
	{ id = "colours", icons = true, wash = { store = true, garage = true }, foot = false, discs = false, second = 1, grouped = true, score = "plain", tabs = "apart" },
	{ id = "sizes", icons = true, wash = { store = true }, foot = false, discs = true, second = 0.88, grouped = true, score = "bare", tabs = "joined" },
	{ id = "plain", icons = false, wash = {}, foot = false, discs = false, second = 1, grouped = false, score = "block", tabs = "joined" },
}
-- A place's two colours, near end to far (measured off concept C's blocks),
-- and the one its foot's line and its icon's outline take (concept H's).
local WASH: { [string]: { Color3 } } = {
	store = { Color3.fromRGB(238, 138, 82), Color3.fromRGB(204, 96, 98) },
	garage = { Color3.fromRGB(196, 92, 112), Color3.fromRGB(110, 72, 150) },
}
local FOOT: { [string]: Color3 } = {
	customize = Color3.fromRGB(72, 132, 230),
	store = Theme.color.accent,
	garage = Color3.fromRGB(140, 100, 230),
}
-- The store's tabs in turn, as one sunset across them: a line's colour
-- ("feet") or a block's two ("apart"; the picked tab is the light block).
local TAB_FEET: { Color3 } = { Theme.color.accent, Color3.fromRGB(214, 98, 110), Color3.fromRGB(140, 100, 230) }
local TAB_WASH: { { Color3 } } = { WASH.store, { Color3.fromRGB(214, 104, 108), Color3.fromRGB(176, 82, 116) }, { Color3.fromRGB(132, 78, 150), Color3.fromRGB(92, 62, 142) } }

-- A desktop's tabs: 44 tall, content and all (the canvas "Hajwala desktop
-- HUD"; a phone's follow Roblox's pill), the keycap half that (22).
local DESK_TAB_H = 44
local KEY_SHARE = 0.5

-- The row sits level with Roblox's own pill (the owner, 2026-10-13: "line
-- the buttons up well with this horizontally"): the pill is not centred
-- in the top bar inset but 12 px down it and 44 tall where the inset is
-- 58 (measured in Studio and on the owner's phone), so the row takes the
-- same fractions of the inset's height, within these bounds.
local PILL_TOP = 12 / 58
local PILL_H = 44 / 58
local MIN_H, MAX_H = 36, 48
-- The tab's own height as a share of the pill's: the icon, the word and
-- the padding keep the pill's measure (`ch`), the tab is this much
-- shorter round them (the owner, 2026-10-14: "buttons should be slightly
-- vertically narrower (text and icon remain the same)"): 40 on 44.
local TAB_SHARE = 40 / 44
-- Between tabs (the concept's are a sliver apart).
local GAP = 4
-- How far a press sinks.
local PRESS = 0.92
-- The icon and the word, as shares of the tab's height. The word is the
-- concept's: capitals a little under half the block's height, which in the
-- display face is a size of 0.4 (it was 0.27 beside an icon).
local ICON_SHARE = 0.5
local WORD_SHARE = 0.4
-- The padding is what the slant needs and little more (0.34 and 0.27 ran
-- the row 20 px past its room on the owner's phone, where Roblox's buttons
-- end at 216 and the cash starts at 575).
local PAD_SHARE = 0.3
local TOOL_PAD_SHARE = 0.22
-- Between a word or an icon and its keycap (a desktop).
local WORD_GAP_SHARE = 0.18
-- SETTINGS as the gear alone (the mock: a 20 px gear, 13 of padding; the
-- gear bigger with the icons).
local GEAR_ICON_SHARE = 0.55
local GEAR_PAD_SHARE = 0.22
-- The sheet's drawings sit inside a margin of their cell; the icon shows
-- the cell cropped to the drawing, so an 18 px icon draws 18 px.
local ICON_CROP = 22
-- The grouped looks (shares of the pill's height, 44 on a phone). A place's
-- icon and the gap before its word; its padding and a tool's, both less
-- than the plain row's so six buttons, two icons and two group gaps still
-- fit between Roblox's buttons and the cash (216 to 575 on the owner's
-- phone); the gap between groups; a disc's width as a share of the tab's
-- height; the foot line's thickness, px.
local GROUPED = { placeIcon = 0.48, placeGap = 0.1, placePad = 0.24, toolPad = 0.13, groupGap = 0.2, disc = 0.9, foot = 2 }
-- Roblox's own round button, which a disc stands beside (read off the
-- owner's phone: near black, all but solid).
local DISC_COLOR, DISC_ALPHA = Color3.fromRGB(18, 18, 21), 0.08
-- A washed block's outline: sand gold, most of the way see-through.
local WASH_RIM = 0.45
-- The ROW chip (the car menu's LAYOUT chip's measures, 64 x 40 with 10 and
-- 16 px words at a 44 px pill): its size and its two lines' as shares of the
-- pill's height, how far in from the screen's near edge it stands (Roblox's
-- own round button's) and how far under the top bar, px.
local CHIP = { w = 1.45, h = 0.9, label = 0.23, word = 0.36, x = 12, drop = 6 }

-- The left column's tiles, in pixels at a 44 px pill (`pill`; they scale
-- with it), measured off the three concepts, which were drawn onto a
-- capture of the game with each tile given a 52 px box
-- (tools/concepts/make_gradtiles_jobs.py). `side`: a tile; `gap`: between
-- the two; `chipGap`: from the column to the ROW chip, which stands beside
-- it. `cream`: the icons and the words (sampled: 250 226 192). The icons
-- are PLACES'. `wideIcon`, `widePad`: a wide tile's icon and the room
-- before it, shares of its height. `small`: a square tile's side since the
-- wrench made them three (the owner, 2026-12-07: "slightly smaller and also
-- some without text", then "make sure the csutomize tool button is in line
-- with the other buttons"): the icon alone, three in the 124 px between the
-- top bar and NATL on the emulated phone (three of 52 need 168). `lone`:
-- its icon's size over a worded tile's. `reach`: how
-- far past its far edge a small tile still takes a tap, px; above and below
-- it takes half the gap. The LocalPlayer attribute `TileWords` (true) brings
-- the 52 px tiles with their words back; the third then stands over NATL.
-- `right`, `down`: the column in from Roblox's own button's near edge and
-- under where the ROW chip stands without tiles, px (the owner, 2026-12-07:
-- "move it a bit lower if possible and a little more to the right. also make
-- them a tiny bit bigger"). SunsetControls' NATL pair went 6 px down for it;
-- any lower and the last tile stands over NATL.
local TILE = {
	pill = 44,
	side = 52,
	small = 38,
	reach = 8,
	lone = 1.12,
	gap = 5,
	right = 10,
	down = 5,
	chipGap = 8,
	cream = Color3.fromRGB(250, 228, 196),
	wideIcon = 0.62,
	widePad = 0.2,
}
-- One kind of tile. `radius`, `edge`: its corner and its outline's
-- thickness. `fill`: each place's two colours, from the gradient's near end
-- to its far end, `turn` the gradient's angle (0 across, 90 down) and
-- `alpha` the fill's transparency. `rim`: the outline's colours, top to
-- foot. `band`: the dark foot's height (0: none) in `bandColor`. `iconAt`,
-- `wordAt`: the middle of each place's icon and of the word, shares of the
-- tile's height from its top. `word`: the lettering's size (set so STORE and
-- GARAGE measure what the concept's do: 27 and 34 px in D, 30 and 38 in E,
-- 29 and 37 in A; at 11 they are 26 and 32.5); 0: no word. `ink`: the icon
-- and the word. `side`: the tile's own side where it is not TILE.side.
-- `line`: a line of the place's colour (FOOT) along the foot. `inks`: a
-- place's own ink where it is not `ink`; `iconInk`: the icon's where it is
-- not the word's. `wide`, `tall`: a wide tile's width and height as shares
-- of TILE.side, the icon before the word.
-- `small`, `gap`, `lone`: a small tile's side, the gap under it and its
-- icon's size where they are not TILE's.
type Tile = {
	side: number?,
	small: number?,
	gap: number?,
	lone: number?,
	ink: Color3,
	inks: { [string]: Color3 }?,
	iconInk: Color3?,
	wide: number?,
	tall: number?,
	line: boolean?,
	radius: number,
	edge: number,
	fill: { [string]: { Color3 } },
	turn: { [string]: number },
	alpha: number,
	rim: { [string]: { Color3 } },
	band: number,
	bandColor: Color3,
	iconAt: { [string]: number },
	wordAt: number,
	word: number,
}
local TILES: { [TileKind]: Tile } = {
	-- D: orange to rose (STORE) and rose to violet (GARAGE) from the top left
	-- corner to the bottom right, a sand hairline, the word on a foot of near
	-- black aubergine three tenths of the tile.
	foot = {
		ink = TILE.cream,
		radius = 6,
		edge = 1,
		fill = {
			store = { Color3.fromRGB(252, 147, 30), Color3.fromRGB(186, 65, 134) },
			garage = { Color3.fromRGB(223, 96, 85), Color3.fromRGB(122, 92, 255) },
			customize = { Color3.fromRGB(128, 88, 226), Color3.fromRGB(44, 128, 214) },
		},
		turn = { store = 40, garage = 45 },
		alpha = 0,
		rim = {
			store = { Color3.fromRGB(234, 184, 124), Color3.fromRGB(224, 194, 160) },
			garage = { Color3.fromRGB(230, 178, 150), Color3.fromRGB(204, 182, 156) },
		},
		band = 16,
		bandColor = Color3.fromRGB(34, 26, 42),
		iconAt = { store = 0.38, garage = 0.41 },
		wordAt = 0.845,
		word = 11,
	},
	-- E: the paint is the edge, 2 px, sand gold down to orange rose (STORE)
	-- and rose down to mauve (GARAGE); inside it a dark of the same warmth,
	-- all but solid (the concept's reads the same over sky and over road).
	ring = {
		ink = TILE.cream,
		radius = 8,
		edge = 2,
		fill = {
			store = { Color3.fromRGB(114, 85, 54), Color3.fromRGB(92, 44, 38) },
			garage = { Color3.fromRGB(88, 52, 54), Color3.fromRGB(60, 28, 100) },
			customize = { Color3.fromRGB(58, 40, 92), Color3.fromRGB(26, 44, 92) },
		},
		turn = { store = 90, garage = 90 },
		alpha = 0.04,
		rim = {
			store = { Color3.fromRGB(238, 188, 126), Color3.fromRGB(216, 144, 114) },
			garage = { Color3.fromRGB(228, 165, 148), Color3.fromRGB(166, 112, 160) },
			customize = { Color3.fromRGB(176, 150, 226), Color3.fromRGB(104, 146, 214) },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.375, garage = 0.39 },
		wordAt = 0.795,
		word = 13,
	},
	-- A: painted top to foot, leaning a little across, a thin peach edge.
	clean = {
		ink = TILE.cream,
		radius = 7,
		edge = 1.5,
		fill = {
			store = { Color3.fromRGB(255, 147, 50), Color3.fromRGB(191, 88, 98) },
			garage = { Color3.fromRGB(214, 119, 95), Color3.fromRGB(142, 80, 198) },
			customize = { Color3.fromRGB(150, 92, 200), Color3.fromRGB(64, 110, 206) },
		},
		turn = { store = 60, garage = 60 },
		alpha = 0,
		rim = {
			store = { Color3.fromRGB(242, 176, 124), Color3.fromRGB(228, 170, 132) },
			garage = { Color3.fromRGB(238, 176, 146), Color3.fromRGB(216, 174, 156) },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.36, garage = 0.39 },
		wordAt = 0.8,
		word = 12,
	},
	-- The quiet ones (the owner: "clean an non distracting"): no paint. The
	-- block every title, the cash and the score are, inside its hairline, the
	-- icon and the word in the row's own light.
	glass = {
		ink = Theme.color.text,
		radius = 7,
		edge = 1,
		fill = {
			store = { Theme.color.block, Theme.color.block },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = Theme.alpha.block,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.36, garage = 0.39 },
		wordAt = 0.8,
		word = 12,
	},
	-- That glass with the "finished" row's line of colour, the only colour.
	line = {
		ink = Theme.color.text,
		line = true,
		radius = 7,
		edge = 1,
		fill = {
			store = { Theme.color.block, Theme.color.block },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = Theme.alpha.block,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		-- The icon and the word a little higher than the plain glass's, to
		-- keep the word clear of the line (4 px up the foot, it underlined it).
		iconAt = { store = 0.335, garage = 0.36 },
		wordAt = 0.74,
		word = 12,
	},
	-- Two discs as Roblox's own button above them and the tools beside it:
	-- its size (the pill's height), its near black, the icon alone.
	disc = {
		side = 44,
		small = 40,
		gap = 3,
		lone = 0.97,
		ink = Theme.color.text,
		radius = 22,
		edge = 0,
		fill = {
			store = { DISC_COLOR, DISC_COLOR },
			garage = { DISC_COLOR, DISC_COLOR },
		},
		turn = { store = 90, garage = 90 },
		alpha = DISC_ALPHA,
		rim = {
			store = { DISC_COLOR, DISC_COLOR },
			garage = { DISC_COLOR, DISC_COLOR },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.5, garage = 0.5 },
		wordAt = 0,
		word = 0,
	},
	-- B25 of the picks page (36 px, 10 round, 6 apart there; a tiny bit bigger
	-- since, the owner's word); the wrench's two colours are the mockup's, sampled.
	painted = {
		side = 39,
		small = 39,
		gap = 4,
		lone = 1.02,
		ink = Color3.new(1, 1, 1),
		radius = 11,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(252, 147, 30), Color3.fromRGB(186, 65, 134) },
			garage = { Color3.fromRGB(223, 96, 85), Color3.fromRGB(122, 92, 255) },
			customize = { Color3.fromRGB(232, 82, 152), Color3.fromRGB(32, 127, 229) },
		},
		turn = { store = 45, garage = 45 },
		alpha = 0,
		rim = {
			store = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
			garage = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.5, garage = 0.5 },
		wordAt = 0,
		word = 0,
	},
	-- B26: the same in the dark glass.
	dark = {
		side = 39,
		small = 39,
		gap = 4,
		lone = 1.02,
		ink = Theme.color.text,
		radius = 11,
		edge = 1,
		fill = {
			store = { Theme.color.block, Theme.color.block },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = 0.07,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.5, garage = 0.5 },
		wordAt = 0,
		word = 0,
	},
	-- The picked tab's inversion: cream, the icon and word in the dark ink.
	cream = {
		ink = Theme.color.ink,
		radius = 7,
		edge = 0,
		fill = {
			store = { Theme.color.text, Theme.color.text },
			garage = { Theme.color.text, Theme.color.text },
		},
		turn = { store = 90, garage = 90 },
		alpha = 0,
		rim = {
			store = { Theme.color.text, Theme.color.text },
			garage = { Theme.color.text, Theme.color.text },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.36, garage = 0.39 },
		wordAt = 0.8,
		word = 12,
	},
	-- The glass with the picked thing's sand gold: its edge and the icon.
	gold = {
		ink = Theme.color.text,
		iconInk = Theme.color.gold,
		radius = 7,
		edge = 1.5,
		fill = {
			store = { Theme.color.block, Theme.color.block },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = Theme.alpha.block,
		rim = {
			store = { Theme.color.gold, Theme.color.gold },
			garage = { Theme.color.gold, Theme.color.gold },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.36, garage = 0.39 },
		wordAt = 0.8,
		word = 12,
	},
	-- STORE in the one primary action's orange (lighter at its top), GARAGE
	-- the glass under it.
	accent = {
		ink = TILE.cream,
		inks = { store = Theme.color.text },
		radius = 7,
		edge = 1,
		fill = {
			store = { Theme.color.accentHi, Theme.color.accent },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = Theme.alpha.block,
		rim = {
			store = { Theme.color.accentHi, Theme.color.accent },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.36, garage = 0.39 },
		wordAt = 0.8,
		word = 12,
	},
	-- The glass, wide and short: the icon before the word, as the row's own
	-- blocks have them.
	wide = {
		wide = 1.9,
		tall = 0.66,
		ink = Theme.color.text,
		radius = 7,
		edge = 1,
		fill = {
			store = { Theme.color.block, Theme.color.block },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = Theme.alpha.block,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.5, garage = 0.5 },
		wordAt = 0.5,
		word = 13,
	},
	-- Those wide blocks in tile_foot's paint and hairline.
	widepaint = {
		wide = 1.9,
		tall = 0.66,
		ink = TILE.cream,
		radius = 7,
		edge = 1,
		fill = {
			store = { Color3.fromRGB(252, 147, 30), Color3.fromRGB(186, 65, 134) },
			garage = { Color3.fromRGB(223, 96, 85), Color3.fromRGB(122, 92, 255) },
			customize = { Color3.fromRGB(128, 88, 226), Color3.fromRGB(44, 128, 214) },
		},
		turn = { store = 20, garage = 20 },
		alpha = 0,
		rim = {
			store = { Color3.fromRGB(234, 184, 124), Color3.fromRGB(224, 194, 160) },
			garage = { Color3.fromRGB(230, 178, 150), Color3.fromRGB(204, 182, 156) },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.5, garage = 0.5 },
		wordAt = 0.5,
		word = 13,
	},
}

-- Colour schemes for the owner's three picks (2026-12-07: "implement some
-- more color scheems"), walked by the COLOR chip under ROW, or the
-- LocalPlayer attribute `TileColors` (an id here; unset, the look's own
-- colours). `fill` and `ink`: the painted squares' paint and their icons;
-- `icon`: the icons on the dark squares and the discs.
local COLORS_ATTRIBUTE = "TileColors"
type Scheme = {
	id: string,
	ink: Color3,
	fill: { [string]: { Color3 } },
	icon: { [string]: Color3 },
}
local SCHEME_KINDS: { [string]: boolean } = { painted = true, dark = true, disc = true }
local SCHEMES: { Scheme } = {
	{
		id = "trio",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#FF9A4A"), Color3.fromHex("#F0641F") }, garage = { Color3.fromHex("#A183FF"), Color3.fromHex("#6E47E0") }, customize = { Color3.fromHex("#58B0FF"), Color3.fromHex("#1E72E0") } },
		icon = { store = Color3.fromHex("#FF9A4A"), garage = Color3.fromHex("#A88CFF"), customize = Color3.fromHex("#62B4FF") },
	},
	{
		id = "dusk",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#FFC23F"), Color3.fromHex("#FF8A35") }, garage = { Color3.fromHex("#FF7E3C"), Color3.fromHex("#EC4F7C") }, customize = { Color3.fromHex("#E04A88"), Color3.fromHex("#7B4FF0") } },
		icon = { store = Color3.fromHex("#FFC04A"), garage = Color3.fromHex("#FF7A52"), customize = Color3.fromHex("#E86AB0") },
	},
	{
		id = "store",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#FC931E"), Color3.fromHex("#BA4186") }, garage = { Color3.fromHex("#34283F"), Color3.fromHex("#20182B") }, customize = { Color3.fromHex("#34283F"), Color3.fromHex("#20182B") } },
		icon = { store = Color3.fromHex("#FF9440"), garage = Color3.fromHex("#FFF4E8"), customize = Color3.fromHex("#FFF4E8") },
	},
	{
		id = "gold",
		ink = Color3.fromHex("#24192E"),
		fill = { store = { Color3.fromHex("#F7D48A"), Color3.fromHex("#C88F3A") }, garage = { Color3.fromHex("#F7D48A"), Color3.fromHex("#C88F3A") }, customize = { Color3.fromHex("#F7D48A"), Color3.fromHex("#C88F3A") } },
		icon = { store = Color3.fromHex("#E8B86D"), garage = Color3.fromHex("#E8B86D"), customize = Color3.fromHex("#E8B86D") },
	},
	{
		id = "sand",
		ink = Color3.fromHex("#24192E"),
		fill = { store = { Color3.fromHex("#FBEBCF"), Color3.fromHex("#DDBD8C") }, garage = { Color3.fromHex("#FBEBCF"), Color3.fromHex("#DDBD8C") }, customize = { Color3.fromHex("#FBEBCF"), Color3.fromHex("#DDBD8C") } },
		icon = { store = Color3.fromHex("#EBD3A6"), garage = Color3.fromHex("#EBD3A6"), customize = Color3.fromHex("#EBD3A6") },
	},
	{
		id = "sign",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#2F66D8"), Color3.fromHex("#143C9C") }, garage = { Color3.fromHex("#2F66D8"), Color3.fromHex("#143C9C") }, customize = { Color3.fromHex("#2F66D8"), Color3.fromHex("#143C9C") } },
		icon = { store = Color3.fromHex("#7FB0FF"), garage = Color3.fromHex("#7FB0FF"), customize = Color3.fromHex("#7FB0FF") },
	},
	{
		id = "green",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#2BB673"), Color3.fromHex("#0B6B40") }, garage = { Color3.fromHex("#2BB673"), Color3.fromHex("#0B6B40") }, customize = { Color3.fromHex("#2BB673"), Color3.fromHex("#0B6B40") } },
		icon = { store = Color3.fromHex("#4CD08B"), garage = Color3.fromHex("#4CD08B"), customize = Color3.fromHex("#4CD08B") },
	},
	{
		id = "tail",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#FF5A48"), Color3.fromHex("#B01526") }, garage = { Color3.fromHex("#FF5A48"), Color3.fromHex("#B01526") }, customize = { Color3.fromHex("#FF5A48"), Color3.fromHex("#B01526") } },
		icon = { store = Color3.fromHex("#FF6A5A"), garage = Color3.fromHex("#FF6A5A"), customize = Color3.fromHex("#FF6A5A") },
	},
	{
		id = "signal",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#FF5A48"), Color3.fromHex("#C41F2C") }, garage = { Color3.fromHex("#FFC552"), Color3.fromHex("#EE9A1C") }, customize = { Color3.fromHex("#3CCB7F"), Color3.fromHex("#12844C") } },
		icon = { store = Color3.fromHex("#FF6A5A"), garage = Color3.fromHex("#FFC04A"), customize = Color3.fromHex("#4CD08B") },
	},
	{
		id = "night",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#9B7BFF"), Color3.fromHex("#4C2FB5") }, garage = { Color3.fromHex("#9B7BFF"), Color3.fromHex("#4C2FB5") }, customize = { Color3.fromHex("#9B7BFF"), Color3.fromHex("#4C2FB5") } },
		icon = { store = Color3.fromHex("#B8A0FF"), garage = Color3.fromHex("#B8A0FF"), customize = Color3.fromHex("#B8A0FF") },
	},
	{
		id = "teal",
		ink = Color3.fromHex("#FFFFFF"),
		fill = { store = { Color3.fromHex("#35D6C4"), Color3.fromHex("#14749C") }, garage = { Color3.fromHex("#35D6C4"), Color3.fromHex("#14749C") }, customize = { Color3.fromHex("#35D6C4"), Color3.fromHex("#14749C") } },
		icon = { store = Color3.fromHex("#63E0D2"), garage = Color3.fromHex("#63E0D2"), customize = Color3.fromHex("#63E0D2") },
	},
}
-- STORE beside the cash (`wallet`): the "finished" row's block without its
-- line, the bag before the word. And the room kept between it and the cash,
-- px.
local WALLET_LOOK: Look = { id = "wallet", icons = true, wash = {}, foot = false, discs = false, second = 1, grouped = true, score = "block", tabs = "feet" }
local WALLET_GAP = 6

local player = Players.LocalPlayer

local gui: ScreenGui? = nil
local row: Frame? = nil
local actions: Actions? = nil
-- `tone`: the button painted for its state (lit: its page shows; off:
-- shaded behind the menu; lift: under a pointer). `width`: what it measures,
-- built now (its AbsoluteSize lags a frame behind).
-- `aside`: not on the row (a tile in the left column, STORE beside the cash):
-- no part of the row's width. `onScreen`: it stands on the screen under the
-- top bar (a tile), so it is down while a page or a sheet is up.
type Button = { spec: Spec, b: GuiButton, tone: (on: boolean, off: boolean, lift: boolean) -> (), width: number, hover: boolean?, aside: boolean?, onScreen: boolean? }
local buttons: { Button } = {}
-- The gaps between groups: each shows while the group after it has a button up.
local gaps: { { frame: Frame, before: Group } } = {}
local gear: TextButton? = nil
-- The left column (a tile look's two places) and where its top stands, in
-- the gui's pixels (fit).
local column: Frame? = nil
local columnList: UIListLayout? = nil
local colorChip: TextButton? = nil
local colorWord: TextLabel? = nil
local columnTop = 0
-- STORE's place beside the cash (a `wallet` look) and what it measures there.
local wallet: Frame? = nil
local walletWidth = 0
local chip: TextButton? = nil
local chipWord: TextLabel? = nil
local shown = true -- no garage view up
local driving = false
local openPage: string? = nil -- the menu page showing, or nil
local busy = false -- a confirm sheet is up over the menu
local ch = MAX_H -- the content's height: the pill's
local h = MAX_H -- the tab's

-- Where the row rests (fit), so it can come back down to it.
local rest = UDim2.new()
local SLIDE = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

-- Fitting the room: the row's scale, and a label that measures words.
local rowScale: UIScale? = nil
local scratch: TextLabel? = nil
local MIN_SCALE = 0.7
-- Room kept before the cash and past Roblox's inset.
local MARGIN = 8
-- More room kept before the cash, px: SUNSET's drift score stands there
-- (setReserve). Kept only while the row can give it and stay at
-- RESERVE_SCALE or more: a PC has the room; on a phone the tabs alone fill
-- it (the score hangs under the row there), and shrinking them to 0.7 for a
-- block that still did not fit made them 28 px tall.
local reserve = 0
local RESERVE_SCALE = 0.9
-- Whether a tab belongs on the row now: a driving tab only while driving.
local function up(spec: Spec): boolean
	if spec.phone and not Kit.isTouch() then
		return false
	end
	if spec.id == "drift" and not (actions and actions.drift) then
		return false
	end
	-- STYLE cycles the older versions' finishes: a desktop's, never SUNSET's.
	if spec.id == "style" and (Kit.isTouch() or Versions.current().id == "sunset") then
		return false
	end
	return not spec.driving or driving
end

-- The look in use: TopRow's, or the first.
local function lookIndex(): number
	local want = player:GetAttribute(LOOK_ATTRIBUTE)
	for i, l in LOOKS do
		if l.id == want then
			return i
		end
	end
	return 1
end

-- The colour scheme in use: 1 is the look's own colours, 2 on are SCHEMES'.
local function schemeIndex(): number
	local id = player:GetAttribute(COLORS_ATTRIBUTE)
	for i, s in SCHEMES do
		if s.id == id then
			return i + 1
		end
	end
	return 1
end

-- The scheme this kind of tile wears, or nil for its own colours.
local function schemeOf(kind: TileKind): Scheme?
	return if SCHEME_KINDS[kind] then SCHEMES[schemeIndex() - 1] else nil
end

-- Where the look in use stands in the chip's walk; 0 when it is one the chip
-- does not walk (set by the attribute).
local function walkIndex(): number
	return table.find(WALK, LOOKS[lookIndex()].id) or 0
end

function TopBar.look(): Look
	return LOOKS[lookIndex()]
end

-- The kind of tile the two places stand as now, or nil: a tile look's, on a
-- phone.
local function tileKind(): TileKind?
	return if Kit.isTouch() then TopBar.look().tiles else nil
end

-- The look the row itself is drawn with: on a desktop a tile look's is
-- DESK_LOOK's.
local function rowLook(): Look
	local look = TopBar.look()
	if look.tiles and not Kit.isTouch() then
		for _, l in LOOKS do
			if l.id == DESK_LOOK then
				return l
			end
		end
	end
	return look
end

-- Whether this kind stands as small squares, the icon alone (TILE.small).
local function smallTiles(kind: TileKind): boolean
	return TILES[kind].wide == nil and player:GetAttribute(WORDS_ATTRIBUTE) ~= true
end

-- A tile's width, the gap between two and its height, at this pill.
local function tileSizes(kind: TileKind): (number, number, number)
	local k = ch / TILE.pill
	local t = TILES[kind]
	local side = (if smallTiles(kind) then t.small or TILE.small else t.side or TILE.side) * k
	return math.floor(side * (t.wide or 1) + 0.5), math.floor((t.gap or TILE.gap) * k + 0.5), math.floor(side * (t.tall or 1) + 0.5)
end

-- Runs `fn` when the look changes (SunsetHud's score, the store's tabs).
function TopBar.lookChanged(fn: () -> ()): RBXScriptConnection
	return player:GetAttributeChangedSignal(LOOK_ATTRIBUTE):Connect(fn)
end

-- The store's tabs in the look in use: how they stand, and each tab's
-- colours in turn.
function TopBar.tabColors(): (string, { Color3 }, { { Color3 } })
	return TopBar.look().tabs, TAB_FEET, TAB_WASH
end

-- Whether any button of `group` is up.
local function groupUp(group: Group): boolean
	for _, spec in SPECS do
		if spec.group == group and up(spec) then
			return true
		end
	end
	return false
end

-- The menu page a button stands for is lit.
-- The menu groups whose screen stands alone, the row gone while they are up
-- (the owner, 2026-11-12, of the store's concept: "match it 1:1"; then of
-- the car menu, whose title takes the row's place beside Roblox's buttons:
-- "move the entire thing up and get rid of this row"). Before, the row
-- stayed up over every menu page (2026-10-13).
local ALONE: { [string]: boolean } = { store = true, cars = true }

local function litBy(spec: Spec): boolean
	return spec.page ~= nil and spec.page == openPage
end

local function paint()
	local g = gui
	if not g then
		return
	end
	local was = g.Enabled
	local clear = ClearUi.on()
	-- Gone while a screen that stands alone is up (the store: its concept
	-- has nothing over it, and its STORE block is the way back).
	g.Enabled = shown and not (openPage ~= nil and ALONE[openPage] == true)
	local r = row
	if r and g.Enabled and not was then
		-- Back after the garage: down from above the screen, as the menu's
		-- pieces come in from their edges (ui-flow).
		r.Position = rest - UDim2.fromOffset(0, r.AbsoluteSize.Y + 24)
		TweenService:Create(r, SLIDE, { Position = rest }):Play()
	end
	for _, it in buttons do
		local spec = it.spec
		it.b.Visible = not clear and up(spec) and not (it.onScreen and (openPage ~= nil or busy))
		local on = litBy(spec)
		-- Behind the menu: every button but the lit one, all under a sheet.
		local off = busy or (openPage ~= nil and not on)
		-- Under the pointer the block lifts a step (a tab that can be pressed
		-- now: not one shaded behind the menu).
		it.tone(on, off, it.hover == true and not off and not on)
	end
	for _, gp in gaps do
		gp.frame.Visible = not clear and groupUp(gp.before)
	end
	-- The ROW chip: while driving with nothing over the game.
	local cp = chip
	if cp then
		cp.Visible = driving and openPage == nil and not clear and not busy
		local w = chipWord
		if w then
			local at = walkIndex()
			w.Text = if at > 0 then `{at}/{#WALK}` else `-/{#WALK}`
		end
	end
	-- The COLOR chip: with it, over the looks that wear a scheme.
	local cc, cw = colorChip, colorWord
	if cc and cw then
		local kind = tileKind()
		cc.Visible = driving and openPage == nil and not clear and not busy and kind ~= nil and SCHEME_KINDS[kind :: TileKind] == true
		cw.Text = `{schemeIndex()}/{#SCHEMES + 1}`
	end
	local ge = gear
	if ge then
		ge.Visible = clear
	end
end

local function pressable(b: GuiButton)
	local scale = Instance.new("UIScale")
	scale.Parent = b
	local quick = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	b.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			TweenService:Create(scale, quick, { Scale = PRESS }):Play()
		end
	end)
	b.InputEnded:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			TweenService:Create(scale, quick, { Scale = 1 }):Play()
		end
	end)
end

local function cellOf(parent: GuiObject, sheet: string, cell: number, size: number): ImageLabel
	local icon = Kit.image(parent, "Icon", sheet)
	icon.ImageRectSize = Vector2.new(ICON_CELL - 2 * ICON_CROP, ICON_CELL - 2 * ICON_CROP)
	icon.ImageRectOffset = Vector2.new(cell * ICON_CELL + ICON_CROP, ICON_CROP)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

local function iconOf(parent: GuiObject, spec: Spec, size: number): ImageLabel
	return cellOf(parent, spec.sheet, spec.icon, size)
end

-- A place's own icon, its whole cell.
local function placeIcon(parent: GuiObject, id: string, size: number): ImageLabel
	local icon = Kit.image(parent, "Icon", PLACE_ICONS)
	icon.ImageRectSize = Vector2.new(PLACE_CELL, PLACE_CELL)
	icon.ImageRectOffset = Vector2.new(PLACES[id].cell * PLACE_CELL, 0)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

-- The slanted shape at `height` (a tab's own: GARAGE is shorter in "sizes").
local function slice(o: any, height: number)
	o.Image = Make.art.slant
	o.ScaleType = Enum.ScaleType.Slice
	o.SliceCenter = Make.art.slantSlice
	o.SliceScale = height / Make.art.slantHeight
end

-- STORE, GARAGE and EXIT are their words; the rest their icons alone.
local function wordsFor(spec: Spec): boolean
	return spec.words
end

-- A desktop tab's key, as a keycap after its word (or its icon).
local function keyFor(spec: Spec): string?
	return if Kit.isTouch() then nil else spec.key
end

local function keySize(): number
	return math.floor(ch * KEY_SHARE + 0.5)
end

-- A tab's sizes at this height.
local function sizes(): (number, number, number, number, number)
	local iconSize = math.floor(ch * ICON_SHARE + 0.5)
	local wordSize = math.max(8, math.floor(ch * WORD_SHARE + 0.5))
	local pad = math.floor(ch * PAD_SHARE + 0.5)
	local toolPad = math.floor(ch * TOOL_PAD_SHARE + 0.5)
	local gap = math.floor(ch * WORD_GAP_SHARE + 0.5)
	return iconSize, wordSize, pad, toolPad, gap
end

-- The icon and the padding of a tab with the icon alone: a tool's, or
-- SETTINGS as the gear, a touch bigger.
local function aloneSizes(spec: Spec): (number, number)
	if spec == SETTINGS_SPEC then
		return math.floor(ch * GEAR_ICON_SHARE + 0.5), math.floor(ch * GEAR_PAD_SHARE + 0.5)
	end
	local iconSize, _, _, toolPad = sizes()
	return iconSize, toolPad
end

-- A word's width as the tabs draw it.
local function wordWidth(text: string, size: number): number
	local t = scratch
	if not t then
		return #text * size * 0.7
	end
	t.TextSize = size
	t.Text = text
	return t.TextBounds.X
end

-- What a keycap would measure (KeyGuide.cap).
local function keyWidth(letter: string): number
	return KeyGuide.width(letter, keySize())
end

-- What the row would measure, built now, with the driving tabs in or out.
local function naturalWidth(): number
	local total = 0
	local n = 0
	for _, it in buttons do
		if up(it.spec) and not it.aside then
			total += it.width
			n += 1
		end
	end
	for _, gp in gaps do
		if groupUp(gp.before) then
			total += gp.frame.Size.X.Offset
			n += 1
		end
	end
	return total + GAP * math.max(n - 1, 0)
end

-- The left edge of the cash on screen, from any "Cash" frame showing
-- (the HUD's, a menu's) and the coin hanging off it; nil with none. And the
-- middle of that cash's block, top to foot (what stands beside it lines up
-- with it).
local function cashLeft(): (number?, number?)
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local g = gui
	if not pg then
		return nil, nil
	end
	local left: number? = nil
	local mid: number? = nil
	for _, screen in pg:GetChildren() do
		if screen:IsA("ScreenGui") and screen.Enabled and screen ~= g then
			for _, d in screen:GetDescendants() do
				-- A coin counts only when it hangs off a cash (its parent or
				-- the row it sits in): the overhaul's cards carry coins of
				-- their own, and the row shrank to clear the leftmost of
				-- them (seen 2026-11-12, the store and the car menu).
				local parent = d.Parent
				local hangs = d.Name == "Coin"
					and parent ~= nil
					and (parent.Name == "Cash" or (parent.Parent ~= nil and parent.Parent.Name == "Cash"))
				if d:IsA("GuiObject") and (d.Name == "Cash" or hangs) and d.Visible and d.AbsoluteSize.X > 0 then
					local x = d.AbsolutePosition.X
					if not left or x < left then
						left = x
					end
					if d.Name == "Cash" then
						mid = d.AbsolutePosition.Y + d.AbsoluteSize.Y / 2
					end
				end
			end
		end
	end
	return left, mid
end

-- The room the row has, in its pixels: from where it rests to the cash
-- (or Roblox's inset's end), less a margin. In Studio the LocalPlayer
-- attribute TopRowRoom (a number) stands in for the cash, to try a
-- narrow phone.
local function room(): number
	local forced = player:GetAttribute("TopRowRoom")
	if RunService:IsStudio() and type(forced) == "number" then
		return forced
	end
	local bar = GuiService.TopbarInset
	local limit = bar.Max.X
	local c = cashLeft()
	if c then
		limit = math.min(limit, c)
	end
	-- STORE beside the cash takes its width off the row's room.
	local kept = if walletWidth > 0 then walletWidth + WALLET_GAP + GAP else 0
	return limit - MARGIN - rest.X.Offset - kept
end

-- A slanted tab: the hairline (the button's own shape), the block inset a
-- pixel inside it, the word or the icon on it, the tab as wide as they
-- need. `words`: the word drawn (a place, EXIT); else the icon alone. In a
-- grouped look a place wears its icon before its word, its block may be
-- painted (`wash`) or carry a line along its foot, and `k` scales the
-- whole tab (GARAGE in "sizes").
local function slantTab(parent: Frame, spec: Spec, order: number, fn: () -> (), words: boolean, look: Look): Button
	local k = if spec.id == "garage" then look.second else 1
	local th = math.floor(h * k + 0.5)
	local washed = look.wash[spec.id] == true and WASH[spec.id] ~= nil
	local b = Instance.new("ImageButton")
	b.Name = spec.label
	b.LayoutOrder = order
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.AutomaticSize = Enum.AutomaticSize.X
	b.Size = UDim2.fromOffset(0, th)
	slice(b, th)
	b.ImageColor3 = Theme.color.line
	local fill = Make.image(b, "Fill", Make.art.slant, Theme.color.block, Theme.alpha.block)
	slice(fill, th)
	fill.Position = UDim2.fromOffset(1, 1)
	fill.Size = UDim2.new(1, -2, 1, -2)
	local wash: UIGradient? = nil
	if washed then
		-- Its two colours along it; no glass finish (one gradient to an image).
		local g = Instance.new("UIGradient")
		g.Name = "Wash"
		g.Color = ColorSequence.new(WASH[spec.id][1], WASH[spec.id][2])
		g.Parent = fill
		wash = g
	else
		Make.sheen(fill)
	end
	local inner = Kit.frame(b, "Inner")
	inner.AutomaticSize = Enum.AutomaticSize.X
	inner.Size = UDim2.fromOffset(0, th)
	inner.ZIndex = 2
	local _, wordSize0, pad0, toolPad0, gap = sizes()
	local aloneSize, alonePad = aloneSizes(spec)
	local wordSize = math.max(8, math.floor(wordSize0 * k + 0.5))
	local pad = if look.grouped then math.floor(ch * GROUPED.placePad * k + 0.5) else pad0
	if look.grouped and not words then
		alonePad = math.floor(ch * GROUPED.toolPad + 0.5)
	end
	local _ = toolPad0
	local side = if words then pad else alonePad
	Kit.pad(inner, 0, side, 0, side)
	local markGap = math.floor(ch * GROUPED.placeGap * k + 0.5)
	local l = Kit.list(inner, false, if words and look.icons then markGap else gap, Enum.VerticalAlignment.Center)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local icon: ImageLabel? = nil
	local label: TextLabel? = nil
	local width = 2 * side
	if words then
		if look.icons and spec.group == "place" then
			local markSize = math.floor(ch * GROUPED.placeIcon * k + 0.5)
			local i = placeIcon(inner, spec.id, markSize)
			i.LayoutOrder = 0
			i.ZIndex = 2
			icon = i
			width += markSize + markGap
		end
		local t = Make.text(inner, "Label", spec.label, Theme.type.label)
		t.TextSize = wordSize
		t.LayoutOrder = 1
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, th)
		t.TextTruncate = Enum.TextTruncate.None
		t.ZIndex = 2
		label = t
		width += wordWidth(spec.label, wordSize)
	else
		local i = if PLACES[spec.id] then placeIcon(inner, spec.id, math.floor(aloneSize * 0.8 + 0.5)) else iconOf(inner, spec, aloneSize)
		i.ZIndex = 2
		icon = i
		width += i.Size.X.Offset
	end
	local keyCap: KeyGuide.Cap? = nil
	local key = keyFor(spec)
	if key then
		local cap = KeyGuide.cap(inner, key, { h = keySize(), tone = KeyGuide.TONES.tab })
		cap.root.LayoutOrder = 2
		cap.root.ZIndex = 2
		for _, d in cap.root:GetDescendants() do
			if d:IsA("GuiObject") then
				d.ZIndex = 3
			end
		end
		keyCap = cap
		width += (if words and look.icons then markGap else gap) + keyWidth(key)
	end
	-- The line along its foot (the foot is the slant's near end: the line
	-- stops short of the lean), in the place's colour.
	local foot: Frame? = nil
	local footColor = FOOT[spec.id]
	if look.foot and footColor and spec.group == "place" then
		local f = Kit.frame(b, "Foot", footColor, 0)
		f.AnchorPoint = Vector2.new(0, 1)
		f.Position = UDim2.new(0, 5, 1, -2)
		f.Size = UDim2.new(1, -(Make.lean(th) + 9), 0, GROUPED.foot)
		f.ZIndex = 3
		foot = f
	end
	pressable(b)
	b.Activated:Connect(fn)
	b.Parent = parent
	local function tone(on: boolean, off: boolean, lift: boolean)
		-- The hairline (the button's own shape) and the block inside it; lit,
		-- both are the light block.
		local w = wash
		if w then
			w.Enabled = not on
			b.ImageColor3 = if on then Theme.color.text else Theme.color.gold
			b.ImageTransparency = if off then 0.7 elseif on then 0 else WASH_RIM
			fill.ImageColor3 = if on then Theme.color.text elseif lift then Color3.new(1, 1, 1) else Color3.new(0.94, 0.94, 0.94)
			fill.ImageTransparency = if off then 0.5 else 0
		else
			-- A place's outline takes a little of its colour where it has a line.
			local rim = if foot and footColor then Theme.color.line:Lerp(footColor, 0.45) else Theme.color.line
			b.ImageColor3 = if on then Theme.color.text else rim
			b.ImageTransparency = if off then 0.6 else 0
			fill.ImageColor3 = if on then Theme.color.text elseif lift then Theme.color.panelHi else Theme.color.block
			fill.ImageTransparency = if off then 0.5 elseif on then 0 else Theme.alpha.block
		end
		local ink = if on then Theme.color.ink else Theme.color.text
		local ic = icon
		if ic then
			ic.ImageColor3 = ink
			ic.ImageTransparency = if off then 0.45 else 0
		end
		local lb = label
		if lb then
			lb.TextColor3 = ink
			lb.TextTransparency = if off then 0.45 else 0
		end
		local f = foot
		if f then
			f.BackgroundTransparency = if off then 0.6 else 0
		end
		local kc = keyCap
		if kc then
			kc.setTone(if on then KeyGuide.TONES.tabOn else KeyGuide.TONES.tab, if off then 0.45 else 0)
		end
	end
	local item: Button = { spec = spec, b = b, tone = tone, width = width }
	-- Under a mouse the tab's block lifts (Hover; a desktop only).
	Hover.watch(b, function(over: boolean)
		item.hover = over
		paint()
	end)
	return item
end

-- A tool or EXIT as a round disc, Roblox's own button's kind ("sizes"):
-- the icon alone, EXIT its cross.
local function discTab(parent: Frame, spec: Spec, order: number, fn: () -> ()): Button
	local d = math.floor(h * GROUPED.disc + 0.5)
	local b = Instance.new("ImageButton")
	b.Name = spec.label
	b.LayoutOrder = order
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.BackgroundColor3 = DISC_COLOR
	b.BackgroundTransparency = DISC_ALPHA
	b.Size = UDim2.fromOffset(d, d)
	Kit.corner(b, math.floor(d / 2))
	local size = math.floor(d * (if spec == SETTINGS_SPEC then 0.6 else 0.54) + 0.5)
	local mark = spec.mark
	local icon = if spec.group == "exit" and mark then cellOf(b, ROW_ICONS, mark, size) else iconOf(b, spec, size)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	pressable(b)
	b.Activated:Connect(fn)
	b.Parent = parent
	local function tone(on: boolean, off: boolean, lift: boolean)
		b.BackgroundColor3 = if on then Theme.color.text elseif lift then Theme.color.panelHi else DISC_COLOR
		b.BackgroundTransparency = if off then 0.6 elseif on then 0 else DISC_ALPHA
		icon.ImageColor3 = if on then Theme.color.ink else Theme.color.text
		icon.ImageTransparency = if off then 0.45 else 0
	end
	local item: Button = { spec = spec, b = b, tone = tone, width = d }
	Hover.watch(b, function(over: boolean)
		item.hover = over
		paint()
	end)
	return item
end

-- A place as a square tile in the left column (TILES): its face inside its
-- outline (a stroke draws outside its frame, so the face is inset by it and
-- the tile keeps its side), the icon over the word.
local function tileTab(parent: Frame, spec: Spec, order: number, fn: () -> (), kind: TileKind): Button
	local t = TILES[kind]
	local k = ch / TILE.pill
	local width, tileGap, side = tileSizes(kind)
	local alone = smallTiles(kind)
	-- What a kind does not give the wrench is GARAGE's.
	local paintId = if t.fill[spec.id] then spec.id else "garage"
	local edge = t.edge * k
	local inset = math.ceil(edge)
	local round = if kind == "disc" then side / 2 else t.radius * k
	local radius = math.max(math.floor(round + 0.5) - inset, 1)
	local b = Instance.new("TextButton")
	b.Name = spec.label
	b.LayoutOrder = order
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	-- The button is taller than its tile by the gap, so two meet between.
	local above = math.floor(tileGap / 2)
	b.Size = UDim2.fromOffset(width + (if alone then TILE.reach else 0), side + tileGap)
	local face = Kit.frame(b, "Face", Color3.new(1, 1, 1), t.alpha)
	face.Position = UDim2.fromOffset(inset, above + inset)
	face.Size = UDim2.fromOffset(width - 2 * inset, side - 2 * inset)
	Kit.corner(face, radius)
	local scheme = schemeOf(kind)
	local fill = if scheme and kind == "painted" then scheme.fill[spec.id] else t.fill[paintId]
	local paintOn = Instance.new("UIGradient")
	paintOn.Color = ColorSequence.new(fill[1], fill[2])
	paintOn.Rotation = t.turn[paintId] or t.turn.garage
	paintOn.Parent = face
	local rim: UIStroke? = nil
	if edge > 0 then
		local st = Kit.stroke(face, Color3.new(1, 1, 1), edge, 0)
		local rimOf = t.rim[paintId] or t.rim.garage
		local rimPaint = Instance.new("UIGradient")
		rimPaint.Color = ColorSequence.new(rimOf[1], rimOf[2])
		rimPaint.Rotation = 90
		rimPaint.Parent = st
		rim = st
	end
	-- The dark foot: round where the tile's foot is, square where it meets
	-- the paint (a second block over its own top corners; a frame does not
	-- clip its children to its corners).
	local band: { Frame } = {}
	if t.band > 0 and not alone then
		local bh = math.max(math.floor(t.band * k + 0.5), 2 * radius + 1)
		local foot = Kit.frame(face, "Foot", t.bandColor, 0)
		foot.AnchorPoint = Vector2.new(0, 1)
		foot.Position = UDim2.fromScale(0, 1)
		foot.Size = UDim2.new(1, 0, 0, bh)
		Kit.corner(foot, radius)
		local top = Kit.frame(face, "FootTop", t.bandColor, 0)
		top.AnchorPoint = Vector2.new(0, 1)
		top.Position = UDim2.new(0, 0, 1, -(bh - radius - 1))
		top.Size = UDim2.new(1, 0, 0, radius + 1)
		band = { foot, top }
	end
	-- The line of the place's colour, inside the foot, clear of the corners.
	local footColor = FOOT[spec.id]
	if t.line and footColor then
		local f = Kit.frame(face, "Line", footColor, 0)
		f.AnchorPoint = Vector2.new(0.5, 1)
		f.Position = UDim2.new(0.5, 0, 1, -math.floor(2 * k + 0.5))
		f.Size = UDim2.new(1, -2 * (radius + 1), 0, GROUPED.foot)
		table.insert(band, f)
	end
	local share = PLACES[spec.id].size
	local ink = (t.inks and t.inks[paintId]) or t.ink
	local wide = t.wide ~= nil
	-- A wide tile's icon is a share of its height; a square's, of its side.
	local size = if wide then math.floor(side * TILE.wideIcon * share / 0.6 + 0.5) else math.floor(side * share * (if alone then t.lone or TILE.lone else 1) + 0.5)
	local icon = placeIcon(face, spec.id, size)
	if alone then
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
	elseif wide then
		local x = math.floor(side * TILE.widePad + 0.5)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, x - inset, 0, math.floor(side / 2 + 0.5) - inset)
	else
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.new(0.5, 0, 0, math.floor(side * (t.iconAt[spec.id] or t.iconAt.store) + 0.5) - inset)
	end
	icon.ImageColor3 = if scheme then (if kind == "painted" then scheme.ink else scheme.icon[spec.id]) else t.iconInk or ink
	icon.ZIndex = 2
	local label: TextLabel? = nil
	if t.word > 0 and not alone then
		local l = Make.text(face, "Label", spec.label, Theme.type.label, ink)
		l.TextSize = math.max(8, math.floor(t.word * k + 0.5))
		l.TextTruncate = Enum.TextTruncate.None
		l.ZIndex = 2
		if wide then
			-- After the icon, in the room left to the tile's far end.
			local x = math.floor(side * TILE.widePad + 0.5) + size + math.floor(side * 0.14 + 0.5)
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.AnchorPoint = Vector2.new(0, 0.5)
			l.Size = UDim2.new(1, -x, 0, l.TextSize + 4)
			l.Position = UDim2.new(0, x - inset, 0.5, 0)
		else
			l.TextXAlignment = Enum.TextXAlignment.Center
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			l.Size = UDim2.new(1, 0, 0, l.TextSize + 4)
			l.Position = UDim2.new(0.5, 0, 0, math.floor(side * t.wordAt + 0.5) - inset)
		end
		label = l
	end
	pressable(b)
	b.Activated:Connect(fn)
	b.Parent = parent
	-- A tile is up only with nothing over the game, so it is never lit; it
	-- shades with the row (a sheet coming up).
	local function tone(_on: boolean, off: boolean, _lift: boolean)
		face.BackgroundTransparency = if off then 0.5 else t.alpha
		if rim then
			rim.Transparency = if off then 0.6 else 0
		end
		for _, f in band do
			f.BackgroundTransparency = if off then 0.5 else 0
		end
		icon.ImageTransparency = if off then 0.45 else 0
		if label then
			label.TextTransparency = if off then 0.45 else 0
		end
	end
	return { spec = spec, b = b, tone = tone, width = 0, aside = true, onScreen = true }
end

-- A small round graphite button: the gear (CLEAR UI's way back).
local function smallDisc(parent: Frame, name: string, order: number, fn: () -> ()): TextButton
	local d = math.floor(ch * 0.84)
	local b = Instance.new("TextButton")
	b.Name = name
	b.LayoutOrder = order
	b.AutoButtonColor = false
	b.Text = ""
	b.BorderSizePixel = 0
	b.BackgroundColor3 = Color3.new(1, 1, 1)
	b.BackgroundTransparency = 0.1
	b.Visible = false
	b.Size = UDim2.fromOffset(d, d)
	Kit.gradient(b, Kit.C.panelTop, Kit.C.panelBottom)
	Kit.corner(b, math.floor(d / 2))
	Kit.stroke(b, Color3.new(1, 1, 1), 1, 0.85)
	local shade = Kit.frame(b, "Shade", Color3.new(0, 0, 0), 0.5)
	shade.Size = UDim2.fromScale(1, 1)
	shade.ZIndex = 5
	shade.Visible = false
	Kit.corner(shade, math.floor(d / 2))
	pressable(b)
	b.Activated:Connect(fn)
	b.Parent = parent
	return b
end

-- The row built again for the height (fit).
local function rebuild()
	local r, a = row, actions
	if not r or not a then
		return
	end
	for _, c in r:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	table.clear(buttons)
	local col = column
	local wal = wallet
	local function empty(holder: Frame?)
		if holder then
			for _, c in holder:GetChildren() do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
		end
	end
	empty(col)
	empty(wal)
	walletWidth = 0
	local fns: { [string]: () -> () } = {
		store = a.store,
		garage = a.garage,
		customize = a.customize,
		settings = a.settings,
		exit = a.exit,
		view = a.view,
		style = a.style,
		drift = a.drift or function() end,
	}
	local look = rowLook()
	local tiles = tileKind()
	local list = columnList
	if list and tiles then
		-- The gap is in each button (tileTab).
		list.Padding = UDim.new(0, 0)
	end
	if wal then
		wal.Size = UDim2.fromOffset(0, h)
	end
	table.clear(gaps)
	-- In a grouped look the tools stand before EXIT, a gap between groups.
	local rank: { [Group]: number } = { place = 0, tool = 100, exit = 200 }
	for i, spec in SPECS do
		local order = if look.grouped then rank[spec.group] + i else i
		local item: Button
		local place = spec.group == "place"
		if tiles ~= nil and wal and place and TopBar.look().wallet and spec.id == "store" then
			-- STORE beside the cash: a block of the row's kind, off the row.
			item = slantTab(wal, spec, i, fns[spec.id], true, WALLET_LOOK)
			item.aside = true
			walletWidth = item.width
		elseif tiles ~= nil and col and place then
			item = tileTab(col, spec, i, fns[spec.id], tiles :: TileKind)
		elseif look.discs and not place then
			item = discTab(r, spec, order, fns[spec.id])
		else
			item = slantTab(r, spec, order, fns[spec.id], wordsFor(spec), look)
		end
		table.insert(buttons, item)
	end
	if look.grouped then
		local function gapBefore(group: Group)
			local f = Kit.frame(r, "Gap")
			f.LayoutOrder = rank[group] - 1
			f.Size = UDim2.fromOffset(math.max(math.floor(ch * GROUPED.groupGap + 0.5) - GAP, 0), 1)
			table.insert(gaps, { frame = f, before = group })
		end
		-- With the places in the column the tools come first: no gap before them.
		if not tiles then
			gapBefore("tool")
		end
		gapBefore("exit")
	end
	-- The gear: the SETTINGS icon alone, shown with CLEAR UI on.
	local ge = smallDisc(r, "Gear", 90, a.settings)
	local gi = iconOf(ge, SETTINGS_SPEC, math.floor(ge.Size.X.Offset * 0.56))
	gi.AnchorPoint = Vector2.new(0.5, 0.5)
	gi.Position = UDim2.fromScale(0.5, 0.5)
	gear = ge
	paint()
end

-- The row fitted to its room: scaled down when it needs more, every word
-- kept.
local function refit()
	if not row or ClearUi.on() then
		return
	end
	local have = room()
	local n = naturalWidth()
	local function scaleFor(w: number): number
		return if n > w and w > 0 then math.max(MIN_SCALE, w / n) else 1
	end
	local want = scaleFor(have - reserve)
	if reserve > 0 and (want < RESERVE_SCALE or have - reserve <= 0) then
		want = scaleFor(have)
	end
	local sc = rowScale
	if sc then
		sc.Scale = want
	end
	-- STORE beside the cash: its far end a gap before the cash (or Roblox's
	-- inset's end), level with the row.
	local wal = wallet
	if wal then
		local limit = GuiService.TopbarInset.Max.X
		local c, mid = cashLeft()
		if c then
			limit = math.min(limit, c)
		end
		local g = gui
		local y = if mid and g then mid - g.AbsolutePosition.Y else rest.Y.Offset
		wal.Position = UDim2.fromOffset(limit - WALLET_GAP, y)
	end
end

-- A refit a moment on, once what moved has laid out.
local pendingFit = false
local function scheduleRefit()
	if pendingFit then
		return
	end
	pendingFit = true
	task.delay(0.1, function()
		pendingFit = false
		refit()
	end)
end

local function fit()
	local r = row
	if not r then
		return
	end
	local bar = GuiService.TopbarInset
	if Kit.isTouch() then
		ch = math.clamp(math.floor(bar.Height * PILL_H + 0.5), MIN_H, MAX_H)
		h = math.floor(ch * TAB_SHARE + 0.5)
	else
		ch = DESK_TAB_H
		h = ch
	end
	-- The row's middle on the pill's, whatever the tab's height.
	rest = UDim2.fromOffset(bar.Min.X + 8, bar.Min.Y + math.floor(bar.Height * PILL_TOP + 0.5) + math.clamp(math.floor(bar.Height * PILL_H + 0.5), MIN_H, MAX_H) / 2)
	r.Position = rest
	r.Size = UDim2.fromOffset(0, h)
	-- The left column: under Roblox's own round button, at the screen's near
	-- edge.
	columnTop = bar.Min.Y + bar.Height + CHIP.drop + (if tileKind() then TILE.down else 0)
	local col = column
	if col then
		local kind = tileKind()
		local tileGap = 0
		if kind then
			local _, between = tileSizes(kind :: TileKind)
			tileGap = between
		end
		col.Position = UDim2.fromOffset(CHIP.x + TILE.right, columnTop - math.floor(tileGap / 2))
	end
	-- The ROW chip: there too, or beside the column when the tiles are up.
	local cw, chh = math.floor(ch * CHIP.w + 0.5), math.floor(ch * CHIP.h + 0.5)
	local kind = tileKind()
	local aside = 0
	if kind then
		aside = TILE.right + (tileSizes(kind :: TileKind)) + TILE.reach + TILE.chipGap
	end
	-- COLOR stands under ROW.
	local function lay(cp: TextButton?, nth: number)
		if not cp then
			return
		end
		cp.Size = UDim2.fromOffset(cw, chh)
		cp.Position = UDim2.fromOffset(CHIP.x + aside, columnTop + nth * (chh + TILE.chipGap))
		for _, d in cp:GetChildren() do
			if d:IsA("TextLabel") then
				d.TextSize = math.floor(ch * (if d.Name == "Label" then CHIP.label else CHIP.word) + 0.5)
			end
		end
	end
	lay(chip, 0)
	lay(colorChip, 1)
	rebuild()
	refit()
end

-- False while the garage view fills the screen (SpawnMenu). The menu
-- leaves the row up: it hangs under it.
function TopBar.setShown(on: boolean)
	shown = on
	paint()
end

-- True while the phone controls are up (HudLab.bindTouch / unbindTouch).
function TopBar.setDriving(on: boolean)
	driving = on
	paint()
	scheduleRefit()
end

-- The menu page showing (Menu.watchPage), or nil: its button is lit.
function TopBar.setOpen(page: string?)
	openPage = page
	paint()
	scheduleRefit()
end

-- A confirm sheet is up over the menu: the whole row shades.
function TopBar.setBusy(on: boolean)
	busy = on
	paint()
end

-- The row's foot at rest, in AbsolutePosition's pixels (from Roblox's
-- inset, as every gui reports them; this gui ignores the inset, so its
-- own AbsolutePosition is minus the inset), while the row is up; nil when
-- it is not (a desktop, the garage, CLEAR UI). The menu's panels start
-- under it. At rest, not where the row is now: it may be sliding in as
-- the menu opens. Sized to the inset, the row ends just above the menu's
-- gui, so this is mostly 0; it guards a short inset.
function TopBar.foot(): number?
	local g, r = gui, row
	if not g or not r or not g.Enabled or ClearUi.on() then
		return nil
	end
	return g.AbsolutePosition.Y + rest.Y.Offset + ch / 2
end

-- Where the row starts, right of Roblox's own buttons, in AbsolutePosition's
-- pixels, whether the row is up or not: a screen that stands alone puts its
-- title there. nil before the row is built.
function TopBar.rowLeft(): number?
	local g = gui
	if not g or not row then
		return nil
	end
	return g.AbsolutePosition.X + rest.X.Offset
end

-- The left column's foot, in AbsolutePosition's pixels, while its tiles are
-- up; nil with none (a look without tiles, a desktop, a page or a sheet up,
-- CLEAR UI). What slides in from that edge (Popouts) starts under it.
function TopBar.columnFoot(): number?
	local g = gui
	local kind = tileKind()
	if not g or not g.Enabled or ClearUi.on() or openPage ~= nil or busy or not kind then
		return nil
	end
	local _, gap, side = tileSizes(kind :: TileKind)
	-- One less where STORE stands beside the cash; the wrench while driving.
	local n = (if TopBar.look().wallet then 1 else 2) + (if driving then 1 else 0)
	return g.AbsolutePosition.Y + columnTop + n * side + (n - 1) * gap
end

-- Room the row keeps clear before the cash, px (SunsetHud: the drift
-- score's block stands there while its HUD is up); 0 gives it back.
function TopBar.setReserve(px: number)
	if px ~= reserve then
		reserve = px
		scheduleRefit()
	end
end

-- The row's right end as it is drawn now, AbsolutePosition's pixels; nil
-- while the row is down.
function TopBar.rowEnd(): number?
	local g, r = gui, row
	if not g or not r or not g.Enabled or ClearUi.on() then
		return nil
	end
	return r.AbsolutePosition.X + r.AbsoluteSize.X
end

function TopBar.start(a: Actions)
	actions = a
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaTopBar"
	g.ResetOnSpawn = false
	-- Placed by GuiService.TopbarInset, in the top bar itself.
	g.IgnoreGuiInset = true
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Over the menu (Menu's DISPLAY_ORDER 20 and its cash at 21): its dim
	-- would cover the row.
	g.DisplayOrder = 22
	local r = Kit.frame(g, "Row")
	r.AnchorPoint = Vector2.new(0, 0.5)
	r.AutomaticSize = Enum.AutomaticSize.X
	Kit.list(r, false, GAP, Enum.VerticalAlignment.Center)
	local sc = Instance.new("UIScale")
	sc.Parent = r
	rowScale = sc
	-- The left column: a tile look's two places, one under the other.
	local col = Kit.frame(g, "Column")
	col.AutomaticSize = Enum.AutomaticSize.XY
	columnList = Kit.list(col, true, TILE.gap)
	column = col
	-- STORE's place beside the cash (a `wallet` look): its far end is placed.
	local wal = Kit.frame(g, "Wallet")
	wal.AnchorPoint = Vector2.new(1, 0.5)
	wal.AutomaticSize = Enum.AutomaticSize.X
	wallet = wal
	-- Measures words as the tabs draw them.
	local t = Make.text(g, "Scratch", "", Theme.type.label)
	t.TextTruncate = Enum.TextTruncate.None
	t.AutomaticSize = Enum.AutomaticSize.XY
	t.Visible = false
	scratch = t
	row = r
	gui = g
	local pg = player:WaitForChild("PlayerGui")
	g.Parent = pg
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	player:GetAttributeChangedSignal("ForceTouch"):Connect(fit)
	player:GetAttributeChangedSignal("TopRowRoom"):Connect(scheduleRefit)
	-- STYLE comes and goes with the HUD's version.
	player:GetAttributeChangedSignal("HudLayout"):Connect(function()
		paint()
		scheduleRefit()
	end)
	ClearUi.changed(function()
		paint()
		scheduleRefit()
	end)
	-- A chip that walks looks while the owner chooses between them (the car
	-- menu's LAYOUT chip's kind), under Roblox's buttons while driving.
	local function lookChip(name: string, title: string, onTap: () -> ()): (TextButton, TextLabel)
		local cp = Instance.new("TextButton")
		cp.Name = name
		cp.AutoButtonColor = false
		cp.BackgroundColor3 = Theme.color.block
		cp.BackgroundTransparency = Theme.alpha.block
		cp.BorderSizePixel = 0
		cp.Text = ""
		cp.Visible = false
		Make.corner(cp, Theme.radius.sm)
		Make.stroke(cp, Theme.color.line, Theme.stroke.hair, 0.2)
		local cpLabel = Make.text(cp, "Label", title, Theme.type.label, Theme.color.textDim)
		cpLabel.Size = UDim2.new(1, 0, 0.42, 0)
		cpLabel.Position = UDim2.fromScale(0, 0.1)
		cpLabel.TextXAlignment = Enum.TextXAlignment.Center
		local cpWord = Make.text(cp, "Word", "", Theme.type.title)
		cpWord.Size = UDim2.new(1, 0, 0.5, 0)
		cpWord.Position = UDim2.fromScale(0, 0.44)
		cpWord.TextXAlignment = Enum.TextXAlignment.Center
		cp.Activated:Connect(onTap)
		cp.Parent = g
		return cp, cpWord
	end
	-- ROW: the row's looks (the left column's).
	chip, chipWord = lookChip("RowLook", "ROW", function()
		player:SetAttribute(LOOK_ATTRIBUTE, WALK[walkIndex() % #WALK + 1])
	end)
	-- COLOR: the colour schemes (SCHEMES), the look's own first.
	colorChip, colorWord = lookChip("ColorLook", "COLOR", function()
		local after = SCHEMES[schemeIndex()]
		player:SetAttribute(COLORS_ATTRIBUTE, if after then after.id else nil)
	end)
	player:GetAttributeChangedSignal(COLORS_ATTRIBUTE):Connect(fit)
	player:GetAttributeChangedSignal(LOOK_ATTRIBUTE):Connect(fit)
	player:GetAttributeChangedSignal(WORDS_ATTRIBUTE):Connect(fit)
	-- The cash comes and goes with the HUD and the menus.
	pg.ChildAdded:Connect(scheduleRefit)
	pg.ChildRemoved:Connect(scheduleRefit)
	fit()
end

return TopBar
