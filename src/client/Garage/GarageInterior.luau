--!strict
-- The garage's interior look (GarageThemes): the display bay's dressing,
-- built on this client over the server's shell, and the grading the view
-- brings while it is open (the studio sky the paint reflects, ambient, bloom,
-- colour, depth of field). Built on every client, so every player sees the
-- same room; nothing here replicates or collides.
--
-- GarageView calls apply() when it finds the garage, viewOpen()/viewClose()
-- around the view, lights() for the view's lights, and shadow() for the soft
-- shadow under the turntable car.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ContentProvider = game:GetService("ContentProvider")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local Sky = require(script.Parent.Parent:WaitForChild("Sky"))

local GarageInterior = {}

export type Garage = { folder: Folder, viewFrame: CFrame, turntable: BasePart }

local FOLDER = "GarageTheme"
local GRADE = "GarageGrade"
local FOCUS = "GarageFocus"
local FOCUS_STEP = "GarageFocusStep"
local FONT = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)

local current: Garage? = nil
-- The studio skies whose three images have loaded (see GarageThemes.skies).
local skyReady: { [string]: boolean } = {}
local built: Folder? = nil
local themeId = GarageThemes.resolve(nil)
-- Shell parts this look hides or restyles, with what they were, so another
-- look (or none) puts them back.
type Saved = { part: BasePart, transparency: number, color: Color3, material: Enum.Material, reflectance: number, guis: { [SurfaceGui]: boolean } }
local saved: { [BasePart]: Saved } = {}
local floorParts: { BasePart } = {}
local viewOpen = false
-- The look built in place of the player's (GarageInterior.force), or nil.
local forced: string? = nil
-- What a look shows only while the view is open (what stands outside
-- Sundown's doors) and only while it is shut (the doors' shutters), each
-- kept out of the tree the rest of the time; and the shell's parts it hides
-- for the view alone, with what they were.
local viewOnly: Folder? = nil
local shutOnly: Folder? = nil
type ViewHidden = { transparency: number, castShadow: boolean, guis: { [SurfaceGui]: boolean } }
local viewHidden: { [BasePart]: ViewHidden } = {}
-- GarageView's: repaint the interior's painted-on light (bakedScale changed).
local rebake: () -> () = function() end
type SunSaved = { clockTime: number, latitude: number, brightness: number, color: Color3, exposure: number }
type EnvSaved = { ambient: Color3, outdoor: Color3, sky: { [string]: any }?, bloom: { [string]: number }?, atmosphere: { density: number, haze: number }?, sun: SunSaved? }
local envSaved: EnvSaved? = nil
-- A look's sun must stand within this of where its config says (the dot of
-- the two ways, about 5 degrees), or Studio is told: the hour and latitude
-- hold only while the garage faces the way it did when they were found.
local SUN_TRUE = 0.996

local function mps(): number
	return ConfigLoader.current().units.metersPerStud
end

local function theme(): GarageThemes.Theme
	return GarageThemes.themes[themeId]
end

-- A part at view-frame metres: `cf` is the part's centre and turn in the
-- view frame (metres), `sizeM` its size in metres.
local function part(parent: Instance, name: string, sizeM: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local g = current :: Garage
	local s = mps()
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Size = sizeM / s
	p.CFrame = g.viewFrame * CFrame.new(cf.Position / s) * cf.Rotation
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- A box between two corners (view-frame metres).
local function slab(parent: Instance, name: string, a: Vector3, b: Vector3, color: Color3, material: Enum.Material?): Part
	local lo = a:Min(b)
	local hi = a:Max(b)
	return part(parent, name, hi - lo, CFrame.new((lo + hi) / 2), color, material)
end

-- Where a shell part sits in the view frame, metres.
local function viewPos(p: BasePart): Vector3
	local g = current :: Garage
	return g.viewFrame:PointToObjectSpace(p.Position) * mps()
end

------------------------------------------------------------------------
-- The shell: hiding and restyling the server's parts on this client.
------------------------------------------------------------------------

local function remember(p: BasePart): Saved
	local had = saved[p]
	if had then
		return had
	end
	local guis = {}
	for _, c in p:GetChildren() do
		if c:IsA("SurfaceGui") then
			guis[c] = c.Enabled
		end
	end
	local s: Saved = { part = p, transparency = p.Transparency, color = p.Color, material = p.Material, reflectance = p.Reflectance, guis = guis }
	saved[p] = s
	return s
end

local function hide(p: BasePart)
	local s = remember(p)
	p.Transparency = 1
	for gui in s.guis do
		gui.Enabled = false
	end
end

local function restyle(p: BasePart, color: Color3?, material: Enum.Material?, keepGuis: boolean?)
	local s = remember(p)
	if color then
		p.Color = color
	end
	if material then
		p.Material = material
	end
	if not keepGuis then
		for gui in s.guis do
			gui.Enabled = false
		end
	end
end

local function restoreShell()
	for p, s in saved do
		if p.Parent then
			p.Transparency = s.transparency
			p.Color = s.color
			p.Material = s.material
			p.Reflectance = s.reflectance
			for gui, enabled in s.guis do
				gui.Enabled = enabled
			end
		end
	end
	table.clear(saved)
	table.clear(floorParts)
end

-- The display bay's own parts of the shell (left of the column line).
local function inDisplayBay(p: BasePart): boolean
	local r = GarageThemes.room
	local v = viewPos(p)
	return v.X < r.splitX - 0.25 and v.Z > r.backZ - 1 and v.Z < r.frontZ + 1
end

local function shellFor(t: GarageThemes.Theme)
	local g = current :: Garage
	local folder = g.folder
	local ring = folder:FindFirstChild("TurntableRing", true)
	if ring and ring:IsA("BasePart") and t.colors.ring then
		-- Lit amber in the studios; Sundown's is a steel rim.
		restyle(ring, t.colors.ring, if t.kind == "sundown" or t.kind == "showroom" then Enum.Material.Metal else Enum.Material.Neon)
	end
	if t.colors.plate then
		restyle(g.turntable, t.colors.plate, Enum.Material.Metal, true)
	end
	if t.kind == "workshop" then
		return
	end
	if t.kind == "sundown" or t.kind == "showroom" then
		-- The whole display bay is this look's: the photo backdrop, the strip
		-- fittings and the shell's dressing there go (its own walls, lamps
		-- and props stand in their place).
		for _, name in { "Backdrop", "BackdropCove" } do
			local p = folder:FindFirstChild(name, true)
			if p and p:IsA("BasePart") then
				hide(p)
			end
		end
		for _, fname in { "Strips", "Dressing" } do
			local f = folder:FindFirstChild(fname)
			if f then
				for _, d in f:GetDescendants() do
					if d:IsA("BasePart") and inDisplayBay(d) then
						hide(d)
					end
				end
			end
		end
		return
	end
	if t.kind == "cozy" then
		-- The real workshop: the photo backdrop goes so its back wall shows,
		-- and the strip fittings glow low and warm (or sit dark) instead of
		-- lighting the room flat.
		for _, name in { "Backdrop", "BackdropCove" } do
			local p = folder:FindFirstChild(name, true)
			if p and p:IsA("BasePart") then
				hide(p)
			end
		end
		local strips = folder:FindFirstChild("Strips")
		if strips and t.colors.strip then
			for _, d in strips:GetDescendants() do
				if d:IsA("BasePart") and d.Name == "StripLens" then
					restyle(d, t.colors.strip, Enum.Material.Neon, true)
					d.Transparency = 0.15
				end
			end
		end
		return
	end
	-- Studio and Gallery dress the whole display bay: the shell's backdrop,
	-- the workshop's strip fittings and the display bay's dressing go.
	for _, name in { "Backdrop", "BackdropCove" } do
		local p = folder:FindFirstChild(name, true)
		if p and p:IsA("BasePart") then
			hide(p)
		end
	end
	for _, fname in { "Strips", "Dressing" } do
		local f = folder:FindFirstChild(fname)
		if f then
			for _, d in f:GetDescendants() do
				if d:IsA("BasePart") and inDisplayBay(d) then
					hide(d)
				end
			end
		end
	end
end

------------------------------------------------------------------------
-- The dressing.
------------------------------------------------------------------------

-- The floor and the room's skin: a slab over the shell's floor, panels just
-- inside its walls and under its roof, so the shell does not show.
local function skin(f: Folder, t: GarageThemes.Theme, wallColor: Color3)
	local r = GarageThemes.room
	local c = t.colors
	local top = r.floorY + 0.012
	local fl = slab(f, "ThemeFloor", Vector3.new(r.leftX, top - 0.02, r.backZ), Vector3.new(r.splitX, top, r.frontZ), c.floor)
	fl.Reflectance = t.floorReflect
	table.insert(floorParts, fl)
	local inset = 0.03
	slab(f, "ThemeWall", Vector3.new(r.leftX, r.floorY, r.backZ + inset), Vector3.new(r.splitX, r.ceilingY, r.backZ + inset + 0.02), wallColor)
	slab(f, "ThemeWall", Vector3.new(r.leftX + inset, r.floorY, r.backZ), Vector3.new(r.leftX + inset + 0.02, r.ceilingY, r.frontZ), wallColor)
	-- The front wall round the open door.
	local fz = r.frontZ - inset
	local hw = r.door.halfWidthM
	slab(f, "ThemeWall", Vector3.new(r.leftX, r.floorY, fz), Vector3.new(-hw, r.ceilingY, fz - 0.02), wallColor)
	slab(f, "ThemeWall", Vector3.new(hw, r.floorY, fz), Vector3.new(r.splitX, r.ceilingY, fz - 0.02), wallColor)
	slab(f, "ThemeWall", Vector3.new(-hw, r.door.heightM, fz), Vector3.new(hw, r.ceilingY, fz - 0.02), wallColor)
	slab(f, "ThemeCeiling", Vector3.new(r.leftX, r.ceilingY, r.backZ), Vector3.new(r.splitX, r.ceilingY + 0.02, r.frontZ), c.ceiling)
end

-- A honeycomb of LED bars over the turntable (flat-topped hexagons, edge
-- `edgeM`), clipped to the rectangle, hung at y. The look of a detailing
-- studio's ceiling.
local function honeycomb(f: Folder, x0: number, x1: number, z0: number, z1: number, y: number, edgeM: number, barM: number, color: Color3): number
	local edges: { [string]: { Vector3 } } = {}
	local w = 1.5 * edgeM
	local h = math.sqrt(3) * edgeM
	local function key(p: Vector3): string
		return string.format("%.2f,%.2f", p.X, p.Z)
	end
	local col = 0
	local cx = x0 + edgeM
	while cx <= x1 - edgeM + 1e-6 do
		local offset = if col % 2 == 1 then h / 2 else 0
		local cz = z0 + h / 2 + offset
		while cz <= z1 - h / 2 + 1e-6 do
			local corners = {}
			for i = 0, 5 do
				local a = math.rad(60 * i)
				table.insert(corners, Vector3.new(cx + edgeM * math.cos(a), y, cz + edgeM * math.sin(a)))
			end
			for i = 1, 6 do
				local a, b = corners[i], corners[i % 6 + 1]
				local k1, k2 = key(a), key(b)
				local k = if k1 < k2 then k1 .. "|" .. k2 else k2 .. "|" .. k1
				edges[k] = { a, b }
			end
			cz += h
		end
		cx += w
		col += 1
	end
	local n = 0
	for _, e in edges do
		local a, b = e[1], e[2]
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		local bar = part(f, "HexBar", Vector3.new(barM, barM * 0.6, len + barM * 0.6), CFrame.lookAt(mid, b), color, Enum.Material.Neon)
		bar.Transparency = 0.05
		n += 1
	end
	return n
end

-- Text glowing on a wall: a thin board with a SurfaceGui, facing +Z (the
-- room) when on the back wall.
local function wallText(f: Folder, at: Vector3, sizeM: Vector2, text: string, color: Color3, cf: CFrame?)
	local board = part(f, "ThemeSign", Vector3.new(sizeM.X, sizeM.Y, 0.02), cf or CFrame.new(at), color)
	board.Transparency = 1
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Back
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 40
	g.LightInfluence = 0
	g.Brightness = 1.4
	g.Parent = board
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Text = text
	label.TextScaled = true
	label.FontFace = FONT
	label.TextColor3 = color
	label.Parent = g
end

-- A part turned so a Cylinder (its axis along X) stands upright.
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90))

