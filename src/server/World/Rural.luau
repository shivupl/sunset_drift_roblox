--!strict
-- The old road: what stands along the 2.9 km behind the start line, away
-- from the city (WorldConfig.rural; the owner, 2026-12-31: "have the trees
-- and stuff become more sparse as you go. and it becomes more rural with
-- shitty huts and houses").
--
-- The asphalt itself is RoadNetwork's, the thinning lamps Lighting's and the
-- few signs Signage's. This module plants what little grows out there, runs
-- the wooden electricity poles, builds the huts and ends the road.
--
-- Everything is parts: a hut wants to be patched from odd sheets and blocks,
-- no two the same, and the store's shacks are one mesh each. A building is
-- hollow, with real doorways and windows, so there is an inside to look into.
-- Walls and roofs collide and throw a shadow, small things do neither. Each
-- place is one Model, so it streams in whole.
local CollectionService = game:GetService("CollectionService")
local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)
local RoadNetwork = require(script.Parent.RoadNetwork)
local AssetRegistry = require(script.Parent.AssetRegistry)
local WorldLighting = require(script.Parent.Lighting)
local Relief = require(script.Parent.Relief)
local Scatter = require(script.Parent.Scatter)

type Config = WorldConfig.Config
type Context = RoadNetwork.Context
type Path = RoadNetwork.Path
type Thing = WorldConfig.RuralThing

local Rural = {}

local rgb = Color3.fromRGB
local M = Enum.Material

-- Sandstone renders pink unless it is dark, and light Metal as chrome.
local MUD = rgb(150, 112, 78)
local MUD_DAMP = rgb(118, 86, 60)
local BLOCK = rgb(140, 134, 124)
local CONCRETE = rgb(164, 156, 142)
local TIMBER = rgb(104, 78, 54)
local HOLE = rgb(34, 26, 20)
local RUST = rgb(118, 74, 48)
local STEEL = rgb(72, 70, 68)
-- Warm, or CorrodedMetal's own texture goes blue between the rust.
local SHEETS = { rgb(126, 92, 66), rgb(124, 108, 88), rgb(142, 112, 80), rgb(112, 100, 80), rgb(114, 70, 48) }
-- Every third sheet is a newer one, still painted.
local PAINTED = { rgb(116, 112, 98), rgb(92, 104, 96), rgb(136, 120, 92) }
-- A lived-in house: the wall, the painted band along its foot, the door.
local TONES = {
	{ wall = rgb(206, 186, 152), foot = rgb(98, 132, 132), door = rgb(52, 94, 104) },
	{ wall = rgb(198, 172, 140), foot = rgb(140, 84, 62), door = rgb(74, 98, 70) },
	{ wall = rgb(182, 180, 160), foot = rgb(120, 126, 96), door = rgb(112, 66, 48) },
}
local CLOTHS = { rgb(186, 176, 158), rgb(112, 48, 44), rgb(66, 82, 106), rgb(168, 130, 74) }

type Opening = { at: number, width: number, sill: number, top: number }

-- What every builder gets: metre-sized parts in the frame of the thing being
-- built (x along its front, y up, -z toward the road).
type Kit = {
	rng: Random,
	parent: Instance,
	part: (cf: CFrame, x: number, y: number, z: number, size: Vector3, color: Color3, material: Enum.Material, solid: boolean?) -> Part,
	roller: (cf: CFrame, lengthM: number, diameterM: number, color: Color3, material: Enum.Material) -> Part,
	wall: (cf: CFrame, lengthM: number, heightM: number, thickM: number, color: Color3, material: Enum.Material, openings: { Opening }?) -> (),
	prop: (key: string, cf: CFrame, scale: number, shadow: boolean) -> Model?,
	at: (cf: CFrame, x: number, y: number, z: number) -> CFrame, -- metres, as a CFrame
	vary: (color: Color3, amount: number) -> Color3,
}

local function kit(cfg: Config, ctx: Context, parent: Instance, rng: Random): Kit
	local s = ctx.s
	local k = {} :: any
	k.rng = rng
	k.parent = parent
	function k.at(cf: CFrame, x: number, y: number, z: number): CFrame
		return cf * CFrame.new(s(x), s(y), s(z))
	end
	function k.vary(color: Color3, amount: number): Color3
		local t = rng:NextNumber(-amount, amount)
		return color:Lerp(if t < 0 then Color3.new(0, 0, 0) else Color3.new(1, 1, 1), math.abs(t))
	end
	function k.part(cf: CFrame, x: number, y: number, z: number, size: Vector3, color: Color3, material: Enum.Material, solid: boolean?): Part
		return Build.part({
			name = "Rural",
			size = size / ctx.mps,
			cframe = k.at(cf, x, y, z),
			color = color,
			material = material,
			parent = parent,
			collide = solid,
			castShadow = solid,
		})
	end
	function k.roller(cf: CFrame, lengthM: number, diameterM: number, color: Color3, material: Enum.Material): Part
		local p = Build.part({ name = "Rural", size = Vector3.new(s(lengthM), s(diameterM), s(diameterM)), cframe = cf, color = color, material = material, parent = parent })
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	-- A wall along x, its foot at y 0 and its middle at cf, in pieces round its
	-- openings (`at`: metres from its middle). They must not overlap.
	function k.wall(cf: CFrame, lengthM: number, heightM: number, thickM: number, color: Color3, material: Enum.Material, openings: { Opening }?)
		local list: { Opening } = {}
		for _, o in openings or {} :: { Opening } do
			table.insert(list, o)
		end
		table.sort(list, function(a: Opening, b: Opening)
			return a.at < b.at
		end)
		local x = -lengthM / 2
		local function piece(x0: number, x1: number, y0: number, y1: number)
			if x1 - x0 > 0.02 and y1 - y0 > 0.02 then
				k.part(cf, (x0 + x1) / 2, (y0 + y1) / 2, 0, Vector3.new(x1 - x0, y1 - y0, thickM), color, material, true)
			end
		end
		for _, o in list do
			local x0, x1 = o.at - o.width / 2, o.at + o.width / 2
			piece(x, x0, 0, heightM)
			piece(x0, x1, 0, o.sill)
			piece(x0, x1, o.top, heightM)
			x = x1
		end
		piece(x, lengthM / 2, 0, heightM)
	end
	function k.prop(key: string, cf: CFrame, scale: number, shadow: boolean): Model?
		return AssetRegistry.place(key, cf, scale, ctx.mps, parent, shadow)
	end
	return k
end

local function turned(cf: CFrame, deg: number): CFrame
	return cf * CFrame.Angles(0, math.rad(deg), 0)
end

