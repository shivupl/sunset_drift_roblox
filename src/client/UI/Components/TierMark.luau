--!strict
-- An item's rarity: its colour, how far up the ladder it is, and its mark,
-- which is the cars' own (ClassMark; the owner, 2026-12-25: "change these icons
-- for everywhere"). Colour and shape together (the spec §9: "never by colour
-- alone"). It drew a dot, a diamond, eight points and a sun from frames.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))
local ClassMark = require(script.Parent:WaitForChild("ClassMark"))

local TierMark = {}

function TierMark.color(tier: string): Color3
	return Theme.tier[tier] or Theme.tier.common
end

-- How far up the ladder: 1 common to 4 legendary.
function TierMark.rank(tier: string): number
	return table.find(Theme.tierOrder, tier) or 1
end

-- The mark on a dark disc, for a ground of the tier's own colour (ItemCard).
function TierMark.badge(parent: Instance?, tier: string, size: number): Frame
	local disc = Make.frame(parent, "TierBadge", Theme.color.ground, 0.25)
	disc.Size = UDim2.fromOffset(size, size)
	Make.corner(disc, Theme.radius.pill)
	local mark = TierMark.new(disc, tier, math.floor(size * 0.74))
	mark.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Position = UDim2.fromScale(0.5, 0.5)
	return disc
end

function TierMark.new(parent: Instance?, tier: string, size: number): ImageLabel
	return (ClassMark.new(parent, tier, size))
end

return TierMark
