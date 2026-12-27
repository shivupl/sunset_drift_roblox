--!strict
-- karolla: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "karolla"
kit.theme = "Turbo drift"

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Intercooler and strap", what = "Bare intercooler in the bumper mouth and a red tow strap.", hides = { "Street_Mouth" }, sets = {  } },
	misc_rear = { name = "Black ducktail", what = "Raised black lip across the boot edge.", hides = {}, sets = {  } },
	misc_sides = { name = "Bolt-on flares", what = "Black arch flares with bolts showing.", hides = {}, sets = {  } },
	misc_engine = { name = "Turbo kit", what = "Turbo at the front, polished pipes and blue hoses.", hides = {}, sets = {  } },
} :: { [string]: { name: string, what: string, hides: { string }, sets: { [string]: string } } }

-- Options that need the OPTIONAL file (edited copies of this car's own meshes).
kit.needsEdited = {
	front_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	rear_bumper = { "both corners cut", "left corner cut", "right corner cut" },
	fenders = { "both off", "left off", "right off" },
	bonnet = { "hammered" },
} :: { [string]: { string } }

-- One mesh of the store car cut into several, so that a panel in it can come
-- off. Swap the store piece for all its parts, then hide or recolour a part.
kit.splits = {
	Body_12 = { "Body_12_Rest", "Fender_L", "Fender_R" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "Body_11", "Indicators_3", "Indicators_5", "Indicators_8", "Indicators_9", "Street_Mouth", "Trim_28" },
		["left corner cut"] = { "Body_11", "Indicators_5", "Indicators_8", "Street_Mouth", "Trim_28" },
		["right corner cut"] = { "Body_11", "Indicators_3", "Indicators_9", "Street_Mouth", "Trim_28" },
		["both corners cut"] = { "Body_11", "Indicators_3", "Indicators_5", "Indicators_8", "Indicators_9", "Street_Mouth", "Trim_28" },
	},
	rear_bumper = {
		off = { "Body_5", "Trim_31" },
		["left corner cut"] = { "Body_5", "Trim_31" },
		["right corner cut"] = { "Body_5", "Trim_31" },
		["both corners cut"] = { "Body_5", "Trim_31" },
	},
	fenders = {
		["left off"] = { "Fender_L" },
		["right off"] = { "Fender_R" },
		["both off"] = { "Fender_L", "Fender_R" },
	},
	bonnet = {
		off = { "Body_9" },
		hammered = { "Body_9" },
	},
	grille = {
		removed = { "Trim_26", "Trim_27" },
		["black mesh"] = { "Trim_26", "Trim_27" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "Trim_22", "Trim_29", "Trim_30" } :: { string }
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
	{ slot = "fenders", option = "left off", hide = { "Dust_Fender_L", "Arch_F_L" } },
	{ slot = "fenders", option = "right off", hide = { "Dust_Fender_R", "Arch_F_R" } },
	{ slot = "fenders", option = "both off", hide = { "Dust_Fender_*", "Arch_F_*" } },
	{ slot = "bonnet", option = "off", hide = { "Film_Bonnet_*", "Film_Tape", "Dust_Bonnet" } },
	{ slot = "bonnet", option = "hammered", hide = { "Film_Bonnet_*", "Film_Tape", "Dust_Bonnet" } },
	{ slot = "rear_bumper", option = "off", hide = { "Holder_Rear" } },
	{ slot = "front_bumper", option = "off", hide = { "Tow_StrapF", "Tow_BoltsF" } },
	{ slot = "front_bumper", option = "off", hide = { "ArchB_F_L*" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "ArchB_F_L*" } },
	{ slot = "front_bumper", option = "left corner cut", hide = { "ArchB_F_L*" } },
	{ slot = "front_bumper", option = "off", hide = { "ArchB_F_R*" } },
	{ slot = "front_bumper", option = "both corners cut", hide = { "ArchB_F_R*" } },
	{ slot = "front_bumper", option = "right corner cut", hide = { "ArchB_F_R*" } },
	{ slot = "rear_bumper", option = "off", hide = { "ArchB_R_L*" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "ArchB_R_L*" } },
	{ slot = "rear_bumper", option = "left corner cut", hide = { "ArchB_R_L*" } },
	{ slot = "rear_bumper", option = "off", hide = { "ArchB_R_R*" } },
	{ slot = "rear_bumper", option = "both corners cut", hide = { "ArchB_R_R*" } },
	{ slot = "rear_bumper", option = "right corner cut", hide = { "ArchB_R_R*" } },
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
			Body_5 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_5_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	bonnet_finish = {
		["satin black"] = {
			Body_9 = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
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
-- These body pieces are brake calipers: move them with the wheels.
kit.caliperPieces = { "Trim_14", "Trim_17", "Trim_2", "Trim_33" } :: { string }

-- Stance, drawn only. `bodyLevelM` lifts the body at each axle so that it sits
-- level; heights count from there. `clearanceM`: ground to the lowest piece.
-- `minHeightMm`: the lowest height with every tyre 5 mm off the panels, at up to
-- 38 degrees of steering. 75 numbers: size, then camber, then width.
kit.stance = {
	bodyLevelM = { front = 0.035, rear = 0.025 },
	clearanceM = { front = 0.14, rear = 0.122 },
	wheelRadiusM = 0.2945,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -80, -77, -67, -60, -55, -80, -80, -70, -60, -55, -80, -80, -70, -65, -57, -80, -80, -72, -65, -57, -80, -80, -77, -67, -60, -65, -55, -47, -40, -35, -67, -55, -47, -40, -35, -67, -57, -50, -42, -37, -72, -60, -50, -45, -40, -77, -65, -55, -47, -40, -45, -32, -27, -20, -15, -45, -35, -27, -22, -15, -47, -37, -27, -22, -15, -50, -37, -30, -25, -17, -52, -42, -32, -25, -20 },
				["7-spoke alloy"] = { -80, -80, -75, -67, -60, -80, -80, -77, -67, -60, -80, -80, -80, -70, -62, -80, -80, -80, -72, -62, -80, -80, -80, -72, -65, -75, -62, -52, -45, -40, -75, -65, -55, -47, -40, -77, -67, -57, -47, -40, -80, -70, -57, -50, -42, -80, -72, -60, -52, -45, -50, -40, -32, -25, -20, -52, -42, -35, -25, -20, -55, -45, -35, -27, -22, -57, -45, -37, -30, -22, -62, -50, -40, -30, -25 },
				["multi-spoke"] = { -80, -80, -72, -65, -57, -80, -80, -75, -67, -57, -80, -80, -77, -67, -60, -80, -80, -77, -70, -62, -80, -80, -80, -70, -62, -72, -62, -52, -45, -40, -75, -62, -52, -45, -40, -77, -65, -55, -47, -40, -80, -67, -57, -50, -40, -80, -70, -57, -50, -42, -47, -40, -30, -25, -20, -50, -42, -32, -25, -20, -55, -42, -35, -27, -20, -57, -45, -35, -27, -20, -60, -47, -37, -30, -22 },
				["twin-spoke"] = { -80, -80, -72, -65, -57, -80, -80, -72, -65, -57, -80, -80, -77, -67, -60, -80, -80, -77, -70, -62, -80, -80, -80, -70, -62, -72, -60, -52, -45, -37, -72, -62, -52, -45, -37, -77, -65, -55, -45, -37, -80, -67, -57, -47, -40, -80, -70, -57, -47, -42, -47, -37, -30, -25, -17, -50, -42, -32, -25, -20, -52, -42, -35, -25, -20, -55, -45, -35, -27, -20, -57, -45, -35, -27, -22 },
				["deep-dish mesh"] = { -80, -80, -72, -65, -57, -80, -80, -75, -67, -57, -80, -80, -77, -67, -60, -80, -80, -77, -70, -62, -80, -80, -80, -70, -62, -72, -62, -52, -45, -40, -75, -62, -52, -45, -40, -77, -65, -55, -47, -40, -80, -67, -57, -50, -40, -80, -70, -57, -50, -42, -47, -40, -30, -25, -20, -50, -42, -32, -25, -20, -55, -42, -35, -27, -20, -57, -45, -35, -27, -20, -60, -47, -37, -30, -22 },
				["chrome five-spoke"] = { -80, -80, -72, -65, -57, -80, -80, -72, -65, -57, -80, -80, -77, -67, -60, -80, -80, -77, -70, -62, -80, -80, -80, -70, -62, -72, -60, -52, -45, -37, -72, -62, -52, -45, -37, -77, -65, -55, -45, -37, -80, -67, -57, -47, -40, -80, -70, -57, -47, -42, -47, -37, -30, -25, -17, -50, -42, -32, -25, -20, -52, -42, -35, -25, -20, -55, -45, -35, -27, -20, -57, -45, -35, -27, -22 },
				["black steel"] = { -80, -80, -77, -67, -60, -80, -80, -80, -70, -62, -80, -80, -80, -72, -62, -80, -80, -80, -75, -65, -80, -80, -80, -77, -67, -77, -65, -55, -47, -42, -80, -67, -57, -50, -42, -80, -70, -60, -50, -42, -80, -72, -62, -52, -45, -80, -75, -65, -55, -47, -55, -45, -35, -27, -22, -55, -45, -37, -30, -22, -57, -47, -37, -30, -22, -62, -50, -40, -32, -25, -65, -52, -42, -32, -27 },
			},
			rear = {
				stock = { -80, -80, -80, -80, -65, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -37, -80, -80, -80, -80, -52, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -32, -15, -80, -80, -80, -62, -27, -80, -80, -80, -70, -45, -80, -80, -80, -80, -50, -80, -80, -80, -80, -55 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -75, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -45, -80, -80, -80, -80, -65, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -45, -20, -80, -80, -80, -77, -40, -80, -80, -80, -80, -52, -80, -80, -80, -80, -62, -80, -80, -80, -80, -65 },
				["multi-spoke"] = { -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -45, -80, -80, -80, -80, -65, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -40, -17, -80, -80, -80, -70, -35, -80, -80, -80, -80, -50, -80, -80, -80, -80, -57, -80, -80, -80, -80, -57 },
				["twin-spoke"] = { -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -42, -80, -80, -80, -80, -60, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -35, -17, -80, -80, -80, -67, -30, -80, -80, -80, -77, -50, -80, -80, -80, -80, -57, -80, -80, -80, -80, -57 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -45, -80, -80, -80, -80, -65, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -40, -17, -80, -80, -80, -70, -35, -80, -80, -80, -80, -50, -80, -80, -80, -80, -57, -80, -80, -80, -80, -57 },
				["chrome five-spoke"] = { -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -42, -80, -80, -80, -80, -60, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -35, -17, -80, -80, -80, -67, -30, -80, -80, -80, -77, -50, -80, -80, -80, -80, -57, -80, -80, -80, -80, -57 },
				["black steel"] = { -80, -80, -80, -80, -75, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -47, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -45, -22, -80, -80, -80, -77, -40, -80, -80, -80, -80, -60, -80, -80, -80, -80, -70, -80, -80, -80, -80, -75 },
			},
		},
		misc = {
			front = {
				stock = { -65, -60, -55, -50, -45, -67, -60, -55, -50, -45, -70, -60, -55, -50, -45, -70, -62, -55, -50, -45, -72, -65, -57, -50, -47, -45, -40, -35, -30, -27, -45, -40, -35, -30, -27, -47, -40, -35, -30, -27, -50, -42, -35, -30, -27, -52, -42, -37, -32, -27, -25, -20, -15, -12, -10, -25, -20, -15, -12, -7, -27, -20, -15, -12, -7, -27, -22, -17, -12, -7, -30, -22, -17, -12, -7 },
				["7-spoke alloy"] = { -72, -65, -60, -55, -50, -75, -67, -60, -55, -50, -77, -67, -60, -55, -50, -80, -70, -62, -55, -50, -80, -72, -62, -55, -50, -52, -45, -40, -35, -30, -55, -45, -40, -35, -30, -55, -47, -40, -35, -30, -57, -47, -40, -35, -30, -57, -50, -42, -35, -32, -32, -25, -20, -15, -12, -32, -25, -20, -15, -12, -32, -27, -20, -15, -12, -35, -27, -22, -15, -12, -37, -30, -22, -17, -12 },
				["multi-spoke"] = { -72, -65, -57, -52, -47, -72, -65, -57, -52, -47, -75, -65, -60, -52, -47, -77, -67, -60, -52, -50, -80, -70, -62, -55, -50, -52, -45, -37, -35, -30, -52, -45, -37, -32, -30, -52, -45, -40, -35, -30, -55, -47, -40, -35, -30, -57, -47, -40, -35, -30, -30, -25, -20, -15, -12, -30, -25, -20, -15, -10, -32, -25, -20, -15, -10, -32, -25, -20, -15, -10, -35, -27, -20, -15, -10 },
				["twin-spoke"] = { -72, -65, -57, -52, -47, -72, -65, -57, -52, -47, -75, -65, -57, -52, -47, -77, -67, -60, -52, -47, -80, -70, -60, -55, -47, -50, -45, -37, -32, -30, -52, -45, -37, -32, -27, -52, -45, -37, -32, -27, -55, -45, -40, -32, -30, -55, -47, -40, -35, -30, -30, -25, -17, -15, -10, -30, -25, -17, -12, -10, -32, -25, -17, -15, -10, -32, -25, -17, -15, -10, -32, -25, -20, -15, -10 },
				["deep-dish mesh"] = { -72, -65, -57, -52, -47, -72, -65, -57, -52, -47, -75, -65, -60, -52, -47, -77, -67, -60, -52, -50, -80, -70, -62, -55, -50, -52, -45, -37, -35, -30, -52, -45, -37, -32, -30, -52, -45, -40, -35, -30, -55, -47, -40, -35, -30, -57, -47, -40, -35, -30, -30, -25, -20, -15, -12, -30, -25, -20, -15, -10, -32, -25, -20, -15, -10, -32, -25, -20, -15, -10, -35, -27, -20, -15, -10 },
				["chrome five-spoke"] = { -72, -65, -57, -52, -47, -72, -65, -57, -52, -47, -75, -65, -57, -52, -47, -77, -67, -60, -52, -47, -80, -70, -60, -55, -47, -50, -45, -37, -32, -30, -52, -45, -37, -32, -27, -52, -45, -37, -32, -27, -55, -45, -40, -32, -30, -55, -47, -40, -35, -30, -30, -25, -17, -15, -10, -30, -25, -17, -12, -10, -32, -25, -17, -15, -10, -32, -25, -17, -15, -10, -32, -25, -20, -15, -10 },
				["black steel"] = { -75, -67, -60, -55, -50, -77, -67, -60, -55, -50, -80, -70, -62, -55, -50, -80, -72, -62, -57, -52, -80, -75, -65, -57, -52, -55, -47, -40, -35, -32, -55, -47, -42, -35, -32, -57, -50, -42, -37, -32, -60, -50, -42, -37, -32, -62, -52, -45, -37, -32, -35, -27, -22, -17, -12, -35, -27, -22, -17, -12, -35, -27, -22, -17, -12, -37, -30, -22, -17, -12, -40, -32, -25, -17, -15 },
			},
			rear = {
				stock = { -80, -80, -62, -42, -42, -80, -80, -80, -57, -40, -80, -80, -80, -77, -50, -80, -80, -80, -80, -62, -80, -80, -80, -80, -77, -80, -67, -37, -25, -25, -80, -80, -60, -32, -22, -80, -80, -77, -42, -27, -80, -80, -80, -62, -37, -80, -80, -80, -70, -50, -80, -30, -12, -7, -7, -80, -57, -25, -10, -2, -80, -67, -37, -22, -7, -80, -77, -45, -27, -17, -80, -80, -55, -30, -20 },
				["7-spoke alloy"] = { -80, -80, -75, -50, -45, -80, -80, -80, -67, -45, -80, -80, -80, -80, -60, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -47, -30, -27, -80, -80, -72, -40, -25, -80, -80, -80, -52, -32, -80, -80, -80, -70, -45, -80, -80, -80, -77, -57, -80, -42, -20, -10, -7, -80, -72, -37, -15, -5, -80, -80, -47, -30, -10, -80, -80, -55, -35, -22, -80, -80, -62, -40, -27 },
				["multi-spoke"] = { -80, -80, -70, -47, -45, -80, -80, -80, -65, -42, -80, -80, -80, -80, -57, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -45, -27, -27, -80, -80, -70, -37, -22, -80, -80, -80, -50, -32, -80, -80, -80, -67, -42, -80, -80, -80, -75, -55, -80, -37, -17, -10, -7, -80, -67, -32, -12, -5, -80, -77, -42, -27, -10, -80, -80, -50, -32, -20, -80, -80, -57, -35, -22 },
				["twin-spoke"] = { -80, -80, -67, -47, -45, -80, -80, -80, -62, -42, -80, -80, -80, -80, -55, -80, -80, -80, -80, -70, -80, -80, -80, -80, -80, -80, -77, -42, -27, -27, -80, -80, -65, -35, -22, -80, -80, -80, -45, -30, -80, -80, -80, -65, -40, -80, -80, -80, -72, -52, -80, -35, -17, -10, -7, -80, -60, -27, -12, -5, -80, -72, -42, -22, -7, -80, -80, -47, -30, -20, -80, -80, -57, -32, -22 },
				["deep-dish mesh"] = { -80, -80, -70, -47, -45, -80, -80, -80, -65, -42, -80, -80, -80, -80, -57, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -45, -27, -27, -80, -80, -70, -37, -22, -80, -80, -80, -50, -32, -80, -80, -80, -67, -42, -80, -80, -80, -75, -55, -80, -37, -17, -10, -7, -80, -67, -32, -12, -5, -80, -77, -42, -27, -10, -80, -80, -50, -32, -20, -80, -80, -57, -35, -22 },
				["chrome five-spoke"] = { -80, -80, -67, -47, -45, -80, -80, -80, -62, -42, -80, -80, -80, -80, -55, -80, -80, -80, -80, -70, -80, -80, -80, -80, -80, -80, -77, -42, -27, -27, -80, -80, -65, -35, -22, -80, -80, -80, -45, -30, -80, -80, -80, -65, -40, -80, -80, -80, -72, -52, -80, -35, -17, -10, -7, -80, -60, -27, -12, -5, -80, -72, -42, -22, -7, -80, -80, -47, -30, -20, -80, -80, -57, -32, -22 },
				["black steel"] = { -80, -80, -75, -52, -45, -80, -80, -80, -70, -47, -80, -80, -80, -80, -60, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -50, -32, -25, -80, -80, -72, -42, -27, -80, -80, -80, -52, -35, -80, -80, -80, -75, -45, -80, -80, -80, -80, -62, -80, -42, -22, -12, -7, -80, -75, -37, -17, -7, -80, -80, -55, -32, -15, -80, -80, -60, -40, -27, -80, -80, -67, -45, -32 },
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
	Arch_F_L = { mesh = "SK_karolla_Arch_F_L", slot = "misc_sides", option = "on", sizeM = { 0.0838, 0.2986, 0.7466 }, offsetM = { -0.8458, 0.4918, -1.1951 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Arch_F_L_Bolts = { mesh = "SK_karolla_Arch_F_L_Bolts", slot = "misc_sides", option = "on", sizeM = { 0.0273, 0.2098, 0.6877 }, offsetM = { -0.8556, 0.527, -1.2038 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	Arch_F_R = { mesh = "SK_karolla_Arch_F_R", slot = "misc_sides", option = "on", sizeM = { 0.08, 0.3011, 0.7458 }, offsetM = { 0.8404, 0.493, -1.1955 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Arch_F_R_Bolts = { mesh = "SK_karolla_Arch_F_R_Bolts", slot = "misc_sides", option = "on", sizeM = { 0.0252, 0.2119, 0.6862 }, offsetM = { 0.8494, 0.5276, -1.2045 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	ArchB_F_L = { mesh = "SK_karolla_ArchB_F_L", slot = "misc_sides", option = "on", sizeM = { 0.0788, 0.133, 0.1193 }, offsetM = { -0.8305, 0.4066, -1.5662 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	ArchB_F_L_Bolts = { mesh = "SK_karolla_ArchB_F_L_Bolts", slot = "misc_sides", option = "on", sizeM = { 0.012, 0.0113, 0.013 }, offsetM = { -0.8387, 0.398, -1.5931 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	ArchB_F_R = { mesh = "SK_karolla_ArchB_F_R", slot = "misc_sides", option = "on", sizeM = { 0.0823, 0.133, 0.1193 }, offsetM = { 0.8253, 0.4066, -1.5662 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	ArchB_F_R_Bolts = { mesh = "SK_karolla_ArchB_F_R_Bolts", slot = "misc_sides", option = "on", sizeM = { 0.012, 0.0113, 0.013 }, offsetM = { 0.8353, 0.398, -1.5931 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	ArchB_R_L = { mesh = "SK_karolla_ArchB_R_L", slot = "misc_sides", option = "on", sizeM = { 0.0974, 0.1697, 0.1824 }, offsetM = { -0.818, 0.43, 1.5703 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	ArchB_R_L_Bolts = { mesh = "SK_karolla_ArchB_R_L_Bolts", slot = "misc_sides", option = "on", sizeM = { 0.012, 0.0113, 0.013 }, offsetM = { -0.8294, 0.4226, 1.5843 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	ArchB_R_R = { mesh = "SK_karolla_ArchB_R_R", slot = "misc_sides", option = "on", sizeM = { 0.0974, 0.1697, 0.1824 }, offsetM = { 0.8167, 0.43, 1.5703 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	ArchB_R_R_Bolts = { mesh = "SK_karolla_ArchB_R_R_Bolts", slot = "misc_sides", option = "on", sizeM = { 0.012, 0.0113, 0.013 }, offsetM = { 0.828, 0.4226, 1.5843 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.1472, 0.3692, 0.3692 }, offsetM = { 0.0278, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.1955, 0.589, 0.589 }, offsetM = { 0.0304, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Body_11_CutB = { mesh = "SK_karolla_Body_11_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 0.9067, 0.2726, 0.1239 }, offsetM = { 0, 0.3515, -2.0363 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutB_Edge = { mesh = "SK_karolla_Body_11_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 0.9112, 0.2736, 0.0985 }, offsetM = { 0, 0.3517, -2.0219 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_11_CutL = { mesh = "SK_karolla_Body_11_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.2848, 0.2749, 0.6258 }, offsetM = { 0.189, 0.3527, -1.7853 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutL_Edge = { mesh = "SK_karolla_Body_11_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0273, 0.2732, 0.098 }, offsetM = { -0.442, 0.3515, -2.0222 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_11_CutR = { mesh = "SK_karolla_Body_11_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.2933, 0.2741, 0.6277 }, offsetM = { -0.1934, 0.3523, -1.7843 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutR_Edge = { mesh = "SK_karolla_Body_11_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0272, 0.2732, 0.0982 }, offsetM = { 0.4419, 0.352, -2.0218 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_5_CutB = { mesh = "SK_karolla_Body_5_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.0292, 0.2505, 0.1192 }, offsetM = { 0, 0.4328, 2.1825 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_5_CutB_Edge = { mesh = "SK_karolla_Body_5_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.0337, 0.2245, 0.1083 }, offsetM = { 0, 0.4462, 2.1741 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_5_CutL = { mesh = "SK_karolla_Body_5_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.3534, 0.2505, 0.8291 }, offsetM = { 0.1621, 0.4328, 1.8276 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_5_CutL_Edge = { mesh = "SK_karolla_Body_5_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.03, 0.2241, 0.1071 }, offsetM = { -0.5019, 0.446, 2.1747 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_5_CutR = { mesh = "SK_karolla_Body_5_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.3556, 0.2505, 0.8272 }, offsetM = { -0.1632, 0.4328, 1.8286 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_5_CutR_Edge = { mesh = "SK_karolla_Body_5_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0299, 0.2241, 0.1072 }, offsetM = { 0.5019, 0.4464, 2.1736 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Bonnet_Hammered = { mesh = "SK_karolla_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.3946, 0.2663, 1.0979 }, offsetM = { -0.0041, 0.7214, -1.4174 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1066, 0.4193, 0.4193 }, offsetM = { 0.0719, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0155, 0.3738, 0.3748 }, offsetM = { 0.0055, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0533, 0.263, 0.2736 }, offsetM = { 0.0701, 0, 0.0053 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0737, 0.4264, 0.4264 }, offsetM = { -0.0165, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1972, 0.589, 0.589 }, offsetM = { 0.0312, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_karolla_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.3964, 0.2667, 1.0964 }, offsetM = { -0.0041, 0.7249, -1.4225 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_karolla_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.2016, 0.0634, 0.4021 }, offsetM = { 0, 0.9356, 1.8864 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_karolla_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.2013, 0.4998, 1.0127 }, offsetM = { -0.7572, 0.5629, -1.3675 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_karolla_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.1989, 0.5132, 1.0069 }, offsetM = { 0.751, 0.5569, -1.3643 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_karolla_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 0.3029, 0.2815, 0.5722 }, offsetM = { -0.6921, 0.3532, -1.7589 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_karolla_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 1.6488, 0.2817, 0.5398 }, offsetM = { 0.0096, 0.3539, -1.7717 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_karolla_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 1.6746, 0.2358, 0.7839 }, offsetM = { -0.0046, 0.4394, 1.8116 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_karolla_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 0.1935, 0.2386, 0.7816 }, offsetM = { 0.7467, 0.4416, 1.8114 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_karolla_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.1835, 0.2944, 0.55 }, offsetM = { -0.0012, 1.1191, 1.3672 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_karolla_Dust_Roof", slot = "dust", option = "on", sizeM = { 0.9431, 0.0792, 1.2224 }, offsetM = { 0, 1.3016, 0.4499 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_karolla_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.3482, 0.3694, 0.682 }, offsetM = { -0.0037, 1.037, -0.6182 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_karolla_Dust_Side_L", slot = "dust", option = "on", sizeM = { 0.5301, 0.7773, 3.0253 }, offsetM = { -0.6851, 0.5745, 0.6227 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_karolla_Dust_Side_R", slot = "dust", option = "on", sizeM = { 1.7859, 0.7773, 2.9909 }, offsetM = { 0.0501, 0.5745, 0.5988 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_karolla_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4, 0.685, -1.145 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_karolla_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.6803, 0.3465, 0.5905 }, offsetM = { -0.0408, 0.5223, -1.5092 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_karolla_E_Battery", slot = "inner", option = "engine", sizeM = { 0.1406, 0.1316, 0.2367 }, offsetM = { -0.4808, 0.6135, -1.6322 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_karolla_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.1361, 0.0265, 0.2316 }, offsetM = { -0.4808, 0.6698, -1.6321 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_karolla_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4, 0.765, -1.17 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_karolla_E_Block", slot = "inner", option = "engine", sizeM = { 0.4898, 0.1737, 0.2308 }, offsetM = { 0.0454, 0.5025, -1.4277 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Blue = { mesh = "SK_karolla_E_Blue", slot = "inner", option = "engine", sizeM = { 0.6469, 0.1902, 0.5893 }, offsetM = { -0.0069, 0.6264, -1.5149 }, color = Color3.fromRGB(28, 74, 176), material = Enum.Material.SmoothPlastic },
	E_Bolts = { mesh = "SK_karolla_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.2138, 0.0159, 0.1228 }, offsetM = { 0, 0.7137, -1.2465 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_karolla_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.685, -1.06 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4, 0.735, -1.15 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_karolla_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.1877, 0.1403, 0.3165 }, offsetM = { 0.4821, 0.6217, -1.6411 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_karolla_E_Brace", slot = "brace", option = "bar", sizeM = { 1.2481, 0.0615, 0.176 }, offsetM = { 0, 0.7462, -1.23 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_CamRed = { mesh = "SK_karolla_E_CamRed", slot = "inner", option = "engine", sizeM = { 0.4717, 0.0488, 0.2074 }, offsetM = { 0.0454, 0.6643, -1.4136 }, color = Color3.fromRGB(158, 24, 22), material = Enum.Material.SmoothPlastic },
	E_Clip = { mesh = "SK_karolla_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.7687, 0.166, 0.004 }, offsetM = { 0.0568, 0.64, -1.011 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Dark = { mesh = "SK_karolla_E_Dark", slot = "inner", option = "engine", sizeM = { 0.9524, 0.0222, 0.5513 }, offsetM = { 0, 0.275, -1.4606 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_karolla_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.21, 0.6707, -1.076 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_karolla_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.1193, 0.0977, 0.3575 }, offsetM = { 0.3831, 0.6466, -1.5993 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_karolla_E_Label", slot = "inner", option = "engine", sizeM = { 0.0816, 0.0116, 0.1058 }, offsetM = { -0.3492, 0.6745, -1.718 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_karolla_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0155, 0.0193, 0.1689 }, offsetM = { -0.5125, 0.6798, -1.6351 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Lead8 = { mesh = "SK_karolla_E_Lead8", slot = "inner", option = "engine", sizeM = { 0.4838, 0.0917, 0.138 }, offsetM = { -0.0111, 0.6584, -1.4702 }, color = Color3.fromRGB(28, 60, 150), material = Enum.Material.SmoothPlastic },
	E_Loom = { mesh = "SK_karolla_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.1626, 0.1248, 0.0942 }, offsetM = { 0.0001, 0.7201, -1.0658 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_karolla_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.0667, 0.0857, 0.0951 }, offsetM = { -0.5356, 0.6435, -1.7583 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_OilCap = { mesh = "SK_karolla_E_OilCap", slot = "inner", option = "engine", sizeM = { 0.0544, 0.0237, 0.0539 }, offsetM = { 0.2313, 0.692, -1.4774 }, color = Color3.fromRGB(222, 190, 40), material = Enum.Material.SmoothPlastic },
	E_Pad = { mesh = "SK_karolla_E_Pad", slot = "inner", option = "firewall", sizeM = { 0.8539, 0.24, 0.022 }, offsetM = { 0.06, 0.645, -0.999 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_karolla_E_Paint", slot = "inner", option = "engine", sizeM = { 1.3107, 0.374, 0.6975 }, offsetM = { 0, 0.5369, -1.3338 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_karolla_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.0499, 0.6826, -1.1058 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_karolla_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0389, 0.0151, 0.0448 }, offsetM = { 0.5442, 0.6549, -1.653 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.0055, 0.0594, 0.0391 }, offsetM = { -0.0181, 0.6801, -1.5586 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_karolla_E_Red", slot = "inner", option = "engine", sizeM = { 0.1944, 0.0813, 0.1481 }, offsetM = { -0.4362, 0.6597, -1.6102 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_karolla_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.1429, 0.1851, 0.4024 }, offsetM = { 0, 0.6379, -1.4012 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Rust = { mesh = "SK_karolla_E_Rust", slot = "inner", option = "engine", sizeM = { 0.3844, 0.2444, 0.137 }, offsetM = { 0.0477, 0.5087, -1.5992 }, color = Color3.fromRGB(118, 78, 54), material = Enum.Material.CorrodedMetal },
	E_Steel = { mesh = "SK_karolla_E_Steel", slot = "inner", option = "engine", sizeM = { 1.1058, 0.1856, 0.5523 }, offsetM = { 0, 0.6465, -1.4952 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_karolla_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.3171, 0.5298, 0.223 }, offsetM = { 0, 0.5501, -0.9435 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Beam = { mesh = "SK_karolla_F_Beam", slot = "inner", option = "front", sizeM = { 1.1633, 0.0859, 0.2039 }, offsetM = { 0, 0.4045, -1.8979 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_karolla_F_Black", slot = "inner", option = "front", sizeM = { 1.582, 0.379, 0.3392 }, offsetM = { -0.0016, 0.4215, -1.7829 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_karolla_F_Bolts", slot = "inner", option = "front", sizeM = { 0.9802, 0.1041, 0.2045 }, offsetM = { 0, 0.4045, -1.8902 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_karolla_F_Bottle", slot = "inner", option = "front", sizeM = { 0.1331, 0.2147, 0.1889 }, offsetM = { 0.635, 0.3601, -1.8234 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_karolla_F_Cable", slot = "inner", option = "front", sizeM = { 0.5032, 0.0197, 0.0936 }, offsetM = { 0.2774, 0.5815, -1.8443 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_karolla_F_Clip", slot = "inner", option = "front", sizeM = { 1.5616, 0.1315, 0.2788 }, offsetM = { -0.0005, 0.5462, -1.7934 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_karolla_F_Core", slot = "inner", option = "front", sizeM = { 0.6855, 0.289, 0.0333 }, offsetM = { 0.014, 0.4039, -1.8558 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_F_CoreBack", slot = "inner", option = "front", sizeM = { 0.5987, 0.2728, 0.0037 }, offsetM = { 0, 0.404, -1.8427 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_karolla_F_Foam", slot = "inner", option = "front", sizeM = { 1.0562, 0.0666, 0.0888 }, offsetM = { 0, 0.4053, -1.9969 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_karolla_F_Horn", slot = "inner", option = "front", sizeM = { 1.1508, 0.0881, 0.0685 }, offsetM = { 0, 0.3564, -1.8967 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_karolla_F_Hose", slot = "inner", option = "front", sizeM = { 1.3115, 0.3434, 0.1337 }, offsetM = { 0.0152, 0.4182, -1.8639 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_karolla_F_Loom", slot = "inner", option = "front", sizeM = { 1.2032, 0.2456, 0.1235 }, offsetM = { 0, 0.4414, -1.8719 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_karolla_F_Pipe", slot = "inner", option = "front", sizeM = { 0.1114, 0.321, 0.084 }, offsetM = { 0.3415, 0.4426, -1.8362 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_karolla_F_PlugB", slot = "inner", option = "front", sizeM = { 0.0308, 0.037, 0.0363 }, offsetM = { 0.6667, 0.2638, -1.8709 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_karolla_F_PlugO", slot = "inner", option = "front", sizeM = { 1.1846, 0.1889, 0.0722 }, offsetM = { 0, 0.3902, -1.9093 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_karolla_F_PlugY", slot = "inner", option = "front", sizeM = { 1.0776, 0.1453, 0.078 }, offsetM = { 0, 0.4135, -1.8898 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_karolla_F_Primer", slot = "inner", option = "front", sizeM = { 1.4694, 0.0223, 0.2283 }, offsetM = { 0, 0.4861, -1.762 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_karolla_F_Rail", slot = "inner", option = "front", sizeM = { 0.9887, 0.1185, 0.3201 }, offsetM = { 0, 0.4045, -1.6615 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_karolla_F_Steel", slot = "inner", option = "front", sizeM = { 1.0659, 0.2864, 0.1464 }, offsetM = { 0, 0.4663, -1.9285 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_karolla_F_Tray", slot = "inner", option = "front", sizeM = { 1.1883, 0.0186, 0.5736 }, offsetM = { 0, 0.2153, -1.7293 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_karolla_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.3635, 0.2427, 1.0546 }, offsetM = { -0.0041, 0.7328, -1.4257 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_karolla_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.3639, 0.2051, 0.9822 }, offsetM = { -0.0041, 0.7514, -1.4203 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_karolla_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.2012, 0.0626, 0.4012 }, offsetM = { 0, 0.934, 1.8859 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_karolla_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.2012, 0.0642, 0.4013 }, offsetM = { 0, 0.9332, 1.8859 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_karolla_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 0.9216, 0.0682, 1.2011 }, offsetM = { 0, 1.3048, 0.4499 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_karolla_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 0.9217, 0.0693, 1.1702 }, offsetM = { 0, 1.3054, 0.4344 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_karolla_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.122, 0.1425, 0.7721 }, offsetM = { -0.0087, 0.7442, -1.4848 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	G_Frame = { mesh = "SK_karolla_G_Frame", slot = "grille", option = "black mesh", sizeM = { 0.674, 0.1, 0.0727 }, offsetM = { -0.005, 0.5374, -1.9758 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	G_Mesh = { mesh = "SK_karolla_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.6399, 0.0679, 0.038 }, offsetM = { -0.0048, 0.5373, -1.96 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { 0, 0.3997, -2.1036 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { 0, 0.4197, 2.2498 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	N_Black_L = { mesh = "SK_karolla_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.127, 0.5011, 0.7384 }, offsetM = { -0.7084, 0.519, -1.2324 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_karolla_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.127, 0.5011, 0.7384 }, offsetM = { 0.7084, 0.519, -1.2324 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Boot = { mesh = "SK_karolla_N_Boot", slot = "misc_rear", option = "on", sizeM = { 1.14, 0.0835, 0.1117 }, offsetM = { 0, 0.9421, 2.0705 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_karolla_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.085, 0.1778, 0.8543 }, offsetM = { -0.6876, 0.636, -1.3155 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_karolla_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.085, 0.1778, 0.8543 }, offsetM = { 0.6876, 0.636, -1.3155 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_karolla_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.1323, 0.5823, 0.8224 }, offsetM = { -0.6742, 0.4919, -1.2522 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_karolla_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.1323, 0.5823, 0.8224 }, offsetM = { 0.6742, 0.4919, -1.2522 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.0194, 0.0135, 0.0268 }, offsetM = { -0.7095, 0.6803, -1.2526 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.0194, 0.0135, 0.0268 }, offsetM = { 0.7095, 0.6803, -1.2526 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_karolla_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1155, 0.4237, 0.7598 }, offsetM = { -0.6764, 0.5667, -1.2388 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_karolla_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1155, 0.4237, 0.7598 }, offsetM = { 0.6764, 0.5667, -1.2388 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Beam = { mesh = "SK_karolla_R_Beam", slot = "inner", option = "rear", sizeM = { 1.1025, 0.0798, 0.1422 }, offsetM = { 0, 0.4492, 2.079 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_karolla_R_Black", slot = "inner", option = "rear", sizeM = { 1.5529, 0.1521, 0.3685 }, offsetM = { 0, 0.5088, 1.8263 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_karolla_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.0165, 0.0765, 0.02 }, offsetM = { 0, 0.4474, 2.0456 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Bolts_underbody = { mesh = "SK_karolla_R_Bolts_underbody", slot = "inner", option = "underbody", sizeM = { 0.2264, 0.2163, 0.008 }, offsetM = { 0, 0.2946, 1.3245 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_R_Clip", slot = "inner", option = "rear", sizeM = { 1.4921, 0.0078, 0.0199 }, offsetM = { 0, 0.572, 1.8942 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_karolla_R_Foam", slot = "inner", option = "rear", sizeM = { 1.0109, 0.0293, 0.0674 }, offsetM = { 0, 0.4609, 2.1399 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Foil = { mesh = "SK_karolla_R_Foil", slot = "inner", option = "rear", sizeM = { 1.2427, 0.0216, 0.4879 }, offsetM = { 0, 0.361, 1.8292 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_Hole = { mesh = "SK_karolla_R_Hole", slot = "inner", option = "rear", sizeM = { 0.7855, 0.0152, 0.0279 }, offsetM = { 0, 0.4474, 2.1265 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_karolla_R_Loom", slot = "inner", option = "rear", sizeM = { 1.2058, 0.2241, 0.1277 }, offsetM = { 0, 0.5054, 2.0483 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_karolla_R_Panel", slot = "inner", option = "rear", sizeM = { 1.5457, 0.3229, 0.448 }, offsetM = { 0, 0.5093, 1.8402 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_karolla_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.1184, 0.0165, 0.0239 }, offsetM = { 0, 0.5505, 2.016 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.0218, 0.0176, 0.0188 }, offsetM = { 0.0907, 0.3888, 2.1104 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_karolla_R_Rubber", slot = "inner", option = "rear", sizeM = { 0.8309, 0.1977, 0.3951 }, offsetM = { 0, 0.4247, 1.8354 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Seam = { mesh = "SK_karolla_R_Seam", slot = "inner", option = "rear", sizeM = { 0.256, 0.15, 0.292 }, offsetM = { 0.43, 0.2667, 1.58 }, color = Color3.fromRGB(120, 118, 112), material = Enum.Material.Metal },
	R_Sil = { mesh = "SK_karolla_R_Sil", slot = "inner", option = "rear", sizeM = { 0.5317, 0.1614, 1.1786 }, offsetM = { 0.2891, 0.2585, 1.3179 }, color = Color3.fromRGB(150, 150, 148), material = Enum.Material.Metal },
	R_Steel = { mesh = "SK_karolla_R_Steel", slot = "inner", option = "rear", sizeM = { 0.8581, 0.0458, 0.4748 }, offsetM = { 0, 0.3542, 1.8839 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_karolla_R_Tub", slot = "inner", option = "rear", sizeM = { 0.6531, 0.0937, 0.665 }, offsetM = { 0, 0.3186, 1.7335 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_karolla_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.147, 0.1653, 2.6751 }, offsetM = { 0, 0.279, -0.0099 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Axle = { mesh = "SK_karolla_S_Axle", slot = "inner", option = "underbody", sizeM = { 1.32, 0.26, 2.0964 }, offsetM = { 0, 0.2946, 0.3143 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_karolla_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.067, 0.0357, 0.3014 }, offsetM = { 0, 0.2589, -1.1576 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Cover = { mesh = "SK_karolla_S_Cover", slot = "inner", option = "underbody", sizeM = { 0.224, 0.2224, 0.056 }, offsetM = { 0, 0.2946, 1.3395 }, color = Color3.fromRGB(168, 30, 26), material = Enum.Material.SmoothPlastic },
	S_Damper = { mesh = "SK_karolla_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.0601, 0.3127, 2.5709 }, offsetM = { 0, 0.4735, 0.0063 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { mesh = "SK_karolla_S_Rod", slot = "inner", option = "underbody", sizeM = { 0.9714, 0.1621, 2.4901 }, offsetM = { 0, 0.5493, 0.008 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_karolla_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.0508, 0.2013, 2.5651 }, offsetM = { 0.0014, 0.5219, 0.007 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	T_Blue = { mesh = "SK_karolla_T_Blue", slot = "misc_engine", option = "on", sizeM = { 0.7016, 0.3559, 0.5039 }, offsetM = { 0.0719, 0.5625, -1.5904 }, color = Color3.fromRGB(28, 74, 176), material = Enum.Material.SmoothPlastic },
	T_Cold = { mesh = "SK_karolla_T_Cold", slot = "misc_engine", option = "on", sizeM = { 0.098, 0.1481, 0.152 }, offsetM = { 0.0399, 0.5981, -1.6562 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	T_Core = { mesh = "SK_karolla_T_Core", slot = "misc_front", option = "on", sizeM = { 0.6168, 0.1607, 0.0463 }, offsetM = { 0, 0.3249, -1.9843 }, color = Color3.fromRGB(176, 180, 184), material = Enum.Material.Metal },
	T_CoreBack = { mesh = "SK_karolla_T_CoreBack", slot = "misc_front", option = "on", sizeM = { 0.6168, 0.1666, 0.0111 }, offsetM = { 0, 0.3249, -1.9677 }, color = Color3.fromRGB(60, 63, 66), material = Enum.Material.Metal },
	T_Filter = { mesh = "SK_karolla_T_Filter", slot = "misc_engine", option = "on", sizeM = { 0.1088, 0.0809, 0.0926 }, offsetM = { -0.059, 0.605, -1.6641 }, color = Color3.fromRGB(172, 30, 28), material = Enum.Material.Fabric },
	T_Hot = { mesh = "SK_karolla_T_Hot", slot = "misc_engine", option = "on", sizeM = { 0.1526, 0.3557, 0.211 }, offsetM = { 0.1788, 0.4977, -1.6563 }, color = Color3.fromRGB(104, 84, 70), material = Enum.Material.CorrodedMetal },
	T_Pipe = { mesh = "SK_karolla_T_Pipe", slot = "misc_engine", option = "on", sizeM = { 0.8664, 0.3782, 0.6588 }, offsetM = { 0.0193, 0.5507, -1.568 }, color = Color3.fromRGB(206, 208, 212), material = Enum.Material.Metal },
	T_Steel = { mesh = "SK_karolla_T_Steel", slot = "misc_engine", option = "on", sizeM = { 0.6867, 0.3589, 0.4986 }, offsetM = { 0.0712, 0.5625, -1.5946 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	T_Tank = { mesh = "SK_karolla_T_Tank", slot = "misc_front", option = "on", sizeM = { 0.8528, 0.174, 0.1402 }, offsetM = { 0, 0.3249, -1.9509 }, color = Color3.fromRGB(206, 208, 212), material = Enum.Material.Metal },
	Tow_BoltsF = { mesh = "SK_karolla_Tow_BoltsF", slot = "misc_front", option = "on", sizeM = { 0.0208, 0.02, 0.024 }, offsetM = { 0.42, 0.2652, -2.0111 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	Tow_StrapF = { mesh = "SK_Tow_StrapF", slot = "misc_front", option = "on", sizeM = { 0.048, 0.0993, 0.2168 }, offsetM = { 0.42, 0.2182, -2.0195 }, color = Color3.fromRGB(186, 24, 28), material = Enum.Material.Fabric },
	Trim_31_CutB = { mesh = "SK_karolla_Trim_31_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 0.9743, 0.0298, 0.0359 }, offsetM = { 0, 0.3198, 2.1992 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_31_CutL = { mesh = "SK_karolla_Trim_31_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.3035, 0.2603, 0.6788 }, offsetM = { 0.1646, 0.2592, 1.8778 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_31_CutR = { mesh = "SK_karolla_Trim_31_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.3052, 0.2602, 0.6769 }, offsetM = { -0.1655, 0.2585, 1.8787 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	U_Clip = { mesh = "SK_karolla_U_Clip", slot = "inner", option = "underbody", sizeM = { 1.4384, 0.2843, 3.1163 }, offsetM = { 0, 0.5199, 0.0157 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	U_Liner_F = { mesh = "SK_karolla_U_Liner_F", slot = "inner", option = "underbody", sizeM = { 1.5522, 0.4686, 0.6273 }, offsetM = { 0, 0.4376, -1.2289 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Liner_R = { mesh = "SK_karolla_U_Liner_R", slot = "inner", option = "underbody", sizeM = { 1.5522, 0.4621, 2.5573 }, offsetM = { 0, 0.4343, 0.3138 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Pan = { mesh = "SK_karolla_U_Pan", slot = "inner", option = "underbody", sizeM = { 1.4523, 0.1381, 3.5611 }, offsetM = { 0, 0.2479, 0.3045 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Pipe = { mesh = "SK_karolla_U_Pipe", slot = "inner", option = "underbody", sizeM = { 0.1563, 0.0983, 1.6295 }, offsetM = { 0.0282, 0.1606, -0.2509 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	U_Rail = { mesh = "SK_karolla_U_Rail", slot = "inner", option = "underbody", sizeM = { 1.2895, 0.1411, 3.1359 }, offsetM = { 0, 0.212, 0.1449 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Tank = { mesh = "SK_karolla_U_Tank", slot = "inner", option = "underbody", sizeM = { 0.7899, 0.0626, 0.3726 }, offsetM = { 0, 0.1829, 0.7267 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	V_Bolts = { mesh = "SK_V_Bolts", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0124, 0.0999, 0.1064 }, offsetM = { -0.0121, -0.0046, 0 }, color = Color3.fromRGB(60, 62, 65), material = Enum.Material.Metal },
	V_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0533, 0.263, 0.2736 }, offsetM = { 0.0501, 0, 0.0053 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	V_Rim = { mesh = "SK_V_Rim", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.1661, 0.4513, 0.4513 }, offsetM = { 0.0345, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	V_Tyre = { mesh = "SK_V_Tyre", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.1962, 0.589, 0.589 }, offsetM = { 0.0307, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Disc_Alloy7 = { mesh = "SK_D_Disc", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.0533, 0.263, 0.2736 }, offsetM = { -0.0006, 0, 0.0053 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi18 = { mesh = "SK_D_Disc", slot = "wheels", option = "multi-spoke", sizeM = { 0.0533, 0.263, 0.2736 }, offsetM = { 0.001, 0, 0.0053 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi19 = { mesh = "SK_D_Disc", slot = "wheels", option = "twin-spoke", sizeM = { 0.0533, 0.263, 0.2736 }, offsetM = { 0.0005, 0, 0.0053 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { mesh = "SK_W_Rim_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.1652, 0.3696, 0.3696 }, offsetM = { 0.0323, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	W_Rim_Multi18 = { mesh = "SK_W_Rim_Multi18", slot = "wheels", option = "multi-spoke", sizeM = { 0.1688, 0.414, 0.414 }, offsetM = { 0.0321, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Rim_Multi19 = { mesh = "SK_W_Rim_Multi19", slot = "wheels", option = "twin-spoke", sizeM = { 0.1688, 0.4371, 0.4371 }, offsetM = { 0.0316, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Tyre_16_Alloy7 = { mesh = "SK_W_Tyre_16_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.1939, 0.589, 0.589 }, offsetM = { 0.0296, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_18_Multi18 = { mesh = "SK_D_Tyre", slot = "wheels", option = "multi-spoke", sizeM = { 0.1972, 0.589, 0.589 }, offsetM = { 0.0312, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_19_Multi19 = { mesh = "SK_V_Tyre", slot = "wheels", option = "twin-spoke", sizeM = { 0.1962, 0.589, 0.589 }, offsetM = { 0.0307, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Arch_R_L = { mesh = "SK_karolla_Arch_R_L", slot = "misc_sides", option = "on", sizeM = { 1.7664, 0.3062, 0.6941 }, offsetM = { -0.0009, 0.4928, 1.1886 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Arch_R_L_Bolts = { mesh = "SK_karolla_Arch_R_L_Bolts", slot = "misc_sides", option = "on", sizeM = { 1.7304, 0.2433, 0.6663 }, offsetM = { -0.0009, 0.5142, 1.1977 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	B_Backing = { mesh = "SK_B_Backing_v2", slot = "wheels", option = "black steel", sizeM = { 0.0212, 0.3321, 0.3321 }, offsetM = { 0.0091, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.072, 0.224, 0.1517 }, offsetM = { -0.0094, -0.0559, 0.0159 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0675, 0.3549, 0.3549 }, offsetM = { 0.0293, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	E_Black_engine = { mesh = "SK_karolla_E_Black_engine", slot = "inner", option = "engine", sizeM = { 0.9582, 0.1616, 0.4845 }, offsetM = { -0.0079, 0.6648, -1.5694 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	Street_Mouth_CutB = { mesh = "SK_karolla_Street_Mouth_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 0.9155, 0.255, 0.1827 }, offsetM = { 0, 0.3079, -1.9816 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Street_Mouth_CutL = { mesh = "SK_karolla_Street_Mouth_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.2451, 0.2718, 0.4944 }, offsetM = { 0.1648, 0.2995, -1.8258 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Street_Mouth_CutR = { mesh = "SK_karolla_Street_Mouth_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.2536, 0.2725, 0.4961 }, offsetM = { -0.169, 0.2991, -1.8249 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Body_12_Rest = { mesh = "SK_karolla_Body_12_Rest", slot = "split", option = "Body_12", sizeM = { 1.6939, 1.1659, 3.043 }, offsetM = { -0.0015, 0.7537, 0.6096 }, like = "Body_12", store = true },
	Fender_L = { mesh = "SK_karolla_Fender_L", slot = "split", option = "Body_12", sizeM = { 0.1995, 0.5154, 1.0087 }, offsetM = { -0.7527, 0.5502, -1.3663 }, like = "Body_12", store = true },
	Fender_R = { mesh = "SK_karolla_Fender_R", slot = "split", option = "Body_12", sizeM = { 0.2018, 0.5193, 1.0103 }, offsetM = { 0.7443, 0.549, -1.3672 }, like = "Body_12", store = true },
} :: { [string]: Piece }

return kit
