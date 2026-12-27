--!strict
-- kamri07: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "kamri07"
kit.theme = "Fresh delivery"

-- ONLY ON THIS CAR. Its first kit (Kamri07Kit, meshes named K07_...) is in the
-- game already, and this file replaces that whole module. Pieces below with a
-- K07_ mesh keep the mesh and id they have in the game: nothing to import.

-- Extra menus, on top of the ones in Slots.
kit.extraSlots = {
	{ id = "exhaust", name = "Exhaust", options = { "stock", "big round tips", "twin tips", "open side pipe" } },
	{ id = "stickers", name = "Dealer stickers", options = { "stock", "on" } },
	{ id = "write_screen", name = "Windscreen marker", options = { "stock", "yard", "year", "road" } },
	{ id = "write_door", name = "Door marker", options = { "stock", "yard", "sunset", "easy", "qutb" } },
	{ id = "write_boot", name = "Boot marker", options = { "stock", "yard" } },
	{ id = "headlight_film", name = "Headlight film", options = { "stock", "yellow" } },
	{ id = "parking_lights", name = "Corner markers", options = { "stock", "orange" } },
	{ id = "fog_lamps", name = "Fog lamps", options = { "stock", "yellow", "clear" } },
	{ id = "tail_lights", name = "Tail lamps", options = { "stock", "smoked" } },
	{ id = "window_tint", name = "Window tint", options = { "stock", "clear", "dark" } },
	{ id = "sun_strip", name = "Sun strip", options = { "stock", "dark" } },
	{ id = "seats", name = "Seats", options = { "stock", "white", "beige", "tan", "red" } },
	{ id = "seat_nylon", name = "Nylon seat covers", options = { "stock", "clear" } },
	{ id = "mirror_hanger", name = "Beads and falcon", options = { "stock", "beads" } },
} :: { { id: string, name: string, options: { string } } }
kit.extraOptions = { wheels = { "steel with covers" } } :: { [string]: { string } }

-- Always, stock car included: these store pieces stay hidden and these keep
-- their new look, as with the first kit.
kit.baseHides = { "Trim_Badge", "P200", "P201", "P60", "P61", "P62", "P63" } :: { string }
kit.baseRecolours = {
	HeadLamps_P64 = { color = Color3.fromRGB(235, 240, 244), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
	P123 = { color = Color3.fromRGB(206, 209, 213), material = Enum.Material.Metal, transparency = 0 },
	P121 = { color = Color3.fromRGB(206, 209, 213), material = Enum.Material.Metal, transparency = 0 },
	Indicators_P35 = { color = Color3.fromRGB(214, 214, 210), material = Enum.Material.SmoothPlastic, transparency = 0 },
} :: { [string]: { color: Color3, material: Enum.Material, transparency: number } }

-- An extra slot that stands back when the garage's own item is fitted there.
kit.standsBack = { window_tint = "tint", tail_lights = "tail", sun_strip = "decal", exhaust = "exhaust" } :: { [string]: string }

-- Choices saved with the first kit, in the new words. The four stance presets
-- became slider values.
kit.oldNames = {
	wheels = {
		["7-spoke alloy 16"] = "7-spoke alloy",
		["multi-spoke 18"] = "multi-spoke",
		["twin-spoke 19"] = "twin-spoke",
		["deep-dish mesh 18"] = "deep-dish mesh",
	},
	stance = {
		["low"] = { front = -32, rear = -32, camberFront = 2, camberRear = 2 },
		["tail down"] = { front = 15, rear = -50, camberFront = 1, camberRear = 4 },
		["nose down"] = { front = -43, rear = 30, camberFront = 3, camberRear = 1 },
		["qutb"] = { front = -43, rear = -52, camberFront = 4, camberRear = 5 },
	},
}

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Foam corner guards", what = "Blue transport foam still taped to the front bumper corners.", hides = {}, sets = {  } },
	misc_rear = { name = "Rear foam guards", what = "The same foam on the rear bumper corners.", hides = {}, sets = {  } },
	misc_sides = { name = "Door foam", what = "Foam blocks taped along the doors, as cars come off the truck.", hides = {}, sets = {  } },
	misc_engine = { name = "Transport caps", what = "Foam block taped to the engine cover, bright caps and a paper tag.", hides = {}, sets = {  } },
} :: { [string]: { name: string, what: string, hides: { string }, sets: { [string]: string } } }

