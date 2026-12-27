--!strict
-- krownvikfleet: its street kit, data only. Generated; README.md says how to read it.
-- Metres, the same frame as body.pieces in CarCatalog; wheel pieces are wheel
-- space, a LEFT wheel, like wheelPieces. No piece needs a rotation.
local kit = {}

kit.carId = "krownvikfleet"
kit.theme = "Ex-patrol"

-- What each Misc set is on this car. `sets` puts another slot on an option
-- while it is on; `hides` takes these pieces off, the car's or the kit's.
kit.misc = {
	misc_front = { name = "Steel push bar", what = "Black push bar with a mesh centre, left over from its first job.", hides = { "Holder_Front", "Trim_41" }, sets = {  } },
	misc_rear = { name = "Radio aerials", what = "Two long whips on the boot and a stubby one on the roof.", hides = {}, sets = {  } },
	misc_sides = { name = "Pillar spotlight", what = "Chrome spotlight on the driver pillar, unlit. No police markings.", hides = {}, sets = {  } },
	misc_engine = { name = "Second battery", what = "Extra battery and thick red cable that once ran the radios.", hides = {}, sets = {  } },
} :: { [string]: { name: string, what: string, hides: { string }, sets: { [string]: string } } }

-- Options that need the OPTIONAL file (edited copies of this car's own meshes).
kit.needsEdited = {
	front_bumper = { "both corners cut", "left corner cut", "off", "right corner cut" },
	rear_bumper = { "both corners cut", "left corner cut", "off", "right corner cut" },
	bonnet = { "hammered" },
} :: { [string]: { string } }

-- One mesh of the store car cut into several, so that a panel in it can come
-- off. Swap the store piece for all its parts, then hide or recolour a part.
kit.splits = {
	Trim_15 = { "FrontSlots", "Trim_15_Rest" },
} :: { [string]: { string } }

-- Pieces an option takes off: the car's own, or parts of a split.
kit.hides = {
	front_bumper = {
		off = { "Body_17", "FrontSlots", "Trim_41", "Trim_42", "Trim_43" },
		["left corner cut"] = { "Body_17", "FrontSlots", "Trim_42", "Trim_43" },
		["right corner cut"] = { "Body_17", "FrontSlots", "Trim_42", "Trim_43" },
		["both corners cut"] = { "Body_17", "FrontSlots", "Trim_42", "Trim_43" },
	},
	rear_bumper = {
		off = { "Body_6", "Trim_12", "Trim_15_Rest", "Trim_3" },
		["left corner cut"] = { "Body_6", "Trim_12", "Trim_15_Rest", "Trim_3" },
		["right corner cut"] = { "Body_6", "Trim_12", "Trim_15_Rest", "Trim_3" },
		["both corners cut"] = { "Body_6", "Trim_12", "Trim_15_Rest", "Trim_3" },
	},
	fenders = {
		["left off"] = { "Body_15", "Trim_35" },
		["right off"] = { "Body_14", "Trim_34" },
		["both off"] = { "Body_14", "Body_15", "Trim_34", "Trim_35" },
	},
	bonnet = {
		off = { "Body_13", "Trim_31" },
		hammered = { "Body_13", "Trim_31" },
	},
	grille = {
		removed = { "Trim_36", "Trim_37" },
		["black mesh"] = { "Trim_36", "Trim_37" },
	},
} :: { [string]: { [string]: { string } } }

-- Old insides the kit's own replace: off while the `front` group shows.
kit.openHides = { "Trim_14" } :: { string }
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
	{ slot = "plates", option = "empty holders", hide = { "Trim_41" } },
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
			Body_17 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_17_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_17_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_17_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6 = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6_CutB = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6_CutL = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
			Body_6_CutR = { color = Color3.fromRGB(24, 25, 26), material = Enum.Material.SmoothPlastic, transparency = 0 },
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
	bodyLevelM = { front = 0, rear = 0 },
	clearanceM = { front = 0.16, rear = 0.141 },
	wheelRadiusM = 0.3392,
	sizeSteps = { 0.88, 0.94, 1 },
	camberSteps = { 0, 3, 6, 9, 12 },
	widthStepsM = { 0, 0.015, 0.03, 0.045, 0.06 },
	minHeightMm = {
		base = {
			front = {
				stock = { -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -75, -70, -65, -60, -57, -75, -70, -65, -60, -57, -77, -70, -65, -60, -55, -80, -72, -67, -60, -55, -80, -75, -70, -62, -57, -52, -47, -42, -40, -37, -52, -47, -42, -37, -35, -55, -47, -42, -37, -35, -57, -50, -45, -40, -35, -60, -52, -45, -40, -35 },
				["7-spoke alloy"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -77, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -80, -80, -80, -77, -75, -67, -62, -60, -57, -57, -67, -62, -57, -57, -55, -67, -62, -57, -55, -52, -70, -65, -60, -55, -52, -72, -67, -60, -55, -52, -45, -42, -40, -37, -37, -45, -40, -37, -35, -35, -45, -40, -37, -32, -32, -47, -42, -37, -35, -30, -50, -45, -37, -35, -32 },
				["multi-spoke"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -75, -80, -80, -80, -75, -75, -80, -80, -80, -75, -72, -80, -80, -80, -77, -72, -65, -62, -60, -57, -57, -67, -60, -57, -55, -55, -67, -62, -57, -55, -52, -67, -62, -57, -55, -50, -72, -65, -60, -55, -52, -42, -40, -37, -37, -37, -42, -40, -37, -35, -32, -42, -40, -35, -32, -32, -45, -40, -35, -32, -30, -50, -42, -37, -32, -30 },
				["twin-spoke"] = { -80, -80, -80, -77, -77, -80, -80, -77, -77, -75, -80, -80, -77, -75, -72, -80, -80, -77, -75, -72, -80, -80, -80, -77, -72, -65, -62, -60, -57, -57, -65, -60, -57, -55, -52, -67, -60, -57, -52, -52, -67, -62, -57, -52, -50, -72, -65, -60, -55, -50, -42, -40, -37, -37, -37, -42, -37, -35, -35, -32, -42, -40, -35, -32, -30, -45, -40, -35, -32, -30, -50, -42, -37, -32, -30 },
				["deep-dish mesh"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -75, -80, -80, -80, -75, -75, -80, -80, -80, -75, -72, -80, -80, -80, -77, -72, -65, -62, -60, -57, -57, -67, -60, -57, -55, -55, -67, -62, -57, -55, -52, -67, -62, -57, -55, -50, -72, -65, -60, -55, -52, -42, -40, -37, -37, -37, -42, -40, -37, -35, -32, -42, -40, -35, -32, -32, -45, -40, -35, -32, -30, -50, -42, -37, -32, -30 },
				["chrome five-spoke"] = { -80, -80, -80, -77, -77, -80, -80, -77, -77, -75, -80, -80, -77, -75, -72, -80, -80, -77, -75, -72, -80, -80, -80, -77, -72, -65, -62, -60, -57, -57, -65, -60, -57, -55, -52, -67, -60, -57, -52, -52, -67, -62, -57, -52, -50, -72, -65, -60, -55, -50, -42, -40, -37, -37, -37, -42, -37, -35, -35, -32, -42, -40, -35, -32, -30, -45, -40, -35, -32, -30, -50, -42, -37, -32, -30 },
				["black steel"] = { -80, -80, -80, -80, -77, -80, -80, -80, -77, -77, -80, -80, -80, -77, -75, -80, -80, -80, -80, -75, -80, -80, -80, -80, -75, -70, -65, -60, -57, -57, -70, -65, -60, -57, -55, -70, -65, -60, -57, -55, -75, -67, -62, -57, -55, -75, -70, -62, -57, -55, -47, -42, -40, -37, -37, -47, -42, -37, -35, -35, -50, -42, -40, -35, -32, -50, -45, -40, -35, -32, -52, -47, -40, -37, -35 },
			},
			rear = {
				stock = { -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -70, -50, -80, -80, -80, -80, -65, -80, -80, -80, -80, -77, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -77, -60, -40, -27, -80, -80, -70, -55, -37, -80, -80, -80, -62, -50, -80, -80, -80, -80, -57, -80, -80, -80, -80, -80 },
				["7-spoke alloy"] = { -80, -80, -80, -72, -65, -80, -80, -80, -80, -70, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -67, -47, -45, -80, -80, -80, -62, -45, -80, -80, -80, -80, -60, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -65, -35, -25, -25, -80, -80, -57, -32, -22, -80, -80, -80, -52, -30, -80, -80, -80, -80, -50, -80, -80, -80, -80, -75 },
				["multi-spoke"] = { -80, -80, -80, -72, -65, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -65, -45, -45, -80, -80, -80, -60, -42, -80, -80, -80, -80, -57, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -57, -32, -25, -25, -80, -80, -52, -30, -20, -80, -80, -80, -45, -30, -80, -80, -80, -77, -45, -80, -80, -80, -80, -72 },
				["twin-spoke"] = { -80, -80, -80, -70, -65, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -62, -45, -45, -80, -80, -80, -57, -40, -80, -80, -80, -80, -55, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -52, -32, -25, -25, -80, -80, -47, -30, -20, -80, -80, -80, -42, -27, -80, -80, -80, -72, -40, -80, -80, -80, -80, -67 },
				["deep-dish mesh"] = { -80, -80, -80, -72, -65, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -65, -45, -45, -80, -80, -80, -60, -42, -80, -80, -80, -80, -57, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -57, -32, -25, -25, -80, -80, -52, -30, -20, -80, -80, -80, -45, -30, -80, -80, -80, -77, -45, -80, -80, -80, -80, -72 },
				["chrome five-spoke"] = { -80, -80, -80, -70, -65, -80, -80, -80, -80, -67, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -62, -45, -45, -80, -80, -80, -57, -40, -80, -80, -80, -80, -55, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -52, -32, -25, -25, -80, -80, -47, -30, -20, -80, -80, -80, -42, -27, -80, -80, -80, -72, -40, -80, -80, -80, -80, -67 },
				["black steel"] = { -80, -80, -80, -77, -67, -80, -80, -80, -80, -72, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -70, -52, -45, -80, -80, -80, -65, -47, -80, -80, -80, -80, -62, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -80, -65, -40, -27, -22, -80, -80, -57, -37, -25, -80, -80, -80, -52, -35, -80, -80, -80, -80, -50, -80, -80, -80, -80, -75 },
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
	B_Steel = { mesh = "SK_B_Steel", slot = "wheels", option = "black steel", sizeM = { 0.1695, 0.4253, 0.4253 }, offsetM = { -0.0394, -0.0001, 0.0001 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.Metal },
	B_Tyre = { mesh = "SK_B_Tyre", slot = "wheels", option = "black steel", sizeM = { 0.2252, 0.6784, 0.6784 }, offsetM = { -0.0364, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Body_17_CutB = { mesh = "SK_krownvikfleet_Body_17_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0246, 0.3599, 0.2595 }, offsetM = { 0, 0.4335, -2.4423 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_17_CutB_Edge = { mesh = "SK_krownvikfleet_Body_17_CutB_Edge", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0292, 0.3614, 0.2065 }, offsetM = { 0, 0.4334, -2.4157 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_17_CutL = { mesh = "SK_krownvikfleet_Body_17_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4296, 0.3706, 0.7509 }, offsetM = { 0.2025, 0.4282, -2.1967 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_17_CutL_Edge = { mesh = "SK_krownvikfleet_Body_17_CutL_Edge", slot = "front_bumper", option = "left corner cut", sizeM = { 0.0322, 0.3614, 0.2063 }, offsetM = { -0.4985, 0.4334, -2.4158 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_17_CutR = { mesh = "SK_krownvikfleet_Body_17_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4324, 0.3706, 0.7509 }, offsetM = { -0.2039, 0.4282, -2.1967 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_17_CutR_Edge = { mesh = "SK_krownvikfleet_Body_17_CutR_Edge", slot = "front_bumper", option = "right corner cut", sizeM = { 0.0323, 0.3614, 0.2059 }, offsetM = { 0.4984, 0.4334, -2.4153 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_6_CutB = { mesh = "SK_krownvikfleet_Body_6_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1728, 0.3748, 0.1781 }, offsetM = { 0, 0.463, 2.7413 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_6_CutB_Edge = { mesh = "SK_krownvikfleet_Body_6_CutB_Edge", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1773, 0.3729, 0.1511 }, offsetM = { 0, 0.4646, 2.7265 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_6_CutL = { mesh = "SK_krownvikfleet_Body_6_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.555, 0.4021, 1.1093 }, offsetM = { 0.1911, 0.4498, 2.2757 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_6_CutL_Edge = { mesh = "SK_krownvikfleet_Body_6_CutL_Edge", slot = "rear_bumper", option = "left corner cut", sizeM = { 0.044, 0.3729, 0.1511 }, offsetM = { -0.5667, 0.4646, 2.7265 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Body_6_CutR = { mesh = "SK_krownvikfleet_Body_6_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.5578, 0.4021, 1.1093 }, offsetM = { -0.1925, 0.4498, 2.2757 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Body_6_CutR_Edge = { mesh = "SK_krownvikfleet_Body_6_CutR_Edge", slot = "rear_bumper", option = "right corner cut", sizeM = { 0.044, 0.3729, 0.1505 }, offsetM = { 0.5667, 0.4646, 2.7262 }, color = Color3.fromRGB(196, 194, 186), material = Enum.Material.SmoothPlastic },
	Bonnet_Hammered = { mesh = "SK_krownvikfleet_Bonnet_Hammered", slot = "bonnet", option = "hammered", sizeM = { 1.5918, 0.1907, 1.3912 }, offsetM = { -0.0014, 0.9095, -1.5274 }, paint = true, material = Enum.Material.SmoothPlastic, store = true },
	Bonnet_Hammered_1 = { mesh = "SK_krownvikfleet_Bonnet_Hammered_1", slot = "bonnet", option = "hammered", sizeM = { 1.5918, 0.1921, 1.4196 }, offsetM = { -0.0014, 0.8983, -1.5132 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_31", material = Enum.Material.SmoothPlastic, store = true },
	D_Barrel = { mesh = "SK_D_Barrel", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.1228, 0.483, 0.483 }, offsetM = { 0.0114, 0, 0 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	D_Bolts = { mesh = "SK_D_Bolts", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0179, 0.4305, 0.4316 }, offsetM = { -0.065, 0, 0 }, color = Color3.fromRGB(210, 212, 214), material = Enum.Material.Metal },
	D_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0614, 0.3029, 0.3152 }, offsetM = { 0.0094, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	D_Lip = { mesh = "SK_D_Lip", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0849, 0.4911, 0.4911 }, offsetM = { -0.0904, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Tyre = { mesh = "SK_D_Tyre", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.2272, 0.6784, 0.6784 }, offsetM = { -0.0354, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	Dust_Bonnet = { mesh = "SK_krownvikfleet_Dust_Bonnet", slot = "dust", option = "on", sizeM = { 1.5952, 0.1902, 1.3992 }, offsetM = { -0.0015, 0.9129, -1.5277 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Boot = { mesh = "SK_krownvikfleet_Dust_Boot", slot = "dust", option = "on", sizeM = { 1.3218, 0.0764, 0.6899 }, offsetM = { 0, 1.002, 2.2403 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Fender_L = { mesh = "SK_krownvikfleet_Dust_Fender_L", slot = "dust", option = "on", sizeM = { 0.2118, 0.6911, 1.4205 }, offsetM = { -0.8607, 0.6193, -1.5125 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Fender_R = { mesh = "SK_krownvikfleet_Dust_Fender_R", slot = "dust", option = "on", sizeM = { 0.2157, 0.691, 1.4209 }, offsetM = { 0.8561, 0.6192, -1.5123 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_L = { mesh = "SK_krownvikfleet_Dust_FrontCorner_L", slot = "dust", option = "on", sizeM = { 0.7409, 0.3768, 0.6719 }, offsetM = { -0.5549, 0.4281, -2.1726 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_FrontCorner_R = { mesh = "SK_krownvikfleet_Dust_FrontCorner_R", slot = "dust", option = "on", sizeM = { 0.7405, 0.3765, 0.6719 }, offsetM = { 0.5519, 0.4283, -2.1726 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_L = { mesh = "SK_krownvikfleet_Dust_RearCorner_L", slot = "dust", option = "on", sizeM = { 0.1953, 0.411, 0.8837 }, offsetM = { -0.8775, 0.4502, 2.1601 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearCorner_R = { mesh = "SK_krownvikfleet_Dust_RearCorner_R", slot = "dust", option = "on", sizeM = { 0.2913, 0.41, 1.037 }, offsetM = { 0.8281, 0.4507, 2.2367 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_RearGlass = { mesh = "SK_krownvikfleet_Dust_RearGlass", slot = "dust", option = "on", sizeM = { 1.4127, 0.3204, 0.4454 }, offsetM = { -0.0023, 1.2106, 1.6179 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Glass" },
	Dust_Roof = { mesh = "SK_krownvikfleet_Dust_Roof", slot = "dust", option = "on", sizeM = { 1.1688, 0.0888, 1.4228 }, offsetM = { -0.0001, 1.429, 0.5696 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Top" },
	Dust_Screen = { mesh = "SK_krownvikfleet_Dust_Screen", slot = "dust", option = "on", sizeM = { 1.5224, 0.372, 0.6072 }, offsetM = { -0.0029, 1.1923, -0.5407 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Screen" },
	Dust_Side_L = { mesh = "SK_krownvikfleet_Dust_Side_L", slot = "dust", option = "on", sizeM = { 0.2796, 0.7703, 3.5703 }, offsetM = { -0.8503, 0.5798, 0.7332 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	Dust_Side_R = { mesh = "SK_krownvikfleet_Dust_Side_R", slot = "dust", option = "on", sizeM = { 0.2796, 0.7701, 3.5694 }, offsetM = { 0.8475, 0.5799, 0.7352 }, color = Color3.fromRGB(231, 231, 231), material = Enum.Material.SmoothPlastic, look = "SK_Dust_Side" },
	E_Alloy = { mesh = "SK_krownvikfleet_E_Alloy", slot = "inner", option = "firewall", sizeM = { 0.04, 0.04, 0.12 }, offsetM = { -0.4, 0.8365, -1.12 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Alloy_engine = { mesh = "SK_krownvikfleet_E_Alloy_engine", slot = "inner", option = "engine", sizeM = { 0.7243, 0.5704, 1.2514 }, offsetM = { -0.073, 0.5951, -1.5657 }, color = Color3.fromRGB(150, 152, 154), material = Enum.Material.Metal },
	E_Battery = { mesh = "SK_krownvikfleet_E_Battery", slot = "inner", option = "engine", sizeM = { 0.1606, 0.1433, 0.2895 }, offsetM = { -0.5492, 0.7454, -1.9575 }, color = Color3.fromRGB(28, 29, 32), material = Enum.Material.SmoothPlastic },
	E_BatTop = { mesh = "SK_krownvikfleet_E_BatTop", slot = "inner", option = "engine", sizeM = { 0.1554, 0.0277, 0.2831 }, offsetM = { -0.5492, 0.8072, -1.9575 }, color = Color3.fromRGB(64, 68, 74), material = Enum.Material.SmoothPlastic },
	E_Black = { mesh = "SK_krownvikfleet_E_Black", slot = "inner", option = "firewall", sizeM = { 0.039, 0.018, 0.04 }, offsetM = { -0.4, 0.9165, -1.145 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	E_Block = { mesh = "SK_E_Block", slot = "inner", option = "engine", sizeM = { 0.34, 0.22, 0.56 }, offsetM = { 0, 0.6473, -1.43 }, color = Color3.fromRGB(70, 72, 75), material = Enum.Material.Metal },
	E_Bolts = { mesh = "SK_krownvikfleet_E_Bolts", slot = "inner", option = "engine", sizeM = { 1.3865, 0.1044, 0.5004 }, offsetM = { 0, 0.8045, -1.43 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	E_BoosterB = { mesh = "SK_krownvikfleet_E_BoosterB", slot = "inner", option = "firewall", sizeM = { 0.2, 0.1985, 0.1 }, offsetM = { -0.4, 0.8365, -1.035 }, color = Color3.fromRGB(20, 20, 22), material = Enum.Material.Metal },
	E_Bottle = { mesh = "SK_E_Bottle", slot = "inner", option = "firewall", sizeM = { 0.055, 0.05, 0.115 }, offsetM = { -0.4, 0.8865, -1.125 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Bottle_engine = { mesh = "SK_krownvikfleet_E_Bottle_engine", slot = "inner", option = "engine", sizeM = { 0.1984, 0.1421, 0.2246 }, offsetM = { 0.5587, 0.7492, -2.0582 }, color = Color3.fromRGB(222, 222, 204), material = Enum.Material.SmoothPlastic },
	E_Brace = { mesh = "SK_krownvikfleet_E_Brace", slot = "brace", option = "bar", sizeM = { 1.4258, 0.0579, 0.176 }, offsetM = { 0, 0.8804, -1.454 }, color = Color3.fromRGB(30, 86, 190), material = Enum.Material.Metal },
	E_Clip = { mesh = "SK_krownvikfleet_E_Clip", slot = "inner", option = "firewall", sizeM = { 0.9046, 0.166, 0.004 }, offsetM = { 0.0563, 0.7915, -0.986 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	E_Dark = { mesh = "SK_krownvikfleet_E_Dark", slot = "inner", option = "engine", sizeM = { 1.088, 0.5324, 1.1888 }, offsetM = { 0, 0.5611, -1.5644 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	E_Hose = { mesh = "SK_krownvikfleet_E_Hose", slot = "inner", option = "firewall", sizeM = { 0.1049, 0.0549, 0.1665 }, offsetM = { 0.21, 0.8222, -1.051 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Hose_engine = { mesh = "SK_krownvikfleet_E_Hose_engine", slot = "inner", option = "engine", sizeM = { 0.7439, 0.2529, 0.3115 }, offsetM = { 0.1338, 0.715, -1.9967 }, color = Color3.fromRGB(20, 20, 21), material = Enum.Material.SmoothPlastic },
	E_Label = { mesh = "SK_krownvikfleet_E_Label", slot = "inner", option = "engine", sizeM = { 0.0933, 0.0042, 0.1311 }, offsetM = { -0.3989, 0.8184, -2.0744 }, color = Color3.fromRGB(226, 224, 212), material = Enum.Material.SmoothPlastic },
	E_Lead = { mesh = "SK_krownvikfleet_E_Lead", slot = "inner", option = "engine", sizeM = { 0.0177, 0.019, 0.2114 }, offsetM = { -0.5854, 0.8166, -1.9605 }, color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Metal },
	E_Lead8 = { mesh = "SK_krownvikfleet_E_Lead8", slot = "inner", option = "engine", sizeM = { 0.6822, 0.1233, 0.4367 }, offsetM = { 0, 0.7583, -1.436 }, color = Color3.fromRGB(28, 60, 150), material = Enum.Material.SmoothPlastic },
	E_Loom = { mesh = "SK_krownvikfleet_E_Loom", slot = "inner", option = "firewall", sizeM = { 1.3915, 0.1247, 0.0942 }, offsetM = { -0.0001, 0.8718, -1.0407 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Loom_engine = { mesh = "SK_krownvikfleet_E_Loom_engine", slot = "inner", option = "engine", sizeM = { 0.8499, 0.0939, 1.0303 }, offsetM = { -0.225, 0.7896, -1.6546 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	E_Manifold = { mesh = "SK_krownvikfleet_E_Manifold", slot = "inner", option = "engine", sizeM = { 0.3842, 0.1188, 0.5 }, offsetM = { 0, 0.8367, -1.43 }, color = Color3.fromRGB(30, 31, 34), material = Enum.Material.SmoothPlastic },
	E_OilCap = { mesh = "SK_krownvikfleet_E_OilCap", slot = "inner", option = "engine", sizeM = { 0.06, 0.028, 0.0585 }, offsetM = { 0.245, 0.8233, -1.63 }, color = Color3.fromRGB(222, 190, 40), material = Enum.Material.SmoothPlastic },
	E_Pad = { mesh = "SK_E_Pad", slot = "inner", option = "firewall", sizeM = { 1.0081, 0.24, 0.022 }, offsetM = { 0.06, 0.7965, -0.974 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Fabric },
	E_Paint = { mesh = "SK_krownvikfleet_E_Paint", slot = "inner", option = "engine", sizeM = { 1.4972, 0.4251, 1.1688 }, offsetM = { 0, 0.6475, -1.5644 }, paint = true, material = Enum.Material.SmoothPlastic },
	E_Pipe = { mesh = "SK_E_Pipe", slot = "inner", option = "firewall", sizeM = { 0.9064, 0.0838, 0.1865 }, offsetM = { 0.0499, 0.8341, -1.0808 }, color = Color3.fromRGB(168, 166, 150), material = Enum.Material.Metal },
	E_PlugB = { mesh = "SK_E_PlugB", slot = "inner", option = "engine", sizeM = { 0.0444, 0.0178, 0.0559 }, offsetM = { 0.6217, 0.79, -1.9807 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	E_PlugY = { mesh = "SK_krownvikfleet_E_PlugY", slot = "inner", option = "engine", sizeM = { 0.5896, 0.1116, 0.4755 }, offsetM = { 0, 0.8386, -1.4143 }, color = Color3.fromRGB(226, 186, 60), material = Enum.Material.SmoothPlastic },
	E_Red = { mesh = "SK_krownvikfleet_E_Red", slot = "inner", option = "engine", sizeM = { 0.2221, 0.086, 0.1927 }, offsetM = { -0.4982, 0.7959, -1.9358 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	E_Rubber = { mesh = "SK_krownvikfleet_E_Rubber", slot = "inner", option = "engine", sizeM = { 1.3056, 0.4325, 0.419 }, offsetM = { 0, 0.6501, -1.6335 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	E_Rust = { mesh = "SK_krownvikfleet_E_Rust", slot = "inner", option = "engine", sizeM = { 0.7834, 0.2807, 0.6149 }, offsetM = { 0, 0.5505, -1.3679 }, color = Color3.fromRGB(118, 78, 54), material = Enum.Material.CorrodedMetal },
	E_Silver = { mesh = "SK_krownvikfleet_E_Silver", slot = "inner", option = "engine", sizeM = { 0.6148, 0.1083, 0.53 }, offsetM = { 0, 0.7693, -1.43 }, color = Color3.fromRGB(172, 175, 180), material = Enum.Material.Metal },
	E_Steel = { mesh = "SK_krownvikfleet_E_Steel", slot = "inner", option = "engine", sizeM = { 1.2631, 0.4254, 0.6472 }, offsetM = { 0, 0.66, -1.7666 }, color = Color3.fromRGB(148, 150, 152), material = Enum.Material.Metal },
	E_Wall = { mesh = "SK_krownvikfleet_E_Wall", slot = "inner", option = "firewall", sizeM = { 1.5455, 0.6426, 0.25 }, offsetM = { 0, 0.6452, -0.905 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Beam = { mesh = "SK_krownvikfleet_F_Beam", slot = "inner", option = "front", sizeM = { 1.3288, 0.1114, 0.2727 }, offsetM = { 0, 0.4994, -2.308 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	F_Black = { mesh = "SK_krownvikfleet_F_Black", slot = "inner", option = "front", sizeM = { 1.776, 0.4989, 0.453 }, offsetM = { -0.0009, 0.5251, -2.1306 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	F_Bolts = { mesh = "SK_krownvikfleet_F_Bolts", slot = "inner", option = "front", sizeM = { 1.1197, 0.135, 0.27 }, offsetM = { 0, 0.4994, -2.2978 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	F_Bottle = { mesh = "SK_krownvikfleet_F_Bottle", slot = "inner", option = "front", sizeM = { 0.1521, 0.2785, 0.2348 }, offsetM = { 0.7253, 0.4418, -2.1888 }, color = Color3.fromRGB(222, 224, 214), material = Enum.Material.SmoothPlastic },
	F_Cable = { mesh = "SK_krownvikfleet_F_Cable", slot = "inner", option = "front", sizeM = { 0.5748, 0.0466, 0.1411 }, offsetM = { 0.3168, 0.741, -2.2333 }, color = Color3.fromRGB(15, 15, 16), material = Enum.Material.SmoothPlastic },
	F_Clip = { mesh = "SK_krownvikfleet_F_Clip", slot = "inner", option = "front", sizeM = { 1.7596, 0.1759, 0.3718 }, offsetM = { -0.0006, 0.6859, -2.1379 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	F_Core = { mesh = "SK_krownvikfleet_F_Core", slot = "inner", option = "front", sizeM = { 0.783, 0.3795, 0.0413 }, offsetM = { 0.016, 0.5009, -2.2514 }, color = Color3.fromRGB(150, 154, 158), material = Enum.Material.Metal },
	F_CoreBack = { mesh = "SK_F_CoreBack_v2", slot = "inner", option = "front", sizeM = { 0.6839, 0.356, 0.0047 }, offsetM = { 0, 0.4998, -2.2359 }, color = Color3.fromRGB(52, 55, 58), material = Enum.Material.Metal },
	F_Foam = { mesh = "SK_F_Foam", slot = "inner", option = "front", sizeM = { 1.2065, 0.0864, 0.1401 }, offsetM = { 0, 0.5004, -2.4269 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Slate },
	F_Horn = { mesh = "SK_krownvikfleet_F_Horn", slot = "inner", option = "front", sizeM = { 1.3145, 0.1143, 0.0838 }, offsetM = { 0, 0.437, -2.2858 }, color = Color3.fromRGB(40, 41, 44), material = Enum.Material.Metal },
	F_Hose = { mesh = "SK_krownvikfleet_F_Hose", slot = "inner", option = "front", sizeM = { 1.4982, 0.4362, 0.149 }, offsetM = { 0.0174, 0.5125, -2.2482 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.SmoothPlastic },
	F_Loom = { mesh = "SK_krownvikfleet_F_Loom", slot = "inner", option = "front", sizeM = { 1.3744, 0.3177, 0.1551 }, offsetM = { 0, 0.5468, -2.2607 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	F_Pipe = { mesh = "SK_krownvikfleet_F_Pipe", slot = "inner", option = "front", sizeM = { 0.1273, 0.4059, 0.1044 }, offsetM = { 0.3901, 0.5435, -2.2263 }, color = Color3.fromRGB(196, 198, 200), material = Enum.Material.Metal },
	F_PlugB = { mesh = "SK_krownvikfleet_F_PlugB", slot = "inner", option = "front", sizeM = { 0.0352, 0.048, 0.0446 }, offsetM = { 0.7616, 0.317, -2.2409 }, color = Color3.fromRGB(36, 84, 170), material = Enum.Material.SmoothPlastic },
	F_PlugO = { mesh = "SK_F_PlugO", slot = "inner", option = "front", sizeM = { 1.3532, 0.2451, 0.0842 }, offsetM = { 0, 0.4808, -2.2984 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	F_PlugY = { mesh = "SK_krownvikfleet_F_PlugY", slot = "inner", option = "front", sizeM = { 1.231, 0.1884, 0.1215 }, offsetM = { 0, 0.511, -2.2899 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	F_Primer = { mesh = "SK_krownvikfleet_F_Primer", slot = "inner", option = "front", sizeM = { 1.6785, 0.0291, 0.2966 }, offsetM = { 0, 0.6054, -2.1128 }, color = Color3.fromRGB(58, 60, 63), material = Enum.Material.Metal },
	F_Rail = { mesh = "SK_krownvikfleet_F_Rail", slot = "inner", option = "front", sizeM = { 1.1294, 0.1537, 0.402 }, offsetM = { 0, 0.4994, -1.9986 }, paint = true, material = Enum.Material.SmoothPlastic },
	F_Steel = { mesh = "SK_krownvikfleet_F_Steel", slot = "inner", option = "front", sizeM = { 1.2175, 0.3985, 0.2002 }, offsetM = { 0, 0.5931, -2.3389 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	F_Tray = { mesh = "SK_krownvikfleet_F_Tray", slot = "inner", option = "front", sizeM = { 1.3574, 0.023, 0.7095 }, offsetM = { 0, 0.2546, -2.0814 }, color = Color3.fromRGB(20, 21, 22), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Fresh = { mesh = "SK_krownvikfleet_Film_Bonnet_Fresh", slot = "film_bonnet", option = "fresh", sizeM = { 1.5588, 0.1804, 1.3425 }, offsetM = { -0.0014, 0.9167, -1.5362 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Bonnet_Torn = { mesh = "SK_krownvikfleet_Film_Bonnet_Torn", slot = "film_bonnet", option = "torn", sizeM = { 1.555, 0.1557, 1.2637 }, offsetM = { -0.0011, 0.929, -1.5184 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Fresh = { mesh = "SK_krownvikfleet_Film_Boot_Fresh", slot = "film_boot", option = "fresh", sizeM = { 1.3208, 0.0759, 0.6901 }, offsetM = { 0, 1.0002, 2.2402 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Boot_Torn = { mesh = "SK_krownvikfleet_Film_Boot_Torn", slot = "film_boot", option = "torn", sizeM = { 1.321, 0.0773, 0.69 }, offsetM = { 0, 0.9997, 2.2402 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Fresh = { mesh = "SK_krownvikfleet_Film_Roof_Fresh", slot = "film_roof", option = "fresh", sizeM = { 1.1416, 0.0701, 1.4016 }, offsetM = { 0, 1.4366, 0.5698 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Roof_Torn = { mesh = "SK_krownvikfleet_Film_Roof_Torn", slot = "film_roof", option = "torn", sizeM = { 1.1415, 0.0671, 1.37 }, offsetM = { 0, 1.438, 0.554 }, color = Color3.fromRGB(238, 240, 240), material = Enum.Material.SmoothPlastic },
	Film_Tape = { mesh = "SK_krownvikfleet_Film_Tape", slot = "film_tape", option = "blue tape", sizeM = { 1.2688, 0.0992, 0.9453 }, offsetM = { -0.0104, 0.9184, -1.6218 }, color = Color3.fromRGB(36, 104, 190), material = Enum.Material.SmoothPlastic },
	FrontSlots_CutB = { mesh = "SK_krownvikfleet_FrontSlots_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 0.9952, 0.0903, 0.1205 }, offsetM = { 0, 0.5023, -2.3513 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_15", material = Enum.Material.SmoothPlastic, store = true },
	FrontSlots_CutL = { mesh = "SK_krownvikfleet_FrontSlots_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.3395, 0.097, 0.2954 }, offsetM = { 0.1722, 0.4989, -2.2639 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_15", material = Enum.Material.SmoothPlastic, store = true },
	FrontSlots_CutR = { mesh = "SK_krownvikfleet_FrontSlots_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.3441, 0.097, 0.2954 }, offsetM = { -0.1745, 0.4989, -2.2639 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_15", material = Enum.Material.SmoothPlastic, store = true },
	G_Frame = { mesh = "SK_krownvikfleet_G_Frame", slot = "grille", option = "black mesh", sizeM = { 0.824, 0.24, 0.1205 }, offsetM = { 0, 0.7089, -2.3879 }, color = Color3.fromRGB(14, 15, 17), material = Enum.Material.SmoothPlastic },
	G_Mesh = { mesh = "SK_krownvikfleet_G_Mesh", slot = "grille", option = "black mesh", sizeM = { 0.7934, 0.2086, 0.0914 }, offsetM = { 0, 0.7089, -2.3891 }, color = Color3.fromRGB(20, 21, 23), material = Enum.Material.Metal },
	Holder_Front = { mesh = "SK_Holder_Front", slot = "plates", option = "empty holders", sizeM = { 0.5, 0.115, 0.011 }, offsetM = { 0, 0.4399, -2.5865 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Holder_Rear = { mesh = "SK_Holder_Rear", slot = "plates", option = "empty holders", sizeM = { 0.33, 0.16, 0.011 }, offsetM = { 0, 0.7899, 2.6904 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Black = { mesh = "SK_krownvikfleet_M_Black", slot = "misc_engine", option = "on", sizeM = { 0.3601, 0.1648, 0.4202 }, offsetM = { 0.4391, 0.7632, -1.9929 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	M_Loom = { mesh = "SK_krownvikfleet_M_Loom", slot = "misc_engine", option = "on", sizeM = { 0.1483, 0.0503, 0.1022 }, offsetM = { 0.506, 0.8065, -1.9806 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	M_Red = { mesh = "SK_krownvikfleet_M_Red", slot = "misc_engine", option = "on", sizeM = { 0.9076, 0.0688, 0.278 }, offsetM = { -0.1197, 0.815, -2.0163 }, color = Color3.fromRGB(186, 28, 24), material = Enum.Material.SmoothPlastic },
	M_Steel = { mesh = "SK_krownvikfleet_M_Steel", slot = "misc_engine", option = "on", sizeM = { 0.3259, 0.0721, 0.4327 }, offsetM = { 0.4639, 0.8037, -1.9728 }, color = Color3.fromRGB(168, 170, 174), material = Enum.Material.Metal },
	M_Yellow = { mesh = "SK_krownvikfleet_M_Yellow", slot = "misc_engine", option = "on", sizeM = { 0.1782, 0.0189, 0.2533 }, offsetM = { 0.3471, 0.8203, -2.0656 }, color = Color3.fromRGB(222, 180, 40), material = Enum.Material.SmoothPlastic },
	N_Black_L = { mesh = "SK_krownvikfleet_N_Black_L", slot = "inner", option = "fenders", sizeM = { 0.1558, 0.5838, 0.8496 }, offsetM = { -0.8146, 0.601, -1.4563 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Black_R = { mesh = "SK_krownvikfleet_N_Black_R", slot = "inner", option = "fenders", sizeM = { 0.1558, 0.5838, 0.8496 }, offsetM = { 0.8146, 0.601, -1.4563 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	N_Loom_L = { mesh = "SK_krownvikfleet_N_Loom_L", slot = "inner", option = "fenders", sizeM = { 0.1073, 0.2209, 0.9946 }, offsetM = { -0.7906, 0.7402, -1.5578 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Loom_R = { mesh = "SK_krownvikfleet_N_Loom_R", slot = "inner", option = "fenders", sizeM = { 0.1073, 0.2209, 0.9946 }, offsetM = { 0.7906, 0.7402, -1.5578 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	N_Paint_L = { mesh = "SK_krownvikfleet_N_Paint_L", slot = "inner", option = "fenders", sizeM = { 0.1615, 0.6835, 1.1681 }, offsetM = { -0.7753, 0.573, -1.3731 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_Paint_R = { mesh = "SK_krownvikfleet_N_Paint_R", slot = "inner", option = "fenders", sizeM = { 0.1615, 0.6835, 1.1681 }, offsetM = { 0.7753, 0.573, -1.3731 }, paint = true, material = Enum.Material.SmoothPlastic },
	N_PlugO_L = { mesh = "SK_N_PlugO_L_v2", slot = "inner", option = "fenders", sizeM = { 0.0224, 0.0186, 0.0309 }, offsetM = { -0.8204, 0.7845, -1.4796 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_PlugO_R = { mesh = "SK_N_PlugO_L_v2", slot = "inner", option = "fenders", sizeM = { 0.0224, 0.0186, 0.0309 }, offsetM = { 0.8204, 0.7845, -1.4796 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	N_Steel_L = { mesh = "SK_krownvikfleet_N_Steel_L", slot = "inner", option = "fenders", sizeM = { 0.1422, 0.5087, 0.8745 }, offsetM = { -0.7778, 0.6629, -1.4639 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	N_Steel_R = { mesh = "SK_krownvikfleet_N_Steel_R", slot = "inner", option = "fenders", sizeM = { 0.1422, 0.5087, 0.8745 }, offsetM = { 0.7778, 0.6629, -1.4639 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	Q_Aerial = { mesh = "SK_krownvikfleet_Q_Aerial", slot = "misc_rear", option = "on", sizeM = { 0.692, 0.6286, 1.7388 }, offsetM = { -0.02, 1.3245, 1.3834 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	Q_Bar = { mesh = "SK_krownvikfleet_Q_Bar", slot = "misc_front", option = "on", sizeM = { 1.3765, 0.556, 0.139 }, offsetM = { 0, 0.5219, -2.5565 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.Metal },
	Q_Chrome = { mesh = "SK_krownvikfleet_Q_Chrome", slot = "misc_front", option = "on", sizeM = { 0.514, 0.2616, 0.018 }, offsetM = { 0, 0.5569, -2.6008 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	Q_Mesh = { mesh = "SK_krownvikfleet_Q_Mesh", slot = "misc_front", option = "on", sizeM = { 0.45, 0.19, 0.008 }, offsetM = { 0, 0.5539, -2.6028 }, color = Color3.fromRGB(40, 42, 45), material = Enum.Material.Metal },
	Q_Pad = { mesh = "SK_krownvikfleet_Q_Pad", slot = "misc_front", option = "on", sizeM = { 0.525, 0.3893, 0.026 }, offsetM = { 0, 0.5569, -2.6378 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.Rubber },
	R_Beam = { mesh = "SK_krownvikfleet_R_Beam", slot = "inner", option = "rear", sizeM = { 1.2594, 0.1032, 0.1952 }, offsetM = { 0, 0.4749, 2.6073 }, color = Color3.fromRGB(112, 108, 102), material = Enum.Material.Metal },
	R_Black = { mesh = "SK_krownvikfleet_R_Black", slot = "inner", option = "rear", sizeM = { 1.7738, 0.1977, 0.4952 }, offsetM = { 0, 0.5462, 2.2533 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	R_Bolts = { mesh = "SK_krownvikfleet_R_Bolts", slot = "inner", option = "rear", sizeM = { 1.1611, 0.1031, 0.0225 }, offsetM = { 0, 0.4746, 2.5585 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Bolts_underbody = { mesh = "SK_krownvikfleet_R_Bolts_underbody", slot = "inner", option = "underbody", sizeM = { 0.2264, 0.2163, 0.008 }, offsetM = { 0, 0.3392, 1.5485 }, color = Color3.fromRGB(176, 172, 150), material = Enum.Material.Metal },
	R_Clip = { mesh = "SK_R_Clip", slot = "inner", option = "rear", sizeM = { 1.7044, 0.0102, 0.0266 }, offsetM = { 0, 0.6284, 2.3437 }, color = Color3.fromRGB(205, 205, 198), material = Enum.Material.SmoothPlastic },
	R_Foam = { mesh = "SK_krownvikfleet_R_Foam", slot = "inner", option = "rear", sizeM = { 1.1547, 0.0395, 0.0994 }, offsetM = { 0, 0.4927, 2.6878 }, color = Color3.fromRGB(28, 29, 31), material = Enum.Material.Slate },
	R_Foil = { mesh = "SK_krownvikfleet_R_Foil", slot = "inner", option = "rear", sizeM = { 1.4195, 0.0278, 0.6504 }, offsetM = { 0, 0.3575, 2.2609 }, color = Color3.fromRGB(178, 181, 184), material = Enum.Material.Metal },
	R_Hole = { mesh = "SK_krownvikfleet_R_Hole", slot = "inner", option = "rear", sizeM = { 0.8973, 0.0205, 0.0395 }, offsetM = { 0, 0.4746, 2.6721 }, color = Color3.fromRGB(14, 14, 14), material = Enum.Material.SmoothPlastic },
	R_Loom = { mesh = "SK_krownvikfleet_R_Loom", slot = "inner", option = "rear", sizeM = { 1.3774, 0.2793, 0.1863 }, offsetM = { 0, 0.5414, 2.5611 }, color = Color3.fromRGB(17, 17, 18), material = Enum.Material.Fabric },
	R_Panel = { mesh = "SK_krownvikfleet_R_Panel", slot = "inner", option = "rear", sizeM = { 1.7656, 0.3906, 0.617 }, offsetM = { 0, 0.5356, 2.2795 }, paint = true, material = Enum.Material.SmoothPlastic },
	R_PlugO = { mesh = "SK_krownvikfleet_R_PlugO", slot = "inner", option = "rear", sizeM = { 1.2776, 0.0228, 0.0307 }, offsetM = { 0, 0.6087, 2.5141 }, color = Color3.fromRGB(214, 92, 28), material = Enum.Material.SmoothPlastic },
	R_PlugY = { mesh = "SK_R_PlugY", slot = "inner", option = "rear", sizeM = { 0.0249, 0.0237, 0.0257 }, offsetM = { 0.1036, 0.3956, 2.6518 }, color = Color3.fromRGB(214, 196, 120), material = Enum.Material.SmoothPlastic },
	R_Rubber = { mesh = "SK_R_Rubber", slot = "inner", option = "rear", sizeM = { 0.9491, 0.2665, 0.5359 }, offsetM = { 0, 0.444, 2.2752 }, color = Color3.fromRGB(16, 16, 17), material = Enum.Material.SmoothPlastic },
	R_Steel = { mesh = "SK_krownvikfleet_R_Steel", slot = "inner", option = "rear", sizeM = { 0.9802, 0.0617, 0.6465 }, offsetM = { 0, 0.349, 2.3423 }, color = Color3.fromRGB(132, 134, 136), material = Enum.Material.Metal },
	R_Tub = { mesh = "SK_krownvikfleet_R_Tub", slot = "inner", option = "rear", sizeM = { 0.746, 0.1236, 0.9047 }, offsetM = { 0, 0.3022, 2.1382 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.SmoothPlastic },
	S_Arm = { mesh = "SK_krownvikfleet_S_Arm", slot = "inner", option = "underbody", sizeM = { 1.3686, 0.1902, 3.1547 }, offsetM = { 0, 0.3213, -0.0114 }, color = Color3.fromRGB(58, 58, 58), material = Enum.Material.Metal },
	S_Axle = { mesh = "SK_krownvikfleet_S_Axle", slot = "inner", option = "underbody", sizeM = { 1.32, 0.26, 2.544 }, offsetM = { 0, 0.3392, 0.3145 }, color = Color3.fromRGB(40, 41, 43), material = Enum.Material.Metal },
	S_Bar = { mesh = "SK_krownvikfleet_S_Bar", slot = "inner", option = "underbody", sizeM = { 1.2833, 0.0411, 0.3468 }, offsetM = { 0, 0.2981, -1.3703 }, color = Color3.fromRGB(46, 46, 48), material = Enum.Material.Metal },
	S_Black = { mesh = "SK_krownvikfleet_S_Black", slot = "misc_sides", option = "on", sizeM = { 0.1274, 0.128, 0.0203 }, offsetM = { 0.5557, 1.0649, -0.8591 }, color = Color3.fromRGB(22, 23, 25), material = Enum.Material.SmoothPlastic },
	S_Chrome = { mesh = "SK_krownvikfleet_S_Chrome", slot = "misc_sides", option = "on", sizeM = { 0.187, 0.1575, 0.1468 }, offsetM = { 0.574, 1.0598, -0.8141 }, color = Color3.fromRGB(226, 228, 232), material = Enum.Material.Metal },
	S_Cover = { mesh = "SK_krownvikfleet_S_Cover", slot = "inner", option = "underbody", sizeM = { 0.224, 0.2224, 0.056 }, offsetM = { 0, 0.3392, 1.5635 }, color = Color3.fromRGB(168, 30, 26), material = Enum.Material.SmoothPlastic },
	S_Damper = { mesh = "SK_krownvikfleet_S_Damper", slot = "inner", option = "underbody", sizeM = { 1.2611, 0.3598, 3.0349 }, offsetM = { 0, 0.545, 0.0072 }, color = Color3.fromRGB(30, 31, 33), material = Enum.Material.Metal },
	S_Glass = { mesh = "SK_krownvikfleet_S_Glass", slot = "misc_sides", option = "on", sizeM = { 0.1313, 0.131, 0.0195 }, offsetM = { 0.5553, 1.0649, -0.8701 }, color = Color3.fromRGB(206, 212, 218), material = Enum.Material.Glass, transparency = 0.45 },
	S_Rod = { mesh = "SK_krownvikfleet_S_Rod", slot = "inner", option = "underbody", sizeM = { 1.1741, 0.1866, 2.9419 }, offsetM = { 0, 0.6322, 0.0092 }, color = Color3.fromRGB(200, 202, 205), material = Enum.Material.Metal },
	S_Spring = { mesh = "SK_krownvikfleet_S_Spring", slot = "inner", option = "underbody", sizeM = { 1.1921, 0.2316, 3.0281 }, offsetM = { 0.0016, 0.6007, 0.0081 }, color = Color3.fromRGB(196, 40, 34), material = Enum.Material.SmoothPlastic },
	Trim_12_CutB = { mesh = "SK_krownvikfleet_Trim_12_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.173, 0.2946, 0.0994 }, offsetM = { 0, 0.5049, 2.6365 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_12", material = Enum.Material.SmoothPlastic, store = true },
	Trim_12_CutL = { mesh = "SK_krownvikfleet_Trim_12_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.5453, 0.4017, 0.9651 }, offsetM = { 0.1861, 0.4514, 2.2036 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_12", material = Enum.Material.SmoothPlastic, store = true },
	Trim_12_CutR = { mesh = "SK_krownvikfleet_Trim_12_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.55, 0.4017, 0.9651 }, offsetM = { -0.1885, 0.4514, 2.2036 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_12", material = Enum.Material.SmoothPlastic, store = true },
	Trim_15_CutB = { mesh = "SK_krownvikfleet_Trim_15_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.1644, 0.105, 0.1697 }, offsetM = { 0, 0.5348, 2.6109 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_15", material = Enum.Material.SmoothPlastic, store = true },
	Trim_15_CutL = { mesh = "SK_krownvikfleet_Trim_15_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.4567, 0.105, 0.3264 }, offsetM = { 0.1462, 0.5348, 2.5325 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_15", material = Enum.Material.SmoothPlastic, store = true },
	Trim_15_CutR = { mesh = "SK_krownvikfleet_Trim_15_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.4616, 0.105, 0.3283 }, offsetM = { -0.1486, 0.5348, 2.5316 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_15", material = Enum.Material.SmoothPlastic, store = true },
	Trim_3_CutB = { mesh = "SK_krownvikfleet_Trim_3_CutB", slot = "rear_bumper", option = "both corners cut", sizeM = { 1.173, 0.3748, 0.1575 }, offsetM = { 0, 0.4648, 2.7309 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_3", material = Enum.Material.SmoothPlastic, store = true },
	Trim_3_CutL = { mesh = "SK_krownvikfleet_Trim_3_CutL", slot = "rear_bumper", option = "left corner cut", sizeM = { 1.5353, 0.4017, 1.0885 }, offsetM = { 0.1811, 0.4514, 2.2654 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_3", material = Enum.Material.SmoothPlastic, store = true },
	Trim_3_CutR = { mesh = "SK_krownvikfleet_Trim_3_CutR", slot = "rear_bumper", option = "right corner cut", sizeM = { 1.5399, 0.4017, 1.0885 }, offsetM = { -0.1835, 0.4514, 2.2654 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_3", material = Enum.Material.SmoothPlastic, store = true },
	Trim_42_CutB = { mesh = "SK_krownvikfleet_Trim_42_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0246, 0.3598, 0.205 }, offsetM = { 0, 0.4351, -2.415 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_42", material = Enum.Material.SmoothPlastic, store = true },
	Trim_42_CutL = { mesh = "SK_krownvikfleet_Trim_42_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.4093, 0.3704, 0.696 }, offsetM = { 0.1923, 0.4298, -2.1695 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_42", material = Enum.Material.SmoothPlastic, store = true },
	Trim_42_CutR = { mesh = "SK_krownvikfleet_Trim_42_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.4139, 0.3704, 0.696 }, offsetM = { -0.1947, 0.4298, -2.1695 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_42", material = Enum.Material.SmoothPlastic, store = true },
	Trim_43_CutB = { mesh = "SK_krownvikfleet_Trim_43_CutB", slot = "front_bumper", option = "both corners cut", sizeM = { 1.0192, 0.0682, 0.0779 }, offsetM = { 0, 0.3263, -2.4046 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_43", material = Enum.Material.SmoothPlastic, store = true },
	Trim_43_CutL = { mesh = "SK_krownvikfleet_Trim_43_CutL", slot = "front_bumper", option = "left corner cut", sizeM = { 1.145, 0.0712, 0.0968 }, offsetM = { 0.0629, 0.3278, -2.3951 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_43", material = Enum.Material.SmoothPlastic, store = true },
	Trim_43_CutR = { mesh = "SK_krownvikfleet_Trim_43_CutR", slot = "front_bumper", option = "right corner cut", sizeM = { 1.1496, 0.0712, 0.0968 }, offsetM = { -0.0652, 0.3278, -2.3951 }, color = Color3.fromRGB(164, 163, 166), like = "Trim_43", material = Enum.Material.SmoothPlastic, store = true },
	U_Clip = { mesh = "SK_krownvikfleet_U_Clip", slot = "inner", option = "underbody", sizeM = { 1.6791, 0.3347, 3.6539 }, offsetM = { 0, 0.6022, 0.0223 }, color = Color3.fromRGB(62, 64, 67), material = Enum.Material.SmoothPlastic },
	U_Liner_F = { mesh = "SK_krownvikfleet_U_Liner_F", slot = "inner", option = "underbody", sizeM = { 1.8005, 0.5435, 0.5916 }, offsetM = { 0, 0.5015, -1.514 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Liner_R = { mesh = "SK_krownvikfleet_U_Liner_R", slot = "inner", option = "underbody", sizeM = { 1.8005, 0.5363, 3.1412 }, offsetM = { 0, 0.5023, 0.3001 }, color = Color3.fromRGB(23, 24, 26), material = Enum.Material.Fabric },
	U_Pan = { mesh = "SK_krownvikfleet_U_Pan", slot = "inner", option = "underbody", sizeM = { 1.694, 0.1589, 4.0457 }, offsetM = { 0, 0.2855, 0.2861 }, color = Color3.fromRGB(26, 27, 29), material = Enum.Material.SmoothPlastic },
	U_Pipe = { mesh = "SK_krownvikfleet_U_Pipe", slot = "inner", option = "underbody", sizeM = { 0.1785, 0.1131, 1.9385 }, offsetM = { 0.0323, 0.185, -0.2953 }, color = Color3.fromRGB(128, 122, 114), material = Enum.Material.Metal },
	U_Rail = { mesh = "SK_krownvikfleet_U_Rail", slot = "inner", option = "underbody", sizeM = { 1.5204, 0.1624, 3.6567 }, offsetM = { 0, 0.2442, 0.1526 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.Metal },
	U_Tank = { mesh = "SK_krownvikfleet_U_Tank", slot = "inner", option = "underbody", sizeM = { 0.988, 0.072, 0.4429 }, offsetM = { 0, 0.2107, 0.8674 }, color = Color3.fromRGB(34, 35, 37), material = Enum.Material.SmoothPlastic },
	V_Bolts = { mesh = "SK_V_Bolts", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0143, 0.115, 0.1225 }, offsetM = { -0.0853, -0.0053, 0 }, color = Color3.fromRGB(60, 62, 65), material = Enum.Material.Metal },
	V_Disc = { mesh = "SK_D_Disc", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.0614, 0.3029, 0.3152 }, offsetM = { -0.0137, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	V_Rim = { mesh = "SK_V_Rim", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.1913, 0.5198, 0.5198 }, offsetM = { -0.0316, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	V_Tyre = { mesh = "SK_V_Tyre", slot = "wheels", option = "chrome five-spoke", sizeM = { 0.226, 0.6784, 0.6784 }, offsetM = { -0.036, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Disc_Alloy7 = { mesh = "SK_D_Disc", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.0614, 0.3029, 0.3152 }, offsetM = { -0.0721, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi18 = { mesh = "SK_D_Disc", slot = "wheels", option = "multi-spoke", sizeM = { 0.0614, 0.3029, 0.3152 }, offsetM = { -0.0702, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Disc_Multi19 = { mesh = "SK_D_Disc", slot = "wheels", option = "twin-spoke", sizeM = { 0.0614, 0.3029, 0.3152 }, offsetM = { -0.0708, 0, 0.0061 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	W_Rim_Alloy7 = { mesh = "SK_W_Rim_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.1903, 0.4257, 0.4257 }, offsetM = { -0.0342, 0, 0 }, color = Color3.fromRGB(196, 199, 204), material = Enum.Material.Metal },
	W_Rim_Multi18 = { mesh = "SK_W_Rim_Multi18", slot = "wheels", option = "multi-spoke", sizeM = { 0.1944, 0.4768, 0.4768 }, offsetM = { -0.0344, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Rim_Multi19 = { mesh = "SK_W_Rim_Multi19", slot = "wheels", option = "twin-spoke", sizeM = { 0.1944, 0.5034, 0.5034 }, offsetM = { -0.035, 0, 0 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	W_Tyre_16_Alloy7 = { mesh = "SK_W_Tyre_16_Alloy7", slot = "wheels", option = "7-spoke alloy", sizeM = { 0.2234, 0.6784, 0.6784 }, offsetM = { -0.0373, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_18_Multi18 = { mesh = "SK_D_Tyre", slot = "wheels", option = "multi-spoke", sizeM = { 0.2272, 0.6784, 0.6784 }, offsetM = { -0.0354, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	W_Tyre_19_Multi19 = { mesh = "SK_V_Tyre", slot = "wheels", option = "twin-spoke", sizeM = { 0.226, 0.6784, 0.6784 }, offsetM = { -0.036, 0, 0 }, color = Color3.fromRGB(22, 22, 23), material = Enum.Material.Rubber },
	B_Backing = { mesh = "SK_B_Backing", slot = "wheels", option = "black steel", sizeM = { 0.0244, 0.3825, 0.3825 }, offsetM = { -0.061, 0, 0 }, color = Color3.fromRGB(120, 123, 126), material = Enum.Material.Metal },
	B_Nuts = { mesh = "SK_B_Nuts", slot = "wheels", option = "black steel", sizeM = { 0.0829, 0.258, 0.1747 }, offsetM = { -0.0823, -0.0643, 0.0183 }, color = Color3.fromRGB(214, 216, 220), material = Enum.Material.Metal },
	D_Mesh = { mesh = "SK_D_Mesh", slot = "wheels", option = "deep-dish mesh", sizeM = { 0.0778, 0.4088, 0.4088 }, offsetM = { -0.0377, 0, 0 }, color = Color3.fromRGB(178, 134, 58), material = Enum.Material.Metal },
	E_Duct = { mesh = "SK_krownvikfleet_E_Duct", slot = "inner", option = "engine", sizeM = { 1.079, 0.1624, 1.0077 }, offsetM = { -0.0012, 0.801, -1.6969 }, color = Color3.fromRGB(24, 25, 27), material = Enum.Material.SmoothPlastic },
	FrontSlots = { mesh = "SK_krownvikfleet_FrontSlots", slot = "split", option = "Trim_15", sizeM = { 1.6884, 0.097, 0.2954 }, offsetM = { -0.0023, 0.4989, -2.2639 }, like = "Trim_15", store = true },
	Trim_15_Rest = { mesh = "SK_krownvikfleet_Trim_15_Rest", slot = "split", option = "Trim_15", sizeM = { 1.754, 0.105, 0.3283 }, offsetM = { -0.0025, 0.5348, 2.5316 }, like = "Trim_15", store = true },
} :: { [string]: Piece }

return kit
