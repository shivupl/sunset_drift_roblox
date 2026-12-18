--!strict
-- The pearlescent finish's arithmetic (the owner, 2026-12-18: "create some
-- sort of pearlescent paint finish like we see on many cars"). Roblox has no
-- clear-coat or iridescent material (SurfaceAppearance and the Material enum
-- were read that day), so the effect is built from two things:
--   * the whole body is one colour that moves toward a second hue as the
--     car turns to the camera: side-on (or from above) it is nearest the
--     paint's own, seen along its length it is the second colour;
--   * a thin shell over the body (Material ForceField, which the engine
--     draws brighter toward a surface's edges, pixel by pixel) lays a pale
--     sheen along every curve.
-- The first cut that day shifted each panel by its own angle, and the car
-- read as flat patches; the owner: "polish it big time and make sure it
-- applies to car body as a whole and not just individual panels".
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
	rimSaturation: number,
	rimTransparency: number,
	rimScale: number,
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

-- The body's colour over the paint `base`. `facing` is 1 when the car is
-- seen side-on or from above and 0 when it is seen along its length. Side-on
-- the body already carries `cfg.floor` of the second colour.
function Pearl.flop(base: Color3, facing: number, cfg: Config): Color3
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

-- The sheen shell's colour over the paint `base`: the second hue, pale and
-- at full brightness.
function Pearl.rim(base: Color3, cfg: Config): Color3
	local h, s = base:ToHSV()
	return Color3.fromHSV((h + cfg.hueShift) % 1, s * cfg.rimSaturation, 1):Lerp(cfg.sheen, cfg.sheenMix)
end

return Pearl
