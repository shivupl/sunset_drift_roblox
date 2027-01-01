--!strict
-- Road surface, markings, shoulders, kerbs, the parking bay and the ground
-- plane. Replaces the old RoadBuilder; the Phase 0 test road survives as the
-- "testRoad" preset so physics tuning still has its reference surface.
--
-- The road is generated from a waypoint list. A preset either supplies the
-- waypoints directly or supplies segment descriptors (straight, curve) that
-- expand into them. Everything downstream -- barriers, lamps, signs, scatter
-- -- places itself by sampling the path this module returns, so moving a
-- waypoint moves the whole world with it.
--
-- Two geometry decisions worth knowing about:
--
-- Merging. Consecutive path points whose headings agree within
-- straightThresholdDeg are emitted as ONE part, split only by the engine's
-- 2048 stud axis cap. A 2 km straight barrier is four parts, not fifty. On
-- Roblox, fewer parts beats fewer triangles.
--
-- Joints. Segments overlap only where the road actually turns. Overlapping on
-- a straight would put two coplanar top faces in the same place and z-fight;
-- on a curve the two faces meet at an angle, resolve cleanly, and the overlap
-- is what closes the wedge gap that would otherwise open on the outside edge.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Units = require(Shared.Units)
local CarConfig = require(Shared.CarConfig)
local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)

type Config = WorldConfig.Config
type Segment = WorldConfig.Segment
type Waypoint = WorldConfig.Waypoint

local RoadNetwork = {}

export type PathPoint = {
	position: Vector3, -- studs, on the road surface
	cframe: CFrame, -- at position, looking along the direction of travel
	halfWidth: number, -- studs
	distanceM: number, -- along the road from the start line; negative on the old road behind it
}
export type Path = { PathPoint }

export type Context = {
	cfg: Config,
	mps: number,
	s: (m: number) -> number, -- metres to studs
	world: Folder,
	surfaceY: number,
}

-- Heading convention: yaw 0 looks down -Z, matching the Phase 0 road. A
-- positive yaw turns right (+X), so a preset's direction = -1 turns left.
local function dirFromYaw(yaw: number): Vector3
	return Vector3.new(math.sin(yaw), 0, -math.cos(yaw))
end

--------------------------------------------------------------------------
-- Waypoints and the path
--------------------------------------------------------------------------

-- Expand segment descriptors into a waypoint list. Curves are chopped at
-- roughly curveSegmentM of arc; at a 400 m radius and 18 m steps the
-- polygonal road sits 10 cm inside the true arc, invisible on a 60 m width.
function RoadNetwork.expand(preset: WorldConfig.Preset, cfg: Config): { Waypoint }
	if preset.waypoints then
		return preset.waypoints
	end
	local out: { Waypoint } = {}
	local segments: { Segment } = preset.segments or {}
	local x, z, yaw = 0, 0, 0
	local width = if segments[1] then segments[1].widthM else 60
	-- The old road runs straight back from the start line (preset.backM). The
	-- list starts at its far end, and the start line stays at the origin.
	local backM = preset.backM or 0
	local backSteps = math.ceil(backM / cfg.road.curveSegmentM)
	for i = 0, backSteps - 1 do
		table.insert(out, { xM = 0, zM = backM * (1 - i / backSteps), widthM = width, bankingDeg = 0 })
	end
	table.insert(out, { xM = x, zM = z, widthM = width, bankingDeg = 0 })
	for _, seg in segments do
		local banking = seg.bankingDeg or 0
		if seg.kind == "straight" then
			local length = seg.lengthM or 0
			local steps = math.max(1, math.ceil(length / cfg.road.curveSegmentM))
			local step = length / steps
			for _ = 1, steps do
				local d = dirFromYaw(yaw)
				x += d.X * step
				z += d.Z * step
				table.insert(out, { xM = x, zM = z, widthM = seg.widthM, bankingDeg = banking })
			end
		elseif seg.kind == "curve" then
			local radius = seg.radiusM or 400
			local sweep = math.rad(seg.sweepDeg or 30)
			local turn = seg.direction or -1
			local arc = radius * sweep
			local steps = math.max(2, math.ceil(arc / cfg.road.curveSegmentM))
			local stepAngle = sweep / steps
			local chord = 2 * radius * math.sin(stepAngle / 2)
			for _ = 1, steps do
				-- Advance along the chord using the heading halfway through
				-- the step, which lands exactly on the arc.
				local midYaw = yaw + turn * stepAngle / 2
				local d = dirFromYaw(midYaw)
				x += d.X * chord
				z += d.Z * chord
				yaw += turn * stepAngle
				table.insert(out, { xM = x, zM = z, widthM = seg.widthM, bankingDeg = banking })
			end
		end
	end
	return out
end

