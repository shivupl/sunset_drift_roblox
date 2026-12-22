--!strict
-- The store's shelf (Store; docs/superpowers/specs/2026-11-11-store-design.md).
-- The owner, 2026-11-11: "plates should be an element of the store as a
-- whole ... construct a full store for me to maximize everything and use
-- best roblox practices", from ref/STORE_DESIGN.md: a permanent, earnable
-- catalogue (the garage) beside a small shelf of drops that changes, Robux
-- for items and passes directly, nothing random paid for. TUNING.md
-- "Store" says which way to move each number.
local StoreConfig = {}

-- FOR NOW (the owner, 2026-12-18: "for now make everything purchaseable not
-- just "store" or case or vip"): while true, the garage sells every item
-- for its cash `price`: the daily case's, the Robux looks and the
-- drops off today's shelf too, but not the VIP pack's own since 2026-12-22
-- (server CosmeticsService, client GaragePanel). Must be false before launch: it lets cash buy what is
-- meant to be won, passed or paid for.
StoreConfig.sellAll = true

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
-- with 16 cash drops and 4 slots, within 7 days). Four in all, three for
-- cash and one for Robux (the owner, 2026-11-19: "make each box bigger and
-- reduce it from 6 to 4 boxes while maintaing the exact space its taking up
-- as a whole"; it was four and two). Measured with four: a cash drop is back
-- within 11 days (16 in the pool), a Robux one within 9 (5 in the pool).
StoreConfig.daily = {
	cash = 3,
	robux = 1,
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
	{ id = "set_dusk", name = "Dusk Run", items = { "paint_violet", "decal_gradient", "rims_bronze", "tail_smoked" } }, -- Bronze since Champagne became the VIP pack's (2026-12-22)
	{ id = "set_blackout", name = "Blackout", items = { "paint_black", "finish_matte", "rims_gunmetal", "tint_limo" } }, -- Gunmetal rims since Gloss Black was removed (2026-12-18); the builder's swap, the darkest rim left
	{ id = "set_gold", name = "Desert Gold", items = { "paint_gold", "rims_gold", "decal_tarat", "head_amber" } },
	{ id = "set_exclusive", name = "Lagoon Night", items = { "paint_lagoon", "rims_rosegold", "head_violet", "decal_blaze" }, robux = 199, productId = 0 },
	{ id = "set_ice", name = "Ice", items = { "paint_pearl", "rims_white", "head_ice", "flame_crackle" } }, -- Crackle (blue at its core) since Blue Flame became the VIP pack's (2026-12-22)
} :: { Set }

-- Robux prices come from this ladder and nowhere else (STORE_DESIGN.md
-- "a clean ladder"): 49 a small look (lamps, strips), 99 a paint or rims,
-- 199 a set. Store.spec holds every Robux item and set to it.
StoreConfig.robuxLadder = { 49, 99, 199, 399, 799 }

-- Drops a player may star to be told when they are back. Up: a longer
-- list on the profile (ids, a few bytes each).
StoreConfig.wishlistMax = 12

-- Remote calls a player may make per second (ShopAction is ShopConfig's).
StoreConfig.seenPerSecond = 2

return StoreConfig
