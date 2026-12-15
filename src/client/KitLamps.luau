--!strict
-- The lamps while the kit car (Hajwala) is driven, as on our own cars.
--
-- The owner, 2026-12-15, with the kit car as the car you drive: "make sure
-- the lights work like they did before". Our own cars' lamps are driven by
-- CarControls off our sim, which does not run on a kit car, so nothing set
-- them there. This does what CarControls does, off the kit's own values:
-- G (D-pad up on a pad) switches the headlights, the brake lights follow
-- the kit's brake and the reverse lights its gear. The state goes onto the
-- car of ours the kit car wears (its lamp attributes, here at once and
-- through the server for everyone), CarLamps lights that car's lenses, and
-- each client shows them on the kit car's copy of the body (client KitCar).
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared.ConfigLoader)
local CarLamps = require(Shared.CarLamps)
local KitTune = require(Shared.KitTune)
local VehicleRig = require(Shared.VehicleRig)

local KitLamps = {}

local LIGHTS = "HJ_KitHeadlights"
local PRIORITY = Enum.ContextActionPriority.High.Value

function KitLamps.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?)
	local seat = car:FindFirstChild("DriveSeat")
	local from = car:GetAttribute("DressFrom")
	local folder = workspace:FindFirstChild("Cars")
	local ours = if folder and type(from) == "string" then folder:FindFirstChild(from) else nil
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = remotes and remotes:FindFirstChild("CarLamps")
	if not seat or not ours or not ours:IsA("Model") or not remote or not remote:IsA("RemoteEvent") then
		return
	end
	local model: Model = ours
	local id = model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	local head = ConfigLoader.forCar(if type(id) == "string" then id else nil).effects.lamps.headlightsOnAtStart
	local brake, reverse = false, false
	local sent: { head: boolean?, brake: boolean?, reverse: boolean? } = {}
	local function push()
		if not model.Parent then
			return
		end
		-- Here at once, so the driver's lamps never lag the pedal.
		model:SetAttribute(CarLamps.HEAD, head)
		model:SetAttribute(CarLamps.BRAKE, brake)
		model:SetAttribute(CarLamps.REVERSE, reverse)
		CarLamps.apply(model)
		if sent.head ~= head or sent.brake ~= brake or sent.reverse ~= reverse then
			remote:FireServer(head, brake, reverse)
			sent.head, sent.brake, sent.reverse = head, brake, reverse
		end
	end
	push()
	ContextActionService:BindActionAtPriority(LIGHTS, function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			head = not head
			push()
		end
		return Enum.ContextActionResult.Sink
	end, false, PRIORITY, Enum.KeyCode.G, Enum.KeyCode.DPadUp)
	local values: Instance? = nil
	local function read(name: string): any
		local v = values and values:FindFirstChild(name)
		return if v and v:IsA("ValueBase") then (v :: any).Value else nil
	end
	local conn: RBXScriptConnection
	conn = RunService.Heartbeat:Connect(function()
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			ContextActionService:UnbindAction(LIGHTS)
			-- Parked: brake and reverse lights off; the headlights stay.
			brake, reverse = false, false
			push()
			return
		end
		if not values or not values.Parent then
			local face = interfaceOf(car)
			values = face and face:FindFirstChild("Values")
		end
		local b, g = read("Brake"), read("Gear")
		local braking = type(b) == "number" and b > KitTune.lamps.brakeOver
		local inReverse = type(g) == "number" and g < 0
		if braking ~= brake or inReverse ~= reverse then
			brake, reverse = braking, inReverse
			push()
		end
	end)
end

return KitLamps
