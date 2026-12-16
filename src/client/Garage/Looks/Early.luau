--!strict
-- The garage's first two panels, brought back as PC garage layouts
-- (2026-12-16, the owner: "for the customization page bring literally every
-- variant we are definately missing a lot"; UI/Screens/Garage Garage.pc).
-- Both were drawn inside the old monolithic GaragePanel with UIKit, which
-- still exists, so they are drawn here with the same components (UIKit's
-- panel, title, chips, badges and buttons, in UITheme's tokens) through
-- today's controller:
--   ORIGINAL  the garage of 2026-09-28 (22c5f30, the design spec's §4,
--             docs/superpowers/specs/2026-09-28-garage-design.md): a boxed
--             panel down the left, full height, 360 wide, docked to the
--             screen's edge; its header GARAGE كراج, the cash and LEAVE; the
--             categories as a row of chips that wraps; the items as cards two
--             across (a tile, the name, a row of badges under it); the foot,
--             PREVIEWING and the price beside BUY (DRIVE THIS on MY CARS); a
--             pill on its edge folds it away. A category with more than one
--             set titled each set in the grid (one list then); the sets are
--             one at a time now, so their titles stand in a row of words
--             over the cards, the one showing in paint.
--   POLISH    garage-polish (8bfd386, 2026-10-05, the spec's §3): the same,
--             the sets as a row of sub-tab chips under the categories, and
--             each card's badge on its tile's top-right corner, so the cards
--             are shorter.
-- Only POLISH is on the chip: ORIGINAL went the same day as its duplicate
-- (the owner: "40 layouts? if there are any dupes remove"); its era is
-- still drawn here, reached by no layout.
-- Sizes are UITheme's in reference pixels, under the PC menus' scale
-- (Parts.root), as the panel measured on the 1280-wide Studio window it
-- was built on. REV (EXHAUST's, at the sub row's end then) is the
-- controller's on every category now, in a slot at the foot of the panel.
local UITheme = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UITheme"))
local UIKit = require(script.Parent.Parent.Parent:WaitForChild("UIKit"))
local Kit = require(script.Parent.Parent.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Types = require(script.Parent:WaitForChild("Types"))
local Parts = require(script.Parent:WaitForChild("Parts"))

local Early = {}

export type Era = "original" | "polish"

local C = UITheme.color

local function lineBox(role: UITheme.Role, touch: boolean): number
	return math.ceil(UITheme.textSize(role, touch) * 1.3)
end

type Card = {
	e: Types.Entry,
	frame: Frame,
	stroke: UIStroke,
	tile: Frame,
	name: TextLabel,
	badges: Frame,
	sig: string,
}

function Early.build(gui: ScreenGui, ctx: Types.Ctx, era: Era): (Types.View, (amount: number) -> ())
	local touch = ctx.touch
	local polish = era == "polish"
	local root, room = Parts.root(gui, ctx, "Early")
	local sp = UITheme.space
	local px = function(n: number): number
		return UITheme.px(n, touch)
	end
	local target = UITheme.target(touch)
	-- 360 on a PC (the spec's; 420 came with the overhaul); 42% of a phone,
	-- at most 420.
	local panelW = if touch then math.min(math.floor(room.X * 0.42), 420) else 360
	local radius = UITheme.radius.lg

	-- The panel: docked to the left edge, its left rounding past it.
	local panel = UIKit.panel(root, touch)
	panel.Name = "Panel"
	panel.Active = true
	panel.Position = UDim2.fromOffset(-radius, 0)
	panel.Size = UDim2.fromOffset(panelW + radius, room.Y)
	local pad = panel:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingLeft = UDim.new(0, radius + px(sp.lg))
	end
	local innerW = panelW - 2 * px(sp.lg)
	local stack = Instance.new("UIListLayout")
	stack.SortOrder = Enum.SortOrder.LayoutOrder
	stack.Padding = UDim.new(0, px(sp.md))
	stack.Parent = panel

	-- The header: GARAGE and its Arabic at the left; the cash and LEAVE at
	-- the right (the title block is the header's width, so they stand in a
	-- row of their own over it).
	local header = Kit.frame(panel, "Header")
	header.LayoutOrder = 1
	header.Size = UDim2.new(1, 0, 0, target)
	UIKit.title(header, ctx.title.en, ctx.title.ar, "display", touch).LayoutOrder = 1
	local right = Kit.frame(header, "Right")
	right.AnchorPoint = Vector2.new(1, 0)
	right.Position = UDim2.fromScale(1, 0)
	right.AutomaticSize = Enum.AutomaticSize.X
	right.Size = UDim2.fromOffset(0, target)
	right.ZIndex = 2
	local rl = Kit.list(right, false, px(sp.md), Enum.VerticalAlignment.Center)
	rl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	-- Your balance is not something to press or pay: paint, not sodium.
	local cash = UIKit.text(right, "0", "price", "paint", touch, false)
	cash.Name = "Cash"
	cash.LayoutOrder = 1
	cash.AutomaticSize = Enum.AutomaticSize.X
	cash.Size = UDim2.fromOffset(0, target)
	local leave = UIKit.button(right, "LEAVE", "secondary", touch)
	leave.Name = "Leave"
	leave.LayoutOrder = 2
	leave.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)

	-- The categories: chips in the title role, wrapping into rows.
	local chips = Kit.frame(panel, "Categories")
	chips.LayoutOrder = 2
	chips.AutomaticSize = Enum.AutomaticSize.Y
	chips.Size = UDim2.new(1, 0, 0, 0)
	local chipRow = Kit.list(chips, false, px(sp.sm))
	chipRow.Wraps = true
	local chipButtons: { [string]: TextButton } = {}
	for i, d in ctx.tabs do
		local b = UIKit.chip(chips, d.label, touch)
		b.Name = d.label
		b.FontFace = UITheme.font("title")
		b.TextSize = UITheme.textSize("title", touch)
		b.LayoutOrder = i
		b.Activated:Connect(function()
			if not ctx.busy() then
				ctx.act.tab(d.id)
			end
		end)
		chipButtons[d.id] = b
	end

	-- The sets of the category showing: sub-tab chips (POLISH) or the old
	-- title rows' words (ORIGINAL); and SHOP PLATES on PLATES.
	local sub = Kit.frame(panel, "Sub")
	sub.LayoutOrder = 3
	sub.AutomaticSize = Enum.AutomaticSize.Y
	sub.Size = UDim2.new(1, 0, 0, 0)
	local subRow = Kit.list(sub, false, px(if polish then sp.sm else sp.lg), Enum.VerticalAlignment.Center)
	subRow.Wraps = true

	local note = UIKit.text(panel, "", "caption", "sand", touch, true)
	note.Name = "Note"
	note.LayoutOrder = 4
	note.AutomaticSize = Enum.AutomaticSize.Y
	note.Size = UDim2.new(1, 0, 0, 0)

	-- The items: cards two across (one under 340 px), scrolling.
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Items"
	grid.LayoutOrder = 5
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = 4
	grid.ScrollBarImageColor3 = C.asphalt500
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.Size = UDim2.new(1, 0, 0, 0)
	grid.Parent = panel
	Kit.fill(grid)
	local cols = if innerW < 340 then 1 else 2
	local gap = px(sp.md)
	local cardW = math.floor((innerW - 8 - gap * (cols - 1)) / cols)
	local badgeH = UITheme.textSize("price", touch) + 2 * px(sp.xs)
	local cardH = 2 * px(sp.sm) + target + px(sp.sm) + 2 * lineBox("heading", touch) + (if polish then 0 else px(sp.xs) + badgeH)
	local cells = Instance.new("UIGridLayout")
	cells.SortOrder = Enum.SortOrder.LayoutOrder
	cells.CellSize = UDim2.fromOffset(cardW, cardH)
	cells.CellPadding = UDim2.fromOffset(gap, gap)
	cells.Parent = grid

	-- The foot: what is showing and its price, the action at its right.
	local footH = target + 2 * px(sp.sm)
	local foot = Kit.frame(panel, "Foot", C.asphalt800, 0)
	foot.LayoutOrder = 6
	foot.Size = UDim2.new(1, 0, 0, footH)
	foot.Visible = false
	UIKit.corner(foot, "md")
	UIKit.stroke(foot, "asphalt600", UITheme.stroke.hairline)
	Kit.pad(foot, 0, px(sp.sm), 0, px(sp.md))
	local footRow = Kit.frame(foot, "Row")
	footRow.Size = UDim2.fromScale(1, 1)
	Kit.list(footRow, true, 0, Enum.VerticalAlignment.Center)
	local footText = UIKit.text(footRow, "", "label", "sand", touch, false)
	footText.Name = "Status"
	footText.LayoutOrder = 1
	footText.TextTruncate = Enum.TextTruncate.AtEnd
	local footPrice = UIKit.text(footRow, "", "price", "sodium", touch, false)
	footPrice.Name = "Price"
	footPrice.LayoutOrder = 2
	local footButton = UIKit.button(foot, "BUY", "primary", touch)
	footButton.Name = "Action"
	footButton.AnchorPoint = Vector2.new(1, 0.5)
	footButton.Position = UDim2.fromScale(1, 0.5)
	footButton.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.action()
		end
	end)
	local function fitFoot()
		footRow.Size = UDim2.new(1, -(footButton.AbsoluteSize.X + px(sp.sm)), 1, 0)
	end
	footButton:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitFoot)
	fitFoot()

	-- REV: a slot under the panel's top right, beside the categories (the
	-- controller draws it, Rev.button).
	local revW = if touch then 64 else 76
	local revSlot = Kit.frame(root, "RevSlot")
	revSlot.Size = UDim2.fromOffset(revW, target)
	revSlot.Position = UDim2.fromOffset(panelW + px(sp.md), px(sp.lg))
	revSlot.ZIndex = 3

	-- The fold: a pill on the panel's right edge at mid height, where a
	-- left thumb reaches.
	local handle = Instance.new("TextButton")
	handle.Name = "Handle"
	handle.AutoButtonColor = false
	handle.AnchorPoint = Vector2.new(0, 0.5)
	handle.BackgroundColor3 = C.asphalt900
	handle.BackgroundTransparency = UITheme.alpha.panel
	handle.BorderSizePixel = 0
	handle.FontFace = UITheme.font("title")
	handle.TextSize = UITheme.textSize("title", touch)
	handle.TextColor3 = C.paint
	handle.Text = "‹"
	handle.Size = UDim2.fromOffset(px(24), px(64))
	handle.Position = UDim2.new(0, panelW + px(sp.xs), 0.5, 0)
	UIKit.corner(handle, "pill")
	UIKit.stroke(handle, "asphalt600", UITheme.stroke.hairline)
	handle.Parent = root
	handle.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.collapse()
		end
	end)

	local cards: { Card } = {}
	local subButtons: { [string]: GuiObject } = {}

	local function setBadge(card: Card, kind: string?, text: string)
		local sig = if kind then `{kind}:{text}` else ""
		if card.sig == sig then
			return
		end
		card.sig = sig
		for _, child in card.badges:GetChildren() do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		if kind then
			UIKit.badge(card.badges, kind :: any, text, touch)
		end
	end

	local function paintCard(card: Card, down: boolean?)
		local st = ctx.stateOf(card.e)
		local look = if st.disabled
			then UITheme.button.disabled
			elseif st.chosen and st.kind == "oncar" then UITheme.button.selected
			elseif down then UITheme.button.secondaryPressed
			else UITheme.button.secondary
		card.frame.BackgroundColor3 = look.bg
		card.name.TextColor3 = look.text
		card.stroke.Color = if st.chosen then C.sodium else C.asphalt600
		card.stroke.Thickness = if st.chosen then UITheme.stroke.selected else UITheme.stroke.hairline
		card.tile.BackgroundTransparency = if st.disabled then UITheme.alpha.disabled else 0
		if st.disabled or st.kind == "none" or st.word == "" then
			setBadge(card, nil, "")
		elseif st.kind == "oncar" then
			setBadge(card, "oncar", st.word)
		elseif st.kind == "owned" then
			setBadge(card, "owned", st.word)
		else
			setBadge(card, "price", st.word)
		end
	end

	local function buildCard(e: Types.Entry, order: number): Card
		local f = Kit.frame(grid, "Card_" .. (if e.key == "" then "account" else e.key), UITheme.button.secondary.bg, 0)
		f.LayoutOrder = order
		f.Active = true
		UIKit.corner(f, "md")
		local stroke = UIKit.stroke(f, "asphalt600", UITheme.stroke.hairline)
		Kit.pad(f, px(sp.sm), px(sp.sm), px(sp.sm), px(sp.sm))
		local tile = Kit.frame(f, "Tile", C.asphalt700, 0)
		tile.Size = UDim2.new(1, 0, 0, target)
		tile.ClipsDescendants = true
		UIKit.corner(tile, "sm")
		e.draw(tile)
		local label = UIKit.text(f, "", "heading", "paint", touch, true)
		label.Name = "ItemName"
		label.AutomaticSize = Enum.AutomaticSize.None
		label.RichText = true
		label.Text = if e.rare then `<font color="#{C.dusk:ToHex()}">◆</font> {e.name}` else e.name
		label.TextYAlignment = Enum.TextYAlignment.Top
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Position = UDim2.fromOffset(0, target + px(sp.sm))
		label.Size = UDim2.new(1, 0, 0, 2 * lineBox("heading", touch))
		local badges = Kit.frame(if polish then tile else f, "Badges")
		local l = Kit.list(badges, false, px(sp.xs))
		if polish then
			-- On the tile's top-right corner, over the swatch.
			local inset = px(sp.xs)
			badges.AnchorPoint = Vector2.new(1, 0)
			badges.Position = UDim2.new(1, -inset, 0, inset)
			badges.Size = UDim2.new(1, -2 * inset, 0, badgeH)
			badges.ZIndex = 2
			l.HorizontalAlignment = Enum.HorizontalAlignment.Right
		else
			-- A row of its own under the name.
			badges.AnchorPoint = Vector2.new(0, 1)
			badges.Position = UDim2.fromScale(0, 1)
			badges.Size = UDim2.new(1, 0, 0, badgeH)
		end
		local card: Card = { e = e, frame = f, stroke = stroke, tile = tile, name = label, badges = badges, sig = "?" }
		ctx.tap(f, grid, function()
			ctx.act.entry(e)
		end, function(down: boolean)
			paintCard(card, down)
		end)
		return card
	end

	local function fill()
		for _, c in cards do
			c.frame:Destroy()
		end
		table.clear(cards)
		for _, b in subButtons do
			b:Destroy()
		end
		table.clear(subButtons)
		local defs = ctx.views()
		for i, d in defs do
			local b: GuiObject
			if polish then
				local chip = UIKit.chip(sub, d.label, touch)
				chip.Activated:Connect(function()
					if not ctx.busy() then
						ctx.act.view(d.id)
					end
				end)
				b = chip
			else
				-- The old title row's words, tappable.
				local t = Instance.new("TextButton")
				t.Name = "Set_" .. d.id
				t.AutoButtonColor = false
				t.BackgroundTransparency = 1
				t.AutomaticSize = Enum.AutomaticSize.X
				t.Size = UDim2.fromOffset(0, target)
				t.Text = d.label
				t.FontFace = UITheme.font("title")
				t.TextSize = UITheme.textSize("title", touch)
				t.Parent = sub
				t.Activated:Connect(function()
					if not ctx.busy() then
						ctx.act.view(d.id)
					end
				end)
				b = t
			end
			b.LayoutOrder = i
			subButtons[d.id] = b
		end
		local x = ctx.extra()
		if x == "shop" then
			local shop = UIKit.button(sub, "SHOP PLATES", "secondary", touch)
			shop.LayoutOrder = 99
			shop.Activated:Connect(function()
				if not ctx.busy() then
					ctx.act.extra()
				end
			end)
			subButtons.__shop = shop
		end
		sub.Visible = next(subButtons) ~= nil
		local builder = if ctx.form then ctx.form() else nil
		local fills = false
		if builder then
			local made = builder(panel, innerW, false, nil)
			made.root.LayoutOrder = 4
			fills = made.fills
			subButtons.__form = made.root
		end
		grid.Visible = not fills
		if not fills then
			for i, e in ctx.entries() do
				table.insert(cards, buildCard(e, i))
			end
		end
		grid.CanvasPosition = Vector2.zero
	end

	local function refresh()
		local tab = ctx.tab()
		for id, b in chipButtons do
			UIKit.setSelected(b, id == tab)
		end
		local view = ctx.view()
		for id, b in subButtons do
			if b:IsA("TextButton") and id ~= "__shop" then
				if polish then
					UIKit.setSelected(b, id == view)
				else
					b.TextColor3 = if id == view then C.paint else C.sandDim
				end
			end
		end
		local n = ctx.note()
		note.Visible = n ~= nil
		note.Text = n or ""
		for _, c in cards do
			paintCard(c)
		end
		local f = ctx.foot()
		if f.action == "buy" then
			footText.Text = "PREVIEWING"
			footText.TextColor3 = C.sand
			footText.FontFace = UITheme.font("label")
			footText.TextSize = UITheme.textSize("label", touch)
			footPrice.Visible = true
			footPrice.Text = Parts.money(f.price)
			footButton.Text = "BUY"
			foot.Visible = true
		elseif f.action == "drive" or f.action == "wait" then
			footText.Text = f.name
			footText.TextColor3 = C.paint
			footText.FontFace = UITheme.font("heading")
			footText.TextSize = UITheme.textSize("heading", touch)
			footPrice.Visible = false
			footButton.Text = f.label or "DRIVE THIS"
			foot.Visible = true
		else
			foot.Visible = false
		end
		fitFoot()
	end

	-- The car's room, right of the panel.
	local stage = Kit.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(panelW + px(sp.lg), 0)
	stage.Size = UDim2.fromOffset(math.max(room.X - panelW - px(sp.lg), 0), room.Y)
	local view: Types.View = {
		root = root,
		stage = stage,
		revSlot = revSlot,
		fill = fill,
		refresh = refresh,
		pop = function(_key: string) end,
		destroy = function()
			root:Destroy()
		end,
		intro = function(_switch: boolean) end,
		outro = function(): number
			return 0
		end,
	}
	return view, function(amount: number)
		cash.Text = Parts.money(amount)
	end
end

return Early
