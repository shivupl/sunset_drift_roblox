--!strict
-- Loads things before they are asked for, a little at a time (the numbers
-- and the owner's words are in Shared.PreloadConfig).
--
--   * The queue: one worker, one thing at a time (`plan`, in order): the two
--     packs' rooms, the dealership's room, the packs' cars, the store's
--     pictures, the dealership's first car and its rail, the player's own
--     cars, then the rest of the dealership. It steps aside while frames are
--     slow, while the game is fetching something itself, and while a view
--     is opening (`busy`).
--   * Hints: `near` moves things to the front (the store came up: the packs;
--     a car was picked: its neighbours) and draws the likeliest ones once
--     out of sight, so the first tap finds them on the graphics card.
--   * `settle`: what the black between places waits for.
--
-- A fetched mesh is not a drawn one: CreateMeshPartAsync brings the file,
-- and the engine only readies it for drawing when a part with it is in the
-- world (GetAssetFetchStatus goes to Loading then, half a second to two in
-- Studio; measured 2026-12-23). It keeps it for a while after the part has
-- gone. So `warm` puts the pieces behind the camera for a moment. Pictures
-- are the same, and need to be on screen: PreloadAsync fetches them, and a
-- label a few pixels wide that cannot be seen (`hold`) readies them.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local PreloadConfig = require(Shared:WaitForChild("PreloadConfig"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))

local player = Players.LocalPlayer

local Ahead = {}

export type Job = {
	id: string,
	-- Yields until done. `go` is false while it should hold still.
	run: (go: () -> boolean) -> (),
	-- Skipped on a phone short of memory (PreloadConfig.touchMemoryMb).
	spare: boolean?,
	-- The likeliest first taps: held back less while the world comes in
	-- (PreloadConfig.firstWaitSeconds).
	first: boolean?,
}

local jobs: { Job } = {}
local busyCount = 0
local frame = 1 / 60

------------------------------------------------------------------------
-- When to hold still.
------------------------------------------------------------------------

local function calm(): boolean
	return busyCount == 0 and frame < PreloadConfig.slowFrame and ContentProvider.RequestQueueSize <= PreloadConfig.queue
end

-- A `go` for one job: false while things are busy, though not for ever.
local function pace(waitSeconds: number): () -> boolean
	local since: number? = nil
	return function(): boolean
		if calm() then
			since = nil
			return true
		end
		local now = os.clock()
		local from = since or now
		since = from
		if busyCount == 0 and now - from >= waitSeconds then
			since = nil
			return true
		end
		return false
	end
end

-- A view is opening (true) or up (false): its own loading goes first.
function Ahead.busy(on: boolean)
	busyCount = math.max(0, busyCount + (if on then 1 else -1))
end

------------------------------------------------------------------------
-- Pictures.
------------------------------------------------------------------------

local fetchedPictures: { [string]: boolean } = {}

local function pictures(images: { string }, go: () -> boolean)
	local left: { string } = {}
	for _, image in images do
		if image ~= "" and not fetchedPictures[image] and not table.find(left, image) then
			table.insert(left, image)
		end
	end
	for i = 1, #left, PreloadConfig.picturesAtOnce do
		while not go() do
			task.wait(0.1)
		end
		local batch: { Instance } = {}
		for k = i, math.min(i + PreloadConfig.picturesAtOnce - 1, #left) do
			local label = Instance.new("ImageLabel")
			label.Image = left[k]
			table.insert(batch, label)
			fetchedPictures[left[k]] = true
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, batch)
	end
end

-- Pictures kept ready to draw while the menu they are one tap from is up.
local holder: ScreenGui? = nil

local function kept(name: string, images: { string }): ScreenGui?
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return nil
	end
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.ResetOnSpawn = false
	g.DisplayOrder = -1000
	for i, image in images do
		local label = Instance.new("ImageLabel")
		label.BackgroundTransparency = 1
		-- (At 1 the engine does not fetch it.)
		label.ImageTransparency = 0.999
		label.Size = UDim2.fromOffset(4, 4)
		label.Position = UDim2.fromOffset(4 * i, 0)
		label.Active = false
		label.Image = image
		label.Parent = g
	end
	g.Parent = pg
	return g
end

function Ahead.hold(images: { string })
	Ahead.letGo()
	holder = kept("HajwalaAhead", images)
end

-- And a few for good: what the store opens on. Fetched is not enough, each was
-- drawn half a second after the words that stand on it (2027-01-01).
function Ahead.keep(images: { string })
	kept("HajwalaKept", images)
end

function Ahead.letGo()
	local g = holder
	holder = nil
	if g then
		g:Destroy()
	end
end

------------------------------------------------------------------------
-- What is still on its way.
------------------------------------------------------------------------

local LOADING = Enum.AssetFetchStatus.Loading
local FAILED = { [Enum.AssetFetchStatus.Failure] = true, [Enum.AssetFetchStatus.TimedOut] = true } :: { [Enum.AssetFetchStatus]: boolean }

local function idsOf(parts: { Instance }): { [string]: boolean }
	local ids: { [string]: boolean } = {}
	for _, p in parts do
		if p:IsA("MeshPart") then
			-- (A generated mesh has no id.)
			if p.MeshId ~= "" then
				ids[p.MeshId] = true
			end
			if p.TextureID ~= "" then
				ids[p.TextureID] = true
			end
		elseif p:IsA("Decal") and p.Texture ~= "" then
			ids[p.Texture] = true
		end
	end
	return ids
end

local function loadingOf(ids: { [string]: boolean }): number
	local n = 0
	for id in ids do
		if ContentProvider:GetAssetFetchStatus(id) == LOADING then
			n += 1
		end
	end
	return n
end

-- Waits until the meshes and textures of `parts` can be drawn, `seconds` at
-- the most. They must be in the world: only then does the engine ready them.
function Ahead.ready(parts: { Instance }, seconds: number)
	local ids = idsOf(parts)
	local began = os.clock()
	for _ = 1, 2 do
		RunService.RenderStepped:Wait()
	end
	while loadingOf(ids) > 0 and os.clock() - began < seconds do
		RunService.RenderStepped:Wait()
	end
end

-- Whether a picture on a part's face is in front of the camera: only those
-- are fetched, so only those are waited for.
local function inView(label: ImageLabel, camera: Camera): boolean
	local surface = label:FindFirstAncestorOfClass("SurfaceGui")
	if not surface or not surface.Enabled then
		return false
	end
	local host = surface.Adornee or surface.Parent
	if not host or not host:IsA("BasePart") then
		return false
	end
	local n = Vector3.FromNormalId(surface.Face)
	local half = host.Size / 2
	local face = host.CFrame * CFrame.new(n * half)
	if (camera.CFrame.Position - face.Position):Dot(host.CFrame:VectorToWorldSpace(n)) <= 0 then
		return false
	end
	-- The face's middle and its corners.
	local u = Vector3.new(n.Y, n.Z, n.X)
	local v = n:Cross(u)
	for _, at in { Vector3.zero, u + v, u - v, v - u, -u - v } do
		local _, seen = camera:WorldToViewportPoint(face * (at * half))
		if seen then
			return true
		end
	end
	return false
end

-- Waits until everything under `roots` that the camera can see is drawn: a
-- car's meshes and textures, a room's pictures. Never longer than `seconds`
-- (unset: PreloadConfig.settleSeconds), nor once `still` says it no longer
-- matters.
function Ahead.settle(roots: { Instance }, still: (() -> boolean)?, seconds: number?)
	local parts: { Instance } = {}
	local labels: { ImageLabel } = {}
	for _, root in roots do
		for _, d in root:GetDescendants() do
			if d:IsA("ImageLabel") then
				if d.Image ~= "" and d.ImageTransparency < 1 then
					table.insert(labels, d)
				end
			else
				table.insert(parts, d)
			end
		end
	end
	local ids = idsOf(parts)
	local began = os.clock()
	local changed, last = began, -1
	-- For Studio's checks: how long it took, and what was missing on the way.
	local trail: { string } = {}
	local function note(why: string)
		if RunService:IsStudio() then
			player:SetAttribute("AheadSettled", string.format("%.2f s, %s: %s", os.clock() - began, why, table.concat(trail, " ")))
		end
	end
	-- The engine asks for what is new in the world a frame after it sees it.
	for _ = 1, 3 do
		RunService.RenderStepped:Wait()
	end
	while os.clock() - began < (seconds or PreloadConfig.settleSeconds) and (not still or still()) do
		local coming = loadingOf(ids)
		local camera = Workspace.CurrentCamera
		local unseen = 0
		if camera then
			for _, label in labels do
				if not label.IsLoaded and not FAILED[ContentProvider:GetAssetFetchStatus(label.Image)] and inView(label, camera) then
					unseen += 1
				end
			end
		end
		if coming + unseen == 0 then
			note("all in")
			return
		end
		if coming + unseen ~= last then
			last = coming + unseen
			changed = os.clock()
			table.insert(trail, string.format("%d+%d@%.2f", coming, unseen, changed - began))
		elseif coming == 0 and os.clock() - changed >= PreloadConfig.stallSeconds then
			note("nothing more coming")
			return
		end
		RunService.RenderStepped:Wait()
	end
	note("out of time")
end

------------------------------------------------------------------------
-- Cars.
------------------------------------------------------------------------

-- Fetches a car's meshes if need be, and draws the car once where nobody
-- looks. Yields; at the most `seconds` for the drawing.
function Ahead.warm(carId: string, seconds: number?, still: (() -> boolean)?)
	local entry = ConfigLoader.entry(carId)
	BodyBuilder.preload(entry, PreloadConfig.viewMeshSeconds)
	local camera = Workspace.CurrentCamera
	if not camera or (still and not still()) then
		return
	end
	local parts = BodyBuilder.loose(ConfigLoader.forCar(carId), entry)
	local folder = Instance.new("Folder")
	folder.Name = "AheadWarm"
	folder.Parent = Workspace
	for i, p in parts do
		p.Anchored = true
		p.CastShadow = false
		p.CFrame = camera.CFrame * CFrame.new(0, 0, PreloadConfig.warmBehind)
		p.Parent = folder
		if i % PreloadConfig.warmPieces == 0 then
			RunService.RenderStepped:Wait()
		end
	end
	local ids = idsOf(parts :: any)
	local began = os.clock()
	for _ = 1, 2 do
		RunService.RenderStepped:Wait()
	end
	while loadingOf(ids) > 0 and os.clock() - began < (seconds or PreloadConfig.warmSeconds) and (not still or still()) do
		RunService.RenderStepped:Wait()
	end
	folder:Destroy()
end

-- A car's files, gently: meshes a few at a time, then its textures.
function Ahead.car(carId: string, spare: boolean?): Job
	return {
		id = `car {carId}`,
		spare = spare,
		run = function(go)
			local entry = ConfigLoader.entry(carId)
			BodyBuilder.fetch(entry, PreloadConfig.meshesAtOnce, go)
			local images: { string } = {}
			for _, list in { entry.body.pieces, entry.body.wheelPieces } do
				for _, piece in list do
					if piece.textureId and piece.textureId > 0 then
						table.insert(images, `rbxassetid://{piece.textureId}`)
					end
				end
			end
			pictures(images, go)
		end,
	}
end

function Ahead.pictures(id: string, images: () -> { string }): Job
	return {
		id = id,
		run = function(go)
			pictures(images(), go)
		end,
	}
end

-- Every picture named anywhere in a table of settings (a room's theme).
function Ahead.imagesIn(value: any): { string }
	local out: { string } = {}
	local seen: { [any]: boolean } = {}
	local function walk(v: any)
		if type(v) == "string" then
			if string.match(v, "^rbxassetid://%d+$") and not table.find(out, v) then
				table.insert(out, v)
			end
		elseif type(v) == "table" and not seen[v] then
			seen[v] = true
			for _, inner in v do
				walk(inner)
			end
		end
	end
	walk(value)
	return out
end

------------------------------------------------------------------------
-- The queue.
------------------------------------------------------------------------

local done: { [string]: boolean } = {}

-- Adds things in the order they are wanted; one already done or waiting is
-- left where it is.
function Ahead.plan(list: { Job })
	for _, job in list do
		local have = done[job.id]
		for _, j in jobs do
			have = have or j.id == job.id
		end
		if not have then
			table.insert(jobs, job)
		end
	end
end

-- Moves things to the front of the queue, the first named first.
function Ahead.near(ids: { string })
	for i = #ids, 1, -1 do
		for at, job in jobs do
			if job.id == ids[i] then
				table.remove(jobs, at)
				job.spare = nil
				table.insert(jobs, 1, job)
				break
			end
		end
	end
end

-- How many things are still to come (Studio's checks read it as the
-- LocalPlayer's AheadLeft).
function Ahead.left(): number
	return #jobs
end

-- A phone short of memory: nothing spare is loaded.
function Ahead.short(): boolean
	return UserInputService.TouchEnabled and not RunService:IsStudio() and Stats:GetTotalMemoryUsageMb() > PreloadConfig.touchMemoryMb
end

-- The garage's building, where every showroom stands, when it is far off
-- (the world streams).
local streamedAt = -math.huge
function Ahead.streamGarage()
	local world = Workspace:FindFirstChild("World")
	local folder = world and world:FindFirstChild("Garage")
	local at = folder and folder:GetAttribute("DoorPosition")
	if not folder or typeof(at) ~= "Vector3" or folder:FindFirstChild("Turntable", true) or os.clock() - streamedAt < PreloadConfig.streamAgainSeconds then
		return
	end
	streamedAt = os.clock()
	task.spawn(function()
		pcall(player.RequestStreamAroundAsync, player, at, 5)
	end)
end

function Ahead.start()
	RunService.RenderStepped:Connect(function(dt: number)
		frame += (dt - frame) * math.min(1, dt * 4)
	end)
	task.spawn(function()
		task.wait(PreloadConfig.startSeconds)
		while true do
			local job = jobs[1]
			if not job then
				player:SetAttribute("AheadLeft", 0)
				task.wait(1)
				continue
			end
			table.remove(jobs, 1)
			if job.spare and Ahead.short() then
				task.wait()
				continue
			end
			player:SetAttribute("AheadLeft", #jobs + 1)
			local go = pace(if job.first then PreloadConfig.firstWaitSeconds else PreloadConfig.waitSeconds)
			while not go() do
				task.wait(0.1)
			end
			local over = false
			task.spawn(function()
				local ok, err = pcall(job.run :: (() -> boolean) -> any, go)
				if not ok then
					warn(`[Ahead] {job.id}: {err}`)
				end
				over = true
			end)
			local began = os.clock()
			while not over and os.clock() - began < PreloadConfig.jobSeconds do
				task.wait(0.05)
			end
			done[job.id] = true
			task.wait(PreloadConfig.gapSeconds)
		end
	end)
end

return Ahead
