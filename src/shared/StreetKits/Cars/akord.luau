--!strict
-- akord: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "akord"
kit.theme = "Street show"

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Mesh and chin lip", what = "Black mesh grille in a chrome frame and a deep black chin lip.", hides = {}, sets = { grille = "black mesh" } },
	misc_rear = { name = "Rear chin lip", what = "Black lip along the bottom of the rear bumper.", hides = {}, sets = {  } },
	misc_sides = { name = "Painted skirts", what = "Side skirts in body colour.", hides = {}, sets = {  } },
	misc_engine = { name = "Polished bay", what = "Polished plate, strut caps and pipe with a red filter.", hides = { "E_Duct" }, sets = {  } },
} :: { [string]: { name: string, what: string, hides: { string }, sets: { [string]: string } } }

-- Options that need the OPTIONAL file (edited copies of this car's own meshes).
kit.needsEdited = {
	front_bumper = { "both corners cut", "left corner cut", "off", "right corner cut" },
	rear_bumper = { "both corners cut", "left corner cut", "off", "right corner cut" },
	fenders = { "both off", "left off", "right off" },
	bonnet = { "hammered" },
	grille = { "black mesh", "removed" },
	bumper_finish = { "unpainted black" },
	misc_front = { "on" },
} :: { [string]: { string } }

-- One mesh of the store car cut into several, so that a panel in it can come
-- off. Swap the store piece for all its parts, then hide or recolour a part.
kit.splits = {
	Body_9 = { "Body_9_Rest", "Fender_L", "Fender_R", "FrontBumper_Inner", "GrilleTopStrip", "RearBumper" },
	Chrome_8 = { "Chrome_8_Rest", "FogRings" },
	Trim_6 = { "FrontInserts", "GrilleFrame", "MakerBadge", "Trim_6_Rest" },
	Underbody = { "OldTray", "Underbody_Rest" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "Body_11", "Chrome_7", "FogRings", "FrontBumper_Inner", "FrontInserts" },
		["left corner cut"] = { "Body_11", "Chrome_7", "FogRings", "FrontBumper_Inner", "FrontInserts" },
		["right corner cut"] = { "Body_11", "Chrome_7", "FogRings", "FrontBumper_Inner", "FrontInserts" },
		["both corners cut"] = { "Body_11", "Chrome_7", "FogRings", "FrontBumper_Inner", "FrontInserts" },
	},
	rear_bumper = {
		off = { "RearBumper" },
		["left corner cut"] = { "RearBumper" },
		["right corner cut"] = { "RearBumper" },
		["both corners cut"] = { "RearBumper" },
	},
	fenders = {
		["left off"] = { "Fender_L" },
		["right off"] = { "Fender_R" },
		["both off"] = { "Fender_L", "Fender_R" },
	},
	bonnet = {
		off = { "Body_13" },
		hammered = { "Body_13" },
	},
	grille = {
		removed = { "Chrome_6", "GrilleFrame", "GrilleTopStrip" },
		["black mesh"] = { "Chrome_6", "GrilleFrame", "GrilleTopStrip" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "Interior_32", "OldTray", "Trim_9" } :: { string }
-- Maker's badges: always off, if the OPTIONAL file is in.
kit.logoHides = { "MakerBadge" } :: { string }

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
	{ slot = "front_bumper", option = "off", hide = { "A_Lip_M", "A_Lip_L", "A_Lip_R" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "A_Lip_L", "A_Lip_R" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "A_Lip_L" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "A_Lip_R" } },
	{ slot = "rear_bumper", option = "off", hide = { "A_LipR_M", "A_LipR_L", "A_LipR_R" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "A_LipR_L", "A_LipR_R" } },
	{ slot = "rear_bumper", option = "left corner cut", hide = { "A_LipR_L" } },
	{ slot = "rear_bumper", option = "right corner cut", hide = { "A_LipR_R" } },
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
			Body_11 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_11_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_11_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_11_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			FrontBumper_Inner = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			FrontBumper_Inner_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			FrontBumper_Inner_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			FrontBumper_Inner_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			RearBumper = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			RearBumper_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			RearBumper_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			RearBumper_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	bonnet_finish = {
		["satin black"] = {
			Body_13 = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Bonnet_Hammered = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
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
	bodyLevelM = { front = 0, rear = -0.015 },
	clearanceM = { front = 0.123, rear = 0.14 },
	wheelRadiusM = 0.3394,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -80, -80, -72, -67, -65, -80, -80, -75, -67, -65, -80, -80, -75, -67, -65, -80, -80, -75, -67, -65, -80, -80, -77, -70, -65, -62, -55, -50, -45, -42, -62, -57, -52, -45, -42, -65, -57, -50, -47, -42, -67, -60, -52, -47, -42, -70, -62, -55, -47, -42, -40, -32, -27, -25, -22, -40, -32, -27, -25, -20, -40, -32, -30, -25, -20, -42, -35, -30, -25, -20, -45, -40, -32, -25, -20 },
				["7-spoke alloy"] = { -80, -80, -80, -75, -70, -80, -80, -80, -75, -70, -80, -80, -80, -75, -70, -80, -80, -80, -75, -70, -80, -80, -80, -77, -70, -70, -65, -57, -52, -47, -72, -62, -57, -52, -47, -72, -65, -57, -52, -47, -77, -67, -60, -52, -47, -80, -70, -62, -55, -50, -47, -40, -35, -30, -27, -47, -40, -35, -30, -27, -50, -42, -35, -30, -25, -52, -42, -37, -30, -25, -55, -47, -40, -32, -27 },
				["multi-spoke"] = { -80, -80, -77, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -72, -70, -80, -80, -80, -77, -70, -70, -62, -55, -50, -47, -70, -62, -57, -52, -45, -72, -65, -55, -52, -47, -75, -65, -57, -52, -47, -77, -70, -60, -55, -47, -47, -40, -32, -27, -25, -45, -40, -32, -30, -25, -47, -40, -35, -30, -25, -50, -42, -35, -30, -25, -52, -45, -37, -30, -25 },
				["twin-spoke"] = { -80, -80, -77, -72, -67, -80, -80, -77, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -75, -70, -67, -62, -55, -50, -47, -67, -62, -55, -50, -45, -72, -62, -55, -50, -45, -75, -65, -57, -50, -47, -77, -67, -60, -52, -47, -45, -37, -32, -27, -25, -45, -40, -32, -27, -22, -45, -37, -32, -27, -22, -47, -40, -35, -27, -25, -52, -42, -37, -30, -25 },
				["deep-dish mesh"] = { -80, -80, -77, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -72, -70, -80, -80, -80, -77, -70, -70, -62, -55, -50, -47, -70, -62, -57, -52, -45, -72, -65, -55, -52, -47, -75, -65, -57, -52, -47, -77, -70, -60, -55, -47, -47, -40, -32, -27, -25, -45, -40, -32, -30, -25, -47, -40, -35, -30, -25, -50, -42, -35, -30, -25, -52, -45, -37, -30, -25 },
				["chrome five-spoke"] = { -80, -80, -77, -72, -67, -80, -80, -77, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -72, -67, -80, -80, -80, -75, -70, -67, -62, -55, -50, -47, -67, -62, -55, -50, -45, -72, -62, -55, -50, -45, -75, -65, -57, -50, -47, -77, -67, -60, -52, -47, -45, -37, -32, -27, -25, -45, -40, -32, -27, -22, -45, -37, -32, -27, -22, -47, -40, -35, -27, -25, -52, -42, -37, -30, -25 },
				["black steel"] = { -80, -80, -80, -75, -70, -80, -80, -80, -75, -70, -80, -80, -80, -75, -72, -80, -80, -80, -77, -72, -80, -80, -80, -80, -75, -72, -65, -60, -55, -50, -75, -65, -57, -55, -50, -77, -67, -60, -55, -50, -80, -72, -62, -55, -50, -80, -75, -67, -57, -52, -50, -42, -37, -32, -27, -50, -42, -37, -32, -27, -52, -45, -37, -32, -27, -55, -47, -40, -32, -27, -57, -50, -42, -35, -30 },
			},
			rear = {
				stock = { -67, -65, -65, -65, -65, -62, -62, -62, -62, -62, -65, -60, -60, -60, -60, -80, -62, -57, -57, -57, -80, -80, -60, -55, -55, -47, -45, -45, -45, -45, -42, -42, -40, -40, -40, -45, -37, -37, -37, -37, -55, -42, -35, -35, -35, -70, -52, -40, -35, -35, -27, -25, -25, -25, -25, -20, -20, -20, -20, -22, -20, -17, -17, -17, -17, -25, -20, -12, -15, -12, -40, -25, -17, -12, -12 },
				["7-spoke alloy"] = { -67, -67, -67, -67, -67, -70, -65, -65, -65, -65, -80, -67, -62, -62, -62, -80, -80, -65, -60, -60, -80, -80, -80, -62, -57, -47, -47, -47, -47, -47, -47, -45, -45, -45, -45, -60, -42, -40, -42, -40, -77, -57, -42, -37, -40, -80, -72, -55, -40, -37, -27, -27, -27, -27, -27, -25, -22, -22, -25, -22, -32, -22, -20, -20, -20, -50, -30, -20, -17, -17, -65, -45, -30, -17, -15 },
				["multi-spoke"] = { -67, -67, -67, -67, -67, -70, -65, -65, -65, -65, -80, -65, -60, -62, -62, -80, -80, -65, -57, -60, -80, -80, -80, -62, -57, -47, -47, -47, -47, -47, -45, -45, -45, -45, -45, -60, -40, -40, -40, -40, -72, -57, -40, -37, -37, -80, -70, -55, -40, -35, -27, -27, -27, -27, -27, -25, -22, -22, -25, -22, -30, -20, -20, -20, -20, -45, -30, -17, -17, -17, -62, -42, -27, -15, -15 },
				["twin-spoke"] = { -67, -67, -67, -67, -67, -67, -65, -65, -65, -65, -80, -65, -60, -62, -62, -80, -80, -62, -57, -57, -80, -80, -75, -62, -57, -47, -47, -47, -47, -47, -45, -45, -45, -45, -45, -57, -40, -40, -40, -40, -70, -55, -40, -37, -37, -80, -65, -52, -37, -35, -27, -27, -27, -27, -27, -22, -22, -22, -22, -22, -30, -20, -20, -20, -20, -42, -27, -15, -17, -17, -57, -40, -27, -15, -15 },
				["deep-dish mesh"] = { -67, -67, -67, -67, -67, -70, -65, -65, -65, -65, -80, -65, -60, -62, -62, -80, -80, -65, -57, -60, -80, -80, -80, -62, -57, -47, -47, -47, -47, -47, -45, -45, -45, -45, -45, -60, -40, -40, -40, -40, -72, -57, -40, -37, -37, -80, -70, -55, -40, -35, -27, -27, -27, -27, -27, -25, -22, -22, -25, -22, -30, -20, -20, -20, -20, -45, -30, -17, -17, -17, -62, -42, -27, -15, -15 },
				["chrome five-spoke"] = { -67, -67, -67, -67, -67, -67, -65, -65, -65, -65, -80, -65, -60, -62, -62, -80, -80, -62, -57, -57, -80, -80, -75, -62, -57, -47, -47, -47, -47, -47, -45, -45, -45, -45, -45, -57, -40, -40, -40, -40, -70, -55, -40, -37, -37, -80, -65, -52, -37, -35, -27, -27, -27, -27, -27, -22, -22, -22, -22, -22, -30, -20, -20, -20, -20, -42, -27, -15, -17, -17, -57, -40, -27, -15, -15 },
				["black steel"] = { -70, -67, -67, -67, -67, -75, -65, -65, -65, -65, -80, -70, -62, -62, -62, -80, -80, -67, -60, -60, -80, -80, -80, -67, -60, -47, -47, -47, -47, -47, -50, -42, -42, -45, -42, -62, -47, -42, -40, -42, -77, -60, -45, -40, -40, -80, -72, -57, -45, -37, -27, -27, -25, -25, -27, -27, -22, -22, -22, -22, -35, -25, -20, -20, -20, -50, -35, -22, -17, -17, -67, -47, -32, -22, -17 },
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
	A_Lip_L = { mesh = "SK_akord_A_Lip_L", slot = "misc_front", option = "on", sizeM = { 0.3056, 0.0743, 0.3169 }, offsetM = { -0.6539, 0.2696, -2.2102 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	A_Lip_M = { mesh = "SK_akord_A_Lip_M", slot = "misc_front", option = "on", sizeM = { 1.0021, 0.0739, 0.1605 }, offsetM = { 0, 0.2821, -2.3761 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	A_Lip_R = { mesh = "SK_akord_A_Lip_R", slot = "misc_front", option = "on", sizeM = { 0.3056, 0.0743, 0.3169 }, offsetM = { 0.6539, 0.2696, -2.2102 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	A_LipR_L = { mesh = "SK_akord_A_LipR_L", slot = "misc_rear", option = "on", sizeM = { 0.1649, 0.0426, 0.118 }, offsetM = { -0.6047, 0.387, 2.4105 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	A_LipR_M = { mesh = "SK_akord_A_LipR_M", slot = "misc_rear", option = "on", sizeM = { 1.0446, 0.0751, 0.134 }, offsetM = { 0, 0.3704, 2.4894 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	A_LipR_R = { mesh = "SK_akord_A_LipR_R", slot = "misc_rear", option = "on", sizeM = { 0.1649, 0.0426, 0.118 }, offsetM = { 0.6047, 0.387, 2.4105 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	A_Skirt = { mesh = "SK_akord_A_Skirt", slot = "misc_sides", option = "on", sizeM = { 1.7855, 0.076, 1.8952 }, offsetM = { -0.001, 0.1918, 0.0068 }, paint = true, material = Enum.Material.SmoothPlastic },
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.1696, 0.4255, 0.4255 }, offsetM = { -0.0099, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.2253, 0.6788, 0.6788 }, offsetM = { -0.0069, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Body_11_CutB = { mesh = "SK_akord_Body_11_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0614, 0.4721, 0.2373 }, offsetM = { 0, 0.5155, -2.308 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutL = { mesh = "SK_akord_Body_11_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4793, 0.5318, 0.7455 }, offsetM = { 0.209, 0.4872, -2.0539 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutR = { mesh = "SK_akord_Body_11_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4813, 0.5318, 0.7455 }, offsetM = { -0.21, 0.4872, -2.0539 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Bonnet_Hammered = { mesh = "SK_akord_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.538, 0.2548, 1.267 }, offsetM = { 0, 0.8702, -1.6705 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1229, 0.4832, 0.4832 }, offsetM = { 0.0411, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0179, 0.4307, 0.4319 }, offsetM = { -0.0355, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0614, 0.3031, 0.3153 }, offsetM = { 0.039, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.085, 0.4914, 0.4914 }, offsetM = { -0.0608, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.2273, 0.6788, 0.6788 }, offsetM = { -0.0058, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_akord_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.5351, 0.2434, 1.269 }, offsetM = { -0.0018, 0.8811, -1.6725 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_akord_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.241, 0.0663, 0.3704 }, offsetM = { 0, 1.0909, 2.1605 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_akord_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.3977, 0.6819, 1.3184 }, offsetM = { -0.7646, 0.6256, -1.5187 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_akord_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.4064, 0.6817, 1.3183 }, offsetM = { 0.7583, 0.6257, -1.5186 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_akord_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 0.6011, 0.528, 0.715 }, offsetM = { -0.6553, 0.4876, -2.0401 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_akord_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 0.6009, 0.5274, 0.715 }, offsetM = { 0.6536, 0.4875, -2.0401 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_akord_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 0.4712, 0.523, 0.8095 }, offsetM = { -0.7138, 0.5249, 2.0907 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_akord_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 0.4675, 0.5214, 0.8195 }, offsetM = { 0.7157, 0.5256, 2.0855 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_akord_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.2827, 0.3228, 0.8207 }, offsetM = { -0.0011, 1.2589, 1.5455 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_akord_Dust_Roof", slot = "dust", option = "on", sizeM = { 1.1437, 0.1169, 1.4631 }, offsetM = { 0, 1.4276, 0.4499 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_akord_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.5221, 0.4139, 0.8409 }, offsetM = { -0.001, 1.1744, -0.696 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_akord_Dust_Side_L", slot = "dust", option = "on", sizeM = { 0.593, 0.7766, 3.4036 }, offsetM = { -0.76, 0.5786, 0.6945 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_akord_Dust_Side_R", slot = "dust", option = "on", sizeM = { 0.593, 0.7766, 3.4034 }, offsetM = { 0.7581, 0.5786, 0.6945 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_akord_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4, 0.8303, -1.33 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_akord_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.7968, 0.412, 0.6155 }, offsetM = { -0.0478, 0.6439, -1.7675 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_akord_E_Battery", slot = "inner", option = "engine", sizeM = { 0.1647, 0.1626, 0.2334 }, offsetM = { -0.5631, 0.7657, -1.8283 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_akord_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.1594, 0.049, 0.228 }, offsetM = { -0.5631, 0.8263, -1.8283 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_akord_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4, 0.9103, -1.355 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Black_engine = { mesh = "SK_akord_E_Black_engine", slot = "inner", option = "engine", sizeM = { 1.0337, 0.137, 0.5983 }, offsetM = { 0.0351, 0.7925, -1.7847 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_akord_E_Block", slot = "inner", option = "engine", sizeM = { 0.5737, 0.2064, 0.2676 }, offsetM = { 0.0531, 0.6282, -1.6274 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Bolts = { mesh = "SK_akord_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.4217, 0.0185, 0.1228 }, offsetM = { 0, 0.8612, -1.414 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_akord_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.8303, -1.245 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4, 0.8803, -1.335 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_akord_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.2199, 0.1459, 0.3352 }, offsetM = { 0.5647, 0.7702, -1.8471 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_akord_E_Brace", slot = "brace", option = "bar", sizeM = { 1.4619, 0.0685, 0.176 }, offsetM = { 0, 0.8977, -1.3975 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_Clip = { mesh = "SK_akord_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.9323, 0.166, 0.004 }, offsetM = { 0.0562, 0.7853, -1.196 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Dark = { mesh = "SK_akord_E_Dark", slot = "inner", option = "engine", sizeM = { 1.1156, 0.029, 0.5955 }, offsetM = { 0, 0.3412, -1.6502 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Duct = { mesh = "SK_akord_E_Duct", slot = "inner", option = "engine", sizeM = { 0.3193, 0.1237, 0.2997 }, offsetM = { -0.4107, 0.8429, -1.6529 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_akord_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.21, 0.8159, -1.261 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_akord_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.8263, 0.1745, 0.4574 }, offsetM = { 0.1054, 0.7553, -1.8423 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_akord_E_Label", slot = "inner", option = "engine", sizeM = { 0.0956, 0.0152, 0.1095 }, offsetM = { -0.409, 0.8231, -1.9547 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_akord_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0182, 0.0264, 0.1791 }, offsetM = { -0.6003, 0.8265, -1.8269 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Loom = { mesh = "SK_akord_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.4381, 0.1247, 0.0942 }, offsetM = { -0.0001, 0.8656, -1.2507 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_akord_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.9354, 0.0673, 0.5408 }, offsetM = { -0.1987, 0.8168, -1.7216 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Pad = { mesh = "SK_akord_E_Pad", slot = "inner", option = "firewall", sizeM = { 1.0395, 0.24, 0.022 }, offsetM = { 0.06, 0.7903, -1.184 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_akord_E_Paint", slot = "inner", option = "engine", sizeM = { 1.5405, 0.4129, 0.68 }, offsetM = { 0, 0.6687, -1.51 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_akord_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.0499, 0.8279, -1.2908 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_akord_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0456, 0.0322, 0.0468 }, offsetM = { 0.6375, 0.8124, -1.8388 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_akord_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.0064, 0.0657, 0.0463 }, offsetM = { -0.0212, 0.8337, -1.7861 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_akord_E_Red", slot = "inner", option = "engine", sizeM = { 0.8584, 0.101, 0.2952 }, offsetM = { -0.1955, 0.8144, -1.7681 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_akord_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.3387, 0.1957, 0.4597 }, offsetM = { 0, 0.7818, -1.5974 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Silver = { mesh = "SK_akord_E_Silver", slot = "inner", option = "engine", sizeM = { 0.4887, 0.0476, 0.2247 }, offsetM = { 0.0531, 0.8382, -1.6861 }, color = Color3.fromRGB(172, 175, 180), material = Enum.Material.Metal },
	E_Steel = { mesh = "SK_akord_E_Steel", slot = "inner", option = "engine", sizeM = { 1.2952, 0.2045, 0.6418 }, offsetM = { 0, 0.7953, -1.7074 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_akord_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.592, 0.6222, 0.43 }, offsetM = { 0, 0.6442, -1.025 }, paint = true, material = Enum.Material.SmoothPlastic },
	Emblem_Front = { mesh = "SK_akord_Emblem_Front", slot = "base", option = "on", sizeM = { 0.116, 0.084, 0.0221 }, offsetM = { 0, 0.6698, -2.3397 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	F_Beam = { mesh = "SK_akord_F_Beam", slot = "inner", option = "front", sizeM = { 1.3625, 0.1123, 0.2738 }, offsetM = { 0, 0.5105, -2.1722 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_akord_F_Black", slot = "inner", option = "front", sizeM = { 1.8329, 0.5121, 0.4343 }, offsetM = { -0.001, 0.5411, -1.9721 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_akord_F_Bolts", slot = "inner", option = "front", sizeM = { 1.1481, 0.1361, 0.2667 }, offsetM = { 0, 0.5105, -2.1635 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_akord_F_Bottle", slot = "inner", option = "front", sizeM = { 0.1559, 0.2806, 0.186 }, offsetM = { 0.7437, 0.4524, -1.9885 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_akord_F_Cable", slot = "inner", option = "front", sizeM = { 0.5894, 0.0371, 0.1836 }, offsetM = { 0.3249, 0.731, -2.0876 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_akord_F_Clip", slot = "inner", option = "front", sizeM = { 1.8091, 0.151, 0.3342 }, offsetM = { -0.001, 0.6853, -1.9601 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_akord_F_Core", slot = "inner", option = "front", sizeM = { 0.8029, 0.3675, 0.0299 }, offsetM = { 0.0164, 0.5046, -2.1166 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_F_CoreBack", slot = "inner", option = "front", sizeM = { 0.7012, 0.3475, 0.0043 }, offsetM = { 0, 0.5052, -2.1102 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_akord_F_Foam", slot = "inner", option = "front", sizeM = { 1.2371, 0.0871, 0.1964 }, offsetM = { 0, 0.5115, -2.2587 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_akord_F_Horn", slot = "inner", option = "front", sizeM = { 1.3479, 0.1151, 0.075 }, offsetM = { 0, 0.4476, -2.0972 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_akord_F_Hose", slot = "inner", option = "front", sizeM = { 1.5362, 0.4273, 0.1347 }, offsetM = { 0.0178, 0.5176, -2.0415 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_akord_F_Loom", slot = "inner", option = "front", sizeM = { 1.4093, 0.3056, 0.1903 }, offsetM = { 0, 0.551, -2.1163 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_akord_F_Pipe", slot = "inner", option = "front", sizeM = { 0.1305, 0.3978, 0.0888 }, offsetM = { 0.4, 0.5493, -2.0912 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_akord_F_PlugB", slot = "inner", option = "front", sizeM = { 0.0361, 0.0484, 0.0348 }, offsetM = { 0.7809, 0.3266, -2.0117 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_akord_F_PlugO", slot = "inner", option = "front", sizeM = { 1.3875, 0.2469, 0.0553 }, offsetM = { 0, 0.4917, -2.0987 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_akord_F_PlugY", slot = "inner", option = "front", sizeM = { 1.2622, 0.1898, 0.1703 }, offsetM = { 0, 0.5222, -2.136 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_akord_F_Primer", slot = "inner", option = "front", sizeM = { 1.7211, 0.0297, 0.283 }, offsetM = { 0, 0.6174, -1.9373 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_akord_F_Rail", slot = "inner", option = "front", sizeM = { 1.1581, 0.1548, 0.3426 }, offsetM = { 0, 0.5105, -1.8737 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_akord_F_Steel", slot = "inner", option = "front", sizeM = { 1.2484, 0.3585, 0.2294 }, offsetM = { 0, 0.5833, -2.1806 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_akord_F_Tray", slot = "inner", option = "front", sizeM = { 1.3918, 0.0234, 0.6802 }, offsetM = { 0, 0.2637, -1.9883 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_akord_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.4972, 0.2324, 1.232 }, offsetM = { -0.0005, 0.8839, -1.6736 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_akord_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.4724, 0.2304, 1.1581 }, offsetM = { 0.0022, 0.8849, -1.6614 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_akord_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.2405, 0.0649, 0.37 }, offsetM = { 0, 1.0896, 2.1603 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_akord_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.2406, 0.0661, 0.3702 }, offsetM = { 0, 1.0889, 2.1603 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_akord_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 1.1196, 0.0934, 1.4419 }, offsetM = { 0, 1.4373, 0.4499 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_akord_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 1.1208, 0.0933, 1.416 }, offsetM = { 0, 1.4374, 0.437 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_akord_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.2292, 0.1983, 1.0762 }, offsetM = { -0.01, 0.9037, -1.6519 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	FrontBumper_Inner_CutB = { mesh = "SK_akord_FrontBumper_Inner_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0576, 0.1823, 0.3299 }, offsetM = { 0, 0.3507, -2.2575 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	FrontBumper_Inner_CutL = { mesh = "SK_akord_FrontBumper_Inner_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4774, 0.4187, 0.7387 }, offsetM = { 0.2099, 0.4284, -2.0531 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	FrontBumper_Inner_CutR = { mesh = "SK_akord_FrontBumper_Inner_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4794, 0.4187, 0.7387 }, offsetM = { -0.2109, 0.4284, -2.0531 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	FrontInserts_CutB = { mesh = "SK_akord_FrontInserts_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0504, 0.2347, 0.2552 }, offsetM = { -0.0003, 0.3276, -2.289 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	FrontInserts_CutL = { mesh = "SK_akord_FrontInserts_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.0566, 0.2347, 0.2557 }, offsetM = { 0.0028, 0.3276, -2.2888 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	FrontInserts_CutR = { mesh = "SK_akord_FrontInserts_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.0581, 0.2347, 0.2557 }, offsetM = { -0.0041, 0.3276, -2.2888 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	G_Frame = { mesh = "SK_akord_G_Frame", slot = "grille", option = "black mesh", sizeM = { 0.904, 0.2, 0.1859 }, offsetM = { 0, 0.6531, -2.3017 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	G_Mesh = { mesh = "SK_akord_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.8721, 0.1686, 0.1458 }, offsetM = { 0, 0.6531, -2.3006 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { 0, 0.5018, -2.435 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { 0, 0.9018, 2.4418 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Black = { mesh = "SK_akord_M_Black", slot = "misc_engine", option = "on", sizeM = { 0.3825, 0.0056, 0.1563 }, offsetM = { 0.0531, 0.8713, -1.6859 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Chrome = { mesh = "SK_akord_M_Chrome", slot = "misc_engine", option = "on", sizeM = { 1.4152, 0.0498, 0.4563 }, offsetM = { 0, 0.8837, -1.5597 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	M_Filter = { mesh = "SK_akord_M_Filter", slot = "misc_engine", option = "on", sizeM = { 0.1317, 0.1142, 0.1636 }, offsetM = { -0.4568, 0.8408, -1.629 }, color = Color3.fromRGB(172, 30, 28), material = Enum.Material.Fabric },
	M_Pipe = { mesh = "SK_akord_M_Pipe", slot = "misc_engine", option = "on", sizeM = { 0.2746, 0.0849, 0.1945 }, offsetM = { -0.3549, 0.8266, -1.753 }, color = Color3.fromRGB(206, 208, 212), material = Enum.Material.Metal },
	M_Steel = { mesh = "SK_akord_M_Steel", slot = "misc_engine", option = "on", sizeM = { 0.0922, 0.0814, 0.1705 }, offsetM = { -0.4568, 0.8407, -1.6256 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	N_Black_L = { mesh = "SK_akord_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.1562, 0.6008, 0.8454 }, offsetM = { -0.8335, 0.6099, -1.3999 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_akord_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.1562, 0.6008, 0.8454 }, offsetM = { 0.8335, 0.6099, -1.3999 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_akord_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.1067, 0.2458, 0.9542 }, offsetM = { -0.809, 0.7515, -1.483 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_akord_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.1067, 0.2458, 0.9542 }, offsetM = { 0.809, 0.7515, -1.483 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_akord_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.1621, 0.6843, 1.0653 }, offsetM = { -0.7933, 0.5741, -1.3516 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_akord_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.1621, 0.6843, 1.0653 }, offsetM = { 0.7933, 0.5741, -1.3516 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_akord_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.0229, 0.0235, 0.0307 }, offsetM = { -0.8379, 0.785, -1.423 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_akord_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.0229, 0.0235, 0.0307 }, offsetM = { 0.8379, 0.785, -1.423 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_akord_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1424, 0.5378, 0.8677 }, offsetM = { -0.7958, 0.6774, -1.4061 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_akord_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1424, 0.537, 0.8677 }, offsetM = { 0.7958, 0.677, -1.4061 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Beam = { mesh = "SK_akord_R_Beam", slot = "inner", option = "rear", sizeM = { 1.2913, 0.1248, 0.2057 }, offsetM = { 0, 0.5226, 2.3535 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_akord_R_Black", slot = "inner", option = "rear", sizeM = { 1.7966, 0.2311, 0.3696 }, offsetM = { -0.001, 0.6514, 1.9787 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_akord_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.1906, 0.0933, 0.017 }, offsetM = { 0, 0.5067, 2.2895 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_akord_R_Clip", slot = "inner", option = "rear", sizeM = { 1.7154, 0.0119, 0.0191 }, offsetM = { -0.0009, 0.7475, 2.0363 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_akord_R_Foam", slot = "inner", option = "rear", sizeM = { 1.184, 0.0356, 0.1388 }, offsetM = { 0, 0.5229, 2.4133 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Foil = { mesh = "SK_akord_R_Foil", slot = "inner", option = "rear", sizeM = { 1.4555, 0.0434, 0.5172 }, offsetM = { 0, 0.41, 2.0388 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_Hole = { mesh = "SK_akord_R_Hole", slot = "inner", option = "rear", sizeM = { 0.9201, 0.0185, 0.0651 }, offsetM = { 0, 0.5065, 2.4126 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_akord_R_Loom", slot = "inner", option = "rear", sizeM = { 1.4123, 0.3456, 0.2264 }, offsetM = { 0, 0.6136, 2.2985 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_akord_R_Panel", slot = "inner", option = "rear", sizeM = { 1.8104, 0.4674, 0.5885 }, offsetM = { 0, 0.6191, 2.0632 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_akord_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.31, 0.0344, 0.0294 }, offsetM = { 0, 0.6633, 2.2358 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.0255, 0.0214, 0.0213 }, offsetM = { 0.1062, 0.4353, 2.4096 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_R_Rubber_v3", slot = "inner", option = "rear", sizeM = { 0.9732, 0.2405, 0.4368 }, offsetM = { 0, 0.4789, 2.0681 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Seam = { mesh = "SK_akord_R_Seam", slot = "inner", option = "rear", sizeM = { 1.336, 0.15, 0.292 }, offsetM = { 0, 0.3338, 1.98 }, color = Color3.fromRGB(120, 118, 112), material = Enum.Material.Metal },
	R_Sil = { mesh = "SK_akord_R_Sil", slot = "inner", option = "rear", sizeM = { 1.33, 0.1614, 1.4111 }, offsetM = { 0, 0.3256, 1.6018 }, color = Color3.fromRGB(150, 150, 148), material = Enum.Material.Metal },
	R_Steel = { mesh = "SK_akord_R_Steel", slot = "inner", option = "rear", sizeM = { 1.005, 0.0557, 0.5393 }, offsetM = { 0, 0.3932, 2.129 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_akord_R_Tub", slot = "inner", option = "rear", sizeM = { 0.765, 0.1131, 0.7655 }, offsetM = { 0, 0.3502, 1.9768 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	RearBumper_CutB = { mesh = "SK_akord_RearBumper_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.2346, 0.4466, 0.2168 }, offsetM = { 0, 0.5532, 2.4538 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	RearBumper_CutB_Edge = { mesh = "SK_akord_RearBumper_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.2393, 0.4, 0.13 }, offsetM = { 0, 0.5774, 2.414 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	RearBumper_CutL = { mesh = "SK_akord_RearBumper_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.5624, 0.5208, 0.8958 }, offsetM = { 0.1639, 0.5225, 2.1143 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	RearBumper_CutL_Edge = { mesh = "SK_akord_RearBumper_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.0565, 0.3999, 0.13 }, offsetM = { -0.5914, 0.5773, 2.414 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	RearBumper_CutR = { mesh = "SK_akord_RearBumper_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.5644, 0.5208, 0.8958 }, offsetM = { -0.1649, 0.5225, 2.1143 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	RearBumper_CutR_Edge = { mesh = "SK_akord_RearBumper_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0563, 0.3991, 0.1291 }, offsetM = { 0.5915, 0.5778, 2.4139 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_akord_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.4139, 0.1893, 3.0405 }, offsetM = { 0, 0.3216, -0.0113 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_akord_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.3297, 0.0409, 0.3451 }, offsetM = { 0, 0.2986, -1.3142 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Boot = { mesh = "SK_akord_S_Boot", slot = "inner", option = "underbody", sizeM = { 1.3439, 0.086, 0.086 }, offsetM = { 0, 0.3405, -1.4015 }, color = Color3.fromRGB(18, 18, 19), material = Enum.Material.SmoothPlastic },
	S_Damper = { mesh = "SK_akord_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.3079, 0.358, 2.9213 }, offsetM = { 0, 0.5443, 0.0072 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { mesh = "SK_akord_S_Rod", slot = "inner", option = "underbody", sizeM = { 1.2293, 0.1856, 2.8288 }, offsetM = { 0, 0.631, 0.0091 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Shaft = { mesh = "SK_akord_S_Shaft", slot = "inner", option = "underbody", sizeM = { 1.3701, 0.0304, 0.0394 }, offsetM = { 0, 0.3421, -1.4064 }, color = Color3.fromRGB(96, 92, 86), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_akord_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.303, 0.2305, 2.9146 }, offsetM = { 0.0021, 0.5997, 0.008 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	U_Clip = { mesh = "SK_akord_U_Clip", slot = "inner", option = "underbody", sizeM = { 1.72, 0.3484, 3.5374 }, offsetM = { 0, 0.6088, 0.0221 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	U_Liner_F = { mesh = "SK_akord_U_Liner_F", slot = "inner", option = "underbody", sizeM = { 1.8397, 0.5409, 0.7148 }, offsetM = { 0, 0.501, -1.3942 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Liner_R = { mesh = "SK_akord_U_Liner_R", slot = "inner", option = "underbody", sizeM = { 1.8397, 0.5491, 2.9575 }, offsetM = { 0, 0.5094, 0.3334 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Pan = { mesh = "SK_akord_U_Pan", slot = "inner", option = "underbody", sizeM = { 1.7347, 0.1581, 3.9314 }, offsetM = { 0, 0.286, 0.2868 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Pipe = { mesh = "SK_akord_U_Pipe", slot = "inner", option = "underbody", sizeM = { 0.183, 0.1126, 1.8472 }, offsetM = { 0.0331, 0.186, -0.2854 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	U_Rail = { mesh = "SK_akord_U_Rail", slot = "inner", option = "underbody", sizeM = { 1.5636, 0.1616, 3.541 }, offsetM = { 0, 0.2449, 0.1523 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Tank = { mesh = "SK_akord_U_Tank", slot = "inner", option = "underbody", sizeM = { 1.0386, 0.0716, 0.4225 }, offsetM = { 0, 0.2116, 0.8229 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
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
	B_Backing = { mesh = "SK_B_Backing_v2", slot = "wheels", option = "black steel", sizeM = { 0.0244, 0.3827, 0.3827 }, offsetM = { -0.0314, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.0829, 0.2582, 0.1748 }, offsetM = { -0.0527, -0.0644, 0.0183 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	Body_11_CutB_Edge = { mesh = "SK_akord_Body_11_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 1.066, 0.4937, 0.239 }, offsetM = { 0, 0.5055, -2.2117 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_11_CutL_Edge = { mesh = "SK_akord_Body_11_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0501, 0.4936, 0.239 }, offsetM = { -0.5079, 0.5055, -2.2117 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_11_CutR_Edge = { mesh = "SK_akord_Body_11_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0501, 0.4937, 0.2379 }, offsetM = { 0.5079, 0.5055, -2.2111 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	FogRings_CutL = { mesh = "SK_akord_FogRings_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 0.1209, 0.067, 0.0856 }, offsetM = { 0.75, 0.4106, -2.0649 }, color = Color3.fromRGB(163, 162, 165), material = Enum.Material.SmoothPlastic, store = true },
	FogRings_CutR = { mesh = "SK_akord_FogRings_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 0.1209, 0.067, 0.0856 }, offsetM = { -0.752, 0.4106, -2.0649 }, color = Color3.fromRGB(163, 162, 165), material = Enum.Material.SmoothPlastic, store = true },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0778, 0.409, 0.409 }, offsetM = { -0.0081, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	Body_9_Rest = { mesh = "SK_akord_Body_9_Rest", slot = "split", option = "Body_9", sizeM = { 1.9217, 1.2678, 3.5079 }, offsetM = { -0.001, 0.8467, 0.5542 }, like = "Body_9", store = true },
	Fender_L = { mesh = "SK_akord_Fender_L", slot = "split", option = "Body_9", sizeM = { 0.423, 0.7297, 1.3337 }, offsetM = { -0.7465, 0.6501, -1.5155 }, like = "Body_9", store = true },
	Fender_R = { mesh = "SK_akord_Fender_R", slot = "split", option = "Body_9", sizeM = { 0.423, 0.7297, 1.3337 }, offsetM = { 0.7445, 0.6501, -1.5155 }, like = "Body_9", store = true },
	FrontBumper_Inner = { mesh = "SK_akord_FrontBumper_Inner", slot = "split", option = "Body_9", sizeM = { 1.8992, 0.4187, 0.7387 }, offsetM = { -0.001, 0.4284, -2.0531 }, like = "Body_9", store = true },
	GrilleTopStrip = { mesh = "SK_akord_GrilleTopStrip", slot = "split", option = "Body_9", sizeM = { 1.0812, 0.0091, 0.1325 }, offsetM = { -0.001, 0.7514, -2.2395 }, like = "Body_9", store = true },
	RearBumper = { mesh = "SK_akord_RearBumper", slot = "split", option = "Body_9", sizeM = { 1.8921, 0.5208, 0.8958 }, offsetM = { -0.001, 0.5225, 2.1143 }, like = "Body_9", store = true },
	Chrome_8_Rest = { mesh = "SK_akord_Chrome_8_Rest", slot = "split", option = "Chrome_8", sizeM = { 1.6986, 0.0959, 1.1585 }, offsetM = { -0.001, 0.9646, -0.3217 }, like = "Chrome_8", store = true },
	FogRings = { mesh = "SK_akord_FogRings", slot = "split", option = "Chrome_8", sizeM = { 1.623, 0.067, 0.0856 }, offsetM = { -0.001, 0.4106, -2.0649 }, like = "Chrome_8", store = true },
	FrontInserts = { mesh = "SK_akord_FrontInserts", slot = "split", option = "Trim_6", sizeM = { 1.0643, 0.2347, 0.2557 }, offsetM = { -0.001, 0.3276, -2.2888 }, like = "Trim_6", store = true },
	GrilleFrame = { mesh = "SK_akord_GrilleFrame", slot = "split", option = "Trim_6", sizeM = { 0.9341, 0.2003, 0.2436 }, offsetM = { -0.001, 0.6532, -2.2792 }, like = "Trim_6", store = true },
	MakerBadge = { mesh = "SK_akord_MakerBadge", slot = "split", option = "Trim_6", sizeM = { 0.1823, 0.1434, 0.1101 }, offsetM = { -0.001, 0.6438, -2.3378 }, like = "Trim_6", store = true },
	Trim_6_Rest = { mesh = "SK_akord_Trim_6_Rest", slot = "split", option = "Trim_6", sizeM = { 1.571, 0.4925, 2.0585 }, offsetM = { -0.001, 1.2343, 0.1279 }, like = "Trim_6", store = true },
	OldTray = { mesh = "SK_akord_OldTray", slot = "split", option = "Underbody", sizeM = { 1.898, 0.7735, 4.683 }, offsetM = { -0.001, 0.5992, 0.0635 }, like = "Underbody", store = true },
	Underbody_Rest = { mesh = "SK_akord_Underbody_Rest", slot = "split", option = "Underbody", sizeM = { 1.9031, 1.1963, 4.7182 }, offsetM = { -0.001, 0.8151, 0.099 }, like = "Underbody", store = true },
} :: { [string]: Piece }

return kit
