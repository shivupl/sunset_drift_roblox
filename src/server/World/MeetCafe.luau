--!strict
-- The karak cafe behind the spawn (2026-12-26, the owner: "rework refine and
-- polish the spawn, details buildings etc ... integrated with the environment
-- around"). A small Najdi mud-plaster building, the way the old houses round
-- Riyadh are built: thick earth walls on a stone foot, a toothed parapet, rows
-- of triangular vents, palm-trunk beams through the wall, a painted wooden
-- door, and one tower at the corner that marks the spawn from the highway.
--
-- In front of it, a veranda of palm trunks and matting with floor seating,
-- and a hatch in the wall that sells karak. It took the place of a food truck
-- made of nine boxes and a rug under a flat yellow sheet.
--
-- The walls collide; everything a car or a player could brush does not.
-- All sizes come from WorldConfig.meet.cafe, metres in the bay's frame, the
-- front toward the cars (-z).
local CollectionService = game:GetService("CollectionService")

local WorldConfig = require(script.Parent.WorldConfig)
local MeetKit = require(script.Parent.MeetKit)
local WorldLighting = require(script.Parent.Lighting)

local MeetCafe = {}

local V = Vector3.new
local FRONT = Vector3.new(0, 0, -1)

-- A Najdi door: planks, and three bands of painted diamonds.
local function paintDoor(part: BasePart)
	local g = MeetKit.face(part, Enum.NormalId.Front, 22, 0)
	local dark, ochre, red, cream = Color3.fromRGB(52, 30, 18), Color3.fromRGB(206, 150, 62), Color3.fromRGB(150, 46, 32), Color3.fromRGB(232, 218, 186)
	for i = 1, 5 do
		MeetKit.rect(g, i / 6 - 0.006, 0, 0.012, 1, dark, 0.35)
	end
	for _, y in { 0.16, 0.5, 0.84 } do
		MeetKit.rect(g, 0.05, y - 0.095, 0.9, 0.19, dark)
		MeetKit.rect(g, 0.05, y - 0.095, 0.9, 0.018, ochre)
		MeetKit.rect(g, 0.05, y + 0.077, 0.9, 0.018, ochre)
		for i = 0, 4 do
			local x = 0.14 + i * 0.18
			MeetKit.spot(g, x, y, 10, if i % 2 == 0 then red else ochre)
			MeetKit.spot(g, x, y, 4, cream)
		end
	end
	MeetKit.rect(g, 0.485, 0, 0.03, 1, dark)
end

-- A small deep window, lit from inside, behind a wooden lattice.
local function paintWindow(part: BasePart, warm: Color3)
	local g = MeetKit.face(part, Enum.NormalId.Front, 24, 1)
	local bg = MeetKit.rect(g, 0, 0, 1, 1, warm)
	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new(Color3.fromRGB(255, 226, 176), Color3.fromRGB(170, 98, 44))
	grad.Parent = bg
	local wood = Color3.fromRGB(58, 36, 22)
	for i = 0, 4 do
		MeetKit.rect(g, i * 0.24, 0, 0.045, 1, wood)
		MeetKit.rect(g, 0, i * 0.24, 1, 0.045, wood)
	end
end

function MeetCafe.build(m: typeof(WorldConfig.meet), kit: MeetKit.Kit, parent: Instance)
	local c = m.cafe
	local C = m.colors
	local box, rod = kit.box, kit.rod
	local folder = Instance.new("Folder")
	folder.Name = "Cafe"
	folder.Parent = parent

	local x0, x1, z0, z1, H = c.x0, c.x1, c.z0, c.z1, c.heightM
	local hx0, hx1 = c.hatch.x0, c.hatch.x1
	local depth = z1 - z0
	local zc = (z0 + z1) / 2
	local solid: MeetKit.BoxOpts = { collide = true, shadow = true }
	local W = MeetKit.PLASTER

	------------------------------------------------------------------
	-- Walls: the long room, then the hatch's niche beside the tower.
	------------------------------------------------------------------
	box(folder, "Wall", (x0 + hx0) / 2, 0, zc, hx0 - x0, H, depth, C.plaster, W, solid)
	local nicheD = 1.9
	local nx, nw = (hx0 + hx1) / 2, hx1 - hx0
	box(folder, "Wall", nx, 0, zc + nicheD / 2, nw, H, depth - nicheD, C.plaster, W, solid)
	box(folder, "Wall", nx, 0, z0 + nicheD / 2, nw, c.hatch.sillM, nicheD, C.plaster, W, solid)
	box(folder, "Wall", nx, c.hatch.topM, z0 + nicheD / 2, nw, H - c.hatch.topM, nicheD, C.plaster, W, solid)
	-- The stone foot, proud of the wall.
	box(folder, "Foot", (x0 + x1) / 2, 0, zc, x1 - x0 + 0.16, 0.55, depth + 0.16, C.stoneDark, Enum.Material.Sandstone)

	-- The tower.
	local t = c.tower
	local tx, tz = (t.x0 + t.x1) / 2, (t.z0 + t.z1) / 2
	local tw, td = t.x1 - t.x0, t.z1 - t.z0
	box(folder, "Wall", (hx1 + x1) / 2, 0, (t.z1 + z1) / 2 - 0.1, x1 - hx1, H, z1 - t.z1 + 0.2, C.plaster, W, solid)
	box(folder, "Tower", tx, 0, tz, tw, t.heightM, td, C.plaster, W, solid)
	box(folder, "Foot", tx, 0, tz, tw + 0.2, 0.7, td + 0.2, C.stoneDark, Enum.Material.Sandstone)
	box(folder, "TowerBand", tx, t.heightM - 1.75, tz, tw + 0.1, 0.14, td + 0.1, C.gypsum, W)

	-- Teeth along every edge a player can see, and the vents under them.
	local inset = 0.14
	kit.crenels(folder, V(x0, H, z0 + inset), V(t.x0, H, z0 + inset), 0.5, 0.82, 0.22, C.gypsum)
	kit.crenels(folder, V(x0 + inset, H, z0), V(x0 + inset, H, z1), 0.5, 0.82, 0.22, C.gypsum)
	kit.crenels(folder, V(x0, H, z1 - inset), V(x1, H, z1 - inset), 0.5, 0.82, 0.22, C.gypsum)
	kit.crenels(folder, V(x1 - inset, H, t.z1), V(x1 - inset, H, z1), 0.5, 0.82, 0.22, C.gypsum)
	kit.vents(folder, V(x0, H - 0.85, z0), V(t.x0, H - 0.85, z0), FRONT, 0.62, C.hole, C.plasterDark)
	kit.vents(folder, V(x0, H - 0.85, z1), V(x0, H - 0.85, z0), V(-1, 0, 0), 0.62, C.hole, C.plasterDark)
	kit.vents(folder, V(x1, H - 0.85, z1), V(x0, H - 0.85, z1), V(0, 0, 1), 0.62, C.hole, C.plasterDark)
	kit.vents(folder, V(x1, H - 0.85, t.z1), V(x1, H - 0.85, z1), V(1, 0, 0), 0.62, C.hole, C.plasterDark)
	local th = t.heightM
	local corners = { V(t.x0, th, t.z0), V(t.x1, th, t.z0), V(t.x1, th, t.z1), V(t.x0, th, t.z1) }
	local outs = { V(0, 0, -1), V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0) }
	for i = 1, 4 do
		local a, b, out = corners[i], corners[i % 4 + 1], outs[i]
		kit.crenels(folder, a - out * inset, b - out * inset, 0.56, 0.9, 0.24, C.gypsum)
		kit.vents(folder, a - V(0, 0.75, 0), b - V(0, 0.75, 0), out, 0.62, C.hole, C.plasterDark)
	end

	-- High slots along the back, shuttered: the side the highway comes from.
	for i = 0, 4 do
		local bx = x0 + 2.4 + i * (x1 - x0 - 4.8) / 4
		box(folder, "BackSlotFrame", bx, 2.05, z1 + 0.03, 0.75, 0.95, 0.12, C.gypsum, W)
		box(folder, "BackSlot", bx, 2.15, z1 + 0.07, 0.52, 0.75, 0.08, C.timberDark, Enum.Material.WoodPlanks)
	end

	-- Palm trunks through the wall under the parapet, front and left side.
	local beams = 12
	for i = 0, beams - 1 do
		local bx = x0 + 0.8 + i * ((t.x0 - x0 - 1.6) / (beams - 1))
		rod(folder, "PalmBeam", V(bx, H - 0.45, z0 - 0.42), V(bx, H - 0.45, z0 + 0.1), 0.17, C.trunk, Enum.Material.Wood)
	end
	for i = 0, 2 do
		local bz = t.z0 + 0.9 + i * (td - 1.8) / 2
		rod(folder, "PalmBeam", V(t.x1 - 0.1, th - 2.1, bz), V(t.x1 + 0.4, th - 2.1, bz), 0.17, C.trunk, Enum.Material.Wood)
		local bx = t.x0 + 0.9 + i * (tw - 1.8) / 2
		rod(folder, "PalmBeam", V(bx, th - 2.1, t.z0 - 0.4), V(bx, th - 2.1, t.z0 + 0.1), 0.17, C.trunk, Enum.Material.Wood)
	end

	------------------------------------------------------------------
	-- Doors and windows.
	------------------------------------------------------------------
	local function door(dx: number, dz: number)
		box(folder, "DoorFrame", dx, 0, dz - 0.05, 1.9, 2.55, 0.18, C.gypsum, W)
		paintDoor(box(folder, "Door", dx, 0.05, dz - 0.12, 1.45, 2.3, 0.12, C.timberDark, Enum.Material.WoodPlanks))
	end
	local function window(wx: number, wy: number, wz: number, w: number, h: number)
		box(folder, "WindowFrame", wx, wy - 0.12, wz - 0.03, w + 0.28, h + 0.24, 0.12, C.gypsum, W)
		paintWindow(box(folder, "Window", wx, wy, wz - 0.07, w, h, 0.08, C.timberDark, Enum.Material.Wood), C.warm)
	end
	door(c.doorX, z0)
	for _, wx in c.windows do
		window(wx, 1.35, z0, 0.85, 1.05)
	end
	-- The tower's slots, one over the other.
	window(tx, 3.6, t.z0, 0.6, 0.95)
	window(tx, 5.3, t.z0, 0.6, 0.7)

	------------------------------------------------------------------
	-- The karak hatch.
	------------------------------------------------------------------
	local h = c.hatch
	local inner = z0 + nicheD - 0.06
	local back = box(folder, "HatchBack", nx, h.sillM, inner, nw, h.topM - h.sillM, 0.08, C.warm, Enum.Material.SmoothPlastic)
	do
		local g = MeetKit.face(back, Enum.NormalId.Front, 20, 1)
		local bg = MeetKit.rect(g, 0, 0, 1, 1, Color3.new(1, 1, 1))
		local grad = Instance.new("UIGradient")
		grad.Rotation = 90
		grad.Color = ColorSequence.new(Color3.fromRGB(255, 214, 150), Color3.fromRGB(150, 84, 40))
		grad.Parent = bg
		-- Two shelves of cups, tins and jars.
		local tins = { Color3.fromRGB(150, 46, 32), Color3.fromRGB(44, 92, 78), Color3.fromRGB(214, 170, 82), Color3.fromRGB(240, 232, 214), Color3.fromRGB(84, 52, 32) }
		for row = 0, 1 do
			local shelfY = 0.4 + row * 0.38
			MeetKit.rect(g, 0.03, shelfY, 0.94, 0.035, Color3.fromRGB(70, 42, 24))
			for i = 0, 13 do
				local hgt = kit.rng:NextNumber(0.12, 0.24)
				MeetKit.rect(g, 0.05 + i * 0.066, shelfY - hgt, 0.048, hgt, tins[kit.rng:NextInteger(1, #tins)])
			end
		end
	end
	local glow = box(folder, "HatchLamp", nx, h.topM - 0.1, z0 + 0.9, nw - 0.8, 0.05, 0.12, C.lamp, Enum.Material.Neon)
	CollectionService:AddTag(glow, WorldLighting.LAMP_TAG)
	box(folder, "Counter", nx, h.sillM - 0.02, z0 + 0.05, nw + 0.1, 0.09, 1.0, C.timber, Enum.Material.WoodPlanks)
	for _, side in { -1, 1 } do
		box(folder, "HatchJamb", nx + side * (nw / 2 - 0.06), h.sillM, z0 - 0.02, 0.14, h.topM - h.sillM, 0.14, C.timberDark, Enum.Material.Wood)
	end
	box(folder, "HatchLintel", nx, h.topM - 0.08, z0 - 0.04, nw + 0.2, 0.2, 0.18, C.timberDark, Enum.Material.Wood)
	-- Kettles and cups on it.
	local brass, steel = Color3.fromRGB(206, 160, 84), Color3.fromRGB(186, 188, 192)
	local top = h.sillM + 0.07
	for i, dx in { -1.25, -0.8 } do
		local kx, kz = nx + dx, z0 + 0.12
		rod(folder, "Kettle", V(kx, top, kz), V(kx, top + 0.26, kz), 0.28, if i == 1 then steel else brass, Enum.Material.Metal)
		rod(folder, "KettleLid", V(kx, top + 0.26, kz), V(kx, top + 0.33, kz), 0.14, if i == 1 then steel else brass, Enum.Material.Metal)
		rod(folder, "KettleSpout", V(kx + 0.12, top + 0.1, kz), V(kx + 0.28, top + 0.26, kz), 0.05, if i == 1 then steel else brass, Enum.Material.Metal)
	end
	for i = 0, 4 do
		local cx = nx + 0.1 + i * 0.22
		rod(folder, "Cup", V(cx, top, z0 - 0.1), V(cx, top + 0.11, z0 - 0.1), 0.09, Color3.fromRGB(238, 232, 220), Enum.Material.SmoothPlastic)
	end
	-- A striped awning in strips, the way a cloth one is sewn.
	-- It ends at the tower, short of the menu board.
	local strips = 9
	local awn0, awnW = hx0 - 0.35, nw + 0.33
	for i = 0, strips - 1 do
		local w = awnW / strips
		box(folder, "Awning", awn0 + (i + 0.5) * w, h.topM + 0.12, z0 - 0.72, w, 0.05, 1.6, if i % 2 == 0 then C.accentCloth else C.cream, Enum.Material.Fabric, { turn = CFrame.Angles(math.rad(-16), 0, 0), shadow = true })
	end
	-- The sign over it, and a menu board beside it.
	local sign = box(folder, "KarakSign", nx, h.topM + 0.62, z0 - 0.08, nw - 0.3, 0.72, 0.1, C.timberDark, Enum.Material.Wood)
	do
		local g = MeetKit.face(sign, Enum.NormalId.Front, 24, 1.15)
		MeetKit.label(g, m.karak.arabic, 0.08, 0.04, 0.34, 0.86, Color3.fromRGB(255, 176, 96), Enum.Font.GothamBold)
		MeetKit.label(g, m.karak.english, 0.46, 0.2, 0.46, 0.6, Color3.fromRGB(255, 240, 216), Enum.Font.GothamBlack)
	end
	local board = box(folder, "MenuBoard", t.x0 + 1.0, 1.05, t.z0 - 0.06, 1.1, 1.6, 0.08, Color3.fromRGB(34, 32, 30), Enum.Material.Slate)
	do
		local g = MeetKit.face(board, Enum.NormalId.Front, 32, 0)
		local chalk = Color3.fromRGB(236, 230, 214)
		for i, row in m.karak.menu do
			local y = 0.08 + (i - 1) * 0.215
			MeetKit.label(g, row[1], 0.42, y, 0.5, 0.17, chalk, Enum.Font.GothamBold)
			MeetKit.label(g, row[2], 0.08, y + 0.02, 0.2, 0.13, Color3.fromRGB(255, 176, 96), Enum.Font.GothamBold)
		end
	end

	------------------------------------------------------------------
	-- The veranda: palm trunks on stone feet, trunk rafters, matting.
	------------------------------------------------------------------
	local v = c.veranda
	local posts = v.posts
	local vz = z0 - v.depthM
	for i = 0, posts - 1 do
		local px = v.x0 + 0.3 + i * (v.x1 - v.x0 - 0.6) / (posts - 1)
		box(folder, "PostFoot", px, 0, vz + 0.3, 0.42, 0.36, 0.42, C.stone, Enum.Material.Limestone)
		rod(folder, "Post", V(px, 0.36, vz + 0.3), V(px, v.heightM, vz + 0.3), 0.24, C.trunk, Enum.Material.Wood, true)
	end
	rod(folder, "VerandaBeam", V(v.x0, v.heightM + 0.08, vz + 0.3), V(v.x1, v.heightM + 0.08, vz + 0.3), 0.22, C.trunk, Enum.Material.Wood)
	local rafters = math.floor((v.x1 - v.x0) / 0.95)
	for i = 0, rafters do
		local rx = v.x0 + 0.1 + i * (v.x1 - v.x0 - 0.2) / rafters
		rod(folder, "Rafter", V(rx, v.heightM + 0.24, vz - 0.12), V(rx, v.heightM + 0.42, z0 + 0.05), 0.12, C.trunk, Enum.Material.Wood)
	end
	local pitch = math.atan2(0.18, v.depthM)
	box(folder, "Matting", (v.x0 + v.x1) / 2, v.heightM + 0.37, z0 - v.depthM / 2 + 0.03, v.x1 - v.x0 + 0.2, 0.07, v.depthM + 0.35, C.mat, Enum.Material.Fabric, { shadow = true, turn = CFrame.Angles(-pitch, 0, 0) })
	-- Lanterns under the beam. The two at the ends of the seating light it.
	for i = 0, posts - 2 do
		local lx = v.x0 + 0.3 + (i + 0.5) * (v.x1 - v.x0 - 0.6) / (posts - 1)
		local lz = vz + 0.3
		box(folder, "LanternRod", lx, v.heightM - 0.3, lz, 0.03, 0.3, 0.03, C.steel, Enum.Material.Metal)
		box(folder, "LanternCap", lx, v.heightM - 0.36, lz, 0.26, 0.06, 0.26, C.steel, Enum.Material.Metal)
		box(folder, "LanternFoot", lx, v.heightM - 0.68, lz, 0.24, 0.05, 0.24, C.steel, Enum.Material.Metal)
		local core = box(folder, "Lantern", lx, v.heightM - 0.63, lz, 0.17, 0.27, 0.17, C.lamp, Enum.Material.Neon)
		if i == 0 or i == posts - 2 then
			CollectionService:AddTag(core, WorldLighting.LAMP_TAG)
		end
	end

	------------------------------------------------------------------
	-- The floor seating under it: rugs, seats along the wall, low tables.
	------------------------------------------------------------------
	local function rug(rx: number, rz: number, w: number, d: number)
		local r = box(folder, "Rug", rx, 0.03, rz, w, 0.02, d, C.sadu, Enum.Material.Fabric)
		-- Sadu weave: bands along the length, a row of diamonds in the middle.
		local g = MeetKit.face(r, Enum.NormalId.Top, 10, 0)
		local black, cream, ochre = Color3.fromRGB(28, 22, 22), Color3.fromRGB(230, 216, 188), Color3.fromRGB(204, 142, 58)
		for _, e in { 0, 1 } do
			local function band(o: number, bw: number, col: Color3)
				MeetKit.rect(g, if e == 0 then o else 1 - o - bw, 0, bw, 1, col)
				MeetKit.rect(g, 0, if e == 0 then o else 1 - o - bw, 1, bw, col)
			end
			band(0, 0.05, black)
			band(0.06, 0.015, cream)
			band(0.1, 0.02, ochre)
		end
		local n = math.max(3, math.floor(w / 0.8))
		for i = 0, n - 1 do
			local y = 0.17 + (i + 0.5) * 0.66 / n
			MeetKit.spot(g, 0.5, y, 13, black)
			MeetKit.spot(g, 0.5, y, 9, cream)
			MeetKit.spot(g, 0.5, y, 5, C.sadu)
			for _, sx in { 0.27, 0.73 } do
				MeetKit.spot(g, sx, y, 6, ochre)
			end
		end
	end
	-- A run of floor seat: the pad, the back, the bolster arms with a
	-- woven stripe.
	local function seat(sx: number, sz: number, w: number)
		box(folder, "Seat", sx, 0.05, sz, w, 0.26, 0.85, C.sadu, Enum.Material.Fabric)
		box(folder, "SeatStripe", sx, 0.12, sz - 0.43, w, 0.09, 0.02, C.cream, Enum.Material.Fabric)
		box(folder, "SeatBack", sx, 0.31, sz + 0.34, w, 0.46, 0.2, C.sadu, Enum.Material.Fabric, { turn = CFrame.Angles(math.rad(-10), 0, 0) })
		box(folder, "SeatStripe", sx, 0.6, sz + 0.22, w, 0.06, 0.02, C.cream, Enum.Material.Fabric)
		local n = math.max(1, math.floor(w / 1.7))
		for i = 0, n do
			local ax = sx - w / 2 + 0.16 + i * (w - 0.32) / n
			box(folder, "Bolster", ax, 0.31, sz - 0.05, 0.3, 0.26, 0.62, C.saduDark, Enum.Material.Fabric)
		end
	end
	local function lowTable(bx: number, bz: number)
		box(folder, "Table", bx, 0.24, bz, 1.0, 0.06, 0.62, C.timber, Enum.Material.WoodPlanks)
		for _, a in { -0.42, 0.42 } do
			box(folder, "TableLeg", bx + a, 0.04, bz, 0.07, 0.2, 0.5, C.timberDark, Enum.Material.Wood)
		end
		rod(folder, "Tray", V(bx - 0.15, 0.3, bz), V(bx - 0.15, 0.32, bz), 0.42, brass, Enum.Material.Metal)
		-- The dallah: belly, neck, lid, beak.
		local dx = bx - 0.22
		rod(folder, "Dallah", V(dx, 0.32, bz), V(dx, 0.45, bz), 0.17, brass, Enum.Material.Metal)
		rod(folder, "Dallah", V(dx, 0.45, bz), V(dx, 0.56, bz), 0.1, brass, Enum.Material.Metal)
		rod(folder, "Dallah", V(dx, 0.56, bz), V(dx, 0.66, bz), 0.05, brass, Enum.Material.Metal)
		rod(folder, "Dallah", V(dx + 0.04, 0.5, bz), V(dx + 0.17, 0.55, bz), 0.04, brass, Enum.Material.Metal)
		for i = 0, 2 do
			rod(folder, "Finjan", V(bx + 0.02 + i * 0.13, 0.32, bz + 0.1), V(bx + 0.02 + i * 0.13, 0.38, bz + 0.1), 0.07, Color3.fromRGB(238, 232, 220), Enum.Material.SmoothPlastic)
		end
	end
	for _, r in c.seating do
		rug(r.x, z0 - 1.75, r.w, 2.7)
		seat(r.x, z0 - 0.55, r.w - 0.3)
		lowTable(r.x, z0 - 1.95)
	end

	------------------------------------------------------------------
	-- The roof and the side nobody planned: tank, dish, AC, gas, water.
	------------------------------------------------------------------
	rod(folder, "WaterTank", V(x0 + 4, H, zc + 1.4), V(x0 + 4, H + 1.5, zc + 1.4), 1.5, C.cream, Enum.Material.SmoothPlastic, true)
	rod(folder, "TankLid", V(x0 + 4, H + 1.5, zc + 1.4), V(x0 + 4, H + 1.6, zc + 1.4), 0.6, C.cream, Enum.Material.SmoothPlastic)
	rod(folder, "DishPole", V(x0 + 7.4, H, zc + 2), V(x0 + 7.4, H + 0.9, zc + 2), 0.07, C.steel, Enum.Material.Metal)
	rod(folder, "Dish", V(x0 + 7.4, H + 0.95, zc + 2), V(x0 + 7.45, H + 0.99, zc + 1.94), 1.1, Color3.fromRGB(206, 204, 198), Enum.Material.Metal)
	kit.prop(folder, "acUnit", x0 - 0.2, 2.2, zc, 1, 180, false)
	kit.prop(folder, "acUnit", t.x1 + 0.2, 2.6, tz + 1, 1, 0, false)
	-- A sabil: the free cooled water every Saudi street has.
	local sx, sz = t.x1 + 0.35, tz - 0.9
	local cooler = box(folder, "Sabil", sx, 0, sz, 0.55, 1.35, 1.3, Color3.fromRGB(190, 194, 198), Enum.Material.Metal)
	box(folder, "SabilTray", sx + 0.36, 0.72, sz, 0.22, 0.05, 1.2, Color3.fromRGB(150, 154, 158), Enum.Material.Metal)
	for i = -1, 1 do
		box(folder, "SabilTap", sx + 0.32, 0.98, sz + i * 0.36, 0.12, 0.05, 0.05, brass, Enum.Material.Metal)
	end
	do
		local g = MeetKit.face(cooler, Enum.NormalId.Right, 30, 0)
		MeetKit.rect(g, 0, 0, 1, 0.24, Color3.fromRGB(38, 96, 140))
		MeetKit.label(g, "ماء سبيل", 0.1, 0.02, 0.8, 0.19, Color3.new(1, 1, 1), Enum.Font.GothamBold)
	end
	for i = 0, 1 do
		rod(folder, "GasBottle", V(x0 - 0.35, 0, z1 - 1 - i * 0.45), V(x0 - 0.35, 0.95, z1 - 1 - i * 0.45), 0.36, Color3.fromRGB(150, 60, 44), Enum.Material.Metal)
	end
end

return MeetCafe
