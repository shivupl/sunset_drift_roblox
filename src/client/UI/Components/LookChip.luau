--!strict
-- A button that walks the looks the owner is choosing between, in Studio and
-- for a playtest account (AdminConfig.testers; the owner, 2026-12-24: "make it
-- so that playtesters can also switch between all options"). Its left half
-- steps back, its right half on. It only sets the attribute: the screen it is
-- on is drawn again by its controller. It goes with the choice.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Admin = require(Shared:WaitForChild("Admin"))
local AdminConfig = require(Shared:WaitForChild("AdminConfig"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local LookChip = {}

export type Props = {
	word: string,
	attribute: string,
	list: { string },
	now: string,
	-- Reference pixels in the parent; `anchor` the button's own point there.
	x: number, y: number, anchor: Vector2,
	touch: boolean,
}

-- (As wide as its longest: ICONS, EMBLEMS FLAT 2/6.)
local SIZE = { h = 30, w = 216, wPhone = 172, text = 15, textPhone = 12 }

-- Nil where nobody is to choose.
function LookChip.new(parent: GuiObject, p: Props): TextButton?
	local player = Players.LocalPlayer
	if not (RunService:IsStudio() or Admin.tester(player.UserId, AdminConfig)) then
		return nil
	end
	local at = table.find(p.list, p.now) or 1
	local b = Instance.new("TextButton")
	b.Name = "Look_" .. p.attribute
	b.AnchorPoint = p.anchor
	b.Position = UDim2.fromOffset(p.x, p.y)
	b.Size = UDim2.fromOffset(if p.touch then SIZE.wPhone else SIZE.w, SIZE.h)
	b.BackgroundColor3 = Theme.color.block
	b.BorderSizePixel = 0
	b.FontFace = Theme.type.label.font
	b.TextSize = if p.touch then SIZE.textPhone else SIZE.text
	b.TextColor3 = Theme.color.text
	b.Text = `‹  {p.word}  {string.upper(p.now)} {at}/{#p.list}  ›`
	b.ZIndex = 50
	Make.solid(b)
	Make.corner(b, Theme.radius.sm)
	b.Parent = parent
	b.Activated:Connect(function(input: InputObject)
		local step = if input.Position.X < b.AbsolutePosition.X + b.AbsoluteSize.X / 2 then -1 else 1
		player:SetAttribute(p.attribute, p.list[(at - 1 + step) % #p.list + 1])
	end)
	return b
end

return LookChip