local function cylinder(parent: Instance, name: string, diameterM: number, heightM: number, at: Vector3, color: Color3, material: Enum.Material?): Part
	local p = part(parent, name, Vector3.new(heightM, diameterM, diameterM), CFrame.new(at) * UPRIGHT, color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A hanging enamel lamp: cord to the ceiling, a wide shallow shade, a cap,
-- and the bulb glowing under the rim (Neon, so it blooms) when lit.
local function pendant(f: Folder, pd: GarageThemes.Pendant, c: { [string]: Color3 })
	local r = GarageThemes.room
	local at = pd.positionM
	slab(f, "LampCord", Vector3.new(at.X - 0.006, at.Y + 0.12, at.Z - 0.006), Vector3.new(at.X + 0.006, r.ceilingY + 0.3, at.Z + 0.006), c.cord)
	cylinder(f, "LampCap", 0.14, 0.1, at + Vector3.new(0, 0.1, 0), c.shade, Enum.Material.Metal)
	cylinder(f, "LampShade", 0.5, 0.16, at, c.shade, Enum.Material.Metal)
	-- The shade's flared rim, a little wider and thinner.
	cylinder(f, "LampShade", 0.56, 0.03, at - Vector3.new(0, 0.08, 0), c.shade, Enum.Material.Metal)
	local bulb = part(f, "LampBulb", Vector3.new(0.12, 0.12, 0.12), CFrame.new(at - Vector3.new(0, 0.1, 0)), c.bulb, if pd.brightness > 0 then Enum.Material.Neon else Enum.Material.Glass)
	bulb.Shape = Enum.PartType.Ball
end

-- The back wall of a working shop: a pegboard of tools, a steel shelf of oil
-- cans and boxes, a clock.
local function shopWall(f: Folder, c: { [string]: Color3 })
	local r = GarageThemes.room
	-- The brick face over the shell's back wall, then everything in front.
	if c.brick then
		local brick = slab(f, "Brick", Vector3.new(r.leftX, r.floorY, r.backZ + 0.03), Vector3.new(r.splitX, r.ceilingY, r.backZ + 0.05), c.brick, Enum.Material.Brick)
		brick.CastShadow = false
	end
	local z = r.backZ + 0.07
	-- Pegboard, 2 m by 1.2 m, and its tools hung on it.
	local px, py = -3.9, 1.0
	slab(f, "Pegboard", Vector3.new(px - 1.0, py, z), Vector3.new(px + 1.0, py + 1.2, z + 0.02), c.pegboard)
	local tz = z + 0.04
	local function tool(x: number, y: number, w: number, h: number, col: Color3)
		slab(f, "Tool", Vector3.new(px + x - w / 2, py + y, tz - 0.01), Vector3.new(px + x + w / 2, py + y + h, tz + 0.01), col, Enum.Material.Metal)
	end
	-- Spanners, longest first.
	tool(-0.8, 0.25, 0.04, 0.42, c.tool)
	tool(-0.7, 0.3, 0.04, 0.36, c.tool)
	tool(-0.6, 0.35, 0.035, 0.3, c.tool)
	tool(-0.5, 0.4, 0.03, 0.25, c.tool)
	-- A hammer.
	tool(-0.15, 0.3, 0.05, 0.5, c.tool)
	tool(-0.15, 0.72, 0.24, 0.08, c.tool)
	-- Screwdrivers with red handles.
	for i, x in { 0.2, 0.32, 0.44 } do
		local len = 0.3 - (i - 1) * 0.04
		tool(x, 0.3, 0.025, len, c.tool)
		tool(x, 0.3 + len, 0.05, 0.14, c.toolRed)
	end
	-- A rack of sockets.
	for _, y in { 0.25, 0.45, 0.65 } do
		tool(0.75, y, 0.3, 0.06, c.tool)
	end
	-- A steel shelf, 1.6 m wide, three boards of cans and boxes.
	local sx, sw, sd = 3.4, 1.6, 0.45
	for _, ux in { sx - sw / 2, sx + sw / 2 } do
		slab(f, "ShelfPost", Vector3.new(ux - 0.025, r.floorY, z), Vector3.new(ux + 0.025, 2.0, z + sd), c.shelf, Enum.Material.Metal)
	end
	local rng = Random.new(4127)
	local cans = { c.can1, c.can2, c.can3, c.can4 }
	for _, y in { 0.35, 1.0, 1.65 } do
		slab(f, "ShelfBoard", Vector3.new(sx - sw / 2, y - 0.03, z), Vector3.new(sx + sw / 2, y, z + sd), c.shelf, Enum.Material.Metal)
		local x = sx - sw / 2 + 0.12
		while x < sx + sw / 2 - 0.12 do
			if rng:NextNumber() < 0.25 then
				-- A cardboard box.
				local bw = 0.3
				slab(f, "ShelfBox", Vector3.new(x, y, z + 0.06), Vector3.new(x + bw, y + 0.24, z + 0.4), Color3.fromRGB(150, 112, 74))
				x += bw + 0.06
			else
				local h = 0.16 + rng:NextNumber() * 0.1
				cylinder(f, "OilCan", 0.11, h, Vector3.new(x + 0.06, y + h / 2, z + 0.2), cans[rng:NextInteger(1, #cans)], Enum.Material.SmoothPlastic)
				x += 0.15
			end
		end
	end
	-- A plain wall clock.
	local clock = part(f, "Clock", Vector3.new(0.04, 0.36, 0.36), CFrame.new(1.4, 3.6, z + 0.03) * CFrame.Angles(0, math.rad(90), 0), c.clock)
	clock.Shape = Enum.PartType.Cylinder
	slab(f, "ClockHand", Vector3.new(1.39, 3.6, z + 0.06), Vector3.new(1.41, 3.74, z + 0.07), c.tool)
	slab(f, "ClockHand", Vector3.new(1.4, 3.59, z + 0.06), Vector3.new(1.5, 3.61, z + 0.07), c.tool)
end

-- A sign on the back wall: a painted tin sign (lit by the room) or neon
-- tubes (glowing text, blooming).
local function sign(f: Folder, sg: GarageThemes.Sign)
	local at = sg.positionM
	local board = part(f, "ShopSign", Vector3.new(sg.sizeM.X, sg.sizeM.Y, 0.02), CFrame.new(at), sg.background or Color3.new(0, 0, 0))
	if sg.neon then
		board.Transparency = 1
	end
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Back
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 40
	g.LightInfluence = if sg.neon then 0 else 1
	g.Brightness = if sg.neon then 2.2 else 1
	g.Parent = board
	local function label(text: string, y: number, h: number)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromScale(0.06, y)
		l.Size = UDim2.fromScale(0.88, h)
		l.Text = text
		l.TextScaled = true
		l.FontFace = FONT
		l.TextColor3 = sg.color
		l.Parent = g
	end
	if sg.arabic then
		label(sg.text, 0.1, 0.46)
		label(sg.arabic, 0.56, 0.36)
	else
		label(sg.text, 0.05, 0.9)
	end
end

-- Dust drifting in the light over the turntable.
local function dust(f: Folder)
	local box = part(f, "DustVolume", Vector3.new(6, 3, 6), CFrame.new(0, 2, 0.5), Color3.new(1, 1, 1))
	box.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.Rate = 14
	e.Lifetime = NumberRange.new(6, 10)
	e.Speed = NumberRange.new(0.02, 0.08)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new(0.03 / mps())
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.5),
		NumberSequenceKeypoint.new(0.8, 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Color = ColorSequence.new(Color3.fromRGB(255, 220, 170))
	e.LightEmission = 0.3
	e.LightInfluence = 1
	e.Parent = box
end

-- A caged lamp on an arm off the back wall (its light is in lights()).
local function wallLamp(f: Folder, at: Vector3, c: { [string]: Color3 }, lit: boolean)
	local r = GarageThemes.room
	slab(f, "LampArm", Vector3.new(at.X - 0.015, at.Y + 0.1, r.backZ + 0.05), Vector3.new(at.X + 0.015, at.Y + 0.13, at.Z + 0.02), c.cord, Enum.Material.Metal)
	cylinder(f, "LampShade", 0.3, 0.14, at, c.shade, Enum.Material.Metal)
	local bulb = part(f, "LampBulb", Vector3.new(0.09, 0.09, 0.09), CFrame.new(at - Vector3.new(0, 0.08, 0)), c.bulb, if lit then Enum.Material.Neon else Enum.Material.Glass)
	bulb.Shape = Enum.PartType.Ball
end

-- A twin-tube shop light on two chains: a dark steel housing along X, two
-- tubes under it (Neon, so they glow like the bulbs). Its light is in lights().
local function shopLight(f: Folder, sl: GarageThemes.ShopLight, c: { [string]: Color3 })
	local r = GarageThemes.room
	local at = sl.positionM
	local half = sl.lengthM / 2
	for _, dx in { -half + 0.15, half - 0.15 } do
		slab(f, "ShopLightChain", Vector3.new(at.X + dx - 0.008, at.Y + 0.04, at.Z - 0.008), Vector3.new(at.X + dx + 0.008, r.ceilingY + 0.3, at.Z + 0.008), c.cord, Enum.Material.Metal)
	end
	slab(f, "ShopLightHousing", Vector3.new(at.X - half, at.Y, at.Z - 0.11), Vector3.new(at.X + half, at.Y + 0.05, at.Z + 0.11), c.shelf or c.cord, Enum.Material.Metal)
	for _, dz in { -0.05, 0.05 } do
		local tube = part(f, "ShopLightTube", Vector3.new(sl.lengthM - 0.08, 0.035, 0.035), CFrame.new(at + Vector3.new(0, -0.02, dz)), sl.color, if sl.brightness > 0 then Enum.Material.Neon else Enum.Material.Glass)
		tube.Shape = Enum.PartType.Cylinder
	end
end

local function buildCozy(f: Folder, t: GarageThemes.Theme)
	local c = t.colors
	local wl = t.wallLamp
	if wl then
		wallLamp(f, wl.positionM, c, wl.brightness > 0)
	end
	local pendants = t.pendants
	if pendants then
		for _, pd in pendants do
			pendant(f, pd, c)
		end
	end
	for _, sl in t.shopLights or ({} :: { GarageThemes.ShopLight }) do
		shopLight(f, sl, c)
	end
	shopWall(f, c)
	local signs = t.signs
	if signs then
		for _, sg in signs do
			sign(f, sg)
		end
	end
	if t.dust then
		dust(f)
	end
end

local function buildStudio(f: Folder, t: GarageThemes.Theme)
	local r = GarageThemes.room
	local c = t.colors
	skin(f, t, c.wall)
	local bz = r.backZ + 0.06
	-- The back wall: a lighter panel behind the turntable, and either side
	-- of it a tall softbox in a dark frame (the same boxes the studio sky
	-- puts in the paint, so what the car reflects is in the room).
	slab(f, "WallPanel", Vector3.new(-2.4, 0.3, bz), Vector3.new(2.4, r.ceilingY - 0.5, bz + 0.02), c.wallPanel)
	local function softbox(name: string, lo: Vector3, hi: Vector3, frame: Vector3)
		slab(f, name .. "Frame", lo - frame, hi + frame - Vector3.new(0, 0, frame.Z), c.trim)
		local face = slab(f, name, lo, hi, c.softbox, Enum.Material.Neon)
		face.Transparency = 0.35
	end
	for _, x in { -3.6, 3.6 } do
		softbox("Softbox", Vector3.new(x - 0.3, 0.7, bz + 0.03), Vector3.new(x + 0.3, 4.5, bz + 0.06), Vector3.new(0.06, 0.06, 0.03))
	end
	-- The left wall: two more, for the close shots that look that way.
	local lx = r.leftX + 0.06
	for _, z in { -1.4, 3.8 } do
		softbox("Softbox", Vector3.new(lx + 0.03, 0.7, z - 0.3), Vector3.new(lx + 0.06, 4.5, z + 0.3), Vector3.new(0.03, 0.06, 0.06))
	end
	-- An amber cove line where the walls meet the floor: the walls float.
	for _, cove in { { Vector3.new(r.leftX + 0.05, 0, bz), Vector3.new(r.splitX, 0.04, bz + 0.03) }, { Vector3.new(lx, 0, r.backZ), Vector3.new(lx + 0.03, 0.04, r.frontZ - 0.1) } } do
		local line = slab(f, "CoveLed", cove[1], cove[2], c.ring, Enum.Material.Neon)
		line.Transparency = 0.2
	end
	-- The partition to the workshop on the column line: a solid base, smoked
	-- glass to above head height, solid to the ceiling.
	local sx = r.splitX
	slab(f, "PartitionBase", Vector3.new(sx - 0.08, r.floorY, r.backZ), Vector3.new(sx, 1.0, r.frontZ), c.wall)
	local glass = slab(f, "PartitionGlass", Vector3.new(sx - 0.05, 1.0, r.backZ), Vector3.new(sx - 0.03, 3.4, r.frontZ), c.glass, Enum.Material.Glass)
	glass.Transparency = 0.45
	glass.Reflectance = 0.1
	slab(f, "PartitionHead", Vector3.new(sx - 0.08, 3.4, r.backZ), Vector3.new(sx, r.ceilingY, r.frontZ), c.wall)
	slab(f, "PartitionTrim", Vector3.new(sx - 0.1, 0.98, r.backZ), Vector3.new(sx - 0.07, 1.02, r.frontZ), c.trim, Enum.Material.Metal)
	slab(f, "PartitionTrim", Vector3.new(sx - 0.1, 3.38, r.backZ), Vector3.new(sx - 0.07, 3.42, r.frontZ), c.trim, Enum.Material.Metal)
	-- The honeycomb over the turntable. Hung at 4.5 m it filled the top of
	-- the full framing and pressed down on the car; at 5.5 it left the
	-- frame (measured live 2026-11-09). 5.1 keeps its near edge in the top
	-- of the frame.
	honeycomb(f, -3.4, 3.4, -3.0, 3.8, 5.1, 0.55, 0.045, c.led)
	-- The game's name, small and lit, on the panel behind the car.
	wallText(f, Vector3.new(0, 4.25, bz + 0.05), Vector2.new(1.7, 0.46), "HAJWALA", c.ring)
	wallText(f, Vector3.new(0, 3.8, bz + 0.05), Vector2.new(1.0, 0.34), "هجولة", c.led)
end

local function buildGallery(f: Folder, t: GarageThemes.Theme)
	local r = GarageThemes.room
	local c = t.colors
	skin(f, t, c.wall)
	-- The cyclorama: the back wall curves into the floor (a quarter circle
	-- of radius 1.4 m in slats), so the backdrop has no corner line.
	local rad = 1.4
	local n = 8
	local bz = r.backZ + 0.05
	for i = 0, n - 1 do
		local a0 = math.rad(90 * i / n)
		local a1 = math.rad(90 * (i + 1) / n)
		-- Centre of the curve at (y = rad, z = bz + rad); the arc runs from
		-- the floor (a = 0) to the wall (a = 90).
		local p0 = Vector3.new(0, rad - rad * math.cos(a0), bz + rad - rad * math.sin(a0))
		local p1 = Vector3.new(0, rad - rad * math.cos(a1), bz + rad - rad * math.sin(a1))
		local mid = (p0 + p1) / 2
		local len = (p1 - p0).Magnitude + 0.02
		local width = r.splitX - r.leftX
		local centre = Vector3.new((r.leftX + r.splitX) / 2, mid.Y, mid.Z)
		-- -Z along the arc, so the slat's length follows the curve.
		part(f, "Cyc", Vector3.new(width, 0.02, len), CFrame.lookAt(centre, centre + (p1 - p0)), c.wall)
	end
	-- The partition: a plain white wall, so the room is all studio.
	slab(f, "Partition", Vector3.new(r.splitX - 0.08, r.floorY, r.backZ), Vector3.new(r.splitX, r.ceilingY, r.frontZ), c.wall)
	-- The light box: one broad glowing panel over the turntable, framed.
	local y = r.ceilingY - 0.04
	local panel = slab(f, "LightBox", Vector3.new(-3.6, y - 0.03, -3.2), Vector3.new(3.6, y, 4.0), c.led, Enum.Material.Neon)
	panel.Transparency = 0.15
	slab(f, "LightBoxFrame", Vector3.new(-3.75, y - 0.06, -3.35), Vector3.new(3.75, y - 0.03, -3.2), c.trim)
	slab(f, "LightBoxFrame", Vector3.new(-3.75, y - 0.06, 4.0), Vector3.new(3.75, y - 0.03, 4.15), c.trim)
	slab(f, "LightBoxFrame", Vector3.new(-3.75, y - 0.06, -3.2), Vector3.new(-3.6, y - 0.03, 4.0), c.trim)
	slab(f, "LightBoxFrame", Vector3.new(3.6, y - 0.06, -3.2), Vector3.new(3.75, y - 0.03, 4.0), c.trim)
end

------------------------------------------------------------------------
-- Sundown: a brick workshop, its doors open on the evening.
------------------------------------------------------------------------

-- A tyre lying flat, its middle at `at`: stacks are these.
local function tyreFlat(f: Instance, at: Vector3, c: { [string]: Color3 })
	cylinder(f, "Tyre", 0.64, 0.22, at, c.tyre, Enum.Material.Rubber)
	-- Its rim, sunk in the middle.
	cylinder(f, "TyreHub", 0.36, 0.225, at, c.hub, Enum.Material.Metal)
end

local function tyreStack(f: Instance, x: number, z: number, count: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	local rng = Random.new(math.floor(x * 31 + z * 17))
	for i = 1, count do
		-- Not quite in line, as stacked by hand.
		local off = Vector3.new(rng:NextNumber(-0.03, 0.03), 0, rng:NextNumber(-0.03, 0.03))
		tyreFlat(f, Vector3.new(x, r.floorY + 0.012 + 0.22 * (i - 0.5), z) + off, c)
	end
end

-- A chest of drawers on the back wall: its body between x0 and x1, `deep`
-- out from the wall, `rows` drawer fronts with a bright handle each.
local function chest(f: Instance, name: string, x0: number, x1: number, y0: number, y1: number, deep: number, rows: number, body: Color3, c: { [string]: Color3 })
	local r = GarageThemes.room
	local z0 = r.backZ + 0.1
	local z1 = z0 + deep
	slab(f, name, Vector3.new(x0, y0, z0), Vector3.new(x1, y1, z1), body, Enum.Material.Metal)
	local rowH = (y1 - y0 - 0.06) / rows
	for i = 1, rows do
		local ya = y0 + 0.03 + (i - 1) * rowH
		slab(f, name .. "Drawer", Vector3.new(x0 + 0.03, ya + 0.012, z1), Vector3.new(x1 - 0.03, ya + rowH - 0.012, z1 + 0.012), body:Lerp(Color3.new(0, 0, 0), 0.12), Enum.Material.Metal)
		slab(f, name .. "Handle", Vector3.new(x0 + 0.1, ya + rowH - 0.05, z1 + 0.012), Vector3.new(x1 - 0.1, ya + rowH - 0.03, z1 + 0.03), c.handle, Enum.Material.Metal)
	end
end

-- A steel column, floor to ceiling, on a base plate.
local function column(f: Instance, x: number, z: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	slab(f, "SteelColumn", Vector3.new(x - 0.11, r.floorY, z - 0.11), Vector3.new(x + 0.11, r.ceilingY, z + 0.11), c.steel, Enum.Material.Metal)
	slab(f, "SteelColumnBase", Vector3.new(x - 0.19, r.floorY, z - 0.19), Vector3.new(x + 0.19, r.floorY + 0.05, z + 0.19), c.steel, Enum.Material.Metal)
end


------------------------------------------------------------------------
-- A working garage's kit (2026-12-06; the owner, of the indoor rooms: "make
-- some more variations that actually look like a garage/workshop"). View-
-- frame metres; `zb` is the back wall's face, `x1` the door wall's.
------------------------------------------------------------------------

-- A horizontal cylinder (a Cylinder's axis is its X) between a and b.
local function rod(f: Instance, name: string, a: Vector3, b: Vector3, diameterM: number, color: Color3, material: Enum.Material?): Part
	local len = (b - a).Magnitude
	local p = part(f, name, Vector3.new(len, diameterM, diameterM), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.rad(90), 0), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A pegboard on the back wall with its tools hung on it: a row of
-- spanners graded by size, screwdrivers with coloured handles, two hammers,
-- a saw, pliers.
local function toolWall(f: Instance, x0: number, x1: number, y0: number, y1: number, zb: number, c: { [string]: Color3 })
	slab(f, "Pegboard", Vector3.new(x0, y0, zb), Vector3.new(x1, y1, zb + 0.02), c.pegboard, Enum.Material.Cardboard)
	slab(f, "PegboardFrame", Vector3.new(x0 - 0.04, y1, zb), Vector3.new(x1 + 0.04, y1 + 0.04, zb + 0.04), c.wood, Enum.Material.Wood)
	local z = zb + 0.025
	local top = y1 - 0.1
	local x = x0 + 0.14
	for i = 0, 9 do
		local len = 0.12 + i * 0.022
		slab(f, "Spanner", Vector3.new(x - 0.011, top - len, z), Vector3.new(x + 0.011, top, z + 0.014), c.tool, Enum.Material.Metal)
		slab(f, "SpannerJaw", Vector3.new(x - 0.026, top - 0.03, z), Vector3.new(x + 0.026, top, z + 0.016), c.tool, Enum.Material.Metal)
		x += 0.07
	end
	local handles = { c.can1, c.can2, c.can3, c.chestRed, c.can4 }
	for i = 0, 6 do
		local hx = x0 + 0.16 + i * 0.09
		local hy = y0 + 0.62
		slab(f, "DriverShaft", Vector3.new(hx - 0.005, hy - 0.2, z), Vector3.new(hx + 0.005, hy, z + 0.01), c.tool, Enum.Material.Metal)
		slab(f, "DriverHandle", Vector3.new(hx - 0.016, hy, z), Vector3.new(hx + 0.016, hy + 0.11, z + 0.03), handles[i % #handles + 1])
	end
	-- Hammers, a saw, pliers toward the board's right end.
	local rx = x1 - 0.95
	for i = 0, 1 do
		local hx = rx + i * 0.16
		slab(f, "HammerHandle", Vector3.new(hx - 0.013, y0 + 0.25, z), Vector3.new(hx + 0.013, y0 + 0.6, z + 0.025), c.wood, Enum.Material.Wood)
		slab(f, "HammerHead", Vector3.new(hx - 0.06, y0 + 0.6, z), Vector3.new(hx + 0.06, y0 + 0.65, z + 0.035), c.tool, Enum.Material.Metal)
	end
	slab(f, "SawBlade", Vector3.new(rx + 0.36, y0 + 0.3, z), Vector3.new(rx + 0.82, y0 + 0.45, z + 0.006), c.tool, Enum.Material.Metal)
	slab(f, "SawHandle", Vector3.new(rx + 0.24, y0 + 0.3, z), Vector3.new(rx + 0.37, y0 + 0.45, z + 0.03), c.chestRed)
	for _, s in { -1, 1 } do
		part(f, "Pliers", Vector3.new(0.018, 0.2, 0.014), CFrame.new(rx + 0.6 + s * 0.014, y1 - 0.3, z + 0.01) * CFrame.Angles(0, 0, math.rad(8 * s)), c.chestRed)
	end
end

-- A workbench against the back wall: a thick wooden top on steel legs, a
-- shelf under it, a vise at one end, a few things on it.
local function workbench(f: Instance, x0: number, x1: number, zb: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	local d = 0.7
	for _, x in { x0 + 0.05, x1 - 0.05 } do
		for _, z in { zb + 0.06, zb + d - 0.06 } do
			slab(f, "BenchLeg", Vector3.new(x - 0.03, r.floorY, z - 0.03), Vector3.new(x + 0.03, 0.88, z + 0.03), c.shelf, Enum.Material.Metal)
		end
	end
	slab(f, "BenchTop", Vector3.new(x0, 0.88, zb), Vector3.new(x1, 0.95, zb + d), c.wood, Enum.Material.Wood)
	slab(f, "BenchShelf", Vector3.new(x0 + 0.05, 0.2, zb + 0.03), Vector3.new(x1 - 0.05, 0.23, zb + d - 0.03), c.shelf, Enum.Material.Metal)
	-- The vise at the right end, its jaws over the front edge.
	local vx = x1 - 0.35
	slab(f, "ViseBase", Vector3.new(vx - 0.1, 0.95, zb + d - 0.3), Vector3.new(vx + 0.1, 1.02, zb + d - 0.05), c.vise, Enum.Material.Metal)
	slab(f, "ViseBody", Vector3.new(vx - 0.08, 1.02, zb + d - 0.28), Vector3.new(vx + 0.08, 1.14, zb + d + 0.06), c.vise, Enum.Material.Metal)
	rod(f, "ViseScrew", Vector3.new(vx, 1.06, zb + d + 0.06), Vector3.new(vx, 1.06, zb + d + 0.2), 0.025, c.tool, Enum.Material.Metal)
	rod(f, "ViseBar", Vector3.new(vx - 0.1, 1.06, zb + d + 0.2), Vector3.new(vx + 0.1, 1.06, zb + d + 0.2), 0.018, c.tool, Enum.Material.Metal)
	-- On the top: a toolbox, a can, a rag; under it two cartons.
	slab(f, "Toolbox", Vector3.new(x0 + 0.15, 0.95, zb + 0.12), Vector3.new(x0 + 0.65, 1.15, zb + 0.4), c.chestRed, Enum.Material.Metal)
	cylinder(f, "OilCan", 0.11, 0.2, Vector3.new(x0 + 0.85, 1.05, zb + 0.2), c.can2)
	slab(f, "Rag", Vector3.new(x0 + 1.0, 0.95, zb + 0.35), Vector3.new(x0 + 1.25, 0.965, zb + 0.55), c.rag, Enum.Material.Fabric)
	slab(f, "BenchBox", Vector3.new(x0 + 0.2, 0.23, zb + 0.08), Vector3.new(x0 + 0.7, 0.55, zb + 0.55), c.box)
	slab(f, "BenchBox", Vector3.new(x0 + 0.85, 0.23, zb + 0.1), Vector3.new(x0 + 1.25, 0.45, zb + 0.5), c.box)
end

-- Steel shelving against the back wall, five shelves of cartons, cans and
-- jugs, a few spaces bare.
local function shelving(f: Instance, x0: number, x1: number, zb: number, seed: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	local d = 0.5
	for _, x in { x0, x1 - 0.04 } do
		for _, z in { zb + 0.02, zb + d - 0.04 } do
			slab(f, "ShelfPost", Vector3.new(x, r.floorY, z), Vector3.new(x + 0.04, 2.3, z + 0.04), c.shelf, Enum.Material.Metal)
		end
	end
	local rng = Random.new(seed)
	local cans = { c.can1, c.can2, c.can3, c.can4 }
	for _, y in { 0.08, 0.6, 1.12, 1.64, 2.16 } do
		slab(f, "ShelfBoard", Vector3.new(x0, y, zb), Vector3.new(x1, y + 0.03, zb + d), c.shelf, Enum.Material.Metal)
		if y < 2.1 then
			local x = x0 + 0.06
			while x < x1 - 0.2 do
				local roll = rng:NextNumber()
				if roll < 0.45 then
					local w, h = 0.25 + rng:NextNumber() * 0.2, 0.18 + rng:NextNumber() * 0.2
					slab(f, "Carton", Vector3.new(x, y + 0.03, zb + 0.06), Vector3.new(x + w, y + 0.03 + h, zb + d - 0.06), c.box)
					x += w + 0.04
				elseif roll < 0.8 then
					local h = 0.16 + rng:NextNumber() * 0.12
					cylinder(f, "OilCan", 0.11, h, Vector3.new(x + 0.06, y + 0.03 + h / 2, zb + 0.25), cans[rng:NextInteger(1, #cans)])
					x += 0.15
				else
					x += 0.22
				end
			end
		end
	end
end

-- A two-post car lift: two posts, a beam over them, a carriage on each with
-- its two arms swung out on the floor toward the room, and the power unit.
local function carLift(f: Instance, xa: number, xb: number, z: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	local h = 3.7
	for i, x in { xa, xb } do
		slab(f, "LiftBase", Vector3.new(x - 0.3, r.floorY, z - 0.32), Vector3.new(x + 0.3, r.floorY + 0.04, z + 0.32), c.lift, Enum.Material.Metal)
		slab(f, "LiftPost", Vector3.new(x - 0.15, r.floorY, z - 0.2), Vector3.new(x + 0.15, h, z + 0.2), c.lift, Enum.Material.Metal)
		slab(f, "LiftCarriage", Vector3.new(x - 0.19, 0.18, z - 0.24), Vector3.new(x + 0.19, 0.62, z + 0.24), c.steel, Enum.Material.Metal)
		local inward = if i == 1 then 1 else -1
		for _, s in { -1, 1 } do
			local a = Vector3.new(x + inward * 0.12, 0.22, z + s * 0.12)
			local b = Vector3.new(x + inward * 0.85, 0.22, z + s * 0.12 + 0.95)
			local len = (b - a).Magnitude
			part(f, "LiftArm", Vector3.new(0.1, 0.07, len), CFrame.lookAt((a + b) / 2, b), c.steel, Enum.Material.Metal)
			cylinder(f, "LiftPad", 0.14, 0.05, b + Vector3.new(0, 0.06, 0), c.tyre, Enum.Material.Rubber)
		end
		-- A yellow and black band at the post's foot.
		for k = 0, 3 do
			slab(f, "LiftStripe", Vector3.new(x - 0.155, 0.7 + k * 0.12, z + 0.2), Vector3.new(x + 0.155, 0.76 + k * 0.12, z + 0.205), if k % 2 == 0 then c.caution else c.tyre)
		end
	end
	slab(f, "LiftBeam", Vector3.new(xa - 0.15, h, z - 0.12), Vector3.new(xb + 0.15, h + 0.16, z + 0.12), c.lift, Enum.Material.Metal)
	slab(f, "LiftPower", Vector3.new(xb + 0.15, 1.1, z - 0.15), Vector3.new(xb + 0.4, 1.6, z + 0.15), c.steel, Enum.Material.Metal)
end

-- An air compressor on the floor: a horizontal tank on four little wheels,
-- the motor and the pump on top, a coiled hose.
local function compressor(f: Instance, at: Vector3, c: { [string]: Color3 })
	rod(f, "CompressorTank", at + Vector3.new(-0.5, 0.36, 0), at + Vector3.new(0.5, 0.36, 0), 0.44, c.compressor, Enum.Material.Metal)
	slab(f, "CompressorMotor", at + Vector3.new(-0.35, 0.58, -0.14), at + Vector3.new(0.05, 0.84, 0.14), c.chestBlack, Enum.Material.Metal)
	cylinder(f, "CompressorPump", 0.18, 0.24, at + Vector3.new(0.25, 0.7, 0), c.tool, Enum.Material.Metal)
	for _, dx in { -0.4, 0.4 } do
		for _, dz in { -0.16, 0.16 } do
			local w = part(f, "CompressorWheel", Vector3.new(0.04, 0.14, 0.14), CFrame.new(at + Vector3.new(dx, 0.07, dz)), c.tyre, Enum.Material.Rubber)
			w.Shape = Enum.PartType.Cylinder
		end
	end
	cylinder(f, "HoseCoil", 0.4, 0.06, at + Vector3.new(0.75, 0.03, 0.1), c.hose, Enum.Material.Rubber)
end

-- On the door wall's face (it faces +X): a hose reel, a fire extinguisher
-- with its sign over it.
local function wallKit(f: Instance, x1: number, c: { [string]: Color3 })
	local wx = x1 + 0.06
	local reel = part(f, "HoseReel", Vector3.new(0.14, 0.56, 0.56), CFrame.new(wx, 1.7, 5.4), c.hose, Enum.Material.Rubber)
	reel.Shape = Enum.PartType.Cylinder
	local hub = part(f, "HoseReelHub", Vector3.new(0.16, 0.22, 0.22), CFrame.new(wx, 1.7, 5.4), c.steel, Enum.Material.Metal)
	hub.Shape = Enum.PartType.Cylinder
	cylinder(f, "Extinguisher", 0.17, 0.5, Vector3.new(wx + 0.06, 1.05, 4.5), c.chestRed, Enum.Material.Metal)
	cylinder(f, "ExtinguisherTop", 0.08, 0.08, Vector3.new(wx + 0.06, 1.34, 4.5), c.chestBlack, Enum.Material.Metal)
	slab(f, "ExtinguisherSign", Vector3.new(x1 + 0.01, 1.5, 4.32), Vector3.new(x1 + 0.02, 1.78, 4.68), c.chestRed)
end

-- A pair of jack stands and a creeper on the floor.
local function floorKit(f: Instance, at: Vector3, c: { [string]: Color3 })
	for _, dx in { 0, 0.55 } do
		local p = at + Vector3.new(dx, 0, 0)
		slab(f, "JackStandBase", p + Vector3.new(-0.13, 0, -0.13), p + Vector3.new(0.13, 0.05, 0.13), c.caution, Enum.Material.Metal)
		slab(f, "JackStandLeg", p + Vector3.new(-0.05, 0.05, -0.05), p + Vector3.new(0.05, 0.38, 0.05), c.caution, Enum.Material.Metal)
		slab(f, "JackStandSaddle", p + Vector3.new(-0.06, 0.38, -0.06), p + Vector3.new(0.06, 0.43, 0.06), c.steel, Enum.Material.Metal)
	end
	local cr = at + Vector3.new(0.2, 0, 0.75)
	slab(f, "Creeper", cr + Vector3.new(-0.22, 0.07, -0.5), cr + Vector3.new(0.22, 0.1, 0.5), c.chestRed)
	for _, dz in { -0.4, 0.4 } do
		for _, dx in { -0.16, 0.16 } do
			local w = part(f, "CreeperWheel", Vector3.new(0.06, 0.06, 0.06), CFrame.new(cr + Vector3.new(dx, 0.035, dz)), c.tyre, Enum.Material.Rubber)
			w.Shape = Enum.PartType.Ball
		end
	end
end

-- Old oil on the concrete: a few dark, see-through patches turned every
-- way, two or three overlapping in each place.
local function stains(f: Instance, spots: { Vector3 }, seed: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	local rng = Random.new(seed)
	-- Round and faint, several overlapping: rectangles read as black
	-- squares on the floor (seen 2026-12-06).
	for _, s in spots do
		for k = 1, 5 do
			local dia = 0.2 + rng:NextNumber() * 0.5
			local off = Vector3.new((rng:NextNumber() - 0.5) * 0.6, 0, (rng:NextNumber() - 0.5) * 0.6)
			local p = part(f, "OilStain", Vector3.new(0.002, dia, dia), CFrame.new(Vector3.new(s.X, r.floorY + 0.013 + k * 0.0004, s.Z) + off) * CFrame.Angles(0, 0, math.rad(90)), c.stain, Enum.Material.SmoothPlastic)
			p.Shape = Enum.PartType.Cylinder
			p.Transparency = 0.72
		end
	end
end

-- Yellow and black bands round a back-wall column's foot.
local function cautionColumn(f: Instance, x: number, zb: number, c: { [string]: Color3 })
	local z = zb + 0.13
	for k = 0, 7 do
		slab(f, "CautionBand", Vector3.new(x - 0.116, 0.06 + k * 0.15, z - 0.116), Vector3.new(x + 0.116, 0.21 + k * 0.15, z + 0.116), if k % 2 == 0 then c.caution else c.tyre)
	end
end

-- A tyre changer: its cabinet, the turntable on top, the column at its back
-- with the head on an arm, a tyre waiting beside it.
local function tyreChanger(f: Instance, at: Vector3, c: { [string]: Color3 })
	slab(f, "ChangerBody", at + Vector3.new(-0.32, 0, -0.42), at + Vector3.new(0.32, 0.72, 0.42), c.machine, Enum.Material.Metal)
	cylinder(f, "ChangerTable", 0.6, 0.06, at + Vector3.new(0, 0.75, 0.05), c.steel, Enum.Material.Metal)
	slab(f, "ChangerColumn", at + Vector3.new(-0.08, 0.72, -0.42), at + Vector3.new(0.08, 1.75, -0.28), c.machine, Enum.Material.Metal)
	slab(f, "ChangerArm", at + Vector3.new(-0.05, 1.6, -0.36), at + Vector3.new(0.05, 1.68, 0.1), c.steel, Enum.Material.Metal)
	slab(f, "ChangerHead", at + Vector3.new(-0.03, 1.15, 0.04), at + Vector3.new(0.03, 1.6, 0.1), c.steel, Enum.Material.Metal)
	tyreFlat(f, at + Vector3.new(0.75, 0.012, 0.2), c)
end

-- An engine on a stand: the stand's T foot, its post and head, the block
-- on it with the rocker cover, the pulley at its front.
local function engineStand(f: Instance, at: Vector3, c: { [string]: Color3 })
	slab(f, "StandFoot", at + Vector3.new(-0.05, 0, -0.45), at + Vector3.new(0.05, 0.06, 0.45), c.caution, Enum.Material.Metal)
	slab(f, "StandFoot", at + Vector3.new(-0.45, 0, -0.05), at + Vector3.new(0.05, 0.06, 0.05), c.caution, Enum.Material.Metal)
	slab(f, "StandPost", at + Vector3.new(-0.05, 0.06, -0.05), at + Vector3.new(0.05, 0.7, 0.05), c.caution, Enum.Material.Metal)
	slab(f, "EngineBlock", at + Vector3.new(0.1, 0.5, -0.3), at + Vector3.new(0.6, 0.95, 0.3), c.engine, Enum.Material.Metal)
	slab(f, "EngineHead", at + Vector3.new(0.14, 0.95, -0.28), at + Vector3.new(0.56, 1.08, 0.28), c.engine, Enum.Material.Metal)
	slab(f, "RockerCover", at + Vector3.new(0.18, 1.08, -0.26), at + Vector3.new(0.52, 1.16, 0.26), c.chestRed, Enum.Material.Metal)
	local pulley = part(f, "Pulley", Vector3.new(0.05, 0.2, 0.2), CFrame.new(at + Vector3.new(0.35, 0.68, 0.33)) * CFrame.Angles(0, math.rad(90), 0), c.tool, Enum.Material.Metal)
	pulley.Shape = Enum.PartType.Cylinder
end

-- Rims hung on the back wall in rows, alternating finishes, each on a peg.
local function rimWall(f: Instance, x0: number, cols: number, rows: number, y0: number, zb: number, c: { [string]: Color3 })
	local finishes = { c.rimSilver, c.rimBlack, c.rimBronze }
	for row = 0, rows - 1 do
		for col = 0, cols - 1 do
			local at = Vector3.new(x0 + col * 0.66, y0 + row * 0.66, zb + 0.08)
			local face = CFrame.new(at) * CFrame.Angles(0, math.rad(90), 0)
			local rim = part(f, "DisplayRim", Vector3.new(0.09, 0.52, 0.52), face, finishes[(row + col) % #finishes + 1], Enum.Material.Metal)
			rim.Shape = Enum.PartType.Cylinder
			local lip = part(f, "DisplayRimLip", Vector3.new(0.1, 0.18, 0.18), face, c.rimCap, Enum.Material.Metal)
			lip.Shape = Enum.PartType.Cylinder
		end
	end
end

-- An engine hoist: its V of legs on castors, the post, the boom out over
-- the legs with a chain and hook.
local function engineHoist(f: Instance, at: Vector3, c: { [string]: Color3 })
	for _, s in { -1, 1 } do
		local a = at
		local b = at + Vector3.new(s * 0.45, 0, 1.3)
		part(f, "HoistLeg", Vector3.new(0.08, 0.08, (b - a).Magnitude), CFrame.lookAt((a + b) / 2 + Vector3.new(0, 0.07, 0), b + Vector3.new(0, 0.07, 0)), c.hoist, Enum.Material.Metal)
	end
	slab(f, "HoistPost", at + Vector3.new(-0.06, 0, -0.06), at + Vector3.new(0.06, 1.5, 0.06), c.hoist, Enum.Material.Metal)
	local a = at + Vector3.new(0, 1.45, 0)
	local b = at + Vector3.new(0, 1.9, 1.15)
	part(f, "HoistBoom", Vector3.new(0.09, 0.09, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), c.hoist, Enum.Material.Metal)
	slab(f, "HoistChain", b + Vector3.new(-0.01, -0.6, -0.01), b + Vector3.new(0.01, 0, 0.01), c.tool, Enum.Material.Metal)
	slab(f, "HoistHook", b + Vector3.new(-0.03, -0.68, -0.03), b + Vector3.new(0.03, -0.6, 0.03), c.tool, Enum.Material.Metal)
end

-- A cluster of oil drums.
local function drums(f: Instance, at: Vector3, c: { [string]: Color3 })
	local r = GarageThemes.room
	cylinder(f, "Drum", 0.58, 0.88, Vector3.new(at.X, r.floorY + 0.44, at.Z), c.drum, Enum.Material.Metal)
	cylinder(f, "Drum", 0.58, 0.88, Vector3.new(at.X + 0.62, r.floorY + 0.44, at.Z + 0.1), c.chestRed, Enum.Material.Metal)
	cylinder(f, "Drum", 0.58, 0.88, Vector3.new(at.X + 0.3, r.floorY + 0.44, at.Z + 0.6), c.can4, Enum.Material.Metal)
end

-- SERVICE BAY: a working repair shop. A two-post lift behind the car, the
-- tool wall over a bench with a vise, shelving, the red roll cab, a
-- compressor, the hose reel and extinguisher on the door wall, jack stands
-- and a creeper, oil on the floor, the columns banded.
local function dressService(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	workbench(f, -5.8, -3.6, zb, c)
	toolWall(f, -5.8, -3.6, 1.15, 2.45, zb, c)
	shelving(f, -1.8, -0.4, zb, 11, c)
	carLift(f, 0.4, 3.4, zb + 1.0, c)
	chest(f, "RollCab", 4.0, 5.1, 0.1, 1.0, 0.5, 5, c.chestRed, c)
	for _, x in { 4.18, 4.92 } do
		cylinder(f, "Castor", 0.1, 0.1, Vector3.new(x, 0.03, zb + 0.3), c.tyre, Enum.Material.Rubber)
	end
	slab(f, "RollCabTop", Vector3.new(4.0, 1.0, zb + 0.1), Vector3.new(5.1, 1.04, zb + 0.62), c.chestBlack, Enum.Material.Metal)
	cautionColumn(f, -2.1, zb, c)
	cautionColumn(f, 2.1, zb, c)
	compressor(f, Vector3.new(5.4, r.floorY, 4.8), c)
	wallKit(f, x1, c)
	floorKit(f, Vector3.new(-4.9, r.floorY, -4.4), c)
	tyreStack(f, x1 + 0.6, r.frontZ - 1.2, 4, c)
	tyreStack(f, 5.7, zb + 1.9, 3, c)
	stains(f, { Vector3.new(-3.6, 0, -3.2), Vector3.new(1.9, 0, -3.6), Vector3.new(3.4, 0, 3.4), Vector3.new(-2.8, 0, 3.0) }, 21, c)
	sign(f, { text = "HAJWALA GARAGE", arabic = "كراج هجولة", positionM = Vector3.new(-1.1, 2.95, zb + 0.04), sizeM = Vector2.new(1.6, 0.7), neon = false, color = c.signText, background = c.signBack })
end

-- TUNING SHOP: a performance shop, cleaner. A wall of rims on display, an
-- engine on a stand, the tyre changer, two red roll cabs side by side, the
-- shop's lit sign, shelving of parts.
local function dressTuning(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	-- The show pieces on the back wall's right half, beside the car from
	-- the view's eye (its left half is behind the car): the rims over the
	-- roll cabs, the lit sign over them; the tool wall and the bench go
	-- behind the car.
	chest(f, "RollCab", 2.5, 3.6, 0.1, 1.0, 0.5, 5, c.chestRed, c)
	chest(f, "RollCab", 3.7, 4.8, 0.1, 1.0, 0.5, 5, c.chestRed, c)
	rimWall(f, 2.75, 4, 3, 1.45, zb, c)
	sign(f, { text = "HAJWALA TUNING", arabic = "هجولة", positionM = Vector3.new(3.7, 3.6, zb + 0.04), sizeM = Vector2.new(2.4, 0.8), neon = true, color = c.neon })
	workbench(f, -5.8, -3.6, zb, c)
	toolWall(f, -5.8, -3.6, 1.15, 2.45, zb, c)
	shelving(f, -1.8, -0.4, zb, 31, c)
	engineStand(f, Vector3.new(4.4, r.floorY, -2.6), c)
	tyreChanger(f, Vector3.new(5.4, r.floorY, -3.9), c)
	compressor(f, Vector3.new(5.4, r.floorY, 4.8), c)
	wallKit(f, x1, c)
	tyreStack(f, x1 + 0.6, r.frontZ - 1.2, 4, c)
end

-- OLD GARAGE: an older shop, crowded and worn. Wooden shelves packed to
-- the top, a bench under the tool wall, an engine hoist, oil drums, tyres
-- everywhere, the floor dark with oil.
local function dressOld(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	workbench(f, -5.8, -3.4, zb, c)
	toolWall(f, -5.8, -3.4, 1.15, 2.45, zb, c)
	shelving(f, -1.85, -0.3, zb, 41, c)
	shelving(f, 2.3, 3.9, zb, 43, c)
	chest(f, "ToolChest", 4.1, 5.1, r.floorY, 1.3, 0.5, 6, c.chestRed, c)
	engineHoist(f, Vector3.new(-1.0, r.floorY, -4.6), c)
	drums(f, Vector3.new(5.3, 0, -4.4), c)
	floorKit(f, Vector3.new(-4.7, r.floorY, -4.3), c)
	wallKit(f, x1, c)
	tyreStack(f, x1 + 0.6, (t.bay :: GarageThemes.Bay).doors[1].z1 + 0.5, 4, c)
	tyreStack(f, x1 + 0.62, r.frontZ - 1.2, 5, c)
	tyreStack(f, 5.6, zb + 2.0, 4, c)
	tyreStack(f, 6.0, zb + 2.7, 3, c)
	stains(f, { Vector3.new(-3.4, 0, -3.0), Vector3.new(2.6, 0, -3.4), Vector3.new(3.2, 0, 3.2), Vector3.new(-3.0, 0, 3.2), Vector3.new(0.4, 0, 4.2), Vector3.new(-5.0, 0, 0.6) }, 51, c)
	sign(f, { text = "HAJWALA", arabic = "هجولة", positionM = Vector3.new(1.0, 3.0, zb + 0.04), sizeM = Vector2.new(1.5, 0.75), neon = false, color = c.signText, background = c.signBack })
end

------------------------------------------------------------------------
-- The fresh rooms (2026-12-06; the owner: "remove variations 6 onwards.
-- then make fresh variants while maintaining the lighting i like").
------------------------------------------------------------------------

-- A car panel on a stand: a T foot, two uprights, and a door (upright,
-- its window dark) or a bonnet (laid back at an angle).
local function panelStand(f: Instance, at: Vector3, bonnet: boolean, paint: Color3, c: { [string]: Color3 })
	slab(f, "StandFoot", at + Vector3.new(-0.6, 0, -0.05), at + Vector3.new(0.6, 0.05, 0.05), c.steel, Enum.Material.Metal)
	for _, dx in { -0.45, 0.45 } do
		slab(f, "StandUpright", at + Vector3.new(dx - 0.025, 0.05, -0.025), at + Vector3.new(dx + 0.025, 0.75, 0.025), c.steel, Enum.Material.Metal)
	end
	if bonnet then
		part(f, "Bonnet", Vector3.new(1.3, 0.04, 1.0), CFrame.new(at + Vector3.new(0, 1.05, 0)) * CFrame.Angles(math.rad(-62), 0, 0), paint, Enum.Material.SmoothPlastic)
	else
		slab(f, "Door", at + Vector3.new(-0.55, 0.7, -0.03), at + Vector3.new(0.55, 1.6, 0.03), paint, Enum.Material.SmoothPlastic)
		slab(f, "DoorWindow", at + Vector3.new(-0.45, 1.25, 0.03), at + Vector3.new(0.4, 1.55, 0.04), c.tyre)
		slab(f, "DoorHandle", at + Vector3.new(0.25, 1.15, 0.03), at + Vector3.new(0.4, 1.18, 0.05), c.tool, Enum.Material.Metal)
	end
end

-- A round extraction fan on the back wall: its housing, the dark grille.
local function wallFan(f: Instance, at: Vector3, c: { [string]: Color3 })
	local face = CFrame.new(at) * CFrame.Angles(0, math.rad(90), 0)
	local ring = part(f, "FanRing", Vector3.new(0.14, 0.9, 0.9), face, c.steel, Enum.Material.Metal)
	ring.Shape = Enum.PartType.Cylinder
	local grille = part(f, "FanGrille", Vector3.new(0.16, 0.74, 0.74), face, c.grate, Enum.Material.DiamondPlate)
	grille.Shape = Enum.PartType.Cylinder
	local hub = part(f, "FanHub", Vector3.new(0.18, 0.16, 0.16), face, c.steel, Enum.Material.Metal)
	hub.Shape = Enum.PartType.Cylinder
end

-- A stand of masking paper: a frame with three rolls on a bar.
local function paperStand(f: Instance, at: Vector3, c: { [string]: Color3 })
	for _, dx in { -0.5, 0.5 } do
		slab(f, "PaperFrame", at + Vector3.new(dx - 0.03, 0, -0.2), at + Vector3.new(dx + 0.03, 1.0, 0.2), c.steel, Enum.Material.Metal)
	end
	for i, y in { 0.35, 0.6, 0.85 } do
		rod(f, "PaperRoll", at + Vector3.new(-0.45, y, 0), at + Vector3.new(0.45, y, 0), 0.1 + i * 0.02, c.paper, Enum.Material.Cardboard)
	end
end

-- Dark steel grates let into the floor.
local function floorGrate(f: Instance, x: number, z0: number, z1: number, c: { [string]: Color3 })
	local top = GarageThemes.room.floorY + 0.012
	slab(f, "FloorGrate", Vector3.new(x - 0.25, top, z0), Vector3.new(x + 0.25, top + 0.004, z1), c.grate, Enum.Material.DiamondPlate)
end

-- A wall of used tyres: stacks side by side, of a few heights.
local function tyreWall(f: Instance, x0: number, x1: number, z: number, seed: number, c: { [string]: Color3 })
	local rng = Random.new(seed)
	local x = x0
	while x <= x1 do
		tyreStack(f, x, z + (rng:NextNumber() - 0.5) * 0.1, rng:NextInteger(3, 6), c)
		x += 0.72
	end
end

-- A banner hung from a ceiling beam: a long cloth in two colours, a bar at
-- its top.
local function banner(f: Instance, at: Vector3, lengthM: number, a: Color3, b: Color3, c: { [string]: Color3 })
	local r = GarageThemes.room
	local top = r.ceilingY - 0.3
	slab(f, "BannerBar", Vector3.new(at.X - 0.5, top - 0.04, at.Z - 0.02), Vector3.new(at.X + 0.5, top, at.Z + 0.02), c.steel, Enum.Material.Metal)
	slab(f, "Banner", Vector3.new(at.X - 0.45, top - lengthM, at.Z - 0.005), Vector3.new(at.X + 0.45, top - 0.04, at.Z + 0.005), a, Enum.Material.Fabric)
	slab(f, "BannerStripe", Vector3.new(at.X - 0.45, top - lengthM * 0.62, at.Z + 0.005), Vector3.new(at.X + 0.45, top - lengthM * 0.48, at.Z + 0.008), b, Enum.Material.Fabric)
end

-- Spare bumpers hung on the back wall, one over another.
local function bumperWall(f: Instance, x0: number, y0: number, zb: number, colors: { Color3 })
	for i, col in colors do
		local y = y0 + (i - 1) * 0.42
		local p = part(f, "Bumper", Vector3.new(1.7, 0.3, 0.2), CFrame.new(x0 + 0.85, y, zb + 0.14), col, Enum.Material.SmoothPlastic)
		p.Shape = Enum.PartType.Block
		local lip = part(f, "BumperLip", Vector3.new(1.5, 0.06, 0.24), CFrame.new(x0 + 0.85, y - 0.15, zb + 0.15), Color3.fromRGB(28, 28, 30))
		lip.Shape = Enum.PartType.Block
	end
end

-- A Sadu rug: a dark ground with bands of red and white across it.
local function saduRug(f: Instance, x0: number, x1: number, z0: number, z1: number, c: { [string]: Color3 })
	local top = GarageThemes.room.floorY + 0.012
	slab(f, "Rug", Vector3.new(x0, top, z0), Vector3.new(x1, top + 0.012, z1), c.rugBlack, Enum.Material.Fabric)
	local n = 7
	local w = (z1 - z0) / (n * 2 + 1)
	for i = 0, n - 1 do
		local za = z0 + w * (1 + i * 2)
		slab(f, "RugBand", Vector3.new(x0 + 0.08, top + 0.012, za), Vector3.new(x1 - 0.08, top + 0.016, za + w), if i % 2 == 0 then c.rugRed else c.rugWhite, Enum.Material.Fabric)
	end
end

-- A Sadu weave hung on the back wall: a dark ground, bands of red, white
-- and black up it, a row of white diamonds along the middle band.
local function saduHanging(f: Instance, x0: number, x1: number, y0: number, y1: number, zb: number, c: { [string]: Color3 })
	slab(f, "Hanging", Vector3.new(x0, y0, zb), Vector3.new(x1, y1, zb + 0.015), c.rugRed, Enum.Material.Fabric)
	local h = y1 - y0
	local bands: { { a: number, b: number, color: Color3 } } = {
		{ a = 0.08, b = 0.2, color = c.rugBlack },
		{ a = 0.8, b = 0.92, color = c.rugBlack },
		{ a = 0.24, b = 0.3, color = c.rugWhite },
		{ a = 0.7, b = 0.76, color = c.rugWhite },
		{ a = 0.38, b = 0.62, color = c.rugBlack },
	}
	for _, bd in bands do
		slab(f, "HangingBand", Vector3.new(x0, y0 + h * bd.a, zb + 0.015), Vector3.new(x1, y0 + h * bd.b, zb + 0.02), bd.color, Enum.Material.Fabric)
	end
	local mid = y0 + h * 0.5
	local x = x0 + 0.2
	while x < x1 - 0.1 do
		part(f, "HangingDiamond", Vector3.new(0.12, 0.12, 0.006), CFrame.new(x, mid, zb + 0.023) * CFrame.Angles(0, 0, math.rad(45)), c.rugWhite, Enum.Material.Fabric)
		x += 0.3
	end
end

-- Floor seating along the back wall: long cushions, backrests against the
-- wall, an armrest cushion at each end.
local function floorSeats(f: Instance, x0: number, x1: number, zb: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	slab(f, "SeatCushion", Vector3.new(x0, r.floorY, zb + 0.02), Vector3.new(x1, r.floorY + 0.18, zb + 0.72), c.cushion, Enum.Material.Fabric)
	slab(f, "SeatBack", Vector3.new(x0, r.floorY + 0.18, zb + 0.02), Vector3.new(x1, r.floorY + 0.7, zb + 0.2), c.cushion2, Enum.Material.Fabric)
	for _, x in { x0, x1 - 0.22 } do
		rod(f, "SeatArm", Vector3.new(x + 0.11, 0.3, zb + 0.2), Vector3.new(x + 0.11, 0.3, zb + 0.7), 0.22, c.cushion2, Enum.Material.Fabric)
	end
	slab(f, "SeatTrim", Vector3.new(x0, r.floorY + 0.17, zb + 0.7), Vector3.new(x1, r.floorY + 0.19, zb + 0.73), c.brass, Enum.Material.Metal)
end

-- A low table with a dallah, its cups, and a burner of incense glowing.
local function coffeeTable(f: Instance, at: Vector3, c: { [string]: Color3 })
	slab(f, "LowTable", at + Vector3.new(-0.45, 0.24, -0.3), at + Vector3.new(0.45, 0.3, 0.3), c.wood, Enum.Material.Wood)
	for _, dx in { -0.38, 0.38 } do
		for _, dz in { -0.24, 0.24 } do
			slab(f, "LowTableLeg", at + Vector3.new(dx - 0.03, 0, dz - 0.03), at + Vector3.new(dx + 0.03, 0.24, dz + 0.03), c.wood, Enum.Material.Wood)
		end
	end
	local d = at + Vector3.new(-0.15, 0.3, 0)
	cylinder(f, "DallahBase", 0.16, 0.12, d + Vector3.new(0, 0.06, 0), c.brass, Enum.Material.Metal)
	cylinder(f, "DallahNeck", 0.08, 0.14, d + Vector3.new(0, 0.19, 0), c.brass, Enum.Material.Metal)
	cylinder(f, "DallahLid", 0.11, 0.04, d + Vector3.new(0, 0.28, 0), c.brass, Enum.Material.Metal)
	part(f, "DallahSpout", Vector3.new(0.16, 0.025, 0.025), CFrame.new(d + Vector3.new(0.1, 0.17, 0)) * CFrame.Angles(0, 0, math.rad(35)), c.brass, Enum.Material.Metal)
	for i = 0, 2 do
		cylinder(f, "Cup", 0.05, 0.05, at + Vector3.new(0.1 + i * 0.09, 0.325, 0.12), c.rugWhite)
	end
	local b = at + Vector3.new(0.6, 0, -0.1)
	slab(f, "BurnerBase", b + Vector3.new(-0.08, 0, -0.08), b + Vector3.new(0.08, 0.18, 0.08), c.wood, Enum.Material.Wood)
	slab(f, "BurnerBowl", b + Vector3.new(-0.1, 0.18, -0.1), b + Vector3.new(0.1, 0.24, 0.1), c.brass, Enum.Material.Metal)
	local ember = part(f, "Ember", Vector3.new(0.08, 0.03, 0.08), CFrame.new(b + Vector3.new(0, 0.25, 0)), c.ember, Enum.Material.Neon)
	ember.Transparency = 0.1
end

-- A leather sofa: its base, seat, back, two arms.
local function sofa(f: Instance, x0: number, x1: number, zb: number, c: { [string]: Color3 })
	local r = GarageThemes.room
	local z0 = zb + 0.1
	slab(f, "SofaBase", Vector3.new(x0, r.floorY + 0.06, z0), Vector3.new(x1, 0.42, z0 + 0.9), c.leather, Enum.Material.Leather)
	slab(f, "SofaBack", Vector3.new(x0, 0.42, z0), Vector3.new(x1, 0.85, z0 + 0.22), c.leather, Enum.Material.Leather)
	for _, x in { x0, x1 - 0.2 } do
		slab(f, "SofaArm", Vector3.new(x, 0.42, z0), Vector3.new(x + 0.2, 0.62, z0 + 0.9), c.leather, Enum.Material.Leather)
	end
	for _, x in { x0 + 0.05, x1 - 0.1 } do
		slab(f, "SofaFoot", Vector3.new(x, r.floorY, z0 + 0.05), Vector3.new(x + 0.05, r.floorY + 0.06, z0 + 0.85), c.tool, Enum.Material.Metal)
	end
end

-- A frame on the back wall with a picture of colour blocks in it.
local function poster(f: Instance, x: number, y: number, w: number, h: number, zb: number, a: Color3, b: Color3, c: { [string]: Color3 })
	slab(f, "PosterFrame", Vector3.new(x - w / 2 - 0.04, y - h / 2 - 0.04, zb), Vector3.new(x + w / 2 + 0.04, y + h / 2 + 0.04, zb + 0.03), c.chestBlack)
	slab(f, "Poster", Vector3.new(x - w / 2, y - h / 2, zb + 0.03), Vector3.new(x + w / 2, y + h / 2, zb + 0.035), a)
	slab(f, "PosterBand", Vector3.new(x - w / 2, y - h * 0.15, zb + 0.035), Vector3.new(x + w / 2, y + h * 0.05, zb + 0.04), b)
end

-- A shelf of trophies: a board, cups of a few sizes.
local function trophyShelf(f: Instance, x0: number, x1: number, y: number, zb: number, c: { [string]: Color3 })
	slab(f, "TrophyShelf", Vector3.new(x0, y, zb), Vector3.new(x1, y + 0.04, zb + 0.3), c.wood, Enum.Material.Wood)
	local x = x0 + 0.15
	local i = 0
	while x < x1 - 0.1 do
		local h = 0.2 + (i % 3) * 0.08
		slab(f, "TrophyBase", Vector3.new(x - 0.05, y + 0.04, zb + 0.1), Vector3.new(x + 0.05, y + 0.08, zb + 0.2), c.chestBlack)
		cylinder(f, "TrophyStem", 0.03, h * 0.5, Vector3.new(x, y + 0.08 + h * 0.25, zb + 0.15), c.gold, Enum.Material.Metal)
		cylinder(f, "TrophyCup", 0.1, h * 0.4, Vector3.new(x, y + 0.08 + h * 0.7, zb + 0.15), c.gold, Enum.Material.Metal)
		x += 0.24
		i += 1
	end
end

-- An old fuel pump: its tall red body, the dial's face, the hose, the lit
-- globe on top.
local function fuelPump(f: Instance, at: Vector3, c: { [string]: Color3 })
	slab(f, "PumpBase", at + Vector3.new(-0.3, 0, -0.25), at + Vector3.new(0.3, 0.1, 0.25), c.chestBlack, Enum.Material.Metal)
	slab(f, "PumpBody", at + Vector3.new(-0.25, 0.1, -0.2), at + Vector3.new(0.25, 1.6, 0.2), c.pumpRed, Enum.Material.Metal)
	slab(f, "PumpFace", at + Vector3.new(-0.18, 1.0, 0.2), at + Vector3.new(0.18, 1.4, 0.21), c.rugWhite)
	slab(f, "PumpHose", at + Vector3.new(0.25, 0.4, -0.02), at + Vector3.new(0.29, 1.2, 0.02), c.tyre, Enum.Material.Rubber)
	local globe = part(f, "PumpGlobe", Vector3.new(0.36, 0.36, 0.36), CFrame.new(at + Vector3.new(0, 1.8, 0)), c.globe, Enum.Material.Neon)
	globe.Shape = Enum.PartType.Ball
	globe.Transparency = 0.15
end

-- BODY SHOP: a paint and panel shop. Doors and bonnets on stands in primer
-- and red, a wall of paint tins, extraction fans high on the wall, masking
-- paper, grates in the floor.
local function dressBody(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	panelStand(f, Vector3.new(2.6, r.floorY, -4.4), false, c.primer, c)
	panelStand(f, Vector3.new(4.2, r.floorY, -4.0), true, c.panelRed, c)
	panelStand(f, Vector3.new(5.5, r.floorY, -2.8), false, c.panelRed, c)
	wallFan(f, Vector3.new(3.0, 3.5, zb + 0.08), c)
	wallFan(f, Vector3.new(4.9, 3.5, zb + 0.08), c)
	shelving(f, -1.8, -0.2, zb, 61, c)
	shelving(f, -3.8, -2.3, zb, 63, c)
	paperStand(f, Vector3.new(-5.0, r.floorY, -4.9), c)
	floorGrate(f, -3.3, -4.6, 6.0, c)
	floorGrate(f, 3.3, -4.6, 6.0, c)
	compressor(f, Vector3.new(5.4, r.floorY, 4.8), c)
	wallKit(f, x1, c)
	sign(f, { text = "HAJWALA BODY & PAINT", arabic = "هجولة", positionM = Vector3.new(4.0, 2.4, zb + 0.04), sizeM = Vector2.new(2.4, 0.8), neon = false, color = c.signText, background = c.signBack })
end

-- DRIFT TEAM: a team's garage. A wall of used tyres, the team's banners
-- hung from the beams, spare bumpers on the wall, the team's board, the
-- roll cab and the bench behind the car.
local function dressTeam(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	-- On the back wall's right half, beside the car from the view's eye (its
	-- left half is behind the car): the tyre wall, the bumpers over it, the
	-- board beside them.
	tyreWall(f, 2.3, 5.9, zb + 0.5, 71, c)
	bumperWall(f, 3.9, 2.05, zb, { c.team1, c.rugWhite, c.panelRed, c.team2 })
	sign(f, { text = "HAJWALA DRIFT TEAM", arabic = "فريق هجولة", positionM = Vector3.new(2.6, 2.75, zb + 0.04), sizeM = Vector2.new(1.9, 0.8), neon = false, color = c.team1, background = c.team2 })
	for i, x in { -3.6, -1.2, 1.2, 3.6 } do
		banner(f, Vector3.new(x, 0, -3.2), 1.6, if i % 2 == 1 then c.team1 else c.team2, if i % 2 == 1 then c.team2 else c.team1, c)
	end
	workbench(f, -5.8, -3.6, zb, c)
	toolWall(f, -5.8, -3.6, 1.15, 2.45, zb, c)
	chest(f, "RollCab", -3.2, -2.3, 0.1, 1.0, 0.5, 5, c.team1, c)
	floorKit(f, Vector3.new(5.0, r.floorY, 2.6), c)
	wallKit(f, x1, c)
	tyreStack(f, x1 + 0.6, r.frontZ - 1.2, 6, c)
	stains(f, { Vector3.new(2.4, 0, -3.4), Vector3.new(-3.0, 0, 3.0) }, 73, c)
end

-- MAJLIS GARAGE: the car guys' place to sit. A Sadu rug before floor
-- seating on the back wall's right half, a low table with a dallah and an
-- incense burner, a lit sign over it all; the tools along the left half.
local function dressMajlis(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	floorSeats(f, 1.4, 5.6, zb, c)
	saduRug(f, 1.6, 5.4, zb + 0.85, zb + 2.9, c)
	coffeeTable(f, Vector3.new(3.4, r.floorY + 0.016, zb + 1.8), c)
	-- The weave over the seating fills the wall (the seating alone sat low
	-- and small in the picture, seen 2026-12-06), the sign over it.
	saduHanging(f, 1.6, 5.4, 0.95, 2.35, zb, c)
	sign(f, { text = "هجولة", positionM = Vector3.new(3.5, 3.0, zb + 0.04), sizeM = Vector2.new(2.0, 0.9), neon = true, color = c.neon })
	workbench(f, -5.8, -3.6, zb, c)
	toolWall(f, -5.8, -3.6, 1.15, 2.45, zb, c)
	shelving(f, -1.8, -0.4, zb, 81, c)
	tyreStack(f, x1 + 0.6, r.frontZ - 1.2, 4, c)
	tyreStack(f, 6.0, zb + 0.5, 4, c)
	wallKit(f, x1, c)
end

-- COLLECTOR'S GARAGE: a private garage kept clean. A leather sofa under
-- framed posters, a shelf of trophies, an old fuel pump with its globe
-- lit, a neon sign; the tool wall and the cab behind the car.
local function dressCollector(f: Folder, t: GarageThemes.Theme, zb: number, x1: number)
	local r = GarageThemes.room
	local c = t.colors
	sofa(f, 2.0, 4.4, zb, c)
	poster(f, 2.6, 2.0, 0.8, 1.0, zb, c.team2, c.team1, c)
	poster(f, 3.8, 2.0, 0.8, 1.0, zb, c.rugWhite, c.panelRed, c)
	trophyShelf(f, 2.0, 4.4, 2.75, zb, c)
	fuelPump(f, Vector3.new(5.5, r.floorY, zb + 0.5), c)
	sign(f, { text = "HAJWALA", arabic = "هجولة", positionM = Vector3.new(3.2, 3.5, zb + 0.04), sizeM = Vector2.new(2.2, 0.8), neon = true, color = c.neon })
	toolWall(f, -5.8, -3.6, 1.15, 2.45, zb, c)
	chest(f, "RollCab", -5.8, -4.7, 0.1, 1.0, 0.5, 5, c.chestBlack, c)
	chest(f, "RollCab", -4.6, -3.6, 0.1, 1.0, 0.5, 5, c.chestBlack, c)
	shelving(f, -1.8, -0.4, zb, 91, c)
	wallKit(f, x1, c)
end

-- A twin-tube shop batten on two chains: a steel housing and two glowing
-- tubes under it (Neon, so they bloom), running along X or Z.
local function batten(f: Folder, bt: GarageThemes.Batten, c: { [string]: Color3 })
	local r = GarageThemes.room
	local at, half = bt.positionM, bt.lengthM / 2
	local along = if bt.alongX then Vector3.new(1, 0, 0) else Vector3.new(0, 0, 1)
	local across = if bt.alongX then Vector3.new(0, 0, 1) else Vector3.new(1, 0, 0)
	local size = along * bt.lengthM + across * 0.16 + Vector3.new(0, 0.05, 0)
	part(f, "BattenHousing", size, CFrame.new(at), c.steel, Enum.Material.Metal)
	for _, side in { -0.04, 0.04 } do
		local tube = part(f, "BattenTube", along * (bt.lengthM - 0.08) + across * 0.034 + Vector3.new(0, 0.034, 0), CFrame.new(at + across * side - Vector3.new(0, 0.04, 0)), c.tube or c.bulb, Enum.Material.Neon)
		tube.Transparency = 0.05
	end
	for _, e in { -1, 1 } do
		local hang = at + along * (half - 0.25) * e
		slab(f, "BattenChain", Vector3.new(hang.X - 0.006, at.Y + 0.025, hang.Z - 0.006), Vector3.new(hang.X + 0.006, r.ceilingY, hang.Z + 0.006), c.cord)
	end
end

local function buildSundown(f: Folder, t: GarageThemes.Theme)
	local r = GarageThemes.room
	local c = t.colors
	local bay = t.bay
	if not bay then
		return
	end
	local top = r.floorY + 0.012
	local wallMat = t.wallMaterial or Enum.Material.Brick
	-- The floor: sealed concrete over the shell's.
	local fl = slab(f, "ThemeFloor", Vector3.new(r.leftX, top - 0.02, r.backZ), Vector3.new(r.splitX, top, r.frontZ), c.floor, t.floorMaterial or Enum.Material.Concrete)
	fl.Reflectance = t.floorReflect
	table.insert(floorParts, fl)
	-- The turntable's footing: a thin dark line on the floor round the rim
	-- (0.42 m of it read as a black moat round the car). Its top is between
	-- the floor's and the rim's, which is 15 mm under the plate's: a hair
	-- higher and it covered the rim (the emulator, 2026-11-12).
	cylinder(f, "TurntableFoot", (r.turntableRadiusM + 0.3) * 2, 0.012, Vector3.new(0, top - 0.0045, 0), c.foot, Enum.Material.Metal)
	-- The ceiling, dark, and three steel beams across under it.
	slab(f, "ThemeCeiling", Vector3.new(r.leftX, r.ceilingY, r.backZ), Vector3.new(r.splitX, r.ceilingY + 0.02, r.frontZ), c.ceiling)
	for _, z in { -3.2, 0.6, 4.4 } do
		slab(f, "CeilingBeam", Vector3.new(r.leftX, r.ceilingY - 0.26, z - 0.09), Vector3.new(r.splitX, r.ceilingY, z + 0.09), c.steel, Enum.Material.Metal)
	end
	-- The back wall: brick over the shell's.
	local zb = r.backZ + 0.09
	slab(f, "Brick", Vector3.new(r.leftX, r.floorY, r.backZ + 0.03), Vector3.new(r.splitX, r.ceilingY, zb), c.brick, wallMat)

	-- The bay's right side: brick behind the line of columns, so the lift
	-- bay beyond (pale block, the lift) is not in the picture's right edge.
	local sideX = r.splitX + 0.17
	slab(f, "Brick", Vector3.new(sideX, r.floorY, r.backZ), Vector3.new(sideX + 0.1, r.ceilingY, r.frontZ), c.brick, wallMat)

	-- The left wall: brick, as thick as the shell's wall it stands in (the
	-- shell's is hidden while the view is open, so the doors' reveals are
	-- this wall's own), with the two doorways.
	local x1 = r.leftX + 0.03
	local x0 = x1 - bay.wallM
	local function brick(za: number, zc: number, ya: number, yb: number)
		local p = slab(f, "Brick", Vector3.new(x0, ya, za), Vector3.new(x1, yb, zc), c.brick, wallMat)
		-- The low sun comes in by the doors only.
		p.CastShadow = true
	end
	local at = r.backZ
	for _, door in bay.doors do
		brick(at, door.z0, r.floorY, r.ceilingY)
		brick(door.z0, door.z1, bay.doorHeightM, r.ceilingY)
		at = door.z1
		-- Its steel frame, and the rolled shutter's box over it.
		local hy = bay.doorHeightM
		slab(f, "DoorJamb", Vector3.new(x1, r.floorY, door.z0 - 0.12), Vector3.new(x1 + 0.05, hy + 0.22, door.z0), c.steel, Enum.Material.Metal)
		slab(f, "DoorJamb", Vector3.new(x1, r.floorY, door.z1), Vector3.new(x1 + 0.05, hy + 0.22, door.z1 + 0.12), c.steel, Enum.Material.Metal)
		slab(f, "DoorLintel", Vector3.new(x1, hy, door.z0 - 0.12), Vector3.new(x1 + 0.07, hy + 0.22, door.z1 + 0.12), c.steel, Enum.Material.Metal)
		slab(f, "ShutterBox", Vector3.new(x1, hy + 0.22, door.z0), Vector3.new(x1 + 0.3, hy + 0.66, door.z1), c.steel, Enum.Material.Metal)
	end
	brick(at, r.frontZ, r.floorY, r.ceilingY)
	-- (A piece of this wall that is not there casts no shadow either: see
	-- viewSet, which hides the shell's.)
	-- Steel columns: the corner, the pier between the doors, the back wall.
	column(f, x1 + 0.13, zb + 0.13, c)
	for i = 1, #bay.doors - 1 do
		column(f, x1 + 0.13, (bay.doors[i].z1 + bay.doors[i + 1].z0) / 2, c)
	end
	for _, x in bay.columnsX do
		column(f, x, zb + 0.13, c)
	end

	-- The doors shut (the view closed): a steel shutter in each.
	local shut = Instance.new("Folder")
	shut.Name = "Shutters"
	for _, door in bay.doors do
		slab(shut, "Shutter", Vector3.new(x1 - 0.1, r.floorY, door.z0), Vector3.new(x1 - 0.06, bay.doorHeightM, door.z1), c.shutter, Enum.Material.Metal)
	end
	shutOnly = shut
	-- (The doors stay shut in the view too since Sundown, which opened them on
	-- the evening, was removed, 2026-12-06: every look in this room is indoor.)

	for _, pd in t.pendants or ({} :: { GarageThemes.Pendant }) do
		pendant(f, pd, c)
	end
	-- The indoor looks' ceilings: where their overhead light seems to come
	-- from (the light itself is the look's sun, env.sun).
	for _, bt in t.battens or ({} :: { GarageThemes.Batten }) do
		batten(f, bt, c)
	end
	local hex = t.hexGrid
	if hex then
		honeycomb(f, hex.x0, hex.x1, hex.z0, hex.z1, hex.y, hex.edgeM, hex.barM, c.led)
	end
	for _, sg in t.signs or ({} :: { GarageThemes.Sign }) do
		sign(f, sg)
	end
	-- The room's dressing (GarageThemes `dressing`): the workshop's, below,
	-- unless the look has its own.
	local dressing = t.dressing or "workshop"
	if dressing == "service" then
		dressService(f, t, zb, x1)
		return
	elseif dressing == "tuning" then
		dressTuning(f, t, zb, x1)
		return
	elseif dressing == "old" then
		dressOld(f, t, zb, x1)
		return
	elseif dressing == "body" then
		dressBody(f, t, zb, x1)
		return
	elseif dressing == "team" then
		dressTeam(f, t, zb, x1)
		return
	elseif dressing == "majlis" then
		dressMajlis(f, t, zb, x1)
		return
	elseif dressing == "collector" then
		dressCollector(f, t, zb, x1)
		return
	end

	-- Along the back wall, from the corner: a bench, a tyre hung up, a red
	-- roll cab, a black chest, a low cabinet with a box on it.
	local bx0, bx1, bd = -5.3, -3.3, 0.62
	for _, x in { bx0 + 0.04, bx1 - 0.04 } do
		for _, z in { zb + 0.05, zb + bd - 0.05 } do
			slab(f, "BenchLeg", Vector3.new(x - 0.03, r.floorY, z - 0.03), Vector3.new(x + 0.03, 0.86, z + 0.03), c.shelf, Enum.Material.Metal)
		end
	end
	slab(f, "BenchTop", Vector3.new(bx0, 0.86, zb), Vector3.new(bx1, 0.92, zb + bd), c.wood, Enum.Material.Wood)
	slab(f, "BenchShelf", Vector3.new(bx0 + 0.04, 0.24, zb + 0.03), Vector3.new(bx1 - 0.04, 0.27, zb + bd - 0.03), c.shelf, Enum.Material.Metal)
	slab(f, "BenchBox", Vector3.new(bx0 + 0.2, 0.27, zb + 0.1), Vector3.new(bx0 + 0.75, 0.6, zb + 0.5), c.box)
	slab(f, "BenchBox", Vector3.new(bx0 + 0.95, 0.27, zb + 0.12), Vector3.new(bx0 + 1.35, 0.5, zb + 0.48), c.box)
	local cans = { c.can1, c.can2, c.can3, c.can4 }
	local rng = Random.new(5131)
	local cx = bx0 + 0.25
	while cx < bx1 - 0.7 do
		local h = 0.16 + rng:NextNumber() * 0.12
		cylinder(f, "OilCan", 0.11, h, Vector3.new(cx, 0.92 + h / 2, zb + 0.16 + rng:NextNumber() * 0.2), cans[rng:NextInteger(1, #cans)])
		cx += 0.16 + rng:NextNumber() * 0.22
	end
	-- A red hand toolbox at the bench's end, and a board shelf over it.
	slab(f, "Toolbox", Vector3.new(bx1 - 0.6, 0.92, zb + 0.12), Vector3.new(bx1 - 0.12, 1.14, zb + 0.4), c.chestRed, Enum.Material.Metal)
	slab(f, "WallShelf", Vector3.new(bx0 + 0.1, 1.72, zb), Vector3.new(bx1 - 0.1, 1.76, zb + 0.3), c.wood, Enum.Material.Wood)
	cx = bx0 + 0.3
	while cx < bx1 - 0.3 do
		local h = 0.14 + rng:NextNumber() * 0.12
		cylinder(f, "OilCan", 0.1, h, Vector3.new(cx, 1.76 + h / 2, zb + 0.15), cans[rng:NextInteger(1, #cans)])
		cx += 0.2 + rng:NextNumber() * 0.3
	end
	-- The tyre on the wall: a cylinder turned to face the room.
	local hung = part(f, "Tyre", Vector3.new(0.22, 0.66, 0.66), CFrame.new(-0.9, 2.0, zb + 0.12) * CFrame.Angles(0, math.rad(90), 0), c.tyre, Enum.Material.Rubber)
	hung.Shape = Enum.PartType.Cylinder
	local hungHub = part(f, "TyreHub", Vector3.new(0.225, 0.37, 0.37), CFrame.new(-0.9, 2.0, zb + 0.12) * CFrame.Angles(0, math.rad(90), 0), c.hub, Enum.Material.Metal)
	hungHub.Shape = Enum.PartType.Cylinder
	chest(f, "RollCab", 0.25, 1.4, 0.1, 1.0, 0.5, 5, c.chestRed, c)
	for _, x in { 0.36, 1.29 } do
		cylinder(f, "Castor", 0.1, 0.1, Vector3.new(x, 0.03, zb + 0.3), c.tyre, Enum.Material.Rubber)
	end
	chest(f, "ToolChest", 2.5, 3.6, r.floorY, 1.55, 0.52, 7, c.chestBlack, c)
	chest(f, "Cabinet", 3.85, 4.9, r.floorY, 0.9, 0.5, 3, c.chestBlack, c)
	slab(f, "CabinetBox", Vector3.new(4.0, 0.9, zb + 0.08), Vector3.new(4.5, 1.22, zb + 0.44), c.box)
	-- Tyres stacked by the doors, a drum and boxes in the far corner.
	tyreStack(f, x1 + 0.6, (bay.doors[1].z1 + bay.doors[#bay.doors].z0) / 2 + 0.1, 4, c)
	tyreStack(f, x1 + 0.62, bay.doors[#bay.doors].z1 + 0.75, 3, c)
	tyreStack(f, 5.5, zb + 1.5, 3, c)
	cylinder(f, "Drum", 0.58, 0.88, Vector3.new(5.6, r.floorY + 0.44, zb + 0.5), c.drum, Enum.Material.Metal)
	slab(f, "Carton", Vector3.new(5.05, r.floorY, zb + 0.1), Vector3.new(5.25, 0.5, zb + 0.6), c.box)
end

-- A painting on a wall of cards (the showroom's desert): a grid of tiles,
-- `cols` across and `rows` down, row by row from the top left as seen from
-- the room, each on a card of its own, unlit by the room's light. One card
-- per tile: a SurfaceGui is drawn at a resolution of its own, and one
-- across a 50 m wall was a smear whatever the picture (seen 2026-11-17: the
-- owner, "why does it looks so so bad"); a card a tile wide shows the
-- tile's own pixels. `face` is the face that looks at the room.
local function painting(parent: Instance, name: string, sizeM: Vector3, at: Vector3, face: Enum.NormalId, wall: GarageThemes.Painting, ground: Color3)
	-- (View-frame metres throughout, as `part` takes them; a card's faces
	-- are the view frame's.)
	local n = Vector3.FromNormalId(face)
	-- Seen from the room (looking along -n), the picture's right.
	local right = Vector3.yAxis:Cross(n)
	local across = math.abs(right:Dot(sizeM))
	local tall = sizeM.Y
	local w, h = across / wall.cols, tall / wall.rows
	-- Behind the cards, its sky's colour: what shows until they have loaded.
	part(parent, name, sizeM, CFrame.new(at), ground)
	local thin = 0.02
	local front = math.abs(n:Dot(sizeM)) / 2 + thin
	for row = 0, wall.rows - 1 do
		for col = 0, wall.cols - 1 do
			local id = wall.tiles[row * wall.cols + col + 1]
			if not id then
				continue
			end
			local u = (col + 0.5) * w - across / 2
			local v = tall / 2 - (row + 0.5) * h
			-- (A hair over its share each way, so no seam shows between two.)
			local size = Vector3.new(math.abs(right.X), 0, math.abs(right.Z)) * (w + 0.02) + Vector3.yAxis * (h + 0.02) + Vector3.new(math.abs(n.X), 0, math.abs(n.Z)) * thin
			local card = part(parent, name .. "Tile", size, CFrame.new(at + right * u + Vector3.yAxis * v + n * front), ground)
			local g = Instance.new("SurfaceGui")
			g.Face = face
			g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			g.CanvasSize = wall.tilePx
			g.LightInfluence = 0
			local tile = Instance.new("ImageLabel")
			tile.Name = "Tile"
			tile.BackgroundTransparency = 1
			tile.BorderSizePixel = 0
			tile.Image = id
			tile.ScaleType = Enum.ScaleType.Stretch
			tile.Size = UDim2.fromScale(1, 1)
			tile.Parent = g
			g.Parent = card
		end
	end
end

-- The dealership's showroom (GarageThemes' `showroom`): the display bay
-- with glass for its left and back walls, the desert painted behind them.
local function buildShowroom(f: Folder, t: GarageThemes.Theme)
	local r = GarageThemes.room
	local c = t.colors
	local gl = t.glass
	if not gl then
		return
	end
	local top = r.floorY + 0.012
	-- The floor: dark and polished.
	local fl = slab(f, "ThemeFloor", Vector3.new(r.leftX, top - 0.02, r.backZ), Vector3.new(r.splitX, top, r.frontZ), c.floor, Enum.Material.SmoothPlastic)
	fl.Reflectance = t.floorReflect
	table.insert(floorParts, fl)
	-- A gold line round the turntable's rim (heights as Sundown's: under the
	-- rim, over the floor). No dark footing: it was a black moat round the
	-- car, where the concept's disc stands straight on the polished floor.
	cylinder(f, "TurntableGold", (r.turntableRadiusM + 0.14) * 2, 0.012, Vector3.new(0, top - 0.0045, 0), c.gold, Enum.Material.Metal)
	-- And the concept's inlay: a thin gold line round the disc's top, just in
	-- from its edge (`gl.inlay`), as a gold disc under a plate-coloured one.
	-- (Round, so it need not turn with the disc.)
	local g = current
	local inlay = gl.inlay
	if g and inlay then
		local tt = g.turntable
		local face = g.viewFrame:PointToObjectSpace(tt.Position + Vector3.new(0, tt.Size.X / 2, 0)).Y * mps()
		local rr = r.turntableRadiusM - inlay.inM
		cylinder(f, "TurntableInlay", rr * 2, 0.004, Vector3.new(0, face + 0.002, 0), c.gold, Enum.Material.Metal)
		cylinder(f, "TurntableInlayTop", (rr - inlay.lineM) * 2, 0.004, Vector3.new(0, face + 0.004, 0), c.plate, Enum.Material.Metal)
	end
	-- The ceiling, dark, and steel beams across under it.
	slab(f, "ThemeCeiling", Vector3.new(r.leftX, r.ceilingY, r.backZ), Vector3.new(r.splitX, r.ceilingY + 0.02, r.frontZ), c.ceiling)
	for _, z in { -3.2, 0.6, 4.4 } do
		slab(f, "CeilingBeam", Vector3.new(r.leftX, r.ceilingY - 0.2, z - 0.07), Vector3.new(r.splitX, r.ceilingY, z + 0.07), c.steel, Enum.Material.Metal)
	end
	-- The side toward the lift bay: a plain dark wall.
	local sideX = r.splitX + 0.17
	slab(f, "SideWall", Vector3.new(sideX, r.floorY, r.backZ), Vector3.new(sideX + 0.1, r.ceilingY, r.frontZ), c.wall)
	-- And the front, behind the eye: from the driver's seat (INSIDE) the
	-- windscreen passes it as the car turns, and without it that was the
	-- garage's own doorway on the daylight outside, the player's car parked
	-- in it (seen 2026-11-13).
	slab(f, "FrontWall", Vector3.new(r.leftX, r.floorY, r.frontZ - 0.16), Vector3.new(r.splitX, r.ceilingY, r.frontZ - 0.06), c.wall)

	-- A glass wall between two corners of the floor: the pane, a sill, a
	-- head, a transom, and a mullion every `paneM`. Only the steel shades
	-- the sun's light.
	local function glassWall(a: Vector3, b: Vector3)
		local run = b - a
		local len = run.Magnitude
		local dir = run.Unit
		-- Outward: the wall's thickness stands outside the room's line.
		local out = Vector3.new(dir.Z, 0, -dir.X)
		local thick = out * gl.wallM
		local function bar(name: string, from: Vector3, to: Vector3, y0: number, y1: number)
			local p = slab(f, name, Vector3.new(from.X, y0, from.Z), Vector3.new(to.X, y1, to.Z) + thick, c.steel, Enum.Material.Metal)
			p.CastShadow = true
		end
		-- Not the Glass material: a SurfaceGui behind a Glass part is not
		-- drawn at all (seen 2026-11-13: the paintings were loaded and the
		-- walls showed their cards' bare glow), so the pane is plain and
		-- nearly clear.
		local pane = slab(f, "Glass", Vector3.new(a.X, r.floorY, a.Z) + thick * 0.3, Vector3.new(b.X, r.ceilingY, b.Z) + thick * 0.6, c.glass)
		pane.Transparency = gl.clear
		bar("GlassSill", a, b, r.floorY, r.floorY + gl.sillM)
		bar("GlassHead", a, b, r.ceilingY - gl.headM, r.ceilingY)
		bar("GlassTransom", a, b, gl.transomM - 0.04, gl.transomM + 0.04)
		local count = math.max(1, math.floor(len / gl.paneM + 0.5))
		for i = 0, count do
			local at = a + dir * (len * i / count)
			local half = dir * (gl.mullionM / 2)
			bar("GlassMullion", at - half, at + half, r.floorY, r.ceilingY)
		end
	end
	-- The polished floor's reflection of a glass wall (`gl.reflect`): the
	-- outside upside down and blurred, fading from the wall's foot into the
	-- room (tools/concepts/reflect.swift). The place is ShadowMap, where a
	-- floor reflects only the sky; the concept's floor carries the glass's
	-- light, and without it the floor was one dark field (2026-11-17).
	local function reflection(a: Vector3, b: Vector3, image: string)
		local rf = gl.reflect
		if not rf then
			return
		end
		local run = b - a
		local len = run.Magnitude
		local along = run.Unit
		-- Into the room: the glass wall's outward, turned round.
		local inward = -Vector3.new(along.Z, 0, -along.X)
		local mid = (a + b) / 2 + inward * (rf.depthM / 2)
		-- Its own axes: x along the wall as seen from the room, z into the
		-- room, so the picture's top edge (the wall's foot) lies at the wall.
		local x = Vector3.yAxis:Cross(inward)
		local cf = CFrame.fromMatrix(Vector3.new(mid.X, top + 0.003, mid.Z), x, Vector3.yAxis, inward)
		local p = part(f, "GlassReflection", Vector3.new(len, 0.004, rf.depthM), cf, c.floor)
		p.Transparency = 1
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Top
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		g.CanvasSize = Vector2.new(1024, 320)
		g.LightInfluence = 0
		local im = Instance.new("ImageLabel")
		im.BackgroundTransparency = 1
		im.Size = UDim2.fromScale(1, 1)
		im.Image = image
		im.ImageTransparency = rf.clear
		im.Parent = g
		g.Parent = p
	end
	local corner = Vector3.new(r.leftX, 0, r.backZ)
	-- (Left: outward is -X. Back: outward is -Z.)
	glassWall(Vector3.new(r.leftX, 0, r.frontZ), corner)
	glassWall(corner, Vector3.new(r.splitX, 0, r.backZ))
	if gl.reflect then
		reflection(Vector3.new(r.leftX, 0, r.frontZ), corner, gl.reflect.left)
		reflection(corner, Vector3.new(r.splitX, 0, r.backZ), gl.reflect.back)
	end

	for _, pd in t.pendants or ({} :: { GarageThemes.Pendant }) do
		pendant(f, pd, c)
	end

	-- Outside (the view open): the sand out to the paintings, and the
	-- desert at dusk on a card behind each wall, its horizon at the eye.
	local out = Instance.new("Folder")
	out.Name = "Outside"
	local far = gl.outM
	slab(out, "ShowroomSand", Vector3.new(r.leftX - far, r.floorY - 0.02, r.backZ - far), Vector3.new(r.splitX + 4, r.floorY + 0.004, r.frontZ + far), c.sand, Enum.Material.Sand)
	local footY = gl.horizonM - gl.heightM * gl.horizonAt
	local midY = footY + gl.heightM / 2
	-- (Seen from the room, the left card's left is toward the front, +Z,
	-- and the back card's left is toward the left wall, -X; the two meet
	-- behind the corner.)
	painting(out, "DesertLeft", Vector3.new(0.1, gl.heightM, gl.left.widthM), Vector3.new(r.leftX - far, midY, r.backZ - far + gl.left.widthM / 2), Enum.NormalId.Right, gl.left, c.sky)
	painting(out, "DesertBack", Vector3.new(gl.back.widthM, gl.heightM, 0.1), Vector3.new(r.leftX - far + gl.back.widthM / 2, midY, r.backZ - far), Enum.NormalId.Back, gl.back, c.sky)
	viewOnly = out
end

-- The view's own set, on or off: what stands outside a look's doors is in
-- the tree only while the view is open, its shutters only while it is not,
-- and the shell's wall the doors are cut in is hidden for the view alone
-- (from outside the building stays whole).
local function viewSet(open: boolean)
	local f = built
	local out, shut = viewOnly, shutOnly
	-- An indoor look keeps its doors shut in the view too.
	local indoor = theme().indoor == true
	if out then
		out.Parent = if open and not indoor then f else nil
	end
	if shut then
		shut.Parent = if open and not indoor then nil else f
	end
	for p, h in viewHidden do
		if p.Parent then
			p.Transparency = h.transparency
			p.CastShadow = h.castShadow
			for gui, on in h.guis do
				gui.Enabled = on
			end
		end
	end
	table.clear(viewHidden)
	local g = current
	local kind = theme().kind
	-- Sundown's room and the showroom hide the shell's left wall; an indoor
	-- look of any room lets its sun through the shell (below).
	local indoorLook = theme().indoor == true
	local ownWalls = kind == "sundown" or kind == "showroom"
	if not open or not g or not f or (not ownWalls and not indoorLook) then
		return
	end
	local r = GarageThemes.room
	for _, d in g.folder:GetDescendants() do
		if d:IsA("BasePart") and not d:IsDescendantOf(f) then
			local v = viewPos(d)
			-- The left wall, its lining and plinth, and what hangs on its
			-- outside (the AC unit).
			local wall = ownWalls and (d.Name == "WallSide" or d.Name == "Lining" or d.Name == "Plinth") and math.abs(v.X - r.leftX) < 0.5
			local hung = ownWalls and d.Parent ~= nil and d.Parent.Name == "Outside" and v.X < r.leftX - 0.2 and v.Z < r.frontZ
			-- The showroom's back wall is glass too: the shell's back wall of
			-- the display bay, and what stands or hangs behind it.
			local back = kind == "showroom" and v.X < r.splitX + 0.4 and (math.abs(v.Z - r.backZ) < 0.6 and d.Size.Y > 1 / mps() or v.Z < r.backZ - 0.6)
			-- An indoor look's sun is its ceiling's light: the shell's roof
			-- and everything beyond the turntable (its walls, the lift bay)
			-- let it through, still seen. The car on the turntable, inside
			-- that, keeps its shadow.
			local over = indoor and (v.Y > r.ceilingY - 0.5 or Vector2.new(v.X, v.Z).Magnitude > r.turntableRadiusM + 0.5)
			if over and not (wall or hung or back) then
				if d.CastShadow then
					viewHidden[d] = { transparency = d.Transparency, castShadow = true, guis = {} }
					d.CastShadow = false
				end
			elseif wall or hung or back then
				local guis: { [SurfaceGui]: boolean } = {}
				for _, ch in d:GetChildren() do
					if ch:IsA("SurfaceGui") then
						guis[ch] = ch.Enabled
						ch.Enabled = false
					end
				end
				viewHidden[d] = { transparency = d.Transparency, castShadow = d.CastShadow, guis = guis }
				d.Transparency = 1
				-- A wall that is not seen does not shade the doors' light.
				d.CastShadow = false
			end
		end
	end
end

local function build()
	local g = current
	if not g or not g.folder.Parent then
		return
	end
	viewSet(false)
	for _, held in { viewOnly, shutOnly } :: { Folder? } do
		if held then
			held:Destroy()
		end
	end
	viewOnly, shutOnly = nil, nil
	local old = built
	if old then
		old:Destroy()
	end
	restoreShell()
	local t = theme()
	local f = Instance.new("Folder")
	f.Name = FOLDER
	if t.kind == "sundown" then
		buildSundown(f, t)
	elseif t.kind == "showroom" then
		buildShowroom(f, t)
	elseif t.kind == "cozy" then
		buildCozy(f, t)
	elseif t.kind == "studio" then
		buildStudio(f, t)
	elseif t.kind == "gallery" then
		buildGallery(f, t)
	end
	shellFor(t)
	f.Parent = g.folder
	built = f
	viewSet(viewOpen)
	if viewOpen then
		for _, p in floorParts do
			p.Reflectance = t.floorReflectView
		end
	end
end

------------------------------------------------------------------------
-- The view's grading.
------------------------------------------------------------------------

local function bloomEffect(): BloomEffect?
	return Lighting:FindFirstChildOfClass("BloomEffect")
end

-- The world's sun back, and the player's sky with it.
local function restoreSun(s: EnvSaved)
	local was = s.sun
	if not was then
		return
	end
	s.sun = nil
	Lighting.GeographicLatitude = was.latitude
	Lighting.ColorShift_Top = was.color
	Lighting.ClockTime = was.clockTime
	Lighting.Brightness = was.brightness
	Lighting.ExposureCompensation = was.exposure
	Sky.hold(false)
end

local function applyEnv()
	local t = theme()
	local env = t.env
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local saves = envSaved
	if not saves then
		local s: EnvSaved = { ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient }
		if sky then
			s.sky = {
				SkyboxBk = sky.SkyboxBk,
				SkyboxFt = sky.SkyboxFt,
				SkyboxLf = sky.SkyboxLf,
				SkyboxRt = sky.SkyboxRt,
				SkyboxUp = sky.SkyboxUp,
				SkyboxDn = sky.SkyboxDn,
				CelestialBodiesShown = sky.CelestialBodiesShown,
			}
		end
		local b = bloomEffect()
		if b then
			s.bloom = { Intensity = b.Intensity, Size = b.Size, Threshold = b.Threshold }
		end
		local air = Lighting:FindFirstChildOfClass("Atmosphere")
		if air then
			s.atmosphere = { density = air.Density, haze = air.Haze }
		end
		saves = s
		envSaved = s
	end
	-- The world's haze, or the look's own air (the world's back for a look
	-- that does not say: T may have come from one that did).
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	local wasAir = if saves then saves.atmosphere else nil
	if air and wasAir then
		local want = env.atmosphere or wasAir
		air.Density, air.Haze = want.density, want.haze
	end
	-- The look's own sun, or the world's back (T may have come from a look
	-- that had one).
	local sun = env.sun
	local kept: EnvSaved = saves :: EnvSaved
	if sun then
		if not kept.sun then
			kept.sun = {
				clockTime = Lighting.ClockTime,
				latitude = Lighting.GeographicLatitude,
				brightness = Lighting.Brightness,
				color = Lighting.ColorShift_Top,
				exposure = Lighting.ExposureCompensation,
			}
		end
		Sky.hold(true)
		Lighting.GeographicLatitude = sun.latitude
		Lighting.ClockTime = sun.clockTime
		Lighting.Brightness = sun.brightness
		Lighting.ColorShift_Top = sun.color
		Lighting.ExposureCompensation = sun.exposure
		local g = current
		if g and RunService:IsStudio() then
			local to = g.viewFrame:VectorToObjectSpace(Lighting:GetSunDirection())
			if to:Dot(sun.toM.Unit) < SUN_TRUE then
				warn(`[Garage] the look's sun stands at {to}, not {sun.toM}: find its hour and latitude again (UI_SYSTEM.md "The garage's sun")`)
			end
		end
	else
		restoreSun(kept)
	end
	local box = GarageThemes.skies[env.sky]
	if sky and box and skyReady[env.sky] then
		local side = GarageThemes.skyImage(box.side)
		sky.SkyboxBk, sky.SkyboxFt, sky.SkyboxLf, sky.SkyboxRt = side, side, side, side
		sky.SkyboxUp, sky.SkyboxDn = GarageThemes.skyImage(box.up), GarageThemes.skyImage(box.down)
		sky.CelestialBodiesShown = false
	end
	Lighting.Ambient = env.ambient
	-- A look's own outdoor ambient, or the world's (T may come from one
	-- that had one).
	Lighting.OutdoorAmbient = env.outdoorAmbient or (saves :: EnvSaved).outdoor
	local b = bloomEffect()
	if b then
		b.Intensity, b.Size, b.Threshold = env.bloom.intensity, env.bloom.size, env.bloom.threshold
	end
	local grade = Lighting:FindFirstChild(GRADE) :: ColorCorrectionEffect?
	if not grade then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = GRADE
		cc.Parent = Lighting
		grade = cc
	end
	assert(grade)
	grade.Brightness = env.grade.brightness
	grade.Contrast = env.grade.contrast
	grade.Saturation = env.grade.saturation
	grade.TintColor = env.grade.tint
	local focus = Lighting:FindFirstChild(FOCUS) :: DepthOfFieldEffect?
	if env.dof then
		if not focus then
			local d = Instance.new("DepthOfFieldEffect")
			d.Name = FOCUS
			d.NearIntensity = 0
			d.Parent = Lighting
			focus = d
		end
		assert(focus)
		focus.FarIntensity = env.dof.farIntensity
		focus.InFocusRadius = env.dof.inFocusRadiusM / mps()
	elseif focus then
		focus:Destroy()
	end
	for _, p in floorParts do
		p.Reflectance = t.floorReflectView
	end
end

local function clearEnv()
	pcall(function()
		RunService:UnbindFromRenderStep(FOCUS_STEP)
	end)
	for _, name in { GRADE, FOCUS } do
		local e = Lighting:FindFirstChild(name)
		if e then
			e:Destroy()
		end
	end
	local s = envSaved
	envSaved = nil
	if s then
		restoreSun(s)
		Lighting.Ambient = s.ambient
		Lighting.OutdoorAmbient = s.outdoor
		local sky = Lighting:FindFirstChildOfClass("Sky")
		if sky and s.sky then
			for k, v in s.sky do
				(sky :: any)[k] = v
			end
		end
		local b = bloomEffect()
		if b and s.bloom then
			b.Intensity, b.Size, b.Threshold = s.bloom.Intensity, s.bloom.Size, s.bloom.Threshold
		end
		local air = Lighting:FindFirstChildOfClass("Atmosphere")
		if air and s.atmosphere then
			air.Density, air.Haze = s.atmosphere.density, s.atmosphere.haze
		end
	end
	local t = theme()
	for _, p in floorParts do
		p.Reflectance = t.floorReflect
	end
end

------------------------------------------------------------------------
-- The API.
------------------------------------------------------------------------

-- The garage is here (or here again): dress it.
function GarageInterior.apply(g: Garage)
	if current and current.folder == g.folder and built and built.Parent then
		return
	end
	current = g
	build()
end

function GarageInterior.themeId(): string
	return themeId
end

-- The dealership's showroom while it is open (GarageView): `id` is built
-- in place of the player's look, and nil puts theirs back. Call it with the
-- view shut; the view's opening grades and lights whatever is built.
function GarageInterior.force(id: string?)
	forced = if id and GarageThemes.themes[id] then id else nil
	local want = forced or GarageThemes.resolve(Players.LocalPlayer:GetAttribute(GarageThemes.ATTRIBUTE))
	if want ~= themeId then
		themeId = want
		build()
	end
end

-- The look sets the view's exposure itself (a sun of its own): its lights
-- are as its config says under either of the player's skies.
function GarageInterior.ownsExposure(): boolean
	return theme().env.sun ~= nil
end

-- The view's eye for this look, degrees round from the car's nose toward
-- its right (GarageThemes' `yawDeg`, else GarageConfig's).
function GarageInterior.yawDeg(): number
	return theme().yawDeg or GarageConfig.yawDeg
end

-- The view's lights for this look (GarageView makes them).
function GarageInterior.lights(): { GarageThemes.Light }
	local t = theme()
	local out = table.clone(t.lights)
	local wl = t.wallLamp
	if wl and wl.brightness > 0 then
		table.insert(out, {
			type = "SpotLight",
			positionM = wl.positionM - Vector3.new(0, 0.1, 0),
			aimM = wl.aimM,
			brightness = wl.brightness,
			rangeM = wl.rangeM,
			angleDeg = wl.angleDeg,
			color = t.colors.bulb,
		})
	end
	for _, sl in t.shopLights or ({} :: { GarageThemes.ShopLight }) do
		if sl.brightness > 0 then
			table.insert(out, {
				type = "SpotLight",
				positionM = sl.positionM - Vector3.new(0, 0.06, 0),
				aimM = sl.aimM,
				brightness = sl.brightness,
				rangeM = sl.rangeM,
				angleDeg = sl.angleDeg,
				color = sl.color,
				shadows = true,
			})
		end
	end
	for _, pd in t.pendants or ({} :: { GarageThemes.Pendant }) do
		if pd.brightness > 0 then
			-- Straight down from the bulb, warm like it.
			local bulb = pd.positionM - Vector3.new(0, 0.12, 0)
			table.insert(out, {
				type = "SpotLight",
				positionM = bulb,
				aimM = bulb - Vector3.new(0, 4, 0),
				brightness = pd.brightness,
				rangeM = pd.rangeM,
				angleDeg = pd.angleDeg,
				color = t.colors.lamp or t.colors.bulb,
			})
		end
	end
	return out
end

-- The factor on the interior's painted-on light (GarageConfig.bakedGlow)
-- while the view is open: the look's bakedGlowView, else 1.
function GarageInterior.bakedScale(): number
	if not viewOpen then
		return 1
	end
	return theme().bakedGlowView or 1
end

-- The view opened: the look's sky, ambient and grading, and depth of field
-- following the camera's distance to the turntable.
function GarageInterior.viewOpen()
	viewOpen = true
	viewSet(true)
	applyEnv()
	rebake()
	local g = current
	if not g then
		return
	end
	pcall(function()
		RunService:UnbindFromRenderStep(FOCUS_STEP)
	end)
	RunService:BindToRenderStep(FOCUS_STEP, Enum.RenderPriority.Camera.Value + 2, function()
		local focus = Lighting:FindFirstChild(FOCUS) :: DepthOfFieldEffect?
		local cam = Workspace.CurrentCamera
		if focus and cam and current then
			local aim = current.viewFrame * Vector3.new(0, 0.6 / mps(), 0)
			focus.FocusDistance = (cam.CFrame.Position - aim).Magnitude
		end
	end)
end

function GarageInterior.viewClose()
	viewOpen = false
	viewSet(false)
	clearEnv()
	rebake()
end

-- The soft shadow under the turntable car: a part the view moves with the
-- car (flat on the plate, centred on the axis), its footprint `sizeM`
-- (width, length) in metres. Rounded rectangles stacked from the footprint
-- inward, each faint, so it is darkest under the middle and fades out.
function GarageInterior.shadow(parent: Instance, sizeM: Vector2): Part
	local s = mps()
	local p = Instance.new("Part")
	p.Name = "GarageCarShadow"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	local w, l = sizeM.X * 1.18 / s, sizeM.Y * 1.1 / s
	p.Size = Vector3.new(w, 0.02, l)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Top
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	local px = 256
	g.CanvasSize = Vector2.new(px, math.floor(px * l / w))
	g.LightInfluence = 0
	g.Parent = p
	local layers = 7
	for i = 0, layers - 1 do
		local k = 1 - i * 0.07
		local fr = Instance.new("Frame")
		fr.AnchorPoint = Vector2.new(0.5, 0.5)
		fr.Position = UDim2.fromScale(0.5, 0.5)
		fr.Size = UDim2.fromScale(k, k - (1 - k) * 0.4)
		fr.BackgroundColor3 = Color3.new(0, 0, 0)
		fr.BackgroundTransparency = 0.84
		fr.BorderSizePixel = 0
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.45, 0)
		corner.Parent = fr
		fr.Parent = g
	end
	p.Parent = parent
	return p
end

-- Studio's T: the next look (only while the view is open).
function GarageInterior.cycle(): GarageThemes.Theme
	local i = table.find(GarageThemes.order, themeId) or 0
	local nextId = GarageThemes.order[i % #GarageThemes.order + 1]
	Players.LocalPlayer:SetAttribute(GarageThemes.ATTRIBUTE, nextId)
	return GarageThemes.themes[nextId]
end

-- The choice changed (T, or the attribute set by hand): rebuild, and if the
-- view is open regrade it; `relight` remakes the view's lights.
function GarageInterior.start(relight: () -> (), repaint: () -> ())
	rebake = repaint
	local player = Players.LocalPlayer
	-- Load the studio skies now, so they are ready by the time the view
	-- opens; a sky whose images do not load is never swapped in.
	task.spawn(function()
		for name, box in GarageThemes.skies do
			local images = { GarageThemes.skyImage(box.side), GarageThemes.skyImage(box.up), GarageThemes.skyImage(box.down) }
			local loaded = 0
			pcall(function()
				ContentProvider:PreloadAsync(images, function(_, status: Enum.AssetFetchStatus)
					if status == Enum.AssetFetchStatus.Success then
						loaded += 1
					end
				end)
			end)
			skyReady[name] = loaded == #images
		end
	end)
	themeId = GarageThemes.resolve(player:GetAttribute(GarageThemes.ATTRIBUTE))
	player:GetAttributeChangedSignal(GarageThemes.ATTRIBUTE):Connect(function()
		if forced then
			-- The dealership has the room: theirs is built when it closes.
			return
		end
		themeId = GarageThemes.resolve(player:GetAttribute(GarageThemes.ATTRIBUTE))
		build()
		if viewOpen then
			applyEnv()
			relight()
			rebake()
		end
	end)
end

return GarageInterior
