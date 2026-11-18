--!strict
-- The daily case opened on the workbench (client CaseBench): the owner's pick
-- of 2026-11-17, concept case_A_bench ("can you make this animation exactly
-- ... 1:1"): the red toolbox on a worn bench under one pendant lamp in a dim
-- brick workshop; it jolts, its latches flip and dust lifts off the bench;
-- the lid is thrown open and light in the tier's colour falls up the lid and
-- tints the room; the item rises out on a shop cloth and stands on the
-- bench, a glass card beside it with its name, its tier, EQUIP and COLLECT.
--
-- The set is built on this client alone, far above the map, closed on every
-- side so the world's sun stays out (under ShadowMap only the lamp shapes
-- it). Studs throughout; the origin is the bench top under the toolbox's
-- middle, the camera looking along -Z, +X to its right.
local CaseBenchConfig = {}

-- Where the set stands (studs, world): far above anything built.
CaseBenchConfig.origin = Vector3.new(0, 1400, 0)

-- Every set number below is drawn this many times larger. Under the place's
-- ShadowMap a lamp lights in 4-stud cells: at true size the half-metre box
-- was a handful of cells, its bench black under its own lamp and its front
-- lit flat (seen in Studio, 2026-11-17). At four times, the box is two
-- dozen studs long and the lamp's pool falls smoothly across it. (A light's
-- range stops at 60 studs, so the walls are lit by lamps of their own.)
CaseBenchConfig.scale = 4

-- The LocalPlayer attribute that picks how the case opens: "bench" (this),
-- or "card" (the sealed box drawn on CASE's stage and the reveal card, as
-- it was before 2026-11-17; kept switchable, the owner's rule of keeping
-- earlier looks).
CaseBenchConfig.ATTRIBUTE = "CaseLook"

-- The surfaces, generated from the concept on nano-banana-2.1
-- (tools/concepts/case_bench_tex_jobs.json; assets/generated/ui/case_bench):
-- an image and the set studs one copy of it covers. The flat red box read
-- as a toy beside the concept's worn one.
--   box     worn red enamel, scuffed and chipped
--   bench   four weathered planks across one copy (a plank ~12 cm)
--   brick   eight courses, three bricks across
--   cloth   the dark shop rag
CaseBenchConfig.textures = {
	-- (tint: the paint a step darker; under the key light it read as a
	-- toy's orange.)
	box = { image = "rbxassetid://119922223322165", tile = 3, tint = Color3.fromRGB(140, 112, 108) },
	bench = { image = "rbxassetid://98604956567023", tile = 6 },
	brick = { image = "rbxassetid://93199230796700", tile = 7 },
	cloth = { image = "rbxassetid://85792666485983", tile = 3 },
}

-- Models made with Studio's mesh generator (2026-11-17; the part-built box,
-- lamp and rags read as blocks beside the concept): each a mesh and its
-- texture, its size and its middle as generated (studs; the toolbox's front
-- faces -Z, so it is turned round to face the camera). The box is drawn to
-- `box.length`; the lamp to `lamp.shadeSize`. If a mesh cannot be had, the
-- part-built one stands in.
--   drape   a cloth hanging straight, over the box's front wall
--   rag     a rag lying in folds: over the box's contents, and spread on
--           the bench under the item
CaseBenchConfig.meshes = {
	body = { mesh = "rbxassetid://71432870592551", tex = "rbxassetid://72072720919438", size = Vector3.new(21.711, 6.839, 10.062), at = Vector3.new(0, 3.419, 0.148) },
	lid = { mesh = "rbxassetid://71357916949305", tex = "rbxassetid://113031007977703", size = Vector3.new(21.727, 2.811, 10.107), at = Vector3.new(0, 8.028, 0.146) },
	handle = { mesh = "rbxassetid://73620558463619", tex = "rbxassetid://129233933801897", size = Vector3.new(7.886, 3.147, 1.715), at = Vector3.new(-0.016, 10.785, 0.133) },
	latchL = { mesh = "rbxassetid://117618052336328", tex = "rbxassetid://74469302361117", size = Vector3.new(1.78, 3.671, 0.974), at = Vector3.new(-6.61, 6.487, -4.709) },
	latchR = { mesh = "rbxassetid://121049737732209", tex = "rbxassetid://81857941278781", size = Vector3.new(1.816, 3.664, 0.981), at = Vector3.new(6.612, 6.489, -4.71) },
	shade = { mesh = "rbxassetid://111519206145669", tex = "rbxassetid://81525084780327", size = Vector3.new(7.665, 4.959, 7.681), at = Vector3.new(0, 4.52, 0) },
	bulb = { mesh = "rbxassetid://114613837561272", tex = "rbxassetid://116654434468725", size = Vector3.new(2.17, 2.7, 2.181), at = Vector3.new(0, 1.35, 0) },
	-- (skin: drawn with the generated rag texture of the concept's dark
	-- cloth instead of their own, which read as grey card.)
	drape = { mesh = "rbxassetid://123059915196703", tex = "rbxassetid://84671084384079", skin = "rbxassetid://85792666485983", size = Vector3.new(8.042, 8, 0.546), at = Vector3.zero },
	rag = { mesh = "rbxassetid://134836930132421", tex = "rbxassetid://134257082348723", skin = "rbxassetid://85792666485983", size = Vector3.new(10.414, 2, 10.356), at = Vector3.zero },
}

