--!strict
-- The UI's one theme: "Sunset hajwala" (docs/ui-direction.md; the owner's
-- brief of 2026-11-11: "Overhaul the game's entire UI so it looks premium,
-- smooth and cohesive ... in our own 'Sunset hajwala' style"). Colours,
-- type, spacing, shapes, motion and sounds, from ref/garage-store-
-- presentation.md §5.2, §6, §9 and §10 unless a line says otherwise. Every
-- screen rebuilt in the overhaul draws from here through client
-- UI/Components and holds no colour, size or timing of its own. The older
-- tokens (UITheme, CarPicker/Kit's C, Looks/Parts' C) serve the screens not
-- rebuilt yet and go when the last of them does.
--
-- The owner on the palette, 2026-11-11: "yes you may replace the palette,
-- we can always change that". To try another, change `color` here: nothing
-- else names a colour.
local Theme = {}

local function hex(s: string): Color3
	return Color3.fromHex(s)
end

-- The spec's §10.1, plus what a working UI needs between its entries
-- (marked "derived": mixed from the two it sits between).
Theme.color = {
	ground = hex("#1A1423"), -- deep dusk: the dim behind a screen, the darkest surface
	panel = hex("#241B30"), -- a panel's fill
	panelHi = hex("#32263F"), -- derived: a card on a panel, a hovered row
	line = hex("#4B3A5E"), -- derived: hairlines and idle outlines
	accent = hex("#FF7A3D"), -- sunset orange: the one primary action
	accentHi = hex("#FF9A66"), -- derived: the accent under a pointer
	accentInk = hex("#1A1423"), -- words on the accent
	gold = hex("#E8B86D"), -- sand gold: prices, the picked thing
	goldInk = hex("#241505"), -- derived: words on gold
	text = hex("#FFF4E8"), -- primary text, and the light block of a picked tab
	textDim = hex("#BFAF9F"), -- secondary text, the Arabic beside a title
	textOff = hex("#7C6F7F"), -- derived: disabled words
	ink = hex("#1A1423"), -- words on a light block
	-- "Yours". The spec's highlight green is the flag's (#006C35), which
	-- does not read on the dusk ground; this is that green lifted until it
	-- does. Used small: the tick on OWNED and ON CAR, nothing else.
	owned = hex("#4CD08B"),
	error = hex("#DC3C3C"), -- can't afford, refused
	scrim = hex("#0D0912"), -- derived: under a modal
	-- Derived: a header's slanted block (a title, a tab, the cash) and a
	-- screen's frame, a step darker than a panel (the picked concepts' blocks
	-- are near black-violet, their cards lighter on them): the ground, six
	-- tenths of the way to the panel.
	block = hex("#20182B"),
	lip = hex("#0E0914"), -- under a raised dark block (Make.raise)
}

