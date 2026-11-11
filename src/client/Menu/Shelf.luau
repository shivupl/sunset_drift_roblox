--!strict
-- The store's shelf: how TODAY is drawn (Menu/Today says what is on it).
-- The owner, 2026-11-11, of the first build's even grid of blocks: "make
-- everything aesthetic also, not too blocky or anything and way more
-- dynamic". So TODAY is not the menu's block list: it is a composition in
-- the same graphite, sodium and green.
--   * The week's set is a wide hero: its name large, its parts as paint
--     dots that overlap and bob, the saving on a green tag, its price on a
--     slanted sodium tag, how long it stays.
--   * The free daily case stands beside it, glowing while it waits.
--   * A line with the drops' clock and the day running out along a bar.
--   * Each drop is a card washed in its own colour: a paint is a glossy
--     ball, a strip a banner; a light sweeps across the rare ones.
--   * Motion: the pieces slide up one after another the first time the
--     shelf comes up; the card picked grows a little and takes the green
--     ring; a PC's pointer lifts a card; a press dips it. Loops (the bob,
--     the sweep, the glow) are off with Roblox's Reduce Motion setting.
-- Every number here is a size or a time of this look (SIZES, MOTION): the
-- shelf's contents and prices are StoreConfig's and CosmeticsConfig's.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Hover = require(Client:WaitForChild("Hover"))
local Parts = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Parts"))

local Shelf = {}

