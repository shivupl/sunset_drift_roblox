--!strict
-- A pass's card (the owner's pick of 2026-11-12, concept store_passes_A,
-- "match it 1:1"). A thin strip of the pass's colour along the top; under
-- it a darker head with a painted picture at its leading end, fading out
-- toward the name big beside it; what it gives, a line each with an icon;
-- its price along the foot, its bottom corner cut. Like ItemCard it does not listen for taps itself: the screen
-- that owns it tracks the finger (`press`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local PassCard = {}

export type Line = { icon: string, text: string }
export type Props = {
	width: number,
	height: number,
	-- Small, under the name: PASS.
	label: string,
	title: string,
	-- The strip along the top.
	color: Color3,
	-- The picture, and the part of it shown (its pixels; all of it if nil).
	art: string,
	artRect: Rect?,
	lines: { Line },
	rtl: boolean?,
}
export type State = {
	picked: boolean,
	-- The price, or what it is to you.
	word: string,
	owned: boolean,
}
export type Card = {
	root: Frame,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	focus: (on: boolean) -> (),
}

-- The card measured off the concept (store_passes_A: a card 465 x 353), as
-- shares of its width and height, so a phone's card and a PC's keep its
-- proportions.
local K = {
	strip = 6 / 353, -- the colour along the top
	artW = 205 / 465, -- the art's box, from the card's top left corner
	artH = 155 / 353, -- under the strip
	titleY = 72 / 353, -- the name's middle
	titleSize = 56 / 353,
	labelY = 110 / 353, -- PASS, under it
	labelSize = 21 / 353,
	lineY = 192 / 353, -- the first line's middle
	linePitch = 30 / 353,
	lineSize = 22 / 353,
	lineX = 22 / 465,
	priceY = 322 / 353,
	priceSize = 32 / 353,
	tick = 24 / 353,
	cutW = 24 / 465, -- the bottom right corner, cut off on a steep slant
	cutH = 61 / 353,
}

-- A capital's width in the display face, as a share of its size (Roboto
-- Condensed bold italic, measured on screen 2026-11-12: 31 letters of size
-- 14 ran 205 px), for fitting a line without waiting on a measure.
local EM = 0.5

