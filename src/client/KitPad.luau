--!strict
-- The game's own phone controls on a kit car, and nothing of the kit's.
--
-- The owner, 2026-12-13, with our HUD on 1.6 Loose: "completely remove the
-- chasis layout and use only mine". So on a phone the kit car gets the same
-- controls our own cars do (HudLab's, through Input/Touch), in the same
-- places, and the buttons drawn for kit cars before (client KitTouch: its
-- arrows, GAS, BRAKE, LEVER, D, EXIT and the LOOK chip) are not built.
-- KitTune.ownControls = false gives those back.
--
-- Our controls write Input.raw, which our own sim reads. No sim runs on a
-- kit car, so this reads Input.raw each frame and presses the kit's keys
-- for it (the kit's `VirtualInput`, as KitTouch did). The drive is the
-- kit's, untouched.
--
-- What the kit has that our layout does not, and how it is covered:
--   * D / R. Not needed: the kit's automatic reverses when the brake is
--     held at a standstill and drives again on the gas, as our cars do.
--   * The lever. Ours is held; the kit's key switches it on, and lets go
--     with the key only on a moving car. Held is what this gives: on with
--     the finger, off with it (pressed once more if the kit kept it on).
--   * EXIT. The top row's own exit leaves the kit car.
--   * AUTO, TCS, ABS: not on our layout, so not on the phone.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared.KitTune)
local ConfigLoader = require(Shared.ConfigLoader)
local Input = require(script.Parent.Input)
local Touch = require(script.Parent.Input.Touch)

local KitPad = {}

function KitPad.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?, leave: () -> ())
	local seat = car:FindFirstChild("DriveSeat")
	local tuneModule = car:FindFirstChild("A-Chassis Tune")
	if not seat or not seat:IsA("BasePart") or not tuneModule then
		return
	end
	local function seated(): boolean
		return car.Parent ~= nil and hum.SeatPart == seat
	end
	local hook: BindableEvent? = nil
	local values: Instance? = nil
	while seated() and not hook do
		local face = interfaceOf(car)
		local drive = face and face:FindFirstChild("Drive")
		local found = drive and drive:FindFirstChild("VirtualInput")
		values = face and face:FindFirstChild("Values")
		if found and found:IsA("BindableEvent") and values then
			hook = found
		else
			task.wait(0.2)
		end
	end
	if not hook or not values then
		return
	end
	local controls = (require :: any)(tuneModule).Controls
	local T = KitTune.touch

	local function send(key: Enum.KeyCode, down: boolean)
		(hook :: BindableEvent):Fire({
			KeyCode = key,
			UserInputState = if down then Enum.UserInputState.Begin else Enum.UserInputState.End,
			UserInputType = Enum.UserInputType.Keyboard,
		}, false)
	end
	local function value(name: string): any
		local v = (values :: Instance):FindFirstChild(name)
		return if v and v:IsA("ValueBase") then (v :: any).Value else nil
	end

	-- Keys held for the driver, by the kit's key.
	local down: { [Enum.KeyCode]: boolean } = {}
	local function hold(key: Enum.KeyCode, on: boolean)
		if (down[key] == true) ~= on then
			down[key] = on
			send(key, on)
		end
	end

	Touch.bind()
	local wasRaw = Input.rawArrows
	-- The kit ramps its own steering: an arrow is the whole ask at once.
	Input.rawArrows = true

	local lever = false

	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function(dt: number)
		if not seated() then
			conn:Disconnect()
			for key, on in down do
				if on then
					send(key, false)
				end
			end
			Input.rawArrows = wasRaw
			-- Seated in our own car again, its controller has bound the
			-- controls afresh already.
			if hum.SeatPart == nil then
				Touch.unbind()
			end
			return
		end
		local raw = Input.raw
		local gas, brake = raw.throttle > 0.5, raw.brake > 0.5
		local steer = raw.steerAnalog or raw.steerDigital
		-- Straight through. Reverse is the kit's own: in its automatic
		-- the brake held at a standstill backs the car up and the gas
		-- drives it again, as our cars do. (Pressing its shift keys for
		-- it, and swapping the pedals in reverse, fought that: the car
		-- drove backwards on the gas, then would not move; 2026-12-13.)
		hold(controls.Throttle, gas)
		hold(controls.Brake, brake)
		hold(controls.SteerLeft, steer < -KitTune.pad.steerFrom)
		hold(controls.SteerRight, steer > KitTune.pad.steerFrom)
		if raw.handbrake ~= lever then
			lever = raw.handbrake
			if lever then
				if value("PBrake") ~= true then
					send(controls.PBrake, true)
				end
			else
				send(controls.PBrake, false)
				-- At a standstill the kit keeps it on after the key.
				task.delay(T.leverCheck, function()
					if seated() and not lever and value("PBrake") == true then
						send(controls.PBrake, true)
						send(controls.PBrake, false)
					end
				end)
			end
		end
		-- The top row's exit (and the keyboard's) leaves the kit car.
		if Input.get(dt, ConfigLoader.current()).exit then
			leave()
		end
	end)
end

return KitPad
