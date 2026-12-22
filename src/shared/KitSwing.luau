--!strict
-- How much of the kit car's turning is kept, frame by frame, while a slide
-- is opening (client KitCounterSteer applies it; KitTune.swing has the
-- numbers, why it is here and what was measured).
--
-- It slows the car in step with how fast it turns, as air and tyres do. No
-- angle in it is a limit: it is nothing at straight, most at broadside and
-- nothing again going backwards, so there is no place a swing is stopped
-- and no place it is let go.
local KitSwing = {}

export type Config = {
	-- 1/s at broadside with the arrows released, or held against the slide.
	dampFree: number,
	-- The same with an arrow held the way the car is turning.
	dampInto: number,
}

-- The share of the turning speed to keep after `dt` seconds.
--   slideDeg  where the car travels, seen from the car: + is to its right
--             (the nose has swung left)
--   turning   its turning speed, + is left; only the sign is read
--   steer     the kit's own ramped steering, -1 left to 1 right
function KitSwing.keep(cfg: Config, slideDeg: number, turning: number, steer: number, dt: number): number
	local opening = math.sin(math.rad(slideDeg)) * math.sign(turning)
	if opening <= 0 or dt <= 0 then
		return 1
	end
	local into = math.clamp(-steer * math.sign(slideDeg), 0, 1)
	local damp = cfg.dampFree + (cfg.dampInto - cfg.dampFree) * into
	return math.exp(-damp * opening * dt)
end

return KitSwing
