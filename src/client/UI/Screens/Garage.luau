--!strict
-- The garage's screen in the "Sunset hajwala" theme (docs/ui-direction.md;
-- ref/garage-store-presentation.md §11): the first screen rebuilt in the
-- overhaul, from Theme and UI/Components only. Four frames: a PC's, below,
-- and a phone's three: "pins" (`buildPins`, the owner's pick of 2026-11-19
-- and a phone's first), "two thumbs" (`buildThumbs`, the pick of
-- 2026-11-12) and the side panel (`buildSide`, the pick before it). In the first (a PC's, and a phone's third) the car is the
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
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Sound = require(UI:WaitForChild("Sound"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local Panel = require(Components:WaitForChild("Panel"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local ItemRow = require(Components:WaitForChild("ItemRow"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Fade = require(UI:WaitForChild("Fade"))
local GarageColors = require(UI:WaitForChild("GarageColors"))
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

-- The LAYOUT chip on a PC (defined with PC_GARAGE, below).
local pcChip: (head: GuiObject, ctx: Types.Ctx, rowH: number, order: number) -> Button.Button?

-- A PC's layouts reach the frames' own variations without the attributes
-- that pick them on a phone (GarageRail, GarageChrome, GarageTiles,
-- GarageDress, GarageSheets): a PC layout names the values it wants here,
-- read before the LocalPlayer's attribute. Set as a PC layout is built and
-- kept while it shows (its panel reads them again as it fills); a phone's
-- layouts clear it, so it never reaches one (Garage.pc).
local forced: { [string]: string } = {}
local function lookAttr(name: string): any
	local v = forced[name]
	if v ~= nil then
		return v
	end
	return Players.LocalPlayer:GetAttribute(name)
end

-- A phone's frame drawn on a PC (Garage.pc): its body as many reference
-- pixels tall as the phone's garage sized up (PC_BODY_H, the PHONE layout's
-- PC_GARAGE.roomH), whatever the window, rather than at the PC menus' own
-- scale, where its phone-sized pieces sat small in a tall room. Only set
-- while such a frame is built (pcFrame).
local PC_BODY_H = 470
local PC_BODY_MIN, PC_BODY_MAX = 0.6, 2.4
local pcSized = false
local function fitBody(touch: boolean, screen: Vector2): (number, Vector2)
	if pcSized then
		local s = math.clamp(screen.Y / PC_BODY_H, PC_BODY_MIN, PC_BODY_MAX)
		return s, screen / s
	end
	return Theme.fit(touch, screen)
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
	-- A PC's LAYOUT chip after the car (PC_GARAGE): this frame is BEFORE.
	pcChip(head, ctx, rowH, 3)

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
	local s, room = fitBody(touch, ctx.screen)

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
	local s, room = fitBody(touch, ctx.screen)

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

------------------------------------------------------------------------
-- The phone's garage, "pins" (the owner's pick of 2026-11-19, concept
-- garage_k_pins_on_car: "build this one"; a phone's first frame since). The
-- categories are not a column: each is a label pinned to the part of the car
-- it changes.
--
--   top     as on every screen (Chrome): the ‹ GARAGE كراج block beside
--           Roblox's buttons, which is the way out, and the cash in the
--           corner; the car's name and drive over the car
--   pins    PAINT at the door, WHEELS at a wheel, LIGHTS at a headlight,
--           PLATES at the bumper, SUN STRIPS at the windscreen's top, EXHAUST
--           at the pipes: a dark leaning label each, the picked one light
--           and larger, with a thin gold line to its part. The labels stand
--           still (a thing to tap must not move) and the lines' ends follow
--           the car, so the car holds its pose in this frame
--           (GarageConfig.pins; GaragePanel tells the view). A line whose
--           part is out of the picture (a close shot) is not drawn.
--   right   under the cash, ONE panel: the sub-tabs across its head, the
--           items as cards two across (two whole rows in sight), and its
--           foot: what is showing and its price beside the one action
--   left    at the foot: MY CARS, the one category that is no part of the
--           car, as a tile, and REV beside it. LAYOUT (to a phone's other
--           frames, while it keeps them) is a quiet block under the title.
--
-- Its sides are the same in every language: Roblox's buttons keep the left
-- and the cash the right.
------------------------------------------------------------------------

-- Measured off the concept (1584 x 672), in reference pixels.
local PINS = {
	margin = 10,
	-- The panel's right edge is the cash's over it (Chrome's 13).
	right = 13,
	top = 6, -- under Roblox's row
	foot = 10, -- from the screen's bottom edge
	gap = 8,
	-- The panel: the concept's is 0.24 of the screen wide, where two cards
	-- across left "Sodium Orange" 84 px on the owner's phone; at 0.28 a card
	-- is 104 wide.
	panel = 0.28,
	panelMin = 220,
	panelMax = 270,
	pad = 7,
	subH = 30,
	cardGap = 6,
	-- That there is more under the cards in sight (the owner, 2026-11-19, of
	-- the frame as first built, two whole rows and nothing to say so: "make
	-- it more apparent that the options on the right are scrollable (make a
	-- couple variations)"). SCROLL below picks which says it.
	--   peek: the rows are shorter, so this share of a third shows under the
	--     second, sinking into a fade `fadeH` high.
	--   arrow: a ⌄ `moreH` high under two whole rows; a tap brings the next.
	--   bar: a track `barW` wide down the cards' right, its gold thumb the
	--     window's place in the list.
	--   both: the peek and the bar together, the owner's pick of the three
	--     (2026-11-20, of the peek's and the bar's captures: "make it a combo
	--     of these").
	peek = 0.42,
	fadeH = 30,
	moreH = 22,
	barW = 5,
	barGap = 5,
	-- Its foot: the name and price, then the action over this share of it.
	-- (50: at 44 the action was 37 px tall on the emulated phone, where
	-- this frame is drawn at 0.85.)
	footH = 50,
	action = 0.54,
	actionSize = 17,
	-- The bottom left: MY CARS' tile and REV.
	tileW = 70,
	tileH = 62,
	iconSize = 26,
	revW = 104,
	revH = 48,
	swapW = 84,
	swapH = 30,
	-- The car's name.
	nameSize = 28,
	nameH = 34,
	nameGap = 14,
	-- A pin: the label as drawn, and the taller room that takes its tap (a
	-- finger's 44 on the emulated phone, where this frame is drawn at 0.85;
	-- at 44 here it was 37 there).
	pinH = 30,
	pinHit = 52,
	pinIcon = 17,
	pinGap = 6,
	pinPad = 9,
	-- The picked pin stands this much larger (the concept's PAINT).
	pick = 1.22,
	line = 1.5,
	lineAlpha = 0.25,
	dot = 6,
	-- A line is not drawn when it would run across the car: longer than
	-- `reach` (the longest at the car's pose is 61, and WHEELS' in its close
	-- shot 80), or to a part more than `cross` past the car's middle from its
	-- label's side. Turned nose-on by a drag, four of the six ran through the
	-- body (Play, 2026-11-19). (cross: WHEELS' wheel at the pose is 17 past
	-- the middle from its label and must show; turned nose-on it is 56.)
	reach = 100,
	cross = 30,
	-- Dressed (a PC's MIX 2+8; the owner, 2026-12-16: "overall work on
	-- enhancing the functionality of this pins setup as well"): the car's
	-- parts answer too. A click or tap within `partReach` of a part's spot
	-- (and moving less than `tapMove`, in less than `tapSeconds`: not a
	-- drag) picks its category; the pointer over a label or a part lifts the
	-- label to `hover` and lights its line and dot, as the picked one's are.
	-- The others' lines and dots stand at `lineDim` and `dotDim`.
	hover = 1.1,
	lineDim = 0.55,
	dotDim = 0.45,
	partReach = 46,
	tapMove = 8,
	tapSeconds = 0.4,
	-- Where each label's middle stands from the car's middle on the screen
	-- (the concept's, 844 wide): the nose is to the left.
	-- (PLATES and EXHAUST stand further out than the concept's: the game's
	-- car is larger on the screen, and at the concept's places they covered
	-- its nose and its tail.)
	slots = {
		decal = Vector2.new(-4, -98),
		lights = Vector2.new(-162, -36),
		plates = Vector2.new(-206, 40),
		paint = Vector2.new(112, -62),
		exhaust = Vector2.new(176, 16),
		rims = Vector2.new(94, 80),
	} :: { [string]: Vector2 },
}

-- How the pins frame says its cards scroll (PINS.peek and on): the
-- LocalPlayer attribute GarageScroll, one of these; anything else is the
-- first, the owner's pick. In Studio a SCROLL chip beside LAYOUT walks them.
local SCROLL_ATTRIBUTE = "GarageScroll"
local SCROLLS = { "both", "peek", "arrow", "bar" }
local function scrollCue(): string
	local v = Players.LocalPlayer:GetAttribute(SCROLL_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(SCROLLS, v) then v else SCROLLS[1]
end

-- How the right side's cards show an item, the LocalPlayer attribute
-- GarageArt: unset or "store", the store's pictures (ItemPicture: a wet
-- swatch of a colour, the wheel, the lamp, the tip, the pane itself; the
-- owner, 2026-11-27: "for the images and whatnot for each of the items - do
-- it like you did for the store item"); "flat", the discs and dots of
-- before (Looks/ItemArt).
local ART_ATTRIBUTE = "GarageArt"
local ART_LOOKS = { "store", "flat" }
local function artLook(): string
	local v = Players.LocalPlayer:GetAttribute(ART_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(ART_LOOKS, v) then v else ART_LOOKS[1]
end

-- `cards`, where given, makes the right side another panel (a PC's MIX 2+8:
-- SHOWCASE's); the pins frame's own is then not shown and the cards, the
-- sub-tabs and the foot are that panel's. `dressed` dresses the pins and
-- MY CARS as the tiles frame's dressed parts and the store's tabs are
-- (MIX 2+8; the owner, 2026-12-16: "left side looks nice buy can u format
-- it more in the ui theme of the rest of our stuff"): raised blocks over a
-- lip in GarageColors' tile, the picked one in the pick's colours.
type PinsCards = (root: Frame, s: number, room: Vector2, bodyY: number, sideRoom: number) -> TilesSide
local function buildPins(gui: ScreenGui, ctx: Types.Ctx, cards: PinsCards?, dressed: boolean?): Types.View
	local touch = ctx.touch
	local m = PINS
	local s, room = fitBody(touch, ctx.screen)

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
	local sideRoom = room.Y - bodyY - m.foot
	local side = if cards then cards(root, s, room, bodyY, sideRoom) else nil

	----------------------------------------------------------------
	-- The right: one panel. Sub-tabs, cards, foot.
	----------------------------------------------------------------
	local panelW = math.clamp(math.floor(room.X * m.panel), m.panelMin, m.panelMax)
	local panelX = if side then side.x else room.X - m.right - panelW
	local panelH = sideRoom
	local innerW = panelW - 2 * m.pad
	local panel = Panel.new(root, "Panel", { radius = Theme.radius.lg })
	panel.Position = UDim2.fromOffset(panelX, bodyY)
	panel.Size = UDim2.fromOffset(panelW, panelH)
	local subHolder = Make.frame(panel, "Subs")
	subHolder.Position = UDim2.fromOffset(m.pad, m.pad)
	subHolder.Size = UDim2.fromOffset(innerW, m.subH)
	local subs: TabBar.Bar? = nil
	local note = Make.text(panel, "Note", "", Theme.type.small, Theme.color.textDim)
	note.Position = UDim2.fromOffset(m.pad + 4, m.pad)
	note.TextWrapped = true
	-- SHOP PLATES, on the head's row in the one category that has it (it
	-- has no sub-tabs).
	local shop = Button.new(panel, {
		text = Loc.t("garage.shopPlates"),
		kind = "secondary",
		width = innerW,
		height = m.subH,
		style = Theme.type.label,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.extra()
			end
		end,
	})
	shop.root.Name = "Extra"
	shop.root.Position = UDim2.fromOffset(m.pad, m.pad)

	-- The foot: what is showing, its price under it, and the action.
	local footY = panelH - m.pad - m.footH
	local actionW = math.floor(innerW * m.action)
	local action = Button.new(panel, {
		text = "",
		kind = "primary",
		width = actionW,
		height = m.footH,
		style = { font = Theme.type.button.font, size = m.actionSize },
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(panelW - m.pad - actionW, footY)
	local wordW = innerW - actionW - 6
	local footName = Make.text(panel, "Showing", "", Theme.type.label)
	footName.Size = UDim2.fromOffset(wordW - 2, 16)
	footName.TextScaled = true
	local footCap = Instance.new("UITextSizeConstraint")
	footCap.MaxTextSize = Theme.type.label.size
	footCap.MinTextSize = 8
	footCap.Parent = footName
	local priceRow = Make.frame(panel, "Price")
	priceRow.Size = UDim2.fromOffset(wordW - 2, 16)
	Make.list(priceRow, false, 4).VerticalAlignment = Enum.VerticalAlignment.Center
	local coin = Make.image(priceRow, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(13, 13)
	local price = Make.text(priceRow, "Amount", "", Theme.type.number, Theme.color.gold)
	price.LayoutOrder = 2
	price.AutomaticSize = Enum.AutomaticSize.X
	price.Size = UDim2.fromOffset(0, 16)
	price.TextSize = 14
	price.TextTruncate = Enum.TextTruncate.None

	-- The items: a grid that scrolls, two whole rows in sight.
	local inset = 4
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageTransparency = 1
	grid.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	grid.Parent = panel
	local cells = Instance.new("UIGridLayout")
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.CellPadding = UDim2.fromOffset(m.cardGap, m.cardGap)
	cells.Parent = grid
	Make.pad(grid, inset, inset, inset, inset)

	-- That the cards scroll (PINS.peek and on). Each piece shows only while
	-- there is something to scroll to.
	local cue = scrollCue()
	local peeks = cue == "peek" or cue == "both"
	local bars = cue == "bar" or cue == "both"
	-- peek: the panel's own colour rising over the last row's foot.
	local fade = Make.frame(panel, "More", Theme.color.panel, 0)
	fade.Active = false
	fade.ZIndex = 2
	fade.Visible = false
	local fadeFall = Instance.new("UIGradient")
	fadeFall.Rotation = 90
	fadeFall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.75, 0.15),
		NumberSequenceKeypoint.new(1, 0),
	})
	fadeFall.Parent = fade
	-- arrow: › on its side.
	local more = Instance.new("TextButton")
	more.Name = "MoreArrow"
	more.AutoButtonColor = false
	more.BackgroundTransparency = 1
	more.Text = ""
	more.Visible = false
	more.Parent = panel
	local moreMark = Make.text(more, "Mark", "›", Theme.type.title, Theme.color.gold)
	moreMark.AnchorPoint = Vector2.new(0.5, 0.5)
	moreMark.Position = UDim2.fromScale(0.5, 0.5)
	moreMark.Size = UDim2.fromOffset(m.moreH + 18, m.moreH + 18)
	moreMark.TextSize = m.moreH + 18
	moreMark.TextXAlignment = Enum.TextXAlignment.Center
	moreMark.Rotation = 90
	more.Activated:Connect(function()
		local max = math.max(grid.AbsoluteCanvasSize.Y - grid.AbsoluteSize.Y, 0)
		local to = math.clamp(grid.CanvasPosition.Y + grid.AbsoluteSize.Y, 0, max)
		Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, to) })
	end)
	-- bar: the track and its thumb.
	local track = Make.frame(panel, "MoreBar", Theme.color.line, 0.3)
	track.Visible = false
	-- Over the peek's fade, which crosses the panel: the bar stays whole.
	track.ZIndex = 3
	Make.corner(track, Theme.radius.pill)
	local thumb = Make.frame(track, "Thumb", Theme.color.gold, 0)
	thumb.ZIndex = 3
	Make.corner(thumb, Theme.radius.pill)
	local function paintMore()
		local win = grid.AbsoluteSize.Y
		local all = grid.AbsoluteCanvasSize.Y
		local at = grid.CanvasPosition.Y
		local scrolls = all - win > 4
		local below = all - win - at > 4
		fade.Visible = peeks and below
		more.Visible = cue == "arrow" and below
		track.Visible = bars and scrolls
		if scrolls and all > 0 then
			local share = math.clamp(win / all, 0.1, 1)
			thumb.Size = UDim2.fromScale(1, share)
			thumb.Position = UDim2.fromScale(0, math.clamp(at / (all - win), 0, 1) * (1 - share))
		end
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(paintMore)

	-- (Another panel in its place: this one is not shown.)
	if side then
		panel:Destroy()
	end

	----------------------------------------------------------------
	-- The bottom left: MY CARS, the category that is no part of the car,
	-- and REV. LAYOUT under the title.
	----------------------------------------------------------------
	-- (Dressed: `face`, `lip` and `fade` in place of the glass.)
	type Tile = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, glass: UIGradient?, face: Frame?, lip: Frame?, fade: UIGradient? }
	local tiles: { Tile } = {}
	local lift = if dressed then Theme.raisedLift else 0
	local sheet, crop = Make.art.garageIconCell, Make.art.garageIconCrop
	local function iconOf(parent: Instance, cell: number, size: number): ImageLabel
		local icon = Make.image(parent, "Icon", Make.art.garageIcons)
		-- The cell cut to its drawing (the sheet keeps a margin round each).
		icon.ImageRectSize = Vector2.new(sheet - 2 * crop, sheet - 2 * crop)
		icon.ImageRectOffset = Vector2.new(cell * sheet + crop, crop)
		icon.Size = UDim2.fromOffset(size, size)
		return icon
	end
	local footRow = room.Y - m.foot
	local tileX = m.margin
	local revX = m.margin
	for _, t in ctx.tabs do
		if not m.slots[t.id] then
			local b = Instance.new("TextButton")
			b.Name = "Tab_" .. t.id
			b.Text = ""
			b.AutoButtonColor = false
			b.BorderSizePixel = 0
			b.Position = UDim2.fromOffset(tileX, footRow - m.tileH)
			b.Size = UDim2.fromOffset(m.tileW, m.tileH - lift)
			local face: Frame?, lip: Frame?, wash: UIGradient? = nil, nil, nil
			if dressed then
				b.BackgroundTransparency = 1
				face, lip = Make.raiseBox(b, Theme.color.block, Theme.color.lip, 10)
				local g = Instance.new("UIGradient")
				g.Parent = face
				wash = g
			else
				b.BackgroundColor3 = Theme.color.block
				b.BackgroundTransparency = Theme.alpha.block
				Make.corner(b, Theme.radius.md)
				Make.solid(b)
			end
			b.Parent = root
			local iconY = math.floor((m.tileH - lift - m.iconSize - 17) / 2)
			local icon = iconOf(b, t.icon, m.iconSize)
			icon.AnchorPoint = Vector2.new(0.5, 0)
			icon.Position = UDim2.fromOffset(math.floor(m.tileW / 2), iconY)
			local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
			label.Position = UDim2.fromOffset(3, iconY + m.iconSize + 2)
			label.Size = UDim2.fromOffset(m.tileW - 6, 15)
			label.TextXAlignment = Enum.TextXAlignment.Center
			label.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = 13
			cap.MinTextSize = 8
			cap.Parent = label
			table.insert(tiles, {
				id = t.id,
				button = b,
				icon = icon,
				label = label,
				glass = if dressed then nil else Make.glass(b),
				face = face,
				lip = lip,
				fade = wash,
			})
			b.Activated:Connect(function()
				if not ctx.busy() then
					ctx.act.tab(t.id)
				end
			end)
			tileX += m.tileW + m.gap
			revX = tileX
		end
	end
	local revSlot = Make.frame(root, "RevSlot")
	revSlot.Position = UDim2.fromOffset(revX, footRow - m.revH)
	revSlot.Size = UDim2.fromOffset(m.revW, m.revH)
	local swap = Button.new(root, {
		text = Loc.t("garage.layout", nil, "LAYOUT"),
		kind = "quiet",
		width = m.swapW,
		height = m.swapH,
		style = Theme.type.label,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.nextLayout()
			end
		end,
	})
	swap.root.Name = "Layout"
	swap.root.Position = UDim2.fromOffset(m.margin, bodyY + 4)
	if RunService:IsStudio() and not dressed then
		-- The owner's chip while the scroll cues are compared (not dressed:
		-- MIX 2+8's panel is SHOWCASE's, not this frame's).
		local walk = Button.new(root, {
			text = "SCROLL",
			kind = "quiet",
			width = m.swapW,
			height = m.swapH,
			style = Theme.type.label,
			onActivated = function()
				if not ctx.busy() then
					local at = table.find(SCROLLS, cue) or 1
					Players.LocalPlayer:SetAttribute(SCROLL_ATTRIBUTE, SCROLLS[at % #SCROLLS + 1])
				end
			end,
		})
		walk.root.Name = "ScrollCue"
		walk.root.Position = UDim2.fromOffset(m.margin, bodyY + 4 + m.swapH + 4)
	end

	----------------------------------------------------------------
	-- The middle: the car's name over it, and the pins round it.
	----------------------------------------------------------------
	local stageW = math.max(panelX - m.gap, 0)
	local stage = Make.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(0, bodyY)
	stage.Size = UDim2.fromOffset(stageW, math.max(room.Y - bodyY, 0))
	local head = Make.frame(root, "Car")
	head.AnchorPoint = Vector2.new(0.5, 0)
	head.Position = UDim2.fromOffset(math.floor(stageW / 2), bodyY)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, m.nameH)
	Make.list(head, false, m.nameGap).VerticalAlignment = Enum.VerticalAlignment.Center
	local carName = Make.text(head, "Name", "", Theme.type.hero)
	carName.LayoutOrder = 1
	carName.AutomaticSize = Enum.AutomaticSize.X
	carName.Size = UDim2.fromOffset(0, m.nameH)
	carName.TextSize = m.nameSize
	carName.TextTruncate = Enum.TextTruncate.None
	-- Bare lettering over the workshop: a thin dark edge keeps it readable.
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

	-- A pin: its line and the dot on the part under it, the label over
	-- them. Lines and dots are not in the way of a drag (GarageView.overUi).
	type Pin = {
		id: string,
		slot: Vector2,
		button: TextButton,
		block: GuiObject,
		-- Dressed: the raised block's face, lip and the face's colours.
		face: ImageLabel?,
		lip: ImageLabel?,
		fade: UIGradient?,
		icon: ImageLabel,
		label: TextLabel,
		scale: UIScale,
		line: Frame,
		dot: Frame,
		on: boolean,
	}
	local pins: { Pin } = {}
	local lean = Make.lean(m.pinH)
	for _, t in ctx.tabs do
		local slot = m.slots[t.id]
		if slot then
			local line = Make.frame(root, "Line_" .. t.id, Theme.color.gold, m.lineAlpha)
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.Visible = false
			line:SetAttribute("PassThrough", true)
			local dot = Make.frame(root, "Dot_" .. t.id, Theme.color.gold, 0)
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Size = UDim2.fromOffset(m.dot, m.dot)
			dot.Visible = false
			dot:SetAttribute("PassThrough", true)
			Make.corner(dot, Theme.radius.pill)

			local b = Instance.new("TextButton")
			b.Name = "Tab_" .. t.id
			b.Text = ""
			b.AutoButtonColor = false
			b.BackgroundTransparency = 1
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.AutomaticSize = Enum.AutomaticSize.X
			b.Size = UDim2.fromOffset(0, m.pinHit)
			b.ZIndex = 2
			b.Parent = root
			local block: GuiObject
			local face: ImageLabel?, lip: ImageLabel?, wash: UIGradient? = nil, nil, nil
			local faceH = m.pinH - lift
			if dressed then
				block = Make.frame(b, "Block")
				Make.raise(block, faceH, Theme.color.block, Theme.color.lip)
				face = block:FindFirstChild("Face") :: ImageLabel
				lip = block:FindFirstChild("Lip") :: ImageLabel
				local g = Instance.new("UIGradient")
				g.Parent = face
				wash = g
			else
				block = Make.slant(b, "Block", m.pinH, Theme.color.block, Theme.alpha.block)
				Make.solid(block)
			end
			block.Position = UDim2.fromOffset(0, math.floor((m.pinHit - m.pinH) / 2))
			block.AutomaticSize = Enum.AutomaticSize.X
			block.Size = UDim2.fromOffset(0, faceH)
			local row = Make.frame(block, "Row")
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, faceH)
			Make.list(row, false, m.pinGap).VerticalAlignment = Enum.VerticalAlignment.Center
			Make.pad(row, 0, lean + m.pinPad, 0, lean + m.pinPad)
			local icon = iconOf(row, t.icon, m.pinIcon)
			icon.LayoutOrder = 1
			local label = Make.text(row, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
			label.LayoutOrder = 2
			label.AutomaticSize = Enum.AutomaticSize.X
			label.Size = UDim2.fromOffset(0, faceH)
			label.TextTruncate = Enum.TextTruncate.None
			b.Activated:Connect(function()
				if not ctx.busy() then
					ctx.act.tab(t.id)
				end
			end)
			table.insert(pins, {
				id = t.id,
				slot = slot,
				button = b,
				block = block,
				face = face,
				lip = lip,
				fade = wash,
				icon = icon,
				label = label,
				scale = Make.scale(b),
				line = line,
				dot = dot,
				on = false,
			})
		end
	end

	-- What the pointer is over (dressed): a label, or a part of the car.
	-- A label's size, its line's and its dot's light follow it and the pick.
	local spot = ctx.spot
	local hotLabel: string? = nil
	local hotPart: string? = nil
	local function sizeOf(pin: Pin): number
		return if pin.on then m.pick elseif dressed and (hotLabel or hotPart) == pin.id then m.hover else 1
	end
	local function light()
		if not dressed then
			return
		end
		local hot = hotLabel or hotPart
		for _, pin in pins do
			local lit = pin.on or pin.id == hot
			pin.line.BackgroundTransparency = if lit then 0 else m.lineDim
			pin.dot.BackgroundTransparency = if lit then 0 else m.dotDim
			pin.dot.Size = if lit then UDim2.fromOffset(m.dot + 2, m.dot + 2) else UDim2.fromOffset(m.dot, m.dot)
			Motion.play(pin.scale, Theme.motion.pick, { Scale = sizeOf(pin) })
		end
	end
	local inputs: { RBXScriptConnection } = {}
	if dressed then
		for _, pin in pins do
			local id = pin.id
			Hover.watch(pin.button, function(over: boolean)
				if over then
					hotLabel = id
				elseif hotLabel == id then
					hotLabel = nil
				end
				light()
			end)
		end
		-- The part nearest a point on the screen (the GUI's pixels), if one
		-- is within reach and the point is over the car's room, not the panel.
		local function partAt(at: Vector2): string?
			local k = root.AbsoluteSize.X / math.max(room.X, 1)
			local origin = root.AbsolutePosition
			if not spot or k <= 0 or at.X > origin.X + (panelX - m.gap) * k then
				return nil
			end
			local best, bestD = nil, m.partReach * k
			for _, pin in pins do
				local part = spot(pin.id)
				local d = if part then (part - at).Magnitude else math.huge
				if d < bestD then
					best, bestD = pin.id, d
				end
			end
			return best
		end
		local down: InputObject? = nil
		local downAt, downClock = Vector2.zero, 0
		table.insert(inputs, UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
			local t = io.UserInputType
			if processed or down or (t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch) then
				return
			end
			down = io
			downAt = Vector2.new(io.Position.X, io.Position.Y)
			downClock = os.clock()
		end))
		table.insert(inputs, UserInputService.InputEnded:Connect(function(io: InputObject)
			local d = down
			if not d or (io ~= d and io.UserInputType ~= d.UserInputType) then
				return
			end
			down = nil
			local at = Vector2.new(io.Position.X, io.Position.Y)
			local k = root.AbsoluteSize.X / math.max(room.X, 1)
			if (at - downAt).Magnitude > m.tapMove * k or os.clock() - downClock > m.tapSeconds then
				return
			end
			local id = partAt(at)
			if id and id ~= ctx.tab() and not ctx.busy() then
				ctx.act.tab(id)
			end
		end))
		table.insert(inputs, UserInputService.InputChanged:Connect(function(io: InputObject)
			if io.UserInputType ~= Enum.UserInputType.MouseMovement or not Hover.live() then
				return
			end
			-- Over a piece of the UI (a label, MY CARS, the panel): no part.
			local at = Vector2.new(io.Position.X, io.Position.Y)
			local id = if Hover.over() == nil and not down then partAt(at) else nil
			if id ~= hotPart then
				hotPart = id
				light()
			end
		end))
	end

	-- The labels stand round the car's middle on the screen; each line runs
	-- from its label's edge to its part as the eye sees it now.
	local placedAt: Vector2? = nil
	local function lay()
		local origin = root.AbsolutePosition
		local k = root.AbsoluteSize.X / math.max(room.X, 1)
		if k <= 0 then
			return
		end
		local seen = if spot then spot("middle") else nil
		local mid = if seen then (seen - origin) / k else Vector2.new(stageW / 2, bodyY + (room.Y - bodyY) / 2)
		local at = Vector2.new(math.floor(mid.X + 0.5), math.floor(mid.Y + 0.5))
		if at ~= placedAt then
			placedAt = at
			for _, pin in pins do
				pin.button.Position = UDim2.fromOffset(at.X + pin.slot.X, at.Y + pin.slot.Y)
			end
			head.Position = UDim2.fromOffset(at.X, bodyY)
		end
		for _, pin in pins do
			local part = if spot then spot(pin.id) else nil
			local shown = false
			if part then
				local to = (part - origin) / k
				local from = at + pin.slot
				local d = to - from
				-- From the label's edge, not its middle.
				local grown = pin.scale.Scale
				local hw = pin.block.AbsoluteSize.X / k / 2
				local hh = m.pinH * grown / 2
				local t = math.min(if d.X ~= 0 then hw / math.abs(d.X) else math.huge, if d.Y ~= 0 then hh / math.abs(d.Y) else math.huge)
				local inStage = to.X > 0 and to.X < stageW and to.Y > bodyY and to.Y < room.Y
				-- Its part on its label's side of the car's middle.
				local side = if math.abs(pin.slot.X) > 40 then math.sign(pin.slot.X) else 0
				local sameSide = side == 0 or (to.X - at.X) * side > -m.cross
				if t < 1 and inStage and sameSide and d.Magnitude * (1 - t) <= m.reach then
					local a = from + d * t
					local run = to - a
					pin.line.Position = UDim2.fromOffset((a.X + to.X) / 2, (a.Y + to.Y) / 2)
					pin.line.Size = UDim2.fromOffset(run.Magnitude, m.line)
					pin.line.Rotation = math.deg(math.atan2(run.Y, run.X))
					pin.dot.Position = UDim2.fromOffset(to.X, to.Y)
					shown = true
				end
			end
			pin.line.Visible = shown
			pin.dot.Visible = shown
		end
	end
	local stepping = RunService.RenderStepped:Connect(lay)

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	local cols = 2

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
		local hasShop = #defs <= 1 and ctx.extra() == "shop"
		shop.root.Visible = hasShop
		local noted = #defs <= 1 and not hasShop and (ctx.note() or "") ~= ""
		note.Visible = noted
		note.Size = UDim2.fromOffset(innerW - 8, m.subH)

		-- With nothing on the head's row (MY CARS) the cards take it.
		local entries = ctx.entries()
		local first = entries[1]
		-- A banner's card (a plate, a sun strip) or a car's: one across.
		local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
		cols = if wide then 1 else 2
		-- More than the two rows in sight: the cue takes its room.
		local over = #entries > 2 * cols
		local gridY = m.pad + (if #defs > 1 or hasShop or noted then m.subH + m.pad else 0)
		local gridH = footY - m.pad - gridY - (if over and cue == "arrow" then m.moreH else 0)
		local gridW = innerW - (if over and bars then m.barW + m.barGap else 0)
		grid.Position = UDim2.fromOffset(m.pad - inset, gridY - inset)
		grid.Size = UDim2.fromOffset(gridW + 2 * inset, gridH + 2 * inset)
		local cardH = if over and peeks then math.floor((gridH - 2 * m.cardGap) / (2 + m.peek)) else math.floor((gridH - m.cardGap) / 2)
		fade.Position = UDim2.fromOffset(1, gridY + gridH + inset - m.fadeH)
		fade.Size = UDim2.fromOffset(panelW - 2, m.fadeH)
		-- The fade takes the panel's fill at its own height (tilesCards' fix
		-- of 2026-11-27, brought here 2026-12-06 with the pictures below).
		local tone = 1 - (1 - Theme.glass.foot) * math.clamp((gridY + gridH + inset) / panelH, 0, 1)
		fade.BackgroundColor3 = Theme.color.panel:Lerp(Color3.new(0, 0, 0), 1 - tone)
		more.Position = UDim2.fromOffset(0, gridY + gridH)
		more.Size = UDim2.fromOffset(panelW, m.moreH + m.pad)
		track.Position = UDim2.fromOffset(panelW - m.pad - m.barW, gridY)
		track.Size = UDim2.fromOffset(m.barW, gridH)
		local cw = math.floor((gridW - m.cardGap * (cols - 1)) / cols)
		cells.CellSize = UDim2.fromOffset(cw, cardH)
		-- The store's pictures, as the tiles frame's cards show them (the
		-- owner, 2026-12-06, of pins and tiles: "for both use the right hand
		-- side from this [tiles]"); GarageArt "flat" brings the discs back.
		local pictured = artLook() == "store"
		for i, e in entries do
			local card = ItemCard.new(grid, {
				width = cw,
				height = cardH,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				round = e.shape == "swatch",
				picture = if pictured then e.picture else nil,
				wide = e.shape == "wide" or e.shape == "car",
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
		paintMore()
	end

	local function refresh()
		local tab = ctx.tab()
		-- Dressed: the picked one in the pick's colours, the rest in the
		-- tiles' (as paintTabs paints the PC rails' parts).
		local colours = GarageColors.now()
		-- (A pin's face and lip are images, a tile's frames: both take the
		-- colour as their background or their image, the other left white.)
		local function dress(on: boolean, face: GuiObject, lip: GuiObject, wash: UIGradient, icon: ImageLabel, label: TextLabel)
			local r = if on then (colours.pick or Fade.now()) else colours.tile
			wash.Color = ColorSequence.new(r.top, r.foot)
			wash.Rotation = r.turn
			local faceImage = face:IsA("ImageLabel") and face or nil
			local lipImage = lip:IsA("ImageLabel") and lip or nil
			if faceImage and lipImage then
				faceImage.ImageColor3 = Color3.new(1, 1, 1)
				lipImage.ImageColor3 = r.lip
			else
				face.BackgroundColor3 = Color3.new(1, 1, 1)
				lip.BackgroundColor3 = r.lip
			end
			icon.ImageColor3 = if on then r.ink else (colours.icon or r.ink)
			label.TextColor3 = r.ink
		end
		for _, t in tiles do
			local on = t.id == tab
			local face, lip, wash, glass = t.face, t.lip, t.fade, t.glass
			if face and lip and wash then
				dress(on, face, lip, wash, t.icon, t.label)
			elseif glass then
				t.button.BackgroundColor3 = if on then Theme.color.text else Theme.color.block
				t.button.BackgroundTransparency = if on then 0 else Theme.alpha.block
				glass.Enabled = not on
				t.icon.ImageColor3 = if on then Theme.color.ink else Theme.color.text
				t.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
			end
		end
		for _, pin in pins do
			local on = pin.id == tab
			local face, lip, wash, block = pin.face, pin.lip, pin.fade, pin.block
			if face and lip and wash then
				dress(on, face, lip, wash, pin.icon, pin.label)
			elseif block:IsA("ImageLabel") then
				block.ImageColor3 = if on then Theme.color.text else Theme.color.block
				block.ImageTransparency = if on then 0 else Theme.alpha.block
				pin.icon.ImageColor3 = if on then Theme.color.ink else Theme.color.text
				pin.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
			end
			pin.button.ZIndex = if on then 3 else 2
			if on ~= pin.on then
				pin.on = on
				Motion.play(pin.scale, Theme.motion.pick, { Scale = sizeOf(pin) })
			end
		end
		light()
		carName.Text = string.upper(ctx.carName())
		local drive = ctx.carDrive()
		chip.Visible = drive ~= ""
		chipText.Text = drive
		if side then
			side.refresh()
			return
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
		-- What is showing: its name, and its price while it is to be bought.
		local priced = a == "buy" and f.price > 0
		footName.Text = string.upper(f.name)
		footName.Position = UDim2.fromOffset(m.pad + 2, footY + (if priced then math.floor(m.footH / 2) - 17 else math.floor((m.footH - 16) / 2)))
		priceRow.Visible = priced
		priceRow.Position = UDim2.fromOffset(m.pad + 2, footY + math.floor(m.footH / 2) + 1)
		price.Text = Make.money(f.price)
	end

	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = grid.AbsoluteSize.Y
		local pos = grid.CanvasPosition.Y
		if at < pos then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - inset * s, 0)) })
		elseif at + h > pos + win then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + inset * s) })
		end
	end

	-- Coming in: the panel from its side, the title from its, the name from
	-- above, the foot's pieces from below. The pins are simply there.
	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(title, Vector2.new(-Theme.slide, 0))
		Motion.arrive(swap.root, Vector2.new(-Theme.slide, 0))
		Motion.arrive(if side then side.panel else panel, Vector2.new(Theme.slide, 0))
		Motion.arrive(cash.root, Vector2.new(Theme.slide, 0))
		for _, t in tiles do
			Motion.arrive(t.button, Vector2.new(0, Theme.slide))
		end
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
		fill = if side then side.fill else fill,
		refresh = refresh,
		pop = if side then side.pop else function(key: string)
			local item = byKey[key]
			if item then
				item.card.pop()
			end
		end,
		cols = if side then side.cols else function(): number
			return cols
		end,
		focus = if side then side.focus else function(key: string?, quiet: boolean?)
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
			stepping:Disconnect()
			for _, c in inputs do
				c:Disconnect()
			end
			root:Destroy()
		end,
		intro = intro,
		outro = function(): number
			return 0
		end,
	}
end

------------------------------------------------------------------------
-- A phone's garage as two sheets (the owner's pick of 2026-11-20, of the
-- garage7 round's 7B, two leaning doors, and 7A, a build sheet: "implement
-- mix of these 2 ... but straight not slanted - create a couple versions if
-- needed"). The left thumb picks what, the right thumb picks which:
--
--   left    one tall sheet. Its head is a painting of sunset carrying the
--           car's name and drive (7B); under it every category is a wide
--           row: its icon and word (7B) and, at the row's far end, what the
--           car has there now, drawn small (7A).
--   right   a matching sheet: the sub-tabs, the items as cards, and the one
--           action along its whole foot (7A). In its "head" version a sunset
--           head names what is showing with its price (7B) and the cards
--           stand two across; in its "plain" version there is no head and
--           they stand three across (7A).
--   middle  the car's. REV at its foot.
--
-- Nothing leans: sheets, rows and the action are straight, rounded blocks.
------------------------------------------------------------------------
local SHEETS = {
	margin = 10,
	top = 6,
	foot = 8,
	gap = 8,
	-- The categories' sheet: its width as a share of the screen's, with a
	-- least and a most.
	cat = 0.25,
	catMin = 196,
	catMax = 236,
	-- The items' sheet.
	item = 0.29,
	itemMin = 228,
	itemMax = 276,
	-- A sheet's sunset head, and how much of its foot sinks into the sheet.
	headH = 42,
	-- (0.3: at 0.45 the sheet's dark rose over the painting's sun and greyed
	-- it.)
	headSink = 0.3,
	-- How see-through a sheet is: nearer solid than a panel's 0.15, through
	-- which the workshop showed as brown bars between the rows.
	sheet = 0.06,
	pad = 6,
	-- A category's row: the gap between two, its icon, its word, and the
	-- room at its far end for what is fitted (a ball this high, a banner or
	-- a car twice as wide).
	rowGap = 4,
	rowPad = 10,
	rowIcon = 18,
	rowText = 15,
	fitted = 22,
	fittedWide = 2,
	-- The car's name on the left head, and what is showing on the right one.
	nameSize = 24,
	showSize = 17,
	subH = 30,
	cardGap = 6,
	-- That the cards scroll: the pins frame's pick, a third row peeking
	-- beside a bar (PINS.peek and on).
	peek = 0.42,
	fadeH = 30,
	barW = 5,
	barGap = 5,
	-- The action, the sheet's whole foot (52: a finger's 44 on the emulated
	-- phone, where this frame is drawn at 0.85; at 48 it was 41 there).
	footH = 52,
	actionSize = 18,
	revW = 104,
	revH = 48,
	swapW = 84,
	swapH = 30,
}
-- The two versions of the items' sheet, the owner choosing: the
-- LocalPlayer attribute GarageSheets, anything else the first. In Studio a
-- SHEET chip beside LAYOUT walks them.
local SHEET_ATTRIBUTE = "GarageSheets"
local SHEET_LOOKS = { "head", "plain" }
local function sheetLook(): string
	local v = lookAttr(SHEET_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(SHEET_LOOKS, v) then v else SHEET_LOOKS[1]
end

local function buildSheets(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = SHEETS
	local s, room = fitBody(touch, ctx.screen)
	local look = sheetLook()
	local headed = look == "head"
	local across = if headed then 2 else 3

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
	local sheetH = room.Y - bodyY - m.foot

	-- A sheet's sunset head: the painting across its top, rounded with the
	-- sheet, its foot sinking into the sheet's own colour (which also squares
	-- off the picture's lower corners).
	local function headOf(sheet: Frame, image: string, width: number): Frame
		-- The picture is rounded on all four corners and stands taller than
		-- its window, which cuts its lower two off square.
		local h = Make.frame(sheet, "Head")
		h.Position = UDim2.fromOffset(1, 1)
		h.Size = UDim2.fromOffset(width - 2, m.headH)
		h.ClipsDescendants = true
		local art = Make.image(h, "Art", image)
		art.Size = UDim2.new(1, 0, 1, Theme.radius.lg + 2)
		art.ScaleType = Enum.ScaleType.Crop
		Make.corner(art, Theme.radius.lg - 1)
		local sink = Make.frame(h, "Sink", Theme.color.panel, 0)
		sink.AnchorPoint = Vector2.new(0, 1)
		sink.Position = UDim2.fromScale(0, 1)
		sink.Size = UDim2.new(1, 0, m.headSink, 0)
		local fall = Instance.new("UIGradient")
		fall.Rotation = 90
		fall.Transparency = NumberSequence.new(1, m.sheet)
		fall.Parent = sink
		return h
	end

	----------------------------------------------------------------
	-- The left: the categories' sheet.
	----------------------------------------------------------------
	local catW = math.clamp(math.floor(room.X * m.cat), m.catMin, m.catMax)
	local catX = m.margin
	local cats = Panel.new(root, "Categories", { radius = Theme.radius.lg })
	cats.BackgroundTransparency = m.sheet
	cats.Position = UDim2.fromOffset(catX, bodyY)
	cats.Size = UDim2.fromOffset(catW, sheetH)
	local catHead = headOf(cats, Make.art.sheetHeadCar, catW)
	local chip = Make.frame(catHead, "Drive", Theme.color.block, Theme.alpha.block)
	chip.AnchorPoint = Vector2.new(1, 0.5)
	chip.Position = UDim2.new(1, -m.rowPad, 0.5, 0)
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, 22)
	chip.ZIndex = 2
	Make.corner(chip, Theme.radius.sm)
	Make.pad(chip, 0, 8, 0, 8)
	local chipText = Make.text(chip, "Text", "", Theme.type.label)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None
	local carName = Make.text(catHead, "Name", "", Theme.type.hero)
	carName.Position = UDim2.fromOffset(m.rowPad, 0)
	carName.Size = UDim2.new(1, -(2 * m.rowPad + 50), 1, 0)
	carName.ZIndex = 2
	-- A long name (Krown Vik Fleet) shrinks to its room.
	carName.TextScaled = true
	local nameCap = Instance.new("UITextSizeConstraint")
	nameCap.MaxTextSize = m.nameSize
	nameCap.MinTextSize = 11
	nameCap.Parent = carName

	local sheetIcons, crop = Make.art.garageIconCell, Make.art.garageIconCrop
	local function iconOf(parent: Instance, cell: number, size: number): ImageLabel
		local icon = Make.image(parent, "Icon", Make.art.garageIcons)
		-- The cell cut to its drawing (the sheet keeps a margin round each).
		icon.ImageRectSize = Vector2.new(sheetIcons - 2 * crop, sheetIcons - 2 * crop)
		icon.ImageRectOffset = Vector2.new(cell * sheetIcons + crop, crop)
		icon.Size = UDim2.fromOffset(size, size)
		return icon
	end
	type Row = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, glass: UIGradient, slot: Frame, shown: string }
	local rows: { Row } = {}
	local rowsY = m.headH + m.pad
	local count = math.max(#ctx.tabs, 1)
	local catRowH = math.floor((sheetH - rowsY - m.pad - (count - 1) * m.rowGap) / count)
	local fittedRoom = m.fitted * m.fittedWide
	for i, t in ctx.tabs do
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.Position = UDim2.fromOffset(m.pad, rowsY + (i - 1) * (catRowH + m.rowGap))
		b.Size = UDim2.fromOffset(catW - 2 * m.pad, catRowH)
		Make.corner(b, Theme.radius.md)
		Make.solid(b)
		b.Parent = cats
		local icon = iconOf(b, t.icon, m.rowIcon)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, m.rowPad, 0.5, 0)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
		local labelX = m.rowPad + m.rowIcon + 8
		label.Position = UDim2.fromOffset(labelX, 0)
		label.Size = UDim2.new(1, -(labelX + fittedRoom + m.rowPad + 4), 1, 0)
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = m.rowText
		cap.MinTextSize = 9
		cap.Parent = label
		local slot = Make.frame(b, "Fitted")
		slot.AnchorPoint = Vector2.new(1, 0.5)
		slot.Position = UDim2.new(1, -m.rowPad, 0.5, 0)
		slot.Size = UDim2.fromOffset(fittedRoom, m.fitted)
		table.insert(rows, { id = t.id, button = b, icon = icon, label = label, glass = Make.glass(b), slot = slot, shown = "" })
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
	end

	----------------------------------------------------------------
	-- The right: the items' sheet. Head, sub-tabs, cards, action.
	----------------------------------------------------------------
	local panelW = math.clamp(math.floor(room.X * m.item), m.itemMin, m.itemMax)
	local panelX = room.X - m.margin - panelW
	local panelH = sheetH
	local innerW = panelW - 2 * m.pad
	local panel = Panel.new(root, "Panel", { radius = Theme.radius.lg })
	panel.BackgroundTransparency = m.sheet
	panel.Position = UDim2.fromOffset(panelX, bodyY)
	panel.Size = UDim2.fromOffset(panelW, panelH)
	-- What is showing, on the head: its name, and its price on a dark chip
	-- while it is to be bought.
	local showName: TextLabel? = nil
	local showChip: Frame? = nil
	local showPrice: TextLabel? = nil
	if headed then
		local head = headOf(panel, Make.art.sheetHeadItem, panelW)
		local tag = Make.frame(head, "Price", Theme.color.block, Theme.alpha.block)
		tag.AnchorPoint = Vector2.new(1, 0.5)
		tag.Position = UDim2.new(1, -m.rowPad, 0.5, 0)
		tag.AutomaticSize = Enum.AutomaticSize.X
		tag.Size = UDim2.fromOffset(0, 22)
		tag.ZIndex = 2
		Make.corner(tag, Theme.radius.sm)
		Make.pad(tag, 0, 8, 0, 7)
		Make.list(tag, false, 4).VerticalAlignment = Enum.VerticalAlignment.Center
		local coin = Make.image(tag, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(13, 13)
		local amount = Make.text(tag, "Amount", "", Theme.type.number, Theme.color.gold)
		amount.LayoutOrder = 2
		amount.AutomaticSize = Enum.AutomaticSize.X
		amount.Size = UDim2.fromOffset(0, 22)
		amount.TextSize = 14
		amount.TextTruncate = Enum.TextTruncate.None
		local word = Make.text(head, "Showing", "", Theme.type.hero)
		word.Position = UDim2.fromOffset(m.rowPad, 0)
		word.ZIndex = 2
		word.TextScaled = true
		local wordCap = Instance.new("UITextSizeConstraint")
		wordCap.MaxTextSize = m.showSize
		wordCap.MinTextSize = 10
		wordCap.Parent = word
		showName, showChip, showPrice = word, tag, amount
	end
	local subsY = if headed then m.headH + m.pad else m.pad
	local subHolder = Make.frame(panel, "Subs")
	subHolder.Position = UDim2.fromOffset(m.pad, subsY)
	subHolder.Size = UDim2.fromOffset(innerW, m.subH)
	local subs: TabBar.Bar? = nil
	local note = Make.text(panel, "Note", "", Theme.type.small, Theme.color.textDim)
	note.Position = UDim2.fromOffset(m.pad + 4, subsY)
	note.TextWrapped = true
	-- SHOP PLATES, on the sub-tabs' row in the one category that has it.
	local shop = Button.new(panel, {
		text = Loc.t("garage.shopPlates"),
		kind = "secondary",
		width = innerW,
		height = m.subH,
		style = Theme.type.label,
		straight = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.extra()
			end
		end,
	})
	shop.root.Name = "Extra"
	shop.root.Position = UDim2.fromOffset(m.pad, subsY)

	-- The action: the sheet's whole foot, straight.
	local footY = panelH - m.pad - m.footH
	local action = Button.new(panel, {
		text = "",
		kind = "primary",
		width = innerW,
		height = m.footH,
		style = { font = Theme.type.button.font, size = m.actionSize },
		straight = true,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(m.pad, footY)

	-- The items: a grid that scrolls, two whole rows in sight.
	local inset = 4
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageTransparency = 1
	grid.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	grid.Parent = panel
	local cells = Instance.new("UIGridLayout")
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.CellPadding = UDim2.fromOffset(m.cardGap, m.cardGap)
	cells.Parent = grid
	Make.pad(grid, inset, inset, inset, inset)
	-- That they scroll: the sheet's colour rising over the last row's foot,
	-- and the bar down their far side.
	local fade = Make.frame(panel, "More", Theme.color.panel, 0)
	fade.Active = false
	fade.ZIndex = 2
	fade.Visible = false
	local fadeFall = Instance.new("UIGradient")
	fadeFall.Rotation = 90
	fadeFall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.75, 0.15),
		NumberSequenceKeypoint.new(1, 0),
	})
	fadeFall.Parent = fade
	local track = Make.frame(panel, "MoreBar", Theme.color.line, 0.3)
	track.Visible = false
	track.ZIndex = 3
	Make.corner(track, Theme.radius.pill)
	local thumb = Make.frame(track, "Thumb", Theme.color.gold, 0)
	thumb.ZIndex = 3
	Make.corner(thumb, Theme.radius.pill)
	local function paintMore()
		local win = grid.AbsoluteSize.Y
		local all = grid.AbsoluteCanvasSize.Y
		local at = grid.CanvasPosition.Y
		local scrolls = all - win > 4
		fade.Visible = all - win - at > 4
		track.Visible = scrolls
		if scrolls and all > 0 then
			local share = math.clamp(win / all, 0.1, 1)
			thumb.Size = UDim2.fromScale(1, share)
			thumb.Position = UDim2.fromScale(0, math.clamp(at / (all - win), 0, 1) * (1 - share))
		end
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(paintMore)

	----------------------------------------------------------------
	-- The middle: the car's room, REV at its foot, LAYOUT at its head.
	----------------------------------------------------------------
	local stageX = catX + catW + m.gap
	local stageW = math.max(panelX - m.gap - stageX, 0)
	local stage = Make.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(stageX, bodyY)
	stage.Size = UDim2.fromOffset(stageW, math.max(room.Y - bodyY, 0))
	local revSlot = Make.frame(root, "RevSlot")
	revSlot.Position = UDim2.fromOffset(stageX, room.Y - m.foot - m.revH)
	revSlot.Size = UDim2.fromOffset(m.revW, m.revH)
	local swap = Button.new(root, {
		text = Loc.t("garage.layout", nil, "LAYOUT"),
		kind = "quiet",
		width = m.swapW,
		height = m.swapH,
		style = Theme.type.label,
		straight = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.nextLayout()
			end
		end,
	})
	swap.root.Name = "Layout"
	swap.root.Position = UDim2.fromOffset(stageX, bodyY + 4)
	if RunService:IsStudio() then
		-- The owner's chip while the two versions are compared.
		local walk = Button.new(root, {
			text = "SHEET",
			kind = "quiet",
			width = m.swapW,
			height = m.swapH,
			style = Theme.type.label,
			straight = true,
			onActivated = function()
				if not ctx.busy() then
					local at = table.find(SHEET_LOOKS, look) or 1
					Players.LocalPlayer:SetAttribute(SHEET_ATTRIBUTE, SHEET_LOOKS[at % #SHEET_LOOKS + 1])
				end
			end,
		})
		walk.root.Name = "SheetLook"
		walk.root.Position = UDim2.fromOffset(stageX + m.swapW + 4, bodyY + 4)
	end

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	local cols = across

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
		local hasShop = #defs <= 1 and ctx.extra() == "shop"
		shop.root.Visible = hasShop
		local noted = #defs <= 1 and not hasShop and (ctx.note() or "") ~= ""
		note.Visible = noted
		note.Size = UDim2.fromOffset(innerW - 8, m.subH)

		-- With nothing on the sub-tabs' row (MY CARS) the cards take it.
		local entries = ctx.entries()
		local first = entries[1]
		-- A banner's card (a plate, a sun strip) or a car's: one across.
		local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
		cols = if wide then 1 else across
		-- More than the two rows in sight: a third peeks, the bar takes its room.
		local over = #entries > 2 * cols
		local gridY = subsY + (if #defs > 1 or hasShop or noted then m.subH + m.pad else 0)
		local gridH = footY - m.pad - gridY
		local gridW = innerW - (if over then m.barW + m.barGap else 0)
		grid.Position = UDim2.fromOffset(m.pad - inset, gridY - inset)
		grid.Size = UDim2.fromOffset(gridW + 2 * inset, gridH + 2 * inset)
		local cardH = if over then math.floor((gridH - 2 * m.cardGap) / (2 + m.peek)) else math.floor((gridH - m.cardGap) / 2)
		fade.Position = UDim2.fromOffset(1, gridY + gridH + inset - m.fadeH)
		fade.Size = UDim2.fromOffset(panelW - 2, m.fadeH)
		track.Position = UDim2.fromOffset(panelW - m.pad - m.barW, gridY)
		track.Size = UDim2.fromOffset(m.barW, gridH)
		local cw = math.floor((gridW - m.cardGap * (cols - 1)) / cols)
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
		paintMore()
	end

	-- What a category has on the car now, at its row's far end: drawn again
	-- only when it changes.
	local fittedOf = ctx.fitted
	local function paintFitted(row: Row)
		local e = if fittedOf then fittedOf(row.id) else nil
		local sig = if e then `{e.key}|{e.shape}` else ""
		if sig == row.shown then
			return
		end
		row.shown = sig
		row.slot:ClearAllChildren()
		if not e then
			return
		end
		local d = m.fitted
		local tile = Make.frame(row.slot, "Tile", Theme.color.line, 0)
		tile.AnchorPoint = Vector2.new(1, 0.5)
		tile.Position = UDim2.fromScale(1, 0.5)
		tile.Size = if e.shape == "car" then UDim2.fromOffset(d * m.fittedWide, d + 4)
			elseif e.shape == "wide" then UDim2.fromOffset(d * m.fittedWide, math.floor(d * 0.7))
			else UDim2.fromOffset(d, d)
		Make.corner(tile, if e.shape == "swatch" then Theme.radius.pill else Theme.radius.sm)
		Make.stroke(tile, Color3.new(1, 1, 1), Theme.stroke.hair, 0.75)
		local ok, err = pcall(function(): any
			e.draw(tile)
			return nil
		end)
		if not ok then
			warn(`[Garage] drawing what {row.id} has fitted: {err}`)
		end
		if e.shape == "swatch" then
			for _, c in tile:GetChildren() do
				if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
					Make.corner(c, Theme.radius.pill)
				end
			end
		end
	end

	local function refresh()
		local tab = ctx.tab()
		for _, r in rows do
			local on = r.id == tab
			r.button.BackgroundColor3 = if on then Theme.color.text else Theme.color.block
			r.button.BackgroundTransparency = if on then 0 else Theme.alpha.block
			r.glass.Enabled = not on
			r.icon.ImageColor3 = if on then Theme.color.ink else Theme.color.text
			r.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
			paintFitted(r)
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
		-- What is showing, on the head: its name, and its price while it is
		-- to be bought (the name takes the room the price leaves).
		local word, tag, amount = showName, showChip, showPrice
		if word and tag and amount then
			local priced = a == "buy" and f.price > 0
			tag.Visible = priced
			amount.Text = Make.money(f.price)
			local priceW = if priced then math.ceil(#amount.Text * 7.5) + 36 else 0
			word.Text = string.upper(f.name)
			word.Size = UDim2.new(1, -(2 * m.rowPad + priceW), 1, 0)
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
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - inset * s, 0)) })
		elseif at + h > pos + win then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + inset * s) })
		end
	end

	-- Coming in: each sheet from its side, the title and the cash from
	-- theirs, REV from below.
	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(title, Vector2.new(-Theme.slide, 0))
		Motion.arrive(cats, Vector2.new(-Theme.slide, 0))
		Motion.arrive(panel, Vector2.new(Theme.slide, 0))
		Motion.arrive(cash.root, Vector2.new(Theme.slide, 0))
		Motion.arrive(revSlot, Vector2.new(0, Theme.slide))
	end

	return {
		root = root,
		stage = stage,
		revSlot = revSlot,
		scale = s,
		-- A toast sits under LAYOUT's row.
		barFoot = bodyY + m.swapH + 10,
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
-- A phone's garage as tiles and one opened sheet (the owner's pick of
-- 2026-11-27, of the garage11 round, which redrew the "two thumbs" frame
-- they had on their phone: "implement the right side like this [F]: left
-- like this [A]"; a phone's first frame since). The bones are two thumbs':
-- the parts under the left thumb, the items under the right, the car
-- between.
--
--   left    two thumbs' grid (tilesGrid, below), since the owner's second
--           thoughts the same day; or, behind GarageRail, what was built
--           first:
--           MY CARS, which is no part of the car, as one wide tile; under
--           it the car's parts as tiles two across, an icon over its word,
--           each with a sand-gold hairline; the picked one light. No LAYOUT
--           among them.
--   right   the pins frame's panel (tilesCards, below), since the owner's
--           second thoughts the same day; or, behind GarageTiles, what was
--           built first:
--           one sheet. Its head is a light block that says where you are,
--           the part small over the kind large (PAINT over COLOUR), with a
--           ‹: a tap folds the sheet to the part's kinds, a row each, and a
--           tap on a row opens it again. A part with one kind has its name
--           there and nothing to fold. Under the head a colour is a swatch
--           with only its price under it (a tick in its place on what is
--           yours), three across and three rows in sight; anything else is
--           a card that keeps its name, two across (a banner or a car: one).
--           The one action is the sheet's foot, straight: BUY, a coin, the
--           price.
--   middle  the car's name and drive under the top; REV at the foot, where
--           it stood beside the action; LAYOUT (to a phone's other frames,
--           while it keeps them) a quiet block at the stage's head, as the
--           sheets frame has it.
--
-- Its sides are the same in every language, as two thumbs' are.
------------------------------------------------------------------------

-- In reference pixels; the frame is drawn at 0.85 on the emulated phone, and
-- the sizes beside each are the concepts' on that phone (the round's boxes:
-- tools/concepts/make_garage11_jobs.py).
local TILES = {
	margin = 10,
	-- The sheet's right edge is the cash's over it (Chrome's 13).
	right = 13,
	top = 6,
	foot = 10,
	gap = 8,
	-- The left. A part's tile (59 x 85 on the phone), as tall as three rows of
	-- them let it be under MY CARS, at most `tileH`; MY CARS is 48 high there.
	tileW = 70,
	tileH = 108,
	tileGap = 4,
	wideH = 56,
	-- The concepts' corners are nearly square: a tile's, the head's, a kind's
	-- row's and the action's (the theme's `md`, 10, read as pills beside
	-- them); the sheet's own is `md` for the same reason, where a panel's is
	-- `lg`.
	corner = 6,
	-- A tile's sand-gold hairline, this see-through (0.45 was fainter than
	-- the concept's beside it).
	edge = 0.3,
	-- The concept's icons are near half their tile's width and its words
	-- large (at 34 and 14, and MY CARS' key at 22, they read thin beside it
	-- on the emulator).
	iconSize = 40,
	iconGap = 5, -- between a tile's icon and its word
	wordH = 17,
	wordSize = 15,
	wideIcon = 28,
	wideGap = 8,
	wideWord = 18,
	-- The right: two thumbs' sheet (190 px on the phone), all but solid as
	-- the sheets frame's is (through a panel's 0.15 the workshop showed as
	-- brown bars between the cards).
	panel = 0.26,
	panelMin = 204,
	panelMax = 250,
	sheet = 0.06,
	pad = 7,
	-- The head (40 on the phone): the part small over the kind large.
	headH = 47,
	headSide = 30, -- the ‹'s room, kept clear at both ends so the words stay centred
	back = 32,
	partSize = 11,
	kindSize = 21,
	-- Folded: a kind's row (47 on the phone).
	kindH = 56,
	kindGap = 5,
	kindWord = 19,
	-- SHOP PLATES or a note, between the head and the cards.
	subH = 30,
	-- The cards: a colour three across with three rows in sight (56 x 64 on
	-- the phone while they all fit), anything else two with two.
	across = 3,
	rows = 3,
	cardGap = 6,
	-- That they scroll: the pins frame's pick, a row peeking beside a bar
	-- (PINS.peek and on). A third of a row here: its swatch's top shows.
	peek = 0.3,
	fadeH = 26,
	barW = 5,
	barGap = 5,
	-- The action, the sheet's whole foot (48 on the phone).
	footH = 57,
	actionSize = 20,
	coin = 19,
	buyGap = 7,
	-- The middle.
	nameSize = 28,
	nameH = 34,
	nameGap = 14,
	-- REV keeps the place it had beside two thumbs' action (its THUMBS.revW,
	-- actionW and actionGap): the concepts were drawn over it standing there.
	revW = 108,
	revH = 48,
	pairW = 108 + 6 + 200,
	swapW = 84,
	swapH = 30,
}
-- The slots drawn as bare swatches: a colour is its swatch. Every other
-- thing keeps its name on its card (a rim or a lamp is a dot of its colour:
-- without its name it is nothing).
local TILES_BARE: { [string]: boolean } = { paint = true }

