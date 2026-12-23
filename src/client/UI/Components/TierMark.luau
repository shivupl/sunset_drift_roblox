--!strict
-- A rarity's mark: its colour and its shape together (the spec §9: "never
-- by colour alone"): a dot, a ring, a diamond, a star, a sun
-- (Theme.tierMark). Drawn from frames, so it needs no image and scales
-- cleanly.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local TierMark = {}

function TierMark.color(tier: string): Color3
	return Theme.tier[tier] or Theme.tier.common
end

-- How far up the ladder: 1 common to 5 legendary.
function TierMark.rank(tier: string): number
	return table.find(Theme.tierOrder, tier) or 1
end

-- The mark on a dark disc, for a ground of the tier's own colour (ItemCard).
-- (Not the daily case's painted emblems: they are 192 px, and Roblox shrinks
-- a GUI picture with no mipmaps, so at 16 px they break up.)
function TierMark.badge(parent: Instance?, tier: string, size: number): Frame
	local disc = Make.frame(parent, "TierBadge", Theme.color.ground, 0.25)
	disc.Size = UDim2.fromOffset(size, size)
	Make.corner(disc, Theme.radius.pill)
	local mark = TierMark.new(disc, tier, math.floor(size * 0.74))
	mark.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Position = UDim2.fromScale(0.5, 0.5)
	return disc
end

-- `tone`: in this colour and not the tier's own (a mark on the tier's
-- colour, or large behind a picture: CardLooks).
function TierMark.new(parent: Instance?, tier: string, size: number, tone: Color3?): Frame
	local c = tone or TierMark.color(tier)
	local holder = Make.frame(parent, "TierMark")
	holder.Size = UDim2.fromOffset(size, size)
	local function square(name: string, share: number, turn: number): Frame
		local f = Make.frame(holder, name, c, 0)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		local s = math.floor(size * share + 0.5)
		f.Size = UDim2.fromOffset(s, s)
		f.Rotation = turn
		return f
	end
	local function ring(name: string, share: number, thick: number)
		local r = square(name, share, 0)
		r.BackgroundTransparency = 1
		Make.corner(r, Theme.radius.pill)
		Make.stroke(r, c, math.max(1, math.floor(size * thick)), 0)
	end
	local shape = Theme.tierMark[tier] or "dot"
	if shape == "dot" then
		Make.corner(square("Dot", 0.56, 0), Theme.radius.pill)
	elseif shape == "ring" then
		ring("Ring", 0.66, 0.14)
	elseif shape == "diamond" then
		Make.corner(square("Diamond", 0.6, 45), 2)
	else
		-- Two squares, one on its corner: eight points.
		square("StarA", 0.58, 0)
		square("StarB", 0.58, 45)
		if shape == "sun" then
			ring("Halo", 0.98, 0.08)
		end
	end
	return holder
end

return TierMark
