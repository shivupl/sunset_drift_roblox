--!strict
-- The mods show of a pack's car (ModShow, GarageConfig.packs.mods): every step
-- is a part the car really has, the turn closes without a jump, and the pictures
-- in the store wear only what the garage sells.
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
		for i, look in show.reel do
			real(look.set, `the store's look {i}`)
			t.ok(ModShow.word(carId, look.set, look.stance) ~= nil, `mods show: the store's look {i} is not the plain car`)
		end
		local ids: { [string]: boolean } = {}
		for _, step in show.steps do
			t.ok(ids[step.id] == nil, `mods show: {step.id} once`)
			ids[step.id] = true
			t.ok(step.name ~= "" and step.name == string.upper(step.name), `mods show: {step.id} is named`)
			t.ok(step.set ~= nil or step.stance ~= nil, `mods show: {step.id} does something`)
			if step.set then
				real(step.set, step.id)
			end
			local long = (step.to - step.from) % 360
			t.ok(long >= 40, `mods show: {step.id} stays long enough to be seen`)
			t.ok(ModShow.isOn(step, step.from), `mods show: {step.id} is on where it begins`)
			t.ok(not ModShow.isOn(step, step.to), `mods show: {step.id} is off where it ends`)
			t.ok(not ModShow.isOn(step, step.from - 1), `mods show: {step.id} is off before it begins`)
		end

		-- All the way round: something is always named, a whole turn on is the
		-- same look, and no more than two parts change in sight at once (the nose's go
		-- back together while the tail is to you).
		local last: CarMods.Choices? = nil
		for deg = 0, 360 do
			local choices, stance, named = ModShow.at(show, deg)
			t.ok(named ~= nil, `mods show: something is named at {deg}`)
			local again, stanceAgain = ModShow.at(show, deg + 360)
			t.eq(ModShow.word(carId, choices, stance), ModShow.word(carId, again, stanceAgain), `mods show: a turn on, the same look at {deg}`)
			if last then
				local changed = 0
				for slot, option in choices do
					changed += if last[slot] ~= option then 1 else 0
				end
				for slot in last do
					changed += if choices[slot] == nil then 1 else 0
				end
				t.ok(changed <= (if math.abs(deg - 180) < 30 then 4 else 2), `mods show: at most two parts change at {deg} (it was {changed})`)
			end
			last = choices
		end
	end
end
