--!strict
-- MY CARS as a showroom: the owner's pick of 2026-12-10, of the car menu the
-- game had on branch ui-polish (SHOWROOM on a phone, picture 38 of the page
-- of every earlier version): "implement this one but just have the buttons
-- colors asthetic etc match the rest of my game currently also remove the
-- stat bars". That menu's arrangement in this theme's pieces:
--
--   near panel  the car picked: its name, its drive and the star along the
--               top; the car, painted, in a dark box with what it is to you
--               (IN USE, OWNED) in the box's top corner and CUSTOMIZE in its
--               far foot corner; one big action (DRIVE THIS, RESPAWN) across
--               the panel's foot. No weight or length bars.
--   far panel   the filters (ALL RWD FWD AWD ★) along the top, with the way
--               to the dealership beside them, raised in gold, where that
--               menu had its search box; under them every car on a card
--               (Components/CarCard), two across on a phone and three on a
--               PC, scrolling down.
--
-- The game shows behind, dimmed. The top row (the title's block, which is the
-- way back, and the cash) is Chrome's, as on every screen.
--
-- Built by UI/Screens/Cars while `CarsLook` names "showroom", which is the
-- first look and what an unset attribute draws. Mirrored in a right-to-left
-- language, but for the top, which keeps to Roblox's buttons.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Store = require(script.Parent:WaitForChild("Store"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local CarCard = require(Components:WaitForChild("CarCard"))
local Panel = require(Components:WaitForChild("Panel"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local CarsShowroom = {}

-- What UI/Screens/Cars hands over: the key of the entry that is not a car
-- (the way to the dealership), this look's place among the looks and the way
-- to the next (the LAYOUT chip, while the owner compares them), and how far
-- the screen runs past the menu's room on the left, the top, the right and
-- the foot, real pixels.
export type Opts = {
	plus: string,
	at: number,
	of: number,
	next: () -> (),
	beyond: { number },
	-- Which of the versions below (a `CarsLook` id); nil: the first.
	version: string?,
}

-- The versions the owner is choosing between, each a `CarsLook` id. Of the
-- first build (full size, the strip's slanted cards; `showroomWide` now),
-- 2026-12-10: "looks not bad just a) reduce the size, b make the shapes
-- different", and of four drawings that leaned and cut the panels: "no not
-- leaning your doing too much just have it be like the same shape and all as
-- the concept green one just a bit softer with the raised buttons etc". So
-- the picture's shapes: straight rounded panels, and upright rounded cards
-- with the name in the top corner, the star in the other and the drive word
-- on a pill in the foot corner; this game's colours and raised buttons.
--   place   "settings" (the owner, of the first three, 2026-12-10: "size
--           wise make it like settings kind of not too big not too small but
--           proportionate. back button elsewhere (top left or bottom)"): on
--           a phone the panels stand where Settings' do, from the store's
--           tabs' top to its page's foot, in the middle of the room, clear
--           of BACK, which is the light raised block at the bottom left as
--           on Settings and the store (Chrome.back); the screen's name is in
--           the top row where BACK was. "row": BACK in the top row, the
--           panels `size` of the room under it.
--   size    the two panels' share of the room under the top row, on a phone
--           (a PC keeps the whole room, as the store does); where the place
--           is "settings", only where there is no store page to stand by
--   zoom    how much of that is everything drawn smaller (the rest is less
--           room): 1 keeps every word and button its size
--   cards   "plain", the picture's upright card; "slant", the strip's
--   cols    cards across on a phone
--   aspect  a card's width for its height
--   panel, card, box  corner radii: the panels, a card, the car's box
--   dusk    a plain card's top washed with the sunset's rose
--   glass   the panels see-through, the road showing in them
export type Version = {
	place: "settings" | "row",
	size: number,
	zoom: number,
	cards: "plain" | "slant",
	cols: number,
	aspect: number,
	panel: number,
	card: number,
	box: number,
	dusk: boolean,
	glass: boolean,
}
CarsShowroom.versions = {
	-- The picture's shapes as they are.
	showroom = { place = "settings", size = 0.86, zoom = 0.92, cards = "plain", cols = 2, aspect = 2.2, panel = 14, card = 10, box = 10, dusk = false, glass = false },
	-- Softer: rounder corners, see-through panels, the cards' tops in dusk.
	showroomSoft = { place = "settings", size = 0.86, zoom = 0.92, cards = "plain", cols = 2, aspect = 2.2, panel = 22, card = 16, box = 16, dusk = true, glass = true },
	-- Everything drawn a step smaller, three cards across.
	showroomSmall = { place = "settings", size = 0.76, zoom = 0.86, cards = "plain", cols = 3, aspect = 1.9, panel = 18, card = 12, box = 12, dusk = false, glass = false },
	-- The first build.
	showroomWide = { place = "row", size = 1, zoom = 1, cards = "slant", cols = 2, aspect = 2, panel = 14, card = 10, box = 10, dusk = false, glass = false },
} :: { [string]: Version }

-- The arrangement. The builder's numbers, read off the picture; not yet seen
-- by the owner.
--   left, leftMin, leftMax  the near panel's width: its share of the room
--                           between the margins, and the least and most
--   carFoot                 the line the car's lowest tyre stands on, down
--                           the box
--   carW                    the car's width, of the box's, at most
--   carAspect               a painted car's width for its height, at most:
--                           the car is narrowed until its roof is in the box
--   customW                 CUSTOMIZE's width, of the box's
--   word                    a small raised button's words, of its height
--                           (at 0.44 DEALERSHIP stood 12 px high on a phone)
--   gap, rowGap             between two cards' slanted sides, and two rows
local S = {
	left = 0.36,
	leftMin = 270,
	leftMax = 460,
	carFoot = 0.7,
	carW = 0.9,
	carAspect = 1.75,
	customW = 0.5,
	word = 0.52,
	gap = 8,
	rowGap = 8,
}
-- The top band's shade behind the top row, at its top (it falls to nothing).
local BAND = 0.5
local SCENE_FADE = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
-- The LAYOUT chip, at the far end of the filters' row.
local CHIP = { w = 48, label = 9, word = 15 }
-- The screen's name in the top row (Settings': 24 px, its Arabic 0.72 of
-- that and 1.2 for the script), and the least gap between BACK's right edge
-- and the panels (Settings').
local HEAD = { name = 24, arabic = 0.72 * 1.2 }
local BACK_CLEAR = 14
local FILTER_NARROW = 48
-- Round a card in the grid: room for its outline.
local CARD_INSET = 3

type Metrics = {
	margin: number,
	foot: number, -- under the panels
	top: number,
	gap: number,
	pad: number, -- inside a panel
	cols: number, -- cards across
	head: number, -- the name's row, and the star's box
	name: number, -- the name's size, at most
	chip: number, -- a chip's height
	action: number, -- the big action's height
	custom: number, -- CUSTOMIZE's
	customMin: number, -- its least and most width
	customMax: number,
	filter: number, -- a filter's height and width
	filterW: number,
	dealerW: number, -- DEALERSHIP's width, at most
}
local PHONE: Metrics = {
	margin = 12,
	foot = 8,
	top = 6,
	gap = 8,
	pad = 10,
	cols = 2,
	head = 40,
	name = 30,
	chip = 26,
	action = 50,
	custom = 40,
	customMin = 124,
	customMax = 160,
	filter = 40,
	filterW = 58,
	dealerW = 172,
}
local PC: Metrics = {
	margin = 28,
	foot = 28,
	top = 8,
	gap = 12,
	pad = 14,
	cols = 3,
	head = 40,
	name = 38,
	chip = 28,
	action = 60,
	custom = 40,
	customMin = 150,
	customMax = 200,
	filter = 38,
	filterW = 74,
	dealerW = 210,
}

-- The picture's card: an upright rounded block, the name in its top near
-- corner, a starred car's star in the far one, the car in the middle, its
-- drive word on a pill in the far foot corner, and in the near one IN USE
-- with its tick for the car you are in, or a price. The picked one stands in
-- a gold outline. CarCard's interface, so the grid treats both alike.
-- Shares of the card's height.
-- The car stands a little to the far side (`photoX`, of the width), clear of
-- IN USE in the near foot corner (centred, its bumper stood under the words).
local P = { pad = 0.09, name = 0.2, photoX = 0.57, photoY = 0.56, photoH = 0.62, photoW = 0.56, pill = 0.21, word = 0.16, lift = 0.1 }
local ROSE = Color3.fromRGB(128, 52, 86)
local function plainCard(parent: Instance?, w: number, h: number, e: Types.Entry, rtl: boolean, v: Version): CarCard.Card
	local function px(share: number): number
		return math.floor(h * share + 0.5)
	end
	local pad = math.max(6, px(P.pad))
	local root = Make.frame(parent, "CarCard")
	root.Size = UDim2.fromOffset(w, h)
	local scale = Make.scale(root)
	local back = Make.frame(root, "Back", Color3.new(1, 1, 1), 0)
	back.Size = UDim2.fromScale(1, 1)
	Make.corner(back, v.card)
	local wash = Instance.new("UIGradient")
	wash.Rotation = 90
	wash.Parent = back
	local edge = Make.stroke(back, Theme.color.line, Theme.stroke.hair, 0.2)

	if e.image then
		local photo = Make.image(root, "Photo", e.image)
		photo.ScaleType = Enum.ScaleType.Fit
		photo.AnchorPoint = Vector2.new(0.5, 0.5)
		photo.Position = UDim2.fromOffset(math.floor(w * (if rtl then 1 - P.photoX else P.photoX)), px(P.photoY))
		photo.Size = UDim2.fromOffset(math.floor(w * P.photoW), px(P.photoH))
		photo.ZIndex = 2
	end

	local nameS = math.max(12, px(P.name))
	local starS = nameS + 2
	local nameW = w - 2 * pad - starS - 4
	local name = Make.text(root, "Name", string.upper(e.name), Theme.type.title)
	name.Position = UDim2.fromOffset(if rtl then w - pad - nameW else pad, pad - 1)
	name.Size = UDim2.fromOffset(nameW, nameS + 2)
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	name.TextScaled = true
	name.ZIndex = 3
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = nameS
	cap.MinTextSize = 9
	cap.Parent = name

	local star = Make.text(root, "Star", "★", Theme.type.title, Theme.color.gold)
	star.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
	star.Position = UDim2.fromOffset(if rtl then pad else w - pad, pad - 1)
	star.Size = UDim2.fromOffset(starS, starS)
	star.TextSize = nameS
	star.TextXAlignment = Enum.TextXAlignment.Center
	star.TextTruncate = Enum.TextTruncate.None
	star.ZIndex = 3

	-- The drive word's pill.
	local pillH = math.max(14, px(P.pill))
	if e.chip and e.chip ~= "" then
		local pill = Make.frame(root, "Drive", Theme.color.ground, 0.15)
		pill.AnchorPoint = Vector2.new(if rtl then 0 else 1, 1)
		pill.Position = UDim2.fromOffset(if rtl then pad else w - pad, h - pad)
		pill.AutomaticSize = Enum.AutomaticSize.X
		pill.Size = UDim2.fromOffset(0, pillH)
		pill.ZIndex = 3
		Make.corner(pill, Theme.radius.pill)
		Make.stroke(pill, Theme.color.text, Theme.stroke.hair, 0.35)
		local side = math.floor(pillH * 0.45)
		Make.pad(pill, 0, side, 0, side)
		local t = Make.text(pill, "Text", e.chip, Theme.type.label)
		t.TextSize = math.floor(pillH * 0.6)
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, pillH)
		t.TextTruncate = Enum.TextTruncate.None
	end

	-- The near foot corner: IN USE and its tick, or a price and the coin.
	local wordS = math.max(10, px(P.word))
	local mark = Make.frame(root, "Mark")
	mark.AnchorPoint = Vector2.new(if rtl then 1 else 0, 1)
	mark.Position = UDim2.fromOffset(if rtl then w - pad else pad, h - pad)
	mark.AutomaticSize = Enum.AutomaticSize.X
	mark.Size = UDim2.fromOffset(0, pillH)
	mark.ZIndex = 3
	Make.list(mark, false, 4, rtl).VerticalAlignment = Enum.VerticalAlignment.Center
	local disc = Make.frame(mark, "Tick", Theme.color.owned, 0)
	disc.LayoutOrder = 1
	disc.Size = UDim2.fromOffset(wordS + 2, wordS + 2)
	Make.corner(disc, Theme.radius.pill)
	local tick = Make.text(disc, "Mark", "✓", Theme.type.title, Theme.color.ink)
	tick.TextSize = math.floor(wordS * 0.8)
	tick.Size = UDim2.fromScale(1, 1)
	tick.TextXAlignment = Enum.TextXAlignment.Center
	tick.TextTruncate = Enum.TextTruncate.None
	local coin = Make.image(mark, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(wordS, wordS)
	local word = Make.text(mark, "Word", "", Theme.type.label)
	word.LayoutOrder = 2
	word.TextSize = wordS
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, pillH)
	word.TextTruncate = Enum.TextTruncate.None

	local focused = false
	local last: CarCard.State? = nil
	local function paint()
		local st = last
		if not st then
			return
		end
		local ground = if st.picked then Theme.color.block:Lerp(Theme.color.text, P.lift) else Theme.color.block
		wash.Color = if v.dusk
			then ColorSequence.new({
				ColorSequenceKeypoint.new(0, ROSE:Lerp(ground, 0.3)),
				ColorSequenceKeypoint.new(0.62, ground),
				ColorSequenceKeypoint.new(1, ground),
			})
			else ColorSequence.new(ground:Lerp(Theme.color.text, 0.05), ground)
		edge.Color = if focused then Theme.color.text elseif st.picked then Theme.color.gold else Theme.color.line
		edge.Thickness = if st.picked or focused then Theme.stroke.picked else Theme.stroke.hair
		edge.Transparency = if st.picked or focused then 0 else 0.2
		star.Visible = st.starred == true
		local use, priced = st.wordKind == "use", st.wordKind == "price"
		mark.Visible = use or priced
		disc.Visible = use
		coin.Visible = priced
		word.Text = if use or priced then st.word else ""
		word.TextColor3 = if priced then Theme.color.gold else Theme.color.owned
	end

	return {
		root = root,
		set = function(st: CarCard.State)
			last = st
			paint()
		end,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
		pop = function()
			if Motion.calm() then
				return
			end
			scale.Scale = Theme.pressScale
			Motion.play(scale, Theme.motion.pop, { Scale = 1 })
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

function CarsShowroom.build(gui: ScreenGui, ctx: Types.Ctx, opts: Opts): Types.View
	local touch = ctx.touch
	local v: Version = CarsShowroom.versions[opts.version or ""] or CarsShowroom.versions.showroom
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()
	local lift = Theme.raisedLift

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	-- Everything but the scene: it goes out as one (outro).
	local ui = Make.frame(root, "UI")
	ui.Size = UDim2.fromScale(1, 1)
	ui.ZIndex = 2

	----------------------------------------------------------------
	-- The top: the title and the cash, level with Roblox's buttons.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local bodyY = m.top
	local rowX = ctx.rowX
	local onRow = false
	local middle = m.top + math.floor(rowH / 2)
	local titleX = m.margin
	local up = Chrome.rowMiddle(gui, s)
	if up and rowX then
		-- Beside Roblox's buttons, which keep to the left in every language.
		onRow = true
		middle = up
		titleX = math.max(rowX / s, 0)
	else
		-- No top bar over this gui: a row of the screen's own.
		bodyY = m.top + rowH + m.gap
	end
	-- Placed as Settings is: beside the store's lines, where a phone has them.
	local storeTop: number? = nil
	local storeFoot: number? = nil
	local backH: number? = nil
	if v.place == "settings" and touch and onRow then
		local at = Store.place(gui, ctx, s, room)
		if at.joined then
			storeTop = math.floor(Store.tabsTop(at) + 0.5)
			storeFoot, backH = Store.backLine(at)
		end
	end
	local function leave()
		if ctx.busy() then
			return
		end
		if ctx.back and ctx.back() then
			return
		end
		ctx.act.leave()
	end
	local titleKey = (if ctx.titleKey then ctx.titleKey() else nil) or "cars.title"
	local title: GuiObject
	if storeFoot then
		-- The screen's name in the top row, as Settings has its own; BACK at
		-- the bottom left, its foot level with the panels'.
		local head = Make.frame(ui, "Head")
		head.AutomaticSize = Enum.AutomaticSize.X
		head.Size = UDim2.fromOffset(0, rowH)
		Make.list(head, false, 12)
		local en, ar = Loc.both(titleKey)
		for i, word in { en, ar } do
			local t = Make.text(head, if i == 1 then "English" else "Arabic", word, Theme.type.title)
			t.TextSize = if i == 1 then HEAD.name else math.floor(HEAD.name * HEAD.arabic)
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.fromOffset(0, rowH)
			t.TextTruncate = Enum.TextTruncate.None
			t.TextStrokeTransparency = 0.6
			t.LayoutOrder = i
		end
		title = head
		Chrome.back(ui, "cars.title", touch, false, room, storeFoot, leave, backH)
	else
		title = Chrome.title(ui, {
			key = titleKey,
			height = rowH,
			rtl = rtl and not onRow,
			onBack = leave,
		})
	end
	local titleRight = rtl and not onRow
	title.AnchorPoint = Vector2.new(if titleRight then 1 else 0, 0.5)
	title.Position = UDim2.fromOffset(if titleRight then room.X - titleX else titleX, middle)
	local cash = Chrome.cash(ui, touch, rtl and not onRow, room.X, middle)

	-- The shade behind the top row, falling to nothing.
	local leftIn, topIn, rightIn = opts.beyond[1] / s, opts.beyond[2] / s, opts.beyond[3] / s
	local scene = Make.frame(root, "Scene")
	scene.Size = UDim2.fromScale(1, 1)
	scene.ZIndex = 1
	local band = Make.frame(scene, "TopBand", Theme.color.ground, 0)
	band.Position = UDim2.fromOffset(math.floor(-leftIn) - 2, math.floor(-topIn) - 2)
	band.Size = UDim2.fromOffset(math.ceil(room.X + leftIn + rightIn) + 4, math.ceil(topIn) + 2 + bodyY)
	local bandFall = Instance.new("UIGradient")
	bandFall.Rotation = 90
	bandFall.Transparency = NumberSequence.new(BAND, 1)
	bandFall.Parent = band

	----------------------------------------------------------------
	-- The two panels.
	----------------------------------------------------------------
	-- On a phone they take `size` of the room under the top row, in its
	-- middle, drawn `zoom` smaller.
	local size = if touch then v.size else 1
	local zoom = if touch then v.zoom else 1
	local availW = room.X - 2 * m.margin
	local availH = room.Y - bodyY - m.foot
	local usable = math.floor(availW * size / zoom)
	local bodyH = math.floor(availH * size / zoom)
	local midX, midY = m.margin + math.floor(availW / 2), bodyY + math.floor(availH / 2)
	if storeTop and storeFoot then
		-- Settings' place: between the store's lines, about the room's middle,
		-- its near edge BACK_CLEAR past BACK.
		local wide = 2 * (room.X / 2 - Chrome.backRight(touch) - BACK_CLEAR)
		usable = math.floor(math.min(availW, wide) / zoom)
		bodyH = math.floor((storeFoot - storeTop) / zoom + 0.5)
		midX, midY = math.floor(room.X / 2), math.floor((storeTop + storeFoot) / 2 + 0.5)
	end
	local body = Make.frame(ui, "Body")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromOffset(midX, midY)
	body.Size = UDim2.fromOffset(usable, bodyH)
	Make.scale(body).Scale = zoom
	local leftW = math.clamp(math.floor(usable * S.left), S.leftMin, S.leftMax)
	local rightW = usable - leftW - m.gap
	local leftX = if rtl then usable - leftW else 0
	local rightX = if rtl then 0 else leftW + m.gap
	local pad = m.pad

	local picked = Panel.new(body, "Picked", { radius = v.panel, glass = v.glass })
	picked.Position = UDim2.fromOffset(leftX, 0)
	picked.Size = UDim2.fromOffset(leftW, bodyH)
	local lot = Panel.new(body, "Lot", { radius = v.panel, glass = v.glass })
	lot.Position = UDim2.fromOffset(rightX, 0)
	lot.Size = UDim2.fromOffset(rightW, bodyH)

	----------------------------------------------------------------
	-- The near panel's top: the name, its drive, the star.
	----------------------------------------------------------------
	local chipH = m.chip
	local chipLean = Make.lean(chipH)
	-- A chip: a slanted block as wide as what it says.
	local function chip(parent: Instance, chipName: string): (Frame, ImageLabel, TextLabel, ImageLabel)
		local c = Make.frame(parent, chipName)
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, chipH)
		local back = Make.slant(c, "Back", chipH, Theme.color.block, 0, true)
		back.Size = UDim2.fromScale(1, 1)
		local row = Make.frame(c, "Row")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, chipH)
		Make.pad(row, 0, chipLean + 7, 0, chipLean + 5)
		Make.list(row, false, 5)
		local coin = Make.image(row, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(math.floor(chipH * 0.62), math.floor(chipH * 0.62))
		coin.Visible = false
		local text = Make.text(row, "Text", "", Theme.type.label)
		text.LayoutOrder = 2
		text.TextSize = math.floor(chipH * 0.62)
		text.AutomaticSize = Enum.AutomaticSize.X
		text.Size = UDim2.fromOffset(0, chipH)
		text.TextTruncate = Enum.TextTruncate.None
		return c, back, text, coin
	end

	local headH = m.head
	local headMid = pad + math.floor(headH / 2)
	-- The star: a dark box at the far end, a finger high.
	local starBox = Make.frame(picked, "Star", Theme.color.block, 0)
	starBox.Position = UDim2.fromOffset(if rtl then pad else leftW - pad - headH, pad)
	starBox.Size = UDim2.fromOffset(headH, headH)
	Make.corner(starBox, v.box)
	Make.stroke(starBox, Theme.color.line, Theme.stroke.hair, 0.2)
	local star = Instance.new("TextButton")
	star.Name = "Tap"
	star.AutoButtonColor = false
	star.BackgroundTransparency = 1
	star.Text = "☆"
	star.FontFace = Theme.type.title.font
	star.TextSize = math.floor(headH * 0.56)
	star.Size = UDim2.fromScale(1, 1)
	star.Parent = starBox
	star.Activated:Connect(function()
		local f = ctx.act.star
		if f and not ctx.busy() then
			f()
		end
	end)
	Hover.watch(star, function(over: boolean)
		star.TextTransparency = if over then 0 else 0.1
	end)
	-- The drive word, on the star's near side.
	local drive, _, driveText = chip(picked, "Drive")
	drive.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0.5)
	drive.Position = UDim2.fromOffset(if rtl then pad + headH + 6 else leftW - pad - headH - 6, headMid)
	-- The name has what they leave (a drive word is three letters).
	local driveRoom = math.floor(chipH * 2.5)
	local nameW = leftW - 2 * pad - headH - 6 - driveRoom - 6
	local name = Make.text(picked, "Name", "", Theme.type.hero)
	name.Position = UDim2.fromOffset(if rtl then leftW - pad - nameW else pad, pad)
	name.Size = UDim2.fromOffset(nameW, headH)
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	-- A long name (Krown Vik Fleet) shrinks to its room.
	name.TextScaled = true
	local nameCap = Instance.new("UITextSizeConstraint")
	nameCap.MaxTextSize = m.name
	nameCap.MinTextSize = 14
	nameCap.Parent = name

	----------------------------------------------------------------
	-- The action across the panel's foot, and the car's box between.
	----------------------------------------------------------------
	local actionH = m.action
	local actionW = leftW - 2 * pad
	-- Raised, a button's face stands its lift over its box.
	local actionY = bodyH - pad - actionH
	local action = Button.new(picked, {
		text = "",
		kind = "primary",
		width = actionW,
		height = actionH,
		style = { font = Theme.type.button.font, size = math.floor(actionH * 0.44) },
		sound = "",
		round = true,
		raised = true,
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(pad, actionY)

	local boxY = pad + headH + m.gap
	local boxW = leftW - 2 * pad
	local boxH = actionY - lift - m.gap - boxY
	local box = Make.frame(picked, "CarBox", Theme.color.block, 0)
	box.Position = UDim2.fromOffset(pad, boxY)
	box.Size = UDim2.fromOffset(boxW, boxH)
	-- A car coming in rolls from the box's side, not over the panel.
	box.ClipsDescendants = true
	Make.corner(box, v.box)
	Make.stroke(box, Theme.color.line, Theme.stroke.hair, 0.2)

	-- The car's room: as wide as a car stands, its foot the line the lowest
	-- tyre is on (Menu/Cars draws the painted car into it).
	local carFoot = math.floor(boxH * S.carFoot)
	local carW = math.min(math.floor(boxW * S.carW), math.floor((carFoot - 8) * S.carAspect))
	local stage = Make.frame(box, "Stage")
	stage.AnchorPoint = Vector2.new(0.5, 1)
	stage.Position = UDim2.fromOffset(math.floor(boxW / 2), carFoot)
	stage.Size = UDim2.fromOffset(carW, carFoot - 4)
	stage.ZIndex = 2

	-- What the car is to you, in the box's top near corner.
	local state, stateBack, stateText, stateCoin = chip(box, "State")
	state.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	state.Position = UDim2.fromOffset(if rtl then boxW - 8 else 8, 8)
	state.ZIndex = 3

	-- CUSTOMIZE, in the box's far foot corner.
	local custom: Button.Button? = nil
	local go = ctx.act.customize
	if go then
		local w = math.clamp(math.floor(boxW * S.customW), m.customMin, m.customMax)
		local h = m.custom - lift
		local b = Button.new(box, {
			text = Loc.t("cars.customize"),
			kind = "light",
			width = w,
			height = h,
			style = { font = Theme.type.button.font, size = math.floor(h * S.word) },
			round = true,
			raised = true,
			onActivated = function()
				if not ctx.busy() then
					go()
				end
			end,
		})
		b.root.Name = "Customize"
		b.root.ZIndex = 4
		b.root.Position = UDim2.fromOffset(if rtl then 8 else boxW - 8 - w, boxH - 8 - h)
		custom = b
	end

	----------------------------------------------------------------
	-- The far panel's top: the filters, DEALERSHIP, the LAYOUT chip.
	----------------------------------------------------------------
	local filterH = m.filter
	local filters = TabBar.new(lot, {
		vertical = false,
		slant = true,
		round = true,
		-- Narrower beside BACK's room, so DEALERSHIP keeps its words (at 58
		-- it had 73 px of a phone's 750 while the LAYOUT chip stands by it).
		width = if storeFoot then FILTER_NARROW else m.filterW,
		height = filterH,
		gap = -(Make.lean(filterH) - 3),
		style = { font = Theme.type.label.font, size = math.floor(filterH * 0.46) },
		rtl = rtl,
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
	local filtersW = filters.root.Size.X.Offset
	filters.root.Position = UDim2.fromOffset(if rtl then rightW - pad - filtersW else pad, pad)

	-- LAYOUT: to the next look, while the owner chooses between them. It only
	-- says which; the CARS page hears the attribute and builds the screen
	-- again (Menu/Cars).
	local swap = Instance.new("TextButton")
	swap.Name = "Layout"
	swap.AutoButtonColor = false
	swap.BackgroundColor3 = Theme.color.block
	swap.BackgroundTransparency = Theme.alpha.block
	swap.BorderSizePixel = 0
	swap.Text = ""
	swap.Position = UDim2.fromOffset(if rtl then pad else rightW - pad - CHIP.w, pad)
	swap.Size = UDim2.fromOffset(CHIP.w, filterH)
	Make.corner(swap, Theme.radius.sm)
	Make.stroke(swap, Theme.color.line, Theme.stroke.hair, 0.2)
	swap.Parent = lot
	local swapLabel = Make.text(swap, "Label", Loc.t("garage.layout", nil, "LAYOUT"), Theme.type.label, Theme.color.textDim)
	swapLabel.TextSize = CHIP.label
	swapLabel.Size = UDim2.new(1, 0, 0.42, 0)
	swapLabel.Position = UDim2.fromScale(0, 0.1)
	swapLabel.TextXAlignment = Enum.TextXAlignment.Center
	local swapWord = Make.text(swap, "Word", `{opts.at}/{opts.of}`, Theme.type.title)
	swapWord.TextSize = CHIP.word
	swapWord.Size = UDim2.new(1, 0, 0.5, 0)
	swapWord.Position = UDim2.fromScale(0, 0.44)
	swapWord.TextXAlignment = Enum.TextXAlignment.Center
	swap.Activated:Connect(function()
		if not ctx.busy() then
			opts.next()
		end
	end)

	-- The way to the dealership: the + entry's tap, raised in gold, in what
	-- the filters and the chip leave of the row.
	local function dealerOn(): boolean
		for _, e in ctx.entries() do
			if e.key == opts.plus then
				return true
			end
		end
		return false
	end
	local dealerW = math.max(math.min(m.dealerW, rightW - 2 * pad - filtersW - CHIP.w - 2 * m.gap), 96)
	local dealerH = filterH - lift
	local dealer = Button.new(lot, {
		text = "+  " .. Loc.t("cars.dealer", nil, "DEALERSHIP"),
		kind = "light",
		width = dealerW,
		height = dealerH,
		style = { font = Theme.type.button.font, size = math.floor(dealerH * S.word) },
		round = true,
		raised = true,
		tone = Theme.raised.gold,
		onActivated = function()
			if ctx.busy() then
				return
			end
			for _, e in ctx.entries() do
				if e.key == opts.plus then
					ctx.act.entry(e)
					return
				end
			end
		end,
	})
	dealer.root.Name = "Dealer"
	dealer.root.Position = UDim2.fromOffset(
		if rtl then pad + CHIP.w + m.gap else rightW - pad - CHIP.w - m.gap - dealerW,
		pad + lift
	)
	dealer.root.Visible = dealerOn()

	----------------------------------------------------------------
	-- The grid: every car, in rows.
	----------------------------------------------------------------
	local gridY = pad + filterH + m.gap
	local gridW = rightW - 2 * pad
	local gridH = bodyH - gridY - pad
	local plain = v.cards == "plain"
	local cols = if touch then v.cols else m.cols
	local span = gridW - 2 * CARD_INSET
	local cardH = math.floor(span / cols / v.aspect)
	local cardLean = Make.lean(cardH)
	-- Slanted sides nest: each card starts under the last one's lean. Widened
	-- until the row fills the grid.
	local cardGap = if plain then S.gap else S.gap - cardLean
	local cardW = math.floor((span - (cols - 1) * cardGap) / cols)

	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Grid"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.Position = UDim2.fromOffset(pad, gridY)
	grid.Size = UDim2.fromOffset(gridW, gridH)
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	-- No bar (at 0 thick a hairline still drew, seen 2026-11-12): the row
	-- cut by the panel's foot says there is more.
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageTransparency = 1
	grid.Parent = lot
	local cards = Make.frame(grid, "Cards")
	cards.AutomaticSize = Enum.AutomaticSize.Y
	cards.Size = UDim2.fromOffset(gridW, 0)
	Make.list(cards, true, S.rowGap)
	Make.pad(cards, CARD_INSET, 0, CARD_INSET, 0)
	local function newRow(at: number): Frame
		local r = Make.frame(cards, "Row" .. at)
		r.LayoutOrder = at
		r.Size = UDim2.fromOffset(gridW, cardH)
		Make.list(r, false, cardGap, rtl).VerticalAlignment = Enum.VerticalAlignment.Top
		Make.pad(r, 0, CARD_INSET, 0, CARD_INSET)
		return r
	end
	local note = Make.text(lot, "Note", "", Theme.type.body, Theme.color.text)
	note.Position = UDim2.fromOffset(pad, gridY + math.floor(cardH / 2) - 10)
	note.Size = UDim2.fromOffset(gridW, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: CarCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	-- The picked car last brought into sight, so a repaint does not pull the
	-- grid back from where a finger left it.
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
		grid.CanvasPosition = Vector2.zero
		local n = 0
		local row: Frame? = nil
		for i, e in ctx.entries() do
			-- The dealership has its button.
			if e.key == opts.plus then
				continue
			end
			n += 1
			if (n - 1) % cols == 0 then
				row = newRow(math.ceil(n / cols))
			end
			local card = if plain
				then plainCard(row, cardW, cardH, e, rtl, v)
				else CarCard.new(row, {
					width = cardW,
					height = cardH,
					name = e.name,
					image = e.image,
					rtl = rtl,
					dusk = true,
					round = true,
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

	-- Scrolls the grid until the card's row is in sight.
	local function reveal(item: Shown, instant: boolean?)
		local c = item.card.root
		local y = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
		local h = c.AbsoluteSize.Y
		local inset = CARD_INSET * s * zoom
		local pos = grid.CanvasPosition.Y
		local to: number? = nil
		if y - inset < pos then
			to = math.max(y - inset, 0)
		elseif y + h + inset > pos + grid.AbsoluteSize.Y then
			to = y + h + inset - grid.AbsoluteSize.Y
		end
		if to then
			if instant then
				grid.CanvasPosition = Vector2.new(0, to)
			else
				Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, to) })
			end
		end
	end

	local function refresh()
		filters.pick(ctx.view())
		local n = ctx.note()
		note.Text = n or ""
		note.Visible = n ~= nil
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
				owned = st.kind ~= "price",
				starred = st.starred,
			})
			if st.chosen then
				chosen = item
			end
		end
		if chosen and sighted ~= chosen.entry.key then
			-- Once the rows have laid out: the car you are in may be under the
			-- panel's foot.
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
		local d = ctx.carDrive()
		drive.Visible = has and d ~= ""
		driveText.Text = d
		local starred = if ctx.starred then ctx.starred() else nil
		starBox.Visible = has and starred ~= nil
		star.Text = if starred then "★" else "☆"
		star.TextColor3 = if starred then Theme.color.gold else Theme.color.text

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
		if a == "buy" then
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
			-- Its price, with the coin, on a dark chip.
			state.Visible = has
			stateBack.ImageColor3 = Theme.color.block
			stateCoin.Visible = true
			stateText.Text = Make.money(f.price)
			stateText.TextColor3 = Theme.color.gold
		else
			action.setEnabled(a == "drive")
			action.setText(f.label or Loc.t("action.drive"))
			-- Yours: IN USE on a light chip for the one you are in, OWNED with
			-- its tick on a dark one.
			local info = if ctx.info then ctx.info() else nil
			local owned = info ~= nil and string.sub(info, 1, 3) == "✓"
			state.Visible = has and info ~= nil
			stateCoin.Visible = false
			stateText.Text = info or ""
			stateBack.ImageColor3 = if owned then Theme.color.panelHi else Theme.color.text
			stateText.TextColor3 = if owned then Theme.color.owned else Theme.color.ink
		end
		local c = custom
		if c then
			c.root.Visible = has
		end
		dealer.root.Visible = dealerOn()
	end

	local function bandTo(on: boolean, instant: boolean)
		local goal = { BackgroundTransparency = if on then 0 else 1 }
		if instant or Motion.calm() then
			band.BackgroundTransparency = goal.BackgroundTransparency
		else
			TweenService:Create(band, SCENE_FADE, goal):Play()
		end
	end

	local function intro(switch: boolean)
		if switch then
			Motion.arrive(grid, Vector2.new(0, Theme.slide * 0.5))
			return
		end
		-- Each panel from the side it stands at; the title down from the top.
		bandTo(false, true)
		bandTo(true, false)
		local side = if rtl then -Theme.slide else Theme.slide
		Motion.arrive(title, Vector2.new(0, -Theme.slide))
		Motion.arrive(picked, Vector2.new(-side, 0))
		Motion.arrive(lot, Vector2.new(side, 0))
	end

	local function outro(): number
		if Motion.calm() then
			return 0
		end
		-- The pieces fade as one, in a group that reaches up over the top row
		-- (the title and the cash stand above the gui's own top).
		local over = math.ceil(topIn)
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
		bandTo(false, false)
		return math.max(Theme.motion.fade.seconds, SCENE_FADE.Time)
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
		-- A PC's arrow keys walk the rows.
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
		outro = outro,
	}
end

return CarsShowroom
