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
--   * the sun stands in for the lamp while the case plays (2026-11-19): this
--     place's lamps light without regard to the way a surface faces, so the
--     box had no lit side; the sun gives it one, and real highlights.
--   * the swatch is a polished sample chip of the drop itself: the drop drawn
--     flat as the store's tiles draw it, under a polished pillow's gloss (a
--     flat card has nothing round to catch light with), a band of light
--     crossing it as it turns; and the sky is swapped for faces cut from the
--     painting, so the latches reflect a workshop.
-- What moves with the timeline (light, sparks, sounds, fades) is CaseFx.
-- Everything is put back by the function `enter` returns.
-- Numbers: CaseConfig.look; how the layers were made: TUNING.md "The case room".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local CaseLook = {}
local fetched = false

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
	add(look.swatch.hi)
	add(look.swatch.lo)
	add(look.glow)
	add(CaseConfig.show.vignette.image)
	for _, id in CaseConfig.show.images do
		add(id)
	end
	-- (a sound is fetched through a Sound: its id alone is asked for as a picture)
	local voices = Instance.new("Folder")
	for _, d in CaseConfig.show.sounds do
		local snd = Instance.new("Sound")
		snd.SoundId = "rbxassetid://" .. tostring(d.id)
		snd.Parent = voices
		table.insert(ids, snd)
	end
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
	fetched = true
end)

-- Whether the look's pictures have been fetched (CaseFx holds the screen
-- black until they are, or its patience runs out).
function CaseLook.fetched(): boolean
	return fetched
end

-- tier: the drop's; item: the drop itself (a CosmeticsConfig item), drawn on
-- the swatch.
export type Info = { tier: string, item: any? }
-- What CaseFx needs of the look it plays in.
export type Stage = { folder: Folder, toolbox: Model, benchY: number, tierColor: Color3 }

local function asset(id: number): string
	return "rbxassetid://" .. tostring(id)
end

-- A wall picture reaches this many canvas pixels past its panel's edge, and
-- the strip that carries a wall on past the painting's right edge is the
-- painting's last this many pixels (see `wall`).
local BLEED = 1
local PAD_PIXELS = 96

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

