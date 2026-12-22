--!strict
-- A pack's own place, out of doors (GarageThemes' `stage`, kind "stage"; the
-- owner, 2026-12-22, of the packs' showroom: "it needs to look very
-- different to the dealership in all ways"; concepts packs/concept2/
-- show_vip and show_starter). Not a room of the garage dressed again: a stage
-- of its own `STAGE_LIFT` over the world (GarageView moves the view's frame
-- there), so nothing of the building or the road is near it.
--
--   floor    a round of ground under the car; seen a little through where it
--            is wet, with the backdrop upside down under it as its mirror
--   parapet  a low wall round a roof
--   backdrop the far view: one painting (two halves, an upload is shrunk to
--            1024 across) bent on flat panels round the stage, mirrored on
--            past its sides, unlit; the eye keeps one bearing (the car
--            turns, not the camera), so only the far side is there
--   letters  the pack's name standing behind the car, as deep as `layers`
--            sheets of the same word one behind another
--
-- All sizes in metres, in the view's frame.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local GarageStage = {}

export type Ctx = {
	part: (parent: Instance, name: string, sizeM: Vector3, cf: CFrame, color: Color3, material: Enum.Material?) -> Part,
	cylinder: (parent: Instance, name: string, diameterM: number, heightM: number, at: Vector3, color: Color3, material: Enum.Material?) -> Part,
	unlitGui: (p: BasePart, face: Enum.NormalId, canvas: Vector2) -> SurfaceGui,
}

-- An upload's half: its pixels.
local HALF = 1024
-- Panels to one painting (both halves), and how many more of it, mirrored,
-- stand past each of its sides.
local PANELS = 8
local PAST = 4
-- A panel is this much wider than its share, so no line of sky shows between
-- two.
local LAP = 1.004
-- A word's canvas: tall enough to be sharp (a label's own size stops at 100).
local WORD = 100

