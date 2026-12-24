--!strict
-- A car class's mark: on the classes' strip (DealerMenu, at the dealership and
-- on the garage's MY CARS) and on the dealership's picked car's chip
-- (DealerLot). The owner, 2026-12-24, of the strip: "icons and everything needs
-- to look way better overall that menu needs to be way way cleaner".
-- They were drawn from frames and the font's star until 2026-12-25; of the five
-- sets built that way (gems, dots, metals, levels, shapes): "icons look
-- horrible". Eight drawn sets went on a page, and of those: "implement emblems
-- and cut gems 1 to 1 in game and let me switch between and vary". So the marks
-- are pictures now, one sheet drawn by the page's own code
-- (tools/concepts/rarity_icons), every one round its own middle:
--   emblems       a crown, a star, a bolt, a diamond, a disc, shaded: the page's
--   emblems flat  the same in the class's one colour
--   emblems rim   the same with a dark rim round it
--   gems          a stone cut its own way for each class: the page's
--   gems deep     the same with lighter lights and darker darks
--   gems crown    the stones, and the emblems' crown for the packs' cars
-- (attribute ClassIcons; the button that walks them is LookChip's. Once one is
-- picked the rest go, and the button.) The garage's items keep TierMark's.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Players = game:GetService("Players")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local ClassMark = {}

ClassMark.SHEET = "rbxassetid://80606740648903"
-- The sheet: a mark's square, one cell's step to the next, its margin in it.
local CELL = { size = 64, step = 72, pad = 4 }
local COLUMN: { [string]: number } = { ALL = 0, pack = 1, legendary = 2, epic = 3, rare = 4, common = 5 }
local ROW = { metal = 0, mask = 1, rim = 2, gem = 3, deep = 4, gemMask = 5 }

-- `own` the row a mark wears in its own colours, `ink` the white one it takes
-- on the picked class's ground, there in that ground's ink. `tint`: its own is
-- a white one too, in the class's colour. `crown`: the packs' is an emblem.
type Set = { own: number, ink: number, tint: boolean?, crown: boolean? }
local LOOKS: { [string]: Set } = {
	["emblems"] = { own = ROW.metal, ink = ROW.mask },
	["emblems flat"] = { own = ROW.mask, ink = ROW.mask, tint = true },
	["emblems rim"] = { own = ROW.rim, ink = ROW.mask },
	["gems"] = { own = ROW.gem, ink = ROW.gemMask },
	["gems deep"] = { own = ROW.deep, ink = ROW.gemMask },
	["gems crown"] = { own = ROW.gem, ink = ROW.gemMask, crown = true },
}

ClassMark.ATTRIBUTE = "ClassIcons"
ClassMark.SETS = { "emblems", "emblems flat", "emblems rim", "gems", "gems deep", "gems crown" }
function ClassMark.now(): string
	local v = Players.LocalPlayer and Players.LocalPlayer:GetAttribute(ClassMark.ATTRIBUTE)
	return if type(v) == "string" and LOOKS[v] then v else ClassMark.SETS[1]
end

-- The packs' cars' colour among the classes': their rose, not their gold,
-- which is the legendary's beside it.
local ROSE = Theme.carTile.pack.metal.Keypoints[4].Value
local WHITE = Color3.new(1, 1, 1)

function ClassMark.colour(id: string): Color3
	if id == "ALL" then
		return Theme.color.text
	elseif id == "pack" then
		return ROSE
	end
	return Theme.tier[id] or Theme.tier.common
end

-- The mark of `id`, `n` to its side. Answers with what paints it: `ink`
-- while it stands on its own colour, nil for its own colours.
function ClassMark.new(parent: Instance?, id: string, n: number): (ImageLabel, (ink: Color3?) -> ())
	local look = LOOKS[ClassMark.now()]
	if look.crown and id == "pack" then
		look = LOOKS.emblems
	end
	local own = if look.tint then ClassMark.colour(id) else WHITE
	local mark = Make.image(parent, "ClassMark", ClassMark.SHEET)
	mark.Size = UDim2.fromOffset(n, n)
	mark.ImageRectSize = Vector2.new(CELL.size, CELL.size)
	local function paint(ink: Color3?)
		mark.ImageRectOffset = Vector2.new(COLUMN[id] or COLUMN.common, if ink then look.ink else look.own) * CELL.step + Vector2.new(CELL.pad, CELL.pad)
		mark.ImageColor3 = ink or own
	end
	paint(nil)
	return mark, paint
end

return ClassMark
