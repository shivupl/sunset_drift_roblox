--!strict
-- Mounts a car's Body onto its built Rig: MeshParts only, every one
-- massless, non-colliding, unqueryable and untouchable, welded to a mount
-- attachment. It adds nothing to the physics: the assembly's mass, centre of
-- mass and collision are exactly the rig's, and the suspension rays already
-- ignore the whole car.
--
-- Runs on each client (CarBodies), never the server: a generated mesh is an
-- EditableMesh, which does not replicate, and a body is visual only, so
-- every client building its own costs the network nothing.
--
-- A piece's mesh is an uploaded asset (meshId, loaded once per id with
-- CreateMeshPartAsync) or generated data (mesh, decoded once by MeshData);
-- the asset wins when a piece has both.
-- A piece whose mesh is not here is left off, with a warning if it failed, and
-- the body says how many are missing (BodyBuilder.SHORT); client LateBody
-- builds it again when they have come. (Until 2026-12-28 a plain box stood in
-- for each, and pictures of cars were kept with their boxes.)
local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = script.Parent
local CarConfig = require(Shared.CarConfig)
local VehicleRig = require(Shared.VehicleRig)
local CarShadows = require(Shared.CarShadows)
local MeshData = require(Shared.MeshData)

type Config = CarConfig.Config
type BodyPiece = VehicleRig.BodyPiece

local BodyBuilder = {}

-- On a body folder: how many of the car's uploaded meshes it was built without
-- (nil: none).
BodyBuilder.SHORT = "ShortOf"

local assetTemplates: { [number]: MeshPart } = {}
local LOAD_ATTEMPTS = 3
-- How long a car waits for its meshes before it is built without the rest.
local PRELOAD_TIMEOUT = 30
-- A mesh that would not load is asked for again by the next car built after
-- this long. (Until 2026-12-23 it stayed a grey box for the whole session.)
local RETRY_AFTER = 20
-- A gentle fetch (BodyBuilder.fetch) that has heard nothing for this long
-- gives up on what is left; the car's own build asks again.
local STUCK_AFTER = 12
local failed: { [string]: string } = {}
local missedAt: { [number]: number } = {}
-- Being fetched now: a second asker waits for the first's answer.
local loading: { [number]: boolean } = {}

local function missed(meshId: number): boolean
	local at = missedAt[meshId]
	return at ~= nil and os.clock() - at < RETRY_AFTER
end

local function assetTemplate(meshId: number): MeshPart?
	while loading[meshId] do
		task.wait()
	end
	if assetTemplates[meshId] then
		return assetTemplates[meshId]
	end
	if missed(meshId) then
		return nil
	end
	loading[meshId] = true
	-- A store car is dozens of meshes and the asset service drops the odd
	-- fetch ("could not fetch"); a second try almost always gets it.
	local ok, result
	for attempt = 1, LOAD_ATTEMPTS do
		ok, result = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromAssetId(meshId), {
				CollisionFidelity = Enum.CollisionFidelity.Box,
				RenderFidelity = Enum.RenderFidelity.Automatic,
			})
		end)
		if ok and result then
			assetTemplates[meshId] = result
			missedAt[meshId] = nil
			loading[meshId] = nil
			return result
		end
		if attempt < LOAD_ATTEMPTS then
			task.wait(attempt)
		end
	end
	missedAt[meshId] = os.clock()
	loading[meshId] = nil
	warn(`[BodyBuilder] mesh {meshId} failed to load ({result}); its piece is left off`)
	return nil
end

-- The generated data for "Module/Piece", or nil.
function BodyBuilder.meshData(path: string): MeshData.Piece?
	local moduleName, pieceName = string.match(path, "^([%w_]+)/([%w_]+)$")
	local folder = Shared:FindFirstChild("CarMeshes")
	local module = if folder and moduleName then folder:FindFirstChild(moduleName) else nil
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local data = (require :: any)(module)
	return data[pieceName :: string]
end

local warnedEditable = false
local warnedBudget = false

