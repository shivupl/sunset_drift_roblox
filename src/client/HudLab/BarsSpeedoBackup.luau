--!strict
-- Backup of the right-side segmented BARS speedometer (retired from
-- SunsetSpeedos on 2026-12-08 when switching to bottom-center half-dials;
-- kept intact here in case we re-enable a right-side ring option later).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local Art = require(HudLab:WaitForChild("Art"))
local Make = require(HudLab.Parent:WaitForChild("UI"):WaitForChild("Make"))

local BarsSpeedoBackup = {}

export type Update = (v: any, dt: number) -> ()

local K = {
	maxRpm = 9000,
	barsSize = 0.36,
	barsRight = 0.2,
	barsTop = 0.37,
	barsFootDesk = 0.2,
	barsFrom = -125,
	barsTo = 95,
	barsCount = 45,
	barsRed = 9,
	barsAt = 0.435,
	barLen = 0.105,
	barW = 0.02,
	barOff = 0.74,
	barsSpeed = 0.36,
	barsKmh = 0.1,
	barsGearH = 0.16,
}

local function text(parent: Instance, name: string, style: Theme.TextStyle, color: Color3): TextLabel
	local t = Make.text(parent, name, "", style, color)
	t.TextTruncate = Enum.TextTruncate.None
	return t
end

local function edge(t: TextLabel)
	local s = Instance.new("UIStroke")
	s.Color = Theme.color.ground
	s.Thickness = 1.5
	s.Transparency = 0.45
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = t
end

local function gearWord(gear: number): string
	return if gear == -1 then "R" elseif gear == 0 then "N" else tostring(gear)
end

function BarsSpeedoBackup.build(root: Frame, touch: boolean): Update
	local box = W.frame(root, "Speedo")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	local function fitBox()
		local size = root.AbsoluteSize
		local d = math.floor(size.Y * K.barsSize)
		local cy = if touch then size.Y * K.barsTop else size.Y * (1 - K.barsFootDesk)
		box.Size = UDim2.fromOffset(d, d)
		box.Position = UDim2.fromOffset(math.floor(size.X - size.Y * K.barsRight), math.floor(cy))
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBox)
	fitBox()

	local shade = W.image(box, "Shade", Art.soft)
	shade.ImageTransparency = 0.5
	shade.Size = UDim2.fromScale(0.86, 0.86)
	W.at(shade, 0.5, 0.52)

	local n = K.barsCount
	local ring: { Frame } = {}
	for i = 1, n do
		local deg = K.barsFrom + (K.barsTo - K.barsFrom) * (i - 1) / (n - 1)
		local a = math.rad(deg)
		local red = i > n - K.barsRed
		local b = W.frame(box, "Bar", if red then Theme.color.accent else Theme.color.text, K.barOff)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(0.5 + K.barsAt * math.sin(a), 0.5 - K.barsAt * math.cos(a))
		b.Size = UDim2.fromScale(K.barW, K.barLen)
		b.Rotation = deg
		ring[i] = b
	end

	local speed = text(box, "Value", Theme.type.hero, Theme.color.text)
	speed.AnchorPoint = Vector2.new(0.5, 0.5)
	speed.Position = UDim2.fromScale(0.5, 0.47)
	speed.Size = UDim2.fromScale(0.8, 0.4)
	speed.TextXAlignment = Enum.TextXAlignment.Center
	edge(speed)

	local kmh = text(box, "Kmh", Theme.type.label, Theme.color.text)
	kmh.Text = "KM/H"
	kmh.AnchorPoint = Vector2.new(0.5, 0.5)
	kmh.Position = UDim2.fromScale(0.44, 0.72)
	kmh.Size = UDim2.fromScale(0.4, 0.14)
	kmh.TextXAlignment = Enum.TextXAlignment.Center
	edge(kmh)

	local chip = W.frame(box, "Gear")
	chip.AnchorPoint = Vector2.new(0.5, 0.5)
	chip.Position = UDim2.fromScale(0.78, 0.72)
	local chipScale = Instance.new("UIScale")
	chipScale.Parent = chip
	local chipBack = Make.slant(chip, "Back", 32, Theme.color.text, 0)
	chipBack.Size = UDim2.fromScale(1, 1)
	local gear = text(chip, "Value", Theme.type.hero, Theme.color.ink)
	gear.Size = UDim2.fromScale(1, 1)
	gear.TextXAlignment = Enum.TextXAlignment.Center

	local function relayout()
		local d = box.AbsoluteSize.X
		if d < 1 then
			return
		end
		speed.TextSize = math.max(14, math.floor(d * K.barsSpeed + 0.5))
		kmh.TextSize = math.max(8, math.floor(d * K.barsKmh + 0.5))
		local h = math.max(12, math.floor(d * K.barsGearH + 0.5))
		chip.Size = UDim2.fromOffset(math.floor(h * 1.5), h)
		chipBack.SliceScale = h / Make.art.slantHeight
		gear.TextSize = math.floor(h * 0.82)
	end
	box:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	relayout()

	local revs = Motion.spring(0, 5, 0.85)
	local gearPop = Motion.spring(1, 6, 0.5)
	local lastLit, lastGear, lastSpeed = -1, 0, -1
	return function(v: any, dt: number)
		local f = math.clamp(Motion.step(revs, (v.rpm or 0) / K.maxRpm, dt), 0, 1)
		local lit = math.floor(f * n + 0.5)
		if lit ~= lastLit then
			lastLit = lit
			for i, b in ring do
				b.BackgroundTransparency = if i <= lit then 0 else K.barOff
			end
		end
		local kmhNow = math.clamp(math.floor((v.speed or 0) + 0.5), 0, 999)
		if kmhNow ~= lastSpeed then
			lastSpeed = kmhNow
			speed.Text = tostring(kmhNow)
		end
		if v.gear ~= lastGear then
			lastGear = v.gear
			gear.Text = gearWord(v.gear)
			Motion.kick(gearPop, 5)
		end
		chipScale.Scale = Motion.step(gearPop, 1, dt)
	end
end

return BarsSpeedoBackup
