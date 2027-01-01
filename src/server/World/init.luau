--!strict
-- Builds the night highway once at server start, in a fixed order, and
-- reports what it cost. Nothing here runs again afterwards: the world is
-- static from this point on, and changing WorldConfig means restarting the
-- server. The one thing that keeps running is the client light manager,
-- which is a separate module and is throttled, not per frame.
--
-- Order matters. The road comes first because everything else places itself
-- by sampling the path it returns.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WorldConfig = require(script.WorldConfig)
local Build = require(script.Build)
local RoadNetwork = require(script.RoadNetwork)
local AssetRegistry = require(script.AssetRegistry)
local WorldLighting = require(script.Lighting)
local Cityscape = require(script.Cityscape)
local Dunes = require(script.Dunes)
local Materials = require(script.Materials)
local RoadWear = require(script.RoadWear)
local Relief = require(script.Relief)
local Fence = require(script.Fence)
local Signage = require(script.Signage)
local Scatter = require(script.Scatter)
local Rural = require(script.Rural)
local DuneLife = require(script.DuneLife)
local City = require(script.City)
local Station = require(script.Station)
local Garage = require(script.Garage)
local Meet = require(script.Meet)

type Config = WorldConfig.Config

local World = {}

export type Result = {
	road: Model,
	path: RoadNetwork.Path,
	parts: number,
	triangles: number,
}

local function clearOld()
	for _, name in { "Road", "RoadDetail", "World", "Baseplate" } do
		local existing = workspace:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
	end
	-- The relief strip is the only terrain; it is regenerated every build.
	workspace.Terrain:Clear()
end

-- Streaming is a place setting, not a runtime one. Workspace.StreamingEnabled
-- can only be written from a plugin or the command bar, and the two radii
-- (StreamingTargetRadius, StreamingMinRadius) are not exposed to Lua at all --
-- they exist only in the Studio Properties panel. So WorldConfig.streaming is
-- the record of intent and this only reports drift on the one value a script
-- is allowed to read. WORLD.md lists the manual steps.
local function checkStreaming(cfg: Config)
	local st = cfg.streaming
	local ok, enabled = pcall(function()
		return workspace.StreamingEnabled
	end)
	if ok and enabled ~= st.enabled then
		warn(
			`[World] place has StreamingEnabled={enabled} but WorldConfig wants {st.enabled}. `
				.. `Set it on Workspace in Studio; a runtime script cannot.`
		)
	end
end

