--!strict
-- The kit car's swing (KitSwing): never a wall. The owner, 2026-12-23:
-- "brick wall before 360 window and then if i turn past that stop- then it
-- autoflings me into the 360".
local Shared = script.Parent.Parent
local KitSwing = require(Shared.KitSwing)
local KitTune = require(Shared.KitTune)

return function(t: any)
	local cfg = KitTune.swing
	local dt = 1 / 60
	local before = KitSwing.keep(cfg, -180, 1, 0, dt)
	local worst, least = 0, 1
	for deg = -179, 180 do
		local k = KitSwing.keep(cfg, deg, 1, 0, dt)
		worst = math.max(worst, math.abs(k - before))
		least = math.min(least, k)
		before = k
	end
	t.ok(worst < 0.002, "one more degree of slide never changes the turning by a step")
	t.ok(least > 0.9, "no angle stops the car: over nine tenths of the turning is kept each frame")
	t.near(KitSwing.keep(cfg, 180, 1, 0, dt), 1, 1e-6, "going backwards nothing is taken")
	t.eq(KitSwing.keep(cfg, 60, -1, 0, dt), 1, "a slide closing is left alone")
	t.near(KitSwing.keep(cfg, 70, 1, 0, dt), KitSwing.keep(cfg, -70, -1, 0, dt), 1e-9, "left and right are the same")
	local free, half, full = KitSwing.keep(cfg, 90, 1, 0, dt), KitSwing.keep(cfg, 90, 1, -0.5, dt), KitSwing.keep(cfg, 90, 1, -1, dt)
	t.ok(free < half and half < full, "an arrow held into the turn eases it off by degrees, not at once")
	t.near(KitSwing.keep(cfg, 90, 1, 1, dt), free, 1e-9, "an arrow against the slide is as none")
	t.ok(KitTune.limiter.holdRpm > KitTune.modes.loose16Swing.tune.ShiftRPM and KitTune.limiter.holdRpm < KitTune.modes.loose16Swing.tune.Redline, "the wheels are held between the shift and the redline")
	t.ok(KitTune.steerStopDeg > 45 and KitTune.steerStopDeg < 90, "the steering's stop is clear of any angle the wheels are asked for")
end
