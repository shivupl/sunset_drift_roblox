--!strict
-- The engine's ladder and sums (EngineSounds, EngineMix), the kit car's revs
-- (KitRevs) and the tyres' levels (TyreSounds).
local Shared = script.Parent.Parent
local EngineSounds = require(Shared.EngineSounds)
local EngineMix = require(Shared.EngineMix)
local KitRevs = require(Shared.KitRevs)
local KitTune = require(Shared.KitTune)
local TyreSounds = require(Shared.TyreSounds)

return function(t: any)
	local set = EngineSounds.engine
	for side, ladder in { on = set.on, off = set.off } :: { [string]: { EngineSounds.Loop } } do
		t.ok(#ladder >= 3, `{side} has at least three recordings`)
		for i, loop in ladder do
			t.ok(loop.rms > 0, `{side} {i} has a measured level`)
			t.ok(i == 1 or loop.rpm > ladder[i - 1].rpm, `{side} {i} is higher than the one before`)
			t.ok(i == 1 or loop.rpm / ladder[i - 1].rpm <= 2.25, `{side} {i} is not far over the one before`)
			t.ok(loop.rpm < 5500, `{side} {i} is not one of the whining high ones`)
		end
	end

	-- The pair sums to one in power everywhere, ends included, and the level
	-- that comes out climbs without a step.
	local out = {}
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
	t.ok(even, "two neighbours always sum to one")
	t.ok(smooth, "no jump in level up the revs")
	EngineMix.volumes(set, 4955, 0, 1, out)
	t.ok(out[set.on[4].id] == nil or out[set.on[4].id] < 1e-6, "off the gas the on-gas recordings are silent")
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
	t.near(TyreSounds.gain(nil), 1, 1e-6, "the tyres' volume unmoved is the levels as set")
	t.near(TyreSounds.gain(1), 2, 1e-6, "all the way up is twice that")
	t.near(TyreSounds.gain(0), 0, 1e-6, "and all the way down is silent")
	for n, set in TyreSounds.sets do
		local got, at = TyreSounds.set(n)
		t.ok(got == set and at == n, `tyre sound {n} is the one picked`)
		t.ok(set.scrub.rms > 0 and set.scrub.level > 0 and set.scrub.level < 0.074, `{set.name} stays under the engine`)
	end
	local _, first = TyreSounds.set(nil)
	t.ok(first == 1 and select(2, TyreSounds.set(99)) == 1, "nothing picked is the first")
end