-- Options that need the OPTIONAL file (edited copies of this car's own meshes).
kit.needsEdited = {
	front_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	rear_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	fenders = { "both off", "left off", "right off" },
	bonnet = { "hammered" },
	grille = { "removed" },
} :: { [string]: { string } }

-- One mesh of the store car cut into several, so that a panel in it can come
-- off. Swap the store piece for all its parts, then hide or recolour a part.
kit.splits = {
	P124 = { "Fender_L", "P124_Rest" },
	P127 = { "Fender_R", "P127_Rest" },
	P193 = { "GrilleSlats", "P193_Rest" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "P107", "P193_Rest", "P58", "GrilleSlats", "P166", "P190", "P38", "Trim_Badge", "P193" },
		["left corner cut"] = { "P107", "P58" },
		["right corner cut"] = { "P107", "P58" },
		["both corners cut"] = { "P107", "P58" },
	},
	rear_bumper = {
		off = { "P40" },
		["left corner cut"] = { "P40" },
		["right corner cut"] = { "P40" },
		["both corners cut"] = { "P40" },
	},
	fenders = {
		["left off"] = { "Fender_L" },
		["right off"] = { "Fender_R" },
		["both off"] = { "Fender_L", "Fender_R" },
	},
	bonnet = {
		off = { "P192" },
		hammered = { "P192" },
	},
	grille = {
		removed = { "GrilleSlats", "P166", "P190", "P38", "Trim_Badge" },
		["black mesh"] = { "P166", "P190", "P38", "Trim_Badge" },
	},
	exhaust = {
		["open side pipe"] = { "P31", "P50" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "P200", "P201", "P41", "P60", "P61", "P62", "P63" } :: { string }
-- Maker's badges: always off, if the OPTIONAL file is in.
kit.logoHides = {} :: { string }

-- Kit pieces an option takes off, * is any text: they sit on the panel that goes.
kit.clashes = {
	{ slot = "front_bumper", option = "off", hide = { "Dust_FrontCorner_*", "Holder_Front" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "Dust_FrontCorner_L" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "Dust_FrontCorner_R" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "Dust_FrontCorner_*" } },
	{ slot = "rear_bumper", option = "off", hide = { "Dust_RearCorner_*" } },
	{ slot = "rear_bumper", option = "left corner cut", hide = { "Dust_RearCorner_L" } },
	{ slot = "rear_bumper", option = "right corner cut", hide = { "Dust_RearCorner_R" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "Dust_RearCorner_*" } },
	{ slot = "fenders", option = "left off", hide = { "Dust_Fender_L" } },
	{ slot = "fenders", option = "right off", hide = { "Dust_Fender_R" } },
	{ slot = "fenders", option = "both off", hide = { "Dust_Fender_*", "Arch_F_*" } },
	{ slot = "bonnet", option = "off", hide = { "Film_Bonnet_*", "Film_Tape", "Dust_Bonnet" } },
	{ slot = "bonnet", option = "hammered", hide = { "Film_Bonnet_*", "Film_Tape", "Dust_Bonnet" } },
	{ slot = "front_bumper", option = "off", hide = { "G_*", "Emblem_Front" } },
	{ slot = "front_bumper", option = "off", hide = { "Foam_F_L", "Foam_FT_L", "Foam_F_R", "Foam_FT_R" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "Foam_F_L", "Foam_FT_L", "Foam_F_R", "Foam_FT_R" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "Foam_F_L", "Foam_FT_L" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "Foam_F_R", "Foam_FT_R" } },
	{ slot = "rear_bumper", option = "off", hide = { "Foam_B_L", "Foam_BT_L", "Foam_B_R", "Foam_BT_R" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "Foam_B_L", "Foam_BT_L", "Foam_B_R", "Foam_BT_R" } },
	{ slot = "rear_bumper", option = "left corner cut", hide = { "Foam_B_L", "Foam_BT_L" } },
	{ slot = "rear_bumper", option = "right corner cut", hide = { "Foam_B_R", "Foam_BT_R" } },
	{ slot = "exhaust", option = "open side pipe", hide = { "R_Sil", "R_Seam" } },
	{ slot = "front_bumper", option = "off", hide = { "Fog_Lens_W_L", "Fog_Lens_W_R", "Fog_Lens_Y_L", "Fog_Lens_Y_R", "Fog_Ring_W_L", "Fog_Ring_W_R", "Fog_Ring_Y_L", "Fog_Ring_Y_R" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "Fog_Lens_W_L", "Fog_Lens_Y_L", "Fog_Ring_W_L", "Fog_Ring_Y_L" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "Fog_Lens_W_R", "Fog_Lens_Y_R", "Fog_Ring_W_R", "Fog_Ring_Y_R" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "Fog_Lens_W_L", "Fog_Lens_W_R", "Fog_Lens_Y_L", "Fog_Lens_Y_R", "Fog_Ring_W_L", "Fog_Ring_W_R", "Fog_Ring_Y_L", "Fog_Ring_Y_R" } },
} :: { { slot: string, option: string, hide: { string } } }

-- A group of `inner` pieces shows while any of its pairs is on ("*": anything
-- but stock).
kit.under = {
	front = { { "front_bumper", "*" }, { "rear_bumper", "*" }, { "fenders", "*" }, { "bonnet", "*" }, { "grille", "*" }, { "misc_front", "*" }, { "misc_rear", "*" }, { "misc_sides", "*" } },
	underbody = { { "front_bumper", "*" }, { "rear_bumper", "*" }, { "fenders", "*" }, { "bonnet", "*" }, { "grille", "*" }, { "misc_front", "*" }, { "misc_rear", "*" }, { "misc_sides", "*" } },
	rear = { { "rear_bumper", "*" } },
	engine = { { "bonnet", "off" }, { "front_bumper", "*" }, { "fenders", "*" }, { "grille", "removed" } },
	firewall = { { "bonnet", "off" }, { "front_bumper", "*" }, { "fenders", "*" }, { "grille", "removed" } },
	fenders_L = { { "fenders", "left off" }, { "fenders", "both off" }, { "front_bumper", "left corner cut" }, { "front_bumper", "both corners cut" }, { "front_bumper", "off" }, { "bonnet", "off" } },
	fenders_R = { { "fenders", "right off" }, { "fenders", "both off" }, { "front_bumper", "right corner cut" }, { "front_bumper", "both corners cut" }, { "front_bumper", "off" }, { "bonnet", "off" } },
} :: { [string]: { { string } } }

-- New looks while an option is on.
export type Look = { color: Color3, material: Enum.Material, transparency: number }
kit.recolours = {
	bumper_finish = {
		["unpainted black"] = {
			P107 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P107_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P107_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P107_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P40 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P40_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P40_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			P40_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	bonnet_finish = {
		["satin black"] = {
			P192 = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Bonnet_Hammered = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	tail_lights = {
		smoked = {
			TailLamps_P68 = { color = Color3.fromRGB(44, 6, 8), material = Enum.Material.SmoothPlastic, transparency = 0 },
			TailLamps_P189 = { color = Color3.fromRGB(44, 6, 8), material = Enum.Material.SmoothPlastic, transparency = 0 },
			TailLamps_P204 = { color = Color3.fromRGB(44, 6, 8), material = Enum.Material.SmoothPlastic, transparency = 0 },
			TailLamps_P128 = { color = Color3.fromRGB(44, 6, 8), material = Enum.Material.SmoothPlastic, transparency = 0 },
			TailLamps_P82 = { color = Color3.fromRGB(44, 6, 8), material = Enum.Material.SmoothPlastic, transparency = 0 },
			TailLamps_P197 = { color = Color3.fromRGB(44, 6, 8), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	headlight_film = {
		yellow = {
			HeadLamps_P64 = { color = Color3.fromRGB(248, 206, 40), material = Enum.Material.SmoothPlastic, transparency = 0.58 },
		},
	},
	window_tint = {
		clear = {
			P72 = { color = Color3.fromRGB(205, 218, 216), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
			P153 = { color = Color3.fromRGB(205, 218, 216), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
			P34 = { color = Color3.fromRGB(205, 218, 216), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
			P172 = { color = Color3.fromRGB(205, 218, 216), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
			P155 = { color = Color3.fromRGB(205, 218, 216), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
			P37 = { color = Color3.fromRGB(205, 218, 216), material = Enum.Material.SmoothPlastic, transparency = 0.9 },
		},
		dark = {
			P72 = { color = Color3.fromRGB(8, 9, 11), material = Enum.Material.SmoothPlastic, transparency = 0.22 },
			P153 = { color = Color3.fromRGB(8, 9, 11), material = Enum.Material.SmoothPlastic, transparency = 0.22 },
			P34 = { color = Color3.fromRGB(8, 9, 11), material = Enum.Material.SmoothPlastic, transparency = 0.22 },
			P172 = { color = Color3.fromRGB(8, 9, 11), material = Enum.Material.SmoothPlastic, transparency = 0.22 },
			P155 = { color = Color3.fromRGB(8, 9, 11), material = Enum.Material.SmoothPlastic, transparency = 0.22 },
			P37 = { color = Color3.fromRGB(8, 9, 11), material = Enum.Material.SmoothPlastic, transparency = 0.22 },
		},
	},
	parking_lights = {
		orange = {
			Indicators_P35 = { color = Color3.fromRGB(255, 122, 16), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	seats = {
		red = {
			P158 = { color = Color3.fromRGB(140, 22, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
		tan = {
			P158 = { color = Color3.fromRGB(150, 98, 58), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
		beige = {
			P158 = { color = Color3.fromRGB(204, 184, 150), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
		white = {
			P158 = { color = Color3.fromRGB(232, 230, 224), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
} :: { [string]: { [string]: { [string]: Look } } }

-- The pieces of each wheel.
kit.wheelSets = {
	["7-spoke alloy"] = { "W_Rim_Alloy7", "W_Tyre_16_Alloy7", "W_Disc_Alloy7" },
	["multi-spoke"] = { "W_Rim_Multi18", "W_Tyre_18_Multi18", "W_Disc_Multi18" },
	["twin-spoke"] = { "W_Rim_Multi19", "W_Tyre_19_Multi19", "W_Disc_Multi19" },
	["deep-dish mesh"] = { "D_Lip", "D_Barrel", "D_Mesh", "D_Bolts", "D_Tyre", "D_Disc" },
	["chrome five-spoke"] = { "V_Rim", "V_Bolts", "V_Tyre", "V_Disc" },
	["black steel"] = { "B_Backing", "B_Nuts", "B_Steel", "B_Tyre" },
	["steel with covers"] = { "H_Cover", "H_SteelBehindCover", "B_Backing", "B_Nuts", "B_Steel", "B_Tyre" },
} :: { [string]: { string } }
kit.caliperPieces = {} :: { string }

-- Stance, drawn only. `bodyLevelM` lifts the body at each axle so that it sits
-- level; heights count from there. `clearanceM`: ground to the lowest piece.
-- `minHeightMm`: the lowest height with every tyre 5 mm off the panels, at up to
-- 38 degrees of steering. 75 numbers: size, then camber, then width.
kit.stance = {
	bodyLevelM = { front = 0, rear = 0 },
	clearanceM = { front = 0.156, rear = 0.137 },
	wheelRadiusM = 0.3299,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -72, -80, -80, -80, -77, -70, -70, -72, -80, -77, -60, -60, -60, -60, -57, -62, -62, -62, -60, -55, -62, -62, -62, -60, -55, -50, -57, -62, -60, -55, -50, -50, -50, -60, -57, -40, -40, -40, -40, -35, -40, -40, -42, -37, -35, -40, -42, -42, -37, -35, -30, -37, -42, -37, -35, -27, -30, -42, -40, -35 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -77, -80, -80, -80, -75, -75, -77, -80, -80, -72, -75, -75, -77, -80, -62, -62, -62, -62, -60, -60, -60, -62, -62, -60, -57, -57, -60, -62, -60, -52, -55, -57, -60, -60, -52, -52, -52, -57, -60, -42, -42, -42, -42, -40, -40, -40, -42, -42, -37, -37, -37, -40, -42, -37, -32, -35, -37, -40, -37, -32, -32, -32, -37, -37 },
				["multi-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -77, -80, -80, -77, -72, -75, -77, -80, -80, -72, -72, -72, -77, -80, -62, -62, -62, -62, -60, -60, -60, -62, -62, -57, -55, -57, -60, -62, -57, -52, -55, -57, -60, -57, -50, -52, -52, -57, -60, -42, -42, -42, -40, -37, -40, -40, -42, -40, -37, -35, -37, -40, -40, -37, -32, -35, -37, -40, -37, -30, -30, -32, -35, -37 },
				["twin-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -77, -77, -80, -80, -77, -72, -75, -77, -80, -77, -70, -72, -75, -77, -80, -62, -62, -62, -60, -57, -60, -60, -62, -60, -57, -57, -57, -60, -62, -57, -52, -55, -57, -60, -57, -50, -52, -52, -57, -57, -42, -42, -42, -40, -37, -40, -40, -42, -40, -35, -35, -37, -40, -40, -35, -32, -35, -37, -40, -35, -30, -30, -32, -35, -37 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -77, -80, -80, -77, -72, -75, -77, -80, -80, -72, -72, -72, -77, -80, -62, -62, -62, -62, -60, -60, -60, -62, -62, -57, -55, -57, -60, -62, -57, -52, -55, -57, -60, -57, -50, -52, -52, -57, -60, -42, -42, -42, -40, -37, -40, -40, -42, -40, -37, -35, -37, -40, -40, -37, -32, -35, -37, -40, -37, -30, -30, -32, -35, -37 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -77, -77, -80, -80, -77, -72, -75, -77, -80, -77, -70, -72, -75, -77, -80, -62, -62, -62, -60, -57, -60, -60, -62, -60, -57, -57, -57, -60, -62, -57, -52, -55, -57, -60, -57, -50, -52, -52, -57, -57, -42, -42, -42, -40, -37, -40, -40, -42, -40, -35, -35, -37, -40, -40, -35, -32, -35, -37, -40, -35, -30, -30, -32, -35, -37 },
				["black steel"] = { -80, -80, -80, -80, -80, -77, -80, -80, -80, -80, -75, -77, -80, -80, -80, -75, -75, -77, -80, -80, -72, -75, -75, -77, -80, -60, -62, -62, -62, -60, -57, -60, -62, -62, -60, -55, -57, -60, -62, -60, -55, -55, -57, -60, -62, -52, -55, -55, -55, -60, -40, -42, -42, -42, -40, -37, -40, -42, -42, -40, -35, -37, -40, -42, -40, -35, -32, -35, -40, -40, -32, -32, -35, -35, -40 },
				["steel with covers"] = { -80, -80, -80, -80, -80, -77, -80, -80, -80, -80, -75, -77, -80, -80, -80, -75, -75, -77, -80, -80, -72, -75, -75, -77, -80, -60, -62, -62, -62, -60, -57, -60, -62, -62, -60, -55, -57, -60, -62, -60, -55, -55, -57, -60, -62, -52, -55, -55, -55, -60, -40, -42, -42, -42, -40, -37, -40, -42, -42, -40, -35, -37, -40, -42, -40, -35, -32, -35, -40, -40, -32, -32, -35, -35, -40 },
			},
			rear = {
				stock = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -72, -72, -80, -80, -80, -72, -67, -80, -80, -80, -80, -67, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -62, -55, -52, -55, -80, -77, -60, -50, -47, -80, -80, -72, -57, -47, -80, -80, -80, -70, -55, -80, -80, -80, -77, -62 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -75, -80, -80, -80, -77, -70, -80, -80, -80, -80, -75, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -72, -57, -55, -55, -80, -80, -70, -55, -50, -80, -80, -80, -67, -50, -80, -80, -80, -80, -65, -80, -80, -80, -80, -72 },
				["multi-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -75, -80, -80, -80, -75, -70, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -72, -57, -55, -55, -80, -80, -70, -52, -50, -80, -80, -80, -67, -47, -80, -80, -80, -77, -62, -80, -80, -80, -80, -70 },
				["twin-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -75, -75, -80, -80, -80, -75, -70, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -70, -55, -55, -55, -80, -80, -67, -50, -50, -80, -80, -80, -65, -47, -80, -80, -80, -75, -62, -80, -80, -80, -80, -67 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -75, -80, -80, -80, -75, -70, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -72, -57, -55, -55, -80, -80, -70, -52, -50, -80, -80, -80, -67, -47, -80, -80, -80, -77, -62, -80, -80, -80, -80, -70 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -75, -75, -80, -80, -80, -75, -70, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -70, -55, -55, -55, -80, -80, -67, -50, -50, -80, -80, -80, -65, -47, -80, -80, -80, -75, -62, -80, -80, -80, -80, -67 },
				["black steel"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -75, -80, -80, -80, -80, -72, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -62, -55, -55, -80, -80, -75, -57, -50, -80, -80, -80, -72, -55, -80, -80, -80, -80, -67, -80, -80, -80, -80, -77 },
				["steel with covers"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -75, -80, -80, -80, -80, -72, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -62, -55, -55, -80, -80, -75, -57, -50, -80, -80, -80, -72, -55, -80, -80, -80, -80, -67, -80, -80, -80, -80, -77 },
			},
		},
		misc = {
			front = {
				stock = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["multi-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["twin-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["black steel"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["steel with covers"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
			},
			rear = {
				stock = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["multi-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["twin-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["black steel"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["steel with covers"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
			},
		},
	} :: { [string]: { [string]: { [string]: { number } } } },
}

-- The pieces. `mesh`: its name in the import files and in Meshes.
-- `paint`: the car's own paint. `like`: copy colour, texture and material from
-- that store piece. `look`: the image it wears (textures/).
export type Piece = {
	mesh: string,
	slot: string,
	option: string,
	sizeM: { number },
	offsetM: { number },
	color: Color3?,
	paint: boolean?,
	like: string?,
	lamp: string?,
	look: string?,
	material: Enum.Material?,
	transparency: number?,
	store: boolean?,
}
kit.pieces = {
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.1649, 0.4136, 0.4136 }, offsetM = { -0.0169, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.219, 0.6598, 0.6598 }, offsetM = { -0.014, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Bonnet_Hammered = { mesh = "SK_kamri07_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.6014, 0.2572, 1.1749 }, offsetM = { -0.0018, 0.8805, -1.6383 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1194, 0.4697, 0.4697 }, offsetM = { 0.0326, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0174, 0.4187, 0.4198 }, offsetM = { -0.0418, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0597, 0.2946, 0.3065 }, offsetM = { 0.0306, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0826, 0.4777, 0.4777 }, offsetM = { -0.0665, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.2209, 0.6598, 0.6598 }, offsetM = { -0.013, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_kamri07_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.6034, 0.2525, 1.1754 }, offsetM = { -0.0018, 0.8868, -1.641 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_kamri07_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.3259, 0.115, 0.3617 }, offsetM = { -0.0022, 1.0887, 2.1366 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_kamri07_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.3628, 0.7791, 0.9224 }, offsetM = { -0.736, 0.5749, -1.4268 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_kamri07_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.1589, 0.779, 0.9155 }, offsetM = { 0.8343, 0.5748, -1.4233 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_kamri07_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 0.8039, 0.5876, 0.7286 }, offsetM = { -0.5088, 0.4882, -1.9462 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_kamri07_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 0.7996, 0.5873, 0.7212 }, offsetM = { 0.5078, 0.488, -1.9488 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_kamri07_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 0.4117, 0.5795, 0.7985 }, offsetM = { -0.7033, 0.5474, 2.012 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_kamri07_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 0.3862, 0.5773, 0.7976 }, offsetM = { 0.7125, 0.5488, 2.0116 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_kamri07_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.2495, 0.2666, 0.7188 }, offsetM = { -0.0013, 1.2831, 1.5301 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_kamri07_Dust_Roof", slot = "dust", option = "on", sizeM = { 1.0837, 0.1165, 1.4834 }, offsetM = { -0.0019, 1.4315, 0.4599 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_kamri07_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.4772, 0.4288, 0.8983 }, offsetM = { -0.0018, 1.172, -0.7672 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_kamri07_Dust_Side_L", slot = "dust", option = "on", sizeM = { 0.4484, 0.7793, 3.3001 }, offsetM = { -0.6911, 0.5751, 0.6838 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_kamri07_Dust_Side_R", slot = "dust", option = "on", sizeM = { 0.4483, 0.7792, 3.3003 }, offsetM = { 0.6876, 0.5751, 0.6837 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_kamri07_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4019, 0.8413, -1.34 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_kamri07_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.75, 0.39, 0.555 }, offsetM = { -0.0469, 0.5949, -1.7425 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_kamri07_E_Battery", slot = "inner", option = "engine", sizeM = { 0.155, 0.155, 0.215 }, offsetM = { -0.5319, 0.7429, -1.788 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_kamri07_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.15, 0.018, 0.21 }, offsetM = { -0.5319, 0.8159, -1.788 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_kamri07_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4019, 0.9213, -1.365 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_kamri07_E_Block", slot = "inner", option = "engine", sizeM = { 0.54, 0.22, 0.25 }, offsetM = { 0.0481, 0.5999, -1.6 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Bolts = { mesh = "SK_kamri07_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.3381, 0.01, 0.1228 }, offsetM = { -0.0019, 0.8639, -1.4015 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_kamri07_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4019, 0.8413, -1.255 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4019, 0.8913, -1.345 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_kamri07_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.207, 0.166, 0.3147 }, offsetM = { 0.5296, 0.7519, -1.8053 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_kamri07_E_Brace", slot = "brace", option = "bar", sizeM = { 1.376, 0.062, 0.176 }, offsetM = { -0.0019, 0.9029, -1.385 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_Bright = { mesh = "SK_kamri07_E_Bright", slot = "inner", option = "engine", sizeM = { 0.312, 0.005, 0.28 }, offsetM = { 0.0481, 0.8719, -1.645 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	E_Clip = { mesh = "SK_kamri07_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.8666, 0.166, 0.004 }, offsetM = { 0.0545, 0.7963, -1.206 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Cover = { mesh = "SK_kamri07_E_Cover", slot = "inner", option = "engine", sizeM = { 0.53, 0.064, 0.36 }, offsetM = { 0.0481, 0.8379, -1.645 }, color = Color3.fromRGB(40, 42, 45), material = Enum.Material.Metal },
	E_Dark = { mesh = "SK_kamri07_E_Dark", slot = "inner", option = "engine", sizeM = { 1.05, 0.03, 0.56 }, offsetM = { -0.0019, 0.2999, -1.62 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_kamri07_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.2081, 0.827, -1.271 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_kamri07_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.7777, 0.2096, 0.4266 }, offsetM = { 0.0974, 0.7494, -1.8009 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_kamri07_E_Label", slot = "inner", option = "engine", sizeM = { 0.09, 0.002, 0.1 }, offsetM = { -0.3869, 0.8224, -1.905 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_kamri07_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0171, 0.02, 0.168 }, offsetM = { -0.5669, 0.8339, -1.788 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Loom = { mesh = "SK_kamri07_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.3274, 0.1247, 0.0942 }, offsetM = { -0.0019, 0.8765, -1.2608 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_kamri07_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.0735, 0.1089, 0.0827 }, offsetM = { -0.5924, 0.7901, -1.9043 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Manifold = { mesh = "SK_kamri07_E_Manifold", slot = "inner", option = "engine", sizeM = { 0.5, 0.1478, 0.2239 }, offsetM = { 0.0481, 0.7538, -1.7982 }, color = Color3.fromRGB(30, 31, 34), material = Enum.Material.SmoothPlastic },
	E_OilCap = { mesh = "SK_kamri07_E_OilCap", slot = "inner", option = "engine", sizeM = { 0.06, 0.028, 0.0585 }, offsetM = { 0.2531, 0.8819, -1.545 }, color = Color3.fromRGB(222, 190, 40), material = Enum.Material.SmoothPlastic },
	E_Pad = { mesh = "SK_kamri07_E_Pad", slot = "inner", option = "firewall", sizeM = { 0.9649, 0.24, 0.022 }, offsetM = { 0.0581, 0.8013, -1.194 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_kamri07_E_Paint", slot = "inner", option = "engine", sizeM = { 1.445, 0.438, 0.6575 }, offsetM = { -0.0019, 0.6539, -1.5087 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_kamri07_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.048, 0.8389, -1.3008 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_kamri07_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0429, 0.018, 0.044 }, offsetM = { 0.5981, 0.7999, -1.8 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_kamri07_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.0061, 0.0739, 0.0433 }, offsetM = { -0.0219, 0.8254, -1.7485 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_kamri07_E_Red", slot = "inner", option = "engine", sizeM = { 0.2143, 0.1047, 0.1773 }, offsetM = { -0.4827, 0.8016, -1.7822 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_kamri07_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.26, 0.2251, 0.4311 }, offsetM = { -0.0019, 0.7704, -1.5706 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Steel = { mesh = "SK_kamri07_E_Steel", slot = "inner", option = "engine", sizeM = { 1.2191, 0.225, 0.601 }, offsetM = { -0.0019, 0.7804, -1.6745 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_kamri07_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.4815, 0.6821, 0.314 }, offsetM = { -0.0019, 0.6303, -1.093 }, paint = true, material = Enum.Material.SmoothPlastic },
	Emblem_Front = { mesh = "SK_kamri07_Emblem_Front", slot = "base", option = "on", sizeM = { 0.157, 0.1033, 0.0591 }, offsetM = { -0.0019, 0.7225, -2.3019 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	F_Beam = { mesh = "SK_kamri07_F_Beam", slot = "inner", option = "front", sizeM = { 1.2825, 0.116, 0.2553 }, offsetM = { -0.0019, 0.4749, -2.1093 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_kamri07_F_Black", slot = "inner", option = "front", sizeM = { 1.7475, 0.516, 0.3862 }, offsetM = { -0.0019, 0.4999, -1.9319 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_kamri07_F_Bolts", slot = "inner", option = "front", sizeM = { 1.0806, 0.1406, 0.2497 }, offsetM = { -0.0019, 0.4749, -2.1025 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_kamri07_F_Bottle", slot = "inner", option = "front", sizeM = { 0.1468, 0.29, 0.1764 }, offsetM = { 0.6981, 0.4149, -1.9502 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_kamri07_F_Cable", slot = "inner", option = "front", sizeM = { 0.5548, 0.0426, 0.1695 }, offsetM = { 0.3039, 0.7273, -2.0316 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_kamri07_F_Clip", slot = "inner", option = "front", sizeM = { 1.7228, 0.1854, 0.2906 }, offsetM = { -0.0019, 0.6702, -1.9217 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_kamri07_F_Core", slot = "inner", option = "front", sizeM = { 0.7557, 0.392, 0.031 }, offsetM = { 0.0136, 0.4749, -2.0575 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_kamri07_F_CoreBack", slot = "inner", option = "front", sizeM = { 0.66, 0.37, 0.004 }, offsetM = { -0.0019, 0.4749, -2.048 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_kamri07_F_Foam", slot = "inner", option = "front", sizeM = { 1.1644, 0.09, 0.1813 }, offsetM = { -0.0019, 0.4759, -2.1919 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_kamri07_F_Horn", slot = "inner", option = "front", sizeM = { 1.2686, 0.119, 0.0697 }, offsetM = { -0.0019, 0.4099, -2.0424 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_kamri07_F_Hose", slot = "inner", option = "front", sizeM = { 1.4459, 0.4619, 0.1167 }, offsetM = { 0.0149, 0.4924, -1.9975 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_kamri07_F_Loom", slot = "inner", option = "front", sizeM = { 1.3265, 0.3345, 0.1761 }, offsetM = { -0.0019, 0.526, -2.0576 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_kamri07_F_Pipe", slot = "inner", option = "front", sizeM = { 0.1228, 0.4309, 0.0843 }, offsetM = { 0.3746, 0.5249, -2.0347 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_kamri07_F_PlugB", slot = "inner", option = "front", sizeM = { 0.034, 0.05, 0.034 }, offsetM = { 0.7331, 0.2849, -1.985 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_kamri07_F_PlugO", slot = "inner", option = "front", sizeM = { 1.306, 0.2552, 0.055 }, offsetM = { -0.0019, 0.4555, -2.0465 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_kamri07_F_PlugY", slot = "inner", option = "front", sizeM = { 1.188, 0.1962, 0.157 }, offsetM = { -0.0019, 0.487, -2.0775 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_kamri07_F_Primer", slot = "inner", option = "front", sizeM = { 1.62, 0.0297, 0.2494 }, offsetM = { -0.0019, 0.5849, -1.9 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_kamri07_F_Rail", slot = "inner", option = "front", sizeM = { 1.09, 0.16, 0.32 }, offsetM = { -0.0019, 0.4749, -1.83 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_kamri07_F_Steel", slot = "inner", option = "front", sizeM = { 1.1751, 0.41, 0.2071 }, offsetM = { -0.0019, 0.5699, -2.1166 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_kamri07_F_Tray", slot = "inner", option = "front", sizeM = { 1.31, 0.0228, 0.635 }, offsetM = { -0.0019, 0.2205, -1.9375 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_kamri07_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.5723, 0.2384, 1.1231 }, offsetM = { -0.0018, 0.891, -1.6499 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_kamri07_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.573, 0.2386, 1.0723 }, offsetM = { -0.0017, 0.8914, -1.6305 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_kamri07_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.3236, 0.1147, 0.3606 }, offsetM = { -0.0019, 1.0868, 2.136 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_kamri07_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.3239, 0.1157, 0.361 }, offsetM = { -0.0019, 1.0863, 2.136 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_kamri07_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 1.0596, 0.0897, 1.4615 }, offsetM = { -0.0019, 1.4415, 0.4601 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_kamri07_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 1.061, 0.0847, 1.4311 }, offsetM = { -0.0019, 1.4464, 0.4447 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_kamri07_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.2773, 0.1701, 0.8185 }, offsetM = { -0.012, 0.8913, -1.7129 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	Foam_B_L = { mesh = "SK_kamri07_Foam_B_L", slot = "misc_rear", option = "on", sizeM = { 0.2504, 0.17, 0.2733 }, offsetM = { -0.7039, 0.5699, 2.3014 }, color = Color3.fromRGB(122, 176, 212), material = Enum.Material.SmoothPlastic },
	Foam_B_R = { mesh = "SK_kamri07_Foam_B_R", slot = "misc_rear", option = "on", sizeM = { 0.2506, 0.17, 0.2732 }, offsetM = { 0.7003, 0.5699, 2.3016 }, color = Color3.fromRGB(122, 176, 212), material = Enum.Material.SmoothPlastic },
	Foam_BT_L = { mesh = "SK_kamri07_Foam_BT_L", slot = "misc_rear", option = "on", sizeM = { 0.2283, 0.27, 0.2377 }, offsetM = { -0.7125, 0.5699, 2.3145 }, color = Color3.fromRGB(236, 236, 230), material = Enum.Material.SmoothPlastic },
	Foam_BT_R = { mesh = "SK_kamri07_Foam_BT_R", slot = "misc_rear", option = "on", sizeM = { 0.2284, 0.27, 0.2376 }, offsetM = { 0.7088, 0.5699, 2.3146 }, color = Color3.fromRGB(236, 236, 230), material = Enum.Material.SmoothPlastic },
	Foam_F_L = { mesh = "SK_kamri07_Foam_F_L", slot = "misc_front", option = "on", sizeM = { 0.2826, 0.17, 0.2465 }, offsetM = { -0.7219, 0.5099, -2.0962 }, color = Color3.fromRGB(122, 176, 212), material = Enum.Material.SmoothPlastic },
	Foam_F_R = { mesh = "SK_kamri07_Foam_F_R", slot = "misc_front", option = "on", sizeM = { 0.2821, 0.17, 0.2466 }, offsetM = { 0.7181, 0.5099, -2.0959 }, color = Color3.fromRGB(122, 176, 212), material = Enum.Material.SmoothPlastic },
	Foam_FT_L = { mesh = "SK_kamri07_Foam_FT_L", slot = "misc_front", option = "on", sizeM = { 0.262, 0.27, 0.2211 }, offsetM = { -0.721, 0.5099, -2.0979 }, color = Color3.fromRGB(236, 236, 230), material = Enum.Material.SmoothPlastic },
	Foam_FT_R = { mesh = "SK_kamri07_Foam_FT_R", slot = "misc_front", option = "on", sizeM = { 0.2618, 0.27, 0.221 }, offsetM = { 0.7171, 0.5099, -2.0977 }, color = Color3.fromRGB(236, 236, 230), material = Enum.Material.SmoothPlastic },
	G_Frame = { mesh = "SK_kamri07_G_Frame", slot = "grille", option = "black mesh", sizeM = { 0.904, 0.2524, 0.2085 }, offsetM = { -0.0019, 0.6538, -2.2127 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	G_Mesh = { mesh = "SK_kamri07_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.874, 0.221, 0.1781 }, offsetM = { -0.0019, 0.6537, -2.226 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { -0.0019, 0.4499, -2.3521 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { -0.0019, 0.7899, 2.4037 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Black = { mesh = "SK_kamri07_M_Black", slot = "misc_engine", option = "on", sizeM = { 0.0875, 0.0006, 0.057 }, offsetM = { -0.4279, 0.9005, -1.6015 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Foam = { mesh = "SK_kamri07_M_Foam", slot = "misc_engine", option = "on", sizeM = { 0.3, 0.034, 0.15 }, offsetM = { 0.0481, 0.8929, -1.645 }, color = Color3.fromRGB(122, 176, 212), material = Enum.Material.SmoothPlastic },
	M_Loom = { mesh = "SK_kamri07_M_Loom", slot = "misc_engine", option = "on", sizeM = { 0.178, 0.1042, 0.1241 }, offsetM = { -0.2893, 0.8502, -1.6802 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	M_Paper = { mesh = "SK_kamri07_M_Paper", slot = "misc_engine", option = "on", sizeM = { 0.1252, 0.0015, 0.0919 }, offsetM = { -0.4319, 0.8994, -1.6 }, color = Color3.fromRGB(240, 236, 222), material = Enum.Material.SmoothPlastic },
	M_Red = { mesh = "SK_kamri07_M_Red", slot = "misc_engine", option = "on", sizeM = { 0.0571, 0.026, 0.058 }, offsetM = { 0.4581, 0.8719, -1.68 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	M_Tape2 = { mesh = "SK_kamri07_M_Tape2", slot = "misc_engine", option = "on", sizeM = { 0.19, 0.0455, 0.158 }, offsetM = { 0.0481, 0.8896, -1.645 }, color = Color3.fromRGB(236, 236, 230), material = Enum.Material.SmoothPlastic },
	M_Yellow = { mesh = "SK_kamri07_M_Yellow", slot = "misc_engine", option = "on", sizeM = { 0.0473, 0.03, 0.048 }, offsetM = { 0.2531, 0.8919, -1.545 }, color = Color3.fromRGB(222, 180, 40), material = Enum.Material.SmoothPlastic },
	N_Black_L = { mesh = "SK_kamri07_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.1652, 0.6103, 0.8262 }, offsetM = { -0.7955, 0.6058, -1.3874 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_kamri07_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.1652, 0.6103, 0.8262 }, offsetM = { 0.7917, 0.6058, -1.3874 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_kamri07_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.1176, 0.2377, 0.9318 }, offsetM = { -0.7719, 0.7313, -1.4683 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_kamri07_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.1176, 0.2377, 0.9318 }, offsetM = { 0.7681, 0.7313, -1.4683 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_kamri07_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.17, 0.705, 0.915 }, offsetM = { -0.7573, 0.5774, -1.4025 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_kamri07_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.17, 0.705, 0.915 }, offsetM = { 0.7535, 0.5774, -1.4025 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_kamri07_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.022, 0.022, 0.03 }, offsetM = { -0.8073, 0.7649, -1.41 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_kamri07_N_PlugO_R", slot = "inner", option = "fenders", sizeM = { 0.022, 0.022, 0.03 }, offsetM = { 0.8035, 0.7649, -1.41 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_kamri07_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1513, 0.5467, 0.8481 }, offsetM = { -0.7596, 0.6707, -1.3935 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_kamri07_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1513, 0.5467, 0.8481 }, offsetM = { 0.7558, 0.6707, -1.3935 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	P107_CutB = { mesh = "SK_kamri07_P107_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0006, 0.581, 0.2355 }, offsetM = { -0.0019, 0.5096, -2.2282 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	P107_CutB_Edge = { mesh = "SK_kamri07_P107_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 1.005, 0.5598, 0.1426 }, offsetM = { -0.0019, 0.4982, -2.1812 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	P107_CutL = { mesh = "SK_kamri07_P107_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4054, 0.6007, 0.7665 }, offsetM = { 0.2005, 0.4997, -1.9627 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	P107_CutL_Edge = { mesh = "SK_kamri07_P107_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0481, 0.5598, 0.1409 }, offsetM = { -0.4804, 0.4982, -2.182 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	P107_CutR = { mesh = "SK_kamri07_P107_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4056, 0.6007, 0.7665 }, offsetM = { -0.2044, 0.4997, -1.9627 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	P107_CutR_Edge = { mesh = "SK_kamri07_P107_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0478, 0.5595, 0.1425 }, offsetM = { 0.4767, 0.4981, -2.1811 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	P40_CutB = { mesh = "SK_kamri07_P40_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1718, 0.4857, 0.2129 }, offsetM = { -0.0019, 0.5713, 2.3747 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	P40_CutB_Edge = { mesh = "SK_kamri07_P40_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1763, 0.4424, 0.1064 }, offsetM = { -0.0019, 0.5929, 2.3651 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	P40_CutL = { mesh = "SK_kamri07_P40_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.489, 0.5801, 0.8868 }, offsetM = { 0.1567, 0.5514, 2.0378 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	P40_CutL_Edge = { mesh = "SK_kamri07_P40_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.0594, 0.4422, 0.1063 }, offsetM = { -0.5604, 0.593, 2.3651 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	P40_CutR = { mesh = "SK_kamri07_P40_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.4888, 0.5801, 0.8868 }, offsetM = { -0.1604, 0.5514, 2.0378 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	P40_CutR_Edge = { mesh = "SK_kamri07_P40_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0594, 0.4424, 0.1063 }, offsetM = { 0.5566, 0.5929, 2.3651 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	P58_CutB = { mesh = "SK_kamri07_P58_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 0.7787, 0.5047, 0.1829 }, offsetM = { -0.0079, 0.5073, -2.2245 }, color = Color3.fromRGB(25, 25, 25), material = Enum.Material.SmoothPlastic, store = true },
	P58_CutL = { mesh = "SK_kamri07_P58_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.1532, 0.5047, 0.2755 }, offsetM = { 0.1793, 0.5073, -2.1781 }, color = Color3.fromRGB(25, 25, 25), material = Enum.Material.SmoothPlastic, store = true },
	P58_CutR = { mesh = "SK_kamri07_P58_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.1413, 0.5047, 0.2906 }, offsetM = { -0.1893, 0.5073, -2.1706 }, color = Color3.fromRGB(25, 25, 25), material = Enum.Material.SmoothPlastic, store = true },
	R_Beam = { mesh = "SK_kamri07_R_Beam", slot = "inner", option = "rear", sizeM = { 1.2154, 0.1163, 0.1765 }, offsetM = { -0.0019, 0.5575, 2.2928 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_kamri07_R_Black", slot = "inner", option = "rear", sizeM = { 1.7119, 0.2037, 0.3531 }, offsetM = { -0.0019, 0.6082, 1.935 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_kamri07_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.1206, 0.1167, 0.008 }, offsetM = { -0.0019, 0.5576, 2.2375 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_R_Clip", slot = "inner", option = "rear", sizeM = { 1.645, 0.0105, 0.018 }, offsetM = { -0.0019, 0.6929, 1.9868 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_kamri07_R_Foam", slot = "inner", option = "rear", sizeM = { 1.1145, 0.0447, 0.1121 }, offsetM = { -0.0019, 0.5781, 2.35 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Foil = { mesh = "SK_kamri07_R_Foil", slot = "inner", option = "rear", sizeM = { 1.37, 0.0324, 0.48 }, offsetM = { -0.0019, 0.4233, 2 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_Hole = { mesh = "SK_kamri07_R_Hole", slot = "inner", option = "rear", sizeM = { 0.866, 0.0232, 0.0516 }, offsetM = { -0.0019, 0.5576, 2.3447 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_kamri07_R_Loom", slot = "inner", option = "rear", sizeM = { 1.3293, 0.2784, 0.1842 }, offsetM = { -0.0019, 0.6144, 2.2468 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_kamri07_R_Panel", slot = "inner", option = "rear", sizeM = { 1.704, 0.3924, 0.553 }, offsetM = { -0.0019, 0.5997, 2.0115 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_kamri07_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.233, 0.0271, 0.022 }, offsetM = { -0.0019, 0.6959, 2.195 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_kamri07_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.024, 0.0268, 0.02 }, offsetM = { 0.0981, 0.4682, 2.337 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_kamri07_R_Rubber", slot = "inner", option = "rear", sizeM = { 0.916, 0.3016, 0.4146 }, offsetM = { -0.0019, 0.5229, 2.0223 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Seam = { mesh = "SK_kamri07_R_Seam", slot = "inner", option = "rear", sizeM = { 1.291, 0.15, 0.3469 }, offsetM = { 0.0006, 0.3469, 1.9525 }, color = Color3.fromRGB(120, 118, 112), material = Enum.Material.Metal },
	R_Sil = { mesh = "SK_kamri07_R_Sil", slot = "inner", option = "rear", sizeM = { 1.285, 0.1614, 1.424 }, offsetM = { 0.0006, 0.3387, 1.5957 }, color = Color3.fromRGB(150, 150, 148), material = Enum.Material.Metal },
	R_Steel = { mesh = "SK_kamri07_R_Steel", slot = "inner", option = "rear", sizeM = { 0.946, 0.0698, 0.5095 }, offsetM = { -0.0019, 0.4154, 2.0797 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_kamri07_R_Tub", slot = "inner", option = "rear", sizeM = { 0.72, 0.1403, 0.72 }, offsetM = { -0.0019, 0.3623, 1.93 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_kamri07_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.3155, 0.185, 3.01 }, offsetM = { -0.0019, 0.3124, -0.0111 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_kamri07_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.2263, 0.04, 0.3373 }, offsetM = { -0.0019, 0.2899, -1.3036 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Boot = { mesh = "SK_kamri07_S_Boot", slot = "inner", option = "underbody", sizeM = { 1.2413, 0.084, 0.084 }, offsetM = { -0.0019, 0.3309, -1.389 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	S_Damper = { mesh = "SK_kamri07_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.2031, 0.3499, 2.8935 }, offsetM = { -0.0019, 0.53, 0.007 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { mesh = "SK_kamri07_S_Rod", slot = "inner", option = "underbody", sizeM = { 1.1198, 0.1814, 2.8031 }, offsetM = { -0.0019, 0.6148, 0.0089 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Shaft = { mesh = "SK_kamri07_S_Shaft", slot = "inner", option = "underbody", sizeM = { 1.2691, 0.0297, 0.0385 }, offsetM = { -0.0019, 0.3324, -1.3938 }, color = Color3.fromRGB(96, 92, 86), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_kamri07_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.1688, 0.2252, 2.887 }, offsetM = { 0.0001, 0.5842, 0.0079 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	U_Clip = { mesh = "SK_kamri07_U_Clip", slot = "inner", option = "underbody", sizeM = { 1.64, 0.328, 3.4963 }, offsetM = { -0.0019, 0.5869, 0.0213 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	U_Liner_F = { mesh = "SK_kamri07_U_Liner_F", slot = "inner", option = "underbody", sizeM = { 1.7668, 0.5285, 0.6989 }, offsetM = { -0.0019, 0.4878, -1.382 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Liner_R = { mesh = "SK_kamri07_U_Liner_R", slot = "inner", option = "underbody", sizeM = { 1.7668, 0.5241, 2.9909 }, offsetM = { -0.0019, 0.4897, 0.2948 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Pan = { mesh = "SK_kamri07_U_Pan", slot = "inner", option = "underbody", sizeM = { 1.6555, 0.1545, 3.9 }, offsetM = { -0.0019, 0.2777, 0.29 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Pipe = { mesh = "SK_kamri07_U_Pipe", slot = "inner", option = "underbody", sizeM = { 0.1723, 0.11, 1.8372 }, offsetM = { 0.0292, 0.1799, -0.2822 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	U_Rail = { mesh = "SK_kamri07_U_Rail", slot = "inner", option = "underbody", sizeM = { 1.4742, 0.1579, 3.5034 }, offsetM = { -0.0019, 0.2375, 0.151 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Tank = { mesh = "SK_kamri07_U_Tank", slot = "inner", option = "underbody", sizeM = { 0.9177, 0.07, 0.42 }, offsetM = { -0.0019, 0.2049, 0.82 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	V_Bolts = { mesh = "SK_V_Bolts", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0139, 0.1119, 0.1191 }, offsetM = { -0.0616, -0.0051, 0 }, color = Color3.fromRGB(60, 62, 65), material = Enum.Material.Metal },
	V_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0597, 0.2946, 0.3065 }, offsetM = { 0.0081, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	V_Rim = { mesh = "SK_V_Rim", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.1861, 0.5055, 0.5055 }, offsetM = { -0.0093, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	V_Tyre = { mesh = "SK_V_Tyre", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.2198, 0.6598, 0.6598 }, offsetM = { -0.0136, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Disc_Alloy7 = { mesh = "SK_D_Disc", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.0597, 0.2946, 0.3065 }, offsetM = { -0.0487, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi18 = { mesh = "SK_D_Disc", slot = "wheels", option = "multi-spoke", sizeM = { 0.0597, 0.2946, 0.3065 }, offsetM = { -0.0469, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi19 = { mesh = "SK_D_Disc", slot = "wheels", option = "twin-spoke", sizeM = { 0.0597, 0.2946, 0.3065 }, offsetM = { -0.0475, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { mesh = "SK_W_Rim_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.1851, 0.414, 0.414 }, offsetM = { -0.0118, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	W_Rim_Multi18 = { mesh = "SK_W_Rim_Multi18", slot = "wheels", option = "multi-spoke", sizeM = { 0.1891, 0.4638, 0.4638 }, offsetM = { -0.012, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Rim_Multi19 = { mesh = "SK_W_Rim_Multi19", slot = "wheels", option = "twin-spoke", sizeM = { 0.1891, 0.4896, 0.4896 }, offsetM = { -0.0126, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Tyre_16_Alloy7 = { mesh = "SK_W_Tyre_16_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.2172, 0.6598, 0.6598 }, offsetM = { -0.0148, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_18_Multi18 = { mesh = "SK_D_Tyre", slot = "wheels", option = "multi-spoke", sizeM = { 0.2209, 0.6598, 0.6598 }, offsetM = { -0.013, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_19_Multi19 = { mesh = "SK_V_Tyre", slot = "wheels", option = "twin-spoke", sizeM = { 0.2198, 0.6598, 0.6598 }, offsetM = { -0.0136, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	B_Backing = { mesh = "SK_B_Backing", slot = "wheels", option = "black steel", sizeM = { 0.0237, 0.372, 0.372 }, offsetM = { -0.0378, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.0806, 0.251, 0.1699 }, offsetM = { -0.0585, -0.0626, 0.0178 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0756, 0.3976, 0.3976 }, offsetM = { -0.0152, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	E_Duct = { mesh = "SK_kamri07_E_Duct", slot = "inner", option = "engine", sizeM = { 1.0564, 0.1947, 0.5441 }, offsetM = { -0.0106, 0.7995, -1.7559 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	Foam_Door_L = { mesh = "SK_kamri07_Foam_Door_L", slot = "misc_sides", option = "on", sizeM = { 1.8648, 0.32, 1.224 }, offsetM = { -0.0018, 0.6599, -0.27 }, color = Color3.fromRGB(122, 176, 212), material = Enum.Material.SmoothPlastic },
	Foam_DoorT = { mesh = "SK_kamri07_Foam_DoorT", slot = "misc_sides", option = "on", sizeM = { 1.8692, 0.224, 1.33 }, offsetM = { -0.0018, 0.6599, -0.27 }, color = Color3.fromRGB(236, 236, 230), material = Enum.Material.SmoothPlastic },
	Fender_L = { mesh = "SK_kamri07_Fender_L", slot = "split", option = "P124", sizeM = { 0.3627, 0.8066, 0.9316 }, offsetM = { -0.7305, 0.5816, -1.4318 }, like = "P124", store = true },
	P124_Rest = { mesh = "SK_kamri07_P124_Rest", slot = "split", option = "P124", sizeM = { 0.3811, 1.2736, 3.3833 }, offsetM = { -0.7193, 0.8151, 0.5841 }, like = "P124", store = true },
	Fender_R = { mesh = "SK_kamri07_Fender_R", slot = "split", option = "P127", sizeM = { 0.3627, 0.8066, 0.9316 }, offsetM = { 0.727, 0.5816, -1.4318 }, like = "P127", store = true },
	P127_Rest = { mesh = "SK_kamri07_P127_Rest", slot = "split", option = "P127", sizeM = { 0.3811, 1.2736, 3.3833 }, offsetM = { 0.7157, 0.8151, 0.5841 }, like = "P127", store = true },
	GrilleSlats = { mesh = "SK_kamri07_GrilleSlats", slot = "split", option = "P193", sizeM = { 0.9317, 0.2541, 0.2179 }, offsetM = { -0.002, 0.6546, -2.2094 }, like = "P193", store = true },
	P193_Rest = { mesh = "SK_kamri07_P193_Rest", slot = "split", option = "P193", sizeM = { 0.5854, 0.0991, 0.0025 }, offsetM = { -0.0018, 0.322, -2.2094 }, like = "P193", store = true },
	LampProjector_L = { mesh = "K07_LampProjector_L", slot = "base", option = "on", sizeM = { 0.0524, 0.0524, 0.013 }, offsetM = { -0.656, 0.7015, -1.9955 }, color = Color3.fromRGB(38, 42, 48), material = Enum.Material.Glass },
	Write_Door_Easy_L = { mesh = "K07_Write_Door_Easy_L", slot = "write_door", option = "easy", sizeM = { 0.0167, 0.2125, 0.426 }, offsetM = { -0.8988, 0.6391, 0.7812 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	LampProjector_R = { mesh = "K07_LampProjector_R", slot = "base", option = "on", sizeM = { 0.0524, 0.0524, 0.013 }, offsetM = { 0.656, 0.7015, -1.9955 }, color = Color3.fromRGB(38, 42, 48), material = Enum.Material.Glass },
	Write_Door_Sunset_R = { mesh = "K07_Write_Door_Sunset_R", slot = "write_door", option = "sunset", sizeM = { 0.018, 0.2357, 0.372 }, offsetM = { 0.898, 0.6528, 0.7803 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Qutb_R = { mesh = "K07_Write_Door_Qutb_R", slot = "write_door", option = "qutb", sizeM = { 0.0179, 0.2334, 0.3016 }, offsetM = { 0.8976, 0.656, 0.7831 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Qutb_L = { mesh = "K07_Write_Door_Qutb_L", slot = "write_door", option = "qutb", sizeM = { 0.0153, 0.2337, 0.302 }, offsetM = { -0.8979, 0.6558, 0.777 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Clutter_Beads = { mesh = "K07_Clutter_Beads", slot = "mirror_hanger", option = "beads", sizeM = { 0.0653, 0.1374, 0.0171 }, offsetM = { -0.0003, 1.2537, -0.3835 }, color = Color3.fromRGB(92, 52, 30), material = Enum.Material.SmoothPlastic },
	RoofCover = { mesh = "K07_RoofCover", slot = "base", option = "on", sizeM = { 1.0264, 0.0659, 0.5834 }, offsetM = { 0.0001, 1.4525, 0.0776 }, paint = true, material = Enum.Material.SmoothPlastic },
	X_TwinInner = { mesh = "K07_X_TwinInner", slot = "exhaust", option = "twin tips", sizeM = { 1.2885, 0.0735, 0.1143 }, offsetM = { 0.0001, 0.3178, 2.2547 }, color = Color3.fromRGB(18, 18, 18), material = Enum.Material.SmoothPlastic },
	Write_Screen_Year = { mesh = "K07_Write_Screen_Year", slot = "write_screen", option = "year", sizeM = { 0.4006, 0.1023, 0.2414 }, offsetM = { -0.2989, 1.2277, -0.7043 }, color = Color3.fromRGB(244, 244, 238), material = Enum.Material.SmoothPlastic },
	LampSeal_L = { mesh = "K07_LampSeal_L", slot = "base", option = "on", sizeM = { 0.3881, 0.2043, 0.4798 }, offsetM = { -0.6518, 0.6997, -1.9527 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	Sticker_TieDown = { mesh = "K07_Sticker_TieDown", slot = "stickers", option = "on", sizeM = { 0.255, 0.0599, 0.1022 }, offsetM = { -0.3404, 1.264, 1.604 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Write_Door_Sunset_L = { mesh = "K07_Write_Door_Sunset_L", slot = "write_door", option = "sunset", sizeM = { 0.016, 0.2364, 0.3721 }, offsetM = { -0.8984, 0.6525, 0.7797 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Fog_Ring_Y_L = { mesh = "K07_Fog_Ring_Y_L", slot = "fog_lamps", option = "yellow", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { -0.6543, 0.318, -2.0956 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	Fog_Ring_W_L = { mesh = "K07_Fog_Ring_W_L", slot = "fog_lamps", option = "clear", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { -0.6543, 0.318, -2.0956 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	LampReflector_R = { mesh = "K07_LampReflector_R", slot = "base", option = "on", sizeM = { 0.1933, 0.1088, 0.1444 }, offsetM = { 0.7118, 0.715, -1.9472 }, color = Color3.fromRGB(214, 217, 221), material = Enum.Material.Metal },
	Fog_Ring_W_R = { mesh = "K07_Fog_Ring_W_R", slot = "fog_lamps", option = "clear", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { 0.6543, 0.318, -2.0948 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	H_Cover = { mesh = "K07_H_Cover", slot = "wheels", option = "steel with covers", sizeM = { 0.0433, 0.44, 0.44 }, offsetM = { -0.0927, -0.0001, 0.0001 }, color = Color3.fromRGB(185, 186, 186), material = Enum.Material.Metal },
	LampSeal_R = { mesh = "K07_LampSeal_R", slot = "base", option = "on", sizeM = { 0.3881, 0.2043, 0.4798 }, offsetM = { 0.6518, 0.6997, -1.9527 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	X_Twin = { mesh = "K07_X_Twin", slot = "exhaust", option = "twin tips", sizeM = { 1.3025, 0.0886, 0.226 }, offsetM = { 0.0001, 0.3167, 2.233 }, color = Color3.fromRGB(196, 198, 202), material = Enum.Material.Metal },
	LampTurnBulb_R = { mesh = "K07_LampTurnBulb_R", slot = "base", option = "on", sizeM = { 0.017, 0.0167, 0.0205 }, offsetM = { 0.56, 0.69, -1.9936 }, color = Color3.fromRGB(226, 150, 60), material = Enum.Material.Glass },
	LampTurnBulb_L = { mesh = "K07_LampTurnBulb_L", slot = "base", option = "on", sizeM = { 0.017, 0.0167, 0.0205 }, offsetM = { -0.56, 0.69, -1.9936 }, color = Color3.fromRGB(226, 150, 60), material = Enum.Material.Glass },
	Seat_Nylon = { mesh = "K07_Seat_Nylon", slot = "seat_nylon", option = "clear", sizeM = { 1.4608, 0.8943, 2.06 }, offsetM = { 0.0014, 0.7996, 0.1914 }, color = Color3.fromRGB(236, 238, 240), material = Enum.Material.Glass, transparency = 0.78 },
	LampReflector_L = { mesh = "K07_LampReflector_L", slot = "base", option = "on", sizeM = { 0.1933, 0.1088, 0.1444 }, offsetM = { -0.7118, 0.715, -1.9472 }, color = Color3.fromRGB(214, 217, 221), material = Enum.Material.Metal },
	Write_Screen_Road = { mesh = "K07_Write_Screen_Road", slot = "write_screen", option = "road", sizeM = { 0.5504, 0.1126, 0.2373 }, offsetM = { -0.3008, 1.2231, -0.7244 }, color = Color3.fromRGB(244, 244, 238), material = Enum.Material.SmoothPlastic },
	Fog_Lens_Y_L = { mesh = "K07_Fog_Lens_Y_L", slot = "fog_lamps", option = "yellow", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { -0.6546, 0.318, -2.0975 }, color = Color3.fromRGB(250, 196, 40), material = Enum.Material.Neon },
	Write_Door_Yard_R = { mesh = "K07_Write_Door_Yard_R", slot = "write_door", option = "yard", sizeM = { 0.0169, 0.2327, 0.1984 }, offsetM = { 0.8965, 0.6618, 0.7797 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Clutter_Tassel = { mesh = "K07_Clutter_Tassel", slot = "mirror_hanger", option = "beads", sizeM = { 0.0213, 0.2162, 0.0217 }, offsetM = { -0.0003, 1.2281, -0.3835 }, color = Color3.fromRGB(170, 30, 34), material = Enum.Material.Fabric },
	Clutter_Falcon = { mesh = "K07_Clutter_Falcon", slot = "mirror_hanger", option = "beads", sizeM = { 0.06, 0.101, 0.0591 }, offsetM = { 0.04, 1.0695, -0.7325 }, color = Color3.fromRGB(206, 208, 212), material = Enum.Material.Metal },
	X_Side = { mesh = "K07_X_Side", slot = "exhaust", option = "open side pipe", sizeM = { 0.597, 0.086, 0.3588 }, offsetM = { -0.592, 0.17, 0.694 }, color = Color3.fromRGB(120, 112, 104), material = Enum.Material.Metal },
	X_Inner = { mesh = "K07_X_Inner", slot = "exhaust", option = "big round tips", sizeM = { 1.2385, 0.1128, 0.1369 }, offsetM = { 0.0001, 0.3171, 2.2647 }, color = Color3.fromRGB(18, 18, 18), material = Enum.Material.SmoothPlastic },
	X_Big = { mesh = "K07_X_Big", slot = "exhaust", option = "big round tips", sizeM = { 1.2545, 0.1293, 0.2362 }, offsetM = { 0.0001, 0.3156, 2.2453 }, color = Color3.fromRGB(176, 170, 186), material = Enum.Material.Metal },
	Fog_Lens_W_L = { mesh = "K07_Fog_Lens_W_L", slot = "fog_lamps", option = "clear", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { -0.6546, 0.318, -2.0975 }, color = Color3.fromRGB(236, 240, 244), material = Enum.Material.Neon },
	Fog_Ring_Y_R = { mesh = "K07_Fog_Ring_Y_R", slot = "fog_lamps", option = "yellow", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { 0.6543, 0.318, -2.0948 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	Write_Boot_Yard = { mesh = "K07_Write_Boot_Yard", slot = "write_boot", option = "yard", sizeM = { 0.1696, 0.0209, 0.1975 }, offsetM = { -0.2171, 1.1267, 2.0993 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Fog_Lens_W_R = { mesh = "K07_Fog_Lens_W_R", slot = "fog_lamps", option = "clear", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { 0.6546, 0.318, -2.0966 }, color = Color3.fromRGB(236, 240, 244), material = Enum.Material.Neon },
	Sticker_Barcode = { mesh = "K07_Sticker_Barcode", slot = "stickers", option = "on", sizeM = { 0.0325, 0.0709, 0.1219 }, offsetM = { -0.7604, 1.1017, 1.0902 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Check = { mesh = "K07_Sticker_Check", slot = "stickers", option = "on", sizeM = { 0.0951, 0.0435, 0.0854 }, offsetM = { 0.5208, 1.2423, -0.6169 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Card = { mesh = "K07_Sticker_Card", slot = "stickers", option = "on", sizeM = { 0.2263, 0.0854, 0.103 }, offsetM = { -0.4006, 1.0879, -0.954 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Oil = { mesh = "K07_Sticker_Oil", slot = "stickers", option = "on", sizeM = { 0.2237, 0.0494, 0.074 }, offsetM = { 0.3604, 1.2556, 1.6223 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Delivery = { mesh = "K07_Sticker_Delivery", slot = "stickers", option = "on", sizeM = { 0.1234, 0.2658, 0.21 }, offsetM = { -0.7358, 1.1769, 0.6201 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Write_Door_Yard_L = { mesh = "K07_Write_Door_Yard_L", slot = "write_door", option = "yard", sizeM = { 0.0165, 0.233, 0.1983 }, offsetM = { -0.8971, 0.6616, 0.7804 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Easy_R = { mesh = "K07_Write_Door_Easy_R", slot = "write_door", option = "easy", sizeM = { 0.0188, 0.2125, 0.4258 }, offsetM = { 0.8983, 0.6398, 0.7786 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Screen_Yard = { mesh = "K07_Write_Screen_Yard", slot = "write_screen", option = "yard", sizeM = { 0.2115, 0.1047, 0.2229 }, offsetM = { -0.3042, 1.2405, -0.6819 }, color = Color3.fromRGB(244, 244, 238), material = Enum.Material.SmoothPlastic },
	Sun_Strip = { mesh = "K07_Sun_Strip", slot = "sun_strip", option = "dark", sizeM = { 1.2412, 0.1431, 0.257 }, offsetM = { 0, 1.3126, -0.4469 }, color = Color3.fromRGB(8, 9, 11), material = Enum.Material.Glass, transparency = 0.12 },
	H_SteelBehindCover = { mesh = "K07_H_SteelBehindCover", slot = "wheels", option = "steel with covers", sizeM = { 0.1517, 0.3772, 0.3757 }, offsetM = { -0.0102, -0.0011, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	Fog_Lens_Y_R = { mesh = "K07_Fog_Lens_Y_R", slot = "fog_lamps", option = "yellow", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { 0.6546, 0.318, -2.0966 }, color = Color3.fromRGB(250, 196, 40), material = Enum.Material.Neon },
} :: { [string]: Piece }

return kit