-- Holds the generated mesh at path for one car: its template, or nil (the
-- piece is left off). Each non-nil answer is one hold, given back by
-- releaseData. A broken piece is remembered and not tried again; a full
-- EditableMesh budget is not, because a slot comes free when a car goes.
local function acquireData(path: string): MeshPart?
	if failed[path] then
		return nil
	end
	local piece = BodyBuilder.meshData(path)
	if not piece then
		failed[path] = "no such generated mesh"
		warn(`[BodyBuilder] no generated mesh {path}; the piece is left off`)
		return nil
	end
	local ok, result = pcall(MeshData.acquire, piece)
	if ok then
		return result
	end
	local why = tostring(result)
	if string.find(why, MeshData.BUDGET_ERROR, 1, true) then
		if not warnedBudget then
			warnedBudget = true
			warn(
				`[BodyBuilder] out of EditableMesh slots (8 per client) at {path}: generated pieces are left off`
					.. " until a car goes. Upload them and give each its meshId (tools/carbody/README.md) to need none."
			)
		end
		return nil
	end
	failed[path] = why
	if string.find(why, "EditableMesh is not accessible", 1, true) then
		if not warnedEditable then
			warnedEditable = true
			warn(
				"[BodyBuilder] generated car meshes need EditableMesh, which this experience has off. Turn on"
					.. " 'Allow Mesh / Image APIs' (Studio: File > Game Settings > Security; published: Creator"
					.. " Dashboard), or import assets/cars/upload/<Car>.obj with the 3D Importer and give each"
					.. " piece its meshId (RIG_SPEC.md 7). Those pieces are left off until then."
			)
		end
	else
		warn(`[BodyBuilder] generated mesh {path} failed ({why}); the piece is left off`)
	end
	return nil
end

local function releaseData(path: string)
	local piece = BodyBuilder.meshData(path)
	if piece then
		MeshData.release(piece)
	end
end

-- The uploaded meshes a car still needs, each once.
local function lacking(entry: VehicleRig.CarEntry): { number }
	local out: { number } = {}
	local seen: { [number]: boolean } = {}
	for _, list in { entry.body.pieces, entry.body.wheelPieces } do
		for _, piece in list do
			local id = piece.meshId
			if id and not seen[id] and not assetTemplates[id] and not missed(id) then
				seen[id] = true
				table.insert(out, id)
			end
		end
	end
	return out
end

-- How many of them are not here, tried or not.
function BodyBuilder.missing(entry: VehicleRig.CarEntry): number
	local n = 0
	local seen: { [number]: boolean } = {}
	for _, list in { entry.body.pieces, entry.body.wheelPieces } do
		for _, piece in list do
			local id = piece.meshId
			if id and not seen[id] then
				seen[id] = true
				if not assetTemplates[id] then
					n += 1
				end
			end
		end
	end
	return n
end

-- The meshes of a car's kit (client CarKit), by id: whether one is here, which
-- of a list are not (one that just failed counts as tried), and a fetch of
-- them that yields until each has come or failed.
function BodyBuilder.has(meshId: number): boolean
	return (assetTemplates[meshId] :: MeshPart?) ~= nil
end

function BodyBuilder.lackingIds(ids: { number }): { number }
	local out: { number } = {}
	for _, id in ids do
		if not assetTemplates[id] and not missed(id) then
			table.insert(out, id)
		end
	end
	return out
end

function BodyBuilder.fetchIds(ids: { number })
	local pending = 0
	for _, id in BodyBuilder.lackingIds(ids) do
		pending += 1
		task.spawn(function()
			assetTemplate(id)
			pending -= 1
		end)
	end
	local deadline = os.clock() + PRELOAD_TIMEOUT
	while pending > 0 and os.clock() < deadline do
		task.wait(0.05)
	end
end

-- Whether every uploaded mesh of a car is here (or was tried just now and
-- would not come).
function BodyBuilder.fetched(entry: VehicleRig.CarEntry): boolean
	return #lacking(entry) == 0
end

