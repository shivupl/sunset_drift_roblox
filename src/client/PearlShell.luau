--!strict
--!native
-- The pearl paints around the curves of the car (the owner, 2026-12-18, with
-- four photos of colour-shift cars: "the perleceent effect is sitll not
-- threre, it shoudl work around the curves of the car").
--
-- Roblox shades one colour per part, and no material turns its hue with the
-- angle (TUNING.md "Pearl in place of Chrome" lists what was tried). What it
-- does draw is a colour per point of a mesh of our own. So a car listed in
-- Shared.PearlShells has its painted pieces as one generated mesh; this lays
-- a copy over every pearl-painted body of that car in the world, hides the
-- pieces under it (on this client), and colours each point off a ramp
-- (Shared.Pearl.ramp) by its own angle to the eye and to the sun. The body
-- is one mesh, so the colour runs across the panels unbroken, and it moves
-- as the car, the camera or the sun does.
--
-- Limits, and what happens then:
--   * It is an EditableMesh: one of the client's 8 (BEHAVIOURS.md), and in a
--     published game it needs the Mesh APIs setting. With no slot, or
--     without the setting, there is no shell and the pieces keep the
--     whole-body shift (client PearlPaint).
--   * One mesh carries one set of colours, worked out for the pearl car
--     the camera is looking at. Another car of the same model in view
--     wears the same colours.
--   * The colours are redrawn a slice of the points a frame, the slices in
--     turn, and only while the eye, the sun or the paint has moved.
local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarCosmeticMounts = require(Shared:WaitForChild("CarCosmeticMounts"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local MeshData = require(Shared:WaitForChild("MeshData"))
local Pearl = require(Shared:WaitForChild("Pearl"))
local PearlShells = require(Shared:WaitForChild("PearlShells"))
local PearlPaint = require(script.Parent:WaitForChild("PearlPaint"))

local PearlShell = {}

local R = CosmeticsConfig.render.pearl
local SLICES = 4 -- a full redraw takes this many frames
local SCAN_S = 0.25 -- how often the world is looked over for pearl bodies
local SWITCH_HOLD = 1.5 -- seconds another model must stay the one in view before its shell is built (2026-12-19, when every car got a shell: a glance past another car must not swap it)
local CURVE_STEPS = 256
local SMOOTH_PASSES = 2 -- how far a point's colour direction is evened out over its neighbours
local SMOOTH_AGREE = 0.5 -- only between neighbours within 60 degrees: not round a body line
local OUTER_MIN = 0.3 -- a point is on the outer skin when its corners face out by this much in all

-- One car model's mesh, alive while any body wears it.
type Built = {
	carId: string,
	kind: string, -- kindOf: the car, and whether without its extra
	em: EditableMesh,
	template: MeshPart,
	size: Vector3, -- the mesh's bounds, in the anchor's studs
	offset: Vector3, -- its middle, in the anchor's space
	pos: { Vector3 },
	nrm: { Vector3 },
	sliceIds: { { number } },
	sliceFrom: { number },
	sliceColors: { { Color3 } },
}
-- One body's shell.
type Worn = { part: MeshPart, anchor: BasePart, pieces: { BasePart }, base: Color3, paint: string?, k: number }

local built: Built? = nil
local building = false
local failedAt = -math.huge
-- The model the camera has been on instead of the built one, and since when.
local wanted = { id = nil :: string?, since = 0 }
local worn: { [Instance]: Worn } = {}
local folder: Folder? = nil

-- The shell's numbers, from the server the first time (MeshPost: 400 KB a
-- car, which until 2027-01-02 every player downloaded for all seventeen
-- before the game could start). Waits for them; nil if they do not come, and
-- it is asked again with the next try.
local sent: { [string]: MeshData.Piece } = {}
local function meshOf(carId: string): MeshData.Piece?
	if not sent[carId] and PearlShells[carId] then
		local remote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PearlMesh") :: RemoteFunction
		local ok, piece = pcall(function()
			return remote:InvokeServer(carId)
		end)
		if ok and piece then
			sent[carId] = piece
		end
	end
	return sent[carId]
end

-- Which shell the body `parent` of a car wears: the car's, or the one
-- without the piece that comes off (CarCosmeticMounts `extra`) while that is
-- off (CarCosmetics hides it).
local BARE = "|bare"
local function kindOf(parent: Instance, carId: string): string
	local mounts = CarCosmeticMounts.cars[carId]
	local name = mounts and mounts.extra and mounts.extra.piece
	local part = if name and PearlShells[carId].extra then parent:FindFirstChild(name) else nil
	return if part and part:IsA("BasePart") and part.Transparency >= 1 then carId .. BARE else carId
end

local function build(carId: string, kind: string): Built?
	local bare = if kind ~= carId then PearlShells[carId].extra else nil
	local piece = meshOf(carId)
	if not piece then
		return nil
	end
	local em = AssetService:CreateEditableMesh()
	if not em then
		return nil -- no slot free
	end
	local ok, result = pcall(function(): Built
		local nPos, nNrm = piece.counts[1], piece.counts[2]
		local half = Vector3.new(piece.sizeM[1], piece.sizeM[2], piece.sizeM[3]) / 2
		local posB = MeshData.base64(piece.positions)
		local nrmB = MeshData.base64(piece.normals)
		local triB = MeshData.base64(piece.triangles)
		local pos = table.create(nPos)
		for i = 0, nPos - 1 do
			pos[i + 1] = Vector3.new(buffer.readi16(posB, i * 6), buffer.readi16(posB, i * 6 + 2), buffer.readi16(posB, i * 6 + 4)) / 32767 * half
		end
		local normals = table.create(nNrm)
		for i = 0, nNrm - 1 do
			local n = Vector3.new(buffer.readi8(nrmB, i * 3), buffer.readi8(nrmB, i * 3 + 1), buffer.readi8(nrmB, i * 3 + 2))
			normals[i + 1] = if n.Magnitude > 0 then n.Unit else Vector3.yAxis
		end
		local white, opaque = table.create(nPos, Color3.new(1, 1, 1)), table.create(nPos, 1)
		local vids = em:BatchAdd(Enum.MeshAttribute.Vertex, pos) :: { number }
		local nids = em:BatchAdd(Enum.MeshAttribute.Normal, normals) :: { number }
		local cids = em:BatchAdd(Enum.MeshAttribute.Color, white, opaque) :: { number }
		-- Each point's own direction, for its colour: the mean of the
		-- normals its corners are shaded by, of the outer skin only. A
		-- store body has its door jambs and inner panels too (about half
		-- the triangles along a flank), and a flat door keeps few points
		-- after simplifying, all on its edges, where those meet it: with
		-- every corner counted, a whole door took the jambs' colour and
		-- stood orange beside a purple one (2026-12-18). So a corner
		-- counts by how squarely it faces out of the car, from the middle
		-- of the floor; the length counts least, so the bonnet and boot
		-- lid face up, not along.
		local outOf = table.create(nPos)
		for i = 1, nPos do
			local o = Vector3.new(pos[i].X, pos[i].Y + half.Y, pos[i].Z * 0.15)
			outOf[i] = if o.Magnitude > 1e-6 then o.Unit else Vector3.yAxis
		end
		local sum = table.create(nPos, Vector3.zero)
		local all = table.create(nPos, Vector3.zero)
		local function count(p: number, n: Vector3)
			local w = n:Dot(outOf[p])
			if w > 0 then
				sum[p] += n * w
			end
			all[p] += if w < 0 then -n else n
		end
		for t = 0, piece.triangleCount - 1 do
			if bare and t >= bare.first and t < bare.first + bare.count then
				continue
			end
			local o = t * 18
			local p0, n0 = buffer.readu16(triB, o), buffer.readu16(triB, o + 2)
			local p1, n1 = buffer.readu16(triB, o + 6), buffer.readu16(triB, o + 8)
			local p2, n2 = buffer.readu16(triB, o + 12), buffer.readu16(triB, o + 14)
			local f = em:AddTriangle(vids[p0 + 1], vids[p1 + 1], vids[p2 + 1])
			em:SetFaceNormals(f, { nids[n0 + 1], nids[n1 + 1], nids[n2 + 1] })
			em:SetFaceColors(f, { cids[p0 + 1], cids[p1 + 1], cids[p2 + 1] })
			count(p0 + 1, normals[n0 + 1])
			count(p1 + 1, normals[n1 + 1])
			count(p2 + 1, normals[n2 + 1])
			if t % 2000 == 1999 then
				task.wait()
			end
		end
		local nrm = table.create(nPos)
		local outer = table.create(nPos, false)
		for i = 1, nPos do
			if sum[i].Magnitude > OUTER_MIN then
				nrm[i] = sum[i].Unit
				outer[i] = true
			else
				-- No face of the skin here (a jamb, an inner panel).
				nrm[i] = if all[i].Magnitude > 1e-6 then all[i].Unit else outOf[i]
			end
		end
		-- Evened out a little along the skin (the shading keeps the sharp
		-- normals): a door's creases and handle recess drew thin red
		-- streaks across the flank otherwise.
		for _ = 1, SMOOTH_PASSES do
			local acc = table.clone(nrm)
			for t = 0, piece.triangleCount - 1 do
				local o = t * 18
				local a, b, c = buffer.readu16(triB, o) + 1, buffer.readu16(triB, o + 6) + 1, buffer.readu16(triB, o + 12) + 1
				if outer[a] and outer[b] and outer[c] then
					local na, nb, nc = nrm[a], nrm[b], nrm[c]
					if na:Dot(nb) > SMOOTH_AGREE then
						acc[a] += nb
						acc[b] += na
					end
					if na:Dot(nc) > SMOOTH_AGREE then
						acc[a] += nc
						acc[c] += na
					end
					if nb:Dot(nc) > SMOOTH_AGREE then
						acc[b] += nc
						acc[c] += nb
					end
				end
			end
			for i = 1, nPos do
				nrm[i] = if acc[i].Magnitude > 1e-6 then acc[i].Unit else nrm[i]
			end
			task.wait()
		end
		local sliceIds, sliceFrom, sliceColors = {}, {}, {}
		local per = math.ceil(nPos / SLICES)
		for s = 1, SLICES do
			local from = (s - 1) * per + 1
			local to = math.min(nPos, s * per)
			sliceFrom[s] = from
			sliceIds[s] = table.move(cids, from, to, 1, {})
			sliceColors[s] = table.create(to - from + 1, Color3.new(1, 1, 1))
		end
		local template = AssetService:CreateMeshPartAsync(Content.fromObject(em), {
			CollisionFidelity = Enum.CollisionFidelity.Box,
			RenderFidelity = Enum.RenderFidelity.Precise,
		})
		template.Anchored = false
		template.Massless = true
		template.CanCollide = false
		template.CanQuery = false
		template.CanTouch = false
		template.Color = Color3.new(1, 1, 1)
		template.Material = R.material
		template.MaterialVariant = R.variant
		template.Name = "PearlShell"
		return {
			carId = carId,
			kind = kind,
			em = em,
			template = template,
			size = half * 2,
			offset = Vector3.new(piece.offsetM[1], piece.offsetM[2], piece.offsetM[3]),
			pos = pos,
			nrm = nrm,
			sliceIds = sliceIds,
			sliceFrom = sliceFrom,
			sliceColors = sliceColors,
		}
	end)
	if not ok then
		em:Destroy() -- a failed build must not keep its slot
		warn(`[PearlShell] {carId}: {result}`)
		return nil
	end
	return result
end

local function show(pieces: { BasePart }, shown: boolean)
	for _, p in pieces do
		if p.Parent then
			p.LocalTransparencyModifier = if shown then 0 else 1
		end
	end
end

local function drop(key: Instance)
	local w = worn[key]
	if w then
		worn[key] = nil
		w.part:Destroy()
		show(w.pieces, true)
	end
end

local function free()
	local b = built
	if b then
		built = nil
		b.template:Destroy()
		b.em:Destroy()
	end
end

local function shellFolder(): Folder
	local f = folder
	if f and f.Parent then
		return f
	end
	local made = Instance.new("Folder")
	made.Name = "PearlShells"
	made.Parent = workspace
	folder = made
	return made
end

-- What was last drawn, to redraw only on a change.
local last = { eye = Vector3.zero, sun = Vector3.zero, base = Color3.new(), cfg = nil :: Pearl.Config?, key = nil :: Instance?, left = 0, slice = 0 }
local ramp: { Color3 } = {}
local curve: { number } = table.create(CURVE_STEPS + 1, 0)

-- Looks the world over: a shell for every pearl body of a car that has one,
-- none for a body that is gone or no longer pearl.
local function scan()
	local groups: { [Instance]: { BasePart } } = {}
	for _, inst in CollectionService:GetTagged(PearlPaint.TAG) do
		local parent = inst.Parent
		-- (Not on a car with mods: the shell is the whole car, and would draw
		-- the panels that are off. Its pieces wear the pearl themselves.)
		if parent and not parent:GetAttribute("Modded") and inst:IsA("BasePart") and inst:IsDescendantOf(workspace) and PearlShells[inst:GetAttribute(PearlPaint.CAR) :: any] then
			local g = groups[parent]
			if not g then
				g = {}
				groups[parent] = g
			end
			table.insert(g, inst)
		end
	end
	for key, w in worn do
		if not groups[key] or not w.anchor.Parent or not w.part.Parent then
			drop(key)
		end
	end
	if next(groups) == nil then
		if built and not building then
			free() -- the slot goes back
		end
		return
	end
	-- One model's mesh at a time (a client has 8 EditableMeshes for every
	-- feature): the model of the car most in view. Another model takes the
	-- slot once it has been the one in view for SWITCH_HOLD seconds.
	local camera = workspace.CurrentCamera
	local want: string? = nil
	local inUse = false -- some body in the world still wants the built one
	if camera then
		local best = -math.huge
		for key, pieces in groups do
			local carId = pieces[1]:GetAttribute(PearlPaint.CAR) :: string
			local kind = kindOf(key, carId)
			if built and built.kind == kind then
				inUse = true
			end
			for _, p in pieces do
				if p.Name == PearlShells[carId].anchor then
					local score = Pearl.inView(camera.CFrame.Position, camera.CFrame.LookVector, p.Position)
					if score > best then
						best, want = score, kind
					end
				end
			end
		end
	end
	local current = built
	if current and want and current.kind ~= want and not building then
		-- (At once when no body wants the built one: a piece just taken
		-- off or put back.)
		if wanted.id ~= want and inUse then
			wanted.id, wanted.since = want, os.clock()
		elseif not inUse or os.clock() - wanted.since >= SWITCH_HOLD then
			for key in worn do
				drop(key)
			end
			free()
			wanted.id = nil
		end
	else
		wanted.id = nil
	end
	for key, pieces in groups do
		local carId = pieces[1]:GetAttribute(PearlPaint.CAR) :: string
		local shell = PearlShells[carId]
		local anchor: BasePart? = nil
		for _, p in pieces do
			if p.Name == shell.anchor then
				anchor = p
			end
		end
		if not anchor then
			continue
		end
		local have = built
		local kind = kindOf(key, carId)
		if not have then
			if kind ~= want or building or os.clock() - failedAt < 5 then
				continue
			end
			building = true
			have = build(carId, kind)
			building = false
			if not have then
				failedAt = os.clock()
				return
			end
			built = have
			last.left = 0
			last.cfg = nil
		end
		local b = have :: Built
		if b.kind ~= kind then
			if worn[key] then
				drop(key)
			end
			continue -- one model's mesh at a time
		end
		if worn[key] and worn[key].anchor ~= anchor then
			drop(key)
		end
		local live: Worn
		if worn[key] then
			live = worn[key]
		else
			local k = anchor.Size.X / shell.anchorSize.X
			local part = b.template:Clone()
			part.Size = b.size * k
			part.CFrame = anchor.CFrame * CFrame.new(b.offset * k)
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = anchor
			weld.Part1 = part
			weld.Parent = part
			part.Parent = shellFolder()
			live = { part = part, anchor = anchor, pieces = pieces, base = Color3.new(), k = k }
			worn[key] = live
		end
		live.pieces = pieces
		live.part.Transparency = anchor.Transparency
		-- The finish's material, as CarCosmetics put it on the pieces: the
		-- pearl coat under Factory and Gloss, the finish's own otherwise.
		live.part.Material = anchor.Material
		live.part.MaterialVariant = anchor.MaterialVariant
		live.part.Reflectance = anchor.Reflectance
		local base = anchor:GetAttribute(PearlPaint.BASE)
		if typeof(base) == "Color3" then
			live.base = base
		end
		local paintId = anchor:GetAttribute(PearlPaint.PAINT)
		live.paint = if type(paintId) == "string" then paintId else nil
		show(pieces, false)
	end
end

-- Draws the next slice of points for the body nearest the camera.
local function draw()
	local b = built
	local camera = workspace.CurrentCamera
	if not b or not camera then
		return
	end
	local eyeWorld = camera.CFrame.Position
	local look = camera.CFrame.LookVector
	-- The body the camera is looking at: the one nearest the middle of the
	-- view, the closer of two there (2026-12-18: by distance alone the
	-- garage drew for the parked car behind the camera, 32.6 studs away,
	-- and not the previewed one in front, 34.4).
	local key: Instance? = nil
	local near: Worn? = nil
	local best = -math.huge
	for k, w in worn do
		local score = Pearl.inView(eyeWorld, look, w.part.Position)
		if score > best then
			best, key, near = score, k, w
		end
	end
	if not near then
		return
	end
	local cfg = PearlPaint.config(near.paint)
	local frame = near.part.CFrame
	-- The eye and the sun in the mesh's own space and size.
	local eye = frame:PointToObjectSpace(eyeWorld) / near.k
	local sunWorld = Lighting:GetSunDirection()
	local sun = if sunWorld.Y > 0 then frame:VectorToObjectSpace(sunWorld) else Vector3.zero
	if cfg ~= last.cfg or near.base ~= last.base then
		last.cfg = cfg
		last.base = near.base
		ramp = Pearl.ramp(near.base, cfg)
		for i = 0, CURVE_STEPS do
			curve[i + 1] = (i / CURVE_STEPS) ^ cfg.viewCurve
		end
		last.left = SLICES
	end
	if key ~= last.key or (eye - last.eye).Magnitude > 0.02 * (eye.Magnitude + 1) or (sun - last.sun).Magnitude > 0.01 then
		last.key = key
		last.eye = eye
		last.sun = sun
		last.left = SLICES
	end
	if last.left <= 0 then
		return
	end
	-- The slices take strict turns. Starting again from the first on every
	-- change left the later ones stale while the camera kept drifting: in
	-- the garage one rear door stood orange beside a purple one, with a
	-- crisp edge (2026-12-18).
	last.left -= 1
	last.slice = last.slice % SLICES + 1
	local s = last.slice
	local ids, colors, from = b.sliceIds[s], b.sliceColors[s], b.sliceFrom[s]
	local pos, nrm = b.pos, b.nrm
	local steps, push, start, travel = cfg.rampSteps, cfg.sunPush, cfg.start, cfg.travel
	eye, sun = last.eye, last.sun
	for j = 1, #ids do
		local i = from + j - 1
		local n = nrm[i]
		local facing = math.abs(n:Dot((eye - pos[i]).Unit))
		local u = start + travel * curve[math.floor((1 - math.min(facing, 1)) * CURVE_STEPS) + 1] + push * math.max(0, n:Dot(sun))
		colors[j] = ramp[math.floor(math.clamp(u, 0, 1) * steps + 0.5) + 1]
	end
	b.em:BatchSetValues(ids, colors)
end

function PearlShell.start()
	local since = 0
	RunService.RenderStepped:Connect(function(dt: number)
		since += dt
		if since >= SCAN_S and not building then
			since = 0
			task.spawn(scan)
		end
		draw()
	end)
end

return PearlShell
