--!strict
-- Cash, the all-time best and number plates, persisted per player.
--
-- Everything the client can see is an attribute on the Player (Cash,
-- SessionBest, BestScore, Plates, PlateEquipped, Sky, Cosmetics, Looks): attributes replicate
-- server to client on their own, and a client writing one locally changes
-- nothing on the server. No remote carries a balance, so there is nothing
-- to forge.
--
-- Data safety rules, in order of how much they matter:
--   1. A profile whose load failed is never saved. Overwriting a real
--      balance with a fresh zero is the one unrecoverable mistake here.
--   2. Writes go through UpdateAsync, so the all-time best merges with
--      whatever is already stored rather than clobbering it.
--   3. One write per player at a time: a save holding an older copy must
--      never land after a plate transaction's write.
--   4. Autosave on a timer, save on leave, and save everyone on shutdown.
--
-- Plates (docs/superpowers/specs/2026-09-26-number-plates-design.md §4, §5):
-- the profile holds a copy of the plates a player owns, the one equipped,
-- and any plate transaction not yet finished (pendingTxns). The plate's own
-- key (PlateRegistry) is the truth. Money that moves with a plate moves in
-- one write with the transaction's record (transact), so it is charged once
-- and refunded at most once.
--
-- Not implemented: cross-server session locking. Roblox keeps a player in
-- one server at a time, so the exposure is a rejoin racing the old server's
-- save. Rule 2 keeps the best score safe through that; cash could lose the
-- last few seconds. A plate never gets two owners even so: the key is the
-- truth and recovery re-reads it; the cash side shares the rejoin-race
-- exposure described above (fix 6, 2026-09-27 review: "plates are safe"
-- overclaimed this). Worth revisiting when teleports arrive (Phase 2).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlateConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PlateConfig"))
local SkyConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SkyConfig"))
local CosmeticsConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CosmeticsConfig"))
local CarLook = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarLook"))
local CarMods = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarMods"))
local ShopConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ShopConfig"))
local Shop = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Shop"))
local ConfigLoader = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigLoader"))
local StoreConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("StoreConfig"))
local PlateRegistry = require(script.Parent.PlateRegistry)
local Stores = require(script.Parent.Stores)

local STORE_NAME = "HajwalaPlayer_v1"
local KEY_PREFIX = "p_"
local LOAD_ATTEMPTS = 4

