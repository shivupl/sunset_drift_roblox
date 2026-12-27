--!strict
-- kabris: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "kabris"
kit.theme = "Stripped back"

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Barred nose", what = "Grille thrown away for two red steel bars, plus a tow strap.", hides = {}, sets = { grille = "removed" } },
	misc_rear = { name = "Bare back end", what = "Rear bumper gone, red steel beam and chain-hung silencers on show, tow strap.", hides = { "R_Beam*" }, sets = { rear_bumper = "off" } },
	misc_sides = { name = "Red mud flaps", what = "Big red rubber flaps behind all four wheels.", hides = {}, sets = {  } },
	misc_engine = { name = "Twin red filters", what = "Stock filter box out, two open filters on polished pipes.", hides = { "E_Duct" }, sets = {  } },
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
	Body_12 = { "Body_12_Rest", "SideVent_L" },
	Body_14 = { "Body_14_Rest", "Fender_L", "Fender_R" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "Body_13", "Trim_13", "Trim_14", "Trim_15" },
		["left corner cut"] = { "Body_13", "Trim_13", "Trim_14", "Trim_15" },
		["right corner cut"] = { "Body_13", "Trim_13", "Trim_14", "Trim_15" },
		["both corners cut"] = { "Body_13", "Trim_13", "Trim_14", "Trim_15" },
	},
	rear_bumper = {
		off = { "Body_11", "Trim_12" },
		["left corner cut"] = { "Body_11", "Trim_12" },
		["right corner cut"] = { "Body_11", "Trim_12" },
		["both corners cut"] = { "Body_11", "Trim_12" },
	},
	fenders = {
		["left off"] = { "Fender_L", "SideVent_L" },
		["right off"] = { "Body_12_Rest", "Fender_R" },
		["both off"] = { "Body_12_Rest", "Fender_L", "Fender_R", "SideVent_L" },
	},
	bonnet = {
		off = { "Body_10", "Trim_9" },
		hammered = { "Body_10", "Trim_9" },
	},
	grille = {
		removed = { "Trim_10", "Trim_11" },
		["black mesh"] = { "Trim_10", "Trim_11" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "Interior_33" } :: { string }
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
	{ slot = "front_bumper", option = "off", hide = { "G_*" } },
	{ slot = "rear_bumper", option = "off", hide = { "Holder_Rear" } },
	{ slot = "front_bumper", option = "off", hide = { "Tow_StrapF", "Tow_BoltsF" } },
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
			Body_13 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_13_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_13_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_13_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
		},
	},
	bonnet_finish = {
		["satin black"] = {
			Body_10 = { color = Color3.fromRGB(18, 19, 21), material = Enum.Material.SmoothPlastic, transparency = 0 },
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
	bodyLevelM = { front = 0.006, rear = -0.006 },
	clearanceM = { front = 0.175, rear = 0.191 },
	wheelRadiusM = 0.3574,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -65, -60, -57, -55, -52, -65, -60, -57, -55, -52, -67, -60, -57, -55, -52, -67, -62, -57, -55, -52, -67, -62, -60, -55, -52, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -37, -35, -32, -30, -42, -40, -35, -32, -30, -42, -40, -35, -32, -30 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -77, -80, -80, -80, -80, -75, -80, -80, -80, -80, -75, -80, -80, -80, -80, -75, -70, -65, -60, -57, -55, -70, -65, -60, -55, -55, -70, -65, -60, -55, -52, -72, -65, -60, -57, -52, -72, -67, -62, -57, -55, -42, -40, -37, -35, -32, -42, -40, -37, -32, -30, -42, -40, -37, -32, -30, -42, -42, -37, -35, -30, -42, -42, -37, -35, -30 },
				["multi-spoke"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -67, -62, -60, -57, -52, -67, -62, -57, -55, -52, -67, -65, -60, -55, -52, -70, -65, -60, -55, -52, -70, -65, -60, -55, -52, -37, -37, -35, -32, -30, -37, -37, -35, -32, -30, -40, -37, -35, -32, -30, -37, -37, -35, -32, -27, -37, -37, -37, -32, -30 },
				["twin-spoke"] = { -80, -80, -80, -77, -77, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -72, -80, -80, -80, -77, -75, -67, -62, -57, -55, -52, -67, -62, -57, -55, -52, -67, -62, -57, -52, -50, -70, -65, -60, -55, -50, -70, -65, -60, -55, -52, -37, -37, -35, -32, -30, -37, -37, -35, -32, -30, -37, -37, -35, -30, -27, -37, -37, -35, -32, -27, -37, -37, -35, -32, -27 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -67, -62, -60, -57, -52, -67, -62, -57, -55, -52, -67, -65, -60, -55, -52, -70, -65, -60, -55, -52, -70, -65, -60, -55, -52, -37, -37, -35, -32, -30, -37, -37, -35, -32, -30, -40, -37, -35, -32, -30, -37, -37, -35, -32, -27, -37, -37, -37, -32, -30 },
				["chrome five-spoke"] = { -80, -80, -80, -77, -77, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -72, -80, -80, -80, -77, -75, -67, -62, -57, -55, -52, -67, -62, -57, -55, -52, -67, -62, -57, -52, -50, -70, -65, -60, -55, -50, -70, -65, -60, -55, -52, -37, -37, -35, -32, -30, -37, -37, -35, -32, -30, -37, -37, -35, -30, -27, -37, -37, -35, -32, -27, -37, -37, -35, -32, -27 },
				["black steel"] = { -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -70, -65, -60, -57, -55, -70, -67, -62, -57, -55, -72, -67, -62, -57, -55, -75, -67, -62, -57, -55, -75, -70, -65, -60, -55, -42, -42, -37, -35, -32, -42, -42, -37, -35, -32, -42, -42, -40, -35, -32, -42, -42, -40, -35, -32, -42, -42, -40, -35, -32 },
			},
			rear = {
				stock = { -80, -80, -72, -70, -70, -80, -80, -77, -70, -67, -80, -80, -80, -72, -67, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -65, -55, -50, -50, -50, -77, -57, -52, -47, -45, -75, -75, -55, -50, -45, -72, -72, -72, -55, -47, -70, -70, -70, -67, -52, -40, -32, -27, -27, -27, -47, -37, -30, -25, -25, -42, -45, -32, -27, -22, -40, -40, -40, -30, -25, -37, -37, -37, -37, -30 },
				["7-spoke alloy"] = { -80, -80, -77, -72, -72, -80, -80, -80, -72, -70, -80, -80, -80, -80, -70, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -65, -52, -52, -50, -80, -80, -60, -50, -47, -77, -77, -77, -57, -47, -72, -72, -75, -72, -57, -70, -70, -70, -70, -70, -52, -35, -30, -30, -30, -50, -50, -32, -25, -25, -45, -45, -45, -32, -22, -42, -42, -42, -42, -30, -40, -40, -40, -40, -40 },
				["multi-spoke"] = { -80, -80, -75, -72, -72, -80, -80, -80, -70, -70, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -62, -52, -52, -50, -80, -80, -60, -47, -47, -77, -77, -75, -57, -45, -72, -72, -72, -70, -55, -70, -70, -70, -70, -67, -52, -32, -30, -30, -30, -50, -50, -30, -25, -25, -45, -45, -45, -30, -22, -42, -42, -42, -40, -27, -37, -37, -37, -37, -37 },
				["twin-spoke"] = { -80, -80, -75, -72, -72, -80, -80, -80, -70, -70, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -60, -52, -52, -50, -80, -75, -57, -47, -47, -77, -77, -70, -55, -42, -72, -72, -72, -70, -55, -70, -70, -70, -70, -65, -50, -32, -30, -30, -30, -50, -47, -30, -25, -25, -45, -45, -42, -27, -22, -40, -40, -40, -40, -27, -37, -37, -37, -37, -35 },
				["deep-dish mesh"] = { -80, -80, -75, -72, -72, -80, -80, -80, -70, -70, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -62, -52, -52, -50, -80, -80, -60, -47, -47, -77, -77, -75, -57, -45, -72, -72, -72, -70, -55, -70, -70, -70, -70, -67, -52, -32, -30, -30, -30, -50, -50, -30, -25, -25, -45, -45, -45, -30, -22, -42, -42, -42, -40, -27, -37, -37, -37, -37, -37 },
				["chrome five-spoke"] = { -80, -80, -75, -72, -72, -80, -80, -80, -70, -70, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -60, -52, -52, -50, -80, -75, -57, -47, -47, -77, -77, -70, -55, -42, -72, -72, -72, -70, -55, -70, -70, -70, -70, -65, -50, -32, -30, -30, -30, -50, -47, -30, -25, -25, -45, -45, -42, -27, -22, -40, -40, -40, -40, -27, -37, -37, -37, -37, -35 },
				["black steel"] = { -80, -80, -80, -72, -72, -80, -80, -80, -77, -70, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -67, -57, -50, -50, -80, -80, -65, -52, -47, -75, -75, -77, -62, -50, -72, -72, -72, -72, -60, -70, -70, -70, -70, -70, -52, -40, -32, -30, -27, -47, -47, -37, -30, -25, -45, -45, -45, -35, -27, -42, -42, -42, -42, -35, -40, -40, -40, -40, -40 },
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
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.1786, 0.4481, 0.4481 }, offsetM = { -0.0019, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.2373, 0.7148, 0.7148 }, offsetM = { 0.0013, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Body_11_CutB = { mesh = "SK_kabris_Body_11_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.2426, 0.5156, 0.2106 }, offsetM = { 0, 0.5647, 2.6567 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutB_Edge = { mesh = "SK_kabris_Body_11_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.248, 0.4257, 0.1252 }, offsetM = { -0.0001, 0.6104, 2.6132 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_11_CutL = { mesh = "SK_kabris_Body_11_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.5883, 0.5909, 1.0071 }, offsetM = { 0.1729, 0.527, 2.2585 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutL_Edge = { mesh = "SK_kabris_Body_11_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.062, 0.4255, 0.1246 }, offsetM = { -0.5931, 0.6105, 2.6129 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_11_CutR = { mesh = "SK_kabris_Body_11_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.5863, 0.5907, 1.0071 }, offsetM = { -0.1719, 0.5271, 2.2585 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_11_CutR_Edge = { mesh = "SK_kabris_Body_11_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.0618, 0.4254, 0.1243 }, offsetM = { 0.593, 0.6103, 2.6137 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_13_CutB = { mesh = "SK_kabris_Body_13_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0526, 0.4096, 0.2906 }, offsetM = { 0, 0.405, -2.3129 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_13_CutB_Edge = { mesh = "SK_kabris_Body_13_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0571, 0.4112, 0.202 }, offsetM = { 0, 0.405, -2.2683 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_13_CutL = { mesh = "SK_kabris_Body_13_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4814, 0.4627, 0.693 }, offsetM = { 0.2144, 0.4298, -2.1117 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_13_CutL_Edge = { mesh = "SK_kabris_Body_13_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0462, 0.411, 0.2009 }, offsetM = { -0.5054, 0.4051, -2.2678 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_13_CutR = { mesh = "SK_kabris_Body_13_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4794, 0.4627, 0.693 }, offsetM = { -0.2134, 0.4301, -2.1117 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_13_CutR_Edge = { mesh = "SK_kabris_Body_13_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0462, 0.4108, 0.2013 }, offsetM = { 0.5054, 0.4049, -2.2687 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Bonnet_Hammered = { mesh = "SK_kabris_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.5245, 0.4989, 1.4304 }, offsetM = { 0.001, 0.7943, -1.6817 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Bonnet_Hammered_1 = { mesh = "SK_kabris_Bonnet_Hammered_1", slot = "bonnet", option = "hammered", sizeM = { 1.5246, 0.4886, 1.4322 }, offsetM = { 0.001, 0.7936, -1.6812 }, color = Color3.fromRGB(0, 0, 0), material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1294, 0.5089, 0.5089 }, offsetM = { 0.0517, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0189, 0.4536, 0.4548 }, offsetM = { -0.0289, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0647, 0.3191, 0.3321 }, offsetM = { 0.0495, 0, 0.0065 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0895, 0.5175, 0.5175 }, offsetM = { -0.0556, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.2394, 0.7148, 0.7148 }, offsetM = { 0.0023, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_kabris_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.5334, 0.4619, 1.4123 }, offsetM = { 0.001, 0.8167, -1.6737 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_kabris_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.322, 0.0515, 0.4317 }, offsetM = { 0, 1.1472, 2.3014 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_kabris_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.2426, 0.7668, 1.1065 }, offsetM = { -0.8583, 0.5707, -1.4252 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_kabris_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.2423, 0.7668, 1.1064 }, offsetM = { 0.8605, 0.5707, -1.4252 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_kabris_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 0.6186, 0.4621, 0.6629 }, offsetM = { -0.6435, 0.4338, -2.1067 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_kabris_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 0.6174, 0.462, 0.6623 }, offsetM = { 0.6485, 0.4335, -2.1059 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_kabris_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 1.6824, 0.5816, 0.8396 }, offsetM = { -0.1281, 0.5347, 2.1845 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_kabris_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 0.5282, 0.5957, 0.9404 }, offsetM = { 0.7075, 0.5273, 2.2323 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_kabris_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.2643, 0.3088, 0.8236 }, offsetM = { 0.0011, 1.3134, 1.6449 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_kabris_Dust_Roof", slot = "dust", option = "on", sizeM = { 1.1818, 0.1131, 1.4028 }, offsetM = { 0, 1.4796, 0.5599 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_kabris_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.4156, 0.3609, 0.7523 }, offsetM = { 0.0011, 1.2329, -0.6274 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_kabris_Dust_Side_L", slot = "dust", option = "on", sizeM = { 0.1782, 0.7695, 3.2086 }, offsetM = { -0.8987, 0.57, 0.7302 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_kabris_Dust_Side_R", slot = "dust", option = "on", sizeM = { 0.4425, 0.7695, 3.4701 }, offsetM = { 0.7689, 0.57, 0.8627 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_kabris_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4, 0.8772, -1.25 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_kabris_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.7269, 0.5874, 1.0637 }, offsetM = { -0.0743, 0.6041, -1.6018 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_kabris_E_Battery", slot = "inner", option = "engine", sizeM = { 0.1615, 0.1586, 0.2226 }, offsetM = { -0.5524, 0.7479, -1.8988 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_kabris_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.1563, 0.0352, 0.2176 }, offsetM = { -0.5524, 0.814, -1.8988 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_kabris_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4, 0.9572, -1.275 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Black_engine = { mesh = "SK_kabris_E_Black_engine", slot = "inner", option = "engine", sizeM = { 1.0141, 0.1293, 0.8187 }, offsetM = { 0.0344, 0.7782, -1.7323 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_E_Block", slot = "inner", option = "engine", sizeM = { 0.34, 0.22, 0.56 }, offsetM = { 0, 0.6528, -1.56 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Bolts = { mesh = "SK_kabris_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.3946, 0.1196, 0.5004 }, offsetM = { 0, 0.8176, -1.56 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_kabris_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.8772, -1.165 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4, 0.9272, -1.255 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_kabris_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.1996, 0.1607, 0.1827 }, offsetM = { 0.562, 0.7521, -1.9795 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_kabris_E_Brace", slot = "brace", option = "bar", sizeM = { 1.4341, 0.0743, 0.176 }, offsetM = { 0, 0.9023, -1.501 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_Clip = { mesh = "SK_kabris_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.911, 0.166, 0.004 }, offsetM = { 0.0562, 0.8322, -1.116 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Cover = { mesh = "SK_kabris_E_Cover", slot = "inner", option = "engine", sizeM = { 0.6148, 0.1083, 0.53 }, offsetM = { 0, 0.7748, -1.56 }, color = Color3.fromRGB(40, 42, 45), material = Enum.Material.Metal },
	E_Dark = { mesh = "SK_kabris_E_Dark", slot = "inner", option = "engine", sizeM = { 1.0943, 0.5616, 1.0028 }, offsetM = { 0, 0.552, -1.6014 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Duct = { mesh = "SK_kabris_E_Duct", slot = "inner", option = "engine", sizeM = { 0.5896, 0.1299, 0.2602 }, offsetM = { -0.2459, 0.8228, -1.9252 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_kabris_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.21, 0.8629, -1.181 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_kabris_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.7386, 0.2507, 0.1355 }, offsetM = { 0.1394, 0.7199, -2.0324 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_kabris_E_Label", slot = "inner", option = "engine", sizeM = { 0.0938, 0.0123, 0.1014 }, offsetM = { -0.4013, 0.8212, -2.0234 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_kabris_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0178, 0.0233, 0.1645 }, offsetM = { -0.5889, 0.82, -1.8956 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Lead8 = { mesh = "SK_kabris_E_Lead8", slot = "inner", option = "engine", sizeM = { 0.6822, 0.1233, 0.4367 }, offsetM = { 0, 0.7638, -1.566 }, color = Color3.fromRGB(28, 60, 150), material = Enum.Material.SmoothPlastic },
	E_Loom = { mesh = "SK_kabris_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.4023, 0.1247, 0.0942 }, offsetM = { -0.0001, 0.9125, -1.1707 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_kabris_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.8537, 0.0986, 0.7718 }, offsetM = { -0.2269, 0.7928, -1.6554 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Manifold = { mesh = "SK_kabris_E_Manifold", slot = "inner", option = "engine", sizeM = { 0.3726, 0.1234, 0.5 }, offsetM = { 0, 0.8366, -1.56 }, color = Color3.fromRGB(30, 31, 34), material = Enum.Material.SmoothPlastic },
	E_OilCap = { mesh = "SK_kabris_E_OilCap", slot = "inner", option = "engine", sizeM = { 0.06, 0.028, 0.0585 }, offsetM = { 0.245, 0.8288, -1.76 }, color = Color3.fromRGB(222, 190, 40), material = Enum.Material.SmoothPlastic },
	E_Pad = { mesh = "SK_kabris_E_Pad", slot = "inner", option = "firewall", sizeM = { 1.0154, 0.24, 0.022 }, offsetM = { 0.06, 0.8372, -1.104 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_kabris_E_Paint", slot = "inner", option = "engine", sizeM = { 1.5008, 0.4443, 0.9828 }, offsetM = { 0, 0.6576, -1.6014 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_kabris_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.0499, 0.8748, -1.2108 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_kabris_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0447, 0.0177, 0.0427 }, offsetM = { 0.6253, 0.79, -1.9036 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_kabris_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.0335, 0.098, 0.0169 }, offsetM = { -0.2138, 0.8509, -1.315 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_kabris_E_Red", slot = "inner", option = "engine", sizeM = { 0.9076, 0.1343, 0.6503 }, offsetM = { -0.159, 0.8226, -1.6631 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_kabris_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.3132, 0.4471, 0.502 }, offsetM = { 0, 0.6629, -1.722 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Rust = { mesh = "SK_kabris_E_Rust", slot = "inner", option = "engine", sizeM = { 0.7834, 0.2807, 0.6149 }, offsetM = { 0, 0.556, -1.4979 }, color = Color3.fromRGB(118, 78, 54), material = Enum.Material.CorrodedMetal },
	E_Steel = { mesh = "SK_kabris_E_Steel", slot = "inner", option = "engine", sizeM = { 1.2705, 0.4401, 0.522 }, offsetM = { 0, 0.6728, -1.751 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_kabris_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.5562, 0.7368, 0.318 }, offsetM = { 0, 0.6388, -1.001 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Beam = { mesh = "SK_kabris_F_Beam", slot = "inner", option = "front", sizeM = { 1.3366, 0.1252, 0.258 }, offsetM = { 0, 0.4763, -2.2196 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_kabris_F_Black", slot = "inner", option = "front", sizeM = { 1.8213, 0.5388, 0.416 }, offsetM = { 0, 0.4942, -2.0292 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_kabris_F_Bolts", slot = "inner", option = "front", sizeM = { 1.1262, 0.1517, 0.2561 }, offsetM = { 0, 0.4763, -2.2126 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_kabris_F_Bottle", slot = "inner", option = "front", sizeM = { 0.153, 0.313, 0.1686 }, offsetM = { 0.7296, 0.4115, -2.0357 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_kabris_F_Cable", slot = "inner", option = "front", sizeM = { 0.5782, 0.0434, 0.1792 }, offsetM = { 0.3187, 0.7226, -2.1393 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_kabris_F_Clip", slot = "inner", option = "front", sizeM = { 1.7955, 0.1723, 0.3249 }, offsetM = { 0, 0.6731, -2.0176 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_kabris_F_Core", slot = "inner", option = "front", sizeM = { 0.7876, 0.4113, 0.03 }, offsetM = { 0.0161, 0.4704, -2.1762 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_F_CoreBack", slot = "inner", option = "front", sizeM = { 0.6879, 0.3892, 0.004 }, offsetM = { 0, 0.4712, -2.1678 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_kabris_F_Foam", slot = "inner", option = "front", sizeM = { 1.2136, 0.0971, 0.1934 }, offsetM = { 0, 0.4774, -2.2977 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_kabris_F_Horn", slot = "inner", option = "front", sizeM = { 1.3222, 0.1284, 0.0716 }, offsetM = { 0, 0.4061, -2.1412 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_kabris_F_Hose", slot = "inner", option = "front", sizeM = { 1.507, 0.4767, 0.1283 }, offsetM = { 0.0175, 0.4842, -2.0869 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_kabris_F_Loom", slot = "inner", option = "front", sizeM = { 1.3825, 0.3388, 0.1827 }, offsetM = { 0, 0.5204, -2.1666 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_kabris_F_Pipe", slot = "inner", option = "front", sizeM = { 0.128, 0.4444, 0.0843 }, offsetM = { 0.3924, 0.52, -2.1528 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_kabris_F_PlugB", slot = "inner", option = "front", sizeM = { 0.0354, 0.054, 0.0315 }, offsetM = { 0.766, 0.2712, -2.057 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_kabris_F_PlugO", slot = "inner", option = "front", sizeM = { 1.3612, 0.2754, 0.0461 }, offsetM = { 0, 0.4553, -2.1366 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_kabris_F_PlugY", slot = "inner", option = "front", sizeM = { 1.2382, 0.2117, 0.1721 }, offsetM = { 0, 0.4893, -2.1842 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_kabris_F_Primer", slot = "inner", option = "front", sizeM = { 1.664, 0.0319, 0.2643 }, offsetM = { 0.001, 0.5949, -1.9937 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_kabris_F_Rail", slot = "inner", option = "front", sizeM = { 1.136, 0.1727, 0.3244 }, offsetM = { 0, 0.4763, -1.9452 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_kabris_F_Steel", slot = "inner", option = "front", sizeM = { 1.2247, 0.4112, 0.2283 }, offsetM = { 0, 0.5632, -2.2268 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_kabris_F_Tray", slot = "inner", option = "front", sizeM = { 1.3653, 0.0222, 0.6026 }, offsetM = { 0, 0.2029, -2.0361 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_kabris_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.4927, 0.2996, 1.2728 }, offsetM = { 0.0012, 0.8933, -1.6384 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_kabris_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.4932, 0.2634, 1.2397 }, offsetM = { 0.001, 0.9115, -1.6547 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_kabris_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.3209, 0.051, 0.4312 }, offsetM = { 0, 1.1454, 2.3009 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_kabris_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.3212, 0.0512, 0.4311 }, offsetM = { 0, 1.1454, 2.3009 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_kabris_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 1.1122, 0.0935, 1.3833 }, offsetM = { 0.0003, 1.4874, 0.5609 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_kabris_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 1.161, 0.0935, 1.3553 }, offsetM = { 0, 1.4875, 0.5468 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_kabris_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.2204, 0.2259, 0.9702 }, offsetM = { -0.0093, 0.8882, -1.7812 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	Flap = { mesh = "SK_kabris_Flap", slot = "misc_sides", option = "on", sizeM = { 1.9525, 0.2992, 3.0463 }, offsetM = { 0, 0.2254, 0.402 }, color = Color3.fromRGB(168, 24, 26), material = Enum.Material.Rubber },
	Flap_Bar = { mesh = "SK_kabris_Flap_Bar", slot = "misc_sides", option = "on", sizeM = { 1.9325, 0.0233, 3.0229 }, offsetM = { 0, 0.3497, 0.389 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	G_Frame = { mesh = "SK_kabris_G_Frame", slot = "grille", option = "black mesh", sizeM = { 0.774, 0.228, 0.1529 }, offsetM = { 0.005, 0.6898, -2.3158 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	G_Mesh = { mesh = "SK_kabris_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.7442, 0.1965, 0.1201 }, offsetM = { 0.0051, 0.6898, -2.3131 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { 0, 0.5104, -2.4625 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { 0, 0.6004, 2.7612 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	K_Bars = { mesh = "SK_kabris_K_Bars", slot = "misc_front", option = "on", sizeM = { 0.7593, 0.1042, 0.1004 }, offsetM = { 0, 0.6965, -2.2973 }, color = Color3.fromRGB(176, 28, 26), material = Enum.Material.Metal },
	K_Beam = { mesh = "SK_kabris_K_Beam", slot = "misc_rear", option = "on", sizeM = { 1.2667, 0.1406, 0.1291 }, offsetM = { 0, 0.5532, 2.5542 }, color = Color3.fromRGB(176, 28, 26), material = Enum.Material.Metal },
	K_Chain = { mesh = "SK_kabris_K_Chain", slot = "misc_rear", option = "on", sizeM = { 1.1595, 0.1938, 0.0203 }, offsetM = { 0, 0.4255, 2.4535 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	M_Filter = { mesh = "SK_kabris_M_Filter", slot = "misc_engine", option = "on", sizeM = { 0.969, 0.132, 0.132 }, offsetM = { 0, 0.8408, -1.958 }, color = Color3.fromRGB(172, 30, 28), material = Enum.Material.Fabric },
	M_Pipe = { mesh = "SK_kabris_M_Pipe", slot = "misc_engine", option = "on", sizeM = { 0.6739, 0.0866, 0.1773 }, offsetM = { 0, 0.8511, -1.9244 }, color = Color3.fromRGB(206, 208, 212), material = Enum.Material.Metal },
	M_Red = { mesh = "SK_kabris_M_Red", slot = "misc_engine", option = "on", sizeM = { 0.47, 0.082, 0.082 }, offsetM = { 0, 0.8528, -1.974 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	M_Steel = { mesh = "SK_kabris_M_Steel", slot = "misc_engine", option = "on", sizeM = { 0.982, 0.108, 0.1542 }, offsetM = { 0, 0.8478, -1.9271 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	N_Black_L = { mesh = "SK_kabris_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.134, 0.6147, 0.8941 }, offsetM = { -0.808, 0.6331, -1.5033 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_kabris_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.134, 0.6147, 0.8941 }, offsetM = { 0.808, 0.6331, -1.5033 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_kabris_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.0878, 0.2182, 0.9564 }, offsetM = { -0.7838, 0.7723, -1.565 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_kabris_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.0878, 0.2182, 0.9583 }, offsetM = { 0.7838, 0.7723, -1.5659 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_kabris_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.1406, 0.7225, 1.1563 }, offsetM = { -0.769, 0.6051, -1.4292 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_kabris_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.1406, 0.7225, 1.1563 }, offsetM = { 0.769, 0.6051, -1.4292 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.022, 0.0167, 0.0325 }, offsetM = { -0.8043, 0.8246, -1.5278 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_N_PlugO_L", slot = "inner", option = "fenders", sizeM = { 0.022, 0.0167, 0.0325 }, offsetM = { 0.8043, 0.8246, -1.5278 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_kabris_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1214, 0.5243, 0.9159 }, offsetM = { -0.7716, 0.6926, -1.5091 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_kabris_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1214, 0.5243, 0.9159 }, offsetM = { 0.7716, 0.6926, -1.5091 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Beam = { mesh = "SK_kabris_R_Beam", slot = "inner", option = "rear", sizeM = { 1.2667, 0.1406, 0.1816 }, offsetM = { 0, 0.5532, 2.5239 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_kabris_R_Black", slot = "inner", option = "rear", sizeM = { 1.7842, 0.2641, 0.3595 }, offsetM = { 0, 0.6785, 2.0432 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_kabris_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.1679, 0.1196, 0.0128 }, offsetM = { 0, 0.5424, 2.4726 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_R_Clip", slot = "inner", option = "rear", sizeM = { 1.7144, 0.0136, 0.0175 }, offsetM = { 0, 0.7883, 2.085 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_kabris_R_Foam", slot = "inner", option = "rear", sizeM = { 1.1615, 0.0458, 0.1082 }, offsetM = { 0, 0.5634, 2.589 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Hole = { mesh = "SK_kabris_R_Hole", slot = "inner", option = "rear", sizeM = { 0.9026, 0.0238, 0.0352 }, offsetM = { 0, 0.5424, 2.5854 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_kabris_R_Loom", slot = "inner", option = "rear", sizeM = { 1.3855, 0.378, 0.2058 }, offsetM = { 0, 0.6469, 2.4658 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_kabris_R_Panel", slot = "inner", option = "rear", sizeM = { 1.776, 0.5097, 0.67 }, offsetM = { 0, 0.6416, 2.1757 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_kabris_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.2851, 0.0298, 0.0285 }, offsetM = { 0, 0.7216, 2.4196 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.025, 0.0275, 0.0227 }, offsetM = { 0.1042, 0.4508, 2.5665 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_kabris_R_Rubber", slot = "inner", option = "rear", sizeM = { 0.9547, 0.309, 0.4741 }, offsetM = { 0, 0.5069, 2.2289 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Steel = { mesh = "SK_kabris_R_Steel", slot = "inner", option = "rear", sizeM = { 0.9859, 0.0715, 0.5836 }, offsetM = { 0, 0.3967, 2.295 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_kabris_R_Tub", slot = "inner", option = "rear", sizeM = { 0.7504, 0.1431, 0.8053 }, offsetM = { 0, 0.3426, 2.1103 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_kabris_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.4174, 0.2002, 3.2613 }, offsetM = { 0, 0.3386, -0.012 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_kabris_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.3489, 0.0433, 0.365 }, offsetM = { 0, 0.3142, -1.4128 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Damper = { mesh = "SK_kabris_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.343, 0.3786, 3.1352 }, offsetM = { 0, 0.5741, 0.0076 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Rod = { mesh = "SK_kabris_S_Rod", slot = "inner", option = "underbody", sizeM = { 1.267, 0.1963, 3.0374 }, offsetM = { 0, 0.6658, 0.0097 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_kabris_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.335, 0.2437, 3.1281 }, offsetM = { 0.0012, 0.6327, 0.0085 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	Tow_Bolts = { mesh = "SK_kabris_Tow_Bolts", slot = "misc_rear", option = "on", sizeM = { 0.0208, 0.02, 0.024 }, offsetM = { -0.4, 0.3669, 2.6439 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	Tow_BoltsF = { mesh = "SK_kabris_Tow_BoltsF", slot = "misc_front", option = "on", sizeM = { 0.0208, 0.02, 0.024 }, offsetM = { 0.4, 0.2604, -2.3512 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	Tow_Strap = { mesh = "SK_kabris_Tow_Strap", slot = "misc_rear", option = "on", sizeM = { 0.048, 0.0993, 0.2168 }, offsetM = { -0.4, 0.3198, 2.6523 }, color = Color3.fromRGB(186, 24, 28), material = Enum.Material.Fabric },
	Tow_StrapF = { mesh = "SK_Tow_StrapF", slot = "misc_front", option = "on", sizeM = { 0.048, 0.0993, 0.2168 }, offsetM = { 0.4, 0.2133, -2.3596 }, color = Color3.fromRGB(186, 24, 28), material = Enum.Material.Fabric },
	Trim_12_CutB = { mesh = "SK_kabris_Trim_12_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.2421, 0.5704, 0.9955 }, offsetM = { 0, 0.536, 2.2535 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_12_CutL = { mesh = "SK_kabris_Trim_12_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.5873, 0.5896, 0.9959 }, offsetM = { 0.1726, 0.5264, 2.2533 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_12_CutR = { mesh = "SK_kabris_Trim_12_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.5852, 0.5894, 0.9959 }, offsetM = { -0.1716, 0.5265, 2.2533 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_15_CutB = { mesh = "SK_kabris_Trim_15_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0546, 0.4288, 0.539 }, offsetM = { 0, 0.3955, -2.1803 }, color = Color3.fromRGB(0, 0, 0), material = Enum.Material.SmoothPlastic, store = true },
	Trim_15_CutL = { mesh = "SK_kabris_Trim_15_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4785, 0.4802, 0.6844 }, offsetM = { 0.212, 0.4211, -2.1076 }, color = Color3.fromRGB(0, 0, 0), material = Enum.Material.SmoothPlastic, store = true },
	Trim_15_CutR = { mesh = "SK_kabris_Trim_15_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4765, 0.4804, 0.6844 }, offsetM = { -0.2109, 0.4213, -2.1076 }, color = Color3.fromRGB(0, 0, 0), material = Enum.Material.SmoothPlastic, store = true },
	V_Bolts = { mesh = "SK_V_Bolts", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0151, 0.1212, 0.1291 }, offsetM = { -0.0503, -0.0056, 0 }, color = Color3.fromRGB(60, 62, 65), material = Enum.Material.Metal },
	V_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0647, 0.3191, 0.3321 }, offsetM = { 0.0252, 0, 0.0065 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	V_Rim = { mesh = "SK_V_Rim", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.2016, 0.5477, 0.5477 }, offsetM = { 0.0064, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	V_Tyre = { mesh = "SK_V_Tyre", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.2381, 0.7148, 0.7148 }, offsetM = { 0.0017, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Disc_Alloy7 = { mesh = "SK_D_Disc", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.0647, 0.3191, 0.3321 }, offsetM = { -0.0363, 0, 0.0065 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi18 = { mesh = "SK_D_Disc", slot = "wheels", option = "multi-spoke", sizeM = { 0.0647, 0.3191, 0.3321 }, offsetM = { -0.0343, 0, 0.0065 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi19 = { mesh = "SK_D_Disc", slot = "wheels", option = "twin-spoke", sizeM = { 0.0647, 0.3191, 0.3321 }, offsetM = { -0.0349, 0, 0.0065 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { mesh = "SK_W_Rim_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.2005, 0.4485, 0.4485 }, offsetM = { 0.0035, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	W_Rim_Multi18 = { mesh = "SK_W_Rim_Multi18", slot = "wheels", option = "multi-spoke", sizeM = { 0.2048, 0.5024, 0.5024 }, offsetM = { 0.0034, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Rim_Multi19 = { mesh = "SK_W_Rim_Multi19", slot = "wheels", option = "twin-spoke", sizeM = { 0.2048, 0.5304, 0.5304 }, offsetM = { 0.0028, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Tyre_16_Alloy7 = { mesh = "SK_W_Tyre_16_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.2353, 0.7148, 0.7148 }, offsetM = { 0.0003, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_18_Multi18 = { mesh = "SK_D_Tyre", slot = "wheels", option = "multi-spoke", sizeM = { 0.2394, 0.7148, 0.7148 }, offsetM = { 0.0023, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_19_Multi19 = { mesh = "SK_V_Tyre", slot = "wheels", option = "twin-spoke", sizeM = { 0.2381, 0.7148, 0.7148 }, offsetM = { 0.0017, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	B_Backing = { mesh = "SK_B_Backing", slot = "wheels", option = "black steel", sizeM = { 0.0257, 0.403, 0.403 }, offsetM = { -0.0246, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.0873, 0.2719, 0.1841 }, offsetM = { -0.047, -0.0678, 0.0193 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0819, 0.4307, 0.4307 }, offsetM = { -0.0001, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	Trim_14_CutB = { mesh = "SK_kabris_Trim_14_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0545, 0.1597, 0.3778 }, offsetM = { 0, 0.2609, -2.0997 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_13_CutL = { mesh = "SK_kabris_Trim_13_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.3231, 0.2208, 0.3778 }, offsetM = { 0.1343, 0.2914, -2.0997 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Trim_13_CutR = { mesh = "SK_kabris_Trim_13_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.3211, 0.2211, 0.3778 }, offsetM = { -0.1333, 0.2915, -2.0997 }, color = Color3.fromRGB(17, 17, 17), material = Enum.Material.SmoothPlastic, store = true },
	Body_12_Rest = { mesh = "SK_kabris_Body_12_Rest", slot = "split", option = "Body_12", sizeM = { 0.0765, 0.0878, 0.3327 }, offsetM = { 0.9002, 0.8313, -1.0369 }, like = "Body_12", store = true },
	SideVent_L = { mesh = "SK_kabris_SideVent_L", slot = "split", option = "Body_12", sizeM = { 0.0765, 0.0878, 0.3327 }, offsetM = { -0.8983, 0.8316, -1.0369 }, like = "Body_12", store = true },
	Body_14_Rest = { mesh = "SK_kabris_Body_14_Rest", slot = "split", option = "Body_14", sizeM = { 1.9671, 1.3318, 3.4844 }, offsetM = { 0.0011, 0.8429, 0.7022 }, like = "Body_14", store = true },
	Fender_L = { mesh = "SK_kabris_Fender_L", slot = "split", option = "Body_14", sizeM = { 0.2429, 0.8562, 1.1041 }, offsetM = { -0.8529, 0.6041, -1.4241 }, like = "Body_14", store = true },
	Fender_R = { mesh = "SK_kabris_Fender_R", slot = "split", option = "Body_14", sizeM = { 0.2428, 0.8562, 1.1041 }, offsetM = { 0.855, 0.6039, -1.4241 }, like = "Body_14", store = true },
} :: { [string]: Piece }

return kit
