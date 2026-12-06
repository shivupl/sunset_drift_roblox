--!strict
-- The garage's interior looks: how the display bay is dressed, lit and graded
-- while a player is in it. The owner, 2026-11-09: "work heavily on the garage
-- aesthetics. 1. the garage interior making it more appealing, you can create
-- multiple versions ... 2. the garage lighting - needs to be optimal and needs
-- to be best to show car edits ... quality work reflective of a tripleA title".
--
-- Side variants per keep-design-variations: SUNDOWN is the main look since
-- 2026-11-12 (the owner, of the concept garage_thumbs_polish_G: "try to
-- replicate this interior for the garage ... keep the current ui but the
-- interior and positioning try to replicate as best you can"); Tungsten (the
-- main look until then: the owner chose the garage direction over the
-- studios, below, then that look, brighter), Tungsten Bright and Tungsten
-- Low (brighter still, and its first, darker cut), After Hours, Golden Bay,
-- and the first cut's Studio, Gallery and Workshop are the others. In
-- Studio, T cycles them while the garage view is open (the LocalPlayer
-- attribute GarageTheme holds the choice); players get Sundown.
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
}

-- A hanging enamel lamp (the cozy looks): its shade's centre in the view
-- frame, and the SpotLight it throws straight down. The view adds the light
-- to the look's own (GarageInterior.lights).
export type Pendant = { positionM: Vector3, brightness: number, rangeM: number, angleDeg: number }

