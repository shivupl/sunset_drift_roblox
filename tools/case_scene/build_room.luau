--!strict
-- Builds the room, the workbench and the hanging Lamp of the owner's case
-- opening (design_handoff_roblox_case_opening 2, README "Import" steps 4-5)
-- around workspace.CaseScene's toolbox, from the prototype's own layout
-- (Case Opening.html, metres). Run in Studio Edit (Command Bar or MCP) after
-- SetupScene.lua has made Toolbox.Root, then run SetupScene.lua again so the
-- lamp light lands in the Lamp. Re-running replaces the room and the lamp.
--
-- The prototype's world point p lands at Root * Rot(pi - 0.22) * (p - (0, 0.9, 0.08)) * S,
-- the same mapping as SetupScene's P(): the box stands at (0, 0.9, 0.08),
-- turned 0.22 rad, and Root faces the latch side.

local AssetService = game:GetService("AssetService")

local scene = workspace:FindFirstChild("CaseScene") :: Model
assert(scene, "no workspace.CaseScene")
local toolbox = scene:FindFirstChild("Toolbox") :: Model
local root = toolbox:FindFirstChild("Root") :: BasePart
assert(root, "run SetupScene.lua first (it makes Toolbox.Root)")
local S: number = toolbox:GetAttribute("StudsPerMeter") :: any

for _, n in { "Room", "Lamp" } do
	local old = scene:FindFirstChild(n)
	if old then
		old:Destroy()
	end
end

local base = root.CFrame * CFrame.Angles(0, math.pi - 0.22, 0) * CFrame.new(Vector3.new(0, -0.9, -0.08) * S)
local function world(cf: CFrame): CFrame
	return base * CFrame.new(cf.Position * S) * cf.Rotation
end
local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end

local C = {
	brick = Color3.fromHex("#8C5A4E"),
	floor = Color3.fromHex("#2B2624"),
	dark = Color3.fromHex("#1E1D21"),
	darkPaint = Color3.fromHex("#26242A"),
	peg = Color3.fromHex("#5A4636"),
	benchLeg = Color3.fromHex("#5C5046"),
	card = Color3.fromHex("#7A5D3E"),
	cardDark = Color3.fromHex("#4E3A28"),
	binBlue = Color3.fromHex("#2C3C58"),
	canRed = Color3.fromHex("#6A1C16"),
	canGrey = Color3.fromHex("#8A8A86"),
	woodHandle = Color3.fromHex("#7A5530"),
	steel = Color3.fromHex("#B9B6B2"),
	steelDull = Color3.fromHex("#6D6862"),
}
-- The generated surfaces made for the bench of 2026-11-17; one copy each
-- `tile` metres.
local BRICK = { image = "rbxassetid://93199230796700", tile = 0.9, tint = Color3.new(1, 1, 1) }
local WOOD = { image = "rbxassetid://98604956567023", tile = 0.8, tint = Color3.fromRGB(118, 100, 92) }

local room = Instance.new("Model")
room.Name = "Room"

