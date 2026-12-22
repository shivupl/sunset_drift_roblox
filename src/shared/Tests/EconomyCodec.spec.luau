--!strict
-- Economy's profile read and write (garage round 2 §4, 2026-09-28: the owner
-- asked to "continue to create tests"). Economy is server code: its pure
-- halves are exposed as Economy.codec and driven here against FakeDataStore,
-- which copies values in and out as the real store's JSON round trip does.
-- setLook is driven through a stand-in player with no store (Economy.load
-- then gives a fresh, unsavable profile, and nothing is written).
--
-- What must hold:
--   * a write merges the RAW stored cosmetic ids, so a server that does not
--     know an item another one sold never un-owns it (task 2 review);
--   * a stored look for a car this catalog lacks is written back exactly,
--     and on a known car any slot this version lacks;
--   * a car's look set back to stock is cleared, and an all-stock look is
--     dropped rather than stored empty;
--   * the tint slot (garage round 2 §4) saves and loads like the others.
-- The modules are server modules, cloned into a detached folder so each run
-- gets fresh code and Economy's script.Parent siblings resolve.
local ServerScriptService = game:GetService("ServerScriptService")
local Server = ServerScriptService:WaitForChild("Server")
local Tests = require(script.Parent)
type T = Tests.T
local CosmeticsConfig = require(script.Parent.Parent.CosmeticsConfig)
local StoreConfig = require(script.Parent.Parent.StoreConfig)

local lab = Instance.new("Folder")
lab.Name = "EconomyCodecLab"
for _, name in { "Economy", "PlateRegistry", "Stores", "FakeDataStore" } do
	Server:WaitForChild(name):Clone().Parent = lab
end
local Economy = (require :: any)(lab:WaitForChild("Economy"))
local FakeDataStore = (require :: any)(lab:WaitForChild("FakeDataStore"))
local codec = Economy.codec

local KEY = "p_1"

-- A car this version's catalog does not have, and an item id it does not
-- know: what a newer server could have stored.
local FUTURE_CAR = "future_car_x"
local FUTURE_ITEM = "paint_future_x"

-- One save the way Economy.save does it: UpdateAsync with encode.
local function save(fake: any, p: any)
	fake:UpdateAsync(KEY, function(old: any)
		return codec.encode(p, old)
	end)
end

local function has(list: { string }, id: string): boolean
	return table.find(list, id) ~= nil
end

local function count(list: { string }, id: string): number
	local n = 0
	for _, x in list do
		if x == id then
			n += 1
		end
	end
	return n
end

-- A stand-in Player for setLook: Economy only reads Parent and UserId and
-- writes attributes on it.
local function standIn(): any
	local attrs: { [string]: any } = {}
	return {
		Name = "CodecSpec",
		UserId = -4242,
		Parent = true,
		attrs = attrs,
		SetAttribute = function(_: any, k: string, v: any)
			attrs[k] = v
		end,
		GetAttribute = function(_: any, k: string): any
			return attrs[k]
		end,
	}
end

