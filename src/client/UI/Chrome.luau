--!strict
-- What every menu screen of the overhaul wears, the same on each (the owner,
-- 2026-11-12, of the car menu on their phone: "have the coins thing stay at
-- the top all the time ... try to synthesize/uniform the general ui menu"):
--
--   the cash   one slanted chip in the screen's top corner, level with
--              Roblox's own buttons, wherever the screen's content is
--   the title  a slanted dark block, ‹ TITLE and its Arabic, which is the
--              way back out (the top row is gone while a screen is up:
--              TopBar.ALONE)
--
-- A screen places the title itself: the store joins it to its tabs, the car
-- menu stands it beside Roblox's buttons (`row`), where the top row was.
local GuiService = game:GetService("GuiService")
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
local TITLE = { size = 0.62, arabic = 0.28, back = 0.6 }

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
	local chip = CurrencyChip.new(root, m.height)
	chip.root.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	chip.root.Position = UDim2.fromOffset(if rtl then m.margin else roomX - m.margin, middle - math.floor(m.height / 2))
	return chip
end

export type TitleProps = {
	-- The Strings key of the title (its English and its Arabic).
	key: string,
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
	rtl: boolean,
	onBack: () -> (),
}

-- The title's block: ‹, the title, its Arabic beside it in gold. A tap on
-- any of it goes back.
function Chrome.title(parent: Instance?, props: TitleProps): ImageButton
	local h, rtl = props.height, props.rtl
	local lean = Make.lean(h)
	local block = Instance.new("ImageButton")
	block.Name = "Title"
	block.AutoButtonColor = false
	block.BackgroundTransparency = 1
	block.Image = Make.art.slant
	block.ScaleType = Enum.ScaleType.Slice
	block.SliceCenter = Make.art.slantSlice
	block.SliceScale = h / Make.art.slantHeight
	block.ImageColor3 = Theme.color.block
	block.ImageTransparency = Theme.alpha.block
	Make.solid(block)
	Make.sheen(block)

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
	local back = Make.text(row, "Back", if rtl then "›" else "‹", Theme.type.hero, Theme.color.textDim)
	back.TextSize = math.floor(h * (if props.size then props.size * 1.1 else TITLE.back))
	-- The list's gap is taken back, so the words start at `titleX`.
	back.Size = UDim2.fromOffset(backW - 6, h)
	back.TextXAlignment = Enum.TextXAlignment.Center
	back.TextTruncate = Enum.TextTruncate.None
	-- The glyph sits low in its line: lifted to the words' middle.
	Make.pad(back, 0, 0, 4, 0)
	local en, ar = Loc.both(props.key)
	local title = Make.text(row, "Title", en, Theme.type.hero)
	title.TextSize = math.floor(h * (props.size or TITLE.size))
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, h)
	title.TextTruncate = Enum.TextTruncate.None
	local titleAr = Make.text(row, "TitleAr", ar, Theme.type.arabic, Theme.color.gold)
	titleAr.TextSize = math.floor(h * TITLE.arabic)
	titleAr.AutomaticSize = Enum.AutomaticSize.X
	titleAr.Size = UDim2.fromOffset(0, h)
	titleAr.TextTruncate = Enum.TextTruncate.None
	titleAr.Visible = props.arabic ~= false
	-- A row runs the same way in every language; mirrored, the ‹ goes last.
	back.LayoutOrder = if rtl then 3 else 0
	title.LayoutOrder = 1
	titleAr.LayoutOrder = 2

	block.Activated:Connect(props.onBack)
	Hover.watch(block, function(over: boolean)
		back.TextColor3 = if over then Theme.color.text else Theme.color.textDim
	end)
	block.Parent = parent
	return block
end

return Chrome
