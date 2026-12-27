--!strict
-- A car standing still, built on this client alone: the garage's on its
-- turntable and its lift, the dealership's, and the ones the pictures of your
-- own cars are taken of (client UI/OwnCar). With what a car of yours wears:
-- its saved look and its plate. (Out of GarageView 2026-12-28, for those
-- pictures.)
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarLook = require(Shared:WaitForChild("CarLook"))

local player = Players.LocalPlayer

local StandingCar = {}

function StandingCar.inert(p: BasePart)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
end

-- A client-only car standing with its car-space origin (the ground under
-- the middle, RIG_SPEC) at `at`, nose along at's LookVector. The rig holds
-- only what VehicleRig.handles asks for, all inert: an anchored chassis the
-- body is welded to, the hubs where the wheels rest, and a disabled seat,
-- prompt and actuators. Nothing here simulates.
function StandingCar.build(carId: string, name: string, at: CFrame, parent: Instance, seconds: number?): Model
	local cfg = ConfigLoader.forCar(carId)
	local entry = ConfigLoader.entry(carId)
	local s = cfg.units.metersPerStud
	local size = cfg.body.bodySize
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute(VehicleRig.CAR_ID_ATTRIBUTE, carId)
	local rig = Instance.new("Model")
	rig.Name = VehicleRig.RIG
	rig.Parent = model

	local mountM = VehicleRig.bodyMountM(cfg)
	local chassis = Instance.new("Part")
	chassis.Name = VehicleRig.CHASSIS
	chassis.Size = Vector3.new(size[3], size[2], size[1]) / s
	StandingCar.inert(chassis)
	chassis.Anchored = true
	chassis.CFrame = at * CFrame.new(-mountM / s)
	chassis.Parent = rig
	model.PrimaryPart = chassis

	local bodyMount = Instance.new("Attachment")
	bodyMount.Name = VehicleRig.BODY_MOUNT
	bodyMount.Position = mountM / s
	bodyMount.Parent = chassis

	for _, w in VehicleRig.WHEELS do
		local ray = Instance.new("Attachment")
		ray.Name = VehicleRig.rayOriginName(w.name)
		ray.Position = VehicleRig.rayOriginM(cfg, w) / s
		ray.Parent = chassis
		-- The wheel at rest on the ground: the car-space wheel centre.
		local hubOffset = CFrame.new((mountM + VehicleRig.wheelCentreCarM(cfg, w)) / s)
		local hub = Instance.new("Part")
		hub.Name = VehicleRig.hubName(w.name)
		hub.Size = Vector3.one * 0.4
		StandingCar.inert(hub)
		hub.CFrame = chassis.CFrame * hubOffset
		hub.Parent = rig
		local wheelMount = Instance.new("Attachment")
		wheelMount.Name = VehicleRig.WHEEL_MOUNT
		wheelMount.Parent = hub
		local weld = Instance.new("Weld")
		weld.Name = VehicleRig.WHEEL_WELD
		weld.Part0 = chassis
		weld.Part1 = hub
		weld.C0 = hubOffset
		weld.Parent = hub
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = VehicleRig.SEAT
	seat.Size = Vector3.one
	StandingCar.inert(seat)
	seat.Disabled = true
	seat.CFrame = chassis.CFrame
	seat.Parent = rig
	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = seat

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = VehicleRig.PROMPT
	prompt.Enabled = false
	prompt.Parent = chassis
	local force = Instance.new("VectorForce")
	force.Name = VehicleRig.FORCE
	force.Enabled = false
	force.Parent = chassis
	local torque = Instance.new("Torque")
	torque.Name = VehicleRig.TORQUE
	torque.Enabled = false
	torque.Parent = chassis

	model.Parent = parent
	BodyBuilder.mount(model, cfg, entry, seconds)
	return model
end

-- The car of yours out in the world, if one is.
function StandingCar.mine(): Model?
	local cars = Workspace:FindFirstChild("Cars")
	if not cars then
		return nil
	end
	for _, m in cars:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("OwnerUserId") == player.UserId then
			return m
		end
	end
	return nil
end

-- The saved look for this car as the server last sent it: the spawned car's
-- own Look when it is this car, else the profile's Looks.
function StandingCar.savedLook(carId: string): CarLook.Look
	local car = StandingCar.mine()
	if car and car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) == carId then
		return CarLook.decode(car:GetAttribute(CarLook.ATTRIBUTE))
	end
	local raw = player:GetAttribute("Looks")
	if type(raw) ~= "string" then
		return {}
	end
	local ok, looks = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(looks) ~= "table" then
		return {}
	end
	-- The server already dropped anything not owned.
	return CarLook.clean(looks[carId], function(_: string): boolean
		return true
	end)
end

-- The plate this car would carry (PlateService.plateFor, read from the
-- replicated attributes).
function StandingCar.plateFor(carId: string): string?
	local car = StandingCar.mine()
	if car and car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) == carId then
		local p = car:GetAttribute("Plate")
		return if type(p) == "string" then p else nil
	end
	local chosen = StandingCar.savedLook(carId).plate
	local owned = player:GetAttribute("Plates")
	if type(chosen) == "string" and type(owned) == "string" and table.find(string.split(owned, ","), chosen) then
		return chosen
	end
	local equipped = player:GetAttribute("PlateEquipped")
	if type(equipped) == "string" and equipped ~= "" then
		return equipped
	end
	local default = player:GetAttribute("PlateDefault")
	return if type(default) == "string" then default else nil
end

return StandingCar
