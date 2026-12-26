--!strict
-- The Kamri '07's kit, data only: every part that can be swapped on it, where
-- it goes and what it replaces. Generated from the Blender kit; read by
-- Shared.CarMods (the rules) and client CarKit (the drawing). The order of
-- the slots and of their options is saved data: add new ones at the end.
--
-- Sizes and places are car metres, as body.pieces in CarCatalog (x right,
-- y up, -z nose); wheel pieces are wheel space, a LEFT wheel, like
-- wheelPieces. No piece needs a rotation.
--
-- `file`: the import file the piece is in. `store = true` (file 4): an edited
-- copy of a store-car piece whose maker is not known.
local kit = {}

kit.carId = "kamri07"

-- The slots in the order they are shown, each with its options; the first
-- is the car as it is.
kit.slots = {
	{ id = "front_bumper", name = "Front bumper", options = { "stock", "off", "left corner cut", "right corner cut", "both corners cut" } },
	{ id = "rear_bumper", name = "Rear bumper", options = { "stock", "off", "left corner cut", "right corner cut", "both corners cut" } },
	{ id = "fenders", name = "Front fenders", options = { "stock", "left off", "right off", "both off" } },
	{ id = "bonnet", name = "Bonnet", options = { "stock", "off", "hammered" } },
	{ id = "brace", name = "Strut bar", options = { "stock", "bar" } },
	{ id = "grille", name = "Grille", options = { "stock", "black mesh", "removed" } },
	{ id = "bumper_finish", name = "Bumper finish", options = { "stock", "unpainted black" } },
	{ id = "bonnet_finish", name = "Bonnet finish", options = { "stock", "satin black" } },
	{ id = "wheels", name = "Wheels", options = { "stock", "steel with covers", "black steel", "7-spoke alloy 16", "multi-spoke 18", "twin-spoke 19", "deep-dish mesh 18" } },
	{ id = "stance", name = "Stance", options = { "stock", "low", "qutb", "nose down", "tail down" } },
	{ id = "exhaust", name = "Exhaust", options = { "stock", "big round tips", "twin tips", "open side pipe" } },
	{ id = "film_bonnet", name = "Bonnet film", options = { "stock", "fresh", "torn" } },
	{ id = "film_roof", name = "Roof film", options = { "stock", "fresh", "torn" } },
	{ id = "film_boot", name = "Boot film", options = { "stock", "fresh", "torn" } },
	{ id = "film_tape", name = "Transit tape", options = { "stock", "blue tape" } },
	{ id = "stickers", name = "Dealer stickers", options = { "stock", "on" } },
	{ id = "write_screen", name = "Windscreen marker", options = { "stock", "yard", "year", "road" } },
	{ id = "write_door", name = "Door marker", options = { "stock", "yard", "sunset", "easy", "qutb" } },
	{ id = "write_boot", name = "Boot marker", options = { "stock", "yard" } },
	{ id = "dust", name = "Desert dust", options = { "stock", "on" } },
	{ id = "headlight_film", name = "Headlight film", options = { "stock", "yellow" } },
	{ id = "parking_lights", name = "Corner markers", options = { "stock", "orange" } },
	{ id = "fog_lamps", name = "Fog lamps", options = { "stock", "yellow", "clear" } },
	{ id = "tail_lights", name = "Tail lamps", options = { "stock", "smoked" } },
	{ id = "window_tint", name = "Window tint", options = { "stock", "clear", "dark" } },
	{ id = "sun_strip", name = "Sun strip", options = { "stock", "dark" } },
	{ id = "plates", name = "Plates", options = { "stock", "empty holders" } },
	{ id = "seats", name = "Seats", options = { "stock", "white", "beige", "tan", "red" } },
	{ id = "seat_nylon", name = "Nylon seat covers", options = { "stock", "clear" } },
	{ id = "mirror_hanger", name = "Beads and falcon", options = { "stock", "beads" } },
} :: { { id: string, name: string, options: { string } } }

-- Every piece one wheel is made of, per option (some share a tyre).
kit.wheelSets = {
	["7-spoke alloy 16"] = { "W_Rim_Alloy7", "W_Tyre_16_Alloy7", "W_Disc_Alloy7" },
	["multi-spoke 18"] = { "W_Rim_Multi18", "W_Tyre_18_Multi18", "W_Disc_Multi18" },
	["twin-spoke 19"] = { "W_Rim_Multi19", "W_Tyre_19_Multi19", "W_Disc_Multi19" },
	["deep-dish mesh 18"] = { "D_Lip", "D_Barrel", "D_Mesh", "D_Bolts", "D_Cap", "D_Tyre", "D_Disc" },
	["black steel"] = { "B_Backing", "B_BrakeDisc", "B_Nuts", "B_Steel", "B_Tyre", "Steel_Cap" },
	["steel with covers"] = { "H_Cover", "H_SteelBehindCover", "B_Tyre", "B_Backing", "B_BrakeDisc" },
} :: { [string]: { string } }

-- Store pieces an option hides while it is on.
kit.hides = {
	exhaust = {
		["open side pipe"] = { "P31", "P50" },
	},
	front_bumper = {
		["off"] = { "P107", "P190", "P166", "Trim_Badge", "P38", "P58", "P193" },
		["left corner cut"] = { "P107", "P58" },
		["right corner cut"] = { "P107", "P58" },
		["both corners cut"] = { "P107", "P58" },
	},
	rear_bumper = {
		["off"] = { "P40" },
		["left corner cut"] = { "P40" },
		["right corner cut"] = { "P40" },
		["both corners cut"] = { "P40" },
	},
	fenders = {
		["left off"] = { "P124" },
		["right off"] = { "P127" },
	},
	bonnet = {
		["off"] = { "P192" },
		["hammered"] = { "P192" },
	},
	grille = {
		["removed"] = { "P190", "P166", "P38", "Trim_Badge", "P193" },
		["black mesh"] = { "P190", "P166", "P38", "Trim_Badge" },
	},
} :: { [string]: { [string]: { string } } }

-- The plain GL look every kitted car gets: store pieces hidden once the piece
-- that stands in for them is in the game (`with`), and lamps recoloured.
kit.baseHides = {
	{ with = "U_Pan", hide = { "P41" } }, -- the flat floor behind the new underbody
	{ with = "Emblem_Front", hide = { "Trim_Badge" } },
	{ with = "LampReflector_L", hide = { "P200", "P201" } },
	{ with = "RoofCover", hide = { "P60", "P61", "P62", "P63" } }, -- the add-on lips
} :: { { with: string, hide: { string } } }

export type Paint = { color: Color3, transparency: number?, material: Enum.Material? }
kit.baseRecolours = {
	with = "LampReflector_L",
	pieces = {
		P121 = { color = Color3.fromRGB(206, 209, 213), material = Enum.Material.Metal },
		P123 = { color = Color3.fromRGB(206, 209, 213), material = Enum.Material.Metal },
		Indicators_P35 = { color = Color3.fromRGB(214, 214, 210) },
		HeadLamps_P64 = { color = Color3.fromRGB(235, 240, 244), transparency = 0.9 },
	} :: { [string]: Paint },
}

