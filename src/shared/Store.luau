--!strict
-- The store's rotation, pure (StoreConfig; Store.spec;
-- docs/superpowers/specs/2026-11-11-store-design.md). The client draws
-- today's shelf from it and the server checks a purchase against it, so
-- both read the same shelf, and every server shows the same one: it comes
-- from the clock and StoreConfig.seed alone, nothing stored.
--
--   * A store day runs from the reset hour to the next (Store.day); a
--     store week is seven of them, from Thursday's reset.
--   * Each kind of drop ("cash": items with `drop`; "robux": items with a
--     Robux price) has a pool. The pool is dealt in cycles: shuffled once
--     per cycle and handed out a day's slots at a time, so every drop is
--     on the shelf at least once a cycle and is back within two cycles
--     less a day (Store.returnsWithin, the rule the store shows).
--   * A Robux item or set with no product yet (productId 0) is not offered
--     in a live game; in Studio it is, to be test-bought.
local RunService = game:GetService("RunService")
local StoreConfig = require(script.Parent.StoreConfig)
local CosmeticsConfig = require(script.Parent.CosmeticsConfig)

local Store = {}

export type Kind = "cash" | "robux"
export type Source = "permanent" | "drop" | "robux" | "case" | "vip"

local DAY = 86400

local function inStudio(studio: boolean?): boolean
	if studio == nil then
		return RunService:IsStudio()
	end
	return studio
end

-- Seconds since the epoch, moved so a store day starts at 0 mod DAY.
local function shifted(unixTime: number): number
	return unixTime + (StoreConfig.reset.utcOffsetHours - StoreConfig.reset.hour) * 3600
end

-- The store day a moment is in.
function Store.day(unixTime: number): number
	return math.floor(shifted(unixTime) / DAY)
end

-- Seconds until the shelf changes.
function Store.untilReset(unixTime: number): number
	return DAY - shifted(unixTime) % DAY
end

-- The store week a moment is in: seven store days. Day 0 began on a
-- Thursday (1 January 1970), so weeks turn at Thursday's reset.
function Store.week(unixTime: number): number
	return Store.day(unixTime) // 7
end

-- Seconds until the featured set changes.
function Store.untilWeek(unixTime: number): number
	return (6 - Store.day(unixTime) % 7) * DAY + Store.untilReset(unixTime)
end

-- Where an item is sold: the garage's catalogue always ("permanent"), the
-- store's shelf on its days for cash ("drop") or Robux ("robux"), or not
-- sold at all (the daily case's, the VIP pass's).
function Store.source(item: CosmeticsConfig.Item): Source
	if item.caseOnly then
		return "case"
	elseif item.vipOnly then
		return "vip"
	elseif item.robux then
		return "robux"
	elseif item.drop then
		return "drop"
	end
	return "permanent"
end

-- Whether a Robux item can be offered: its product exists, or this is
-- Studio (where it is test-bought).
function Store.sellable(item: CosmeticsConfig.Item, studio: boolean?): boolean
	if item.robux == nil then
		return true
	end
	return (item.productId or 0) ~= 0 or inStudio(studio)
end

local pools: { [string]: { string } } = {}

-- The drops of a kind, sorted by id.
function Store.pool(kind: Kind, studio: boolean?): { string }
	local st = inStudio(studio)
	local cacheKey = kind .. (if st then "|s" else "|l")
	local cached = pools[cacheKey]
	if cached then
		return cached
	end
	local out: { string } = {}
	for _, item in CosmeticsConfig.items do
		local src = Store.source(item)
		if (kind == "cash" and src == "drop") or (kind == "robux" and src == "robux" and Store.sellable(item, st)) then
			table.insert(out, item.id)
		end
	end
	table.sort(out)
	pools[cacheKey] = out
	return out
end

local function slotsOf(kind: Kind): number
	return math.max(if kind == "cash" then StoreConfig.daily.cash else StoreConfig.daily.robux, 0)
end

-- Days in one deal of a kind's pool.
local function cycleDays(n: number, slots: number): number
	return math.ceil(n / slots)
end

