--!strict
-- The mods show played on the car in a pack's showroom (Shared ModShow has
-- which part is on when; GarageConfig.packs.mods and .fly the numbers): as the
-- car turns, a panel coming off slides away from it and fades, one going on
-- comes the same way back, a colour runs over, the body goes down and up on its
-- springs. What the car wears is always the garage's own (CarCosmetics.apply),
-- the show only draws the change: copies fly, and the real piece waits unseen
-- under one coming on.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local ModShow = require(Shared:WaitForChild("ModShow"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))

local Client = script.Parent.Parent
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local CarKit = require(Client:WaitForChild("CarKit"))
local Motion = require(Client:WaitForChild("UI"):WaitForChild("Motion"))

local ModsPlay = {}

-- The way a slot's piece leaves the car, in the car's space (-Z the nose); x 1:
-- to the side it is on. `far`: its share of GarageConfig.packs.fly.outM. A slot
-- not here only appears.
local AWAY: { [string]: { dir: Vector3, far: number } } = {
	front_bumper = { dir = Vector3.new(0, -0.06, -1), far = 1 },
	misc_front = { dir = Vector3.new(0, 0.1, -1), far = 0.6 },
	grille = { dir = Vector3.new(0, 0.1, -1), far = 0.6 },
	rear_bumper = { dir = Vector3.new(0, -0.06, 1), far = 1 },
	misc_rear = { dir = Vector3.new(0, -0.1, 1), far = 0.6 },
	bonnet = { dir = Vector3.new(0, 1, -0.2), far = 1 },
	misc_engine = { dir = Vector3.new(0, 1, 0), far = 0.7 },
	fenders = { dir = Vector3.new(1, 0.08, 0), far = 0.9 },
	misc_sides = { dir = Vector3.new(1, 0, 0), far = 0.5 },
	film_boot = { dir = Vector3.new(0, 1, 0), far = 0.25 },
	film_roof = { dir = Vector3.new(0, 1, 0), far = 0.25 },
}
-- A leaving panel starts to fade this far into its way; one arriving is whole by
-- then.
local FADE_FROM = 0.35
-- After a step of the stance, the wait for the next, times what that one took.
local STANCE_REST = 3

type Flight = { copy: BasePart, real: BasePart?, at: CFrame, away: Vector3, from: number, clear: number }
type Tint = { part: BasePart, from: Color3, to: Color3, coat: SurfaceAppearance?, coatFrom: Color3?, coatTo: Color3?, since: number }
type Play = {
	facing: number?,
	show: ModShow.Show,
	carId: string,
	model: () -> Model?,
	look: () -> CarLook.Look,
	named: (step: ModShow.Step) -> (),
	folder: Folder,
	on: Model?, -- the car the look below is on
	key: string?,
	code: string,
	step: string?,
	-- The steps that were due as the show began: not on till they come round.
	without: { [string]: boolean },
	stance: CarMods.Values, -- now
	stanceFrom: CarMods.Values,
	stanceTo: string,
	stanceAt: number,
	stanceGoal: CarMods.Values,
	stanceDone: boolean,
	stanceNext: number,
	flights: { [string]: Flight },
	tints: { [BasePart]: Tint },
	ready: boolean,
}
local play: Play? = nil

-- Which slot takes a piece off or puts it on.
local slotsOf: { [string]: { [string]: string } } = {}
local function slotOf(carId: string, name: string): string?
	local all: { [string]: string } = slotsOf[carId] or {}
	if not slotsOf[carId] then
		slotsOf[carId] = all
		local kit = CarMods.kitOf(carId)
		if kit then
			for piece, def in kit.pieces :: { [string]: any } do
				all[piece] = def.slot
			end
			for slot, options in kit.hides do
				for _, names in options do
					for _, piece in names do
						all[piece] = slot
					end
				end
			end
		end
	end
	return all[name]
end

