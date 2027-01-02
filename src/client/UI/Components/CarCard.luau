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
local OwnCar = require(UI:WaitForChild("OwnCar"))
local Motion = require(UI:WaitForChild("Motion"))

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
	-- The player's own car, drawn as it is now in the picture's place
	-- (UI/OwnCar).
	ownCar: string?,
	paint: Color3?,
	rtl: boolean?,
	-- Not a car: the card that opens the dealership, a gold + where a car's
	-- picture stands (the owner, 2026-11-13: "there should be a + button
	-- from where you can click and then browse other cars in a dealership").
	plus: boolean?,
	-- No tick on an owned car (MY CARS on a PC: the owner, 2026-12-17, "for
	-- the left pannel remove the tick icons"); IN USE is still written.
	noTick: boolean?,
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
	-- The pane as the car menu has it since 2026-12-11 (POOL): the ground's
	-- dark, a soft light behind the car and a shadow under it.
	pool: boolean?,
	-- Rounder corners (Make.card's), as the car menu's blocks have.
	round: boolean?,
	-- A PC's card: the name smaller and further in from the card's side and
	-- foot (DESK).
	desk: boolean?,
	-- Upright sides and plain round corners (a PC's MY CARS page; the
	-- owner, 2026-12-17: "the bxes dont need to be slanted").
	straight: boolean?,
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
	word = 22 / 150, -- the price's size
	coin = 19 / 150,
	use = 20 / 150, -- IN USE's size
	tick = 22 / 150,
	top = 20 / 150, -- the middle of the top corner's line
	photoY = 0.44, -- the picture's middle
	photoH = 0.6,
	photoW = 0.6, -- of the card's width
	-- Your own car's box, of the card's width: it stands on `ownFoot` of the
	-- card's height, where the paintings' tyres are.
	-- (0.66 and 0.41 until "make them a bit smaller and move them down a tiny
	-- bit", 2026-12-28: on the same foot the car's middle is lower; a lower
	-- foot puts its tyres on the name.)
	ownW = 0.58,
	ownH = 0.36,
	ownFoot = 0.67,
	pad = 9 / 150, -- from the slanted side to the words
}
-- A phone's: the car as large as the card takes between IN USE and the name
-- (the owner, 2027-01-02: "the car previews look horrible on phone": at K's a car
-- was 77 of a card's 133 points, half of it empty), held by `high`, of the card's
-- height, and in the middle of it, on the pool's light ("move the cars a bit to
-- the right by a bit in the boxes so that they are better centered"; first 0.44
-- across, 0.58 high, on 0.72, which cleared IN USE by standing aside). `name`,
-- `line`, `pad`: as DESK's; at K's the first letter stood on the card's outline
-- and the name against the tyres.
local TOUCH = { ownW = 0.7, high = 0.54, ownX = 0.5, ownFoot = 0.735, name = 27 / 150, line = 129 / 150, pad = 14 / 150 }
-- A PC's name (the owner, 2026-12-17, of MY CARS on a PC: "review every
-- element"): at a phone's measures its first letter stood on the card's
-- slanted outline and its foot near the card's, and it was as big as the
-- picked car's name on the bar over it. `name`: its size; `line`: the middle of the line it and
-- the price stand on; `pad`: from
-- the slanted side to the name alone.
local DESK = { name = 25 / 150, line = 124 / 150, pad = 17 / 150 }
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
-- The car menu's backdrop, the owner's pick of 2026-12-11. Nine built in
-- game were turned down first (four plain gradients: "suck and are too
-- simple"; five scenes: "sitll all suck"), then ten were drawn on a page as
-- "a constant design", one treatment every card wears; of those 8, 3 and 2
-- were built ("do 8 3 2 in game") and 2 kept, the light pool. The halftone
-- dots and the sunset underline are deleted.
local POOL = {
	sheer = 0.06, -- the pane (the ground's colour; the panel's when picked)
	-- The light (Make.art.glow, the line's violet; a step toward the text's
	-- cream when picked): its size of the card's, its middle down the card,
	-- how see-through.
	w = 1.04,
	h = 1.2,
	y = 0.46,
	light = 0.25,
	lift = 0.25,
	-- The shadow (Make.art.spot, black).
	shadeW = 0.6,
	shadeH = 0.2,
	shadeY = 0.68,
	shade = 0.45,
}
-- The angle the card's sides lean at, off upright.
local LEAN = math.atan(Make.art.slantLean / Make.art.slantHeight)
-- The + card, the owner's picks of 2026-12-11 out of eight cards and six
-- icons ("plus 4 , icon 4"): no pane and no words, a sand-gold outline on a
-- card about as wide as it is tall, the + two round-ended bars with its
-- upright leaning as the card's sides do. Sizes are of the card's height.
local PLUS = {
	edge = 0.3, -- how see-through the outline is
	wide = 0.9, -- the card's width, of its height (its lean besides)
	arm = 0.36, -- the + from arm to arm
	thick = 0.075, -- its bars
}
-- How wide the + card is, for the screen that lays the row out.
function CarCard.plusWidth(height: number): number
	return math.floor(height * PLUS.wide) + Make.lean(height)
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
	local straight = props.straight == true
	local lean = if straight then 0 else Make.lean(h)
	local pad = px(K.pad)
	local backLook: string? = if props.plus then nil elseif props.pool then "pool" elseif props.dusk then "dusk" else nil

	local root = Make.frame(parent, "CarCard")
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	local function pane(name: string, color: Color3, sheer: number, outline: boolean): ImageLabel
		if straight then
			-- No picture: the plain frames below wear what paint gives it.
			local i = Make.image(root, name, "", color, sheer)
			return i
		end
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
	local plain: Frame? = nil
	local plainEdge: UIStroke? = nil
	if straight then
		local f = Make.frame(root, "Plain", Theme.color.panel, GLASS.idle)
		f.Size = UDim2.fromScale(1, 1)
		f.ZIndex = 0
		Make.corner(f, Theme.radius.md)
		local rimBox = Make.frame(root, "PlainEdge")
		rimBox.Position = UDim2.fromOffset(1, 1)
		rimBox.Size = UDim2.new(1, -2, 1, -2)
		rimBox.ZIndex = 3
		Make.corner(rimBox, Theme.radius.md)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1.5
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Parent = rimBox
		plain = f
		plainEdge = stroke
	end
	local glow: ImageLabel? = nil
	if backLook == "pool" then
		local z = POOL
		-- The light is taller than the card: a frame cuts it at the card's
		-- top and foot. It has faded out before the slanted sides.
		local clip = Make.frame(root, "Pool")
		clip.Size = UDim2.fromScale(1, 1)
		clip.ClipsDescendants = true
		local light = Make.image(clip, "Light", Make.art.glow, Theme.color.line, z.light)
		light.AnchorPoint = Vector2.new(0.5, 0.5)
		light.Position = UDim2.fromOffset(math.floor(w / 2), px(z.y))
		light.Size = UDim2.fromOffset(math.floor(w * z.w), px(z.h))
		local shade = Make.image(clip, "Shade", Make.art.spot, Color3.new(0, 0, 0), z.shade)
		shade.AnchorPoint = Vector2.new(0.5, 0.5)
		shade.Position = UDim2.fromOffset(math.floor(w / 2), px(z.shadeY))
		shade.Size = UDim2.fromOffset(math.floor(w * z.shadeW), px(z.shadeH))
		glow = light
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
		if props.ownCar then
			local own = Make.frame(root, "Own")
			own.AnchorPoint = Vector2.new(0.5, 1)
			if props.desk then
				own.Position = UDim2.fromOffset(math.floor(w / 2), px(K.ownFoot))
				own.Size = UDim2.fromOffset(math.floor(w * K.ownW), math.min(photoH, math.floor(w * K.ownH)))
			else
				own.Position = UDim2.fromOffset(math.floor(w * (if rtl then 1 - TOUCH.ownX else TOUCH.ownX)), px(TOUCH.ownFoot))
				own.Size = UDim2.fromOffset(math.floor(w * TOUCH.ownW), px(TOUCH.high))
			end
			own.ZIndex = 2
			OwnCar.draw(own, props.ownCar, function(on: boolean)
				photo.Visible = not on
			end, if props.desk then "page" else "phone")
		end
	elseif props.plus then
		-- The +, in the card's middle (it has no words to leave room for).
		local arm = px(PLUS.arm)
		local thick = math.max(3, px(PLUS.thick))
		local mid = Make.frame(root, "Plus")
		mid.AnchorPoint = Vector2.new(0.5, 0.5)
		mid.Position = UDim2.fromOffset(math.floor(w / 2), math.floor(h / 2))
		mid.Size = UDim2.fromOffset(arm, arm)
		mid.ZIndex = 2
		for _, flat in { true, false } do
			local bar = Make.frame(mid, if flat then "Flat" else "Upright", Theme.color.gold, 0)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = if flat then UDim2.fromOffset(arm, thick) else UDim2.fromOffset(thick, arm)
			bar.ZIndex = 2
			if not flat and not straight then
				bar.Rotation = math.deg(LEAN)
			end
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
	local desk = props.desk == true
	local foot = if desk then DESK else TOUCH
	local lineY = px(foot.line)
	local nameS = math.max(12, px(foot.name))
	local namePad = px(foot.pad)
	local nearIn = leftAt(lineY + nameS / 2) + (if rtl then pad else namePad)
	local farIn = rightAt(lineY + nameS / 2) + (if rtl then namePad else pad)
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
	disc.Visible = not props.noTick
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
		if look == "dusk" then
			-- The gradient carries the colours; the picture stays white.
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, DUSK.top),
				ColorSequenceKeypoint.new(DUSK.midAt, DUSK.mid),
				ColorSequenceKeypoint.new(DUSK.at, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
		else
			back.ImageColor3 = if light
				then CREAM
				elseif look == "pool" then (if picked then Theme.color.panel else Theme.color.ground)
				else ground
			fall.Color = ColorSequence.new(Color3.new(1, 1, 1))
			if look == "pool" then
				sheer = if picked then GLASS.picked else POOL.sheer
			end
		end
		local fallSheer = if look == "pool" then NumberSequence.new(0) else NumberSequence.new(FALL.top, FALL.foot)
		local l = glow
		if l then
			l.ImageColor3 = if picked then Theme.color.line:Lerp(Theme.color.text, POOL.lift) else Theme.color.line
		end
		fall.Transparency = fallSheer
		back.ImageTransparency = if light then 0 else sheer
		fall.Enabled = not light
		edge.ImageColor3 = if picked and not focused then Theme.color.gold else Theme.color.text
		edge.ImageTransparency = if picked or focused then 0 else GLASS.edge
		if props.plus then
			-- No pane: the outline in sand gold.
			back.ImageTransparency = 1
			edge.ImageColor3 = if focused then Theme.color.text else Theme.color.gold
			edge.ImageTransparency = if focused then 0 else PLUS.edge
		end
		if plain and plainEdge then
			plain.BackgroundColor3 = back.ImageColor3
			plain.BackgroundTransparency = back.ImageTransparency
			plainEdge.Color = edge.ImageColor3
			plainEdge.Transparency = edge.ImageTransparency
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
