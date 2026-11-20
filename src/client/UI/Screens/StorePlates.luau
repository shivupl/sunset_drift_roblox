--!strict
-- The store's PLATES as the owner's pick of 2026-11-19 (concept
-- store4/plates_1_poster: "this one ... do this one"), on the store's one
-- rail beside TODAY's "stage" and in the same block as it (StoreShelf's
-- PUSH), so the two pages' banners, card rows and actions line up as the
-- rail slides.
--
--   * A wide leaning banner: a painting of the game's sedan from behind on
--     the dusk highway, the plate being looked at fitted on it (the game's
--     own drawing of the plate, laid on the painting's blank one), its
--     characters big at the banner's left with its region's chip, and its
--     price on a dark leaning tag at the banner's foot.
--   * Under it one line: the regions (the picked one a cream block) and the
--     search box, where a plate is typed.
--   * Then a row of plate cards (DropCards: the plate, its characters, its
--     price or what it is to you): your own first, then plates for sale. A
--     tap on one for sale asks for it; on one of yours, fits it.
--   * At the right a tall leaning poster: the plate close up, bolted to the
--     car, with the page's one action as the poster's foot (BUY 500,000, or
--     grey and saying why not).
--
-- The concept's plates carry Arabic the image model drew; every plate here
-- is PlateStyles' own drawing, in the format of the car you are in.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local PlateStyles = require(Shared:WaitForChild("PlateStyles"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local DropCard = require(Components:WaitForChild("DropCard"))

local StorePlates = {}

export type Card = {
	key: string,
	name: string,
	-- Paints the plate on its tile.
	draw: (tile: Frame) -> (),
	picked: boolean,
	word: string,
	kind: ItemCard.WordKind,
}
-- The plate being looked at: its key (PlateStyles draws it), its characters,
-- its region's name, and the banner's tag ("500,000" with the coin, or a
-- word such as ON CAR).
export type Subject = { key: string, name: string, region: string, tag: string, coin: boolean, owned: boolean }
export type Model = {
	touch: boolean,
	intro: boolean,
	format: PlateStyles.Format,
	styles: { { id: string, label: string } },
	style: string,
	setStyle: (id: string) -> (),
	-- The search box: what it shows empty, what is in it now, and the box
	-- itself handed to the page (which listens to it).
	placeholder: string,
	query: string,
	box: (box: TextBox) -> (),
	-- What the page says of the plate typed ("Someone else owns this
	-- plate"); "" for nothing.
	status: () -> (string, Color3),
	subject: () -> Subject,
	cards: { Card },
	-- A card's state now (it changes as plates are asked for and fitted).
	state: (key: string) -> { picked: boolean, word: string, kind: ItemCard.WordKind },
	pick: (key: string) -> (),
	foot: () -> { text: string, enabled: boolean },
	act: () -> (),
	tap: (target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?) -> (),
	busy: () -> boolean,
}
export type Built = { root: Frame, paint: () -> () }

-- The block is TODAY's (StoreShelf's PUSH: as tall as the room less a
-- margin, 1070 x 500 in shape). Shares of it, off plates_1_poster (its block
-- 1160 x 440): the poster's width for the block's height (its picture is
-- 512 x 800), the gap beside it, the banner's shape (its picture is 1024 x
-- 250), the line of regions and search, the cards. The cards' top is
-- TODAY's (0.56), so the two rows stand level on the rail.
local K = {
	aspect = 1070 / 500,
	margin = 0.04,
	poster = 0.64,
	sideGap = 0.019,
	banner = 1024 / 250,
	bannerMax = 0.4, -- of the block's height
	lineY = 0.43,
	lineH = 0.105,
	cardY = 0.56,
	cardGap = 0.0103,
	-- A plate card is at least this wide for its height (a plate is twice
	-- as wide as tall: narrower, its characters cannot be read).
	cardMin = 0.74,
	-- The plate's characters on the banner take at most this share of its
	-- width (the car stands in its far half).
	nameW = 0.36,
	actionH = 0.15,
	-- The action stands this share of the poster's width inside its sides
	-- and its foot, its own sides parallel to them (Button's `poster`). The
	-- concept's ran a little past both sides, and so did the first build:
	-- the owner, 2026-11-20, "make sure no overflowing and that they are
	-- integrated/lined up well".
	actionInset = 0.04,
	-- The soft violet the concept's plate cards glow.
	glow = Color3.fromRGB(122, 86, 176),
}
local SIZES = {
	touch = { lineMin = 36, actionMin = 44, searchMin = 130 },
	pc = { lineMin = 34, actionMin = 54, searchMin = 200 },
}
-- Where the blank plate stands in each painting, as shares of the picture
-- (left, top, right, bottom), and how far it is turned (degrees), measured
-- off the generated pictures (assets/generated/ui/store6/final). The game's
-- drawing of the plate is laid there, as large as fits the box.
local PLATE_AT = {
	-- (The banner's blank is 98 x 27 at 1212,325 of the 1584 x 672 painting,
	-- whose band from y 130, 386 tall, is the banner: a long plate's shape,
	-- so a short plate stands in its middle. The poster's is 480 x 284 at
	-- 228,368 of 896 x 1200, of which x 84 to 852 is the poster.)
	banner = { box = Rect.new(0.762, 0.495, 0.83, 0.585), turn = 0 },
	poster = { box = Rect.new(0.1875, 0.307, 0.8125, 0.543), turn = 0 },
}
-- A room kept round the cards' row for a picked card's thicker outline.
local INSET = 4
-- The longest words the action carries (BUY 2,500,000) and a capital's
-- width as a share of its size, for a size that fits.
local ACTION_LETTERS = 14
local EM = 0.5

function StorePlates.build(parent: Frame, width: number, height: number?, model: Model): Built
	local touch = model.touch
	local m = if touch then SIZES.touch else SIZES.pc
	local W, H = width, height or 400
	local root = Make.frame(parent, "Plates")
	root.Size = UDim2.fromOffset(W, H)

	local bh = math.floor(H * (1 - 2 * K.margin))
	local bw = math.floor(bh * K.aspect)
	if bw > W then
		bw = W
		bh = math.floor(bw / K.aspect)
	end
	local bx, by = math.floor((W - bw) / 2), math.floor((H - bh) / 2)
	local block = Make.frame(root, "Block")
	block.Position = UDim2.fromOffset(bx, by)
	block.Size = UDim2.fromOffset(bw, bh)
	Make.solid(block)

	local posterW = math.floor(bh * K.poster)
	local posterX = bx + bw - posterW
	local leftW = posterX - math.floor(bw * K.sideGap) - bx
	local bannerH = math.floor(math.min(leftW / K.banner, bh * K.bannerMax))
	local lineH = math.max(m.lineMin, math.floor(bh * K.lineH))
	local lineY = by + math.floor(bh * K.lineY)
	local rowY = by + math.floor(bh * K.cardY)
	-- (A short room: the line keeps clear of the banner and the cards.)
	lineY = math.clamp(lineY, by + bannerH + 4, math.max(by + bannerH + 4, rowY - lineH - 4))
	local cardH = by + bh - rowY
	local gap = math.max(6, math.floor(bw * K.cardGap))

	local shownPieces: { GuiObject } = {}

	------------------------------------------------------------------
	-- The banner.
	------------------------------------------------------------------
	local banner = Make.frame(root, "Banner")
	banner.Position = UDim2.fromOffset(bx, by)
	banner.Size = UDim2.fromOffset(leftW, bannerH)
	Make.solid(banner)
	table.insert(shownPieces, banner)
	local art = Make.image(banner, "Art", Make.art.platesBanner)
	art.Size = UDim2.fromScale(1, 1)
	local bannerEdge = Make.image(banner, "Edge", Make.art.platesBannerEdge)
	bannerEdge.Size = UDim2.fromScale(1, 1)
	local run = Instance.new("UIGradient")
	run.Rotation = 90
	run.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.gold),
		ColorSequenceKeypoint.new(0.6, Theme.color.line),
		ColorSequenceKeypoint.new(1, Theme.color.line),
	})
	run.Parent = bannerEdge
	-- The plate on the car.
	local function plateBox(holder: GuiObject, name: string, at: { box: Rect, turn: number }): Frame
		local f = Make.frame(holder, name)
		f.Position = UDim2.fromScale(at.box.Min.X, at.box.Min.Y)
		f.Size = UDim2.fromScale(at.box.Width, at.box.Height)
		f.Rotation = at.turn
		return f
	end
	local bannerPlate = plateBox(banner, "Plate", PLATE_AT.banner)
	-- The banner leans: its side is this far right of its foot's at `y`.
	local leanPx = bannerH * Make.art.platesBannerLean / Make.art.platesBannerSize.Y
	local function leanAt(y: number): number
		return math.floor(leanPx * (1 - y / bannerH))
	end
	local pad = math.floor(bannerH * 0.14)
	local nameSize = math.floor(bannerH * 0.5)
	local nameY = math.floor(bannerH * 0.47)
	local nameRow = Make.frame(banner, "Name")
	nameRow.AnchorPoint = Vector2.new(0, 0.5)
	nameRow.Position = UDim2.fromOffset(leanAt(nameY) + pad, nameY)
	nameRow.AutomaticSize = Enum.AutomaticSize.X
	nameRow.Size = UDim2.fromOffset(0, nameSize + 6)
	Make.list(nameRow, false, math.floor(nameSize * 0.22))
	local name = Make.text(nameRow, "Text", "", Theme.type.hero)
	name.LayoutOrder = 1
	name.TextSize = nameSize
	name.AutomaticSize = Enum.AutomaticSize.X
	name.Size = UDim2.fromOffset(0, nameSize + 6)
	name.TextTruncate = Enum.TextTruncate.None
	local chipH = math.max(16, math.floor(nameSize * 0.42))
	local function regionChip(holder: GuiObject): TextLabel
		local c = Make.text(holder, "Region", "", Theme.type.label)
		c.TextSize = math.max(10, math.floor(chipH * 0.6))
		c.BackgroundColor3 = Theme.color.block
		c.BackgroundTransparency = Theme.alpha.block
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, chipH)
		c.TextTruncate = Enum.TextTruncate.None
		Make.corner(c, Theme.radius.sm)
		Make.stroke(c, Theme.color.line, Theme.stroke.hair, 0.2)
		Make.pad(c, 0, 7, 0, 7)
		return c
	end
	local region = regionChip(nameRow)
	region.LayoutOrder = 2
	-- Its price, on a dark leaning tag at the banner's far foot.
	local tagH = math.max(22, math.floor(bannerH * 0.27))
	local tag = Make.frame(banner, "Price")
	tag.AutomaticSize = Enum.AutomaticSize.X
	tag.AnchorPoint = Vector2.new(1, 1)
	tag.Position = UDim2.new(1, -math.floor(leanPx * 0.3) - 6, 1, -3)
	tag.Size = UDim2.fromOffset(0, tagH)
	local tagBack = Make.slant(tag, "Back", tagH, Theme.color.block, Theme.alpha.block)
	tagBack.Size = UDim2.fromScale(1, 1)
	local tagLean = Make.lean(tagH)
	local tagRow = Make.frame(tag, "Row")
	tagRow.AutomaticSize = Enum.AutomaticSize.X
	tagRow.Size = UDim2.fromOffset(0, tagH)
	Make.pad(tagRow, 0, tagLean + 8, 0, tagLean + 10)
	Make.list(tagRow, false, 6)
	local tagWord = Make.text(tagRow, "Word", "", Theme.type.number, Theme.color.gold)
	tagWord.LayoutOrder = 1
	tagWord.TextSize = math.floor(tagH * 0.56)
	tagWord.AutomaticSize = Enum.AutomaticSize.X
	tagWord.Size = UDim2.fromOffset(0, tagH)
	tagWord.TextTruncate = Enum.TextTruncate.None
	local tagCoin = Make.image(tagRow, "Coin", Make.art.coin)
	tagCoin.LayoutOrder = 2
	tagCoin.Size = UDim2.fromOffset(math.floor(tagH * 0.58), math.floor(tagH * 0.58))

	------------------------------------------------------------------
	-- The regions and the search box.
	------------------------------------------------------------------
	local line = Make.frame(root, "Line")
	line.Position = UDim2.fromOffset(bx, lineY)
	line.Size = UDim2.fromOffset(leftW, lineH)
	Make.solid(line)
	table.insert(shownPieces, line)
	local tabs = Make.frame(line, "Regions")
	tabs.AutomaticSize = Enum.AutomaticSize.X
	tabs.Size = UDim2.fromOffset(0, lineH)
	Make.list(tabs, false, 2)
	local tabSize = math.max(11, math.min(Theme.type.label.size, math.floor(lineH * 0.42)))
	for i, st in model.styles do
		local on = st.id == model.style
		local b = Instance.new("TextButton")
		b.Name = "Region_" .. st.id
		b.LayoutOrder = i
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.color.text
		b.BackgroundTransparency = if on then 0 else 1
		b.Text = st.label
		b.FontFace = Theme.type.label.font
		b.TextSize = tabSize
		b.TextColor3 = if on then Theme.color.ink else Theme.color.textDim
		b.AutomaticSize = Enum.AutomaticSize.X
		b.Size = UDim2.fromOffset(0, lineH)
		Make.corner(b, Theme.radius.sm)
		Make.pad(b, 0, math.floor(lineH * 0.42), 0, math.floor(lineH * 0.42))
		b.Parent = tabs
		b.Activated:Connect(function()
			if not on and not model.busy() then
				model.setStyle(st.id)
			end
		end)
	end
	local field = Make.frame(line, "Field", Theme.color.block, 0.12)
	Make.corner(field, Theme.radius.md)
	local fieldEdge = Make.stroke(field, Theme.color.line, Theme.stroke.hair, 0)
	local glass = Make.image(field, "Icon", Make.art.search, Theme.color.gold)
	glass.AnchorPoint = Vector2.new(0, 0.5)
	glass.Position = UDim2.new(0, 10, 0.5, 0)
	glass.Size = UDim2.fromOffset(15, 15)
	local box = Instance.new("TextBox")
	box.Name = "Query"
	box.BackgroundTransparency = 1
	box.ClearTextOnFocus = false
	box.Text = model.query
	box.PlaceholderText = model.placeholder
	box.PlaceholderColor3 = Theme.color.textOff
	box.TextColor3 = Theme.color.text
	box.FontFace = Theme.type.title.font
	box.TextSize = math.min(Theme.type.title.size, math.floor(lineH * 0.5))
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.Position = UDim2.fromOffset(32, 0)
	box.Size = UDim2.new(0.55, -32, 1, 0)
	box.Parent = field
	box.Focused:Connect(function()
		if model.busy() then
			box:ReleaseFocus()
			return
		end
		fieldEdge.Color = Theme.color.gold
	end)
	box.FocusLost:Connect(function()
		fieldEdge.Color = Theme.color.line
	end)
	-- What the page says of the plate typed, at the box's far end.
	local status = Make.text(field, "Status", "", Theme.type.small, Theme.color.textDim)
	status.AnchorPoint = Vector2.new(1, 0)
	status.Position = UDim2.new(1, -10, 0, 0)
	status.Size = UDim2.new(0.45, -10, 1, 0)
	status.TextXAlignment = Enum.TextXAlignment.Right
	status.TextWrapped = false
	status.TextScaled = true
	local statusCap = Instance.new("UITextSizeConstraint")
	statusCap.MaxTextSize = Theme.type.small.size
	statusCap.MinTextSize = 8
	statusCap.Parent = status
	-- The box takes what the regions leave (their width settles a frame on).
	local function layField()
		local tw = tabs.AbsoluteSize.X / math.max(root.AbsoluteSize.X / W, 0.001)
		local x = math.floor(tw) + 10
		field.Position = UDim2.fromOffset(x, 0)
		field.Size = UDim2.fromOffset(math.max(leftW - x, m.searchMin), lineH)
	end
	layField()
	tabs:GetPropertyChangedSignal("AbsoluteSize"):Connect(layField)
	model.box(box)

	------------------------------------------------------------------
	-- The plates.
	------------------------------------------------------------------
	local n = math.max(#model.cards, 1)
	local cardW = math.max(math.floor(cardH * K.cardMin), math.floor((leftW - gap * (n - 1)) / n))
	local total = #model.cards * cardW + math.max(#model.cards - 1, 0) * gap
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Cards"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(bx - INSET, rowY - INSET)
	scroll.Size = UDim2.fromOffset(leftW + 2 * INSET, cardH + 2 * INSET)
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.CanvasSize = UDim2.fromOffset(total + 2 * INSET, 0)
	scroll.ScrollBarThickness = 0
	scroll.ScrollBarImageTransparency = 1
	scroll.Parent = root
	table.insert(shownPieces, scroll)
	local cards: { { key: string, card: ItemCard.Card } } = {}
	for i, c in model.cards do
		local card = DropCard.new(scroll, {
			width = cardW,
			height = cardH,
			name = string.upper(c.name),
			kind = "",
			color = K.glow,
			draw = c.draw,
			wide = true,
		})
		card.root.Name = "Card_" .. (if c.key == "" then "default" else c.key)
		card.root.Position = UDim2.fromOffset(INSET + (i - 1) * (cardW + gap), INSET)
		table.insert(cards, { key = c.key, card = card })
		model.tap(card.root, scroll, function()
			model.pick(c.key)
		end, card.press)
	end

	------------------------------------------------------------------
	-- The poster, the action its foot.
	------------------------------------------------------------------
	local poster = Make.frame(root, "Poster")
	poster.Position = UDim2.fromOffset(posterX, by)
	poster.Size = UDim2.fromOffset(posterW, bh)
	Make.solid(poster)
	table.insert(shownPieces, poster)
	local posterArt = Make.image(poster, "Art", Make.art.platesPoster)
	posterArt.Size = UDim2.fromScale(1, 1)
	local posterEdge = Make.image(poster, "Edge", Make.art.platesPosterEdge, Theme.color.text, 0.45)
	posterEdge.Size = UDim2.fromScale(1, 1)
	local posterPlate = plateBox(poster, "Plate", PLATE_AT.poster)
	local posterLean = bh * Make.art.platesPosterLean / Make.art.platesPosterSize.Y
	local headY = math.floor(bh * 0.1)
	local headSize = math.floor(math.min(bh * 0.085, posterW / (8 * 0.5)))
	local head = Make.text(poster, "Name", "", Theme.type.hero)
	head.TextSize = headSize
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.Position = UDim2.fromOffset(math.floor(posterLean * (1 - headY / bh)) + math.floor(posterW * 0.08), headY)
	head.Size = UDim2.fromOffset(math.floor(posterW * 0.6), headSize + 6)
	head.TextScaled = true
	local headCap = Instance.new("UITextSizeConstraint")
	headCap.MaxTextSize = headSize
	headCap.MinTextSize = 10
	headCap.Parent = head
	local headRegion = regionChip(poster)
	headRegion.AnchorPoint = Vector2.new(1, 0.5)
	headRegion.Position = UDim2.new(1, -math.floor(posterW * 0.07), 0, headY)

	local actionH = math.max(m.actionMin, math.floor(bh * K.actionH))
	local actionGap = math.max(4, math.floor(posterW * K.actionInset + 0.5))
	-- How far the action's own sides lean, and its foot on the poster.
	local actionLean = posterLean * actionH / bh
	local actionFoot = bh - actionGap
	-- As wide as the poster is between its sides, less the gap each side
	-- (its box also holds its own lean).
	local actionW = math.floor(posterW - posterLean - 2 * actionGap + actionLean)
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = actionW,
		height = actionH,
		style = {
			font = Theme.type.button.font,
			size = math.min(math.floor(actionH * 0.42), math.floor((actionW - 2 * actionLean - 12) / (ACTION_LETTERS * EM))),
		},
		poster = true,
		sound = "",
		onActivated = function()
			if not model.busy() then
				model.act()
			end
		end,
	})
	action.root.Name = "Action"
	-- (Its box's left is its foot's: the poster's side there, and the gap.)
	action.root.Position = UDim2.fromOffset(posterX + math.ceil(posterLean * (1 - actionFoot / bh)) + actionGap, by + actionFoot - actionH)
	table.insert(shownPieces, action.root)

	if model.intro then
		for i, piece in shownPieces do
			Motion.arrive(piece, Vector2.new(0, Theme.slide * 0.6), (i - 1) * 0.03)
		end
	end

	local drawn: string? = nil
	local function paint()
		local s = model.subject()
		name.Text = string.upper(s.name)
		-- A long plate's characters are drawn smaller, so they and the chip
		-- stay clear of the car.
		name.TextSize = math.min(nameSize, math.floor(leftW * K.nameW / (math.max(#s.name, 1) * EM)))
		head.Text = string.upper(s.name)
		region.Text = s.region
		headRegion.Text = s.region
		region.Visible = s.region ~= ""
		headRegion.Visible = s.region ~= ""
		tagWord.Text = s.tag
		tagWord.TextColor3 = if s.owned then Theme.color.owned else Theme.color.gold
		tagCoin.Visible = s.coin
		tag.Visible = s.tag ~= ""
		local sig = s.key .. "|" .. model.format
		if sig ~= drawn then
			local first = drawn == nil
			drawn = sig
			PlateStyles.draw(bannerPlate, s.key, model.format)
			PlateStyles.draw(posterPlate, s.key, model.format)
			if not first then
				Motion.arrive(posterPlate, Vector2.new(0, Theme.slide * 0.3))
			end
		end
		for _, c in cards do
			local st = model.state(c.key)
			c.card.set({ picked = st.picked, disabled = false, word = st.word, wordKind = st.kind })
		end
		local text, color = model.status()
		status.Text = text
		status.TextColor3 = color
		local f = model.foot()
		action.setKind(if f.enabled then "primary" else "secondary")
		action.setEnabled(f.enabled)
		action.setText(f.text)
	end
	paint()

	return { root = root, paint = paint }
end

return StorePlates
