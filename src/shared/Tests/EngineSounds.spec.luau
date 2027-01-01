--!strict
-- The engines' ladders and sums (EngineSounds, EngineMix), who has which, the kit car's revs
-- (KitRevs) and the tyres' levels (TyreSounds).
local Shared = script.Parent.Parent
local CarCatalog = require(Shared.CarCatalog)
local EngineSounds = require(Shared.EngineSounds)
local EngineMix = require(Shared.EngineMix)
local KitRevs = require(Shared.KitRevs)
local KitTune = require(Shared.KitTune)
local TyreSounds = require(Shared.TyreSounds)

return function(t: any)
	-- Every car has an engine, and no two the same one (the owner, 2027-01-02:
	-- "have their own/different engine noise"), but the Kabris, which has the
	-- Altema's by their word.
	local whose: { [string]: string } = {}
	for id in CarCatalog.cars do
		local name = EngineSounds.cars[id]
		-- The old Kamri is not for sale or drivable; it has the default.
		if id == "kabris" then
			t.ok(name == EngineSounds.cars.altema, "the Kabris has the Altema's engine")
		elseif id ~= "kamri" then
			t.ok(name ~= nil and EngineSounds.sets[name] ~= nil, `{id} has an engine`)
			t.ok(name == nil or whose[name] == nil, `{id} does not share {whose[name or ""]}'s`)
			if name then
				whose[name] = id
			end
		end
	end
	for id in EngineSounds.cars do
		t.ok(CarCatalog.cars[id] ~= nil, `{id} is a car`)
	end
	t.ok(EngineSounds.forCar("kamri07") == EngineSounds.sets.four, "the Kamri keeps the owner's own pick")
	t.ok(EngineSounds.forCar(nil) == EngineSounds.sets.four, "a car without an id gets it too")

	-- No recording is in two engines.
	local inSet: { [string]: string } = {}
	for name, set in EngineSounds.sets do
		for side, ladder in { on = set.on, off = set.off } :: { [string]: { EngineSounds.Loop } } do
			t.ok(#ladder >= 3, `{name} {side} has at least three recordings`)
			t.ok(ladder[1].rpm <= 1700, `{name} {side} reaches down to idle`)
			t.ok(ladder[#ladder].rpm >= (if side == "on" then 3900 else 3500), `{name} {side} reaches up`)
			for i, loop in ladder do
				t.ok(inSet[loop.id] == nil or inSet[loop.id] == name, `{name} {side} {i} is its own`)
				inSet[loop.id] = name
				t.ok(loop.region == nil or loop.region.Max - loop.region.Min > 1, `{name} {side} {i} loops most of itself`)
				t.ok(loop.rms > 0, `{name} {side} {i} has a measured level`)
				t.ok(i == 1 or loop.rpm > ladder[i - 1].rpm, `{name} {side} {i} is higher than the one before`)
				t.ok(i == 1 or loop.rpm / ladder[i - 1].rpm <= 3.1, `{name} {side} {i} is not far over the one before`)
			end
		end
	end

	-- The pair sums to one in power everywhere, ends included, and the level
	-- that comes out climbs without a step.
	local out = {}
	for name, set in EngineSounds.sets do
		local last: number? = nil
		local even, smooth = true, true
		for rpm = 600, 7200, 20 do
			local _, a, _, b = EngineMix.pair(set.on, rpm)
			even = even and math.abs(a * a + b * b - 1) < 1e-6
			EngineMix.volumes(set, rpm, 1, (rpm - 900) / 5900, out)
			local power, n = 0, 0
			for id, v in out do
				n += 1
				for _, l in set.on do
					if l.id == id then
						power += (v * l.rms) ^ 2
					end
				end
			end
			local loud = math.sqrt(power)
			smooth = smooth and n <= 4 and (last == nil or math.abs(loud - last) < 0.002)
			last = loud
		end
		t.ok(even, `{name}: two neighbours always sum to one`)
		t.ok(smooth, `{name}: no jump in level up the revs`)
		local top = set.on[#set.on]
		EngineMix.volumes(set, top.rpm, 0, 1, out)
		-- (A kind with one ladder plays it on both sides.)
		t.ok(set.on == set.off or (out[top.id] or 0) < 1e-6, `{name}: off the gas the on-gas recordings are silent`)
	end
	t.near(EngineMix.driveGain(0), 1, 1e-6, "no distortion, no change")

	-- The kit car's revs.
	local box = KitTune.gearbox
	local cfg = KitRevs.config
	if box then
		local function run(s: KitRevs.State, seconds: number, rpm: number, gas: number, deg: number, kmh: number): number
			local r = 0
			for _ = 1, math.floor(seconds * 60) do
				r = KitRevs.step(s, cfg, rpm, gas, deg, kmh, box.redlineRpm, 1 / 60)
			end
			return r
		end
		local s = KitRevs.new()
		t.near(run(s, 1, 3000, 1, 0, 100), 3000, 1, "straight on the road the revs are the gearbox's")
		local held = run(s, 1, 3000, 1, 45, 90)
		t.ok(held > 5800 and held < 6500, "the gas in a slide holds them high")
		local dropped = run(s, 0.25, 3000, 0, 45, 90)
		t.ok(dropped < held - 900 and dropped > 3000, "letting go drops them, not at once")
		t.near(run(s, 2, 3000, 0, 45, 90), 3000, 1, "and they settle on the road's")
		t.ok(run(s, 1, 900, 1, 0, 0) > 3800, "pulling away they flare")
		t.near(run(s, 2, 900, 0, 0, 0), 900, 1, "and idle again")
		t.ok(run(s, 2, 6700, 1, 100, 200) <= box.redlineRpm, "never over the redline")
	end

	-- The tyres.
	local a, b, c = TyreSounds.levels(4, 120, 0, false)
	t.ok(a == 0 and b == 0 and c == 0, "straight and gripping is silent")
	a, b = TyreSounds.levels(20, 60, 0, false)
	t.ok(a > 0 and b == 0, "a small slide only scrubs")
	a, b = TyreSounds.levels(60, 120, 0, false)
	t.ok(a > 0.95 and b > 0.95, "a big one squeals too")
	a = TyreSounds.levels(178, 60, 0, false)
	t.ok(a == 0, "rolling backwards is quiet")
	a, b, c = TyreSounds.levels(50, 90, 0, true)
	t.ok(a == 0 and b == 0 and c > 0.9, "sand sounds like sand")
	t.near(TyreSounds.gain(0.5), 1, 1e-6, "the tyres' volume at half is the levels as set")
	t.near(TyreSounds.gain(nil), 1.4, 1e-6, "unmoved it stands at 70%, which is louder than half")
	t.near(TyreSounds.gain(1), 2, 1e-6, "all the way up is twice that")
	t.near(TyreSounds.gain(0), 0, 1e-6, "and all the way down is silent")
	t.ok(TyreSounds.scrub.level * TyreSounds.gain(nil) < 0.074, "unmoved the tyres stay under the engine")
	t.ok(TyreSounds.squeal.level < TyreSounds.scrub.level, "the shrill half is the smaller one")
end
