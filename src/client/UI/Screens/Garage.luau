--!strict
-- The garage's screen in the "Sunset hajwala" theme (docs/ui-direction.md;
-- ref/garage-store-presentation.md §11): the first screen rebuilt in the
-- overhaul, from Theme and UI/Components only. The car is the hero and
-- nothing stands over it:
--
--   top     EXIT, GARAGE كراج, the car's name and drive, the cash
--   left    the categories, a rail of words (the picked one a light block)
--   bottom  the category's sub-tabs, then its items in one row that
--           scrolls sideways
--   right   REV (held) over the one big action: BUY, DRIVE THIS
--
-- It is a layout in the sense of Garage/Looks/Types: GaragePanel owns every
-- choice and the talk with the server and hands them here through `ctx`;
-- this draws them and hands taps back. In a right-to-left language the
-- whole frame mirrors: the rail on the right, the action on the left, the
-- row running from the right (the car, the camera and numbers do not).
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

local Garage = {}

-- The frame's measures, reference pixels, for a phone and for a PC.
type Metrics = {
	margin: number,
	top: number, -- the top bar's height
	railW: number,
	railRow: number, -- a category's row at most; less when seven do not fit
	subH: number, -- the sub-tabs' height
	subW: number,
	cardW: number,
	cardH: number,
	actionW: number,
	actionH: number,
	revW: number,
	revH: number,
	gap: number,
}
local PHONE: Metrics = {
	margin = 10,
	top = 40,
	railW = 150,
	railRow = 30,
	subH = 28,
	subW = 96,
	cardW = 84,
	cardH = 100,
	actionW = 196,
	actionH = 54,
	revW = 92,
	revH = 46,
	gap = 8,
}
local PC: Metrics = {
	margin = 20,
	top = 52,
	railW = 196,
	railRow = 42,
	subH = 34,
	subW = 124,
	cardW = 108,
	cardH = 132,
	actionW = 268,
	actionH = 66,
	revW = 116,
	revH = 54,
	gap = 10,
}
-- A banner's card (a sun strip, a plate) and a car's are this much wider.
local WIDE = 1.5
local CAR = 1.7

