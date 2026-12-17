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
-- screen, not in the top bar). A desktop had no column then: there a tile
-- look was the "finished" row, keycaps and all, until 2026-12-16 (below).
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
--
-- 2026-12-08, the owner: "make the exit button icon instead of an x like the
-- door exit sign thing. then for the left side menu - instead of making it a
-- line make them like a square shape and have the exit vehicle button be one
-- of them that shows up when u get in car (alongside tuning) makes some
-- variants again of this for me to try". So the column is a square, two by
-- two (SHAPES, the attribute TopMenu): STORE and CARS on foot, TUNE and EXIT
-- under them in the car, and EXIT has left the row. "line" is the column as
-- it was. Then: "still thinking between line and grid, make some more options
-- of just those 2, also for the exit, the 3rd option looks best". So more of
-- both, and EXIT is the arrow. Settled the same day, after twenty looks and
-- sixteen shapes ("color - orange and rest of settings here", two screenshots):
-- the LINE again, raised and fading, all orange, at 90%, 6 px further left,
-- EXIT a disc on the row with its icon red.
--
-- 2026-12-16, the owner, of a PC: "for the menu buttons - put them on the side
-- and use the same ones as phone but bigger, for the settings, Hide ui button,
-- etc put them top column to match the roblox logo + chat button bar". So a
-- desktop with a tile look (the default) draws the phone's arrangement: the
-- same tiles down the left side and the same discs in the row, bigger (DESK).
-- The keys still work (M, F, V, U are bound where they act); the tiles wear
-- no keycap, as the phone's do not. A desktop with one of the row looks
-- (`TopRow` finished, colours, sizes, plain) keeps the slanted row and its
-- keycaps.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local Hover = require(script.Parent:WaitForChild("Hover"))
local ClearUi = require(script.Parent:WaitForChild("ClearUi"))
local KeyGuide = require(script.Parent:WaitForChild("HudLab"):WaitForChild("KeyGuide"))
local Versions = require(script.Parent:WaitForChild("HudLab"):WaitForChild("Versions"))
local TileMoves = require(script.Parent:WaitForChild("TileMoves"))
local TilePaint = require(script.Parent:WaitForChild("TilePaint"))
local TileRaised = require(script.Parent:WaitForChild("TileRaised"))
local DriveChoices = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DriveChoices"))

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
	-- The drive menu (DriveMenu, Shared.DriveChoices); nil: no tab.
	drive: (() -> ())?,
	-- The dealership (client Dealer, as MY CARS' DEALERSHIP opens it); nil:
	-- no tile.
	dealer: (() -> ())?,
}