export type Profile = {
	cash: number,
	bestScore: number,
	plates: { PlateRegistry.OwnedPlate },
	equipped: string?,
	pendingTxns: { PlateRegistry.PendingTxn },
	sky: string?, -- the time of day picked in the menu (SkyConfig id); nil = the default
	-- Garage (docs/superpowers/specs/2026-09-28-garage-design.md §5): the
	-- cosmetic ids bought (CosmeticsConfig; stock ids are never listed, they
	-- are everyone's), and each car's chosen look, keyed by catalog car id.
	cosmetics: { string },
	looks: { [string]: CarLook.Look },
	-- Monetization (docs/superpowers/specs/2026-11-05-monetization-design.md):
	-- the cars bought (the starters are everyone's and never listed), the
	-- Robux purchases already granted (ShopService; newest last), the daily
	-- case's streak (Cases.State) and the scrap its duplicates gave.
	cars: { string },
	receipts: { string },
	case: { streak: number, last: number?, grace: boolean },
	scrap: number,
	-- The store (docs/superpowers/specs/2026-11-11-store-design.md): the
	-- drops starred to be told when they are back on the shelf (cosmetic
	-- ids, at most StoreConfig.wishlistMax; one bought leaves the list).
	wishlist: { string },
	-- The welcome (2026-11-11; client Welcome): the starter car picked (a
	-- catalog car id, nil until picked; it is in `cars` too) and whether
	-- the first plate's free roll is used (PlateConfig.roll).
	starter: string?,
	rolled: boolean,
	-- The dealership (2026-12-10): cars rented, each until a time (os.time
	-- seconds; ShopConfig.rent). Ones past their time go at the next rent.
	rentals: { [string]: number },
	-- The packs (2026-12-22; ShopConfig.packs): the ones granted, so each
	-- one's 2x time comes once, and when 2x cash runs out (os.time seconds,
	-- 0 for never had).
	packs: { string },
	boostUntil: number,
}

local Economy = {}

-- Called when a player's profile load has finished. savable is false when
-- it failed or there is no store: nothing will be saved this session.
Economy.onLoaded = nil :: ((player: Player, savable: boolean) -> ())?

local store: any = nil
local storeKind: Stores.Kind = "none"
local profiles: { [Player]: Profile } = {}
local savable: { [Player]: boolean } = {}
local writing: { [Player]: boolean } = {}
local autosaveTimer = 0

local function key(player: Player): string
	return KEY_PREFIX .. player.UserId
end

local function fresh(): Profile
	return {
		cash = 0,
		bestScore = 0,
		plates = {},
		equipped = nil,
		pendingTxns = {},
		sky = nil,
		cosmetics = {},
		looks = {},
		cars = {},
		receipts = {},
		case = { streak = 0, last = nil, grace = true },
		scrap = 0,
		wishlist = {},
		starter = nil,
		rolled = false,
		rentals = {},
		packs = {},
		boostUntil = 0,
	}
end

local function publish(player: Player)
	local p = profiles[player]
	if not p or not player.Parent then
		return
	end
	player:SetAttribute("Cash", p.cash)
	player:SetAttribute("BestScore", p.bestScore)
	local owned: { string } = {}
	for _, plate in p.plates do
		if plate.state == "owned" then
			table.insert(owned, plate.key)
		end
	end
	player:SetAttribute("Plates", table.concat(owned, ","))
	player:SetAttribute("PlateEquipped", p.equipped)
	player:SetAttribute("Sky", p.sky)
	player:SetAttribute("Cosmetics", table.concat(p.cosmetics, ","))
	player:SetAttribute("Looks", HttpService:JSONEncode(p.looks))
	player:SetAttribute("Cars", table.concat(p.cars, ","))
	player:SetAttribute("Rentals", Shop.rentalsText(p.rentals))
	player:SetAttribute("Packs", table.concat(p.packs, ","))
	player:SetAttribute("CashBoostUntil", p.boostUntil)
	player:SetAttribute("Scrap", p.scrap)
	player:SetAttribute("CaseStreak", p.case.streak)
	player:SetAttribute("CaseLast", p.case.last)
	player:SetAttribute("CaseGrace", p.case.grace)
	-- What is still wished for: a starred drop bought since is not.
	local wished: { string } = {}
	for _, id in p.wishlist do
		if not table.find(p.cosmetics, id) then
			table.insert(wished, id)
		end
	end
	player:SetAttribute("Wishlist", table.concat(wished, ","))
	player:SetAttribute("Starter", p.starter or "")
	player:SetAttribute("PlateRolled", p.rolled)
end

-- True if this profile may use the cosmetic: stock ids always, others once bought.
local function profileOwns(p: Profile, id: string): boolean
	return CosmeticsConfig.isStock(id) or table.find(p.cosmetics, id) ~= nil
end

-- A stored profile read defensively. The plate fields are new (2026-09-26):
-- an older profile has none and reads them as empty, so nothing migrates.
local function readProfile(raw: any): Profile
	local p = fresh()
	if type(raw) ~= "table" then
		return p
	end
	p.cash = math.max(tonumber(raw.cash) or 0, 0)
	p.bestScore = math.max(tonumber(raw.bestScore) or 0, 0)
	if type(raw.plates) == "table" then
		for _, e in raw.plates do
			if type(e) == "table" and type(e.key) == "string" and (e.state == "pending" or e.state == "owned" or e.state == "releasing") then
				table.insert(p.plates, { key = e.key, state = e.state })
			end
		end
	end
	if type(raw.equipped) == "string" then
		p.equipped = raw.equipped
	end
	-- New 2026-09-28; an older profile has none and gets the default sky.
	if type(raw.sky) == "string" and SkyConfig.find(raw.sky) then
		p.sky = raw.sky
	end
	-- New 2026-09-28 (garage); an older profile has none and owns nothing.
	-- Ids the catalog no longer knows, and stock ids, are dropped.
	if type(raw.cosmetics) == "table" then
		for _, id in raw.cosmetics do
			if type(id) == "string" and CosmeticsConfig.find(id) and not CosmeticsConfig.isStock(id) and not table.find(p.cosmetics, id) then
				table.insert(p.cosmetics, id)
			end
		end
	end
	-- Looks are read after cosmetics so clean() can drop anything not owned.
	if type(raw.looks) == "table" then
		for carId, look in raw.looks do
			if type(carId) == "string" then
				local cleaned = CarLook.clean(look, function(id: string): boolean
					return profileOwns(p, id)
				end)
				-- Nothing left (all factory, or all unknown here): no entry.
				if next(cleaned) ~= nil then
					p.looks[carId] = cleaned
				end
			end
		end
	end
	-- New 2026-11-05 (monetization); an older profile has none of these.
	if type(raw.cars) == "table" then
		for _, id in raw.cars do
			if type(id) == "string" and #id <= 64 and not table.find(p.cars, id) then
				table.insert(p.cars, id)
			end
		end
	end
	if type(raw.receipts) == "table" then
		for _, id in raw.receipts do
			if type(id) == "string" and not table.find(p.receipts, id) then
				table.insert(p.receipts, id)
			end
		end
	end
	if type(raw.case) == "table" then
		local streak = tonumber(raw.case.streak)
		local last = tonumber(raw.case.last)
		p.case = {
			streak = if streak then math.max(math.floor(streak), 0) else 0,
			last = if last then math.floor(last) else nil,
			grace = raw.case.grace ~= false,
		}
	end
	p.scrap = math.max(math.floor(tonumber(raw.scrap) or 0), 0)
	-- New 2026-11-11 (the store); an older profile has none. Ids the
	-- catalog does not know, and ones owned since, are dropped.
	if type(raw.wishlist) == "table" then
		for _, id in raw.wishlist do
			if
				type(id) == "string"
				and #p.wishlist < StoreConfig.wishlistMax
				and CosmeticsConfig.find(id)
				and not profileOwns(p, id)
				and not table.find(p.wishlist, id)
			then
				table.insert(p.wishlist, id)
			end
		end
	end
	-- New 2026-11-11 (the welcome); an older profile has neither, and picks.
	if type(raw.starter) == "string" and #raw.starter <= 64 then
		p.starter = raw.starter
	end
	p.rolled = raw.rolled == true
	-- New 2026-12-10 (renting at the dealership); an older profile has none.
	if type(raw.rentals) == "table" then
		for id, untilT in raw.rentals do
			if type(id) == "string" and #id <= 64 and type(untilT) == "number" and untilT > 0 then
				p.rentals[id] = math.floor(untilT)
			end
		end
	end
	-- New 2026-12-22 (the packs); an older profile has none.
	if type(raw.packs) == "table" then
		for _, id in raw.packs do
			if type(id) == "string" and #id <= 64 and not table.find(p.packs, id) then
				table.insert(p.packs, id)
			end
		end
	end
	p.boostUntil = math.max(math.floor(tonumber(raw.boostUntil) or 0), 0)
	if type(raw.pendingTxns) == "table" then
		for _, t in raw.pendingTxns do
			if type(t) == "table" and type(t.txn) == "string" and type(t.key) == "string" and (t.kind == "buy" or t.kind == "release") then
				local price = tonumber(t.price)
				if price then
					-- Never negative: a refund credits this amount to cash.
					table.insert(p.pendingTxns, { txn = t.txn, kind = t.kind, key = t.key, price = math.max(price, 0) })
				end
			end
		end
	end
	return p
end

local function copyProfile(p: Profile): Profile
	local out = fresh()
	out.cash = p.cash
	out.bestScore = p.bestScore
	out.equipped = p.equipped
	out.sky = p.sky
	for _, plate in p.plates do
		table.insert(out.plates, table.clone(plate))
	end
	for _, t in p.pendingTxns do
		table.insert(out.pendingTxns, table.clone(t))
	end
	out.cosmetics = table.clone(p.cosmetics)
	for carId, look in p.looks do
		out.looks[carId] = table.clone(look)
	end
	out.cars = table.clone(p.cars)
	out.receipts = table.clone(p.receipts)
	out.case = table.clone(p.case)
	out.scrap = p.scrap
	out.wishlist = table.clone(p.wishlist)
	out.starter = p.starter
	out.rolled = p.rolled
	out.rentals = table.clone(p.rentals)
	out.packs = table.clone(p.packs)
	out.boostUntil = p.boostUntil
	return out
end

-- What is written: this session's profile, with the all-time best merged
-- rather than overwritten (another session may have set a higher best).
-- Owned cosmetics are merged the same way, so a stale save never un-owns
-- something bought elsewhere. The merge uses the RAW stored ids, not
-- readProfile's filtered list: during a rolling update an older server does
-- not know an item a newer one sold, and must still write it back (task 2
-- review, 2026-09-28). For the same reason a stored look for a car this
-- version's catalog does not have is written back exactly as stored, and on
-- a car it does have, any look slot it does not know.
--
-- That slot carry is new with the tint slot (garage round 2, task 4 review).
-- Servers already deployed without it drop an unknown slot on a known car,
-- so tint itself needs a single-version rollout (no old servers running
-- beside new ones), or a tint chosen on a new server can be erased by an old
-- one's save. The owner's call; every slot after tint is safe.
local function encode(p: Profile, old: any): any
	local out = copyProfile(p)
	out.bestScore = math.max(p.bestScore, readProfile(old).bestScore)
	-- The starter picked and the plate's roll, once stored, stay: a stale
	-- write never un-picks them (a second free car, a second free plate).
	if type(old) == "table" then
		if out.starter == nil and type(old.starter) == "string" then
			out.starter = old.starter
		end
		out.rolled = out.rolled or old.rolled == true
		-- Nor 2x cash time that was paid for.
		out.boostUntil = math.max(out.boostUntil, tonumber(old.boostUntil) or 0)
		-- A stale write never shortens a rental: the later time is kept.
		if type(old.rentals) == "table" then
			for id, untilT in old.rentals do
				if type(id) == "string" and type(untilT) == "number" and untilT > (out.rentals[id] or 0) then
					out.rentals[id] = untilT
				end
			end
		end
	end
	if type(old) == "table" and type(old.cosmetics) == "table" then
		for _, id in old.cosmetics do
			if type(id) == "string" and not table.find(out.cosmetics, id) then
				table.insert(out.cosmetics, id)
			end
		end
	end
	-- Bought cars and granted receipts merge like the cosmetics: a stale
	-- write never un-owns a car, and never forgets a receipt (which Roblox
	-- could then have granted twice), nor a pack (whose 2x time would then
	-- come again). The receipts keep their newest.
	if type(old) == "table" then
		for _, field in { "cars", "receipts", "packs" } do
			local stored = old[field]
			if type(stored) == "table" then
				local list: { string } = (out :: any)[field]
				for _, id in stored do
					if type(id) == "string" and not table.find(list, id) then
						table.insert(list, 1, id)
					end
				end
			end
		end
		while #out.receipts > ShopConfig.receiptsKept do
			table.remove(out.receipts, 1)
		end
	end
	if type(old) == "table" and type(old.looks) == "table" then
		local cars = ConfigLoader.catalog().cars
		for carId, look in old.looks do
			if type(carId) == "string" and type(look) == "table" then
				if not cars[carId] then
					(out.looks :: any)[carId] = look
				else
					-- A known car: a slot this version does not have (a newer
					-- server's) is carried across as stored, so the next new
					-- slot survives a save by an older server (task 4 review,
					-- 2026-09-28). The slots this version knows, and the plate,
					-- come from this session.
					for slot, value in look do
						if type(slot) == "string" and slot ~= "plate" and slot ~= CarLook.MODS and not table.find(CarLook.EXTRAS, slot) and not table.find(CarLook.SLOTS, slot :: any) then
							local entry = (out.looks :: any)[carId]
							if not entry then
								entry = {}
								;(out.looks :: any)[carId] = entry
							end
							entry[slot] = value
						end
					end
				end
			end
		end
	end
	return out
end

-- The pure halves of a save, for EconomyCodec.spec (garage round 2 §4,
-- 2026-09-28: "continue to create tests"): how a stored profile is read and
-- what a write puts back. Exposed as they are, not moved to a shared module,
-- so the running code is exactly the tested code and the server keeps the
-- only copy; nothing here touches a store or a player.
Economy.codec = {
	fresh = fresh,
	readProfile = readProfile,
	encode = encode,
}

local function lock(player: Player)
	while writing[player] do
		task.wait()
	end
	writing[player] = true
end

local function unlock(player: Player)
	writing[player] = nil
end

local function loaded(player: Player, ok: boolean)
	-- The profile's load is over, kept or not: the client's welcome waits
	-- for this before it reads Starter and PlateRolled (they are published
	-- once at zero while the read is in flight).
	if player.Parent then
		player:SetAttribute("ProfileReady", true)
	end
	local cb = Economy.onLoaded
	if cb and player.Parent then
		task.spawn(cb, player, ok)
	end
end

function Economy.load(player: Player)
	if profiles[player] then
		return
	end
	-- Start the session at zero so the HUD has numbers immediately; the
	-- stored values replace them when the read lands.
	profiles[player] = fresh()
	savable[player] = false
	player:SetAttribute("SessionBest", 0)
	publish(player)

	local s = store
	if not s then
		loaded(player, false)
		return
	end
	local ok, result
	for attempt = 1, LOAD_ATTEMPTS do
		ok, result = pcall(function()
			return s:GetAsync(key(player))
		end)
		if ok then
			break
		end
		task.wait(attempt)
		if not player.Parent then
			return
		end
	end
	if not player.Parent then
		return
	end
	if not ok then
		warn(`[Hajwala] profile load failed for {player.Name}, playing without saving: {tostring(result)}`)
		loaded(player, false)
		return
	end
	local p = readProfile(result)
	if storeKind == "fake" and result == nil then
		p.cash = PlateConfig.studioCash
	end
	-- A sky picked while the read was in flight is newer than the stored one.
	local session = profiles[player]
	if session and session.sky then
		p.sky = session.sky
	end
	profiles[player] = p
	savable[player] = true
	publish(player)
	loaded(player, true)
end

function Economy.save(player: Player)
	local s = store
	if not s or not profiles[player] or not savable[player] then
		return
	end
	lock(player)
	local p = profiles[player]
	if p then
		local ok, err = pcall(function()
			s:UpdateAsync(key(player), function(old: any)
				return encode(p, old)
			end)
		end)
		if not ok then
			warn(`[Hajwala] profile save failed for {player.Name}: {tostring(err)}`)
		end
	end
	unlock(player)
end

-- Changes the profile in one durable write (PlateRegistry.Wallet): mutate
-- gets a copy and returns false to change nothing ("refused"). On "ok" the
-- copy has been written and the same change made to the live profile. It is
-- made again rather than the copy kept, because cash earned while the write
-- was in flight is on the live profile. On "error" the live profile is
-- unchanged.
function Economy.transact(player: Player, mutate: (p: Profile) -> boolean): PlateRegistry.Outcome
	local s = store
	if not s or not profiles[player] or not savable[player] then
		return "error"
	end
	lock(player)
	local live = profiles[player]
	if not live then
		unlock(player)
		return "error"
	end
	local draft = copyProfile(live)
	local mutateOk, wantsWrite = pcall(mutate, draft)
	if not mutateOk then
		unlock(player)
		warn(`[Hajwala] transact mutate failed for {player.Name}: {tostring(wantsWrite)}`)
		return "error"
	end
	if not wantsWrite then
		unlock(player)
		return "refused"
	end
	local ok, err = pcall(function()
		s:UpdateAsync(key(player), function(old: any)
			return encode(draft, old)
		end)
	end)
	unlock(player)
	if not ok then
		warn(`[Hajwala] profile write failed for {player.Name}: {tostring(err)}`)
		return "error"
	end
	-- The write already landed: if this second call to mutate fails, the live
	-- profile is now out of step with what was just saved. That is worse than
	-- the write failing outright, so it gets a loud warning rather than the
	-- ordinary one above.
	local liveOk, liveErr = pcall(mutate, live)
	if not liveOk then
		warn(`[Hajwala] transact wrote {player.Name}'s profile but could not apply the same change live: {tostring(liveErr)}`)
	end
	publish(player)
	return "ok"
end

-- The profile side of the plate flows, for PlateRegistry.
function Economy.wallet(player: Player): PlateRegistry.Wallet
	return {
		view = function(): PlateRegistry.PlateProfile
			return (profiles[player] or fresh()) :: any
		end,
		transact = function(mutate: (p: PlateRegistry.PlateProfile) -> boolean): PlateRegistry.Outcome
			return Economy.transact(player, mutate :: any)
		end,
	}
end

-- Equips a plate the player owns, or nil for the session's default plate.
-- Kept in memory; the next save writes it. False if not owned.
function Economy.setEquipped(player: Player, plateKey: string?): boolean
	local p = profiles[player]
	if not p then
		return false
	end
	if plateKey then
		local owned = false
		for _, plate in p.plates do
			if plate.key == plateKey and plate.state == "owned" then
				owned = true
			end
		end
		if not owned then
			return false
		end
	end
	p.equipped = plateKey
	publish(player)
	return true
end

-- Picks the time of day the player sees (SkyConfig id). Kept in memory; the
-- next save writes it. False for an unknown id.
function Economy.setSky(player: Player, id: string): boolean
	local p = profiles[player]
	if not p or not SkyConfig.find(id) then
		return false
	end
	p.sky = id
	publish(player)
	return true
end

-- True if the player may use this cosmetic: stock ids always, others once bought.
function Economy.owns(player: Player, id: string): boolean
	if CosmeticsConfig.isStock(id) then
		return true
	end
	local p = profiles[player]
	return p ~= nil and table.find(p.cosmetics, id) ~= nil
end

-- Buys a cosmetic in one durable write (transact). The caller passes the
-- price from CosmeticsConfig. "refused" when it is already owned or the
-- player cannot afford it.
function Economy.buyCosmetic(player: Player, id: string, price: number): PlateRegistry.Outcome
	return Economy.transact(player, function(p: Profile): boolean
		if profileOwns(p, id) or p.cash < price then
			return false
		end
		p.cash -= price
		table.insert(p.cosmetics, id)
		return true
	end)
end

-- Sets one slot of a car's look. Kept in memory; the next save writes it
-- (like setEquipped). A cosmetic slot takes an owned id of that slot's
-- category; nil or the stock id clears it. Slot "plate" takes any plate key
-- or nil: CosmeticsService checks plate ownership. False if refused.
function Economy.setLook(player: Player, carId: string, slot: string, value: string?): boolean
	local p = profiles[player]
	if not p then
		return false
	end
	local look: CarLook.Look = p.looks[carId] or {}
	if slot == "plate" then
		look.plate = value
	elseif table.find(CarLook.EXTRAS, slot) then
		-- On (nil) or off: nothing to own. CosmeticsService checks the car
		-- has one that comes off.
		if value ~= nil and value ~= CarLook.OFF then
			return false
		end
		(look :: any)[slot] = value
	elseif slot == CarLook.MODS then
		-- Free for now, so nothing to own. CosmeticsService checks it against
		-- the car's kit.
		if value ~= nil and not CarMods.isWord(value) then
			return false
		end
		look.mods = value
	else
		if not table.find(CarLook.SLOTS, slot :: any) then
			return false
		end
		if value ~= nil then
			local item = CosmeticsConfig.find(value)
			if not item or (item.category :: string) ~= slot or not profileOwns(p, value) then
				return false
			end
			if CosmeticsConfig.isStock(value) then
				value = nil
			end
		end
		(look :: any)[slot] = value
	end
	-- An all-factory look is dropped rather than saved empty.
	if next(look) == nil then
		(p.looks :: any)[carId] = nil
	else
		p.looks[carId] = look
	end
	publish(player)
	return true
end

-- True if the player may drive this car: a starter, or bought (Shop).
function Economy.ownsCar(player: Player, carId: string): boolean
	local p = profiles[player]
	return Shop.ownsCar(if p then p.cars else {}, carId)
end

-- Whether the player may drive a car they do not own because it is rented
-- now (os.time).
function Economy.renting(player: Player, carId: string): boolean
	local p = profiles[player]
	return p ~= nil and Shop.rented(p.rentals, carId, os.time())
end

-- Rents a car for `seconds` at `price` in one durable write: from now, or
-- on from the end of a rental still running. Rentals past their time are
-- dropped in the same write.
function Economy.rentCar(player: Player, carId: string, price: number, seconds: number): PlateRegistry.Outcome
	return Economy.transact(player, function(p: Profile): boolean
		if p.cash < price then
			return false
		end
		local now = os.time()
		for id, untilT in p.rentals do
			if untilT <= now then
				p.rentals[id] = nil
			end
		end
		p.cash -= price
		p.rentals[carId] = math.max(p.rentals[carId] or 0, now) + seconds
		return true
	end)
end

-- Gives the player a pack they own (ShopService: the pass was seen). One
-- durable write where the profile can be saved; where it cannot, the pack
-- lasts the session and is given again at the next join. "refused": all of
-- it was given before.
function Economy.grantPack(player: Player, packId: string): PlateRegistry.Outcome
	local now = os.time()
	local function give(p: Profile): boolean
		return Shop.grantPack(p :: any, packId, now)
	end
	if store and savable[player] then
		return Economy.transact(player, give)
	end
	local p = profiles[player]
	if not p then
		return "error"
	end
	local changed = give(p)
	publish(player)
	return if changed then "ok" else "refused"
end

-- Takes a pack back (ShopService's testPass, off: Studio and testers).
-- Durable where the profile can be saved, or the next join brings it back.
function Economy.dropPack(player: Player, packId: string): PlateRegistry.Outcome
	local function drop(p: Profile): boolean
		return Shop.dropPack(p :: any, packId)
	end
	if store and savable[player] then
		return Economy.transact(player, drop)
	end
	local p = profiles[player]
	if not p then
		return "error"
	end
	local changed = drop(p)
	publish(player)
	return if changed then "ok" else "refused"
end

-- Picks the player's starter car, once: it is theirs like a bought one.
-- One durable write where the profile can be saved; where it cannot (no
-- store, a failed load) the pick lasts the session, so a new player is
-- never left without a car. "refused": a starter is picked already.
function Economy.chooseStarter(player: Player, carId: string): PlateRegistry.Outcome
	local function pick(p: Profile): boolean
		if p.starter ~= nil then
			return false
		end
		p.starter = carId
		if not table.find(p.cars, carId) then
			table.insert(p.cars, carId)
		end
		return true
	end
	if store and savable[player] then
		return Economy.transact(player, pick)
	end
	local p = profiles[player]
	if not p then
		return "error"
	end
	local picked = pick(p)
	publish(player)
	return if picked then "ok" else "refused"
end

-- Marks the first plate's free roll used. Kept in memory; the next save
-- writes it (the plate itself was a durable write of its own).
function Economy.setRolled(player: Player)
	local p = profiles[player]
	if p and not p.rolled then
		p.rolled = true
		publish(player)
	end
end

-- Stars or unstars a drop to be told when it is back (the store's
-- wishlist). Kept in memory; the next save writes it. False if refused: an
-- unknown or owned item, or a full list.
function Economy.setWish(player: Player, id: string, on: boolean): boolean
	local p = profiles[player]
	if not p or not CosmeticsConfig.find(id) then
		return false
	end
	-- Ones bought since they were starred make room first.
	for i = #p.wishlist, 1, -1 do
		if profileOwns(p, p.wishlist[i]) then
			table.remove(p.wishlist, i)
		end
	end
	local at = table.find(p.wishlist, id)
	if on then
		if profileOwns(p, id) then
			return false
		end
		if not at then
			if #p.wishlist >= StoreConfig.wishlistMax then
				return false
			end
			table.insert(p.wishlist, id)
		end
	elseif at then
		table.remove(p.wishlist, at)
	end
	publish(player)
	return true
end

-- A copy of the player's look for one car ({} when nothing is chosen).
function Economy.look(player: Player, carId: string): CarLook.Look
	local p = profiles[player]
	local look = if p then p.looks[carId] else nil
	-- A pack's car on a test drive wears the pack, as its showroom has it.
	local pack = if look then nil else Shop.packOf(carId)
	if pack and not Economy.ownsCar(player, carId) then
		return table.clone(ShopConfig.packs[pack].look) :: any
	end
	return if look then table.clone(look) else {}
end

function Economy.release(player: Player)
	Economy.save(player)
	profiles[player] = nil
	savable[player] = nil
	writing[player] = nil
end

function Economy.profile(player: Player): Profile?
	return profiles[player]
end

-- Returns the new balance. Amounts are always computed on the server.
function Economy.award(player: Player, cash: number): number
	local p = profiles[player]
	if not p or cash <= 0 then
		return if p then p.cash else 0
	end
	p.cash += math.floor(cash)
	publish(player)
	return p.cash
end

-- Returns true when this is a new personal best.
function Economy.recordScore(player: Player, points: number): boolean
	local p = profiles[player]
	if not p then
		return false
	end
	local sessionBest = (tonumber(player:GetAttribute("SessionBest")) or 0)
	if points > sessionBest then
		player:SetAttribute("SessionBest", points)
	end
	if points <= p.bestScore then
		return false
	end
	p.bestScore = points
	publish(player)
	return true
end

function Economy.step(dt: number, autosaveSeconds: number)
	autosaveTimer += dt
	if autosaveTimer < autosaveSeconds then
		return
	end
	autosaveTimer = 0
	for _, player in Players:GetPlayers() do
		-- A write already in flight (most likely a plate transaction) has
		-- the lock; queuing this autosave behind it would just make it wait
		-- on Economy.save's own lock() (fix 4, 2026-09-27 review) instead of
		-- being skipped this cycle as before. The leave-save and shutdown
		-- save still go through Economy.save and wait on the lock as they
		-- always have — only the periodic autosave skips a busy player.
		if savable[player] and not writing[player] then
			task.spawn(Economy.save, player)
		end
	end
end

function Economy.start()
	store, storeKind = Stores.open(STORE_NAME)
	if storeKind == "none" then
		warn("[Hajwala] no DataStore, cash will not persist")
	end

	Players.PlayerAdded:Connect(function(player)
		task.spawn(Economy.load, player)
	end)
	Players.PlayerRemoving:Connect(Economy.release)
	for _, player in Players:GetPlayers() do
		task.spawn(Economy.load, player)
	end

	game:BindToClose(function()
		if RunService:IsStudio() then
			return
		end
		local pending = 0
		for _, player in Players:GetPlayers() do
			pending += 1
			task.spawn(function()
				Economy.save(player)
				pending -= 1
			end)
		end
		local deadline = os.clock() + 20
		while pending > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return Economy
