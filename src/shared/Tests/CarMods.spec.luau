--!strict
-- The body mods' rules (Shared.CarMods), on every car with a street kit.
local StreetKits = script.Parent.Parent.StreetKits
local CarMods = require(script.Parent.Parent.CarMods)
local ConfigLoader = require(script.Parent.Parent.ConfigLoader)
local CarCosmeticMounts = require(script.Parent.Parent.CarCosmeticMounts)
local Menu = require(StreetKits.Menu)
local Slots = require(StreetKits.Slots)
local Tests = require(script.Parent)
type T = Tests.T

local CARS = { "akord", "altema", "kabris", "kamri07", "kamri12", "karolla", "krownvik", "krownvikfleet", "sonatta" }

local function all(_: string): boolean
	return true
end
local function options(slot: string): { string }
	for _, s in CarMods.saved do
		if s.id == slot then
			return s.options
		end
	end
	return {}
end
local function held(slot: string): boolean
	return table.find(Menu.held, slot) ~= nil
end

-- The saved word, pinned: these are in players' saves.
local function word(t: T)
	local CAR = "kamri07"
	t.ok(CarMods.kitOf("krown_vik") == nil, "a car without a kit has none")
	t.eq(CarMods.encode(CAR, { front_bumper = "off", rear_bumper = "left corner cut", mirror_hanger = "beads" }), "A1B2d1", "slots and options keep their places")
	t.eq(CarMods.encode(CAR, { misc_front = "on", misc_engine = "on", dust = "on" }), "T1e1h1", "and the special parts theirs")
	t.eq(CarMods.encode(CAR, {}), nil, "no mods, no word")
	t.eq(CarMods.encode(CAR, { front_bumper = "stock", seats = "velvet" }), nil, "stock and unknown options are not written")
	t.eq(CarMods.clean(CAR, "B2A1Z9"), "A1B2", "clean drops junk and sorts")
	t.eq(CarMods.clean(CAR, "A9"), nil, "an option the slot has not got is dropped")
	t.eq(CarMods.clean("krown_vik", "A1"), nil, "a car without a kit keeps no mods")
	t.ok(not CarMods.isWord(("A1"):rep(33)), "a word has a longest length")
	t.ok(not CarMods.isWord("nonsense") and not CarMods.isWord("A1~") and not CarMods.isWord("A1~zz"), "junk is no word")
	t.eq(CarMods.encode("akord", { seats = "white" }), nil, "the Kamri's own menus are the Kamri's")

	-- The stance: a character a slider, or no stance at all.
	local low = CarMods.stanceCode({ front = -30, rear = 60, camberFront = 2.5, widthRear = 35, tyreSize = 95 })
	t.eq(low, "as500e7", "the sliders keep their places")
	local back = CarMods.stanceValues(low) :: CarMods.Values
	t.ok(back.front == -30 and back.rear == 60 and back.camberFront == 2.5 and back.widthRear == 35 and back.tyreSize == 95, "and come back the same")
	t.eq(CarMods.stanceCode({}), CarMods.STOCK, "all where they came is stock")
	t.eq(CarMods.clean(CAR, "A1~" .. low), "A1~" .. low, "a word with a stance")
	t.eq(CarMods.clean(CAR, "~" .. low), "~" .. low, "a stance alone")
	t.ok(not CarMods.isWord("A1~zzzzzzz"), "a slider past its end is no stance")
	-- The first kit's four presets, saved as J1 to J4.
	for i = 1, 4 do
		local old = CarMods.clean(CAR, `A1J{i}`)
		t.ok(old ~= nil and string.sub(old, 1, 3) == "A1~", `J{i} is in the sliders' numbers now`)
	end
	t.eq(CarMods.clean("akord", "J1"), nil, "no other car had them")
end