-- Store pieces an option recolours.
kit.recolours = {
	window_tint = {
		["clear"] = { P37 = { color = Color3.fromRGB(205, 218, 216), transparency = 0.9 }, P34 = { color = Color3.fromRGB(205, 218, 216), transparency = 0.9 }, P153 = { color = Color3.fromRGB(205, 218, 216), transparency = 0.9 }, P72 = { color = Color3.fromRGB(205, 218, 216), transparency = 0.9 }, P155 = { color = Color3.fromRGB(205, 218, 216), transparency = 0.9 }, P172 = { color = Color3.fromRGB(205, 218, 216), transparency = 0.9 } },
		["dark"] = { P37 = { color = Color3.fromRGB(8, 9, 11), transparency = 0.22 }, P34 = { color = Color3.fromRGB(8, 9, 11), transparency = 0.22 }, P153 = { color = Color3.fromRGB(8, 9, 11), transparency = 0.22 }, P72 = { color = Color3.fromRGB(8, 9, 11), transparency = 0.22 }, P155 = { color = Color3.fromRGB(8, 9, 11), transparency = 0.22 }, P172 = { color = Color3.fromRGB(8, 9, 11), transparency = 0.22 } },
	},
	seats = {
		["white"] = { P158 = { color = Color3.fromRGB(232, 230, 224) } },
		["beige"] = { P158 = { color = Color3.fromRGB(204, 184, 150) } },
		["tan"] = { P158 = { color = Color3.fromRGB(150, 98, 58) } },
		["red"] = { P158 = { color = Color3.fromRGB(140, 22, 26) } },
	},
	bumper_finish = {
		["unpainted black"] = { P107 = { color = Color3.fromRGB(24, 25, 26) }, P40 = { color = Color3.fromRGB(24, 25, 26) } },
	},
	bonnet_finish = {
		["satin black"] = { P192 = { color = Color3.fromRGB(18, 19, 21) } },
	},
	parking_lights = {
		["orange"] = { Indicators_P35 = { color = Color3.fromRGB(255, 122, 16) } },
	},
	headlight_film = {
		["yellow"] = { HeadLamps_P64 = { color = Color3.fromRGB(248, 206, 40), transparency = 0.58 } },
	},
	tail_lights = {
		["smoked"] = { TailLamps_P128 = { color = Color3.fromRGB(44, 6, 8) }, TailLamps_P189 = { color = Color3.fromRGB(44, 6, 8) }, TailLamps_P197 = { color = Color3.fromRGB(44, 6, 8) }, TailLamps_P204 = { color = Color3.fromRGB(44, 6, 8) }, TailLamps_P68 = { color = Color3.fromRGB(44, 6, 8) }, TailLamps_P82 = { color = Color3.fromRGB(44, 6, 8) } },
	},
} :: { [string]: { [string]: { [string]: Paint } } }

-- The finishes also go on the kit's own painted pieces of that slot.
kit.finishOn = { bumper_finish = { "front_bumper", "rear_bumper" }, bonnet_finish = { "bonnet" } } :: { [string]: { string } }

-- What shows under a panel: a group appears while any of its pairs is on
-- ("*": any option but stock).
kit.under = {
	front = { { "front_bumper", "*" }, { "bonnet", "off" }, { "grille", "removed" } },
	rear = { { "rear_bumper", "*" } },
	engine = { { "bonnet", "off" } },
	fenders_L = { { "fenders", "left off" }, { "fenders", "both off" } },
	fenders_R = { { "fenders", "right off" }, { "fenders", "both off" } },
} :: { [string]: { { string } } }

-- Kit pieces an option hides (they sit on the panel it takes off).
kit.clashes = {
	{ slot = "front_bumper", option = "off", hide = { "Emblem_Front", "Fog_*", "G_*", "Holder_Front", "FrontInserts_NoUpper", "Dust_FrontCorner_*" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "Fog_*_L", "Dust_FrontCorner_L" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "Fog_*_R", "Dust_FrontCorner_R" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "Fog_*", "Dust_FrontCorner_*" } },
	{ slot = "rear_bumper", option = "off", hide = { "Dust_RearCorner_*" } },
	{ slot = "rear_bumper", option = "left corner cut", hide = { "Dust_RearCorner_L" } },
	{ slot = "rear_bumper", option = "right corner cut", hide = { "Dust_RearCorner_R" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "Dust_RearCorner_*" } },
	{ slot = "fenders", option = "left off", hide = { "Dust_Fender_L" } },
	{ slot = "fenders", option = "right off", hide = { "Dust_Fender_R" } },
	{ slot = "fenders", option = "both off", hide = { "Dust_Fender_*" } },
	{ slot = "bonnet", option = "off", hide = { "Film_Bonnet_*", "Film_Tape", "Dust_Bonnet" } },
	{ slot = "bonnet", option = "hammered", hide = { "Film_Bonnet_*", "Film_Tape", "Dust_Bonnet" } },
} :: { { slot: string, option: string, hide: { string } } }

-- An option that only shows with another one on.
kit.needs = { brace = { "bonnet", "off" } } :: { [string]: { string } }

-- A slot that stands back when the garage's own item is fitted there.
kit.standsBack = { exhaust = "exhaust", sun_strip = "decal", window_tint = "tint", tail_lights = "tail" } :: { [string]: string }

-- Number plates that come off: "all", or the name of the one (CarPlates).
kit.platesOff = {
	{ slot = "plates", option = "empty holders", off = "all" },
	{ slot = "front_bumper", option = "off", off = "PlateFront" },
} :: { { slot: string, option: string, off: string } }

-- Looks only: how far the body sits lower over each axle (metres), how far
-- the wheels lean (degrees, negative: top in) and move out. The suspension,
-- tyres and collision never see it.
export type Stance = { frontDropM: number, rearDropM: number, frontTiltDeg: number, rearTiltDeg: number, trackM: number }
kit.stances = {
	["low"] = { frontDropM = 0.032, rearDropM = 0.032, frontTiltDeg = -1.5, rearTiltDeg = -2, trackM = 0 },
	["qutb"] = { frontDropM = 0.043, rearDropM = 0.052, frontTiltDeg = -4, rearTiltDeg = -5, trackM = -0.006 },
	["nose down"] = { frontDropM = 0.043, rearDropM = -0.03, frontTiltDeg = -3, rearTiltDeg = -1, trackM = -0.004 },
	["tail down"] = { frontDropM = -0.015, rearDropM = 0.05, frontTiltDeg = -1, rearTiltDeg = -4, trackM = -0.004 },
} :: { [string]: Stance }

