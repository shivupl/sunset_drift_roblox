--!strict
-- The mods show played on the car in a pack's showroom (Shared ModShow has
-- what goes on when, GarageConfig.packs.mods and .fly the numbers): panels lift
-- off, float a moment over what is under them and drop back on, and the body
-- gives on its springs as they land. All of them at the start and at the end; in
-- between only those the mod is about, as its side faces the eye. Then it is over.
--
-- What the car wears is always the garage's own (CarCosmetics.apply), changed
-- twice a flight: bare under them as they leave, the next look as they touch
-- down, when nothing can be seen to swap. In between copies of the panels fly,
-- made once from the whole car.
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

-- Where a panel floats, metres from its place in the car's space (-Z the nose;
-- x: to the side it is on), and how it hangs there, degrees. `up`, `down`:
-- seconds it leaves and drops after the first; the bonnet goes first and shuts
-- last.
type Way = { to: Vector3, turn: Vector3, up: number, down: number }
local WAYS: { [string]: Way } = {
	bonnet = { to = Vector3.new(0, 0.85, -0.12), turn = Vector3.new(14, 0, 0), up = 0, down = 0.12 },
	front_bumper = { to = Vector3.new(0, 0.1, -0.6), turn = Vector3.new(-7, 0, 0), up = 0.05, down = 0.05 },
	rear_bumper = { to = Vector3.new(0, 0.1, 0.6), turn = Vector3.new(7, 0, 0), up = 0.08, down = 0.05 },
	fenders = { to = Vector3.new(0.5, 0.2, -0.05), turn = Vector3.new(0, 0, -9), up = 0.11, down = 0 },
}
local LAST_UP, LAST_DOWN = 0.11, 0.12
-- One that is gone for good shoots on out, one that comes back from nowhere comes
-- in from as far: this many times its way more.
local BEYOND = 1.6
-- The last of that way, in which it goes.
local GONE = 0.2
-- The small parts (the barred nose, the filters, the flaps) slide this way.
local PARTS: { [string]: Vector3 } = {
	misc_front = Vector3.new(0, 0.05, -0.4),
	grille = Vector3.new(0, 0.05, -0.4),
	misc_rear = Vector3.new(0, -0.05, 0.4),
	misc_engine = Vector3.new(0, 0.35, 0),
	misc_sides = Vector3.new(0.3, 0, 0),
}
-- A number plate leaves with its bumper.
local PLATES: { [string]: string } = { PlateFront = "front_bumper", PlateRear = "rear_bumper" }
-- What is written on a plate takes a few frames to be drawn each time it is
-- turned on, and the plate is blank till then. So a copy's stays on while it is
-- down, metres behind the real one; for the first seconds after a landing just in
-- front of it, while the real one's is drawn again.
local PLATE = { behind = 0.012, front = 0.002, cover = 0.3 }
-- A mesh drawn for the first time takes a few frames too (the first lift had a
-- hole for a rear wing, 2027-01-01): what is under the panels stands inside the
-- whole car for these seconds before the show, and a moment into the first lift.
-- All of it in four steps `every` seconds apart: at once it held a frame for
-- 0.2 to 0.5 s.
local WARM = { first = 0.6, over = 0.2, every = 0.12 }
-- The body on its springs after a landing: how fast it rocks, how soon it is
-- still, and how hard the panels hit it.
local SPRING = { rate = 17, calm = 6.5, hit = 1.7, seconds = 0.8 }
-- After a step of the stance, the wait for the next, times what that one took.
local STANCE_REST = 3

type Panel = {
	copies: { { part: BasePart, at: CFrame, color: Color3, clear: number, gui: SurfaceGui? } },
	slot: string,
	way: Way,
	centre: Vector3, -- turned about
	to: Vector3, -- studs
	side: number,
	flies: boolean, -- up now, or about to be
}
type Bit = { copy: BasePart, real: BasePart?, at: CFrame, away: Vector3, from: number, clear: number }
type Play = {
	show: ModShow.Show,
	carId: string,
	model: () -> Model?,
	look: () -> CarLook.Look,
	named: (name: string, spot: GarageConfig.Spot) -> (),
	ended: () -> (),
	folder: Folder,
	ready: boolean,
	on: Model?, -- the car the look below is on
	panels: { Panel },
	bits: { Bit },
	warm: { { part: BasePart, at: CFrame } },
	done: { [string]: boolean },
	begin: boolean, -- the whole car's lift is next
	begun: boolean, -- it has been
	home: boolean, -- the last one is
	hurry: boolean, -- what comes next is far round
	all: boolean, -- every panel is in this flight
	was: ModShow.Look?, -- landed in; nil: the car as it came
	next: ModShow.Look?,
	restUntil: number,
	todo: { () -> () }, -- the copies still to make, one a step
	todoAt: number,
	coverAt: number, -- the plates were last turned on
	firstBy: number?, -- swinging round for the first lift, till then at most
	liftAt: number?, -- in the air since
	landAt: number?, -- when the drop begins
	hitAt: number, -- the last landing
	stance: CarMods.Values, -- now, without the springs
	stanceFrom: CarMods.Values,
	stanceTo: CarMods.Values,
	stanceAt: number,
	posed: { [string]: number }?,
	poseNext: number,
}
local play: Play? = nil

