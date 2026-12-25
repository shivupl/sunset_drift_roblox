--!strict
-- The meet: where every player starts (2026-12-16, rebuilt 2026-12-26).
--
-- The owner, first: the spawn "needs to be way more coherent and detailed
-- including where you spawn where the car spawns etc ... more intentional".
-- Then, 2026-12-26: "further rework refine and polish the spawn, details
-- buildings etc ... integrated with the environment around ... way way way
-- better without braking any game mechanics". So it is a small desert rest
-- stop now, built on one axis, in the order a player meets it:
--
--   where you stand  an eight-point star in the paving, with timber shades to
--                    either side and nothing between you and the way out (the
--                    SpawnLocation is moved here)
--   where your car   ten marked, numbered stalls, exactly CarSpawner's slots
--   is
--   the way out      a gate of two plastered pillars and a light truss with
--                    the name, then painted chevrons down to the highway
--   behind you       a Najdi karak cafe with a corner tower (MeetCafe.luau),
--                    its veranda, a fire ring, standing tables
--   round it         low stone walls, planted beds, palms, and scrub and
--                    stones in the sand toward the station
--
-- Every number is in WorldConfig.meet, in metres in the bay's frame (x
-- across, + toward the station; z along, + back toward the start line; the
-- cars face -z). Plain parts and meshes the map already loads; nothing
-- collides but the flush plaza and footpath and the cafe's walls (the owner
-- does not want wheels catching on anything).
local CollectionService = game:GetService("CollectionService")

local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)
local RoadNetwork = require(script.Parent.RoadNetwork)
local WorldLighting = require(script.Parent.Lighting)
local MeetKit = require(script.Parent.MeetKit)
local MeetCafe = require(script.Parent.MeetCafe)
local CarConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("CarConfig"))

type Config = WorldConfig.Config
type Context = RoadNetwork.Context

local Meet = {}

local V = Vector3.new
-- What the walkway was made of, for the tyres: the paving must grip as it did.
local GRIP = PhysicalProperties.new(Enum.Material.Concrete)