-- art/topbar/out/topbar_icons.png: GARAGE, RESET, VIEW, STYLE, SETTINGS, EXIT.
local ICONS = "rbxassetid://112507017361383"
-- The garage's sheet (Parts.ICONS): STORE is its plates cell, 3.
local GARAGE_ICONS = "rbxassetid://71924428072059"
-- Clear UI toggle icons (256x128 sheet: cell 0 = eye-off, cell 1 = open eye).
local CLEAR_ICONS = "rbxassetid://140201077762128"
-- STORE's and GARAGE's icons (the owner, 2026-12-06: "dont make the icons -
-- find already existing ones out there"; their picks of 2026-12-07, "store -
-- s21 , garage - g5"): Ionicons' `storefront` and Phosphor's filled `car`,
-- both MIT, white, a 256 px cell each
-- (assets/generated/ui/toprow/final/place_icons.png, its SVGs in src/).
-- `size`: the cell as a share of a tile's side (the drawings fill 0.89 of
-- its width; the shop is taller than the car, so it stands a little smaller).
-- Cell 3, since 2026-12-16, DEALERSHIP's key: Phosphor's filled `key` (MIT),
-- drawn the same way (the sheet was 131602547593398 with three cells).
local PLACE_ICONS = "rbxassetid://101187546104362"
local PLACE_CELL = 256
local PLACES: { [string]: { cell: number, size: number } } = {
	store = { cell = 0, size = 0.6 },
	garage = { cell = 1, size = 0.61 },
	-- The wrench (the owner, 2026-12-07: "add a button with this icon also ...
	-- that takes you straight to customize garage with the current car you're
	-- driving"): Font Awesome Free's, CC BY 4.0, which asks for a credit.
	customize = { cell = 2, size = 0.56 },
	dealer = { cell = 3, size = 0.54 }, -- the key, square on its cell, so a little smaller
	exit = { cell = 0, size = 0.6 }, -- EXIT_ICONS' cell is the attribute's
}
-- The way out of the car: an exit sign's running man (Material Design Icons'
-- `exit-run`, Apache 2.0), a door with an arrow (Tabler's `door-exit`, MIT),
-- an arrow leaving a frame (Phosphor's bold `sign-out`, MIT). White, a 256 px
-- cell each (assets/generated/ui/toprow/final/exit_icons.png, SVGs in src/).
local EXIT_ICONS = "rbxassetid://99863629109786"
local EXIT_ORDER = { "run", "door", "arrow" }
local EXIT_DEFAULT = "arrow" -- the owner's pick, 2026-12-08; the others by the attribute
local EXIT_ATTRIBUTE = "ExitIcon"
-- EXIT's icon in red (the owner's pick); false: as the others.
local EXIT_RED_ATTRIBUTE = "ExitRed"
local EXIT_RED = Color3.fromRGB(255, 138, 118) -- the icon, on a dark ground
local ICON_CELL = 128

-- `page`: the menu's group of pages this button opens (Menu.group; lit
-- while one of them shows); `driving`: only while driving; `words`: the tab
-- is its word (a place, EXIT), else its icon alone; `key`: the keyboard
-- key, worn as a keycap on a desktop's tab; `phone`: on a phone's row only.
-- `group`: what the button is for (a place to go, a tool, the way out of
-- the car): the looks since 2026-11-22 stand each group apart.
-- (The drive switches' groups, `own` and `chassis`, went with the DRIFT,
-- FWD, CLIPS and KIT tabs on 2026-12-16.)
type Group = "place" | "tool" | "exit"
type Spec = { id: string, label: string, short: string?, icon: number, sheet: string, page: string?, driving: boolean, words: boolean, key: string?, phone: boolean?, group: Group }
local SPECS: { Spec } = {
	{ id = "store", label = "STORE", short = "STORE", icon = 3, sheet = GARAGE_ICONS, page = "store", driving = false, words = true, group = "place" },
	{ id = "garage", label = "GARAGE", short = "CARS", icon = 0, sheet = ICONS, page = "cars", driving = false, words = true, key = "M", group = "place" },
	-- The dealership as a tile of its own (the owner, 2026-12-16: "for
	-- dealership - create another button that looks like the store, my cars,
	-- tune buttons"): under CARS in the left menu, a tile look's only (up()).
	-- Its icon is the key (PLACES); `icon` and `sheet` are unused.
	{ id = "dealer", label = "DEALERSHIP", short = "DEALER", icon = 3, sheet = PLACE_ICONS, driving = false, words = true, group = "place" },
	-- The wrench, under GARAGE (after it on the row, no word), while driving.
	{ id = "customize", label = "CUSTOMIZE", short = "TUNE", icon = 2, sheet = PLACE_ICONS, driving = true, words = false, group = "place" },
	{ id = "settings", label = "SETTINGS", icon = 4, sheet = ICONS, page = "settings", driving = false, words = false, group = "tool" },
	-- Clear UI toggle right next to Settings in the exact same disc style.
	{ id = "clearui", label = "CLEAR UI", icon = 0, sheet = CLEAR_ICONS, driving = false, words = false, group = "tool" },
	-- The driving view (the owner, 2026-11-12: "with a camera icon also for
	-- views"; it was off the phone's row since 2026-10-13).
	{ id = "view", label = "CAMERA", icon = 2, sheet = ICONS, driving = true, words = false, key = "V", group = "tool" },
	-- Out of the car (the owner, 2026-10-14: "on mobile - need an exit car
	-- button"; a desktop has F).
	{ id = "exit", label = "EXIT", short = "EXIT", icon = 5, sheet = ICONS, driving = true, words = true, key = "F", group = "exit" },
	-- The drive menu (the owner, 2026-12-14: "i want to make this its own
	-- menu. have one menu button for it at the top"): the three drives a
	-- player chooses between (Shared.DriveChoices). Its word, while driving
	-- and in the kit car both, since the kit car is one of the three. The
	-- circling arrow (RESET's cell, free since the overhaul) stands in for
	-- its icon until the owner picks one.
	{ id = "drive", label = "DRIVE", short = "DRIVE", icon = 1, sheet = ICONS, driving = true, words = true, group = "tool" },
	-- The older HUD versions' finishes (up()).
	{ id = "style", label = "STYLE", icon = 3, sheet = ICONS, driving = true, words = false, key = "U", group = "tool" },
}
local SETTINGS_SPEC: Spec = SPECS[1]
for _, spec in SPECS do
	if spec.id == "settings" then
		SETTINGS_SPEC = spec
	end
end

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
--               edge, the icon white.
--   tile_dark   B26: the same squares in the dark glass, the icon cream.
-- Then (the owner, 2026-12-07: "implement some variants of this kind of menu",
-- then "remove the borders and keep the old varaitions also, make a lot more
-- variations including the old ones"): nine borderless dusk labeled variants
-- (STORE / CARS / TUNE) followed by the owner's three earlier picks
-- (tile_painted, tile_dark, tile_discs), all walked by the ROW chip:
--   tile_dusk_clean   42x42 borderless dark dusk, white icon + cream label, STORE dot.
--   tile_dusk_glass   42x42 borderless airy frosted glass (0.34 alpha).
--   tile_dusk_frost   42x42 borderless deep matte dusk, cream icon + gold label.
--   tile_dusk_tall    42x45 borderless portrait dusk, white icon + gold label.
--   tile_dusk_store   42x42 borderless, STORE sunset-orange lead + dark ink; CARS/TUNE dusk.
--   tile_dusk_tint    42x42 borderless, STORE warm dusk tint + dot; CARS/TUNE cool dusk.
--   tile_dusk_bar     42x42 borderless dusk with subtle 2 px bottom accent bar (orange/gold/cream).
--   tile_dusk_round   42x42 borderless soft pillow-square (radius 15), smoked glass.
--   tile_dusk_pill    82x32 borderless horizontal pills (icon + STORE/CARS/TUNE).
--   tile_painted_text 42x42 borderless painted gradients (same as tile_painted)
--                     with compact STORE / CARS / TUNE text under each icon.
--   tile_painted_foot 42x42 borderless painted gradients with a dark smoky foot
--                     band behind the STORE / CARS / TUNE text for contrast.
export type TileKind =
	"foot"
	| "ring"
	| "clean"
	| "glass"
	| "line"
	| "disc"
	| "dusk_circle"
	| "cream"
	| "gold"
	| "accent"
	| "wide"
	| "widepaint"
	| "painted"
	| "painted_text"
	| "painted_foot"
	| "dark"
	| "dusk_clean"
	| "dusk_glass"
	| "dusk_frost"
	| "dusk_tall"
	| "dusk_store"
	| "dusk_tint"
	| "dusk_bar"
	| "dusk_round"
	| "dusk_pill"
	| "dusk_icons"
	| "dusk_block"
	| "dusk_mini"
	| "dusk_small"
	| "dusk_big"
	| "dusk_wide"
	| "dusk_behind"
	| "dusk_under"
	| "dusk_rail"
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
-- The default look (the owner, 2026-12-07: "lets go with row 2, remove that
-- dot next to store for now"): borderless warm-tinted STORE + cool dark dusk
-- CARS / TUNE with compact labels; the ROW and COLOR tester chips are gone,
-- and every other look stays reachable via the TopRow attribute.
local LOOKS: { Look } = {
	{ id = "tile_dusk_tint", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_tint" },
	{ id = "tile_dusk_store", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_store" },
	{ id = "tile_painted", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "painted" },
	{ id = "tile_painted_text", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "painted_text" },
	{ id = "tile_painted_foot", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "painted_foot" },
	{ id = "tile_dusk_clean", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_clean" },
	{ id = "tile_dusk_glass", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_glass" },
	{ id = "tile_dusk_frost", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_frost" },
	{ id = "tile_dusk_tall", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_tall" },
	{ id = "tile_dusk_bar", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_bar" },
	{ id = "tile_dusk_round", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_round" },
	{ id = "tile_dusk_pill", icons = true, wash = {}, foot = false, discs = true, second = 1, grouped = true, score = "block", tabs = "feet", tiles = "dusk_pill" },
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
-- A desktop in a tile look: the phone's tiles and discs, bigger (the owner,
-- 2026-12-16: "the same ones as phone but bigger"). Both follow the pill
-- (Roblox's own buttons' height, 44 at a 58 px inset), as a phone's do.
-- Then the same day: "make sure they are centered and formatted better and
-- good quality not just blown up", so a desktop's tile has its own numbers,
-- not a phone's times 1.4 (which put a 53 px tile's left edge on Roblox's
-- button's, 4.5 px right of its middle, 13 px under it but 6 between tiles,
-- an 11 px ExtraBold word and a 25 px icon at a phone's places).
-- `tile`: the side tiles' size over the kind's own at the TileSize default
-- (52 / 42: the picked dusk tile's 42 becomes 52, a little bigger than
-- Roblox's 44 px button it stands under, still small in the corner of a
-- 1080 p screen; even, so its middle falls on a whole pixel). `tileGap`:
-- between two tiles, px (the lip's foot to the next face; 8 as the discs').
-- `under`: from Roblox's button's foot to the first tile's face, px: more
-- than `tileGap`, so STORE's red FREE flag (StoreBubble), which stands on its
-- top far corner and reaches 10 px up, turned 7 degrees, clears the button's
-- round foot by about 4 px (at 12 it touched it, seen in Studio 2026-12-16).
-- `menuLeft`: Roblox's menu button's near edge, px (CoreGui's
-- TopBarApp.MenuIconHolder, measured in Studio 2026-12-16: x 16, y 12, 44
-- square at a 58 px inset; its side is the pill and its top PILL_TOP, so
-- only its edge is kept here). The column's middle is that button's.
-- `word`, `icon`, `wordGap`: the word's size, the icon's and the room
-- between them, px at a 44 px pill (TileRaised's `desk`: the two one block
-- in the face's middle; 22 + 3 + a 12 px word's capitals leave 7 above and
-- below in the 47 px face). `disc`: a disc's side
-- as a share of the pill: 1 is Roblox's own buttons' 44, so the row reads as
-- one bar with the Roblox logo and chat buttons (a phone's is 36, 1.22x
-- less). `gap`: between two discs, px (a phone's 4, scaled with the disc and
-- rounded up to the 8 the row already keeps past Roblox's inset, so the gaps
-- all match). `groupGap`: between the tools and EXIT, px, as a phone's
-- group gap is about twice its gap.
local DESK = { menuLeft = 16, disc = 1, gap = 8, groupGap = 16 }
-- Where a desktop's tiles stand and how big, by the LocalPlayer attribute
-- `PcTiles` (the owner on a PC, 2026-12-16: "left hand side buttons on
-- pc/larger screen still look low quality and pixelated also placement and
-- size can definately be improved as well as inner alignment"). Roblox's
-- top bar, measured in Studio that day: its logo button 44 px at x 16, y 12;
-- the pill with the menu and chat 8 px right of it (x 68). `tile` as DESK's
-- was (over the kind's own side, 42); `left`: the column's left edge on the
-- logo button's ("edge") or its middle on the button's ("middle"); `under`:
-- from the button's foot to the first face, px; `tileGap`: a lip's foot to
-- the next face, px; `word`, `icon`: px; `wordGap`: from the drawing's foot
-- to the word's capitals, px (TileRaised's `desk`).
--   line    the default: 52 px tiles, their left edge on the logo button's,
--           so a tile spans the button and the 8 px after it and ends where
--           Roblox's pill starts (16 to 68): one left edge and one right edge
--           with the bar above. 8 px between tiles, the bar's own gap; the
--           first face 16 under the bar (the screen's margin), as the FREE
--           flag on STORE's far corner reaches 10 px up.
--   middle  the same tiles centred under the logo button (12 to 64), as
--           before 2026-12-16: 4 px past the button on each side.
--   small   Roblox's own size: 44 px tiles exactly under the logo button,
--           a 10 px word and an 18 px icon.
type DeskPlace = { tile: number, left: "edge" | "middle", under: number, tileGap: number, word: number, icon: number, wordGap: number }
local PC_TILES_ATTRIBUTE = "PcTiles"
local PC_TILES_DEFAULT = "line"
local DESK_PLACES: { [string]: DeskPlace } = {
	line = { tile = 52 / 42, left = "edge", under = 16, tileGap = 8, word = 12, icon = 22, wordGap = 4 },
	middle = { tile = 52 / 42, left = "middle", under = 16, tileGap = 8, word = 12, icon = 22, wordGap = 4 },
	small = { tile = 44 / 42, left = "edge", under = 16, tileGap = 8, word = 10, icon = 18, wordGap = 3 },
}

-- The desktop tiles' place in use (PcTiles).
local function deskPlace(): DeskPlace
	local id = Players.LocalPlayer:GetAttribute(PC_TILES_ATTRIBUTE)
	return DESK_PLACES[if type(id) == "string" then id else PC_TILES_DEFAULT] or DESK_PLACES[PC_TILES_DEFAULT]
end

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
-- A disc's colour: the menus' dusk block (the owner's pick B, 2026-12-08). It
-- was Roblox's own round button's near black (18, 18, 21) until then.
local DISC_COLOR, DISC_ALPHA = Theme.color.block, 0.08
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
-- `compact`: always draws its icon + short label (`spec.short`) at `side`
-- (and optional `tall` multiplier) instead of dropping the label in small mode.
-- `rimAlpha`: outline transparency (0 solid). `storeDot`: warm glowing badge
-- dot in the top-right corner of STORE. `upright`: clean BuilderSans Bold
-- micro-label (non-italic). `iconScale`: multiplier on icon size inside a
-- compact worded tile.
type Tile = {
	side: number?,
	small: number?,
	gap: number?,
	lone: number?,
	compact: boolean?,
	upright: boolean?,
	storeDot: boolean?,
	rimAlpha: number?,
	rimAlphas: { [string]: number }?,
	iconScale: number?,
	ink: Color3,
	inks: { [string]: Color3 }?,
	iconInk: Color3?,
	iconInks: { [string]: Color3 }?,
	alphas: { [string]: number }?,
	barColors: { [string]: Color3 }?,
	wide: number?,
	tall: number?,
	behind: boolean?,
	line: boolean?,
	radius: number,
	edge: number,
	fill: { [string]: { Color3 } },
	turn: { [string]: number },
	alpha: number,
	rim: { [string]: { Color3 } },
	band: number,
	bandColor: Color3,
	bandAlpha: number?,
	iconAt: { [string]: number },
	wordAt: number,
	word: number,
}
local TILES: { [string]: Tile } = {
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
	-- B25 with compact STORE / CARS / TUNE text directly on the gradient.
	painted_text = {
		side = 42,
		gap = 4,
		compact = true,
		upright = true,
		iconScale = 0.78,
		ink = Color3.new(1, 1, 1),
		iconInk = Color3.new(1, 1, 1),
		radius = 11,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(252, 147, 30), Color3.fromRGB(186, 65, 134) },
			garage = { Color3.fromRGB(223, 96, 85), Color3.fromRGB(122, 92, 255) },
			customize = { Color3.fromRGB(232, 82, 152), Color3.fromRGB(32, 127, 229) },
		},
		turn = { store = 45, garage = 45, customize = 45 },
		alpha = 0,
		rim = {
			store = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
			garage = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.39, garage = 0.40, customize = 0.40 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- B25 with compact STORE / CARS / TUNE text on a sleek dark smoky foot band.
	painted_foot = {
		side = 42,
		gap = 4,
		compact = true,
		upright = true,
		iconScale = 0.72,
		ink = Color3.fromRGB(250, 240, 228),
		iconInk = Color3.new(1, 1, 1),
		radius = 11,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(252, 147, 30), Color3.fromRGB(186, 65, 134) },
			garage = { Color3.fromRGB(223, 96, 85), Color3.fromRGB(122, 92, 255) },
			customize = { Color3.fromRGB(232, 82, 152), Color3.fromRGB(32, 127, 229) },
		},
		turn = { store = 45, garage = 45, customize = 45 },
		alpha = 0,
		rim = {
			store = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
			garage = { Color3.new(1, 1, 1), Color3.new(1, 1, 1) },
		},
		band = 13,
		bandColor = Color3.fromRGB(20, 15, 28),
		bandAlpha = 0.22,
		iconAt = { store = 0.36, garage = 0.37, customize = 0.37 },
		wordAt = 0.84,
		word = 8.5,
	},
	-- B26: the same in the dark glass (borderless per owner 2026-12-07).
	dark = {
		side = 39,
		small = 39,
		gap = 4,
		lone = 1.02,
		ink = Theme.color.text,
		radius = 11,
		edge = 0,
		fill = {
			store = { Theme.color.block, Theme.color.block },
			garage = { Theme.color.block, Theme.color.block },
		},
		turn = { store = 90, garage = 90 },
		alpha = 0.08,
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
	-- 1) Borderless Dark Dusk: clean 42x42 dusk squircles, no border, pure
	-- white icon over crisp STORE / CARS / TUNE, glowing sunset dot on STORE.
	dusk_clean = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		storeDot = true,
		iconScale = 0.78,
		ink = Color3.fromRGB(240, 228, 214),
		iconInk = Color3.new(1, 1, 1),
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(36, 30, 46), Color3.fromRGB(22, 18, 30) },
			garage = { Color3.fromRGB(36, 30, 46), Color3.fromRGB(22, 18, 30) },
			customize = { Color3.fromRGB(36, 30, 46), Color3.fromRGB(22, 18, 30) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.14,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.39, garage = 0.40, customize = 0.40 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- 2) Borderless Smoked Glass: airier translucent glass (0.34 alpha) so the
	-- sunset skyline & sand soften through, zero border.
	dusk_glass = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		storeDot = true,
		iconScale = 0.78,
		ink = Color3.fromRGB(250, 240, 228),
		iconInk = Color3.new(1, 1, 1),
		radius = 11,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(40, 32, 52), Color3.fromRGB(22, 17, 32) },
			garage = { Color3.fromRGB(40, 32, 52), Color3.fromRGB(22, 17, 32) },
			customize = { Color3.fromRGB(40, 32, 52), Color3.fromRGB(22, 17, 32) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.34,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.39, garage = 0.40, customize = 0.40 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- 3) Borderless Deep Matte: near-solid obsidian dusk (matches Roblox's top
	-- discs), warm cream icons over sand-gold STORE / CARS / TUNE labels.
	dusk_frost = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		storeDot = true,
		iconScale = 0.78,
		ink = Theme.color.gold,
		iconInk = Theme.color.text,
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(24, 20, 30), Color3.fromRGB(16, 13, 21) },
			garage = { Color3.fromRGB(24, 20, 30), Color3.fromRGB(16, 13, 21) },
			customize = { Color3.fromRGB(24, 20, 30), Color3.fromRGB(16, 13, 21) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.06,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.39, garage = 0.40, customize = 0.40 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- 4) Borderless Portrait Tall: slightly taller 42x45 squircle for extra
	-- breathing room between icon and sand-gold label.
	dusk_tall = {
		side = 42,
		tall = 45 / 42,
		gap = 4,
		compact = true,
		upright = true,
		storeDot = true,
		iconScale = 0.76,
		ink = Theme.color.gold,
		iconInk = Color3.new(1, 1, 1),
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(32, 26, 42), Color3.fromRGB(18, 14, 26) },
			garage = { Color3.fromRGB(32, 26, 42), Color3.fromRGB(18, 14, 26) },
			customize = { Color3.fromRGB(32, 26, 42), Color3.fromRGB(18, 14, 26) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.1,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.38, garage = 0.39, customize = 0.39 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- 5) Borderless Store Orange Lead: STORE stands out in sunset orange with
	-- dark ink; CARS and TUNE stay quiet borderless dark dusk.
	dusk_store = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		iconScale = 0.78,
		ink = Color3.fromRGB(240, 228, 214),
		inks = { store = Theme.color.ink },
		iconInk = Color3.new(1, 1, 1),
		iconInks = { store = Theme.color.ink },
		alphas = { store = 0 },
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(255, 148, 72), Color3.fromRGB(235, 96, 42) },
			garage = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
			customize = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
		},
		turn = { store = 45, garage = 90, customize = 90 },
		alpha = 0.14,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.39, garage = 0.40, customize = 0.40 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- 6) Borderless Subtle Store Glow (owner's pick, 2026-12-07; dot removed):
	-- all dark dusk, with STORE gently warmed in dusk-amber while CARS and
	-- TUNE stay cool dusk.
	dusk_tint = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		iconScale = 0.78,
		ink = Color3.fromRGB(234, 222, 208),
		inks = { store = Color3.fromRGB(255, 216, 172) },
		iconInk = Color3.new(1, 1, 1),
		iconInks = { store = Color3.fromRGB(255, 236, 212) },
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(64, 38, 38), Color3.fromRGB(30, 19, 30) },
			garage = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
			customize = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
		},
		turn = { store = 45, garage = 90, customize = 90 },
		alpha = 0.14,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.39, garage = 0.40, customize = 0.40 },
		wordAt = 0.81,
		word = 8.5,
	},
	-- 7) Borderless Bottom Accent Bar: clean borderless dark dusk with a thin
	-- 2 px warm accent strip tucked inside the foot (orange / gold / cream).
	dusk_bar = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		storeDot = true,
		iconScale = 0.75,
		ink = Color3.fromRGB(240, 228, 214),
		iconInk = Color3.new(1, 1, 1),
		barColors = {
			store = Theme.color.accent,
			garage = Theme.color.gold,
			customize = Color3.fromRGB(220, 206, 190),
		},
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
			garage = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
			customize = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.14,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.35, garage = 0.36, customize = 0.36 },
		wordAt = 0.75,
		word = 8.5,
	},
	-- 8) Borderless Soft Pillow-Square: softer 15 px corner radius, smoked dusk
	-- glass, white icon + crisp label + STORE dot.
	dusk_round = {
		side = 42,
		gap = 5,
		compact = true,
		upright = true,
		storeDot = true,
		iconScale = 0.76,
		ink = Color3.fromRGB(242, 232, 218),
		iconInk = Color3.new(1, 1, 1),
		radius = 15,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
			garage = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
			customize = { Color3.fromRGB(34, 28, 44), Color3.fromRGB(20, 16, 28) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.18,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.38, garage = 0.39, customize = 0.39 },
		wordAt = 0.80,
		word = 8.5,
	},
	-- 9) Borderless Horizontal Pills: sleek 82x32 compact wide pills (icon on
	-- left, STORE / CARS / TUNE on right) — super clean & tons of NATL clearance.
	dusk_pill = {
		side = 42,
		wide = 82 / 42,
		tall = 32 / 42,
		gap = 5,
		compact = true,
		upright = true,
		storeDot = true,
		ink = Color3.fromRGB(245, 235, 224),
		iconInk = Color3.new(1, 1, 1),
		radius = 10,
		edge = 0,
		fill = {
			store = { Color3.fromRGB(36, 30, 46), Color3.fromRGB(22, 18, 30) },
			garage = { Color3.fromRGB(36, 30, 46), Color3.fromRGB(22, 18, 30) },
			customize = { Color3.fromRGB(36, 30, 46), Color3.fromRGB(22, 18, 30) },
		},
		turn = { store = 90, garage = 90, customize = 90 },
		alpha = 0.14,
		rim = {
			store = { Theme.color.line, Theme.color.line },
			garage = { Theme.color.line, Theme.color.line },
		},
		band = 0,
		bandColor = Color3.new(),
		iconAt = { store = 0.5, garage = 0.5, customize = 0.5 },
		wordAt = 0.5,
		word = 11,
	},
}

-- The picked tiles (dusk_tint) as the left menu's other shapes.
local function from(change: (t: Tile) -> ()): Tile
	local t = table.clone(TILES.dusk_tint)
	change(t)
	return t
end
-- Apart, no words. Three in a line end where NATL starts (124 px).
TILES.dusk_icons = from(function(t: Tile)
	t.compact = nil
	t.side, t.small, t.gap, t.lone = 38, 38, 5, 1.04
end)
TILES.dusk_circle = from(function(t: Tile)
	t.compact = nil
	t.side, t.small, t.gap, t.lone, t.radius = 42, 42, 4, 1, 21
end)
-- Cells of one panel (PANEL), which is their only ground.
TILES.dusk_block = from(function(t: Tile)
	t.side, t.gap, t.alpha = 45, 0, 1
end)
TILES.dusk_mini = from(function(t: Tile)
	t.compact = nil
	t.side, t.small, t.gap, t.lone, t.alpha = 41, 41, 0, 1, 1
end)
TILES.dusk_rail = from(function(t: Tile)
	t.side, t.gap, t.alpha = 41, 0, 1
end)
TILES.dusk_small = from(function(t: Tile)
	t.side, t.gap, t.radius, t.word = 37, 4, 9, 8
end)
TILES.dusk_big = from(function(t: Tile)
	t.side, t.gap, t.radius, t.word = 49, 6, 12, 10
end)
-- The icon before the word.
TILES.dusk_wide = from(function(t: Tile)
	t.wide, t.tall, t.gap, t.word = 80 / 42, 34 / 42, 5, 13
end)
-- Those with the word first and the icon large and faint at the far end.
TILES.dusk_behind = from(function(t: Tile)
	t.wide, t.tall, t.gap, t.word, t.behind = 80 / 42, 34 / 42, 5, 15, true
end)
-- The three under STORE's bar (STORE_BAR).
TILES.dusk_under = from(function(t: Tile)
	t.side, t.tall, t.gap, t.word = 52, 41 / 52, 5, 11
end)
-- STORE as wide as the three under it: its height, its word, its icon over a
-- wide tile's.
local STORE_BAR = { tall = 34, word = 16, icon = 1.1 }
local PANEL = { radius = 13, alpha = 0.14, line = 0.55, inset = 9, fill = { Color3.fromRGB(38, 30, 46), Color3.fromRGB(20, 16, 28) } }

-- The left menu's shapes. `kind`: the tile drawn (none: the look's own);
-- `across`: how many stand side by side before the next row; `down`: filled
-- down its two columns instead; `panel`: cells of one block; `rowExit`: EXIT
-- stays a disc on the row (four down would stand over NATL).
--   LINE: line        the column as it was
--         line_icons  it without words, ending where NATL starts
--         rail        it as one bar
--         across      a line lying down, EXIT in it
--         strip       that as one bar
--   GRID: grid        two by two
--         side        the line on foot; the car's two stand up beside it
--         small, big  the grid's size
--         wide        the icon before the word, the two in the middle
--         bigicon     the word, then the icon large and faint, cut off
--         storetop    STORE as a bar over the other three (`bar`)
--         icons       the grid without words
--         round       that as circles
--         block, mini the grid as one panel, with words and without
local SHAPE_ATTRIBUTE = "TopMenu"
local SHAPE_DEFAULT = "line" -- the owner's pick, 2026-12-08
type Shape = { kind: TileKind?, across: number, down: boolean?, panel: boolean?, rowExit: boolean?, bar: boolean? }
local SHAPES: { [string]: Shape } = {
	line = { across = 1, rowExit = true },
	line_icons = { kind = "dusk_icons", across = 1, rowExit = true },
	rail = { kind = "dusk_rail", across = 1, panel = true, rowExit = true },
	across = { across = 4 },
	strip = { kind = "dusk_block", across = 4, panel = true },
	grid = { across = 2 },
	side = { across = 2, down = true },
	small = { kind = "dusk_small", across = 2 },
	big = { kind = "dusk_big", across = 2 },
	wide = { kind = "dusk_wide", across = 2 },
	bigicon = { kind = "dusk_behind", across = 2 },
	storetop = { kind = "dusk_under", across = 3, bar = true },
	block = { kind = "dusk_block", across = 2, panel = true },
	icons = { kind = "dusk_icons", across = 2 },
	mini = { kind = "dusk_mini", across = 2, panel = true },
	round = { kind = "dusk_circle", across = 2 },
}
-- Over any of them: the tiles see-through, and STORE as dark as the rest.
local GLASS_ATTRIBUTE, GLASS_ALPHA = "TileGlass", 0.42
local PLAIN_ATTRIBUTE = "StorePlain"

-- Livelier (the owner, 2026-12-08: "i like the way the icons look but they
-- just need to be more lively yet simple ... keeping incons the same"): the
-- dusk tiles' colour, the sunset read across the four (gold, coral, rose,
-- violet), by the attribute `TileLively`. `icon`: the icon in its place's
-- colour; `sky`: every icon filled with one sunset; `fill`: the tile's ground.
--   now     as picked: white icons, STORE a little warm
--   ink     the icon in its colour on the dark tile
--   sunset  one sunset down every icon
--   warm    each tile washed with its colour, as STORE is
--   rise    the colour coming up from the tile's foot
--   bright  the tile all colour
-- And the two picked from the concept page the same day, buttons with a lip
-- that go down under a finger (TileRaised):
--   fade    each from its colour to the next, gold to blue across the four
--   raised  one colour each
local LIVELY_ATTRIBUTE = "TileLively"
local LIVELY_DEFAULT = "fade"
local LIVELY_FLAT = { "now", "ink", "sunset", "warm", "rise", "bright" }
local LIVELY_ORDER = { "fade", "raised", table.unpack(LIVELY_FLAT) }
type Lively = { icon: { [string]: Color3 }?, sky: ColorSequence?, fill: { [string]: ColorSequence }?, turn: number?, ink: Color3?, alpha: number?, raised: string? }
local function rising(hex: string): ColorSequence
	local dark = Color3.fromRGB(24, 18, 32)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, dark),
		ColorSequenceKeypoint.new(0.4, dark:Lerp(Color3.fromHex(hex), 0.14)),
		ColorSequenceKeypoint.new(1, dark:Lerp(Color3.fromHex(hex), 0.72)),
	})
