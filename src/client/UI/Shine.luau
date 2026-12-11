--!strict
-- The lights the free daily case calls with: turning rays, a breathing light,
-- the red FREE ribbon and a light that runs across a face. First drawn for
-- the gold STORE tile (StoreBubble, 2026-12-11, the owner's pick of six
-- concepts); the store's TODAY wears the same since the owner asked for it to
-- "liven up the store" and took concept 1, "TODAY comes alive". Every moving
-- part stands still under Reduce Motion.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent:WaitForChild("Make"))
local Motion = require(script.Parent:WaitForChild("Motion"))

local Shine = {}

local RED = { top = Color3.fromHex("#FF5A68"), foot = Color3.fromHex("#E3223F"), lip = Color3.fromHex("#8C1026") }
local RAY = Color3.fromRGB(255, 214, 120)
local WHITE = Color3.new(1, 1, 1)
Shine.WARM = Color3.fromRGB(255, 190, 90)

-- For ever, there and back.
function Shine.sway(o: Instance, seconds: number, goal: { [string]: any })
	if not Motion.calm() then
		TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), goal):Play()
	end
end

function Shine.fall(o: GuiObject, top: Color3, foot: Color3, turn: number)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, foot)
	g.Rotation = turn
	g.Parent = o
end

-- A frame that is only a point: what is in it turns about that point.
function Shine.point(parent: Instance, name: string, x: number, y: number): Frame
	local f = Make.frame(parent, name)
	f.Size = UDim2.fromOffset(0, 0)
	f.Position = UDim2.fromOffset(x, y)
	return f
end

-- Light turning about a point: the case's fan of rays (its source at the
-- middle of its foot) `n` times round, `reach` long. Returns the point.
function Shine.burst(parent: Instance, x: number, y: number, reach: number, n: number, alpha: number, seconds: number): Frame
	local spin = Shine.point(parent, "Burst", x, y)
	local wide = reach * Make.art.caseRaysSize.X / Make.art.caseRaysSize.Y
	for i = 1, n do
		local arm = Shine.point(spin, "Arm", 0, 0)
		arm.Rotation = (i - 1) * 360 / n
		local ray = Make.image(arm, "Rays", Make.art.caseRays, RAY, alpha)
		ray.AnchorPoint = Vector2.new(0.5, 1)
		ray.Size = UDim2.fromOffset(wide, reach)
	end
	if not Motion.calm() then
		TweenService:Create(spin, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
	end
	return spin
end

-- A soft light, breathing.
function Shine.halo(parent: Instance, x: number, y: number, across: number, color: Color3, bright: number, dim: number)
	local g = Make.image(parent, "Halo", Make.art.glow, color, bright)
	g.AnchorPoint = Vector2.new(0.5, 0.5)
	g.Position = UDim2.fromOffset(x, y)
	g.Size = UDim2.fromOffset(across, across)
	Shine.sway(g, 1.4, { ImageTransparency = dim })
end

-- The red FREE ribbon: the game's slanted block, white edged, over its lip.
-- `wide`: nil, as wide as its word needs.
function Shine.ribbon(parent: Instance, text: string, h: number, size: number, edge: number, wide: number?): Frame
	local body = Make.frame(parent, "Ribbon")
	local word = Make.text(body, "Word", text, Theme.type.label, WHITE)
	word.TextSize = size
	word.TextTruncate = Enum.TextTruncate.None
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.Size = UDim2.fromScale(1, 1)
	word.ZIndex = 4
	local w = wide or (math.ceil(word.TextBounds.X) + 2 * Make.lean(h) + math.floor(h * 0.5))
	body.Size = UDim2.fromOffset(w, h)
	local lip = Make.image(body, "Lip", "", RED.lip)
	Make.shape(lip, h, true)
	lip.Position = UDim2.fromOffset(0, math.max(2, math.floor(h * 0.14 + 0.5)))
	lip.Size = UDim2.fromScale(1, 1)
	if edge > 0 then
		local rim = Make.image(body, "Rim", "", WHITE)
		Make.shape(rim, h, true)
		rim.Size = UDim2.fromScale(1, 1)
		rim.ZIndex = 2
	end
	local face = Make.image(body, "Face", "", WHITE)
	Make.shape(face, h - 2 * edge, true)
	face.Position = UDim2.fromOffset(edge, edge)
	face.Size = UDim2.new(1, -2 * edge, 1, -2 * edge)
	face.ZIndex = 3
	Shine.fall(face, RED.top, RED.foot, 90)
	return body
end

-- One leaning band of light on `on` (clear but for the band), standing off
-- its left side until `Shine.run` sends it across.
function Shine.band(on: GuiObject, strength: number): UIGradient
	local band = Instance.new("UIGradient")
	band.Rotation = 20
	band.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.38, 1),
		NumberSequenceKeypoint.new(0.5, strength),
		NumberSequenceKeypoint.new(0.62, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	band.Offset = Vector2.new(-1, 0)
	band.Parent = on
	return band
end

-- A light that runs across `over` now and then: its own shape, clear but for
-- one leaning band.
function Shine.sheenOn(over: GuiObject, radius: number, strength: number): UIGradient
	local shine = Make.frame(over, "Sheen", WHITE, 0)
	shine.Size = UDim2.fromScale(1, 1)
	shine.ZIndex = 8
	Make.corner(shine, radius)
	return Shine.band(shine, strength)
end

-- Sends a band across every `every` seconds, for as long as what it is on
-- lives. Under Reduce Motion it never comes.
function Shine.run(band: UIGradient, every: number, across: number?)
	if Motion.calm() then
		return
	end
	task.spawn(function()
		while band.Parent do
			band.Offset = Vector2.new(-1, 0)
			TweenService:Create(band, TweenInfo.new(across or 0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Offset = Vector2.new(1, 0) }):Play()
			task.wait(every)
		end
	end)
end

return Shine