-- Whether a part changes now because its side has turned away: nearer the end of
-- its stretch of the turn than the start.
local function hidden(p: Play, slot: string): boolean
	local deg = p.facing
	if not deg then
		return false
	end
	local function off(a: number): number
		return math.abs((deg - a + 180) % 360 - 180)
	end
	for _, step in p.show.steps do
		if step.set and step.set[slot] then
			return off(step.to) < off(step.from)
		end
	end
	return false
end

local function values(code: string): CarMods.Values
	return CarMods.stanceValues(code) or CarMods.stanceValues(nil) :: CarMods.Values
end

local function lookWith(p: Play, word: string?): CarLook.Look
	local look = table.clone(p.look()) :: any
	look.mods = word
	return look
end

local function body(m: Model): Instance?
	return VehicleRig.handles(m).body
end

local function apply(p: Play, m: Model, key: string, code: string)
	local word = key .. (if code == CarMods.STOCK then "" else "~" .. code)
	local ok, err = pcall(CarCosmetics.apply :: any, m, lookWith(p, if word == "" then nil else word), p.carId)
	if not ok then
		warn(`[ModsPlay] {p.carId} {word}: {err}`)
	end
	p.key, p.code, p.on = key, code, m
end

local function land(f: Flight)
	if f.real then
		f.real.LocalTransparencyModifier = 0
	end
	f.copy:Destroy()
end

local function copyOf(part: BasePart, folder: Instance): BasePart
	local copy = part:Clone()
	for _, d in copy:GetDescendants() do
		if not d:IsA("SurfaceAppearance") and not d:IsA("DataModelMesh") and not d:IsA("Decal") then
			d:Destroy()
		end
	end
	copy.Anchored = true
	copy.CanCollide, copy.CanQuery, copy.CanTouch = false, false, false
	copy.CastShadow = false
	copy.LocalTransparencyModifier = 0
	copy.Parent = folder
	return copy
end

type Was = { at: CFrame, color: Color3, coat: Color3?, copy: BasePart? }

-- The parts chosen changed: put on, and the difference drawn.
local function change(p: Play, m: Model, key: string, choices: CarMods.Choices)
	local root = body(m)
	if not root or Motion.calm() then
		apply(p, m, key, p.code)
		return
	end
	local F = GarageConfig.packs.fly
	local chassis = VehicleRig.handles(m).chassis
	local kit = CarMods.kitOf(p.carId)
	local was: { [BasePart]: Was } = {}
	for _, part in root:GetChildren() do
		if part:IsA("BasePart") and part.Transparency < 0.95 then
			local def: any = if kit then kit.pieces[part.Name] else nil
			-- (A piece of the kit is destroyed as it goes: copied before.)
			local going = def and AWAY[def.slot] and choices[def.slot] ~= def.option
			local coat = part:FindFirstChildOfClass("SurfaceAppearance")
			was[part] = {
				at = chassis.CFrame:ToObjectSpace(part.CFrame),
				color = part.Color,
				coat = if coat then coat.Color else nil,
				copy = if going then copyOf(part, p.folder) else nil,
			}
		end
	end
	apply(p, m, key, p.code)

	local mps = ConfigLoader.forCar(p.carId).units.metersPerStud
	local now = os.clock()
	local function fly(name: string, copy: BasePart, real: BasePart?, at: CFrame)
		local slot = slotOf(p.carId, name)
		local away = if slot then AWAY[slot] else nil
		local old = p.flights[name]
		if old then
			land(old)
			p.flights[name] = nil
		end
		-- (On the car's far side it goes at once: its flight would only be a
		-- sliver of it over the roof.)
		if not away or (slot and hidden(p, slot)) then
			copy:Destroy()
			return
		end
		local dir = Vector3.new(away.dir.X * math.sign(at.X), away.dir.Y, away.dir.Z)
		if real then
			real.LocalTransparencyModifier = 1
		end
		p.flights[name] = { copy = copy, real = real, at = at, away = dir * away.far * F.outM / mps, from = now, clear = copy.Transparency }
	end
	for part, w in was do
		local copy = w.copy
		if part.Parent ~= root or part.Transparency >= 0.95 then
			if copy then
				fly(part.Name, copy, nil, w.at)
			elseif part.Parent == root and AWAY[slotOf(p.carId, part.Name) or ""] then
				local left = copyOf(part, p.folder)
				left.Transparency = 0
				fly(part.Name, left, nil, w.at)
			end
			continue
		elseif copy then
			copy:Destroy()
		end
		local coat = part:FindFirstChildOfClass("SurfaceAppearance")
		if part.Color ~= w.color or (coat and w.coat and coat.Color ~= w.coat) then
			p.tints[part] = { part = part, from = w.color, to = part.Color, coat = coat, coatFrom = w.coat, coatTo = if coat then coat.Color else nil, since = now }
		end
	end
	for _, part in root:GetChildren() do
		if part:IsA("BasePart") and not was[part] and part.Transparency < 0.95 and AWAY[slotOf(p.carId, part.Name) or ""] then
			fly(part.Name, copyOf(part, p.folder), part, chassis.CFrame:ToObjectSpace(part.CFrame))
		end
	end
