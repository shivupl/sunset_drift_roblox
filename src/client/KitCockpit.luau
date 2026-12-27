--!strict
-- The driver's seat of a kit car, for its first-person view (KitCamera).
--
-- A kit car wears a copy of one of our cars' bodies (client KitCar's dress),
-- every piece where it sits in ours. So our own first person carries over
-- whole: the eye at that car's CarCockpits spot, its steering wheel turning,
-- the driver's arms on the rim. The owner, 2026-12-13: "see if you can add a
-- first person view for this that works just as good as our last one did
-- for my own drive modes". A car of ours with no cabin (no CarCockpits
-- entry) has no first person here either.
--
-- `fit` is called once by the dress, while our car still stands beside the
-- kit car: it notes where our car's body mount and chassis land in the kit
-- seat's space, and swaps the copied wheel pieces onto Welds that can turn
-- (as SteeringWheels does for our cars).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CarCockpits = require(Shared:WaitForChild("CarCockpits"))

local KitCockpit = {}

export type Fitted = {
	carId: string,
	cockpit: CarCockpits.Cockpit,
	seat: BasePart,
	shell: Instance,
	-- Our car's body mount and chassis turn, in the kit seat's space.
	mountInSeat: CFrame,
	cabinInSeat: CFrame,
	-- Studs per metre of the cockpit's numbers on this car.
	f: number,
	pivot: Vector3, -- the steering column, in the seat's space
	axis: Vector3,
	welds: { { weld: Weld, base: CFrame } },
	car: Instance,
	-- A front wheel's steering gyro (what the tyres are asked to point at)
	-- and the base it turns from. Looked for when the wheel is turned, not
	-- when the cabin is fitted: the kit makes them a moment after its car
	-- appears, so at fitting they were not there yet, the rim's angle stayed
	-- 0 and the hands never moved (owner 2026-12-13: "the hands dont move").
	gyro: BodyGyro?,
	base: BasePart?,
	wheelDeg: number,
}

local fitted: { [Instance]: Fitted } = {}

-- onKit: takes a place on our car to the same place on the kit car, whose
-- copy of the body is `size` times ours (a mode's trueSizeLook).
function KitCockpit.fit(car: Instance, shell: Instance, seat: BasePart, ours: Model, onKit: (CFrame) -> CFrame, size: number)
	local carId = ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	local cockpit = CarCockpits.of(if type(carId) == "string" then carId else nil)
	if not cockpit or type(carId) ~= "string" then
		return
	end
	local ok, handles = pcall(VehicleRig.handles, ours)
	if not ok then
		return
	end
	local cfg = ConfigLoader.forCar(carId)
	local f = VehicleRig.scaleOf(ConfigLoader.entry(carId)) / cfg.units.metersPerStud * size
	local mountInSeat = seat.CFrame:ToObjectSpace(onKit(handles.bodyMount.WorldCFrame))
	local cabinInSeat = seat.CFrame:ToObjectSpace(onKit(handles.chassis.CFrame)).Rotation
	local welds = {}
	local pivot, axis = Vector3.zero, Vector3.zAxis
	local wheel = cockpit.wheel
	if wheel then
		local p, a = wheel.pivotM, wheel.axis
		pivot = mountInSeat * Vector3.new(p[1] * f, p[2] * f, p[3] * f)
		axis = mountInSeat:VectorToWorldSpace(Vector3.new(a[1], a[2], a[3]).Unit)
		for _, name in wheel.pieces do
			local part = shell:FindFirstChild(name)
			-- (KitCar hangs the body's pieces so, from the part that sways.)
			local held = part and part:FindFirstChild("BodyWeld")
			if part and part:IsA("BasePart") and held and held:IsA("Weld") then
				local base = held.C0
				local weld = Instance.new("Weld")
				weld.Name = "SteeringWeld"
				weld.Part0 = held.Part0
				weld.Part1 = part
				weld.C0 = base
				weld.Parent = part
				held:Destroy()
				table.insert(welds, { weld = weld, base = base })
			end
		end
	end
	fitted[car] = {
		carId = carId,
		cockpit = cockpit,
		seat = seat,
		shell = shell,
		mountInSeat = mountInSeat,
		cabinInSeat = cabinInSeat,
		f = f,
		pivot = pivot,
		axis = axis,
		welds = welds,
		car = car,
		gyro = nil,
		base = nil,
		wheelDeg = 0,
	}
	car.AncestryChanged:Connect(function()
		if not car:IsDescendantOf(workspace) then
			fitted[car] = nil
		end
	end)
end

function KitCockpit.of(car: Instance): Fitted?
	return fitted[car]
end

-- Turns the steering wheel with the front tyres: their angle over lockDeg,
-- times turnDeg (the wheel turn picked in SETTINGS). Returns the rim's
-- angle, degrees, + = right, for the arms.
function KitCockpit.steer(c: Fitted, lockDeg: number, turnDeg: number): number
	if not c.gyro or not c.base or not c.gyro.Parent then
		local wheels = c.car:FindFirstChild("Wheels")
		local front = wheels and wheels:FindFirstChild("FL")
		local arm = front and front:FindFirstChild("Arm")
		local g = arm and arm:FindFirstChild("Steer")
		local b = front and front:FindFirstChild("Base")
		if g and g:IsA("BodyGyro") and b and b:IsA("BasePart") then
			c.gyro, c.base = g, b
		end
	end
	local gyro, base = c.gyro, c.base
	if not gyro or not base then
		return 0
	end
	-- KitCounterSteer: the gyro is the wheel's base turned by -steer.
	local _, yaw = base.CFrame:ToObjectSpace(gyro.CFrame):ToOrientation()
	local deg = math.clamp(-math.deg(yaw) / math.max(lockDeg, 1), -1, 1) * turnDeg
	if math.abs(deg - c.wheelDeg) < 0.2 then
		return c.wheelDeg
	end
	c.wheelDeg = deg
	local turn = CFrame.new(c.pivot) * CFrame.fromAxisAngle(c.axis, -math.rad(deg)) * CFrame.new(-c.pivot)
	for _, w in c.welds do
		w.weld.C0 = turn * w.base
	end
	return deg
end

return KitCockpit
