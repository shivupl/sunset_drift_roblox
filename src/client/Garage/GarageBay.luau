--!strict
-- The dealership's showrooms (GarageThemes `showBay`, 2026-12-10). The
-- owner, of the plain built rooms: "way way way more detail literally like a
-- gta garage showroom for cars top tier 100x better"; then, of round four's
-- twelve rooms, the daylight showroom: "something like number 2 but
-- improved... make a couple variations kind of in the direction of that
-- one". Built of parts in Roblox's own materials under real lights:
--   floor   the theme's stone, a little gloss, its tile joints
--   walls   panelled (reveal lines in a grid) over a wainscot with a rail and
--           an LED line under it, a skirting; clad columns between what
--           stands against them
--   roof    beams (coffers when it says) between light panels that light the
--           room (SurfaceLights), cove light along the beams, and wall
--           washers: downlights by each wall that lay scallops of light down
--           it (SpotLights)
--   window  one, cut through its wall: reveal, frame bars, a sheen on the
--           glass, a drawn outside (sky, sand, far skyline, a low sun), its
--           glow and panes on the floor
--   slats   a walnut slat wall behind the car, lit warm from its head and foot
--   props   olive trees, a reception desk before a slat wall, a lounge under a
--           pendant, a wall screen, wheels in lit niches and on plinths
-- No light here casts shadows (ShadowMap draws them stepped on a phone); the
-- props cast the sun's, from overhead, so they stand on the floor.
local GarageThemes = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("GarageThemes"))

local GarageBay = {}

export type Ctx = {
	part: (parent: Instance, name: string, sizeM: Vector3, cf: CFrame, color: Color3, material: Enum.Material?) -> Part,
	slab: (parent: Instance, name: string, a: Vector3, b: Vector3, color: Color3, material: Enum.Material?) -> Part,
	unlitGui: (p: BasePart, face: Enum.NormalId, canvas: Vector2) -> SurfaceGui,
	trim: (top: number, inlay: { inM: number, lineM: number }?) -> (),
	floor: (p: BasePart) -> (),
}

type Wall = { key: string, a: Vector3, dir: Vector3, n: Vector3, len: number, face: Enum.NormalId }

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local CHROME = Color3.fromRGB(200, 202, 206)

local function fillFrame(parent: Instance, color: Color3, grad: ColorSequence?, rotation: number?, clear: NumberSequence?): Frame
	local fr = Instance.new("Frame")
	fr.BorderSizePixel = 0
	fr.BackgroundColor3 = if grad then WHITE else color
	fr.Size = UDim2.fromScale(1, 1)
	if grad or clear then
		local g = Instance.new("UIGradient")
		g.Rotation = rotation or 90
		if grad then
			g.Color = grad
		end
		if clear then
			g.Transparency = clear
		end
		g.Parent = fr
	end
	fr.Parent = parent
	return fr
end

