--!strict
-- The free daily case (Cases; docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Daily case"). The owner, 2026-11-05: "Daily case with streak. Straight
-- D1/D7 mechanic". Free and earned, so Roblox's paid-random-item rules do
-- not apply; the odds are shown in the case all the same. Nothing paid may
-- ever change them. TUNING.md "CaseConfig".
local CaseConfig = {}

-- Four tiers (the owner, 2026-11-19, of the CASE page's fan of tier cards:
-- "remove uncommon, just common, rare, epic, legendary"). There were five;
-- what was uncommon is common now (`items`), and its chance went to common
-- (`baseOdds`), so rare and up drop exactly as often as before.
CaseConfig.tiers = { "common", "rare", "epic", "legendary" }

CaseConfig.tierNames = {
	common = "COMMON",
	rare = "RARE",
	epic = "EPIC",
	legendary = "LEGENDARY",
} :: { [string]: string }

-- Desert colours, not the usual grey-green-blue: green means "yours" in
-- this UI (UI_SYSTEM.md), so no tier is green; legendary is the sodium of
-- prices and the chosen thing.
CaseConfig.tierColors = {
	common = Color3.fromHex("#B9AE9C"),
	rare = Color3.fromHex("#5C8FE0"),
	epic = Color3.fromHex("#B06CE0"),
	legendary = Color3.fromHex("#FFBA5C"),
} :: { [string]: Color3 }

-- Percentages on day 1 of the streak (the owner's guide, which had common
-- 60 and uncommon 25: with uncommon gone, 2026-11-19, common is both, so
-- the three tiers above it keep the guide's chances. To make the case more
-- generous, take from common and give to rare).
CaseConfig.baseOdds = { common = 85, rare = 11, epic = 3.5, legendary = 0.5 } :: { [string]: number }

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
-- The same everywhere, a live server too (the owner, 2026-11-19: "make it so
-- that there is no opening limit for now /testing purposes"): OPEN is always
-- ready, the day is never marked and the streak never moves. Every open still
-- rolls and grants for real, so this hands out the whole case to whoever
-- taps: false before the game is opened to players.
CaseConfig.unlimited = true

-- A duplicate's scrap by tier, and crafting a chosen item costs this many
-- duplicates of its tier (the guide: "10 duplicates -> 1 chosen Rare").
CaseConfig.scrap = { common = 5, rare = 50, epic = 150, legendary = 500 } :: { [string]: number }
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
	rims_gunmetal = "rare", -- the owner, 2026-12-18: "make gunmetal rare" (was common)
	rims_white = "common",
	head_yellow = "common",
	tail_deep = "common",
	exhaust_single = "common",
	-- Common too since 2026-11-19 (they were uncommon)
	paint_sodium = "common",
	paint_green = "common",
	paint_red = "common",
	paint_blue = "common",
	paint_clay = "rare", -- the owner's table, 2026-12-18
	paint_teal = "rare", -- the owner's table, 2026-12-18
	paint_gulf = "rare", -- the owner's table, 2026-12-18
	finish_matte = "common",
	rims_red = "epic", -- the owner's table, 2026-12-18
	rims_chrome = "common",
	head_amber = "common",
	head_ice = "rare", -- headlights graded 2026-12-18, see `shown`
	head_laser = "rare",
	head_magenta = "epic",
	head_crimson = "legendary", -- case only
	tail_smoked = "common",
	decal_hajwala = "common",
	decal_sunset = "common",
	decal_tarat = "common",
	decal_natl = "common",
	decal_white = "common",
	tint_dark = "common",
	exhaust_twin = "common",
	flame_crackle = "common",
	-- Rare
	paint_gold = "rare",
	paint_violet = "rare",
	paint_rose = "epic", -- the owner's table, 2026-12-18
	finish_metallic = "rare",
	rims_bronze = "rare",
	decal_gradient = "rare",
	exhaust_oval = "rare",
	exhaust_quad = "rare",
	tint_limo = "rare",
	flame_twostep = "rare",
	-- Epic
	rims_gold = "legendary", -- the owner's table, 2026-12-18
	exhaust_titanium = "epic",
	paint_frost = "epic", -- case only
	paint_oud = "legendary", -- the owner's table, 2026-12-18 -- case only
	-- Legendary
	-- The pearl paints, in the Pearl finish's place (2026-12-19: pearl
	-- became paints; the finish had Chrome's place since 2026-12-18).
	paint_pearl_purple = "legendary",
	paint_pearl_red = "legendary",
	paint_pearl_ember = "legendary",
	paint_mirage = "legendary", -- case only
} :: { [string]: string }

-- The rarity shown for an item the case does not drop (the store's shelf,
-- Robux, the VIP's): the garage's glow and mark, and the reveal's card
-- (client RevealPlayer.tierOf). The owner's table, 2026-12-18 ("this is
-- what i had in mind ... reflect these into the customization garage using
-- glows"); the same day's regrade of `items` above is from it too. Listing
-- an id here never puts it in the case. Their table left Lagoon, Midnight
-- Purple, Mint and Violet ungraded and had no Gloss Black rims: those keep
-- what they had.
CaseConfig.shown = {
	paint_pink = "rare",
	paint_lime = "common",
	paint_sky = "common",
	paint_vip = "epic", -- sold for cash since 2026-12-22, not the VIP's
	-- The VIP pack's own (2026-12-22; the rims and the flame left the case).
	paint_royalblack = "legendary",
	rims_champagne = "legendary",
	flame_blue = "legendary",
	rims_copper = "rare",
	rims_blue = "epic",
	rims_rosegold = "legendary",
	-- Headlights (the owner, 2026-12-18: "do the same rarity update to
	-- headlights"; they gave no grades, so these are a first guess: the
	-- two warm whites common, Ice Blue rare in `items` above).
	head_mint = "rare",
	head_violet = "epic",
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
	-- it poked from under the box's corner and made it float). `rightPad`: how far
	-- (frame widths) a wall runs on past the painting's right edge, for screens
	-- wider than the painting's frame.
	-- The room, at the back wall's distance. (Its last column is cut from
	-- plate_extend_clean2.png since 2026-11-19: a dark radiator painted against
	-- the wall there stood beside the drop's card as a black square, "some
	-- weird square gap in bottom right" to the owner; it is bricks now.)
	backdrop = {
		depth = 68,
		top = 0,
		brightness = 0.85, -- a touch darker than painted: the concepts' room is deeper
		rightPad = 0.15,
		tiles = {
			{ 105841890719636, 76271005117577, 83653523135045, 108239506635339 },
			{ 86970846380916, 111313331806547, 93110477959408, 83451427738393 },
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
	-- if the box leaves the bench).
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
		-- (2026-11-19: three quarters of the way to the drop's tier colour, as
		-- every effect of the opening now is)
		BoxLight = { color = Color3.fromRGB(150, 95, 255), base = 3, range = 9, tier = 0.75 },
	} :: { [string]: { color: Color3, base: number, range: number?, tier: number? } },
	-- Written over CaseOpening.Config while the case plays.
	config = {
		-- the sun's hour and strength while the case plays (`sun` below), and
		-- the focus blur off: on the phone emulator it drew the box, a little
		-- out of focus, as coarse blocks (2026-11-19)
		ClockTime = 10.75,
		Brightness = 2.2,
		DepthOfField = false,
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
	-- The sun as the lamp (2026-11-19). This place's lighting is ShadowMap,
	-- where a lamp lights whatever is near it whichever way it faces: under
	-- the scene's lamps alone the box had no lit side and no shaded one, which
	-- is most of why it read flat (TUNING.md "The garage's sun" found the same
	-- for cars). Only the sun shades by the way a surface faces. So while the
	-- case plays the sun stands where the lamp hangs: `to` is the way to it
	-- from the box in the box's own space (+y up, -z toward the camera, +x the
	-- camera's left), `latitude` and config.ClockTime the hour that puts it
	-- there as the scene stands in the place (in Studio the look warns when it
	-- is more than about 5 degrees off: find them again by sweeping both for
	-- the largest Lighting:GetSunDirection():Dot(to in world space)). The
	-- hidden room and lamp stop casting shadows meanwhile.
	sun = {
		to = Vector3.new(0.3, 0.8, -0.5),
		latitude = -6,
		color = Color3.fromRGB(255, 214, 170), -- tungsten
	},
	-- The box's walls darken toward the bench (an unlit gradient on the
	-- body's faces, from `start` of the way down to `dark` at the foot), as
	-- the concepts' box sits in its own shadow.
	skirt = { part = "body_walls", start = 0.45, dark = 0.3 },
	-- The body's own walls in plain red enamel while the case plays
	-- (2026-12-25): the painted look's lighting changes at a hard line down
	-- the middle of the front, where its two halves mirror.
	enamel = { material = Enum.Material.Metal, color = Color3.fromHex("#861E16"), reflectance = 0.02 },
	-- The box's latches, hinge and handle (its parts without a painted look).
	fittings = { material = Enum.Material.Metal, color = Color3.fromHex("#5E5A57") },
	-- Warm halos on the painted lamp and window: painting pixels (x, y),
	-- `depth` studs out, a little in front of the painting.
	glow = 79504697373101, -- a soft white ellipse
	halos = {
		{ x = 2183, y = 238, depth = 66, size = 26, color = Color3.fromRGB(255, 205, 150), alpha = 0.25 },
		{ x = 2471, y = 341, depth = 66, size = 18, color = Color3.fromRGB(255, 185, 140), alpha = 0.4 },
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

-- The reel over the open case (Shared.CaseReel, client/CaseWheel; the owner,
-- 2026-12-25: "have it open and then spin through the options kind of above
-- the case - like a csgo case but in 3d over the case"; and of the first one,
-- the same day: "the idea is there but needs to improve big time ... the
-- rolling and item reveal need to be way better"). The cards come up out of
-- the box already rolling, run past the pointer on a drum the camera is
-- filled with, each one swelling as the reel slows, and stop on what the
-- server rolled. The rest swing away round the drum; the winner spins up and
-- comes to face the camera, its item leaping clear of the card. When each
-- part happens is CaseOpening.T. TUNING.md "The case's reel".
CaseConfig.reel = {
	-- The run: cards gone by, its seconds (CaseOpening.T.stop is read off
	-- it), the part of them spent getting up to speed, how it slows (2: the
	-- speed falls as the square of the time left, so the last second is a
	-- crawl; up: a harder brake, a longer crawl), how far from its middle a
	-- card may stop (0.5 is its edge) and the seconds it then takes to centre.
	travel = 36,
	seconds = 5.8,
	accelerate = 0.7,
	power = 2,
	off = 0.32,
	settle = 0.3,
	-- Cards before the first and after the winner, and how near the same item
	-- may come again.
	before = 5,
	after = 6,
	apart = 5,
	-- A tap runs the rest this many times faster, up to `skipTo` seconds
	-- before the stop, which is always seen.
	hurry = 7,
	skipTo = 0.9,

	-- Studs. A card, its corner and its pictures' pixels per stud.
	-- (4.9 x 6.3 at first: the front one was a third of the screen's height,
	-- under a box that filled half of it.)
	card = Vector3.new(5.6, 7.2, 0.42),
	corner = 0.5,
	pixels = 72,
	-- The drum: the way from card to card along it, how far its middle is
	-- behind the front card, the front card's middle over the box's foot and
	-- toward the camera from the box's middle.
	pitch = 6.3,
	radius = 20,
	height = 11.7,
	ahead = 1.2,
	-- How far the front card stands out toward the camera, at speed and as
	-- the reel stops, and the cards a second under which it starts to swell:
	-- the last few cards each get their moment.
	push = { 0.4, 3.4 },
	swell = 11,
	-- How far the item stands off its card, on the reel and once won.
	pop = { 0.45, 1.5 },
	-- Degrees round the drum at which a card is let go (nearly edge on, in
	-- the dark behind its neighbour); how bright a card is under the pointer
	-- and there; what its edge darkens to; how much darker the rest go once
	-- the reel has stopped.
	sides = 74,
	bright = { 1.2, 0.16 },
	shade = Color3.fromRGB(14, 11, 14),
	hush = 0.6,
	-- The deck in the box: a card's middle over the foot, its size there (of
	-- its own: it must fit inside), the way between two cards front to back,
	-- the seconds to come out and the wait from one card to the next outward.
	deck = { height = 2.7, size = 0.5, apart = 0.3, out = 0.8, wait = 0.06 },
	-- The seconds the rest take to swing away.
	leave = 0.55,
	-- The winner: how far it comes toward the camera, its middle over the
	-- box's foot, how much higher it goes on the way, the seconds it takes
	-- and its turns on the way by tier; then its resting turn and its slow
	-- sway (radians), which shows the item standing off the card.
	winner = {
		ahead = 4.4, height = 12.7, arc = 1, seconds = 1.05,
		turns = { common = 1, rare = 1, epic = 2, legendary = 3 } :: { [string]: number },
		rest = 0.06, sway = 0.24,
	},
	-- The pointer over and under the front card, a gold stud: its size, its
	-- gap to the card, and how far a passing card's edge knocks it away
	-- (studs; `back`: how stiffly it returns).
	-- (Two leaning neon triangles at first: they read as play buttons.)
	pointer = { size = 0.62, gap = 0.42, knock = 0.3, back = 16 },
	-- Light before the drop is known: the lamp's, coloured by whichever card
	-- is passing (`follow`: how fast it takes that colour, a second), so it
	-- tells nothing the front card does not.
	warm = Color3.fromRGB(255, 190, 110),
	follow = 5,
	-- A common card's ground, top to foot (the others wear Theme.tierCard);
	-- and a card's edge, by tier.
	common = ColorSequence.new(Color3.fromHex("#4A4650"), Color3.fromHex("#1D1A22")),
	metal = {
		common = Color3.fromHex("#8B867E"),
		rare = Color3.fromHex("#3F8FE0"),
		epic = Color3.fromHex("#9A4BE6"),
		legendary = Color3.fromHex("#E8A92E"),
	} :: { [string]: Color3 },
}

-- The show around the opening (client/CaseFx.luau; the owner, 2026-11-19:
-- "have another look at the case opening animation and really enhance/polish
-- it completely", after "effects are lacking big time"). Everything is timed
-- off the owner's timeline (CaseOpening.T and its curves) and coloured by the
-- drop's tier once the reel has stopped.
-- TUNING.md "The case's show".
CaseConfig.show = {
	-- How much of each effect a tier gets (sizes, counts, strengths are
	-- written for 1). Up: a bigger moment for that tier.
	power = { common = 0.4, rare = 0.7, epic = 0.85, legendary = 1 } :: { [string]: number },
	-- The box's own opening, the same for every tier: the reel has yet to say
	-- what dropped (2026-12-25; the light under the lid told it until then).
	-- (0.6, and the box hopped and rattled first, until the owner the same
	-- day: "no need for that bouncing animation at the beggning it can be a bit
	-- more subtle".)
	opening = 0.3,
	-- Lights and glows are the tier's colour at full brightness with its
	-- saturation times this (the tier colours are UI colours: as light, and
	-- under the scene's grade, they read grey. Rare's first rays were white).
	-- The hottest parts (rays, the column, the ring) are that colour `pale`
	-- of the way to white.
	saturate = 1.5,
	pale = 0.22,
	-- The screen goes to black on OPEN, holds until the room's paintings are
	-- fetched (at most `wait`) and have been drawn under it for `hold`, then
	-- clears over `fadeIn`; COLLECT goes through black the same way. Before,
	-- the first opening of a session showed the room black and the box
	-- unpainted for a second or more. The first opening of a session holds
	-- for `first` instead: the box's painted look is only made ready once the
	-- box is first drawn, and no call says when it is (fetching its maps
	-- ahead does not do it). Measured in a fresh Studio session on the phone
	-- emulator: still unpainted 2 s after the tap, painted by 3.5 s. The top
	-- row (DAILY CASE, the cash) stands on the black meanwhile.
	curtain = { out = 0.16, hold = 0.35, first = 2.3, wait = 3, fadeIn = 0.5, leave = 0.2 },
	-- Dark corners over the whole show (the prototype's): see-through at
	-- full strength.
	vignette = { image = 83232270805840, alpha = 0.25 },
	images = {
		glow = 79504697373101,
		rays = 90574982467446,
		ring = 86080994138692,
		pillar = 128124612000197,
		puff = 98861064319650,
		dot = 102938579830516,
	},
	-- Studs, in the box's own space (+y up from its foot, -z toward the
	-- camera). `alpha` is how solid at full strength (0..1).
	-- the lid's seam glowing once the latches are off
	-- (in front of the box's front wall, which is 2.84 from its middle: a
	-- glow behind it was cut off by the lid), with a hot line through it
	-- (17 x 4 lay over the lid and half the front as a milky haze on a pale tier)
	seam = { at = Vector3.new(0, 5.05, -3.0), size = Vector2.new(14, 2.2), alpha = 0.9, line = Vector2.new(12, 0.7) },
	-- the open box's inside
	inside = { at = Vector3.new(0, 4.9, 0), size = Vector2.new(10.6, 5.0), alpha = 0.75, core = 0.5 },
	-- light poured on the bench in front of the box
	spill = { ahead = -4, size = Vector2.new(28, 15), alpha = 0.6 },
	-- the glow standing over the open box
	plume = { at = Vector3.new(0, 7, 0), size = Vector2.new(22, 17), alpha = 0.55 },
	-- the column of light out of the box as it opens: `kick` at the opening, `stay` after
	pillar = { at = Vector3.new(0, 4.6, 0), size = Vector2.new(13, 30), kick = 0.9, stay = 0.22 },
	-- the screen's flash as the winner lands (alpha at power 1) and how fast it goes
	flash = { alpha = 0.26, decay = 7 },
	-- the ring across the bench as the winner lands: from `from` to `to` studs over `seconds`
	ring = { from = 9, to = 46, seconds = 0.7, alpha = 0.7 },
	-- sparks thrown out of the box at the opening
	-- (0.55 across read as snow on the phone)
	sparks = { count = 90, speed = NumberRange.new(14, 34), life = NumberRange.new(0.5, 1.2), size = 0.34, gravity = 38, spread = 38 },
	-- smoke rolling out of the box after it
	smoke = { count = 9, life = NumberRange.new(1.6, 2.8), size = { 3, 9 }, alpha = 0.82, rise = 3 },
	-- rays turning behind the winner's card once it has come forward: two layers, degrees a second
	rays = { size = 30, alpha = 0.5, spin = 14, back = 2.2, second = { scale = 0.66, spin = -22, alpha = 0.4 } },
	-- a soft halo behind the winner's card
	halo = { size = 17, alpha = 0.5 },
	-- glitter drifting round the winner's card, small and few (2026-12-25: at
	-- twice the size it read as white blobs; the star glints are gone)
	glitter = {
		size = Vector3.new(9, 10, 4),
		rise = 45, -- a second while it comes forward
		rate = 10, -- after
		life = NumberRange.new(1.2, 2.4),
		speed = NumberRange.new(0.3, 1.2),
		lift = 0.7,
		sizes = { 0.12, 0.24 },
	},
	-- Pro Sound Effects clips from the Creator Store, picked by name and by
	-- their loudness over time read in Studio (unheard): `from` skips the
	-- clip's silent lead-in (seconds), `lead` starts it that long before its
	-- beat so its loud part lands on it. Volume 0 silences one.
	sounds = {
		hit = { id = 9120189160, volume = 0.7, from = 0.27 }, -- "Toolbox Impact Wood Metal Hits" 15
		latch = { id = 9125921376, volume = 1, from = 0.57 }, -- "Seat Belt Latch Unlatch Metal Clicks" 9
		suck = { id = 9125807267, volume = 0.6, from = 0.28, lead = 0.3 }, -- "Rising Whoosh Hissing Suck Burst" 4
		lid = { id = 9120188628, volume = 0.75, from = 0.08 }, -- "Toolbox Impact Wood Metal Hits" 9
		whoosh = { id = 9126229267, volume = 0.22, from = 0, lead = 0.1 }, -- "Whoosh By Fast Airy Swooshing" 1
		tick = { id = 15675032796, volume = 0.55, from = 0 }, -- Roblox_UI_Small_Click: a card's edge past the pointer
		chime = { id = 9116394756, volume = 1.4, from = 0.3 }, -- "Magic Glows Soft Clusters Of Chiming Hits" 3
	} :: { [string]: { id: number, volume: number, from: number, lead: number? } },
}

return CaseConfig
