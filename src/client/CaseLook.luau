--!strict
-- The daily case's room in layers, the way the welcome's starter scene
-- matched its concept (the owner, 2026-11-18: "combine lighting, models,
-- and piece image generation to replicate it better ... just like we did
-- for the origional starter car selection", then "build it 1:1 with same
-- level of clairty and detail and lighting as take a or b or c").
--
-- The owner's CaseOpening still plays every beat (the hops, the latches,
-- the lid, the swatch, the camera). Around it, while it plays:
--   * the room is a painting: the case_D concept repainted from the
--     opening's own last camera, the toolbox taken out, then extended so
--     every earlier beat stays inside it. It stands on one unlit panel at
--     the back wall's distance, square to that camera (`backdrop`).
--   * the bench under the box is the same painting cut along the bench's
--     edge, on a second wall of panels just behind the box, so the box stands
--     on painted wood and moves with it as the camera moves (`bench`).
--   * the place's own room parts and lamp body are hidden; the lamp's light
--     stays and swings.
--   * the toolbox, the latches and the swatch stay real and are lit to the
--     painting: warm from the lamp above, cool from the window, the reveal
--     in the drop's tier colour, no purple wash (`lights`, `lighting`).
--   * a soft contact shadow follows the box, since this place's lamps cast
--     none (ShadowMap).
--   * the swatch wears a painted chrome face (a generated pillow of polished
--     metal reflecting the workshop), tinted by the drop's paint, since a flat
--     card has nothing round to catch light with; and the sky is swapped for
--     faces cut from the painting, so the latches reflect a workshop.
-- Everything is put back by the function `enter` returns.
-- Numbers: CaseConfig.look; how the layers were made: TUNING.md "The case room".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))

local CaseLook = {}

