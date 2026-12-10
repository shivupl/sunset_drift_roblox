--!strict
-- The garage's interior looks: how the display bay is dressed, lit and graded
-- while a player is in it. The owner, 2026-11-09: "work heavily on the garage
-- aesthetics. 1. the garage interior making it more appealing, you can create
-- multiple versions ... 2. the garage lighting - needs to be optimal and needs
-- to be best to show car edits ... quality work reflective of a tripleA title".
--
-- DETAIL BAY is the main look since 2026-12-06; it, Bay Lights, the working
-- garages and the fresh rooms (below) are the indoor looks, Sundown's brick
-- room with its doors shut and the sun let in from overhead, and are what
-- the ROOM chip in a phone's garage walks (`walk`). Sundown (main 2026-11-12
-- to 12-06, its doors open on the evening) was removed with four others
-- that day; its table stays as SUNDOWN, the rooms' base and the
-- dealership's light. Tungsten (main until 2026-11-12), Tungsten Bright,
-- Tungsten Low, After Hours, Golden Bay, and the first cut's Studio,
-- Gallery and Workshop remain behind T. In Studio, T cycles every look
-- while the garage view is open (the LocalPlayer attribute GarageTheme
-- holds the choice); players get Detail Bay.
--
-- The client (Garage/GarageInterior) builds the dressing on every client from
-- this, over the server's shell (WorldConfig.garage), and while the view is
-- open swaps in the look's lights, sky, ambient and grading (GarageView).
--
-- Positions are metres in the view frame (GarageConfig): origin at the
-- turntable's top centre, -Z into the garage (the back wall), +X toward the
-- lift bay, +Y up. The display bay's inside, measured from the shell on
-- 2026-11-09: back wall face z -6.06, front wall face z 9.26 (the door is
-- x -2.5..2.5 there, 4 m high), left wall face x -6.16, the line of columns
-- between the bays x 6.5 (columns at z 4.1 and -1.9), floor top y -0.03,
-- roof beams' underside y 6.1. The full framing's eye is about
-- (-4.1, 1.5, 7.0) looking at the back-right corner, so what fills the
-- screen behind the car is the back wall and the lift bay beyond the columns.
-- (A look may put the eye on the other side, `yawDeg`: Sundown's is about
-- (4.1, 1.5, 7.0), looking at the back-left corner.)
local GarageThemes = {}

GarageThemes.ATTRIBUTE = "GarageTheme"

-- The room, view frame metres (see the header).
GarageThemes.room = {
	backZ = -6.06,
	frontZ = 9.26,
	leftX = -6.16,
	splitX = 6.5, -- the column line between the display and lift bays
	floorY = -0.03,
	ceilingY = 6.05, -- a dropped ceiling, just under the roof beams
	door = { halfWidthM = 2.5, heightM = 4 },
	columnsZ = { 4.1, -1.9 },
	turntableRadiusM = 2.7,
}

-- One of the view's lights: aimed at the turntable's centre
-- GarageConfig.aimHeightM up unless `aimM` says where. Range is capped at the
-- engine's 60 studs (16.8 m). Brightness is for the default sky option (the
-- view scales it by the option's exposure, GarageConfig.aimHeightM's note).
export type Light = {
	type: string, -- "SpotLight" | "SurfaceLight" | "PointLight"
	positionM: Vector3,
	aimM: Vector3?,
	brightness: number,
	rangeM: number,
	angleDeg: number,
	color: Color3,
	sizeM: number?,
	shadows: boolean?,
}

-- The view's grading, on Lighting while the view is open and put back after.
export type Env = {
	-- The studio sky the paint and floor reflect (GarageThemes.skies).
	sky: string,
	-- Lighting.Ambient: what the room's unlit faces show. Low reads as a dark
	-- room with the car lit; high flattens it.
	ambient: Color3,
	-- Lighting.OutdoorAmbient while the view is open (put back after): what a
	-- face open to the sky shows. A room of glass is open to it, and the
	-- world's (128/110/100) lit the showroom's white car flat (2026-11-17).
	-- nil keeps the world's.
	outdoorAmbient: Color3?,
	-- Over the world's bloom while the view is open.
	bloom: { intensity: number, size: number, threshold: number },
	grade: { brightness: number, contrast: number, saturation: number, tint: Color3 },
	-- Depth of field: the background softens behind the car, which stays
	-- sharp (focus follows the camera's distance to the car).
	dof: { farIntensity: number, inFocusRadiusM: number }?,
	-- The world's Atmosphere while the view is open (put back after): its
	-- Density and Haze. The world's evening haze (0.2 and 0.9, orange) fogs
	-- a room too: with it Sundown was dim and orange from wall to wall (the
	-- owner, 2026-11-12: "lighting is still off, reffer to the image
	-- again"). A look that does not say keeps the world's.
	atmosphere: { density: number, haze: number }?,
	-- The sun while the view is open (put back after). The place's lighting
	-- is ShadowMap: a lamp of the view's adds light to whatever is near it
	-- whichever way a surface faces, so under lamps alone a car is one flat
	-- tone (a white one, one flat white: the owner, 2026-11-13, of Sundown
	-- beside its concept, "you can see a clear difference here ... make sure
	-- it matches way more"). Only the sun lights a surface by the way it
	-- faces, and only the sun casts a shadow. So a look may bring it in
	-- through its doors: the hour and the latitude that put it at `toM` (the
	-- way to the sun from the turntable, view frame, a unit; read back and
	-- checked when the view opens, since they hold only while the garage
	-- faces the way it does in the world), its strength (Lighting.Brightness),
	-- its colour (ColorShift_Top) and the view's own exposure. With one the
	-- view looks the same under either of the player's skies, and its lights
	-- are not scaled by the sky's exposure.
	sun: { toM: Vector3, clockTime: number, latitude: number, brightness: number, color: Color3, exposure: number }?,
	-- Lighting.ShadowSoftness while the view is open (the world's when not
	-- given): softer edges hide the shadow map's steps on a phone.
	shadowSoftness: number?,
}

-- A hanging enamel lamp (the cozy looks): its shade's centre in the view
-- frame, and the SpotLight it throws straight down. The view adds the light
-- to the look's own (GarageInterior.lights).
export type Pendant = { positionM: Vector3, brightness: number, rangeM: number, angleDeg: number }

-- Sundown's bay: a brick workshop with two roller doors in the display
-- bay's left wall (shut in the view since 2026-12-06, when Sundown, which
-- opened them on the evening, was removed).
--   doors    each opening along the left wall, view-frame z from and to
--     (read off the concept from the view's eye: the far door fills 30 to
--     40% of the screen's width, the near one 4 to 27%), and their height
--   wallM    the brick wall's thickness (the doors' reveals)
--   columnsX steel columns against the back wall
export type Bay = {
	doors: { { z0: number, z1: number } },
	doorHeightM: number,
	wallM: number,
	columnsX: { number },
}

-- Text on the back wall: a painted tin sign, or glowing neon.
-- The dealership's showroom (kind "showroom"): the display bay with glass
-- for its left and back walls and a painted desert behind each.
--   wallM, paneM, mullionM   the glass wall: how thick, a pane's width, a
--             mullion's; sillM and headM the steel under and over the glass;
--             transomM a bar across it at that height
--   clear     the glass's Transparency
--   outM      how far behind a wall its painting stands; heightM its height;
--             horizonM where the painting's horizon (horizonAt of the way up
--             it) stands over the floor: the eye's height, so the dunes
--             meet the eye
--   left, back   each painting's width along its wall and its image, cut
--             into tiles left to right as seen from the room (an image
--             uploads at 1024 px a side at most, so a wide one goes up in
--             pieces)
export type Glass = {
	wallM: number,
	paneM: number,
	mullionM: number,
	sillM: number,
	headM: number,
	transomM: number,
	clear: number,
	outM: number,
	heightM: number,
	horizonM: number,
	horizonAt: number,
	-- The desert painted outside each glass wall (the glass showroom); a
	-- look with `glow` has none.
	left: Painting?,
	back: Painting?,
	-- The sunlit showroom (2026-12-09): the back wall is solid plaster
	-- (colours `back`) and only the left wall is glass, so the low sun
	-- through it lays the windows' light and the mullions' shadows across
	-- the floor and up that wall.
	backSolid: boolean?,
	-- Outside the glass, plain bright daylight instead of a painting: a
	-- Neon wall this colour `outM` out (no picture to blur on a phone).
	glow: Color3?,
	-- The windows' light in the polished floor, drawn (no image): a band of
	-- `color` under each pane (one every `paneM`) from the wall's foot into
	-- the room, `alpha` see-through at the wall and fading out over `depthM`.
	sheen: { depthM: number, alpha: number, color: Color3 }?,
	-- The walls the eye sees as pictures with their light painted in (the
	-- dealership since 2026-12-09, tools/concepts/make_dealer_room_jobs.py):
	-- the window wall on the left, the sunlit plaster behind the car. In
	-- place of the glass and its real light; `glow` and `left`/`back`
	-- (outside) are not needed with them.
	-- `side`: the wall right of the back one, painted the back picture's
	-- shade at its right edge, top to foot.
	painted: { left: Painting, back: Painting, side: { top: Color3, foot: Color3 }? }?,
	-- The floor's reflection of each glass wall: how far it reaches into the
	-- room, how see-through, and its picture (tools/concepts/reflect.swift).
	reflect: { depthM: number, clear: number, left: string, back: string }?,
	-- The thin gold line round the turntable's top: how far in from its edge,
	-- and how wide.
	inlay: { inM: number, lineM: number }?,
}

-- The dealership as a GTA style garage (2026-12-10; a showroom with `hall`
-- in place of `glass`): a room `ceilingM` high (the view-frame Y of its
-- ceiling) whose three walls the eye sees are each a generated straight-on
-- picture (tools/concepts/make_gta_garage_jobs.py) laid unlit on a plain
-- wall, its floor a polished concrete picture with the pictures' blurred
-- reflections at their feet, and real LED strips in a dark ceiling. Every
-- surface behind the car is unlit, so the room looks as generated; only the
-- car and the turntable take the sun.
--   picture   the wall's picture; its widthM is the wall's height times the
--             picture's aspect, so nothing in it is stretched
--   fromM     where the picture's left end stands, metres along its wall
--             from the wall's left end as seen from the room
export type HallWall = { picture: Painting, fromM: number }
export type Hall = {
	ceilingM: number,
	-- The plain wall round each picture, unlit: a shade from `top` through
	-- `mid` (`midAt` of the way down) to `foot`, crossed by the pictures'
	-- thin light line `lineAt` of the way down, `lineM` thick.
	fill: { top: Color3, mid: Color3, foot: Color3, midAt: number, line: Color3, lineAt: number, lineM: number },
	-- Left to right as seen from the room: the left wall from the front to
	-- the back corner, the back wall from the left corner, the side wall
	-- from the back corner to the front.
	left: HallWall,
	back: HallWall,
	side: HallWall,
	-- The floor's picture, tinted (ImageColor3) to the room's light.
	floor: { image: string, tint: Color3 },
	-- Each picture's reflection at its foot (tools/concepts/reflect.swift):
	-- how far into the room, how see-through.
	reflect: { depthM: number, clear: number, left: string, back: string, side: string },
	-- The ceiling's LED strips: lines front to back at `xs`, and a cove line
	-- `coveInM` in from each of the three walls; `widthM` wide, in a dark
	-- `housing` twice as wide.
	strips: { xs: { number }, widthM: number, coveInM: number, color: Color3, housing: Color3 }?,
	-- Or a tall room's roof (2026-12-10, concept D's): the ceiling laid
	-- unlit in the theme's `ceiling` colour, steel beams front to back at
	-- `xs` (`widthM` wide, `depthM` deep) and a deeper header beam
	-- (`headerM`) along the top of each of the three walls.
	beams: { xs: { number }, widthM: number, depthM: number, headerM: number, color: Color3 }?,
	inlay: { inM: number, lineM: number }?,
}

