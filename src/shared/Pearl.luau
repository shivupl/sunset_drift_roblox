--!strict
-- The pearlescent finish's arithmetic (the owner, 2026-12-18: "create some
-- sort of pearlescent paint finish like we see on many cars"). Roblox has no
-- clear-coat or iridescent material (SurfaceAppearance and the Material enum
-- were read that day), so the effect is built this way:
--   * the whole body is one colour that moves toward a second hue as the
--     car turns to the camera: side-on (or from above) it is nearest the
--     paint's own, seen along its length it is the second colour;
--   * nothing is laid over the paint. A ForceField shell over the body was
--     tried for an edge sheen and removed the same day: the engine draws
--     that material as a thin edge glow at low graphics quality and as a
--     solid bright coat at high, so the owner's Midnight Purple was pale
--     pink ("my variations look nothing like ur screenshots").
-- The first cut that day shifted each panel by its own angle, and the car
-- read as flat patches; the owner: "polish it big time and make sure it
-- applies to car body as a whole and not just individual panels".
-- That alone was a flat colour at any one moment (the owner, later that day:
-- "there is nothing perlecent about them at all even remotely... they just
-- look like regular purple"), so the body also wears a paint material of
-- our own, the MaterialVariant `cfg.variant` (default.project.json, maps
-- from tools/pearl_maps.py): glossy metal under a mother-of-pearl colour
-- map, soft hues drifting across the panels. The map multiplies the part's
-- colour, so a dark paint is lifted first (Pearl.lift).
-- Client PearlPaint draws it; this module is the part that can be tested.
local Pearl = {}

-- CosmeticsConfig.render.pearl.
export type Config = {
	hueShift: number,
	lighten: number,
	desaturate: number,
	sheen: Color3,
	sheenMix: number,
	curve: number,
	floor: number,
	steps: number,
	interval: number,
	material: Enum.Material,
	variant: string,
	minValue: number,
}

Pearl.ATTRIBUTE = "PearlLook"

-- The numbers of the side variant `id` (CosmeticsConfig.render.pearlLooks):
-- `main`'s, with what the variant changes laid over them. An unknown id is
-- main.
function Pearl.look(main: Config, looks: { [string]: { [string]: any } }, id: any): Config
	local over = if type(id) == "string" then looks[id] else nil
	if not over then
		return main
	end
	local out = table.clone(main) :: any
	for key in main :: any do
		if over[key] ~= nil then
			out[key] = over[key]
		end
	end
	return out
end

-- The look after `id` in the cycle, and what the chooser's button reads for
-- a look: its name and its place ("FLIP  1/4").
function Pearl.after(order: { string }, id: any): string
	local i = table.find(order, if type(id) == "string" then id else order[1]) or 1
	return order[i % #order + 1]
end

function Pearl.label(order: { string }, looks: { [string]: { [string]: any } }, id: any): string
	local i = table.find(order, if type(id) == "string" then id else order[1]) or 1
	return `PEARL  {string.upper(looks[order[i]].name)}  {i}/{#order}`
end

-- The paint as it goes under the pearl material: brightened toward
-- `cfg.minValue` when it is darker, by as much as it has colour to show
-- (a paint at half saturation or more goes all the way; black barely
-- moves, and stays black).
function Pearl.lift(paint: Color3, cfg: Config): Color3
	local h, s, v = paint:ToHSV()
	if v >= cfg.minValue then
		return paint
	end
	return Color3.fromHSV(h, s, v + (cfg.minValue - v) * math.min(1, s * 2))
end

-- The body's colour over the paint `paint`. `facing` is 1 when the car is
-- seen side-on or from above and 0 when it is seen along its length. Side-on
-- the body already carries `cfg.floor` of the second colour.
function Pearl.flop(paint: Color3, facing: number, cfg: Config): Color3
	local base = Pearl.lift(paint, cfg)
	local t = cfg.floor + (1 - cfg.floor) * (1 - math.clamp(facing, 0, 1)) ^ cfg.curve
	if t <= 0 then
		return base
	end
	local h, s, v = base:ToHSV()
	local far = Color3.fromHSV((h + cfg.hueShift) % 1, s * (1 - cfg.desaturate), v + (1 - v) * cfg.lighten):Lerp(cfg.sheen, cfg.sheenMix)
	return base:Lerp(far, t)
end

-- How side-on the car is seen: `view` runs from the body's middle to the
-- camera and `along` is the car's length, both in the same space.
function Pearl.facing(view: Vector3, along: Vector3): number
	if view.Magnitude < 1e-4 or along.Magnitude < 1e-4 then
		return 1
	end
	local d = view.Unit:Dot(along.Unit)
	return math.sqrt(math.max(0, 1 - d * d))
end

-- The car's length in its own frame, from the half extents of its painted
-- pieces: the longer of the two level axes (a car is longer than it is wide,
-- whichever way its model was built).
function Pearl.along(half: Vector3): Vector3
	return if half.X > half.Z then Vector3.xAxis else Vector3.zAxis
end

return Pearl