-- A twin-tube shop light hung on chains over the camera's side of the car:
-- the key light that shows the paint, from a fixture you can see (the
-- owner, 2026-11-09, on Tungsten: "the lighting could use some work, too
-- dark"). Its SpotLight shines from the tubes toward aimM (GarageInterior.lights).
export type ShopLight = { positionM: Vector3, aimM: Vector3, lengthM: number, brightness: number, rangeM: number, angleDeg: number, color: Color3 }

-- Sundown's bay: a brick workshop with two roller doors open in the display
-- bay's left wall, the evening outside them.
--   doors    each opening along the left wall, view-frame z from and to
--     (read off the concept from the view's eye: the far door fills 30 to
--     40% of the screen's width, the near one 4 to 27%), and their height
--   wallM    the brick wall's thickness (the doors' reveals)
--   columnsX steel columns against the back wall
--   sky      what stands outside the doors while the view is open: a
--     glowing card of evening sky and far dunes this far out from the wall,
--     this wide and high, its middle at this z; `horizonM` is the horizon's
--     height on it (the eye's); `clear` how far the painted sky lets the
--     card's own glow through, at its top, its middle and the horizon
--   streaks  the low sun painted on the floor inside each door, for a
--     look whose sun does not come in (none for one with `env.sun`, which
--     lays the real thing there): the way it falls across the floor
--     (view-frame x and z, a unit; the world's own sun, measured 2026-11-12,
--     is (-0.59, 0.07, -0.80) from the bay, so its light runs the other
--     way), how far each door's reaches, and how see-through it is at the
--     door (it fades out along its length)
export type Bay = {
	doors: { { z0: number, z1: number } },
	doorHeightM: number,
	wallM: number,
	columnsX: { number },
	sky: { outM: number, widthM: number, heightM: number, centreZ: number, horizonM: number, clear: { number } },
	streaks: { dir: Vector2, lengthM: { number }, clear: number }?,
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
	left: Painting,
	back: Painting,
	-- The floor's reflection of each glass wall: how far it reaches into the
	-- room, how see-through, and its picture (tools/concepts/reflect.swift).
	reflect: { depthM: number, clear: number, left: string, back: string }?,
	-- The thin gold line round the turntable's top: how far in from its edge,
	-- and how wide.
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
	kind: string, -- the builder: "sundown" | "showroom" | "cozy" | "studio" | "gallery" | "workshop"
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
	-- the chests, the tyres), "villa" or "pit" (GarageInterior's dressVilla,
	-- dressPit); and a glowing line along the walls' foot.
	dressing: string?,
	cove: Color3?,
	-- The showroom's glass walls.
	glass: Glass?,
	-- The cozy looks' dressing.
	pendants: { Pendant }?,
	-- A lamp on an arm over the back wall's sign and pegboard; its light
	-- shines from positionM toward aimM, warm like the bulbs.
	wallLamp: { positionM: Vector3, aimM: Vector3, brightness: number, rangeM: number, angleDeg: number }?,
	signs: { Sign }?,
	shopLights: { ShopLight }?,
	dust: boolean?, -- motes drifting in the light (Golden Bay)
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

local COOL = Color3.fromRGB(236, 242, 255)
local NEUTRAL = Color3.fromRGB(255, 250, 242)
local WARM = Color3.fromRGB(255, 226, 186)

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
			-- 75 m of card from z -50 to 25 covers what both doors show from
			-- every shot's eye. The card glows (Neon) and the painted sky
			-- over it thins toward the horizon, so the doors are the
			-- brightest thing in the room, as the concept's: painted alone
			-- (a SurfaceGui's Brightness changed nothing in the emulator) the
			-- evening was a dim orange wall.
			sky = { outM = 30, widthM = 75, heightM = 18, centreZ = -12.5, horizonM = 1.6, clear = { 0, 0.15, 0.85 } },
			-- No painted streaks (they were { dir = (0.594, 0.805), lengthM =
			-- { 4.6, 6 }, clear = 0.45 }): the view's sun comes through the
			-- doors now and lays its own light across the floor (`env.sun`).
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
	-- THE COZY LOOKS (2026-11-09). The owner, on the Workshop look: "this one
	-- where it looks like an actual garage is the direction i want to head
	-- but why is it so bright/glowy? i wanted a more cozy kind of aesthetic
	-- ... with more ambient mechanic shop vibes. make some more variations".
	-- What made it glow: a 1.4 softbox and two 1+ spots on a white car under
	-- the world's bloom (threshold 1.1), and the turntable ring as Neon. The
	-- research (warm 2700-3000 K light in layers, pools from visible
	-- fixtures, dim ambient, a faint cool fill from outside, lived-in
	-- clutter; TUNING.md "GarageThemes") gives these: the real workshop
	-- walls, its own lamps doing the lighting, warm and low, and bloom only
	-- on the bulbs.
	--
	-- Tungsten Low: the first Tungsten (179b805), kept to compare. Three
	-- enamel pendants over the car in warm pools, the shell's strips dimmed
	-- to a warm glow, a pegboard, oil-can shelves, a tin sign and a clock on
	-- the back wall, a faint dusk-blue fill from the door. The owner picked
	-- this look and found it "too dark"; Tungsten (below) is it brighter.
	tungstenLow = {
		name = "Tungsten Low",
		blurb = "The first Tungsten: warm pools only, a dark room",
		kind = "cozy",
		colors = {
			strip = Color3.fromRGB(176, 132, 84), -- the shell's strip lenses, a warm low glow
			shade = Color3.fromRGB(38, 62, 50), -- green enamel
			bulb = Color3.fromRGB(255, 198, 130),
			cord = Color3.fromRGB(24, 24, 26),
			pegboard = Color3.fromRGB(132, 100, 66),
			tool = Color3.fromRGB(46, 48, 52),
			toolRed = Color3.fromRGB(150, 34, 28),
			shelf = Color3.fromRGB(70, 72, 76),
			can1 = Color3.fromRGB(176, 40, 30),
			can2 = Color3.fromRGB(214, 168, 40),
			can3 = Color3.fromRGB(40, 78, 140),
			can4 = Color3.fromRGB(46, 96, 58),
			clock = Color3.fromRGB(232, 226, 210),
			mat = Color3.fromRGB(30, 30, 32),
			-- The display bay's back wall: with the photo backdrop gone the
			-- shell shows its outside sandstone there, which read as a dirt
			-- wall; red brick reads as a workshop (measured live 2026-11-09).
			brick = Color3.fromRGB(122, 70, 52),
		},
		-- 1.6, measured live: at 1.1, with the shell's painted-on light still
		-- on, the room lit flat and the lamps made no pools; with that light
		-- off (bakedGlowView 0) 2.2 burned a white car, 1.6 gave a warm pool
		-- with the paint still reading.
		pendants = {
			{ positionM = Vector3.new(-1.7, 3.5, 0.2), brightness = 1.6, rangeM = 9, angleDeg = 75 },
			{ positionM = Vector3.new(0, 3.5, 0.2), brightness = 1.6, rangeM = 9, angleDeg = 75 },
			{ positionM = Vector3.new(1.7, 3.5, 0.2), brightness = 1.6, rangeM = 9, angleDeg = 75 },
		},
		-- A caged lamp on an arm over the sign and pegboard, lighting the
		-- wall down (the room's own fixtures light the room).
		-- 1.2: from 0.9 to 1.6 made little difference live (the light grazes
		-- the brick), so it stays moderate.
		wallLamp = { positionM = Vector3.new(-2.6, 4.1, -5.55), aimM = Vector3.new(-2.6, 1.2, -6.0), brightness = 1.2, rangeM = 7, angleDeg = 70 },
		signs = {
			{ text = "HAJWALA MOTORS", arabic = "هجولة", positionM = Vector3.new(-1.2, 2.9, -5.93), sizeM = Vector2.new(2.2, 0.9), neon = false, color = Color3.fromRGB(236, 226, 200), background = Color3.fromRGB(34, 64, 52) },
		},
		-- The shell's painted-on light off in the view: at 0.35 it lit the
		-- room flat and took the pools away.
		bakedGlowView = 0,
		floorReflectView = 0.03,
		floorReflect = 0,
		lights = {
			-- A soft warm panel along the camera side, low: the long line down
			-- the doors, so paint still reads between the pendants' pools.
			{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 1.4, 1.2), brightness = 0.45, rangeM = 9, angleDeg = 80, color = Color3.fromRGB(255, 214, 170), sizeM = 2 },
			-- Dusk through the open door, behind the camera: faint and blue, so
			-- the shadow side is cool against the warm lamps.
			{ type = "SpotLight", positionM = Vector3.new(0, 3.2, 8.8), brightness = 0.35, rangeM = 14, angleDeg = 70, color = Color3.fromRGB(150, 176, 220) },
			-- A pool over the lift car beyond the columns, so the workshop
			-- behind has a lit corner of its own.
			{ type = "SpotLight", positionM = Vector3.new(11.5, 4.6, -1.5), aimM = Vector3.new(11.5, 0, -1.5), brightness = 0.8, rangeM = 9, angleDeg = 80, color = Color3.fromRGB(255, 196, 130) },
			-- Low and warm off the floor: sills, wheels.
			{ type = "PointLight", positionM = Vector3.new(0, 0.3, 3.0), brightness = 0.2, rangeM = 4.5, angleDeg = 0, color = Color3.fromRGB(255, 200, 150) },
		},
		env = {
			sky = "dark",
			-- 66/54/44: at 44/36/30 with the painted-on light off the room
			-- went black past the pool (pegboard, shelf gone).
			ambient = Color3.fromRGB(66, 54, 44),
			bloom = { intensity = 0.45, size = 18, threshold = 1.6 },
			grade = { brightness = -0.02, contrast = 0.1, saturation = 0.06, tint = Color3.fromRGB(255, 238, 220) },
			dof = { farIntensity = 0.12, inFocusRadiusM = 5 },
		},
	},
	-- After Hours: the shop shut for the night. One lamp over the car, the
	-- strips off, moonlight through the high window and the door, a red neon
	-- sign on the back wall. Moodiest; the car is the lit thing.
	afterHours = {
		name = "After Hours",
		blurb = "One lamp, moonlight, a neon sign",
		kind = "cozy",
		colors = {
			strip = Color3.fromRGB(60, 58, 54), -- off
			shade = Color3.fromRGB(24, 24, 26),
			bulb = Color3.fromRGB(255, 206, 150),
			cord = Color3.fromRGB(20, 20, 22),
			pegboard = Color3.fromRGB(112, 86, 58),
			tool = Color3.fromRGB(40, 42, 46),
			toolRed = Color3.fromRGB(130, 30, 26),
			shelf = Color3.fromRGB(60, 62, 66),
			can1 = Color3.fromRGB(150, 36, 28),
			can2 = Color3.fromRGB(190, 150, 36),
			can3 = Color3.fromRGB(36, 70, 128),
			can4 = Color3.fromRGB(40, 86, 52),
			clock = Color3.fromRGB(210, 206, 196),
			mat = Color3.fromRGB(26, 26, 28),
			brick = Color3.fromRGB(96, 58, 46),
		},
		pendants = {
			{ positionM = Vector3.new(0, 3.6, 0.2), brightness = 1.6, rangeM = 10, angleDeg = 85 },
		},
		wallLamp = { positionM = Vector3.new(-4.0, 3.6, -5.55), aimM = Vector3.new(-4.0, 1.0, -6.0), brightness = 0.5, rangeM = 6, angleDeg = 70 },
		signs = {
			{ text = "هجولة", positionM = Vector3.new(-2.2, 3.1, -5.93), sizeM = Vector2.new(1.8, 0.8), neon = true, color = Color3.fromRGB(255, 70, 90) },
		},
		bakedGlowView = 0,
		floorReflectView = 0.04,
		floorReflect = 0,
		lights = {
			-- Moonlight from the door, behind the camera: the cool side.
			{ type = "SpotLight", positionM = Vector3.new(0, 3.4, 8.8), brightness = 0.55, rangeM = 15, angleDeg = 60, color = Color3.fromRGB(120, 150, 210) },
			-- The neon's red spill on the wall and the car's flank toward it.
			-- 0.4: at 0.6 it bathed the whole wall and a red car in red (live).
			{ type = "PointLight", positionM = Vector3.new(-2.2, 3.1, -5.5), brightness = 0.4, rangeM = 5, angleDeg = 0, color = Color3.fromRGB(255, 60, 80) },
			-- A soft warm line down the doors, very low.
			{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 1.4, 1.2), brightness = 0.3, rangeM = 9, angleDeg = 80, color = Color3.fromRGB(255, 214, 170), sizeM = 2 },
			-- The bench lamp beyond the columns, a small warm pool.
			{ type = "SpotLight", positionM = Vector3.new(9.7, 2.4, -5.6), aimM = Vector3.new(9.7, 0.9, -5.9), brightness = 0.7, rangeM = 5, angleDeg = 80, color = Color3.fromRGB(255, 190, 120) },
		},
		env = {
			sky = "dark",
			ambient = Color3.fromRGB(34, 36, 46),
			bloom = { intensity = 0.6, size = 20, threshold = 1.5 },
			grade = { brightness = -0.03, contrast = 0.14, saturation = 0.05, tint = Color3.fromRGB(240, 242, 255) },
			dof = { farIntensity = 0.14, inFocusRadiusM = 5 },
		},
	},
	-- Golden Bay: the shutter up at the end of the day, the low sun coming in
	-- through the door across the floor and the car, dust drifting in it, the
	-- inside left in warm shade.
	goldenBay = {
		name = "Golden Bay",
		blurb = "Evening sun through the door, dust in the air",
		kind = "cozy",
		colors = {
			strip = Color3.fromRGB(120, 96, 70), -- off but catching the light
			shade = Color3.fromRGB(70, 42, 30), -- rust-red enamel
			bulb = Color3.fromRGB(150, 120, 90), -- unlit
			cord = Color3.fromRGB(24, 24, 26),
			pegboard = Color3.fromRGB(138, 104, 68),
			tool = Color3.fromRGB(48, 50, 54),
			toolRed = Color3.fromRGB(156, 36, 30),
			shelf = Color3.fromRGB(74, 76, 80),
			can1 = Color3.fromRGB(180, 44, 32),
			can2 = Color3.fromRGB(220, 172, 44),
			can3 = Color3.fromRGB(44, 82, 146),
			can4 = Color3.fromRGB(50, 100, 62),
			clock = Color3.fromRGB(236, 228, 210),
			mat = Color3.fromRGB(32, 30, 30),
			brick = Color3.fromRGB(132, 78, 56),
		},
		-- Unlit: brightness 0 adds no light (they stay as fixtures).
		pendants = {
			{ positionM = Vector3.new(-1.7, 3.6, 0.2), brightness = 0, rangeM = 1, angleDeg = 60 },
			{ positionM = Vector3.new(1.7, 3.6, 0.2), brightness = 0, rangeM = 1, angleDeg = 60 },
		},
		signs = {
			{ text = "HAJWALA MOTORS", arabic = "هجولة", positionM = Vector3.new(-1.2, 2.9, -5.93), sizeM = Vector2.new(2.2, 0.9), neon = false, color = Color3.fromRGB(240, 228, 200), background = Color3.fromRGB(120, 40, 30) },
		},
		dust = true,
		bakedGlowView = 0,
		floorReflectView = 0.03,
		floorReflect = 0,
		lights = {
			-- The sun through the door: low, warm, from the front left, across
			-- the car and onto the floor and back wall.
			{ type = "SpotLight", positionM = Vector3.new(-1.5, 2.6, 9.0), aimM = Vector3.new(0.6, 0.3, -2.0), brightness = 2.2, rangeM = 16.8, angleDeg = 40, color = Color3.fromRGB(255, 166, 92) },
			-- Its bounce off the floor and walls, everywhere, warm and dim.
			{ type = "SurfaceLight", positionM = Vector3.new(0, 5.6, 0.4), aimM = Vector3.new(0, 0, 0.4), brightness = 0.4, rangeM = 12, angleDeg = 120, color = Color3.fromRGB(255, 196, 150), sizeM = 4 },
			-- The shade side, cool: sky from the high window.
			{ type = "SurfaceLight", positionM = Vector3.new(5.6, 2.6, -1.0), brightness = 0.3, rangeM = 9, angleDeg = 80, color = Color3.fromRGB(150, 170, 210), sizeM = 2 },
		},
		env = {
			sky = "dark",
			ambient = Color3.fromRGB(62, 48, 38),
			bloom = { intensity = 0.55, size = 24, threshold = 1.3 },
			grade = { brightness = 0, contrast = 0.08, saturation = 0.1, tint = Color3.fromRGB(255, 232, 205) },
			dof = { farIntensity = 0.12, inFocusRadiusM = 5 },
		},
	},
	-- A dark detailing studio: black epoxy floor, charcoal walls with upright
	-- LED strips, a honeycomb LED grid over the turntable, a lit amber ring
	-- round it, and a smoked glass wall to the workshop beyond. Dark rooms
	-- make paint read: the car is the brightest thing on screen.
	studio = {
		name = "Studio",
		blurb = "Dark detailing studio, honeycomb lights",
		kind = "studio",
		-- Measured live 2026-11-09: walls at 30/31/34 with ambient 34 read as
		-- a black void (only the lights and the ring showed); 46/48/54 under
		-- ambient 58 and a wash down the back wall reads as a dark room.
		-- Neon glows by its colour: the UI's sodium (255/186/92) rendered as
		-- a hard yellow ring, 214/118/36 at 20% transparency as amber.
		colors = {
			floor = Color3.fromRGB(28, 29, 32),
			wall = Color3.fromRGB(46, 48, 54),
			wallPanel = Color3.fromRGB(56, 58, 64),
			ceiling = Color3.fromRGB(16, 16, 18),
			led = Color3.fromRGB(196, 202, 214),
			softbox = Color3.fromRGB(206, 212, 224),
			ring = Color3.fromRGB(214, 118, 36),
			plate = Color3.fromRGB(40, 42, 46),
			glass = Color3.fromRGB(20, 22, 26),
			trim = Color3.fromRGB(70, 72, 78),
		},
		floorReflectView = 0.09,
		floorReflect = 0.02,
		lights = {
			-- The honeycomb's light: a broad soft panel straight down.
			{ type = "SurfaceLight", positionM = Vector3.new(0, 5.4, 0.4), aimM = Vector3.new(0, 0, 0.4), brightness = 1.6, rangeM = 14, angleDeg = 110, color = COOL, sizeM = 4 },
			-- Two side strips at shoulder height, either side: the long
			-- highlight down the doors that shows a car's lines.
			{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 1.6, 0.2), brightness = 0.9, rangeM = 9, angleDeg = 70, color = COOL, sizeM = 2 },
			{ type = "SurfaceLight", positionM = Vector3.new(5.6, 1.6, 0.2), brightness = 0.9, rangeM = 9, angleDeg = 70, color = COOL, sizeM = 2 },
			-- The key, on the camera's side, high: shape and the paint's sheen.
			-- 0.7, from 1: a factory white car blew out to flat white.
			{ type = "SpotLight", positionM = Vector3.new(-3.2, 4.2, 5.2), brightness = 0.7, rangeM = 16, angleDeg = 60, color = NEUTRAL },
			-- A rim from behind and above: the roofline off the dark wall.
			{ type = "SpotLight", positionM = Vector3.new(1.4, 4.6, -5.2), brightness = 1.6, rangeM = 13, angleDeg = 55, color = COOL },
			-- A wash down the back wall from where it meets the ceiling, so
			-- the wall behind the car reads (bright at the top, falling off).
			{ type = "SurfaceLight", positionM = Vector3.new(-0.5, 5.8, -5.3), aimM = Vector3.new(-0.5, 0, -5.9), brightness = 1.2, rangeM = 9, angleDeg = 80, color = COOL, sizeM = 4 },
			-- Low and warm off the amber ring: sills, wheels, tyres.
			{ type = "PointLight", positionM = Vector3.new(0, 0.3, 3.2), brightness = 0.35, rangeM = 5, angleDeg = 0, color = WARM },
		},
		env = {
			sky = "dark",
			ambient = Color3.fromRGB(58, 60, 68),
			bloom = { intensity = 0.7, size = 22, threshold = 1.15 },
			grade = { brightness = 0.02, contrast = 0.12, saturation = 0.08, tint = Color3.fromRGB(250, 252, 255) },
			dof = { farIntensity = 0.18, inFocusRadiusM = 5 },
		},
	},
	-- A white photo studio: a curved white backdrop (cyclorama) that has no
	-- corner, a pale floor, one big overhead light box. Bright and even; dark
	-- paints and tints read best here.
	gallery = {
		name = "Gallery",
		blurb = "White cyclorama, overhead light box",
		kind = "gallery",
		colors = {
			floor = Color3.fromRGB(196, 196, 194),
			wall = Color3.fromRGB(226, 226, 224),
			ceiling = Color3.fromRGB(214, 214, 212),
			led = Color3.fromRGB(246, 248, 252),
			ring = Color3.fromRGB(240, 242, 246),
			plate = Color3.fromRGB(150, 152, 156),
			trim = Color3.fromRGB(180, 180, 178),
		},
		floorReflectView = 0.06,
		floorReflect = 0,
		lights = {
			{ type = "SurfaceLight", positionM = Vector3.new(0, 5.7, 0.4), aimM = Vector3.new(0, 0, 0.4), brightness = 1.3, rangeM = 14, angleDeg = 120, color = NEUTRAL, sizeM = 5 },
			{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 2.2, 1.5), brightness = 0.6, rangeM = 10, angleDeg = 90, color = NEUTRAL, sizeM = 3 },
			{ type = "SurfaceLight", positionM = Vector3.new(5.6, 2.2, 1.5), brightness = 0.6, rangeM = 10, angleDeg = 90, color = NEUTRAL, sizeM = 3 },
			{ type = "SpotLight", positionM = Vector3.new(-3.2, 4.2, 5.2), brightness = 0.7, rangeM = 16, angleDeg = 70, color = NEUTRAL },
			{ type = "PointLight", positionM = Vector3.new(0, 0.3, 3.2), brightness = 0.3, rangeM = 5, angleDeg = 0, color = NEUTRAL },
		},
		env = {
			sky = "light",
			ambient = Color3.fromRGB(120, 120, 124),
			bloom = { intensity = 0.5, size = 20, threshold = 1.3 },
			grade = { brightness = 0.02, contrast = 0.06, saturation = 0.04, tint = Color3.fromRGB(255, 255, 255) },
			dof = { farIntensity = 0.12, inFocusRadiusM = 6 },
		},
	},
	-- The workshop as built (the shell, the lift bay, the tools), with the
	-- view's lighting brought up to the others: the dark studio sky for the
	-- paint, the amber ring, a warmer three-point rig.
	workshop = {
		name = "Workshop",
		blurb = "The working garage, relit",
		kind = "workshop",
		colors = {
			ring = Color3.fromRGB(214, 118, 36), -- Studio's amber (the UI's sodium read hard yellow as Neon)
			plate = Color3.fromRGB(60, 62, 66),
		},
		floorReflectView = 0.05,
		floorReflect = 0,
		lights = {
			{ type = "SurfaceLight", positionM = Vector3.new(0, 4.6, 0.3), aimM = Vector3.new(0, 0, 0.3), brightness = 1.4, rangeM = 12, angleDeg = 120, color = NEUTRAL, sizeM = 3 },
			{ type = "SpotLight", positionM = Vector3.new(-3.2, 4.2, 5.2), brightness = 1, rangeM = 16, angleDeg = 60, color = WARM },
			{ type = "SpotLight", positionM = Vector3.new(1.6, 3.8, -4.2), brightness = 1.5, rangeM = 12, angleDeg = 60, color = WARM },
			{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 1.6, 0.2), brightness = 0.6, rangeM = 9, angleDeg = 70, color = NEUTRAL, sizeM = 2 },
			{ type = "PointLight", positionM = Vector3.new(0, 0.35, 2.9), brightness = 0.4, rangeM = 5, angleDeg = 0, color = WARM },
		},
		env = {
			sky = "dark",
			ambient = Color3.fromRGB(70, 66, 62),
			bloom = { intensity = 0.8, size = 24, threshold = 1.1 },
			grade = { brightness = 0, contrast = 0.08, saturation = 0.06, tint = Color3.fromRGB(255, 250, 244) },
			dof = { farIntensity = 0.15, inFocusRadiusM = 5 },
		},
	},
} :: { [string]: Theme }

