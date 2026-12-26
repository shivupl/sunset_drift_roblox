--!strict
-- How the garage's MODS page lists the Kamri '07's kit: which slots stand on
-- which sub-tab (GarageConfig.views.mods), what each option is called, and
-- which close-up shows it (GarageConfig.shots). An option not named here is
-- not on the page. Order here is only the page's; the saved order is the
-- kit's own (Kamri07Kit.slots).
export type Option = { id: string, name: string }
export type Slot = { id: string, view: string, shot: string, options: { Option } }

local menu = {}

-- The ready-made builds' names, in the kit's order (Kamri07Kit.builds).
menu.builds = { "Corner Cut", "Fresh Delivery", "Low & Polished", "No Bumpers", "Stripped", "Desert Run" }

menu.slots = {
	{ id = "front_bumper", view = "body", shot = "front", options = {
		{ id = "off", name = "No Front Bumper" },
		{ id = "left corner cut", name = "Front Cut Left" },
		{ id = "right corner cut", name = "Front Cut Right" },
		{ id = "both corners cut", name = "Front Cut Both" },
	} },
	{ id = "rear_bumper", view = "body", shot = "bumper", options = {
		{ id = "off", name = "No Rear Bumper" },
		{ id = "left corner cut", name = "Rear Cut Left" },
		{ id = "right corner cut", name = "Rear Cut Right" },
		{ id = "both corners cut", name = "Rear Cut Both" },
	} },
	{ id = "fenders", view = "body", shot = "front", options = {
		{ id = "left off", name = "No Left Fender" },
		{ id = "right off", name = "No Right Fender" },
		{ id = "both off", name = "No Fenders" },
	} },
	{ id = "bonnet", view = "body", shot = "bonnet", options = {
		{ id = "off", name = "No Bonnet" },
		{ id = "hammered", name = "Hammered Bonnet" },
	} },
	{ id = "brace", view = "body", shot = "bonnet", options = { { id = "bar", name = "Strut Bar" } } },
	{ id = "grille", view = "body", shot = "front", options = {
		{ id = "black mesh", name = "Black Mesh Grille" },
		{ id = "removed", name = "No Grille" },
	} },
	{ id = "bumper_finish", view = "body", shot = "front", options = { { id = "unpainted black", name = "Black Bumpers" } } },
	{ id = "bonnet_finish", view = "body", shot = "bonnet", options = { { id = "satin black", name = "Black Bonnet" } } },

	{ id = "wheels", view = "wheels", shot = "wheel", options = {
		{ id = "black steel", name = "Black Steel" },
		{ id = "steel with covers", name = "Steel & Covers" },
		{ id = "7-spoke alloy 16", name = "7-Spoke 16" },
		{ id = "multi-spoke 18", name = "Multi-Spoke 18" },
		{ id = "deep-dish mesh 18", name = "Deep Dish 18" },
		{ id = "twin-spoke 19", name = "Twin-Spoke 19" },
	} },
	{ id = "stance", view = "wheels", shot = "side", options = {
		{ id = "low", name = "Low" },
		{ id = "qutb", name = "Qutb" },
		{ id = "nose down", name = "Nose Down" },
		{ id = "tail down", name = "Tail Down" },
	} },
	{ id = "exhaust", view = "wheels", shot = "exhaustTips", options = {
		{ id = "big round tips", name = "Big Round Tips" },
		{ id = "twin tips", name = "Twin Tips" },
		{ id = "open side pipe", name = "Side Pipe" },
	} },

	{ id = "film_bonnet", view = "extras", shot = "bonnet", options = {
		{ id = "fresh", name = "Bonnet Film" },
		{ id = "torn", name = "Torn Bonnet Film" },
	} },
	{ id = "film_roof", view = "extras", shot = "windscreen", options = {
		{ id = "fresh", name = "Roof Film" },
		{ id = "torn", name = "Torn Roof Film" },
	} },
	{ id = "film_boot", view = "extras", shot = "bumper", options = {
		{ id = "fresh", name = "Boot Film" },
		{ id = "torn", name = "Torn Boot Film" },
	} },
	{ id = "film_tape", view = "extras", shot = "bonnet", options = { { id = "blue tape", name = "Blue Tape" } } },
	{ id = "seat_nylon", view = "extras", shot = "side", options = { { id = "clear", name = "Seat Nylon" } } },
	{ id = "plates", view = "extras", shot = "plate", options = { { id = "empty holders", name = "No Plates" } } },
	{ id = "stickers", view = "extras", shot = "side", options = { { id = "on", name = "Dealer Stickers" } } },
	{ id = "dust", view = "extras", shot = "full", options = { { id = "on", name = "Desert Dust" } } },
	{ id = "write_screen", view = "extras", shot = "windscreen", options = {
		{ id = "yard", name = "Screen: Yard" },
		{ id = "year", name = "Screen: Year" },
		{ id = "road", name = "Screen: Road" },
	} },
	{ id = "write_door", view = "extras", shot = "side", options = {
		{ id = "yard", name = "Door: Yard" },
		{ id = "sunset", name = "Door: Sunset" },
		{ id = "easy", name = "Door: Easy" },
		{ id = "qutb", name = "Door: Qutb" },
	} },
	{ id = "write_boot", view = "extras", shot = "bumper", options = { { id = "yard", name = "Boot: Yard" } } },
	{ id = "headlight_film", view = "extras", shot = "head", options = { { id = "yellow", name = "Yellow Lamp Film" } } },
	{ id = "parking_lights", view = "extras", shot = "head", options = { { id = "orange", name = "Orange Markers" } } },
	{ id = "fog_lamps", view = "extras", shot = "head", options = {
		{ id = "yellow", name = "Yellow Fogs" },
		{ id = "clear", name = "Clear Fogs" },
	} },
	{ id = "tail_lights", view = "extras", shot = "tail", options = { { id = "smoked", name = "Smoked Tails" } } },
	{ id = "window_tint", view = "extras", shot = "side", options = {
		{ id = "clear", name = "Clear Glass" },
		{ id = "dark", name = "Dark Glass" },
	} },
	{ id = "sun_strip", view = "extras", shot = "windscreen", options = { { id = "dark", name = "Sun Strip" } } },
	{ id = "seats", view = "extras", shot = "side", options = {
		{ id = "white", name = "White Seats" },
		{ id = "beige", name = "Beige Seats" },
		{ id = "tan", name = "Tan Seats" },
		{ id = "red", name = "Red Seats" },
	} },
	{ id = "mirror_hanger", view = "extras", shot = "windscreen", options = { { id = "beads", name = "Beads & Falcon" } } },
} :: { Slot }

return menu
