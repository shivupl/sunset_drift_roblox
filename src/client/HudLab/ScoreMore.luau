--!strict
-- Ten more drift scores (the owner, 2026-12-08, of SunsetHud's eight: "add
-- the options back and create more - these kind of suck"). Those are all
-- outlined words over the sky; each of these has a shape of its own, taken
-- from something already on the screen or in a car:
--
--   twin    the cash's pill again, the multiplier on an orange disc where
--           the coin is, the chain running down round it
--   button  the multiplier on one of the left menu's raised buttons
--   fill    a pill that is itself the chain: its orange runs out
--   ring    a small dial, as the speedometer's ring
--   odo     an odometer's drums, really turning
--   plate   a number plate, Arabic digits over Latin, the multiplier in its strip
--   earn    no points at all: the money this drift is worth
--   dial    the points left of the speedometer, the multiplier right of it
--   big     large, in the middle, under the top row
--   multi   the multiplier first, the points small
--
-- The multiplier is x1 to x9.5. SunsetHud places and drives them.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local R = require(HudLab:WaitForChild("Readouts"))
local Client = HudLab.Parent
local TilePaint = require(Client:WaitForChild("TilePaint"))
local CurrencyChip = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("CurrencyChip"))

local ScoreMore = {}

export type Widget = {
	root: Frame,
	setVisible: (on: boolean) -> (),
	update: (points: number, mult: number, chain: number, angle: number, natl: boolean, dropped: boolean, scale: number, multScale: number) -> (),
	place: () -> (),
	center: () -> Vector2,
	destroy: () -> (),
}
-- SunsetHud's placeTopGap: where HudScorePos says. `bias` 1: against the cash.
export type Place = (root: Frame, holder: Frame, scale: UIScale, minW: number, bias: number?, yShift: number?) -> ()
-- `u`: the cash's height, px. `cashRate`: cash a point.
type Kit = { root: Frame, u: number, place: Place, cashRate: number }

local ORANGE = Theme.color.accent
local CREAM = Theme.color.text
local DARK = Theme.color.block
local DEEP = Color3.fromHex("#120C19")
local GOLD = Color3.fromHex("#FFD15C")
local OFF = Color3.fromHex("#8E8A98")
local WHITE = Color3.new(1, 1, 1)
local PILL_ALPHA = 0.12 -- the cash's

local HEAVY = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local COND = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold)
local LEAN = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)

local function px(n: number): number
	return math.floor(n + 0.5)
end