-- The same meshes ahead of need (client Ahead): `atOnce` at a time, and only
-- while `go` says so. Yields until each has come or failed; false when some
-- are still on their way after hearing nothing for STUCK_AFTER.
function BodyBuilder.fetch(entry: VehicleRig.CarEntry, atOnce: number, go: () -> boolean): boolean
	local ids = lacking(entry)
	local at, working = 0, 0
	local heard = os.clock()
	local over = false
	for _ = 1, math.min(atOnce, #ids) do
		working += 1
		task.spawn(function()
			while at < #ids and not over do
				if not go() then
					heard = os.clock()
					task.wait(0.1)
					continue
				end
				at += 1
				assetTemplate(ids[at])
				heard = os.clock()
			end
			working -= 1
		end)
	end
	while working > 0 and os.clock() - heard < STUCK_AFTER do
		task.wait(0.05)
	end
	over = true
	return BodyBuilder.fetched(entry)
end

-- Loads every uploaded mesh a car needs, up front, so building never yields
-- halfway. Asset meshes are fetched all at once: one at a time, a store car's
-- 90-odd meshes took most of a minute and the car sat there as a bare rig.
-- Generated pieces are made by mount, which holds them for the car's life.
-- Waits `seconds` at the most (unset: PRELOAD_TIMEOUT).
-- Returns how many pieces have a mesh ready or generated data to make one.
function BodyBuilder.preload(entry: VehicleRig.CarEntry, seconds: number?): number
	local pending = 0
	for _, id in lacking(entry) do
		pending += 1
		task.spawn(function()
			assetTemplate(id)
			pending -= 1
		end)
	end
	local deadline = os.clock() + (seconds or PRELOAD_TIMEOUT)
	while pending > 0 and os.clock() < deadline do
		task.wait(0.05)
	end
	local n = 0
	for _, list in { entry.body.pieces, entry.body.wheelPieces } do
		for _, piece in list do
			local ready = if piece.meshId
				then (if assetTemplates[piece.meshId] then true else false)
				else piece.mesh ~= nil and not failed[piece.mesh :: string] and BodyBuilder.meshData(piece.mesh :: string) ~= nil
			if ready then
				n += 1
			end
		end
	end
	return n
end

local LAMP_OFF_TRANSPARENCY = 0.65 -- unlit: a clear lens, the housing shows through

local function makePiece(piece: BodyPiece, t: MeshPart?, body: VehicleRig.BodySpec, mps: number, k: number, name: string): BasePart
	local paint = body.paint
	local part: BasePart
	if t then
		local m = t:Clone()
		if not piece.look then
			local textureId = piece.textureId or 0
			m.TextureID = if textureId > 0 then `rbxassetid://{textureId}` else ""
		end
		part = m
	else
		part = Instance.new("Part")
	end
	part.Name = name
	part.Size = Vector3.new(piece.sizeM[1], piece.sizeM[2], piece.sizeM[3]) * (k / mps)
	part.Color = if piece.paint then paint else (piece.color or Color3.fromRGB(160, 160, 160))
	part:SetAttribute("Painted", if piece.paint then true else nil) -- CarCosmetics repaints these
	part.Material = piece.material or Enum.Material.SmoothPlastic
	part.Transparency = piece.transparency or 0
	part.CastShadow = piece.castShadow ~= false
	if piece.lamp and body.lamps then
		-- Unlit: tinted glass over the housing. setLamps makes it Neon.
		part.Color = (body.lamps :: any)[piece.lamp]
		part.Material = Enum.Material.Glass
		part.Transparency = LAMP_OFF_TRANSPARENCY
		part.CastShadow = false
		part:SetAttribute(VehicleRig.LAMP_ATTRIBUTE, piece.lamp)
	end
	if piece.look and t then
		local looks = ReplicatedStorage:FindFirstChild("CarLooks")
		local lookTemplate = looks and looks:FindFirstChild(piece.look)
		if lookTemplate and lookTemplate:IsA("SurfaceAppearance") then
			local sa = lookTemplate:Clone()
			if piece.paint then
				sa.Color = paint
			end
			sa.Parent = part
		else
			warn(`[BodyBuilder] no SurfaceAppearance "{piece.look}" in ReplicatedStorage.CarLooks`)
		end
	end
	-- Never part of the physics.
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.EnableFluidForces = false
	return part
end

local function mount(part: BasePart, at: Attachment, offset: CFrame, parent: Instance)
	part.CFrame = at.WorldCFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = at.Parent :: BasePart
	weld.Part1 = part
	weld.Parent = part
	part.Parent = parent
end

-- One piece of a kit, its mesh fetched already, and its place on a car: made
-- and welded as the body's own are.
function BodyBuilder.piece(piece: BodyPiece, meshId: number, entry: VehicleRig.CarEntry, mps: number, name: string): BasePart
	local part = makePiece(piece, assetTemplates[meshId], entry.body, mps, VehicleRig.scaleOf(entry), name)
	-- Only the panels are marked to cast (the kit's castShadow): a clip or a
	-- hose is not worth a shadow.
	part.CastShadow = piece.castShadow == true
	return part
end

function BodyBuilder.place(part: BasePart, at: Attachment, offset: CFrame, parent: Instance)
	mount(part, at, offset, parent)
end

-- A car's uploaded pieces, loose, as mount would make them (those whose
-- meshes are here): for drawing once out of sight (client Ahead.warm).
function BodyBuilder.loose(cfg: Config, entry: VehicleRig.CarEntry): { BasePart }
	local k = VehicleRig.scaleOf(entry)
	local out: { BasePart } = {}
	for _, list in { entry.body.pieces, entry.body.wheelPieces } do
		for _, piece in list do
			local t = if piece.meshId then assetTemplates[piece.meshId] else nil
			if t then
				table.insert(out, makePiece(piece, t, entry.body, cfg.units.metersPerStud, k, "Loose"))
			end
		end
	end
	return out
end

-- Builds the Body folder on a rig built by RigBuilder. On a car already in
-- the world the pieces are placed from the mounts as they are now, which is
-- right for the hubs (they carry the wheels wherever they sit) and for the
-- chassis.
-- `seconds`: how long its meshes are waited for (BodyBuilder.preload).
function BodyBuilder.mount(model: Model, cfg: Config, entry: VehicleRig.CarEntry, seconds: number?): Folder
	BodyBuilder.preload(entry, seconds)
	local handles = VehicleRig.handles(model)
	local carId = model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) :: string?
	local mps = cfg.units.metersPerStud
	local k = VehicleRig.scaleOf(entry)
	local folder = Instance.new("Folder")
	folder.Name = VehicleRig.BODY
	local short = BodyBuilder.missing(entry)
	folder:SetAttribute(BodyBuilder.SHORT, if short > 0 then short else nil)
	-- The generated pieces this car holds (MeshData.acquire), one hold per
	-- path, given back when the car goes so its EditableMesh slots come free.
	local held: { [string]: MeshPart } = {}
	local asked: { [string]: boolean } = {}
	local function templateFor(piece: BodyPiece): MeshPart?
		if piece.meshId then
			-- What the wait above brought; one still on its way is not waited
			-- for again, piece by piece.
			return assetTemplates[piece.meshId]
		end
		local path = piece.mesh :: string
		if not asked[path] then
			asked[path] = true
			local t = acquireData(path)
			if t then
				held[path] = t
			end
		end
		return held[path]
	end
	for _, piece in entry.body.pieces do
		-- A piece whose mesh is not here (still on its way, failed, or a
		-- generated one with EditableMesh off or out of slots) is left off: a
		-- stand-in box the size of a whole-car chrome piece covered the Batrol
		-- (the owner, 2026-09-25: no chrome until the upload rather than a box).
		local t = templateFor(piece)
		if (piece.meshId or piece.mesh) and not t then
			continue
		end
		local part = makePiece(piece, t, entry.body, mps, k, piece.name)
		CarShadows.apply(part, carId, piece.name)
		mount(part, handles.bodyMount, VehicleRig.pieceCFrame(piece, mps, false, k), folder)
	end
	for _, w in VehicleRig.WHEELS do
		local hub = handles.hubs[w.name]
		for _, piece in entry.body.wheelPieces do
			local t = templateFor(piece)
			if (piece.meshId or piece.mesh) and not t then
				continue
			end
			local part = makePiece(piece, t, entry.body, mps, k, `{piece.name}_{w.name}`)
			mount(part, hub.mount, VehicleRig.pieceCFrame(piece, mps, not w.left, k), folder)
		end
	end
	if next(held) then
		local released = false
		local function release()
			if released then
				return
			end
			released = true
			for path in held do
				releaseData(path)
			end
		end
		-- A car swap destroys the old model; a body rebuilt in place drops its
		-- folder. Either way nothing shows these clones any more.
		model.Destroying:Connect(release)
		folder.Destroying:Connect(release)
		model.AncestryChanged:Connect(function()
			if not model:IsDescendantOf(game) then
				release()
			end
		end)
		folder.AncestryChanged:Connect(function()
			if not folder:IsDescendantOf(model) then
				release()
			end
		end)
		if not model.Parent then
			release() -- the car went while its pieces were being made
		end
	end
	-- Plates: a thin quad on each plate mount with the texture on its outer
	-- face. The plate system swaps textures through setPlateTexture.
	local plates = entry.body.plates
	if plates then
		local w, h = VehicleRig.PLATE_SIZE_M[1], VehicleRig.PLATE_SIZE_M[2]
		local mounts: { { name: string, at: Attachment? } } = {
			{ name = "PlateFront", at = handles.plates.front },
			{ name = "PlateRear", at = handles.plates.rear },
		}
		for _, m in mounts do
			local at = m.at
			if not at then
				continue
			end
			local plate = Instance.new("Part")
			plate.Name = m.name
			plate.Size = Vector3.new(w, h, 0.004) * (k / mps)
			plate.Color = Color3.fromRGB(244, 244, 240)
			plate.Material = Enum.Material.SmoothPlastic
			plate.CastShadow = false
			plate.Anchored = false
			plate.Massless = true
			plate.CanCollide = false
			plate.CanQuery = false
			plate.CanTouch = false
			local decal = Instance.new("Decal")
			decal.Name = "PlateTexture"
			decal.Face = Enum.NormalId.Front -- -Z of the part, which the mount points outward
			decal.Texture = `rbxassetid://{plates.textureId}`
			decal.Parent = plate
			mount(plate, at, CFrame.identity, folder)
		end
	end
	folder.Parent = model
	return folder
