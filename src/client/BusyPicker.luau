--!strict
-- LOADING: the loading indicator's looks, to try and to pick from (the owner,
-- 2026-12-28: "make some options for the loading indicator and a way for me to
-- test them all"). A button beside LIGHT, for the same players and in
-- Studio, puts up a panel with every look (BusyLooks) running in it. A tap on
-- one picks it, for every wait in the game, and plays it in its real place
-- over the car; ON BLACK plays it as the garage's black screen has it.
-- It goes when a look is picked.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Busy = require(script.Parent:WaitForChild("Busy"))
local BusyLooks = require(script.Parent:WaitForChild("BusyLooks"))
local SpawnMenu = require(script.Parent:WaitForChild("SpawnMenu"))

local BusyPicker = {}

-- Pixels. The button on LIGHT's right (LightSlider's ends at 160). On a phone
-- the right NATL button is there, from 0.51 of the height down, so it stands
-- above it. The panel stands at the screen's foot, clear of the look playing.
local S = {
	left = 168, down = 0.62, downTouch = 0.38, wide = 88,
	tileX = 104, tileY = 74, across = 4, gap = 8, pad = 10, word = 22, foot = 12,
	play = 3, -- seconds a look plays for
}

local player = Players.LocalPlayer

local function press(parent: Instance, name: string, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.FontFace = Theme.type.label.font
	b.TextSize = Theme.type.label.size
	b.TextColor3 = Theme.color.text
	b.BackgroundColor3 = Theme.color.block
	b.BackgroundTransparency = Theme.alpha.block
	b.BorderSizePixel = 0
	Make.corner(b, Theme.radius.sm)
	b.Parent = parent
	return b
end

function BusyPicker.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "BusyPicker"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 89 -- LIGHT's
	screen.IgnoreGuiInset = true
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local open = press(screen, "Open", "LOADING")
	open.AnchorPoint = Vector2.new(0, 0.5)
	open.Position = UDim2.new(0, S.left, if Kit.isTouch() then S.downTouch else S.down, 0)
	open.Size = UDim2.fromOffset(S.wide, Theme.minTarget)
	Make.stroke(open, Theme.color.line, Theme.stroke.hair)

	local rows = math.ceil(#BusyLooks.list / S.across)
	local panel = Make.frame(screen, "Panel", Theme.color.panel, Theme.alpha.panel)
	panel.Active = true
	panel.Visible = false
	panel.AnchorPoint = Vector2.new(0.5, 1)
	panel.Position = UDim2.new(0.5, 0, 1, -S.foot)
	panel.Size = UDim2.fromOffset(
		2 * S.pad + S.across * S.tileX + (S.across - 1) * S.gap,
		2 * S.pad + rows * (S.tileY + S.gap) + Theme.minTarget
	)
	Make.corner(panel, Theme.radius.md)
	Make.stroke(panel, Theme.color.line, Theme.stroke.hair)

	-- The black a covered wait stands on, under the look itself.
	local dark = Instance.new("ScreenGui")
	dark.Name = "BusyPickerBlack"
	dark.ResetOnSpawn = false
	dark.DisplayOrder = 59 -- Busy's is 60
	dark.IgnoreGuiInset = true
	dark.Enabled = false
	local black = Make.frame(dark, "Black", Color3.new(0, 0, 0), 0)
	black.Size = UDim2.fromScale(1, 1)
	black.Active = true

	-- One play at a time: a new tap ends the last one.
	local stop: (() -> ())? = nil
	local function play(covered: boolean)
		if stop then
			stop()
		end
		local done = Busy.start(covered)
		local over = false
		local function finish()
			if not over then
				over = true
				done()
				if covered then
					dark.Enabled = false
					screen.Enabled = true
				end
			end
		end
		stop = finish
		if covered then
			dark.Enabled = true
			screen.Enabled = false -- (the panel would stand in its way)
		end
		task.delay(S.play, finish)
	end

	local drawn: { BusyLooks.Drawn } = {}
	local rims: { UIStroke } = {}
	for i, look in BusyLooks.list do
		local tile = press(panel, look.name, "")
		tile.BackgroundTransparency = 0
		tile.Position = UDim2.fromOffset(
			S.pad + (i - 1) % S.across * (S.tileX + S.gap),
			S.pad + (i - 1) // S.across * (S.tileY + S.gap)
		)
		tile.Size = UDim2.fromOffset(S.tileX, S.tileY)
		rims[i] = Make.stroke(tile, Theme.color.line, Theme.stroke.hair)
		local at = Make.frame(tile, "At")
		at.Size = UDim2.new(1, 0, 1, -S.word)
		drawn[i] = look.build(at)
		local word = Make.text(tile, "Word", `{i} {look.name}`, Theme.type.label, Theme.color.text)
		word.AnchorPoint = Vector2.new(0, 1)
		word.Position = UDim2.new(0, 0, 1, -2)
		word.Size = UDim2.new(1, 0, 0, S.word)
		word.TextXAlignment = Enum.TextXAlignment.Center
		tile.Activated:Connect(function()
			player:SetAttribute(Busy.ATTRIBUTE, i)
			play(false)
		end)
	end
	local covered = press(panel, "OnBlack", "ON BLACK")
	covered.BackgroundTransparency = 0
	covered.AnchorPoint = Vector2.new(0, 1)
	covered.Position = UDim2.new(0, S.pad, 1, -S.pad)
	covered.Size = UDim2.new(0.5, -S.pad - S.gap / 2, 0, Theme.minTarget)
	Make.stroke(covered, Theme.color.line, Theme.stroke.hair)
	covered.Activated:Connect(function()
		play(true)
	end)
	local close = press(panel, "Close", "CLOSE")
	close.BackgroundTransparency = 0
	close.AnchorPoint = Vector2.new(1, 1)
	close.Position = UDim2.new(1, -S.pad, 1, -S.pad)
	close.Size = UDim2.new(0.5, -S.pad - S.gap / 2, 0, Theme.minTarget)
	Make.stroke(close, Theme.color.line, Theme.stroke.hair)

	local function picked()
		for i, rim in rims do
			local on = i == Busy.look()
			rim.Color = if on then Theme.color.gold else Theme.color.line
			rim.Thickness = if on then Theme.stroke.picked else Theme.stroke.hair
		end
	end
	player:GetAttributeChangedSignal(Busy.ATTRIBUTE):Connect(picked)
	picked()

	-- They run only while the panel is up.
	local turning: RBXScriptConnection? = nil
	local function show(on: boolean)
		panel.Visible = on
		if turning then
			turning:Disconnect()
			turning = nil
		end
		if on then
			local began = os.clock()
			turning = RunService.RenderStepped:Connect(function()
				for _, d in drawn do
					d.draw(os.clock() - began, 1)
				end
			end)
		end
	end
	open.Activated:Connect(function()
		show(not panel.Visible)
	end)
	close.Activated:Connect(function()
		show(false)
	end)

	-- Away in the rooms and under a menu (it lay on MY CARS' cards); what is picked plays there.
	local rooms = { "GarageOpen", "PackShowOpen", "CameraHeld" }
	local function allowed()
		local room = SpawnMenu.isOpen()
		for _, name in rooms do
			room = room or player:GetAttribute(name) == true
		end
		if room then
			if stop then
				stop()
			end
			show(false)
		end
		screen.Enabled = (player:GetAttribute("Admin") == true or RunService:IsStudio()) and not room
	end
	for _, name in rooms do
		player:GetAttributeChangedSignal(name):Connect(allowed)
	end
	player:GetAttributeChangedSignal("Admin"):Connect(allowed)
	SpawnMenu.watch(allowed)
	allowed()
	local pg = player:WaitForChild("PlayerGui")
	dark.Parent = pg
	screen.Parent = pg
end

return BusyPicker
