--!strict
-- Builds the far dunes on this player's machine, from the list server Dunes
-- leaves on ReplicatedStorage (attribute "FarDunes"). See there for why the
-- server cannot do it.
--
-- A few shapes are swept once and every dune is a stretched copy of one, so
-- they share their meshes. A device that cannot sweep them gets a flat
-- horizon and nothing else changes.
local GeometryService = game:GetService("GeometryService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ATTRIBUTE = "FarDunes"
local MAX_STUDS = 2048 -- a part's longest side

type Recipe = {
	groundY: number,
	mps: number,
	seed: number,
	shapes: number,
	shape: {
		heightM: number,
		lengthM: number,
		windwardDeg: number,
		slipFaceDeg: number,
		swayM: number,
		steps: number,
	},
	color: { number },
	dunes: { { number } },
}

local FarDunes = {}

-- One dune, crest along local X, slip face toward local +Z. The section is a
-- triangle moved along the crest: sideways for the bends, down for the
-- saddles and the tapering ends. It is never turned, so no two steps cross.
-- Also returns how high its crest stands over its foot, in studs.
local function sweep(r: Recipe, index: number): (MeshPart, number)
	local s = r.shape
	local h, length, sway = s.heightM / r.mps, s.lengthM / r.mps, s.swayM / r.mps
	local wind = h / math.tan(math.rad(s.windwardDeg))
	local slip = h / math.tan(math.rad(s.slipFaceDeg))
	local a = Instance.new("WedgePart")
	a.Size = Vector3.new(4, h, wind)
	a.CFrame = CFrame.new(0, 0, -wind / 2)
	local b = Instance.new("WedgePart")
	b.Size = Vector3.new(4, h, slip)
	b.CFrame = CFrame.new(0, 0, slip / 2) * CFrame.Angles(0, math.pi, 0)
	local section = GeometryService:UnionAsync(a, { b }, { SplitApart = false })[1] :: BasePart
	local crest = (wind + slip) / 2 - slip -- the crest's place across the section

	local rng = Random.new(r.seed + index * 101)
	local p1, p2 = rng:NextNumber(0, 6.28), rng:NextNumber(0, 6.28)
	-- The outline seen from the road: a summit off to one side with a lower
	-- shoulder on the other, each coming to a point with hollow flanks. An
	-- even arch reads as a hill, not a dune.
	local onLeft = rng:NextNumber() < 0.5
	local summit = if onLeft then rng:NextNumber(0.28, 0.42) else rng:NextNumber(0.58, 0.72)
	local shoulder = if onLeft then rng:NextNumber(0.62, 0.78) else rng:NextNumber(0.22, 0.38)
	local shoulderHeight = rng:NextNumber(0.4, 0.7)
	local function peak(t: number, at: number): number
		local u = if t < at then t / at else (1 - t) / (1 - at)
		-- The very tip is rounded, or it reads as a mountain.
		return math.clamp(1.06 - math.sqrt((1 - u) ^ 2 + 0.06 ^ 2), 0, 1) ^ 1.2
	end
	local path = {}
	local highest = 0
	for i = 0, s.steps do
		local t = i / s.steps
		local bend = 0.8 * math.sin(t * 5.5 + p1) + 0.2 * math.sin(t * 13 + p2)
		-- Summed as cubes: the higher one wins, and the dip between is soft.
		local rise = (peak(t, summit) ^ 3 + (shoulderHeight * peak(t, shoulder)) ^ 3) ^ (1 / 3)
		highest = math.max(highest, rise)
		table.insert(path, CFrame.new((t - 0.5) * length, -h * (1 - rise), bend * sway - crest))
	end
	-- Precise, or a dune past 500 studs is swapped for a coarser mesh.
	local mesh = GeometryService:SweepPartAsync(section, path, {
		RenderFidelity = Enum.RenderFidelity.Precise,
		CollisionFidelity = Enum.CollisionFidelity.Box,
	})
	return mesh, h * highest
end

local function build(r: Recipe)
	local shapes: { MeshPart } = {}
	local crests: { number } = {}
	-- All of them at once: each is a wait on the geometry kernel, which cuts on
	-- its own threads (one after another, a frame or more apiece, the dunes
	-- came up to 20 s into the game; 2027-01-02).
	local left = r.shapes
	local caller = coroutine.running()
	local function one(i: number): ()
		local m, crest = sweep(r, i)
		m.Name = "Dune"
		m.Anchored = true
		m.CanCollide = false
		m.CanTouch = false
		m.CanQuery = false
		m.CastShadow = false
		m.Material = Enum.Material.Sand
		m.MaterialVariant = "HajwalaSand"
		shapes[i] = m
		crests[i] = crest
	end
	local wrong: any = nil
	local asleep = false
	for i = 1, r.shapes do
		task.spawn(function()
			local ok, err: any = pcall(function()
				one(i)
			end)
			if not ok then
				wrong = err
			end
			left -= 1
			if left == 0 and asleep then
				task.spawn(caller)
			end
		end)
	end
	if left > 0 then
		asleep = true
		coroutine.yield()
	end
	if wrong then
		error(wrong)
	end
	local color = Color3.new(r.color[1], r.color[2], r.color[3])
	local folder = Instance.new("Folder")
	folder.Name = ATTRIBUTE
	for _, d in r.dunes do
		local x, z, yaw, height, scale, index, shade = d[1], d[2], d[3], d[4], d[5], d[6], d[7]
		local src = shapes[index]
		local size = src.Size
		local m = src:Clone()
		local tall = height / crests[index]
		m.Size = Vector3.new(math.min(size.X * scale, MAX_STUDS), size.Y * tall, math.min(size.Z * scale, MAX_STUDS))
		-- A swept part's position is where the sweep's origin was (measured:
		-- not the middle of its box), and that is half a section above the
		-- dune's foot. The tapering ends go on down into the sand.
		m.CFrame = CFrame.new(x, r.groundY + r.shape.heightM / r.mps / 2 * tall, z) * CFrame.Angles(0, yaw, 0)
		m.Color = if shade < 0 then color:Lerp(Color3.new(0, 0, 0), -shade) else color:Lerp(Color3.new(1, 1, 1), shade)
		m.Parent = folder
	end
	local old = Workspace:FindFirstChild(ATTRIBUTE)
	if old then
		old:Destroy()
	end
	folder.Parent = Workspace
end

function FarDunes.start()
	local json = ReplicatedStorage:GetAttribute(ATTRIBUTE)
	while typeof(json) ~= "string" do
		ReplicatedStorage:GetAttributeChangedSignal(ATTRIBUTE):Wait()
		json = ReplicatedStorage:GetAttribute(ATTRIBUTE)
	end
	local ok, err = pcall(function()
		build(HttpService:JSONDecode(json :: string) :: Recipe)
	end)
	if not ok then
		warn(`[FarDunes] could not build the dunes: {err}`)
	end
end

return FarDunes
