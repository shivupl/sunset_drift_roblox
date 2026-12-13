--!strict
-- The kit car's TUNE panel: a few of its numbers on sliders, so the owner can
-- move them on the phone between drives instead of asking for a new car each
-- time (2026-12-13: of the rear, "a tiny bit too grippy if u can make a
-- slider or something for it"; "also make a slider for front weight"; and the
-- opposite arrow's bite, which they say still differs from the recording).
-- Which numbers, their ranges and the panel's sizes: KitTune.sliders.
-- This only draws and reports; client KitCar applies what it reports.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared:WaitForChild("KitTune"))
local UITheme = require(Shared:WaitForChild("UITheme"))

local KitSliders = {}

export type Values = { [string]: number }

local gui: ScreenGui? = nil
local connections: { RBXScriptConnection } = {}

function KitSliders.isOpen(): boolean
	return gui ~= nil
end

function KitSliders.close()
	for _, c in connections do
		c:Disconnect()
	end
	table.clear(connections)
	if gui then
		gui:Destroy()
		gui = nil
	end
end

local function snap(value: number, item: KitTune.Slider): number
	local stepped = item.min + math.round((value - item.min) / item.step) * item.step
	return math.clamp(stepped, item.min, item.max)
end

local function text(item: KitTune.Slider, value: number): string
	return `{item.label}  {string.format(item.format, value)}`
end

-- values: where each slider starts. changed(key, value) is called once a
-- slider is let go on a new value (or stepped by its - / + buttons).
function KitSliders.open(values: Values, changed: (key: string, value: number) -> ())
	KitSliders.close()
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	local S = KitTune.sliders
	local camera = workspace.CurrentCamera
	local unit = (if camera then camera.ViewportSize.Y else KitTune.touch.designHeight) / KitTune.touch.designHeight
	unit = math.min(unit, KitTune.pick.maxUnit)
	local face = Font.new((UITheme.type :: any).display.family, (UITheme.type :: any).display.weight)

	local screen = Instance.new("ScreenGui")
	screen.Name = "KitSliders"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = KitTune.touch.displayOrder + 1
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, S.top * unit)
	panel.Size = UDim2.fromOffset(S.width * unit, (#S.items * S.rowHeight + S.pad * 2) * unit)
	panel.BackgroundColor3 = UITheme.color.asphalt900
	panel.BackgroundTransparency = S.alpha
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Parent = screen
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, UITheme.radius.sm)
	corner.Parent = panel

	for i, item in S.items do
		local value = snap(values[item.key] or item.min, item)
		local row = Instance.new("Frame")
		row.Name = item.key
		row.BackgroundTransparency = 1
		row.Position = UDim2.fromOffset(S.pad * unit, (S.pad + (i - 1) * S.rowHeight) * unit)
		row.Size = UDim2.fromOffset((S.width - S.pad * 2) * unit, S.rowHeight * unit)
		row.Parent = panel

		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.BackgroundTransparency = 1
		label.Size = UDim2.new(1, 0, 0, S.labelHeight * unit)
		label.FontFace = face
		label.TextSize = math.floor(S.text * unit)
		label.TextColor3 = UITheme.color.paint
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = text(item, value)
		label.Parent = row

		local barTop = S.labelHeight * unit
		local barHeight = (S.rowHeight - S.labelHeight - S.rowGap) * unit
		local stepWidth = S.stepWidth * unit
		local function stepButton(name: string, glyph: string, x: UDim2): TextButton
			local b = Instance.new("TextButton")
			b.Name = name
			b.AutoButtonColor = false
			b.BorderSizePixel = 0
			b.Position = x
			b.Size = UDim2.fromOffset(stepWidth, barHeight)
			b.BackgroundColor3 = UITheme.color.asphalt900
			b.BackgroundTransparency = 0.2
			b.TextColor3 = UITheme.color.paint
			b.FontFace = face
			b.TextSize = math.floor(S.text * 1.3 * unit)
			b.Text = glyph
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, UITheme.radius.sm)
			c.Parent = b
			b.Parent = row
			return b
		end
		local minus = stepButton("Minus", "-", UDim2.fromOffset(0, barTop))
		local plus = stepButton("Plus", "+", UDim2.new(1, -stepWidth, 0, barTop))

		local track = Instance.new("TextButton")
		track.Name = "Track"
		track.AutoButtonColor = false
		track.Text = ""
		track.BorderSizePixel = 0
		track.Position = UDim2.fromOffset(stepWidth + S.rowGap * unit, barTop)
		track.Size = UDim2.new(1, -(stepWidth + S.rowGap * unit) * 2, 0, barHeight)
		track.BackgroundColor3 = UITheme.color.paint
		track.BackgroundTransparency = 0.8
		track.Parent = row
		local tc = Instance.new("UICorner")
		tc.CornerRadius = UDim.new(0, UITheme.radius.sm)
		tc.Parent = track
		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BorderSizePixel = 0
		fill.BackgroundColor3 = UITheme.color.sodium
		fill.Parent = track
		local fc = Instance.new("UICorner")
		fc.CornerRadius = UDim.new(0, UITheme.radius.sm)
		fc.Parent = fill

		local sent = value
		local function draw()
			fill.Size = UDim2.fromScale((value - item.min) / (item.max - item.min), 1)
			label.Text = text(item, value)
		end
		local function send()
			if value ~= sent then
				sent = value
				changed(item.key, value)
			end
		end
		draw()
		minus.Activated:Connect(function()
			value = snap(value - item.step, item)
			draw()
			send()
		end)
		plus.Activated:Connect(function()
			value = snap(value + item.step, item)
			draw()
			send()
		end)
		-- One finger (or the mouse) on the track at a time.
		local held: InputObject? = nil
		local function follow(x: number)
			local share = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			value = snap(item.min + share * (item.max - item.min), item)
			draw()
		end
		track.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				held = io
				follow(io.Position.X)
			end
		end)
		table.insert(connections, UserInputService.InputChanged:Connect(function(io: InputObject)
			local h = held
			if not h then
				return
			end
			if io == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and io.UserInputType == Enum.UserInputType.MouseMovement) then
				follow(io.Position.X)
			end
		end))
		table.insert(connections, UserInputService.InputEnded:Connect(function(io: InputObject)
			local h = held
			if h and (io == h or io.UserInputType == h.UserInputType) then
				held = nil
				send()
			end
		end))
	end
	screen.Parent = playerGui
	gui = screen
end

return KitSliders