-- Four walls round a w x d room: front (-z), back, and the two sides.
local function room(k: Kit, cf: CFrame, w: number, d: number, h: number, thick: number, color: Color3, material: Enum.Material, front: { Opening }, side: { Opening }, back: { Opening }?)
	k.wall(k.at(cf, 0, 0, -d / 2 + thick / 2), w, h, thick, color, material, front)
	k.wall(k.at(cf, 0, 0, d / 2 - thick / 2), w, h, thick, color, material, back)
	local inner = d - thick * 2
	k.wall(turned(k.at(cf, w / 2 - thick / 2, 0, 0), 90), inner, h, thick, color, material, side)
	k.wall(turned(k.at(cf, -w / 2 + thick / 2, 0, 0), 90), inner, h, thick, color, material)
end

-- The bulb over a door: it glows, and at night takes one of the pooled lights
-- when the LIGHT slider hands them out, as the highway's lamps do.
local function bulb(k: Kit, cf: CFrame, x: number, y: number, z: number)
	k.part(cf, x, y + 0.1, z, Vector3.new(0.05, 0.12, 0.05), STEEL, M.Metal)
	local lamp = k.part(cf, x, y, z, Vector3.new(0.14, 0.12, 0.14), rgb(255, 214, 150), M.Neon)
	CollectionService:AddTag(lamp, WorldLighting.NIGHT_LAMP_TAG)
end

local function tyre(k: Kit, cf: CFrame, x: number, y: number, z: number, flat: boolean)
	local base = k.at(cf, x, y, z) * CFrame.Angles(0, k.rng:NextNumber(0, 6), 0)
	if flat then
		base *= CFrame.Angles(0, 0, math.pi / 2)
		base = k.at(base, 0, -0.35, 0)
	end
	k.prop("wheel", base, 1.25, false)
end

local function rubble(k: Kit, cf: CFrame, x: number, z: number, spread: number, count: number, color: Color3, material: Enum.Material)
	for _ = 1, count do
		local size = k.rng:NextNumber(0.18, 0.5)
		local p = k.part(cf, x + k.rng:NextNumber(-spread, spread), size * 0.28, z + k.rng:NextNumber(-spread, spread), Vector3.new(size * 1.4, size * 0.8, size), k.vary(color, 0.1), material)
		p.CFrame *= CFrame.Angles(k.rng:NextNumber(-0.4, 0.4), k.rng:NextNumber(0, 6), k.rng:NextNumber(-0.4, 0.4))
	end
end

local builders: { [string]: (k: Kit, cf: CFrame, thing: Thing) -> () } = {}

-- The old kind: thick mud walls, a row of small vents, palm-trunk beam ends
-- out of the front, a parapet worn uneven. `fallen`: the right half is down.
function builders.mud(k, cf, thing)
	local rng = k.rng
	local w, d, h, thick = rng:NextNumber(8.4, 10), rng:NextNumber(6, 7), 3.1, 0.46
	local mud = k.vary(MUD, 0.07)
	local fallen = thing.fallen == true
	local door: Opening = { at = -w * 0.18, width = 1.15, sill = 0, top = 2.05 }
	if fallen then
		-- The left room still stands; the walls step down from it to nothing.
		local half = w * 0.52
		local left = k.at(cf, -(w - half) / 2, 0, 0)
		room(k, left, half, d, h, thick, mud, M.Sandstone, { { at = 0.3, width = 1.15, sill = 0, top = 2.05 } }, {})
		for _, z in { -d / 2 + thick / 2, d / 2 - thick / 2 } do
			local x, top = -w / 2 + half, h * rng:NextNumber(0.66, 0.84)
			while x < w / 2 - 0.2 and top > 0.35 do
				local len = math.min(rng:NextNumber(0.8, 1.5), w / 2 - x)
				k.part(cf, x + len / 2, top / 2, z, Vector3.new(len, top, thick), k.vary(mud, 0.04), M.Sandstone, true)
				x += len
				top *= rng:NextNumber(0.5, 0.85)
			end
		end
		rubble(k, cf, w * 0.24, 0, 1.8, 11, mud, M.Sandstone)
		-- What is left of that roof.
		for i = 1, 4 do
			local beam = k.roller(k.at(cf, w * 0.08 + i * 0.7, 1, rng:NextNumber(-0.6, 0.6)) * CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), rng:NextNumber(-0.65, -0.4)), rng:NextNumber(2.6, 3.6), 0.17, TIMBER, M.Wood)
			beam.CastShadow = true
		end
		w = half
		cf = left
		door.at = 0.3
	else
		room(k, cf, w, d, h, thick, mud, M.Sandstone, { door, { at = w * 0.2, width = 0.6, sill = 1.35, top = 2.05 }, { at = w * 0.36, width = 0.6, sill = 1.35, top = 2.05 } }, { { at = 0, width = 0.6, sill = 1.5, top = 2.1 } })
	end
	k.part(cf, 0, h - 0.12, 0, Vector3.new(w - thick * 2, 0.24, d - thick * 2), k.vary(MUD_DAMP, 0.05), M.Sandstone, true)
	-- The parapet, a length at a time, no two the same height.
	for _, z in { -d / 2 + thick / 2, d / 2 - thick / 2 } do
		local x = -w / 2
		while x < w / 2 - 0.05 do
			local len = math.min(rng:NextNumber(1, 2.2), w / 2 - x)
			local high = rng:NextNumber(0.16, 0.62)
			k.part(cf, x + len / 2, h + high / 2, z, Vector3.new(len, high, thick * 0.9), k.vary(mud, 0.04), M.Sandstone)
			x += len
		end
	end
	for _, x in { -w / 2 + thick / 2, w / 2 - thick / 2 } do
		k.part(cf, x, h + 0.2, 0, Vector3.new(thick * 0.9, 0.4, d - thick * 2), mud, M.Sandstone)
	end
	-- Damp has darkened the foot of the wall either side of the door.
	for _, e in { { -w / 2, door.at - door.width / 2 }, { door.at + door.width / 2, w / 2 } } do
		k.part(cf, (e[1] + e[2]) / 2, 0.22, -d / 2 - 0.015, Vector3.new(e[2] - e[1], 0.44, 0.04), MUD_DAMP, M.Sandstone)
	end
	local n = math.floor(w / 1.1)
	for i = 1, n do
		local x = -w / 2 + w * (i - 0.5) / n
		k.roller(turned(k.at(cf, x, h - 0.32, -d / 2 - 0.2), 90), rng:NextNumber(0.4, 0.75), 0.15, TIMBER, M.Wood)
		if i % 2 == 0 then
			k.part(cf, x, h - 0.72, -d / 2 - 0.005, Vector3.new(0.17, 0.24, 0.03), HOLE, M.SmoothPlastic)
		end
	end
	-- A plank door hanging open, and its lintel.
	local leaf = turned(k.at(cf, door.at - door.width / 2, 0, -d / 2), rng:NextNumber(48, 85))
	k.part(leaf, door.width / 2, 0.98, 0, Vector3.new(door.width - 0.08, 1.94, 0.07), k.vary(TIMBER, 0.12), M.WoodPlanks)
	k.part(cf, door.at, 2.12, -d / 2 - 0.02, Vector3.new(door.width + 0.5, 0.16, 0.1), TIMBER, M.Wood)
