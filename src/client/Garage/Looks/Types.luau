--!strict
-- What a screen's controller and its layouts (Showcase, Shade)
-- share. Two controllers draw through them: the garage panel (GaragePanel)
-- and the menu (Menu: CARS, PLATES, SETTINGS), so every phone screen is the
-- same frame (ui-flow, 2026-10-12: "string together the entire UI ... stop
-- it from being so choppy and disconnected"). The controller owns every
-- choice and the talk with the server; a layout draws them and hands taps
-- back.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local ItemPicture = require(script.Parent.Parent.Parent:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("ItemPicture"))
local Make = require(script.Parent.Parent.Parent:WaitForChild("UI"):WaitForChild("Make"))

local Types = {}

-- A category: the rail's, the dock's or the word list's. Its icon is a cell
-- of the garage's sheet (Parts.ICONS), or of `sheet` when given (the top
-- bar's, for SETTINGS).
export type TabDef = { id: string, label: string, arabic: string, icon: number, sheet: string? }
-- A sub-tab of the category showing (GarageConfig.views); `star` draws
-- the favourites' star in place of a word (the menu's cars).
export type ViewDef = { id: string, label: string, star: boolean? }

-- How an item is drawn: a palette swatch (a colour), a list row, a row with
-- a banner (sun strips, plates), a car with its photo.
export type Shape = "swatch" | "row" | "wide" | "car"

