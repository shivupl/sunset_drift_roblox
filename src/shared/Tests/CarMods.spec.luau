--!strict
-- The body mods' rules (Shared.CarMods), on the Kamri '07's kit.
local CarMods = require(script.Parent.Parent.CarMods)
local Tests = require(script.Parent)
type T = Tests.T

local CAR = "kamri07"

local function all(_: string): boolean
	return true
end

return function(t: T)
	local kit = CarMods.kitOf(CAR) :: CarMods.Kit
	t.ok(CarMods.kitOf("krown_vik") == nil, "a car without a kit has none")

	-- The word: saved data, so its letters and digits are pinned.
	t.eq(CarMods.encode(CAR, { front_bumper = "off", rear_bumper = "left corner cut", mirror_hanger = "beads" }), "A1B2d1", "slots and options keep their places")
	t.eq(CarMods.encode(CAR, {}), nil, "no mods, no word")
	t.eq(CarMods.encode(CAR, { front_bumper = "stock", seats = "velvet" }), nil, "stock and unknown options are not written")
	t.eq(CarMods.clean(CAR, "B2A1Z9"), "A1B2", "clean drops junk and sorts")
	t.eq(CarMods.clean(CAR, "A9"), nil, "an option the slot has not got is dropped")
	t.eq(CarMods.clean("krown_vik", "A1"), nil, "a car without a kit keeps no mods")
	t.ok(not CarMods.isWord(("A1"):rep(33)), "a word has a longest length")
	local full: CarMods.Choices = {}
	for _, slot in kit.slots do
		full[slot.id] = slot.options[#slot.options]
	end
	local fullWord = CarMods.encode(CAR, full)
	t.ok(CarMods.isWord(fullWord), "every slot at once still fits")
	t.eq(CarMods.clean(CAR, fullWord), fullWord, "and comes back the same")

	-- Every table of the kit names things that are there.
	for name, piece in kit.pieces do
		t.ok(CarMods.meshId(CAR, name) ~= nil, `{name} has a mesh`)
		t.ok(#piece.sizeM == 3 and #piece.offsetM == 3, `{name} has a size and a place`)
	end
	for option, names in kit.wheelSets do
		for _, name in names do
			t.ok(kit.pieces[name] ~= nil, `wheel {option}: {name} is a piece`)
		end
	end

	local function built(choices: CarMods.Choices, look: any?, have: ((string) -> boolean)?): CarMods.Built?
		return CarMods.resolve(CAR, CarMods.encode(CAR, choices), look or {}, have or all)
	end
	local function has(b: CarMods.Built?, name: string): boolean
		return b ~= nil and table.find(b.pieces, name) ~= nil
	end

	t.ok(built({}) == nil, "no mods: the car is untouched")

	local off = built({ front_bumper = "off" })
	t.ok(off ~= nil and off.hide.P107 == true, "the front bumper comes off")
	t.ok(off ~= nil and off.platesOff == "PlateFront", "and the front plate with it")
	t.ok(not has(off, "Emblem_Front"), "and the badge that sat on it")

	local fenders = built({ fenders = "both off" })
	t.ok(fenders ~= nil and fenders.hide.P124 == true and fenders.hide.P127 == true, "both fenders off hides both")

	t.ok(built({ brace = "bar" }) == nil or not has(built({ brace = "bar" }), "Brace"), "the strut bar needs the bonnet off")

	local tips = built({ exhaust = "open side pipe" })
	t.ok(tips ~= nil and tips.sidePipe, "the side pipe moves the exhaust")
	local garages = built({ exhaust = "open side pipe", stance = "low" }, { exhaust = "exhaust_twin" })
	t.ok(garages ~= nil and not garages.sidePipe, "it stands back for the garage's own tips")
	local stock = built({ exhaust = "open side pipe" }, { exhaust = "exhaust_stock" })
	t.ok(stock ~= nil and stock.sidePipe, "but not for the factory's")

	-- A mesh that is not here leaves its slot stock, so nothing is hidden
	-- with nothing in its place.
	local lacking = built({ front_bumper = "left corner cut", stance = "low" }, nil, function(piece)
		local p = kit.pieces[piece]
		return p.slot ~= "front_bumper"
	end)
	t.ok(lacking ~= nil and not lacking.hide.P107, "a missing mesh leaves the bumper on")
	local noWheel = built({ wheels = "black steel", stance = "low" }, nil, function(piece)
		return piece ~= "B_Tyre"
	end)
	t.ok(noWheel ~= nil and noWheel.wheel == nil, "a missing tyre leaves the car's own wheels")

	-- The page: every option of every slot has its card (or is held back for
	-- a picture), and a tap turns it on, a second one off.
	local seen: { [string]: boolean } = {}
	for _, view in { "builds", "body", "wheels", "extras" } do
		for _, card in CarMods.cards(CAR, view) do
			t.ok(not seen[card.key], `{card.key} is on the page once`)
			seen[card.key] = true
			local word = CarMods.tapped(CAR, {}, card)
			if card.key == "build/0" then
				t.eq(word, nil, "the stock build is no mods")
			else
				t.ok(CarMods.isOn(CAR, { mods = word }, card), `{card.key} goes on`)
				t.ok(not CarMods.isOn(CAR, { mods = CarMods.tapped(CAR, { mods = word }, card) }, card), `{card.key} comes off`)
			end
		end
	end
	for _, slot in kit.slots do
		for i = 2, #slot.options do
			t.ok(seen[`{slot.id}/{slot.options[i]}`] or not CarMods.offered(CAR, slot.id, slot.options[i]), `{slot.id}/{slot.options[i]} has a card`)
		end
	end
	t.eq(#CarMods.cards(CAR, "builds"), 1 + #kit.builds, "every build has its card")
	for _, build in kit.builds do
		for slot, option in build.kit do
			local def
			for _, s in kit.slots do
				if s.id == slot then
					def = s
				end
			end
			t.ok(def ~= nil and table.find(def.options, option) ~= nil, `{build.name}: {slot} has {option}`)
		end
	end
end
