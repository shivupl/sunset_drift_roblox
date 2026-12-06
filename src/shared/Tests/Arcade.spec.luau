--!strict
-- The arcade drive's laws on a flat 2D car: the accelerations it asks for,
-- integrated with no engine, springs or collisions. Studio is where the feel
-- is measured (TUNING.md); this pins what the laws promise.
local Arcade = require(script.Parent.Parent.VehicleSim.Arcade)
local CarConfig = require(script.Parent.Parent.CarConfig)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	local cfg = CarConfig.arcade :: Arcade.Config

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
	-- for 1.4 s and the nose is three quarters of the way round (at the
	-- swing's pace it was at 200 degrees, and the 360 took a third longer);
	-- let go, and it is back in front and settled a second on.
	local round = drive(80, { { 1.4, { s = 1, h = true, t = 0.5 } }, { 1, { s = 0, t = 0.5 } } })
	t.ok(round[1] > -90 and round[1] < 0, `the lever's spin is three quarters round in 1.4 s (nose {round[1]}: -90 is 270 round)`)
	t.ok(math.abs(round[2]) < 8, `the lever's spin finishes its turn (nose {round[2]} a second after letting go)`)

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

	-- The weave (2026-11-27, read again 2026-11-28): what the owner's clips timed at, frame by frame
	-- (ig_vids; TUNING.md "arcade"), as the laws alone give it at the clips'
	-- 150 km/h. `sample` runs fixed inputs and returns the nose angle, the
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

	-- Hold right 1.5 s, hold left 2 s, let go 1.2 s.
	-- The weave is a feel since 2026-12-05 (the main tune went back to
	-- hajwala, with more control): what it was timed at still holds for it.
	local weave = table.clone(cfg) :: any
	for k, v in require(script.Parent.Parent.ArcadeFeels).feels.weave.over.arcade do
		weave[k] = v
	end
	local w = sample(weave, 150, { { 1.5, 1 }, { 2, -1 }, { 1.2, 0 } })
	-- The slide (2026-11-28; 34 since 2026-12-05, 40 before): held at its
	-- angle, most of it in half a second, no slow opening after that.
	local t5 = 0
	for _, smp in w do
		if smp.nose >= 5 then
			t5 = smp.t
			break
		end
	end
	t.ok(at(w, t5 + 0.3).nose > 20 and at(w, t5 + 0.3).nose < 34, `weave: a slide is most of the way in at 0.3 s (nose {r(at(w, t5 + 0.3).nose)})`)
	t.ok(at(w, 1.5).nose > 30 and at(w, 1.5).nose < 38, `weave: held, a slide sits at about 34 (nose {r(at(w, 1.5).nose)} at 1.5 s)`)
	t.ok(math.abs(at(w, 1.5).nose - at(w, t5 + 0.8).nose) < 4, `weave: it gets there and holds (nose {r(at(w, t5 + 0.8).nose)} at 0.8 s in, {r(at(w, 1.5).nose)} at 1.5 s)`)
	-- It takes the car across, not off the road: a lane or two (under 9 m)
	-- in the hold. (Under 5.3 m while the line held it, to 2026-12-05.)
	t.ok(math.abs(at(w, 1.5).y) < 9, `weave: a 1.5 s slide takes the car a lane or two across ({r(at(w, 1.5).y)} m sideways)`)
	-- Across: one sweep from one side's slide to the other's.
	local zero, across, peak = nil :: number?, nil :: number?, 0
	for _, smp in w do
		if smp.t > 1.5 and smp.t <= 3.5 then
			if not zero and smp.nose <= 0 then
				zero = smp.t - 1.5
			end
			if not across and smp.nose <= -29 then
				across = smp.t - 1.5
			end
			peak = math.max(peak, math.abs(smp.yaw))
		end
	end
	-- (Gentler since 2026-12-05: the clips' cars swing 30 to 50 degrees a
	-- second in the frame; 0.6 s and a peak of 80 to 180 before.)
	t.ok(zero ~= nil and (zero :: number) <= 0.75, `weave: the swing is through straight 0.75 s after the wheel goes over (took {zero and r(zero * 10) / 10})`)
	t.ok(across ~= nil and (across :: number) <= 1.2, `weave: and most of the way round the other side in 1.2 s (took {across and r(across * 10) / 10})`)
	t.ok(peak >= 50 and peak <= 150, `weave: the swing is one sweep (peak yaw {r(peak)} degrees a second)`)
	t.ok(at(w, 3.5).nose < -30, `weave: the other side holds its 34 too (nose {r(at(w, 3.5).nose)})`)
	-- Let go: 40 to straight, the last few degrees easing out (in the frame,
	-- with the camera following, it is under 2 degrees 0.5 s on, as in clip 4).
	t.ok(math.abs(at(w, 3.5 + 0.9).nose) < 4, `weave: let go, it is straight inside 0.9 s (nose {r(at(w, 4.4).nose)})`)
	local wobble = 0
	for _, smp in w do
		if smp.t > 3.5 then
			wobble = math.max(wobble, smp.nose)
		end
	end
	t.ok(wobble < 3, `weave: and does not swing past straight (went {r(wobble)} the other way)`)

	-- The car is placed (2026-12-05: the owner wanted the control the clips'
	-- driver has, where the 28 Nov weave held every slide in its lane). A
	-- right, a beat, then an even left on the phone's arrows (4.5/s out, 8/s
	-- back) is a lane change: the car ends toward the next lane and straight,
	-- not still drifting across. (On the Kamri in the game this is 3 to 5 m and under a
	-- degree off; the 28 Nov weave 0 m.)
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
	local lane = sample(weave, 150, ramped({ { 0, 0.5, 1 }, { 0.9, 1.4, -1 } }, 3))
	local laneY = at(lane, 3).y
	local drift = math.deg(math.asin(math.clamp((at(lane, 3).y - at(lane, 2.5).y) / (150 / 3.6 * 0.5), -1, 1)))
	-- (This sim has no suspension or gearbox, and gives 0.8 m where the game
	-- gives 3 to 5; the 28 Nov weave gives -0.1 m here.)
	t.ok(laneY > 0.5 and laneY < 6, `weave: a right-left takes the car toward the next lane ({r(laneY)} m)`)
	t.ok(math.abs(drift) < 2, `weave: and it lands about straight ({r(drift)} degrees off the road after)`)
	-- A slide held one way goes where it points (the line held it to a few
	-- degrees), and letting go keeps the way it has turned: a second on, the
	-- car is still moving across, not back on its old line.
	local long = sample(weave, 150, { { 3, 1 }, { 1.5, 0 } })
	t.ok(at(long, 1.5).y > 3, `weave: a 1.5 s slide takes the car into the next lane ({r(at(long, 1.5).y)} m across)`)
	t.ok(at(long, 3).y > 10, `weave: a slide held 3 s turns the car its way ({r(at(long, 3).y)} m across)`)
	local kept = math.deg(math.asin(math.clamp((at(long, 4.5).y - at(long, 4).y) / (150 / 3.6 * 0.5), -1, 1)))
	t.ok(kept > 2, `weave: let go, the car keeps the way the slide turned it ({r(kept)} degrees off its old line a second on)`)
	local town = sample(weave, 45, { { 2.5, 1 } })
	t.ok(at(town, 2.5).y > 8, `weave: in town a held slide still turns ({r(at(town, 2.5).y)} m across in 2.5 s at 45 km/h)`)

	-- A slow phone: the same weave at 20 and at 12 frames a second (the sim
	-- steps once a frame) is still a weave, not a spin. The weave's numbers
	-- are quicker than the tune before it (the yaw answers in 0.09 s), and
	-- a step longer than twice that would overshoot further every frame.
	for _, fps in { 20, 12 } do
		local slow = sample(weave, 150, { { 1.2, -1 }, { 1.2, 1 }, { 1.2, -1 }, { 1.2, 1 }, { 1, 0 } }, 1 / fps)
		local furthest, last = 0, slow[#slow]
		for _, smp in slow do
			furthest = math.max(furthest, math.abs(smp.nose))
		end
		t.ok(furthest < 55, `weave at {fps} frames a second: the nose never goes past its slide (went to {r(furthest)})`)
		t.ok(math.abs(last.nose) < 4, `weave at {fps} frames a second: let go, it is straight (nose {r(last.nose)})`)
	end

	-- The tune before the weave is the feel "hajwala", number for number:
	-- what the main tune was pinned to still holds for it.
	local ArcadeFeelsOld = require(script.Parent.Parent.ArcadeFeels)
	local old = table.clone(cfg) :: any
	for k, v in ArcadeFeelsOld.feels.hajwala.over.arcade do
		old[k] = v
	end
	local oldHeld = sample(old :: Arcade.Config, 100, { { 2, 1 }, { 2, -1 }, { 2, 0 } })
	t.ok(at(oldHeld, 2).nose > 45 and at(oldHeld, 2).nose < 70, `hajwala feel: full lock holds its 55 degree slide (nose {r(at(oldHeld, 2).nose)})`)
	t.ok(at(oldHeld, 4).nose < -45, `hajwala feel: and swings it across (nose {r(at(oldHeld, 4).nose)})`)
	t.ok(math.abs(at(oldHeld, 6).nose) < 5, `hajwala feel: and straightens (nose {r(at(oldHeld, 6).nose)})`)

	-- The main tune since 2026-12-05: hajwala with more control (the owner:
	-- "i want the old hajwala feel i had before this with more control").
	-- Its 55 degree slide, but a tap is answered and done: a 0.6 s press on
	-- the phone's arrow and the car stops turning once the slide is over
	-- (the old tune went on from 7.4 to 10.8 degrees), straight by 1.3 s
	-- (the old tune's nose was still 7.5 out).
	local mainHeld = sample(cfg, 150, { { 2.5, 1 } })
	t.ok(at(mainHeld, 2).nose > 50 and at(mainHeld, 2).nose < 60, `main: full lock holds hajwala's 55 degree slide (nose {r(at(mainHeld, 2).nose)})`)
	local mainTap = sample(cfg, 150, ramped({ { 0, 0.6, 1 } }, 3))
	local function pathAt(s: { Sample }, seconds: number): number
		local a, b = at(s, seconds - 0.1), at(s, seconds)
		return math.deg(math.asin(math.clamp((b.y - a.y) / (150 / 3.6 * 0.1), -1, 1)))
	end
	local turnedOn = pathAt(mainTap, 3) - pathAt(mainTap, 1)
	t.ok(math.abs(turnedOn) < 1.5, `main: a tap's turn is done once its slide is (the path moved {r(turnedOn)} degrees after 1 s)`)
	t.ok(math.abs(at(mainTap, 1.3).nose) < 3, `main: and its slide is straight by 1.3 s (nose {r(at(mainTap, 1.3).nose)})`)

	-- Every side variant only names arcade keys that exist, with the type
	-- the main tune gives them: a typo would merge in silently and do nothing.
	local ArcadeFeels = require(script.Parent.Parent.ArcadeFeels)
	for _, id in ArcadeFeels.order do
		local feel = ArcadeFeels.feels[id]
		t.ok(feel ~= nil, `feel {id} is defined`)
		for section, values in feel.over do
			t.ok(section == "arcade" or section == "camera", `feel {id} only changes arcade and camera (found {section})`)
			if section == "arcade" then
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
