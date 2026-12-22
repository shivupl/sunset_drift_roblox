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
--   backdrop the far view: one painting (four uploads side by side: one is
--            shrunk to 1024 across, and two were soft on a PC) bent on flat
--            panels round the stage, mirrored on past its sides, unlit; the
--            eye keeps one bearing (the car turns, not the camera), so only
--            the far side is there
--   letters  the pack's name standing behind the car, as deep as `layers`
--            sheets of the same word one behind another; a picture, not
--            text, whose edges were jagged at a PC's lower graphics levels
--
-- All sizes in metres, in the view's frame.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))

local GarageStage = {}

export type Ctx = {
	part: (parent: Instance, name: string, sizeM: Vector3, cf: CFrame, color: Color3, material: Enum.Material?) -> Part,
	cylinder: (parent: Instance, name: string, diameterM: number, heightM: number, at: Vector3, color: Color3, material: Enum.Material?) -> Part,
	unlitGui: (p: BasePart, face: Enum.NormalId, canvas: Vector2) -> SurfaceGui,
}

-- An upload's pixels.
local TILE = 1024
-- Panels to one painting (two to an upload), and how many more of it,
-- mirrored, stand past each of its sides.
local PANELS = 8
local PAST = 4
-- A panel is this much wider than its share, so no line of sky shows between
-- two.
local LAP = 1.004

