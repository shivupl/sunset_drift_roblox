--!strict
-- The garage's interior looks (GarageThemes), as the owner narrowed them on
-- 2026-12-06 ("narrow down to 5 6 8 9", then "lets go with room 3"): the
-- four rooms in Studio's cycle, Majlis Garage the main one and first; an unknown choice falls back to it; every look is indoor
-- (Sundown's room, its doors shut, its sun let in from overhead) with a
-- dressing of its own; its lights stay inside the room and inside the light
-- budget (the view suspends the lamp pool, and a client holds at most
-- WorldConfig.lamps.maxLiveLights = 12 live lights, one of them a dune
-- campfire); it names a studio sky that exists; and its grading is sane.
-- The bases the four are lit from, and the dealership's showroom, are not
-- looks.
local GarageThemes = require(script.Parent.Parent.GarageThemes)
local Tests = require(script.Parent)
type T = Tests.T

local MAX_LIGHTS = 10 -- 12, less the campfire, less one spare
local TYPES = { SpotLight = true, SurfaceLight = true, PointLight = true }
-- Majlis Garage first: the owner's pick (2026-12-06, "lets go with room 3").
-- Then the same room in a low warm sun, beside it to compare (2026-12-27).
local LOOKS = { "majlisGarage", "majlisVivid", "oldGarage", "bodyShop", "collector" }

return function(t: T)
	t.eq(#GarageThemes.order, #LOOKS, "the looks in the cycle")
	for i, id in LOOKS do
		t.eq(GarageThemes.order[i], id, `{id} is look {i}, in the owner's order`)
	end
	t.eq(GarageThemes.MAIN, "majlisGarage", "Majlis Garage is the main look")
	t.eq(GarageThemes.MAIN, GarageThemes.order[1], "the main look is first in the cycle")
	local listed: { [string]: boolean } = {}
	for _, id in GarageThemes.order do
		listed[id] = true
		t.ok(GarageThemes.themes[id] ~= nil, `{id} in order is a look`)
	end
	for id, theme in GarageThemes.themes do
		-- The packs' outdoor stages open from the store alone: never a look
		-- the garage can be turned to.
		if theme.kind == "stage" then
			t.ok(listed[id] == nil, `{id} is a pack's stage, not in the cycle order`)
			continue
		end
		-- The dealership's room is forced while it is open, not chosen (the
		-- dusk glass showroom and the sunlit one before it stay, unused).
		t.ok(listed[id] == true or table.find(GarageThemes.DEALER_ROOMS, id) ~= nil or id == "showroom" or id == "sunShowroom", `{id} is in the cycle order`)
	end
	t.ok(table.find(GarageThemes.DEALER_ROOMS, GarageThemes.DEALER) ~= nil, "the dealership's room is one of its rooms")
	t.eq(GarageThemes.dealer("nonsense"), GarageThemes.DEALER, "an unknown room: the dealership's own")
	-- Round six: the Atrium's layout in Golden Hour's light, and Golden Hour
	-- polished; the rest removed. Round seven: both again with a photograph
	-- in the glass, the first two kept.
	-- Then narrowed to the two views.
	t.eq(#GarageThemes.DEALER_ROOMS, 2, "the two views: the pick and the one kept")
	for _, id in { "bayAtriumView", "bayGoldenView" } do
		local d = GarageThemes.themes[id]
		local w = if d and d.showBay then d.showBay.window else nil
		local ph = if w then w.photo else nil
		t.ok(ph ~= nil and ph.horizon > 0 and ph.horizon < 1 and ph.sunX > 0 and ph.sunX < 1 and string.find(ph.image, "^rbxassetid://%d+$") ~= nil, `{id}: a photograph in its glass`)
		t.ok(w ~= nil and w.streak ~= nil and w.sunDisc ~= nil, `{id}: the low sun's path on its floor`)
		local pf = if d and d.showBay then d.showBay.platform else nil
		t.ok(pf ~= nil and pf.reflectance >= 0 and pf.reflectance < 1 and (pf.apron == nil or pf.apron.widthM > 0), `{id}: a platform for the turntable`)
	end
	local gv, ga = GarageThemes.themes.bayGoldenView, GarageThemes.themes.bayAtriumView
	t.ok(gv ~= nil and ga ~= nil and gv.showBay ~= nil and ga.showBay ~= nil and gv.showBay.floor == ga.showBay.floor and gv.showBay.ceiling == ga.showBay.ceiling and gv.showBay.ceilingM == ga.showBay.ceilingM, "Golden View: the Atrium View's floor and roof")
	t.eq(GarageThemes.DEALER, "bayAtriumView", "the dealership's room: the Atrium View")
	for _, gone in { "bayGoldenAtrium", "bayGolden", "bayShowroom", "bayAtrium", "bayGarage", "bayNight", "studioLoft", "studioGallery", "studioDusk", "hallMorning", "hallGallery", "hallSunset", "gtaGarage", "gtaWindows", "gtaView" } do
		t.ok(GarageThemes.themes[gone] == nil, `{gone} is removed`)
	end
	-- The showrooms.
	for _, room in GarageThemes.DEALER_ROOMS do
		local d = GarageThemes.themes[room]
		local b = if d then d.showBay else nil
		t.ok(b ~= nil and d ~= nil and d.kind == "showroom", `{room}: a detailed showroom`)
		if b and d then
			local r = GarageThemes.room
			local lens: { [string]: number } = { back = r.splitX + 0.27 - r.leftX, left = r.frontZ - r.backZ, side = r.frontZ - r.backZ }
			t.ok(b.ceilingM > 2.8 and b.ceilingM < r.ceilingY, `{room}: a raised ceiling, under the shell's`)
			for _, pr in b.props do
				local len = lens[pr.wall]
				t.ok(len ~= nil and pr.atM >= 0 and pr.atM + (pr.lengthM or 1) <= len, `{room}: its {pr.kind} stands on its wall`)
			end
			local w = b.window
			if w then
				local len = lens[w.wall]
				t.ok(len ~= nil and w.centreM - w.widthM / 2 >= 0.3 and w.centreM + w.widthM / 2 <= len - 0.3, `{room}: its window inside its wall`)
				t.ok(w.headM <= b.ceilingM - 0.5 and w.sillM >= 0, `{room}: its window under the roof's beams`)
			end
			-- Nothing stands in another's way along a wall (the lounge's rug and
			-- armchairs reach 1.15 m past the sofa, the desk's slat panel
			-- 0.25 m past the desk; the screen hangs over the sofa).
			local spans: { [string]: { { a: number, b: number, what: string } } } = {}
			local function place(wall: string, a: number, b: number, what: string)
				spans[wall] = spans[wall] or {}
				for _, o in spans[wall] do
					t.ok(b <= o.a or a >= o.b, `{room}: its {what} clears its {o.what} on the {wall} wall`)
				end
				table.insert(spans[wall], { a = a, b = b, what = what })
			end
			for _, pr in b.props do
				if pr.kind ~= "tv" then
					local reach = if pr.kind == "lounge" then 1.15 elseif pr.kind == "desk" then 0.25 else 0
					place(pr.wall, pr.atM - reach, pr.atM + (pr.lengthM or 1) + reach, pr.kind)
				end
			end
			if w then
				local side = if w.drapes then 0.6 else 0.1
				place(w.wall, w.centreM - w.widthM / 2 - side, w.centreM + w.widthM / 2 + side, "window")
			end
			local sw = b.slatWall
			if sw then
				place("back", -r.leftX - sw.widthM / 2, -r.leftX + sw.widthM / 2, "slat wall")
			end
			t.ok(d.env.sun ~= nil and d.env.dof == nil, `{room}: the overhead sun, no depth of field`)
		end
	end
	for _, id in { "detailBay", "bayLights", "sundown", "tungsten", "studio", "serviceBay" } do
		t.ok(GarageThemes.themes[id] == nil, `{id} is no longer a look`)
	end
	t.ok(GarageThemes.base.detailBay ~= nil and GarageThemes.base.bayLights ~= nil, "the two lights the rooms are built from are kept as bases")
	t.eq(GarageThemes.resolve(nil), GarageThemes.MAIN, "no choice: the main look")
	t.eq(GarageThemes.resolve("tungsten"), GarageThemes.MAIN, "a removed look: the main look")
	t.eq(GarageThemes.resolve("collector"), "collector", "a known choice stays")

	local r = GarageThemes.room
	t.ok(r.backZ < 0 and r.frontZ > 0 and r.leftX < 0 and r.splitX > 0, "the room surrounds the turntable")
	t.ok(r.ceilingY > 4 and r.ceilingY < 6.5, "the dropped ceiling is under the roof (6.5 m eaves)")

	for _, id in GarageThemes.order do
		local th = GarageThemes.themes[id]
		t.eq(th.kind, "sundown", `{id}: built in Sundown's room`)
		t.ok(th.indoor == true, `{id}: indoor (doors shut, the sun in from overhead)`)
		t.ok(th.dressing ~= nil, `{id}: a dressing of its own`)
		local env = th.env
		local sun = env.sun
		t.ok(sun ~= nil, `{id}: lit by its own sun`)
		if sun then
			-- 60 degrees up or more: the ceiling's light, not a low sun. The
			-- vivid majlis's stands 35 up, for a lit and a shaded side.
			local least = if id == "majlisVivid" then 0.5 else 0.85
			t.ok(sun.toM.Unit.Y > least, `{id}: how high the sun stands ({sun.toM.Unit.Y})`)
			t.ok(sun.brightness > 0 and sun.brightness <= 3, `{id}: sun brightness in 0..3`)
		end
		t.ok((th.bakedGlowView or 1) == 0, `{id}: the shell's painted-on light is off in the view`)
		-- A lit pendant adds its SpotLight (GarageInterior.lights).
		local lit = 0
		for i, pd in th.pendants or ({} :: { GarageThemes.Pendant }) do
			local p = pd.positionM
			if pd.brightness > 0 then
				lit += 1
			end
			t.ok(p.Y > 2.4 and p.Y < r.ceilingY, `{id} pendant {i}: hung above head height, under the roof`)
			t.ok(p.X > r.leftX and p.X < r.splitX and p.Z > r.backZ and p.Z < r.frontZ, `{id} pendant {i}: inside the display bay`)
			t.ok(pd.brightness >= 0 and pd.brightness <= 2, `{id} pendant {i}: brightness in 0..2`)
		end
		local total = #th.lights + lit
		t.ok(total >= 1 and total <= MAX_LIGHTS, `{id}: 1..{MAX_LIGHTS} view lights ({total})`)
		for i, sg in th.signs or ({} :: { GarageThemes.Sign }) do
			t.ok(sg.positionM.Z < r.backZ + 0.2, `{id} sign {i}: on the back wall`)
			t.ok(sg.neon or sg.background ~= nil, `{id} sign {i}: a tin sign has a background`)
		end
		for i, l in th.lights do
			local p = l.positionM
			t.ok(TYPES[l.type] == true, `{id} light {i}: a known type`)
			t.ok(p.X > r.leftX - 0.01 and p.X < 19.1 and p.Z > r.backZ - 0.01 and p.Z < r.frontZ + 0.01, `{id} light {i}: inside the building`)
			t.ok(p.Y > 0 and p.Y < r.ceilingY, `{id} light {i}: between the floor and the ceiling`)
			t.ok(l.brightness > 0 and l.brightness <= 3, `{id} light {i}: brightness in 0..3`)
			t.ok(l.rangeM > 0 and l.rangeM / 0.28 <= 60 + 1e-6, `{id} light {i}: range within the engine's 60 studs`)
		end
		t.ok(GarageThemes.skies[env.sky] ~= nil, `{id}: its studio sky ({env.sky}) exists`)
		t.ok(env.bloom.threshold >= 0.8, `{id}: bloom threshold keeps lit paint from glowing`)
		t.ok(math.abs(env.grade.contrast) <= 0.3 and math.abs(env.grade.saturation) <= 0.3, `{id}: a gentle grade`)
		if env.dof then
			t.ok(env.dof.farIntensity >= 0 and env.dof.farIntensity <= 0.4, `{id}: background softened, not smeared`)
			t.ok(env.dof.inFocusRadiusM >= 3, `{id}: the whole car stays in focus`)
		end
		t.ok(th.floorReflect <= th.floorReflectView, `{id}: the floor shines more in the view than to passers-by`)
		t.ok(th.floorReflect <= 0.05, `{id}: outside the view the floor barely mirrors anything`)
	end

	for name, box in GarageThemes.skies do
		for _, face in { "side", "up", "down" } do
			local id = (box :: any)[face]
			t.ok(type(id) == "number" and id > 0, `sky {name}: {face} is an asset id`)
		end
		t.ok(string.find(GarageThemes.skyImage(box.side), tostring(box.side), 1, true) ~= nil, `sky {name}: the image link carries the id`)
	end
end