end

-- Lights the lamps of a mounted body: head and tail each on (Neon, their
-- colour) or off (tinted glass). Leaves a kind alone when it is nil.
function BodyBuilder.setLamps(model: Model, state: { head: boolean?, tail: boolean? })
	local body = model:FindFirstChild(VehicleRig.BODY)
	if not body then
		return
	end
	for _, part in body:GetChildren() do
		local kind = part:GetAttribute(VehicleRig.LAMP_ATTRIBUTE)
		local on = if kind then (state :: any)[kind] else nil
		if on ~= nil and part:IsA("BasePart") then
			part.Material = if on then Enum.Material.Neon else Enum.Material.Glass
			part.Transparency = if on then 0 else LAMP_OFF_TRANSPARENCY
		end
	end
end

-- Puts a texture on a mounted body's plates ("front", "rear" or both).
function BodyBuilder.setPlateTexture(model: Model, textureId: number, which: ("front" | "rear")?)
	local body = model:FindFirstChild(VehicleRig.BODY)
	if not body then
		return
	end
	local names: { string } = if which == "front" then { "PlateFront" } elseif which == "rear" then { "PlateRear" } else { "PlateFront", "PlateRear" }
	for _, name in names do
		local plate = body:FindFirstChild(name)
		local decal = plate and plate:FindFirstChild("PlateTexture")
		if decal and decal:IsA("Decal") then
			decal.Texture = `rbxassetid://{textureId}`
		end
	end
end

return BodyBuilder