function GarageBay.build(f: Folder, t: GarageThemes.Theme, bay: GarageThemes.BayRoom, ctx: Ctx)
	local r = GarageThemes.room
	local top = r.floorY + 0.012
	local ceilY = bay.ceilingM
	local tall = ceilY - top
	local sideX = r.splitX + 0.17
	local backX1 = r.splitX + 0.27
	local shadows = false

	local function slab(name: string, a: Vector3, b: Vector3, color: Color3, material: Enum.Material?): Part
		local p = ctx.slab(f, name, a, b, color, material)
		p.CastShadow = shadows
		return p
	end

	local walls: { [string]: Wall } = {}
	local function wall(key: string, a: Vector3, b: Vector3, face: Enum.NormalId)
		local run = b - a
		walls[key] = { key = key, a = a, dir = run.Unit, n = Vector3.FromNormalId(face), len = run.Magnitude, face = face }
	end
	wall("left", Vector3.new(r.leftX, 0, r.frontZ), Vector3.new(r.leftX, 0, r.backZ), Enum.NormalId.Right)
	wall("back", Vector3.new(r.leftX, 0, r.backZ), Vector3.new(backX1, 0, r.backZ), Enum.NormalId.Back)
	wall("side", Vector3.new(sideX, 0, r.backZ), Vector3.new(sideX, 0, r.frontZ), Enum.NormalId.Left)

	-- A point `u` along wall W, `y` over the floor, `o` out into the room.
	local function at(W: Wall, u: number, y: number, o: number): Vector3
		return W.a + W.dir * u + Vector3.new(0, top + y, 0) + W.n * o
	end
	local function box(W: Wall, name: string, u0: number, y0: number, o0: number, u1: number, y1: number, o1: number, color: Color3, material: Enum.Material?): Part
		return slab(name, at(W, u0, y0, o0), at(W, u1, y1, o1), color, material)
	end
	-- A cylinder at (u, y, o), its axis "along" the wall, "out" of it or "up".
	local function cyl(W: Wall, name: string, u: number, y: number, o: number, dia: number, length: number, axis: string, color: Color3, material: Enum.Material?): Part
		local x = if axis == "along" then W.dir elseif axis == "out" then W.n else Vector3.yAxis
		local yv = if axis == "up" then W.dir else Vector3.yAxis
		local p = ctx.part(f, name, Vector3.new(length, dia, dia), CFrame.fromMatrix(at(W, u, y, o), x, yv), color, material)
		p.Shape = Enum.PartType.Cylinder
		p.CastShadow = shadows
		return p
	end

	-- What stands against each wall, so the columns and washers keep clear.
	local busy: { [string]: { { number } } } = { left = {}, back = {}, side = {} }
	local function occupy(key: string, u0: number, u1: number)
		table.insert(busy[key], { u0, u1 })
	end
	local function clearOf(key: string, u: number, pad: number): boolean
		for _, s in busy[key] do
			if u > s[1] - pad and u < s[2] + pad then
				return false
			end
		end
		return true
	end
	local LENGTHS: { [string]: number } = { tv = 1.6, plinth = 0.8, planter = 0.8, niche = 0.9, lamp = 0.5 }
	for _, pr in bay.props do
		occupy(pr.wall, pr.atM, pr.atM + (pr.lengthM or LENGTHS[pr.kind] or 1))
	end
	local win = bay.window
	if win then
		local side = if win.drapes then 0.6 else 0.1
		occupy(win.wall, win.centreM - win.widthM / 2 - side, win.centreM + win.widthM / 2 + side)
	end
	local ft = bay.slatWall
	local mid = -r.leftX
	if ft then
		occupy("back", mid - ft.widthM / 2, mid + ft.widthM / 2)
	end

	-- THE FLOOR.
	local fl = bay.floor
	local tile = fl.tileM
	local seam = fl.seam
	if tile and seam then
		-- Tiles laid apart over a bed in the joints' colour, their joints
		-- 12 mm wide and 15 mm down. (Joints laid 2 mm proud of one floor
		-- slab, until 2026-12-10, flickered against it far off: the owner,
		-- "the reflecting floor overlapping issue at the back".)
		local bed = ctx.slab(f, "FloorBed", Vector3.new(r.leftX, top - 0.05, r.backZ), Vector3.new(backX1, top - 0.015, r.frontZ), seam, fl.seamMaterial)
		bed.CastShadow = false
		local g = 0.006
		local x = r.leftX
		while x < backX1 - 0.01 do
			local x1 = math.min(x + tile, backX1)
			local z = r.backZ
			while z < r.frontZ - 0.01 do
				local z1 = math.min(z + tile, r.frontZ)
				local t0 = ctx.slab(f, "FloorTile", Vector3.new(x + (if x > r.leftX then g else 0), top - 0.03, z + (if z > r.backZ then g else 0)), Vector3.new(x1 - (if x1 < backX1 then g else 0), top, z1 - (if z1 < r.frontZ then g else 0)), fl.color, fl.material)
				t0.Reflectance = fl.reflectance
				ctx.floor(t0)
				z = z1
			end
			x = x1
		end
	else
		local floor = ctx.slab(f, "ThemeFloor", Vector3.new(r.leftX, top - 0.02, r.backZ), Vector3.new(backX1, top, r.frontZ), fl.color, fl.material)
		floor.Reflectance = fl.reflectance
		ctx.floor(floor)
	end
	ctx.trim(top, bay.inlay)
	-- THE WALLS: lit, panelled over a wainscot.
	local wl = bay.wall
	local ws = bay.wainscot
	local wh = ws.heightM
	for key, W in walls do
		local opening = if win and win.wall == key then win else nil
		local o0 = if opening then opening.centreM - opening.widthM / 2 else math.huge
		local o1 = if opening then opening.centreM + opening.widthM / 2 else -math.huge
		local sill = if opening then opening.sillM else 0
		local head = if opening then opening.headM else 0
		local function piece(u0: number, u1: number, y0: number, y1: number)
			if u1 - u0 > 0.005 and y1 - y0 > 0.005 then
				box(W, "BayWall", u0, y0, -0.12, u1, y1, 0, wl.color, wl.material)
			end
		end
		-- (Each span along the wall that is not the window, and the window's.)
		local function solid(fn: (number, number) -> ())
			if opening then
				fn(0, o0)
				fn(o1, W.len)
			else
				fn(0, W.len)
			end
		end
		solid(function(a, b)
			piece(a, b, 0, tall)
		end)
		if opening then
			piece(o0, o1, 0, sill)
			piece(o0, o1, head, tall)
		end
		-- The panels' reveal lines, above the wainscot.
		local u = wl.panelW
		while u < W.len - 0.1 do
			if u < o0 - 0.05 or u > o1 + 0.05 then
				box(W, "Reveal", u - 0.007, wh + 0.05, 0, u + 0.007, tall, 0.004, wl.reveal)
			elseif head < tall then
				box(W, "Reveal", u - 0.007, head, 0, u + 0.007, tall, 0.004, wl.reveal)
			end
			u += wl.panelW
		end
		local y = wh + 0.05 + wl.panelH
		while y < tall - 0.3 do
			local inWin = opening ~= nil and y > sill and y < head
			if inWin then
				solid(function(a, b)
					box(W, "Reveal", a, y - 0.007, 0, b, y + 0.007, 0.004, wl.reveal)
				end)
			else
				box(W, "Reveal", 0, y - 0.007, 0, W.len, y + 0.007, 0.004, wl.reveal)
			end
			y += wl.panelH
		end
		-- The wainscot, its joints, the rail with its LED line, the skirting.
		local function lower(a: number, b: number)
			if b - a < 0.01 then
				return
			end
			box(W, "Wainscot", a, 0, 0, b, wh, 0.025, ws.color, ws.material)
			local s = a + ws.seamM
			while s < b - 0.1 do
				box(W, "WainscotJoint", s - 0.005, 0.1, 0.025, s + 0.005, wh, 0.029, ws.color:Lerp(BLACK, 0.45))
				s += ws.seamM
			end
			box(W, "Rail", a, wh, 0, b, wh + 0.05, 0.055, ws.rail, Enum.Material.Metal)
			if ws.led then
				box(W, "RailLed", a, wh - 0.012, 0.035, b, wh, 0.05, ws.led, Enum.Material.Neon)
			end
			box(W, "Skirting", a, 0, 0, b, 0.1, 0.035, ws.color:Lerp(BLACK, 0.6))
		end
		-- (Not behind the slat wall: its ground stood 5 mm behind the
		-- wainscot's face and flickered through it.)
		local function lowerClear(a: number, b: number)
			if key == "back" and ft then
				local s0, s1 = mid - ft.widthM / 2, mid + ft.widthM / 2
				lower(a, math.min(b, s0))
				lower(math.max(a, s1), b)
			else
				lower(a, b)
			end
		end
		if opening and sill < wh + 0.05 then
			solid(lowerClear)
		else
			lowerClear(0, W.len)
		end

		-- The columns: clad boxes with a rail band, between what stands there.
		local cl = bay.columns
		local c = cl.everyM
		while c < W.len - 0.4 do
			if clearOf(key, c, 0.3) then
				box(W, "Column", c - 0.22, 0, 0, c + 0.22, tall, 0.3, cl.color, cl.material)
				box(W, "ColumnTrim", c - 0.23, wh, 0, c + 0.23, wh + 0.05, 0.31, ws.rail, Enum.Material.Metal)
				local glow = cl.sconce
				if glow then
					-- A brass sconce on the column's face, its shade lit.
					box(W, "Sconce", c - 0.05, 2.25, 0.3, c + 0.05, 2.55, 0.32, ws.rail, Enum.Material.Metal)
					box(W, "Sconce", c - 0.015, 2.36, 0.32, c + 0.015, 2.39, 0.42, ws.rail, Enum.Material.Metal)
					cyl(W, "SconceShade", c, 2.46, 0.47, 0.15, 0.2, "up", glow, Enum.Material.Neon)
					cyl(W, "SconceCap", c, 2.565, 0.47, 0.16, 0.012, "up", ws.rail, Enum.Material.Metal)
				end
			end
			c += cl.everyM
		end

		-- The wall washers: downlights a little out from the wall, each laying
		-- a scallop of light down it. Only where the eye sees the wall.
		local wsh = bay.washers
		local uu = wsh.everyM / 2
		while uu < W.len do
			local seen = key == "back" or (key == "left" and uu > W.len - 8) or (key == "side" and uu < 8)
			if seen and not (opening and uu > o0 - 0.3 and uu < o1 + 0.3) then
				cyl(W, "WasherCan", uu, tall - 0.03, 0.55, 0.16, 0.06, "up", wsh.can, Enum.Material.Metal)
				cyl(W, "WasherLamp", uu, tall - 0.065, 0.55, 0.1, 0.012, "up", wsh.color, Enum.Material.Neon)
				local from = at(W, uu, tall - 0.12, 0.55)
				local holder = ctx.part(f, "WasherLight", Vector3.new(0.05, 0.05, 0.05), CFrame.lookAt(from, at(W, uu, tall - 3.2, -0.3)), wsh.color)
				holder.Transparency = 1
				local sp = Instance.new("SpotLight")
				sp.Face = Enum.NormalId.Front
				sp.Angle = 56
				sp.Range = 7
				sp.Brightness = wsh.brightness
				sp.Color = wsh.color
				sp.Shadows = false
				sp.Parent = holder
			end
			uu += wsh.everyM
		end
	end

	-- THE ROOF: the ceiling, beams between the light panels (coffers when it
	-- says), and the panels lighting the room.
	local cg = bay.ceiling
	local ceiling = ctx.slab(f, "ThemeCeiling", Vector3.new(r.leftX, ceilY, r.backZ), Vector3.new(backX1, ceilY + 0.04, r.frontZ), cg.color)
	ceiling.CastShadow = false
	local lt = bay.lights
	local function between(list: { number }, lo: number, hi: number): { number }
		local out = {}
		local gap = if #list > 1 then list[2] - list[1] else 3
		local v = list[1] - gap / 2
		while v < hi do
			if v > lo then
				table.insert(out, v)
			end
			v += gap
		end
		return out
	end
	local bmat = cg.beamMaterial or Enum.Material.Metal
	local cove = cg.cove
	local trim = cg.trim
	for _, z in between(lt.rowsZ, r.backZ + 0.3, r.frontZ - 0.3) do
		slab("RoofBeam", Vector3.new(r.leftX, ceilY - 0.38, z - 0.09), Vector3.new(backX1, ceilY, z + 0.09), cg.beam, bmat)
		if trim then
			slab("BeamTrim", Vector3.new(r.leftX, ceilY - 0.395, z - 0.03), Vector3.new(backX1, ceilY - 0.38, z + 0.03), trim, Enum.Material.Metal)
		end
		if cove then
			-- Light along each side of the beam where it meets the ceiling.
			slab("Cove", Vector3.new(r.leftX, ceilY - 0.03, z - 0.112), Vector3.new(backX1, ceilY - 0.008, z - 0.092), cove, Enum.Material.Neon)
			slab("Cove", Vector3.new(r.leftX, ceilY - 0.03, z + 0.092), Vector3.new(backX1, ceilY - 0.008, z + 0.112), cove, Enum.Material.Neon)
		end
	end
	if cg.coffered then
		for _, x in between(lt.colsX, r.leftX + 0.3, backX1 - 0.3) do
			slab("RoofBeam", Vector3.new(x - 0.09, ceilY - 0.38, r.backZ), Vector3.new(x + 0.09, ceilY, r.frontZ), cg.beam, bmat)
			if trim then
				slab("BeamTrim", Vector3.new(x - 0.03, ceilY - 0.395, r.backZ), Vector3.new(x + 0.03, ceilY - 0.38, r.frontZ), trim, Enum.Material.Metal)
			end
			if cove then
				slab("Cove", Vector3.new(x - 0.112, ceilY - 0.03, r.backZ), Vector3.new(x - 0.092, ceilY - 0.008, r.frontZ), cove, Enum.Material.Neon)
				slab("Cove", Vector3.new(x + 0.092, ceilY - 0.03, r.backZ), Vector3.new(x + 0.112, ceilY - 0.008, r.frontZ), cove, Enum.Material.Neon)
			end
		end
	end
	for _, z in lt.rowsZ do
		for _, x in lt.colsX do
			local hw, hd = lt.panel.X / 2, lt.panel.Y / 2
			slab("LightHousing", Vector3.new(x - hw - 0.05, ceilY - 0.03, z - hd - 0.05), Vector3.new(x + hw + 0.05, ceilY, z + hd + 0.05), cg.color:Lerp(BLACK, 0.5), Enum.Material.Metal)
			local panel = slab("LightPanel", Vector3.new(x - hw, ceilY - 0.045, z - hd), Vector3.new(x + hw, ceilY - 0.03, z + hd), lt.color, Enum.Material.Neon)
			local sl = Instance.new("SurfaceLight")
			sl.Face = Enum.NormalId.Bottom
			sl.Angle = 120
			sl.Range = lt.range
			sl.Brightness = lt.brightness
			sl.Color = lt.color
			sl.Shadows = false
			sl.Parent = panel
		end
	end

	-- THE SLAT WALL behind the car: walnut slats on a dark ground, standing
	-- on the floor, lit warm from a line at its head and one at its foot.
	local back = walls.back
	local function slatPanel(W: Wall, u0: number, u1: number, y0: number, y1: number, wood: Color3, led: Color3)
		box(W, "SlatGround", u0, y0, 0, u1, y1, 0.02, wood:Lerp(BLACK, 0.7))
		local pitch, sw = 0.1, 0.055
		local n = math.floor((u1 - u0) / pitch)
		local lead = (u1 - u0 - n * pitch) / 2
		for k = 0, n - 1 do
			local a = u0 + lead + k * pitch + (pitch - sw) / 2
			local tone = if k % 3 == 0 then wood:Lerp(BLACK, 0.08) elseif k % 3 == 1 then wood else wood:Lerp(WHITE, 0.05)
			box(W, "Slat", a, y0 + 0.04, 0.02, a + sw, y1 - 0.04, 0.065, tone, Enum.Material.Wood)
		end
		box(W, "SlatLed", u0, y1 - 0.025, 0.07, u1, y1 - 0.005, 0.09, led, Enum.Material.Neon)
		box(W, "SlatLed", u0, y0 + 0.005, 0.07, u1, y0 + 0.025, 0.09, led, Enum.Material.Neon)
	end
	if ft then
		slatPanel(back, mid - ft.widthM / 2, mid + ft.widthM / 2, 0, ft.heightM, ft.wood, ft.led)
		local holder = ctx.part(f, "SlatGlow", Vector3.new(0.05, 0.05, 0.05), CFrame.new(at(back, mid, ft.heightM * 0.55, 1.0)), ft.led)
		holder.Transparency = 1
		local pl = Instance.new("PointLight")
		pl.Range = 7
		pl.Brightness = 0.8
		pl.Color = ft.led
		pl.Shadows = false
		pl.Parent = holder
	end

	-- THE WINDOW.
	if win then
		local W = walls[win.wall]
		local u0, u1 = win.centreM - win.widthM / 2, win.centreM + win.widthM / 2
		local sill, head = win.sillM, win.headM
		local jd = win.jambM
		local rv = wl.color:Lerp(BLACK, 0.12)
		box(W, "Reveal", u0 - 0.05, sill, -jd, u0, head, 0, rv, wl.material)
		box(W, "Reveal", u1, sill, -jd, u1 + 0.05, head, 0, rv, wl.material)
		box(W, "Reveal", u0 - 0.05, head, -jd, u1 + 0.05, head + 0.05, 0, rv:Lerp(BLACK, 0.2), wl.material)
		box(W, "Sill", u0 - 0.08, math.max(sill - 0.05, 0), -jd, u1 + 0.08, sill + 0.005, 0.06, ws.rail, Enum.Material.Metal)
		local bo = -jd * 0.6
		local fw, fd = 0.06, 0.09
		local paneW = win.widthM / win.panes
		for i = 0, win.panes do
			local wd = if i == 0 or i == win.panes then fw * 1.5 else fw
			local a0 = math.clamp(u0 + paneW * i - wd / 2, u0, u1 - wd)
			box(W, "WindowFrame", a0, sill, bo - fd / 2, a0 + wd, head, bo + fd / 2, win.frame, Enum.Material.Metal)
		end
		box(W, "WindowFrame", u0, head - fw * 1.5, bo - fd / 2, u1, head, bo + fd / 2, win.frame, Enum.Material.Metal)
		box(W, "WindowFrame", u0, sill, bo - fd / 2, u1, sill + fw * 1.5, bo + fd / 2, win.frame, Enum.Material.Metal)
		if win.transomM then
			local ty = head - win.transomM
			box(W, "WindowFrame", u0, ty - fw / 2, bo - fd / 2, u1, ty + fw / 2, bo + fd / 2, win.frame, Enum.Material.Metal)
		end
		local flat = Vector3.new(math.abs(W.dir.X), 0, math.abs(W.dir.Z))
		local thick = Vector3.new(math.abs(W.n.X), 0, math.abs(W.n.Z))
		local glass = ctx.part(f, "Glass", flat * win.widthM + Vector3.yAxis * (head - sill) + thick * 0.01, CFrame.new(at(W, win.centreM, (sill + head) / 2, bo - fd)), win.frame)
		glass.Transparency = 1
		fillFrame(ctx.unlitGui(glass, W.face, Vector2.new(256, 256)), WHITE, nil, 60, NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, 1),
			NumberSequenceKeypoint.new(0.45, 0.9),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(0.68, 0.94),
			NumberSequenceKeypoint.new(0.76, 1),
			NumberSequenceKeypoint.new(1, 1),
		}))
		-- The outside, drawn 1.8 m beyond the glass.
		local y0, y1 = math.min(sill - 1.5, 0), head + 1.8
		local outside = ctx.part(f, "Outside", flat * (win.widthM + 4.4) + Vector3.yAxis * (y1 - y0) + thick * 0.02, CFrame.new(at(W, win.centreM, (y0 + y1) / 2, -jd - 1.8)), win.sky.horizon)
		-- Square canvas pixels, so what is drawn round stays round.
		local wM, hM = win.widthM + 4.4, y1 - y0
		local cw = 1024
		local ch = math.floor(cw * hM / wM)
		local og = ctx.unlitGui(outside, W.face, Vector2.new(cw, ch))
		local hz = (y1 - win.horizonM) / (y1 - y0)
		local sd = win.sunDisc
		-- Where the sun stands across the card (the photo's own, once placed).
		local sunShare = if sd then sd.x else 0.5
		local ph = win.photo
		if ph then
			-- A photograph (`photo`): scaled to cover the card, its horizon on
			-- the room's, its sun over `sunDisc.x` as far as the cover allows.
			local hzPx = hz * ch
			local ih = math.max(hzPx / ph.horizon, (ch - hzPx) / (1 - ph.horizon), cw * ph.size.Y / ph.size.X)
			local iw = ih * ph.size.X / ph.size.Y
			local want = (if sd then sd.x else 0.5) * cw - ph.sunX * iw
			local img = Instance.new("ImageLabel")
			img.Name = "View"
			img.BackgroundTransparency = 1
			img.BorderSizePixel = 0
			img.Image = ph.image
			img.ScaleType = Enum.ScaleType.Stretch
			img.Size = UDim2.fromOffset(iw, ih)
			local left = math.clamp(want, cw - iw, 0)
			img.Position = UDim2.fromOffset(left, hzPx - ph.horizon * ih)
			img.Parent = og
			sunShare = (left + ph.sunX * iw) / cw
		else
			local skyMid = win.sky.mid
			local skyGrad = if skyMid
				then ColorSequence.new({
					ColorSequenceKeypoint.new(0, win.sky.top),
					ColorSequenceKeypoint.new(0.55, skyMid),
					ColorSequenceKeypoint.new(1, win.sky.horizon),
				})
				else ColorSequence.new(win.sky.top, win.sky.horizon)
			local sky = fillFrame(og, win.sky.top, skyGrad)
			sky.Size = UDim2.fromScale(1, hz)
			local sand = fillFrame(og, win.ground.far, ColorSequence.new(win.ground.far, win.ground.near))
			sand.Position = UDim2.fromScale(0, hz)
			sand.Size = UDim2.fromScale(1, 1 - hz)
			local function disc(parent: Instance, color: Color3, clear: number, cx: number, cy: number, dPx: number)
				local d = fillFrame(parent, color)
				d.BackgroundTransparency = clear
				d.AnchorPoint = Vector2.new(0.5, 0.5)
				d.Position = UDim2.fromOffset(cx, cy)
				d.Size = UDim2.fromOffset(dPx, dPx)
				local round = Instance.new("UICorner")
				round.CornerRadius = UDim.new(0.5, 0)
				round.Parent = d
			end
			-- A low sun on the horizon, under a soft glow, behind the skyline.
			if sd then
				local dPx = sd.size * cw
				for k, grow in { 4.0, 2.4, 1.5, 1.0 } do
					disc(og, sd.color, ({ 0.88, 0.78, 0.55, 0 })[k], sd.x * cw, hz * ch - dPx * 0.18, dPx * grow)
				end
			end
			local rng = Random.new(11)
			local x = 0.06
			while x < 0.94 do
				local bw = rng:NextNumber(0.012, 0.04)
				local bh = rng:NextNumber(0.015, 0.05)
				local b = fillFrame(og, win.skyline)
				b.AnchorPoint = Vector2.new(0, 1)
				b.Position = UDim2.fromScale(x, hz)
				b.Size = UDim2.fromScale(bw, bh)
				x += bw + rng:NextNumber(0, 0.025)
			end
			local haze = fillFrame(og, win.sky.horizon:Lerp(WHITE, 0.4), nil, 90, NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.4),
				NumberSequenceKeypoint.new(1, 1),
			}))
			haze.AnchorPoint = Vector2.new(0, 0.5)
			haze.Position = UDim2.fromScale(0, hz)
			haze.Size = UDim2.fromScale(1, 0.05)
			-- Dune ridges, far to near: a band each, its top a row of soft humps.
			local dunes = win.dunes
			if dunes then
				for k, col in dunes do
					local line = (hz + 0.012 + (k - 1) * 0.035) * ch
					local band = fillFrame(og, col, ColorSequence.new(col, col:Lerp(BLACK, 0.25)))
					band.Position = UDim2.fromOffset(0, line)
					band.Size = UDim2.new(1, 0, 1, -line)
					local dx = rng:NextNumber(-0.1, 0)
					while dx < 1.05 do
						local w = rng:NextNumber(0.2, 0.42) * cw
						local h = rng:NextNumber(0.035, 0.07) * ch
						local hump = fillFrame(og, col)
						hump.AnchorPoint = Vector2.new(0, 0.5)
						hump.Position = UDim2.fromOffset(dx * cw, line)
						hump.Size = UDim2.fromOffset(w, h)
						local round = Instance.new("UICorner")
						round.CornerRadius = UDim.new(0.5, 0)
						round.Parent = hump
						dx += w / cw * rng:NextNumber(0.55, 0.8)
					end
				end
			end
			-- Palms in silhouette before the dunes: a leaning trunk, a crown of
			-- fronds.
			local palm = win.palms
			if palm then
				for _, spec in { { 0.12, 0.2, -4 }, { 0.19, 0.15, 5 }, { 0.86, 0.22, 3 } } do
					local bx, by = spec[1] * cw, (hz + 0.07) * ch
					local h = spec[2] * ch
					local tilt = math.rad(spec[3])
					local trunk = fillFrame(og, palm)
					trunk.AnchorPoint = Vector2.new(0.5, 0.5)
					trunk.Position = UDim2.fromOffset(bx + math.sin(tilt) * h / 2, by - math.cos(tilt) * h / 2)
					trunk.Size = UDim2.fromOffset(math.max(3, h * 0.035), h)
					trunk.Rotation = spec[3]
					local cx, cy = bx + math.sin(tilt) * h, by - math.cos(tilt) * h
					local fl0 = h * 0.42
					for _, a in { 160, 190, 215, 240, 262, 285, 310, 335, 20 } do
						local len = fl0 * (if a == 160 or a == 20 then 0.85 else 1)
						local fr = fillFrame(og, palm)
						fr.AnchorPoint = Vector2.new(0.5, 0.5)
						fr.Position = UDim2.fromOffset(cx + math.cos(math.rad(a)) * len / 2, cy + math.sin(math.rad(a)) * len / 2 + len * 0.08)
						fr.Size = UDim2.fromOffset(len, math.max(2, h * 0.03))
						fr.Rotation = a
					end
					disc(og, palm, 0, cx, cy, h * 0.07)
				end
			end
		end
		-- Sheer drapes either side of the glass, in folds, on a brass rod.
		local drape = win.drapes
		if drape then
			local rodY = head + 0.28
			cyl(W, "DrapeRod", win.centreM, rodY, 0.11, 0.035, win.widthM + 1.3, "along", bay.accent, Enum.Material.Metal)
			for _, e in { u0 - 0.67, u1 + 0.67 } do
				cyl(W, "DrapeFinial", e, rodY, 0.11, 0.07, 0.07, "along", bay.accent, Enum.Material.Metal)
			end
			for _, a in { u0 - 0.58, u1 + 0.03 } do
				for k = 0, 5 do
					local f0 = a + k * 0.55 / 6
					local deep = k % 2 == 0
					local fold = box(W, "Drape", f0, 0.02, if deep then 0.06 else 0.1, f0 + 0.55 / 6, rodY - 0.03, if deep then 0.12 else 0.16, if deep then drape:Lerp(BLACK, 0.07) else drape, Enum.Material.Fabric)
					fold.Transparency = 0.12
				end
			end
		end
		-- The low sun's path across the floor from the glass: strips across
		-- it, brightest in the middle, each fading into the room.
		local streak = win.streak
		if streak and sd then
			local su = math.clamp(win.centreM + (sunShare - 0.5) * wM, u0 + 0.8, u1 - 0.8)
			local len = 7
			local xs = Vector3.yAxis:Cross(W.n)
			for k, share in { 0.92, 0.8, 0.66, 0.8, 0.92 } do
				local off = (k - 3) * 0.28
				local c0 = at(W, su + off, 0, len / 2 + 0.02)
				local sp = ctx.part(f, "SunPath", Vector3.new(0.28, 0.004, len), CFrame.fromMatrix(Vector3.new(c0.X, top + 0.005, c0.Z), xs, Vector3.yAxis, W.n), fl.color)
				sp.Transparency = 1
				fillFrame(ctx.unlitGui(sp, Enum.NormalId.Top, Vector2.new(16, 256)), streak, nil, 90, NumberSequence.new(share, 1))
			end
		end
		-- Its glow and panes on the floor, fading into the room.
		local depth = math.clamp((head - sill) * 0.9, 2, 4)
		local x0 = Vector3.yAxis:Cross(W.n)
		local centre = at(W, win.centreM, 0, depth / 2 + 0.01)
		local fcf = CFrame.fromMatrix(Vector3.new(centre.X, top + 0.004, centre.Z), x0, Vector3.yAxis, W.n)
		local spill = ctx.part(f, "WindowSpill", Vector3.new(win.widthM + 1.2, 0.004, depth), fcf, fl.color)
		spill.Transparency = 1
		local sg = ctx.unlitGui(spill, Enum.NormalId.Top, Vector2.new(512, 256))
		fillFrame(sg, win.spill, nil, 90, NumberSequence.new(0.75, 1))
		local inset = 0.6 / (win.widthM + 1.2)
		local paneShare = (1 - inset * 2) / win.panes
		local reach = math.clamp((head - sill) / 2 / depth, 0.2, 1)
		for i = 0, win.panes - 1 do
			local p = fillFrame(sg, win.sky.horizon, nil, 90, NumberSequence.new(0.68, 1))
			p.Position = UDim2.fromScale(inset + paneShare * i + paneShare * 0.04, math.min(sill / 2 / depth, 0.3))
			p.Size = UDim2.fromScale(paneShare * 0.92, reach)
		end
	end

	-- THE PROPS: they cast the sun's shadow, so they stand on the floor.
	shadows = true
	local function wheel(W: Wall, u: number, y: number, o: number)
		-- Seen face on: tyre, a bright lip, a dark well, five bright spokes.
		cyl(W, "Tyre", u, y, o, 0.66, 0.22, "out", Color3.fromRGB(26, 26, 28))
		cyl(W, "RimLip", u, y, o + 0.005, 0.46, 0.225, "out", CHROME, Enum.Material.Metal).Reflectance = 0.15
		cyl(W, "RimWell", u, y, o + 0.007, 0.41, 0.225, "out", Color3.fromRGB(44, 45, 48), Enum.Material.Metal)
		local face = o + 0.12
		local c = at(W, u, y, face)
		for k = 0, 4 do
			local th = math.rad(90 + k * 72)
			local dirv = W.dir * math.cos(th) + Vector3.yAxis * math.sin(th)
			local p = ctx.part(f, "Spoke", Vector3.new(0.18, 0.045, 0.02), CFrame.fromMatrix(c + dirv * 0.1, dirv, W.n:Cross(dirv)), CHROME, Enum.Material.Metal)
			p.Reflectance = 0.15
			p.CastShadow = true
		end
		cyl(W, "Hub", u, y, face - 0.005, 0.1, 0.02, "out", Color3.fromRGB(30, 30, 32), Enum.Material.Metal)
	end
	local PROP: { [string]: (W: Wall, pr: GarageThemes.BayProp) -> () } = {
		-- A sofa against the wall on a rug, a low table before it, an
		-- armchair at each end of the table facing in, and a linear pendant
		-- over the table.
		lounge = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 2.4
			local col = pr.color or Color3.fromRGB(58, 40, 30)
			local mat = Enum.Material.Leather
			local cushion = col:Lerp(WHITE, 0.05)
			local rug = Color3.fromRGB(196, 188, 176):Lerp(col, 0.25)
			box(W, "Rug", u - 1.15, 0, 0.1, u + L + 1.15, 0.008, 2.7, rug:Lerp(BLACK, 0.3), Enum.Material.Fabric)
			box(W, "Rug", u - 1.0, 0.008, 0.25, u + L + 1.0, 0.011, 2.55, rug, Enum.Material.Fabric)
			box(W, "Sofa", u, 0.1, 0.12, u + L, 0.4, 0.95, col, mat)
			box(W, "Sofa", u, 0.4, 0.12, u + L, 0.86, 0.34, col, mat)
			box(W, "Sofa", u, 0.4, 0.12, u + 0.18, 0.64, 0.95, col, mat)
			box(W, "Sofa", u + L - 0.18, 0.4, 0.12, u + L, 0.64, 0.95, col, mat)
			local n = 3
			local w = (L - 0.36) / n
			for k = 0, n - 1 do
				local a = u + 0.18 + w * k
				box(W, "Cushion", a + 0.01, 0.4, 0.34, a + w - 0.01, 0.53, 0.94, cushion, mat)
				box(W, "Cushion", a + 0.01, 0.53, 0.34, a + w - 0.01, 0.82, 0.48, cushion, mat)
			end
			for _, lu in { u + 0.05, u + L - 0.1 } do
				box(W, "SofaLeg", lu, 0, 0.18, lu + 0.05, 0.1, 0.23, CHROME, Enum.Material.Metal)
				box(W, "SofaLeg", lu, 0, 0.84, lu + 0.05, 0.1, 0.89, CHROME, Enum.Material.Metal)
			end
			box(W, "Table", u + 0.5, 0.38, 1.4, u + L - 0.5, 0.42, 2.0, Color3.fromRGB(236, 232, 226), Enum.Material.Marble).Reflectance = 0.1
			box(W, "TableBase", u + 0.7, 0.008, 1.55, u + L - 0.7, 0.38, 1.85, Color3.fromRGB(150, 102, 62), Enum.Material.Wood)
			-- The armchairs: `a` their low end along the wall, `back` which end
			-- their back is at; across the table's middle.
			local c = 1.7
			local function armchair(a: number, backLow: boolean)
				local b0, b1 = if backLow then a else a + 0.62, if backLow then a + 0.18 else a + 0.8
				local s0, s1 = if backLow then a + 0.18 else a, if backLow then a + 0.8 else a + 0.62
				box(W, "Armchair", a, 0.1, c - 0.4, a + 0.8, 0.4, c + 0.4, col, mat)
				box(W, "Armchair", b0, 0.4, c - 0.4, b1, 0.8, c + 0.4, col, mat)
				box(W, "Armchair", a, 0.4, c - 0.4, a + 0.8, 0.6, c - 0.27, col, mat)
				box(W, "Armchair", a, 0.4, c + 0.27, a + 0.8, 0.6, c + 0.4, col, mat)
				box(W, "Cushion", s0, 0.4, c - 0.27, s1, 0.5, c + 0.27, cushion, mat)
				for _, lu in { a + 0.04, a + 0.72 } do
					for _, lo in { c - 0.36, c + 0.32 } do
						box(W, "ChairLeg", lu, 0, lo, lu + 0.04, 0.1, lo + 0.04, CHROME, Enum.Material.Metal)
					end
				end
			end
			armchair(u - 0.98, true)
			armchair(u + L + 0.18, false)
			-- The pendant: a bar on two rods from the ceiling, lit beneath.
			local hang: { BasePart } = {
				box(W, "Pendant", u + 0.45, 2.4, c - 0.04, u + L - 0.45, 2.46, c + 0.04, Color3.fromRGB(30, 28, 26), Enum.Material.Metal),
				box(W, "PendantLed", u + 0.47, 2.392, c - 0.025, u + L - 0.47, 2.4, c + 0.025, Color3.fromRGB(255, 232, 196), Enum.Material.Neon),
				box(W, "PendantRod", u + 0.7, 2.46, c - 0.006, u + 0.712, tall, c + 0.006, Color3.fromRGB(30, 28, 26), Enum.Material.Metal),
				box(W, "PendantRod", u + L - 0.712, 2.46, c - 0.006, u + L - 0.7, tall, c + 0.006, Color3.fromRGB(30, 28, 26), Enum.Material.Metal),
			}
			for _, h in hang do
				h.CastShadow = false
			end
		end,
		-- A floor lamp: a brass stem on a disc, its drum shade lit warm.
		lamp = function(W, pr)
			local u = pr.atM + 0.25
			local o = 0.45
			local metal = bay.accent
			cyl(W, "LampBase", u, 0.015, o, 0.3, 0.03, "up", metal, Enum.Material.Metal)
			cyl(W, "LampStem", u, 0.78, o, 0.025, 1.5, "up", metal, Enum.Material.Metal)
			local shade = cyl(W, "LampShade", u, 1.62, o, 0.42, 0.34, "up", Color3.fromRGB(226, 172, 112), Enum.Material.Neon)
			local pl = Instance.new("PointLight")
			pl.Range = 5
			pl.Brightness = 0.7
			pl.Color = Color3.fromRGB(255, 196, 130)
			pl.Shadows = false
			pl.Parent = shade
		end,
		-- An olive tree in a stone pot.
		planter = function(W, pr)
			local u = pr.atM + 0.4
			local o = 0.55
			local pot = pr.color or Color3.fromRGB(232, 228, 220)
			cyl(W, "Pot", u, 0.43, o, 0.62, 0.86, "up", pot, Enum.Material.SmoothPlastic)
			cyl(W, "PotRim", u, 0.87, o, 0.66, 0.04, "up", pot:Lerp(BLACK, 0.06), Enum.Material.SmoothPlastic)
			cyl(W, "Soil", u, 0.885, o, 0.56, 0.02, "up", Color3.fromRGB(52, 40, 30), Enum.Material.Ground)
			local bark = Color3.fromRGB(96, 78, 60)
			cyl(W, "Trunk", u, 1.35, o, 0.08, 0.95, "up", bark, Enum.Material.Wood)
			local rng = Random.new(math.floor(pr.atM * 100) + 7)
			local leaf0, leaf1 = Color3.fromRGB(78, 102, 60), Color3.fromRGB(112, 132, 80)
			for _ = 1, 11 do
				local d = rng:NextNumber(0.38, 0.6)
				local bu = u + rng:NextNumber(-0.42, 0.42)
				local by = 2.1 + rng:NextNumber(-0.28, 0.36)
				local bo = o + rng:NextNumber(-0.22, 0.22)
				local p = ctx.part(f, "Leaves", Vector3.new(d, d, d), CFrame.new(at(W, bu, by, bo)), leaf0:Lerp(leaf1, rng:NextNumber()), Enum.Material.LeafyGrass)
				p.Shape = Enum.PartType.Ball
				p.CastShadow = true
			end
		end,
		-- A reception desk a metre out from the wall, its front fluted, a
		-- stone top lit beneath, a screen on it; behind it on the wall, a
		-- walnut slat panel lit from its head and foot.
		desk = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 2.8
			local wood = pr.color or Color3.fromRGB(116, 76, 48)
			shadows = false
			slatPanel(W, u - 0.25, u + L + 0.25, 0.9, 3.2, wood, Color3.fromRGB(255, 226, 180))
			shadows = true
			box(W, "DeskBase", u + 0.06, 0, 1.06, u + L - 0.06, 0.06, 1.55, Color3.fromRGB(20, 18, 16))
			box(W, "Desk", u, 0.06, 1.0, u + L, 1.0, 1.6, wood, Enum.Material.Wood)
			local fl0 = u + 0.06
			while fl0 < u + L - 0.06 do
				box(W, "DeskFlute", fl0, 0.08, 1.6, fl0 + 0.02, 0.96, 1.612, wood:Lerp(BLACK, 0.35), Enum.Material.Wood)
				fl0 += 0.1
			end
			box(W, "DeskTop", u - 0.05, 1.0, 0.94, u + L + 0.05, 1.05, 1.66, Color3.fromRGB(238, 234, 228), Enum.Material.Marble).Reflectance = 0.08
			box(W, "DeskLed", u, 0.982, 1.6, u + L, 0.998, 1.625, Color3.fromRGB(255, 232, 196), Enum.Material.Neon)
			local m = u + L * 0.62
			box(W, "Monitor", m, 1.16, 1.22, m + 0.56, 1.5, 1.24, Color3.fromRGB(16, 16, 18))
			box(W, "MonitorStand", m + 0.25, 1.05, 1.25, m + 0.31, 1.2, 1.29, Color3.fromRGB(40, 40, 44), Enum.Material.Metal)
			box(W, "MonitorStand", m + 0.18, 1.05, 1.2, m + 0.38, 1.06, 1.34, Color3.fromRGB(40, 40, 44), Enum.Material.Metal)
		end,
		-- A wheel in a lit niche: a walnut surround, an LED line in its head.
		niche = function(W, pr)
			local u = pr.atM
			local L = pr.lengthM or 0.9
			local frame = pr.color or bay.wainscot.color
			box(W, "Niche", u, 1.0, 0, u + L, 1.08, 0.24, frame, Enum.Material.Wood)
			box(W, "Niche", u, 1.92, 0, u + L, 2.0, 0.22, frame, Enum.Material.Wood)
			box(W, "Niche", u, 1.08, 0, u + 0.08, 1.92, 0.22, frame, Enum.Material.Wood)
			box(W, "Niche", u + L - 0.08, 1.08, 0, u + L, 1.92, 0.22, frame, Enum.Material.Wood)
			box(W, "NicheBack", u + 0.08, 1.08, 0, u + L - 0.08, 1.92, 0.012, frame:Lerp(BLACK, 0.55))
			box(W, "NicheLed", u + 0.1, 1.9, 0.13, u + L - 0.1, 1.917, 0.2, Color3.fromRGB(255, 232, 196), Enum.Material.Neon)
			wheel(W, u + L / 2, 1.08 + 0.35, 0.12)
		end,
		tv = function(W, pr)
			local u = pr.atM
			local p = box(W, "Screen", u, 1.45, 0, u + 1.6, 2.35, 0.05, Color3.fromRGB(12, 12, 14))
			p.Reflectance = 0.12
			local g = ctx.unlitGui(p, W.face, Vector2.new(320, 180))
			fillFrame(g, BLACK, ColorSequence.new(Color3.fromRGB(26, 30, 40), Color3.fromRGB(8, 8, 10)), 120)
			local sheen = fillFrame(g, WHITE, nil, 60, NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, 0.93),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			}))
			sheen.ZIndex = 2
			local bez = fillFrame(g, Color3.fromRGB(20, 20, 22))
			bez.BackgroundTransparency = 1
			local stroke = Instance.new("UIStroke")
			stroke.Color = Color3.fromRGB(22, 22, 24)
			stroke.Thickness = 6
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = bez
		end,
		plinth = function(W, pr)
			local u = pr.atM + 0.4
			box(W, "Plinth", u - 0.4, 0, 0.6, u + 0.4, 0.5, 1.2, Color3.fromRGB(236, 232, 224))
			box(W, "PlinthTop", u - 0.41, 0.5, 0.59, u + 0.41, 0.52, 1.21, bay.accent, Enum.Material.Metal)
			wheel(W, u, 0.52 + 0.34, 0.8)
		end,
	}
	for _, pr in bay.props do
		local fn = PROP[pr.kind]
		local W = walls[pr.wall]
		if fn and W then
			fn(W, pr)
		end
	end
	shadows = false

	-- Behind the eye (the driver's seat, INSIDE): the wall's colour.
	ctx.slab(f, "FrontWall", Vector3.new(r.leftX, top, r.frontZ - 0.16), Vector3.new(backX1, ceilY, r.frontZ - 0.06), wl.color, wl.material)
end

return GarageBay
