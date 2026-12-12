--!strict
-- Counter-steer for a kit car that has none of its own (the 1.6 kit).
--
-- The owner's clip 2 of 2026-12-12 (a 1.6 car in the other game): through a
-- 60 to 70 degree slide the front wheels are turned hard against it, along
-- the direction of travel, with no arrow pressed and no light on the dash
-- (the owner pressed U there: nothing). The 1.6 kit cannot do that by
-- itself: a weaker steering force went from rigid to flopping with nothing
-- between (TUNING.md "1.6 Step"). So with the arrows released this turns
-- the front wheels by the car's slide angle.
--
-- The kit sets each front wheel's steering gyro after physics (Heartbeat).
-- This adds to what it set, just before physics, so the kit's own steering,
-- its return and its fade all still happen underneath.

local RunService = game:GetService("RunService")

local KitCounterSteer = {}

export type Config = {
	-- Share of the kit's lock given at a full sideways slide. The wheel
	-- angle is the sideways share of the car's speed (the sine of the slide
	-- angle) times the lock times this: the 1.7 kit's own rule (its Drive,
	-- `_CSAmt`), which is what the other game's ToggleCS key names. At 20
	-- degrees of slide that is a third of the lock, at 45 seven tenths, so
	-- the wheels trail the slide and it can deepen. (First cut, 2026-12-13:
	-- wheel angle = slide angle. Rear 0.5: caught at 7 degrees. Rear 0.35:
	-- 20 degrees at 0.8 s, straight at 1.6 s. Nothing held.)
	gain: number,
	-- No counter-steer below this speed.
	minKmh: number,
	-- How fast the added angle may change, degrees a second.
	rateDegS: number,
	-- Arrow share (0 to 1) above which the driver is steering and this lets go.
	steerThresh: number,
}

local KMH_PER_STUD_S = 0.9144

function KitCounterSteer.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?, cfg: Config)
	local seat = car:FindFirstChild("DriveSeat")
	local wheels = car:FindFirstChild("Wheels")
	local tuneModule = car:FindFirstChild("A-Chassis Tune")
	if not seat or not seat:IsA("BasePart") or not wheels or not tuneModule then
		return
	end
	local tune = (require :: any)(tuneModule)
	-- The kit's own lock (Drive, "Steering"): the wheels never go past it.
	local outer = (tune.LockToLock * 180) / tune.SteerRatio
	local inner = math.min(outer - (outer * (1 - tune.Ackerman)), outer * 1.2)
	local lock = math.max(outer, inner)

	local gyros: { { gyro: BodyGyro, base: BasePart } } = {}
	for _, name in { "FL", "FR", "F" } do
		local wheel = wheels:FindFirstChild(name)
		local arm = wheel and wheel:FindFirstChild("Arm")
		local gyro = arm and arm:FindFirstChild("Steer")
		local base = wheel and wheel:FindFirstChild("Base")
		if gyro and gyro:IsA("BodyGyro") and base and base:IsA("BasePart") then
			table.insert(gyros, { gyro = gyro, base = base })
		end
	end
	if #gyros == 0 then
		return
	end

	local added = 0
	local steerT: NumberValue? = nil
	local conn: RBXScriptConnection
	conn = RunService.PreSimulation:Connect(function(dt: number)
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			return
		end
		if not steerT then
			local face = interfaceOf(car)
			local values = face and face:FindFirstChild("Values")
			local v = values and values:FindFirstChild("SteerT")
			if v and v:IsA("NumberValue") then
				steerT = v
			end
		end
		local velocity = seat.AssemblyLinearVelocity
		local target = 0
		local driverSteering = steerT ~= nil and math.abs(steerT.Value) >= cfg.steerThresh
		if not driverSteering and velocity.Magnitude * KMH_PER_STUD_S > cfg.minKmh then
			local frame = seat.CFrame
			local sideways = velocity:Dot(frame.RightVector) / velocity.Magnitude
			target = math.clamp(sideways * lock * cfg.gain, -lock, lock)
		end
		local step = cfg.rateDegS * dt
		added += math.clamp(target - added, -step, step)
		if math.abs(added) < 0.05 then
			return
		end
		for _, g in gyros do
			-- What the kit set this frame: base * Angles(0, -angle, 0).
			local _, yaw = g.base.CFrame:ToObjectSpace(g.gyro.CFrame):ToOrientation()
			local angle = math.clamp(-math.deg(yaw) + added, -lock, lock)
			g.gyro.CFrame = g.base.CFrame * CFrame.Angles(0, -math.rad(angle), 0)
		end
	end)
end

return KitCounterSteer