-- The settled frame, polished (the owner, 2026-11-27, of six finishes drawn
-- for it, garage12: "no these are too agressive changes, just a polish - dont
-- generate images actually work on the variations in the studio"). Small
-- things only, each a look of the same frame, the LocalPlayer attribute
-- GaragePolish; the owner chose "glass" on 2026-12-06 ("look 4 for that
-- layout"), so it is what an unset attribute gives and the LOOK chip that
-- walked them is gone; the others are reached by the attribute alone:
--   plain  as the two frames it was joined from are
--   rim    the tiles wear the panel's own outline (sand gold along the top,
--          falling to the plain hairline), so the two sides read as one set
--   gold   rim, and the tiles' icons sand gold over their cream words
--   glass  rim, and the tiles and the panel smokier: the room shows through
--   gloss  rim, and a paint's ball catches the light: one soft highlight
-- They reach two thumbs' grid and the pins panel only (the sides built from
-- concepts, GarageRail "wide" and GarageTiles "opened", keep their own look).
local POLISH_ATTRIBUTE = "GaragePolish"
local POLISHES = { "plain", "rim", "gold", "glass", "gloss" }
-- ("gloss" lights the flat discs' balls, which the store's pictures have
-- replaced, ART_LOOKS: with GarageArt "flat".)
local POLISH_MAIN = "glass"
local function polishLook(): string
	local v = Players.LocalPlayer:GetAttribute(POLISH_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(POLISHES, v) then v else POLISH_MAIN
end
local POLISH = {
	-- "glass": how see-through an idle tile and the panel are (a tile is
	-- 0.04 and a panel 0.15 otherwise; the cards stay solid, so every word
	-- still has a dark ground).
	tileGlass = 0.3,
	panelGlass = 0.34,
	-- "gloss": the highlight on a paint's ball, a soft white spot this
	-- see-through, this share of the ball across, centred here on it (up and
	-- to the left, where the workshop's lamps are).
	shine = 0.45,
	shineSize = 0.66,
	shineAt = Vector2.new(0.36, 0.3),
}
-- A panel's outline (Panel.new's) on another surface.
local function rimOf(o: GuiObject)
	local edge = Make.stroke(o, Color3.new(1, 1, 1), Theme.stroke.hair, Theme.glass.rim)
	local run = Instance.new("UIGradient")
	run.Rotation = 90
	run.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.gold),
		ColorSequenceKeypoint.new(0.35, Theme.color.line),
		ColorSequenceKeypoint.new(1, Theme.color.line),
	})
	run.Parent = edge