local function text(parent: Instance, name: string, font: Font, size: number, color: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.FontFace = font
	t.Text = ""
	t.TextColor3 = color
	t.TextSize = px(size)
	t.ZIndex = 3
	t.Parent = parent
	return t
end

local function outline(t: TextLabel, thickness: number)
	W.stroke(t, DEEP, thickness, 0.08)
end

-- The multiplier in a box made for "x3": "x2.5" a size down.
local function setMult(t: TextLabel, m: number, size: number)
	local s = R.mult(math.max(m, 1))
	t.Text = s
	t.TextSize = px(if #s > 2 then size * 0.76 else size)
end

-- Sets the words and answers their width, which changes with how many digits
-- there are and not with which: nothing shakes while the points run.
local function steady(t: TextLabel): (string) -> number
	local last, width = -1, 0
	return function(s: string): number
		if #s ~= last or width == 0 then
			last = #s
			t.Text = (s:gsub("%d", "0"))
			width = math.ceil(t.TextBounds.X) + 1
		end
		t.Text = s
		return width
	end
end

local function holderIn(root: Frame, name: string): (Frame, UIScale)
	local h = W.frame(root, "Score" .. name)
	h.AnchorPoint = Vector2.new(0.5, 0.5)
	h.Visible = false
	h.ZIndex = 4
	local s = Instance.new("UIScale")
	s.Parent = h
	return h, s
end

local function popIn(t: GuiObject): UIScale
	local s = Instance.new("UIScale")
	s.Parent = t
	return s
end

local function gradient(o: Instance, from: Color3, to: Color3, turn: number)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(from, to)
	g.Rotation = turn
	g.Parent = o
end

-- The chain as a bar: set(share left).
local function bar(parent: Frame, height: number, color: Color3): (Frame, (number) -> ())
	local track = W.frame(parent, "Track", DEEP, 0.4)
	track.Size = UDim2.fromOffset(0, height)
	W.corner(track)
	local f = W.frame(track, "Fill", color, 0)
	W.corner(f)
	return track, function(share: number)
		f.Size = UDim2.fromScale(math.clamp(share, 0, 1), 1)
	end
end

-- The chain as a ring running down to the top: two halves, each cut out of a
-- whole circle by a half plane that turns.
local function ring(parent: Frame, side: number, thick: number, color: Color3): (number) -> ()
	local turns: { UIGradient } = {}
	for i = 0, 1 do
		local half = W.frame(parent, "Half" .. i)
		half.ClipsDescendants = true
		half.ZIndex = 2
		half.Position = UDim2.new(0.5, if i == 0 then 0 else -px(side / 2) - thick, 0.5, -px(side / 2) - thick)
		half.Size = UDim2.fromOffset(px(side / 2) + thick, side + 2 * thick)
		local c = W.frame(half, "Circle")
		c.Position = UDim2.fromOffset(if i == 0 then -px(side / 2) else thick, thick)
		c.Size = UDim2.fromOffset(side, side)
		W.corner(c)
		local s = W.stroke(c, color, thick, 0)
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(0.501, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = s
		turns[i + 1] = g
	end
	return function(share: number)
		local a = math.clamp(share, 0, 1) * 360
		turns[1].Rotation = math.min(a, 180)
		turns[2].Rotation = 180 + math.max(a - 180, 0)
	end
end

local function finish(k: Kit, holder: Frame, place: () -> (), update: any): Widget
	return {
		root = holder,
		setVisible = function(on: boolean)
			holder.Visible = on
		end,
		update = update,
		place = place,
		center = function()
			return holder.AbsolutePosition + holder.AbsoluteSize / 2 - k.root.AbsolutePosition
		end,
		destroy = function()
			holder:Destroy()
		end,
	}
end

local function twin(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Twin")
	local barH = px(u * 0.8)
	local back = W.frame(holder, "Back", DARK, PILL_ALPHA)
	back.AnchorPoint = Vector2.new(0, 0.5)
	back.Position = UDim2.new(0, px(u / 2), 0.5, 0)
	W.corner(back)
	local points = text(holder, "Points", COND, u * 0.54, CREAM)
	points.TextXAlignment = Enum.TextXAlignment.Left
	local set = steady(points)
	local disc = W.frame(holder, "Disc", WHITE, 0)
	local side = u - 6
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.new(0, px(u / 2), 0.5, 0)
	disc.Size = UDim2.fromOffset(side, side)
	disc.ZIndex = 2
	W.corner(disc)
	local from, to = TilePaint.raised("store", "fade")
	gradient(disc, from, to, 70)
	local seat = W.frame(holder, "Seat", DARK, 0)
	seat.AnchorPoint = Vector2.new(0.5, 0.5)
	seat.Position = disc.Position
	seat.Size = UDim2.fromOffset(u + 2, u + 2)
	W.corner(seat)
	local drain = ring(disc, side, 3, CREAM)
	local mult = text(disc, "Mult", HEAVY, u * 0.5, WHITE)
	mult.Size = UDim2.fromScale(1, 1)
	local pop = popIn(mult)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, 90, 1, 0)
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		local w = set(Motion.comma(p))
		local x = px(u * 1.16)
		points.Position = UDim2.fromOffset(x, 0)
		points.Size = UDim2.fromOffset(w, u)
		holder.Size = UDim2.fromOffset(x + w + px(u * 0.4), u)
		back.Size = UDim2.new(1, -px(u / 2), 0, barH)
		points.TextColor3 = if dropped then OFF else CREAM
		setMult(mult, m, u * 0.5)
		drain(if dropped then 0 else chain)
	end)
end

local function button(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Button")
	local from, to, lipColor = TilePaint.raised("store", "fade")
	local side, down = px(u * 1.06), math.max(3, px(u * 0.09))
	local tile = W.frame(holder, "Tile")
	tile.Size = UDim2.fromOffset(side, side)
	local pop = popIn(tile)
	for i, c in { lipColor, WHITE } do
		local f = W.frame(tile, if i == 1 then "Lip" else "Face", c, 0)
		f.Position = UDim2.fromOffset(0, if i == 1 then down else 0)
		f.Size = UDim2.fromOffset(side, side - down)
		f.ZIndex = i
		W.corner(f, UDim.new(0, px(side * 0.26)))
		if i == 2 then
			gradient(f, from, to, 70)
		end
	end
	local mult = text(tile, "Mult", HEAVY, u * 0.6, WHITE)
	mult.Size = UDim2.fromOffset(side, side - down)
	local points = text(holder, "Points", HEAVY, u * 0.84, WHITE)
	points.TextXAlignment = Enum.TextXAlignment.Left
	outline(points, 2.5)
	local set = steady(points)
	local track, drain = bar(holder, 5, from)
	local x = side + px(u * 0.2)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, 100, 0.94, 0)
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		local w = set(Motion.comma(p))
		points.Position = UDim2.fromOffset(x, -px(u * 0.04))
		points.Size = UDim2.fromOffset(w, side - 8)
		track.Position = UDim2.fromOffset(x, side - 5)
		track.Size = UDim2.fromOffset(w, 5)
		holder.Size = UDim2.fromOffset(x + w, side)
		points.TextColor3 = if dropped then OFF else WHITE
		setMult(mult, m, u * 0.6)
		drain(if dropped then 0 else chain)
	end)
end

local function fill(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Fill")
	local w, h = px(u * 4), px(u * 0.86)
	holder.Size = UDim2.fromOffset(w, h)
	local back = W.frame(holder, "Back", WHITE, 0.04)
	back.Size = UDim2.fromScale(1, 1)
	W.corner(back)
	local g = Instance.new("UIGradient")
	g.Parent = back
	local points = text(holder, "Points", HEAVY, u * 0.62, WHITE)
	points.TextXAlignment = Enum.TextXAlignment.Left
	points.Position = UDim2.fromOffset(px(u * 0.42), 0)
	points.Size = UDim2.new(1, 0, 1, 0)
	local mult = text(holder, "Mult", HEAVY, u * 0.56, WHITE)
	mult.AnchorPoint = Vector2.new(1, 0)
	mult.Position = UDim2.new(1, -px(u * 0.3), 0, 0)
	mult.Size = UDim2.new(0, px(u * 0.9), 1, 0)
	mult.TextXAlignment = Enum.TextXAlignment.Right
	local pop = popIn(mult)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, w, 0.94, 0)
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		points.Text = Motion.comma(p)
		points.TextColor3 = if dropped then OFF else WHITE
		setMult(mult, m, u * 0.56)
		local at = if dropped then 0.002 else math.clamp(chain, 0.002, 0.997)
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, ORANGE),
			ColorSequenceKeypoint.new(at, ORANGE),
			ColorSequenceKeypoint.new(at + 0.002, DARK),
			ColorSequenceKeypoint.new(1, DARK),
		})
	end)