return function(t: T)
	-- Reading: nothing stored, or junk, is a fresh profile.
	local empty = codec.readProfile(nil)
	t.eq(empty.cash, 0, "no profile reads as zero cash")
	t.eq(#empty.cosmetics, 0, "no profile owns nothing")
	t.eq(next(empty.looks), nil, "no profile has no looks")
	t.eq(codec.readProfile("junk").cash, 0, "a non-table profile reads as fresh")

	-- Reading drops stock ids, unknown ids and repeats from what is owned.
	local read = codec.readProfile({
		cash = 5000,
		cosmetics = { "paint_pearl", "paint_stock", FUTURE_ITEM, "paint_pearl", 42 :: any, "tint_dark" },
	})
	t.eq(#read.cosmetics, 2, "read keeps only known, bought, distinct ids")
	t.ok(has(read.cosmetics, "paint_pearl") and has(read.cosmetics, "tint_dark"), "read keeps paint_pearl and tint_dark")
	t.ok(not has(read.cosmetics, FUTURE_ITEM), "read drops an id this catalog does not know")

	-- Reading looks: owned ids kept, unowned dropped, an all-stock look and a
	-- look left empty by cleaning are dropped, the tint slot kept.
	local looks = codec.readProfile({
		cosmetics = { "paint_pearl", "tint_limo" },
		looks = {
			lekzas = { paint = "paint_pearl", tint = "tint_limo", rims = "rims_gold" },
			kamri07 = { paint = "paint_stock", tint = "tint_stock" },
			kruzer80 = { paint = "paint_red" },
			[FUTURE_CAR] = { paint = "paint_pearl" },
		},
	}).looks
	local lek = looks.lekzas
	t.ok(lek ~= nil, "lekzas look read")
	if lek then
		t.eq(lek.paint, "paint_pearl", "owned paint kept")
		t.eq(lek.tint, "tint_limo", "owned tint kept")
		t.eq(lek.rims, nil, "unowned rims dropped")
	end
	-- An all-stock look is kept on read, holding its stock ids (clean keeps
	-- stock ids): it shows as factory and is dropped at the next setLook
	-- that leaves it empty. What readProfile does today, asserted exactly.
	local k07 = looks.kamri07
	t.ok(k07 ~= nil, "an all-stock look is kept on read")
	if k07 then
		t.eq(k07.paint, "paint_stock", "an all-stock look keeps its stock paint id")
		t.eq(k07.tint, "tint_stock", "an all-stock look keeps its stock tint id")
	end
	t.eq(looks.kruzer80, nil, "a look with nothing owned is dropped")
	t.ok(looks[FUTURE_CAR] ~= nil, "a look for a car this catalog lacks is read")

	-- Writing: the raw stored cosmetic ids are merged, unknown ones included.
	local fake = FakeDataStore.new()
	fake.data[KEY] = { cash = 100, bestScore = 900, cosmetics = { FUTURE_ITEM, "paint_pearl" } }
	local p = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(not has(p.cosmetics, FUTURE_ITEM), "this server's profile does not list the unknown id")
	table.insert(p.cosmetics, "tint_dark") -- bought this session
	p.bestScore = 500 -- lower than stored
	save(fake, p)
	local stored = fake.data[KEY]
	t.ok(has(stored.cosmetics, FUTURE_ITEM), "a write keeps an id another server sold")
	t.ok(has(stored.cosmetics, "tint_dark"), "a write keeps this session's purchase")
	t.eq(count(stored.cosmetics, "paint_pearl"), 1, "a write does not repeat an id in both lists")
	t.eq(stored.bestScore, 900, "a write keeps the higher stored best")

	-- Writing: a stored look for an unknown car goes back exactly as stored,
	-- unknown ids and all; a known car's look comes from this session.
	fake.data[KEY] = {
		cosmetics = { "paint_pearl", "tint_dark" },
		looks = {
			[FUTURE_CAR] = { paint = FUTURE_ITEM, tint = "tint_dark" },
			lekzas = { paint = "paint_pearl", tint = "tint_dark" },
		},
	}
	local q = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	-- The player sets the lekzas back to factory this session.
	q.looks.lekzas = nil
	save(fake, q)
	local future = fake.data[KEY].looks[FUTURE_CAR]
	t.ok(future ~= nil, "an unknown car's look is written back")
	if future then
		t.eq(future.paint, FUTURE_ITEM, "an unknown car's look keeps an id this server does not know")
		t.eq(future.tint, "tint_dark", "an unknown car's look keeps its tint")
	end
	t.eq(fake.data[KEY].looks.lekzas, nil, "a known car cleared this session is not written back from the stored copy")

	-- A slot this version does not know, on a known car, survives a save
	-- (so the next new slot is safe on an older server), whether or not the
	-- session still has a look for that car.
	fake.data[KEY] = {
		cosmetics = { "paint_pearl" },
		looks = {
			lekzas = { paint = "paint_pearl", bodykit = "bodykit_future_x" },
			kamri07 = { bodykit = "bodykit_future_y", paint = "paint_pearl" },
		},
	}
	local u = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.eq(u.looks.lekzas and (u.looks.lekzas :: any).bodykit, nil, "this server does not read the unknown slot")
	u.looks.kamri07 = nil -- cleared to factory this session
	save(fake, u)
	local lekStored = fake.data[KEY].looks.lekzas
	t.ok(lekStored ~= nil and lekStored.bodykit == "bodykit_future_x", "an unknown slot on a known car is written back")
	t.ok(lekStored ~= nil and lekStored.paint == "paint_pearl", "the known slots come from this session")
	local k07Stored = fake.data[KEY].looks.kamri07
	t.ok(k07Stored ~= nil and k07Stored.bodykit == "bodykit_future_y", "an unknown slot survives when the session cleared the car")
	t.ok(k07Stored ~= nil and k07Stored.paint == nil, "a known slot the session cleared stays cleared")

	-- A round trip through the store keeps a tint look.
	local r = codec.fresh()
	r.cosmetics = { "tint_limo", "paint_teal" }
	r.looks.kamri07 = { tint = "tint_limo", paint = "paint_teal" }
	fake.data[KEY] = nil
	save(fake, r)
	local back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	local k = back.looks.kamri07
	t.ok(k ~= nil and k.tint == "tint_limo" and k.paint == "paint_teal", "a tint look survives a save and a load")

	-- A spoiler taken off is saved, and one put back stays back: the stored
	-- "off" is not carried across as a slot this version does not know.
	r.looks.karolla = { spoiler = "off" }
	save(fake, r)
	back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(back.looks.karolla ~= nil and back.looks.karolla.spoiler == "off", "spoiler off survives a save and a load")
	r.looks.karolla = nil
	save(fake, r)
	back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.eq(back.looks.karolla, nil, "a spoiler put back is not brought off again by the stored look")

	r.looks.kamrilux = { bumper = "off" }
	save(fake, r)
	back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(back.looks.kamrilux ~= nil and back.looks.kamrilux.bumper == "off", "bumper off survives a save and a load")
	r.looks.kamrilux = nil
	save(fake, r)
	back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.eq(back.looks.kamrilux, nil, "a bumper put back is not brought off again by the stored look")

	-- The packs: saved and read back; a stale write forgets neither the pack
	-- (its 2x time would come again) nor the time.
	r.packs = { "vip" }
	r.boostUntil = 5000
	save(fake, r)
	back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(#back.packs == 1 and back.packs[1] == "vip" and back.boostUntil == 5000, "a pack and its 2x time survive a save and a load")
	r.packs, r.boostUntil = {}, 0
	save(fake, r)
	back = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(back.packs[1] == "vip" and back.boostUntil == 5000, "a stale write keeps both")
	t.ok(#codec.readProfile({}).packs == 0 and codec.readProfile({}).boostUntil == 0, "an older profile has neither")

	-- setLook: stock clears a slot, an all-stock look is dropped, a wrong
	-- category or an unowned id is refused, tint is a slot.
	local player = standIn()
	Economy.load(player)
	local prof = Economy.profile(player)
	t.ok(prof ~= nil, "a stand-in player gets a profile with no store")
	if prof then
		table.insert(prof.cosmetics, "tint_dark")
		table.insert(prof.cosmetics, "paint_red")
		t.ok(Economy.setLook(player, "lekzas", "tint", "tint_dark"), "setLook takes an owned tint")
		t.ok(Economy.setLook(player, "lekzas", "paint", "paint_red"), "setLook takes an owned paint")
		t.eq(Economy.look(player, "lekzas").tint, "tint_dark", "the tint is on the look")
		t.ok(not Economy.setLook(player, "lekzas", "tint", "tint_limo"), "setLook refuses an unowned tint")
		t.ok(not Economy.setLook(player, "lekzas", "tint", "paint_red"), "setLook refuses a paint in the tint slot")
		t.ok(Economy.setLook(player, "lekzas", "tint", "tint_stock"), "setLook takes the stock tint")
		t.eq(Economy.look(player, "lekzas").tint, nil, "stock clears the slot")
		t.ok(Economy.setLook(player, "lekzas", "paint", nil), "setLook takes nil")
		t.ok(Economy.setLook(player, "lekzas", "spoiler", "off"), "setLook takes the spoiler off")
		t.eq(Economy.look(player, "lekzas").spoiler, "off", "the spoiler is off on the look")
		t.ok(not Economy.setLook(player, "lekzas", "spoiler", "tint_dark"), "setLook refuses any other spoiler value")
		t.ok(Economy.setLook(player, "lekzas", "spoiler", nil), "setLook puts the spoiler back")
		t.eq(prof.looks.lekzas, nil, "an all-factory look is dropped, not stored empty")
		t.ok(player.attrs.Looks == "[]" or player.attrs.Looks == "{}", "the published looks are empty")
	end
	Economy.release(player)
	t.eq(Economy.profile(player), nil, "release forgets the stand-in")

	-- Monetization (2026-11-05): bought cars, receipts, the daily case's
	-- streak and scrap save and load; cars and receipts merge with what is
	-- stored, so a stale write never un-owns a car or forgets a receipt
	-- (a forgotten receipt could be granted twice).
	local m = codec.fresh()
	t.eq(#m.cars, 0, "a fresh profile owns no bought cars")
	t.eq(m.scrap, 0, "a fresh profile has no scrap")
	t.eq(m.case.streak, 0, "a fresh profile has no streak")
	table.insert(m.cars, "batrol")
	table.insert(m.receipts, "r_new")
	m.scrap = 120
	m.case = { streak = 4, last = 20400, grace = false }
	local storedM: any = { cars = { "lekzas", "batrol" }, receipts = { "r_old" }, scrap = 5 }
	table.insert(storedM.cars, 2, 7)
	fake.data[KEY] = storedM
	save(fake, m)
	local mb = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(has(mb.cars, "batrol") and has(mb.cars, "lekzas"), "cars: a write merges the stored cars")
	t.eq(count(mb.cars, "batrol"), 1, "cars: no duplicates")
	t.ok(not has(mb.cars, 7 :: any), "cars: junk is dropped")
	t.ok(has(mb.receipts, "r_new") and has(mb.receipts, "r_old"), "receipts: a write merges the stored ones")
	t.eq(mb.scrap, 120, "scrap: the session's is written")
	t.ok(mb.case.streak == 4 and mb.case.last == 20400 and mb.case.grace == false, "case: the streak saves and loads")
	local junk = codec.readProfile({ scrap = -5, case = { streak = "x" } })
	t.eq(junk.scrap, 0, "scrap: never negative")
	t.eq(junk.case.streak, 0, "case: junk reads as no streak")

	-- The store's wishlist (2026-11-11): saves and loads; junk, unknown ids,
	-- repeats and items owned are dropped; never longer than its cap.
	local w = codec.fresh()
	t.eq(#w.wishlist, 0, "a fresh profile wishes for nothing")
	table.insert(w.cosmetics, "paint_violet")
	w.wishlist = { "paint_pearl_red", "rims_gold" }
	fake.data[KEY] = nil
	save(fake, w)
	local wb = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.ok(has(wb.wishlist, "paint_pearl_red") and has(wb.wishlist, "rims_gold"), "wishlist: saves and loads")
	local many: { any } = { "paint_violet", "paint_pearl_red", "paint_pearl_red", "no_such_item", 7 }
	for _, item in CosmeticsConfig.items do
		if not CosmeticsConfig.isStock(item.id) then
			table.insert(many, item.id)
		end
	end
	local wj = codec.readProfile({ cosmetics = { "paint_violet" }, wishlist = many })
	t.ok(not has(wj.wishlist, "paint_violet"), "wishlist: an owned item is dropped")
	t.eq(count(wj.wishlist, "paint_pearl_red"), 1, "wishlist: no repeats")
	t.ok(not has(wj.wishlist, "no_such_item") and not has(wj.wishlist, 7 :: any), "wishlist: junk is dropped")
	t.eq(#wj.wishlist, StoreConfig.wishlistMax, "wishlist: capped")

	-- The welcome (2026-11-11): the starter car picked and the first
	-- plate's roll save and load, and a stale write never un-picks either
	-- (or the player could pick a second free car, roll a second plate).
	local s0 = codec.fresh()
	t.eq(s0.starter, nil, "a fresh profile has picked no starter")
	t.eq(s0.rolled, false, "a fresh profile has not rolled its plate")
	fake.data[KEY] = { starter = "kamri07", rolled = true, cars = { "kamri07" } }
	save(fake, s0)
	local sb = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.eq(sb.starter, "kamri07", "starter: a stale write keeps the stored pick")
	t.eq(sb.rolled, true, "roll: a stale write keeps the stored roll")
	t.ok(has(sb.cars, "kamri07"), "starter: its car stays owned")
	local sj = codec.readProfile({ starter = 7, rolled = "yes" })
	t.eq(sj.starter, nil, "starter: junk reads as none")
	t.eq(sj.rolled, false, "roll: junk reads as not rolled")
	-- Rentals (2026-12-10): a car rented until a time (os.time). Read back
	-- as stored; junk dropped; a stale write never shortens one (the later
	-- of the two times is kept), and one the session no longer has stays.
	local r0 = codec.fresh()
	t.eq(next(r0.rentals), nil, "rentals: a fresh profile rents nothing")
	local rj = codec.readProfile({ rentals = { batrol = 5000, tahu = "soon", [7] = 3, lekzas = -1 } })
	t.eq(rj.rentals.batrol, 5000, "rentals: read back")
	t.eq(rj.rentals.tahu, nil, "rentals: a junk time dropped")
	t.eq(rj.rentals.lekzas, nil, "rentals: a time before 0 dropped")
	fake.data[KEY] = { rentals = { batrol = 9000, tahu = 4000 } }
	local rs = codec.fresh()
	rs.rentals.batrol = 6000
	rs.rentals.kruzer80 = 7000
	save(fake, rs)
	local rb = codec.readProfile(FakeDataStore.copy(fake.data[KEY]))
	t.eq(rb.rentals.batrol, 9000, "rentals: a stale write keeps the later time")
	t.eq(rb.rentals.tahu, 4000, "rentals: one the session lacks stays")
	t.eq(rb.rentals.kruzer80, 7000, "rentals: the session's new one written")
	lab:Destroy()
end