function PassCard.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local rtl = props.rtl == true
	local align = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local function px(share: number): number
		return math.floor(h * share + 0.5)
	end
	local function X(x: number, width: number): number
		return if rtl then w - x - width else x
	end

	local root = Make.frame(parent, "PassCard", Theme.color.panelHi, 0)
	root.Size = UDim2.fromOffset(w, h)
	root.ClipsDescendants = true
	Make.solid(root)
	Make.corner(root, Theme.radius.sm)
	-- No outline at rest (the concept's cards have none, and one would run
	-- on round the cut corner); a keyboard's focus rings the card.
	local edge = Make.stroke(root, Theme.color.text, Theme.stroke.picked, 0)
	edge.Enabled = false
	local scale = Make.scale(root)

	local stripH = math.max(3, px(K.strip))
	local artW, artH = math.floor(w * K.artW), px(K.artH)
	-- The card's head, a step darker than its body: the picture at its
	-- leading end, fading out toward the name.
	local head = Make.frame(root, "Head", Theme.color.panel:Lerp(Theme.color.panelHi, 0.35), 0)
	head.Position = UDim2.fromOffset(0, stripH)
	head.Size = UDim2.new(1, 0, 0, artH)
	local art = Make.image(root, "Art", props.art)
	art.ScaleType = Enum.ScaleType.Crop
	local rect = props.artRect
	if rect then
		art.ImageRectOffset = rect.Min
		art.ImageRectSize = Vector2.new(rect.Width, rect.Height)
	end
	art.Position = UDim2.fromOffset(X(0, artW), stripH)
	art.Size = UDim2.fromOffset(artW, artH)
	local fade = Instance.new("UIGradient")
	fade.Rotation = if rtl then 180 else 0
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.78, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = art
	local strip = Make.frame(root, "Strip", Color3.new(1, 1, 1), 0)
	strip.Size = UDim2.new(1, 0, 0, stripH)
	local shade = Instance.new("UIGradient")
	shade.Color = ColorSequence.new(props.color, props.color:Lerp(Theme.color.line, 0.45))
	shade.Parent = strip

	local textX = artW + px(0.01)
	local textW = w - textX - px(0.08)
	-- The name at the concept's size, smaller where the card is too narrow
	-- for it at that (a PC's taller card).
	local titleSize = math.min(px(K.titleSize), math.floor(textW / (math.max(#props.title, 1) * EM)))
	local title = Make.text(root, "Title", props.title, Theme.type.hero)
	title.TextSize = titleSize
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromOffset(X(textX, textW), px(K.titleY))
	title.Size = UDim2.fromOffset(textW, titleSize + 4)
	title.TextXAlignment = align
	local label = Make.text(root, "Label", props.label, Theme.type.label, Theme.color.textDim)
	label.TextSize = math.max(10, px(K.labelSize))
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.fromOffset(X(textX, textW), px(K.labelY))
	label.Size = UDim2.fromOffset(textW, px(K.labelSize) + 4)
	label.TextXAlignment = align

	local tickS = math.max(14, px(K.tick))
	local tick = Make.text(root, "Tick", "✓", Theme.type.title, Theme.color.owned)
	tick.TextSize = tickS
	tick.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	tick.Position = UDim2.new(if rtl then 0 else 1, if rtl then px(0.03) else -px(0.03), 0, stripH + px(0.03))
	tick.Size = UDim2.fromOffset(tickS + 4, tickS + 4)
	tick.TextXAlignment = Enum.TextXAlignment.Center

	-- What it gives.
	local lineX = math.floor(w * K.lineX)
	local pitch = px(K.linePitch)
	-- Every line the same size: the concept's, or what the longest line fits
	-- at.
	local longest = 1
	for _, line in props.lines do
		longest = math.max(longest, #line.text)
	end
	local lineRoom = w - 2 * lineX - px(K.lineSize) * 1.45
	local lineSize = math.max(9, math.min(px(K.lineSize), math.floor(lineRoom / (longest * EM))))
	for i, line in props.lines do
		local row = Make.frame(root, `Line{i}`)
		row.AnchorPoint = Vector2.new(0, 0.5)
		row.Position = UDim2.fromOffset(lineX, px(K.lineY) + (i - 1) * pitch)
		row.Size = UDim2.fromOffset(w - 2 * lineX, pitch)
		local iconS = lineSize
		local icon = Make.image(row, "Icon", line.icon, Theme.color.gold)
		icon.ScaleType = Enum.ScaleType.Fit
		icon.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0.5)
		icon.Position = UDim2.new(if rtl then 1 else 0, 0, 0.5, 0)
		icon.Size = UDim2.fromOffset(iconS, iconS)
		local gap = math.floor(iconS * 0.45)
		local words = Make.text(row, "Words", line.text, Theme.type.label)
		words.TextSize = lineSize
		words.Position = UDim2.fromOffset(if rtl then 0 else iconS + gap, 0)
		words.Size = UDim2.new(1, -(iconS + gap), 1, 0)
		words.TextXAlignment = align
	end

	local priceSize = px(K.priceSize)
	local price = Make.text(root, "Price", "", Theme.type.numberBig, Theme.color.gold)
	price.TextSize = priceSize
	price.AnchorPoint = Vector2.new(0, 0.5)
	price.Position = UDim2.fromOffset(0, px(K.priceY))
	price.Size = UDim2.new(1, 0, 0, priceSize + 4)
	price.TextXAlignment = Enum.TextXAlignment.Center

	-- The cut corner: a triangle of the panel's colour over the card's own
	-- (Roblox clips to boxes, not to a slant).
	local cutW, cutH = math.max(6, math.floor(w * K.cutW + 0.5)), px(K.cutH)
	local cut = Make.image(root, "Cut", Make.art.cornerCut, Theme.color.ground:Lerp(Theme.color.panel, 0.6))
	cut.AnchorPoint = Vector2.new(if rtl then 0 else 1, 1)
	cut.Position = UDim2.new(if rtl then 0 else 1, if rtl then -1 else 1, 1, 1)
	cut.Size = UDim2.fromOffset(cutW, cutH)

	local focused = false
	local last: State? = nil
	local function paint()
		local st = last
		if not st then
			return
		end
		-- The concept marks the picked card by BUY under it and nothing on
		-- the card; a keyboard's focus still rings it.
		edge.Enabled = focused
		tick.Visible = st.owned
		price.Text = if st.owned then `✓ {st.word}` else st.word
		price.TextColor3 = if st.owned then Theme.color.owned else Theme.color.gold
	end

	return {
		root = root,
		-- Picked is the light outline alone: the cards stand either side of
		-- a divider, with BUY under the picked one, so neither steps out.
		set = function(st: State)
			last = st
			paint()
		end,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return PassCard