-- The slot that takes a piece off or puts it on.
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

local STILL = CarMods.stanceValues(nil) :: CarMods.Values
-- The looks the panels are copied from: the whole car, whose wings are one piece
-- with its body, then each wing by itself, cut free while the other is off.
local WHOLE: { CarMods.Choices } = { {}, { fenders = "left off" }, { fenders = "right off" } }

local function setOf(look: ModShow.Look?): CarMods.Choices
	return if look then look.set else {}
end

local function apply(p: Play, m: Model, set: CarMods.Choices)
	local look = table.clone(p.look()) :: any
	look.mods = ModShow.word(p.carId, set)
	local ok, err = pcall(CarCosmetics.apply :: any, m, look, p.carId)
	if not ok then
		warn(`[ModsPlay] {p.carId} {look.mods}: {err}`)
	end
	p.posed = nil
end

local function copyOf(part: BasePart, folder: Instance): BasePart
	local copy = part:Clone()
	for _, d in copy:GetDescendants() do
		if d:IsA("WeldConstraint") or d:IsA("JointInstance") or d:IsA("Attachment") or d:IsA("Constraint") then
			d:Destroy()
		end
	end
	copy.Anchored = true
	copy.CanCollide, copy.CanQuery, copy.CanTouch = false, false, false
	copy.LocalTransparencyModifier = 0
	copy.Parent = folder
	return copy
end

-- The body's place now, which the panels' places go by.
local function mountOf(m: Model): CFrame
	local h = VehicleRig.handles(m)
	return h.chassis.CFrame * h.bodyMount.CFrame
end

-- Whether what is worn has the panel on.
local function panelIn(set: CarMods.Choices, panel: Panel): boolean
	local option = set[panel.slot]
	if option == nil or option == CarMods.STOCK then
		return true
	end
	-- (One wing of the two.)
	return (option == "left off" and panel.side > 0) or (option == "right off" and panel.side < 0)
end
local function panelOn(look: ModShow.Look?, panel: Panel): boolean
	return panelIn(setOf(look), panel)
end

local function hide(p: Play)
	for _, panel in p.panels do
		for _, c in panel.copies do
			local on = c.gui ~= nil and panelOn(p.was, panel)
			c.part.Transparency = if on then 0 else 1
			if c.gui then
				c.gui.Enabled = on
			end
		end
	end
end

