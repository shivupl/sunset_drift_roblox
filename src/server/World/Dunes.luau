--!strict
-- The far dunes: ridges on the horizon, 1.6 to 2.8 km from the road.
--
-- A real dune has a winding crest, a long gentle windward side and a short
-- steep slip face, and no Roblox part is that shape (until 2026-12-25 these
-- were squashed spheres, and looked like it). GeometryService can sweep a
-- dune's cross-section along a crest line, but the MeshPart it returns lives
-- only on the machine that made it: a server's never reaches the players. So
-- the server only decides where the dunes stand, and writes that as JSON on
-- an attribute of ReplicatedStorage; each client builds them (client
-- FarDunes). Scenery only: they do not collide, and duneField keeps every one
-- of them far outside the fence, where no car gets.
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)
local RoadNetwork = require(script.Parent.RoadNetwork)

type Config = WorldConfig.Config
type Context = RoadNetwork.Context
type Path = RoadNetwork.Path

local Dunes = {}

Dunes.ATTRIBUTE = "FarDunes"

-- Which side of the road the sunset is on: +1 is the road's right (its
-- RightVector), -1 its left. Reads Lighting at build time.
function Dunes.sideSign(cfg: Config, path: Path): number
	local side = cfg.duneField.side
	if side == "right" then
		return 1
	elseif side == "left" then
		return -1
	end
	local mid = path[math.max(1, math.floor(#path / 2))]
	local sun = Lighting:GetSunDirection()
	return if sun:Dot(mid.cframe.RightVector) >= 0 then 1 else -1
end

-- Lays the dunes out and publishes the list. Returns how many.
function Dunes.build(cfg: Config, ctx: Context, path: Path): number
	local f = cfg.duneField
	local rng = Build.rng(f.seed)
	local groundY = ctx.surfaceY - ctx.s(cfg.ground.dropM)
	local sunSide = Dunes.sideSign(cfg, path)

	-- Road frame at a distance along it, continuing straight past the ends.
	local function frame(d: number): CFrame
		return RoadNetwork.frame(path, ctx, d)
	end

	-- One row per entry: x, z (studs), yaw, crest height (studs), length and
	-- breadth scale, which shape, and the shade.
	local list: { { number } } = {}
	local tallestDeg = 0
	local function round(v: number, places: number): number
		local k = 10 ^ places
		return math.round(v * k) / k
	end
	local function row(side: number, fromM: number, toM: number, r: typeof(f.rows[1]))
		local along = fromM + rng:NextNumber(0, r.spacingM)
		while along < toM do
			if rng:NextNumber() > r.gapChance then
				local cf = frame(along)
				local lateral = r.lateralM + rng:NextNumber(-r.jitterM, r.jitterM)
				local pos = cf.Position + cf.RightVector * ctx.s(side * lateral)
				local heightM = r.heightM * rng:NextNumber(f.minHeightFrac, 1)
				-- The wind blows one way, so every slip face looks the same
				-- way: toward the road on the sunset side.
				local look = cf.RightVector * -sunSide
				local yaw = math.atan2(look.X, look.Z) + math.rad(rng:NextNumber(-f.yawJitterDeg, f.yawJitterDeg))
				table.insert(list, {
					math.round(pos.X),
					math.round(pos.Z),
					round(yaw, 3),
					math.round(ctx.s(heightM)),
					round(rng:NextNumber(f.minScale, f.maxScale), 2),
					rng:NextInteger(1, f.shapes),
					round(rng:NextNumber(-f.colorVariation, f.colorVariation), 3),
				})
				tallestDeg = math.max(tallestDeg, math.deg(math.atan(heightM / lateral)))
			end
			along += r.spacingM * rng:NextNumber(0.7, 1.3)
		end
	end
	local firstRow = if f.oldRoadStartM < f.startM then f.oldRoadStartM else nil
	for _, r in f.rows do
		row(sunSide, f.startM, f.endM, r)
		-- Across the road the city has the middle, on its flat plain; the
		-- dunes only begin again past either end of it.
		if f.skylineEnds then
			local band = cfg.cityscape.band
			row(-sunSide, f.startM, band.fromAlongM - f.cityGapM, r)
			row(-sunSide, band.toAlongM + f.cityGapM, f.endM, r)
		end
	end
	-- The old road's, both sides.
	if firstRow then
		for _, r in f.rows do
			row(sunSide, firstRow, f.startM, r)
			if f.skylineEnds then
				row(-sunSide, firstRow, f.startM, r)
			end
		end
	end

	ReplicatedStorage:SetAttribute(
		Dunes.ATTRIBUTE,
		HttpService:JSONEncode({
			groundY = groundY,
			mps = ctx.mps,
			seed = f.seed,
			shapes = f.shapes,
			shape = f.shape,
			color = { f.color.R, f.color.G, f.color.B },
			dunes = list,
		})
	)
	print(
		string.format(
			"[World] far dunes: %d laid out for the clients to build; tallest crest %.1f deg above the road horizon, sun at %.1f deg",
			#list,
			tallestDeg,
			math.deg(math.asin(Lighting:GetSunDirection().Y))
		)
	)
	return #list
end

return Dunes