end
local function pair(a: string, b: string): ColorSequence
	return ColorSequence.new(Color3.fromHex(a), Color3.fromHex(b))
end
local LIVELY: { [string]: Lively } = {
	now = {},
	fade = { raised = "fade" },
	raised = { raised = "raised" },
	ink = {
		icon = { store = Color3.fromHex("#FFC655"), garage = Color3.fromHex("#FF8A5C"), customize = Color3.fromHex("#F27BB0"), exit = Color3.fromHex("#B59BFF"), dealer = Color3.fromHex("#FFC655") },
	},
	sunset = {
		sky = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#FFE08C")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#FF9A4E")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#EE5490")),
		}),
	},
	warm = {
		fill = { store = pair("#7A4E22", "#2E1E22"), garage = pair("#7A3626", "#2E1822"), customize = pair("#6C2A4E", "#2A1628"), exit = pair("#473478", "#1E1832"), dealer = pair("#7A4E22", "#2E1E22") },
		turn = 45,
	},
	rise = {
		fill = { store = rising("#FFB13C"), garage = rising("#FF6E42"), customize = rising("#E8508E"), exit = rising("#8A66F5"), dealer = rising("#FFB13C") },
		turn = 90,
	},
	bright = {
		fill = { store = pair("#FFB93F", "#F58A24"), garage = pair("#FF8450", "#E9553A"), customize = pair("#EE6BA3", "#C93F80"), exit = pair("#9C7BFA", "#6B4BD6"), dealer = pair("#FFB93F", "#F58A24") },
		turn = 90,
		ink = Color3.new(1, 1, 1),
		alpha = 0.04,
	},
}
-- The flat looks in colours the owner chose (TilePaint); "now" and "sunset"
-- have none of their own.
local LIVELY_OWN: { [string]: (c: Color3) -> ColorSequence } = {
	warm = function(c: Color3): ColorSequence
		local dark = Color3.fromRGB(24, 18, 32)
		return ColorSequence.new(dark:Lerp(c, 0.45), dark:Lerp(c, 0.1))
	end,
	rise = function(c: Color3): ColorSequence
		return rising(c:ToHex())
	end,
	bright = function(c: Color3): ColorSequence
		return ColorSequence.new(c:Lerp(Color3.new(1, 1, 1), 0.12), c:Lerp(Color3.new(), 0.14))
	end,
}
-- The left menu moved off its place, px, a Vector2, and its size, percent: the
-- owner's picks, 2026-12-08.
local NUDGE_ATTRIBUTE, NUDGE_DEFAULT = "TileNudge", Vector2.new(-6, 0)
-- A desktop's tiles in the screen's own terms (the owner, 2026-12-17: "make
-- sure they are dynamically sized and not too small, also spacing let me
-- move them and tell u where to put again in dynamic terms, same with
-- sizing"). `share`: a tile's side of the screen's height, never under
-- `least` px (52 at a 720 window, 78 at 1080; they were 52 px at any size).
-- The LocalPlayer's `PcTileShare` (a side's share of the height, `small` to
-- `big`), `PcTileGap` (the gap's share of a side) and `PcTileAt` (the first
-- face's top left as shares of the screen's width and height) take their
-- place; the MOVE TILES chip beside the column sets them with buttons and
-- reads them out (`step`, `gapStep`, `moveStep`: one press, as shares).
local PC_SHARE_ATTRIBUTE, PC_GAP_ATTRIBUTE, PC_AT_ATTRIBUTE = "PcTileShare", "PcTileGap", "PcTileAt"
local PC_TILE = { share = 0.072, least = 52, small = 0.04, big = 0.16, step = 0.004, gapStep = 0.02, moveStep = 0.005 }
local SIZE_ATTRIBUTE, SIZE = "TileSize", { least = 80, most = 150, default = 90 }
-- When the icons move (TileMoves), by the attribute `TileMotion`.
--   still  never
--   tap    under a finger; TUNE and EXIT as they come up in the car
--   alive  that, and one at a time every few seconds on foot or parked
local MOTION_ATTRIBUTE = "TileMotion"
local MOTION_DEFAULT = "tap"
local MOTION_ORDER = { "still", "tap", "alive" }
local ALIVE_EVERY = 3.5 -- s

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
local SCHEME_KINDS: { [string]: boolean } = {
	painted = true,
	painted_text = true,
	painted_foot = true,
	dark = true,
	disc = true,
}
local PAINTED_SCHEME_KINDS: { [string]: boolean } = {
	painted = true,
	painted_text = true,
	painted_foot = true,
}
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
-- `tile`: a tile of the left menu, placed in turn among those up (paint).
type Button = { spec: Spec, b: GuiButton, tone: (on: boolean, off: boolean, lift: boolean) -> (), width: number, hover: boolean?, aside: boolean?, onScreen: boolean?, icon: ImageLabel?, tile: boolean? }
local buttons: { Button } = {}
-- The gaps between groups: each shows while the group after it has a button up.
local gaps: { { frame: Frame, before: Group } } = {}
local gear: TextButton? = nil
local clearBack: TextButton? = nil
-- The left column (a tile look's places).
local column: Frame? = nil
-- The column's first face's top left, px, and a signal when it is placed.
local columnAt = Vector2.zero
local columnMoved = Instance.new("BindableEvent")
-- A one-piece shape's panel, its cell's side and the lines between its
-- cells (`at`: how many cells stand before the line).
local panel: { frame: Frame, cell: number, lines: { { frame: Frame, at: number, across: boolean } } }? = nil
-- STORE's place beside the cash (a `wallet` look) and what it measures there.
local wallet: Frame? = nil
local walletWidth = 0
local shown = true -- no garage view up
local driving = false
-- In the kit car (setKit): our own driving tabs are off, DRIVE stays.
local inKit = false
local openPage: string? = nil -- the menu page showing, or nil
local busy = false -- a confirm sheet is up over the menu
local ch = MAX_H -- the content's height: the pill's
local h = MAX_H -- the tab's

-- Where the row rests (fit), so it can come back down to it.
local rest = UDim2.new()
-- Fires when the row takes a new place (Roblox's top bar settles on a
-- phone after a screen may already be up: the car menu opens on its own at
-- the start and drew MY CARS under Roblox's button, the owner, 2026-12-16).
local placed = Instance.new("BindableEvent")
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
	if spec.id == "drive" then
		return actions ~= nil and actions.drive ~= nil and (driving or inKit)
	end
	-- TUNE in any car: ours, or the kit car that wears ours (HAJWALA, the
	-- starting drive; it is not `driving`, so TUNE stayed down there and
	-- DEALERSHIP kept its tile; the owner, 2026-12-17: "why dpes the
	-- dealership button replace the tune button while in car? it
	-- shouldnt"). The garage parks the car of ours it wears.
	if spec.id == "customize" then
		return driving or inKit
	end
	-- DEALERSHIP: in the left menu only (a row look has no tile for it), and
	-- off a phone's while TUNE is up: four would stand over NATL there (three
	-- tiles end where NATL starts), so TUNE takes its place in the car. A
	-- desktop has the room for all four.
	if spec.id == "dealer" then
		return actions ~= nil and actions.dealer ~= nil and TopBar.look().tiles ~= nil and not ((driving or inKit) and Kit.isTouch())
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

function TopBar.look(): Look
	return LOOKS[lookIndex()]
end

local function shapeId(): string
	local id = player:GetAttribute(SHAPE_ATTRIBUTE)
	return if type(id) == "string" and SHAPES[id] then id else SHAPE_DEFAULT
end

-- An attribute's id from its list, or the default.
local function choice(attribute: string, order: { string }, default: string): string
	local id = player:GetAttribute(attribute)
	return if type(id) == "string" and table.find(order, id) then id else default
end

-- The dusk tiles' look in use, in the owner's colours if any are set.
local function livelyNow(): Lively
	local id = choice(LIVELY_ATTRIBUTE, LIVELY_ORDER, LIVELY_DEFAULT)
	local made = LIVELY_OWN[id]
	if not TilePaint.changed() or not (made or id == "ink") then
		return LIVELY[id]
	end
	local own = table.clone(LIVELY[id])
	local icon: { [string]: Color3 }, fill: { [string]: ColorSequence } = {}, {}
	for _, place in TilePaint.IDS do
		local c = TilePaint.main(place)
		icon[place] = c:Lerp(Color3.new(1, 1, 1), 0.2)
		if made then
			fill[place] = made(c)
		end
	end
	if made then
		own.fill = fill
	else
		own.icon = icon
	end
	return own
end

local function motionId(): string
	return choice(MOTION_ATTRIBUTE, MOTION_ORDER, MOTION_DEFAULT)
end

local function exitIconId(): string
	local id = player:GetAttribute(EXIT_ATTRIBUTE)
	return if type(id) == "string" and table.find(EXIT_ORDER, id) then id else EXIT_DEFAULT
end

-- The kind of tile the left menu stands as now, or nil: a tile look's (on a
-- phone or, since 2026-12-16, a desktop).
local function tileKind(): TileKind?
	local own = TopBar.look().tiles
	if not own then
		return nil
	end
	local kind: TileKind? = SHAPES[shapeId()].kind
	if kind then
		return kind
	end
	return own :: TileKind
end

-- Whether EXIT stands in the left menu, not on the row.
local function exitInMenu(): boolean
	return tileKind() ~= nil and not SHAPES[shapeId()].rowExit
end

-- Whether a button stands in the left menu (when there is one): a place, but
-- STORE beside the cash in a `wallet` look; EXIT where the shape has it.
local function inColumn(spec: Spec): boolean
	if spec.group == "place" then
		return not (spec.id == "store" and TopBar.look().wallet == true)
	end
	return spec.group == "exit" and exitInMenu()
end

-- How many tiles the left menu has up now.
local function columnCount(): number
	local n = 0
	for _, spec in SPECS do
		if inColumn(spec) and up(spec) then
			n += 1
		end
	end
	return n
end

-- The column and the row, from 0, of the left menu's tile `slot` (from 0).
local function cellAt(slot: number): (number, number)
	local shape = SHAPES[shapeId()]
	if shape.down then
		return slot // 2, slot % 2
	elseif shape.bar then
		return math.max(slot - 1, 0), math.min(slot, 1)
	end
	return slot % shape.across, slot // shape.across
end

-- How many columns and rows the left menu's tiles take now.
local function menuSize(): (number, number)
	local n = columnCount()
	local cols, rows = 0, 0
	for slot = 0, n - 1 do
		local c, r = cellAt(slot)
		cols, rows = math.max(cols, c + 1), math.max(rows, r + 1)
	end
	return cols, rows
end

-- A desktop drawing a tile look: the phone's tiles and discs, bigger (DESK).
local function deskTiles(): boolean
	return not Kit.isTouch() and TopBar.look().tiles ~= nil
end

-- Between two buttons on the row, px.
local function gapNow(): number
	return if deskTiles() then DESK.gap else GAP
end

-- A disc's side, px: a phone's a share of its tab, a desktop's of the pill.
local function discSide(): number
	return if deskTiles() then math.floor(ch * DESK.disc + 0.5) else math.floor(h * GROUPED.disc + 0.5)
end

-- Whether this kind stands as small squares, the icon alone (TILE.small).
local function smallTiles(kind: TileKind): boolean
	local t = TILES[kind]
	return t.wide == nil and t.compact ~= true and player:GetAttribute(WORDS_ATTRIBUTE) ~= true
end

-- The left menu's size, percent.
local function sizeNow(): number
	local size = player:GetAttribute(SIZE_ATTRIBUTE)
	return if type(size) == "number" then math.clamp(size, SIZE.least, SIZE.most) else SIZE.default
end

-- The screen's size, px.
local function screenSize(): Vector2
	local g = gui
	if g and g.AbsoluteSize.Y > 0 then
		return g.AbsoluteSize
	end
	local cam = workspace.CurrentCamera
	return if cam then cam.ViewportSize else Vector2.new(1280, 720)
end

-- A desktop tile's side, px: a share of the screen's height (PC_TILE; the
-- LocalPlayer's `PcTileShare` where the owner has sized it).
local function deskSide(): number
	local tall = screenSize().Y
	local set = player:GetAttribute(PC_SHARE_ATTRIBUTE)
	if type(set) == "number" then
		return math.clamp(set, PC_TILE.small, PC_TILE.big) * tall
	end
	return math.max(PC_TILE.least, PC_TILE.share * tall)
end

-- A desktop's tiles' size against DESK's: what brings the kind's own side
-- to deskSide (it was 1 at a 44 px pill whatever the window, so the tiles
-- stayed 52 px on a large screen).
local function deskScale(): number
	local kind = tileKind()
	if not kind then
		return ch / TILE.pill * sizeNow() / SIZE.default
	end
	local t = TILES[kind :: TileKind]
	local own = if smallTiles(kind :: TileKind) then t.small or TILE.small else t.side or TILE.side
	return deskSide() / (own * deskPlace().tile)
end

-- What the tiles' numbers are multiplied by.
local function tileScale(): number
	return if deskTiles() then deskScale() * deskPlace().tile else ch / TILE.pill * sizeNow() / 100
end

-- A tile's width, the gap between two and its height, at this pill.
local function tileSizes(kind: TileKind): (number, number, number)
	local k = tileScale()
	local t = TILES[kind]
	local side = (if smallTiles(kind) then t.small or TILE.small else t.side or TILE.side) * k
	local gap = math.floor((t.gap or TILE.gap) * k + 0.5)
	-- A desktop's own gap, where the kind keeps one (a panel's cells meet).
	if deskTiles() and (t.gap or TILE.gap) > 0 then
		local set = player:GetAttribute(PC_GAP_ATTRIBUTE)
		gap = if type(set) == "number" then math.floor(math.clamp(set, 0, 1) * side + 0.5) else math.floor(deskPlace().tileGap * deskScale() + 0.5)
	end
	return math.floor(side * (t.wide or 1) + 0.5), gap, math.floor(side * (t.tall or 1) + 0.5)
end

-- The left menu's tile `slot`: where it stands in the menu and its size, px,
-- the gap round it not in it.
local function tileRect(kind: TileKind, slot: number): (number, number, number, number)
	local width, gap, side = tileSizes(kind)
	local c, r = cellAt(slot)
	if SHAPES[shapeId()].bar then
		local tall = math.floor(STORE_BAR.tall * tileScale() + 0.5)
		if slot == 0 then
			return 0, 0, 3 * width + 2 * gap, tall
		end
		return c * (width + gap), tall + gap, width, side
	end
	return c * (width + gap), r * (side + gap), width, side
end

-- The left menu's width and height now, px.
local function menuSpan(kind: TileKind): (number, number)
	local n = columnCount()
	local across, down = 0, 0
	for slot = 0, n - 1 do
		local x, y, w, t = tileRect(kind, slot)
		across, down = math.max(across, x + w), math.max(down, y + t)
	end
	return across, down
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
local ALONE: { [string]: boolean } = { store = true, cars = true, settings = true }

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
	-- The left menu's tiles up now, in turn, with no hole for one that is down.
	local kind = tileKind()
	if kind then
		local slot = 0
		for _, it in buttons do
			if it.tile and up(it.spec) then
				local left, over = tileRect(kind :: TileKind, slot)
				it.b.Position = UDim2.fromOffset(left, over)
				slot += 1
			end
		end
	end
	for _, gp in gaps do
		gp.frame.Visible = not clear and groupUp(gp.before)
	end
	local pa = panel
	if pa then
		local cols, rows = menuSize()
		pa.frame.Visible = not clear and openPage == nil and not busy
		pa.frame.Size = UDim2.fromOffset(cols * pa.cell, rows * pa.cell)
		for _, l in pa.lines do
			l.frame.Visible = l.at < (if l.across then rows else cols)
		end
	end
	local ge = gear
	if ge then
		ge.Visible = clear
	end
	local ce = clearBack
	if ce then
		ce.Visible = clear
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
	local crop = if sheet == CLEAR_ICONS then 16 else ICON_CROP
	icon.ImageRectSize = Vector2.new(ICON_CELL - 2 * crop, ICON_CELL - 2 * crop)
	icon.ImageRectOffset = Vector2.new(cell * ICON_CELL + crop, crop)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

local function iconOf(parent: GuiObject, spec: Spec, size: number): ImageLabel
	return cellOf(parent, spec.sheet, spec.icon, size)
end

-- One of EXIT's icons.
local function exitIcon(parent: GuiObject, id: string, size: number): ImageLabel
	local icon = Kit.image(parent, "Icon", EXIT_ICONS)
	icon.ImageRectSize = Vector2.new(PLACE_CELL, PLACE_CELL)
	icon.ImageRectOffset = Vector2.new(((table.find(EXIT_ORDER, id) or 1) - 1) * PLACE_CELL, 0)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

-- DRIVE's icon: the owner's pick of DriveChoices.icons.
local function driveIcon(parent: GuiObject, size: number): ImageLabel
	local I = DriveChoices.icons
	local cell = I.pick - 1
	local icon = Kit.image(parent, "Icon", I.sheet)
	icon.ImageRectSize = Vector2.new(I.cell, I.cell)
	icon.ImageRectOffset = Vector2.new((cell % I.across) * I.cell, math.floor(cell / I.across) * I.cell)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

-- A place's own icon, its whole cell.
local function placeIcon(parent: GuiObject, id: string, size: number): ImageLabel
	if id == "exit" then
		return exitIcon(parent, exitIconId(), size)
	end
	local icon = Kit.image(parent, "Icon", PLACE_ICONS)
	icon.ImageRectSize = Vector2.new(PLACE_CELL, PLACE_CELL)
	icon.ImageRectOffset = Vector2.new(PLACES[id].cell * PLACE_CELL, 0)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

-- A page's icon as its button in the row wears it, for the page's title
-- (Chrome.pageTitle): "store", "garage" (MY CARS, the dealership),
-- "settings", "drive". nil for anything else. Drawn to fill `size`.
function TopBar.pageIcon(parent: GuiObject, id: string, size: number): ImageLabel?
	if id == "drive" then
		return driveIcon(parent, size)
	elseif PLACES[id] and id ~= "exit" then
		return placeIcon(parent, id, size)
	end
	for _, spec in SPECS do
		if spec.id == id and spec.sheet == ICONS then
			return cellOf(parent, spec.sheet, spec.icon, size)
		end
	end
	return nil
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
	return total + gapNow() * math.max(n - 1, 0)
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
	local kept = if walletWidth > 0 then walletWidth + WALLET_GAP + gapNow() else 0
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
-- the icon alone.
local function discTab(parent: Frame, spec: Spec, order: number, fn: () -> ()): Button
	local d = discSide()
	local b = Instance.new("ImageButton")
	b.Name = spec.label
	b.LayoutOrder = order
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.BackgroundColor3 = DISC_COLOR
	b.BackgroundTransparency = DISC_ALPHA
	b.Size = UDim2.fromOffset(d, d)
	Kit.corner(b, math.floor(d / 2))
	local size = math.floor(d * (if spec == SETTINGS_SPEC then 0.6 elseif spec.id == "clearui" then 0.58 elseif spec.id == "drive" then DriveChoices.icons.size else 0.54) + 0.5)
	local icon = if spec.id == "exit" then placeIcon(b, "exit", size) elseif spec.id == "drive" then driveIcon(b, size) else iconOf(b, spec, size)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	pressable(b)
	b.Activated:Connect(fn)
	b.Parent = parent
	local function tone(on: boolean, off: boolean, lift: boolean)
		b.BackgroundColor3 = if on then Theme.color.text elseif lift then Theme.color.panelHi else DISC_COLOR
		b.BackgroundTransparency = if off then 0.6 elseif on then 0 else DISC_ALPHA
		icon.ImageColor3 = if on then Theme.color.ink elseif spec.id == "exit" and player:GetAttribute(EXIT_RED_ATTRIBUTE) ~= false then EXIT_RED else Theme.color.text
		icon.ImageTransparency = if off then 0.45 else 0
	end
	local item: Button = { spec = spec, b = b, tone = tone, width = d }
	Hover.watch(b, function(over: boolean)
		item.hover = over
		paint()
	end)
	return item
end

local function moveOnPress(b: GuiButton, id: string, icon: ImageLabel)
	b.InputBegan:Connect(function(io: InputObject)
		if (io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1) and motionId() ~= "still" then
			TileMoves.play(id, icon)
		end
	end)
end

-- A place as a square tile in the left column (TILES): its face inside its
-- outline (a stroke draws outside its frame, so the face is inset by it and
-- the tile keeps its side), the icon over the word. `slot`: its place in the
-- left menu, from 0 (cellAt).
local function tileTab(parent: Frame, spec: Spec, order: number, fn: () -> (), kind: TileKind, slot: number): Button
	local t = TILES[kind]
	local k = tileScale()
	local _, tileGap = tileSizes(kind)
	local left, over, width, side = tileRect(kind, slot)
	local bar = SHAPES[shapeId()].bar == true and slot == 0
	local wordSize = math.max(8, math.floor((if bar then STORE_BAR.word else t.word) * k + 0.5))
	local desk = deskTiles()
	if desk and not bar then
		wordSize = math.floor(deskPlace().word * deskScale() + 0.5)
	end
	local alone = smallTiles(kind)
	-- What a kind does not give the wrench is GARAGE's.
	local paintId = if t.fill[spec.id] and not (spec.id == "store" and player:GetAttribute(PLAIN_ATTRIBUTE) == true) then spec.id else "garage"
	local dusk = string.sub(kind, 1, 5) == "dusk_"
	local lively = if dusk then livelyNow() else LIVELY.now
	if lively ~= LIVELY.now then
		paintId = "garage"
	end
	local edge = t.edge * k
	-- A joined shape's cell has no ground of its own: a coloured one stands
	-- inside it.
	local cell = lively.fill ~= nil and SHAPES[shapeId()].panel == true
	local inset = math.ceil(edge) + (if cell then 3 else 0)
	local round = if kind == "disc" then side / 2 else t.radius * k
	local radius = math.max(math.floor(round + 0.5) - inset, 1)
	local b = Instance.new("TextButton")
	b.Name = spec.label
	b.LayoutOrder = order
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	-- The button is bigger than its tile by the gap, so two meet between.
	local before = math.floor(tileGap / 2)
	local reach = if alone and SHAPES[shapeId()].across == 1 then TILE.reach else 0
	b.Size = UDim2.fromOffset(width + tileGap + reach, side + tileGap)
	b.Position = UDim2.fromOffset(left, over)
	b.ZIndex = 2
	if lively.raised then
		-- Inside its cell where the shape is one joined block.
		local pad = if SHAPES[shapeId()].panel then math.round(3 * k) else 0
		local raised = TileRaised.build(b, {
			id = spec.id,
			look = lively.raised,
			red = spec.id == "exit" and player:GetAttribute(EXIT_RED_ATTRIBUTE) ~= false,
			x = before + pad,
			y = before + pad,
			width = width - 2 * pad,
			side = side - 2 * pad,
			word = if alone then nil else spec.short or spec.label,
			wordSize = wordSize,
			layout = if t.behind then "behind" elseif bar or t.wide then "beside" else "under",
			iconScale = if bar then STORE_BAR.icon else nil,
			round = kind == "dusk_circle",
			glass = player:GetAttribute(GLASS_ATTRIBUTE) == true,
			desk = if desk
				then { icon = math.floor(deskPlace().icon * deskScale() + 0.5), gap = math.floor(deskPlace().wordGap * deskScale() + 0.5) }
				else nil,
		})
		moveOnPress(b, spec.id, raised.icon)
		b.Activated:Connect(fn)
		b.Parent = parent
		local function shade(_on: boolean, off: boolean, _lift: boolean)
			raised.shade(off)
		end
		-- Under a mouse the face rises a little off its lip (TileRaised.hover);
		-- Hover answers a mouse only, so a phone never sees it.
		Hover.watch(b, raised.hover)
		return { spec = spec, b = b, tone = shade, width = 0, aside = true, onScreen = true, icon = raised.icon, tile = true }
	end
	local red = spec.id == "exit" and player:GetAttribute(EXIT_RED_ATTRIBUTE) ~= false
	local baseAlpha = lively.alpha or (if cell then TILES.dusk_tint.alpha else (t.alphas and t.alphas[paintId]) or t.alpha)
	if player:GetAttribute(GLASS_ATTRIBUTE) == true then
		baseAlpha = math.max(baseAlpha, GLASS_ALPHA)
	end
	local face = Kit.frame(b, "Face", Color3.new(1, 1, 1), baseAlpha)
	face.Position = UDim2.fromOffset(before + inset, before + inset)
	face.Size = UDim2.fromOffset(width - 2 * inset, side - 2 * inset)
	Kit.corner(face, radius)
	local scheme = schemeOf(kind)
	local isPaintedScheme = PAINTED_SCHEME_KINDS[kind] == true
	local schemeId = if spec.id == "exit" then "customize" elseif spec.id == "dealer" then "garage" else spec.id
	local fill = if scheme and isPaintedScheme then scheme.fill[schemeId] else t.fill[paintId]
	local paintOn = Instance.new("UIGradient")
	paintOn.Color = ColorSequence.new(fill[1], fill[2])
	paintOn.Rotation = t.turn[paintId] or t.turn.garage
	if lively.fill then
		paintOn.Color = lively.fill[spec.id]
		paintOn.Rotation = lively.turn or 90
	end
	paintOn.Parent = face
	local rim: UIStroke? = nil
	local baseRimAlpha = (t.rimAlphas and t.rimAlphas[paintId]) or t.rimAlpha or 0
	if edge > 0 then
		local st = Kit.stroke(face, Color3.new(1, 1, 1), edge, baseRimAlpha)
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
	local band: { { frame: Frame, alpha: number } } = {}
	if t.band > 0 and not alone then
		local ba = t.bandAlpha or 0
		if ba > 0 then
			-- Translucent band: clip inside a single rounded holder so the
			-- top overlap does not double-darken.
			local bh = math.max(math.floor(t.band * k + 0.5), 10)
			local clip = Kit.frame(face, "FootClip")
			clip.ClipsDescendants = true
			clip.AnchorPoint = Vector2.new(0, 1)
			clip.Position = UDim2.fromScale(0, 1)
			clip.Size = UDim2.new(1, 0, 0, bh)
			local foot = Kit.frame(clip, "Foot", t.bandColor, ba)
			foot.AnchorPoint = Vector2.new(0, 1)
			foot.Position = UDim2.fromScale(0, 1)
			foot.Size = UDim2.new(1, 0, 0, math.max(bh + radius, 2 * radius + 1))
			Kit.corner(foot, radius)
			band = { { frame = foot, alpha = ba } }
		else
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
			band = { { frame = foot, alpha = 0 }, { frame = top, alpha = 0 } }
		end
	end
	-- The line of the place's colour, inside the foot, clear of the corners.
	local footColor = (t.barColors and t.barColors[spec.id]) or (if t.line then FOOT[spec.id] else nil)
	if footColor then
		local f = Kit.frame(face, "Line", footColor, 0)
		f.AnchorPoint = Vector2.new(0.5, 1)
		f.Position = UDim2.new(0.5, 0, 1, -math.floor(3 * k + 0.5))
		f.Size = UDim2.new(1, -math.floor(14 * k + 0.5), 0, GROUPED.foot)
		Kit.corner(f, 1)
		table.insert(band, { frame = f, alpha = 0 })
	end
	local share = PLACES[spec.id].size
	local chosenInk = if dusk then TilePaint.ink(if lively.fill and lively.ink then TilePaint.main(spec.id) else nil) else nil
	local ink = if chosenInk then chosenInk elseif lively.ink then lively.ink else (t.inks and t.inks[paintId]) or t.ink
	local baseIconInk = (t.iconInks and t.iconInks[paintId]) or t.iconInk or ink
	local wide = t.wide ~= nil or bar
	-- A wide tile's icon is a share of its height; a square's, of its side.
	local iconMul = if alone then t.lone or TILE.lone else t.iconScale or 1
	local size = if wide then math.floor(side * TILE.wideIcon * share / 0.6 + 0.5) else math.floor(math.min(width, side) * share * iconMul + 0.5)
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
	icon.ImageColor3 = if scheme then (if isPaintedScheme then scheme.ink else scheme.icon[schemeId]) else baseIconInk
	if red then
		icon.ImageColor3 = if lively.fill then TilePaint.RED else EXIT_RED
	elseif chosenInk then
		icon.ImageColor3 = chosenInk
	elseif lively.icon then
		icon.ImageColor3 = lively.icon[spec.id]
	elseif lively.sky then
		local sky = Instance.new("UIGradient")
		sky.Color = lively.sky
		sky.Rotation = 90
		sky.Parent = icon
	end
	icon.ZIndex = 2
	-- Warm sunset indicator dot in STORE's top-right corner (dusk-gold variants).
	local dotHalo: Frame? = nil
	local dotCore: Frame? = nil
	if t.storeDot and spec.id == "store" then
		local ds = math.max(5, math.floor(5.5 * k + 0.5))
		local hs = ds + 4
		local pad = math.max(3, math.floor(4 * k + 0.5))
		local halo = Kit.frame(face, "DotHalo", Color3.fromRGB(255, 146, 72), 0.55)
		halo.AnchorPoint = Vector2.new(1, 0)
		halo.Position = UDim2.new(1, -(pad - 2), 0, pad - 2)
		halo.Size = UDim2.fromOffset(hs, hs)
		halo.ZIndex = 3
		Kit.corner(halo, math.ceil(hs / 2))
		local core = Kit.frame(face, "Dot", Color3.fromRGB(255, 174, 96), 0)
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.Position = UDim2.fromScale(0.5, 0.5)
		core.Size = UDim2.fromOffset(ds, ds)
		core.ZIndex = 4
		Kit.corner(core, math.ceil(ds / 2))
		core.Parent = halo
		dotHalo = halo
		dotCore = core
	end
	local label: TextLabel? = nil
	if t.word > 0 and not alone then
		local wordText = if t.compact and spec.short then spec.short else spec.label
		local style = if t.upright then Theme.type.small else Theme.type.label
		local wordInk = if scheme and isPaintedScheme and t.band == 0 then scheme.ink else ink
		local l = Make.text(face, "Label", wordText, style, wordInk)
		l.TextSize = wordSize
		l.TextTruncate = Enum.TextTruncate.None
		l.ZIndex = 2
		if dusk and t.behind then
			-- A flat tile cuts nothing off, so its large icon stands inside it.
			local big = math.floor(side * 0.86 + 0.5)
			icon.Size = UDim2.fromOffset(big, big)
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.new(1, -math.floor(side * 0.52 + 0.5), 0.5, 0)
			local x = math.floor(side * 0.22 + 0.5)
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.AnchorPoint = Vector2.new(0, 0.5)
			l.Size = UDim2.new(1, -x, 0, l.TextSize + 4)
			l.Position = UDim2.new(0, x, 0.5, 0)
			l.ZIndex = 3
		elseif dusk and wide then
			TileRaised.pair(face, icon, l, size, side * 0.12, math.floor(side / 2 + 0.5) - inset)
		elseif wide then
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
	moveOnPress(b, spec.id, icon)
	b.Activated:Connect(fn)
	b.Parent = parent
	-- A tile is up only with nothing over the game, so it is never lit; it
	-- shades with the row (a sheet coming up).
	local function tone(_on: boolean, off: boolean, _lift: boolean)
		face.BackgroundTransparency = if off then math.max(0.5, baseAlpha) else baseAlpha
		if rim then
			rim.Transparency = if off then 0.6 else baseRimAlpha
		end
		for _, item in band do
			item.frame.BackgroundTransparency = if off then math.max(item.alpha, 0.55) else item.alpha
		end
		icon.ImageTransparency = if dusk and t.behind then (if off then 0.75 else 0.5) elseif off then 0.45 else 0
		if dotHalo then
			dotHalo.BackgroundTransparency = if off then 0.8 else 0.55
		end
		if dotCore then
			dotCore.BackgroundTransparency = if off then 0.6 else 0
		end
		if label then
			label.TextTransparency = if off then 0.45 else 0
		end
	end
	return { spec = spec, b = b, tone = tone, width = 0, aside = true, onScreen = true, icon = icon, tile = true }
end

-- A small round graphite button: the gear (CLEAR UI's way back).
local function smallDisc(parent: Frame, name: string, order: number, fn: () -> ()): TextButton
	-- A desktop's the row's discs' size, so the bar keeps one height.
	local d = if deskTiles() then discSide() else math.floor(ch * 0.84)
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
	panel = nil
	walletWidth = 0
	local fns: { [string]: () -> () } = {
		store = a.store,
		garage = a.garage,
		customize = a.customize,
		settings = a.settings,
		clearui = function()
			ClearUi.set(not ClearUi.on())
		end,
		exit = a.exit,
		view = a.view,
		style = a.style,
		drive = a.drive or function() end,
		dealer = a.dealer or function() end,
	}
	local look = TopBar.look()
	local tiles = tileKind()
	local k = tileScale()
	if col and tiles and SHAPES[shapeId()].panel then
		local cell = tileSizes(tiles :: TileKind)
		local inset = math.floor(PANEL.inset * k + 0.5)
		local f = Kit.frame(col, "Panel", Color3.new(1, 1, 1), if player:GetAttribute(GLASS_ATTRIBUTE) == true then GLASS_ALPHA else PANEL.alpha)
		Kit.corner(f, math.floor(PANEL.radius * k + 0.5))
		Kit.gradient(f, PANEL.fill[1], PANEL.fill[2])
		local pa = { frame = f, cell = cell, lines = {} :: { { frame: Frame, at: number, across: boolean } } }
		for at = 1, 3 do
			for _, across in { true, false } do
				local l = Kit.frame(f, "Line", Theme.color.line, PANEL.line)
				l.Position = if across then UDim2.fromOffset(inset, at * cell) else UDim2.fromOffset(at * cell, inset)
				l.Size = if across then UDim2.new(1, -2 * inset, 0, 1) else UDim2.new(0, 1, 1, -2 * inset)
				table.insert(pa.lines, { frame = l, at = at, across = across })
			end
		end
		panel = pa
	end
	local slots = 0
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
		elseif tiles ~= nil and col and inColumn(spec) then
			-- The tiles up now stand in turn; one that comes and goes (TUNE,
			-- DEALERSHIP) takes its place when it is up (paint).
			item = tileTab(col, spec, i, fns[spec.id], tiles :: TileKind, slots)
			if up(spec) then
				slots += 1
			end
		elseif spec.id == "drive" and not look.discs then
			-- Its word where the row has no discs.
			item = slantTab(r, spec, order, fns[spec.id], true, look)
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
			local whole = if deskTiles() then DESK.groupGap else math.floor(ch * GROUPED.groupGap + 0.5)
			f.Size = UDim2.fromOffset(math.max(whole - gapNow(), 0), 1)
			table.insert(gaps, { frame = f, before = group })
		end
		-- With the places in the column the tools come first: no gap before them.
		if not tiles then
			gapBefore("tool")
		end
		if not exitInMenu() then
			gapBefore("exit")
		end
	end
	-- The gear + open-eye restore disc, shown while CLEAR UI is on.
	local ge = smallDisc(r, "Gear", 90, a.settings)
	local gi = iconOf(ge, SETTINGS_SPEC, math.floor(ge.Size.X.Offset * 0.56))
	gi.AnchorPoint = Vector2.new(0.5, 0.5)
	gi.Position = UDim2.fromScale(0.5, 0.5)
	gear = ge
	local ce = smallDisc(r, "RestoreUi", 91, function()
		ClearUi.set(false)
	end)
	local ci = cellOf(ce, CLEAR_ICONS, 1, math.floor(ce.Size.X.Offset * 0.58))
	ci.AnchorPoint = Vector2.new(0.5, 0.5)
	ci.Position = UDim2.fromScale(0.5, 0.5)
	clearBack = ce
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

-- The left menu on its place: under Roblox's own round button at the
-- screen's near edge, moved by what the owner has nudged it, never off the
-- screen.
local function placeColumn()
	local g, col = gui, column
	if not g or not col then
		return
	end
	local bar = GuiService.TopbarInset
	local kind = tileKind()
	local x, y = CHIP.x + TILE.right, bar.Min.Y + bar.Height + CHIP.drop + (if kind then TILE.down else 0)
	local half = 0
	if kind and deskTiles() then
		-- A desktop: the first column's left edge on Roblox's logo button's,
		-- or its middle on the button's (deskPlace), the first face `under`
		-- below that button's foot, all from the inset as it is now (fit and
		-- a resize call this again), in whole pixels. A phone's nudge is not
		-- taken: it moved a phone's column off its middle.
		local width, between = tileSizes(kind :: TileKind)
		half = math.floor(between / 2)
		local _, down = menuSpan(kind :: TileKind)
		local screen = g.AbsoluteSize
		local foot = bar.Min.Y + math.floor(bar.Height * PILL_TOP + 0.5) + ch
		local place = deskPlace()
		x = math.max(if place.left == "edge" then DESK.menuLeft else math.round(DESK.menuLeft + ch / 2 - width / 2), 0)
		-- On a short window it rises before it runs off the foot.
		y = math.clamp(foot + math.round(place.under * deskScale()), 0, math.max(screen.Y - down, 0))
		-- Where the owner has put it: the first face's top left as shares
		-- of the screen (`PcTileAt`), kept on the screen.
		local at = player:GetAttribute(PC_AT_ATTRIBUTE)
		if typeof(at) == "Vector2" then
			local across = menuSpan(kind :: TileKind)
			x = math.clamp(math.round(at.X * screen.X), 0, math.max(screen.X - across, 0))
			y = math.clamp(math.round(at.Y * screen.Y), 0, math.max(screen.Y - down, 0))
		end
	elseif kind then
		local _, between = tileSizes(kind :: TileKind)
		half = math.floor(between / 2)
		local set = player:GetAttribute(NUDGE_ATTRIBUTE)
		local by = if typeof(set) == "Vector2" then set else NUDGE_DEFAULT
		local across, down = menuSpan(kind :: TileKind)
		local screen = g.AbsoluteSize
		x = math.clamp(x + by.X, 0, math.max(screen.X - across - between, 0))
		y = math.clamp(y + by.Y, 0, math.max(screen.Y - down - between, 0))
	end
	col.Position = UDim2.fromOffset(x - half, y - half)
	columnAt = Vector2.new(x, y)
	columnMoved:Fire()
end

-- The MOVE TILES chip beside a desktop's column (in Studio, and in the game
-- for its owner): while it is on, a pad of buttons moves the column, sizes
-- the tiles and sets the gap (the owner, 2026-12-17: "put the vary as
-- physical buttons i can adjust in game and let u know"), the column can be
-- dragged too, and a line reads the place, the size and the gap in the
-- screen's own terms, as the three attributes hold them (PC_TILE). RESET
-- clears the three.
local function tileMover(g: ScreenGui)
	local on = false
	local pad: { { b: TextButton, x: number, y: number } } = {}
	local function chipOf(name: string, text: string, w: number, x: number, y: number, fn: () -> ()): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.BackgroundColor3 = Theme.color.block
		b.TextColor3 = Theme.color.text
		b.FontFace = Theme.type.label.font
		b.TextSize = 13
		b.Text = text
		b.Size = UDim2.fromOffset(w, 30)
		b.ZIndex = 60
		b.Parent = g
		Make.corner(b, 6)
		b.Activated:Connect(fn)
		table.insert(pad, { b = b, x = x, y = y })
		return b
	end
	local function numbers(): (number, number, number, number)
		local kind = tileKind()
		if not kind then
			return 0, 0, 0, 0
		end
		local _, gap, side = tileSizes(kind :: TileKind)
		local across, down = menuSpan(kind :: TileKind)
		return side, gap, across, down
	end
	-- The place held as it is before anything else changes.
	local function hold(): Vector2
		local at = player:GetAttribute(PC_AT_ATTRIBUTE)
		if typeof(at) == "Vector2" then
			return at
		end
		local screen = screenSize()
		local now = Vector2.new(columnAt.X / screen.X, columnAt.Y / screen.Y)
		player:SetAttribute(PC_AT_ATTRIBUTE, now)
		return now
	end
	local function move(dx: number, dy: number)
		local at = hold()
		player:SetAttribute(PC_AT_ATTRIBUTE, Vector2.new(math.clamp(at.X + dx * PC_TILE.moveStep, 0, 1), math.clamp(at.Y + dy * PC_TILE.moveStep, 0, 1)))
	end
	local function size(way: number)
		local side = numbers()
		if side > 0 then
			hold()
			local now = math.floor(side / screenSize().Y / PC_TILE.step + 0.5) * PC_TILE.step
			player:SetAttribute(PC_SHARE_ATTRIBUTE, math.clamp(now + way * PC_TILE.step, PC_TILE.small, PC_TILE.big))
		end
	end
	local function space(way: number)
		local side, gap = numbers()
		if side > 0 then
			hold()
			local now = math.floor(gap / side / PC_TILE.gapStep + 0.5) * PC_TILE.gapStep
			player:SetAttribute(PC_GAP_ATTRIBUTE, math.clamp(now + way * PC_TILE.gapStep, 0, 1))
		end
	end
	local lay: () -> ()
	local chip = chipOf("MoveTiles", "MOVE TILES", 104, 0, 0, function()
		on = not on
		lay()
	end)
	chipOf("MoveTilesReset", "RESET", 64, 110, 0, function()
		player:SetAttribute(PC_AT_ATTRIBUTE, nil)
		player:SetAttribute(PC_SHARE_ATTRIBUTE, nil)
		player:SetAttribute(PC_GAP_ATTRIBUTE, nil)
	end)
	chipOf("MoveTilesLeft", "LEFT", 64, 0, 36, function()
		move(-1, 0)
	end)
	chipOf("MoveTilesRight", "RIGHT", 64, 70, 36, function()
		move(1, 0)
	end)
	chipOf("MoveTilesUp", "UP", 64, 140, 36, function()
		move(0, -1)
	end)
	chipOf("MoveTilesDown", "DOWN", 64, 210, 36, function()
		move(0, 1)
	end)
	chipOf("MoveTilesSmaller", "SMALLER", 84, 0, 72, function()
		size(-1)
	end)
	chipOf("MoveTilesBigger", "BIGGER", 84, 90, 72, function()
		size(1)
	end)
	chipOf("MoveTilesTighter", "GAP -", 64, 180, 72, function()
		space(-1)
	end)
	chipOf("MoveTilesWider", "GAP +", 64, 250, 72, function()
		space(1)
	end)
	local read = Make.text(g, "MoveTilesRead", "", Theme.type.label, Theme.color.text)
	read.TextSize = 14
	read.TextTruncate = Enum.TextTruncate.None
	read.AutomaticSize = Enum.AutomaticSize.XY
	read.BackgroundColor3 = Theme.color.block
	read.BackgroundTransparency = 0
	read.ZIndex = 60
	Make.pad(read, 6, 10, 6, 10)
	Make.corner(read, 6)
	local grab = Instance.new("TextButton")
	grab.Name = "MoveTilesGrab"
	grab.Text = ""
	grab.AutoButtonColor = false
	grab.BackgroundColor3 = Theme.color.gold
	grab.BackgroundTransparency = 0.85
	grab.ZIndex = 59
	grab.Parent = g
	Make.stroke(grab, Theme.color.gold, 2)

	lay = function()
		local col = column
		local desk = deskTiles() and tileKind() ~= nil and col ~= nil and col.Visible
		for _, it in pad do
			it.b.Visible = desk and (on or it.b == chip)
		end
		read.Visible = desk and on
		grab.Visible = desk and on
		if not desk then
			return
		end
		local side, gap, across, down = numbers()
		local screen = screenSize()
		-- Beside the column, kept on the screen.
		local x = math.min(columnAt.X + across + 14, screen.X - 320)
		local y = math.min(columnAt.Y, screen.Y - 210)
		for _, it in pad do
			it.b.Position = UDim2.fromOffset(x + it.x, y + it.y)
		end
		chip.Text = if on then "DONE" else "MOVE TILES"
		read.Position = UDim2.fromOffset(x, y + 108)
		grab.Position = UDim2.fromOffset(columnAt.X, columnAt.Y)
		grab.Size = UDim2.fromOffset(across, down)
		read.Text = string.format(
			"LEFT %.1f%% of width\nTOP %.1f%% of height\nSIZE %.1f%% of height (%d px)\nGAP %.0f%% of a tile",
			columnAt.X / screen.X * 100,
			columnAt.Y / screen.Y * 100,
			side / screen.Y * 100,
			side,
			if side > 0 then gap / side * 100 else 0
		)
	end
	local dragFrom: Vector2? = nil
	local atFrom = Vector2.zero
	grab.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragFrom = Vector2.new(input.Position.X, input.Position.Y)
			atFrom = columnAt
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragFrom = nil
		end
	end)
	UserInputService.InputChanged:Connect(function(input: InputObject)
		local from = dragFrom
		if from and on and input.UserInputType == Enum.UserInputType.MouseMovement then
			local screen = screenSize()
			local to = atFrom + Vector2.new(input.Position.X, input.Position.Y) - from
			player:SetAttribute(PC_AT_ATTRIBUTE, Vector2.new(math.clamp(to.X / screen.X, 0, 1), math.clamp(to.Y / screen.Y, 0, 1)))
		end
	end)
	columnMoved.Event:Connect(lay)
	lay()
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
	elseif deskTiles() then
		-- The pill's height, as a phone's; the discs the pill's own size.
		ch = math.clamp(math.floor(bar.Height * PILL_H + 0.5), MIN_H, MAX_H)
		h = ch
	else
		ch = DESK_TAB_H
		h = ch
	end
	-- The row's middle on the pill's, whatever the tab's height.
	local was = rest
	rest = UDim2.fromOffset(bar.Min.X + 8, bar.Min.Y + math.floor(bar.Height * PILL_TOP + 0.5) + math.clamp(math.floor(bar.Height * PILL_H + 0.5), MIN_H, MAX_H) / 2)
	r.Position = rest
	if rest ~= was then
		placed:Fire()
	end
	r.Size = UDim2.fromOffset(0, h)
	local list = r:FindFirstChildOfClass("UIListLayout")
	if list then
		list.Padding = UDim.new(0, gapNow())
	end
	placeColumn()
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
	local was = driving
	driving = on
	paint()
	placeColumn()
	if on and not was and motionId() ~= "still" then
		local nth = 0
		for _, it in buttons do
			if it.icon and it.spec.driving then
				TileMoves.arrive(it.spec.id, it.icon, nth)
				nth += 1
			end
		end
	end
	scheduleRefit()
