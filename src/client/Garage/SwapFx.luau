--!strict
-- A part going on the turntable car (ref/garage-store-presentation.md §7,
-- "Every change is animated"; GarageConfig.swap): a light crosses the part,
-- sparks fall from it and the car's outline flashes and fades. The look is
-- on the car before any of this (GaragePanel applies it at once); these
-- are only lights over it, so tapping through items never waits, and a
-- newer play takes the last one's lights away (ref: "browsing never waits
-- on animation").
--
-- Off under Reduce Motion (the light and the sparks; the outline stays, it
-- does not move).
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))

local SwapFx = {}

local HOLDER_NAME = "GarageSwapFx"

-- What the last play made, removed when the next one starts.
local live: { Instance } = {}
local token = 0

local function calm(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on
end

local function clear()
	for _, o in live do
		o:Destroy()
	end
	table.clear(live)
end

-- Stops what is playing (leaving the garage, a new car on the turntable).
function SwapFx.stop()
	token += 1
	clear()
end

-- Plays over `model` at `at`: the light travels `span` studs along `along`
-- (a unit vector), centred on `at`.
function SwapFx.play(model: Model, at: Vector3, along: Vector3, span: number)
	token += 1
	local mine = token
	clear()
	if not model.Parent then
		return
	end
	local cfg = GarageConfig.swap
	local mps = ConfigLoader.forCar(nil).units.metersPerStud

	-- The outline: the whole car's, where the camera is looking.
	local hl = Instance.new("Highlight")
	hl.Name = HOLDER_NAME
	hl.Adornee = model
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.FillTransparency = 1
	hl.OutlineColor = Color3.new(1, 1, 1)
	hl.OutlineTransparency = cfg.outline
	hl.Parent = model
	table.insert(live, hl)
	local fade = TweenService:Create(hl, TweenInfo.new(cfg.outlineSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { OutlineTransparency = 1 })
	fade:Play()
	fade.Completed:Once(function()
		if token == mine then
			hl:Destroy()
		end
	end)

	if calm() then
		return
	end

	-- The light: a point lamp a little off the part, toward the camera, so
	-- it lights the face the player sees.
	local cam = Workspace.CurrentCamera
	local toward = if cam then (cam.CFrame.Position - at) else Vector3.yAxis
	toward = if toward.Magnitude > 1e-3 then toward.Unit else Vector3.yAxis
	local half = along * (span / 2)
	local lift = toward * (0.8 / mps) + Vector3.yAxis * (0.3 / mps)
	local lamp = Instance.new("Part")
	lamp.Name = HOLDER_NAME
	lamp.Size = Vector3.one * 0.2
	lamp.Transparency = 1
	lamp.Anchored = true
	lamp.CanCollide = false
	lamp.CanQuery = false
	lamp.CanTouch = false
	lamp.CastShadow = false
	lamp.Position = at - half + lift
	local light = Instance.new("PointLight")
	light.Color = cfg.glintColor
	light.Brightness = 0
	light.Range = math.min(cfg.glintRangeM / mps, 60)
	light.Shadows = false
	light.Parent = lamp

	lamp.Parent = Workspace
	table.insert(live, lamp)

	-- Sparks from the part, falling (they stay where they were thrown; the
	-- lamp moves on).
	if cfg.sparks > 0 then
		local anchor = Instance.new("Attachment")
		anchor.Parent = lamp
		anchor.WorldPosition = at
		local e = Instance.new("ParticleEmitter")
		e.Enabled = false
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(cfg.glintColor)
		e.LightEmission = 1
		e.Brightness = 2
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.12 / mps),
			NumberSequenceKeypoint.new(1, 0),
		})
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.7, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Lifetime = NumberRange.new(0.35, 0.6)
		e.Speed = NumberRange.new(2, 6)
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, -18, 0)
		e.Drag = 2
		e.Parent = anchor
		e:Emit(cfg.sparks)
	end

	local seconds = cfg.glintSeconds
	TweenService:Create(lamp, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Position = at + half + lift }):Play()
	-- Up quickly, down over the rest of the pass.
	local up = TweenService:Create(light, TweenInfo.new(seconds * 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = cfg.glintBrightness })
	up:Play()
	up.Completed:Once(function()
		if token ~= mine then
			return
		end
		TweenService:Create(light, TweenInfo.new(seconds * 0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Brightness = 0 }):Play()
	end)
	-- The sparks outlive the pass by their own lifetime.
	task.delay(seconds + 0.7, function()
		if token == mine then
			clear()
		end
	end)
end

return SwapFx