end

local function dialRing(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Ring")
	local side = px(u * 1.8)
	holder.Size = UDim2.fromOffset(side, side)
	local disc = W.frame(holder, "Disc", DEEP, 0.25)
	disc.AnchorPoint = Vector2.new(0.5, 0.5)
	disc.Position = UDim2.fromScale(0.5, 0.5)
	disc.Size = UDim2.fromOffset(side - 8, side - 8)
	W.corner(disc)
	W.stroke(disc, CREAM, 4, 0.8)
	local drain = ring(disc, side - 8, 4, ORANGE)
	local points = text(disc, "Points", COND, u * 0.66, WHITE)
	points.Size = UDim2.fromScale(1, 0.94)
	local tag = W.frame(holder, "Tag", ORANGE, 0)
	tag.AnchorPoint = Vector2.new(0.5, 0.5)
	tag.Position = UDim2.new(0.5, 0, 1, -4)
	tag.Size = UDim2.fromOffset(px(u * 0.86), px(u * 0.5))
	tag.ZIndex = 3
	W.corner(tag)
	local mult = text(tag, "Mult", HEAVY, u * 0.46, WHITE)
	mult.Size = UDim2.fromScale(1, 1)
	local pop = popIn(tag)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, side, 0.9, px(u * 0.4))
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		local s = Motion.comma(p)
		points.Text = s
		points.TextSize = px(u * (if #s > 6 then 0.44 elseif #s > 5 then 0.52 else 0.66))
		points.TextColor3 = if dropped then OFF else WHITE
		setMult(mult, m, u * 0.46)
		drain(if dropped then 0 else chain)
	end)
end

local function odo(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Odo")
	local DRUMS = 6
	local w, h = px(u * 0.56), px(u * 0.86)
	local case = W.frame(holder, "Case", DEEP, 0)
	case.Size = UDim2.fromOffset(DRUMS * (w + 1) + 5, h + 6)
	W.corner(case, UDim.new(0, 6))
	type Drum = { now: TextLabel, next: TextLabel }
	local drums: { Drum } = {} -- the ones first
	for i = 1, DRUMS do
		local last = i == 1
		local c = W.frame(case, "Drum" .. i, WHITE, 0)
		c.ClipsDescendants = true
		c.Position = UDim2.fromOffset(3 + (DRUMS - i) * (w + 1), 3)
		c.Size = UDim2.fromOffset(w, h)
		-- Round: dark at its top and foot.
		local lit = if last then ORANGE else Color3.fromHex("#3A3342")
		local edge = lit:Lerp(DEEP, 0.75)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, edge), ColorSequenceKeypoint.new(0.5, lit), ColorSequenceKeypoint.new(1, edge) })
		g.Parent = c
		local function digit(name: string): TextLabel
			local t = text(c, name, COND, u * 0.72, WHITE)
			t.Size = UDim2.fromOffset(w, h)
			return t
		end
		drums[i] = { now = digit("Now"), next = digit("Next") }
	end
	local mult = text(holder, "Mult", HEAVY, u * 0.62, WHITE)
	mult.TextXAlignment = Enum.TextXAlignment.Left
	mult.Position = UDim2.fromOffset(case.Size.X.Offset + px(u * 0.16), 0)
	mult.Size = UDim2.fromOffset(px(u * 0.95), h + 6)
	outline(mult, 2.5)
	local pop = popIn(mult)
	local track, drain = bar(holder, 4, ORANGE)
	track.Position = UDim2.fromOffset(0, h + 9)
	track.Size = UDim2.fromOffset(case.Size.X.Offset, 4)
	local full = mult.Position.X.Offset + mult.Size.X.Offset
	holder.Size = UDim2.fromOffset(full, h + 13)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, full, 0.94, 3)
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		-- A drum turns while the one to its right goes from 9 to 0.
		local carry = p % 1
		for i, d in drums do
			local n = math.floor(p / 10 ^ (i - 1)) % 10
			d.now.Text, d.next.Text = tostring(n), tostring((n + 1) % 10)
			local off = px(carry * h)
			d.now.Position, d.next.Position = UDim2.fromOffset(0, -off), UDim2.fromOffset(0, h - off)
			d.now.TextColor3 = if dropped then OFF else WHITE
			d.next.TextColor3 = d.now.TextColor3
			if n ~= 9 then
				carry = 0
			end
		end
		setMult(mult, m, u * 0.62)
		drain(if dropped then 0 else chain)
	end)
