--!strict
-- Puts a car's body mods (Shared.CarMods: bumpers off or cut, steel wheels,
-- film, stance...) on this client's copy of its body. CarCosmetics.apply
-- calls it for every car it dresses, so the garage's turntable, your own car
-- and everybody else's all wear them, and the HAJWALA kit car copies the
-- result off the car of ours it wears (client KitCar).
--
-- Looks only: every piece is massless and collides with nothing, and a stance
-- moves the drawn body and leans the drawn wheels. The suspension, the tyres
-- and the collision box never hear of it (the owner, 2026-12-26: "don't touch
-- ... the drift physics").
--
-- The car's own pieces are hidden (Transparency 1) or recoloured, never
-- removed, and only once what replaces them has loaded.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarLamps = require(Shared:WaitForChild("CarLamps"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))

local CarKit = {}

-- On the body folder while it wears a kit: the pearl shell (PearlShell) is
-- the whole car in one skin and would draw the panels that are off.
CarKit.BODY_ATTRIBUTE = "Modded"
-- On the car's model: how far its wheels lean, degrees (front, rear; negative
-- is the top in), and how far down their hubs are drawn, studs (a smaller tyre
-- still stands on the road). Read by WheelVisuals and KitCar, which turn wheels.
CarKit.LEAN = "ModLean"
-- On a piece of the car hidden by the kit (KitCar does not copy those).
CarKit.HIDDEN = CarLamps.HIDDEN
-- On the model: which number plates are off (CarPlates).
CarKit.PLATES_OFF = "PlatesOff"

-- Asked for each kit piece no longer wanted: true, and whoever asked keeps it
-- (the garage flies it away, PanelFlight); else it is destroyed.
CarKit.letGo = nil :: ((model: Model, part: BasePart) -> boolean)?

local BASE = "ModBase" -- the body mount's own place, on the mount

type Was = { color: Color3, material: Enum.Material, transparency: number }
type State = {
	body: Instance,
	built: CarMods.Built?,
	-- Kit pieces on the car now, by the name they are mounted under.
	parts: { [string]: BasePart },
	was: { [BasePart]: Was }, -- the car's own pieces as they were
	hubs: { [string]: CFrame }?, -- a standing car's hubs, unleaned
	sizes: { [BasePart]: Vector3 }, -- a wheel's pieces as they were made
	fetching: string?, -- the word whose meshes are on their way
}
local states: { [Model]: State } = {}

-- Another player's car out in the world: its underside is left off.
local function isFar(model: Model): boolean
	local owner = model:GetAttribute("OwnerUserId")
	return type(owner) == "number" and owner ~= Players.LocalPlayer.UserId
end

local function haveFor(carId: string, far: boolean): (string) -> boolean
	return function(piece: string): boolean
		local id = CarMods.meshId(carId, piece)
		return id ~= nil and BodyBuilder.has(id) and not (far and CarMods.near(carId, piece))
	end
end

-- Loads what a look's mods need. Yields; at once when it is all here.
function CarKit.fetch(model: Model, carId: string, look: CarLook.Look)
	if look.mods then
		BodyBuilder.fetchIds(CarMods.needed(carId, look.mods, look, isFar(model)))
	end
end

-- What this look makes of the car. While its meshes are still coming the car
-- keeps what it wears, and `again` is called when they are here.
local function plan(s: State, model: Model, carId: string, look: CarLook.Look, again: () -> ()): CarMods.Built?
	local word = look.mods
	if not word then
		s.fetching = nil
		return nil
	end
	local far = isFar(model)
	local lacking = BodyBuilder.lackingIds(CarMods.needed(carId, word, look, far))
	if #lacking > 0 then
		if s.fetching ~= word then
			s.fetching = word
			task.spawn(function()
				BodyBuilder.fetchIds(lacking)
				if s.fetching == word then
					s.fetching = nil
					again()
				end
			end)
		end
		return s.built
	end
	s.fetching = nil
	return CarMods.resolve(carId, word, look, haveFor(carId, far))
