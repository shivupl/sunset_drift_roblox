--!strict
-- The kit car's pretend gearbox (KitGearbox): what the sound and the HUD
-- show climbs through the gears like a regular car's.
local Shared = script.Parent.Parent
local KitGearbox = require(Shared.KitGearbox)
local KitTune = require(Shared.KitTune)

return function(t: any)
	local cfg = KitTune.gearbox
	t.ok(cfg ~= nil, "the kit cars have a pretend gearbox")
	if not cfg then
		return
	end
	for i = 2, #cfg.upKmh do
		t.ok(cfg.upKmh[i] > cfg.upKmh[i - 1], `gear {i} is changed up at a higher speed than gear {i - 1}`)
	end
	t.ok(cfg.topKmh > cfg.upKmh[#cfg.upKmh], "top gear runs past the last shift")
	t.ok(table.find(cfg.upKmh, 218) ~= nil, "one shift sits where the real car changes to third")

	-- A steady pull from rest: the gears come in order, the revs drop at
	-- each shift and never leave the range shown.
	local s = KitGearbox.new(cfg)
	local shifts, drops, lastGear, lastRpm = 0, 0, 1, s.rpm
	local inRange = true
	for i = 1, 60 * 30 do
		local kmh = i / (60 * 30) * 250
		KitGearbox.step(s, cfg, kmh, kmh, false, 1 / 60)
		if s.gear ~= lastGear then
			t.eq(s.gear, lastGear + 1, "gears come one at a time on the way up")
			shifts += 1
			lastGear = s.gear
		end
		if s.rpm < lastRpm - 1 then
			drops += 1
		end
		lastRpm = s.rpm
		inRange = inRange and s.rpm >= cfg.idleRpm and s.rpm <= cfg.redlineRpm
	end
	t.eq(shifts, #cfg.upKmh, "a pull to 250 km/h goes through every gear")
	t.ok(drops >= shifts, "the revs fall at each shift")
	t.ok(inRange, "the revs stay between idle and the redline")

	-- Near a shift point the gear does not hunt.
	local h = KitGearbox.new(cfg)
	local at = cfg.upKmh[2]
	KitGearbox.step(h, cfg, at + 1, at + 1, false, 1)
	local held = h.gear
	KitGearbox.step(h, cfg, at - 1, at - 1, false, 1)
	t.eq(h.gear, held, "dropping just under a shift speed keeps the gear")
	KitGearbox.step(h, cfg, at * cfg.downShare - 1, at * cfg.downShare - 1, false, 1)
	t.eq(h.gear, held - 1, "well under it changes down")

	-- Wheelspin lifts the revs, by no more than its cap.
	local a, b = KitGearbox.new(cfg), KitGearbox.new(cfg)
	for _ = 1, 600 do
		KitGearbox.step(a, cfg, 60, 60, false, 1 / 60)
		KitGearbox.step(b, cfg, 60, 200, false, 1 / 60)
	end
	t.ok(b.rpm > a.rpm and b.rpm - a.rpm <= cfg.spinMaxRpm + 1 and a.gear == b.gear, "spinning fronts raise the revs a little and do not change the gear")

	local n = KitGearbox.new(cfg)
	for _ = 1, 600 do
		KitGearbox.step(n, cfg, cfg.upKmh[2] - 2, 220, false, 1 / 60)
	end
	t.ok(n.rpm <= cfg.shiftRpm + 1, "spin just under a shift speed does not push the revs past the shift point")

	local r = KitGearbox.new(cfg)
	KitGearbox.step(r, cfg, 10, 10, true, 1 / 60)
	t.eq(r.gear, -1, "the kit in reverse shows reverse")
end
