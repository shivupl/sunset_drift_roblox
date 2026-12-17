--!strict
-- MY CARS on a PC, two arrangements made of the ribbon's own pieces
-- (UI/Screens/Cars): the owner, 2026-12-17, of the page and the side
-- (UI/Screens/CarsDesk): "solid but can you keep the dna kind of of 1 but
-- just really think through some other layouts please, and make sure they
-- make sense". The ribbon's pieces are its painted bar, bare slanted cards on
-- the dusk-shaded game, and DEALERSHIP raised in gold with a glow, a step
-- over the bar's far end. What it does poorly on a PC: its bar is as long
-- as the screen with nothing in its middle, it shows five cars and the rest
-- are a drag away, and the car picked is small.
--
--   block   one band along the foot, lower than the ribbon's two. On its
--           near side the cards in two rows, the rows stepped along the
--           slant; on its far side the car picked on the painting, grown
--           from a bar to a block, large, with its three buttons in a row
--           under it. Twice the cars in sight, the action in the bottom far
--           corner where a PC's confirm is looked for.
--   corner  the ribbon turned at the corner: the cards two across up the
--           screen's far side, where a mouse wheel walks them (the
--           dealership's list is on that side too), and the ribbon's own bar
--           along the foot, only as long as what is on it, ending at the
--           cards. The game's middle is left clear.
--
-- Both keep BACK under Roblox's button and DEALERSHIP raised in gold a step
-- over the pieces: over the bar's far end (corner), over the cards' far end
-- (block). Stepped by CarsDesk's LAYOUT chip. Until the owner picks.
-- Not mirrored for a right-to-left language yet.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
local CarsDesk = require(script.Parent:WaitForChild("CarsDesk"))

local CarsBand = {}

-- The + entry's key (Cars.PLUS; Cars requires this module).
local PLUS = "+dealer"
-- How far a slanted side leans for its height.
local SLOPE = Make.art.slantLean / Make.art.slantHeight

-- Reference pixels but where a share is named.
local K = {
	margin = 28,
	foot = 26, -- from the pieces to the screen's foot
	gap = 12,
	cardAspect = 285 / 150, -- a card's width for its height (the ribbon's)
	cardGap = 8, -- between two cards' slanted sides
	rowGap = 10,
	scroll = 4,
	-- The block. A card's height, of the room under the top row.
	cardShare = 0.165,
	cardMin = 100,
	cardMax = 132,
	-- A card is narrowed or widened so whole cards fill the rows, between
	-- these widths for its height.
	aspectMin = 1.55,
	-- The picked car's block, of the room's width (0.34 and cards 0.175 tall
	-- first: five across, the eleventh car a scroll away in a 2:1 window;
	-- at these six across, every car in sight).
	heroShare = 0.32,
	heroMin = 500,
	heroMax = 620,
	actionH = 54,
	blockCarAt = 0.64, -- the car's middle, along the block (0.61: a tall car's nose met its name)
	-- Its width for the block's height. The menu draws a car as wide as its
	-- room and as tall as that makes it (about half), so at 2.1 its roof
	-- stands a little over the block's top, as it does over the ribbon's bar.
	blockCar = 2.1,
	blockName = 36,
	-- The corner.
	colShare = 0.27, -- the cards' column, of the room's width
	colMin = 400,
	colMax = 500,
	barShare = 0.14, -- the bar's height, of the room under the top row
	barMin = 84,
	barMax = 100,
	barLong = 1220, -- the longest the bar is: what is on it and no more
	barCar = 3.3, -- the ribbon's
	-- Both.
	carFoot = 0.82, -- the painting's ground, down it
	chipH = 28,
	fade = 0.22, -- the painting's far end, into the bar's dark (the ribbon's)
	rim = 0.15,
	dealerW = 216,
	dealerH = 48,
	dealerStep = 22,
	dealerFade = "gold",
	glowW = 1.4,
	glowH = 2.6,
	glow = 0.55,
	filterH = 42,
	filterW = 80,
	-- The shades on the game, how see-through (0 solid), and how far they
	-- are drawn past the room on every side.
	shadeTop = 0.5,
	shadeFoot = 0.4,
	shadeSide = 0.4,
	over = 400,
}
local SCENE_FADE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

type Rect = { x: number, y: number, w: number, h: number }

