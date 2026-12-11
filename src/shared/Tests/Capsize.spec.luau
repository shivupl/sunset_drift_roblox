--!strict
local Capsize = require(script.Parent.Parent.Capsize)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	t.near(Capsize.tiltDeg(CFrame.Angles(0, 1, 0)), 0, 1e-4, "upright is no tilt")
	t.near(Capsize.tiltDeg(CFrame.Angles(0, 0, math.rad(90))), 90, 1e-4, "on its side is 90 of tilt")
	t.near(Capsize.tiltDeg(CFrame.Angles(0, 0, math.rad(180))), 180, 1e-4, "on its roof is 180 of tilt")
	-- The box's lowest point under its centre, as it lies
	local size = Vector3.new(6, 4, 16)
	t.near(Capsize.reach(CFrame.new(), size), 2, 1e-4, "upright: half its height")
	t.near(Capsize.reach(CFrame.Angles(0, 0, math.rad(90)), size), 3, 1e-4, "on its side: half its width")
	t.near(Capsize.reach(CFrame.Angles(0, 0, math.rad(180)), size), 2, 1e-4, "on its roof: half its height")
	t.near(Capsize.reach(CFrame.Angles(math.rad(90), 0, 0), size), 8, 1e-4, "on its nose: half its length")
end
