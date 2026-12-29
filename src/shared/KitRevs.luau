--!strict
-- The revs as they are heard and shown, in the kit car (over KitGearbox's) and
-- in our own cars (over the sim's): the box's, which follow the road, and over
-- them what an engine does when the tyres let go. It never touches the car.
--
-- With the road alone (until 2026-12-29) a slide was the dullest sound in the
-- game: the car slows as it goes sideways, so the note sank just when the
-- tyres were lit, and the gas made no difference to it. Now the gas in a slide
-- sends the revs up and holds them there, letting go drops them, and feeding
-- it in and out sings (the owner: "act way better and more satisfying").

local KitRevs = {}

export type Config = {
	-- Pulling away: the revs the gas holds while the clutch slips, gone by
	-- `launchFadeKmh`.
	launchRpm: number,
	launchFadeKmh: number,
	-- Sideways on the gas: from `slideFromDeg` the tyres spin, by
	-- `slideFullDeg` they hold `slideRpm`; on to `swingRpm` at `swingFullDeg`
	-- (that last touches the limiter: a big swing should).
	slideFromDeg: number,
	slideFullDeg: number,
	slideRpm: number,
	swingFullDeg: number,
	swingRpm: number,
	slideMinKmh: number,
	-- How fast the engine gains and loses revs with the tyres loose, rpm a
	-- second.
	riseRpmS: number,
	fallRpmS: number,
	-- Held in a slide the note is never dead still.
	wanderRpm: number,
}

export type State = { extra: number, clock: number, slide: number, rpm: number }

KitRevs.config = {
	launchRpm = 4300,
	launchFadeKmh = 38,
	slideFromDeg = 14,
	slideFullDeg = 40,
	slideRpm = 6100,
	swingFullDeg = 85,
	swingRpm = 6750,
	slideMinKmh = 18,
	riseRpmS = 9000,
	fallRpmS = 5200,
	wanderRpm = 110,
} :: Config

function KitRevs.new(): State
	return { extra = 0, clock = 0, slide = 0, rpm = 0 }
end

-- `boxRpm` from KitGearbox, `throttle` 0 to 1, `angleDeg` how far sideways
-- (0 in reverse). Returns the revs; `s.slide` is 0 to 1.
function KitRevs.step(s: State, cfg: Config, boxRpm: number, throttle: number, angleDeg: number, roadKmh: number, redline: number, dt: number): number
	s.clock += dt
	local angle = math.abs(angleDeg)
	local moving = math.clamp((roadKmh - cfg.slideMinKmh) / 12, 0, 1)
	s.slide = math.clamp((angle - cfg.slideFromDeg) / (cfg.slideFullDeg - cfg.slideFromDeg), 0, 1) * moving
	local swing = math.clamp((angle - cfg.slideFullDeg) / (cfg.swingFullDeg - cfg.slideFullDeg), 0, 1)
	local top = cfg.slideRpm + (cfg.swingRpm - cfg.slideRpm) * swing
	local wander = (math.sin(s.clock * 4.3) + 0.6 * math.sin(s.clock * 11.7)) / 1.6 * cfg.wanderRpm
	local loose = boxRpm + math.max(0, top + wander - boxRpm) * s.slide * throttle
	local launch = cfg.launchRpm * throttle * math.clamp(1 - roadKmh / cfg.launchFadeKmh, 0, 1)
	local want = math.max(0, math.max(loose, launch) - boxRpm)
	s.extra += math.clamp(want - s.extra, -cfg.fallRpmS * dt, cfg.riseRpmS * dt)
	s.rpm = math.min(boxRpm + s.extra, redline)
	return s.rpm
end

return KitRevs
