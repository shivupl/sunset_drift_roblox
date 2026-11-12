--!strict
-- The garage's screen in the "Sunset hajwala" theme (docs/ui-direction.md;
-- ref/garage-store-presentation.md §11): the first screen rebuilt in the
-- overhaul, from Theme and UI/Components only. Three frames: a PC's, below,
-- and a phone's two: "two thumbs" (`buildThumbs`, the owner's pick of
-- 2026-11-12 and a phone's first) and the side panel (`buildSide`, the pick
-- before it). In the first (a PC's, and a phone's third) the car is the
-- hero and nothing stands over it:
--
--   top     level with Roblox's buttons, as on every screen (Chrome): the
--           ‹ GARAGE كراج block, which is the way out, the car's name and
--           drive beside it, the cash in the corner. The owner, 2026-11-12,
--           of this frame on their phone: "the coins marker on top right
--           should stay uniform everywhere ... as should some top bar menu
--           items"; of its own bar (EXIT, LAYOUT, GARAGE, the car): "this
--           stuff can be moved". It was a bar of its own under Roblox's row.
--   left    the categories, a rail of words down the whole side (the picked
--           one a light block); on a phone LAYOUT at its foot
--   bottom  right of the rail ("the bottom bar should be more to the right
--           to make room for buttons on the left"): the category's sub-tabs,
--           then its items in one row that scrolls sideways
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
local ItemRow = require(Components:WaitForChild("ItemRow"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Chrome = require(UI:WaitForChild("Chrome"))
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local TopBar = require(Client:WaitForChild("TopBar"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local Garage = {}

-- The frame's measures, reference pixels, for a phone and for a PC.
type Metrics = {
	margin: number,
	railW: number,
	railRow: number, -- a category's row at most; less when seven do not fit
	swapH: number, -- LAYOUT, at the rail's foot on a phone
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
	railW = 150,
	-- A finger's row now the rail has the side's whole height (it was 30,
	-- squeezed between the frame's own bar and the sub-tabs).
	railRow = 44,
	swapH = 36,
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
	railW = 196,
	railRow = 42,
	swapH = 0,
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
	-- The top: the title and the cash level with Roblox's buttons (Chrome),
	-- the car and its drive beside the title.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local rowLeft = TopBar.rowLeft()
	local onRow = up ~= nil and rowLeft ~= nil
	local middle = m.margin + math.floor(rowH / 2)
	local titleX = m.margin
	-- Where the frame's own pieces start: at the gui's top when the title
	-- and the cash stand in Roblox's row over it.
	local bodyY = m.margin
	if up and rowLeft then
		-- Beside Roblox's buttons, which keep to the left in every language.
		middle = up
		titleX = math.max((rowLeft - gui.AbsolutePosition.X) / s, 0)
	else
		-- No top bar over this gui: a row of the frame's own.
		bodyY = m.margin + rowH + m.gap
	end
	local headRight = rtl and not onRow
	-- A holder with no size: what stands in it is placed from the root's
	-- corner, and comes in as one piece.
	local top = Make.frame(root, "Top")
	top.Size = UDim2.fromOffset(room.X, 0)
	local head = Make.frame(top, "Head")
	head.AnchorPoint = Vector2.new(if headRight then 1 else 0, 0.5)
	head.Position = UDim2.fromOffset(if headRight then room.X - titleX else titleX, middle)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, rowH)
	Make.list(head, false, 4, headRight)
	local title = Chrome.title(head, {
		key = "garage.title",
		height = rowH,
		rtl = headRight,
		onBack = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	title.LayoutOrder = if headRight then 2 else 1
	-- The car and its drive on a block of their own beside the title: bare
	-- lettering there stood on the car itself whenever the camera came in
	-- close (the owner's phone, 2026-11-12, the exhaust's view).
	local carBlock = Make.frame(head, "CarBlock")
	carBlock.LayoutOrder = if headRight then 1 else 2
	carBlock.AutomaticSize = Enum.AutomaticSize.X
	carBlock.Size = UDim2.fromOffset(0, rowH)
	Make.solid(carBlock)
	local carBack = Make.slant(carBlock, "Back", rowH, Theme.color.block, Theme.alpha.block)
	carBack.Size = UDim2.fromScale(1, 1)
	local carRow = Make.frame(carBlock, "Row")
	carRow.AutomaticSize = Enum.AutomaticSize.X
	carRow.Size = UDim2.fromOffset(0, rowH)
	local carLean = Make.lean(rowH)
	Make.pad(carRow, 0, carLean + 6, 0, carLean + 6)
	Make.list(carRow, false, m.gap, headRight)
	local carName = Make.text(carRow, "Car", "", if touch then Theme.type.title else Theme.type.hero)
	carName.LayoutOrder = if headRight then 2 else 1
	carName.AutomaticSize = Enum.AutomaticSize.X
	carName.Size = UDim2.fromOffset(0, rowH)
	carName.TextTruncate = Enum.TextTruncate.None
	local chip = Make.frame(carRow, "Drive", Theme.color.panelHi, 0)
	chip.LayoutOrder = if headRight then 1 else 2
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, math.floor(rowH * 0.46))
	Make.corner(chip, Theme.radius.sm)
	Make.pad(chip, 0, 9, 0, 9)
	local chipText = Make.text(chip, "Text", "", Theme.type.small)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None

	local cash = Chrome.cash(top, touch, headRight, room.X, middle)

	-- On a phone, LAYOUT at the rail's foot: to the garage's other frame (the
	-- side panel), while a phone keeps both (the owner, 2026-11-12).
	local swapRoom = 0
	local swapButton: Button.Button? = nil
	if touch then
		swapRoom = m.swapH + m.gap
		local swap = Button.new(root, {
			text = Loc.t("garage.layout", nil, "LAYOUT"),
			kind = "block",
			width = m.railW,
			height = m.swapH,
			style = Theme.type.label,
			onActivated = function()
				if not ctx.busy() then
					ctx.act.nextLayout()
				end
			end,
		})
		swap.root.Name = "Layout"
		swap.root.Position = UDim2.fromOffset(X(m.margin, m.railW), room.Y - m.margin - m.swapH)
		swapButton = swap
	end

	----------------------------------------------------------------
	-- The bottom: sub-tabs, the items' row, and the action beside it.
	----------------------------------------------------------------
	-- The row starts right of the rail, which has the left side to itself.
	local rowX = m.margin + m.railW + m.gap
	local rowW = room.X - rowX - m.margin - m.actionW - m.gap
	local stripH = m.cardH + 2 * m.gap
	local stripY = room.Y - m.margin - stripH
	local strip = Panel.new(root, "Strip", { glass = true })
	strip.Position = UDim2.fromOffset(X(rowX, rowW), stripY)
	strip.Size = UDim2.fromOffset(rowW, stripH)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Scroll"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	-- The row's window stops short of the strip's far end, where MORE stands.
	local moreW = if touch then 26 else 30
	local windowW = rowW - 2 * m.gap - moreW
	scroll.Position = UDim2.fromOffset(if rtl then m.gap + moreW else m.gap, 0)
	scroll.Size = UDim2.fromOffset(windowW, stripH)
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.new()
	scroll.ScrollBarThickness = if touch then 0 else 3
	scroll.ScrollBarImageColor3 = Theme.color.gold
	-- At 0 thick a hairline still draws: cleared on a phone.
	scroll.ScrollBarImageTransparency = if touch then 1 else 0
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

	-- MORE: the row's far end, a › while there are cards past the window (a
	-- tap brings the next ones in). The cards are fitted so the window holds
	-- a whole number of them: a card cut in half by the strip's edge read as
	-- the row overflowing (the owner's phone, 2026-11-12), and this says
	-- "there are more" in its place.
	local more = Instance.new("TextButton")
	more.Name = "More"
	more.AutoButtonColor = false
	more.BackgroundTransparency = 1
	more.Text = if rtl then "‹" else "›"
	more.FontFace = Theme.type.hero.font
	more.TextSize = if touch then 30 else 34
	more.TextColor3 = Theme.color.text
	more.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	more.Position = UDim2.new(if rtl then 0 else 1, 0, 0, 0)
	more.Size = UDim2.new(0, moreW + m.gap, 1, -6)
	more.Parent = strip
	local function paintMore()
		local past = scroll.AbsoluteCanvasSize.X - scroll.AbsoluteSize.X - scroll.CanvasPosition.X
		more.Visible = past > 4
	end
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(paintMore)
	scroll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(paintMore)
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(paintMore)
	more.Activated:Connect(function()
		local max = math.max(scroll.AbsoluteCanvasSize.X - scroll.AbsoluteSize.X, 0)
		local to = math.clamp(scroll.CanvasPosition.X + scroll.AbsoluteSize.X, 0, max)
		Motion.play(scroll, Theme.motion.panel, { CanvasPosition = Vector2.new(to, 0) })
	end)
	-- A card's width so that a whole number of them fills the window: the
	-- nearest count to what `base` wide cards would give.
	local function fitted(base: number): number
		local inner = windowW - 12 -- the scroll's own padding
		local count = math.max(1, math.floor((inner + m.gap) / (base + m.gap) + 0.35))
		return math.floor((inner - (count - 1) * m.gap) / count)
	end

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
	shop.root.Position = UDim2.fromOffset(X(rowX + rowW - shopW, shopW), subY)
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
	local railTop = bodyY
	local railRoom = room.Y - m.margin - swapRoom - railTop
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
		subs.root.Position = UDim2.fromOffset(X(rowX, subsW), subY)
		subs.root.Visible = #defs > 1
		local extra = ctx.extra()
		shop.root.Visible = extra == "shop"
		-- The note takes what is left between the two.
		local left = rowX + (if #defs > 1 then subsW + m.gap else 0)
		local right = rowX + rowW - (if extra == "shop" then shopW + m.gap else 0)
		note.Position = UDim2.fromOffset(X(left, math.max(right - left, 0)), subY)
		note.Size = UDim2.fromOffset(math.max(right - left, 0), m.subH)

		for i, e in ctx.entries() do
			local w = fitted(if e.shape == "car" then math.floor(m.cardW * CAR) elseif e.shape == "wide" then math.floor(m.cardW * WIDE) else m.cardW)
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
			action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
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

		-- In capitals, as the phone's frames and the car menu have it.
		carName.Text = string.upper(ctx.carName())
		local drive = ctx.carDrive()
		chip.Visible = drive ~= ""
		chipText.Text = drive
		carBlock.Visible = carName.Text ~= ""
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
		if swapButton then
			Motion.arrive(swapButton.root, Vector2.new(side, 0))
		end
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
		-- Where the top ends, reference pixels: a toast sits under it.
		barFoot = bodyY,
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

------------------------------------------------------------------------
-- The phone's garage: a side panel (the owner's pick of 2026-11-12,
-- concept garage_D: "for phone this looks awsoem - pc i think i like what
-- we have"). The car has the left two thirds to itself:
--
--   top     as on every screen (Chrome): the ‹ GARAGE كراج block beside
--           Roblox's buttons, which is the way out, and the cash in the
--           corner. (It was GARAGE on a light block at the panel's head and
--           a separate EXIT under Roblox's buttons; the owner, 2026-11-12:
--           "uniformity throughout all the UI menus everywhere is
--           essential".)
--   panel   down the right side, from the screen's top: the car's name and
--           drive, the category's sub-tabs, its items as a grid three
--           across that scrolls, and REV beside the one action
--   rail    the categories as tiles on the panel's outer edge, each an icon
--           over its word, the picked one light
--   LAYOUT  a dark block on the left, under Roblox's buttons: to the other
--           frame, while a phone keeps both
--
-- The panel keeps the right in every language: Roblox's buttons keep the
-- left, and the cash the corner.
------------------------------------------------------------------------

-- Measured off the concept (garage_D, 1584 x 672), as shares of the screen's
-- width; the panel is wider than the concept's 0.30 so three cards across
-- carry names that read on a phone.
local SIDE = {
	panel = 0.36,
	panelMin = 300,
	panelMax = 430,
	rail = 56, -- a category's tile, wide
	railTile = 58, -- and tall at most
	pad = 12,
	gap = 8,
	top = 6, -- under Roblox's row
	nameH = 30,
	subH = 34,
	footH = 46,
	foot = 10, -- under the action
	rev = 0.32, -- REV's share of the foot
	iconSize = 26,
	exitW = 104, -- LAYOUT's width (EXIT's, before the title took its job)
	swapH = 36,
	cols = 3,
	-- A banner's card or a car's: two across.
	wideCols = 2,
}

local function buildSide(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = SIDE
	local s, room = Theme.fit(touch, ctx.screen)

	local root = Make.frame(gui, "Garage")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- How far over this gui's top the screen starts (Roblox's top bar), and
	-- the middle of Roblox's row there; without one the panel's head is a
	-- row of its own.
	local rowH = Chrome.rowHeight(touch)
	local onRow = Chrome.rowMiddle(gui, s)
	local middle = m.top + math.floor(rowH / 2)
	local up = 0
	local bodyY = m.top
	if onRow then
		middle = onRow
		up = math.ceil(-onRow + rowH)
	else
		bodyY = m.top + rowH + m.gap
	end

	local panelW = math.clamp(math.floor(room.X * m.panel), m.panelMin, m.panelMax)
	local panelX = room.X - panelW
	local innerW = panelW - 2 * m.pad
	local panel = Make.frame(root, "Panel", Theme.color.block, Theme.alpha.block)
	-- Past the screen's top, foot and side: the panel is its whole edge, out
	-- through a notch's strip too (the gui stops at the safe area, and
	-- clipped the panel there with the world showing beside it: the owner's
	-- phone, 2026-11-12; UIKit.edgeToEdge has the story).
	gui.ClipToDeviceSafeArea = false
	panel.Position = UDim2.fromOffset(panelX, -up)
	panel.Size = UDim2.fromOffset(panelW + room.X, room.Y + up + room.Y)
	panel.ZIndex = 2
	Make.solid(panel)
	-- What stands in the panel, in the root's own measure.
	local body = Make.frame(root, "Body")
	body.Position = UDim2.fromOffset(panelX, 0)
	body.Size = UDim2.fromOffset(panelW, room.Y)
	body.ZIndex = 3

	-- The head: the title beside Roblox's buttons, the cash in the corner.
	local rowLeft = TopBar.rowLeft()
	local title = Chrome.title(root, {
		key = "garage.title",
		height = rowH,
		rtl = false,
		onBack = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromOffset(if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / s, 0) else 4, middle)
	title.ZIndex = 3
	local cash = Chrome.cash(root, touch, false, room.X, middle)
	cash.root.ZIndex = 3
	for _, d in cash.root:GetDescendants() do
		if d:IsA("GuiObject") then
			d.ZIndex = 3
		end
	end

	-- The car and its drive.
	local carName = Make.text(body, "Car", "", Theme.type.title)
	carName.Position = UDim2.fromOffset(m.pad, bodyY)
	carName.Size = UDim2.fromOffset(innerW - 60, m.nameH)
	local chip = Make.frame(body, "Drive", Theme.color.panelHi, 0)
	chip.AnchorPoint = Vector2.new(1, 0.5)
	chip.Position = UDim2.fromOffset(panelW - m.pad, bodyY + math.floor(m.nameH / 2))
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, 22)
	Make.corner(chip, Theme.radius.sm)
	Make.pad(chip, 0, 9, 0, 9)
	local chipText = Make.text(chip, "Text", "", Theme.type.label)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None

	-- The sub-tabs' row (built on fill: their count sets their width), a
	-- note in what they leave, SHOP PLATES at its end.
	local subY = bodyY + m.nameH + 6
	local subHolder = Make.frame(body, "Subs")
	subHolder.Position = UDim2.fromOffset(m.pad, subY)
	subHolder.Size = UDim2.fromOffset(innerW, m.subH)
	local subs: TabBar.Bar? = nil
	local shopW = 122
	local shop = Button.new(body, {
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
	shop.root.Position = UDim2.fromOffset(panelW - m.pad - shopW, subY)
	local note = Make.text(body, "Note", "", Theme.type.small, Theme.color.textDim)

	-- The foot: REV, then the action.
	local footY = room.Y - m.foot - m.footH
	local revW = math.floor(innerW * m.rev)
	local revSlot = Make.frame(body, "RevSlot")
	revSlot.Position = UDim2.fromOffset(m.pad, footY)
	revSlot.Size = UDim2.fromOffset(revW, m.footH)
	local actionW = innerW - revW - 2
	local action = Button.new(body, {
		text = "",
		kind = "primary",
		width = actionW,
		height = m.footH,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(m.pad + revW + 2, footY)

	-- The items: a grid that scrolls, under the sub-tabs' row (or in its
	-- place, when a category has nothing to put on it: `fill`).
	local inset = 5
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageTransparency = 1
	grid.Parent = body
	local cells = Instance.new("UIGridLayout")
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.CellPadding = UDim2.fromOffset(m.gap, m.gap)
	cells.Parent = grid
	Make.pad(grid, inset, inset, inset, inset)

	-- The rail: a tile a category, tucked under the panel's edge.
	type Tile = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel }
	local tiles: { Tile } = {}
	local n = math.max(#ctx.tabs, 1)
	local railGap = 3
	-- From under the top to the action's foot, the same margin from the
	-- screen's bottom edge as the action keeps: on the owner's phone the gui
	-- runs to the very edge, and a rail fitted to its whole height put the
	-- last tile's word on the glass's rim (2026-11-12).
	local railRoom = room.Y - bodyY - m.foot
	local tileH = math.min(m.railTile, math.floor((railRoom - (n - 1) * railGap) / n))
	local railX = panelX - m.rail
	local railY = bodyY + math.floor((railRoom - (n * tileH + (n - 1) * railGap)) / 2)
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(railX, railY)
	rail.Size = UDim2.fromOffset(m.rail + 10, n * tileH + (n - 1) * railGap)
	for i, t in ctx.tabs do
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.Position = UDim2.fromOffset(0, (i - 1) * (tileH + railGap))
		-- Ten more than it shows: its inner corners sit under the panel.
		b.Size = UDim2.fromOffset(m.rail + 10, tileH)
		Make.corner(b, Theme.radius.md)
		Make.solid(b)
		b.Parent = rail
		local iconS = math.min(m.iconSize, tileH - 22)
		local icon = Make.image(b, "Icon", Make.art.garageIcons)
		-- The cell cut to its drawing (the sheet keeps a margin round each).
		local cell, crop = Make.art.garageIconCell, Make.art.garageIconCrop
		icon.ImageRectSize = Vector2.new(cell - 2 * crop, cell - 2 * crop)
		icon.ImageRectOffset = Vector2.new(t.icon * cell + crop, crop)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromOffset(math.floor(m.rail / 2), math.floor((tileH - iconS - 14) / 2))
		icon.Size = UDim2.fromOffset(iconS, iconS)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
		label.Position = UDim2.fromOffset(2, math.floor((tileH - iconS - 14) / 2) + iconS + 1)
		label.Size = UDim2.fromOffset(m.rail - 4, 13)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 11
		cap.MinTextSize = 7
		cap.Parent = label
		table.insert(tiles, { id = t.id, button = b, icon = icon, label = label })
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
	end

	-- LAYOUT, on the left under Roblox's buttons: to the garage's other
	-- frame, while a phone keeps both.
	local swapY = if onRow then m.top + 4 else m.top + rowH + m.gap
	local swap = Button.new(root, {
		text = Loc.t("garage.layout", nil, "LAYOUT"),
		kind = "block",
		width = m.exitW,
		height = m.swapH,
		style = Theme.type.label,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.nextLayout()
			end
		end,
	})
	swap.root.Name = "Layout"
	swap.root.Position = UDim2.fromOffset(4, swapY)

	-- The car's room: everything left of the rail.
	local stage = Make.frame(root, "Stage")
	stage.Size = UDim2.fromOffset(math.max(railX, 0), room.Y)

	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	local cols = m.cols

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

		-- The sub-tabs share the row; alone, a category has none.
		local old = subs
		if old then
			old.root:Destroy()
			subs = nil
		end
		local defs = ctx.views()
		local extra = ctx.extra()
		shop.root.Visible = extra == "shop"
		local rowW = innerW - (if extra == "shop" then shopW + m.gap else 0)
		if #defs > 1 then
			local bar = TabBar.new(subHolder, {
				vertical = false,
				width = math.floor((rowW - 4 * (#defs - 1)) / #defs),
				height = m.subH,
				gap = 4,
				onPick = function(id: string)
					if not ctx.busy() then
						ctx.act.view(id)
					end
				end,
			})
			local subTabs: { TabBar.Tab } = {}
			for _, d in defs do
				table.insert(subTabs, { id = d.id, label = Loc.t("garage.view." .. d.id, nil, d.label) })
			end
			bar.set(subTabs)
			subs = bar
		end
		local noted = (ctx.note() or "") ~= ""
		note.Visible = #defs <= 1
		note.Position = UDim2.fromOffset(m.pad, subY)
		note.Size = UDim2.fromOffset(rowW, m.subH)
		-- With nothing on that row (MY CARS: no sub-tabs, no note, no SHOP
		-- PLATES) the grid takes it: it stood empty over the cards on the
		-- owner's phone (2026-11-12). Two rows in sight either way.
		local rowUsed = #defs > 1 or extra == "shop" or noted
		local gridY = if rowUsed then subY + m.subH + m.gap else subY
		local gridH = footY - m.gap - gridY
		grid.Position = UDim2.fromOffset(m.pad - inset, gridY)
		grid.Size = UDim2.fromOffset(innerW + 2 * inset, gridH)
		local cardH = math.floor((gridH - 2 * inset - m.gap) / 2)

		local entries = ctx.entries()
		local first = entries[1]
		local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
		cols = if wide then m.wideCols else m.cols
		local cw = math.floor((innerW - m.gap * (cols - 1)) / cols)
		cells.CellSize = UDim2.fromOffset(cw, cardH)
		for i, e in entries do
			local card = ItemCard.new(grid, {
				width = cw,
				height = cardH,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				round = e.shape == "swatch",
				wide = e.shape == "wide" or e.shape == "car",
				-- A car's photo as big as its card lets it be.
				big = e.shape == "car",
				still = true,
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
		local tab = ctx.tab()
		for _, t in tiles do
			local on = t.id == tab
			t.button.BackgroundColor3 = if on then Theme.color.text else Theme.color.block
			t.button.BackgroundTransparency = if on then 0 else Theme.alpha.block
			t.icon.ImageColor3 = if on then Theme.color.ink else Theme.color.text
			t.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
		end
		local bar = subs
		if bar then
			bar.pick(ctx.view())
		end
		note.Text = ctx.note() or ""
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: ItemCard.WordKind = "none"
			local word = st.word
			if st.kind == "oncar" then
				kind, word = "yours", Loc.t("state.onCar")
			elseif st.kind == "owned" then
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

		carName.Text = string.upper(ctx.carName())
		local drive = ctx.carDrive()
		chip.Visible = drive ~= ""
		chipText.Text = drive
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

	-- Coming in: the panel and its rail from their side, the title and
	-- LAYOUT from theirs.
	local function intro(switch: boolean)
		if switch then
			return
		end
		for _, piece in { panel, body, rail, cash.root } :: { GuiObject } do
			Motion.arrive(piece, Vector2.new(Theme.slide, 0))
		end
		Motion.arrive(title, Vector2.new(-Theme.slide, 0))
		Motion.arrive(swap.root, Vector2.new(-Theme.slide, 0))
	end

	return {
		root = root,
		stage = stage,
		revSlot = revSlot,
		scale = s,
		barFoot = swapY + m.swapH + 10,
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
			root:Destroy()
		end,
		intro = intro,
		outro = function(): number
			return 0
		end,
	}
end

------------------------------------------------------------------------
-- The phone's garage, "two thumbs" (the owner's pick of 2026-11-12, concept
-- garage_C: "for mobile only - this could be good i think : maybe just find
-- a way to clean up the right side menu a bit"). The car stands in the
-- middle of the screen with a column under each thumb:
--
--   top     as on every screen (Chrome): the ‹ GARAGE كراج block beside
--           Roblox's buttons, which is the way out, and the cash in the
--           corner
--   left    under Roblox's buttons, the categories as tiles two across,
--           each an icon over its word, the picked one light; LAYOUT (to a
--           phone's other frames, while it keeps them) in the grid's spare
--           cell
--   right   under the cash, ONE panel: the sub-tabs across its head, then
--           the items as flat rows (ItemRow: picture, name, price or ON
--           CAR), parted by hairlines. The concept's column was a strip of
--           tabs over loose cards with a scroll bar beside them and the
--           last card cut by the screen's edge; cleaned up, the rows are
--           fitted so a whole number of them shows, nothing has an outline
--           of its own but the picked row (a light block), and a small ⌄
--           at the panel's foot says there are more in place of the bar
--   middle  the car's name and drive under the top, REV beside the one
--           action at the foot
--
-- The columns keep their sides in every language: Roblox's buttons keep the
-- left and the cash the right.
------------------------------------------------------------------------

-- Measured off the concept (garage_C, 1584 x 672), in reference pixels.
local THUMBS = {
	margin = 10,
	-- The panel's right edge is the cash's over it (Chrome's 13).
	right = 13,
	top = 6, -- under Roblox's row
	foot = 10, -- from the screen's bottom edge
	gap = 8,
	-- The left: a category's tile (the concept's are 0.079 of the screen
	-- wide), as tall as four rows of them let it be, at most `tileH`: on the
	-- owner's phone the grid then ends level with the panel and the action
	-- (at 80 it stopped 55 px short of them, a ragged foot).
	tileW = 70,
	tileH = 96,
	tileGap = 4,
	iconSize = 30,
	-- The right: the panel's share of the screen's width. The concept's is
	-- 0.18, where "Sodium Orange" had 96 px on the owner's phone; at 0.26 a
	-- name has 120 and a banner's row (a plate, a sun strip) still carries
	-- its name.
	panel = 0.26,
	panelMin = 204,
	panelMax = 250,
	pad = 6,
	subH = 30,
	-- A row, before it is fitted so a whole number show: a finger's target.
	rowH = 46,
	moreH = 18, -- the ⌄ at the panel's foot
	shopH = 34, -- SHOP PLATES, pinned over it
	-- The middle.
	nameSize = 28,
	nameH = 34,
	-- Between the name and its drive chip: the name leans, and at the
	-- frame's 8 its last letter ran under the chip.
	nameGap = 14,
	footH = 48,
	revW = 108,
	actionW = 200,
	actionGap = 6,
}

local function buildThumbs(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = THUMBS
	local s, room = Theme.fit(touch, ctx.screen)

	local root = Make.frame(gui, "Garage")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- The head: the title beside Roblox's buttons, the cash in the corner;
	-- with no top bar over this gui, a row of the frame's own.
	local rowH = Chrome.rowHeight(touch)
	local onRow = Chrome.rowMiddle(gui, s)
	local rowLeft = TopBar.rowLeft()
	local middle = m.top + math.floor(rowH / 2)
	local bodyY = m.top
	if onRow then
		middle = onRow
	else
		bodyY = m.top + rowH + m.gap
	end
	local title = Chrome.title(root, {
		key = "garage.title",
		height = rowH,
		rtl = false,
		onBack = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromOffset(if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / s, 0) else 4, middle)
	local cash = Chrome.cash(root, touch, false, room.X, middle)

	----------------------------------------------------------------
	-- The left: the categories, two across, and LAYOUT in the spare cell.
	----------------------------------------------------------------
	type Tile = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, glass: UIGradient }
	local tiles: { Tile } = {}
	local n = #ctx.tabs
	local rows = math.max(math.ceil((n + 1) / 2), 1)
	local sideRoom = room.Y - bodyY - m.foot
	local tileH = math.min(m.tileH, math.floor((sideRoom - (rows - 1) * m.tileGap) / rows))
	local gridW = 2 * m.tileW + m.tileGap
	local grid = Make.frame(root, "Rail")
	grid.Position = UDim2.fromOffset(m.margin, bodyY)
	grid.Size = UDim2.fromOffset(gridW, rows * tileH + (rows - 1) * m.tileGap)
	local function cell(i: number, name: string): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.Position = UDim2.fromOffset(((i - 1) % 2) * (m.tileW + m.tileGap), ((i - 1) // 2) * (tileH + m.tileGap))
		b.Size = UDim2.fromOffset(m.tileW, tileH)
		Make.corner(b, Theme.radius.md)
		Make.solid(b)
		b.Parent = grid
		return b
	end
	local function word(b: TextButton, text: string, y: number): TextLabel
		local label = Make.text(b, "Label", text, Theme.type.label)
		label.Position = UDim2.fromOffset(3, y)
		label.Size = UDim2.fromOffset(m.tileW - 6, 15)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 13
		cap.MinTextSize = 8
		cap.Parent = label
		return label
	end
	local iconS = math.min(m.iconSize, tileH - 26)
	local iconY = math.floor((tileH - iconS - 18) / 2)
	for i, t in ctx.tabs do
		local b = cell(i, "Tab_" .. t.id)
		local icon = Make.image(b, "Icon", Make.art.garageIcons)
		-- The cell cut to its drawing (the sheet keeps a margin round each).
		local sheet, crop = Make.art.garageIconCell, Make.art.garageIconCrop
		icon.ImageRectSize = Vector2.new(sheet - 2 * crop, sheet - 2 * crop)
		icon.ImageRectOffset = Vector2.new(t.icon * sheet + crop, crop)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromOffset(math.floor(m.tileW / 2), iconY)
		icon.Size = UDim2.fromOffset(iconS, iconS)
		local label = word(b, Loc.t("garage.tab." .. t.id, nil, t.label), iconY + iconS + 3)
		table.insert(tiles, { id = t.id, button = b, icon = icon, label = label, glass = Make.glass(b) })
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
	end
	-- LAYOUT: a quieter tile, a word alone.
	local swap = cell(n + 1, "Layout")
	swap.BackgroundTransparency = Theme.alpha.glass
	Make.glass(swap)
	local swapWord = word(swap, Loc.t("garage.layout", nil, "LAYOUT"), math.floor((tileH - 15) / 2))
	swapWord.TextColor3 = Theme.color.textDim
	swap.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.nextLayout()
		end
	end)

	----------------------------------------------------------------
	-- The right: one panel, the sub-tabs over the rows.
	----------------------------------------------------------------
	local panelW = math.clamp(math.floor(room.X * m.panel), m.panelMin, m.panelMax)
	local panelX = room.X - m.right - panelW
	local panelH = sideRoom
	local innerW = panelW - 2 * m.pad
	local panel = Panel.new(root, "Panel", { radius = Theme.radius.lg })
	panel.Position = UDim2.fromOffset(panelX, bodyY)
	panel.Size = UDim2.fromOffset(panelW, panelH)
	-- The head's row: the sub-tabs (built on fill: their count sets their
	-- width), or a note where a category has one and no tabs.
	local subHolder = Make.frame(panel, "Subs")
	subHolder.Position = UDim2.fromOffset(m.pad, m.pad)
	subHolder.Size = UDim2.fromOffset(innerW, m.subH)
	local subs: TabBar.Bar? = nil
	local note = Make.text(panel, "Note", "", Theme.type.small, Theme.color.textDim)
	note.Position = UDim2.fromOffset(m.pad + 4, m.pad)
	note.Size = UDim2.fromOffset(innerW - 8, m.subH)
	note.TextWrapped = true
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	list.Parent = panel
	Make.list(list, true, 0)
	-- ⌄ at the panel's foot while there are rows under the window (a tap
	-- brings the next ones up): › on its side.
	local more = Instance.new("TextButton")
	more.Name = "More"
	more.AutoButtonColor = false
	more.BackgroundTransparency = 1
	more.Text = ""
	more.AnchorPoint = Vector2.new(0, 1)
	more.Position = UDim2.new(0, 0, 1, 0)
	more.Size = UDim2.new(1, 0, 0, m.moreH + m.pad)
	more.Parent = panel
	local moreMark = Make.text(more, "Mark", "›", Theme.type.title, Theme.color.text)
	moreMark.AnchorPoint = Vector2.new(0.5, 0.5)
	moreMark.Position = UDim2.fromScale(0.5, 0.45)
	moreMark.Size = UDim2.fromOffset(m.moreH + 8, m.moreH + 8)
	moreMark.TextSize = m.moreH + 8
	moreMark.TextXAlignment = Enum.TextXAlignment.Center
	moreMark.Rotation = 90
	local function paintMore()
		local past = list.AbsoluteCanvasSize.Y - list.AbsoluteSize.Y - list.CanvasPosition.Y
		more.Visible = past > 4
	end
	list:GetPropertyChangedSignal("CanvasPosition"):Connect(paintMore)
	list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(paintMore)
	list:GetPropertyChangedSignal("AbsoluteSize"):Connect(paintMore)
	more.Activated:Connect(function()
		local max = math.max(list.AbsoluteCanvasSize.Y - list.AbsoluteSize.Y, 0)
		local to = math.clamp(list.CanvasPosition.Y + list.AbsoluteSize.Y, 0, max)
		Motion.play(list, Theme.motion.panel, { CanvasPosition = Vector2.new(0, to) })
	end)
	-- SHOP PLATES, pinned over the ⌄ in the one category that has it.
	local shop = Button.new(panel, {
		text = Loc.t("garage.shopPlates"),
		kind = "secondary",
		width = innerW,
		height = m.shopH,
		style = Theme.type.label,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.extra()
			end
		end,
	})
	shop.root.Name = "Extra"
	shop.root.Position = UDim2.fromOffset(m.pad, panelH - m.pad - m.moreH - m.shopH)

	----------------------------------------------------------------
	-- The middle: the car's name over it, REV and the action under it.
	----------------------------------------------------------------
	local stageX = m.margin + gridW + m.gap
	local stageW = math.max(panelX - m.gap - stageX, 0)
	local stageMid = stageX + math.floor(stageW / 2)
	local stage = Make.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(stageX, bodyY)
	stage.Size = UDim2.fromOffset(stageW, math.max(room.Y - bodyY, 0))
	local head = Make.frame(root, "Car")
	head.AnchorPoint = Vector2.new(0.5, 0)
	head.Position = UDim2.fromOffset(stageMid, bodyY)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, m.nameH)
	Make.list(head, false, m.nameGap).VerticalAlignment = Enum.VerticalAlignment.Center
	local carName = Make.text(head, "Name", "", Theme.type.hero)
	carName.LayoutOrder = 1
	carName.AutomaticSize = Enum.AutomaticSize.X
	carName.Size = UDim2.fromOffset(0, m.nameH)
	carName.TextSize = m.nameSize
	carName.TextTruncate = Enum.TextTruncate.None
	-- Bare lettering over the workshop: a thin dark edge keeps it readable
	-- where the camera brings the car's pale roof up under it.
	-- (On the letters, not round the label's box, which Make.stroke draws.)
	local nameEdge = Make.stroke(carName, Theme.color.ground, 1.5, 0.35)
	nameEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	nameEdge.LineJoinMode = Enum.LineJoinMode.Round
	local chip = Make.frame(head, "Drive", Theme.color.panelHi, 0)
	chip.LayoutOrder = 2
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, 22)
	Make.corner(chip, Theme.radius.sm)
	Make.pad(chip, 0, 9, 0, 9)
	local chipText = Make.text(chip, "Text", "", Theme.type.label)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None

	local actionW = math.max(math.min(m.actionW, stageW - m.revW - m.actionGap), 0)
	local footX = stageMid - math.floor((m.revW + m.actionGap + actionW) / 2)
	local footY = room.Y - m.foot - m.footH
	local revSlot = Make.frame(root, "RevSlot")
	revSlot.Position = UDim2.fromOffset(footX, footY)
	revSlot.Size = UDim2.fromOffset(m.revW, m.footH)
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = actionW,
		height = m.footH,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(footX + m.revW + m.actionGap, footY)

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil

	local function fill()
		for _, c in list:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		list.CanvasPosition = Vector2.zero

		local old = subs
		if old then
			old.root:Destroy()
			subs = nil
		end
		local defs = ctx.views()
		if #defs > 1 then
			local bar = TabBar.new(subHolder, {
				vertical = false,
				width = math.floor((innerW - 4 * (#defs - 1)) / #defs),
				height = m.subH,
				gap = 4,
				onPick = function(id: string)
					if not ctx.busy() then
						ctx.act.view(id)
					end
				end,
			})
			local subTabs: { TabBar.Tab } = {}
			for _, d in defs do
				table.insert(subTabs, { id = d.id, label = Loc.t("garage.view." .. d.id, nil, d.label) })
			end
			bar.set(subTabs)
			subs = bar
		end
		local noted = #defs <= 1 and (ctx.note() or "") ~= ""
		note.Visible = noted
		local hasShop = ctx.extra() == "shop"
		shop.root.Visible = hasShop

		-- The rows' window: what the head and the foot leave, cut to a whole
		-- number of rows (a row cut by the panel's edge read as overflow on
		-- the owner's phone, 2026-11-12, in the other frames).
		local listY = m.pad + (if #defs > 1 or noted then m.subH + m.pad else 0)
		local listRoom = panelH - listY - m.pad - m.moreH - (if hasShop then m.shopH + m.pad else 0)
		local count = math.max(1, math.floor(listRoom / m.rowH + 0.35))
		local fitRow = math.floor(listRoom / count)
		list.Position = UDim2.fromOffset(m.pad, listY)
		list.Size = UDim2.fromOffset(innerW, count * fitRow)

		local entries = ctx.entries()
		for i, e in entries do
			local card = ItemRow.new(list, {
				width = innerW,
				height = fitRow,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				round = e.shape == "swatch",
				wide = e.shape == "wide" or e.shape == "car",
				last = i == #entries,
			})
			card.root.Name = "Item_" .. e.key
			card.root.LayoutOrder = i
			local item: Shown = { entry = e, card = card }
			table.insert(shown, item)
			byKey[e.key] = item
			ctx.tap(card.root, list, function()
				ctx.act.entry(e)
			end, card.press)
		end
	end

	local function refresh()
		local tab = ctx.tab()
		for _, t in tiles do
			local on = t.id == tab
			t.button.BackgroundColor3 = if on then Theme.color.text else Theme.color.block
			t.button.BackgroundTransparency = if on then 0 else Theme.alpha.block
			t.glass.Enabled = not on
			t.icon.ImageColor3 = if on then Theme.color.ink else Theme.color.text
			t.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
		end
		local bar = subs
		if bar then
			bar.pick(ctx.view())
		end
		note.Text = ctx.note() or ""
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: ItemCard.WordKind = "none"
			local w = st.word
			if st.kind == "oncar" then
				kind, w = "yours", Loc.t("state.onCar")
			elseif st.kind == "owned" then
				-- A car's "DRIVING" comes ready-worded; an item's is OWNED.
				kind = "yours"
				w = if item.entry.slot == nil then (string.gsub(st.word, "^✓%s*", "")) else Loc.t("state.owned")
			elseif st.kind == "price" then
				kind = "price"
			elseif st.kind == "robux" then
				kind = "other"
			elseif st.kind == "note" then
				kind = "note"
			end
			item.card.set({ picked = st.chosen, disabled = st.disabled, word = w, wordKind = kind })
		end

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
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

		carName.Text = string.upper(ctx.carName())
		local drive = ctx.carDrive()
		chip.Visible = drive ~= ""
		chipText.Text = drive
	end

	-- Brings a row into the window, by whole rows.
	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = list.AbsoluteSize.Y
		local pos = list.CanvasPosition.Y
		if at < pos then
			Motion.play(list, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at, 0)) })
		elseif at + h > pos + win then
			Motion.play(list, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win) })
		end
	end

	-- Coming in: each column from its side, the name from above, the foot
	-- from below.
	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(grid, Vector2.new(-Theme.slide, 0))
		Motion.arrive(title, Vector2.new(-Theme.slide, 0))
		Motion.arrive(panel, Vector2.new(Theme.slide, 0))
		Motion.arrive(cash.root, Vector2.new(Theme.slide, 0))
		Motion.arrive(head, Vector2.new(0, -Theme.slide))
		Motion.arrive(action.root, Vector2.new(0, Theme.slide))
		Motion.arrive(revSlot, Vector2.new(0, Theme.slide))
	end

	return {
		root = root,
		stage = stage,
		revSlot = revSlot,
		scale = s,
		-- A toast sits under the car's name.
		barFoot = bodyY + m.nameH + 6,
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
			return 1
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

-- A phone's (GaragePanel picks by touch; the car's place for each is
-- GarageConfig.layoutOffset).
Garage.side = {
	id = "sunsetSide",
	name = "SUNSET SIDE",
	build = buildSide,
} :: Types.Layout
Garage.thumbs = {
	id = "sunsetThumbs",
	name = "SUNSET THUMBS",
	build = buildThumbs,
} :: Types.Layout

return Garage
