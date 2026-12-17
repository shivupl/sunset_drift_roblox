--!strict
-- MY CARS on a PC, the page beside the ribbon (UI/Screens/Cars): the owner,
-- 2026-12-17, of MY CARS on a PC: "reimagine possibly a better layout for pc
-- if you see one fit. you can make a couple". Of all that were made the
-- owner kept this page and the ribbon ("narrow to 4 and 1, refine and polish
-- each more ... for 4, spacing etc can be improved"); the others are deleted.
--
-- The page stands in the middle of the room where the store's and Settings'
-- stand (Store.place). On its near side a panel with the filters, DEALERSHIP
-- and every car in a grid three across, the cards straight ("for 4- the bxes
-- dont need to be slanted"). On its far side a panel with the car picked on
-- the sunset the garage's sheets wear, its name, what it is to you, the
-- star, CUSTOMIZE and the one action; the X beside its top corner, as the
-- store's. Nothing on it is slanted.
--
-- Which is shown: the LocalPlayer attribute `CarsDesk` ("page"; anything
-- else the ribbon), stepped by the LAYOUT chip in the top row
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
CarsDesk.LOOKS = { "ribbon", "page" }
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
	-- One step between everything on the page (the owner, 2026-12-17: "for
	-- 4, spacing etc can be improved"): a panel's inside, the two panels,
	-- the filters and the grid. Two cards and two buttons stand `near` apart.
	pad = 16,
	near = 10,
	filterH = 40,
	filterW = 70,
	cardAspect = 285 / 150, -- a card's width for its height (the ribbon's)
	cardAspectMin = 1.6, -- and at least (the ribbon's on a phone)
	scroll = 4, -- the grid's scroll bar
	dealerW = 190,
	dealerFade = "gold",
	listShare = 0.6, -- the cars' panel, of the page's width
	across = 3,
	carWide = 2.25, -- the picked car's width at most, for its height
	-- The picked car's panel is laid from its foot up: the action, the star
	-- and CUSTOMIZE, what the car is to you, its name; the sunset
	-- (Make.art.sheetHeadCar) takes what is left over them, so there is no
	-- empty stretch at any window's shape.
	name = 40,
	chipH = 30,
	actionH = 56,
	secondH = 48,
	headFoot = 0.9, -- the line the car stands on, down the sunset
	headSink = 0.4, -- the sunset's foot sinking into the panel, of its height
	headMin = 120, -- the sunset's least height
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

function CarsDesk.build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local s, room = Theme.fit(false, ctx.screen)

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
	local heroRect: Rect -- the car picked
	local across = K.across
	do
		local at = Store.place(gui, ctx, s, room)
		local w = math.floor(at.frameW * at.page)
		local top = bodyY + 6
		local foot = room.Y - 30
		if at.joined then
			top = math.floor(Store.tabsTop(at) + 0.5)
			foot = math.floor((Store.backLine(at)))
		end
		local x0 = math.floor(at.x - w / 2)
		local listW = math.floor((w - K.pad) * K.listShare)
		list = { x = x0, y = top, w = listW, h = foot - top }
		heroRect = { x = x0 + listW + K.pad, y = top, w = w - K.pad - listW, h = foot - top }
	end
	local hero = Panel.new(ui, "Hero", { radius = Theme.radius.md })
	local back = Chrome.close(ui, false, room, Vector2.new(heroRect.x + heroRect.w, heroRect.y), leave)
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
		raised = true,
		width = K.filterW,
		height = K.filterH,
		gap = 6,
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
	-- DEALERSHIP: beside the filters.
	local lift = Theme.raisedLift
	local dealerH = K.filterH - lift
	local dealerW = K.dealerW
	local gridTop = K.pad + K.filterH + K.pad - 3
	local gridFoot = list.h - K.pad
	local dealerAt = Vector2.new(list.w - K.pad - dealerW, K.pad + lift)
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
	dealer.root.Position = UDim2.fromOffset(dealerAt.X, dealerAt.Y)

	-- The grid. The cards run from the filters' near edge to DEALERSHIP's
	-- far one (the scroll bar stands in the panel's edge), and as many whole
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
	do
		local w = heroRect.w - 2 * K.pad
		local actionY = heroRect.h - K.pad - K.actionH
		local secondY = actionY - lift - K.near - K.secondH
		local stateY = secondY - lift - K.pad - chipH
		local nameY = stateY - 6 - K.name
		-- The sunset across the panel's top, rounded with it and cut square
		-- at its foot, sinking into the panel (the garage's sheets' head);
		-- the car stands on its ground.
		local headH = math.max(K.headMin, nameY - 4)
		local carFoot = math.floor(headH * K.headFoot)
		local carW = math.min(w - 2 * K.pad, math.floor((carFoot - K.pad) * K.carWide))
		local sun = Make.frame(hero, "Head")
		sun.Position = UDim2.fromOffset(1, 1)
		sun.Size = UDim2.fromOffset(heroRect.w - 2, headH)
		sun.ClipsDescendants = true
		local art = Make.image(sun, "Art", Make.art.sheetHeadCar)
		art.Size = UDim2.new(1, 0, 1, Theme.radius.md + 2)
		art.ScaleType = Enum.ScaleType.Crop
		Make.corner(art, Theme.radius.md - 1)
		local sink = Make.frame(sun, "Sink", Theme.color.panel, 0)
		sink.AnchorPoint = Vector2.new(0, 1)
		sink.Position = UDim2.fromScale(0, 1)
		sink.Size = UDim2.new(1, 0, K.headSink, 0)
		local sinkFall = Instance.new("UIGradient")
		sinkFall.Rotation = 90
		sinkFall.Transparency = NumberSequence.new(1, 0)
		sinkFall.Parent = sink
		stage.Position = UDim2.fromOffset(math.floor(heroRect.w / 2), carFoot)
		stage.Size = UDim2.fromOffset(carW, carFoot - K.pad)
		name.Position = UDim2.fromOffset(K.pad, nameY)
		name.Size = UDim2.fromOffset(w, K.name)
		nameCap.MaxTextSize = K.name
		state.Position = UDim2.fromOffset(K.pad, stateY)
		actionBox = { x = K.pad, y = actionY, w = w, h = K.actionH }
		starBox = { x = K.pad, y = secondY, w = K.secondH + 12, h = K.secondH }
		customBox = { x = K.pad + starBox.w + K.near, y = secondY, w = w - starBox.w - K.near, h = K.secondH }
	end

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
				rtl = false,
				plus = e.key == PLUS,
				pool = true,
				round = true,
				desk = true,
				straight = true,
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
		Motion.arrive(panel, Vector2.new(0, Theme.slide * 0.5))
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
