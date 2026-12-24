--!strict
-- A rarity's mark, the one set wherever the game shows one: a crown for the
-- packs' own (EXCLUSIVE), a star, a bolt, a diamond, a disc, and four squares
-- for ALL. On a car's class at the dealership and MY CARS, and on every item's
-- through TierMark (the garage's boxes, the store, the buy sheets, the daily
-- case's odds, the reveal).
-- The owner: of the ones drawn from frames, "icons look horrible"
-- (2026-12-25); of eight drawn sets on a page, "implement emblems and cut gems
-- 1 to 1 in game", then "lets go with 1, change these icons for everywhere".
-- One sheet, drawn by the page's own code (tools/concepts/rarity_icons), every
-- mark round its own middle.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local ClassMark = {}

ClassMark.SHEET = "rbxassetid://83145338316606"
-- The sheet's columns, and its rows: a mark's side there, the row's head, the
-- first column it has. Roblox shrinks a GUI picture with no mipmaps (past about
-- twice it stair-steps), so there are three sizes, plainest first; `mask` is
-- the white one, for a ground of the class's own colour.
local COLUMN: { [string]: number } = { ALL = 0, pack = 1, legendary = 2, epic = 3, rare = 4, common = 5 }
local PAD = 4
type Row = { size: number, y: number, from: number }
local ROWS: { Row } = {
	{ size = 64, y = 0, from = 0 },
	{ size = 112, y = 144, from = 0 },
	{ size = 192, y = 264, from = 1 },
}
local MASK: Row = { size = 64, y = 72, from = 0 }
-- A row serves marks up to this share of its own size (a screen's pixels are
-- finer than AbsoluteSize's on a phone and a Mac).
local SHARP = 0.75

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
	local column = COLUMN[id] or COLUMN.common
	local mark = Make.image(parent, "ClassMark", ClassMark.SHEET)
	mark.Size = UDim2.fromOffset(n, n)
	local inked: Color3? = nil
	local function draw()
		local row = MASK
		if not inked then
			row = ROWS[1]
			for _, r in ROWS do
				if column >= r.from then
					row = r
					if mark.AbsoluteSize.Y <= r.size * SHARP then
						break
					end
				end
			end
		end
		mark.ImageRectSize = Vector2.new(row.size, row.size)
		mark.ImageRectOffset = Vector2.new((column - row.from) * (row.size + 2 * PAD) + PAD, row.y + PAD)
		mark.ImageColor3 = inked or WHITE
	end
	draw()
	mark:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw)
	return mark, function(ink: Color3?)
		inked = ink
		draw()
	end
end

return ClassMark