local function car(t: T, CAR: string)
	local kit = CarMods.kitOf(CAR) :: CarMods.Kit
	t.eq(kit.carId, CAR, `{CAR}: its own kit`)
	local owned: { [string]: boolean } = {}
	for _, piece in ConfigLoader.entry(CAR).body.pieces do
		owned[piece.name] = true
	end

	-- Every option of the kit is in the saved order; every slot at once fits.
	local full: CarMods.Choices = {}
	local slots = table.clone(Slots.slots) :: { any }
	for _, slot in (kit.extraSlots or {}) :: { any } do
		table.insert(slots, slot)
	end
	for _, slot in slots do
		for _, option in slot.options do
			t.ok(table.find(options(slot.id), option) ~= nil, `{CAR}: {slot.id}/{option} has a place in the word`)
		end
		if not held(slot.id) then
			full[slot.id] = slot.options[#slot.options]
		end
	end
	full.stance = CarMods.stanceCode({ front = -80, tyreSize = 88 })
	local fullWord = CarMods.encode(CAR, full)
	t.ok(CarMods.isWord(fullWord), `{CAR}: every slot at once still fits`)
	t.eq(CarMods.clean(CAR, fullWord), fullWord, `{CAR}: and comes back the same`)
	t.eq(CarMods.clean(CAR, CarMods.encode(CAR, { wheels = "black steel", dust = "on" })), "T1", `{CAR}: held slots are dropped`)

	-- The kit names things that are there.
	for name, piece in kit.pieces do
		t.ok(CarMods.meshId(CAR, name) ~= nil, `{CAR}: {name} has a mesh`)
		t.ok(not owned[name], `{CAR}: {name} is no name of the car's own`)
		t.ok(piece.like == nil or owned[piece.like], `{CAR}: {name} is like a piece there is`)
	end
	for whole, parts in kit.splits do
		t.ok(owned[whole] == true, `{CAR}: {whole} is there to cut`)
		for _, name in parts do
			t.ok(kit.pieces[name] ~= nil, `{CAR}: {whole}'s {name} is a piece`)
		end
	end
	for slot, choices in kit.hides do
		for option, names in choices do
			for _, name in names do
				t.ok(owned[name] or kit.pieces[name] ~= nil, `{CAR}: {slot}/{option} takes off {name}`)
			end
		end
	end
	for option, names in kit.wheelSets do
		for _, name in names do
			t.ok(kit.pieces[name] ~= nil, `{CAR}: wheel {option}: {name} is a piece`)
		end
	end
	for _, name in kit.caliperPieces do
		t.ok(owned[name] == true, `{CAR}: caliper {name}`)
	end

	local function built(choices: CarMods.Choices, have: ((string) -> boolean)?): CarMods.Built?
		return CarMods.resolve(CAR, CarMods.encode(CAR, choices), {}, have or all)
	end
	local function has(b: CarMods.Built?, name: string): boolean
		return b ~= nil and table.find(b.pieces, name) ~= nil
	end
	t.ok(built({}) == nil, `{CAR}: no mods, no pieces`)
	local off = built({ front_bumper = "off" })
	t.ok(off ~= nil and next(off.hide) ~= nil, `{CAR}: the front bumper comes off`)
	t.eq(off and off.platesOff, "PlateFront", `{CAR}: and the front plate with it`)
	local holders = built({ plates = "empty holders" })
	t.eq(holders and holders.platesOff, "all", `{CAR}: empty holders hold none`)
	local fender = built({ fenders = "both off" })
	t.ok(fender ~= nil and next(fender.hide) ~= nil, `{CAR}: the fenders come off`)
	t.ok(not has(built({ dust = "on", front_bumper = "off" }), "Dust_FrontCorner_L"), `{CAR}: no dust where the bumper was`)
	-- A mesh that is not here leaves its slot stock; one that a cut panel was
	-- to become leaves the panel whole.
	local lacking = built({ front_bumper = "left corner cut", dust = "on" }, function(piece)
		return kit.pieces[piece].slot ~= "front_bumper"
	end)
	t.ok(lacking ~= nil and has(lacking, "Dust_FrontCorner_L"), `{CAR}: a missing cut leaves the bumper on`)
	local whole = built({ fenders = "left off", dust = "on" }, function(piece)
		return kit.pieces[piece].slot ~= "split"
	end)
	for name in kit.splits do
		t.ok(whole ~= nil and not whole.hide[name], `{CAR}: {name} stays whole without its parts`)
	end
	-- With only the meshes it asks for here, nothing chosen is dropped.
	for _, choices in { full, { front_bumper = "both corners cut", rear_bumper = "off", dust = "on", misc_front = "on" } } do
		local w = CarMods.encode(CAR, choices :: CarMods.Choices)
		local ids = CarMods.needed(CAR, w, {})
		local want = CarMods.resolve(CAR, w, {}, all) :: CarMods.Built
		local got = CarMods.resolve(CAR, w, {}, function(piece)
			return table.find(ids, CarMods.meshId(CAR, piece) :: number) ~= nil
		end) :: CarMods.Built
		t.eq(#got.pieces, #want.pieces, `{CAR}: what it needs is all it needs`)
		t.ok(#CarMods.needed(CAR, w, {}, true) < #ids, `{CAR}: another player's car is lighter`)
	end

	-- The stance: never through the ground or the panels, and stock is level.
	local slammed = CarMods.stanceNow(CAR, { stance = CarMods.stanceCode({ front = -80, rear = -80, widthFront = 60, widthRear = 60 }) })
	t.ok(slammed.front > -80 and slammed.front <= 60 and slammed.rear <= 60, `{CAR}: wide wheels keep the body up ({slammed.front}, {slammed.rear})`)
	t.ok(slammed.widthFront >= 10 and slammed.widthRear == 60, `{CAR}: and still go out ({slammed.widthFront}, {slammed.widthRear})`)
	local level = CarMods.level(kit)
	t.ok(level.size == 1 and level.downM == 0 and level.front.upM == kit.stance.bodyLevelM.front, `{CAR}: stock stands at its level`)

	-- The page: every option of every slot is in one family, once (or held
	-- back), it goes on and it comes off.
	local seen: { [string]: boolean } = {}
	local function option(family: CarMods.Family, slot: string, id: string)
		local key = `{slot}/{id}`
		t.ok(not seen[key], `{CAR}: {key} is on the page once`)
		seen[key] = true
		local look = { mods = CarMods.set(CAR, {}, slot, id) }
		t.eq(CarMods.shown(CAR, look)[slot], id, `{CAR}: {key} goes on`)
		t.ok(CarMods.count(CAR, look, family) >= 1, `{CAR}: {key} counts in {family.id}`)
		t.eq(CarMods.decode(CAR, (CarMods.set(CAR, look, slot, CarMods.STOCK)))[slot], nil, `{CAR}: {key} comes off`)
	end
	for _, family in CarMods.families(CAR) do
		t.ok(CarMods.family(CAR, family.id) == family, `{family.id} is found`)
		for _, card in CarMods.cards(CAR, family.id) do
			t.ok(CarMods.isOn(CAR, { mods = CarMods.tapped(CAR, {}, card) }, card), `{CAR}: {card.key} goes on`)
			for slot in card.build do
				t.ok(not held(slot), `{CAR}: {card.name} has no {slot}`)
			end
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
	for _, slot in slots do
		for i = 2, #slot.options do
			t.eq(seen[`{slot.id}/{slot.options[i]}`] == true, not held(slot.id), `{CAR}: {slot.id}/{slot.options[i]} is on the page unless held`)
		end
	end
	t.eq(#CarMods.cards(CAR, "builds"), 1 + #Slots.builds, `{CAR}: every build has its card`)
	-- What a special part decides is not offered beside it.
	for misc, set in kit.misc do
		for slot in set.sets do
			t.ok(CarMods.stopped(CarMods.row(CAR, slot) :: CarMods.Row, { [misc] = "on" }) ~= nil, `{CAR}: {misc} has the {slot}`)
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
		t.ok((section.cards ~= nil) ~= (#section.entries > 0), `{section.id} is items or sliders`)
		for _, entry in section.entries do
			t.ok(entry.slot ~= nil or entry.cards ~= nil or #entry.subs > 0, `{entry.id} has something to choose`)
			for _, id in entry.panels do
				t.ok(isPanel[id] == true, `{entry.id}: {id} is a panel`)
			end
			local its: { string } = if entry.slot then { entry.slot } else {}
			for _, sub in entry.subs do
				table.insert(its, sub.slot)
				t.ok(not entry.faces or sub.picture ~= nil, `{entry.id}: {sub.slot} has its picture`)
			end
			for _, slot in its do
				t.ok(CarMods.row(CAR, slot) ~= nil, `{entry.id}: {slot} has a row`)
				t.ok(placed[slot] == nil or slot == "bumper_finish", `{slot} is in one item`)
				placed[slot] = section.id
			end
		end
	end
	t.eq(table.concat(ids, " "), "body stance extra", "three sections")
	-- As yes-or-no lines: every option of a family can be reached by them, a
	-- tap always turns what the line reads, and what cannot be turned says why.
	for _, family in CarMods.families(CAR) do
		local reached: { [string]: boolean } = {}
		for _, group in CarMods.lines(CAR, family.id) do
			for _, line in group do
				for _, now in options(line.slot) do
					local to = line.flip[now]
					local was = CarMods.reads(line, { [line.slot] = now })
					if to then
						t.ok(CarMods.reads(line, { [line.slot] = to }) ~= was, `{line.name}: a tap on {now} turns it`)
						reached[`{line.slot}/{to}`] = true
					else
						t.ok(not was and line.says ~= nil, `{line.name}: {now} says why it is stuck`)
					end
				end
			end
		end
		for _, row in family.rows do
			t.ok(placed[row.slot] ~= nil, `{row.slot} is in a section`)
			for _, now in options(row.slot) do
				t.ok(reached[`{row.slot}/{now}`] == true, `{row.slot}/{now} is reached by a line`)
			end
		end
	end
	local brace = CarMods.row(CAR, "brace") :: CarMods.Row
	t.ok(CarMods.stopped(brace, {}) ~= nil and CarMods.stopped(brace, { bonnet = "off" }) == nil, "the strut bar shows with the bonnet off")
	t.eq(CarMods.decode(CAR, (CarMods.set(CAR, {}, "misc_engine", "on"))).bonnet, "off", `{CAR}: its engine takes the bonnet off`)

	-- By the car's own panels.
	local behind: { [string]: boolean } = {}
	for _, panel in CarMods.panels(CAR) do
		t.ok((panel.cards ~= nil) ~= (#panel.slots > 0), `panel {panel.id} is parts or cards`)
		t.ok((panel.wheels == true) ~= (#panel.pieces > 0), `{CAR}: panel {panel.id} has a shape`)
		for _, name in panel.pieces do
			t.ok(owned[name] or CarMods.meshId(CAR, name) ~= nil, `{CAR}: panel {panel.id}: {name} is a piece`)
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
		if panel.id == "fender_left" then
			t.eq(CarMods.struck(panel, { fenders = "right off" }), "both off", "the left fender off too")
			t.eq(CarMods.struck(panel, { fenders = "both off" }), "right off", "the left fender back alone")
		end
	end
	for slot, section in placed do
		t.ok(section ~= "body" or behind[slot] == true, `{slot} is behind a panel`)
	end
end

return function(t: T)
	word(t)
	t.eq(#StreetKits.Cars:GetChildren(), #CARS, "every kit is tested")
	for _, id in CARS do
		car(t, id)
	end
	-- The drift kit's switch and the street kit are one car's.
	for id, mounts in CarCosmeticMounts.cars do
		t.ok(mounts.extra == nil or CarMods.kitOf(id) == nil or id == "karolla", `{id}: CarCosmetics turns its {mounts.extra and mounts.extra.slot} off under mods`)
	end
end
