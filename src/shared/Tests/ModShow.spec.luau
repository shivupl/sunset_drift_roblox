--!strict
-- The mods show of a pack's car (ModShow, GarageConfig.packs.mods): every step
-- is a part the car really has, and every look comes round.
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
			t.ok(look.deg >= 0 and look.deg < 360, `mods show: {look.id} faces somewhere`)
			real(look.set, look.id)
			-- Under its panels: every one off, its own parts on.
			local bare = ModShow.bare(show, look.set)
			for slot, option in show.off do
				t.eq(bare[slot], option, `mods show: {look.id} has its {slot} off in the air`)
			end
			for slot, option in look.set do
				t.ok(show.off[slot] ~= nil or bare[slot] == option, `mods show: {look.id} keeps its {slot} in the air`)
			end
		end

		-- From wherever it starts, turning as it does: every look comes once, each
		-- with its own side to you, and then none is left.
		local every = show.spin * (GarageConfig.packs.fly.up + GarageConfig.packs.fly.down + GarageConfig.packs.fly.rest)
		for start = 0, 330, 30 do
			local done: { [string]: boolean } = {}
			local deg, n = start, 0
			while true do
				local look = ModShow.next(show, deg, done)
				if not look then
					break
				end
				t.ok(not done[look.id], `mods show: {look.id} comes once`)
				done[look.id] = true
				n += 1
				deg += every
			end
			t.eq(n, #show.looks, `mods show: all of them from {start}`)
		end
		local first = show.looks[1]
		local picked = ModShow.next(show, first.deg + 360, {})
		t.eq(if picked then picked.id else nil, first.id, "mods show: the one facing you first")
	end
end