-- The rarity of an entry's item; nil for a car or a plate.
local function tierOf(e: Types.Entry): string?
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
	-- Where a piece `w` wide sits when it is `x` from the leading edge.
	local function X(x: number, w: number): number
		return if rtl then room.X - x - w else x
	end

	local root = Make.frame(gui, "Garage")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	----------------------------------------------------------------
	-- The top bar.
	----------------------------------------------------------------
	local top = Make.frame(root, "Top")
	top.Position = UDim2.fromOffset(m.margin, m.margin)
	top.Size = UDim2.fromOffset(room.X - 2 * m.margin, m.top)
	local exitW = if touch then 92 else 112
	local exit = Button.new(top, {
		text = "×  " .. Loc.t("garage.exit"),
		kind = "quiet",
		width = exitW,
		height = m.top,
		style = Theme.type.label,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	exit.root.Name = "Exit"
	exit.root.Position = UDim2.fromOffset(X(0, exitW) - (if rtl then m.margin * 2 else 0), 0)

	-- The place (small, in both languages), then the car and its drive.
	local titleX = exitW + m.gap + 4
	local titles = Make.frame(top, "Titles")
	titles.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	titles.Position = UDim2.new(if rtl then 1 else 0, if rtl then -titleX else titleX, 0, 0)
	titles.AutomaticSize = Enum.AutomaticSize.X
	titles.Size = UDim2.fromOffset(0, m.top)
	Make.list(titles, false, m.gap, rtl)
	local en, ar = Loc.both("garage.title")
	local place = Make.text(titles, "Place", en, Theme.type.label, Theme.color.textDim)
	place.LayoutOrder = if rtl then 5 else 1
	place.AutomaticSize = Enum.AutomaticSize.X
	place.Size = UDim2.fromOffset(0, m.top)
	place.TextTruncate = Enum.TextTruncate.None
	local placeAr = Make.text(titles, "PlaceAr", ar, Theme.type.arabic, Theme.color.gold)
	placeAr.LayoutOrder = if rtl then 4 else 2
	placeAr.AutomaticSize = Enum.AutomaticSize.X
	placeAr.Size = UDim2.fromOffset(0, m.top)
	placeAr.TextTruncate = Enum.TextTruncate.None
	local carName = Make.text(titles, "Car", "", if touch then Theme.type.title else Theme.type.hero)
	carName.LayoutOrder = 3
	carName.AutomaticSize = Enum.AutomaticSize.X
	carName.Size = UDim2.fromOffset(0, m.top)
	carName.TextTruncate = Enum.TextTruncate.None
	local chip = Make.frame(titles, "Drive", Theme.color.ground, Theme.alpha.panel)
	chip.LayoutOrder = if rtl then 2 else 4
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, math.floor(m.top * 0.5))
	Make.corner(chip, Theme.radius.pill)
	Make.stroke(chip, Theme.color.line, Theme.stroke.hair, 0)
	Make.pad(chip, 0, 9, 0, 9)
	local chipText = Make.text(chip, "Text", "", Theme.type.small)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None

	local cash = CurrencyChip.new(top, math.floor(m.top * 0.82))
	cash.root.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
	cash.root.Position = UDim2.new(if rtl then 0 else 1, 0, 0.5, 0)

	----------------------------------------------------------------
	-- The bottom: sub-tabs, the items' row, and the action beside it.
	----------------------------------------------------------------
	local rowW = room.X - 2 * m.margin - m.actionW - m.gap
	local stripH = m.cardH + 2 * m.gap
	local stripY = room.Y - m.margin - stripH
	local strip = Panel.new(root, "Strip", { glass = true })
	strip.Position = UDim2.fromOffset(X(m.margin, rowW), stripY)
	strip.Size = UDim2.fromOffset(rowW, stripH)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Scroll"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(m.gap, 0)
	scroll.Size = UDim2.new(1, -2 * m.gap, 1, 0)
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = if touch then 0 else 3
	scroll.ScrollBarImageColor3 = Theme.color.gold
	scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	scroll.Parent = strip
	local list = Make.list(scroll, false, m.gap, rtl)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	-- Room at each end, so a card stepping out is not cut by the panel.
	Make.pad(scroll, 0, 6, 0, 6)
	-- A PC's wheel turns the row (a ScrollingFrame only wheels up and down).
	scroll.InputChanged:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local step = (m.cardW + m.gap) * 2 * -input.Position.Z
			local max = math.max(scroll.AbsoluteCanvasSize.X - scroll.AbsoluteSize.X, 0) / s
			local to = math.clamp(scroll.CanvasPosition.X / s + step, 0, max) * s
			Motion.play(scroll, Theme.motion.panel, { CanvasPosition = Vector2.new(to, 0) })
		end
	end)

	-- Over the row: the sub-tabs, a note, and SHOP PLATES at the far end.
	local subY = stripY - m.gap - m.subH
	local subs = TabBar.new(root, {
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
	local shopW = if touch then 122 else 150
	local shop = Button.new(root, {
		text = Loc.t("garage.shopPlates"),
		kind = "secondary",
		width = shopW,
		height = m.subH,
		style = Theme.type.label,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.extra()
			end
		end,
	})
	shop.root.Name = "Extra"
	shop.root.Position = UDim2.fromOffset(X(m.margin + rowW - shopW, shopW), subY)
	local note = Make.text(root, "Note", "", Theme.type.small, Theme.color.textDim)
	note.TextXAlignment = if rtl then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right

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
	action.root.Position = UDim2.fromOffset(X(room.X - m.margin - m.actionW, m.actionW), room.Y - m.margin - m.actionH)
	-- REV's place: over the action, on its outer edge, a finger's width
	-- clear of BUY (the spec §8.2).
	local revSlot = Make.frame(root, "RevSlot")
	revSlot.Position = UDim2.fromOffset(X(room.X - m.margin - m.revW, m.revW), room.Y - m.margin - m.actionH - m.gap - 6 - m.revH)
	revSlot.Size = UDim2.fromOffset(m.revW, m.revH)

	----------------------------------------------------------------
	-- The rail: the categories.
	----------------------------------------------------------------
	local railTop = m.margin + m.top + m.gap
	local railRoom = subY - m.gap - railTop
	local n = math.max(#ctx.tabs, 1)
	local railGap = 2
	local railRow = math.min(m.railRow, math.floor((railRoom - (n - 1) * railGap) / n))
	local rail = TabBar.new(root, {
		vertical = true,
		width = m.railW,
		height = railRow,
		gap = railGap,
		style = if touch then Theme.type.label else Theme.type.title,
		rtl = rtl,
		onPick = function(id: string)
			if not ctx.busy() then
				ctx.act.tab(id)
			end
		end,
	})
	rail.root.Name = "Rail"
	rail.root.Position = UDim2.fromOffset(X(m.margin, m.railW), railTop)
	local railTabs: { TabBar.Tab } = {}
	for _, t in ctx.tabs do
		table.insert(railTabs, { id = t.id, label = Loc.t("garage.tab." .. t.id, nil, t.label), sub = if rtl then nil else t.arabic })
	end
	rail.set(railTabs)

	-- The room round the car, for a controller that wants it (the old
	-- layouts' `stage`): between the rail and the right edge, over the row.
	local stage = Make.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(X(m.margin + m.railW + m.gap, 0), railTop)
	stage.Size = UDim2.fromOffset(math.max(room.X - 2 * m.margin - m.railW - m.gap, 0), math.max(subY - railTop, 0))

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil

	local function fill()
		for _, c in scroll:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		scroll.CanvasPosition = Vector2.zero

		local defs = ctx.views()
		local subTabs: { TabBar.Tab } = {}
		for _, d in defs do
			table.insert(subTabs, { id = d.id, label = Loc.t("garage.view." .. d.id, nil, d.label) })
		end
		subs.set(subTabs)
		local subsW = subs.root.Size.X.Offset
		subs.root.Position = UDim2.fromOffset(X(m.margin, subsW), subY)
		subs.root.Visible = #defs > 1
		local extra = ctx.extra()
		shop.root.Visible = extra == "shop"
		-- The note takes what is left between the two.
		local left = m.margin + (if #defs > 1 then subsW + m.gap else 0)
		local right = m.margin + rowW - (if extra == "shop" then shopW + m.gap else 0)
		note.Position = UDim2.fromOffset(X(left, math.max(right - left, 0)), subY)
		note.Size = UDim2.fromOffset(math.max(right - left, 0), m.subH)

		for i, e in ctx.entries() do
			local w = if e.shape == "car" then math.floor(m.cardW * CAR) elseif e.shape == "wide" then math.floor(m.cardW * WIDE) else m.cardW
			local card = ItemCard.new(scroll, {
				width = w,
				height = m.cardH,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				round = e.shape == "swatch",
				wide = e.shape == "wide" or e.shape == "car",
			})
			card.root.Name = "Item_" .. e.key
			card.root.LayoutOrder = i
			local item: Shown = { entry = e, card = card }
			table.insert(shown, item)
			byKey[e.key] = item
			ctx.tap(card.root, scroll, function()
				ctx.act.entry(e)
			end, card.press)
			local peek = ctx.peek
			if peek then
				Hover.watch(card.root, function(over: boolean)
					peek(if over then e else nil)
				end)
			end
		end
	end

	local function refresh()
		rail.pick(ctx.tab())
		if #ctx.views() > 1 then
			subs.pick(ctx.view())
		end
		local nt = ctx.note()
		note.Text = nt or ""
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: ItemCard.WordKind = "none"
			local word = st.word
			if st.kind == "oncar" then
				kind, word = "yours", Loc.t("state.onCar")
			elseif st.kind == "owned" then
				-- A car's "DRIVING" comes ready-worded; an item's is OWNED.
				kind = "yours"
				word = if item.entry.slot == nil then (string.gsub(st.word, "^✓%s*", "")) else Loc.t("state.owned")
			elseif st.kind == "price" then
				kind = "price"
			elseif st.kind == "robux" then
				kind = "other"
			elseif st.kind == "note" then
				kind = "note"
			end
			item.card.set({ picked = st.chosen, disabled = st.disabled, word = word, wordKind = kind })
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
			-- Nothing to do: it says where things stand and stays quiet.
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText(f.label or Loc.t("action.onCar"))
		end

		carName.Text = ctx.carName()
		local drive = ctx.carDrive()
		chip.Visible = drive ~= ""
		chipText.Text = drive
	end

	-- Scrolls `key`'s card into the row's window.
	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.X - scroll.AbsolutePosition.X + scroll.CanvasPosition.X
		local w = c.AbsoluteSize.X
		local win = scroll.AbsoluteSize.X
		local pos = scroll.CanvasPosition.X
		if at < pos then
			Motion.play(scroll, Theme.motion.panel, { CanvasPosition = Vector2.new(math.max(at - m.gap * s, 0), 0) })
		elseif at + w > pos + win then
			Motion.play(scroll, Theme.motion.panel, { CanvasPosition = Vector2.new(at + w - win + m.gap * s, 0) })
		end
	end

	-- Coming in: the bar from above, the rail from its side, the row and
	-- the action up from below. Leaving is the fade GarageView already does.
	local function intro(switch: boolean)
		if switch then
			return
		end
		local side = if rtl then Theme.slide else -Theme.slide
		Motion.arrive(top, Vector2.new(0, -Theme.slide))
		Motion.arrive(rail.root, Vector2.new(side, 0))
		Motion.arrive(strip, Vector2.new(0, Theme.slide))
		Motion.arrive(subs.root, Vector2.new(0, Theme.slide))
		Motion.arrive(action.root, Vector2.new(0, Theme.slide))
		Motion.arrive(revSlot, Vector2.new(0, Theme.slide))
	end

	return {
		root = root,
		stage = stage,
		revSlot = revSlot,
		scale = s,
		-- Where the top bar ends, reference pixels: a toast sits under it.
		barFoot = m.margin + m.top + m.gap,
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
		outro = function(): number
			return 0
		end,
	}
end

Garage.layout = {
	id = "sunset",
	name = "SUNSET",
	build = build,
} :: Types.Layout

return Garage
