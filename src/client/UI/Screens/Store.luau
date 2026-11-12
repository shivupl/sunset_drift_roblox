--!strict
-- The store's screen in the "Sunset hajwala" theme (docs/ui-direction.md),
-- from Theme and UI/Components only. Laid out as the store references are,
-- not as the garage (the owner, 2026-11-11: "use the refference images for
-- store, garage obviously has car as hero but store? no need"):
--
--   header  ×, STORE المتجر, the tabs (TODAY PLATES CASE PASSES), the cash
--   body    the page's content: TODAY's shelf and PASSES' posters fill it;
--           PLATES and CASE keep a feature panel on the left (the plate big,
--           the case and its week) with their cards beside it
--   foot    what is picked (its name, chip, a line such as its clock, the
--           wishlist star) and, on the right, a second button (TRY ON) and
--           the one big action (BUY, OPEN)
--
-- It is a layout in the sense of Garage/Looks/Types: Menu owns every choice
-- and the talk with the server (through the store's pages) and hands them
-- here through `ctx`; this draws them and hands taps back. Mirrored in a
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
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local Store = {}

type Metrics = {
	margin: number,
	header: number,
	tabW: number,
	foot: number, -- the action's height, and the foot's
	actionW: number,
	secondW: number,
	featureShare: number, -- the feature panel's share of the body's width
	subH: number,
	subW: number,
	cardH: number,
	cardW: number,
	gap: number,
}
local PHONE: Metrics = {
	margin = 10,
	header = 36,
	tabW = 92,
	foot = 48,
	actionW = 200,
	secondW = 104,
	featureShare = 0.3,
	subH = 28,
	subW = 92,
	cardH = 104,
	cardW = 112,
	gap = 8,
}
local PC: Metrics = {
	margin = 24,
	header = 46,
	tabW = 132,
	foot = 62,
	actionW = 280,
	secondW = 150,
	featureShare = 0.32,
	subH = 34,
	subW = 132,
	cardH = 168,
	cardW = 168,
	gap = 12,
}
-- A banner's card (a plate) is this much wider than a square one.
local WIDE = 1.5

local function tierOf(e: Types.Entry): string?
	if e.tier then
		return e.tier
	end
	if e.slot == nil or e.slot == "plate" then
		return nil
	end
	return RevealPlayer.tierOf(e.key)
end

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()
	local function X(x: number, w: number): number
		return if rtl then room.X - x - w else x
	end

	local root = Make.frame(gui, "Store")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- Under the top row, which stays up over the menu.
	local y0 = m.margin + math.ceil((ctx.topPx or 0) / s)
	local innerW = room.X - 2 * m.margin

	----------------------------------------------------------------
	-- The header.
	----------------------------------------------------------------
	local header = Make.frame(root, "Header")
	header.Position = UDim2.fromOffset(m.margin, y0)
	header.Size = UDim2.fromOffset(innerW, m.header)
	Make.solid(header)
	local close = Button.new(header, {
		text = "×",
		kind = "quiet",
		width = m.header + 8,
		height = m.header,
		style = Theme.type.title,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	close.root.Name = "Close"
	close.root.Position = UDim2.fromOffset(if rtl then innerW - (m.header + 8) else 0, 0)
	local titleX = m.header + 8 + m.gap + 6
	local titles = Make.frame(header, "Titles")
	titles.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	titles.Position = UDim2.new(if rtl then 1 else 0, if rtl then -titleX else titleX, 0, 0)
	titles.AutomaticSize = Enum.AutomaticSize.X
	titles.Size = UDim2.fromOffset(0, m.header)
	Make.list(titles, false, 6, rtl)
	local en, ar = Loc.both("store.title")
	local title = Make.text(titles, "Title", en, if touch then Theme.type.title else Theme.type.hero)
	title.TextSize = if touch then Theme.type.title.size else 24
	title.LayoutOrder = 1
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, m.header)
	title.TextTruncate = Enum.TextTruncate.None
	local titleAr = Make.text(titles, "TitleAr", ar, Theme.type.arabic, Theme.color.gold)
	titleAr.LayoutOrder = 2
	titleAr.AutomaticSize = Enum.AutomaticSize.X
	titleAr.Size = UDim2.fromOffset(0, m.header)
	titleAr.TextTruncate = Enum.TextTruncate.None

	local tabs = TabBar.new(header, {
		vertical = false,
		width = m.tabW,
		height = m.header - 6,
		gap = 4,
		rtl = rtl,
		onPick = function(id: string)
			if not ctx.busy() then
				ctx.act.tab(id)
			end
		end,
	})
	tabs.root.Name = "Tabs"
	local tabDefs: { TabBar.Tab } = {}
	for _, t in ctx.tabs do
		table.insert(tabDefs, { id = t.id, label = Loc.t("store.tab." .. t.id, nil, t.label) })
	end
	tabs.set(tabDefs)
	local cash = CurrencyChip.new(header, math.floor(m.header * 0.84))
	cash.root.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
	cash.root.Position = UDim2.new(if rtl then 0 else 1, 0, 0.5, 0)
	-- The tabs in the middle of what the title and the cash leave: placed
	-- once the title's width is known.
	local function placeTabs()
		local tw = tabs.root.Size.X.Offset
		local left = titleX + titles.AbsoluteSize.X / s + m.gap * 2
		local right = innerW - cash.root.AbsoluteSize.X / s - m.gap * 2
		local x = math.max(left, math.floor(left + (right - left - tw) / 2))
		tabs.root.Position = UDim2.fromOffset(if rtl then innerW - x - tw else x, 3)
	end
	task.defer(placeTabs)
	titles:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeTabs)
	cash.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeTabs)

	----------------------------------------------------------------
	-- The foot: what is picked, and the actions.
	----------------------------------------------------------------
	local footY = room.Y - m.margin - m.foot
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = m.actionW,
		height = m.foot,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(X(room.X - m.margin - m.actionW, m.actionW), footY)
	local second = Button.new(root, {
		text = "",
		kind = "secondary",
		width = m.secondW,
		height = m.foot - 8,
		style = Theme.type.label,
		onActivated = function()
			local f = ctx.act.second
			if f and not ctx.busy() then
				f()
			end
		end,
	})
	second.root.Name = "Second"
	second.root.Position = UDim2.fromOffset(X(room.X - m.margin - m.actionW - m.gap - m.secondW, m.secondW), footY + 4)
	second.root.Visible = false

	local subjectW = innerW - m.actionW - m.secondW - 2 * m.gap
	local subject = Make.frame(root, "Subject")
	subject.Position = UDim2.fromOffset(X(m.margin, subjectW), footY)
	subject.Size = UDim2.fromOffset(subjectW, m.foot)
	Make.solid(subject)
	local nameRow = Make.frame(subject, "NameRow")
	nameRow.Size = UDim2.new(1, 0, 0.6, 0)
	Make.list(nameRow, false, 8, rtl)
	local name = Make.text(nameRow, "Name", "", Theme.type.title)
	name.LayoutOrder = 1
	name.AutomaticSize = Enum.AutomaticSize.X
	name.Size = UDim2.fromScale(0, 1)
	name.TextTruncate = Enum.TextTruncate.None
	local chip = Make.frame(nameRow, "Chip", Theme.color.ground, Theme.alpha.panel)
	chip.LayoutOrder = 2
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, 18)
	Make.corner(chip, Theme.radius.pill)
	Make.stroke(chip, Theme.color.line, Theme.stroke.hair, 0)
	Make.pad(chip, 0, 8, 0, 8)
	local chipText = Make.text(chip, "Text", "", Theme.type.small)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None
	local star = Instance.new("TextButton")
	star.Name = "Star"
	star.LayoutOrder = 3
	star.AutoButtonColor = false
	star.BackgroundTransparency = 1
	star.Text = "☆"
	star.FontFace = Theme.type.title.font
	star.TextSize = Theme.type.title.size + 2
	star.TextColor3 = Theme.color.textDim
	star.Size = UDim2.fromOffset(28, 28)
	star.Parent = nameRow
	star.Activated:Connect(function()
		local f = ctx.act.star
		if f and not ctx.busy() then
			f()
		end
	end)
	Hover.watch(star, function(over: boolean)
		star.TextTransparency = if over then 0 else 0.1
	end)
	local info = Make.text(subject, "Info", "", Theme.type.label, Theme.color.gold)
	info.Position = UDim2.fromScale(0, 0.6)
	info.Size = UDim2.new(1, 0, 0.4, 0)
	info.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left

	----------------------------------------------------------------
	-- The body: the feature panel (when the page has a stage) and the
	-- content beside it.
	----------------------------------------------------------------
	local bodyY = y0 + m.header + m.gap
	local bodyH = footY - m.gap - bodyY
	-- Whether the page showing has a stage: set again on every fill, since
	-- moving between the store's tabs keeps this screen (Menu only rebuilds
	-- it for another group), and TODAY has none where CASE has one.
	local stageless = false
	local featureW = math.floor(innerW * m.featureShare)
	local feature = Panel.new(root, "Feature", { radius = Theme.radius.lg })
	feature.Position = UDim2.fromOffset(X(m.margin, featureW), bodyY)
	feature.Size = UDim2.fromOffset(featureW, bodyH)
	feature.ClipsDescendants = true
	-- The soft light behind what stands on it.
	local spot = Make.image(feature, "Spot", Make.art.spot, Theme.color.gold, 0.82)
	spot.AnchorPoint = Vector2.new(0.5, 0.5)
	spot.Position = UDim2.fromScale(0.5, 0.45)
	spot.Size = UDim2.fromScale(1.3, 1)
	local stage = Make.frame(feature, "Stage")
	stage.Position = UDim2.fromOffset(m.gap, m.gap)
	stage.Size = UDim2.new(1, -2 * m.gap, 1, -2 * m.gap)

	local contentW = innerW
	local content = Make.frame(root, "Content")
	Make.solid(content)
	-- The feature panel shown or not, and the content beside it.
	local function layoutBody()
		stageless = if ctx.stageless then ctx.stageless() else false
		feature.Visible = not stageless
		local contentX = m.margin + (if stageless then 0 else featureW + m.gap)
		contentW = innerW - (if stageless then 0 else featureW + m.gap)
		content.Position = UDim2.fromOffset(X(contentX, contentW), bodyY)
		content.Size = UDim2.fromOffset(contentW, bodyH)
	end
	layoutBody()

	local subs = TabBar.new(content, {
		vertical = false,
		width = m.subW,
		height = m.subH,
		gap = 4,
		rtl = rtl,
		onPick = function(id: string)
			if not ctx.busy() then
				ctx.act.view(id)
			end
		end,
	})
	subs.root.Name = "Subs"
	local note = Make.text(content, "Note", "", Theme.type.small, Theme.color.textDim)
	note.TextXAlignment = if rtl then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right

	-- The form (a page's own top: the plate search) and the grid of cards.
	local formHolder = Make.frame(content, "FormHolder")
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = if touch then 0 else 3
	grid.ScrollBarImageColor3 = Theme.color.gold
	grid.Parent = content
	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.CellPadding = UDim2.fromOffset(m.gap, m.gap)
	layout.HorizontalAlignment = if rtl then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
	layout.Parent = grid
	Make.pad(grid, 6, 6, 6, 6)

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local form: Types.Form? = nil
	local ring: string? = nil
	local cols = 1

	local function fill()
		layoutBody()
		for _, c in grid:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local f = form
		if f then
			f.root:Destroy()
			form = nil
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		grid.CanvasPosition = Vector2.zero

		local y = 0
		local defs = ctx.views()
		local subTabs: { TabBar.Tab } = {}
		for _, d in defs do
			table.insert(subTabs, { id = d.id, label = Loc.t("store.view." .. string.lower(d.id), nil, d.label) })
		end
		subs.set(subTabs)
		subs.root.Visible = #defs > 1
		if #defs > 1 then
			local sw = subs.root.Size.X.Offset
			subs.root.Position = UDim2.fromOffset(if rtl then contentW - sw else 0, 0)
			note.Position = UDim2.fromOffset(if rtl then 0 else sw + m.gap, 0)
			note.Size = UDim2.fromOffset(math.max(contentW - sw - m.gap, 0), m.subH)
			y = m.subH + m.gap
		else
			note.Position = UDim2.fromOffset(0, 0)
			note.Size = UDim2.fromOffset(contentW, m.subH)
		end

		-- The page's form, over the cards or in their place.
		local fills = false
		local builder = if ctx.form then ctx.form() else nil
		formHolder.Position = UDim2.fromOffset(0, y)
		formHolder.Size = UDim2.fromOffset(contentW, math.max(bodyH - y, 0))
		if builder then
			local made = builder(formHolder, contentW, false, nil, bodyH - y)
			form = made
			fills = made.fills
			if fills then
				made.root.Size = UDim2.fromOffset(contentW, bodyH - y)
			else
				-- A form over the cards says its own height (Size, not an
				-- automatic size, which settles a frame late).
				y += made.root.Size.Y.Offset + m.gap
			end
		end
		grid.Visible = not fills
		grid.Position = UDim2.fromOffset(0, y)
		grid.Size = UDim2.fromOffset(contentW, math.max(bodyH - y, 0))
		if fills then
			return
		end

		local entries = ctx.entries()
		local first = entries[1]
		local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
		local cw = if wide then math.floor(m.cardW * WIDE) else m.cardW
		-- As many across as fit, then share the row's spare width out.
		local usable = contentW - 12
		cols = math.max(1, math.floor((usable + m.gap) / (cw + m.gap)))
		cw = math.floor((usable - m.gap * (cols - 1)) / cols)
		local ch = m.cardH
		layout.CellSize = UDim2.fromOffset(cw, ch)
		for i, e in entries do
			local card = ItemCard.new(grid, {
				width = cw,
				height = ch,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				round = e.shape == "swatch",
				wide = e.shape == "wide",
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
		tabs.pick(ctx.tab())
		if #ctx.views() > 1 then
			subs.pick(ctx.view())
		end
		note.Text = ctx.note() or ""
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: ItemCard.WordKind = "none"
			local word = st.word
			if st.kind == "oncar" then
				kind, word = "yours", Loc.t("state.onCar")
			elseif st.kind == "owned" then
				kind, word = "yours", (string.gsub(st.word, "^✓%s*", ""))
			elseif st.kind == "price" then
				kind = "price"
			elseif st.kind == "robux" then
				kind = "other"
			elseif st.kind == "note" then
				kind = "note"
			end
			item.card.set({ picked = st.chosen, disabled = st.disabled, word = word, wordKind = kind, starred = st.starred })
		end

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
		if a == "buy" then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  <font face="Oswald" weight="bold">{Make.money(f.price)}</font>`)
		elseif a == "drive" then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(f.label or Loc.t("action.drive"))
		else
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText(f.label or Loc.t("action.onCar"))
		end
		local sw = if ctx.second then ctx.second() else nil
		second.root.Visible = sw ~= nil
		if sw then
			second.setText(sw)
		end

		name.Text = ctx.carName()
		local c = ctx.carDrive()
		chip.Visible = c ~= ""
		chipText.Text = c
		local starred = if ctx.starred then ctx.starred() else nil
		star.Visible = starred ~= nil
		star.Text = if starred then "★" else "☆"
		star.TextColor3 = if starred then Theme.color.gold else Theme.color.textDim
		info.Text = if ctx.info then (ctx.info() or "") else ""
	end

	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = grid.AbsoluteSize.Y
		local pos = grid.CanvasPosition.Y
		if at < pos then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - m.gap * s, 0)) })
		elseif at + h > pos + win then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + m.gap * s) })
		end
	end

	local function intro(switch: boolean)
		if switch then
			-- Another tab: only the content settles in.
			Motion.arrive(content, Vector2.new(0, Theme.slide * 0.5))
			if not stageless then
				Motion.arrive(feature, Vector2.new(0, Theme.slide * 0.5))
			end
			return
		end
		Motion.arrive(header, Vector2.new(0, -Theme.slide))
		Motion.arrive(content, Vector2.new(0, Theme.slide))
		Motion.arrive(feature, Vector2.new(if rtl then Theme.slide else -Theme.slide, 0))
		Motion.arrive(subject, Vector2.new(0, Theme.slide))
		Motion.arrive(action.root, Vector2.new(0, Theme.slide))
		Motion.arrive(second.root, Vector2.new(0, Theme.slide))
	end

	-- Going: the whole screen fades as one (a CanvasGroup only for the
	-- moment it takes, so text stays crisp the rest of the time).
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
		root.Destroying:Once(function()
			group:Destroy()
		end)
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
			return cols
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

Store.layout = {
	id = "store",
	name = "STORE",
	build = build,
} :: Types.Layout

return Store