-- A kind's shelf on a store day: up to its slots, never the same drop
-- twice in a day. A pool no bigger than the slots is all on the shelf,
-- every day.
function Store.stock(kind: Kind, day: number, studio: boolean?): { string }
	local pool = Store.pool(kind, studio)
	local n, slots = #pool, slotsOf(kind)
	if n == 0 or slots == 0 then
		return {}
	end
	if n <= slots then
		return table.clone(pool)
	end
	local cycle = cycleDays(n, slots)
	local dealt = table.clone(pool)
	-- One shuffle per cycle; the kind's own stream, so the two shelves do
	-- not move together.
	local rng = Random.new(StoreConfig.seed + (day // cycle) * 7919 + (if kind == "cash" then 0 else 104729))
	for i = n, 2, -1 do
		local j = rng:NextInteger(1, i)
		dealt[i], dealt[j] = dealt[j], dealt[i]
	end
	local out: { string } = {}
	local first = (day % cycle) * slots
	for k = 0, slots - 1 do
		-- The last day of a deal wraps to its start to fill the shelf.
		table.insert(out, dealt[(first + k) % n + 1])
	end
	return out
end

-- Today's whole shelf: the cash drops, then the Robux ones.
function Store.drops(day: number, studio: boolean?): { string }
	local out = Store.stock("cash", day, studio)
	for _, id in Store.stock("robux", day, studio) do
		table.insert(out, id)
	end
	return out
end

-- A drop off the shelf is back within this many days (0: it never
-- leaves). Shown in the store; Store.spec holds the rotation to it.
function Store.returnsWithin(kind: Kind, studio: boolean?): number
	local n, slots = #Store.pool(kind, studio), slotsOf(kind)
	if n == 0 or slots == 0 or n <= slots then
		return 0
	end
	return 2 * cycleDays(n, slots) - 1
end

local function kindOf(item: CosmeticsConfig.Item): Kind?
	local src = Store.source(item)
	if src == "drop" then
		return "cash"
	elseif src == "robux" then
		return "robux"
	end
	return nil
end

-- Whether a drop is on the shelf at a moment: today's, or the day
-- before's for StoreConfig.graceSeconds after the reset.
function Store.inStock(id: string, unixTime: number, studio: boolean?): boolean
	local item = CosmeticsConfig.find(id)
	local kind: Kind? = if item then kindOf(item) else nil
	if not item or not kind then
		return false
	end
	local day = Store.day(unixTime)
	if table.find(Store.stock(kind :: Kind, day, studio), id) then
		return true
	end
	local sinceReset = DAY - Store.untilReset(unixTime)
	return sinceReset < StoreConfig.graceSeconds and table.find(Store.stock(kind :: Kind, day - 1, studio), id) ~= nil
end

-- Days until a drop not on today's shelf is next on it (nil: not a drop,
-- or it never comes; 0: today).
function Store.daysUntil(id: string, unixTime: number, studio: boolean?): number?
	local item = CosmeticsConfig.find(id)
	local kind: Kind? = if item then kindOf(item) else nil
	if not item or not kind then
		return nil
	end
	local day = Store.day(unixTime)
	for ahead = 0, math.max(Store.returnsWithin(kind :: Kind, studio), 0) do
		if table.find(Store.stock(kind :: Kind, day + ahead, studio), id) then
			return ahead
		end
	end
	return nil
end

-- The sets that can be featured: a Robux set needs its product (or Studio).
function Store.sets(studio: boolean?): { StoreConfig.Set }
	local st = inStudio(studio)
	local out: { StoreConfig.Set } = {}
	for _, set in StoreConfig.sets do
		if set.robux == nil or (set.productId or 0) ~= 0 or st then
			table.insert(out, set)
		end
	end
	return out
end

function Store.set(id: string): StoreConfig.Set?
	for _, set in StoreConfig.sets do
		if set.id == id then
			return set
		end
	end
	return nil
end

-- The set featured in a store week: each in turn.
function Store.featured(week: number, studio: boolean?): StoreConfig.Set?
	local sets = Store.sets(studio)
	if #sets == 0 then
		return nil
	end
	return sets[week % #sets + 1]
end

-- Whether a set is the featured one at a moment (last week's for the
-- grace after the reset that turned the week).
function Store.setFeatured(id: string, unixTime: number, studio: boolean?): boolean
	local now = Store.featured(Store.week(unixTime), studio)
	if now and now.id == id then
		return true
	end
	local before = Store.featured(Store.week(unixTime - StoreConfig.graceSeconds), studio)
	return before ~= nil and before.id == id
end

-- The parts of a set a player does not own yet.
function Store.setMissing(set: StoreConfig.Set, owns: (id: string) -> boolean): { string }
	local out: { string } = {}
	for _, id in set.items do
		if CosmeticsConfig.find(id) and not owns(id) then
			table.insert(out, id)
		end
	end
	return out
end

-- A cash set's price for a player: the parts missing, StoreConfig's
-- setDiscount off, rounded down to 100 (0 with all of it owned).
function Store.setPrice(set: StoreConfig.Set, owns: (id: string) -> boolean): number
	local sum = 0
	for _, id in Store.setMissing(set, owns) do
		local item = CosmeticsConfig.find(id)
		if item then
			sum += item.price
		end
	end
	return math.floor(sum * (1 - StoreConfig.setDiscount) / 100) * 100
end

-- What a developer product stands for: a Robux item, or a Robux set.
function Store.product(productId: number): { kind: "item" | "set", id: string, items: { string } }?
	if productId == 0 then
		return nil
	end
	for _, item in CosmeticsConfig.items do
		if item.robux and item.productId == productId then
			return { kind = "item", id = item.id, items = { item.id } }
		end
	end
	for _, set in StoreConfig.sets do
		if set.robux and set.productId == productId then
			return { kind = "set", id = set.id, items = table.clone(set.items) }
		end
	end
	return nil
end

return Store
