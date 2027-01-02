--!strict
-- Every tunable for the night highway environment, in real units (metres,
-- degrees, seconds), grouped by system. Same style as CarConfig: change a
-- number here and restart the server. The world is built once at server
-- start and never rebuilt, so there is no live reload for this file.
--
-- Scale comes from CarConfig.units.metersPerStud so the world matches the
-- car. This module only reads that value; nothing here touches vehicle code.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarConfig = require(Shared.CarConfig)

-- ONE PALETTE FOR THE SAND. Every sand surface in the world -- the plane,
-- the terrain strip, the berm, the far dune field, the drifts, the median --
-- takes its colour from these three, so nothing can drift out of match
-- again. They are light because they multiply the sand colour map.
--
-- SAND is the ground tone. LIGHT is wind-blown and crest sand, which catches
-- more light. DARK is compacted, shadowed or gravel-mixed ground.
--
-- Burnt orange since 2026-12-25: the owner sent a photo of a white 4x4 on
-- orange dunes, "shouldnt it be more this color". Its lit sand is 177/110/57
-- (green 0.62 of red, blue 0.32); ours renders 146/91/45 at Sunset (0.62,
-- 0.30). The tint is this light because the colour map is a mid brown.
-- 236/160/96 came out as Mars. Earlier: 255/228/198 (pale packed sand),
-- 230/196/162 (rose gold), before the Saudi pass 198/172/132 (mustard).
local SAND = Color3.fromRGB(255, 200, 145)
local SAND_LIGHT = Color3.fromRGB(255, 209, 158)
-- Only on the Ground material (the median), which renders redder than the
-- sand picture; 230/176/126 made the median a red strip.
local SAND_DARK = Color3.fromRGB(236, 192, 146)
-- The far dunes, a step redder than the plain: the haze washes them out.
local DUNE_SAND = Color3.fromRGB(250, 176, 114)

-- A road is described either by an explicit waypoint list or by segment
-- descriptors that expand into one. Declared up front so a preset can mix
-- straights and curves in the same array under strict types.
export type Waypoint = { xM: number, zM: number, widthM: number, bankingDeg: number }
export type Segment = {
	kind: string, -- "straight" | "curve"
	widthM: number,
	lengthM: number?, -- straight
	radiusM: number?, -- curve
	sweepDeg: number?, -- curve
	direction: number?, -- curve: -1 turns left, 1 turns right
	bankingDeg: number?,
}
export type Preset = {
	bayLengthM: number,
	pad: { startM: number, lengthM: number, widthM: number }?,
	-- A straight run of old road behind the start line (Rural.luau). The start
	-- line stays at the origin; distances back there are negative.
	backM: number?,
	segments: { Segment }?,
	waypoints: { Waypoint }?,
}
-- One thing beside the old road, and one place where a few stand together
-- (WorldConfig.rural.places).
export type RuralThing = {
	kind: string, -- a builder in Rural.luau
	edge: number, -- metres from the road's edge to its middle
	v: number, -- metres along from the place, + toward the city
	turn: number?, -- degrees off facing the road
	tone: number?, -- house: which of the faded paints
	fallen: boolean?, -- mud: half of it is down
	upstairs: boolean?, -- blocks: a second floor was begun
}
export type RuralPlace = {
	backM: number,
	side: number,
	track: boolean?, -- wheel ruts lead in from the road
	things: { RuralThing },
}
-- One piece of the garage's workshop dressing (WorldConfig.garage.props).
export type GarageProp = {
	kind: string, -- a builder in Garage.luau
	u: number,
	v: number,
	yawDeg: number,
	y: number?, -- wall-hung things: height of the bottom edge
	widthM: number?,
	heightM: number?,
	load: string?, -- shelf: "tyres" | "boxes"
	count: number?, -- tyre stack height
}

-- One hand-placed tower of the skyline (cityscape.landmarks.towers).
export type SkylineTower = {
	kind: string, -- the builder in client Riyadh/Towers
	alongM: number,
	lateralM: number,
	heightM: number,
	widthM: number,
	depthM: number?,
	turnDeg: number?,
	ballM: number?, -- faisaliah
	twistDeg: number?, -- majdoul
	side: number?, -- olaya: which of the pair
	cut: number?, -- cut: the sliced roof's share of the height, + falling to the north
	rake: number?, -- cut: how far one side leans in, of the width
	tone: string?, -- cut: a palette colour for the glass
	led: string?, -- cut: a palette colour for a line of light along the roof
}