-- The room. Sized from the concept: the bench a little under a metre, the
-- toolbox half a metre long (6 studs), the back wall about three metres off.
CaseBenchConfig.room = {
	floorY = -11, -- the floor, under the bench top
	ceilingY = 30,
	backZ = -38,
	frontZ = 30, -- behind the camera
	leftX = -44,
	rightX = 34,
	-- The brick, seen dim and out of focus (concept frame 1: a dark warm red
	-- brown, violet in the shade).
	brick = Color3.fromRGB(92, 56, 52),
	ceiling = Color3.fromRGB(30, 26, 30),
	floor = Color3.fromRGB(44, 40, 42),
	-- The dark steel of the shelving, the pegboard's brown, the boxes on
	-- the shelves, the tool chest, the corner's column.
	steel = Color3.fromRGB(46, 46, 52),
	peg = Color3.fromRGB(70, 54, 44),
	card = Color3.fromRGB(128, 98, 70),
	chest = Color3.fromRGB(34, 34, 40),
	column = Color3.fromRGB(24, 22, 26),
}

-- The workbench: a thick top of worn planks running across the frame.
CaseBenchConfig.bench = {
	left = -26,
	right = 22,
	back = -6,
	front = 6,
	thick = 1.1,
	top = Color3.fromRGB(116, 84, 58),
	leg = Color3.fromRGB(40, 32, 28),
}

-- The toolbox: a red hip-lidded steel box, two latches, a handle on top.
--   length, height, depth   the body; wall its sheet's thickness
--   lip, crown   the lid's straight band and its sloped crown over it
--   red, inside, steel   colours: the concept's worn red, the dark inside,
--             the latches' and the handle's steel
CaseBenchConfig.box = {
	length = 6,
	height = 2.4,
	depth = 2.6,
	wall = 0.12,
	lip = 0.38,
	crown = 0.55,
	red = Color3.fromRGB(168, 40, 32),
	inside = Color3.fromRGB(62, 22, 20),
	-- Cool steel: under the warm lamp a warm grey read as brass.
	steel = Color3.fromRGB(150, 152, 160),
	handle = Color3.fromRGB(86, 82, 80),
	-- How far the lid goes (degrees back past upright is more than 90).
	openDeg = 116,
	-- Latches: across from the middle, and how far each flips out.
	latchX = 1.75,
	latchDeg = 150,
}

-- The shop cloth: a dark rag over the contents and over the front wall, and
-- the one the item stands on, spread on the bench in front.
CaseBenchConfig.cloth = {
	color = Color3.fromRGB(58, 50, 44),
	spread = Vector3.new(6.2, 0.06, 4.6),
	spreadAt = Vector3.new(2.4, 0.03, 3.3),
	spreadYawDeg = -8,
}

