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
	-- The + itself, one of ICONS (nil: the bars).
	plusIcon: string?,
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
-- menu's CARD chip; ids in the order it steps through them). The first
-- round's four (glass, frost, spot, horizon: one gradient or one light each)
-- went, the owner, 2026-12-11: "the card variations u made suck and are too
-- simple make them better". These are scenes built of a few parts each; all
-- keep the foot, where the name stands, on the pane's plain dark.
--   dusk    the wash above
--   sunset  a dusk sky brightening down to a horizon, half a sun set on it
--           behind the car's far end, dark ground under a gold hairline
--   stage   a showroom: a dark wall over a paler floor, a lamp's rays down
--           from the top and a pool of sand-gold light under the car
--   livery  two racing stripes down the far side, leaning as the card does
--           (a wide ember one, a thin gold one), cut off by the foot's plate
--   window  a picture in the card: an inset pane of the dusk sky with its
--           own crisp foot, the car standing out over its lower edge
--   hatch   a rose wash with six fine leaning lines in the far top corner,
--           fainter toward the middle, cut off by the foot's plate
CarCard.BACKS = { "dusk", "sunset", "stage", "livery", "window", "hatch" }
local BACK = {
	sunset = {
		horizon = 0.62, -- down the pane
		high = 0.55, -- the sky at the top: this far from the pane toward the dusk's rose
		sun = 0.8, -- the sun across, of the card's height
		sunX = 0.66, -- its middle, across the card (mirrored right to left)
		sunTop = 0.05, -- how see-through at its top, and at the horizon
		sunFoot = 0.3,
		line = 0.45, -- the horizon's hairline
	},
	stage = {
		wall = 0.3, -- the wall: this far from the pane toward black at the top
		floorAt = 0.6, -- where the floor starts
		floor = 0.1, -- the floor: this far toward the text's cream there
		raysW = 0.74, -- the lamp's rays (Make.art.caseRays, turned over): of the card's width,
		raysH = 0.62, -- of its height,
		rays = 0.8, -- how see-through
		poolW = 0.8, -- the pool (Make.art.glow): of the card's width,
		poolH = 0.3, -- of its height,
		poolY = 0.68, -- its middle down the card,
		pool = 0.5, -- how see-through
	},
	livery = {
		wash = 0.3, -- the pane's top: this far toward the dusk's rose
		far = 0.2, -- of the card's height: the thin stripe's far edge from the card's far edge, at the top
		thin = 0.06, -- the stripes' and their gap's width, of the card's height
		gap = 0.08,
		wide = 0.3,
		thinSheer = 0.25,
		wideSheer = 0.5,
		plate = 0.68, -- where the foot's plate starts
	},
	window = {
		inset = 0.045, -- of the card's height, from the card's top and sides
		tall = 0.62, -- the window's height, of the card's
		sheer = 0.08,
		edge = 0.7, -- its hairline (the text's cream)
	},
	hatch = {
		wash = 0.5,
		far = 0.2,
		lines = 6, -- a gradient holds 20 points: six lines of three and the ends
		thick = 1.5, -- px, either side of a line's middle
		pitch = 0.11, -- of the card's height, line to line
		sheer = 0.55, -- the far line, each next one `step` fainter
		step = 0.07,
		plate = 0.68,
	},
}
-- The angle the card's sides lean at, off upright.
local LEAN = math.atan(Make.art.slantLean / Make.art.slantHeight)

-- Leaning stripes as one gradient on a plain frame `w` x `h`: each stripe is
-- its left edge along the frame's top (`a`), its width, how see-through and
-- its colour, in order from the left. They lean as the card's sides do and
-- end square at the frame's top and foot. (The slanted picture cannot be a
-- thin stripe: its nine-slice needs 0.6 of its height across; and a turned
-- frame cannot be clipped.) A stripe under 3 px is one soft line.
type Stripe = { a: number, w: number, sheer: number, color: Color3 }
local function stripes(o: GuiObject, w: number, h: number, list: { Stripe })
	local cos, sin = math.cos(LEAN), math.sin(LEAN)
	local along = w * cos + h * sin
	local function at(x: number): number
		return math.clamp(0.5 + ((x - w / 2) * cos - h / 2 * sin) / along, 0.001, 0.999)
	end
	local e = 0.5 / along
	local sheer = { NumberSequenceKeypoint.new(0, 1) }
	local color = { ColorSequenceKeypoint.new(0, list[1].color) }
	for i, s in list do
		if s.w < 3 then
			local mid, d = at(s.a + s.w / 2), math.max(s.w, 1) / along
			table.insert(sheer, NumberSequenceKeypoint.new(mid - d, 1))
			table.insert(sheer, NumberSequenceKeypoint.new(mid, s.sheer))
			table.insert(sheer, NumberSequenceKeypoint.new(mid + d, 1))
		else
			local t1, t2 = at(s.a), at(s.a + s.w)
			table.insert(sheer, NumberSequenceKeypoint.new(t1 - e, 1))
			table.insert(sheer, NumberSequenceKeypoint.new(t1 + e, s.sheer))
			table.insert(sheer, NumberSequenceKeypoint.new(t2 - e, s.sheer))
			table.insert(sheer, NumberSequenceKeypoint.new(t2 + e, 1))
		end
		local nextOne = list[i + 1]
		if nextOne then
			local between = at((s.a + s.w + nextOne.a) / 2)
			table.insert(color, ColorSequenceKeypoint.new(between, s.color))
			table.insert(color, ColorSequenceKeypoint.new(between + e / 4, nextOne.color))
		end
	end
	table.insert(sheer, NumberSequenceKeypoint.new(1, 1))
	table.insert(color, ColorSequenceKeypoint.new(1, list[#list].color))
	local g = Instance.new("UIGradient")
	g.Rotation = math.deg(LEAN)
	g.Transparency = NumberSequence.new(sheer)
	g.Color = ColorSequence.new(color)
	g.Parent = o
end

-- The + card's looks (the car menu's PLUS chip). The gold disc went (the
-- owner, 2026-12-11: "delete var 2 for plus").
--   plus   the pane the cars have, the + in sand gold in its middle
--   ghost  no pane: a sand-gold outline and +, an empty place in the row
--   gold   the whole card the store's gold, as DEALERSHIP is, the + white
--   slim   `ghost`, on a card about as wide as it is tall (the screen
--          gives it that width: CarCard.plusWidth)
--   rim    the cars' pane in a solid sand-gold outline, as a picked card has
--   dusk   the cars' pane in the dusk wash
--   glow   `ghost` with a soft sand-gold light behind the +
--   key    `gold`, on the slim card
CarCard.PLUSES = { "plus", "ghost", "gold", "slim", "rim", "dusk", "glow", "key" }
local PLUS = {
	ghostEdge = 0.3, -- how see-through the ghost's outline is
	slim = 0.9, -- the slim card's width, of its height (its lean besides)
	fade = "gold", -- the store's colour the gold cards wear
	glow = 0.55, -- the glow: how see-through, and its width and height of the card's height
	glowW = 1.2,
	glowH = 0.95,
}
-- The + itself (the car menu's ICON chip; the owner, same day: "the plus
-- icon make some more varyations"). Sizes are of the card's height: `arm`
-- the + from arm to arm, `thick` its bars.
--   bars  two round-ended bars
--   thin  longer and half as thick
--   bold  short, heavy, square-ended
--   tilt  its upright leaning as the card's sides do
--   ring  a smaller + in a ring
--   box   a smaller + in a rounded square's outline
CarCard.ICONS = { "bars", "thin", "bold", "tilt", "ring", "box" }
type Icon = { arm: number, thick: number, square: boolean?, lean: boolean?, around: number?, line: number?, corner: number? }
local ICON: { [string]: Icon } = {
	bars = { arm = 0.34, thick = 0.07 },
	thin = { arm = 0.44, thick = 0.035 },
	bold = { arm = 0.36, thick = 0.12, square = true },
	tilt = { arm = 0.36, thick = 0.075, lean = true },
	-- `around`: the outline across; `line`: its thickness; `corner`: the
	-- box's corners, of its size (the ring is a full round).
	ring = { arm = 0.24, thick = 0.05, around = 0.54, line = 0.04 },
	box = { arm = 0.24, thick = 0.05, around = 0.5, line = 0.04, corner = 0.26 },
}
-- How wide the + card is for its look: the cars' width but for the slim ones.
function CarCard.plusWidth(look: string?, width: number, height: number): number
	if look == "slim" or look == "key" then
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
	local ghost = plusLook == "ghost" or plusLook == "slim" or plusLook == "glow"
	local golden = plusLook == "gold" or plusLook == "key"
	-- A car's backdrop; the + card keeps the plain pane but in `dusk`.
	local backLook: string? = if props.plus
		then (if plusLook == "dusk" then "dusk" else nil)
		elseif props.back then props.back
		elseif props.dusk then "dusk"
		else nil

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
	-- The slanted sides, at a height: how far in the left one stands and
	-- how far in the right one, from the card's box.
	local function leftAt(y: number): number
		return math.floor(lean * (1 - y / h))
	end
	local function rightAt(y: number): number
		return math.floor(lean * (y / h))
	end

	-- The backdrop's parts, over the pane and under the car. They keep
	-- inside the slanted sides and the round corners themselves: nothing
	-- here can be cut to the card's shape.
	local decor = Make.frame(root, "Decor")
	decor.Size = UDim2.fromScale(1, 1)
	-- The foot's plate: the card's own shape again, clear down to `plate`
	-- and the pane's solid colour under it, so a part that runs down the
	-- card ends square over the name's line.
	local plate: ImageLabel? = nil
	local function footPlate(from: number)
		local p = pane("Foot", Theme.color.panel, 0, false)
		p.Size = UDim2.fromScale(1, 1)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(from - 0.006, 1),
			NumberSequenceKeypoint.new(from, 0),
			NumberSequenceKeypoint.new(1, 0),
		})
		g.Parent = p
		plate = p
	end
	if backLook == "sunset" then
		local z = BACK.sunset
		local horizon = px(z.horizon)
		local sky = Make.frame(decor, "Sky")
		sky.Size = UDim2.fromOffset(w, horizon)
		sky.ClipsDescendants = true
		local across = px(z.sun)
		local sun = Make.frame(sky, "Sun", Color3.new(1, 1, 1), 0)
		sun.AnchorPoint = Vector2.new(0.5, 0.5)
		sun.Position = UDim2.fromOffset(math.floor(w * (if rtl then 1 - z.sunX else z.sunX)), horizon)
		sun.Size = UDim2.fromOffset(across, across)
		Make.corner(sun, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Theme.color.gold, Theme.color.accent)
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, z.sunTop),
			NumberSequenceKeypoint.new(0.5, z.sunFoot),
			NumberSequenceKeypoint.new(1, z.sunFoot),
		})
		g.Parent = sun
		local from = leftAt(horizon) + 1
		local line = Make.frame(decor, "Horizon", Theme.color.gold, z.line)
		line.Position = UDim2.fromOffset(from, horizon)
		-- 2 px: the menu is drawn under a scale, and 1 px came out as none
		-- on the phone (measured 115 x 0, 2026-12-11).
		line.Size = UDim2.fromOffset(w - rightAt(horizon) - 1 - from, 2)
		local ends = Instance.new("UIGradient")
		ends.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0),
			NumberSequenceKeypoint.new(0.85, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		ends.Parent = line
	elseif backLook == "stage" then
		local z = BACK.stage
		local rays = Make.image(decor, "Rays", Make.art.caseRays, Theme.color.gold, z.rays)
		rays.AnchorPoint = Vector2.new(0.5, 0)
		rays.Position = UDim2.fromOffset(math.floor(w / 2), 0)
		rays.Size = UDim2.fromOffset(math.floor(w * z.raysW), px(z.raysH))
		-- The picture's light comes from the middle of its foot: turned
		-- over, from the card's top.
		rays.Rotation = 180
		local pool = Make.image(decor, "Pool", Make.art.glow, Theme.color.gold, z.pool)
		pool.AnchorPoint = Vector2.new(0.5, 0.5)
		pool.Position = UDim2.fromOffset(math.floor(w / 2), px(z.poolY))
		pool.Size = UDim2.fromOffset(math.floor(w * z.poolW), px(z.poolH))
	elseif backLook == "livery" then
		local z = BACK.livery
		local thin, gap, wide = px(z.thin), px(z.gap), px(z.wide)
		local tall = px(z.plate) + 1
		-- The frame: the stripes' widths and the lean they travel leftward
		-- on their way down.
		local across = wide + gap + thin + lean
		local band = Make.frame(decor, "Stripes", Color3.new(1, 1, 1), 0)
		band.Position = UDim2.fromOffset(w - px(z.far) - across, 0)
		band.Size = UDim2.fromOffset(across, tall)
		stripes(band, across, tall, {
			{ a = lean, w = wide, sheer = z.wideSheer, color = DUSK.top },
			{ a = lean + wide + gap, w = thin, sheer = z.thinSheer, color = Theme.color.gold },
		})
		footPlate(z.plate)
	elseif backLook == "window" then
		local z = BACK.window
		local inset, tall = px(z.inset), px(z.tall)
		-- Its sides run beside the card's, `inset` in: the card's left side
		-- stands lean * (1 - y / h) in, the window's own lean is the share
		-- its height is of the card's.
		local x = math.floor(lean * (1 - z.inset - z.tall)) + inset
		local across = w - math.floor(lean * z.inset) - inset - x
		for _, outline in { false, true } do
			local win = if props.round
				then Make.card(decor, if outline then "WindowEdge" else "Window", tall, Color3.new(1, 1, 1), z.sheer, outline)
				else Make.panel(decor, if outline then "WindowEdge" else "Window", tall, Color3.new(1, 1, 1), z.sheer, outline)
			win.Position = UDim2.fromOffset(x, inset)
			win.Size = UDim2.fromOffset(across, tall)
			if outline then
				win.ImageColor3 = Theme.color.text
				win.ImageTransparency = z.edge
			else
				local g = Instance.new("UIGradient")
				g.Rotation = 90
				g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, DUSK.top),
					ColorSequenceKeypoint.new(0.6, DUSK.mid),
					ColorSequenceKeypoint.new(1, DUSK.mid:Lerp(Theme.color.panel, 0.45)),
				})
				g.Parent = win
			end
		end
	elseif backLook == "hatch" then
		local z = BACK.hatch
		local pitch = px(z.pitch)
		local tall = px(z.plate) + 1
		local across = z.lines * pitch + lean
		local band = Make.frame(decor, "Hatch", Color3.new(1, 1, 1), 0)
		band.Position = UDim2.fromOffset(w - px(z.far) - across, 0)
		band.Size = UDim2.fromOffset(across, tall)
		local list: { Stripe } = {}
		for i = z.lines, 1, -1 do
			-- The first line is the far one, the brightest.
			table.insert(list, {
				a = across - (i - 1) * pitch - z.thick * 2,
				w = z.thick,
				sheer = math.min(z.sheer + (i - 1) * z.step, 0.97),
				color = Theme.color.text,
			})
		end
		stripes(band, across, tall, list)
		footPlate(z.plate)
	end
	if plusLook == "glow" then
		local light = Make.image(decor, "Glow", Make.art.glow, Theme.color.gold, PLUS.glow)
		light.AnchorPoint = Vector2.new(0.5, 0.5)
		light.Position = UDim2.fromOffset(math.floor(w / 2), math.floor(h / 2))
		light.Size = UDim2.fromOffset(math.min(px(PLUS.glowW), w - 2 * lean), px(PLUS.glowH))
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
		-- The +, in the card's middle (it has no words to leave room for):
		-- two bars, in an outline in `ring` and `box`.
		local tone = Fade.named(PLUS.fade)
		local k = ICON[props.plusIcon or "bars"] or ICON.bars
		local ink = if golden then tone.ink else Theme.color.gold
		local arm = px(k.arm)
		local thick = math.max(if k.thick < 0.05 then 2 else 3, px(k.thick))
		local mid = Make.frame(root, "Plus")
		mid.AnchorPoint = Vector2.new(0.5, 0.5)
		mid.Position = UDim2.fromOffset(math.floor(w / 2), math.floor(h / 2))
		mid.ZIndex = 2
		local across = px(k.around or k.arm)
		mid.Size = UDim2.fromOffset(across, across)
		if k.around then
			Make.corner(mid, if k.corner then math.floor(across * k.corner) else Theme.radius.pill)
			Make.stroke(mid, ink, math.max(2, px(k.line or 0.04)), 0)
		end
		for _, flat in { true, false } do
			local bar = Make.frame(mid, if flat then "Flat" else "Upright", ink, 0)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = if flat then UDim2.fromOffset(arm, thick) else UDim2.fromOffset(thick, arm)
			bar.ZIndex = 2
			if k.lean and not flat then
				bar.Rotation = math.deg(LEAN)
			end
			Make.corner(bar, if k.square then 1 else Theme.radius.pill)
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
		if look == "dusk" then
			-- The gradient carries the colours; the picture stays white.
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, DUSK.top),
				ColorSequenceKeypoint.new(DUSK.midAt, DUSK.mid),
				ColorSequenceKeypoint.new(DUSK.at, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
		elseif look == "sunset" then
			local z = BACK.sunset
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, ground:Lerp(DUSK.mid, z.high)),
				ColorSequenceKeypoint.new(z.horizon - 0.02, DUSK.top),
				ColorSequenceKeypoint.new(z.horizon, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
		elseif look == "stage" then
			local z = BACK.stage
			local black = Color3.new(0, 0, 0)
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, ground:Lerp(black, z.wall)),
				ColorSequenceKeypoint.new(z.floorAt - 0.02, ground:Lerp(black, z.wall / 2)),
				ColorSequenceKeypoint.new(z.floorAt, ground:Lerp(Theme.color.text, z.floor)),
				ColorSequenceKeypoint.new(1, ground),
			})
		elseif look == "livery" or look == "hatch" then
			local wash = if look == "livery" then BACK.livery.wash else BACK.hatch.wash
			local to = if look == "livery" then BACK.livery.plate else BACK.hatch.plate
			back.ImageColor3 = Color3.new(1, 1, 1)
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, ground:Lerp(DUSK.mid, wash)),
				ColorSequenceKeypoint.new(to, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
		else
			-- Plain, and `window`, whose picture is its own.
			back.ImageColor3 = if light then CREAM else ground
			fall.Color = ColorSequence.new(Color3.new(1, 1, 1))
		end
		local p = plate
		if p then
			p.ImageColor3 = ground
		end
		decor.Visible = not light
		fall.Transparency = NumberSequence.new(FALL.top, FALL.foot)
		back.ImageTransparency = if light then 0 else sheer
		fall.Enabled = not light
		edge.ImageColor3 = if picked and not focused then Theme.color.gold else Theme.color.text
		edge.ImageTransparency = if picked or focused then 0 else GLASS.edge
		if plusLook == "rim" then
			edge.ImageColor3 = if focused then Theme.color.text else Theme.color.gold
			edge.ImageTransparency = 0
		elseif ghost then
			-- No pane: the outline in sand gold.
			back.ImageTransparency = 1
			edge.ImageColor3 = if focused then Theme.color.text else Theme.color.gold
			edge.ImageTransparency = if focused then 0 else PLUS.ghostEdge
		elseif golden then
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