-- Fetched once at start, so the first opening does not show the box black
-- while its painted looks load, nor the room late (a fresh Play showed both).
task.spawn(function()
	local look = CaseConfig.look
	local ids: { any } = {}
	local function add(id: any)
		table.insert(ids, "rbxassetid://" .. tostring(id))
	end
	for _, w in { look.backdrop, look.bench } do
		for _, row in w.tiles do
			for _, id in row do
				add(id)
			end
		end
	end
	add(look.shadow.image)
	add(look.swatch.face)
	for _, id in look.sky do
		add(id)
	end
	-- The scene's painted looks by their map ids: passing a SurfaceAppearance
	-- itself fetched none of its maps (a fresh Play showed the box black for
	-- 20 s, every map's fetch status None).
	local scene = workspace:WaitForChild("CaseScene", 60)
	if scene then
		local seen: { [string]: boolean } = {}
		local function take(id: string)
			if id ~= "" and not seen[id] then
				seen[id] = true
				table.insert(ids, id)
			end
		end
		for _, d in scene:GetDescendants() do
			if d:IsA("SurfaceAppearance") then
				pcall(function()
					take(d.ColorMap)
					take(d.NormalMap)
					take(d.MetalnessMap)
					take(d.RoughnessMap)
				end)
			elseif d:IsA("MeshPart") then
				table.insert(ids, d)
			end
		end
	end
	pcall(function()
		game:GetService("ContentProvider"):PreloadAsync(ids)
	end)
end)

type Info = { tier: string, color: Color3?, material: Enum.Material?, reflectance: number? }

local function asset(id: number): string
	return "rbxassetid://" .. tostring(id)
end

local function part(name: string, size: Vector3, cf: CFrame, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end

local function surface(p: BasePart, face: Enum.NormalId, canvas: Vector2): SurfaceGui
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = canvas
	g.LightInfluence = 0
	g.Brightness = 1
	g.ClipsDescendants = true
	g.Parent = p
	return g
end

local function picture(id: number, pos: Vector2, size: Vector2, parent: Instance): ImageLabel
	local i = Instance.new("ImageLabel")
	i.BackgroundTransparency = 1
	i.BorderSizePixel = 0
	i.Image = asset(id)
	i.ScaleType = Enum.ScaleType.Stretch
	i.Position = UDim2.fromOffset(pos.X, pos.Y)
	i.Size = UDim2.fromOffset(size.X, size.Y)
	i.Parent = parent
	return i
end

-- The opening's last camera key (CaseOpening's CAM_M, in its prototype
-- metres) as a world CFrame, from the toolbox's resting pivot.
local function revealCamera(base: CFrame, S: number): CFrame
	local L = CaseConfig.look.camera
	local function P(v: Vector3): Vector3
		local dx, dy, dz = v.X, v.Y - 0.9, v.Z - 0.08
		local c, s = math.cos(0.22), math.sin(0.22)
		return Vector3.new(-(dx * c - dz * s), dy, -(dx * s + dz * c)) * S
	end
	local pos = base:PointToWorldSpace(P(L.pos))
	local tgt = base:PointToWorldSpace(P(L.target))
	return CFrame.lookAt(pos, tgt)
end

function CaseLook.enter(scene: Instance, opening: any, info: Info): () -> ()
	local look = CaseConfig.look
	local undo: { () -> () } = {}
	local function keep(fn: () -> ())
		table.insert(undo, fn)
	end

	local toolbox = scene:FindFirstChild("Toolbox") :: Model?
	local room = scene:FindFirstChild("Room")
	local bench = room and room:FindFirstChild("BenchTop") :: BasePart?
	if not toolbox or not bench then
		return function() end
	end
	local S = (toolbox:GetAttribute("StudsPerMeter") :: number?) or 1 / 0.28
	local base = toolbox:GetPivot()

	local folder = Instance.new("Folder")
	folder.Name = "CaseLook"
	folder.Parent = scene
	keep(function()
		folder:Destroy()
	end)

	-- 1. the painted room, and 2. the painted bench
	-- Each is a wall of panels square to the opening's last camera, `depth`
	-- studs out, showing the painting's rows from pixel `top` down (the
	-- painting is W x H pixels; the reveal frame is the box x, y, w, h in
	-- it). The room stands at the back wall's distance. The bench is the same
	-- painting cut along the bench's edge (tools/case_scene/mask.swift) on a
	-- wall just behind the box and its open lid: from that camera the two
	-- agree, as the camera moves the bench moves with the box, and it stays as
	-- sharp as the room (laid flat on the bench top it blurred at that angle).
	-- One panel per column of tiles: a SurfaceGui canvas past about 2048
	-- pixels across draws nothing. The panels' +X points to the camera's
	-- left, so the first column sits at the +X end. The last column is
	-- stretched `rightPad` frame widths further, for screens wider than the
	-- painting's frame and the hold's drift.
	local cam = revealCamera(base, S)
	local th = math.tan(math.rad(look.camera.fov / 2))
	local c = look.canvas
	local u0, u1 = -c.x / c.w, (c.W - c.x) / c.w
	local uc = (u0 + u1) / 2
	local function wall(name: string, W: { depth: number, top: number, brightness: number, rightPad: number, tiles: { { number } } })
		local unitH = 2 * W.depth * th -- studs for one frame height at that depth
		local unitW = unitH * look.camera.aspect
		local v0, v1 = (W.top - c.y) / c.h, (c.H - c.y) / c.h
		local vc = (v0 + v1) / 2
		local centre = cam.Position
			+ cam.LookVector * W.depth
			+ cam.RightVector * (uc - 0.5) * unitW
			- cam.UpVector * (vc - 0.5) * unitH
		local panelCF = CFrame.fromMatrix(centre, -cam.RightVector, cam.UpVector)
		local cols, rows = #W.tiles[1], #W.tiles
		local tw, tr = c.W / cols, (c.H - W.top) / rows
		local colW = (u1 - u0) * unitW / cols
		local height = (v1 - v0) * unitH
		local left = (u1 - u0) * unitW / 2
		for k = 1, cols do
			local w = colW + (if k == cols then W.rightPad * unitW else 0)
			local x = left - (k - 1) * colW - w / 2
			local col = part(name .. k, Vector3.new(w, height, 0.1), panelCF * CFrame.new(x, 0, 0), folder)
			local g = surface(col, Enum.NormalId.Front, Vector2.new(tw, c.H - W.top))
			g.Brightness = W.brightness
			for r = 1, rows do
				picture(W.tiles[r][k], Vector2.new(0, (r - 1) * tr), Vector2.new(tw, tr), g)
			end
		end
	end
	wall("Backdrop", look.backdrop)
	wall("Bench", look.bench)
	-- Behind both, a dark backstop, so where an early beat looks past the
	-- painting's edge it finds the room's darkness, not the sky. A solid
	-- part, not a picture: pictures on parts are sorted by their centres, and
	-- a picture this large drew over the room's left panels.
	do
		local d = look.backstop.depth
		local stop = part("Backstop", Vector3.new(d * 6, d * 4, 0.1), CFrame.fromMatrix(cam.Position + cam.LookVector * d, -cam.RightVector, cam.UpVector), folder)
		stop.Transparency = 0
		stop.Material = Enum.Material.SmoothPlastic
		stop.Color = look.backstop.color
	end

	-- 3. a soft contact shadow that follows the box
	local SH = look.shadow
	local restY = base.Position.Y
	local shadow = part("Shadow", Vector3.new(SH.size.X, 0.02, SH.size.Y), base, folder)
	local sgui = surface(shadow, Enum.NormalId.Top, Vector2.new(512, 256))
	local simg = picture(SH.image, Vector2.zero, Vector2.new(512, 256), sgui)
	local benchY = (bench.CFrame * CFrame.new(0, bench.Size.Y / 2, 0)).Position.Y + 0.02
	local conn = RunService.RenderStepped:Connect(function()
		local cf = toolbox:GetPivot()
		local h = math.max(0, cf.Position.Y - restY)
		local _, yaw, _ = cf:ToEulerAnglesYXZ()
		local grow = 1 + h * SH.growPerStud
		shadow.Size = Vector3.new(SH.size.X * grow, 0.02, SH.size.Y * grow)
		shadow.CFrame = CFrame.new(cf.Position.X, benchY, cf.Position.Z) * CFrame.Angles(0, yaw, 0)
		simg.ImageTransparency = math.clamp(SH.transparency + h * SH.fadePerStud, 0, 1)
	end)
	keep(function()
		conn:Disconnect()
	end)

	-- 3b. dust drifting in the lamp's light
	do
		local M = look.motes
		local vol = part("Motes", M.size, CFrame.new(base.Position + Vector3.new(0, M.lift, 0)), folder)
		local e = Instance.new("ParticleEmitter")
		e.Texture = asset(M.image)
		e.Shape = Enum.ParticleEmitterShape.Box
		e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		e.Rate = M.rate
		e.Lifetime = M.life
		e.Speed = M.speed
		e.SpreadAngle = Vector2.new(180, 180)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, M.sizes[1]), NumberSequenceKeypoint.new(1, M.sizes[2]) })
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, M.alpha),
			NumberSequenceKeypoint.new(0.8, M.alpha + 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Color = ColorSequence.new(M.color)
		e.LightEmission = M.emission
		e.LightInfluence = 0.3
		e.Parent = vol
		e:Emit(math.floor(M.rate * M.life.Min)) -- already in the air when the case opens
	end

	-- 3c. the concepts' effects (the owner, 2026-11-18: "effects are lacking
	-- big time"): violet light pouring out of the open box and onto the bench
	-- in front of it, the open box's inside glowing, glitter drifting round
	-- the swatch, warm halos on the painted lamp and window. The violet ones
	-- follow the box's own light, so they come and pulse with the owner's
	-- timeline (CaseOpening drives BoxLight's brightness).
	do
		local X = look.fx
		local boxLight = toolbox:FindFirstChild("Case_BoxLight", true)
		local bl = boxLight and boxLight:FindFirstChild("Light") :: Light?
		local blBase = look.lights.BoxLight.base
		local function board(name: string, studs: Vector2, at: CFrame, image: number, color: Color3): (Part, ImageLabel)
			local anchorPart = part(name, Vector3.new(0.2, 0.2, 0.2), at, folder)
			local b = Instance.new("BillboardGui")
			b.Size = UDim2.new(studs.X, 0, studs.Y, 0)
			b.LightInfluence = 0
			b.Brightness = 1
			b.Adornee = anchorPart
			b.Parent = anchorPart
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Size = UDim2.fromScale(1, 1)
			img.Image = asset(image)
			img.ImageColor3 = color
			img.Parent = b
			return anchorPart, img
		end
		local function flat(name: string, studs: Vector2, image: number, color: Color3): (Part, ImageLabel)
			local fp = part(name, Vector3.new(studs.X, 0.02, studs.Y), base, folder)
			local g = surface(fp, Enum.NormalId.Top, Vector2.new(256, 128))
			local img = picture(image, Vector2.zero, Vector2.new(256, 128), g)
			img.ImageColor3 = color
			return fp, img
		end
		local inside, insideImg = flat("Inside", X.inside.size, X.nebula, Color3.new(1, 1, 1))
		local spill, spillImg = flat("Spill", X.spill.size, X.glow, X.violet)
		local plume, plumeImg = board("Plume", X.plume.size, base, X.glow, X.violet)
		-- halos on the painting: where the painting draws them, a little in front of it
		local th2 = math.tan(math.rad(look.camera.fov / 2))
		for _, h in X.halos do
			local unitH = 2 * h.depth * th2
			local unitW = unitH * look.camera.aspect
			local u, v = (h.x - c.x) / c.w, (h.y - c.y) / c.h
			local at = cam.Position + cam.LookVector * h.depth + cam.RightVector * (u - 0.5) * unitW - cam.UpVector * (v - 0.5) * unitH
			local _, img = board("Halo", Vector2.new(h.size, h.size), CFrame.new(at), X.glow, h.color)
			img.ImageTransparency = h.alpha
		end
		-- glitter round the swatch
		local G = X.glitter
		local spark = part("Glitter", G.size, base, folder)
		local e = Instance.new("ParticleEmitter")
		e.Texture = asset(look.motes.image)
		e.Shape = Enum.ParticleEmitterShape.Box
		e.Rate = 0
		e.Lifetime = G.life
		e.Speed = G.speed
		e.SpreadAngle = Vector2.new(180, 180)
		e.Acceleration = Vector3.new(0, G.rise, 0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, G.sizes[1]), NumberSequenceKeypoint.new(0.5, G.sizes[2]), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.1), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new(G.colors[1], G.colors[2])
		e.LightEmission = 1
		e.LightInfluence = 0
		e.Parent = spark
		local fxConn = RunService.RenderStepped:Connect(function()
			local cf = toolbox:GetPivot()
			local k = if bl then math.clamp(bl.Brightness / blBase, 0, X.cap) else 0
			inside.CFrame = cf * CFrame.new(0, X.inside.lift, X.inside.back)
			insideImg.ImageTransparency = 1 - math.min(1, k) * (1 - X.inside.alpha)
			spill.CFrame = CFrame.new(cf.Position.X, benchY + 0.01, cf.Position.Z) * CFrame.new(0, 0, X.spill.ahead)
			spillImg.ImageTransparency = 1 - math.min(1, k) * (1 - X.spill.alpha)
			plume.CFrame = cf * CFrame.new(0, X.plume.lift, 0)
			plumeImg.ImageTransparency = 1 - math.min(1, k) * (1 - X.plume.alpha)
			local sw = scene:FindFirstChild("Swatch")
			local shown = false
			if sw and sw:IsA("PVInstance") then
				local sp = sw:FindFirstChildWhichIsA("BasePart", true)
				shown = sp ~= nil and sp.LocalTransparencyModifier < 1
				spark.CFrame = sw:GetPivot()
			end
			e.Rate = if shown then G.rate else 0
		end)
		keep(function()
			fxConn:Disconnect()
		end)
	end

	-- 4. the place's own room and lamp body hidden
	-- (LocalTransparencyModifier hides a part but not its Textures, and the
	-- lamp's light cone is a Beam: both are turned off by hand.)
	local hidden: { BasePart } = {}
	local faded: { [Decal]: number } = {}
	local beams: { Beam } = {}
	local function hide(root: Instance?)
		if not root then
			return
		end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and d.LocalTransparencyModifier < 1 then
				d.LocalTransparencyModifier = 1
				table.insert(hidden, d)
			elseif d:IsA("Decal") then -- Texture is a Decal
				faded[d] = d.Transparency
				d.Transparency = 1
			end
		end
	end
	keep(function()
		for d, t in faded do
			d.Transparency = t
		end
	end)
	hide(room)
	local lamp = scene:FindFirstChild("Lamp")
	if lamp then
		for _, name in look.lampBody do
			local p = lamp:FindFirstChild(name)
			if p and p:IsA("BasePart") then
				p.LocalTransparencyModifier = 1
				table.insert(hidden, p)
			end
		end
	end
	if lamp then
		for _, d in lamp:GetDescendants() do
			if d:IsA("Beam") and d.Enabled then
				d.Enabled = false
				table.insert(beams, d)
			end
		end
	end
	keep(function()
		for _, p in hidden do
			p.LocalTransparencyModifier = 0
		end
		for _, b in beams do
			b.Enabled = true
		end
	end)

	-- 5. the lights lit to the painting; the reveal in the tier's colour
	local tierColor = CaseConfig.tierColors[info.tier] or Color3.new(1, 1, 1)
	for _, d in scene:GetDescendants() do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 5) == "Case_" then
			local l = d:FindFirstChild("Light")
			local want = look.lights[string.sub(d.Name, 6)]
			if l and l:IsA("Light") and want then
				local oldColor, oldBase = l.Color, l:GetAttribute("BaseBrightness")
				local oldRange = (l :: any).Range
				l.Color = if want.tier then want.color:Lerp(tierColor, want.tier) else want.color
				l:SetAttribute("BaseBrightness", want.base)
				l.Brightness = 0
				if want.range then
					(l :: any).Range = want.range
				end
				keep(function()
					l.Color = oldColor
					l:SetAttribute("BaseBrightness", oldBase)
					;(l :: any).Range = oldRange
				end)
			end
		end
	end
	-- The exposure the paintings were corrected for, and a lighter focus
	-- blur than the opening's own (the concepts keep the room readable).
	local exposure = Lighting.ExposureCompensation
	Lighting.ExposureCompensation = look.exposure
	keep(function()
		Lighting.ExposureCompensation = exposure
	end)
	local dof = Lighting:FindFirstChild("Case_DOF")
	if dof and dof:IsA("DepthOfFieldEffect") then
		local far, radius = dof.FarIntensity, dof.InFocusRadius
		dof.FarIntensity, dof.InFocusRadius = look.dof.far, look.dof.radius
		keep(function()
			dof.FarIntensity, dof.InFocusRadius = far, radius
		end)
	end
	local cc = Lighting:FindFirstChild("Case_Color")
	if cc and cc:IsA("ColorCorrectionEffect") then
		local b, sat = cc.Brightness, cc.Saturation
		cc.Brightness, cc.Saturation = look.grade.brightness, look.grade.saturation
		keep(function()
			cc.Brightness, cc.Saturation = b, sat
		end)
	end
	local cfg = opening.Config
	local old: { [string]: any } = {}
	for k, v in look.config do
		old[k] = cfg[k]
		cfg[k] = v
	end
	keep(function()
		for k, v in old do
			cfg[k] = v
		end
	end)

	-- 6. metal that reads as metal: the box's fittings, the swatch in the drop's own paint
	local swatch = scene:FindFirstChild("Swatch")
	local saved: { [BasePart]: { Enum.Material | Color3 | number } } = {}
	local function dress(p: BasePart, mat: Enum.Material, col: Color3, refl: number)
		saved[p] = { p.Material, p.Color, p.Reflectance }
		p.Material, p.Color, p.Reflectance = mat, col, refl
	end
	local walls = toolbox:FindFirstChild(look.skirt.part, true)
	if walls and walls:IsA("BasePart") then
		for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
			local g = surface(walls, face, Vector2.new(64, 64))
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.BackgroundColor3 = Color3.new(0, 0, 0)
			f.Size = UDim2.fromScale(1, 1)
			f.Parent = g
			local grad = Instance.new("UIGradient")
			grad.Rotation = 90
			grad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(look.skirt.start, 1),
				NumberSequenceKeypoint.new(1, look.skirt.dark),
			})
			grad.Parent = f
			keep(function()
				g:Destroy()
			end)
		end
	end
	for _, d in toolbox:GetDescendants() do
		if d:IsA("MeshPart") and not d:FindFirstChildOfClass("SurfaceAppearance") then
			dress(d, look.fittings.material, look.fittings.color, 0)
		end
	end
	local looks: { SurfaceAppearance } = {}
	local faces: { { gui: SurfaceGui, part: BasePart } } = {}
	if swatch then
		for _, d in swatch:GetDescendants() do
			if d:IsA("MeshPart") then
				local sa = d:FindFirstChildOfClass("SurfaceAppearance")
				if sa then
					sa.Parent = nil
					table.insert(looks, sa)
					keep(function()
						sa.Parent = d
					end)
				end
				dress(d, look.swatch.material, look.swatch.color, 0)
				for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
					local g = surface(d, face, look.swatch.canvas)
					g.Enabled = false
					table.insert(faces, { gui = g, part = d :: BasePart })
					keep(function()
						g:Destroy()
					end)
					g.LightInfluence = look.swatch.lightInfluence
					g.Brightness = look.swatch.brightness
					-- A paint shows as its colour under the chrome's reflections
					-- (tinting the chrome alone turned dark paints into a flat
					-- black shape); no paint leaves it silver.
					local P = look.swatch.paint
					if info.color then
						local under = Instance.new("Frame")
						under.BorderSizePixel = 0
						under.BackgroundColor3 = info.color
						under.Size = UDim2.fromScale(1, 1)
						under.Parent = g
						local round = Instance.new("UICorner")
						round.CornerRadius = UDim.new(look.swatch.glow.corner, 0)
						round.Parent = under
					end
					local img = picture(look.swatch.face, Vector2.zero, look.swatch.canvas, g)
					if info.color then
						img.ImageColor3 = info.color:Lerp(Color3.new(1, 1, 1), P.toward)
						img.ImageTransparency = P.see
					end
					local G = look.swatch.glow
					local glow = Instance.new("Frame")
					glow.BorderSizePixel = 0
					glow.BackgroundColor3 = G.color
					glow.Size = UDim2.fromScale(1, 1)
					glow.Parent = g
					local corner = Instance.new("UICorner")
					corner.CornerRadius = UDim.new(G.corner, 0)
					corner.Parent = glow
					local grad = Instance.new("UIGradient")
					grad.Rotation = 90
					grad.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(G.from, 1),
						NumberSequenceKeypoint.new(1, G.alpha),
					})
					grad.Parent = glow
				end
			end
		end
	end
	local faceConn = RunService.RenderStepped:Connect(function()
		for _, f in faces do
			f.gui.Enabled = f.part.LocalTransparencyModifier < 1
		end
	end)
	keep(function()
		faceConn:Disconnect()
	end)
	keep(function()
		for p, s in saved do
			p.Material, p.Color, p.Reflectance = s[1] :: Enum.Material, s[2] :: Color3, s[3] :: number
		end
	end)

	-- 7. the workshop as the sky the metal reflects
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local mine = Instance.new("Sky")
	mine.Name = "CaseLook_Sky"
	local F = look.sky
	mine.SkyboxFt, mine.SkyboxBk, mine.SkyboxLf = asset(F.ft), asset(F.bk), asset(F.lf)
	mine.SkyboxRt, mine.SkyboxUp, mine.SkyboxDn = asset(F.rt), asset(F.up), asset(F.dn)
	mine.CelestialBodiesShown = false
	mine.StarCount = 0
	if sky then
		sky.Parent = nil
	end
	mine.Parent = Lighting
	keep(function()
		mine:Destroy()
		if sky then
			sky.Parent = Lighting
		end
	end)

	return function()
		for i = #undo, 1, -1 do
			undo[i]()
		end
		table.clear(undo)
	end
end

return CaseLook