-- The dealership as a room built of parts, no pictures (`studio`,
-- 2026-12-10, GarageInterior `buildStudio`). The owner, of the generated
-- walls: "too low quality... try to make everything a bit simpler make
-- more variations as detailed as the last ones but maybe without image
-- generation, you can have one window etc raised cieldings". Walls are
-- solid parts with an unlit shade (a gradient, sharp at any size); one
-- window cut through one wall, its frame real parts, the outside a drawn
-- sky, sand and far skyline behind it.
export type StudioWindow = {
	-- Which wall, and its middle along it from the wall's left end as seen
	-- from the room (the back wall from the left corner, the left wall from
	-- the front).
	wall: string, -- "back" | "left"
	centreM: number,
	widthM: number,
	sillM: number,
	headM: number,
	-- Tall panes across it, and a transom bar this far under the head.
	panes: number,
	transomM: number?,
	frame: Color3,
	-- The opening's depth (its reveal, lit by nothing but its shade).
	jambM: number,
	-- Outside: sky from `top` to `horizon`, the horizon `horizonM` up (about
	-- the eye's height), sand from `far` to `near` under it, a low far
	-- skyline in `skyline`; `spill` its glow on the floor in front.
	sky: { top: Color3, horizon: Color3 },
	horizonM: number,
	ground: { far: Color3, near: Color3 },
	skyline: Color3,
	spill: Color3,
}
export type Studio = {
	ceilingM: number,
	-- Every wall's shade, top to foot (`midAt` of the way down), unlit.
	walls: { top: Color3, mid: Color3, foot: Color3, midAt: number },
	skirting: { heightM: number, color: Color3 },
	-- A warm LED line along the top of each wall.
	cove: Color3?,
	window: StudioWindow,
	-- A walnut slat panel on the back wall, centred `centreM` along it,
	-- standing on the floor, its LED lines along its top and foot.
	slats: { centreM: number, widthM: number, heightM: number, slatM: number, gapM: number, wood: { Color3 }, back: Color3, led: Color3 }?,
	beams: { xs: { number }, widthM: number, depthM: number, headerM: number, color: Color3 }?,
	strips: { xs: { number }, widthM: number, coveInM: number, color: Color3, housing: Color3 }?,
	-- A low walnut sideboard along the left wall, from `fromM` off the back
	-- corner.
	sideboard: { fromM: number, lengthM: number, wood: Color3, legs: Color3 }?,
	inlay: { inM: number, lineM: number }?,
}

-- The dealership as a detailed garage showroom, GTA Online's garages the
-- bar (`showBay`, 2026-12-10, client Garage/GarageBay). The owner, of the
-- built rooms: "these shells look horrible way way way more detail
-- literally like a gta garage showroom for cars top tier 100x better". Real
-- materials and lights (troffers, wall washers scalloping the walls), steel
-- columns, panelled walls over a wainscot with a lit rail, a beamed roof,
-- painted bay lines, and props built of parts: tool chests, a workbench and
-- pegboard, tyre racks, wheels on the wall, a roller shutter, a lounge.
-- Walls are named as the studio's: "back", "left", "side"; `atM` along a
-- wall from its left end as seen from the room.
export type BayProp = { kind: string, wall: string, atM: number, lengthM: number?, color: Color3? }
export type BayRoom = {
	ceilingM: number,
	floor: { color: Color3, material: Enum.Material, reflectance: number, tileM: number?, seam: Color3?, lines: Color3?, lineXs: { number }? },
	wall: { color: Color3, material: Enum.Material, panelW: number, panelH: number, reveal: Color3 },
	wainscot: { heightM: number, color: Color3, material: Enum.Material, seamM: number, rail: Color3, led: Color3? },
	columns: { everyM: number, color: Color3, material: Enum.Material, clad: boolean },
	-- I-beams between the light rows; `coffered` adds them between the columns.
	ceiling: { color: Color3, coffered: boolean, beam: Color3 },
	lights: { rowsZ: { number }, colsX: { number }, panel: Vector2, color: Color3, brightness: number, range: number },
	washers: { everyM: number, color: Color3, brightness: number, can: Color3 },
	accent: Color3,
	window: StudioWindow?,
	-- The window's outside at night: lit windows in the far skyline.
	cityLights: Color3?,
	-- On the back wall behind the car (when no window is there): "neon"
	-- stripes, "slats" (walnut), or a lit "panel".
	feature: { kind: string, widthM: number, heightM: number, color: Color3, color2: Color3 }?,
	shutter: { wall: string, atM: number, widthM: number, heightM: number, color: Color3 }?,
	props: { BayProp },
	inlay: { inM: number, lineM: number }?,
}

-- A wall of the showroom's painted outside: `cols` x `rows` tiles, row by
-- row from the top left as seen from the room, each `tilePx` pixels.
-- A twin-tube batten hung from the ceiling on two chains: its centre, its
-- length, and which way it runs (along view-frame X, else along Z).
export type Batten = { positionM: Vector3, lengthM: number, alongX: boolean? }

export type Painting = { widthM: number, cols: number, rows: number, tilePx: Vector2, tiles: { string } }

export type Sign = { text: string, arabic: string?, positionM: Vector3, sizeM: Vector2, neon: boolean, color: Color3, background: Color3? }

export type Theme = {
	name: string,
	blurb: string,
	kind: string, -- the builder: "sundown" (every look's room) | "showroom" (the dealership)
	colors: { [string]: Color3 },
	-- The view's eye for this look, degrees round from the car's nose toward
	-- its right (GarageConfig.yawDeg when not given): negative puts it on
	-- the car's left, so the display bay's left wall is what the screen's
	-- left shows.
	yawDeg: number?,
	-- Sundown's room.
	bay: Bay?,
	-- Sundown's room with its doors shut (the indoor looks, 2026-12-06):
	-- the shutters stay down while the view is open, nothing outside is
	-- shown, and the shell's roof and outer walls cast no shadow, so the
	-- look's sun (env.sun) falls in from overhead as the ceiling's light.
	indoor: boolean?,
	-- What hangs from an indoor look's ceiling: twin-tube shop battens, or
	-- a detailing studio's honeycomb of LED bars.
	battens: { Batten }?,
	hexGrid: { x0: number, x1: number, z0: number, z1: number, y: number, edgeM: number, barM: number }?,
	-- The floor's and the walls' materials in Sundown's room (Concrete and
	-- Brick when not given).
	floorMaterial: Enum.Material?,
	wallMaterial: Enum.Material?,
	-- Sundown's room's dressing: "workshop" (unset: the bench, the roll cab,
	-- the chests, the tyres) or one of GarageInterior's rooms.
	dressing: string?,
	-- The showroom's glass walls.
	glass: Glass?,
	-- The showroom as a GTA style garage (the dealership since 2026-12-10).
	hall: Hall?,
	studio: Studio?,
	-- The detailed garage showrooms (round four, client Garage/GarageBay).
	showBay: BayRoom?,
	-- Enamel pendants hung from the ceiling, and signs on the back wall.
	pendants: { Pendant }?,
	signs: { Sign }?,
	-- The interior's painted-on light while the view is open, as a factor
	-- on GarageConfig.bakedGlow: below 1 the shell stops lighting itself, so
	-- the room is lit by the look's lights and keeps its shadows.
	bakedGlowView: number?,
	-- The glossy floor's Reflectance while the view is open (it shows the
	-- studio sky's panels); outside the view the floor keeps `floorReflect`
	-- so it does not mirror the sunset to someone walking past.
	floorReflectView: number,
	floorReflect: number,
	lights: { Light },
	env: Env,
}

-- The studio skies (tools/garage/studio_sky.py, uploaded 2026-11-09): image
-- asset ids, one image for the four walls, one up, one down. Roblox's
-- Reflectance shows the Sky's skybox, not the room, so indoors a shiny car
-- showed sunset clouds and red gloss read pink; with the dark box red reads
-- deep, with the box's softboxes streaking down the doors (measured on the
-- turntable 2026-11-09, through the images' thumbnails). The view swaps a
-- sky in only once all three images have loaded (a fresh upload is not
-- served until it clears moderation); until then the paint reflects the
-- world's sky as before. Thumbnails (rbxthumb) are not used as sky faces:
-- Studio's 3D view stopped drawing in the session that tried them.
GarageThemes.skies = {
	dark = { side = 89900233873023, up = 86454614617481, down = 95555084878333 },
	light = { side = 82829558744743, up = 116004750615370, down = 98642957239019 },
} :: { [string]: { side: number, up: number, down: number } }

function GarageThemes.skyImage(id: number): string
	return `rbxassetid://{id}`
end

GarageThemes.themes = {
	-- SUNDOWN, the main look (2026-11-12): the concept garage_thumbs_polish_G
	-- (assets/generated/ui/screens/enhance/), built. A brick workshop at the
	-- end of the day: two roller doors open in the left wall with the low sun
	-- and the dunes outside, its light across the floor and the car's back;
	-- enamel pendants hung high, steel columns, a bench, a red roll cab and a
	-- black tool chest along the back wall, tyres stacked by the doors; the
	-- car on a dark checker-plate turntable in a steel rim. The eye is on the
	-- other side of the car from every look before it (`yawDeg`), so the
	-- doors are on the screen's left and the back wall behind the car, as
	-- the concept has them.
	sundown = {
		name = "Sundown",
		blurb = "Brick workshop, the doors open on the evening",
		kind = "sundown",
		yawDeg = -30,
		colors = {
			-- 150/92/66: at 128/72/52 the walls were a dark saturated red; the
			-- concept's brick is a lit warm brown. 142/104/82 since 2026-11-13:
			-- under the evening's orange light 150/92/66 came out three parts
			-- red to one green on the screen (74/24/7 on the back wall), the
			-- concept's two to one (60/32/17).
			brick = Color3.fromRGB(142, 104, 82),
			-- Sealed concrete, grey as the concept's. 92/84/76 rendered near
			-- black under this look's light, 128/118/106 brown (the emulator,
			-- 2026-11-12).
			floor = Color3.fromRGB(150, 146, 140),
			ceiling = Color3.fromRGB(34, 29, 26),
			steel = Color3.fromRGB(40, 37, 37), -- columns, door frames, beams
			shutter = Color3.fromRGB(112, 108, 102),
			-- The turntable: its steel rim (not lit), its plate, the dark line
			-- round its foot. Darker (30 and 50) the three read as one black
			-- disc under the car; the rim is Metal, which shows the dark
			-- studio sky, so it is this light to read as steel at all.
			ring = Color3.fromRGB(96, 92, 90),
			plate = Color3.fromRGB(70, 66, 64),
			foot = Color3.fromRGB(44, 41, 40),
			shade = Color3.fromRGB(32, 34, 36), -- dark enamel
			bulb = Color3.fromRGB(255, 204, 140),
			-- What the pendants throw: near white, so a white car is white
			-- under them (the bulbs themselves glow warm).
			lamp = Color3.fromRGB(255, 244, 230),
			cord = Color3.fromRGB(22, 22, 24),
			chestRed = Color3.fromRGB(150, 32, 26),
			chestBlack = Color3.fromRGB(32, 32, 36),
			handle = Color3.fromRGB(160, 160, 166),
			wood = Color3.fromRGB(122, 90, 60),
			shelf = Color3.fromRGB(64, 64, 68),
			tyre = Color3.fromRGB(24, 24, 26),
			hub = Color3.fromRGB(70, 70, 74),
			box = Color3.fromRGB(150, 112, 74),
			can1 = Color3.fromRGB(176, 40, 30),
			can2 = Color3.fromRGB(214, 168, 40),
			can3 = Color3.fromRGB(40, 78, 140),
			can4 = Color3.fromRGB(46, 96, 58),
			drum = Color3.fromRGB(38, 70, 110),
			-- Outside: the ground; the sky card's own glow (Neon) and the
			-- sky painted over it from its top to the horizon; the far and
			-- the near dunes; the sun's streak on the floor inside.
			sand = Color3.fromRGB(150, 108, 74),
			-- 232/138/84: at 255/226/170 the doors were two white panels
			-- under the view's own exposure; this glows as a sunset, orange
			-- at the top to gold at the horizon (the emulator, 2026-11-13).
			skyGlow = Color3.fromRGB(232, 138, 84),
			skyTop = Color3.fromRGB(222, 128, 80),
			skyMid = Color3.fromRGB(255, 176, 100),
			skyLow = Color3.fromRGB(255, 226, 170),
			duneFar = Color3.fromRGB(176, 112, 72),
			duneNear = Color3.fromRGB(118, 74, 50),
			streak = Color3.fromRGB(255, 190, 120),
		},
		bay = {
			doors = { { z0 = -4.8, z1 = -1.2 }, { z0 = -0.2, z1 = 3.8 } },
			doorHeightM = 3.9,
			wallM = 0.4,
			columnsX = { -2.1, 2.1 },
		},
		-- Hung high, as the concept's: two over the car (the pools on its
		-- roof and the turntable), three back along the wall. Seen in the
		-- emulator on a factory-white Kamri, 2026-11-12: at 1.5 over the car
		-- with the door's sun at 2.2 the car was one flat white; at 0.5 with
		-- the room's own light up (env.ambient) its panels and nose read.
		-- 1.5 by the wall lights the brick.
		-- 0.3 over the car since 2026-11-13, with the room's own light down
		-- and the sun in at the doors (`env`): at 0.5 a white flank still
		-- stood at 254 of 255 on the screen, the concept's at 224.
		pendants = {
			{ positionM = Vector3.new(-1.2, 4.3, 0.4), brightness = 0.3, rangeM = 10, angleDeg = 70 },
			{ positionM = Vector3.new(1.6, 4.3, 0.2), brightness = 0.3, rangeM = 10, angleDeg = 70 },
			{ positionM = Vector3.new(-3.9, 4.5, -3.6), brightness = 1.5, rangeM = 9, angleDeg = 80 },
			{ positionM = Vector3.new(0.6, 4.5, -4.2), brightness = 1.5, rangeM = 9, angleDeg = 80 },
			{ positionM = Vector3.new(4.4, 4.5, -3.4), brightness = 1.5, rangeM = 9, angleDeg = 80 },
		},
		bakedGlowView = 0,
		floorReflectView = 0.06,
		floorReflect = 0,
		lights = {
			-- The low sun through the far door, onto the car's back and roof
			-- (a light of the look's own: the world's sun does not reach in,
			-- seen with the shell's wall out of its way). 1.0: see `pendants`;
			-- 0.6 since the real sun comes in (`env.sun`): this is its warm
			-- air now, not the light itself.
			{ type = "SpotLight", positionM = Vector3.new(-7.6, 2.3, -4.1), aimM = Vector3.new(0, 0.8, 0), brightness = 0.6, rangeM = 16, angleDeg = 42, color = Color3.fromRGB(255, 168, 96), shadows = true },
			-- And through the near door, across the floor beside the car
			-- (2.6: at 1.5 the floor there was as dark as the rest; 1.0 since
			-- the real sun lies there too, 2026-11-13: it is the warm air
			-- round that patch now).
			{ type = "SpotLight", positionM = Vector3.new(-8.2, 2.6, 2.0), aimM = Vector3.new(-1.5, 0, 1.6), brightness = 1.0, rangeM = 14, angleDeg = 48, color = Color3.fromRGB(255, 176, 104), shadows = true },
			-- A soft white panel high on the eye's side: the flank the screen
			-- shows reads as the paint's own colour. 0.4: at 0.7 it flattened
			-- a white flank; 0.2 under the darker room of 2026-11-13. (A low
			-- warm light off the floor, as the other looks have, showed here
			-- as an orange spot on the plate under the car: none.)
			{ type = "SurfaceLight", positionM = Vector3.new(5.0, 3.4, 5.6), brightness = 0.2, rangeM = 12, angleDeg = 80, color = Color3.fromRGB(255, 250, 244), sizeM = 3 },
		},
		env = {
			sky = "dark",
			-- 108/101/94, near neutral: the room is bright and the white car
			-- white, as the concept's. Warm and lower (98/84/72, under a warm
			-- grade and the world's haze) everything was one dim orange.
			--
			-- 88/78/70 since 2026-11-13 (the owner, of the game beside the
			-- flow round's garage_1_paint: "you can see a clear difference
			-- here ... make sure it matches way more"): at 108 with the lamps
			-- a white car was one flat white with no shape, the brick and the
			-- floor lit evenly from wall to wall. The concept's room is dark
			-- and warm with the evening coming in at the doors. Lower still
			-- (64/56/52) the floor in front of the car was black.
			ambient = Color3.fromRGB(88, 78, 70),
			-- (0.8 / 24 / 1.1 was tried: the doors bled across the wall.)
			bloom = { intensity = 0.45, size = 20, threshold = 1.5 },
			-- Saturation -0.16: at 0.06 the brick and the floor were far
			-- redder than the concept's browns (measured by region on the
			-- emulator's capture against garage_1_paint: the flank 226/178/135
			-- for its 224/163/112, the floor 76/48/29 for 71/53/48).
			grade = { brightness = 0, contrast = 0.14, saturation = -0.16, tint = Color3.fromRGB(255, 240, 224) },
			dof = { farIntensity = 0.16, inFocusRadiusM = 5 },
			atmosphere = { density = 0, haze = 0 },
			-- The evening sun through the doors, 16 degrees up, from the door
			-- wall and a little from the eye's side: its light crosses the
			-- floor under the car to the back and the far walls, the car has
			-- a lit side, a shaded side and a shadow, and both turn with it
			-- on the turntable. Found by a sweep of the hour and the latitude
			-- for the nearest to `toM` (UI_SYSTEM.md "The garage's sun").
			-- 1.7 and this orange: at 3 and the world's paler one the lit
			-- side of a white car was white again. -0.25: the world's sunset
			-- is -0.3.
			sun = {
				toM = Vector3.new(-0.875, 0.277, 0.398),
				clockTime = 8.32,
				latitude = 84.5,
				brightness = 1.7,
				color = Color3.fromRGB(255, 150, 70),
				exposure = -0.25,
			},
		},
	},
} :: { [string]: Theme }

