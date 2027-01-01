--!strict
-- The few instance builders the components share: a frame, a line of text,
-- a corner, a stroke, a row. They take their looks from Theme and nothing
-- else; a component never calls Instance.new for these itself.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Make = {}

-- Images every screen may use: the slanted block (a 9-slice, white, tinted
-- by ImageColor3: flat and crisp since 2026-11-12, as the picked concepts'
-- blocks, tabs and buttons are; tools/concepts/slant.swift draws it. It was
-- a rounded, shaded button shape), a soft disc, the coin.
Make.art = {
	slant = "rbxassetid://117032573241770",
	slantSlice = Rect.new(78, 127, 434, 129),
	slantHeight = 256,
	-- How far it leans over that height.
	slantLean = 60,
	spot = "rbxassetid://94717258950017",
	-- A light's glow (white, tinted; the daily case's own: CaseConfig.look.glow):
	-- brighter and wider than `spot`, which is a soft shade.
	glow = "rbxassetid://79504697373101",
	coin = "rbxassetid://117391161025187",
	-- A magnifying glass (white, tinted): Roblox's fonts have no glyph for it.
	search = "rbxassetid://81747364737978",
	-- The passes' what-you-get icons (generated 2026-11-12:
	-- assets/generated/LOG.md, tools/concepts/store_art_jobs.json): white,
	-- tinted here.
	-- The passes' pictures: the game's own cars, painted (2x Cash: the Kamri
	-- sliding in its smoke; VIP: the Lekzas under a warm light).
	passDouble = "rbxassetid://109647392396397",
	passVip = "rbxassetid://84781019133615",
	-- Each pack's car as its showroom's tile and its reveal show it.
	-- (The real car, shot in the game and cut out: tools/concepts/packs3_cut.py.)
	packCar = { starter = "rbxassetid://110306906864449", vip = "rbxassetid://134917175415722" } :: { [string]: string },
	-- The store's pictures of the packs (the owner, 2026-12-22: "the image of
	-- the car itself in the preview should be like how it actually is", "cars
	-- seem out of place from back drop", then "the starter kit store graphic
	-- needs to be a lot better" and "shouldnt look so tacky"): the real car,
	-- shot in Studio dressed as the pack, painted into its place as one
	-- picture (tools/concepts/packs6_jobs.json, cut by packs6_cut.py): TODAY's
	-- banner, the panel it opens into and a PASSES card, all to the slant.
	-- What moves on each (Components/PackLife): `lit`, `lamps`, and `at` where
	-- the rest is on each cut, x, y, w and h in shares (packs6_cut.py
	-- prints them; the drift is kept inside the slant). Make them
	-- again if a pack's look, or its car, changes.
	-- The Starter's is the Kabris where the Kamri Lux stood, its panels coming off
	-- (`apart`; packs8_jobs.json, packs8_cut.py, which prints those numbers).
	-- (The Lux's: banner 131834789437214, panel 137086122660696, card
	-- 136887358576521, their lamps lit 98430190777997, 113516393977818,
	-- 140659372683104, its button 139364507181890, its cut-out 83451269954422,
	-- its cabin 94903806672622.)
	packScene = {
		starter = {
			banner = "rbxassetid://140515439806215",
			panel = "rbxassetid://101174539083098",
			card = "rbxassetid://133573123123831",
			lamps = {},
			at = {},
			apart = {
				bare = { banner = "rbxassetid://84938203111311", panel = "rbxassetid://82021731275311", card = "rbxassetid://122225496303753" },
				frame = { banner = { -1700, 630, 7600, 2054 }, panel = { 360, 690, 5575, 3330 }, card = { 560, -420, 4800, 3998 } },
				parts = "rbxassetid://82866609465833",
				pieces = {
					bumper = { box = { 1040, 1670, 1420, 760 }, at = Vector2.new(4, 4), size = Vector2.new(398, 213) },
					wing = { box = { 2110, 1380, 1076, 864 }, at = Vector2.new(410, 4), size = Vector2.new(301, 242) },
					bonnet = { box = { 1170, 1380, 1760, 440 }, at = Vector2.new(4, 260), size = Vector2.new(493, 123) },
					tail = { box = { 4630, 1480, 220, 450 }, at = Vector2.new(720, 4), size = Vector2.new(62, 126) },
				},
			},
		},
		vip = {
			banner = "rbxassetid://91946916571350",
			panel = "rbxassetid://82449557895857",
			card = "rbxassetid://86362362403119",
			lamps = { tail = "tail", tailFar = "tail", tips = "tips" },
			at = {
				flame = { banner = { 0.751, 0.6993, 0.2128, 0.254 }, panel = { 0.6125, 0.3929, 0.2685, 0.145 }, card = { 0.6234, 0.5327, 0.2976, 0.1152 }, tab = { 0.6614, 0.6611, 0.3418, 0.3528 } },
				tail = { banner = { 0.6808, 0.3979, 0.1208, 0.4468 }, panel = { 0.5238, 0.2208, 0.1524, 0.2551 }, card = { 0.5251, 0.3959, 0.1689, 0.2027 }, tab = { 0.5485, 0.2424, 0.1939, 0.6206 } },
				tailFar = { banner = { 0.7845, 0.4014, 0.0906, 0.3351 }, panel = { 0.6548, 0.2228, 0.1143, 0.1913 }, card = { 0.6702, 0.3975, 0.1266, 0.152 }, tab = { 0.7152, 0.2473, 0.1455, 0.4655 } },
				tips = { banner = { 0.7109, 0.4608, 0.2075, 0.7679 }, panel = { 0.5619, 0.2567, 0.2619, 0.4384 }, card = { 0.5673, 0.4244, 0.2902, 0.3484 }, tab = { 0.597, 0.3297, 0.3333, 1.0667 } },
			},
		},
	} :: { [string]: {
		banner: string,
		panel: string,
		card: string,
		lit: { [string]: string }?,
		lamps: { [string]: string },
		at: { [string]: { [string]: { number } } },
		-- Panels that come off (PackLife): each cut with them off and where it lies
		-- on the photograph (x, y, w, h, its pixels); the sheet the panels are on,
		-- and for each its box on the photograph and its place on that sheet.
		apart: {
			bare: { [string]: string },
			frame: { [string]: { number } },
			parts: string,
			pieces: { [string]: { box: { number }, at: Vector2, size: Vector2 } },
		}?,
	} },
	-- The same pictures cut close for the small buttons of the showroom
	-- (Components/PackTabs; packs7_cut.py, packs8_cut.py), and their shape (white, tinted).
	packTab = { starter = "rbxassetid://109955011766588", vip = "rbxassetid://132304902263461" } :: { [string]: string },
	packTabMask = "rbxassetid://117712270158444",
	packTabSize = Vector2.new(640, 200),
	-- The PASSES card's shape and its outline (white, tinted), its size.
	packCardMask = "rbxassetid://138536847041786",
	packCardEdge = "rbxassetid://91032129303930",
	packCardSize = Vector2.new(1024, 853),
	-- The game's blue flame, 24 frames of it, and sand on the wind (two strips
	-- of 512, each repeating once).
	packFlame = "rbxassetid://91408342322577",
	packDrift = "rbxassetid://82778712785099",
	-- The Kamri Lux's cabin (set aside with it: GarageConfig.packs.cabin).
	packCabin = "rbxassetid://94903806672622",
	-- The packs' pictures (2026-12-22, concepts packs/concept2; made by
	-- tools/concepts/packs2_art_jobs.json and cut by packs2_cut.py). The
	-- store's first page in its NEW look (`StoreFront` = "new"): the whole painting,
	-- 16:9, in two halves.
	packFront = {
		starter = { left = "rbxassetid://89835206004230", right = "rbxassetid://118374352076586" },
		vip = { left = "rbxassetid://124230457745726", right = "rbxassetid://106458644463287" },
	} :: { [string]: { left: string, right: string } },
	perkDouble = "rbxassetid://78863153792918",
	perkChat = "rbxassetid://104557016332469",
	perkTag = "rbxassetid://106404227933274",
	perkCar = "rbxassetid://139400172112757",
	perkCase = "rbxassetid://134260433593992",
	perkPaint = "rbxassetid://124319055545302",
	-- A white right triangle, its right angle bottom right: a card's cut
	-- corner, tinted the colour of what is behind the card.
	cornerCut = "rbxassetid://132429211630014",
	-- The car menu's stage: an empty turntable in a dusk desert (generated
	-- 2026-11-12 from the scene of concept cars_C: assets/generated/LOG.md,
	-- tools/concepts/cars_art_jobs.json), and its size in pixels.
	carStage = "rbxassetid://100291117124827",
	carStageSize = Vector2.new(1024, 434),
	-- The store's TODAY (generated 2026-11-12: tools/concepts/
	-- today_art_jobs.json): its scene, the game's Kamri sliding on a dusk
	-- highway, and that picture's size; the daily case's red toolbox, cut
	-- out; a brush stroke of paint (white, tinted: a colour's swatch).
	todayScene = "rbxassetid://92500305848133",
	todaySceneSize = Vector2.new(1024, 434),
	toolbox = "rbxassetid://117712959448429",
	-- TODAY's "stage" (the owner's pick of 2026-11-18; generated that day:
	-- tools/concepts/store_art3_jobs.json, cut into layers by tools/concepts/
	-- layers.swift). The same toolbox a finger open and open, for its lid
	-- lifting. A wet swatch of paint as three layers: its shape (white,
	-- tinted the paint), its shading (black) and its wet highlights (white).
	-- The parts a drop can be, each alone and neutral so it takes an item's
	-- colour as a tint: an exhaust tip, a wheel, a tyre, a headlamp, a tail
	-- lamp, a pane of glass; and a flame (white on clear, tinted).
	toolboxAjar = "rbxassetid://89618802417603",
	toolboxOpen = "rbxassetid://106047033592683",
	-- The case on TODAY in layers, drawn for the size it is shown at
	-- (tools/concepts/case_store_cut.py, 2026-12-25, the owner: "it looks
	-- really bad an pixelated now"): the box with the gold inside, its lid,
	-- the light out of the gap, the box shut. CaseLid picks the sheet.
	caseStoreSmall = { image = "", cell = Vector2.new(320, 273), step = Vector2.new(328, 281) },
	caseStoreLarge = { image = "", cell = Vector2.new(508, 434), step = Vector2.new(516, 442) },
	swatchBase = "rbxassetid://128888274095344",
	swatchLo = "rbxassetid://115978168733772",
	swatchHi = "rbxassetid://116294048152228",
	objTip = "rbxassetid://72303748139695",
	objFlame = "rbxassetid://139734722021234",
	-- Each exhaust flame as its own picture, tip and fire together, in its
	-- own colours (by ExhaustStyles id; tools/concepts/flames_cut.py).
	flames = {
		classic = "rbxassetid://108795235287936",
		crackle = "rbxassetid://101148259822310",
		twostep = "rbxassetid://109293126196247",
		blue = "rbxassetid://72304361299387",
	} :: { [string]: string },
	objWheel = "rbxassetid://114549687576930",
	objTyre = "rbxassetid://114447051672995",
	objHead = "rbxassetid://79005065551615",
	objTail = "rbxassetid://84078304797576",
	objGlass = "rbxassetid://128121466349112",
	-- The store's CASE (the owner's pick of 2026-11-19, concept store6/
	-- open_end with four tiers, store7/case4_end; generated that day:
	-- tools/concepts/store7_jobs.json). The toolbox as that page shows it,
	-- seen from the front with its lid tipped back and gold inside (512 x 412);
	-- the light out of it, white on clear, tinted (512 x 384, its source at the
	-- middle of its foot). (Its tiers' pictures are ClassMark's.)
	caseBox = "rbxassetid://120796234321039",
	caseBoxSize = Vector2.new(512, 412),
	caseRays = "rbxassetid://110133725345204",
	caseRaysSize = Vector2.new(512, 384),
	-- A desktop's left menu, drawn for the size it is shown at
	-- (tools/concepts/desk_tiles.py, 2026-12-16: the owner on a PC, "still
	-- look low quality and pixelated"; Roblox reads a GUI picture with no
	-- mipmaps, so one shrunk more than about twice stair-steps): one sheet
	-- (512 x 304) of the tiles' icons in 64 px cells (TileRaised), the case's
	-- toolbox and its rays at STORE's size (StoreBubble), their rects here;
	-- and the round slanted block (`round`) drawn 40 tall for the FREE flag,
	-- sliced at its middle (the 1000 px one was shrunk 50 times).
	deskTiles = "rbxassetid://91146571301175",
	deskToolbox = Rect.new(336, 0, 416, 69),
	deskRays = Rect.new(0, 140, 208, 296),
	roundSmall = "rbxassetid://129993951432786",
	roundSmallHeight = 40,
	roundSmallSlice = Rect.new(19, 19, 21, 21),
	-- The store's PLATES (the owner's pick of 2026-11-19, concept store4/
	-- plates_1_poster; generated that day: tools/concepts/
	-- store_art4_jobs.json, cut to their slants by tools/concepts/
	-- banner.swift). The banner: the game's sedan from behind on the dusk
	-- highway with a blank plate, and its outline (white, tinted); its size
	-- and how far it leans over its height. The poster: the blank plate
	-- close up, square on, and its outline. PlateStyles draws the plate
	-- being looked at on each blank one (UI/Screens/StorePlates' PLATE_AT).
	platesBanner = "rbxassetid://79650373993708",
	platesBannerEdge = "rbxassetid://95603865814412",
	platesBannerSize = Vector2.new(1024, 250),
	platesBannerLean = 34,
	platesPoster = "rbxassetid://135535550622413",
	platesPosterEdge = "rbxassetid://104593735383681",
	platesPosterSize = Vector2.new(512, 800),
	platesPosterLean = 36,
	-- TODAY as the owner's two picks of 2026-11-12 draw it (generated from
	-- the picked concepts with their panels taken off: tools/concepts/
	-- today2_art_jobs.json, assets/generated/LOG.md). "polish": the whole
	-- screen's scene, 1584 x 672, as two halves laid side by side (an upload
	-- is shrunk to 1024 across: whole, it was soft over a phone's screen).
	todayPlateLeft = "rbxassetid://130112127316098",
	todayPlateRight = "rbxassetid://71319248709756",
	todayPlateSize = Vector2.new(1584, 672),
	-- "push": the week's set as a slanted banner. Its picture, cut to the
	-- slant (tools/concepts/banner.swift: Roblox cannot clip to one), and
	-- the same outline as a white fill and a white edge, tinted here; their
	-- size and how far they lean over their height.
	todayBanner = "rbxassetid://98956846346607",
	todayBannerMask = "rbxassetid://93819015851118",
	todayBannerEdge = "rbxassetid://106256684609390",
	todayBannerSize = Vector2.new(1024, 298),
	todayBannerLean = 40,
	-- Blocks that lean as that banner does (tools/concepts/chip.swift; the
	-- slanted block every other screen wears leans 13 degrees against the
	-- banner's 7.6, which left a wedge between a block in the banner's corner
	-- and the banner's own side: the owner, 2026-11-19, "generally edges
	-- alignment needs to be improved"). `price` has the banner's own lower
	-- left corner and `clock` its upper left, each for a block that share of
	-- the banner's height (the corner's radius is drawn for it), their sides
	-- on the banner's edges square; `button` is a button on the opened
	-- panel, its sides parallel to the panel's. 512 x 256 each.
	chipPrice = "rbxassetid://126677040604611",
	chipPriceSlice = Rect.new(104, 127, 462, 129),
	chipPriceShare = 0.21,
	chipClock = "rbxassetid://120322327429248",
	chipClockSlice = Rect.new(120, 127, 462, 129),
	chipClockShare = 0.165,
	chipButton = "rbxassetid://134548882224765",
	chipButtonSlice = Rect.new(60, 127, 452, 129),
	chipHeight = 256,
	-- The same lean with rounder corners: the packs' buttons (Button's
	-- `soft`) and the ground of the banner's "ALL 9" (tools/concepts/pack_button.py).
	chipSoft = "rbxassetid://123502509378658",
	chipSoftSlice = Rect.new(110, 127, 402, 129),
	-- A button that leans as the PLATES poster does (36 over 800, 2.6
	-- degrees; chip.swift `20 20 20 20 36 800`, store9/final). The poster's
	-- BUY was the 13 degree block, as wide as the poster: its foot stood 5 px
	-- out past the poster's left side and its top 3 past the right (the
	-- owner, 2026-11-20, of a capture of it: "make sure no overflowing and
	-- that they are integrated/lined up well").
	chipPoster = "rbxassetid://92651349328083",
	chipPosterSlice = Rect.new(36, 127, 476, 129),
	-- "stage": that banner opened by a tap (the owner's pick of 2026-11-19,
	-- concept store8/set_c): the same slant carried on down to the foot of
	-- the page's left side, so it leans further over its greater height. Its
	-- own painting (store8/set_c_art: the concept's picture with the list and
	-- words taken off, the car larger and the road under it), cut the same
	-- way, with its fill and edge; and its dark parts as one white picture
	-- (tools/concepts/panel_shade.swift): the plate behind the list of the
	-- set's items and the band along the foot.
	-- (The painting is cut 82 rows lower in set_c_art than it first was
	-- (`115733967202634`), its foot made up by tools/concepts/tall.swift,
	-- and `todaySetShut` is the banner's own picture while it can open: the
	-- same rows of the same painting at the same size, 1024 x 298 leaning 40
	-- as `todayBanner`, whose fill and edge it wears. So opening changes no
	-- pixel of the picture; the panel only shows more of it. The banner had
	-- its own painting (`todayBanner`) with a smaller car elsewhere, and the
	-- panel's slid down 28 px to meet it: the owner, 2026-11-19, "i dont
	-- want it to look like the picture is resizing/lagging".)
	todaySet = "rbxassetid://111235280519850",
	todaySetShut = "rbxassetid://96396154354146",
	todaySetMask = "rbxassetid://134124273156308",
	todaySetEdge = "rbxassetid://140182052728249",
	todaySetShade = "rbxassetid://89656817882931",
	todaySetSize = Vector2.new(1024, 632),
	todaySetLean = 85,
	-- The welcome's starter cars (UI/Screens/WelcomeCars; generated
	-- 2026-11-12 from the owner's pick welcome_push_H with its labels taken
	-- off and its cars repainted as the game's three starters: tools/
	-- concepts/welcome_art_jobs.json): the whole screen's scene, 1376 x 768,
	-- as two halves side by side.
	welcomePlateLeft = "rbxassetid://78042659602909",
	welcomePlateRight = "rbxassetid://112815085453684",
	welcomePlateSize = Vector2.new(1376, 768),
	-- The same scene as moving layers (the owner, 2026-11-12: "see if there
	-- is a way you can make dynamic ... a mix of different/sepperated images
	-- and physical stuff"; tools/concepts/welcome_layers_jobs.json): the
	-- road with no cars on it, in two halves, and each starter on its own,
	-- in ShopConfig.starters' order. Each car was painted standing on a plain
	-- floor under the scene's low sun (welcome_ground_jobs.json) and is two
	-- pictures: `image`, the car cut out and trimmed to its outline (`size`;
	-- `lamps`: its headlights as shares of that), and `shadow`, its own
	-- painted shadow lifted off that floor (tools/concepts/
	-- ground_shadow.swift), whose box `shadowBox` gives in the car's width
	-- and height from the car's top left corner. The shadows were first soft
	-- ellipses, then drawn from each car's outline; neither read as a car
	-- standing on the road (the owner, twice, 2026-11-12). `plate`: the blank
	-- plate painted on its front bumper, measured off the picture (its middle
	-- and its size as shares of the car's, and how far it is turned, degrees):
	-- the first plate rolled in the welcome is fitted there.
	welcomeBgLeft = "rbxassetid://114959496240262",
	welcomeBgRight = "rbxassetid://76744432018239",
	welcomeCars = {
		{
			image = "rbxassetid://117270272110990",
			size = Vector2.new(774, 454),
			lamps = { Vector2.new(0.562, 0.6), Vector2.new(0.959, 0.518) },
			roof = Vector2.new(0.43, 0.03),
			plate = { x = 0.837, y = 0.777, w = 0.098, h = 0.095, turn = -9.5 },
			shadow = "rbxassetid://121641671572192",
			shadowBox = { x = 0, y = 0.6476, w = 1.4419, h = 0.6013 },
		},
		{
			image = "rbxassetid://118283225819925",
			size = Vector2.new(900, 436),
			lamps = { Vector2.new(0.718, 0.609), Vector2.new(0.975, 0.545) },
			roof = Vector2.new(0.44, 0.03),
			plate = { x = 0.911, y = 0.752, w = 0.066, h = 0.096, turn = -9 },
			shadow = "rbxassetid://109743661084389",
			shadowBox = { x = 0, y = 0.6614, w = 1.3469, h = 0.525 },
		},
		{
			image = "rbxassetid://120800390432570",
			size = Vector2.new(900, 389),
			lamps = { Vector2.new(0.756, 0.556), Vector2.new(0.976, 0.52) },
			roof = Vector2.new(0.43, 0.03),
			plate = { x = 0.949, y = 0.748, w = 0.051, h = 0.092, turn = -10.5 },
			shadow = "rbxassetid://78113208194883",
			shadowBox = { x = 0, y = 0.7005, w = 1.3107, h = 0.5652 },
		},
	},
	-- The car menu as the owner's pick of 2026-11-12 draws it (concept
	-- cars_polish_G: "ok now implement this for the garage car menu ... use
	-- principles/ideas from how you made the inital car select menu"), built
	-- the welcome's way, as layers (tools/concepts/cars2_art_jobs.json,
	-- assets/generated/LOG.md): the whole screen's scene with every panel,
	-- the car and the turntable taken off, 1584 x 672, in two halves; the
	-- turntable alone, cut out.
	carsPlateLeft = "rbxassetid://103411978501643",
	carsPlateRight = "rbxassetid://107552786932665",
	carsPlateSize = Vector2.new(1584, 672),
	carsTurntable = "rbxassetid://132739821816398",
	carsTurntableSize = Vector2.new(1024, 311),
	-- The painting on MY CARS' bar in its "ribbon" look (the owner's pick of
	-- 2026-11-20, concept mycars_h_bar_panorama; generated that day, tools/
	-- concepts/mycars_art_jobs.json `mycars_ribbon_far_2`, its lower 226 rows
	-- cut to the slant on its near side by tools/concepts/ribbon.swift).
	carsRibbon = "rbxassetid://86379267612256",
	carsRibbonSize = Vector2.new(1024, 146),
	-- The sunset heads of the garage's two sheets (UI/Screens/Garage
	-- `sheets`, the owner's pick of 2026-11-20): straight crops of two of the
	-- paintings made for the bar above (`mycars_ribbon`, `mycars_ribbon_far_2`;
	-- assets/generated/ui/garage_sheets/final), 550 x 126 each. `Car` has the
	-- sun at its left and stands over the categories; `Item` is the dusk end
	-- and stands over the items.
	sheetHeadCar = "rbxassetid://90472115849472",
	-- MY CARS on a PC, the picked car's panel (UI/Screens/CarsDesk): a
	-- sunset painted for its shape, the sun just set, 800 x 597
	-- (tools/concepts/cars_head_jobs.json, head_C).
	carsHead = "rbxassetid://132491073296298",
	sheetHeadItem = "rbxassetid://75889022295144",
	-- The slanted block drawn large, for a panel or a card (Make.panel:
	-- tools/concepts/panel.swift): its fill and its outline, 9-slices 1000
	-- tall with the slant's own lean.
	panel = "rbxassetid://98166784320344",
	panelEdge = "rbxassetid://110980332324012",
	panelSlice = Rect.new(280, 499, 284, 501),
	panelHeight = 1000,
	-- The same shape for a block a few fingers high (Make.card): corners a
	-- twelfth of its height and a line that is still a line at that size
	-- (panel.swift's `card 84 12`). Sliced as the panel.
	card = "rbxassetid://111700204060237",
	cardEdge = "rbxassetid://95365150985201",
	-- The same shape for a button, a chip or a tab a finger high (Make.round,
	-- Button's `round`): corners a sixth of its height, as the picked frames
	-- round their ROLL, chips and tab (seq_B_pick). Drawn 1000 wide so those
	-- corners stay out of the stretched middle (panel.swift's
	-- `round 170 24 1000`); sliced at its own middle.
	round = "rbxassetid://131839912401050",
	roundEdge = "rbxassetid://139644013128780",
	roundSlice = Rect.new(498, 499, 502, 501),
	-- The garage's category icons, one sheet of 128 px cells in the order of
	-- Garage/Looks/Parts.ICON (a tab's `icon` is its cell): white, tinted.
	garageIcons = "rbxassetid://71924428072059",
	garageIconCell = 128,
	-- The margin round a cell's drawing (the top row crops its own sheet by
	-- the same: TopBar's ICON_CROP).
	garageIconCrop = 22,
	stroke = "rbxassetid://88796412162372",
	-- Settings TIME OF DAY painted Riyadh desert skyline cards (540x256, chamfered
	-- bottom-right corner + matching glowing/idle rims, 2026-12-07).
	skySunset = "rbxassetid://82786682437760",
	skyNight = "rbxassetid://131607677607747",
	skyRimOn = "rbxassetid://125865406928144",
	skyRimOff = "rbxassetid://117342347329599",
}
-- A car as the car menu paints it: the game's own car painted in the
-- concept's style and light, standing on a plain floor (the welcome's
-- method). `image` is the car cut out and trimmed to its outline (`size`);
-- `shadow` its own painted shadow lifted off that floor (tools/concepts/
-- ground_shadow.swift), whose box `shadowBox` gives in the car's width and
-- height from the car's top left corner. The menu's older photos (CarPicker/
-- Art.cars: the game's car rendered on green) stand in for a car without
-- one.
export type Painted = {
	image: string,
	size: Vector2,
	shadow: string,
	shadowBox: { x: number, y: number, w: number, h: number },
}
Make.painted = {
	-- The packs' two cars, each as its pack dresses it (2026-12-22).
	kamrilux = {
		image = "rbxassetid://105820011481446",
		size = Vector2.new(900, 466),
		shadow = "rbxassetid://129390477745287",
		shadowBox = { x = -0.111, y = 0.5314, w = 1.2251, h = 0.5845 },
	},
	ghawwasa = {
		image = "rbxassetid://79826501513460",
		size = Vector2.new(900, 420),
		shadow = "rbxassetid://98222068785836",
		shadowBox = { x = -0.0391, y = 0.5609, w = 1.0391, h = 0.5689 },
	},
	-- 2026-12-23, the four cars added since (tools/concepts/cars3_art_jobs.json).
	hailuks = {
		image = "rbxassetid://138133589870075",
		size = Vector2.new(900, 478),
		shadow = "rbxassetid://89948426227095",
		shadowBox = { x = 0, y = 0.5934, w = 1, h = 0.4411 },
	},
	kabris = {
		image = "rbxassetid://110306906864449",
		size = Vector2.new(900, 433),
		shadow = "rbxassetid://110732806046916",
		shadowBox = { x = 0, y = 0.6211, w = 1, h = 0.4214 },
	},
	karolla = {
		image = "rbxassetid://131125283956048",
		size = Vector2.new(900, 408),
		shadow = "rbxassetid://81958726551597",
		shadowBox = { x = 0, y = 0.5767, w = 1.1539, h = 0.6004 },
	},
	altema = {
		image = "rbxassetid://75917283836595",
		size = Vector2.new(900, 440),
		shadow = "rbxassetid://126016325596559",
		shadowBox = { x = 0, y = 0.6127, w = 1, h = 0.4337 },
	},
	kamri07 = {
		image = "rbxassetid://112309992439953",
		size = Vector2.new(900, 441),
		shadow = "rbxassetid://78356340660658",
		shadowBox = { x = 0, y = 0.6196, w = 1, h = 0.4234 },
	},
	sonatta = {
		image = "rbxassetid://113648175073060",
		size = Vector2.new(900, 415),
		shadow = "rbxassetid://86186645907950",
		shadowBox = { x = 0, y = 0.6074, w = 1.1255, h = 0.4499 },
	},
	akord = {
		image = "rbxassetid://73381186079504",
		size = Vector2.new(900, 411),
		shadow = "rbxassetid://140507876009892",
		shadowBox = { x = -0.0194, y = 0.6358, w = 1.0229, h = 0.5087 },
	},
	kamri12 = {
		image = "rbxassetid://75201087484474",
		size = Vector2.new(900, 426),
		shadow = "rbxassetid://136158457691730",
		shadowBox = { x = 0, y = 0.6266, w = 1.0429, h = 0.5804 },
	},
	krownvik = {
		image = "rbxassetid://93491905673253",
		size = Vector2.new(900, 364),
		shadow = "rbxassetid://139707637078234",
		shadowBox = { x = 0, y = 0.688, w = 1, h = 0.5278 },
	},
	krownvikfleet = {
		image = "rbxassetid://100140774680120",
		size = Vector2.new(900, 374),
		shadow = "rbxassetid://97218051474017",
		shadowBox = { x = 0, y = 0.6113, w = 1, h = 0.437 },
	},
	tahu = {
		image = "rbxassetid://71415686115507",
		size = Vector2.new(900, 453),
		shadow = "rbxassetid://103974743355820",
		shadowBox = { x = 0, y = 0.6621, w = 1, h = 0.3709 },
	},
	kruzer80 = {
		image = "rbxassetid://126924241810730",
		size = Vector2.new(900, 501),
		shadow = "rbxassetid://116423373255113",
		shadowBox = { x = 0, y = 0.6731, w = 1, h = 0.352 },
	},
	lekzas = {
		image = "rbxassetid://71423260625454",
		size = Vector2.new(900, 401),
		shadow = "rbxassetid://90648340410845",
		shadowBox = { x = 0, y = 0.652, w = 1.0884, h = 0.498 },
	},
	kruzer300 = {
		image = "rbxassetid://79740503538177",
		size = Vector2.new(900, 467),
		shadow = "rbxassetid://79935653732000",
		shadowBox = { x = 0, y = 0.7186, w = 1, h = 0.3118 },
	},
	batrol = {
		image = "rbxassetid://92123453991098",
		size = Vector2.new(900, 497),
		shadow = "rbxassetid://102076888586978",
		shadowBox = { x = 0, y = 0.6401, w = 1, h = 0.4113 },
	},
} :: { [string]: Painted }

function Make.frame(parent: Instance?, name: string, color: Color3?, transparency: number?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color or Color3.new(1, 1, 1)
	f.BackgroundTransparency = if color then (transparency or 0) else 1
	f.Parent = parent
	return f
end

function Make.image(parent: Instance?, name: string, image: string, color: Color3?, transparency: number?): ImageLabel
	local i = Instance.new("ImageLabel")
	i.Name = name
	i.BackgroundTransparency = 1
	i.BorderSizePixel = 0
	i.Image = image
	i.ImageColor3 = color or Color3.new(1, 1, 1)
	i.ImageTransparency = transparency or 0
	i.Parent = parent
	return i
end

-- A line of text in one of Theme.type's styles, left aligned, not wrapped.
function Make.text(parent: Instance?, name: string, text: string, style: Theme.TextStyle, color: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.Text = text
	t.FontFace = style.font
	t.TextSize = style.size
	t.TextColor3 = color or Theme.color.text
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = parent
	return t
end

function Make.corner(o: GuiObject, radius: number): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = if radius >= Theme.radius.pill then UDim.new(0.5, 0) else UDim.new(0, radius)
	c.Parent = o
	return c
end

function Make.stroke(o: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

function Make.pad(o: GuiObject, top: number, right: number, bottom: number, left: number): UIPadding
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top)
	p.PaddingRight = UDim.new(0, right)
	p.PaddingBottom = UDim.new(0, bottom)
	p.PaddingLeft = UDim.new(0, left)
	p.Parent = o
	return p
end

-- Children in a row (or a column), `gap` apart. `rtl` runs a row from the
-- right.
function Make.list(o: GuiObject, vertical: boolean, gap: number, rtl: boolean?): UIListLayout
	local l = Instance.new("UIListLayout")
	l.FillDirection = if vertical then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, gap)
	l.VerticalAlignment = if vertical then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Center
	l.HorizontalAlignment = if rtl then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
	l.Parent = o
	return l
end

function Make.scale(o: GuiObject): UIScale
	local s = Instance.new("UIScale")
	s.Parent = o
	return s
end

-- How far a slanted shape of this height leans: neighbours overlap by
-- this to sit edge to edge.
function Make.lean(height: number): number
	return math.floor(height * Make.art.slantLean / Make.art.slantHeight + 0.5)
end

-- A slanted block's finish (Theme.glass): smoked glass. It is solid along
-- its top edge and grows see-through toward its foot, so the road or the
-- workshop behind shows in its lower half; a light block (a picked tab,
-- the orange action) stays solid. One UIGradient on the block's own image
-- and nothing else: a first try laid a light wash and a gold hairline over
-- the block as its children, and any scale-sized grandchild of a frame that
-- sizes itself to its content (the cash, a top bar tab) stretched that
-- frame to its parent's whole width (Studio's device emulator, 2026-11-12).
function Make.sheen(o: ImageLabel | ImageButton)
	local fall = Instance.new("UIGradient")
	fall.Name = "Glass"
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(Theme.glass.solidTo, 0),
		NumberSequenceKeypoint.new(1, Theme.glass.sheer),
	})
	fall.Parent = o
	local function follow()
		local c = o.ImageColor3
		fall.Enabled = (c.R + c.G + c.B) / 3 < 0.45
	end
	o:GetPropertyChangedSignal("ImageColor3"):Connect(follow)
	follow()