end

-- The copies on their way, and the colours running over.
local function draw(p: Play, m: Model, now: number)
	local F = GarageConfig.packs.fly
	local chassis = VehicleRig.handles(m).chassis
	local parts: { BasePart }, cfs: { CFrame } = {}, {}
	for name, f in p.flights do
		local t = (now - f.from) / F.seconds
		if t >= 1 or (f.real and not f.real.Parent) then
			land(f)
			p.flights[name] = nil
			continue
		end
		-- Leaving: slowly off its place and away. Arriving: the same way, back
		-- (`k`: how far out it is).
		local k = if f.real then (1 - t) ^ 3 else t * t * (3 - 2 * t)
		local fade = if f.real then math.clamp(1 - t / (1 - FADE_FROM), 0, 1) else math.clamp((t - FADE_FROM) / (1 - FADE_FROM), 0, 1)
		f.copy.Transparency = f.clear + (1 - f.clear) * fade
		table.insert(parts, f.copy)
		table.insert(cfs, chassis.CFrame * (f.at + f.away * k))
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
	for part, c in p.tints do
		local t = math.clamp((now - c.since) / F.tint, 0, 1)
		local k = t * t * (3 - 2 * t)
		if part.Parent then
			part.Color = c.from:Lerp(c.to, k)
			if c.coat and c.coatFrom and c.coatTo then
				c.coat.Color = c.coatFrom:Lerp(c.coatTo, k)
			end
		end
		if t >= 1 then
			p.tints[part] = nil
		end
	end
end

local function stand(p: Play, m: Model, target: CarMods.Values?, now: number)
	local F = GarageConfig.packs.fly
	local to = if target then CarMods.stanceCode(target) else CarMods.STOCK
	if to ~= p.stanceTo then
		p.stanceFrom, p.stanceTo, p.stanceAt = p.stance, to, now
		-- (As low as the car can go in what it wears: the stance it will be given.)
		p.stanceGoal = CarMods.stanceNow(p.carId, if target then { stance = to } else {})
	end
	local t = if Motion.calm() then 1 else math.clamp((now - p.stanceAt) / F.stand, 0, 1)
	if (p.code == to and p.stanceDone) or (t < 1 and now < p.stanceNext) then
		return
	end
	p.stanceDone = t >= 1
	local k = t * t * (3 - 2 * t)
	local nowAt: CarMods.Values = {}
	for id, v in p.stanceGoal do
		nowAt[id] = p.stanceFrom[id] + (v - p.stanceFrom[id]) * k
	end
	p.stance = nowAt
	-- (`code`: what a part put on meanwhile is put on at.)
	p.code = if t >= 1 then to else CarMods.stanceCode(nowAt)
	CarKit.pose(m, p.carId, nowAt)
	-- (Every frame where that is quick, 5 ms on a Mac; a slow phone takes fewer,
	-- larger steps and keeps its frames.)
	p.stanceNext = now + (os.clock() - now) * STANCE_REST
