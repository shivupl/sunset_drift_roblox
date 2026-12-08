--!strict
-- The left menu's test switches (the owner, 2026-12-08: "still thinking
-- between line and grid"; then "more lively yet simple ... while keeping
-- incons the same"), under the drift score's switch at the right (SunsetHud),
-- on foot and in the car. This file, and TopBar's use of it, go once the
-- owner has picked. TopBar.start gives the rows.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))

local TopBarSwitch = {}

-- `word`: what it says now; `press`: what a tap does; `wide`: its share of
-- the row (1).
export type Choice = { word: () -> string, press: () -> (), on: () -> boolean, wide: number? }

-- SunsetHud's SWITCH, a row further down; three rows end 3 px over HAND.
local PLACE = { top = 98, right = 8, width = 258, height = 24, step = 27, gap = 2 }

local player = Players.LocalPlayer

-- `rows`: each row's buttons; `attributes`: painted again when one changes.
function TopBarSwitch.build(gui: ScreenGui, rows: { { Choice } }, attributes: { string }): Frame
	local root = Kit.frame(gui, "MenuSwitch")
	root.AnchorPoint = Vector2.new(1, 0)
	root.Position = UDim2.new(1, -PLACE.right, 0, PLACE.top)
	root.Size = UDim2.fromOffset(PLACE.width, (#rows - 1) * PLACE.step + PLACE.height)
	local paints: { () -> () } = {}
	local function paintAll()
		for _, fn in paints do
			fn()
		end
	end
	for r, choices in rows do
		local f = Kit.frame(root, "Row" .. r, Theme.color.ground, 0.14)
		f.Position = UDim2.fromOffset(0, (r - 1) * PLACE.step)
		f.Size = UDim2.fromOffset(PLACE.width, PLACE.height)
		Kit.corner(f, 7)
		Kit.stroke(f, Theme.color.accent, 1.3, 0.35)
		local shares = 0
		for _, c in choices do
			shares += c.wide or 1
		end
		local x = PLACE.gap
		for _, c in choices do
			local w = (PLACE.width - PLACE.gap * (#choices + 1)) * (c.wide or 1) / shares
			local b = Instance.new("TextButton")
			b.Name = c.word()
			b.Position = UDim2.fromOffset(x, PLACE.gap)
			x += w + PLACE.gap
			b.Size = UDim2.new(0, w, 1, -2 * PLACE.gap)
			b.BorderSizePixel = 0
			b.FontFace = Theme.type.label.font
			b.TextSize = 11
			Kit.corner(b, 5)
			b.Parent = f
			table.insert(paints, function()
				local lit = c.on()
				b.Text = c.word()
				b.BackgroundColor3 = if lit then Theme.color.gold else Theme.color.panelHi
				b.BackgroundTransparency = if lit then 0 else 0.35
				b.TextColor3 = if lit then Theme.color.ink else Theme.color.text
			end)
			b.Activated:Connect(c.press)
		end
	end
	for _, name in attributes do
		player:GetAttributeChangedSignal(name):Connect(paintAll)
	end
	paintAll()
	return root
end

return TopBarSwitch