end

-- The frame's right side, the LocalPlayer attribute GarageTiles: unset or
-- "cards", the pins frame's panel (the owner's pick of 2026-11-27, second
-- thoughts on the first); three variations of that panel built in the game
-- (the owner, the same day, of the polished frame: "work on some right side
-- variations"; tilesCards says where each departs); and "opened", the sheet
-- of concept garage11 F built first. The owner settled on the first the
-- same day ("keep it like it was ebfore but just polish it"), so the chip
-- that walked them is gone and the attribute alone reaches the others.
--   rows3    the same cards, three rows of them in sight where two were
--   balls    a paint is its ball and its price, three across and three
--            rows in sight: the panel's foot already names the one showing
--   buywide  the action is the foot's whole width under the name and price,
--            and the tabs a finger high
local TILES_ATTRIBUTE = "GarageTiles"
local TILES_LOOKS = { "cards", "rows3", "balls", "buywide", "opened" }
-- "buywide": the tabs' height (30 is 25 px on the emulated phone; 40 is 34),
-- the line over the action that carries the name and the price, and the
-- name's share of that line.
local CARDS = { subH = 40, lineH = 22, nameShare = 0.62 }
local function tilesLook(): string
	local v = lookAttr(TILES_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(TILES_LOOKS, v) then v else TILES_LOOKS[1]
end

-- The tiles frame's right side, one of two (TILES_LOOKS), and what the
-- frame needs of it.
------------------------------------------------------------------------
-- The garage on a PC (the owner, 2026-12-16: "the custom garage on pc looks
-- horrible - see if you can find old layouts we had from other branches +
-- the current phone and show all of them to me and let me cycle them").
-- Every layout is the tiles frame's pieces (the phone's settled garage, in
-- its colours and parts) laid out in an older frame's arrangement; a
-- PcPlan says which. GaragePanel walks them by the LocalPlayer attribute
-- PcGarage, and the LAYOUT chip in the head shows which is up:
--   PHONE     the phone's garage as it is, sized up: the parts as a 2 x 3
--             grid on the left, BACK and REV at the foot, the items' panel
--             on the right
--   SHOWCASE  desktop-ui's PC garage (2026-10-14, the ui-polish pick of
--             2026-11-09): the parts as one column of words down the left,
--             BACK under them, the items three across in a wider column on
--             the right under the cash
--   SHADE     garage-ui-overhaul's (2026-10-06, then desktop-ui's SHADE):
--             the column and the items' panel side by side on the left, the
--             car on the right
--   DOCK      desktop-ui's DOCK (2026-10-12): the parts as a row of tiles
--             along the foot with BACK at its start and REV at its end, the
--             items' panel over it on the left, the car on the right
-- The head (MY CARS, the car's name, the chip) and the cash are drawn at
-- the PC menus' own scale and places (Chrome), the body larger.
------------------------------------------------------------------------
local PC_GARAGE = {
	-- The body is drawn this many reference pixels tall whatever the
	-- window, so it is the phone's garage made bigger: a phone's room is
	-- about 844 x 412 (the owner's phone under the top bar), and a little
	-- taller here leaves a PC's wider car room. 470 is 2.2x on a 1080p
	-- screen, 1.16x in a 1024 x 603 window.
	roomH = PC_BODY_H,
	scaleMin = 0.6,
	scaleMax = 2.4,
	-- A card's height over its width, the phone panel's (120 x 117 for a
	-- colour, 246 x 117 for a plate or a car): a taller panel shows more
	-- rows of the same shape rather than stretched cards.
	aspect = { item = 0.98, wide = 0.48 },
	-- PHONE: the 2 x 3 tiles at most this tall (the phone's 82; a PC's
	-- taller room would leave a gap under them).
	tileMax = 100,
	-- The column of parts (SHOWCASE, SHADE): a row's height at most and at
	-- least, the gap between rows, the icon and the word, the gap above
	-- BACK, which ends the column as the tiles' BACK does.
	columnW = 158,
	rowMax = 54,
	rowMin = 40,
	rowGap = 6,
	rowIcon = 24,
	rowWord = 16,
	backH = 44,
	backGap = 16,
	-- SHOWCASE's column: desktop-ui's was 372 with three blocks across;
	-- here 344 across three (a plate or a car two).
	showcaseW = 344,
	showcaseAcross = 3,
	showcaseWide = 2,
	-- SHADE's and DOCK's panels on the left: the phone's two across, a
	-- little wider than its 246.
	leftW = 290,
	-- DOCK: the row's height, a part's tile and BACK's width in it.
	dockH = 62,
	dockTileW = 74,
	dockBackW = 112,
	dockGap = 6,
	dockIcon = 24,
	-- FOOT BAR (the owner, 2026-12-16, of BOTTOM STRIP: "buttons on the
	-- bottm but bigger better aligned"): one bar from the head's left
	-- margin to the cash's right edge, BACK then the parts; a part an icon
	-- over its word, the bar this tall, BACK this wide.
	footH = 74,
	footBackW = 124,
	footGap = 6,
	footIcon = 30,
	footWord = 15,
	-- FOOT GRID: the parts as two rows of three wide buttons (an icon then
	-- its word) under the car, BACK over REV in a column before them.
	gridH = 52,
	gridBackW = 112,
	gridIcon = 24,
	gridWord = 15,
	-- The smallest a bottom menu's word shrinks to (fitWord).
	wordMin = 10,
	-- TABS ON TOP: the parts as two rows of three tabs over the panel.
	tabsH = 56,
	tabsIcon = 24,
	tabsWord = 13,
	-- SLANT BAR: the bar's blocks leaning as the store's tabs, words alone.
	slantH = 58,
	slantGap = 4,
	slantWord = 17,
	-- ICON DOCK: square tiles of icons, the picked one this wide with its
	-- word.
	iconsH = 66,
	iconsIcon = 30,
	iconsWord = 16,
	iconsOpenW = 158,
	-- The LAYOUT chip in the head (in the PC menus' reference pixels): its
	-- width (LAYOUT 5/5 · SHOWCASE at 15), its gap from the car's name.
	chipW = 236,
	chipGap = 14,
	chipWord = 15,
	-- The BOTTOM chip beside it (BOTTOM 3/5 · SLANT at 15).
	bottomChipW = 196,
}

-- Where a PC layout puts the items' panel (tilesCards): its left edge and
-- width, and how many across (a plate or a car `wideAcross`).
type CardsPlace = { x: number, w: number, across: number, wideAcross: number }

-- A PC layout of the tiles frame (PC_GARAGE): the parts as the phone's
-- grid, a column or a dock along the foot; the items' panel at the right
-- or the left.
-- "phone": none of that, the phone's own arrangement sized up, in the
-- variation `looks` names (the attributes a phone picks it by: `forced`).
type PcPlan = {
	rail: "grid" | "column" | "dock" | "phone" | "foot" | "block" | "tabs" | "slant" | "icons" | "dockparts",
	looks: { [string]: string }?,
	panel: "right" | "left",
	panelW: number?, -- nil: the phone's share
	across: number,
	wideAcross: number,
}

type TilesSide = {
	panel: Frame,
	x: number, -- its left edge
	fill: () -> (),
	refresh: () -> (),
	pop: (key: string) -> (),
	cols: () -> number,
	focus: (key: string?, quiet: boolean?) -> (),
}

-- "opened": the sheet of concept garage11 F, the frame's first right side
-- (2026-11-27, replaced the same day; kept behind GarageTiles).
local function tilesOpened(root: Frame, ctx: Types.Ctx, s: number, room: Vector2, bodyY: number, sideRoom: number): TilesSide
	local m = TILES
	local panelW = math.clamp(math.floor(room.X * m.panel), m.panelMin, m.panelMax)
	local panelX = room.X - m.right - panelW
	local panelH = sideRoom
	local innerW = panelW - 2 * m.pad
	local panel = Panel.new(root, "Panel", { radius = Theme.radius.md })
	panel.BackgroundTransparency = m.sheet
	panel.Position = UDim2.fromOffset(panelX, bodyY)
	panel.Size = UDim2.fromOffset(panelW, panelH)

	-- Folded: the part's kinds show in the cards' place. Opened again by a
	-- kind's row, and by any change of part.
	local folded = false
	local kinded = false -- the part showing has more than one kind
	local filledTab = ""
	local repaint: () -> () = function() end

	local head = Instance.new("TextButton")
	head.Name = "Head"
	head.Text = ""
	head.AutoButtonColor = false
	head.BorderSizePixel = 0
	head.BackgroundColor3 = Theme.color.text
	head.Position = UDim2.fromOffset(m.pad, m.pad)
	head.Size = UDim2.fromOffset(innerW, m.headH)
	Make.corner(head, m.corner)
	Make.solid(head)
	head.Parent = panel
	local back = Make.text(head, "Back", "‹", Theme.type.hero, Theme.color.ink)
	back.Position = UDim2.fromOffset(0, -2)
	back.Size = UDim2.fromOffset(m.headSide, m.headH)
	back.TextSize = m.back
	back.TextXAlignment = Enum.TextXAlignment.Center
	local partWord = Make.text(head, "Part", "", Theme.type.label, Theme.color.ink)
	partWord.Position = UDim2.fromOffset(m.headSide, 5)
	partWord.Size = UDim2.fromOffset(innerW - 2 * m.headSide, m.partSize + 2)
	partWord.TextSize = m.partSize
	partWord.TextXAlignment = Enum.TextXAlignment.Center
	local kindWord = Make.text(head, "Kind", "", Theme.type.title, Theme.color.ink)
	kindWord.TextXAlignment = Enum.TextXAlignment.Center
	kindWord.TextScaled = true
	local kindCap = Instance.new("UITextSizeConstraint")
	kindCap.MaxTextSize = m.kindSize
	kindCap.MinTextSize = 10
	kindCap.Parent = kindWord
	head.Activated:Connect(function()
		if kinded and not folded and not ctx.busy() then
			folded = true
			Sound.play("tab")
			repaint()
		end
	end)

	local bodyTop = m.pad + m.headH + m.pad
	-- The part's kinds, a row each (built on fill).
	local kinds = Make.frame(panel, "Kinds")
	kinds.Position = UDim2.fromOffset(m.pad, bodyTop)
	kinds.Size = UDim2.fromOffset(innerW, 0)
	kinds.AutomaticSize = Enum.AutomaticSize.Y
	kinds.Visible = false
	Make.list(kinds, true, m.kindGap)

	local note = Make.text(panel, "Note", "", Theme.type.small, Theme.color.textDim)
	note.Position = UDim2.fromOffset(m.pad + 4, bodyTop)
	note.Size = UDim2.fromOffset(innerW - 8, m.subH)
	note.TextWrapped = true
	-- SHOP PLATES, over the cards in the one category that has it.
	local shop = Button.new(panel, {
		text = Loc.t("garage.shopPlates"),
		kind = "secondary",
		width = innerW,
		height = m.subH,
		style = Theme.type.label,
		straight = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.extra()
			end
		end,
	})
	shop.root.Name = "Extra"
	shop.root.Position = UDim2.fromOffset(m.pad, bodyTop)

	-- The action: the sheet's whole foot, straight. To buy, its words are a
	-- row of its own: BUY, the coin, the price.
	local footY = panelH - m.pad - m.footH
	local action = Button.new(panel, {
		text = "",
		kind = "primary",
		width = innerW,
		height = m.footH,
		style = { font = Theme.type.button.font, size = m.actionSize },
		straight = true,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(m.pad, footY)
	local actionCorner = action.root:FindFirstChildOfClass("UICorner")
	if actionCorner then
		actionCorner.CornerRadius = UDim.new(0, m.corner)
	end
	local buy = Make.frame(action.root, "Buy")
	buy.AnchorPoint = Vector2.new(0.5, 0.5)
	buy.Position = UDim2.fromScale(0.5, 0.5)
	buy.AutomaticSize = Enum.AutomaticSize.X
	buy.Size = UDim2.fromOffset(0, m.footH)
	Make.list(buy, false, m.buyGap)
	local buyWord = Make.text(buy, "Word", Loc.t("action.buy"), Theme.type.button, Theme.color.accentInk)
	buyWord.LayoutOrder = 1
	buyWord.AutomaticSize = Enum.AutomaticSize.X
	buyWord.Size = UDim2.fromOffset(0, m.footH)
	buyWord.TextSize = m.actionSize
	buyWord.TextTruncate = Enum.TextTruncate.None
	local buyCoin = Make.image(buy, "Coin", Make.art.coin)
	buyCoin.LayoutOrder = 2
	buyCoin.Size = UDim2.fromOffset(m.coin, m.coin)
	local buyPrice = Make.text(buy, "Price", "", Theme.type.number, Theme.color.accentInk)
	buyPrice.LayoutOrder = 3
	buyPrice.AutomaticSize = Enum.AutomaticSize.X
	buyPrice.Size = UDim2.fromOffset(0, m.footH)
	buyPrice.TextSize = m.actionSize
	buyPrice.TextTruncate = Enum.TextTruncate.None

	-- The cards: a grid that scrolls.
	local inset = 4
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageTransparency = 1
	grid.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	grid.Parent = panel
	local cells = Instance.new("UIGridLayout")
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.CellPadding = UDim2.fromOffset(m.cardGap, m.cardGap)
	cells.Parent = grid
	Make.pad(grid, inset, inset, inset, inset)
	-- That they scroll: the sheet's colour rising over the peeking row's
	-- foot, and the bar down their far side.
	local fade = Make.frame(panel, "More", Theme.color.panel, 0)
	fade.Active = false
	fade.ZIndex = 2
	fade.Visible = false
	local fadeFall = Instance.new("UIGradient")
	fadeFall.Rotation = 90
	fadeFall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.75, 0.15),
		NumberSequenceKeypoint.new(1, 0),
	})
	fadeFall.Parent = fade
	local track = Make.frame(panel, "MoreBar", Theme.color.line, 0.3)
	track.Visible = false
	track.ZIndex = 3
	Make.corner(track, Theme.radius.pill)
	local thumb = Make.frame(track, "Thumb", Theme.color.gold, 0)
	thumb.ZIndex = 3
	Make.corner(thumb, Theme.radius.pill)
	local function paintMore()
		local win = grid.AbsoluteSize.Y
		local all = grid.AbsoluteCanvasSize.Y
		local at = grid.CanvasPosition.Y
		local scrolls = grid.Visible and all - win > 4
		fade.Visible = grid.Visible and all - win - at > 4
		track.Visible = scrolls
		if scrolls and all > 0 then
			local share = math.clamp(win / all, 0.1, 1)
			thumb.Size = UDim2.fromScale(1, share)
			thumb.Position = UDim2.fromScale(0, math.clamp(at / (all - win), 0, 1) * (1 - share))
		end
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(paintMore)

	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	local cols = m.across
	local hasShop, noted = false, false

	local function fill()
		for _, c in grid:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for _, c in kinds:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		grid.CanvasPosition = Vector2.zero

		-- Another part: its sheet comes opened.
		local tab = ctx.tab()
		if tab ~= filledTab then
			filledTab = tab
			folded = false
		end
		local defs = ctx.views()
		kinded = #defs > 1
		if kinded then
			for i, d in defs do
				local row = Instance.new("TextButton")
				row.Name = "Kind_" .. d.id
				row.Text = ""
				row.AutoButtonColor = false
				row.BorderSizePixel = 0
				row.BackgroundColor3 = Theme.color.block
				row.BackgroundTransparency = Theme.alpha.block
				row.LayoutOrder = i
				row.Size = UDim2.fromOffset(innerW, m.kindH)
				Make.corner(row, m.corner)
				Make.stroke(row, Theme.color.gold, Theme.stroke.hair, m.edge)
				Make.glass(row)
				Make.solid(row)
				row.Parent = kinds
				local word = Make.text(row, "Word", Loc.t("garage.view." .. d.id, nil, d.label), Theme.type.title)
				word.Position = UDim2.fromOffset(14, 0)
				word.Size = UDim2.new(1, -14 - m.headSide, 1, 0)
				word.TextSize = m.kindWord
				local go = Make.text(row, "Go", "›", Theme.type.hero, Theme.color.gold)
				go.AnchorPoint = Vector2.new(1, 0)
				go.Position = UDim2.new(1, 0, 0, -2)
				go.Size = UDim2.new(0, m.headSide, 1, 0)
				go.TextSize = m.back
				go.TextXAlignment = Enum.TextXAlignment.Center
				row.Activated:Connect(function()
					if ctx.busy() then
						return
					end
					folded = false
					-- The kind showing tapped again fills nothing: open it here.
					repaint()
					ctx.act.view(d.id)
				end)
			end
		end
		hasShop = ctx.extra() == "shop"
		noted = not hasShop and (ctx.note() or "") ~= ""

		local entries = ctx.entries()
		local first = entries[1]
		-- A banner's card (a plate, a sun strip) or a car's: one across.
		local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
		local bare = first ~= nil and first.slot ~= nil and TILES_BARE[first.slot] == true
		cols = if wide then 1 elseif bare then m.across else 2
		local sight = if bare then m.rows else 2
		-- More than the rows in sight: one more peeks, the bar takes its room.
		local over = #entries > sight * cols
		local gridY = bodyTop + (if hasShop or noted then m.subH + m.pad else 0)
		local gridH = footY - m.pad - gridY
		local gridW = innerW - (if over then m.barW + m.barGap else 0)
		grid.Position = UDim2.fromOffset(m.pad - inset, gridY - inset)
		grid.Size = UDim2.fromOffset(gridW + 2 * inset, gridH + 2 * inset)
		local cardH = if over then math.floor((gridH - sight * m.cardGap) / (sight + m.peek)) else math.floor((gridH - (sight - 1) * m.cardGap) / sight)
		fade.Position = UDim2.fromOffset(1, gridY + gridH + inset - m.fadeH)
		fade.Size = UDim2.fromOffset(panelW - 2, m.fadeH)
		track.Position = UDim2.fromOffset(panelW - m.pad - m.barW, gridY)
		track.Size = UDim2.fromOffset(m.barW, gridH)
		local cw = math.floor((gridW - m.cardGap * (cols - 1)) / cols)
		cells.CellSize = UDim2.fromOffset(cw, cardH)
		for i, e in entries do
			local card = ItemCard.new(grid, {
				width = cw,
				height = cardH,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				bare = bare,
				round = not bare and e.shape == "swatch",
				wide = e.shape == "wide" or e.shape == "car",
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
		local partName = ""
		for _, t in ctx.tabs do
			if t.id == tab then
				partName = Loc.t("garage.tab." .. t.id, nil, t.label)
			end
		end

		-- The head: where you are, and the way up from a kind. Folded, it is
		-- the part's name as a heading over its kinds, not a block to tap.
		local open = not (folded and kinded)
		local kindName = partName
		if kinded and open then
			local view = ctx.view()
			for _, d in ctx.views() do
				if d.id == view then
					kindName = Loc.t("garage.view." .. d.id, nil, d.label)
				end
			end
		end
		local stacked = kinded and open
		head.BackgroundTransparency = if open then 0 else 1
		back.Visible = stacked
		partWord.Visible = stacked
		partWord.Text = partName
		kindWord.Text = kindName
		kindWord.TextColor3 = if open then Theme.color.ink else Theme.color.text
		local side = if stacked then m.headSide else 8
		kindWord.Position = UDim2.fromOffset(side, if stacked then m.partSize + 5 else 0)
		kindWord.Size = UDim2.fromOffset(innerW - 2 * side, if stacked then m.headH - m.partSize - 8 else m.headH)

		kinds.Visible = not open
		grid.Visible = open
		shop.root.Visible = open and hasShop
		note.Visible = open and noted
		note.Text = ctx.note() or ""
		paintMore()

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
		action.root.Visible = open and a ~= "none"
		-- BUY with its coin and price, unless the action brings its own words.
		local priced = a == "buy" and f.label == nil
		buy.Visible = priced
		if a == "buy" then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(f.label or "")
			buyCoin.Visible = f.price > 0
			buyPrice.Visible = f.price > 0
			buyPrice.Text = Make.money(f.price)
		elseif a == "drive" then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(f.label or Loc.t("action.drive"))
		else
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText(f.label or Loc.t("action.onCar"))
		end
	end
	repaint = refresh

	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = grid.AbsoluteSize.Y
		local pos = grid.CanvasPosition.Y
		if at < pos then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - inset * s, 0)) })
		elseif at + h > pos + win then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + inset * s) })
		end
	end

	return {
		panel = panel,
		x = panelX,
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
	}