-- What the case gave, standing on the bench: a panel (a painted metal one
-- for a paint; for anything else, a steel plate with the item's picture).
--   size        the panel's face (studs) and its sheet
--   at, yawDeg, leanDeg   where it stands at the end and its turn
--   reflect     how much a painted panel reflects (the concept's gloss)
--   streak      the gloss streak painted across it: how bright
CaseBenchConfig.item = {
	size = Vector3.new(3.8, 3.4, 0.26),
	at = Vector3.new(2.3, 0, 3.1),
	yawDeg = -22,
	leanDeg = 7,
	reflect = 0.22,
	streak = 0.55,
	plate = Color3.fromRGB(70, 66, 74),
}

-- The lamp: a dark metal shade on a cord, its bulb, and the light it casts.
CaseBenchConfig.lamp = {
	-- The shade's mouth: low over the box, as the concept hangs it (just
	-- above the box in frames 1 and 2, its shade an eighth of the width).
	at = Vector3.new(0.3, 6.7, -1.6),
	shadeSize = Vector3.new(3, 1.2, 3),
	shade = Color3.fromRGB(38, 36, 40),
	bulb = Color3.fromRGB(255, 214, 160),
	light = Color3.fromRGB(255, 196, 140),
	-- Low: the sun through the ceiling lights the bench (CaseBenchConfig.sun);
	-- a lamp builds up over seconds under ShadowMap, so a strong one
	-- brightened the scene visibly as it played (at 22 it also burned the
	-- box out; Studio, 2026-11-17).
	brightness = 4,
	range = 34,
	angle = 84,
	-- A little of it on the walls (the concept's room is dim, not black).
	fill = 0.22,
	fillRange = 60,
	-- The swing a jolt gives it: degrees, per second, how fast it dies.
	swingDeg = 4,
	swingHz = 0.55,
	swingDecay = 0.9,
}

-- The sun is the key light, through an opening in the ceiling the camera
-- never sees. Under the place's ShadowMap a lamp's light builds up over many
-- frames: at Studio's 15 fps the lamp's pool took twenty seconds to come
-- onto the bench, where the whole scene lasts six (2026-11-17). The sun is
-- drawn at once, with real shadows.
--   toward      the way to the sun (world), high and a little in front of
--               and right of the box, so its face is lit and its shadow
--               falls behind it, as the concept's
--   clockTime, latitude   what puts the sun there (found by a sweep in
--               Studio: exact to four places)
--   brightness, color     how strong and how warm (Lighting.Brightness,
--               ColorShift_Top)
--   hole        the opening (set studs across x and z), placed so the sun
--               through it lands round `pool` on the bench
CaseBenchConfig.sun = {
	toward = Vector3.new(0.221, 0.922, 0.317),
	clockTime = 11.1,
	latitude = 42,
	brightness = 1.6,
	color = Color3.fromRGB(255, 220, 186),
	hole = Vector2.new(17, 12),
	pool = Vector3.new(0.8, 0, 0.6),
}

-- The key: an unseen lamp above and in front of the box, as the concept
-- lights the box's face and the bench before it (its pendant hangs behind
-- the box, which alone shadowed the bench in front black). Where it is and
-- what it looks at (set studs).
CaseBenchConfig.key = {
	at = Vector3.new(1.5, 7.5, 5.5),
	look = Vector3.new(0, 1, 0),
	color = Color3.fromRGB(255, 200, 150),
	-- (A fill now: the sun is the key.)
	brightness = 1.2,
	angle = 90,
}

-- The walls' own dim light (the lamp's reach stops short of them): warm
-- pools along the back wall and the right corner, as the concept's room
-- shows its shelves in the dark.
CaseBenchConfig.wash = {
	color = Color3.fromRGB(255, 186, 140),
	brightness = 1.1,
	at = {
		Vector3.new(-26, 8, -30),
		Vector3.new(-8, 10, -31),
		Vector3.new(12, 8, -30),
		Vector3.new(26, 6, -22),
	},
}

-- The tier's light painted on the open lid's inside (seen at once, where
-- the lamps inside take seconds): how solid at its strongest.
CaseBenchConfig.lidPaint = 0.6