end

-- True while the player sits in a kit car (KitCar): the KIT tab stays on the
-- row though our own drive is off.
function TopBar.setKit(on: boolean)
	if inKit == on then
		return
	end
	inKit = on
	paint()
	-- (TUNE comes and goes with it, and DEALERSHIP on a phone: up().)
	placeColumn()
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
-- Fires after the row takes a new place, so a screen drawn by
-- TopBar.rowLeft can be drawn again.
TopBar.rowPlaced = placed.Event

function TopBar.rowLeft(): number?
	local g = gui
	if not g or not row then
		return nil
	end
	return g.AbsolutePosition.X + rest.X.Offset
end

-- STORE's button as it is drawn now: its AbsolutePosition, its AbsoluteSize
-- and the button; nil while it is not up or stands shaded (a page or a sheet
-- up, CLEAR UI, the garage). The daily case's call (StoreBubble) hangs on it,
-- and one of its looks repaints the tile's own pieces.
function TopBar.storeRect(): (Vector2?, Vector2?, GuiButton?)
	local g = gui
	if not g or not g.Enabled or ClearUi.on() or openPage ~= nil or busy then
		return nil, nil, nil
	end
	for _, it in buttons do
		if it.spec.id == "store" and it.b.Visible then
			return it.b.AbsolutePosition, it.b.AbsoluteSize, it.b
		end
	end
	return nil, nil, nil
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
	-- The left menu: a tile look's places (SHAPES).
	local col = Kit.frame(g, "Column")
	col.AutomaticSize = Enum.AutomaticSize.XY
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
	-- A window drawn to a new size: the column kept on the screen and the row
	-- refitted to where the cash now stands (it is placed in scale). The
	-- inset's own change comes through fit above.
	local sideWas = 0
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		-- A desktop's tiles are a share of the screen: drawn again at a new
		-- size.
		local side = if deskTiles() then math.floor(deskSide() + 0.5) else 0
		if side ~= sideWas then
			sideWas = side
			fit()
			return
		end
		placeColumn()
		scheduleRefit()
	end)
	player:GetAttributeChangedSignal(PC_AT_ATTRIBUTE):Connect(placeColumn)
	player:GetAttributeChangedSignal(PC_SHARE_ATTRIBUTE):Connect(fit)
	player:GetAttributeChangedSignal(PC_GAP_ATTRIBUTE):Connect(fit)
	if RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId) then
		tileMover(g)
	end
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
	local watched = { PC_TILES_ATTRIBUTE, SHAPE_ATTRIBUTE, SIZE_ATTRIBUTE, EXIT_ATTRIBUTE, EXIT_RED_ATTRIBUTE, GLASS_ATTRIBUTE, PLAIN_ATTRIBUTE, LIVELY_ATTRIBUTE, table.unpack(TilePaint.attributes()) }
	player:GetAttributeChangedSignal(NUDGE_ATTRIBUTE):Connect(placeColumn)
	for _, name in watched do
		player:GetAttributeChangedSignal(name):Connect(fit)
	end
	-- "alive": the next tile that is up makes its move.
	task.spawn(function()
		local nth = 0
		while true do
			task.wait(ALIVE_EVERY)
			if motionId() == "alive" and g.Enabled and TileMoves.still() then
				local live: { Button } = {}
				for _, it in buttons do
					if it.icon and it.b.Visible then
						table.insert(live, it)
					end
				end
				if #live > 0 then
					nth = nth % #live + 1
					local it = live[nth]
					TileMoves.play(it.spec.id, it.icon :: ImageLabel)
				end
			end
		end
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
