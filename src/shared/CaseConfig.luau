--!strict
-- The free daily case (Cases; docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Daily case"). The owner, 2026-11-05: "Daily case with streak. Straight
-- D1/D7 mechanic". Free and earned, so Roblox's paid-random-item rules do
-- not apply; the odds are shown in the case all the same. Nothing paid may
-- ever change them. TUNING.md "CaseConfig".
local CaseConfig = {}

CaseConfig.tiers = { "common", "uncommon", "rare", "epic", "legendary" }

CaseConfig.tierNames = {
	common = "COMMON",
	uncommon = "UNCOMMON",
	rare = "RARE",
	epic = "EPIC",
	legendary = "LEGENDARY",
} :: { [string]: string }

-- Desert colours, not the usual grey-green-blue: green means "yours" in
-- this UI (UI_SYSTEM.md), so no tier is green; legendary is the sodium of
-- prices and the chosen thing.
CaseConfig.tierColors = {
	common = Color3.fromHex("#B9AE9C"),
	uncommon = Color3.fromHex("#5FB3B3"),
	rare = Color3.fromHex("#5C8FE0"),
	epic = Color3.fromHex("#B06CE0"),
	legendary = Color3.fromHex("#FFBA5C"),
} :: { [string]: Color3 }

-- Percentages on day 1 of the streak (the owner's guide).
CaseConfig.baseOdds = { common = 60, uncommon = 25, rare = 11, epic = 3.5, legendary = 0.5 } :: { [string]: number }

-- Each streak day after the first multiplies every tier above common by
-- 1 + streakStep x (day - 1); common takes what is left (the guide: "day 2
-- +10%, day 3 +20%"). Up: a streak is worth more.
CaseConfig.streakStep = 0.1
CaseConfig.cycleDays = 7
-- The last day of the cycle draws only from this tier up, in the base ratio.
CaseConfig.floorTier = "rare"

-- The day turns at midnight in Riyadh.
CaseConfig.resetUtcOffsetHours = 3

-- Testing (the owner, 2026-11-18: "for testing purposes make the daily cases
-- unlimited"): in Studio the free case opens as often as you like. The day is
-- not marked as claimed and the streak does not move, so OPEN stays ready;
-- the roll, the grant and the scrap are as ever. Studio only: a live server
-- keeps one a day whatever this says. false brings the limit back to Studio.
CaseConfig.unlimitedInStudio = true

-- A duplicate's scrap by tier, and crafting a chosen item costs this many
-- duplicates of its tier (the guide: "10 duplicates -> 1 chosen Rare").
CaseConfig.scrap = { common = 5, uncommon = 15, rare = 50, epic = 150, legendary = 500 } :: { [string]: number }
CaseConfig.craftDuplicates = 10

-- Drops at this tier and up are told to the whole server in chat.
CaseConfig.announceTier = "legendary"

-- Every item the case can drop, by tier: every cosmetic but the stock ones,
-- the tyres (drift styles change the handling) and the VIP's paint. Graded
-- by the old cash price and the rare flag; three paints exist only here.
CaseConfig.items = {
	-- Common
	paint_pearl = "common",
	paint_sand = "common",
	paint_black = "common",
	paint_silver = "common",
	paint_gunmetal = "common",
	paint_olive = "common",
	finish_gloss = "common",
	rims_black = "common",
	rims_gunmetal = "common",
	rims_white = "common",
	head_xenon = "common",
	head_yellow = "common",
	tail_deep = "common",
	tint_light = "common",
	exhaust_single = "common",
	-- Uncommon
	paint_sodium = "uncommon",
	paint_green = "uncommon",
	paint_red = "uncommon",
	paint_blue = "uncommon",
	paint_clay = "uncommon",
	paint_teal = "uncommon",
	paint_gulf = "uncommon",
	finish_matte = "uncommon",
	rims_red = "uncommon",
	rims_chrome = "uncommon",
	head_amber = "uncommon",
	head_ice = "uncommon",
	tail_smoked = "uncommon",
	decal_hajwala = "uncommon",
	decal_sunset = "uncommon",
	decal_tarat = "uncommon",
	decal_natl = "uncommon",
	decal_white = "uncommon",
	tint_dark = "uncommon",
	exhaust_twin = "uncommon",
	flame_crackle = "uncommon",
	-- Rare
	paint_gold = "rare",
	paint_violet = "rare",
	paint_rose = "rare",
	finish_metallic = "rare",
	rims_bronze = "rare",
	rims_champagne = "rare",
	decal_gradient = "rare",
	exhaust_oval = "rare",
	exhaust_quad = "rare",
	tint_limo = "rare",
	flame_twostep = "rare",
	-- Epic
	rims_gold = "epic",
	exhaust_titanium = "epic",
	flame_blue = "epic",
	paint_frost = "epic", -- case only
	paint_oud = "epic", -- case only
	-- Legendary
	finish_chrome = "legendary",
	paint_mirage = "legendary", -- case only
} :: { [string]: string }

-- Remote calls a player may make per second.
CaseConfig.actionsPerSecond = 2

-- The case opening's room in layers (client/CaseLook.luau; the owner,
-- 2026-11-18: "build it 1:1 with same level of clairty and detail and
-- lighting as take a or b or c" of assets/generated/ui/screens/enhance2/case_*).
-- Paintings: assets/generated/ui/case_layers/ (plate_extend.png is the room;
-- tools/concepts/case_layers_jobs.json made it); TUNING.md "The case room".
CaseConfig.look = {
	-- CaseOpening's last camera key (CAM_M, prototype metres) and the frame
	-- the painting was made for: the phone emulator's 1222 x 562 capture.
	camera = {
		pos = Vector3.new(-0.15, 1.45, 1.58),
		target = Vector3.new(0.27, 1.24, 0.06),
		fov = 38,
		aspect = 1222 / 562,
	},
	-- The painting: W x H pixels, the reveal frame the box (x, y, w, h) in
	-- it; the rest is room for the earlier beats, which look further left.
	canvas = { x = 1358, y = 230, w = 1810, h = 768, W = 3168, H = 1344 },
	-- Walls of unlit panels square to that camera, `depth` studs out, each
	-- showing the painting from pixel row `top` down in rows of tile cuts
	-- (an upload is shrunk to 1024 across). Every cut has been passed through
	-- the inverse of the tone curve unlit panels get in this scene
	-- under `grade` (tools/case_scene/lut.swift: stored 34, 68, 102, 136,
	-- 170, 204, 255 showed 12, 45, 86, 128, 164, 192, 221), so it shows as
	-- painted, and pre-saturated by 1.25 against the grade's -0.2. Change the
	-- grade or the exposure and the cuts need redoing. Made from
	-- plate_extend_clean.png (the wrench where the box stands painted out:
	-- it poked from under the box's corner and made it float). `rightPad` stretches the
	-- last column for screens wider than the painting's frame.
	-- The room, at the back wall's distance:
	backdrop = {
		depth = 68,
		top = 0,
		brightness = 0.85, -- a touch darker than painted: the concepts' room is deeper
		rightPad = 0.15,
		tiles = {
			{ 105841890719636, 76271005117577, 83653523135045, 132288317775735 },
			{ 86970846380916, 111313331806547, 93110477959408, 108422963410494 },
		},
	},
	-- The bench: the painting from row 760 down, cut along the bench's edge,
	-- just behind the box and its open lid (the box's middle is about 31
	-- studs from that camera, the lid reaches about 37).
	bench = {
		depth = 38,
		top = 760,
		brightness = 0.85,
		rightPad = 0.15,
		tiles = { { 79553565965081, 126964690918869, 100582051204487, 73222761684731 } },
	},
	-- Behind the walls: where an early beat looks past the painting's edge.
	backstop = { depth = 90, color = Color3.fromRGB(16, 13, 12) },
	-- The exposure the paintings were corrected for (the world's own), held
	-- while the case plays; and the focus blur, lighter than the opening's
	-- 0.22 / 3 so the room reads as in the concepts.
	exposure = -0.3,
	-- Case_Color while the case plays: a lift so the darkest channels are
	-- not crushed to nothing (the box's red read as pure 81, 4, 2 against the
	-- concept's 72, 26, 25) and a little less saturation.
	grade = { brightness = 0.03, saturation = -0.2 },
	dof = { far = 0.08, radius = 10 },
	-- The contact shadow under the box (studs at rest; it grows and fades
	-- as the box hops).
	shadow = {
		-- full dark under the box's 11.5 x 5.7 footprint, a tight contact
		-- ring, then a soft fall-off (the camera sees the bench low, so a soft
		-- shadow alone showed as a few faint pixels)
		image = 139187742293092,
		size = Vector2.new(16, 11),
		transparency = 0,
		growPerStud = 0.12,
		fadePerStud = 0.15,
	},
	-- Sky faces cut from the painting: what metal reflects.
	sky = {
		ft = 102342669885287,
		bk = 126829183793487,
		lf = 83256769926691,
		rt = 78007629513274,
		up = 71532386548295,
		dn = 92814717504961,
	},
	lampBody = { "Shade", "Bulb", "Cord", "Socket", "ShadeGlow" },
	-- CaseOpening's lights (Case_<name>), by name: colour, BaseBrightness,
	-- range; `tier` lerps the colour that far toward the drop's tier colour.
	-- The painting's light: warm tungsten from above, cool from the window,
	-- nothing purple (the old wash came from PurpleRoom and PurpleFill).
	lights = {
		LampLight = { color = Color3.fromRGB(255, 196, 138), base = 3 },
		RimLight = { color = Color3.fromRGB(255, 186, 130), base = 0.6 },
		WallLight = { color = Color3.fromRGB(255, 170, 110), base = 0 },
		LeftCool = { color = Color3.fromRGB(130, 160, 255), base = 0.5 },
		Reveal = { color = Color3.fromRGB(235, 235, 245), base = 0.7, tier = 0.4 },
		PurpleRoom = { color = Color3.fromRGB(120, 140, 200), base = 0 },
		PurpleFill = { color = Color3.fromRGB(120, 140, 200), base = 0 },
		-- the violet from inside the box the concepts show (every take draws
		-- it, whatever the tier); short, since this place's lights pass
		-- through walls and a longer one turned the box's outside lavender
		BoxLight = { color = Color3.fromRGB(150, 95, 255), base = 3, range = 9 },
	} :: { [string]: { color: Color3, base: number, range: number?, tier: number? } },
	-- Written over CaseOpening.Config while the case plays.
	config = {
		Ambient = Color3.fromRGB(24, 22, 28),
		AmbientOpen = Color3.fromRGB(28, 25, 32),
		OutdoorAmbient = Color3.fromRGB(12, 10, 10),
		EnvironmentDiffuseScale = 0.3,
		EnvironmentSpecularScale = 1,
		TintIdle = Color3.fromRGB(255, 250, 244),
		TintOpen = Color3.fromRGB(255, 250, 244),
		BloomIdle = 0.25,
		BloomOpen = 0.35,
	} :: { [string]: any },
	-- The box's walls darken toward the bench (an unlit gradient on the
	-- body's faces, from `start` of the way down to `dark` at the foot), as
	-- the concepts' box sits in its own shadow.
	skirt = { part = "body_walls", start = 0.45, dark = 0.3 },
	-- The box's latches, hinge and handle (its parts without a painted look).
	fittings = { material = Enum.Material.Metal, color = Color3.fromHex("#5E5A57") },
	-- The swatch: dark metal edges and, on both faces, a generated chrome
	-- pillow (assets/generated/ui/case_layers/swatch_chrome.png, cut to its
	-- rounded shape) tinted by the drop's paint; white leaves it silver.
	swatch = {
		material = Enum.Material.Metal,
		color = Color3.fromHex("#3A3A3E"),
		face = 95996789574682, -- tone-corrected like the room
		canvas = Vector2.new(512, 683),
		lightInfluence = 0, -- lit, the box's violet washed the whole face
		brightness = 1.5, -- the concept's swatch is near 190 grey; at 1 it showed near 100
		-- a paint: its colour under the chrome, the chrome tinted `toward`
		-- white by that much and this see-through over it
		paint = { toward = 0.5, see = 0.4 },
		-- the box's violet caught on its lower edge, as in the concepts
		glow = { color = Color3.fromRGB(150, 95, 255), from = 0.7, alpha = 0.45, corner = 0.29 },
	},
	-- The effects (CaseLook 3c). Violet ones scale with the box's light
	-- (CaseOpening's BoxLight brightness over its base, capped at `cap`);
	-- `alpha` is their see-through at full light. Studs; `back`/`ahead` move
	-- along the box's depth (+ is away from the camera).
	fx = {
		glow = 79504697373101, -- a soft white ellipse
		nebula = 80327599523299, -- violet cloud for the open box's inside
		violet = Color3.fromRGB(150, 95, 255),
		cap = 1.2,
		inside = { size = Vector2.new(10.6, 5.0), lift = 4.9, back = 0, alpha = 0 },
		plume = { size = Vector2.new(20, 15), lift = 7, alpha = 0.25 },
		spill = { size = Vector2.new(26, 14), ahead = -4, alpha = 0.3 },
		-- painting pixels (x, y) of the lamp's bulb and the window
		halos = {
			{ x = 2183, y = 238, depth = 66, size = 26, color = Color3.fromRGB(255, 205, 150), alpha = 0.25 },
			{ x = 2471, y = 341, depth = 66, size = 18, color = Color3.fromRGB(255, 185, 140), alpha = 0.4 },
		},
		glitter = {
			size = Vector3.new(9, 10, 4),
			rate = 30,
			life = NumberRange.new(1.4, 2.6),
			speed = NumberRange.new(0.2, 0.8),
			rise = 0.6,
			sizes = { 0.25, 0.45 },
			colors = { Color3.fromRGB(235, 220, 255), Color3.fromRGB(170, 120, 255) },
		},
	},
	-- Dust drifting in the lamp's light over the bench (the concepts' motes):
	-- a box of space centred `lift` studs over the toolbox's foot.
	motes = {
		image = 102938579830516,
		size = Vector3.new(26, 18, 14),
		lift = 11,
		rate = 10,
		life = NumberRange.new(5, 9),
		speed = NumberRange.new(0.1, 0.35),
		sizes = { 0.07, 0.12 },
		color = Color3.fromRGB(255, 226, 190),
		alpha = 0.35,
		emission = 0.7,
	},
}

return CaseConfig
