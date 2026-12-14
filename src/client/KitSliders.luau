--!strict
-- The kit car's TUNE panel: a few of its numbers on sliders, so the owner can
-- move them on the phone between drives instead of asking for a new car each
-- time (2026-12-13: of the rear, "a tiny bit too grippy if u can make a
-- slider or something for it"; "also make a slider for front weight"; and the
-- opposite arrow's bite, which they say still differs from the recording).
-- Which numbers, their ranges and the panel's sizes: KitTune.sliders.
-- This only draws and reports; client KitCar applies what it reports.
--
-- Drawn with the UI kit, as Settings and the drive menu are (the owner,
-- 2026-12-14: "improve the tuning menu for the a chasis a lot to match the
-- rest of the settings"): the kit's panel, a title, each number a row of its
-- name and its value in gold over an amber rail with a cream knob, - and +
-- either side. A number that builds the car again waits for APPLY (every
-- move of a bar used to build it); a `live` one is felt at once. RESET puts
-- them back to the car's own, which a tick marks on each rail.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared:WaitForChild("KitTune"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Panel = require(UI:WaitForChild("Components"):WaitForChild("Panel"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))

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

-- (Steps of 0.01 do not land on the same float twice.)
local function same(a: number, b: number, item: KitTune.Slider): boolean
	return math.abs(a - b) < item.step / 2
end

-- values: where each slider starts; defaults: the car's own numbers.
-- changed(key, value): a `live` number as it is let go on a new value, the
-- others when APPLY is pressed.
function KitSliders.open(values: Values, defaults: Values, changed: (key: string, value: number) -> ())
	KitSliders.close()
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	local S = KitTune.sliders
	local screen = Instance.new("ScreenGui")
	screen.Name = "KitSliders"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = KitTune.touch.displayOrder + 1
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- In reference pixels, scaled as one piece (as the drive menu is).
	local camera = workspace.CurrentCamera
	local s = Theme.fit(Kit.isTouch(), if camera then camera.ViewportSize else Theme.ref.phone)
	local root = Make.frame(screen, "Root")
	root.Size = UDim2.fromScale(1 / s, 1 / s)
	Make.scale(root).Scale = s

	local inner = S.width - 2 * S.pad
	local panel = Panel.new(root, "Panel")
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.new(0.5, 0, 0, S.top)
	panel.Size = UDim2.fromOffset(S.width, 2 * S.pad + S.head + #S.items * (S.row + S.gap))
	panel.Active = true
	if not Motion.calm() then
		local sc = Make.scale(panel)
		sc.Scale = S.openFrom
		Motion.play(sc, Theme.motion.panel, { Scale = 1 })
	end

	local title = Make.text(panel, "Title", S.button, Theme.type.title, Theme.color.text)
	title.Position = UDim2.fromOffset(S.pad + Theme.space.xs, S.pad)
	title.Size = UDim2.fromOffset(inner - S.applyWide - S.resetWide - 2 * S.gap, S.head)

	local now: Values = {}
	local sent: Values = {}
	local draws: { () -> () } = {}
	local apply: Button.Button
	local reset: Button.Button
	local function buttons()
		local waiting, moved = false, false
		for _, item in S.items do
			if not item.live and not same(now[item.key], sent[item.key], item) then
				waiting = true
			end
			if not same(now[item.key], snap(defaults[item.key] or item.min, item), item) then
				moved = true
			end
		end
		apply.setEnabled(waiting)
		apply.setKind(if waiting then "primary" else "quiet")
		reset.setEnabled(moved)
	end
	-- A live number, told as it changes.
	local function tell(item: KitTune.Slider)
		if item.live and not same(now[item.key], sent[item.key], item) then
			sent[item.key] = now[item.key]
			changed(item.key, now[item.key])
		end
	end
	apply = Button.new(panel, { text = S.apply, kind = "quiet", round = true, width = S.applyWide, height = S.press, style = Theme.type.label, onActivated = function()
		for _, item in S.items do
			if not same(now[item.key], sent[item.key], item) then
				sent[item.key] = now[item.key]
				changed(item.key, now[item.key])
			end
		end
		buttons()
	end })
	apply.root.Name = "Apply"
	apply.root.AnchorPoint = Vector2.new(1, 0.5)
	apply.root.Position = UDim2.new(1, -S.pad, 0, S.pad + S.head / 2)
	reset = Button.new(panel, { text = S.reset, kind = "quiet", round = true, width = S.resetWide, height = S.press, style = Theme.type.label, onActivated = function()
		for _, item in S.items do
			now[item.key] = snap(defaults[item.key] or item.min, item)
			tell(item)
		end
		for _, draw in draws do
			draw()
		end
		buttons()
	end })
	reset.root.Name = "Reset"
	reset.root.AnchorPoint = Vector2.new(1, 0.5)
	reset.root.Position = UDim2.new(1, -S.pad - S.applyWide - S.gap, 0, S.pad + S.head / 2)

	for i, item in S.items do
		now[item.key] = snap(values[item.key] or item.min, item)
		sent[item.key] = now[item.key]
		local row = Make.frame(panel, item.key)
		row.Position = UDim2.fromOffset(S.pad, S.pad + S.head + S.gap + (i - 1) * (S.row + S.gap))
		row.Size = UDim2.fromOffset(inner, S.row)

		local label = Make.text(row, "Label", item.label, Theme.type.label, Theme.color.text)
		label.Position = UDim2.fromOffset(Theme.space.xs, 0)
		label.Size = UDim2.new(0.7, 0, 0, S.label)
		local value = Make.text(row, "Value", "", Theme.type.number, Theme.color.gold)
		value.AnchorPoint = Vector2.new(1, 0)
		value.Position = UDim2.new(1, -Theme.space.xs, 0, 0)
		value.Size = UDim2.new(0.3, 0, 0, S.label)
		value.TextXAlignment = Enum.TextXAlignment.Right

		local lineY = S.row - S.step
		local hit = Instance.new("TextButton")
		hit.Name = "Track"
		hit.AutoButtonColor = false
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.BorderSizePixel = 0
		hit.Position = UDim2.fromOffset(S.step + S.thumb, lineY)
		hit.Size = UDim2.fromOffset(inner - 2 * (S.step + S.thumb), S.step)
		hit.Parent = row
		local rail = Make.frame(hit, "Rail", Theme.color.ground, 0.2)
		rail.AnchorPoint = Vector2.new(0, 0.5)
		rail.Position = UDim2.fromScale(0, 0.5)
		rail.Size = UDim2.new(1, 0, 0, S.rail)
		Make.corner(rail, S.rail)
		Make.stroke(rail, Theme.color.line, Theme.stroke.hair)
		local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
		Make.corner(fill, S.rail)
		local warm = Instance.new("UIGradient")
		warm.Color = ColorSequence.new(Theme.color.accent, Theme.color.gold)
		warm.Parent = fill
		local function share(v: number): number
			return (v - item.min) / (item.max - item.min)
		end
		local mark = Make.frame(hit, "Own", Theme.color.textDim, 0.3)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.fromScale(share(snap(defaults[item.key] or item.min, item)), 0.5)
		mark.Size = UDim2.fromOffset(S.mark.X, S.mark.Y)
		local thumb = Make.frame(hit, "Thumb", Theme.color.text, 0)
		thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		thumb.Size = UDim2.fromOffset(S.thumb, S.thumb)
		thumb.ZIndex = 3
		Make.corner(thumb, S.thumb)
		Make.stroke(thumb, Theme.color.ground, Theme.stroke.picked, 0.2)
		local thumbScale = Make.scale(thumb)

		local function draw()
			local at = share(now[item.key])
			fill.Size = UDim2.fromScale(at, 1)
			thumb.Position = UDim2.fromScale(at, 0.5)
			value.Text = string.format(item.format, now[item.key])
		end
		draws[i] = draw
		draw()
		local function step(by: number)
			now[item.key] = snap(now[item.key] + by, item)
			draw()
			tell(item)
			buttons()
		end
		local minus = Button.new(row, { text = "-", kind = "block", round = true, width = S.step, height = S.step, style = Theme.type.button, sound = "tick", onActivated = function()
			step(-item.step)
		end })
		minus.root.Name = "Minus"
		minus.root.Position = UDim2.fromOffset(0, lineY)
		local plus = Button.new(row, { text = "+", kind = "block", round = true, width = S.step, height = S.step, style = Theme.type.button, sound = "tick", onActivated = function()
			step(item.step)
		end })
		plus.root.Name = "Plus"
		plus.root.AnchorPoint = Vector2.new(1, 0)
		plus.root.Position = UDim2.new(1, 0, 0, lineY)

		-- One finger (or the mouse) on the rail at a time.
		local held: InputObject? = nil
		local function follow(x: number)
			local at = math.clamp((x - rail.AbsolutePosition.X) / math.max(rail.AbsoluteSize.X, 1), 0, 1)
			now[item.key] = snap(item.min + at * (item.max - item.min), item)
			draw()
			buttons()
		end
		hit.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				held = io
				Motion.play(thumbScale, Theme.motion.pressDown, { Scale = S.held })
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
				Motion.play(thumbScale, Theme.motion.pressUp, { Scale = 1 })
				Sound.play("tick")
				tell(item)
				buttons()
			end
		end))
	end
	buttons()
	screen.Parent = playerGui
	gui = screen
end

return KitSliders
