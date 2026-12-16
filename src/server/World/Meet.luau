--!strict
-- The meet: the spawn bay dressed as a hajwala car meet (2026-12-16).
--
-- The owner: the spawn "needs to be way more coherent and detailed
-- including where you spawn where the car spawns etc ... more intentional".
-- Before this the bay was a bare slab with eleven 32 m slot lines, and the
-- player appeared 26 m behind it facing down the road, with nothing round
-- them. Now it reads as one place, in the order a player meets it:
--
--   where you stand  a paved walkway behind the stalls, under a timber
--                    pergola, with benches; you spawn on it facing your car
--                    and the road out (the SpawnLocation is moved here)
--   where your car   ten marked, numbered stalls, exactly CarSpawner's slots
--   is
--   the way out      a lit HAJWALA arch over the lot's front edge, then
--                    painted chevrons down the wing to the highway
--   the hangout      a majlis under an areesh shade and a karak truck behind
--                    the walkway, palm planters at the corners, two
--                    floodlight masts, a footpath to the station's shop
--
-- Every number is in WorldConfig.meet, in metres in the bay's frame (x
-- across, + toward the station; z along, + back toward the start line; the
-- cars face -z). Cheap on purpose: opaque boxes in a handful of materials,
-- three SurfaceGuis, shadows only from the pergola, masts, shade and palms,
-- and nothing collides but the flush walkway and footpath (the owner does
-- not want wheels catching on anything).
local CollectionService = game:GetService("CollectionService")

local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)
local RoadNetwork = require(script.Parent.RoadNetwork)
local WorldLighting = require(script.Parent.Lighting)
local AssetRegistry = require(script.Parent.AssetRegistry)
local CarConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("CarConfig"))

type Config = WorldConfig.Config
type Context = RoadNetwork.Context

local Meet = {}

type BoxOpts = {
	collide: boolean?,
	shadow: boolean?,
	parent: Instance?,
	turn: CFrame?, -- extra rotation about the box's centre
}

local STONE = Color3.fromRGB(196, 190, 176)
local STEEL = Color3.fromRGB(46, 44, 48)
local WARM_LIGHT = Color3.fromRGB(255, 214, 160)

