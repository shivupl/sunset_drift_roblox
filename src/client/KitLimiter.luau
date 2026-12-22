--!strict
-- The kit car's rev limiter, holding instead of bouncing (KitTune.limiter
-- has why and what was measured).
--
-- The kit turns each driven wheel with a motor asked to go to 100 rpm past
-- its redline, and cuts the engine when it gets there. This asks the motor
-- for a speed just short of the redline instead, so the wheels are held
-- there by the motor and the cut never comes. The kit writes the motor's
-- speed after physics (Heartbeat); this changes what it wrote just before.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local KitTune = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("KitTune"))

local KitLimiter = {}

-- What the kit's Drive adds to the redline for its motors (`_spLimit`).
local KIT_OVER_RPM = 100

function KitLimiter.run(car: Instance, hum: Humanoid)
	local seat = car:FindFirstChild("DriveSeat")
	local wheels = car:FindFirstChild("Wheels")
	local tuneModule = car:FindFirstChild("A-Chassis Tune")
	if not seat or not wheels or not tuneModule then
		return
	end
	local redline: number = (require :: any)(tuneModule).Redline
	local motors: { HingeConstraint } = {}
	for _, wheel in wheels:GetChildren() do
		local motor = wheel:FindFirstChild("#AV")
		if motor and motor:IsA("HingeConstraint") then
			table.insert(motors, motor)
		end
	end
	local wrote: { [HingeConstraint]: number } = {}
	local player = Players.LocalPlayer
	local conn: RBXScriptConnection
	conn = RunService.PreSimulation:Connect(function()
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			return
		end
		-- Studio only: the player's attribute `KitHoldRpm` in its place
		-- (0 gives the kit's own bounce back).
		local holdRpm: number = KitTune.limiter.holdRpm
		local lab = player:GetAttribute("KitHoldRpm")
		if RunService:IsStudio() and type(lab) == "number" then
			holdRpm = lab
		end
		if holdRpm <= 0 then
			return
		end
		local share = holdRpm / (redline + KIT_OVER_RPM)
		for _, motor in motors do
			-- What was written here last time is not the kit's.
			local asked = motor.AngularVelocity
			if asked ~= 0 and asked ~= wrote[motor] then
				motor.AngularVelocity = asked * share
				wrote[motor] = motor.AngularVelocity
			end
		end
	end)
end

return KitLimiter
