--!strict
-- A pretend gearbox for a kit car: what the engine sound and the HUD's gear
-- and revs show. It never touches the car.
--
-- 1.6 Loose's real gearbox is part of how it drives: second gear on the
-- limiter with the fronts spinning is what holds a slide at 60 to 70
-- degrees (TUNING.md "The tap clip"), so its real revs sit at the top of
-- one long gear for most of a run and it sounds like nothing a car does.
-- The owner, 2026-12-13: "can we somehow mimik it actually working like a
-- regular car?". So this picks a gear from the road speed and works out
-- the revs a regular car would turn in it; the kit's own gear and revs
-- carry on underneath, unheard.

local KitGearbox = {}

export type Config = {
	-- The road speed each gear is changed up at, km/h, lowest gear first;
	-- there is one more gear than entries. One of them sits on the speed
	-- the real car changes to third, so the small real change in pull
	-- there has a shift to go with it.
	upKmh: { number },
	-- The top gear's speed at `shiftRpm`.
	topKmh: number,
	-- The revs a gear is changed up at, and the least and most shown.
	shiftRpm: number,
	idleRpm: number,
	redlineRpm: number,
	-- Changing down: at this share of the speed the gear below was changed
	-- up at, so a speed near a shift point does not hunt.
	downShare: number,
	-- Wheelspin: the front wheels turning faster than the road lift the
	-- revs, `spinShare` of the extra speed as if it were road speed, by at
	-- most `spinMaxRpm`. A launch and a slide then sound like the tyres
	-- are lit without the revs living on the limiter.
	spinShare: number,
	spinMaxRpm: number,
	-- Reverse: the speed at `shiftRpm`.
	reverseKmh: number,
	-- How fast the revs shown may fall and rise, rpm a second: a shift is a
	-- quick drop, not a jump.
	fallRpmS: number,
	riseRpmS: number,
}

export type State = { gear: number, rpm: number }

function KitGearbox.new(cfg: Config): State
	return { gear = 1, rpm = cfg.idleRpm }
end

-- The speed gear `g` reaches `shiftRpm` at.
local function span(cfg: Config, g: number): number
	return cfg.upKmh[g] or cfg.topKmh
end

-- roadKmh and wheelKmh are sizes (no sign); `reverse` is the kit in R.
function KitGearbox.step(s: State, cfg: Config, roadKmh: number, wheelKmh: number, reverse: boolean, dt: number): State
	local gears = #cfg.upKmh + 1
	local target: number
	if reverse then
		s.gear = -1
		target = cfg.shiftRpm * roadKmh / cfg.reverseKmh
	else
		local g = math.clamp(s.gear, 1, gears)
		while g < gears and roadKmh >= cfg.upKmh[g] do
			g += 1
		end
		while g > 1 and roadKmh < cfg.upKmh[g - 1] * cfg.downShare do
			g -= 1
		end
		s.gear = g
		target = cfg.shiftRpm * roadKmh / span(cfg, g)
		local extra = math.max(0, wheelKmh - roadKmh) * cfg.spinShare
		-- Spin never lifts the revs past the shift point: the first cut
		-- sat on the limiter for a second before each shift (2026-12-13).
		local spun = target + math.min(cfg.spinMaxRpm, cfg.shiftRpm * extra / span(cfg, g))
		target = math.max(target, math.min(spun, cfg.shiftRpm))
	end
	target = math.clamp(target, cfg.idleRpm, cfg.redlineRpm)
	local change = target - s.rpm
	s.rpm += math.clamp(change, -cfg.fallRpmS * dt, cfg.riseRpmS * dt)
	return s
end

return KitGearbox