function World.build(): Result
	local cfg = WorldConfig
	clearOld()
	checkStreaming(cfg)

	local world = Instance.new("Folder")
	world.Name = "World"
	world.Parent = workspace

	Materials.setup(cfg)
	-- Every prop mesh starts loading now, side by side, so the lamps and the
	-- scatter find them ready.
	if cfg.scatter.useMeshes then
		AssetRegistry.startPreload()
	end
	local road, path, ctx = RoadNetwork.build(cfg, world)
	local detail = workspace:FindFirstChild("RoadDetail")
	type Tally = { label: string, parts: number, tris: number }
	local counts: { Tally } = {}
	local function tally(label: string, root: Instance)
		table.insert(counts, { label = label, parts = Build.countParts(root), tris = Build.estimateTriangles(root) })
	end
	tally("road", road)
	if detail then
		tally("road detail", detail)
	end

	-- Sky, atmosphere and the Lighting service, then the lamp geometry.
	WorldLighting.applyAtmosphere(cfg)
	if cfg.lamps.enabled then
		local folder = WorldLighting.buildLamps(cfg, ctx, path, world)
		tally("lamps", folder)
	end

	if cfg.cityscape.enabled then
		local folder = Cityscape.build(cfg, ctx, path, world)
		tally("cityscape", folder)
	end

	if cfg.duneField.enabled then
		Dunes.build(cfg, ctx, path)
	end

	if cfg.signage.enabled then
		local folder = Signage.build(cfg, ctx, path, world)
		tally("signage", folder)
	end

	-- The petrol station beside the bay. After the road, whose pad edge
	-- line it opens at its aprons.
	if cfg.station.enabled then
		local t0 = os.clock()
		local folder = Station.build(cfg, ctx, path, world, road)
		tally("station", folder)
		if cfg.debug.report then
			print(string.format("[World] station: %d parts, ~%d tris by estimate, %.2f s", Build.countParts(folder), Build.estimateTriangles(folder), os.clock() - t0))
		end
	end

	-- The garage on the pad's left wing, across the road from the bay.
	if cfg.garage.enabled then
		local t0 = os.clock()
		local folder = Garage.build(cfg, ctx, path, world)
		tally("garage", folder)
		if cfg.debug.report then
			print(string.format("[World] garage: %d parts, ~%d tris by estimate, %.2f s", Build.countParts(folder), Build.estimateTriangles(folder), os.clock() - t0))
		end
	end

	-- The meet: the spawn bay dressed as a car meet (stalls, walkway,
	-- pergola, arch, majlis, karak truck). Part of the spawn, so before the
	-- join.
	if cfg.meet.enabled then
		local t0 = os.clock()
		local folder = Meet.build(cfg, ctx, road, world)
		if folder then
			tally("meet", folder)
			if cfg.debug.report then
				print(string.format("[World] meet: %d parts, ~%d tris by estimate, %.2f s", Build.countParts(folder), Build.estimateTriangles(folder), os.clock() - t0))
			end
		end
	end

	-- Everything from here on is scenery the spawn does not need: the
	-- desert terrain (most of the build: 13 s of the 18), the fence, the
	-- roadside scatter, the dune field's life and the city 3.6 km away.
	-- With cfg.build.deferScenery it is built after this function returns,
	-- so WorldReady (and the player's way in) no longer waits for it; the
	-- terrain is written nearest the bay first and yields every frame, so
	-- the server keeps ticking while it fills in. (2026-12-16: the join was
	-- "too heavy".)
	local deferred = cfg.build.deferScenery
	local function scenery()
		local started = os.clock()
		-- The near desert and the berm, one terrain surface. After the lighting,
		-- which decides which side the sun is on, and before anything is
		-- scattered on it.
		-- The city stands on its own ground and asks nothing of the sand, so
		-- behind the join it goes up beside it (until 2027-01-02 it came after
		-- everything, over a minute into the game). The fence, the scatter, the
		-- old road and the dune life are set down on the sand by raycast
		-- (Relief.surfaceY), so they wait for all of it.
		local cityDone = false
		local waiting: thread? = nil
		local function city()
			-- Its own config; it reads the road only through ctx (units, surface
			-- height).
			local ok, err = pcall(function()
				for _, row in City.build(ctx, world) do
					table.insert(counts, row)
				end
			end)
			cityDone = true
			if not ok then
				warn(`[World] the city broke off: {err}`)
			end
			if waiting then
				task.spawn(waiting)
			end
		end
		if deferred then
			task.spawn(city)
		end
		if cfg.relief.enabled then
			local t0 = os.clock()
			local chunks, tufts, walls = Relief.build(cfg, ctx, path, world, deferred)
			if cfg.debug.report then
				print(string.format("[World] relief: %d terrain chunks, %d nabkha tufts, %d wall pieces, %.1f s", chunks, tufts, walls, os.clock() - t0))
			end
		end

		-- The fence stands on the relief, so after it.
		if cfg.fence.enabled then
			local folder = Fence.build(cfg, ctx, path, world)
			tally("fence", folder)
		end

		if cfg.scatter.enabled then
			-- Meshes load over the network once each, up front, so the scatter
			-- loop never yields part way through a clump.
			if cfg.scatter.useMeshes then
				local loaded = AssetRegistry.preload()
				print(`[World] {loaded} mesh pieces loaded`)
			end
			local folder = Scatter.build(cfg, ctx, path, world)
			tally("scatter", folder)
		end

		-- The old road behind the start line: huts, poles and what grows there.
		if cfg.rural.enabled then
			local folder = Rural.build(cfg, ctx, path, world)
			tally("old road", folder)
		end

		-- Sparse palms and scenes out in the dune field, on the relief.
		if cfg.duneLife.enabled and cfg.relief.enabled then
			local folder, placed = DuneLife.build(cfg, ctx, path, world)
			tally("dune life", folder)
			if cfg.debug.report then
				local parts = {}
				for key, n in placed do
					table.insert(parts, `{n} {key}`)
				end
				table.sort(parts)
				print(`[World] dune life: {table.concat(parts, ", ")}`)
			end
		end

		-- The city section, off the highway.
		if cfg.debug.report and deferred then
			print(string.format("[World] the sand and all that stands on it in %.1f s", os.clock() - started))
		end
		if not deferred then
			city()
		elseif not cityDone then
			waiting = coroutine.running()
			coroutine.yield()
		end
		local scattered = world:FindFirstChild("Scatter")
		if deferred and scattered then
			City.sweep(ctx, scattered)
		end

		-- One material for every grain of sand and every metre of asphalt.
		local sand, asphalt = 0, 0
		for _, root in ({ road, world, detail } :: { Instance? }) do
			if root then
				local a, b = Materials.apply(root)
				sand += a
				asphalt += b
			end
		end
		if cfg.debug.report then
			print(`[World] variants: sand on {sand} parts, asphalt on {asphalt}`)
		end

		-- What traffic and sand leave on that asphalt: a little on the
		-- highway always, the rest on a player's LIGHT slider. The clients
		-- paint it.
		local worn = RoadWear.lay(world, ctx.mps)
		if cfg.debug.report then
			print(`[World] road wear laid on {worn} slabs`)
		end

		local totalParts = Build.countParts(road) + Build.countParts(world) + (if detail then Build.countParts(detail) else 0)
		local totalTris = Build.estimateTriangles(road) + Build.estimateTriangles(world) + (if detail then Build.estimateTriangles(detail) else 0)

		if cfg.debug.report then
			print(`[World] preset "{cfg.preset}", {math.floor(RoadNetwork.lengthM(path) - RoadNetwork.startM(path))} m of road`)
			for _, row in counts do
				print(string.format("[World]   %-10s %5d parts  ~%6d tris", row.label, row.parts, row.tris))
			end
			print(string.format("[World]   %-10s %5d parts  ~%6d tris (whole world, not one viewpoint)", "TOTAL", totalParts, totalTris))
		end
		ReplicatedStorage:SetAttribute("WorldComplete", true)
		if cfg.debug.report then
			print(string.format("[World] scenery %s in %.1f s", if deferred then "built behind the join" else "built", os.clock() - started))
		end
	end
	ReplicatedStorage:SetAttribute("WorldComplete", false)
	if deferred then
		-- The road's asphalt variant now, not when the scenery is done.
		for _, root in ({ road, world, detail } :: { Instance? }) do
			if root then
				Materials.apply(root)
			end
		end
		task.spawn(scenery)
	else
		scenery()
	end

	-- Publish the lamp settings the client light manager needs, so it does
	-- not have to require a server module.
	-- Lamp light settings come from the active time of day, so golden hour
	-- ships dark lamps and night ships lit ones with no other change.
	local tod = WorldLighting.timeOfDay(cfg)
	-- One folder only. A world built in Edit (a preview) leaves its own
	-- behind, the place can be saved with it, and the client reads the first
	-- WorldSettings it finds; about a hundred stale ones had piled up.
	for _, old in ReplicatedStorage:GetChildren() do
		if old.Name == "WorldSettings" then
			old:Destroy()
		end
	end
	local settings = Instance.new("Folder")
	settings.Name = "WorldSettings"
	settings:SetAttribute("LampsLit", tod.lamps.enabled)
	settings:SetAttribute("MaxLiveLights", cfg.lamps.maxLiveLights)
	settings:SetAttribute("LightUpdateInterval", cfg.lamps.lightUpdateInterval)
	settings:SetAttribute("LightColor", cfg.lamps.lightColor)
	settings:SetAttribute("LightBrightness", tod.lamps.brightness)
	settings:SetAttribute("LightRangeStuds", ctx.s(tod.lamps.rangeM))
	settings:SetAttribute("LightAngleDeg", cfg.lamps.lightAngleDeg)
	settings.Parent = ReplicatedStorage

	return { road = road, path = path, parts = Build.countParts(road) + Build.countParts(world), triangles = Build.estimateTriangles(road) + Build.estimateTriangles(world) }
end

return World