export type Shape = "round" | "wide" | "square"
-- "cash": a price with the coin; "robux": a price without it; "owned":
-- green; "plain": white words (the case's wait).
export type Word = { text: string, kind: "cash" | "robux" | "owned" | "plain" }
export type Card = {
	key: string,
	name: string,
	rare: boolean,
	color: Color3, -- the card's wash and glow
	shape: Shape,
	draw: (tile: Frame) -> (),
}
-- The week's set: a card's key, name and colour, its items' swatches in
-- order, and the saving ("-35%", "" for none).
export type Hero = {
	key: string,
	name: string,
	color: Color3,
	parts: { (tile: Frame) -> () },
	off: string,
}
export type Clock = {
	drops: string, -- "NEW DROPS IN 5h 55m"
	fraction: number, -- how much of the store day has gone, 0..1
	hero: string, -- "ENDS IN 1d 5h"
}
export type Model = {
	touch: boolean,
	intro: boolean, -- the pieces slide in (the shelf has just come up)
	hero: Hero?,
	case: Card,
	drops: { Card },
	chosen: () -> string,
	word: (key: string) -> Word,
	starred: (key: string) -> boolean,
	clock: () -> Clock,
	pick: (key: string) -> (),
	-- The menu's tap tracking (Page.Shell.tap) and whether it may scroll.
	tap: (target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?) -> (),
	busy: () -> boolean,
}
-- `celebrate`: the card `key` was just bought: it jumps, a glow opens
-- behind it and a light crosses it once.
export type Built = { root: Frame, paint: () -> (), celebrate: (key: string) -> () }

-- A phone's and a PC's measures, drawing pixels.
--   heroH, cardH   the top row's height and a drop card's.
--   across         drop cards in a row at most (a phone's wrap to a second
--                  row and the shelf scrolls; a PC's six fit one row).
--   cardMax        a PC's card is no wider than this.
--   heroShare      the hero's share of the top row; the case has the rest.
local SIZES = {
	touch = { heroH = 92, cardH = 124, across = 3, cardMax = 400, gap = 8, clockH = 20, radius = 14, name = 12, heroName = 19, chipH = 20, chipText = 11, small = 10 },
	pc = { heroH = 184, cardH = 252, across = 6, cardMax = 168, gap = 12, clockH = 30, radius = 18, name = 15, heroName = 30, chipH = 26, chipText = 14, small = 13 },
}
local HERO_SHARE = 0.62

-- Times, seconds.
--   stagger      between one piece sliding in and the next.
--   pop          a card growing or settling (picked, hovered, pressed).
--   sweep, sweepEvery   the light across a rare card: how long it takes
--                and the pause between two.
--   bob, bobPx   a hero dot's drift up and back, and how far.
--   glow         the waiting case's glow, in and out.
--   burst, burstGrow   the glow that opens from something just bought or
--                won: how long it takes and how many times its size it ends.
--   celebrate    how much bigger a card just bought jumps before it settles.
local MOTION = { stagger = 0.045, pop = 0.14, sweep = 1.1, sweepEvery = 3.4, bob = 1.9, bobPx = 3, glow = 1.3, burst = 0.8, burstGrow = 3.2, celebrate = 1.12 }
-- A card picked grows by GROW_PX on its longer side's every edge (so a
-- wide hero and a small card step out the same distance, and neither
-- leaves the shelf's INSET of room round the pieces); under a PC's
-- pointer by half that; pressed, it dips to DOWN of its size.
local INSET = { touch = 7, pc = 10 }
local GROW_PX = { touch = 4, pc = 7 }
local DOWN = 0.97
local POP = TweenInfo.new(MOTION.pop, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function calm(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on
end

-- A card's ground: the colour washed down into the graphite. A colour too
-- dark to show on it (a black paint, a limo tint) washes as a lighter
-- graphite instead, so its card is not a hole in the row.
local DARK_VALUE = 0.22
local function wash(o: GuiObject, color: Color3, depth: number)
	local _, _, value = color:ToHSV()
	if value < DARK_VALUE then
		color = Kit.C.graphiteLift
	end
	o.BackgroundColor3 = Color3.new(1, 1, 1)
	local g = Instance.new("UIGradient")
	g.Rotation = 62
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(Kit.C.tileBottom, depth)),
		ColorSequenceKeypoint.new(0.6, Kit.C.tileBottom:Lerp(color, 0.07)),
		ColorSequenceKeypoint.new(1, Kit.C.tileBottom),
	})
	g.Parent = o
end

-- A light crossing a card, again and again (`once`: a single pass, for a
-- moment that has just happened: a purchase, a pick).
local function sweep(card: GuiObject, radius: number, delay: number, once: boolean?)
	if calm() then
		return
	end
	local s = Kit.frame(card, "Sweep", Color3.new(1, 1, 1), 0)
	s.Size = UDim2.fromScale(1, 1)
	s.ZIndex = 1
	Kit.corner(s, radius)
	local g = Instance.new("UIGradient")
	g.Rotation = 20
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Offset = Vector2.new(-1, 0)
	g.Parent = s
	task.spawn(function()
		task.wait(delay)
		while s.Parent do
			g.Offset = Vector2.new(-1, 0)
			local t = TweenService:Create(g, TweenInfo.new(MOTION.sweep, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Offset = Vector2.new(1, 0) })
			t:Play()
			t.Completed:Wait()
			if once then
				s:Destroy()
				return
			end
			task.wait(MOTION.sweepEvery)
		end
	end)
end

-- A glow that opens out from a point and is gone: the mark of something
-- just won or bought (the welcome's car and plate, a store purchase). The
-- owner, 2026-11-11, of the starter car's reveal: "i really like the small
-- effect/animations you have after you select the car". `size`: where it
-- starts, pixels; it grows to MOTION.burstGrow times that.
local function burst(parent: GuiObject, at: UDim2, size: number, color: Color3, z: number?)
	if calm() then
		return
	end
	local g = Kit.image(parent, "Burst", Art.spot, color, 0.25)
	g.AnchorPoint = Vector2.new(0.5, 0.5)
	g.Position = at
	g.Size = UDim2.fromOffset(size, size)
	g.ZIndex = z or 0
	local info = TweenInfo.new(MOTION.burst, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	local t = TweenService:Create(g, info, { Size = UDim2.fromOffset(size * MOTION.burstGrow, size * MOTION.burstGrow), ImageTransparency = 1 })
	t:Play()
	t.Completed:Once(function()
		g:Destroy()
	end)
end

-- A swatch in its shape, `size` tall, drawn by the item.
local function swatch(parent: GuiObject, shape: Shape, size: number, draw: (tile: Frame) -> ()): Frame
	local tile = Kit.frame(parent, "Swatch", Color3.new(1, 1, 1), 0)
	tile.ClipsDescendants = true
	if shape == "wide" then
		-- A banner: wider than tall, inside a card `size / 0.56` wide.
		tile.Size = UDim2.fromOffset(math.floor(size * 1.45), math.floor(size * 0.7))
		Kit.corner(tile, math.floor(size * 0.16))
	elseif shape == "round" then
		tile.Size = UDim2.fromOffset(size, size)
		Kit.corner(tile, math.floor(size / 2))
	else
		tile.Size = UDim2.fromOffset(size, size)
		Kit.corner(tile, math.floor(size * 0.24))
	end
	draw(tile)
	-- What the item drew inside takes the swatch's corners.
	for _, c in tile:GetChildren() do
		if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
			Kit.corner(c, if shape == "round" then math.floor(size / 2) else math.floor(size * 0.16))
		end
	end
	Kit.stroke(tile, Color3.new(1, 1, 1), 1.5, 0.72)
	return tile
end

export type Tag = { root: ImageLabel, set: (w: Word) -> () }

-- The price: the action button's slanted shape, small, in sodium; green
-- words alone for what is owned.
local function tag(parent: GuiObject, h: number, text: number): Tag
	local root = Instance.new("ImageLabel")
	root.Name = "Tag"
	root.BackgroundTransparency = 1
	root.Image = Art.button
	root.ScaleType = Enum.ScaleType.Slice
	root.SliceCenter = Art.buttonSlice
	root.SliceScale = h / Art.buttonH
	root.ImageColor3 = Parts.C.sodium
	root.AutomaticSize = Enum.AutomaticSize.X
	root.Size = UDim2.fromOffset(0, h)
	root.ZIndex = 3
	Kit.pad(root, 0, math.floor(h * 0.55), 0, math.floor(h * 0.55))
	local l = Kit.list(root, false, 4, Enum.VerticalAlignment.Center)
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	-- Not named "Coin": the top row takes any Coin on screen for the cash.
	local coin = Kit.image(root, "PriceCoin", Parts.COIN)
	coin.Size = UDim2.fromOffset(h - 8, h - 8)
	coin.ZIndex = 4
	local label = Kit.text(root, "Label", "", text, Enum.FontWeight.Bold, false, Parts.C.buyInk)
	label.FontFace = Parts.num(Enum.FontWeight.Bold)
	label.LayoutOrder = 1
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Size = UDim2.fromScale(0, 1)
	label.TextTruncate = Enum.TextTruncate.None
	label.ZIndex = 4
	root.Parent = parent
	return {
		root = root,
		set = function(w: Word)
			label.Text = w.text
			coin.Visible = w.kind == "cash"
			local priced = w.kind == "cash" or w.kind == "robux"
			root.ImageTransparency = if priced then 0 else 1
			label.FontFace = if priced then Parts.num(Enum.FontWeight.Bold) else Kit.font(Enum.FontWeight.ExtraBold, true)
			label.TextColor3 = if priced then Parts.C.buyInk elseif w.kind == "owned" then Kit.C.green else Kit.C.text
		end,
	}
end

-- The store's other pages draw their cards from the same pieces (PASSES).
Shelf.calm = calm
Shelf.wash = wash
Shelf.sweep = sweep
Shelf.burst = burst
Shelf.tag = tag
Shelf.POP = POP
Shelf.DOWN = DOWN

-- A card on the shelf and what paint changes on it (`ends`: the hero's
-- time left; `star`: a drop's wishlist star).
type Piece = { key: string, card: Frame, scale: UIScale, edge: UIStroke, tag: Tag, star: ImageLabel?, ends: TextLabel?, over: boolean, down: boolean, grow: number }

-- `height`: the room the shelf has, where the layout knows it. The drop
-- cards then take what the top row and the clock leave, between CARD_H's
-- ends: on a PC the one row of cards reaches the panel's foot; on a phone
-- the first row ends at it, so the second is a whole row a scroll away
-- and never a sliver (the owner's phone, 2026-10-12: a cut row read as
-- broken).
-- (A phone's first cap, 170, was under the room the owner's phone has under
-- the top row, 724x354: the second row showed as a sliver.)
local CARD_H = { touch = { 96, 230 }, pc = { 200, 300 } }

function Shelf.build(parent: Frame, width: number, height: number?, model: Model): Built
	local touch = model.touch
	local m = table.clone(if touch then SIZES.touch else SIZES.pc)
	if height then
		local inset = if touch then INSET.touch else INSET.pc
		local over = 2 * inset + m.heroH + m.gap + m.clockH + (if touch then 4 else 8)
		local ends = if touch then CARD_H.touch else CARD_H.pc
		m.cardH = math.clamp(math.floor(height - over), ends[1], ends[2])
	end
	local still = calm()

	local root = Kit.frame(parent, "Shelf")
	root.Size = UDim2.fromOffset(width, 0)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Scroll"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarThickness = if touch then 0 else 4
	scroll.ScrollBarImageTransparency = 0.6
	scroll.Active = true
	scroll.Parent = root
	local rail = if touch then Parts.railRoom("rail") else 0
	-- Room round the pieces for a picked card's growth and its ring.
	local inset = if touch then INSET.touch else INSET.pc
	local w = width - rail - 2 * inset

	local pieces: { Piece } = {}
	local order = 0

	-- A card: its ground, edge and scale, tapped as one; `x`, `y` its top
	-- left, drawn from its middle so it grows evenly.
	local function card(key: string, color: Color3, rare: boolean, x: number, y: number, cw: number, ch: number, depth: number): (Frame, Piece)
		local f = Kit.frame(scroll, "Card_" .. key, Color3.new(1, 1, 1), 0)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(inset + x + cw / 2, inset + y + ch / 2)
		f.Size = UDim2.fromOffset(cw, ch)
		Kit.corner(f, m.radius)
		wash(f, color, depth)
		local edge = Kit.stroke(f, Color3.new(1, 1, 1), 1, 0.86)
		local scale = Instance.new("UIScale")
		scale.Parent = f
		if rare then
			sweep(f, m.radius, 0.6 + order * 0.5)
		end
		local piece: Piece = { key = key, card = f, scale = scale, edge = edge, tag = tag(f, m.chipH, m.chipText), star = nil, ends = nil, over = false, down = false, grow = 0 }
		-- How much bigger it is drawn when picked (1 + grow), from GROW_PX.
		piece.grow = 2 * (if touch then GROW_PX.touch else GROW_PX.pc) / math.max(cw, ch)
		table.insert(pieces, piece)
		local function settle()
			local picked = model.chosen() == piece.key
			local to = if piece.down then DOWN elseif picked then 1 + piece.grow elseif piece.over then 1 + piece.grow / 2 else 1
			TweenService:Create(scale, POP, { Scale = to }):Play()
		end
		model.tap(f, scroll, function()
			model.pick(key)
		end, function(down: boolean)
			piece.down = down
			settle()
		end)
		Hover.watch(f, function(over: boolean)
			piece.over = over
			settle()
			if model.chosen() ~= piece.key then
				edge.Transparency = if over then 0.6 else 0.86
			end
		end)
		if model.intro and not still then
			Parts.slideIn(f, 0, 22, order * MOTION.stagger)
		end
		order += 1
		return f, piece
	end

	------------------------------------------------------------------
	-- The top row: the week's set, and the free case beside it.
	local y = 0
	local hero = model.hero
	local heroW = if hero then math.floor(w * HERO_SHARE) - m.gap / 2 else 0
	if hero then
		local f, piece = card(hero.key, hero.color, true, 0, y, heroW, m.heroH, 0.35)
		local pad = if touch then 10 else 18
		local name = Kit.text(f, "Name", hero.name, m.heroName, Enum.FontWeight.Heavy, true)
		name.Position = UDim2.fromOffset(pad, pad - 2)
		name.Size = UDim2.new(0.6, -pad, 0, m.heroName + 4)
		name.TextTruncate = Enum.TextTruncate.None
		name.ZIndex = 3
		local ends = Kit.text(f, "Ends", "", m.small, Enum.FontWeight.ExtraBold, true, Parts.C.sodium)
		ends.Position = UDim2.fromOffset(pad, pad + m.heroName + (if touch then 2 else 6))
		ends.Size = UDim2.new(0.6, -pad, 0, m.small + 4)
		ends.ZIndex = 3
		-- The price, and the saving on a green tag beside it.
		local row = Kit.frame(f, "Price")
		row.AnchorPoint = Vector2.new(0, 1)
		row.Position = UDim2.new(0, pad, 1, -pad)
		row.Size = UDim2.new(0.6, -pad, 0, m.chipH)
		row.ZIndex = 3
		Kit.list(row, false, 6, Enum.VerticalAlignment.Center)
		piece.tag.root.Parent = row
		if hero.off ~= "" then
			local off = Instance.new("ImageLabel")
			off.Name = "Off"
			off.LayoutOrder = 1
			off.BackgroundTransparency = 1
			off.Image = Art.button
			off.ScaleType = Enum.ScaleType.Slice
			off.SliceCenter = Art.buttonSlice
			off.SliceScale = m.chipH / Art.buttonH
			off.ImageColor3 = Kit.C.green
			off.AutomaticSize = Enum.AutomaticSize.X
			off.Size = UDim2.fromOffset(0, m.chipH)
			off.ZIndex = 3
			Kit.pad(off, 0, math.floor(m.chipH * 0.5), 0, math.floor(m.chipH * 0.5))
			local t = Kit.text(off, "Label", hero.off, m.chipText, Enum.FontWeight.Bold, false, Kit.C.inUseInk)
			t.FontFace = Parts.num(Enum.FontWeight.Bold)
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.fromScale(0, 1)
			t.TextTruncate = Enum.TextTruncate.None
			t.ZIndex = 4
			off.Parent = row
		end
		-- Its parts: dots that overlap, from the right edge in, each
		-- drifting a little on its own time.
		local d = math.floor(m.heroH * (if touch then 0.5 else 0.46))
		local step = math.floor(d * 0.72)
		local n = math.min(#hero.parts, 4)
		for i = 1, n do
			local holder = Kit.frame(f, `Part{i}`)
			holder.AnchorPoint = Vector2.new(1, 0.5)
			holder.Position = UDim2.new(1, -pad - (n - i) * step, 0.5, if i % 2 == 0 then math.floor(d * 0.12) else -math.floor(d * 0.12))
			holder.Size = UDim2.fromOffset(d, d)
			holder.ZIndex = 2 + i
			local dot = swatch(holder, "round", d, hero.parts[i])
			dot.ZIndex = 2 + i
			if not still then
				TweenService:Create(
					holder,
					TweenInfo.new(MOTION.bob + i * 0.23, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, i * 0.2),
					{ Position = holder.Position + UDim2.fromOffset(0, if i % 2 == 0 then -MOTION.bobPx else MOTION.bobPx) }
				):Play()
			end
		end
		piece.ends = ends
	end

	-- The case: its name, and FREE in a glow while it waits.
	local caseX = if hero then heroW + m.gap else 0
	local caseW = w - caseX
	local glow: ImageLabel
	local caseBig: TextLabel
	do
		local f, piece = card(model.case.key, model.case.color, false, caseX, y, caseW, m.heroH, 0.5)
		local pad = if touch then 10 else 18
		local name = Kit.text(f, "Name", string.upper(model.case.name), if touch then 12 else 16, Enum.FontWeight.Heavy, true)
		name.Position = UDim2.fromOffset(pad, pad - 2)
		name.Size = UDim2.new(1, -2 * pad, 0, (if touch then 12 else 16) + 4)
		name.ZIndex = 3
		glow = Kit.image(f, "Glow", Art.spot, Parts.C.sodium, 0.55)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(0.5, 0.62)
		glow.Size = UDim2.fromScale(1.1, 1.3)
		glow.ZIndex = 1
		caseBig = Kit.text(f, "Big", "", if touch then 24 else 44, Enum.FontWeight.Heavy, true, Parts.C.sodium)
		caseBig.AnchorPoint = Vector2.new(0.5, 0.5)
		caseBig.Position = UDim2.fromScale(0.5, 0.62)
		caseBig.Size = UDim2.new(1, -2 * pad, 0, if touch then 30 else 52)
		caseBig.TextXAlignment = Enum.TextXAlignment.Center
		caseBig.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = if touch then 24 else 44
		limit.MinTextSize = if touch then 11 else 14
		limit.Parent = caseBig
		caseBig.ZIndex = 3
		piece.tag.root.Visible = false
		if not still then
			TweenService:Create(
				glow,
				TweenInfo.new(MOTION.glow, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Size = UDim2.fromScale(1.3, 1.6) }
			):Play()
		end
	end
	y += m.heroH + m.gap

	------------------------------------------------------------------
	-- The drops' clock, and the day running out along a bar.
	local clockLine = Kit.frame(scroll, "Clock")
	clockLine.Position = UDim2.fromOffset(inset, inset + y)
	clockLine.Size = UDim2.fromOffset(w, m.clockH)
	local clockText = Kit.text(clockLine, "Text", "", m.small + 1, Enum.FontWeight.ExtraBold, true)
	clockText.AutomaticSize = Enum.AutomaticSize.X
	clockText.Size = UDim2.fromScale(0, 1)
	clockText.TextTruncate = Enum.TextTruncate.None
	local track = Kit.frame(clockLine, "Track", Color3.new(1, 1, 1), 0.9)
	track.AnchorPoint = Vector2.new(1, 0.5)
	track.Position = UDim2.fromScale(1, 0.5)
	track.Size = UDim2.new(1, -(if touch then 150 else 210), 0, if touch then 4 else 5)
	Kit.corner(track, 3)
	local fill = Kit.frame(track, "Fill", Parts.C.sodium, 0)
	fill.Size = UDim2.fromScale(0, 1)
	Kit.corner(fill, 3)
	if model.intro and not still then
		Parts.slideIn(clockLine, 0, 22, order * MOTION.stagger)
	end
	y += m.clockH + (if touch then 4 else 8)

	------------------------------------------------------------------
	-- The drops.
	local n = #model.drops
	local across = math.max(math.min(n, m.across), 1)
	local cw = math.min(math.floor((w - m.gap * (across - 1)) / across), m.cardMax)
	for i, c in model.drops do
		local col, line = (i - 1) % across, (i - 1) // across
		local f, piece = card(c.key, c.color, c.rare, col * (cw + m.gap), y + line * (m.cardH + m.gap), cw, m.cardH, 0.5)
		-- The swatch in a glow of its colour.
		local size = math.floor(math.min(cw * 0.56, m.cardH * 0.4))
		local glowC = Kit.image(f, "Glow", Art.spot, c.color, 0.45)
		glowC.AnchorPoint = Vector2.new(0.5, 0.5)
		glowC.Position = UDim2.fromScale(0.5, 0.36)
		glowC.Size = UDim2.fromOffset(size * 2.3, size * 2.3)
		glowC.ZIndex = 1
		local sw = swatch(f, c.shape, size, c.draw)
		sw.AnchorPoint = Vector2.new(0.5, 0.5)
		sw.Position = UDim2.fromScale(0.5, 0.36)
		sw.ZIndex = 2
		local name = Kit.text(f, "Name", "", m.name, Enum.FontWeight.Heavy, true)
		name.RichText = true
		name.Text = if c.rare then `<font color="#{Parts.C.dusk:ToHex()}">◆</font> {c.name}` else c.name
		name.AnchorPoint = Vector2.new(0.5, 1)
		name.Position = UDim2.new(0.5, 0, 1, -(m.chipH + (if touch then 12 else 20)))
		name.Size = UDim2.new(1, -10, 0, m.name + 4)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = m.name
		limit.MinTextSize = math.floor(m.name * 0.7)
		limit.Parent = name
		name.ZIndex = 3
		piece.tag.root.AnchorPoint = Vector2.new(0.5, 1)
		piece.tag.root.Position = UDim2.new(0.5, 0, 1, -(if touch then 7 else 12))
		-- Its wishlist star, top right, when starred.
		local star = Kit.image(f, "Star", Art.star, Parts.C.sodium)
		star.AnchorPoint = Vector2.new(1, 0)
		star.Position = UDim2.new(1, -(if touch then 6 else 10), 0, if touch then 6 else 10)
		star.Size = UDim2.fromOffset(if touch then 14 else 18, if touch then 14 else 18)
		star.ZIndex = 3
		piece.star = star
	end
	local lines = math.max(math.ceil(n / across), 1)
	y += lines * (m.cardH + m.gap) - m.gap
	scroll.CanvasSize = UDim2.fromOffset(0, y + 2 * inset)

	if touch then
		Parts.scroller(root, scroll, "rail", touch)
		Parts.touchScroll(scroll, function(): boolean
			return not model.busy()
		end)
	end

	local function paint()
		local chosen = model.chosen()
		local clock = model.clock()
		for _, p in pieces do
			local picked = p.key == chosen
			p.edge.Color = if picked then Kit.C.green else Color3.new(1, 1, 1)
			p.edge.Thickness = if picked then 2 else 1
			p.edge.Transparency = if picked then 0 elseif p.over then 0.6 else 0.86
			local to = if p.down then DOWN elseif picked then 1 + p.grow elseif p.over then 1 + p.grow / 2 else 1
			if math.abs(p.scale.Scale - to) > 0.001 then
				TweenService:Create(p.scale, POP, { Scale = to }):Play()
			end
			p.tag.set(model.word(p.key))
			local star = p.star
			if star then
				star.Visible = model.starred(p.key)
			end
			local ends = p.ends
			if ends then
				ends.Text = clock.hero
			end
		end
		clockText.Text = clock.drops
		fill.Size = UDim2.fromScale(math.clamp(clock.fraction, 0, 1), 1)
		-- The case: FREE while it waits, else when the next one comes.
		local cw2 = model.word(model.case.key)
		caseBig.Text = cw2.text
		caseBig.TextColor3 = if cw2.kind == "plain" then Kit.C.text else Parts.C.sodium
		glow.Visible = cw2.kind ~= "plain"
	end
	paint()
	return {
		root = root,
		paint = paint,
		celebrate = function(key: string)
			for _, p in pieces do
				if p.key == key then
					local size = math.min(p.card.Size.X.Offset, p.card.Size.Y.Offset)
					burst(scroll, p.card.Position, size, Parts.C.sodium, 0)
					sweep(p.card, m.radius, 0, true)
					if not still then
						p.scale.Scale = MOTION.celebrate
						TweenService:Create(p.scale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 + p.grow }):Play()
					end
				end
			end
		end,
	}
end

return Shelf
