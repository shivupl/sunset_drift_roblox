--!strict
-- The physical drive: the car on Roblox's own physics instead of our tyre
-- maths. Each corner gets a real wheel (a primitive Cylinder) on a
-- CylindricalConstraint (it slides on the suspension axis and spins on the
-- axle) with a SpringConstraint over it, and Roblox's contact friction is
-- the tyre. The engine, the brakes and the handbrake are the wheel motors'
-- torque; the steering turns the front joints. Nothing assists or caps the
-- car: a slide is the rear tyres losing to the friction they have.
--
-- Branch drive-test, 2026-12-11. The owner: "work on some more variants
-- that use the roblox inbuilt car system but tune it for my purposes of
-- hajwala drifting dont put any limits or anything but just make it really
-- fluid realistic physcis and nice". The numbers are CarConfig.physical; the
-- variants are in ArcadeFeels.
--
-- The build follows the DevForum's constraint-car practice ("How to
-- Implement Vehicle Mechanics Using Constraints", 2025-03): primitive
-- cylinders (mesh wheels bounce at speed), the body's attachment as
-- Attachment0, wheels heavier than real ones, FrictionWeight 100 so the
-- wheel's friction decides the grip and not the road's, the handbrake as
-- the rear motors held at zero.
--
-- The wheels are made by whoever steps the sim with the drive on, which is
-- the driving client: they are local to it and are destroyed when the feel
-- changes or the driver gets out (VehicleSim.destroy). A test build: other
-- players' clients would not see the car lean on them.
local Shared = script.Parent.Parent
local Types = require(Shared.Types)
local CarConfig = require(Shared.CarConfig)
local Drivetrain = require(script.Parent.Drivetrain)

type Config = CarConfig.Config
type InputState = Types.InputState
type WheelState = Types.WheelState

local Physical = {}

-- What VehicleSim hands over for each corner (its own Wheel record).
export type SimWheel = {
	name: string,
	front: boolean,
	left: boolean,
	attachment: Attachment,
	part: BasePart,
	weld: Weld,
	spinAngle: number,
	state: WheelState,
}

type Corner = {
	sim: SimWheel,
	part: Part,
	base: CFrame, -- the joint's Attachment0 CFrame with the wheel straight
	att0: Attachment,
	joint: CylindricalConstraint,
	spring: SpringConstraint,
	lift: VectorForce,
	omega: number, -- rad/s, + = rolling forward
}

export type State = {
	folder: Folder,
	corners: { Corner },
	cfg: Config?, -- the config the parts were last set up from
	steerDeg: number,
	gear: number, -- -1 reverse, 1..n
	rpm: number,
	shiftTimer: number, -- seconds of torque cut left in a shift
	shiftHold: number, -- seconds before the box may shift again
	reverseHold: number,
}

export type Output = {
	gear: number,
	rpm: number,
	steerDeg: number,
	dragN: Vector3, -- aero drag on the body, N, world
}

local RPM_PER_RAD_S = 60 / (2 * math.pi)
local FOLDER = "PhysicalWheels"

-- A wheel's rest spot in the chassis' space, studs, from where its hub is
-- drawn now: switching the drive on mid-run puts the wheels where they look.
local function hubSpot(w: SimWheel): Vector3
	return w.weld.C0.Position
end

local function place(st: State, chassis: BasePart)
	local cf = chassis.CFrame
	for _, c in st.corners do
		local spot = cf * hubSpot(c.sim)
		c.part.CFrame = cf.Rotation + spot
		-- Rolling at the road's speed already, so nothing scrubs on arrival.
		local v = chassis:GetVelocityAtPosition(spot)
		local radius = c.part.Size.Y / 2
		c.part.AssemblyLinearVelocity = v
		c.part.AssemblyAngularVelocity = chassis.AssemblyAngularVelocity - cf.RightVector * (v:Dot(cf.LookVector) / radius)
		c.omega = v:Dot(cf.LookVector) / radius
	end
end

-- Writes everything a config decides onto the parts: called when the wheels
-- are made and again whenever the sim is handed another config (a feel
-- switched between two physical ones, a live DriftLab number).
local function configure(st: State, cfg: Config)
	st.cfg = cfg
	local pc = cfg.physical
	local mps = cfg.units.metersPerStud
	local radius = cfg.body.wheelRadius / mps
	local width = cfg.body.wheelWidth / mps
	local volume = math.pi * radius * radius * width
	local liftPerKg = workspace.Gravity - cfg.units.gravity / mps -- studs/s² Roblox pulls too hard by
	for _, c in st.corners do
		local friction = if c.sim.front then pc.frontFriction else pc.rearFriction
		c.part.Size = Vector3.new(width, radius * 2, radius * 2)
		c.part.CustomPhysicalProperties = PhysicalProperties.new(
			math.clamp(pc.wheelMassKg / volume, 0.01, 100),
			math.clamp(friction, 0, 2),
			0,
			pc.frictionWeight,
			100
		)
		c.spring.Stiffness = cfg.suspension.stiffness * pc.springScale
		c.spring.Damping = cfg.suspension.damping * pc.dampingScale
		c.spring.FreeLength = cfg.suspension.restLength / mps
		c.joint.UpperLimit = cfg.suspension.restLength / mps
		c.joint.LowerLimit = (cfg.suspension.restLength - cfg.suspension.travel) / mps
		c.lift.Force = Vector3.new(0, c.part:GetMass() * liftPerKg, 0)
	end
