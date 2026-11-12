--!strict
-- A panel: the dusk surface things sit on. Solid (a modal, a card's
-- ground) or glass (over the garage's car, which must show through). One
-- radius, one hairline; nothing else decorates it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local Panel = {}

export type Props = { glass: boolean?, radius: number?, line: boolean? }

function Panel.new(parent: Instance?, name: string, props: Props?): Frame
	local p = Make.frame(parent, name, Theme.color.panel, if props and props.glass then Theme.alpha.glass else Theme.alpha.panel)
	Make.corner(p, if props and props.radius then props.radius else Theme.radius.lg)
	Make.solid(p)
	-- The finish (Theme.glass): the fill falls toward the foot, and the
	-- outline runs from sand gold at the top to the plain hairline.
	Make.glass(p)
	if not props or props.line ~= false then
		local edge = Make.stroke(p, Color3.new(1, 1, 1), Theme.stroke.hair, Theme.glass.rim)
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.color.gold),
			ColorSequenceKeypoint.new(0.35, Theme.color.line),
			ColorSequenceKeypoint.new(1, Theme.color.line),
		})
		run.Parent = edge
	end
	return p
end

return Panel