function GarageStage.build(f: Folder, t: GarageThemes.Theme, stage: GarageThemes.Stage, ctx: Ctx)
	local yaw = math.rad(t.yawDeg or 0)
	-- The stage turned so that -Z is where the eye looks.
	local look = CFrame.Angles(0, -yaw, 0)

	local fl = stage.floor
	if stage.mirror > 0 then
		-- A wet roof is seen through, and see-through things are drawn far to
		-- near by their middles: one round, whose middle is under the car,
		-- was drawn over the letters' feet. So it is one slab as far as the
		-- letters stand, and strips behind them, each as wide as the round.
		local from = stage.letters.behindM - 0.1
		local strips = 8
		local function slab(z0: number, z1: number)
			local half = math.sqrt(math.max(fl.radiusM ^ 2 - math.max(z0, 0) ^ 2, 0))
			local p = ctx.part(f, "StageFloor", Vector3.new(half * 2, 0.02, z1 - z0), look * CFrame.new(0, -0.01, -(z0 + z1) / 2), fl.color, fl.material)
			p.Transparency = fl.transparency
			p.Reflectance = fl.reflectance
		end
		slab(-fl.radiusM, from)
		for i = 1, strips do
			local deep = (fl.radiusM - from) / strips
			slab(from + (i - 1) * deep, from + i * deep)
		end
	else
		local ground = ctx.cylinder(f, "StageFloor", fl.radiusM * 2, 0.2, Vector3.new(0, -0.1, 0), fl.color, fl.material)
		ground.Transparency = fl.transparency
		ground.Reflectance = fl.reflectance
	end

	local pp = stage.parapet
	if pp then
		local n = 28
		local wide = 2 * fl.radiusM * math.tan(math.pi / n)
		for i = 0, n - 1 do
			local cf = CFrame.Angles(0, i / n * 2 * math.pi, 0) * CFrame.new(0, pp.heightM / 2, -fl.radiusM)
			ctx.part(f, "Parapet", Vector3.new(wide * 1.01, pp.heightM, pp.depthM), cf, pp.color, Enum.Material.Concrete)
		end
	end

	-- The far view: each panel's picture, its strip of it, and the same
	-- upside down under the ground where that is wet.
	local b = stage.backdrop
	local step = math.rad(b.spanDeg) / PANELS
	local wide = 2 * b.distanceM * math.tan(step / 2) * LAP
	-- (An upload is square, and stands on the ground.)
	local tall = b.distanceM * math.rad(b.spanDeg) / #b.tiles
	local each = PANELS / #b.tiles
	local function sheet(name: string, i: number, foot: number, high: number, under: boolean): SurfaceGui
		local a = (i - (PANELS - 1) / 2) * step
		local mid = foot + high / 2
		local cf = look * CFrame.Angles(0, -a, 0) * CFrame.new(0, if under then -mid else mid, -b.distanceM) * CFrame.Angles(0, math.pi, 0)
		local p = ctx.part(f, name, Vector3.new(wide, high, 0.05), cf, Color3.new(0, 0, 0))
		p.Transparency = 1
		local g = ctx.unlitGui(p, Enum.NormalId.Front, Vector2.new(512, math.max(1, math.floor(512 * high / wide))))
		g.Brightness = b.brightness
		return g
	end
	-- `across`: how many panels share the picture `id`; `k`: which this is.
	local function picture(g: SurfaceGui, id: string, k: number, across: number, tallPx: number, flip: boolean, under: boolean)
		local image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.BorderSizePixel = 0
		image.Size = UDim2.fromScale(1, 1)
		image.ScaleType = Enum.ScaleType.Stretch
		local dim = if under then stage.mirror else 1
		image.ImageColor3 = Color3.new(dim, dim, dim)
		image.Image = id
		local w = TILE / across
		image.ImageRectOffset = Vector2.new(if flip then (k + 1) * w else k * w, if under then tallPx else 0)
		image.ImageRectSize = Vector2.new(if flip then -w else w, if under then -tallPx else tallPx)
		image.Parent = g
	end
	local skyPx = math.floor(TILE * b.skyM / (tall * #b.tiles) + 0.5)
	local ways: { boolean } = if stage.mirror > 0 then { false, true } else { false }
	for i = -PAST, PANELS + PAST - 1 do
		-- Past a side the painting runs back the way it came.
		local k, flip = i, false
		if i < 0 then
			k, flip = -1 - i, true
		elseif i >= PANELS then
			k, flip = 2 * PANELS - 1 - i, true
		end
		for _, under in ways do
			-- (Names the garage's painted-light pass leaves self-lit:
			-- GarageConfig.bakedGlowSkip.)
			local name = if under then "StageMirror" else "StageFar"
			picture(sheet(name, i, 0, tall, under), b.tiles[k // each + 1], k % each, each, TILE, flip, under)
			picture(sheet(name, i, tall, b.skyM, under), b.skyImage, k, PANELS, skyPx, flip, under)
			-- On up in the sky's own top colour, and under the mirror's
			-- foot (without it the desert far below showed through the wet
			-- floor as a brown hill at the screen's foot).
			local fill = Instance.new("Frame")
			fill.BorderSizePixel = 0
			local dim = if under then stage.mirror else 1
			fill.BackgroundColor3 = Color3.new(b.sky.R * dim, b.sky.G * dim, b.sky.B * dim)
			fill.Size = UDim2.fromScale(1, 1)
			fill.Parent = sheet("StageSky", i, tall + b.skyM, b.distanceM, under)
		end
	end
	if stage.mirror > 0 then
		ctx.cylinder(f, "Below", b.distanceM * 2.4, 0.2, Vector3.new(0, -tall - b.skyM - b.distanceM, 0), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic)
	end

	-- The pack's name.
	local l = stage.letters
	local boxW = l.heightM * l.aspect
	for i = l.layers, 1, -1 do
		local front = i == 1
		local cf = look * CFrame.new(l.sideM, l.heightM / 2 - l.sinkM, -l.behindM - (i - 1) * l.depthM / l.layers) * CFrame.Angles(0, math.pi, 0)
		local p = ctx.part(f, "StageLetters", Vector3.new(boxW, l.heightM, 0.02), cf, l.side)
		p.Transparency = 1
		local g = ctx.unlitGui(p, Enum.NormalId.Front, Vector2.new(TILE, math.floor(TILE / l.aspect)))
		g.ZOffset = -i
		g.Brightness = l.brightness
		local word = Instance.new("ImageLabel")
		word.BackgroundTransparency = 1
		word.Size = UDim2.fromScale(1, 1)
		word.Image = if front then l.face else l.shape
		word.ImageColor3 = if front then l.tint or Color3.new(1, 1, 1) else l.side
		word.Parent = g
	end
end

return GarageStage