end

local ARABIC = { "٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩" }

local function plate(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Plate")
	local w, h, strip = px(u * 3.5), px(u * 1.2), px(u * 0.84)
	local ink = Color3.fromHex("#17151A")
	holder.Size = UDim2.fromOffset(w, h)
	local back = W.frame(holder, "Back", Color3.fromHex("#F4F1EA"), 0)
	back.Position = UDim2.fromOffset(2, 2)
	back.Size = UDim2.new(1, -4, 1, -4)
	W.corner(back, UDim.new(0, 4))
	W.stroke(back, ink, 2, 0)
	local function line(x: number, y: number, lw: number, lh: number)
		local l = W.frame(back, "Line", ink, 0)
		l.Position = UDim2.fromOffset(x, y)
		l.Size = UDim2.fromOffset(lw, lh)
		l.ZIndex = 2
	end
	local iw, ih = w - 4, h - 4
	line(0, px(ih / 2) - 1, iw - strip, 1)
	line(iw - strip, 0, 2, ih)
	local function row(name: string, y: number): TextLabel
		local t = text(back, name, COND, u * 0.56, ink)
		t.Position = UDim2.fromOffset(0, y)
		t.Size = UDim2.fromOffset(iw - strip, px(ih / 2))
		return t
	end
	local top, foot = row("Arabic", 0), row("Latin", px(ih / 2))
	-- The strip empties from its top as the chain runs out.
	local left = W.frame(back, "Left", ORANGE, 0)
	left.AnchorPoint = Vector2.new(1, 1)
	left.Position = UDim2.fromScale(1, 1)
	W.corner(left, UDim.new(0, 3))
	local mult = text(back, "Mult", HEAVY, u * 0.56, ink)
	mult.Position = UDim2.fromOffset(iw - strip + 2, 0)
	mult.Size = UDim2.fromOffset(strip - 2, ih)
	local pop = popIn(mult)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, w, 0.94, 2)
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		local s = tostring(px(p))
		foot.Text = (s:gsub("(%d)", "%1 "):gsub(" $", ""))
		top.Text = (s:gsub("%d", function(d: string)
			return ARABIC[(tonumber(d) or 0) + 1] .. " "
		end):gsub(" $", ""))
		local c = if dropped then OFF else ink
		top.TextColor3, foot.TextColor3 = c, c
		setMult(mult, m, u * 0.56)
		left.Size = UDim2.new(0, strip - 2, if dropped then 0 else math.clamp(chain, 0, 1), 0)
	end)
