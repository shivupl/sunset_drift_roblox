--!strict
-- What stands behind a car on its tile at the dealership, by its class:
-- painted metal down to the words. The owner, 2026-12-24, of twelve looks on
-- a CARDS button: "ok lets go with 4" (METAL; the other eleven and the button
-- went: b5a1488 has them).
-- The classes climb as one ladder ("gold and exlusive shoudl stand out more
-- from epic and rare ... an accending order ... of appeal"):
--   common     flat and muted
--   rare       satin metal
--   epic       satin metal, a little brighter
--   legendary  polished gold whose light rolls, a gold line round the tile
--   pack       the packs' own foil, rolling, a wider foil line
-- The light, of eight effects tried on an EFFECT button the same day (still,
-- colour shift, a turning light, hard glints, speed lines, blinds, a light
-- that follows the scrolling; 1262d59 has them): "ok lets go with shine but
-- remove the random white streak that goes by every now and then". That was
-- the band of light that crossed an epic every 7 s: an epic's metal stands
-- still now, as a rare's does.
-- Rules from the owner's earlier rounds: the car's picture never moves; no
-- glow, no soft light, no sparkles, nothing running round a rim (the lines
-- stand still). Under Reduce Motion all of it stands still.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Shine = require(UI:WaitForChild("Shine"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local CarTiles = {}

local WHITE = Color3.new(1, 1, 1)
local function run(...: string): ColorSequence
	local list = { ... }
	local keys: { ColorSequenceKeypoint } = {}
	for i, hex in list do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), Color3.fromHex(hex))
	end
	return ColorSequence.new(keys)
end

-- Metal: its light's lean. A rare's and an epic's are `satin`: this far from
-- polished to flat (polished, they stood as bright as the gold: no ladder).
-- `far`, `seconds`: how far a legendary's light rolls, of the tile, and one
-- way's seconds (a pack's car's are its foil's own: Prize).
local M = { turn = 24, satin = { rare = 0.62, epic = 0.5 } :: { [string]: number }, far = 0.4, seconds = 2.6 }
-- The ladder's line round a tile, just inside its edge: its thickness, and
-- its metal. A legendary's is pale gold on its gold; a pack's the foil's own.
local R = {
	thick = { legendary = 2, pack = 3 } :: { [string]: number },
	turn = 35,
	metal = { legendary = run("#C98A12", "#FFE9A8", "#FFFBEA", "#F5C24A", "#FFE9A8", "#C98A12"), pack = Prize.RIM } :: { [string]: ColorSequence },
}

-- A class's metal on `sheet` (white).
local function metal(sheet: Frame, class: string)
	if class == "pack" then
		Prize.foil(sheet)
		return
	end
	local c = Theme.carTile[class] or Theme.carTile.common
	local colours = c.metal
	local satin = M.satin[class]
	if satin then
		local keys: { ColorSequenceKeypoint } = {}
		for i, k in colours.Keypoints do
			keys[i] = ColorSequenceKeypoint.new(k.Time, k.Value:Lerp(c.wall, satin))
		end
		colours = ColorSequence.new(keys)
	end
	local g = Instance.new("UIGradient")
	g.Color = colours
	g.Rotation = M.turn
	g.Parent = sheet
	if class == "legendary" then
		g.Offset = Vector2.new(-M.far, 0)
		Shine.sway(g, M.seconds, { Offset = Vector2.new(M.far, 0) })
	end
end

-- The ladder's line round the tile, for the classes R.thick names.
local function rim(body: GuiObject, class: string, w: number, h: number)
	local thick = R.thick[class]
	if not thick then
		return
	end
	-- (A stroke is drawn outside its frame.)
	local f = Make.frame(body, "Rim")
	f.Position = UDim2.fromOffset(thick, thick)
	f.Size = UDim2.fromOffset(w - 2 * thick, h - 2 * thick)
	f.ZIndex = 3
	Make.corner(f, Theme.radius.md - thick)
	local g = Instance.new("UIGradient")
	g.Color = R.metal[class]
	g.Rotation = R.turn
	g.Parent = Make.stroke(f, WHITE, thick, 0)
end

-- Draws `class`'s metal on `body`, a tile whose face is `w` by `h`, the words
-- from `foot` down.
function CarTiles.dress(body: GuiObject, class: string, w: number, h: number, foot: number)
	-- (No further than the foot's square head hides: under the whole tile it
	-- showed as a light sliver round the foot's corners.)
	local sheet = Make.frame(body, "Metal", WHITE, 0)
	sheet.Size = UDim2.fromOffset(w, foot + Theme.radius.md)
	Make.corner(sheet, Theme.radius.md)
	metal(sheet, class)
	rim(body, class, w, h)
end

-- The same metal, quiet: a car of yours on the garage's MY CARS (ItemCard's
-- `class`; the owner, 2026-12-25: "also add a subtle effect for car rarity
-- in my cars"). The card's own colour lies over it, `top` see-through at the
-- card's top edge and closed by the words, which stay on the plain card. A
-- common car has none. A legendary's light and a pack's foil roll here too,
-- and nothing else moves. `line`: the card's outline toward the class's.
local SOFT = {
	top = { rare = 0.5, epic = 0.55, legendary = 0.62, pack = 0.66 } :: { [string]: number },
	line = { rare = 0.55, epic = 0.65, legendary = 0.85, pack = 1 } :: { [string]: number },
}
-- `h`: down to the words. Answers with the outline's colour (nil: its own).
function CarTiles.soft(card: GuiObject, class: string, w: number, h: number): Color3?
	local top = SOFT.top[class]
	if not top then
		return nil
	end
	-- (The veil runs a corner past the sheet, closed there: with both ending
	-- together the metal showed as a thin arc round its lower corners.)
	local sheet = Make.frame(card, "Metal", WHITE, 0)
	sheet.Size = UDim2.fromOffset(w, h)
	Make.corner(sheet, Theme.radius.md)
	metal(sheet, class)
	local veil = Make.frame(card, "Veil", Theme.color.panelHi, 0)
	veil.Size = UDim2.fromOffset(w, h + Theme.radius.md)
	Make.corner(veil, Theme.radius.md)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, top),
		NumberSequenceKeypoint.new(0.42, top * 0.7),
		NumberSequenceKeypoint.new(0.85, 0),
		NumberSequenceKeypoint.new(1, 0),
	})
	fall.Parent = veil
	return Theme.color.line:Lerp(Theme.carTile[class].wall, SOFT.line[class])
end

return CarTiles
