--!strict
-- The tick: a filled disc in the UI's owned green with a tick drawn on it
-- as two round-ended strokes. First the drive menu's mark on the drive the
-- car has (the owner, 2026-12-15: "tick 1 green"; DriveChoices.ticks holds
-- its sizes and colour); since 2026-12-16 also the dealership's tile on a
-- car you own (the owner: "put a tick icon top right like in the drive
-- shift menu same icons").
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local Tick = {}

-- A tick, drawn: a short stroke down to its corner and a long one up from
-- it, round-ended, in a square `size` across held by its middle.
function Tick.mark(parent: Instance, size: number, color: Color3, z: number): Frame
	local box = Make.frame(parent, "Mark")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(size, size)
	box.ZIndex = z
	local thick = math.max(2, size * DriveChoices.ticks.thick)
	-- (From, to, as shares of the square: its corner is low and left of
	-- the middle.)
	for _, leg in { { 0.16, 0.52, 0.4, 0.76 }, { 0.4, 0.76, 0.86, 0.26 } } do
		local dx, dy = (leg[3] - leg[1]) * size, (leg[4] - leg[2]) * size
		local bar = Make.frame(box, "Leg", color, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale((leg[1] + leg[3]) / 2, (leg[2] + leg[4]) / 2)
		bar.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + thick, thick)
		bar.Rotation = math.deg(math.atan2(dy, dx))
		bar.ZIndex = z
		Make.corner(bar, thick / 2)
	end
	return box
end

-- The disc, `n` across, the tick on it; placed by the caller.
function Tick.disc(parent: Instance, n: number, z: number?): Frame
	local K = DriveChoices.ticks
	local zi = z or 6
	local disc = Make.frame(parent, "Tick", K.color, 0)
	disc.Size = UDim2.fromOffset(n, n)
	disc.ZIndex = zi
	Make.corner(disc, n / 2)
	Tick.mark(disc, math.floor(n * K.size), Theme.color.ink, zi)
	return disc
end

return Tick
