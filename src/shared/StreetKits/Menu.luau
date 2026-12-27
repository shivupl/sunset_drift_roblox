--!strict
-- How the garage's MODS page lists a car's street kit: four sections of
-- things that are each on or off, and the car's own panels as buttons. One
-- menu for all nine cars: what differs (the names of its four own parts,
-- which pieces a panel is) is read off the car's kit. Order here is only the
-- page's; the saved order is CarMods'.
--
-- The sections, their order and what is in them are the owner's own list
-- (2026-12-27): "re-sort the ui menu options for mods": DELETES, WEAR (film and
-- dust; cuts and dents), STANCE (both, front or rear), PARTS (this car; every
-- car). Until then: families (BUILDS, BUMPERS, BODY, STANCE, FILM & DUST, SPECIAL
-- PARTS) and, over the same, Body / Stance / Extra; both in 8eb27f1. Not on
-- their list and so on no page: the torn films (a car saved with one keeps
-- it). The five ready-made builds (Slots.builds) went the same day: "instead of a
-- builds button, make a randomize button" (`Menu.random`). WEAR reads DAMAGE
-- since ("change wear to damage"); its id stays `wear`.
local ConfigLoader = require(script.Parent.Parent.ConfigLoader)

-- A picture: the car near one part of it. `from`: where the eye stands, a
-- direction from that part in the car's space (x its right, y up, z its tail);
-- `at`: the part, in shares of the car's half size from its middle; `span`: how
-- much of the car's length it takes in. `wear`: with these on it.
export type Picture = { from: Vector3, at: Vector3, span: number, wear: { [string]: string }? }
-- A thing that is on or off. Several can be of one slot (a bumper's delete and
-- its two cut corners). `on`: the slot's options in which it is on; `flip`: what
-- a tap makes of each option (one that is missing: it cannot be turned now, and
-- `says` why). `shot`: the camera that shows it (GarageConfig.shots). `panels`:
-- what lights on the car for it, and finds it when tapped (`panels` below).
export type Item = {
	id: string,
	slot: string,
	name: string,
	shot: string,
	on: { string },
	flip: { [string]: string },
	says: string?,
	picture: Picture,
	panels: { string },
	fitted: boolean?, -- on the car as it comes (the skirts)
}
-- (A group with no name: the section has the one.)
export type Group = { id: string, name: string?, items: { Item } }
-- `slider`: the stance's sliders (ModsStance) in place of items. `picture`: its
-- tile on PANEL's menu.
export type Section = { id: string, name: string, shot: string, slider: boolean?, groups: { Group }, picture: Picture, panels: { string } }
-- Nothing to put a part on while another slot has one of these on, and why.
export type Blocked = { slot: string, options: { string }, says: string }
-- The car's own panels as buttons (client ModsTouch). `pieces`: the car's
-- pieces (or the kit's) whose shape is pointed at, a ghost of which stands
-- where the panel is off; `wheels`: the four wheels in their place. `tap`: the
-- option of its slot that takes it off (or puts it on: the dust); `pair`: the
-- same slot's other side, and both. `listed`: a part that is put on, so there
-- is nothing on the car to point at: it shows in its place, lit, when the list
-- points at it.
export type Panel = {
	id: string,
	slot: string?,
	pieces: { string },
	wheels: boolean?,
	tap: string?,
	pair: { other: string, both: string }?,
	listed: boolean?,
}
export type Menu = { sections: { Section }, blocked: { [string]: { Blocked } }, panels: { Panel } }

local Menu = {}

-- Out of the game for now on every car, wherever they were chosen (the owner,
-- 2026-12-27: "ok remove the wheels option for now and the stickers with arabic
-- wirting also", "remove lights , exhaust as options right now", "for now
-- remove cabin"): on no page, and dropped from a saved look. Their pieces stay
-- in the kits; to bring one back, take it off this list and give it an item.
Menu.held = {
	"wheels", "stickers", "write_screen", "write_door", "write_boot", "exhaust", "headlight_film", "parking_lights", "tail_lights", "fog_lamps",
	"seats", "seat_nylon", "mirror_hanger", "sun_strip", "window_tint",
}

-- A part that needs another one so: put on, it brings that along; and it goes
-- when that does. (The strut bar and the engine show with the bonnet off.)
Menu.needs = { brace = { "bonnet", "off" }, misc_engine = { "bonnet", "off" } } :: { [string]: { string } }

-- What RANDOMIZE puts on a car (CarMods.random): this many of the page's items
-- (fewer to more; one that cannot go on beside the others is left out), each as
-- likely as its number here (1 where it has none), and in `stance` of the rolls
-- a stance: the body between `low` and `high` mm, its ends no more than `rake`
-- apart, the wheels leaning and out up to `camber` degrees and `width` mm. Short
-- of the sliders' ends, which are for a hand to choose. `face`: what the car
-- wears in the button's picture.
Menu.random = {
	items = { 4, 7 },
	odds = { dust = 1.5, skirts = 0.5, plates = 0.5, film_tape = 0.6 } :: { [string]: number },
	stance = 0.75,
	low = -70, high = 20, rake = 20, camber = 7, width = 30,
	face = { front_bumper = "left corner cut", bonnet_finish = "satin black" } :: { [string]: string },
}

local STOCK = "stock"

local function view(x: number, y: number, z: number, atX: number, atY: number, atZ: number, span: number): Picture
	return { from = Vector3.new(x, y, z), at = Vector3.new(atX, atY, atZ), span = span }
end
-- The same from the car's left.
local function mirrored(v: Picture): Picture
	local flip = Vector3.new(-1, 1, 1)
	return { from = v.from * flip, at = v.at * flip, span = v.span }
end
local function wearing(v: Picture, wear: { [string]: string }): Picture
	return { from = v.from, at = v.at, span = v.span, wear = wear }
end

-- The whole car, from its left (behind Randomize).
Menu.whole = view(-0.75, 0.3, -1, 0, -0.08, 0, 1.02)

local V = {
	nose = view(0.6, 0.25, -1, 0.1, -0.45, -0.9, 0.38),
	tail = view(0.6, 0.25, 1, 0.1, -0.35, 0.9, 0.38),
	bonnet = view(0.5, 0.85, -1, 0, 0.1, -0.6, 0.42),
	bay = view(0.4, 1.1, -1, 0, 0, -0.62, 0.36),
	grille = view(0.12, 0.12, -1, 0, -0.12, -1, 0.24),
	fender = view(1, 0.15, -0.35, 0.9, -0.15, -0.58, 0.32),
	roof = view(0.6, 0.9, -1, 0, 0.7, 0.1, 0.5),
	boot = view(0.5, 0.85, 1, 0, 0.2, 0.75, 0.42),
	plate = view(0.35, 0.2, 1, 0, -0.05, 1, 0.24),
	above = view(0.75, 0.6, -1, 0, 0, -0.45, 0.62),
	wheel = view(1, 0.08, -0.25, 0.9, -0.5, -0.56, 0.34),
	skirts = view(1, 0.12, -0.8, 0.5, -0.5, -0.3, 0.7),
}

-- The four parts each car has of its own.
local OWN: { { slot: string, shot: string, picture: Picture } } = {
	{ slot = "misc_front", shot = "ownFront", picture = view(0.6, 0.25, -1, 0.1, -0.4, -0.9, 0.42) },
	{ slot = "misc_rear", shot = "ownRear", picture = view(0.6, 0.3, 1, 0.1, -0.25, 0.9, 0.42) },
	{ slot = "misc_sides", shot = "ownSides", picture = view(1, 0.3, -0.35, 0.5, -0.1, 0, 0.95) },
	{ slot = "misc_engine", shot = "bay", picture = V.bay },
}

local function item(id: string, name: string, slot: string, shot: string, picture: Picture, wear: string, panels: { string }, on: { string }, flip: { [string]: string }, says: string?): Item
	local worn = { [slot] = wear }
	local need = Menu.needs[slot]
	if need then
		worn[need[1]] = need[2]
	end
	return { id = id, slot = slot, name = name, shot = shot, on = on, flip = flip, says = says, picture = wearing(picture, worn), panels = panels }
end
-- One that is its slot's only one.
local function lone(name: string, slot: string, option: string, shot: string, picture: Picture, panels: { string }): Item
	return item(slot, name, slot, shot, picture, option, panels, { option }, { [STOCK] = option, [option] = STOCK })
end

local LEFT, RIGHT, BOTH = "left corner cut", "right corner cut", "both corners cut"
local function bumperOff(slot: string, name: string, shot: string, picture: Picture): Item
	return item(slot, name, slot, shot, picture, "off", { slot }, { "off" }, { [STOCK] = "off", [LEFT] = "off", [RIGHT] = "off", [BOTH] = "off", off = STOCK })
end
local function cut(id: string, name: string, slot: string, left: boolean, shot: string, picture: Picture, says: string): Item
	local mine, other = if left then LEFT else RIGHT, if left then RIGHT else LEFT
	return item(id, name, slot, shot, if left then mirrored(picture) else picture, mine, { slot }, { mine, BOTH }, { [STOCK] = mine, [mine] = STOCK, [other] = BOTH, [BOTH] = other }, says)
end
local function fenderOff(id: string, name: string, left: boolean): Item
	local mine, other = if left then "left off" else "right off", if left then "right off" else "left off"
	return item(id, name, "fenders", if left then "fenderLeft" else "fenderRight", if left then mirrored(V.fender) else V.fender, mine, { id }, { mine, "both off" }, { [STOCK] = mine, [mine] = STOCK, [other] = "both off", ["both off"] = other })
end
-- (A torn one, from before the owner's list, comes off as a new one does.)
local function film(name: string, slot: string, shot: string, picture: Picture, panels: { string }): Item
	return item(slot, name, slot, shot, picture, "fresh", panels, { "fresh", "torn" }, { [STOCK] = "fresh", fresh = STOCK, torn = STOCK })
end

-- The big ones among the pieces an option takes off: a panel's shape without
-- its clips, lamps and badges.
local BIG = 0.35
local function big(carId: string, kit: any, names: { string }): { string }
	local store: { [string]: any } = {}
	for _, piece in ConfigLoader.entry(carId).body.pieces do
		store[piece.name] = piece
	end
	local areas: { [string]: number } = {}
	local most = 0
	for _, name in names do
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
local function shapes(carId: string, kit: any, slot: string, option: string): { string }
	return big(carId, kit, kit.hides[slot][option])
end
-- A part that is put on: the kit's own pieces for it.
local function listed(carId: string, kit: any, slot: string, option: string): Panel
	local names: { string } = {}
	for name, piece in kit.pieces do
		if piece.slot == slot and piece.option == option then
			table.insert(names, name)
		end
	end
	return { id = slot, slot = slot, pieces = big(carId, kit, names), listed = true }
end

function Menu.of(carId: string, kit: any): Menu
	local own: { Item } = {}
	for _, part in OWN do
		table.insert(own, lone(kit.misc[part.slot].name, part.slot, "on", part.shot, part.picture, { part.slot }))
	end
	-- (The owner, 2026-12-27: "make that skirt a mod feature under parts".)
	local skirts = kit.hides.skirts
	if skirts then
		local it = item("skirts", "Skirts", "skirts", "skirts", V.skirts, STOCK, { "skirts" }, { STOCK }, { [STOCK] = "off", off = STOCK })
		it.fitted = true
		table.insert(own, 1, it)
	end

	local sections: { Section } = {
		{ id = "deletes", name = "Deletes", shot = "full", panels = {}, picture = wearing(view(0.75, 0.28, -1, 0.15, -0.3, -0.86, 0.4), { front_bumper = "off" }), groups = {
			{ id = "deletes", items = {
				bumperOff("rear_bumper", "Rear bumper", "rearBumper", V.tail),
				bumperOff("front_bumper", "Front bumper", "frontBumper", V.nose),
				item("bonnet", "Bonnet", "bonnet", "bay", V.bonnet, "off", { "bonnet" }, { "off" }, { [STOCK] = "off", hammered = "off", off = STOCK }),
				item("grille", "Grille", "grille", "grille", V.grille, "removed", { "grille" }, { "removed" }, { [STOCK] = "removed", ["black mesh"] = "removed", removed = STOCK }),
				fenderOff("fender_left", "Left fender", true),
				fenderOff("fender_right", "Right fender", false),
			} },
		} },
		{ id = "wear", name = "Damage", shot = "full", panels = {}, picture = wearing(V.above, { dust = "on" }), groups = {
			{ id = "film", name = "Film and dust", items = {
				film("Bonnet film", "film_bonnet", "bonnet", V.bonnet, { "bonnet" }),
				film("Roof film", "film_roof", "roof", V.roof, { "roof" }),
				film("Boot film", "film_boot", "boot", V.boot, { "boot" }),
				lone("Blue tape", "film_tape", "blue tape", "bonnet", V.bonnet, { "bonnet" }),
				lone("Desert dust", "dust", "on", "dust", V.above, { "doors" }),
				lone("Bare bumpers", "bumper_finish", "unpainted black", "frontBumper", V.nose, { "front_bumper", "rear_bumper" }),
			} },
			{ id = "cuts", name = "Cuts and dents", items = {
				cut("cut_front_left", "Front left", "front_bumper", true, "cutFrontLeft", V.nose, "No bumper"),
				cut("cut_front_right", "Front right", "front_bumper", false, "cutFrontRight", V.nose, "No bumper"),
				cut("cut_rear_left", "Rear left", "rear_bumper", true, "cutRearLeft", V.tail, "No bumper"),
				cut("cut_rear_right", "Rear right", "rear_bumper", false, "cutRearRight", V.tail, "No bumper"),
				item("dented", "Dented bonnet", "bonnet", "bonnet", V.bonnet, "hammered", { "bonnet" }, { "hammered" }, { [STOCK] = "hammered", hammered = STOCK }, "No bonnet"),
				lone("Black bonnet", "bonnet_finish", "satin black", "bonnet", V.bonnet, { "bonnet" }),
			} },
		} },
		{ id = "stance", name = "Stance", shot = "stance", slider = true, panels = { "wheels" }, picture = V.wheel, groups = {} },
		{ id = "parts", name = "Parts", shot = "full", panels = {}, picture = wearing(V.bay, { misc_engine = "on", bonnet = "off" }), groups = {
			{ id = "own", name = "This car", items = own },
			{ id = "every", name = "Every car", items = {
				-- (A mesh goes in where the grille was taken out.)
				item("mesh", "Mesh grille", "grille", "grille", V.grille, "black mesh", { "grille" }, { "black mesh" }, { [STOCK] = "black mesh", removed = "black mesh", ["black mesh"] = STOCK }),
				lone("Strut bar", "brace", "bar", "bay", V.bay, { "brace" }),
				lone("Plate holders", "plates", "empty holders", "holders", V.plate, { "plates" }),
			} },
		} },
	}

	-- (The films were cut to the factory's bonnet, not the hammered one.)
	local noBonnet: Blocked = { slot = "bonnet", options = { "off" }, says = "No bonnet" }
	local noFlat: Blocked = { slot = "bonnet", options = { "hammered" }, says = "Dented" }
	local blocked: { [string]: { Blocked } } = {
		bonnet_finish = { noBonnet },
		grille = { { slot = "front_bumper", options = { "off" }, says = "No bumper" } },
		film_bonnet = { noBonnet, noFlat },
		film_tape = { noBonnet, noFlat },
	}
	-- What a car's own part takes over (a nose with bars leaves no grille to
	-- choose) says so.
	for misc, set in kit.misc do
		for slot in set.sets do
			blocked[slot] = blocked[slot] or {}
			table.insert(blocked[slot], { slot = misc, options = { "on" }, says = `{set.name} is on` })
		end
	end

	local panels: { Panel } = {
		{ id = "front_bumper", slot = "front_bumper", pieces = shapes(carId, kit, "front_bumper", "off"), tap = "off" },
		{ id = "grille", slot = "grille", pieces = shapes(carId, kit, "grille", "removed"), tap = "removed" },
		{ id = "fender_left", slot = "fenders", pieces = shapes(carId, kit, "fenders", "left off"), tap = "left off", pair = { other = "right off", both = "both off" } },
		{ id = "fender_right", slot = "fenders", pieces = shapes(carId, kit, "fenders", "right off"), tap = "right off", pair = { other = "left off", both = "both off" } },
		{ id = "bonnet", slot = "bonnet", pieces = shapes(carId, kit, "bonnet", "off"), tap = "off" },
		-- (The roof, the boot and the doors come off no car: the film and the
		-- dust are cut to them.)
		{ id = "roof", slot = "film_roof", pieces = { "Film_Roof_Fresh" } },
		{ id = "doors", slot = "dust", pieces = { "Dust_Side_L", "Dust_Side_R" }, tap = "on" },
		{ id = "boot", slot = "film_boot", pieces = { "Film_Boot_Fresh" } },
		{ id = "rear_bumper", slot = "rear_bumper", pieces = shapes(carId, kit, "rear_bumper", "off"), tap = "off" },
		{ id = "wheels", pieces = {}, wheels = true },
	}
	if skirts then
		-- (Before the bumpers and the doors: it hangs under them.)
		table.insert(panels, 1, { id = "skirts", slot = "skirts", pieces = skirts.off, tap = "off" })
	end
	for _, part in OWN do
		table.insert(panels, listed(carId, kit, part.slot, "on"))
	end
	table.insert(panels, listed(carId, kit, "brace", "bar"))
	table.insert(panels, listed(carId, kit, "plates", "empty holders"))
	return { sections = sections, blocked = blocked, panels = panels }
end

return Menu
