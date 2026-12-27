--!strict
-- A panel comes off the garage's car, or goes on it, in sight
-- (garage-feel-brief, 2026-12-27; the owner, of a web concept beside the game:
-- "how a panel comes off and goes on" was better there). The numbers are
-- GarageConfig.flight.
--
-- Only a show over the top: CarCosmetics and CarKit dress the car as they
-- always have, at once, and that is the car's true look. This compares the car
-- before and after (CarCosmetics.changing) and
--   * for a panel that went, flies a copy away; what is under it shows from
--     the first frame;
--   * for a panel that came, flies a copy in, and until it lands keeps the
--     real one out of sight and what was under it standing.
-- The turntable's car in the garage only (GarageView tells it which), never
-- the driven one, the dealership's or a pack's.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarCosmeticMounts = require(Shared:WaitForChild("CarCosmeticMounts"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Client = script.Parent.Parent
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local CarKit = require(Client:WaitForChild("CarKit"))

local PanelFlight = {}

local F = GarageConfig.flight
local STOCK = CarMods.STOCK
local SLOWEST = 1 / 20 -- a frame longer than this (the car being dressed) counts as this

-- The panels, and how much of each an option leaves on: to less, the old one
-- comes off; to more, the new one goes on.
type Panel = { id: string, slot: string, side: string? }
local PANELS: { Panel } = {
	{ id = "front_bumper", slot = "front_bumper" },
	{ id = "rear_bumper", slot = "rear_bumper" },
	{ id = "grille", slot = "grille" },
	{ id = "bonnet", slot = "bonnet" },
	{ id = "fender_left", slot = "fenders", side = "left off" },
	{ id = "fender_right", slot = "fenders", side = "right off" },
}
local GONE: { [string]: number } = {
	[STOCK] = 0,
	["left corner cut"] = 1,
	["right corner cut"] = 1,
	["both corners cut"] = 2,
	hammered = 1,
	["black mesh"] = 1,
	off = 3,
	removed = 3,
	["left off"] = 3,
	["right off"] = 3,
}
local PLATE_ON: { [string]: string } = { front_bumper = "PlateFront", rear_bumper = "PlateRear" }

-- What a panel is with these choices: an option of its slot (a fender's own
-- side of "both off").
local function optionOf(panel: Panel, picks: CarMods.Choices): string
	local now = picks[panel.slot] or STOCK
	local side = panel.side
	if side then
		return if now == side or now == "both off" then side else STOCK
	end
	return now
end

type Piece = { part: BasePart, at: CFrame, size: Vector3 } -- `at`: from the chassis
type Flight = { pieces: { Piece }, dir: Vector3, centre: Vector3, axis: Vector3, putting: boolean }
type Show = {
	chassis: BasePart,
	folder: Folder,
	flights: { Flight },
	standing: { Piece }, -- what was under a panel on its way back
	veiled: { BasePart }, -- the car's real pieces, out of sight until it lands
	guis: { { gui: SurfaceGui, far: number } }, -- and a plate's face
	k: number,
}

local watched: Model? = nil
local quiet = false
local show: Show? = nil

-- The flight over, wherever it is: the car as it truly is.
local function land()
	local s = show
	show = nil
	if not s then
		return
	end
	s.folder:Destroy()
	for _, part in s.veiled do
		part.LocalTransparencyModifier = 0
	end
	for _, g in s.guis do
		g.gui.MaxDistance = g.far
	end
end

local function loose(part: BasePart)
	for _, d in part:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer") or d:IsA("Light") then
			d:Destroy()
		end
	end
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.LocalTransparencyModifier = 0
end

local function matches(name: string, patterns: { [string]: boolean }): boolean
	if patterns[name] then
		return true
	end
	for p in patterns do
		local stem = string.match(p, "^(.*)%*$")
		if stem and string.sub(name, 1, #stem) == stem then
			return true
		end
	end
	return false
end

-- The names of what a panel is made of when it is on as `on` and would be
-- `off`: the car's own pieces and the kit's, and what sits on them (film,
-- dust, holders, badges; patterns).
local function madeOf(kit: CarMods.Kit, panel: Panel, on: string, off: string): { [string]: boolean }
	local out: { [string]: boolean } = {}
	local hides = kit.hides[panel.slot] or {}
	for _, name in hides[off] or {} do
		out[name] = true
	end
	for _, name in hides[on] or {} do
		out[name] = nil
	end
	for name, piece in kit.pieces do
		if piece.slot == panel.slot and piece.option == on then
			out[name] = true
		end
	end
	local stays: { [string]: boolean } = {}
	for _, c in kit.clashes do
		if c.slot == panel.slot and c.option == on then
			for _, p in c.hide do
				stays[p] = true
			end
		end
	end
	for _, c in kit.clashes do
		if c.slot == panel.slot and c.option == off then
			for _, p in c.hide do
				if not stays[p] then
					out[p] = true
				end
			end
		end
	end
	return out
end

local function flight(id: string, pieces: { Piece }, putting: boolean): Flight
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in pieces do
		lo = lo:Min(p.at.Position - p.size / 2)
		hi = hi:Max(p.at.Position + p.size / 2)
	end
	local d = F.dirs[id]
	-- Its top tips the way it goes.
	local flat = Vector3.new(d.X, 0, d.Z)
	return { pieces = pieces, dir = d, centre = (lo + hi) / 2, axis = Vector3.yAxis:Cross(flat).Unit, putting = putting }
end

type Seen = { at: CFrame, size: Vector3, transparency: number }

-- CarCosmetics.changing: about to put `look` on; what it returns runs once
-- the panels are as they will be.
local function changing(model: Model, look: CarLook.Look, carId: string): (() -> ())?
	if model ~= watched then
		return nil
	end
	local kit = CarMods.kitOf(carId)
	local was = CarKit.now(model)
	local had: CarMods.Choices = if was then was.picks else {}
	local mounts = CarCosmeticMounts.cars[carId]
	local extra = mounts and mounts.extra
	local handles = VehicleRig.handles(model)
	local body, chassis = handles.body, handles.chassis
	if not body then
		return nil
	end
	-- Anything to fly? (A stance slider dresses the car every frame.)
	local maybe = false
	if kit then
		local will = CarMods.shown(carId, look)
		for _, panel in PANELS do
			maybe = maybe or optionOf(panel, had) ~= optionOf(panel, will)
		end
	end
	local extraPart = extra and body:FindFirstChild(extra.piece)
	if extra and extraPart and extraPart:IsA("BasePart") then
		local off = (look :: any)[extra.slot] == CarLook.OFF or (look.mods ~= nil and kit ~= nil)
		maybe = maybe or off == (extraPart.Transparency < 1)
	end
	if not maybe then
		return nil
	end
	-- (Tapped again on the way: the first is over.)
	land()
	if quiet then
		-- The saved look, its meshes late.
		quiet = CarKit.waiting(model)
		return nil
	end
	local ok, reduced = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	if ok and reduced then
		return nil
	end

	local before: { [BasePart]: Seen } = {}
	for _, part in body:GetChildren() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			before[part] = { at = chassis.CFrame:ToObjectSpace(part.CFrame), size = part.Size, transparency = part.Transparency }
		end
	end
	local plates: { [string]: BasePart } = {}
	local folderP = model:FindFirstChild("Plates")
	for _, part in (if folderP then folderP:GetChildren() else {}) :: { Instance } do
		if part:IsA("BasePart") then
			plates[part.Name] = part
		end
	end
	local platesOff = model:GetAttribute(CarKit.PLATES_OFF)
	local dropped: { [BasePart]: boolean } = {}
	CarKit.letGo = function(from: Model, part: BasePart): boolean
		if from ~= model then
			return false
		end
		part.Parent = nil
		dropped[part] = true
		return true
	end

	return function()
		CarKit.letGo = nil
		local is = CarKit.now(model)
		local has: CarMods.Choices = if is then is.picks else {}
		local folder = Instance.new("Folder")
		folder.Name = "PanelFlight"
		local s: Show = { chassis = chassis, folder = folder, flights = {}, standing = {}, veiled = {}, guis = {}, k = 0 }
		local anyBack = false

		local function piece(part: BasePart, at: CFrame, size: Vector3): Piece
			loose(part)
			part.Parent = folder
			return { part = part, at = at, size = size }
		end
		local function copy(part: BasePart, seen: Seen?): Piece
			local c = part:Clone()
			c.Transparency = if seen then seen.transparency else part.Transparency
			return piece(c, if seen then seen.at else chassis.CFrame:ToObjectSpace(part.CFrame), if seen then seen.size else part.Size)
		end
		local function seenNow(part: BasePart): boolean
			return part.Parent == body and part.Transparency < 1
		end
		local function veil(part: BasePart)
			part.LocalTransparencyModifier = 1
			table.insert(s.veiled, part)
		end
		local flown: { [BasePart]: boolean } = {}

		-- The car's own mesh in one with others (a nose and its bumper): the
		-- panel alone is a kit piece that is not on the car, so one is made.
		local function cutOut(name: string, out: { Piece }, putting: boolean)
			if not kit or not kit.pieces[name] or kit.pieces[name].slot ~= "split" then
				return
			end
			for whole, parts in kit.splits do
				local own = body:FindFirstChild(whole)
				if table.find(parts, name) and own and own:IsA("BasePart") then
					local wasOn, isOn = before[own] ~= nil, seenNow(own)
					if (putting and isOn and not wasOn) or (not putting and wasOn and not isOn) then
						local made, at = CarKit.spare(model, carId, name, own)
						if made and at then
							table.insert(out, piece(made, at, made.Size))
						end
					end
				end
			end
		end

		local function fly(id: string, names: { [string]: boolean }, putting: boolean)
			local out: { Piece } = {}
			if putting then
				for _, part in body:GetChildren() do
					if part:IsA("BasePart") and not flown[part] and not before[part] and seenNow(part) and matches(part.Name, names) then
						flown[part] = true
						table.insert(out, copy(part))
						veil(part)
					end
				end
			else
				for part, seen in before do
					if not flown[part] and not seenNow(part) and matches(part.Name, names) then
						flown[part] = true
						if dropped[part] then
							dropped[part] = nil
							table.insert(out, piece(part, seen.at, seen.size))
						else
							table.insert(out, copy(part, seen))
						end
					end
				end
			end
			for name in names do
				cutOut(name, out, putting)
			end
			if #out == 0 then
				return
			end
			-- The plate leaves and comes with its bumper.
			local plate = plates[PLATE_ON[id] or ""]
			local gui = plate and plate:FindFirstChildOfClass("SurfaceGui")
			if plate and gui then
				local function on(off: any): boolean
					return off ~= "all" and off ~= plate.Name
				end
				local a, b = on(platesOff), on(model:GetAttribute(CarKit.PLATES_OFF))
				if a ~= b and b == putting then
					local p = copy(plate)
					p.part.Transparency = 0
					local face = p.part:FindFirstChildOfClass("SurfaceGui")
					if face then
						face.Enabled = true
					end
					table.insert(out, p)
					if putting then
						veil(plate)
						table.insert(s.guis, { gui = gui, far = gui.MaxDistance })
						gui.MaxDistance = 0.01
					end
				end
			end
			anyBack = anyBack or putting
			table.insert(s.flights, flight(id, out, putting))
		end

		if kit then
			for _, panel in PANELS do
				local from, to = optionOf(panel, had), optionOf(panel, has)
				if from ~= to then
					if GONE[to] < GONE[from] then
						fly(panel.id, madeOf(kit, panel, to, from), true)
					else
						fly(panel.id, madeOf(kit, panel, from, to), false)
					end
				end
			end
		end
		if extra and extraPart and extraPart:IsA("BasePart") then
			local a, b = before[extraPart] ~= nil, seenNow(extraPart)
			if a ~= b then
				fly(extra.slot, { [extra.piece] = true }, b)
			end
		end

		if anyBack and kit then
			-- What was under it stands until it lands: the kit's insides and the
			-- car's cut meshes, and the car's own that come back in their place
			-- wait.
			for part in dropped do
				local def = kit.pieces[part.Name]
				local seen = before[part]
				if seen and def and (def.slot == "inner" or def.slot == "base" or def.slot == "split") then
					dropped[part] = nil
					table.insert(s.standing, piece(part, seen.at, seen.size))
				end
			end
			for name in (if was then was.hide else {}) :: { [string]: boolean } do
				local own = body:FindFirstChild(name)
				if own and own:IsA("BasePart") and seenNow(own) and not before[own] and not flown[own] then
					veil(own)
				end
			end
		end
		for part in dropped do
			part:Destroy()
		end
		if #s.flights == 0 then
			folder:Destroy()
			return
		end
		show = s
		PanelFlight.step(0)
		folder.Parent = Workspace
	end
end

-- One frame on, after the turntable has turned the car.
function PanelFlight.step(dt: number)
	local s = show
	if not s then
		return
	end
	s.k += math.min(dt, SLOWEST) / F.seconds
	if s.k >= 1 or not s.chassis.Parent then
		land()
		return
	end
	local mps = ConfigLoader.current().units.metersPerStud
	local frame = s.chassis.CFrame
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for _, p in s.standing do
		table.insert(parts, p.part)
		table.insert(places, frame * p.at)
	end
	for _, f in s.flights do
		local k = if f.putting then 1 - s.k else s.k
		local e = k * k * (3 - 2 * k)
		local gone = (f.dir * F.outM * e - Vector3.yAxis * F.dropM * e * e) / mps
		local size = 1 - math.clamp((e - F.shrinkFrom) / (1 - F.shrinkFrom), 0, 1) * (1 - F.shrinkTo)
		local at = frame * CFrame.new(f.centre + gone) * CFrame.fromAxisAngle(f.axis, F.turnRad * e)
		for _, p in f.pieces do
			local size3 = p.size * size
			if p.part.Size ~= size3 then
				p.part.Size = size3
			end
			table.insert(parts, p.part)
			table.insert(places, at * CFrame.new((p.at.Position - f.centre) * size) * p.at.Rotation)
		end
	end
	Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

-- The garage's car, dressed: from now on what changes on it is flown.
function PanelFlight.watch(model: Model, carId: string)
	PanelFlight.stop()
	watched = model
	quiet = CarKit.waiting(model)
	CarCosmetics.changing = changing
	-- The panels cut out of the car's meshes, before they are asked for.
	local kit = CarMods.kitOf(carId)
	if kit then
		local ids: { number } = {}
		for _, options in kit.hides do
			for _, names in options do
				for _, name in names do
					local p = kit.pieces[name]
					local id = if p and p.slot == "split" then CarMods.meshId(carId, name) else nil
					if id and not table.find(ids, id) then
						table.insert(ids, id)
					end
				end
			end
		end
		task.spawn(BodyBuilder.fetchIds, ids)
	end
end

-- That car is going, or the garage is.
function PanelFlight.stop()
	land()
	watched = nil
	CarCosmetics.changing = nil
end

return PanelFlight