-- TUNGSTEN, the main look: Tungsten Low's room, brighter. The owner,
-- 2026-11-09, on Tungsten Low: "ok this one looks good ... but the lighting
-- could use some work, too dark i think" (the camera side of a white Kamri
-- read muddy beige, the room black past the pools). Measured live on the
-- turntable (Kamri in factory white and Beacon Red, the paint framing):
--   ambient 66/54/44 -> 84/74/64: the brick, sign, bench and floor read.
--     At 104/92/80 (Tungsten Bright) the room reads fully, but every face
--     of the car gets the same light and a red flank went flat.
--   pendants 1.6 -> 2.0: a brighter pool on the roof and the turntable.
--   a neutral shop light over the camera's side (new), 0.6: the flank
--     reads white, not beige. At 1.0 with the panel at 1.0 a white flank
--     burned and red went flat; at 0.45 it barely lifted the flank.
--   grade: brightness -0.02 -> 0, saturation 0.06 -> -0.06, contrast
--     0.1 -> 0.12, tint less orange: red reads red, not neon, under the
--     warm bulbs.
-- Knobs: env.ambient (the room), the shop light's brightness (the car).
local function brighter(name: string, blurb: string, o: { ambient: Color3, shop: number, panel: number, grade: { brightness: number, contrast: number, saturation: number, tint: Color3 } }): Theme
	local low = GarageThemes.themes.tungstenLow
	local t = table.clone(low)
	t.name = name
	t.blurb = blurb
	-- 2.0: 2.2 burned a white car's roof with the room dark (Tungsten Low);
	-- 2.0 keeps a pool on the roof without burning it.
	t.pendants = {
		{ positionM = Vector3.new(-1.7, 3.5, 0.2), brightness = 2.0, rangeM = 9, angleDeg = 75 },
		{ positionM = Vector3.new(0, 3.5, 0.2), brightness = 2.0, rangeM = 9, angleDeg = 75 },
		{ positionM = Vector3.new(1.7, 3.5, 0.2), brightness = 2.0, rangeM = 9, angleDeg = 75 },
	}
	-- Hung between the car and the full framing's eye (about -4.1, 1.5, 7.0),
	-- aimed down at the car's flank; neutral, so the paint's own colour
	-- reads under the warm bulbs.
	t.shopLights = {
		{ positionM = Vector3.new(-1, 4.6, 4.6), aimM = Vector3.new(0, 0.5, 0), lengthM = 1.4, brightness = o.shop, rangeM = 9, angleDeg = 70, color = Color3.fromRGB(255, 242, 226) },
	}
	t.lights = {
		-- The warm panel along the camera side, a little less orange than
		-- Tungsten Low's.
		{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 1.4, 1.2), brightness = o.panel, rangeM = 9, angleDeg = 80, color = Color3.fromRGB(255, 230, 200), sizeM = 2 },
		low.lights[2], -- dusk through the door
		low.lights[3], -- the lift car's pool
		low.lights[4], -- low off the floor
	}
	t.env = {
		sky = "dark",
		ambient = o.ambient,
		bloom = low.env.bloom,
		grade = o.grade,
		dof = low.env.dof,
	}
	return t
