--!strict
-- The daily case opened on the workbench: the owner's pick of 2026-11-17,
-- concept case_A_bench, built as a real scene (CaseBenchConfig has every
-- number and why). Four beats, as the concept's four frames:
--   1  the red toolbox on a worn bench under one pendant lamp, the camera
--      low and close, the room dim; DAILY CASE along the foot
--   2  the camera pushes in; the box jolts (more times the better the tier),
--      its latches flip, dust lifts off the bench, the lamp swings
--   3  the lid is thrown open and light in the tier's colour falls up the lid
--      and tints the room; the item rises out on a shop cloth
--   4  the item stands on the bench in front of the box, the camera back and
--      to the right, the glass card beside it: the name, the tier, EQUIP and
--      COLLECT
-- The server has rolled and granted before this plays: nothing here changes
-- what was won. A tap before the card jumps to it. Under Reduce Motion it
-- opens at the card.
--
-- The set is built on this client alone, far above the map, and torn down
-- after; the room's light (ambient, bloom, grading, depth of field) is set
-- while it plays and put back. The menu stands aside meanwhile (its page
-- asks it to: Page.Shell.aside).
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("CaseBenchConfig"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local Client = script.Parent
local UIKit = require(Client:WaitForChild("UIKit"))
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local TierMark = require(UI:WaitForChild("Components"):WaitForChild("TierMark"))
local Garage = Client:WaitForChild("Garage")
local ItemArt = require(Garage:WaitForChild("Looks"):WaitForChild("ItemArt"))
local GarageSounds = require(Garage:WaitForChild("GarageSounds"))
local Sky = require(Client:WaitForChild("Sky"))

local CaseBench = {}

export type Info = {
	tier: string,
	item: string,
	-- The card's chip: NEW, or what a duplicate paid.
	chip: string,
	-- EQUIP shows (you are in a car and the item can go on it).
	canEquip: boolean,
	-- After the scene has gone and the menu is back: EQUIP or COLLECT.
	onClose: (equip: boolean) -> (),
	-- The scene is fading out: the menu may come back under the cover.
	onLeaving: (() -> ())?,
}

local STEP = "HajwalaCaseBench"
local GRADE = "CaseBenchGrade"
local FOCUS = "CaseBenchFocus"
local OPEN_ATTRIBUTE = "GarageOpen"
-- CameraRig.HELD (not required here: the car camera's module pulls in the
-- drive's config and its views).
local HELD = "CameraHeld"
local DISPLAY_ORDER = 30
local HOLD_ATTRIBUTE = "CaseBenchAt"

local player = Players.LocalPlayer
local playing = false

function CaseBench.look(): string
	local raw = player:GetAttribute(Config.ATTRIBUTE)
	return if raw == "card" then "card" else "bench"
end

function CaseBench.playing(): boolean
	return playing
end

------------------------------------------------------------------------
-- Building.
------------------------------------------------------------------------

local O = Config.origin
local S = Config.scale

-- Set space (studs as the config writes them, about the origin) to the
-- world: drawn S times larger.
local function world(cf: CFrame): CFrame
	return CFrame.new(O + (cf.Position - O) * S) * cf.Rotation
end

local function block(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shadow: boolean?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = shadow ~= false
	p.Size = size * S
	p.CFrame = world(cf)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- A box between two corners, in set studs.
local function slab(parent: Instance, name: string, a: Vector3, b: Vector3, color: Color3, material: Enum.Material?, shadow: boolean?): Part
	local lo, hi = a:Min(b), a:Max(b)
	return block(parent, name, hi - lo, CFrame.new(O + (lo + hi) / 2), color, material, shadow)
end

local function wedge(parent: Instance, name: string, size: Vector3, color: Color3, material: Enum.Material): WedgePart
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Anchored = true
	w.CanCollide = false
	w.CanQuery = false
	w.CanTouch = false
	w.Size = size * S
	w.Color = color
	w.Material = material
	w.Parent = parent
	return w
end

local function cylinder(parent: Instance, name: string, length: number, diameter: number, color: Color3, material: Enum.Material?): Part
	local p = block(parent, name, Vector3.new(length, diameter, diameter), CFrame.new(O), color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- A generated surface on every face of a part (CaseBenchConfig.textures),
-- one copy each `tile` set studs.
local function skin(p: BasePart, tex: { image: string, tile: number })
	for _, face in Enum.NormalId:GetEnumItems() do
		local t = Instance.new("Texture")
		t.Texture = tex.image
		t.Face = face
		t.StudsPerTileU = tex.tile * S
		t.StudsPerTileV = tex.tile * S
		local tint: Color3? = (tex :: any).tint
		t.Color3 = tint or Color3.new(1, 1, 1)
		t.Parent = p
	end
end

-- A piece of a moving assembly and where it sits on its pivot.
type Piece = { part: BasePart, rel: CFrame }

type Set = {
	folder: Folder,
	lidWash: Frame,
	hinge: CFrame,
	height: number,
	body: { Piece },
	lid: { Piece },
	latches: { { pivot: CFrame, pieces: { Piece } } },
	cloth: { BasePart },
	spread: BasePart,
	item: { Piece },
	itemLift: number, -- the item's middle over its lowest point
	lamp: { Piece },
	glow: PointLight,
	lidGlow: PointLight,
	room: PointLight,
	dust: { ParticleEmitter },
}

local function room(f: Folder)
	local r = Config.room
	local x0, x1, y0, y1, z0, z1 = r.leftX, r.rightX, r.floorY, r.ceilingY, r.backZ, r.frontZ
	local t = 1
	slab(f, "Floor", Vector3.new(x0, y0 - t, z0), Vector3.new(x1, y0, z1), r.floor, Enum.Material.Concrete)
	-- The ceiling, open over the box for the sun (CaseBenchConfig.sun).
	local sun = Config.sun
	local through = sun.pool + sun.toward.Unit * (y1 / sun.toward.Unit.Y)
	local hx0, hx1 = through.X - sun.hole.X / 2, through.X + sun.hole.X / 2
	local hz0, hz1 = through.Z - sun.hole.Y / 2, through.Z + sun.hole.Y / 2
	slab(f, "CeilingBack", Vector3.new(x0, y1, z0), Vector3.new(x1, y1 + t, hz0), r.ceiling, Enum.Material.SmoothPlastic)
	slab(f, "CeilingFront", Vector3.new(x0, y1, hz1), Vector3.new(x1, y1 + t, z1), r.ceiling, Enum.Material.SmoothPlastic)
	slab(f, "CeilingLeft", Vector3.new(x0, y1, hz0), Vector3.new(hx0, y1 + t, hz1), r.ceiling, Enum.Material.SmoothPlastic)
	slab(f, "CeilingRight", Vector3.new(hx1, y1, hz0), Vector3.new(x1, y1 + t, hz1), r.ceiling, Enum.Material.SmoothPlastic)
	for _, w in {
		slab(f, "BackWall", Vector3.new(x0, y0, z0 - t), Vector3.new(x1, y1, z0), r.brick, Enum.Material.SmoothPlastic),
		slab(f, "FrontWall", Vector3.new(x0, y0, z1), Vector3.new(x1, y1, z1 + t), r.brick, Enum.Material.SmoothPlastic),
		slab(f, "LeftWall", Vector3.new(x0 - t, y0, z0), Vector3.new(x0, y1, z1), r.brick, Enum.Material.SmoothPlastic),
		slab(f, "RightWall", Vector3.new(x1, y0, z0), Vector3.new(x1 + t, y1, z1), r.brick, Enum.Material.SmoothPlastic),
	} do
		skin(w, Config.textures.brick)
	end

	-- Back left: a pegboard with tools hung on it, two shelves of boxes and
	-- tins over it, a low bench under it (the concept's left half).
	local pz = z0 + 0.3
	slab(f, "Pegboard", Vector3.new(-40, 0, pz - 0.3), Vector3.new(-12, 11, pz), r.peg, Enum.Material.Plastic)
	for i, x in { -36, -33.5, -30, -27, -22.5, -19, -15.5 } do
		local h = 3 + (i % 3)
		slab(f, `Tool{i}`, Vector3.new(x - 0.18, 8.5 - h, pz), Vector3.new(x + 0.18, 9, pz + 0.25), r.steel:Lerp(Color3.new(1, 1, 1), 0.35), Enum.Material.Metal)
	end
	for s, y in { 13, 19.5 } do
		slab(f, `Shelf{s}`, Vector3.new(-41, y - 0.4, pz), Vector3.new(-10, y, pz + 3.2), r.steel, Enum.Material.Metal)
		local x = -39
		local n = 0
		while x < -12 do
			n += 1
			local w = 1.6 + ((n * 7) % 5) * 0.5
			local h = 1.4 + ((n * 3) % 4) * 0.55
			local tin = (n % 3) == 0
			local c = if tin then r.steel:Lerp(r.peg, 0.4) else r.card:Lerp(r.peg, (n % 2) * 0.35)
			slab(f, `Thing{s}_{n}`, Vector3.new(x, y, pz + 0.4), Vector3.new(x + w, y + h, pz + 2.6), c, if tin then Enum.Material.Metal else Enum.Material.Cardboard)
			x += w + 0.6 + ((n * 5) % 3) * 0.8
		end
	end
	slab(f, "LowBench", Vector3.new(-41, -1.2, pz), Vector3.new(-12, -0.2, pz + 6), Config.bench.top:Lerp(r.peg, 0.5), Enum.Material.WoodPlanks)
	slab(f, "LowBox", Vector3.new(-30, -0.2, pz + 1.5), Vector3.new(-27, 1.8, pz + 4), r.card, Enum.Material.Cardboard)

	-- Back right: steel shelving with boxes, the corner's column, a tool chest.
	local sx0, sx1 = 6, 18
	for _, x in { sx0, sx1 } do
		for _, z in { pz + 0.4, pz + 3.6 } do
			slab(f, "Post", Vector3.new(x - 0.2, y0, z - 0.2), Vector3.new(x + 0.2, 21, z + 0.2), r.steel, Enum.Material.Metal)
		end
	end
	for i, y in { -6, 0, 6, 12, 18 } do
		slab(f, `Rack{i}`, Vector3.new(sx0, y - 0.3, pz + 0.2), Vector3.new(sx1, y, pz + 3.8), r.steel, Enum.Material.Metal)
		if i % 2 == 1 or i == 4 then
			slab(f, `RackBox{i}`, Vector3.new(sx0 + 1 + i * 0.4, y, pz + 0.8), Vector3.new(sx0 + 5 + i * 0.4, y + 2.8, pz + 3.4), r.card, Enum.Material.Cardboard)
		end
	end
	slab(f, "Column", Vector3.new(x1 - 5, y0, z0), Vector3.new(x1 - 2, y1, z0 + 3), r.column, Enum.Material.Concrete)
	slab(f, "Chest", Vector3.new(x1 - 8, y0, z0 + 8), Vector3.new(x1, 4, z0 + 15), r.chest, Enum.Material.Metal)
	for i = 1, 5 do
		local y = 3.2 - i * 2.6
		slab(f, `Drawer{i}`, Vector3.new(x1 - 8.1, y, z0 + 8.4), Vector3.new(x1 - 7.95, y + 0.25, z0 + 14.6), r.steel:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Metal)
	end
end

local function bench(f: Folder)
	local b = Config.bench
	local top = slab(f, "BenchTop", Vector3.new(b.left, -b.thick, b.back), Vector3.new(b.right, 0, b.front), b.top, Enum.Material.Wood)
	top.CastShadow = true
	skin(top, Config.textures.bench)
	local fy = Config.room.floorY
	for i, x in { b.left + 1.5, b.right - 1.5 } do
		for j, z in { b.back + 1, b.front - 1.2 } do
			slab(f, `Leg{i}{j}`, Vector3.new(x - 0.6, fy, z - 0.6), Vector3.new(x + 0.6, -b.thick, z + 0.6), b.leg, Enum.Material.Wood)
		end
	end
	-- A wrench and a screwdriver lying on the bench (the concept's right).
	local steel = Config.box.steel:Lerp(Color3.new(0, 0, 0), 0.25)
	block(f, "Wrench", Vector3.new(2.4, 0.08, 0.26), CFrame.new(O + Vector3.new(6.4, 0.04, 1.2)) * CFrame.Angles(0, math.rad(18), 0), steel, Enum.Material.Metal)
	block(f, "Driver", Vector3.new(1.9, 0.12, 0.16), CFrame.new(O + Vector3.new(9.2, 0.06, -0.6)) * CFrame.Angles(0, math.rad(-12), 0), Color3.fromRGB(60, 36, 28), Enum.Material.Plastic)
end

-- The toolbox. The body's pieces sit on the box's base (its foot's middle);
-- the lid's on its hinge (the body's back top edge); each latch's on its own
-- pivot low on the body's front.
local function toolbox(f: Folder): ({ Piece }, { Piece }, { { pivot: CFrame, pieces: { Piece } } }, { BasePart })
	local c = Config.box
	local L, H, D, w = c.length, c.height, c.depth, c.wall
	local body: { Piece } = {}
	local function add(list: { Piece }, p: BasePart, rel: CFrame)
		table.insert(list, { part = p, rel = rel })
	end
	local metal = Enum.Material.Metal
	-- The painted parts: the worn red over satin plastic (Metal reflected
	-- the world's orange sky through the paint).
	local paint = Enum.Material.SmoothPlastic
	add(body, block(f, "Floor", Vector3.new(L, w, D), CFrame.new(O), c.red, paint), CFrame.new(0, w / 2, 0))
	add(body, block(f, "Front", Vector3.new(L, H, w), CFrame.new(O), c.red, paint), CFrame.new(0, H / 2, D / 2 - w / 2))
	add(body, block(f, "Back", Vector3.new(L, H, w), CFrame.new(O), c.red, paint), CFrame.new(0, H / 2, -D / 2 + w / 2))
	add(body, block(f, "Left", Vector3.new(w, H, D - 2 * w), CFrame.new(O), c.red, paint), CFrame.new(-L / 2 + w / 2, H / 2, 0))
	add(body, block(f, "Right", Vector3.new(w, H, D - 2 * w), CFrame.new(O), c.red, paint), CFrame.new(L / 2 - w / 2, H / 2, 0))
	-- The rolled rim round the body's top, and a band at its foot.
	add(body, block(f, "Rim", Vector3.new(L + 0.06, 0.14, D + 0.06), CFrame.new(O), c.red:Lerp(Color3.new(0, 0, 0), 0.12), paint), CFrame.new(0, H - 0.07, 0))
	add(body, block(f, "Foot", Vector3.new(L + 0.04, 0.16, D + 0.04), CFrame.new(O), c.red:Lerp(Color3.new(0, 0, 0), 0.3), paint), CFrame.new(0, 0.08, 0))
	-- What it holds, dark, under the cloth.
	local fill = H * 0.55
	add(body, block(f, "Contents", Vector3.new(L - 2 * w, fill, D - 2 * w), CFrame.new(O), c.inside, Enum.Material.SmoothPlastic, false), CFrame.new(0, w + fill / 2, 0))

	-- The lid: a straight band, then a crown sloping front and back.
	local lid: { Piece } = {}
	local L2, D2 = L + 0.12, D + 0.12
	local lip, crown = c.lip, c.crown
	local mid = D / 2
	add(lid, block(f, "LidLip", Vector3.new(L2, lip, D2), CFrame.new(O), c.red, paint), CFrame.new(0, lip / 2, mid))
	add(lid, block(f, "LidCrown", Vector3.new(L2, crown, D2 * 0.5), CFrame.new(O), c.red, paint), CFrame.new(0, lip + crown / 2, mid))
	local back = wedge(f, "LidBack", Vector3.new(L2, crown, D2 * 0.25), c.red, paint)
	add(lid, back, CFrame.new(0, lip + crown / 2, mid - D2 * 0.375))
	local front = wedge(f, "LidFront", Vector3.new(L2, crown, D2 * 0.25), c.red, paint)
	add(lid, front, CFrame.new(0, lip + crown / 2, mid + D2 * 0.375) * CFrame.Angles(0, math.pi, 0))
	-- The handle: two posts and a bar.
	local top = lip + crown
	for i, x in { -1.2, 1.2 } do
		add(lid, block(f, `Post{i}`, Vector3.new(0.22, 0.7, 0.22), CFrame.new(O), c.handle, metal), CFrame.new(x, top + 0.35, mid))
	end
	add(lid, cylinder(f, "Bar", 2.62, 0.26, c.handle, metal), CFrame.new(0, top + 0.72, mid))
	-- The catches the latches hook on, on the lid's front band.
	for i, x in { -c.latchX, c.latchX } do
		add(lid, block(f, `Catch{i}`, Vector3.new(0.62, 0.3, 0.08), CFrame.new(O), c.steel, metal), CFrame.new(x, lip * 0.45, D + 0.06 + 0.04))
	end

	-- The latches: a steel plate from low on the body's front up over the
	-- lid's band, hinged at its foot.
	local latches = {}
	for i, x in { -c.latchX, c.latchX } do
		local pieces: { Piece } = {}
		local plate = block(f, `Latch{i}`, Vector3.new(0.36, 1.0, 0.07), CFrame.new(O), c.steel, metal)
		plate.Reflectance = 0.25
		add(pieces, plate, CFrame.new(0, 0.5, 0.035))
		add(pieces, block(f, `LatchLoop{i}`, Vector3.new(0.46, 0.12, 0.14), CFrame.new(O), c.steel:Lerp(Color3.new(0, 0, 0), 0.3), metal), CFrame.new(0, 0.95, 0.08))
		add(pieces, block(f, `LatchRib{i}`, Vector3.new(0.12, 0.62, 0.05), CFrame.new(O), c.steel:Lerp(Color3.new(0, 0, 0), 0.25), metal), CFrame.new(0, 0.42, 0.09))
		table.insert(latches, { pivot = CFrame.new(x, H - 0.77, D / 2 + 0.02), pieces = pieces })
		-- The latch's plate on the body, under it.
		add(body, block(f, `LatchPlate{i}`, Vector3.new(0.5, 0.34, 0.05), CFrame.new(O), c.steel:Lerp(Color3.new(0, 0, 0), 0.2), metal), CFrame.new(x, H - 0.84, D / 2 + 0.025))
	end

	-- The cloth in the box: over the contents and over the front wall, seen
	-- once the lid is up.
	local cl = Config.cloth.color
	local fabric = Enum.Material.Fabric
	local cloth: { BasePart } = {}
	local function rag(name: string, size: Vector3, rel: CFrame)
		local p = block(f, name, size, CFrame.new(O), cl, fabric)
		add(body, p, rel)
		p.Transparency = 1
		table.insert(cloth, p)
	end
	local over = w + fill + 0.05
	rag("RagTop", Vector3.new(L * 0.7, 0.09, D - 0.5), CFrame.new(-0.4, over, 0) * CFrame.Angles(math.rad(2), math.rad(4), 0))
	rag("RagRim", Vector3.new(2.8, 0.09, 1.1), CFrame.new(-0.7, H + 0.06, D / 2 - 0.35) * CFrame.Angles(math.rad(6), 0, math.rad(-3)))
	-- Over the front wall in strips, each hanging its own length at its own
	-- angle, so the edge falls in folds (the concept's rag), not as a board.
	for i, st in {
		{ x = -2.0, w = 0.75, hang = 1.1, deg = 66, yaw = -10, roll = 8 },
		{ x = -1.4, w = 0.7, hang = 1.7, deg = 76, yaw = 4, roll = -5 },
		{ x = -0.8, w = 0.75, hang = 2.0, deg = 82, yaw = -3, roll = 4 },
		{ x = -0.2, w = 0.7, hang = 1.6, deg = 72, yaw = 8, roll = -8 },
		{ x = 0.35, w = 0.6, hang = 0.9, deg = 60, yaw = -6, roll = 10 },
	} do
		local a = math.rad(st.deg)
		rag(`RagHang{i}`, Vector3.new(st.w, 0.09, st.hang), CFrame.new(st.x, H + 0.05 - math.sin(a) * st.hang / 2, D / 2 + 0.07 + math.cos(a) * st.hang / 2) * CFrame.Angles(a, math.rad(st.yaw), math.rad(st.roll)))
	end
	for _, list in { body, lid } do
		for _, pc in list do
			if pc.part.Material == paint and pc.part.Name ~= "Contents" then
				skin(pc.part, Config.textures.box)
			end
		end
	end
	for _, p in cloth do
		skin(p, Config.textures.cloth)
		for _, tx in p:GetChildren() do
			if tx:IsA("Texture") then
				tx.Transparency = 1
			end
		end
	end
	return body, lid, latches, cloth
end

type MeshDef = { mesh: string, tex: string, size: Vector3, at: Vector3 }

-- A generated model's part (CaseBenchConfig.meshes) at `size` world studs;
-- nil if the mesh could not be had.
local function mesh(f: Folder, name: string, def: MeshDef, size: Vector3, textured: boolean?): MeshPart?
	local ok, got = pcall(function()
		return AssetService:CreateMeshPartAsync(def.mesh)
	end)
	if not ok or not got then
		warn(`[CaseBench] {name}: {got}`)
		return nil
	end
	local p = got :: MeshPart
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Size = size
	if textured ~= false then
		p.TextureID = (def :: any).skin or def.tex
	end
	p.CFrame = CFrame.new(O)
	p.Parent = f
	return p
end

type Box = {
	body: { Piece },
	lid: { Piece },
	latches: { { pivot: CFrame, pieces: { Piece } } },
	cloth: { BasePart },
	hinge: CFrame, -- the lid's hinge on the box's base (set studs)
	height: number, -- the body's top over its foot (set studs)
	depth: number,
}

-- The generated toolbox: turned to face the camera, drawn to box.length.
-- Nil if any of its meshes could not be had.
local function meshToolbox(f: Folder): Box?
	local M = Config.meshes
	local k = Config.box.length * S / M.body.size.X
	local turn = CFrame.Angles(0, math.pi, 0)
	-- A point as generated, in set studs on the box's base.
	local function nat(v: Vector3): Vector3
		return Vector3.new(-v.X, v.Y, -v.Z) * k / S
	end
	local parts: { [string]: MeshPart } = {}
	for _, name in { "body", "lid", "handle", "latchL", "latchR" } do
		local def: MeshDef = (M :: any)[name]
		local p = mesh(f, `Box_{name}`, def, def.size * k)
		if not p then
			for _, q in parts do
				q:Destroy()
			end
			return nil
		end
		p.CastShadow = true
		parts[name] = p
	end
	local hingeAt = nat(Vector3.new(0, M.lid.at.Y - M.lid.size.Y / 2, M.lid.at.Z + M.lid.size.Z / 2))
	local body: { Piece } = { { part = parts.body :: BasePart, rel = CFrame.new(nat(M.body.at)) * turn } }
	local lid: { Piece } = {
		{ part = parts.lid :: BasePart, rel = CFrame.new(nat(M.lid.at) - hingeAt) * turn },
		{ part = parts.handle :: BasePart, rel = CFrame.new(nat(M.handle.at) - hingeAt) * turn },
	}
	local latches = {}
	for _, name in { "latchL", "latchR" } do
		local def: MeshDef = (M :: any)[name]
		local foot = Vector3.new(def.at.X, def.at.Y - def.size.Y / 2, def.at.Z)
		table.insert(latches, {
			pivot = CFrame.new(nat(foot)),
			pieces = { { part = parts[name] :: BasePart, rel = CFrame.new(nat(def.at) - nat(foot)) * turn } },
		})
	end
	local H = M.body.size.Y * k / S
	local D = M.body.size.Z * k / S
	-- The rags: one over the contents (it hides the body's shut top), one
	-- hanging over the front wall; seen once the lid is up.
	local cloth: { BasePart } = {}
	local top = mesh(f, "RagTop", M.rag, Vector3.new(Config.box.length * 0.72 * S, 0.7, (D - 0.3) * S))
	if top then
		table.insert(body, { part = top :: BasePart, rel = CFrame.new(-0.3, H - 0.02, 0) * CFrame.Angles(0, math.rad(4), 0) })
		table.insert(cloth, top)
	end
	local hang = mesh(f, "RagHang", M.drape, Vector3.new(2.6 * S, 1.5 * S, 0.5))
	if hang then
		table.insert(body, { part = hang :: BasePart, rel = CFrame.new(-0.9, H - 0.7, D / 2 + 0.07) * CFrame.Angles(math.rad(-5), math.rad(4), 0) })
		table.insert(cloth, hang)
	end
	for _, p in cloth do
		p.Transparency = 1
	end
	return { body = body, lid = lid, latches = latches, cloth = cloth, hinge = CFrame.new(hingeAt), height = H, depth = D }
end

-- What the case gave: a panel. A paint's is the paint, glossy, its lower
-- edge curled toward the camera like a body panel's; anything else's is a
-- steel plate with the item's picture on it.
local function itemPanel(f: Folder, id: string, touch: boolean): ({ Piece }, number)
	local c = Config.item
	local item = CosmeticsConfig.find(id)
	local painted = item ~= nil and item.category == "paint" and item.color ~= nil
	local color = if painted and item and item.color then item.color else c.plate
	local W, Hh, th = c.size.X, c.size.Y, c.size.Z
	local pieces: { Piece } = {}
	local main = block(f, "Panel", Vector3.new(W, Hh, th), CFrame.new(O), color, Enum.Material.SmoothPlastic)
	main.Reflectance = if painted then c.reflect else 0.05
	table.insert(pieces, { part = main :: BasePart, rel = CFrame.new() })
	local bend = math.rad(-34)
	local seg1 = CFrame.new(0, -Hh / 2, 0) * CFrame.Angles(bend, 0, 0)
	local c1 = block(f, "Curl1", Vector3.new(W, 0.5, th), CFrame.new(O), color, Enum.Material.SmoothPlastic)
	c1.Reflectance = main.Reflectance
	table.insert(pieces, { part = c1 :: BasePart, rel = seg1 * CFrame.new(0, -0.25, 0) })
	local c2 = block(f, "Curl2", Vector3.new(W, 0.4, th), CFrame.new(O), color, Enum.Material.SmoothPlastic)
	c2.Reflectance = main.Reflectance
	table.insert(pieces, { part = c2 :: BasePart, rel = seg1 * CFrame.new(0, -0.5, 0) * CFrame.Angles(bend, 0, 0) * CFrame.new(0, -0.2, 0) })
	-- Its top turned back a little, as a door skin's: a panel, not a sign.
	local top = block(f, "Crown", Vector3.new(W, 0.6, th), CFrame.new(O), color, Enum.Material.SmoothPlastic)
	top.Reflectance = main.Reflectance
	table.insert(pieces, { part = top :: BasePart, rel = CFrame.new(0, Hh / 2, 0) * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.new(0, 0.3, 0) })
	local lift = Hh / 2 + 0.5 * math.cos(-bend) + 0.4 * math.cos(-2 * bend)

	-- Its face to the camera (the part's +Z, its Back): the gloss streak on
	-- a paint, the picture on a plate.
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Face"
	sg.Face = Enum.NormalId.Back
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 60 / S
	sg.LightInfluence = if painted then 0 else 0.7
	sg.Parent = main
	if painted then
		local streak = Instance.new("Frame")
		streak.Name = "Streak"
		streak.AnchorPoint = Vector2.new(0.5, 0.5)
		streak.Position = UDim2.fromScale(0.66, 0.3)
		streak.Size = UDim2.fromScale(0.34, 1.5)
		streak.Rotation = 32
		streak.BackgroundColor3 = Color3.new(1, 1, 1)
		streak.BorderSizePixel = 0
		local g = Instance.new("UIGradient")
		local s = 1 - c.streak
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, s),
			NumberSequenceKeypoint.new(0.5, s * 0.6),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = streak
		streak.Parent = sg
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.fromScale(1, 1)
		frame.ClipsDescendants = true
		frame.Parent = sg
		streak.Parent = frame
	elseif item then
		local tile = Instance.new("Frame")
		tile.Name = "Art"
		tile.AnchorPoint = Vector2.new(0.5, 0.5)
		tile.Position = UDim2.fromScale(0.5, 0.5)
		tile.Size = UDim2.fromScale(0.8, 0.8)
		tile.SizeConstraint = Enum.SizeConstraint.RelativeYY
		tile.BackgroundTransparency = 0
		tile.BorderSizePixel = 0
		tile.ClipsDescendants = true
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0.08, 0)
		corner.Parent = tile
		tile.Parent = sg
		local neutral = Color3.fromRGB(228, 226, 220)
		ItemArt.draw(tile, item, { factory = neutral, paint = neutral, touch = touch })
	end
	return pieces, lift
end

local function lamp(f: Folder): ({ Piece }, BasePart)
	local l = Config.lamp
	local pieces: { Piece } = {}
	local hang = Config.room.ceilingY - l.at.Y
	-- Pieces are on the lamp's pivot, where its cord meets the ceiling.
	local cord = block(f, "Cord", Vector3.new(0.08, hang - 1.4, 0.08), CFrame.new(O), Color3.fromRGB(20, 20, 22), Enum.Material.SmoothPlastic)
	table.insert(pieces, { part = cord :: BasePart, rel = CFrame.new(0, -(hang - 1.4) / 2, 0) })
	-- The shade casts no shadow: its own bulb's light starts inside it (it
	-- did, and the bench under it was black).
	local sz = l.shadeSize
	-- The generated lamp (a dome shade and its bulb), drawn to the shade's
	-- width; or a dome of four rings and a ball if it cannot be had.
	local M = Config.meshes
	local kL = sz.X * S / M.shade.size.X
	local foot = M.shade.at.Y - M.shade.size.Y / 2 -- the shade's mouth, as generated
	local shade = mesh(f, "Shade", M.shade, M.shade.size * kL)
	local bulbMesh = if shade then mesh(f, "Bulb", M.bulb, M.bulb.size * kL, false) else nil
	local bulb: BasePart
	if shade and bulbMesh then
		shade.CastShadow = false
		table.insert(pieces, { part = shade :: BasePart, rel = CFrame.new(0, -hang + (M.shade.at.Y - foot) * kL / S, 0) })
		bulbMesh.Material = Enum.Material.Neon
		bulbMesh.Color = l.bulb
		bulbMesh.CastShadow = false
		table.insert(pieces, { part = bulbMesh :: BasePart, rel = CFrame.new(0, -hang + (M.bulb.at.Y - foot) * kL / S, 0) })
		bulb = bulbMesh
	else
		if shade then
			shade:Destroy()
		end
		-- A shallow dome in four steps, widest at the mouth.
		for i, k in { { 1, 0.22 }, { 0.82, 0.3 }, { 0.58, 0.32 }, { 0.26, 0.36 } } do
			local below = 0
			for j = 1, i - 1 do
				below += ({ 0.22, 0.3, 0.32, 0.36 })[j]
			end
			local ring = block(f, `Shade{i}`, Vector3.new(k[2] * sz.Y / 1.2, sz.X * k[1], sz.X * k[1]), CFrame.new(O), l.shade, Enum.Material.Metal, false)
			ring.Shape = Enum.PartType.Cylinder
			table.insert(pieces, { part = ring :: BasePart, rel = CFrame.new(0, -hang + (below + k[2] / 2) * sz.Y / 1.2, 0) * CFrame.Angles(0, 0, math.rad(90)) })
		end
		local mouth = block(f, "Mouth", Vector3.new(0.06, sz.X * 0.86, sz.X * 0.86), CFrame.new(O), l.bulb:Lerp(l.shade, 0.35), Enum.Material.Neon, false)
		mouth.Shape = Enum.PartType.Cylinder
		table.insert(pieces, { part = mouth :: BasePart, rel = CFrame.new(0, -hang + 0.06, 0) * CFrame.Angles(0, 0, math.rad(90)) })
		local ball = block(f, "Bulb", Vector3.new(0.7, 0.7, 0.7), CFrame.new(O), l.bulb, Enum.Material.Neon, false)
		ball.Shape = Enum.PartType.Ball
		table.insert(pieces, { part = ball :: BasePart, rel = CFrame.new(0, -hang - 0.15, 0) })
		bulb = ball
	end
	-- The light on a plain block of its own under the bulb: on the ball
	-- itself it lit nothing below (seen in Studio, 2026-11-17).
	local spotAt = block(f, "SpotAt", Vector3.new(0.2, 0.2, 0.2), CFrame.new(O), Color3.new(), Enum.Material.SmoothPlastic, false)
	spotAt.Transparency = 1
	table.insert(pieces, { part = spotAt :: BasePart, rel = CFrame.new(0, -hang - 0.5, 0) })
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Bottom
	spot.Color = l.light
	spot.Brightness = l.brightness
	spot.Range = math.min(l.range * S, 60)
	spot.Angle = l.angle
	spot.Shadows = true
	spot.Parent = spotAt
	local fill = Instance.new("PointLight")
	fill.Color = l.light
	fill.Brightness = l.fill
	fill.Range = math.min(l.fillRange * S, 60)
	fill.Shadows = false
	fill.Parent = bulb
	return pieces, bulb
end

local function dustAt(f: Folder, at: Vector3, face: Vector3): ParticleEmitter
	local a = block(f, "DustAt", Vector3.new(0.2, 0.2, 0.2), CFrame.lookAt(O + at, O + at + face), Color3.new(), Enum.Material.SmoothPlastic, false)
	a.Transparency = 1
	local e = Instance.new("ParticleEmitter")
	e.Enabled = false
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(150, 128, 110))
	e.LightInfluence = 1
	e.LightEmission = 0
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * S), NumberSequenceKeypoint.new(1, 3.2 * S) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.4, 0.7), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(1.2, 2.2)
	e.Speed = NumberRange.new(2.5 * S, 5 * S)
	e.Drag = 3
	e.Acceleration = Vector3.new(0, 0.6 * S, 0)
	e.SpreadAngle = Vector2.new(25, 40)
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-20, 20)
	e.EmissionDirection = Enum.NormalId.Front
	e.Parent = a
	return e
end

local function buildSet(info: Info, touch: boolean): Set
	local f = Instance.new("Folder")
	f.Name = "CaseBench"
	room(f)
	bench(f)
	local made = meshToolbox(f)
	local box: Box
	if made then
		box = made
	else
		local body, lid, latches, cloth = toolbox(f)
		local c = Config.box
		box = { body = body, lid = lid, latches = latches, cloth = cloth, hinge = CFrame.new(0, c.height, -c.depth / 2), height = c.height, depth = c.depth }
	end
	-- The tier's light painted on the lid's inside (its underside, which
	-- faces the camera once the lid is back).
	local lidPart = box.lid[1].part
	local paintSg = Instance.new("SurfaceGui")
	paintSg.Name = "TierLight"
	paintSg.Face = Enum.NormalId.Bottom
	paintSg.LightInfluence = 0
	paintSg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	paintSg.PixelsPerStud = 8
	paintSg.Parent = lidPart
	local wash = Instance.new("Frame")
	wash.Name = "Wash"
	wash.BorderSizePixel = 0
	wash.Size = UDim2.fromScale(1, 1)
	wash.BackgroundColor3 = TierMark.color(info.tier)
	wash.BackgroundTransparency = 1
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(0.55, 0), NumberSequenceKeypoint.new(1, 0.15) })
	fade.Parent = wash
	wash.Parent = paintSg
	local item, lift = itemPanel(f, info.item, touch)
	local lampPieces = lamp(f)
	local c = Config.cloth
	-- The rag the item stands on: the generated one, or a textured sheet.
	local spread: BasePart
	local rag = mesh(f, "Spread", Config.meshes.rag, Vector3.new(c.spread.X * S, 0.8, c.spread.Z * S))
	if rag then
		spread = rag
	else
		spread = block(f, "Spread", c.spread, CFrame.new(O + c.spreadAt), c.color, Enum.Material.Fabric)
	end
	spread:SetAttribute("Full", spread.Size)
	spread.Transparency = 1
	skin(spread, Config.textures.cloth)
	for _, tx in spread:GetChildren() do
		if tx:IsA("Texture") then
			tx.Transparency = 1
		end
	end
	local tier = TierMark.color(info.tier)
	local inner = block(f, "GlowAt", Vector3.new(0.2, 0.2, 0.2), CFrame.new(O + Vector3.new(0, Config.box.height * 0.9, 0.2)), Color3.new(), Enum.Material.SmoothPlastic, false)
	inner.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Color = tier
	glow.Brightness = 0
	glow.Range = math.min(Config.glow.range * S, 60)
	glow.Shadows = true
	glow.Parent = inner
	local lidAt = block(f, "LidGlowAt", Vector3.new(0.2, 0.2, 0.2), CFrame.new(O + Config.glow.lidAt), Color3.new(), Enum.Material.SmoothPlastic, false)
	lidAt.Transparency = 1
	local lidGlow = Instance.new("PointLight")
	lidGlow.Color = tier
	lidGlow.Brightness = 0
	lidGlow.Range = math.min(Config.glow.range * S, 60)
	lidGlow.Shadows = false
	lidGlow.Parent = lidAt
	local high = block(f, "RoomAt", Vector3.new(0.2, 0.2, 0.2), CFrame.new(O + Config.glow.roomAt), Color3.new(), Enum.Material.SmoothPlastic, false)
	high.Transparency = 1
	local roomLight = Instance.new("PointLight")
	roomLight.Color = tier
	roomLight.Brightness = 0
	roomLight.Range = math.min(Config.glow.roomRange * S, 60)
	roomLight.Shadows = false
	roomLight.Parent = high
	for i, at in Config.wash.at do
		local p = block(f, `WashAt{i}`, Vector3.new(0.2, 0.2, 0.2), CFrame.new(O + at), Color3.new(), Enum.Material.SmoothPlastic, false)
		p.Transparency = 1
		local wl = Instance.new("PointLight")
		wl.Color = Config.wash.color
		wl.Brightness = Config.wash.brightness
		wl.Range = 60
		wl.Shadows = false
		wl.Parent = p
	end
	local k = Config.key
	local keyAt = block(f, "KeyAt", Vector3.new(0.2, 0.2, 0.2), CFrame.lookAt(O + k.at, O + k.look), Color3.new(), Enum.Material.SmoothPlastic, false)
	keyAt.Transparency = 1
	local key = Instance.new("SpotLight")
	key.Face = Enum.NormalId.Front
	key.Color = k.color
	key.Brightness = k.brightness
	key.Angle = k.angle
	key.Range = 60
	key.Shadows = true
	key.Parent = keyAt
	local L = Config.box.length
	local dust = {
		dustAt(f, Vector3.new(-L / 2 - 0.2, 0.3, 0.6), Vector3.new(-1, 0, 0.35)),
		dustAt(f, Vector3.new(L / 2 + 0.2, 0.3, 0.6), Vector3.new(1, 0, 0.35)),
		dustAt(f, Vector3.new(0, 0.3, Config.box.depth / 2 + 0.3), Vector3.new(0, 0, 1)),
	}
	f.Parent = Workspace
	return {
		folder = f,
		lidWash = wash,
		body = box.body,
		lid = box.lid,
		latches = box.latches,
		cloth = box.cloth,
		hinge = box.hinge,
		height = box.height,
		spread = spread,
		item = item,
		itemLift = lift,
		lamp = lampPieces,
		glow = glow,
		lidGlow = lidGlow,
		room = roomLight,
		dust = dust,
	}
end

------------------------------------------------------------------------
-- The room's light while it plays.
------------------------------------------------------------------------

type EnvSaved = {
	ambient: Color3,
	outdoor: Color3,
	diffuse: number,
	specular: number,
	exposure: number,
	sun: { clockTime: number, latitude: number, brightness: number, color: Color3 },
	-- The world's own grading, sun shafts and focus, off while the room is up
	-- (the sunset grade turned the room red), and whether each was on.
	off: { [PostEffect]: boolean },
	bloom: { intensity: number, size: number, threshold: number }?,
	air: number?,
}

local function applyEnv(tier: Color3): (EnvSaved, ColorCorrectionEffect, DepthOfFieldEffect)
	local e = Config.env
	local s: EnvSaved = {
		ambient = Lighting.Ambient,
		outdoor = Lighting.OutdoorAmbient,
		diffuse = Lighting.EnvironmentDiffuseScale,
		specular = Lighting.EnvironmentSpecularScale,
		exposure = Lighting.ExposureCompensation,
		sun = { clockTime = Lighting.ClockTime, latitude = Lighting.GeographicLatitude, brightness = Lighting.Brightness, color = Lighting.ColorShift_Top },
		off = {},
	}
	-- The sun through the ceiling (the player's sky held meanwhile).
	local sun = Config.sun
	Sky.hold(true)
	Lighting.GeographicLatitude = sun.latitude
	Lighting.ClockTime = sun.clockTime
	Lighting.Brightness = sun.brightness
	Lighting.ColorShift_Top = sun.color
	if RunService:IsStudio() and Lighting:GetSunDirection():Dot(sun.toward.Unit) < 0.996 then
		warn(`[CaseBench] the sun stands at {Lighting:GetSunDirection()}, not {sun.toward}: find its hour and latitude again`)
	end
	Lighting.ExposureCompensation = e.exposure
	for _, fx in Lighting:GetChildren() do
		if (fx:IsA("ColorCorrectionEffect") or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect") or fx:IsA("BlurEffect")) and fx.Enabled then
			s.off[fx] = true
			fx.Enabled = false
		end
	end
	Lighting.Ambient = e.ambient
	Lighting.OutdoorAmbient = e.outdoorAmbient
	Lighting.EnvironmentDiffuseScale = e.diffuse
	Lighting.EnvironmentSpecularScale = e.specular
	local b = Lighting:FindFirstChildOfClass("BloomEffect")
	if b then
		s.bloom = { intensity = b.Intensity, size = b.Size, threshold = b.Threshold }
		b.Intensity, b.Size, b.Threshold = e.bloom.intensity, e.bloom.size, e.bloom.threshold
	end
	-- The desert's haze would fog a room this size.
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	if air then
		s.air = air.Density
		air.Density = 0
	end
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = GRADE
	grade.Contrast = e.contrast
	grade.Saturation = e.saturation
	grade.Parent = Lighting
	local focus = Instance.new("DepthOfFieldEffect")
	focus.Name = FOCUS
	focus.NearIntensity = 0
	focus.FarIntensity = e.farIntensity
	focus.InFocusRadius = e.focusRadius * S
	focus.FocusDistance = 16
	focus.Parent = Lighting
	return s, grade, focus
end

local function clearEnv(s: EnvSaved)
	for _, name in { GRADE, FOCUS } do
		local fx = Lighting:FindFirstChild(name)
		if fx then
			fx:Destroy()
		end
	end
	Lighting.Ambient = s.ambient
	Lighting.OutdoorAmbient = s.outdoor
	Lighting.EnvironmentDiffuseScale = s.diffuse
	Lighting.EnvironmentSpecularScale = s.specular
	Lighting.ExposureCompensation = s.exposure
	Lighting.GeographicLatitude = s.sun.latitude
	Lighting.ClockTime = s.sun.clockTime
	Lighting.Brightness = s.sun.brightness
	Lighting.ColorShift_Top = s.sun.color
	Sky.hold(false)
	for fx in s.off do
		if fx.Parent then
			fx.Enabled = true
		end
	end
	local b = Lighting:FindFirstChildOfClass("BloomEffect")
	local was = s.bloom
	if b and was then
		b.Intensity, b.Size, b.Threshold = was.intensity, was.size, was.threshold
	end
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	if air and s.air then
		air.Density = s.air
	end
end

------------------------------------------------------------------------
-- The screen: the cover it fades through, DAILY CASE, the card.
------------------------------------------------------------------------

type Screen = {
	gui: ScreenGui,
	cover: Frame,
	skip: TextButton,
	tag: ImageLabel,
	card: CanvasGroup,
	cardHome: UDim2,
	equip: Button.Button?,
	collect: Button.Button,
}

local function screen(info: Info, onButton: (equip: boolean) -> ()): Screen
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaCaseBench"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.DisplayOrder = DISPLAY_ORDER
	g.Parent = player:WaitForChild("PlayerGui")
	local area = g.AbsoluteSize
	local W, H = math.max(area.X, 320), math.max(area.Y, 200)

	local skip = Instance.new("TextButton")
	skip.Name = "Skip"
	skip.Text = ""
	skip.AutoButtonColor = false
	skip.BackgroundTransparency = 1
	skip.Size = UDim2.fromScale(1, 1)
	skip.ZIndex = 1
	skip.Parent = g

	-- DAILY CASE: a dark slanted chip on the foot's middle, as the concept's.
	local tagH = math.floor(math.clamp(H * 0.075, 22, 40))
	local tagText = "DAILY CASE"
	local tag = Make.slant(g, "Tag", tagH, Theme.color.block, 0.08)
	tag.AnchorPoint = Vector2.new(0.5, 1)
	tag.Position = UDim2.fromScale(0.5, 1)
	tag.Size = UDim2.fromOffset(math.floor(tagH * 4.6), tagH)
	tag.ZIndex = 2
	local tagWords = Make.text(tag, "Words", tagText, Theme.type.label, Theme.color.text)
	tagWords.Size = UDim2.fromScale(1, 1)
	tagWords.TextXAlignment = Enum.TextXAlignment.Center
	tagWords.TextSize = math.floor(tagH * 0.55)

	-- The card: smoked dusk glass leaning as every block does, right of the
	-- item; the name large, the tier and its chip, then EQUIP and COLLECT.
	-- (As the concept's: a third of the width less a little, nearly as tall
	-- as wide, its middle a touch over the screen's.)
	local cardW = math.floor(math.clamp(W * 0.3, 200, 400))
	local cardH = math.floor(cardW * 0.96)
	local card = Instance.new("CanvasGroup")
	card.Name = "Card"
	card.BackgroundTransparency = 1
	card.AnchorPoint = Vector2.new(1, 0.5)
	local home = UDim2.new(1, -math.floor(W * 0.045), 0.5, 0)
	card.Position = home
	card.Size = UDim2.fromOffset(cardW, cardH)
	card.GroupTransparency = 1
	card.ZIndex = 3
	card.Parent = g
	local glass = Make.panel(card, "Glass", cardH, Theme.color.panel, 0.18)
	glass.Size = UDim2.fromScale(1, 1)
	Make.fall(glass, Theme.color.panel:Lerp(Theme.color.text, 0.06), Theme.color.panel)
	local edge = Make.panel(card, "Edge", cardH, Theme.color.text, 0.7, true)
	edge.Size = UDim2.fromScale(1, 1)
	local padX = math.floor(cardW * 0.13)
	local item = CosmeticsConfig.find(info.item)
	local nameText = string.upper(if item then item.name else info.item)
	local name = Make.text(card, "Name", nameText, Theme.type.hero, Theme.color.text)
	name.Position = UDim2.fromOffset(padX, math.floor(cardH * 0.14))
	name.Size = UDim2.new(1, -padX * 1.6, 0, math.floor(cardH * 0.22))
	name.TextScaled = true
	name.TextXAlignment = Enum.TextXAlignment.Left
	local tierColor = TierMark.color(info.tier)
	local tierWord = CaseConfig.tierNames[info.tier] or string.upper(info.tier)
	local rowY = math.floor(cardH * 0.37)
	local rowH = math.floor(cardH * 0.12)
	local tierLabel = Make.text(card, "Tier", tierWord, Theme.type.title, tierColor)
	tierLabel.Position = UDim2.fromOffset(padX - math.floor(rowH * 0.2), rowY)
	tierLabel.Size = UDim2.fromOffset(cardW, rowH)
	tierLabel.TextSize = rowH
	tierLabel.TextXAlignment = Enum.TextXAlignment.Left
	local tierW = math.ceil(tierLabel.TextBounds.X)
	local chipH = math.floor(rowH * 0.78)
	local chip = Make.round(card, "Chip", chipH, tierColor:Lerp(Theme.color.ground, 0.25), 0)
	chip.AnchorPoint = Vector2.new(0, 0.5)
	chip.Position = UDim2.fromOffset(tierLabel.Position.X.Offset + tierW + 8, rowY + math.floor(rowH / 2))
	local chipWords = Make.text(chip, "Words", info.chip, Theme.type.label, Theme.color.text)
	chipWords.TextSize = math.floor(chipH * 0.62)
	chipWords.Size = UDim2.fromScale(1, 1)
	chipWords.TextXAlignment = Enum.TextXAlignment.Center
	chip.Size = UDim2.fromOffset(math.ceil(chipWords.TextBounds.X) + 2 * Make.lean(chipH) + 10, chipH)

	local btnH = math.max(math.floor(cardH * 0.17), 34)
	local footY = cardH - math.floor(cardH * 0.12) - btnH
	local gap = math.floor(cardW * 0.025)
	local inner = cardW - 2 * math.floor(cardW * 0.07)
	local style = { font = Theme.type.button.font, size = math.floor(btnH * 0.46) }
	local equip: Button.Button? = nil
	local collectW = inner
	if info.canEquip then
		collectW = math.floor((inner - gap) / 2)
		local e = Button.new(card, {
			text = "EQUIP",
			kind = "light",
			width = collectW,
			height = btnH,
			style = style,
			onActivated = function()
				onButton(true)
			end,
		})
		e.root.Position = UDim2.fromOffset(math.floor(cardW * 0.07), footY)
		equip = e
	end
	local collect = Button.new(card, {
		text = "COLLECT",
		kind = "primary",
		width = collectW,
		height = btnH,
		style = style,
		onActivated = function()
			onButton(false)
		end,
	})
	collect.root.Position = UDim2.fromOffset(cardW - math.floor(cardW * 0.07) - collectW, footY)

	local cover = Instance.new("Frame")
	cover.Name = "Cover"
	cover.BackgroundColor3 = Color3.new(0, 0, 0)
	cover.BorderSizePixel = 0
	cover.BackgroundTransparency = 0
	cover.ZIndex = 10
	cover.Parent = g
	UIKit.edgeToEdge(cover, g)
	return {
		gui = g,
		cover = cover,
		skip = skip,
		tag = tag,
		card = card,
		cardHome = home,
		equip = equip,
		collect = collect,
	}
end

------------------------------------------------------------------------
-- The timeline.
------------------------------------------------------------------------

local function clamp01(x: number): number
	return math.clamp(x, 0, 1)
end

-- Ease in and out (smootherstep).
local function smooth(a: number): number
	a = clamp01(a)
	return a * a * a * (a * (a * 6 - 15) + 10)
end

local function easeOut(a: number): number
	a = clamp01(a)
	return 1 - (1 - a) ^ 3
end

type Beat = { eye: Vector3, look: Vector3 }
type Times = { jolts: { number }, latch: { number }, lid: number, rise: number, stand: number, card: number, finish: number }

local function times(tier: string): Times
	local t = Config.time
	local n = t.jolts[tier] or 1
	local jolts = {}
	for i = 1, n do
		table.insert(jolts, t.firstJolt + (i - 1) * t.joltEvery)
	end
	local last = jolts[#jolts]
	local l1 = last + t.latchAfter
	local l2 = l1 + t.latchGap
	local lid = l2 + t.latchSeconds + t.lidAfter
	local rise = lid + t.lidSeconds + t.riseAfter
	local stand = rise + t.riseSeconds
	local card = stand + t.cardAfter
	return { jolts = jolts, latch = { l1, l2 }, lid = lid, rise = rise, stand = stand, card = card, finish = card + t.cardSeconds }
end

local function lerpBeat(a: Beat, b: Beat, k: number): Beat
	return { eye = a.eye:Lerp(b.eye, k), look = a.look:Lerp(b.look, k) }
end

-- Where the camera is at `t`: still (drifting in a little), pushed in by
-- the latches, risen over the open box, back to the payoff as the item
-- stands.
local function cameraAt(t: number, T: Times): Beat
	local c = Config.camera
	local still: Beat = c.still
	local drift: Beat = lerpBeat(still, c.push, 0.18)
	if t < T.jolts[1] then
		return lerpBeat(still, drift, smooth(t / T.jolts[1]))
	elseif t < T.lid then
		return lerpBeat(drift, c.push, smooth((t - T.jolts[1]) / (T.latch[2] - T.jolts[1])))
	elseif t < T.rise + 0.15 then
		return lerpBeat(c.push, c.open, smooth((t - T.lid) / 0.7))
	end
	return lerpBeat(c.open, c.payoff, smooth((t - T.rise - 0.15) / (T.stand - T.rise + 0.1)))
end

------------------------------------------------------------------------
-- Playing it.
------------------------------------------------------------------------

function CaseBench.play(info: Info)
	if playing then
		return
	end
	playing = true
	local touch = UIKit.isTouch()
	local T = times(info.tier)
	local tier = TierMark.color(info.tier)
	local set = buildSet(info, touch)
	local saved, grade, focus = applyEnv(tier)
	local wasOpen = player:GetAttribute(OPEN_ATTRIBUTE)
	player:SetAttribute(OPEN_ATTRIBUTE, true)
	-- The car camera stands off while the bench has the camera.
	player:SetAttribute(HELD, true)

	local cam = Workspace.CurrentCamera
	local camType, camCF, camFov = cam.CameraType, cam.CFrame, cam.FieldOfView
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = Config.env.fov

	local closing = false
	local t0 = os.clock()
	local skipped = false
	local fired: { [string]: boolean } = {}
	local rng = Random.new()
	local ui: Screen

	local function finish(equip: boolean)
		if closing then
			return
		end
		closing = true
		local fadeOut = TweenInfo.new(Config.time.fadeOut, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local tw = TweenService:Create(ui.cover, fadeOut, { BackgroundTransparency = 0 })
		tw:Play()
		tw.Completed:Wait()
		RunService:UnbindFromRenderStep(STEP)
		set.folder:Destroy()
		clearEnv(saved)
		player:SetAttribute(OPEN_ATTRIBUTE, wasOpen)
		player:SetAttribute(HELD, nil)
		cam.CameraType = camType
		cam.CFrame = camCF
		cam.FieldOfView = camFov
		ui.card.Visible = false
		ui.tag.Visible = false
		local leaving = info.onLeaving
		if leaving then
			leaving()
		end
		local back = TweenService:Create(ui.cover, TweenInfo.new(Config.time.fadeOut), { BackgroundTransparency = 1 })
		back:Play()
		back.Completed:Wait()
		ui.gui:Destroy()
		playing = false
		info.onClose(equip)
	end

	ui = screen(info, function(equip: boolean)
		task.spawn(finish, equip)
	end)
	local function setButtons(on: boolean)
		ui.collect.setEnabled(on)
		local e = ui.equip
		if e then
			e.setEnabled(on)
		end
	end
	setButtons(false)
	ui.skip.Activated:Connect(function()
		if not closing and os.clock() - t0 < T.card then
			skipped = true
			t0 = os.clock() - T.card
		end
	end)
	if Motion.calm() then
		skipped = true
		t0 = os.clock() - T.card
	end

	local box = Config.box
	local H = set.height
	local itemCfg = Config.item
	local finalItem = CFrame.new(O + itemCfg.at)
		* CFrame.Angles(0, math.rad(itemCfg.yawDeg), 0)
		* CFrame.Angles(math.rad(-itemCfg.leanDeg), 0, 0)
		* CFrame.new(0, set.itemLift, 0)
	local lampPivot = CFrame.new(O + Vector3.new(Config.lamp.at.X, Config.room.ceilingY, Config.lamp.at.Z))
	local spreadCF = CFrame.new(O + Config.cloth.spreadAt) * CFrame.Angles(0, math.rad(Config.cloth.spreadYawDeg), 0)
	local glowCfg = Config.glow

	-- Each event once; one skipped over plays no sound or dust unless it
	-- must (`always`: the buttons).
	local function once(key: string, fn: () -> (), always: boolean?)
		if not fired[key] then
			fired[key] = true
			if always or not skipped then
				fn()
			end
		end
	end

	-- Only what moved: a part set where it already is still counts as
	-- moved to the lighting, and the lamp's pool never settled on the
	-- bench while every part was set again each frame (Studio, 2026-11-17).
	local function place(list: { Piece }, at: CFrame)
		for _, pc in list do
			local cf = world(at * pc.rel)
			if pc.part.CFrame ~= cf then
				pc.part.CFrame = cf
			end
		end
	end

	local function step()
		local t = os.clock() - t0
		-- Studio: the LocalPlayer attribute CaseBenchAt holds the scene at
		-- that second, to judge and capture a beat.
		local hold = player:GetAttribute(HOLD_ATTRIBUTE)
		if type(hold) == "number" and RunService:IsStudio() then
			t = hold
			t0 = os.clock() - hold
		end
		local tl = Config.time

		-- The box: a hop and a rock at each jolt.
		local hop, rock, shake = 0, 0, 0
		local lidDeg = 0
		local swing = 0
		for i, j in T.jolts do
			local dt = t - j
			if dt >= 0 then
				if dt <= tl.joltSeconds then
					local k = math.sin(math.pi * dt / tl.joltSeconds)
					local scale = if i == #T.jolts then 1 else 0.7
					hop += tl.joltHop * k * scale
					rock += math.rad(1.6) * k * (if i % 2 == 0 then -1 else 1)
					-- The lid lags the box and lifts off its seat a little.
					lidDeg += 5 * math.sin(math.pi * clamp01(dt / (tl.joltSeconds * 1.2)))
				end
				shake += math.exp(-Config.camera.shakeDecay * dt)
				swing += Config.lamp.swingDeg * math.exp(-Config.lamp.swingDecay * dt) * math.sin(2 * math.pi * Config.lamp.swingHz * dt)
				once(`jolt{i}`, function()
					GarageSounds.play("tap")
					for _, e in set.dust do
						e:Emit(if i == #T.jolts then 9 else 5)
					end
				end)
			end
		end
		-- Latches out, then the lid springs off its seat, then thrown open
		-- to its stop, where it bounces once and settles.
		local latch = {}
		for i, l in T.latch do
			latch[i] = box.latchDeg * easeOut((t - l) / tl.latchSeconds)
			if t >= l then
				once(`latch{i}`, function()
					GarageSounds.play("tap")
				end)
			end
		end
		local seat = T.latch[2] + tl.latchSeconds
		if t >= seat then
			lidDeg = 4 * easeOut((t - seat) / 0.15)
		end
		if t >= T.lid then
			local dt = t - T.lid
			if dt < tl.lidSeconds then
				lidDeg = 4 + (box.openDeg - 4) * easeOut(dt / tl.lidSeconds)
			else
				local after = dt - tl.lidSeconds
				lidDeg = box.openDeg - 7 * math.exp(-7 * after) * math.abs(math.sin(11 * after))
			end
			once("lid", function()
				GarageSounds.play("buy")
			end)
			shake += 0.6 * math.exp(-Config.camera.shakeDecay * math.max(dt - tl.lidSeconds, 0)) * (if dt > tl.lidSeconds then 1 else 0)
			for _, p in set.cloth do
				p.Transparency = 0
				for _, tx in p:GetChildren() do
					if tx:IsA("Texture") then
						tx.Transparency = 0
					end
				end
			end
		end

		local base = CFrame.new(O + Vector3.new(0, hop, 0)) * CFrame.Angles(0, 0, rock)
		place(set.body, base)
		local hinge = base * set.hinge * CFrame.Angles(math.rad(-lidDeg), 0, 0)
		place(set.lid, hinge)
		for i, lt in set.latches do
			place(lt.pieces, base * lt.pivot * CFrame.Angles(math.rad(latch[i] or 0), 0, 0))
		end
		place(set.lamp, lampPivot * CFrame.Angles(math.rad(swing * 0.3), 0, math.rad(swing)))

		-- The tier's light from inside, up the lid and over the room.
		local g = easeOut((t - T.lid) / 0.6)
		-- (Set only when they change: see place.)
		local function bright(l: Light, to: number)
			if l.Brightness ~= to then
				l.Brightness = to
			end
		end
		bright(set.glow, glowCfg.brightness * g)
		bright(set.lidGlow, glowCfg.lid * g)
		bright(set.room, glowCfg.room * g)
		local washTo = 1 - Config.lidPaint * g
		if set.lidWash.BackgroundTransparency ~= washTo then
			set.lidWash.BackgroundTransparency = washTo
		end
		local tint = Config.env.tint:Lerp(tier, glowCfg.tint * g)
		if grade.TintColor ~= tint then
			grade.TintColor = tint
		end

		-- The item: up out of the box, then over to stand on the bench,
		-- turning to the camera as it goes; the cloth spreads under it.
		local a = (t - T.rise) / tl.riseSeconds
		local inside = CFrame.new(O + Vector3.new(0, 0.4 + set.itemLift * 0.5, 0))
		local up = CFrame.new(O + Vector3.new(0, H + set.itemLift + 1.2, 0.5))
		local itemCF: CFrame
		if a <= 0 then
			itemCF = inside
		elseif a < 0.45 then
			itemCF = inside:Lerp(up, easeOut(a / 0.45))
		else
			local k = smooth((a - 0.45) / 0.55)
			local mid = up:Lerp(finalItem, k)
			-- An arc over the box's front wall.
			itemCF = mid + Vector3.new(0, math.sin(math.pi * k) * 0.6, 0)
		end
		place(set.item, itemCF)
		-- Unseen in the box until it rises (it stood up through the shut lid).
		local shown = a > 0
		if (set.item[1].part.Transparency == 0) ~= shown then
			for _, pc in set.item do
				pc.part.Transparency = if shown then 0 else 1
				local face = pc.part:FindFirstChildOfClass("SurfaceGui")
				if face then
					face.Enabled = shown
				end
			end
		end
		local spreadK = smooth((a - 0.4) / 0.6)
		if spreadK > 0 then
			if set.spread.Transparency > 0 then
				set.spread.Transparency = 0
				for _, tx in set.spread:GetChildren() do
					if tx:IsA("Texture") then
						tx.Transparency = 0
					end
				end
			end
			local full: Vector3 = set.spread:GetAttribute("Full") :: any
			local size = Vector3.new(math.max(full.X * spreadK, 0.4), full.Y, math.max(full.Z * spreadK, 0.4))
			if set.spread.Size ~= size then
				set.spread.Size = size
			end
			local cf = world(spreadCF)
			if set.spread.CFrame ~= cf then
				set.spread.CFrame = cf
			end
		end

		-- The camera, with the jolts' shake.
		local beat = cameraAt(t, T)
		local s = Config.camera.shake * shake
		local jitter = if s > 0.001 and not Motion.calm() then Vector3.new(rng:NextNumber(-s, s), rng:NextNumber(-s, s), 0) else Vector3.zero
		local eye = O + (beat.eye + jitter) * S
		local look = O + beat.look * S
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = Config.env.fov
		cam.CFrame = CFrame.lookAt(eye, look)
		focus.FocusDistance = (eye - (O + Vector3.new(0, H / 2, 0) * S)).Magnitude

		-- The screen: in from black; DAILY CASE until the item rises; the
		-- card after it stands.
		ui.cover.BackgroundTransparency = if closing then ui.cover.BackgroundTransparency else clamp01(t / tl.fadeIn)
		ui.tag.Visible = t < T.rise
		local ck = easeOut((t - T.card) / tl.cardSeconds)
		ui.card.GroupTransparency = 1 - ck
		ui.card.Position = ui.cardHome + UDim2.fromOffset(math.floor((1 - ck) * 40), 0)
		if t >= T.card then
			once("card", function()
				setButtons(true)
			end, true)
		end
	end

	RunService:BindToRenderStep(STEP, Enum.RenderPriority.Last.Value, step)
end

-- Studio: play it without the server, for judging and capturing (tier,
-- item id); returns at once.
function CaseBench.preview(tier: string, item: string)
	CaseBench.play({
		tier = tier,
		item = item,
		chip = "NEW",
		canEquip = true,
		onClose = function() end,
	})
end

return CaseBench
