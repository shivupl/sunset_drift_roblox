--!strict
-- How the garage's MODS page lists the Kamri '07's kit: its families (a menu
-- each), and in each the parts, one row a part. Order here is only the
-- page's; the saved order is the kit's own (Kamri07Kit.slots).
--
-- Sorted this way for the owner, 2026-12-27 ("find a way to best sort all the
-- optios (different menus for each family and maybe on/off toggles if
-- suitable"): until then it was four sub-tabs of cards, one card an option,
-- 33 of them on EXTRAS alone. Now:
--   * BUILDS and STANCE are pictures, pick one ("cards").
--   * Everything else is a row a part: a switch where it is there or not, a
--     few words side by side where it has more to it. A word may have more
--     under it (CUT: left, right, both), shown once it is picked.
-- (`shot`: its own close-up in place of its row's: what is on the car's left
-- is seen from the left.)
export type Option = { id: string, name: string, more: { Option }?, color: Color3?, shot: string? }
export type Row = {
	slot: string,
	name: string,
	shot: string, -- the close-up that shows it (GarageConfig.shots)
	-- A pick: its words, side by side (one with a `color` is a swatch).
	options: { Option }?,
	-- A switch: the option it puts on. `takesOff`: the option takes the part
	-- off, so the switch stands on while the part is there.
	switch: string?,
	takesOff: boolean?,
	-- Nothing to put it on while another slot has one of these on: the row
	-- says why (`says`) in its control's place.
	blocked: { slot: string, options: { string }, says: string }?,
}
-- A family's picture on the page's menu: the car as it is now, near one part
-- of it. `from`: where the eye stands, a direction from that part in the car's
-- space (x its right, y up, z its tail); `at`: the part, in shares of the
-- car's half size from its middle; `span`: how much of the car's length the
-- picture takes in. `only`: these pieces alone. `wear`: with these on it.
export type Picture = { from: Vector3, at: Vector3, span: number, only: { string }?, wear: { [string]: string }? }
export type Family = {
	id: string,
	name: string,
	shot: string, -- the camera as it opens
	cards: string?, -- "builds", or the slot whose options are its cards
	rows: { Row }, -- (none: a family of cards)
	-- The cards are stops along one slider (STANCE; the owner, 2026-12-27:
	-- "for stance use a slider for the 4 modes and assume its fully
	-- controllable- dont build it yet"): it slides freely, the car takes the
	-- nearest stop, and it settles there. Heights between stops are not built.
	slider: boolean?,
	picture: Picture?, -- (none: the whole car, BUILDS)
}

local menu = {}

-- Out of the game for now, wherever they were chosen (the owner, 2026-12-27:
-- "ok remove the wheels option for now and the stickers with arabic wirting
-- also"): on no page, in no build, and dropped from a saved look. Their pieces
-- stay in the kit; to bring one back, take it off this list and give it a row.
-- The lights and the exhaust followed the same day ("remove lights , exhaust
-- as options right now"), and the cabin after them ("for now remove cabin").
menu.held = {
	"wheels", "stickers", "write_screen", "write_door", "write_boot", "exhaust", "headlight_film", "parking_lights", "tail_lights", "fog_lamps",
	"seats", "seat_nylon", "mirror_hanger", "sun_strip", "window_tint",
}

-- The ready-made builds' names, in the kit's order (Kamri07Kit.builds).
menu.builds = { "Corner Cut", "Fresh Delivery", "Low & Polished", "No Bumpers", "Stripped", "Desert Run" }

local STOCK = "stock"

type Blocked = { slot: string, options: { string }, says: string }
local function pick(slot: string, name: string, shot: string, options: { Option }, blocked: Blocked?): Row
	return { slot = slot, name = name, shot = shot, options = options, blocked = blocked }
end
local function switch(slot: string, name: string, shot: string, option: string, blocked: Blocked?, takesOff: boolean?): Row
	return { slot = slot, name = name, shot = shot, switch = option, blocked = blocked, takesOff = takesOff }
end
local function plain(id: string, name: string, color: Color3?): Option
	return { id = id, name = name, color = color }
end

-- One side of the car, the other, or both.
local function sides(name: string, left: string, right: string, both: string, leftShot: string): Option
	local leftOne: Option = { id = left, name = "LEFT", shot = leftShot }
	return { id = both, name = name, more = { leftOne, plain(right, "RIGHT"), plain(both, "BOTH") } }
end

local function bumper(slot: string, name: string, shot: string): Row
	return pick(slot, name, shot, { plain(STOCK, "FULL"), sides("CUT", "left corner cut", "right corner cut", "both corners cut", shot .. "Left"), plain("off", "OFF") })
end

local function film(slot: string, name: string, shot: string, blocked: Blocked?): Row
	return pick(slot, name, shot, { plain(STOCK, "OFF"), plain("fresh", "NEW"), plain("torn", "TORN") }, blocked)
end

local NO_BONNET: Blocked = { slot = "bonnet", options = { "off" }, says = "BONNET IS OFF" }
local NO_FRONT: Blocked = { slot = "front_bumper", options = { "off" }, says = "BUMPER IS OFF" }
-- (The bar shows with the bonnet off alone.)
local BONNET_ON: Blocked = { slot = "bonnet", options = { STOCK, "hammered" }, says = "BONNET IS ON" }
-- (The film was cut to the factory's bonnet, not the hammered one.)
local NO_FLAT_BONNET: Blocked = { slot = "bonnet", options = { "off", "hammered" }, says = "STOCK BONNET ONLY" }

local families: { Family } = {
	{ id = "builds", name = "BUILDS", shot = "full", cards = "builds", rows = {} },
	{ id = "bumpers", name = "BUMPERS", shot = "front",
		picture = { from = Vector3.new(0.75, 0.28, -1), at = Vector3.new(0.15, -0.3, -0.86), span = 0.4 },
		rows = {
			bumper("front_bumper", "Front bumper", "front"),
			bumper("rear_bumper", "Rear bumper", "bumper"),
			switch("bumper_finish", "Black bumpers", "front", "unpainted black"),
			switch("plates", "Number plates", "plate", "empty holders", nil, true),
		} },
	{ id = "body", name = "BODY", shot = "bonnet",
		picture = { from = Vector3.new(0.5, 0.85, -1), at = Vector3.new(0, 0.1, -0.6), span = 0.46 },
		rows = {
			pick("bonnet", "Bonnet", "bonnet", {
				plain(STOCK, "STOCK"),
				plain("hammered", "DENTED"),
				plain("off", "OFF"),
			}),
			switch("bonnet_finish", "Black bonnet", "bonnet", "satin black", NO_BONNET),
			switch("brace", "Strut bar", "bonnet", "bar", BONNET_ON),
			pick("fenders", "Front fenders", "front", {
				plain(STOCK, "ON"),
				sides("OFF", "left off", "right off", "both off", "frontLeft"),
			}),
			pick("grille", "Grille", "front", {
				plain(STOCK, "STOCK"),
				plain("black mesh", "MESH"),
				plain("removed", "OFF"),
			}, NO_FRONT),
		} },
	{ id = "stance", name = "STANCE", shot = "side", cards = "stance", slider = true, rows = {},
		picture = { from = Vector3.new(1, 0.08, -0.25), at = Vector3.new(0.9, -0.5, -0.56), span = 0.34 } },
	{ id = "film", name = "FILM & DUST", shot = "full",
		picture = { from = Vector3.new(0.75, 0.6, -1), at = Vector3.new(0, 0, -0.45), span = 0.62, wear = { dust = "on" } },
		rows = {
			switch("dust", "Desert dust", "full", "on"),
			film("film_bonnet", "Bonnet film", "bonnet", NO_FLAT_BONNET),
			film("film_roof", "Roof film", "windscreen"),
			film("film_boot", "Boot film", "bumper"),
			switch("film_tape", "Blue tape", "bonnet", "blue tape", NO_FLAT_BONNET),
		} },
}
menu.families = families

-- The page in three (the owner, 2026-12-27: "better organize and present the
-- stuff as seemlessly as possible. bumpers/pannels, stance, misc/extra"), for
-- the looks after PANEL (client UI/Components/ModsLooks). A part's small
-- choices are its own `subs`, inside it and shown only while they apply (black
-- bumpers, the strut bar under a missing bonnet), so BODY is five lines and
-- EXTRA four. `slot`: the part's own choice (none: subs alone); `cards`: the
-- ready-made builds, or a section that is the stance's slider; `panels`: what
-- lights on the car for it, and opens it when tapped (menu.panels).
-- (`black`: a paint-it-black of this part, in the few letters BOARD has.)
export type Sub = { slot: string, name: string, black: string? }
export type Entry = { id: string, name: string, shot: string, slot: string?, cards: string?, subs: { Sub }, panels: { string }, picture: Picture? }
export type Section = { id: string, name: string, shot: string, cards: string?, panels: { string }, entries: { Entry } }
local function view(x: number, y: number, z: number, atX: number, atY: number, atZ: number, span: number): Picture
	return { from = Vector3.new(x, y, z), at = Vector3.new(atX, atY, atZ), span = span }
end
local BLACK_BUMPERS: Sub = { slot = "bumper_finish", name = "Black bumpers", black = "Bumpers" }
menu.sections = {
	{ id = "body", name = "Body", shot = "full", panels = {}, entries = {
		{ id = "front_bumper", name = "Front bumper", shot = "front", slot = "front_bumper", subs = { BLACK_BUMPERS }, panels = { "front_bumper" }, picture = view(0.6, 0.25, -1, 0.1, -0.45, -0.9, 0.38) },
		{ id = "rear_bumper", name = "Rear bumper", shot = "bumper", slot = "rear_bumper", subs = { BLACK_BUMPERS }, panels = { "rear_bumper" }, picture = view(0.6, 0.25, 1, 0.1, -0.35, 0.9, 0.38) },
		{ id = "bonnet", name = "Bonnet", shot = "bonnet", slot = "bonnet", subs = { { slot = "bonnet_finish", name = "Black bonnet", black = "Bonnet" }, { slot = "brace", name = "Strut bar" } }, panels = { "bonnet" }, picture = view(0.5, 0.85, -1, 0, 0.1, -0.6, 0.42) },
		{ id = "fenders", name = "Fenders", shot = "front", slot = "fenders", subs = {}, panels = { "fender_left", "fender_right" }, picture = view(1, 0.15, -0.35, 0.9, -0.15, -0.58, 0.32) },
		{ id = "grille", name = "Grille", shot = "front", slot = "grille", subs = {}, panels = { "grille" }, picture = view(0.12, 0.12, -1, 0, -0.12, -1, 0.24) },
	} },
	{ id = "stance", name = "Stance", shot = "side", cards = "stance", panels = { "wheels" }, entries = {} },
	{ id = "extra", name = "Extra", shot = "full", panels = {}, entries = {
		{ id = "builds", name = "Ready builds", shot = "full", cards = "builds", subs = {}, panels = {} },
		{ id = "dust", name = "Desert dust", shot = "full", slot = "dust", subs = {}, panels = { "doors" }, picture = { from = Vector3.new(0.75, 0.6, -1), at = Vector3.new(0, 0, -0.45), span = 0.62, wear = { dust = "on" } } },
		{ id = "film", name = "Delivery film", shot = "above", subs = {
			{ slot = "film_bonnet", name = "Bonnet film" }, { slot = "film_roof", name = "Roof film" }, { slot = "film_boot", name = "Boot film" }, { slot = "film_tape", name = "Blue tape" },
		}, panels = { "bonnet", "roof", "boot" }, picture = { from = Vector3.new(0.5, 0.85, -1), at = Vector3.new(0, 0.1, -0.6), span = 0.46, wear = { film_bonnet = "fresh" } } },
		{ id = "plates", name = "Number plates", shot = "plate", slot = "plates", subs = {}, panels = {}, picture = view(0.35, 0.2, 1, 0, -0.05, 1, 0.24) },
	} },
} :: { Section }

-- PANEL's pages: everything a family has as plain yes-or-no lines (the owner,
-- 2026-12-27: "make a version where the menus beyond the images for options
-- are completely differnt and more clear fuck asthetics just as clear as
-- possible"). One control for all of it, ON or OFF, and nothing to open: a
-- bumper is on or not, and its left corner is cut or not. `on`: the slot's
-- options in which the line reads ON; `flip`: what a tap makes of each option
-- (one that is missing: the line cannot be turned now, and `says` why).
-- `sub`: it belongs to the line over it. A list is a group, set apart.
export type Line = { slot: string, name: string, sub: boolean?, on: { string }, flip: { [string]: string }, says: string?, shot: string? }
local function lone(slot: string, name: string, option: string, sub: boolean?): Line
	return { slot = slot, name = name, sub = sub, on = { option }, flip = { [STOCK] = option, [option] = STOCK } }
end
local function bumperLines(slot: string, name: string, shot: string): { Line }
	local left, right, both = "left corner cut", "right corner cut", "both corners cut"
	return {
		{ slot = slot, name = name, on = { STOCK, left, right, both }, flip = { [STOCK] = "off", [left] = "off", [right] = "off", [both] = "off", off = STOCK } },
		{ slot = slot, name = "Left corner cut", sub = true, on = { left, both }, flip = { [STOCK] = left, [left] = STOCK, [right] = both, [both] = right }, says = "Bumper is off", shot = shot .. "Left" },
		{ slot = slot, name = "Right corner cut", sub = true, on = { right, both }, flip = { [STOCK] = right, [right] = STOCK, [left] = both, [both] = left }, says = "Bumper is off", shot = shot },
	}
end
local function filmLines(slot: string, name: string): { Line }
	return {
		{ slot = slot, name = name, on = { "fresh", "torn" }, flip = { [STOCK] = "fresh", fresh = STOCK, torn = STOCK } },
		{ slot = slot, name = "Torn", sub = true, on = { "torn" }, flip = { fresh = "torn", torn = "fresh" }, says = "No film on" },
	}
end
menu.lines = {
	bumpers = {
		bumperLines("front_bumper", "Front bumper", "front"),
		bumperLines("rear_bumper", "Rear bumper", "bumper"),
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
			{ slot = "fenders", name = "Left fender", on = { STOCK, "right off" }, flip = { [STOCK] = "left off", ["left off"] = STOCK, ["right off"] = "both off", ["both off"] = "right off" }, shot = "frontLeft" },
			{ slot = "fenders", name = "Right fender", on = { STOCK, "left off" }, flip = { [STOCK] = "right off", ["right off"] = STOCK, ["left off"] = "both off", ["both off"] = "left off" }, shot = "front" },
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
} :: { [string]: { { Line } } }

-- The car's own panels as buttons (client UI/Components/ModsTouch; the owner,
-- 2026-12-27: "do a version where each panel u hover over under bumper delete
-- can be highlighted and not labled"). `pieces`: the car's pieces (or the
-- kit's) whose shape is pointed at, a ghost of which stands where the panel is
-- off; `wheels`: the four wheels in their place. `tap`: the option of its
-- first slot a tap puts on, or back to stock; `pair`: the same slot's other
-- side, and both. `with`: more of what lights with it, where it is on the
-- car (the plain roof over the sunroof). `solid`: the piece is only a part of one of the car's, so it
-- is drawn over it to light. `shot`: the camera goes there; none: it stays.
export type Panel = {
	id: string,
	slots: { string },
	cards: string?,
	pieces: { string },
	with: string?,
	wheels: boolean?,
	tap: string?,
	pair: { other: string, both: string }?,
	solid: boolean?,
	shot: string?,
}
menu.panels = {
	{ id = "front_bumper", slots = { "front_bumper", "bumper_finish" }, pieces = { "P107" }, tap = "off" },
	{ id = "grille", slots = { "grille" }, pieces = { "P190" }, tap = "removed" },
	{ id = "fender_left", slots = { "fenders" }, pieces = { "Dust_Fender_L" }, solid = true, tap = "left off", pair = { other = "right off", both = "both off" } },
	{ id = "fender_right", slots = { "fenders" }, pieces = { "Dust_Fender_R" }, solid = true, tap = "right off", pair = { other = "left off", both = "both off" } },
	{ id = "bonnet", slots = { "bonnet", "bonnet_finish", "brace", "film_bonnet", "film_tape" }, pieces = { "P192" }, tap = "off" },
	{ id = "roof", slots = { "film_roof" }, pieces = { "P92" }, with = "RoofCover" },
	{ id = "doors", slots = { "dust" }, pieces = { "P93", "P102", "P122", "P151" }, tap = "on" },
	{ id = "boot", slots = { "film_boot", "plates" }, pieces = { "P165" } },
	{ id = "rear_bumper", slots = { "rear_bumper", "bumper_finish" }, pieces = { "P40" }, tap = "off" },
	{ id = "wheels", slots = {}, cards = "stance", pieces = {}, wheels = true, shot = "side" },
} :: { Panel }

-- The options shown as cards (a family's `cards`): their names.
menu.cards = {
	stance = {
		{ id = STOCK, name = "Stock" },
		{ id = "low", name = "Low" },
		{ id = "qutb", name = "Qutb" },
		{ id = "nose down", name = "Nose Down" },
		{ id = "tail down", name = "Tail Down" },
	},
} :: { [string]: { Option } }

return menu
