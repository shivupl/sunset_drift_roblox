--!strict
-- The store's shelf (Store; docs/superpowers/specs/2026-11-11-store-design.md).
-- The owner, 2026-11-11: "plates should be an element of the store as a
-- whole ... construct a full store for me to maximize everything and use
-- best roblox practices", from ref/STORE_DESIGN.md: a permanent, earnable
-- catalogue (the garage) beside a small shelf of drops that changes, Robux
-- for items and passes directly, nothing random paid for. TUNING.md
-- "Store" says which way to move each number.
local StoreConfig = {}

-- When the shelf changes: every day at `hour` on the clock `utcOffsetHours`
-- from UTC (19:00 in Riyadh, the players' evening, when most of them are
-- on; the daily case turns at Riyadh's midnight, CaseConfig). Later: the
-- new shelf lands later in the evening.
StoreConfig.reset = {
	utcOffsetHours = 3,
	hour = 19,
}

-- A drop bought this long after its day ended still goes through: the
-- buyer was looking at it when the clock turned. Up: more forgiving, and
-- yesterday's shelf is sellable that much longer.
StoreConfig.graceSeconds = 60

-- Drops on TODAY's shelf: `cash` of the cash drops and `robux` of the
-- Robux items, a day. STORE_DESIGN.md: "4-6 drops, a mix". Up: more to
-- look at each day, and every drop comes back sooner (Store.returnsWithin:
-- with 16 cash drops and 4 slots, within 7 days).
StoreConfig.daily = {
	cash = 4,
	robux = 2,
}

-- Shuffles the rotation. Changing it re-deals every day's shelf from now
-- on: only before launch, or players' "back in N days" moves under them.
StoreConfig.seed = 20261111

-- A set of cash items costs the sum of the parts you do not own yet, this
-- much off (STORE_DESIGN.md: "30-40% below the sum of its parts"),
-- rounded down to 100. Up: sets are cheaper, single drops matter less.
StoreConfig.setDiscount = 0.35

-- One featured set a week, in this order, each for seven store days from
-- Thursday's reset (the evening the Gulf's weekend starts). A cash set
-- holds cash items and is paid in cash; a Robux set holds Robux items
-- and has one product (`robux` on the ladder below, `productId` 0 until
-- made: skipped in a live game, test-bought in Studio). Item ids are
-- CosmeticsConfig's.
export type Set = { id: string, name: string, items: { string }, robux: number?, productId: number? }
StoreConfig.sets = {
	{ id = "set_dusk", name = "Dusk Run", items = { "paint_violet", "decal_gradient", "rims_champagne", "tail_smoked" } },
	{ id = "set_blackout", name = "Blackout", items = { "paint_black", "finish_matte", "rims_black", "tint_limo" } },
	{ id = "set_gold", name = "Desert Gold", items = { "paint_gold", "rims_gold", "decal_tarat", "head_amber" } },
	{ id = "set_exclusive", name = "Lagoon Night", items = { "paint_lagoon", "rims_rosegold", "head_violet", "decal_blaze" }, robux = 199, productId = 0 },
	{ id = "set_ice", name = "Ice", items = { "paint_pearl", "rims_white", "head_ice", "flame_blue" } },
} :: { Set }

-- Robux prices come from this ladder and nowhere else (STORE_DESIGN.md
-- "a clean ladder"): 49 a small look (lamps, strips), 99 a paint or rims,
-- 199 a set. Store.spec holds every Robux item and set to it.
StoreConfig.robuxLadder = { 49, 99, 199, 399, 799 }

-- Drops a player may star to be told when they are back. Up: a longer
-- list on the profile (ids, a few bytes each).
StoreConfig.wishlistMax = 12

-- The store's stage: your own car wearing the thing picked (the owner,
-- 2026-11-11, "work more on the UI as a whole including garage, store";
-- ref/garage-store-presentation.md rule 1, "The car is the hero"). Until
-- then the stage showed the item as a flat disc. The car you are driving
-- is copied into a picture frame on the stage with the item (or every
-- part of a set) put on over your saved look; nothing is sent anywhere.
-- With no car out, or for a kind the frame cannot show, the stage keeps
-- the flat picture.
--   fovDeg: the lens. Narrow flatters a car (ref §4.3: 35 to 45); wider
--     bends it.
--   margin: the room round the car at the whole-car framing; up is smaller.
--   spinDegPerSec: the whole-car framing turns round the car this fast (ref
--     §4.4: 7). 0 holds it still. Close views never turn.
--   ambient / light / lightDirection: the frame's own lighting (it has no
--     lamps: one flat fill and one direction). Near white, so a paint reads
--     as its own colour: under the garage's warm lens colour a white car
--     came out cream (seen 2026-11-11).
--   views: where the camera sits. yawDeg round from the nose toward the
--     car's right (0 nose on, 90 its right side, 180 the tail), pitchDeg
--     up. With no `aim` it is the whole car, fitted to the frame, and
--     `distance` multiplies that (1: just fits). With an `aim` (a point in
--     the car's box as fractions: x -1 left to 1 right, y 0 bottom to 1
--     top, z -1 tail to 1 nose) it is a close view, and `distance` is car
--     lengths from that point, whatever the frame's shape.
--   show: the view for each kind of item. A kind not listed keeps the flat
--     picture: flames and tyres (nothing to see on a still car), and tint
--     and sun strips, which the frame draws too faintly to tell apart
--     (glass comes out far clearer than in the world; tried 2026-11-11).
export type StageView = { yawDeg: number, pitchDeg: number, distance: number, aim: { x: number, y: number, z: number }?, spins: boolean? }
StoreConfig.carStage = {
	fovDeg = 35,
	margin = 1.04,
	spinDegPerSec = 7,
	ambient = Color3.fromRGB(140, 140, 146),
	light = Color3.fromRGB(255, 250, 242),
	lightDirection = Vector3.new(-0.5, -1, -0.6),
	views = {
		car = { yawDeg = 38, pitchDeg = 11, distance = 1, spins = true },
		wheel = { yawDeg = 62, pitchDeg = 5, distance = 0.8, aim = { x = 1, y = 0.22, z = 0.6 } },
		head = { yawDeg = 28, pitchDeg = 8, distance = 0.8, aim = { x = 0.5, y = 0.5, z = 1 } },
		tail = { yawDeg = 152, pitchDeg = 8, distance = 0.8, aim = { x = 0.5, y = 0.55, z = -1 } },
		rear = { yawDeg = 165, pitchDeg = 6, distance = 0.9, aim = { x = 0, y = 0.3, z = -1 } },
	} :: { [string]: StageView },
	show = {
		paint = "car",
		finish = "car",
		rims = "wheel",
		head = "head",
		tail = "tail",
		exhaust = "rear",
	} :: { [string]: string },
	-- A set shows the whole car, every part on.
	setView = "car",
}

-- Remote calls a player may make per second (ShopAction is ShopConfig's).
StoreConfig.seenPerSecond = 2

return StoreConfig