end

-- A flat dark surface's finish (Theme.glass), for a frame or a tile: its
-- fill falls a little toward its foot. Returns the gradient (off while the
-- surface is a light block: a picked tile).
function Make.glass(o: GuiObject): UIGradient
	local fall = Instance.new("UIGradient")
	fall.Name = "Glass"
	fall.Rotation = 90
	local foot = Theme.glass.foot
	fall.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(foot, foot, foot))
	fall.Parent = o
	return fall
end

-- Gives an image the slanted shape for its height: `round`, the one with
-- corners a sixth of its height (Make.art.round), or the crisp one.
function Make.shape(i: ImageLabel | ImageButton, height: number, round: boolean?)
	local o = i :: any
	o.ScaleType = Enum.ScaleType.Slice
	o.Image = if round then Make.art.round else Make.art.slant
	o.SliceCenter = if round then Make.art.roundSlice else Make.art.slantSlice
	o.SliceScale = height / (if round then Make.art.panelHeight else Make.art.slantHeight)
end

-- A raised slanted block (the store's BACK and tabs, the owner's pick of
-- 2026-12-08, "A, cleaned up"): `o`'s whole size in `color`, solid, over a
-- darker lip that shows `Theme.raisedLift` under it. Two children of `o`,
-- under whatever else it holds.
function Make.raise(o: GuiObject, height: number, color: Color3, lip: Color3)
	for i, c in { lip, color } do
		local l = Make.image(o, if i == 1 then "Lip" else "Face", "", c)
		Make.shape(l, height, true)
		l.ZIndex = i - 2
		l.Position = UDim2.fromOffset(0, if i == 1 then Theme.raisedLift else 0)
		l.Size = UDim2.fromScale(1, 1)
	end
