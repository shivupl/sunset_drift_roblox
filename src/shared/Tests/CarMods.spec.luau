--!strict
-- The body mods' rules (Shared.CarMods), on the Kamri '07's kit.
local CarMods = require(script.Parent.Parent.CarMods)
local ConfigLoader = require(script.Parent.Parent.ConfigLoader)
local Menu = require(script.Parent.Parent.CarKits.Kamri07Menu)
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
		if not table.find(Menu.held, slot.id) then
			full[slot.id] = slot.options[#slot.options]
		end
	end
	local fullWord = CarMods.encode(CAR, full)
	t.ok(CarMods.isWord(fullWord), "every slot at once still fits")
	t.eq(CarMods.clean(CAR, fullWord), fullWord, "and comes back the same")

	-- What is out of the game for now (the owner, 2026-12-27) comes off a saved
	-- look and is in no build.
	local heldWord = CarMods.encode(CAR, { wheels = "black steel", write_door = "yard", stance = "low" })
	t.eq(CarMods.clean(CAR, heldWord), CarMods.encode(CAR, { stance = "low" }), "held slots are dropped")
	for _, card in CarMods.cards(CAR, "builds") do
		for _, slot in Menu.held do
			t.ok(card.build ~= nil and card.build[slot] == nil, `{card.name} has no {slot}`)
		end
	end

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

	-- (Held 2026-12-27: these run again the day the exhaust is back.)
	if not table.find(Menu.held, "exhaust") then
		local tips = built({ exhaust = "open side pipe" })
		t.ok(tips ~= nil and tips.sidePipe, "the side pipe moves the exhaust")
		local garages = built({ exhaust = "open side pipe", stance = "low" }, { exhaust = "exhaust_twin" })
		t.ok(garages ~= nil and not garages.sidePipe, "it stands back for the garage's own tips")
		local stock = built({ exhaust = "open side pipe" }, { exhaust = "exhaust_stock" })
		t.ok(stock ~= nil and stock.sidePipe, "but not for the factory's")
	end

	-- A mesh that is not here leaves its slot stock, so nothing is hidden
	-- with nothing in its place.
	local lacking = built({ front_bumper = "left corner cut", stance = "low" }, nil, function(piece)
		local p = kit.pieces[piece]
		return p.slot ~= "front_bumper"
	end)
	t.ok(lacking ~= nil and not lacking.hide.P107, "a missing mesh leaves the bumper on")

	-- With only the meshes it asks for here, nothing chosen is dropped: a
	-- piece a cut or a missing panel hides is not fetched, nor missed.
	for _, bumper in { "off", "left corner cut", "both corners cut" } do
		local word = CarMods.encode(CAR, { front_bumper = bumper, rear_bumper = bumper, dust = "on", fog_lamps = "yellow", film_bonnet = "torn", bonnet = "hammered" })
		local ids = CarMods.needed(CAR, word, {})
		local b = CarMods.resolve(CAR, word, {}, function(piece)
			return table.find(ids, CarMods.meshId(CAR, piece) :: number) ~= nil
		end)
		t.ok(has(b, "Dust_Roof"), `the dust stays on with the bumpers {bumper}`)
	end

	-- The page: every option of every slot is in one family, once (or held
	-- back), it goes on and it comes off.
	local seen: { [string]: boolean } = {}
	local function option(family: CarMods.Family, slot: string, id: string)
		local key = `{slot}/{id}`
		t.ok(not seen[key], `{key} is on the page once`)
		seen[key] = true
		local word = CarMods.set(CAR, {}, slot, id)
		local look = { mods = word }
		t.eq(CarMods.shown(CAR, look)[slot], id, `{key} goes on`)
		t.ok(CarMods.count(CAR, look, family) >= 1, `{key} counts in {family.id}`)
		t.eq(CarMods.decode(CAR, (CarMods.set(CAR, look, slot, CarMods.STOCK)))[slot], nil, `{key} comes off`)
	end
	for _, family in CarMods.families(CAR) do
		t.ok(CarMods.family(CAR, family.id) == family, `{family.id} is found`)
		for _, card in CarMods.cards(CAR, family.id) do
			if card.option and card.option ~= CarMods.STOCK then
				option(family, card.slot :: string, card.option)
			end
			local word = CarMods.tapped(CAR, {}, card)
			t.ok(CarMods.isOn(CAR, { mods = word }, card), `{card.key} goes on`)
		end
		for _, row in family.rows do
			t.ok((row.options ~= nil) ~= (row.switch ~= nil), `{row.slot} is a pick or a switch`)
			if row.switch then
				option(family, row.slot, row.switch)
			end
			for i, o in (row.options or {}) :: { CarMods.Option } do
				if i == 1 then
					t.eq(o.id, CarMods.STOCK, `{row.slot} starts with stock`)
				elseif o.more then
					for _, m in o.more do
						option(family, row.slot, m.id)
					end
				else
					option(family, row.slot, o.id)
				end
			end
		end
	end
	for _, slot in kit.slots do
		for i = 2, #slot.options do
			local held = table.find(Menu.held, slot.id) ~= nil
			t.eq(seen[`{slot.id}/{slot.options[i]}`] == true, not held, `{slot.id}/{slot.options[i]} is on the page unless held`)
		end
	end
	-- In three sections: every part of the page is in one item, once (black
	-- bumpers stand under both bumpers), and an item lights panels there are.
	local isPanel: { [string]: boolean } = {}
	for _, panel in CarMods.panels(CAR) do
		isPanel[panel.id] = true
	end
	local placed: { [string]: string } = {}
	local ids: { string } = {}
	for _, section in CarMods.sections(CAR) do
		table.insert(ids, section.id)
		t.ok((section.cards ~= nil) ~= (#section.entries > 0), `{section.id} is items or a slider`)
		for _, id in section.panels do
			t.ok(isPanel[id] == true, `{section.id}: {id} is a panel`)
		end
		for _, entry in section.entries do
			t.ok(entry.slot ~= nil or entry.cards ~= nil or #entry.subs > 0, `{entry.id} has something to choose`)
			for _, id in entry.panels do
				t.ok(isPanel[id] == true, `{entry.id}: {id} is a panel`)
			end
			local slots: { string } = if entry.slot then { entry.slot } else {}
			for _, sub in entry.subs do
				table.insert(slots, sub.slot)
			end
			for _, slot in slots do
				t.ok(CarMods.row(CAR, slot) ~= nil, `{entry.id}: {slot} has a row`)
				t.ok(placed[slot] == nil or slot == "bumper_finish", `{slot} is in one item`)
				placed[slot] = section.id
			end
		end
	end
	t.eq(table.concat(ids, " "), "body stance extra", "three sections")
	for _, family in CarMods.families(CAR) do
		for _, row in family.rows do
			t.ok(placed[row.slot] ~= nil, `{row.slot} is in a section`)
		end
	end
	-- As yes-or-no lines: every option of a family can be reached by them, a
	-- tap always turns what the line reads, and what cannot be turned says why.
	for _, family in CarMods.families(CAR) do
		local reached: { [string]: boolean } = {}
		for _, group in CarMods.lines(CAR, family.id) do
			for _, line in group do
				local options: { string } = {}
				for _, slot in kit.slots do
					if slot.id == line.slot then
						options = slot.options
					end
				end
				for _, option in options do
					local to = line.flip[option]
					local was = CarMods.reads(line, { [line.slot] = option })
					if to then
						t.ok(table.find(options, to) ~= nil, `{line.name}: {to} is an option`)
						t.ok(CarMods.reads(line, { [line.slot] = to }) ~= was, `{line.name}: a tap on {option} turns it`)
						reached[`{line.slot}/{to}`] = true
					else
						t.ok(not was and line.says ~= nil, `{line.name}: {option} says why it is stuck`)
					end
				end
			end
		end
		for _, row in family.rows do
			for _, slot in kit.slots do
				if slot.id == row.slot then
					for _, option in slot.options do
						t.ok(reached[`{row.slot}/{option}`] == true, `{row.slot}/{option} is reached by a line`)
					end
				end
			end
		end
	end
	local brace = CarMods.row(CAR, "brace") :: CarMods.Row
	t.ok(CarMods.stopped(brace, {}) ~= nil, "the strut bar waits under the bonnet")
	t.ok(CarMods.stopped(brace, { bonnet = "off" }) == nil, "and shows with it off")
	-- By the car's own panels: every part of the body is behind one, its shapes are
	-- pieces there are, and a tap goes to an option of the page and back.
	local owned: { [string]: boolean } = {}
	for _, piece in ConfigLoader.entry(CAR).body.pieces do
		owned[piece.name] = true
	end
	local behind: { [string]: boolean } = {}
	for _, panel in CarMods.panels(CAR) do
		t.ok((panel.cards ~= nil) ~= (#panel.slots > 0), `panel {panel.id} is parts or cards`)
		t.ok((panel.wheels == true) ~= (#panel.pieces > 0), `panel {panel.id} has a shape`)
		for _, name in panel.pieces do
			t.ok(owned[name] or CarMods.meshId(CAR, name) ~= nil, `panel {panel.id}: {name} is a piece`)
		end
		for _, slot in panel.slots do
			behind[slot] = true
		end
		if panel.tap then
			local slot = panel.slots[1]
			local on = CarMods.struck(panel, {}) :: string
			t.ok(seen[`{slot}/{on}`] == true, `panel {panel.id}: a tap is on the page`)
			t.eq(CarMods.struck(panel, { [slot] = on }), CarMods.STOCK, `panel {panel.id}: a second tap is back to stock`)
		end
	end
	for slot, section in placed do
		t.ok(section ~= "body" or behind[slot] == true, `{slot} is behind a panel`)
	end
	local left: CarMods.Panel? = nil
	for _, panel in CarMods.panels(CAR) do
		if panel.id == "fender_left" then
			left = panel
		end
	end
	t.eq(CarMods.struck(left :: CarMods.Panel, { fenders = "right off" }), "both off", "the left fender off too")
	t.eq(CarMods.struck(left :: CarMods.Panel, { fenders = "both off" }), "right off", "the left fender back alone")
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
