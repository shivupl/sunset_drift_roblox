--!strict
-- A toast: one line at the top middle for a moment, saying what just
-- happened (done, refused, for your information). It slides down into
-- place, a newer one replaces it, and it never takes a tap.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Panel = require(script.Parent:WaitForChild("Panel"))

local Toast = {}

export type Kind = "done" | "error" | "info"
export type Show = (text: string, kind: string) -> ()

-- How long one stays, seconds.
local STAY = 2.6

local EDGE: { [string]: Color3 } = {
	done = Theme.color.owned,
	error = Theme.color.error,
	info = Theme.color.gold,
}

-- `gui`: the screen it shows on; `scale`: that screen's UIScale factor;
-- `top`: reference pixels from the top (under the screen's top bar).
function Toast.new(gui: ScreenGui, scale: number, top: number): Show
	local holder = Make.frame(gui, "Toast")
	holder.AnchorPoint = Vector2.new(0.5, 0)
	holder.Position = UDim2.new(0.5, 0, 0, math.floor(top * scale))
	holder.Size = UDim2.fromOffset(0, 0)
	holder.ZIndex = 30
	local s = Make.scale(holder)
	s.Scale = scale
	local token = 0
	return function(text: string, kind: string)
		token += 1
		local mine = token
		for _, c in holder:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local p = Panel.new(holder, "Line", { radius = Theme.radius.md })
		p.AnchorPoint = Vector2.new(0.5, 0)
		p.Position = UDim2.fromScale(0.5, 0)
		p.AutomaticSize = Enum.AutomaticSize.XY
		p.ZIndex = 30
		Make.pad(p, 8, 14, 8, 14)
		local stroke = p:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = EDGE[kind] or Theme.color.line
			stroke.Transparency = 0.1
		end
		local label = Make.text(p, "Text", text, Theme.type.body)
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.TextTruncate = Enum.TextTruncate.None
		label.ZIndex = 31
		Motion.arrive(p, Vector2.new(0, -Theme.slide))
		task.delay(STAY, function()
			if token == mine and p.Parent then
				p:Destroy()
			end
		end)
	end
end

return Toast
