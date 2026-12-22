--!strict
-- A pass's card as a leaning poster (the owner's pick of 2026-11-19, concept
-- store9/passes_h_breakout: "liks this but animate the purple smoke/car when
-- u click a little"). A parallelogram leaning as the store's banner does, a
-- gold outline round it; its painting across its top, the pass's name large
-- over the painting's foot; what it gives, a line each with an icon; and
-- BUY with its price along its foot, on every card (the owner's pick of
-- 2026-12-08, "A, cleaned up"; until then the picked card's alone, the
-- other standing back with its price). Things in the painting
-- can be layers of their own (2x CASH: its car and two clouds of tyre smoke,
-- all inside the card). Nothing on it moves. Like ItemCard it does not
-- listen for taps itself: the screen that owns it tracks the finger
-- (`press`).
--
-- Roblox cannot clip to a slant, so the card's fill, outline and painting
-- are pictures already cut to it (tools/concepts/passcard.swift), and the
-- card keeps their shape: `PassPoster.ASPECT` wide for its height.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Button = require(script.Parent:WaitForChild("Button"))

local PassPoster = {}

export type Line = { icon: string, text: string }
-- A thing in the painting that is a picture of its own: where its `anchor`
-- point stands in the card (shares of its width and height), how wide it is
-- (of the card's width) and its picture's shape. `under`: another picture
-- that goes where it goes but does not turn or grow (a car's shadow), in a
-- box given in shares of the layer's own. `flip`: mirrored left to right.
export type Layer = {
	name: string,
	image: string,
	x: number,
	y: number,
	w: number,
	aspect: number,
	anchor: Vector2,
	flip: Vector2?, -- the picture's size in pixels, to mirror it
	under: { image: string, box: Rect }?,
}
export type Props = {
	-- The card's box: `width` is `height * PassPoster.ASPECT`.
	width: number,
	height: number,
	title: string,
	scene: string,
	layers: { Layer }?,
	lines: { Line },
	-- BUY's height (a finger's, or a pointer's).
	buyHeight: number,
	onBuy: () -> (),
}
export type State = {
	picked: boolean,
	owned: boolean,
	-- BUY's words.
	buy: string,
	open: boolean?, -- owned, and still opens what it shows
}
export type Card = {
	root: Frame,
	buy: Button.Button,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	focus: (on: boolean) -> (),
}

-- The card's shape: tools/concepts/passcard.swift's 1024 x 912.
PassPoster.ASPECT = 1024 / 912

-- Measured off the concept (its picked card 618 x 492 in its box), as shares
-- of the card's height, and of its width where said.
local K = {
	-- The name: its foot, its size, and how far in from the card's leaning
	-- side everything on the card starts (of the width).
	titleFoot = 0.56,
	titleSize = 0.16,
	inset = 0.062,
	-- What it gives: the first line's middle, the lines' pitch and size.
	lineY = 0.65,
	linePitch = 0.077,
	lineSize = 0.058,
	-- A card with more lines than `few` (VIP's four) has its name and its
	-- lines higher, so that BUY, a finger high on a phone, fits under them.
	few = 2,
	many = { titleFoot = 0.475, titleSize = 0.125, lineY = 0.54, linePitch = 0.07 },
	-- BUY: this far inside the card's sides (of the width) and above its
	-- foot.
	buyInset = 0.035,
	buyFoot = 0.045,
	buyWord = 0.5,
	-- A card not picked: its outline this far from gold toward the hairline.
	dim = 0.5,
}

-- A capital's width in the display face, as a share of its size (PassCard's
-- measure).
local EM = 0.5

function PassPoster.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local lean = Make.bannerLean(h)
	-- The card's left side at `y`, from its box's left.
	local function leftAt(y: number): number
		return lean * (1 - y / h)
	end
	local function px(share: number): number
		return math.floor(h * share + 0.5)
	end
	local inset = math.floor(w * K.inset + 0.5)
	local many = #props.lines > K.few
	local titleFoot = if many then K.many.titleFoot else K.titleFoot
	local lineY = if many then K.many.lineY else K.lineY
	-- What a row across the card has to write in.
	local room = w - lean - 2 * inset

	-- (Placed by its middle.)
	local root = Make.frame(parent, "PassPoster")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)

	local function whole(name: string, image: string, color: Color3?, transparency: number?): ImageLabel
		local i = Make.image(root, name, image, color, transparency)
		i.Size = UDim2.fromScale(1, 1)
		return i
	end
	local fill = whole("Fill", Make.art.passCardFill, Theme.color.panel:Lerp(Theme.color.panelHi, 0.3), 0.03)
	Make.glass(fill)
	whole("Scene", props.scene)
	local edge = whole("Edge", Make.art.passCardEdge, Theme.color.gold)

	-- The painting's own pieces, over the outline (the smoke leaves the card).
	local layers: { Layer } = props.layers or {}
	for _, layer in layers do
		local lw = math.floor(w * layer.w + 0.5)
		local lh = math.floor(lw / layer.aspect + 0.5)
		local holder = Make.frame(root, layer.name)
		holder.AnchorPoint = layer.anchor
		holder.Position = UDim2.fromOffset(math.floor(w * layer.x + 0.5), math.floor(h * layer.y + 0.5))
		holder.Size = UDim2.fromOffset(lw, lh)
		local under = layer.under
		if under then
			local shadow = Make.image(holder, "Under", under.image)
			shadow.Position = UDim2.fromScale(under.box.Min.X, under.box.Min.Y)
			shadow.Size = UDim2.fromScale(under.box.Width, under.box.Height)
		end
		local image = Make.image(holder, "Image", layer.image)
		image.Size = UDim2.fromScale(1, 1)
		local flip = layer.flip
		if flip then
			image.ImageRectOffset = Vector2.new(flip.X, 0)
			image.ImageRectSize = Vector2.new(-flip.X, flip.Y)
		end
	end

	-- The name over the painting's foot.
	local titleSize = math.min(px(if many then K.many.titleSize else K.titleSize), math.floor(room * 0.78 / (math.max(#props.title, 1) * EM)))
	local title = Make.text(root, "Title", props.title, Theme.type.hero)
	title.TextSize = titleSize
	title.AnchorPoint = Vector2.new(0, 1)
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Position = UDim2.fromOffset(math.floor(leftAt(h * titleFoot)) + inset, px(titleFoot))
	title.Size = UDim2.fromOffset(0, titleSize)
	title.TextTruncate = Enum.TextTruncate.None

	-- What it gives. Every line the same size: the concept's, or what the
	-- longest line fits at.
	local longest = 1
	for _, line in props.lines do
		longest = math.max(longest, #line.text)
	end
	local lineSize = px(K.lineSize)
	lineSize = math.max(9, math.min(lineSize, math.floor((room - lineSize * 1.5) / (longest * EM))))
	local pitch = px(if many then K.many.linePitch else K.linePitch)
	for i, line in props.lines do
		local y = px(lineY) + (i - 1) * pitch
		local at = Make.frame(root, `Line{i}`)
		at.AnchorPoint = Vector2.new(0, 0.5)
		at.Position = UDim2.fromOffset(math.floor(leftAt(y)) + inset, y)
		at.Size = UDim2.fromOffset(room, pitch)
		local icon = Make.image(at, "Icon", line.icon, Theme.color.gold)
		icon.ScaleType = Enum.ScaleType.Fit
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.fromScale(0, 0.5)
		icon.Size = UDim2.fromOffset(lineSize, lineSize)
		local gap = math.floor(lineSize * 0.5)
		local words = Make.text(at, "Words", line.text, Theme.type.label)
		words.TextSize = lineSize
		words.Position = UDim2.fromOffset(lineSize + gap, 0)
		words.Size = UDim2.new(1, -(lineSize + gap), 1, 0)
	end

	-- BUY along the foot: the raised block every menu's action is, clear of
	-- the card's slanted sides at its top left and its foot right.
	local buyH = props.buyHeight
	local buyTop = h - px(K.buyFoot) - buyH
	local buyInset = math.floor(w * K.buyInset + 0.5)
	local buyX = math.ceil(leftAt(buyTop)) + buyInset
	local buyW = math.floor(w - lean * (buyTop + buyH) / h) - buyInset - buyX
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = buyW,
		height = buyH,
		style = { font = Theme.type.button.font, size = math.floor(buyH * K.buyWord) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = props.onBuy,
	})
	buy.root.Name = "Buy"
	buy.root.Position = UDim2.fromOffset(buyX, buyTop)

	-- A keyboard's focus rings the card in the light.
	local focused = false
	local last: State? = nil
	local function paint()
		local st = last
		if not st then
			return
		end
		edge.ImageColor3 = if focused then Theme.color.text
			elseif st.picked then Theme.color.gold
			else Theme.color.gold:Lerp(Theme.color.line, K.dim)
		buy.setKind(if st.owned then "secondary" else "primary")
		buy.setEnabled(not st.owned or st.open == true)
		buy.setText(st.buy)
	end

	return {
		root = root,
		buy = buy,
		set = function(st: State)
			last = st
			paint()
		end,
		-- (No dip under a finger: the card answers a tap by its outline.)
		press = function(_down: boolean) end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return PassPoster