end

-- Moves a welded piece to `cf` on its own (setting a welded part's CFrame
-- would take the car with it).
local function reseat(part: BasePart, weld: WeldConstraint, cf: CFrame)
	weld.Part1 = nil :: any
	part.CFrame = cf
	weld.Part1 = part
end

-- The stance: the body mount moved, and with it everything already welded at
-- it (pieces, glass strip, exhaust, plates). What is built later is placed
-- from the mount, so it follows by itself. `still`: pieces that stay with the
-- wheels (brake calipers), placed after.
local function setMount(model: Model, handles: VehicleRig.Handles, body: Instance, stance: CarMods.Stance, f: number, still: { [string]: boolean })
	local at = handles.bodyMount
	local base = at:GetAttribute(BASE)
	if typeof(base) ~= "CFrame" then
		base = at.CFrame
		at:SetAttribute(BASE, base)
	end
	local target = base :: CFrame
	local inBase = target:Inverse()
	local zf = (inBase * handles.rayOrigins.FL.Position).Z
	local zr = (inBase * handles.rayOrigins.RL.Position).Z
	local front, rear = stance.front.upM * f, stance.rear.upM * f
	-- A straight line from axle to axle: up `front` at the front one, `rear` at
	-- the rear one.
	local slope = (rear - front) / (zr - zf)
	target *= CFrame.new(0, front - slope * zf, 0) * CFrame.Angles(-math.asin(slope), 0, 0)
	local d = target * at.CFrame:Inverse()
	if d.Position.Magnitude < 1e-4 and math.abs(d.LookVector.Y) < 1e-5 then
		return
	end
	at.CFrame = target
	local chassis = handles.chassis
	local function move(root: Instance)
		for _, part in root:GetDescendants() do
			if not part:IsA("BasePart") or (still[part.Name] and part.Parent == body) then
				continue
			end
			local weld = part:FindFirstChildOfClass("WeldConstraint")
			if weld and weld.Part0 == chassis then
				reseat(part, weld, chassis.CFrame * d * chassis.CFrame:ToObjectSpace(part.CFrame))
			else
				-- The steering wheel (SteeringWheels hangs it on a Weld).
				local turned = part:FindFirstChild("SteeringWeld")
				if turned and turned:IsA("Weld") and turned.Part0 == chassis then
					turned.C0 = d * turned.C0
				end
			end
		end
	end
	move(body)
	local plates = model:FindFirstChild("Plates")
	if plates then
		move(plates)
	end
	for _, name in { "PlateFront", "PlateRear" } do
		local plate = chassis:FindFirstChild(name)
		if plate and plate:IsA("Attachment") then
			plate.CFrame = d * plate.CFrame
		end
	end
end

-- How a wheel leans, in its hub's own frame: negative degrees put its top in.
function CarKit.leanOf(deg: number, left: boolean): CFrame
	return CFrame.Angles(0, 0, math.rad(if left then deg else -deg))
end

-- A hub weld's C0 (place, steer, then spin about X) with the lean put in
-- between the steer and the spin, so the wheel turns true on its tilted axle,
-- and its hub `down` (studs).
function CarKit.lean(c0: CFrame, deg: number, left: boolean, down: number): CFrame
	local steer = CFrame.fromMatrix(Vector3.zero, c0.RightVector, Vector3.yAxis)
	return CFrame.new(c0.Position - Vector3.new(0, down, 0)) * steer * CarKit.leanOf(deg, left) * steer:Inverse() * c0.Rotation
end

-- That, put on a turning wheel after whoever turns it has written it. Not
-- twice on one they have not written since.
local stood: { [Weld]: CFrame } = setmetatable({}, { __mode = "k" }) :: any
function CarKit.stand(weld: Weld, by: Vector3, wheel: VehicleRig.WheelDef)
	if stood[weld] ~= weld.C0 then
		weld.C0 = CarKit.lean(weld.C0, if wheel.front then by.X else by.Y, wheel.left, by.Z)
		stood[weld] = weld.C0
	end
