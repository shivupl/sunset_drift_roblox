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

local RunService = game:GetService("RunService")

local KitCamera = {}

export type Config = {
	backStuds: number,
	upStuds: number,
	pitchDeg: number,
	fov: number,
	followRate: number,
	minKmh: number,
}

local KMH_PER_STUD_S = 0.9144

local function flat(v: Vector3): Vector3?
	local h = Vector3.new(v.X, 0, v.Z)
	if h.Magnitude < 1e-3 then
		return nil
	end
	return h.Unit
end

function KitCamera.run(car: Instance, hum: Humanoid, cfg: Config)
	local seat = car:FindFirstChild("DriveSeat")
	local cam = workspace.CurrentCamera
	if not seat or not seat:IsA("BasePart") or not cam then
		return
	end
	local dir = flat(seat.CFrame.LookVector) or Vector3.new(0, 0, -1)
	local pitch = math.rad(cfg.pitchDeg)
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = cfg.fov
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt: number)
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			-- On foot again: Roblox's camera. Seated in our own car: its
			-- CameraRig has the camera already.
			if hum.SeatPart == nil then
				cam.CameraType = Enum.CameraType.Custom
			end
			return
		end
		local velocity = seat.AssemblyLinearVelocity
		local heading = flat(seat.CFrame.LookVector) or dir
		local travel = flat(velocity)
		local target = heading
		-- Slow, or backing up: behind the car as it points.
		if travel and velocity.Magnitude * KMH_PER_STUD_S >= cfg.minKmh and travel:Dot(heading) > -0.5 then
			target = travel
		end
		local mixed = dir:Lerp(target, 1 - math.exp(-cfg.followRate * dt))
		dir = flat(mixed) or target
		local at = seat.Position - dir * cfg.backStuds + Vector3.yAxis * cfg.upStuds
		local look = dir * math.cos(pitch) - Vector3.yAxis * math.sin(pitch)
		cam.CFrame = CFrame.lookAt(at, at + look)
		cam.Focus = CFrame.new(seat.Position)
	end)
end

return KitCamera
