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
-- The body wears a paint material of our own, the MaterialVariant
-- `cfg.variant` (default.project.json): mirror-smooth metal, so the paint
-- carries the sky and the sun. It has no pattern: a mother-of-pearl colour
-- map was on it for a few hours that day and stepped at every panel edge and
-- never moved (the owner: "its not the whole car continuous, its panel by
-- panel... it is not dynamic to lighting whatsoever - static again... it
-- should change in the light"). So the light moves the colour instead: the
-- whole body's hue turns one way with the sun behind the eye and the other
-- way looking into it (Pearl.glance, cfg.sunShift). A dark paint is lifted
-- first (Pearl.lift): metal has no colour of its own in the shade.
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
	sunShift: number,
	wrap: number,
	rampSteps: number,
	viewCurve: number,
	sunPush: number,
	greySat: number,
	-- Where a point sits on the ramp: start + travel * (how far it is
	-- turned away) + sunPush * (how much it faces the sun). The main pearl
	-- is 0 and 1 (the paint face-on, the far colour edge-on); a candy paint
	-- starts in the middle and runs dark as the body turns away.
	start: number,
	travel: number,
	-- A paint's own colours, darkest (turned away) first, brightest (in
	-- the sun) last. With these the ramp is these colours and not the
	-- paint's turned round the wheel (CosmeticsConfig.render.pearlPaints).
	stops: { Color3 }?,
	-- The finishes that wear the pearl coat on a pearl paint.
	coat: { [string]: boolean },
}

-- A paint's own pearl looks (CosmeticsConfig.render.pearlPaints).
export type PaintSet = { order: { string }, looks: { [string]: { [string]: any } } }

Pearl.ATTRIBUTE = "PearlLook"

-- The numbers of the look `id` (a pearl paint's, CosmeticsConfig.render.pearlPaints):
-- `main`'s, with what the variant changes laid over them. An unknown id is
-- main.
function Pearl.look(main: Config, looks: { [string]: { [string]: any } }, id: any): Config
	local over = if type(id) == "string" then looks[id] else nil
	if not over then
		return main
	end
	local out = table.clone(main) :: any
	for key, value in over do
		if key ~= "name" and key ~= "blurb" then
			out[key] = value
		end
	end
	return out
end

-- The numbers for a paint with looks of its own: the look `id`, or the
-- first when it names none of them. The LocalPlayer attribute holding the
-- choice is Pearl.paintAttribute(paintId).
function Pearl.paintLook(main: Config, set: PaintSet, id: any): Config
	local pick = if type(id) == "string" and set.looks[id] then id else set.order[1]
	return Pearl.look(main, set.looks, pick)
end

function Pearl.paintAttribute(paintId: string): string
	return `{Pearl.ATTRIBUTE}_{paintId}`
end

-- The colour `u` (0 to 1) of the way along `stops`.
function Pearl.sample(stops: { Color3 }, u: number): Color3
	local x = math.clamp(u, 0, 1) * (#stops - 1)
	local i = math.min(math.floor(x), #stops - 2)
	return stops[i + 1]:Lerp(stops[i + 2], x - i)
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
function Pearl.flop(paint: Color3, facing: number, cfg: Config, glance: number?): Color3
	if cfg.stops then
		-- A paint with its own colours: the whole body takes the one its
		-- angle and the light give a point (Pearl.tone), lit only as far
		-- as the sun is behind the eye (with the sun to the side the
		-- mirrors, off the shell, were brighter than the shell beside them).
		return Pearl.sample(cfg.stops, Pearl.tone(facing, math.max(0, 2 * (glance or 0.5) - 1), cfg))
	end
	local base = Pearl.lift(paint, cfg)
	local t = cfg.floor + (1 - cfg.floor) * (1 - math.clamp(facing, 0, 1)) ^ cfg.curve
	local out = base
	if t > 0 then
		local h, s, v = base:ToHSV()
		local far = Color3.fromHSV((h + cfg.hueShift) % 1, s * (1 - cfg.desaturate), v + (1 - v) * cfg.lighten):Lerp(cfg.sheen, cfg.sheenMix)
		out = base:Lerp(far, t)
	end
	-- The light: `glance` 1 turns the hue by cfg.sunShift, 0 by as much the
	-- other way, 0.5 (or none given) not at all.
	local turn = cfg.sunShift * (2 * math.clamp(glance or 0.5, 0, 1) - 1)
	if turn == 0 then
		return out
	end
	local h, s, v = out:ToHSV()
	return Color3.fromHSV((h + turn) % 1, s, v)
end

-- Where the sun is to the eye: 1 with the sun behind the eye (the side of
-- the car it sees is fully lit), 0 looking into the sun, 0.5 with the sun to
-- the side, under the horizon, or with no view. `view` runs from the body's
-- middle to the camera and `sun` toward the sun.
function Pearl.glance(view: Vector3, sun: Vector3): number
	if view.Magnitude < 1e-4 or sun.Magnitude < 1e-4 or sun.Y <= 0 then
		return 0.5
	end
	return 0.5 + 0.5 * view.Unit:Dot(sun.Unit)
end

-- Around the curves (the owner, 2026-12-18, with photos of colour-shift
-- cars: "it shoudl work around the curves of the car"). Where the car has a
-- shell of our own (client PearlShell), each point of the body takes a
-- colour off this ramp by its own angle: the paint where the surface faces
-- the eye, `cfg.wrap` of the colour wheel further where it turns away. A
-- paint with no colour of its own (white, grey, black) is given `greySat`
-- so its ramp is not one grey.
function Pearl.ramp(paint: Color3, cfg: Config): { Color3 }
	local stops = cfg.stops
	if stops then
		local out = table.create(cfg.rampSteps + 1)
		for i = 0, cfg.rampSteps do
			out[i + 1] = Pearl.sample(stops, i / cfg.rampSteps)
		end
		return out
	end
	local base = Pearl.lift(paint, cfg)
	local h, s, v = base:ToHSV()
	local out = table.create(cfg.rampSteps + 1)
	out[1] = base
	for i = 1, cfg.rampSteps do
		local u = i / cfg.rampSteps
		out[i + 1] = Color3.fromHSV((h + cfg.wrap * u) % 1, s + (math.max(s, cfg.greySat) - s) * math.min(1, u * 4), v + (1 - v) * cfg.lighten * u)
	end
	return out
end

-- How far along the ramp a point is, 0 to 1. `facing` is how squarely its
-- surface faces the eye (1) or lies edge-on to it (0); `lit` how squarely
-- it faces the sun (1), 0 turned away or with no sun.
function Pearl.tone(facing: number, lit: number, cfg: Config): number
	local away = 1 - math.clamp(facing, 0, 1)
	return math.clamp(cfg.start + cfg.travel * away ^ cfg.viewCurve + cfg.sunPush * math.clamp(lit, 0, 1), 0, 1)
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

-- How squarely a car is in view, to choose which car a shell goes on: the
-- cosine of its angle off the middle of the view, less a little for
-- distance so the closer of two there wins (2026-12-18: by distance alone
-- the garage drew for the parked car behind the camera). A car the eye is
-- inside counts as dead ahead.
function Pearl.inView(eye: Vector3, look: Vector3, at: Vector3): number
	local to = at - eye
	local d = to.Magnitude
	return (if d > 1e-3 then look:Dot(to) / d else 1) - d / 10000
end

return Pearl