-- How see-through each surface is (0 solid).
Theme.alpha = {
	panel = 0.15, -- the spec: panels at 85%
	glass = 0.4, -- a panel the car must show through (the garage's strip)
	scrim = 0.5, -- the dim under a modal or a reveal
	off = 0.5, -- a disabled control
	block = 0.04, -- a header's block: all but solid
}

-- Rarity, by colour and by shape (the spec §9: "never by colour alone").
-- Four tiers, as the spec names and the game has (CaseConfig.tiers; there
-- was a fifth, uncommon, until 2026-11-19).
Theme.tier = {
	common = Color3.fromRGB(184, 188, 196),
	rare = Color3.fromRGB(63, 169, 255),
	epic = Color3.fromRGB(176, 92, 255),
	legendary = Color3.fromRGB(255, 184, 0),
} :: { [string]: Color3 }
-- How see-through a tier's glow is behind an item's picture (ItemCard): the
-- rarer, the brighter. All four were 0.45; the owner, 2026-12-18, asked for
-- the rarities to show in the garage "using glows", so common now sits back
-- with the ungraded cards (0.8) and the rest step up. The builder's
-- numbers, not yet seen by the owner: lower is brighter.
Theme.tierGlow = { common = 0.8, rare = 0.45, epic = 0.3, legendary = 0.15 } :: { [string]: number }
-- What else a card wears by tier (ItemCard; the owner, 2026-12-18: "work on
-- making the tiles better and the effects also way better as they get rarer
-- and rarer"; 2026-12-23: "make the effects of legendary/epic etc better in
-- the garage"). Until then a tier was its colour washed over the same violet
-- card, and gold over violet is mud: a legendary read as mustard. Now each
-- has a ground of its own, and each step up adds one thing that moves:
-- common none, rare none (a blue ground), epic a light that runs round its
-- rim, legendary turning rays besides (its picture also rose and settled
-- until 2026-12-23: "make sure the items in the boxes dont acutally
-- move/wiggle"). All of it
-- is on the card itself, none over the screen (sparkles and light flashes
-- were rejected, 2026-11-11). What only a pack has is above them all, in
-- foil (UI/Components/Prize).
--   ground   the card's colours, top to foot (nil: the plain card)
--   light    the glow behind the picture
--   rim      its outline's colours; `rimSeconds` for one turn (0: still)
--   sheen    a band of light crosses the card every this many seconds
--            (0: never), `shine` see-through at its brightest
--   rays     light turning behind the picture, this see-through (1: none)
export type TierCard = {
	ground: ColorSequence?,
	light: Color3?,
	rim: ColorSequence?,
	rimSeconds: number,
	sheen: number,
	shine: number,
	rays: number,
}
local function run(...: string): ColorSequence
	local keys: { ColorSequenceKeypoint } = {}
	local list = { ... }
	for i, c in list do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#list - 1), hex(c)))
	end
	return ColorSequence.new(keys)
end
Theme.tierCard = {
	common = { rimSeconds = 0, sheen = 0, shine = 1, rays = 1 },
	rare = {
		ground = run("#2F74B8", "#1F3F78", "#1C2147"),
		light = hex("#7CC8FF"),
		rim = run("#8FD2FF", "#3FA9FF", "#2A5FA8"),
		rimSeconds = 0, sheen = 0, shine = 1, rays = 1,
	},
	epic = {
		ground = run("#9A45E8", "#5C239E", "#2A1250"),
		light = hex("#E0A8FF"),
		rim = run("#7A35C8", "#B05CFF", "#F6E4FF", "#B05CFF", "#7A35C8"),
		rimSeconds = 4, sheen = 6, shine = 0.7, rays = 1,
	},
	legendary = {
		-- Gold falling to bronze, not orange: orange is the picked tab's and
		-- BUY's, and a card of it beside them was the loudest thing there.
		ground = run("#DDA02C", "#8F4F17", "#3A1A18"),
		light = hex("#FFF0B8"),
		rim = run("#E07A18", "#FFC83D", "#FFFFFF", "#FFC83D", "#E07A18"),
		rimSeconds = 2.8, sheen = 0, shine = 1, rays = 0.35,
	},
} :: { [string]: TierCard }
-- A car's class on the dealership's tiles and platform (UI/Components/
-- CarStripes, client Dealer; the owner, 2026-12-24: "put effects on the cars
-- ... make them different and more subtle than in the garage for the
-- cosmetics"). Not the garage's coloured ground, glow, rays and running rims
-- but paint: racing stripes laid across the tile behind the car, flat and
-- still, one more for each class up. Only a legendary's take a light now and
-- then; a pack's are the packs' gold foil.
--   stripes   each one's left edge and width, of the tile's width
--   colour    the paint, solid
--   light     the colour that crosses it, every `every` seconds (0: never)
--   seam      the light round the platform under the car (nil: the room's)
export type CarClass = { stripes: { { x: number, w: number } }, colour: Color3, light: Color3, every: number, seam: Color3?, foil: boolean? }
Theme.carClass = {
	common = { stripes = {}, colour = hex("#20182B"), light = hex("#20182B"), every = 0 },
	rare = {
		stripes = { { x = 0.6, w = 0.13 } },
		colour = hex("#2A5587"), light = hex("#2A5587"), every = 0, seam = hex("#3FA9FF"),
	},
	epic = {
		stripes = { { x = 0.5, w = 0.2 }, { x = 0.73, w = 0.055 } },
		colour = hex("#5E3391"), light = hex("#5E3391"), every = 0, seam = hex("#A24DFF"),
	},
	legendary = {
		stripes = { { x = 0.385, w = 0.055 }, { x = 0.475, w = 0.24 }, { x = 0.75, w = 0.055 } },
		colour = hex("#A8701F"), light = hex("#F2CB84"), every = 6, seam = hex("#FFC23D"),
	},
	pack = {
		stripes = { { x = 0.385, w = 0.055 }, { x = 0.475, w = 0.24 }, { x = 0.75, w = 0.055 } },
		colour = hex("#E8B86D"), light = hex("#FFF6DC"), every = 0, seam = hex("#FFE9B8"), foil = true,
	},
} :: { [string]: CarClass }

-- The dealership's other tile looks (UI/Components/CarTiles; the owner,
-- 2026-12-24, of the stripes: "not bad but not great either.... need you to
-- go a different direction ... this is maybe slightly too subtle. you can
-- make some variants of both for me to try"). Flat colour with hard edges:
--   wall    a wall behind the car, `floor` the ground it stands on
--   sign    a road sign's board
--   mark    a word, a strip or a tyre's mark on the dark tile
--   ink     words on `sign` and `mark`
--   metal   a metal's light, side to side (the METAL look)
export type CarTile = { wall: Color3, floor: Color3, sign: Color3, mark: Color3, ink: Color3, metal: ColorSequence }
Theme.carTile = {
	common = {
		wall = hex("#4A4058"), floor = hex("#352C42"), sign = hex("#453C52"), mark = hex("#6E6380"), ink = hex("#FFF4E8"),
		metal = run("#3B3346", "#4A4058", "#3B3346"),
	},
	rare = {
		wall = hex("#2F86D6"), floor = hex("#1E5C9A"), sign = hex("#1B66B0"), mark = hex("#3F9BEA"), ink = hex("#FFFFFF"),
		metal = run("#123A6B", "#2F86D6", "#C9E8FF", "#4DA3EA", "#1C5596", "#123A6B"),
	},
	epic = {
		wall = hex("#8B45D6"), floor = hex("#5F2B9C"), sign = hex("#7431BE"), mark = hex("#A35CF0"), ink = hex("#FFFFFF"),
		metal = run("#35135F", "#8B45D6", "#EBD2FF", "#A866EC", "#5F2B9C", "#35135F"),
	},
	legendary = {
		wall = hex("#F0AE2E"), floor = hex("#B87716"), sign = hex("#C98A12"), mark = hex("#F5B93A"), ink = hex("#2A1606"),
		metal = run("#7A4A0C", "#E3A02A", "#FFF3C4", "#F0B53C", "#A66A14", "#7A4A0C"),
	},
	pack = {
		wall = hex("#E8B86D"), floor = hex("#8C5A22"), sign = hex("#15101C"), mark = hex("#F2CB84"), ink = hex("#2A1606"),
		-- Rose gold, apart from the legendaries' yellow (a hologram stood as a flat
		-- blue slab over half a wide tile).
		metal = run("#6E3B33", "#D99A84", "#FFF4EC", "#EDB9A2", "#A8665A", "#6E3B33"),
	},
} :: { [string]: CarTile }
-- One turn of a legendary's rays, seconds.
Theme.tierRaySeconds = 14
Theme.tierOrder = { "common", "rare", "epic", "legendary" }
Theme.tierMark = {
	common = "dot",
	rare = "diamond",
	epic = "star",
	legendary = "sun",
} :: { [string]: string }

-- Plate tiers (the spec §9).
Theme.plate = {
	bronze = Color3.fromRGB(205, 127, 50),
	silver = Color3.fromRGB(192, 192, 192),
	gold = Color3.fromRGB(255, 215, 0),
	diamond = Color3.fromRGB(185, 242, 255),
} :: { [string]: Color3 }

-- Type. Roboto Condensed, bold and italic, is the display face and sets the
-- numerals too: it is the lettering of the concepts the owner picked on
-- 2026-11-12 ("replicate it as close as possible to the images ... match it
-- 1:1"; of Roblox's own families it is the one that matches, tried beside
-- Oswald, Titillium Web, Highway Gothic and Builder Sans). It was Montserrat
-- heavy italic with Oswald numerals (2026-11-11). Builder Sans stays the
-- body face. Roboto Condensed's heaviest weight is Bold.
local FAMILY = {
	display = "rbxasset://fonts/families/RobotoCondensed.json",
	body = "rbxasset://fonts/families/BuilderSans.json",
	number = "rbxasset://fonts/families/RobotoCondensed.json",
	-- Arabic: Roblox falls back to its own Arabic face for these code
	-- points whatever family is asked for; named so one line changes it
	-- once a face is picked on a device (the spec §10.2).
	arabic = "rbxasset://fonts/families/RobotoCondensed.json",
}
export type TextStyle = { font: Font, size: number }
local function style(family: string, weight: Enum.FontWeight, italic: boolean, size: number): TextStyle
	return { font = Font.new(family, weight, if italic then Enum.FontStyle.Italic else Enum.FontStyle.Normal), size = size }
end
-- Sizes are reference pixels (see `ref` below). The spec's floor is 16 px
-- at a 1080-high screen, which is 5.8 at the phone reference: nothing here
-- is under 10.
Theme.type = {
	-- A condensed face reads smaller than Montserrat did at the same size:
	-- these are about a sixth up on 2026-11-11's (30, 18, 16, 12).
	hero = style(FAMILY.display, Enum.FontWeight.Bold, true, 34), -- a screen's subject
	title = style(FAMILY.display, Enum.FontWeight.Bold, true, 21), -- a top bar's title, a card's name
	button = style(FAMILY.display, Enum.FontWeight.Bold, true, 19), -- the primary action
	label = style(FAMILY.display, Enum.FontWeight.Bold, true, 14), -- tabs, chips, small buttons
	body = style(FAMILY.body, Enum.FontWeight.Medium, false, 13),
	small = style(FAMILY.body, Enum.FontWeight.Bold, false, 11),
	number = style(FAMILY.number, Enum.FontWeight.Bold, true, 16), -- prices
	numberBig = style(FAMILY.number, Enum.FontWeight.Bold, true, 24), -- cash
	arabic = style(FAMILY.arabic, Enum.FontWeight.Bold, false, 14),
} :: { [string]: TextStyle }

-- A surface's finish. The owner, 2026-11-12, of every screen: "feel a little
-- more alive and unique. not so opaquely plain", the bar they liked best of
-- ten concepts being smoked glass with a gold hairline (top_G, and the
-- enhance round's LOOK: tools/concepts/make_enhance_jobs.py). Dark blocks
-- and panels were one flat colour edge to edge. Now (Make.sheen, Make.glass):
--   * a slanted dark block is smoked glass: solid for the first `solidTo`
--     of its height, then growing see-through to `sheer` at its foot, so
--     what is behind shows through its lower half (words stay readable:
--     they sit on the solid part and carry their own weight);
--   * a panel's fill falls to `foot` of its colour at its foot, and its
--     outline runs from sand gold at the top (`rim` see-through) to the
--     plain hairline.
-- Subtle on purpose: no glow, nothing that moves.
Theme.glass = {
	solidTo = 0.3,
	sheer = 0.38,
	foot = 0.78,
	rim = 0.35,
}

-- A raised button (Button's `raised`): the left menu's buttons (STORE, CARS,
-- TUNE: TilePaint's fade) on a menu's own actions. The owner's pick of
-- 2026-12-08, look B of four over the whole UI: the same orange to red fade,
-- the same dark lip under it and white words. `light` is the second action
-- beside it (CUSTOMIZE). `turn` is the fade's angle, `lift` how far the face
-- stands over its lip, reference pixels.
export type Raised = { top: Color3, foot: Color3, turn: number, lip: Color3, ink: Color3 }
Theme.raised = {
	primary = { top = hex("#FFA858"), foot = hex("#FF3D54"), turn = 70, lip = hex("#97243C"), ink = Color3.new(1, 1, 1) },
	light = { top = Color3.new(1, 1, 1), foot = hex("#F3E6D8"), turn = 90, lip = hex("#A8998C"), ink = hex("#1A1423") },
	-- The dark block raised as the store's BACK is (the garage dressed as the
	-- store, 2026-12-09: its BACK and REV).
	block = { top = hex("#20182B"), foot = hex("#20182B"), turn = 90, lip = hex("#0E0914"), ink = hex("#FFF4E8") },
	-- The way to the dealership on MY CARS, in the looks that give it a place
	-- of its own (UI/Screens/Cars, 2026-12-10; the owner: "i want the
	-- dealership option to be highlighted elsewhere also"): sand gold raised
	-- with dark words, and the dark block with its words in that gold.
	-- Since the owner's pick of `corner` that day DEALERSHIP is the orange
	-- (`primary`); `blockGold` is the star's block (`star = "action"`).
	gold = { top = hex("#F2CB84"), foot = hex("#DFA650"), turn = 90, lip = hex("#8C6328"), ink = hex("#1A1423") },
	blockGold = { top = hex("#20182B"), foot = hex("#20182B"), turn = 90, lip = hex("#0E0914"), ink = hex("#E8B86D") },
} :: { [string]: Raised }
Theme.raisedLift = 4

-- The packs' lettering, each pack in a metal of its own (the
-- owner, 2026-12-22, of one white face for all of it: "it is pretty good now
-- ... just needs better styling as looks kind of robotic"). `head` to `foot`
-- is the name's light, top to bottom. (Their buttons are the store's.)
export type Pack = { head: Color3, mid: Color3, foot: Color3 }
Theme.pack = {
	starter = {
		head = Color3.new(1, 1, 1), mid = hex("#FFF1E2"), foot = hex("#FFBE86"),
	},
	vip = {
		head = hex("#FFFBEF"), mid = hex("#F6D79B"), foot = hex("#C98A3A"),
	},
} :: { [string]: Pack }
-- What follows the word that matters in a thing's name (SILVER *paint*).
Theme.packTail = hex("#DCC7AE")

-- Spacing, radii and strokes, in reference pixels.
Theme.space = { xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32 }
Theme.radius = { sm = 6, md = 10, lg = 14, pill = 999 }
Theme.stroke = { hair = 1, picked = 2, rare = 1.5 } -- rare: a rim a light runs round
-- A finger's smallest target (the brief: at least 44 px).
Theme.minTarget = 44

-- The screens are drawn in reference pixels and scaled as one piece to the
-- real screen, so every size keeps its proportion on any device.
Theme.ref = {
	phone = Vector2.new(844, 390),
	pc = Vector2.new(1280, 720),
}
-- The scale for a screen of `size` pixels, and the room that leaves in
-- reference pixels. Clamped: a tiny window does not shrink text past
-- reading, a huge one does not blow it up.
function Theme.fit(touch: boolean, size: Vector2): (number, Vector2)
	local ref = if touch then Theme.ref.phone else Theme.ref.pc
	local s = math.clamp(math.min(size.X / ref.X, size.Y / ref.Y), 0.6, 1.5)
	return s, size / s
end

-- Motion (the spec §6: "No menu motion is linear", nothing over 0.4 s on a
-- repeated action). Each is a TweenInfo's three parts.
export type Move = { seconds: number, style: Enum.EasingStyle, dir: Enum.EasingDirection }
local function move(seconds: number, s: Enum.EasingStyle, d: Enum.EasingDirection): Move
	return { seconds = seconds, style = s, dir = d }
end
Theme.motion = {
	panel = move(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), -- a panel or a tab's content sliding
	pressDown = move(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	pressUp = move(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	pick = move(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), -- a card or tab becoming the picked one
	count = move(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), -- a number counting to its new value
	fade = move(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	pop = move(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), -- a card arriving (a reveal)
} :: { [string]: Move }
-- A button shrinks to this under a press, a card grows to this when picked.
Theme.pressScale = 0.94
Theme.pickScale = 1.06
-- How far a sliding piece travels, reference pixels.
Theme.slide = 28
-- "Can't afford" (the spec §6): the piece shakes this far, this many
-- times, over this long.
Theme.shake = { px = 7, cycles = 3, seconds = 0.3 }

-- Sounds (the spec §5.2's volumes and pitch variance). The ids are the
-- ones the garage has used since 2026-10-05, picked unheard: Roblox's own
-- UI set and Pro Sound Effects' on the Creator Store.
export type Sound = { id: string, volume: number, pitch: number }
Theme.sound = {
	tick = { id = "rbxassetid://15675032796", volume = 0.15, pitch = 0.05 }, -- a pointer coming onto a control
	tab = { id = "rbxassetid://15675032796", volume = 0.25, pitch = 0.03 },
	select = { id = "rbxassetid://15675059323", volume = 0.3, pitch = 0.05 },
	equip = { id = "rbxassetid://9117704306", volume = 0.45, pitch = 0.06 }, -- the wrench
	spray = { id = "rbxassetid://9113046623", volume = 0.4, pitch = 0.06 },
	switch = { id = "rbxassetid://9119717523", volume = 0.45, pitch = 0.06 },
	error = { id = "rbxassetid://15675075163", volume = 0.35, pitch = 0 },
	cash = { id = "rbxassetid://9113728049", volume = 0.5, pitch = 0 },
} :: { [string]: Sound }

return Theme
