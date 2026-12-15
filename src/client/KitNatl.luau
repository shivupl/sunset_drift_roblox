--!strict
-- Natl (two wheels) on a kit car.
--
-- The owner, 2026-12-15: "see if you are able ot make natl possible for the
-- other 2 modes (medium and pro) as they dont seem to have it". Hajwala's
-- car is the A-Chassis kit: no sim of ours runs on it, so nothing stepped
-- the natl's controller (Shared.VehicleSim.TwoWheel) and KitHud told the
-- HUD the car could not lift. This steps that same controller on the kit
-- car's body and lays its roll torque on the car through a Torque of ours.
-- The drive stays the kit's, untouched: its wheels, springs and friction
-- carry the car up there.
--
-- The controller's numbers (CarConfig.twoWheel) were found on our own cars:
-- in metres and kilograms, falling at units.gravity. A kit car is in studs,
-- falling at workspace.Gravity. So the body is measured as it is and the
-- numbers are scaled to it once (KitTune.natl has the rule): the torques by
-- how hard gravity holds this car down against how hard it holds ours, the
-- dampers by that over how much faster it swings. Gravity here is what is
-- left of workspace.Gravity after the kit's own #GRAVCOMP forces.
--
-- The lean keys are our own cars': Q and E, the phone's NATL pair (through
-- Input.raw, which KitPad's Touch binding fills) and the harness's
-- OvLeanLeft / OvLeanRight.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared.KitTune)
local ConfigLoader = require(Shared.ConfigLoader)
local TwoWheel = require(Shared.VehicleSim.TwoWheel)
local Input = require(script.Parent.Input)

local KitNatl = {}

-- What KitHud tells the HUD each frame. `on`: a kit car that can lift is
-- being driven.
KitNatl.state = {
	on = false,
	mode = "idle",
	rollDeg = 0,
	marginDeg = 0,
}

-- The most the front wheels may be turned while the car is up, degrees
-- (+ = right), toward and away from the lifted side; nil with all four
-- wheels down.
local capSide = 0
local capToward: number? = nil
local capAway = 0

-- A front wheel's angle (+ = right) held to what a car on two wheels may
-- steer. This lays it on the kit's steering gyros itself; KitCounterSteer,
-- which writes them too, passes its own angle through here so that the two
-- agree whichever runs first.
function KitNatl.capSteer(angleDeg: number): number
	local toward = capToward
	if not toward then
		return angleDeg
	end
	if angleDeg * capSide >= 0 then
		return math.clamp(angleDeg, -toward, toward)
	end
	return math.clamp(angleDeg, -capAway, capAway)
end

local WHEELS = { "FL", "FR", "RL", "RR" }