-- The drop drawn flat on the chip's face, the way the store's tiles draw it
-- (Garage/Looks/ItemArt; that one lays out in screen pixels, this in the
-- face's own). Returns how much of the pillow's gloss the drop takes
-- (highlights, shade): a matte finish all but none.
local function chipArt(face: Frame, item: any?): (number, number)
	local S = CaseConfig.look.swatch
	local function dots(n: number, color: Color3, aspect: number)
		face.BackgroundColor3 = S.plate
		local wide = math.min(0.62, 0.86 / (n * aspect + (n - 1) * 0.12))
		for i = 1, n do
			local d = Instance.new("Frame")
			d.BorderSizePixel = 0
			d.BackgroundColor3 = color
			d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.SizeConstraint = Enum.SizeConstraint.RelativeXX
			d.Size = UDim2.fromScale(wide * aspect, wide)
			d.Position = UDim2.fromScale(0.5 + (i - (n + 1) / 2) * wide * aspect * 1.14, 0.5)
			local round = Instance.new("UICorner")
			round.CornerRadius = UDim.new(0.5, 0)
			round.Parent = d
			local edge = Instance.new("UIStroke")
			edge.Color = Color3.new(0, 0, 0)
			edge.Transparency = 0.45
			edge.Thickness = 6
			edge.Parent = d
			d.Parent = face
		end
	end
	local c = item and item.category
	if not item then
		face.BackgroundColor3 = Color3.fromRGB(200, 200, 206) -- no drop known: silver, as it was
	elseif c == "paint" then
		face.BackgroundColor3 = item.color or S.neutral
	elseif c == "finish" then
		local h, sat, v = S.neutral:ToHSV()
		face.BackgroundColor3 = Color3.fromHSV(h, sat * (1 - (item.desaturate or 0)), v * (1 - (item.darken or 0)))
		if item.material ~= Enum.Material.Glass then
			return if item.material then 0.1 else 0.45, 0.6 -- matte; factory
		end
		return math.clamp(0.7 + 2 * (item.reflectance or 0), 0, 1), 1
	elseif (c == "rims" or c == "head" or c == "tail") and item.color then
		dots(1, item.color, 1)
	elseif c == "exhaust" and (item.tips or 0) > 0 and item.tipColor then
		local style = if item.tipStyle then (CosmeticsConfig.render.tipStyles :: any)[item.tipStyle] else nil
		dots(item.tips, item.tipColor, (style and style.tileAspect) or 1)
	elseif c == "decal" and item.stripColor then
		face.BackgroundColor3 = S.plate
		local strip = Instance.new("Frame")
		strip.BorderSizePixel = 0
		strip.BackgroundColor3 = if item.stripColor2 then Color3.new(1, 1, 1) else item.stripColor
		strip.AnchorPoint = Vector2.new(0.5, 0.5)
		strip.Position = UDim2.fromScale(0.5, 0.5)
		strip.Size = UDim2.fromScale(1, 0.3)
		if item.stripColor2 then
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(item.stripColor, item.stripColor2)
			g.Parent = strip
		end
		strip.Parent = face
		if item.text and item.text ~= "" then
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Size = UDim2.fromScale(0.86, 0.6)
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromScale(0.5, 0.5)
			t.Text = item.text
			t.TextColor3 = item.textColor or Color3.new(1, 1, 1)
			t.TextScaled = true
			t.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
			t.Parent = strip
		end
	elseif c == "tint" and item.glassColor and item.glassTransparency then
		face.BackgroundColor3 = Color3.fromRGB(214, 180, 130):Lerp(item.glassColor, 1 - item.glassTransparency) -- the film over sand
	elseif c == "flame" and item.flameCore and item.flameColor then
		face.BackgroundColor3 = Color3.new(1, 1, 1)
		local g = Instance.new("UIGradient")
		g.Rotation = -90
		g.Color = ColorSequence.new(item.flameCore, item.flameColor)
		g.Parent = face
	else
		face.BackgroundColor3 = S.plate
	end
	return 1, 1
end

function CaseLook.enter(scene: Instance, opening: any, info: Info): (() -> (), Stage?)
	local look = CaseConfig.look
	local undo: { () -> () } = {}
	local function keep(fn: () -> ())
		table.insert(undo, fn)
	end

	local toolbox = scene:FindFirstChild("Toolbox") :: Model?
	local room = scene:FindFirstChild("Room")
	local bench = room and room:FindFirstChild("BenchTop") :: BasePart?
	if not toolbox or not bench then
		return function() end, nil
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
	-- left, so the first column sits at the +X end. Past the last column a
	-- narrow panel of its own carries the painting's last `PAD_PIXELS` on for
	-- `rightPad` frame widths, for screens wider than the painting's frame and
	-- the hold's drift. (Until 2026-11-19 the last column itself was stretched
	-- that much wider, so its picture was a third wider than painted and
	-- softer for it: and that column starts exactly at the painted shelf's
	-- post, so everything right of the post read as one flat rectangle, "a gap
	-- where the effects dont apply over" to the owner. It was not the order
	-- the panels are drawn in: with that panel off, or half as wide, or
	-- changed places with its neighbour, the show's ring lay over the bench
	-- the same.)
	-- A picture is laid a pixel past its canvas all round: at a panel's very
	-- edge it fades to clear, and two such edges side by side showed the dark
	-- backstop between them as a thin line down the room.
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
			local x = left - (k - 1) * colW - colW / 2
			local col = part(name .. k, Vector3.new(colW, height, 0.1), panelCF * CFrame.new(x, 0, 0), folder)
			local g = surface(col, Enum.NormalId.Front, Vector2.new(tw, c.H - W.top))
			g.Brightness = W.brightness
			for r = 1, rows do
				picture(W.tiles[r][k], Vector2.new(-BLEED, (r - 1) * tr - (if r == 1 then BLEED else 0)), Vector2.new(tw + 2 * BLEED, tr + (if r == 1 or r == rows then BLEED else 0)), g)
			end
		end
		if W.rightPad > 0 then
			local w = W.rightPad * unitW
			local pad = part(name .. "Pad", Vector3.new(w, height, 0.1), panelCF * CFrame.new(left - cols * colW - w / 2, 0, 0), folder)
			local g = surface(pad, Enum.NormalId.Front, Vector2.new(PAD_PIXELS, c.H - W.top))
			g.Brightness = W.brightness
			for r = 1, rows do
				local p = picture(W.tiles[r][cols], Vector2.new(-BLEED, (r - 1) * tr), Vector2.new(PAD_PIXELS + 2 * BLEED, tr), g)
				p.ImageRectOffset = Vector2.new(tw - PAD_PIXELS, 0)
				p.ImageRectSize = Vector2.new(PAD_PIXELS, tr)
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

	-- 3c. warm halos on the painted lamp and window: where the painting draws
	-- them, a little in front of it. (The effects that move with the timeline
	-- are CaseFx.)
	for _, h in look.halos do
		local unitH = 2 * h.depth * th
		local unitW = unitH * look.camera.aspect
		local u, v = (h.x - c.x) / c.w, (h.y - c.y) / c.h
		local at = cam.Position + cam.LookVector * h.depth + cam.RightVector * (u - 0.5) * unitW - cam.UpVector * (v - 0.5) * unitH
		local anchorPart = part("Halo", Vector3.new(0.2, 0.2, 0.2), CFrame.new(at), folder)
		local b = Instance.new("BillboardGui")
		b.Size = UDim2.new(h.size, 0, h.size, 0)
		b.LightInfluence = 0
		b.Brightness = 1
		b.Adornee = anchorPart
		b.Parent = anchorPart
		local img = Instance.new("ImageLabel")
		img.BackgroundTransparency = 1
		img.Size = UDim2.fromScale(1, 1)
		img.Image = asset(look.glow)
		img.ImageColor3 = h.color
		img.ImageTransparency = h.alpha
		img.Parent = b
	end

	-- 4. the place's own room and lamp body hidden
	-- (LocalTransparencyModifier hides a part but not its Textures, and the
	-- lamp's light cone is a Beam: both are turned off by hand.)
	-- (A hidden part still shadows the sun: its CastShadow goes too.)
	local hidden: { BasePart } = {}
	local shadowed: { BasePart } = {}
	local faded: { [Decal]: number } = {}
	local beams: { Beam } = {}
	local function hide(root: Instance?)
		if not root then
			return
		end
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") then
				if d.LocalTransparencyModifier < 1 then
					d.LocalTransparencyModifier = 1
					table.insert(hidden, d)
				end
				if d.CastShadow then
					d.CastShadow = false
					table.insert(shadowed, d)
				end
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
				if p.CastShadow then
					p.CastShadow = false
					table.insert(shadowed, p)
				end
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
		for _, p in shadowed do
			p.CastShadow = true
		end
		for _, b in beams do
			b.Enabled = true
		end
	end)

	-- 5. the lights lit to the painting; the reveal in the tier's colour
	local tierColor = CaseConfig.tierColors[info.tier] or Color3.new(1, 1, 1)
	local tierHue, tierSat = tierColor:ToHSV()
	local lightColor = Color3.fromHSV(tierHue, math.min(1, tierSat * CaseConfig.show.saturate), 1)
	for _, d in scene:GetDescendants() do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 5) == "Case_" then
			local l = d:FindFirstChild("Light")
			local want = look.lights[string.sub(d.Name, 6)]
			if l and l:IsA("Light") and want then
				local oldColor, oldBase = l.Color, l:GetAttribute("BaseBrightness")
				local oldRange = (l :: any).Range
				l.Color = if want.tier then want.color:Lerp(lightColor, want.tier) else want.color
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
	-- The sun where the lamp hangs (look.sun; its hour and strength are in
	-- look.config, which CaseOpening sets and puts back with its own).
	do
		local latitude, shift = Lighting.GeographicLatitude, Lighting.ColorShift_Top
		Lighting.GeographicLatitude = look.sun.latitude
		Lighting.ColorShift_Top = look.sun.color
		keep(function()
			Lighting.GeographicLatitude, Lighting.ColorShift_Top = latitude, shift
		end)
		if RunService:IsStudio() then
			task.delay(0.5, function() -- once CaseOpening has set the hour
				local to = base:VectorToObjectSpace(Lighting:GetSunDirection())
				if folder.Parent and to:Dot(look.sun.to.Unit) < 0.996 then
					warn(`[CaseLook] the sun stands at {to}, not {look.sun.to.Unit}: find its hour and latitude again (CaseConfig.look.sun)`)
				end
			end)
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
	local faces: { { gui: SurfaceGui, part: BasePart, band: UIGradient, sign: number } } = {}
	local SW = look.swatch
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
				dress(d, SW.material, SW.color, 0)
				for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
					local g = surface(d, face, SW.canvas)
					g.Enabled = false
					g.Brightness = SW.brightness
					keep(function()
						g:Destroy()
					end)
					local function round(of: Instance)
						local r = Instance.new("UICorner")
						r.CornerRadius = UDim.new(SW.corner, 0)
						r.Parent = of
					end
					-- the drop, flat
					local art = Instance.new("Frame")
					art.Name = "Drop"
					art.BorderSizePixel = 0
					art.Size = UDim2.fromScale(1, 1)
					art.ClipsDescendants = true
					art.Parent = g
					round(art)
					local shine, shade = chipArt(art, info.item)
					-- the pillow's gloss over it
					local lo = picture(SW.lo, Vector2.zero, SW.canvas, g)
					lo.ImageTransparency = 1 - shade
					local hi = picture(SW.hi, Vector2.zero, SW.canvas, g)
					hi.ImageTransparency = 1 - shine
					-- the box's light caught on its lower edge
					local glow = Instance.new("Frame")
					glow.BorderSizePixel = 0
					glow.BackgroundColor3 = lightColor
					glow.Size = UDim2.fromScale(1, 1)
					glow.Parent = g
					round(glow)
					local grad = Instance.new("UIGradient")
					grad.Rotation = 90
					grad.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(SW.glow.from, 1),
						NumberSequenceKeypoint.new(1, 1 - SW.glow.alpha),
					})
					grad.Parent = glow
					-- a band of light that crosses as the chip turns
					local sheen = Instance.new("Frame")
					sheen.BorderSizePixel = 0
					sheen.BackgroundColor3 = Color3.new(1, 1, 1)
					sheen.Size = UDim2.fromScale(1, 1)
					sheen.Parent = g
					round(sheen)
					local band = Instance.new("UIGradient")
					band.Rotation = 18
					local wd = SW.sheen.width
					band.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5 - wd, 1),
						NumberSequenceKeypoint.new(0.5, 1 - SW.sheen.alpha * shine),
						NumberSequenceKeypoint.new(0.5 + wd, 1),
						NumberSequenceKeypoint.new(1, 1),
					})
					band.Parent = sheen
					table.insert(faces, { gui = g, part = d :: BasePart, band = band, sign = if face == Enum.NormalId.Front then 1 else -1 })
				end
			end
		end
	end
	local faceConn = RunService.RenderStepped:Connect(function()
		local eye = workspace.CurrentCamera.CFrame
		for _, f in faces do
			local shown = f.part.LocalTransparencyModifier < 1
			f.gui.Enabled = shown
			if shown then
				-- how far the face is turned from the eye, sideways: the band rides it
				local n = f.part.CFrame.LookVector * f.sign
				local to = (eye.Position - f.part.Position).Unit
				local turn = math.atan2(n:Dot(eye.RightVector), math.max(n:Dot(to), 0.05))
				f.band.Offset = Vector2.new(math.clamp(turn * SW.sheen.perRadian * f.sign, -1.2, 1.2), 0)
			end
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
	end, { folder = folder, toolbox = toolbox, benchY = benchY, tierColor = lightColor }
end

return CaseLook
