--!strict
-- MY CARS on a PC, two more arrangements beside the ribbon (UI/Screens/Cars):
-- the owner, 2026-12-17, of MY CARS on a PC: "reimagine possibly a better
-- layout for pc if you see one fit. you can make a couple". The ribbon was
-- chosen on a phone: one row of cards along the foot that a mouse must drag
-- sideways, and a long bar with an empty middle. Both of these show more
-- cars at once in a grid a mouse wheel scrolls.
--
--   page   a page in the middle of the room, standing where the store's and
--          Settings' stand (Store.place): on its near side a panel with the
--          filters, DEALERSHIP and every car in a grid three across; on its
--          far side a panel with the car picked, painted large, its name,
--          what it is to you, the star, CUSTOMIZE and the one action; the ✕
--          beside its top corner, as the store's
--   side   the game left in sight: a tall panel down the screen's far side
--          with the filters, the cars two across and DEALERSHIP at its foot;
--          the car picked on a short bar in the near bottom corner, with its
--          name, the star, CUSTOMIZE and the action; BACK under Roblox's
--          button, as the ribbon has it
--
-- Which is shown: the LocalPlayer attribute `CarsDesk` ("page", "side";
-- anything else the ribbon), stepped by the LAYOUT chip in the top row
-- (CarsDesk.chip), which the ribbon draws on a PC too. Until the owner
-- picks. Not mirrored for a right-to-left language yet.
local Players = game:GetService("Players")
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
local Panel = require(Components:WaitForChild("Panel"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Client = UI.Parent
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local Store = require(script.Parent:WaitForChild("Store"))

local CarsDesk = {}

CarsDesk.ATTRIBUTE = "CarsDesk"
-- The chip's order; the first is the ribbon.
-- "block" and "corner" are UI/Screens/CarsBand's, made of the ribbon's pieces.
CarsDesk.LOOKS = { "ribbon", "block", "corner", "page", "side" }
-- The filter tabs (ALL, RWD, FWD, AWD, the starred): the owner, 2026-12-17,
-- "tentitvaely im thinking about removing the sorter, fwd,rwd awd". While
-- this LocalPlayer attribute says "off" a PC's MY CARS is drawn without them
-- and shows every car (Menu/Cars); the TABS chip beside LAYOUT turns it.
CarsDesk.TABS = "CarsTabs"

-- The + entry's key (Cars.PLUS; Cars requires this module, so it is said
-- again here).
local PLUS = "+dealer"

-- Reference pixels but where a share is named.
local K = {
	margin = 28,
	pad = 16, -- inside a panel
	gap = 14, -- between two panels
	filterH = 40,
	filterW = 74,
	cardAspect = 285 / 150, -- a card's width for its height (the ribbon's)
	cardGap = 8, -- between two cards' slanted sides
	rowGap = 10, -- between two rows of cards
	scroll = 4, -- the grid's scroll bar
	dealerW = 190,
	dealerFade = "gold",
	-- The page.
	listShare = 0.6, -- the cars' panel, of the page's width
	across = 3,
	carFoot = 0.47, -- the line the car picked stands on, down its panel
	carWide = 2.25, -- its width at most, for that height
	name = 40,
	chipH = 30,
	actionH = 56,
	secondH = 48,
	-- The side.
	sideW = 0.31, -- the panel's width, of the room's
	sideMin = 430,
	sideMax = 560,
	sideAcross = 2,
	barH = 96,
	barMax = 1040,
	barFoot = 26, -- from the bar to the screen's foot
	barCar = 2.6, -- the car's width for the bar's height
	barAction = 196,
	barActionH = 60,
}

type Rect = { x: number, y: number, w: number, h: number }

function CarsDesk.look(): string
	local v = Players.LocalPlayer:GetAttribute(CarsDesk.ATTRIBUTE)
	return if type(v) == "string" and table.find(CarsDesk.LOOKS, v) then v else "ribbon"
end

function CarsDesk.tabs(): boolean
	return Players.LocalPlayer:GetAttribute(CarsDesk.TABS) ~= "off"
end

