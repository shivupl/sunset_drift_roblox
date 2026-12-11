--!strict
-- Whether a car is lying on its side or its roof, for scoring: a capsize
-- ends the run (Scoring; the owner, 2026-12-11). Tilt alone is not enough.
-- The owner, the same day: "say it flips without touching the ground ... it
-- shuold only end when the entire top of side hits and slides". So a car
-- rolling through the air is still in its run; it has capsized once it is
-- tilted past the limit and its box is down on the ground.
--
-- Client (ScoreController's sample) and server (ScoreService) both ask this
-- of the same chassis box, so they end the run together.
local Capsize = {}

-- Degrees between the car's up and the world's: 0 upright, 90 on its side,
-- 180 on its roof.
function Capsize.tiltDeg(cf: CFrame): number
	return math.deg(math.acos(math.clamp(cf.UpVector.Y, -1, 1)))
end

-- How far the box's lowest point is under its centre, studs, as it lies.
function Capsize.reach(cf: CFrame, size: Vector3): number
	return (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y + math.abs(cf.LookVector.Y) * size.Z) / 2
end

-- True when the chassis is tilted `tiltLimitDeg` or more and there is ground
-- within `marginStuds` of its lowest point, straight under its centre.
-- The cars and `driver` (their character) are not ground.
function Capsize.lying(chassis: BasePart, tiltLimitDeg: number, marginStuds: number, driver: Model?): boolean
	local cf = chassis.CFrame
	if Capsize.tiltDeg(cf) < tiltLimitDeg then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = { chassis }
	local cars = workspace:FindFirstChild("Cars")
	if cars then
		table.insert(ignore, cars)
	end
	if driver then
		table.insert(ignore, driver)
	end
	params.FilterDescendantsInstances = ignore
	local down = Capsize.reach(cf, chassis.Size) + marginStuds
	return workspace:Raycast(cf.Position, Vector3.new(0, -down, 0), params) ~= nil
end

return Capsize
