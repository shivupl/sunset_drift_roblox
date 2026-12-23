--!strict
-- Two looks for a card of what only a pack has, kept for later. The owner
-- chose between versions of the garage's cards on 2026-12-23 (fifteen for
-- the boxes by rarity, eight for a pack's own, on two buttons in the
-- garage) and took the first of each, the ones ItemCard draws itself: the
-- tier's colour as the whole ground (Theme.tierCard) and the packs' foil
-- (Prize). Of the pack's others: "save options 2/3 later for something
-- perhaps in the future". Those two are here; nothing wears them now.
-- ItemCard draws one when its `vipLook` names it:
--     holo   a hologram: its colours roll over one another
--     bar    a bar of gold, its name struck in it
-- The rest are deleted (commits 6c68fe2 and 42f9a25 have them). Lessons
-- from them, in the owner's words: "make sure the items in the boxes dont
-- acutally move/wiggle" (no picture moves in any card), and of glows and
-- lights running round rims, "ai looking".
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local CardLooks = {}

-- What a look leaves for the card itself to do.
export type Dress = {
	-- Its outline's colours, how long a light takes round it (0: still) and
	-- how wide it is.
	rim: ColorSequence,
	rimSeconds: number,
	rimWide: number,
	-- The name's strip: its ground, how see-through, and its letters.
	strip: Color3,
	stripAlpha: number,
	ink: Color3,
	-- How see-through the dark band behind the line at the foot is.
	band: number,
	-- Where the pack's plate stands, from the card's top and right.
	plateY: number,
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
-- Alternating place and see-throughness.
local function clear(...: number): NumberSequence
	local keys: { NumberSequenceKeypoint } = {}
	local list = { ... }
	for i = 1, #list, 2 do
		table.insert(keys, NumberSequenceKeypoint.new(list[i], list[i + 1]))
	end
	return NumberSequence.new(keys)
end

local HOLO = {
	ground = run("#5B7BFF", "#7FF0E6", "#FFF3B8", "#FF9ED2", "#A77BFF", "#6FD8FF"),
	over = run("#FF8AD0", "#FFFFFF", "#8AF0FF", "#FFFFFF", "#C79BFF"),
	rim = run("#7FF0E6", "#FFFFFF", "#FF9ED2", "#A77BFF", "#7FF0E6"),
	dark = "#1A1030", -- the shade behind the picture, and the name's strip
	ink = "#D8FBFF",
	seconds = 3, far = 0.45, -- the ground's roll
	overSeconds = 2.1, overFar = 0.4, -- the second sheet's, the other way
}
local BAR = {
	bevel = run("#8A5A18", "#C48A35", "#FFFBE8"), -- its inner edge, foot to top
	rim = run("#FFF6D0", "#9A6420"),
	shade = "#5A3208", -- behind the picture: the foil is bright
	sheen = 3.2, strength = 0.2, -- a light crosses it every this many seconds
}

-- A face over the whole card.
local function face(root: GuiObject, name: string, colors: ColorSequence, turn: number): (Frame, UIGradient)
	local f = Make.frame(root, name, WHITE, 0)
	f.Size = UDim2.fromScale(1, 1)
	Make.corner(f, Theme.radius.md)
	local g = Instance.new("UIGradient")
	g.Color = colors
	g.Rotation = turn
	g.Parent = f
	return f, g
end

-- A soft shade behind the picture, on a ground too bright for it.
local function lamp(root: Frame, x: number, y: number, w: number, h: number, color: Color3, alpha: number)
	local l = Make.image(root, "Lamp", Make.art.spot, color, alpha)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.ScaleType = Enum.ScaleType.Stretch
end

-- Draws what stands behind the picture on `root`, a card `w` wide whose
-- picture has `artH` and whose name's strip has `nameH`.
function CardLooks.vip(look: string, root: Frame, w: number, artH: number, nameH: number): Dress
	local mid = artH / 2
	if look == "holo" then
		local _, g = face(root, "Ground", HOLO.ground, 35)
		g.Offset = Vector2.new(-HOLO.far, 0)
		Shine.sway(g, HOLO.seconds, { Offset = Vector2.new(HOLO.far, 0) })
		local over, o = face(root, "Over", HOLO.over, -30)
		over.BackgroundTransparency = 0.2
		o.Transparency = clear(0, 1, 0.22, 0.55, 0.36, 1, 0.52, 0.35, 0.66, 1, 0.82, 0.6, 1, 1)
		o.Offset = Vector2.new(HOLO.overFar, 0)
		Shine.sway(o, HOLO.overSeconds, { Offset = Vector2.new(-HOLO.overFar, 0) })
		lamp(root, w / 2, mid, w * 0.9, artH, hex(HOLO.dark), 0.45)
		return {
			rim = HOLO.rim, rimSeconds = Prize.RIM_SECONDS, rimWide = 2,
			strip = hex(HOLO.dark), stripAlpha = 0.12, ink = hex(HOLO.ink),
			band = 0.35, plateY = 5,
		}
	end
	-- bar
	local ground = Make.frame(root, "Ground", WHITE, 0)
	ground.Size = UDim2.fromScale(1, 1)
	Make.corner(ground, Theme.radius.md)
	Prize.foil(ground, true)
	-- The bar's bevel: light at its top edge, dark at its foot.
	local inner = Make.frame(root, "Bevel")
	inner.Position = UDim2.fromOffset(5, 5)
	inner.Size = UDim2.fromOffset(w - 10, artH + nameH - 8)
	Make.corner(inner, Theme.radius.sm)
	local bevel = Make.stroke(inner, WHITE, 1.5, 0)
	local bg = Instance.new("UIGradient")
	bg.Rotation = 90
	bg.Color = BAR.bevel
	bg.Parent = bevel
	lamp(root, w / 2, mid + artH * 0.06, w * 0.86, artH * 0.96, hex(BAR.shade), 0.35)
	Shine.run(Shine.sheenOn(root, Theme.radius.md, BAR.strength), BAR.sheen)
	return {
		rim = BAR.rim, rimSeconds = 0, rimWide = Theme.stroke.rare,
		strip = Theme.color.ground, stripAlpha = 1, ink = Prize.INK,
		band = 0.08, plateY = 9,
	}
end

-- One way round for ever: an outline's light.
function CardLooks.round(g: UIGradient, seconds: number)
	if seconds > 0 and not Motion.calm() then
		TweenService:Create(g, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = g.Rotation + 360 }):Play()
	end
end

return CardLooks
