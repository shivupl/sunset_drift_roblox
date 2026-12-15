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

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local KitTune = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("KitTune"))
local KitNatl = require(script.Parent.KitNatl)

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
	-- An arrow held against a slide (toward where the car is going) turns
	-- the wheels to this many degrees in place of the kit's lock; nil
	-- leaves the kit's. Only the wheels' angle, at `rateDegS`: nothing is
	-- taken off the car's turning. Owner's 15-53 recording, 2026-12-13: an
	-- arrow against the slide stops it in about 0.2 s, where ours added
	-- nothing (the counter-steer already had the wheels at the lock).
	againstDeg: number?,
	-- The same, as degrees past the kit's lock (the TUNE panel's ARROW
	-- BITE and a car's own start for it); used when `againstDeg` is nil.
	againstExtraDeg: number?,
	-- The rest are 1.6 Control's (KitTune has why and the numbers); nil
	-- leaves the car as 1.6 Loose steers.
	--
	-- What they work on, measured 2026-12-13: a front tyre pushes the nose
	-- toward where the wheel points, measured from the line of travel and
	-- not from the car. Wheels short of that line hold a slide open (1.6
	-- Loose's never reach it: its lock is 31 degrees and its slides 60);
	-- wheels a few degrees past it pull the car straight with all the
	-- tyre has, at once. So these place the wheels by the slide's angle.
	--
	-- The most the wheels may turn, degrees, in place of the kit's lock.
	maxDeg: number?,
	-- Arrows released: past this slide angle the wheels reach the line of
	-- travel, so a slide left alone stops deepening about here. Short of
	-- it they close on the line as the slide nears it.
	holdDeg: number?,
	-- An arrow held against a slide of at least `catchMinDeg` (toward
	-- where the car is going) is a catch and does not hand the wheels to
	-- the kit's steering. The wheels sit on the line of travel and lean up
	-- to `catchPastDeg` past it or short of it, to bring the slide back at
	-- the pace of `catchReturnS` (the slide's angle over this many seconds,
	-- each moment): faster than that and they ease off, slower and they
	-- pull. `catchDamp` is degrees of lean per degree a second off pace.
	catchMinDeg: number?,
	catchPastDeg: number?,
	catchReturnS: number?,
	catchDamp: number?,
	-- How fast the wheels may move in a catch, degrees a second: they
	-- have to stay on a line that is itself swinging.
	catchRateDegS: number?,
	-- A catch arrow still held once the car has come straight stays a
	-- catch this long (a thumb lets go late), then it steers as usual.
	catchGraceS: number?,
	-- Steering alone could not land a catch (2026-12-13: wheels on the line
	-- of travel brought a 100 degree slide back and it went 80 the other
	-- way, then swung 30 to 50 each side for good: past the line the tyre
	-- gives all it has, and nothing on these cars slows a car that is
	-- turning). So this one is not steering: it takes turning speed off
	-- the car itself. A slide may close no faster than its angle over
	-- `paceS` seconds plus a floor, degrees a second: `paceFloorDegS` with
	-- the arrows released (it lands straight), `paceFloorHeldDegS` with an
	-- arrow held (it carries through to the other side, for a weave). And
	-- a slide may open no faster than what is left to `holdDeg` over
	-- `holdEaseS` seconds, so it eases to a stop there (the owner,
	-- 2026-12-13: it should not "feel like a hard wall", "just an ease").
	-- `paceStrength` (1/s) is
	-- how quickly the extra turning speed is taken off.
	paceS: number?,
	paceFloorDegS: number?,
	paceFloorHeldDegS: number?,
	paceStrength: number?,
	holdEaseS: number?,
}

local KMH_PER_STUD_S = 0.9144

KitCounterSteer.BITE_ATTRIBUTE = "KitArrowBite"

