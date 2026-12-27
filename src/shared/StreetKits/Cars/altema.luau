--!strict
-- altema: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "altema"
kit.theme = "Night pack"

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Black nose", what = "Gloss black grille and front lip.", hides = {}, sets = {  } },
	misc_rear = { name = "Black boot", what = "Gloss black boot lid with a small lip.", hides = {}, sets = {  } },
	misc_sides = { name = "Black roof and blades", what = "Gloss black roof and side blades.", hides = {}, sets = {  } },
	misc_engine = { name = "Black pipe, blue filter", what = "Stock filter box out, open blue filter on a black pipe.", hides = { "E_Duct" }, sets = {  } },
} :: { [string]: { name: string, what: string, hides: { string }, sets: { [string]: string } } }

-- Options that need the OPTIONAL file (edited copies of this car's own meshes).
kit.needsEdited = {
	front_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	rear_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	fenders = { "both off", "left off", "right off" },
	bonnet = { "hammered" },
	grille = { "black mesh", "removed" },
	misc_front = { "on" },
} :: { [string]: { string } }

-- One mesh of the store car cut into several, so that a panel in it can come
-- off. Swap the store piece for all its parts, then hide or recolour a part.
kit.splits = {
	Body_3 = { "Body_3_Rest", "Fender_L" },
	Interior_12 = { "GrilleBack", "Interior_12_Rest", "OldTray" },
	Interior_3 = { "Interior_3_Rest", "OldWall", "Tub" },
	Interior_9 = { "Interior_9_Rest", "OldConsole" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "Body_5", "Trim_5" },
		["left corner cut"] = { "Body_5", "Trim_5" },
		["right corner cut"] = { "Body_5", "Trim_5" },
		["both corners cut"] = { "Body_5", "Trim_5" },
	},
	rear_bumper = {
		off = { "Body", "Trim_7" },
		["left corner cut"] = { "Body", "Trim_7" },
		["right corner cut"] = { "Body", "Trim_7" },
		["both corners cut"] = { "Body", "Trim_7" },
	},
	fenders = {
		["left off"] = { "Fender_L" },
		["right off"] = { "Body_3_Rest" },
		["both off"] = { "Body_3_Rest", "Fender_L" },
	},
	bonnet = {
		off = { "Body_4" },
		hammered = { "Body_4" },
	},
	grille = {
		removed = { "GrilleBack", "Trim", "Trim_3" },
		["black mesh"] = { "GrilleBack", "Trim", "Trim_3" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "OldConsole", "OldTray", "OldWall" } :: { string }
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
	{ slot = "grille", option = "removed", hide = { "Emblem_Front" } },
	{ slot = "front_bumper", option = "off", hide = { "N_Lip_M", "N_Lip_L", "N_Lip_R" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "N_Lip_L", "N_Lip_R" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "N_Lip_L" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "N_Lip_R" } },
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
			Body = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	bonnet_finish = {
		["satin black"] = {
			Body_4 = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Bonnet_Hammered = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	misc_front = {
		on = {
			Trim = { color = Color3.fromRGB(16, 17, 19), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Trim_3 = { color = Color3.fromRGB(16, 17, 19), material = Enum.Material.SmoothPlastic, transparency = 0 },
			GrilleBack = { color = Color3.fromRGB(16, 17, 19), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	misc_rear = {
		on = {
			Body_12 = { color = Color3.fromRGB(13, 14, 16), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	misc_sides = {
		on = {
			Body_6 = { color = Color3.fromRGB(13, 14, 16), material = Enum.Material.SmoothPlastic, transparency = 0 },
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
-- These body pieces are brake calipers: move them with the wheels.
kit.caliperPieces = { "Trim_12", "Trim_13", "Trim_14", "Trim_15" } :: { string }

-- Stance, drawn only. `bodyLevelM` lifts the body at each axle so that it sits
-- level; heights count from there. `clearanceM`: ground to the lowest piece.
-- `minHeightMm`: the lowest height with every tyre 5 mm off the panels, at up to
-- 38 degrees of steering. 75 numbers: size, then camber, then width.
kit.stance = {
	bodyLevelM = { front = 0.008, rear = -0.02 },
	clearanceM = { front = 0.16, rear = 0.14 },
	wheelRadiusM = 0.3394,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -60, -57, -52, -52, -50, -60, -55, -52, -52, -50, -60, -55, -52, -50, -50, -60, -57, -52, -50, -50, -60, -57, -52, -50, -50, -37, -35, -30, -30, -27, -37, -32, -30, -30, -27, -37, -32, -30, -30, -27, -37, -35, -30, -30, -27, -37, -35, -32, -30, -27, -15, -12, -10, -7, 110, -15, -10, -10, -7, 110, -15, -12, -10, 110, 110, -15, -12, -10, 110, 110, -15, -12, -10, -7, 110 },
				["7-spoke alloy"] = { -65, -60, -57, -55, -55, -65, -62, -57, -55, -55, -65, -60, -57, -55, -52, -65, -62, -57, -55, -52, -67, -60, -57, -55, -52, -42, -40, -37, -35, -32, -42, -40, -35, -32, -32, -42, -40, -35, -32, -32, -42, -40, -35, -35, -32, -45, -40, -35, -35, -32, -20, -17, -15, -12, -10, -20, -17, -15, -12, -10, -22, -17, -15, -12, -10, -22, -17, -15, -12, -10, -20, -17, -15, -12, -10 },
				["multi-spoke"] = { -65, -60, -57, -55, -52, -65, -60, -57, -55, -52, -65, -60, -57, -52, -52, -65, -60, -55, -52, -52, -65, -60, -55, -55, -52, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -20, -15, -12, -10, -7, -20, -15, -12, -10, -7, -20, -17, -12, -10, -7, -20, -15, -12, -10, -7, -20, -15, -12, -10, -7 },
				["twin-spoke"] = { -62, -60, -57, -55, -52, -65, -60, -55, -55, -52, -65, -60, -55, -52, -52, -62, -60, -55, -52, -52, -65, -60, -55, -52, -50, -40, -37, -35, -30, -30, -40, -37, -35, -32, -30, -42, -37, -32, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -20, -15, -12, -10, -7, -17, -15, -12, -10, -7, -17, -15, -12, -10, -7, -20, -15, -12, -10, -7, -20, -15, -12, -10, -7 },
				["deep-dish mesh"] = { -65, -60, -57, -55, -52, -65, -60, -57, -55, -52, -65, -60, -57, -52, -52, -65, -60, -55, -52, -52, -65, -60, -55, -55, -52, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -20, -15, -12, -10, -7, -20, -15, -12, -10, -7, -20, -17, -12, -10, -7, -20, -15, -12, -10, -7, -20, -15, -12, -10, -7 },
				["chrome five-spoke"] = { -62, -60, -57, -55, -52, -65, -60, -55, -55, -52, -65, -60, -55, -52, -52, -62, -60, -55, -52, -52, -65, -60, -55, -52, -50, -40, -37, -35, -30, -30, -40, -37, -35, -32, -30, -42, -37, -32, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -20, -15, -12, -10, -7, -17, -15, -12, -10, -7, -17, -15, -12, -10, -7, -20, -15, -12, -10, -7, -20, -15, -12, -10, -7 },
				["black steel"] = { -67, -62, -60, -57, -55, -67, -62, -60, -55, -55, -67, -62, -60, -57, -55, -67, -62, -60, -57, -55, -70, -62, -60, -57, -55, -45, -40, -37, -35, -35, -45, -40, -37, -35, -32, -45, -40, -37, -35, -32, -45, -40, -37, -35, -32, -47, -40, -37, -35, -32, -22, -17, -15, -12, -10, -22, -20, -15, -12, -10, -22, -20, -15, -12, -12, -22, -20, -17, -12, -12, -25, -20, -15, -12, -12 },
			},
			rear = {
				stock = { -80, -70, -62, -80, -60, -80, -80, -65, -57, -80, -80, -80, -75, -60, -55, -80, -80, -80, -70, -57, -80, -80, -80, -80, -65, -52, -45, -40, -70, -40, -75, -47, -40, -35, -60, -77, -67, -45, -37, -32, -80, -70, -62, -42, -35, -80, -77, -65, -57, -42, -30, -20, -20, -22, -20, -40, -25, -17, -17, -25, -47, -35, -22, -15, -12, -50, -40, -30, -17, -12, -57, -42, -32, -25, -17 },
				["7-spoke alloy"] = { -80, -80, -67, -65, -62, -80, -80, -80, -62, -60, -80, -80, -80, -77, -60, -80, -80, -80, -80, -75, -80, -80, -80, -80, -80, -80, -57, -45, -42, -42, -80, -75, -52, -40, -40, -80, -80, -67, -50, -37, -80, -80, -72, -62, -47, -80, -80, -80, -65, -60, -50, -30, -25, -22, -22, -57, -42, -27, -20, -20, -72, -47, -37, -25, -15, -80, -55, -40, -35, -22, -80, -65, -45, -35, -30 },
				["multi-spoke"] = { -80, -80, -65, -65, -62, -80, -80, -80, -62, -60, -80, -80, -80, -77, -57, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -77, -55, -45, -42, -42, -80, -70, -50, -40, -40, -80, -80, -65, -47, -37, -80, -80, -70, -62, -45, -80, -80, -80, -62, -60, -47, -25, -25, -22, -22, -55, -42, -25, -20, -20, -70, -42, -37, -22, -15, -80, -50, -35, -32, -22, -80, -57, -40, -30, -30 },
				["twin-spoke"] = { -80, -80, -65, -65, -62, -80, -80, -80, -60, -60, -80, -80, -80, -75, -57, -80, -80, -80, -80, -70, -80, -80, -80, -80, -80, -72, -52, -45, -42, -42, -80, -65, -50, -40, -40, -80, -80, -62, -47, -35, -80, -80, -70, -57, -45, -80, -80, -80, -60, -55, -47, -25, -25, -22, -22, -52, -42, -22, -20, -20, -67, -42, -37, -22, -15, -75, -47, -32, -32, -20, -80, -57, -40, -30, -30 },
				["deep-dish mesh"] = { -80, -80, -65, -65, -62, -80, -80, -80, -62, -60, -80, -80, -80, -77, -57, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -77, -55, -45, -42, -42, -80, -70, -50, -40, -40, -80, -80, -65, -47, -37, -80, -80, -70, -62, -45, -80, -80, -80, -62, -60, -47, -25, -25, -22, -22, -55, -42, -25, -20, -20, -70, -42, -37, -22, -15, -80, -50, -35, -32, -22, -80, -57, -40, -30, -30 },
				["chrome five-spoke"] = { -80, -80, -65, -65, -62, -80, -80, -80, -60, -60, -80, -80, -80, -75, -57, -80, -80, -80, -80, -70, -80, -80, -80, -80, -80, -72, -52, -45, -42, -42, -80, -65, -50, -40, -40, -80, -80, -62, -47, -35, -80, -80, -70, -57, -45, -80, -80, -80, -60, -55, -47, -25, -25, -22, -22, -52, -42, -22, -20, -20, -67, -42, -37, -22, -15, -75, -47, -32, -32, -20, -80, -57, -40, -30, -30 },
				["black steel"] = { -80, -80, -72, -65, -62, -80, -80, -80, -67, -60, -80, -80, -80, -80, -62, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -60, -47, -42, -42, -80, -75, -55, -45, -40, -80, -80, -70, -52, -42, -80, -80, -77, -65, -50, -80, -80, -80, -70, -62, -55, -32, -25, -22, -22, -62, -47, -30, -22, -20, -77, -52, -42, -27, -20, -80, -62, -45, -35, -27, -80, -70, -50, -40, -32 },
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
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.1696, 0.4255, 0.4255 }, offsetM = { -0.0099, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.2253, 0.6788, 0.6788 }, offsetM = { -0.0069, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Body_5_CutB = { mesh = "SK_altema_Body_5_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0248, 0.4358, 0.1554 }, offsetM = { 0, 0.4349, -2.2846 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_5_CutB_Edge = { mesh = "SK_altema_Body_5_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0295, 0.3826, 0.0962 }, offsetM = { 0, 0.4074, -2.255 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_5_CutL = { mesh = "SK_altema_Body_5_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.434, 0.4893, 0.6757 }, offsetM = { 0.2046, 0.4616, -2.0244 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_5_CutL_Edge = { mesh = "SK_altema_Body_5_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0322, 0.3824, 0.0931 }, offsetM = { -0.4987, 0.4074, -2.2534 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_5_CutR = { mesh = "SK_altema_Body_5_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.427, 0.4891, 0.6715 }, offsetM = { -0.2011, 0.4615, -2.0265 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_5_CutR_Edge = { mesh = "SK_altema_Body_5_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0321, 0.3824, 0.0951 }, offsetM = { 0.4987, 0.4075, -2.2555 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_CutB = { mesh = "SK_altema_Body_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.209, 0.5237, 0.2438 }, offsetM = { 0, 0.5238, 2.3778 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_CutB_Edge = { mesh = "SK_altema_Body_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.2135, 0.3461, 0.0963 }, offsetM = { 0, 0.6134, 2.4091 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_CutL = { mesh = "SK_altema_Body_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.5258, 0.5382, 0.8776 }, offsetM = { 0.1584, 0.5169, 2.0609 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_CutL_Edge = { mesh = "SK_altema_Body_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.0379, 0.3457, 0.0943 }, offsetM = { -0.5878, 0.6134, 2.4081 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_CutR = { mesh = "SK_altema_Body_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.5268, 0.5382, 0.8818 }, offsetM = { -0.1589, 0.5166, 2.0588 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_CutR_Edge = { mesh = "SK_altema_Body_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0358, 0.3461, 0.0943 }, offsetM = { 0.5888, 0.6134, 2.4101 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Bonnet_Hammered = { mesh = "SK_altema_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.5958, 0.2128, 1.1389 }, offsetM = { 0.0061, 0.903, -1.693 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1229, 0.4832, 0.4832 }, offsetM = { 0.0411, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0179, 0.4307, 0.4319 }, offsetM = { -0.0355, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0614, 0.3031, 0.3153 }, offsetM = { 0.039, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.085, 0.4914, 0.4914 }, offsetM = { -0.0608, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.2273, 0.6788, 0.6788 }, offsetM = { -0.0058, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_altema_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.5979, 0.2119, 1.1241 }, offsetM = { 0.0057, 0.9082, -1.7019 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_altema_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.3061, 0.1104, 0.31 }, offsetM = { 0, 1.0881, 2.1908 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_altema_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.2941, 0.6107, 1.1254 }, offsetM = { -0.7779, 0.6601, -1.4773 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_altema_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.2907, 0.6102, 1.1251 }, offsetM = { 0.7911, 0.6603, -1.4749 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_altema_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 1.8361, 0.496, 0.6468 }, offsetM = { -0.0012, 0.4606, -2.0138 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_altema_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 0.6038, 0.4941, 0.6574 }, offsetM = { 0.6244, 0.46, -2.0143 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_altema_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 1.406, 0.5406, 0.8406 }, offsetM = { -0.2244, 0.5175, 2.0401 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_altema_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 1.8396, 0.5412, 0.8254 }, offsetM = { 0.0066, 0.5176, 2.0421 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_altema_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.2181, 0.2781, 0.8231 }, offsetM = { -0.0019, 1.272, 1.5983 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_altema_Dust_Roof", slot = "dust", option = "on", sizeM = { 1.0817, 0.1207, 1.543 }, offsetM = { 0, 1.4292, 0.47 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_altema_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.4871, 0.433, 0.9991 }, offsetM = { 0.0052, 1.175, -0.7765 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_altema_Dust_Side_L", slot = "dust", option = "on", sizeM = { 1.8501, 0.7669, 3.4176 }, offsetM = { -0.0075, 0.5823, 0.6778 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_altema_Dust_Side_R", slot = "dust", option = "on", sizeM = { 0.539, 0.7668, 3.4146 }, offsetM = { 0.6622, 0.5824, 0.6893 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_altema_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4, 0.828, -1.425 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_altema_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.7773, 0.3964, 0.5636 }, offsetM = { -0.0466, 0.6027, -1.7484 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_altema_E_Battery", slot = "inner", option = "engine", sizeM = { 0.1606, 0.1654, 0.2274 }, offsetM = { -0.5493, 0.7575, -1.8064 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_altema_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.1555, 0.0338, 0.2222 }, offsetM = { -0.5493, 0.828, -1.8064 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_altema_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4, 0.908, -1.45 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Black_engine = { mesh = "SK_altema_E_Black_engine", slot = "inner", option = "engine", sizeM = { 1.0084, 0.1475, 0.5514 }, offsetM = { 0.0342, 0.7941, -1.7626 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_altema_E_Block", slot = "inner", option = "engine", sizeM = { 0.5596, 0.2235, 0.2556 }, offsetM = { 0.0518, 0.6097, -1.6046 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Bolts = { mesh = "SK_altema_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.3868, 0.0159, 0.1228 }, offsetM = { 0, 0.8857, -1.402 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_altema_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.828, -1.34 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4, 0.878, -1.43 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_altema_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.2145, 0.1692, 0.3294 }, offsetM = { 0.5508, 0.7644, -1.8237 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_altema_E_Brace", slot = "brace", option = "bar", sizeM = { 1.426, 0.0524, 0.176 }, offsetM = { 0, 0.9168, -1.3855 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_Clip = { mesh = "SK_altema_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.9049, 0.166, 0.004 }, offsetM = { 0.0563, 0.783, -1.291 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Cover = { mesh = "SK_altema_E_Cover", slot = "inner", option = "engine", sizeM = { 0.5389, 0.0527, 0.2031 }, offsetM = { 0.0518, 0.8235, -1.6595 }, color = Color3.fromRGB(40, 42, 45), material = Enum.Material.Metal },
	E_Dark = { mesh = "SK_altema_E_Dark", slot = "inner", option = "engine", sizeM = { 1.0882, 0.0311, 0.5821 }, offsetM = { 0, 0.3007, -1.6316 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Duct = { mesh = "SK_altema_E_Duct", slot = "inner", option = "engine", sizeM = { 0.3081, 0.2034, 0.3654 }, offsetM = { -0.4024, 0.8123, -1.6712 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_altema_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.21, 0.8137, -1.356 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_altema_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.806, 0.2109, 0.4352 }, offsetM = { 0.1029, 0.7591, -1.8126 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_altema_E_Label", slot = "inner", option = "engine", sizeM = { 0.0933, 0.0099, 0.1071 }, offsetM = { -0.399, 0.827, -1.923 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_altema_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0177, 0.032, 0.1761 }, offsetM = { -0.5855, 0.8442, -1.8078 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Loom = { mesh = "SK_altema_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.3919, 0.1247, 0.0942 }, offsetM = { -0.0001, 0.8633, -1.3457 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_altema_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.9346, 0.0921, 0.417 }, offsetM = { -0.1828, 0.8038, -1.7631 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Manifold = { mesh = "SK_altema_E_Manifold", slot = "inner", option = "engine", sizeM = { 0.5182, 0.1464, 0.2285 }, offsetM = { 0.0518, 0.7622, -1.8052 }, color = Color3.fromRGB(30, 31, 34), material = Enum.Material.SmoothPlastic },
	E_Pad = { mesh = "SK_altema_E_Pad", slot = "inner", option = "firewall", sizeM = { 1.0084, 0.24, 0.022 }, offsetM = { 0.06, 0.788, -1.279 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_altema_E_Paint", slot = "inner", option = "engine", sizeM = { 1.5027, 0.4513, 0.5766 }, offsetM = { 0, 0.6709, -1.5497 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_altema_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.0499, 0.8256, -1.3858 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_altema_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0445, 0.022, 0.0461 }, offsetM = { 0.6218, 0.8087, -1.8201 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_altema_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.0063, 0.0718, 0.044 }, offsetM = { -0.0207, 0.8308, -1.755 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_altema_E_Red", slot = "inner", option = "engine", sizeM = { 0.8814, 0.1154, 0.3806 }, offsetM = { -0.1687, 0.8142, -1.6974 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_altema_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.3058, 0.2353, 0.4436 }, offsetM = { 0, 0.7862, -1.5773 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Steel = { mesh = "SK_altema_E_Steel", slot = "inner", option = "engine", sizeM = { 1.2634, 0.234, 0.6093 }, offsetM = { 0, 0.7955, -1.6792 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_altema_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.5459, 0.671, 0.495 }, offsetM = { 0, 0.6225, -1.0875 }, paint = true, material = Enum.Material.SmoothPlastic },
	Emblem_Front = { mesh = "SK_altema_Emblem_Front", slot = "base", option = "on", sizeM = { 0.104, 0.072, 0.0403 }, offsetM = { 0.007, 0.7172, -2.3111 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	F_Beam = { mesh = "SK_altema_F_Beam", slot = "inner", option = "front", sizeM = { 1.3291, 0.1204, 0.2472 }, offsetM = { 0, 0.4824, -2.1277 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_altema_F_Black", slot = "inner", option = "front", sizeM = { 1.7934, 0.519, 0.3845 }, offsetM = { 0.0065, 0.5, -1.9452 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_altema_F_Bolts", slot = "inner", option = "front", sizeM = { 1.1199, 0.146, 0.2422 }, offsetM = { 0, 0.4824, -2.1201 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_altema_F_Bottle", slot = "inner", option = "front", sizeM = { 0.1521, 0.3011, 0.1834 }, offsetM = { 0.7255, 0.4201, -1.9725 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_altema_F_Cable", slot = "inner", option = "front", sizeM = { 0.575, 0.0351, 0.1549 }, offsetM = { 0.3169, 0.7294, -2.0519 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_altema_F_Clip", slot = "inner", option = "front", sizeM = { 1.7818, 0.1753, 0.296 }, offsetM = { 0.0018, 0.6765, -1.94 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_altema_F_Core", slot = "inner", option = "front", sizeM = { 0.7832, 0.4007, 0.0675 }, offsetM = { 0.016, 0.4793, -2.0626 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_F_CoreBack_v2", slot = "inner", option = "front", sizeM = { 0.684, 0.3782, 0.0041 }, offsetM = { 0, 0.4794, -2.0675 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_altema_F_Foam", slot = "inner", option = "front", sizeM = { 1.2068, 0.0934, 0.1622 }, offsetM = { 0, 0.4834, -2.2174 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_altema_F_Horn", slot = "inner", option = "front", sizeM = { 1.3148, 0.1235, 0.0736 }, offsetM = { 0, 0.4149, -2.0744 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_altema_F_Hose", slot = "inner", option = "front", sizeM = { 1.4985, 0.4711, 0.1252 }, offsetM = { 0.0174, 0.4963, -2.0236 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_altema_F_Loom", slot = "inner", option = "front", sizeM = { 1.3747, 0.3402, 0.1619 }, offsetM = { 0, 0.532, -2.078 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_altema_F_Pipe", slot = "inner", option = "front", sizeM = { 0.1273, 0.434, 0.0871 }, offsetM = { 0.3902, 0.5276, -2.0572 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_altema_F_PlugB", slot = "inner", option = "front", sizeM = { 0.0352, 0.0519, 0.0354 }, offsetM = { 0.7617, 0.2851, -2.0106 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_altema_F_PlugO", slot = "inner", option = "front", sizeM = { 1.3535, 0.2649, 0.0562 }, offsetM = { 0, 0.4622, -2.0769 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_altema_F_PlugY", slot = "inner", option = "front", sizeM = { 1.2312, 0.2037, 0.1395 }, offsetM = { 0, 0.4949, -2.0986 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_altema_F_Primer", slot = "inner", option = "front", sizeM = { 1.6789, 0.0314, 0.2637 }, offsetM = { 0, 0.5969, -1.9242 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_altema_F_Rail", slot = "inner", option = "front", sizeM = { 1.1296, 0.1661, 0.3347 }, offsetM = { 0, 0.4824, -1.8486 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_altema_F_Steel", slot = "inner", option = "front", sizeM = { 1.2178, 0.4031, 0.2019 }, offsetM = { 0, 0.5697, -2.1436 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_altema_F_Tray", slot = "inner", option = "front", sizeM = { 1.3576, 0.0223, 0.6459 }, offsetM = { 0, 0.219, -1.9467 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_altema_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.5642, 0.2016, 1.0967 }, offsetM = { 0.0058, 0.9106, -1.6989 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_altema_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.5667, 0.2, 1.0384 }, offsetM = { 0.0062, 0.9101, -1.6871 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_altema_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.3038, 0.1049, 0.31 }, offsetM = { 0, 1.0889, 2.1905 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_altema_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.3039, 0.1108, 0.3101 }, offsetM = { 0, 1.086, 2.1905 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_altema_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 1.059, 0.0988, 1.5211 }, offsetM = { 0.0002, 1.438, 0.47 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_altema_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 1.0595, 0.0939, 1.4901 }, offsetM = { 0.0006, 1.441, 0.4543 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_altema_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.2688, 0.1713, 0.796 }, offsetM = { -0.0105, 0.9026, -1.7644 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	G_Frame = { mesh = "SK_altema_G_Frame", slot = "grille", option = "black mesh", sizeM = { 1.0302, 0.276, 0.1869 }, offsetM = { 0.0049, 0.6607, -2.1964 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	G_Mesh = { mesh = "SK_altema_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.9776, 0.2447, 0.173 }, offsetM = { 0.0016, 0.6607, -2.2306 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { 0, 0.5218, -2.3677 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { 0, 0.9018, 2.4149 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Blue = { mesh = "SK_altema_M_Blue", slot = "misc_engine", option = "on", sizeM = { 0.0808, 0.077, 0.0536 }, offsetM = { -0.4145, 0.8239, -1.7395 }, color = Color3.fromRGB(40, 42, 45), material = Enum.Material.SmoothPlastic },
	M_Filter = { mesh = "SK_altema_M_Filter", slot = "misc_engine", option = "on", sizeM = { 0.1368, 0.1332, 0.1683 }, offsetM = { -0.4353, 0.841, -1.6123 }, color = Color3.fromRGB(28, 74, 176), material = Enum.Material.Fabric },
	M_Pipe = { mesh = "SK_altema_M_Pipe", slot = "misc_engine", option = "on", sizeM = { 0.24, 0.1534, 0.1756 }, offsetM = { -0.342, 0.7899, -1.7717 }, color = Color3.fromRGB(16, 17, 19), material = Enum.Material.Metal },
	M_Steel = { mesh = "SK_altema_M_Steel", slot = "misc_engine", option = "on", sizeM = { 0.0958, 0.0954, 0.1752 }, offsetM = { -0.4353, 0.8417, -1.6089 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	N_Black_L = { mesh = "SK_altema_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.1384, 0.609, 0.8455 }, offsetM = { -0.806, 0.614, -1.3879 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_altema_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.1384, 0.609, 0.8455 }, offsetM = { 0.806, 0.614, -1.3879 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Boot = { mesh = "SK_altema_N_Boot", slot = "misc_rear", option = "on", sizeM = { 1.17, 0.0758, 0.1884 }, offsetM = { 0, 1.0951, 2.3015 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	N_Lip_L = { mesh = "SK_altema_N_Lip_L", slot = "misc_front", option = "on", sizeM = { 0.3014, 0.0549, 0.2733 }, offsetM = { -0.6387, 0.2197, -2.1626 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	N_Lip_M = { mesh = "SK_altema_N_Lip_M", slot = "misc_front", option = "on", sizeM = { 0.9761, 0.0902, 0.1455 }, offsetM = { 0, 0.2379, -2.3092 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	N_Lip_R = { mesh = "SK_altema_N_Lip_R", slot = "misc_front", option = "on", sizeM = { 0.3014, 0.0549, 0.2733 }, offsetM = { 0.6387, 0.2197, -2.1626 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_altema_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.0908, 0.2457, 0.9342 }, offsetM = { -0.7825, 0.7515, -1.461 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_altema_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.0908, 0.2457, 0.9292 }, offsetM = { 0.7825, 0.7515, -1.4585 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_altema_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.1447, 0.704, 1.0234 }, offsetM = { -0.7671, 0.584, -1.3607 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_altema_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.1447, 0.704, 1.0234 }, offsetM = { 0.7671, 0.584, -1.3607 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_altema_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.022, 0.023, 0.0307 }, offsetM = { -0.8045, 0.7848, -1.411 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_altema_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.022, 0.023, 0.0307 }, offsetM = { 0.8045, 0.7848, -1.411 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Sill = { mesh = "SK_altema_N_Sill", slot = "misc_sides", option = "on", sizeM = { 1.8289, 0.0608, 1.8712 }, offsetM = { 0.0002, 0.1934, 0.0068 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_altema_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1256, 0.5571, 0.868 }, offsetM = { -0.7696, 0.687, -1.3942 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_altema_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1256, 0.5571, 0.868 }, offsetM = { 0.7696, 0.687, -1.3942 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Beam = { mesh = "SK_altema_R_Beam", slot = "inner", option = "rear", sizeM = { 1.2596, 0.1426, 0.1698 }, offsetM = { 0, 0.4849, 2.3129 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_altema_R_Black", slot = "inner", option = "rear", sizeM = { 1.7686, 0.2623, 0.3672 }, offsetM = { -0.0005, 0.6408, 1.9637 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_altema_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.1614, 0.1008, 0.0143 }, offsetM = { 0, 0.4638, 2.2651 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_altema_R_Clip", slot = "inner", option = "rear", sizeM = { 1.6904, 0.0135, 0.019 }, offsetM = { -0.0017, 0.7499, 2.0215 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_altema_R_Foam", slot = "inner", option = "rear", sizeM = { 1.155, 0.0382, 0.0969 }, offsetM = { 0, 0.4808, 2.375 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Foil = { mesh = "SK_altema_R_Foil", slot = "inner", option = "rear", sizeM = { 1.4198, 0.0533, 0.5053 }, offsetM = { 0, 0.3632, 2.0232 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_Hole = { mesh = "SK_altema_R_Hole", slot = "inner", option = "rear", sizeM = { 0.8975, 0.0199, 0.0436 }, offsetM = { 0, 0.4633, 2.3653 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_altema_R_Loom", slot = "inner", option = "rear", sizeM = { 1.3777, 0.394, 0.1691 }, offsetM = { 0, 0.5898, 2.2713 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_altema_R_Panel", slot = "inner", option = "rear", sizeM = { 1.766, 0.5244, 0.548 }, offsetM = { 0, 0.5956, 2.0293 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_altema_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.2778, 0.0433, 0.024 }, offsetM = { 0, 0.6412, 2.2274 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.0249, 0.0229, 0.0205 }, offsetM = { 0.1036, 0.3869, 2.3539 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_R_Rubber_v2", slot = "inner", option = "rear", sizeM = { 0.9493, 0.2577, 0.4271 }, offsetM = { 0, 0.4337, 2.0409 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Seam = { mesh = "SK_altema_R_Seam", slot = "inner", option = "rear", sizeM = { 1.206, 0.15, 0.292 }, offsetM = { 0, 0.3288, 1.94 }, color = Color3.fromRGB(120, 118, 112), material = Enum.Material.Metal },
	R_Sil = { mesh = "SK_altema_R_Sil", slot = "inner", option = "rear", sizeM = { 1.2, 0.1614, 1.3835 }, offsetM = { 0, 0.3206, 1.5759 }, color = Color3.fromRGB(150, 150, 148), material = Enum.Material.Metal },
	R_Steel = { mesh = "SK_altema_R_Steel", slot = "inner", option = "rear", sizeM = { 0.9804, 0.0597, 0.5195 }, offsetM = { 0, 0.3418, 2.0969 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_altema_R_Tub", slot = "inner", option = "rear", sizeM = { 0.7462, 0.1195, 0.7318 }, offsetM = { 0, 0.2966, 1.9394 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_altema_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.3519, 0.1893, 3.0165 }, offsetM = { 0, 0.3216, -0.0113 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_altema_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.2703, 0.0409, 0.3451 }, offsetM = { 0, 0.2986, -1.3022 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Boot = { mesh = "SK_altema_S_Boot", slot = "inner", option = "underbody", sizeM = { 1.284, 0.086, 0.086 }, offsetM = { 0, 0.3405, -1.3895 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	S_Damper = { mesh = "SK_altema_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.2561, 0.358, 2.8973 }, offsetM = { 0, 0.5443, 0.0072 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { mesh = "SK_altema_S_Rod", slot = "inner", option = "underbody", sizeM = { 1.1729, 0.1856, 2.8048 }, offsetM = { 0, 0.631, 0.0091 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Shaft = { mesh = "SK_altema_S_Shaft", slot = "inner", option = "underbody", sizeM = { 1.3095, 0.0304, 0.0394 }, offsetM = { 0, 0.3421, -1.3944 }, color = Color3.fromRGB(96, 92, 86), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_altema_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.2512, 0.2305, 2.8906 }, offsetM = { 0.0018, 0.5997, 0.008 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	Trim_5_CutB = { mesh = "SK_altema_Trim_5_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 0.9701, 0.1915, 0.231 }, offsetM = { 0.0047, 0.3226, -2.2349 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_5_CutL = { mesh = "SK_altema_Trim_5_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.304, 0.1946, 0.3393 }, offsetM = { 0.1717, 0.3242, -2.1808 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_5_CutR = { mesh = "SK_altema_Trim_5_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.3047, 0.1943, 0.3353 }, offsetM = { -0.1626, 0.324, -2.1827 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_7_CutB = { mesh = "SK_altema_Trim_7_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1435, 0.2156, 0.7011 }, offsetM = { 0, 0.3443, 2.1571 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_7_CutL = { mesh = "SK_altema_Trim_7_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.3098, 0.2156, 0.7011 }, offsetM = { 0.0831, 0.3443, 2.1571 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_7_CutR = { mesh = "SK_altema_Trim_7_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.3142, 0.2156, 0.7012 }, offsetM = { -0.0854, 0.3443, 2.1571 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	U_Clip = { mesh = "SK_altema_U_Clip", slot = "inner", option = "underbody", sizeM = { 1.6488, 0.3534, 3.5119 }, offsetM = { 0, 0.6113, 0.0229 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	U_Liner_F = { mesh = "SK_altema_U_Liner_F", slot = "inner", option = "underbody", sizeM = { 1.7648, 0.5402, 0.7149 }, offsetM = { 0, 0.5013, -1.3822 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Liner_R = { mesh = "SK_altema_U_Liner_R", slot = "inner", option = "underbody", sizeM = { 1.7648, 0.5541, 2.9379 }, offsetM = { 0, 0.5119, 0.3312 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Pan = { mesh = "SK_altema_U_Pan", slot = "inner", option = "underbody", sizeM = { 1.663, 0.1581, 3.9074 }, offsetM = { 0, 0.286, 0.2868 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Pipe = { mesh = "SK_altema_U_Pipe", slot = "inner", option = "underbody", sizeM = { 0.1785, 0.1126, 1.8273 }, offsetM = { 0.0323, 0.186, -0.2834 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	U_Rail = { mesh = "SK_altema_U_Rail", slot = "inner", option = "underbody", sizeM = { 1.4971, 0.1616, 3.517 }, offsetM = { 0, 0.2449, 0.1523 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Tank = { mesh = "SK_altema_U_Tank", slot = "inner", option = "underbody", sizeM = { 0.988, 0.0716, 0.418 }, offsetM = { 0, 0.2116, 0.8131 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	V_Bolts = { mesh = "SK_V_Bolts", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0143, 0.1151, 0.1226 }, offsetM = { -0.0558, -0.0053, 0 }, color = Color3.fromRGB(60, 62, 65), material = Enum.Material.Metal },
	V_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0614, 0.3031, 0.3153 }, offsetM = { 0.0159, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	V_Rim = { mesh = "SK_V_Rim", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.1915, 0.5201, 0.5201 }, offsetM = { -0.002, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	V_Tyre = { mesh = "SK_V_Tyre", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.2261, 0.6788, 0.6788 }, offsetM = { -0.0064, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Disc_Alloy7 = { mesh = "SK_D_Disc", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.0614, 0.3031, 0.3153 }, offsetM = { -0.0425, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi18 = { mesh = "SK_D_Disc", slot = "wheels", option = "multi-spoke", sizeM = { 0.0614, 0.3031, 0.3153 }, offsetM = { -0.0406, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi19 = { mesh = "SK_D_Disc", slot = "wheels", option = "twin-spoke", sizeM = { 0.0614, 0.3031, 0.3153 }, offsetM = { -0.0412, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { mesh = "SK_W_Rim_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.1904, 0.4259, 0.4259 }, offsetM = { -0.0047, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	W_Rim_Multi18 = { mesh = "SK_W_Rim_Multi18", slot = "wheels", option = "multi-spoke", sizeM = { 0.1945, 0.4771, 0.4771 }, offsetM = { -0.0048, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Rim_Multi19 = { mesh = "SK_W_Rim_Multi19", slot = "wheels", option = "twin-spoke", sizeM = { 0.1945, 0.5037, 0.5037 }, offsetM = { -0.0054, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Tyre_16_Alloy7 = { mesh = "SK_W_Tyre_16_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.2235, 0.6788, 0.6788 }, offsetM = { -0.0077, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_18_Multi18 = { mesh = "SK_D_Tyre", slot = "wheels", option = "multi-spoke", sizeM = { 0.2273, 0.6788, 0.6788 }, offsetM = { -0.0058, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_19_Multi19 = { mesh = "SK_V_Tyre", slot = "wheels", option = "twin-spoke", sizeM = { 0.2261, 0.6788, 0.6788 }, offsetM = { -0.0064, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	B_Backing = { mesh = "SK_B_Backing", slot = "wheels", option = "black steel", sizeM = { 0.0244, 0.3827, 0.3827 }, offsetM = { -0.0314, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.0829, 0.2582, 0.1748 }, offsetM = { -0.0527, -0.0644, 0.0183 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0778, 0.409, 0.409 }, offsetM = { -0.0081, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	Body_3_Rest = { mesh = "SK_altema_Body_3_Rest", slot = "split", option = "Body_3", sizeM = { 0.3143, 0.7038, 1.1653 }, offsetM = { 0.7739, 0.7073, -1.4537 }, like = "Body_3", store = true },
	Fender_L = { mesh = "SK_altema_Fender_L", slot = "split", option = "Body_3", sizeM = { 0.3177, 0.7038, 1.1646 }, offsetM = { -0.7608, 0.7071, -1.4571 }, like = "Body_3", store = true },
	GrilleBack = { mesh = "SK_altema_GrilleBack", slot = "split", option = "Interior_12", sizeM = { 1.0162, 0.2718, 0.3288 }, offsetM = { 0.0077, 0.6586, -2.1774 }, like = "Interior_12", store = true },
	Interior_12_Rest = { mesh = "SK_altema_Interior_12_Rest", slot = "split", option = "Interior_12", sizeM = { 1.6435, 1.0844, 3.7152 }, offsetM = { -0.0022, 0.8626, 0.5208 }, like = "Interior_12", store = true },
	OldTray = { mesh = "SK_altema_OldTray", slot = "split", option = "Interior_12", sizeM = { 1.8362, 0.5189, 4.7022 }, offsetM = { -0.001, 0.4957, 0.0992 }, like = "Interior_12", store = true },
	Interior_3_Rest = { mesh = "SK_altema_Interior_3_Rest", slot = "split", option = "Interior_3", sizeM = { 1.5536, 1.1398, 3.1804 }, offsetM = { 0.0155, 0.8844, 0.4135 }, like = "Interior_3", store = true },
	OldWall = { mesh = "SK_altema_OldWall", slot = "split", option = "Interior_3", sizeM = { 1.1327, 0.4608, 0.1213 }, offsetM = { 0.0251, 0.7119, -1.2514 }, like = "Interior_3", store = true },
	Tub = { mesh = "SK_altema_Tub", slot = "split", option = "Interior_3", sizeM = { 1.5617, 0.6697, 1.8277 }, offsetM = { 0.0216, 0.6533, -0.3709 }, like = "Interior_3", store = true },
	Interior_9_Rest = { mesh = "SK_altema_Interior_9_Rest", slot = "split", option = "Interior_9", sizeM = { 0.4163, 0.4148, 1.2614 }, offsetM = { -0.029, 0.5302, -0.4004 }, like = "Interior_9", store = true },
	OldConsole = { mesh = "SK_altema_OldConsole", slot = "split", option = "Interior_9", sizeM = { 0.4178, 0.4952, 0.6701 }, offsetM = { -0.0386, 0.5692, -1.2101 }, like = "Interior_9", store = true },
} :: { [string]: Piece }

return kit
