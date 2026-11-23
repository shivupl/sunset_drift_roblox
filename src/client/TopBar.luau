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
local ROW_ICONS = "rbxassetid://100841325250393"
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
	{ id = "store", label = "STORE", icon = 3, sheet = GARAGE_ICONS, page = "store", driving = false, words = true, group = "place", mark = 0 },
	{ id = "garage", label = "GARAGE", icon = 0, sheet = ICONS, page = "cars", driving = false, words = true, key = "M", group = "place", mark = 1 },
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
local SETTINGS_SPEC = SPECS[3]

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
}
local LOOK_ATTRIBUTE = "TopRow"
local LOOKS: { Look } = {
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

local player = Players.LocalPlayer

local gui: ScreenGui? = nil
local row: Frame? = nil
local actions: Actions? = nil
-- `tone`: the button painted for its state (lit: its page shows; off:
-- shaded behind the menu; lift: under a pointer). `width`: what it measures,
-- built now (its AbsoluteSize lags a frame behind).
type Button = { spec: Spec, b: GuiButton, tone: (on: boolean, off: boolean, lift: boolean) -> (), width: number, hover: boolean? }
local buttons: { Button } = {}
-- The gaps between groups: each shows while the group after it has a button up.
local gaps: { { frame: Frame, before: Group } } = {}
local gear: TextButton? = nil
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

function TopBar.look(): Look
	return LOOKS[lookIndex()]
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
		it.b.Visible = not clear and up(spec)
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
			w.Text = `{lookIndex()}/{#LOOKS}`
		end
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
		if up(it.spec) then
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
-- (the HUD's, a menu's) and the coin hanging off it; nil with none.
local function cashLeft(): number?
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local g = gui
	if not pg then
		return nil
	end
	local left: number? = nil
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
				end
			end
		end
	end
	return left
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
	return limit - MARGIN - rest.X.Offset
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
		local mark = spec.mark
		if look.icons and mark and spec.group == "place" then
			local markSize = math.floor(ch * GROUPED.placeIcon * k + 0.5)
			local i = cellOf(inner, ROW_ICONS, mark, markSize)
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
		local i = iconOf(inner, spec, aloneSize)
		i.ZIndex = 2
		icon = i
		width += aloneSize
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
	local fns: { [string]: () -> () } = {
		store = a.store,
		garage = a.garage,
		settings = a.settings,
		exit = a.exit,
		view = a.view,
		style = a.style,
		drift = a.drift or function() end,
	}
	local look = TopBar.look()
	table.clear(gaps)
	-- In a grouped look the tools stand before EXIT, a gap between groups.
	local rank: { [Group]: number } = { place = 0, tool = 100, exit = 200 }
	for i, spec in SPECS do
		local order = if look.grouped then rank[spec.group] + i else i
		local item = if look.discs and spec.group ~= "place" then discTab(r, spec, order, fns[spec.id]) else slantTab(r, spec, order, fns[spec.id], wordsFor(spec), look)
		table.insert(buttons, item)
	end
	if look.grouped then
		local function gapBefore(group: Group)
			local f = Kit.frame(r, "Gap")
			f.LayoutOrder = rank[group] - 1
			f.Size = UDim2.fromOffset(math.max(math.floor(ch * GROUPED.groupGap + 0.5) - GAP, 0), 1)
			table.insert(gaps, { frame = f, before = group })
		end
		gapBefore("tool")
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
	-- The ROW chip: under Roblox's own buttons, at the screen's near edge.
	local cp = chip
	if cp then
		local cw, chh = math.floor(ch * CHIP.w + 0.5), math.floor(ch * CHIP.h + 0.5)
		cp.Size = UDim2.fromOffset(cw, chh)
		cp.Position = UDim2.fromOffset(CHIP.x, bar.Min.Y + bar.Height + CHIP.drop)
		for _, d in cp:GetChildren() do
			if d:IsA("TextLabel") then
				d.TextSize = math.floor(ch * (if d.Name == "Label" then CHIP.label else CHIP.word) + 0.5)
			end
		end
	end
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
	-- ROW: to the next look, while the owner chooses between them (the car
	-- menu's LAYOUT chip's kind), under Roblox's buttons while driving.
	local cp = Instance.new("TextButton")
	cp.Name = "RowLook"
	cp.AutoButtonColor = false
	cp.BackgroundColor3 = Theme.color.block
	cp.BackgroundTransparency = Theme.alpha.block
	cp.BorderSizePixel = 0
	cp.Text = ""
	cp.Visible = false
	Make.corner(cp, Theme.radius.sm)
	Make.stroke(cp, Theme.color.line, Theme.stroke.hair, 0.2)
	local cpLabel = Make.text(cp, "Label", "ROW", Theme.type.label, Theme.color.textDim)
	cpLabel.Size = UDim2.new(1, 0, 0.42, 0)
	cpLabel.Position = UDim2.fromScale(0, 0.1)
	cpLabel.TextXAlignment = Enum.TextXAlignment.Center
	local cpWord = Make.text(cp, "Word", "", Theme.type.title)
	cpWord.Size = UDim2.new(1, 0, 0.5, 0)
	cpWord.Position = UDim2.fromScale(0, 0.44)
	cpWord.TextXAlignment = Enum.TextXAlignment.Center
	cp.Activated:Connect(function()
		player:SetAttribute(LOOK_ATTRIBUTE, LOOKS[lookIndex() % #LOOKS + 1].id)
	end)
	cp.Parent = g
	chip = cp
	chipWord = cpWord
	player:GetAttributeChangedSignal(LOOK_ATTRIBUTE):Connect(fit)
	-- The cash comes and goes with the HUD and the menus.
	pg.ChildAdded:Connect(scheduleRefit)
	pg.ChildRemoved:Connect(scheduleRefit)
	fit()
end

return TopBar