local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shadow: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = shadow == true
	p.Size = size * S
	p.CFrame = world(cf)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function cylinder(parent: Instance, name: string, radius: number, length: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = block(parent, name, Vector3.new(length, radius * 2, radius * 2), cf * CFrame.Angles(0, 0, math.pi / 2), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end
local function skin(p: BasePart, tex: { image: string, tile: number, tint: Color3 }, faces: { Enum.NormalId }?)
	local list: { Enum.NormalId } = faces or (Enum.NormalId:GetEnumItems() :: any)
	for _, face in list do
		local t = Instance.new("Texture")
		t.Texture = tex.image
		t.Face = face
		t.StudsPerTileU = tex.tile * S
		t.StudsPerTileV = tex.tile * S
		t.Color3 = tex.tint
		t.Parent = p
	end
end
local rng = Random.new(1234567)
local function rnd(a: number, b: number): number
	return a + rng:NextNumber() * (b - a)
end

-- The shell: the prototype's walls are planes; these are thick, since the
-- light grid's cells are 4 studs and thin walls let light through.
local th = 0.25
block(room, "Floor", Vector3.new(14, th, 14), at(0, -th / 2, 0), C.floor, Enum.Material.Concrete)
skin(block(room, "BackWall", Vector3.new(8, 4.4, th), at(-0.3, 2.2, -1.95 - th / 2), C.brick), BRICK)
skin(block(room, "RightWall", Vector3.new(th, 4.4, 8), at(2.15 + th / 2, 2.2, 1.0), C.brick), BRICK)
skin(block(room, "LeftWall", Vector3.new(th, 4.4, 8), at(-2.7 - th / 2, 2.2, 1.0), C.brick), BRICK)
block(room, "FrontWall", Vector3.new(9, 4.4, th), at(0, 2.2, 5 + th / 2), C.dark)
block(room, "Ceiling", Vector3.new(9, th, 9.6), at(0, 3.35 + th / 2, 0.3), C.dark)
for i = -4, 4 do
	block(room, `Joist{i}`, Vector3.new(0.08, 0.16, 6), at(i * 0.65, 3.27, 0), C.dark)
end
block(room, "Pillar", Vector3.new(0.28, 4.4, 0.28), at(0.82, 2.2, -1.8), C.darkPaint)
block(room, "Pillar2", Vector3.new(0.24, 4.4, 0.24), at(2.02, 2.2, -1.82), C.darkPaint)
cylinder(room, "Conduit", 0.018, 4.4, at(0.58, 2.2, -1.9), C.canGrey:Lerp(C.dark, 0.5), Enum.Material.Metal)

-- The pegboard, left, and its tools.
block(room, "Pegboard", Vector3.new(1.8, 1.0, 0.015), at(-1.15, 1.55, -1.935), C.peg, Enum.Material.Plastic)
block(room, "PegTop", Vector3.new(1.86, 0.04, 0.03), at(-1.15, 2.07, -1.92), C.benchLeg, Enum.Material.Wood)
block(room, "PegFoot", Vector3.new(1.86, 0.04, 0.03), at(-1.15, 1.03, -1.92), C.benchLeg, Enum.Material.Wood)
local tx, ty, tz = -1.15, 1.55, -1.915
for _, h in { { -0.75, 0.05 }, { -0.62, 0.02 } } do
	cylinder(room, "HammerHandle", 0.013, 0.3, at(tx + h[1], ty + h[2], tz), C.woodHandle, Enum.Material.Wood)
	block(room, "HammerHead", Vector3.new(0.11, 0.028, 0.028), at(tx + h[1], ty + h[2] + 0.16, tz), C.steelDull, Enum.Material.Metal)
end
for i = 0, 5 do
	local l = 0.14 + i * 0.025
	block(room, `Spanner{i}`, Vector3.new(0.016, l, 0.005), at(tx - 0.42 + i * 0.06, ty + 0.12 - l / 2, tz), C.steel, Enum.Material.Metal)
end
block(room, "Saw", Vector3.new(0.42, 0.12, 0.003), at(tx + 0.15, ty + 0.25, tz), C.steel, Enum.Material.Metal)
block(room, "SawGrip", Vector3.new(0.1, 0.1, 0.02), at(tx + 0.4, ty + 0.25, tz), C.woodHandle, Enum.Material.Wood)
local drivers = { Color3.fromHex("#7A1A12"), Color3.fromHex("#1A3A6A"), Color3.fromHex("#B08A1A"), Color3.fromHex("#1A1A1A") }
for i = 0, 6 do
	cylinder(room, `Driver{i}`, 0.011, 0.09, at(tx + 0.1 + i * 0.045, ty - 0.12, tz), drivers[i % 4 + 1], Enum.Material.SmoothPlastic)
	cylinder(room, `DriverShaft{i}`, 0.003, 0.1, at(tx + 0.1 + i * 0.045, ty - 0.215, tz), C.steel, Enum.Material.Metal)
end
block(room, "Can", Vector3.new(0.05, 0.2, 0.02), at(tx + 0.75, ty + 0.1, tz), C.canRed, Enum.Material.Metal)
block(room, "Shelf", Vector3.new(1.8, 0.03, 0.32), at(-1.15, 2.2, -1.8), C.benchLeg, Enum.Material.Wood)
for i = 0, 8 do
	local x = -1.95 + i * 0.2 + rnd(-0.03, 0.03)
	if i % 3 == 0 then
		cylinder(room, `ShelfTin{i}`, 0.055, 0.13, at(x, 2.28, -1.8), if i % 2 == 0 then C.canRed else C.canGrey, Enum.Material.Metal)
	else
		local s = rnd(0.1, 0.18)
		local h = s * rnd(0.6, 1.1)
		block(room, `ShelfBox{i}`, Vector3.new(s, h, s), at(x, 2.215 + h / 2, -1.8), if rng:NextNumber() < 0.5 then C.card else C.cardDark, Enum.Material.Cardboard)
	end
end
-- The low bench under it.
block(room, "BackBench", Vector3.new(2.0, 0.06, 0.65), at(-1.15, 0.88, -1.6), C.benchLeg, Enum.Material.Wood)
for _, x in { -2.1, -0.2 } do
	block(room, "BackBenchLeg", Vector3.new(0.08, 0.88, 0.08), at(x, 0.44, -1.6), C.benchLeg, Enum.Material.Wood)
end
block(room, "BackBenchShelf", Vector3.new(1.9, 0.03, 0.55), at(-1.15, 0.25, -1.6), C.benchLeg, Enum.Material.Wood)
block(room, "BackBox", Vector3.new(0.24, 0.18, 0.22), at(-0.85, 1.0, -1.62), C.card, Enum.Material.Cardboard)
block(room, "BackCase", Vector3.new(0.34, 0.14, 0.2), at(-1.45, 0.98, -1.58), C.canRed, Enum.Material.Metal)
cylinder(room, "BackTin", 0.085, 0.2, at(-1.85, 1.01, -1.6), C.canGrey, Enum.Material.Metal)
block(room, "Vise", Vector3.new(0.16, 0.1, 0.1), at(-0.5, 0.96, -1.5), C.dark, Enum.Material.Metal)
block(room, "ViseJaw", Vector3.new(0.04, 0.1, 0.14), at(-0.5, 1.04, -1.5), C.dark, Enum.Material.Metal)
cylinder(room, "Drum", 0.14, 0.32, at(-1.6, 0.41, -1.55), C.dark, Enum.Material.Metal)

-- Steel shelving, right.
for _, x in { 1.15, 1.88 } do
	for _, z in { -1.86, -1.44 } do
		block(room, "RackPost", Vector3.new(0.035, 2.3, 0.035), at(x, 1.15, z), C.dark, Enum.Material.Metal)
	end
end
for s = 0, 4 do
	local y = 0.3 + s * 0.48
	block(room, `Rack{s}`, Vector3.new(0.78, 0.025, 0.44), at(1.515, y, -1.65), C.dark, Enum.Material.Metal)
	local x = 1.2
	local n = 0
	while x < 1.8 do
		n += 1
		local w, h = rnd(0.12, 0.26), rnd(0.08, 0.24)
		if x + w > 1.85 then
			break
		end
		local kind = rng:NextNumber()
		if kind < 0.25 then
			cylinder(room, `RackTin{s}_{n}`, w * 0.35, h, at(x + w / 2, y + h / 2 + 0.013, -1.65), if rng:NextNumber() < 0.5 then C.canGrey else C.canRed, Enum.Material.Metal)
		else
			local c = if kind < 0.55 then C.binBlue elseif kind < 0.8 then C.card else C.cardDark
			block(room, `RackBox{s}_{n}`, Vector3.new(w, h, 0.24), at(x + w / 2, y + h / 2 + 0.013, -1.65), c, if kind < 0.55 then Enum.Material.Plastic else Enum.Material.Cardboard)
		end
		x += w + rnd(0.01, 0.05)
	end
end
-- The rolling tool chest, right.
block(room, "Chest", Vector3.new(0.6, 1.05, 0.5), at(1.82, 0.56, -0.5), C.darkPaint, Enum.Material.Metal)
for i = 0, 6 do
	block(room, `ChestSeam{i}`, Vector3.new(0.004, 0.12, 0.46), at(1.515, 0.2 + i * 0.13, -0.5), C.dark, Enum.Material.Metal)
	block(room, `ChestPull{i}`, Vector3.new(0.012, 0.012, 0.2), at(1.51, 0.25 + i * 0.13, -0.5), C.steel, Enum.Material.Metal)
end

-- The workbench the box stands on (its top at 0.9 m), and what lies on it.
local bench = CFrame.new(0.1, 0, 0.2) * CFrame.Angles(0, -0.1, 0)
local top = block(room, "BenchTop", Vector3.new(3.0, 0.078, 1.4), bench * at(0, 0.861, 0), Color3.new(1, 1, 1), Enum.Material.Wood, true)
skin(top, WOOD, { Enum.NormalId.Top, Enum.NormalId.Front, Enum.NormalId.Back })
for _, xz in { { -1.38, -0.6 }, { 1.38, -0.6 }, { -1.38, 0.6 }, { 1.38, 0.6 } } do
	block(room, "BenchLeg", Vector3.new(0.1, 0.83, 0.1), bench * at(xz[1], 0.415, xz[2]), C.benchLeg, Enum.Material.Wood)
end
block(room, "BenchApron", Vector3.new(2.7, 0.1, 0.04), bench * at(0, 0.77, 0.62), C.benchLeg, Enum.Material.Wood)
block(room, "BenchShelf", Vector3.new(2.8, 0.04, 1.2), bench * at(0, 0.18, 0), C.benchLeg, Enum.Material.Wood)
local sd = bench * CFrame.new(0.72, 0.9, 0.02) * CFrame.Angles(0, 0.7, 0)
cylinder(room, "Screwdriver", 0.012, 0.09, sd * at(0, 0.013, 0) * CFrame.Angles(0, 0, math.pi / 2), C.canRed, Enum.Material.SmoothPlastic)
cylinder(room, "ScrewdriverShaft", 0.0035, 0.11, sd * at(0.1, 0.013, 0) * CFrame.Angles(0, 0, math.pi / 2), C.steel, Enum.Material.Metal)
for _, xz in { { 0.42, -0.05 }, { 0.55, 0.18 }, { 0.88, 0.1 }, { -0.35, -0.2 }, { -0.62, 0.05 }, { 0.3, 0.3 }, { 1.0, -0.15 } } do
	cylinder(room, "Nut", 0.008, 0.006, bench * at(xz[1], 0.903, xz[2]) * CFrame.Angles(0, xz[1] * 7, 0), C.steelDull, Enum.Material.Metal)
end
for _, xz in { { 0.5, 0.05 }, { 0.75, 0.25 }, { -0.4, -0.05 }, { 0.2, -0.22 }, { 0.95, 0.3 } } do
	cylinder(room, "Bolt", 0.0025, 0.03, bench * at(xz[1], 0.9025, xz[2]) * CFrame.Angles(math.pi / 2, 0, xz[1] * 5), C.steelDull, Enum.Material.Metal)
end
local wr = bench * CFrame.new(-0.5, 0.903, -0.12) * CFrame.Angles(0, -0.4, 0)
block(room, "Wrench", Vector3.new(0.2, 0.006, 0.018), wr, C.steelDull, Enum.Material.Metal)
cylinder(room, "WrenchRing", 0.018, 0.006, wr * at(0.1, 0, 0), C.steelDull, Enum.Material.Metal)
cylinder(room, "WrenchJaw", 0.016, 0.006, wr * at(-0.105, 0, 0), C.steelDull, Enum.Material.Metal)
room.Parent = scene

-- The Lamp (README step 4): cord from the ceiling, a dish shade, a Neon bulb,
-- and the light cone Beam (step 5b). SetupScene puts its pivot at the top
-- and its light inside it; CaseOpening swings it.
local lamp = Instance.new("Model")
lamp.Name = "Lamp"
local px, pz, LY = 0.1, 0.3, 3.35 - 1.5
local shadeColor = Color3.fromHex("#2C2E2C")
cylinder(lamp, "Cord", 0.0045, 1.36, at(px, 3.35 - 0.68, pz) * CFrame.Angles(0, 0, math.pi / 2), C.dark)
cylinder(lamp, "Socket", 0.025, 0.07, at(px, LY + 0.165, pz) * CFrame.Angles(0, 0, math.pi / 2), shadeColor, Enum.Material.Metal)
local ok, got = pcall(function()
	-- The dome shade generated for the bench (2026-11-17), at the
	-- prototype's 0.194 m radius.
	return AssetService:CreateMeshPartAsync("rbxassetid://111519206145669")
end)
if ok and got then
	local shade = got :: MeshPart
	shade.Name = "Shade"
	shade.Anchored = true
	shade.CanCollide = false
	shade.CanQuery = false
	shade.CanTouch = false
	shade.CastShadow = false
	shade.TextureID = "rbxassetid://81525084780327"
	shade.Color = shadeColor
	shade.Size = Vector3.new(0.388, 0.135, 0.389) * S
	shade.CFrame = world(at(px, LY + 0.0675, pz))
	shade.Parent = lamp
end
local glow = cylinder(lamp, "ShadeGlow", 0.167, 0.004, at(px, LY + 0.03, pz) * CFrame.Angles(0, 0, math.pi / 2), Color3.fromHex("#FFE2B0"), Enum.Material.Neon)
glow.Transparency = 0.35
local bulb = block(lamp, "Bulb", Vector3.new(0.068, 0.085, 0.068), at(px, LY + 0.03, pz), Color3.fromHex("#FFE2B0"), Enum.Material.Neon)
bulb.Shape = Enum.PartType.Ball
local a0 = Instance.new("Attachment")
a0.Name = "A0"
a0.Parent = bulb
local a1 = Instance.new("Attachment")
a1.Name = "A1"
a1.Position = Vector3.new(0, -0.84 * S, 0)
a1.Parent = bulb
local beam = Instance.new("Beam")
beam.Attachment0 = a0
beam.Attachment1 = a1
local k = S / 3.57
beam.Width0 = 0.6 * k
beam.Width1 = 3 * k
beam.Color = ColorSequence.new(Color3.fromHex("#FFC48A"))
beam.Transparency = NumberSequence.new(0.85, 1)
beam.LightEmission = 1
beam.LightInfluence = 0
beam.FaceCamera = true
beam.Segments = 1
beam.Parent = bulb
lamp.Parent = scene
print(`[CaseRoom] room {#room:GetChildren()} parts, lamp {#lamp:GetChildren()} parts, S = {S}`)
