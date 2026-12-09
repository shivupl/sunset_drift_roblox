--!strict
-- What every menu screen of the overhaul wears, the same on each (the owner,
-- 2026-11-12, of the car menu on their phone: "have the coins thing stay at
-- the top all the time ... try to synthesize/uniform the general ui menu"):
--
--   the cash   one slanted chip in the screen's top corner, level with
--              Roblox's own buttons, wherever the screen's content is
--   the title  a slanted dark block, ‹ BACK and its Arabic, which is the
--              way back out (the top row is gone while a screen is up:
--              TopBar.ALONE). It named its screen (‹ GARAGE, ‹ MY CARS)
--              until the owner, 2026-11-22, of their phone's car menu: "it
--              should say 'back' or 'exit' not garage", then "this looks
--              perfectly fine, just the word change". BACK and not EXIT
--              because EXIT on the driving row leaves the car.
--
-- A screen places the title itself: the store joins it to its tabs, the car
-- menu stands it beside Roblox's buttons (`row`), where the top row was.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local CurrencyChip = require(UI:WaitForChild("Components"):WaitForChild("CurrencyChip"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local Chrome = {}

-- Roblox's top bar buttons, and anything level with them, sit this share of
-- the inset's height under its middle (58 px: they span 14 to 54).
local TOP_ROW_DROP = 5 / 58
-- The cash chip's height (the concepts': 84 of 672) and how far it stands
-- from the screen's edge, reference pixels.
local CASH = { phone = { height = 48, margin = 13 }, pc = { height = 52, margin = 20 } }
-- The title's words as shares of its block's height (the store's block,
-- measured off concept store_passes_A).
-- `word` is BACK's, the same on every menu since 2026-12-08 (the owner's
-- pick B: Theme.raised), with rounder corners and no Arabic beside it.
local TITLE = { size = 0.62, word = 0.48, arabic = 0.28, back = 0.6 }

-- What the title block says on every menu, and the LocalPlayer attribute
-- that brings each screen's own name back ("name": as it was until
-- 2026-11-22), read as a screen is built.
local BACK_KEY = "chrome.back"
local TITLE_ATTRIBUTE = "ChromeTitle"

-- The height of a block that stands level with Roblox's buttons: the cash's.
function Chrome.rowHeight(touch: boolean): number
	return if touch then CASH.phone.height else CASH.pc.height
end

-- The middle of Roblox's own row of buttons, in the reference pixels of a
-- screen drawn at scale `s` in `gui`: above the gui's own top (negative)
-- when the gui starts under the top bar. nil when it does not (a gui that
-- ignores the inset, or no top bar): the screen keeps a row of its own.
function Chrome.rowMiddle(gui: ScreenGui, s: number): number?
	local inset = GuiService:GetGuiInset().Y
	if gui.IgnoreGuiInset or inset <= 0 then
		return nil
	end
	return math.floor(-inset * (0.5 - TOP_ROW_DROP) / s)
end

-- The cash, in the screen's top corner on the row's middle (`middle`: where
-- that is; the screen's own header's when Chrome.rowMiddle has none).
function Chrome.cash(root: GuiObject, touch: boolean, rtl: boolean, roomX: number, middle: number): CurrencyChip.Chip
	local m = if touch then CASH.phone else CASH.pc
	-- In the look `CashLook` names, drawn again as it changes (the CASH chip).
	local chip = CurrencyChip.new(root, m.height, nil, true)
	chip.root.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	chip.root.Position = UDim2.fromOffset(if rtl then m.margin else roomX - m.margin, middle - math.floor(m.height / 2))
	return chip
end