function GarageStage.build(f: Folder, t: GarageThemes.Theme, stage: GarageThemes.Stage, ctx: Ctx)
	local yaw = math.rad(t.yawDeg or 0)
	-- The stage turned so that -Z is where the eye looks.
	local look = CFrame.Angles(0, -yaw, 0)

	local fl = stage.floor
	local ground = ctx.cylinder(f, "StageFloor", fl.radiusM * 2, 0.2, Vector3.new(0, -0.1, 0), fl.color, fl.material)
	ground.Transparency = fl.transparency
	ground.Reflectance = fl.reflectance

	local pp = stage.parapet
	if pp then
		local n = 28
		local wide = 2 * fl.radiusM * math.tan(math.pi / n)
		for i = 0, n - 1 do
			local cf = CFrame.Angles(0, i / n * 2 * math.pi, 0) * CFrame.new(0, pp.heightM / 2, -fl.radiusM)
			ctx.part(f, "Parapet", Vector3.new(wide * 1.01, pp.heightM, pp.depthM), cf, pp.color, Enum.Material.Concrete)
		end
	end

	-- The far view.
	local b = stage.backdrop
	local arc = b.distanceM * math.rad(b.spanDeg)
	local tall = arc / b.aspect
	local step = math.rad(b.spanDeg) / PANELS
	local wide = 2 * b.distanceM * math.tan(step / 2) * LAP
	local top = b.levelM + b.horizon * tall
	-- What of the painting stands over the ground.
	local shown = math.min(top / tall, 1)
	local high = shown * tall
	local function panel(i: number, under: boolean)
		local a = (i - (PANELS - 1) / 2) * step
		local mid = top - high / 2
		local cf = look * CFrame.Angles(0, -a, 0) * CFrame.new(0, if under then -mid else mid, -b.distanceM) * CFrame.Angles(0, math.pi, 0)
		local p = ctx.part(f, if under then "Mirror" else "Backdrop", Vector3.new(wide, high, 0.05), cf, Color3.new(0, 0, 0))
		p.Transparency = 1
		local g = ctx.unlitGui(p, Enum.NormalId.Front, Vector2.new(256, math.floor(256 * high / wide)))
		g.Brightness = b.brightness
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.BorderSizePixel = 0
		image.Size = UDim2.fromScale(1, 1)
		image.ScaleType = Enum.ScaleType.Stretch
		local dim = if under then stage.mirror else 1
		image.ImageColor3 = Color3.new(dim, dim, dim)
		-- Past a side the painting runs back the way it came.
		local k, flip = i, false
		if i < 0 then
			k, flip = -1 - i, true
		elseif i >= PANELS then
			k, flip = 2 * PANELS - 1 - i, true
		end
		local half = PANELS / 2
		image.Image = if k < half then b.left else b.right
		local w = HALF / half
		local x = (k % half) * w
		local h = HALF * shown
		image.ImageRectOffset = Vector2.new(if flip then x + w else x, if under then h else 0)
		image.ImageRectSize = Vector2.new(if flip then -w else w, if under then -h else h)
		image.Parent = g
	end
	for i = -PAST, PANELS + PAST - 1 do
		panel(i, false)
		if stage.mirror > 0 then
			panel(i, true)
		end
	end
	-- The sky over the painting's top, in its top's colour, and under the
	-- mirror's foot (without it the desert far below showed through the wet
	-- floor as a brown hill at the screen's foot).
	local function sky(i: number, under: boolean)
		local a = (i - (PANELS - 1) / 2) * step
		local mid = top + b.distanceM / 2
		local cf = look * CFrame.Angles(0, -a, 0) * CFrame.new(0, if under then -mid else mid, -b.distanceM) * CFrame.Angles(0, math.pi, 0)
		local p = ctx.part(f, "Sky", Vector3.new(wide, b.distanceM, 0.05), cf, b.sky)
		p.Transparency = 1
		local g = ctx.unlitGui(p, Enum.NormalId.Front, Vector2.new(16, 16))
		g.Brightness = b.brightness
		local fill = Instance.new("Frame")
		fill.BorderSizePixel = 0
		local dim = if under then stage.mirror else 1
		fill.BackgroundColor3 = Color3.new(b.sky.R * dim, b.sky.G * dim, b.sky.B * dim)
		fill.Size = UDim2.fromScale(1, 1)
		fill.Parent = g
	end
	for i = -PAST, PANELS + PAST - 1 do
		sky(i, false)
		if stage.mirror > 0 then
			sky(i, true)
		end
	end
	if stage.mirror > 0 then
		ctx.cylinder(f, "Below", b.distanceM * 2.4, 0.2, Vector3.new(0, -top - b.distanceM, 0), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
	end

	-- The pack's name.
	local l = stage.letters
	local boxH = l.heightM * 1.5
	local boxW = l.wideM * 1.15
	for i = l.layers, 1, -1 do
		local front = i == 1
		local cf = look * CFrame.new(l.sideM, l.heightM / 2 - l.sinkM, -l.behindM - (i - 1) * l.depthM / l.layers) * CFrame.Angles(0, math.pi, 0)
		local p = ctx.part(f, "Letters", Vector3.new(boxW, boxH, 0.02), cf, l.face)
		p.Transparency = 1
		local g = ctx.unlitGui(p, Enum.NormalId.Front, Vector2.new(math.floor(l.canvas * boxW / boxH), l.canvas))
		g.ZOffset = -i
		g.Brightness = l.brightness
		local word = Instance.new("TextLabel")
		word.BackgroundTransparency = 1
		word.FontFace = Theme.type.hero.font
		word.Text = l.text
		word.TextSize = WORD
		word.TextColor3 = if front then Color3.new(1, 1, 1) else l.side
		word.AnchorPoint = Vector2.new(0.5, 0.5)
		word.Position = UDim2.fromScale(0.5, 0.5)
		word.Size = UDim2.fromOffset(WORD * 8, WORD * 1.4)
		word.Parent = g
		-- (A capital is about 0.7 of its size tall.)
		local scale = Instance.new("UIScale")
		scale.Scale = l.canvas * (l.heightM / boxH) / (WORD * 0.71)
		scale.Parent = word
		if front then
			-- Lit from the ground: brightest at its foot.
			local fall = Instance.new("UIGradient")
			fall.Rotation = 90
			fall.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, l.head),
				ColorSequenceKeypoint.new(0.2, l.head),
				ColorSequenceKeypoint.new(0.55, l.face),
				ColorSequenceKeypoint.new(0.82, l.foot),
				ColorSequenceKeypoint.new(1, l.foot),
			})
			fall.Parent = word
		end
	end
end

return GarageStage