end

local function isLamp(name: string): boolean
	return string.sub(name, 1, 9) == "HeadLamps" or string.sub(name, 1, 9) == "TailLamps"
end

-- A kit's piece as BodyBuilder makes them. One that is `like` a piece of the
-- car's own (a panel cut in parts) has its paint, colour and texture.
local function made(kit: CarMods.Kit, entry: VehicleRig.CarEntry, name: string): VehicleRig.BodyPiece
	local piece = kit.pieces[name]
	local out: any = table.clone(piece)
	out.look = CarMods.lookOf(piece)
	-- (Only panels cast: a clip or a hose is not worth a shadow.)
	out.castShadow = piece.store == true or piece.paint == true
	for _, own: any in entry.body.pieces do
		if own.name == piece.like then
			out.color, out.paint, out.material, out.transparency = own.color, own.paint, own.material, own.transparency
			out.textureId, out.look, out.lamp = own.textureId, own.look, own.lamp
		end
	end
	return out
end

-- What a car wears now, and whether the meshes of a look it was asked to wear
-- are still coming.
function CarKit.now(model: Model): CarMods.Built?
	local s = states[model]
	return if s then s.built else nil
end
function CarKit.waiting(model: Model): boolean
	local s = states[model]
	return s ~= nil and s.fetching ~= nil
end

-- A piece the car does not wear, loose, painted as `like` (the car's mesh it
-- was cut from) is, and where it would be from the chassis. Nil while its mesh
-- is not here.
function CarKit.spare(model: Model, carId: string, name: string, like: BasePart): (BasePart?, CFrame?)
	local kit = CarMods.kitOf(carId)
	local id = CarMods.meshId(carId, name)
	if not kit or not id or not BodyBuilder.has(id) then
		return nil, nil
	end
	local handles = VehicleRig.handles(model)
	local entry = ConfigLoader.entry(carId)
	local mps = ConfigLoader.forCar(carId).units.metersPerStud
	local piece = made(kit, entry, name)
	local part = BodyBuilder.piece(piece, id, entry, mps, name)
	part.Color, part.Material, part.MaterialVariant, part.Reflectance = like.Color, like.Material, like.MaterialVariant, like.Reflectance
	local coat, own = like:FindFirstChildOfClass("SurfaceAppearance"), part:FindFirstChildOfClass("SurfaceAppearance")
	if coat and own then
		own.Color = coat.Color
	end
	local mount = handles.chassis.CFrame:ToObjectSpace(handles.bodyMount.WorldCFrame)
	return part, mount * VehicleRig.pieceCFrame(piece, mps, false, VehicleRig.scaleOf(entry))
end

