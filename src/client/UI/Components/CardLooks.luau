--!strict
-- The looks an item's card can wear in the garage, while the owner chooses
-- (2026-12-23: "for the exclusive effects/boxes themselves as well as the
-- other regular boxes - please make some different versions for all that i
-- can chose from"). Two lists, picked apart from each other.
--
-- The second round, the same day. Of the first (neon, slash, metal, beam;
-- black, burst): "i didnt like any of the new 'boxes color' vars u made. for
-- vip - 1,3,4 are not bad but again could use some work so make more there.
-- again see if u can redo the entire box design to just be better and less
-- ai looking"; and "make sure the items in the boxes dont acutally
-- move/wiggle". So those six are gone (commit 6c68fe2 has them), no picture
-- moves in any look, and the new ones are flat: blocks of one colour with
-- hard edges, no glow behind the picture, no light running round a rim.
--
--   the boxes by rarity (LocalPlayer attribute `GarageBoxes`)
--     color    the tier's colour is the whole ground (Theme.tierCard), as built
--     flat     a dark card; the name stands on a block of the tier's colour
--     line     a dark card, hollow: the tier is its outline and its name
--     corner   the tier's colour folds over the top left corner, its mark on it
--     split    two flat tones of the tier's colour, cut on the game's lean
--     shelf    the thing stands on a floor of the tier's colour
--     bracket  four corner marks in the tier's colour, as a viewfinder's
--     slant    the name on the game's own leaning block, in the tier's colour
--     block    dark above; the name and the price on one block of the
--              tier's colour
--     solid    three tones of the tier's colour: picture, name, foot
--     tab      a tab of the tier's colour hangs from the top edge, its mark
--              on it
--     base     a bar of the tier's colour under the name
--     spine    the tier's colour down the card's left edge
--     sun      a flat half sun of the tier's colour behind the thing, as on
--              a horizon
--     stripe   a pair of racing stripes in the tier's colour
--   and what only a pack has (`GarageVip`)
--     foil     the packs' foil, as built
--     holo     a hologram: its colours roll over one another
--     bar      a bar of gold, its name struck in it
--     sheet    a frame of gold leaf round a dark window
--     prism    a black card; the hologram is its outline, its name's strip
--              and its plate only
--     ingot    a cast bar: flat gold, a light edge above and a dark one below,
--              VIP struck into it
--     ticket   a gold pass: a tear line, a notch at each side, VIP stamped
--     stripe   a dark card with a pair of gold racing stripes
--
-- A common thing is the plainest in every one; a legendary has at most one
-- light that crosses it now and then. The garage shows two buttons that walk
-- the lists; once both are picked the others, the buttons and this file's
-- list go. The store's own cards are not touched.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local Prize = require(script.Parent:WaitForChild("Prize"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local CardLooks = {}

CardLooks.BOXES = "GarageBoxes"
CardLooks.VIP = "GarageVip"
CardLooks.LIST = {
	GarageBoxes = { "color", "flat", "line", "corner", "split", "shelf", "bracket", "slant", "block", "solid", "tab", "base", "spine", "sun", "stripe" },
	GarageVip = { "foil", "holo", "bar", "sheet", "prism", "ingot", "ticket", "stripe" },
} :: { [string]: { string } }

function CardLooks.now(attribute: string): string
	local list = CardLooks.LIST[attribute]
	local v = Players.LocalPlayer:GetAttribute(attribute)
	return if typeof(v) == "string" and table.find(list, v) then v else list[1]
end

-- `back`: the one before (there are fifteen: one way round is a long walk).
function CardLooks.next(attribute: string, back: boolean?)
	local list = CardLooks.LIST[attribute]
	local at = table.find(list, CardLooks.now(attribute)) or 1
	Players.LocalPlayer:SetAttribute(attribute, list[(at - 1 + (if back then -1 else 1)) % #list + 1])
end

-- What the button reads: ‹  BOXES  FLAT 2/15  ›.
function CardLooks.word(attribute: string): string
	local list = CardLooks.LIST[attribute]
	local id = CardLooks.now(attribute)
	return `‹  {if attribute == CardLooks.VIP then "VIP" else "BOXES"}  {string.upper(id)} {table.find(list, id) or 1}/{#list}  ›`
end

-- What a look leaves for the card itself to do.
export type Dress = {
	-- Its outline's colours (nil: the plain hairline), how long a light takes
	-- round it (0: still) and how wide it is (0: none).
	rim: ColorSequence?,
	rimSeconds: number,
	rimWide: number,
	-- The card's corners.
	radius: number,
	-- The picture: how large (1: as ever) and where its middle is (of the
	-- card's width, of the art's height). It never moves.
	size: number,
	at: number,
	atX: number,
	-- The name's strip: its ground and letters (nil: clear, white).
	strip: Color3?,
	stripAlpha: number,
	ink: Color3?,
	-- How see-through the dark band behind the line at the foot is, and that
	-- line's letters where the card is light there (nil: as ever).
	band: number,
	footInk: Color3?,
	-- The tier's small mark in the top corner: whether the card draws it, and
	-- how far in.
	mark: boolean,
	markAt: number,
	-- Where a pack's plate stands, or that the look has drawn its own.
	plateY: number,
	plateOwn: boolean,
}

local WHITE = Color3.new(1, 1, 1)
local hex = Color3.fromHex

local function run(...: string): ColorSequence
	local keys: { ColorSequenceKeypoint } = {}
	local list = { ... }
	for i, c in list do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#list - 1), hex(c)))
	end
	return ColorSequence.new(keys)
end
local function flat(c: string): ColorSequence
	return ColorSequence.new(hex(c))
end
-- Flat blocks with hard edges, one after another along a gradient: each is
-- { where it ends (0..1), its colour }. (A gradient's step, not frames: it
-- keeps the card's round corners, which ClipsDescendants does not cut, and a
-- leaning edge needs no turned frame, which is not cut at all.)
local function blocks(list: { { any } }): ColorSequence
	local keys: { ColorSequenceKeypoint } = {}
	local from = 0
	for i, b in list do
		local to = math.clamp(b[1] :: number, from + 0.002, 1)
		local c = hex(b[2] :: string)
		table.insert(keys, ColorSequenceKeypoint.new(from, c))
		table.insert(keys, ColorSequenceKeypoint.new(if i == #list then 1 else to - 0.001, c))
		from = to
	end
	return ColorSequence.new(keys)
end
-- How far along a gradient turned `turn` degrees (0 to 90) the point x, y of
-- a w by h face is: the gradient runs from the top left corner to the bottom
-- right one, in pixels (measured in Studio, 2026-12-23).
local function along(w: number, h: number, turn: number, x: number, y: number): number
	local c, s = math.cos(math.rad(turn)), math.sin(math.rad(turn))
	return (x * c + y * s) / (w * c + h * s)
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

-- A tier's flat colours: `c` its own, `mid` and `low` two steps down, `deep`
-- near black; `block` what a name stands on and `ink` its letters there (a
-- common thing's block is the card's own violet, its letters light).
local TONE = {
	common = { c = "#8E879C", mid = "#51455F", low = "#3D3150", deep = "#2A2136", block = "#51455F", ink = "#FFF4E8", onC = "#2A2136" },
	rare = { c = "#3FA9FF", mid = "#2C74BE", low = "#1F4F8C", deep = "#15264A", block = "#3FA9FF", ink = "#06162B", onC = "#06162B" },
	epic = { c = "#B05CFF", mid = "#7A3CC8", low = "#552694", deep = "#26124A", block = "#B05CFF", ink = "#1D0836", onC = "#1D0836" },
	legendary = { c = "#FFC03A", mid = "#D8981F", low = "#A26A14", deep = "#3A2408", block = "#FFC03A", ink = "#2A1606", onC = "#2A1606" },
}
-- Each look's own numbers.
local B = {
	-- A legendary's one light: how often it crosses, and how strong.
	sheen = { every = 3.6, strength = 0.45 },
	line = { ground = "#221A2D", wide = 2, inner = 4 },
	-- corner: the fold's legs, of the card's width; its mark, of a leg.
	corner = { leg = 0.38, mark = 0.36, markAt = 0.3 },
	-- split: the cut's lean from level, degrees, and where it crosses the
	-- card's middle, of the art's height.
	split = { lean = 12, at = 0.56 },
	-- shelf: where the floor starts, of the art's height; its front edge.
	shelf = { at = 0.6, edge = 2, wall = "#2B2137" },
	bracket = { ground = "#261D33", inset = 5, long = 0.12, thick = 2, common = "#6A5C7E" },
	ground = "#2A2036", -- a dark card's own flat ground (tab, base, spine, stripe)
	-- tab: where it hangs, its width and drop (of the card's width), the
	-- line along the top edge, its mark (of its width).
	tab = { at = 0.09, wide = 0.22, drop = 0.2, line = 3, mark = 0.56 },
	base = { tall = 3 },
	spine = { wide = 6 },
	-- sun: its width of the card's, its inner disc of that, and how far
	-- under the horizon its middle is (of the art's height).
	sun = { wide = 0.9, inner = 0.68, sink = 0.04, wall = "#2B2137" },
	-- stripe: where the pair starts, each one's width and the gap between,
	-- of the card's width.
	stripe = { at = 0.13, wide = 0.085, gap = 0.035 },
	-- slant: the block's margins in the name's strip (at its sides, above
	-- and below), and the light in a legendary's.
	slant = { side = 5, top = 2, light = "#FFF3C4" },
}

-- A face over the whole card, or `h` of it from `y`.
local function face(root: GuiObject, name: string, colors: ColorSequence, turn: number, y: number?, h: number?, radius: number?): (Frame, UIGradient)
	local f = Make.frame(root, name, WHITE, 0)
	f.Position = UDim2.fromOffset(0, y or 0)
	f.Size = if h then UDim2.new(1, 0, 0, h) else UDim2.fromScale(1, 1)
	if radius ~= 0 then
		Make.corner(f, radius or Theme.radius.md)
	end
	local g = Instance.new("UIGradient")
	g.Color = colors
	g.Rotation = turn
	g.Parent = f
	return f, g
end

-- A soft shade behind the picture, on a ground too bright for it.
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

-- One light across a part of the card now and then (behind the picture
-- unless `over`).
local function sheen(root: Frame, x: number, y: number, w: number, h: number, over: boolean)
	local s = Make.frame(root, "Sheen", WHITE, 0)
	s.Position = UDim2.fromOffset(x, y)
	s.Size = UDim2.fromOffset(w, h)
	s.ZIndex = if over then 2 else 1
	Shine.run(Shine.band(s, B.sheen.strength), B.sheen.every)
end

-- A hairline box, clear inside.
local function outline(root: Frame, x: number, y: number, w: number, h: number, radius: number, color: Color3, thick: number, alpha: number): Frame
	local f = Make.frame(root, "Line")
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	Make.corner(f, radius)
	Make.stroke(f, color, thick, alpha)
	return f
end

local function plain(): Dress
	return {
		rimSeconds = 0, rimWide = Theme.stroke.hair, radius = Theme.radius.md,
		size = 1, at = 0.5, atX = 0.5,
		stripAlpha = 1, band = 0.35,
		mark = true, markAt = 4,
		plateY = 5, plateOwn = false,
	}
end

-- A box of this rarity, in any look but the first. Draws what stands behind the picture on `root`.
-- `artH`, `nameH`: the picture's room and the name's strip.
function CardLooks.box(look: string, root: Frame, tier: string, w: number, h: number, artH: number, nameH: number): Dress
	local d = plain()
	local k = (TONE :: any)[tier] or TONE.common
	local common = k == TONE.common
	local legend = tier == "legendary"
	local c = hex(k.c)
	if look == "flat" then
		-- Three flat blocks: the card, the name's in the tier's colour, the
		-- foot.
		d.strip, d.stripAlpha, d.ink = hex(k.block), 0, hex(k.ink)
		d.band = 0
		if not common then
			d.rim, d.rimWide = ColorSequence.new(c), Theme.stroke.rare
		end
		if legend then
			sheen(root, 0, artH, w, nameH, true)
		end
	elseif look == "line" then
		face(root, "Ground", flat(B.line.ground), 0)
		if not common then
			d.rim, d.rimWide = ColorSequence.new(c), B.line.wide
			d.ink = c
		end
		if legend then
			-- A second line inside the first.
			local i = B.line.inner
			outline(root, i, i, w - 2 * i, artH - i - 2, Theme.radius.sm, c, 1, 0.35)
		end
	elseif look == "corner" then
		local leg = math.floor(w * B.corner.leg)
		face(root, "Ground", blocks({ { along(w, h, 45, leg, 0), if common then k.mid else k.c }, { 1, "#2E2339" } }), 45)
		local size = math.floor(leg * B.corner.mark)
		local mark = TierMark.new(root, tier, size, hex(if common then k.c else k.onC))
		mark.Position = UDim2.fromOffset(math.floor(leg * B.corner.markAt - size / 2), math.floor(leg * B.corner.markAt - size / 2))
		mark.ZIndex = 3
		d.mark = false
		if not common then
			d.rim, d.rimWide = ColorSequence.new(c), Theme.stroke.rare
		end
		if legend then
			sheen(root, 0, 0, w, artH, false)
		end
	elseif look == "split" then
		local turn = 90 - B.split.lean
		face(root, "Ground", blocks({ { along(w, h, turn, w / 2, artH * B.split.at), k.mid }, { 1, k.low } }), turn)
		d.strip, d.stripAlpha = hex(k.deep), 0
		d.band = 0
		if not common then
			d.rim, d.rimWide = ColorSequence.new(c), Theme.stroke.rare
		end
		if legend then
			sheen(root, 0, 0, w, artH, false)
		end
	elseif look == "shelf" then
		local floorY = math.floor(artH * B.shelf.at)
		face(root, "Ground", blocks({
			{ floorY / h, B.shelf.wall },
			{ (floorY + B.shelf.edge) / h, if common then k.mid else k.c },
			{ 1, if common then k.low else k.mid },
		}), 90)
		d.strip, d.stripAlpha = hex(k.deep), 0
		d.band = 0
		if legend then
			sheen(root, 0, floorY, w, artH - floorY, false)
		end
	elseif look == "bracket" then
		face(root, "Ground", flat(B.bracket.ground), 0)
		local tone = if common then hex(B.bracket.common) else c
		local inset, long, thick = B.bracket.inset, math.floor(w * B.bracket.long), B.bracket.thick
		for _, sx in { 0, 1 } do
			for _, sy in { 0, 1 } do
				local x = if sx == 0 then inset else w - inset
				local y = if sy == 0 then inset else artH - 3
				for _, upright in { false, true } do
					local bar = Make.frame(root, "Bracket", tone, 0)
					bar.AnchorPoint = Vector2.new(sx, sy)
					bar.Position = UDim2.fromOffset(x, y)
					bar.Size = if upright then UDim2.fromOffset(thick, long) else UDim2.fromOffset(long, thick)
				end
			end
		end
		d.markAt = inset + thick + 3
		if not common then
			d.ink = c
		end
	elseif look == "block" then
		face(root, "Ground", blocks({ { artH / h, "#2E2339" }, { 1, k.block } }), 90)
		d.ink, d.footInk = hex(k.ink), hex(k.ink)
		d.band = 1
		if not common then
			d.rim, d.rimWide = ColorSequence.new(c), Theme.stroke.rare
		end
		if legend then
			sheen(root, 0, artH, w, h - artH, false)
		end
	elseif look == "solid" then
		face(root, "Ground", blocks({ { artH / h, if common then k.low else k.mid }, { 1, k.deep } }), 90)
		d.strip, d.stripAlpha, d.ink = hex(k.block), 0, hex(k.ink)
		d.band = 1
		if not common then
			d.rim, d.rimWide = ColorSequence.new(c), Theme.stroke.rare
		end
		if legend then
			sheen(root, 0, 0, w, artH, false)
		end
	elseif look == "tab" then
		local k2 = B.tab
		local tone = if common then k.mid else k.c
		face(root, "Ground", blocks({ { k2.line / h, tone }, { 1, B.ground } }), 90)
		local tw, th = math.floor(w * k2.wide), math.floor(w * k2.drop)
		-- (Hung from above the card, which cuts it: only its lower corners
		-- are round.)
		local tab = Make.frame(root, "Tab", hex(tone), 0)
		tab.Position = UDim2.fromOffset(math.floor(w * k2.at), -Theme.radius.sm)
		tab.Size = UDim2.fromOffset(tw, th + Theme.radius.sm)
		Make.corner(tab, Theme.radius.sm - 2)
		local size = math.floor(tw * k2.mark)
		local mark = TierMark.new(tab, tier, size, hex(if common then k.c else k.onC))
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.new(0.5, 0, 0, Theme.radius.sm + th / 2)
		d.mark = false
	elseif look == "base" then
		-- (Under the name, not along the card's foot: there it ran into the
		-- price.)
		local top = artH + nameH
		face(root, "Ground", blocks({ { (top - 1) / h, B.ground }, { (top - 1 + B.base.tall) / h, if common then k.mid else k.c }, { 1, B.ground } }), 90)
		d.band = 1
	elseif look == "spine" then
		local wide = B.spine.wide
		face(root, "Ground", blocks({ { wide / w, if common then k.mid else k.c }, { 1, B.ground } }), 0)
		if not common then
			local size = math.max(14, math.floor(h * 0.15))
			local badge = TierMark.badge(root, tier, size)
			badge.Position = UDim2.fromOffset(wide + 4, 4)
			badge.ZIndex = 3
		end
		d.mark = false
		d.band = 1
	elseif look == "sun" then
		local k2 = B.sun
		face(root, "Ground", flat(k2.wall), 0)
		local across = math.floor(w * k2.wide)
		for i, tone in { if common then k.low else k.mid, if common then k.mid else k.c } do
			local disc = Make.frame(root, "Sun", hex(tone), 0)
			local size = if i == 1 then across else math.floor(across * k2.inner)
			disc.AnchorPoint = Vector2.new(0.5, 0.5)
			disc.Position = UDim2.fromOffset(w / 2, artH + math.floor(artH * k2.sink))
			disc.Size = UDim2.fromOffset(size, size)
			Make.corner(disc, Theme.radius.pill)
		end
		d.strip, d.stripAlpha = hex(k.deep), 0
		d.band = 0
	elseif look == "stripe" then
		local k2 = B.stripe
		local tone = if common then k.mid else k.c
		face(root, "Ground", flat(B.ground), 0)
		face(root, "Stripes", blocks({
			{ k2.at, B.ground },
			{ k2.at + k2.wide, tone },
			{ k2.at + k2.wide + k2.gap, B.ground },
			{ k2.at + 2 * k2.wide + k2.gap, tone },
			{ 1, B.ground },
		}), 0, 0, artH)
		if legend then
			sheen(root, 0, 0, w, artH, false)
		end
	else
		-- slant: the block the game's buttons and tabs are, under the name.
		local k2 = B.slant
		local block = Make.image(root, "Block", "", if legend then WHITE else hex(k.block))
		block.Position = UDim2.fromOffset(k2.side, artH + k2.top)
		block.Size = UDim2.fromOffset(w - 2 * k2.side, nameH - 2 * k2.top)
		Make.shape(block, nameH - 2 * k2.top)
		if legend then
			-- (The light is in the block's own colours, so it keeps its lean.)
			local g = Instance.new("UIGradient")
			g.Rotation = 20
			g.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, c),
				ColorSequenceKeypoint.new(0.38, c),
				ColorSequenceKeypoint.new(0.5, hex(k2.light)),
				ColorSequenceKeypoint.new(0.62, c),
				ColorSequenceKeypoint.new(1, c),
			})
			g.Offset = Vector2.new(-1, 0)
			g.Parent = block
			Shine.run(g, B.sheen.every)
		end
		d.ink = hex(k.ink)
	end
	return d
end

local HOLO = {
	ground = run("#5B7BFF", "#7FF0E6", "#FFF3B8", "#FF9ED2", "#A77BFF", "#6FD8FF"),
	over = run("#FF8AD0", "#FFFFFF", "#8AF0FF", "#FFFFFF", "#C79BFF"),
	rim = run("#7FF0E6", "#FFFFFF", "#FF9ED2", "#A77BFF", "#7FF0E6"),
	ink = "#1A1030",
}
-- Gold leaf, and the cast bar's and the pass's flat golds.
local LEAF = run("#A8742C", "#E6BD72", "#FFF6DA", "#E9BC68", "#B07A30")
local V = {
	sheet = { pad = 5, well = "#1B1220", seconds = 3.4, far = 0.4 },
	prism = { ground = "#140E1C", rimSeconds = 6 },
	ingot = {
		radius = 4, bevel = 4,
		face = "#E3B048", light = "#FFEBA8", dark = "#93621A", left = "#F2CC78", right = "#BD8A2A",
		cut = "#A87824", struck = "#7A5210", every = 3.4, strength = 0.3,
		-- The picture, smaller and lower, clear of the letters.
		size = 0.9, at = 0.54,
	},
	ticket = {
		radius = 5, paper = "#EDCB7C", stub = "#E2BB66", tear = "#9A7228", hole = "#20182B",
		notch = 6, dash = 5, gap = 4, turn = -7,
		size = 0.9, at = 0.54,
	},
	stripe = { ground = "#1E1228" },
}
-- A capital's width, of its size (Prize's plate measures the same way).
local EM = 0.49

-- A pack's name on a small plate of the look's own, top right.
local function tag(root: Frame, text: string, h: number, y: number): (Frame, TextLabel)
	local f = Make.frame(root, "Only", WHITE, 0)
	f.AnchorPoint = Vector2.new(1, 0)
	f.Position = UDim2.new(1, -math.min(y, 9), 0, y)
	f.Size = UDim2.fromOffset(math.ceil(#text * h * 0.76 * EM + h * 0.9), h)
	f.ZIndex = 3
	local word = Make.text(f, "Word", text, Theme.type.hero, INK)
	word.TextSize = math.floor(h * 0.76)
	word.TextTruncate = Enum.TextTruncate.None
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.Size = UDim2.fromScale(1, 1)
	word.ZIndex = 2
	return f, word
end

-- A card of what only a pack has (any look but the first, which is
-- ItemCard's own, as `color` is). `only`: the pack's name.
function CardLooks.vip(look: string, root: Frame, only: string, w: number, h: number, artH: number, nameH: number): Dress
	local d = plain()
	d.rim, d.rimSeconds, d.rimWide = Prize.RIM, Prize.RIM_SECONDS, Theme.stroke.rare
	d.strip, d.stripAlpha, d.ink = Theme.color.ground, 0.12, Theme.pack.vip.mid
	d.mark = false
	local mid = artH / 2
	local plateH = math.max(13, math.floor(h * 0.13))
	if look == "holo" then
		local _, g = face(root, "Ground", HOLO.ground, 35)
		rolling(g, 3, 0.45)
		local over, o = face(root, "Over", HOLO.over, -30)
		over.BackgroundTransparency = 0.2
		o.Transparency = clear(0, 1, 0.22, 0.55, 0.36, 1, 0.52, 0.35, 0.66, 1, 0.82, 0.6, 1, 1)
		o.Offset = Vector2.new(0.4, 0)
		Shine.sway(o, 2.1, { Offset = Vector2.new(-0.4, 0) })
		lamp(root, w / 2, mid, w * 0.9, artH, hex(HOLO.ink), 0.45)
		d.rim, d.rimWide = HOLO.rim, 2
		d.strip, d.ink = hex(HOLO.ink), hex("#D8FBFF")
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
	elseif look == "sheet" then
		-- Gold leaf as a frame; the thing in a dark window, where it reads.
		local _, g = face(root, "Ground", LEAF, 30)
		rolling(g, V.sheet.seconds, V.sheet.far)
		local pad = V.sheet.pad
		local well = Make.frame(root, "Well", hex(V.sheet.well), 0)
		well.Position = UDim2.fromOffset(pad, pad)
		well.Size = UDim2.fromOffset(w - 2 * pad, artH - pad - 1)
		Make.corner(well, Theme.radius.sm)
		Make.stroke(well, INK, 1, 0.5)
		d.rim, d.rimSeconds = run("#FFF2C0", "#9A6420"), 0
		d.stripAlpha, d.ink = 1, INK
		d.band = 0
		d.at, d.size = 0.53, 0.9
		d.plateY = 9
	elseif look == "prism" then
		-- Black, with the hologram only where a card has an edge: its
		-- outline, the name's strip, the plate.
		face(root, "Ground", flat(V.prism.ground), 0)
		local _, g = face(root, "Strip", HOLO.ground, 0, artH, nameH, 0)
		rolling(g, 3, 0.45)
		local plate = tag(root, only, plateH, 6)
		Make.corner(plate, math.max(3, math.floor(plateH * 0.22)))
		local pg = Instance.new("UIGradient")
		pg.Color = HOLO.ground
		pg.Parent = plate
		rolling(pg, 3, 0.45)
		d.rim, d.rimSeconds, d.rimWide = HOLO.rim, V.prism.rimSeconds, 2
		d.stripAlpha, d.ink = 1, hex(HOLO.ink)
		d.plateOwn = true
	elseif look == "ingot" then
		-- A cast bar, flat: a light edge above and at its left, a dark one
		-- below and at its right, a cut line over the foot.
		local k = V.ingot
		local top = artH + nameH
		face(root, "Ground", blocks({
			{ k.bevel / h, k.light },
			{ top / h, k.face },
			{ (top + 1) / h, k.cut },
			{ (top + 2) / h, k.light },
			{ (h - k.bevel) / h, k.face },
			{ 1, k.dark },
		}), 90, nil, nil, k.radius)
		for i, tone in { k.left, k.right } do
			local side = Make.frame(root, "Bevel", hex(tone), 0)
			side.AnchorPoint = Vector2.new(i - 1, 0)
			side.Position = UDim2.new(i - 1, 0, 0, k.bevel)
			side.Size = UDim2.new(0, k.bevel, 1, -2 * k.bevel)
		end
		-- VIP struck in: dark letters, a light edge under them.
		for i, tone in { k.light, k.struck } do
			local _, word = tag(root, only, plateH + 2, 6)
			local plate = word.Parent :: Frame
			plate.BackgroundTransparency = 1
			plate.Position += UDim2.fromOffset(2 - i, 2 - i)
			plate.ZIndex = 2 + i
			word.TextColor3 = hex(tone)
		end
		Shine.run(Shine.sheenOn(root, k.radius, k.strength), k.every)
		d.radius = k.radius
		d.size, d.at = k.size, k.at
		d.rim, d.rimSeconds, d.rimWide = run("#FFF6D0", "#8F5E18"), 0, 1
		d.stripAlpha, d.ink = 1, INK
		d.band, d.footInk = 1, INK
		d.plateOwn = true
	elseif look == "ticket" then
		-- A gold pass: the thing above a tear line, its name on the stub.
		local k = V.ticket
		face(root, "Ground", blocks({ { artH / h, k.paper }, { 1, k.stub } }), 90, nil, nil, k.radius)
		local step = k.dash + k.gap
		local n = math.floor((w - 2 * k.notch - k.gap) / step)
		local x0 = math.floor((w - n * step + k.gap) / 2)
		for i = 0, n - 1 do
			local dash = Make.frame(root, "Tear", hex(k.tear), 0)
			dash.Position = UDim2.fromOffset(x0 + i * step, artH - 2)
			dash.Size = UDim2.fromOffset(k.dash, 2)
		end
		for _, x in { 0, w } do
			local hole = Make.frame(root, "Notch", hex(k.hole), 0)
			hole.AnchorPoint = Vector2.new(0.5, 0.5)
			hole.Position = UDim2.fromOffset(x, artH - 1)
			hole.Size = UDim2.fromOffset(2 * k.notch, 2 * k.notch)
			hole.ZIndex = 2
			Make.corner(hole, Theme.radius.pill)
		end
		-- VIP as a rubber stamp.
		local plate = tag(root, only, plateH, 6)
		plate.BackgroundTransparency = 1
		plate.Rotation = k.turn
		Make.corner(plate, 3)
		Make.stroke(plate, INK, 1.5, 0.1)
		d.radius = k.radius
		d.size, d.at = k.size, k.at
		d.rimWide = 0
		d.stripAlpha, d.ink = 1, INK
		d.band, d.footInk = 1, INK
		d.plateOwn = true
	else
		-- stripe: a pair of racing stripes down a dark card.
		local k = { ground = V.stripe.ground, at = B.stripe.at, wide = B.stripe.wide, gap = B.stripe.gap }
		local gold = "#" .. GOLD:ToHex()
		face(root, "Ground", flat(k.ground), 0)
		face(root, "Stripes", blocks({
			{ k.at, k.ground },
			{ k.at + k.wide, gold },
			{ k.at + k.wide + k.gap, k.ground },
			{ k.at + 2 * k.wide + k.gap, gold },
			{ 1, k.ground },
		}), 0, 0, artH)
		d.rim, d.rimSeconds = ColorSequence.new(GOLD), 0
	end
	return d
end

-- One way round for ever: an outline's light.
function CardLooks.round(g: UIGradient, seconds: number)
	if seconds > 0 and not Motion.calm() then
		TweenService:Create(g, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = g.Rotation + 360 }):Play()
	end
end

return CardLooks
