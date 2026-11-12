--!strict
-- The store's screen in the "Sunset hajwala" theme (docs/ui-direction.md),
-- from Theme and UI/Components only. Laid out as the store references are,
-- not as the garage (the owner, 2026-11-11: "use the refference images for
-- store, garage obviously has car as hero but store? no need"). The frame
-- is the owner's pick of 2026-11-12 (concept store_passes_A: "specifically
-- make this uniform for all store tabs"), the same on every tab:
--
--   header  a slanted block, ‹ STORE المتجر, joined to the tabs (TODAY
--           PLATES CASE PASSES), each a slanted block, the picked one light;
--           block and tabs together are exactly as wide as the panel. The
--           cash alone top right: the top row is gone while the store is up
--           (TopBar.ALONE), as in the concept, so the STORE block is the way
--           back (the ‹ is ours; the concept shows no way out).
--   panel   one dusk panel under them, holding
--   body    the page's content: TODAY's shelf and PASSES' cards fill it;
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

local GuiService = game:GetService("GuiService")

local Store = {}

-- The header's blocks and the panel: a step darker and more solid than a
-- card (the concept's panel is near black-violet, its cards lighter on it).
local BLOCK = Theme.color.ground:Lerp(Theme.color.panel, 0.6)
local BLOCK_ALPHA = 0.04

-- Roblox's top bar buttons, and the top row beside them, sit this share of
-- the inset's height under its middle (58 px: the row spans 14 to 54).
local TOP_ROW_DROP = 5 / 58

-- The frame, measured off the concept (store_passes_A, 1584 x 672, its
-- panel 1011 wide) as shares of the frame's width, so a phone and a PC keep
-- its proportions.
local FRAME = {
	header = 77 / 1011, -- the header blocks' height
	title = 270 / 1011, -- the STORE block's width
	gap = 10 / 1011, -- header to panel
	pad = 28 / 1011, -- inside the panel
	-- The panel's height, the concept's 485 of 1011: never taller.
	tall = 485 / 1011,
	-- From the header's top to the screen's foot (header, gap, panel, the
	-- margin under it: 599 of 1011): the frame is as wide as lets all of
	-- that fit the screen's height.
	stack = 599 / 1011,
	foot = 27 / 1011, -- under the panel
	titleX = 50 / 270, -- where STORE starts in its block
}
type Metrics = {
	margin: number,
	-- The most of the screen's width the frame may take. It is sized to
	-- fill the height as the concept's does (0.64 of the width of a screen
	-- 2.36 to 1; a phone here is nearer 2.1 to 1, so about 0.8 of it).
	frameMax: number,
	cash: number, -- the cash chip's height (the concept's: 84 of 672)
	cashMargin: number, -- from the screen's edge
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
	frameMax = 0.92,
	cash = 48,
	cashMargin = 13,
	foot = 44,
	actionW = 230,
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
	frameMax = 0.82,
	cash = 52,
	cashMargin = 20,
	foot = 58,
	actionW = 300,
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
	local topRef = math.ceil((ctx.topPx or 0) / s)
	local y0 = m.margin + topRef
	-- The frame: a column in the middle of the screen, the header's blocks
	-- along its top and one panel under them.
	local frameW = math.min(math.floor(room.X * m.frameMax), math.floor((room.Y - y0) / FRAME.stack))
	local frameX = math.floor((room.X - frameW) / 2)
	local headerH = math.floor(frameW * FRAME.header + 0.5)
	local pad = math.floor(frameW * FRAME.pad + 0.5)
	local panelY = y0 + headerH + math.floor(frameW * FRAME.gap + 0.5)
	local panelH = math.min(room.Y - math.floor(frameW * FRAME.foot) - panelY, math.floor(frameW * FRAME.tall))
	-- The content's box inside the panel.
	local left = frameX + pad
	local innerW = frameW - 2 * pad

	----------------------------------------------------------------
	-- The header.
	----------------------------------------------------------------
	local header = Make.frame(root, "Header")
	header.Position = UDim2.fromOffset(frameX, y0)
	header.Size = UDim2.fromOffset(frameW, headerH)
	Make.solid(header)
	local lean = Make.lean(headerH)
	-- Neighbouring blocks' leaning edges nest, a hairline of the scene
	-- between them.
	local nest = lean - 3
	local titleW = math.floor(frameW * FRAME.title + 0.5)
	-- The title's block is the way back out.
	local titleBlock = Instance.new("ImageButton")
	titleBlock.Name = "Title"
	titleBlock.AutoButtonColor = false
	titleBlock.BackgroundTransparency = 1
	titleBlock.Image = Make.art.slant
	titleBlock.ScaleType = Enum.ScaleType.Slice
	titleBlock.SliceCenter = Make.art.slantSlice
	titleBlock.SliceScale = headerH / Make.art.slantHeight
	titleBlock.ImageColor3 = BLOCK
	titleBlock.ImageTransparency = BLOCK_ALPHA
	titleBlock.Position = UDim2.fromOffset(if rtl then frameW - titleW else 0, 0)
	titleBlock.Size = UDim2.fromOffset(titleW, headerH)
	titleBlock.Parent = header
	local titleX = math.floor(titleW * FRAME.titleX)
	local back = Make.text(titleBlock, "Back", if rtl then "›" else "‹", Theme.type.hero, Theme.color.textDim)
	back.TextSize = math.floor(headerH * 0.6)
	back.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	back.Position = UDim2.new(if rtl then 1 else 0, if rtl then -(lean + 2) else lean + 2, 0, -2)
	back.Size = UDim2.fromOffset(math.max(titleX - lean - 2, 8), headerH)
	back.TextXAlignment = Enum.TextXAlignment.Center
	local titles = Make.frame(titleBlock, "Titles")
	titles.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	titles.Position = UDim2.new(if rtl then 1 else 0, if rtl then -titleX else titleX, 0, 0)
	titles.AutomaticSize = Enum.AutomaticSize.X
	titles.Size = UDim2.fromOffset(0, headerH)
	Make.list(titles, false, 6, rtl)
	local en, ar = Loc.both("store.title")
	local title = Make.text(titles, "Title", en, Theme.type.hero)
	title.TextSize = math.floor(headerH * 0.62)
	title.LayoutOrder = 1
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, headerH)
	title.TextTruncate = Enum.TextTruncate.None
	local titleAr = Make.text(titles, "TitleAr", ar, Theme.type.arabic, Theme.color.gold)
	titleAr.TextSize = math.floor(headerH * 0.28)
	titleAr.LayoutOrder = 2
	titleAr.AutomaticSize = Enum.AutomaticSize.X
	titleAr.Size = UDim2.fromOffset(0, headerH)
	titleAr.TextTruncate = Enum.TextTruncate.None
	titleBlock.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)
	Hover.watch(titleBlock, function(over: boolean)
		back.TextColor3 = if over then Theme.color.text else Theme.color.textDim
	end)

	-- The tabs share what the title leaves, so the row ends on the panel's
	-- edge.
	local count = math.max(#ctx.tabs, 1)
	local tabW = math.floor((frameW - titleW + count * nest) / count)
	local tabs = TabBar.new(header, {
		vertical = false,
		slant = true,
		width = tabW,
		height = headerH,
		gap = -nest,
		style = { font = Theme.type.title.font, size = math.floor(headerH * 0.46) },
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
	local tabsW = tabs.root.Size.X.Offset
	tabs.root.Position = UDim2.fromOffset(if rtl then 0 else frameW - tabsW, 0)

	-- The cash: the screen's top corner, level with the top row (which
	-- keeps clear of it: TopBar.cashLeft). The menu's gui starts under
	-- Roblox's top bar, so that is above this screen's own top; a gui that
	-- starts at the screen's top instead keeps the cash level with the
	-- header.
	local cash = CurrencyChip.new(root, m.cash)
	local inset = GuiService:GetGuiInset().Y
	local cashY = y0 + math.floor((headerH - m.cash) / 2)
	if not gui.IgnoreGuiInset and inset > 0 then
		-- The row's middle: Roblox's own buttons sit a little under the
		-- inset's (TOP_ROW_DROP of its height).
		cashY = math.floor((-inset * (0.5 - TOP_ROW_DROP)) / s - m.cash / 2)
	end
	cash.root.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	cash.root.Position = UDim2.fromOffset(if rtl then m.cashMargin else room.X - m.cashMargin, cashY)

	local frame = Panel.new(root, "Frame", { radius = Theme.radius.md })
	frame.BackgroundColor3 = BLOCK
	frame.BackgroundTransparency = BLOCK_ALPHA + 0.04
	frame.Position = UDim2.fromOffset(frameX, panelY)
	frame.Size = UDim2.fromOffset(frameW, panelH)

	----------------------------------------------------------------
	-- The foot: what is picked, and the actions.
	----------------------------------------------------------------
	local footY = panelY + panelH - pad - m.foot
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
	action.root.Position = UDim2.fromOffset(X(left + innerW - m.actionW, m.actionW), footY)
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
	second.root.Position = UDim2.fromOffset(X(left + innerW - m.actionW - m.gap - m.secondW, m.secondW), footY + 4)
	second.root.Visible = false

	local subjectW = innerW - m.actionW - m.secondW - 2 * m.gap
	local subject = Make.frame(root, "Subject")
	subject.Position = UDim2.fromOffset(X(left, subjectW), footY)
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
	local bodyY = panelY + pad
	local bodyH = footY - m.gap - bodyY
	-- Whether the page showing has a stage: set again on every fill, since
	-- moving between the store's tabs keeps this screen (Menu only rebuilds
	-- it for another group), and TODAY has none where CASE has one.
	local stageless = false
	local featureW = math.floor(innerW * m.featureShare)
	local feature = Panel.new(root, "Feature", { radius = Theme.radius.md })
	-- A raised card on the frame's panel.
	feature.BackgroundColor3 = Theme.color.panelHi
	feature.BackgroundTransparency = 0
	feature.Position = UDim2.fromOffset(X(left, featureW), bodyY)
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
	-- The page draws its own action (PASSES): no foot, the form has its room.
	local footless = false
	local function layoutBody()
		stageless = if ctx.stageless then ctx.stageless() else false
		footless = if ctx.footless then ctx.footless() else false
		subject.Visible = not footless
		feature.Visible = not stageless
		local contentX = left + (if stageless then 0 else featureW + m.gap)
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
		-- The form's room: the body's, and the foot's under it when the page
		-- keeps none.
		local formH = bodyH - y + (if footless then m.gap + m.foot else 0)
		formHolder.Position = UDim2.fromOffset(0, y)
		formHolder.Size = UDim2.fromOffset(contentW, math.max(formH, 0))
		if builder then
			local made = builder(formHolder, contentW, false, nil, formH)
			form = made
			fills = made.fills
			if fills then
				made.root.Size = UDim2.fromOffset(contentW, formH)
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
		action.root.Visible = a ~= "none" and not footless
		if a == "buy" then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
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
		Motion.arrive(cash.root, Vector2.new(0, -Theme.slide))
		Motion.arrive(frame, Vector2.new(0, Theme.slide))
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
		barFoot = panelY,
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