export type TitleProps = {
	-- The Strings key of the screen's name (its English and its Arabic). It
	-- shows only where the block is a name and not a way back (`named`), or
	-- while `ChromeTitle` is "name": otherwise the block says BACK.
	key: string,
	-- True: the block names what is on screen (the daily case's opening,
	-- which is not a menu page) and keeps its own words.
	named: boolean?,
	height: number,
	-- A set width, with the words starting `titleX` along it (the store's
	-- block is a share of its frame); nil: as wide as its words need.
	width: number?,
	titleX: number?,
	-- The title's words as a share of the block's height (nil: TITLE.size);
	-- false leaves the Arabic out (the store's block in a phone's top row,
	-- which it shares with four tabs).
	size: number?,
	arabic: boolean?,
	-- The block as it was until 2026-12-08: crisp corners, larger words, its
	-- Arabic.
	crisp: boolean?,
	-- Raised, solid over a darker lip, its ‹ as light as its word (the
	-- store's, beside its raised tabs).
	raised: boolean?,
	rtl: boolean,
	onBack: () -> (),
}

-- The Strings key a title block shows for a screen whose name is `key`: a
-- screen that sizes its block to its word (the store's row) measures this.
function Chrome.shownKey(key: string, named: boolean?): string
	local own = named or Players.LocalPlayer:GetAttribute(TITLE_ATTRIBUTE) == "name"
	return if own then key else BACK_KEY
end

-- The title's block: ‹, BACK (or the screen's name), its Arabic beside it
-- in gold. A tap on any of it goes back.
function Chrome.title(parent: Instance?, props: TitleProps): ImageButton
	local h, rtl = props.height, props.rtl
	local lean = Make.lean(h)
	local block = Instance.new("ImageButton")
	block.Name = "Title"
	block.AutoButtonColor = false
	block.BackgroundTransparency = 1
	local crisp = props.crisp or props.named
	Make.shape(block, h, not crisp)
	block.ImageColor3 = Theme.color.block
	block.ImageTransparency = Theme.alpha.block
	Make.solid(block)
	if props.raised then
		block.ImageTransparency = 1
		Make.raise(block, h, Theme.color.block, Theme.color.lip)
	else
		Make.sheen(block)
	end

	local row = Make.frame(block, "Row")
	local list = Make.list(row, false, 6, rtl)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	-- The ‹ sits in the room before the words.
	local backW = math.max((props.titleX or math.floor(h * 0.9)) - lean - 2, 8)
	local near, far = lean + 2, lean + 10
	Make.pad(row, 0, if rtl then near else far, 0, if rtl then far else near)
	if props.width then
		block.Size = UDim2.fromOffset(props.width, h)
		row.Size = UDim2.fromScale(1, 1)
	else
		block.AutomaticSize = Enum.AutomaticSize.X
		block.Size = UDim2.fromOffset(0, h)
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, h)
	end
	local back = Make.text(row, "Back", if rtl then "›" else "‹", Theme.type.hero, if props.raised then Theme.color.text else Theme.color.textDim)
	back.TextSize = math.floor(h * (if props.size then props.size * 1.1 else TITLE.back))
	if props.raised then
		-- (The face has no heavier ‹: an outline of its own colour thickens it.)
		Make.stroke(back, Theme.color.text, 0.6).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	end
	-- The list's gap is taken back, so the words start at `titleX`.
	back.Size = UDim2.fromOffset(backW - 6, h)
	back.TextXAlignment = Enum.TextXAlignment.Center
	back.TextTruncate = Enum.TextTruncate.None
	-- The glyph sits low in its line: lifted to the words' middle.
	Make.pad(back, 0, 0, 4, 0)
	local en, ar = Loc.both(Chrome.shownKey(props.key, props.named))
	local title = Make.text(row, "Title", en, Theme.type.hero)
	title.TextSize = math.floor(h * (props.size or (if crisp then TITLE.size else TITLE.word)))
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, h)
	title.TextTruncate = Enum.TextTruncate.None
	local titleAr = Make.text(row, "TitleAr", ar, Theme.type.arabic, Theme.color.gold)
	titleAr.TextSize = math.floor(h * TITLE.arabic)
	titleAr.AutomaticSize = Enum.AutomaticSize.X
	titleAr.Size = UDim2.fromOffset(0, h)
	titleAr.TextTruncate = Enum.TextTruncate.None
	titleAr.Visible = if crisp then props.arabic ~= false else props.arabic == true
	-- A row runs the same way in every language; mirrored, the ‹ goes last.
	back.LayoutOrder = if rtl then 3 else 0
	title.LayoutOrder = 1
	titleAr.LayoutOrder = 2

	block.Activated:Connect(props.onBack)
	Hover.watch(block, function(over: boolean)
		back.TextColor3 = if over or props.raised then Theme.color.text else Theme.color.textDim
	end)
	block.Parent = parent
	return block
end

-- BACK on its own (the owner, 2026-12-09, of the store and Settings: "back
-- button bottom left", then "reposition the back button to be in a better
-- spot"): the menus' raised title block, under the page at its left edge
-- (`under`: the page's left and foot, reference pixels), or in the screen's
-- bottom left corner where there is no room under it (`room`). On the left
-- in every language.
local BACK = { phone = { height = 36, margin = 10 }, pc = { height = 42, margin = 24 }, gap = 8 }
function Chrome.back(
	root: GuiObject,
	key: string,
	touch: boolean,
	rtl: boolean,
	room: Vector2,
	under: Vector2?,
	onBack: () -> ()
): ImageButton
	local m = if touch then BACK.phone else BACK.pc
	local block = Chrome.title(root, {
		key = key,
		height = m.height,
		raised = true,
		arabic = false,
		rtl = rtl,
		onBack = onBack,
	})
	block.Name = "Back"
	if under then
		block.Position = UDim2.fromOffset(math.floor(under.X), math.floor(under.Y) + BACK.gap)
	else
		block.AnchorPoint = Vector2.new(0, 1)
		block.Position = UDim2.fromOffset(m.margin, room.Y - m.margin)
	end
	-- Over a page that paints the whole screen (the store's TODAY).
	block.ZIndex = 5
	return block
end

-- What BACK under a page takes of the room's foot: its gap, its height and
-- a margin under it.
function Chrome.backRoom(touch: boolean): number
	local m = if touch then BACK.phone else BACK.pc
	return BACK.gap + m.height + m.margin
end

return Chrome