end

-- "cards": the pins frame's panel exactly, measures and all (PINS; the
-- owner, 2026-11-27, of the opened sheet as built, with a picture of the
-- pins frame on their phone: "actually make the right side like this
-- exactly"): the sub-tabs across its head, the items as cards two across
-- with their names, a third row peeking beside a gold bar (GarageScroll),
-- and its foot, what is showing and its price beside the leaning action.
-- The code is buildPins' own, so the two cannot drift apart unnoticed: a
-- change to one is owed to the other. `polish` (POLISHES) adds the two
-- lines marked as its own, and `variant` (TILES_LOOKS) departs where marked;
-- as "cards" it is that panel untouched.
-- Right-panel card polish for MY CARS & PLATES (the owner, 2026-12-07:
-- "i like the right side but the individual options for cars and plates can
-- be improved"):
--   polished  Make.painted cutout cars + shadow + drivetrain badge, and true
--             2.15:1 full-width GCC plates + region badge (2 rows in sight).
--   compact   same upgraded cars & plates, 3 rows in sight (less scrolling).
--   classic   original grey-box car photos & small plate boxes for A/B.
local CARDS_ATTRIBUTE = "GarageCards"
local CARDS_LOOKS = { "polished", "compact", "classic" }
local function cardsLook(): string
	local v = Players.LocalPlayer:GetAttribute(CARDS_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(CARDS_LOOKS, v) then v else CARDS_LOOKS[1]
end

local function tilesCards(root: Frame, ctx: Types.Ctx, s: number, room: Vector2, bodyY: number, sideRoom: number, polish: string, variant: string, dressed: boolean?, place: CardsPlace?): TilesSide
	local m = PINS
	local cardStyle = cardsLook()
	-- (The variants, not buildPins': TILES_LOOKS. They depart here and at
	-- the lines that read these.)
	local sight = if variant == "rows3" or variant == "balls" then 3 else 2
	local stacked = variant == "buywide"
	local pictured = artLook() == "store"
	local subH = if stacked then CARDS.subH else m.subH
	local lineH = if stacked then CARDS.lineH else 0
	local panelW = if place then place.w else math.clamp(math.floor(room.X * m.panel), m.panelMin, m.panelMax)
	local panelX = if place then place.x else room.X - m.right - panelW
	local panelH = sideRoom
	local innerW = panelW - 2 * m.pad
	local panel = Panel.new(root, "Panel", { radius = Theme.radius.lg })
	panel.Position = UDim2.fromOffset(panelX, bodyY)
	panel.Size = UDim2.fromOffset(panelW, panelH)
	-- (The polish, not buildPins': POLISHES.)
	if polish == "glass" then
		panel.BackgroundTransparency = POLISH.panelGlass
	end
	local subHolder = Make.frame(panel, "Subs")
	subHolder.Position = UDim2.fromOffset(m.pad, m.pad)
	subHolder.Size = UDim2.fromOffset(innerW, subH)
	local subs: TabBar.Bar? = nil
	local note = Make.text(panel, "Note", "", Theme.type.small, Theme.color.textDim)
	note.Position = UDim2.fromOffset(m.pad + 4, m.pad)
	note.TextWrapped = true
	-- SHOP PLATES, on the head's row in the one category that has it (it
	-- has no sub-tabs).
	local shop = Button.new(panel, {
		text = Loc.t("garage.shopPlates"),
		kind = "secondary",
		width = innerW,
		height = subH,
		style = Theme.type.label,
		straight = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.extra()
			end
		end,
	})
	shop.root.Name = "Extra"
	shop.root.Position = UDim2.fromOffset(m.pad, m.pad)

	-- The foot: what is showing, its price under it, and the action.
	local footY = panelH - m.pad - m.footH
	local actionW = if stacked then innerW else math.floor(innerW * m.action)
	local action = Button.new(panel, {
		text = "",
		kind = "primary",
		width = actionW,
		-- Its face stands over its box: the two fill the foot.
		height = m.footH - Theme.raisedLift,
		style = { font = Theme.type.button.font, size = m.actionSize },
		sound = "",
		-- "make the button not slanted" (the owner, 2026-12-08): the panel it
		-- stands in is straight.
		straight = true,
		raised = true,
		-- Dressed as the store: the store's button colour (Fade).
		fade = dressed,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(panelW - m.pad - actionW, footY + Theme.raisedLift)
	local wordW = if stacked then math.floor(innerW * CARDS.nameShare) else innerW - actionW - 6
	local footName = Make.text(panel, "Showing", "", Theme.type.label)
	footName.Size = UDim2.fromOffset(wordW - 2, 16)
	footName.TextScaled = true
	local footCap = Instance.new("UITextSizeConstraint")
	footCap.MaxTextSize = Theme.type.label.size
	footCap.MinTextSize = 8
	footCap.Parent = footName
	local priceRow = Make.frame(panel, "Price")
	priceRow.Size = UDim2.fromOffset(wordW - 2, 16)
	local priceList = Make.list(priceRow, false, 4)
	if stacked then
		-- At the line's far end, opposite the name.
		priceRow.AnchorPoint = Vector2.new(1, 0)
		priceRow.Size = UDim2.fromOffset(innerW - wordW - 6, 16)
		priceList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	end
	local coin = Make.image(priceRow, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(13, 13)
	local price = Make.text(priceRow, "Amount", "", Theme.type.number, Theme.color.gold)
	price.LayoutOrder = 2
	price.AutomaticSize = Enum.AutomaticSize.X
	price.Size = UDim2.fromOffset(0, 16)
	price.TextSize = 14
	price.TextTruncate = Enum.TextTruncate.None

	-- The items: a grid that scrolls, two whole rows in sight.
	local inset = 4
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageTransparency = 1
	grid.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	grid.Parent = panel
	local cells = Instance.new("UIGridLayout")
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.CellPadding = UDim2.fromOffset(m.cardGap, m.cardGap)
	cells.Parent = grid
	Make.pad(grid, inset, inset, inset, inset)

	-- That the cards scroll (PINS.peek and on). Each piece shows only while
	-- there is something to scroll to.
	local cue = scrollCue()
	local peeks = cue == "peek" or cue == "both"
	local bars = cue == "bar" or cue == "both"
	-- peek: the panel's own colour rising over the last row's foot.
	local fade = Make.frame(panel, "More", Theme.color.panel, 0)
	fade.Active = false
	fade.ZIndex = 2
	fade.Visible = false
	local fadeFall = Instance.new("UIGradient")
	fadeFall.Rotation = 90
	fadeFall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.75, 0.15),
		NumberSequenceKeypoint.new(1, 0),
	})
	fadeFall.Parent = fade
	-- arrow: › on its side.
	local more = Instance.new("TextButton")
	more.Name = "MoreArrow"
	more.AutoButtonColor = false
	more.BackgroundTransparency = 1
	more.Text = ""
	more.Visible = false
	more.Parent = panel
	local moreMark = Make.text(more, "Mark", "›", Theme.type.title, Theme.color.gold)
	moreMark.AnchorPoint = Vector2.new(0.5, 0.5)
	moreMark.Position = UDim2.fromScale(0.5, 0.5)
	moreMark.Size = UDim2.fromOffset(m.moreH + 18, m.moreH + 18)
	moreMark.TextSize = m.moreH + 18
	moreMark.TextXAlignment = Enum.TextXAlignment.Center
	moreMark.Rotation = 90
	more.Activated:Connect(function()
		local max = math.max(grid.AbsoluteCanvasSize.Y - grid.AbsoluteSize.Y, 0)
		local to = math.clamp(grid.CanvasPosition.Y + grid.AbsoluteSize.Y, 0, max)
		Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, to) })
	end)
	-- bar: the track and its thumb.
	local track = Make.frame(panel, "MoreBar", Theme.color.line, 0.3)
	track.Visible = false
	-- Over the peek's fade, which crosses the panel: the bar stays whole.
	track.ZIndex = 3
	Make.corner(track, Theme.radius.pill)
	local thumb = Make.frame(track, "Thumb", Theme.color.gold, 0)
	thumb.ZIndex = 3
	Make.corner(thumb, Theme.radius.pill)
	local function paintMore()
		local win = grid.AbsoluteSize.Y
		local all = grid.AbsoluteCanvasSize.Y
		local at = grid.CanvasPosition.Y
		local scrolls = all - win > 4
		local below = all - win - at > 4
		fade.Visible = peeks and below
		more.Visible = cue == "arrow" and below
		track.Visible = bars and scrolls
		if scrolls and all > 0 then
			local share = math.clamp(win / all, 0.1, 1)
			thumb.Size = UDim2.fromScale(1, share)
			thumb.Position = UDim2.fromScale(0, math.clamp(at / (all - win), 0, 1) * (1 - share))
		end
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(paintMore)
	grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(paintMore)

	type Shown = { entry: Types.Entry, card: ItemCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	local cols = 2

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
				-- Dressed: raised as the store's tabs, the lip inside the row.
				height = subH - (if dressed then Theme.raisedLift else 0),
				raised = dressed,
				tone = if dressed then GarageColors.now().tile else nil,
				pick = if dressed then (GarageColors.now().pick or Fade.now()) else nil,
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
		local hasShop = #defs <= 1 and ctx.extra() == "shop"
		shop.root.Visible = hasShop
		local noted = #defs <= 1 and not hasShop and (ctx.note() or "") ~= ""
		note.Visible = noted
		note.Size = UDim2.fromOffset(innerW - 8, subH)

		-- With nothing on the head's row (MY CARS) the cards take it.
		local entries = ctx.entries()
		local first = entries[1]
		-- A banner's card (a plate, a sun strip) or a car's: one across.
		local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
		-- (A variant: a paint as its ball alone, three across.)
		local balls = variant == "balls" and first ~= nil and first.slot == "paint"
		cols = if wide then 1 elseif balls then 3 else 2
		-- More than the rows in sight: the cue takes its room.
		local rowSight = if wide and cardStyle == "compact" then 3 else sight
		local gridY = m.pad + (if #defs > 1 or hasShop or noted then subH + m.pad else 0)
		-- A PC's panel (PcPlan): as many across as it says, and as many
		-- rows in sight as keep the cards the phone's shape (PC_GARAGE.aspect).
		if place then
			cols = if wide then place.wideAcross elseif balls then 3 else place.across
			local cw0 = (innerW - m.cardGap * (cols - 1)) / cols
			local aspect = if wide then PC_GARAGE.aspect.wide else PC_GARAGE.aspect.item
			local room0 = footY - m.pad - gridY - lineH
			rowSight = math.max(2, math.floor((room0 + m.cardGap) / (cw0 * aspect + m.cardGap) - m.peek + 0.5))
		end
		local over = #entries > rowSight * cols
		local gridH = footY - m.pad - gridY - lineH - (if over and cue == "arrow" then m.moreH else 0)
		local gridW = innerW - (if over and bars then m.barW + m.barGap else 0)
		grid.Position = UDim2.fromOffset(m.pad - inset, gridY - inset)
		grid.Size = UDim2.fromOffset(gridW + 2 * inset, gridH + 2 * inset)
		local cardH = if over and peeks then math.floor((gridH - rowSight * m.cardGap) / (rowSight + m.peek)) else math.floor((gridH - (rowSight - 1) * m.cardGap) / rowSight)
		fade.Position = UDim2.fromOffset(1, gridY + gridH + inset - m.fadeH)
		fade.Size = UDim2.fromOffset(panelW - 2, m.fadeH)
		-- (A loose end tied here 2026-11-27, and in buildPins since
		-- 2026-12-06. The panel's fill falls toward its foot
		-- (Theme.glass.foot); the fade was the panel's flat colour and stood
		-- as a paler band over the foot. It takes the fill's tone at its own
		-- height.)
		local tone = 1 - (1 - Theme.glass.foot) * math.clamp((gridY + gridH + inset) / panelH, 0, 1)
		fade.BackgroundColor3 = Theme.color.panel:Lerp(Color3.new(0, 0, 0), 1 - tone)
		more.Position = UDim2.fromOffset(0, gridY + gridH)
		more.Size = UDim2.fromOffset(panelW, m.moreH + m.pad)
		track.Position = UDim2.fromOffset(panelW - m.pad - m.barW, gridY)
		track.Size = UDim2.fromOffset(m.barW, gridH)
		local cw = math.floor((gridW - m.cardGap * (cols - 1)) / cols)
		cells.CellSize = UDim2.fromOffset(cw, cardH)
		local enhanced = cardStyle ~= "classic"
		for i, e in entries do
			local isCar = e.shape == "car"
			local isPlate = e.slot == "plate"
			local card = ItemCard.new(grid, {
				width = cw,
				height = cardH,
				name = e.name,
				tier = tierOf(e),
				draw = e.draw,
				round = e.shape == "swatch",
				bare = balls,
				-- (buildPins shows them too since 2026-12-06; balls are bare.)
				picture = if pictured and not balls then e.picture else nil,
				wide = e.shape == "wide" or isCar,
				big = isCar,
				still = true,
				chip = if enhanced then e.chip else nil,
				plate = enhanced and isPlate,
				paintedCar = if enhanced and isCar then e.paintedCar else nil,
			})
			card.root.Name = "Item_" .. e.key
			-- (The polish, not buildPins': a paint's ball catches the light.)
			if polish == "gloss" and e.slot == "paint" then
				local ball = card.root:FindFirstChild("Tile")
				if ball and ball:IsA("Frame") then
					local shine = Make.image(ball, "Shine", Make.art.spot, Color3.new(1, 1, 1), POLISH.shine)
					shine.AnchorPoint = Vector2.new(0.5, 0.5)
					shine.Position = UDim2.fromScale(POLISH.shineAt.X, POLISH.shineAt.Y)
					shine.Size = UDim2.fromScale(POLISH.shineSize, POLISH.shineSize)
					shine.ZIndex = 2
				end
			end
			card.root.LayoutOrder = i
			local item: Shown = { entry = e, card = card }
			table.insert(shown, item)
			byKey[e.key] = item
			ctx.tap(card.root, grid, function()
				ctx.act.entry(e)
			end, card.press)
		end
		paintMore()
	end

	local function refresh()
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
		-- What is showing: its name, and its price while it is to be bought.
		local priced = a == "buy" and f.price > 0
		footName.Text = string.upper(f.name)
		priceRow.Visible = priced
		if stacked then
			-- One line over the action: the name, and the price at its far end.
			footName.Position = UDim2.fromOffset(m.pad + 2, footY - lineH)
			priceRow.Position = UDim2.fromOffset(panelW - m.pad - 2, footY - lineH)
		else
			footName.Position = UDim2.fromOffset(m.pad + 2, footY + (if priced then math.floor(m.footH / 2) - 17 else math.floor((m.footH - 16) / 2)))
			priceRow.Position = UDim2.fromOffset(m.pad + 2, footY + math.floor(m.footH / 2) + 1)
		end
		price.Text = Make.money(f.price)
	end

	local function reveal(item: Shown)
		local c = item.card.root
		local at = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local win = grid.AbsoluteSize.Y
		local pos = grid.CanvasPosition.Y
		if at < pos then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - inset * s, 0)) })
		elseif at + h > pos + win then
			Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + inset * s) })
		end
	end

	return {
		panel = panel,
		x = panelX,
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
	}
