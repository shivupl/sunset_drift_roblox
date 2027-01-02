--!strict
--!native
--!optimize 2
-- The near desert and the edge of the world, as one continuous surface.
--
-- Low dunes over all the sand between a flat strip beside the road and the
-- fence, both sides and behind the start line: a random field of soft
-- mounds, each a different size and turned a little, thick in places and
-- thin in others, with bays of flat sand between. Every mound leaves the
-- sand plane at a grazing angle, so there is no foot line to see, and there
-- is no small-scale noise on them: calm shapes, nothing to bump over. They
-- run on under the fence and a little beyond it, keep clear of the petrol
-- station, and sink away before the city. The whole field is one height function worked out once
-- (Relief.border), which the terrain, the wall and Scatter all read, so
-- they always agree.
--
-- Terrain is the right tool here and nowhere else in the world: it only
-- reaches the client inside the streaming radius, and this strip is the one
-- piece of sand the car is ever near. It all collides, so running wide feels
-- like sand. The only parts in the module are the invisible wall (only when
-- the fence is off) and the scrub on the hummocks.
--
-- Cost is kept down two ways: the sand is a shell a few metres thick rather
-- than solid down to the plane (nothing digs), and each chunk writes only
-- the vertical band its own surface occupies.
--
-- Time is too (2027-01-02, the owner: "when in game some things spawn in
-- later and take a while"): this pass stood between a fresh server's first
-- player and every prop in the desert for 55 s. Native code, the road's
-- points as plain arrays of numbers, the voxel tables kept from chunk to
-- chunk, and no time spared for a game nobody is driving in yet
-- (WorldConfig.build.rushSeconds). The surface is the same to the voxel.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local MaterialService = game:GetService("MaterialService")
local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)
local RoadNetwork = require(script.Parent.RoadNetwork)
local AssetRegistry = require(script.Parent.AssetRegistry)
local Dunes = require(script.Parent.Dunes)
local Station = require(script.Parent.Station)
local Materials = require(script.Parent.Materials)
local CityConfig = require(script.Parent.City.CityConfig)

type Config = WorldConfig.Config
type Context = RoadNetwork.Context
type Path = RoadNetwork.Path
type PathPoint = RoadNetwork.PathPoint

local Relief = {}

-- Roblox terrain is a 4-stud voxel grid; this is not a tunable.
local VOXEL = 4
-- The border's along-road lookup resolution, metres.
local STEP = 5
-- A voxel keeps its fill in 1/256ths. WriteVoxels rounds to the nearest (and
-- never to nothing), WriteVoxelChannels takes floor(x * 255), which stood the
-- sand 1.5 cm lower: the fill is handed over as the middle of the step the
-- first would have taken (both read off a sweep, 2027-01-02). The step under
-- full cannot be said that way and goes full.
local TOP = 254.5 / 256

type Hummock = { x: number, z: number, r: number, h: number }

-- 0 at t<=0, 1 at t>=1, flat at both ends.
local function smoothstep(t: number): number
	if t <= 0 then
		return 0
	elseif t >= 1 then
		return 1
	end
	return t * t * (3 - 2 * t)
end

