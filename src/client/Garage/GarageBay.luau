--!strict
-- The dealership as a detailed garage showroom (GarageThemes `showBay`,
-- 2026-12-10). The owner, of the plain built rooms: "these shells look
-- horrible way way way more detail literally like a gta garage showroom for
-- cars top tier 100x better". GTA Online's garages are the bar, so this is
-- built of parts in Roblox's own materials under real lights:
--   floor   the theme's material, a little gloss, tile joints, painted bay lines
--   walls   panelled (reveal lines in a grid) over a wainscot with a steel
--           rail and an LED line under it, a skirting; steel I-beam or clad
--           columns between what stands against them
--   roof    I-beams (or coffers) between LED panels that light the room
--           (SurfaceLights), and wall washers: downlights by each wall that
--           lay scallops of light down it (SpotLights)
--   window  one, cut through its wall: reveal, frame bars, a sheen on the
--           glass, a drawn outside (sky, sand, far skyline, its lights at
--           night), its glow and panes on the floor
--   props   tool chests, a workbench and pegboard of tools, tyre racks, wheels
--           on the wall and on plinths, drums, an extinguisher, a roller
--           shutter, a lounge, a wall screen, cabinets, neon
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
	local LENGTHS: { [string]: number } = { chest = 1.0, drum = 0.6, extinguisher = 0.3, tv = 1.6, plinth = 0.8 }
	for _, pr in bay.props do
		occupy(pr.wall, pr.atM, pr.atM + (pr.lengthM or LENGTHS[pr.kind] or 1))
	end
	local win = bay.window
	if win then
		occupy(win.wall, win.centreM - win.widthM / 2 - 0.1, win.centreM + win.widthM / 2 + 0.1)
	end
	local sh = bay.shutter
	if sh then
		occupy(sh.wall, sh.atM - 0.15, sh.atM + sh.widthM + 0.15)
	end
	local ft = bay.feature
	local mid = -r.leftX
	if ft then
		occupy("back", mid - ft.widthM / 2, mid + ft.widthM / 2)
	end

	-- THE FLOOR.
	local fl = bay.floor
	local floor = ctx.slab(f, "ThemeFloor", Vector3.new(r.leftX, top - 0.02, r.backZ), Vector3.new(backX1, top, r.frontZ), fl.color, fl.material)
	floor.Reflectance = fl.reflectance
	ctx.floor(floor)
	ctx.trim(top, bay.inlay)
	local tile = fl.tileM
	local seam = fl.seam
	if tile and seam then
		local x = r.leftX + tile
		while x < backX1 - 0.05 do
			slab("FloorJoint", Vector3.new(x - 0.006, top, r.backZ), Vector3.new(x + 0.006, top + 0.002, r.frontZ), seam)
			x += tile
		end
		local z = r.backZ + tile
		while z < r.frontZ - 0.05 do
			slab("FloorJoint", Vector3.new(r.leftX, top, z - 0.006), Vector3.new(backX1, top + 0.002, z + 0.006), seam)
			z += tile
		end
	end
	local lines = fl.lines
	if lines then
		local xs: { number } = fl.lineXs or {}
		for _, x in xs do
			slab("BayLine", Vector3.new(x - 0.05, top, r.backZ + 0.5), Vector3.new(x + 0.05, top + 0.003, r.frontZ - 0.4), lines)
			-- A stop bar across the bay's head.
			local s = if x < 0 then -1 else 1
			slab("BayLine", Vector3.new(math.min(x, x + s * 2.0), top, r.backZ + 0.5), Vector3.new(math.max(x, x + s * 2.0), top + 0.003, r.backZ + 0.6), lines)
		end
	end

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
		if opening and sill < wh + 0.05 then
			solid(lower)
		else
			lower(0, W.len)
		end

		-- The columns: black steel I-beams, or clad, between what stands there.
		local cl = bay.columns
		local c = cl.everyM
		while c < W.len - 0.4 do
			if clearOf(key, c, 0.3) then
				if cl.clad then
					box(W, "Column", c - 0.22, 0, 0, c + 0.22, tall, 0.3, cl.color, cl.material)
					box(W, "ColumnTrim", c - 0.23, wh, 0, c + 0.23, wh + 0.05, 0.31, ws.rail, Enum.Material.Metal)
				else
					box(W, "Column", c - 0.12, 0, 0, c + 0.12, tall, 0.02, cl.color, cl.material)
					box(W, "Column", c - 0.0125, 0, 0.02, c + 0.0125, tall, 0.26, cl.color, cl.material)
					box(W, "Column", c - 0.12, 0, 0.26, c + 0.12, tall, 0.285, cl.color, cl.material)
					box(W, "ColumnFoot", c - 0.16, 0, 0, c + 0.16, 0.02, 0.33, cl.color:Lerp(BLACK, 0.3), cl.material)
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
	for _, z in between(lt.rowsZ, r.backZ + 0.3, r.frontZ - 0.3) do
		slab("RoofBeam", Vector3.new(r.leftX, ceilY - 0.36, z - 0.016), Vector3.new(backX1, ceilY, z + 0.016), cg.beam, Enum.Material.Metal)
		slab("RoofBeam", Vector3.new(r.leftX, ceilY - 0.38, z - 0.09), Vector3.new(backX1, ceilY - 0.36, z + 0.09), cg.beam, Enum.Material.Metal)
	end
	if cg.coffered then
		for _, x in between(lt.colsX, r.leftX + 0.3, backX1 - 0.3) do
			slab("RoofBeam", Vector3.new(x - 0.09, ceilY - 0.38, r.backZ), Vector3.new(x + 0.09, ceilY, r.frontZ), cg.beam)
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

	-- THE FEATURE behind the car: a dark panel with neon speed stripes and a
	-- neon outline, its glow on the wall and floor.
	local back = walls.back
	if ft then
		local u0, u1 = mid - ft.widthM / 2, mid + ft.widthM / 2
		local y0, y1 = 0.7, 0.7 + ft.heightM
		local p = box(back, "FeaturePanel", u0, y0, 0, u1, y1, 0.05, ft.color2)
		p.Reflectance = 0.06
		local function neon(a: number, b: number, ya: number, yb: number)
			box(back, "FeatureNeon", a, ya, 0.05, b, yb, 0.07, ft.color, Enum.Material.Neon)
		end
		local e = 0.025
		neon(u0, u1, y1 - e, y1)
		neon(u0, u1, y0, y0 + e)
		neon(u0, u0 + e, y0, y1)
		neon(u1 - e, u1, y0, y1)
		local w = u1 - u0
		local h = y1 - y0
		for i, share in { 0.85, 0.62, 0.4 } do
			local yy = y0 + h * (0.3 + 0.17 * (i - 1))
			neon(u1 - 0.25 - w * share, u1 - 0.25, yy, yy + 0.06)
		end
		local holder = ctx.part(f, "FeatureGlow", Vector3.new(0.05, 0.05, 0.05), CFrame.new(at(back, mid, (y0 + y1) / 2, 0.8)), ft.color)
		holder.Transparency = 1
		local pl = Instance.new("PointLight")
		pl.Range = 6
		pl.Brightness = 1.2
		pl.Color = ft.color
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
		local og = ctx.unlitGui(outside, W.face, Vector2.new(1024, 512))
		local hz = (y1 - win.horizonM) / (y1 - y0)
		local sky = fillFrame(og, win.sky.top, ColorSequence.new(win.sky.top, win.sky.horizon))
		sky.Size = UDim2.fromScale(1, hz)
		local sand = fillFrame(og, win.ground.far, ColorSequence.new(win.ground.far, win.ground.near))
		sand.Position = UDim2.fromScale(0, hz)
		sand.Size = UDim2.fromScale(1, 1 - hz)
		local rng = Random.new(11)
		local x = 0.06
		while x < 0.94 do
			local bw = rng:NextNumber(0.012, 0.04)
			local bh = rng:NextNumber(0.015, if bay.cityLights then 0.12 else 0.05)
			local b = fillFrame(og, win.skyline)
			b.AnchorPoint = Vector2.new(0, 1)
			b.Position = UDim2.fromScale(x, hz)
			b.Size = UDim2.fromScale(bw, bh)
			local lit = bay.cityLights
			if lit then
				-- Its lit windows: a few warm dots in rows.
				for row = 1, math.floor(bh / 0.014) do
					for col = 1, 3 do
						if rng:NextNumber() < 0.45 then
							local d = fillFrame(b, lit)
							d.Position = UDim2.fromScale(0.12 + (col - 1) * 0.3, 1 - row * 0.014 / bh)
							d.Size = UDim2.fromScale(0.16, 0.006 / bh)
						end
					end
				end
			end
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

	-- THE SHUTTER: a roller door of ribbed slats in steel guides under its
	-- box, the floor marked in front of it.
	if sh then
		local W = walls[sh.wall]
		local a, b = sh.atM, sh.atM + sh.widthM
		box(W, "ShutterGuide", a - 0.12, 0, 0, a, sh.heightM, 0.12, CHROME:Lerp(BLACK, 0.4), Enum.Material.Metal)
		box(W, "ShutterGuide", b, 0, 0, b + 0.12, sh.heightM, 0.12, CHROME:Lerp(BLACK, 0.4), Enum.Material.Metal)
		box(W, "ShutterBox", a - 0.14, sh.heightM, 0, b + 0.14, sh.heightM + 0.42, 0.38, sh.color:Lerp(BLACK, 0.25), Enum.Material.Metal)
		local yy = 0.12
		local i = 0
		while yy < sh.heightM - 0.02 do
			local tone = if i % 2 == 0 then sh.color else sh.color:Lerp(BLACK, 0.12)
			box(W, "ShutterSlat", a, yy, 0.02, b, math.min(yy + 0.085, sh.heightM), 0.065, tone, Enum.Material.Metal)
			yy += 0.095
			i += 1
		end
		box(W, "ShutterRail", a, 0, 0.015, b, 0.12, 0.08, sh.color:Lerp(BLACK, 0.5), Enum.Material.Metal)
		local zone = fl.lines
		if zone then
			box(W, "BayLine", a - 0.1, 0, 0.3, b + 0.1, 0.003, 0.4, zone)
			box(W, "BayLine", a - 0.1, 0, 2.3, b + 0.1, 0.003, 2.4, zone)
			box(W, "BayLine", a - 0.1, 0, 0.3, a, 0.003, 2.4, zone)
			box(W, "BayLine", b, 0, 0.3, b + 0.1, 0.003, 2.4, zone)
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
		chest = function(W, pr)
			local u = pr.atM
			local col = pr.color or Color3.fromRGB(176, 28, 30)
			local body = box(W, "ToolChest", u, 0.12, 0.05, u + 1.0, 1.02, 0.6, col)
			body.Reflectance = 0.08
			local function drawers(y0: number, y1: number, n: number, o: number, u0: number, u1: number)
				local h = (y1 - y0) / n
				for k = 0, n - 1 do
					local yb = y0 + h * k
					box(W, "DrawerLine", u0 + 0.02, yb, o, u1 - 0.02, yb + 0.008, o + 0.004, col:Lerp(BLACK, 0.6))
					box(W, "DrawerHandle", u0 + 0.18, yb + h * 0.62, o, u1 - 0.18, yb + h * 0.62 + 0.018, o + 0.025, CHROME, Enum.Material.Metal)
				end
			end
			drawers(0.14, 1.0, 6, 0.6, u, u + 1.0)
			box(W, "ChestTop", u, 1.02, 0.05, u + 1.0, 1.035, 0.6, Color3.fromRGB(28, 28, 30))
			local hutch = box(W, "ToolChest", u + 0.05, 1.035, 0.05, u + 0.95, 1.43, 0.46, col)
			hutch.Reflectance = 0.08
			drawers(1.05, 1.41, 3, 0.46, u + 0.05, u + 0.95)
			for _, cu in { u + 0.1, u + 0.9 } do
				for _, co in { 0.14, 0.52 } do
					cyl(W, "Caster", cu, 0.055, co, 0.1, 0.04, "along", Color3.fromRGB(20, 20, 22))
				end
			end
			box(W, "ChestSide", u - 0.004, 0.14, 0.08, u, 1.0, 0.57, CHROME:Lerp(BLACK, 0.3), Enum.Material.Metal)
		end,
		bench = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 2
			local steel = Color3.fromRGB(46, 47, 50)
			box(W, "BenchTop", u, 0.88, 0, u + L, 0.94, 0.7, Color3.fromRGB(150, 102, 62), Enum.Material.Wood)
			for _, lu in { u + 0.05, u + L - 0.1 } do
				for _, lo in { 0.05, 0.6 } do
					box(W, "BenchLeg", lu, 0, lo, lu + 0.05, 0.88, lo + 0.05, steel, Enum.Material.Metal)
				end
			end
			box(W, "BenchShelf", u + 0.05, 0.18, 0.05, u + L - 0.05, 0.21, 0.65, steel, Enum.Material.Metal)
			box(W, "BenchDrawers", u + L - 0.7, 0.42, 0.06, u + L - 0.08, 0.86, 0.66, Color3.fromRGB(176, 28, 30)).Reflectance = 0.06
			box(W, "DrawerHandle", u + L - 0.6, 0.62, 0.66, u + L - 0.18, 0.635, 0.68, CHROME, Enum.Material.Metal)
			box(W, "Pegboard", u, 1.05, 0, u + L, 2.1, 0.02, Color3.fromRGB(58, 60, 64), Enum.Material.Metal)
			local rng = Random.new(5)
			local tu = u + 0.12
			while tu < u + L - 0.12 do
				local kind = rng:NextInteger(1, 3)
				if kind == 1 then
					local h = rng:NextNumber(0.16, 0.3)
					box(W, "Tool", tu, 1.8 - h, 0.02, tu + 0.022, 1.8, 0.032, CHROME, Enum.Material.Metal)
					box(W, "Tool", tu - 0.015, 1.8 - 0.03, 0.02, tu + 0.037, 1.8, 0.034, CHROME, Enum.Material.Metal)
				elseif kind == 2 then
					box(W, "Tool", tu, 1.48, 0.02, tu + 0.026, 1.78, 0.034, Color3.fromRGB(150, 102, 62), Enum.Material.Wood)
					box(W, "Tool", tu - 0.04, 1.75, 0.02, tu + 0.066, 1.79, 0.04, Color3.fromRGB(40, 40, 44), Enum.Material.Metal)
				else
					box(W, "Tool", tu, 1.62, 0.02, tu + 0.03, 1.72, 0.04, if rng:NextNumber() < 0.5 then Color3.fromRGB(200, 40, 36) else Color3.fromRGB(230, 180, 30))
					box(W, "Tool", tu + 0.01, 1.52, 0.02, tu + 0.02, 1.62, 0.03, CHROME, Enum.Material.Metal)
				end
				tu += rng:NextNumber(0.09, 0.15)
			end
			box(W, "PegShelf", u, 2.12, 0, u + L, 2.15, 0.26, steel, Enum.Material.Metal)
			box(W, "PegLed", u + 0.05, 2.105, 0.18, u + L - 0.05, 2.12, 0.22, Color3.fromRGB(255, 246, 232), Enum.Material.Neon)
			local bu = u + 0.08
			for k = 1, math.floor((L - 0.16) / 0.2) do
				local cols = { Color3.fromRGB(40, 90, 170), Color3.fromRGB(200, 40, 36), Color3.fromRGB(230, 180, 30) }
				box(W, "PartsBin", bu, 2.15, 0.04, bu + 0.17, 2.27, 0.24, cols[k % 3 + 1])
				bu += 0.2
			end
			box(W, "BenchBox", u + 0.2, 0.94, 0.15, u + 0.72, 1.14, 0.45, Color3.fromRGB(176, 28, 30)).Reflectance = 0.06
		end,
		tyres = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 2
			local steel = Color3.fromRGB(40, 41, 44)
			for _, pu in { u, u + L - 0.04 } do
				box(W, "RackPost", pu, 0, 0.05, pu + 0.04, 1.95, 0.09, steel, Enum.Material.Metal)
				box(W, "RackPost", pu, 0, 0.56, pu + 0.04, 1.95, 0.6, steel, Enum.Material.Metal)
			end
			for _, sy in { 0.12, 1.0 } do
				box(W, "RackRail", u, sy - 0.04, 0.05, u + L, sy, 0.09, steel, Enum.Material.Metal)
				box(W, "RackRail", u, sy - 0.04, 0.56, u + L, sy, 0.6, steel, Enum.Material.Metal)
				local n = math.floor((L - 0.1) / 0.25)
				local lead = (L - n * 0.25) / 2
				for k = 0, n - 1 do
					local cu = u + lead + 0.125 + k * 0.25
					cyl(W, "Tyre", cu, sy + 0.32, 0.33, 0.64, 0.22, "along", Color3.fromRGB(28, 28, 30))
					cyl(W, "TyreWall", cu, sy + 0.32, 0.33, 0.44, 0.224, "along", Color3.fromRGB(16, 16, 18))
				end
			end
		end,
		wheels = function(W, pr)
			local u = pr.atM + (pr.lengthM or 0.9) / 2
			for _, y in { 1.15, 1.95 } do
				cyl(W, "WheelPeg", u, y, 0.03, 0.05, 0.06, "out", Color3.fromRGB(30, 30, 32), Enum.Material.Metal)
				wheel(W, u, y, 0.17)
			end
		end,
		drum = function(W, pr)
			local u = pr.atM + 0.3
			local col = pr.color or Color3.fromRGB(40, 70, 140)
			cyl(W, "Drum", u, 0.44, 0.34, 0.58, 0.88, "up", col, Enum.Material.Metal)
			for _, y in { 0.3, 0.6 } do
				cyl(W, "DrumRib", u, y, 0.34, 0.6, 0.03, "up", col:Lerp(BLACK, 0.25), Enum.Material.Metal)
			end
			cyl(W, "DrumLid", u, 0.885, 0.34, 0.56, 0.01, "up", col:Lerp(BLACK, 0.4), Enum.Material.Metal)
		end,
		extinguisher = function(W, pr)
			local u = pr.atM + 0.15
			box(W, "Bracket", u - 0.05, 0.75, 0, u + 0.05, 1.2, 0.03, Color3.fromRGB(30, 30, 32), Enum.Material.Metal)
			cyl(W, "Extinguisher", u, 0.95, 0.11, 0.15, 0.5, "up", Color3.fromRGB(190, 24, 24), Enum.Material.Metal)
			cyl(W, "ExtinguisherTop", u, 1.24, 0.11, 0.06, 0.08, "up", Color3.fromRGB(24, 24, 26), Enum.Material.Metal)
			box(W, "Sign", u - 0.12, 1.45, 0, u + 0.12, 1.69, 0.01, Color3.fromRGB(190, 24, 24))
		end,
		sofa = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 2.4
			local col = pr.color or Color3.fromRGB(58, 40, 30)
			local mat = Enum.Material.Leather
			box(W, "Rug", u - 0.4, 0, 0.1, u + L + 0.4, 0.008, 2.6, Color3.fromRGB(84, 78, 72), Enum.Material.Fabric)
			box(W, "Sofa", u, 0.1, 0.12, u + L, 0.4, 0.95, col, mat)
			box(W, "Sofa", u, 0.4, 0.12, u + L, 0.86, 0.34, col, mat)
			box(W, "Sofa", u, 0.4, 0.12, u + 0.18, 0.64, 0.95, col, mat)
			box(W, "Sofa", u + L - 0.18, 0.4, 0.12, u + L, 0.64, 0.95, col, mat)
			local n = 3
			local w = (L - 0.36) / n
			for k = 0, n - 1 do
				local a = u + 0.18 + w * k
				box(W, "Cushion", a + 0.01, 0.4, 0.34, a + w - 0.01, 0.53, 0.94, col:Lerp(WHITE, 0.05), mat)
				box(W, "Cushion", a + 0.01, 0.53, 0.34, a + w - 0.01, 0.82, 0.48, col:Lerp(WHITE, 0.05), mat)
			end
			for _, lu in { u + 0.05, u + L - 0.1 } do
				box(W, "SofaLeg", lu, 0, 0.18, lu + 0.05, 0.1, 0.23, CHROME, Enum.Material.Metal)
				box(W, "SofaLeg", lu, 0, 0.84, lu + 0.05, 0.1, 0.89, CHROME, Enum.Material.Metal)
			end
			box(W, "Table", u + 0.6, 0.38, 1.4, u + L - 0.6, 0.42, 2.0, Color3.fromRGB(20, 20, 22)).Reflectance = 0.2
			box(W, "TableBase", u + 0.75, 0.008, 1.55, u + L - 0.75, 0.38, 1.85, Color3.fromRGB(150, 102, 62), Enum.Material.Wood)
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
		cabinet = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 2
			local col = pr.color or Color3.fromRGB(20, 20, 22)
			box(W, "CabinetBase", u + 0.04, 0, 0.04, u + L - 0.04, 0.1, 0.44, BLACK)
			box(W, "Cabinet", u, 0.1, 0.02, u + L, 0.76, 0.5, col).Reflectance = 0.1
			box(W, "CabinetTop", u - 0.01, 0.76, 0.02, u + L + 0.01, 0.79, 0.52, col:Lerp(WHITE, 0.12))
			local d = L / math.max(1, math.floor(L / 0.6))
			local s = u + d
			while s < u + L - 0.05 do
				box(W, "CabinetJoint", s - 0.004, 0.12, 0.5, s + 0.004, 0.74, 0.505, col:Lerp(BLACK, 0.6))
				s += d
			end
			box(W, "CabinetLed", u + 0.06, 0.02, 0.43, u + L - 0.06, 0.03, 0.45, bay.accent, Enum.Material.Neon)
		end,
		neonbar = function(W, pr)
			local u, L = pr.atM, pr.lengthM or 3
			box(W, "NeonBar", u, 2.6, 0.01, u + L, 2.64, 0.04, bay.accent, Enum.Material.Neon)
			box(W, "NeonBar", u + L * 0.25, 2.74, 0.01, u + L, 2.78, 0.04, bay.accent, Enum.Material.Neon)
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