function CarsBand.build(gui: ScreenGui, ctx: Types.Ctx, look: string): Types.View
	local s, room = Theme.fit(false, ctx.screen)
	local block = look == "block"
	local tabsOn = CarsDesk.tabs()
	local lift = Theme.raisedLift

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	local scene = Make.frame(root, "Scene")
	scene.Size = UDim2.fromScale(1, 1)
	scene.ZIndex = 1
	local ui = Make.frame(root, "UI")
	ui.Size = UDim2.fromScale(1, 1)
	ui.ZIndex = 2

	----------------------------------------------------------------
	-- The top: the name and the cash, level with Roblox's buttons, and
	-- BACK under Roblox's button, as the ribbon has them.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(false)
	local bodyY = 8
	local middle = 8 + math.floor(rowH / 2)
	local titleX = K.margin
	local up = Chrome.rowMiddle(gui, s)
	if up and ctx.rowX then
		middle = up
		titleX = Chrome.pageTitleX(gui, s, 0)
	else
		bodyY = 8 + rowH + 12
	end
	local titleKey = (if ctx.titleKey then ctx.titleKey() else nil) or "cars.title"
	local head = Chrome.pageTitle(ui, titleKey, "garage")
	head.Position = UDim2.fromOffset(titleX, middle)
	local cash = Chrome.cash(ui, false, false, room.X, middle)
	CarsDesk.chip(ui, room, middle)
	local back = Chrome.back(ui, titleKey, false, false, room, nil, function()
		if ctx.busy() then
			return
		end
		if ctx.back and ctx.back() then
			return
		end
		ctx.act.leave()
	end)
	back.AnchorPoint = Vector2.new(0, 0)
	back.Position = UDim2.fromOffset(K.margin, bodyY + 4)

	----------------------------------------------------------------
	-- Where the pieces stand.
	----------------------------------------------------------------
	local bodyH = room.Y - bodyY
	local foot = room.Y - K.foot
	local heroRect: Rect -- the painting
	local list: Rect -- the cards' window
	local cardW, cardH = 0, 0
	local across = 1
	local shift = 0 -- how far the upper row stands along the slant
	if block then
		cardH = math.clamp(math.floor(bodyH * K.cardShare), K.cardMin, K.cardMax)
		local bandH = 2 * cardH + K.rowGap
		local bandY = foot - bandH
		local heroW = math.clamp(math.floor(room.X * K.heroShare), K.heroMin, K.heroMax)
		local heroX = room.X - K.margin - heroW
		-- The painting over the buttons' row.
		local picH = bandH - K.gap - K.actionH - lift
		heroRect = { x = heroX, y = bandY, w = heroW, h = picH }
		-- The rows end short of the block's slanted side where it is
		-- nearest, at the band's foot.
		local listRight = heroX - math.floor(SLOPE * (bandH - picH)) - K.gap - 6
		list = { x = K.margin - 3, y = bandY - 3, w = listRight - K.margin + 3, h = bandH + 6 + K.scroll + 6 }
		shift = math.floor(SLOPE * (cardH + K.rowGap) + 0.5)
		-- Whole cards across what is left: one more, narrowed, where they
		-- stay wide enough; else the natural count, widened to fill.
		local lean = Make.lean(cardH)
		local nest = lean - K.cardGap
		local avail = list.w - 6 - shift
		local natural = math.floor(cardH * K.cardAspect)
		local n = math.max(math.floor((avail + nest) / (natural - nest)), 1)
		local narrowed = math.floor((avail + n * nest) / (n + 1))
		if narrowed >= cardH * K.aspectMin then
			across = n + 1
			cardW = narrowed
		else
			across = n
			cardW = math.floor((avail + (n - 1) * nest) / n)
		end
	else
		local colW = math.clamp(math.floor(room.X * K.colShare), K.colMin, K.colMax)
		local colX = room.X - K.margin - colW
		local top = bodyY + 10
		list = { x = colX, y = top, w = colW, h = foot - top }
		local barH = math.clamp(math.floor(bodyH * K.barShare), K.barMin, K.barMax)
		local barRight = colX - K.gap - 6
		local barW = math.min(barRight - K.margin, K.barLong)
		heroRect = { x = barRight - barW, y = foot - barH, w = barW, h = barH }
		across = 2
		local gridW = colW - K.scroll - 4
		cardH = math.floor(gridW / across / K.cardAspect)
		for _ = 1, 2 do
			local lean = Make.lean(cardH)
			cardW = math.floor((gridW - 6 + (across - 1) * (lean - K.cardGap)) / across)
			cardH = math.floor(cardW / K.cardAspect)
		end
	end
	local cardLean = Make.lean(cardH)

	----------------------------------------------------------------
	-- The shades on the game: behind the top row, under the pieces at
	-- the foot, and (the corner) behind the cards' column.
	----------------------------------------------------------------
	local sceneParts: { GuiObject } = {}
	local function shade(name: string, at: Rect, rotation: number, from: number, to: number)
		local f = Make.frame(scene, name, Theme.color.ground, 0)
		f.Position = UDim2.fromOffset(at.x, at.y)
		f.Size = UDim2.fromOffset(at.w, at.h)
		local g = Instance.new("UIGradient")
		g.Rotation = rotation
		g.Transparency = NumberSequence.new(from, to)
		g.Parent = f
		table.insert(sceneParts, f)
	end
	local wide = room.X + 2 * K.over
	shade("TopBand", { x = -K.over, y = -K.over, w = wide, h = K.over + math.max(bodyY - 5, 0) }, 90, K.shadeTop, 1)
	local shadeY = heroRect.y - math.floor(heroRect.h * 0.6)
	shade("FootShade", { x = -K.over, y = shadeY, w = wide, h = room.Y + K.over - shadeY }, 90, 1, K.shadeFoot)
	if not block then
		local x = list.x - math.floor(list.w * 0.35)
		shade("SideShade", { x = x, y = -K.over, w = room.X + K.over - x, h = room.Y + 2 * K.over }, 0, 1, K.shadeSide)
	end

	----------------------------------------------------------------
	-- The car picked: the ribbon's painting, as a block or as its bar.
	----------------------------------------------------------------
	local hw, hh = heroRect.w, heroRect.h
	local lean = Make.lean(hh)
	local hero = Make.frame(ui, "Hero")
	hero.Position = UDim2.fromOffset(heroRect.x, heroRect.y)
	hero.Size = UDim2.fromOffset(hw, hh)
	local pane = Make.card(hero, "Pane", hh, Theme.color.panelHi, 0.03)
	pane.Size = UDim2.fromScale(1, 1)
	Make.solid(pane)
	do
		-- The painting at the piece's height, cut to its slant on the near
		-- side, fading into the pane's dark at the far side (as the ribbon).
		local art = Make.art.carsRibbonSize
		local whole = hh * art.X / art.Y
		local shownW = math.min(math.floor(whole), hw - lean)
		local ribbon = Make.image(hero, "Ribbon", Make.art.carsRibbon)
		ribbon.Size = UDim2.fromOffset(shownW, hh)
		ribbon.ImageRectSize = Vector2.new(math.floor(art.X * shownW / whole), art.Y)
		local ribbonFade = Instance.new("UIGradient")
		ribbonFade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1 - K.fade, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		ribbonFade.Parent = ribbon
	end
	local paneEdge = Make.card(hero, "Edge", hh, Theme.color.gold, 0, true)
	paneEdge.Size = UDim2.fromScale(1, 1)
	local rim = Make.frame(hero, "Rim", Theme.color.gold, 0)
	rim.Position = UDim2.fromOffset(lean + 6, 0)
	rim.Size = UDim2.fromOffset(hw - lean - 12, 1)
	local rimFade = Instance.new("UIGradient")
	rimFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.12, K.rim),
		NumberSequenceKeypoint.new(0.7, K.rim),
		NumberSequenceKeypoint.new(1, 1),
	})
	rimFade.Parent = rim

	local stage = Make.frame(hero, "Stage")
	stage.AnchorPoint = Vector2.new(0.5, 1)
	stage.ZIndex = 3
	local name = Make.text(hero, "Name", "", Theme.type.hero)
	name.TextXAlignment = Enum.TextXAlignment.Left
	name.TextScaled = true
	name.ZIndex = 4
	local nameCap = Instance.new("UITextSizeConstraint")
	nameCap.MinTextSize = 16
	nameCap.Parent = name
	-- What the car is to you: IN USE, or its price.
	local chipH = K.chipH
	local chipLean = Make.lean(chipH)
	local state = Make.frame(hero, "State")
	state.AutomaticSize = Enum.AutomaticSize.X
	state.Size = UDim2.fromOffset(0, chipH)
	state.ZIndex = 4
	local stateBack = Make.slant(state, "Back", chipH, Theme.color.block, 0, true)
	stateBack.Size = UDim2.fromScale(1, 1)
	local stateRow = Make.frame(state, "Row")
	stateRow.AutomaticSize = Enum.AutomaticSize.X
	stateRow.Size = UDim2.fromOffset(0, chipH)
	Make.pad(stateRow, 0, chipLean + 7, 0, chipLean + 5)
	Make.list(stateRow, false, 5)
	local stateCoin = Make.image(stateRow, "Coin", Make.art.coin)
	stateCoin.LayoutOrder = 1
	stateCoin.Size = UDim2.fromOffset(math.floor(chipH * 0.62), math.floor(chipH * 0.62))
	stateCoin.Visible = false
	local stateText = Make.text(stateRow, "Text", "", Theme.type.label)
	stateText.LayoutOrder = 2
	stateText.TextSize = math.floor(chipH * 0.62)
	stateText.AutomaticSize = Enum.AutomaticSize.X
	stateText.Size = UDim2.fromOffset(0, chipH)
	stateText.TextTruncate = Enum.TextTruncate.None

	-- The three buttons' boxes, in the room's pixels: the star, CUSTOMIZE,
	-- the action, in reading order, their slanted sides nested.
	local carFoot = math.floor(hh * K.carFoot)
	local actionH: number
	local starBox: Rect, customBox: Rect, actionBox: Rect
	if block then
		local carW = math.min(math.floor(hh * K.blockCar), hw - 2 * lean)
		stage.Position = UDim2.fromOffset(math.floor(hw * K.blockCarAt), carFoot)
		stage.Size = UDim2.fromOffset(carW, carFoot - 8)
		local nameX = lean + 12
		name.Position = UDim2.fromOffset(nameX, 10)
		name.Size = UDim2.fromOffset(math.floor(hw * 0.4), K.blockName)
		nameCap.MaxTextSize = K.blockName
		state.Position = UDim2.fromOffset(nameX - math.floor(SLOPE * (K.blockName + 4)), 10 + K.blockName + 4)
		-- The row under the painting, its ends on the block's slanted sides
		-- carried down.
		actionH = K.actionH
		local al = Make.lean(actionH)
		local rowY = heroRect.y + hh + K.gap
		local down = math.floor(SLOPE * (K.gap + lift))
		local x0 = heroRect.x - down - al
		local x1 = heroRect.x + hw - lean - down
		local starW = actionH + al
		local each = math.floor((x1 - x0 - starW + 2 * al - 2 * K.cardGap) / 2)
		starBox = { x = x0, y = rowY + lift, w = starW, h = actionH }
		customBox = { x = x0 + starW - al + K.cardGap, y = rowY + lift, w = each, h = actionH }
		actionBox = { x = x1 - each, y = rowY + lift, w = each, h = actionH }
	else
		local carW = math.floor(hh * K.barCar)
		local carX = lean + math.floor(hh * 0.1) + math.floor(carW / 2)
		stage.Position = UDim2.fromOffset(carX, carFoot)
		stage.Size = UDim2.fromOffset(carW, carFoot - 4)
		actionH = math.max(52, math.floor(hh * 0.66))
		local actionW = math.clamp(math.floor(hh * 2.2), 190, 240)
		local al = Make.lean(actionH)
		local ay = math.floor((hh - actionH + lift) / 2)
		local ax = math.floor(hw - lean * (ay / hh) - math.floor(hh * 0.12) - actionW)
		local step = actionW - al + K.cardGap
		local starW = actionH + al
		actionBox = { x = heroRect.x + ax, y = heroRect.y + ay, w = actionW, h = actionH }
		customBox = { x = actionBox.x - step, y = actionBox.y, w = actionW, h = actionH }
		starBox = { x = customBox.x - (starW - al + K.cardGap), y = actionBox.y, w = starW, h = actionH }
		local nameX = carX + math.floor(carW / 2) + 6
		local nameS = math.clamp(math.floor(hh * 0.42), 26, 46)
		local nameY = math.floor(hh * 0.09)
		name.Position = UDim2.fromOffset(nameX, nameY)
		name.Size = UDim2.fromOffset(math.max(starBox.x - heroRect.x - 10 - nameX, 60), nameS)
		nameCap.MaxTextSize = nameS
		state.Position = UDim2.fromOffset(nameX, nameY + nameS + 2)
	end

	local actions = Make.frame(ui, "Actions")
	actions.ZIndex = 5
	local starButton = Button.new(actions, {
		text = "☆",
		kind = "light",
		width = starBox.w,
		height = starBox.h,
		style = { font = Theme.type.title.font, size = math.floor(starBox.h * 0.56) },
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
	starButton.root.Position = UDim2.fromOffset(starBox.x, starBox.y)
	local actionStyle: Theme.TextStyle = { font = Theme.type.button.font, size = math.floor(actionH * 0.44) }
	local custom: Button.Button? = nil
	local go = ctx.act.customize
	if go then
		local b = Button.new(actions, {
			text = Loc.t("cars.customize"),
			kind = "light",
			width = customBox.w,
			height = customBox.h,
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
		b.root.Position = UDim2.fromOffset(customBox.x, customBox.y)
		custom = b
	end
	local action = Button.new(actions, {
		text = "",
		kind = "primary",
		width = actionBox.w,
		height = actionBox.h,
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
	action.root.Position = UDim2.fromOffset(actionBox.x, actionBox.y)

	----------------------------------------------------------------
	-- The filters (while they are kept: CarsDesk.tabs) and DEALERSHIP, a
	-- step over the far end of the car picked, as the ribbon's.
	----------------------------------------------------------------
	local farX = heroRect.x + hw
	local overY = heroRect.y - K.gap
	local filters: TabBar.Bar? = nil
	if tabsOn then
		local f = TabBar.new(ui, {
			vertical = false,
			slant = true,
			round = true,
			width = K.filterW,
			height = K.filterH,
			gap = -(Make.lean(K.filterH) - 3),
			style = { font = Theme.type.label.font, size = math.floor(K.filterH * 0.46) },
			rtl = false,
			onPick = function(id: string)
				if not ctx.busy() then
					ctx.act.view(id)
				end
			end,
		})
		f.root.Name = "Filters"
		f.root.ZIndex = 5
		local tabs: { TabBar.Tab } = {}
		for _, d in ctx.views() do
			table.insert(tabs, { id = d.id, label = if d.star then "★" else Loc.t("cars.filter." .. d.id, nil, d.label) })
		end
		f.set(tabs)
		if block then
			-- Over the cards they sort, from the upper row's near end; the
			-- car picked stands up out of its block's far end, as it stands
			-- out of the ribbon's bar.
			f.root.Position = UDim2.fromOffset(list.x + 3 + shift, heroRect.y - K.gap - K.filterH)
		else
			-- Over the cards they sort.
			f.root.Position = UDim2.fromOffset(list.x + list.w - f.root.Size.X.Offset, list.y)
			list = { x = list.x, y = list.y + K.filterH + K.gap, w = list.w, h = list.h - K.filterH - K.gap }
		end
		filters = f
	end
	local function toDealer()
		if ctx.busy() then
			return
		end
		for _, e in ctx.entries() do
			if e.key == PLUS then
				ctx.act.entry(e)
				return
			end
		end
	end
	local dealerTone = Fade.named(K.dealerFade)
	local dealerTop = overY - K.dealerH
	-- The block's: over the far end of the cards, where more cars are got;
	-- over its own far end the car picked stands up into it.
	local dealerX = if block then list.x + list.w - K.dealerW else farX - K.dealerW
	local dealerGlow = Make.image(ui, "DealerGlow", Make.art.glow, dealerTone.top, K.glow)
	dealerGlow.AnchorPoint = Vector2.new(0.5, 0.5)
	dealerGlow.Position = UDim2.fromOffset(dealerX + math.floor(K.dealerW / 2), dealerTop + math.floor(K.dealerH / 2))
	dealerGlow.Size = UDim2.fromOffset(math.floor(K.dealerW * K.glowW), math.floor(K.dealerH * K.glowH))
	dealerGlow.ZIndex = 4
	local dealer = Button.new(ui, {
		text = "+  " .. Loc.t("cars.dealer", nil, "DEALERSHIP"),
		kind = "primary",
		width = K.dealerW,
		height = K.dealerH - lift,
		style = { font = Theme.type.button.font, size = math.floor((K.dealerH - lift) * 0.52) },
		round = true,
		raised = true,
		tone = dealerTone,
		onActivated = toDealer,
	})
	dealer.root.Name = "Dealer"
	dealer.root.ZIndex = 5
	dealer.root.Position = UDim2.fromOffset(dealerX, dealerTop + lift)

	----------------------------------------------------------------
	-- The cards: two rows that scroll sideways (block), or two across
	-- that scroll down (corner).
	----------------------------------------------------------------
	local listBox = Make.frame(ui, "List")
	listBox.Position = UDim2.fromOffset(list.x, list.y)
	listBox.Size = UDim2.fromOffset(list.w, list.h)
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Grid"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Size = UDim2.fromScale(1, 1)
	strip.ScrollingDirection = if block then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y
	strip.AutomaticCanvasSize = if block then Enum.AutomaticSize.X else Enum.AutomaticSize.Y
	strip.CanvasSize = UDim2.new()
	strip.ScrollBarThickness = K.scroll
	strip.ScrollBarImageColor3 = Theme.color.text
	strip.ScrollBarImageTransparency = 0.6
	-- A click between two cards is not a click outside the menu.
	Make.solid(strip)
	strip.Parent = listBox
	local cards = Make.frame(strip, "Cards")
	local rowTop: Frame? = nil
	local rowFoot: Frame? = nil
	if block then
		cards.AutomaticSize = Enum.AutomaticSize.X
		cards.Size = UDim2.fromOffset(0, 2 * cardH + K.rowGap + 6)
		local function row(rowName: string, x: number, y: number): Frame
			local r = Make.frame(cards, rowName)
			r.AutomaticSize = Enum.AutomaticSize.X
			r.Position = UDim2.fromOffset(x, y)
			r.Size = UDim2.fromOffset(0, cardH)
			Make.list(r, false, K.cardGap - cardLean).VerticalAlignment = Enum.VerticalAlignment.Top
			Make.pad(r, 0, 3, 0, 0)
			return r
		end
		rowTop = row("RowTop", 3 + shift, 3)
		rowFoot = row("RowFoot", 3, 3 + cardH + K.rowGap)
	else
		cards.AutomaticSize = Enum.AutomaticSize.Y
		cards.Size = UDim2.fromOffset(list.w - K.scroll - 4, 0)
		Make.pad(cards, 3, 3, 3, 3)
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(cardW, cardH)
		grid.CellPadding = UDim2.fromOffset(K.cardGap - cardLean, K.rowGap)
		grid.FillDirectionMaxCells = across
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = cards
	end
	local note = Make.text(listBox, "Note", "", Theme.type.body, Theme.color.text)
	note.Position = UDim2.fromOffset(0, if block then cardH else 40)
	note.Size = UDim2.fromOffset(list.w, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	-- The block's rows run on past the window's ends under a dusk shadow
	-- (the ribbon's), shown at an end there is more beyond.
	if block then
		local w = math.floor(cardW * 0.5)
		local function endShade(shadeName: string, right: boolean): Frame
			local f = Make.frame(listBox, shadeName, Theme.color.ground, 0)
			f.ZIndex = 2
			f.Visible = false
			f.Position = UDim2.fromOffset(if right then list.w - w else 0, 0)
			f.Size = UDim2.fromOffset(w, 2 * cardH + K.rowGap + 6)
			local g = Instance.new("UIGradient")
			g.Rotation = if right then 0 else 180
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.6),
				NumberSequenceKeypoint.new(1, 0.35),
			})
			g.Parent = f
			return f
		end
		local l, r = endShade("ShadeStart", false), endShade("ShadeEnd", true)
		local function ends()
			local more = math.max(strip.AbsoluteCanvasSize.X - strip.AbsoluteWindowSize.X, 0)
			local pos = strip.CanvasPosition.X
			l.Visible = more > 1 and pos > 1
			r.Visible = more > 1 and pos < more - 1
		end
		strip:GetPropertyChangedSignal("CanvasPosition"):Connect(ends)
		strip:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(ends)
		strip:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(ends)
		ends()
	end

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: CarCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	local sighted: string? = nil
	-- How many cards a row holds: the keys' up and down step by it.
	local perRow = across

	local function fill()
		local holders: { Frame } = { cards }
		if rowTop and rowFoot then
			holders = { rowTop, rowFoot }
		end
		for _, holder in holders do
			for _, c in holder:GetChildren() do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		sighted = nil
		strip.CanvasPosition = Vector2.zero
		local entries = ctx.entries()
		-- The block: one row along the foot while every car fits in it;
		-- past that two rows, the upper first, as long as each other.
		local top, low = rowTop, rowFoot
		local two = false
		if top and low then
			two = #entries > across
			perRow = if two then math.max(across, math.ceil(#entries / 2)) else math.max(#entries, 1)
		end
		for i, e in entries do
			local isPlus = e.key == PLUS
			local parent: Instance = cards
			if top and low then
				parent = if two and i <= perRow then top else low
			end
			local card = CarCard.new(parent, {
				width = if isPlus and block then CarCard.plusWidth(cardH) else cardW,
				height = cardH,
				name = e.name,
				image = e.image,
				rtl = false,
				plus = isPlus,
				pool = true,
				round = true,
				desk = true,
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

	-- Scrolls the cards until the card is in sight.
	local function reveal(item: Shown, instant: boolean?)
		local c = item.card.root
		local to: Vector2? = nil
		if block then
			local at = c.AbsolutePosition.X - strip.AbsolutePosition.X + strip.CanvasPosition.X
			local w = c.AbsoluteSize.X
			local win = strip.AbsoluteSize.X
			local pos = strip.CanvasPosition.X
			local edge = cardW * 0.5 * s
			if at < pos + edge then
				to = Vector2.new(math.max(at - edge, 0), 0)
			elseif at + w > pos + win - edge then
				to = Vector2.new(at + w - win + edge, 0)
			end
		else
			local at = c.AbsolutePosition.Y - strip.AbsolutePosition.Y + strip.CanvasPosition.Y
			local h = c.AbsoluteSize.Y
			local win = strip.AbsoluteSize.Y
			local pos = strip.CanvasPosition.Y
			if at < pos then
				to = Vector2.new(0, math.max(at - 6, 0))
			elseif at + h > pos + win then
				to = Vector2.new(0, at + h - win + 6)
			end
		end
		if to then
			if instant then
				strip.CanvasPosition = to
			else
				Motion.play(strip, Theme.motion.panel, { CanvasPosition = to })
			end
		end
	end

	local function refresh()
		if filters then
			filters.pick(ctx.view())
		end
		local n = ctx.note()
		note.Text = n or ""
		note.Visible = n ~= nil
		local dealerOn = false
		for _, e in ctx.entries() do
			if e.key == PLUS then
				dealerOn = true
				break
			end
		end
		dealer.root.Visible = dealerOn
		dealerGlow.Visible = dealerOn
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
				owned = st.kind ~= "price" and item.entry.key ~= PLUS,
				starred = st.starred,
			})
			if st.chosen then
				chosen = item
			end
		end
		if chosen and sighted ~= chosen.entry.key then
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
		local starred = if ctx.starred then ctx.starred() else nil
		starButton.root.Visible = has and starred ~= nil
		starButton.setText(if starred then "★" else "☆")

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
		if a == "buy" then
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
			state.Visible = has
			stateBack.ImageColor3 = Theme.color.block
			stateCoin.Visible = true
			stateText.Text = Make.money(f.price)
			stateText.TextColor3 = Theme.color.gold
		else
			action.setEnabled(a == "drive")
			action.setText(f.label or Loc.t("action.drive"))
			-- IN USE on a light chip; a car you own and are not in says
			-- nothing (as the ribbon).
			local info = if ctx.info then ctx.info() else nil
			local owned = info ~= nil and string.sub(info, 1, 3) == "✓"
			state.Visible = has and info ~= nil and not owned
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
			local goal = if on then 0 else 1
			if instant or Motion.calm() then
				o.BackgroundTransparency = goal
			else
				TweenService:Create(o, SCENE_FADE, { BackgroundTransparency = goal }):Play()
			end
		end
	end

	local function intro(switch: boolean)
		if switch then
			return
		end
		sceneTo(false, true)
		sceneTo(true, false)
		Motion.arrive(head, Vector2.new(0, -Theme.slide))
		Motion.arrive(back, Vector2.new(0, -Theme.slide))
		Motion.arrive(hero, Vector2.new(0, Theme.slide * 0.5))
		Motion.arrive(actions, Vector2.new(0, Theme.slide * 0.5))
		Motion.arrive(listBox, if block then Vector2.new(0, Theme.slide) else Vector2.new(Theme.slide, 0))
	end

	local function outro(): number
		if Motion.calm() then
			return 0
		end
		-- The pieces fade as one, in a group that reaches up over the top
		-- row (the name and the cash stand above the gui's own top).
		local over = 100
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
		cols = function(): number
			return perRow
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

return CarsBand
