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
	picture: Picture?, -- (none: the whole car, BUILDS)
}

local menu = {}

-- Out of the game for now, wherever they were chosen (the owner, 2026-12-27:
-- "ok remove the wheels option for now and the stickers with arabic wirting
-- also"): on no page, in no build, and dropped from a saved look. Their pieces
-- stay in the kit; to bring one back, take it off this list and give it a row.
menu.held = { "wheels", "stickers", "write_screen", "write_door", "write_boot" }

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

local NO_BONNET: Blocked = { slot = "bonnet", options = { "off" }, says = "NO BONNET" }
local NO_FRONT: Blocked = { slot = "front_bumper", options = { "off" }, says = "NO BUMPER" }
-- (The film was cut to the factory's bonnet, not the hammered one.)
local NO_FLAT_BONNET: Blocked = { slot = "bonnet", options = { "off", "hammered" }, says = "NOT ON THIS BONNET" }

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
				plain(STOCK, "FULL"),
				plain("hammered", "HAMMERED"),
				plain("off", "OFF"),
			}),
			switch("bonnet_finish", "Black bonnet", "bonnet", "satin black", NO_BONNET),
			switch("brace", "Strut bar", "bonnet", "bar"),
			pick("fenders", "Front fenders", "front", {
				plain(STOCK, "FULL"),
				sides("OFF", "left off", "right off", "both off", "frontLeft"),
			}),
			pick("grille", "Grille", "front", {
				plain(STOCK, "FULL"),
				plain("black mesh", "MESH"),
				plain("removed", "OFF"),
			}, NO_FRONT),
			pick("exhaust", "Exhaust", "exhaustTips", {
				plain(STOCK, "STOCK"),
				plain("big round tips", "BIG"),
				plain("twin tips", "TWIN"),
				plain("open side pipe", "SIDE"),
			}),
		} },
	{ id = "stance", name = "STANCE", shot = "side", cards = "stance", rows = {},
		picture = { from = Vector3.new(1, 0.08, -0.25), at = Vector3.new(0.9, -0.5, -0.56), span = 0.34 } },
	{ id = "lights", name = "LIGHTS", shot = "head",
		picture = { from = Vector3.new(0.7, 0.2, -1), at = Vector3.new(0.72, 0, -0.85), span = 0.24 },
		rows = {
			switch("headlight_film", "Yellow headlights", "head", "yellow"),
			switch("parking_lights", "Orange markers", "head", "orange"),
			switch("tail_lights", "Smoked tails", "tail", "smoked"),
			pick("fog_lamps", "Fog lights", "head", {
				plain(STOCK, "OFF"),
				plain("clear", "CLEAR"),
				plain("yellow", "YELLOW"),
			}, NO_FRONT),
		} },
	{ id = "cabin", name = "CABIN", shot = "side",
		picture = { from = Vector3.new(0.8, 0.45, -1), at = Vector3.new(0, 0, 0.1), span = 0.62, only = { "P158", "SteeringWheel_P69", "SteeringWheel_P85", "P42" } },
		rows = {
			pick("seats", "Seats", "side", {
				plain(STOCK, "STOCK"),
				plain("white", "WHITE", Color3.fromRGB(232, 230, 224)),
				plain("beige", "BEIGE", Color3.fromRGB(204, 184, 150)),
				plain("tan", "TAN", Color3.fromRGB(150, 98, 58)),
				plain("red", "RED", Color3.fromRGB(140, 22, 26)),
			}),
			switch("seat_nylon", "Nylon on seats", "side", "clear"),
			switch("mirror_hanger", "Beads & falcon", "windscreen", "beads"),
			switch("sun_strip", "Sun strip", "windscreen", "dark"),
			pick("window_tint", "Windows", "side", {
				plain(STOCK, "STOCK"),
				plain("clear", "CLEAR"),
				plain("dark", "DARK"),
			}),
		} },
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