function KitCounterSteer.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?, given: Config)
	local cfg = given
	-- Studio only: the player's attribute `KitSteerLab`, JSON of any of the
	-- fields above, laid over this car's when it is built.
	local lab = Players.LocalPlayer:GetAttribute("KitSteerLab")
	if RunService:IsStudio() and type(lab) == "string" and lab ~= "" then
		local ok, over = pcall(HttpService.JSONDecode, HttpService, lab)
		if ok and type(over) == "table" then
			local merged: any = table.clone(given)
			for k, v in over do
				merged[k] = v
			end
			cfg = merged
		end
	end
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
	local baseLock = cfg.maxDeg or lock
	local maxLock = math.max(baseLock, cfg.againstDeg or 0)
	local player = Players.LocalPlayer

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
	local catchUntil = 0
	local catchSide = 0
	local lastSlide = 0
	local slideRate = 0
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
		-- The TUNE panel's ARROW BITE, live: degrees past the kit's lock
		-- (KitTune.sliders), in place of the car's own `againstDeg`.
		local bite = player:GetAttribute(KitCounterSteer.BITE_ATTRIBUTE)
		local againstDeg = cfg.againstDeg or (if cfg.againstExtraDeg and cfg.againstExtraDeg > 0 then lock + cfg.againstExtraDeg else nil)
		if type(bite) == "number" then
			againstDeg = if bite > 0 then lock + bite else nil
		end
		maxLock = math.max(baseLock, againstDeg or 0)
		local velocity = seat.AssemblyLinearVelocity
		local target = 0
		local rate = cfg.rateDegS
		local arrow = if steerT then steerT.Value else 0
		local driverSteering = math.abs(arrow) >= cfg.steerThresh
		if velocity.Magnitude * KMH_PER_STUD_S > cfg.minKmh then
			local frame = seat.CFrame
			local right = velocity:Dot(frame.RightVector)
			local sideways = right / velocity.Magnitude
			local slide = math.deg(math.atan2(right, velocity:Dot(frame.LookVector)))
			-- How fast the slide is opening (+) or closing (-), smoothed.
			local change = (slide - lastSlide + 180) % 360 - 180
			lastSlide = slide
			if dt > 0 and math.abs(change) < 45 then
				slideRate += (change / dt - slideRate) * math.min(1, dt * 20)
			end
			-- The owner's chooser for the end of a swing (KitTune.catch).
			local catch = KitTune.catchAt(player:GetAttribute(KitTune.catch.attribute))
			local paceS = catch.paceS or cfg.paceS
			local paceFloor = catch.paceFloorDegS or cfg.paceFloorDegS
			local paceFloorHeld = catch.paceFloorHeldDegS or cfg.paceFloorHeldDegS or (paceFloor or 0) * 3
			local paceStrength = catch.paceStrength or cfg.paceStrength
			local holdDeg = catch.holdDeg or cfg.holdDeg
			if (paceS or holdDeg) and dt > 0 then
				local size = math.abs(slide)
				local opening = slideRate * slide > 0
				local limit: number? = nil
				-- (Within `paceFrom` degrees of straight the slide's speed is
				-- mostly noise: nothing is taken there.)
				if not opening and paceS and size > (catch.paceFrom or 0) then
					limit = size / paceS + (if driverSteering then paceFloorHeld else paceFloor or 0)
				elseif opening and holdDeg and size < 150 then
					-- Eased, not a wall: the nearer the limit, the slower
					-- the slide may still open.
					limit = math.max(0, holdDeg - size) / (catch.holdEaseS or cfg.holdEaseS or 0.25)
					-- The owner's chooser leaves a spin alone: an arrow held
					-- the way the car is turning is asking for the whole
					-- turn (a 360), and a slide already past `holdDeg` is
					-- not pulled up there.
					if catch.holdDeg and ((driverSteering and arrow * sideways < 0) or size >= catch.holdDeg) then
						limit = nil
					end
				end
				local over = if limit then math.abs(slideRate) - limit else 0
				if over > 0 then
					-- The slide's angle grows as the nose turns left.
					local take = math.min(over, over * (paceStrength or 0) * dt) * math.sign(slideRate)
					local spin = seat.AssemblyAngularVelocity
					seat.AssemblyAngularVelocity = Vector3.new(spin.X, spin.Y - math.rad(take), spin.Z)
					slideRate -= take
				end
			end
			local catching = false
			if cfg.maxDeg and driverSteering then
				local now = os.clock()
				if arrow * sideways > 0 and math.abs(slide) > (cfg.catchMinDeg or 0) then
					catchUntil = now + (cfg.catchGraceS or 0)
					catchSide = math.sign(arrow)
				end
				catching = now < catchUntil and math.sign(arrow) == catchSide
			end
			if catching then
				local pace = -slide / (cfg.catchReturnS or 0.5)
				local past = cfg.catchPastDeg or 0
				local side = if slide >= 0 then 1 else -1
				-- Closing slower than the pace: lean past the line.
				local lean = math.clamp((slideRate - pace) * side * (cfg.catchDamp or 0), -past, past)
				local want = math.clamp(slide + lean * side, -maxLock, maxLock)
				-- The whole wheel angle, less what the kit has put in for
				-- the arrow (read back off the first wheel).
				local g = gyros[1]
				local _, yaw = g.base.CFrame:ToObjectSpace(g.gyro.CFrame):ToOrientation()
				target = want + math.deg(yaw)
				rate = cfg.catchRateDegS or rate
			elseif driverSteering and againstDeg and arrow * sideways > 0 then
				-- What the kit's lock leaves short of `againstDeg`, by how
				-- far the arrow is in.
				target = math.max(0, againstDeg - lock) * math.clamp(arrow, -1, 1)
			elseif not driverSteering then
				target = math.clamp(sideways * lock * cfg.gain, -lock, lock)
				-- `ease`: while the slide is closing the wheels give less
				-- of it and move slower, so the front lets it back gently.
				if catch.closeGain and slideRate * slide < 0 then
					target *= catch.closeGain
					rate = catch.rateDegS or rate
				end
				local hold = cfg.holdDeg
				if hold then
					local size = math.abs(slide)
					local reach = math.min(2 * size - hold, size, maxLock)
					if reach > math.abs(target) then
						target = reach * (if slide >= 0 then 1 else -1)
					end
				end
			end
		end
		local step = rate * dt
		added += math.clamp(target - added, -step, step)
		if math.abs(added) < 0.05 then
			return
		end
		for _, g in gyros do
			-- What the kit set this frame: base * Angles(0, -angle, 0).
			local _, yaw = g.base.CFrame:ToObjectSpace(g.gyro.CFrame):ToOrientation()
			-- On two wheels, no further than a car up there may steer
			-- (client KitNatl).
			local angle = KitNatl.capSteer(math.clamp(-math.deg(yaw) + added, -maxLock, maxLock))
			g.gyro.CFrame = g.base.CFrame * CFrame.Angles(0, -math.rad(angle), 0)
		end
	end)
end

return KitCounterSteer
