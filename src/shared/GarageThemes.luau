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
	-- Lighting's EnvironmentDiffuseScale and EnvironmentSpecularScale while
	-- the view is open (put back after): how much of the sky the car takes.
	-- At the world's 1 and 1 the studio sky's blue made the VIP's royal black
	-- navy (2026-12-22). nil keeps the world's.
	reflect: { diffuse: number, specular: number }?,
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

-- One window cut through one wall of a showroom (`showBay.window`): its
-- frame real parts, the outside a drawn sky, sand and far skyline behind it.
export type RoomWindow = {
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
	sky: { top: Color3, horizon: Color3, mid: Color3? }, -- `mid`: a third stop halfway down
	horizonM: number,
	ground: { far: Color3, near: Color3 },
	skyline: Color3,
	spill: Color3,
	-- A low sun in the outside: `x` across the card (0 to 1), sitting on the
	-- horizon, `size` its diameter as a share of the card's width.
	sunDisc: { x: number, size: number, color: Color3 }?,
	-- Dune ridges on the horizon, far to near; palm silhouettes before them.
	dunes: { Color3 }?,
	palms: Color3?,
	-- The low sun's path across the floor from the glass, in this colour.
	streak: Color3?,
	-- Sheer drapes either side of the glass (0.55 m each) on a brass rod.
	drapes: Color3?,
	-- A photograph for the outside in place of the drawn one (the owner,
	-- 2026-12-10: "really improve the backdrop in the windows big time"):
	-- `image`, its pixel `size`, where its horizon (`horizon`) and sun
	-- (`sunX`) fall as shares of it. It is scaled to cover the card with its
	-- horizon on `horizonM` and its sun over `sunDisc.x` where it can.
	photo: { image: string, size: Vector2, horizon: number, sunX: number }?,
}