end

function Physical.new(model: Model, chassis: BasePart, wheels: { SimWheel }, cfg: Config): State
	local old = model:FindFirstChild(FOLDER)
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER

	-- The body's own colliders: a wheel sits inside the chassis box's corner
	-- and must not push on it.
	local colliders: { BasePart } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.CanCollide then
			table.insert(colliders, d)
		end
	end

	local corners: { Corner } = {}
	for _, w in wheels do
		local part = Instance.new("Part")
		part.Name = "Wheel" .. w.name
		part.Shape = Enum.PartType.Cylinder -- its axis is its X: the axle
		part.Transparency = 1
		part.CastShadow = false
		part.CanQuery = false
		part.CanTouch = false
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = folder

		-- The joint slides along Attachment0's X and, at InclinationAngle 90,
		-- spins about its Y: X is the chassis' down, Y its right. Steering
		-- turns this attachment about its X.
		local origin = w.attachment.Position
		local base = CFrame.fromMatrix(origin, Vector3.new(0, -1, 0), Vector3.new(1, 0, 0))
		local att0 = Instance.new("Attachment")
		att0.Name = "PhysicalJoint" .. w.name
		att0.CFrame = base
		att0.Parent = chassis
		local att1 = Instance.new("Attachment")
		att1.Parent = part

		local joint = Instance.new("CylindricalConstraint")
		joint.Attachment0 = att0
		joint.Attachment1 = att1
		joint.InclinationAngle = 90
		joint.LimitsEnabled = true
		joint.Restitution = 0
		joint.AngularActuatorType = Enum.ActuatorType.Motor
		joint.MotorMaxAngularAcceleration = math.huge
		joint.MotorMaxTorque = 0
		joint.Visible = false
		joint.Parent = part

		local spring = Instance.new("SpringConstraint")
		spring.Attachment0 = att0
		spring.Attachment1 = att1
		spring.Visible = false
		spring.Parent = part

		-- workspace.Gravity is 196.2 studs/s²; the car falls at
		-- units.gravity (VehicleSim's step 1), and so must its wheels.
		local lift = Instance.new("VectorForce")
		lift.Attachment0 = att1
		lift.ApplyAtCenterOfMass = true
		lift.RelativeTo = Enum.ActuatorRelativeTo.World
		lift.Parent = part

		for _, other in colliders do
			local nc = Instance.new("NoCollisionConstraint")
			nc.Part0 = part
			nc.Part1 = other
			nc.Parent = part
		end

		table.insert(corners, {
			sim = w,
			part = part,
			base = base,
			att0 = att0,
			joint = joint,
			spring = spring,
			lift = lift,
			omega = 0,
		})
	end

	local st: State = {
		folder = folder,
		corners = corners,
		cfg = nil,
		steerDeg = 0,
		gear = 1,
		rpm = cfg.drivetrain.idleRpm,
		shiftTimer = 0,
		shiftHold = 0,
		reverseHold = 0,
	}
	configure(st, cfg)
	place(st, chassis)
	folder.Parent = model
	return st
end

function Physical.destroy(st: State)
	for _, c in st.corners do
		c.att0:Destroy()
	end
	st.folder:Destroy()
end

-- One frame. Roblox's solver does the car between frames; this only sets
-- what the driver's hands and feet ask of the joints, and reads the wheels
-- back for the hubs, the smoke and the dash.
function Physical.step(st: State, cfg: Config, chassis: BasePart, rayParams: RaycastParams, input: InputState, dt: number): Output
	if st.cfg ~= cfg then
		configure(st, cfg)
	end
	local pc = cfg.physical
	local dtc = cfg.drivetrain
	local mps = cfg.units.metersPerStud
	local cf = chassis.CFrame
	local up, forward = cf.UpVector, cf.LookVector
	local radiusM = cfg.body.wheelRadius
	local radius = radiusM / mps

	-- A reset moves the chassis alone (the R key, a respawn): a wheel left
	-- far from its joint goes back under the car.
	for _, c in st.corners do
		if (c.part.Position - cf * hubSpot(c.sim)).Magnitude > 4 * radius + 4 then
			place(st, chassis)
			break
		end
	end

	-- Steering: the driver's lock, plus the caster. A real car's front
	-- wheels trail toward where the car is going when the hands ease on the
	-- rim, which is what catches a slide and makes one flow into the next;
	-- casterAlign is how much of that the rack gets (0 none, 1 the wheels
	-- point down the road by themselves).
	local velStuds = chassis.AssemblyLinearVelocity
	local trailDeg = 0
	do
		local frontAxle = cf * Vector3.new(0, 0, -cfg.body.wheelbase / 2 / mps)
		local v = chassis:GetVelocityAtPosition(frontAxle) * mps
		local vLong, vLat = v:Dot(forward), v:Dot(cf.RightVector)
		if vLong > pc.casterFromMps then
			local fade = math.clamp((vLong - pc.casterFromMps) / math.max(pc.casterFullMps - pc.casterFromMps, 1e-3), 0, 1)
			trailDeg = math.deg(math.atan2(vLat, vLong)) * pc.casterAlign * fade
		end
	end
	-- How far the hands turn the wheel at this speed: the full lock when
	-- slow, steerAtSpeedDeg from steerFadeToKmh up (the same as the full
	-- lock = no fade). Roblox's friction has no build-up with slip angle, a
	-- tyre pushes all it has at any angle, so the lock is the slide angle a
	-- held wheel settles at; measured, the full 38 degrees held at 130 km/h
	-- is a spin every time. The caster's trail gives way to the hands as
	-- they turn, so a held wheel holds its angle and a released one catches.
	local steerIn = math.clamp(input.steer, -1, 1)
	local speedKmh = velStuds.Magnitude * mps * 3.6
	local fadeLock = math.clamp((speedKmh - pc.steerFadeFromKmh) / math.max(pc.steerFadeToKmh - pc.steerFadeFromKmh, 1e-3), 0, 1)
	local lock = pc.maxSteerDeg + (math.min(pc.steerAtSpeedDeg, pc.maxSteerDeg) - pc.maxSteerDeg) * fadeLock
	local target = math.clamp(steerIn * lock + trailDeg * (1 - math.abs(steerIn)), -pc.maxSteerDeg, pc.maxSteerDeg)
	local away = math.abs(target) > math.abs(st.steerDeg) and target * st.steerDeg >= 0
	local rate = (if away then pc.steerSpeedDegPerSec else pc.steerReturnDegPerSec) * dt
	st.steerDeg += math.clamp(target - st.steerDeg, -rate, rate)

	-- Read the wheels.
	local vel = velStuds * mps
	local frontShare, rearShare = Drivetrain.axleShares(if pc.layout then { layout = pc.layout, frontShare = dtc.frontShare } :: any else dtc)
	local drivenOmega, drivenWeight = 0, 0
	for _, c in st.corners do
		local axle = c.att0.WorldCFrame.YVector
		local rel = c.part.AssemblyAngularVelocity - chassis.AssemblyAngularVelocity
		c.omega = -rel:Dot(axle)
		local share = if c.sim.front then frontShare else rearShare
		drivenOmega += c.omega * share
		drivenWeight += share
	end
	drivenOmega /= math.max(drivenWeight, 1e-3)
	local vForward = vel:Dot(forward)

	-- The gearbox: an automatic that shifts on the road's speed, so a
	-- burnout sits on the limiter in its gear instead of shifting up and
	-- down as the wheels spin and catch (the first build did: it cut the
	-- torque for most of a launch). The revs it shows are the driven
	-- wheels', so wheelspin is heard.
	local function overall(gear: number): number
		return (if gear == -1 then dtc.reverseRatio else dtc.gearRatios[gear]) * dtc.finalDrive
	end
	local throttle, brake = input.throttle, input.brake
	if st.gear == -1 then
		-- Backing up, the pedals swap: the brake pedal is the gas.
		throttle, brake = input.brake, input.throttle
		if input.throttle > 0.1 and vForward > -dtc.reverseEngageMps then
			st.gear = 1
			throttle, brake = input.throttle, input.brake
		end
	elseif input.brake > 0.1 and input.throttle < 0.1 and math.abs(vForward) < dtc.reverseEngageMps then
		st.reverseHold += dt
		if st.reverseHold >= dtc.reverseHoldSeconds then
			st.gear = -1
			st.reverseHold = 0
			throttle, brake = input.brake, 0
		end
	else
		st.reverseHold = 0
	end
	local roadOmega = math.abs(vForward) / radiusM
	local function roadRpm(gear: number): number
		return roadOmega * overall(gear) * RPM_PER_RAD_S
	end
	st.shiftTimer = math.max(st.shiftTimer - dt, 0)
	st.shiftHold = math.max(st.shiftHold - dt, 0)
	if st.gear >= 1 and st.shiftHold <= 0 then
		if roadRpm(st.gear) > dtc.upshiftRpm and st.gear < #dtc.gearRatios then
			st.gear += 1
			st.shiftTimer = dtc.shiftTime
			st.shiftHold = pc.shiftHoldSeconds
		elseif st.gear > 1 and roadRpm(st.gear) < dtc.downshiftRpm and roadRpm(st.gear - 1) < dtc.upshiftRpm * 0.9 then
			st.gear -= 1
			st.shiftTimer = dtc.shiftTime
			st.shiftHold = pc.shiftHoldSeconds
		end
	end
	local ratio = overall(st.gear)
	st.rpm = math.clamp(math.max(math.abs(drivenOmega), roadOmega) * ratio * RPM_PER_RAD_S, dtc.idleRpm, dtc.redlineRpm)

	-- Torque at the wheels, Nm, all driven wheels together.
	local crank = if st.shiftTimer > 0 then 0 else Drivetrain.torqueAt(dtc, st.rpm) * pc.powerScale * throttle
	local driveNm = crank * ratio * dtc.drivelineEfficiency
	local engineBrakeNm = if throttle <= 0 then dtc.engineBrakeTorque * (st.rpm / dtc.redlineRpm) * ratio else 0
	local direction = if st.gear == -1 then -1 else 1
	local topOmega = dtc.redlineRpm / RPM_PER_RAD_S / ratio -- the wheel's speed at the limiter in this gear
	local brakeNm = dtc.brakeForce * pc.brakeScale * brake * radiusM -- all four wheels together
	local rollNm = cfg.body.rollingResistance * cfg.body.massKg * cfg.units.gravity / 4 * radiusM
	local toSim = 1 / (mps * mps)

	for _, c in st.corners do
		local w = c.sim
		local share = (if w.front then frontShare else rearShare) / 2
		local drive = driveNm * share
		local hold = brakeNm * (if w.front then dtc.brakeBias else 1 - dtc.brakeBias) / 2 + engineBrakeNm * share + rollNm
		if not w.front and input.handbrake then
			-- The lever: the rear wheels held still, whatever the engine
			-- wants. Their tyres slide and the tail comes round.
			drive = 0
			hold = pc.handbrakeTorqueNm
		end
		-- The joint's motor turns Attachment1 about Attachment0's Y, the
		-- chassis' right: rolling forward is a negative turn about it.
		if drive > hold then
			c.joint.AngularVelocity = -direction * topOmega
			c.joint.MotorMaxTorque = (drive - hold) * toSim
		else
			c.joint.AngularVelocity = 0
			c.joint.MotorMaxTorque = (hold - drive) * toSim
		end

		local steer = if w.front then st.steerDeg else 0
		c.att0.CFrame = c.base * CFrame.Angles(math.rad(steer), 0, 0)

		-- The hub (it carries the body's wheel) rides on the real wheel.
		local spot = cf:PointToObjectSpace(c.part.Position)
		w.spinAngle -= c.omega * dt
		w.weld.C0 = CFrame.new(spot) * CFrame.Angles(0, -math.rad(steer), 0) * CFrame.Angles(w.spinAngle, 0, 0)

		-- What the smoke, the skid marks and the debug panel read.
		local ws = w.state
		local axle = c.att0.WorldCFrame.YVector
		local heading = up:Cross(axle)
		local v = c.part.AssemblyLinearVelocity * mps
		local vLong, vLat = v:Dot(heading), v:Dot(axle)
		local hit = workspace:Raycast(c.part.Position, -up * (radius + 0.25), rayParams)
		local compression = math.clamp(cfg.suspension.restLength - c.joint.CurrentPosition * mps, 0, cfg.suspension.travel)
		local surface = c.omega * radiusM
		ws.grounded = hit ~= nil
		ws.compression = compression
		ws.load = if hit then compression * cfg.suspension.stiffness * pc.springScale else 0
		ws.slipAngleDeg = if math.abs(vLong) + math.abs(vLat) > 1 then math.deg(math.atan2(vLat, math.abs(vLong))) else 0
		ws.locked = hit ~= nil and math.abs(vLong) > 2 and math.abs(surface) < 0.3 * math.abs(vLong)
		ws.saturated = hit ~= nil and (ws.locked or math.abs(surface - vLong) > pc.spinSlipMps)
		ws.visualOmega = c.omega
		ws.steerDeg = steer
		ws.fx = 0
		ws.fy = 0
	end

	local speed = vel.Magnitude
	local b = cfg.body
	return {
		gear = st.gear,
		rpm = st.rpm,
		steerDeg = st.steerDeg,
		dragN = -vel * (0.5 * b.airDensity * b.dragCoefficient * b.frontalArea * speed),
	}
end

return Physical