end

-- The tiles frame's left side (RAIL_LOOKS), and what the frame needs of it.
-- `swaps`: LAYOUT is among its tiles. `bottomH`: height reserved along the
-- bottom of the stage when the menu sits as a horizontal bottom strip.
-- `bottomEndX`: right edge of that bottom strip (so REV sits cleanly past it).
type TilesRail = {
	root: Frame,
	width: number,
	swaps: boolean,
	bottomH: number?,
	bottomEndX: number?,
	-- A PC plan's: the room kept over the items' panel; a bottom menu's
	-- (`revMid`): REV in the middle of the car's room over it, BACK at the
	-- top left.
	panelTop: number?,
	revMid: boolean?,
	refresh: () -> (),
}

-- "grid": two thumbs' tiles exactly, measures and all (THUMBS; the owner,
-- 2026-11-27, of the wide MY CARS as built, with a picture of two thumbs'
-- grid: "ok then left this looks better ... add it"): every category a tile,
-- two across, MY CARS the first of them, LAYOUT in the spare cell, no
-- hairlines. The code is buildThumbs' own: a change to one is owed to the
-- other. `polish` (POLISHES) is laid over it afterwards.
local function tilesGrid(root: Frame, ctx: Types.Ctx, bodyY: number, sideRoom: number, polish: string): TilesRail
	local m = THUMBS
	type Tile = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, glass: UIGradient }
	local tiles: { Tile } = {}
	local n = #ctx.tabs
	local rows = math.max(math.ceil((n + 1) / 2), 1)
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

	-- The polish: every tile's outline, LAYOUT's too; an idle tile's glass
	-- and its icon's colour.
	if polish ~= "plain" then
		for _, c in grid:GetChildren() do
			if c:IsA("TextButton") then
				rimOf(c)
			end
		end
	end
	local idleAlpha = if polish == "glass" then POLISH.tileGlass else Theme.alpha.block
	local idleIcon = if polish == "gold" then Theme.color.gold else Theme.color.text

	return {
		root = grid,
		width = gridW,
		swaps = true,
		refresh = function()
			local tab = ctx.tab()
			for _, t in tiles do
				local on = t.id == tab
				t.button.BackgroundColor3 = if on then Theme.color.text else Theme.color.block
				t.button.BackgroundTransparency = if on then 0 else idleAlpha
				t.glass.Enabled = not on
				t.icon.ImageColor3 = if on then Theme.color.ink else idleIcon
				t.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
			end
		end,
	}
end

-- "wide": the left of concept garage11 A, the frame's first (2026-11-27,
-- replaced the same day; kept behind GarageRail): MY CARS as one wide tile
-- over the parts, each with a sand-gold hairline.
local function tilesWide(root: Frame, ctx: Types.Ctx, bodyY: number, sideRoom: number): TilesRail
	local m = TILES
	-- `idle`: its icon's and word's colour while it is not the picked one.
	type Tile = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, glass: UIGradient, idle: Color3 }
	local tiles: { Tile } = {}
	local mine: Types.TabDef? = nil
	local parts: { Types.TabDef } = {}
	for _, t in ctx.tabs do
		if t.id == "cars" and mine == nil then
			mine = t
		else
			table.insert(parts, t)
		end
	end
	local gridW = 2 * m.tileW + m.tileGap
	local wideRoom = if mine then m.wideH + m.tileGap else 0
	local rows = math.max(math.ceil(#parts / 2), 1)
	local tileH = math.min(m.tileH, math.floor((sideRoom - wideRoom - (rows - 1) * m.tileGap) / rows))
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, bodyY)
	rail.Size = UDim2.fromOffset(gridW, wideRoom + rows * tileH + (rows - 1) * m.tileGap)
	local function block(name: string, x: number, y: number, w: number, h: number): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.Position = UDim2.fromOffset(x, y)
		b.Size = UDim2.fromOffset(w, h)
		Make.corner(b, m.corner)
		Make.stroke(b, Theme.color.gold, Theme.stroke.hair, m.edge)
		Make.solid(b)
		b.Parent = rail
		return b
	end
	local function iconOf(parent: GuiObject, t: Types.TabDef, size: number): ImageLabel
		local icon = Make.image(parent, "Icon", Make.art.garageIcons)
		-- The cell cut to its drawing (the sheet keeps a margin round each).
		local sheet, crop = Make.art.garageIconCell, Make.art.garageIconCrop
		icon.ImageRectSize = Vector2.new(sheet - 2 * crop, sheet - 2 * crop)
		icon.ImageRectOffset = Vector2.new(t.icon * sheet + crop, crop)
		icon.Size = UDim2.fromOffset(size, size)
		return icon
	end
	local function listen(b: TextButton, id: string)
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(id)
			end
		end)
	end
	if mine then
		-- Its icon beside its words, in the sand gold of the things that are
		-- not the car's parts.
		local b = block("Tab_" .. mine.id, 0, 0, gridW, m.wideH)
		local row = Make.frame(b, "Row")
		row.AnchorPoint = Vector2.new(0.5, 0.5)
		row.Position = UDim2.fromScale(0.5, 0.5)
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, m.wideH)
		Make.list(row, false, m.wideGap)
		local icon = iconOf(row, mine, m.wideIcon)
		icon.LayoutOrder = 1
		local label = Make.text(row, "Label", Loc.t("garage.tab." .. mine.id, nil, mine.label), Theme.type.title)
		label.LayoutOrder = 2
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromOffset(0, m.wideH)
		label.TextSize = m.wideWord
		label.TextTruncate = Enum.TextTruncate.None
		table.insert(tiles, { id = mine.id, button = b, icon = icon, label = label, glass = Make.glass(b), idle = Theme.color.gold })
		listen(b, mine.id)
	end
	local iconS = math.min(m.iconSize, tileH - m.wordH - m.iconGap - 12)
	local iconY = math.floor((tileH - iconS - m.iconGap - m.wordH) / 2)
	for i, t in parts do
		local x = ((i - 1) % 2) * (m.tileW + m.tileGap)
		local y = wideRoom + ((i - 1) // 2) * (tileH + m.tileGap)
		local b = block("Tab_" .. t.id, x, y, m.tileW, tileH)
		local icon = iconOf(b, t, iconS)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromOffset(math.floor(m.tileW / 2), iconY)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
		label.Position = UDim2.fromOffset(3, iconY + iconS + m.iconGap)
		label.Size = UDim2.fromOffset(m.tileW - 6, m.wordH)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = m.wordSize
		cap.MinTextSize = 8
		cap.Parent = label
		table.insert(tiles, { id = t.id, button = b, icon = icon, label = label, glass = Make.glass(b), idle = Theme.color.text })
		listen(b, t.id)
	end

	return {
		root = rail,
		width = gridW,
		swaps = false,
		refresh = function()
			local tab = ctx.tab()
			for _, t in tiles do
				local on = t.id == tab
				t.button.BackgroundColor3 = if on then Theme.color.text else Theme.color.block
				t.button.BackgroundTransparency = if on then 0 else Theme.alpha.block
				t.glass.Enabled = not on
				t.icon.ImageColor3 = if on then Theme.color.ink else t.idle
				t.label.TextColor3 = if on then Theme.color.ink else t.idle
			end
		end,
	}
end

-- Helper: cut a garage icon cell cleanly to its drawing.
local function garageIcon(parent: GuiObject, iconIdx: number, size: number): ImageLabel
	local icon = Make.image(parent, "Icon", Make.art.garageIcons)
	local sheet, crop = Make.art.garageIconCell, Make.art.garageIconCrop
	icon.ImageRectSize = Vector2.new(sheet - 2 * crop, sheet - 2 * crop)
	icon.ImageRectOffset = Vector2.new(iconIdx * sheet + crop, crop)
	icon.Size = UDim2.fromOffset(size, size)
	return icon
end

-- Helper: warm dusk-amber wash used on MY CARS (echoes the settled STORE tile).
local function warmWash(o: GuiObject): UIGradient
	local g = Instance.new("UIGradient")
	g.Name = "WarmWash"
	g.Color = ColorSequence.new(Color3.fromRGB(66, 39, 39), Color3.fromRGB(28, 18, 30))
	g.Rotation = 45
	g.Parent = o
	return g
end

-- Split MY CARS out from the 6 customization categories.
local function splitTabs(tabs: { Types.TabDef }): (Types.TabDef?, { Types.TabDef })
	local mine: Types.TabDef? = nil
	local parts: { Types.TabDef } = {}
	for _, t in tabs do
		if t.id == "cars" and mine == nil then
			mine = t
		else
			table.insert(parts, t)
		end
	end
	return mine, parts
end

-- "rail": slim borderless single-column vertical rail (112 px wide) — 6 compact
-- icon+label rows stacked cleanly, with MY CARS tucked at the bottom in the
-- warm dusk-amber tint (zero empty 8th hole, frees ~32 px for the car).
local function tilesSlim(root: Frame, ctx: Types.Ctx, bodyY: number, sideRoom: number): TilesRail
	local m = TILES
	local mine, parts = splitTabs(ctx.tabs)
	local railW = 114
	local gap = 5
	local mineGap = 10
	local totalItems = #parts + (if mine then 1 else 0)
	local rowH = math.min(44, math.floor((sideRoom - (totalItems - 1) * gap - (if mine then mineGap else 0)) / math.max(totalItems, 1)))
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, bodyY)
	rail.Size = UDim2.fromOffset(railW, sideRoom)
	type Entry = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, wash: UIGradient?, warm: boolean }
	local items: { Entry } = {}

	local function makeRow(t: Types.TabDef, y: number, warm: boolean)
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = if warm then Color3.new(1, 1, 1) else Theme.color.block
		b.BackgroundTransparency = if warm then 0.14 else 0.24
		b.Position = UDim2.fromOffset(0, y)
		b.Size = UDim2.fromOffset(railW, rowH)
		Make.corner(b, 9)
		Make.solid(b)
		local w = if warm then warmWash(b) else Make.glass(b)
		local iconS = math.min(20, rowH - 16)
		local icon = garageIcon(b, t.icon, iconS)
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 11, 0.5, 0)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
		label.Position = UDim2.fromOffset(11 + iconS + 8, 0)
		label.Size = UDim2.new(1, -(11 + iconS + 14), 1, 0)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextSize = 12
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 12
		cap.MinTextSize = 8
		cap.Parent = label
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
		b.Parent = rail
		table.insert(items, { id = t.id, button = b, icon = icon, label = label, wash = w, warm = warm })
	end

	for i, t in parts do
		makeRow(t, (i - 1) * (rowH + gap), false)
	end
	if mine then
		makeRow(mine, sideRoom - rowH, true)
	end

	return {
		root = rail,
		width = railW,
		swaps = false,
		refresh = function()
			local tab = ctx.tab()
			for _, it in items do
				local on = it.id == tab
				if on then
					it.button.BackgroundColor3 = Theme.color.text
					it.button.BackgroundTransparency = 0
					if it.wash then
						it.wash.Enabled = false
					end
					it.icon.ImageColor3 = Theme.color.ink
					it.label.TextColor3 = Theme.color.ink
				else
					it.button.BackgroundColor3 = if it.warm then Color3.new(1, 1, 1) else Theme.color.block
					it.button.BackgroundTransparency = if it.warm then 0.14 else 0.24
					if it.wash then
						it.wash.Enabled = true
					end
					it.icon.ImageColor3 = if it.warm then Color3.fromRGB(255, 234, 206) else Theme.color.text
					it.label.TextColor3 = if it.warm then Color3.fromRGB(255, 214, 168) else Theme.color.text
				end
			end
		end,
	}
end

-- "dock": ultra-slim 46 px icon-only vertical dock along the far left — ONLY
-- the active category expands smoothly rightward into a warm cream pill with
-- its icon + label, freeing ~96 px of extra open room around the car!
local function tilesDock(root: Frame, ctx: Types.Ctx, bodyY: number, sideRoom: number): TilesRail
	local m = TILES
	local mine, parts = splitTabs(ctx.tabs)
	local dockW = 46
	local activeW = 122
	local gap = 5
	local totalItems = #parts + (if mine then 1 else 0)
	local rowH = math.min(44, math.floor((sideRoom - (totalItems - 1) * gap - 8) / math.max(totalItems, 1)))
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, bodyY)
	rail.Size = UDim2.fromOffset(dockW, sideRoom)
	rail.ZIndex = 3
	type Entry = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, wash: UIGradient?, warm: boolean }
	local items: { Entry } = {}

	local function makeCell(t: Types.TabDef, y: number, warm: boolean)
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.ClipsDescendants = true
		b.BackgroundColor3 = if warm then Color3.new(1, 1, 1) else Theme.color.block
		b.BackgroundTransparency = if warm then 0.14 else 0.24
		b.Position = UDim2.fromOffset(0, y)
		b.Size = UDim2.fromOffset(dockW, rowH)
		Make.corner(b, 10)
		Make.solid(b)
		local w = if warm then warmWash(b) else Make.glass(b)
		local iconS = math.min(22, rowH - 14)
		local icon = garageIcon(b, t.icon, iconS)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.new(0, math.floor(dockW / 2), 0.5, 0)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
		label.Position = UDim2.fromOffset(dockW - 2, 0)
		label.Size = UDim2.fromOffset(activeW - dockW - 6, rowH)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextSize = 12
		label.TextScaled = true
		label.Visible = false
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 12
		cap.MinTextSize = 8
		cap.Parent = label
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
		b.Parent = rail
		table.insert(items, { id = t.id, button = b, icon = icon, label = label, wash = w, warm = warm })
	end

	for i, t in parts do
		makeCell(t, (i - 1) * (rowH + gap), false)
	end
	if mine then
		makeCell(mine, sideRoom - rowH, true)
	end

	return {
		root = rail,
		width = dockW,
		swaps = false,
		refresh = function()
			local tab = ctx.tab()
			for _, it in items do
				local on = it.id == tab
				it.label.Visible = on
				it.button.ZIndex = if on then 4 else 2
				Motion.play(it.button, Theme.motion.panel, { Size = UDim2.fromOffset(if on then activeW else dockW, rowH) })
				if on then
					it.button.BackgroundColor3 = Theme.color.text
					it.button.BackgroundTransparency = 0
					if it.wash then
						it.wash.Enabled = false
					end
					it.icon.ImageColor3 = Theme.color.ink
					it.label.TextColor3 = Theme.color.ink
				else
					it.button.BackgroundColor3 = if it.warm then Color3.new(1, 1, 1) else Theme.color.block
					it.button.BackgroundTransparency = if it.warm then 0.14 else 0.24
					if it.wash then
						it.wash.Enabled = true
					end
					it.icon.ImageColor3 = if it.warm then Color3.fromRGB(255, 234, 206) else Theme.color.text
					it.label.TextColor3 = Theme.color.text
				end
			end
		end,
	}