-- Metres along the road (extrapolated straight past either end) and signed
-- lateral metres (+ is the road's right) of a world position.
function Relief.roadCoords(ctx: Context, path: Path, pos: Vector3): (number, number)
	local best = path[1]
	local bestDist = math.huge
	for _, p in path do
		local dx, dz = pos.X - p.position.X, pos.Z - p.position.Z
		local d = dx * dx + dz * dz
		if d < bestDist then
			best, bestDist = p, d
		end
	end
	local rel = pos - best.position
	return best.distanceM + rel:Dot(best.cframe.LookVector) * ctx.mps, rel:Dot(best.cframe.RightVector) * ctx.mps
end

export type Border = {
	enabled: boolean,
	-- The dunes' height function: metres of dune under a spot given as metres
	-- along the road (extrapolated past the start) and signed lateral metres.
	-- The terrain surface there is the sand plane - sinkM + this, so the dune
	-- only shows where it is above sinkM; 0 is no dune at all.
	heightAt: (alongM: number, lateralM: number) -> number,
	-- The same, split: the mounds, and the light waves under them (before
	-- the terrain pass fades the waves round the station).
	layersAt: (alongM: number, lateralM: number) -> (number, number),
	sinkM: number,
	roadEdgeM: number, -- centreline to the outside of the kerb
	nearM: number, -- nothing of a dune shows nearer the centreline than this
	capNearM: number, -- nor nearer the road's beginning, behind it
	endM: number,
	maxReachM: number, -- farthest lateral reach of any mound
	capReachM: number, -- farthest reach behind the road's beginning
	moundCount: number,
	-- Metres inside the fenced ground (negative outside): the corridor and,
	-- with the city circle, the circle round the city.
	insideFence: (alongM: number, lateralM: number) -> number,
	-- Metres clear of the flat strip beside the road and of the city's
	-- grid with its margin (negative inside either).
	clearOf: (alongM: number, lateralM: number) -> number,
	-- The circle of fence round the city, if there is one: its centre as a
	-- world position and its radius in metres; and where the side fences
	-- meet it, in metres along the road.
	cityCentre: Vector3?,
	cityRadiusM: number,
	junctionM: number,
	-- Where the road begins (negative: the old road behind the start line).
	startM: number,
	-- The farthest along the road any dune reaches.
	farAlongM: number,
	anyNear: (alongM: number, lateralM: number, radiusM: number) -> boolean,
	-- The fence (WorldConfig.fence): its distance from the centreline for a
	-- side and metres along the road, and where it runs.
	fenceEnabled: boolean,
	fenceAt: (side: number, alongM: number) -> number,
	fenceBehindM: number,
	fenceEndM: number,
}

-- One mound: an ellipse in (along, lateral) metres, longer than it is wide,
-- turned a little off the road, with a longer slope on the side facing the
-- road than behind.
type Mound = {
	along: number,
	lateral: number,
	ax: number, -- long axis, (along, lateral) components
	al: number,
	nx: number, -- across it, pointing away from the road
	nl: number,
	halfLength: number,
	near: number, -- half width on the road side
	far: number, -- half width behind
	height: number,
	reach: number, -- farthest any of it gets from the centre
}

local borders: { [Path]: Border } = {}

-- Squared flat distance from point k of (xs, zs) to (x, z).
local function dist2(xs: { number }, zs: { number }, k: number, x: number, z: number): number
	local dx, dz = xs[k] - x, zs[k] - z
	return dx * dx + dz * dz
end

-- A mound's height at (du, dl) metres from its centre. (1 - q)^3 over the
-- ellipse: flat at the top and, more to the point, flat at the rim -- the
-- slope and the curvature both run out to nothing, so the mound leaves the
-- sand plane at a grazing angle instead of a crease.
local function moundHeight(m: Mound, du: number, dl: number): number
	local u = (du * m.ax + dl * m.al) / m.halfLength
	local v = du * m.nx + dl * m.nl
	v /= if v > 0 then m.far else m.near
	local q = u * u + v * v
	if q >= 1 then
		return 0
	end
	local k = 1 - q
	return m.height * k * k * k
end

-- Where a mound of this height meets the plane, as a fraction of its half
-- width: (1 - r^2)^3 = sink / height.
local function rimFraction(height: number, sink: number): number
	if height <= sink then
		return 0
	end
	return math.sqrt(1 - (sink / height) ^ (1 / 3))
end

-- The border's shape, worked out once per path.
function Relief.border(cfg: Config, ctx: Context, path: Path): Border
	local cached = borders[path]
	if cached then
		return cached
	end
	local r = cfg.relief
	local b = r.berm
	local totalM = RoadNetwork.lengthM(path)
	local roadStartM = RoadNetwork.startM(path)
	-- Where the open ground behind the road begins. The first field of mounds
	-- is laid as it was before the old road was there (0: closed behind the
	-- start line), so the dunes a player knows stay where they are; then this
	-- moves to the old road's end and a second field fills the ground along it.
	local startM = 0
	local endM = math.min(b.endM, totalM)
	local sinkM = r.sinkM
	local seed = r.seed
	local seedWander, seedYaw = (seed % 401) / 11, (seed % 499) / 13
	local rng = Random.new(seed * 7 + 131)

	-- What the dunes must stand back from: the pad's wings (both sides)
	-- and the station's site (whichever side it is on), found by probing
	-- the station's own keep-out rectangle outward from the road.
	local preset = cfg.presets[cfg.preset] :: any
	local pad = preset.pad
	local onStation = Station.keepOut(cfg, ctx, path)
	-- How far from the centreline something stands at this spot (0 for
	-- nothing): the pad's wing, the station's site.
	local function siteExtent(side: number, along: number, withPad: boolean): number
		local need = 0
		if withPad and pad and pad.widthM > 0 and along >= pad.startM and along <= pad.startM + pad.lengthM then
			need = pad.widthM / 2
		end
		if cfg.station.enabled and along >= 0 and along <= totalM then
			local p = RoadNetwork.sample(path, along)
			local lat = 40
			while lat < 500 do
				if onStation(p.position + p.cframe.RightVector * ctx.s(side * lat)) then
					need = math.max(need, lat)
				end
				lat += 6
			end
		end
		return need
	end

	local fc = cfg.fence
	local fenceOn = fc.enabled
	local roadEdgeM = RoadNetwork.layout(path, ctx).totalM / 2 + cfg.road.shoulderWidthM + cfg.road.kerbWidthM
	local fenceStartM = roadStartM - (fc.behindStartM + 10)
	local fenceCount = math.floor((fc.endM - fenceStartM) / STEP) + 2

	-- The fence line, both sides: fromRoadEdgeM past the road edge, pushed
	-- out behind the station (not the pad: its wing is well inside) and
	-- eased back.
	local fence: { [number]: { number } } = {}
	for _, side in { -1, 1 } do
		local line = table.create(fenceCount, roadEdgeM + fc.fromRoadEdgeM)
		if fenceOn then
			local fenceBlend = math.ceil(fc.clearanceBlendM / STEP)
			for i = 1, fenceCount do
				local a = fenceStartM + (i - 1) * STEP
				local extent = siteExtent(side, a, false)
				if extent > 0 then
					local want = extent + fc.clearanceGapM
					for j = math.max(1, i - fenceBlend), math.min(fenceCount, i + fenceBlend) do
						local t = smoothstep(math.abs(j - i) * STEP / fc.clearanceBlendM)
						local v = want - (want - (roadEdgeM + fc.fromRoadEdgeM)) * t
						if v > line[j] then
							line[j] = v
						end
					end
				end
			end
		end
		fence[side] = line
	end

	local function fenceAt(side: number, along: number): number
		local s = if side >= 0 then 1 else -1
		local x = math.clamp((along - fenceStartM) / STEP + 1, 1, fenceCount)
		local i = math.floor(x)
		local j = math.min(i + 1, fenceCount)
		local l = fence[s]
		return l[i] + (l[j] - l[i]) * (x - i)
	end

	-- The mounds: a random field over all the sand between the flat strip
	-- beside the road and the fence, both sides and behind the start line.
	-- Every mound a different length, height and width, turned a little;
	-- denser in some stretches and thin in others (a slow noise), leaving
	-- bays of flat sand. Each keeps its whole visible rim out of the flat
	-- strip, clear of the fence, and clear of the station.
	local mounds: { Mound } = {}
	local BUCKET = 40
	local buckets: { [number]: { Mound } } = {}
	-- The same again cut across the road too, for the height at a spot: it is
	-- asked 2.5 million times, and a strip's list holds every mound from one
	-- fence to the other. Each list keeps the order they were laid in, so the
	-- sum comes out the same to the last digit.
	local cells: { [number]: { [number]: { Mound } } } = {}
	local maxReach, capReach = 0, 0
	local function between(range: { number }): number
		return rng:NextNumber(range[1], range[2])
	end

	-- Raw summed height of the mounds placed so far.
	local function sumAt(along: number, lateral: number): number
		local strip = cells[math.floor(along / BUCKET)]
		local list = strip and strip[math.floor(lateral / BUCKET)]
		if not list then
			return 0
		end
		local sum = 0
		for _, m in list do
			local dl = lateral - m.lateral
			if dl < m.reach and dl > -m.reach then
				sum += moundHeight(m, along - m.along, dl)
			end
		end
		return sum
	end

	-- A spot as a world position, straight on past either end of the road.
	local function world(along: number, lateral: number): Vector3
		local f = RoadNetwork.frame(path, ctx, along)
		return f.Position + f.RightVector * ctx.s(lateral)
	end

	local f = b.field
	local fenceFar = roadEdgeM + fc.fromRoadEdgeM
	-- The city and the circle of fence round it (WorldConfig.fence.city), in
	-- road coordinates. Past the road's end those run straight on, so a
	-- distance out there is a plain distance.
	local cityOn = fenceOn and fc.city.enabled and CityConfig.enabled
	local cityAlong, cityLateral, cityRadiusM = 0, 0, 0
	local cityHalfAlong, cityHalfLateral = 0, 0
	local cityCentre: Vector3? = nil
	local junctionM = fc.endM
	if cityOn then
		cityHalfLateral = CityConfig.blocksX * CityConfig.blockM / 2
		cityHalfAlong = CityConfig.blocksZ * CityConfig.blockM / 2
		local centre = Vector3.new(ctx.s(CityConfig.originM.x + cityHalfLateral), ctx.surfaceY - ctx.s(cfg.ground.dropM), ctx.s(CityConfig.originM.z - cityHalfAlong))
		cityCentre = centre
		cityAlong, cityLateral = Relief.roadCoords(ctx, path, centre)
		local sideMax = math.max(fenceAt(-1, fc.endM), fenceAt(1, fc.endM))
		cityRadiusM = math.max(
			fc.city.radiusM,
			math.sqrt(cityHalfAlong * cityHalfAlong + cityHalfLateral * cityHalfLateral) + fc.city.clearM,
			sideMax + math.abs(cityLateral) + 40
		)
		junctionM = math.huge
		for _, side in { -1, 1 } do
			local d = side * fenceAt(side, fc.endM) - cityLateral
			junctionM = math.min(junctionM, cityAlong - math.sqrt(math.max(0, cityRadiusM * cityRadiusM - d * d)))
		end
		-- The dunes run on round the city, out to the far side of the circle.
		endM = cityAlong + cityRadiusM
	end

	-- Metres out of the flat strip (negative inside it), round a rounded
	-- corner into its run behind the start line. With a city it stops at
	-- the city, whose own margin takes over.
	local function outOfStrip(along: number, latAbs: number): number
		if cityOn and along > cityAlong then
			return math.huge
		end
		if along >= startM - b.capNearM then
			return latAbs - b.nearM
		end
		local back = startM - b.capNearM - along
		local out = latAbs - b.nearM
		return if out > 0 then math.sqrt(back * back + out * out) else back
	end
	-- Metres outside the city's grid and its margin (negative inside).
	local function outOfCity(along: number, lateral: number): number
		if not cityOn then
			return math.huge
		end
		local da = math.abs(along - cityAlong) - (cityHalfAlong + b.cityMarginM)
		local dl = math.abs(lateral - cityLateral) - (cityHalfLateral + b.cityMarginM)
		if da > 0 and dl > 0 then
			return math.sqrt(da * da + dl * dl)
		end
		return math.max(da, dl)
	end
	local function clearOf(along: number, lateral: number): number
		return math.min(outOfStrip(along, math.abs(lateral)), outOfCity(along, lateral))
	end
	-- Metres inside the fence (negative outside it): the corridor, closed at
	-- the junction, and the city circle.
	local function insideFence(along: number, lateral: number): number
		local latAbs = math.abs(lateral)
		if not fenceOn then
			return fenceFar - latAbs
		end
		local corridor = math.min(fenceAt(lateral, along) - latAbs, along - startM + fc.behindStartM)
		if cityOn then
			corridor = math.min(corridor, junctionM - along)
			local da, dl = along - cityAlong, lateral - cityLateral
			return math.max(corridor, cityRadiusM - math.sqrt(da * da + dl * dl))
		end
		return corridor
	end

	local behindM = if fenceOn then fc.behindStartM + f.pastFenceM else b.capNearM + 300
	local fromAlong = -behindM
	local toAlong = endM
	-- Rim points (at half the sink, like the placement) round a mound, grown
	-- by `grow` metres: the whole visible mound lies inside them.
	local RIM_POINTS = 24
	local function fits(m: Mound): boolean
		local rim = rimFraction(m.height, sinkM * 0.5)
		for k = 0, RIM_POINTS - 1 do
			local t = k / RIM_POINTS * 2 * math.pi
			local cu, sv = math.cos(t), math.sin(t)
			local u = cu * m.halfLength * rim
			local vBase = if sv > 0 then m.far else m.near
			for _, grow in { 0, b.clearanceGapM } do
				local uu = u + cu * grow
				local vv = sv * (vBase * rim + grow)
				local a = m.along + uu * m.ax + vv * m.nx
				local l = m.lateral + uu * m.al + vv * m.nl
				if grow == 0 then
					-- Out of the flat strip beside the road (and its run on
					-- behind the start line) and the city's margin, no more
					-- than pastFenceM over the fence (the fence runs over the
					-- dunes).
					if clearOf(a, l) < 0 then
						return false
					end
					if a < fromAlong or a > toAlong + (if cityOn then f.pastFenceM else b.endTaperM) then
						return false
					end
					if insideFence(a, l) < -f.pastFenceM then
						return false
					end
				elseif cfg.station.enabled and a > 0 and a < totalM and onStation(world(a, l)) then
					return false
				end
			end
		end
		return true
	end

	local function keep(m: Mound)
		table.insert(mounds, m)
		for kb = math.floor((m.along - m.reach) / BUCKET), math.floor((m.along + m.reach) / BUCKET) do
			local list = buckets[kb]
			if not list then
				list = {}
				buckets[kb] = list
			end
			table.insert(list, m)
			local strip = cells[kb]
			if not strip then
				strip = {}
				cells[kb] = strip
			end
			for kl = math.floor((m.lateral - m.reach) / BUCKET), math.floor((m.lateral + m.reach) / BUCKET) do
				local cell = strip[kl]
				if not cell then
					cell = {}
					strip[kl] = cell
				end
				table.insert(cell, m)
			end
		end
		maxReach = math.max(maxReach, math.abs(m.lateral) + m.reach)
	end

	local sideFar = math.max(fenceFar, math.abs(cityLateral) + cityRadiusM) + f.pastFenceM
	-- Sand the mounds may use, roughly: the fenced ground less the flat
	-- strip and the city.
	local usableKm2 = (math.min(toAlong, junctionM) - fromAlong) * 2 * fenceFar - (math.min(toAlong, junctionM) + b.capNearM) * 2 * b.nearM
	if cityOn then
		usableKm2 += math.pi * cityRadiusM * cityRadiusM * 0.75 - (2 * cityHalfAlong + 2 * b.cityMarginM) * (2 * cityHalfLateral + 2 * b.cityMarginM)
	end
	local areaKm2 = usableKm2 / 1e6
	local target = math.floor(areaKm2 * f.perKm2)
	local function lay(target: number, lastAlong: number)
		local attempts = target * 12
		local placed = 0
		while placed < target and attempts > 0 do
			attempts -= 1
			local along = rng:NextNumber(fromAlong, lastAlong)
			local lateral = rng:NextNumber(-sideFar, sideFar)
			if insideFence(along, lateral) < -f.pastFenceM or clearOf(along, lateral) < 0 then
				continue
			end
			-- Patchiness: where the slow noise is low, most tries are thrown away.
			local patch = math.noise(along / f.patchWavelengthM, lateral / f.patchWavelengthM, seedWander) * 2 + 0.5
			if rng:NextNumber() > math.clamp(patch, f.minDensity, 1) then
				continue
			end
			local halfLength = between(b.lengthM) / 2
			local height = b.heightM[1] + (b.heightM[2] - b.heightM[1]) * rng:NextNumber() ^ 1.4
			local k = math.sqrt(height / b.heightM[2]) -- low ones are smaller all round
			local near, far = between(b.nearSpreadM) * (0.6 + 0.4 * k), between(b.farSpreadM) * (0.6 + 0.4 * k)
			halfLength *= 0.6 + 0.4 * k
			-- Mostly lined up with a slow drift (the wind), each a little off it.
			local yaw = math.rad(b.yawDeg) * math.clamp(math.noise(along / 700, lateral / 700, seedYaw) * 2 + rng:NextNumber(-0.6, 0.6), -1, 1)
			local c, s = math.cos(yaw), math.sin(yaw)
			local side = if lateral >= 0 then 1 else -1
			local m: Mound
			if along < startM - b.capNearM and math.abs(lateral) < b.nearM + 40 then
				-- Behind the road's beginning: long axis across, the gentle side facing it.
				m = { along = along, lateral = lateral, ax = -s, al = c, nx = -c, nl = -s, halfLength = halfLength, near = near, far = far, height = height, reach = math.max(halfLength, near, far) }
			else
				m = { along = along, lateral = lateral, ax = c, al = s, nx = -s * side, nl = c * side, halfLength = halfLength, near = near, far = far, height = height, reach = math.max(halfLength, near, far) }
			end
			-- Not stacked on another: overlapping tails are fine, a mound on a
			-- mound's shoulder is a lump.
			if sumAt(along, lateral) > f.maxOverlapM or not fits(m) then
				continue
			end
			keep(m)
			placed += 1
		end
	end
	lay(target, toAlong)
	if roadStartM < 0 then
		-- The old road: open the ground behind the start line, take out the
		-- mounds that would lie across it, and lay its own.
		startM = roadStartM
		local first = mounds
		mounds, buckets, cells, maxReach = {}, {}, {}, 0
		for _, m in first do
			if m.along > 0 or fits(m) then
				keep(m)
			end
		end
		fromAlong = startM - behindM
		local oldKm2 = ((behindM - startM) * 2 * fenceFar - (b.capNearM - startM) * 2 * b.nearM) / 1e6
		local there = 0
		for _, m in mounds do
			if m.along < 0 then
				there += 1
			end
		end
		lay(math.max(0, math.floor(oldKm2 * f.perKm2) - there), 0)
	end
	for _, m in mounds do
		capReach = math.max(capReach, startM - (m.along - m.reach))
	end

	-- The light waves under the mounds: from a wandering start line just
	-- past the flat strip, long low crests turned off the road run over all
	-- the sand, under the fence and on beyond it, so once the dunes begin the
	-- ground never goes back to dead flat. They keep full height to
	-- pastFenceM - fadeM beyond the fence (the fence runs over them) and ease
	-- out by pastFenceM. They rise from nothing over rampM,
	-- flush, and sink away before the city. Round the station they fade in
	-- the terrain pass, which has the world position.
	local wv = b.waves
	local wavesOn = wv.enabled
	local fenceMax = 0
	for _, line in fence do
		for _, v in line do
			fenceMax = math.max(fenceMax, v)
		end
	end
	local seedWave = (seed % 823) / 23
	-- The farthest along the road any dune reaches.
	local farAlongM = endM + (if wavesOn then wv.pastFenceM else f.pastFenceM)
	local cosA, sinA = math.cos(math.rad(wv.angleDeg)), math.sin(math.rad(wv.angleDeg))
	local function waveAt(along: number, lateral: number): number
		if not wavesOn or along > farAlongM then
			return 0
		end
		-- (Nothing this near the road, whatever the wander: most of what is asked.)
		local clear = clearOf(along, lateral)
		if clear <= 0 then
			return 0
		end
		local wander = math.clamp(math.noise(along / wv.startWanderWavelengthM, lateral / wv.startWanderWavelengthM, seedWave + 5.3) + 0.5, 0, 1)
		local wIn = smoothstep((clear - wander * wv.startWanderM) / wv.rampM)
		if wIn <= 0 then
			return 0
		end
		local wOut = smoothstep((insideFence(along, lateral) + wv.pastFenceM) / wv.fadeM)
		if wOut <= 0 then
			return 0
		end
		local u = along * cosA + lateral * sinA
		local v = lateral * cosA - along * sinA
		local n = math.noise(u / wv.crestLengthM, v / wv.spacingM, seedWave)
			+ math.noise(u / (wv.crestLengthM * 0.5), v / (wv.spacingM * 0.5), seedWave + 9.7) * wv.detail
		local h = wv.baseM + wv.amplitudeM * math.clamp(n + 0.5, 0, 1.2)
		local taper = if cityOn then 1 else 1 - smoothstep((along - (endM - b.endTaperM)) / math.max(b.endTaperM, 1))
		return h * wIn * wOut * taper
	end
	if wavesOn then
		maxReach = math.max(maxReach, fenceMax + wv.pastFenceM, math.abs(cityLateral) + cityRadiusM + wv.pastFenceM)
		capReach = math.max(capReach, fc.behindStartM + wv.pastFenceM)
	end


	-- Whether any dune comes within radius metres of a spot: a mound, or
	-- the waves.
	local function anyNear(along: number, lateral: number, radius: number): boolean
		if wavesOn and along - radius < farAlongM
			and clearOf(along, lateral) + radius > 0
			and insideFence(along, lateral) + wv.pastFenceM + radius > 0
		then
			return true
		end
		for kb = math.floor((along - radius) / BUCKET), math.floor((along + radius) / BUCKET) do
			local list = buckets[kb]
			if list then
				for _, m in list do
					if math.abs(along - m.along) < m.reach + radius and math.abs(lateral - m.lateral) < m.reach + radius then
						return true
					end
				end
			end
		end
		return false
	end

	local shoulder, ceiling = b.overlapM[1], b.overlapM[2]
	local function moundAt(along: number, lateral: number): number
		if along > farAlongM then
			return 0
		end
		local sum = sumAt(along, lateral)
		if sum <= 0 then
			return 0
		end
		-- Where mounds overlap, their heights add, eased toward a ceiling
		-- past a shoulder (smoothly: same slope either side of it) so two
		-- tall ones make a broad hill rather than a spike.
		if sum > shoulder then
			sum = shoulder + (ceiling - shoulder) * math.tanh((sum - shoulder) / (ceiling - shoulder))
		end
		-- Sunk away before the city, when there is no circle to run round it.
		if cityOn then
			return sum
		end
		return sum * (1 - smoothstep((along - (endM - b.endTaperM)) / math.max(b.endTaperM, 1)))
	end
	local function layersAt(along: number, lateral: number): (number, number)
		return moundAt(along, lateral), waveAt(along, lateral)
	end
	local function heightAt(along: number, lateral: number): number
		return moundAt(along, lateral) + waveAt(along, lateral)
	end

	local border: Border = {
		enabled = r.enabled and b.enabled,
		heightAt = heightAt,
		layersAt = layersAt,
		sinkM = sinkM,
		roadEdgeM = roadEdgeM,
		nearM = b.nearM,
		capNearM = b.capNearM,
		endM = endM,
		maxReachM = maxReach,
		capReachM = capReach,
		moundCount = #mounds,
		insideFence = insideFence,
		clearOf = clearOf,
		startM = roadStartM,
		cityCentre = cityCentre,
		cityRadiusM = cityRadiusM,
		junctionM = junctionM,
		farAlongM = farAlongM,
		anyNear = anyNear,
		fenceEnabled = fenceOn,
		fenceAt = fenceAt,
		fenceBehindM = fc.behindStartM,
		fenceEndM = fc.endM,
	}
	borders[path] = border
	return border
end

-- One chunk worked out and not yet written: its voxel tables, by how many
-- voxels tall it is, kept from chunk to chunk (the engine copies what it is
-- handed). `held` is what each layer of a kept table holds throughout, when
-- it is all one thing: 1 under the whole surface, 0 over all of it.
export type Slot = {
	ny: number,
	from: Vector3,
	to: Vector3,
	fills: { [number]: { { { number } } } },
	held: { [number]: { number } },
}
export type Survey = {
	count: number, -- chunks, nearest the spawn first
	near: number, -- of those, within cfg.build.nearM of it
	shape: (index: number, slot: Slot) -> boolean,
	write: (slot: Slot) -> (),
	tallest: { [number]: number },
	hummocks: { Hummock },
	rng: Random,
	groundY: number,
	border: Border,
	borderSeconds: number,
}

function Relief.slot(): Slot
	return { ny = 0, from = Vector3.zero, to = Vector3.zero, fills = {}, held = {} }
end

-- The terrain's whole shape, ready to be worked out a chunk at a time, by
-- whoever asks: this module's own loop, or a worker (ReliefWorker) with the
-- same config in a memory of its own. Touches nothing in the world, so a
-- worker may call it and `shape` in the parallel phase. `bay`: where players
-- stand.
function Relief.survey(cfg: Config, ctx: Context, path: Path, bay: Vector3?): Survey
	local r = cfg.relief
	local b = r.berm
	local rng = Build.rng(r.seed)
	local totalM = RoadNetwork.lengthM(path)
	local groundY = ctx.surfaceY - ctx.s(cfg.ground.dropM)
	local borderClock = os.clock()
	local border = Relief.border(cfg, ctx, path)
	borderClock = os.clock() - borderClock
	local dunesOn = border.enabled

	-- Everything below is in studs unless it ends in M.
	local sink = ctx.s(r.sinkM)
	local shell = ctx.s(r.shellM)
	local innerGap = ctx.s(r.innerGapM)
	local feather = ctx.s(r.featherM)

	-- Where the drivable surface ends: the carriageway's shoulder, or the
	-- transition pad's wing (with its tapers) beside the spawn bay. The sand
	-- starts past this, so the pad is never buried.
	local preset = cfg.presets[cfg.preset] :: any
	local pad = preset.pad
	local vergeM = cfg.road.shoulderWidthM + cfg.road.kerbWidthM
	local padTaper = cfg.road.padTaperM
	local vergeStuds = ctx.s(vergeM)
	local function edgeStuds(halfWidth: number, along: number): number
		-- The carriageway's half width stops at the lane edge; the shoulder
		-- and kerb are outside it.
		halfWidth += vergeStuds
		if not pad or pad.widthM <= 0 then
			return halfWidth
		end
		local padEnd = pad.startM + pad.lengthM
		local t = 0
		if along >= pad.startM and along <= padEnd then
			t = 1
		elseif along < pad.startM and along > pad.startM - padTaper then
			t = (along - (pad.startM - padTaper)) / padTaper
		elseif along > padEnd and along < padEnd + padTaper then
			t = 1 - (along - padEnd) / padTaper
		end
		return math.max(halfWidth, halfWidth + (ctx.s(pad.widthM / 2 + vergeM) - halfWidth) * t)
	end
	-- The station's forecourt stays on the plane: the sand thins to nothing
	-- at its keep-out rectangle.
	local stationDistance = Station.keepOutDistance(cfg, ctx, path)

	-- Hummocks on the floor, placed first so a chunk can ask which ones
	-- touch it. Never on a dune: they would read as lumps on its face.
	local hummocks: { Hummock } = {}
	local hm = r.hummocks
	for _ = 1, math.floor(totalM / 1000 * hm.perKm) do
		for _, side in { -1, 1 } do
			local along = rng:NextNumber(0, totalM)
			local p = RoadNetwork.sample(path, along)
			local radius = ctx.s(rng:NextNumber(hm.minRadiusM, hm.maxRadiusM))
			local inner = edgeStuds(p.halfWidth, along) + innerGap + radius
			local outer = ctx.s(border.nearM) - radius
			if outer > inner then
				local pos = p.position + p.cframe.RightVector * (side * rng:NextNumber(inner, outer))
				if stationDistance(pos) > ctx.mps * radius + r.featherM then
					table.insert(hummocks, { x = pos.X, z = pos.Z, r = radius, h = ctx.s(rng:NextNumber(hm.minHeightM, hm.maxHeightM)) })
				end
			end
		end
	end

	-- World bounding box of the strip, with room behind the start line for
	-- the cap.
	local reach = ctx.s(border.maxReachM)
	local behind = ctx.s(border.capReachM)
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge
	local first = path[1]
	local last = path[#path]
	local ahead = ctx.s(math.max(0, border.farAlongM - totalM))
	for _, pos in { first.position - first.cframe.LookVector * behind, last.position + last.cframe.LookVector * ahead } do
		minX, maxX = math.min(minX, pos.X - reach), math.max(maxX, pos.X + reach)
		minZ, maxZ = math.min(minZ, pos.Z - reach), math.max(maxZ, pos.Z + reach)
	end
	for _, p in path do
		minX, maxX = math.min(minX, p.position.X - reach), math.max(maxX, p.position.X + reach)
		minZ, maxZ = math.min(minZ, p.position.Z - reach), math.max(maxZ, p.position.Z + reach)
	end

	-- How far from the station's site anything still changes for it: the
	-- feather in from its edge, and the ramp its waves ease out over.
	local stationReachM = math.max(r.featherM, b.clearanceGapM + b.waves.rampM) + 1

	local chunk = r.chunkStuds
	local n = chunk // VOXEL
	local surfaces = table.create(n) -- reused per chunk: [ix][iz] = surface Y, or -math.huge
	for ix = 1, n do
		surfaces[ix] = table.create(n)
	end
	local tallest = { [-1] = 0, [1] = 0 } -- the steepest crest from the road, rise over distance
	local GRID = VOXEL * 2
	local grid = table.create(n // 2 + 1) -- reused per chunk: [gx][gz] = height above the sunk base, studs
	for gx = 0, n // 2 do
		grid[gx] = table.create(n // 2 + 1, 0)
	end

	-- The road's points as plain numbers, and the ones a chunk could be
	-- nearest to (reused per chunk).
	local px, pz = table.create(#path), table.create(#path)
	for i, p in path do
		px[i], pz[i] = p.position.X, p.position.Z
	end
	local candX: { number }, candZ: { number } = {}, {}
	-- The voxel tables, by how many voxels tall the chunk is. The engine
	-- copies what it is handed, and a voxel of sand with nothing in it is air
	-- (measured 2027-01-02), so one material table serves them all.
	local function cube(ny: number, v: any): { { { any } } }
		local out = table.create(n)
		for ix = 1, n do
			local col = table.create(ny)
			for iy = 1, ny do
				col[iy] = table.create(n, v)
			end
			out[ix] = col
		end
		return out
	end
	local sandOf: { [number]: any } = {}
	-- Nearest the spawn first. The build runs with players already in the
	-- server (a solo tester's join is what starts it), so the sand they are
	-- standing on should be the first to take its final shape, not the last.
	local origins: { Vector3 } = {}
	do
		local x = math.floor(minX / chunk) * chunk
		while x < maxX do
			local z = math.floor(minZ / chunk) * chunk
			while z < maxZ do
				table.insert(origins, Vector3.new(x, 0, z))
				z += chunk
			end
			x += chunk
		end
		-- The bay, where players stand (the start line until 2026-12-16,
		-- which has been 1.3 km from the spawn since the pad moved).
		local spawn = bay or path[1].position
		local function d2(o: Vector3): number
			local dx, dz = o.X + chunk / 2 - spawn.X, o.Z + chunk / 2 - spawn.Z
			return dx * dx + dz * dz
		end
		table.sort(origins, function(a, b)
			return d2(a) < d2(b)
		end)
	end
	local near = 0
	do
		local spawn = bay or path[1].position
		local within = ctx.s(cfg.build.nearM)
		for _, o in origins do
			if Vector2.new(o.X + chunk / 2 - spawn.X, o.Z + chunk / 2 - spawn.Z).Magnitude > within then
				break
			end
			near += 1
		end
	end
	-- Works one chunk out into `slot`; false when there is no dune in it.
	local function shape(index: number, slot: Slot): boolean
		local origin = origins[index]
		local cx, cz = origin.X, origin.Z
		-- Path points this chunk could be nearest to: none further from
		-- its centre than the nearest one plus the chunk's width. Scanning
		-- only these per column keeps the lateral distance exact through
		-- a curve, where one frame for the whole chunk would step.
		local candidates: { PathPoint } = {}
		local ccx, ccz = cx + chunk / 2, cz + chunk / 2
		local centreAt, centreD = 1, math.huge
		for i = 1, #px do
			local dx, dz = px[i] - ccx, pz[i] - ccz
			local d = dx * dx + dz * dz
			if d < centreD then
				centreAt, centreD = i, d
			end
		end
		local centreBest = path[centreAt]
		local span = math.sqrt(centreD) + chunk * 1.42 + VOXEL
		-- Only where a mound is near: most of the sand is flat.
		local cRel = Vector3.new(ccx - centreBest.position.X, 0, ccz - centreBest.position.Z)
		local cAlong = centreBest.distanceM + cRel:Dot(centreBest.cframe.LookVector) * ctx.mps
		local cLateral = cRel:Dot(centreBest.cframe.RightVector) * ctx.mps
		if dunesOn and math.sqrt(centreD) < reach + behind and border.anyNear(cAlong, cLateral, chunk * 0.71 * ctx.mps + 20) then
			table.clear(candX)
			table.clear(candZ)
			for i = 1, #px do
				local dx, dz = px[i] - ccx, pz[i] - ccz
				if dx * dx + dz * dz < span * span then
					table.insert(candidates, path[i])
					table.insert(candX, px[i])
					table.insert(candZ, pz[i])
				end
			end
		end
		local hint = 1
		-- The station only matters where its keep-out could touch the chunk.
		local stationNear = #candidates > 0
			and stationDistance(Vector3.new(ccx, groundY, ccz)) < stationReachM + chunk * 0.71 * ctx.mps

		local lo, hi = math.huge, -math.huge
		local bare = 0 -- columns with no dune
		if #candidates > 0 then
			local touching: { Hummock } = {}
			for _, h in hummocks do
				if h.x + h.r > cx and h.x - h.r < cx + chunk and h.z + h.r > cz and h.z - h.r < cz + chunk then
					table.insert(touching, h)
				end
			end

			-- Heights on a grid two voxels apart (shared along chunk
			-- edges, so neighbours agree), each column interpolated
			-- between its four: the dunes are smooth at that scale, and
			-- the height function is most of the cost of the pass.
			local g = n // 2
			for gx = 0, g do
				local wx = cx + gx * GRID
				local grow = grid[gx]
				for gz = 0, g do
					local wz = cz + gz * GRID
					-- The nearest candidate, walked downhill from the last
					-- point's: distance along the road to a point is
					-- one-dipped, and neighbouring points share a nearest.
					local bestD = dist2(candX, candZ, hint, wx, wz)
					while hint > 1 and dist2(candX, candZ, hint - 1, wx, wz) < bestD do
						hint -= 1
						bestD = dist2(candX, candZ, hint, wx, wz)
					end
					while hint < #candidates and dist2(candX, candZ, hint + 1, wx, wz) < bestD do
						hint += 1
						bestD = dist2(candX, candZ, hint, wx, wz)
					end
					local best = candidates[hint]
					local relX, relZ = wx - candX[hint], wz - candZ[hint]
					local right, look = best.cframe.RightVector, best.cframe.LookVector
					local lateral = relX * right.X + relZ * right.Z
					local latAbs = math.abs(lateral)
					local along = best.distanceM + (relX * look.X + relZ * look.Z) * ctx.mps
					local behindStart = (border.startM - along) / ctx.mps -- studs behind the road's beginning (negative ahead of it)

					local moundM, waveM = 0, 0
					if dunesOn then
						moundM, waveM = border.layersAt(along, lateral * ctx.mps)
					end
					local duneM = moundM + waveM
					local value = 0
					if duneM > 0 then
						-- Distance in from the strip's inner edge: the shoulder,
						-- or behind the start line where there is no road. Past
						-- the road's end there is no shoulder; the city's margin
						-- (in the height function) keeps the sand off it.
						local innerD = if along > totalM then math.huge else latAbs - (edgeStuds(best.halfWidth, along) + innerGap)
						if behindStart > 0 then
							innerD = math.max(innerD, behindStart - innerGap)
						end
						if innerD > 0 then
							local stationM = if stationNear then stationDistance(Vector3.new(wx, groundY, wz)) else math.huge
							innerD = math.min(innerD, ctx.s(stationM))
							-- The waves ease out round the station's site.
							if waveM > 0 then
								duneM = moundM + waveM * smoothstep((stationM - b.clearanceGapM) / b.waves.rampM)
							end
							local floor = 0
							for _, h in touching do
								local dx, dz = wx - h.x, wz - h.z
								local d2 = dx * dx + dz * dz
								if d2 < h.r * h.r then
									local t = 1 - d2 / (h.r * h.r)
									floor += h.h * t * t
								end
							end
							-- The feather is only a safety for the pad and the
							-- station; the dunes are faded out well before either.
							value = (floor + ctx.s(duneM)) * math.clamp(innerD / feather, 0, 1)
							if along >= border.startM and along <= totalM and value - sink > 0 then
								local eyeM = 1.5
								local rise = ((value - sink) * ctx.mps - eyeM) / math.max(latAbs * ctx.mps, 1)
								local side = if lateral >= 0 then 1 else -1
								tallest[side] = math.max(tallest[side], rise)
							end
						end
					end
					grow[gz] = value
				end
			end

			-- Terrain is the dunes and nothing else: the flat sand between
			-- the road and them is the desert plane itself, so it is dead
			-- flat and the same sand. Sunk sinkM, so a mound breaks the
			-- plane where its slope has already begun: a surface only just
			-- above the plane renders as a voxel-high ledge.
			for ix = 1, n do
				local srow = surfaces[ix]
				local fx = (ix - 0.5) / 2
				local gx0 = math.floor(fx)
				local tx = fx - gx0
				local row0, row1 = grid[gx0], grid[gx0 + 1]
				for iz = 1, n do
					local fz = (iz - 0.5) / 2
					local gz0 = math.floor(fz)
					local tz = fz - gz0
					local a0 = row0[gz0] + (row0[gz0 + 1] - row0[gz0]) * tz
					local a1 = row1[gz0] + (row1[gz0 + 1] - row1[gz0]) * tz
					local value = a0 + (a1 - a0) * tx
					local surface = -math.huge
					if value > 0 then
						surface = groundY - sink + value
						lo, hi = math.min(lo, surface), math.max(hi, surface)
					else
						bare += 1
					end
					srow[iz] = surface
				end
			end
		end

		if hi == -math.huge then
			return false
		end
		-- Every chunk writes down to the same depth. A per-chunk floor
		-- left the voxels under neighbouring chunks different, and the
		-- smoothing drew a seam up the dune face at every chunk edge.
		local yLo = math.floor((groundY - sink - shell) / VOXEL) * VOXEL
		local yHi = math.ceil((hi + VOXEL) / VOXEL) * VOXEL
		local ny = (yHi - yLo) // VOXEL
		local fill, held = slot.fills[ny], slot.held[ny]
		if not fill then
			fill, held = cube(ny, 0), table.create(ny, 0)
			slot.fills[ny], slot.held[ny] = fill, held
		end
		for iy = 1, ny do
			-- Terrain renders a column's surface half a voxel above
			-- where its occupancy says (measured: filling to t
			-- draws the top at t + 2 studs, exactly, on flats), so
			-- fill to half a voxel under the surface wanted. The
			-- old berm stood 0.56 m proud everywhere, which is
			-- the ledge its foot always had.
			local foot = yLo + (iy - 1) * VOXEL + VOXEL / 2
			local whole = if bare == 0 and (lo - foot) / VOXEL >= 1 then 1 elseif hi <= foot then 0 else -1
			if whole >= 0 then
				if held[iy] ~= whole then
					for ix = 1, n do
						local row = fill[ix][iy]
						for iz = 1, n do
							row[iz] = whole
						end
					end
				end
			else
				for ix = 1, n do
					local row, srow = fill[ix][iy], surfaces[ix]
					for iz = 1, n do
						local occ = (srow[iz] - foot) / VOXEL
						row[iz] = if occ <= 0 then 0 elseif occ >= TOP then 1 else (math.max(1, math.floor(occ * 256 + 0.5)) + 0.5) / 255
					end
				end
			end
			held[iy] = whole
		end
		slot.ny = ny
		slot.from, slot.to = Vector3.new(cx, yLo, cz), Vector3.new(cx + chunk, yHi, cz + chunk)
		return true
	end
	-- Writes it. In the serial phase only, in a worker.
	local function write(slot: Slot)
		local ny = slot.ny
		local sand = sandOf[ny]
		if not sand then
			sand = cube(ny, Enum.Material.Sand)
			sandOf[ny] = sand
		end
		-- (The channels call, not WriteVoxels: 0.15 ms a chunk against
		-- 0.60, measured 2027-01-02.)
		Workspace.Terrain:WriteVoxelChannels(Region3.new(slot.from, slot.to), VOXEL, {
			SolidMaterial = sand,
			SolidOccupancy = slot.fills[ny],
		})
	end

	return {
		count = #origins,
		near = near,
		shape = shape,
		write = write,
		tallest = tallest,
		hummocks = hummocks,
		rng = rng,
		groundY = groundY,
		border = border,
		borderSeconds = borderClock,
	}
end

-- Hands the terrain to `n` workers, each every n-th chunk, and waits for them.
-- Returns the chunks they wrote, the shares that came to nothing (for the
-- caller to do itself) and the seconds of work they did between them.
function Relief.share(cfg: Config, bay: Vector3?, n: number, rushUntil: number, tallest: { [number]: number }): (number, { number }, number)
	local actors: { Actor } = {}
	for i = 1, n do
		local actor = Instance.new("Actor")
		actor.Name = `ReliefActor{i}`
		local worker = script.Parent.ReliefWorker:Clone()
		worker.Parent = actor
		actor.Parent = script
		actors[i] = actor
	end
	local sent: { [Actor]: boolean } = {}
	-- Stalled is so many seconds AND so many frames without a step: a server
	-- (or Studio) frozen for twenty seconds has not had a worker stop.
	local moved, frames = os.clock(), 0
	local before = -1
	while os.clock() - moved < cfg.build.workerStallSeconds or frames < 120 do
		frames += 1
		local done, steps = 0, 0
		for i, actor in actors do
			if not sent[actor] and actor:GetAttribute("Ready") then
				sent[actor] = true
				actor:SendMessage("Shape", i, n, bay, rushUntil)
			end
			steps += (actor:GetAttribute("Steps") :: number?) or 0
			if actor:GetAttribute("Done") then
				done += 1
			end
		end
		if done == n then
			break
		end
		if steps ~= before then
			before, moved, frames = steps, os.clock(), 0
		end
		task.wait()
	end
	local chunks, worked = 0, 0
	local left: { number } = {}
	for i, actor in actors do
		if actor:GetAttribute("Done") then
			chunks += actor:GetAttribute("Done") :: number
			for _, side in { -1, 1 } do
				tallest[side] = math.max(tallest[side], actor:GetAttribute(if side < 0 then "TallLeft" else "TallRight") :: number)
			end
		else
			warn(`[World] terrain worker {i} did not finish (ready {actor:GetAttribute("Ready") == true}, {actor:GetAttribute("Steps") or 0} turns); the server does its share itself`)
			table.insert(left, i)
		end
		worked += (actor:GetAttribute("Worked") :: number?) or 0
		actor:Destroy()
	end
	return chunks, left, worked
end

function Relief.build(cfg: Config, ctx: Context, path: Path, parent: Instance, deferred: boolean?): (number, number, number)
	local r = cfg.relief
	local b = r.berm
	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(Enum.Material.Sand, r.sandColor)
	terrain:SetMaterialColor(r.gravel.material, r.gravelColor)
	-- The dunes are the same sand as the desert plane: the plane's parts
	-- name the sand MaterialVariant, and terrain takes it through the base
	-- material override, so the grain and the tone carry straight across
	-- the dune's foot.
	if cfg.ground.sand.enabled and MaterialService:FindFirstChild(Materials.SAND) then
		local ok, err = pcall(function()
			MaterialService:SetBaseMaterialOverride(Enum.Material.Sand, Materials.SAND)
		end)
		if not ok then
			warn(`[World] could not give the terrain the sand variant ({err}); the dunes use stock sand`)
		end
	end

	local road = workspace:FindFirstChild("Road")
	local bayAt = road and road:GetAttribute("BayCFrame")
	local bay = if typeof(bayAt) == "CFrame" then bayAt.Position else nil
	local survey = Relief.survey(cfg, ctx, path, bay)
	local border, hummocks, rng, groundY = survey.border, survey.hummocks, survey.rng, survey.groundY
	local dunesOn = border.enabled
	local hm = r.hummocks

	-- While the first player is still at the loading screen the frames are
	-- nobody's: longer turns for the first rushSeconds.
	local began = os.clock()
	local rushUntil = began + (if deferred then cfg.build.rushSeconds else math.huge)
	local chunks, worked = 0, 0
	local tallest = survey.tallest
	local left: { number } = {} -- shares nobody has done
	local shares = 1
	if deferred and cfg.build.reliefWorkers > 1 and RunService:IsRunning() then
		shares = cfg.build.reliefWorkers
		local done
		done, left, worked = Relief.share(cfg, bay, shares, rushUntil, tallest)
		chunks += done
	else
		left = { 1 }
	end
	-- Alone: all of it in Edit's preview, and whatever a worker did not do.
	-- Roblox kills a script that never yields ("exhausted allowed execution
	-- time"), and an unfocused Studio or a busy server stretches the work, so
	-- the scheduler gets a frame every so often.
	local slot = Relief.slot()
	local lastYield = os.clock()
	for _, share in left do
		for i = share, survey.count, shares do
			if survey.shape(i, slot) then
				survey.write(slot)
				chunks += 1
			end
			local turn = if not deferred then 1.5 elseif os.clock() < rushUntil then cfg.build.rushYieldSeconds else cfg.build.deferredYieldSeconds
			if os.clock() - lastYield > turn then
				worked += os.clock() - lastYield
				task.wait()
				lastYield = os.clock()
			end
		end
	end
	if #left > 0 then
		worked += os.clock() - lastYield
	end
	if cfg.debug.report then
		print(string.format("[World] relief terrain: %.1f s of work in %.1f s (%d workers, %d shares done alone)", worked, os.clock() - began, if shares > 1 then shares else 0, #left))
	end

	-- Voxels written this frame are not raycastable until the next one, and
	-- the tufts below and Scatter after us both sit props on the surface.
	task.wait()

	local folder = Build.folder("Relief", parent)

	-- The invisible stop, only when there is no fence: short pieces along
	-- where the fence would be, then one across behind the start line. Queryable: a colliding part with CanQuery off
	-- is not honoured reliably, and nothing else raycasts out here.
	local walls = 0
	if dunesOn and not border.fenceEnabled then
		local wallH = ctx.s(b.wallHeightM)
		local piece = b.wallPieceM
		local function wall(cf: CFrame, width: number, length: number)
			Build.part({
				name = "BermWall",
				size = Vector3.new(width, wallH, length),
				cframe = cf,
				color = r.sandColor,
				parent = folder,
				collide = true,
				query = true,
				transparency = 1,
			})
			walls += 1
		end
		local capM = border.fenceBehindM
		local crestLat = { [-1] = 0, [1] = 0 }
		for _, side in { -1, 1 } do
			local along = border.startM - capM
			while along < border.endM do
				local mid = along + piece / 2
				local lat = border.fenceAt(side, mid)
				crestLat[side] = math.max(crestLat[side], if mid < border.startM then lat else 0)
				local f = RoadNetwork.frame(path, ctx, mid)
				local pos = f.Position + f.RightVector * ctx.s(side * lat)
				wall(CFrame.lookAt(Vector3.new(pos.X, groundY + wallH / 2, pos.Z), Vector3.new(pos.X, groundY + wallH / 2, pos.Z) + f.LookVector), ctx.s(1), ctx.s(piece + 1))
				along += piece
			end
		end
		-- Across behind the start line, joining the two side walls.
		local s = path[1]
		local centre = s.position - s.cframe.LookVector * ctx.s(capM)
		local widthM = crestLat[-1] + crestLat[1]
		local mid = centre + s.cframe.RightVector * ctx.s((crestLat[1] - crestLat[-1]) / 2)
		wall(CFrame.lookAt(Vector3.new(mid.X, groundY + wallH / 2, mid.Z), Vector3.new(mid.X, groundY + wallH / 2, mid.Z) + s.cframe.RightVector), ctx.s(1), ctx.s(widthM))
	end

	-- Scrub tufts on the hummocks: a nabkha is a bush that caught sand.
	local tufts = 0
	if AssetRegistry.hasProp("scrub") then
		local sc = cfg.scatter.scrub
		for _, h in hummocks do
			if rng:NextNumber() < hm.scrubChance then
				local top = Relief.surfaceY(Vector3.new(h.x, groundY, h.z)) or (groundY + h.h)
				local base = CFrame.new(h.x, top, h.z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
				local bush = AssetRegistry.place("scrub", base, rng:NextNumber(sc.minSizeM, sc.maxSizeM) / 2, ctx.mps, folder, false)
				if bush then
					local t = rng:NextNumber(-sc.colorVariation, sc.colorVariation)
					local color = if t < 0 then sc.color:Lerp(Color3.new(0, 0, 0), -t) else sc.color:Lerp(Color3.new(1, 1, 1), t)
					for _, part in bush:GetChildren() do
						if part:IsA("BasePart") then
							part.Color = color
						end
					end
					tufts += 1
				end
			end
		end
	end

	if cfg.debug.report and dunesOn then
		local sunSide = Dunes.sideSign(cfg, path)
		local sunDeg = math.deg(math.asin(math.clamp(Lighting:GetSunDirection().Y, -1, 1)))
		print(string.format(
			"[World] border dunes: %d mounds laid out in %.1f s; tallest crest %.1f deg above the driver's eye on the sun side, %.1f deg on the skyline side; sun at %.1f deg",
			border.moundCount,
			survey.borderSeconds,
			math.deg(math.atan(tallest[sunSide])),
			math.deg(math.atan(tallest[-sunSide])),
			sunDeg
		))
	end

	return chunks, tufts, walls
end

-- Height of the terrain surface under a position, or nil off the strip.
-- Scatter uses it to sit props on the relief instead of the plane.
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { Workspace.Terrain }
function Relief.surfaceY(pos: Vector3): number?
	local hit = Workspace:Raycast(pos + Vector3.new(0, 60, 0), Vector3.new(0, -120, 0), params)
	return if hit then hit.Position.Y else nil
end

return Relief
