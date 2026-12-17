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
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local CurrencyChip = require(UI:WaitForChild("Components"):WaitForChild("CurrencyChip"))
local Hover = require(UI.Parent:WaitForChild("Hover"))
local TopBar = require(UI.Parent:WaitForChild("TopBar"))
local Kit = require(UI.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))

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
-- Every page's name in the top row, beside Roblox's buttons, the same on
-- every page (the owner, 2026-12-16, of MY CARS, the store and DRIVE on
-- their phone: "make sure they are all uniform"), in one of two looks, the
-- LocalPlayer attribute `PageTitle`. The owner picked `elegant` (1/3) the
-- same day, "just a bit bigger and ... tiny tiny bit more to the right",
-- then settled on `big` (3/3): "just go with and finalize option 3/3". The
-- TITLE chip that switched them is gone; the other two stay behind the
-- attribute.
--   elegant  Settings' as it was, its Arabic in gold (the owner, the same
--            day: "like the settings page was kind of before just with the
--            arabic in golder ... more elegant"): no icon, the card face's
--            name, the Arabic 0.72 of it drawn 1.2 up as Settings' was. 24
--            on a phone and 30 on a PC, then 27 and 34 at the first pick.
--   bold     DRIVE's, the first made uniform: the page's own icon in gold,
--            the screen face's name at 34, its Arabic in gold at 0.8, 36 tall.
--   big      bold without the icon (the owner: "the first version u made
--            just without the icon"). The default: the final pick.
-- Reference pixels. Settings, MY CARS, the case and the dealership drew a
-- plain name until then, each a little different; the store none.
type PageLook = { icon: boolean, style: Theme.TextStyle, size: { phone: number, pc: number }, arabic: number, gap: { phone: number, pc: number }, height: { phone: number, pc: number } }
local PAGE_LOOKS: { [string]: PageLook } = {
	elegant = { icon = false, style = Theme.type.title, size = { phone = 27, pc = 34 }, arabic = 0.72 * 1.2, gap = { phone = 12, pc = 16 }, height = { phone = 36, pc = 42 } },
	bold = { icon = true, style = Theme.type.hero, size = { phone = 34, pc = 34 }, arabic = 0.8, gap = { phone = 8, pc = 8 }, height = { phone = 36, pc = 36 } },
	big = { icon = false, style = Theme.type.hero, size = { phone = 34, pc = 34 }, arabic = 0.8, gap = { phone = 8, pc = 8 }, height = { phone = 36, pc = 36 } },
}
local PAGE_ORDER = { "big", "elegant", "bold" }
-- How far right of where the top row starts the name stands, reference
-- pixels (the owner at the pick: "tiny tiny bit more to the right").
local PAGE_NUDGE = 6
local PAGE_ATTRIBUTE = "PageTitle"
local PAGE_ICON = 0.8 -- the icon's side, a share of the height

local function pageAt(): number
	local id = Players.LocalPlayer:GetAttribute(PAGE_ATTRIBUTE)
	return table.find(PAGE_ORDER, if type(id) == "string" then id else PAGE_ORDER[1]) or 1
end

local function pageLook(): PageLook
	return PAGE_LOOKS[PAGE_ORDER[pageAt()]]
end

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

-- Where a page's name starts: right of Roblox's buttons, where the top row
-- starts, in the reference pixels of `gui` drawn at scale `s`; `fallback`
-- (the page's own margin) where no row is over the gui, and at least that.
function Chrome.pageTitleX(gui: ScreenGui, s: number, fallback: number): number
	local rowLeft = TopBar.rowLeft()
	if rowLeft and Chrome.rowMiddle(gui, s) then
		return math.max((rowLeft - gui.AbsolutePosition.X) / s, fallback)
	end
	return fallback
end

-- A page's name, the same on every page, in `PageTitle`'s look: its icon
-- (a top row button's id, TopBar.pageIcon) where the look has one, the
-- English of `key`, its Arabic in gold. Anchored by its left middle; the
-- caller places it (Chrome.pageTitleX, the row's middle). `words` stands in
-- for a key the Strings table lacks. Drawn again in place when the look
-- changes.
function Chrome.pageTitle(parent: Instance, key: string, icon: string?, words: { en: string, ar: string }?): GuiObject
	local en, ar = Loc.both(key)
	if words then
		en, ar = words.en, words.ar
	end
	local row = Make.frame(parent, "Head")
	row.AnchorPoint = Vector2.new(0, 0.5)
	row.AutomaticSize = Enum.AutomaticSize.X
	local list = Make.list(row, false, 8)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	local nudge = Instance.new("UIPadding")
	nudge.PaddingLeft = UDim.new(0, PAGE_NUDGE)
	nudge.Parent = row

	local function draw()
		for _, c in row:GetChildren() do
			if c ~= list and c ~= nudge then
				c:Destroy()
			end
		end
		local L = pageLook()
		local touch = Kit.isTouch()
		local h = if touch then L.height.phone else L.height.pc
		local size = if touch then L.size.phone else L.size.pc
		row.Size = UDim2.fromOffset(0, h)
		list.Padding = UDim.new(0, if touch then L.gap.phone else L.gap.pc)
		if icon and L.icon then
			local i = TopBar.pageIcon(row, icon, math.floor(h * PAGE_ICON))
			if i then
				i.ImageColor3 = Theme.color.gold
				i.LayoutOrder = 1
			end
		end
		local function line(name: string, text: string, style: Theme.TextStyle, color: Color3, px: number, order: number)
			local t = Make.text(row, name, text, style, color)
			t.TextSize = px
			t.TextStrokeTransparency = 0.6
			t.TextTruncate = Enum.TextTruncate.None
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.fromOffset(0, h)
			t.LayoutOrder = order
		end
		line("English", en, L.style, Theme.color.text, size, 2)
		if ar ~= "" and ar ~= en then
			line("Arabic", ar, Theme.type.arabic, Theme.color.gold, math.floor(size * L.arabic), 3)
		end
	end
	draw()
	local changed = Players.LocalPlayer:GetAttributeChangedSignal(PAGE_ATTRIBUTE):Connect(draw)
	row.Destroying:Connect(function()
		changed:Disconnect()
	end)
	return row
end

-- How wide Chrome.pageTitle draws `key` (with an icon or not), reference
-- pixels: for a screen whose own blocks share the row (the store's tabs on
-- a PC).
function Chrome.pageTitleWidth(key: string, icon: boolean): number
	local en, ar = Loc.both(key)
	local L = pageLook()
	local touch = Kit.isTouch()
	local h = if touch then L.height.phone else L.height.pc
	local size = if touch then L.size.phone else L.size.pc
	local gap = if touch then L.gap.phone else L.gap.pc
	local function wide(text: string, style: Theme.TextStyle, px: number): number
		local ask = Instance.new("GetTextBoundsParams")
		ask.Text = text
		ask.Font = style.font
		ask.Size = px
		ask.Width = 4000
		local ok, bounds = pcall(function(): Vector2
			return TextService:GetTextBoundsAsync(ask)
		end)
		return if ok then bounds.X else (utf8.len(text) or #text) * px * 0.55
	end
	local w = math.ceil(wide(en, L.style, size))
	local parts = 1
	if ar ~= "" and ar ~= en then
		w += math.ceil(wide(ar, Theme.type.arabic, math.floor(size * L.arabic)))
		parts += 1
	end
	if icon and L.icon then
		w += math.floor(h * PAGE_ICON)
		parts += 1
	end
	return PAGE_NUDGE + w + (parts - 1) * gap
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
-- spot", then "positioned better and slightly bigger" once the store's
-- Color test button was moved out of the bottom left): at the room's left,
-- its foot level with the page's foot (`foot`, reference pixels), or in the
-- screen's bottom left corner where a screen has no such page (`room`). On
-- the left in every language. `width` is fixed so a screen can keep its
-- page clear of it (Chrome.backRight: Settings' panels ran into it on the
-- owner's phone, 2026-12-09, "back button seems to overlap a bit on
-- settings page").
local BACK = {
	phone = { height = 42, width = 96, margin = 12 },
	pc = { height = 46, width = 104, margin = 24 },
}

-- BACK is the light raised block, CUSTOMIZE's, with dark words (the
-- owner, 2026-12-09, of six looks tried here: "option 4 light for the back
-- button"; RAISED, ARROW, OUTLINE, TILE and PILL removed).
-- The right edge of BACK beside a page, reference pixels from the room's
-- left: a page centred in the room keeps its own left edge past this.
function Chrome.backRight(touch: boolean): number
	local m = if touch then BACK.phone else BACK.pc
	return m.margin + m.width
end

-- The ‹ and the word, centred in `parent`.
local function backWords(parent: GuiObject, key: string, h: number, ink: Color3, rtl: boolean)
	local row = Make.frame(parent, "Row")
	row.Size = UDim2.fromScale(1, 1)
	local list = Make.list(row, false, 6)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	local glyph = Make.text(row, "Glyph", if rtl then "›" else "‹", Theme.type.hero, ink)
	glyph.TextSize = math.floor(h * TITLE.back)
	Make.stroke(glyph, ink, 0.6).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	glyph.AutomaticSize = Enum.AutomaticSize.X
	glyph.Size = UDim2.fromOffset(0, h)
	glyph.TextXAlignment = Enum.TextXAlignment.Center
	glyph.TextTruncate = Enum.TextTruncate.None
	-- The glyph sits low in its line: lifted to the words' middle.
	Make.pad(glyph, 0, 0, 4, 0)
	glyph.LayoutOrder = if rtl then 2 else 0
	local en = Loc.both(Chrome.shownKey(key))
	local t = Make.text(row, "Title", en, Theme.type.hero, ink)
	t.TextSize = math.floor(h * TITLE.word)
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Size = UDim2.fromOffset(0, h)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextTruncate = Enum.TextTruncate.None
	t.LayoutOrder = 1
end

function Chrome.back(
	root: GuiObject,
	key: string,
	touch: boolean,
	rtl: boolean,
	room: Vector2,
	foot: number?,
	onBack: () -> (),
	height: number?
): Frame
	local m = if touch then BACK.phone else BACK.pc
	local h = math.floor((height or m.height) + 0.5)
	-- `foot` is where BACK's lowest edge, its lip, comes to: the face stands
	-- the lip's lift above it, as the store's tabs stand on its page.
	local footY = math.floor((foot or (room.Y - m.margin)) - Theme.raisedLift + 0.5)
	local holder = Make.frame(root, "Back")
	holder.AnchorPoint = Vector2.new(0, 1)
	holder.Position = UDim2.fromOffset(m.margin, footY)
	-- Over a page that paints the whole screen (the store's TODAY).
	holder.ZIndex = 5
	Make.solid(holder)
	holder.Size = UDim2.fromOffset(m.width, h)
	local light = Theme.raised.light
	Make.raise(holder, h, light.top, light.lip)
	backWords(holder, key, h, light.ink, rtl)
	local press = Instance.new("TextButton")
	press.Name = "Press"
	press.Text = ""
	press.AutoButtonColor = false
	press.BackgroundTransparency = 1
	press.Size = UDim2.fromScale(1, 1)
	press.ZIndex = 2
	press.Parent = holder
	press.Activated:Connect(onBack)
	Make.solid(press)
	return holder
end

-- BACK as its arrow alone: the light raised block, square and upright,
-- `h` a side, with no word (the owner, 2026-12-17, of Settings' DRIVING
-- sheet: "instead of a full word back button just make it a white same kind
-- of button with just a back icon", then "dont make the button slanted":
-- Make.raiseBox, and the arrow drawn from two straight bars, as the ✕ is,
-- since the display face's ‹ leans). The caller places it (its top left).
--   arm: an arm's length over the block's side; thick: its thickness, px.
local BACK_ICON = { arm = 0.36, thick = 4 }
-- `shown`: the size it is drawn at over `h` (1 where left out), set here as
-- a UIScale so the press area can still reach 44 px on the screen.
function Chrome.backIcon(root: GuiObject, rtl: boolean, h: number, onBack: () -> (), shown: number?): Frame
	local k = shown or 1
	local holder = Make.frame(root, "Back")
	holder.ZIndex = 5
	holder.Size = UDim2.fromOffset(h, h)
	Make.solid(holder)
	local light = Theme.raised.light
	Make.raiseBox(holder, light.top, light.lip, Theme.radius.md)
	local arm = math.floor(h * BACK_ICON.arm)
	local off = (arm - BACK_ICON.thick) * 0.3536
	for i, turn in { -45, 45 } do
		local bar = Make.frame(holder, "Arm" .. i, light.ink, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.new(0.5, 0, 0.5, if i == 1 then -off else off)
		bar.Size = UDim2.fromOffset(arm, BACK_ICON.thick)
		bar.Rotation = if rtl then -turn else turn
		Make.corner(bar, 2)
	end
	local press = Instance.new("TextButton")
	press.Name = "Press"
	press.Text = ""
	press.AutoButtonColor = false
	press.BackgroundTransparency = 1
	-- In the block's own pixels: the block is h * k on the screen (at 0.8
	-- a 46 block is 37 px, a phone's 42 is 34, and the area was no larger).
	local reach = math.max(0, math.ceil((44 - h * k) / 2 / k))
	press.Position = UDim2.fromOffset(-reach, -reach)
	press.Size = UDim2.new(1, 2 * reach, 1, 2 * reach)
	press.ZIndex = 2
	press.Parent = holder
	press.Activated:Connect(onBack)
	Make.solid(press)
	if k ~= 1 then
		Make.scale(holder).Scale = k
	end
	return holder
end

-- The way out as an ✕ at the top right (the owner, 2026-12-15, of the store
-- and Settings: "the back button on store and settings instead of back white
-- bottom left. make it an \"X\" top right"). Three rounds of looks on a
-- test chip that day settled it: beside the page's top right corner, under
-- the cash ("positioning should be side and should be a neutral shape so it
-- works for both shop and settings": the slanted block is the store's tabs'
-- shape and not Settings' panels'), then "for the x - lets go with bare":
-- the ✕ alone with no block behind it. The others (slanted blocks in the
-- top row and beside the page, raised and flat discs and squares, light,
-- dark, glass, ringed, orange; a switch to the page's left) are deleted.
-- Only the store and Settings call this; the other screens keep Chrome.back.
--   gap: between the page and the ✕; bar: the ✕'s strokes, their length
--   over its box's height, and their thickness.
local CLOSE = { gap = 8, bar = 0.62, thick = 4 }

-- `side`: the page's top right corner, reference pixels; `height`: the
-- ✕'s box (the store's tabs' height on a phone; nil: BACK's).
function Chrome.close(root: GuiObject, touch: boolean, room: Vector2, side: Vector2, onBack: () -> (), height: number?): Frame
	local m = if touch then BACK.phone else BACK.pc
	local h = math.floor((height or m.height) + 0.5)
	local box = Make.frame(root, "Close")
	-- Kept on the screen where a page leaves no room beside it.
	box.Position = UDim2.fromOffset(math.min(math.floor(side.X + CLOSE.gap), math.floor(room.X - 4 - h)), math.floor(side.Y))
	box.Size = UDim2.fromOffset(h, h)
	box.ZIndex = 5
	Make.solid(box)
	for i, turn in { 45, -45 } do
		local bar = Make.frame(box, "Bar" .. i, Theme.color.text, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, 0.5)
		bar.Size = UDim2.fromOffset(math.floor(h * CLOSE.bar), CLOSE.thick)
		bar.Rotation = turn
		Make.corner(bar, 2)
	end
	local press = Instance.new("TextButton")
	press.Name = "Press"
	press.Text = ""
	press.AutoButtonColor = false
	press.BackgroundTransparency = 1
	-- A phone's finger gets the 44 the box may not have.
	local reach = math.max(0, math.ceil((44 - h) / 2))
	press.Position = UDim2.fromOffset(-reach, -reach)
	press.Size = UDim2.new(1, 2 * reach, 1, 2 * reach)
	press.ZIndex = 2
	press.Parent = box
	press.Activated:Connect(onBack)
	Make.solid(press)
	return box
end

return Chrome
