--!strict
-- The car menu in the "Sunset hajwala" theme, built to the owner's pick of
-- 2026-11-12 (concept cars_polish_G, assets/generated/ui/screens/enhance:
-- "ok now implement this for the garage car menu ... use principles/ideas
-- from how you made the inital car select menu"; concept cars_C before it,
-- and layout B of their three mockups before that). From Theme, Chrome and
-- UI/Components only.
--
-- Built the welcome's way (UI/Screens/WelcomeCars), as layers:
--
--   scene   the concept's own desert road at sunset with everything taken
--           off it, across the whole screen, under the top bar and into a
--           notch's strips (Make.art.carsPlate*)
--   top     level with Roblox's own buttons: the title's block, ‹ CARS,
--           which is the way back, and the cash in the corner (Chrome), on
--           a shaded band with a gold hairline under it
--   hero    a slanted pane of smoked glass in the middle of the road. On it
--           the turntable (its own cut-out picture), and on that the car
--           picked, painted, standing on its own painted shadow (Menu/Cars
--           draws it into `stage`); the car's name, its drive, the star and
--           what it is to you (IN USE, OWNED, its price); CUSTOMIZE, a light
--           block, at the pane's near foot and the one big action (RESPAWN,
--           DRIVE THIS, BUY 45,000) at its far foot; the filters (ALL RWD
--           FWD AWD ★) over the action, running out past the pane's side
--   strip   every car on a slanted glass card in a row that scrolls
--           sideways (Components/CarCard)
--
-- Every size is a share measured off the concept (`K`), with a finger's
-- floor under the things that are tapped: the concept draws its filters and
-- actions smaller than a phone's thumb.
--
-- A layout in the sense of Garage/Looks/Types, fed by Menu and the CARS
-- page (Menu/Cars). Mirrored in a right-to-left language, but for the top,
-- which keeps to Roblox's buttons, and the slant, which leans one way.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Fade = require(UI:WaitForChild("Fade"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local CarCard = require(Components:WaitForChild("CarCard"))
local Panel = require(Components:WaitForChild("Panel"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Client = UI.Parent
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local CarsStage = require(script.Parent:WaitForChild("CarsStage"))

local Cars = {}

-- The key of the entry that is not a car: the + card at the end of MY CARS,
-- which opens the dealership (Menu/Cars).
Cars.PLUS = "+dealer"

-- The menu before this one (concept cars_C, UI/Screens/CarsStage) comes
-- back while this LocalPlayer attribute says "stage": an earlier look stays
-- switchable until the owner drops it. Read when the menu opens.
local LOOK_ATTRIBUTE = "CarsLook"

-- The looks the owner is choosing between, by the same attribute (the
-- owner, 2026-11-13, of the painted road: "this looks great, can you make a
-- couple layout variants of it now where the background is like not fully
-- that overlaid image but the game background"). The screen's LAYOUT chip
-- walks them in this order; unset is the first.
--
--   road   the concept's painted road across the whole screen (2026-11-12)
--   open   the same layout with the game behind it and no painting
--   side   the pane smaller, at the near side, the game open beside it and
--          the filters out on it, level with the actions
--   low    no pane or turntable: one glass bar over the cards with the car
--          standing on its near end, its name, the actions at its far end,
--          the filters over that; the top of the screen is the game's
--   ribbon `low` with the bar painted as a ribbon of sunset, the car larger
--          on it and each card washed with the same dusk. The owner's pick
--          (2026-11-20, of `open` and `low`: "i like these 2 the most ... try
--          to generate more variations but make them a bit more alive", then
--          of concept mycars_h_bar_panorama: "implement this one ... but
--          remove the the images for the smaller boxes. but something else"),
--          so it is the first and what an unset attribute draws.
--
-- Three more on the ribbon, second to fourth on the chip (the owner,
-- 2026-12-10: "i like layout 1/5 the most but im not sure the overall layout
-- is right. i want the users cars to be easily acecessable and the
-- functinoalituy to be the same but also - i want the dealership option to
-- be highlighted elsewhere also ... could you design some options"). Each is
-- the ribbon's bar, cards, filters and actions, placed again, with the way
-- to the dealership in a place of its own (`dealer`):
--
--   corner the ribbon as it is, and DEALERSHIP a dark raised block with gold
--          words in the far corner under the cash; the + card stays
--   lineup the dealership's own arrangement: the cards smaller on a panel
--          along the whole foot, the filters on its top edge at the near
--          side and DEALERSHIP, raised in gold, on that edge at the far
--          side in place of the + card; the bar on the filters
--   shelf  `lineup` with the cards in rows on the panel, so every car is on
--          the screen at once (two rows where one does not hold them; more
--          scroll down), and DEALERSHIP a tall card in a gold outline that
--          stays at the panel's far end
--
-- Of all these only `corner` is on the chip since 2026-12-10 (the owner's
-- pick, above `LOOKS`); the showroom tried between (two panels, its own
-- file) is deleted. The other looks' drawing is still in `build`, unreached,
-- until the owner settles on one of corner's variations.
--
-- A fourth, the layout as it is with the pane taken away, was tried and
-- dropped the same day: the painted car on its turntable hung in the air
-- over the player's own car, which the game's camera keeps in the middle
-- of the screen.
--
-- `dim` and `blur` are the world behind (Menu's dim, in the theme's ground,
-- and its BlurEffect): the painted road hides the world all but whole; the
-- others leave the game to be seen, a little dusk over it (at 0.5 and 8,
-- tried first, the sunset went grey mud). `paneMaxW`: the most of the
-- room's width the pane takes.
export type Look = {
	id: string,
	world: boolean, -- the game shows behind: no painted road
	docked: boolean, -- the pane stands at the near side, not the middle
	low: boolean, -- a bar over the cards in place of the pane
	ribbon: boolean, -- that bar painted as a sunset (RIBBON)
	paneMaxW: number,
	dim: number,
	blur: number,
	-- Where the way to the dealership stands: the + card last in the strip
	-- alone; that and a block in the far corner under the cash; a block on
	-- the rail's top edge; a card that stays at the rail's far end.
	-- Since the owner's pick of `corner`, three more: `stack`, over the
	-- filters at the bar's far end, a clear step above them; `mid`, at the
	-- room's far side halfway between the cash and the filters; `top`, in
	-- the middle of the room under the top row.
	dealer: "card" | "corner" | "edge" | "pin" | "mid" | "stack" | "top",
	rail: boolean, -- the cards on a panel along the foot, the filters on its edge
	rows: number, -- the most rows of cards in sight on that panel
	-- The bar, the filters and the cards drawn at this share of their size,
	-- as one piece in the middle of the foot (1: across the whole room, the
	-- cards running off the screen's sides).
	size: number,
}
-- The owner's pick of 2026-12-10, after the showroom's versions: "ok lets
-- just go with layout 6, narrow it down to that. but them make some
-- variations of 6 itself. try to see if you can make it a little less wide as
-- a whole, remove the "owned" word and try find different places for the
-- star. then highlight the dealership button make it a little bigger and
-- orange like the other select buttons". Layout 6 was `corner`; the others
-- (the showroom's four, ribbon, lineup, shelf, road, open, side, low) are off
-- the chip. Of its four variations (the star's place, and one smaller) the
-- owner took the third the same day: "option 3. now just move it a tiny bit
-- higher and put the back button top right under rolox logo - same as in
-- dealership page. then dealership button find some different places to put
-- it on that side. like aboce drive maybe or what. also add the same color
-- option wheel for that gradient button as in the store page currently". So
-- the star is the dark raised block before CUSTOMIZE, the size 0.88, and
-- these differ in where DEALERSHIP stands (`dealer`) alone; the first is
-- what an unset attribute draws.
local LOOKS: { Look } = {
	-- Third round of places, the same day: "find again better places to put
	-- the dealership button. option 3/4 but just higher could work maybe"
	-- (3/4 was `stack`, tight on the filters; over DRIVE, `above`, is gone).
	{ id = "cornerStack", world = true, docked = false, low = true, ribbon = true, paneMaxW = 1, dim = 0.82, blur = 4, dealer = "stack", rail = false, rows = 1, size = 0.88 },
	{ id = "cornerMid", world = true, docked = false, low = true, ribbon = true, paneMaxW = 1, dim = 0.82, blur = 4, dealer = "mid", rail = false, rows = 1, size = 0.88 },
	{ id = "corner", world = true, docked = false, low = true, ribbon = true, paneMaxW = 1, dim = 0.82, blur = 4, dealer = "corner", rail = false, rows = 1, size = 0.88 },
	{ id = "cornerTop", world = true, docked = false, low = true, ribbon = true, paneMaxW = 1, dim = 0.82, blur = 4, dealer = "top", rail = false, rows = 1, size = 0.88 },
}
-- How far the bar, the filters and the cards stand over the screen's foot,
-- reference pixels (the owner, 2026-12-10: "move it a tiny bit higher").
local RAISE = 10
-- DEALERSHIP in a place of its own. `step`: how far over the filters it
-- stands in `stack` (it stood a gap, 8, over them: "just higher"). The glow
-- round it (the owner, 2026-12-10: "increase the size of it a little and make
-- like a subtle glow around it"): Make.art.glow in the button's own colour,
-- this wide and tall for the button's, and this see-through.
local DEALER = { step = 22, glowW = 1.4, glowH = 2.6, glow = 0.55 }
-- The colours' chip, as the store's (its COLOR): from the room's far side
-- to its far end in the top row, and its size.
local COLOR = { right = 186, w = 136, h = 32, text = 16 }
-- The screen's name in the top row, as the dealership's (DealerLot).
local HEAD = { phone = 24, pc = 30 }
-- The low look's bar, as shares of its height but for the first three: its
-- height as a share of the room under the top row, and the least and most
-- that may be (a phone's must hold a finger's action; a PC's stays a bar).
local LOW = {
	bar = 0.19,
	barMin = 68,
	barMax = 104,
	car = 3.0, -- the car's width
	carIn = 0.1, -- from the bar's slanted near side to the car's room
	carFoot = 0.82, -- the line its lowest tyre stands on, down the bar
	nameY = 0.09,
	name = 0.42, -- the name's size
	nameRoom = 0.3, -- of the bar's width, at most
	chip = 0.33,
	actionH = 0.66,
	actionW = 2.2,
	actionIn = 0.12, -- from the bar's slanted far side to the action
	between = 8, -- pixels between the two actions' slanted sides
}
-- The ribbon look, where it differs from the low one (concept
-- mycars_h_bar_panorama). The painting (Make.art.carsRibbon) stands on the
-- bar's near end at the bar's height, cut to its slant, and fades into the
-- bar's own dark over the last `fade` of its length, so the actions stand on
-- plain dark and one picture serves a bar of any length.
local RIBBON = {
	car = 3.3, -- the car's width, of the bar's height (the concept's)
	fade = 0.22,
	-- The bar under the painting, all but solid: the actions' footing.
	pane = 0.03,
	paneFoot = 0.06,
	edge = 0, -- its outline, gold (a hairline under a pixel wide: solid, it is faint)
}
-- The rail looks (`lineup`, `shelf`): the cards on a panel along the foot.
--   card, card2  a card's height as a share of the room under the top row,
--                in one row and in rows (its least and most are the
--                metrics' `railMin` and `railMax`)
--   aspect       a card's width for its height (in rows the cards are then
--                widened until a whole number of them fills the panel)
--   gap, rowGap  between two cards' slanted sides, and between two rows
--   pad          inside the panel
--   tabGap       between the panel's top edge and the filters on it;
--                `tabIn` how far in from the panel's side they start
--   pin          the dealership's card at the panel's far end: its width
--                for a card's height, and the least that may be
-- The builder's numbers; not yet seen by the owner.
local RAIL = {
	card = 0.22,
	card2 = 0.205,
	aspect = 1.6,
	gap = 8,
	rowGap = 6,
	pad = 6,
	tabGap = 4,
	tabIn = 6,
	pin = 1.8,
	pinMin = 150,
}
-- The LAYOUT chip, in the far corner under the top row (the store's TODAY
-- wears the same chip while its two looks are compared): a finger's height.
local CHIP = { w = 64, h = 40, label = 10, word = 16 }

-- The look the attribute names, and its place in the order (the old stage
-- look, which this screen does not draw, counts as the first).
local function lookNow(): (Look, number)
	local id = Players.LocalPlayer:GetAttribute(LOOK_ATTRIBUTE)
	for i, l in LOOKS do
		if l.id == id then
			return l, i
		end
	end
	return LOOKS[1], 1
end
function Cars.look(): Look
	return (lookNow())
end

-- Measured off the concept (cars_polish_G, 1584 x 672: the room under its
-- top row 575 tall, its pane 918 x 337, a card 285 x 150), as shares, so a
-- phone and a PC keep its proportions.
local K = {
	-- Of the room under the top row:
	paneY = 31 / 575, -- the pane's top
	paneH = 337 / 575,
	stripY = 398 / 575, -- the cards' top
	stripH = 150 / 575,
	-- The pane's width for its height, and the most of the room's width it
	-- may take (a PC's room is taller for its width than the concept's: the
	-- pane keeps its shape and stands smaller in its slot).
	paneAspect = 918 / 337,
	paneMaxW = 0.7,
	-- A card's width for its height, its lean included, and the gap between
	-- two cards' slanted sides as a share of that width.
	cardAspect = 285 / 150,
	cardGap = 22 / 285,
	-- The concept shows five cards across. Where five nearly fit the room a
	-- card is narrowed until they do, down to this width for its height (a
	-- phone); where they are far from fitting (a PC's taller room) the cards
	-- keep their shape and the strip scrolls.
	cardsAcross = 5,
	cardAspectMin = 1.6,
	-- Of the pane's height:
	pad = 18 / 337, -- from the pane's slanted side to the words
	nameY = 8 / 337,
	name = 84 / 337, -- the name's size
	chipY = 80 / 337,
	chip = 32 / 337,
	car = 397 / 337, -- the car's width
	carFoot = 268 / 337, -- the line its lowest tyre stands on
	carX = -13 / 337, -- its middle, from the pane's
	-- The turntable: its width for the car's, and where its middle stands
	-- from the car's lowest tyre, as shares of the car's width (up, and
	-- along). The concept's disc is flatter and lower (seen from a bumper's
	-- height); the cars were painted from a door handle's, and on a disc
	-- that flat their far tyres hung off its back edge (seen 2026-11-12).
	-- This is the disc those tyres all stand on.
	table = 1.36,
	tableUp = 0.105,
	tableX = -0.01,
	filterY = 210 / 337,
	filterH = 45 / 337,
	filterW = 95 / 337,
	-- How far the filters' end stands past the pane's corner.
	filterOut = 229 / 337,
	actionY = 266 / 337,
	actionH = 56 / 337,
	actionW = 218 / 337,
	actionIn = 22 / 337, -- from the pane's slanted side to an action's
	-- Of the pane's width: the room the name has before the car's roof.
	nameRoom = 0.3,
	-- The turntable's width over its height as drawn (its painting's is
	-- 3.3: a touch flatter, as the cars' ground is seen).
	tableFlat = 3.6,
	-- The scene (Make.art.carsPlate*): where across the picture the road's
	-- middle is, which stands under the pane's.
	roadX = 792 / 1584,
}
-- The pane and what lies on the scene. Each is how see-through (0 solid).
local GLASS = {
	pane = 0.14, -- the pane, at its top
	paneFoot = 0.34, -- and at its foot, where the road shows under the car
	edge = 0.72, -- its outline, a pale hairline
	-- Over the game the pane is nearer solid: through it as it is over the
	-- painted road, the player's own car behind showed in the picked car's.
	worldPane = 0.06,
	worldPaneFoot = 0.12,
	rim = 0.15, -- the gold hairline along its top, and under the top row
	top = { 0.5, 0.72 }, -- the band behind the top row: its top, its foot
	foot = 0.4, -- the shade under the cards, at the screen's foot
	tableShade = 0.45, -- the turntable's shadow on the road
}
-- The scene coming up with the menu, and going with it.
local SCENE_FADE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- How far the screen is taken to run past the menu's room on each side
-- before it has been measured (the first frames of a session), real pixels:
-- more than any phone's notch.
local UNMEASURED = { side = 90, foot = 50 }

type Metrics = {
	margin: number,
	top: number, -- above the pane's slot, under Roblox's row
	gap: number,
	cardMin: number,
	cardMax: number,
	-- The smallest an action, a filter and the star may be: a finger's
	-- target on a phone (the concept's filters are 26 px there; the top
	-- row's own tabs, which the owner settled at 40 on 2026-10-14, are the
	-- floor).
	actionMin: number,
	actionMinW: number,
	filterMin: number,
	filterMinW: number,
	starMin: number,
	-- The rail looks' cards, least and most tall; DEALERSHIP's block, wide
	-- (it is as tall as a filter).
	railMin: number,
	railMax: number,
	dealerW: number,
	-- The corner's DEALERSHIP, tall (its lift included): a little over a
	-- filter (the owner, 2026-12-10: "make it a little bigger").
	dealerH: number,
}
local PHONE: Metrics = {
	margin = 12,
	top = 6,
	gap = 8,
	cardMin = 84,
	cardMax = 136,
	actionMin = 46,
	actionMinW = 150,
	filterMin = 40,
	filterMinW = 58,
	starMin = 40,
	railMin = 76,
	railMax = 110,
	dealerW = 216,
	dealerH = 50,
}
local PC: Metrics = {
	margin = 28,
	top = 8,
	gap = 12,
	cardMin = 120,
	cardMax = 190,
	actionMin = 52,
	actionMinW = 190,
	filterMin = 36,
	filterMinW = 70,
	starMin = 32,
	railMin = 104,
	railMax = 160,
	dealerW = 248,
	dealerH = 48,
}
-- Round a card in the strip: room for its outline.
local CARD_INSET = 3

-- The whole screen. The menu's gui stops at the safe area and under the top
-- bar; a gui with no insets, empty, is what tells how far the screen runs
-- past it (the welcome measures against its own the same way).
local probe: ScreenGui? = nil
task.spawn(function()
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaScreenProbe"
	g.ResetOnSpawn = false
	g.ScreenInsets = Enum.ScreenInsets.None
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	probe = g
end)

-- How far the screen runs past `gui`'s room (`size`, from its top left) on
-- the left, the top, the right and the foot, real pixels.
local function beyond(gui: ScreenGui, size: Vector2): (number, number, number, number)
	local p = probe
	if p and p.AbsoluteSize.X > 1 then
		local at = gui.AbsolutePosition - p.AbsolutePosition
		local full = p.AbsoluteSize
		return math.max(at.X, 0), math.max(at.Y, 0), math.max(full.X - at.X - size.X, 0), math.max(full.Y - at.Y - size.Y, 0)
	end
	local top = if gui.IgnoreGuiInset then 0 else GuiService:GetGuiInset().Y
	return UNMEASURED.side, top, UNMEASURED.side, UNMEASURED.foot
end

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local look, lookAt = lookNow()
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	-- Everything but the scene: it goes out as one (outro).
	local ui = Make.frame(root, "UI")
	ui.Size = UDim2.fromScale(1, 1)
	ui.ZIndex = 2
	-- The bar, the filters and the cards: laid out for the whole room and
	-- drawn at the look's size, standing on the middle of the foot.
	local zoom = look.size
	local confined = zoom < 1
	local body = Make.frame(ui, "Body")
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromOffset(math.floor(room.X / 2), room.Y - RAISE)
	body.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(body).Scale = zoom

	----------------------------------------------------------------
	-- The top: the title and the cash, level with Roblox's buttons.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local bodyY = m.top
	local rowX = ctx.rowX
	local onRow = false
	local middle = m.top + math.floor(rowH / 2)
	local titleX = m.margin
	local up = Chrome.rowMiddle(gui, s)
	if up and rowX then
		-- Beside Roblox's buttons, which keep to the left in every language.
		onRow = true
		middle = up
		titleX = math.max(rowX / s, 0)
	else
		-- No top bar over this gui: a row of the screen's own.
		bodyY = m.top + rowH + m.gap
	end
	-- The screen's name in the top row and BACK under Roblox's button, as
	-- the dealership has them (the owner, 2026-12-10). On the left in every
	-- language, as Roblox's buttons are.
	local titleKey = (if ctx.titleKey then ctx.titleKey() else nil) or "cars.title"
	local head = Make.text(ui, "Head", Loc.t(titleKey), Theme.type.title, Theme.color.text)
	head.TextSize = if touch then HEAD.phone else HEAD.pc
	head.TextStrokeTransparency = 0.6
	head.TextTruncate = Enum.TextTruncate.None
	head.AutomaticSize = Enum.AutomaticSize.X
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.Position = UDim2.fromOffset(titleX, middle)
	head.Size = UDim2.fromOffset(0, rowH)
	local back = Chrome.back(ui, titleKey, touch, false, room, nil, function()
		if ctx.busy() then
			return
		end
		-- Up a level inside the page, or out of the menu.
		if ctx.back and ctx.back() then
			return
		end
		ctx.act.leave()
	end)
	back.AnchorPoint = Vector2.new(0, 0)
	back.Position = UDim2.fromOffset(m.margin, bodyY + 4)
	local cash = Chrome.cash(ui, touch, rtl and not onRow, room.X, middle)

	----------------------------------------------------------------
	-- The scene: the road, across the whole screen.
	----------------------------------------------------------------
	local leftPx, topPx, rightPx, footPx = beyond(gui, ctx.screen)
	local leftIn, topIn, rightIn, footIn = leftPx / s, topPx / s, rightPx / s, footPx / s
	local fullW, fullH = room.X + leftIn + rightIn, room.Y + topIn + footIn
	local scene = Make.frame(root, "Scene")
	scene.Size = UDim2.fromScale(1, 1)
	scene.ZIndex = 1
	-- The scene's pictures and shades, each with how see-through it rests
	-- (sceneTo fades them in and out).
	local sceneParts: { { o: GuiObject, prop: string, rest: number } } = {}
	local function fades(o: GuiObject, prop: string)
		table.insert(sceneParts, { o = o, prop = prop, rest = 0 })
	end
	if not look.world then
		local art = Make.art.carsPlateSize
		local k = math.max(fullW / art.X, fullH / art.Y)
		local plateW, plateH = art.X * k, art.Y * k
		-- The road's middle under the pane's; the picture's top at the
		-- screen's (a screen wider than the picture shows its middle band).
		local plateX = math.floor(math.clamp(room.X / 2 - K.roadX * plateW, room.X + rightIn - plateW, -leftIn))
		local plateY = math.floor(-topIn - (plateH - fullH) * 0.4)
		local halfW = math.ceil(plateW / 2)
		local plate = Make.frame(scene, "Road")
		plate.Position = UDim2.fromOffset(plateX, plateY)
		plate.Size = UDim2.fromOffset(halfW * 2, math.ceil(plateH))
		local plateLeft = Make.image(plate, "Left", Make.art.carsPlateLeft)
		plateLeft.Size = UDim2.fromOffset(halfW, math.ceil(plateH))
		local plateRight = Make.image(plate, "Right", Make.art.carsPlateRight)
		-- A pixel under the first, so no line shows between them.
		plateRight.Position = UDim2.fromOffset(halfW - 1, 0)
		plateRight.Size = UDim2.fromOffset(halfW, math.ceil(plateH))
		fades(plateLeft, "ImageTransparency")
		fades(plateRight, "ImageTransparency")
	end

	-- The band behind the top row, and the gold hairline under it.
	local lineY = if onRow then math.max(bodyY - 5, 0) else bodyY - math.floor(m.gap / 2)
	local band = Make.frame(scene, "TopBand", Theme.color.ground, 0)
	band.Position = UDim2.fromOffset(math.floor(-leftIn) - 2, math.floor(-topIn) - 2)
	band.Size = UDim2.fromOffset(math.ceil(fullW) + 4, math.ceil(topIn) + 2 + lineY)
	local bandFall = Instance.new("UIGradient")
	bandFall.Rotation = 90
	-- To nothing over the ribbon, which has no line to end it on.
	bandFall.Transparency = NumberSequence.new(GLASS.top[1], if look.ribbon then 1 else GLASS.top[2])
	bandFall.Parent = band
	local line = Make.frame(scene, "TopLine", Theme.color.gold, 0)
	line.Position = UDim2.fromOffset(math.floor(-leftIn), lineY)
	line.Size = UDim2.fromOffset(math.ceil(fullW), 1)
	local lineFade = Instance.new("UIGradient")
	lineFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, GLASS.rim),
		NumberSequenceKeypoint.new(0.8, GLASS.rim),
		NumberSequenceKeypoint.new(1, 1),
	})
	lineFade.Parent = line
	-- Not over the ribbon (the owner's pick B of 2026-12-08 has none).
	line.Visible = not look.ribbon
	fades(band, "BackgroundTransparency")
	fades(line, "BackgroundTransparency")

	----------------------------------------------------------------
	-- The measures: the pane's slot and the strip, under the top row.
	----------------------------------------------------------------
	local bodyH = room.Y - bodyY
	local cardH = math.clamp(math.floor(bodyH * K.stripH), m.cardMin, m.cardMax)
	local cardLean = Make.lean(cardH)
	local cardW = math.floor(cardH * K.cardAspect)
	do
		local n = K.cardsAcross
		local fit = math.floor((room.X - 2 * m.margin + (n - 1) * cardLean) / (n + (n - 1) * K.cardGap))
		if fit < cardW and fit >= cardH * K.cardAspectMin then
			cardW = fit
		end
	end
	local stripH = cardH + 2 * CARD_INSET
	local stripY = math.min(bodyY + math.floor(bodyH * K.stripY), room.Y - stripH - 2) - CARD_INSET
	local slotY = bodyY + math.floor(bodyH * K.paneY)
	local slotH = math.min(math.floor(bodyH * K.paneH), stripY - m.gap - slotY)
	local paneW = math.floor(math.min(slotH * K.paneAspect, room.X * look.paneMaxW))
	local paneH = math.floor(paneW / K.paneAspect)
	-- In the middle of the road; docked, at the near side (the far one in a
	-- right-to-left language), the game open beside it.
	local paneX = if not look.docked then math.floor((room.X - paneW) / 2)
		elseif rtl then room.X - m.margin - paneW
		else m.margin
	local paneY = slotY + math.floor((slotH - paneH) / 2)
	if look.low then
		-- The bar: across the room, on the cards.
		paneH = math.clamp(math.floor(bodyH * LOW.bar), LOW.barMin, LOW.barMax)
		paneW = room.X - 2 * m.margin
		paneX = m.margin
		paneY = stripY - m.gap - paneH
	end
	-- The rail looks: the cards on a panel along the foot, the filters on
	-- its top edge, the bar on them. `dealerOn`: the page has cars for sale
	-- (its + entry), so the dealership has a place.
	local dealerOn = false
	local carCount = 0
	for _, e in ctx.entries() do
		if e.key == Cars.PLUS then
			dealerOn = true
		else
			carCount += 1
		end
	end
	local plusCard = look.dealer ~= "edge" and look.dealer ~= "pin"
	local railTop, railH = 0, 0
	local rows, cols, rowShift = 1, 0, 0
	local pinW = 0
	local stripX, stripW = math.floor(-leftIn), math.ceil(fullW)
	if confined then
		-- Drawn smaller, the cards keep to the body: they leave at its sides.
		stripX, stripW = 0, room.X
	end
	if look.rail then
		local inRows = look.rows > 1
		cardH = math.clamp(math.floor(bodyH * (if inRows then RAIL.card2 else RAIL.card)), m.railMin, m.railMax)
		cardLean = Make.lean(cardH)
		cardW = math.floor(cardH * RAIL.aspect)
		stripW = room.X - 2 * m.margin - 2 * RAIL.pad
		stripX = m.margin + RAIL.pad
		if look.dealer == "pin" and dealerOn then
			pinW = math.max(math.floor(cardH * RAIL.pin), RAIL.pinMin)
			stripW -= pinW + RAIL.gap
			if rtl then
				stripX += pinW + RAIL.gap
			end
		end
		if inRows then
			-- As many across as fit at the least width, then widened to fill.
			-- With one row's worth of cars or fewer, one row.
			local shift = Make.lean(cardH + RAIL.rowGap)
			local span = stripW - 2 * CARD_INSET - shift
			cols = math.max(math.floor((span - cardW) / (cardW - cardLean + RAIL.gap)) + 1, 1)
			cardW = math.floor((span + (cols - 1) * (cardLean - RAIL.gap)) / cols)
			if carCount + (if dealerOn and plusCard then 1 else 0) > cols then
				rows = math.min(look.rows, 2)
				rowShift = shift
			end
		end
		stripH = rows * cardH + (rows - 1) * RAIL.rowGap + 2 * CARD_INSET
		railH = stripH + 2 * RAIL.pad
		railTop = room.Y - m.margin - railH
		stripY = railTop + RAIL.pad
		paneY = railTop - RAIL.tabGap - m.filterMin - m.gap - paneH
	end
	local lean = Make.lean(paneH)
	local function px(share: number): number
		return math.floor(paneH * share + 0.5)
	end

	-- The shade under the cards, to the screen's foot.
	local shadeY = room.Y - RAISE - math.floor((room.Y - stripY + cardH * 0.5) * zoom)
	local shade = Make.frame(scene, "FootShade", Theme.color.ground, 0)
	shade.Position = UDim2.fromOffset(math.floor(-leftIn) - 2, shadeY)
	shade.Size = UDim2.fromOffset(math.ceil(fullW) + 4, math.ceil(room.Y + footIn - shadeY) + 2)
	local shadeFall = Instance.new("UIGradient")
	shadeFall.Rotation = 90
	shadeFall.Transparency = NumberSequence.new(1, GLASS.foot)
	shadeFall.Parent = shade
	fades(shade, "BackgroundTransparency")

	----------------------------------------------------------------
	-- The hero: the pane, the turntable, the car, and what is said.
	----------------------------------------------------------------
	-- The pane's box; nothing is clipped to it (the filters run out past
	-- its side).
	local hero = Make.frame(body, "Hero")
	hero.Position = UDim2.fromOffset(paneX, paneY)
	hero.Size = UDim2.fromOffset(paneW, paneH)
	-- The bar's painting: where a language reads right to left the car is at
	-- the bar's other end, which the picture is not cut for, so the bar stays
	-- glass there.
	local painted = look.ribbon and not rtl
	local glassTop = if painted then RIBBON.pane elseif look.world then GLASS.worldPane else GLASS.pane
	local glassFoot = if painted then RIBBON.paneFoot elseif look.world then GLASS.worldPaneFoot else GLASS.paneFoot
	local pane = Make.card(hero, "Pane", paneH, Theme.color.panelHi, glassTop)
	pane.Size = UDim2.fromScale(1, 1)
	Make.solid(pane)
	local paneFall = Instance.new("UIGradient")
	paneFall.Rotation = 90
	paneFall.Transparency = NumberSequence.new(0, (glassFoot - glassTop) / (1 - glassTop))
	paneFall.Parent = pane
	if painted then
		local art = Make.art.carsRibbonSize
		local whole = paneH * art.X / art.Y
		-- No further than the bar's far side at its foot: a short bar (a narrow
		-- phone) shows the painting's near part, uncut.
		local shownW = math.min(math.floor(whole), paneW - lean)
		local ribbon = Make.image(hero, "Ribbon", Make.art.carsRibbon)
		ribbon.Size = UDim2.fromOffset(shownW, paneH)
		ribbon.ImageRectSize = Vector2.new(math.floor(art.X * shownW / whole), art.Y)
		local ribbonFade = Instance.new("UIGradient")
		ribbonFade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1 - RIBBON.fade, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		ribbonFade.Parent = ribbon
	end
	local paneEdge = Make.card(hero, "Edge", paneH, if painted then Theme.color.gold else Theme.color.text, if painted then RIBBON.edge else GLASS.edge, true)
	paneEdge.Size = UDim2.fromScale(1, 1)
	-- The gold hairline along the pane's top, fading toward its corners.
	local rim = Make.frame(hero, "Rim", Theme.color.gold, 0)
	rim.Position = UDim2.fromOffset(lean + 6, 0)
	rim.Size = UDim2.fromOffset(paneW - lean - 12, 1)
	local rimFade = Instance.new("UIGradient")
	rimFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, GLASS.rim),
		NumberSequenceKeypoint.new(0.7, GLASS.rim),
		NumberSequenceKeypoint.new(1, 1),
	})
	rimFade.Parent = rim

	-- Where a piece stands across the pane: `w` wide, `gap` in from the
	-- pane's slanted side over the heights it spans (`y` to `y + h`), on the
	-- near side (the left; the right in a right-to-left language) or the
	-- far one. The left side stands farthest in at a piece's top, the right
	-- one at its foot; a slanted piece leans with the side, so its box
	-- starts where the side is at its other end.
	local function beside(near: boolean, y: number, h: number, w: number, gap: number, slanted: boolean): number
		if near ~= rtl then
			local edge = lean * (1 - (if slanted then y + h else y) / paneH)
			return math.floor(edge + gap)
		end
		local edge = lean * ((if slanted then y else y + h) / paneH)
		return math.floor(paneW - edge - gap - w)
	end

	-- The turntable on the road, its shadow under it, and the car's room on
	-- it: as wide as a car stands, its foot the line the lowest tyre is on.
	local midX = math.floor(paneW / 2)
	local carW = px(K.car)
	local carFoot = px(K.carFoot)
	local carX = midX + px(K.carX)
	if look.low then
		-- On the bar's near end, its roof over the bar's top.
		carW = math.floor(paneH * (if look.ribbon then RIBBON.car else LOW.car))
		carFoot = math.floor(paneH * LOW.carFoot)
		local carLeft = lean + math.floor(paneH * LOW.carIn)
		carX = (if rtl then paneW - carLeft - carW else carLeft) + math.floor(carW / 2)
	end
	local tableW = math.floor(carW * K.table)
	local tableH = math.floor(tableW / K.tableFlat)
	local tableX, tableY = carX + math.floor(carW * K.tableX), carFoot - math.floor(carW * K.tableUp)
	local tableShade = Make.image(hero, "TableShade", Make.art.spot, Color3.new(0, 0, 0), GLASS.tableShade)
	tableShade.AnchorPoint = Vector2.new(0.5, 0.5)
	tableShade.Position = UDim2.fromOffset(tableX + math.floor(tableW * 0.03), tableY + math.floor(tableH * 0.3))
	tableShade.Size = UDim2.fromOffset(math.floor(tableW * 1.2), math.floor(tableH * 1.1))
	tableShade.ZIndex = 2
	tableShade.Visible = not look.low
	local turntable = Make.image(hero, "Turntable", Make.art.carsTurntable)
	turntable.AnchorPoint = Vector2.new(0.5, 0.5)
	turntable.Position = UDim2.fromOffset(tableX, tableY)
	turntable.Size = UDim2.fromOffset(tableW, tableH)
	turntable.ZIndex = 2
	turntable.Visible = not look.low
	local stage = Make.frame(hero, "Stage")
	stage.AnchorPoint = Vector2.new(0.5, 1)
	stage.Position = UDim2.fromOffset(carX, carFoot)
	stage.Size = UDim2.fromOffset(carW, carFoot - 4)
	stage.ZIndex = 3

	-- The two actions' measures come first: on the bar the name's room ends
	-- where they begin.
	local actionH = math.clamp(px(K.actionH), m.actionMin, 76)
	local actionW = math.clamp(px(K.actionW), m.actionMinW, 290)
	local actionY = math.min(px(K.actionY), paneH - math.max(6, px(0.03)) - actionH)
	local actionIn = px(K.actionIn)
	local actionX = beside(false, actionY, actionH, actionW, actionIn, true)
	local customX = beside(true, actionY, actionH, actionW, actionIn, true)
	if look.low then
		-- Both at the bar's far end, CUSTOMIZE on the action's near side.
		actionH = math.max(m.actionMin, math.floor(paneH * LOW.actionH))
		actionW = math.clamp(math.floor(paneH * LOW.actionW), m.actionMinW, 240)
		-- Raised, a button stands its lift over its box.
		actionY = math.floor((paneH - actionH + Theme.raisedLift) / 2)
		actionX = beside(false, actionY, actionH, actionW, math.floor(paneH * LOW.actionIn), true)
		local step = actionW - Make.lean(actionH) + LOW.between
		customX = if rtl then actionX + step else actionX - step
	end
	-- The star as a block of its own before CUSTOMIZE (`star = "action"`):
	-- as tall as the actions, about square. `actionsNear` is where the
	-- actions' row begins (ends, right to left): the name's room stops there.
	local starBlockW = actionH + Make.lean(actionH)
	local starBlockX = customX
	if look.low then
		local step = starBlockW - Make.lean(actionH) + LOW.between
		starBlockX = if rtl then customX + actionW - Make.lean(actionH) + LOW.between else customX - step
	end
	local actionsNear = if look.low then (if rtl then starBlockX + starBlockW else starBlockX)
		else (if rtl then customX + actionW else customX)

	local pad = px(K.pad)
	local nameS = math.clamp(px(K.name), 28, 66)
	local nameY = px(K.nameY)
	local nameW = math.floor(paneW * K.nameRoom)
	local nameX = beside(true, nameY, nameS, nameW, pad, false)
	if look.low then
		-- Beside the car, as far as CUSTOMIZE.
		nameS = math.clamp(math.floor(paneH * LOW.name), 26, 46)
		nameY = math.floor(paneH * LOW.nameY)
		local carEnd = math.floor(carW / 2) + 6
		if rtl then
			local farEnd = actionsNear + 10
			nameW = math.max(math.min(math.floor(paneW * LOW.nameRoom), carX - carEnd - farEnd), 60)
			nameX = carX - carEnd - nameW
		else
			nameW = math.max(math.min(math.floor(paneW * LOW.nameRoom), actionsNear - 10 - carX - carEnd), 60)
			nameX = carX + carEnd
		end
	end
	local name = Make.text(hero, "Name", "", Theme.type.hero)
	name.Position = UDim2.fromOffset(nameX, nameY)
	name.Size = UDim2.fromOffset(nameW, nameS)
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	name.ZIndex = 4
	-- A long name (Krown Vik Fleet) shrinks to its room, clear of the roof.
	name.TextScaled = true
	local nameCap = Instance.new("UITextSizeConstraint")
	nameCap.MaxTextSize = nameS
	nameCap.MinTextSize = 16
	nameCap.Parent = name

	-- A chip: a slanted block as wide as what it says.
	local chipH = if look.low then math.clamp(math.floor(paneH * LOW.chip), 24, 34) else math.clamp(px(K.chip), 24, 38)
	local chipLean = Make.lean(chipH)
	local function chip(parent: Instance, chipName: string): (Frame, ImageLabel, TextLabel, ImageLabel)
		local c = Make.frame(parent, chipName)
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, chipH)
		local back = Make.slant(c, "Back", chipH, Theme.color.block, 0, true)
		back.Size = UDim2.fromScale(1, 1)
		local row = Make.frame(c, "Row")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, chipH)
		Make.pad(row, 0, chipLean + 7, 0, chipLean + 5)
		Make.list(row, false, 5)
		local coin = Make.image(row, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(math.floor(chipH * 0.62), math.floor(chipH * 0.62))
		coin.Visible = false
		local text = Make.text(row, "Text", "", Theme.type.label)
		text.LayoutOrder = 2
		text.TextSize = math.floor(chipH * 0.62)
		text.AutomaticSize = Enum.AutomaticSize.X
		text.Size = UDim2.fromOffset(0, chipH)
		text.TextTruncate = Enum.TextTruncate.None
		return c, back, text, coin
	end
	local chipY = math.max(px(K.chipY), nameY + nameS + 2)
	local chipsW = math.floor(paneW * 0.42)
	local chipsX = beside(true, chipY, chipH, chipsW, pad - 4, true)
	if look.low then
		-- Under the name, from the same side.
		chipY = nameY + nameS + 2
		chipsW = nameW
		chipsX = nameX
	end
	local chips = Make.frame(hero, "Chips")
	chips.Position = UDim2.fromOffset(chipsX, chipY)
	chips.Size = UDim2.fromOffset(chipsW, chipH)
	chips.ZIndex = 4
	Make.list(chips, false, 1, rtl)
	local drive, _, driveText = chip(chips, "Drive")
	drive.LayoutOrder = if rtl then 3 else 1
	-- The star: a dark raised block before CUSTOMIZE, its star in gold,
	-- empty and then filled (the owner's pick of three places, 2026-12-10).
	local starButton = Button.new(hero, {
		text = "☆",
		kind = "light",
		width = starBlockW,
		height = actionH,
		style = { font = Theme.type.title.font, size = math.floor(actionH * 0.56) },
		round = true,
		raised = true,
		tone = Theme.raised.blockGold,
		onActivated = function()
			local f = ctx.act.star
			if f and not ctx.busy() then
				f()
			end
		end,
	})
	starButton.root.Name = "Star"
	starButton.root.ZIndex = 5
	starButton.root.Position = UDim2.fromOffset(starBlockX, actionY)
	local state, stateBack, stateText, stateCoin = chip(chips, "State")
	state.LayoutOrder = if rtl then 1 else 3

	-- The one action at the pane's far foot, CUSTOMIZE at its near foot, the
	-- filters over the action.
	local actionStyle: Theme.TextStyle = { font = Theme.type.button.font, size = math.floor(actionH * 0.44) }
	local custom: Button.Button? = nil
	local go = ctx.act.customize
	if go then
		local b = Button.new(hero, {
			text = Loc.t("cars.customize"),
			kind = "light",
			width = actionW,
			height = actionH,
			style = actionStyle,
			round = true,
			raised = true,
			onActivated = function()
				if not ctx.busy() then
					go()
				end
			end,
		})
		b.root.Name = "Customize"
		b.root.ZIndex = 5
		b.root.Position = UDim2.fromOffset(customX, actionY)
		custom = b
	end
	local action = Button.new(hero, {
		text = "",
		kind = "primary",
		width = actionW,
		height = actionH,
		style = actionStyle,
		sound = "",
		round = true,
		raised = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.ZIndex = 5
	action.root.Position = UDim2.fromOffset(actionX, actionY)

	local filterH = math.clamp(px(K.filterH), m.filterMin, 52)
	local filterW = math.clamp(px(K.filterW), m.filterMinW, 110)
	local filterNest = Make.lean(filterH) - 3
	local filterY = math.min(px(K.filterY), actionY - 6 - filterH)
	if look.low then
		-- Over the bar.
		filterY = -m.gap - filterH
	elseif look.docked then
		-- Out on the game, level with the actions.
		filterY = actionY + math.floor((actionH - filterH) / 2)
	end
	local filters = TabBar.new(hero, {
		vertical = false,
		slant = true,
		round = true,
		width = filterW,
		height = filterH,
		gap = -filterNest,
		style = { font = Theme.type.label.font, size = math.floor(filterH * 0.46) },
		rtl = rtl,
		onPick = function(id: string)
			if not ctx.busy() then
				ctx.act.view(id)
			end
		end,
	})
	filters.root.Name = "Filters"
	filters.root.ZIndex = 5
	local filterTabs: { TabBar.Tab } = {}
	for _, d in ctx.views() do
		table.insert(filterTabs, { id = d.id, label = if d.star then "★" else Loc.t("cars.filter." .. d.id, nil, d.label) })
	end
	filters.set(filterTabs)
	local filtersW = filters.root.Size.X.Offset
	-- Their end past the pane's corner, as far as the room goes; at the
	-- room's far margin where the pane is docked or a bar.
	local out = if look.low or look.docked then room.X else px(K.filterOut)
	local filtersX = if rtl then math.max(-out, m.margin - paneX)
		else math.min(paneW + out, room.X - m.margin - paneX) - filtersW
	if look.rail then
		-- On the panel's top edge, from its near side.
		filterY = railTop - RAIL.tabGap - filterH - paneY
		filtersX = (if rtl then room.X - m.margin - RAIL.tabIn - filtersW else m.margin + RAIL.tabIn) - paneX
	end
	filters.root.Position = UDim2.fromOffset(filtersX, filterY)

	----------------------------------------------------------------
	-- The way to the dealership, where the look gives it a place of its
	-- own: the + entry's tap, from a block in the far corner under the cash
	-- (`corner`) or on the rail's top edge (`edge`). The card that stays at
	-- the rail's end (`pin`) is made with the rail, below.
	----------------------------------------------------------------
	local function toDealer()
		if ctx.busy() then
			return
		end
		for _, e in ctx.entries() do
			if e.key == Cars.PLUS then
				ctx.act.entry(e)
				return
			end
		end
	end
	local dealerButton: Button.Button? = nil
	local dealerGlow: ImageLabel? = nil
	local cornerTaken = 0
	if look.dealer ~= "card" and look.dealer ~= "pin" then
		local place = look.dealer
		local own = place ~= "edge"
		-- Raised, the face stands its lift over the button's box. On the
		-- rail's edge the two together are as tall as a filter; in a place
		-- of its own it is the theme's orange in the store's colour, as the
		-- action is, and a little taller (the owner, 2026-12-10: "highlight
		-- the dealership button make it a little bigger and orange like the
		-- other select buttons").
		-- On the bar (`stack`) it is drawn at the bar's size, so it
		-- is made that much larger: the same on the screen in every place.
		local onBar = place == "stack"
		local grow = if onBar then 1 / zoom else 1
		local whole = math.floor((if own then m.dealerH else m.filterMin) * grow)
		local h = whole - Theme.raisedLift
		local dealerW = math.floor(m.dealerW * grow)
		local b = Button.new(if onBar then hero else ui, {
			text = "+  " .. Loc.t("cars.dealer", nil, "DEALERSHIP"),
			kind = if own then "primary" else "light",
			fade = own,
			width = dealerW,
			height = h,
			style = { font = Theme.type.button.font, size = math.floor(h * 0.42) },
			round = true,
			raised = true,
			tone = if own then nil else Theme.raised.gold,
			onActivated = toDealer,
		})
		b.root.Name = "Dealer"
		b.root.ZIndex = 5
		local x, top
		if place == "edge" then
			local side = m.margin + RAIL.tabIn
			x = if rtl then side else room.X - side - dealerW
			top = railTop - RAIL.tabGap - m.filterMin
		elseif place == "stack" then
			-- On the filters, its far end the bar's.
			x = if rtl then 0 else paneW - dealerW
			top = filterY - math.floor(DEALER.step * grow) - whole
		elseif place == "top" then
			-- The middle of the room, under the top row.
			x = math.floor((room.X - dealerW) / 2)
			top = bodyY + m.gap
		else
			-- At the room's far side (the right in every language: BACK has
			-- the left): under the cash, or halfway from there to the
			-- filters' top as the body draws it.
			x = room.X - m.margin - dealerW
			top = bodyY + m.gap
			if place == "mid" then
				local bodyTop = room.Y - RAISE - (room.Y - paneY - filterY) * zoom
				top = math.floor((bodyY + bodyTop - whole) / 2)
			end
		end
		b.root.Position = UDim2.fromOffset(x, top + Theme.raisedLift)
		b.root.Visible = dealerOn
		dealerButton = b
		if own then
			-- The glow: behind the button, in the colour it wears.
			local glow = Make.image(b.root.Parent :: Instance, "DealerGlow", Make.art.glow, Fade.now().top, DEALER.glow)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			glow.Position = UDim2.fromOffset(x + math.floor(dealerW / 2), top + math.floor(whole / 2))
			glow.Size = UDim2.fromOffset(math.floor(dealerW * DEALER.glowW), math.floor(whole * DEALER.glowH))
			glow.ZIndex = 4
			glow.Visible = dealerOn
			local wire = Fade.changed(function()
				glow.ImageColor3 = Fade.now().top
			end)
			glow.Destroying:Once(function()
				wire:Disconnect()
			end)
			dealerGlow = glow
		end
		if place == "corner" then
			cornerTaken = dealerW + m.gap
		end
	end

	----------------------------------------------------------------
	-- LAYOUT: to the next look, while the owner chooses between them. It
	-- only says which; the CARS page hears the attribute and builds the
	-- screen again (Menu/Cars).
	----------------------------------------------------------------
	local swap = Instance.new("TextButton")
	swap.Name = "Layout"
	swap.AutoButtonColor = false
	swap.BackgroundColor3 = Theme.color.block
	swap.BackgroundTransparency = Theme.alpha.block
	swap.BorderSizePixel = 0
	swap.Text = ""
	-- Beside DEALERSHIP where that has the corner.
	swap.Position = UDim2.fromOffset(room.X - m.margin - CHIP.w - cornerTaken, bodyY + m.gap)
	swap.Size = UDim2.fromOffset(CHIP.w, CHIP.h)
	Make.corner(swap, Theme.radius.sm)
	Make.stroke(swap, Theme.color.line, Theme.stroke.hair, 0.2)
	Make.solid(swap)
	swap.Parent = ui
	local swapLabel = Make.text(swap, "Label", Loc.t("garage.layout", nil, "LAYOUT"), Theme.type.label, Theme.color.textDim)
	swapLabel.TextSize = CHIP.label
	swapLabel.Size = UDim2.new(1, 0, 0.42, 0)
	swapLabel.Position = UDim2.fromScale(0, 0.1)
	swapLabel.TextXAlignment = Enum.TextXAlignment.Center
	local swapWord = Make.text(swap, "Word", `{lookAt}/{#LOOKS}`, Theme.type.title)
	swapWord.TextSize = CHIP.word
	swapWord.Size = UDim2.new(1, 0, 0.5, 0)
	swapWord.Position = UDim2.fromScale(0, 0.44)
	swapWord.TextXAlignment = Enum.TextXAlignment.Center
	swap.Activated:Connect(function()
		if ctx.busy() then
			return
		end
		Players.LocalPlayer:SetAttribute(LOOK_ATTRIBUTE, LOOKS[lookAt % #LOOKS + 1].id)
	end)

	----------------------------------------------------------------
	-- COLOR: DEALERSHIP's colour alone (the action keeps the theme's orange:
	-- "have the color button only apply to the dealership button"), the
	-- store's own chip (Fade), while
	-- the owner chooses (2026-12-10: "add the same color option wheel for
	-- that gradient button as in the store page"). In the top row left of
	-- the cash, as the store's; with no top row, beside LAYOUT.
	----------------------------------------------------------------
	do
		local b = Instance.new("TextButton")
		b.Name = "Color"
		b.AutoButtonColor = false
		if onRow then
			b.AnchorPoint = Vector2.new(1, 0.5)
			b.Position = UDim2.fromOffset(room.X - COLOR.right, middle)
		else
			b.AnchorPoint = Vector2.new(1, 0)
			b.Position = UDim2.fromOffset(room.X - m.margin - CHIP.w - cornerTaken - m.gap, bodyY + m.gap)
		end
		b.Size = UDim2.fromOffset(COLOR.w, COLOR.h)
		Make.solid(b)
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.BorderSizePixel = 0
		b.FontFace = Theme.type.label.font
		b.TextSize = COLOR.text
		b.TextColor3 = Theme.color.text
		b.ZIndex = 6
		Make.corner(b, Theme.radius.md)
		local function say()
			b.Text = `{string.upper(Fade.LIST[Fade.at()].id)}  {Fade.at()}/{#Fade.LIST}`
		end
		say()
		local wire = Fade.changed(say)
		b.Destroying:Once(function()
			wire:Disconnect()
		end)
		b.Activated:Connect(Fade.next)
		b.Parent = ui
	end

	----------------------------------------------------------------
	-- The strip: every car, in a row.
	----------------------------------------------------------------
	local railPanel: Frame? = nil
	if look.rail then
		local p = Panel.new(ui, "Rail")
		p.Position = UDim2.fromOffset(m.margin, railTop)
		p.Size = UDim2.fromOffset(room.X - 2 * m.margin, railH)
		railPanel = p
	end
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Strip"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	-- Across the whole screen, so a card going off its side leaves at the
	-- screen's edge, not at a notch's.
	-- On a rail, inside its panel; in rows, it scrolls down.
	strip.Position = UDim2.fromOffset(stripX, stripY)
	strip.Size = UDim2.fromOffset(stripW, stripH)
	strip.ScrollingDirection = if rows > 1 then Enum.ScrollingDirection.Y else Enum.ScrollingDirection.X
	strip.AutomaticCanvasSize = if rows > 1 then Enum.AutomaticSize.Y else Enum.AutomaticSize.X
	strip.CanvasSize = UDim2.new()
	-- No bar (at 0 thick a hairline still drew under the cards, seen
	-- 2026-11-12).
	strip.ScrollBarThickness = 0
	strip.ScrollBarImageTransparency = 1
	-- A tap that lands between two cards is not a tap outside the menu.
	Make.solid(strip)
	strip.Parent = body
	local cards = Make.frame(strip, "Cards")
	-- Slanted sides nest: each card starts under the last one's lean.
	local cardGap = (if look.rail then RAIL.gap else math.floor(cardW * K.cardGap)) - cardLean
	if rows > 1 then
		-- Rows, one under another (fill makes them).
		cards.AutomaticSize = Enum.AutomaticSize.Y
		cards.Size = UDim2.fromOffset(stripW, 0)
		Make.list(cards, true, RAIL.rowGap)
		Make.pad(cards, CARD_INSET, 0, CARD_INSET, 0)
	else
		cards.AutomaticSize = Enum.AutomaticSize.X
		cards.Size = UDim2.fromOffset(0, stripH)
		Make.list(cards, false, cardGap, rtl).VerticalAlignment = Enum.VerticalAlignment.Top
		if look.rail then
			Make.pad(cards, CARD_INSET, CARD_INSET, 0, CARD_INSET)
		elseif confined then
			Make.pad(cards, CARD_INSET, m.margin, 0, m.margin)
		else
			Make.pad(cards, CARD_INSET, m.margin + math.floor(rightIn), 0, m.margin + math.floor(leftIn))
		end
	end
	-- A row of the rows: as wide as the strip. The upper of two stands the
	-- slant's run to the side, so a column's cards share one slanted line.
	local function newRow(at: number): Frame
		local r = Make.frame(cards, "Row" .. at)
		r.LayoutOrder = at
		r.Size = UDim2.fromOffset(stripW, cardH)
		Make.list(r, false, cardGap, rtl).VerticalAlignment = Enum.VerticalAlignment.Top
		local shift = if at % 2 == 1 then rowShift else 0
		Make.pad(r, 0, if rtl then CARD_INSET + shift else CARD_INSET, 0, if rtl then CARD_INSET else CARD_INSET + shift)
		return r
	end
	-- The dealership's card that stays at the rail's far end (`pin`): the +
	-- card, as tall as the rows, in the picked card's gold outline.
	local pin: CarCard.Card? = nil
	if pinW > 0 then
		local c = CarCard.new(ui, {
			width = pinW,
			height = stripH - 2 * CARD_INSET,
			name = Loc.t("cars.dealer", nil, "DEALERSHIP"),
			rtl = rtl,
			plus = true,
			round = true,
		})
		c.root.Name = "DealerPin"
		c.root.Position = UDim2.fromOffset(if rtl then m.margin + RAIL.pad else room.X - m.margin - RAIL.pad - pinW, stripY + CARD_INSET)
		c.set({ picked = true, word = "", wordKind = "none", owned = false, starred = false })
		ctx.tap(c.root, nil, toDealer, c.press)
		pin = c
	end
	local note = Make.text(body, "Note", "", Theme.type.body, Theme.color.text)
	note.Position = UDim2.fromOffset(m.margin, stripY + math.floor(cardH / 2) - 10)
	note.Size = UDim2.fromOffset(room.X - 2 * m.margin, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: CarCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	-- The picked car last brought into sight, so a repaint does not pull the
	-- strip back from where a finger left it.
	local sighted: string? = nil

	local function fill()
		for _, c in cards:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		sighted = nil
		strip.CanvasPosition = Vector2.zero
		local n = 0
		local row: Frame? = nil
		for i, e in ctx.entries() do
			-- The + card, where the look gives the dealership no other place
			-- (or the corner's block as well as it).
			if e.key == Cars.PLUS and not plusCard then
				continue
			end
			n += 1
			if rows > 1 and (n - 1) % cols == 0 then
				row = newRow(math.ceil(n / cols))
			end
			local card = CarCard.new(if rows > 1 then row else cards, {
				width = cardW,
				height = cardH,
				name = e.name,
				image = e.image,
				rtl = rtl,
				plus = e.key == Cars.PLUS,
				dusk = look.ribbon and e.key ~= Cars.PLUS,
				round = true,
			})
			card.root.Name = "Item_" .. e.key
			card.root.LayoutOrder = i
			local item: Shown = { entry = e, card = card }
			table.insert(shown, item)
			byKey[e.key] = item
			ctx.tap(card.root, strip, function()
				ctx.act.entry(e)
			end, card.press)
		end
	end

	-- Scrolls the strip until the card is in sight.
	local function reveal(item: Shown, instant: boolean?)
		local c = item.card.root
		if rows > 1 then
			-- Down or up to its row.
			local y = c.AbsolutePosition.Y - strip.AbsolutePosition.Y + strip.CanvasPosition.Y
			local h = c.AbsoluteSize.Y
			local inset = CARD_INSET * s
			local posY = strip.CanvasPosition.Y
			local toY: number? = nil
			if y - inset < posY then
				toY = math.max(y - inset, 0)
			elseif y + h + inset > posY + strip.AbsoluteSize.Y then
				toY = y + h + inset - strip.AbsoluteSize.Y
			end
			if toY then
				if instant then
					strip.CanvasPosition = Vector2.new(0, toY)
				else
					Motion.play(strip, Theme.motion.panel, { CanvasPosition = Vector2.new(0, toY) })
				end
			end
			return
		end
		local at = c.AbsolutePosition.X - strip.AbsolutePosition.X + strip.CanvasPosition.X
		local w = c.AbsoluteSize.X
		local win = strip.AbsoluteSize.X
		local pos = strip.CanvasPosition.X
		local to: number? = nil
		-- Into the room, clear of a notch's strip on either side.
		local near, far = (m.margin + leftIn) * s, (m.margin + rightIn) * s
		if confined then
			-- Inside the body: its margins, at its size.
			near, far = m.margin * s * zoom, m.margin * s * zoom
		end
		if look.rail then
			-- Inside the panel: the strip's own ends.
			near, far = CARD_INSET * s, CARD_INSET * s
		end
		if at < pos + near then
			to = math.max(at - near, 0)
		elseif at + w > pos + win - far then
			to = at + w - win + far
		end
		if to then
			if instant then
				strip.CanvasPosition = Vector2.new(to, 0)
			else
				Motion.play(strip, Theme.motion.panel, { CanvasPosition = Vector2.new(to, 0) })
			end
		end
	end

	local function refresh()
		filters.pick(ctx.view())
		local n = ctx.note()
		note.Text = n or ""
		note.Visible = n ~= nil
		local chosen: Shown? = nil
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: CarCard.WordKind = "none"
			if st.kind == "price" then
				kind = "price"
			elseif st.kind == "note" then
				kind = "use"
			end
			item.card.set({
				picked = st.chosen,
				word = if kind == "none" then "" else st.word,
				wordKind = kind,
				owned = st.kind ~= "price" and item.entry.key ~= Cars.PLUS,
				starred = st.starred,
			})
			if st.chosen then
				chosen = item
			end
		end
		if chosen and sighted ~= chosen.entry.key then
			-- Once the row has laid out: the car you are in may be past the
			-- strip's end.
			local item = chosen
			local first = sighted == nil
			sighted = item.entry.key
			task.defer(function()
				if byKey[item.entry.key] == item then
					reveal(item, first)
				end
			end)
		end

		local carName = ctx.carName()
		local has = carName ~= ""
		name.Text = string.upper(carName)
		chips.Visible = has
		local d = ctx.carDrive()
		drive.Visible = d ~= ""
		driveText.Text = d
		local starred = if ctx.starred then ctx.starred() else nil
		starButton.root.Visible = has and starred ~= nil
		starButton.setText(if starred then "★" else "☆")

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
		if a == "buy" then
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
			-- Its price, with the coin, on a dark chip.
			state.Visible = true
			stateBack.ImageColor3 = Theme.color.block
			stateCoin.Visible = true
			stateText.Text = Make.money(f.price)
			stateText.TextColor3 = Theme.color.gold
		else
			action.setEnabled(a == "drive")
			action.setText(f.label or Loc.t("action.drive"))
			-- Yours: IN USE on a light chip for the one you are in. A car you
			-- own and are not in says nothing (the owner, 2026-12-10: "remove
			-- the "owned" word"; its card keeps the tick).
			local info = if ctx.info then ctx.info() else nil
			local owned = info ~= nil and string.sub(info, 1, 3) == "✓"
			state.Visible = info ~= nil and not owned
			stateCoin.Visible = false
			stateText.Text = info or ""
			stateBack.ImageColor3 = Theme.color.text
			stateText.TextColor3 = Theme.color.ink
		end
		local c = custom
		if c then
			c.root.Visible = has
		end
		-- DEALERSHIP's block, while there are cars for sale.
		local db = dealerButton
		if db then
			local on = false
			for _, e in ctx.entries() do
				if e.key == Cars.PLUS then
					on = true
					break
				end
			end
			db.root.Visible = on
			if dealerGlow then
				dealerGlow.Visible = on
			end
		end
	end

	local function sceneTo(on: boolean, instant: boolean)
		for _, p in sceneParts do
			local goal = { [p.prop] = if on then p.rest else 1 }
			if instant or Motion.calm() then
				(p.o :: any)[p.prop] = goal[p.prop]
			else
				TweenService:Create(p.o, SCENE_FADE, goal):Play()
			end
		end
	end

	local function intro(switch: boolean)
		if switch then
			Motion.arrive(strip, Vector2.new(0, Theme.slide * 0.5))
			return
		end
		-- The rail's pieces come up with the cards; the corner's block down
		-- with the title.
		local db = dealerButton
		if db then
			Motion.arrive(db.root, Vector2.new(0, if look.dealer == "stack" then Theme.slide else -Theme.slide))
		end
		if railPanel then
			Motion.arrive(railPanel, Vector2.new(0, Theme.slide))
		end
		if pin then
			Motion.arrive(pin.root, Vector2.new(0, Theme.slide))
		end
		-- The road comes up out of the dusk; the pieces settle onto it.
		sceneTo(false, true)
		sceneTo(true, false)
		Motion.arrive(head, Vector2.new(0, -Theme.slide))
		Motion.arrive(back, Vector2.new(0, -Theme.slide))
		Motion.arrive(hero, Vector2.new(0, -Theme.slide * 0.5))
		Motion.arrive(strip, Vector2.new(0, Theme.slide))
	end

	local function outro(): number
		if Motion.calm() then
			return 0
		end
		-- The pieces fade as one, in a group that reaches up over the top
		-- row (the title and the cash stand above the gui's own top); the
		-- road fades under them.
		local over = math.ceil(topIn)
		local group = Instance.new("CanvasGroup")
		group.Name = "Going"
		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.Position = UDim2.fromOffset(0, -over)
		group.Size = UDim2.new(1, 0, 1, over)
		group.ZIndex = 2
		group.Parent = root
		ui.Position = UDim2.fromOffset(0, over)
		ui.Size = UDim2.new(1, 0, 1, -over)
		ui.Parent = group
		Motion.play(group, Theme.motion.fade, { GroupTransparency = 1 })
		sceneTo(false, false)
		return math.max(Theme.motion.fade.seconds, SCENE_FADE.Time)
	end

	return {
		root = root,
		stage = stage,
		scale = s,
		barFoot = bodyY + 8,
		setCash = cash.set,
		fill = fill,
		refresh = refresh,
		pop = function(key: string)
			local item = byKey[key]
			if item then
				item.card.pop()
			end
		end,
		-- One row: a PC's left and right arrows walk it. In rows, up and
		-- down too.
		cols = function(): number
			return if rows > 1 then cols else math.max(#shown, 1)
		end,
		focus = function(key: string?, quiet: boolean?)
			local old = if ring then byKey[ring] else nil
			if old then
				old.card.focus(false)
			end
			ring = nil
			local item = if key then byKey[key] else nil
			if item then
				if not quiet then
					ring = key
					item.card.focus(true)
				end
				reveal(item)
			end
		end,
		destroy = function()
			root:Destroy()
		end,
		intro = intro,
		outro = outro,
	}
end

Cars.layout = {
	id = "cars",
	name = "CARS",
	build = function(gui: ScreenGui, ctx: Types.Ctx): Types.View
		if Players.LocalPlayer:GetAttribute(LOOK_ATTRIBUTE) == "stage" then
			return CarsStage.layout.build(gui, ctx)
		end
		return build(gui, ctx)
	end,
} :: Types.Layout

return Cars
