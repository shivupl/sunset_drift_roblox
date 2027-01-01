--!strict
-- MY CARS on a PC: a page (and a phone's second layout, below). The owner, 2026-12-17, of MY CARS on a PC:
-- "reimagine possibly a better layout for pc if you see one fit. you can make
-- a couple"; of all that were made they took this one without the filters
-- ("ok go with layout 2 with tabs off ... you can also shorten the whole
-- thing a bit"). The ribbon (UI/Screens/Cars) is a phone's.
--
-- The page stands in the middle of the room where the store's and Settings'
-- stand (Store.place), the whole of it drawn at K.size. On its near side a
-- panel with DEALERSHIP its whole width and under it every car in a grid
-- three across, the cards straight ("for 4- the bxes dont need to be
-- slanted") and without ticks. On its far side a panel with the car picked
-- on a sunset painted for it (Make.art.carsHead), its name, what it is to
-- you at the far end of the name's line, the star, CUSTOMIZE and the one
-- action; the sunset's dark runs on down behind them. The X beside its top
-- corner, as the store's. Nothing on it is slanted, and there are no filter
-- tabs: every car is shown.
--
-- Settled 2026-12-17 from what was tried on chips: of three panels for the
-- picked car the first ("i think right pannel 1/3 looks the best"), then
-- "finalize list 3 back 1": DEALERSHIP in the cars' panel its whole length,
-- and the sunset with the sun just set. Not mirrored for a right-to-left
-- language yet.
--
-- Since 2027-01-02 a phone can have it too (the owner: "for mobile - put both
-- the pc and mobile "my cars" main HUD menu on it and let me cycle between
-- them"; the LAYOUT chip, UI/Screens/Cars). There it is the same page in
-- PHONE's sizes: nearly the whole screen under the top row, its buttons a
-- finger's height, where the PC's own shrunk to fit had them about 26 px.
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
local Client = UI.Parent
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local Store = require(script.Parent:WaitForChild("Store"))

local CarsDesk = {}

-- The + entry's key (Cars.PLUS; Cars requires this module, so it is said
-- again here).
local PLUS = "+dealer"

-- Reference pixels but where a share is named.
local K = {
	margin = 28,
	-- The whole page, of the store's place (the owner, 2026-12-17: "you can
	-- also shorten the whole thing a bit"): every piece smaller together.
	size = 0.92,
	-- One step between everything on the page (the owner, 2026-12-17: "for
	-- 4, spacing etc can be improved"): a panel's inside, the two panels,
	-- the name and the buttons. Two cards and two buttons stand `near`
	-- apart, and DEALERSHIP stands `near` over its panel.
	pad = 16,
	near = 10,
	dealerH = 40, -- DEALERSHIP, its lift with it
	cardAspect = 285 / 150, -- a card's width for its height (the ribbon's)
	-- And at least: 1.6 (the ribbon's on a phone) left a cut fourth row
	-- under three with DEALERSHIP in the panel.
	cardAspectMin = 1.45,
	scroll = 4, -- the grid's scroll bar
	dealerFade = "gold",
	listShare = 0.6, -- the cars' panel, of the page's width
	across = 3,
	carWide = 2.25, -- the picked car's width at most, for its height
	-- The picked car's panel is laid from its foot up: the action, then the
	-- star and CUSTOMIZE, the name; the sunset (Make.art.carsHead) takes
	-- what is left over them, so there is no empty stretch at any window's
	-- shape.
	name = 36,
	chipH = 28,
	actionH = 56,
	secondH = 48,
	headFoot = 0.9, -- the line the car stands on, down the sunset
	-- The sunset's foot sinking into the panel, of its height (its own
	-- ground is near the panel's colour already).
	headSink = 0.34,
	-- Under the sunset its dark runs on down behind the name and the buttons
	-- and thins out to the panel's own glass by the panel's foot (the owner,
	-- 2026-12-17: "make the bottom part (the dark part) kind of stretch and
	-- transition down into the dark behind the buttons"); the sunset's foot
	-- was a line across the panel without it. `headRun`: how sheer it is
	-- where it starts and half way down.
	headRun = { 0, 0.45 },
}

-- What a phone's page has of its own (reference pixels at the phone's scale,
-- Theme.ref.phone); everything else is K's.
local PHONE = table.clone(K)
PHONE.size = 1
PHONE.pad = 10
PHONE.near = 8
PHONE.dealerH = 46 -- the lip with it: the face is 42, as BACK's
PHONE.listShare = 0.58
PHONE.name = 28
PHONE.chipH = 24
PHONE.actionH = 48
PHONE.secondH = 44
-- The page on a phone's screen: `side` is kept clear at both edges (the X
-- stands in it), `top` under the top row, `foot` over the screen's foot, and
-- it is never taller than `tall` of its width (a tablet).
local PHONE_PAGE = { side = 56, top = 6, foot = 10, tall = 0.62, close = 36 }

type Rect = { x: number, y: number, w: number, h: number }

function CarsDesk.build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local K = if touch then PHONE else K
	local s, room = Theme.fit(touch, ctx.screen)

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	local ui = Make.frame(root, "UI")
	ui.Size = UDim2.fromScale(1, 1)
	ui.ZIndex = 2

	----------------------------------------------------------------
	-- The top: the name and the cash, level with Roblox's buttons.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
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
	local cash = Chrome.cash(ui, touch, false, room.X, middle)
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
	-- Where the pieces stand: in `page`, the store's place drawn at K.size
	-- about its middle. DEALERSHIP over the cars' panel, the two panels
	-- under its line.
	----------------------------------------------------------------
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
	local dealerOn = false
	for _, e in ctx.entries() do
		if e.key == PLUS then
			dealerOn = true
			break
		end
	end
	local lift = Theme.raisedLift
	local list: Rect -- the cars' panel
	local heroRect: Rect -- the car picked
	local across = K.across
	local page = Make.frame(ui, "Page")
	local corner: Vector2 -- the picked car's panel's top far corner, in `ui`
	if touch then
		local w = math.floor(room.X - 2 * PHONE_PAGE.side)
		local top = bodyY + (if up then PHONE_PAGE.top - 8 else 0)
		local free = room.Y - PHONE_PAGE.foot - top
		local h = math.floor(math.min(free, w * PHONE_PAGE.tall))
		local x = math.floor((room.X - w) / 2)
		local y = math.floor(top + (free - h) / 2)
		page.Position = UDim2.fromOffset(x, y)
		page.Size = UDim2.fromOffset(w, h)
		local listW = math.floor((w - K.pad) * K.listShare)
		list = { x = 0, y = 0, w = listW, h = h }
		heroRect = { x = listW + K.pad, y = 0, w = w - K.pad - listW, h = h }
		corner = Vector2.new(x + w, y)
	else
		local at = Store.place(gui, ctx, s, room)
		local w = math.floor(at.frameW * at.page)
		local top = bodyY + 6
		local foot = room.Y - 30
		if at.joined then
			top = math.floor(Store.tabsTop(at) + 0.5)
			foot = math.floor((Store.backLine(at)))
		end
		-- Shorter than the store's place by the line DEALERSHIP had over
		-- the panels when it was tried there: the size the owner settled.
		local h = foot - top - K.dealerH - K.near
		page.AnchorPoint = Vector2.new(0.5, 0.5)
		page.Position = UDim2.fromOffset(at.x, math.floor((top + foot) / 2))
		page.Size = UDim2.fromOffset(w, h)
		Make.scale(page).Scale = K.size
		local y = 0
		local listW = math.floor((w - K.pad) * K.listShare)
		list = { x = 0, y = y, w = listW, h = h - y }
		heroRect = { x = listW + K.pad, y = y, w = w - K.pad - listW, h = h - y }
		corner = Vector2.new(
			math.floor(at.x + w * K.size / 2),
			math.floor((top + foot) / 2 - h * K.size / 2 + y * K.size)
		)
	end
	local hero = Panel.new(page, "Hero", { radius = Theme.radius.md })
	local back = Chrome.close(ui, touch, room, corner, leave, if touch then PHONE_PAGE.close else nil)
	hero.Position = UDim2.fromOffset(heroRect.x, heroRect.y)
	hero.Size = UDim2.fromOffset(heroRect.w, heroRect.h)

	----------------------------------------------------------------
	-- The cars' panel: the grid, and DEALERSHIP over its near corner.
	----------------------------------------------------------------
	local panel = Panel.new(page, "List", { radius = Theme.radius.md })
	panel.Position = UDim2.fromOffset(list.x, list.y)
	panel.Size = UDim2.fromOffset(list.w, list.h)
	local innerW = list.w - 2 * K.pad

	local dealerH = K.dealerH - lift
	local dealerW = innerW
	local dealer = Button.new(panel, {
		text = "+  " .. Loc.t("cars.dealer", nil, "DEALERSHIP"),
		kind = "primary",
		width = dealerW,
		height = dealerH,
		style = { font = Theme.type.button.font, size = math.floor(dealerH * 0.56) },
		straight = true,
		raised = true,
		tone = Fade.named(K.dealerFade),
		onActivated = toDealer,
	})
	dealer.root.Name = "Dealer"
	dealer.root.Position = UDim2.fromOffset(K.pad, K.pad + lift)
	dealer.root.Visible = dealerOn

	local gridTop = (if dealerOn then K.pad + K.dealerH + K.pad else K.pad) - 3
	local gridFoot = list.h - K.pad + 3

	-- The grid. The cards fill the panel's width (the scroll bar stands in
	-- the panel's edge), and as many whole
	-- rows as fit fill the panel to its foot: a card is made taller for it,
	-- down to `cardAspectMin`.
	local gridW = innerW + 6
	local gridH = gridFoot - gridTop
	local cardW = math.floor((innerW - (across - 1) * K.near) / across)
	local cardH = math.floor(cardW / K.cardAspect)
	do
		local rows = math.max(1, math.floor((gridH - 6 + K.near) / (cardH + K.near)))
		local fill = math.floor((gridH - 6 - (rows - 1) * K.near) / rows)
		cardH = math.clamp(fill, cardH, math.floor(cardW / K.cardAspectMin))
	end
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Grid"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Position = UDim2.fromOffset(K.pad - 3, gridTop)
	strip.Size = UDim2.fromOffset(gridW + K.scroll + 3, gridH)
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
	grid.CellPadding = UDim2.fromOffset(K.near, K.near)
	grid.FillDirectionMaxCells = across
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = cards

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
	local state = Make.frame(hero, "State", Theme.color.block, 0)
	state.AutomaticSize = Enum.AutomaticSize.X
	state.Size = UDim2.fromOffset(0, chipH)
	state.ZIndex = 5
	Make.corner(state, Theme.radius.sm)
	local stateRow = Make.frame(state, "Row")
	stateRow.AutomaticSize = Enum.AutomaticSize.X
	stateRow.Size = UDim2.fromOffset(0, chipH)
	Make.pad(stateRow, 0, 10, 0, 10)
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

	-- The three buttons' boxes, the sunset, the car, the name and the chip,
	-- then the buttons.
	local starBox: Rect, customBox: Rect, actionBox: Rect
	local heroW = heroRect.w - 2 * K.pad
	do
		local w = heroW
		local actionY = heroRect.h - K.pad - K.actionH
		local secondY = actionY - lift - K.near - K.secondH
		local nameY = secondY - lift - K.pad - K.name
		-- The sunset across the panel's top, rounded with it and cut square
		-- at its foot, sinking into the panel (the garage's sheets' head).
		local headH = nameY - K.near
		local carFoot = math.floor(headH * K.headFoot)
		local sun = Make.frame(hero, "Head")
		sun.Position = UDim2.fromOffset(1, 1)
		sun.Size = UDim2.fromOffset(heroRect.w - 2, headH)
		sun.ClipsDescendants = true
		local art = Make.image(sun, "Art", Make.art.carsHead)
		art.ScaleType = Enum.ScaleType.Crop
		art.Size = UDim2.new(1, 0, 1, Theme.radius.md + 2)
		Make.corner(art, Theme.radius.md - 1)
		local fall = Make.frame(sun, "Sink", Theme.color.panel, 0)
		fall.AnchorPoint = Vector2.new(0, 1)
		fall.Position = UDim2.fromScale(0, 1)
		fall.Size = UDim2.new(1, 0, K.headSink, 0)
		local sinkFall = Instance.new("UIGradient")
		sinkFall.Rotation = 90
		sinkFall.Transparency = NumberSequence.new(1, 0)
		sinkFall.Parent = fall
		local runY = 1 + headH
		local run = Make.frame(hero, "Run", Theme.color.panel, 0)
		run.Position = UDim2.fromOffset(1, runY)
		run.Size = UDim2.fromOffset(heroRect.w - 2, heroRect.h - Theme.radius.md - runY)
		local runFall = Instance.new("UIGradient")
		runFall.Rotation = 90
		runFall.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, K.headRun[1]),
			NumberSequenceKeypoint.new(0.5, K.headRun[2]),
			NumberSequenceKeypoint.new(1, 1),
		})
		runFall.Parent = run
		local carH = carFoot - K.pad
		stage.Position = UDim2.fromOffset(math.floor(heroRect.w / 2), carFoot)
		stage.Size = UDim2.fromOffset(math.min(w - 2 * K.pad, math.floor(carH * K.carWide)), carH)
		name.Position = UDim2.fromOffset(K.pad, nameY)
		name.Size = UDim2.fromOffset(w, K.name)
		nameCap.MaxTextSize = K.name
		-- On the name's line, at the panel's far side.
		state.AnchorPoint = Vector2.new(1, 0.5)
		state.Position = UDim2.fromOffset(K.pad + w, nameY + math.floor(K.name / 2))
		actionBox = { x = K.pad, y = actionY, w = w, h = K.actionH }
		starBox = { x = K.pad, y = secondY, w = K.secondH + 12, h = K.secondH }
		customBox = { x = K.pad + starBox.w + K.near, y = secondY, w = w - starBox.w - K.near, h = K.secondH }
	end
	-- The name gives way to the chip on its line.
	local function fitName()
		local taken = 0
		if state.Visible then
			taken = math.ceil(state.AbsoluteSize.X / (s * K.size)) + K.near
		end
		name.Size = UDim2.fromOffset(heroW - taken, K.name)
	end
	state:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitName)

	local starButton = Button.new(hero, {
		text = "☆",
		kind = "light",
		width = starBox.w,
		height = starBox.h,
		style = { font = Theme.type.title.font, size = math.floor(starBox.h * 0.56) },
		round = true,
		straight = true,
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
			straight = true,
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
		straight = true,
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
				ownCar = e.ownCar,
				rtl = false,
				plus = e.key == PLUS,
				pool = true,
				round = true,
				desk = true,
				straight = true,
				noTick = true,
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
			state.BackgroundColor3 = Theme.color.block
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
			state.BackgroundColor3 = Theme.color.text
			stateText.TextColor3 = Theme.color.ink
		end
		local c = custom
		if c then
			c.root.Visible = has
		end
		fitName()
	end

	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(head, Vector2.new(0, -Theme.slide))
		Motion.arrive(back, Vector2.new(0, -Theme.slide))
		Motion.arrive(page, Vector2.new(0, Theme.slide * 0.5))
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