function Meet.build(cfg: Config, ctx: Context, road: Instance, parent: Instance): Folder?
	local m = cfg.meet
	local bay = road:GetAttribute("BayCFrame")
	if typeof(bay) ~= "CFrame" then
		return nil
	end
	local s = ctx.s
	local C = m.colors
	local folder = Build.folder("Meet", parent)
	local kit = MeetKit.new(bay, s, ctx.mps, m.seed, C.rock)
	local at, box, rod, rng = kit.at, kit.box, kit.rod, kit.rng

	local r = cfg.road
	local paint = r.paintColor:Lerp(r.wear.renderedAsphaltColor, 0.15)
	local paintY = r.markingEpsilonM - r.markingThicknessM / 2

	------------------------------------------------------------------
	-- Stalls: CarSpawner's ten slots, a line each side of every one, a head
	-- line behind the row, its number and a wheel stop.
	------------------------------------------------------------------
	-- An Edit-mode preview can hold a CarConfig from before spawn existed.
	local spawnCfg = (CarConfig :: any).spawn or { slotStartM = -18, slotSpacingM = 4 }
	local first, pitch = spawnCfg.slotStartM, spawnCfg.slotSpacingM
	local stalls: Instance = Build.folder("Stalls", folder)
	local st = m.stall
	for i = 0, 10 do
		box(stalls, "StallLine", first - pitch / 2 + i * pitch, paintY, 0, st.lineWidthM, r.markingThicknessM, st.lengthM, paint, Enum.Material.Concrete)
	end
	local rowHalf = 5 * pitch
	local rowMid = first + 4.5 * pitch
	box(stalls, "HeadLine", rowMid, paintY, st.headLineZ, rowHalf * 2, r.markingThicknessM, st.lineWidthM * 1.5, paint, Enum.Material.Concrete)
	do
		-- Long along its own z and turned a quarter: a Top-face SurfaceGui is
		-- laid out with its width along the part's z, and this turn has the
		-- numbers read upright, 1 to 10 left to right, from the plaza. The strip
		-- itself is clear, so the lot's own asphalt shows round the numbers.
		local strip = box(stalls, "StallNumbers", rowMid, paintY, st.headLineZ + 0.95, 1.2, r.markingThicknessM, rowHalf * 2, paint, Enum.Material.SmoothPlastic, { turn = CFrame.Angles(0, -math.pi / 2, 0), transparency = 1 })
		local gui = MeetKit.face(strip, Enum.NormalId.Top, 12, 0)
		for i = 0, 9 do
			MeetKit.label(gui, tostring(i + 1), i / 10 + 0.03, 0, 0.04, 1, paint, Enum.Font.GothamBlack)
		end
	end

	------------------------------------------------------------------
	-- The plaza. Flush ground (2 cm), so it collides; what is laid on it is
	-- a few millimetres high and does not.
	------------------------------------------------------------------
	local ground: Instance = Build.folder("Plaza", folder)
	local pz = m.plaza
	local pcx, pcz, pw, pd = (pz.x0 + pz.x1) / 2, (pz.z0 + pz.z1) / 2, pz.x1 - pz.x0, pz.z1 - pz.z0
	local slab = box(ground, "Paving", pcx, -0.28, pcz, pw, 0.3, pd, C.paver, Enum.Material.Pavement, { collide = true })
	slab.CustomPhysicalProperties = GRIP
	local function inlay(name: string, x: number, z: number, w: number, d: number, y: number, colour: Color3, material: Enum.Material, turnDeg: number?)
		box(ground, name, x, y - 0.02, z, w, 0.02, d, colour, material, { turn = CFrame.Angles(0, math.rad(turnDeg or 0), 0) })
	end
	-- The edge the cars see, then a grid of dark courses.
	inlay("PavingEdge", pcx, pz.z0 + 0.22, pw, 0.44, 0.03, C.stone, Enum.Material.Limestone)
	inlay("PavingEdge", pcx, pz.z0 + 0.56, pw, 0.24, 0.028, C.paverRed, Enum.Material.Brick)
	for _, z in { 13.2, 18 } do
		inlay("PavingCourse", pcx, z, pw, 0.34, 0.026, C.paverDark, Enum.Material.Brick)
	end
	for i = -3, 3 do
		if i ~= 0 then
			inlay("PavingCourse", i * 6.4 - (if i > 0 then 0.6 else -0.6), (pz.z0 + 0.7 + 22) / 2, 0.3, 22 - pz.z0 - 0.7, 0.024, C.paverDark, Enum.Material.Brick)
		end
	end
	-- The star where you stand: squares turned on each other, light on dark.
	for i, ring in { { 4.6, C.paverDark }, { 4.1, C.stone }, { 3.2, C.paverRed }, { 2.8, C.stone }, { 1.3, C.paverDark } } :: { { any } } do
		for turn = 0, 1 do
			inlay("Star", m.spawnAt.x, m.spawnAt.z, ring[1], ring[1], 0.03 + i * 0.004 + turn * 0.002, ring[2], Enum.Material.Limestone, turn * 45)
		end
	end

	-- The player spawns on it, facing the cars and the way out. The
	-- SpawnLocation is RoadNetwork's; it is only moved. Non-colliding: the
	-- plaza is the floor, and a car reversing never meets a lip.
	local spawn = road:FindFirstChild("PlayerSpawn")
	if spawn and spawn:IsA("BasePart") then
		spawn.CFrame = at(m.spawnAt.x, 0.02, m.spawnAt.z) * CFrame.new(0, spawn.Size.Y / 2, 0)
		spawn.CanCollide = false
	end

	-- The footpath from the plaza across the pad's edge and the sand to the
	-- station forecourt. Flush ground, like the plaza.
	local fp = m.footpath
	local path = box(ground, "Footpath", (pz.x1 + fp.toX) / 2, -0.38, fp.z, fp.toX - pz.x1, 0.4, fp.widthM, C.paver, Enum.Material.Pavement, { collide = true })
	path.CustomPhysicalProperties = GRIP
	for _, side in { -1, 1 } do
		inlay("PathEdge", (pz.x1 + 1.2 + fp.toX) / 2, fp.z + side * (fp.widthM / 2 - 0.13), fp.toX - pz.x1 - 1.2, 0.26, 0.03, C.stone, Enum.Material.Limestone)
	end

	------------------------------------------------------------------
	-- The shades: squared timber on stone feet, braced, with matting over
	-- the back half and open slats over the front.
	------------------------------------------------------------------
	local sh = m.shade
	for _, span in m.shades do
		local shade: Instance = Build.folder("Shade", folder)
		local cx, w = (span.x0 + span.x1) / 2, span.x1 - span.x0
		local cz, d = (sh.z0 + sh.z1) / 2, sh.z1 - sh.z0
		for _, z in { sh.z0 + 0.3, sh.z1 - 0.3 } do
			for i = 0, 2 do
				local x = span.x0 + 0.4 + i * (w - 0.8) / 2
				box(shade, "PostFoot", x, 0, z, 0.44, 0.5, 0.44, C.stone, Enum.Material.Limestone)
				box(shade, "Post", x, 0.5, z, 0.2, sh.heightM - 0.5, 0.2, C.timberDark, Enum.Material.Wood, { shadow = true })
				for _, side in { -1, 1 } do
					if (i > 0 or side > 0) and (i < 2 or side < 0) then
						box(shade, "Brace", x + side * 0.38, sh.heightM - 0.66, z, 0.1, 0.95, 0.1, C.timberDark, Enum.Material.Wood, { turn = CFrame.Angles(0, 0, -side * math.rad(45)) })
					end
				end
			end
			for _, dz in { -0.14, 0.14 } do
				box(shade, "Beam", cx, sh.heightM - 0.02, z + dz, w + 0.5, 0.24, 0.08, C.timber, Enum.Material.Wood, { shadow = true })
			end
		end
		local slats = math.floor(w / 0.62)
		for i = 0, slats do
			box(shade, "Slat", span.x0 + i * w / slats, sh.heightM + 0.22, cz, 0.07, 0.17, d + 0.9, C.timber, Enum.Material.Wood, { shadow = true })
		end
		box(shade, "Matting", cx, sh.heightM + 0.39, sh.z1 - 0.85, w + 0.3, 0.05, 2.1, C.mat, Enum.Material.Fabric, { shadow = true })
		-- Benches facing the cars, a bin, and a pot at each end.
		for _, x in { cx - w / 4, cx + w / 4 } do
			kit.prop(shade, "bench", x, 0.02, sh.z1 - 0.75, 1, 180, false)
		end
		kit.prop(shade, "bin", cx, 0.02, sh.z1 - 0.6, 1, 0, false)
		for _, x in { span.x0 + 0.1, span.x1 - 0.1 } do
			rod(shade, "Pot", V(x, 0.02, cz), V(x, 0.55, cz), 0.62, C.paverRed, Enum.Material.Sandstone)
			rod(shade, "PotSoil", V(x, 0.5, cz), V(x, 0.56, cz), 0.52, C.hole, Enum.Material.Ground)
			kit.shrub(shade, x, 0.5, cz, 0.7)
		end
	end

	------------------------------------------------------------------
	-- Floodlight masts: a stepped pole, a crossbar, three hooded lamps.
	------------------------------------------------------------------
	local ms = m.mast
	local masts: Instance = Build.folder("Masts", folder)
	for _, side in { -1, 1 } do
		local x, z, H = side * ms.x, ms.z, ms.heightM
		box(masts, "MastFoot", x, 0, z, 0.8, 0.5, 0.8, C.stone, Enum.Material.Limestone)
		rod(masts, "Mast", V(x, 0.5, z), V(x, H * 0.55, z), 0.26, C.steel, Enum.Material.Metal, true)
		rod(masts, "Mast", V(x, H * 0.55, z), V(x, H, z), 0.17, C.steel, Enum.Material.Metal, true)
		box(masts, "MastBar", x, H - 0.25, z, 2.3, 0.12, 0.12, C.steel, Enum.Material.Metal)
		for i = -1, 1 do
			local tilt = CFrame.Angles(math.rad(-24), 0, 0)
			box(masts, "MastHood", x + i * 0.82, H - 0.32, z - 0.3, 0.6, 0.3, 0.46, C.steel, Enum.Material.Metal, { turn = tilt })
			local lens = box(masts, "MastLens", x + i * 0.82, H - 0.36, z - 0.34, 0.5, 0.05, 0.36, C.lamp, Enum.Material.Neon, { turn = tilt })
			if i == 0 then -- one live light a mast: two burnt the paving white
				CollectionService:AddTag(lens, WorldLighting.LAMP_TAG)
			end
		end
	end

	------------------------------------------------------------------
	-- The gate.
	------------------------------------------------------------------
	local g = m.gate
	local gate: Instance = Build.folder("Gate", folder)
	for _, side in { -1, 1 } do
		local x, p, H = side * g.halfSpanM, g.pillarM, g.heightM
		box(gate, "PillarFoot", x, 0, g.z, p + 0.7, 0.75, p + 0.7, C.stoneDark, Enum.Material.Sandstone)
		box(gate, "PillarStep", x, 0.75, g.z, p + 0.32, 1.5, p + 0.32, C.plasterDark, MeetKit.PLASTER, { shadow = true })
		box(gate, "Pillar", x, 2.25, g.z, p, H - 2.25, p, C.plaster, MeetKit.PLASTER, { shadow = true })
		box(gate, "PillarBand", x, 2.2, g.z, p + 0.4, 0.14, p + 0.4, C.gypsum, MeetKit.PLASTER)
		box(gate, "PillarBand", x, H - 1.6, g.z, p + 0.12, 0.14, p + 0.12, C.gypsum, MeetKit.PLASTER)
		local h = p / 2
		local corners = { V(x - h, H, g.z - h), V(x + h, H, g.z - h), V(x + h, H, g.z + h), V(x - h, H, g.z + h) }
		local outs = { V(0, 0, -1), V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0) }
		for i = 1, 4 do
			local a, b, out = corners[i], corners[i % 4 + 1], outs[i]
			kit.crenels(gate, a - out * 0.13, b - out * 0.13, 0.46, 0.66, 0.2, C.gypsum)
			kit.vents(gate, a - V(0, 0.7, 0), b - V(0, 0.7, 0), out, 0.64, C.hole, C.plasterDark)
		end
		-- A lantern on the face you see from the spawn, and one toward the road.
		for _, dz in { -1, 1 } do
			local lz = g.z + dz * (h + 0.16)
			box(gate, "SconceBack", x, 3.3, lz - dz * 0.12, 0.3, 0.75, 0.06, C.timberDark, Enum.Material.Wood)
			box(gate, "Sconce", x, 3.4, lz, 0.2, 0.48, 0.18, C.lamp, Enum.Material.Neon)
			box(gate, "SconceCap", x, 3.88, lz, 0.3, 0.07, 0.28, C.steel, Enum.Material.Metal)
		end
		kit.bed(gate, x - 1.35, g.z + 1.36, x + 1.35, g.z + 2.7, 3, C.stone, C.sand) -- no wider than the pillar: stall 1 drives out past it
	end
	do
		-- The truss: two pairs of steel tubes and the lacing between them.
		local half = g.halfSpanM - g.pillarM / 2
		local yTop, yLow = g.heightM - 0.9, g.heightM - 0.9 - g.trussM
		for _, dz in { -0.32, 0.32 } do
			rod(gate, "TrussTube", V(-half, yTop, g.z + dz), V(half, yTop, g.z + dz), 0.13, C.steel, Enum.Material.Metal, true)
			rod(gate, "TrussTube", V(-half, yLow, g.z + dz), V(half, yLow, g.z + dz), 0.13, C.steel, Enum.Material.Metal, true)
		end
		local n = 24
		for i = 0, n - 1 do
			local xa, xb = -half + i * 2 * half / n, -half + (i + 1) * 2 * half / n
			local up = i % 2 == 0
			for _, dz in { -0.32, 0.32 } do
				rod(gate, "TrussLace", V(xa, if up then yLow else yTop, g.z + dz), V(xb, if up then yTop else yLow, g.z + dz), 0.06, C.steel, Enum.Material.Metal)
			end
		end
		local signY = (yTop + yLow) / 2 - g.signHeightM / 2 + 0.1
		box(gate, "SignFrame", 0, signY - 0.09, g.z, g.signWidthM + 0.18, g.signHeightM + 0.18, 0.86, C.timberDark, Enum.Material.Wood, { shadow = true })
		local sign = box(gate, "Sign", 0, signY, g.z, g.signWidthM, g.signHeightM, 0.94, Color3.fromRGB(34, 26, 30), Enum.Material.SmoothPlastic)
		for _, face in { Enum.NormalId.Back, Enum.NormalId.Front } do
			local gui = MeetKit.face(sign, face, 12, 1.2)
			MeetKit.rect(gui, 0, 0, 1, 1, Color3.fromRGB(34, 26, 30))
			MeetKit.label(gui, g.arabic, 0.04, 0, 0.36, 0.92, m.accent, Enum.Font.GothamBold)
			MeetKit.label(gui, g.english, 0.42, 0.14, 0.54, 0.7, Color3.fromRGB(255, 240, 220), Enum.Font.GothamBlack)
			for _, y in { 0.05, 0.93 } do
				MeetKit.rect(gui, 0.02, y, 0.96, 0.02, Color3.fromRGB(214, 160, 90))
			end
		end
	end

	-- Chevrons down the wing from the gate toward the highway: two painted
	-- bars meeting at a point aimed the way out.
	local ch = m.chevrons
	local chevrons: Instance = Build.folder("Chevrons", folder)
	for i = 0, ch.count - 1 do
		local tipZ = ch.firstZ - i * ch.everyM
		for _, side in { -1, 1 } do
			local barLen = 3.2
			Build.part({
				name = "Chevron",
				size = Vector3.new(s(0.45), s(r.markingThicknessM), s(barLen)),
				cframe = at(ch.lateralM + rowMid, r.markingEpsilonM, tipZ) * CFrame.Angles(0, side * math.rad(38), 0) * CFrame.new(0, 0, s(barLen / 2)),
				color = paint,
				material = Enum.Material.Concrete,
				parent = chevrons,
			})
		end
	end

	------------------------------------------------------------------
	-- The cafe behind you.
	------------------------------------------------------------------
	MeetCafe.build(m, kit, folder)

	-- The fire ring: a stone kerb, embers, and a mud bench on three sides
	-- with cushions on it, open toward the plaza.
	do
		local fire: Instance = Build.folder("Fire", folder)
		local f = m.fire
		rod(fire, "FireRing", V(f.x, 0.02, f.z), V(f.x, 0.36, f.z), 1.5, C.stoneDark, Enum.Material.Cobblestone)
		rod(fire, "FireAsh", V(f.x, 0.3, f.z), V(f.x, 0.37, f.z), 1.12, Color3.fromRGB(44, 38, 36), Enum.Material.Slate)
		for i = 0, 6 do
			local a = i * 0.9 + rng:NextNumber(0, 0.4)
			local d = rng:NextNumber(0.05, 0.34)
			local ember = i % 2 == 0
			box(fire, "Ember", f.x + math.cos(a) * d, 0.36, f.z + math.sin(a) * d, 0.2, 0.09, 0.13, if ember then Color3.fromRGB(226, 92, 30) else Color3.fromRGB(40, 30, 26), if ember then Enum.Material.Neon else Enum.Material.Slate, { turn = CFrame.Angles(0, a * 2, 0.2) })
		end
		local function bench(x: number, z: number, w: number, d: number)
			box(fire, "MudBench", x, 0, z, w, 0.42, d, C.plaster, MeetKit.PLASTER)
			-- Loose cushions, not one long pad.
			local alongX = w > d
			local n = math.floor(math.max(w, d) / 0.95)
			for i = 0, n - 1 do
				local o = (i + 0.5 - n / 2) * 0.95
				box(fire, "Cushion", x + (if alongX then o else 0), 0.42, z + (if alongX then -0.06 else o), if alongX then 0.88 else w - 0.08, 0.11, if alongX then 0.58 else 0.88, if i % 3 == 1 then C.cream:Lerp(C.mat, 0.5) else C.sadu, Enum.Material.Fabric, { turn = CFrame.Angles(0, math.rad(rng:NextNumber(-3, 3)), 0) })
			end
		end
		bench(f.x, f.z + 2.4, 4.8, 0.75)
		bench(f.x - 2.1, f.z + 0.4, 0.6, 3.2)
		bench(f.x + 2.1, f.z + 0.4, 0.6, 3.2)
		box(fire, "BenchBack", f.x, 0.42, f.z + 2.72, 4.8, 0.5, 0.2, C.plaster, MeetKit.PLASTER)
	end

	-- Standing tables in front of the hatch: a round top, a stem, three
	-- stools and somebody's cups.
	do
		local tables: Instance = Build.folder("Tables", folder)
		for _, t in m.tables do
			rod(tables, "TableFoot", V(t.x, 0.02, t.z), V(t.x, 0.06, t.z), 0.5, C.steel, Enum.Material.Metal)
			rod(tables, "TableStem", V(t.x, 0.06, t.z), V(t.x, 0.72, t.z), 0.08, C.steel, Enum.Material.Metal)
			rod(tables, "TableTop", V(t.x, 0.72, t.z), V(t.x, 0.77, t.z), 0.85, C.timber, Enum.Material.WoodPlanks)
			local turn = rng:NextNumber(0, 6)
			for i = 0, 2 do
				local a = turn + i * math.pi * 2 / 3
				local sx, sz = t.x + math.cos(a) * 0.95, t.z + math.sin(a) * 0.95
				rod(tables, "Stool", V(sx, 0.02, sz), V(sx, 0.42, sz), 0.3, C.timberDark, Enum.Material.Wood)
				rod(tables, "StoolPad", V(sx, 0.42, sz), V(sx, 0.48, sz), 0.38, C.sadu, Enum.Material.Fabric)
				if i < 2 then
					local cx, cz = t.x + math.cos(a) * 0.25, t.z + math.sin(a) * 0.25
					rod(tables, "Cup", V(cx, 0.77, cz), V(cx, 0.88, cz), 0.09, C.cream, Enum.Material.SmoothPlastic)
				end
			end
		end
	end

	------------------------------------------------------------------
	-- Low stone walls, with a pier and cap every few metres.
	------------------------------------------------------------------
	do
		local walls: Instance = Build.folder("Walls", folder)
		local w = m.wall
		local x = m.wallX
		local gap0, gap1 = fp.z - fp.widthM / 2 - 0.3, fp.z + fp.widthM / 2 + 0.3
		local function run(a: Vector3, b: Vector3, lit: boolean)
			local d = b - a
			local mid = (a + b) / 2
			local alongX = math.abs(d.X) > math.abs(d.Z)
			local len = d.Magnitude
			local function piece(name: string, y: number, hM: number, thick: number, colour: Color3, material: Enum.Material)
				box(walls, name, mid.X, y, mid.Z, if alongX then len else thick, hM, if alongX then thick else len, colour, material)
			end
			piece("WallStone", 0, w.heightM, w.thickM, C.stoneDark, Enum.Material.Cobblestone)
			piece("WallCap", w.heightM, 0.1, w.thickM + 0.14, C.stone, Enum.Material.Limestone)
			local n = math.max(1, math.floor(len / w.pierEveryM + 0.5))
			for i = 0, n do
				local p = a + d * (i / n)
				box(walls, "Pier", p.X, 0, p.Z, 0.62, w.heightM + 0.3, 0.62, C.plaster, MeetKit.PLASTER, { shadow = true })
				box(walls, "PierCap", p.X, w.heightM + 0.3, p.Z, 0.76, 0.1, 0.76, C.stone, Enum.Material.Limestone)
				if lit and (i == 0 or i == n) then
					box(walls, "PierLamp", p.X, w.heightM + 0.4, p.Z, 0.24, 0.3, 0.24, C.lamp, Enum.Material.Neon)
					box(walls, "PierLampCap", p.X, w.heightM + 0.7, p.Z, 0.36, 0.06, 0.36, C.steel, Enum.Material.Metal)
				end
			end
		end
		run(V(x, 0, m.wallFrontZ), V(x, 0, gap0), true)
		run(V(x, 0, gap1), V(x, 0, pz.z1), true)
		run(V(pz.x0 + 2.4, 0, pz.z1), V(x, 0, pz.z1), false)
		-- Sand the wind has left against them, on the desert side.
		local function drift(dx: number, dz: number, len: number, wide: number, h: number, alongX: boolean)
			Build.ellipsoid({
				name = "SandDrift",
				size = Vector3.new(s(if alongX then len else wide), s(h * 2), s(if alongX then wide else len)),
				cframe = at(dx, -0.04, dz),
				color = C.sand,
				material = Enum.Material.Sand,
				parent = walls,
			})
		end
		drift(x + 0.5, -10, 8, 1.7, 0.3, false)
		drift(x + 0.6, 1.5, 5, 1.5, 0.22, false)
		drift(x + 0.5, 17, 9, 1.8, 0.34, false)
		drift(x + 0.6, 29, 7, 1.6, 0.24, false)
	end

	------------------------------------------------------------------
	-- Beds, palms, and the sand toward the station.
	------------------------------------------------------------------
	do
		local green: Instance = Build.folder("Planting", folder)
		for _, b in m.beds do
			kit.bed(green, b[1], b[2], b[3], b[4], b[5], C.stone, C.sand)
		end
		for _, p in m.palms do
			kit.prop(green, m.palm, p[1], 0.2, p[2], p[3], rng:NextNumber(0, 360), true)
		end
		for _, c in m.desert.clumps do
			for i = 1, c[3] do
				kit.shrub(green, c[1] + rng:NextNumber(-1.8, 1.8), -0.05, c[2] + rng:NextNumber(-2.6, 2.6), rng:NextNumber(0.6, 1.2))
				if i % 3 == 1 then
					kit.prop(green, if rng:NextNumber() < 0.5 then "rockA" else "rockB", c[1] + rng:NextNumber(-1.6, 1.6), -0.08, c[2] + rng:NextNumber(-2.4, 2.4), rng:NextNumber(0.45, 0.9), rng:NextNumber(0, 360), false)
				end
			end
		end
		for _, t in m.desert.trees do
			kit.prop(green, "desertTree", t[1], -0.05, t[2], t[3], rng:NextNumber(0, 360), true)
		end
	end

	-- Bulbs on a wire from the cafe to the shades, over the plaza.
	do
		local wires: Instance = Build.folder("Festoon", folder)
		local function wire(a: Vector3, b: Vector3, sag: number, bulbs: number)
			local function p(t: number): Vector3
				return a:Lerp(b, t) - V(0, sag * 4 * t * (1 - t), 0)
			end
			local pieces = 6
			for i = 0, pieces - 1 do
				rod(wires, "Wire", p(i / pieces), p((i + 1) / pieces), 0.025, C.steel, Enum.Material.SmoothPlastic)
			end
			for i = 1, bulbs do
				local q = p(i / (bulbs + 1))
				local bulb = box(wires, "Bulb", q.X, q.Y - 0.13, q.Z, 0.1, 0.1, 0.1, C.lamp, Enum.Material.Neon)
				bulb.Shape = Enum.PartType.Ball
			end
		end
		local c = m.cafe
		local shadeY = sh.heightM + 0.3
		wire(V(-12, c.heightM + 0.1, c.z0), V(-13, shadeY, sh.z1), 0.35, 5)
		wire(V(-5, c.heightM + 0.1, c.z0), V(-7.4, shadeY, sh.z1), 0.4, 5)
		wire(V(c.tower.x0, c.heightM + 1.2, c.tower.z0), V(7.4, shadeY, sh.z1), 0.5, 5)
		wire(V(c.tower.x1, c.heightM + 1.2, c.tower.z0), V(18.6, shadeY, sh.z1), 0.5, 5)
	end

	return folder
end

return Meet
