--!strict
-- A car whose body was built before all of its meshes had come (a slow
-- connection, a fetch that failed) is given the rest when they are here. A
-- piece that is missing is left off meanwhile: until 2026-12-28 a plain box
-- stood in its place, and stayed there (the owner: "when the vehicle previews
-- load for some of the cars ther are these blocks that sometimes show up").
--
-- The body is built again whole, not piece by piece: what dresses it
-- (CarCosmetics, CarKit, CarLamps, SteeringWheels, the kit car's copy) knows a
-- new body, and not a piece that joins an old one.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarLamps = require(Shared:WaitForChild("CarLamps"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local PreloadConfig = require(Shared:WaitForChild("PreloadConfig"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local CarCosmetics = require(script.Parent:WaitForChild("CarCosmetics"))

local LateBody = {}

-- Sees to `model`'s body until it is whole or the car is gone. Does not yield.
-- `rebuilt`: told each time it has been built again (the garage measures it).
function LateBody.follow(model: Model, carId: string?, rebuilt: (() -> ())?)
	local first = model:FindFirstChild(VehicleRig.BODY)
	if not first or not first:GetAttribute(BodyBuilder.SHORT) then
		return
	end
	local entry = ConfigLoader.entry(carId)
	task.spawn(function()
		local body: Instance = first
		while true do
			task.wait(PreloadConfig.lateSeconds)
			if not model:IsDescendantOf(game) then
				return
			end
			BodyBuilder.preload(entry, PreloadConfig.viewMeshSeconds)
			if not model:IsDescendantOf(game) or model:FindFirstChild(VehicleRig.BODY) ~= body then
				return
			end
			local left = BodyBuilder.missing(entry)
			if left < (body:GetAttribute(BodyBuilder.SHORT) :: number? or 0) then
				local ok, err = pcall(function()
					body:Destroy()
					-- (No wait of its own: with some meshes still on their way the
					-- car stood there without any body for it, up to 10 s.)
					body = BodyBuilder.mount(model, ConfigLoader.forCar(carId), entry, 0)
					-- (CarKit does this for a car with a street kit only: on the
					-- others the lamps stayed with the old body's lenses, dark.)
					CarLamps.refresh(model)
					CarLamps.apply(model)
					CarCosmetics.refit(model)
					if rebuilt then
						rebuilt()
					end
				end)
				if not ok then
					warn(`[LateBody] {model.Name} ({carId}): {err}`)
					return
				end
			end
			if left == 0 then
				return
			end
		end
	end)
end

return LateBody