end

-- Somebody began it in grey block and ran out of money: a frame, half its
-- walls, bars standing out of the roof. `upstairs`: they got a bit further.
function builders.blocks(k, cf, thing)
	local rng = k.rng
	local w, d, h, thick = 9.6, 7.6, 3.2, 0.2
	local block, frame = k.vary(BLOCK, 0.06), k.vary(CONCRETE, 0.06)
	local bay = w / 2
	k.part(cf, 0, 0.06, 0, Vector3.new(w + 0.8, 0.2, d + 0.8), frame, M.Concrete, true)
	k.part(cf, 0, h + 0.13, 0, Vector3.new(w + 0.5, 0.26, d + 0.5), frame, M.Concrete, true)
	local tops = if thing.upstairs then h + 0.26 else h + 0.26
	for _, x in { -w / 2, 0, w / 2 } do
		for _, z in { -d / 2, d / 2 } do
			k.part(cf, x, h / 2, z, Vector3.new(0.32, h, 0.32), frame, M.Concrete, true)
			local high = if thing.upstairs and x <= 0 then 2.7 else rng:NextNumber(0.35, 0.9)
			k.part(cf, x, tops + high / 2, z, Vector3.new(0.3, high, 0.3), frame, M.Concrete)
			for _, o in { { -0.09, -0.09 }, { 0.09, -0.09 }, { 0.09, 0.09 } } do
				local bar = rng:NextNumber(0.5, 1.1)
				local r = k.part(cf, x + o[1], tops + high + bar / 2, z + o[2], Vector3.new(0.035, bar, 0.035), RUST, M.CorrodedMetal)
				r.CFrame *= CFrame.Angles(rng:NextNumber(-0.14, 0.14), 0, rng:NextNumber(-0.14, 0.14))
			end
		end
	end
	-- Infill: the left front bay with a window, the right one a low start.
	k.wall(k.at(cf, -bay / 2, 0, -d / 2), bay - 0.32, h, thick, block, M.Concrete, { { at = 0, width = 1.4, sill = 1, top = 2.2 } })
	k.wall(k.at(cf, bay / 2, 0, -d / 2), bay - 0.32, h, thick, block, M.Concrete, { { at = -0.5, width = 1.7, sill = 0, top = h } })
	k.wall(k.at(cf, -bay / 2, 0, d / 2), bay - 0.32, h, thick, block, M.Concrete)
	k.wall(k.at(cf, bay / 2, 0, d / 2), bay - 0.32, rng:NextNumber(1.1, 1.8), thick, block, M.Concrete)
	k.wall(turned(k.at(cf, -w / 2, 0, 0), 90), d - 0.32, h, thick, block, M.Concrete, { { at = 0.6, width = 1.2, sill = 1, top = 2.2 } })
	k.wall(turned(k.at(cf, w / 2, 0, 1), 90), d * 0.55, 1.4, thick, block, M.Concrete)
	if thing.upstairs then
		k.wall(k.at(cf, -bay / 2, tops, -d / 2), bay - 0.32, 2.2, thick, block, M.Concrete, { { at = 0.2, width = 1.3, sill = 0.9, top = 2.2 } })
		k.wall(turned(k.at(cf, -w / 2, tops, 0), 90), d - 0.32, 1.5, thick, block, M.Concrete)
	end
	-- The first coat of plaster, as far as it went.
	k.part(cf, -bay / 2 - 1.35, 1.1, -d / 2 - thick / 2 - 0.01, Vector3.new(1.3, 2.2, 0.03), CONCRETE, M.Plaster)
	-- Blocks still stacked where the truck left them, and the heap of sand.
	for row = 0, 2 do
		k.part(cf, 3 + row * 0.12, 0.2 + row * 0.4, -d / 2 - 3.2, Vector3.new(1.9 - row * 0.45, 0.4, 0.9), k.vary(BLOCK, 0.08), M.Concrete, row == 0)
	end
	rubble(k, cf, 1.4, -d / 2 - 2.6, 0.9, 5, BLOCK, M.Concrete)
	local heap = k.part(cf, -2.6, 0.02, -d / 2 - 3.4, Vector3.new(3.6, 1.5, 2.8), WorldConfig.ground.color, M.Sand)
	local ball = Instance.new("SpecialMesh")
	ball.MeshType = Enum.MeshType.Sphere
	ball.Parent = heap
end