-- The LAYOUT chip, in the top row left of the cash (`middle`: the row's).
function CarsDesk.chip(parent: GuiObject, room: Vector2, middle: number)
	local now = table.find(CarsDesk.LOOKS, CarsDesk.look()) or 1
	local function chip(name: string, x: number, w: number, text: string, onActivated: () -> ())
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.AnchorPoint = Vector2.new(1, 0.5)
		b.Position = UDim2.fromOffset(x, middle)
		b.Size = UDim2.fromOffset(w, 32)
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = 0.1
		b.BorderSizePixel = 0
		b.FontFace = Theme.type.label.font
		b.TextSize = 16
		b.TextColor3 = Theme.color.text
		b.Text = text
		b.ZIndex = 30
		Make.corner(b, Theme.radius.md)
		Make.solid(b)
		b.Parent = parent
		b.Activated:Connect(onActivated)
	end
	chip("LayoutChip", room.X - 250, 150, `LAYOUT  {now}/{#CarsDesk.LOOKS}`, function()
		local nextLook = CarsDesk.LOOKS[now % #CarsDesk.LOOKS + 1]
		Players.LocalPlayer:SetAttribute(CarsDesk.ATTRIBUTE, nextLook)
	end)
	local tabs = CarsDesk.tabs()
	chip("TabsChip", room.X - 250 - 158, 120, if tabs then "TABS  ON" else "TABS  OFF", function()
		Players.LocalPlayer:SetAttribute(CarsDesk.TABS, if tabs then "off" else "on")
	end)
end

function CarsDesk.build(gui: ScreenGui, ctx: Types.Ctx, look: string): Types.View
	local s, room = Theme.fit(false, ctx.screen)
	local page = look == "page"

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	local ui = Make.frame(root, "UI")
	ui.Size = UDim2.fromScale(1, 1)
	ui.ZIndex = 2

	----------------------------------------------------------------
	-- The top: the name and the cash, level with Roblox's buttons.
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
	local function leave()
		if ctx.busy() then
			return
		end
		if ctx.back and ctx.back() then
			return
		end
		ctx.act.leave()
	end

	----------------------------------------------------------------
	-- Where the pieces stand.
	----------------------------------------------------------------
	local list: Rect -- the cars' panel
	local across: number
	local hero: Frame -- the car picked: a panel (page) or a bar (side)
	local heroRect: Rect
	local back: GuiObject
	if page then
		local at = Store.place(gui, ctx, s, room)
		local w = math.floor(at.frameW * at.page)
		local top = bodyY + 6
		local foot = room.Y - 30
		if at.joined then
			top = math.floor(Store.tabsTop(at) + 0.5)
			foot = math.floor((Store.backLine(at)))
		end
		local x0 = math.floor(at.x - w / 2)
		local listW = math.floor((w - K.gap) * K.listShare)
		list = { x = x0, y = top, w = listW, h = foot - top }
		heroRect = { x = x0 + listW + K.gap, y = top, w = w - K.gap - listW, h = foot - top }
		across = K.across
		hero = Panel.new(ui, "Hero", { radius = Theme.radius.md })
		back = Chrome.close(ui, false, room, Vector2.new(x0 + w, top), leave)
	else
		local w = math.clamp(math.floor(room.X * K.sideW), K.sideMin, K.sideMax)
		local top = bodyY + 6
		list = { x = room.X - K.margin - w, y = top, w = w, h = room.Y - top - K.barFoot }
		local barW = math.min(list.x - K.gap - K.margin, K.barMax)
		heroRect = { x = K.margin, y = room.Y - K.barFoot - K.barH, w = barW, h = K.barH }
		across = K.sideAcross
		hero = Make.frame(ui, "Hero")
		local b = Chrome.back(ui, titleKey, false, false, room, nil, leave)
		b.AnchorPoint = Vector2.new(0, 0)
		b.Position = UDim2.fromOffset(K.margin, bodyY + 4)
		back = b
	end
	hero.Position = UDim2.fromOffset(heroRect.x, heroRect.y)
	hero.Size = UDim2.fromOffset(heroRect.w, heroRect.h)

	----------------------------------------------------------------
	-- The cars' panel: the filters, DEALERSHIP, the grid.
	----------------------------------------------------------------
	local panel = Panel.new(ui, "List", { radius = Theme.radius.md })
	panel.Position = UDim2.fromOffset(list.x, list.y)
	panel.Size = UDim2.fromOffset(list.w, list.h)
	local innerW = list.w - 2 * K.pad

	local filters = TabBar.new(panel, {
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
	filters.root.Name = "Filters"
	local filterTabs: { TabBar.Tab } = {}
	for _, d in ctx.views() do
		table.insert(filterTabs, { id = d.id, label = if d.star then "★" else Loc.t("cars.filter." .. d.id, nil, d.label) })
	end
	filters.set(filterTabs)
	filters.root.Position = UDim2.fromOffset(K.pad, K.pad)
	local tabsOn = CarsDesk.tabs()
	filters.root.Visible = tabsOn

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
	-- DEALERSHIP: beside the filters on the page; along the panel's foot on
	-- the side, where the filters fill the panel's width.
	local lift = Theme.raisedLift
	local dealerH = K.filterH - lift
	local dealerW = if page then K.dealerW else innerW
	local gridTop = K.pad + K.filterH + 12
	local gridFoot = list.h - K.pad
	local dealerAt: Vector2
	if page then
		dealerAt = Vector2.new(list.w - K.pad - dealerW, K.pad + lift)
	else
		-- Without the filters the side's cards start at the panel's top.
		if not tabsOn then
			gridTop = K.pad
		end
		gridFoot -= K.filterH + 12
		dealerAt = Vector2.new(K.pad, list.h - K.pad - dealerH)
	end
	local dealer = Button.new(panel, {
		text = "+  " .. Loc.t("cars.dealer", nil, "DEALERSHIP"),
		kind = "primary",
		width = dealerW,
		height = dealerH,
		style = { font = Theme.type.button.font, size = math.floor(dealerH * 0.5) },
		straight = true,
		raised = true,
		tone = Fade.named(K.dealerFade),
		onActivated = toDealer,
	})
	dealer.root.Name = "Dealer"
	dealer.root.Position = UDim2.fromOffset(dealerAt.X, dealerAt.Y)

	-- The grid. A card's width from the panel's: the slanted sides nest.
	local gridW = innerW - K.scroll - 4
	local cardH = math.floor(gridW / across / K.cardAspect)
	local cardW = 0
	for _ = 1, 2 do
		local lean = Make.lean(cardH)
		cardW = math.floor((gridW - 6 + (across - 1) * (lean - K.cardGap)) / across)
		cardH = math.floor(cardW / K.cardAspect)
	end
	local cardLean = Make.lean(cardH)
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Grid"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Position = UDim2.fromOffset(K.pad, gridTop)
	strip.Size = UDim2.fromOffset(innerW, gridFoot - gridTop)
	strip.ScrollingDirection = Enum.ScrollingDirection.Y
	strip.AutomaticCanvasSize = Enum.AutomaticSize.Y
	strip.CanvasSize = UDim2.new()
	strip.ScrollBarThickness = K.scroll
	strip.ScrollBarImageColor3 = Theme.color.text
	strip.ScrollBarImageTransparency = 0.6
	Make.solid(strip)
	strip.Parent = panel
	local cards = Make.frame(strip, "Cards")
	cards.AutomaticSize = Enum.AutomaticSize.Y
	cards.Size = UDim2.fromOffset(gridW, 0)
	Make.pad(cards, 3, 3, 3, 3)
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(cardW, cardH)
	grid.CellPadding = UDim2.fromOffset(K.cardGap - cardLean, K.rowGap)
	grid.FillDirectionMaxCells = across
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = cards
	local note = Make.text(panel, "Note", "", Theme.type.body, Theme.color.text)
	note.Position = UDim2.fromOffset(K.pad, gridTop + 40)
	note.Size = UDim2.fromOffset(innerW, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	----------------------------------------------------------------
	-- The car picked.
	----------------------------------------------------------------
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

	-- The three buttons' boxes, then the buttons.
	local starBox: Rect, customBox: Rect, actionBox: Rect
	if page then
		local w = heroRect.w - 2 * K.pad
		local carFoot = math.floor(heroRect.h * K.carFoot)
		local carW = math.min(w - 2 * K.pad, math.floor((carFoot - K.pad) * K.carWide))
		stage.Position = UDim2.fromOffset(math.floor(heroRect.w / 2), carFoot)
		stage.Size = UDim2.fromOffset(carW, carFoot - K.pad)
		name.Position = UDim2.fromOffset(K.pad, carFoot + 16)
		name.Size = UDim2.fromOffset(w, K.name)
		nameCap.MaxTextSize = K.name
		state.Position = UDim2.fromOffset(K.pad, carFoot + 16 + K.name + 6)
		local actionY = heroRect.h - K.pad - K.actionH
		local secondY = actionY - lift - 10 - K.secondH
		actionBox = { x = K.pad, y = actionY, w = w, h = K.actionH }
		starBox = { x = K.pad, y = secondY, w = K.secondH + 12, h = K.secondH }
		customBox = { x = K.pad + starBox.w + 8, y = secondY, w = w - starBox.w - 8, h = K.secondH }
	else
		local h = heroRect.h
		local lean = Make.lean(h)
		local pane = Make.card(hero, "Pane", h, Theme.color.panelHi, 0.03)
		pane.Size = UDim2.fromScale(1, 1)
		Make.solid(pane)
		local edge = Make.card(hero, "Edge", h, Theme.color.gold, 0, true)
		edge.Size = UDim2.fromScale(1, 1)
		local carW = math.floor(h * K.barCar)
		local carFoot = math.floor(h * 0.82)
		local carX = lean + math.floor(h * 0.1) + math.floor(carW / 2)
		stage.Position = UDim2.fromOffset(carX, carFoot)
		stage.Size = UDim2.fromOffset(carW, carFoot - 4)
		local ah = K.barActionH
		local ay = math.floor((h - ah + lift) / 2)
		local al = Make.lean(ah)
		local ax = math.floor(heroRect.w - lean * (ay / h) - math.floor(h * 0.12) - K.barAction)
		local step = K.barAction - al + 8
		actionBox = { x = ax, y = ay, w = K.barAction, h = ah }
		customBox = { x = ax - step, y = ay, w = K.barAction, h = ah }
		local starW = ah + al
		starBox = { x = customBox.x - (starW - al + 8), y = ay, w = starW, h = ah }
		local nameX = carX + math.floor(carW / 2) + 6
		local nameS = 38
		name.Position = UDim2.fromOffset(nameX, math.floor(h * 0.09))
		name.Size = UDim2.fromOffset(math.max(starBox.x - 10 - nameX, 60), nameS)
		nameCap.MaxTextSize = nameS
		state.Position = UDim2.fromOffset(nameX, math.floor(h * 0.09) + nameS + 2)
	end

	local starButton = Button.new(hero, {
		text = "☆",
		kind = "light",
		width = starBox.w,
		height = starBox.h,
		style = { font = Theme.type.title.font, size = math.floor(starBox.h * 0.56) },
		round = true,
		straight = page,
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
	starButton.root.Position = UDim2.fromOffset(starBox.x, starBox.y)

	local custom: Button.Button? = nil
	local go = ctx.act.customize
	if go then
		local b = Button.new(hero, {
			text = Loc.t("cars.customize"),
			kind = "light",
			width = customBox.w,
			height = customBox.h,
			style = { font = Theme.type.button.font, size = math.floor(customBox.h * 0.44) },
			round = true,
			straight = page,
			raised = true,
			onActivated = function()
				if not ctx.busy() then
					go()
				end
			end,
		})
		b.root.Name = "Customize"
		b.root.ZIndex = 5
		b.root.Position = UDim2.fromOffset(customBox.x, customBox.y)
		custom = b
	end
	local action = Button.new(hero, {
		text = "",
		kind = "primary",
		width = actionBox.w,
		height = actionBox.h,
		style = { font = Theme.type.button.font, size = math.floor(actionBox.h * 0.44) },
		sound = "",
		round = true,
		straight = page,
		raised = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.ZIndex = 5
	action.root.Position = UDim2.fromOffset(actionBox.x, actionBox.y)

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: CarCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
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
			local card = CarCard.new(cards, {
				width = cardW,
				height = cardH,
				name = e.name,
				image = e.image,
				rtl = false,
				plus = e.key == PLUS,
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

	-- Scrolls the grid until the card is in sight.
	local function reveal(item: Shown, instant: boolean?)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - strip.AbsolutePosition.Y + strip.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = strip.AbsoluteSize.Y
		local pos = strip.CanvasPosition.Y
		local to: number? = nil
		if at < pos then
			to = math.max(at - 6, 0)
		elseif at + h > pos + win then
			to = at + h - win + 6
		end
		if to then
			if instant then
				strip.CanvasPosition = Vector2.new(0, to)
			else
				Motion.play(strip, Theme.motion.panel, { CanvasPosition = Vector2.new(0, to) })
			end
		end
	end

	local function refresh()
		filters.pick(ctx.view())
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

	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(head, Vector2.new(0, -Theme.slide))
		Motion.arrive(back, Vector2.new(0, -Theme.slide))
		Motion.arrive(panel, Vector2.new(if page then 0 else Theme.slide, if page then Theme.slide * 0.5 else 0))
		Motion.arrive(hero, Vector2.new(0, Theme.slide * 0.5))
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
		return Theme.motion.fade.seconds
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
			return across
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

return CarsDesk
