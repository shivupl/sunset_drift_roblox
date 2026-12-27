--!strict
-- The kit car's glide: a little more go down the road (KitTune.glide has the
-- why and the numbers). A push through the car's centre of mass along the way
-- it is already travelling, so it turns nothing: only with the gas down, no
-- arrow held, the car level and pointing where it goes. It fades out as a
-- slide opens and comes back in as the car straightens; the slide itself is
-- the kit's.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local KitTune = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("KitTune"))

local KitGlide = {}

-- Studio only: the player's attribute that puts another push in place of
-- KitTune.glide.pushStudsS2 (0 turns it off), at once.
local LAB = "KitGlideLab"
local KMH_PER_STUD_S = 0.9144 -- KitHud's dial

-- How much of the push there is, 0 to 1, before the easing in.
--   throttle, brake  the kit's pedals, 0 to 1
--   arrow            the kit's steering as asked for, -1 to 1
--   slideDeg         between where the car points and where it goes
function KitGlide.share(cfg: KitTune.Glide, kmh: number, slideDeg: number, throttle: number, brake: number, arrow: number, up: number): number
	if throttle < 0.5 or brake > 0.1 or math.abs(arrow) > cfg.arrow or up < cfg.levelUp then
		return 0
	end
	local straight = 1 - math.clamp((math.abs(slideDeg) - cfg.slideFromDeg) / (cfg.slideToDeg - cfg.slideFromDeg), 0, 1)
	local rolling = math.clamp((kmh - cfg.fromKmh) / (cfg.fullKmh - cfg.fromKmh), 0, 1)
	local under = 1 - math.clamp((kmh - cfg.easeKmh) / (cfg.topKmh - cfg.easeKmh), 0, 1)
	return straight * rolling * under
end

function KitGlide.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?)
	local cfg = KitTune.glide
	local seat = car:FindFirstChild("DriveSeat")
	if not cfg or not seat or not seat:IsA("BasePart") then
		return
	end
	-- The wheels are parts of their own on hinges: the body carries them.
	local mass = 0
	for _, d in car:GetDescendants() do
		if d:IsA("BasePart") and not d.Massless then
			mass += d.Mass
		end
	end
	local player = Players.LocalPlayer
	local values: Instance? = nil
	local function read(name: string): number
		local v = values and values:FindFirstChild(name)
		return if v and v:IsA("NumberValue") then math.abs(v.Value) else 0
	end
	local k = 0
	local gasAt = 0
	-- The kit's Throttle reads the same for its gear change and for a foot
	-- lifted, so the foot is watched itself: the gas key or trigger let go, or
	-- the phone's pedal (KitPad sends it down the kit's VirtualInput). The
	-- glide is over at once; it had gone on for carrySeconds (2026-12-28).
	local gasKeys: { [any]: boolean } = {}
	local tuneModule = car:FindFirstChild("A-Chassis Tune")
	if tuneModule then
		local controls = (require :: any)(tuneModule).Controls
		for _, name in { "Throttle", "Throttle2", "ContlrThrottle" } do
			if controls[name] then
				gasKeys[controls[name]] = true
			end
		end
	end
	local foot = true -- down, or not known
	local function lifted(input: any)
		if gasKeys[input.KeyCode] then
			foot = input.UserInputState ~= Enum.UserInputState.End
		end
	end
	local began, ended = UserInputService.InputBegan:Connect(lifted), UserInputService.InputEnded:Connect(lifted)
	local hooked: Instance? = nil
	local hookEnded: RBXScriptConnection? = nil
	local conn: RBXScriptConnection
	conn = RunService.PreSimulation:Connect(function(dt: number)
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			began:Disconnect()
			ended:Disconnect()
			if hookEnded then
				hookEnded:Disconnect()
			end
			return
		end
		if not values or not values.Parent then
			local face = interfaceOf(car)
			values = face and face:FindFirstChild("Values")
			local drive = face and face:FindFirstChild("Drive")
			local hook = drive and drive:FindFirstChild("VirtualInput")
			if hook and hook:IsA("BindableEvent") and hook ~= hooked then
				if hookEnded then
					hookEnded:Disconnect()
				end
				hooked, hookEnded = hook, hook.Event:Connect(lifted)
			end
		end
		local push: number = cfg.pushStudsS2
		local lab = player:GetAttribute(LAB)
		if RunService:IsStudio() and type(lab) == "number" then
			push = lab
		end
		local v = seat.AssemblyLinearVelocity
		local flat = Vector3.new(v.X, 0, v.Z)
		local speed = flat.Magnitude
		local want = 0
		if speed > 1 and not seat.Anchored then
			local frame = seat.CFrame
			local slide = math.deg(math.atan2(flat:Dot(frame.RightVector), flat:Dot(frame.LookVector)))
			local gas = read("Throttle")
			if not foot then
				gas = 0 -- (the kit's value is a moment behind)
			elseif gas >= 0.5 then
				gasAt = os.clock()
			elseif os.clock() - gasAt < cfg.carrySeconds then
				gas = 1
			end
			want = KitGlide.share(cfg, speed * KMH_PER_STUD_S, slide, gas, read("Brake"), read("SteerT"), frame.UpVector.Y)
		end
		-- In slowly, out at once: a swing never opens against it.
		k = if want < k then want else math.min(want, k + dt / cfg.inSeconds)
		if k > 0 then
			seat:ApplyImpulseAtPosition(flat.Unit * (mass * push * k * dt), seat.AssemblyCenterOfMass)
		end
		if RunService:IsStudio() then
			player:SetAttribute("DbgGlide", math.round(k * 100) / 100)
		end
	end)
end

return KitGlide
