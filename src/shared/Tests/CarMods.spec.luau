--!strict
-- The body mods' rules (Shared.CarMods), on every car with a street kit.
local StreetKits = script.Parent.Parent.StreetKits
local CarMods = require(script.Parent.Parent.CarMods)
local ConfigLoader = require(script.Parent.Parent.ConfigLoader)
local GarageConfig = require(script.Parent.Parent.GarageConfig)
local CarCosmeticMounts = require(script.Parent.Parent.CarCosmeticMounts)
local Menu = require(StreetKits.Menu)
local Ours = require(StreetKits.Ours)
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
	local low = CarMods.stanceCode({ front = -30, rear = 60, camberFront = 2.5, widthRear = 35 })
	t.eq(low, "as500e", "the sliders keep their places")
	local back = CarMods.stanceValues(low) :: CarMods.Values
	t.ok(back.front == -30 and back.rear == 60 and back.camberFront == 2.5 and back.widthRear == 35 and back.tyreSize == nil, "and come back the same")
	t.eq(CarMods.stanceCode({}), CarMods.STOCK, "all where they came is stock")
	t.eq(CarMods.clean(CAR, "A1~" .. low), "A1~" .. low, "a word with a stance")
	t.eq(CarMods.clean(CAR, "~" .. low), "~" .. low, "a stance alone")
	t.ok(not CarMods.isWord("A1~zzzzzz"), "a slider past its end is no stance")
	-- Saved with the tyres' size for a seventh, before it went.
	t.eq(CarMods.clean(CAR, "A1~as500e7"), "A1~as500e", "an old stance keeps the rest")
	t.eq(CarMods.clean(CAR, "A1~gg00007"), "A1", "and was only smaller tyres: none")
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
	full.stance = CarMods.stanceCode({ front = -80 })
	local fullWord = CarMods.encode(CAR, full)
	t.ok(CarMods.isWord(fullWord), `{CAR}: every slot at once still fits`)
	t.eq(CarMods.clean(CAR, fullWord), fullWord, `{CAR}: and comes back the same`)
	t.eq(CarMods.clean(CAR, CarMods.encode(CAR, { wheels = "black steel", dust = "on" })), "T1", `{CAR}: held slots are dropped`)
	-- (Any mod at all sets the Karolla's drift kit aside, so none must not.)
	t.ok(not CarMods.any(CAR, CarMods.encode(CAR, { wheels = "black steel" })) and not CarMods.any(CAR, nil), `{CAR}: only held slots, or none, is no mods`)
	t.ok(CarMods.any(CAR, "T1"), `{CAR}: one mod is some`)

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
	-- A mod changes itself alone: the Kamri's skirts, sunroof and lamps went
	-- with the first one, whatever it was (Ours).
	local dusty = built({ dust = "on" }) :: CarMods.Built
	for name in dusty.hide do
		t.ok(table.find(kit.logoHides, name) ~= nil or kit.splits[name] ~= nil, `{CAR}: the dust takes {name} off`)
	end
	if CAR == "kamri07" then
		t.ok(next(dusty.hide) == nil and next(dusty.paints) == nil, "the Kamri under dust is the Kamri")
		t.ok(dusty.dusty.P62 ~= nil, "and its skirts are dusty too")
		local white, black = Ours.coat(Color3.new(1, 1, 1)), Ours.coat(Color3.new())
		t.ok(math.abs(white - Ours.dusty.all) < 1e-3 and math.abs(black - Ours.dusty.dark) < 1e-3, "the coat is thicker on dark paint")
		for _, name in dusty.pieces do
			t.eq(kit.pieces[name].slot, "dust", `with nothing else on it ({name})`)
		end
		local front = built({ front_bumper = "left corner cut" }) :: CarMods.Built
		t.ok(front.hide.P63 and not front.hide.P62 and not front.hide.P61, "the lip goes with the front bumper, the sills stay")
	end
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
	t.ok(level.front.upM == kit.stance.bodyLevelM.front, `{CAR}: stock stands at its level`)

	-- The page: the owner's list, in its words and its order (2026-12-27).
	local OWN = {}
	for i, misc in { "misc_front", "misc_rear", "misc_sides", "misc_engine" } do
		OWN[i] = kit.misc[misc].name
	end
	-- (And the skirts, on the car that has them: "a mod feature under parts".)
	local skirted = kit.hides.skirts ~= nil
	if skirted then
		table.insert(OWN, 1, "Skirts")
	end
	local LIST = {
		"Deletes: Rear bumper, Front bumper, Bonnet, Grille, Left fender, Right fender",
		"Damage/Film and dust: Bonnet film, Roof film, Boot film, Blue tape, Desert dust, Bare bumpers",
		"Damage/Cuts and dents: Front left, Front right, Rear left, Rear right, Dented bonnet, Black bonnet",
		"Stance",
		"Parts/This car: " .. table.concat(OWN, ", "),
		"Parts/Every car: Mesh grille, Strut bar, Plate holders",
	}
	local isPanel: { [string]: boolean } = {}
	for _, panel in CarMods.panels(CAR) do
		isPanel[panel.id] = true
	end
	local list: { string } = {}
	local ids: { [string]: boolean } = {}
	local reached: { [string]: boolean } = {}
	for _, section in CarMods.sections(CAR) do
		t.ok(CarMods.section(CAR, section.id) == section, `{section.id} is found`)
		t.ok((section.slider == true) ~= (#section.groups > 0), `{section.id} is sliders or items`)
		if section.slider then
			table.insert(list, section.name)
		end
		for _, group in section.groups do
			local names: { string } = {}
			for _, item in group.items do
				table.insert(names, item.name)
				t.ok(not ids[item.id], `{CAR}: {item.id} is on the page once`)
				ids[item.id] = true
				t.ok(not held(item.slot), `{CAR}: {item.id} is not held out`)
				t.ok(#item.panels > 0, `{CAR}: {item.id} lights something on the car`)
				local shot = GarageConfig.shots[item.shot]
				t.ok(shot ~= nil and shot.part ~= nil, `{item.id} has a view of its own`)
				t.ok(shot == nil or shot.part == nil or shot.part == "body" or isPanel[shot.part] == true, `{CAR}: {item.id}'s view is of a panel there is`)
				for _, id in item.panels do
					t.ok(isPanel[id] == true, `{item.id}: {id} is a panel`)
				end
				-- On from the car as it came, and off again; Reset the same.
				-- (Off first, for one the car comes with.)
				local to = item.flip[CarMods.STOCK]
				local look = { mods = CarMods.set(CAR, {}, item.slot, to) }
				t.ok(CarMods.reads(item, CarMods.shown(CAR, look)) == (item.fitted ~= true), `{CAR}: {item.id} goes on`)
				t.eq(CarMods.count(CAR, {}, section), 0, `{CAR}: {section.id} counts nothing on the car as it came`)
				t.ok(CarMods.count(CAR, look, section) >= 1, `{CAR}: {item.id} counts in {section.id}`)
				t.ok(CarMods.count(CAR, { mods = CarMods.cleared(CAR, look, section) }, section) == 0, `{CAR}: {section.id}'s Reset takes {item.id} off`)
				-- A tap always turns what it reads, or it says why not.
				for _, now in options(item.slot) do
					local was = CarMods.reads(item, { [item.slot] = now })
					local other = item.flip[now]
					if other then
						t.ok(CarMods.reads(item, { [item.slot] = other }) ~= was, `{item.id}: a tap on {now} turns it`)
						reached[`{item.slot}/{other}`] = true
					else
						t.ok(not was and item.says ~= nil, `{item.id}: {now} says why it is stuck`)
					end
				end
			end
			for slot, option in (section.picture.wear or {}) :: { [string]: string } do
				t.ok(table.find(options(slot), option) ~= nil, `{section.id}: its picture wears {slot}/{option}`)
			end
			table.insert(list, `{section.name}{if group.name then "/" .. group.name else ""}: {table.concat(names, ", ")}`)
		end
	end
	t.eq(table.concat(list, "\n"), table.concat(LIST, "\n"), `{CAR}: the page is the owner's list`)
	-- (The torn films are on no page: not on that list.)
	for _, slot in slots do
		for _, option in slot.options do
			if not held(slot.id) and option ~= "torn" then
				t.ok(reached[`{slot.id}/{option}`] == true, `{CAR}: {slot.id}/{option} is reached by a tap`)
			end
		end
	end
	t.eq(#CarMods.sliders, 6, "height, camber and width, front and rear")

	-- One slot in two sections: each section's Reset leaves the other's alone.
	local both = { mods = CarMods.encode(CAR, { front_bumper = "off", rear_bumper = "left corner cut", bonnet = "off", brace = "bar", dust = "on" }) }
	local undeleted = CarMods.decode(CAR, CarMods.cleared(CAR, both, CarMods.section(CAR, "deletes") :: CarMods.Section))
	t.ok(undeleted.front_bumper == nil and undeleted.rear_bumper == "left corner cut" and undeleted.dust == "on", `{CAR}: Deletes' Reset leaves the cut and the dust`)
	t.ok(undeleted.bonnet == nil and undeleted.brace == nil, `{CAR}: the bonnet comes back, and the strut bar goes with it`)
	local unworn = CarMods.decode(CAR, CarMods.cleared(CAR, both, CarMods.section(CAR, "wear") :: CarMods.Section))
	t.ok(unworn.front_bumper == "off" and unworn.rear_bumper == nil and unworn.dust == nil, `{CAR}: Damage's leaves the deletes`)

	-- What a special part decides is not offered beside it.
	for misc, set in kit.misc do
		for slot in set.sets do
			t.ok(CarMods.stopped(CAR, slot, { [misc] = "on" }) ~= nil, `{CAR}: {misc} has the {slot}`)
		end
	end
	for _, slot in { "misc_engine", "brace" } do
		t.eq(CarMods.decode(CAR, (CarMods.set(CAR, {}, slot, options(slot)[2]))).bonnet, "off", `{CAR}: its {slot} takes the bonnet off`)
	end

	-- Randomize: every throw is a word the car can wear as it is, other than the
	-- one it has on, with nothing a tap on the page could not have put there.
	local rng = Random.new(7)
	local now: string? = nil
	local seen: { [string]: boolean } = {}
	local clean, new, fits, some = true, true, true, true
	for _ = 1, 60 do
		local word = CarMods.random(CAR, now, rng)
		new = new and word ~= now
		clean = clean and word ~= nil and CarMods.isWord(word) and CarMods.clean(CAR, word) == word
		local choices = CarMods.decode(CAR, word)
		for slot in choices do
			fits = fits and not held(slot) and CarMods.stopped(CAR, slot, choices) == nil
		end
		for slot, need in Menu.needs do
			fits = fits and (choices[slot] == nil or choices[need[1]] == need[2])
		end
		some = some and CarMods.count(CAR, { mods = word }) > 0
		seen[word or ""] = true
		now = word
	end
	local kinds = 0
	for _ in seen do
		kinds += 1
	end
	t.ok(clean, `{CAR}: a random word saves as it is`)
	t.ok(new and kinds > 50, `{CAR}: and is another each time ({kinds} of 60)`)
	t.ok(fits, `{CAR}: with nothing held out or stopped in it`)
	t.ok(some, `{CAR}: and never none`)
	for slot, option in Menu.random.face do
		t.ok(CarMods.offered(CAR, slot, option), `{CAR}: the button's picture can wear {slot}`)
	end

	-- By the car's own panels.
	for _, panel in CarMods.panels(CAR) do
		t.ok((panel.wheels == true) ~= (panel.slot ~= nil), `panel {panel.id} is a part or the wheels`)
		t.ok((panel.wheels == true) ~= (#panel.pieces > 0), `{CAR}: panel {panel.id} has a shape`)
		for _, name in panel.pieces do
			t.ok(owned[name] or CarMods.meshId(CAR, name) ~= nil, `{CAR}: panel {panel.id}: {name} is a piece`)
		end
		local section, item = CarMods.behind(CAR, CarMods.sections(CAR)[1], panel.id)
		t.ok(section ~= nil and (item ~= nil) == (panel.slot ~= nil), `panel {panel.id} finds its item`)
		if panel.tap and panel.slot then
			local slot = panel.slot
			local on = CarMods.struck(panel, {}) :: string
			t.ok(reached[`{slot}/{on}`] == true, `panel {panel.id}: a tap is on the page`)
			t.eq(CarMods.struck(panel, { [slot] = on }), CarMods.STOCK, `panel {panel.id}: a second tap is back to stock`)
		end
		if panel.id == "fender_left" then
			t.eq(CarMods.struck(panel, { fenders = "right off" }), "both off", "the left fender off too")
			t.eq(CarMods.struck(panel, { fenders = "both off" }), "right off", "the left fender back alone")
		end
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
