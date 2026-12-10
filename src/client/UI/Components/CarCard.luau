--!strict
-- A car's card in the car menu's strip, as the owner's pick of 2026-11-12
-- draws it (concept cars_polish_G; cars_C's upright card before it): a
-- slanted pane of smoked glass, the car's picture in its upper part, its
-- name in capitals at the bottom left and its price with the coin at the
-- bottom right. The car you are in says IN USE with a green tick in the top
-- corner; one you own shows the tick alone; a starred one a gold star in the
-- other corner. The picked card is lighter, in a gold outline. Like ItemCard
-- it does not listen for taps itself: the screen that owns the strip tracks
-- the finger (`press`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Fade = require(UI:WaitForChild("Fade"))

local CarCard = {}

-- What the bottom corner says: a cash price, IN USE (the car you are in),
-- or nothing (owned: the tick says it).
export type WordKind = "price" | "use" | "none"
export type State = {
	picked: boolean,
	word: string,
	wordKind: WordKind,
	owned: boolean,
	starred: boolean?,
}
export type Props = {
	width: number,
	height: number,
	name: string,
	-- Its picture; without one, a block of its paint.
	image: string?,
	paint: Color3?,
	rtl: boolean?,
	-- Not a car: the card that opens the dealership, a gold + where a car's
	-- picture stands (the owner, 2026-11-13: "there should be a + button
	-- from where you can click and then browse other cars in a dealership").
	plus: boolean?,
	-- The picked card as the light block with dark words, SELECTED in its
	-- top corner (the dealership, concept dealer_F_turntable; the owner,
	-- 2026-11-17: "why does it looks so so bad ... until its 1:1"). The car
	-- menu keeps its lighter pane in a gold outline.
	invert: boolean?,
	-- The pane washed with dusk: the rose of the car menu's painted bar at
	-- its top, falling to the pane's own colour (DUSK). Stands where the
	-- concept (mycars_h_bar_panorama) gave each card a sunset painting, which
	-- the owner took out, 2026-11-20: "remove the the images for the smaller
	-- boxes. but something else". A gradient, no picture.
	dusk: boolean?,
	-- The pane's backdrop, one of BACKS (nil: `dusk` above, or plain glass).
	-- The owner, 2026-12-11: "come up with some alternate better designed
	-- backdrops for the cars panels/boxes. smoething subtle/light".
	back: string?,
	-- How the + card is drawn, one of PLUSES (nil: the bare +). It carries
	-- no words in any of them (the owner, same day: "the + panel make it
	-- differnt and remove text").
	plusLook: string?,
	-- Rounder corners (Make.card's), as the car menu's blocks have.
	round: boolean?,
}
export type Card = {
	root: Frame,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	pop: () -> (),
	focus: (on: boolean) -> (),
}

-- The card measured off the concept (cars_polish_G: a card 285 x 150 with
-- its lean), as shares of its height.
local K = {
	name = 30 / 150, -- the name's size
	line = 128 / 150, -- the middle of the line the name and the price stand on
	word = 22 / 150, -- the price's size
	coin = 19 / 150,
	use = 20 / 150, -- IN USE's size
	tick = 22 / 150,
	top = 20 / 150, -- the middle of the top corner's line
	photoY = 0.44, -- the picture's middle
	photoH = 0.6,
	photoW = 0.6, -- of the card's width
	pad = 9 / 150, -- from the slanted side to the words
}
-- The pane: a panel's dark violet, a little see-through so the road shows
-- in it; the picked one a step toward the light block and all but solid.
-- `edge`: how see-through its pale outline is (the picked one's is gold,
-- solid).
local GLASS = { idle = 0.1, picked = 0.04, lift = 0.2, edge = 0.62 }
-- The pane's shade: solid at its foot, where the words are, a little
-- clearer toward its top.
local FALL = { top = 0.14, foot = 0 }
-- The dusk wash: the bar's painting's sky down the pane, its orange at the
-- top, its rose by `midAt` and the pane's own colour from `at` on, so the
-- name's line stays on plain dark. Both colours are the painting's, a step
-- darker (as painted, the whole card went pink: first build, 2026-11-20).
local DUSK = { top = Color3.fromRGB(196, 92, 70), mid = Color3.fromRGB(128, 52, 86), midAt = 0.3, at = 0.68 }
-- The backdrops a car's pane can wear while the owner chooses (the car
-- menu's CARD chip; ids in the order it steps through them). All keep the
-- foot, where the name stands, on the pane's plain dark.
--   dusk     the wash above
--   glass    clear smoked glass: no colour, clearer toward its top
--   frost    pale light let in at the top, falling to the dark by `at`
--   spot     the plain pane with a soft sand-gold light under the car
--   horizon  dark above, a low band of ember behind the car's wheels
CarCard.BACKS = { "dusk", "glass", "frost", "spot", "horizon" }
local BACK = {
	-- How see-through the glass is at rest and picked, and at its top.
	glass = { idle = 0.2, picked = 0.08, top = 0.34 },
	-- The pale: this far from the pane's colour toward the text's cream,
	-- this see-through at the top.
	frost = { pale = 0.5, sheer = 0.6, at = 0.64 },
	-- The light (Make.art.glow): its width of the card's, its height of the
	-- card's, its middle down the card, and how see-through.
	spot = { w = 0.95, h = 0.62, y = 0.6, sheer = 0.7 },
	-- The band: its colour (the dusk's, between its orange and its rose, a
	-- step darker), where it starts, peaks and ends down the pane.
	horizon = { band = Color3.fromRGB(142, 64, 72), from = 0.3, peak = 0.6, to = 0.8 },
}
-- The + card's looks (the car menu's PLUS chip):
--   plus   the pane the cars have, a sand-gold + in its middle
--   disc   that pane, the + in the gold's own ink (white) on a gold disc
--   ghost  no pane: a sand-gold outline and +, an empty place in the row
--   gold   the whole card the store's gold, as DEALERSHIP is, the + white
--   slim   `ghost`, on a card about as wide as it is tall (the screen
--          gives it that width: CarCard.plusWidth)
CarCard.PLUSES = { "plus", "disc", "ghost", "gold", "slim" }
local PLUS = {
	arm = 0.34, -- the +'s arm to arm, of the card's height
	thick = 0.07, -- its bars' thickness, of the card's height
	disc = 0.52, -- the disc across, of the card's height
	ghostEdge = 0.3, -- how see-through the ghost's outline is
	slim = 0.9, -- the slim card's width, of its height (its lean besides)
	fade = "gold", -- the store's colour the disc and the gold card wear
}
-- How wide the + card is for its look: the cars' width but for `slim`.
function CarCard.plusWidth(look: string?, width: number, height: number): number
	if look == "slim" then
		return math.floor(height * PLUS.slim) + Make.lean(height)
	end
	return width
end

-- The inverted picked card's cream (the concept's, read off its pixels) and
-- how large SELECTED is, of the card's height.
local CREAM = Color3.fromHex("#F4E8CC")
local FLAG = 17 / 150

function CarCard.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local rtl = props.rtl == true
	local function px(share: number): number
		return math.floor(h * share + 0.5)
	end
	local lean = Make.lean(h)
	local pad = px(K.pad)
	local plusLook = if props.plus then props.plusLook or "plus" else nil
	-- A car's backdrop; the + card keeps the plain pane.
	local backLook: string? = if props.plus then nil elseif props.back then props.back elseif props.dusk then "dusk" else nil

	local root = Make.frame(parent, "CarCard")
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	local function pane(name: string, color: Color3, sheer: number, outline: boolean): ImageLabel
		if props.round then
			return Make.card(root, name, h, color, sheer, outline)
		end
		return Make.panel(root, name, h, color, sheer, outline)
	end
	local back = pane("Back", Theme.color.panel, GLASS.idle, false)
	back.Size = UDim2.fromScale(1, 1)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new(FALL.top, FALL.foot)
	fall.Parent = back
	local edge = pane("Edge", Theme.color.text, GLASS.edge, true)
	edge.Size = UDim2.fromScale(1, 1)
	edge.ZIndex = 3
	if backLook == "spot" then
		local spot = Make.image(root, "Spot", Make.art.glow, Theme.color.gold, BACK.spot.sheer)
		spot.AnchorPoint = Vector2.new(0.5, 0.5)
		spot.Position = UDim2.fromOffset(math.floor(w / 2), px(BACK.spot.y))
		spot.Size = UDim2.fromOffset(math.floor(w * BACK.spot.w), px(BACK.spot.h))
	end

	-- The slanted sides, at a height: how far in the left one stands and
	-- how far in the right one, from the card's box.
	local function leftAt(y: number): number
		return math.floor(lean * (1 - y / h))
	end
	local function rightAt(y: number): number
		return math.floor(lean * (y / h))
	end

	local photoH = px(K.photoH)
	local photoY = px(K.photoY)
	if props.image then
		local photo = Make.image(root, "Photo", props.image)
		photo.ScaleType = Enum.ScaleType.Fit
		photo.AnchorPoint = Vector2.new(0.5, 0.5)
		photo.Position = UDim2.fromOffset(math.floor(w / 2), photoY)
		photo.Size = UDim2.fromOffset(math.floor(w * K.photoW), photoH)
		photo.ZIndex = 2
	elseif props.plus then
		-- The +, two bars in the card's middle (it has no words to leave
		-- room for), on a gold disc in `disc`.
		local tone = Fade.named(PLUS.fade)
		local onGold = plusLook == "disc" or plusLook == "gold"
		local mid = Make.frame(root, "Plus")
		mid.AnchorPoint = Vector2.new(0.5, 0.5)
		mid.Position = UDim2.fromOffset(math.floor(w / 2), math.floor(h / 2))
		mid.ZIndex = 2
		local across = px(if plusLook == "disc" then PLUS.disc else PLUS.arm)
		mid.Size = UDim2.fromOffset(across, across)
		if plusLook == "disc" then
			mid.BackgroundTransparency = 0
			mid.BackgroundColor3 = Color3.new(1, 1, 1)
			Make.corner(mid, Theme.radius.pill)
			local g = Instance.new("UIGradient")
			g.Rotation = tone.turn
			g.Color = ColorSequence.new(tone.top, tone.foot)
			g.Parent = mid
		end
		local arm = px(PLUS.arm)
		local thick = math.max(3, px(PLUS.thick))
		for _, flat in { true, false } do
			local bar = Make.frame(mid, if flat then "Flat" else "Upright", if onGold then tone.ink else Theme.color.gold, 0)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = if flat then UDim2.fromOffset(arm, thick) else UDim2.fromOffset(thick, arm)
			bar.ZIndex = 2
			Make.corner(bar, Theme.radius.pill)
		end
	else
		local block = Make.frame(root, "Paint", props.paint or Theme.color.line, 0)
		block.AnchorPoint = Vector2.new(0.5, 0.5)
		block.Position = UDim2.fromOffset(math.floor(w / 2), photoY)
		block.Size = UDim2.fromOffset(math.floor(w * 0.4), math.floor(photoH * 0.5))
		block.ZIndex = 2
		Make.corner(block, Theme.radius.sm)
	end

	-- The foot's line: the name from the near side, the price from the far.
	local lineY = px(K.line)
	local nameS = math.max(12, px(K.name))
	local nearIn = leftAt(lineY + nameS / 2) + pad
	local farIn = rightAt(lineY + nameS / 2) + pad
	local name = Make.text(root, "Name", string.upper(props.name), Theme.type.title)
	name.AnchorPoint = Vector2.new(0, 1)
	name.ZIndex = 4
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	name.TextYAlignment = Enum.TextYAlignment.Bottom
	-- A long name shrinks to its room rather than being cut, and the
	-- longest (Krown Vik Fleet beside its price) takes two lines, up from
	-- the foot's line: the room is what the price leaves (paint), a line
	-- and a half high.
	name.TextScaled = true
	name.Visible = not props.plus
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = nameS
	cap.MinTextSize = 9
	cap.Parent = name

	local wordS = math.max(11, px(K.word))
	local coinS = math.max(10, px(K.coin))
	local price = Make.frame(root, "Price")
	price.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
	price.Position = UDim2.fromOffset(if rtl then nearIn else w - farIn, lineY)
	price.AutomaticSize = Enum.AutomaticSize.X
	price.Size = UDim2.fromOffset(0, wordS + 4)
	price.ZIndex = 4
	Make.list(price, false, 3, not rtl)
	local word = Make.text(price, "Word", "", Theme.type.numberBig, Theme.color.gold)
	word.LayoutOrder = if rtl then 2 else 1
	word.TextSize = wordS
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, wordS + 4)
	word.TextTruncate = Enum.TextTruncate.None
	local coin = Make.image(price, "Coin", Make.art.coin)
	coin.LayoutOrder = if rtl then 1 else 2
	coin.Size = UDim2.fromOffset(coinS, coinS)

	-- The top corner on the far side: IN USE and the tick.
	local topY = px(K.top)
	local tickS = math.max(11, px(K.tick))
	local useS = math.max(10, px(K.use))
	local marks = Make.frame(root, "Marks")
	marks.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
	marks.Position = UDim2.fromOffset(if rtl then leftAt(topY) + pad else w - rightAt(topY) - pad, topY)
	marks.AutomaticSize = Enum.AutomaticSize.X
	marks.Size = UDim2.fromOffset(0, tickS + 2)
	marks.ZIndex = 4
	Make.list(marks, false, 4, not rtl)
	local use = Make.text(marks, "Use", "", Theme.type.label, Theme.color.owned)
	use.LayoutOrder = if rtl then 2 else 1
	use.TextSize = useS
	use.AutomaticSize = Enum.AutomaticSize.X
	use.Size = UDim2.fromOffset(0, tickS + 2)
	use.TextTruncate = Enum.TextTruncate.None
	-- The tick on a green disc.
	local disc = Make.frame(marks, "Tick", Theme.color.owned, 0)
	disc.LayoutOrder = if rtl then 1 else 2
	disc.Size = UDim2.fromOffset(tickS, tickS)
	Make.corner(disc, Theme.radius.pill)
	local tick = Make.text(disc, "Mark", "✓", Theme.type.title, Theme.color.ink)
	tick.TextSize = math.floor(tickS * 0.78)
	tick.Size = UDim2.fromScale(1, 1)
	tick.TextXAlignment = Enum.TextXAlignment.Center
	tick.TextTruncate = Enum.TextTruncate.None

	-- The top corner on the near side: the star of a starred car.
	local star = Make.text(root, "Star", "★", Theme.type.title, Theme.color.gold)
	star.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0.5)
	star.Position = UDim2.fromOffset(if rtl then w - rightAt(topY) - pad else leftAt(topY) + pad, topY)
	star.TextSize = tickS
	star.Size = UDim2.fromOffset(tickS + 2, tickS + 2)
	star.TextXAlignment = Enum.TextXAlignment.Center
	star.TextTruncate = Enum.TextTruncate.None
	star.ZIndex = 4

	-- SELECTED, in the top far corner of an inverted picked card.
	local flag: TextLabel? = nil
	if props.invert then
		local f = Make.text(root, "Selected", "SELECTED", Theme.type.label, Theme.color.ink)
		f.TextSize = math.max(9, px(FLAG))
		f.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
		f.Position = UDim2.fromOffset(if rtl then leftAt(topY) + pad else w - rightAt(topY) - pad, topY)
		f.Size = UDim2.fromOffset(math.floor(w * 0.6), tickS + 2)
		f.TextXAlignment = if rtl then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
		f.TextTruncate = Enum.TextTruncate.None
		f.ZIndex = 4
		f.Visible = false
		flag = f
	end

	local focused = false
	local last: State? = nil
	local function paint()
		local s = last
		if not s then
			return
		end
		local picked = s.picked
		local light = picked and props.invert == true
		local ground = if picked then Theme.color.panel:Lerp(Theme.color.text, GLASS.lift) else Theme.color.panel
		local look = if light then nil else backLook
		local sheer = if picked then GLASS.picked else GLASS.idle
		local fallSheer = NumberSequence.new(FALL.top, FALL.foot)
		if look == "dusk" then
			-- The gradient carries the colours; the picture stays white.
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, DUSK.top),
				ColorSequenceKeypoint.new(DUSK.midAt, DUSK.mid),
				ColorSequenceKeypoint.new(DUSK.at, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
		elseif look == "frost" then
			local f = BACK.frost
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, ground:Lerp(Theme.color.text, f.pale)),
				ColorSequenceKeypoint.new(f.at, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
			fallSheer = NumberSequence.new({
				NumberSequenceKeypoint.new(0, f.sheer),
				NumberSequenceKeypoint.new(f.at, FALL.foot),
				NumberSequenceKeypoint.new(1, FALL.foot),
			})
		elseif look == "horizon" then
			local z = BACK.horizon
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, ground),
				ColorSequenceKeypoint.new(z.from, ground),
				ColorSequenceKeypoint.new(z.peak, z.band),
				ColorSequenceKeypoint.new(z.to, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
		else
			back.ImageColor3 = if light then CREAM else ground
			fall.Color = ColorSequence.new(Color3.new(1, 1, 1))
			if look == "glass" then
				sheer = if picked then BACK.glass.picked else BACK.glass.idle
				fallSheer = NumberSequence.new(BACK.glass.top, FALL.foot)
			end
		end
		fall.Transparency = fallSheer
		back.ImageTransparency = if light then 0 else sheer
		fall.Enabled = not light
		edge.ImageColor3 = if picked and not focused then Theme.color.gold else Theme.color.text
		edge.ImageTransparency = if picked or focused then 0 else GLASS.edge
		if plusLook == "ghost" or plusLook == "slim" then
			-- No pane: the outline in sand gold.
			back.ImageTransparency = 1
			edge.ImageColor3 = if focused then Theme.color.text else Theme.color.gold
			edge.ImageTransparency = if focused then 0 else PLUS.ghostEdge
		elseif plusLook == "gold" then
			local tone = Fade.named(PLUS.fade)
			back.ImageColor3 = Color3.new(1, 1, 1)
			back.ImageTransparency = 0
			fall.Rotation = tone.turn
			fall.Color = ColorSequence.new(tone.top, tone.foot)
			fall.Transparency = NumberSequence.new(0)
			edge.ImageTransparency = if focused then 0 else 1
		end
		name.TextColor3 = if light then Theme.color.ink else Theme.color.text
		word.TextColor3 = if light then Theme.color.goldInk else Theme.color.gold
		local f = flag
		if f then
			f.Visible = light
		end
		marks.Visible = s.owned
		use.Visible = s.wordKind == "use"
		use.Text = if s.wordKind == "use" then s.word else ""
		star.Visible = s.starred == true
		local priced = s.wordKind == "price"
		price.Visible = priced
		word.Text = if priced then s.word else ""
		-- The price's width, by its letters (it lays out a frame later, and
		-- the name's room is wanted now): a numeral is about half its size
		-- wide in this face.
		local priceW = if priced then math.ceil(#s.word * wordS * 0.46) + coinS + 7 else 0
		local room = math.max(w - nearIn - farIn - priceW, 20)
		name.Size = UDim2.fromOffset(room, math.floor(nameS * 1.5))
		name.Position = UDim2.fromOffset(if rtl then w - farIn - room else nearIn, lineY + math.floor(nameS / 2) + 1)
	end

	return {
		root = root,
		set = function(s: State)
			last = s
			paint()
		end,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
		pop = function()
			if Motion.calm() then
				return
			end
			scale.Scale = Theme.pressScale
			Motion.play(scale, Theme.motion.pop, { Scale = 1 })
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return CarCard
