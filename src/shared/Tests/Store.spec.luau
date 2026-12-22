--!strict
-- The store's rotation (Store, StoreConfig; docs/superpowers/specs/2026-11-11-store-design.md):
-- the same stock on every server for a day, every drop back within the
-- published rule, nothing unsellable on the shelf, and a set's price.
local Shared = script.Parent.Parent
local Store = require(Shared.Store)
local StoreConfig = require(Shared.StoreConfig)
local CosmeticsConfig = require(Shared.CosmeticsConfig)
local Tests = require(script.Parent)
type T = Tests.T

local DAY = 86400
local KINDS = { "cash", "robux" }

return function(t: T)
	-- The day turns at the reset hour in the reset offset (19:00 in Riyadh
	-- is 16:00 UTC).
	local resetUtc = (StoreConfig.reset.hour - StoreConfig.reset.utcOffsetHours) * 3600
	local base = 20000 * DAY
	t.eq(Store.day(base + resetUtc), Store.day(base + resetUtc - 1) + 1, "day: turns at the reset hour")
	t.eq(Store.day(base + resetUtc), Store.day(base + resetUtc + DAY - 1), "day: lasts a day")
	t.eq(Store.untilReset(base + resetUtc), DAY, "day: a whole day left at the reset")
	t.eq(Store.untilReset(base + resetUtc + DAY - 5), 5, "day: five seconds left")
	t.eq(Store.week(base + resetUtc), Store.day(base + resetUtc) // 7, "week: seven store days")
	local w = Store.week(base)
	t.ok(Store.untilWeek(base) > 0 and Store.untilWeek(base) <= 7 * DAY, "week: the time left is within a week")
	t.eq(Store.week(base + Store.untilWeek(base)), w + 1, "week: turns when its time is up")

	for _, studio in { true, false } do
		local tag = if studio then "studio" else "live"
		for _, kindName in KINDS do
			-- (The checker widens the literal union across the require.)
			local kind: any = kindName
			local pool = Store.pool(kind, studio)
			local slots = (StoreConfig.daily :: any)[kind] :: number
			-- What is in a pool: drops only, sellable only, each once.
			local seen: { [string]: boolean } = {}
			for _, id in pool do
				local item = CosmeticsConfig.find(id)
				t.ok(item ~= nil and not seen[id], `{tag} {kind} pool: {id} known and once`)
				seen[id] = true
				if item then
					t.ok(not CosmeticsConfig.isStock(id) and not item.caseOnly and not item.vipOnly, `{tag} {kind} pool: {id} can be sold`)
					if kind == "cash" then
						t.ok(item.drop == true and item.robux == nil, `{tag} cash pool: {id} is a cash drop`)
					else
						t.ok(item.robux ~= nil and (studio or (item.productId or 0) ~= 0), `{tag} robux pool: {id} has a product`)
					end
				end
			end
			-- A day's stock: from the pool, no repeats, the same when asked again.
			local within = Store.returnsWithin(kind, studio)
			local last: { [string]: number } = {}
			local day0 = 20500
			for d = day0, day0 + 4 * math.max(within, 1) do
				local stock = Store.stock(kind, d, studio)
				t.eq(#stock, math.min(slots, #pool), `{tag} {kind} day {d}: the slots are full`)
				local again = Store.stock(kind, d, studio)
				local today: { [string]: boolean } = {}
				for i, id in stock do
					t.ok(seen[id] == true and not today[id], `{tag} {kind} day {d}: {id} from the pool, once`)
					t.eq(again[i], id, `{tag} {kind} day {d}: the same stock asked twice`)
					today[id] = true
					local was = last[id]
					if was and within > 0 then
						t.ok(d - was <= within, `{tag} {kind}: {id} back within {within} days (took {d - was})`)
					end
					last[id] = d
				end
			end
			-- Every item was on the shelf in that time.
			for _, id in pool do
				t.ok(last[id] ~= nil, `{tag} {kind}: {id} was offered`)
			end
		end
	end

	-- In stock by the clock, with the grace just after a reset.
	local cash = Store.pool("cash", true)
	if #cash > StoreConfig.daily.cash then
		local d = 20600
		local at = d * DAY + resetUtc
		local today = Store.stock("cash", d, true)
		local yesterday = Store.stock("cash", d - 1, true)
		t.ok(Store.inStock(today[1], at + 10, true), "inStock: today's drop")
		local gone: string? = nil
		for _, id in yesterday do
			if not table.find(today, id) then
				gone = id
			end
		end
		if gone then
			t.ok(Store.inStock(gone, at + StoreConfig.graceSeconds - 1, true), "inStock: yesterday's drop inside the grace")
			t.ok(not Store.inStock(gone, at + StoreConfig.graceSeconds + 1, true), "inStock: yesterday's drop after the grace")
		end
	end
	t.ok(not Store.inStock("paint_pearl", base, true), "inStock: a permanent item is not a drop")
	t.ok(not Store.inStock("nope", base, true), "inStock: an unknown id")

	-- Where an item comes from.
	t.eq(Store.source(CosmeticsConfig.byId.paint_pearl), "permanent", "source: the catalogue")
	t.eq(Store.source(CosmeticsConfig.byId.paint_mirage), "case", "source: the case's")
	t.eq(Store.source(CosmeticsConfig.byId.paint_royalblack), "vip", "source: the VIP pack's")
	t.eq(Store.source(CosmeticsConfig.byId.paint_pearl_red), "drop", "source: a drop")

	-- Every axis keeps an earnable base set in the permanent catalogue
	-- (ref/STORE_DESIGN.md "Free and paid").
	for _, cat in CosmeticsConfig.CATEGORIES do
		local n = 0
		for _, item in CosmeticsConfig.inCategory(cat :: any) do
			if not CosmeticsConfig.isStock(item.id) and Store.source(item) == "permanent" then
				n += 1
			end
		end
		t.ok(n >= 2, `catalogue: {cat} keeps at least two permanent items to earn (has {n})`)
	end

	-- Robux prices sit on the ladder.
	for _, item in CosmeticsConfig.items do
		if item.robux then
			t.ok(table.find(StoreConfig.robuxLadder, item.robux) ~= nil, `ladder: {item.id} at {item.robux}`)
			t.ok(item.drop ~= true, `robux: {item.id} is not also a cash drop`)
		end
	end

	-- Sets: known items, one a week in turn, priced under their parts.
	local sets = Store.sets(true)
	t.ok(#sets >= 1, "sets: at least one")
	for _, set in StoreConfig.sets do
		local sum = 0
		for _, id in set.items do
			local item = CosmeticsConfig.find(id)
			t.ok(item ~= nil and not CosmeticsConfig.isStock(id), `set {set.id}: {id} is an item`)
			if item then
				sum += if set.robux then (item.robux or 0) else item.price
				if set.robux then
					t.ok(item.robux ~= nil, `set {set.id}: a Robux set holds Robux items ({id})`)
				else
					t.ok(item.robux == nil and not item.caseOnly and not item.vipOnly, `set {set.id}: a cash set holds cash items ({id})`)
				end
			end
		end
		if set.robux then
			t.ok(table.find(StoreConfig.robuxLadder, set.robux) ~= nil, `set {set.id}: on the ladder`)
			t.ok(set.robux < sum, `set {set.id}: under the sum of its parts`)
		else
			local none = Store.setPrice(set, function()
				return false
			end)
			t.ok(none < sum and none >= sum * 0.5, `set {set.id}: {none} is under {sum}, not under half`)
			t.eq(none % 100, 0, `set {set.id}: a round price`)
			-- Owning a part: you pay for the rest only.
			local first = set.items[1]
			local less = Store.setPrice(set, function(id: string)
				return id == first
			end)
			t.ok(less < none, `set {set.id}: cheaper with a part owned`)
			t.eq(#Store.setMissing(set, function(id: string)
				return id == first
			end), #set.items - 1, `set {set.id}: the parts missing`)
			t.eq(Store.setPrice(set, function()
				return true
			end), 0, `set {set.id}: nothing to pay with all of it owned`)
		end
	end
	local a, b = Store.featured(100, true), Store.featured(101, true)
	t.ok(a ~= nil, "featured: a set this week")
	if #sets > 1 then
		t.ok(a ~= b, "featured: another the week after")
	end
	t.eq(Store.featured(100, true), Store.featured(100 + #sets, true), "featured: each comes round again")
	for _, set in Store.sets(false) do
		t.ok(set.robux == nil or (set.productId or 0) ~= 0, `live sets: {set.id} can be sold`)
	end
end
