--!strict
-- The kit car's body on its suspension, for the eye alone (KitTune.sway has
-- the owner's words and the numbers; Shared.BodySprings the physics). The
-- kit's own car drives as it ships, unseen. The body it wears hangs from a
-- joint of ours, and each frame this feels what the car felt (its change of
-- speed, the hill it stands on, how high each of the kit's wheels is, the
-- road's waves under each) and turns the joint. The driver leans with it,
-- and so does the eye in first person. The drawn wheels stay on the road and
-- the arches move over them; one with no weight on it hangs down, and the
-- front ones lean into the way they are turned.
-- Nothing here has mass or touches anything, and nothing of the drive reads it.
--
-- The first try at it is still here to compare (KitSwayFirst): the
-- LocalPlayer's attribute `BodySway` 1 is that one, anything else this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BodySprings = require(Shared:WaitForChild("BodySprings"))
local KitTune = require(Shared:WaitForChild("KitTune"))
local CameraViews = require(script.Parent.CameraViews)
local KitSwayFirst = require(script.Parent.KitSwayFirst)

local KitSway = {}
KitSway.ATTRIBUTE = "BodySway"

-- Which suspension is on: 1 the first, 2 this one.
function KitSway.pick(): number
	return if Players.LocalPlayer:GetAttribute(KitSway.ATTRIBUTE) == 1 then 1 else 2
end

local ORDER = { "FL", "FR", "RL", "RR" }
local STUD_M = 0.28
local G = BodySprings.G
-- Farther than this from the camera nobody sees it.
local SEEN_STUDS = 350
-- How quickly a wheel's own height at rest is learnt, seconds: at first, and
-- after (a load, a slope).
local LEARN_FIRST, LEARN = 0.3, 20
local LEARN_FOR = 3

type Wheel = {
	kit: BasePart,
	rest: number?, -- its height in the seat's space at rest, studs
	last: number,
	speed: number, -- m/s, + = up
	hang: number, -- how far it hangs down now, metres
	hangV: number,
}
export type Sway = {
	seat: BasePart,
	weld: Weld,
	pivot: Vector3, -- what the body turns about, in the seat's space
	body: BodySprings.Body?,
	state: BodySprings.State,
	first: KitSwayFirst.State,
	picked: number, -- which one it last moved on
	wheels: { Wheel },
	last: Vector3?, -- the car's velocity a frame ago
	age: number,
	frame: number,
	offset: CFrame, -- the body from where the seat has it
	driver: Weld?,
	driverC0: CFrame,
}

local bySeat: { [BasePart]: Sway } = setmetatable({}, { __mode = "k" }) :: any
-- One step a frame, whoever asks first (the camera or the car's drawing).
local frame = 0
RunService.Heartbeat:Connect(function()
	frame += 1
end)

-- The joint the body hangs from.
function KitSway.new(seat: BasePart, shell: Instance): (BasePart, Sway)
	local root = Instance.new("Part")
	root.Name = "SwayRoot"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
	root.CastShadow = false
	root.Anchored = false
	root.Massless = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = seat.CFrame
	local weld = Instance.new("Weld")
	weld.Name = "SwayWeld"
	weld.Part0 = seat
	weld.Part1 = root
	weld.Parent = root
	root.Parent = shell
	local s: Sway = {
		seat = seat,
		weld = weld,
		pivot = Vector3.zero,
		body = nil,
		state = BodySprings.state(),
		first = KitSwayFirst.state(),
		picked = 2,
		wheels = {},
		last = nil,
		age = 0,
		frame = -1,
		offset = CFrame.identity,
		driver = nil,
		driverC0 = CFrame.identity,
	}
	bySeat[seat] = s
	return root, s
end

-- The car's own suspension, from the body it wears: its axles, its height
-- and the room under it (KitCar, again with every change of stance). Studs,
-- in the seat's space.
function KitSway.fit(s: Sway, hubs: { [string]: { kit: BasePart, at: Vector3 } }, road: number, low: number, roof: number)
	local cfg = KitTune.sway
	for _, name in ORDER do
		if not cfg or not hubs[name] then
			s.body = nil
			return
		end
	end
	assert(cfg)
	local fl, fr, rl, rr = hubs.FL.at, hubs.FR.at, hubs.RL.at, hubs.RR.at
	local front, rear = (fl.Z + fr.Z) / 2, (rl.Z + rr.Z) / 2
	local middle = (fl + fr + rl + rr) / 4
	s.pivot = Vector3.new(middle.X, road + cfg.rollAxisM / STUD_M, middle.Z)
	local clear, tall = (low - road) * STUD_M, (roof - road) * STUD_M
	-- As much stiffer as its travel is shorter than a car's with room, so a
	-- lowered one keeps off the road as a real one does.
	local usual = 0.22 * cfg.travelShare
	local travel = math.clamp(clear * cfg.travelShare, cfg.travelM[1], cfg.travelM[2])
	local stiff = math.clamp(math.sqrt(usual / travel), 0.9, cfg.stiffMost)
	s.body = BodySprings.body(
		cfg.springs,
		math.abs(middle.Z - front) * STUD_M,
		math.abs(rear - middle.Z) * STUD_M,
		math.abs(fr.X - fl.X) / 2 * STUD_M,
		math.max(tall * cfg.cgShare - cfg.rollAxisM, 0.2),
		travel,
		cfg.droopM,
		stiff
	)
	for i, name in ORDER do
		local had = s.wheels[i]
		if not had or had.kit ~= hubs[name].kit then
			s.wheels[i] = { kit = hubs[name].kit, rest = nil, last = 0, speed = 0, hang = 0, hangV = 0 }
		end
	end
end

-- The driver leans with the cabin: their seat's weld, moved as the body is.
-- (Every part of a driver in a kit car is massless.)
local function leanDriver(s: Sway)
	local weld = s.driver
	if not weld or weld.Parent ~= s.seat then
		local found = s.seat:FindFirstChild("SeatWeld")
		weld = if found and found:IsA("Weld") then found else nil
		s.driver = weld
		if weld then
			s.driverC0 = weld.C0
		end
	end
	if weld then
		weld.C0 = s.offset * s.driverC0
	end
end

-- `body`: where the body goes; `offset`: where the driver and the eye do.
local function put(s: Sway, body: CFrame, offset: CFrame)
	if s.weld.C0 ~= body then
		s.weld.C0 = body
	end
	s.offset = offset
	leanDriver(s)
end

local function rest(s: Sway)
	s.state = BodySprings.state()
	KitSwayFirst.rest(s.first)
	for _, w in s.wheels do
		w.hang, w.hangV, w.speed = 0, 0, 0
	end
	put(s, CFrame.identity, CFrame.identity)
end

-- In first person the first springs keep the body still: its eye is fixed to
-- the seat, and a cabin rocking round it would swim.
local function inside(seat: BasePart): boolean
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.SeatPart == seat and CameraViews.kitFirstPerson()
end

function KitSway.step(s: Sway, dt: number)
	if s.frame == frame then
		return
	end
	s.frame = frame
	local cfg, body = KitTune.sway, s.body
	local seat = s.seat
	local velocity = seat.AssemblyLinearVelocity
	local last = s.last
	s.last = velocity
	local camera = workspace.CurrentCamera
	local far = camera ~= nil and (camera.CFrame.Position - seat.Position).Magnitude > SEEN_STUDS
	if not cfg or not body or not last or dt <= 0 or far or seat.Anchored then
		rest(s)
		return
	end
	local picked = KitSway.pick()
	if picked ~= s.picked then
		s.picked = picked
		rest(s)
	end
	if picked == 1 then
		if inside(seat) then
			rest(s)
		else
			put(s, KitSwayFirst.step(s.first, seat, last, dt), CFrame.identity)
		end
		return
	end
	s.age += dt
	local at = seat.CFrame
	local gain = (velocity - last) * STUD_M
	if gain.Magnitude > cfg.jumpMs then
		gain = Vector3.zero -- (a respawn, the garage)
	end
	-- Up on two wheels: 0 to 1, and which side is off the road.
	local up, right = at.UpVector, at.RightVector
	local tipped = math.clamp((cfg.liftFromUp - math.sqrt(math.max(0, 1 - right.Y * right.Y))) / (cfg.liftFromUp - cfg.liftToUp), 0, 1)
	-- What pushes the body, in the car's own axes. Tipped, the weight is
	-- balanced over the wheels it stands on, so little of it leans the body.
	local felt = at:VectorToObjectSpace(gain / dt)
	local lean = 1 - tipped * (1 - cfg.tippedShare)
	local push = Vector3.new(
		felt.X + G * right.Y * lean,
		math.max(0, felt.Y + G * up.Y + G * (1 - up.Y) * tipped),
		felt.Z + G * at.ZVector.Y
	)
	-- The wheels: how high the kit has each over its rest, and the road.
	local speed = velocity.Magnitude * STUD_M
	local heights, speeds = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }
	local learn = 1 - math.exp(-dt / (if s.age < LEARN_FOR then LEARN_FIRST else LEARN))
	local rolling = math.clamp(speed / 5, 0, 1)
	for i, w in s.wheels do
		local place = w.kit.Position
		local y = at:PointToObjectSpace(place).Y
		local base = w.rest or y
		if tipped == 0 then
			base += (y - base) * learn
		end
		w.rest = base
		local height = math.clamp((y - base) * STUD_M, -cfg.droopM, body.travelM)
		if tipped == 0 then
			for _, wave in cfg.road do
				local long = wave[1] / STUD_M
				height += wave[2] * 2 * rolling * math.noise(place.X / long, place.Z / long, long)
			end
		end
		local v = (height - w.last) / dt
		w.speed += (math.clamp(v, -2, 2) - w.speed) * (1 - math.exp(-30 * dt))
		w.last = height
		heights[i], speeds[i] = height, w.speed
		-- Off the road it hangs: the high side on two wheels, all in the air.
		local high = (i % 2 == 1) == (right.Y < 0)
		local loose = math.max(if high then tipped else 0, 1 - math.clamp(push.Y / (0.3 * G), 0, 1))
		local f = 2 * math.pi * cfg.droopHz
		local h = math.min(dt, 1 / 30)
		w.hangV += (f * f * (loose * cfg.droopM - w.hang) - 2 * 0.55 * f * w.hangV) * h
		w.hang += w.hangV * h
	end
	BodySprings.step(cfg.springs, body, s.state, { push = push, wheel = heights, wheelV = speeds }, dt)
	local st = s.state
	local offset = CFrame.new(s.pivot + Vector3.yAxis * (st.heave / STUD_M)) * CFrame.Angles(st.pitch, 0, st.roll) * CFrame.new(-s.pivot)
	put(s, offset, offset)
end

-- Where the body is from where the seat has it, this frame (first person's
-- eye rides on it).
function KitSway.offset(seat: BasePart, dt: number): CFrame
	local s = bySeat[seat]
	if not s then
		return CFrame.identity
	end
	KitSway.step(s, dt)
	return s.offset
end

-- What the drawn wheel of a corner does besides the kit's: how far it hangs,
-- studs, and how far its top leans to the left, radians. `turned`: how far it
-- is steered, radians, + = right.
function KitSway.wheel(s: Sway, corner: string, turned: number): (number, number)
	local cfg = KitTune.sway
	local w = s.wheels[table.find(ORDER, corner) or 0]
	if not cfg or not s.body or not w or s.picked == 1 then
		return 0, 0
	end
	return math.max(w.hang, -0.01) / STUD_M, s.state.roll * cfg.camberShare - math.sin(math.rad(cfg.casterDeg)) * math.sin(turned)
end

return KitSway
