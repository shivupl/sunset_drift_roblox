--!strict
-- How the garage's MODS page lists a car's street kit: its families (a menu
-- each, PANEL's), the same things in three sections (BOARD, DOCK), and the
-- car's own panels as buttons. One menu for all nine cars: what differs (the
-- names of its four special parts, which pieces a panel is) is read off the
-- car's kit. Order here is only the page's; the saved order is CarMods'.
--
-- Until 2026-12-27 this was the Kamri's alone (CarKits/Kamri07Menu). The owner,
-- that day: "find a way to best sort all the optios (different menus for each
-- family and maybe on/off toggles if suitable", then of three sections "better
-- organize and present the stuff as seemlessly as possible. bumpers/pannels,
-- stance, misc/extra", then "all the stuff for the rest of my street cars".
local ConfigLoader = require(script.Parent.Parent.ConfigLoader)

-- (`more`: a word with more under it, CUT: left, right, both. `shot`: its own
-- close-up in place of its row's: what is on the car's left is seen from there.)
export type Option = { id: string, name: string, more: { Option }?, shot: string? }
-- Nothing to put a part on while another slot has one of these on: the row
-- says why (`says`) in its control's place.
export type Blocked = { slot: string, options: { string }, says: string }
export type Row = {
	slot: string,
	name: string,
	shot: string, -- the close-up that shows it (GarageConfig.shots)
	options: { Option }?, -- a pick: its words, side by side
	-- A switch: the option it puts on. `takesOff`: the option takes the part
	-- off, so the switch stands on while the part is there.
	switch: string?,
	takesOff: boolean?,
	blocked: { Blocked }?,
}
-- A picture: the car as it is now, near one part of it. `from`: where the eye
-- stands, a direction from that part in the car's space (x its right, y up, z
-- its tail); `at`: the part, in shares of the car's half size from its middle;
-- `span`: how much of the car's length it takes in. `wear`: with these on it.
export type Picture = { from: Vector3, at: Vector3, span: number, wear: { [string]: string }? }
export type Family = {
	id: string,
	name: string,
	shot: string, -- the camera as it opens
	cards: string?, -- "builds"; "stance": the sliders (ModsStance)
	rows: { Row }, -- (none: a family of cards)
	slider: boolean?,
	picture: Picture?, -- (none: the whole car, BUILDS)
}
-- A part's small choices are its `subs`, inside it and shown only while they
-- apply (black bumpers, the strut bar under a missing bonnet). `black`: a
-- paint-it-black of this part, in the few letters BOARD has.
export type Sub = { slot: string, name: string, black: string?, picture: Picture?, shot: string? }
-- `slot`: the part's own choice (none: subs alone); `cards`: the ready-made
-- builds; `faces`: its subs are pictures, each on or off by itself; `panels`:
-- what lights on the car for it, and opens it when tapped (`panels` below).
export type Entry = { id: string, name: string, shot: string, slot: string?, cards: string?, faces: boolean?, subs: { Sub }, panels: { string }, picture: Picture? }
export type Section = { id: string, name: string, shot: string, cards: string?, panels: { string }, entries: { Entry } }
-- PANEL's pages: everything a family has as plain yes-or-no lines (the owner,
-- 2026-12-27: "completely differnt and more clear fuck asthetics just as clear
-- as possible"). `on`: the slot's options in which the line reads ON; `flip`:
-- what a tap makes of each option (one that is missing: the line cannot be
-- turned now, and `says` why). `sub`: it belongs to the line over it. A list
-- is a group, set apart.
export type Line = { slot: string, name: string, sub: boolean?, on: { string }, flip: { [string]: string }, says: string?, shot: string? }
-- The car's own panels as buttons (client ModsTouch). `pieces`: the car's
-- pieces (or the kit's) whose shape is pointed at, a ghost of which stands
-- where the panel is off; `wheels`: the four wheels in their place. `tap`: the
-- option of its first slot that takes it off; `pair`: the same slot's other
-- side, and both.
export type Panel = {
	id: string,
	slots: { string },
	cards: string?,
	pieces: { string },
	wheels: boolean?,
	tap: string?,
	pair: { other: string, both: string }?,
	shot: string?,
}
export type Menu = { families: { Family }, sections: { Section }, lines: { [string]: { { Line } } }, panels: { Panel } }

local Menu = {}

-- Out of the game for now on every car, wherever they were chosen (the owner,
-- 2026-12-27: "ok remove the wheels option for now and the stickers with arabic
-- wirting also", "remove lights , exhaust as options right now", "for now
-- remove cabin"): on no page, in no build, and dropped from a saved look.
-- Their pieces stay in the kits; to bring one back, take it off this list and
-- give it a row.
Menu.held = {
	"wheels", "stickers", "write_screen", "write_door", "write_boot", "exhaust", "headlight_film", "parking_lights", "tail_lights", "fog_lamps",
	"seats", "seat_nylon", "mirror_hanger", "sun_strip", "window_tint",
}

-- The ready-made builds' names, in the order of Slots.builds.
Menu.builds = { "Corner Cut", "Fresh Delivery", "Stripped", "Low & Polished", "Desert Run" }

-- A part that needs another one so: put on, it brings that along; and it goes
-- when that does. (The strut bar and the engine show with the bonnet off.)
Menu.needs = { brace = { "bonnet", "off" }, misc_engine = { "bonnet", "off" } } :: { [string]: { string } }

local STOCK = "stock"

local function plain(id: string, name: string): Option
	return { id = id, name = name }
end
local function view(x: number, y: number, z: number, atX: number, atY: number, atZ: number, span: number, wear: { [string]: string }?): Picture
	return { from = Vector3.new(x, y, z), at = Vector3.new(atX, atY, atZ), span = span, wear = wear }
end

-- One side of the car, the other, or both.
local function sides(name: string, left: string, right: string, both: string, leftShot: string, rightShot: string): Option
	local leftOne: Option = { id = left, name = "LEFT", shot = leftShot }
	local rightOne: Option = { id = right, name = "RIGHT", shot = rightShot }
	return { id = both, name = name, more = { leftOne, rightOne, plain(both, "BOTH") } }
end

local SHOTS: { [string]: string } = { misc_front = "front", misc_rear = "bumper", misc_sides = "side", misc_engine = "bonnet" }
local VIEWS: { [string]: Picture } = {
	misc_front = view(0.6, 0.25, -1, 0.1, -0.4, -0.9, 0.42),
	misc_rear = view(0.6, 0.3, 1, 0.1, -0.25, 0.9, 0.42),
	misc_sides = view(1, 0.3, -0.35, 0.5, -0.1, 0, 0.95),
	misc_engine = view(0.4, 1.1, -1, 0, 0, -0.62, 0.36),
}
local MISC = { "misc_front", "misc_rear", "misc_sides", "misc_engine" }

local function lone(slot: string, name: string, option: string, sub: boolean?): Line
	return { slot = slot, name = name, sub = sub, on = { option }, flip = { [STOCK] = option, [option] = STOCK } }
end
local function bumperLines(slot: string, name: string, shot: string, leftShot: string, rightShot: string): { Line }
	local left, right, both = "left corner cut", "right corner cut", "both corners cut"
	return {
		{ slot = slot, name = name, on = { STOCK, left, right, both }, flip = { [STOCK] = "off", [left] = "off", [right] = "off", [both] = "off", off = STOCK } },
		{ slot = slot, name = "Left corner cut", sub = true, on = { left, both }, flip = { [STOCK] = left, [left] = STOCK, [right] = both, [both] = right }, says = "Bumper is off", shot = leftShot },
		{ slot = slot, name = "Right corner cut", sub = true, on = { right, both }, flip = { [STOCK] = right, [right] = STOCK, [left] = both, [both] = left }, says = "Bumper is off", shot = rightShot },
	}
end
local function filmLines(slot: string, name: string): { Line }
	return {
		{ slot = slot, name = name, on = { "fresh", "torn" }, flip = { [STOCK] = "fresh", fresh = STOCK, torn = STOCK } },
		{ slot = slot, name = "Torn", sub = true, on = { "torn" }, flip = { fresh = "torn", torn = "fresh" }, says = "No film on" },
	}
end

-- The big ones among the pieces an option takes off: a panel's shape without
-- its clips, lamps and badges.
local BIG = 0.35
local function shapes(carId: string, kit: any, slot: string, option: string): { string }
	local store: { [string]: any } = {}
	for _, piece in ConfigLoader.entry(carId).body.pieces do
		store[piece.name] = piece
	end
	local areas: { [string]: number } = {}
	local most = 0
	for _, name in kit.hides[slot][option] do
		local piece = store[name] or kit.pieces[name]
		if piece then
			local s = piece.sizeM
			local area = s[1] * s[2] * s[3] / math.min(s[1], s[2], s[3])
			areas[name] = area
			most = math.max(most, area)
		end
	end
	local out: { string } = {}
	for name, area in areas do
		if area >= most * BIG then
			table.insert(out, name)
		end
	end
	table.sort(out)
	return out
end

function Menu.of(carId: string, kit: any): Menu
	-- What a special part takes over (a nose with bars leaves no grille to
	-- choose): that part's row says so.
	local function blocks(slot: string, own: { Blocked }?): { Blocked }?
		local out: { Blocked } = if own then table.clone(own) else {}
		for misc, set in kit.misc do
			if set.sets[slot] then
				table.insert(out, { slot = misc, options = { "on" }, says = `{string.upper(set.name)} IS ON` })
			end
		end
		return if #out > 0 then out else nil
	end
	local function pick(slot: string, name: string, shot: string, options: { Option }, blocked: { Blocked }?): Row
		return { slot = slot, name = name, shot = shot, options = options, blocked = blocks(slot, blocked) }
	end
	local function switch(slot: string, name: string, shot: string, option: string, blocked: { Blocked }?, takesOff: boolean?): Row
		return { slot = slot, name = name, shot = shot, switch = option, blocked = blocks(slot, blocked), takesOff = takesOff }
	end
	local function bumper(slot: string, name: string, shot: string, leftShot: string, rightShot: string): Row
		return pick(slot, name, shot, { plain(STOCK, "FULL"), sides("CUT", "left corner cut", "right corner cut", "both corners cut", leftShot, rightShot), plain("off", "OFF") })
	end
	local function film(slot: string, name: string, shot: string, blocked: { Blocked }?): Row
		return pick(slot, name, shot, { plain(STOCK, "OFF"), plain("fresh", "NEW"), plain("torn", "TORN") }, blocked)
	end
	local noBonnet: Blocked = { slot = "bonnet", options = { "off" }, says = "BONNET IS OFF" }
	local noFront: Blocked = { slot = "front_bumper", options = { "off" }, says = "BUMPER IS OFF" }
	-- (The bar shows with the bonnet off alone.)
	local bonnetOn: Blocked = { slot = "bonnet", options = { STOCK, "hammered" }, says = "BONNET IS ON" }
	-- (The film was cut to the factory's bonnet, not the hammered one.)
	local noFlat: Blocked = { slot = "bonnet", options = { "off", "hammered" }, says = "STOCK BONNET ONLY" }

	local special: { Row }, specialSubs: { Sub }, specialLines: { Line } = {}, {}, {}
	for _, slot in MISC do
		local name = kit.misc[slot].name
		local wear = { [slot] = "on" }
		local need = Menu.needs[slot]
		if need then
			wear[need[1]] = need[2]
		end
		local v = VIEWS[slot]
		table.insert(special, switch(slot, name, SHOTS[slot], "on"))
		table.insert(specialSubs, { slot = slot, name = name, shot = SHOTS[slot], picture = { from = v.from, at = v.at, span = v.span, wear = wear } })
		table.insert(specialLines, lone(slot, name, "on"))
	end

	local families: { Family } = {
		{ id = "builds", name = "BUILDS", shot = "full", cards = "builds", rows = {} },
		{ id = "bumpers", name = "BUMPERS", shot = "front", picture = view(0.75, 0.28, -1, 0.15, -0.3, -0.86, 0.4), rows = {
			bumper("front_bumper", "Front bumper", "frontBumper", "frontBumper", "frontBumperRight"),
			bumper("rear_bumper", "Rear bumper", "rearBumper", "rearBumperLeft", "rearBumper"),
			switch("bumper_finish", "Black bumpers", "front", "unpainted black"),
			switch("plates", "Number plates", "plate", "empty holders", nil, true),
		} },
		{ id = "body", name = "BODY", shot = "bonnet", picture = view(0.5, 0.85, -1, 0, 0.1, -0.6, 0.46), rows = {
			pick("bonnet", "Bonnet", "bonnet", { plain(STOCK, "STOCK"), plain("hammered", "DENTED"), plain("off", "OFF") }),
			switch("bonnet_finish", "Black bonnet", "bonnet", "satin black", { noBonnet }),
			switch("brace", "Strut bar", "bonnet", "bar", { bonnetOn }),
			pick("fenders", "Front fenders", "front", { plain(STOCK, "ON"), sides("OFF", "left off", "right off", "both off", "fenderLeft", "fenderRight") }),
			pick("grille", "Grille", "grille", { plain(STOCK, "STOCK"), plain("black mesh", "MESH"), plain("removed", "OFF") }, { noFront }),
		} },
		{ id = "stance", name = "STANCE", shot = "side", cards = "stance", slider = true, rows = {}, picture = view(1, 0.08, -0.25, 0.9, -0.5, -0.56, 0.34) },
		{ id = "film", name = "FILM & DUST", shot = "full", picture = view(0.75, 0.6, -1, 0, 0, -0.45, 0.62, { dust = "on" }), rows = {
			switch("dust", "Desert dust", "full", "on"),
			film("film_bonnet", "Bonnet film", "bonnet", { noFlat }),
			film("film_roof", "Roof film", "windscreen"),
			film("film_boot", "Boot film", "bumper"),
			switch("film_tape", "Blue tape", "bonnet", "blue tape", { noFlat }),
		} },
		{ id = "extras", name = "SPECIAL PARTS", shot = "full", picture = view(1, 0.3, -0.7, 0.4, -0.1, -0.3, 0.75, { misc_front = "on", misc_sides = "on" }), rows = special },
	}

	local black: Sub = { slot = "bumper_finish", name = "Black bumpers", black = "Bumpers" }
	local sections: { Section } = {
		{ id = "body", name = "Body", shot = "full", panels = {}, entries = {
			{ id = "front_bumper", name = "Front bumper", shot = "frontBumper", slot = "front_bumper", subs = { black }, panels = { "front_bumper" }, picture = view(0.6, 0.25, -1, 0.1, -0.45, -0.9, 0.38) },
			{ id = "rear_bumper", name = "Rear bumper", shot = "rearBumper", slot = "rear_bumper", subs = { black }, panels = { "rear_bumper" }, picture = view(0.6, 0.25, 1, 0.1, -0.35, 0.9, 0.38) },
			{ id = "bonnet", name = "Bonnet", shot = "bonnet", slot = "bonnet", subs = { { slot = "bonnet_finish", name = "Black bonnet", black = "Bonnet" }, { slot = "brace", name = "Strut bar" } } :: { Sub }, panels = { "bonnet" }, picture = view(0.5, 0.85, -1, 0, 0.1, -0.6, 0.42) },
			{ id = "fenders", name = "Fenders", shot = "front", slot = "fenders", subs = {}, panels = { "fender_left", "fender_right" }, picture = view(1, 0.15, -0.35, 0.9, -0.15, -0.58, 0.32) },
			{ id = "grille", name = "Grille", shot = "grille", slot = "grille", subs = {}, panels = { "grille" }, picture = view(0.12, 0.12, -1, 0, -0.12, -1, 0.24) },
		} },
		{ id = "stance", name = "Stance", shot = "side", cards = "stance", panels = { "wheels" }, entries = {} },
		{ id = "extra", name = "Extra", shot = "full", panels = {}, entries = {
			{ id = "builds", name = "Ready builds", shot = "full", cards = "builds", subs = {}, panels = {} },
			-- (What this car alone has, and no other: its own four.)
			{ id = "special", name = "Special parts", shot = "full", faces = true, subs = specialSubs, panels = {} },
			{ id = "dust", name = "Desert dust", shot = "full", slot = "dust", subs = {}, panels = { "doors" }, picture = view(0.75, 0.6, -1, 0, 0, -0.45, 0.62) },
			{ id = "film", name = "Delivery film", shot = "above", subs = {
				{ slot = "film_bonnet", name = "Bonnet film" }, { slot = "film_roof", name = "Roof film" }, { slot = "film_boot", name = "Boot film" }, { slot = "film_tape", name = "Blue tape" },
			} :: { Sub }, panels = { "bonnet", "roof", "boot" } },
			{ id = "plates", name = "Number plates", shot = "plate", slot = "plates", subs = {}, panels = {}, picture = view(0.35, 0.2, 1, 0, -0.05, 1, 0.24) },
		} },
	}

	local lines: { [string]: { { Line } } } = {
		bumpers = {
			bumperLines("front_bumper", "Front bumper", "frontBumper", "frontBumper", "frontBumperRight"),
			bumperLines("rear_bumper", "Rear bumper", "rearBumper", "rearBumperLeft", "rearBumper"),
			{
				lone("bumper_finish", "Black bumpers", "unpainted black"),
				{ slot = "plates", name = "Number plates", on = { STOCK }, flip = { [STOCK] = "empty holders", ["empty holders"] = STOCK } },
			},
		},
		body = {
			{
				{ slot = "bonnet", name = "Bonnet", on = { STOCK, "hammered" }, flip = { [STOCK] = "off", hammered = "off", off = STOCK } },
				{ slot = "bonnet", name = "Dented", sub = true, on = { "hammered" }, flip = { [STOCK] = "hammered", hammered = STOCK }, says = "Bonnet is off" },
				lone("bonnet_finish", "Black", "satin black", true),
				lone("brace", "Strut bar", "bar", true),
			},
			{
				{ slot = "fenders", name = "Left fender", on = { STOCK, "right off" }, flip = { [STOCK] = "left off", ["left off"] = STOCK, ["right off"] = "both off", ["both off"] = "right off" }, shot = "fenderLeft" },
				{ slot = "fenders", name = "Right fender", on = { STOCK, "left off" }, flip = { [STOCK] = "right off", ["right off"] = STOCK, ["left off"] = "both off", ["both off"] = "left off" }, shot = "fenderRight" },
			},
			{
				{ slot = "grille", name = "Grille", on = { STOCK, "black mesh" }, flip = { [STOCK] = "removed", ["black mesh"] = "removed", removed = STOCK } },
				{ slot = "grille", name = "Black mesh", sub = true, on = { "black mesh" }, flip = { [STOCK] = "black mesh", ["black mesh"] = STOCK }, says = "Grille is off" },
			},
		},
		film = {
			{ lone("dust", "Desert dust", "on"), lone("film_tape", "Blue tape", "blue tape") },
			filmLines("film_bonnet", "Bonnet film"),
			filmLines("film_roof", "Roof film"),
			filmLines("film_boot", "Boot film"),
		},
		extras = { specialLines },
	}

	local panels: { Panel } = {
		{ id = "front_bumper", slots = { "front_bumper", "bumper_finish" }, pieces = shapes(carId, kit, "front_bumper", "off"), tap = "off" },
		{ id = "grille", slots = { "grille" }, pieces = shapes(carId, kit, "grille", "removed"), tap = "removed" },
		{ id = "fender_left", slots = { "fenders" }, pieces = shapes(carId, kit, "fenders", "left off"), tap = "left off", pair = { other = "right off", both = "both off" } },
		{ id = "fender_right", slots = { "fenders" }, pieces = shapes(carId, kit, "fenders", "right off"), tap = "right off", pair = { other = "left off", both = "both off" } },
		{ id = "bonnet", slots = { "bonnet", "bonnet_finish", "brace", "film_bonnet", "film_tape" }, pieces = shapes(carId, kit, "bonnet", "off"), tap = "off" },
		-- (The roof, the boot and the doors come off no car: the film and the
		-- dust are cut to them.)
		{ id = "roof", slots = { "film_roof" }, pieces = { "Film_Roof_Fresh" } },
		{ id = "doors", slots = { "dust" }, pieces = { "Dust_Side_L", "Dust_Side_R" }, tap = "on" },
		{ id = "boot", slots = { "film_boot", "plates" }, pieces = { "Film_Boot_Fresh" } },
		{ id = "rear_bumper", slots = { "rear_bumper", "bumper_finish" }, pieces = shapes(carId, kit, "rear_bumper", "off"), tap = "off" },
		{ id = "wheels", slots = {}, cards = "stance", pieces = {}, wheels = true, shot = "side" },
	}
	return { families = families, sections = sections, lines = lines, panels = panels }
end

return Menu