-- The dealership's showroom (the owner's picks of 2026-11-13, concepts
-- dealer_F_turntable and dealer_J_inside: "ok implement these 2 ontop of
-- current dealership options"): the display bay as a car showroom at dusk.
-- Glass for the left and back walls with the desert painted behind them, a
-- dark polished floor, a dark ceiling with a row of warm pendants, the
-- turntable ringed in gold. It is not one of the garage's looks (not in
-- `order`, so Studio's T and the GarageTheme attribute never reach it):
-- GarageView forces it while the dealership is open (GarageInterior.force).
-- Its light is Sundown's (with more ambient), sun and all, because the room
-- and the eye are the same and that light was matched to a car on this turntable the same day:
-- the sun comes in through the left glass as it does through Sundown's
-- doors, from ahead of the car and out of the picture's left, so the side
-- of the car the eye sees is the lit one and the mullions lay their shadows
-- across the floor.
do
	local sundown = GarageThemes.themes.sundown
	GarageThemes.themes.showroom = {
		name = "Showroom",
		blurb = "The dealership: glass on the desert at dusk",
		kind = "showroom",
		yawDeg = sundown.yawDeg,
		colors = {
			-- (46, 43, 48 first: under this exposure it was black, and the
			-- sun's patches on it could not be seen.)
			-- 74/70/78 and 78/70/76 since 2026-11-17, under the showroom's own
			-- light below: the concept's floor reads a dark warm grey (sampled
			-- 54/47/43 to 105/90/95 with the glass in it), its ceiling 58/44/49.
			-- (74/70/78 went near black once the door lights were gone.)
			floor = Color3.fromRGB(100, 94, 100),
			-- (78/70/76: black, lit only by the ambient; the concept's reads
			-- 58/44/49.)
			ceiling = Color3.fromRGB(140, 126, 132),
			steel = Color3.fromRGB(28, 27, 30), -- mullions, sills, beams
			wall = Color3.fromRGB(40, 36, 42), -- the side toward the lift bay
			glass = Color3.fromRGB(170, 190, 205),
			-- The turntable: its top a steel grey (the concept's disc reads
			-- 140/120/114 lit), the rim under its edge dark so only the thin
			-- gold line shows (the gold rim was a thick orange band in the
			-- sun), and that line a paler sand.
			ring = Color3.fromRGB(34, 32, 38),
			gold = Color3.fromRGB(196, 164, 112),
			-- (112/104/108: near black as Metal under the dark studio sky.)
			plate = Color3.fromRGB(168, 158, 158),
			foot = Color3.fromRGB(22, 21, 23),
			shade = Color3.fromRGB(26, 26, 28),
			bulb = Color3.fromRGB(255, 204, 140),
			lamp = Color3.fromRGB(255, 240, 222),
			cord = Color3.fromRGB(18, 18, 20),
			sand = Color3.fromRGB(168, 120, 80),
			sky = Color3.fromRGB(236, 150, 92), -- behind a painting that has not loaded
		},
		glass = {
			wallM = 0.12,
			paneM = 3.05,
			mullionM = 0.12,
			sillM = 0.16,
			headM = 0.5,
			transomM = 4.3,
			clear = 0.93,
			outM = 16,
			heightM = 21,
			horizonM = 1.5,
			horizonAt = 0.44,
			-- Generated 2026-11-17 (tools/concepts/showroom_art2_jobs.json,
			-- assets/generated/ui/showroom/outside2_*.png), each cut into four
			-- across and two down (assets/generated/ui/showroom/tiles2/), one
			-- card a tile (GarageInterior's `painting`). The first pair
			-- (2026-11-13, two tiles a wall on one card) was dusk violet
			-- behind the car and drawn as a smear; the concept's glass is
			-- bright gold with the low sun in the left wall near the corner,
			-- the back wall brightest at that same corner, which these are.
			left = {
				widthM = 50,
				cols = 4,
				rows = 2,
				tilePx = Vector2.new(792, 672),
				tiles = {
					"rbxassetid://136179859531733", "rbxassetid://137127763662197", "rbxassetid://104286237875591", "rbxassetid://136906171796151",
					"rbxassetid://89391368704931", "rbxassetid://95106294742919", "rbxassetid://109276172270706", "rbxassetid://104319043838516",
				},
			},
			-- 3.4 m and 15%: the concept's warm streaks reach about two thirds
			-- of the way from the back glass to the turntable.
			reflect = { depthM = 3.4, clear = 0.15, left = "rbxassetid://93212349507021", back = "rbxassetid://104643566051138" },
			-- The concept's disc has its gold line a hand in from the edge.
			inlay = { inM = 0.16, lineM = 0.035 },
			back = {
				widthM = 50,
				cols = 4,
				rows = 2,
				tilePx = Vector2.new(792, 672),
				tiles = {
					"rbxassetid://109660790821838", "rbxassetid://85739650206026", "rbxassetid://77572611914241", "rbxassetid://136836796638893",
					"rbxassetid://97101409604531", "rbxassetid://72939469715812", "rbxassetid://84135271660443", "rbxassetid://91796829458585",
				},
			},
		},
		pendants = {
			-- Over the car, low: the car is the sun's. (0.3 until 2026-11-17: a
			-- white hotspot on the disc in front of the car, where the
			-- concept's disc is evenly lit.)
			{ positionM = Vector3.new(-1.2, 4.6, 0.4), brightness = 0.12, rangeM = 10, angleDeg = 70 },
			{ positionM = Vector3.new(1.6, 4.6, 0.2), brightness = 0.12, rangeM = 10, angleDeg = 70 },
			-- A row along the back glass, as the frames draw it.
			{ positionM = Vector3.new(-4.4, 4.7, -4.3), brightness = 1.2, rangeM = 9, angleDeg = 80 },
			{ positionM = Vector3.new(-1.5, 4.7, -4.3), brightness = 1.2, rangeM = 9, angleDeg = 80 },
			{ positionM = Vector3.new(1.4, 4.7, -4.3), brightness = 1.2, rangeM = 9, angleDeg = 80 },
			{ positionM = Vector3.new(4.3, 4.7, -4.3), brightness = 1.2, rangeM = 9, angleDeg = 80 },
		},
		bakedGlowView = 0,
		-- Polished: it shows the studio sky's soft panels as a sheen.
		floorReflectView = 0.1,
		floorReflect = 0,
		-- Its own light since 2026-11-17 (the owner, of F beside its
		-- concept: "why does it looks so so bad ... until its 1:1 including
		-- the lighting"): none of Sundown's. Its soft panel at the eye made a
		-- white car's face one flat white, and its two door lights (neutral
		-- or warm) lit the flank the camera sees as evenly as the sun lit the
		-- roof: with all three off the car has a lit roof and edges, grey
		-- shaded sides and its rear in shadow, as the concept's. The pendants
		-- and the sun light the room.
		lights = {},
		env = (function(): Env
			local env = table.clone(sundown.env)
			-- What made it "so so bad", each measured on the emulated phone
			-- against dealer_F_turntable (2026-11-17):
			-- * The car's face to the camera was lit by the sun and Sundown's
			--   panel at a half-grey ambient (128/112/104): one flat orange-
			--   white (its flank 222/174/120 for the concept's 180/160/149).
			--   The sun now stands behind the car, through the back-left
			--   glass, 12 degrees up (the concept's backlight): the face we
			--   see is in the room's light, the roof and the edges in the
			--   sun's. Ambient lower and neutral; the sun's colour paler.
			-- * The garage's depth of field softened everything past the car:
			--   the desert outside was a smear behind clean glass. None.
			-- * The garage's warm grade tinted the white car and the glass
			--   orange. Near neutral.
			-- (86/80/88 first: the white flank read lavender; 88/84/84 left it
			-- a little dark, 138/125/116 against the concept's 180/160/149.)
			env.ambient = Color3.fromRGB(100, 96, 96)
			env.outdoorAmbient = Color3.fromRGB(86, 80, 86)
			env.dof = nil
			env.grade = { brightness = 0, contrast = 0.12, saturation = -0.12, tint = Color3.fromRGB(255, 250, 246) }
			env.bloom = { intensity = 0.3, size = 16, threshold = 2 }
			-- Found by a sweep of the hour and the latitude for the nearest to
			-- `toM` (UI_SYSTEM.md "The garage's sun"): 0.9999.
			env.sun = {
				toM = Vector3.new(-0.684, 0.208, -0.699),
				clockTime = 16.88,
				latitude = 66,
				brightness = 2.2,
				color = Color3.fromRGB(255, 228, 200),
				exposure = 0,
			}
			return env
		end)(),
	}
end

-- Sundown is no longer a look (the owner, 2026-12-06: "remove variations 6
-- onwards", of the ROOM chip, where it was the last): its brick room is the
-- one every indoor look is built in, and its light the dealership's (above),
-- so its table stays here as their base, out of `themes`.
local SUNDOWN: Theme = GarageThemes.themes.sundown
;(GarageThemes.themes :: any).sundown = nil

-- THE INDOOR LOOKS (2026-12-06). The owner, of Sundown on their phone: "the
-- garage itself, lighting needs a lot of work as the overall car color etc
-- is flat. make it indoor and make maybe a couple variations - higher
-- quality". Sundown's car is shaped by one thing only, the low sun through
-- its doors (`Env.sun`'s note: under ShadowMap a lamp lights every face
-- alike), so a car turned away from the doors was one flat tone. These shut
-- the doors and bring that sun in from overhead instead, through a roof
-- that casts no shadow while the view is open (`indoor`): a ceiling's light
-- as a photo studio's, the roof and the bonnet lit, the flanks falling off
-- below them, a hard contact shadow under the car, all turning with it on
-- the turntable. The fixtures on the ceiling are where that light seems to
-- come from. Same room, clutter and eye as Sundown.
type IndoorLook = {
	colors: { [string]: Color3 }?,
	battens: { Batten }?,
	hexGrid: { x0: number, x1: number, z0: number, z1: number, y: number, edgeM: number, barM: number }?,
	signs: { Sign }?,
	floorMaterial: Enum.Material?,
	wallMaterial: Enum.Material?,
	pendants: { Pendant },
	floorReflectView: number,
	lights: { Light },
	env: Env,
}
local function indoor(name: string, blurb: string, o: IndoorLook): Theme
	local s = SUNDOWN
	local colors = table.clone(s.colors)
	local over: { [string]: Color3 } = o.colors or {}
	for k, v in over do
		colors[k] = v
	end
	return {
		name = name,
		blurb = blurb,
		kind = "sundown",
		yawDeg = s.yawDeg,
		colors = colors,
		bay = s.bay,
		indoor = true,
		battens = o.battens,
		hexGrid = o.hexGrid,
		signs = o.signs,
		floorMaterial = o.floorMaterial,
		wallMaterial = o.wallMaterial,
		pendants = o.pendants,
		bakedGlowView = 0,
		floorReflectView = o.floorReflectView,
		floorReflect = 0,
		lights = o.lights,
		env = o.env,
	}
end

-- The suns, found by the same sweep as Sundown's (hour and latitude for the
-- nearest to `toM`, 2026-12-06; all within 0.001 of it). The eye is at the
-- car's front right (+X, +Z) and looks to the back left.
local OVERHEAD = { toM = Vector3.new(0.198, 0.899, 0.392), clockTime = 10.43, latitude = 12.1 } -- 64 up, from the eye's side
local ZENITH = { toM = Vector3.new(0.055, 0.961, 0.27), clockTime = 10.955, latitude = 20.35 } -- 74 up, nearly straight down

-- What the eye's side gets besides the sun: Sundown's soft white panel.
local FILL: Light = { type = "SurfaceLight", positionM = Vector3.new(5.0, 3.4, 5.6), brightness = 0.2, rangeM = 12, angleDeg = 80, color = Color3.fromRGB(255, 250, 244), sizeM = 3 }

-- BAY LIGHTS: the workshop after the doors come down, three twin-tube
-- battens over the car, neutral white from above, the pendants warm along
-- the back wall.
GarageThemes.themes.bayLights = indoor("Bay Lights", "The workshop with the doors down, white light from the battens overhead", {
	colors = {
		-- A shade darker than Sundown's: the sun lies on all of it now.
		floor = Color3.fromRGB(128, 124, 118),
		tube = Color3.fromRGB(246, 248, 255),
	},
	battens = {
		{ positionM = Vector3.new(-2.2, 5.35, 0.4), lengthM = 3.6 },
		{ positionM = Vector3.new(0, 5.35, 0.4), lengthM = 3.6 },
		{ positionM = Vector3.new(2.2, 5.35, 0.4), lengthM = 3.6 },
	},
	pendants = {
		{ positionM = Vector3.new(-3.9, 4.5, -3.6), brightness = 1.0, rangeM = 9, angleDeg = 80 },
		{ positionM = Vector3.new(0.6, 4.5, -4.2), brightness = 1.0, rangeM = 9, angleDeg = 80 },
		{ positionM = Vector3.new(4.4, 4.5, -3.4), brightness = 1.0, rangeM = 9, angleDeg = 80 },
	},
	floorReflectView = 0.08,
	lights = { FILL },
	env = {
		sky = "dark",
		ambient = Color3.fromRGB(64, 60, 58),
		-- The room as either: with the roof not shading, a face may count as
		-- open to the sky.
		outdoorAmbient = Color3.fromRGB(64, 60, 58),
		bloom = { intensity = 0.5, size = 18, threshold = 1.4 },
		grade = { brightness = 0, contrast = 0.12, saturation = -0.04, tint = Color3.fromRGB(255, 248, 240) },
		dof = { farIntensity = 0.16, inFocusRadiusM = 5 },
		atmosphere = { density = 0, haze = 0 },
		sun = { toM = OVERHEAD.toM, clockTime = OVERHEAD.clockTime, latitude = OVERHEAD.latitude, brightness = 1.6, color = Color3.fromRGB(255, 246, 234), exposure = -0.15 },
	},
})

-- DETAIL BAY: the bay as a detailing studio, painted white block, a dark
-- glossy floor, the honeycomb of LED bars over the car, clean daylight
-- straight down.
GarageThemes.themes.detailBay = indoor("Detail Bay", "A detailing studio: white walls, glossy floor, the honeycomb lights", {
	colors = {
		brick = Color3.fromRGB(226, 224, 220),
		floor = Color3.fromRGB(62, 64, 68),
		ceiling = Color3.fromRGB(208, 206, 202),
		steel = Color3.fromRGB(176, 178, 182),
		shutter = Color3.fromRGB(196, 196, 200),
		foot = Color3.fromRGB(30, 30, 32),
		led = Color3.fromRGB(255, 255, 255),
	},
	hexGrid = { x0 = -3.2, x1 = 3.2, z0 = -2.8, z1 = 3.6, y = 5.6, edgeM = 0.55, barM = 0.045 },
	floorMaterial = Enum.Material.SmoothPlastic,
	-- Painted plaster: white Brick read as patchy grey-blue block (seen
	-- 2026-12-06).
	wallMaterial = Enum.Material.Plaster,
	pendants = {},
	-- The studio sky's panels in the epoxy (0.22 was a mirror).
	floorReflectView = 0.16,
	-- The light from above barely reaches a wall (it faces sideways), so
	-- the white plaster read mid grey (seen 2026-12-06). Lamps light what
	-- is near them whichever way it faces (Env.sun's note): three washes,
	-- each aimed down a wall and away from the car (its cone misses the
	-- turntable), white the walls without flattening the car.
	lights = {
		FILL,
		{ type = "SpotLight", positionM = Vector3.new(-2.8, 5.4, -4.7), aimM = Vector3.new(-2.8, 1.6, -6.06), brightness = 1.6, rangeM = 8, angleDeg = 70, color = Color3.fromRGB(255, 252, 248) },
		{ type = "SpotLight", positionM = Vector3.new(2.8, 5.4, -4.7), aimM = Vector3.new(2.8, 1.6, -6.06), brightness = 1.6, rangeM = 8, angleDeg = 70, color = Color3.fromRGB(255, 252, 248) },
		{ type = "SpotLight", positionM = Vector3.new(-4.8, 5.4, 0.6), aimM = Vector3.new(-6.16, 1.6, 0.6), brightness = 1.6, rangeM = 8, angleDeg = 70, color = Color3.fromRGB(255, 252, 248) },
	},
	env = {
		sky = "light",
		ambient = Color3.fromRGB(92, 92, 96),
		outdoorAmbient = Color3.fromRGB(92, 92, 96),
		bloom = { intensity = 0.35, size = 16, threshold = 1.8 },
		grade = { brightness = 0, contrast = 0.1, saturation = 0, tint = Color3.fromRGB(255, 255, 255) },
		dof = { farIntensity = 0.16, inFocusRadiusM = 5 },
		atmosphere = { density = 0, haze = 0 },
		sun = { toM = ZENITH.toM, clockTime = ZENITH.clockTime, latitude = ZENITH.latitude, brightness = 1.7, color = Color3.fromRGB(255, 252, 248), exposure = -0.25 },
	},
})

-- THE WORKING GARAGES (2026-12-06). The owner, of the rooms so far: "5 or 1
-- looks good... make some more variations that actually look like a
-- garage/workshop". 5 is Bay Lights, 1 Detail Bay: each of these is one of
-- those two lights over a real shop's kit (GarageInterior's dressService,
-- dressTuning, dressOld: a two-post lift, a tool wall over a bench with a
-- vise, shelving, a compressor, the hose reel and the extinguisher, jack
-- stands and a creeper, oil on the floor, banded columns, a rim wall, an
-- engine on a stand, a tyre changer, an engine hoist, drums).
local KIT: { [string]: Color3 } = {
	pegboard = Color3.fromRGB(196, 170, 128),
	tool = Color3.fromRGB(150, 152, 158),
	vise = Color3.fromRGB(40, 70, 120),
	rag = Color3.fromRGB(190, 60, 40),
	caution = Color3.fromRGB(232, 184, 40),
	compressor = Color3.fromRGB(176, 40, 30),
	hose = Color3.fromRGB(220, 170, 30),
	stain = Color3.fromRGB(20, 18, 16),
	hoist = Color3.fromRGB(176, 40, 30),
	signText = Color3.fromRGB(255, 244, 232),
	signBack = Color3.fromRGB(36, 27, 48),
	neon = Color3.fromRGB(255, 122, 61),
	-- The fresh rooms' (2026-12-06).
	primer = Color3.fromRGB(128, 130, 134),
	panelRed = Color3.fromRGB(180, 40, 34),
	paper = Color3.fromRGB(176, 140, 96),
	grate = Color3.fromRGB(60, 62, 66),
	team1 = Color3.fromRGB(255, 122, 61),
	team2 = Color3.fromRGB(36, 27, 48),
	rugRed = Color3.fromRGB(150, 36, 30),
	rugBlack = Color3.fromRGB(34, 28, 26),
	rugWhite = Color3.fromRGB(232, 222, 204),
	cushion = Color3.fromRGB(150, 40, 34),
	cushion2 = Color3.fromRGB(110, 30, 28),
	brass = Color3.fromRGB(200, 160, 92),
	ember = Color3.fromRGB(255, 120, 40),
	leather = Color3.fromRGB(70, 44, 32),
	gold = Color3.fromRGB(222, 180, 84),
	pumpRed = Color3.fromRGB(190, 36, 30),
	globe = Color3.fromRGB(255, 240, 220),
}
type ShopLook = {
	colors: { [string]: Color3 }?,
	dressing: string,
	floorReflectView: number?,
	-- Over the base look's sun: its colour and strength; and the room's
	-- ambient.
	sunColor: Color3?,
	sunBrightness: number?,
	ambient: Color3?,
}
local function shop(baseId: string, name: string, blurb: string, o: ShopLook): Theme
	local base = GarageThemes.themes[baseId]
	local t = table.clone(base)
	local colors = table.clone(base.colors)
	for k, v in KIT do
		colors[k] = v
	end
	local over: { [string]: Color3 } = o.colors or {}
	for k, v in over do
		colors[k] = v
	end
	t.name = name
	t.blurb = blurb
	t.colors = colors
	t.dressing = o.dressing
	t.floorReflectView = o.floorReflectView or base.floorReflectView
	local env = table.clone(base.env)
	local sun = env.sun
	if sun then
		local s2 = table.clone(sun)
		s2.color = o.sunColor or sun.color
		s2.brightness = o.sunBrightness or sun.brightness
		env.sun = s2
	end
	env.ambient = o.ambient or env.ambient
	env.outdoorAmbient = o.ambient or env.outdoorAmbient
	t.env = env
	return t
end

-- OLD GARAGE (Bay Lights' light, warmer): an older shop, crowded and worn.
-- Darker brick and concrete, an engine hoist, drums, tyres everywhere, the
-- floor dark with oil.
GarageThemes.themes.oldGarage = shop("bayLights", "Old Garage", "An older shop, crowded: the hoist, the drums, oil on the floor", {
	colors = {
		brick = Color3.fromRGB(120, 86, 66),
		floor = Color3.fromRGB(104, 98, 90),
	},
	dressing = "old",
	sunColor = Color3.fromRGB(255, 228, 190),
	sunBrightness = 1.5,
	ambient = Color3.fromRGB(60, 52, 46),
})

-- THE FRESH ROOMS (2026-12-06). The owner: "remove variations 6 onwards.
-- then make fresh variants while maintaining the lighting i like". Each is
-- Detail Bay's or Bay Lights' light again, in a room unlike the three above.

-- BODY SHOP (Detail Bay's light): a paint and panel shop. Doors and bonnets
-- on stands, a wall of paint tins, extraction fans, masking paper, floor
-- grates.
GarageThemes.themes.bodyShop = shop("detailBay", "Body Shop", "A paint and panel shop: panels on stands, fans, paper, paint", {
	dressing = "body",
})

-- MAJLIS GARAGE (Bay Lights' light, warm as Old Garage's): the car guys'
-- place to sit. A Sadu rug, floor seating, a dallah, incense, a lit sign.
GarageThemes.themes.majlisGarage = shop("bayLights", "Majlis Garage", "Floor seating on a Sadu rug, a dallah and incense, the tools behind", {
	dressing = "majlis",
	sunColor = Color3.fromRGB(255, 228, 190),
	sunBrightness = 1.5,
	ambient = Color3.fromRGB(64, 56, 50),
})

-- COLLECTOR'S GARAGE (Detail Bay's light): a private garage kept clean. A
-- leather sofa under framed posters, trophies, an old fuel pump lit, a
-- neon sign.
GarageThemes.themes.collector = shop("detailBay", "Collector", "A private garage: a sofa, posters, trophies, an old fuel pump", {
	dressing = "collector",
})

-- NARROWED TO FOUR (2026-12-06). The owner, of the fourteen on the ROOM
-- chip: "narrow down to 5 6 8 9", Old Garage, Body Shop, Majlis Garage and
-- Collector. The rest were removed (in git before this commit): Service
-- Bay, Tuning Shop and Drift Team, and the earlier interiors (Tungsten and
-- its Bright and Low, After Hours, Golden Bay, Studio, Gallery, Workshop).
-- Detail Bay and Bay Lights are the light the four are built from, so like
-- Sundown their tables stay, out of the looks.
GarageThemes.base = {
	detailBay = GarageThemes.themes.detailBay,
	bayLights = GarageThemes.themes.bayLights,
}

-- THE DEALERSHIP'S ROOM (2026-12-09). The owner, of the dealership's car:
-- "looks very low quality and pixelated with horrible lighting. just like
-- you fixed the customization workshop do the same for the dealership car
-- display". That first took Detail Bay's white studio (`dealerBay`, the
-- garage's indoor fix: the sun from overhead, no depth of field). Then, of
-- it: "i didnt mean change the backdrop", and with concept D of round
-- three (dealer3_D_garage: tall sunlit windows on the left, a warm plaster
-- wall behind the car with the windows' light on it, a dark glossy floor):
-- "i want something like this. HD good lighting". So the dealership is the
-- showroom again, lit as that concept: glass on the left wall only, the
-- back wall solid, plain daylight outside (no painting to go soft on a
-- phone), and a low morning sun through the glass from ahead of the car
-- and out of the picture's left. It lights the side of the car the eye
-- sees, and lays the panes' light and the mullions' shadows across the
-- floor and up the back wall's left two thirds. No depth of field (on a
-- phone the blur drew coarse blocks), and the eye is the garage's. Not one
-- of the garage's looks (not in `order`): GarageView forces it while the
-- dealership is open (GarageThemes.DEALER). The dusk glass showroom stays
-- in `themes` as `showroom`, unused but for its painting in Dealer.luau.
-- Then the same day, of that: "again backdrop looks strange low quality and
-- pixilated. fix these things and the lighting. you may generate the
-- backdrop". Under ShadowMap the panes' light was hard stepped stripes on
-- the floor and the wall, and the Neon daylight bloomed into blocks. So the
-- two walls the eye sees are now pictures with that light painted in
-- (`glass.painted`: generated 2026-12-09, left_A and back_A of
-- tools/concepts/dealer_room_jobs.json, each cut in two 792 x 672 tiles),
-- unlit by the room and sharp at a phone's size. The real sun stays for
-- the car alone (it is the only light that shapes one), higher, with soft
-- shadow edges and a gentle bloom.
do
	local glassRoom = GarageThemes.themes.showroom
	-- Found by a sweep of the hour and the latitude for the nearest to
	-- `toM` (UI_SYSTEM.md "The garage's sun"; the view frame is the world
	-- turned 89.5 degrees): 1.00000. 36 degrees up, from the window wall
	-- and ahead of the car, as the painted light comes: it lights the side
	-- of the car the eye sees and the roof. (24 degrees, with the real
	-- windows, 8.462 h at 70.85: a long shadow, its edge stepped.)
	local SUN = { toM = Vector3.new(-0.647, 0.588, 0.485), clockTime = 9.388, latitude = 64.15 }
	GarageThemes.themes.sunShowroom = {
		name = "Sun Showroom",
		blurb = "The dealership: tall windows, the morning sun on a plaster wall",
		kind = "showroom",
		-- The sun comes through the roof and the walls while the view is
		-- open (as the indoor looks'): only the car casts, so its light and
		-- its shadow are the sun's and nothing else draws a stepped edge.
		-- At 36 degrees the ray to the car's middle meets the ceiling 0.6 m
		-- in from the window wall.
		indoor = true,
		yawDeg = glassRoom.yawDeg,
		wallMaterial = Enum.Material.Plaster,
		floorMaterial = Enum.Material.SmoothPlastic,
		colors = {
			-- Concept D: a near black polished floor, warm plaster walls, a
			-- dark ceiling and frames, a charcoal disc ringed in pale gold.
			floor = Color3.fromRGB(44, 40, 40),
			back = Color3.fromRGB(226, 212, 192),
			wall = Color3.fromRGB(214, 200, 180),
			ceiling = Color3.fromRGB(64, 54, 48),
			steel = Color3.fromRGB(38, 34, 32),
			glass = Color3.fromRGB(255, 244, 226),
			ring = Color3.fromRGB(88, 84, 86),
			gold = Color3.fromRGB(214, 184, 128),
			plate = Color3.fromRGB(62, 58, 60),
			foot = Color3.fromRGB(22, 21, 23),
			shade = Color3.fromRGB(26, 26, 28),
			bulb = Color3.fromRGB(255, 204, 140),
			lamp = Color3.fromRGB(255, 240, 222),
			cord = Color3.fromRGB(18, 18, 20),
			sand = Color3.fromRGB(226, 200, 160),
			sky = Color3.fromRGB(255, 236, 206),
		},
		glass = {
			wallM = 0.14,
			-- The painted window wall has six panes along its 15.3 m: the
			-- floor's bands (`sheen`) fall under them, one every 2.6 m.
			paneM = 2.6,
			mullionM = 0.16,
			sillM = 0.12,
			headM = 0.45,
			transomM = 4.95,
			clear = 0.9,
			outM = 5,
			heightM = 24,
			horizonM = 1.5,
			horizonAt = 0.44,
			backSolid = true,
			painted = {
				left = {
					widthM = 15.32,
					cols = 2,
					rows = 1,
					tilePx = Vector2.new(792, 672),
					tiles = { "rbxassetid://139074353062979", "rbxassetid://124749804295334" },
				},
				back = {
					widthM = 12.93,
					cols = 2,
					rows = 1,
					tilePx = Vector2.new(792, 672),
					tiles = { "rbxassetid://89196140117693", "rbxassetid://118097252299378" },
				},
				-- back_A's right edge, sampled: 142/121/94 at the top,
				-- 175/156/130 at the foot.
				side = { top = Color3.fromRGB(142, 121, 94), foot = Color3.fromRGB(175, 156, 130) },
			},
			-- The painted panes' light in the floor.
			sheen = { depthM = 3.2, alpha = 0.78, color = Color3.fromRGB(255, 236, 206) },
			inlay = { inM = 0.16, lineM = 0.035 },
		},
		pendants = {},
		bakedGlowView = 0,
		-- Polished: the light studio sky's panels as a sheen.
		floorReflectView = 0.14,
		floorReflect = 0,
		-- A faint soft panel at the eye, so the flank the sun leaves is not
		-- black (sundown's at 0.2 flattened a white car's face).
		lights = {
			{ type = "SurfaceLight", positionM = Vector3.new(5.0, 3.4, 5.6), brightness = 0.12, rangeM = 12, angleDeg = 80, color = Color3.fromRGB(255, 246, 236), sizeM = 3 },
		},
		env = {
			sky = "light",
			-- Warm and fairly high: concept D's shade is a lit room's, never
			-- black.
			ambient = Color3.fromRGB(104, 94, 86),
			outdoorAmbient = Color3.fromRGB(112, 100, 90),
			-- Gentle: at 0.45 on the Neon daylight the glow broke into blocks
			-- at a phone's quality.
			bloom = { intensity = 0.2, size = 16, threshold = 2 },
			grade = { brightness = 0, contrast = 0.12, saturation = 0.04, tint = Color3.fromRGB(255, 247, 238) },
			atmosphere = { density = 0, haze = 0 },
			sun = { toM = SUN.toM, clockTime = SUN.clockTime, latitude = SUN.latitude, brightness = 2.4, color = Color3.fromRGB(255, 226, 190), exposure = -0.1 },
			-- The world's 0.2 left the car's shadow edge in visible steps.
			shadowSoftness = 0.6,
		},
	}
end

-- THE GTA GARAGE (2026-12-10). The owner, of the sunlit showroom's painted
-- walls (a1088ec): "again fix the lightung backdrop etc needs to just
-- visually look a lot better and detailed like a gta garage". So the
-- dealership is a private garage as GTA Online's are: graphite walls, a
-- walnut slat panel lit warm behind the car, black tool cabinets and a
-- tool wall, tyres and wheels racked, a polished grey concrete floor, LED
-- strips in a dark ceiling. The camera sees three walls and no more than
-- the ceiling's far half, so the walls are generated pictures (`hall`;
-- tools/concepts/make_gta_garage_jobs.py: back_B, left_A, the middle of
-- left_B for the side wall, each cropped of its painted ceiling and floor
-- and cut in two tiles) and what the owner sees is what was generated. The
-- pictures are drawn for a wall about 3.4 m high (a worktop at about a
-- metre, a tyre 0.6 m), so the room's ceiling is 3.4 m here, not the
-- shell's 6 m, or every cabinet stood twice the car's height. The car is
-- lit as Detail Bay lit it in the garage (the owner, 2026-12-09: "just
-- like you fixed the customization workshop"): the sun from nearly
-- overhead as the ceiling's light, the light studio sky's softboxes in
-- the paint, a soft panel at the eye; no depth of field.
do
	local sun = GarageThemes.themes.sunShowroom
	local H = 3.4 - GarageThemes.room.floorY -- the walls' height, 3.43 m
	local function wall(px: Vector2, tiles: { string }): Painting
		return { widthM = H * px.X * 2 / px.Y, cols = 2, rows = 1, tilePx = px, tiles = tiles }
	end
	local back = wall(Vector2.new(792, 582), { "rbxassetid://83505941067187", "rbxassetid://138022561300021" })
	local left = wall(Vector2.new(712, 582), { "rbxassetid://90169404239752", "rbxassetid://133604934833829" })
	local side = wall(Vector2.new(610, 582), { "rbxassetid://78418986888230", "rbxassetid://136502119493724" })
	local r = GarageThemes.room
	GarageThemes.themes.gtaGarage = {
		name = "GTA Garage",
		blurb = "The dealership: a private garage, graphite and walnut, LED strips",
		kind = "showroom",
		indoor = true,
		yawDeg = sun.yawDeg,
		colors = {
			floor = Color3.fromRGB(120, 122, 120),
			wall = Color3.fromRGB(40, 41, 40),
			ceiling = Color3.fromRGB(34, 34, 36),
			ring = Color3.fromRGB(88, 88, 92),
			-- The disc's line, warm as the slats' light.
			gold = Color3.fromRGB(208, 176, 124),
			plate = Color3.fromRGB(46, 46, 50),
			foot = Color3.fromRGB(22, 22, 24),
		},
		hall = {
			ceilingM = 3.4,
			-- Sampled from back_B's plain graphite beside the tyres: 24 at the
			-- top, 44 at mid height, the light line 56% down (204-228).
			fill = {
				top = Color3.fromRGB(24, 25, 24),
				mid = Color3.fromRGB(44, 45, 44),
				foot = Color3.fromRGB(28, 29, 28),
				midAt = 0.55,
				line = Color3.fromRGB(212, 213, 212),
				lineAt = 0.558,
				lineM = 0.02,
			},
			-- The tool wall's end at the back corner; the slats behind the
			-- turntable's middle (x = 0); the side wall's from the corner.
			left = { picture = left, fromM = (r.frontZ - r.backZ) - left.widthM },
			back = { picture = back, fromM = -r.leftX - back.widthM / 2 },
			side = { picture = side, fromM = 0 },
			floor = { image = "rbxassetid://101330558002291", tint = Color3.fromRGB(205, 205, 205) },
			reflect = {
				depthM = 2.6,
				clear = 0.55,
				left = "rbxassetid://88385825595839",
				back = "rbxassetid://136765489297106",
				side = "rbxassetid://102322819483601",
			},
			strips = { xs = { -4.4, -2.2, 0, 2.2, 4.4 }, widthM = 0.06, coveInM = 0.35, color = Color3.fromRGB(255, 250, 242), housing = Color3.fromRGB(20, 20, 22) },
			inlay = { inM = 0.16, lineM = 0.035 },
		},
		pendants = {},
		bakedGlowView = 0,
		floorReflectView = 0,
		floorReflect = 0,
		lights = { FILL },
		env = {
			sky = "light",
			ambient = Color3.fromRGB(92, 92, 96),
			outdoorAmbient = Color3.fromRGB(92, 92, 96),
			-- Gentle, as the sunlit showroom's: the strips glow without
			-- breaking into blocks at a phone's quality.
			bloom = { intensity = 0.2, size = 16, threshold = 2 },
			grade = { brightness = 0, contrast = 0.1, saturation = 0.02, tint = Color3.fromRGB(255, 255, 255) },
			atmosphere = { density = 0, haze = 0 },
			sun = { toM = ZENITH.toM, clockTime = ZENITH.clockTime, latitude = ZENITH.latitude, brightness = 1.7, color = Color3.fromRGB(255, 252, 248), exposure = -0.25 },
			shadowSoftness = 0.6,
		},
	}
	-- The owner, mid-build: "make a couple variations of the backdrop and try
	-- to have a window etc as i said earlier high quality" (concept D's
	-- sunlit windows). The same garage with daylight windows painted in
	-- (round 3 of the jobs: left_win_A, left_win_B, back_win_A, each made
	-- from back_B so they match), walked by the dealership's ROOM chip
	-- (`DEALER_ATTRIBUTE`) while the owner chooses.
	local function variant(name: string, blurb: string, walls: { left: Painting?, back: Painting?, leftReflect: string?, backReflect: string? }): Theme
		local base = GarageThemes.themes.gtaGarage
		local hall = table.clone(base.hall :: Hall)
		hall.reflect = table.clone(hall.reflect)
		local lw, bw = walls.left, walls.back
		if lw then
			hall.left = { picture = lw, fromM = (r.frontZ - r.backZ) - lw.widthM }
			hall.reflect.left = walls.leftReflect :: string
		end
		if bw then
			hall.back = { picture = bw, fromM = -r.leftX - bw.widthM / 2 }
			hall.reflect.back = walls.backReflect :: string
		end
		local t = table.clone(base)
		t.name, t.blurb, t.hall = name, blurb, hall
		return t
	end
	local px = Vector2.new(792, 582)
	GarageThemes.themes.gtaWindows = variant("GTA Garage, windows", "The dealership: the garage with four tall daylight windows on the left", {
		left = wall(px, { "rbxassetid://116728874333194", "rbxassetid://126840294759851" }),
		leftReflect = "rbxassetid://107517267655168",
	})
	GarageThemes.themes.gtaView = variant("GTA Garage, view", "The dealership: a wide window behind the car, a ribbon window over the cabinets", {
		left = wall(px, { "rbxassetid://111514797113372", "rbxassetid://89148938258997" }),
		leftReflect = "rbxassetid://110413567317813",
		back = wall(px, { "rbxassetid://71953919971831", "rbxassetid://133938101769872" }),
		backReflect = "rbxassetid://78211045035687",
	})
end
-- THE TALL ROOMS (2026-12-10). The owner, of the three GTA garages: "yes
-- detail and quality wise these look great but i liked the high roof and
-- windows in the back from the last concenpts. try to use that and those
-- colors from before with this quality". So concept D's room (a high roof
-- under dark steel beams, glass in slim charcoal frames, warm cream
-- plaster, golden sun, a near black polished floor) built as the GTA
-- garage is: every wall a generated picture laid unlit. Three rooms from
-- three generated concepts (tools/concepts/make_dealer_hall_jobs.py:
-- concept_A, B, C, then each one's back, left and side walls straight on,
-- 1584 x 672, cut in two tiles). The ceiling is 5.45 m: the top of the
-- view meets the back wall 5.7 to 7.5 m up (measured in Play with the
-- starter car, left to right), so a band of roof and beams shows over the
-- glass as in the concept (the screen's top 10 to 48 px), and a picture
-- 5.48 m tall is 12.92 m wide, the whole back wall (12.93 m). The car is
-- lit as in the GTA garage, warmer.
do
	local r = GarageThemes.room
	local CEILING = 5.45
	local H = CEILING - r.floorY
	local px = Vector2.new(792, 672)
	local function wall(a: string, b: string): Painting
		return { widthM = H * px.X * 2 / px.Y, cols = 2, rows = 1, tilePx = px, tiles = { "rbxassetid://" .. a, "rbxassetid://" .. b } }
	end
	local gta = GarageThemes.themes.gtaGarage
	local function room(o: {
		name: string,
		blurb: string,
		back: Painting,
		left: Painting,
		side: Painting,
		reflect: { left: string, back: string, side: string },
		fill: { top: Color3, mid: Color3, foot: Color3 },
		ceiling: Color3,
		sun: Color3,
		ambient: Color3,
	}): Theme
		local t = table.clone(gta)
		t.name, t.blurb = o.name, o.blurb
		t.colors = {
			-- Near black and warm, as concept D's polished floor.
			floor = Color3.fromRGB(34, 32, 30),
			wall = o.fill.mid,
			ceiling = o.ceiling,
			ring = Color3.fromRGB(70, 64, 58),
			gold = Color3.fromRGB(214, 178, 120),
			plate = Color3.fromRGB(40, 38, 36),
			foot = Color3.fromRGB(20, 19, 18),
		}
		t.hall = {
			ceilingM = CEILING,
			-- Hidden behind the pictures but at a wall's ends: the plaster's
			-- shade, sampled from the left walls' plain parts. No light line.
			fill = { top = o.fill.top, mid = o.fill.mid, foot = o.fill.foot, midAt = 0.55, line = o.fill.mid, lineAt = 0.5, lineM = 0 },
			left = { picture = o.left, fromM = (r.frontZ - r.backZ) - o.left.widthM },
			-- (Centred on the wall, which it all but fills.)
			back = { picture = o.back, fromM = math.max(0, (r.splitX + 0.27 - r.leftX - o.back.widthM) / 2) },
			side = { picture = o.side, fromM = 0 },
			-- The GTA garage's concrete, tinted near black.
			floor = { image = "rbxassetid://101330558002291", tint = Color3.fromRGB(66, 62, 58) },
			-- Deeper and stronger on the dark floor, as the concepts' glass
			-- lies in theirs.
			reflect = { depthM = 3.4, clear = 0.45, left = o.reflect.left, back = o.reflect.back, side = o.reflect.side },
			beams = { xs = { -3.4, 0, 3.4 }, widthM = 0.22, depthM = 0.4, headerM = 0.5, color = Color3.fromRGB(30, 28, 27) },
			inlay = { inM = 0.16, lineM = 0.035 },
		}
		local env = table.clone(gta.env)
		env.ambient, env.outdoorAmbient = o.ambient, o.ambient
		local sun = table.clone(assert(env.sun))
		sun.color = o.sun
		env.sun = sun
		t.env = env
		return t
	end
	local plaster = { top = Color3.fromRGB(150, 125, 95), mid = Color3.fromRGB(175, 150, 118), foot = Color3.fromRGB(130, 112, 92) }
	GarageThemes.themes.hallMorning = room({
		name = "Tall room, morning glass",
		blurb = "The dealership: glass behind the car on a desert morning, a plaster wall with a wheel sideboard",
		back = wall("95466977371040", "114097220495899"),
		left = wall("133474873946048", "101712771116404"),
		side = wall("124931799423780", "85172835873981"),
		reflect = { back = "rbxassetid://103885419314430", left = "rbxassetid://104453094023577", side = "rbxassetid://134427644466745" },
		fill = plaster,
		ceiling = Color3.fromRGB(96, 90, 84),
		sun = Color3.fromRGB(255, 242, 222),
		ambient = Color3.fromRGB(100, 95, 90),
	})
	GarageThemes.themes.hallGallery = room({
		name = "Tall room, gallery",
		blurb = "The dealership: a lit walnut panel behind the car under high windows, tall windows on the left",
		back = wall("113591610830305", "111613938967614"),
		left = wall("114279984738525", "95265258954800"),
		side = wall("106113572844242", "75717554587783"),
		reflect = { back = "rbxassetid://97373304744819", left = "rbxassetid://89806475562304", side = "rbxassetid://90380156679702" },
		fill = plaster,
		ceiling = Color3.fromRGB(120, 108, 94),
		sun = Color3.fromRGB(255, 238, 214),
		ambient = Color3.fromRGB(102, 95, 88),
	})
	GarageThemes.themes.hallSunset = room({
		name = "Tall room, sunset glass",
		blurb = "The dealership: glass behind the car at sunset, the room warm amber",
		back = wall("106656466403784", "75615486087419"),
		left = wall("77880128157232", "112593824005534"),
		side = wall("134770857998723", "124315962451505"),
		reflect = { back = "rbxassetid://137230767319592", left = "rbxassetid://73342714079881", side = "rbxassetid://94144292294289" },
		fill = { top = Color3.fromRGB(110, 75, 45), mid = Color3.fromRGB(150, 110, 72), foot = Color3.fromRGB(120, 88, 60) },
		ceiling = Color3.fromRGB(70, 54, 44),
		sun = Color3.fromRGB(255, 214, 172),
		ambient = Color3.fromRGB(104, 88, 78),
	})
end
-- THE BUILT ROOMS (2026-12-10, round three). The owner, of the tall rooms'
-- generated walls: "ok issue with the images one is that its too low
-- quality... try to make everything a bit simpler make more variations as
-- detailed as the last ones but maybe without image generation, you can
-- have one window etc raised cieldings and stuff just make a couple vars".
-- So the room is parts (`studio`): plaster walls with an unlit shade, one
-- window with real frames on a drawn outside, a raised ceiling with steel
-- beams or LED lines, a walnut slat panel, a sideboard. The car is lit as
-- in the GTA garage. (All on the ROOM chip since round four.)
do
	local r = GarageThemes.room
	local gta = GarageThemes.themes.gtaGarage
	local leftLen = r.frontZ - r.backZ -- 15.32 m
	local function room(name: string, blurb: string, st: Studio, look: { floor: Color3, ceiling: Color3, ring: Color3, sun: Color3, ambient: Color3 }): Theme
		local t = table.clone(gta)
		t.name, t.blurb = name, blurb
		t.hall = nil
		t.studio = st
		t.colors = {
			floor = look.floor,
			wall = st.walls.mid,
			ceiling = look.ceiling,
			ring = look.ring,
			gold = Color3.fromRGB(214, 178, 120),
			plate = Color3.fromRGB(40, 38, 36),
			foot = Color3.fromRGB(20, 19, 18),
		}
		local env = table.clone(gta.env)
		env.ambient, env.outdoorAmbient = look.ambient, look.ambient
		local sun = table.clone(assert(env.sun))
		sun.color = look.sun
		env.sun = sun
		t.env = env
		return t
	end
	local frame = Color3.fromRGB(34, 32, 31)
	local inlay = { inM = 0.16, lineM = 0.035 }

	-- LOFT: cream plaster under a 5.4 m roof of steel beams, one big window
	-- behind the car on a desert morning, a walnut sideboard on the left.
	GarageThemes.themes.studioLoft = room("Loft", "The dealership: a tall plaster loft, one big window behind the car", {
		ceilingM = 5.4,
		walls = { top = Color3.fromRGB(222, 210, 192), mid = Color3.fromRGB(212, 198, 178), foot = Color3.fromRGB(172, 158, 140), midAt = 0.5 },
		skirting = { heightM = 0.1, color = Color3.fromRGB(58, 52, 46) },
		window = {
			wall = "back",
			centreM = -r.leftX, -- behind the turntable (x = 0)
			widthM = 7.2,
			sillM = 0.4,
			headM = 4.5,
			panes = 4,
			transomM = 0.9,
			frame = frame,
			jambM = 0.3,
			sky = { top = Color3.fromRGB(132, 176, 222), horizon = Color3.fromRGB(246, 234, 214) },
			horizonM = 1.5,
			ground = { far = Color3.fromRGB(232, 210, 176), near = Color3.fromRGB(206, 178, 140) },
			skyline = Color3.fromRGB(222, 200, 170),
			spill = Color3.fromRGB(255, 238, 206),
		},
		beams = { xs = { -3.4, 0, 3.4 }, widthM = 0.22, depthM = 0.4, headerM = 0.5, color = Color3.fromRGB(32, 30, 29) },
		sideboard = { fromM = 0.6, lengthM = 2.8, wood = Color3.fromRGB(112, 72, 46), legs = Color3.fromRGB(28, 26, 25) },
		inlay = inlay,
	}, { floor = Color3.fromRGB(40, 38, 36), ceiling = Color3.fromRGB(70, 64, 58), ring = Color3.fromRGB(70, 64, 58), sun = Color3.fromRGB(255, 242, 222), ambient = Color3.fromRGB(100, 95, 90) })

	-- GALLERY: warm grey walls, a backlit walnut slat panel behind the car,
	-- one tall window on the left near the back corner, LED lines in a 5 m
	-- ceiling.
	GarageThemes.themes.studioGallery = room("Gallery", "The dealership: a walnut slat wall behind the car, one tall window on the left", {
		ceilingM = 5.0,
		walls = { top = Color3.fromRGB(196, 188, 178), mid = Color3.fromRGB(182, 174, 164), foot = Color3.fromRGB(146, 138, 128), midAt = 0.5 },
		skirting = { heightM = 0.1, color = Color3.fromRGB(48, 44, 40) },
		cove = Color3.fromRGB(255, 228, 190),
		window = {
			wall = "left",
			centreM = leftLen - 2.3, -- 2.3 m off the back corner
			widthM = 2.6,
			sillM = 0,
			headM = 4.2,
			panes = 2,
			transomM = 0.8,
			frame = frame,
			jambM = 0.3,
			sky = { top = Color3.fromRGB(150, 186, 222), horizon = Color3.fromRGB(250, 232, 204) },
			horizonM = 1.5,
			ground = { far = Color3.fromRGB(230, 206, 170), near = Color3.fromRGB(200, 170, 132) },
			skyline = Color3.fromRGB(218, 196, 166),
			spill = Color3.fromRGB(255, 236, 204),
		},
		slats = {
			centreM = -r.leftX,
			widthM = 5.2,
			heightM = 3.2,
			slatM = 0.05,
			gapM = 0.025,
			wood = { Color3.fromRGB(120, 76, 46), Color3.fromRGB(108, 68, 42), Color3.fromRGB(128, 82, 50) },
			back = Color3.fromRGB(26, 20, 16),
			led = Color3.fromRGB(255, 206, 150),
		},
		strips = { xs = { -3, 0, 3 }, widthM = 0.05, coveInM = 0.35, color = Color3.fromRGB(255, 248, 238), housing = Color3.fromRGB(30, 29, 28) },
		inlay = inlay,
	}, { floor = Color3.fromRGB(36, 34, 33), ceiling = Color3.fromRGB(52, 50, 48), ring = Color3.fromRGB(70, 64, 58), sun = Color3.fromRGB(255, 240, 218), ambient = Color3.fromRGB(100, 95, 90) })

	-- DUSK: graphite walls, warm LED lines, one wide window behind the car at
	-- sunset under a 5.4 m roof of beams.
	GarageThemes.themes.studioDusk = room("Dusk", "The dealership: graphite and warm LED lines, one wide window behind the car at sunset", {
		ceilingM = 5.4,
		walls = { top = Color3.fromRGB(62, 60, 60), mid = Color3.fromRGB(50, 49, 50), foot = Color3.fromRGB(34, 33, 34), midAt = 0.5 },
		skirting = { heightM = 0.1, color = Color3.fromRGB(20, 20, 21) },
		cove = Color3.fromRGB(255, 196, 140),
		window = {
			wall = "back",
			centreM = -r.leftX,
			widthM = 9.0,
			sillM = 0.9,
			headM = 3.3,
			panes = 6,
			frame = Color3.fromRGB(22, 22, 23),
			jambM = 0.3,
			sky = { top = Color3.fromRGB(64, 58, 108), horizon = Color3.fromRGB(255, 146, 78) },
			horizonM = 1.5,
			ground = { far = Color3.fromRGB(104, 66, 52), near = Color3.fromRGB(52, 38, 34) },
			skyline = Color3.fromRGB(46, 32, 42),
			spill = Color3.fromRGB(255, 156, 96),
		},
		beams = { xs = { -3.4, 0, 3.4 }, widthM = 0.22, depthM = 0.4, headerM = 0.5, color = Color3.fromRGB(20, 20, 21) },
		strips = { xs = { -1.7, 1.7 }, widthM = 0.05, coveInM = 0.35, color = Color3.fromRGB(255, 236, 214), housing = Color3.fromRGB(20, 20, 21) },
		inlay = inlay,
	}, { floor = Color3.fromRGB(30, 29, 29), ceiling = Color3.fromRGB(26, 26, 28), ring = Color3.fromRGB(64, 60, 58), sun = Color3.fromRGB(255, 222, 188), ambient = Color3.fromRGB(100, 90, 86) })
end
-- THE GARAGE SHOWROOMS (2026-12-10, round four). The owner, of the built
-- rooms: "let me pick between all. also these shells look horrible way way
-- way more detail literally like a gta garage showroom for cars top tier
-- 100x better". Three rooms at GTA Online's garages' detail (client
-- Garage/GarageBay): a workshop garage, a daylight showroom, a night
-- garage. Every room so far is on the ROOM chip.
do
	local r = GarageThemes.room
	local gta = GarageThemes.themes.gtaGarage
	local mid = -r.leftX -- along the back wall: behind the turntable
	local leftLen = r.frontZ - r.backZ
	local function room(name: string, blurb: string, bay: BayRoom, look: { floor: Color3, ring: Color3, gold: Color3, sun: Color3, ambient: Color3, sunBright: number? }): Theme
		local t = table.clone(gta)
		t.name, t.blurb = name, blurb
		t.hall = nil
		t.showBay = bay
		t.colors = {
			floor = look.floor,
			wall = bay.wall.color,
			ceiling = bay.ceiling.color,
			ring = look.ring,
			gold = look.gold,
			plate = Color3.fromRGB(36, 36, 38),
			foot = Color3.fromRGB(18, 18, 19),
		}
		local env = table.clone(gta.env)
		env.ambient, env.outdoorAmbient = look.ambient, look.ambient
		local sun = table.clone(assert(env.sun))
		sun.color = look.sun
		sun.brightness = look.sunBright or sun.brightness
		env.sun = sun
		t.env = env
		return t
	end
	local inlay = { inM = 0.16, lineM = 0.035 }
	local steel = Color3.fromRGB(36, 37, 40)

	-- GARAGE: GTA's car garage. Board-formed concrete over a diamond plate
	-- wainscot with a lit steel rail, black I-beam columns, an epoxy floor
	-- with yellow bay lines, a beamed roof of LED troffers, wall washers. Neon
	-- stripes behind the car; tool chests, a workbench and pegboard, a roller
	-- shutter on the left; racked tyres and wheels on the right.
	GarageThemes.themes.bayGarage = room("Garage", "The dealership: a GTA style car garage, concrete, steel and neon", {
		ceilingM = 5.2,
		floor = { color = Color3.fromRGB(86, 88, 92), material = Enum.Material.SmoothPlastic, reflectance = 0.06, tileM = nil, seam = nil, lines = Color3.fromRGB(226, 182, 40), lineXs = { -3.6, 3.6 } },
		wall = { color = Color3.fromRGB(150, 148, 144), material = Enum.Material.Concrete, panelW = 2.4, panelH = 1.4, reveal = Color3.fromRGB(78, 76, 74) },
		wainscot = { heightM = 1.2, color = Color3.fromRGB(150, 152, 156), material = Enum.Material.DiamondPlate, seamM = 1.2, rail = Color3.fromRGB(170, 172, 176), led = Color3.fromRGB(255, 246, 232) },
		columns = { everyM = 3.2, color = steel, material = Enum.Material.Metal, clad = false },
		ceiling = { color = Color3.fromRGB(40, 40, 42), coffered = false, beam = steel },
		lights = { rowsZ = { -3.6, 0, 3.6 }, colsX = { -3.2, 0, 3.2 }, panel = Vector2.new(1.4, 0.3), color = Color3.fromRGB(250, 252, 255), brightness = 1.4, range = 16 },
		washers = { everyM = 2.4, color = Color3.fromRGB(255, 240, 218), brightness = 2.2, can = Color3.fromRGB(24, 24, 26) },
		accent = Color3.fromRGB(255, 122, 61),
		feature = { kind = "neon", widthM = 4.6, heightM = 2.6, color = Color3.fromRGB(255, 122, 61), color2 = Color3.fromRGB(30, 30, 33) },
		shutter = { wall = "left", atM = leftLen - 6.0, widthM = 3.2, heightM = 3.4, color = Color3.fromRGB(176, 178, 182) },
		props = {
			{ kind = "chest", wall = "left", atM = leftLen - 2.6, color = Color3.fromRGB(176, 28, 30) },
			{ kind = "bench", wall = "back", atM = 0.35, lengthM = 2.0 },
			{ kind = "chest", wall = "back", atM = 2.5, color = Color3.fromRGB(176, 28, 30) },
			{ kind = "tyres", wall = "back", atM = 9.2, lengthM = 2.4 },
			{ kind = "wheels", wall = "back", atM = 11.7, lengthM = 0.9 },
			{ kind = "drum", wall = "side", atM = 0.6, color = Color3.fromRGB(40, 70, 140) },
			{ kind = "drum", wall = "side", atM = 1.3, color = Color3.fromRGB(176, 28, 30) },
			{ kind = "extinguisher", wall = "left", atM = leftLen - 0.8, lengthM = 0.3 },
			{ kind = "tyres", wall = "side", atM = 2.2, lengthM = 2.0 },
		},
		inlay = inlay,
	}, { floor = Color3.fromRGB(86, 88, 92), ring = Color3.fromRGB(60, 60, 64), gold = Color3.fromRGB(226, 182, 40), sun = Color3.fromRGB(255, 250, 244), ambient = Color3.fromRGB(88, 88, 92), sunBright = 1.4 })

	-- SHOWROOM: a daylight dealership. Warm white panelled walls over walnut,
	-- walnut clad columns, a polished stone floor in big tiles, one wide
	-- window behind the car on a desert morning, a coffered roof of
	-- downlights; a leather lounge and a wall screen on the left, wheels on
	-- plinths on the right.
	GarageThemes.themes.bayShowroom = room("Showroom", "The dealership: a daylight showroom, white and walnut, one wide window", {
		ceilingM = 5.4,
		floor = { color = Color3.fromRGB(196, 192, 186), material = Enum.Material.Marble, reflectance = 0.1, tileM = 1.2, seam = Color3.fromRGB(150, 146, 140) },
		wall = { color = Color3.fromRGB(236, 232, 224), material = Enum.Material.SmoothPlastic, panelW = 1.8, panelH = 1.6, reveal = Color3.fromRGB(176, 170, 160) },
		wainscot = { heightM = 1.0, color = Color3.fromRGB(116, 76, 48), material = Enum.Material.Wood, seamM = 0.9, rail = Color3.fromRGB(196, 170, 120), led = Color3.fromRGB(255, 232, 196) },
		columns = { everyM = 3.6, color = Color3.fromRGB(116, 76, 48), material = Enum.Material.Wood, clad = true },
		ceiling = { color = Color3.fromRGB(226, 222, 214), coffered = true, beam = Color3.fromRGB(214, 208, 198) },
		lights = { rowsZ = { -3.6, 0, 3.6 }, colsX = { -3.6, -1.2, 1.2, 3.6 }, panel = Vector2.new(0.5, 0.5), color = Color3.fromRGB(255, 250, 240), brightness = 1.1, range = 14 },
		washers = { everyM = 2.2, color = Color3.fromRGB(255, 236, 206), brightness = 1.8, can = Color3.fromRGB(200, 196, 188) },
		accent = Color3.fromRGB(196, 170, 120),
		window = {
			wall = "back",
			centreM = mid,
			widthM = 6.4,
			sillM = 0,
			headM = 4.4,
			panes = 4,
			transomM = 0.9,
			frame = Color3.fromRGB(30, 30, 32),
			jambM = 0.35,
			sky = { top = Color3.fromRGB(122, 170, 222), horizon = Color3.fromRGB(246, 236, 218) },
			horizonM = 1.5,
			ground = { far = Color3.fromRGB(230, 208, 172), near = Color3.fromRGB(204, 176, 138) },
			skyline = Color3.fromRGB(220, 198, 168),
			spill = Color3.fromRGB(255, 240, 210),
		},
		props = {
			{ kind = "sofa", wall = "left", atM = leftLen - 4.2, lengthM = 2.4, color = Color3.fromRGB(58, 40, 30) },
			{ kind = "tv", wall = "left", atM = leftLen - 3.9 },
			{ kind = "plinth", wall = "back", atM = 1.4 },
			{ kind = "plinth", wall = "back", atM = 11.4 },
			{ kind = "cabinet", wall = "side", atM = 0.6, lengthM = 3.0, color = Color3.fromRGB(116, 76, 48) },
		},
		inlay = inlay,
	}, { floor = Color3.fromRGB(196, 192, 186), ring = Color3.fromRGB(150, 140, 126), gold = Color3.fromRGB(196, 170, 120), sun = Color3.fromRGB(255, 246, 232), ambient = Color3.fromRGB(110, 106, 100), sunBright = 1.3 })

	-- NIGHT: GTA's office garage after dark. Graphite walls, black lacquer
	-- wainscot under a warm LED rail, black steel, a gloss black floor, the
	-- city at night through one wide window behind the car, warm neon
	-- accents; black cabinets, a lounge and a wall screen.
	GarageThemes.themes.bayNight = room("Night", "The dealership: a night garage, gloss black, warm neon, the city through the glass", {
		ceilingM = 5.2,
		floor = { color = Color3.fromRGB(22, 22, 24), material = Enum.Material.SmoothPlastic, reflectance = 0.16, tileM = 1.5, seam = Color3.fromRGB(34, 34, 37) },
		wall = { color = Color3.fromRGB(54, 54, 58), material = Enum.Material.SmoothPlastic, panelW = 1.2, panelH = 5.2, reveal = Color3.fromRGB(28, 28, 30) },
		wainscot = { heightM = 0.9, color = Color3.fromRGB(16, 16, 18), material = Enum.Material.SmoothPlastic, seamM = 1.2, rail = Color3.fromRGB(30, 30, 32), led = Color3.fromRGB(255, 150, 80) },
		columns = { everyM = 3.2, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal, clad = false },
		ceiling = { color = Color3.fromRGB(18, 18, 20), coffered = false, beam = Color3.fromRGB(24, 24, 26) },
		lights = { rowsZ = { -3.6, 0, 3.6 }, colsX = { -3.2, 0, 3.2 }, panel = Vector2.new(2.2, 0.08), color = Color3.fromRGB(255, 236, 214), brightness = 0.9, range = 14 },
		washers = { everyM = 2.4, color = Color3.fromRGB(255, 176, 110), brightness = 2.0, can = Color3.fromRGB(14, 14, 15) },
		accent = Color3.fromRGB(255, 122, 61),
		window = {
			wall = "back",
			centreM = mid,
			widthM = 8.0,
			sillM = 0.5,
			headM = 3.8,
			panes = 5,
			frame = Color3.fromRGB(16, 16, 18),
			jambM = 0.35,
			sky = { top = Color3.fromRGB(10, 12, 28), horizon = Color3.fromRGB(70, 44, 72) },
			horizonM = 1.5,
			ground = { far = Color3.fromRGB(24, 20, 26), near = Color3.fromRGB(12, 11, 14) },
			skyline = Color3.fromRGB(20, 18, 26),
			spill = Color3.fromRGB(120, 90, 140),
		},
		cityLights = Color3.fromRGB(255, 206, 140),
		props = {
			{ kind = "cabinet", wall = "back", atM = 0.4, lengthM = 1.8, color = Color3.fromRGB(14, 14, 16) },
			{ kind = "cabinet", wall = "back", atM = 10.7, lengthM = 1.8, color = Color3.fromRGB(14, 14, 16) },
			{ kind = "sofa", wall = "left", atM = leftLen - 4.2, lengthM = 2.4, color = Color3.fromRGB(22, 22, 24) },
			{ kind = "tv", wall = "left", atM = leftLen - 3.9 },
			{ kind = "neonbar", wall = "side", atM = 0.4, lengthM = 4.0 },
		},
		inlay = inlay,
	}, { floor = Color3.fromRGB(22, 22, 24), ring = Color3.fromRGB(40, 40, 44), gold = Color3.fromRGB(255, 150, 80), sun = Color3.fromRGB(255, 236, 214), ambient = Color3.fromRGB(70, 66, 72), sunBright = 1.2 })
end

GarageThemes.DEALER = "bayGarage"
-- The dealership's rooms the ROOM chip walks, and the LocalPlayer attribute
-- that names the one in use (unset: DEALER). The owner, round four: "let
-- me pick between all": every room so far, newest first. Once they pick,
-- the pick becomes DEALER and the chip and the rest go.
GarageThemes.DEALER_ATTRIBUTE = "DealerRoom"
GarageThemes.BAY_ROOMS = { "bayGarage", "bayShowroom", "bayNight" }
GarageThemes.STUDIO_ROOMS = { "studioLoft", "studioGallery", "studioDusk" }
GarageThemes.PICTURE_ROOMS = { "hallMorning", "hallGallery", "hallSunset", "gtaGarage", "gtaWindows", "gtaView" }
GarageThemes.DEALER_ROOMS = table.clone(GarageThemes.BAY_ROOMS)
for _, id in GarageThemes.STUDIO_ROOMS do
	table.insert(GarageThemes.DEALER_ROOMS, id)
end
for _, id in GarageThemes.PICTURE_ROOMS do
	table.insert(GarageThemes.DEALER_ROOMS, id)
end
function GarageThemes.dealer(id: any): string
	if type(id) == "string" and table.find(GarageThemes.DEALER_ROOMS, id) then
		return id
	end
	return GarageThemes.DEALER
end
;(GarageThemes.themes :: any).detailBay = nil
;(GarageThemes.themes :: any).bayLights = nil

-- Majlis Garage is the main look, the owner's pick of the four (2026-12-06:
-- "lets go with room 3"): the garage's ROOM chip that walked them is gone,
-- and the other three are reached by Studio's T and the GarageTheme
-- attribute alone.
GarageThemes.MAIN = "majlisGarage"
GarageThemes.order = { "majlisGarage", "oldGarage", "bodyShop", "collector" }

function GarageThemes.resolve(id: any): string
	if type(id) == "string" and GarageThemes.themes[id] then
		return id
	end
	return GarageThemes.MAIN
end

function GarageThemes.get(id: any): Theme
	return GarageThemes.themes[GarageThemes.resolve(id)]
end

return GarageThemes