end

-- "bottom": bottom strip hero — removes the left column completely so the
-- entire left & center of the Majlis Garage breathe open! All 6 categories sit
-- in one sleek borderless horizontal bar along the bottom-left, with MY CARS
-- cleanly tucked beside them (or at the bar's left end in warm dusk-amber).
local function tilesBottom(root: Frame, ctx: Types.Ctx, room: Vector2, panelX: number): TilesRail
	local m = TILES
	local mine, parts = splitTabs(ctx.tabs)
	local ordered: { { def: Types.TabDef, warm: boolean } } = {}
	if mine then
		table.insert(ordered, { def = mine, warm = true })
	end
	for _, t in parts do
		table.insert(ordered, { def = t, warm = false })
	end
	local count = math.max(#ordered, 1)
	-- Leave ~104 px between the bottom strip and the right panel for REV!
	local revRoom = 104
	local maxW = math.max(panelX - m.margin - m.gap - revRoom, 240)
	local gap = 4
	local tileW = math.min(68, math.floor((maxW - (count - 1) * gap) / count))
	local tileH = 48
	local stripW = count * tileW + (count - 1) * gap
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, room.Y - m.foot - tileH)
	rail.Size = UDim2.fromOffset(stripW, tileH)
	type Entry = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, wash: UIGradient?, warm: boolean }
	local items: { Entry } = {}
	local iconS = 20
	for i, o in ordered do
		local t = o.def
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = if o.warm then Color3.new(1, 1, 1) else Theme.color.block
		b.BackgroundTransparency = if o.warm then 0.14 else 0.22
		b.Position = UDim2.fromOffset((i - 1) * (tileW + gap), 0)
		b.Size = UDim2.fromOffset(tileW, tileH)
		Make.corner(b, 9)
		Make.solid(b)
		local w = if o.warm then warmWash(b) else Make.glass(b)
		local icon = garageIcon(b, t.icon, iconS)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromOffset(math.floor(tileW / 2), 6)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.small)
		label.Position = UDim2.fromOffset(2, 29)
		label.Size = UDim2.fromOffset(tileW - 4, 14)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 10
		cap.MinTextSize = 7
		cap.Parent = label
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
		b.Parent = rail
		table.insert(items, { id = t.id, button = b, icon = icon, label = label, wash = w, warm = o.warm })
	end

	return {
		root = rail,
		width = 0,
		swaps = false,
		bottomH = tileH,
		bottomEndX = m.margin + stripW,
		refresh = function()
			local tab = ctx.tab()
			for _, it in items do
				local on = it.id == tab
				if on then
					it.button.BackgroundColor3 = Theme.color.text
					it.button.BackgroundTransparency = 0
					if it.wash then
						it.wash.Enabled = false
					end
					it.icon.ImageColor3 = Theme.color.ink
					it.label.TextColor3 = Theme.color.ink
				else
					it.button.BackgroundColor3 = if it.warm then Color3.new(1, 1, 1) else Theme.color.block
					it.button.BackgroundTransparency = if it.warm then 0.14 else 0.22
					if it.wash then
						it.wash.Enabled = true
					end
					it.icon.ImageColor3 = if it.warm then Color3.fromRGB(255, 234, 206) else Theme.color.text
					it.label.TextColor3 = if it.warm then Color3.fromRGB(255, 214, 168) else Theme.color.text
				end
			end
		end,
	}
end

-- "clean2x": refined borderless 2-column grid — the 6 customization parts sit
-- cleanly in a 2x3 borderless smoked-glass grid at the top-left, and MY CARS
-- sits along the bottom-left edge lined up flush with REV (zero empty 8th slot).
-- Paints a dressed block (a face over a lip, its gradient on the face) in
-- `r`'s colours.
local function paintRaised(face: GuiObject, lip: GuiObject, fade: UIGradient, r: Theme.Raised)
	face.BackgroundColor3 = Color3.new(1, 1, 1)
	fade.Color = ColorSequence.new(r.top, r.foot)
	fade.Rotation = r.turn
	lip.BackgroundColor3 = r.lip
end

local function tilesClean2x(root: Frame, ctx: Types.Ctx, bodyY: number, sideRoom: number, dress: string, tileMax: number?): TilesRail
	local m = TILES
	-- Dressed as the store (GarageDress): the tiles raised, BACK where MY
	-- CARS was (MY CARS goes to the head, buildTiles).
	local dressed = dress ~= "old"
	local lift = if dressed then Theme.raisedLift else 0
	local mine, parts = splitTabs(ctx.tabs)
	local tileW = 66
	local gap = 5
	local gridW = 2 * tileW + gap
	local wideH = 44
	local mineGap = 12
	local partsRoom = sideRoom - (if mine then wideH + mineGap else 0)
	local rows = math.max(math.ceil(#parts / 2), 1)
	local tileH = math.min(tileMax or 82, math.floor((partsRoom - (rows - 1) * gap) / rows))
	local gridH = rows * tileH + (rows - 1) * gap
	-- Nudge the 2x3 parts grid down slightly so it sits comfortably below the
	-- top bar and closer to the bottom MY CARS + REV row (which stays anchored).
	local gridY = math.min(24, math.floor(math.max(0, partsRoom - gridH) * 0.58))
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, bodyY)
	rail.Size = UDim2.fromOffset(gridW, sideRoom)
	type Entry = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, wash: UIGradient?, warm: boolean, face: Frame?, lip: Frame?, fade: UIGradient? }
	local items: { Entry } = {}

	local iconS = math.min(28, tileH - 30)
	local iconY = math.floor((tileH - iconS - 18) / 2)
	for i, t in parts do
		local x = ((i - 1) % 2) * (tileW + gap)
		local y = gridY + ((i - 1) // 2) * (tileH + gap)
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. t.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = 0.24
		b.Position = UDim2.fromOffset(x, y)
		b.Size = UDim2.fromOffset(tileW, tileH - lift)
		local w: UIGradient? = nil
		local face: Frame?, lip: Frame?, fade: UIGradient? = nil, nil, nil
		if dressed then
			-- A raised block over its lip, solid as the store's tabs are.
			b.BackgroundTransparency = 1
			face, lip = Make.raiseBox(b, Theme.color.block, Theme.color.lip, 10)
			local g = Instance.new("UIGradient")
			g.Parent = face
			fade = g
		else
			Make.corner(b, 10)
			Make.solid(b)
			w = Make.glass(b)
		end
		local iconTop = iconY - math.floor(lift / 2)
		local icon = garageIcon(b, t.icon, iconS)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromOffset(math.floor(tileW / 2), iconTop)
		local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.small)
		label.Position = UDim2.fromOffset(3, iconTop + iconS + 5)
		label.Size = UDim2.fromOffset(tileW - 6, 14)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = 11
		cap.MinTextSize = 8
		cap.Parent = label
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(t.id)
			end
		end)
		b.Parent = rail
		table.insert(items, { id = t.id, button = b, icon = icon, label = label, wash = w, warm = false, face = face, lip = lip, fade = fade })
	end

	-- Dressed: BACK at the bottom left, where MY CARS stood, on REV's row
	-- (the owner, 2026-12-09: "have it so that the back/exit option is kind
	-- of where the current my cars option is").
	if dressed then
		local back = Button.new(rail, {
			text = "<font size=\"22\">‹</font>  " .. Loc.t("chrome.back"),
			kind = "block",
			straight = true,
			raised = true,
			tone = GarageColors.now().tile,
			width = gridW,
			height = wideH - lift,
			style = { font = Theme.type.button.font, size = 16 },
			onActivated = function()
				if not ctx.busy() then
					ctx.act.leave()
				end
			end,
		})
		back.root.Name = "Back"
		back.root.Position = UDim2.fromOffset(0, sideRoom - wideH + lift)
	end

	-- MY CARS anchored at the bottom-left, flush on the exact same row/height as REV.
	if mine and not dressed then
		local b = Instance.new("TextButton")
		b.Name = "Tab_" .. mine.id
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Color3.new(1, 1, 1)
		b.BackgroundTransparency = 0.14
		b.Position = UDim2.fromOffset(0, sideRoom - wideH)
		b.Size = UDim2.fromOffset(gridW, wideH)
		Make.corner(b, 10)
		Make.solid(b)
		local w = warmWash(b)
		local row = Make.frame(b, "Row")
		row.AnchorPoint = Vector2.new(0.5, 0.5)
		row.Position = UDim2.fromScale(0.5, 0.5)
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, wideH)
		Make.list(row, false, 7)
		local icon = garageIcon(row, mine.icon, 20)
		icon.LayoutOrder = 1
		local label = Make.text(row, "Label", Loc.t("garage.tab." .. mine.id, nil, mine.label), Theme.type.label)
		label.LayoutOrder = 2
		label.AutomaticSize = Enum.AutomaticSize.X
		label.Size = UDim2.fromOffset(0, wideH)
		label.TextSize = 13
		label.TextTruncate = Enum.TextTruncate.None
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(mine.id)
			end
		end)
		b.Parent = rail
		table.insert(items, { id = mine.id, button = b, icon = icon, label = label, wash = w, warm = true })
	end

	return {
		root = rail,
		width = gridW,
		swaps = false,
		refresh = function()
			local tab = ctx.tab()
			for _, it in items do
				local on = it.id == tab
				local face, lip, fade = it.face, it.lip, it.fade
				if face and lip and fade then
					-- Dressed, in the garage's colours (GarageColors):
					-- the picked tile in its own, or the store's button
					-- colour (Fade).
					local c = GarageColors.now()
					local r = if on then (c.pick or Fade.now()) else c.tile
					paintRaised(face, lip, fade, r)
					it.icon.ImageColor3 = if on then r.ink else (c.icon or r.ink)
					it.label.TextColor3 = r.ink
				elseif on then
					it.button.BackgroundColor3 = Theme.color.text
					it.button.BackgroundTransparency = 0
					if it.wash then
						it.wash.Enabled = false
					end
					it.icon.ImageColor3 = Theme.color.ink
					it.label.TextColor3 = Theme.color.ink
				else
					it.button.BackgroundColor3 = if it.warm then Color3.new(1, 1, 1) else Theme.color.block
					it.button.BackgroundTransparency = if it.warm then 0.14 else 0.24
					if it.wash then
						it.wash.Enabled = true
					end
					it.icon.ImageColor3 = if it.warm then Color3.fromRGB(255, 234, 206) else Theme.color.text
					it.label.TextColor3 = if it.warm then Color3.fromRGB(255, 214, 168) else Theme.color.text
				end
			end
		end,
	}
end

-- A part's raised block for the PC rails (tilesColumn, tilesDockRow), as
-- tilesClean2x's dressed tiles are: a face over a lip in GarageColors.
type RaisedTab = { id: string, button: TextButton, icon: ImageLabel, label: TextLabel, face: Frame, lip: Frame, fade: UIGradient }
local function raisedTab(parent: GuiObject, ctx: Types.Ctx, t: Types.TabDef, w: number, h: number): RaisedTab
	local b = Instance.new("TextButton")
	b.Name = "Tab_" .. t.id
	b.Text = ""
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.BackgroundTransparency = 1
	b.Size = UDim2.fromOffset(w, h - Theme.raisedLift)
	local face, lip = Make.raiseBox(b, Theme.color.block, Theme.color.lip, 10)
	local fade = Instance.new("UIGradient")
	fade.Parent = face
	local icon = garageIcon(b, t.icon, PC_GARAGE.rowIcon)
	local label = Make.text(b, "Label", Loc.t("garage.tab." .. t.id, nil, t.label), Theme.type.label)
	label.TextTruncate = Enum.TextTruncate.AtEnd
	b.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.tab(t.id)
		end
	end)
	b.Parent = parent
	return { id = t.id, button = b, icon = icon, label = label, face = face, lip = lip, fade = fade }
end

