--!strict
-- The Pearl chooser's button, while the owner picks one of Pearl's
-- variations (a pearl paint's looks, CosmeticsConfig.render.pearlPaints; the owner, 2026-12-18, of
-- the Studio key N: "make a physical button for it"). It sits left of the
-- cash and of the garage's COLOR button, reads the look's name and place,
-- and steps to the next one on a tap. It shows only while a pearl-painted
-- car is in the world. It goes when a look is picked.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local PearlPaint = require(script.Parent:WaitForChild("PearlPaint"))

local PearlChip = {}

-- From the screen's right edge to the button's: clear of the cash and of
-- the garage's COLOR button (whose left edge was 214 from the right of a
-- 1064-wide Studio viewport; at 201 the two overlapped by 13). And the
-- middle of the top row, where both sit.
local RIGHT = 226
local MIDDLE = 30
local SIZE = Vector2.new(168, 32)
-- How often it looks whether a pearl car is about (seconds).
local LOOK_EVERY = 0.5

function PearlChip.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "PearlChip"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 60 -- over the garage (50)
	screen.Enabled = false

	local b = Instance.new("TextButton")
	b.Name = "Next"
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -RIGHT, 0, MIDDLE)
	b.Size = UDim2.fromOffset(SIZE.X, SIZE.Y)
	Make.solid(b)
	b.BackgroundColor3 = Theme.color.block
	b.BackgroundTransparency = Theme.alpha.block
	b.BorderSizePixel = 0
	b.FontFace = Theme.type.label.font
	b.TextSize = 16
	b.TextColor3 = Theme.color.text
	b.AutoButtonColor = true
	Make.corner(b, Theme.radius.md)
	b.Parent = screen

	local function say()
		b.Text = PearlPaint.label()
	end
	say()
	PearlPaint.changed(say)
	b.Activated:Connect(PearlPaint.next)

	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	task.spawn(function()
		while true do
			screen.Enabled = PearlPaint.choosing()
			-- The paint worn may have looks of its own (Pearl Oud): the
			-- button names those.
			say()
			task.wait(LOOK_EVERY)
		end
	end)
end

return PearlChip
