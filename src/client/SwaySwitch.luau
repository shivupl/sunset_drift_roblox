--!strict
-- SUSPENSION 1 / 2: which of the two suspensions moves the kit car's body (the
-- owner, 2026-12-28: "put a toggle so i can switch between the 2
-- itterations"). 1 is the first springs (KitSwayFirst), 2 the four-corner
-- suspension (KitSway), which the game starts on. A button beside LIGHT, for
-- the same players and in Studio; it changes the car at once, also while
-- driving. The LocalPlayer's attribute `BodySway` holds the pick.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local KitSway = require(script.Parent:WaitForChild("KitSway"))
local SpawnMenu = require(script.Parent:WaitForChild("SpawnMenu"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))

local SwaySwitch = {}

-- Pixels, on LIGHT's right (LightSlider's button ends at 160). On a phone
-- the right NATL button is there, from 0.51 of the height down, so it stands
-- above it.
local S = { left = 168, down = 0.62, downTouch = 0.38, wide = 118 }

local player = Players.LocalPlayer

function SwaySwitch.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "SwaySwitch"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 89 -- LIGHT's
	screen.IgnoreGuiInset = true
	local button = Instance.new("TextButton")
	button.Name = "Switch"
	button.FontFace = Theme.type.label.font
	button.TextSize = Theme.type.label.size
	button.TextColor3 = Theme.color.text
	button.BackgroundColor3 = Theme.color.block
	button.BackgroundTransparency = Theme.alpha.block
	button.BorderSizePixel = 0
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, S.left, if Kit.isTouch() then S.downTouch else S.down, 0)
	button.Size = UDim2.fromOffset(S.wide, Theme.minTarget)
	Make.corner(button, Theme.radius.sm)
	Make.stroke(button, Theme.color.line, Theme.stroke.hair)
	button.Parent = screen

	local function draw()
		button.Text = `SUSPENSION {KitSway.pick()}`
	end
	button.Activated:Connect(function()
		player:SetAttribute(KitSway.ATTRIBUTE, if KitSway.pick() == 1 then 2 else 1)
	end)
	player:GetAttributeChangedSignal(KitSway.ATTRIBUTE):Connect(draw)
	draw()

	-- Away in the rooms and under a menu (it lay on MY CARS' cards).
	local rooms = { "GarageOpen", "PackShowOpen", "CameraHeld" }
	local function allowed()
		local room = SpawnMenu.isOpen()
		for _, name in rooms do
			room = room or player:GetAttribute(name) == true
		end
		screen.Enabled = (player:GetAttribute("Admin") == true or RunService:IsStudio()) and not room
	end
	for _, name in rooms do
		player:GetAttributeChangedSignal(name):Connect(allowed)
	end
	player:GetAttributeChangedSignal("Admin"):Connect(allowed)
	SpawnMenu.watch(allowed)
	allowed()
	screen.Parent = player:WaitForChild("PlayerGui")
end

return SwaySwitch