-- The picked one in the pick's colours, the rest in the tiles' (as
-- tilesClean2x's refresh paints them).
local function paintTabs(ctx: Types.Ctx, items: { RaisedTab })
	local tab = ctx.tab()
	local c = GarageColors.now()
	for _, it in items do
		local on = it.id == tab
		local r = if on then (c.pick or Fade.now()) else c.tile
		paintRaised(it.face, it.lip, it.fade, r)
		it.icon.ImageColor3 = if on then r.ink else (c.icon or r.ink)
		it.label.TextColor3 = r.ink
	end
end

-- BACK as the tiles' (tilesClean2x, dressed), `w` wide, its foot at `y`.
local function pcBack(parent: GuiObject, ctx: Types.Ctx, x: number, foot: number, w: number, h: number): Button.Button
	local back = Button.new(parent, {
		text = "<font size=\"22\">‹</font>  " .. Loc.t("chrome.back"),
		kind = "block",
		straight = true,
		raised = true,
		tone = GarageColors.now().tile,
		width = w,
		height = h - Theme.raisedLift,
		style = { font = Theme.type.button.font, size = 16 },
		onActivated = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	back.root.Name = "Back"
	back.root.Position = UDim2.fromOffset(x, foot - h + Theme.raisedLift)
	return back
end

-- SHOWCASE's and SHADE's left side: the parts as one column of raised rows,
-- an icon beside its word, from the top; BACK at the column's foot.
local function tilesColumn(root: Frame, ctx: Types.Ctx, bodyY: number, sideRoom: number): TilesRail
	local m, p = TILES, PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local w = p.columnW
	local n = math.max(#parts, 1)
	local rowH = math.clamp(math.floor((sideRoom - p.backH - p.backGap - (n - 1) * p.rowGap) / n), p.rowMin, p.rowMax)
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, bodyY)
	rail.Size = UDim2.fromOffset(w, sideRoom)
	local items: { RaisedTab } = {}
	local faceH = rowH - Theme.raisedLift
	local textX = 12 + p.rowIcon + 10
	for i, t in parts do
		local it = raisedTab(rail, ctx, t, w, rowH)
		it.button.Position = UDim2.fromOffset(0, (i - 1) * (rowH + p.rowGap))
		it.icon.AnchorPoint = Vector2.new(0, 0.5)
		it.icon.Position = UDim2.fromOffset(12, math.floor(faceH / 2))
		it.label.Position = UDim2.fromOffset(textX, 0)
		it.label.Size = UDim2.fromOffset(w - textX - 8, faceH)
		it.label.TextSize = p.rowWord
		it.label.TextXAlignment = Enum.TextXAlignment.Left
		table.insert(items, it)
	end
	pcBack(rail, ctx, 0, sideRoom, w, p.backH)
	return {
		root = rail,
		width = w,
		swaps = false,
		refresh = function()
			paintTabs(ctx, items)
		end,
	}
end

-- DOCK's foot: BACK, then the parts as tiles (an icon over its word) in one
-- row along the screen's foot from the left margin.
local function tilesDockRow(root: Frame, ctx: Types.Ctx, room: Vector2): TilesRail
	local m, p = TILES, PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local h = p.dockH
	local y = room.Y - m.foot - h
	local rail = Make.frame(root, "Rail")
	local w = p.dockBackW + #parts * (p.dockTileW + p.dockGap)
	rail.Position = UDim2.fromOffset(m.margin, y)
	rail.Size = UDim2.fromOffset(w, h)
	pcBack(rail, ctx, 0, h, p.dockBackW, h)
	local items: { RaisedTab } = {}
	local faceH = h - Theme.raisedLift
	for i, t in parts do
		local it = raisedTab(rail, ctx, t, p.dockTileW, h)
		it.button.Position = UDim2.fromOffset(p.dockBackW + p.dockGap + (i - 1) * (p.dockTileW + p.dockGap), 0)
		it.icon.AnchorPoint = Vector2.new(0.5, 0)
		it.icon.Size = UDim2.fromOffset(p.dockIcon, p.dockIcon)
		local top = math.floor((faceH - p.dockIcon - 4 - 14) / 2)
		it.icon.Position = UDim2.fromOffset(math.floor(p.dockTileW / 2), top)
		it.label.Position = UDim2.fromOffset(3, top + p.dockIcon + 4)
		it.label.Size = UDim2.fromOffset(p.dockTileW - 6, 14)
		it.label.TextSize = 12
		it.label.TextXAlignment = Enum.TextXAlignment.Center
		table.insert(items, it)
	end
	return {
		root = rail,
		width = 0,
		swaps = false,
		bottomH = h + m.gap,
		-- (The last tile's right edge: `w` counts BACK's gap and each tile's.)
		bottomEndX = m.margin + w,
		refresh = function()
			paintTabs(ctx, items)
		end,
	}
end

-- A raised part's tile grows a little under the mouse (as the pins' labels
-- do), the picked one too.
local function hoverOn(b: GuiObject)
	local grow = Make.scale(b)
	Hover.watch(b, function(over: boolean)
		Motion.play(grow, Theme.motion.pick, { Scale = if over then 1.04 else 1 })
	end)
end
local function hoverTabs(items: { RaisedTab })
	for _, it in items do
		hoverOn(it.button)
	end
end

-- A word that shrinks to fit its button, `size` at most (a narrow window
-- leaves the bottom menus' tiles narrower than SUN STRIPS at full size).
local function fitWord(label: TextLabel, size: number)
	label.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = size
	cap.MinTextSize = PC_GARAGE.wordMin
	cap.Parent = label
end

-- A tile's icon over its word, both in the middle of its face.
local function iconOverWord(it: RaisedTab, w: number, faceH: number, iconS: number, word: number)
	local gap = 5
	local top = math.floor((faceH - iconS - gap - word) / 2)
	it.icon.AnchorPoint = Vector2.new(0.5, 0)
	it.icon.Size = UDim2.fromOffset(iconS, iconS)
	it.icon.Position = UDim2.fromOffset(math.floor(w / 2), top)
	it.label.Position = UDim2.fromOffset(4, top + iconS + gap)
	it.label.Size = UDim2.fromOffset(w - 8, word + 2)
	it.label.TextXAlignment = Enum.TextXAlignment.Center
	fitWord(it.label, word)
end

-- The bottom menus (PC_BOTTOMS) hold the parts alone, from the left margin
-- to the items' panel (`endX`), which keeps its whole height as SHOWCASE's
-- does; BACK stands under Roblox's button as MY CARS' and the dealership's
-- (`pcCornerBack`) and REV on the floor under the car (the owner,
-- 2026-12-17: "right menu should span whole height like in layout 2/5, rev
-- and back button should not be a part of that bottom menu").
local function bottomRail(root: Frame, room: Vector2, endX: number, h: number): Frame
	local m = TILES
	local rail = Make.frame(root, "Rail")
	rail.Position = UDim2.fromOffset(m.margin, room.Y - m.foot - h)
	rail.Size = UDim2.fromOffset(endX - m.margin, h)
	return rail
end
local function bottomOf(rail: Frame, h: number, refresh: () -> ()): TilesRail
	return {
		root = rail,
		width = 0,
		swaps = false,
		bottomH = h + TILES.gap,
		revMid = true,
		refresh = refresh,
	}
end

-- FOOT BAR: the parts as big tiles (an icon over its word) sharing one bar.
local function tilesFootBar(root: Frame, ctx: Types.Ctx, room: Vector2, endX: number): TilesRail
	local p = PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local h = p.footH
	local rail = bottomRail(root, room, endX, h)
	local w = rail.Size.X.Offset
	local n = math.max(#parts, 1)
	local tileW = math.floor((w - (n - 1) * p.footGap) / n)
	local faceH = h - Theme.raisedLift
	local items: { RaisedTab } = {}
	for i, t in parts do
		local x = (i - 1) * (tileW + p.footGap)
		-- (The last takes the pixels the division left, so the bar ends a
		-- gap from the panel.)
		local tw = if i == n then w - x else tileW
		local it = raisedTab(rail, ctx, t, tw, h)
		it.button.Position = UDim2.fromOffset(x, 0)
		iconOverWord(it, tw, faceH, p.footIcon, p.footWord)
		table.insert(items, it)
	end
	hoverTabs(items)
	return bottomOf(rail, h, function()
		paintTabs(ctx, items)
	end)
end

-- FOOT GRID: the parts as two rows of three wide buttons (an icon, then its
-- word at the left).
local function tilesFootGrid(root: Frame, ctx: Types.Ctx, room: Vector2, endX: number): TilesRail
	local p = PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local gap = p.footGap
	local rowH = p.gridH
	local h = 2 * rowH + gap
	local rail = bottomRail(root, room, endX, h)
	local w = rail.Size.X.Offset
	local cols = 3
	local colW = math.floor((w - (cols - 1) * gap) / cols)
	local faceH = rowH - Theme.raisedLift
	local items: { RaisedTab } = {}
	for i, t in parts do
		local c = (i - 1) % cols
		local r = math.floor((i - 1) / cols)
		local x = c * (colW + gap)
		local tw = if c == cols - 1 then w - x else colW
		local it = raisedTab(rail, ctx, t, tw, rowH)
		it.button.Position = UDim2.fromOffset(x, r * (rowH + gap))
		it.icon.AnchorPoint = Vector2.new(0, 0.5)
		it.icon.Size = UDim2.fromOffset(p.gridIcon, p.gridIcon)
		it.icon.Position = UDim2.fromOffset(12, math.floor(faceH / 2))
		local textX = 12 + p.gridIcon + 9
		it.label.Position = UDim2.fromOffset(textX, 0)
		it.label.Size = UDim2.fromOffset(tw - textX - 8, faceH)
		it.label.TextXAlignment = Enum.TextXAlignment.Left
		fitWord(it.label, p.gridWord)
		table.insert(items, it)
	end
	hoverTabs(items)
	return bottomOf(rail, h, function()
		paintTabs(ctx, items)
	end)
end

-- DOCK RIGHT: DOCK's tiles (4: an icon over its word, 74 wide) from the
-- left margin, narrower where the room to the panel is short.
local function tilesDockParts(root: Frame, ctx: Types.Ctx, room: Vector2, endX: number): TilesRail
	local p = PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local h = p.dockH
	local rail = bottomRail(root, room, endX, h)
	local n = math.max(#parts, 1)
	local tileW = math.min(p.dockTileW, math.floor((rail.Size.X.Offset - (n - 1) * p.dockGap) / n))
	local faceH = h - Theme.raisedLift
	local items: { RaisedTab } = {}
	for i, t in parts do
		local it = raisedTab(rail, ctx, t, tileW, h)
		it.button.Position = UDim2.fromOffset((i - 1) * (tileW + p.dockGap), 0)
		iconOverWord(it, tileW, faceH, p.dockIcon, 12)
		table.insert(items, it)
	end
	hoverTabs(items)
	return bottomOf(rail, h, function()
		paintTabs(ctx, items)
	end)
end

-- TABS ON TOP: the parts as two rows of three tabs (an icon over its word)
-- over the items' panel, as wide as it; BACK alone at the bottom left with
-- REV beside it. The car has all the rest.
local function tilesPanelTabs(root: Frame, ctx: Types.Ctx, room: Vector2, bodyY: number, x: number, w: number): TilesRail
	local m, p = TILES, PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local gap = p.footGap
	local cols = 3
	local rows = math.max(math.ceil(#parts / cols), 1)
	local rowH = p.tabsH
	local h = rows * rowH + (rows - 1) * gap
	local rail = Make.frame(root, "Rail")
	rail.Size = UDim2.fromOffset(room.X, room.Y)
	local tabs = Make.frame(rail, "Tabs")
	tabs.Position = UDim2.fromOffset(x, bodyY)
	tabs.Size = UDim2.fromOffset(w, h)
	local colW = math.floor((w - (cols - 1) * gap) / cols)
	local faceH = rowH - Theme.raisedLift
	local items: { RaisedTab } = {}
	for i, t in parts do
		local c = (i - 1) % cols
		local r = math.floor((i - 1) / cols)
		local tx = c * (colW + gap)
		local tw = if c == cols - 1 then w - tx else colW
		local it = raisedTab(tabs, ctx, t, tw, rowH)
		it.button.Position = UDim2.fromOffset(tx, r * (rowH + gap))
		iconOverWord(it, tw, faceH, p.tabsIcon, p.tabsWord)
		table.insert(items, it)
	end
	hoverTabs(items)
	pcBack(rail, ctx, m.margin, room.Y - m.foot, p.dockBackW, p.dockH)
	return {
		root = rail,
		width = 0,
		swaps = false,
		bottomH = p.dockH + m.gap,
		bottomEndX = m.margin + p.dockBackW,
		panelTop = h + m.gap,
		refresh = function()
			paintTabs(ctx, items)
		end,
	}
end

-- A leaning raised block as the store's tabs and the head's MY CARS: its
-- word alone in the middle, the face and lip to repaint.
type LeanTab = { id: string, button: ImageButton, face: ImageLabel, lip: ImageLabel, fade: UIGradient, label: TextLabel }
local function leanTab(parent: GuiObject, id: string, word: string, w: number, h: number, size: number, onActivated: () -> ()): LeanTab
	local b = Instance.new("ImageButton")
	b.Name = "Tab_" .. id
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.ImageTransparency = 1
	b.Size = UDim2.fromOffset(w, h - Theme.raisedLift)
	Make.raise(b, h - Theme.raisedLift, Theme.color.block, Theme.color.lip)
	local face = b:FindFirstChild("Face") :: ImageLabel
	local lip = b:FindFirstChild("Lip") :: ImageLabel
	local fade = Instance.new("UIGradient")
	fade.Parent = face
	local label = Make.text(b, "Label", word, Theme.type.button)
	label.RichText = true
	label.Size = UDim2.fromScale(1, 1)
	label.TextSize = size
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.None
	b.Activated:Connect(onActivated)
	b.Parent = parent
	return { id = id, button = b, face = face, lip = lip, fade = fade, label = label }
end

local function paintLean(it: LeanTab, r: Theme.Raised)
	it.face.ImageColor3 = Color3.new(1, 1, 1)
	it.fade.Color = ColorSequence.new(r.top, r.foot)
	it.fade.Rotation = r.turn
	it.lip.ImageColor3 = r.lip
	it.label.TextColor3 = r.ink
end

-- SLANT BAR: FOOT BAR's bar as the store's tabs, leaning blocks with the
-- parts' words alone.
local function tilesSlantBar(root: Frame, ctx: Types.Ctx, room: Vector2, endX: number): TilesRail
	local p = PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local h = p.slantH
	local rail = bottomRail(root, room, endX, h)
	local w = rail.Size.X.Offset
	local n = math.max(#parts, 1)
	local bw = math.floor((w - (n - 1) * p.slantGap) / n)
	local lean = Make.lean(h - Theme.raisedLift)
	local items: { LeanTab } = {}
	for i, t in parts do
		local x = (i - 1) * (bw + p.slantGap)
		local id = t.id
		local tw = if i == n then w - x else bw
		local it = leanTab(rail, id, Loc.t("garage.tab." .. id, nil, t.label), tw, h, p.slantWord, function()
			if not ctx.busy() then
				Sound.play("tab")
				ctx.act.tab(id)
			end
		end)
		it.button.Position = UDim2.fromOffset(x, 0)
		-- (Inside the lean, so a long word stays on the face.)
		it.label.Position = UDim2.fromOffset(lean, 0)
		it.label.Size = UDim2.new(1, -2 * lean, 1, 0)
		fitWord(it.label, p.slantWord)
		hoverOn(it.button)
		table.insert(items, it)
	end
	return bottomOf(rail, h, function()
		local c = GarageColors.now()
		local tab = ctx.tab()
		for _, it in items do
			paintLean(it, if it.id == tab then (c.pick or Fade.now()) else c.tile)
		end
	end)
end

-- ICON DOCK: the parts as square tiles with their icons alone; the picked
-- one opens wide enough for its word.
local function tilesIconDock(root: Frame, ctx: Types.Ctx, room: Vector2, endX: number): TilesRail
	local p = PC_GARAGE
	local _, parts = splitTabs(ctx.tabs)
	local h = p.iconsH
	local rail = bottomRail(root, room, endX, h)
	local n = math.max(#parts, 1)
	-- A square as tall as the tile, smaller where the room is short.
	local sq = math.min(h - Theme.raisedLift, math.floor((rail.Size.X.Offset - p.iconsOpenW - (n - 1) * p.dockGap) / math.max(n - 1, 1)))
	local faceH = h - Theme.raisedLift
	Make.list(rail, false, p.dockGap).VerticalAlignment = Enum.VerticalAlignment.Top
	local items: { RaisedTab } = {}
	local textX = 14 + p.iconsIcon + 8
	for i, t in parts do
		local it = raisedTab(rail, ctx, t, sq, h)
		it.button.LayoutOrder = i
		it.icon.AnchorPoint = Vector2.new(0, 0.5)
		it.icon.Size = UDim2.fromOffset(p.iconsIcon, p.iconsIcon)
		it.label.Position = UDim2.fromOffset(textX, 0)
		it.label.Size = UDim2.fromOffset(p.iconsOpenW - textX - 10, faceH)
		it.label.TextXAlignment = Enum.TextXAlignment.Left
		fitWord(it.label, p.iconsWord)
		table.insert(items, it)
	end
	hoverTabs(items)
	return bottomOf(rail, h, function()
		paintTabs(ctx, items)
		local tab = ctx.tab()
		for _, it in items do
			local open = it.id == tab
			it.button.Size = UDim2.fromOffset(if open then p.iconsOpenW else sq, faceH)
			it.icon.Position = UDim2.fromOffset(if open then 14 else math.floor((sq - p.iconsIcon) / 2), math.floor(faceH / 2))
			it.label.Visible = open
		end
	end)
end

-- The LAYOUT chip on a PC (PC_GARAGE): which layout is up, a tap the next.
-- In the head's row after the car's name; nil where the context has none.
pcChip = function(head: GuiObject, ctx: Types.Ctx, rowH: number, order: number): Button.Button?
	local words = if ctx.layoutChip then ctx.layoutChip() else nil
	if not words then
		return nil
	end
	local p = PC_GARAGE
	local holder = Make.frame(head, "LayoutChip")
	holder.LayoutOrder = order
	holder.Size = UDim2.fromOffset(p.chipW + p.chipGap, rowH)
	local h = math.floor(rowH * 0.72)
	local chip = Button.new(holder, {
		text = words,
		kind = "block",
		straight = true,
		raised = true,
		tone = GarageColors.now().tile,
		width = p.chipW,
		height = h - Theme.raisedLift,
		style = { font = Theme.type.label.font, size = p.chipWord },
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.nextLayout()
			end
		end,
	})
	chip.root.Name = "Chip"
	chip.root.Position = UDim2.fromOffset(p.chipGap, math.floor((rowH - h) / 2) + Theme.raisedLift)
	return chip
end

-- The bottom-button layouts, walked by a chip of their own beside LAYOUT
-- (the owner, 2026-12-16: "make the bottom buttons more different maybe 1
-- varaiation like 4, also make a sepperate button for me to itterate
-- through just these"): keys of Garage.pc and the chip's word for each.
local PC_BOTTOMS = {
	{ key = "foot", name = "BAR" },
	{ key = "grid", name = "GRID" },
	{ key = "footdock", name = "DOCK" },
	{ key = "slant", name = "SLANT" },
	{ key = "icons", name = "ICONS" },
}
local function pcBottomChip(head: GuiObject, ctx: Types.Ctx, rowH: number, order: number)
	if not ctx.layoutChip then
		return
	end
	local player = Players.LocalPlayer
	local at: number? = nil
	for i, e in PC_BOTTOMS do
		if e.key == player:GetAttribute("PcGarage") then
			at = i
		end
	end
	if not at then
		return
	end
	local p = PC_GARAGE
	local holder = Make.frame(head, "BottomChip")
	holder.LayoutOrder = order
	holder.Size = UDim2.fromOffset(p.bottomChipW + p.chipGap, rowH)
	local h = math.floor(rowH * 0.72)
	local chip = Button.new(holder, {
		text = string.format("BOTTOM %d/%d · %s", at, #PC_BOTTOMS, PC_BOTTOMS[at].name),
		kind = "block",
		straight = true,
		raised = true,
		tone = GarageColors.now().tile,
		width = p.bottomChipW,
		height = h - Theme.raisedLift,
		style = { font = Theme.type.label.font, size = p.chipWord },
		sound = "tab",
		onActivated = function()
			if not ctx.busy() then
				player:SetAttribute("PcGarage", PC_BOTTOMS[at % #PC_BOTTOMS + 1].key)
			end
		end,
	})
	chip.root.Name = "Chip"
	chip.root.Position = UDim2.fromOffset(p.chipGap, math.floor((rowH - h) / 2) + Theme.raisedLift)
end

-- Locked-in defaults per owner picks (2026-12-07):
--   GarageRail   = "clean2x" (2x3 borderless parts nudged down + MY CARS bottom-left)
--   GarageChrome = "left_rev" (top-docked BACK + KAMRI [FWD], REV beside MY CARS)
--   GarageCards  = "polished" (cutout painted cars + full-scale GCC plates)
--   GarageRev    = "simple" (borderless smoked-dusk pill with original hold-to-rev
--                  behaviour; stylized ember/rim/tacho presets kept in Rev.luau
--                  for the future Turbo Pack — see BRANCH_STATUS.md)
local RAIL_ATTRIBUTE = "GarageRail"
local RAIL_ALL = { "clean2x", "rail", "dock", "bottom", "grid", "wide" }
local function railLook(): string
	local v = lookAttr(RAIL_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(RAIL_ALL, v) then v else "clean2x"
end

local CHROME_ATTRIBUTE = "GarageChrome"
local CHROME_LOOKS = { "left_rev", "docked", "right_rev", "classic" }
local function chromeLook(): string
	local v = lookAttr(CHROME_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(CHROME_LOOKS, v) then v else "left_rev"
end

local REV_ATTRIBUTE = "GarageRev"
local REV_ALL = { "simple", "ember_clean", "ember_accent", "ember_text", "rim_clean", "rim_text", "rim_bar", "ember", "ignition", "tacho", "slant_pro" }
local function revLook(): string
	local v = Players.LocalPlayer:GetAttribute(REV_ATTRIBUTE)
	return if typeof(v) == "string" and table.find(REV_ALL, v) then v else "simple"
end

-- The garage dressed as the store (the owner, 2026-12-09: "the same light
-- polish you did for the store do for the buttons in the customize shop ...
-- the back/exit option is kind of where the current my cars option is and
-- top where back is right now put a my cars option ... the car model ...
-- not in a bubble"): the tiles, the sub-tabs, MY CARS, BACK and REV raised
-- as the store's tabs and BACK, the action in the store's button colour
-- (Fade), BACK at the bottom left beside REV, MY CARS in the head with the
-- car's name bare beside it. Its places are the owner's pick of six the
-- same day ("for pure positioning of everything - use version 4"); its
-- colours are "orange pick", the owner's of eleven (UI/GarageColors). The LocalPlayer
-- attribute GarageDress = "old" brings the garage as it was until then.
-- Only the settled rail and head (clean2x, left_rev) are dressed.
-- Three of the five places it was picked from are back as PC layouts
-- (2026-12-16, the owner: "bring literally every variant"; f0f9825's
-- versions B, C and F, in today's colours): "floor" the car's name over the
-- floor under the car, "over" the name over the car, "revmid" REV under the
-- car's middle with BACK alone at the bottom left. (A, D and E share version
-- 4's places; D and E were colours.)
local DRESS_ATTRIBUTE = "GarageDress"
local DRESS_SPOTS = { "floor", "over", "revmid" }
local function dressLook(): string
	local v = lookAttr(DRESS_ATTRIBUTE)
	if v == "old" then
		return "old"
	end
	return if typeof(v) == "string" and table.find(DRESS_SPOTS, v) then v else "on"
end

local function buildTiles(gui: ScreenGui, ctx: Types.Ctx, plan: PcPlan?): Types.View
	local touch = ctx.touch
	local m = TILES
	local s, room = Theme.fit(touch, ctx.screen)
	-- The head and the cash: at the body's scale on a phone; on a PC (a
	-- plan) at the PC menus' own, the body larger (PC_GARAGE.roomH).
	local topS, topRoom = s, room
	if plan then
		s = math.clamp(ctx.screen.Y / PC_GARAGE.roomH, PC_GARAGE.scaleMin, PC_GARAGE.scaleMax)
		room = ctx.screen / s
	end

	local outer = Make.frame(gui, "Garage")
	local root = outer
	local topRoot = outer
	if plan then
		outer.Size = UDim2.fromOffset(ctx.screen.X, ctx.screen.Y)
		root = Make.frame(outer, "Body")
		topRoot = Make.frame(outer, "Top")
		topRoot.Size = UDim2.fromOffset(topRoom.X, topRoom.Y)
		Make.scale(topRoot).Scale = topS
	end
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- A plan that lays the tiles' pieces out its own way (SHOWCASE, SHADE,
	-- DOCK, PHONE); a "phone" plan draws the phone's own arrangement, the
	-- variation its looks name (`forced`), only sized up.
	local remap = plan ~= nil and plan.rail ~= "phone"
	local polish = polishLook()
	local railing = railLook()
	local chrome = if remap then "left_rev" else chromeLook()
	local revStyle = revLook()
	local dress = if remap then "on" elseif railing == "clean2x" and chrome == "left_rev" then dressLook() else "old"
	local dressed = dress ~= "old"
	-- The dressed name's place (DRESS_SPOTS): in the head beside MY CARS
	-- unless a spot says otherwise.
	local spot = if dress == "floor" or dress == "over" then dress else "head"

	-- The head: the title beside Roblox's buttons, the cash in the corner;
	-- with no top bar over this gui, a row of the frame's own.
	local rowH = Chrome.rowHeight(touch)
	local onRow = Chrome.rowMiddle(gui, topS)
	local rowLeft = TopBar.rowLeft()
	local middle = m.top + math.floor(rowH / 2)
	local bodyY = m.top
	if onRow then
		middle = onRow
	else
		-- (In the body's pixels: on a PC the row is drawn at topS.)
		bodyY = math.ceil((m.top + rowH + m.gap) * topS / s)
	end
	local titleX = if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / topS, 0) else 4

	-- Top head holder: BACK, plus the docked car badge in non-classic modes.
	local head = Make.frame(topRoot, "Head")
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.Position = UDim2.fromOffset(titleX, middle)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, rowH)
	Make.list(head, false, 4)

	-- Dressed: MY CARS where BACK was, a raised block as the store's BACK
	-- (BACK itself goes to the bottom left: tilesClean2x).
	local mine = splitTabs(ctx.tabs)
	local mineFace: ImageLabel? = nil
	local mineLip: ImageLabel? = nil
	local mineIcon: ImageLabel? = nil
	local mineWord: TextLabel? = nil
	local mineFade: UIGradient? = nil
	local title: GuiObject
	if dressed and mine then
		local blk = Instance.new("ImageButton")
		blk.Name = "MyCars"
		blk.AutoButtonColor = false
		blk.BackgroundTransparency = 1
		blk.ImageTransparency = 1
		blk.AutomaticSize = Enum.AutomaticSize.X
		blk.Size = UDim2.fromOffset(0, rowH)
		Make.solid(blk)
		Make.raise(blk, rowH, Theme.color.block, Theme.color.lip)
		mineFace = blk:FindFirstChild("Face") :: ImageLabel
		mineLip = blk:FindFirstChild("Lip") :: ImageLabel
		local g = Instance.new("UIGradient")
		g.Parent = mineFace
		mineFade = g
		local row = Make.frame(blk, "Row")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, rowH)
		local lean = Make.lean(rowH)
		Make.pad(row, 0, lean + 10, 0, lean + 8)
		Make.list(row, false, 7).VerticalAlignment = Enum.VerticalAlignment.Center
		local icon = garageIcon(row, mine.icon, math.floor(rowH * 0.5))
		icon.LayoutOrder = 1
		local word = Make.text(row, "Word", Loc.t("garage.tab." .. mine.id, nil, mine.label), Theme.type.hero)
		word.LayoutOrder = 2
		word.TextSize = math.floor(rowH * 0.46)
		word.AutomaticSize = Enum.AutomaticSize.X
		word.Size = UDim2.fromOffset(0, rowH)
		word.TextTruncate = Enum.TextTruncate.None
		mineIcon, mineWord = icon, word
		local id = mine.id
		blk.Activated:Connect(function()
			if not ctx.busy() then
				Sound.play("tab")
				ctx.act.tab(id)
			end
		end)
		blk.Parent = head
		title = blk
	else
		title = Chrome.title(head, {
			key = "garage.title",
			height = rowH,
			arabic = chrome == "classic",
			rtl = false,
			onBack = function()
				if not ctx.busy() then
					ctx.act.leave()
				end
			end,
		})
	end
	title.LayoutOrder = 1

	local cash = Chrome.cash(topRoot, touch, false, topRoom.X, middle)
	local sideRoom = room.Y - bodyY - m.foot

	----------------------------------------------------------------
	-- The right: the pins frame's panel, or the opened sheet (TILES_LOOKS).
	-- On a PC (a plan) where the plan puts it.
	----------------------------------------------------------------
	local look = tilesLook()
	local side: TilesSide
	local rail: TilesRail
	if plan and remap then
		local p = PC_GARAGE
		local w = plan.panelW or math.clamp(math.floor(room.X * PINS.panel), PINS.panelMin, PINS.panelMax)
		local rightX = room.X - PINS.right - w
		if plan.rail == "dock" then
			rail = tilesDockRow(root, ctx, room)
		elseif plan.rail == "column" then
			rail = tilesColumn(root, ctx, bodyY, sideRoom)
		elseif plan.rail == "foot" then
			rail = tilesFootBar(root, ctx, room, rightX - m.gap)
		elseif plan.rail == "block" then
			rail = tilesFootGrid(root, ctx, room, rightX - m.gap)
		elseif plan.rail == "dockparts" then
			rail = tilesDockParts(root, ctx, room, rightX - m.gap)
		elseif plan.rail == "tabs" then
			rail = tilesPanelTabs(root, ctx, room, bodyY, rightX, w)
		elseif plan.rail == "slant" then
			rail = tilesSlantBar(root, ctx, room, rightX - m.gap)
		elseif plan.rail == "icons" then
			rail = tilesIconDock(root, ctx, room, rightX - m.gap)
		else
			rail = tilesClean2x(root, ctx, bodyY, sideRoom, dress, p.tileMax)
		end
		if rail.revMid then
			-- A bottom menu's BACK: under Roblox's button, at the car's
			-- room's top left (bottomRail).
			pcBack(root, ctx, m.margin, bodyY + p.backH, p.dockBackW, p.backH)
		end
		local x = if plan.panel == "right" then rightX elseif rail.width > 0 then m.margin + rail.width + m.gap else m.margin
		local top = rail.panelTop or 0
		local h = sideRoom - top - (if plan.rail == "dock" then p.dockH + m.gap else 0)
		side = tilesCards(root, ctx, s, room, bodyY + top, h, polish, "cards", true, { x = x, w = w, across = plan.across, wideAcross = plan.wideAcross })
	else
		side = if look == "opened" then tilesOpened(root, ctx, s, room, bodyY, sideRoom) else tilesCards(root, ctx, s, room, bodyY, sideRoom, polish, look, dressed)
	end

	----------------------------------------------------------------
	-- The left (or bottom strip): five switchable menu variants (RAIL_LOOKS).
	----------------------------------------------------------------
	if remap then
		-- (Built above, before the panel that stands beside it.)
	elseif railing == "rail" then
		rail = tilesSlim(root, ctx, bodyY, sideRoom)
	elseif railing == "dock" then
		rail = tilesDock(root, ctx, bodyY, sideRoom)
	elseif railing == "bottom" then
		rail = tilesBottom(root, ctx, room, side.x)
	elseif railing == "clean2x" then
		rail = tilesClean2x(root, ctx, bodyY, sideRoom, dress)
	elseif railing == "wide" then
		rail = tilesWide(root, ctx, bodyY, sideRoom)
	else
		rail = tilesGrid(root, ctx, bodyY, sideRoom, polish)
	end

	----------------------------------------------------------------
	-- The middle: car name (top-docked or classic floating), REV, and the
	-- three live tester chips (LEFT, POS, CARDS).
	----------------------------------------------------------------
	local stageX = m.margin + (if rail.width > 0 then rail.width + m.gap else 0)
	local stageW = math.max(side.x - m.gap - stageX, 0)
	if plan and remap and plan.panel == "left" then
		-- The car has what is right of the panel.
		stageX = side.x + side.panel.Size.X.Offset + m.gap
		stageW = math.max(room.X - PINS.right - stageX, 0)
	end
	local stageMid = stageX + math.floor(stageW / 2)
	local stage = Make.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(stageX, bodyY)
	stage.Size = UDim2.fromOffset(stageW, math.max(room.Y - bodyY - (rail.bottomH or 0), 0))

	local car: Frame
	local carName: TextLabel
	local chip: Frame
	local chipText: TextLabel
	if dressed then
		-- The name bare, no block under it ("not in a bubble"): its word in
		-- the title's letters with a dark edge, the drive beside it in gold.
		-- (Or, DRESS_SPOTS, over the floor under the car or over the car, as
		-- f0f9825's B and C had it: 34 tall at 30 over the floor, the classic
		-- name's height and size over the car.)
		local h = if spot == "head" then rowH elseif spot == "floor" then 34 else m.nameH
		car = Make.frame(if spot == "head" then head else root, "Car")
		car.AutomaticSize = Enum.AutomaticSize.X
		car.Size = UDim2.fromOffset(0, h)
		Make.list(car, false, if spot == "head" then 8 else 10).VerticalAlignment = Enum.VerticalAlignment.Center
		if spot == "head" then
			car.LayoutOrder = 2
			Make.pad(car, 0, 0, 0, 8)
		elseif spot == "floor" then
			-- Over the floor under the car, above BACK and REV's row.
			car.AnchorPoint = Vector2.new(0.5, 1)
			car.Position = UDim2.fromOffset(stageMid, room.Y - m.foot - 44 - 8)
		else
			car.AnchorPoint = Vector2.new(0.5, 0)
			car.Position = UDim2.fromOffset(stageMid, bodyY)
		end
		carName = Make.text(car, "Name", "", Theme.type.hero)
		carName.LayoutOrder = 1
		carName.AutomaticSize = Enum.AutomaticSize.X
		carName.Size = UDim2.fromOffset(0, h)
		carName.TextSize = if spot == "head" then math.floor(rowH * 0.6) elseif spot == "floor" then 30 else m.nameSize
		carName.TextTruncate = Enum.TextTruncate.None
		local nameEdge = Make.stroke(carName, Theme.color.ground, 1.5, 0.35)
		nameEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		nameEdge.LineJoinMode = Enum.LineJoinMode.Round
		chip = Make.frame(car, "Drive")
		chip.LayoutOrder = 2
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.Size = UDim2.fromOffset(0, h)
		chipText = Make.text(chip, "Text", "", Theme.type.title, Theme.color.gold)
		chipText.TextSize = math.floor(carName.TextSize * 0.62)
		chipText.AutomaticSize = Enum.AutomaticSize.X
		chipText.Size = UDim2.fromScale(0, 1)
		chipText.TextTruncate = Enum.TextTruncate.None
		local driveEdge = Make.stroke(chipText, Theme.color.ground, 1, 0.35)
		driveEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	elseif chrome ~= "classic" then
		-- Top-docked slanted car badge right beside < BACK: never collides
		-- with the car's roof or rear plate on zoomed camera shots!
		local carBlock = Make.frame(head, "CarBlock")
		carBlock.LayoutOrder = 2
		carBlock.AutomaticSize = Enum.AutomaticSize.X
		carBlock.Size = UDim2.fromOffset(0, rowH)
		Make.solid(carBlock)
		local carBack = Make.slant(carBlock, "Back", rowH, Theme.color.block, Theme.alpha.block, true)
		carBack.Size = UDim2.fromScale(1, 1)
		local carRow = Make.frame(carBlock, "Row")
		carRow.AutomaticSize = Enum.AutomaticSize.X
		carRow.Size = UDim2.fromOffset(0, rowH)
		local carLean = Make.lean(rowH)
		Make.pad(carRow, 0, carLean + 6, 0, carLean + 6)
		Make.list(carRow, false, 8)
		carName = Make.text(carRow, "Name", "", Theme.type.title)
		carName.LayoutOrder = 1
		carName.AutomaticSize = Enum.AutomaticSize.X
		carName.Size = UDim2.fromOffset(0, rowH)
		carName.TextSize = math.floor(rowH * 0.56)
		carName.TextTruncate = Enum.TextTruncate.None
		chip = Make.frame(carRow, "Drive", Theme.color.panelHi, 0)
		chip.LayoutOrder = 2
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.Size = UDim2.fromOffset(0, math.floor(rowH * 0.46))
		Make.corner(chip, Theme.radius.sm)
		Make.pad(chip, 0, 8, 0, 8)
		chipText = Make.text(chip, "Text", "", Theme.type.small, Theme.color.gold)
		chipText.AutomaticSize = Enum.AutomaticSize.X
		chipText.Size = UDim2.fromScale(0, 1)
		chipText.TextTruncate = Enum.TextTruncate.None
		car = carBlock
	else
		car = Make.frame(root, "Car")
		car.AnchorPoint = Vector2.new(0.5, 0)
		car.Position = UDim2.fromOffset(stageMid, bodyY)
		car.AutomaticSize = Enum.AutomaticSize.X
		car.Size = UDim2.fromOffset(0, m.nameH)
		Make.list(car, false, m.nameGap)
		carName = Make.text(car, "Name", "", Theme.type.hero)
		carName.LayoutOrder = 1
		carName.AutomaticSize = Enum.AutomaticSize.X
		carName.Size = UDim2.fromOffset(0, m.nameH)
		carName.TextSize = m.nameSize
		carName.TextTruncate = Enum.TextTruncate.None
		local nameEdge = Make.stroke(carName, Theme.color.ground, 1.5, 0.35)
		nameEdge.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		nameEdge.LineJoinMode = Enum.LineJoinMode.Round
		chip = Make.frame(car, "Drive", Theme.color.panelHi, 0)
		chip.LayoutOrder = 2
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.Size = UDim2.fromOffset(0, 22)
		Make.corner(chip, Theme.radius.sm)
		Make.pad(chip, 0, 9, 0, 9)
		chipText = Make.text(chip, "Text", "", Theme.type.label)
		chipText.AutomaticSize = Enum.AutomaticSize.X
		chipText.Size = UDim2.fromScale(0, 1)
		chipText.TextTruncate = Enum.TextTruncate.None
	end
	-- A PC's LAYOUT chip at the head's end, after MY CARS and the name or
	-- after BACK and its car badge (PC_GARAGE); nil on a phone.
	pcChip(head, ctx, rowH, 3)
	pcBottomChip(head, ctx, rowH, 4)

	-- REV slot: positioned & styled per GarageChrome (and avoids bottom strip).
	local revSlot = Make.frame(root, "RevSlot")
	local revW, revH = m.revW, m.revH
	local revX = stageMid - math.floor(revW / 2)
	local revY = room.Y - m.foot - revH
	if chrome == "classic" then
		revX = stageMid - math.floor(math.min(m.pairW, stageW) / 2)
		if rail.bottomEndX then
			revX = math.min(rail.bottomEndX + 8, side.x - m.gap - revW)
		end
	elseif chrome == "right_rev" then
		revW, revH = 92, 42
		revX = side.x - m.gap - revW
		revY = room.Y - m.foot - revH
		revSlot:SetAttribute("RevStyle", "pill")
	elseif chrome == "left_rev" then
		local compact = revStyle == "simple" or revStyle == "ember_text" or revStyle == "rim_text" or revStyle == "rim_bar"
		revW, revH = if revStyle == "simple" then 88 elseif compact then 96 elseif revStyle == "tacho" then 114 else 108, 44
		revX = if rail.bottomEndX then math.min(rail.bottomEndX + 8, side.x - m.gap - revW) else stageX
		revY = room.Y - m.foot - revH
		revSlot:SetAttribute("RevStyle", revStyle)
	else
		-- "docked": centered cleanly under the car (or beside the bottom strip).
		revW, revH = 100, 44
		revX = if rail.bottomEndX then math.min(rail.bottomEndX + 8, side.x - m.gap - revW) else stageMid - math.floor(revW / 2)
		revY = room.Y - m.foot - revH
		revSlot:SetAttribute("RevStyle", "dusk")
	end
	if remap then
		-- Beside BACK at the foot (after the dock's last tile, as tall as
		-- it and as far from it as the tiles are apart; or at the car
		-- room's left edge), its foot on BACK's. FOOT BAR's on the floor in
		-- the middle under the car, over the bar.
		if rail.revMid then
			revX = stageMid - math.floor(revW / 2)
		elseif rail.bottomEndX then
			revX = rail.bottomEndX + PC_GARAGE.dockGap
			revH = PC_GARAGE.dockH
		else
			revX = stageX
		end
		revY = room.Y - m.foot - revH - (if rail.revMid then rail.bottomH or 0 else 0)
	end
	if dressed then
		revSlot:SetAttribute("RevRaised", true)
		if dress == "revmid" then
			-- Under the car, the middle of the stage; BACK alone at the left.
			revX = stageMid - math.floor(revW / 2)
		end
	end
	revSlot.Position = UDim2.fromOffset(revX, revY)
	revSlot.Size = UDim2.fromOffset(revW, revH)

	----------------------------------------------------------------
	-- Painting: the tiles by the left, the items by the right.
	----------------------------------------------------------------
	local function refresh()
		rail.refresh()
		side.refresh()
		local face, lip, icon, word, fade = mineFace, mineLip, mineIcon, mineWord, mineFade
		if face and lip and icon and word and fade and mine then
			-- MY CARS in the head, picked as the store's picked tab is.
			local on = ctx.tab() == mine.id
			local c = GarageColors.now()
			local r = if on then (c.pick or Fade.now()) else c.tile
			face.ImageColor3 = Color3.new(1, 1, 1)
			fade.Color = ColorSequence.new(r.top, r.foot)
			fade.Rotation = r.turn
			lip.ImageColor3 = r.lip
			icon.ImageColor3 = r.ink
			word.TextColor3 = r.ink
		end
		carName.Text = string.upper(ctx.carName())
		local drive = ctx.carDrive()
		chip.Visible = drive ~= ""
		chipText.Text = drive
	end

	-- Coming in: each column from its side, the name from above, REV from
	-- below.
	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(rail.root, if rail.bottomH then Vector2.new(0, Theme.slide) else Vector2.new(-Theme.slide, 0))
		Motion.arrive(head, Vector2.new(-Theme.slide, 0))
		Motion.arrive(side.panel, Vector2.new(if plan and plan.panel == "left" then -Theme.slide else Theme.slide, 0))
		Motion.arrive(cash.root, Vector2.new(Theme.slide, 0))
		if chrome == "classic" or spot == "over" then
			Motion.arrive(car, Vector2.new(0, -Theme.slide))
		elseif spot == "floor" then
			Motion.arrive(car, Vector2.new(0, Theme.slide))
		end
		Motion.arrive(revSlot, Vector2.new(0, Theme.slide))
	end

	return {
		root = outer,
		stage = stage,
		revSlot = revSlot,
		-- (On a PC the toast and the confirm at the PC menus' scale.)
		scale = topS,
		-- A toast sits cleanly under the top chrome / car name.
		barFoot = math.floor(bodyY * s / topS) + (if chrome == "classic" or spot == "over" then m.nameH + 12 else 10),
		-- On a PC the car stands in the middle of the room the plan leaves it.
		offset = if plan then (stageMid - room.X / 2) / room.X else nil,
		setCash = cash.set,
		fill = side.fill,
		refresh = refresh,
		pop = side.pop,
		cols = side.cols,
		focus = side.focus,
		destroy = function()
			outer:Destroy()
		end,
		intro = intro,
		outro = function(): number
			return 0
		end,
	}
end
-- A phone's layouts clear what a PC layout forced (`forced`), so a PC
-- layout's variation never reaches a phone's frame (Studio's ForceTouch
-- switches screens mid-visit).
local function phoneBuild(f: (ScreenGui, Types.Ctx) -> Types.View): (ScreenGui, Types.Ctx) -> Types.View
	return function(gui: ScreenGui, ctx: Types.Ctx): Types.View
		table.clear(forced)
		return f(gui, ctx)
	end
end

Garage.layout = {
	id = "sunset",
	name = "SUNSET",
	build = phoneBuild(build),
} :: Types.Layout

-- A phone's (GaragePanel picks by touch; the car's place for each is
-- GarageConfig.layoutOffset).
Garage.side = {
	id = "sunsetSide",
	name = "SUNSET SIDE",
	build = phoneBuild(buildSide),
} :: Types.Layout
Garage.thumbs = {
	id = "sunsetThumbs",
	name = "SUNSET THUMBS",
	build = phoneBuild(buildThumbs),
} :: Types.Layout
Garage.pins = {
	id = "sunsetPins",
	name = "SUNSET PINS",
	build = phoneBuild(buildPins),
} :: Types.Layout
Garage.sheets = {
	id = "sunsetSheets",
	name = "SUNSET SHEETS",
	build = phoneBuild(buildSheets),
} :: Types.Layout
Garage.tiles = {
	id = "sunsetTiles",
	name = "SUNSET TILES",
	build = phoneBuild(function(gui: ScreenGui, ctx: Types.Ctx): Types.View
		return buildTiles(gui, ctx)
	end),
} :: Types.Layout

------------------------------------------------------------------------
-- A PC's layouts, one of each garage arrangement the game has had (the
-- owner, 2026-12-16: "the custom garage on pc looks horrible - see if you
-- can find old layouts we had from other branches + the current phone and
-- show all of them to me and let me cycle them", then "for the
-- customization page bring literally every variant we are definately
-- missing a lot", 40 on the chip, then "40 layouts? if there are any dupes
-- remove": nine, each a different arrangement). The LAYOUT chip walks them
-- (GaragePanel, the LocalPlayer attribute PcGarage, a `key` below);
-- UI_SYSTEM.md `PcGarage` lists where each came from and what went as a
-- duplicate of what. Four kinds:
--   pcLayout  the tiles frame's pieces, laid out its own way or (a "phone"
--             plan, pcTiles) in one of the tiles frame's own variations,
--             sized up
--   pcFrame   a phone's older frame (side, pins) drawn by its own code,
--             sized up as PHONE is; its title and cash at the PC menus'
--             scale, the chip after the title
--   pcLooks   a layout drawn by Looks code (Looks/Early's POLISH panel) at
--             its own PC sizes, the cash (where it has none of its own) and
--             the chip in a top row at the PC menus' scale
--   BEFORE    the PC frame until 2026-12-16 (`build`, unchanged)
------------------------------------------------------------------------
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Early = require(Looks:WaitForChild("Early"))

local function setForced(looks: { [string]: string }?)
	table.clear(forced)
	if looks then
		for k, v in looks do
			forced[k] = v
		end
	end
end

local function pcLayout(id: string, name: string, plan: PcPlan): Types.Layout
	return {
		id = id,
		name = name,
		build = function(gui: ScreenGui, ctx: Types.Ctx): Types.View
			setForced(plan.looks)
			return buildTiles(gui, ctx, plan)
		end,
	}
end
-- A tiles frame's own variation, sized up (a "phone" plan).
local function pcTiles(id: string, name: string, looks: { [string]: string }): Types.Layout
	return pcLayout(id, name, { rail = "phone", looks = looks, panel = "right", across = 2, wideAcross = 1 })
end

-- The head of a frame drawn at the body's scale brought to the PC menus':
-- its title block and the cash shrunk about their own row's middle, the
-- LAYOUT chip after the title (as the tiles' head has it).
local function pcHead(gui: ScreenGui, ctx: Types.Ctx, root: GuiObject)
	local us = root:FindFirstChildOfClass("UIScale")
	local s = if us then us.Scale else 1
	local topS = Theme.fit(false, ctx.screen)
	local k = topS / s
	local cash = root:FindFirstChild("Cash")
	if cash and cash:IsA("GuiObject") then
		-- Anchored at its top right on the row (Chrome.cash): about its right
		-- middle now, the margin from the edge at the menus' scale too.
		local roomX = ctx.screen.X / s
		local mid = cash.Position.Y.Offset + math.floor(cash.Size.Y.Offset / 2)
		cash.AnchorPoint = Vector2.new(1, 0.5)
		cash.Position = UDim2.fromOffset(math.floor(roomX - (roomX - cash.Position.X.Offset) * k), mid)
		Make.scale(cash).Scale = k
	end
	local title = root:FindFirstChild("Title")
	if not (title and title:IsA("GuiObject")) then
		return
	end
	Make.scale(title).Scale = k
	-- The phone's own LAYOUT block (to a phone's other frames) repeats the
	-- chip: out of sight; the pins frame's Studio SCROLL chip takes its place.
	local swap = root:FindFirstChild("Layout")
	if swap and swap:IsA("GuiObject") then
		swap.Visible = false
		local walk = root:FindFirstChild("ScrollCue")
		if walk and walk:IsA("GuiObject") then
			walk.Position = swap.Position
		end
	end
	local rowH = Chrome.rowHeight(false)
	local head = Make.frame(root, "PcHead")
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, rowH)
	head.ZIndex = title.ZIndex
	Make.scale(head).Scale = k
	pcChip(head, ctx, rowH, 1)
	local function place()
		local r = root.AbsolutePosition
		local x = (title.AbsolutePosition.X + title.AbsoluteSize.X - r.X) / s
		local y = (title.AbsolutePosition.Y + title.AbsoluteSize.Y / 2 - r.Y) / s
		head.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
	end
	title:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	title:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	place()
	task.defer(place)
end

local function pcFrame(id: string, name: string, f: (ScreenGui, Types.Ctx) -> Types.View, looks: { [string]: string }?): Types.Layout
	return {
		id = id,
		name = name,
		build = function(gui: ScreenGui, ctx: Types.Ctx): Types.View
			setForced(looks)
			pcSized = true
			local ok, made = pcall(f, gui, ctx)
			pcSized = false
			if not ok then
				error(made, 0)
			end
			local v = made :: Types.View
			pcHead(gui, ctx, v.root)
			return v
		end,
	}
end

-- A Looks layout in a full-screen holder with the PC menus' top row over it:
-- the cash (unless `own` sets the layout's own) and the LAYOUT chip where
-- the title block stands on every other page.
type LooksBuild = (ScreenGui, Types.Ctx) -> (Types.View, ((amount: number) -> ())?)
local function pcLooks(id: string, name: string, f: LooksBuild): Types.Layout
	return {
		id = id,
		name = name,
		build = function(gui: ScreenGui, ctx: Types.Ctx): Types.View
			setForced(nil)
			local v, own = f(gui, ctx)
			local outer = Make.frame(gui, "Garage")
			outer.Size = UDim2.fromOffset(ctx.screen.X, ctx.screen.Y)
			v.root.Parent = outer
			local topS, topRoom = Theme.fit(false, ctx.screen)
			local top = Make.frame(outer, "Top")
			top.Size = UDim2.fromOffset(topRoom.X, topRoom.Y)
			top.ZIndex = 10
			Make.scale(top).Scale = topS
			local rowH = Chrome.rowHeight(false)
			local onRow = Chrome.rowMiddle(gui, topS)
			local middle = onRow or (TILES.top + math.floor(rowH / 2))
			local rowLeft = TopBar.rowLeft()
			local titleX = if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / topS, 0) else 4
			local head = Make.frame(top, "Head")
			head.AnchorPoint = Vector2.new(0, 0.5)
			head.Position = UDim2.fromOffset(titleX, middle)
			head.AutomaticSize = Enum.AutomaticSize.X
			head.Size = UDim2.fromOffset(0, rowH)
			Make.list(head, false, 4)
			pcChip(head, ctx, rowH, 1)
			if own then
				v.setCash = function(amount: number, _instant: boolean?)
					own(amount)
				end
			else
				local cash = Chrome.cash(top, false, false, topRoom.X, middle)
				v.setCash = cash.set
			end
			local destroy = v.destroy
			v.root = outer
			v.destroy = function()
				destroy()
				outer:Destroy()
			end
			return v
		end,
	}
end
local P = PC_GARAGE
Garage.pc = {
	-- The five of 14b2f23: the tiles' pieces in each arrangement, and BEFORE.
	{ key = "phone", layout = pcLayout("pcPhone", "PHONE", { rail = "grid", panel = "right", across = 2, wideAcross = 1 }) },
	{ key = "showcase", layout = pcLayout("pcShowcase", "SHOWCASE", { rail = "column", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	{ key = "shade", layout = pcLayout("pcShade", "SHADE", { rail = "column", panel = "left", panelW = P.leftW, across = 2, wideAcross = 1 }) },
	{ key = "dock", layout = pcLayout("pcDock", "DOCK", { rail = "dock", panel = "left", panelW = P.leftW, across = 2, wideAcross = 1 }) },
	{ key = "before", layout = { id = "sunset", name = "BEFORE", build = phoneBuild(build) } :: Types.Layout },
	-- garage-polish's boxed panel (8bfd386, 2026-10-05): the categories as
	-- chips over the cards in one panel on the left.
	{ key = "polish", layout = pcLooks("early", "POLISH", function(gui: ScreenGui, ctx: Types.Ctx)
		return Early.build(gui, ctx, "polish")
	end) },
	-- The overhaul's phone frames with their own arrangements: the
	-- categories on the panel's outer edge at the right (a5cd8bc), the
	-- categories pinned to the car (5a164f5).
	{ key = "side", layout = pcFrame("pcSide", "SIDE", buildSide) },
	{ key = "pins", layout = pcFrame("sunsetPins", "PINS", buildPins) },
	-- 1471007's bottom strip: the categories in a row along the foot, the
	-- items on the right.
	{ key = "bottom", layout = pcTiles("pcBottom", "BOTTOM STRIP", { GarageRail = "bottom", GarageTiles = "cards" }) },
	-- The owner, 2026-12-16: "try make a mode that has the right side of
	-- layou 2 and the left of 8": PINS (8) with SHOWCASE's (2) items panel,
	-- three across (a plate or a car two) under the cash.
	{ key = "mix", layout = pcFrame("pcMix", "MIX 2+8", function(gui: ScreenGui, ctx: Types.Ctx): Types.View
		return buildPins(gui, ctx, function(root: Frame, s: number, room: Vector2, bodyY: number, sideRoom: number): TilesSide
			local w = P.showcaseW
			local place = { x = room.X - PINS.right - w, w = w, across = P.showcaseAcross, wideAcross = P.showcaseWide }
			return tilesCards(root, ctx, s, room, bodyY, sideRoom, polishLook(), "cards", true, place)
		end, true)
	end) },
	-- The owner, 2026-12-16, of MIX 2+8: "the tags for other parts ... kind
	-- of stick around lets try the same right side with a better formatted
	-- layout 9 type thing for the left with buttons on the bottm but bigger
	-- better aligned etc. apart from that do some other formats": SHOWCASE's
	-- panel with BOTTOM STRIP's idea as one big bar (FOOT BAR), and two
	-- other arrangements of the parts beside the same panel.
	{ key = "foot", layout = pcLayout("pcFoot", "FOOT BAR", { rail = "foot", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	{ key = "grid", layout = pcLayout("pcGrid", "FOOT GRID", { rail = "block", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	{ key = "tabs", layout = pcLayout("pcTabs", "TABS ON TOP", { rail = "tabs", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	-- More bottom buttons, unlike the bar and the grid (the owner, the same
	-- day: "make the bottom buttons more different maybe 1 varaiation like
	-- 4"): DOCK's row (4) beside SHOWCASE's panel; the bar as the store's
	-- leaning tabs; icons alone, the picked one opened. The BOTTOM chip
	-- walks these and FOOT BAR and FOOT GRID (PC_BOTTOMS).
	{ key = "footdock", layout = pcLayout("pcFootDock", "DOCK RIGHT", { rail = "dockparts", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	{ key = "slant", layout = pcLayout("pcSlant", "SLANT BAR", { rail = "slant", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	{ key = "icons", layout = pcLayout("pcIcons", "ICON DOCK", { rail = "icons", panel = "right", panelW = P.showcaseW, across = P.showcaseAcross, wideAcross = P.showcaseWide }) },
	-- The owner, 2026-12-17: "make one varaint that is layout 1 with a
	-- layout 2 left style": PHONE's panel (the phone's share, two across)
	-- with SHOWCASE's column of parts and BACK at its foot.
	{ key = "phonecol", layout = pcLayout("pcPhoneCol", "PHONE + COLUMN", { rail = "column", panel = "right", across = 2, wideAcross = 1 }) },
} :: { { key: string, layout: Types.Layout } }

return Garage