-- The light from inside the opened box, in the tier's colour; how far up
-- the wall it reaches; the room's grading pulled toward the tier.
CaseBenchConfig.glow = {
	-- Bright enough to win over the lamp on the lid's inside (at 3.5 the
	-- lid stayed plain red); a second light stands just before the open
	-- lid's face.
	-- Low: a lamp in the box leaks through its thin walls and turned the
	-- box and the bench pink at 4 (the lid's paint carries the colour).
	brightness = 1.5,
	lid = 0,
	lidAt = Vector3.new(0, 4.2, 0.6),
	range = 14,
	-- The room's share: a light near the back wall (the concept's walls
	-- turn violet, its bench stays brown), and the grading's pull (0.22
	-- turned the whole frame pink).
	room = 0.8,
	roomRange = 46,
	roomAt = Vector3.new(0, 10, -26),
	tint = 0.05,
}

-- The room's light while the bench is up (restored after).
CaseBenchConfig.env = {
	ambient = Color3.fromRGB(56, 44, 56),
	-- (Faces that see the sky through the ceiling's opening take this.)
	outdoorAmbient = Color3.fromRGB(26, 22, 30),
	-- The world's -0.3 left the room murky.
	exposure = 0.1,
	diffuse = 0.1,
	specular = 0.7,
	-- Cooler and quieter than the sun's warm pool alone: side by side the
	-- concept's frames are muted with a violet-grey air, ours were orange.
	contrast = 0.14,
	saturation = -0.18,
	tint = Color3.fromRGB(236, 230, 248),
	-- (At 1.6 the lit box's edges haloed red.)
	bloom = { intensity = 0.5, size = 24, threshold = 2.2 },
	-- Depth of field: the box sharp, the wall soft (the concept's).
	focusRadius = 7,
	farIntensity = 0.55,
	-- A long lens, as the concept's: at 40 and close the box read tall and
	-- near; at 30 from further off it is long and low.
	fov = 30,
}

-- The camera's beats: where the eye is and what it looks at (studs from the
-- origin), each held from its time. Between them it eases.
--   still    frame 1: low and close, the box on its bench
--   push     frame 2: pushed in as it jolts
--   open     frame 3: risen a little to look into the open box
--   payoff   frame 4: back and to the right, the box and the item on the
--            left, the card on the right
CaseBenchConfig.camera = {
	-- (From the right of the box's middle: the concept sees its right end
	-- and the bench's edge running across the frame.)
	still = { eye = Vector3.new(6.2, 6.0, 16.2), look = Vector3.new(0, 3.3, 0) },
	push = { eye = Vector3.new(3.6, 5.0, 13.2), look = Vector3.new(0.2, 2.7, 0) },
	-- (Closer than first tried: the box was a quarter of the width; the
	-- concept's open box is over two fifths.)
	open = { eye = Vector3.new(1.6, 6.4, 14.2), look = Vector3.new(0.2, 2.9, -0.4) },
	payoff = { eye = Vector3.new(8.2, 5.6, 17.4), look = Vector3.new(4.6, 2.6, 0.5) },
	-- The shake a jolt gives the camera (studs) and how fast it dies.
	shake = 0.08,
	shakeDecay = 9,
}

-- Seconds. A jolt each `joltEvery` from `firstJolt`, as many as the tier
-- says (more for better: the wait is longer the better it is); then the
-- latches, then the lid; the item rises and stands; the card comes.
CaseBenchConfig.time = {
	fadeIn = 0.35,
	firstJolt = 0.9,
	joltEvery = 0.6,
	jolts = { common = 1, uncommon = 1, rare = 2, epic = 2, legendary = 3 },
	joltHop = 0.28, -- studs the box leaves the bench
	joltSeconds = 0.26,
	latchAfter = 0.35, -- after the last jolt
	latchGap = 0.1,
	latchSeconds = 0.16,
	lidAfter = 0.35, -- after the second latch
	lidSeconds = 0.42,
	-- After the lid: long enough to hold the concept's frame 3, the lid
	-- back and the light up the lid, before anything rises.
	riseAfter = 0.9,
	riseSeconds = 1.0,
	cardAfter = 0.25, -- after the item stands
	cardSeconds = 0.4,
	fadeOut = 0.25,
}

return CaseBenchConfig