function KitNatl.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?)
	local N = KitTune.natl
	local seat = car:FindFirstChild("DriveSeat")
	local folder = car:FindFirstChild("Wheels")
	if not N or not seat or not seat:IsA("BasePart") or not folder then
		return
	end
	local wheels: { BasePart } = {}
	for _, name in WHEELS do
		local w = folder:FindFirstChild(name)
		if not w or not w:IsA("BasePart") then
			return
		end
		table.insert(wheels, w)
	end
	-- The kit's steering: a gyro on each front wheel's arm, set by its
	-- Drive after physics as base * Angles(0, -angle, 0).
	local gyros: { { gyro: BodyGyro, base: BasePart } } = {}
	for _, name in { "FL", "FR" } do
		local wheel = folder:FindFirstChild(name)
		local arm = wheel and wheel:FindFirstChild("Arm")
		local gyro = arm and arm:FindFirstChild("Steer")
		local wheelBase = wheel and wheel:FindFirstChild("Base")
		if gyro and gyro:IsA("BodyGyro") and wheelBase and wheelBase:IsA("BasePart") then
			table.insert(gyros, { gyro = gyro, base = wheelBase })
		end
	end
	local lockDeg = 0
	local tuneModule = car:FindFirstChild("A-Chassis Tune")
	if tuneModule and tuneModule:IsA("ModuleScript") then
		local tune = (require :: any)(tuneModule)
		local outer = (tune.LockToLock * 180) / tune.SteerRatio
		lockDeg = math.max(outer, math.min(outer - (outer * (1 - tune.Ackerman)), outer * 1.2))
	end

	local player = Players.LocalPlayer
	local game_ = ConfigLoader.current()
	local base = game_.twoWheel

	local attachment = Instance.new("Attachment")
	attachment.Name = "Own_Natl"
	attachment.Parent = seat
	local torque = Instance.new("Torque")
	torque.Name = "Own_NatlTorque"
	torque.Attachment0 = attachment
	torque.RelativeTo = Enum.ActuatorRelativeTo.World
	torque.Torque = Vector3.zero
	torque.Parent = seat

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { car, hum.Parent :: Instance }

	-- Studio only: the player's attribute `KitNatlLab`, JSON of any of
	-- KitTune.natl's `torque`, `damping`, `yaw`, `lift` and `over`, laid
	-- over them at once; "" turns it off. `DbgKitNatl` reads the mode.
	local lab: { [string]: any } = {}
	local labConn: RBXScriptConnection? = nil
	local relay = false
	if RunService:IsStudio() then
		local function readLab()
			local raw = player:GetAttribute("KitNatlLab")
			local ok, got = pcall(function()
				return HttpService:JSONDecode(if type(raw) == "string" and raw ~= "" then raw else "{}")
			end)
			lab = if ok and type(got) == "table" then got else {}
			relay = true
		end
		readLab()
		labConn = player:GetAttributeChangedSignal("KitNatlLab"):Connect(readLab)
	end

	-- How hard the body is really pulled down, studs/s2. The kit holds its
	-- cars up against most of workspace.Gravity with forces of its own
	-- (BodyForces named #GRAVCOMP, on the body's weight block and on every
	-- wheel part: 8,436 of 1.6 Swing's 10,262 of weight, which leaves 34.9
	-- studs/s2, our own cars' 9.81 m/s2 at 0.28 m a stud). Scaled to all of
	-- workspace.Gravity the lift threw the car to 55 degrees in 0.2 s and
	-- the hold carried it on up (2026-12-15).
	local function pullNow(): number
		local held = 0
		local root = seat.AssemblyRootPart
		for _, d in car:GetDescendants() do
			if d:IsA("BodyForce") and d.Parent and d.Parent:IsA("BasePart") and (d.Parent :: BasePart).AssemblyRootPart == root then
				held += d.Force.Y
			end
		end
		return math.max(workspace.Gravity - held / math.max(seat.AssemblyMass, 1e-3), 1)
	end
	local pull = pullNow()

	-- The kit's own steering input (its interface's SteerT, -1 to 1): how
	-- much of an arrow is held, for the nose's hold.
	local steerT: NumberValue? = nil

	local state = TwoWheel.new()
	local cfg: TwoWheel.Config? = nil
	local yawDamping = 0
	local comHeight = 0
	local shared = KitNatl.state
	shared.on, shared.mode, shared.rollDeg, shared.marginDeg = true, "idle", 0, base.tipRollDeg

	local conn: RBXScriptConnection
	conn = RunService.PreSimulation:Connect(function(dt: number)
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			if labConn then
				labConn:Disconnect()
			end
			torque:Destroy()
			attachment:Destroy()
			capToward = nil
			shared.on, shared.mode, shared.rollDeg = false, "idle", 0
			return
		end
		local cf = seat.CFrame
		local up, forward = cf.UpVector, cf.LookVector
		local angVel = seat.AssemblyAngularVelocity
		local rollDeg = math.deg(math.asin(math.clamp(-cf.RightVector.Y, -1, 1)))

		-- The body as it stands: where its wheels are, which are down.
		local minX, maxX = math.huge, -math.huge
		local minZ, maxZ = math.huge, -math.huge
		local groundedLeft, groundedRight = 0, 0
		local bottomSum, bottomCount = 0, 0
		local lifted = 0
		for i, w in wheels do
			local at = cf:PointToObjectSpace(w.Position)
			local radius = w.Size.Y / 2
			minX, maxX = math.min(minX, at.X), math.max(maxX, at.X)
			minZ, maxZ = math.min(minZ, at.Z), math.max(maxZ, at.Z)
			if workspace:Raycast(w.Position, -up * (radius * N.reach), params) then
				if at.X < 0 then
					groundedLeft += 1
				else
					groundedRight += 1
				end
				bottomSum += at.Y - radius
				bottomCount += 1
			end
			-- A wheel that is its own assembly is carried up with the body.
			if i <= 2 and w.AssemblyRootPart ~= seat.AssemblyRootPart then
				lifted += w.AssemblyMass
			end
		end
		local com = cf:PointToObjectSpace(seat.AssemblyCenterOfMass)
		if bottomCount > 0 then
			comHeight = com.Y - bottomSum / bottomCount
		end
		local halfTrack = (maxX - minX) / 2
		local function knob(name: string): number
			local v = lab[name]
			return if type(v) == "number" then v else (N :: any)[name]
		end
		-- The measured body over the reckoned one (KitTune.natl.weight).
		local mass = (seat.AssemblyMass + lifted) * knob("weight")
		local gravity = pull
		local comUp = comHeight * knob("comHeight")

		-- The controller's numbers, scaled to this body once.
		local scaled = cfg
		if relay then
			relay = false
			scaled = nil
			pull = pullNow()
		end
		if not scaled then
			local like = N.like
			local hold = mass * gravity * halfTrack / (like.massKg * game_.units.gravity * like.halfTrackM)
			local quick = math.sqrt((gravity / halfTrack) / (game_.units.gravity / like.halfTrackM))
			local made = table.clone(base)
			for _, key in N.torques do
				(made :: any)[key] = (base :: any)[key] * hold * knob("torque")
			end
			for _, key in N.dampers do
				(made :: any)[key] = (base :: any)[key] * hold / quick * knob("damping")
			end
			made.liftTorque *= knob("lift")
			for key, value in N.over do
				(made :: any)[key] = value
			end
			if type(lab.over) == "table" then
				for key, value in lab.over do
					(made :: any)[key] = value
				end
			end
			yawDamping = game_.twoWheel.yawDamping * hold / quick * knob("yaw")
			scaled = made
			cfg = made
		end

		local leanLeft = Input.raw.leanLeft or player:GetAttribute("OvLeanLeft") == true
		local leanRight = Input.raw.leanRight or player:GetAttribute("OvLeanRight") == true
		if UserInputService:GetFocusedTextBox() == nil then
			leanLeft = leanLeft or UserInputService:IsKeyDown(Enum.KeyCode.Q)
			leanRight = leanRight or UserInputService:IsKeyDown(Enum.KeyCode.E)
		end

		local roll = TwoWheel.step(
			state,
			scaled :: TwoWheel.Config,
			{
				massKg = mass,
				gravity = gravity,
				comHeightM = comUp,
				halfTrackM = halfTrack - state.side * (com.X - (minX + maxX) / 2),
			},
			false,
			if leanLeft then 1 else 0,
			if leanRight then 1 else 0,
			rollDeg,
			math.deg(angVel:Dot(forward)),
			groundedLeft,
			groundedRight,
			dt,
			seat.AssemblyLinearVelocity.Magnitude * N.kmhPerStudS
		)
		if not steerT then
			local face = interfaceOf(car)
			local values = face and face:FindFirstChild("Values")
			local v = values and values:FindFirstChild("SteerT")
			if v and v:IsA("NumberValue") then
				steerT = v
			end
		end
		local arrow = if steerT then math.clamp(math.abs(steerT.Value), 0, 1) else 0
		local total = forward * roll
		if TwoWheel.isActive(state) then
			-- Firmer with the arrows let go (KitTune.natl.yawFree).
			local free = knob("yawFree")
			total -= up * (yawDamping * (free + (1 - free) * arrow) * math.deg(angVel:Dot(up)))
		end
		torque.Torque = if total == total then total else Vector3.zero

		-- The steering while up: a share of the kit's lock toward the
		-- lifted side, and away from it no more than `awayG` of sideways
		-- pull at this speed (KitTune.natl has why).
		-- Held only while the lifted side's wheels are off the road (side +1:
		-- rolled right, the left wheels up), eased in over engageS and out
		-- over releaseS, each way from where it was.
		local liftedDown = if state.side > 0 then groundedLeft else groundedRight
		local isUp = TwoWheel.isActive(state) and liftedDown == 0
		if lockDeg > 0 and (isUp or capToward ~= nil) then
			local full = lockDeg * 1.2
			local wantToward, wantAway = full, full
			if isUp then
				local v = seat.AssemblyLinearVelocity.Magnitude
				capSide = state.side
				wantAway = math.deg(math.atan(knob("awayG") * gravity * (maxZ - minZ) / math.max(v * v, 1)))
				wantToward = lockDeg * knob("steerToward")
			end
			local function toward(now: number, want: number): number
				local seconds = if want < now then knob("engageS") else knob("releaseS")
				local step = full * dt / math.max(seconds, 1e-3)
				return if want < now then math.max(now - step, want) else math.min(now + step, want)
			end
			local fresh = capToward == nil
			capToward = toward(capToward or full, wantToward)
			capAway = toward(if fresh then full else capAway, wantAway)
			if not isUp and (capToward :: number) >= full and capAway >= full then
				capToward = nil
			end
		end
		if capToward then
			for _, g in gyros do
				local _, yaw = g.base.CFrame:ToObjectSpace(g.gyro.CFrame):ToOrientation()
				local angle = -math.deg(yaw)
				local held = KitNatl.capSteer(angle)
				if held ~= angle then
					g.gyro.CFrame = g.base.CFrame * CFrame.Angles(0, -math.rad(held), 0)
				end
			end
		end
		shared.mode, shared.rollDeg, shared.marginDeg = state.mode, rollDeg, state.marginDeg
		if labConn then
			player:SetAttribute("DbgKitNatl", state.mode)
		end
	end)
end

return KitNatl
