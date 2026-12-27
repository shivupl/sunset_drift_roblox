--!strict
-- kamri12: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "kamri12"
kit.theme = "Base model"

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Plain parts-shop nose", what = "Cheap replacement bumper in bare black plastic with one wide mouth.", hides = { "Body_6", "Body_7", "FogBits", "FogHousings", "FogLamps", "FrontInserts", "Dust_FrontCorner_*", "Holder_Front" }, sets = { front_bumper = "stock" } },
	misc_rear = { name = "Bare plastic bumper", what = "Rear bumper left in unpainted black with blank sensor plugs.", hides = {}, sets = {  } },
	misc_sides = { name = "Black door mouldings", what = "Plain black rubbing strips along the doors, base-model style.", hides = {}, sets = {  } },
	misc_engine = { name = "No engine cover", what = "Plastic cover thrown away, coils and leads showing.", hides = { "E_Cover", "E_Bright" }, sets = {  } },
} :: { [string]: { name: string, what: string, hides: { string }, sets: { [string]: string } } }

-- Options that need the OPTIONAL file (edited copies of this car's own meshes).
kit.needsEdited = {
	front_bumper = { "both corners cut", "left corner cut", "off", "right corner cut" },
	rear_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	fenders = { "both off", "left off", "right off" },
	bonnet = { "hammered", "off" },
	grille = { "black mesh", "removed" },
	bonnet_finish = { "satin black" },
	misc_front = { "on" },
	brace = { "bar" },
	misc_engine = { "on" },
} :: { [string]: { string } }

-- One mesh of the store car cut into several, so that a panel in it can come
-- off. Swap the store piece for all its parts, then hide or recolour a part.
kit.splits = {
	Body_4 = { "Body_4_Rest", "Bonnet", "Fender_L", "Fender_R" },
	Trim_2 = { "FogHousings", "Trim_2_Rest" },
	Trim_3 = { "FogBits", "Trim_3_Rest" },
	Trim_4 = { "FrontInserts", "Grille", "OldTray", "Trim_4_Rest" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "Body_6", "Body_7", "FogBits", "FogHousings", "FogLamps", "FrontInserts" },
		["left corner cut"] = { "Body_6", "FogBits", "FogHousings", "FogLamps", "FrontInserts" },
		["right corner cut"] = { "Body_6", "FogBits", "FogHousings", "FogLamps", "FrontInserts" },
		["both corners cut"] = { "Body_6", "FogBits", "FogHousings", "FogLamps", "FrontInserts" },
	},
	rear_bumper = {
		off = { "Body_3" },
		["left corner cut"] = { "Body_3" },
		["right corner cut"] = { "Body_3" },
		["both corners cut"] = { "Body_3" },
	},
	fenders = {
		["left off"] = { "Fender_L" },
		["right off"] = { "Fender_R" },
		["both off"] = { "Fender_L", "Fender_R" },
	},
	bonnet = {
		off = { "Bonnet" },
		hammered = { "Bonnet" },
	},
	grille = {
		removed = { "Grille" },
		["black mesh"] = { "Grille" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "OldTray" } :: { string }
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
	{ slot = "rear_bumper", option = "off", hide = { "P_Sensor_M", "P_Sensor_L", "P_Sensor_R" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "P_Sensor_L", "P_Sensor_R" } },
	{ slot = "rear_bumper", option = "left corner cut", hide = { "P_Sensor_L" } },
	{ slot = "rear_bumper", option = "right corner cut", hide = { "P_Sensor_R" } },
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
			Body_3 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_3_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_3_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_3_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_7 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	bonnet_finish = {
		["satin black"] = {
			Bonnet = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Bonnet_Hammered = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	misc_rear = {
		on = {
			Body_3 = { color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_3_CutB = { color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_3_CutL = { color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_3_CutR = { color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic, transparency = 0 },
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
} :: { [string]: { string } }
kit.caliperPieces = {} :: { string }

-- Stance, drawn only. `bodyLevelM` lifts the body at each axle so that it sits
-- level; heights count from there. `clearanceM`: ground to the lowest piece.
-- `minHeightMm`: the lowest height with every tyre 5 mm off the panels, at up to
-- 38 degrees of steering. 75 numbers: size, then camber, then width.
kit.stance = {
	bodyLevelM = { front = 0.035, rear = 0.038 },
	clearanceM = { front = 0.169, rear = 0.147 },
	wheelRadiusM = 0.3541,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -65, -62, -60, -57, -57, -65, -60, -57, -57, -55, -65, -60, -57, -55, -55, -65, -62, -57, -55, -55, -65, -60, -57, -55, -55, -42, -37, -35, -32, -32, -40, -37, -35, -32, -30, -40, -37, -35, -32, -30, -40, -37, -35, -32, -30, -40, -37, -35, -32, -30, -12, 23, 110, 110, 110, -7, 28, 110, 110, 110, -10, 35, 110, 110, 110, -10, 35, 110, 110, 110, -7, 35, 110, 110, 110 },
				["7-spoke alloy"] = { -70, -65, -62, -62, -60, -70, -65, -62, -60, -60, -70, -65, -62, -60, -60, -70, -65, -62, -60, -60, -70, -65, -62, -60, -60, -45, -42, -40, -37, -37, -45, -42, -40, -37, -37, -45, -42, -40, -37, -37, -45, -42, -40, -37, -37, -45, -42, -40, -37, -37, -22, -20, -17, -12, -10, -22, -17, -15, -15, -10, -22, -20, -12, -15, -10, -22, -20, -15, -12, -10, -22, -20, -15, -12, -10 },
				["multi-spoke"] = { -67, -65, -62, -60, -60, -67, -62, -62, -60, -60, -67, -65, -62, -60, -57, -67, -65, -60, -60, -57, -67, -65, -62, -60, -57, -45, -40, -37, -37, -35, -42, -40, -37, -37, -35, -45, -42, -37, -37, -35, -45, -40, -37, -35, -35, -45, -40, -37, -35, -35, -17, -17, -15, 0, 3, -20, -15, -15, 3, 0, -20, -15, -12, 3, 5, -20, -17, -10, -2, 3, -20, -15, -10, -5, 3 },
				["twin-spoke"] = { -67, -65, -62, -60, -60, -67, -62, -60, -57, -60, -67, -62, -60, -60, -57, -67, -62, -60, -57, -57, -67, -62, -60, -57, -57, -45, -40, -37, -35, -35, -42, -40, -37, -35, -35, -45, -40, -37, -35, -35, -42, -40, -37, -35, -35, -45, -40, -37, -35, -35, -17, -15, -12, 3, 8, -20, -15, -12, 8, 3, -20, -12, -12, 5, 8, -17, -15, -10, 0, 8, -17, -12, -7, -2, 8 },
				["deep-dish mesh"] = { -67, -65, -62, -60, -60, -67, -62, -62, -60, -60, -67, -65, -62, -60, -57, -67, -65, -60, -60, -57, -67, -65, -62, -60, -57, -45, -40, -37, -37, -35, -42, -40, -37, -37, -35, -45, -42, -37, -37, -35, -45, -40, -37, -35, -35, -45, -40, -37, -35, -35, -17, -17, -15, 0, 3, -20, -15, -15, 3, 0, -20, -15, -12, 3, 5, -20, -17, -10, -2, 3, -20, -15, -10, -5, 3 },
				["chrome five-spoke"] = { -67, -65, -62, -60, -60, -67, -62, -60, -57, -60, -67, -62, -60, -60, -57, -67, -62, -60, -57, -57, -67, -62, -60, -57, -57, -45, -40, -37, -35, -35, -42, -40, -37, -35, -35, -45, -40, -37, -35, -35, -42, -40, -37, -35, -35, -45, -40, -37, -35, -35, -17, -15, -12, 3, 8, -20, -15, -12, 8, 3, -20, -12, -12, 5, 8, -17, -15, -10, 0, 8, -17, -12, -7, -2, 8 },
				["black steel"] = { -70, -67, -65, -62, -62, -70, -67, -65, -62, -62, -70, -67, -62, -62, -60, -70, -67, -65, -62, -60, -70, -67, -65, -62, -60, -47, -45, -42, -40, -37, -47, -45, -40, -40, -37, -47, -42, -42, -40, -37, -47, -42, -40, -40, -37, -47, -42, -42, -40, -37, -22, -20, -17, -15, -12, -22, -20, -15, -15, -15, -22, -20, -17, -15, -15, -22, -20, -17, -15, -12, -25, -20, -17, -15, -12 },
			},
			rear = {
				stock = { -80, -62, -57, -55, -55, -80, -80, -57, -52, -50, -80, -80, -80, -52, -47, -80, -80, -80, -70, -50, -80, -80, -80, -80, -62, -65, -40, -35, -32, -32, -80, -50, -35, -30, -27, -80, -70, -42, -30, -25, -80, -80, -52, -35, -25, -80, -80, -60, -42, -30, -22, -15, -12, -10, -10, -32, -15, -10, -7, -5, -47, -20, -10, -5, -2, -57, -30, -12, -5, -2, -67, -35, -17, -7, -2 },
				["7-spoke alloy"] = { -80, -80, -65, -57, -55, -80, -80, -80, -62, -52, -80, -80, -80, -80, -57, -80, -80, -80, -80, -75, -80, -80, -80, -80, -80, -80, -57, -37, -35, -35, -80, -80, -55, -35, -30, -80, -80, -72, -50, -32, -80, -80, -80, -62, -42, -80, -80, -80, -72, -52, -55, -25, -15, -12, -10, -80, -47, -22, -10, -10, -80, -62, -30, -15, -7, -80, -72, -40, -20, -10, -80, -77, -45, -25, -12 },
				["multi-spoke"] = { -80, -80, -62, -57, -55, -80, -80, -80, -60, -52, -80, -80, -80, -77, -57, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -55, -35, -35, -35, -80, -80, -52, -32, -30, -80, -80, -67, -47, -30, -80, -80, -80, -57, -40, -80, -80, -80, -67, -47, -50, -22, -15, -12, -10, -75, -42, -17, -10, -7, -80, -57, -25, -12, -5, -80, -62, -32, -15, -7, -80, -67, -40, -20, -10 },
				["twin-spoke"] = { -80, -80, -62, -57, -55, -80, -80, -77, -60, -52, -80, -80, -80, -72, -55, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -52, -35, -35, -35, -80, -75, -50, -30, -30, -80, -80, -62, -45, -27, -80, -80, -77, -57, -37, -80, -80, -80, -65, -47, -45, -22, -15, -12, -10, -70, -37, -17, -10, -7, -80, -52, -22, -10, -5, -80, -60, -30, -15, -7, -80, -65, -37, -20, -7 },
				["deep-dish mesh"] = { -80, -80, -62, -57, -55, -80, -80, -80, -60, -52, -80, -80, -80, -77, -57, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -55, -35, -35, -35, -80, -80, -52, -32, -30, -80, -80, -67, -47, -30, -80, -80, -80, -57, -40, -80, -80, -80, -67, -47, -50, -22, -15, -12, -10, -75, -42, -17, -10, -7, -80, -57, -25, -12, -5, -80, -62, -32, -15, -7, -80, -67, -40, -20, -10 },
				["chrome five-spoke"] = { -80, -80, -62, -57, -55, -80, -80, -77, -60, -52, -80, -80, -80, -72, -55, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -52, -35, -35, -35, -80, -75, -50, -30, -30, -80, -80, -62, -45, -27, -80, -80, -77, -57, -37, -80, -80, -80, -65, -47, -45, -22, -15, -12, -10, -70, -37, -17, -10, -7, -80, -52, -22, -10, -5, -80, -60, -30, -15, -7, -80, -65, -37, -20, -7 },
				["black steel"] = { -80, -80, -70, -60, -55, -80, -80, -80, -65, -55, -80, -80, -80, -80, -62, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -60, -42, -35, -32, -80, -80, -57, -37, -32, -80, -80, -72, -52, -35, -80, -80, -80, -67, -47, -80, -80, -80, -77, -57, -55, -30, -17, -12, -12, -80, -47, -25, -15, -7, -80, -70, -37, -20, -12, -80, -80, -47, -27, -15, -80, -80, -55, -32, -20 },
			},
		},
		misc = {
			front = {
				stock = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -55, -42, -35, -80, -80, -57, -40, -37, -80, -80, -60, -37, -37, -80, -80, -57, -37, -35, -80, -80, -55, -35, -32 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -80, -80, -80, -80, -75, -80, -80, -80, -80, -72, -80, -80, -80, -80, -70, -80, -80, -80, -80, -70 },
				["multi-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -75, -80, -80, -80, -70, -72, -80, -80, -80, -67, -70, -80, -80, -80, -65, -67, -80, -80, -80, -65, -65 },
				["twin-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -62, -75, -80, -80, -80, -62, -70, -80, -80, -80, -62, -65, -80, -80, -80, -57, -62, -80, -80, -80, -55, -57 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -75, -75, -80, -80, -80, -70, -72, -80, -80, -80, -67, -70, -80, -80, -80, -65, -67, -80, -80, -80, -65, -65 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -62, -75, -80, -80, -80, -62, -70, -80, -80, -80, -62, -65, -80, -80, -80, -57, -62, -80, -80, -80, -55, -57 },
				["black steel"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77 },
			},
			rear = {
				stock = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["multi-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["twin-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
				["black steel"] = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80 },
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
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.177, 0.4439, 0.4439 }, offsetM = { -0.027, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.2351, 0.7082, 0.7082 }, offsetM = { -0.0239, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Body_3_CutB = { mesh = "SK_kamri12_Body_3_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.3066, 0.4951, 0.2025 }, offsetM = { 0.0021, 0.5485, 2.4493 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_3_CutB_Edge = { mesh = "SK_kamri12_Body_3_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.3119, 0.4962, 0.1272 }, offsetM = { 0.0022, 0.549, 2.411 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_3_CutL = { mesh = "SK_kamri12_Body_3_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.6665, 0.6149, 0.9648 }, offsetM = { 0.1821, 0.5548, 2.0681 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_3_CutL_Edge = { mesh = "SK_kamri12_Body_3_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.0576, 0.4681, 0.1229 }, offsetM = { -0.625, 0.535, 2.4116 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_3_CutR = { mesh = "SK_kamri12_Body_3_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.6867, 0.6181, 0.9742 }, offsetM = { -0.188, 0.5249, 2.0635 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_3_CutR_Edge = { mesh = "SK_kamri12_Body_3_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0594, 0.4738, 0.1272 }, offsetM = { 0.6284, 0.5602, 2.411 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_6_CutB = { mesh = "SK_kamri12_Body_6_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.1084, 0.6137, 0.2553 }, offsetM = { 0, 0.5029, -2.2614 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_6_CutB_Edge = { mesh = "SK_kamri12_Body_6_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 1.1131, 0.4974, 0.1446 }, offsetM = { 0, 0.4439, -2.2296 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_6_CutL = { mesh = "SK_kamri12_Body_6_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.5474, 0.6202, 0.7201 }, offsetM = { 0.2195, 0.4996, -2.029 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_6_CutL_Edge = { mesh = "SK_kamri12_Body_6_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0366, 0.4833, 0.1384 }, offsetM = { -0.5382, 0.4369, -2.2265 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_6_CutR = { mesh = "SK_kamri12_Body_6_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.5311, 0.6503, 0.7114 }, offsetM = { -0.2114, 0.4846, -2.0334 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_6_CutR_Edge = { mesh = "SK_kamri12_Body_6_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0373, 0.4776, 0.1388 }, offsetM = { 0.5379, 0.4538, -2.2325 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Bonnet_Hammered = { mesh = "SK_kamri12_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.5622, 0.2612, 1.1695 }, offsetM = { 0.0004, 0.9081, -1.6886 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1282, 0.5042, 0.5042 }, offsetM = { 0.0261, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0187, 0.4494, 0.4506 }, offsetM = { -0.0537, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0641, 0.3162, 0.329 }, offsetM = { 0.024, 0, 0.0064 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0887, 0.5127, 0.5127 }, offsetM = { -0.0801, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.2372, 0.7082, 0.7082 }, offsetM = { -0.0228, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_kamri12_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.5688, 0.2585, 1.1695 }, offsetM = { 0.0001, 0.9131, -1.6923 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_kamri12_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.3208, 0.0722, 0.3986 }, offsetM = { -0.0001, 1.1035, 2.2352 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_kamri12_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.172, 0.6127, 0.9791 }, offsetM = { -0.9007, 0.6479, -1.4264 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_kamri12_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.2012, 0.5806, 0.9816 }, offsetM = { 0.8988, 0.6642, -1.4179 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_kamri12_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 1.9622, 0.6057, 0.707 }, offsetM = { -0.0009, 0.4859, -2.0343 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_kamri12_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 1.9688, 0.6076, 0.7205 }, offsetM = { 0.0136, 0.4937, -2.0256 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_kamri12_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 0.9082, 0.6216, 0.9364 }, offsetM = { -0.5826, 0.5229, 2.0657 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_kamri12_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 2.0456, 0.6166, 0.9378 }, offsetM = { -0.0024, 0.5518, 2.0612 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_kamri12_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.4957, 0.3658, 0.9478 }, offsetM = { -0.0168, 1.2675, 1.531 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_kamri12_Dust_Roof", slot = "dust", option = "on", sizeM = { 1.1625, 0.1003, 1.3457 }, offsetM = { 0.0008, 1.4547, 0.4689 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_kamri12_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.5613, 0.4589, 1.0815 }, offsetM = { -0.0001, 1.2296, -0.6416 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_kamri12_Dust_Side_L", slot = "dust", option = "on", sizeM = { 2.0381, 0.7698, 3.459 }, offsetM = { -0.0193, 0.5685, 0.7143 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_kamri12_Dust_Side_R", slot = "dust", option = "on", sizeM = { 2.0524, 0.7626, 3.2328 }, offsetM = { -0.002, 0.5715, 0.6063 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_kamri12_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4, 0.8671, -1.36 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_kamri12_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.8371, 0.4041, 0.58 }, offsetM = { -0.0502, 0.6275, -1.7588 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_kamri12_E_Battery", slot = "inner", option = "engine", sizeM = { 0.173, 0.1279, 0.2276 }, offsetM = { -0.5915, 0.7817, -1.8089 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_kamri12_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.1674, 0.0293, 0.2223 }, offsetM = { -0.5915, 0.8345, -1.8089 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_kamri12_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4, 0.9471, -1.385 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_kamri12_E_Block", slot = "inner", option = "engine", sizeM = { 0.6027, 0.2248, 0.2628 }, offsetM = { 0.0558, 0.6505, -1.6107 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Bolts = { mesh = "SK_kamri12_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.4935, 0.0172, 0.1228 }, offsetM = { 0, 0.8934, -1.4015 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_kamri12_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.8671, -1.275 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4, 0.9171, -1.365 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_kamri12_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.231, 0.1372, 0.3329 }, offsetM = { 0.5932, 0.7898, -1.8285 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_kamri12_E_Brace", slot = "brace", option = "bar", sizeM = { 1.5357, 0.0678, 0.176 }, offsetM = { 0, 0.9247, -1.385 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_Bright = { mesh = "SK_kamri12_E_Bright", slot = "inner", option = "engine", sizeM = { 0.4911, 0.0132, 0.1447 }, offsetM = { 0.0558, 0.8712, -1.6209 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	E_Clip = { mesh = "SK_kamri12_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.9888, 0.166, 0.004 }, offsetM = { 0.0559, 0.8221, -1.226 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Cover = { mesh = "SK_kamri12_E_Cover", slot = "inner", option = "engine", sizeM = { 0.5915, 0.0533, 0.3047 }, offsetM = { 0.0558, 0.8505, -1.6212 }, color = Color3.fromRGB(40, 42, 45), material = Enum.Material.Metal },
	E_Dark = { mesh = "SK_kamri12_E_Dark", slot = "inner", option = "engine", sizeM = { 1.1719, 0.0375, 0.5889 }, offsetM = { 0, 0.3003, -1.6345 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_kamri12_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.21, 0.8528, -1.291 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_kamri12_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.868, 0.1481, 0.4481 }, offsetM = { 0.1108, 0.7755, -1.8212 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_kamri12_E_Label", slot = "inner", option = "engine", sizeM = { 0.1004, 0.011, 0.1052 }, offsetM = { -0.4297, 0.832, -1.9306 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_kamri12_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0191, 0.0256, 0.177 }, offsetM = { -0.6306, 0.842, -1.8094 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Loom = { mesh = "SK_kamri12_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.5332, 0.1247, 0.0942 }, offsetM = { -0.0001, 0.9025, -1.2806 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_kamri12_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.0821, 0.0721, 0.0837 }, offsetM = { -0.6591, 0.8083, -1.9302 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Manifold = { mesh = "SK_kamri12_E_Manifold", slot = "inner", option = "engine", sizeM = { 0.558, 0.1131, 0.2365 }, offsetM = { 0.0558, 0.788, -1.818 }, color = Color3.fromRGB(30, 31, 34), material = Enum.Material.SmoothPlastic },
	E_OilCap = { mesh = "SK_kamri12_E_OilCap", slot = "inner", option = "engine", sizeM = { 0.067, 0.0261, 0.0614 }, offsetM = { 0.2846, 0.8838, -1.5527 }, color = Color3.fromRGB(222, 190, 40), material = Enum.Material.SmoothPlastic },
	E_Pad = { mesh = "SK_kamri12_E_Pad", slot = "inner", option = "firewall", sizeM = { 1.1036, 0.24, 0.022 }, offsetM = { 0.06, 0.8271, -1.214 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_kamri12_E_Paint", slot = "inner", option = "engine", sizeM = { 1.6183, 0.408, 0.6375 }, offsetM = { 0, 0.7007, -1.5187 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_kamri12_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.0499, 0.8647, -1.3208 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_kamri12_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0479, 0.0155, 0.0462 }, offsetM = { 0.6697, 0.8172, -1.8207 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.0068, 0.0566, 0.0453 }, offsetM = { -0.0223, 0.8468, -1.7649 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_kamri12_E_Red", slot = "inner", option = "engine", sizeM = { 0.2392, 0.0844, 0.1843 }, offsetM = { -0.5367, 0.8237, -1.8016 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_kamri12_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.4063, 0.1943, 0.4503 }, offsetM = { 0, 0.8147, -1.5802 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Steel = { mesh = "SK_kamri12_E_Steel", slot = "inner", option = "engine", sizeM = { 1.3606, 0.1927, 0.6303 }, offsetM = { 0, 0.8223, -1.6892 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_kamri12_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.6869, 0.7278, 0.37 }, offsetM = { 0, 0.6332, -1.085 }, paint = true, material = Enum.Material.SmoothPlastic },
	Emblem_Front = { mesh = "SK_kamri12_Emblem_Front", slot = "base", option = "on", sizeM = { 0.156, 0.1056, 0.0414 }, offsetM = { 0.013, 0.722, -2.3137 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	F_Beam = { mesh = "SK_kamri12_F_Beam", slot = "inner", option = "front", sizeM = { 1.4313, 0.1452, 0.2642 }, offsetM = { 0, 0.5193, -2.1431 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_kamri12_F_Black", slot = "inner", option = "front", sizeM = { 1.9098, 0.5579, 0.4142 }, offsetM = { 0.0102, 0.5066, -1.9511 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_kamri12_F_Bolts", slot = "inner", option = "front", sizeM = { 1.206, 0.176, 0.2601 }, offsetM = { 0, 0.5193, -2.1359 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_kamri12_F_Bottle", slot = "inner", option = "front", sizeM = { 0.1638, 0.3629, 0.1849 }, offsetM = { 0.7813, 0.4442, -1.9645 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_kamri12_F_Cable", slot = "inner", option = "front", sizeM = { 0.6192, 0.0211, 0.1736 }, offsetM = { 0.3413, 0.7552, -2.0629 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_kamri12_F_Clip", slot = "inner", option = "front", sizeM = { 1.8947, 0.1324, 0.3192 }, offsetM = { 0.0118, 0.7138, -1.938 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_kamri12_F_Core", slot = "inner", option = "front", sizeM = { 0.8434, 0.4449, 0.0319 }, offsetM = { 0.0173, 0.4964, -2.0895 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_F_CoreBack", slot = "inner", option = "front", sizeM = { 0.7366, 0.4233, 0.0042 }, offsetM = { 0, 0.4994, -2.0806 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_kamri12_F_Foam", slot = "inner", option = "front", sizeM = { 1.2996, 0.1126, 0.1847 }, offsetM = { 0, 0.5205, -2.2311 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_kamri12_F_Horn", slot = "inner", option = "front", sizeM = { 1.4159, 0.1489, 0.0745 }, offsetM = { 0, 0.4379, -2.0761 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_kamri12_F_Hose", slot = "inner", option = "front", sizeM = { 1.6137, 0.5036, 0.1398 }, offsetM = { 0.0187, 0.5039, -2.0173 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_kamri12_F_Loom", slot = "inner", option = "front", sizeM = { 1.4805, 0.3599, 0.1785 }, offsetM = { 0, 0.554, -2.0907 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_kamri12_F_Pipe", slot = "inner", option = "front", sizeM = { 0.1371, 0.4556, 0.0872 }, offsetM = { 0.4202, 0.5401, -2.0659 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_kamri12_F_PlugB", slot = "inner", option = "front", sizeM = { 0.0379, 0.0626, 0.0346 }, offsetM = { 0.8203, 0.2815, -1.9778 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_kamri12_F_PlugO", slot = "inner", option = "front", sizeM = { 1.4576, 0.3193, 0.0553 }, offsetM = { 0, 0.495, -2.0773 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_kamri12_F_PlugY", slot = "inner", option = "front", sizeM = { 1.3259, 0.2455, 0.1619 }, offsetM = { 0, 0.5344, -2.1111 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_kamri12_F_Primer", slot = "inner", option = "front", sizeM = { 1.8076, 0.0324, 0.2873 }, offsetM = { 0.0002, 0.6546, -1.9144 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_kamri12_F_Rail", slot = "inner", option = "front", sizeM = { 1.2165, 0.2002, 0.3395 }, offsetM = { 0, 0.5193, -1.8541 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_kamri12_F_Steel", slot = "inner", option = "front", sizeM = { 1.3115, 0.4015, 0.2161 }, offsetM = { 0, 0.5824, -2.1532 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_kamri12_F_Tray", slot = "inner", option = "front", sizeM = { 1.4621, 0.0265, 0.6636 }, offsetM = { 0, 0.2019, -1.9623 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_kamri12_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.5318, 0.2391, 1.1324 }, offsetM = { 0.0001, 0.9192, -1.6923 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_kamri12_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.5323, 0.228, 1.0616 }, offsetM = { 0.0004, 0.9248, -1.683 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_kamri12_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.3201, 0.0725, 0.399 }, offsetM = { -0.0001, 1.1014, 2.2351 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_kamri12_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.3204, 0.0724, 0.3992 }, offsetM = { -0.0001, 1.1015, 2.2351 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_kamri12_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 1.1384, 0.0895, 1.3215 }, offsetM = { -0.001, 1.4582, 0.4702 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_kamri12_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 1.1385, 0.076, 1.29 }, offsetM = { -0.0008, 1.465, 0.4543 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_kamri12_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.2454, 0.1604, 0.8126 }, offsetM = { -0.0096, 0.9089, -1.7627 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	FogBits_CutL = { mesh = "SK_kamri12_FogBits_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 0.017, 0.0158, 0.0558 }, offsetM = { 0.7678, 0.3808, -2.0359 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_3", material = Enum.Material.SmoothPlastic, store = true },
	FogBits_CutR = { mesh = "SK_kamri12_FogBits_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0164, 0.0157, 0.0558 }, offsetM = { -0.7332, 0.3557, -2.0429 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_3", material = Enum.Material.SmoothPlastic, store = true },
	FogHousings_CutB = { mesh = "SK_kamri12_FogHousings_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0977, 0.0319, 0.1119 }, offsetM = { 0.0014, 0.343, -2.2466 }, color = Color3.fromRGB(43, 43, 43), material = Enum.Material.SmoothPlastic, store = true },
	FogHousings_CutL = { mesh = "SK_kamri12_FogHousings_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.3842, 0.1399, 0.2557 }, offsetM = { 0.1447, 0.3803, -2.1746 }, color = Color3.fromRGB(43, 43, 43), material = Enum.Material.SmoothPlastic, store = true },
	FogHousings_CutR = { mesh = "SK_kamri12_FogHousings_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.3525, 0.1392, 0.2515 }, offsetM = { -0.126, 0.3556, -2.1767 }, color = Color3.fromRGB(43, 43, 43), material = Enum.Material.SmoothPlastic, store = true },
	FogLamps_CutL = { mesh = "SK_kamri12_FogLamps_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 0.12, 0.1315, 0.0642 }, offsetM = { 0.7656, 0.3779, -2.1127 }, color = Color3.fromRGB(164, 163, 166), like = "FogLamps", material = Enum.Material.SmoothPlastic, store = true },
	FogLamps_CutR = { mesh = "SK_kamri12_FogLamps_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 0.1204, 0.1315, 0.0632 }, offsetM = { -0.7303, 0.3529, -2.1197 }, color = Color3.fromRGB(164, 163, 166), like = "FogLamps", material = Enum.Material.SmoothPlastic, store = true },
	FrontInserts_CutB = { mesh = "SK_kamri12_FrontInserts_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.1056, 0.3289, 0.5049 }, offsetM = { -0.002, 0.3025, -2.0997 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	FrontInserts_CutL = { mesh = "SK_kamri12_FrontInserts_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.426, 0.3658, 0.5115 }, offsetM = { 0.1582, 0.3209, -2.0965 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	FrontInserts_CutR = { mesh = "SK_kamri12_FrontInserts_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.388, 0.3438, 0.5049 }, offsetM = { -0.1432, 0.3033, -2.0997 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	G_Frame = { mesh = "SK_kamri12_G_Frame", slot = "grille", option = "black mesh", sizeM = { 0.824, 0.1406, 0.1535 }, offsetM = { 0.01, 0.6763, -2.2504 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	G_Mesh = { mesh = "SK_kamri12_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.7888, 0.1061, 0.115 }, offsetM = { 0.0087, 0.675, -2.2506 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { 0, 0.5182, -2.3945 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { 0, 0.7882, 2.4544 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Black = { mesh = "SK_kamri12_M_Black", slot = "misc_engine", option = "on", sizeM = { 0.4609, 0.0366, 0.0651 }, offsetM = { 0.0586, 0.8765, -1.5611 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Loom = { mesh = "SK_kamri12_M_Loom", slot = "misc_engine", option = "on", sizeM = { 0.6326, 0.0609, 0.0593 }, offsetM = { 0.0928, 0.8617, -1.5055 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	M_Silver = { mesh = "SK_kamri12_M_Silver", slot = "misc_engine", option = "on", sizeM = { 0.5804, 0.0529, 0.1996 }, offsetM = { 0.0558, 0.8434, -1.5949 }, color = Color3.fromRGB(168, 171, 175), material = Enum.Material.Metal },
	M_Steel = { mesh = "SK_kamri12_M_Steel", slot = "misc_engine", option = "on", sizeM = { 0.5585, 0.0194, 0.2004 }, offsetM = { 0.0558, 0.8643, -1.5947 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	N_Black_L = { mesh = "SK_kamri12_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.1353, 0.6128, 0.8912 }, offsetM = { -0.8521, 0.6289, -1.3873 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_kamri12_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.1353, 0.6128, 0.8912 }, offsetM = { 0.8521, 0.6289, -1.3873 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_kamri12_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.0923, 0.2271, 0.9946 }, offsetM = { -0.8238, 0.7724, -1.4694 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_kamri12_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.0923, 0.2271, 0.9946 }, offsetM = { 0.8238, 0.7724, -1.4694 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_kamri12_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.1339, 0.7092, 0.9846 }, offsetM = { -0.8152, 0.5954, -1.4013 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_kamri12_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.1339, 0.7092, 0.9846 }, offsetM = { 0.8152, 0.5954, -1.4013 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_kamri12_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.0231, 0.0185, 0.0324 }, offsetM = { -0.8454, 0.8207, -1.4118 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_kamri12_N_PlugO_R", slot = "inner", option = "fenders", sizeM = { 0.0231, 0.0185, 0.0324 }, offsetM = { 0.8454, 0.8207, -1.4118 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_kamri12_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1136, 0.5435, 0.9141 }, offsetM = { -0.818, 0.6986, -1.3937 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_kamri12_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1136, 0.5435, 0.9141 }, offsetM = { 0.818, 0.6986, -1.3937 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	P_Mesh = { mesh = "SK_kamri12_P_Mesh", slot = "misc_front", option = "on", sizeM = { 0.9542, 0.1594, 0.0784 }, offsetM = { 0, 0.3643, -2.3389 }, color = Color3.fromRGB(30, 31, 34), material = Enum.Material.Metal },
	P_Mouth = { mesh = "SK_kamri12_P_Mouth", slot = "misc_front", option = "on", sizeM = { 0.9665, 0.1742, 0.0341 }, offsetM = { 0, 0.3645, -2.3206 }, color = Color3.fromRGB(12, 12, 13), material = Enum.Material.SmoothPlastic },
	P_Nose = { mesh = "SK_kamri12_P_Nose", slot = "misc_front", option = "on", sizeM = { 1.9951, 0.6397, 0.7261 }, offsetM = { 0, 0.4898, -2.0354 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	P_Plug = { mesh = "SK_kamri12_P_Plug", slot = "misc_front", option = "on", sizeM = { 1.4835, 0.0971, 0.0548 }, offsetM = { 0, 0.3691, -2.2328 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	P_Sensor_L = { mesh = "SK_kamri12_P_Sensor_L", slot = "misc_rear", option = "on", sizeM = { 0.027, 0.0272, 0.0171 }, offsetM = { -0.6188, 0.5748, 2.4585 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	P_Sensor_M = { mesh = "SK_kamri12_P_Sensor_M", slot = "misc_rear", option = "on", sizeM = { 0.4667, 0.028, 0.0135 }, offsetM = { 0, 0.5745, 2.5299 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	P_Sensor_R = { mesh = "SK_kamri12_P_Sensor_R", slot = "misc_rear", option = "on", sizeM = { 0.027, 0.0272, 0.0171 }, offsetM = { 0.6188, 0.5749, 2.4556 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	P_Strip = { mesh = "SK_kamri12_P_Strip", slot = "misc_sides", option = "on", sizeM = { 1.9691, 0.055, 1.743 }, offsetM = { -0.0033, 0.5593, 0 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	R_Beam = { mesh = "SK_kamri12_R_Beam", slot = "inner", option = "rear", sizeM = { 1.3565, 0.129, 0.2005 }, offsetM = { 0, 0.5083, 2.3444 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_kamri12_R_Black", slot = "inner", option = "rear", sizeM = { 1.9107, 0.2393, 0.3773 }, offsetM = { 0, 0.6387, 1.9934 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_kamri12_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.2507, 0.0984, 0.0155 }, offsetM = { 0, 0.4928, 2.2825 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_R_Clip", slot = "inner", option = "rear", sizeM = { 1.8359, 0.0123, 0.0202 }, offsetM = { 0, 0.7382, 2.0615 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_kamri12_R_Foam", slot = "inner", option = "rear", sizeM = { 1.2438, 0.0376, 0.1343 }, offsetM = { 0, 0.51, 2.4052 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Foil = { mesh = "SK_kamri12_R_Foil", slot = "inner", option = "rear", sizeM = { 1.529, 0.0437, 0.5169 }, offsetM = { 0, 0.3898, 2.0314 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_Hole = { mesh = "SK_kamri12_R_Hole", slot = "inner", option = "rear", sizeM = { 0.9665, 0.0195, 0.0606 }, offsetM = { 0, 0.4927, 2.4032 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_kamri12_R_Loom", slot = "inner", option = "rear", sizeM = { 1.4837, 0.3551, 0.2176 }, offsetM = { 0, 0.6009, 2.2918 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_kamri12_R_Panel", slot = "inner", option = "rear", sizeM = { 1.9018, 0.4793, 0.5671 }, offsetM = { 0, 0.6046, 2.0619 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_kamri12_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.3761, 0.0343, 0.0253 }, offsetM = { 0, 0.6551, 2.2303 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_kamri12_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.0268, 0.0226, 0.0216 }, offsetM = { 0.1116, 0.4175, 2.3985 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_R_Rubber_v3", slot = "inner", option = "rear", sizeM = { 1.0223, 0.2537, 0.4394 }, offsetM = { 0, 0.4636, 2.0592 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Steel = { mesh = "SK_kamri12_R_Steel", slot = "inner", option = "rear", sizeM = { 1.0558, 0.0588, 0.541 }, offsetM = { 0, 0.3731, 2.12 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_kamri12_R_Tub", slot = "inner", option = "rear", sizeM = { 0.8036, 0.1185, 0.766 }, offsetM = { 0, 0.3282, 1.9646 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_kamri12_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.4684, 0.1996, 3.0285 }, offsetM = { 0, 0.3353, -0.0119 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_kamri12_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.3917, 0.0431, 0.3638 }, offsetM = { 0, 0.311, -1.2971 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Boot = { mesh = "SK_kamri12_S_Boot", slot = "inner", option = "underbody", sizeM = { 1.4046, 0.0906, 0.0906 }, offsetM = { 0, 0.3552, -1.3891 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	S_Damper = { mesh = "SK_kamri12_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.3718, 0.3774, 2.9028 }, offsetM = { 0, 0.57, 0.0076 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { mesh = "SK_kamri12_S_Rod", slot = "inner", option = "underbody", sizeM = { 1.3002, 0.1957, 2.8053 }, offsetM = { 0, 0.6615, 0.0096 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Shaft = { mesh = "SK_kamri12_S_Shaft", slot = "inner", option = "underbody", sizeM = { 1.4285, 0.0321, 0.0415 }, offsetM = { 0, 0.3569, -1.3942 }, color = Color3.fromRGB(96, 92, 86), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_kamri12_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.3443, 0.2429, 2.8958 }, offsetM = { 0.0021, 0.6284, 0.0085 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	U_Clip = { mesh = "SK_kamri12_U_Clip", slot = "inner", option = "underbody", sizeM = { 1.7473, 0.3431, 3.5423 }, offsetM = { 0, 0.626, 0.0283 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	U_Liner = { mesh = "SK_kamri12_U_Liner", slot = "inner", option = "underbody", sizeM = { 1.8564, 0.5671, 3.5793 }, offsetM = { 0, 0.5259, 0.0323 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Pan = { mesh = "SK_kamri12_U_Pan", slot = "inner", option = "underbody", sizeM = { 1.7607, 0.1667, 3.9214 }, offsetM = { 0, 0.2978, 0.2793 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Pipe = { mesh = "SK_kamri12_U_Pipe", slot = "inner", option = "underbody", sizeM = { 0.1923, 0.1187, 1.8009 }, offsetM = { 0.0348, 0.1924, -0.2857 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	U_Rail = { mesh = "SK_kamri12_U_Rail", slot = "inner", option = "underbody", sizeM = { 1.6048, 0.1703, 3.5459 }, offsetM = { 0, 0.2545, 0.1555 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Tank = { mesh = "SK_kamri12_U_Tank", slot = "inner", option = "underbody", sizeM = { 1.1264, 0.0755, 0.4127 }, offsetM = { 0, 0.2193, 0.7955 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	V_Bolts = { mesh = "SK_V_Bolts", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.015, 0.1201, 0.1279 }, offsetM = { -0.075, -0.0055, 0 }, color = Color3.fromRGB(60, 62, 65), material = Enum.Material.Metal },
	V_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0641, 0.3162, 0.329 }, offsetM = { -0.0002, 0, 0.0064 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	V_Rim = { mesh = "SK_V_Rim", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.1997, 0.5426, 0.5426 }, offsetM = { -0.0189, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	V_Tyre = { mesh = "SK_V_Tyre", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.2359, 0.7082, 0.7082 }, offsetM = { -0.0235, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Disc_Alloy7 = { mesh = "SK_D_Disc", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.0641, 0.3162, 0.329 }, offsetM = { -0.0611, 0, 0.0064 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi18 = { mesh = "SK_D_Disc", slot = "wheels", option = "multi-spoke", sizeM = { 0.0641, 0.3162, 0.329 }, offsetM = { -0.0591, 0, 0.0064 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi19 = { mesh = "SK_D_Disc", slot = "wheels", option = "twin-spoke", sizeM = { 0.0641, 0.3162, 0.329 }, offsetM = { -0.0598, 0, 0.0064 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { mesh = "SK_W_Rim_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.1987, 0.4444, 0.4444 }, offsetM = { -0.0216, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	W_Rim_Multi18 = { mesh = "SK_W_Rim_Multi18", slot = "wheels", option = "multi-spoke", sizeM = { 0.203, 0.4978, 0.4978 }, offsetM = { -0.0217, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Rim_Multi19 = { mesh = "SK_W_Rim_Multi19", slot = "wheels", option = "twin-spoke", sizeM = { 0.203, 0.5255, 0.5255 }, offsetM = { -0.0224, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Tyre_16_Alloy7 = { mesh = "SK_W_Tyre_16_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.2332, 0.7082, 0.7082 }, offsetM = { -0.0248, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_18_Multi18 = { mesh = "SK_D_Tyre", slot = "wheels", option = "multi-spoke", sizeM = { 0.2372, 0.7082, 0.7082 }, offsetM = { -0.0228, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_19_Multi19 = { mesh = "SK_V_Tyre", slot = "wheels", option = "twin-spoke", sizeM = { 0.2359, 0.7082, 0.7082 }, offsetM = { -0.0235, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	B_Backing = { mesh = "SK_B_Backing_v2", slot = "wheels", option = "black steel", sizeM = { 0.0254, 0.3993, 0.3993 }, offsetM = { -0.0495, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.0865, 0.2694, 0.1824 }, offsetM = { -0.0717, -0.0672, 0.0191 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0812, 0.4267, 0.4267 }, offsetM = { -0.0251, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	E_Duct = { mesh = "SK_kamri12_E_Duct", slot = "inner", option = "engine", sizeM = { 1.179, 0.17, 0.5679 }, offsetM = { -0.0097, 0.8334, -1.7732 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	Body_4_Rest = { mesh = "SK_kamri12_Body_4_Rest", slot = "split", option = "Body_4", sizeM = { 2.243, 1.3157, 3.4736 }, offsetM = { -0.0038, 0.8416, 0.7244 }, like = "Body_4", store = true },
	Bonnet = { mesh = "SK_kamri12_Bonnet", slot = "split", option = "Body_4", sizeM = { 1.5622, 0.26, 1.1695 }, offsetM = { 0.0004, 0.9076, -1.6886 }, like = "Body_4", store = true },
	Fender_L = { mesh = "SK_kamri12_Fender_L", slot = "split", option = "Body_4", sizeM = { 0.2338, 0.6927, 1.0271 }, offsetM = { -0.8644, 0.6926, -1.4473 }, like = "Body_4", store = true },
	Fender_R = { mesh = "SK_kamri12_Fender_R", slot = "split", option = "Body_4", sizeM = { 0.2387, 0.6875, 1.029 }, offsetM = { 0.8745, 0.7217, -1.4401 }, like = "Body_4", store = true },
	FogHousings = { mesh = "SK_kamri12_FogHousings", slot = "split", option = "Trim_2", sizeM = { 1.6391, 0.1642, 0.2557 }, offsetM = { 0.0173, 0.3681, -2.1746 }, like = "Trim_2", store = true },
	Trim_2_Rest = { mesh = "SK_kamri12_Trim_2_Rest", slot = "split", option = "Trim_2", sizeM = { 1.7687, 1.2314, 3.4246 }, offsetM = { 0.0021, 0.8396, 0.6999 }, like = "Trim_2", store = true },
	FogBits = { mesh = "SK_kamri12_FogBits", slot = "split", option = "Trim_3", sizeM = { 1.5178, 0.0408, 0.0628 }, offsetM = { 0.0174, 0.3682, -2.0394 }, like = "Trim_3", store = true },
	Trim_3_Rest = { mesh = "SK_kamri12_Trim_3_Rest", slot = "split", option = "Trim_3", sizeM = { 1.7349, 0.2859, 0.329 }, offsetM = { -0.0116, 0.8887, 2.2535 }, like = "Trim_3", store = true },
	FrontInserts = { mesh = "SK_kamri12_FrontInserts", slot = "split", option = "Trim_4", sizeM = { 1.7084, 0.3724, 0.5115 }, offsetM = { 0.017, 0.3176, -2.0965 }, like = "Trim_4", store = true },
	Grille = { mesh = "SK_kamri12_Grille", slot = "split", option = "Trim_4", sizeM = { 0.8621, 0.1542, 0.1519 }, offsetM = { 0.0133, 0.6817, -2.2448 }, like = "Trim_4", store = true },
	OldTray = { mesh = "SK_kamri12_OldTray", slot = "split", option = "Trim_4", sizeM = { 2.0433, 0.6109, 4.8589 }, offsetM = { -0.0016, 0.511, 0.0721 }, like = "Trim_4", store = true },
	Trim_4_Rest = { mesh = "SK_kamri12_Trim_4_Rest", slot = "split", option = "Trim_4", sizeM = { 2.2433, 1.2905, 3.7328 }, offsetM = { 0.0017, 0.8428, 0.574 }, like = "Trim_4", store = true },
} :: { [string]: Piece }

return kit