end

-- Begins the show on the car `model` gives; `look`: what it wears besides;
-- `named`: told each step as it comes. Waits for its pieces first (they are
-- asked for here, and ahead of the visit by AheadPlan).
function ModsPlay.start(packId: string, carId: string, model: () -> Model?, look: () -> CarLook.Look, named: (step: ModShow.Step) -> ())
	ModsPlay.stop(false)
	local show = ModShow.of(packId)
	if not show then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "ModsPlay"
	folder.Parent = Workspace
	local still = values(CarMods.STOCK)
	local p: Play = {
		show = show,
		carId = carId,
		model = model,
		look = look,
		named = named,
		folder = folder,
		on = nil,
		key = nil,
		code = CarMods.STOCK,
		step = nil,
		without = {},
		stance = still,
		stanceFrom = still,
		stanceTo = CarMods.STOCK,
		stanceAt = 0,
		stanceGoal = still,
		stanceDone = true,
		stanceNext = 0,
		flights = {},
		tints = {},
		ready = false,
		facing = nil,
	}
	play = p
	task.spawn(function()
		pcall(BodyBuilder.fetchIds :: (...any) -> any, ModsPlay.meshes(packId, carId, look()))
		p.ready = true
	end)
end

-- Every mesh the show puts on a car.
function ModsPlay.meshes(packId: string, carId: string, look: CarLook.Look): { number }
	local show = ModShow.of(packId)
	local out: { number } = {}
	local seen: { [number]: boolean } = {}
	if show then
		for _, at in show.steps do
			local choices = ModShow.at(show, at.from)
			local word = ModShow.word(carId, choices)
			if word then
				for _, id in CarMods.needed(carId, word, look) do
					if not seen[id] then
						seen[id] = true
						table.insert(out, id)
					end
				end
			end
		end
	end
	return out
end

-- Each frame, once the car stands as it is turned (`facing`: degrees).
function ModsPlay.step(facing: number)
	local p = play
	local m = if p then p.model() else nil
	if not p or not p.ready or not m or not m.Parent then
		return
	end
	p.facing = facing
	local now = os.clock()
	if p.on ~= m then
		-- (Just begun, or another car on the plate.)
		for _, step in p.show.steps do
			if ModShow.isOn(step, facing) then
				p.without[step.id] = true
			end
		end
		apply(p, m, "", CarMods.STOCK)
		p.stance, p.stanceTo, p.stanceDone = values(CarMods.STOCK), CarMods.STOCK, true
	end
	for _, step in p.show.steps do
		if p.without[step.id] and not ModShow.isOn(step, facing) then
			p.without[step.id] = nil
		end
	end
	local choices, stance, named = ModShow.at(p.show, facing, p.without)
	local key = ModShow.word(p.carId, choices) or ""
	if key ~= p.key then
		change(p, m, key, choices)
	end
	stand(p, m, stance, now)
	draw(p, m, now)
	if named and named.id ~= p.step then
		p.step = named.id
		p.named(named)
	end
end

function ModsPlay.playing(): boolean
	return play ~= nil
end

-- Ends it. `back`: the parts go back on, and the body back up, as they do in the
-- show; else the car is left as it is, for whoever dresses it next.
function ModsPlay.stop(back: boolean)
	local p = play
	play = nil
	if not p then
		return
	end
	local m = p.model()
	p.facing = nil
	if back and m and m.Parent and p.on == m then
		change(p, m, "", {})
		task.spawn(function()
			while next(p.flights) or next(p.tints) or p.code ~= CarMods.STOCK or not p.stanceDone do
				-- (Begun again, or the car gone.)
				if not m.Parent or play then
					break
				end
				local now = os.clock()
				stand(p, m, nil, now)
				draw(p, m, now)
				task.wait()
			end
			for _, f in p.flights do
				land(f)
			end
			p.folder:Destroy()
		end)
		return
	end
	for _, f in p.flights do
		land(f)
	end
	p.folder:Destroy()
end

return ModsPlay
