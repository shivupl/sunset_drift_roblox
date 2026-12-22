--!strict
-- What the menu (Menu) and its pages (Cars, the store's Today, Plates,
-- Daily and Passes, Settings) share. The
-- menu owns the screen: the layout, the coins, the blur, taps, the confirm
-- sheet; a page says what its column, its subject and its action are, as
-- the garage panel does for its categories.
local Looks = script.Parent.Parent:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Modal = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("Modal"))
local VehicleRig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("VehicleRig"))

export type Hooks = {
	cars: () -> { { id: string, entry: VehicleRig.CarEntry } },
	spawn: (id: string) -> boolean, -- false while a spawn cools down
	current: () -> string?, -- the car you are in
	busy: () -> boolean, -- a spawn is cooling down
	close: () -> (), -- EXIT: the spawn menu closes (and hands back the modal)
	-- CUSTOMIZE: to the garage with the car picked (GarageView.visit); nil
	-- hides the button.
	customize: ((carId: string?) -> ())?,
	-- The + card's showroom (client Dealer) with a car on its turntable.
	-- False if the dealership is the menu's own list just now, or it could
	-- not open: the list is shown then.
	dealer: ((carId: string?) -> boolean)?,
	-- A pack's showroom (client PackShow). False if it could not open.
	pack: ((packId: string) -> boolean)?,
}

-- What a page gets from the menu.
export type Shell = {
	hooks: Hooks,
	touch: () -> boolean,
	-- Every state painted again (a choice, a reply, the cash).
	refresh: () -> (),
	-- The column built again (a sub-tab, a filter, a new list).
	fill: () -> (),
	toast: (text: string, kind: string) -> (),
	-- One of the garage's sounds (GarageSounds: tab, tap, fit, buy, error),
	-- so the menu sounds as the garage does.
	sound: (kind: string) -> (),
	-- The confirm sheet; `buy` runs on its BUY (it may yield) and the sheet
	-- closes after it.
	sheet: (info: Parts.SheetInfo, buy: () -> ()) -> (),
	-- A thing on the shelf, opened on the car (Modal.item): its action
	-- `act` runs on the sheet's own button (it may yield) and the sheet
	-- closes after it; `second` (TRY ON) once it has closed; `star` leaves
	-- it open.
	item: (info: Modal.ItemInfo, acts: { act: () -> (), second: (() -> ())?, star: (() -> ())? }) -> (),
	-- A press and tap on `target`, tracked by the menu (a button in a
	-- phone's ScrollingFrame loses Activated and blocks the scroll), for
	-- things built in a form; registered again on every fill.
	tap: (target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?) -> (),
	busy: () -> boolean, -- a sheet is open, or the menu is going out
	showing: () -> string?, -- the page up (its tab id), nil while closed
	-- The layout changed (Settings' SCREENS row): build the screen again.
	relayout: () -> (),
	-- To another page (the store's TODAY sends its free case to CASE).
	open: (id: string) -> (),
	-- A page takes the whole screen for a while (CASE's case opening):
	-- the menu, its dim and blur and the top row step aside, and come back.
	aside: (on: boolean) -> (),
}

-- The subject drawn in the layout's stage, painted again on refresh.
export type Stage = { refresh: () -> (), destroy: () -> () }

export type Page = {
	tab: Types.TabDef,
	-- How the world behind reads: blurred (BlurEffect size) and dimmed
	-- (the dim's transparency). SETTINGS keeps it clear: the sky changes.
	blur: number,
	dim: number,
	-- The dim's colour (black when nil): the car menu's is the theme's
	-- ground, nearly solid, as its concept's backdrop is.
	dimColor: Color3?,
	views: () -> { Types.ViewDef },
	view: () -> string,
	setView: (id: string) -> (),
	note: () -> string?,
	entries: () -> { Types.Entry },
	stateOf: (e: Types.Entry) -> Types.EntryState,
	tap: (e: Types.Entry) -> (),
	foot: () -> Types.Foot,
	action: () -> (),
	-- The subject's name and its chip ("" for none).
	subject: () -> (string, string),
	-- The favourite star beside the subject: nil for none.
	starred: () -> boolean?,
	star: () -> (),
	-- A card's own star (the cars' wide cards): nil for none.
	starEntry: ((key: string) -> ())?,
	-- The car picked (CUSTOMIZE takes it to the garage): nil for a page
	-- without one.
	picked: (() -> string?)?,
	-- A search over the items: nil for none.
	search: { get: () -> string, set: (q: string) -> () }?,
	form: () -> Types.FormBuilder?,
	stage: (stage: Frame, touch: boolean) -> Stage,
	-- The page comes up (the menu opens on it, or its word is tapped).
	shown: () -> (),
	-- Painted again with everything else: what the form shows chosen.
	paint: () -> (),
	-- The overhaul's store screen (client UI/Screens/Store, 2026-11-11):
	-- `stageless`: no stage, the form fills the screen (TODAY, PASSES);
	-- `info`: a line beside the subject (how long a drop stays); `second`
	-- and `secondAction`: a second button beside the action (TRY ON).
	stageless: boolean?,
	-- The form draws the page's action itself; the screen keeps no foot.
	footless: boolean?,
	-- The form fills the store's panel edge to edge (TODAY's scene).
	bleed: boolean?,
	info: (() -> string?)?,
	second: (() -> string?)?,
	secondAction: (() -> ())?,
	-- The screen's title, a Loc key (nil: the screen's own), and the way
	-- back inside the page: true if it went up a level (the car menu's
	-- dealership back to MY CARS), false if there is none and the menu shuts.
	title: (() -> string)?,
	back: (() -> boolean)?,
}

local Page = {}

-- The room under a tall stage's box on CARS, where the page draws the
-- car's weight and length in one row (SHOWROOM leaves it; Cars draws in
-- it). PLATES has nothing under its box, which takes the whole stage. The
-- cars' blurbs and the plates' line were drawn here too; they went (the
-- owner, 2026-11-09: "get rid of everywhere this small useless text that
-- is typical of ai generated UIs"), and a PC's 40 px for them with them.
Page.STAT_ROW = { touch = 52, pc = 60 }
function Page.stageFoot(touch: boolean): number
	return if touch then Page.STAT_ROW.touch else Page.STAT_ROW.pc
end

return Page
