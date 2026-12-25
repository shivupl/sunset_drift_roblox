--!strict
-- The towers Riyadh is known by, each cut to its real shape. Drawn from
-- photographs of the skyline (2026-12-25, "far more realistic and exact
-- while keeping the same whilsical element"): the proportions are measured
-- off them and the lights are the ones the towers really wear at dusk.
--
-- Metres, in the tower's own frame (see Solid): +x is north, the left as
-- seen from the road; the front is -z. Sizes come from
-- WorldConfig.cityscape.landmarks.
local Solid = require(script.Parent.Solid)

type Site = Solid.Site
export type Mark = { kind: string, heightM: number, widthM: number, depthM: number, [string]: any }
export type Palette = { [string]: Color3 }

local Towers = {}

local v3, v2 = Vector3.new, Vector2.new
local NEON = Enum.Material.Neon
local CONCRETE = Enum.Material.Concrete
local METAL = Enum.Material.Metal

local function neon(site: Site, parts: { BasePart }, name: string, color: Color3, clear: number?)
	Solid.put(site, Solid.union(parts), { name = name, color = color, material = NEON, transparency = clear })
end

-- Lit windows, a few of the many: `at` gives a spot on the front.
local function windows(site: Site, rng: Random, count: number, color: Color3, at: () -> Vector3)
	local parts = {}
	for i = 1, count do
		parts[i] = Solid.block(v3(rng:NextNumber(2, 6), 1.7, 1.2), CFrame.new(at()))
	end
	neon(site, parts, "Windows", color, 0.1)
end

local function beacon(site: Site, p: Palette, ...: Vector3)
	for _, at in { ... } do
		Solid.put(site, Solid.ball(2.6, at), { name = "Beacon", color = p.beacon, material = NEON })
	end
end

-- Kingdom Centre: a lens-shaped slab, rounded front and back and cut off
-- square at the ends, its top third opened by a deep parabola under a thin
-- bridge. The rim of the opening is lit blue.
function Towers.kingdom(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.depthM
	local foot, top, half = h * 0.63, h * 0.962, w * 0.4
	local function lens(grow: number): BasePart
		local dd, ww = d + grow, w * 1.08 + grow
		local r = (ww * ww / 4 + dd * dd / 4) / dd
		return Solid.both(Solid.block(v3(w + grow, h, dd), CFrame.new(0, h / 2, 0)), {
			Solid.drum(r, h, v3(0, 0, r - dd / 2)),
			Solid.drum(r, h, v3(0, 0, dd / 2 - r)),
		})
	end
	local function opening(rim: number, depth: number): BasePart
		local points = {}
		local steps = 12
		for i = -steps, steps do
			local t = i / steps
			table.insert(points, v2(t * (half + rim), foot - rim * 1.6 + (top + rim * 0.6 - foot + rim * 1.6) * t * t))
		end
		return Solid.outline(points, depth)
	end
	Solid.put(site, Solid.minus(lens(0), { opening(0, d + 20) }), { name = "Tower", color = p.silver, material = METAL, variant = "HajwalaTower" })
	local rim = Solid.minus(Solid.both(opening(w * 0.045, d + 12), { lens(1.6) }), { opening(-1, d + 20) })
	Solid.put(site, rim, { name = "LedStrip", color = p.blue, material = NEON })
	local r = (w * w * 1.08 ^ 2 / 4 + d * d / 4) / d
	windows(site, rng, 46, p.warm, function()
		local x = rng:NextNumber(-0.46, 0.46) * w
		return v3(x, h * 0.6 * rng:NextNumber(0.1, 1) ^ 1.4, r - d / 2 - math.sqrt(r * r - x * x))
	end)
	beacon(site, p, v3(-w * 0.47, h + 1, 0), v3(w * 0.47, h + 1, 0))
end

-- The Faisaliah: four corner beams bending in to a point, white-banded
-- floors between them, three bright braced storeys, a blind band, the glass
-- ball in its open frame, and a golden lantern to the tip.
function Towers.faisaliah(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w = m.heightM, m.widthM
	-- Width up the tower, as a share of the foot's, read off a photograph.
	local knots = { { 0, 1 }, { 0.16, 0.965 }, { 0.33, 0.9 }, { 0.5, 0.77 }, { 0.64, 0.6 }, { 0.76, 0.4 }, { 0.88, 0.2 }, { 0.985, 0.02 } }
	local function wide(f: number): number
		for i = 2, #knots do
			local a, b = knots[i - 1], knots[i]
			if f <= b[1] then
				return w * (a[2] + (b[2] - a[2]) * (f - a[1]) / (b[1] - a[1]))
			end
		end
		return 0
	end
	local floorsTo, bandTo, ballAt, lanternAt = 0.595, 0.645, 0.705, 0.765
	local braced = { 0.17, 0.375, 0.565 }
	local glass, white, lit, chevrons = {}, {}, {}, {}
	local floors = 34
	local pitch = h * floorsTo / floors
	for i = 0, floors - 1 do
		local y = i * pitch
		local s = wide((y + pitch / 2) / h) * 0.96
		table.insert(glass, Solid.block(v3(s, pitch, s), CFrame.new(0, y + pitch / 2, 0)))
		table.insert(white, Solid.block(v3(s + 1.4, pitch * 0.4, s + 1.4), CFrame.new(0, y + pitch * 0.2, 0)))
	end
	for _, f in braced do
		local y, tall = h * f, pitch * 1.4
		local s = wide(f) * 0.96
		table.insert(lit, Solid.block(v3(s + 2, tall, s + 2), CFrame.new(0, y, 0)))
		for turn = 0, 3 do
			local face = CFrame.Angles(0, turn * math.pi / 2, 0)
			local z = -s / 2 - 1.6
			Solid.stroke({ face * v3(-s / 2, y - tall / 2, z), face * v3(0, y + tall / 2, z), face * v3(s / 2, y - tall / 2, z) }, 1.6, chevrons)
		end
	end
	Solid.put(site, Solid.union(glass), { name = "Tower", color = p.glass })
	Solid.put(site, Solid.union(white), { name = "TowerCut", color = p.white })
	neon(site, lit, "Windows", p.warm, 0.12)
	Solid.put(site, Solid.union(chevrons), { name = "TowerCut", color = p.white })
	local band = wide((floorsTo + bandTo) / 2)
	Solid.put(site, Solid.block(v3(band, h * (bandTo - floorsTo), band), CFrame.new(0, h * (floorsTo + bandTo) / 2, 0)), { name = "Tower", color = p.concrete, material = CONCRETE })
	-- The beams: silver to the lantern, gold above.
	local beams, gold = {}, {}
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local low, high = {}, {}
			for i = 0, 14 do
				local f = lanternAt * i / 14
				table.insert(low, v3(sx * wide(f) / 2, h * f, sz * wide(f) / 2))
			end
			for i = 0, 4 do
				local f = lanternAt + (0.985 - lanternAt) * i / 4
				table.insert(high, v3(sx * wide(f) / 2, h * f, sz * wide(f) / 2))
			end
			Solid.stroke(low, 2.2, beams)
			Solid.stroke(high, 1.7, gold)
		end
	end
	Solid.put(site, Solid.union(beams), { name = "TowerCut", color = p.white })
	-- Platforms and the core inside the lantern, then its solid glowing top.
	for i = 0, 4 do
		local f = lanternAt + 0.026 * i
		table.insert(gold, Solid.block(v3(wide(f), 1.2, wide(f)), CFrame.new(0, h * f, 0)))
	end
	table.insert(gold, Solid.block(v3(4, h * 0.13, 4), CFrame.new(0, h * (lanternAt + 0.065), 0)))
	neon(site, gold, "LedStrip", p.gold)
	local a, b, c = h * 0.88, h * 0.915, h * 0.985
	local belly = wide(0.915) * 0.82
	local function diamond(): BasePart
		return Solid.outline({ v2(-2, a), v2(-belly / 2, b), v2(0, c), v2(belly / 2, b), v2(2, a) }, 40)
	end
	local other = diamond()
	other.CFrame = CFrame.Angles(0, math.pi / 2, 0) * other.CFrame
	neon(site, { Solid.both(diamond(), { other }) }, "Windows", p.gold)
	Solid.put(site, Solid.block(v3(1.2, h * 0.05, 1.2), CFrame.new(0, h * 1.005, 0)), { name = "Mast", color = p.white })
	Solid.put(site, Solid.ball(m.ballM, v3(0, h * ballAt, 0)), { name = "FaisaliahGlobe", color = p.bronze, material = Enum.Material.Glass, transparency = 0 })
	local ring = m.ballM * 0.62
	neon(site, { Solid.block(v3(ring, 1.6, ring), CFrame.new(0, h * bandTo + 1, 0)) }, "Windows", p.gold)
	windows(site, rng, 34, p.warm, function()
		local f = rng:NextNumber(0.04, 0.58)
		local s = wide(f) * 0.96
		return v3(rng:NextNumber(-0.42, 0.42) * s, h * f, -s / 2 - 0.7)
	end)
	beacon(site, p, v3(0, h * 1.035, 0))
end

-- The sail: a straight mast, a bow of blue light, dark glass between them
-- crossed by braces.
function Towers.sail(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.depthM
	-- The bow's x at a share of the height.
	local function bow(f: number): number
		return -w / 2 + w * math.sin((1 - f) * math.pi / 2)
	end
	local points = { v2(-w / 2, 0) }
	for i = 0, 12 do
		table.insert(points, v2(bow(i / 12), h * i / 12))
	end
	Solid.put(site, Solid.outline(points, d), { name = "Tower", color = p.glass, variant = "HajwalaTower", material = METAL })
	local z = -d / 2 - 0.8
	local bright, dots, braces = {}, {}, {}
	for _, inset in { 0, 5 } do
		local line = {}
		for i = 0, 14 do
			local f = i / 14 * (1 - inset * 0.012)
			table.insert(line, v3(bow(f) - inset, h * f, z))
		end
		Solid.stroke(line, 1.7, bright)
	end
	Solid.stroke({ v3(-w / 2, h * 0.42, z), v3(-w / 2, h, z) }, 1.7, bright)
	for i = 1, 24 do
		local f = i / 28
		table.insert(dots, Solid.block(Vector3.one * 2.2, CFrame.new(bow(f) - 10, h * f, z)))
	end
	local rungs = { 0.04, 0.2, 0.36, 0.51, 0.66, 0.79 }
	for i, f in rungs do
		local y, right, left = h * f, -w / 2, bow(f) - 13
		Solid.stroke({ v3(right, y, z), v3(left, y, z) }, 1, braces)
		local next = rungs[i + 1]
		if next then
			local farLeft = bow(next) - 13
			Solid.stroke({ v3(right, y, z), v3(farLeft, h * next, z) }, 1, braces)
			Solid.stroke({ v3(left, y, z), v3(right, h * next, z) }, 1, braces)
		end
	end
	neon(site, bright, "LedStrip", p.cyan)
	neon(site, dots, "LedStrip", p.cyan)
	Solid.put(site, Solid.union(braces), { name = "TowerCut", color = p.white })
	beacon(site, p, v3(-w / 2, h + 1.5, 0))
end

-- Al Anoud: a tower that ends in a quarter circle, twin masts on its tall
-- side and rows of red light in its cap.
function Towers.anoud(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.depthM
	local shoulder = 0.44
	local function edge(f: number): number -- the curve's x at a share of the height
		local up = math.clamp((f - shoulder) / (1 - shoulder), 0, 1)
		return w / 2 - w * math.sqrt(1 - up * up)
	end
	local function shape(from: number, depth: number): BasePart
		local points = { v2(w / 2, h * from), v2(w / 2, h) }
		for i = 0, 10 do
			-- Even steps round the circle, not up it.
			local f = shoulder + (1 - shoulder) * math.cos(i / 10 * math.pi / 2)
			if f > from then
				table.insert(points, v2(edge(f), h * f))
			end
		end
		table.insert(points, v2(edge(from), h * from))
		return Solid.outline(points, depth)
	end
	Solid.put(site, shape(0, d), { name = "Tower", color = p.green, variant = "HajwalaTower", material = METAL })
	Solid.put(site, shape(0.76, d + 1.5), { name = "TowerCut", color = p.concrete, material = CONCRETE })
	local z = -d / 2 - 1.2
	local rows = {}
	for i = 0, 5 do
		local f = 0.78 + i * 0.035
		local from, to = edge(f) + 2, w / 2 - 2
		if to - from > 3 then
			Solid.stroke({ v3(from, h * f, z), v3(to, h * f, z) }, 1, rows)
		end
	end
	neon(site, rows, "LedStrip", p.red)
	local masts = {}
	Solid.stroke({ v3(w / 2 - 2, h * 0.95, -4), v3(w / 2 - 2, h * 1.13, -4) }, 1, masts)
	Solid.stroke({ v3(w / 2 - 2, h * 0.95, 4), v3(w / 2 - 2, h * 1.1, 4) }, 1, masts)
	Solid.put(site, Solid.union(masts), { name = "Mast", color = p.white })
	windows(site, rng, 16, p.warm, function()
		return v3(rng:NextNumber(-0.4, 0.4) * w, rng:NextNumber(0.1, 0.45) * h, -d / 2)
	end)
end

-- One of the Olaya Towers: glass leaning back from a white blade that runs
-- up past the roof to a point. m.side says which of the pair.
function Towers.olaya(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d, s = m.heightM, m.widthM, m.depthM, m.side
	Solid.put(site, Solid.outline({ v2(0, 0), v2(s * w, 0), v2(s * w * 0.76, h * 0.84), v2(0, h * 0.9) }, d), { name = "Tower", color = p.glass, variant = "HajwalaTower", material = METAL })
	Solid.put(site, Solid.outline({ v2(-s * 1.5, 0), v2(s * 5, 0), v2(s * 3.4, h * 0.9), v2(-s * 0.8, h) }, d + 5), { name = "TowerCut", color = p.white })
	local z = -d / 2 - 0.8
	local white = Solid.stroke({ v3(s * w * 0.97, h * 0.03, z), v3(s * 5, h * 0.72, z) }, 1.6)
	Solid.put(site, Solid.union(white), { name = "TowerCut", color = p.white })
	neon(site, Solid.stroke({ v3(-s * 1.4, h * 0.05, z - 2.6), v3(-s * 0.9, h * 0.98, z - 2.6) }, 1.3), "LedStrip", p.cool)
	Solid.put(site, Solid.block(v3(0.9, h * 0.12, 0.9), CFrame.new(s * 2, h * 0.99, 0)), { name = "Mast", color = p.white })
	windows(site, rng, 26, if s > 0 then p.warm else p.cool, function()
		return v3(s * rng:NextNumber(0.2, 0.72) * w, rng:NextNumber(0.05, 0.82) * h, -d / 2)
	end)
end

-- Majdoul: every floor turned a little more than the one below, the two
-- sharp edges drawn in light as they wind round it.
function Towers.majdoul(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.depthM
	local floors = 46
	local pitch = h / floors
	local function turn(f: number): CFrame
		return CFrame.Angles(0, math.rad(m.twistDeg) * (f - 0.3), 0)
	end
	local glass, white, edges = {}, {}, {}
	for i = 0, floors - 1 do
		local y = i * pitch
		local at = CFrame.new(0, y + pitch / 2, 0) * turn((i + 0.5) / floors)
		table.insert(glass, Solid.block(v3(w, pitch, d), at))
		table.insert(white, Solid.block(v3(w + 1.2, pitch * 0.34, d + 1.2), at * CFrame.new(0, -pitch * 0.33, 0)))
	end
	for _, s in { -1, 1 } do
		local line = {}
		for i = 0, 26 do
			local f = i / 26
			table.insert(line, turn(f) * v3(s * (w / 2 + 0.8), 0, s * (d / 2 + 0.8)) + v3(0, h * f * 1.02, 0))
		end
		Solid.stroke(line, 1.8, edges)
	end
	Solid.put(site, Solid.union(glass), { name = "Tower", color = p.steel })
	Solid.put(site, Solid.union(white), { name = "TowerCut", color = p.silver })
	neon(site, edges, "LedStrip", p.warm)
	beacon(site, p, v3(0, h + 3, 0))
end

-- The PIF tower: a crystal, eight faces that swell a little to the middle
-- and draw in to a sliced top.
function Towers.pif(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w = m.heightM, m.widthM
	local waist = 0.42
	local planes = {}
	for k = 0, 7 do
		local a = k * math.pi / 4
		local r = if k % 2 == 0 then w / 2 else w / 2 * 1.16
		local out = v3(math.cos(a), 0, math.sin(a))
		local at = out * r + v3(0, h * waist, 0)
		table.insert(planes, { at = at, out = out - v3(0, 0.12 * r / (h * waist), 0) })
		table.insert(planes, { at = at, out = out + v3(0, 0.26 * r / (h * (1 - waist)), 0) })
	end
	table.insert(planes, { at = v3(0, h * 0.975, 0), out = v3(0.24, 1, 0) })
	Solid.put(site, Solid.carve(v3(w * 1.1, h, w * 1.1), planes), { name = "Tower", color = p.glass, variant = "HajwalaTower", material = METAL })
	-- Half-width of the front face at a share of the height.
	local function reach(f: number): number
		return w / 2 * (if f < waist then 1 - 0.12 * (waist - f) / waist else 1 - 0.26 * (f - waist) / (1 - waist))
	end
	windows(site, rng, 60, p.warm, function()
		local f = rng:NextNumber(0.06, 0.93)
		return v3(rng:NextNumber(-0.42, 0.42) * reach(f), h * f, -reach(f) - 0.2)
	end)
	-- Belts of small white lights at the plant floors.
	local belts = {}
	for _, f in { 0.24, 0.42, 0.6, 0.78, 0.93 } do
		for _, x in { -0.75, -0.42, 0.42, 0.75 } do
			local r = reach(f)
			table.insert(belts, Solid.block(Vector3.one * 2.2, CFrame.new(x * r, h * f, -r * (if math.abs(x) > 0.5 then 0.93 else 1.01))))
		end
	end
	neon(site, belts, "LedStrip", p.cool)
	beacon(site, p, v3(-w * 0.3, h * 1.0, 0), v3(w * 0.2, h * 0.95, 0))
end

-- The pair beside it: two slabs of unequal height with a slot of light
-- between them.
function Towers.pair(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.depthM
	local gap = 2.4
	local each = (w - gap) / 2
	local short = h * 0.87
	for _, s in { -1, 1 } do
		local tall = if s < 0 then h else short
		local body = Solid.outline({ v2(s * gap / 2, 0), v2(s * (gap / 2 + each), 0), v2(s * (gap / 2 + each), tall * (if s < 0 then 1 else 0.96)), v2(s * gap / 2, tall * (if s < 0 then 0.985 else 1)) }, d, -s * 3)
		Solid.put(site, body, { name = "Tower", color = p.steel, variant = "HajwalaTower", material = METAL })
	end
	neon(site, { Solid.block(v3(gap, short * 0.94, d * 0.8), CFrame.new(0, short * 0.47, -2)) }, "LedStrip", p.cool, 0.35)
	windows(site, rng, 34, p.cool, function()
		local s = if rng:NextNumber() < 0.5 then -1 else 1
		return v3(s * rng:NextNumber(0.2, 0.42) * w, rng:NextNumber(0.05, 0.84) * h, -d / 2 - s * 3)
	end)
	beacon(site, p, v3(-w * 0.45, h + 1, 0))
end

-- Any other tower of the financial district: a glass box with a sliced roof
-- and one raked side. m.cut is the slice's share of the height, + falling
-- to the north.
function Towers.cut(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.widthM * 0.8
	local s = math.sign(m.cut)
	local low = h * (1 - math.abs(m.cut))
	local rake = w * (m.rake or 0)
	Solid.put(site, Solid.outline({ v2(-w / 2, 0), v2(w / 2, 0), v2(w / 2 - rake, if s > 0 then low else h), v2(-w / 2, if s > 0 then h else low) }, d), { name = "Tower", color = (p :: any)[m.tone or "glass"], variant = "HajwalaTower", material = METAL })
	windows(site, rng, math.floor(h / 9), if rng:NextNumber() < 0.4 then p.cool else p.warm, function()
		return v3(rng:NextNumber(-0.4, 0.34) * w, rng:NextNumber(0.08, 0.9) * low, -d / 2)
	end)
	if m.led then
		local z = -d / 2 - 0.8
		neon(site, Solid.stroke({ v3(-w / 2, if s > 0 then h else low, z), v3(w / 2 - rake, if s > 0 then low else h, z) }, 1.8), "LedStrip", (p :: any)[m.led])
	end
end

-- Burj Rafal: two round-fronted halves with a groove between them, the roof
-- scooped, two tall masts.
function Towers.rafal(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w = m.heightM, m.widthM
	local r = w * 0.29
	local x = w / 2 - r
	local body = Solid.union({
		Solid.block(v3(x * 2, h, r * 1.5), CFrame.new(0, h / 2, 0)),
		Solid.drum(r, h, v3(-x, 0, 0)),
		Solid.drum(r, h, v3(x, 0, 0)),
	})
	local scoop = w * 0.9
	body = Solid.minus(body, { Solid.log(scoop, w * 2, v3(0, h + scoop - 7, 0)) })
	Solid.put(site, body, { name = "Tower", color = p.steel, variant = "HajwalaTower", material = METAL })
	local masts = {}
	for _, s in { -1, 1 } do
		Solid.stroke({ v3(s * x, h - 10, 0), v3(s * x, h * 1.17, 0) }, 1.3, masts)
	end
	Solid.put(site, Solid.union(masts), { name = "Mast", color = p.white })
	windows(site, rng, 44, p.warm, function()
		local side = if rng:NextNumber() < 0.5 then -1 else 1
		local off = rng:NextNumber(-0.7, 0.7) * r
		return v3(side * x + off, h * rng:NextNumber(0.04, 0.96), -math.sqrt(r * r - off * off))
	end)
	beacon(site, p, v3(-x, h * 1.17, 0), v3(x, h * 1.17, 0))
end

-- The television tower: a pale shaft opening like a flower into its pod,
-- and a red and white mast.
function Towers.tv(site: Site, m: Mark, p: Palette)
	local h = m.heightM
	local pale, red = {}, {}
	table.insert(pale, Solid.drum(4.6, h * 0.6, v3(0, 0, 0)))
	for i, r in { 5.5, 7, 9, 11.5, 13.5 } do
		table.insert(pale, Solid.drum(r, h * 0.022, v3(0, h * (0.578 + 0.022 * i), 0)))
	end
	for i, r in { 11, 8, 5 } do
		table.insert(pale, Solid.drum(r, h * 0.022, v3(0, h * (0.728 + 0.022 * i), 0)))
	end
	for i = 0, 4 do
		table.insert(if i % 2 == 0 then red else pale, Solid.drum(1.3 - i * 0.12, h * 0.037, v3(0, h * (0.815 + 0.037 * i), 0)))
	end
	Solid.put(site, Solid.union(pale), { name = "Shaft", color = p.white, material = CONCRETE })
	Solid.put(site, Solid.union(red), { name = "Mast", color = p.redPaint })
	Solid.put(site, Solid.drum(14.5, h * 0.03, v3(0, h * 0.71, 0)), { name = "Ball", color = p.glass })
	neon(site, { Solid.drum(14.7, 1.4, v3(0, h * 0.708, 0)) }, "LedRing", p.cyan)
	beacon(site, p, v3(0, h, 0))
end

-- A white office block of the kind that lines King Fahd Road: a frame round
-- dark ribbon windows, open at the top.
function Towers.frame(site: Site, m: Mark, p: Palette, rng: Random)
	local h, w, d = m.heightM, m.widthM, m.depthM
	Solid.put(site, Solid.outline({ v2(-w / 2, 0), v2(w / 2, 0), v2(w * 0.53, h), v2(-w * 0.53, h) }, d), { name = "TowerCut", color = p.white, material = CONCRETE })
	local dark = {}
	local rows = 13
	for i = 0, rows - 1 do
		table.insert(dark, Solid.block(v3(w * 0.8, h * 0.032, 1), CFrame.new(0, h * (0.08 + 0.055 * i), -d / 2)))
	end
	table.insert(dark, Solid.block(v3(w * 0.84, h * 0.13, 1), CFrame.new(0, h * 0.89, -d / 2)))
	Solid.put(site, Solid.union(dark), { name = "Tower", color = p.glass })
	windows(site, rng, 9, p.warm, function()
		return v3(rng:NextNumber(-0.34, 0.34) * w, h * (0.08 + 0.055 * rng:NextInteger(0, rows - 1)), -d / 2 - 0.4)
	end)
end

-- A quarter of the low city: flat-roofed houses packed along their lanes,
-- pale and darker, with the orange street lamps and a few lit windows
-- between them. Laid down many times over.
function Towers.quarter(site: Site, m: Mark, p: Palette, rng: Random)
	local w, d = m.widthM, m.depthM
	local walls: { { BasePart } } = { {}, {} }
	local lamps, lit = {}, {}
	local across, deep = 11, 4
	for i = 1, across do
		for j = 1, deep do
			if rng:NextNumber() < 0.86 then
				local x = (i - 0.5) / across * w - w / 2 + rng:NextNumber(-4, 4)
				local z = (j - 0.5) / deep * d - d / 2 + rng:NextNumber(-5, 5)
				local wide, back = w / across * rng:NextNumber(0.6, 1.15), d / deep * rng:NextNumber(0.5, 0.8)
				-- Taller toward the back, so each lane shows over the last.
				local tall = m.heightM * rng:NextNumber(0.34, 0.72) * (0.8 + 0.4 * j / deep)
				if rng:NextNumber() < 0.09 then
					tall = m.heightM * rng:NextNumber(1, 1.5)
				end
				local list = walls[rng:NextInteger(1, 2)]
				table.insert(list, Solid.block(v3(wide, tall, back), CFrame.new(x, tall / 2, z)))
				if rng:NextNumber() < 0.5 then -- the stair head on the roof
					table.insert(list, Solid.block(v3(4, 3, 4), CFrame.new(x + rng:NextNumber(-0.3, 0.3) * wide, tall + 1.5, z)))
				end
				local front = z - back / 2
				if rng:NextNumber() < 0.42 then
					table.insert(lamps, Solid.block(Vector3.one * 1.5, CFrame.new(x + wide / 2 + 1, tall * rng:NextNumber(0.6, 1.05), front - 1.5)))
				end
				if rng:NextNumber() < 0.4 then
					table.insert(lit, Solid.block(v3(rng:NextNumber(1.6, 4), 1.5, 1), CFrame.new(x + rng:NextNumber(-0.3, 0.3) * wide, tall * rng:NextNumber(0.55, 0.9), front)))
				end
			end
		end
	end
	Solid.put(site, Solid.union(walls[1]), { name = "Block", color = p.house, material = CONCRETE })
	Solid.put(site, Solid.union(walls[2]), { name = "Block", color = p.houseDark, material = CONCRETE })
	neon(site, lamps, "Windows", p.lamp)
	neon(site, lit, "Windows", p.warm, 0.1)
end

return Towers
