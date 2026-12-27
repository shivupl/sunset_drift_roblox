--!strict
-- The kit cars' camera, as the other game's reads on a phone.
--
-- Left to Roblox, the camera's subject is the kit's seat, and Roblox's
-- vehicle camera swings round to stay behind the car's nose: measured
-- 2026-12-13 on 1.6 Loose, a slide to 71 degrees had the camera at 66 by
-- 2.5 s, 27 to 47 studs back (it wobbles), 18 degrees down. The slide is
-- half hidden and the world swings instead of the car.
--
-- The owner's clips: through a 60 to 70 degree slide the lane lines stay
-- upright on screen and the car turns in front of the camera; a car that has
-- spun to face backwards is still seen looking down the road. The camera
-- looks where the car is going, not where it points. It sits higher and
-- closer (KitTune.camera has the reading). The owner, 2026-12-13: "make it
-- so my camera works the same way theirs does".

--
-- Since 2026-12-13 (the owner: "the camera make it pinchable and movable",
-- and a first person "that works just as good as our last one did") it also
-- swings round the car by a drag, as our own cars' camera does (FreeLook,
-- with its hold and ease home; CarConfig.camera.freeLook), and has our
-- DRIVER view: V or the top row's VIEW steps between the two
-- (CameraViews.kitFirstPerson). First person is our own cars' to the number
-- (CarConfig.camera.firstPerson): the eye fixed to the cabin at the worn
-- car's CarCockpits spot (KitCockpit), the head turning into the slide and
-- by the drag, the speed shake, the view widening with speed, the glass
-- cleared, the character hidden, the arms on a wheel that turns.
--
-- Later that day (the owner: "the camera is still not great as i cant move
-- it around to the sides and all ... doesnt seem to be using the same camera
-- setup as refference"): outside the car the dragged view no longer eases
-- home. It stays where it was put, all the way round and from near the road
-- to nearly overhead, the way Roblox's own camera does in the other game
-- (KitTune.camera.lookStays). It still turns with the direction of travel.
-- Stepping to DRIVER and back brings it behind the car again. Then (the
-- owner: "make it ease back as well but when i start driving forwards
-- slowly"): once the car is driving forwards the view eases back behind it,
-- slowly; parked, it stays (KitTune.camera.lookHome*).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local KitTune = require(Shared:WaitForChild("KitTune"))
local FreeLook = require(script.Parent.FreeLook)
local KitSway = require(script.Parent.KitSway)
local CameraViews = require(script.Parent.CameraViews)
local CameraRig = require(script.Parent.CameraRig)
local KitCockpit = require(script.Parent.KitCockpit)
local CockpitArms = require(script.Parent.CockpitArms)
local SteeringWheels = require(script.Parent.SteeringWheels)
local SpeedFeel = require(script.Parent.SpeedFeel)
local KitNatl = require(script.Parent.KitNatl)

local KitCamera = {}

export type Config = {
	backStuds: number,
	upStuds: number,
	pitchDeg: number,
	fov: number,
	followRate: number,
	minKmh: number,
	reverseSeconds: number,
	-- Pinch (two fingers off the buttons) or the mouse wheel moves the
	-- camera in and out along its own line, between these shares of
	-- backStuds and upStuds. It still looks where the car is going. The
	-- owner, 2026-12-13: "pinchable yet also looks forwards all the time".
	zoomMin: number,
	zoomMax: number,
	-- The front tyres' angle that reads as the steering wheel's full turn
	-- in first person (the car's lock).
	wheelLockDeg: number,
	lookStays: boolean,
	lookHomeKmh: number,
	lookHomeSeconds: number,
	lookHomeHoldSeconds: number,
	lookHomeHeight: boolean,
	lookMinPitchDeg: number,
	lookMaxPitchDeg: number,
	-- On two wheels (KitTune.camera has the why): aside by this share of
	-- the distance back, the horizon following this share of the roll.
	natlSide: number,
	natlRollFollow: number,
}

local KMH_PER_STUD_S = 0.9144

local function flat(v: Vector3): Vector3?
	local h = Vector3.new(v.X, 0, v.Z)
	if h.Magnitude < 1e-3 then
		return nil
	end
	return h.Unit
end

-- Kept from car to car, so a switch does not undo the driver's pinch.
local zoom = 1

-- Hides (or shows) the local character on this client only, as CameraRig
-- does for our cars' first person.
local function hideCharacter(hide: boolean)
	local character = Players.LocalPlayer.Character
	if character then
		for _, d in character:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = if hide then 1 else 0
			end
		end
	end
end

local function clearGlass(shell: Instance, amount: number)
	for _, part in shell:GetChildren() do
		if part:IsA("BasePart") and string.sub(part.Name, 1, 5) == "Glass" then
			part.LocalTransparencyModifier = amount
		end
	end
end

-- The distance, as a pinch or the wheel sets it (a share of the config's
-- own): the garage's way out puts it back to its own (GarageConfig.exitView).
function KitCamera.zoomTo(z: number)
	zoom = z
end

function KitCamera.run(car: Instance, hum: Humanoid, cfg: Config)
	local seat = car:FindFirstChild("DriveSeat")
	local cam = workspace.CurrentCamera
	if not seat or not seat:IsA("BasePart") or not cam then
		return
	end
	local dir = flat(seat.CFrame.LookVector) or Vector3.new(0, 0, -1)
	local backFor = 0
	local felt = 0 -- how much of KitTune.speedView is on, 0 to 1
	local pitch = math.rad(cfg.pitchDeg)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = cfg.fov
	-- Fingers that came down off any button: a thumb on GAS and one on an
	-- arrow are two touches too, and must not zoom.
	local free: { [InputObject]: Vector3 } = {}
	local span: number? = nil
	local function fingers(): number?
		local a: Vector3?, b: Vector3? = nil, nil
		for _, at in free do
			if not a then
				a = at
			elseif not b then
				b = at
			else
				return nil
			end
		end
		return if a and b then (a - b).Magnitude else nil
	end
	local function setZoom(z: number)
		zoom = math.clamp(z, cfg.zoomMin, cfg.zoomMax)
	end
	local inputs = {
		UserInputService.TouchStarted:Connect(function(touch: InputObject, processed: boolean)
			if not processed then
				free[touch] = touch.Position
				span = fingers()
			end
		end),
		UserInputService.TouchMoved:Connect(function(touch: InputObject)
			if free[touch] then
				free[touch] = touch.Position
				local now = fingers()
				if now and span and span > 10 and now > 10 then
					setZoom(zoom * span / now)
				end
				span = now
			end
		end),
		UserInputService.TouchEnded:Connect(function(touch: InputObject)
			free[touch] = nil
			span = fingers()
		end),
		-- V, as in our own cars (whose keys are not bound in a kit car).
		UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if not processed and input.KeyCode == Enum.KeyCode.V then
				CameraViews.cycle()
			end
		end),
		UserInputService.InputChanged:Connect(function(input: InputObject, processed: boolean)
			if not processed and input.UserInputType == Enum.UserInputType.MouseWheel then
				setZoom(zoom * (1 - 0.1 * input.Position.Z))
			end
		end),
	}
	-- The worn car's cabin, once the dress has fitted it (it may come a
	-- moment after the seat is taken).
	local cockpit: KitCockpit.Fitted? = nil
	local inside = false -- first person was drawn last frame
	local slideLook = 0
	local shakeTime = 0
	-- 0 to 1: how far into the two-wheel framing (cfg.natlSide), and the
	-- side it is on (-1 left, 1 right), both eased.
	local natlBlend = 0
	local natlSign = 0
	local function outside()
		if inside then
			inside = false
			hideCharacter(false)
			if cockpit then
				clearGlass(cockpit.shell, 0)
			end
			CockpitArms.hide()
		end
	end
	local player = Players.LocalPlayer
	local held = false
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt: number)
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			for _, c in inputs do
				c:Disconnect()
			end
			outside()
			SpeedFeel.leave(seat)
			CameraViews.kitDriver = false
			FreeLook.setStay(false)
			-- Our own car's CameraRig has started FreeLook again by now.
			if hum.SeatPart == nil then
				FreeLook.stop()
			end
			-- On foot again: Roblox's camera. Seated in our own car: its
			-- CameraRig has the camera already.
			if hum.SeatPart == nil then
				cam.CameraType = Enum.CameraType.Custom
				cam.FieldOfView = cfg.fov -- left at speed, it was wide open
			end
			return
		end
		-- Something else has the camera (the daily case's room,
		-- CameraRig.HELD): stand off, as our own cars' camera does. Until
		-- 2026-12-20 this loop never looked, and the case opened with its top
		-- row over the car on the road, its room never seen (the owner: "when
		-- i click open daily case its really strange and it doesnt open that
		-- page at all"). Taking the camera back, it is scripted again: the case
		-- hands it back as Custom.
		if player:GetAttribute(CameraRig.HELD) == true then
			held = true
			return
		end
		if held then
			held = false
			cam.CameraType = Enum.CameraType.Scriptable
		end
		-- The speed lines and the wind (leaving our own car stops them after
		-- this camera may have begun).
		if not SpeedFeel.runs(seat) then
			SpeedFeel.on(seat)
		end
		local velocity = seat.AssemblyLinearVelocity
		local heading = flat(seat.CFrame.LookVector) or dir
		local travel = flat(velocity)
		local target = heading
		-- Slow, or backing up: behind the car as it points.
		-- (Backwards only for a moment is a spin going round, not backing
		-- up: the view stays on the travel through it. cfg.reverseSeconds.)
		local fast = travel ~= nil and velocity.Magnitude * KMH_PER_STUD_S >= cfg.minKmh
		if travel and fast and travel:Dot(heading) <= -0.5 then
			backFor += dt
		else
			backFor = 0
		end
		if travel and fast and backFor < cfg.reverseSeconds then
			target = travel
		end
		local mixed = dir:Lerp(target, 1 - math.exp(-cfg.followRate * dt))
		dir = flat(mixed) or target
		-- The drag to look: leaving our own car stops FreeLook after this
		-- camera may have begun, so it is started whenever it is found off.
		if not FreeLook.running() then
			FreeLook.start()
		end
		-- Two fingers are a pinch: the first of them must not swing the view.
		FreeLook.setPaused(span ~= nil)
		-- Outside, the view stays where the drag left it; in first person
		-- the head comes back by itself, as in our own cars.
		if cfg.lookStays and not CameraViews.kitFirstPerson() then
			FreeLook.setStay(true, cfg.lookMinPitchDeg, cfg.lookMaxPitchDeg)
			-- Driving forwards, it eases back behind the car, slowly;
			-- parked, slow or backing up, it stays.
			local moving = travel ~= nil and velocity.Magnitude * KMH_PER_STUD_S >= cfg.lookHomeKmh and travel:Dot(heading) > -0.5
			FreeLook.setStayHome(if moving then 1 / math.max(cfg.lookHomeSeconds, 0.05) else 0, cfg.lookHomeHoldSeconds, cfg.lookHomeHeight)
		else
			FreeLook.setStay(false)
		end
		local lookYaw, lookPitch = FreeLook.step(dt)
		cam.Focus = CFrame.new(seat.Position)

		cockpit = cockpit or KitCockpit.of(car)
		CameraViews.kitDriver = cockpit ~= nil
		local c = cockpit
		if c then
			local wheelDeg = KitCockpit.steer(c, cfg.wheelLockDeg, SteeringWheels.current().deg)
			if CameraViews.kitFirstPerson() then
				-- CameraRig's first person, on the kit seat.
				local camCfg = ConfigLoader.current().camera
				local fp = camCfg.firstPerson
				-- The eye rides in the body, which leans on its springs (KitSway).
				local body = seat.CFrame * KitSway.offset(seat, dt)
				local mount = body * c.mountInSeat
				local cabin = (seat.CFrame * c.cabinInSeat).Rotation
				-- The head holds itself a little more level than the car.
				local head = (body * c.cabinInSeat).Rotation:Lerp(cabin, if KitTune.sway then KitTune.sway.headLevel else 0)
				local e = c.cockpit.eyeM
				local eyePos = mount * Vector3.new(e[1] * c.f, e[2] * c.f, e[3] * c.f)
				local localVel = cabin:VectorToObjectSpace(velocity)
				local kmhNow = velocity.Magnitude * KMH_PER_STUD_S
				local wantLook = 0
				if kmhNow / 3.6 > camCfg.minSpeedForSwingMps and localVel.Z < 0 then
					local slideDeg = math.deg(math.atan2(localVel.X, -localVel.Z))
					wantLook = math.clamp(slideDeg * fp.lookIntoSlide, -fp.lookIntoSlideMaxDeg, fp.lookIntoSlideMaxDeg)
				end
				slideLook += (wantLook - slideLook) * (1 - math.exp(-fp.lookIntoSlideRate * dt))
				local headYaw = math.clamp(slideLook + lookYaw, -fp.maxLookYawDeg, fp.maxLookYawDeg)
				local headPitch = math.clamp(-lookPitch, -fp.maxLookPitchDeg, fp.maxLookPitchDeg)
				local eyeBase = CFrame.new(eyePos) * head
				local camCf = eyeBase * CFrame.Angles(0, -math.rad(headYaw), 0) * CFrame.Angles(math.rad(headPitch), 0, 0)
				local kmh = SpeedFeel.kmh(kmhNow)
				local sh = camCfg.shake
				local amp = sh.maxDeg * fp.shakeScale * SpeedFeel.ramp(kmh, sh.fromKmh, sh.fullKmh)
				if amp > 0 then
					shakeTime += dt
					local t = shakeTime * sh.hz
					camCf *= CFrame.Angles(math.rad(amp * math.noise(t, 0.31)), math.rad(amp * math.noise(t, 7.7)), 0)
				end
				cam.CFrame = camCf
				local vp = cam.ViewportSize
				local aspect = if vp.Y > 0 then vp.X / vp.Y else 16 / 9
				local across = math.deg(2 * math.atan(math.tan(math.rad(camCfg.maxHorizontalFov) / 2) / aspect))
				cam.FieldOfView = math.min(fp.baseFov + fp.fovPerKmh * kmh, fp.maxFov, across)
				CockpitArms.update(c.carId, eyeBase, mount, c.f, wheelDeg)
				-- Every frame: a re-dressed character and Roblox's camera
				-- scripts can set it back.
				hideCharacter(true)
				clearGlass(c.shell, fp.glassClear)
				inside = true
				return
			end
		end
		outside()
		slideLook = 0
		-- Faster, the view opens, comes in and sinks (KitTune.speedView).
		local kmhFelt = SpeedFeel.kmh(velocity.Magnitude * KMH_PER_STUD_S)
		local fov, near, lower = cfg.fov, 1, 0
		local sv = KitTune.speedView
		if sv then
			felt += (SpeedFeel.ramp(kmhFelt, sv.fromKmh, sv.fullKmh) - felt) * (1 - math.exp(-sv.rate * dt))
			local camCfg = ConfigLoader.current().camera
			local vp = cam.ViewportSize
			local aspect = if vp.Y > 0 then vp.X / vp.Y else 16 / 9
			local across = math.deg(2 * math.atan(math.tan(math.rad(camCfg.maxHorizontalFov) / 2) / aspect))
			fov = math.max(cfg.fov, math.min(cfg.fov + (sv.fov - cfg.fov) * felt, across))
			near = math.tan(math.rad(cfg.fov) / 2) / math.tan(math.rad(fov) / 2) / (1 + (sv.carSize - 1) * felt)
			lower = math.rad(sv.lowerDeg) * felt
		end
		cam.FieldOfView = fov
		-- The chase camera, swung round the car by the drag: yaw about the
		-- car, pitch raising it on the same radius, still looking back down
		-- its own line at the car.
		local back, up = cfg.backStuds * zoom * near, cfg.upStuds * zoom * near
		local radius = math.sqrt(back * back + up * up)
		local rest = math.atan2(up, back)
		local elev = math.clamp(rest - lower + math.rad(lookPitch), math.rad(5), math.rad(80))
		local away = CFrame.Angles(0, -math.rad(lookYaw), 0) * -dir
		local at = seat.Position + away * (radius * math.cos(elev)) + Vector3.yAxis * (radius * math.sin(elev))
		local down = pitch + (elev - rest)
		local look = -away * math.cos(down) - Vector3.yAxis * math.sin(down)
		-- On two wheels: aside toward the lifted side, the horizon leaning
		-- a share of the roll (cfg.natlSide, natlRollFollow).
		local ns = KitNatl.state
		local up2 = ns.on and (ns.mode == "lifting" or ns.mode == "balanced")
		local blendK = 1 - math.exp(-ConfigLoader.current().camera.profileBlendRate * dt)
		natlBlend += ((if up2 then 1 else 0) - natlBlend) * blendK
		if up2 then
			-- Rolled right: the left wheels are up, the view goes left.
			natlSign += ((if ns.rollDeg > 0 then -1 else 1) - natlSign) * blendK
		end
		local upVec = Vector3.yAxis
		if natlBlend > 1e-3 then
			local flatLook = flat(look) or dir
			local side = Vector3.new(-flatLook.Z, 0, flatLook.X)
			at += side * (cfg.natlSide * radius * natlSign * natlBlend)
			local tilt = math.rad(ns.rollDeg * cfg.natlRollFollow * natlBlend)
			upVec = CFrame.fromAxisAngle(look.Unit, -tilt) * Vector3.yAxis
		end
		local camCf = CFrame.lookAt(at, at + look, upVec)
		-- The shake of our own cars' chase view.
		local sh = ConfigLoader.current().camera.shake
		local amp = sh.maxDeg * SpeedFeel.ramp(kmhFelt, sh.fromKmh, sh.fullKmh)
		if amp > 0 then
			shakeTime += dt
			local t = shakeTime * sh.hz
			camCf *= CFrame.Angles(math.rad(amp * math.noise(t, 0.31)), math.rad(amp * math.noise(t, 7.7)), 0)
		end
		cam.CFrame = camCf
	end)
end

return KitCamera
