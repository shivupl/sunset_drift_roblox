--!strict
-- Pearl: the pearlescent finish (the owner, 2026-12-18: "create some sort of
-- pearlescent paint finish like we see on many cars"). The whole body is
-- one colour: the paint's own when the car is seen side-on, a second hue
-- when it is seen along its length ("make sure it applies to car body as a
-- whole and not just individual panels"). Nothing is laid over the paint. Chrome
-- is gone as a paint finish the same day ("remove the chrome paint finish").
local Pearl = require(script.Parent.Parent.Pearl)
local CosmeticsConfig = require(script.Parent.Parent.CosmeticsConfig)
local CaseConfig = require(script.Parent.Parent.CaseConfig)
local Tests = require(script.Parent)
type T = Tests.T

local function dist(a: Color3, b: Color3): number
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B)
end

return function(t: T)
	local cfg = CosmeticsConfig.render.pearl
	local red = Color3.fromHex("#B3161E")
	local white = Color3.fromHex("#F2F2F0")
	local black = Color3.fromHex("#101012")

	-- Side-on the car already carries some of the second colour: the garage
	-- looks at the car from its side, and with none there Pearl looked like
	-- plain paint and its variations all alike (the owner pressing N,
	-- 2026-12-18: "no does not cycle?").
	t.ok(cfg.floor >= 0.2 and cfg.floor <= 0.6, "side-on shows a share of the second colour")
	local side = dist(Pearl.flop(red, 1, cfg), red)
	t.ok(side >= 0.03, `a car seen side-on is already pearled ({side})`)
	t.ok(side < dist(Pearl.flop(red, 0, cfg), red), "and less so than end-on")
	local last = 0
	for _, facing in { 0.8, 0.6, 0.4, 0.2, 0 } do
		local d = dist(Pearl.flop(red, facing, cfg), red)
		t.ok(d > last, `the shift grows as the car turns end-on (facing {facing}: {d})`)
		last = d
	end
	t.ok(last >= 0.15, `an end-on red car is clearly another colour ({last})`)
	local h0 = red:ToHSV()
	local h1, _, v1 = Pearl.flop(red, 0, cfg):ToHSV()
	local _, _, v0 = red:ToHSV()
	local dh = (h1 - h0 + 1.5) % 1 - 0.5
	t.ok(math.abs(dh) >= 0.02 and math.abs(dh) <= 0.2, `the hue moves, and not to the far side of the wheel ({dh})`)
	t.ok(v1 > v0, "the second colour is lighter")
	-- A paint with no hue to shift still pearls: the sheen tints it.
	t.ok(dist(Pearl.flop(white, 0, cfg), white) >= 0.01, "white pearls")
	t.ok(dist(Pearl.flop(black, 0, cfg), black) >= 0.08, "black pearls")
	-- A dark paint must not turn pale: the second colour is a colour.
	local _, sFar, vFar = Pearl.flop(Color3.fromHex("#2A1846"), 0, cfg):ToHSV()
	-- (Its brightness was held under 0.5 until the paint material: the
	-- part's colour is now lifted to minValue, and the map and the metal
	-- darken what is seen. Pale is the saturation.)
	t.ok(vFar <= cfg.minValue + 0.12 and sFar >= 0.4, `Midnight Purple end-on is still a colour, not a pale wash (s {sFar}, v {vFar})`)
	-- Out-of-range facings are clamped.
	t.ok(dist(Pearl.flop(red, 2, cfg), Pearl.flop(red, 1, cfg)) < 1e-4, "facing over 1 is 1")
	t.ok(dist(Pearl.flop(red, -1, cfg), Pearl.flop(red, 0, cfg)) < 1e-4, "facing under 0 is 0")

	-- How side-on the car is seen.
	local along = Vector3.zAxis
	t.ok(math.abs(Pearl.facing(Vector3.xAxis * 20, along) - 1) < 1e-4, "from the side: facing 1")
	t.ok(math.abs(Pearl.facing(Vector3.yAxis * 20, along) - 1) < 1e-4, "from above: facing 1")
	t.ok(Pearl.facing(Vector3.zAxis * 20, along) < 1e-4, "from behind: facing 0")
	t.ok(Pearl.facing(-Vector3.zAxis * 20, along) < 1e-4, "from the front: facing 0")
	local chase = Pearl.facing(Vector3.new(0, 6, 18), along)
	t.ok(chase > 0.2 and chase < 0.5, `the chase camera, behind and above, sees mostly the second colour ({chase})`)
	t.eq(Pearl.facing(Vector3.zero, along), 1, "no view: the paint's colour")
	-- The car's length is the longer level axis of its painted pieces.
	t.eq(Pearl.along(Vector3.new(3, 2, 8)), Vector3.zAxis, "a car built along Z")
	t.eq(Pearl.along(Vector3.new(8, 2, 3)), Vector3.xAxis, "a car built along X")

	-- The side variants: main first, each a full set of numbers in range,
	-- an unknown id falling back to main.
	-- (Pearl Purple's own looks since pearl became paints, 2026-12-19.)
	local pl = CosmeticsConfig.render.pearlPaints.paint_pearl_purple
	t.eq(pl.order[1], "main", "Flip is first")
	t.eq(Pearl.look(cfg, pl.looks, nil), cfg, "no choice: main")
	t.eq(Pearl.look(cfg, pl.looks, "nope"), cfg, "an unknown look: main")
	t.eq(Pearl.look(cfg, pl.looks, "main").hueShift, cfg.hueShift, "main changes nothing")
	local seen: { [string]: boolean } = {}
	for _, id in pl.order do
		local v = pl.looks[id]
		t.ok(v ~= nil and type(v.name) == "string" and type(v.blurb) == "string", `{id} is a named look`)
		local c = Pearl.look(cfg, pl.looks, id)
		t.ok(math.abs(c.hueShift) <= 0.3, `{id}: the hue stays on its side of the wheel`)
		t.ok(c.lighten >= 0 and c.lighten <= 0.3 and c.desaturate >= 0 and c.desaturate <= 0.3, `{id}: the second colour is still a colour`)
		t.ok(dist(Pearl.flop(red, 1, c), red) >= 0.01, `{id}: shows side-on, as the garage sees the car`)
		for _, other in pl.order do
			if other ~= id then
				local gap = dist(Pearl.flop(red, 1, c), Pearl.flop(red, 1, Pearl.look(cfg, pl.looks, other)))
				t.ok(gap >= 0.01, `{id} and {other} can be told apart side-on ({gap})`)
			end
		end
		local key = string.format("%.3f %.3f %.3f", c.hueShift, c.lighten, c.sheenMix)
		t.ok(not seen[key], `{id} differs from the others`)
		seen[key] = true
	end
	for id in pl.looks do
		t.ok(table.find(pl.order, id) ~= nil, `{id} is in the cycle`)
	end

	-- The chooser: the cycle goes round, and the button names the look.
	t.eq(Pearl.after(pl.order, nil), pl.order[2], "from no choice: the second look")
	t.eq(Pearl.after(pl.order, pl.order[#pl.order]), "main", "after the last: main again")
	t.eq(Pearl.after(pl.order, "nope"), pl.order[2], "an unknown look counts as main")
	t.eq(Pearl.label(pl.order, pl.looks, nil), `PEARL  FLIP  1/{#pl.order}`, "the button with no choice made")
	t.eq(Pearl.label(pl.order, pl.looks, "soft"), `PEARL  SOFT  2/{#pl.order}`, "the button on Soft")
	-- The owner, 2026-12-18: "narrow to either 1/2 for this".
	t.eq(pl.order[2], "soft", "Flip and Soft keep their numbers")
	-- Then, the same day: "make another variant which's color is somewhere
	-- between the 2 vars we have rn".
	t.eq(#pl.order, 3, "three looks to choose from")
	t.eq(pl.order[3], "mid", "the one between is third")
	local softC, midC = Pearl.look(cfg, pl.looks, "soft"), Pearl.look(cfg, pl.looks, "mid")
	for _, k in { "wrap", "hueShift", "sunShift", "lighten", "desaturate", "sheenMix" } do
		local a, b, m = (cfg :: any)[k], (softC :: any)[k], (midC :: any)[k]
		t.near(m, (a + b) / 2, 1e-6, `Mid's {k} is halfway between Flip's and Soft's`)
	end

	-- The paint material: a mother-of-pearl colour map multiplies the
	-- paint's colour, so a dark paint is lifted or the map shows nothing
	-- (the owner, 2026-12-18: "there is nothing perlecent about them at all
	-- even remotely... they just look like regular purple").
	t.eq(cfg.variant, "HajwalaPearl", "Pearl wears the pearl paint material")
	t.eq(cfg.material, Enum.Material.Metal, "on metal")
	t.ok(cfg.minValue >= 0.4 and cfg.minValue <= 0.8, "dark paints are lifted to a mid brightness")
	local midnight = Color3.fromHex("#2A1846")
	local mh, _, mv = midnight:ToHSV()
	local lh, _, lv = Pearl.lift(midnight, cfg):ToHSV()
	t.ok(lv >= cfg.minValue - 0.01, `a dark saturated paint is lifted all the way ({lv})`)
	t.ok(math.abs(lh - mh) < 0.01, "and keeps its hue")
	t.ok(lv > mv, "so it is brighter than the paint")
	t.ok(dist(Pearl.lift(red, cfg), red) < 0.01, "a bright paint is left alone")
	local _, _, bv = Pearl.lift(black, cfg):ToHSV()
	t.ok(bv < 0.35, `black stays dark: it has no colour to show ({bv})`)
	local _, _, fv = Pearl.flop(midnight, 1, cfg):ToHSV()
	t.ok(fv >= cfg.minValue - 0.05, `the body is drawn over the lifted paint ({fv})`)

	-- The light: the body's hue also turns with where the sun is to the eye
	-- (the owner, 2026-12-18, of the fixed hue map: "it is not dynamic to
	-- lighting whatsoever - static again... it should change in the light").
	-- The chase camera always sees the car along its length, so the
	-- viewing angle alone never changed on the road.
	local up = Vector3.yAxis
	local sunset = Vector3.new(1, 0.2, 0).Unit
	t.near(Pearl.glance(Vector3.new(1, 0, 0), sunset), 1, 0.05, "the sun behind the eye: fully lit")
	t.near(Pearl.glance(Vector3.new(-1, 0, 0), sunset), 0, 0.05, "looking into the sun: back-lit")
	t.near(Pearl.glance(Vector3.new(0, 0, 1), sunset), 0.5, 0.05, "the sun to the side: neither")
	t.near(Pearl.glance(Vector3.new(1, 0, 0), -up), 0.5, 1e-4, "the sun under the horizon: neither")
	t.near(Pearl.glance(Vector3.zero, sunset), 0.5, 1e-4, "no view: neither")
	t.ok(cfg.sunShift >= 0.04 and cfg.sunShift <= 0.25, "the light turns the hue a visible, bounded way")
	local lit, back = Pearl.flop(midnight, 0, cfg, 1), Pearl.flop(midnight, 0, cfg, 0)
	t.ok(dist(lit, back) >= 0.15, `the same car, lit and back-lit, is two colours ({dist(lit, back)})`)
	t.ok(dist(Pearl.flop(midnight, 0, cfg, 0.5), Pearl.flop(midnight, 0, cfg)) < 1e-4, "no light given is the light from the side")
	local hLit, hBack, hMid = lit:ToHSV(), back:ToHSV(), Pearl.flop(midnight, 0, cfg, 0.5):ToHSV()
	t.ok((hLit - hMid) * (hBack - hMid) < 0, "lit and back-lit turn the hue opposite ways")
	t.ok(dist(Pearl.flop(midnight, 0, cfg, 5), lit) < 1e-4, "the light is clamped")

	-- Around the curves (the owner, 2026-12-18, with four photos of
	-- colour-shift cars: "the perleceent effect is sitll not threre, it
	-- shoudl work around the curves of the car"). Each point of the body
	-- takes a colour off a ramp by its own angle to the eye and the sun.
	local ramp = Pearl.ramp(midnight, cfg)
	t.eq(#ramp, cfg.rampSteps + 1, "the ramp has a colour per step and one more")
	t.ok(dist(ramp[1], Pearl.lift(midnight, cfg)) < 0.02, "seen face-on a point is the paint")
	local rh0 = ramp[1]:ToHSV()
	local rh1, rs1 = ramp[#ramp]:ToHSV()
	t.near((rh1 - rh0) % 1, cfg.wrap % 1, 0.02, "seen edge-on it is `wrap` round the colour wheel")
	t.ok(rs1 >= 0.4, "and still a colour")
	t.ok(math.abs(cfg.wrap) >= 0.15 and math.abs(cfg.wrap) <= 0.7, "the ramp travels a visible, bounded way")
	local jump = 0
	for i = 2, #ramp do
		jump = math.max(jump, dist(ramp[i], ramp[i - 1]))
	end
	t.ok(jump < 0.08, `the ramp is smooth: no step shows as a band ({jump})`)
	t.ok(dist(ramp[1], ramp[#ramp]) >= 0.3, "its ends are clearly two colours")
	local _, ws = Pearl.ramp(white, cfg)[cfg.rampSteps // 2]:ToHSV()
	t.ok(ws >= 0.12, `white pearls too: its ramp carries colour ({ws})`)
	local _, _, kv = Pearl.ramp(black, cfg)[1]:ToHSV()
	t.ok(kv < 0.35, "black stays dark face-on")
	t.near(Pearl.tone(1, 0, cfg), 0, 1e-4, "face-on and unlit: the start of the ramp")
	t.near(Pearl.tone(0, 0, cfg), 1, 1e-4, "edge-on: the end of the ramp")
	t.ok(Pearl.tone(0.8, 0, cfg) < Pearl.tone(0.5, 0, cfg) and Pearl.tone(0.5, 0, cfg) < Pearl.tone(0.2, 0, cfg), "the colour moves along the ramp as the surface turns away")
	t.ok(Pearl.tone(0.8, 1, cfg) > Pearl.tone(0.8, 0, cfg) + 0.05, "a point facing the sun is further along the ramp")
	t.near(Pearl.tone(0, 1, cfg), 1, 1e-4, "the ramp is clamped at its end")
	t.near(Pearl.tone(2, -1, cfg), 0, 1e-4, "and at its start")

	-- Pearl Oud (the owner, 2026-12-19, with photos of candy maroon cars:
	-- "make a pearl red/maroon/oud that we have"): Oud under Pearl has its
	-- own colours, near black where the body turns away, wine face-on,
	-- crimson where the sun is on it. A second look runs to orange (their
	-- last two photos, "maybe a different red/orange pearl").
	-- (Oud's two looks became the paints Pearl Red and Pearl Ember the
	-- same day; Oud is a plain colour again.)
	local pp = CosmeticsConfig.render.pearlPaints
	t.eq(pp.paint_oud, nil, "Oud is a plain colour")
	local oudSet = pp.paint_pearl_red
	local oudPaint = (CosmeticsConfig.byId.paint_pearl_red :: any).color :: Color3
	t.eq(Pearl.paintLook(cfg, oudSet, nil).stops, Pearl.paintLook(cfg, oudSet, "wine").stops, "no choice: the first look")
	t.eq(Pearl.paintLook(cfg, oudSet, "nope").stops, Pearl.paintLook(cfg, oudSet, "wine").stops, "an unknown look: the first")
	local highs: { [string]: number } = {}
	local pairs: { { set: Pearl.PaintSet, id: string } } = { { set = pp.paint_pearl_red, id = "wine" }, { set = pp.paint_pearl_ember, id = "ember" } }
	for _, pair in pairs do
		local id = pair.id
		local c = Pearl.paintLook(cfg, pair.set, id)
		t.ok(c.stops ~= nil and #(c.stops :: { Color3 }) >= 3, `{id}: a list of colours`)
		local r = Pearl.ramp(oudPaint, c)
		t.eq(#r, c.rampSteps + 1, `{id}: a colour per step`)
		local _, _, vEdge = r[1]:ToHSV()
		local hHi, _, vHigh = r[#r]:ToHSV()
		highs[id] = (hHi + 0.5) % 1 -- red at 0.5, orange above
		t.ok(vEdge < 0.15, `{id}: turned away it is near black ({vEdge})`)
		t.ok(vHigh > 0.75, `{id}: in the sun it is bright ({vHigh})`)
		local band = 0
		for i = 1, #r do
			local h, s = r[i]:ToHSV()
			t.ok((h <= 0.11 or h >= 0.92) and s >= 0.6, `{id}: every colour is a deep red ({i}: h {h}, s {s})`)
			if i > 1 then
				band = math.max(band, dist(r[i], r[i - 1]))
			end
		end
		t.ok(band < 0.08, `{id}: no step shows as a band ({band})`)
		local face, edge, sunny = Pearl.tone(1, 0, c), Pearl.tone(0, 0, c), Pearl.tone(1, 1, c)
		t.ok(face >= 0.3 and face <= 0.7, `{id}: face-on in the shade it is the middle of its colours ({face})`)
		t.ok(edge < face - 0.2, `{id}: darker as the surface turns away ({edge})`)
		t.ok(sunny > face + 0.2, `{id}: brighter where the sun is on it ({sunny})`)
		-- A car without a shell of its own takes the same colours, whole.
		local _, _, vDark = Pearl.flop(oudPaint, 0, c, 0):ToHSV()
		local _, _, vBright = Pearl.flop(oudPaint, 1, c, 1):ToHSV()
		t.ok(vBright > vDark + 0.2, `{id}: without a shell, lit side-on is brighter than end-on in shade`)
	end
	t.ok(highs.ember ~= nil and highs.ember > highs.wine + 0.02, "Ember's bright end is more orange than Wine's")
	for paintId in CosmeticsConfig.render.pearlPaints do
		t.ok(CosmeticsConfig.byId[paintId] ~= nil and CosmeticsConfig.byId[paintId].category == "paint", `{paintId} is a paint`)
	end
	-- The main pearl's ramp still starts face-on and travels away.
	t.near(Pearl.tone(1, 0, cfg), 0, 1e-4, "main: face-on unlit is still the start")

	-- No shell over the paint: its look changed with the graphics quality.
	t.eq((cfg :: any).rimTransparency, nil, "no sheen shell")

	-- The items (2026-12-19, the owner: "sepperate them from the 'base"
	-- colors ... make them their own paint that works sepperately and can
	-- have the other finishes be applied to them ... remove pearl as a
	-- general finish").
	t.ok(CosmeticsConfig.byId.finish_chrome == nil, "Chrome is no longer a paint finish")
	t.ok(CosmeticsConfig.byId.finish_pearl == nil, "Pearl is no longer a finish")
	t.ok(CaseConfig.items.finish_pearl == nil, "the case no longer drops the Pearl finish")
	local pearls = 0
	for _, item in CosmeticsConfig.items do
		if item.pearl then
			pearls += 1
			t.eq(item.category, "paint", `{item.id}: only a paint pearls`)
			t.ok(pp[item.id] ~= nil, `{item.id}: has its pearl looks`)
			t.ok(item.color ~= nil, `{item.id}: has a colour for its swatch`)
			t.ok(item.price >= 20000, `{item.id}: priced over the plain paints`)
		end
	end
	for id in pp do
		t.ok(CosmeticsConfig.byId[id] ~= nil and (CosmeticsConfig.byId[id] :: any).pearl == true, `{id}: a pearl paint`)
	end
	t.ok(pearls >= 3, "Pearl Purple, Pearl Red and Pearl Ember")
	for _, id in { "paint_pearl_purple", "paint_pearl_red", "paint_pearl_ember" } do
		t.ok(CaseConfig.items[id] ~= nil, `{id} drops from the case`)
	end
	-- Every finish goes on a pearl paint: Factory and Gloss wear the pearl
	-- coat, the others their own material over the pearl colours.
	t.ok(cfg.coat.finish_stock == true and cfg.coat.finish_gloss == true, "Factory and Gloss wear the pearl coat")
	t.ok(not cfg.coat.finish_matte and not cfg.coat.finish_metallic, "Matte and Metallic wear their own")
	for id in cfg.coat do
		t.ok(CosmeticsConfig.byId[id] ~= nil, `{id} is a finish`)
	end
end