-- Odd sheets of rusting tin round a timber frame, tyres holding the roof on.
function builders.shack(k, cf, _thing)
	local rng = k.rng
	local w, d, h = rng:NextNumber(4.6, 6), rng:NextNumber(3.6, 4.4), 2.3
	local lean = rng:NextNumber(-0.025, 0.025)
	cf *= CFrame.Angles(0, 0, lean)
	local function sheets(at: CFrame, length: number, high: number, doorFrom: number?, doorTo: number?)
		local x = -length / 2
		while x < length / 2 - 0.05 do
			local wide = math.min(rng:NextNumber(0.75, 1.15), length / 2 - x)
			if doorFrom and doorTo and x + wide > doorFrom and x < doorTo then
				if x < doorFrom - 0.1 then
					wide = doorFrom - x
				else
					-- Over the doorway only.
					k.part(at, (doorFrom + doorTo) / 2, (1.95 + high) / 2, 0, Vector3.new(doorTo - doorFrom, high - 1.95, 0.05), k.vary(SHEETS[1], 0.1), M.CorrodedMetal)
					x = doorTo
					continue
				end
			end
			local top = high + rng:NextNumber(-0.06, 0.12)
			local newer = rng:NextNumber() < 0.34
			local tin = k.vary(if newer then PAINTED[rng:NextInteger(1, #PAINTED)] else SHEETS[rng:NextInteger(1, #SHEETS)], 0.1)
			local p = k.part(at, x + wide / 2, top / 2 - 0.03, rng:NextNumber(-0.02, 0.02), Vector3.new(wide + 0.06, top, 0.05), tin, if newer then M.WoodPlanks else M.CorrodedMetal, true)
			p.CFrame *= CFrame.Angles(0, 0, rng:NextNumber(-0.014, 0.014))
			x += wide
		end
	end
	local doorAt = rng:NextNumber(-w * 0.2, w * 0.2)
	sheets(k.at(cf, 0, 0, -d / 2), w, h + 0.35, doorAt - 0.5, doorAt + 0.5)
	sheets(k.at(cf, 0, 0, d / 2), w, h)
	sheets(turned(k.at(cf, w / 2, 0, 0), 90), d, h + 0.1)
	sheets(turned(k.at(cf, -w / 2, 0, 0), 90), d, h + 0.1)
	for _, x in { -w / 2, w / 2 } do
		for _, z in { -d / 2, d / 2 } do
			k.part(cf, x, (h + 0.3) / 2, z, Vector3.new(0.12, h + 0.3, 0.12), TIMBER, M.Wood)
		end
	end
	-- The roof falls to the back, in three sheets that do not quite line up.
	local slope = math.atan2(0.35, d)
	local at = k.at(cf, 0, h + 0.26, -0.15) * CFrame.Angles(-slope, 0, 0)
	for i = -1, 1 do
		local p = k.part(at, i * w / 3, rng:NextNumber(0, 0.05), rng:NextNumber(-0.14, 0.14), Vector3.new(w / 3 + 0.22, 0.05, d + 0.9), k.vary(SHEETS[rng:NextInteger(1, #SHEETS)], 0.1), M.CorrodedMetal, true)
		p.CFrame *= CFrame.Angles(0, rng:NextNumber(-0.02, 0.02), 0)
	end
	tyre(k, at, -w * 0.28, 0.2, 0.6, true)
	tyre(k, at, w * 0.2, 0.2, -0.8, true)
	k.part(at, 0.1, 0.14, 0.9, Vector3.new(0.4, 0.2, 0.2), BLOCK, M.Concrete)
	-- A cloth for a door, and a shade out in front on two crooked poles.
	k.part(cf, doorAt + 0.1, 1, -d / 2 + 0.04, Vector3.new(0.78, 1.86, 0.03), CLOTHS[rng:NextInteger(1, #CLOTHS)], M.Fabric)
	local reach = 2.2
	for _, x in { -w * 0.42, w * 0.42 } do
		local pole = k.part(cf, x, 1.02, -d / 2 - reach, Vector3.new(0.09, 2.1, 0.09), TIMBER, M.Wood)
		pole.CFrame *= CFrame.Angles(rng:NextNumber(-0.06, 0.06), 0, rng:NextNumber(-0.06, 0.06))
	end
	local shade = k.part(k.at(cf, 0, 2.2, -d / 2 - reach / 2) * CFrame.Angles(0.1, 0, 0), 0, 0, 0, Vector3.new(w * 0.92, 0.04, reach + 0.3), rgb(150, 132, 104), M.Fabric)
	shade.CastShadow = true
	k.part(cf, w * 0.24, 0.24, -d / 2 - 0.9, Vector3.new(1.3, 0.1, 0.42), TIMBER, M.WoodPlanks)
	for _, x in { -0.5, 0.5 } do
		k.part(cf, w * 0.24 + x, 0.1, -d / 2 - 0.9, Vector3.new(0.2, 0.24, 0.36), BLOCK, M.Concrete)
	end
end

-- Lived in: plaster gone in patches, a painted foot, barred windows, a tank
-- and a dish on the roof, a yard wall with bits missing.
function builders.house(k, cf, thing)
	local rng = k.rng
	local tone = TONES[thing.tone or 1]
	local w, d, h, thick = 11, 8, 3.4, 0.28
	local plaster = k.vary(tone.wall, 0.03)
	local door: Opening = { at = -1.2, width = 1.2, sill = 0, top = 2.2 }
	local panes: { Opening } = { { at = -3.8, width = 1.3, sill = 1.1, top = 2.3 }, { at = 2.6, width = 1.6, sill = 1.1, top = 2.3 } }
	room(k, cf, w, d, h, thick, plaster, M.Plaster, { door, panes[1], panes[2] }, { { at = 0.4, width = 1.2, sill = 1.1, top = 2.3 } })
	k.part(cf, 0, h - 0.1, 0, Vector3.new(w - thick * 2, 0.2, d - thick * 2), CONCRETE, M.Concrete, true)
	k.part(cf, 0, h + 0.28, -d / 2 + 0.1, Vector3.new(w, 0.56, 0.2), plaster, M.Plaster, true)
	k.part(cf, 0, h + 0.28, d / 2 - 0.1, Vector3.new(w, 0.56, 0.2), plaster, M.Plaster)
	for _, x in { -w / 2 + 0.1, w / 2 - 0.1 } do
		k.part(cf, x, h + 0.28, 0, Vector3.new(0.2, 0.56, d - 0.4), plaster, M.Plaster)
	end
	local face = -d / 2 - 0.012
	for _, e in { { -w / 2, door.at - 0.6 }, { door.at + 0.6, w / 2 } } do
		k.part(cf, (e[1] + e[2]) / 2, 0.45, face, Vector3.new(e[2] - e[1], 0.9, 0.03), tone.foot, M.Plaster)
	end
	-- Where the plaster has come away and the block shows.
	for _, p in { { -5, 2.7, 0.7, 0.8 }, { 0.6, 1.5, 0.6, 1 }, { 4.7, 1.3, 0.9, 0.7 }, { 1.1, 3.1, 1.3, 0.4 } } do
		k.part(cf, p[1] + rng:NextNumber(-0.1, 0.1), p[2], face - 0.004, Vector3.new(p[3], p[4], 0.025), k.vary(BLOCK, 0.06), M.Concrete)
	end
	-- A steel door shut in a frame, the bars on the windows, dark behind them.
	k.part(cf, door.at, 1.08, -d / 2 + 0.1, Vector3.new(1.14, 2.14, 0.06), tone.door, M.Metal, true)
	k.part(cf, door.at, 1.5, -d / 2 + 0.06, Vector3.new(0.8, 0.05, 0.05), STEEL, M.Metal)
	for _, o in panes do
		k.part(cf, o.at, 1.7, -d / 2 + 0.2, Vector3.new(o.width, 1.2, 0.04), rgb(48, 46, 44), M.Glass)
		for i = 1, 4 do
			k.part(cf, o.at - o.width / 2 + o.width * i / 5, 1.7, -d / 2 + 0.02, Vector3.new(0.03, 1.2, 0.03), STEEL, M.Metal)
		end
		k.part(cf, o.at, 1.05, -d / 2 - 0.08, Vector3.new(o.width + 0.24, 0.1, 0.24), CONCRETE, M.Concrete)
	end
	k.prop("acUnit", turned(k.at(cf, 4.4, 2.35, -d / 2 - 0.16), 90), 0.7, false)
	bulb(k, cf, door.at, 2.5, -d / 2 - 0.12)
	-- On the roof.
	for _, x in { 2.4, 3.8 } do
		k.part(cf, x, h + 0.55, 1.6, Vector3.new(0.12, 0.9, 1.4), BLOCK, M.Concrete)
	end
	local tank = k.roller(k.at(cf, 3.1, h + 1.62, 1.6), 1.9, 1.25, rgb(172, 158, 134), M.Plaster)
	tank.CastShadow = true
	k.part(cf, -3.4, h + 0.8, 0.8, Vector3.new(0.07, 1.2, 0.07), STEEL, M.Metal)
	k.roller(k.at(cf, -3.4, h + 1.5, 0.7) * CFrame.Angles(0, math.rad(70), math.rad(38)), 0.06, 1.1, rgb(170, 164, 152), M.SmoothPlastic)
	-- The yard.
	local front, high = -d / 2 - 6, 1.7
	local gate = 1.6
	local wallColor = k.vary(BLOCK, 0.08)
	local function run(at: CFrame, length: number)
		local x = -length / 2
		while x < length / 2 - 0.05 do
			local len = math.min(rng:NextNumber(1.6, 3), length / 2 - x)
			local top = if rng:NextNumber() < 0.2 then high * rng:NextNumber(0.35, 0.7) else high
			k.part(at, x + len / 2, top / 2, 0, Vector3.new(len, top, 0.18), k.vary(wallColor, 0.03), M.Concrete, true)
			x += len
		end
	end
	run(k.at(cf, -(w / 2 + gate) / 2 + door.at / 2, 0, front), w / 2 + door.at - gate)
	run(k.at(cf, (w / 2 + door.at + gate) / 2, 0, front), w / 2 - door.at - gate)
	run(turned(k.at(cf, -w / 2, 0, (front - d / 2) / 2), 90), 6)
	run(turned(k.at(cf, w / 2, 0, (front - d / 2) / 2), 90), 6)
	for _, x in { -gate, gate } do
		k.part(cf, door.at + x, 1.05, front, Vector3.new(0.34, 2.1, 0.34), CONCRETE, M.Concrete, true)
	end
	local leaf = turned(k.at(cf, door.at - gate + 0.15, 0, front), 70)
	k.part(leaf, 0.72, 0.9, 0, Vector3.new(1.4, 1.6, 0.05), k.vary(tone.door, 0.08), M.CorrodedMetal)
end

-- The grocery nobody opens any more.
function builders.kiosk(k, cf, _thing)
	local rng = k.rng
	local w, d, h, thick = 5.4, 4, 2.9, 0.2
	local wall = rgb(190, 176, 144)
	room(k, cf, w, d, h, thick, wall, M.Plaster, { { at = -0.6, width = 2.6, sill = 0, top = 2.3 }, { at = 1.8, width = 0.9, sill = 1, top = 2.1 } }, {})
	k.part(cf, 0, h + 0.08, -0.3, Vector3.new(w + 0.3, 0.16, d + 0.9), CONCRETE, M.Concrete, true)
	-- The shutter, stuck a hand off the ground, and its slats.
	k.part(cf, -0.6, 1.3, -d / 2 + 0.1, Vector3.new(2.6, 2, 0.05), rgb(124, 116, 100), M.CorrodedMetal, true)
	for i = 1, 6 do
		k.part(cf, -0.6, 0.35 + i * 0.28, -d / 2 + 0.06, Vector3.new(2.6, 0.03, 0.04), rgb(86, 76, 64), M.Metal)
	end
	k.part(cf, 1.8, 1.55, -d / 2 + 0.12, Vector3.new(0.9, 1.1, 0.04), rgb(60, 56, 50), M.WoodPlanks)
	k.part(cf, 0, 0.35, -d / 2 - 0.012, Vector3.new(0.1, 0.1, 0.02), wall, M.Plaster)
	-- The board: "baqala", a corner shop.
	local board = k.part(cf, -0.2, h + 0.62, -d / 2 - 0.5, Vector3.new(4.4, 0.95, 0.1), rgb(112, 58, 46), M.SmoothPlastic)
	board.CFrame *= CFrame.Angles(0, 0, math.rad(-2.4))
	board.CastShadow = true
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.LightInfluence = 1
	gui.MaxDistance = 500
	gui.Parent = board
	local word = Instance.new("TextLabel")
	word.BackgroundTransparency = 1
	word.Size = UDim2.fromScale(1, 1)
	word.Text = "بقالة"
	word.TextScaled = true
	word.Font = Enum.Font.GothamBold
	word.TextColor3 = rgb(214, 196, 160)
	word.Parent = gui
	-- A dead fridge, crates, a bench.
	k.part(cf, 2.1, 0.5, -d / 2 - 0.6, Vector3.new(1.2, 0.95, 0.7), rgb(184, 178, 164), M.SmoothPlastic)
	k.part(cf, 2.1, 1, -d / 2 - 0.6, Vector3.new(1.24, 0.06, 0.74), rgb(120, 78, 54), M.CorrodedMetal)
	for i, c in { rgb(150, 72, 48), rgb(64, 84, 104), rgb(150, 72, 48) } do
		local crate = k.part(cf, -2.3 + (if i == 3 then 0.1 else (i - 1) * 0.5), if i == 3 then 0.45 else 0.15, -d / 2 - 0.5, Vector3.new(0.44, 0.28, 0.34), c, M.SmoothPlastic)
		crate.CFrame *= CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), 0)
	end
	bulb(k, cf, -0.6, h - 0.28, -d / 2 - 0.35)
end

-- Posts, two rails, a tin shade in the corner, camels.
function builders.pen(k, cf, _thing)
	local rng = k.rng
	local w, d = 11, 8
	local function side(from: Vector3, to: Vector3, open: boolean?)
		local length = (to - from).Magnitude
		local n = math.max(2, math.round(length / 2.2))
		local dir = (to - from) / length
		local yaw = math.atan2(-dir.Z, dir.X)
		for i = 0, n - 1 do
			local p = from + dir * (length * i / n)
			local post = k.part(cf, p.X, 0.6, p.Z, Vector3.new(0.11, 1.35, 0.11), k.vary(TIMBER, 0.1), M.Wood)
			post.CFrame *= CFrame.Angles(rng:NextNumber(-0.08, 0.08), 0, rng:NextNumber(-0.08, 0.08))
			if not (open and i == 1) then
				for _, y in { 0.5, 1 } do
					local mid = p + dir * (length / n / 2)
					local rail = k.part(cf * CFrame.new(0, 0, 0), mid.X, y + rng:NextNumber(-0.06, 0.06), mid.Z, Vector3.new(length / n + 0.15, 0.09, 0.05), k.vary(TIMBER, 0.1), M.WoodPlanks)
					rail.CFrame *= CFrame.Angles(0, yaw, rng:NextNumber(-0.04, 0.04))
				end
			end
		end
	end
	local a, b, c, e = Vector3.new(-w / 2, 0, -d / 2), Vector3.new(w / 2, 0, -d / 2), Vector3.new(w / 2, 0, d / 2), Vector3.new(-w / 2, 0, d / 2)
	side(a, b, true)
	side(b, c)
	side(c, e)
	side(e, a)
	for _, x in { w / 2 - 4, w / 2 - 0.4 } do
		for _, z in { d / 2 - 3, d / 2 - 0.4 } do
			k.part(cf, x, 1.1, z, Vector3.new(0.1, 2.3, 0.1), TIMBER, M.Wood)
		end
	end
	for i = 0, 1 do
		local tin = k.part(cf, w / 2 - 3.2 + i * 2, 2.28 + i * 0.05, d / 2 - 1.7, Vector3.new(2.15, 0.05, 3.3), k.vary(SHEETS[i + 1], 0.1), M.CorrodedMetal)
		tin.CastShadow = true
	end
	k.part(cf, -1.2, 0.24, d / 2 - 1, Vector3.new(2.4, 0.42, 0.6), rgb(90, 88, 84), M.CorrodedMetal)
	for i = 1, 3 do
		k.prop("camel", k.at(cf, -3.4 + i * 2.1, 0, rng:NextNumber(-1.6, 1)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), rng:NextNumber(0.9, 1.05), true)
	end
end

-- A rusty tank up on four legs.
function builders.tower(k, cf, _thing)
	local h, half = 5.4, 1.1
	for _, x in { -half, half } do
		for _, z in { -half, half } do
			k.part(cf, x, h / 2, z, Vector3.new(0.16, h, 0.16), RUST, M.CorrodedMetal, true)
		end
	end
	for _, y in { 1.6, 3.6 } do
		for _, e in { { 0, -half, 0 }, { 0, half, 0 }, { -half, 0, 90 }, { half, 0, 90 } } do
			k.part(turned(k.at(cf, e[1], y, e[2]), e[3]), 0, 0, 0, Vector3.new(half * 2, 0.09, 0.07), RUST, M.CorrodedMetal)
			local brace = k.part(turned(k.at(cf, e[1], y + 0.9, e[2]), e[3]), 0, 0, 0, Vector3.new(half * 2.7, 0.06, 0.05), RUST, M.CorrodedMetal)
			brace.CFrame *= CFrame.Angles(0, 0, 0.68)
		end
	end
	k.part(cf, 0, h + 0.06, 0, Vector3.new(half * 2.5, 0.12, half * 2.5), TIMBER, M.WoodPlanks, true)
	local tank = k.roller(k.at(cf, 0, h + 1.12, 0) * CFrame.Angles(0, 0, math.pi / 2), 2, 2.4, rgb(140, 100, 72), M.CorrodedMetal)
	tank.CastShadow = true
	k.roller(k.at(cf, 0, h + 2.18, 0) * CFrame.Angles(0, 0, math.pi / 2), 0.14, 2.55, RUST, M.CorrodedMetal)
	for i = 1, 11 do
		k.part(cf, 0, i * 0.46, -half - 0.14, Vector3.new(0.42, 0.04, 0.04), STEEL, M.Metal)
	end
end

-- A washing line between two poles.
function builders.laundry(k, cf, _thing)
	local rng = k.rng
	for _, x in { -2.6, 2.6 } do
		k.part(cf, x, 1, 0, Vector3.new(0.08, 2.1, 0.08), TIMBER, M.Wood)
	end
	k.part(cf, 0, 1.96, 0, Vector3.new(5.2, 0.02, 0.02), STEEL, M.SmoothPlastic)
	local x = -2.1
	while x < 2 do
		local wide, long = rng:NextNumber(0.5, 1), rng:NextNumber(0.6, 1.2)
		local cloth = k.part(cf, x + wide / 2, 1.96 - long / 2, 0, Vector3.new(wide, long, 0.03), CLOTHS[rng:NextInteger(1, #CLOTHS)], M.Fabric)
		cloth.CastShadow = true
		x += wide + rng:NextNumber(0.1, 0.35)
	end
end

function builders.drums(k, cf, _thing)
	local rng = k.rng
	for i, p in { { 0, 0 }, { 0.75, 0.2 }, { 0.3, 0.85 } } do
		local up = i < 3
		local base = if up then k.at(cf, p[1], 0.44, p[2]) * CFrame.Angles(0, 0, math.pi / 2) else k.at(cf, p[1] + 0.9, 0.28, p[2]) * CFrame.Angles(0, rng:NextNumber(0, 3), 0)
		k.roller(base, 0.9, 0.6, k.vary(SHEETS[i + 1], 0.12), M.CorrodedMetal)
	end
end

function builders.tyres(k, cf, _thing)
	local rng = k.rng
	for i, count in { 4, 2, 1 } do
		for j = 1, count do
			tyre(k, cf, (i - 1) * 0.85 + rng:NextNumber(-0.05, 0.05), 0.14 + (j - 1) * 0.3, (i % 2) * 0.5, true)
		end
	end
end

-- An old saloon down on its sills, the paint gone to primer.
function builders.wreck(k, cf, _thing)
	local rng = k.rng
	local base = k.at(cf, 0, -0.42, 0) * CFrame.Angles(rng:NextNumber(-0.04, 0.04), 0, rng:NextNumber(0.03, 0.08))
	local car = k.prop(if rng:NextNumber() < 0.5 then "carA" else "carB", base, 1, true)
	if car then
		local paint = ({ rgb(176, 162, 136), rgb(142, 92, 66), rgb(120, 126, 122) })[rng:NextInteger(1, 3)]
		for _, p in car:GetChildren() do
			if p:IsA("BasePart") then
				if p.Material == M.Glass then
					p.Color = rgb(70, 62, 52)
					p.Material = M.SmoothPlastic
				else
					p.Color = paint
					p.Material = M.CorrodedMetal
				end
			end
		end
	end
	tyre(k, cf, 1.9, 0.14, 1.4, true)
	tyre(k, cf, 2, 0.44, 1.45, true)
end

-- A place's things, on flat sand. Returns how many were built.
local function places(cfg: Config, ctx: Context, path: Path, folder: Folder): number
	local ru = cfg.rural
	local groundY = ctx.surfaceY - ctx.s(cfg.ground.dropM)
	local halfM = path[1].halfWidth * ctx.mps
	local count = 0
	for i, place in ru.places do
		local model = Instance.new("Model")
		model.Name = `Place{i}`
		local k = kit(cfg, ctx, model, Build.rng(ru.seed + i * 101))
		for _, thing in place.things do
			local f = RoadNetwork.frame(path, ctx, -place.backM + thing.v)
			local pos = f.Position + f.RightVector * ctx.s(place.side * (halfM + thing.edge))
			local at = Vector3.new(pos.X, groundY, pos.Z)
			local cf = CFrame.lookAt(at, at - f.RightVector * place.side) * CFrame.Angles(0, math.rad(thing.turn or 0), 0)
			local build = builders[thing.kind]
			if build then
				build(k, cf, thing)
				count += 1
			else
				warn(`[World] the old road has no builder "{thing.kind}"`)
			end
		end
		-- Two wheel ruts in from the shoulder, a shade darker than the sand.
		if place.track then
			local first = place.things[1]
			local f = RoadNetwork.frame(path, ctx, -place.backM + first.v - 7)
			local lengthM = first.edge - 8
			for _, off in { -0.85, 0.85 } do
				local pos = f.Position + f.RightVector * ctx.s(place.side * (halfM + 3.4 + lengthM / 2)) + f.LookVector * ctx.s(off)
				Build.part({
					name = "Rut",
					size = Vector3.new(ctx.s(lengthM), ctx.s(0.02), ctx.s(0.34)),
					cframe = CFrame.new(pos.X, groundY + ctx.s(0.006), pos.Z) * f.Rotation,
					color = cfg.ground.color:Lerp(Color3.new(0, 0, 0), 0.06),
					material = M.Sand,
					parent = model,
				})
			end
		end
		model.Parent = folder
	end
	return count
end

-- Wooden poles, each off plumb by a little, with two wires that sag between.
local function poles(cfg: Config, ctx: Context, path: Path, folder: Folder)
	local po = cfg.rural.poles
	local rng = Build.rng(cfg.rural.seed + 7)
	local groundY = ctx.surfaceY - ctx.s(cfg.ground.dropM)
	local halfM = path[1].halfWidth * ctx.mps
	local s = ctx.s
	local model = Instance.new("Model")
	model.Name = "Poles"
	local last: { Vector3 }? = nil
	RoadNetwork.repeatAlong(path, ctx, po.spacingM, -po.toM, -po.fromM, function(p)
		local foot = p.position + p.cframe.RightVector * s(po.side * (halfM + po.edgeM + rng:NextNumber(-0.4, 0.4)))
		local lean = math.rad(po.leanDeg)
		local cf = CFrame.new(foot.X, groundY, foot.Z) * p.cframe.Rotation * CFrame.Angles(rng:NextNumber(-lean, lean), 0, rng:NextNumber(-lean, lean))
		Build.part({ name = "Pole", size = Vector3.new(s(0.24), s(po.heightM), s(0.24)), cframe = cf * CFrame.new(0, s(po.heightM / 2 - 0.2), 0), color = TIMBER, material = M.Wood, parent = model, castShadow = true })
		local arm = cf * CFrame.new(0, s(po.heightM - 0.7), 0)
		Build.part({ name = "Arm", size = Vector3.new(s(1.7), s(0.13), s(0.13)), cframe = arm, color = TIMBER, material = M.Wood, parent = model, castShadow = true })
		local now: { Vector3 } = {}
		for _, x in { -0.72, 0.72 } do
			local at = arm * CFrame.new(s(x), s(0.16), 0)
			Build.part({ name = "Insulator", size = Vector3.new(s(0.1), s(0.2), s(0.1)), cframe = at, color = rgb(120, 92, 74), material = M.SmoothPlastic, parent = model })
			table.insert(now, (at * CFrame.new(0, s(0.1), 0)).Position)
		end
		if last then
			for i, to in now do
				-- Four straight pieces along a hanging curve.
				local from = last[i]
				local a = from
				for step = 1, 4 do
					local t = step / 4
					local b = from:Lerp(to, t) - Vector3.new(0, s(po.sagM) * 4 * t * (1 - t), 0)
					Build.part({ name = "Wire", size = Vector3.new(s(0.03), s(0.03), (b - a).Magnitude), cframe = CFrame.lookAt((a + b) / 2, b), color = rgb(38, 34, 32), material = M.SmoothPlastic, parent = model })
					a = b
				end
			end
		end
		last = now
	end)
	model.Parent = folder
end

-- The highway's own planting, going on past the start line and thinning out:
-- palms first, then the acacias; the scrub is last and turns to straw.
local function planting(cfg: Config, ctx: Context, path: Path, folder: Folder): number
	local ru, sc = cfg.rural, cfg.scatter
	local startM = RoadNetwork.startM(path)
	local rng = Build.rng(ru.seed)
	local halfM = path[1].halfWidth * ctx.mps
	local verge = cfg.road.shoulderWidthM + cfg.road.kerbWidthM
	local planted = 0
	-- Keep clear of what the places stand on.
	local spots: { { along: number, lateral: number, r: number } } = {}
	for _, place in ru.places do
		for _, thing in place.things do
			local small = thing.kind == "drums" or thing.kind == "tyres" or thing.kind == "laundry" or thing.kind == "tower"
			table.insert(spots, { along = -place.backM + thing.v, lateral = place.side * (halfM + thing.edge), r = if small then 5 else 13 })
		end
	end
	local function spot(along: number, lateral: number): Vector3?
		for _, t in spots do
			if (along - t.along) ^ 2 + (lateral - t.lateral) ^ 2 < t.r * t.r then
				return nil
			end
		end
		local f = RoadNetwork.frame(path, ctx, along)
		local pos = f.Position + f.RightVector * ctx.s(lateral)
		local y = Relief.surfaceY(pos)
		return Vector3.new(pos.X, y or pos.Y, pos.Z)
	end
	local function left(along: number, thin: { from: number, to: number }): number
		local t = math.clamp((RoadNetwork.outness(path, along) - thin.from) / (thin.to - thin.from), 0, 1)
		return 1 - t
	end
	-- One roll every spacingM; `share` of them come up at the start line.
	local function along(spacingM: number, jitterM: number, thin: { from: number, to: number }, place: (alongM: number, rest: number) -> ())
		local d = -spacingM / 2
		while d > startM do
			local rest = left(d, thin)
			if rng:NextNumber() < rest then
				place(d + rng:NextNumber(-jitterM, jitterM), rest)
			end
			d -= spacingM
		end
	end
	local function eitherSide(minEdgeM: number, maxEdgeM: number): number
		return (if rng:NextNumber() < 0.5 then -1 else 1) * (halfM + rng:NextNumber(math.max(minEdgeM, verge + 2), maxEdgeM))
	end

	local palms = Instance.new("Model")
	palms.Name = "Palms"
	palms.Parent = folder
	local p = sc.palm
	along(p.medianClumpSpacingM, p.medianJitterM, ru.medianPalms, function(at)
		local pos = spot(at, 0)
		if pos then
			Scatter.plant.palm(cfg, ctx, pos, rng, palms)
			planted += 1
		end
	end)
	along(p.clumpSpacingM, p.clumpJitterM, ru.palms, function(at, rest)
		local lateral = eitherSide(p.minEdgeM, p.maxEdgeM)
		for _ = 1, math.max(1, math.round(rng:NextInteger(p.minPerClump, p.maxPerClump) * rest)) do
			local pos = spot(at + rng:NextNumber(-p.spreadM, p.spreadM), lateral + rng:NextNumber(-p.spreadM / 2, p.spreadM / 2))
			if pos then
				Scatter.plant.palm(cfg, ctx, pos, rng, palms)
				planted += 1
			end
		end
	end)
	local bushes = Build.folder("Scrub", folder)
	local b = sc.scrub
	along(b.spacingM, b.jitterM, ru.scrub, function(at, rest)
		local lateral = eitherSide(b.minEdgeM, b.maxEdgeM)
		-- The highway thins its scrub away from the road; so does this.
		if rng:NextNumber() > 1 - math.abs(lateral) / (halfM + sc.falloffEndM) * 0.6 then
			return
		end
		local tone = b.color:Lerp(ru.scrubDry, RoadNetwork.outness(path, at))
		for _ = 1, math.max(1, math.round(rng:NextInteger(b.clusterMin, b.clusterMax) * rest)) do
			local pos = spot(at + rng:NextNumber(-b.clusterSpreadM, b.clusterSpreadM), lateral + rng:NextNumber(-1, 1) * b.clusterSpreadM * 0.5)
			if pos then
				Scatter.plant.scrub(cfg, ctx, pos, rng, bushes, tone)
				planted += 1
			end
		end
	end)
	local t = sc.tree
	along(t.spacingM, t.jitterM, ru.trees, function(at)
		local pos = spot(at, eitherSide(t.minEdgeM, t.maxEdgeM))
		if pos and rng:NextNumber() < t.chance then
			AssetRegistry.place("desertTree", CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), rng:NextNumber(t.minScale, t.maxScale), ctx.mps, folder, cfg.shadows.palms)
			planted += 1
		end
	end)
	local rk = sc.rock
	along(rk.spacingM, rk.jitterM, ru.rocks, function(at)
		local pos = spot(at, eitherSide(rk.minEdgeM, rk.maxEdgeM))
		if pos then
			Scatter.plant.rock(cfg, ctx, pos, rng, folder)
			planted += 1
		end
	end)
	return planted
end

-- Where it stops: the asphalt broken off ragged, sand blown over the last of
-- it, a row of concrete blocks with gaps a car fits through, and a board.
local function roadEnd(cfg: Config, ctx: Context, path: Path, folder: Folder)
	local rng = Build.rng(cfg.rural.seed + 3)
	local s = ctx.s
	local model = Instance.new("Model")
	model.Name = "RoadEnd"
	local first = path[1]
	local out = first.cframe * CFrame.Angles(0, math.pi, 0) -- facing on past the end
	local halfM = first.halfWidth * ctx.mps
	local lay = RoadNetwork.layout(path, ctx)
	local r = cfg.road
	local slab = r.asphaltColor:Lerp(cfg.rural.road.dustColor, cfg.rural.road.slabDust)
	for _, side in { -1, 1 } do
		local x = lay.innerEdgeM
		while x < lay.outerEdgeM - 0.3 do
			local wide = math.min(rng:NextNumber(1.8, 4.6), lay.outerEdgeM - x)
			local long = rng:NextNumber(1, 8.5)
			Build.part({
				name = "Asphalt",
				size = Vector3.new(s(wide), s(r.thicknessM), s(long)),
				cframe = out * CFrame.new(s(side * (x + wide / 2)), -s(r.thicknessM / 2), -s(long / 2)),
				color = slab,
				material = M.Asphalt,
				parent = model,
				collide = true,
			})
			x += wide
		end
	end
	-- The desert has come over the last of it: real sand, a skin of terrain
	-- that rises out of the asphalt in tongues and lies a hand deep at the end.
	-- (Flat ellipsoids read as pancakes with a cut edge.) A car drives on it.
	local e = cfg.rural.roadEnd
	local CELL = 4
	local seedN = cfg.rural.seed % 97 + 0.37
	local function cells(metres: number): number
		return math.ceil(s(metres) / CELL) * CELL
	end
	local reachX, back, past = cells(halfM + e.sideM), cells(e.sandM), cells(e.pastM)
	local endZ = first.position.Z
	local z0, z1 = math.floor((endZ - back) / CELL) * CELL, math.ceil((endZ + past) / CELL) * CELL
	local region = Region3.new(Vector3.new(-reachX, -CELL * 2, z0), Vector3.new(reachX, CELL * 2, z1))
	local terrain = workspace.Terrain
	local materials, occupancies = terrain:ReadVoxels(region, CELL)
	local size = (occupancies :: any).Size
	for ix = 1, size.X do
		local xStuds = -reachX + (ix - 0.5) * CELL
		for iz = 1, size.Z do
			local zStuds = z0 + (iz - 0.5) * CELL
			local along = zStuds - endZ -- negative while there is still road
			local on = if along < 0 then (1 + along / back) ^ 0.8 else 1 - along / past
			local side = math.clamp((s(halfM + e.sideM) - math.abs(xStuds)) / s(e.sideM), 0, 1)
			local lump = math.noise(xStuds / 46, zStuds / 30, seedN) * 1.5 + math.noise(xStuds / 17, zStuds / 13, seedN + 9) * 0.6
			local height = ctx.surfaceY - 3.2 + (3.2 + s(e.depthM)) * math.max(on, 0) * side + lump * s(e.lumpM)
			for iy = 1, size.Y do
				-- (Terrain draws half a voxel above its fill; see Relief.)
				local bottom = -CELL * 2 + (iy - 1) * CELL
				local occ = math.clamp((height - CELL / 2 - bottom) / CELL, 0, 1)
				if occ > (occupancies :: any)[ix][iy][iz] then
					(occupancies :: any)[ix][iy][iz] = occ;
					(materials :: any)[ix][iy][iz] = M.Sand
				end
			end
		end
	end
	terrain:WriteVoxels(region, CELL, materials, occupancies)
	-- The blocks, a little short of the sand, painted red and white once.
	local x = -halfM + 3
	while x < halfM - 2 do
		if rng:NextNumber() < 0.72 then
			local cf = out * CFrame.new(s(x), 0, s(e.blocksM + rng:NextNumber(-0.7, 0.7))) * CFrame.Angles(0, rng:NextNumber(-0.22, 0.22), 0)
			Build.part({ name = "Block", size = Vector3.new(s(2.2), s(0.34), s(0.62)), cframe = cf * CFrame.new(0, s(0.17), 0), color = CONCRETE, material = M.Concrete, parent = model, collide = true, castShadow = true })
			for i = -1, 1 do
				Build.part({
					name = "Block",
					size = Vector3.new(s(2.2 / 3), s(0.5), s(0.34)),
					cframe = cf * CFrame.new(s(i * 2.2 / 3), s(0.59), 0),
					color = if i == 0 then rgb(196, 186, 168) else rgb(142, 58, 46),
					material = M.Concrete,
					parent = model,
					collide = true,
					castShadow = true,
				})
			end
		end
		x += 5.4
	end
	model.Parent = folder
end

function Rural.build(cfg: Config, ctx: Context, path: Path, parent: Instance): Folder
	local folder = Build.folder("Rural", parent)
	if RoadNetwork.startM(path) >= 0 then
		return folder
	end
	roadEnd(cfg, ctx, path, folder)
	poles(cfg, ctx, path, folder)
	local built = places(cfg, ctx, path, folder)
	local planted = planting(cfg, ctx, path, folder)
	if cfg.debug.report then
		print(`[World] old road: {math.round(-RoadNetwork.startM(path))} m, {built} things in {#cfg.rural.places} places, {planted} planted`)
	end
	return folder
end

return Rural
