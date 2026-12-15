--!strict
-- The arcade drive's laws on a flat 2D car: the accelerations it asks for,
-- integrated with no engine, springs or collisions. Studio is where the feel
-- is measured (TUNING.md); this pins what the laws promise.
local Arcade = require(script.Parent.Parent.VehicleSim.Arcade)
local CarConfig = require(script.Parent.Parent.CarConfig)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	-- Branch drive-test: these cases were written for drive-rework's main
	-- tune, which is the feel "Hajwala Control" here (ArcadeFeels.CONTROL
	-- over CarConfig.arcade, which is main's old hajwala tune again).
	local ArcadeFeelsControl = require(script.Parent.Parent.ArcadeFeels)
	local controlled = table.clone(CarConfig.arcade) :: any
	for k, v in ArcadeFeelsControl.CONTROL do
		controlled[k] = v
	end
	local cfg = controlled :: Arcade.Config

	-- A car at kmh heading along +x, run for seconds with fixed inputs per
	-- phase. Returns the nose angle (deg, + = right of the path) at the end
	-- of each phase and the largest seen.
	local function drive(kmh: number, phases: { { any } }): ({ number }, number)
		local st = Arcade.new()
		local heading = 0 -- rad, + = right
		local vx, vy = kmh / 3.6, 0 -- world, y = right
		local yawRate = 0 -- deg/s
		local dt = 1 / 60
		local ends = {}
		local biggest = 0
		for _, ph in phases do
			local inp = ph[2]
			for _ = 1, math.floor(ph[1] / dt + 0.5) do
				local fx, fy = math.cos(heading), math.sin(heading)
				local vLong = vx * fx + vy * fy
				local vLat = -vx * fy + vy * fx
				local out = Arcade.step(cfg, st, {
					throttle = inp.t or 0,
					steer = inp.s or 0,
					handbrake = inp.h == true,
					vLong = vLong,
					vLat = vLat,
					yawRateDeg = yawRate,
					lockDeg = 38,
					wheelbaseM = 2.7,
					gravity = 9.81,
					grounded = 1,
					dt = dt,
					courseDeg = math.deg(math.atan2(vy, vx)),
				})
				-- Hold the speed (the engine's job) so the laws alone are tested.
				local ax = out.longAccel * fx - out.latAccel * fy
				local ay = out.longAccel * fy + out.latAccel * fx
				vx += ax * dt
				vy += ay * dt
				yawRate += out.yawAccelDeg * dt
				heading += math.rad(yawRate) * dt
				biggest = math.max(biggest, math.abs(out.noseDeg))
				t.ok(out.latAccel == out.latAccel and out.yawAccelDeg == out.yawAccelDeg, "never NaN")
			end
			local fx, fy = math.cos(heading), math.sin(heading)
			table.insert(ends, -math.deg(math.atan2(-vx * fy + vy * fx, vx * fx + vy * fy)))
		end
		return ends, biggest
	end

	local _, gentle = drive(100, { { 2, { s = 0.4 } } })
	t.ok(gentle < cfg.slideStartDeg, `0.4 steer at 100 km/h is a clean turn (nose {gentle})`)

	local full = drive(100, { { 2, { s = 1, t = 1 } }, { 2, { s = 0 } } })
	-- (35 to 70 again since 2026-12-05, the main tune being hajwala's 55;
	-- 30 to 50 for the weave's 40.)
	t.ok(full[1] > 35 and full[1] < 70, `full lock at 100 km/h holds a slide (nose {full[1]})`)
	t.ok(math.abs(full[2]) < 5, `let go and it straightens (nose {full[2]})`)

	local flick = drive(100, { { 1.5, { s = 1, t = 1 } }, { 2, { s = -1, t = 1 } } })
	t.ok(flick[1] > 30 and flick[2] < -30, `the other way swings it across ({flick[1]} then {flick[2]})`)

	local _, spun = drive(80, { { 2, { s = 1, h = true } } })
	t.ok(spun > 150, `the lever with full lock brings it round (largest nose {spun})`)
	-- ...and all the way, at a spin's pace, not a swing's: lever and lock
	-- for 1.4 s and the nose is two thirds of the way round, as the old
	-- hajwala tune's is (-109 here; at the weave's swing pace it was at
	-- 200 degrees, and the 360 took a third longer); let go, and it lands
	-- nearer straight than the old tune's (37 out a second on). (Three
	-- quarters round and within 8 while the nose was quicker, 2026-12-05:
	-- the owner found that "to snappy".)
	local round = drive(80, { { 1.4, { s = 1, h = true, t = 0.5 } }, { 1, { s = 0, t = 0.5 } } })
	t.ok(round[1] > -125 and round[1] < 0, `the lever's spin is two thirds round in 1.4 s (nose {round[1]}: -120 is 240 round)`)
	t.ok(math.abs(round[2]) < 30, `the lever's spin lands nearer straight than the old tune's (nose {round[2]} a second after letting go)`)

	local still = Arcade.step(cfg, Arcade.new(), {
		throttle = 0,
		steer = 1,
		handbrake = true,
		vLong = 0,
		vLat = 0,
		yawRateDeg = 0,
		lockDeg = 38,
		wheelbaseM = 2.7,
		gravity = 9.81,
		grounded = 1,
		dt = 1 / 60,
		courseDeg = 0,
	})
	t.near(still.yawAccelDeg, 0, 1e-9, "parked, the lever and the wheel do not spin it")
	t.ok(not still.drifting, "parked is not a slide")

	-- The laws alone at highway speed (written for the weave, 2026-11-27, now
	-- a removed feel). `sample` runs fixed inputs and returns the nose angle, the
	-- distance gone sideways (m, + = right) and the yaw rate every frame.
	type Sample = { t: number, nose: number, y: number, yaw: number }
	local function sample(c: Arcade.Config, kmh: number, phases: { { any } }, frame: number?): { Sample }
		local st = Arcade.new()
		local heading, vx, vy, yawRate, y, now = 0, kmh / 3.6, 0, 0, 0, 0
		local dt = frame or 1 / 60
		local out: { Sample } = {}
		for _, ph in phases do
			for _ = 1, math.floor(ph[1] / dt + 0.5) do
				local fx, fy = math.cos(heading), math.sin(heading)
				local o = Arcade.step(c, st, {
					throttle = 1,
					steer = ph[2],
					handbrake = false,
					vLong = vx * fx + vy * fy,
					vLat = -vx * fy + vy * fx,
					yawRateDeg = yawRate,
					lockDeg = 38,
					wheelbaseM = 2.7,
					gravity = 9.81,
					grounded = 1,
					dt = dt,
					courseDeg = math.deg(math.atan2(vy, vx)),
				})
				vx += (o.longAccel * fx - o.latAccel * fy) * dt
				vy += (o.longAccel * fy + o.latAccel * fx) * dt
				-- The engine holds the speed, as the clips' cars do.
				local sp = math.sqrt(vx * vx + vy * vy)
				vx, vy = vx / sp * kmh / 3.6, vy / sp * kmh / 3.6
				yawRate += o.yawAccelDeg * dt
				heading += math.rad(yawRate) * dt
				y += vy * dt
				now += dt
				table.insert(out, { t = now, nose = o.noseDeg, y = y, yaw = yawRate })
			end
		end
		return out
	end
	local function at(samples: { Sample }, seconds: number): Sample
		return samples[math.clamp(math.floor(seconds * 60 + 0.5), 1, #samples)]
	end
	local function r(n: number): number
		return math.floor(n * 10 + 0.5) / 10
	end

	-- The phone's arrows: 4.5/s out, 8/s back.
	local function ramped(presses: { { number } }, total: number): { { any } }
		local out: { { any } } = {}
		local s, dt = 0, 1 / 60
		for i = 1, math.floor(total / dt) do
			local now, want = i * dt, 0
			for _, p in presses do
				if now >= p[1] and now < p[2] then
					want = p[3]
				end
			end
			local back = math.abs(want) < math.abs(s) or want * s < 0
			local rate = if back then 8 else 4.5
			s += math.clamp(want - s, -rate * dt, rate * dt)
			table.insert(out, { dt, s })
		end
		return out
	end
	-- A slow phone: the main tune at 20 and at 12 frames a second (the sim
	-- steps once a frame) still swings and lands, not a spin. (Run on the
	-- weave until the owner narrowed the feels to the three hajwala ones,
	-- 2026-12-05.)
	for _, fps in { 20, 12 } do
		local slow = sample(cfg, 150, { { 1.2, -1 }, { 1.2, 1 }, { 1.2, -1 }, { 1.2, 1 }, { 2, 0 } }, 1 / fps)
		local furthest, last = 0, slow[#slow]
		for _, smp in slow do
			furthest = math.max(furthest, math.abs(smp.nose))
		end
		t.ok(furthest < 75, `main at {fps} frames a second: the nose never goes far past its slide (went to {r(furthest)})`)
		t.ok(math.abs(last.nose) < 5, `main at {fps} frames a second: let go, it is straight (nose {r(last.nose)})`)
	end

	-- The tune before the weave is the feel "hajwala", number for number:
	-- what the main tune was pinned to still holds for it.
	-- (On drive-test it is CarConfig.arcade itself, the feel "Main".)
	local oldHeld = sample(CarConfig.arcade :: Arcade.Config, 100, { { 2, 1 }, { 2, -1 }, { 2, 0 } })
	t.ok(at(oldHeld, 2).nose > 45 and at(oldHeld, 2).nose < 70, `hajwala feel: full lock holds its 55 degree slide (nose {r(at(oldHeld, 2).nose)})`)
	t.ok(at(oldHeld, 4).nose < -45, `hajwala feel: and swings it across (nose {r(at(oldHeld, 4).nose)})`)
	t.ok(math.abs(at(oldHeld, 6).nose) < 5, `hajwala feel: and straightens (nose {r(at(oldHeld, 6).nose)})`)

	-- The main tune since 2026-12-05: hajwala with more control (the owner:
	-- "i want the old hajwala feel i had before this with more control").
	-- Its 55 degree slide, but a tap is answered and done: a 0.6 s press on
	-- the phone's arrow and the car stops turning once the slide is over
	-- (the old tune went on from 7.4 to 10.8 degrees), straight by 2 s.
	-- (By 1.3 s while the nose was quicker; the owner found that "to
	-- snappy", and at the old tune's nose pace it eases out as that did.)
	local mainHeld = sample(cfg, 150, { { 2.5, 1 } })
	t.ok(at(mainHeld, 2).nose > 50 and at(mainHeld, 2).nose < 60, `main: full lock holds hajwala's 55 degree slide (nose {r(at(mainHeld, 2).nose)})`)
	local mainTap = sample(cfg, 150, ramped({ { 0, 0.6, 1 } }, 3))
	local function pathAt(s: { Sample }, seconds: number): number
		local a, b = at(s, seconds - 0.1), at(s, seconds)
		return math.deg(math.asin(math.clamp((b.y - a.y) / (150 / 3.6 * 0.1), -1, 1)))
	end
	local turnedOn = pathAt(mainTap, 3) - pathAt(mainTap, 1)
	t.ok(math.abs(turnedOn) < 1.5, `main: a tap's turn is done once its slide is (the path moved {r(turnedOn)} degrees after 1 s)`)
	t.ok(math.abs(at(mainTap, 2).nose) < 3, `main: and its slide is straight by 2 s (nose {r(at(mainTap, 2).nose)})`)

	-- Every feel only names arcade keys that exist, with the type the main
	-- tune gives them: a typo would merge in silently and do nothing.
	local ArcadeFeels = require(script.Parent.Parent.ArcadeFeels)
	t.ok(ArcadeFeels.feels.control ~= nil, "Hajwala Control, TANTEEL's feel, is defined")
	for id, feel in ArcadeFeels.feels do
		for section, values in feel.over do
			t.ok(section == "arcade" or section == "camera" or section == "physical", `feel {id} only changes arcade, camera and physical (found {section})`)
			if section == "physical" then
				-- The physical drive's feels (Physical.luau): its keys only.
				for k, v in values do
					t.ok(type((CarConfig.physical :: any)[k]) == type(v), `feel {id}: physical.{k} exists and is a {type(v)}`)
				end
			elseif section == "arcade" then
				for k, v in values do
					t.ok(type((cfg :: any)[k]) == type(v), `feel {id}: arcade.{k} exists and is a {type(v)}`)
				end
			else
				-- The camera: profiles' numbers only, each one that exists.
				for k, profiles in values do
					t.ok(k == "profiles", `feel {id}: camera changes profiles only (found {k})`)
					for name, numbers in profiles do
						local profile = (CarConfig.camera.profiles :: any)[name]
						t.ok(profile ~= nil, `feel {id}: camera profile {name} exists`)
						for field, v in numbers do
							t.ok(type(profile[field]) == type(v), `feel {id}: camera.profiles.{name}.{field} exists and is a {type(v)}`)
						end
					end
				end
			end
		end
	end
	t.ok(ArcadeFeels.resolve("nope") == "main" and ArcadeFeels.resolve(nil) == "main", "an unknown feel is the main one")
end