-- Turn waypoints into path points carrying a stud position, a travel-aligned
-- CFrame, the half width and the distance from the start line, which is
-- backM along the list: the old road behind it counts down from 0, so every
-- distance in WorldConfig means what it did before that road was there.
function RoadNetwork.toPath(waypoints: { Waypoint }, ctx: Context, backM: number?): Path
	local path: Path = {}
	local distance = -(backM or 0)
	for i, w in waypoints do
		local pos = Vector3.new(ctx.s(w.xM), ctx.surfaceY, ctx.s(w.zM))
		-- Look toward the next waypoint, or continue the last heading.
		local ahead: Vector3
		if i < #waypoints then
			local n = waypoints[i + 1]
			ahead = Vector3.new(ctx.s(n.xM), ctx.surfaceY, ctx.s(n.zM)) - pos
		else
			local prev = waypoints[i - 1]
			ahead = pos - Vector3.new(ctx.s(prev.xM), ctx.surfaceY, ctx.s(prev.zM))
		end
		if ahead.Magnitude < 1e-4 then
			ahead = Vector3.new(0, 0, -1)
		end
		local cf = CFrame.lookAt(pos, pos + ahead.Unit)
		if w.bankingDeg ~= 0 then
			cf = cf * CFrame.Angles(0, 0, math.rad(w.bankingDeg))
		end
		if i > 1 then
			local prev = path[i - 1]
			distance += (pos - prev.position).Magnitude * ctx.mps
		end
		table.insert(path, {
			position = pos,
			cframe = cf,
			halfWidth = ctx.s(w.widthM) / 2,
			distanceM = distance,
		})
	end
	return path
end

-- The dual carriageway layout, in metres, derived from the preset width.
export type Layout = {
	totalM: number, -- corridor width edge to edge
	medianM: number,
	carriagewayM: number, -- width of one carriageway
	centreM: number, -- lateral distance from the centreline to a carriageway centre
	innerEdgeM: number, -- centreline to the median-side asphalt edge
	outerEdgeM: number, -- centreline to the outer asphalt edge
}

function RoadNetwork.layout(path: Path, ctx: Context): Layout
	local totalM = path[1].halfWidth * 2 * ctx.mps
	local medianM = math.min(ctx.cfg.road.medianWidthM, totalM * 0.5)
	local cw = (totalM - medianM) / 2
	return {
		totalM = totalM,
		medianM = medianM,
		carriagewayM = cw,
		centreM = medianM / 2 + cw / 2,
		innerEdgeM = medianM / 2,
		outerEdgeM = medianM / 2 + cw,
	}
end

