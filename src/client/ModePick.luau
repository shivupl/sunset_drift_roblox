--!strict
-- A small button for each drive mode of our own car (Shared.ModeButtons has
-- the owner's words and the sizes): the arcade feels in the top left
-- corner, the recordings' modes in the top right, while you sit in one of
-- our own cars. Not in a kit car, whose drive they do not touch.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ModeButtons = require(Shared:WaitForChild("ModeButtons"))
local ArcadeFeels = require(Shared:WaitForChild("ArcadeFeels"))
local ClipModes = require(Shared:WaitForChild("ClipModes"))
local KitTune = require(Shared:WaitForChild("KitTune"))
local UITheme = require(Shared:WaitForChild("UITheme"))
local CameraViews = require(script.Parent.CameraViews)
local DriftStyle = require(script.Parent.DriftStyle)

local ModePick = {}

local gui: ScreenGui? = nil
local seated = false

local function draw()
	if gui then
		gui:Destroy()
		gui = nil
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not seated or not playerGui then
		return
	end
	local B = ModeButtons
	local camera = workspace.CurrentCamera
	local design = KitTune.touch.designHeight
	local unit = math.min((if camera then camera.ViewportSize.Y else design) / design, B.maxUnit)
	local made = Instance.new("ScreenGui")
	made.Name = "ModePick"
	made.ResetOnSpawn = false
	made.DisplayOrder = KitTune.touch.displayOrder
	local feelId, clipId = DriftStyle.picked()
	local function block(name: string, right: boolean): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.BackgroundTransparency = 1
		f.AnchorPoint = Vector2.new(if right then 1 else 0, 0)
		f.Position = UDim2.new(if right then 1 else 0, (if right then -B.side else B.leftSide) * unit, 0, B.top * unit)
		f.Size = UDim2.fromOffset((B.perRow * B.size.X + (B.perRow - 1) * B.gap) * unit, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		f.Parent = made
		local grid = Instance.new("UIGridLayout")
		grid.FillDirection = Enum.FillDirection.Horizontal
		grid.HorizontalAlignment = if right then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.CellSize = UDim2.fromOffset(B.size.X * unit, B.size.Y * unit)
		grid.CellPadding = UDim2.fromOffset(B.gap * unit, B.gap * unit)
		grid.FillDirectionMaxCells = B.perRow
		grid.Parent = f
		return f
	end
	local function button(parent: Frame, id: string, order: number, text: string, on: boolean, tapped: () -> ())
		local b = Instance.new("TextButton")
		b.Name = id
		b.LayoutOrder = order
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = if on then B.blue else UITheme.color.asphalt900
		b.BackgroundTransparency = if on then 0 else B.restAlpha
		b.TextColor3 = UITheme.color.paint
		b.FontFace = Font.new((UITheme.type :: any).display.family, (UITheme.type :: any).display.weight)
		b.TextScaled = true
		b.Text = string.upper(text)
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = math.max(1, math.floor(B.textMax * unit))
		limit.MinTextSize = math.max(1, math.floor(B.textMin * unit))
		limit.Parent = b
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 2 * unit)
		pad.PaddingRight = UDim.new(0, 2 * unit)
		pad.Parent = b
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, UITheme.radius.sm)
		corner.Parent = b
		local edge = Instance.new("UIStroke")
		edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		edge.Color = B.blue
		edge.Thickness = 1
		edge.Parent = b
		b.Activated:Connect(tapped)
		b.Parent = parent
	end
	local feels = block("Feels", false)
	for i, id in ArcadeFeels.order do
		-- A recordings' mode drives over the feel: no feel is lit then.
		button(feels, id, i, ArcadeFeels.feels[id].name, clipId == nil and feelId == id, function()
			DriftStyle.pickFeel(id)
		end)
	end
	local clips = block("Clips", true)
	for i, id in ClipModes.order do
		button(clips, id, i, ClipModes.modes[id].name, clipId == id, function()
			DriftStyle.pickClip(id)
		end)
	end
	made.Parent = playerGui
	gui = made
end

local function watch(character: Model)
	local hum = character:WaitForChild("Humanoid", 10)
	if not hum or not hum:IsA("Humanoid") then
		return
	end
	local function apply()
		seated = hum.SeatPart ~= nil and CameraViews.kitCar() == nil
		draw()
	end
	hum:GetPropertyChangedSignal("SeatPart"):Connect(apply)
	apply()
end

function ModePick.start()
	if not ModeButtons.on then
		return
	end
	local player = Players.LocalPlayer
	local first = ArcadeFeels.order[1]
	if ModeButtons.startOnFirst and first and not table.find(ArcadeFeels.order, (DriftStyle.picked())) then
		DriftStyle.startFeel(first)
	end
	DriftStyle.onPicked(draw)
	player.CharacterAdded:Connect(function(character)
		task.spawn(watch, character)
	end)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return ModePick
