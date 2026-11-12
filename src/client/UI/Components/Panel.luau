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
	if not props or props.line ~= false then
		Make.stroke(p, Theme.color.line, Theme.stroke.hair, 0.3)
	end
	return p
end

return Panel