end

-- Make.raise for a straight block (the garage's tiles and sub-tabs, dressed
-- as the store, 2026-12-09): rounded `radius`, the lip `Theme.raisedLift`
-- under it. Returns the face and the lip, to repaint.
function Make.raiseBox(o: GuiObject, color: Color3, lip: Color3, radius: number?): (Frame, Frame)
	local out: { Frame } = {}
	for i, c in { lip, color } do
		local l = Make.frame(o, if i == 1 then "Lip" else "Face", c, 0)
		Make.corner(l, radius or Theme.radius.md)
		l.ZIndex = i - 2
		l.Position = UDim2.fromOffset(0, if i == 1 then Theme.raisedLift else 0)
		l.Size = UDim2.fromScale(1, 1)
		out[i] = l
	end
	return out[2], out[1]
end

-- The slanted shape as a background, tinted: a title block, a tab, a chip.
-- `round`: with rounder corners (the screens of the owner's pick of
-- 2026-12-08: Theme.raised).
function Make.slant(parent: Instance?, name: string, height: number, color: Color3, transparency: number?, round: boolean?): ImageLabel
	local i = Make.image(parent, name, "", color, transparency)
	Make.shape(i, height, round)
	Make.sheen(i)
	return i
end

-- A block that leans as the store's banner does (Make.art.chip*), tinted:
-- `which` its corner of the banner, or a button on the banner's panel. No
-- finish of its own. Its side is `Make.bannerLean(height)` right of its
-- foot's.
function Make.chip(parent: Instance?, name: string, which: "price" | "clock" | "button" | "soft", height: number, color: Color3, transparency: number?): ImageLabel
	local art = Make.art
	local i = Make.image(parent, name, if which == "price" then art.chipPrice elseif which == "clock" then art.chipClock elseif which == "soft" then art.chipSoft else art.chipButton, color, transparency)
	i.ScaleType = Enum.ScaleType.Slice
	i.SliceCenter = if which == "price" then art.chipPriceSlice elseif which == "clock" then art.chipClockSlice elseif which == "soft" then art.chipSoftSlice else art.chipButtonSlice
	i.SliceScale = height / art.chipHeight
	return i
