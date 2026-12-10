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
local FOUR = { "majlisGarage", "oldGarage", "bodyShop", "collector" }

return function(t: T)
	t.eq(#GarageThemes.order, #FOUR, "four looks in the cycle")
	for i, id in FOUR do
		t.eq(GarageThemes.order[i], id, `{id} is look {i}, in the owner's order`)
	end
	t.eq(GarageThemes.MAIN, "majlisGarage", "Majlis Garage is the main look")
	t.eq(GarageThemes.MAIN, GarageThemes.order[1], "the main look is first in the cycle")
	local listed: { [string]: boolean } = {}
	for _, id in GarageThemes.order do
		listed[id] = true
		t.ok(GarageThemes.themes[id] ~= nil, `{id} in order is a look`)
	end
	for id in GarageThemes.themes do
		-- The dealership's room is forced while it is open, not chosen (the
		-- dusk glass showroom and the sunlit one before it stay, unused).
		t.ok(listed[id] == true or table.find(GarageThemes.DEALER_ROOMS, id) ~= nil or table.find(GarageThemes.PICTURE_ROOMS, id) ~= nil or id == "showroom" or id == "sunShowroom", `{id} is in the cycle order`)
	end
	t.ok(table.find(GarageThemes.DEALER_ROOMS, GarageThemes.DEALER) ~= nil, "the dealership's room is one the ROOM chip walks")
	t.eq(GarageThemes.dealer("nonsense"), GarageThemes.DEALER, "an unknown room: the dealership's own")
	-- Every room so far is on the ROOM chip (the owner, round four: "let me
	-- pick between all").
	for _, list in { GarageThemes.BAY_ROOMS, GarageThemes.STUDIO_ROOMS, GarageThemes.PICTURE_ROOMS } do
		for _, id in list do
			t.ok(table.find(GarageThemes.DEALER_ROOMS, id) ~= nil, `{id} is on the ROOM chip`)
		end
	end
	t.eq(#GarageThemes.DEALER_ROOMS, #GarageThemes.BAY_ROOMS + #GarageThemes.STUDIO_ROOMS + #GarageThemes.PICTURE_ROOMS, "the ROOM chip walks each room once")
	-- The detailed garage showrooms (round four).
	for _, room in GarageThemes.BAY_ROOMS do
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
			local sh = b.shutter
			if sh then
				local len = lens[sh.wall]
				t.ok(len ~= nil and sh.atM >= 0.2 and sh.atM + sh.widthM <= len - 0.2 and sh.heightM + 0.42 < b.ceilingM, `{room}: its shutter on its wall`)
			end
			t.ok(d.env.sun ~= nil and d.env.dof == nil, `{room}: the overhead sun, no depth of field`)
		end
	end
	-- The built rooms (2026-12-10, round three: no pictures).
	for _, room in GarageThemes.STUDIO_ROOMS do
		local d = GarageThemes.themes[room]
		local st = if d then d.studio else nil
		t.ok(st ~= nil and d ~= nil and d.hall == nil, `{room}: a room built of parts, no pictures`)
		if st then
			local r = GarageThemes.room
			t.ok(st.ceilingM > 2.8 and st.ceilingM < r.ceilingY, `{room}: a raised ceiling, under the shell's`)
			local w = st.window
			local len = if w.wall == "back" then r.splitX + 0.27 - r.leftX elseif w.wall == "left" then r.frontZ - r.backZ else 0
			t.ok(len > 0, `{room}: its window is on the back or the left wall`)
			t.ok(w.centreM - w.widthM / 2 >= 0.3 and w.centreM + w.widthM / 2 <= len - 0.3, `{room}: its window stands inside its wall`)
			local under = st.ceilingM - (if st.beams then st.beams.headerM else 0) - 0.1
			t.ok(w.sillM >= 0 and w.headM > w.sillM + 1 and w.headM <= under, `{room}: its window under the ceiling and its beams`)
			t.ok(w.panes >= 1 and w.horizonM > w.sillM - 1.5 and w.horizonM < w.headM + 1.6, `{room}: panes, and the horizon on the drawn outside`)
			local sl = st.slats
			if sl then
				local a, b = sl.centreM - sl.widthM / 2, sl.centreM + sl.widthM / 2
				t.ok(a >= 0 and b <= r.splitX + 0.27 - r.leftX and sl.heightM < st.ceilingM, `{room}: its slat panel on the back wall`)
				local clear = w.wall ~= "back" or b <= w.centreM - w.widthM / 2 or a >= w.centreM + w.widthM / 2 or sl.heightM <= w.sillM
				t.ok(clear, `{room}: its slat panel clear of the window`)
			end
		end
		local sun = if d then d.env.sun else nil
		t.ok(sun ~= nil and sun.toM.Unit.Y > 0.9, `{room}: the sun is the ceiling's light, nearly overhead`)
		t.ok(d ~= nil and d.env.dof == nil, `{room}: no depth of field`)
	end
	-- The picture rooms before them, kept unused.
	for _, room in GarageThemes.PICTURE_ROOMS do
		local d = GarageThemes.themes[room]
		t.ok(d ~= nil and d.kind == "showroom", "the dealership's room is a showroom")
		local hall = if d then d.hall else nil
		t.ok(hall ~= nil, "the dealership: the GTA garage, its walls pictures")
		if hall then
			local r = GarageThemes.room
			local tall = hall.ceilingM - r.floorY
			t.ok(hall.ceilingM > 2.8 and hall.ceilingM < r.ceilingY, "the dealership: a garage's ceiling, under the shell's")
			local lengths = { left = r.frontZ - r.backZ, back = r.splitX + 0.27 - r.leftX, side = r.frontZ - r.backZ }
			local walls: { [string]: GarageThemes.HallWall } = { left = hall.left, back = hall.back, side = hall.side }
			for side, w in walls do
				local pic = w.picture
				t.eq(#pic.tiles, pic.cols * pic.rows, `the dealership's {side} wall: a tile for every cell`)
				t.ok(pic.tilePx.X <= 1024 and pic.tilePx.Y <= 1024, `the dealership's {side} wall: tiles within Roblox's 1024 px`)
				-- Not stretched: its width is the wall's height at the picture's aspect.
				local aspect = pic.tilePx.X * pic.cols / (pic.tilePx.Y * pic.rows)
				t.ok(math.abs(pic.widthM / tall - aspect) < 0.02, `the dealership's {side} wall: the picture is not stretched`)
				t.ok(w.fromM >= -0.01 and w.fromM + pic.widthM <= lengths[side] + 0.01, `the dealership's {side} wall: the picture is on its wall`)
			end
		end
		local sun = if d then d.env.sun else nil
		t.ok(sun ~= nil and sun.toM.Unit.Y > 0.9, "the dealership's sun is the ceiling's light, nearly overhead")
		t.ok(d ~= nil and d.env.dof == nil, "the dealership: no depth of field")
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
			-- 60 degrees up or more: the ceiling's light, not a low sun.
			t.ok(sun.toM.Unit.Y > 0.85, `{id}: the sun comes from overhead ({sun.toM.Unit.Y})`)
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
