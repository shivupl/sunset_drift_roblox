--!strict
-- The mods show of a pack's car (ModShow, GarageConfig.packs.mods): every step
-- is a part the car really has, each comes once as its side does, and it ends.
local Shared = script.Parent.Parent
local CarMods = require(Shared.CarMods)
local ConfigLoader = require(Shared.ConfigLoader)
local GarageConfig = require(Shared.GarageConfig)
local ModShow = require(Shared.ModShow)
local ShopConfig = require(Shared.ShopConfig)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	t.ok(ModShow.of("starter") ~= nil, "mods show: the Starter's car has one")
	t.ok(ModShow.of("vip") == nil, "mods show: the VIP's has none")

	for packId, show in GarageConfig.packs.mods do
		local pack = ShopConfig.packs[packId]
		t.ok(pack ~= nil, `mods show: {packId} is a pack`)
		if not pack then
			continue
		end
		local carId = pack.car
		t.ok(ConfigLoader.catalog().cars[carId] ~= nil, `mods show: {carId} is a car`)
		t.ok(ModShow.count(carId) > 0, `mods show: the garage has parts for {carId}`)
		t.ok(show.spin > 0 and show.spin <= 40, "mods show: it turns slowly")

		-- What a word keeps of a choice is what the car has of it.
		local function real(set: CarMods.Choices, what: string)
			for slot, option in set do
				local one: CarMods.Choices = { [slot] = option }
				local word = CarMods.encode(carId, one)
				local back = if word then CarMods.decode(carId, word) else nil
				t.ok(back ~= nil and back[slot] == option, `mods show: {what}: {carId} has {slot} "{option}"`)
			end
		end
		real(show.face, "the card")
		real(show.off, "the panels off")
		t.ok(show.whole ~= nil, "mods show: a whole car's line ends somewhere")
		local ids: { [string]: boolean } = {}
		for _, look in show.looks do
			t.ok(ids[look.id] == nil, `mods show: {look.id} once`)
			ids[look.id] = true
			t.ok(look.name ~= "" and look.name == string.upper(look.name), `mods show: {look.id} is named`)
			t.ok(ModShow.word(carId, look.set, look.stance) ~= nil, `mods show: {look.id} is not the plain car`)
			t.ok(look.at >= 0 and look.at < 360, `mods show: {look.id} has a side`)
			real(look.set, look.id)
		end
		for finish, slot in show.tints do
			t.ok(show.off[slot] ~= nil, `mods show: {finish} is a panel's`)
		end

		-- Between two: what it changes is off in the air, the rest as it was.
		local was: CarMods.Choices = {}
		for _, look in show.looks do
			local air, any = ModShow.air(show, was, look.set, false)
			local changes = false
			for slot, option in show.off do
				local a, b = was[slot] or CarMods.STOCK, look.set[slot] or CarMods.STOCK
				if a ~= b then
					changes = true
					t.ok((air[slot] or CarMods.STOCK) ~= CarMods.STOCK, `mods show: {look.id} has its {slot} off in the air`)
				else
					t.ok((air[slot] or CarMods.STOCK) == b or air[slot] == option, `mods show: {look.id} leaves its {slot}`)
				end
			end
			t.ok(any or not changes, `mods show: {look.id} flies what it changes`)
			for slot, option in look.set do
				t.ok(show.off[slot] ~= nil or air[slot] == option, `mods show: {look.id} keeps its {slot} in the air`)
			end
			real(air, look.id .. " in the air")
			was = look.set
		end
		t.eq(ModShow.ahead(show, show.looks[1].at, {}), 0, "mods show: the first is there")
		t.eq(ModShow.ahead(show, show.looks[1].at - 90, {}), 90, "mods show: or a quarter turn off")
		local wing = ModShow.air(show, {}, { fenders = "left off" }, false)
		t.eq(wing.fenders, "left off", "mods show: the wing that stays on stays")
		t.eq(wing.bonnet, nil, "mods show: and the bonnet with it")
		local all = ModShow.air(show, was, {}, true)
		for slot, option in show.off do
			t.eq(all[slot], option, `mods show: {slot} is off when all are`)
		end

		-- Turning as it does, played as it is (Garage/ModsPlay): each comes once, in
		-- order, on its own side, within a turn of the first; then it ends.
		local F = GarageConfig.packs.fly
		local flight = F.up + F.down + 0.25
		for start = show.first.from, show.first.to, 11 do
			local done: { [string]: boolean } = {}
			local deg, ready, n, now = start, flight + F.rest, 0, 0
			local over = false
			was = {}
			while now < 90 and not over do
				now += 1 / 30
				deg += show.spin / 30
				if now >= ready then
					local look = ModShow.next(show, deg % 360, done)
					if look then
						n += 1
						t.eq(look.id, show.looks[n].id, `mods show: {look.id} in its place from {start}`)
						t.ok((deg - look.at) % 360 <= show.span, `mods show: {look.id} faces you`)
						done[look.id] = true
						local _, any = ModShow.air(show, was, look.set, false)
						ready = now + F.rest + (if any then flight else 0)
						was = look.set
					else
						over = ModShow.home(show, deg % 360, done)
					end
				end
			end
			t.ok(over, `mods show: it ends, from {start}`)
			t.eq(n, #show.looks, `mods show: all of them from {start}`)
			t.ok(now < 1.3 * 360 / show.spin, `mods show: in a turn and a bit from {start}`)
		end
	end
end
