--!strict
-- The pearlescent finish's colour (the owner, 2026-12-18: "create some sort
-- of pearlescent paint finish like we see on many cars"). Roblox has no
-- clear-coat or iridescent material (SurfaceAppearance and the Material enum
-- were read that day), so the effect is painted: a panel that faces the
-- camera shows the paint's own colour, and one seen at a glancing angle
-- shifts toward a second hue under a pale sheen, the "flop" of real pearl
-- paint. Client PearlPaint repaints the panels as the camera or the car
-- moves; this module is the arithmetic, so it can be tested.
local Pearl = {}

-- CosmeticsConfig.render.pearl.
export type Config = {
	hueShift: number,
	lighten: number,
	desaturate: number,
	sheen: Color3,
	sheenMix: number,
	curve: number,
	steps: number,
	interval: number,
	centreShare: number,
}

-- The colour of a panel whose paint is `base`. `facing` is 1 when the panel
-- looks straight at the camera and 0 when it is seen edge-on.
function Pearl.flop(base: Color3, facing: number, cfg: Config): Color3
	local t = (1 - math.clamp(facing, 0, 1)) ^ cfg.curve
	if t <= 0 then
		return base
	end
	local h, s, v = base:ToHSV()
	local far = Color3.fromHSV((h + cfg.hueShift) % 1, s * (1 - cfg.desaturate), v + (1 - v) * cfg.lighten):Lerp(cfg.sheen, cfg.sheenMix)
	return base:Lerp(far, t)
end

-- Which way a panel looks, in the car's frame, from where its centre sits:
-- `offset` from the middle of the painted pieces, `half` their half extents.
-- A piece near the middle (a body in one piece) has no side of its own and
-- takes `side`, the car's flank: such a car shifts as a whole when seen
-- along its length.
function Pearl.normal(offset: Vector3, half: Vector3, side: Vector3, centreShare: number?): Vector3
	local scaled = Vector3.new(offset.X / math.max(half.X, 0.01), offset.Y / math.max(half.Y, 0.01), offset.Z / math.max(half.Z, 0.01))
	if scaled.Magnitude < (centreShare or 0.25) then
		return side.Unit
	end
	return scaled.Unit
end

return Pearl
