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
-- 2026-12-12, the front-wheel-drive modes (PhysicsModes; the owner: "way
-- faster way looser at the back FWD mimiking real hajwala ... completely
-- fresh modes"): the same wheels with two things of ours on top, both off
-- at the first three feels' numbers. The fronts may swivel to face the way
-- the car travels (casterMaxDeg, casterHands), and a damper works against
-- the tail's swing (yawDampNms). Neither reads or aims at a slide angle.
--
-- 2026-12-12, the kit mode (ClipModes kitHajwala; the owner, of a recording
-- of a popular Roblox hajwala game: "see what they are using what base what
-- tweaks what settings etc and try to replicate it exactly"). The game is
-- the A-Chassis kit, whose drive is this one's twin: each driven wheel on a
-- motor that aims at the limiter's wheel speed with the engine's torque as
-- its cap. What the kit does differently is here as settings, off by
-- default: its gearbox reads the car's speed whichever way it points
-- (shiftOnSpeed) and shifts down by the lower gear's revs
-- (downshiftLowerRpm), its Turbo button jumps the car to speed (turboKmh),
-- and its car carries its weight in one block (shellMassShare).
--
-- The wheels are made by whoever steps the sim with the drive on, which is
-- the driving client: they are local to it and are destroyed when the feel
-- changes or the driver gets out (VehicleSim.destroy). A test build: other
-- players' clients would not see the car lean on them.
local Shared = script.Parent.Parent
local Types = require(Shared.Types)
local CarConfig = require(Shared.CarConfig)
local Drivetrain = require(script.Parent.Drivetrain)
local VehicleRig = require(Shared.VehicleRig)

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
	chassis: BasePart,
	-- The box's and the ballast's own mass settings while shellMassShare has
	-- them changed (nil = untouched), and the share they were changed for.
	massBefore: { chassis: PhysicalProperties?, ballast: PhysicalProperties? }?,
	massShare: number,
	turboWait: number, -- seconds until Turbo may fire again
	steerFrac: number, -- the kit rack's wheel, -1..1 of the lock
	slideDeg: number, -- the slide angle the kit rack's counter-steer last read
	slideRate: number, -- and how fast it was changing, degrees a second
	corners: { Corner },
	cfg: Config?, -- the config the parts were last set up from
	steerDeg: number,
	gear: number, -- -1 reverse, 1..n
	rpm: number,
	shiftTimer: number, -- seconds of torque cut left in a shift
	shiftHold: number, -- seconds before the box may shift again
	reverseHold: number,
	lastFlat: Vector3?, -- last frame's velocity over the ground, m/s
	pathRate: number, -- rad/s the direction of travel is turning at, about world up
}

export type Output = {
	gear: number,
	rpm: number,
	steerDeg: number,
	dragN: Vector3, -- aero drag on the body, N, world
	torqueNm: Vector3, -- the slide damper's torque on the body, Nm, world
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

-- shellMassShare: moves the car's mass between the body's box and the
-- ballast block at its centre of mass, the total kept (share < 0 puts the
-- rig's own split back). The ballast stays where the rig put it, so the
-- centre of mass moves with the split: by the rig's offset times the
-- ballast's new mass over its old (the Kamri at 0.05: 0.3 m under the box's
-- centre becomes 0.44).
local function spreadMass(st: State, share: number)
	st.massShare = share
	local chassis = st.chassis
	local rig = chassis.Parent
	local found = rig and rig:FindFirstChild(VehicleRig.BALLAST)
	if not (found and found:IsA("BasePart")) then
		return
	end
	local ballast = found :: BasePart
	local before = st.massBefore
	if before then
		(chassis :: any).CustomPhysicalProperties = before.chassis;
		(ballast :: any).CustomPhysicalProperties = before.ballast
		st.massBefore = nil
	end
	if share < 0 then
		return
	end
	st.massBefore = { chassis = chassis.CustomPhysicalProperties, ballast = ballast.CustomPhysicalProperties }
	local total = chassis:GetMass() + ballast:GetMass()
	local shell = math.clamp(share, 0, 1) * total
	local function set(part: BasePart, mass: number)
		local now = part.CurrentPhysicalProperties
		local size = part.Size
		part.CustomPhysicalProperties = PhysicalProperties.new(
			math.clamp(mass / (size.X * size.Y * size.Z), 0.01, 100),
			now.Friction,
			now.Elasticity,
			now.FrictionWeight,
			now.ElasticityWeight
		)
	end
	set(chassis, shell)
	set(ballast, total - shell)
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
	if pc.shellMassShare ~= st.massShare then
		spreadMass(st, pc.shellMassShare)
	end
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
		chassis = chassis,
		massBefore = nil,
		massShare = -1,
		turboWait = 0,
		steerFrac = 0,
		slideDeg = 0,
		slideRate = 0,
		corners = corners,
		cfg = nil,
		steerDeg = 0,
		gear = 1,
		rpm = cfg.drivetrain.idleRpm,
		shiftTimer = 0,
		shiftHold = 0,
		reverseHold = 0,
		lastFlat = nil,
		pathRate = 0,
	}
	configure(st, cfg)
	place(st, chassis)
	folder.Parent = model
	return st
end

function Physical.destroy(st: State)
	spreadMass(st, -1)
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
	-- Past a quarter turn the fronts are a trolley's: they swivel to face
	-- the way the car travels at any angle, backwards too (casterMaxDeg;
	-- the first three feels and FWD Real keep it at the lock).
	local swivel = pc.casterMaxDeg > 90
	do
		local frontAxle = cf * Vector3.new(0, 0, -cfg.body.wheelbase / 2 / mps)
		local v = chassis:GetVelocityAtPosition(frontAxle) * mps
		local vLong, vLat = v:Dot(forward), v:Dot(cf.RightVector)
		-- The trail acts by how fast the front of the car is moving over
		-- the road, whichever way (not while backing up in reverse). It read
		-- the nose's own forward speed until 2026-12-12, which is nothing
		-- at 90 degrees: side-on, the trail let go, the wheels went straight
		-- and the car swapped ends.
		local pace = math.sqrt(vLong * vLong + vLat * vLat)
		if pace > pc.casterFromMps and st.gear ~= -1 then
			local fade = math.clamp((pace - pc.casterFromMps) / math.max(pc.casterFullMps - pc.casterFromMps, 1e-3), 0, 1)
			trailDeg = math.clamp(math.deg(math.atan2(vLat, vLong)) * pc.casterAlign * fade, -pc.casterMaxDeg, pc.casterMaxDeg)
		end
	end
	-- How far the hands turn the wheel at this speed: the full lock when
	-- slow, steerAtSpeedDeg from steerFadeToKmh up (the same as the full
	-- lock = no fade). Roblox's friction has no build-up with slip angle, a
	-- tyre pushes all it has at any angle, so the lock is the slide angle a
	-- held wheel settles at; measured, the full 38 degrees held at 130 km/h
	-- is a spin every time. The caster's trail gives way to the hands as
	-- they turn (casterHands 0), so a held wheel holds its angle and a
	-- released one catches; at casterHands 1 the hands turn the wheels from
	-- wherever the trail has them, so the lock is measured from the way
	-- the car travels and not from its nose.
	local steerIn = math.clamp(input.steer, -1, 1)
	local speedKmh = velStuds.Magnitude * mps * 3.6
	local fadeLock = math.clamp((speedKmh - pc.steerFadeFromKmh) / math.max(pc.steerFadeToKmh - pc.steerFadeFromKmh, 1e-3), 0, 1)
	local lock = pc.maxSteerDeg + (math.min(pc.steerAtSpeedDeg, pc.maxSteerDeg) - pc.maxSteerDeg) * fadeLock
	local reach = math.max(pc.maxSteerDeg, pc.casterMaxDeg)
	local target = steerIn * lock + trailDeg * (1 - math.abs(steerIn) * (1 - pc.casterHands))
	if swivel then
		-- A swivelling wheel at +180 and at -180 is the same wheel: take
		-- the turn that is nearest to where it is now.
		target += math.round((st.steerDeg - target) / 360) * 360
	else
		target = math.clamp(target, -reach, reach)
	end
	if pc.steerFracPerSec > 0 then
		-- The kit's rack (CarConfig.physical.steerFracPerSec).
		local frac = st.steerFrac
		local want = steerIn
		-- The slide's angle and how fast it is changing, read every tick so
		-- the counter-steer has them the moment the hands come off.
		local slide = math.deg(math.atan2(velStuds:Dot(cf.RightVector), velStuds:Dot(cf.LookVector)))
		if speedKmh > pc.counterSteerFromKmh and dt > 0 then
			local turn = (slide - st.slideDeg + 180) % 360 - 180
			st.slideRate += (turn / dt - st.slideRate) * math.min(dt / 0.05, 1)
		else
			st.slideRate = 0
		end
		st.slideDeg = slide
		-- Backing up, the slide reads 180 degrees and the angle's rule would
		-- throw the car round: in reverse gear the wheel is the driver's.
		local byAngle = pc.counterSteerAngleDeg > 0
		local asks = byAngle and pc.counterSteerHoldDeg > 0
		if
			pc.counterSteerAmt > 0
			and (asks or math.abs(steerIn) < pc.counterSteerHands)
			and speedKmh > pc.counterSteerFromKmh
			and not (byAngle and st.gear == -1)
		then
			if byAngle then
				-- Ours (the kit variations): into the slide by its angle,
				-- all the way round, and by where the angle is heading.
				local ahead = slide + st.slideRate * pc.counterSteerLeadSeconds
				if pc.counterSteerStopDegPerSec2 > 0 then
					-- And by how far the swing will run on before the front
					-- wheels can stop it.
					ahead += st.slideRate * math.abs(st.slideRate) / (2 * pc.counterSteerStopDegPerSec2)
				end
				if asks then
					-- The driver's wheel asks for a slide angle (a right
					-- turn slides the nose right of the way the car goes,
					-- which reads negative here) and the rack steers for it.
					local aim = -steerIn * pc.counterSteerHoldDeg
					want = math.clamp((ahead - aim) / pc.counterSteerAngleDeg, -1, 1) * math.min(pc.counterSteerAmt, 1)
				else
					want = math.clamp(steerIn + math.clamp(ahead / pc.counterSteerAngleDeg, -1, 1) * pc.counterSteerAmt, -1, 1)
				end
			else
				-- The kit's counter-steer: into the slide by how much of the
				-- car's speed is sideways.
				local sideways = velStuds:Dot(cf.RightVector) / math.max(velStuds.Magnitude, 1e-3)
				want = math.clamp(steerIn + sideways * pc.counterSteerAmt, -1, 1)
			end
		end
		local diff = want - frac
		local back = (frac > 0 and diff < 0) or (frac < 0 and diff > 0)
		local slow = 1 - math.min(speedKmh / pc.steerSpeedFadeKmh, 1 - pc.steerSpeedMin)
		local ease = math.clamp(math.abs(diff) ^ (1 / 3), 0, 1)
		local step = (if back then pc.steerReturnFracPerSec else pc.steerFracPerSec) * slow * ease * dt
		frac += math.clamp(diff, -step, step)
		st.steerFrac = frac
		st.steerDeg = frac * lock
	else
		local away = math.abs(target) > math.abs(st.steerDeg) and target * st.steerDeg >= 0
		local rate = (if away then pc.steerSpeedDegPerSec else pc.steerReturnDegPerSec) * dt
		st.steerDeg += math.clamp(target - st.steerDeg, -rate, rate)
		st.steerFrac = st.steerDeg / math.max(lock, 1e-3)
	end

	-- Turbo (the kit mode): the car and its wheels jump to turboKmh along
	-- the nose, if they are slower than it, and the button recharges.
	st.turboWait = math.max(st.turboWait - dt, 0)
	if input.turbo and pc.turboKmh > 0 and st.turboWait <= 0 and st.gear ~= -1 then
		st.turboWait = pc.turboRechargeSeconds
		local flat = Vector3.new(forward.X, 0, forward.Z)
		if flat.Magnitude > 0.1 then
			local nose = flat.Unit
			local short = pc.turboKmh / 3.6 / mps - velStuds:Dot(nose)
			if short > 0 then
				local add = nose * short
				local was = velStuds:Dot(nose)
				chassis.AssemblyLinearVelocity += add
				for _, c in st.corners do
					c.part.AssemblyLinearVelocity += add
					-- The wheels turn at the new speed too. Left at the old
					-- one they drag on the road until they catch up, which
					-- cost the car 3 km/h just after the jump (measured:
					-- 170, then 167). Only a car already rolling forward
					-- shows which way its wheels turn.
					if was > 1 then
						local axle = c.att0.WorldCFrame.YVector
						local body = chassis.AssemblyAngularVelocity
						local spin = (c.part.AssemblyAngularVelocity - body):Dot(axle)
						local rolling = (was + short) * mps / radiusM
						if math.abs(spin) > 1e-3 and math.abs(spin) < rolling then
							c.part.AssemblyAngularVelocity += axle * (math.sign(spin) * rolling - spin)
						end
					end
				end
				velStuds += add
			end
		end
	end

	-- Read the wheels.
	local vel = velStuds * mps
	local frontShare, rearShare = Drivetrain.axleShares(if pc.layout then { layout = pc.layout, frontShare = dtc.frontShare } :: any else dtc)
	local drivenOmega, drivenRoad, drivenWeight = 0, 0, 0
	for _, c in st.corners do
		local axle = c.att0.WorldCFrame.YVector
		local rel = c.part.AssemblyAngularVelocity - chassis.AssemblyAngularVelocity
		c.omega = -rel:Dot(axle)
		local share = if c.sim.front then frontShare else rearShare
		drivenOmega += c.omega * share
		-- The road's speed under this wheel along the way it points, m/s.
		drivenRoad += c.part.AssemblyLinearVelocity:Dot(up:Cross(axle)) * mps * share
		drivenWeight += share
	end
	drivenOmega /= math.max(drivenWeight, 1e-3)
	drivenRoad /= math.max(drivenWeight, 1e-3)
	-- What the box and the pedals read as the car's speed: the road under
	-- the driven wheels, along them. With the wheels straight that is the
	-- body's own forward speed; with swivelling fronts in a deep slide the
	-- body's is far less (measured at 140 degrees: 22 m/s against 28), and
	-- a box reading it sat in too low a gear with the engine on the limiter
	-- holding the car back.
	local vForward = if drivenWeight > 0 then drivenRoad else vel:Dot(forward)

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
	-- What the box shifts on: the road under the driven wheels, or (the
	-- kit's way, shiftOnSpeed) the car's speed whichever way it points.
	local boxOmega = if pc.shiftOnSpeed then vel.Magnitude / radiusM else roadOmega
	local function roadRpm(gear: number): number
		return boxOmega * overall(gear) * RPM_PER_RAD_S
	end
	st.shiftTimer = math.max(st.shiftTimer - dt, 0)
	st.shiftHold = math.max(st.shiftHold - dt, 0)
	if st.gear >= 1 and st.shiftHold <= 0 then
		if roadRpm(st.gear) > dtc.upshiftRpm and st.gear < #dtc.gearRatios then
			st.gear += 1
			st.shiftTimer = dtc.shiftTime
			st.shiftHold = pc.shiftHoldSeconds
		elseif
			st.gear > 1
			and (
				if pc.downshiftLowerRpm > 0
					then roadRpm(st.gear - 1) < pc.downshiftLowerRpm
					else roadRpm(st.gear) < dtc.downshiftRpm and roadRpm(st.gear - 1) < dtc.upshiftRpm * 0.9
			)
		then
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

	-- The slide damper (yawDampNms; 0 in the first three feels): a torque
	-- against how fast the nose is turning away from, or back to, the way
	-- the car is travelling. Roblox's friction pushes all it has at any
	-- angle, so nothing in it slows a swinging tail; with this the wheel
	-- sets how fast the tail swings and a released wheel stops the swing.
	-- It reads no angle and aims at none: a turn the whole car makes (the
	-- path and the nose together) is not touched, and nor is a held slide.
	local torqueNm = Vector3.zero
	local flat = Vector3.new(vel.X, 0, vel.Z)
	local last = st.lastFlat
	st.lastFlat = flat
	if pc.yawDampNms > 0 and dt > 0 then
		local turning = 0
		if last and last.Magnitude > 1 and flat.Magnitude > 1 then
			local was, now = last.Unit, flat.Unit
			turning = math.atan2(was:Cross(now).Y, was:Dot(now)) / dt
		end
		st.pathRate += (turning - st.pathRate) * math.min(dt / pc.yawDampPathSeconds, 1)
		local fade = math.clamp((flat.Magnitude - pc.yawDampFromMps) / math.max(pc.yawDampFullMps - pc.yawDampFromMps, 1e-3), 0, 1)
		local slideRate = chassis.AssemblyAngularVelocity.Y - st.pathRate
		-- With the wheel let go the damper may be a different strength
		-- (yawDampFreeNms; 0 = the same): a light one under the hands for a
		-- quick swing, a firm one off them so the tail settles without a wag.
		local free = if pc.yawDampFreeNms > 0 then pc.yawDampFreeNms else pc.yawDampNms
		local damp = free + (pc.yawDampNms - free) * math.abs(steerIn)
		torqueNm = Vector3.new(0, -damp * slideRate * fade, 0)
	else
		st.pathRate = 0
	end

	local speed = vel.Magnitude
	local b = cfg.body
	return {
		torqueNm = torqueNm,
		gear = st.gear,
		rpm = st.rpm,
		steerDeg = st.steerDeg,
		dragN = -vel * (0.5 * b.airDensity * b.dragCoefficient * b.frontalArea * speed),
	}
end

return Physical