-- Ready-made builds (paint is the garage's own).
kit.builds = {
	{ name = "Corner cut", kit = { front_bumper = "left corner cut", rear_bumper = "left corner cut", wheels = "black steel", stance = "low", write_door = "yard", stickers = "on", film_bonnet = "torn" } },
	{ name = "Fresh delivery", kit = { film_bonnet = "fresh", film_roof = "fresh", film_boot = "fresh", film_tape = "blue tape", wheels = "black steel", stickers = "on", seat_nylon = "clear", write_screen = "yard", plates = "empty holders" } },
	{ name = "Low and polished", kit = { film_bonnet = "torn", film_roof = "torn", film_boot = "torn", wheels = "deep-dish mesh 18", stance = "qutb", grille = "black mesh", fog_lamps = "yellow", write_screen = "year", stickers = "on", exhaust = "big round tips", mirror_hanger = "beads", sun_strip = "dark", window_tint = "clear", seats = "white" } },
	{ name = "No bumpers", kit = { front_bumper = "off", rear_bumper = "off", wheels = "multi-spoke 18", stance = "nose down", write_door = "sunset", exhaust = "twin tips", tail_lights = "smoked" } },
	{ name = "Stripped to the metal", kit = { front_bumper = "off", rear_bumper = "off", bonnet = "off", fenders = "left off", brace = "bar", wheels = "black steel", stance = "low", exhaust = "open side pipe", dust = "on" } },
	{ name = "Desert run", kit = { dust = "on", wheels = "twin-spoke 19", stance = "tail down", write_screen = "road", bonnet = "hammered", fog_lamps = "yellow", grille = "black mesh", rear_bumper = "left corner cut", parking_lights = "orange", window_tint = "dark" } },
} :: { { name: string, kit: { [string]: string } } }

-- The pieces. slot "base": always on; slot "inner": shown by `under`.
-- `paint`: the car's own paint. `look`: the image it wears (textures/<name
-- without K07_>.png), as a SurfaceAppearance with AlphaMode Transparency.
export type Piece = {
	file: number,
	slot: string,
	option: string,
	sizeM: { number },
	offsetM: { number },
	color: Color3?,
	paint: boolean?,
	material: Enum.Material,
	transparency: number?,
	look: string?,
	store: boolean?,
	castShadow: boolean?,
}
kit.pieces = {
	U_Pan = { file = 1, slot = "base", option = "on", sizeM = { 1.636, 0.1545, 3.9 }, offsetM = { 0, 0.2777, 0.29 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Rail = { file = 1, slot = "base", option = "on", sizeM = { 1.46, 0.1579, 3.5033 }, offsetM = { 0, 0.2376, 0.151 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Liner = { file = 1, slot = "base", option = "on", sizeM = { 1.744, 0.5243, 3.5875 }, offsetM = { 0, 0.4899, -0.0035 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Clip = { file = 1, slot = "base", option = "on", sizeM = { 1.6209, 0.318, 3.5358 }, offsetM = { 0, 0.582, 0.0015 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	S_Damper = { file = 1, slot = "base", option = "on", sizeM = { 1.212, 0.3498, 2.8935 }, offsetM = { 0, 0.5301, 0.007 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { file = 1, slot = "base", option = "on", sizeM = { 1.1161, 0.1814, 2.8031 }, offsetM = { 0, 0.6149, 0.0089 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Spring = { file = 1, slot = "base", option = "on", sizeM = { 1.2019, 0.2252, 2.8869 }, offsetM = { 0.0015, 0.5843, 0.0079 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	S_Arm = { file = 1, slot = "base", option = "on", sizeM = { 1.306, 0.185, 3.01 }, offsetM = { 0, 0.3125, -0.0111 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Shaft = { file = 1, slot = "base", option = "on", sizeM = { 1.261, 0.0297, 0.0385 }, offsetM = { 0, 0.3325, -1.3938 }, color = Color3.fromRGB(96, 92, 86), material = Enum.Material.Metal },
	S_Boot = { file = 1, slot = "base", option = "on", sizeM = { 1.234, 0.084, 0.084 }, offsetM = { 0, 0.331, -1.389 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	S_Bar = { file = 1, slot = "base", option = "on", sizeM = { 1.2195, 0.04, 0.3373 }, offsetM = { 0, 0.29, -1.3036 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	U_Tank = { file = 1, slot = "base", option = "on", sizeM = { 0.92, 0.07, 0.42 }, offsetM = { 0, 0.205, 0.82 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	U_Pipe = { file = 1, slot = "base", option = "on", sizeM = { 0.1723, 0.11, 1.8373 }, offsetM = { 0.0311, 0.18, -0.2822 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	F_Beam = { file = 2, slot = "inner", option = "front", sizeM = { 1.2825, 0.116, 0.2553 }, offsetM = { 0, 0.475, -2.1093 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Rail = { file = 2, slot = "inner", option = "front", sizeM = { 1.09, 0.16, 0.32 }, offsetM = { 0, 0.475, -1.83 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Bolts = { file = 2, slot = "inner", option = "front", sizeM = { 1.0806, 0.1406, 0.2497 }, offsetM = { 0, 0.475, -2.1025 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Foam = { file = 2, slot = "inner", option = "front", sizeM = { 1.1644, 0.09, 0.1813 }, offsetM = { 0, 0.476, -2.1919 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Core = { file = 2, slot = "inner", option = "front", sizeM = { 0.7557, 0.392, 0.031 }, offsetM = { 0.0155, 0.475, -2.0575 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { file = 2, slot = "inner", option = "front", sizeM = { 0.66, 0.37, 0.004 }, offsetM = { 0, 0.475, -2.048 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Pipe = { file = 2, slot = "inner", option = "front", sizeM = { 0.1228, 0.4309, 0.0843 }, offsetM = { 0.3765, 0.525, -2.0347 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_Black = { file = 2, slot = "inner", option = "front", sizeM = { 1.7475, 0.516, 0.3862 }, offsetM = { 0, 0.5, -1.9319 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Clip = { file = 2, slot = "inner", option = "front", sizeM = { 1.7228, 0.1854, 0.2906 }, offsetM = { 0, 0.6703, -1.9217 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Steel = { file = 2, slot = "inner", option = "front", sizeM = { 1.1751, 0.41, 0.2071 }, offsetM = { 0, 0.57, -2.1166 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Cable = { file = 2, slot = "inner", option = "front", sizeM = { 0.5548, 0.0426, 0.1695 }, offsetM = { 0.3058, 0.7274, -2.0316 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Tray = { file = 2, slot = "inner", option = "front", sizeM = { 1.31, 0.022, 0.635 }, offsetM = { 0, 0.221, -1.9375 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	F_Horn = { file = 2, slot = "inner", option = "front", sizeM = { 1.2686, 0.119, 0.0697 }, offsetM = { 0, 0.41, -2.0424 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Loom = { file = 2, slot = "inner", option = "front", sizeM = { 1.3265, 0.3345, 0.1761 }, offsetM = { 0, 0.5261, -2.0576 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_PlugY = { file = 2, slot = "inner", option = "front", sizeM = { 1.188, 0.1962, 0.157 }, offsetM = { 0, 0.4871, -2.0775 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Bottle = { file = 2, slot = "inner", option = "front", sizeM = { 0.1468, 0.29, 0.1764 }, offsetM = { 0.7, 0.415, -1.9502 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_PlugB = { file = 2, slot = "inner", option = "front", sizeM = { 0.034, 0.05, 0.034 }, offsetM = { 0.735, 0.285, -1.985 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_Hose = { file = 2, slot = "inner", option = "front", sizeM = { 1.4459, 0.4619, 0.1167 }, offsetM = { 0.0168, 0.4925, -1.9975 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_PlugO = { file = 2, slot = "inner", option = "front", sizeM = { 1.306, 0.2552, 0.055 }, offsetM = { 0, 0.4556, -2.0465 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_Primer = { file = 2, slot = "inner", option = "front", sizeM = { 1.62, 0.0297, 0.2494 }, offsetM = { 0, 0.585, -1.9 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	R_Panel = { file = 2, slot = "inner", option = "rear", sizeM = { 1.704, 0.436, 0.553 }, offsetM = { 0, 0.578, 2.0115 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_Black = { file = 2, slot = "inner", option = "rear", sizeM = { 1.7119, 0.2326, 0.3531 }, offsetM = { 0, 0.5938, 1.935 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Clip = { file = 2, slot = "inner", option = "rear", sizeM = { 1.645, 0.012, 0.018 }, offsetM = { 0, 0.6905, 1.9868 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Beam = { file = 2, slot = "inner", option = "rear", sizeM = { 1.2154, 0.13, 0.1765 }, offsetM = { 0, 0.53, 2.2928 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Bolts = { file = 2, slot = "inner", option = "rear", sizeM = { 1.1206, 0.1306, 0.008 }, offsetM = { 0, 0.53, 2.2375 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Loom = { file = 2, slot = "inner", option = "rear", sizeM = { 1.3293, 0.3159, 0.1842 }, offsetM = { 0, 0.5957, 2.2468 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_PlugO = { file = 2, slot = "inner", option = "rear", sizeM = { 1.233, 0.0301, 0.022 }, offsetM = { 0, 0.688, 2.195 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_Rubber = { file = 2, slot = "inner", option = "rear", sizeM = { 0.916, 0.3375, 0.4146 }, offsetM = { 0, 0.4913, 2.0223 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Hole = { file = 2, slot = "inner", option = "rear", sizeM = { 0.866, 0.026, 0.0516 }, offsetM = { 0, 0.53, 2.3447 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Foam = { file = 2, slot = "inner", option = "rear", sizeM = { 1.1145, 0.05, 0.1121 }, offsetM = { 0, 0.553, 2.35 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Tub = { file = 2, slot = "inner", option = "rear", sizeM = { 0.72, 0.155, 0.72 }, offsetM = { 0, 0.3125, 1.93 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	R_Steel = { file = 2, slot = "inner", option = "rear", sizeM = { 0.946, 0.0781, 0.5095 }, offsetM = { 0, 0.3709, 2.0797 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Foil = { file = 2, slot = "inner", option = "rear", sizeM = { 1.37, 0.0339, 0.48 }, offsetM = { 0, 0.3811, 2 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_PlugY = { file = 2, slot = "inner", option = "rear", sizeM = { 0.024, 0.03, 0.02 }, offsetM = { 0.1, 0.43, 2.337 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	E_Alloy = { file = 2, slot = "inner", option = "engine", sizeM = { 0.7625, 0.14, 0.66 }, offsetM = { -0.0387, 0.75, -1.69 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Cover = { file = 2, slot = "inner", option = "engine", sizeM = { 0.53, 0.055, 0.2 }, offsetM = { 0.05, 0.812, -1.58 }, color = Color3.fromRGB(44, 46, 49), material = Enum.Material.Metal },
	E_Black = { file = 2, slot = "inner", option = "engine", sizeM = { 1.0464, 0.2077, 0.598 }, offsetM = { -0.0037, 0.8061, -1.729 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_PlugY = { file = 2, slot = "inner", option = "engine", sizeM = { 0.393, 0.074, 0.1391 }, offsetM = { 0.0525, 0.8355, -1.6956 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Loom = { file = 2, slot = "inner", option = "engine", sizeM = { 1.2828, 0.1668, 0.7095 }, offsetM = { 0.0115, 0.8136, -1.5982 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Bolts = { file = 2, slot = "inner", option = "engine", sizeM = { 1.3381, 0.0435, 0.3381 }, offsetM = { 0, 0.8473, -1.5092 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_OilCap = { file = 2, slot = "inner", option = "engine", sizeM = { 0.06, 0.038, 0.0585 }, offsetM = { 0.255, 0.855, -1.545 }, color = Color3.fromRGB(222, 190, 40), material = Enum.Material.SmoothPlastic },
	E_Manifold = { file = 2, slot = "inner", option = "engine", sizeM = { 0.5, 0.1576, 0.2285 }, offsetM = { 0.05, 0.7588, -1.7961 }, color = Color3.fromRGB(36, 37, 40), material = Enum.Material.SmoothPlastic },
	E_Steel = { file = 2, slot = "inner", option = "engine", sizeM = { 1.2191, 0.237, 0.601 }, offsetM = { 0, 0.7865, -1.6745 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Battery = { file = 2, slot = "inner", option = "engine", sizeM = { 0.155, 0.155, 0.215 }, offsetM = { -0.53, 0.743, -1.788 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { file = 2, slot = "inner", option = "engine", sizeM = { 0.15, 0.018, 0.21 }, offsetM = { -0.53, 0.816, -1.788 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Lead = { file = 2, slot = "inner", option = "engine", sizeM = { 0.0171, 0.02, 0.168 }, offsetM = { -0.565, 0.834, -1.788 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Red = { file = 2, slot = "inner", option = "engine", sizeM = { 0.2143, 0.1047, 0.1773 }, offsetM = { -0.4808, 0.8017, -1.7822 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Label = { file = 2, slot = "inner", option = "engine", sizeM = { 0.09, 0.002, 0.1 }, offsetM = { -0.385, 0.8225, -1.905 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_BoosterB = { file = 2, slot = "inner", option = "engine", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.8, -1.335 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { file = 2, slot = "inner", option = "engine", sizeM = { 1.0625, 0.208, 0.5902 }, offsetM = { 0.1037, 0.773, -1.6676 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Pipe = { file = 2, slot = "inner", option = "engine", sizeM = { 0.9063, 0.0838, 0.1773 }, offsetM = { 0.0499, 0.7976, -1.3853 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_Hose = { file = 2, slot = "inner", option = "engine", sizeM = { 0.7778, 0.2096, 0.6963 }, offsetM = { 0.0992, 0.7495, -1.6661 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_PlugB = { file = 2, slot = "inner", option = "engine", sizeM = { 0.0429, 0.018, 0.044 }, offsetM = { 0.6, 0.8, -1.8 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_Rubber = { file = 2, slot = "inner", option = "engine", sizeM = { 1.26, 0.2251, 0.4311 }, offsetM = { 0, 0.7705, -1.5706 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Paint = { file = 2, slot = "inner", option = "engine", sizeM = { 1.45, 0.128, 0.2482 }, offsetM = { 0, 0.809, -1.385 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_L = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.1696, 0.705, 0.915 }, offsetM = { -0.7552, 0.5775, -1.4025 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Black_L = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.1648, 0.6102, 0.8262 }, offsetM = { -0.7934, 0.6059, -1.3874 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.151, 0.5467, 0.848 }, offsetM = { -0.7575, 0.6708, -1.3935 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Loom_L = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.1172, 0.2377, 0.9317 }, offsetM = { -0.7698, 0.7314, -1.4683 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_PlugO_L = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.022, 0.022, 0.03 }, offsetM = { -0.805, 0.765, -1.41 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Paint_R = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.1696, 0.705, 0.915 }, offsetM = { 0.7552, 0.5775, -1.4025 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Black_R = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.1648, 0.6102, 0.8262 }, offsetM = { 0.7934, 0.6059, -1.3874 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Steel_R = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.151, 0.5467, 0.848 }, offsetM = { 0.7575, 0.6708, -1.3935 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Loom_R = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.1172, 0.2377, 0.9317 }, offsetM = { 0.7698, 0.7314, -1.4683 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_PlugO_R = { file = 2, slot = "inner", option = "fenders", sizeM = { 0.022, 0.022, 0.03 }, offsetM = { 0.805, 0.765, -1.41 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	E_Brace = { file = 2, slot = "brace", option = "bar", sizeM = { 1.376, 0.078, 0.176 }, offsetM = { 0, 0.911, -1.385 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	FrontBumper_CutL = { file = 4, slot = "front_bumper", option = "left corner cut", sizeM = { 1.4023, 0.6007, 0.7665 }, offsetM = { 0.2039, 0.4998, -1.9627 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	FrontBumper_CutL_Edge = { file = 4, slot = "front_bumper", option = "left corner cut", sizeM = { 0.0429, 0.5595, 0.1486 }, offsetM = { -0.4781, 0.4982, -2.1848 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	FrontInserts_CutL = { file = 4, slot = "front_bumper", option = "left corner cut", sizeM = { 1.1532, 0.5047, 0.2755 }, offsetM = { 0.1812, 0.5074, -2.1781 }, color = Color3.fromRGB(25, 25, 25), material = Enum.Material.SmoothPlastic, store = true },
	FrontBumper_CutR = { file = 4, slot = "front_bumper", option = "right corner cut", sizeM = { 1.4026, 0.6007, 0.7665 }, offsetM = { -0.2041, 0.4998, -1.9627 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	FrontBumper_CutR_Edge = { file = 4, slot = "front_bumper", option = "right corner cut", sizeM = { 0.0425, 0.5592, 0.1498 }, offsetM = { 0.4783, 0.4981, -2.1835 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	FrontInserts_CutR = { file = 4, slot = "front_bumper", option = "right corner cut", sizeM = { 1.1413, 0.5047, 0.2906 }, offsetM = { -0.1874, 0.5074, -2.1706 }, color = Color3.fromRGB(25, 25, 25), material = Enum.Material.SmoothPlastic, store = true },
	FrontBumper_CutB = { file = 4, slot = "front_bumper", option = "both corners cut", sizeM = { 0.9944, 0.5809, 0.2355 }, offsetM = { 0, 0.5097, -2.2282 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	FrontBumper_CutB_Edge = { file = 4, slot = "front_bumper", option = "both corners cut", sizeM = { 0.9991, 0.5595, 0.1505 }, offsetM = { 0, 0.4982, -2.1839 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	FrontInserts_CutB = { file = 4, slot = "front_bumper", option = "both corners cut", sizeM = { 0.7787, 0.5047, 0.1829 }, offsetM = { -0.006, 0.5074, -2.2245 }, color = Color3.fromRGB(25, 25, 25), material = Enum.Material.SmoothPlastic, store = true },
	RearBumper_CutL = { file = 4, slot = "rear_bumper", option = "left corner cut", sizeM = { 1.4963, 0.5801, 0.8868 }, offsetM = { 0.1549, 0.5515, 2.0378 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	RearBumper_CutL_Edge = { file = 4, slot = "rear_bumper", option = "left corner cut", sizeM = { 0.0613, 0.4426, 0.1076 }, offsetM = { -0.5652, 0.5937, 2.3637 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	RearBumper_CutR = { file = 4, slot = "rear_bumper", option = "right corner cut", sizeM = { 1.4961, 0.5801, 0.8868 }, offsetM = { -0.1548, 0.5515, 2.0378 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	RearBumper_CutR_Edge = { file = 4, slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0614, 0.4428, 0.1076 }, offsetM = { 0.5651, 0.5936, 2.3637 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	RearBumper_CutB = { file = 4, slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1864, 0.4865, 0.2129 }, offsetM = { 0, 0.5718, 2.3747 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	RearBumper_CutB_Edge = { file = 4, slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1917, 0.4428, 0.1077 }, offsetM = { 0, 0.5936, 2.3637 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Side_NoFenderL = { file = 4, slot = "fenders", option = "left off", sizeM = { 0.3811, 1.2736, 3.3833 }, offsetM = { -0.7174, 0.8152, 0.5841 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	Side_NoFenderR = { file = 4, slot = "fenders", option = "right off", sizeM = { 0.3811, 1.2736, 3.3833 }, offsetM = { 0.7176, 0.8152, 0.5841 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	Bonnet_Hammered = { file = 4, slot = "bonnet", option = "hammered", sizeM = { 1.6014, 0.26, 1.1749 }, offsetM = { 0.0001, 0.882, -1.6383 }, paint = true, material = Enum.Material.SmoothPlastic, store = true, castShadow = true },
	Film_Bonnet_Fresh = { file = 1, slot = "film_bonnet", option = "fresh", sizeM = { 1.5719, 0.2376, 1.1327 }, offsetM = { 0, 0.8911, -1.6448 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { file = 3, slot = "film_bonnet", option = "torn", sizeM = { 1.5721, 0.2381, 1.0898 }, offsetM = { 0.0001, 0.8913, -1.6353 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { file = 1, slot = "film_roof", option = "fresh", sizeM = { 1.001, 0.1144, 1.2409 }, offsetM = { 0, 1.4313, 0.2595 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { file = 3, slot = "film_roof", option = "torn", sizeM = { 1.0016, 0.1141, 1.2141 }, offsetM = { 0, 1.4312, 0.2448 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { file = 1, slot = "film_boot", option = "fresh", sizeM = { 1.2005, 0.0608, 0.4107 }, offsetM = { 0, 1.1134, 2.1061 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { file = 3, slot = "film_boot", option = "torn", sizeM = { 1.2024, 0.0612, 0.4109 }, offsetM = { 0, 1.1132, 2.1061 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { file = 1, slot = "film_tape", option = "blue tape", sizeM = { 1.291, 0.1815, 0.8416 }, offsetM = { -0.0099, 0.8841, -1.722 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	Write_Screen_Yard = { file = 1, slot = "write_screen", option = "yard", sizeM = { 0.2115, 0.1047, 0.2229 }, offsetM = { -0.3042, 1.2405, -0.6819 }, color = Color3.fromRGB(244, 244, 238), material = Enum.Material.SmoothPlastic },
	Write_Screen_Year = { file = 3, slot = "write_screen", option = "year", sizeM = { 0.4006, 0.1023, 0.2414 }, offsetM = { -0.2989, 1.2277, -0.7043 }, color = Color3.fromRGB(244, 244, 238), material = Enum.Material.SmoothPlastic },
	Write_Screen_Road = { file = 3, slot = "write_screen", option = "road", sizeM = { 0.5504, 0.1126, 0.2373 }, offsetM = { -0.3008, 1.2231, -0.7244 }, color = Color3.fromRGB(244, 244, 238), material = Enum.Material.SmoothPlastic },
	Write_Door_Yard_L = { file = 3, slot = "write_door", option = "yard", sizeM = { 0.0165, 0.233, 0.1983 }, offsetM = { -0.8971, 0.6616, 0.7804 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Yard_R = { file = 3, slot = "write_door", option = "yard", sizeM = { 0.0169, 0.2327, 0.1984 }, offsetM = { 0.8965, 0.6618, 0.7797 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Sunset_L = { file = 3, slot = "write_door", option = "sunset", sizeM = { 0.016, 0.2364, 0.3721 }, offsetM = { -0.8984, 0.6525, 0.7797 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Sunset_R = { file = 3, slot = "write_door", option = "sunset", sizeM = { 0.018, 0.2357, 0.372 }, offsetM = { 0.898, 0.6528, 0.7803 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Easy_L = { file = 3, slot = "write_door", option = "easy", sizeM = { 0.0167, 0.2125, 0.426 }, offsetM = { -0.8988, 0.6391, 0.7812 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Easy_R = { file = 3, slot = "write_door", option = "easy", sizeM = { 0.0188, 0.2125, 0.4258 }, offsetM = { 0.8983, 0.6398, 0.7786 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Qutb_L = { file = 3, slot = "write_door", option = "qutb", sizeM = { 0.0153, 0.2337, 0.302 }, offsetM = { -0.8979, 0.6558, 0.777 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Door_Qutb_R = { file = 3, slot = "write_door", option = "qutb", sizeM = { 0.0179, 0.2334, 0.3016 }, offsetM = { 0.8976, 0.656, 0.7831 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Write_Boot_Yard = { file = 3, slot = "write_boot", option = "yard", sizeM = { 0.1696, 0.0209, 0.1975 }, offsetM = { -0.2171, 1.1267, 2.0993 }, color = Color3.fromRGB(196, 30, 24), material = Enum.Material.SmoothPlastic },
	Sun_Strip = { file = 3, slot = "sun_strip", option = "dark", sizeM = { 1.2412, 0.1431, 0.257 }, offsetM = { 0, 1.3126, -0.4469 }, color = Color3.fromRGB(8, 9, 11), material = Enum.Material.Glass, transparency = 0.12 },
	Sticker_Delivery = { file = 1, slot = "stickers", option = "on", sizeM = { 0.1234, 0.2658, 0.21 }, offsetM = { -0.7358, 1.1769, 0.6201 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_TieDown = { file = 1, slot = "stickers", option = "on", sizeM = { 0.255, 0.0599, 0.1022 }, offsetM = { -0.3404, 1.264, 1.604 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Oil = { file = 1, slot = "stickers", option = "on", sizeM = { 0.2237, 0.0494, 0.074 }, offsetM = { 0.3604, 1.2556, 1.6223 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Card = { file = 1, slot = "stickers", option = "on", sizeM = { 0.2263, 0.0854, 0.103 }, offsetM = { -0.4006, 1.0879, -0.954 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Check = { file = 1, slot = "stickers", option = "on", sizeM = { 0.0951, 0.0435, 0.0854 }, offsetM = { 0.5208, 1.2423, -0.6169 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Sticker_Barcode = { file = 1, slot = "stickers", option = "on", sizeM = { 0.0325, 0.0709, 0.1219 }, offsetM = { -0.7604, 1.1017, 1.0902 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Stickers_Clean" },
	Dust_Bonnet = { file = 3, slot = "dust", option = "on", sizeM = { 1.6024, 0.2526, 1.1682 }, offsetM = { 0, 0.8861, -1.6441 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Top" },
	Dust_Roof = { file = 3, slot = "dust", option = "on", sizeM = { 1.1214, 0.1189, 1.3867 }, offsetM = { 0, 1.431, 0.3075 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Top" },
	Dust_Boot = { file = 3, slot = "dust", option = "on", sizeM = { 1.3256, 0.4103, 0.4865 }, offsetM = { 0, 0.9426, 2.104 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Top" },
	Dust_Screen = { file = 3, slot = "dust", option = "on", sizeM = { 1.4032, 0.4313, 0.7948 }, offsetM = { 0, 1.1703, -0.7195 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Screen" },
	Dust_RearGlass = { file = 3, slot = "dust", option = "on", sizeM = { 1.2432, 0.2666, 0.7188 }, offsetM = { 0, 1.2827, 1.5298 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Glass" },
	Dust_Doors_L = { file = 3, slot = "dust", option = "on", sizeM = { 0.1178, 0.6877, 2.334 }, offsetM = { -0.8533, 0.6206, 0.2032 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_Quarter_L = { file = 3, slot = "dust", option = "on", sizeM = { 0.1284, 0.7762, 3.0942 }, offsetM = { -0.8487, 0.5741, 0.5818 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_Fender_L = { file = 3, slot = "dust", option = "on", sizeM = { 0.1771, 0.7783, 0.9215 }, offsetM = { -0.8262, 0.575, -1.4274 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_FrontCorner_L = { file = 3, slot = "dust", option = "on", sizeM = { 0.8569, 0.5804, 0.712 }, offsetM = { -0.4793, 0.4878, -1.9518 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_RearCorner_L = { file = 3, slot = "dust", option = "on", sizeM = { 0.3869, 0.5798, 0.7854 }, offsetM = { -0.7128, 0.5502, 2.0121 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_Doors_R = { file = 3, slot = "dust", option = "on", sizeM = { 0.1174, 0.6877, 2.334 }, offsetM = { 0.8537, 0.6206, 0.2032 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_Quarter_R = { file = 3, slot = "dust", option = "on", sizeM = { 0.1279, 0.7762, 3.0945 }, offsetM = { 0.8492, 0.5741, 0.582 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_Fender_R = { file = 3, slot = "dust", option = "on", sizeM = { 0.1768, 0.7783, 0.901 }, offsetM = { 0.8262, 0.575, -1.4171 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_FrontCorner_R = { file = 3, slot = "dust", option = "on", sizeM = { 0.8125, 0.5822, 0.712 }, offsetM = { 0.5012, 0.4887, -1.9518 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Dust_RearCorner_R = { file = 3, slot = "dust", option = "on", sizeM = { 0.3799, 0.5805, 0.801 }, offsetM = { 0.7165, 0.5506, 2.0043 }, color = Color3.fromRGB(255, 255, 255), material = Enum.Material.SmoothPlastic, look = "K07_Dust_Side" },
	Seat_Nylon = { file = 1, slot = "seat_nylon", option = "clear", sizeM = { 1.4608, 0.8943, 2.06 }, offsetM = { 0.0014, 0.7996, 0.1914 }, color = Color3.fromRGB(236, 238, 240), material = Enum.Material.Glass, transparency = 0.78 },
	FrontInserts_NoUpper = { file = 4, slot = "grille", option = "removed", sizeM = { 0.5854, 0.0991, 0.0025 }, offsetM = { 0.0001, 0.3221, -2.2094 }, color = Color3.fromRGB(0, 0, 0), material = Enum.Material.SmoothPlastic, store = true },
	G_Frame = { file = 2, slot = "grille", option = "black mesh", sizeM = { 0.8354, 0.1758, 0.172 }, offsetM = { 0, 0.646, -2.2387 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	G_Mesh = { file = 2, slot = "grille", option = "black mesh", sizeM = { 0.81, 0.151, 0.1507 }, offsetM = { 0, 0.6462, -2.2342 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Emblem_Front = { file = 1, slot = "base", option = "on", sizeM = { 0.1524, 0.0949, 0.0493 }, offsetM = { 0, 0.7135, -2.2806 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	Fog_Lens_Y_L = { file = 2, slot = "fog_lamps", option = "yellow", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { -0.6546, 0.318, -2.0975 }, color = Color3.fromRGB(250, 196, 40), material = Enum.Material.Neon },
	Fog_Ring_Y_L = { file = 2, slot = "fog_lamps", option = "yellow", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { -0.6543, 0.318, -2.0956 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	Fog_Lens_Y_R = { file = 2, slot = "fog_lamps", option = "yellow", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { 0.6546, 0.318, -2.0966 }, color = Color3.fromRGB(250, 196, 40), material = Enum.Material.Neon },
	Fog_Ring_Y_R = { file = 2, slot = "fog_lamps", option = "yellow", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { 0.6543, 0.318, -2.0948 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	Fog_Lens_W_L = { file = 2, slot = "fog_lamps", option = "clear", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { -0.6546, 0.318, -2.0975 }, color = Color3.fromRGB(236, 240, 244), material = Enum.Material.Neon },
	Fog_Ring_W_L = { file = 2, slot = "fog_lamps", option = "clear", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { -0.6543, 0.318, -2.0956 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	Fog_Lens_W_R = { file = 2, slot = "fog_lamps", option = "clear", sizeM = { 0.0698, 0.072, 0.0433 }, offsetM = { 0.6546, 0.318, -2.0966 }, color = Color3.fromRGB(236, 240, 244), material = Enum.Material.Neon },
	Fog_Ring_W_R = { file = 2, slot = "fog_lamps", option = "clear", sizeM = { 0.0876, 0.092, 0.0478 }, offsetM = { 0.6543, 0.318, -2.0948 }, color = Color3.fromRGB(170, 172, 176), material = Enum.Material.Metal },
	X_Big = { file = 2, slot = "exhaust", option = "big round tips", sizeM = { 1.2545, 0.1293, 0.2362 }, offsetM = { 0.0001, 0.3156, 2.2453 }, color = Color3.fromRGB(176, 170, 186), material = Enum.Material.Metal },
	X_Inner = { file = 2, slot = "exhaust", option = "big round tips", sizeM = { 1.2385, 0.1128, 0.1369 }, offsetM = { 0.0001, 0.3171, 2.2647 }, color = Color3.fromRGB(18, 18, 18), material = Enum.Material.SmoothPlastic },
	X_Twin = { file = 2, slot = "exhaust", option = "twin tips", sizeM = { 1.3025, 0.0886, 0.226 }, offsetM = { 0.0001, 0.3167, 2.233 }, color = Color3.fromRGB(196, 198, 202), material = Enum.Material.Metal },
	X_TwinInner = { file = 2, slot = "exhaust", option = "twin tips", sizeM = { 1.2885, 0.0735, 0.1143 }, offsetM = { 0.0001, 0.3178, 2.2547 }, color = Color3.fromRGB(18, 18, 18), material = Enum.Material.SmoothPlastic },
	X_Side = { file = 2, slot = "exhaust", option = "open side pipe", sizeM = { 0.597, 0.086, 0.3588 }, offsetM = { -0.592, 0.17, 0.694 }, color = Color3.fromRGB(120, 112, 104), material = Enum.Material.Metal },
	Holder_Front = { file = 1, slot = "plates", option = "empty holders", sizeM = { 0.52, 0.1152, 0.0134 }, offsetM = { 0, 0.45, -2.355 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { file = 1, slot = "plates", option = "empty holders", sizeM = { 0.34, 0.1617, 0.0528 }, offsetM = { 0, 0.7904, 2.3942 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Clutter_Beads = { file = 3, slot = "mirror_hanger", option = "beads", sizeM = { 0.0653, 0.1374, 0.0171 }, offsetM = { -0.0003, 1.2537, -0.3835 }, color = Color3.fromRGB(92, 52, 30), material = Enum.Material.SmoothPlastic },
	Clutter_Tassel = { file = 3, slot = "mirror_hanger", option = "beads", sizeM = { 0.0213, 0.2162, 0.0217 }, offsetM = { -0.0003, 1.2281, -0.3835 }, color = Color3.fromRGB(170, 30, 34), material = Enum.Material.Fabric },
	Clutter_Falcon = { file = 3, slot = "mirror_hanger", option = "beads", sizeM = { 0.06, 0.101, 0.0591 }, offsetM = { 0.04, 1.0695, -0.7325 }, color = Color3.fromRGB(206, 208, 212), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { file = 3, slot = "wheels", option = "7-spoke alloy 16", sizeM = { 0.186, 0.416, 0.416 }, offsetM = { -0.0128, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal, castShadow = true },
	W_Tyre_16_Alloy7 = { file = 3, slot = "wheels", option = "7-spoke alloy 16", sizeM = { 0.2183, 0.663, 0.663 }, offsetM = { -0.0158, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic, castShadow = true },
	W_Disc_Alloy7 = { file = 3, slot = "wheels", option = "7-spoke alloy 16", sizeM = { 0.06, 0.296, 0.308 }, offsetM = { -0.0498, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal, castShadow = true },
	W_Rim_Multi18 = { file = 3, slot = "wheels", option = "multi-spoke 18", sizeM = { 0.19, 0.466, 0.466 }, offsetM = { -0.0148, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal, castShadow = true },
	W_Tyre_18_Multi18 = { file = 3, slot = "wheels", option = "multi-spoke 18", sizeM = { 0.222, 0.663, 0.663 }, offsetM = { -0.0158, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic, castShadow = true },
	W_Disc_Multi18 = { file = 3, slot = "wheels", option = "multi-spoke 18", sizeM = { 0.06, 0.296, 0.308 }, offsetM = { -0.0498, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal, castShadow = true },
	W_Rim_Multi19 = { file = 3, slot = "wheels", option = "twin-spoke 19", sizeM = { 0.19, 0.492, 0.492 }, offsetM = { -0.0148, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal, castShadow = true },
	W_Tyre_19_Multi19 = { file = 3, slot = "wheels", option = "twin-spoke 19", sizeM = { 0.2208, 0.663, 0.663 }, offsetM = { -0.0158, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic, castShadow = true },
	W_Disc_Multi19 = { file = 3, slot = "wheels", option = "twin-spoke 19", sizeM = { 0.06, 0.296, 0.308 }, offsetM = { -0.0498, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal, castShadow = true },
	D_Lip = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.083, 0.48, 0.48 }, offsetM = { -0.0695, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal, castShadow = true },
	D_Barrel = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.12, 0.472, 0.472 }, offsetM = { 0.03, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal, castShadow = true },
	D_Mesh = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.0644, 0.3995, 0.3995 }, offsetM = { -0.0122, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal, castShadow = true },
	D_Bolts = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.0175, 0.4207, 0.4218 }, offsetM = { -0.0448, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal, castShadow = true },
	D_Cap = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.022, 0.058, 0.058 }, offsetM = { -0.045, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal, castShadow = true },
	D_Tyre = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.222, 0.663, 0.663 }, offsetM = { -0.0158, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic, castShadow = true },
	D_Disc = { file = 3, slot = "wheels", option = "deep-dish mesh 18", sizeM = { 0.06, 0.296, 0.308 }, offsetM = { 0.028, 0, 0.006 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal, castShadow = true },
	B_Backing = { file = 1, slot = "wheels", option = "black steel", sizeM = { 0.002, 0.372, 0.372 }, offsetM = { -0.0278, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal, castShadow = true },
	B_BrakeDisc = { file = 1, slot = "wheels", option = "black steel", sizeM = { 0.002, 0.292, 0.292 }, offsetM = { -0.0515, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal, castShadow = true },
	B_Nuts = { file = 1, slot = "wheels", option = "black steel", sizeM = { 0.075, 0.251, 0.1699 }, offsetM = { -0.0631, -0.0626, 0.0178 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal, castShadow = true },
	B_Steel = { file = 1, slot = "wheels", option = "black steel", sizeM = { 0.1649, 0.4136, 0.4136 }, offsetM = { -0.0187, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal, castShadow = true },
	B_Tyre = { file = 1, slot = "wheels", option = "black steel", sizeM = { 0.219, 0.6598, 0.6598 }, offsetM = { -0.0158, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic, castShadow = true },
	Steel_Cap = { file = 1, slot = "wheels", option = "black steel", sizeM = { 0.055, 0.068, 0.068 }, offsetM = { -0.0475, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal, castShadow = true },
	RoofCover = { file = 1, slot = "base", option = "on", sizeM = { 1.0264, 0.0659, 0.5834 }, offsetM = { 0.0001, 1.4525, 0.0776 }, paint = true, material = Enum.Material.SmoothPlastic },
	LampReflector_L = { file = 1, slot = "base", option = "on", sizeM = { 0.1933, 0.1088, 0.1444 }, offsetM = { -0.7118, 0.715, -1.9472 }, color = Color3.fromRGB(214, 217, 221), material = Enum.Material.Metal },
	LampReflector_R = { file = 1, slot = "base", option = "on", sizeM = { 0.1933, 0.1088, 0.1444 }, offsetM = { 0.7118, 0.715, -1.9472 }, color = Color3.fromRGB(214, 217, 221), material = Enum.Material.Metal },
	LampProjector_L = { file = 1, slot = "base", option = "on", sizeM = { 0.0524, 0.0524, 0.013 }, offsetM = { -0.656, 0.7015, -1.9955 }, color = Color3.fromRGB(38, 42, 48), material = Enum.Material.Glass },
	LampProjector_R = { file = 1, slot = "base", option = "on", sizeM = { 0.0524, 0.0524, 0.013 }, offsetM = { 0.656, 0.7015, -1.9955 }, color = Color3.fromRGB(38, 42, 48), material = Enum.Material.Glass },
	LampTurnBulb_L = { file = 1, slot = "base", option = "on", sizeM = { 0.017, 0.0167, 0.0205 }, offsetM = { -0.56, 0.69, -1.9936 }, color = Color3.fromRGB(226, 150, 60), material = Enum.Material.Glass },
	LampTurnBulb_R = { file = 1, slot = "base", option = "on", sizeM = { 0.017, 0.0167, 0.0205 }, offsetM = { 0.56, 0.69, -1.9936 }, color = Color3.fromRGB(226, 150, 60), material = Enum.Material.Glass },
	LampSeal_L = { file = 1, slot = "base", option = "on", sizeM = { 0.3881, 0.2043, 0.4798 }, offsetM = { -0.6518, 0.6997, -1.9527 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	LampSeal_R = { file = 1, slot = "base", option = "on", sizeM = { 0.3881, 0.2043, 0.4798 }, offsetM = { 0.6518, 0.6997, -1.9527 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	H_Cover = { file = 3, slot = "wheels", option = "steel with covers", sizeM = { 0.0433, 0.44, 0.44 }, offsetM = { -0.0945, -0.0001, 0.0001 }, color = Color3.fromRGB(185, 186, 186), material = Enum.Material.Metal, castShadow = true },
	H_SteelBehindCover = { file = 3, slot = "wheels", option = "steel with covers", sizeM = { 0.1517, 0.3772, 0.3757 }, offsetM = { -0.012, -0.0011, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic, castShadow = true },
} :: { [string]: Piece }

return kit