export type Entry = {
	key: string, -- item id, car id, or plate key ("" = the account's plate)
	slot: string?, -- nil for a car
	name: string,
	price: number,
	rare: boolean,
	shape: Shape,
	draw: (tile: Frame) -> (), -- paints the swatch
	fades: boolean, -- the swatch fades when the car can't show it
	-- A car's photo and its drive word, for the picker's wide card
	-- (Parts.cards; the menu's CARS looks, 2026-10-12).
	image: string?,
	chip: string?,
	-- A car's class as the dealership has it (common to legendary, "pack").
	class: string?,
	-- A car's type as the dealership has it (SEDAN, SUV).
	body: string?,
	-- Its picture the store's way (UI/Components/ItemPicture: a wet swatch,
	-- the part itself), for a layout that shows it in place of `draw`; nil: a
	-- thing with no such picture (a car, a plate, a sun strip).
	picture: ItemPicture.Picture?,
	-- Its rarity (a CaseConfig tier id), for a screen of the overhaul that
	-- marks it (UI/Components/ItemCard); nil: none or work it out from key.
	tier: string?,
	-- Painted cutout car with ground shadow (Make.painted) for car cards.
	paintedCar: Make.Painted?,
	-- Only a pack has it: that pack's name (VIP).
	only: string?,
}

-- The word under an item's name (UI_SYSTEM.md "Shop items").
-- "robux": a price that is not cash (the store's R$ and FREE): drawn as a
-- price, without the cash coin.
export type WordKind = "oncar" | "owned" | "price" | "robux" | "note" | "none"
export type EntryState = {
	chosen: boolean, -- showing on the turntable car now
	disabled: boolean,
	word: string,
	kind: WordKind,
	starred: boolean?, -- its own star lit (a car card's, a wished drop's)
	-- Only a pack has it and you do not: the words that lead to the pack's
	-- showroom (VIP PACK), for a layout with `act.pack`; `word` still says it
	-- for one without.
	pack: string?,
}

-- What the action button does now: BUY the preview, DRIVE THIS car (or
-- the green action `label` names: SPAWN THIS CAR), wait (`label`, faded),
-- or nothing (the item showing is already on the car).
-- "clear": the plain second button (`label`: RESET).
export type Action = "buy" | "drive" | "wait" | "oncar" | "clear" | "none"
export type Foot = {
	name: string,
	rare: boolean,
	action: Action,
	price: number,
	entry: Entry?, -- the item it names, for its swatch
	label: string?, -- the green action's words, when not DRIVE THIS
	-- The action leads to a pack's showroom (its words are `label`), for a
	-- layout that dresses it as the packs' own; the rest draw it as DRIVE.
	pack: boolean?,
}

-- What a screen shows above its items instead of (or before) them: the
-- plate search, the settings' rows. Built again on every fill, as wide as
-- the column; `fills` takes the column's height and hides the items.
export type Form = { root: GuiObject, fills: boolean }
-- `shade`: the column has no panel under it (FRAME), for the form's fades;
-- `scroller`: the layout's up/down control (Parts.scroller), in their place.
-- `height`: the column's height in drawing pixels, where the layout knows
-- it (SHOWROOM), for a form that fills it (the store's shelf sizes its
-- rows to it).
export type FormBuilder = (parent: Frame, width: number, shade: boolean, scroller: string?, height: number?) -> Form

-- The MODS page (Shared.CarMods), for a layout that draws its menu of
-- families and their rows (UI/Components/ModsMenu).
export type Mods = {
	carId: string,
	families: { CarMods.Family },
	family: CarMods.Family?, -- the one open; nil: the menu of them
	choices: () -> CarMods.Choices, -- what the car wears of the kit
	count: (family: CarMods.Family) -> number, -- how many of its parts are changed
	set: (row: CarMods.Row, option: string, shot: string?) -> (),
	open: (id: string?) -> (), -- a family, or the menu again
	car: () -> (Model?, CarLook.Look), -- the car to picture, and its look now
	-- For the looks that go round the car itself (UI/Components/ModsLooks):
	isOn: (card: CarMods.Card) -> boolean,
	wear: (card: CarMods.Card) -> (), -- a ready-made build put on
	reset: (slots: { string }?, shot: string?) -> (), -- these parts back to stock; nil: every part
	shot: (key: string, quiet: boolean?) -> (), -- the camera to a shot (GarageConfig.shots)
	park: (deg: number?) -> (), -- the whole car, standing still (GarageView.park)
	-- Where the car stands: sideways and up from the screen's middle, in
	-- shares of the screen; nil: where the layout has it, turning again.
	-- `near`: the layout's distance times this.
	room: (offset: number?, lift: number?, near: number?) -> (),
	free: (pos: Vector2) -> boolean, -- nothing over the car there (GarageView.free)
	at: (spot: CarMods.Spot) -> Vector2?, -- a part on the screen (GarageView.spot)
	middle: () -> Vector2?,
	facing: () -> number?,
}

export type Actions = {
	tab: (id: string) -> (),
	view: (id: string) -> (),
	entry: (e: Entry) -> (),
	action: () -> (),
	extra: () -> (), -- REV or SHOP PLATES
	leave: () -> (),
	nextLayout: () -> (),
	collapse: () -> (),
	star: (() -> ())?, -- the favourite star tapped
	starEntry: ((e: Entry) -> ())?, -- a card's own star tapped
	pack: ((e: Entry) -> ())?, -- to the showroom of the pack that has it
	customize: (() -> ())?, -- CUSTOMIZE on the picked car (the menu)
	second: (() -> ())?, -- the second action beside the main one (the store's TRY ON)
}

export type Ctx = {
	touch: boolean,
	screen: Vector2,
	-- The place, small over the subject: GARAGE, HAJWALA.
	title: { en: string, ar: string },
	tabs: { TabDef },
	tab: () -> string,
	views: () -> { ViewDef },
	view: () -> string,
	extra: () -> string?, -- "rev", "shop" or nil
	note: () -> string?,
	-- The words in place of items on a sub-tab with nothing to pick yet
	-- (GarageConfig.soon: COMING SOON); nil: its items.
	soon: (() -> string?)?,
	entries: () -> { Entry },
	stateOf: (e: Entry) -> EntryState,
	foot: () -> Foot,
	-- The subject, big under the title: the car's name and its drive chip
	-- ("" for none), a plate, nothing.
	carName: () -> string,
	carDrive: () -> string,
	-- A favourite star beside the subject (the menu's cars); nil: none.
	starred: (() -> boolean?)?,
	-- The form for the tab showing (Form), or nil.
	form: (() -> FormBuilder?)?,
	-- A search over the items (the menu's cars), for a layout with a box.
	search: { get: () -> string, set: (q: string) -> (), has: () -> boolean }?,
	act: Actions,
	-- The MODS page, while it is the one showing.
	mods: (() -> Mods?)?,
	-- The piece that comes off this car, on or off (the garage's DRIFT KIT or
	-- BUMPER switch); slot(): which it is, nil on a car without one.
	comesOff: { slot: () -> ("kit" | "bumper")?, on: () -> boolean, flip: () -> () }?,
	-- An item's press and tap, tracked through UserInputService (a button in
	-- a phone's ScrollingFrame never sees Activated).
	tap: (gui: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?) -> (),
	-- A confirm sheet is open: buttons under it ignore taps.
	busy: () -> boolean,
	-- The cash pill's right edge and foot, in the panel gui's pixels
	-- (Parts.coinAnchor), for a right side to line up under it; nil: none.
	coins: Vector2?,
	-- The phone's top row stays up over the menu with its panels hanging
	-- under it (2026-10-13): the drawing pixels to leave clear at the top
	-- for it (mostly 0: it ends above the gui); nil: no row (the garage, a
	-- desktop).
	top: number?,
	-- A PC's pointer rests on an item (nil: it left): a controller may
	-- show it on the subject without picking it (the garage's peek).
	peek: ((e: Entry?) -> ())?,
	-- The overhaul's screens (client UI/Screens, 2026-11-11):
	-- `topPx`: real pixels from the gui's top that the top row covers (nil:
	-- none); `info`: a line beside the subject (a drop's clock); `second`:
	-- the second action's words, nil for none; `stageless`: the page draws
	-- no stage (its content fills the screen).
	topPx: number?,
	-- Real pixels from the gui's left to where the top row starts, right of
	-- Roblox's own buttons (TopBar.rowLeft): a screen that stands alone puts
	-- its title there (the car menu). nil: no top bar to stand beside.
	rowX: number?,
	info: (() -> string?)?,
	second: (() -> string?)?,
	stageless: (() -> boolean)?,
	-- The screen's title, a Loc key, for a page with more than one (the car
	-- menu: MY CARS, and the dealership its + card opens); nil: the screen's
	-- own. `back`: the title's way back went up a level inside the page
	-- (true), so the screen does not leave.
	titleKey: (() -> string?)?,
	back: (() -> boolean)?,
	-- The page draws its own action in its form (PASSES: BUY sits under the
	-- picked card), so the screen gives the form its foot's room too.
	footless: (() -> boolean)?,
	-- The page's form is one picture edge to edge (TODAY): it gets the
	-- frame's whole panel, with no margin inside it.
	bleed: (() -> boolean)?,
	-- Where a category's part of the subject is on the screen now, in the
	-- pixels a ScreenGui's AbsolutePosition is in, for a layout that pins the
	-- categories to the car (the garage's "pins"; GarageView.spot); nil: no
	-- such part, or out of sight.
	spot: ((tab: string) -> Vector2?)?,
	-- What a category has on the subject now (the first of its sets: a
	-- paint's colour, the rims, the plate, the car itself), as an entry whose
	-- `draw` paints it small, for a layout that shows it beside the
	-- category's word (the garage's "sheets"); nil: nothing to show.
	fitted: ((tab: string) -> Entry?)?,
	-- The same context for one page of the tabs' group whichever is
	-- showing, for a screen that draws them all side by side (the store as
	-- one strip, UI/Screens/Store); nil: none.
	of: ((tab: string) -> Ctx)?,
}

export type View = {
	root: GuiObject, -- hidden while the panel is folded away
	fill: () -> (), -- the tab's sub-tabs, note and items, built again
	refresh: () -> (), -- every state painted again
	pop: (key: string) -> (),
	destroy: () -> (),
	-- The room the layout leaves for the subject (between the words and the
	-- items, under the title), for a controller that draws one (the menu's
	-- car photo, its plate); the garage's car is the 3D one behind.
	stage: Frame,
	-- Its pieces slide in from the edges they live on (Parts.motion);
	-- `switch` when coming from a screen in the same frame (the garage's
	-- SHOP PLATES to the menu): only the content settles. outro slides them
	-- back out and returns how long that takes.
	intro: (switch: boolean) -> (),
	outro: () -> number,
	-- For a PC's arrow keys (Looks/Keys): how many across the list showing
	-- draws, and the ring put round `key`'s box (nil: none), which is
	-- scrolled into sight; `quiet`: into sight only, no ring. A layout
	-- without them has no arrow keys.
	cols: (() -> number)?,
	focus: ((key: string?, quiet: boolean?) -> ())?,
	-- The entries as the list shows them, where it filters or sorts them itself
	-- (MY CARS); nil: ctx.entries().
	listed: (() -> { Entry })?,
	-- A screen of the overhaul (client UI/Screens, 2026-11-11) carries its
	-- own cash chip, REV's place, and the scale and top bar it was drawn
	-- with (for the confirm and the toast drawn over it); the older layouts
	-- leave these nil and the controller supplies its own.
	setCash: ((amount: number, instant: boolean?) -> ())?,
	revSlot: Frame?,
	scale: number?,
	barFoot: number?,
	-- A screen that draws every page of the group side by side (the store
	-- as one strip): each page's stage by its tab's id, the page brought
	-- into view (`instant`: no slide), and the page a piece of the screen
	-- belongs to (nil: none of them). The controller draws every stage and
	-- keeps its page in step with the one in view.
	stages: { [string]: Frame }?,
	show: ((tab: string, instant: boolean?) -> ())?,
	pageOf: ((piece: GuiObject) -> string?)?,
	-- Where the car's middle stands, as a share of the screen's width right
	-- of its middle (GarageView.setPanelOffset); nil: GarageConfig's for the
	-- layout's id.
	offset: number?,
	-- On a PC, the car's room's width in the body's reference pixels (470
	-- tall): narrower than GarageConfig.layoutFitW's, the car is drawn
	-- smaller in proportion (GaragePanel).
	roomW: number?,
}

-- Where the car sits beside it is GarageConfig.layoutOffset[id].
export type Layout = {
	id: string,
	name: string,
	build: (gui: ScreenGui, ctx: Ctx) -> View,
}

return Types
