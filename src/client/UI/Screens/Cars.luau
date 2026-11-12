--!strict
-- The car menu in the "Sunset hajwala" theme: layout B of the owner's three
-- mockups (the Design canvas "Hajwala Car Menu", 2026-11-11: "B layout
-- looks best"). From Theme and UI/Components only.
--
--   header  ×, CARS سيارات, the cash
--   left    the car picked, large: its name, its drive, the star, its price
--           or that it is yours; CUSTOMIZE under it
--   right   a panel: the filters (ALL RWD FWD AWD ★) over a grid of every
--           car, three across, its photo, name and price or state
--   corner  the one big action: BUY 45,000, DRIVE THIS, RESPAWN
--
-- A layout in the sense of Garage/Looks/Types, fed by Menu and the CARS
-- page (Menu/Cars), which draws the car's photo into `stage`. Mirrored in a
-- right-to-left language.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local Panel = require(Components:WaitForChild("Panel"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local TabBar = require(Components:WaitForChild("TabBar"))
local CurrencyChip = require(Components:WaitForChild("CurrencyChip"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local Cars = {}

type Metrics = {
	margin: number,
	header: number,
	panelShare: number, -- the right panel's share of the width
	tabH: number,
	cardH: number,
	cols: number,
	actionW: number,
	actionH: number,
	customW: number,
	customH: number,
	nameSize: number,
	wordSize: number,
	gap: number,
}
-- From the mockup's frames (PC 1280x720, phone 844x390).
local PHONE: Metrics = {
	margin = 10,
	header = 44,
	panelShare = 0.49,
	tabH = 44,
	cardH = 94,
	cols = 3,
	actionW = 194,
	actionH = 54,
	customW = 150,
	customH = 46,
	nameSize = 30,
	wordSize = 22,
	gap = 8,
}
local PC: Metrics = {
	margin = 40,
	header = 44,
	panelShare = 0.47,
	tabH = 40,
	cardH = 148,
	cols = 3,
	actionW = 260,
	actionH = 72,
	customW = 210,
	customH = 50,
	nameSize = 60,
	wordSize = 30,
	gap = 12,
}

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()
	local function X(x: number, w: number): number
		return if rtl then room.X - x - w else x
	end

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	local y0 = m.margin * 0.4 + math.ceil((ctx.topPx or 0) / s) + 4
	local innerW = room.X - 2 * m.margin

	----------------------------------------------------------------
	-- The header.
	----------------------------------------------------------------
	local header = Make.frame(root, "Header")
	header.Position = UDim2.fromOffset(m.margin, y0)
	header.Size = UDim2.fromOffset(innerW, m.header)
	Make.solid(header)
	local closeW = m.header + 10
	local close = Button.new(header, {
		text = "×",
		kind = "secondary",
		width = closeW,
		height = m.header,
		style = Theme.type.title,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	close.root.Name = "Close"
	close.root.Position = UDim2.fromOffset(if rtl then innerW - closeW else 0, 0)
	local titleX = closeW + 14
	local titles = Make.frame(header, "Titles")
	titles.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	titles.Position = UDim2.new(if rtl then 1 else 0, if rtl then -titleX else titleX, 0, 0)
	titles.AutomaticSize = Enum.AutomaticSize.X
	titles.Size = UDim2.fromOffset(0, m.header)
	Make.list(titles, false, 8, rtl)
	local en, ar = Loc.both("cars.title")
	local title = Make.text(titles, "Title", en, Theme.type.hero)
	title.TextSize = if touch then 19 else 28
	title.LayoutOrder = 1
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, m.header)
	title.TextTruncate = Enum.TextTruncate.None
	local titleAr = Make.text(titles, "TitleAr", ar, Theme.type.arabic, Theme.color.gold)
	titleAr.TextSize = if touch then 16 else 22
	titleAr.LayoutOrder = 2
	titleAr.AutomaticSize = Enum.AutomaticSize.X
	titleAr.Size = UDim2.fromOffset(0, m.header)
	titleAr.TextTruncate = Enum.TextTruncate.None
	local cash = CurrencyChip.new(header, if touch then 34 else 40)
	cash.root.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
	cash.root.Position = UDim2.new(if rtl then 0 else 1, 0, 0.5, 0)

	local bodyY = y0 + m.header + m.gap
	local actionY = room.Y - m.margin * 0.5 - m.actionH
	local panelW = math.floor(innerW * m.panelShare)
	local leftW = innerW - panelW - m.gap * 2

	----------------------------------------------------------------
	-- The right panel: filters over the grid.
	----------------------------------------------------------------
	local panelH = actionY - m.gap - bodyY
	local panel = Panel.new(root, "List", { radius = Theme.radius.lg })
	panel.Position = UDim2.fromOffset(X(room.X - m.margin - panelW, panelW), bodyY)
	panel.Size = UDim2.fromOffset(panelW, panelH)
	local pad = if touch then 8 else 14
	local tabCount = math.max(#ctx.views(), 1)
	local tabW = math.floor((panelW - 2 * pad - 4 * (tabCount - 1)) / tabCount)
	local filters = TabBar.new(panel, {
		vertical = false,
		width = tabW,
		height = m.tabH,
		gap = 4,
		rtl = rtl,
		onPick = function(id: string)
			if not ctx.busy() then
				ctx.act.view(id)
			end
		end,
	})
	filters.root.Name = "Filters"
	filters.root.Position = UDim2.fromOffset(pad, pad)
	local filterTabs: { TabBar.Tab } = {}
	for _, d in ctx.views() do
		table.insert(filterTabs, { id = d.id, label = if d.star then "★" else Loc.t("cars.filter." .. d.id, nil, d.label) })
	end
	filters.set(filterTabs)

	local gridY = pad + m.tabH + (if touch then 6 else 12)
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.Position = UDim2.fromOffset(pad, gridY)
	grid.Size = UDim2.fromOffset(panelW - 2 * pad, panelH - gridY - pad)
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = if touch then 0 else 3
	grid.ScrollBarImageColor3 = Theme.color.gold
	grid.Parent = panel
	local cellGap = if touch then 8 else 12
	local inset = 6
	local cw = math.floor((panelW - 2 * pad - 2 * inset - cellGap * (m.cols - 1)) / m.cols)
	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.CellPadding = UDim2.fromOffset(cellGap, cellGap)
	layout.CellSize = UDim2.fromOffset(cw, m.cardH)
	layout.HorizontalAlignment = if rtl then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
	layout.Parent = grid
	Make.pad(grid, inset, inset, inset, inset)
	local note = Make.text(panel, "Note", "", Theme.type.body, Theme.color.textDim)
	note.Position = UDim2.fromOffset(pad, gridY + 8)
	note.Size = UDim2.new(1, -2 * pad, 0, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	----------------------------------------------------------------
	-- The left: the car picked.
	----------------------------------------------------------------
	local hero = Make.frame(root, "Hero")
	hero.Position = UDim2.fromOffset(X(m.margin, leftW), bodyY + (if touch then 2 else 14))
	hero.Size = UDim2.fromOffset(leftW, m.nameSize + 54)
	Make.solid(hero)
	local name = Make.text(hero, "Name", "", Theme.type.hero)
	name.TextSize = m.nameSize
	name.Size = UDim2.new(1, 0, 0, m.nameSize + 4)
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local row = Make.frame(hero, "Row")
	row.Position = UDim2.fromOffset(0, m.nameSize + 6)
	row.Size = UDim2.new(1, 0, 0, 44)
	Make.list(row, false, 10, rtl)
	local chip = Make.frame(row, "Drive", Theme.color.ground, Theme.alpha.panel)
	chip.LayoutOrder = 1
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, if touch then 22 else 26)
	Make.corner(chip, Theme.radius.pill)
	Make.stroke(chip, Theme.color.line, Theme.stroke.hair, 0)
	Make.pad(chip, 0, 11, 0, 11)
	local chipText = Make.text(chip, "Text", "", Theme.type.label)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None
	local star = Instance.new("TextButton")
	star.Name = "Star"
	star.LayoutOrder = 2
	star.AutoButtonColor = false
	star.BackgroundTransparency = 1
	star.Text = "☆"
	star.FontFace = Theme.type.title.font
	star.TextSize = if touch then 22 else 26
	star.Size = UDim2.fromOffset(44, 44)
	star.Parent = row
	star.Activated:Connect(function()
		local f = ctx.act.star
		if f and not ctx.busy() then
			f()
		end
	end)
	Hover.watch(star, function(over: boolean)
		star.TextTransparency = if over then 0 else 0.1
	end)
	local wordRow = Make.frame(row, "Word")
	wordRow.LayoutOrder = 3
	wordRow.AutomaticSize = Enum.AutomaticSize.X
	wordRow.Size = UDim2.fromOffset(0, 44)
	Make.list(wordRow, false, 6, rtl)
	local coin = Make.image(wordRow, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(math.floor(m.wordSize * 0.8), math.floor(m.wordSize * 0.8))
	local word = Make.text(wordRow, "Text", "", Theme.type.numberBig, Theme.color.gold)
	word.LayoutOrder = 2
	word.TextSize = m.wordSize
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, 44)
	word.TextTruncate = Enum.TextTruncate.None

	-- The car's photo, drawn by the page into the stage, on a soft floor.
	local stageY = bodyY + (if touch then 2 else 14) + m.nameSize + 54
	local stageBottom = room.Y - m.margin * 0.5 - m.customH - m.gap
	local stageArea = Make.frame(root, "StageArea")
	stageArea.Position = UDim2.fromOffset(X(m.margin, leftW), stageY)
	stageArea.Size = UDim2.fromOffset(leftW, math.max(stageBottom - stageY, 40))
	Make.solid(stageArea)
	local floor = Make.image(stageArea, "Floor", Make.art.spot, Theme.color.gold, 0.84)
	floor.AnchorPoint = Vector2.new(0.5, 0.5)
	floor.Position = UDim2.fromScale(0.5, 0.82)
	floor.Size = UDim2.fromScale(1.05, 0.45)
	local stage = Make.frame(stageArea, "Stage")
	stage.Size = UDim2.fromScale(1, 1)

	local custom: Button.Button? = nil
	local go = ctx.act.customize
	if go then
		local b = Button.new(root, {
			text = Loc.t("cars.customize"),
			kind = "secondary",
			width = m.customW,
			height = m.customH,
			style = Theme.type.label,
			onActivated = function()
				if not ctx.busy() then
					go()
				end
			end,
		})
		b.root.Name = "Customize"
		b.root.Position = UDim2.fromOffset(X(m.margin, m.customW), room.Y - m.margin * 0.5 - m.customH)
		custom = b
	end

	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = m.actionW,
		height = m.actionH,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(X(room.X - m.margin - m.actionW, m.actionW), actionY)

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil

	local function fill()
		for _, c in grid:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		grid.CanvasPosition = Vector2.zero
		for i, e in ctx.entries() do
			local card = ItemCard.new(grid, {
				width = cw,
				height = m.cardH,
				name = e.name,
				draw = e.draw,
				image = e.image,
			})
			card.root.Name = "Item_" .. e.key
			card.root.LayoutOrder = i
			local item: Shown = { entry = e, card = card }
			table.insert(shown, item)
			byKey[e.key] = item
			ctx.tap(card.root, grid, function()
				ctx.act.entry(e)
			end, card.press)
		end
	end

	local function refresh()
		filters.pick(ctx.view())
		local n = ctx.note()
		note.Text = n or ""
		note.Visible = n ~= nil
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: ItemCard.WordKind = "note"
			local w = st.word
			if st.kind == "price" then
				kind = "price"
			elseif st.kind == "owned" or st.kind == "oncar" then
				kind, w = "yours", (string.gsub(st.word, "^✓%s*", ""))
			end
			item.card.set({ picked = st.chosen, disabled = st.disabled, word = w, wordKind = kind, starred = st.starred })
		end

		name.Text = ctx.carName()
		local d = ctx.carDrive()
		chip.Visible = d ~= ""
		chipText.Text = d
		local starred = if ctx.starred then ctx.starred() else nil
		star.Visible = starred ~= nil
		star.Text = if starred then "★" else "☆"
		star.TextColor3 = if starred then Theme.color.gold else Theme.color.textDim

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
		if a == "buy" then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  <font face="Oswald" weight="bold">{Make.money(f.price)}</font>`)
			coin.Visible = true
			word.Text = Make.money(f.price)
			word.TextColor3 = Theme.color.gold
		else
			action.setKind("primary")
			action.setEnabled(a == "drive")
			action.setText(f.label or Loc.t("action.drive"))
			coin.Visible = false
			-- Yours: OWNED with its tick, or IN USE for the one you are in.
			local info = if ctx.info then ctx.info() else nil
			word.Text = info or ""
			word.TextColor3 = if info and string.sub(info, 1, 3) == "✓" then Theme.color.owned else Theme.color.text
		end
		local c = custom
		if c then
			c.root.Visible = ctx.carName() ~= ""
		end
	end

	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = grid.AbsoluteSize.Y
		local pos = grid.CanvasPosition.Y
		if at < pos then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - 8 * s, 0)) })
		elseif at + h > pos + win then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + 8 * s) })
		end
	end

	local function intro(switch: boolean)
		if switch then
			Motion.arrive(panel, Vector2.new(0, Theme.slide * 0.5))
			return
		end
		local side = if rtl then -Theme.slide else Theme.slide
		Motion.arrive(header, Vector2.new(0, -Theme.slide))
		Motion.arrive(panel, Vector2.new(side, 0))
		Motion.arrive(hero, Vector2.new(-side, 0))
		Motion.arrive(stageArea, Vector2.new(-side, 0))
		Motion.arrive(action.root, Vector2.new(0, Theme.slide))
		local c = custom
		if c then
			Motion.arrive(c.root, Vector2.new(0, Theme.slide))
		end
	end

	local function outro(): number
		if Motion.calm() then
			return 0
		end
		local group = Instance.new("CanvasGroup")
		group.Name = "Going"
		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.Size = UDim2.fromScale(1, 1)
		group.Parent = gui
		root.Parent = group
		Motion.play(group, Theme.motion.fade, { GroupTransparency = 1 })
		return Theme.motion.fade.seconds
	end

	return {
		root = root,
		stage = stage,
		scale = s,
		barFoot = y0 + m.header + m.gap,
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
			return m.cols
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
			local p = root.Parent
			root:Destroy()
			if p and p:IsA("CanvasGroup") then
				p:Destroy()
			end
		end,
		intro = intro,
		outro = outro,
	}
end

Cars.layout = {
	id = "cars",
	name = "CARS",
	build = build,
} :: Types.Layout

return Cars
