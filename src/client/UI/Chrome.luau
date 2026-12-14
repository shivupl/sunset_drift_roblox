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

-- The way out as an ✕ at the top right (the owner, 2026-12-15, of the store
-- and Settings: "the back button on store and settings instead of back white
-- bottom left. make it an \"X\" top right. make a couple variations of
-- that"). Of the first five (the slanted block in the top row beside the
-- cash in white, red and dark, the same beside the page, and BACK as it
-- was) they took the place and not the shape: "positioning should be side
-- and should be a neutral shape so it works for both shop and settings. make
-- a couple variations", "and delte the old variations": the slanted block is
-- the store's tabs' shape and not Settings' panels'. So it stands beside the
-- page's top right corner, under the cash (`side` from the screen), in a
-- shape that is neither's, and the LocalPlayer attribute `CloseLook` names
-- which, stepped by a small chip in the screen's bottom right corner
-- (`chip`; false once one is picked):
--   flat        a light disc with no lip under it, dark ✕
--   flatdark    the same dark, with a hairline, light ✕
--   glass       a dark disc the road shows through, with a hairline
--   ring        a light ring, nothing inside it but the ✕
--  (those four first since the owner, that day, of the five below: "maybe a
--  circular variant but no like 3d affect needed... make a couple variaions
--  of that"; the five are kept after them on the chip)
--  then five more flat ones and a way to try it at the page's left (the
--  owner, 2026-12-15: "make move variants and also let me switch it to the
--  left side as well same spot tho"):
--   glassgold   the glass disc with a gold hairline, as the top row's glass
--   panel       a disc in a panel's own dark with its faint light edge
--   ringthin    the ring at a hairline's thickness
--   orange      a disc in the orange fade, white ✕
--   flatsmall   the light disc at `small` of the size
--  The LocalPlayer attribute `CloseSide` ("right", "left") says which top
--  corner of the page it stands beside, stepped by a second chip (`left`
--  from the screen: the page's left edge).
--   round       a light disc raised over a lip, dark ✕
--   rounddark   a dark disc with a hairline, light ✕
--   square      a light square with rounded corners
--   squaredark  the same dark, with a hairline
--   bare        the ✕ alone, no block
-- Only the store and Settings call this; the other screens keep Chrome.back.
--   gap: between the page and the ✕; bar: the ✕'s strokes, their length
--   over the block's height and their thickness (`bare`: longer and
--   thicker, having no block); corner: the square's.
local CLOSE = {
	attribute = "CloseLook",
	looks = {
		"flat", "flatdark", "glass", "ring",
		"glassgold", "panel", "ringthin", "orange", "flatsmall",
		"round", "rounddark", "square", "squaredark", "bare",
	},
	sideAttribute = "CloseSide",
	small = 0.8,
	panel = { color = Color3.fromHex("#1B1423"), alpha = 0.12, edge = 0.75 },
	-- The flat discs: how see-through `glass` is, and the ring's thickness.
	glass = 0.45,
	ring = 2,
	chip = true,
	gap = 8,
	bar = 0.46,
	thick = 3,
	bare = { bar = 0.62, thick = 4 },
	corner = Theme.radius.md,
	chipH = 26,
	chipW = 124,
}

local function closeLook(): string
	local v = Players.LocalPlayer:GetAttribute(CLOSE.attribute)
	return if typeof(v) == "string" and table.find(CLOSE.looks, v) then v else CLOSE.looks[1]
end

-- `side`: the page's top right corner, reference pixels; `height`: the
-- ✕'s (the store's tabs' on a phone; nil: BACK's). Returns a holder at the
-- room's top left (nothing of its own to see) that draws the ✕ again as
-- the look changes.
function Chrome.close(
	root: GuiObject,
	touch: boolean,
	room: Vector2,
	side: Vector2,
	onBack: () -> (),
	height: number?,
	left: number?
): Frame
	local m = if touch then BACK.phone else BACK.pc
	local holder = Make.frame(root, "Back")
	holder.ZIndex = 5
	local made: Instance? = nil

	local function draw()
		if made then
			made:Destroy()
			made = nil
		end
		local look = closeLook()
		local h = math.floor((height or m.height) * (if look == "flatsmall" then CLOSE.small else 1) + 0.5)
		-- Kept on the screen where a page leaves no room beside it.
		local x = math.min(math.floor(side.X + CLOSE.gap), math.floor(room.X - 4 - h))
		if left and Players.LocalPlayer:GetAttribute(CLOSE.sideAttribute) == "left" then
			x = math.max(math.floor(left - CLOSE.gap - h), 4)
		end
		local box = Make.frame(holder, "Close")
		box.Position = UDim2.fromOffset(x, math.floor(side.Y))
		box.Size = UDim2.fromOffset(h, h)
		Make.solid(box)
		local flats = { flat = true, flatsmall = true, flatdark = true, glass = true, ring = true, glassgold = true, panel = true, ringthin = true, orange = true }
		local dark = not (look == "flat" or look == "flatsmall" or look == "round" or look == "square")
		local tone = if dark then Theme.raised.block else Theme.raised.light
		local ink = tone.ink
		local long, thick = CLOSE.bar, CLOSE.thick
		if look == "bare" then
			ink = Theme.color.text
			long, thick = CLOSE.bare.bar, CLOSE.bare.thick
		elseif flats[look] then
			-- One disc, no lip.
			local disc = Make.frame(box, "Face", tone.top, 0)
			disc.Size = UDim2.fromScale(1, 1)
			disc.ZIndex = 0
			Make.corner(disc, Theme.radius.pill)
			if look == "glass" then
				disc.BackgroundTransparency = CLOSE.glass
				Make.stroke(disc, Theme.color.line, 1)
			elseif look == "glassgold" then
				disc.BackgroundTransparency = CLOSE.glass
				Make.stroke(disc, Theme.color.gold, 1)
			elseif look == "panel" then
				disc.BackgroundColor3 = CLOSE.panel.color
				disc.BackgroundTransparency = CLOSE.panel.alpha
				Make.stroke(disc, Theme.color.text, 1, CLOSE.panel.edge)
			elseif look == "ring" or look == "ringthin" then
				disc.BackgroundTransparency = 1
				Make.stroke(disc, Theme.color.text, if look == "ring" then CLOSE.ring else 1)
			elseif look == "orange" then
				local t = Theme.raised.primary
				disc.BackgroundColor3 = Color3.new(1, 1, 1)
				local fade = Instance.new("UIGradient")
				fade.Color = ColorSequence.new(t.top, t.foot)
				fade.Rotation = t.turn
				fade.Parent = disc
				ink = t.ink
			elseif dark then
				Make.stroke(disc, Theme.color.line, 1)
			end
		else
			local round = look == "round" or look == "rounddark"
			local face = Make.raiseBox(box, tone.top, tone.lip, if round then Theme.radius.pill else CLOSE.corner)
			if dark then
				Make.stroke(face, Theme.color.line, 1)
			end
		end
		for i, turn in { 45, -45 } do
			local bar = Make.frame(box, "Bar" .. i, ink, 0)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = UDim2.fromOffset(math.floor(h * long), thick)
			bar.Rotation = turn
			Make.corner(bar, 2)
		end
		local press = Instance.new("TextButton")
		press.Name = "Press"
		press.Text = ""
		press.AutoButtonColor = false
		press.BackgroundTransparency = 1
		-- A phone's finger gets the 44 the block may not have.
		local reach = math.max(0, math.ceil((44 - h) / 2))
		press.Position = UDim2.fromOffset(-reach, -reach)
		press.Size = UDim2.new(1, 2 * reach, 1, 2 * reach)
		press.ZIndex = 2
		press.Parent = box
		press.Activated:Connect(onBack)
		Make.solid(press)
		made = box
	end

	if CLOSE.chip then
		local chip = Instance.new("TextButton")
		chip.Name = "CloseLook"
		chip.AutoButtonColor = false
		chip.BackgroundColor3 = Theme.raised.block.top
		chip.BackgroundTransparency = 0.2
		chip.BorderSizePixel = 0
		chip.AnchorPoint = Vector2.new(1, 1)
		chip.Position = UDim2.fromOffset(room.X - m.margin, room.Y - 6)
		chip.Size = UDim2.fromOffset(CLOSE.chipW, CLOSE.chipH)
		chip.FontFace = Theme.type.hero.font
		chip.TextSize = 13
		chip.TextColor3 = Theme.raised.block.ink
		chip.ZIndex = 6
		chip.Parent = holder
		Make.corner(chip, 6)
		Make.solid(chip)
		local function name()
			local look = closeLook()
			chip.Text = `X {table.find(CLOSE.looks, look)}/{#CLOSE.looks} {string.upper(look)}`
		end
		name()
		chip.Activated:Connect(function()
			local i = table.find(CLOSE.looks, closeLook()) or 1
			Players.LocalPlayer:SetAttribute(CLOSE.attribute, CLOSE.looks[i % #CLOSE.looks + 1])
		end)
		local heard = Players.LocalPlayer:GetAttributeChangedSignal(CLOSE.attribute):Connect(function()
			name()
			draw()
		end)
		local sideChip = chip:Clone()
		sideChip.Name = "CloseSide"
		sideChip.Size = UDim2.fromOffset(64, CLOSE.chipH)
		sideChip.Position = chip.Position - UDim2.fromOffset(CLOSE.chipW + 6, 0)
		sideChip.Visible = left ~= nil
		sideChip.Parent = holder
		Make.solid(sideChip)
		local function isLeft(): boolean
			return Players.LocalPlayer:GetAttribute(CLOSE.sideAttribute) == "left"
		end
		local function sideName()
			sideChip.Text = if isLeft() then "LEFT" else "RIGHT"
		end
		sideName()
		sideChip.Activated:Connect(function()
			Players.LocalPlayer:SetAttribute(CLOSE.sideAttribute, if isLeft() then "right" else "left")
		end)
		local heardSide = Players.LocalPlayer:GetAttributeChangedSignal(CLOSE.sideAttribute):Connect(function()
			sideName()
			draw()
		end)
		holder.Destroying:Connect(function()
			heard:Disconnect()
			heardSide:Disconnect()
		end)
	end
	draw()
	return holder
end

return Chrome