end

local function earn(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Earn")
	local side = px(u * 0.74)
	local coin = W.image(holder, "Coin", CurrencyChip.COIN)
	coin.AnchorPoint = Vector2.new(0, 0.5)
	coin.Position = UDim2.fromScale(0, 0.5)
	coin.Size = UDim2.fromOffset(side, side)
	local cash = text(holder, "Cash", HEAVY, u * 0.9, GOLD)
	cash.TextXAlignment = Enum.TextXAlignment.Left
	outline(cash, 2.5)
	local set = steady(cash)
	local x = side + px(u * 0.14)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, 80, 0.94, 0)
	end, function(p: number, _m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale = sc * (1 + (msc - 1) * 0.5) -- a step of the multiplier bumps the money
		local w = set("+" .. Motion.comma(math.floor(p * k.cashRate)))
		cash.Position = UDim2.fromOffset(x, 0)
		cash.Size = UDim2.fromOffset(w, u)
		holder.Size = UDim2.fromOffset(x + w, u)
		cash.TextColor3 = if dropped then OFF else GOLD
		local dim = if dropped then 0.4 else (1 - math.clamp(chain, 0, 1)) * 0.45
		cash.TextTransparency, coin.ImageTransparency = dim, dim
	end)
end

local function sides(k: Kit): Widget
	local u = k.u
	local holder, _ = holderIn(k.root, "Dial")
	holder.AnchorPoint = Vector2.zero
	holder.Size = UDim2.fromScale(1, 1)
	local points = text(holder, "Points", LEAN, u * 1.05, WHITE)
	points.AnchorPoint = Vector2.new(1, 1)
	points.TextXAlignment = Enum.TextXAlignment.Right
	outline(points, 2.5)
	local set = steady(points)
	local pop = popIn(points)
	local track, drain = bar(holder, 4, ORANGE)
	track.AnchorPoint = Vector2.new(1, 1)
	local mult = text(holder, "Mult", LEAN, u * 1.05, ORANGE)
	outline(mult, 2.5)
	local mpop = popIn(mult)
	local wide = 60
	local function place()
		-- Beside the speedometer, its feet on the dial's. With no room at its
		-- right (a PC's corner) the multiplier goes over the points.
		local box = k.root:FindFirstChild("Speedo")
		if not box or not box:IsA("GuiObject") then
			return
		end
		local at = box.AbsolutePosition - k.root.AbsolutePosition
		local foot = at.Y + box.AbsoluteSize.Y - 4
		local left, right = at.X - px(u * 0.3), at.X + box.AbsoluteSize.X + px(u * 0.3)
		points.Position = UDim2.fromOffset(left, foot - 6)
		track.Position = UDim2.fromOffset(left, foot)
		local room = k.root.AbsoluteSize.X - right > u * 2
		mult.AnchorPoint = Vector2.new(if room then 0 else 1, 1)
		mult.TextXAlignment = if room then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
		mult.Position = if room then UDim2.fromOffset(right, foot - 6) else UDim2.fromOffset(left, foot - 6 - px(u))
		mult.Size = UDim2.fromOffset(px(u * 1.8), px(u))
	end
	local w = finish(k, holder, place, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		pop.Scale, mpop.Scale = sc, msc
		wide = set(Motion.comma(p))
		points.Size = UDim2.fromOffset(wide, px(u))
		track.Size = UDim2.fromOffset(wide, 4)
		points.TextColor3 = if dropped then OFF else WHITE
		mult.TextColor3 = if dropped then OFF else ORANGE
		mult.Text = R.mult(math.max(m, 1))
		drain(if dropped then 0 else chain)
	end)
	w.center = function()
		return points.AbsolutePosition + points.AbsoluteSize / 2 - k.root.AbsolutePosition
	end
	return w
end

local function big(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Big")
	holder.AnchorPoint = Vector2.new(0.5, 0)
	local h = px(u * 1.5)
	local points = text(holder, "Points", LEAN, u * 1.6, WHITE)
	points.TextXAlignment = Enum.TextXAlignment.Left
	outline(points, 3)
	local set = steady(points)
	local mult = text(holder, "Mult", LEAN, u * 0.95, ORANGE)
	mult.TextXAlignment = Enum.TextXAlignment.Left
	mult.TextYAlignment = Enum.TextYAlignment.Bottom
	outline(mult, 3)
	local mset, pop = steady(mult), popIn(mult)
	local track, drain = bar(holder, 5, ORANGE)
	return finish(k, holder, function()
		-- Its own place: the middle of the screen, under the row and its discs.
		local size, origin = k.root.AbsoluteSize, k.root.AbsolutePosition
		local at = k.root:GetAttribute("RowFoot")
		holder.Position = UDim2.fromOffset(px(size.X / 2), px((if type(at) == "number" then at else 70) - origin.Y + 4))
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		local w = set(Motion.comma(p))
		local mw = mset(R.mult(math.max(m, 1)))
		points.Size = UDim2.fromOffset(w, h)
		mult.Position = UDim2.fromOffset(w + px(u * 0.2), 0)
		mult.Size = UDim2.fromOffset(mw, h - px(u * 0.1))
		holder.Size = UDim2.fromOffset(w + px(u * 0.2) + mw, h + 8)
		track.Position = UDim2.fromOffset(0, h + 1)
		track.Size = UDim2.new(1, 0, 0, 5)
		points.TextColor3 = if dropped then OFF else WHITE
		mult.TextColor3 = if dropped then OFF else ORANGE
		drain(if dropped then 0 else chain)
	end)
end

local function multi(k: Kit): Widget
	local u = k.u
	local holder, scale = holderIn(k.root, "Multi")
	local h = px(u * 1.2)
	local mult = text(holder, "Mult", LEAN, u * 1.5, ORANGE)
	mult.TextXAlignment = Enum.TextXAlignment.Left
	outline(mult, 3)
	local mset, pop = steady(mult), popIn(mult)
	local points = text(holder, "Points", COND, u * 0.62, WHITE)
	points.TextXAlignment = Enum.TextXAlignment.Left
	outline(points, 2.2)
	local set = steady(points)
	local track, drain = bar(holder, 5, ORANGE)
	return finish(k, holder, function()
		k.place(k.root, holder, scale, 100, 0.9, 2)
	end, function(p: number, m: number, chain: number, _a: number, _n: boolean, dropped: boolean, sc: number, msc: number)
		scale.Scale, pop.Scale = sc, msc
		local mw = mset(R.mult(math.max(m, 1)))
		local w = math.max(set(Motion.comma(p)), px(u * 1.4))
		local x = mw + px(u * 0.22)
		mult.Size = UDim2.fromOffset(mw, h)
		points.Position = UDim2.fromOffset(x, px(u * 0.12))
		points.Size = UDim2.fromOffset(w, px(u * 0.62))
		track.Position = UDim2.fromOffset(x, px(u * 0.84))
		track.Size = UDim2.fromOffset(w, 5)
		holder.Size = UDim2.fromOffset(x + w, h)
		points.TextColor3 = if dropped then OFF else WHITE
		mult.TextColor3 = if dropped then OFF else ORANGE
		drain(if dropped then 0 else chain)
	end)
end

ScoreMore.ORDER = { "twin", "button", "fill", "ring", "odo", "plate", "earn", "dial", "big", "multi" }
-- These stand in a place of their own, whatever HudScorePos says.
ScoreMore.FIXED = { dial = true, big = true } :: { [string]: boolean }

local BUILD: { [string]: (Kit) -> Widget } = {
	twin = twin,
	button = button,
	fill = fill,
	ring = dialRing,
	odo = odo,
	plate = plate,
	earn = earn,
	dial = sides,
	big = big,
	multi = multi,
}

-- nil: not one of these.
function ScoreMore.build(id: string, root: Frame, u: number, place: Place, cashRate: number): Widget?
	local b = BUILD[id]
	return if b then b({ root = root, u = u, place = place, cashRate = cashRate }) else nil
end

return ScoreMore