-- From the start line to the city end.
function RoadNetwork.lengthM(path: Path): number
	return path[#path].distanceM
end

-- Where the road begins: 0 at the start line, negative with an old road
-- behind it.
function RoadNetwork.startM(path: Path): number
	return path[1].distanceM
end

-- The frame at a distance along the road, running straight on past either end.
function RoadNetwork.frame(path: Path, ctx: Context, distanceM: number): CFrame
	local p = RoadNetwork.sample(path, distanceM)
	return p.cframe + p.cframe.LookVector * ctx.s(distanceM - p.distanceM)
end

-- Interpolated point at a distance along the road. Clamps at both ends.
function RoadNetwork.sample(path: Path, distanceM: number): PathPoint
	if distanceM <= path[1].distanceM then
		return path[1]
	end
	local last = path[#path]
	if distanceM >= last.distanceM then
		return last
	end
	-- Linear scan is fine: this runs at build time only, and callers walk
	-- forward so the scan is short in practice.
	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		if distanceM <= b.distanceM then
			local span = b.distanceM - a.distanceM
			local t = if span > 1e-6 then (distanceM - a.distanceM) / span else 0
			return {
				position = a.position:Lerp(b.position, t),
				cframe = a.cframe:Lerp(b.cframe, t),
				halfWidth = a.halfWidth + (b.halfWidth - a.halfWidth) * t,
				distanceM = distanceM,
			}
		end
	end
	return last
end

--------------------------------------------------------------------------
-- Ribbons: anything that runs along the road at a lateral offset
--------------------------------------------------------------------------

export type RibbonOpts = {
	name: string,
	parent: Instance,
	path: Path,
	ctx: Context,
	offsetM: number, -- lateral, positive is to the right of travel
	widthM: number,
	heightM: number,
	yM: number, -- centre height above the road surface
	color: Color3,
	material: Enum.Material?,
	collide: boolean?,
	query: boolean?,
	transparency: number?,
	fromM: number?,
	toM: number?,
	-- Follows the road half width instead of a fixed offset when set: used
	-- for edge lines and shoulders, which must track a widening road.
	edgeRelative: boolean?,
	-- Lateral position as a fraction of the road half width (-1 left edge,
	-- +1 right edge), plus offsetM. This is how lane-relative things stay put
	-- when the road widens.
	fracOffset: number?,
	-- Takes its width from the road itself rather than widthM. Used for the
	-- asphalt, whose width can vary per waypoint.
	widthFromPath: boolean?,
	castShadow: boolean?,
	-- Overrides road.maxMergedRunM for this ribbon. The 80 m cap exists so
	-- streamed parts appear when approached; the Road model is Persistent,
	-- so its long thin strips (tyre tracks, edge lines, shoulders, median)
	-- can run to the engine limit and cost a quarter of the parts.
	runCapM: number?,
	-- Replaces the default single box per run. The CFrame is at the middle
	-- of the run looking along the road, so in that frame local X is lateral,
	-- local Y is up and local Z is along the road. Used to build a profile
	-- (the jersey barrier) or a set of stripes instead of one slab.
	emit: ((cf: CFrame, length: number, width: number, runIndex: number) -> ())?,
}

-- Emits one part per straight run, splitting only at the 2048 stud cap.
function RoadNetwork.ribbon(o: RibbonOpts): number
	local ctx = o.ctx
	local cfg = ctx.cfg
	local path = o.path
	local fromM = o.fromM or RoadNetwork.startM(path)
	local toM = o.toM or RoadNetwork.lengthM(path)
	if toM <= fromM then
		return 0
	end

	-- Collect the centre line of this ribbon, in order.
	local pts: { Vector3 } = {}
	local dirs: { Vector3 } = {}
	local widths: { number } = {}
	local function push(p: PathPoint)
		local lateral = ctx.s(o.offsetM)
		if o.fracOffset then
			lateral = o.fracOffset * p.halfWidth + ctx.s(o.offsetM)
		elseif o.edgeRelative then
			lateral = p.halfWidth + ctx.s(o.offsetM)
			if o.offsetM < 0 then
				lateral = -p.halfWidth + ctx.s(o.offsetM)
			end
		end
		local pos = p.position + p.cframe.RightVector * lateral + Vector3.new(0, ctx.s(o.yM), 0)
		table.insert(pts, pos)
		table.insert(dirs, p.cframe.LookVector)
		table.insert(widths, p.halfWidth * 2)
	end
	push(RoadNetwork.sample(path, fromM))
	for _, p in path do
		if p.distanceM > fromM and p.distanceM < toM then
			push(p)
		end
	end
	push(RoadNetwork.sample(path, toM))

	-- Group into runs of consistent heading.
	local threshold = math.cos(math.rad(cfg.road.straightThresholdDeg))
	local runs: { { number } } = {}
	local startIdx = 1
	for i = 2, #pts - 1 do
		if dirs[i]:Dot(dirs[i + 1]) < threshold then
			table.insert(runs, { startIdx, i })
			startIdx = i
		end
	end
	table.insert(runs, { startIdx, #pts })

	local made = 0
	local height = ctx.s(o.heightM)
	local overlap = ctx.s(cfg.road.jointOverlapM)
	local runIndex = 0
	for _, run in runs do
		runIndex += 1
		local a, b = pts[run[1]], pts[run[2]]
		-- A run that spans a widening stretch takes the widest width in it,
		-- so the asphalt never pinches in below the road it represents.
		local width = ctx.s(o.widthM)
		if o.widthFromPath then
			width = 0
			for i = run[1], run[2] do
				width = math.max(width, widths[i])
			end
		end
		local delta = b - a
		local span = delta.Magnitude
		if span > 1e-3 then
			local unit = delta.Unit
			-- A run that is a single curved step gets the joint overlap; a
			-- merged straight run butts exactly against its neighbours.
			local curved = (run[2] - run[1]) == 1 and #runs > 1
			-- Chop at the streaming-friendly length, never above the engine cap.
			local capStuds = math.min(ctx.s(o.runCapM or cfg.road.maxMergedRunM), Build.MAX_PART_STUDS)
			local pieces = math.max(1, math.ceil(span / capStuds))
			local pieceLen = span / pieces
			for i = 0, pieces - 1 do
				local segStart = a + unit * (i * pieceLen)
				local len = pieceLen + (if curved then overlap else 0)
				local mid = segStart + unit * (pieceLen / 2)
				local cf = CFrame.lookAt(mid, mid + unit)
				if o.emit then
					o.emit(cf, len, width, runIndex)
				else
					Build.part({
						name = o.name,
						size = Vector3.new(width, height, len),
						cframe = cf,
						color = o.color,
						material = o.material,
						parent = o.parent,
						collide = o.collide,
						query = o.query,
						transparency = o.transparency,
						castShadow = o.castShadow,
					})
				end
				made += 1
			end
		end
	end
	return made
end

-- Small parts repeated along the road: dashes, reflectors, markers.
function RoadNetwork.repeatAlong(
	path: Path,
	ctx: Context,
	spacingM: number,
	fromM: number,
	toM: number,
	place: (p: PathPoint, index: number) -> ()
): number
	if spacingM <= 0 then
		return 0
	end
	local n = 0
	local d = fromM
	while d <= toM do
		n += 1
		place(RoadNetwork.sample(path, d), n)
		d += spacingM
	end
	return n
end

--------------------------------------------------------------------------
-- Build
--------------------------------------------------------------------------

local function buildGround(ctx: Context, path: Path, parent: Instance): number
	local cfg = ctx.cfg
	local g = cfg.ground
	local minX, maxX = math.huge, -math.huge
	local minZ, maxZ = math.huge, -math.huge
	for _, p in path do
		minX = math.min(minX, p.position.X)
		maxX = math.max(maxX, p.position.X)
		minZ = math.min(minZ, p.position.Z)
		maxZ = math.max(maxZ, p.position.Z)
	end
	local margin = ctx.s(g.marginM)
	minX, maxX = minX - margin, maxX + margin
	minZ, maxZ = minZ - margin, maxZ + margin

	local tile = ctx.s(g.tileM)
	local thickness = ctx.s(g.thicknessM)
	local y = ctx.surfaceY - ctx.s(g.dropM) - thickness / 2
	local made = 0
	-- One tone, one tile size. The sand material supplies the grain and the
	-- atmosphere supplies the distance fade. An earlier pass split the near
	-- tiles and gave each a noise tint to break up the sheet; from the air
	-- that drew the tile grid on the desert as hard-edged rectangles, which
	-- is worse than a flat sheet. The plane is only ever seen beyond the
	-- berm anyway, where haze has it.
	local nx = math.ceil((maxX - minX) / tile)
	local nz = math.ceil((maxZ - minZ) / tile)
	for ix = 0, nx - 1 do
		for iz = 0, nz - 1 do
			Build.part({
				name = "Sand",
				size = Vector3.new(tile, thickness, tile),
				cframe = CFrame.new(minX + (ix + 0.5) * tile, y, minZ + (iz + 0.5) * tile),
				color = g.color,
				material = Enum.Material.Sand,
				parent = parent,
				collide = true,
			})
			made += 1
		end
	end
	return made
end

-- How far out on the old road a distance is: 0 up to the start line, 1 where
-- the road ends.
function RoadNetwork.outness(path: Path, distanceM: number): number
	local startM = RoadNetwork.startM(path)
	return if startM < 0 then math.clamp(distanceM / startM, 0, 1) else 0
end

local function buildMarkings(ctx: Context, path: Path, parent: Instance, asphalt: Color3, lay: Layout)
	local cfg = ctx.cfg
	local r = cfg.road
	local w = r.wear
	local rng = Build.rng(w.seed + 1)
	local old = cfg.rural.road
	local startM = RoadNetwork.startM(path)
	local totalM = RoadNetwork.lengthM(path)
	local yM = r.markingEpsilonM
	local thick = r.markingThicknessM

	-- Paint is bleached and driven over, never crisp white.
	-- The fade used to be part Transparency, which made every dash a
	-- see-through part: thousands of them, each sorted and drawn on its own,
	-- which is what a phone GPU is worst at. Mixing the same fraction of the
	-- road's rendered grey into the colour looks the same and stays opaque.
	local function faded(color: Color3, fade: number): Color3
		return color:Lerp(w.renderedAsphaltColor, fade)
	end
	local function wornPaint(paint: Color3?): (Color3, number)
		local amount = rng:NextNumber(0, w.markingWear)
		return (paint or r.paintColor):Lerp(asphalt, amount), rng:NextNumber(0, w.markingFadeMax)
	end

	local cycle = r.dashLengthM + r.dashGapM
	local behind: { (PathPoint) -> () } = {}
	for _, side in { -1, 1 } do
		-- Solid edge lines on both edges of each carriageway.
		for _, edge in { lay.innerEdgeM + 0.4, lay.outerEdgeM - 0.4 } do
			-- Yellow along the median, white outside.
			local color, fade = wornPaint(if edge < lay.centreM then r.medianLineColor else nil)
			RoadNetwork.ribbon({
				name = "EdgeLine",
				runCapM = r.longRunM,
				parent = parent,
				path = path,
				ctx = ctx,
				offsetM = side * edge,
				widthM = r.edgeLineWidthM,
				heightM = thick,
				yM = yM,
				color = faded(color, fade * 0.5),
				material = Enum.Material.Concrete,
				fromM = 0,
			})
		end
		-- Dashed dividers between lanes. How worn each is comes from where it
		-- lies (a slow wave along its own line), so wear reads as stretches
		-- of older and newer paint and not as noise.
		for lane = 1, math.max(0, r.laneCount - 1) do
			local lateralM = side * (lay.innerEdgeM + lay.carriagewayM * lane / r.laneCount)
			local dust = w.markingDust[r.laneCount - lane] or 0
			local function dash(p: PathPoint)
				local out = RoadNetwork.outness(path, p.distanceM)
				if out > 0 and rng:NextNumber() < out * old.dashGone then
					return
				end
				local stretch = 0.5 + math.noise(p.distanceM / w.markingStretchM, lane * 7.3, side * 3.1 + 0.5)
				local worn = math.clamp(stretch + rng:NextNumber(-w.markingJitter, w.markingJitter) + out * old.dashWorn, 0, 1)
				local color = faded(r.paintColor:Lerp(asphalt, worn * w.markingWear), worn * w.markingFadeMax):Lerp(w.dustColor, dust):Lerp(old.dustColor, out * old.paintDust)
				local right, look = p.cframe.RightVector, p.cframe.LookVector
				-- `fromM` to `toM` along the road from the dash's middle.
				local function piece(name: string, fromM: number, toM: number, widthM: number, paint: Color3)
					local pos = p.position + right * ctx.s(lateralM) + look * ctx.s((fromM + toM) / 2) + Vector3.new(0, ctx.s(yM), 0)
					Build.part({
						name = name,
						size = Vector3.new(ctx.s(widthM), ctx.s(thick), ctx.s(toM - fromM)),
						cframe = CFrame.lookAt(pos, pos + look),
						color = paint,
						material = Enum.Material.Concrete,
						parent = parent,
					})
				end
				local half = r.dashLengthM / 2
				local from = -half + r.dashLengthM * w.markingChip * worn * rng:NextNumber(0, 0.6)
				local to = half - r.dashLengthM * w.markingChip * worn * rng:NextNumber(0, 0.6)
				if rng:NextNumber() < w.markingBroken * math.max(0, worn * 2 - 1) then
					local at, gap = rng:NextNumber(-0.34, 0.34) * r.dashLengthM, rng:NextNumber(0.12, 0.4)
					piece("Dash", from, at - gap, r.dashWidthM, color)
					piece("Dash", at + gap, to, r.dashWidthM, color)
				else
					piece("Dash", from, to, r.dashWidthM, color)
				end
				local stud = w.stud
				if stud.enabled and p.distanceM + cycle / 2 < totalM and rng:NextNumber() >= stud.missing then
					piece("RoadStud", cycle / 2 - stud.sizeM / 2, cycle / 2 + stud.sizeM / 2, stud.sizeM, stud.color:Lerp(w.dustColor, dust))
				end
			end
			RoadNetwork.repeatAlong(path, ctx, cycle, r.dashLengthM / 2, totalM, dash)
			table.insert(behind, dash)
		end
	end
	if startM >= 0 then
		return
	end
	-- The old road's paint, after the rest so the highway's dashes are worn as
	-- they were: the same lanes, more of it gone with every kilometre.
	local steps = math.floor((-startM - r.dashLengthM / 2) / cycle)
	for _, dash in behind do
		RoadNetwork.repeatAlong(path, ctx, cycle, r.dashLengthM / 2 - steps * cycle, -cycle / 2, dash)
	end
	for _, side in { -1, 1 } do
		for _, edge in { lay.innerEdgeM + 0.4, lay.outerEdgeM - 0.4 } do
			local color, fade = wornPaint(if edge < lay.centreM then r.medianLineColor else nil)
			local toM = 0
			while toM > startM do
				local fromM = math.max(startM, toM - old.edgePieceM)
				local out = RoadNetwork.outness(path, (fromM + toM) / 2)
				if rng:NextNumber() >= out * old.edgeGone then
					RoadNetwork.ribbon({
						name = "EdgeLine",
						parent = parent,
						path = path,
						ctx = ctx,
						offsetM = side * edge,
						widthM = r.edgeLineWidthM,
						heightM = thick,
						yM = yM,
						color = faded(color, fade * 0.5):Lerp(old.dustColor, out * old.paintDust),
						material = Enum.Material.Concrete,
						fromM = fromM,
						toM = toM,
					})
				end
				toM = fromM
			end
		end
	end
end

-- Where the road runs, and nothing built: what the terrain's workers work
-- from, each in a memory of its own (ReliefWorker).
function RoadNetwork.plan(cfg: Config, world: Folder): (Path, Context)
	local mps = cfg.units.metersPerStud
	local function s(m: number): number
		return Units.mToStuds(m, mps)
	end
	local ctx: Context = { cfg = cfg, mps = mps, s = s, world = world, surfaceY = 0 }

	local preset = cfg.presets[cfg.preset] or cfg.presets.testRoad
	local waypoints = RoadNetwork.expand(preset, cfg)
	local path = RoadNetwork.toPath(waypoints, ctx, preset.backM)
	return path, ctx
end

function RoadNetwork.build(cfg: Config, world: Folder): (Model, Path, Context)
	local path, ctx = RoadNetwork.plan(cfg, world)
	local s = ctx.s
	local preset = cfg.presets[cfg.preset] or cfg.presets.testRoad
	local totalM = RoadNetwork.lengthM(path)
	local startM = RoadNetwork.startM(path)
	local r = cfg.road

	local road = Instance.new("Model")
	road.Name = "Road"

	-- Ground first so the asphalt draws over it at the edges.
	local groundFolder = Build.folder("Ground", road)
	buildGround(ctx, path, groundFolder)

	local lay = RoadNetwork.layout(path, ctx)

	-- Median: a strip of ground between the carriageways, a hair below the
	-- asphalt, with a lip of kerb on each side. Collidable because it IS the
	-- ground the car drives onto when it runs wide on the inside.
	local medianFolder = Build.folder("Median", road)
	RoadNetwork.ribbon({
		name = "Median",
		runCapM = r.longRunM,
		parent = medianFolder,
		path = path,
		ctx = ctx,
		offsetM = 0,
		widthM = lay.medianM,
		heightM = r.thicknessM,
		yM = -r.thicknessM / 2 - r.medianDropM,
		color = r.medianColor,
		material = r.medianMaterial,
		collide = true,
	})
	for _, side in { -1, 1 } do
		RoadNetwork.ribbon({
			name = "Kerb",
			runCapM = r.longRunM,
			parent = medianFolder,
			path = path,
			ctx = ctx,
			offsetM = side * (lay.innerEdgeM - r.kerbWidthM / 2),
			widthM = r.kerbWidthM,
			heightM = r.kerbHeightM,
			yM = r.kerbHeightM / 2 - 0.01,
			color = r.kerbColor,
			material = Enum.Material.Concrete,
		})
	end

	-- The transition pad, if the preset has one, decides where the outer
	-- shoulder runs: along the road everywhere except the pad and the
	-- tapers leading into it, and along the pad's own outer edge there.
	-- A kerb crossing the wing used to split the pad from the carriageway
	-- in a line; now the wing is one surface with the road.
	local pad = preset.pad
	local wing = if pad and pad.widthM > 0 then (pad.widthM - lay.totalM) / 2 else 0
	local taperM = if wing > 0 then r.padTaperM else 0
	local padFrom = if pad then pad.startM else 0
	local padTo = if pad then pad.startM + pad.lengthM else 0
	local outerRanges: { { number } } = if wing > 0
		then { { startM, padFrom - taperM }, { padTo + taperM, totalM } }
		else { { startM, totalM } }

	-- Outer shoulders and kerbs. Shoulders are ground; kerbs are a lip.
	local shoulderFolder = Build.folder("Shoulders", road)
	local function shoulderAndKerb(side: number, extraM: number, fromM: number, toM: number)
		RoadNetwork.ribbon({
			name = "Shoulder",
			runCapM = r.longRunM,
			parent = shoulderFolder,
			path = path,
			ctx = ctx,
			offsetM = side * (extraM + r.shoulderWidthM / 2),
			edgeRelative = true,
			widthM = r.shoulderWidthM,
			heightM = r.thicknessM,
			yM = -r.thicknessM / 2,
			color = r.shoulderColor,
			material = Enum.Material.Asphalt,
			collide = true,
			fromM = fromM,
			toM = toM,
		})
		if not r.outerKerb then
			return
		end
		RoadNetwork.ribbon({
			name = "Kerb",
			runCapM = r.longRunM,
			parent = shoulderFolder,
			path = path,
			ctx = ctx,
			offsetM = side * (extraM + r.shoulderWidthM + r.kerbWidthM / 2),
			edgeRelative = true,
			widthM = r.kerbWidthM,
			heightM = r.kerbHeightM,
			yM = r.kerbHeightM / 2 - 0.01,
			color = r.kerbColor,
			material = Enum.Material.Concrete,
			fromM = fromM,
			toM = toM,
		})
	end
	for _, side in { -1, 1 } do
		for _, range in outerRanges do
			shoulderAndKerb(side, 0, range[1], range[2])
		end
		if wing > 0 then
			shoulderAndKerb(side, wing, padFrom, padTo)
		end
	end
	-- It looks like asphalt and grips as the concrete it was.
	for _, part in shoulderFolder:GetChildren() do
		if part:IsA("BasePart") then
			part.CustomPhysicalProperties = PhysicalProperties.new(Enum.Material.Concrete)
		end
	end

	-- Two carriageways. Every slab a slightly different shade: asphalt is
	-- laid in passes and weathers unevenly, and one flat colour over two
	-- kilometres is the tell.
	local surfaceFolder = Build.folder("Surface", road)
	local slabRng = Build.rng(r.wear.seed + 2)
	for _, side in { -1, 1 } do
		RoadNetwork.ribbon({
			name = "Asphalt",
			parent = surfaceFolder,
			path = path,
			ctx = ctx,
			offsetM = side * lay.centreM,
			widthM = lay.carriagewayM,
			heightM = r.thicknessM,
			yM = -r.thicknessM / 2,
			color = r.asphaltColor,
			material = Enum.Material.Asphalt,
			collide = true,
			emit = function(cf, length, width)
				local out = RoadNetwork.outness(path, -cf.Position.Z * ctx.mps)
				-- (One even fade out there: a step in shade at a joint reads as a block.)
				local tone = if out > 0 then 0 else slabRng:NextNumber(-r.wear.slabTone, r.wear.slabTone)
				local color = if tone < 0
					then r.asphaltColor:Lerp(Color3.new(0, 0, 0), -tone)
					else r.asphaltColor:Lerp(Color3.new(1, 1, 1), tone)
				color = color:Lerp(cfg.rural.road.dustColor, out * cfg.rural.road.slabDust)
				Build.part({
					name = "Asphalt",
					size = Vector3.new(width, s(r.thicknessM), length),
					cframe = cf,
					color = color,
					material = Enum.Material.Asphalt,
					parent = surfaceFolder,
					collide = true,
				})
			end,
		})
	end

	-- Transition pad: flush wings outside each carriageway, with a taper
	-- leading into each end so the widening is a diagonal and not a step,
	-- and a painted edge line round the lot so the wing reads as part of
	-- the highway rather than a slab laid beside it.
	if pad and pad.widthM > 0 then
		local padFolder = Build.folder("TransitionPad", road)
		if wing > 0 then
			-- A flat triangle: a WedgePart on its side. Its tall face is at
			-- local +Z, so with local Z along the road and local Y lateral
			-- the full width sits at the pad end and it comes to a point
			-- taperM back along the road edge.
			local function taper(side: number, nearM: number, farM: number)
				local near = RoadNetwork.sample(path, nearM) -- the pad end
				local far = RoadNetwork.sample(path, farM) -- the point
				local v = near.cframe.RightVector * side
				local u = (near.position - far.position).Unit -- from the point to the pad end
				local tip = far.position + far.cframe.RightVector * (side * far.halfWidth)
				local length = (near.position - far.position).Magnitude
				local width = s(wing)
				local centre = tip + u * (length / 2) + v * (width / 2) - Vector3.new(0, s(r.thicknessM) / 2, 0)
				Build.wedge({
					name = "PadTaper",
					size = Vector3.new(s(r.thicknessM), width, length),
					cframe = CFrame.fromMatrix(centre, v:Cross(u), v, u),
					color = r.padColor,
					material = Enum.Material.Asphalt,
					parent = padFolder,
					collide = true,
				})
				-- The edge line along the diagonal.
				local inset = s(r.edgeLineWidthM / 2 + 0.3)
				local a = tip + Vector3.new(0, s(r.markingEpsilonM), 0)
				local b = tip + u * length + v * (width - inset * 2) + Vector3.new(0, s(r.markingEpsilonM), 0)
				local mid = (a + b) / 2
				Build.part({
					name = "PadEdgeLine",
					size = Vector3.new(s(r.edgeLineWidthM), s(r.markingThicknessM), (b - a).Magnitude),
					cframe = CFrame.lookAt(mid, b),
					color = r.paintColor,
					material = Enum.Material.Concrete,
					parent = padFolder,
				})
			end
			for _, side in { -1, 1 } do
				taper(side, pad.startM, pad.startM - taperM)
				taper(side, pad.startM + pad.lengthM, pad.startM + pad.lengthM + taperM)
				RoadNetwork.ribbon({
					name = "PadEdgeLine",
					parent = padFolder,
					path = path,
					ctx = ctx,
					offsetM = side * (wing - r.edgeLineWidthM / 2 - 0.3),
					edgeRelative = true,
					widthM = r.edgeLineWidthM,
					heightM = r.markingThicknessM,
					yM = r.markingEpsilonM,
					color = r.paintColor,
					material = Enum.Material.Concrete,
					fromM = pad.startM,
					toM = pad.startM + pad.lengthM,
				})
			end
			for _, side in { -1, 1 } do
				RoadNetwork.ribbon({
					name = "PadWing",
					parent = padFolder,
					path = path,
					ctx = ctx,
					offsetM = side * (wing / 2),
					edgeRelative = true,
					widthM = wing,
					heightM = r.thicknessM,
					yM = -r.thicknessM / 2,
					color = r.padColor,
					material = Enum.Material.Asphalt,
					collide = true,
					fromM = pad.startM,
					toM = pad.startM + pad.lengthM,
				})
			end
			road:SetAttribute("PadStartStuds", -s(pad.startM))
			road:SetAttribute("PadEndStuds", -(s(pad.startM + pad.lengthM)))
		end
	end

	-- Markings and wear go in a sibling model, not under Road. Road is
	-- Persistent so the car always has a surface, and a child of a
	-- Persistent model is Persistent too, which meant every client held all
	-- twelve hundred dashes and tyre tracks at all times. None of that is
	-- physics; it can stream in as the car approaches like any decoration.
	local detail = Instance.new("Model")
	detail.Name = "RoadDetail"
	local markingFolder = Build.folder("Markings", detail)
	buildMarkings(ctx, path, markingFolder, r.asphaltColor, lay)
	detail.Parent = workspace

	-- Parking bay and the player spawn. On the transition pad's right-hand
	-- wing when the preset has one (the owner wanted to start in the wide
	-- section, off to the side of the traffic), behind the start line
	-- otherwise. The bay is a marked slab a centimetre proud of the wing so
	-- the two never z-fight; the car settles onto it on spawn.
	local bayLen = s(preset.bayLengthM)
	local start = RoadNetwork.sample(path, 0)
	local bayCf: CFrame
	local bayW: number
	if pad and pad.widthM > lay.totalM + 40 then
		local at = RoadNetwork.sample(path, pad.startM + pad.lengthM / 2)
		local wing = (pad.widthM - lay.totalM) / 2
		local lateral = at.halfWidth + s(wing / 2)
		bayW = s(math.min(wing - 8, 44))
		local pos = at.position + at.cframe.RightVector * lateral + Vector3.new(0, s(0.01) - s(r.thicknessM) / 2, 0)
		bayCf = CFrame.lookAt(pos, pos + at.cframe.LookVector)
	else
		bayW = start.halfWidth * 2
		local bayPos = start.position - start.cframe.LookVector * (bayLen / 2) - Vector3.new(0, s(r.thicknessM) / 2, 0)
		bayCf = CFrame.lookAt(bayPos, bayPos + start.cframe.LookVector)
	end
	local bay = Build.part({
		name = "Bay",
		size = Vector3.new(bayW, s(r.thicknessM), bayLen),
		cframe = bayCf,
		-- The wing's own asphalt (2026-12-26): in dark concrete it was a black
		-- square laid on the lot. It grips as the concrete did.
		color = r.bayColor,
		material = Enum.Material.Asphalt,
		parent = road,
		collide = true,
	})
	bay.CustomPhysicalProperties = PhysicalProperties.new(Enum.Material.Concrete)

	-- Slot lines across the bay, one each side of every CarSpawner slot,
	-- so the parked cars sit in marked bays rather than on a blank slab.
	if r.baySlotLines then
		-- CarConfig.spawn is the source of truth for the slot pitch. The
		-- fallback only ever fires in an Edit-mode preview, where Studio's
		-- require cache can hand back a CarConfig from before spawn existed.
		local spawnCfg = (CarConfig :: any).spawn or { slotStartM = -18, slotSpacingM = 4 }
		local slotStart, slotSpacing = s(spawnCfg.slotStartM), s(spawnCfg.slotSpacingM)
		for i = 0, 10 do
			local x = slotStart - slotSpacing / 2 + i * slotSpacing
			Build.part({
				name = "SlotLine",
				size = Vector3.new(s(0.12), s(r.markingThicknessM), bayLen * 0.8),
				cframe = bayCf * CFrame.new(x, s(r.thicknessM) / 2 + s(r.markingEpsilonM), 0),
				color = r.paintColor,
				material = Enum.Material.Concrete,
				parent = road,
			})
		end
	end

	local existingSpawn = workspace:FindFirstChild("SpawnLocation")
	if existingSpawn then
		existingSpawn:Destroy()
	end
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "PlayerSpawn"
	spawn.Anchored = true
	spawn.CanCollide = true
	spawn.Size = Vector3.new(8, 1, 8)
	-- Behind the bay, not in it. CarSpawner parks cars across the bay's
	-- width, and a one stud collidable pad among the slots is something a car
	-- can end up balanced on.
	spawn.CFrame = bay.CFrame * CFrame.new(0, s(r.thicknessM) / 2 + 0.5, bayLen / 2 + s(6))
	spawn.Neutral = true
	spawn.CastShadow = false
	spawn.Transparency = 1 -- it was a white block on the pad
	spawn.Parent = road

	-- Contract with the vehicle code. These names and meanings are read by
	-- CarSpawner and VehicleController and must not change.
	local straightM = totalM
	local presetSegments: { Segment } = preset.segments or {}
	local first = presetSegments[1]
	if first and first.kind == "straight" and first.lengthM then
		straightM = first.lengthM
	end
	road:SetAttribute("StartCFrame", CFrame.new(start.position))
	road:SetAttribute("LengthStuds", s(straightM))
	road:SetAttribute("BackStuds", s(-startM)) -- the old road, behind StartCFrame
	road:SetAttribute("HalfWidthStuds", start.halfWidth)
	road:SetAttribute("BayCFrame", bay.CFrame * CFrame.new(0, s(r.thicknessM) / 2, 0))
	road:SetAttribute("SurfaceY", ctx.surfaceY)
	road:SetAttribute("TotalLengthStuds", s(totalM))
	if cfg.streaming.enabled and cfg.streaming.roadPersistent then
		local ok = pcall(function()
			road.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		end)
		if not ok then
			warn("[World] could not make the road persistent; the car may fall through unstreamed road")
		end
	end
	road.Parent = workspace

	return road, path, ctx
end

return RoadNetwork