end

-- How far the banner's slant leans over this height (not rounded: a block
-- placed by it must meet the banner's side).
function Make.bannerLean(height: number): number
	return height * Make.art.todayBannerLean / Make.art.todayBannerSize.Y
end

-- The slanted shape large: a panel's or a card's ground (`edge`: its
-- outline instead), with the same lean for its height as Make.slant, so its
-- sides run parallel to the buttons and tabs laid on it. No finish of its
-- own: the screen sets its tint and how see-through it is.
function Make.panel(parent: Instance?, name: string, height: number, color: Color3, transparency: number?, edge: boolean?): ImageLabel
	local i = Make.image(parent, name, if edge then Make.art.panelEdge else Make.art.panel, color, transparency)
	i.ScaleType = Enum.ScaleType.Slice
	i.SliceCenter = Make.art.panelSlice
	i.SliceScale = height / Make.art.panelHeight
	return i
end

-- The slanted shape for a card, a chip or a bay on a panel: Make.panel's
-- with rounder corners and a heavier outline, which is what a block of a
-- hundred pixels needs to read as rounded and outlined at all (the first
-- plate's cards, built to seq_B_pick). Same lean, so it sits parallel to the
-- panel it stands on.
function Make.card(parent: Instance?, name: string, height: number, color: Color3, transparency: number?, edge: boolean?): ImageLabel
	local i = Make.image(parent, name, if edge then Make.art.cardEdge else Make.art.card, color, transparency)
	i.ScaleType = Enum.ScaleType.Slice
	i.SliceCenter = Make.art.panelSlice
	i.SliceScale = height / Make.art.panelHeight
	return i
end

-- The slanted shape for a button, a chip or a tab, rounder than a card's
-- (`edge`: its outline). Same lean as every block.
function Make.round(parent: Instance?, name: string, height: number, color: Color3, transparency: number?, edge: boolean?): ImageLabel
	local i = Make.image(parent, name, if edge then Make.art.roundEdge else Make.art.round, color, transparency)
	i.ScaleType = Enum.ScaleType.Slice
	i.SliceCenter = Make.art.roundSlice
	i.SliceScale = height / Make.art.panelHeight
	return i
end

-- A vertical fall from `top` (the image's own tint) to `foot`: a UIGradient
-- that darkens toward the foot by the ratio of the two (a gradient can only
-- multiply). Returns it, so a screen can switch it off (a picked block).
function Make.fall(o: ImageLabel | ImageButton, top: Color3, foot: Color3): UIGradient
	(o :: any).ImageColor3 = top
	local g = Instance.new("UIGradient")
	g.Name = "Fall"
	g.Rotation = 90
	local function ratio(a: number, b: number): number
		return if a > 0 then math.clamp(b / a, 0, 1) else 1
	end
	g.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(ratio(top.R, foot.R), ratio(top.G, foot.G), ratio(top.B, foot.B)))
	g.Parent = o
	return g
end

-- Marks `o` as part of a screen, not empty space: the menu closes on a
-- tap outside its screen (Menu's "Outside" button, under everything), and
-- it tells the two apart by this attribute on what is under the tap (the
-- old kit's panels carry it too: CarPicker/Kit.panel). Frames do not stop a
-- tap from reaching that button, Active or not.
Make.SOLID = "Panel"
function Make.solid(o: GuiObject)
	o:SetAttribute(Make.SOLID, true)
end

-- 1,234,567
function Make.money(n: number): string
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

-- A price in Robux, with Roblox's own sign for it (a glyph every one of its
-- faces has). It was typed "R$ 149" until 2026-12-22.
function Make.robux(n: number): string
	return `{utf8.char(0xE002)} {Make.money(n)}`
end

return Make
