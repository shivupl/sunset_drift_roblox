--!strict
-- MY CARS (the car menu) in the "Sunset hajwala" theme. From Theme, Chrome
-- and UI/Components only.
--
-- One arrangement, settled by the owner on 2026-12-11 ("ok layout 1 color
-- gold") after the rounds UI_SYSTEM.md "The car menu" records: the painted
-- road and its glass pane (2026-11-12), the bar in their place (`low`,
-- then `ribbon`, 2026-11-20), the ribbon with the dealership in a place of
-- its own (`corner`, picked 2026-12-10 over a two-panel showroom), then that
-- narrowed, raised, and DEALERSHIP's place and colour chosen. The looks not
-- picked, the LAYOUT chip and the COLOR chip are gone.
--
--   top     level with Roblox's own buttons: the screen's name, plain words,
--           and the cash in the corner (Chrome), as the dealership page has
--           them; BACK, the light raised block, under Roblox's button
--   bar     a ribbon of sunset over the cards (Make.art.carsRibbon). On its
--           near end the car picked, painted (Menu/Cars draws it into
--           `stage`); beside that its name, its drive, and IN USE or its
--           price (a car you own and are not in says nothing more); at its
--           far end the star (a dark raised block, gold star), CUSTOMIZE
--           (light) and the one big action (RESPAWN, DRIVE, BUY 45,000)
--   over it the filters (ALL RWD FWD AWD ★) at the bar's far end, and a
--           step over them DEALERSHIP, raised in gold with a still glow
--   strip   every car on a slanted card in a row that scrolls sideways
--           (Components/CarCard), the + card to the dealership last
--
-- The bar, the filters, DEALERSHIP and the cards are one piece (`Body`),
-- laid out for the whole room and drawn at `SIZE` of it on the middle of the
-- foot.
--
-- A layout in the sense of Garage/Looks/Types, fed by Menu and the CARS
-- page (Menu/Cars). Mirrored in a right-to-left language, but for the top
-- and BACK, which keep to Roblox's buttons, and the slant, which leans one
-- way.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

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
local TabBar = require(Components:WaitForChild("TabBar"))
local Client = UI.Parent
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local CarsStage = require(script.Parent:WaitForChild("CarsStage"))
local CarsDesk = require(script.Parent:WaitForChild("CarsDesk"))

local Cars = {}

-- The key of the entry that is not a car: the + card at the end of MY CARS,
-- which opens the dealership (Menu/Cars).
Cars.PLUS = "+dealer"

-- The menu before the overhaul's (concept cars_C, UI/Screens/CarsStage)
-- comes back while this LocalPlayer attribute says "stage". Read when the
-- menu opens. It names nothing else now.
local LOOK_ATTRIBUTE = "CarsLook"

-- The world behind (Menu's dim, in the theme's ground, and its BlurEffect):
-- the game is left to be seen, a little dusk over it (at 0.5 and 8, tried
-- first, the sunset went grey mud).
Cars.backdrop = { dim = 0.82, blur = 4 }

-- The body's size (the owner, 2026-12-10: "make it a little less wide as a
-- whole"; 0.78 was tried beside it), and how far it stands over the screen's
-- foot, reference pixels ("move it a tiny bit higher").
local SIZE = 0.88
local RAISE = 10
-- DEALERSHIP. `step`: how far over the filters it stands (at a gap, 8, it
-- was "option 3/4 but just higher could work"). The glow round it ("increase
-- the size of it a little and make like a subtle glow around it"):
-- Make.art.glow in the button's colour, this wide and tall for the button's,
-- and this see-through. `fade`: its colour, one of the store's (Fade), the
-- owner's pick of the nine ("color gold").
-- `word`: its word's size for its height; a PC's bigger and its block
-- narrower (PC.dealerW, 248 before), the word having stood small in a long
-- block there (2026-12-17).
local DEALER = { step = 22, glowW = 1.4, glowH = 2.6, glow = 0.55, fade = "gold", word = { phone = 0.42, pc = 0.52 } }


-- The bar, as shares of its height but for the first three: its height as a
-- share of the room under the top row, and the least and most that may be
-- (a phone's must hold a finger's action; a PC's stays a bar).
local BAR = {
	bar = 0.19,
	barMin = 68,
	barMax = 104,
	car = 3.3, -- the car's width (concept mycars_h_bar_panorama)
	carIn = 0.1, -- from the bar's slanted near side to the car's room
	carFoot = 0.82, -- the line its lowest tyre stands on, down the bar
	nameY = 0.09,
	name = 0.42, -- the name's size
	nameRoom = 0.3, -- of the bar's width, at most
	chip = 0.33,
	actionH = 0.66,
	actionW = 2.2,
	actionIn = 0.12, -- from the bar's slanted far side to the action
	between = 8, -- pixels between two actions' slanted sides
	-- The painting stands on the bar's near end at the bar's height, cut to
	-- its slant, and fades into the bar's own dark over the last `fade` of
	-- its length, so the actions stand on plain dark and one picture serves
	-- a bar of any length.
	fade = 0.22,
	-- The bar under the painting, all but solid (the actions' footing), at
	-- its top and its foot; and where there is no painting (right to left).
	pane = 0.03,
	paneFoot = 0.06,
	glass = 0.06,
	glassFoot = 0.12,
	edge = 0.72, -- the outline where there is no painting, a pale hairline
	rim = 0.15, -- the gold hairline along its top
}
-- The cards, measured off the first concept (cars_polish_G: the room under
-- its top row 575 tall, a card 285 x 150).
local STRIP = {
	y = 398 / 575, -- the cards' top, of the room under the top row
	h = 150 / 575,
	-- A card's width for its height, its lean included, and the gap between
	-- two cards' slanted sides as a share of that width.
	aspect = 285 / 150,
	gap = 22 / 285,
	-- Five cards across. Where five nearly fit the room a card is narrowed
	-- until they do, down to this width for its height (a phone); where
	-- they are far from fitting (a PC's taller room) the cards keep their
	-- shape and the strip scrolls.
	across = 5,
	aspectMin = 1.6,
}
-- The strip's ends and its bar (the owner, 2026-12-16: make it plain there
-- are more cars to scroll to). Where the strip runs on past an end, a dusk
-- shadow lies over the cards there; under the cards a thin bar, its thumb
-- as wide as the share in sight, which a mouse can drag (a mouse drag on
-- the cards does not scroll).
local ENDS = {
	shade = 0.7, -- the shadow's width, of a card's
	mid = 0.45, -- how see-through it is halfway along it
	dark = 0.2, -- and at the very end (0 solid; solid left a hard slab over the road)
	barH = 6, -- the bar's height, the body's pixels
	barGap = 8, -- from the cards' foot to the bar
	hit = 28, -- the height a pointer can take the bar by
	track = 0.85, -- how see-through the bar's track is
	thumb = 0.2, -- and its thumb
}
-- The shades on the game. Each is how see-through (0 solid).
local SHADE = {
	top = 0.5, -- the band behind the top row, at its top; to nothing below
	foot = 0.4, -- the shade under the cards, at the screen's foot
}
-- The shades coming up with the menu, and going with it.
local SCENE_FADE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- How far the screen is taken to run past the menu's room on each side
-- before it has been measured (the first frames of a session), real pixels:
-- more than any phone's notch.
local UNMEASURED = { side = 90, foot = 50 }

type Metrics = {
	margin: number,
	top: number, -- under Roblox's row
	gap: number,
	cardMin: number,
	cardMax: number,
	-- The smallest an action and a filter may be: a finger's target on a
	-- phone (the top row's own tabs, which the owner settled at 40 on
	-- 2026-10-14, are the floor).
	actionMin: number,
	actionMinW: number,
	filterMin: number,
	filterMinW: number,
	-- DEALERSHIP, wide and tall (its lift included): a little over a filter
	-- (the owner, 2026-12-10: "make it a little bigger", twice).
	dealerW: number,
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
	-- The filters 36 x 70 before 2026-12-17: small beside the bar's actions.
	filterMin = 42,
	filterMinW = 80,
	dealerW = 216,
	dealerH = 48,
}
-- A PC's improved ribbon (the owner, 2026-12-17: "narrow down to layout 1 and
-- 4, then make improved versions of each"; LAYOUT 2 on CarsDesk's chip). What
-- the ribbon did poorly on a PC: a bar as long as the screen with nothing in
-- its middle, DEALERSHIP and the filters stacked afloat over its far end, and
-- five cars in sight. Here the bar is as long as what is on it, DEALERSHIP
-- stands on the bar's line at the row's far end, and the cards are a little
-- smaller, six across.
local TIGHT = {
	across = 6,
	card = 0.9, -- a card's height, of the ribbon's
	name = 330, -- the name's room on the bar
	dealerGap = 24, -- the least between the bar and DEALERSHIP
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

-- `tight`: a PC's improved ribbon (TIGHT), while the owner chooses.
local function build(gui: ScreenGui, ctx: Types.Ctx, tight: boolean): Types.View
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	-- Everything but the shades: it goes out as one (outro).
	local ui = Make.frame(root, "UI")
	ui.Size = UDim2.fromScale(1, 1)
	ui.ZIndex = 2
	-- The bar, the filters, DEALERSHIP and the cards: laid out for the whole
	-- room and drawn at SIZE, standing on the middle of the foot.
	local body = Make.frame(ui, "Body")
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromOffset(math.floor(room.X / 2), room.Y - RAISE)
	body.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(body).Scale = SIZE

	----------------------------------------------------------------
	-- The top: the name and the cash, level with Roblox's buttons, and
	-- BACK under Roblox's button, as the dealership has them (the owner,
	-- 2026-12-10). On the left in every language, as Roblox's buttons are.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local bodyY = m.top
	local rowX = ctx.rowX
	local onRow = false
	local middle = m.top + math.floor(rowH / 2)
	local titleX = m.margin
	local up = Chrome.rowMiddle(gui, s)
	if up and rowX then
		onRow = true
		middle = up
		-- Where the row starts now, not when the menu was made: ctx.rowX
		-- was read before the row had its place and put MY CARS under
		-- Roblox's button on the owner's phone (2026-12-16).
		titleX = Chrome.pageTitleX(gui, s, 0)
	else
		-- No top bar over this gui: a row of the screen's own.
		bodyY = m.top + rowH + m.gap
	end
	local titleKey = (if ctx.titleKey then ctx.titleKey() else nil) or "cars.title"
	-- Every page's name, the same on each (Chrome.pageTitle).
	local head = Chrome.pageTitle(ui, titleKey, "garage")
	head.Position = UDim2.fromOffset(titleX, middle)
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
	-- A PC's LAYOUT chip: this ribbon, or one of CarsDesk's two (the owner
	-- choosing, 2026-12-17).
	if not touch then
		CarsDesk.chip(ui, room, middle)
	end

	----------------------------------------------------------------
	-- The shades on the game, across the whole screen.
	----------------------------------------------------------------
	local leftPx, topPx, rightPx, footPx = beyond(gui, ctx.screen)
	local leftIn, topIn, rightIn, footIn = leftPx / s, topPx / s, rightPx / s, footPx / s
	local fullW = room.X + leftIn + rightIn
	local scene = Make.frame(root, "Scene")
	scene.Size = UDim2.fromScale(1, 1)
	scene.ZIndex = 1
	local sceneParts: { GuiObject } = {}
	-- The band behind the top row, to nothing at its foot.
	local bandFoot = if onRow then math.max(bodyY - 5, 0) else bodyY - math.floor(m.gap / 2)
	local band = Make.frame(scene, "TopBand", Theme.color.ground, 0)
	band.Position = UDim2.fromOffset(math.floor(-leftIn) - 2, math.floor(-topIn) - 2)
	band.Size = UDim2.fromOffset(math.ceil(fullW) + 4, math.ceil(topIn) + 2 + bandFoot)
	local bandFall = Instance.new("UIGradient")
	bandFall.Rotation = 90
	bandFall.Transparency = NumberSequence.new(SHADE.top, 1)
	bandFall.Parent = band
	table.insert(sceneParts, band)

	----------------------------------------------------------------
	-- The measures, in the body's own pixels: the strip at the foot, the
	-- bar on it.
	----------------------------------------------------------------
	local bodyH = room.Y - bodyY
	local cardH = math.clamp(math.floor(bodyH * STRIP.h), m.cardMin, m.cardMax)
	if tight then
		cardH = math.floor(cardH * TIGHT.card)
	end
	local cardLean = Make.lean(cardH)
	local cardW = math.floor(cardH * STRIP.aspect)
	do
		local n = if tight then TIGHT.across else STRIP.across
		local fit = math.floor((room.X - 2 * m.margin + (n - 1) * cardLean) / (n + (n - 1) * STRIP.gap))
		if fit < cardW and fit >= cardH * STRIP.aspectMin then
			cardW = fit
		end
	end
	local stripH = cardH + 2 * CARD_INSET
	local stripY = math.min(bodyY + math.floor(bodyH * STRIP.y), room.Y - stripH - 2) - CARD_INSET
	local paneH = math.clamp(math.floor(bodyH * BAR.bar), BAR.barMin, BAR.barMax)
	-- The row the bar stands in, and the bar.
	local rowW = room.X - 2 * m.margin
	local paneW = rowW
	local paneX = m.margin
	local paneY = stripY - m.gap - paneH
	local lean = Make.lean(paneH)
	if tight then
		-- As long as the car, the name's room and the three actions.
		local aH = math.max(m.actionMin, math.floor(paneH * BAR.actionH))
		local aW = math.clamp(math.floor(paneH * BAR.actionW), m.actionMinW, 240)
		local aLean = Make.lean(aH)
		local actionsW = (aH + aLean) - aLean + BAR.between + (aW - aLean + BAR.between) + aW
		local content = lean + math.floor(paneH * BAR.carIn) + math.floor(paneH * BAR.car) + 6 + TIGHT.name + 10
			+ actionsW + math.floor(paneH * BAR.actionIn) + lean
		paneW = math.min(rowW, content)
	end

	-- The shade under the cards, to the screen's foot.
	local shadeY = room.Y - RAISE - math.floor((room.Y - stripY + cardH * 0.5) * SIZE)
	local shade = Make.frame(scene, "FootShade", Theme.color.ground, 0)
	shade.Position = UDim2.fromOffset(math.floor(-leftIn) - 2, shadeY)
	shade.Size = UDim2.fromOffset(math.ceil(fullW) + 4, math.ceil(room.Y + footIn - shadeY) + 2)
	local shadeFall = Instance.new("UIGradient")
	shadeFall.Rotation = 90
	shadeFall.Transparency = NumberSequence.new(1, SHADE.foot)
	shadeFall.Parent = shade
	table.insert(sceneParts, shade)

	----------------------------------------------------------------
	-- The bar: the painting, the car, and what is said.
	----------------------------------------------------------------
	-- The bar's box; nothing is clipped to it.
	local hero = Make.frame(body, "Hero")
	hero.Position = UDim2.fromOffset(paneX, paneY)
	hero.Size = UDim2.fromOffset(paneW, paneH)
	-- Where a language reads right to left the car is at the bar's other
	-- end, which the picture is not cut for, so the bar stays glass there.
	local painted = not rtl
	local glassTop = if painted then BAR.pane else BAR.glass
	local glassFoot = if painted then BAR.paneFoot else BAR.glassFoot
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
			NumberSequenceKeypoint.new(1 - BAR.fade, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		ribbonFade.Parent = ribbon
	end
	-- Its outline: gold round the painting (a hairline under a pixel wide:
	-- solid, it is faint), pale round the glass.
	local paneEdge = Make.card(hero, "Edge", paneH, if painted then Theme.color.gold else Theme.color.text, if painted then 0 else BAR.edge, true)
	paneEdge.Size = UDim2.fromScale(1, 1)
	-- The gold hairline along the bar's top, fading toward its corners.
	local rim = Make.frame(hero, "Rim", Theme.color.gold, 0)
	rim.Position = UDim2.fromOffset(lean + 6, 0)
	rim.Size = UDim2.fromOffset(paneW - lean - 12, 1)
	local rimFade = Instance.new("UIGradient")
	rimFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, BAR.rim),
		NumberSequenceKeypoint.new(0.7, BAR.rim),
		NumberSequenceKeypoint.new(1, 1),
	})
	rimFade.Parent = rim

	-- The car's room on the bar's near end: as wide as a car stands, its
	-- foot the line the lowest tyre is on.
	local carW = math.floor(paneH * BAR.car)
	local carFoot = math.floor(paneH * BAR.carFoot)
	local carLeft = lean + math.floor(paneH * BAR.carIn)
	local carX = (if rtl then paneW - carLeft - carW else carLeft) + math.floor(carW / 2)
	local stage = Make.frame(hero, "Stage")
	stage.AnchorPoint = Vector2.new(0.5, 1)
	stage.Position = UDim2.fromOffset(carX, carFoot)
	stage.Size = UDim2.fromOffset(carW, carFoot - 4)
	stage.ZIndex = 3

	-- The actions' row at the bar's far end, in reading order: the star,
	-- CUSTOMIZE, the action. Their measures come first: the name's room ends
	-- where they begin.
	local actionH = math.max(m.actionMin, math.floor(paneH * BAR.actionH))
	local actionW = math.clamp(math.floor(paneH * BAR.actionW), m.actionMinW, 240)
	local actionLean = Make.lean(actionH)
	-- Raised, a button stands its lift over its box.
	local actionY = math.floor((paneH - actionH + Theme.raisedLift) / 2)
	-- The action leans with the bar's far side: `actionIn` from where that
	-- side is at the action's top (its foot, right to left).
	local actionIn = math.floor(paneH * BAR.actionIn)
	local actionX = if rtl then math.floor(lean * (1 - (actionY + actionH) / paneH) + actionIn)
		else math.floor(paneW - lean * (actionY / paneH) - actionIn - actionW)
	local step = actionW - actionLean + BAR.between
	local customX = if rtl then actionX + step else actionX - step
	-- The star's block: as tall as the actions, about square.
	local starW = actionH + actionLean
	local starX = if rtl then customX + step else customX - (starW - actionLean + BAR.between)
	-- Where the row begins (ends, right to left).
	local actionsNear = if rtl then starX + starW else starX

	-- The name, beside the car, as far as the star.
	local nameS = math.clamp(math.floor(paneH * BAR.name), 26, 46)
	local nameY = math.floor(paneH * BAR.nameY)
	local carEnd = math.floor(carW / 2) + 6
	local nameW, nameX
	if rtl then
		nameW = math.max(math.min(math.floor(paneW * BAR.nameRoom), carX - carEnd - actionsNear - 10), 60)
		nameX = carX - carEnd - nameW
	else
		nameW = math.max(math.min(math.floor(paneW * BAR.nameRoom), actionsNear - 10 - carX - carEnd), 60)
		nameX = carX + carEnd
	end
	local name = Make.text(hero, "Name", "", Theme.type.hero)
	name.Position = UDim2.fromOffset(nameX, nameY)
	name.Size = UDim2.fromOffset(nameW, nameS)
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	name.ZIndex = 4
	-- A long name (Krown Vik Fleet) shrinks to its room.
	name.TextScaled = true
	local nameCap = Instance.new("UITextSizeConstraint")
	nameCap.MaxTextSize = nameS
	nameCap.MinTextSize = 16
	nameCap.Parent = name

	-- A chip: a slanted block as wide as what it says.
	local chipH = math.clamp(math.floor(paneH * BAR.chip), 24, 34)
	local chipLean = Make.lean(chipH)
	local function chip(parent: Instance, chipName: string): (Frame, ImageLabel, TextLabel, ImageLabel)
		local c = Make.frame(parent, chipName)
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, chipH)
		local chipBack = Make.slant(c, "Back", chipH, Theme.color.block, 0, true)
		chipBack.Size = UDim2.fromScale(1, 1)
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
		return c, chipBack, text, coin
	end
	-- Under the name, from the same side: the drive, then IN USE or a price.
	local chips = Make.frame(hero, "Chips")
	chips.Position = UDim2.fromOffset(nameX, nameY + nameS + 2)
	chips.Size = UDim2.fromOffset(nameW, chipH)
	chips.ZIndex = 4
	Make.list(chips, false, 1, rtl)
	local drive, _, driveText = chip(chips, "Drive")
	drive.LayoutOrder = if rtl then 2 else 1
	local state, stateBack, stateText, stateCoin = chip(chips, "State")
	state.LayoutOrder = if rtl then 1 else 2

	-- The star: a dark raised block, its star in gold, empty and then filled
	-- (the owner's pick of three places, 2026-12-10).
	local starButton = Button.new(hero, {
		text = "☆",
		kind = "light",
		width = starW,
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
	starButton.root.Position = UDim2.fromOffset(starX, actionY)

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
	-- The one action, in the theme's orange.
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

	-- The filters, over the bar's far end.
	local filterH = m.filterMin
	local filterY = -m.gap - filterH
	local filters = TabBar.new(hero, {
		vertical = false,
		slant = true,
		round = true,
		width = m.filterMinW,
		height = filterH,
		gap = -(Make.lean(filterH) - 3),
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
	filters.root.Position = UDim2.fromOffset(if rtl then rowW - paneW else rowW - filters.root.Size.X.Offset, filterY)
	-- A PC's TABS chip (CarsDesk.tabs): the screen tried without them.
	local tabsOn = touch or CarsDesk.tabs()
	filters.root.Visible = tabsOn

	----------------------------------------------------------------
	-- DEALERSHIP: the + entry's tap, from a place of its own (the owner,
	-- 2026-12-10: "i want the dealership option to be highlighted elsewhere
	-- also"), a step over the filters, its far end the bar's. Raised in gold
	-- with a still glow behind it. Made 1 / SIZE larger, so its metrics are
	-- what the screen shows.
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
	local dealerWhole = math.floor(m.dealerH / SIZE)
	-- Raised, the face stands its lift over the button's box.
	local dealerH = dealerWhole - Theme.raisedLift
	local dealerW = math.floor(m.dealerW / SIZE)
	local dealerX = if rtl then rowW - paneW else rowW - dealerW
	-- Without the filters it stands where they stood, over the bar.
	local dealerTop = if tabsOn then filterY - math.floor(DEALER.step / SIZE) - dealerWhole else -m.gap - dealerWhole
	if tight and rowW - paneW >= dealerW + TIGHT.dealerGap then
		-- Beside the bar, on its line.
		dealerTop = math.floor((paneH - dealerWhole) / 2)
	end
	local dealerTone = Fade.named(DEALER.fade)
	local dealerGlow = Make.image(hero, "DealerGlow", Make.art.glow, dealerTone.top, DEALER.glow)
	dealerGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	dealerGlow.Position = UDim2.fromOffset(dealerX + math.floor(dealerW / 2), dealerTop + math.floor(dealerWhole / 2))
	dealerGlow.Size = UDim2.fromOffset(math.floor(dealerW * DEALER.glowW), math.floor(dealerWhole * DEALER.glowH))
	dealerGlow.ZIndex = 4
	local dealer = Button.new(hero, {
		text = "+  " .. Loc.t("cars.dealer", nil, "DEALERSHIP"),
		kind = "primary",
		width = dealerW,
		height = dealerH,
		style = { font = Theme.type.button.font, size = math.floor(dealerH * (if touch then DEALER.word.phone else DEALER.word.pc)) },
		round = true,
		raised = true,
		tone = dealerTone,
		onActivated = toDealer,
	})
	dealer.root.Name = "Dealer"
	dealer.root.ZIndex = 5
	dealer.root.Position = UDim2.fromOffset(dealerX, dealerTop + Theme.raisedLift)

	----------------------------------------------------------------
	-- The strip: every car, in a row. It keeps to the body: the cards
	-- leave at its sides.
	----------------------------------------------------------------
	-- The strip, its end shadows and its bar arrive as one.
	local stripBox = Make.frame(body, "StripBox")
	stripBox.Position = UDim2.fromOffset(0, stripY)
	stripBox.Size = UDim2.fromOffset(room.X, stripH)
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Strip"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Size = UDim2.fromOffset(room.X, stripH)
	strip.ScrollingDirection = Enum.ScrollingDirection.X
	strip.AutomaticCanvasSize = Enum.AutomaticSize.X
	strip.CanvasSize = UDim2.new()
	-- No bar (at 0 thick a hairline still drew under the cards, seen
	-- 2026-11-12).
	strip.ScrollBarThickness = 0
	strip.ScrollBarImageTransparency = 1
	-- A tap that lands between two cards is not a tap outside the menu.
	Make.solid(strip)
	strip.Parent = stripBox
	local cards = Make.frame(strip, "Cards")
	cards.AutomaticSize = Enum.AutomaticSize.X
	cards.Size = UDim2.fromOffset(0, stripH)
	-- Slanted sides nest: each card starts under the last one's lean.
	Make.list(cards, false, math.floor(cardW * STRIP.gap) - cardLean, rtl).VerticalAlignment = Enum.VerticalAlignment.Top
	Make.pad(cards, CARD_INSET, m.margin, 0, m.margin)
	local note = Make.text(body, "Note", "", Theme.type.body, Theme.color.text)
	note.Position = UDim2.fromOffset(m.margin, stripY + math.floor(cardH / 2) - 10)
	note.Size = UDim2.fromOffset(room.X - 2 * m.margin, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	-- The end shadows: dusk over the cards at an end the strip runs on past.
	local shadeW = math.floor(cardW * ENDS.shade)
	local function endShade(name: string, right: boolean): Frame
		local f = Make.frame(stripBox, name, Theme.color.ground, 1)
		f.ZIndex = 2
		f.Position = UDim2.fromOffset(if right then room.X - shadeW else 0, 0)
		f.Size = UDim2.fromOffset(shadeW, stripH)
		local g = Instance.new("UIGradient")
		g.Rotation = if right then 0 else 180
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, ENDS.mid),
			NumberSequenceKeypoint.new(1, ENDS.dark),
		})
		g.Parent = f
		return f
	end
	local shadeL = endShade("ShadeStart", false)
	local shadeR = endShade("ShadeEnd", true)

	-- The bar, under the cards, kept on the screen.
	local barY = math.min(stripH - CARD_INSET + ENDS.barGap, room.Y + math.floor(RAISE / SIZE) - stripY - ENDS.barH - 3)
	local barW = room.X - 2 * m.margin
	local grab = Make.frame(stripBox, "Bar")
	grab.Active = true
	Make.solid(grab)
	grab.Position = UDim2.fromOffset(m.margin, barY + math.floor((ENDS.barH - ENDS.hit) / 2))
	grab.Size = UDim2.fromOffset(barW, ENDS.hit)
	local track = Make.frame(grab, "Track", Theme.color.text, ENDS.track)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.fromScale(0, 0.5)
	track.Size = UDim2.new(1, 0, 0, ENDS.barH)
	Make.corner(track, Theme.radius.pill)
	local thumb = Make.frame(track, "Thumb", Theme.color.text, ENDS.thumb)
	thumb.Size = UDim2.fromScale(0.3, 1)
	Make.corner(thumb, Theme.radius.pill)

	-- How far the strip runs past what is in sight, real pixels.
	local function overflow(): number
		return math.max(strip.AbsoluteCanvasSize.X - strip.AbsoluteWindowSize.X, 0)
	end
	local endsOn = { start = false, finish = false }
	local function showShade(f: Frame, key: "start" | "finish", on: boolean)
		if endsOn[key] ~= on then
			endsOn[key] = on
			Motion.play(f, Theme.motion.fade, { BackgroundTransparency = if on then 0 else 1 })
		end
	end
	local function ends()
		local more = overflow()
		local over = more > 1
		grab.Visible = over
		local pos = strip.CanvasPosition.X
		showShade(shadeL, "start", over and pos > 1)
		showShade(shadeR, "finish", over and pos < more - 1)
		if over then
			local share = math.clamp(strip.AbsoluteWindowSize.X / strip.AbsoluteCanvasSize.X, 0.1, 1)
			thumb.Size = UDim2.fromScale(share, 1)
			thumb.Position = UDim2.fromScale(math.clamp(pos / more, 0, 1) * (1 - share), 0)
		end
	end
	strip:GetPropertyChangedSignal("CanvasPosition"):Connect(ends)
	strip:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(ends)
	strip:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(ends)
	ends()

	-- A mouse drags the cards themselves too (the owner, 2026-12-16); a
	-- finger already does. The menu's taps let go of a card once the
	-- pointer travels, so a drag does not pick one.
	local held: InputObject? = nil
	local heldX, heldCanvas = 0, 0
	local mouseDown = UserInputService.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 or not strip.Visible or overflow() <= 1 then
			return
		end
		local ok, under = pcall(function()
			return Players.LocalPlayer:WaitForChild("PlayerGui"):GetGuiObjectsAtPosition(input.Position.X, input.Position.Y)
		end)
		if not ok then
			return
		end
		for _, o in under do
			if o == strip or o:IsDescendantOf(strip) then
				held = input
				heldX = input.Position.X
				heldCanvas = strip.CanvasPosition.X
				return
			end
		end
	end)
	local mouseMove = UserInputService.InputChanged:Connect(function(input: InputObject)
		if held and input.UserInputType == Enum.UserInputType.MouseMovement then
			local x = heldCanvas - (input.Position.X - heldX)
			strip.CanvasPosition = Vector2.new(math.clamp(x, 0, overflow()), 0)
		end
	end)
	local mouseUp = UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			held = nil
		end
	end)
	strip.Destroying:Connect(function()
		mouseDown:Disconnect()
		mouseMove:Disconnect()
		mouseUp:Disconnect()
	end)

	-- Taking the bar: the thumb comes under the pointer, then follows it.
	grab.InputBegan:Connect(function(input: InputObject)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then
			return
		end
		local function follow(x: number)
			local w = track.AbsoluteSize.X
			local tw = thumb.AbsoluteSize.X
			if w - tw < 1 then
				return
			end
			local at = math.clamp((x - track.AbsolutePosition.X - tw / 2) / (w - tw), 0, 1)
			strip.CanvasPosition = Vector2.new(at * overflow(), 0)
		end
		follow(input.Position.X)
		local moved: RBXScriptConnection? = nil
		local ended: RBXScriptConnection? = nil
		moved = UserInputService.InputChanged:Connect(function(i: InputObject)
			if i.UserInputType == Enum.UserInputType.MouseMovement or i == input then
				follow(i.Position.X)
			end
		end)
		ended = UserInputService.InputEnded:Connect(function(i: InputObject)
			if i == input or i.UserInputType == Enum.UserInputType.MouseButton1 then
				if moved then
					moved:Disconnect()
				end
				if ended then
					ended:Disconnect()
				end
			end
		end)
	end)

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
		for i, e in ctx.entries() do
			local isPlus = e.key == Cars.PLUS
			local card = CarCard.new(cards, {
				width = if isPlus then CarCard.plusWidth(cardH) else cardW,
				height = cardH,
				name = e.name,
				image = e.image,
				rtl = rtl,
				plus = isPlus,
				pool = true,
				round = true,
				desk = not touch,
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

	-- Scrolls the strip until the card is in sight, clear of the body's
	-- margins.
	local function reveal(item: Shown, instant: boolean?)
		local c = item.card.root
		local at = c.AbsolutePosition.X - strip.AbsolutePosition.X + strip.CanvasPosition.X
		local w = c.AbsoluteSize.X
		local win = strip.AbsoluteSize.X
		local pos = strip.CanvasPosition.X
		-- Clear of the end shadow too, but at the strip's very ends, where
		-- it is gone.
		local edge = shadeW * s * SIZE
		local to: number? = nil
		if at < pos + edge then
			to = math.max(at - edge, 0)
		elseif at + w > pos + win - edge then
			to = at + w - win + edge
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
		-- DEALERSHIP, while there are cars for sale (the + entry).
		local dealerOn = false
		for _, e in ctx.entries() do
			if e.key == Cars.PLUS then
				dealerOn = true
				break
			end
		end
		dealer.root.Visible = dealerOn
		dealerGlow.Visible = dealerOn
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
	end

	local function sceneTo(on: boolean, instant: boolean)
		for _, o in sceneParts do
			local goal = { BackgroundTransparency = if on then 0 else 1 }
			if instant or Motion.calm() then
				o.BackgroundTransparency = goal.BackgroundTransparency
			else
				TweenService:Create(o, SCENE_FADE, goal):Play()
			end
		end
	end

	local function intro(switch: boolean)
		if switch then
			Motion.arrive(stripBox, Vector2.new(0, Theme.slide * 0.5))
			return
		end
		-- The shades come up out of the dusk; the pieces settle.
		sceneTo(false, true)
		sceneTo(true, false)
		Motion.arrive(head, Vector2.new(0, -Theme.slide))
		Motion.arrive(back, Vector2.new(0, -Theme.slide))
		Motion.arrive(hero, Vector2.new(0, -Theme.slide * 0.5))
		Motion.arrive(stripBox, Vector2.new(0, Theme.slide))
	end

	local function outro(): number
		if Motion.calm() then
			return 0
		end
		-- The pieces fade as one, in a group that reaches up over the top
		-- row (the name and the cash stand above the gui's own top); the
		-- shades fade under them.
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
		-- One row: a PC's left and right arrows walk it.
		cols = function(): number
			return math.max(#shown, 1)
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
		-- A PC's other arrangements, while the owner chooses (CarsDesk).
		local desk = CarsDesk.look()
		if not ctx.touch and (desk == "page" or desk == "page2") then
			return CarsDesk.build(gui, ctx, desk)
		end
		return build(gui, ctx, not ctx.touch and desk == "ribbon2")
	end,
} :: Types.Layout

return Cars