-- The first half, before the look's paint and rims go on: the kit's pieces
-- mounted, the car's own put back as they were, the stance, the lamps' unlit
-- colours. Returns the kit pieces that wear the car's paint, those that are
-- rims, and those that are glass by the car's piece they are like, for the
-- look to paint.
export type Glass = { part: BasePart, like: string }
function CarKit.fit(model: Model, body: Instance, carId: string, look: CarLook.Look, again: () -> ()): ({ BasePart }, { BasePart }, { Glass }, CarMods.Built?)
	local kit = CarMods.kitOf(carId)
	local had = states[model]
	if not kit then
		return {}, {}, {}, nil
	end
	if not had then
		model.Destroying:Once(function()
			states[model] = nil
		end)
	end
	local s: State = if had and had.body == body then had else { body = body, built = nil, parts = {}, was = {}, sizes = {} }
	states[model] = s
	local built = plan(s, model, carId, look, again)
	s.built = built

	for part, was in s.was do
		part.Color, part.Material, part.Transparency = was.color, was.material, was.transparency
		part:SetAttribute(CarKit.HIDDEN, nil)
	end
	table.clear(s.was)

	local handles = VehicleRig.handles(model)
	local entry = ConfigLoader.entry(carId)
	local mps = ConfigLoader.forCar(carId).units.metersPerStud
	local k = VehicleRig.scaleOf(entry)
	local stance = if built then built.stance else CarMods.level(kit)
	local still: { [string]: boolean } = {}
	for _, name in kit.caliperPieces do
		still[name] = true
	end
	setMount(model, handles, body, stance, k / mps, still)

	-- The pieces: what is no longer wanted goes, what is new is made.
	local wanted: { [string]: boolean } = {}
	local painted: { BasePart }, rims: { BasePart }, glass: { Glass } = {}, {}, {}
	local function add(key: string, name: string, at: Attachment, wheel: VehicleRig.WheelDef?)
		wanted[key] = true
		local piece = made(kit, entry, name)
		local like = kit.pieces[name].like
		local there = s.parts[key]
		local part: BasePart
		if there and there.Parent then
			part = there
		else
			part = BodyBuilder.piece(piece, CarMods.meshId(carId, name) :: number, entry, mps, key)
			BodyBuilder.place(part, at, VehicleRig.pieceCFrame(piece, mps, wheel ~= nil and not wheel.left, k), body)
			s.parts[key] = part
		end
		if piece.paint then
			table.insert(painted, part)
		elseif wheel and (string.find(name, "Rim", 1, true) or name == "D_Mesh" or name == "B_Steel") then
			table.insert(rims, part)
		elseif like then
			table.insert(glass, { part = part, like = like })
		end
	end
	if built then
		for _, name in built.pieces do
			add(name, name, handles.bodyMount, nil)
		end
		for _, name in (built.wheel or {}) :: { string } do
			for _, w in VehicleRig.WHEELS do
				add(`{name}_{w.name}`, name, handles.hubs[w.name].mount, w)
			end
		end
	end
	for key, part in s.parts do
		if not wanted[key] then
			local letGo = CarKit.letGo
			if not (letGo and letGo(model, part)) then
				part:Destroy()
			end
			s.parts[key] = nil
		end
	end

	-- The wheels: out along the axle (on the spinning hub that is the same
	-- place whatever way it is turned), as big as the tyre's size, leaning.
	local size = stance.size
	for part in s.sizes do
		if not part.Parent then
			s.sizes[part] = nil
		end
	end
	for _, w in VehicleRig.WHEELS do
		local mount = handles.hubs[w.name].mount
		local out = (if w.front then stance.front.outM else stance.rear.outM) * k / mps
		local by = CFrame.new(if w.left then -out else out, 0, 0)
		local key = `{out}|{size}`
		local function place(part: Instance?, piece: any)
			local weld = part and part:FindFirstChildOfClass("WeldConstraint")
			if part and part:IsA("BasePart") and weld and (part:GetAttribute("ModWheel") or "0|1") ~= key then
				local whole = s.sizes[part] or part.Size
				s.sizes[part] = whole
				local at = VehicleRig.pieceCFrame(piece, mps, not w.left, k)
				part.Size = whole * size
				reseat(part, weld, mount.WorldCFrame * by * CFrame.new(at.Position * size) * at.Rotation)
				part:SetAttribute("ModWheel", key)
			end
		end
		for _, piece in entry.body.wheelPieces do
			place(body:FindFirstChild(`{piece.name}_{w.name}`), piece)
		end
		for _, name in (built and built.wheel or {}) :: { string } do
			place(s.parts[`{name}_{w.name}`], kit.pieces[name])
		end
	end
	-- The brake calipers a car has among its body's pieces: out with their
	-- wheel and at its height, not the body's.
	local base = handles.bodyMount:GetAttribute(BASE)
	for _, piece in entry.body.pieces do
		if still[piece.name] and typeof(base) == "CFrame" then
			local part = body:FindFirstChild(piece.name)
			local weld = part and part:FindFirstChildOfClass("WeldConstraint")
			if part and part:IsA("BasePart") and weld then
				local at = VehicleRig.pieceCFrame(piece, mps, false, k)
				local out = (if at.Z < 0 then stance.front.outM else stance.rear.outM) * math.sign(at.X)
				reseat(part, weld, handles.chassis.CFrame * base * CFrame.new(out * k / mps, -stance.downM * k / mps, 0) * at)
			end
		end
	end
	local by = Vector3.new(-stance.front.tiltDeg, -stance.rear.tiltDeg, stance.downM * k / mps)
	local stands = by.Magnitude > 0
	model:SetAttribute(CarKit.LEAN, if stands then by else nil)
	if model.Parent ~= Workspace:FindFirstChild("Cars") then
		-- A standing car (the garage's): nothing turns its wheels, so they are
		-- leaned here. (Out in the world WheelVisuals does it every frame.)
		local hubs = s.hubs
		if stands and not hubs then
			hubs = {}
			for _, w in VehicleRig.WHEELS do
				(hubs :: any)[w.name] = handles.hubs[w.name].weld.C0
			end
			s.hubs = hubs
		end
		for _, w in VehicleRig.WHEELS do
			if hubs then
				handles.hubs[w.name].weld.C0 = CarKit.lean(hubs[w.name], if w.front then by.X else by.Y, w.left, by.Z)
			end
		end
	end

	-- The lamps: CarLamps puts a lens back to its unlit look whenever it goes
	-- out, so the new one is told to it.
	for _, part in body:GetChildren() do
		if part:IsA("BasePart") and isLamp(part.Name) then
			local paint = if built then built.paints[part.Name] else nil
			part:SetAttribute(CarLamps.UNLIT_COLOR, if paint then paint.color else nil)
			part:SetAttribute(CarLamps.UNLIT_TRANSPARENCY, if paint then paint.transparency else nil)
		end
	end
	CarLamps.refresh(model)
	body:SetAttribute(CarKit.BODY_ATTRIBUTE, if built then true else nil)
	model:SetAttribute(CarKit.PLATES_OFF, if built then built.platesOff else nil)
	return painted, rims, glass, built
end

-- The second half, over the look's paint and tint: the car's own pieces that
-- are off, and the kit's colours. Returns the pieces it recoloured (a pearl
-- must let go of those).
function CarKit.finish(model: Model): { BasePart }
	local s = states[model]
	local built = if s then s.built else nil
	local out: { BasePart } = {}
	if not s then
		return out
	elseif not built then
		CarLamps.apply(model) -- (A lens that is back shows what its lamp does now.)
		return out
	end
	local function was(part: BasePart)
		if not s.was[part] then
			s.was[part] = { color = part.Color, material = part.Material, transparency = part.Transparency }
		end
	end
	for name, paint in built.paints do
		local part = s.body:FindFirstChild(name)
		if part and part:IsA("BasePart") and not isLamp(name) then
			was(part)
			part.Color = paint.color
			part.Material = paint.material or part.Material
			part.Transparency = paint.transparency or part.Transparency
			table.insert(out, part)
		end
	end
	local function hide(part: Instance?)
		if part and part:IsA("BasePart") then
			was(part)
			part.Transparency = 1
			part:SetAttribute(CarKit.HIDDEN, true)
		end
	end
	for name in built.hide do
		hide(s.body:FindFirstChild(name))
	end
	if built.wheel then
		local carId = model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
		for _, piece in ConfigLoader.entry(if type(carId) == "string" then carId else nil).body.wheelPieces do
			for _, w in VehicleRig.WHEELS do
				hide(s.body:FindFirstChild(`{piece.name}_{w.name}`))
			end
		end
	end
	CarLamps.apply(model)
	return out
end

return CarKit
