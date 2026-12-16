--!strict
-- SHOWCASE (C. Garage on the "Hajwala Menus" canvas) and its variants, the
-- phone's garage (the owner, 2026-10-12: "lets finalize on the shade mode
-- FOR mobile, make the options in there also squares/blocks"; after
-- several rounds, "remove the shades from glass ... for frame and showcase
-- move them more to the ight and lightly higher just to align more with
-- other elements . remove other modes"). In all of them the subject is the
-- big thing in the middle under its name; the categories are words down
-- the left on a shade, EXIT under them on the action's line; the cash is
-- where the HUD has it (the controller's, Parts.hudCash). The right side
-- lines up under the cash (its right edge and just below its foot) and
-- holds the sub-tabs (REV or SHOP PLATES beside them), a note, a form
-- (the plate search, the settings), the items as square blocks two
-- across, a hairline, the item picked, and the action under them:
--   SHOWCASE  ("column") on a graphite panel.
--   GLASS     ("glass") on the panel see-through.
--   FRAME     ("frame") on a shade, the blocks in a thin outlined tray.
-- SHADES, EDGE, SHELF, CARD and WIDE were tried and went; all but SHELF
-- are back as PC garage layouts (2026-12-16, the owner: "for the
-- customization page bring literally every variant"; UI/Screens/Garage
-- Garage.pc), as their commits drew them for a PC:
--   SHADES    ("shades", a13ba47/0b6e69a) straight on a shade like the
--             words', no panel, the blocks 110 three across.
--   CARD      ("card", b2dcd03) one tall panel (364) with the action inside
--             at its foot, the sub-tabs as words with a green underline.
--   WIDE      ("wide", b2dcd03) a wider panel (440), four across, the car
--             further left.
--   EDGE      ("edge", 0b6e69a) a drawer (368) run off the screen's right
--             edge, its inner edge fading into the garage, the action
--             inside at its foot.
-- and SHOWCASE's PC sizes of 2026-10-14 (Showcase.REGULAR, .BIGGER the
-- pick, .WIDE; Options.pc).
--
-- The menu draws through this too (ui-flow, 2026-10-12): its CARS, PLATES
-- and SETTINGS are the words, HAJWALA the title, the picked car or plate
-- the subject (drawn by the menu in `stage`), so the car menu and the
-- garage are one frame and a player never sees the screen rearrange.
local Kit = require(script.Parent.Parent.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local CarArt = require(script.Parent.Parent.Parent:WaitForChild("CarPicker"):WaitForChild("Art"))
local Types = require(script.Parent:WaitForChild("Types"))
local Parts = require(script.Parent:WaitForChild("Parts"))
local Hover = require(script.Parent.Parent.Parent:WaitForChild("Hover"))

local Showcase = {}

-- How near the screen's right edge a column reaching past the coins may go,
-- in drawing pixels: about a notch's depth.
local CLEAR_EDGE = 40

export type Variant = "column" | "glass" | "frame" | "shades" | "card" | "wide" | "edge"

-- A PC's sizes: the rail's word and its chosen word, the most a row may
-- be, the rail's width, the column's width and how many blocks across,
-- the swatch, the name and the word on a block, the sub-tabs' height.
export type Sizing = {
	rail: number,
	railOn: number,
	rowMax: number,
	navW: number,
	colW: number,
	cols: number,
	swatch: number,
	name: number,
	word: number,
	subH: number,
}
-- 18/24 words in rows up to 56; 3 blocks of 108 across a 372 column, the
-- swatch 66. Of three sizes tried (the owner, 2026-10-14: "the text
-- buttons on the left side need to be a bit bigger and also the boxes in
-- the right side menu also could be bigger"; this was BIGGER, between
-- SHOWCASE at 16/21 words with 94 px blocks across 332 and WIDE with
-- 2 blocks of 156 across 352) the owner picked this one and had the
-- others go, with the K that cycled them.
local PC: Sizing = { rail = 18, railOn = 24, rowMax = 56, navW = 200, colW = 372, cols = 3, swatch = 66, name = 14, word = 12, subH = 34 }
-- The three as 4ebded9 had them, for the PC garage's layouts (2026-12-16):
-- REGULAR SHOWCASE as it was before (16/21 words in rows up to 50, 3 blocks
-- across a 332 column, the swatch 56); WIDE 2 blocks of 156 across 352, the
-- swatch 88.
Showcase.REGULAR = { rail = 16, railOn = 21, rowMax = 50, navW = 190, colW = 332, cols = 3, swatch = 56, name = 13, word = 11, subH = 32 } :: Sizing
Showcase.BIGGER = PC
Showcase.WIDE = { rail = 18, railOn = 24, rowMax = 56, navW = 200, colW = 352, cols = 2, swatch = 88, name = 15, word = 12, subH = 34 } :: Sizing

-- How a variant is fitted out beyond its look: how far past the coins'
-- right edge the column reaches, the list's up/down control in place of
-- its fades (Parts.scroller).
-- `pc`: a PC's sizes (nil: BIGGER, the pick).
export type Options = { reach: number?, scroller: Parts.ScrollKind?, pc: Sizing? }

function Showcase.build(gui: ScreenGui, ctx: Types.Ctx, variant: Variant, options: Options?): Types.View
	local opts: Options = options or {}
	local scrollKind: Parts.ScrollKind? = opts.scroller
	local touch = ctx.touch
	local pc = opts.pc or PC
	local root, room = Parts.root(gui, ctx, "Showcase")
	-- The margin from the screen's edges: a phone's 8; a PC's 22 (the
	-- owner, 2026-10-14, of the garage on a PC: "the spacing is off all
	-- around ... the exit and buy buttons can be raised slightly"; they
	-- sat 8 from the bottom, the words 7 from the left).
	local M = if touch then 8 else 22
	-- Between the column's foot and the action.
	local actGap = if touch then M else 12
	local navW = if touch then 132 else pc.navW
	local actionH = if touch then 52 else 60
	-- The action's height, so the bottom row lines up (the owner's phone,
	-- 2026-10-12: 44 beside 52 read as two rows).
	local btnH = actionH
	local exitW = if touch then 112 else 136
	-- A PC's column a little tighter all through (the owner, 2026-10-14:
	-- "the right side menu needs to be compacted a bit"): 8 between
	-- blocks, the sub-tabs 32, the blocks 92 (were 10, 36, 98).
	local gap = 8
	local subH = if touch then 30 else pc.subH

	-- The words' shade, reaching the screen's edge on any phone (the owner,
	-- 2026-10-12: on a panel instead it looked "way worse").
	local shadeL = Parts.edgeShade(gui, root, room, "left", navW, if touch then 90 else 140)
	local shadesR: { GuiObject } = {}

	-- The categories down the left, EXIT under them on the action's line.
	-- The LAYOUT button beside EXIT went (the owner's phone, 2026-10-12:
	-- "remove the layout button"); Settings' SCREEN LAYOUT picks one. The
	-- words share the height down to EXIT, a row no shorter than `rowMin`
	-- nor taller than `rowMax`, so seven and three both sit at ease, and the
	-- first word is level with the title (its line on the title's middle;
	-- they had sat a few pixels apart).
	local titleSize = if touch then 15 else 19
	local exitTop = room.Y - M - btnH
	-- A PC's rows 50 (were up to 54: the owner, 2026-10-14, "the left side
	-- menu options need to be adjusted better").
	local rowMin, rowMax = if touch then 38 else 46, if touch then 44 else pc.rowMax
	local rowH = math.clamp(math.floor((exitTop - 12 - M) / math.max(#ctx.tabs, 1)), rowMin, rowMax)
	-- The words two points bigger on a phone (the owner, 2026-10-12:
	-- "slightly increase the font size of the left options").
	local railSize = if touch then 15 else pc.rail
	local rail = Parts.wordRail(root, ctx, rowH, railSize, if touch then 19 else pc.railOn, true)
	rail.root.Position = UDim2.fromOffset(M, M + math.floor((titleSize + 4) / 2) - math.floor(rowH / 2))
	rail.root.Size = UDim2.fromOffset(navW, 0)
	-- On a PC EXIT's cross starts where the words do (Parts.wordRail's
	-- indent), one left edge down the side; a phone's EXIT stays centred.
	local exit = Parts.exit(root, exitW, btnH, if touch then 13 else 15, if touch then nil else math.floor(railSize * 1.1))
	exit.Position = UDim2.fromOffset(M, exitTop)
	exit.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)

	-- The place and the subject's name over it.
	local cx = M + navW + (if touch then 14 else 24)
	local head = Kit.frame(root, "Head")
	head.Position = UDim2.fromOffset(cx, M)
	head.AutomaticSize = Enum.AutomaticSize.XY
	Kit.list(head, true, if touch then 2 else 4)
	local title = Parts.title(head, titleSize, ctx.title)
	title.LayoutOrder = 1
	local nameH = if touch then 34 else 46
	local nameRow = Kit.frame(head, "NameRow")
	nameRow.LayoutOrder = 2
	nameRow.AutomaticSize = Enum.AutomaticSize.X
	nameRow.Size = UDim2.fromOffset(0, nameH)
	Kit.list(nameRow, false, 10, Enum.VerticalAlignment.Center)
	local carName = Kit.text(nameRow, "Name", "", if touch then 28 else 40, Enum.FontWeight.Heavy, true)
	carName.AutomaticSize = Enum.AutomaticSize.X
	carName.Size = UDim2.fromScale(0, 1)
	carName.TextTruncate = Enum.TextTruncate.None
	carName.TextStrokeTransparency = 0.8
	local chipHolder = Kit.frame(nameRow, "Drive")
	chipHolder.LayoutOrder = 1
	chipHolder.AutomaticSize = Enum.AutomaticSize.X
	chipHolder.Size = UDim2.fromOffset(0, if touch then 20 else 24)
	local chip: Frame? = nil
	local chipText = ""
	-- The favourite star, where a screen has one (the menu's cars).
	local starIcon: ImageLabel? = nil
	if ctx.starred then
		local star = Kit.iconButton(nameRow, "Fav", CarArt.starLine, if touch then 30 else 36)
		star.LayoutOrder = 2
		star.BackgroundTransparency = 1
		star.Activated:Connect(function()
			local fn = ctx.act.star
			if fn and not ctx.busy() then
				fn()
			end
		end)
		starIcon = star:FindFirstChild("Icon") :: ImageLabel
	end

	-- The right side, its right edge under the cash's and its top just
	-- below it (Parts.coinAnchor; kept near the gui's corner should the
	-- measure come out odd), down to the action.
	local scale = Parts.scaleFor(touch, ctx.screen)
	local right, sideTop = room.X - M, M
	local coins = ctx.coins
	if coins then
		right = math.clamp(coins.X / scale, room.X - 80, room.X + 160)
		sideTop = math.clamp(coins.Y / scale + (if touch then 6 else 8), -50, 80)
	end
	-- GLASS on a phone reaches a little past the coins (the owner,
	-- 2026-10-12: "extend this slightly more to the right"); its left edge
	-- stays, so it is that much wider. Only into room there is: never
	-- nearer the screen's edge than CLEAR_EDGE (a notch's depth), so on a
	-- screen with no margin past the coins (Studio, a PC) it stays put.
	local reach = 0
	if coins and opts.reach then
		local cam = workspace.CurrentCamera
		local screenRight = ((if cam then cam.ViewportSize.X else gui.AbsoluteSize.X) - gui.AbsolutePosition.X) / scale
		local to = math.min(right + opts.reach, math.max(right, screenRight - CLEAR_EDGE))
		reach = math.floor(to - right)
		right = to
	end
	-- CARD and EDGE hold the action at their foot, so they run down to
	-- the bottom line.
	local actionInside = variant == "card" or variant == "edge"
	local sideH = if actionInside then room.Y - M - sideTop else room.Y - M - actionH - actGap - sideTop
	local cols = if variant == "wide" then (if touch then 3 else 4) elseif touch then 2 else pc.cols
	local tray = variant == "frame"
	local onShade = tray or variant == "shades"
	-- Where the sub-tabs' row ends (its right edge and top), for REV's slot.
	local rowRight, rowTop = right, sideTop
	local column: Frame -- what slides in from the right
	local body: Frame
	local inner: number -- the width its pieces have
	local block: number
	local sideLeft: number
	if onShade then
		-- FRAME: on a shade like the words', the blocks in a tray that
		-- adds its own padding round them; SHADES the same with no tray.
		block = if touch then 104 else 110
		inner = cols * block + gap * (cols - 1) + Parts.LIST_PAD_X + Parts.railRoom(scrollKind) + (if tray then 12 else 0)
		sideLeft = right - inner
		table.insert(shadesR, Parts.edgeShade(gui, root, room, "right", room.X - sideLeft, if touch then 70 else 110))
		local side = Kit.frame(root, "Side")
		side.Position = UDim2.fromOffset(sideLeft, sideTop)
		side.Size = UDim2.fromOffset(inner, sideH)
		body = side
		column = side
	elseif variant == "edge" then
		-- EDGE: a drawer, graphite from half a screen past the right edge
		-- to colW in from it (no gap beside a notch: UIKit.edgeToEdge), its
		-- inner edge fading out over `soft` like a shade's.
		gui.ClipToDeviceSafeArea = false
		local colW = if touch then 264 else 368
		local pad = if touch then 8 else 12
		local bleed = math.floor(room.X * 0.5)
		local soft = if touch then 28 else 40
		-- One graphite, the panel's middle: a UIGradient's colour can't
		-- run top to bottom while its fade runs across.
		local drawer = Kit.frame(root, "Drawer", Kit.C.panelTop:Lerp(Kit.C.panelBottom, 0.5), 0)
		drawer.Position = UDim2.fromOffset(room.X - colW - soft, -math.floor(room.Y * 0.5))
		drawer.Size = UDim2.fromOffset(colW + soft + bleed, room.Y * 2)
		local fade = Instance.new("UIGradient")
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(soft / (colW + soft + bleed), 0.04),
			NumberSequenceKeypoint.new(1, 0.04),
		})
		fade.Parent = drawer
		drawer.Active = true
		table.insert(shadesR, drawer)
		sideLeft = room.X - colW
		local holder = Kit.frame(root, "Side")
		holder.Position = UDim2.fromOffset(sideLeft, sideTop)
		holder.Size = UDim2.fromOffset(colW - M, sideH)
		Kit.pad(holder, 0, 0, 0, pad)
		body = holder
		column = holder
		inner = colW - M - pad
		block = math.floor((inner - Parts.LIST_PAD_X - Parts.railRoom(scrollKind) - gap * (cols - 1)) / cols)
		rowRight = sideLeft + colW - M
	else
		local colW = (if variant == "card" then (if touch then 264 else 364) elseif variant == "wide" then (if touch then 316 else 440) elseif touch then 252 else pc.colW) + reach
		local pad = if touch then 8 else 10
		local col, panelBody = Kit.panel(root, "Column", if touch then 14 else 16)
		sideLeft = right - colW
		col.Position = UDim2.fromOffset(sideLeft, sideTop)
		col.Size = UDim2.fromOffset(colW, sideH)
		if variant == "glass" then
			-- See-through, no dots: the garage shows through it.
			col.BackgroundTransparency = 0.42
			local dots = col:FindFirstChild("Dots")
			if dots and dots:IsA("GuiObject") then
				dots.Visible = false
			end
		end
		Kit.pad(panelBody, pad, pad, pad, pad)
		body = panelBody
		column = col
		inner = colW - 2 * pad
		block = math.floor((inner - Parts.LIST_PAD_X - Parts.railRoom(scrollKind) - gap * (cols - 1)) / cols)
		rowRight, rowTop = sideLeft + colW - pad, sideTop + pad
	end
	Kit.list(body, true, if touch then 7 else 8)
	local sideW = if onShade then inner else inner + 2 * (if touch then 8 else 10)

	-- The room between the words and the items, under the name: the
	-- subject's (the garage's car is the 3D one behind it).
	local stageTop = M + titleSize + 4 + nameH + (if touch then 6 else 10)
	local stage = Kit.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(cx, stageTop)
	stage.Size = UDim2.fromOffset(math.max(sideLeft - (if touch then 14 else 24) - cx, 0), room.Y - M - stageTop)

	-- The sub-tabs (or the category's name), REV or SHOP PLATES at the
	-- end of their row.
	local top = Kit.frame(body, "Top")
	top.LayoutOrder = 1
	top.Size = UDim2.new(1, 0, 0, subH)
	Kit.list(top, false, 6, Enum.VerticalAlignment.Center)
	local subHolder = Kit.frame(top, "Subs")
	subHolder.Size = UDim2.fromScale(0, 1)
	Kit.fill(subHolder)
	Kit.pad(subHolder, 0, 0, 0, 5)
	local extra = Instance.new("TextButton")
	extra.Name = "Extra"
	extra.LayoutOrder = 2
	extra.AutoButtonColor = false
	extra.BorderSizePixel = 0
	extra.BackgroundColor3 = Color3.new(1, 1, 1)
	extra.BackgroundTransparency = 0.92
	extra.TextSize = if touch then 11 else 13
	extra.TextColor3 = Kit.C.text
	extra.FontFace = Kit.font(Enum.FontWeight.ExtraBold, true)
	Kit.corner(extra, 8)
	Kit.stroke(extra, Color3.new(1, 1, 1), 1, 0.88)
	extra.Parent = top
	extra.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.extra()
		end
	end)
	Hover.watch(extra, function(over: boolean)
		extra.BackgroundTransparency = if over then 0.92 - Kit.LIFT else 0.92
	end)
	local revW = if touch then 58 else 70
	local shopW = if touch then 112 else 132
	-- REV at the row's end, where it stood on EXHAUST until it became the
	-- controller's on every category (Rev.button, 2026-11-11): the slot
	-- stands over the room kept for it in the row.
	local revRoom = Kit.frame(top, "RevRoom")
	revRoom.LayoutOrder = 3
	revRoom.Size = UDim2.fromOffset(revW, subH)
	local revSlot = Kit.frame(root, "RevSlot")
	revSlot.Position = UDim2.fromOffset(rowRight - revW, rowTop)
	revSlot.Size = UDim2.fromOffset(revW, subH)
	revSlot.ZIndex = 3

	local note = Parts.note(body, if touch then 10 else 12)
	note.LayoutOrder = 2

	local m: Parts.BoxMetrics = if touch
		then { name = 11, word = 10, swatch = 54, rows = false, inline = false, block = block }
		else { name = pc.name, word = pc.word, swatch = pc.swatch, rows = false, inline = false, block = block, band = true }
	if variant == "glass" or onShade then
		m.backdrop = "shade"
	end
	m.scroller = scrollKind
	-- With no fades, a row cut by the list's foot read as broken: the
	-- blocks fit whole rows (Parts.items).
	m.fitRows = scrollKind ~= nil
	local listParent: Frame = body
	local itemsBox: Frame -- what holds the items in the column
	if tray then
		-- FRAME: the blocks in a tray, a hairline round them and the
		-- faintest fill, on the shade.
		local t = Kit.frame(body, "Tray", Color3.new(1, 1, 1), 0.96)
		t.LayoutOrder = 4
		t.Size = UDim2.fromScale(1, 0)
		Kit.fill(t)
		Kit.corner(t, if touch then 12 else 14)
		Kit.stroke(t, Color3.new(1, 1, 1), 1, 0.82)
		Kit.pad(t, 6, 6, 6, 6)
		listParent = t
		itemsBox = t
	end
	local items = Parts.items(listParent, ctx, cols, cols, block, block, gap, m)
	if tray then
		items.root.Size = UDim2.fromScale(1, 1)
	else
		items.root.LayoutOrder = 4
		items.root.Size = UDim2.fromScale(1, 0)
		Kit.fill(items.root)
		itemsBox = items.root
	end

	-- A hairline over the item picked, parting it from the blocks.
	local rule = Kit.frame(body, "Rule", Color3.new(1, 1, 1), 0.9)
	rule.LayoutOrder = 5
	rule.Size = UDim2.new(1, 0, 0, 1)
	local foot = Parts.footLine(body, if touch then 22 else 26, if touch then 13 else 16)
	foot.root.LayoutOrder = 6

	local action: Parts.ActionButton
	if actionInside then
		-- CARD's and EDGE's action inside, at the foot.
		action = Parts.action(body, ctx, inner, actionH, if touch then 17 else 21)
		action.root.LayoutOrder = 7
	else
		action = Parts.action(root, ctx, sideW, actionH, if touch then 17 else 21)
		action.root.AnchorPoint = Vector2.new(1, 1)
		action.root.Position = UDim2.fromOffset(right, room.Y - M)
	end

	local subs: Parts.Picker? = nil
	local heading: Frame? = nil
	local form: Types.Form? = nil

	local function fill()
		local s, hd, f = subs, heading, form
		if s then
			s.root:Destroy()
		end
		if hd then
			hd:Destroy()
		end
		if f then
			f.root:Destroy()
		end
		subs, heading, form = nil, nil, nil
		local x = ctx.extra()
		extra.Visible = x ~= nil
		extra.Text = if x == "rev" then "REV" elseif x == "shop" then "SHOP PLATES" else ""
		local extraW = if x == "rev" then revW elseif x == "shop" then shopW else 0
		extra.Size = UDim2.fromOffset(extraW, subH)
		local defs = ctx.views()
		if #defs > 1 and variant == "card" then
			-- CARD's sub-tabs: words with a green underline.
			subs = Parts.words(subHolder, ctx, defs, subH, if touch then 12 else 14, if touch then 15 else 18, if touch then 14 else 18)
		elseif #defs > 1 then
			local slantW = inner - 9 - (if extraW > 0 then extraW + 6 else 0) - (revW + 6)
			subs = Parts.slants(subHolder, ctx, defs, subH, if touch then 10 else 12, 4, slantW)
		else
			for _, d in ctx.tabs do
				if d.id == ctx.tab() then
					heading = Parts.heading(subHolder, d, if touch then 17 else 21)
				end
			end
		end
		-- The screen's form (the plate search, the settings), over the items
		-- or in their place.
		local fills = false
		local builder = if ctx.form then ctx.form() else nil
		if builder then
			local made = builder(body, inner, m.backdrop == "shade", scrollKind)
			made.root.LayoutOrder = 3
			if made.fills then
				Kit.fill(made.root)
			end
			fills = made.fills
			form = made
		end
		itemsBox.Visible = not fills
		items.fill(if fills then {} else ctx.entries())
	end

	local function refresh()
		rail.set(ctx.tab())
		local s = subs
		if s then
			s.set(ctx.view())
		end
		local n = ctx.note()
		note.Visible = n ~= nil
		note.Text = n or ""
		items.refresh()
		local f = ctx.foot()
		action.set(f)
		foot.set(f)
		rule.Visible = foot.root.Visible
		local name = ctx.carName()
		carName.Text = name
		nameRow.Visible = name ~= ""
		local drive = ctx.carDrive()
		if drive ~= chipText then
			chipText = drive
			local old = chip
			if old then
				old:Destroy()
			end
			chip = if drive ~= "" then Kit.chip(chipHolder, drive, if touch then 20 else 24, if touch then 9 else 11) else nil
		end
		local si, st = starIcon, ctx.starred
		if si and st then
			-- nil: no star on this screen (the menu's PLATES, SETTINGS).
			local v = st()
			local holder = si.Parent :: GuiObject
			holder.Visible = v ~= nil
			local fav = v == true
			si.Image = if fav then CarArt.star else CarArt.starLine
			si.ImageColor3 = if fav then Kit.C.green else Color3.new(1, 1, 1)
			si.ImageTransparency = if fav then 0 else 0.4
		end
	end

	-- Coming in: the words and their shade from the left, the column and
	-- the action from the right, the title from above, the subject up from
	-- below (Parts.intro).
	local left: { GuiObject } = { shadeL, rail.root, exit }
	local rightSide: { GuiObject } = {}
	for _, sh in shadesR do
		table.insert(rightSide, sh)
	end
	table.insert(rightSide, column)
	if not actionInside then
		table.insert(rightSide, action.root)
	end
	table.insert(rightSide, revSlot)
	local pieces: Parts.Pieces = {
		room = room,
		scale = scale,
		left = left,
		right = rightSide,
		top = { head },
		bottom = { stage },
		content = { column, stage, head },
	}
	return {
		root = root,
		stage = stage,
		revSlot = revSlot,
		fill = fill,
		refresh = refresh,
		pop = items.pop,
		cols = items.cols,
		focus = items.focus,
		destroy = function()
			root:Destroy()
		end,
		intro = function(switch: boolean)
			Parts.intro(pieces, switch)
		end,
		outro = function(): number
			return Parts.outro(pieces)
		end,
	}
end

-- SHELF (a13ba47, 2026-10-12; removed the same day in b2dcd03, "remove
-- shelf"), back as a PC garage layout (2026-12-16, the owner: "bring
-- literally every variant"): the words down the left on their shade, EXIT
-- under them; GARAGE and the car's name beside them; the items in one row
-- along the bottom on a shade of its own, scrolling sideways (108 px blocks
-- on a PC, 88 on a phone), between EXIT and the action; the item picked over
-- the action at the bottom right; the sub-tabs, a note and REV or SHOP
-- PLATES in the top right corner. The camera lifts the car clear of the row
-- (GarageConfig.layoutLift.shelf). Its list was Parts.items told to run
-- sideways; that option went with it, so the row is drawn here from
-- Parts.box, the same blocks.
function Showcase.shelf(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local root, room = Parts.root(gui, ctx, "Shelf")
	local M = if touch then 8 else 22
	local navW = if touch then 132 else PC.navW
	local actionH = if touch then 52 else 60
	local exitW = if touch then 112 else 136
	local gap = if touch then 8 else 10
	local rowH = if touch then 28 else 34
	local subH = if touch then 30 else 36
	local actionW = if touch then 190 else 240
	local shelfBlock = if touch then 88 else 108
	local shelfH = shelfBlock + 11 -- the list's padding (3 over, 8 under)

	-- The words' shade at the left, the row's along the bottom (half a
	-- screen past the edge, so no notch leaves a gap; drags pass through).
	local shadeL = Parts.edgeShade(gui, root, room, "left", navW, if touch then 90 else 140)
	local tail = if touch then 50 else 80
	local bleed = math.floor(room.Y * 0.5)
	local total = bleed + shelfH + tail
	local shadeB = Kit.frame(root, "Shade_bottom", Color3.new(0, 0, 0), 0)
	shadeB.Position = UDim2.fromOffset(-math.floor(room.X * 0.5), room.Y - shelfH - tail)
	shadeB.Size = UDim2.fromOffset(room.X * 2, total)
	shadeB:SetAttribute("PassThrough", true)
	local fadeB = Instance.new("UIGradient")
	fadeB.Rotation = 270
	local solid = (bleed - 60) / total
	fadeB.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(math.max(solid, 0), 0.15),
		NumberSequenceKeypoint.new(math.min(math.max(solid, 0) + 0.55 * (shelfH + 60 + tail) / total, 0.99), 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	fadeB.Parent = shadeB

	-- The categories down the left, EXIT under them.
	local railSize = if touch then 15 else PC.rail
	local exitTop = room.Y - M - actionH
	local rowMin, rowMax = if touch then 38 else 46, if touch then 44 else PC.rowMax
	local railRow = math.clamp(math.floor((exitTop - shelfH - 12 - M) / math.max(#ctx.tabs, 1)), rowMin, rowMax)
	local rail = Parts.wordRail(root, ctx, railRow, railSize, if touch then 19 else PC.railOn, true)
	rail.root.Position = UDim2.fromOffset(M, M)
	rail.root.Size = UDim2.fromOffset(navW, 0)
	local exit = Parts.exit(root, exitW, actionH, if touch then 13 else 15, if touch then nil else math.floor(railSize * 1.1))
	exit.Position = UDim2.fromOffset(M, exitTop)
	exit.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)

	-- GARAGE and the car's name beside the words.
	local titleSize = if touch then 15 else 19
	local cx = M + navW + (if touch then 14 else 24)
	local head = Kit.frame(root, "Head")
	head.Position = UDim2.fromOffset(cx, M)
	head.AutomaticSize = Enum.AutomaticSize.XY
	Kit.list(head, true, if touch then 2 else 4)
	Parts.title(head, titleSize, ctx.title).LayoutOrder = 1
	local nameH = if touch then 34 else 46
	local carName = Kit.text(head, "Name", "", if touch then 28 else 40, Enum.FontWeight.Heavy, true)
	carName.LayoutOrder = 2
	carName.AutomaticSize = Enum.AutomaticSize.X
	carName.Size = UDim2.fromOffset(0, nameH)
	carName.TextTruncate = Enum.TextTruncate.None
	carName.TextStrokeTransparency = 0.8

	-- The top right: REV / SHOP PLATES, the sub-tabs, the note (the cash
	-- in the corner over them is the screen's, in the top row).
	local side = Kit.frame(root, "Side")
	side.AnchorPoint = Vector2.new(1, 0)
	side.Position = UDim2.fromOffset(room.X - M, M)
	side.Size = UDim2.fromOffset(if touch then 300 else 420, 0)
	side.AutomaticSize = Enum.AutomaticSize.Y
	local sl = Kit.list(side, true, if touch then 6 else 8)
	sl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	local top = Kit.frame(side, "Top")
	top.LayoutOrder = 1
	top.Size = UDim2.new(1, 0, 0, rowH)
	local tl = Kit.list(top, false, 6, Enum.VerticalAlignment.Center)
	tl.HorizontalAlignment = Enum.HorizontalAlignment.Right
	local extra = Instance.new("TextButton")
	extra.Name = "Extra"
	extra.LayoutOrder = 1
	extra.AutoButtonColor = false
	extra.BorderSizePixel = 0
	extra.BackgroundColor3 = Color3.new(1, 1, 1)
	extra.BackgroundTransparency = 0.92
	extra.AutomaticSize = Enum.AutomaticSize.X
	extra.Size = UDim2.fromOffset(0, rowH)
	extra.TextSize = if touch then 11 else 13
	extra.TextColor3 = Kit.C.text
	extra.FontFace = Kit.font(Enum.FontWeight.ExtraBold, true)
	Kit.corner(extra, 8)
	Kit.stroke(extra, Color3.new(1, 1, 1), 1, 0.88)
	Kit.pad(extra, 0, 12, 0, 12)
	extra.Parent = top
	extra.Activated:Connect(function()
		if not ctx.busy() then
			ctx.act.extra()
		end
	end)
	-- REV at the row's right end (the controller's Rev.button, in revSlot
	-- over this room).
	local revW = if touch then 58 else 70
	local revRoom = Kit.frame(top, "RevRoom")
	revRoom.LayoutOrder = 2
	revRoom.Size = UDim2.fromOffset(revW, rowH)
	local revSlot = Kit.frame(root, "RevSlot")
	revSlot.Position = UDim2.fromOffset(room.X - M - revW, M)
	revSlot.Size = UDim2.fromOffset(revW, rowH)
	revSlot.ZIndex = 3
	local subHolder = Kit.frame(side, "Subs")
	subHolder.LayoutOrder = 2
	subHolder.AutomaticSize = Enum.AutomaticSize.X
	subHolder.Size = UDim2.fromOffset(0, subH)
	local note = Parts.note(side, if touch then 10 else 12)
	note.LayoutOrder = 3
	note.TextXAlignment = Enum.TextXAlignment.Right

	-- The row of blocks, between EXIT and the action, their feet on the
	-- bottom line.
	local x0 = M + exitW + (if touch then 10 else 14)
	local x1 = room.X - M - actionW - (if touch then 10 else 14)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Items"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = Color3.new(1, 1, 1)
	scroll.ScrollBarImageTransparency = 0.8
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.X
	scroll.CanvasSize = UDim2.new()
	scroll.Active = true
	scroll.Position = UDim2.fromOffset(x0, room.Y - M - shelfH + 8)
	scroll.Size = UDim2.fromOffset(math.max(x1 - x0, 0), shelfH)
	scroll.Parent = root
	Kit.pad(scroll, 3, 6, 8, 3)
	local rowList = Kit.list(scroll, false, gap)
	rowList.VerticalAlignment = Enum.VerticalAlignment.Top
	local m: Parts.BoxMetrics = if touch
		then { name = 11, word = 10, swatch = 54, rows = false, inline = false, block = shelfBlock, backdrop = "shade" }
		else { name = PC.name, word = PC.word, swatch = PC.swatch, rows = false, inline = false, block = shelfBlock, backdrop = "shade", band = true }
	type Placed = { e: Types.Entry, box: Parts.Box }
	local boxes: { Placed } = {}

	-- The item picked over the action, the action in the corner.
	local footH = if touch then 22 else 28
	local foot = Parts.footLine(root, footH, if touch then 13 else 16)
	foot.root.AnchorPoint = Vector2.new(1, 1)
	foot.root.Position = UDim2.fromOffset(room.X - M, room.Y - M - actionH - 6)
	foot.root.Size = UDim2.fromOffset(actionW, footH)
	local action = Parts.action(root, ctx, actionW, actionH, if touch then 17 else 21)
	action.root.AnchorPoint = Vector2.new(1, 1)
	action.root.Position = UDim2.fromOffset(room.X - M, room.Y - M)

	local subs: Parts.Picker? = nil
	local heading: Frame? = nil

	local function fill()
		local sp, hd = subs, heading
		if sp then
			sp.root:Destroy()
		end
		if hd then
			hd:Destroy()
		end
		subs, heading = nil, nil
		local x = ctx.extra()
		extra.Visible = x ~= nil
		extra.Text = if x == "rev" then "REV" elseif x == "shop" then "SHOP PLATES" else ""
		local defs = ctx.views()
		if #defs > 1 then
			subs = Parts.slants(subHolder, ctx, defs, subH, if touch then 10 else 12, 4, nil)
		else
			for _, d in ctx.tabs do
				if d.id == ctx.tab() then
					heading = Parts.heading(subHolder, d, if touch then 17 else 21)
				end
			end
		end
		for _, b in boxes do
			b.box.root:Destroy()
		end
		table.clear(boxes)
		for i, e in ctx.entries() do
			local box = Parts.box(scroll, e, m)
			box.root.LayoutOrder = i
			box.root.Size = UDim2.fromOffset(shelfBlock, shelfBlock)
			ctx.tap(box.root, scroll, function()
				ctx.act.entry(e)
			end, box.press)
			local peek = ctx.peek
			if peek then
				box.hover = function(over: boolean)
					peek(if over then e else nil)
				end
			end
			table.insert(boxes, { e = e, box = box })
		end
		scroll.CanvasPosition = Vector2.zero
	end

	local function refresh()
		rail.set(ctx.tab())
		local sp = subs
		if sp then
			sp.set(ctx.view())
		end
		local n = ctx.note()
		note.Visible = n ~= nil
		note.Text = n or ""
		for _, b in boxes do
			b.box.paint(ctx.stateOf(b.e))
		end
		local f = ctx.foot()
		action.set(f)
		foot.set(f)
		carName.Text = ctx.carName()
	end

	-- The car's room, over the row and between the words and the corner.
	local stageTop = M + titleSize + 4 + nameH + (if touch then 6 else 10)
	local stage = Kit.frame(root, "Stage")
	stage.Position = UDim2.fromOffset(cx, stageTop)
	stage.Size = UDim2.fromOffset(math.max(room.X - M - cx, 0), math.max(room.Y - shelfH - tail - stageTop, 0))
	local pieces: Parts.Pieces = {
		room = room,
		scale = Parts.scaleFor(touch, ctx.screen),
		left = { shadeL, rail.root, exit },
		right = { side, action.root, revSlot },
		top = { head },
		bottom = { shadeB, scroll },
		content = { stage, head },
	}
	return {
		root = root,
		stage = stage,
		revSlot = revSlot,
		fill = fill,
		refresh = refresh,
		pop = function(key: string)
			for _, b in boxes do
				if b.e.key == key then
					b.box.pop()
				end
			end
		end,
		destroy = function()
			root:Destroy()
		end,
		intro = function(switch: boolean)
			Parts.intro(pieces, switch)
		end,
		outro = function(): number
			return Parts.outro(pieces)
		end,
	}
end

return Showcase
