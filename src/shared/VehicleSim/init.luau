--!strict
-- Glue between Roblox and the pure physics modules. One instance per car.
-- step() raycasts each corner, computes every force in SI about the centre
-- of mass, writes one VectorForce and one Torque on the chassis, moves the
-- wheel hubs (which carry the body's wheel meshes), and returns a
-- VehicleState for the debug panel.
--
-- It only ever touches the Rig, found through VehicleRig.handles(); the
-- Body is visual and rides along on the hubs and the chassis.
--
-- Runs on whoever owns the assembly: the driving client, or the server for a
-- parked car (zero input) so it keeps sitting on its springs.
local Shared = script.Parent
local Types = require(Shared.Types)
local Units = require(Shared.Units)
local Curve = require(Shared.Curve)
local CarConfig = require(Shared.CarConfig)
local VehicleRig = require(Shared.VehicleRig)
local Steering = require(script.Steering)
local Suspension = require(script.Suspension)
local Tire = require(script.Tire)
local Wheel = require(script.Wheel)
local Drivetrain = require(script.Drivetrain)
local TwoWheel = require(script.TwoWheel)
local Throw = require(script.Throw)
local DriftControl = require(script.DriftControl)
local Line = require(script.Line)
local Arcade = require(script.Arcade)
local Physical = require(script.Physical)

type Config = CarConfig.Config
type InputState = Types.InputState
type VehicleState = Types.VehicleState
type WheelState = Types.WheelState

type Wheel = {
	name: string,
	front: boolean,
	left: boolean,
	attachment: Attachment, -- the ray origin
	part: BasePart, -- the hub
	weld: Weld,
	compression: number,
	spinAngle: number,
	omega: number, -- rad/s, integrated by the slip model (Wheel.luau); unused by the legacy tyre
	state: WheelState,
}

type Contact = {
	wheel: Wheel,
	hitDistM: number?,
	susp: Suspension.Result,
	hpM: Vector3,
	contactM: Vector3,
	normal: Vector3,
	heading: Vector3,
	right: Vector3,
	vLong: number,
	vLat: number,
	steerDeg: number,
}

local VehicleSim = {}
VehicleSim.__index = VehicleSim

export type Sim = typeof(setmetatable(
	{} :: {
		config: Config,
		model: Model,
		chassis: BasePart,
		vectorForce: VectorForce,
		torque: Torque,
		rayParams: RaycastParams,
		wheels: { Wheel },
		drivetrain: Drivetrain.State,
		twoWheel: TwoWheel.State,
		steerDeg: number,
		comHeightM: number,
		handbrakeLevel: number,
		slideHold: number, -- seconds the gearbox still treats the car as sliding
		throwTail: number,
		flickSign: number, -- sign of the last strong steer input, 0 none
		flickAge: number, -- seconds since that input
		assistDeg: number, -- the drift assist's steer, degrees (steering.driftAssistSlewDegPerSec)
		tailFirst: boolean, -- travelling tail first (steering.tailFirst)
		flickTimer: number, -- seconds of rear grip cut left after a flick
		lastFlatVel: Vector3, -- last step's horizontal velocity, for the path's turn rate
		lastPosition: Vector3?, -- chassis position last step, studs, to spot a reset
		pathRateDeg: number, -- filtered rate the velocity direction is turning, deg/s, + = right
		throw: Throw.State,
		driftControl: DriftControl.State, -- the pedals in a slide: the gas hold, the feather, the kick
		spinAccumDeg: number, -- signed, unwrapped drift-angle travel of the current spin
		spinCount: number,
		lastDriftDeg: number,
		spinStraight: number, -- seconds the car has been under spinSlipDeg
		arcade: Arcade.State, -- the arcade drive's grip (Arcade.luau)
		physical: Physical.State?, -- the physical drive's wheels, while it is on (Physical.luau)
		yawInertia: number, -- kg·m², about the car's up axis, estimated from its parts
		inertiaAge: number, -- seconds since yawInertia was worked out
		lastState: VehicleState,
	},
	VehicleSim
))

local WHEEL_DEFS = VehicleRig.WHEELS

local function newWheelState(name: string): WheelState
	return {
		name = name,
		grounded = false,
		compression = 0,
		load = 0,
		slipAngleDeg = 0,
		saturated = false,
		locked = false,
		visualOmega = 0,
		steerDeg = 0,
		fx = 0,
		fy = 0,
	}
end

local function emptyState(wheels: { Wheel }): VehicleState
	local ws = {}
	for _, w in wheels do
		table.insert(ws, w.state)
	end
	return {
		speedMps = 0,
		speedKmh = 0,
		gear = 1,
		rpm = 0,
		throttle = 0,
		brake = 0,
		steer = 0,
		steerDeg = 0,
		steerLock = 1,
		lean = 0,
		driftAngleDeg = 0,
		yawRateDegPerSec = 0,
		spinCount = 0,
		spinProgressDeg = 0,
		twoWheelMode = "idle",
		rollDeg = 0,
		rollMarginDeg = 0,
		handbrake = false,
		driftAssist = 0,
		wheels = ws,
	}
end

local function isFinite(v: Vector3): boolean
	local m = v.Magnitude
	return m == m and m ~= math.huge
end

function VehicleSim.new(model: Model, config: Config): Sim
	local rig = VehicleRig.handles(model)
	local chassis = rig.chassis
	local wheels: { Wheel } = {}
	for _, def in WHEEL_DEFS do
		local hub = rig.hubs[def.name]
		table.insert(wheels, {
			name = def.name,
			front = def.front,
			left = def.left,
			attachment = rig.rayOrigins[def.name],
			part = hub.part,
			weld = hub.weld,
			compression = 0,
			spinAngle = 0,
			omega = 0,
			state = newWheelState(def.name),
		})
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { model }
	rayParams.IgnoreWater = true

	local self = setmetatable({
		config = config,
		model = model,
		chassis = chassis,
		vectorForce = rig.force,
		torque = rig.torque,
		rayParams = rayParams,
		wheels = wheels,
		drivetrain = Drivetrain.new(config.drivetrain),
		twoWheel = TwoWheel.new(),
		steerDeg = 0,
		comHeightM = 0.5,
		handbrakeLevel = 0,
		slideHold = 0,
		throwTail = 0,
		flickSign = 0,
		flickAge = 0,
		assistDeg = 0,
		tailFirst = false,
		flickTimer = 0,
		lastFlatVel = Vector3.zero,
		lastPosition = nil,
		pathRateDeg = 0,
		throw = Throw.new(),
		driftControl = DriftControl.new(),
		spinAccumDeg = 0,
		spinCount = 0,
		lastDriftDeg = 0,
		spinStraight = 0,
		arcade = Arcade.new(),
		physical = nil :: Physical.State?,
		yawInertia = 0,
		inertiaAge = math.huge,
		lastState = emptyState(wheels),
	}, VehicleSim)
	return self
end

-- The assembly's moment of inertia about the car's up axis, kg·m². Roblox
-- does not expose it, and the arcade drive turns the car by a torque, so it
-- needs it to mean a yaw acceleration: every part's mass at its distance
-- from the centre of mass, plus each part's own box. The seated character
-- is welded in and counts.
local function yawInertia(chassis: BasePart, mps: number): number
	local cf = chassis.CFrame
	local up = cf.UpVector
	local com = chassis.AssemblyCenterOfMass
	local total = 0
	for _, part in chassis:GetConnectedParts(true) do
		if part:IsA("BasePart") and not part.Massless then
			local m = part:GetMass()
			local d = part.Position - com
			local flat = (d - up * d:Dot(up)).Magnitude * mps
			local size = part.Size * mps
			total += m * flat * flat + m * (size.X * size.X + size.Z * size.Z) / 12
		end
	end
	return math.max(total, 1)
end

function VehicleSim.setConfig(self: Sim, config: Config)
	self.config = config
end

-- The seated character is welded into the assembly; keep it out of the rays.
function VehicleSim.setCharacter(self: Sim, character: Model?)
	self.rayParams.FilterDescendantsInstances = if character then { self.model, character } else { self.model }
end

-- The arcade drive's forces (Arcade.luau), in place of the tyres: the
-- path's pull toward the nose and the engine and brakes at the ground under
-- the centre of mass (so the body leans and squats on its springs, but no
-- yaw comes from them), the nose turned by a torque, and the springs at
-- their hardpoints as ever. Each car keeps its engine, gearbox and brakes
-- (Drivetrain), so a pickup is still slow off the line and a sports car
-- quick. Wheel hubs and the effects' wheel state are filled in from it.
function VehicleSim.arcadeForces(
	self: Sim,
	ac: Arcade.Config,
	input: InputState,
	contacts: { any },
	drive: Drivetrain.Output,
	groundCount: number,
	dt: number,
	applyAt: (Vector3, Vector3) -> (),
	addTorque: (Vector3) -> ()
): Arcade.Output
	local cfg = self.config
	local mps = cfg.units.metersPerStud
	local chassis = self.chassis
	local cf = chassis.CFrame
	local up, forward, right = cf.UpVector, cf.LookVector, cf.RightVector
	local comM = chassis.AssemblyCenterOfMass * mps
	local vel = chassis.AssemblyLinearVelocity * mps
	local angVel = chassis.AssemblyAngularVelocity
	local mass = chassis.AssemblyMass
	local g = cfg.units.gravity
	local vLong, vLat = vel:Dot(forward), vel:Dot(right)
	local grounded = groundCount / 4

	self.inertiaAge += dt
	if self.inertiaAge >= 2 then
		self.inertiaAge = 0
		self.yawInertia = yawInertia(chassis, mps)
	end

	local out = Arcade.step(ac, self.arcade, {
		throttle = input.throttle,
		steer = input.steer,
		handbrake = input.handbrake,
		vLong = vLong,
		vLat = vLat,
		yawRateDeg = -math.deg(angVel:Dot(up)),
		lockDeg = cfg.steering.maxSteerDeg,
		wheelbaseM = cfg.body.wheelbase,
		gravity = g,
		grounded = grounded,
		dt = dt,
		-- Over the ground, clockwise from above (+ = further right).
		courseDeg = math.deg(math.atan2(vel.X, -vel.Z)),
	})

	-- Engine and brakes, from the car's own drivetrain. The launch is
	-- capped at launchG (what the tyres put down), the brakes at brakeG.
	local driveCap = ac.launchG * mass * g * grounded
	local driveN = math.clamp(2 * drive.drivePerRearWheel, -driveCap, driveCap)
	local brakeFade = math.clamp(math.abs(vLong) / cfg.drivetrain.brakeFadeMps, 0, 1)
	local brakeN = 2 * (drive.brakePerFrontWheel + drive.brakePerRearWheel + drive.engineBrakePerRearWheel)
	brakeN = math.min(brakeN, ac.brakeG * mass * g * grounded) * brakeFade
	local longN = driveN - (if vLong >= 0 then 1 else -1) * brakeN + out.longAccel * mass
	-- Parked: hold still rather than creep on a slope or a spring's push.
	if input.throttle < 0.05 and input.brake < 0.05 and not input.handbrake and vel.Magnitude < 1 then
		longN -= vLong * mass * 4 * grounded
	end
	local ground = comM - up * self.comHeightM
	applyAt(forward * longN + right * (out.latAccel * mass), ground)
	-- + yaw = right = a negative rotation about up.
	addTorque(-up * (math.rad(out.yawAccelDeg) * self.yawInertia))

	-- Springs, and the wheels as drawn and as the effects read them.
	local driftDeg = -out.noseDeg
	local sliding = out.drifting or input.handbrake
	for _, c in contacts do
		local w = c.wheel
		applyAt(up * c.susp.force, c.hpM)
		local steerDeg = if w.front then out.visualSteerDeg else 0
		local ws = w.state
		ws.grounded = c.susp.grounded
		ws.compression = c.susp.compression
		ws.load = c.susp.force
		ws.slipAngleDeg = if w.front then driftDeg - steerDeg else driftDeg
		ws.saturated = c.susp.grounded and not w.front and sliding and math.abs(driftDeg) >= ac.slideKeepDeg
		ws.locked = not w.front and input.handbrake and c.susp.grounded
		ws.steerDeg = steerDeg
		ws.fx = 0
		ws.fy = 0
		-- The hub: at the ray hit, steered, rolling with the road (a
		-- locked rear stops). The slip model's spin is kept at the road's
		-- speed so a hand-back to the tyres starts clean.
		local omega = if ws.locked then 0 else c.vLong / cfg.body.wheelRadius
		w.omega = omega
		ws.visualOmega = omega
		w.spinAngle -= omega * dt
		local dropM = cfg.suspension.restLength - c.susp.compression
		w.weld.C0 = CFrame.new(w.attachment.Position - Vector3.new(0, dropM / mps, 0))
			* CFrame.Angles(0, -math.rad(steerDeg), 0)
			* CFrame.Angles(w.spinAngle, 0, 0)
	end
	return out
end

-- The spin counter (Ta'geed), shared by every drive: see step 7 in
-- VehicleSim.step for what it counts.
function VehicleSim.countSpin(self: Sim, driftAngleDeg: number, speed: number, dt: number)
	local cfg = self.config
	local dDrift = driftAngleDeg - self.lastDriftDeg
	if dDrift > 180 then
		dDrift -= 360
	elseif dDrift < -180 then
		dDrift += 360
	end
	self.lastDriftDeg = driftAngleDeg
	local sideways = math.abs(driftAngleDeg) >= cfg.debug.spinSlipDeg
	if speed <= 1 then
		self.spinStraight = math.huge
	elseif sideways then
		if self.spinStraight >= cfg.debug.spinResetSeconds then
			self.spinAccumDeg = driftAngleDeg -- fresh spin: what it built so far
			self.spinCount = 0
		end
		self.spinStraight = 0
	else
		self.spinStraight += dt
	end
	if self.spinStraight < cfg.debug.spinResetSeconds then
		if sideways or self.spinStraight > 0 then
			self.spinAccumDeg += dDrift
		end
		if math.abs(self.spinAccumDeg) >= 360 then
			self.spinAccumDeg -= math.sign(self.spinAccumDeg) * 360
			self.spinCount += 1
		end
	else
		self.spinAccumDeg = 0
		self.spinCount = 0
	end
end
-- The physical drive (Physical.luau): the car on Roblox's own wheels,
-- joints and friction. This only makes the wheels, hands the frame to
-- them, and fills the state; `lift` is step 1's gravity correction.
function VehicleSim.physicalStep(self: Sim, input: InputState, dt: number, lift: Vector3): VehicleState
	local cfg = self.config
	local mps = cfg.units.metersPerStud
	local chassis = self.chassis
	local phys: Physical.State = self.physical or Physical.new(self.model, chassis, self.wheels :: any, cfg)
	self.physical = phys
	local out = Physical.step(phys, cfg, chassis, self.rayParams, input, dt)
	local force = lift + out.dragN
	self.vectorForce.Force = if isFinite(force) then Units.forceNToSim(force, mps) else Vector3.zero
	self.torque.Torque = if isFinite(out.torqueNm) then Units.torqueNmToSim(out.torqueNm, mps) else Vector3.zero

	local cf = chassis.CFrame
	local vel = chassis.AssemblyLinearVelocity * mps
	local speed = vel.Magnitude
	local driftAngleDeg = if speed > 1 then math.deg(math.atan2(vel:Dot(cf.RightVector), vel:Dot(cf.LookVector))) else 0
	self:countSpin(driftAngleDeg, speed, dt)
	-- Nothing of the other drives' slides carries over a switch back.
	self.lastFlatVel = Vector3.new(vel.X, 0, vel.Z)
	self.pathRateDeg = 0

	local st = self.lastState
	st.speedMps = speed
	st.speedKmh = Units.mpsToKmh(speed)
	st.gear = out.gear
	st.rpm = out.rpm
	st.throttle = input.throttle
	st.brake = input.brake
	st.steer = input.steer
	st.steerDeg = out.steerDeg
	st.steerLock = 1
	st.lean = input.lean
	st.driftAngleDeg = driftAngleDeg
	st.yawRateDegPerSec = -math.deg(chassis.AssemblyAngularVelocity:Dot(cf.UpVector))
	st.spinCount = self.spinCount
	st.spinProgressDeg = math.abs(self.spinAccumDeg)
	st.twoWheelMode = "idle"
	st.rollDeg = math.deg(math.asin(math.clamp(-cf.RightVector.Y, -1, 1)))
	st.rollMarginDeg = 0
	st.handbrake = input.handbrake
	st.driftAssist = 0
	return st
end

-- The driver got out, or the sim is dropped: the physical drive's wheels go.
function VehicleSim.destroy(self: Sim)
	local phys = self.physical
	if phys then
		Physical.destroy(phys)
		self.physical = nil
	end
end

function VehicleSim.step(self: Sim, input: InputState, dt: number): VehicleState
	local cfg = self.config
	local mps = cfg.units.metersPerStud
	local chassis = self.chassis
	local cf = chassis.CFrame
	local up, forward, right = cf.UpVector, cf.LookVector, cf.RightVector
	local comM = chassis.AssemblyCenterOfMass * mps
	local vel = chassis.AssemblyLinearVelocity * mps -- m/s
	local angVel = chassis.AssemblyAngularVelocity -- rad/s
	local mass = chassis.AssemblyMass -- kg by convention (plus the seated character)
	local g = cfg.units.gravity
	local speed = vel.Magnitude

	-- A reset (the R key, the bay respawn, a fall catch) moves the car and
	-- zeroes its velocity, but the slip model's wheels would keep spinning
	-- at their old speed and drive the car off the spot. A jump far bigger
	-- than the car could have travelled this step is a reset: stop them.
	local position = chassis.Position
	local lastPosition = self.lastPosition
	self.lastPosition = position
	if lastPosition and dt > 0 then
		local moved = (position - lastPosition).Magnitude
		local couldMove = (chassis.AssemblyLinearVelocity.Magnitude + 60) * dt * 3 + 5
		if moved > couldMove then
			for _, w in self.wheels do
				w.omega = 0
			end
			-- ...and nothing of a feather or a kick carries into the next run.
			DriftControl.reset(self.driftControl)
		end
	end

	local totalForce = Vector3.zero -- N, world
	local totalTorque = Vector3.zero -- Nm, world, about the centre of mass

	local function applyAt(force: Vector3, pointM: Vector3)
		totalForce += force
		totalTorque += (pointM - comM):Cross(force)
	end

	-- 1. Gravity correction. workspace.Gravity is 196.2 studs/s²; the car
	--    should fall at cfg.units.gravity. Push up by the difference so every
	--    load, roll and tip number downstream is honest. See DESIGN.md.
	totalForce += Vector3.new(0, mass * (workspace.Gravity * mps - g), 0)

	-- The physical drive takes the frame from here: Roblox's wheels and
	-- friction in place of everything below (Physical.luau).
	if cfg.physical.enabled then
		return self:physicalStep(input, dt, totalForce)
	elseif self.physical then
		self:destroy()
	end

	-- 2. Steering with rate limits and drift assist.
	-- Assist is off while on two wheels: it would read the sideways creep as
	-- a slide and steer into it, which turns the car toward the grounded side
	-- and brings it down on its own. Balance is the lean axis; the steer the
	-- player holds up there is theirs, for correcting yaw.
	local twoWheelActive = TwoWheel.isActive(self.twoWheel)
	-- The arcade drive (Arcade.luau) replaces the tyres and every drift
	-- assist. On two wheels, and while a lift or a landing is going on, the
	-- tyre model drives: the natl's balance lives in the tyres' patch forces.
	local arcadeCfg = cfg.arcade
	local arcadeOn = arcadeCfg ~= nil and arcadeCfg.enabled and self.twoWheel.mode == "idle"
	local assistGain = if twoWheelActive then 0 else cfg.steering.driftAssist
	local vLongBody = vel:Dot(forward)
	local vLatBody = vel:Dot(right)
	local driftAngleDeg = if speed > 1 then math.deg(math.atan2(vLatBody, vLongBody)) else 0
	-- Assist uses |vLong| so reversing does not read as a 180° drift.
	local assistAngleDeg = if speed > 1 then math.deg(math.atan2(vLatBody, math.abs(vLongBody))) else 0
	-- Past the fade the assist lets a spin be a spin instead of steering
	-- against it: a driver holding the lever through a Ta'geed wants to come
	-- round. Hands off, with no lever, is the opposite request, so the
	-- hands-off assist does not fade: lift and straighten always means
	-- "bring it back", whatever the angle.
	-- Throttle is the second permission for the throw, once the car is
	-- already sideways: gas past throwThrottleHold with the drift past
	-- throwThrottleHoldFromDeg keeps the controller alive with the lever
	-- out, so a slide started on the lever is held on the gas, with full
	-- rear grip and no lever drag. Throttle alone never starts one. Once
	-- on, it stays on through the straight moment of a transition: it
	-- only drops when the car has been under the gate for
	-- throwThrottleHoldGraceSeconds with the wheel centred, or the gas is
	-- lifted. Without that a flick on the gas died at zero.
	-- The lever arms it too, so handing a slide from the lever to the gas
	-- never falls through the angle gate: a tap that settled at 19
	-- degrees straightened the moment the lever came out. Once on it
	-- keeps down to throwThrottleHoldKeepDeg, a lower bar than starting.
	-- That logic is DriftControl's now, with what the drift styles add: a
	-- short lift (a feather) keeps the hold and the gas back kicks, a
	-- style's decay and angle band, the lift throw and power-over.
	local dc = DriftControl.step(self.driftControl, cfg.drift, cfg.steering, {
		throttle = input.throttle,
		steer = input.steer,
		driftAngleDeg = driftAngleDeg,
		speedKmh = Units.mpsToKmh(speed),
		lever = self.handbrakeLevel,
		leverNow = input.handbrake,
		twoWheel = twoWheelActive,
		brake = input.brake,
	}, dt)
	local throttleHold = dc.gasHold
	-- Hands off the wheel, whatever the lever and the gas are doing, and
	-- the assist aligns the fronts with the velocity. Under a hold that is
	-- not a request to straighten (the controller holds the angle); it is
	-- what stops the fronts scrubbing 27 degrees off the path, which was
	-- most of the speed a held slide bled.
	local handsOff = not twoWheelActive and math.abs(input.steer) < cfg.steering.driftAssistHandsOffBelow
	if handsOff then
		assistGain = math.max(assistGain, cfg.steering.driftAssistHandsOff)
	else
		local a = math.abs(assistAngleDeg)
		local fade = 1 - math.clamp(
			(a - cfg.steering.driftAssistFadeStartDeg)
				/ math.max(cfg.steering.driftAssistFadeEndDeg - cfg.steering.driftAssistFadeStartDeg, 1),
			0,
			1
		)
		assistGain *= fade
	end
	-- Speed-sensitive lock, lifted again when the input is a correction or a
	-- deliberate throw (the handbrake). A throw keeps its relief for a tail
	-- after the lever is let go, so a 360 started with the handbrake does not
	-- lose its lock halfway round.
	-- A flick is the other deliberate throw: a hard steer one way followed
	-- quickly by a hard steer the other, the pendulum turn. A held turn never
	-- trips it, however fast the key was pressed, so the taper that keeps the
	-- car planted on a steady bend stays in force; only the reversal is read
	-- as "I want the tail out".
	local throwNow = math.max(self.handbrakeLevel, if throttleHold then 1 else 0, dc.throw)
	local fl = cfg.steering
	self.flickAge += dt
	local steerMag = math.abs(input.steer)
	if steerMag >= fl.flickFromLock then
		local sign = if input.steer > 0 then 1 else -1
		if self.flickSign ~= 0 and sign ~= self.flickSign and self.flickAge <= fl.flickWindowSeconds and fl.flickRelief > 0 then
			throwNow = math.max(throwNow, fl.flickRelief)
			-- The reversal also unloads the rear for a moment. The steering
			-- relief alone does not break a rear that out-grips the front;
			-- this is the weight transfer a real pendulum turn gets for free.
			self.flickTimer = fl.flickGripSeconds
		end
		-- The age counts from the last moment the wheel was hard over in
		-- that direction, not from when it first went there. It used to
		-- reset only on a change of direction, so after any hard right (a
		-- lane change, a 360) a later right-left flick found a stale age and
		-- never tripped: measured as a flick that rotated 4 degrees instead
		-- of 76 whenever the previous hard steer had been the same way.
		self.flickSign = sign
		self.flickAge = 0
	end
	if throwNow > 0 then
		self.throwTail = 1
	elseif self.throwTail > 0 then
		self.throwTail = math.max(0, self.throwTail - dt / math.max(cfg.steering.throwReliefTailSeconds, 1e-3))
	end
	local throwing = math.max(throwNow, self.throwTail)
	self.flickTimer = math.max(0, self.flickTimer - dt)
	local flickCut = if self.flickTimer > 0 then cfg.steering.flickRearGripMultiplier else 1
	-- Tail first (steering.tailFirst), in a forward gear. Past side-on the
	-- assist's angle (read from the nearer end, so that reversing is not a
	-- 180 degree slide) would steer the front wheels back toward straight
	-- and leave them rolling backwards against the engine. With this on it
	-- stays at the lock on the side the car is moving to, the wheels still
	-- rolling forwards and the engine pulling the nose round, until the
	-- car is truly tail first: there the line a let-go wheel trails along
	-- is the other way round (150 degrees of slide is 30 the other side),
	-- so the angle is taken that way, and the drive is let go below (step
	-- 4) until the rear tyres have brought the car back. With an arrow held
	-- that starts sooner (the Held pair): the drive lets go just past
	-- side-on and the car rides there. Each starts past its From angle and
	-- ends under its To: switching at one angle, a car sat on it with the
	-- rule going on and off.
	local trailAngleDeg = assistAngleDeg
	local tailFirst = false
	if cfg.steering.tailFirst and self.drivetrain.gear >= 1 and Units.mpsToKmh(speed) > cfg.steering.tailFirstMinKmh then
		local st = cfg.steering
		local held = math.abs(input.steer) >= st.driftAssistHandsOffBelow
		local from = if held then st.tailFirstHeldFromDeg else st.tailFirstFromDeg
		local to = if held then st.tailFirstHeldToDeg else st.tailFirstToDeg
		tailFirst = math.abs(driftAngleDeg) > (if self.tailFirst then to else from)
		if tailFirst then
			trailAngleDeg = -assistAngleDeg
			-- Let go, the wheels trail all the way: at the hands-off share
			-- (0.65) they kept 4 degrees of bite, enough to hold the car
			-- running backwards 12 degrees off tail first after an
			-- arrow-and-handbrake spin, 150 down to 108 km/h and still there.
			if handsOff then
				assistGain = math.max(assistGain, 1)
			end
		elseif vLongBody < 0 then
			trailAngleDeg = if assistAngleDeg < 0 then -90 else 90
		end
	end
	self.tailFirst = tailFirst
	local lockFactor = Steering.lockFactor(cfg.steering, Units.mpsToKmh(speed), input.steer, trailAngleDeg, throwing)
	-- On two wheels the lock is scaled, and scaled again for a turn away
	-- from the low side, which is the one that flips the car.
	local steerScale = 1
	if twoWheelActive then
		steerScale = cfg.twoWheel.steerScale
		if input.steer * self.twoWheel.side < 0 then
			steerScale *= cfg.twoWheel.steerAwayScale
		end
	end
	local steerTarget = input.steer * cfg.steering.maxSteerDeg * lockFactor * steerScale
	local returning = math.abs(steerTarget) < math.abs(self.steerDeg) or steerTarget * self.steerDeg < 0
	local rate = if returning then cfg.steering.steerReturnDegPerSec else cfg.steering.steerSpeedDegPerSec
	self.steerDeg += math.clamp(steerTarget - self.steerDeg, -rate * dt, rate * dt)
	-- Drift angle + means velocity is right of heading (tail out left), so
	-- counter-steer is to the right: add a fraction of it. The assist is
	-- clamped to the full lock, not the tapered one, for the same reason the
	-- taper lifts for a correction.
	-- The assist's steer follows what it asks for at
	-- driftAssistSlewDegPerSec (0: at once): a wheel let go takes a moment
	-- to swing round to the way the car is moving, and through a spin it
	-- goes over from one lock to the other.
	local assistWant = assistGain * trailAngleDeg
	local assistSlew = cfg.steering.driftAssistSlewDegPerSec
	if assistSlew > 0 then
		self.assistDeg += math.clamp(assistWant - self.assistDeg, -assistSlew * dt, assistSlew * dt)
	else
		self.assistDeg = assistWant
	end
	local effectiveSteerDeg = math.clamp(
		self.steerDeg + self.assistDeg,
		-cfg.steering.maxSteerDeg,
		cfg.steering.maxSteerDeg
	)

	-- 3. Raycasts and suspension.
	local rayLenM = Suspension.rayLengthM(cfg.suspension, cfg.body.wheelRadius)
	local contacts: { Contact } = {}
	local groundedLeft, groundedRight = 0, 0
	local groundLocalYSum, groundCount = 0, 0
	for _, wheel in self.wheels do
		local hpStuds = wheel.attachment.WorldPosition
		local hit = workspace:Raycast(hpStuds, -up * (rayLenM / mps), self.rayParams)
		local hitDistM = if hit then hit.Distance * mps else nil
		-- Two-wheel: the loaded side carries double weight; stiffen it.
		local stiffnessMult = 1
		if twoWheelActive and ((self.twoWheel.side > 0) == (not wheel.left)) then
			stiffnessMult = cfg.twoWheel.suspensionBias
		end
		-- Just after a two-wheel landing the dampers run soft, so the drop
		-- rocks the car on its springs (measured with full damping: 1 degree
		-- past level and dead in 0.3 s).
		-- It firms back up across the window rather than snapping at the end.
		local soft = self.twoWheel.touchdown / math.max(cfg.twoWheel.touchdownSeconds, 1e-3)
		local dampingMult = 1 - (1 - cfg.twoWheel.touchdownDampingScale) * soft
		local susp = Suspension.step(wheel.compression, hitDistM, cfg.suspension, cfg.body.wheelRadius, stiffnessMult, dt, dampingMult)
		wheel.compression = susp.compression
		local hpM = hpStuds * mps
		local contactM = if hit then hit.Position * mps else hpM - up * rayLenM
		local normal = if hit then hit.Normal else up
		if susp.grounded and susp.force > 0 then
			if wheel.left then
				groundedLeft += 1
			else
				groundedRight += 1
			end
			-- Body-frame contact height, for the two-wheel pendulum geometry.
			groundLocalYSum += cf:PointToObjectSpace(hit.Position).Y * mps
			groundCount += 1
		end
		local steerDeg = if wheel.front then effectiveSteerDeg else 0
		-- Positive steer = right = clockwise from above = negative rotation about up.
		local headingRaw = CFrame.fromAxisAngle(up, -math.rad(steerDeg)) * forward
		local heading = (headingRaw - normal * headingRaw:Dot(normal)).Unit
		local wRight = heading:Cross(normal) -- forward x up = right
		local vContact = vel + angVel:Cross(contactM - comM)
		table.insert(contacts, {
			wheel = wheel,
			hitDistM = hitDistM,
			susp = susp,
			hpM = hpM,
			contactM = contactM,
			normal = normal,
			heading = heading,
			right = wRight,
			vLong = vContact:Dot(heading),
			vLat = vContact:Dot(wRight),
			steerDeg = steerDeg,
		})
	end

	-- Anti-roll bars: only act when both wheels of an axle carry load.
	local function antiRoll(leftIdx: number, rightIdx: number, k: number)
		local l, r = contacts[leftIdx], contacts[rightIdx]
		if l.susp.force > 0 and r.susp.force > 0 then
			local d = Suspension.antiRoll(k, l.susp.compression, r.susp.compression)
			l.susp.force = math.max(l.susp.force + d, 0)
			r.susp.force = math.max(r.susp.force - d, 0)
		end
	end
	antiRoll(1, 2, cfg.suspension.antiRollFront)
	antiRoll(3, 4, cfg.suspension.antiRollRear)

	-- Handbrake level: on instantly, off over releaseSeconds so the rear's
	-- grip returns progressively rather than snapping the car straight.
	if input.handbrake then
		self.handbrakeLevel = 1
	elseif self.handbrakeLevel > 0 then
		self.handbrakeLevel = math.max(0, self.handbrakeLevel - dt / math.max(cfg.handbrake.releaseSeconds, 1e-3))
	end
	local hbLevel = self.handbrakeLevel
	-- The rear tyres' grip against speed (tires.rearSpeedGrip; empty: 1).
	local rearSpeedGrip = if #cfg.tires.rearSpeedGrip > 0 then Curve.lookup(cfg.tires.rearSpeedGrip, Units.mpsToKmh(speed)) else 1

	-- 4. Drivetrain from the driven wheels' speed and last step's spin
	-- state. With the slip model the engine turns with their own spin.
	local slipCfg = cfg.tires.slipModel
	local slipModel = slipCfg ~= nil and slipCfg.enabled
	-- Which axles drive and how much (drivetrain.layout): rear drive is
	-- (0, 1), the same path every car took before layouts.
	local frontShare, rearShare = Drivetrain.axleShares(cfg.drivetrain)
	-- Road speed and spin of the driven wheels, weighted by share: the
	-- gearbox goes by the first, the engine turns with the second.
	local drivenWheelSpeed = frontShare * (contacts[1].vLong + contacts[2].vLong) / 2
		+ rearShare * (contacts[3].vLong + contacts[4].vLong) / 2
	local drivenSpinning = (frontShare > 0 and (self.wheels[1].state.saturated or self.wheels[2].state.saturated))
		or (rearShare > 0 and (self.wheels[3].state.saturated or self.wheels[4].state.saturated))
	local drivenSpinSpeed: number? = if slipModel
		then (frontShare * (self.wheels[1].omega + self.wheels[2].omega) / 2 + rearShare * (self.wheels[3].omega + self.wheels[4].omega) / 2)
			* cfg.body.wheelRadius
		else nil
	-- Traction control only while the car is pointing where it is going,
	-- and never on two wheels: the airborne rear reads as spinning, and
	-- cutting the throttle there takes away the yaw that holds a natl up.
	-- Power-over styles (drift.powerOverSteer) also take it away with the
	-- wheel turned hard, so the throttle can break the driven wheels loose.
	local tractionAllowed = math.abs(driftAngleDeg) < cfg.drivetrain.tractionControlMaxDriftDeg
		and self.handbrakeLevel <= 0
		and not twoWheelActive
		and not dc.tractionAside
	-- Launch control, slip model only. The wheels are real now, so rather
	-- than wait for a spin and cut the throttle back (the loop never goes
	-- under its 0.7 floor, and full launch torque is about twice what the
	-- rears can take), the throttle is capped at the torque the driven
	-- tyres can put down right now: their load, grip, load sensitivity and
	-- drive grip at the peak slip, through this gear. The wheels sit just
	-- under the peak instead of spinning past it onto the sliding floor.
	-- The drive also has to spin the wheels and the engine up with the car
	-- (Drivetrain.launchCap): in first gear the crank's inertia through the
	-- gearing is ten times a wheel's, and leaving it out capped the launch
	-- 18% short.
	-- The launch grip (Drivetrain.launchGrip): the driven tyres' drive grip
	-- off the line, pointing straight. Never in a slide, under the lever or
	-- on two wheels (tractionAllowed), so no drift number moves.
	local launchGrip = Drivetrain.launchGrip(cfg.drivetrain, Units.mpsToKmh(speed), tractionAllowed)
	-- Tail first the drive is let go: driven wheels pointing back up the
	-- road pull the nose the wrong way (steering.tailFirst).
	local throttle = if tailFirst then 0 else input.throttle
	if not arcadeOn and slipModel and tractionAllowed and self.drivetrain.gear >= 1 and Units.mpsToKmh(speed) < cfg.drivetrain.tractionControlBelowKmh then
		local sc = slipCfg :: Wheel.SlipConfig
		local staticLoad = mass * g / 4
		-- What one wheel of the axle (contacts first and first + 1) can put
		-- down: the lesser of the two.
		local function axleCap(first: number, tyre: Tire.AxleConfig): number
			local cap = math.huge
			for i = first, first + 1 do
				local load = contacts[i].susp.force
				cap = math.min(cap, load * tyre.grip * Wheel.loadFactor(sc, load, staticLoad) * (tyre.longitudinalGrip or 1) * launchGrip)
			end
			return cap
		end
		local axles: { Drivetrain.LaunchAxle } = {
			{ cap = axleCap(1, cfg.tires.front), share = frontShare },
			{ cap = axleCap(3, cfg.tires.rear), share = rearShare },
		}
		local overall = cfg.drivetrain.gearRatios[self.drivetrain.gear] * cfg.drivetrain.finalDrive
		local crankCap = Drivetrain.launchCap({
			axles = axles,
			use = sc.launchGripUse,
			mass = mass,
			wheelInertia = sc.wheelInertia,
			engineInertia = sc.engineInertia,
			overall = overall,
			efficiency = cfg.drivetrain.drivelineEfficiency,
			radius = cfg.body.wheelRadius,
		})
		local curveTorque = Drivetrain.torqueAt(cfg.drivetrain, self.drivetrain.rpm)
		if curveTorque > 0 then
			throttle = math.min(throttle, crankCap / curveTorque)
		end
	end
	-- The gearbox's idea of a slide. It holds for slideShiftHoldSeconds after
	-- the angle drops, because a transition swings the angle through zero
	-- and the box hunted 3>4>3>2 in a chain.
	if math.abs(driftAngleDeg) >= cfg.drivetrain.slideShiftFromDeg and Units.mpsToKmh(speed) >= cfg.drivetrain.slideShiftMinKmh then
		self.slideHold = cfg.drivetrain.slideShiftHoldSeconds
	else
		self.slideHold = math.max(0, self.slideHold - dt)
	end
	local drive = Drivetrain.step(
		self.drivetrain,
		cfg.drivetrain,
		cfg.body.wheelRadius,
		dt,
		throttle,
		input.brake * dc.brakeScale, -- a pivot's light foot (DriftControl)
		drivenWheelSpeed,
		drivenSpinning,
		tractionAllowed,
		drivenSpinSpeed,
		self.slideHold > 0
	)

	-- Rim dig-in: on two wheels past rimGripStartDeg the tires are on their
	-- sidewalls and rims, which bite harder than tread. Without this the base
	-- slides out at atan(grip) and the car can never reach the static tip
	-- angle, so "ignore it and it falls" would be impossible on flat asphalt.
	local rollNow = math.deg(math.asin(math.clamp(-right.Y, -1, 1)))
	local rimGrip = 1
	if twoWheelActive or self.twoWheel.mode == "tipped" then
		local t = math.clamp((math.abs(rollNow) - cfg.twoWheel.rimGripStartDeg) / 10, 0, 1)
		rimGrip = 1 + cfg.twoWheel.rimGripBoost * t
	end
	-- tires.twoWheelGrip: the tyres' grip from the lift to the landing,
	-- where tires.forceHeight is off (the two go together).
	if twoWheelActive or self.twoWheel.mode ~= "idle" then
		rimGrip *= cfg.tires.twoWheelGrip
	end

	-- 5. Tire forces at the contact patches, suspension forces at the hardpoints.
	-- Along the way, how hard the tyres' lateral forces drag against the
	-- velocity (scrub) and what all tyre forces do along it (net), for the
	-- slide momentum relief after the loop.
	local vHat = if speed > 1 then vel.Unit else Vector3.zero
	local scrubAlong, tireAlong = 0, 0
	local arcadeOut: Arcade.Output? = nil
	if arcadeOn then
		arcadeOut = self:arcadeForces(arcadeCfg, input, contacts, drive, groundCount, dt, applyAt, function(t: Vector3)
			totalTorque += t
		end)
		-- The engine's own idea of a slide, for the gearbox.
		if (arcadeOut :: Arcade.Output).drifting then
			self.slideHold = cfg.drivetrain.slideShiftHoldSeconds
		end
	end
	local tyreContacts: { Contact } = if arcadeOn then {} else contacts
	for _, c in tyreContacts do
		local w = c.wheel
		local brakeFade = math.clamp(math.abs(c.vLong) / cfg.drivetrain.brakeFadeMps, 0, 1)
		local brakeDir = -math.sign(c.vLong)
		-- This wheel's share of the drive and of the engine braking (its
		-- axle's, drivetrain.layout), and its diff's split of that.
		local share = if w.front then frontShare else rearShare
		local brakeN = if w.front then drive.brakePerFrontWheel else drive.brakePerRearWheel
		local diffShare = 1
		if share > 0 then
			-- Differential: an open diff can only push this wheel as hard as
			-- the other wheel on its axle can react, so drive here scales
			-- with that wheel's load. The axle's lock blends toward a welded
			-- split.
			local axleLock = if w.front then cfg.drivetrain.frontDiffLock else cfg.drivetrain.diffLock
			local other = contacts[if w.front then (if w.left then 2 else 1) else (if w.left then 4 else 3)]
			local ratio = if c.susp.force > 1e-3 then math.clamp(other.susp.force / c.susp.force, 0, 1) else 1
			diffShare = axleLock + (1 - axleLock) * ratio
		end
		-- The kick's surge (DriftControl) on whichever wheels drive.
		local fxDemand = drive.drivePerRearWheel * share * diffShare * dc.driveScale
			+ brakeDir * (brakeN + drive.engineBrakePerRearWheel * share) * brakeFade
		local gripMult = rimGrip
		if not w.front then
			gripMult *= flickCut * dc.rearGrip * rearSpeedGrip
			if hbLevel > 0 then
				-- Handbrake cuts rear grip and drags the rear wheels; it must not stop the car.
				gripMult *= 1 + (cfg.handbrake.rearGripMultiplier - 1) * hbLevel
				fxDemand += brakeDir * cfg.handbrake.brakeForce / 2 * brakeFade * hbLevel
			end
		end
		local axle = if w.front then cfg.tires.front else cfg.tires.rear
		local out: Tire.Output
		if slipModel then
			-- The wheel spins. Drive, brakes, engine braking and the lever are
			-- torques on it; the tyre force follows from how its spin and the
			-- patch's sideways motion compare with the road. The legacy
			-- handbrake grip cut is replaced by locking the wheel, and any
			-- that is left is handbrakeGripCut.
			local sc = slipCfg :: Wheel.SlipConfig
			local r = cfg.body.wheelRadius
			local driveTorque = 0
			local brakeTorque = (brakeN + drive.engineBrakePerRearWheel * share) * r
			local inertia = sc.wheelInertia
			local wheelGrip = rimGrip
			if share > 0 then
				driveTorque = drive.drivePerRearWheel * share * diffShare * dc.driveScale * r
				local gearRatio = if drive.gear == -1 then cfg.drivetrain.reverseRatio else cfg.drivetrain.gearRatios[drive.gear]
				local overall = gearRatio * cfg.drivetrain.finalDrive
				-- The crank's inertia, reflected through the gearing, shared
				-- between the driven axles as the torque is.
				inertia += 0.5 * sc.engineInertia * overall * overall * share
			end
			if not w.front then
				brakeTorque += sc.handbrakeTorque * hbLevel
				if self.flickTimer > 0 then
					wheelGrip *= sc.flickRearGripMultiplier
				end
				-- A lift or power throw lightens the rear like a flick (DriftControl).
				wheelGrip *= dc.rearGrip * rearSpeedGrip
				if hbLevel > 0 then
					wheelGrip *= 1 + (sc.handbrakeGripCut - 1) * hbLevel
				end
			end
			local staticLoad = mass * g / 4
			local fMax = c.susp.force * axle.grip * wheelGrip * Wheel.loadFactor(sc, c.susp.force, staticLoad)
			local res = Wheel.step(sc, axle, w.omega, c.vLong, c.vLat, r, fMax, inertia, driveTorque, brakeTorque, dt, if share > 0 then launchGrip else nil)
			w.omega = res.omega
			local fade = math.clamp(math.sqrt(c.vLong * c.vLong + c.vLat * c.vLat) / cfg.tires.speedFadeMps, 0, 1)
			out = {
				fx = res.fx,
				fy = res.fy * fade,
				slipAngleDeg = res.slipAngleDeg,
				-- Spinning or locked: past half again the peak slip ratio.
				saturated = math.abs(res.slipRatio) > sc.peakSlipRatio * 1.5,
			}
			fxDemand = if res.slipRatio < 0 then -1 else 1 -- only its sign is read below, for "locked"
		else
			out = Tire.compute(c.vLong, c.vLat, c.susp.force, axle, gripMult, fxDemand, cfg.tires.speedFadeMps)
		end

		-- Tire force acts at ground level: lateral force x CoM height is the
		-- roll moment that loads the outside springs in a slide.
		local tireForce = c.heading * out.fx + c.right * out.fy
		-- tires.forceHeight: the tyre's force acts this share of the way up
		-- from the road to the centre of mass, so that much less of it
		-- leans the body. Not on two wheels, whose balance is in where the
		-- patch forces act.
		local forcePoint = c.contactM
		if cfg.tires.forceHeight > 0 and not twoWheelActive and self.twoWheel.mode == "idle" then
			forcePoint += up * ((comM - c.contactM):Dot(up) * cfg.tires.forceHeight)
		end
		applyAt(tireForce, forcePoint)
		scrubAlong += math.min(0, (c.right * out.fy):Dot(vHat))
		tireAlong += tireForce:Dot(vHat)
		-- Spring force acts along body up at the hardpoint.
		applyAt(up * c.susp.force, c.hpM)

		local ws = w.state
		ws.grounded = c.susp.grounded
		ws.compression = c.susp.compression
		ws.load = c.susp.force
		ws.slipAngleDeg = out.slipAngleDeg
		ws.saturated = out.saturated
		ws.locked = out.saturated and fxDemand * c.vLong < 0
		ws.steerDeg = c.steerDeg
		ws.fx = out.fx
		ws.fy = out.fy

		-- Hub: sit at the ray hit (or full droop), steer, and roll. The body's
		-- wheel meshes are welded to it.
		-- Forward rolling is a negative rotation about the lateral (+X) axis.
		-- A driven wheel that has broken loose winds up toward the speed the
		-- engine is turning it; a locked wheel stops. The physics does not
		-- integrate wheel spin, so this is the one place it is shown.
		local groundOmega = c.vLong / cfg.body.wheelRadius
		local targetOmega = groundOmega
		if ws.locked then
			targetOmega = 0
		elseif out.saturated and share > 0 then
			local ratio = if drive.gear == -1 then -cfg.drivetrain.reverseRatio else cfg.drivetrain.gearRatios[drive.gear]
			local engineOmega = drive.rpm / (60 / (2 * math.pi)) / (ratio * cfg.drivetrain.finalDrive)
			targetOmega = if math.abs(engineOmega) > math.abs(groundOmega) then engineOmega else groundOmega
		end
		local spinUp = 1 - math.exp(-cfg.effects.wheelSpinUpRate * dt)
		ws.visualOmega += (targetOmega - ws.visualOmega) * spinUp
		if slipModel then
			-- The wheel's own spin is the real thing to show.
			ws.visualOmega = w.omega
		end
		w.spinAngle -= ws.visualOmega * dt
		-- Travel is the suspension's own compression, so the wheel moves in
		-- the arch exactly as the spring does: full droop in the air, never
		-- past full bump (the bump stop takes the rest, and the arches are
		-- cut for travel). WheelVisuals does the same for cars this client
		-- does not simulate.
		local dropM = cfg.suspension.restLength - c.susp.compression
		w.weld.C0 = CFrame.new(w.attachment.Position - Vector3.new(0, dropM / mps, 0))
			* CFrame.Angles(0, -math.rad(c.steerDeg), 0)
			* CFrame.Angles(w.spinAngle, 0, 0)
	end

	-- 5b. Slide momentum: hand back part of the scrub while sideways, at the
	-- centre of mass so no yaw moment changes. Capped so the tyres alone
	-- never push the car along faster: a slide can hold its speed on the
	-- gas, it cannot gain it. See Tire.scrubRelief.
	if not arcadeOn and speed > 1 and scrubAlong < 0 and not twoWheelActive then
		-- A style may carry more or less speed sideways
		-- (drift.slideReliefScale); the lever's relief is its own.
		local momentum = table.clone(cfg.tires.slideMomentum)
		if slipModel then
			local sc = slipCfg :: Wheel.SlipConfig
			momentum.slideRelief = sc.slideRelief
			momentum.leverRelief = sc.leverRelief
		end
		momentum.slideRelief *= cfg.drift.slideReliefScale
		local relief = Tire.scrubRelief(momentum, driftAngleDeg, Units.mpsToKmh(speed), hbLevel)
		local give = math.min(-scrubAlong * relief, math.max(0, -tireAlong))
		if give > 0 then
			totalForce += vHat * give
		end
	end

	-- 5c. The line (Line.luau): while a slide is held, a sideways push at
	-- the centre of mass takes the held slide's own curve out and aims it
	-- with the wheel, so it slides down the highway instead of round a
	-- circle. Square to the velocity and at the centre of mass: no work, no
	-- yaw moment. It stays on through the throw's tail, so the catch after
	-- a 360 or a lift runs straight on too: a lever 360's path held at 0
	-- degrees all the way round and then turned 7 to 15 in the wobble after
	-- the lever was let go (Play, 2026-10-05).
	if not arcadeOn and speed > 1 and not twoWheelActive and (throwing > 0 or cfg.line.always) then
		local flat = Vector3.new(vel.X, 0, vel.Z)
		if flat.Magnitude > 1 then
			local side = flat.Unit:Cross(Vector3.yAxis) -- right of the velocity
			local a = Line.accel(cfg.line, {
				held = true,
				lever = hbLevel > 0,
				steer = input.steer,
				driftAngleDeg = driftAngleDeg,
				speedKmh = Units.mpsToKmh(speed),
				tyreLatAccel = totalForce:Dot(side) / mass,
				gravity = g,
				grounded = groundCount / 4,
			})
			totalForce += side * (a * mass)
		end
	end

	-- 6. Aero drag and rolling resistance at the centre of mass.
	if speed > 0.1 then
		local body = cfg.body
		local dragN = 0.5 * body.airDensity * body.dragCoefficient * body.frontalArea * speed * speed
		local rollN = body.rollingResistance * mass * g * math.clamp(speed, 0, 1) * (groundCount / 4)
		totalForce -= vel.Unit * (dragN + rollN)
	end

	-- 7. Two-wheel roll torque about the forward axis.
	local rollDeg = rollNow -- + = right side lower
	local rollRate = math.deg(angVel:Dot(forward)) -- same sign convention
	-- Pendulum geometry in the body frame: the centre of mass sits comHeightM
	-- above the contact line along body up and halfTrackM to the side of it.
	-- Measured in the body frame so the numbers stay constant as the car rolls.
	local comLocal = cf:PointToObjectSpace(chassis.AssemblyCenterOfMass) * mps
	if groundCount > 0 then
		self.comHeightM = comLocal.Y - groundLocalYSum / groundCount
	end
	local body = {
		massKg = mass,
		gravity = g,
		comHeightM = self.comHeightM,
		halfTrackM = cfg.body.trackWidth / 2 - self.twoWheel.side * comLocal.X,
	}
	local rollTorque = TwoWheel.step(
		self.twoWheel,
		cfg.twoWheel,
		body,
		input.twoWheel,
		input.leanLeft,
		input.leanRight,
		rollDeg,
		rollRate,
		groundedLeft,
		groundedRight,
		dt,
		Units.mpsToKmh(speed)
	)
	totalTorque += forward * rollTorque
	-- Yaw. + = turning right (clockwise from above), which is a negative
	-- rotation about body up.
	local yawRateDeg = -math.deg(angVel:Dot(up))
	-- The rate the path itself is turning, same sign, filtered. The drift
	-- angle only changes when the car yaws faster or slower than its
	-- velocity turns, so this is what the throw controller holds against.
	local flatVel = Vector3.new(vel.X, 0, vel.Z)
	local lastFlat = self.lastFlatVel
	self.lastFlatVel = flatVel
	if speed > 1 and lastFlat.Magnitude > 1e-3 and dt > 0 then
		local turned = -math.deg(math.atan2(lastFlat:Cross(flatVel).Y, lastFlat:Dot(flatVel)))
		local k = 1 - math.exp(-dt / math.max(cfg.steering.throwPathFilterSeconds, 1e-3))
		self.pathRateDeg += (turned / dt - self.pathRateDeg) * k
	else
		self.pathRateDeg = 0
	end
	-- The throw controller: see Throw.luau. Everything sideways that the
	-- tyres cannot do on their own (the 360, the held slide, the catch) is in
	-- there, and it is pure so it has its own spec.
	-- The wheel's dial on a slide held without the lever or a flick: the
	-- gas hold's ceiling and its slower "into" (DriftControl's knobs).
	local gasDial = hbLevel <= 0 and self.flickTimer <= 0
	if arcadeOn then
		-- Nothing of a held throw carries into a hand-back to the tyres (a natl).
		self.throw.holdLatched = false
		self.throw.holdAngleDeg = 0
	elseif not twoWheelActive then
		totalTorque -= up * Throw.step(self.throw, cfg.steering, {
			steer = input.steer,
			permission = throwNow,
			flick = self.flickTimer > 0,
			driftAngleDeg = driftAngleDeg,
			yawRateDeg = yawRateDeg,
			pathRateDeg = self.pathRateDeg,
			speedKmh = Units.mpsToKmh(speed),
			angleRateDeg = dc.angleRateDeg,
			dt = dt,
			-- The gas hold's ceiling, never under the lever or in a flick.
			intoMaxDeg = if gasDial and cfg.drift.dialMaxDeg < 180 then cfg.drift.dialMaxDeg else nil,
			intoScale = if gasDial then cfg.drift.dialIntoScale else nil,
		})
	end
	if twoWheelActive then
		-- Steady yaw damping while lifted, the driver's micro-corrections.
		totalTorque -= up * (cfg.twoWheel.yawDamping * math.deg(angVel:Dot(up)))
	end

	-- Spin counter (Ta'geed). A 360 is one full turn of the car relative to
	-- where it is going, so it is measured on the drift angle, unwrapped,
	-- not on yaw: yaw over-counts on a curving path and under-counts the
	-- angle built before the car was properly sideways. Counting starts
	-- when the drift passes spinSlipDeg, seeded with that angle so the
	-- travel is exact from straight, and keeps going through the brief
	-- straight moment at the end of one rotation so a 720 reads as two.
	-- Straight for spinResetSeconds clears it. Display only.
	self:countSpin(driftAngleDeg, speed, dt)

	-- 8. Write the actuators. Never let a NaN into the physics engine.
	if not isFinite(totalForce) or not isFinite(totalTorque) then
		warn("[VehicleSim] non-finite force, zeroing this step")
		totalForce = Vector3.zero
		totalTorque = Vector3.zero
	end
	self.vectorForce.Force = Units.forceNToSim(totalForce, mps)
	self.torque.Torque = Units.torqueNmToSim(totalTorque, mps)

	-- 9. State for the debug panel and camera.
	local st = self.lastState
	st.speedMps = speed
	st.speedKmh = Units.mpsToKmh(speed)
	st.gear = drive.gear
	st.rpm = drive.rpm
	st.throttle = input.throttle
	st.brake = input.brake
	st.steer = input.steer
	st.steerDeg = if arcadeOut then arcadeOut.visualSteerDeg else effectiveSteerDeg
	st.steerLock = lockFactor
	st.lean = input.lean
	st.driftAngleDeg = driftAngleDeg
	st.yawRateDegPerSec = yawRateDeg -- + = turning right
	st.spinCount = self.spinCount
	st.spinProgressDeg = math.abs(self.spinAccumDeg)
	st.twoWheelMode = self.twoWheel.mode
	st.rollDeg = rollDeg
	st.rollMarginDeg = self.twoWheel.marginDeg
	st.handbrake = input.handbrake
	st.driftAssist = cfg.steering.driftAssist
	return st
end

return VehicleSim