-- The whole car's panels, copied: what flies every round. Leaves the steps of
-- it in `todo`; the car is whole again at the end of each.
local function copyPanels(p: Play, m: Model)
	local mps = ConfigLoader.forCar(p.carId).units.metersPerStud
	local had: { [string]: boolean } = {}
	local by: { [string]: Panel } = {}
	local function add(part: BasePart, slot: string)
		local way = WAYS[slot]
		if not way or had[part.Name] then
			return
		end
		had[part.Name] = true
		local at = mountOf(m):ToObjectSpace(part.CFrame)
		local side = if way.to.X == 0 then 0 else math.sign(at.X)
		local key = slot .. side
		local panel: Panel
		if by[key] then
			panel = by[key]
		else
			panel = { copies = {}, slot = slot, way = way, centre = at.Position, to = Vector3.new(way.to.X * side, way.to.Y, way.to.Z) / mps, side = side, flies = false }
			by[key] = panel
			table.insert(p.panels, panel)
		end
		local copy = copyOf(part, p.folder)
		table.insert(panel.copies, { part = copy, at = at, color = part.Color, clear = part.Transparency, gui = copy:FindFirstChildOfClass("SurfaceGui") })
	end
	local function size(o: Instance): number
		return if o:IsA("BasePart") then o.Size.Magnitude else 0
	end
	local function panels(set: CarMods.Choices)
		apply(p, m, set)
		local body = VehicleRig.handles(m).body
		local pieces: { Instance } = if body then body:GetChildren() else {}
		-- (The biggest first: a panel turns about that one's middle.)
		table.sort(pieces, function(a: Instance, b: Instance): boolean
			return size(a) > size(b)
		end)
		for _, part in pieces do
			local slot = slotOf(p.carId, part.Name)
			if part:IsA("BasePart") and part.Transparency < 0.95 and slot and p.show.off[slot] then
				add(part, slot)
			end
		end
	end
	table.insert(p.todo, function()
		panels({})
		local plates = m:FindFirstChild("Plates")
		for name, slot in PLATES do
			local plate = if plates then plates:FindFirstChild(name) else nil
			if plate and plate:IsA("BasePart") and plate.Transparency < 0.95 and p.show.off[slot] then
				add(plate, slot)
			end
		end
	end)
	for _, set in WHOLE do
		if next(set) then
			table.insert(p.todo, function()
				panels(set)
				apply(p, m, {})
			end)
		end
	end
	table.insert(p.todo, function()
		apply(p, m, (ModShow.air(p.show, {}, {}, true)))
		local body = VehicleRig.handles(m).body
		local kit = CarMods.kitOf(p.carId)
		local under: { Instance } = if body then body:GetChildren() else {}
		for _, part in under do
			if part:IsA("BasePart") and part.Transparency < 0.95 and kit and kit.pieces[part.Name] then
				local copy = copyOf(part, p.folder)
				copy.CastShadow = false
				table.insert(p.warm, { part = copy, at = mountOf(m):ToObjectSpace(part.CFrame) })
			end
		end
		apply(p, m, {})
	end)
end

-- And the colour it is in.
local function colorIn(p: Play, look: ModShow.Look?, name: string, own: Color3): Color3
	local kit = CarMods.kitOf(p.carId) :: any
	if kit and kit.recolours then
		for slot, option in setOf(look) do
			local of = kit.recolours[slot]
			local piece = if of and of[option] then of[option][name] else nil
			if piece then
				return piece.color
			end
		end
	end
	return own
end

-- The small parts that come or go as the panels leave.
local function swapParts(p: Play, m: Model, set: CarMods.Choices)
	local body = VehicleRig.handles(m).body
	if not body then
		return
	end
	local mps = ConfigLoader.forCar(p.carId).units.metersPerStud
	-- (Its place on the body: the body moves as the look is put on.)
	local places: { [string]: CFrame } = {}
	local function bit(part: BasePart, copy: BasePart, real: BasePart?)
		local away = PARTS[slotOf(p.carId, part.Name) or ""]
		local at = places[part.Name] or mountOf(m):ToObjectSpace(part.CFrame)
		if real then
			real.LocalTransparencyModifier = 1
		end
		table.insert(p.bits, { copy = copy, real = real, at = at, away = Vector3.new(away.X * math.sign(at.X), away.Y, away.Z) / mps, from = os.clock(), clear = part.Transparency })
	end
	local function each(f: (part: BasePart) -> ())
		for _, part in body:GetChildren() do
			if part:IsA("BasePart") and part.Transparency < 0.95 and PARTS[slotOf(p.carId, part.Name) or ""] then
				f(part)
			end
		end
	end
	local before: { [string]: BasePart } = {}
	local there: { [string]: boolean } = {}
	each(function(part)
		before[part.Name] = copyOf(part, p.folder)
		places[part.Name] = mountOf(m):ToObjectSpace(part.CFrame)
	end)
	apply(p, m, set)
	each(function(part)
		there[part.Name] = true
		if not before[part.Name] then
			bit(part, copyOf(part, p.folder), part)
		end
	end)
	for name, copy in before do
		if there[name] then
			copy:Destroy()
		else
			bit(copy, copy, nil)
		end
	end
end

local function settleBit(b: Bit)
	if b.real then
		b.real.LocalTransparencyModifier = 0
	end
	b.copy:Destroy()
end

local function stanceOf(p: Play, look: ModShow.Look?): CarMods.Values
	if not look or not look.stance then
		return STILL
	end
	-- (As low as the car can go in what it wears.)
	local all = table.clone(look.set)
	all.stance = CarMods.stanceCode(look.stance)
	return CarMods.stanceNow(p.carId, all)
end

local function settleTo(p: Play, look: ModShow.Look?, now: number)
	p.stanceFrom, p.stanceTo, p.stanceAt = p.stance, stanceOf(p, look), now
end

-- The body: to the stance it is given, up a little as the panels leave and
-- down on its springs under them.
local function stand(p: Play, m: Model, now: number)
	local F = GarageConfig.packs.fly
	local t = math.clamp((now - p.stanceAt) / F.stand, 0, 1)
	local k = t * t * (3 - 2 * t)
	local rise = 0
	local give = F.bounceMm * (if p.all then 1 else F.some)
	local since = now - p.hitAt
	if p.liftAt then
		rise = 1 - (1 - math.clamp((now - p.liftAt) / F.up, 0, 1)) ^ 4
	elseif since < SPRING.seconds then
		rise = math.exp(-SPRING.calm * since) * (math.cos(SPRING.rate * since) - SPRING.hit * math.sin(SPRING.rate * since))
	end
	local at: CarMods.Values, drawn: CarMods.Values = {}, {}
	local moved = p.posed == nil
	for id, v in p.stanceTo do
		at[id] = p.stanceFrom[id] + (v - p.stanceFrom[id]) * k
		drawn[id] = at[id] + (if id == "front" or id == "rear" then rise * give else 0)
		moved = moved or math.abs(drawn[id] - (p.posed :: any)[id]) > 0.3
	end
	p.stance = at
	if not moved or (p.posed and now < p.poseNext) then
		return
	end
	CarKit.pose(m, p.carId, drawn)
	p.posed = drawn
	-- (Every frame where that is quick, 5 ms on a Mac; a slow phone takes fewer,
	-- larger steps and keeps its frames.)
	p.poseNext = now + (os.clock() - now) * STANCE_REST
end

local function land(p: Play, m: Model, now: number)
	p.was = p.next
	p.liftAt, p.landAt = nil, nil
	p.hitAt, p.coverAt, p.restUntil = now, now, now + GarageConfig.packs.fly.rest
	for _, panel in p.panels do
		panel.flies = false
	end
	apply(p, m, setOf(p.was))
	hide(p)
end

-- To the next look: the panels it is about leave for it (`all`: every one).
local function go(p: Play, m: Model, now: number, look: ModShow.Look?, all: boolean)
	local F = GarageConfig.packs.fly
	p.next, p.all = look, all
	p.named(if look then look.name else p.show.name, if look then look.spot else p.show.whole)
	if Motion.calm() then
		land(p, m, now)
		p.hitAt = -math.huge
		p.stance = stanceOf(p, look)
		p.stanceFrom, p.stanceTo = p.stance, p.stance
		return
	end
	local air, leave = ModShow.air(p.show, setOf(p.was), setOf(look), all)
	for _, panel in p.panels do
		panel.flies = leave and not panelIn(air, panel) and (panelOn(p.was, panel) or panelOn(look, panel))
	end
	swapParts(p, m, air)
	-- (The plates still down were turned on again with the rest of the car.)
	p.coverAt = now
	if leave then
		p.liftAt, p.landAt = now, now + F.up + LAST_UP
	else
		p.was, p.restUntil = look, now + F.rest
	end
	-- (All of them land with the body on its way; for one mod the stance is the
	-- thing to see, and goes at once.)
	if not all then
		settleTo(p, look, now)
	end
end

-- The panels and the small parts where they are now.
local function draw(p: Play, m: Model, now: number)
	local F = GarageConfig.packs.fly
	local mount = mountOf(m)
	local parts: { BasePart }, cfs: { CFrame } = {}, {}
	local liftAt, landAt = p.liftAt, p.landAt
	if liftAt and landAt then
		for _, panel in p.panels do
			if not panel.flies then
				continue
			end
			local way = panel.way
			-- Off fast and slowing all the way, so it never quite stops; then
			-- let go of.
			local up = math.clamp((now - liftAt - way.up) / F.up, 0, 1)
			local drop = math.clamp((now - landAt - way.down) / F.down, 0, 1)
			local out = 1 - (1 - up) ^ 4
			local had, has = panelOn(p.was, panel), panelOn(p.next, panel)
			-- One that does not come back shoots off and is gone at the end of it
			-- (whole till then: "make it liftoff but not fade"); one that was not
			-- there comes in from as far out.
			local k = if has then (if had then out else 1 + BEYOND * (1 - out)) * (1 - drop ^ 2.2) else out + BEYOND * drop * drop
			local there = (if had then 1 else math.clamp(up * 4, 0, 1)) * (if has then 1 else math.clamp((1 - drop) / GONE, 0, 1))
			local c = if had then math.clamp((now - liftAt - 0.15) / F.tint, 0, 1) else 1
			c = c * c * (3 - 2 * c)
			local turn = way.turn * k
			local about = CFrame.new(panel.centre + panel.to * k) * CFrame.Angles(math.rad(turn.X), math.rad(turn.Y), math.rad(turn.Z * panel.side)) * CFrame.new(-panel.centre)
			for _, piece in panel.copies do
				piece.part.Transparency = 1 - (1 - piece.clear) * there
				if piece.gui then
					piece.gui.Enabled = there > 0.5
				else
					local name = piece.part.Name
					piece.part.Color = colorIn(p, p.was, name, piece.color):Lerp(colorIn(p, p.next, name, piece.color), c)
				end
				table.insert(parts, piece.part)
				table.insert(cfs, mount * about * piece.at)
			end
		end
	end
	if p.warm[1] then
		local done = liftAt ~= nil and now - liftAt > WARM.over
		for _, w in p.warm do
			if done then
				w.part:Destroy()
			else
				table.insert(parts, w.part)
				table.insert(cfs, mount * w.at)
			end
		end
		if done then
			table.clear(p.warm)
		end
	end
	local mps = ConfigLoader.forCar(p.carId).units.metersPerStud
	local cover = if now - p.coverAt < PLATE.cover then PLATE.front else -PLATE.behind
	for _, panel in p.panels do
		for _, piece in panel.copies do
			if not panel.flies and piece.gui and piece.gui.Enabled then
				table.insert(parts, piece.part)
				table.insert(cfs, mount * piece.at * CFrame.new(0, 0, -cover / mps))
			end
		end
	end
	for i = #p.bits, 1, -1 do
		local b = p.bits[i]
		local t = (now - b.from) / F.part
		if t >= 1 or (b.real and not b.real.Parent) then
			settleBit(b)
			table.remove(p.bits, i)
			continue
		end
		local k = if b.real then (1 - t) ^ 3 else t * t
		b.copy.Transparency = 1 - (1 - b.clear) * (if b.real then math.min(t * 2, 1) else 1 - t)
		table.insert(parts, b.copy)
		table.insert(cfs, mount * (b.at + b.away * k))
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local function advance(p: Play, m: Model, now: number)
	local F = GarageConfig.packs.fly
	local landAt = p.landAt
	if landAt then
		if p.all and now >= landAt and p.stanceAt < landAt then
			settleTo(p, p.next, now)
		end
		if now >= landAt + F.down + LAST_DOWN then
			land(p, m, now)
		end
	end
	stand(p, m, now)
	draw(p, m, now)
end

-- Begins the show on the car `model` gives; `look`: what it wears besides;
-- `named`: told each look as it begins; `ended`: the show is over, the car as it
-- came. Waits for its pieces first (they are asked for here, and ahead of the
-- visit by AheadPlan).
function ModsPlay.start(packId: string, carId: string, model: () -> Model?, look: () -> CarLook.Look, named: (name: string, spot: GarageConfig.Spot) -> (), ended: () -> ())
	ModsPlay.stop(false)
	local show = ModShow.of(packId)
	if not show then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "ModsPlay"
	folder.Parent = Workspace
	local p: Play = {
		show = show,
		carId = carId,
		model = model,
		look = look,
		named = named,
		ended = ended,
		folder = folder,
		ready = false,
		on = nil,
		panels = {},
		bits = {},
		warm = {},
		done = {},
		begin = true,
		begun = false,
		home = false,
		hurry = false,
		all = false,
		was = nil,
		next = nil,
		restUntil = 0,
		todo = {},
		todoAt = 0,
		coverAt = -math.huge,
		firstBy = nil,
		liftAt = nil,
		landAt = nil,
		hitAt = -math.huge,
		stance = STILL,
		stanceFrom = STILL,
		stanceTo = STILL,
		stanceAt = -math.huge,
		posed = nil,
		poseNext = 0,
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
	local function add(set: CarMods.Choices)
		local word = ModShow.word(carId, set)
		local ids: { number } = if word then CarMods.needed(carId, word, look) else {}
		for _, id in ids do
			if not seen[id] then
				seen[id] = true
				table.insert(out, id)
			end
		end
	end
	if show then
		for _, set in WHOLE do
			add(set)
		end
		add((ModShow.air(show, {}, {}, true)))
		local was: CarMods.Choices = {}
		for _, at in show.looks do
			add(at.set)
			add((ModShow.air(show, was, at.set, false)))
			was = at.set
		end
	end
	return out
end

local function clear(p: Play)
	for _, b in p.bits do
		settleBit(b)
	end
	table.clear(p.bits)
	p.folder:Destroy()
end

-- Over: the car is as it came already.
local function finish(p: Play)
	play = nil
	clear(p)
	p.ended()
end

-- Each frame, once the car stands as it is turned (`facing`: degrees).
function ModsPlay.step(facing: number)
	local p = play
	local m = if p then p.model() else nil
	if not p or not p.ready or not m or not m.Parent then
		return
	end
	local now = os.clock()
	if p.on ~= m then
		-- (Just begun, or another car on the plate.) The first flight is the whole
		-- car's: its panels up, and down as they were.
		for _, panel in p.panels do
			for _, c in panel.copies do
				c.part:Destroy()
			end
		end
		for _, w in p.warm do
			w.part:Destroy()
		end
		table.clear(p.warm)
		table.clear(p.panels)
		table.clear(p.todo)
		table.clear(p.done)
		p.on, p.was, p.next = m, nil, nil
		p.stance, p.stanceFrom, p.stanceTo = STILL, STILL, STILL
		if Motion.calm() then
			apply(p, m, {})
		else
			copyPanels(p, m)
		end
		p.begin, p.begun, p.home, p.all = true, false, false, false
		p.liftAt, p.landAt, p.restUntil = nil, nil, now + WARM.first
		p.firstBy, p.todoAt = nil, now
	end
	if p.todo[1] then
		if now >= p.todoAt then
			local copy = table.remove(p.todo, 1)
			if copy then
				copy()
			end
			hide(p)
			now = os.clock()
			p.todoAt, p.coverAt, p.restUntil = now + WARM.every, now, now + WARM.first
			if not p.todo[1] then
				p.firstBy = now + p.show.first.wait
			end
		end
	elseif p.firstBy and now >= p.restUntil then
		local first = p.show.first
		if (facing - first.from) % 360 <= (first.to - first.from) % 360 or now > p.firstBy then
			p.firstBy = nil
		end
	end
	p.hurry = false
	if not p.liftAt and not p.firstBy and not p.todo[1] and now >= p.restUntil then
		if p.begin then
			table.clear(p.done)
			p.begin, p.begun = false, true
			go(p, m, now, nil, true)
		elseif p.home then
			-- (Once the body is still.)
			if now >= math.max(p.hitAt + SPRING.seconds, p.stanceAt + GarageConfig.packs.fly.stand) then
				finish(p)
				return
			end
		else
			local look = ModShow.next(p.show, facing, p.done)
			if look then
				p.done[look.id] = true
				go(p, m, now, look, false)
			elseif ModShow.home(p.show, facing, p.done) then
				p.home = true
				go(p, m, now, nil, true)
			else
				p.hurry = ModShow.ahead(p.show, facing, p.done) > p.show.hurry
			end
		end
	end
	advance(p, m, now)
end

function ModsPlay.playing(): boolean
	return play ~= nil
end

-- How fast the car turns now, degrees a second.
function ModsPlay.spin(): number?
	local p = play
	return if p then (if p.firstBy or p.hurry then p.show.first.spin else p.show.spin) else nil
end

-- From the start again: round to the front and every panel off, if they are on
-- (and the first flight is over).
function ModsPlay.again()
	local p = play
	if p and p.begun and not p.liftAt then
		p.begin, p.home, p.restUntil = true, false, 0
		p.firstBy = os.clock() + p.show.first.wait
	end
end

-- Ends it. `back`: the panels up there drop, and the car is as it came; else it
-- is left as it is, for whoever dresses it next.
function ModsPlay.stop(back: boolean)
	local p = play
	play = nil
	if not p then
		return
	end
	local m = p.model()
	if not back or not m or not m.Parent or p.on ~= m then
		clear(p)
		return
	end
	local now = os.clock()
	p.next, p.home = nil, false
	if p.liftAt then
		p.landAt = math.min(p.landAt or now, now)
	elseif p.was then
		land(p, m, now)
	end
	settleTo(p, nil, now)
	task.spawn(function()
		-- (Until it is still; or begun again, or the car gone.)
		while m.Parent and not play and (p.liftAt or os.clock() < math.max(p.hitAt + SPRING.seconds, p.stanceAt + GarageConfig.packs.fly.stand)) do
			advance(p, m, os.clock())
			task.wait()
		end
		if m.Parent and not play and p.model() == m then
			apply(p, m, {})
		end
		clear(p)
	end)
end

return ModsPlay
