--!strict
-- The menus, the same on all nine cars. The first option is the car as it is.
-- Generated. The Camry has `extraSlots` of its own. What each Misc set is on a car is in that car's `misc`.
local Slots = {}

Slots.slots = {
	{ tab = "Deletes", id = "front_bumper", name = "Front bumper", options = { "stock", "off", "left corner cut", "right corner cut", "both corners cut" } },
	{ tab = "Deletes", id = "rear_bumper", name = "Rear bumper", options = { "stock", "off", "left corner cut", "right corner cut", "both corners cut" } },
	{ tab = "Deletes", id = "fenders", name = "Front fenders", options = { "stock", "left off", "right off", "both off" } },
	{ tab = "Deletes", id = "bonnet", name = "Bonnet", options = { "stock", "off", "hammered" } },
	{ tab = "Parts", id = "grille", name = "Grille", options = { "stock", "black mesh", "removed" } },
	{ tab = "Parts", id = "brace", name = "Strut bar", options = { "stock", "bar" } },
	{ tab = "Parts", id = "plates", name = "Plate holders", options = { "stock", "empty holders" } },
	{ tab = "Wear", id = "film_bonnet", name = "Bonnet film", options = { "stock", "fresh", "torn" } },
	{ tab = "Wear", id = "film_roof", name = "Roof film", options = { "stock", "fresh", "torn" } },
	{ tab = "Wear", id = "film_boot", name = "Boot film", options = { "stock", "fresh", "torn" } },
	{ tab = "Wear", id = "film_tape", name = "Transit tape", options = { "stock", "blue tape" } },
	{ tab = "Wear", id = "dust", name = "Desert dust", options = { "stock", "on" } },
	{ tab = "Paint", id = "bumper_finish", name = "Bumpers", options = { "stock", "unpainted black" } },
	{ tab = "Paint", id = "bonnet_finish", name = "Bonnet finish", options = { "stock", "satin black" } },
	{ tab = "Wheels", id = "wheels", name = "Wheels", options = { "stock", "black steel", "7-spoke alloy", "multi-spoke", "twin-spoke", "deep-dish mesh", "chrome five-spoke" } },
	{ tab = "Misc", id = "misc_front", name = "Front", options = { "stock", "on" } },
	{ tab = "Misc", id = "misc_rear", name = "Rear", options = { "stock", "on" } },
	{ tab = "Misc", id = "misc_sides", name = "Sides", options = { "stock", "on" } },
	{ tab = "Misc", id = "misc_engine", name = "Engine", options = { "stock", "on" } },
} :: { { tab: string, id: string, name: string, options: { string } } }

-- The sliders. Heights and widths in mm, camber in degrees (the tyre's top
-- leans in), tyre size in percent.
Slots.stance = {
	{ id = "front", name = "Front height", min = -80, max = 60, stock = 0 },
	{ id = "rear", name = "Rear height", min = -80, max = 60, stock = 0 },
	{ id = "camberFront", name = "Front camber", min = 0, max = 12, stock = 0 },
	{ id = "camberRear", name = "Rear camber", min = 0, max = 12, stock = 0 },
	{ id = "widthFront", name = "Front width", min = 0, max = 60, stock = 0 },
	{ id = "widthRear", name = "Rear width", min = 0, max = 60, stock = 0 },
	{ id = "tyreSize", name = "Tyre size", min = 88, max = 100, stock = 100 },
} :: { { id: string, name: string, min: number, max: number, stock: number } }

-- Ready-made builds; the paint is the garage's own.
Slots.builds = {
	{ name = "Corner cut", kit = { front_bumper = "left corner cut", rear_bumper = "left corner cut", wheels = "black steel", film_bonnet = "torn" }, stance = { front = -25, rear = -25, camberFront = 2, camberRear = 2 } },
	{ name = "Fresh delivery", kit = { film_bonnet = "fresh", film_roof = "fresh", film_boot = "fresh", film_tape = "blue tape", wheels = "black steel", plates = "empty holders" }, stance = {  } },
	{ name = "Stripped to the metal", kit = { front_bumper = "off", rear_bumper = "off", fenders = "both off", bonnet = "off", brace = "bar", wheels = "black steel", dust = "on" }, stance = {  } },
	{ name = "Low and polished", kit = { film_bonnet = "torn", film_roof = "torn", film_boot = "torn", grille = "black mesh", wheels = "deep-dish mesh" }, stance = { front = -80, rear = -80, camberFront = 6, camberRear = 8, widthFront = 25, widthRear = 35, tyreSize = 95 } },
	{ name = "Desert run", kit = { dust = "on", bonnet = "hammered", bumper_finish = "unpainted black", front_bumper = "both corners cut", rear_bumper = "off", wheels = "black steel" }, stance = { front = 20, rear = 20 } },
} :: { { name: string, kit: { [string]: string }, stance: { [string]: number } } }

return Slots
