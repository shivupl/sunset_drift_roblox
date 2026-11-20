--!strict
-- A pass's card as a leaning poster (the owner's pick of 2026-11-19, concept
-- store9/passes_h_breakout: "liks this but animate the purple smoke/car when
-- u click a little"). A parallelogram leaning as the store's banner does, a
-- gold outline round it; its painting across its top, the pass's name large
-- over the painting's foot; what it gives, a line each with an icon; its
-- price; and, on the picked card, BUY along its foot. Things in the painting
-- can be layers of their own (2x CASH: its car and two clouds of tyre smoke,
-- the big one rising out past the card's top and side), and a tap kicks
-- them: `kick`. Like ItemCard it does not listen for taps itself: the screen
-- that owns it tracks the finger (`press`).
--
-- Roblox cannot clip to a slant, so the card's fill, outline and painting
-- are pictures already cut to it (tools/concepts/passcard.swift), and the
-- card keeps their shape: `PassPoster.ASPECT` wide for its height.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Button = require(script.Parent:WaitForChild("Button"))

local PassPoster = {}

export type Line = { icon: string, text: string }
-- What a tap does to a layer: it goes this far (shares of the card's width
-- and height), turns this many degrees and grows to this, over `out`
-- seconds, then comes back over `back`.
export type Kick = { dx: number, dy: number, turn: number, grow: number, out: number, back: number }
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
	kick: Kick?,
}
export type Props = {
	-- The card's box: `width` is `height * PassPoster.ASPECT`.
	width: number,
	height: number,
	label: string,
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
	-- The price, or what it is to you.
	word: string,
	owned: boolean,
	-- BUY's words.
	buy: string,
}
export type Card = {
	root: Frame,
	buy: Button.Button,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	focus: (on: boolean) -> (),
	-- The painting's layers answer a tap.
	kick: () -> (),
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
	labelSize = 0.05,
	labelGap = 0.02, -- of the width, from the name to PASS
	-- What it gives: the first line's middle, the lines' pitch and size.
	lineY = 0.638,
	linePitch = 0.069,
	lineSize = 0.047,
	-- A card with more lines than `priceRoom` (VIP's four) has its name
	-- higher and its lines closer, so that picked, BUY fits under them on a
	-- phone, where BUY is a finger high (0.16 of the card, the concept's
	-- 0.13): the concept shows BUY on the one-line card only.
	many = { titleFoot = 0.515, lineY = 0.585, linePitch = 0.054 },
	-- The price: its middle at the card's foot, or over BUY on the picked
	-- card when its lines leave room (`priceRoom`: this many lines at most).
	priceFoot = 0.925,
	priceSize = 0.078,
	priceRoom = 2,
	-- BUY: this far inside the card's sides (of the width) and above its
	-- foot, and the gap the price keeps over it.
	buyInset = 0.04,
	buyFoot = 0.045,
	buyGap = 0.022,
	buyWord = 0.5,
	-- A card not picked stands back: this size, its outline this far from
	-- gold toward the hairline.
	back = 0.95,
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
	local many = #props.lines > K.priceRoom
	local titleFoot = if many then K.many.titleFoot else K.titleFoot
	local lineY = if many then K.many.lineY else K.lineY
	local linePitch = if many then K.many.linePitch else K.linePitch
	-- What a row across the card has to write in.
	local room = w - lean - 2 * inset

	-- (Placed by its middle: a card not picked stands back about it.)
	local root = Make.frame(parent, "PassPoster")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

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
	type Moving = { holder: Frame, image: ImageLabel, scale: UIScale, home: UDim2, kick: Kick }
	local moving: { Moving } = {}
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
		-- (The picture turns and grows in its holder, about the layer's
		-- anchor; the holder only goes, so what is under it stays flat.)
		local image = Make.image(holder, "Image", layer.image)
		image.AnchorPoint = layer.anchor
		image.Position = UDim2.fromScale(layer.anchor.X, layer.anchor.Y)
		image.Size = UDim2.fromScale(1, 1)
		local flip = layer.flip
		if flip then
			image.ImageRectOffset = Vector2.new(flip.X, 0)
			image.ImageRectSize = Vector2.new(-flip.X, flip.Y)
		end
		local kick = layer.kick
		if kick then
			table.insert(moving, { holder = holder, image = image, scale = Make.scale(image), home = holder.Position, kick = kick })
		end
	end

	-- The name over the painting's foot, PASS small beside it.
	local titleSize = math.min(px(K.titleSize), math.floor(room * 0.78 / (math.max(#props.title, 1) * EM)))
	local head = Make.frame(root, "Head")
	head.AnchorPoint = Vector2.new(0, 1)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Position = UDim2.fromOffset(math.floor(leftAt(h * titleFoot)) + inset, px(titleFoot))
	head.Size = UDim2.fromOffset(0, titleSize)
	local row = Make.list(head, false, math.floor(w * K.labelGap + 0.5))
	row.VerticalAlignment = Enum.VerticalAlignment.Bottom
	local title = Make.text(head, "Title", props.title, Theme.type.hero)
	title.LayoutOrder = 1
	title.TextSize = titleSize
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, titleSize)
	title.TextTruncate = Enum.TextTruncate.None
	local labelSize = math.max(10, px(K.labelSize))
	local label = Make.text(head, "Label", props.label, Theme.type.label, Theme.color.textDim)
	label.LayoutOrder = 2
	label.TextSize = labelSize
	label.AutomaticSize = Enum.AutomaticSize.X
	-- (Its letters' feet on the name's: a smaller face sits higher in a box
	-- of the name's height.)
	label.Size = UDim2.fromOffset(0, labelSize + math.floor(titleSize * 0.12))
	label.TextYAlignment = Enum.TextYAlignment.Top
	label.TextTruncate = Enum.TextTruncate.None

	-- What it gives. Every line the same size: the concept's, or what the
	-- longest line fits at.
	local longest = 1
	for _, line in props.lines do
		longest = math.max(longest, #line.text)
	end
	local lineSize = px(K.lineSize)
	lineSize = math.max(9, math.min(lineSize, math.floor((room - lineSize * 1.5) / (longest * EM))))
	local pitch = px(linePitch)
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

	-- BUY along the foot, its sides parallel to the card's.
	local buyH = props.buyHeight
	local buyTop = h - px(K.buyFoot) - buyH
	local buyInset = math.floor(w * K.buyInset + 0.5)
	local buyW = math.floor(w - lean - 2 * buyInset)
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = buyW,
		height = buyH,
		style = { font = Theme.type.button.font, size = math.floor(buyH * K.buyWord) },
		banner = true,
		sound = "",
		onActivated = props.onBuy,
	})
	buy.root.Name = "Buy"
	-- (Its box's left is its foot's: the card's side at BUY's foot.)
	buy.root.Position = UDim2.fromOffset(math.ceil(leftAt(buyTop + buyH)) + buyInset, buyTop)

	local priceSize = px(K.priceSize)
	local price = Make.text(root, "Price", "", Theme.type.numberBig, Theme.color.gold)
	price.TextSize = priceSize
	price.AnchorPoint = Vector2.new(0.5, 0.5)
	price.Size = UDim2.fromOffset(w - lean, priceSize + 4)
	price.TextXAlignment = Enum.TextXAlignment.Center
	-- The price's middle over BUY, where the lines leave it room.
	local overBuy = buyTop - px(K.buyGap) - priceSize / 2
	local fits = not many
	local function priceAt(y: number)
		price.Position = UDim2.fromOffset(math.floor(leftAt(y) + (w - lean) / 2), math.floor(y))
	end

	-- A keyboard's focus rings the card in the light.
	local focused = false
	local last: State? = nil
	local stood: boolean? = nil
	local function paint()
		local st = last
		if not st then
			return
		end
		edge.ImageColor3 = if focused then Theme.color.text
			elseif st.picked then Theme.color.gold
			else Theme.color.gold:Lerp(Theme.color.line, K.dim)
		buy.root.Visible = st.picked
		buy.setKind(if st.owned then "secondary" else "primary")
		buy.setEnabled(not st.owned)
		buy.setText(st.buy)
		-- Picked, BUY says the price; the price itself stays only where
		-- there is room over it.
		price.Visible = not st.picked or fits
		priceAt(if st.picked then overBuy else h * K.priceFoot)
		price.Text = if st.owned then `✓ {st.word}` else st.word
		price.TextColor3 = if st.owned then Theme.color.owned else Theme.color.gold
		-- The picked card stands forward.
		if stood ~= st.picked then
			local to = if st.picked then 1 else K.back
			if stood == nil then
				scale.Scale = to
			else
				Motion.play(scale, Theme.motion.pick, { Scale = to })
			end
			stood = st.picked
		end
	end

	-- A tap's answer: each layer goes out fast and comes back slow, from
	-- wherever the last tap left it.
	local kicked = 0
	local function kick()
		if Motion.calm() or #moving == 0 then
			return
		end
		kicked += 1
		local mine = kicked
		for _, m in moving do
			local k = m.kick
			local out = TweenInfo.new(k.out, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			TweenService:Create(m.holder, out, {
				Position = m.home + UDim2.fromOffset(math.floor(w * k.dx + 0.5), math.floor(h * k.dy + 0.5)),
			}):Play()
			TweenService:Create(m.image, out, { Rotation = k.turn }):Play()
			TweenService:Create(m.scale, out, { Scale = k.grow }):Play()
			task.delay(k.out, function()
				if mine ~= kicked or not m.holder.Parent then
					return
				end
				local back = TweenInfo.new(k.back, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				TweenService:Create(m.holder, back, { Position = m.home }):Play()
				TweenService:Create(m.image, back, { Rotation = 0 }):Play()
				TweenService:Create(m.scale, back, { Scale = 1 }):Play()
			end)
		end
	end

	return {
		root = root,
		buy = buy,
		set = function(st: State)
			last = st
			paint()
		end,
		-- (No dip under a finger: the card answers a tap by standing forward
		-- and by its painting.)
		press = function(_down: boolean) end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
		kick = kick,
	}
end

return PassPoster