local config = {
	-- Which road layout to build. Presets live at the bottom of this file.
	preset = "testRoad",

	units = {
		metersPerStud = CarConfig.units.metersPerStud,
	},

	road = {
		-- Dual carriageway. A preset's widthM is the whole corridor, edge to
		-- edge; the median comes out of the middle and each carriageway gets
		-- half of what is left. 120 m total with a 26 m median gives two 47 m
		-- carriageways of four lanes, which is the "room to make a mistake"
		-- the map is for.
		-- Narrowed from 26 to 14, then to 8 on request: a strip with a lamp
		-- post down the middle and a palm either side of it, no more.
		medianWidthM = 8,
		medianColor = SAND_DARK,
		medianMaterial = Enum.Material.Ground,
		-- Flush since 2026-12-16 (was 0.04 below): coming back up off the
		-- median the wheels caught that 4 cm step. The median is the only
		-- collidable surface between the carriageways, and now it is level.
		medianDropM = 0,
		thicknessM = 1,
		-- Segment length the road is chopped into along a curve. Shorter is
		-- smoother and costs more parts. A straight run is emitted as one
		-- part regardless, up to the engine's 2048 stud axis limit.
		curveSegmentM = 18,
		-- Two segments whose headings differ by less than this count as one
		-- straight run and merge into a single part.
		straightThresholdDeg = 0.35,
		-- ...but a merged run is chopped at this length. Merging to the
		-- engine's 2048 stud limit looks like the obvious win and is not: a
		-- part belongs to the streaming region containing its CENTRE, so a
		-- 2048 stud slab is absent until you are nearly on top of it. At 80 m
		-- a 2 km barrier is still 25 parts instead of a thousand, and each
		-- one streams when you actually approach it.
		maxMergedRunM = 80,
		-- The Road model is Persistent, so its long thin strips need no
		-- streaming cap at all: 550 m is just under the engine's 2,048 studs.
		-- Only the asphalt slabs stay at 80 m, for the per-slab tone.
		longRunM = 550,
		-- Segments only overlap where the road actually turns. On a straight
		-- an overlap would put two coplanar top faces in the same place and
		-- z-fight; on a curve the faces meet at an angle and resolve cleanly,
		-- and the overlap is what closes the wedge gap on the outside edge.
		jointOverlapM = 1.2,
		-- Markings and shoulders sit this far above the asphalt. Enough to
		-- beat depth precision at 2 km, small enough that the suspension
		-- raycast never notices a step.
		-- Thinned 2026-12-16 (was 0.02 and 0.05, a 4.5 cm block whose side
		-- faces showed at a grazing view): paint tops out 2.7 cm up now.
		markingEpsilonM = 0.012,
		markingThicknessM = 0.03,
		dashLengthM = 7,
		dashGapM = 14, -- long gaps are what a real highway has; five lanes each way makes every dash count
		dashWidthM = 0.3,
		edgeLineWidthM = 0.25,
		-- Six per carriageway on request: 36 m each way in 6 m lanes (4.7 m,
		-- then 5.3 m; the owner, 2026-12-28: "make lanes wider by a bit on
		-- highway"). The preset width sets it.
		laneCount = 6, -- per carriageway
		shoulderWidthM = 3,
		-- Kerbs are a visual lip only. Nothing on the map collides except the
		-- ground, and a 12 cm collidable step at 200 km/h is a launch ramp.
		kerbWidthM = 0.4,
		kerbHeightM = 0.03, -- visual only (no collision); 0.07 until 2026-12-16, lowered so the wheels no longer sink into a lip when a car crosses it
		-- The transition pad's wings widen in over this length at each end
		-- (a flat triangle of asphalt) instead of starting with a square
		-- corner, and the outer shoulder and kerb follow the wing's edge
		-- rather than cutting across it.
		padTaperM = 60,
		-- Painted slot lines across the parking bay, one each side of every
		-- CarSpawner slot.
		baySlotLines = false, -- the meet (Meet.luau) paints proper stalls instead, 2026-12-16
		-- The asphalt colours tint the variant's colour map below, so they
		-- sit near white: the map carries the actual grey. A dark tint on it
		-- (these were 52, 50, 54) is the near-black road the owner asked to
		-- lose; the old map could not go grey even at a white tint. 182/186
		-- (was 206/210): the owner asked for the road slightly darker.
		-- 240/234/224 since 2026-12-25 (the Saudi pass; 220/215/207 for a few
		-- hours): the sun-bleached, dusty grey of a desert highway instead of
		-- a blue-black one. 182/182/186 is the darker road the owner had
		-- asked for before it.
		asphaltColor = Color3.fromRGB(240, 234, 224),
		padColor = Color3.fromRGB(240, 234, 224),
		-- Concrete is stock material, so these are the rendered colour.
		-- A paved shoulder outside the edge line, as Saudi highways have, since
		-- 2026-12-25 ("the road itself clean up the sides"): the same asphalt a
		-- touch dustier, with the sand on it painted by the clients
		-- (Shared.RoadWearConfig). Before it a flat brown strip of concrete,
		-- which read as a stripe between the road and the desert. It keeps
		-- concrete's friction, so running wide drives as it did.
		shoulderColor = Color3.fromRGB(236, 224, 208),
		-- The grey kerb line along the shoulder's far side: a stripe drawn in
		-- the sand, off the same day. The median keeps its kerbs.
		outerKerb = false,
		kerbColor = Color3.fromRGB(158, 156, 150),
		paintColor = Color3.fromRGB(232, 226, 205),
		-- The solid line along the median is yellow and the outer one white
		-- (2026-12-25). Set this to paintColor's value for all white.
		medianLineColor = Color3.fromRGB(226, 172, 52),
		bayColor = Color3.fromRGB(240, 234, 224), -- the pad's own (104, 104, 108 in concrete until 2026-12-26: a dark square on the lot)
		-- The asphalt itself: a MaterialVariant on Roblox's Asphalt, built
		-- from ambientCG Asphalt031 (CC0), a plain mid-grey road surface,
		-- colour and OpenGL normal uploaded as images. It replaced Road007,
		-- which is dark asphalt. Only the carriageways, pad and city streets
		-- are Asphalt; kerbs, shoulders, the bay and every marking are
		-- Concrete, so the paint stays crisp over a grainy surface. Same
		-- declare-in-the-place rule as the sand variant.
		asphalt = {
			enabled = true,
			colorMap = 129207220183204,
			normalMap = 79343445077860,
			studsPerTile = 26, -- about 7 m: grain without a visible repeat at speed
		},

		-- Surface wear. The road is the biggest thing on screen and a single
		-- flat colour is what makes it read as a prop. None of this is
		-- geometry the car can feel; it all sits at markingEpsilon or is a
		-- colour change on a slab that already exists.
		wear = {
			seed = 5150,
			slabTone = 0.03, -- per-slab colour jitter, fraction toward black or white (0.07 until 2026-12-16: 80 m slabs in visibly different shades read as uneven blocks)
			-- The tyre tracks (two darker strips per lane), the seam across
			-- the road at every slab joint and the random repair patches were
			-- removed 2026-12-16: paint 3.5 cm proud, they read as raised
			-- ridges and blocks on the road ("does not look flat"). The road
			-- is one even surface now; markings are its only paint.
			-- Markings are painted, driven over and sun-bleached, never crisp.
			-- A bit more worn since 2026-12-25 ("subtle ware and tare around
			-- the highway"): fade 0.3 to 0.45, and dashes chipped short.
			markingWear = 0.4, -- fraction of each dash's colour pulled toward the road
			markingFadeMax = 0.45, -- most a worn dash fades into the road
			markingChip = 0.18, -- most of a dash's length worn away
			-- Paint wears by stretches, not dash by dash: each lane line goes
			-- from fresher to more worn and back over about this far, and the
			-- jitter is what single dashes add to that. ("do some more to the
			-- lane lines ... subtle but well planned", 2026-12-25.)
			markingStretchM = 110,
			markingJitter = 0.25,
			-- On the most worn stretches this share of the dashes has lost a
			-- piece out of the middle; none do on the fresh ones.
			markingBroken = 0.25,
			-- Dust on the lines nearest the sand, outermost first.
			markingDust = { 0.2, 0.09 },
			dustColor = Color3.fromRGB(150, 112, 74),
			-- A small pale road stud in the middle of every gap, as on Riyadh's
			-- highways. As flat as the paint and nothing a wheel can touch.
			-- `missing`: the share that has come off.
			stud = { enabled = true, sizeM = 0.13, missing = 0.12, color = Color3.fromRGB(222, 218, 206) },
			-- What a dash fades toward: the grey the asphalt renders as (its
			-- tint times the colour map), not the near-white tint itself. The
			-- fade is mixed into the colour so markings stay opaque parts;
			-- 2,236 see-through dashes were a phone GPU cost for no visible gain.
			renderedAsphaltColor = Color3.fromRGB(113, 110, 105),
		},
	},

	ground = {
		-- Sand plane, tiled because a Part axis maxes out at 2048 studs.
		-- 550 m is 1,964 studs. A Part axis caps at 2,048, and a tile past
		-- that silently shrinks and leaves a hole in the desert.
		tileM = 550,
		-- How far the sand reaches past the road on every side. Far enough
		-- that the horizon is haze, not an edge.
		marginM = 4000,
		thicknessM = 1,
		dropM = 0.05, -- sand sits this far below the asphalt; small so running wide is a bump, not a drop
		-- One tone. The sand map below supplies the grain and the atmosphere
		-- supplies the distance fade, so a second tone is not needed; the
		-- near/far split and the per-tile noise tint that used to live here
		-- drew the tile grid on the desert as visible rectangles.
		color = SAND,
		-- The sand itself: the CC0 set "Sand 005" (3Dtextures via PixelHix).
		-- Applied to every Sand part in the world after the build, so ground,
		-- dunes and berm all match. Off falls back to Roblox's own sand.
		-- Our own "drifts" pictures (78798540571101, normal 107009787194862,
		-- tools/sand/sand.py) stood here for part of 2026-12-25, the owner's
		-- pick of five, and then: "change it back to the texture that we had
		-- before". The same ids are in default.project.json.
		sand = {
			enabled = true,
			colorMap = 8282523778,
			-- None (it was 8282524789): it stood every ripple up into a row of
			-- lumps. The colour map has the wind marks.
			normalMap = 0,
			-- Plain white: fully matte. Kept from the drifts set, because the
			-- owner had found this sand "shiny a little" without one.
			roughnessMap = 96160991520429,
			studsPerTile = 60, -- about 17 m (20 until 2026-12-25, which repeated as a grid of lumps out to the horizon); smaller shows more grain close to the car
		},
		-- Undulation, cheaply: low ridges built from two wedges back to back,
		-- scattered beyond the shoulder band and sunk into the plane. Sixteen
		-- triangles each. Never collidable and never near the road.
		dunes = {
			enabled = false, -- plain flat sand; the ridges come back with the borders
			seed = 3311,
			spacingM = 110, -- along the road
			jitterM = 50,
			minEdgeM = 330, -- beyond the berm's back slope
			maxEdgeM = 1400,
			minLengthM = 60,
			maxLengthM = 220,
			minWidthM = 30,
			maxWidthM = 90,
			minHeightM = 1.5,
			maxHeightM = 5,
			color = SAND_DARK,
		},
	},

	-- THE FAR DUNES: ridges on the horizon, laid out here and built by each
	-- client (Dunes.luau says why). The owner, 2026-12-25: "light dunes in
	-- distance", then "make the dunes more distant and more realistic": they
	-- were squashed spheres 850 m out, and are swept dune shapes with a
	-- winding crest and a slip face from 1.6 km. All distances in metres.
	duneField = {
		enabled = true,
		seed = 4471,
		-- "sun" picks the side Lighting's sun is on at build time; "left"
		-- and "right" are relative to the direction of travel.
		side = "sun",
		startM = -2600, -- along the road; negative is behind the start line
		-- The same rows again from here to startM, for the old road, laid after
		-- the others so those stand where they did: 2,600 m past its end.
		oldRoadStartM = -5480,
		endM = 6800, -- past the city
		-- Row behind row, each taller and paler in the haze than the one in
		-- front: that layering is what gives the distance. The near sand's
		-- own low dunes cover the first 0.9 degrees over the horizon and the
		-- sun stands at 3.9, so a crest wants to be 1.5 to 2.3 (100 m at
		-- 2.75 km is 2.1). The build prints the tallest. lateralM less half a
		-- dune's breadth must stay outside the fence (700 m past the road,
		-- 800 m round the city).
		rows = {
			{ lateralM = 1600, jitterM = 130, heightM = 48, spacingM = 360, gapChance = 0.35 },
			{ lateralM = 2150, jitterM = 180, heightM = 82, spacingM = 250, gapChance = 0.2 },
			{ lateralM = 2750, jitterM = 200, heightM = 116, spacingM = 230, gapChance = 0.12 },
		},
		minHeightFrac = 0.5, -- the lowest dune of a row, of heightM
		yawJitterDeg = 32, -- crests run along the road, give or take this
		minScale = 0.8, -- how much a shape is stretched, along and across
		maxScale = 1.35,
		-- The side with the skyline: dunes past both ends of it only, this
		-- far clear. Riyadh stands on a plain. false leaves that side flat.
		skylineEnds = true,
		cityGapM = 500,
		-- The shapes the clients sweep; every dune is a copy of one.
		shapes = 6,
		shape = {
			heightM = 60,
			lengthM = 480,
			windwardDeg = 15, -- the long gentle side
			slipFaceDeg = 31, -- sand slides at about 33
			swayM = 42, -- how far the crest wanders to either side
			steps = 36, -- along the crest
		},
		color = DUNE_SAND,
		colorVariation = 0.05,
	},

	-- THE NEAR DESERT, AND THE EDGE OF THE WORLD.
	--
	-- One strip of smooth terrain either side of the road carries the whole
	-- cross-section: the desert floor from innerGapM past the asphalt, then
	-- the berm rising out of that same floor to a crest, then a back slope
	-- down to the plane again. It is one height function, so there is no
	-- seam anywhere in it -- the berm used to be a separate stack of wedges
	-- and boxes, and every one of its cut edges showed.
	--
	-- Terrain is used here and nowhere else in the world because it only
	-- reaches the client inside the streaming radius (573 m), and this strip
	-- is the one piece of sand the car is ever near. It all collides, at
	-- real slopes, so running wide feels like sand and the crest stops you.
	relief = {
		-- ON: low dunes either side of the highway (berm below), with the
		-- chain-link fence behind them. No swell or ripple noise on the sand:
		-- the owner wanted calm shapes, nothing to bump over.
		enabled = true,
		seed = 8083,
		-- The strip starts right at the asphalt edge: a band of the flat sand
		-- plane between the two showed as a different sand.
		innerGapM = 0.5, -- from the asphalt edge to the strip
		featherM = 6, -- the strip's inner and outer edges blend down to the plane over this
		sinkM = 0.15, -- the dune terrain sits this far down, so it breaks the plane where its slope has just begun, not as a ledge
		shellM = 2, -- solid sand below the surface; a shell, because nothing digs (3.5 until the field doubled and every voxel layer cost build time)
		hummocks = {
			perKm = 0, -- none: the sand between the road and the dunes is flat, on request
			minRadiusM = 3,
			maxRadiusM = 9,
			minHeightM = 0.5,
			maxHeightM = 1.6,
			scrubChance = 0.4, -- a nabkha: a bush with its own mound
		},
		-- Patches of a darker, coarser material where a slow noise is high:
		-- gravel flats between the sand.
		gravel = { threshold = 0.36, scaleM = 60, material = Enum.Material.Ground },
		-- The same tint as the plane: the terrain now wears the plane's sand
		-- MaterialVariant (Relief sets the base material override), and with
		-- it the old one-step-darker tint (for stock terrain sand, which
		-- rendered brighter) came out a shade off at the dune's foot.
		sandColor = SAND,
		gravelColor = Color3.fromRGB(192, 142, 98), -- moves with the sand: 190/160/128 while it was pale
		chunkStuds = 128, -- voxel write chunk; 32 columns of 4 studs

		-- Low dunes over all the sand between a flat strip beside the road and
		-- the fence: a random field of soft, rounded mounds of different sizes,
		-- turned a little off the road, thick in places and thin in others.
		-- Each leaves the sand at a grazing angle, so there is no foot line,
		-- and nothing small on them to bump over. They were a chain along the
		-- road; the owner wanted them random and out to the fence. They keep
		-- clear of the station and sink away before the city.
		berm = {
			enabled = true,
			endM = 3540, -- the far end: the dunes are gone by here, short of the city gateway
			endTaperM = 220, -- heights sink to nothing over this before endM
			-- Nothing of a dune shows nearer the centreline than nearM, about
			-- 97 m past the 43.4 m road edge. It was 128 m (89 m past the
			-- edge); the owner wanted a bit more.
			nearM = 140,
			capNearM = 100, -- the same, behind the start line
			cityMarginM = 120, -- and flat sand this wide round the city's grid, inside the fence circle
			field = {
				perKm2 = 100, -- mounds per square km of sand they may use
				patchWavelengthM = 500, -- the slow noise that makes thick and thin stretches
				minDensity = 0.15, -- in the thinnest stretches, this fraction of tries still counts
				maxOverlapM = 0.8, -- no mound where the others already stand this high (no lumps on shoulders)
				pastFenceM = 30, -- mounds may run this far over the fence line: the fence goes over the dunes
			},
			-- Light waves under the mounds: from a wandering start line past
			-- the flat strip, long low crests run over all the sand to the
			-- fence, so once the dunes begin the ground never goes back to
			-- dead flat. math.noise spans about -0.5..0.5.
			waves = {
				enabled = true,
				baseM = 0.35, -- lowest, above the sunk base (sinkM less shows), so no flat patches
				amplitudeM = 0.7, -- crest height over that
				spacingM = 60, -- across the crests
				crestLengthM = 200, -- along them
				angleDeg = 25, -- crests turned this far off the road
				detail = 0.3, -- a second, finer octave, as a fraction
				startWanderM = 45, -- the start line wanders out this far past nearM
				startWanderWavelengthM = 260,
				rampM = 60, -- rising from nothing over this, flush
				pastFenceM = 70, -- carried on under and beyond the fence, gone by this far past it
				fadeM = 40, -- eased out over the last of that, so no edge shows
			},
			-- Each mound, drawn at random from these ranges.
			lengthM = { 90, 220 }, -- along the road, rim to rim before sinking
			nearSpreadM = { 40, 58 }, -- half width toward the road: the long, gentle side (steepest about 7 deg)
			farSpreadM = { 24, 34 }, -- half width behind (steepest about 12 deg)
			heightM = { 1.6, 3.4 }, -- above the sunk base; sinkM less shows. Skewed low; low ones are smaller all round.
			yawDeg = 20, -- turned off the road by up to this
			-- Overlapping mounds add, eased from the first number toward the
			-- second, so two tall ones make a broad hill and not a peak.
			overlapM = { 2.8, 4.0 },
			clearanceGapM = 30, -- no mound comes within this of the petrol station's site
			wallHeightM = 150, -- the invisible stop where the fence would be, only built when the fence is off
			wallPieceM = 12,
		},
	},

	-- No barriers at the road. There is nothing between the road and the
	-- sand; running wide costs speed, not the run. The edge of the world is
	-- the berm above. The old barrier module was removed rather than
	-- disabled so nothing can bring it back by accident.

	lamps = {
		enabled = true,
		spacingM = 45,
		-- Outer shoulders always. The median gets a double-arm post every
		-- spacing too, offset by half a spacing so the three rows interleave.
		medianLamps = true,
		-- The outer spacing, so each median post stands halfway between two
		-- shoulder lamps. 22 (twice the density) read as too many.
		medianSpacingM = 45,
		-- The post is one store mesh (AssetRegistry.highwayLamp): concrete
		-- pedestal, tapering pole, curved cobra arm and head in one textured
		-- piece. Off, or if the mesh fails to load, the box stand-in below
		-- is built instead.
		useMesh = true,
		-- The mesh is 10.6 m tall at scale 1 with the head 4.5 m out from
		-- the pole. 1.15 makes a 12.2 m highway post reaching 5.1 m, which
		-- with the pole a hand past the kerb puts the head over the outer
		-- lane. Real Saudi highway posts are 12 m.
		meshScale = 1.15,
		-- A median post is two mesh posts back to back; the second stands
		-- this far along the road so the two poles read as one thick pole
		-- and never share a surface.
		pairGapM = 0.12,
		setbackM = 0.4, -- from the kerb to the pole
		-- The lens: a thin slab under the head, Neon when the hour lights
		-- the lamps, dark glass otherwise. Metres at scale 1; the light
		-- manager hangs its SpotLight from it, shining down.
		lensSizeM = Vector3.new(1.05, 0.08, 0.6),
		lensLitColor = Color3.fromRGB(255, 236, 200), -- warm-white LED
		lensLitTransparency = 0.1, -- a hair of transparency takes the bloom off a solid Neon slab
		lensOffColor = Color3.fromRGB(190, 196, 204),
		lensOffTransparency = 0.25,
		-- Perfect repetition is what makes a row of lamps read as generated.
		jitterSeed = 4417,
		yawJitterDeg = 2.5,
		heightJitter = 0.035, -- fraction of pole height
		bothSides = true, -- false alternates sides, which halves the part count
		-- The box stand-in. Only built when the mesh is off or missing.
		poleHeightM = 10,
		poleWidthM = 0.26,
		armLengthM = 8,
		headSizeM = 0.75,
		poleColor = Color3.fromRGB(74, 76, 80),
		bulbColor = Color3.fromRGB(255, 186, 92),
		headOffColor = Color3.fromRGB(58, 58, 62), -- unlit housing in daylight
		-- Whether highway lamps take a pooled SpotLight. Off (2026-09-27): the
		-- owner asked to remove the lamps' downlight on the highway. The lens
		-- still glows; only the pool of light on the road is gone. City street
		-- lamps and the station canopy keep theirs.
		highwayDownlights = false,
		-- Live SpotLight settings. Only maxLiveLights of these exist at once.
		-- Warm white to match the lens; the cone is wide so a 12 m post
		-- lights a pool the width of a carriageway.
		lightColor = Color3.fromRGB(255, 220, 170),
		lightBrightness = 3.2,
		lightRangeM = 34,
		lightAngleDeg = 120,
		-- Hard cap on Light instances in the whole client. Roblox degrades
		-- badly past a handful of dynamic lights.
		maxLiveLights = 12,
		-- How often the client re-picks which lamps are lit. Not per frame.
		lightUpdateInterval = 0.25,
	},

	-- THE PETROL STATION. The first structure in the game: a ring-road
	-- station beside the parking bay, set back from the transition pad's
	-- right-hand wing with an entry apron before it and an exit apron after
	-- it. Built from primitives by Station.luau, placed and sized entirely
	-- from here. Local frame: u is across the road (+ away from it), v is
	-- along it (+ the direction of travel), both in metres from the
	-- station origin, and everything below is at scale 1.
	--
	-- Orientation is chosen for the golden-hour sun, which sits low over
	-- the far side of the highway: it lights the road-facing fronts of the
	-- canopy and the shop, and the canopy's shadow runs away from the road
	-- and down the direction of travel, across the open forecourt and
	-- clear of the shop, which stands upstream of it.
	station = {
		enabled = true,
		alongM = 1500, -- distance along the road of the origin (the bay's centre); inside the pad
		lateralM = 126, -- from the road centreline to the origin, right-hand side (122 on the 72 m road)
		yawDeg = 0, -- extra turn about the origin; the aprons follow
		scale = 1,
		pumpCount = 6, -- 4 to 6; split across the two islands
		seed = 3131,
		-- Invented, no real brand: "Star of the Road".
		nameArabic = "نجمة الدرب",
		nameEnglish = "NAJMAT AL DARB",
		shopArabic = "ميني ماركت",
		shopEnglish = "MINI MARKET",
		prices = { { "91", "2.18" }, { "95", "2.33" }, { "ديزل  DIESEL", "1.66" } },

		-- Footprint (u from, u to, v from, v to) of the concrete forecourt.
		-- Deep enough behind the canopy that its golden-hour shadow, about
		-- 60 m long and thrown away from the road, lands on the concrete.
		forecourt = { u0 = -26, u1 = 60, v0 = -66, v1 = 68 },
		forecourtPanels = { across = 2, along = 2 }, -- concrete bays, each its own tone
		apronWidthM = 14,
		apronFlareM = 6,
		entryV = -52, -- apron centres along v
		exitV = 54,
		keepOutMarginM = 8, -- scatter stays this far clear of the whole site

		canopy = {
			u = -6, v = 14, -- centre
			acrossM = 22, alongM = 36,
			clearanceM = 5.8, -- soffit height; a pickup is 2 m
			fasciaM = 1.6, -- deep enough to carry the name at road distance
			columnM = 0.45,
			columnInsetV = 11.4, -- columns near the island ends, v = centre +- this, inside the bumpers
		},
		islands = { u = { -11, -1 }, lengthM = 26, widthM = 1.6, heightM = 0.18 },
		shop = {
			u = 48, v = -40, -- centre; back of the lot, clear of the canopy shadow
			depthM = 11, lengthM = 26, heightM = 4.4, parapetM = 0.8,
		},
		-- The price totem at the pad edge 40 m before the entrance: 14 m, so it is
		-- what a driver on the highway sees first of a site set back past the bay.
		pylon = { u = -34, v = -110, heightM = 14, widthM = 3.2, yawTowardRoadDeg = 25 },
		palms = { { -31, 66, 0.9 }, { 64, -64, 1 }, { 64, 2, 0.8 }, { 61, 8, 0.62 } }, -- u, v, scale; the highway's own palm since 2026-12-26 (they were nine flat wedges on a post)
		parkedCars = 2,

		colors = {
			concrete = Color3.fromRGB(176, 170, 158),
			concreteUnder = Color3.fromRGB(160, 156, 148), -- the bay under the canopy, oil-darkened
			apron = Color3.fromRGB(182, 182, 188), -- asphalt tint, like the pad
			fascia = Color3.fromRGB(238, 234, 224),
			brand = Color3.fromRGB(0, 104, 78), -- deep green
			brandGold = Color3.fromRGB(214, 170, 82),
			soffit = Color3.fromRGB(226, 222, 212),
			column = Color3.fromRGB(214, 212, 206),
			sandstone = Color3.fromRGB(210, 182, 138),
			sandstoneDark = Color3.fromRGB(176, 148, 108),
			glass = Color3.fromRGB(120, 150, 156),
			interior = Color3.fromRGB(255, 226, 180),
			pumpBody = Color3.fromRGB(232, 230, 224),
			kerb = Color3.fromRGB(196, 190, 176),
			bumper = Color3.fromRGB(232, 184, 40),
			paint = Color3.fromRGB(236, 232, 214),
			metal = Color3.fromRGB(120, 124, 128),
			stain = Color3.fromRGB(34, 32, 30),
			light = Color3.fromRGB(255, 232, 196), -- warm strip lens
		},
	},

	-- THE GARAGE. A two-bay workshop the player walks into on foot, where
	-- the customisation view takes over (asked by the owner on 2026-09-28;
	-- docs/superpowers/specs/2026-09-28-garage-design.md section 1). On the
	-- transition pad's left wing, straight across the highway from the
	-- spawn bay and the station, doors facing the road, so it is the first
	-- building a player sees on the left. The wing is flat, collidable and
	-- otherwise empty. Built from primitives by Garage.luau.
	--
	-- Local frame, metres from the building's centre on the ground: u runs
	-- along the front (+ to your right as you face the doors from the road,
	-- which is down the road toward the city), v runs into the building
	-- (+ deeper; the front wall is at v = -depthM/2, the apron at more
	-- negative v), y is up. The display bay (turntable) is the left one as
	-- you face the doors, nearer the spawn; the lift bay is the right one.
	-- The view's camera and its four lights are in the shared
	-- GarageConfig, which the client reads.
	-- The meet (Meet.luau): the spawn bay dressed as a hajwala car meet,
	-- 2026-12-16 (owner: the spawn "needs to be way more coherent and
	-- detailed including where you spawn where the car spawns"). Until then
	-- the bay was a bare slab with eleven 32 m slot lines and the player
	-- appeared 26 m behind it facing down the road. Every number is metres
	-- in the bay's frame: x across it (+ away from the road, toward the
	-- station), z along it (+ back toward the start line; the cars face -z,
	-- the way out). The cars' stalls are CarSpawner's slots (CarConfig.spawn:
	-- ten, 4 m apart from x = -18, at z = 0). Nothing here collides except
	-- the plaza and the footpath, which are flush ground, and the cafe's walls.
	--
	-- Rebuilt on 2026-12-26 as a small desert rest stop (owner: "further
	-- rework refine and polish the spawn, details buildings etc ... look a lot
	-- better and integrated with the environment around ... without braking any
	-- game mechanics"). What the game reads did not move: the stalls, the spawn
	-- and the bay's frame. The black slab, the black box of an arch, the food
	-- truck made of boxes and the one long pergola across the view are gone.
	meet = {
		enabled = true,
		seed = 4242,
		stall = { lengthM = 6, lineWidthM = 0.12, headLineZ = 3.2 },
		-- The paved plaza behind the stalls, 2 cm proud of the lot, with the
		-- walkway's old front edge (5 m): where you stand.
		plaza = { x0 = -22.3, x1 = 22.3, z0 = 5, z1 = 35.5 },
		-- The player spawns here, facing the cars and the road out, on the star.
		spawnAt = { x = 0, z = 8 },
		-- Two timber shades either side of the spawn. Between them (x -6.5 to
		-- 6.5) nothing stands, so the first view is the cars, the gate and the
		-- road. Nothing over 3 m high comes nearer the cars than z 7.6: the
		-- chase camera (KitTune.camera, 5.3 m behind and 3.7 m over a car in its
		-- stall) swings there up to a zoom of 1.13.
		shades = { { x0 = -18.6, x1 = -7.4 }, { x0 = 7.4, x1 = 18.6 } },
		shade = { z0 = 8.6, z1 = 12.6, heightM = 3.1 },
		-- Two floodlight masts at the plaza's front corners, on the lamp light pool.
		mast = { heightM = 11, x = 21.4, z = 11.6 },
		-- The way out: two plastered pillars and a light truss with the name.
		gate = { z = -21, halfSpanM = 22.4, pillarM = 2, heightM = 7.6, trussM = 0.95, signWidthM = 13, signHeightM = 2.1, arabic = "هجولة", english = "HAJWALA" },
		-- Painted chevrons on the wing from the gate to the highway.
		chevrons = { count = 4, firstZ = -30, everyM = 16, lateralM = -6 },
		-- The karak cafe (MeetCafe.luau): the long room, the hatch it sells
		-- from, the corner tower, the veranda and its floor seating.
		cafe = {
			x0 = -12.5, x1 = 12.6, z0 = 22, z1 = 30, heightM = 4.5,
			hatch = { x0 = 5.2, x1 = 9, sillM = 1.05, topM = 2.45 },
			tower = { x0 = 9, x1 = 13.4, z0 = 21.3, z1 = 25.7, heightM = 8.8 },
			doorX = 2.7,
			windows = { -10.6, -7.6, -4.6, -1.6 },
			veranda = { x0 = -12.4, x1 = 4.5, depthM = 3.6, heightM = 2.9, posts = 6 },
			seating = { { x = -9.6, w = 5.2 }, { x = -3.6, w = 5.2 } },
		},
		karak = {
			arabic = "كرك", english = "KARAK",
			-- What the board says, with the price in riyals.
			menu = { { "كرك", "2" }, { "زعفران", "3" }, { "حبق", "2" }, { "قهوة", "5" } },
		},
		-- The fire ring, left of the cafe, with a mud bench round three sides.
		fire = { x = -17.4, z = 21.5 },
		-- Standing tables in front of the hatch.
		tables = { { x = 6.2, z = 17.4 }, { x = 10.6, z = 16.6 }, { x = 15.6, z = 18 } },
		-- Low stone walls round the lot's desert side and back; the first is
		-- open at the footpath.
		wall = { heightM = 0.7, thickM = 0.36, pierEveryM = 6.5 },
		wallX = 22.9,
		wallFrontZ = -19.6,
		-- Planted beds, x0, z0, x1, z1 and how many shrubs.
		beds = {
			{ -22.2, 13.2, -20, 32.6, 9 },
			{ -19.6, 32.8, 22.4, 35.2, 16 },
			{ 15.4, 24.4, 22.4, 32.6, 8 },
		},
		-- Palms: x, z, scale. In the beds, never in a line of sight from the
		-- spawn to the cars or the gate.
		palms = {
			{ -21.1, 17, 0.8 }, { -21.1, 27.5, 0.95 },
			{ -14.6, 34, 0.9 }, { -5, 34.1, 0.72 }, { 9.6, 34, 0.84 },
			{ 17.4, 30.6, 1 }, { 20.6, 26.4, 0.74 },
		},
		palm = "slimPalm", -- the highway's palm, as the meet is outside the city
		-- The strip of sand between the lot and the station: scrub and stones in
		-- loose clumps (x, z, how many), and two trees.
		desert = {
			clumps = { { 27.5, -12, 4 }, { 30.5, 1, 3 }, { 28.4, 15.5, 5 }, { 31, 27, 4 }, { 27, 36, 3 } },
			trees = { { 30.6, 20.5, 1.05 }, { 28.6, -5.5, 0.8 } },
		},
		-- A footpath from the plaza to the station forecourt.
		footpath = { toX = 37, z = 8, widthM = 3 },
		colors = {
			plaster = Color3.fromRGB(206, 164, 116), -- sun-baked mud plaster
			plasterDark = Color3.fromRGB(178, 136, 92),
			gypsum = Color3.fromRGB(236, 222, 196), -- the white on teeth and frames
			hole = Color3.fromRGB(52, 34, 24),
			stone = Color3.fromRGB(176, 158, 128), -- limestone kerbs and caps (paler than this burns out under the masts)
			stoneDark = Color3.fromRGB(158, 128, 92),
			paver = Color3.fromRGB(162, 142, 114),
			paverDark = Color3.fromRGB(112, 88, 68),
			paverRed = Color3.fromRGB(138, 84, 62),
			sand = SAND, -- the desert's own, so a drift reads as blown in from it
			timber = Color3.fromRGB(150, 104, 64),
			timberDark = Color3.fromRGB(92, 60, 38),
			trunk = Color3.fromRGB(128, 94, 62),
			mat = Color3.fromRGB(196, 164, 110), -- woven palm leaf
			sadu = Color3.fromRGB(104, 34, 30), -- madder red; brighter reads as plastic by lamplight
			saduDark = Color3.fromRGB(56, 24, 26),
			cream = Color3.fromRGB(238, 226, 200),
			accentCloth = Color3.fromRGB(150, 66, 40),
			steel = Color3.fromRGB(58, 56, 58),
			warm = Color3.fromRGB(255, 196, 120), -- light through a window
			lamp = Color3.fromRGB(255, 219, 180), -- a lantern's core: 255, 206, 142 bloomed yellow-green, 255, 226, 196 plain white
			rock = Color3.fromRGB(186, 146, 108), -- desert stones
		},
		accent = Color3.fromRGB(255, 122, 61), -- the UI's sunset orange
	},

	garage = {
		enabled = true,
		alongM = 1530, -- 30 m past the spawn bay's centre, inside the pad (1300..1700)
		lateralM = -64, -- left of the centreline: the middle of the 48 m left wing (-88..-40)
		-- Which way the doors face, degrees right of the direction of travel.
		-- 90 on the left wing faces them across the highway at the bay.
		yawDeg = 90,
		seed = 5307,

		widthM = 26, -- along the road: two 13 m bays
		depthM = 16,
		eavesM = 6.5, -- wall height to the roof's underside
		wallM = 0.3,
		plinthM = 0.45, -- darker base band outside, 5 cm proud
		displayU = -6.5, -- the display bay's centre (turntable, open door)
		liftU = 6.5, -- the lift bay's centre (lift, closed shutter)

		-- Roller-door openings, one over each bay's centre. The display
		-- bay's is open (walk in), the lift bay's is closed.
		door = { widthM = 5, heightM = 4 },
		-- The rolled-up shutter's box on the outside face above each
		-- opening, and the closed shutter's slat pitch (painted lines).
		shutterBox = { heightM = 0.55, depthM = 0.45 },
		shutterSlatM = 0.16,
		-- The sign over the doors, the full width of the front.
		fascia = { bottomM = 4.75, heightM = 1.45, projectM = 0.2, english = "GARAGE", arabic = "كراج" },
		roof = { thicknessM = 0.3, overhangM = 0.35, edgeM = 0.55, ribPitchM = 0.3 },
		-- One high window strip in the lift bay's back wall.
		window = { u0 = 1.4, u1 = 11.6, bottomM = 5.0, heightM = 0.7, mullionM = 1.7 },
		-- Two steel columns on the line between the bays, a beam along it,
		-- and steel roof beams running front to back.
		columns = { v = { -2.5, 3.5 }, sizeM = 0.3 },
		beams = { u = { -9.75, -3.25, 3.25, 9.75 }, depthM = 0.4, widthM = 0.2 },
		floor = { thicknessM = 0.3, topM = 0.02, jointM = 4.33 }, -- sealed slab, 2 cm proud of the pad; saw-cut joints
		doorApronM = 2.4, -- concrete strip outside the doors, before the asphalt

		-- A steel plate flush in a darker ring, its centre about 6 m in
		-- front of the backdrop's face (its edge about 3 m). Its top centre is where the preview car stands. The
		-- spin rate is the view's (GarageConfig.spinDegPerSec).
		turntable = { v = 1.6, diameterM = 5.4, ringM = 0.22, topM = 0.05, ringTopM = 0.035, thicknessM = 0.2 },
		backdrop = { coveM = 0.7 }, -- the flat grey wall behind it, with a studio cove at the floor

		-- Two-post lift in the lift bay; the client builds a car on
		-- LiftCarSpot, its tyres raiseM off the floor, nose to the back wall.
		lift = { v = 1.2, raiseM = 1.8, postSpanM = 3.7, heightM = 3.9 },

		-- The invisible threshold box across the open door, centred on the
		-- door line, this deep: 2 m out and 2 m in. A box you are in, not a
		-- line you cross (0.6 until 2026-10-14; the owner: "when i enter
		-- the garage at some angles or to fast it often doesnt take me to
		-- the custom page/ui ... maybe fix this by added a clear bounding
		-- box at the entrance"). ExitSpot (3 m out) and the parked car (7 m
		-- out) stay outside it.
		doorZoneDepthM = 4,
		-- Where a leaving player stands: outM outside the door, facing
		-- out, the box's centre at a character's root height.
		exitSpot = { outM = 3, rootHeightM = 0.9 },

		-- Warm strip fittings under the roof: two rows per bay, running
		-- front to back. The lenses are lamp heads to the client light pool.
		-- The interior's lit tone, painted on. The strip lenses only become
		-- real lights when the client pool lights them (at night, near), and
		-- at golden hour the lamps are dark, so the inside rendered near black
		-- through the open door (measured: floor about 50/255). The floor,
		-- linings, backdrop and ceiling carry a SurfaceGui of their own colour
		-- at this LightInfluence: 0 is fully self-lit, 1 only real light.
		-- Lower is brighter inside; the view's own lights still add on top.
		bakedLight = { floor = 0.5, lining = 0.45, backdrop = 0.1, ceiling = 0.55, turntable = 0.4 },
		strips = { rowOffsetM = 2.0, perRow = 2, lengthM = 2.4, spacingM = 6.4, dropM = 0.35 },

		-- The parking apron painted on the pad in front: three nose-in bays
		-- in front of the lift bay, a keep-clear hatch in front of the open
		-- door, and GARAGE with an arrow on the road side of it.
		apron = { bays = 3, bayU0 = 1.2, bayWidthM = 3.6, bayDepthM = 5.6, lineM = 0.12, textV = -21.2, arrowV = -16.4, hatchDepthM = 3.2 },

		-- Dirt on the workshop floor, painted (Frames on the floor's
		-- SurfaceGui, not Decals: no image assets).
		tyreMarks = { count = 5, transparency = { 0.7, 0.85 }, widthM = 0.2 },
		oilStains = { count = 7, transparency = { 0.6, 0.8 }, sizeM = { 1, 2 } },

		-- The workshop's dressing, each a builder in Garage.luau placed at
		-- (u, v) and turned yawDeg: 0 has its back to the back wall, 90 to
		-- the right-hand wall, -90 to the left-hand one, 180 to the front.
		-- (u, v) is the middle of the back edge for things against a wall
		-- (the lined walls' faces are at u = +-12.66, v = 7.66 and -7.66),
		-- the centre for free-standing ones; y lifts wall-hung things.
		-- Nothing here collides.
		props = {
			{ kind = "workbench", u = 3.2, v = 7.66, yawDeg = 0 },
			{ kind = "toolBoard", u = 3.2, v = 7.66, yawDeg = 0, y = 1.25, widthM = 2.4, heightM = 1.15 },
			{ kind = "rollCab", u = 6.3, v = 7.66, yawDeg = 0 },
			{ kind = "toolBoard", u = 6.3, v = 7.66, yawDeg = 0, y = 1.75, widthM = 1.6, heightM = 0.9 },
			{ kind = "compressor", u = 11.5, v = 7.66, yawDeg = 0 },
			{ kind = "hoseReel", u = 9.6, v = 7.66, yawDeg = 0, y = 1.9 },
			{ kind = "shelf", u = 12.66, v = 4.6, yawDeg = 90, load = "tyres" },
			{ kind = "shelf", u = 12.66, v = 2.2, yawDeg = 90, load = "boxes" },
			{ kind = "tyreStack", u = 11.7, v = -1.4, yawDeg = 0, count = 4 },
			{ kind = "tyreStack", u = 12.2, v = -2.3, yawDeg = 0, count = 2 },
			{ kind = "drum", u = 11.9, v = -6.9, yawDeg = 0 },
			{ kind = "jack", u = 9.9, v = -3.6, yawDeg = 35 },
			{ kind = "shelf", u = -12.66, v = -5.2, yawDeg = -90, load = "tyres" },
			{ kind = "toolBoard", u = -12.66, v = -2.2, yawDeg = -90, y = 1.3, widthM = 1.8, heightM = 1.0 },
			{ kind = "extinguisher", u = -3.4, v = -7.66, yawDeg = 180, y = 0.8 },
		} :: { GarageProp },

		-- Planting in the meet's stone kerbs (2026-12-26), so the building
		-- stands in the same place as the meet across the road: u0, v0, u1,
		-- v1 and how many shrubs. Along the end away from the spawn, and
		-- the back. Clear of the doors, the bays and the bollards.
		beds = { { 13.6, -6.5, 15.6, 7, 6 }, { -12.5, 8.8, 12.5, 10.6, 9 } },
		bedPalms = { { 14.6, 3.6, 0.85 }, { -9, 9.7, 0.95 }, { -1.5, 9.8, 0.75 }, { 9.5, 9.7, 0.9 } }, -- u, v, scale

		keepOutMarginM = 8, -- scatter and dune life stay this far clear of building and apron

		colors = {
			sandstone = Color3.fromRGB(210, 182, 138), -- the station's walls
			sandstoneDark = Color3.fromRGB(176, 148, 108), -- plinth, lintels
			lining = Color3.fromRGB(214, 208, 194), -- painted block inside
			dado = Color3.fromRGB(120, 116, 108), -- the dark band to 1.2 m inside
			floor = Color3.fromRGB(140, 138, 132), -- #8C8A84 sealed concrete
			doorApron = Color3.fromRGB(176, 170, 158), -- the station's concrete
			joint = Color3.fromRGB(96, 94, 90),
			backdrop = Color3.fromRGB(110, 106, 100), -- #6E6A64 flat warm grey
			turntable = Color3.fromRGB(74, 76, 80), -- #4A4C50 steel
			ring = Color3.fromRGB(42, 42, 44), -- #2A2A2C
			steel = Color3.fromRGB(58, 60, 64), -- beams, columns, rails
			shutter = Color3.fromRGB(168, 170, 166),
			shutterLine = Color3.fromRGB(118, 120, 118),
			roofEdge = Color3.fromRGB(150, 152, 150),
			ceiling = Color3.fromRGB(178, 176, 170), -- the roof sheet's underside
			glass = Color3.fromRGB(150, 170, 172),
			fascia = Color3.fromRGB(21, 19, 15), -- UITheme asphalt900
			fasciaText = Color3.fromRGB(232, 226, 205), -- UITheme paint
			fasciaArabic = Color3.fromRGB(255, 186, 92), -- UITheme sodium
			sodium = Color3.fromRGB(255, 186, 92), -- the lamps over the sign
			strip = Color3.fromRGB(255, 236, 200), -- #FFECC8 warm white lens
			housing = Color3.fromRGB(228, 226, 220),
			paint = Color3.fromRGB(236, 232, 214), -- apron lines and text
			hatch = Color3.fromRGB(232, 184, 40), -- keep-clear yellow
			tyre = Color3.fromRGB(26, 26, 28),
			stain = Color3.fromRGB(26, 24, 22),
			lift = Color3.fromRGB(44, 79, 124),
			rollCab = Color3.fromRGB(176, 32, 28),
			compressor = Color3.fromRGB(44, 79, 124),
			board = Color3.fromRGB(196, 200, 196),
			tool = Color3.fromRGB(70, 72, 76),
			rack = Color3.fromRGB(57, 80, 107),
			shelf = Color3.fromRGB(154, 156, 152),
			cardboard = Color3.fromRGB(167, 126, 82),
			wood = Color3.fromRGB(122, 92, 62),
			red = Color3.fromRGB(196, 30, 26),
		},
	},

	-- THE BORDER: a chain-link fence either side of the highway, 250 m
	-- past each road edge, well behind the low dunes. Galvanised square
	-- posts, a top rail, the mesh as a see-through texture (the desert and
	-- the skyline show through it), and two strands of barbed wire, the
	-- utility-land fence along every Saudi highway. It goes round the back
	-- of the petrol station, closes across behind the start line and ends
	-- short of the city gateway. An invisible wall stands in it, tall, so
	-- nothing jumps it.
	fence = {
		enabled = true,
		-- From the outer edge of the shoulder and kerb: 700 m (about 2,300 ft),
		-- with the dune field running out to it. It was 250 ft, then 250 m,
		-- then 400 m; the owner asked for it further back each time, the last
		-- time with the dune field twice as big.
		fromRoadEdgeM = 700,
		behindStartM = 800, -- the cross fence behind the start line
		endM = 3540, -- where the side fences stop when there is no city circle
		-- Round the city: a circle about the grid's centre, at least radiusM,
		-- clear of its corners by clearM and wide enough to meet the side
		-- fences, which run on until they do.
		city = {
			enabled = true,
			radiusM = 800,
			clearM = 150,
		},
		heightM = 2.4,
		postSpacingM = 6,
		postWidthM = 0.07, -- square galvanised tube
		railWidthM = 0.05,
		postColor = Color3.fromRGB(150, 154, 158),
		-- The mesh: 8 diamonds a tile, tiled every meshTileM (so a diamond
		-- is about 7.5 cm). At a distance it mips down to a faint grey veil.
		meshTextureId = 137967953738964, -- assets/world/chainlink.png
		meshTileM = 0.6,
		meshTransparency = 0.05,
		barbedWire = true,
		barbedHeightsM = { 0.12, 0.26 }, -- above the top rail
		barbedColor = Color3.fromRGB(110, 112, 116),
		-- Round the station: this far past its site, eased back over blendM.
		clearanceGapM = 20,
		clearanceBlendM = 120,
		wallHeightM = 150,
	},

	-- Sparse life out in the dune field (DuneLife.luau): palms, acacias and
	-- small Middle Eastern scenes between the flat strip and the fence.
	-- Counts are for the whole field, both sides; a scene that finds no
	-- flattish spot clear of the others is skipped.
	duneLife = {
		enabled = true,
		seed = 40423,
		-- Twice the first counts, for a dune field twice the size, plus the
		-- ruins, shades, wells, outcrops, drums, bones and markers.
		oases = 12, -- a clump of palms with scrub and rocks
		camps = 8, -- tent, carpet, fire, camels
		majlis = 6, -- open-air sitting area: carpet, floor cushions, dallah and cups, fire
		wrecks = 5, -- an old drift car left to the sand, with its tyres
		tyreStacks = 8,
		waterTanks = 5, -- a tanker trailer with a trough and camels at it
		camelGroups = 10,
		ruins = 5, -- a crumbling mud-brick enclosure with a corner tower
		areesh = 6, -- a palm-frond shade on poles over a carpet and cushions
		wells = 5, -- a stone ring, wooden frame, rope and bucket
		outcrops = 12, -- a low sandstone rock with a few boulders
		drums = 8, -- rusting oil drums
		skeletons = 6, -- a camel's bleached bones
		markers = 6, -- a painted stone and a leaning signpost
		lonePalms = 48, -- one or two palms on their own
		acacias = 28,
		sceneSpacingM = 150, -- clear between scenes
		loneSpacingM = 40, -- clear round a lone tree
		nearMarginM = 25, -- past the edge of the flat strip
		fenceMarginM = 18, -- inside the fence
		endMarginM = 200, -- short of where the dunes sink away (when there is no city circle)
		stationGapM = 35,
		maxMoundM = 0.6, -- never where a mound stands higher than this (its face)
	},

	-- THE OLD ROAD, behind the start line and away from the city (Rural.luau;
	-- the owner, 2026-12-31: "have the trees and stuff become more sparse as you
	-- go. and it becomes more rural with shitty huts and houses"). Everything
	-- here is by how far out a spot is: 0 at the start line, 1 where the road
	-- ends (presets.testRoad.backM).
	rural = {
		enabled = true,
		seed = 27110,
		-- The highway's own planting and lamps, thinning: all of it at `from`,
		-- none by `to`. Lamps go first, as they do on a real road out of town.
		lamps = { from = 0.02, to = 0.34 },
		medianLamps = { from = 0, to = 0.16 },
		medianPalms = { from = 0, to = 0.42 },
		palms = { from = 0, to = 0.5 },
		scrub = { from = 0.05, to = 1.25 }, -- never quite gone; drier with every km
		trees = { from = 0.2, to = 1.15 },
		rocks = { from = 0.5, to = 1.8 },
		scrubDry = Color3.fromRGB(150, 128, 84), -- what the olive goes toward
		-- The road itself, at its far end: slabs bleached toward the dust, paint
		-- worn off, stretches of edge line gone.
		road = {
			dustColor = Color3.fromRGB(196, 158, 116),
			slabDust = 0.4,
			paintDust = 0.45,
			dashWorn = 0.6, -- added to how worn a dash is
			dashGone = 0.5, -- share of dashes missing altogether
			edgePieceM = 63, -- three dash steps
			edgeGone = 0.55,
		},
		-- Signs, metres behind the start line.
		speedSignsM = { 350, 1500 },
		camelSignsM = { 640, 1290, 2030 },
		boards = {
			{ backM = 180, text = { "القرية القديمة", "Old village", "٣ كم   3 km" } },
			{ backM = 2300, text = { "نهاية الطريق", "Road ends", "٥٠٠ م   500 m" } },
		},
		-- Wooden electricity poles along one side, two sagging wires.
		poles = { side = 1, fromM = 700, toM = 2850, spacingM = 52, edgeM = 8, heightM = 7.6, sagM = 0.7, leanDeg = 2.5 },
		-- Where it stops: sand over the last sandM of road, depthM deep at the
		-- end, gone pastM beyond it; concrete blocks blocksM short of the end.
		roadEnd = { sandM = 95, pastM = 45, sideM = 12, depthM = 0.45, lumpM = 0.4, blocksM = 58 },
		-- What stands along it. backM: metres behind the start line; side: 1 is
		-- the city-bound right. Each thing: kind (a builder in Rural.luau),
		-- edge: metres from the road's edge to its middle; v: metres along from
		-- backM, + toward the city; turn: degrees off facing the road. All of it
		-- on the flat strip, which ends 96 m from the edge. (All a fifth nearer
		-- the road since the first look: from the car they were small.)
		places = {
			-- One tin shack on its own.
			{ backM = 800, side = 1, things = {
				{ kind = "shack", edge = 27, v = 0, turn = 8 },
				{ kind = "drums", edge = 22, v = 8 },
				{ kind = "tyres", edge = 24, v = -8 },
			} } :: RuralPlace,
			-- The shut grocery and the house behind it.
			{ backM = 1090, side = -1, track = true, things = {
				{ kind = "kiosk", edge = 17, v = 0, turn = -6 },
				{ kind = "wreck", edge = 18, v = -11, turn = 62 },
				{ kind = "house", edge = 38, v = 9, turn = 5, tone = 1 },
				{ kind = "drums", edge = 19, v = 7 },
			} } :: RuralPlace,
			{ backM = 1250, side = 1, things = {
				{ kind = "shack", edge = 24, v = 0, turn = -10 },
				{ kind = "laundry", edge = 20, v = 9, turn = -4 },
			} } :: RuralPlace,
			-- A fallen mud house and somebody's camels.
			{ backM = 1400, side = 1, things = {
				{ kind = "mud", edge = 30, v = 12, turn = -14, fallen = true },
				{ kind = "pen", edge = 26, v = -14, turn = 6 },
			} } :: RuralPlace,
			{ backM = 1530, side = -1, things = {
				{ kind = "mud", edge = 26, v = 0, turn = 12 },
				{ kind = "tyres", edge = 19, v = 10 },
			} } :: RuralPlace,
			-- The hamlet, both sides.
			{ backM = 1730, side = -1, track = true, things = {
				{ kind = "house", edge = 27, v = 0, turn = -4, tone = 2 },
				{ kind = "blocks", edge = 30, v = 26, turn = 10 },
				{ kind = "shack", edge = 21, v = -20, turn = -12 },
				{ kind = "laundry", edge = 21, v = 13, turn = 8 },
			} } :: RuralPlace,
			{ backM = 1760, side = 1, things = {
				{ kind = "mud", edge = 26, v = 0, turn = 7 },
				{ kind = "shack", edge = 35, v = 17, turn = 24 },
				{ kind = "tower", edge = 42, v = -13 },
				{ kind = "tyres", edge = 22, v = 12 },
			} } :: RuralPlace,
			{ backM = 1930, side = -1, things = {
				{ kind = "shack", edge = 22, v = 0, turn = 6 },
				{ kind = "shack", edge = 34, v = -11, turn = -20 },
				{ kind = "drums", edge = 17, v = 7 },
			} } :: RuralPlace,
			-- Somebody began a house and stopped.
			{ backM = 2080, side = 1, track = true, things = {
				{ kind = "blocks", edge = 27, v = 0, turn = -7, upstairs = true },
				{ kind = "drums", edge = 21, v = -9 },
			} } :: RuralPlace,
			{ backM = 2330, side = -1, things = {
				{ kind = "shack", edge = 24, v = 0, turn = 14 },
				{ kind = "pen", edge = 34, v = -16, turn = -10 },
				{ kind = "wreck", edge = 19, v = 9, turn = 15 },
			} } :: RuralPlace,
			{ backM = 2460, side = 1, things = {
				{ kind = "mud", edge = 25, v = 0, turn = -8 },
				{ kind = "shack", edge = 21, v = 14, turn = 11 },
				{ kind = "wreck", edge = 17, v = -11, turn = 80 },
			} } :: RuralPlace,
			-- The village the road runs out in.
			{ backM = 2620, side = 1, track = true, things = {
				{ kind = "mud", edge = 21, v = 0, turn = 5 },
				{ kind = "mud", edge = 34, v = 15, turn = -9, fallen = true },
				{ kind = "house", edge = 22, v = -23, turn = -5, tone = 3 },
				{ kind = "tower", edge = 38, v = -9 },
				{ kind = "laundry", edge = 17, v = -10, turn = 4 },
			} } :: RuralPlace,
			{ backM = 2650, side = -1, track = true, things = {
				{ kind = "house", edge = 22, v = 14, turn = 6, tone = 1 },
				{ kind = "shack", edge = 19, v = -4, turn = -8 },
				{ kind = "blocks", edge = 32, v = -20, turn = -12 },
				{ kind = "drums", edge = 15, v = 4 },
			} } :: RuralPlace,
			{ backM = 2810, side = 1, things = {
				{ kind = "shack", edge = 18, v = 8, turn = -16 },
				{ kind = "mud", edge = 29, v = -10, turn = 18, fallen = true },
				{ kind = "tyres", edge = 14, v = -2 },
			} } :: RuralPlace,
			{ backM = 2800, side = -1, things = {
				{ kind = "mud", edge = 22, v = 0, turn = -11 },
				{ kind = "wreck", edge = 16, v = -15, turn = -40 },
			} } :: RuralPlace,
		},
	},

	signage = {
		enabled = true,
		gantrySpacingM = 600,
		gantryFirstM = 300,
		setbackM = 1.5, -- from the kerb to the post
		-- Top of the truss. The boards hang under it, so their bottom edge is
		-- this minus trussDepthM, panelHeightM and 0.3 m of bracket: 6 m of
		-- clearance at 11. At 7.6 the boards came down to 2.6 m, head height
		-- on a car roof, and read as a sign on the road rather than over it.
		gantryHeightM = 11,
		-- The gantry is a lattice portal frame, the kind that spans every
		-- Saudi motorway: each leg two columns with ties, the beam a truss
		-- of two chords with verticals and diagonals every bayM.
		legColumnM = 0.32,
		legSpreadM = 1.3, -- between the two columns of a leg
		trussDepthM = 1.5,
		chordM = 0.24,
		bayM = 3.2,
		braceM = 0.14,
		panelWidthM = 7.5,
		panelHeightM = 3.2,
		-- Panels: green with a white border strip, the way Saudi direction
		-- signs are, hung from the truss on two brackets.
		panelColor = Color3.fromRGB(16, 92, 52),
		panelBlueColor = Color3.fromRGB(10, 56, 140), -- distance and service signs
		borderWidthM = 0.12,
		borderColor = Color3.fromRGB(236, 236, 230),
		postColor = Color3.fromRGB(150, 152, 156), -- galvanised
		textColor = Color3.fromRGB(240, 240, 235),
		-- Sun, dust and rust (2026-12-25, "subtle ware and tare around the
		-- highway"): every sign its own amount, colour only, so no parts.
		-- The small signs on posts also stand a hair off straight.
		wear = {
			enabled = true,
			seed = 5151,
			fadeMax = 0.34, -- most a face goes toward sunColor
			sunColor = Color3.fromRGB(205, 190, 165),
			rustMax = 0.5, -- most a post goes toward rustColor
			rustColor = Color3.fromRGB(120, 78, 50),
			leanMaxDeg = 2,
		},
		-- Real places and roads round Riyadh (2026-12-25; placeholders
		-- before). The exit numbers and distances are made up for this road.
		-- Each entry is { arabic, english, shield }.
		gantryTexts = {
			{ "الرياض", "Riyadh", "مخرج ٥   EXIT 5" },
			{ "الدمام", "Dammam", "٣٩٥ كم   395 km" },
			{ "طريق الملك فهد", "King Fahd Rd", "مخرج ٧   EXIT 7" },
			{ "الدرعية", "Diriyah", "مخرج ٩   EXIT 9" },
			{ "طريق الثمامة", "Al Thumamah Rd", "مخرج ١١   EXIT 11" },
			{ "مكة المكرمة", "Makkah", "٨٧٠ كم   870 km" },
		},
		-- Roadside signs on twin posts, alternating sides and alternating
		-- green direction boards with blue distance boards.
		roadsideEnabled = true,
		roadsideSpacingM = 250,
		roadsideWidthM = 2.4,
		roadsideHeightM = 1.5,
		roadsidePostHeightM = 2.6,
		roadsideTexts = {
			{ "الرياض", "Riyadh", "١٨ كم   18 km" },
			{ "استراحة", "Rest area", "٥ كم   5 km" },
			{ "الخرج", "Al Kharj", "٨٠ كم   80 km" },
			{ "القصيم", "Qassim", "٣٥٠ كم   350 km" },
		},
		-- Round speed-limit signs on a single post: red ring, white disc.
		speedSigns = {
			enabled = true,
			spacingM = 500,
			firstM = 150,
			limit = "120",
			limitArabic = "١٢٠", -- over the Latin number; "" for the number alone
			diameterM = 0.9,
			postHeightM = 2.4,
		},
		-- Camel warnings: a red-edged triangle on one post with a plate
		-- under it, one side in turn. The desert highway's own sign.
		camelSigns = {
			enabled = true,
			spacingM = 900,
			firstM = 560,
			sideM = 1.5, -- the triangle's side
			postHeightM = 2.3,
			glyph = "🐪",
			text = { "احذر الجمال", "CAMELS", "" },
		},
	},

	cityscape = {
		enabled = true,
		seed = 20260911,
		-- THE BACKDROP SKYLINE is a separate city on the horizon, and it is
		-- a band along the RIGHT of the road: the side away from the sun,
		-- which keeps the sunset clean on the left and leaves the view
		-- straight ahead to the detailed city.
		--
		-- A band, not a sector round the middle of the road, so that it is
		-- there for the whole drive: it runs from behind the start line to
		-- the city gateway, densest and tallest near the start, thinning
		-- toward the far end. Two rows give it depth: a front row of low
		-- blocks close in, so the towers behind have a foot, and a back row
		-- of the tall stuff. Distances are from the road centreline; along
		-- distances are from the start line, negative behind it.
		--
		-- It sits inside 2.5 km because golden-hour haze takes nearly
		-- everything past that; at 1.3 to 2.4 km it reads as a city.
		--
		-- THINNED, AND RIYADH'S OWN (2026-12-25, "thin down the skyline city
		-- more and make it resemble riyad way way more"). It was some 400
		-- buildings, half of them random towers up to 400 m. Riyadh is the
		-- opposite: a low, flat, sand-coloured city with a handful of towers
		-- everybody can name standing alone over it. So the rows are low
		-- blocks only, and every tall thing is placed by hand under
		-- landmarks, in the order they stand along King Fahd Road.
		band = {
			side = 1, -- +1 is the road's right; -1 its left
			fromAlongM = -500,
			toAlongM = 3300, -- short of the city gateway
			-- Density along the band: full at densestAlongM, easing off to
			-- thinFraction of it at both ends, so the city has a middle.
			densestAlongM = 1250, -- Kingdom Centre
			thinFraction = 0.25,
			rows = {
				{
					nearM = 1300,
					farM = 1500,
					count = 26, -- slots along the band; the density curve thins them. The quarters below are the low city now (80 until then)
					minWidthM = 40,
					maxWidthM = 110,
					minHeightM = 18, -- 30 to 100 before; the near dunes hide the first 20
					maxHeightM = 40,
					towerChance = 0,
					towerMinHeightM = 0,
					towerMaxHeightM = 0,
				},
				{
					nearM = 1550,
					farM = 2300,
					count = 70, -- 322 before, half of them towers
					minWidthM = 50,
					maxWidthM = 130,
					minHeightM = 28,
					maxHeightM = 62,
					towerChance = 0,
					towerMinHeightM = 0,
					towerMaxHeightM = 0,
				},
			},
		},
		-- Olaya: the middling office towers along King Fahd Road between the
		-- Faisaliah and Kingdom Centre and a little past them.
		downtown = {
			enabled = true,
			alongM = 1080, -- centre, from the start line
			spreadM = 720, -- half-length along the road
			nearM = 1620,
			farM = 1950,
			count = 15, -- 80 before, 160 to 400 m tall
			minWidthM = 24,
			maxWidthM = 42,
			minHeightM = 62,
			maxHeightM = 150,
		},
		-- AURA: what stops the skyline reading as boxes. Haze curtains stand
		-- between the rows (unlit gradients, dense at the ground and gone by
		-- their top), so the city sits in its own dust and the towers fade
		-- down into it; behind the whole band a tall glowing dome of light
		-- pollution backlights the silhouette, bright enough to bloom. Both are
		-- SurfaceGui gradients on invisible panels: no textures to upload, and
		-- a gradient has no edge to give it away. The ends of the band fade
		-- out over endFadeM.
		aura = {
			enabled = true,
			panelM = 540, -- panel length along the band; a part axis caps at 2,048 studs
			pixelsPerStud = 0.05,
			endFadeM = 900,
			-- Each layer's transparency is given at four heights: its top, 2/3
			-- up, 1/3 up, and its foot.
			curtains = {
				-- In front of the front row: the thickest, lowest.
				{ lateralM = 1230, heightM = 110, color = Color3.fromRGB(196, 140, 112), fade = { 1, 0.92, 0.7, 0.35 } },
				-- Between the rows.
				{ lateralM = 1530, heightM = 170, color = Color3.fromRGB(178, 128, 116), fade = { 1, 0.92, 0.7, 0.4 } },
				-- In among the towers.
				{ lateralM = 2000, heightM = 260, color = Color3.fromRGB(152, 112, 120), fade = { 1, 0.93, 0.72, 0.45 } },
			},
			-- The dome of city light behind: warm at the ground to a dusky
			-- violet above, still strong well over the tallest towers (380 m)
			-- so it shows round their tops. Brightness over 1 is what the
			-- bloom picks up. A part axis caps at 2,048 studs, so 570 m is the
			-- tallest a layer can be.
			glow = {
				lateralM = 2500,
				heightM = 570,
				groundColor = Color3.fromRGB(255, 150, 86),
				topColor = Color3.fromRGB(140, 76, 150),
				fade = { 1, 0.5, 0.18, 0.08 },
				brightness = 2.6,
			},
		},
		-- THE LOW CITY (2026-12-25, "far more realistic and exact"): in every
		-- photograph Riyadh is a carpet of two and three storey houses with
		-- orange street lamps between them and the towers standing out of it.
		-- A quarter is a block of some 40 houses; each client cuts `shapes` of
		-- them once and lays copies along the band.
		quarters = {
			widthM = 250,
			depthM = 130,
			heightM = 26, -- its ordinary tall house; most are lower, a few half as high again
			shapes = 4,
			jitterM = 25,
			turnDeg = 7,
			thinning = 0.5, -- under 1 it thins less than the band does toward its ends
			rows = { { lateralM = 1270 }, { lateralM = 1420 }, { lateralM = 1590 } },
		},
		-- THE TOWERS EVERYBODY KNOWS, by hand, south to north as they stand
		-- along King Fahd Road, which puts them left to right the way the
		-- famous dusk photograph has them: the financial district far off on
		-- the left, Kingdom Centre in the middle, the Faisaliah on the right.
		-- Shapes and lights are in client Riyadh/Towers, measured off
		-- photographs. Real heights: Kingdom Centre 302 m, the Faisaliah 267,
		-- the PIF tower 385, Burj Rafal 308, Majdoul 244, the TV tower 170;
		-- the first two stand in front and a tenth over their size. Those of
		-- the smaller towers are judged by eye from the photographs.
		-- alongM from the start line, lateralM from the road; turnDeg swings
		-- a tower off square to the road.
		landmarks = {
			enabled = true,
			clearM = 75, -- no Olaya tower this near one of these along the road
			palette = {
				silver = Color3.fromRGB(206, 182, 162), -- Kingdom Centre's skin, gold where the low sun has it
				steel = Color3.fromRGB(122, 132, 150),
				glass = Color3.fromRGB(74, 84, 106),
				green = Color3.fromRGB(88, 122, 120),
				bronze = Color3.fromRGB(120, 78, 42), -- the Faisaliah's ball
				white = Color3.fromRGB(196, 192, 186),
				concrete = Color3.fromRGB(148, 134, 120),
				house = Color3.fromRGB(176, 146, 114),
				houseDark = Color3.fromRGB(136, 108, 84),
				redPaint = Color3.fromRGB(176, 52, 44),
				-- Lights.
				warm = Color3.fromRGB(255, 222, 160),
				cool = Color3.fromRGB(206, 230, 255),
				gold = Color3.fromRGB(255, 186, 78),
				blue = Color3.fromRGB(38, 92, 255), -- the rim of Kingdom Centre's opening
				cyan = Color3.fromRGB(48, 140, 255), -- the sail
				red = Color3.fromRGB(255, 84, 104), -- Al Anoud's cap
				violet = Color3.fromRGB(176, 84, 255),
				lamp = Color3.fromRGB(255, 150, 60), -- sodium street lamps
				beacon = Color3.fromRGB(255, 70, 60),
			},
			towers = {
				{ kind = "tv", alongM = 60, lateralM = 1560, heightM = 180, widthM = 29, depthM = 29 },
				{ kind = "faisaliah", alongM = 620, lateralM = 1480, heightM = 292, widthM = 62, depthM = 62, ballM = 27, turnDeg = 24 },
				{ kind = "frame", alongM = 790, lateralM = 1540, heightM = 96, widthM = 54, depthM = 34, turnDeg = -10 },
				{ kind = "sail", alongM = 985, lateralM = 1560, heightM = 218, widthM = 62, depthM = 26, turnDeg = 8 },
				{ kind = "kingdom", alongM = 1250, lateralM = 1470, heightM = 332, widthM = 91, depthM = 42 },
				{ kind = "anoud", alongM = 1385, lateralM = 1520, heightM = 158, widthM = 68, depthM = 34 },
				{ kind = "olaya", alongM = 1551, lateralM = 1640, heightM = 196, widthM = 38, depthM = 30, side = -1 },
				{ kind = "olaya", alongM = 1579, lateralM = 1640, heightM = 196, widthM = 38, depthM = 30, side = 1 },
				{ kind = "majdoul", alongM = 1760, lateralM = 1660, heightM = 250, widthM = 50, depthM = 34, twistDeg = 135 },
				-- KAFD, the financial district: a tight knot on its own, a gap
				-- away from the rest, the PIF tower and the pair in its middle.
				{ kind = "cut", alongM = 2010, lateralM = 1800, heightM = 118, widthM = 44, cut = 0.1, tone = "steel" },
				{ kind = "cut", alongM = 2075, lateralM = 1710, heightM = 150, widthM = 38, cut = -0.12, rake = 0.12, led = "violet" },
				{ kind = "cut", alongM = 2130, lateralM = 1830, heightM = 196, widthM = 40, cut = 0.08 },
				{ kind = "cut", alongM = 2185, lateralM = 1690, heightM = 128, widthM = 50, cut = 0.16, rake = 0.2, tone = "steel" },
				{ kind = "pif", alongM = 2260, lateralM = 1760, heightM = 390, widthM = 60, depthM = 60 },
				{ kind = "cut", alongM = 2318, lateralM = 1700, heightM = 172, widthM = 42, cut = -0.1, led = "cool" },
				{ kind = "pair", alongM = 2382, lateralM = 1790, heightM = 304, widthM = 52, depthM = 36 },
				{ kind = "cut", alongM = 2440, lateralM = 1720, heightM = 146, widthM = 46, cut = 0.12, rake = 0.15 },
				{ kind = "cut", alongM = 2505, lateralM = 1810, heightM = 188, widthM = 36, cut = -0.08, tone = "steel" },
				{ kind = "cut", alongM = 2575, lateralM = 1740, heightM = 104, widthM = 46, cut = 0.12, led = "violet" },
				{ kind = "rafal", alongM = 2920, lateralM = 1800, heightM = 308, widthM = 64, depthM = 30 },
			} :: { SkylineTower },
		},
		-- LIGHTS. The backdrop city is lit at every time of day, because a
		-- dark silhouette on the horizon is not what anyone wants to look
		-- at. Away from the sun it has the sky to itself, so this is where
		-- the map gets its glamour: LED verticals up the tower corners,
		-- lit rings round them at intervals, a lit roof edge on the blocks,
		-- a needle spire on some towers, and the window bands.
		--
		-- Neon at this distance is what survives the haze, so everything
		-- here is solid Neon (transparency 0) unless dayExtraTransparency
		-- pulls it back; at 0 the lights are what you see first.
		lights = {
			alwaysOn = true,
			dayExtraTransparency = 0,
			-- Vertical LED strips up the corners of a share of the towers,
			-- which is what reads as a modern Gulf skyline at this range.
			ledStripChance = 0.7,
			ledStripWidthM = 2.4, -- 1.5 was a hairline at 2 km
			ledStripFromFrac = 0.06, -- up the tower from the base
			ledStripToFrac = 0.97,
			ledTransparency = 0,
			-- What colour a strip, ring or spire comes in. Weights, not
			-- fractions. Mostly gold and cool white, with the odd magenta,
			-- cyan and green the way Riyadh's towers actually light up.
			ledPalette = {
				{ color = Color3.fromRGB(255, 200, 120), weight = 4 },
				{ color = Color3.fromRGB(170, 220, 255), weight = 3 },
				{ color = Color3.fromRGB(255, 90, 200), weight = 1.2 },
				{ color = Color3.fromRGB(90, 230, 255), weight = 1 },
				{ color = Color3.fromRGB(110, 255, 150), weight = 0.6 },
			},
			-- Horizontal lit rings round a share of the towers, at random
			-- floors: a box a hair wider than the body, one part each.
			ringChance = 0.35, -- 0.7 until 2026-12-25
			ringsMin = 2,
			ringsMax = 5,
			ringHeightM = 2.1,
			-- A lit line along the roof edge of a share of the blocks, so
			-- the flat tops are not dead.
			roofEdgeChance = 0.16, -- 0.75 before: every flat roof outlined
			roofEdgeColor = Color3.fromRGB(255, 206, 150),
			-- A lit needle on some towers, in the strip's colour.
			spireChance = 0, -- 0.22 until 2026-12-25: a bare stick beside the real towers
			spireHeightM = 45,
			spireWidthM = 2.2,
		},
		tierChance = 0.4,
		crownChance = 0.8,
		antennaChance = 0.35,
		antennaHeightM = 22,
		windowSegments = 2, -- per band
		-- Small lit windows on a low block, each this wide.
		blockLightsMin = 1,
		blockLightsMax = 4,
		blockLightMinM = 3,
		blockLightMaxM = 9,
		towerBandsMin = 3,
		towerBandsMax = 6,
		windowHeightM = 2.6,
		windowInsetM = 0.4,
		-- Near white, so the Neon is bright enough to bloom.
		windowColorWarm = Color3.fromRGB(255, 226, 176),
		windowColorCool = Color3.fromRGB(214, 232, 255),
		coolFraction = 0.3,
		crownColor = Color3.fromRGB(255, 200, 140),
		-- A warm mid tone rather than a dark silhouette: the haze tints it to
		-- whatever the hour calls for, and a near-black block stays near-black
		-- at golden hour, which is the wrong read. Towers lean bluer (glass).
		-- Darker than the first pass: the haze adds sky colour to everything
		-- at this range, so a mid tone came out as pale slabs.
		-- Darker again for the aura pass (86/76/70 and 52/62/86), so the lights
		-- have something to stand out from behind the haze curtains.
		-- The low city is sand-coloured concrete since 2026-12-25 (62/56/54).
		color = Color3.fromRGB(122, 102, 84),
		towerColor = Color3.fromRGB(44, 52, 70),
		colorVariation = 0.2,
		-- Fraction of tall buildings that get a red aircraft warning light.
		beaconChance = 0.7,
		beaconColor = Color3.fromRGB(255, 70, 60),
	},

	scatter = {
		enabled = true,
		seed = 776611,
		-- Real meshes from AssetRegistry when they load; the primitive
		-- stand-ins only appear if a mesh fails to load.
		useMeshes = true,
		-- Palms are planted in loose clumps so they read as planted rather
		-- than evenly generated.
		palm = {
			enabled = true,
			-- The central reservation is the signature planting: a clump
			-- every medianClumpSpacingM, jittered along and across the median,
			-- never inside medianMarginM of a kerb.
			medianEnabled = true,
			-- Sparse now: a pair every 90 m in the 8 m median, never more
			-- than medianMaxPerClump, so the strip reads as a planted
			-- divider rather than a grove.
			medianClumpSpacingM = 90,
			medianJitterM = 20,
			medianMarginM = 2.2,
			medianMaxPerClump = 2,
			-- Share of palms that are the slim palm, the rest date palms. 1:
			-- the owner wants the slim palm (Narrakin) out on the highway and
			-- the dunes and the date palm in the city (2026-12-16; an hour
			-- before it was the other way round). The draw still happens, so
			-- the placements do not move.
			varietyFraction = 1,
			-- Date palms in the median were tried on 2026-12-25 and taken out
			-- the same day ("redid the trees on the highway ... tone those
			-- changes down"), with the flat acacia and the wider clumps.
			minScale = 0.8,
			maxScale = 1.25,
			-- Outer shoulders, thinning out with distance. Denser than the
			-- first pass on request: a clump every 45 m instead of 70, up to
			-- four trees, reaching 60 m out.
			clumpSpacingM = 45, -- average distance between clumps
			clumpJitterM = 16,
			minPerClump = 2,
			maxPerClump = 4,
			spreadM = 8, -- how far members of a clump sit from its centre
			minEdgeM = 10, -- never closer than this to the road edge
			maxEdgeM = 60,
			trunkHeightM = 6.5,
			trunkWidthM = 0.42,
			leanMaxRad = 0.16, -- palms lean; a vertical pole reads as a lamp post
			frondCount = 5,
			frondLengthM = 3.2,
			frondWidthM = 0.55,
			trunkColor = Color3.fromRGB(78, 64, 46),
			frondColor = Color3.fromRGB(38, 52, 32),
		},
		-- Scrub is drawn from AssetRegistry.scrubs: five desert grass and
		-- shrub clumps plus the old bush, coloured to the same olive.
		scrub = {
			enabled = true,
			-- 9 and up to 4 a spot until 2026-12-25: green stands out on
			-- orange sand, and the owner asked for less shrub.
			spacingM = 13,
			jitterM = 4,
			clusterMin = 1, -- clumps per spot
			clusterMax = 3,
			clusterSpreadM = 3.5,
			minEdgeM = 4,
			maxEdgeM = 140,
			medianChance = 0.25, -- some low scrub in the median between clumps
			minSizeM = 0.9,
			maxSizeM = 2.4,
			color = Color3.fromRGB(104, 112, 74),
			colorVariation = 0.22,
		},
		-- Acacia-style desert trees on the verge, sparse: one every couple
		-- of hundred metres is what the Riyadh ring road actually has.
		tree = {
			enabled = true,
			spacingM = 150,
			jitterM = 60,
			chance = 0.7,
			minEdgeM = 12,
			maxEdgeM = 90,
			minScale = 1.3, -- the mesh is 4.5 m tall at 1
			maxScale = 2.1,
		},
		rock = {
			enabled = true,
			spacingM = 55,
			jitterM = 20,
			minEdgeM = 14,
			maxEdgeM = 120,
			minSizeM = 0.6,
			maxSizeM = 2.4,
			color = Color3.fromRGB(88, 80, 66),
		},
		debris = {
			enabled = true,
			spacingM = 90,
			jitterM = 25,
			minEdgeM = 3,
			maxEdgeM = 12,
			minSizeM = 0.3,
			maxSizeM = 0.9,
			color = Color3.fromRGB(100, 94, 82),
		},
		-- Sand blown onto the shoulder, banked against the outer kerb: a
		-- thin wedge every so often, the hajwala highway's signature.
		-- Cosmetic; a car running wide passes through 20 cm of it.
		-- Off since 2026-12-25 ("clean up the sides"): a wedge has a square cut
		-- end, so they read as ramps lying on the shoulder. The sand on the
		-- shoulder is painted now (Shared.RoadWearConfig, bankM).
		drift = {
			enabled = false,
			spacingM = 38,
			jitterM = 16,
			chance = 0.55,
			minLengthM = 6,
			maxLengthM = 24,
			minWidthM = 1.2,
			maxWidthM = 2.8,
			minHeightM = 0.1,
			maxHeightM = 0.28,
			color = SAND_LIGHT,
		},
		-- Density falls off with distance from the road so the near shoulder
		-- reads as maintained and the far desert as empty.
		falloffStartM = 40,
		falloffEndM = 160,
		-- Roadside artifacts: a camp every so often out past the verge, with
		-- a tent, a carpet laid out in front of it, and a couple of camels.
		artifacts = {
			enabled = true,
			seed = 90210,
			campSpacingM = 320,
			campJitterM = 120,
			campChance = 0.75,
			minEdgeM = 30,
			maxEdgeM = 110,
			camelsMin = 1,
			camelsMax = 3,
			camelSpreadM = 9,
			carpetChance = 0.85,
			carpetSizeM = Vector2.new(3, 4.2),
			-- Loose camels away from any camp, on their own.
			strayCamelSpacingM = 260,
			strayCamelChance = 0.5,
		},
	},

	-- Time of day. Pick one of the presets below; every light, colour and
	-- haze value comes from it, so sliding from golden hour to night is a
	-- one-word change here.
	timeOfDay = "goldenHour",

	-- Sun position is ClockTime plus GeographicLatitude. Roblox gives no
	-- direct azimuth control: the sun tracks east to west, and the road runs
	-- north-south along -Z, so a low evening sun automatically rakes across
	-- the asphalt from the side. Latitude tilts that path; Riyadh is 24.7.
	timesOfDay = {
		-- The default. Sun just under the horizon: the sky still carries
		-- colour, the road is comfortably readable, and it is dark enough
		-- that the street lamps and the lit windows across the city actually
		-- register instead of being washed out by daylight.
		dusk = {
			-- Sun right on the horizon. 18.2 puts it 3 degrees under and the
			-- sky goes essentially black; this keeps a warm band and a blue
			-- gradient above it while still being dark enough that the lamps
			-- and the lit windows read.
			clockTime = 17.95,
			geographicLatitude = 24.7,
			ambient = Color3.fromRGB(74, 70, 82),
			outdoorAmbient = Color3.fromRGB(96, 90, 104),
			brightness = 1.6,
			exposureCompensation = 0.05,
			colorShiftTop = Color3.fromRGB(255, 190, 138),
			colorShiftBottom = Color3.fromRGB(72, 70, 86),
			globalShadows = true,
			atmosphere = {
				density = 0.3,
				offset = 0.14,
				color = Color3.fromRGB(240, 168, 112),
				-- Decay is the colour the sky falls to away from the sun.
				-- A warm-grey decay mixed with the dusk sky reads olive; a
				-- blue one keeps the warm band low and the dome blue.
				decay = Color3.fromRGB(58, 72, 124),
				glare = 0.24,
				-- Haze smears the atmosphere Color across the whole dome, not
				-- just the horizon. Above about 1 the warm tint reaches the
				-- zenith and mixes with the blue into olive; keep it low and
				-- the warmth stays where the sun is.
				haze = 0.6,
			},
			sunRays = { enabled = true, intensity = 0.04, spread = 0.9 },
			-- Bloom makes the Neon lights glow; the threshold keeps it off lit
			-- sand and sky. A light grade adds depth to the dusk colours.
			bloom = { intensity = 0.9, size = 30, threshold = 1.05 },
			grade = { contrast = 0.06, saturation = 0.08, tint = Color3.fromRGB(255, 248, 244) },
			sky = { starCount = 1400, celestialBodiesShown = true, sunAngularSize = 12, useSkyObject = false, skybox = nil },
			lamps = { enabled = true, brightness = 2.4, rangeM = 30 },
		},
		goldenHour = {
			-- Roblox has no sun azimuth control; latitude is the only lever on
			-- it. At Riyadh's real 24.7 the sun sits exactly 90 degrees off the
			-- road, so driving down it you look at a blue sky with the sunset
			-- off-screen on both sides. 60 swings it to 127 degrees: ahead and
			-- to the left, so the warm sky is in the windscreen and every palm
			-- throws its shadow diagonally across the asphalt toward you.
			-- Measured with Lighting:GetSunDirection; see WORLD.md.
			-- Back to 17.55 at brightness 2.2 (2026-09-27): the owner had moved
			-- the hour slightly toward night (17.68, brightness 1.95, exposure
			-- -0.25, ambient 88/78/80 and 116/100/96) for the skyline's lights,
			-- then asked for it "slightly more daytime like it was before".
			-- Then, trying values live (2026-09-28), picked two hours that
			-- players now choose between in the menu: SkyConfig holds them and
			-- each client sets ClockTime, brightness and exposure over these.
			-- Keep these three equal to SkyConfig's default (Sunset: 17.68,
			-- 1.36, -0.3), so the world does not change as a client starts.
			clockTime = 17.68, -- about 3.5 degrees up
			geographicLatitude = 60,
			ambient = Color3.fromRGB(96, 84, 82),
			outdoorAmbient = Color3.fromRGB(128, 110, 100),
			brightness = 1.36,
			exposureCompensation = -0.3,
			colorShiftTop = Color3.fromRGB(255, 196, 140),
			colorShiftBottom = Color3.fromRGB(92, 82, 88),
			globalShadows = true,
			atmosphere = {
				-- 0.2, down from 0.26: at 0.26 the backdrop skyline at 1.3
				-- to 2.4 km was a grey ghost and its lights were lost; at
				-- 0.2 it reads as a lit city and the sunset side still has
				-- its warm band. Below 0.18 the horizon goes hard.
				density = 0.2,
				offset = 0.12,
				color = Color3.fromRGB(244, 176, 118),
				decay = Color3.fromRGB(80, 78, 120),
				glare = 0.32,
				haze = 0.9,
			},
			sunRays = { enabled = true, intensity = 0.05, spread = 0.9 },
			-- Bloom makes the skyline's Neon lights glow; the threshold keeps it
			-- off the lit sand and the sunset. A light grade: a touch more
			-- contrast and colour, a hint of dusk in the tint.
			bloom = { intensity = 0.85, size = 24, threshold = 1.1 },
			grade = { contrast = 0.07, saturation = 0.08, tint = Color3.fromRGB(252, 244, 246) },
			-- A painted skybox, because the procedural dome stays day-blue
			-- until the sun is on the horizon and only then goes warm. This is
			-- a photographed sunset (store 5133032250, "HD Sunset Skybox",
			-- PeZsmistic): six textures, no scripts, nothing branded. The ids
			-- are recorded in AssetRegistry.skyboxes.
			sky = {
				starCount = 200,
				celestialBodiesShown = true,
				sunAngularSize = 14,
				useSkyObject = true,
				skybox = { bk = 5133008838, dn = 5132998156, ft = 5132998362, lf = 5132998795, rt = 5132998563, up = 5132999149 },
			},
			-- Lamps on, gently. With the box heads a lit Neon slab in daylight
			-- read as a yellow sticker; under the mesh head a warm-white lens
			-- reads as a highway coming on at sunset, which is exactly the
			-- hour this is. The pools on the road are faint at this exposure.
			lamps = { enabled = true, brightness = 1.4, rangeM = 28 },
		},
		blueHour = {
			clockTime = 18.6,
			geographicLatitude = 24.7,
			ambient = Color3.fromRGB(64, 68, 88),
			outdoorAmbient = Color3.fromRGB(82, 88, 112),
			brightness = 1.5,
			exposureCompensation = 0.05,
			colorShiftTop = Color3.fromRGB(140, 150, 200),
			colorShiftBottom = Color3.fromRGB(72, 68, 78),
			globalShadows = true,
			atmosphere = {
				density = 0.38,
				offset = 0.15,
				color = Color3.fromRGB(150, 150, 180),
				decay = Color3.fromRGB(78, 84, 116),
				glare = 0.2,
				haze = 2,
			},
			sunRays = { enabled = false, intensity = 0.03, spread = 0.9 },
			bloom = { intensity = 1, size = 32, threshold = 0.95 },
			grade = { contrast = 0.06, saturation = 0.06, tint = Color3.fromRGB(246, 246, 255) },
			sky = { starCount = 900, celestialBodiesShown = true, sunAngularSize = 11, useSkyObject = false, skybox = nil },
			lamps = { enabled = true, brightness = 2, rangeM = 28 },
		},
		night = {
			clockTime = 0.4,
			geographicLatitude = 24.7,
			ambient = Color3.fromRGB(46, 52, 70),
			outdoorAmbient = Color3.fromRGB(58, 64, 86),
			brightness = 1.35,
			exposureCompensation = 0.2,
			colorShiftTop = Color3.fromRGB(60, 70, 110),
			colorShiftBottom = Color3.fromRGB(30, 34, 50),
			globalShadows = true,
			atmosphere = {
				density = 0.32,
				offset = 0.1,
				color = Color3.fromRGB(58, 62, 84),
				decay = Color3.fromRGB(26, 32, 52),
				glare = 0.15,
				haze = 1.4,
			},
			sunRays = { enabled = false, intensity = 0, spread = 1 },
			bloom = { intensity = 1.1, size = 34, threshold = 0.9 },
			grade = { contrast = 0.08, saturation = 0.04, tint = Color3.fromRGB(240, 244, 255) },
			sky = { starCount = 4200, celestialBodiesShown = false, sunAngularSize = 0, useSkyObject = false, skybox = nil },
			lamps = { enabled = true, brightness = 3.2, rangeM = 34 },
		},
	},

	-- Which object types cast shadows. Long raking shadows across the road
	-- are the single biggest realism win at golden hour, and they are also
	-- the biggest render cost, so this is a per-type switch. The road, the
	-- sand and the markings never cast: they are flat on the ground and
	-- their shadows would be invisible anyway.
	-- Measured: with barriers casting, 643 shadow casters sat in frustum at
	-- once and the frame rate fell to 15. Shadow cost scales with the number
	-- of casters, not their size, so the rule is few and tall. Lamps, gantries
	-- and palms are sparse and throw the long raking shadows across the road
	-- that make the hour read; a kilometre of barrier throws a thin strip
	-- nobody looks at, for hundreds of casters.
	shadows = {
		lamps = true,
		signage = true,
		palms = true,
		rocks = false,
		cityscape = false,
		-- The fence was 2,503 of the world's 5,515 casters (2,264 posts, 239
		-- rails), and since it moved 700 m out nobody on the road can see a
		-- post's shadow. Off for phones; true brings the post shadows back.
		fence = false,
		-- Dune life further than this from the road edge casts nothing: a
		-- camel's shadow 400 m out is a few pixels. Near the road it still
		-- throws the long golden-hour shadow. 0 = everything casts.
		sceneryReachM = 150,
	},

	-- Legacy distance fog stays off: Atmosphere does the distance fade, and
	-- fog thick enough to sell distance also hides the road edge.
	fogEnabled = false,

	-- Lighting.Technology is a place setting. A script can neither write it
	-- nor read it. ShadowMap is what these shadows are tuned for; Voxel is
	-- the mobile fallback and makes them blobby. See WORLD.md.
	technology = "ShadowMap",

	streaming = {
		enabled = true,
		-- The car covers ~240 studs a second at 240 km/h, so the target
		-- radius is roughly eight seconds of road ahead.
		targetRadius = 2048,
		minRadius = 512,
		-- The skyline is a backdrop. Persistent keeps it replicated at all
		-- times so the horizon never pops, which costs ~90 boxes of memory
		-- and nothing else.
		cityscapePersistent = true,
		-- The road itself is Persistent too, and this one is not cosmetic.
		-- The client owns its car's physics, so the suspension raycast runs
		-- against whatever the CLIENT has. A car at 240 km/h outruns the
		-- streamer, finds no road under it and falls out of the world; that
		-- is exactly what happened before this was turned on. Barriers go the
		-- same way because a barrier that has not streamed in is one the car
		-- drives straight through.
		roadPersistent = true,
		-- The median palms too: at 161 km/h with the default streaming radius
		-- none were in frustum and the reservation was bare ahead of the car.
		-- About 650 mesh pieces, always replicated.
		palmsPersistent = true,
	},

	build = {
		-- Build the scenery (terrain, fence, scatter, dune life, the city)
		-- after WorldReady instead of before it. The join waited about 18 s
		-- for a world whose spawn needs only the road, lamps, skyline,
		-- station and garage; with this on it waits for those (2026-12-16).
		deferScenery = true,
		-- While deferred, the terrain writer yields after this much work so
		-- a running server keeps its frame (1.5 s before anyone is in).
		deferredYieldSeconds = 0.015,
		-- And for the first rushSeconds, after this much: the player who
		-- started the server is still at the loading screen (src/first), and
		-- what is built by the time it lifts is there instead of arriving
		-- round them (2027-01-02, the owner: "some things spawn in later and
		-- take a while"). Turns of 0.12 s were done no sooner and held up
		-- what the server sends them.
		rushSeconds = 30,
		-- Before the far scenery: the sand this near the spawn, then nothing
		-- until the first player's loading screen has lifted (or `holdSeconds`
		-- after the spawn was ready, if nobody says so). The owner,
		-- 2027-01-02: "the loading screen is taking a while ... not everything
		-- has to load in the loading screen mainly just things you see
		-- directly from spawn ... the city, fences, etc - we wont even be able
		-- to get there for a while". All of it at once held the player's own
		-- start up from 2 s to 10 in Studio. The city goes up last.
		nearM = 250,
		holdSeconds = 8,
		rushYieldSeconds = 0.03,
		-- The terrain is worked out on this many cores' worth of workers
		-- (ReliefWorker; more than a server has is harmless, 1 is none), each
		-- writing at most workerBatch chunks a frame. A worker not heard from
		-- for workerStallSeconds is given up, and its share done without it.
		reliefWorkers = 6,
		workerBatch = 16, -- (96 froze it for 0.6 to 0.9 s a frame and was done no sooner)
		workerStallSeconds = 15,
	},

	debug = {
		-- Prints the part and estimated triangle count per system at build.
		report = true,
	},

	-- A preset is either an explicit waypoint list or a list of segment
	-- descriptors that expand into one. A waypoint is
	-- { xM, zM, widthM, bankingDeg }; RoadNetwork walks between them.
	presets = {
		-- The main highway: a 3.6 km straight from the start line to the
		-- city, with the 400 m transition pad (spawn bay and station) at
		-- 1.3 km. It was the Phase 0 test road, 2 km with the pad at 900 m;
		-- the owner asked for more road before the spawn and much more
		-- between the spawn and the city (700 m then, 1.9 km now).
		testRoad = {
			bayLengthM = 40,
			-- The pad grows with the road so its wings, and the bay on the
			-- right-hand one, stay 48 m wide.
			pad = { startM = 1300, lengthM = 400, widthM = 176 },
			-- The old road (2026-12-31, the owner: "continue the highway further
			-- (the direction away from the city) ... extend by about 80% the
			-- current length"): 0.8 x 3,600 m. `rural` above says what is on it.
			backM = 2880,
			-- 80 m: an 8 m median and two 36 m carriageways of six 6 m lanes
			-- (64 m and 4.7 m lanes, then 72 m and 5.3 m; the owner asked for
			-- wider twice, last on 2026-12-28). What goes with it: the pad above,
			-- garage.lateralM, station.lateralM, CityConfig.gateway.widthM and
			-- RoadWearConfig.widthM.
			-- The straight ends in the city's gateway roundabout; the old
			-- 30 degree curve at the end went when the city moved to where
			-- the highway points (it survives in ringRoad).
			segments = {
				-- Keep CityConfig.originM.z at -(this + 22) so the gateway
				-- roundabout stays on the road's end.
				{ kind = "straight", lengthM = 3600, widthM = 80 } :: Segment,
			},
		},
		-- A longer ring-road loop for driving rather than measuring.
		ringRoad = {
			bayLengthM = 40,
			pad = { startM = 700, lengthM = 400, widthM = 150 },
			segments = {
				{ kind = "straight", lengthM = 1400, widthM = 58 } :: Segment,
				{ kind = "curve", radiusM = 520, sweepDeg = 42, direction = -1, widthM = 58 },
				{ kind = "straight", lengthM = 900, widthM = 58 },
				{ kind = "curve", radiusM = 380, sweepDeg = 55, direction = 1, widthM = 58 },
				{ kind = "straight", lengthM = 1600, widthM = 58 },
				{ kind = "curve", radiusM = 600, sweepDeg = 38, direction = -1, widthM = 58 },
				{ kind = "straight", lengthM = 1100, widthM = 58 },
			},
		},
	},
}

export type Config = typeof(config)

return config
