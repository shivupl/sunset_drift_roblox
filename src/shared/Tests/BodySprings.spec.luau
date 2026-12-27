--!strict
-- The kit car's body on its suspension (BodySprings, with KitTune.sway's
-- numbers): it stands still, leans the right way and as far as a soft sedan,
-- rocks and settles, and never goes through its travel.
local BodySprings = require(script.Parent.Parent.BodySprings)
local KitTune = require(script.Parent.Parent.KitTune)

return function(t: any)
	local cfg = KitTune.sway
	t.ok(cfg ~= nil, "the body sways")
	if not cfg then
		return
	end
	local G = BodySprings.G
	local tune = cfg.springs
	local flat = { 0, 0, 0, 0 }
	local function sedan(travel: number, stiff: number, cg: number?): BodySprings.Body
		return BodySprings.body(tune, 1.39, 1.39, 0.78, cg or 0.5, travel, cfg.droopM, stiff)
	end
	local function run(b: BodySprings.Body, s: BodySprings.State, push: Vector3, seconds: number, fps: number, each: ((BodySprings.State) -> ())?)
		for _ = 1, math.round(seconds * fps) do
			BodySprings.step(tune, b, s, { push = push, wheel = flat, wheelV = flat }, 1 / fps)
			if each then
				each(s)
			end
		end
	end
	local level = Vector3.new(0, G, 0)
	local car = sedan(0.084, 1)

	local s = BodySprings.state()
	run(car, s, level, 2, 60)
	t.near(s.heave, 0, 1e-6, "parked: no sinking")
	t.near(s.roll, 0, 1e-6, "parked: no lean")
	t.near(s.pitch, 0, 1e-6, "parked: no nose dive")

	-- Half a g to the right (the car turning right): it leans out, left side
	-- down. A soft sedan on worn dampers: 5 to 8 degrees for each g.
	run(car, s, level + Vector3.new(0.5 * G, 0, 0), 5, 60)
	local perG = math.deg(s.roll) / 0.5
	t.ok(perG > 5 and perG < 8, `leans {perG} degrees a g`)
	local lazy = 0
	run(car, s, level, 4, 60, function(now)
		lazy = math.min(lazy, now.roll)
	end)
	t.ok(math.deg(lazy) < -0.4, "let go, it swings past the middle")
	t.near(math.deg(s.roll), 0, 0.05, "and settles")

	-- The brakes (a push to the back), then standing: the nose goes down and
	-- comes up past level.
	s = BodySprings.state()
	run(car, s, level + Vector3.new(0, 0, G), 3, 60)
	local dive = math.deg(s.pitch)
	t.ok(dive < -1.2 and dive > -3.5, `dives {dive} degrees at a g`)
	local pop = 0
	run(car, s, level, 1, 60, function(now)
		pop = math.max(pop, now.pitch)
	end)
	t.ok(math.deg(pop) > 0.3, "stopped, the nose rocks back up")

	-- The worst of everything: no wheel past its travel by more than a hair,
	-- at any frame rate, and nothing blows up.
	for _, fps in { 20, 60, 144 } do
		for _, one in { car, sedan(0.03, cfg.stiffMost), sedan(0.12, 0.9, 0.75) } do
			s = BodySprings.state()
			local worst = -math.huge
			for i = 1, 24 do
				local side = if i % 2 == 0 then 1 else -1
				run(one, s, Vector3.new(1.1 * G * side, G * (if i % 5 == 0 then 3 else 1), G * (if i % 3 == 0 then 1 else -0.8)), 0.35, fps, function(now)
					for _, c in one.corners do
						worst = math.max(worst, BodySprings.pressed(c, now, 0) - one.travelM)
					end
				end)
			end
			t.ok(worst < 0.02 and s.roll == s.roll, `travel held at {fps} fps ({worst} m over)`)
		end
	end
	-- The same at any frame rate.
	local slow, fast = BodySprings.state(), BodySprings.state()
	local push = level + Vector3.new(0.7 * G, 0, 0.3 * G)
	run(car, slow, push, 0.5, 30)
	run(car, fast, push, 0.5, 120)
	t.near(math.deg(slow.roll), math.deg(fast.roll), 0.05, "a phone sees the same lean")
	-- A tall car leans more, a lowered one less.
	local tall, low = BodySprings.state(), BodySprings.state()
	run(sedan(0.1, 0.9, 0.75), tall, push, 4, 60)
	run(sedan(0.03, cfg.stiffMost), low, push, 4, 60)
	run(car, slow, push, 4, 60)
	t.ok(tall.roll > slow.roll and slow.roll > low.roll, "tall, usual, lowered")
end