end

GarageThemes.themes.tungsten = brighter("Tungsten", "Warm pendant lamps and a shop light, a lived-in workshop", {
	ambient = Color3.fromRGB(84, 74, 64),
	shop = 0.6,
	panel = 0.45,
	grade = { brightness = 0, contrast = 0.12, saturation = -0.06, tint = Color3.fromRGB(255, 244, 230) },
})
-- Tungsten Bright: the first brighter pass, kept as the other side of the
-- feel call. The whole room lit; the car flatter.
GarageThemes.themes.tungstenBright = brighter("Tungsten Bright", "Tungsten with the room fully lit", {
	ambient = Color3.fromRGB(104, 92, 80),
	shop = 1.0,
	panel = 1.0,
	grade = { brightness = 0.03, contrast = 0.1, saturation = 0.06, tint = Color3.fromRGB(255, 244, 230) },
})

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
	local s = GarageThemes.themes.sundown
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
local SIDE_HIGH = { toM = Vector3.new(0.569, 0.788, -0.235), clockTime = 13.11, latitude = -11.2 } -- 52 up, from the right and a little behind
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

-- NIGHT SHIFT: the same bay late, the room dark and warm, one bank of
-- battens on at the car's right throwing a cool light across its roof and
-- side, the shop's sign lit on the back wall.
GarageThemes.themes.nightShift = indoor("Night Shift", "The bay late at night: one bank of lights on, the sign lit", {
	colors = {
		brick = Color3.fromRGB(116, 84, 68),
		floor = Color3.fromRGB(100, 96, 92),
		tube = Color3.fromRGB(226, 236, 255),
	},
	battens = {
		{ positionM = Vector3.new(3.6, 5.2, -0.6), lengthM = 3.2 },
		{ positionM = Vector3.new(4.6, 5.2, -0.6), lengthM = 3.2 },
	},
	signs = {
		-- Over the bench, clear of the columns; at 2 x 1 m behind the car
		-- it was too small to read (seen 2026-12-06).
		{ text = "HAJWALA", arabic = "هجولة", positionM = Vector3.new(-3.4, 3.0, -5.93), sizeM = Vector2.new(2.6, 1.3), neon = true, color = Color3.fromRGB(255, 140, 64) },
	},
	pendants = {
		{ positionM = Vector3.new(-3.9, 4.5, -3.6), brightness = 1.4, rangeM = 8, angleDeg = 70 },
		{ positionM = Vector3.new(0.6, 4.5, -4.2), brightness = 0, rangeM = 8, angleDeg = 70 },
		{ positionM = Vector3.new(4.4, 4.5, -3.4), brightness = 1.4, rangeM = 8, angleDeg = 70 },
	},
	floorReflectView = 0.12,
	lights = { FILL },
	env = {
		sky = "dark",
		ambient = Color3.fromRGB(42, 38, 38),
		outdoorAmbient = Color3.fromRGB(42, 38, 38),
		bloom = { intensity = 0.9, size = 24, threshold = 1.1 },
		grade = { brightness = 0, contrast = 0.18, saturation = -0.06, tint = Color3.fromRGB(255, 238, 224) },
		dof = { farIntensity = 0.2, inFocusRadiusM = 5 },
		atmosphere = { density = 0, haze = 0 },
		sun = { toM = SIDE_HIGH.toM, clockTime = SIDE_HIGH.clockTime, latitude = SIDE_HIGH.latitude, brightness = 1.5, color = Color3.fromRGB(236, 240, 255), exposure = -0.2 },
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

-- DETAIL BAY'S ROOMS (2026-12-06). The owner, of the three indoor looks:
-- "room 3s lighting is the best just need some more variants of the actual
-- room setting etc". Each is Detail Bay to the light (its sun, sky, washes,
-- fill, grading and honeycomb, untouched) in another room: its walls, floor
-- and dressing.
type RoomLook = {
	colors: { [string]: Color3 }?,
	wallMaterial: Enum.Material?,
	floorMaterial: Enum.Material?,
	floorReflectView: number?,
	dressing: string?,
	cove: Color3?,
}
local function detailRoom(name: string, blurb: string, o: RoomLook): Theme
	local base = GarageThemes.themes.detailBay
	local t = table.clone(base)
	local colors = table.clone(base.colors)
	local over: { [string]: Color3 } = o.colors or {}
	for k, v in over do
		colors[k] = v
	end
	t.name = name
	t.blurb = blurb
	t.colors = colors
	t.wallMaterial = o.wallMaterial or base.wallMaterial
	t.floorMaterial = o.floorMaterial or base.floorMaterial
	t.floorReflectView = o.floorReflectView or base.floorReflectView
	t.dressing = o.dressing
	t.cove = o.cove
	return t
end

-- CARBON: the same workshop in charcoal and black, an orange line of light
-- where the walls meet the floor.
GarageThemes.themes.carbonBay = detailRoom("Carbon", "Detail Bay's light in a charcoal workshop", {
	colors = {
		brick = Color3.fromRGB(52, 52, 56),
		floor = Color3.fromRGB(44, 45, 48),
		ceiling = Color3.fromRGB(34, 34, 37),
		steel = Color3.fromRGB(64, 64, 68),
		shutter = Color3.fromRGB(58, 58, 62),
		chestRed = Color3.fromRGB(32, 32, 36),
		wood = Color3.fromRGB(46, 40, 36),
	},
	-- The light studio sky in a dark room: at Detail Bay's 0.16 the floor
	-- read pale grey under black walls (seen 2026-12-06).
	floorReflectView = 0.05,
	cove = Color3.fromRGB(255, 122, 61),
})

-- VILLA: a Riyadh villa's garage: limestone, a marble floor, a mashrabiya
-- lit from behind, gold trim, a console with lanterns under a brass
-- plaque, palms in pots.
GarageThemes.themes.villaBay = detailRoom("Villa", "Detail Bay's light in a Riyadh villa's garage", {
	colors = {
		brick = Color3.fromRGB(222, 204, 176),
		-- Warm polished stone: at 206,194,176 the floor came out near white
		-- under the light from above (seen 2026-12-06).
		floor = Color3.fromRGB(150, 136, 118),
		ceiling = Color3.fromRGB(214, 200, 178),
		steel = Color3.fromRGB(196, 178, 150),
		shutter = Color3.fromRGB(150, 122, 92),
		wood = Color3.fromRGB(96, 64, 40),
		glow = Color3.fromRGB(255, 190, 120),
		screenShade = Color3.fromRGB(60, 40, 26),
		gold = Color3.fromRGB(200, 160, 92),
		plaque = Color3.fromRGB(46, 34, 26),
		pot = Color3.fromRGB(176, 150, 118),
		trunk = Color3.fromRGB(110, 84, 58),
		leaf = Color3.fromRGB(72, 108, 60),
	},
	-- Smooth plaster and polished stone: Limestone and Marble's textures
	-- read rough and icy on the phone (seen 2026-12-06).
	wallMaterial = Enum.Material.Plaster,
	floorMaterial = Enum.Material.SmoothPlastic,
	floorReflectView = 0.12,
	dressing = "villa",
	cove = Color3.fromRGB(255, 196, 128),
})

-- PIT LANE: a race team's bay: grey walls with an orange stripe, a rack
-- of tyres, an orange roll cab, yellow lines on the floor, the team's
-- board.
GarageThemes.themes.pitBay = detailRoom("Pit Lane", "Detail Bay's light in a race team's bay", {
	colors = {
		brick = Color3.fromRGB(190, 192, 196),
		floor = Color3.fromRGB(88, 90, 94),
		ceiling = Color3.fromRGB(176, 178, 182),
		steel = Color3.fromRGB(70, 72, 76),
		shutter = Color3.fromRGB(150, 152, 156),
		stripe = Color3.fromRGB(255, 122, 61),
		stripe2 = Color3.fromRGB(36, 27, 48),
		chestOrange = Color3.fromRGB(232, 104, 44),
		line = Color3.fromRGB(232, 184, 40),
		board = Color3.fromRGB(36, 27, 48),
		boardText = Color3.fromRGB(255, 244, 232),
	},
	dressing = "pit",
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
	lift = Color3.fromRGB(28, 74, 150),
	caution = Color3.fromRGB(232, 184, 40),
	compressor = Color3.fromRGB(176, 40, 30),
	hose = Color3.fromRGB(220, 170, 30),
	stain = Color3.fromRGB(20, 18, 16),
	machine = Color3.fromRGB(176, 36, 30),
	engine = Color3.fromRGB(90, 92, 96),
	rimSilver = Color3.fromRGB(196, 198, 204),
	rimBlack = Color3.fromRGB(36, 36, 40),
	rimBronze = Color3.fromRGB(150, 110, 60),
	rimCap = Color3.fromRGB(120, 122, 128),
	hoist = Color3.fromRGB(176, 40, 30),
	signText = Color3.fromRGB(255, 244, 232),
	signBack = Color3.fromRGB(36, 27, 48),
	neon = Color3.fromRGB(255, 122, 61),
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

-- SERVICE BAY (Bay Lights' light): a working repair shop. The lift behind
-- the car, the tool wall and the bench, the roll cab, the compressor,
-- stained concrete.
GarageThemes.themes.serviceBay = shop("bayLights", "Service Bay", "A working repair shop: the lift, the tool wall, the bench", {
	colors = { floor = Color3.fromRGB(118, 114, 108) },
	dressing = "service",
})

-- TUNING SHOP (Detail Bay's light): a performance shop. A wall of rims, an
-- engine on a stand, the tyre changer, two roll cabs, the lit sign.
GarageThemes.themes.tuningShop = shop("detailBay", "Tuning Shop", "A performance shop: the rim wall, an engine on a stand, the tyre machine", {
	dressing = "tuning",
})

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

-- Sundown first (the main look, 2026-11-12), then the cozy looks (the
-- owner's direction of 2026-11-09, Tungsten the main one until Sundown);
-- the first cut's three after them, kept to compare.
-- Bay Lights is the main look since 2026-12-06 (the owner: "make it
-- indoor"); Sundown stays, last on the ROOM chip.
-- Detail Bay since the owner's pick of its light, the same day; its rooms
-- first on the ROOM chip.
GarageThemes.MAIN = "detailBay"
GarageThemes.order = { "detailBay", "bayLights", "serviceBay", "tuningShop", "oldGarage", "carbonBay", "villaBay", "pitBay", "nightShift", "sundown", "tungsten", "tungstenBright", "tungstenLow", "afterHours", "goldenBay", "studio", "gallery", "workshop" }
-- The ones the garage's ROOM chip walks on a phone (the owner, 2026-12-06:
-- "make it indoor and make maybe a couple variations"); T in Studio walks
-- every look.
-- Since the owner's "5 or 1" (2026-12-06): Detail Bay and Bay Lights, then
-- the working garages, then the rest.
GarageThemes.walk = { "detailBay", "bayLights", "serviceBay", "tuningShop", "oldGarage", "carbonBay", "villaBay", "pitBay", "nightShift", "sundown" }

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
