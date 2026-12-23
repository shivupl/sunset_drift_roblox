--!strict
-- The looks an item's card can wear in the garage, while the owner chooses
-- (2026-12-23: "for the exclusive effects/boxes themselves as well as the
-- other regular boxes - please make some different versions for all that i
-- can chose from"). Two lists, picked apart from each other:
--
--   the boxes by rarity (LocalPlayer attribute `GarageBoxes`)
--     color  the tier's colour is the whole ground (Theme.tierCard), as built
--     neon   a black box; the tier is a lit tube round it, its light falling in
--     slash  a dark box with one leaning block of the tier's colour behind
--            the picture, the game's own slant
--     metal  a frame of metal: steel, blue steel, violet chrome, gold; the
--            name struck on the metal in dark letters
--     beam   a dark box with the tier's light standing up out of its floor
--   and what only a pack has (`GarageVip`)
--     foil   the packs' foil, as built
--     black  a black card, gold lined twice, its name in gold leaf
--     holo   a hologram: its colours roll over one another
--     bar    a bar of gold, its name struck in it
--     burst  a box shorter than its neighbours whose picture stands out of
--            its top
--
-- In every one of them a common thing is the plainest and still, and each
-- step up adds something that moves (Theme.tierCard). The garage shows two
-- buttons that walk the lists; once both are picked the others, the buttons
-- and this file's list go. The store's own cards are not touched.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local CardLooks = {}

CardLooks.BOXES = "GarageBoxes"
CardLooks.VIP = "GarageVip"
CardLooks.LIST = {
	GarageBoxes = { "color", "neon", "slash", "metal", "beam" },
	GarageVip = { "foil", "black", "holo", "bar", "burst" },
} :: { [string]: { string } }

function CardLooks.now(attribute: string): string
	local list = CardLooks.LIST[attribute]
	local v = Players.LocalPlayer:GetAttribute(attribute)
	return if typeof(v) == "string" and table.find(list, v) then v else list[1]
end

function CardLooks.next(attribute: string)
	local list = CardLooks.LIST[attribute]
	local at = table.find(list, CardLooks.now(attribute)) or 1
	Players.LocalPlayer:SetAttribute(attribute, list[at % #list + 1])
end

-- What the button reads: BOXES  NEON 2/5.
function CardLooks.word(attribute: string): string
	local list = CardLooks.LIST[attribute]
	local id = CardLooks.now(attribute)
	return `{if attribute == CardLooks.VIP then "VIP" else "BOXES"}  {string.upper(id)} {table.find(list, id) or 1}/{#list}`
end

-- What a look leaves for the card itself to do.
export type Dress = {
	-- Its outline, and what wears it (nil: the card).
	edgeOn: GuiObject?,
	rim: ColorSequence?,
	rimSeconds: number,
	rimWide: number,
	-- The picture: how much it floats (of the card's height), how large
	-- (1: as ever) and where its middle is (of the art's height).
	float: number,
	size: number,
	at: number,
	-- The name's strip: its ground and letters (nil: clear, white).
	strip: Color3?,
	stripAlpha: number,
	ink: Color3?,
	leaf: ColorSequence?,
	-- How see-through the dark band behind the line at the foot is.
	band: number,
	-- Where a pack's plate stands.
	plateY: number,
}

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local hex = Color3.fromHex

local function run(...: string): ColorSequence
	local keys: { ColorSequenceKeypoint } = {}
	local list = { ... }
	for i, c in list do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#list - 1), hex(c)))
	end
	return ColorSequence.new(keys)
end
-- Alternating place and see-throughness.
local function clear(...: number): NumberSequence
	local keys: { NumberSequenceKeypoint } = {}
	local list = { ... }
	for i = 1, #list, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(list[i], list[i + 1]))
	end
	return NumberSequence.new(keys)
end

local INK = Prize.INK
local GOLD = Theme.color.gold

-- Each tier's numbers for each look. `rim` nil: the plain hairline.
local T = {
	neon = {
		ground = run("#0D0913", "#171020"),
		depth = 0.2, -- how far in the tube's light falls, of the width
		common = { light = "#6D6480", bright = 0.86, rim = nil :: ColorSequence?, seconds = 0, wide = 1, breathe = 0 },
		rare = { light = "#2FA0FF", bright = 0.5, rim = run("#5DBBFF", "#2FA0FF", "#5DBBFF") :: ColorSequence?, seconds = 0, wide = 2, breathe = 0 },
		epic = { light = "#A63CFF", bright = 0.35, rim = run("#A63CFF", "#C98AFF", "#FFFFFF", "#C98AFF", "#A63CFF") :: ColorSequence?, seconds = 4, wide = 2, breathe = 0 },
		legendary = { light = "#FFB224", bright = 0.2, rim = run("#FF9A1A", "#FFD25A", "#FFFFFF", "#FFD25A", "#FF9A1A") :: ColorSequence?, seconds = 2.4, wide = 2.5, breathe = 0.6 },
	},
	slash = {
		turn = 24, -- the block's lean, degrees
		common = { dark = "#241B30", a = "#443853", b = "#352A44", line = "#51455F" },
		rare = { dark = "#14182B", a = "#3FA2F2", b = "#1C5CA8", line = "#7CC8FF" },
		epic = { dark = "#1A0F2B", a = "#B65BFF", b = "#6A25B8", line = "#E0B4FF" },
		legendary = { dark = "#22130C", a = "#FFCB4A", b = "#C06E12", line = "#FFF0B8" },
	},
	metal = {
		frame = 5, -- the frame's width, pixels
		common = { metal = run("#67617A", "#968FA6", "#736C85", "#8F889F", "#67617A"), well = "#2A2136", ink = "#17111F", roll = 0, sheen = 0 },
		rare = { metal = run("#3E7DBE", "#A8DBFF", "#5A9BD8", "#BFE6FF", "#3E7DBE"), well = "#101C33", ink = "#071426", roll = 0, sheen = 0 },
		epic = { metal = run("#9550E0", "#EBCBFF", "#A968EE", "#F3DCFF", "#9550E0"), well = "#1C0F30", ink = "#1D0836", roll = 3.6, sheen = 0 },
		legendary = { metal = run("#B87A1C", "#FFE9A0", "#D99A2E", "#FFF7D6", "#B87A1C"), well = "#2A170A", ink = "#2A1606", roll = 2.2, sheen = 4 },
	},
	beam = {
		ground = run("#171020", "#1E1529", "#2A2036"),
		common = { light = "#8A8398", fan = 1, floor = 0.72, bar = "#5D5470", sway = 0 },
		rare = { light = "#3FA9FF", fan = 0.62, floor = 0.35, bar = "#3FA9FF", sway = 0 },
		epic = { light = "#B65BFF", fan = 0.4, floor = 0.2, bar = "#B65BFF", sway = 3.2 },
		legendary = { light = "#FFB62E", fan = 0.1, floor = 0.05, bar = "#FFC83D", sway = 2.2 },
	},
}

-- A face over the whole card, or `h` of it from `y`.
local function face(root: GuiObject, name: string, colors: ColorSequence, turn: number, y: number?, h: number?): (Frame, UIGradient)
	local f = Make.frame(root, name, WHITE, 0)
	f.Position = UDim2.fromOffset(0, y or 0)
	f.Size = if h then UDim2.new(1, 0, 0, h) else UDim2.fromScale(1, 1)
	Make.corner(f, Theme.radius.md)
	local g = Instance.new("UIGradient")
	g.Color = colors
	g.Rotation = turn
	g.Parent = f
	return f, g
end

-- Light falling in from the card's four sides.
local function inward(root: Frame, w: number, h: number, depth: number, color: Color3, alpha: number): { Frame }
	local out: { Frame } = {}
	for i, turn in { 90, 180, 270, 0 } do
		local upright = i % 2 == 1
		local f = Make.frame(root, "Tube", color, 0)
		f.Size = if upright then UDim2.fromOffset(w, depth) else UDim2.fromOffset(depth, h)
		f.AnchorPoint = Vector2.new(if i == 2 then 1 else 0, if i == 3 then 1 else 0)
		f.Position = UDim2.fromScale(if i == 2 then 1 else 0, if i == 3 then 1 else 0)
		Make.corner(f, Theme.radius.md)
		local g = Instance.new("UIGradient")
		g.Rotation = turn
		g.Transparency = clear(0, alpha, 0.35, alpha + (1 - alpha) * 0.62, 1, 1)
		g.Parent = f
		table.insert(out, f)
	end
	return out
end

-- A soft light behind the picture.
local function lamp(root: Frame, x: number, y: number, w: number, h: number, color: Color3, alpha: number): ImageLabel
	local l = Make.image(root, "Lamp", Make.art.spot, color, alpha)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.ScaleType = Enum.ScaleType.Stretch
	return l
end

local function rolling(g: UIGradient, seconds: number, far: number)
	g.Offset = Vector2.new(-far, 0)
	Shine.sway(g, seconds, { Offset = Vector2.new(far, 0) })
end

local function plain(): Dress
	return { rimSeconds = 0, rimWide = Theme.stroke.hair, float = 0, size = 1, at = 0.5, stripAlpha = 1, band = 0.35, plateY = 5 }
end

-- A box of this rarity, in any look but the first. Draws what stands behind the picture on `root`.
-- `artH`, `nameH`: the picture's room and the name's strip.
function CardLooks.box(look: string, root: Frame, tier: string, w: number, h: number, artH: number, nameH: number): Dress
	local d = plain()
	local legend = tier == "legendary"
	if look == "neon" then
		local k = (T.neon :: any)[tier] or T.neon.common
		face(root, "Ground", T.neon.ground, 90)
		local light = hex(k.light)
		for _, f in inward(root, w, h, math.floor(w * T.neon.depth), light, k.bright) do
			if k.breathe > 0 then
				Shine.sway(f, 1.4, { BackgroundTransparency = k.breathe })
			end
		end
		lamp(root, w / 2, artH / 2, w * 0.9, artH, light, if tier == "common" then 0.8 else 0.45)
		d.rim, d.rimSeconds, d.rimWide = k.rim, k.seconds, k.wide
		d.float = if legend then Theme.tierCard.legendary.float else 0
	elseif look == "slash" then
		local k = (T.slash :: any)[tier] or T.slash.common
		local dark, a, b, line = hex(k.dark), hex(k.a), hex(k.b), hex(k.line)
		local at = ColorSequenceKeypoint.new
		-- (A gradient's step, not a turned frame: it keeps the card's round
		-- corners.)
		face(root, "Ground", ColorSequence.new({
			at(0, dark), at(0.17, dark), at(0.171, line), at(0.195, line), at(0.196, dark),
			at(0.235, dark), at(0.236, a), at(0.76, b), at(0.761, dark),
			at(0.8, dark), at(0.801, line), at(0.825, line), at(0.826, dark), at(1, dark),
		}), T.slash.turn)
		if tier ~= "common" then
			lamp(root, w / 2, artH / 2, w * 0.8, artH * 0.9, line, 0.55)
		end
		if tier == "epic" or legend then
			Shine.run(Shine.sheenOn(root, Theme.radius.md, if legend then 0.25 else 0.6), if legend then 2.6 else 5)
		end
		d.rim = if tier == "common" then nil else ColorSequence.new(line, b)
		d.float = if legend then Theme.tierCard.legendary.float else 0
		-- (The block runs on under the name: a dark strip keeps it read.)
		d.strip, d.stripAlpha, d.band = dark, 0.12, 0.12
	elseif look == "metal" then
		local k = (T.metal :: any)[tier] or T.metal.common
		local _, g = face(root, "Ground", k.metal, 28)
		if k.roll > 0 then
			rolling(g, k.roll, 0.35)
		end
		local pad = T.metal.frame
		local well = Make.frame(root, "Well", hex(k.well), 0)
		well.Position = UDim2.fromOffset(pad, pad)
		well.Size = UDim2.fromOffset(w - 2 * pad, artH - pad)
		Make.corner(well, Theme.radius.sm)
		Make.stroke(well, BLACK, 1, 0.45)
		if tier ~= "common" then
			lamp(root, w / 2, artH / 2 + pad / 2, w * 0.86, artH * 0.92, (Theme.tierCard[tier] and Theme.tierCard[tier].light) or WHITE, 0.5)
		end
		if k.sheen > 0 then
			Shine.run(Shine.sheenOn(root, Theme.radius.md, 0.45), k.sheen)
		end
		d.rim = k.metal
		d.at, d.size = 0.52, 0.9
		d.ink = hex(k.ink)
		d.band = 0.12
		d.float = if legend then Theme.tierCard.legendary.float else 0
	else
		-- beam
		local k = (T.beam :: any)[tier] or T.beam.common
		face(root, "Ground", T.beam.ground, 90)
		local light = hex(k.light)
		local window = Make.frame(root, "Light")
		window.Size = UDim2.fromOffset(w, artH)
		window.ClipsDescendants = true
		if k.fan < 1 then
			local pin = Shine.point(window, "Fan", w / 2, artH)
			local ray = Make.image(pin, "Rays", Make.art.caseRays, light, k.fan)
			ray.AnchorPoint = Vector2.new(0.5, 1)
			ray.Size = UDim2.fromOffset(w * 1.35, artH * 1.15)
			ray.ScaleType = Enum.ScaleType.Stretch
			if k.sway > 0 then
				pin.Rotation = -7
				Shine.sway(pin, k.sway, { Rotation = 7 })
			end
			if legend then
				-- A second fan, the other way: their crossing shimmers.
				local two = Shine.point(window, "Fan2", w / 2, artH)
				local r2 = Make.image(two, "Rays", Make.art.caseRays, WHITE, 0.45)
				r2.AnchorPoint = Vector2.new(0.5, 1)
				r2.Size = UDim2.fromOffset(w * 0.8, artH)
				r2.ScaleType = Enum.ScaleType.Stretch
				two.Rotation = 9
				Shine.sway(two, k.sway * 1.3, { Rotation = -9 })
			end
		end
		lamp(window, w / 2, artH, w * 1.2, artH * 0.7, light, k.floor)
		local bar = Make.frame(root, "Bar", hex(k.bar), 0)
		bar.Position = UDim2.fromOffset(0, artH - 1)
		bar.Size = UDim2.fromOffset(w, if tier == "common" then 1 else 3)
		d.float = if legend then Theme.tierCard.legendary.float elseif tier == "epic" then Theme.tierCard.legendary.float / 2 else 0
		d.rim = if tier == "common" then nil else ColorSequence.new(hex("#3A2E49"), light)
	end
	return d
end

local HOLO = {
	ground = run("#5B7BFF", "#7FF0E6", "#FFF3B8", "#FF9ED2", "#A77BFF", "#6FD8FF"),
	over = run("#FF8AD0", "#FFFFFF", "#8AF0FF", "#FFFFFF", "#C79BFF"),
	rim = run("#7FF0E6", "#FFFFFF", "#FF9ED2", "#A77BFF", "#7FF0E6"),
}
local LEAF = run("#E0A84A", "#FFE9A8", "#FFFBEA", "#FFE09A", "#E0A84A")
-- burst: how far down its neighbours' height its box starts, and its
-- picture, larger than theirs.
local BURST = { drop = 0.13, size = 1.24 }

-- A card of what only a pack has (any look but the first, which is
-- ItemCard's own, as `color` is).
function CardLooks.vip(look: string, root: Frame, w: number, h: number, artH: number, nameH: number): Dress
	local d = plain()
	d.rim, d.rimSeconds, d.rimWide = Prize.RIM, Prize.RIM_SECONDS, Theme.stroke.rare
	d.float = Theme.tierCard.legendary.float
	d.strip, d.stripAlpha, d.ink = Theme.color.ground, 0.12, Theme.pack.vip.mid
	local mid = artH / 2
	if look == "black" then
		face(root, "Ground", run("#241C12", "#0B090A", "#050406"), 60)
		-- (Gold leaf caught by a light: a wide faint band that rolls.)
		local leaf, g = face(root, "Leaf", LEAF, 25)
		leaf.BackgroundTransparency = 0.25
		g.Transparency = clear(0, 1, 0.4, 1, 0.5, 0.55, 0.6, 1, 1, 1)
		rolling(g, 2.8, 0.75)
		lamp(root, w / 2, mid, w * 0.95, artH * 1.05, hex("#FFC65A"), 0.42)
		local inner = Make.frame(root, "Inner")
		inner.Position = UDim2.fromOffset(4, 4)
		inner.Size = UDim2.fromOffset(w - 8, artH + nameH - 6)
		Make.corner(inner, Theme.radius.sm)
		Make.stroke(inner, GOLD, 1, 0.45)
		d.rimWide = 2
		d.stripAlpha, d.leaf = 1, LEAF
		d.plateY = 8
	elseif look == "holo" then
		local _, g = face(root, "Ground", HOLO.ground, 35)
		rolling(g, 3, 0.45)
		local over, o = face(root, "Over", HOLO.over, -30)
		over.BackgroundTransparency = 0.2
		o.Transparency = clear(0, 1, 0.22, 0.55, 0.36, 1, 0.52, 0.35, 0.66, 1, 0.82, 0.6, 1, 1)
		o.Offset = Vector2.new(0.4, 0)
		Shine.sway(o, 2.1, { Offset = Vector2.new(-0.4, 0) })
		lamp(root, w / 2, mid, w * 0.9, artH, hex("#1C1030"), 0.45)
		d.rim, d.rimWide = HOLO.rim, 2
		d.strip, d.ink = hex("#1A1030"), hex("#D8FBFF")
	elseif look == "bar" then
		local ground = face(root, "Ground", ColorSequence.new(WHITE), 0)
		local g = ground:FindFirstChildOfClass("UIGradient")
		if g then
			g:Destroy()
		end
		Prize.foil(ground, true)
		-- The bar's bevel: light at its top edge, dark at its foot.
		local inner = Make.frame(root, "Bevel")
		inner.Position = UDim2.fromOffset(5, 5)
		inner.Size = UDim2.fromOffset(w - 10, artH + nameH - 8)
		Make.corner(inner, Theme.radius.sm)
		local bevel = Make.stroke(inner, WHITE, 1.5, 0)
		local bg = Instance.new("UIGradient")
		bg.Rotation = 90
		bg.Color = run("#8A5A18", "#C48A35", "#FFFBE8")
		bg.Parent = bevel
		lamp(root, w / 2, mid + artH * 0.06, w * 0.86, artH * 0.96, hex("#5A3208"), 0.35)
		Shine.run(Shine.sheenOn(root, Theme.radius.md, 0.2), 3.2)
		d.rim, d.rimSeconds = run("#FFF6D0", "#9A6420"), 0
		d.stripAlpha, d.ink = 1, INK
		d.band = 0.08
		d.plateY = 9
	elseif look == "burst" then
		local top = math.floor(h * BURST.drop)
		root.BackgroundTransparency = 1
		local body = Make.frame(root, "Body", hex("#1C1030"), 0)
		-- (In from the cell's sides by its outline, which the card cuts.)
		body.Position = UDim2.fromOffset(2, top)
		body.Size = UDim2.fromOffset(w - 4, h - top - 2)
		Make.corner(body, Theme.radius.md)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = run("#FFFFFF", "#8C7AA0")
		g.Parent = body
		local window = Make.frame(root, "Light")
		window.Position = UDim2.fromOffset(2, top)
		window.Size = UDim2.fromOffset(w - 4, artH + nameH - top)
		window.ClipsDescendants = true
		Shine.burst(window, w / 2 - 2, mid - top, math.min(w, artH) * 0.85, 4, 0.12, Theme.tierRaySeconds)
		lamp(window, w / 2 - 2, mid - top, w * 0.95, artH * 1.1, hex("#FFB94A"), 0.25)
		d.edgeOn, d.rimWide = body, 2
		d.size = BURST.size
		d.at = 0.52
		d.plateY = top + 6
	end
	return d
end

-- A name in gold leaf, the light rolling along it.
function CardLooks.leaf(o: TextLabel, colors: ColorSequence): UIGradient
	local g = Instance.new("UIGradient")
	g.Color = colors
	g.Parent = o
	rolling(g, 2.8, 0.4)
	return g
end

-- One way round for ever: an outline's light.
function CardLooks.round(g: UIGradient, seconds: number)
	if seconds > 0 and not Motion.calm() then
		TweenService:Create(g, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = g.Rotation + 360 }):Play()
	end
end

return CardLooks