-- The dealership's showrooms (`showBay`, 2026-12-10, client
-- Garage/GarageBay): real materials and lights, panelled walls over a
-- wainscot with a lit rail, clad columns, a beamed or coffered roof with cove
-- light, one window on a drawn outside, a walnut slat wall, and props built
-- of parts. Walls are "back", "left", "side"; `atM` along a wall from its
-- left end as seen from the room. Prop kinds: "lounge", "tv", "plinth",
-- "planter", "desk", "niche", "lamp".
export type BayProp = { kind: string, wall: string, atM: number, lengthM: number?, color: Color3? }
export type BayRoom = {
	ceilingM: number,
	-- Tile joints every `tileM` in `seam` (`seamMaterial`: Metal for a
	-- brass inlay).
	floor: { color: Color3, material: Enum.Material, reflectance: number, tileM: number?, seam: Color3?, seamMaterial: Enum.Material? },
	wall: { color: Color3, material: Enum.Material, panelW: number, panelH: number, reveal: Color3 },
	wainscot: { heightM: number, color: Color3, material: Enum.Material, seamM: number, rail: Color3, led: Color3? },
	-- Clad columns; `sconce`: a brass wall light on each, its shade lit.
	columns: { everyM: number, color: Color3, material: Enum.Material, sconce: Color3? },
	-- Beams between the light rows (`coffered`: between the columns too), in
	-- `beamMaterial` (Metal when not given), and `cove`: a light line along
	-- each side of every beam where it meets the ceiling; `trim`: a brass
	-- strip along every beam's underside.
	ceiling: { color: Color3, coffered: boolean, beam: Color3, beamMaterial: Enum.Material?, cove: Color3?, trim: Color3? },
	lights: { rowsZ: { number }, colsX: { number }, panel: Vector2, color: Color3, brightness: number, range: number },
	washers: { everyM: number, color: Color3, brightness: number, can: Color3 },
	accent: Color3,
	window: RoomWindow?,
	-- Walnut slats behind the car on the back wall, standing on the floor,
	-- `led` along their head and foot.
	slatWall: { widthM: number, heightM: number, wood: Color3, led: Color3 }?,
	-- The turntable as a platform (2026-12-10, the owner: "the platform if
	-- anything u need to make look better"): the spinning plate in `plate`
	-- polished stone (`reflectance`), the shell's rim round it in `rim`
	-- (brass), a thin light line in the seam between them in `seam`, and a
	-- border of `apron.color` stone `apron.widthM` wide on the floor round
	-- the rim. The gold line on the plate is `inlay`.
	platform: { plate: Color3, reflectance: number, rim: Color3, seam: Color3?, apron: { widthM: number, color: Color3 }? }?,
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

-- A pack's own place out of doors (client Garage/GarageStage; kind "stage").
--   floor     the ground's round; `transparency` over 0 shows the backdrop
--             upside down in it, as dark as `mirror` (0: no mirror)
--   backdrop  the painting's two halves, how far off it stands and how much
--             of the round it fills; `horizon` how far down it its horizon is,
--             and `levelM` how high over the ground that stands; `sky` the
--             colour of its top, carried on over it
--   letters   the pack's name behind the car: `heightM` a capital, `wideM`
--             room for the word, `sinkM` into the ground, `sideM` off the
--             middle, `depthM` deep in `layers` sheets
export type Stage = {
	floor: { radiusM: number, color: Color3, material: Enum.Material, transparency: number, reflectance: number },
	mirror: number,
	parapet: { heightM: number, depthM: number, color: Color3 }?,
	-- `tiles`: the painting's band that stands on the ground, four uploads
	-- side by side across `spanDeg`; `skyImage` the plain sky over it,
	-- `skyM` tall, and `sky` its top's colour, on up.
	backdrop: {
		tiles: { string },
		skyImage: string,
		skyM: number,
		distanceM: number,
		spanDeg: number,
		sky: Color3,
		brightness: number,
	},
	-- The name: `face` its picture, `shape` the plain letters for the
	-- sheets behind it, `aspect` their width of their height.
	letters: {
		face: string,
		shape: string,
		-- Over the picture's own colours.
		tint: Color3?,
		aspect: number,
		heightM: number,
		sinkM: number,
		sideM: number,
		behindM: number,
		depthM: number,
		layers: number,
		brightness: number,
		side: Color3,
	},
}

export type Theme = {
	name: string,
	blurb: string,
	kind: string, -- the builder: "sundown" (every look's room) | "showroom" (the dealership) | "stage" (a pack's)
	stage: Stage?,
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
	-- The dealership's showrooms (since 2026-12-10, client Garage/GarageBay).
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
	-- A thin line this wide round the turntable's plate, in `colors.ringLine`
	-- (majlisVivid's gold one).
	ringLineM: number?,
	-- The left wall lets this look's sun through (its doors are shut, and a
	-- low sun put the wall's shadow across the car).
	sunThroughWall: boolean?,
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

-- MAJLIS GARAGE, VIVID (2026-12-27, garage-feel-brief): the same room in the
-- light of the owner's web concept, to compare with it (T in Studio); MAIN
-- stays Majlis Garage until they choose. What the concept has and Majlis
-- Garage lacks is a warm lit side against a violet shaded one, so: the sun
-- low from the left in place of straight overhead, the room's own light
-- violet, warm lamps on a dark back wall, a darker warm floor, and a thin gold
-- line round a dark turntable. The brief's first numbers, then measured
-- against its picture (TUNING.md "Majlis Garage Vivid"): its sun, nearly
-- behind the eye, lit every side of a white car flat white, so this is the
-- other one it names, the dealership's. A shaded side too dark wants a higher
-- `ambient` (kept violet), not more lamps; a white car gone peach wants
-- `sun.color` toward 255,220,185 before less saturation.
do
	local violet = Color3.fromRGB(84, 74, 104)
	local t = shop("bayLights", "Majlis Garage Vivid", "The majlis in a low warm sun, violet in the shade", {
		colors = {
			lamp = Color3.fromRGB(255, 185, 110),
			brick = Color3.fromRGB(72, 53, 44),
			floor = Color3.fromRGB(102, 89, 84),
			plate = Color3.fromRGB(49, 39, 44),
			ring = Color3.fromRGB(49, 39, 44),
			ringLine = Color3.fromRGB(232, 184, 109),
		},
		dressing = "majlis",
		ambient = violet,
	})
	t.ringLineM = 0.04
	-- (The brief's contrast, 0.16 on top of the world's own 0.07, took the
	-- shaded side of a black or navy car to nothing: 0,0,1 and 0,1,21.)
	t.env.grade = { brightness = 0.02, contrast = 0, saturation = 0.04, tint = Color3.fromRGB(255, 252, 250) }
	-- (How much of the sky the paint takes: at the world's 1 the shaded side
	-- was as pale as the lit one.)
	t.env.reflect = { diffuse = 0.4, specular = 1 }
	t.sunThroughWall = true
	t.env.sun = { toM = Vector3.new(-0.647, 0.588, 0.485), clockTime = 9.388, latitude = 64.15, brightness = 1.7, color = Color3.fromRGB(255, 205, 155), exposure = -0.1 }
	local lamps = {}
	for _, pd in t.pendants or ({} :: { Pendant }) do
		local p = table.clone(pd)
		p.brightness = 1.1
		table.insert(lamps, p)
	end
	t.pendants = lamps
	GarageThemes.themes.majlisVivid = t
end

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

-- THE SHOWROOMS (2026-12-10). The owner walked round four's twelve rooms and
-- picked the daylight showroom; of round five's three made in its direction
-- (Showroom, Atrium, Golden Hour): "room 3 lighting and color room 2
-- layout/setting. also remove the ring around the revolving plate on the
-- ground", then "also make a version of 3 that is way way way more
-- polished". So two rooms on the chip (client Garage/GarageBay), the rest
-- removed:
--   Golden Atrium  the Atrium's layout (5.7 m, tall glass on the left wall,
--                  a walnut slat wall behind the car, the lounge on the side
--                  wall) in Golden Hour's sundown colour and light
--   Golden Hour    Golden Hour polished: sheer drapes either side of the
--                  glass on a brass rod, a three-tone sunset over dunes,
--                  palms and a far skyline, the low sun's path across the
--                  floor, brass inlaid floor joints, brass trim under the
--                  coffers, brass sconces on the walnut columns, floor lamps
--                  by the lounge
-- The car is lit as before: the sun from nearly overhead as the ceiling's
-- light, the light studio sky's softboxes in the paint; no depth of field.
do
	local r = GarageThemes.room
	local mid = -r.leftX -- along the back wall: behind the turntable
	local leftLen = r.frontZ - r.backZ -- 15.32 m
	local backLen = r.splitX + 0.27 - r.leftX -- 12.93 m
	local function room(name: string, blurb: string, bay: BayRoom, look: { floor: Color3, ring: Color3, gold: Color3, sun: Color3, ambient: Color3, sunBright: number }): Theme
		return {
			name = name,
			blurb = blurb,
			kind = "showroom",
			indoor = true,
			yawDeg = GarageThemes.themes.sunShowroom.yawDeg,
			showBay = bay,
			colors = {
				floor = look.floor,
				wall = bay.wall.color,
				ceiling = bay.ceiling.color,
				ring = look.ring,
				gold = look.gold,
				plate = Color3.fromRGB(36, 36, 38),
				foot = Color3.fromRGB(18, 18, 19),
			},
			pendants = {},
			bakedGlowView = 0,
			floorReflectView = 0,
			floorReflect = 0,
			lights = { FILL },
			env = {
				sky = "light",
				ambient = look.ambient,
				outdoorAmbient = look.ambient,
				-- Gentle: the neon glows without breaking into blocks at a
				-- phone's quality.
				bloom = { intensity = 0.2, size = 16, threshold = 2 },
				grade = { brightness = 0, contrast = 0.1, saturation = 0.02, tint = Color3.fromRGB(255, 255, 255) },
				atmosphere = { density = 0, haze = 0 },
				sun = { toM = ZENITH.toM, clockTime = ZENITH.clockTime, latitude = ZENITH.latitude, brightness = look.sunBright, color = look.sun, exposure = -0.25 },
				shadowSoftness = 0.6,
			},
		}
	end
	local inlay = { inM = 0.16, lineM = 0.035 }
	local walnut = Color3.fromRGB(116, 76, 48)
	local darkWalnut = Color3.fromRGB(70, 46, 30)
	local brass = Color3.fromRGB(206, 164, 92)
	local amber = Color3.fromRGB(255, 180, 104)
	local potDark = Color3.fromRGB(26, 24, 24)
	-- Golden Hour's sundown, shared by both rooms.
	local sundown = {
		sky = { top = Color3.fromRGB(64, 56, 112), horizon = Color3.fromRGB(255, 156, 76) },
		horizonM = 1.5,
		ground = { far = Color3.fromRGB(206, 128, 76), near = Color3.fromRGB(140, 84, 52) },
		skyline = Color3.fromRGB(110, 62, 56),
		spill = Color3.fromRGB(255, 168, 96),
		sunDisc = { x = 0.64, size = 0.08, color = Color3.fromRGB(255, 226, 170) },
	}
	local look = { floor = Color3.fromRGB(46, 40, 38), ring = Color3.fromRGB(96, 80, 64), gold = brass, sun = Color3.fromRGB(255, 222, 184), ambient = Color3.fromRGB(96, 82, 72), sunBright = 1.2 }

	-- GOLDEN ATRIUM: the Atrium's layout in Golden Hour's colour and light.
	local atriumBay: BayRoom = {
		ceilingM = 5.7,
		floor = { color = Color3.fromRGB(46, 40, 38), material = Enum.Material.Marble, reflectance = 0.16, tileM = 1.8, seam = Color3.fromRGB(66, 58, 54) },
		-- Plain plaster: panels wider than any wall draw no lines.
		wall = { color = Color3.fromRGB(176, 156, 136), material = Enum.Material.Plaster, panelW = 30, panelH = 30, reveal = Color3.fromRGB(128, 110, 94) },
		wainscot = { heightM = 1.0, color = darkWalnut, material = Enum.Material.Wood, seamM = 1.2, rail = brass, led = amber },
		columns = { everyM = 3.4, color = darkWalnut, material = Enum.Material.Wood },
		ceiling = { color = Color3.fromRGB(48, 40, 34), coffered = false, beam = darkWalnut, beamMaterial = Enum.Material.Wood, cove = amber },
		lights = { rowsZ = { -4.6, -1.6, 1.4, 4.4 }, colsX = { -3.0, 0, 3.0 }, panel = Vector2.new(1.8, 0.07), color = Color3.fromRGB(255, 214, 170), brightness = 0.8, range = 15 },
		washers = { everyM = 2.4, color = Color3.fromRGB(255, 190, 120), brightness = 2.0, can = Color3.fromRGB(40, 34, 30) },
		accent = brass,
		window = {
			wall = "left",
			centreM = leftLen - 3.3,
			widthM = 5.6,
			sillM = 0,
			headM = 5.0,
			panes = 4,
			transomM = 1.1,
			frame = Color3.fromRGB(22, 20, 20),
			jambM = 0.4,
			sky = sundown.sky,
			horizonM = sundown.horizonM,
			ground = sundown.ground,
			skyline = sundown.skyline,
			spill = sundown.spill,
			sunDisc = sundown.sunDisc,
		},
		slatWall = { widthM = 6.0, heightM = 4.2, wood = walnut, led = amber },
		props = {
			{ kind = "planter", wall = "back", atM = 0.4, lengthM = 0.8, color = potDark },
			{ kind = "plinth", wall = "back", atM = 1.7, lengthM = 0.8 },
			{ kind = "plinth", wall = "back", atM = 9.8, lengthM = 0.8 },
			{ kind = "planter", wall = "back", atM = backLen - 1.2, lengthM = 0.8, color = potDark },
			{ kind = "planter", wall = "left", atM = leftLen - 7.2, lengthM = 0.8, color = potDark },
			{ kind = "lounge", wall = "side", atM = 1.3, lengthM = 2.4, color = Color3.fromRGB(150, 88, 50) },
			{ kind = "niche", wall = "side", atM = 4.9, lengthM = 0.9 },
		},
		platform = {
			plate = Color3.fromRGB(28, 25, 24),
			reflectance = 0.28,
			rim = brass,
			seam = amber,
			apron = { widthM = 0.45, color = Color3.fromRGB(32, 28, 27) },
		},
		inlay = inlay,
	}
	-- (Its own room, `bayGoldenAtrium`, and Golden Hour's, `bayGolden`, were
	-- removed 2026-12-10 when the owner narrowed the chip to the views: "narrow
	-- it down to 3 adn 4". Their rooms stay here as the views' bases.)

	-- GOLDEN HOUR, polished.
	local goldenBay: BayRoom = {
		ceilingM = 5.4,
		-- Big dark stone, joints inlaid in brass, a deeper gloss.
		floor = { color = Color3.fromRGB(40, 35, 33), material = Enum.Material.Marble, reflectance = 0.2, tileM = 1.8, seam = brass, seamMaterial = Enum.Material.Metal },
		wall = { color = Color3.fromRGB(176, 156, 136), material = Enum.Material.Plaster, panelW = 2.4, panelH = 1.8, reveal = Color3.fromRGB(128, 110, 94) },
		wainscot = { heightM = 1.0, color = darkWalnut, material = Enum.Material.Wood, seamM = 1.2, rail = brass, led = amber },
		columns = { everyM = 3.6, color = darkWalnut, material = Enum.Material.Wood, sconce = Color3.fromRGB(255, 206, 150) },
		ceiling = { color = Color3.fromRGB(44, 37, 32), coffered = true, beam = Color3.fromRGB(58, 48, 40), cove = amber, trim = brass },
		lights = { rowsZ = { -3.6, 0, 3.6 }, colsX = { -3.6, -1.2, 1.2, 3.6 }, panel = Vector2.new(0.4, 0.4), color = Color3.fromRGB(255, 214, 170), brightness = 0.8, range = 14 },
		washers = { everyM = 2.2, color = Color3.fromRGB(255, 190, 120), brightness = 2.0, can = Color3.fromRGB(40, 34, 30) },
		accent = brass,
		window = {
			wall = "back",
			centreM = mid,
			widthM = 7.2,
			sillM = 0,
			headM = 4.6,
			panes = 5,
			transomM = 1.0,
			frame = Color3.fromRGB(46, 36, 26),
			jambM = 0.45,
			sky = { top = Color3.fromRGB(46, 44, 104), mid = Color3.fromRGB(196, 92, 104), horizon = Color3.fromRGB(255, 170, 84) },
			horizonM = 1.5,
			ground = { far = Color3.fromRGB(206, 128, 76), near = Color3.fromRGB(132, 78, 50) },
			skyline = Color3.fromRGB(104, 58, 60),
			spill = Color3.fromRGB(255, 168, 96),
			sunDisc = { x = 0.6, size = 0.07, color = Color3.fromRGB(255, 232, 180) },
			dunes = { Color3.fromRGB(176, 98, 70), Color3.fromRGB(122, 66, 50) },
			palms = Color3.fromRGB(46, 28, 30),
			streak = Color3.fromRGB(255, 196, 120),
			drapes = Color3.fromRGB(238, 224, 200),
		},
		props = {
			{ kind = "planter", wall = "back", atM = 0.1, lengthM = 0.8, color = potDark },
			{ kind = "plinth", wall = "back", atM = 1.0, lengthM = 0.8 },
			{ kind = "plinth", wall = "back", atM = 10.5, lengthM = 0.8 },
			{ kind = "planter", wall = "back", atM = backLen - 0.95, lengthM = 0.8, color = potDark },
			{ kind = "lamp", wall = "left", atM = leftLen - 6.25, lengthM = 0.5 },
			{ kind = "lounge", wall = "left", atM = leftLen - 4.6, lengthM = 2.4, color = Color3.fromRGB(150, 88, 50) },
			{ kind = "tv", wall = "left", atM = leftLen - 4.2, lengthM = 1.6 },
			{ kind = "lamp", wall = "left", atM = leftLen - 1.0, lengthM = 0.5 },
			{ kind = "desk", wall = "side", atM = 0.5, lengthM = 2.8, color = darkWalnut },
			{ kind = "niche", wall = "side", atM = 3.7, lengthM = 0.9 },
			{ kind = "niche", wall = "side", atM = 4.8, lengthM = 0.9 },
		},
		platform = {
			plate = Color3.fromRGB(28, 25, 24),
			reflectance = 0.28,
			rim = brass,
			seam = amber,
			apron = { widthM = 0.45, color = Color3.fromRGB(32, 28, 27) },
		},
		inlay = inlay,
	}

	-- THE VIEWS (2026-12-10, round seven): the same two rooms with a
	-- photograph of the desert at sundown in the glass. The owner: "really
	-- improve the backdrop in the windows big time. room 2s looks way better
	-- currently because of the sunset lighting", "dont delete the current
	-- variations ... but add the improved versions on top", and "floor and
	-- cieling use room 1s". Generated on RunComfy (nano-banana-2.1, 1K;
	-- tools/concepts/dealer_view_jobs.json, assets/generated/ui/dealer_room/
	-- view/): atrium_B (the highway to the city) and golden_A (palms either
	-- side of the sun) in use; atrium_A (83696883399363) and golden_B
	-- (98192551960380) uploaded and kept for a swap.
	local function withView(bay: BayRoom, photo: { image: string, size: Vector2, horizon: number, sunX: number }, streak: Color3?): BayRoom
		local b = table.clone(bay)
		local w = table.clone(assert(bay.window, "a view needs glass"))
		w.photo = photo
		w.streak = streak or w.streak
		b.window = w
		return b
	end
	-- ATRIUM VIEW: the Golden Atrium, the highway running to the city through
	-- its glass, and Golden Hour's sun path across the floor.
	GarageThemes.themes.bayAtriumView = room("Atrium View", "The dealership: the Golden Atrium, the desert highway at sundown in its glass", withView(atriumBay, {
		image = "rbxassetid://75680176852590",
		size = Vector2.new(1152, 928),
		horizon = 0.655,
		sunX = 0.69,
	}, Color3.fromRGB(255, 196, 120)), look)
	-- GOLDEN VIEW: Golden Hour with the Golden Atrium's floor and roof (its
	-- stone, beams, cove lines and slot lights, 5.7 m), palms either side of
	-- the sun in its glass.
	local goldenView = withView(goldenBay, {
		image = "rbxassetid://99504534892766",
		size = Vector2.new(1264, 848),
		horizon = 0.607,
		sunX = 0.71,
	})
	goldenView.ceilingM = atriumBay.ceilingM
	goldenView.floor = atriumBay.floor
	goldenView.ceiling = atriumBay.ceiling
	goldenView.lights = atriumBay.lights
	GarageThemes.themes.bayGoldenView = room("Golden View", "The dealership: Golden Hour, palms and the low sun in its glass", goldenView, look)
end

-- The packs' own places (the owner, 2026-12-22, of their showroom in the
-- dealership's rooms: "it needs to look very different to the dealership in
-- all ways"): VIP on a wet roof over the city at night, STARTER in the open
-- desert just after sundown, each as its poster paints it. The paintings are
-- tools/concepts/packs3_jobs.json's in the light of the round before
-- (packs4_cut.py "far"; the owner, the same day, of a brighter grade that
-- showed more of them: "for the lighting/backdrop i feel like it looked
-- better before"): the night is near black, the letters are the light.
do
	-- How far over the world they stand, metres (GarageView moves the view's
	-- frame up by it): clear of everything, and nothing of the world shows
	-- past the backdrop, which is all the eye can turn to.
	GarageThemes.STAGE_LIFT_M = 260
	local STAGE_YAW = -32
	local function place(name: string, blurb: string, stage: Stage, light: { sky: string, ambient: Color3, sun: Color3, bright: number, exposure: number, contrast: number, saturation: number, tint: Color3, lights: { Light }, reflect: { diffuse: number, specular: number }? }): Theme
		return {
			name = name,
			blurb = blurb,
			kind = "stage",
			yawDeg = STAGE_YAW,
			stage = stage,
			colors = {},
			pendants = {},
			bakedGlowView = 0,
			floorReflectView = 0,
			floorReflect = 0,
			lights = light.lights,
			env = {
				sky = light.sky,
				ambient = light.ambient,
				outdoorAmbient = light.ambient,
				bloom = { intensity = 0.3, size = 16, threshold = 2 },
				grade = { brightness = 0, contrast = light.contrast, saturation = light.saturation, tint = light.tint },
				atmosphere = { density = 0, haze = 0 },
				sun = { toM = ZENITH.toM, clockTime = ZENITH.clockTime, latitude = ZENITH.latitude, brightness = light.bright, color = light.sun, exposure = light.exposure },
				shadowSoftness = 0.8,
				reflect = light.reflect,
			},
		}
	end
	GarageThemes.themes.packVip = place("Rooftop", "The VIP pack: a wet roof over the city at night", {
		floor = { radiusM = 15, color = Color3.fromRGB(12, 13, 19), material = Enum.Material.SmoothPlastic, transparency = 0.32, reflectance = 0 },
		mirror = 0.75,
		parapet = { heightM = 0.55, depthM = 0.5, color = Color3.fromRGB(44, 44, 52) },
		backdrop = {
			tiles = { "rbxassetid://81158653268607", "rbxassetid://94880247462546", "rbxassetid://80490290548438", "rbxassetid://126629198154061" },
			skyImage = "rbxassetid://115943716267571",
			skyM = 3.23,
			distanceM = 26,
			spanDeg = 100,
			sky = Color3.fromRGB(14, 27, 48),
			-- (The painting whole, 1, was a bright evening.)
			brightness = 0.42,
		},
		letters = {
			face = "rbxassetid://110704870414375",
			shape = "rbxassetid://122728904879630",
			aspect = 1024 / 566,
			heightM = 4.1,
			sinkM = 0.1,
			sideM = 0,
			behindM = 5.2,
			depthM = 0.5,
			layers = 10,
			brightness = 1.05,
			tint = Color3.fromRGB(255, 230, 180),
			side = Color3.fromRGB(112, 74, 32),
		},
	}, { sky = "dark", ambient = Color3.fromRGB(60, 56, 60), reflect = { diffuse = 0.2, specular = 0.62 }, sun = Color3.fromRGB(232, 236, 255), bright = 1.3, exposure = 0.05, contrast = 0.06, saturation = 0.05, tint = Color3.fromRGB(250, 250, 255), lights = {
		-- A black car at night is only its edges: a soft panel on the eye's
		-- side, long enough to run down the flank, and the letters' gold on
		-- its roof and shoulders from behind.
		{ type = "SurfaceLight", positionM = Vector3.new(5.5, 3.2, 5.0), brightness = 0.7, rangeM = 14, angleDeg = 90, color = Color3.fromRGB(255, 244, 230), sizeM = 4 },
		{ type = "SurfaceLight", positionM = Vector3.new(-2.8, 3.0, -4.3), brightness = 1.5, rangeM = 11, angleDeg = 110, color = Color3.fromRGB(255, 196, 110), sizeM = 4 },
		-- And the city's (2027-01-01: its near side went into the black of the
		-- floor): amber low along the far edges and the roof they stand on, a
		-- little of the cold sky over the near one.
		{ type = "SurfaceLight", positionM = Vector3.new(-0.8, 1.7, -6.3), brightness = 1.4, rangeM = 15.4, angleDeg = 130, color = Color3.fromRGB(255, 176, 96), sizeM = 4 },
		{ type = "SurfaceLight", positionM = Vector3.new(-0.8, 3.4, 6.5), brightness = 0.55, rangeM = 15.4, angleDeg = 130, color = Color3.fromRGB(214, 222, 255), sizeM = 4 },
	} })
	GarageThemes.themes.packStarter = place("Dunes", "The Starter pack: the open desert just after sundown", {
		floor = { radiusM = 27, color = Color3.fromRGB(196, 146, 132), material = Enum.Material.Sand, transparency = 0, reflectance = 0 },
		mirror = 0,
		backdrop = {
			tiles = { "rbxassetid://72865064788601", "rbxassetid://138099832367040", "rbxassetid://129072556714853", "rbxassetid://72389277749380" },
			skyImage = "rbxassetid://90786478429777",
			skyM = 7.46,
			distanceM = 26,
			spanDeg = 100,
			sky = Color3.fromRGB(79, 76, 125),
			brightness = 1,
		},
		letters = {
			face = "rbxassetid://82907050048733",
			shape = "rbxassetid://116066192755627",
			aspect = 1024 / 216,
			heightM = 2.8,
			sinkM = 0.12,
			sideM = 0,
			behindM = 5.2,
			depthM = 0.45,
			layers = 10,
			brightness = 1,
			side = Color3.fromRGB(150, 98, 92),
		},
	}, { sky = "light", ambient = Color3.fromRGB(112, 88, 106), sun = Color3.fromRGB(255, 206, 178), bright = 1.7, exposure = -0.1, contrast = 0.08, saturation = 0.06, tint = Color3.fromRGB(255, 248, 244), lights = {
		FILL,
		-- The sunset behind the car, along its edges and the sand round it
		-- (2027-01-01: under an even light alone its paint was one flat grey).
		-- A very little: at 2 and 3 the car went pink.
		{ type = "SurfaceLight", positionM = Vector3.new(-5.4, 2.5, 0.1), brightness = 0.28, rangeM = 14, angleDeg = 120, color = Color3.fromRGB(255, 150, 92), sizeM = 4 },
		{ type = "SurfaceLight", positionM = Vector3.new(-0.9, 2, -5.7), brightness = 0.16, rangeM = 14, angleDeg = 120, color = Color3.fromRGB(255, 130, 110), sizeM = 4 },
	} })
end

GarageThemes.DEALER = "bayAtriumView"
-- The Atrium View is the dealership's room, the owner's pick of the two
-- (2026-12-10: "lock in ... room 1/2 although keep the other room stored in
-- case for the future"): the ROOM chip that walked them is gone, and the
-- Golden View is kept here, reached by the LocalPlayer attribute alone
-- (`DealerRoom = "bayGoldenView"` before the dealership opens; unset:
-- DEALER). DEALER_ROOMS: the rooms that attribute may name.
GarageThemes.DEALER_ATTRIBUTE = "DealerRoom"
GarageThemes.DEALER_ROOMS = { "bayAtriumView", "bayGoldenView" }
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
GarageThemes.order = { "majlisGarage", "majlisVivid", "oldGarage", "bodyShop", "collector" }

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