local function textGui(part: BasePart, face: Enum.NormalId, pps: number, glow: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps
	gui.LightInfluence = if glow > 0 then 0 else 1
	gui.Brightness = math.max(glow, 1)
	gui.MaxDistance = 900
	gui.Adornee = part
	gui.Parent = part
	return gui
end

local function label(parent: Instance, text: string, x: number, y: number, w: number, h: number, colour: Color3, font: Enum.Font)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromScale(x, y)
	l.Size = UDim2.fromScale(w, h)
	l.Text = text
	l.TextScaled = true
	l.Font = font
	l.TextColor3 = colour
	l.Parent = parent
end

function Meet.build(cfg: Config, ctx: Context, road: Instance, parent: Instance): Folder?
	local m = cfg.meet
	local bay = road:GetAttribute("BayCFrame")
	if typeof(bay) ~= "CFrame" then
		return nil
	end
	local B: CFrame = bay
	local s = ctx.s
	local folder = Build.folder("Meet", parent)
	local rng = Build.rng(4242)

	-- A point in the bay's frame, metres.
	local function at(x: number, y: number, z: number): CFrame
		return B * CFrame.new(s(x), s(y), s(z))
	end
	-- A box from its centre in x and z and its foot in y, metres.
	local function box(name: string, x: number, y0: number, z: number, sx: number, sy: number, sz: number, colour: Color3, material: Enum.Material, o: BoxOpts?): Part
		local opts: BoxOpts = o or {}
		return Build.part({
			name = name,
			size = Vector3.new(s(sx), s(sy), s(sz)),
			cframe = at(x, y0 + sy / 2, z) * (opts.turn or CFrame.identity),
			color = colour,
			material = material,
			parent = opts.parent or folder,
			collide = opts.collide,
			castShadow = opts.shadow,
		})
	end
	local function cylinder(name: string, cf: CFrame, lengthM: number, diameterM: number, colour: Color3, material: Enum.Material, p: Instance): Part
		local part = Build.part({
			name = name,
			size = Vector3.new(s(lengthM), s(diameterM), s(diameterM)),
			cframe = cf,
			color = colour,
			material = material,
			parent = p,
		})
		part.Shape = Enum.PartType.Cylinder
		return part
	end

	local r = cfg.road
	local paint = r.paintColor:Lerp(cfg.road.wear.renderedAsphaltColor, 0.15)
	local paintY = r.markingEpsilonM - r.markingThicknessM / 2

	-- Stalls: CarSpawner's ten slots, a line each side of every one, a
	-- head line behind the row and the stall's number painted behind that.
	-- An Edit-mode preview can hold a CarConfig from before spawn existed.
	local spawnCfg = (CarConfig :: any).spawn or { slotStartM = -18, slotSpacingM = 4 }
	local first, pitch = spawnCfg.slotStartM, spawnCfg.slotSpacingM
	local stalls: Instance = Build.folder("Stalls", folder)
	local st = m.stall
	for i = 0, 10 do
		box("StallLine", first - pitch / 2 + i * pitch, paintY, 0, st.lineWidthM, r.markingThicknessM, st.lengthM, paint, Enum.Material.Concrete, { parent = stalls })
	end
	local rowHalf = 5 * pitch
	local rowMid = first + 4.5 * pitch
	box("HeadLine", rowMid, paintY, st.headLineZ, rowHalf * 2, r.markingThicknessM, st.lineWidthM * 1.5, paint, Enum.Material.Concrete, { parent = stalls })
	do
		-- Long along its own z and turned a quarter: a Top-face SurfaceGui is
		-- laid out with its width along the part's z, and this turn has the
		-- numbers read upright, 1 to 10 left to right, from the walkway.
		local strip = box("StallNumbers", rowMid, paintY, st.headLineZ + 0.9, 1.1, r.markingThicknessM, rowHalf * 2, r.bayColor, Enum.Material.Concrete, { parent = stalls, turn = CFrame.Angles(0, -math.pi / 2, 0) })
		local gui = textGui(strip, Enum.NormalId.Top, 6, 0)
		for i = 0, 9 do
			label(gui, tostring(i + 1), i / 10 + 0.035, 0.05, 0.03, 0.9, paint, Enum.Font.GothamBlack)
		end
	end

	-- The walkway, where you stand. Flush ground (2 cm), so it collides.
	local wk = m.walkway
	local wz = (wk.z0 + wk.z1) / 2
	local wd = wk.z1 - wk.z0
	box("Walkway", rowMid, -0.28, wz, wk.halfWidthM * 2, 0.3, wd, wk.color, Enum.Material.Concrete, { collide = true })
	box("WalkwayEdge", rowMid, 0.02, wk.z0 + 0.12, wk.halfWidthM * 2, 0.005, 0.24, STONE:Lerp(Color3.new(0, 0, 0), 0.25), Enum.Material.Concrete)

	-- The player spawns on it, facing the cars and the way out. The
	-- SpawnLocation is RoadNetwork's; it is only moved. Non-colliding: the
	-- walkway is the floor, and a car reversing never meets a lip.
	local spawn = road:FindFirstChild("PlayerSpawn")
	if spawn and spawn:IsA("BasePart") then
		spawn.CFrame = at(m.spawnAt.x, 0.02, m.spawnAt.z) * CFrame.new(0, spawn.Size.Y / 2, 0)
		spawn.CanCollide = false
	end

	-- The pergola over the walkway.
	local pg = m.pergola
	local pergola: Instance = Build.folder("Pergola", folder)
	local pz0 = wk.z0 + pg.frontInsetM -- the roof's front edge (WorldConfig: clear of the chase camera)
	local postZ = { pz0 + 0.4, wk.z1 - 0.4 }
	local postCount = math.floor(wk.halfWidthM * 2 / pg.postEveryM)
	local span = postCount * pg.postEveryM
	for _, z in postZ do
		for i = 0, postCount do
			box("Post", rowMid - span / 2 + i * pg.postEveryM, 0, z, 0.22, pg.heightM, 0.22, pg.steel, Enum.Material.Metal, { parent = pergola })
		end
		box("Beam", rowMid, pg.heightM - 0.35, z, span + 0.6, 0.35, 0.2, pg.timber, Enum.Material.Wood, { parent = pergola, shadow = true })
	end
	local slats = math.floor(span / pg.slatEveryM)
	for i = 0, slats do
		box("Slat", rowMid - span / 2 + i * pg.slatEveryM, pg.heightM, (pz0 + wk.z1) / 2, 0.16, 0.12, wk.z1 - pz0 - 0.2, pg.timber, Enum.Material.Wood, { parent = pergola, shadow = true })
	end
	-- Benches under it, facing the cars (turned half round: a quarter turn,
	-- as first written, stood them end-on to the stalls).
	for _, x in { -2, -1, 1 } do -- bays (between posts) either side of the spawn
		AssetRegistry.place("bench", at(rowMid + x * pg.postEveryM, 0.02, wk.z1 - 1.3) * CFrame.Angles(0, math.pi, 0), 1, ctx.mps, pergola, false)
	end
	AssetRegistry.place("bin", at(rowMid + 2 * pg.postEveryM, 0.02, wk.z1 - 1.1), 1, ctx.mps, pergola, false)

	-- Floodlight masts at the walkway's ends, their heads on the lamp pool.
	local ms = m.mast
	for _, side in { -1, 1 } do
		local x = side * ms.x + rowMid
		box("Mast", x, 0, ms.z, 0.35, ms.heightM, 0.35, STEEL, Enum.Material.Metal, { shadow = true })
		box("MastArm", x, ms.heightM - 0.2, ms.z - 0.4, 0.2, 0.2, 1.2, STEEL, Enum.Material.Metal)
		for _, dx in { -0.55, 0.55 } do
			local head = box("MastHead", x + dx, ms.heightM - 0.55, ms.z - 0.9, 0.9, 0.3, 0.55, WARM_LIGHT, Enum.Material.Neon, { turn = CFrame.Angles(math.rad(-25), 0, 0) })
			CollectionService:AddTag(head, WorldLighting.LAMP_TAG)
		end
	end

	-- The arch over the way out: two steel pillars, a beam with the name
	-- facing the lot, an orange line under it.
	local ar = m.arch
	local arch: Instance = Build.folder("Arch", folder)
	for _, side in { -1, 1 } do
		box("Pillar", rowMid + side * ar.halfSpanM, 0, ar.z, 1.1, ar.heightM, 1.1, STEEL, Enum.Material.Metal, { parent = arch, shadow = true })
		box("PillarFoot", rowMid + side * ar.halfSpanM, 0, ar.z, 1.6, 0.5, 1.6, STONE, Enum.Material.Concrete, { parent = arch })
	end
	local beam = box("ArchBeam", rowMid, ar.heightM - ar.beamM, ar.z, ar.halfSpanM * 2 + 1.1, ar.beamM, 1, STEEL, Enum.Material.Metal, { parent = arch, shadow = true })
	box("ArchLine", rowMid, ar.heightM - ar.beamM - 0.1, ar.z + 0.45, ar.halfSpanM * 2 - 1, 0.1, 0.1, m.accent, Enum.Material.Neon, { parent = arch })
	do
		local gui = textGui(beam, Enum.NormalId.Back, 8, 1.6)
		label(gui, ar.arabic, 0.2, 0.08, 0.24, 0.84, m.accent, Enum.Font.GothamBold)
		label(gui, ar.english, 0.46, 0.18, 0.34, 0.64, Color3.fromRGB(255, 244, 232), Enum.Font.GothamBlack)
	end

	-- Chevrons down the wing from the arch toward the highway: two painted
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

	-- The majlis: a rug, floor cushions on three sides open to the walkway,
	-- a low table and a dallah, under an areesh (palm-frond) shade.
	local mj = m.majlis
	local majlis: Instance = Build.folder("Majlis", folder)
	local RUG = Color3.fromRGB(146, 40, 38)
	local GOLD = Color3.fromRGB(198, 150, 72)
	local CUSHION = Color3.fromRGB(112, 28, 32)
	local FROND = Color3.fromRGB(170, 140, 92)
	box("RugBorder", mj.x, 0.01, mj.z, 7, 0.02, 5.6, GOLD, Enum.Material.Fabric, { parent = majlis })
	box("Rug", mj.x, 0.015, mj.z, 6.4, 0.02, 5, RUG, Enum.Material.Fabric, { parent = majlis })
	-- Back (z+) and the two ends; the front (z-) is open.
	box("Cushion", mj.x, 0.03, mj.z + 2.1, 6, 0.3, 0.8, CUSHION, Enum.Material.Fabric, { parent = majlis })
	box("Backrest", mj.x, 0.03, mj.z + 2.6, 6, 0.75, 0.25, CUSHION, Enum.Material.Fabric, { parent = majlis })
	for _, side in { -1, 1 } do
		box("Cushion", mj.x + side * 2.7, 0.03, mj.z - 0.2, 0.8, 0.3, 3.8, CUSHION, Enum.Material.Fabric, { parent = majlis })
		box("Backrest", mj.x + side * 3.2, 0.03, mj.z - 0.2, 0.25, 0.75, 3.8, CUSHION, Enum.Material.Fabric, { parent = majlis })
	end
	box("Table", mj.x, 0.03, mj.z, 1.4, 0.32, 0.9, Color3.fromRGB(92, 60, 36), Enum.Material.Wood, { parent = majlis })
	do
		local base = at(mj.x - 0.3, 0.35, mj.z)
		local brass = Color3.fromRGB(206, 168, 84)
		cylinder("Dallah", base * CFrame.new(0, s(0.13), 0) * CFrame.Angles(0, 0, math.pi / 2), 0.26, 0.2, brass, Enum.Material.Metal, majlis)
		cylinder("DallahLid", base * CFrame.new(0, s(0.3), 0) * CFrame.Angles(0, 0, math.pi / 2), 0.08, 0.1, brass, Enum.Material.Metal, majlis)
		for k = 0, 2 do
			cylinder("Finjan", at(mj.x + 0.15 + k * 0.17, 0.35, mj.z + 0.15) * CFrame.new(0, s(0.03), 0) * CFrame.Angles(0, 0, math.pi / 2), 0.06, 0.07, Color3.fromRGB(240, 236, 226), Enum.Material.SmoothPlastic, majlis)
		end
	end
	for _, dx in { -3.4, 3.4 } do
		for _, dz in { -2.7, 2.7 } do
			box("ShadePole", mj.x + dx, 0, mj.z + dz, 0.14, 2.8, 0.14, Color3.fromRGB(96, 72, 48), Enum.Material.Wood, { parent = majlis })
		end
	end
	box("Areesh", mj.x, 2.8, mj.z, 7.4, 0.16, 6, FROND, Enum.Material.Fabric, { parent = majlis, shadow = true })
	box("AreeshFringe", mj.x, 2.45, mj.z - 2.95, 7.4, 0.35, 0.08, FROND:Lerp(Color3.new(0, 0, 0), 0.12), Enum.Material.Fabric, { parent = majlis })

	-- The karak truck, its hatch toward the walkway.
	local kk = m.karak
	local truck: Instance = Build.folder("KarakTruck", folder)
	local WHITE = Color3.fromRGB(232, 228, 220)
	box("Body", kk.x - 0.8, 0.6, kk.z, 4.6, 2.5, 2.3, WHITE, Enum.Material.SmoothPlastic, { parent = truck, shadow = true })
	box("Cab", kk.x + 2.4, 0.6, kk.z, 1.8, 1.9, 2.2, WHITE, Enum.Material.SmoothPlastic, { parent = truck })
	box("Windscreen", kk.x + 3.31, 1.6, kk.z, 0.04, 0.75, 1.9, Color3.fromRGB(30, 36, 44), Enum.Material.Glass, { parent = truck })
	box("Stripe", kk.x - 0.8, 1.0, kk.z - 1.16, 4.6, 0.25, 0.04, m.accent, Enum.Material.SmoothPlastic, { parent = truck })
	box("Hatch", kk.x - 1.0, 1.55, kk.z - 1.16, 2.8, 1.05, 0.04, Color3.fromRGB(36, 30, 28), Enum.Material.SmoothPlastic, { parent = truck })
	box("Counter", kk.x - 1.0, 1.45, kk.z - 1.33, 2.9, 0.06, 0.36, Color3.fromRGB(150, 150, 154), Enum.Material.Metal, { parent = truck })
	box("HatchGlow", kk.x - 1.0, 2.52, kk.z - 1.2, 2.7, 0.06, 0.08, WARM_LIGHT, Enum.Material.Neon, { parent = truck })
	box("Awning", kk.x - 1.0, 2.7, kk.z - 1.75, 3.2, 0.06, 1.2, m.accent, Enum.Material.Fabric, { parent = truck, turn = CFrame.Angles(math.rad(14), 0, 0) })
	for _, dx in { -2.3, 2.6 } do
		for _, dz in { -1.0, 1.0 } do
			cylinder("Wheel", at(kk.x + dx, 0.42, kk.z + dz) * CFrame.Angles(0, math.pi / 2, 0), 0.3, 0.84, Color3.fromRGB(26, 26, 28), Enum.Material.SmoothPlastic, truck)
		end
	end
	do
		local board = box("MenuBoard", kk.x - 0.8, 3.12, kk.z - 0.9, 3.4, 0.8, 0.08, Color3.fromRGB(30, 24, 22), Enum.Material.SmoothPlastic, { parent = truck })
		local gui = textGui(board, Enum.NormalId.Front, 20, 1.3)
		label(gui, kk.arabic, 0.06, 0.1, 0.38, 0.8, m.accent, Enum.Font.GothamBold)
		label(gui, kk.english, 0.48, 0.2, 0.46, 0.6, Color3.fromRGB(255, 244, 232), Enum.Font.GothamBlack)
	end

	-- Palm planters.
	local planters: Instance = Build.folder("Planters", folder)
	for _, pl in m.planters do
		box("PlanterSoil", rowMid + pl.x, 0, pl.z, 2.2, 0.4, 2.2, Color3.fromRGB(96, 74, 52), Enum.Material.Ground, { parent = planters })
		for _, side in { -1, 1 } do
			box("PlanterKerb", rowMid + pl.x + side * 1.2, 0, pl.z, 0.2, 0.5, 2.6, STONE, Enum.Material.Concrete, { parent = planters })
			box("PlanterKerb", rowMid + pl.x, 0, pl.z + side * 1.2, 2.2, 0.5, 0.2, STONE, Enum.Material.Concrete, { parent = planters })
		end
		AssetRegistry.place(m.planterPalm, at(rowMid + pl.x, 0.4, pl.z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), rng:NextNumber(0.95, 1.15), ctx.mps, planters, true)
	end

	-- The footpath from the walkway's outer end across the pad's edge to
	-- the station forecourt. Flush ground, like the walkway.
	local fp = m.footpath
	local fromX = rowMid + wk.halfWidthM
	box("Footpath", (fromX + fp.toX) / 2, -0.38, wz, fp.toX - fromX, 0.4, fp.widthM, wk.color, Enum.Material.Concrete, { collide = true })

	return folder
end

return Meet
