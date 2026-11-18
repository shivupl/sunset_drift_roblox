--!strict
-- The DEALERSHIP as a showroom: what is drawn over the garage's view while
-- it is open as the dealership (client Dealer, GarageView's "dealer" mode).
-- The owner's picks of 2026-11-13, concepts dealer_F_turntable and
-- dealer_J_inside ("ok implement these 2 ontop of current dealership
-- options"): the car for sale stands on the turntable in three dimensions
-- and is turned by dragging it, where the car menu's list shows a painting.
-- Two layouts, one screen:
--   floor (F)   a slanted pane on the right: the car's name, its drive, its
--               price and BUY. Under the pane a strip of the cars for sale
--               that runs off the right. Under the car an arc with a grip.
--   inside (J)  the pane is tall: OUTSIDE and INSIDE at its head, a picture
--               window under them showing the other of the two (the cabin
--               from the driver's seat while you stand outside), then the
--               name, the price and BUY. The strip is under the car.
-- The arc follows the turntable's near rim as the eye sees it (GarageView.
-- rim), its grip where the car's nose points; a drag that starts on it turns
-- the car as a drag on the car does (it lets the touch through), and a
-- chevron at each end turns it a step. Nothing here is a sentence: the arc
-- is the hint.
-- The top row is every screen's (Chrome): the title, which is the way back,
-- and the cash. BUY is the one orange action; buying is behind the same
-- confirm sheet as everywhere (the controller's).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local CarCard = require(Components:WaitForChild("CarCard"))
local TabBar = require(Components:WaitForChild("TabBar"))
local CurrencyChip = require(Components:WaitForChild("CurrencyChip"))

local Dealer = {}

export type Look = "floor" | "inside"
export type Car = { id: string, name: string, drive: string, price: number, image: string? }
export type Model = {
	look: Look,
	-- The LAYOUT chip's word ("1/3").
	lookWord: string,
	touch: boolean,
	-- Where Roblox's own row of buttons ends, AbsolutePosition's pixels
	-- (TopBar.rowLeft): the title stands beside them.
	rowLeft: number?,
	cars: { Car },
	picked: () -> string,
	cash: () -> number,
	-- Has the picked car a cabin to look at, and is the eye in it now.
	cabin: () -> (boolean, boolean),
	-- GarageView's: the nose across the screen, and the turntable's rim.
	noseSide: () -> number,
	rim: (out: number) -> (Vector2?, Vector2?, Vector2?),
	pick: (id: string) -> (),
	buy: () -> (),
	back: () -> (),
	layout: () -> (),
	turn: (dir: number) -> (),
	setCabin: (on: boolean) -> (),
	-- Draws the pane's picture window (inside); called again by `paint`.
	window: ((into: Frame) -> ())?,
}
export type View = {
	root: Frame,
	scale: number,
	-- The pick, the prices and the cash again.
	paint: () -> (),
	destroy: () -> (),
}

-- Measured off the concepts (1584 x 672; the room under the top row 560
-- tall), as shares of the room under the row unless said.
--   pane      its left edge and width, of the room's width, its top and its
--             height; `bleed`: reference pixels it runs past the room's
--             right edge (F's is cut by the screen's, as drawn)
--   strip     the cars' strip: where it starts and ends across the room
--             (of its width) and its top and height
--   pad       from the pane's slanted side or its top to what stands on it,
--             of the pane's height
-- F, of the pane's height: the name's size, the chip's and the price's, the
-- action's height; of its width: the action's width.
-- J, of the pane's height: the tabs' height, the window's.
local K = {
	floor = {
		pane = { x = 0.63, w = 0.37, y = 0.02, h = 0.6, bleed = 70 },
		strip = { x0 = 0.5, x1 = 1, y = 0.68, h = 0.3 },
		pad = 0.09,
		name = 0.23,
		chip = 0.13,
		price = 0.16,
		actionH = 0.235,
		actionW = 0.52,
	},
	inside = {
		pane = { x = 0.645, w = 0.345, y = 0, h = 1, bleed = 0 },
		strip = { x0 = 0, x1 = 0.635, y = 0.7, h = 0.28 },
		pad = 0.04,
		tabs = 0.115,
		window = 0.33,
		name = 0.105,
		chip = 0.07,
		price = 0.085,
		actionH = 0.14,
		actionW = 0.74,
	},
}
-- How see-through (0 solid): the pane at its top and its foot, its outline,
-- the gold hairline on its top edge and under the top row.
local GLASS = { pane = 0.12, paneFoot = 0.3, edge = 0.7, rim = 0.25 }
-- The arc under the car.
--   out       it follows a circle this many times the turntable's radius
--   span      how much of that circle's seen width it takes, about its middle
--   pieces    straight pieces it is drawn in; thick: its line, reference pixels
--   grip      the grip's size; reach: how far along the arc's half it goes
--   chevron   a chevron's glyph size and its target (a finger's)
--   clear     how see-through its ends are (its middle is solid)
local ARC = { out = 1.32, span = 0.72, pieces = 28, thick = 2, grip = 15, reach = 0.86, chevron = 24, target = 44, clear = 0.75 }
-- A card in the strip: its width for its height (the car menu's), the gap
-- between two cards' slanted sides, and the sizes it may be on each device.
local CARD = { aspect = 285 / 150, gap = 6, phone = { min = 78, max = 112 }, pc = { min = 110, max = 170 } }
local MARGIN = { phone = 12, pc = 28 }
-- The LAYOUT chip (the car menu's own).
local CHIP = { w = 84, h = 34, label = 9, word = 15 }
-- A finger's smallest target for the tabs and the action.
local MIN = { phone = 44, pc = 40 }

local function wide(text: string, font: Font, size: number): number
	local ask = Instance.new("GetTextBoundsParams")
	ask.Text = text
	ask.Font = font
	ask.Size = size
	ask.Width = 4000
	local ok, bounds = pcall(function(): Vector2
		return TextService:GetTextBoundsAsync(ask)
	end)
	return if ok then bounds.X else #text * size * 0.5
end

function Dealer.build(gui: ScreenGui, model: Model): View
	local touch = model.touch
	local k = K[model.look]
	local s, room = Theme.fit(touch, gui.AbsoluteSize)
	local margin = if touch then MARGIN.phone else MARGIN.pc
	local least = if touch then MIN.phone else MIN.pc
	local cream = Theme.color.text:Lerp(Theme.color.gold, 0.4)

	local root = Make.frame(gui, "Dealer")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	local alive = true

	------------------------------------------------------------------
	-- The top row: the title (the way back) beside Roblox's buttons, the
	-- cash, a gold hairline under them.
	------------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (margin + math.floor(rowH / 2))
	local titleX = margin
	if up and model.rowLeft then
		titleX = math.max((model.rowLeft - gui.AbsolutePosition.X) / s, 0)
	end
	local title = Chrome.title(root, {
		key = "cars.dealer",
		height = rowH,
		rtl = false,
		onBack = model.back,
	})
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromOffset(titleX, middle)
	local cash = Chrome.cash(root, touch, false, room.X, middle)
	cash.set(model.cash(), true)
	local bodyY = if up then 6 else margin + rowH + 8
	local bodyH = room.Y - bodyY - margin
	local line = Make.frame(root, "RowLine", Theme.color.gold, 0)
	line.Position = UDim2.fromOffset(0, bodyY - 3)
	line.Size = UDim2.fromOffset(room.X, 1)
	local lineFade = Instance.new("UIGradient")
	lineFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, GLASS.rim),
		NumberSequenceKeypoint.new(0.85, GLASS.rim),
		NumberSequenceKeypoint.new(1, 1),
	})
	lineFade.Parent = line

	-- LAYOUT: the next of the dealership's looks, while the owner chooses.
	local swap = Instance.new("TextButton")
	swap.Name = "Layout"
	swap.AutoButtonColor = false
	swap.BackgroundColor3 = Theme.color.block
	swap.BackgroundTransparency = Theme.alpha.block
	swap.BorderSizePixel = 0
	swap.Text = ""
	swap.Position = UDim2.fromOffset(margin, bodyY + 8)
	swap.Size = UDim2.fromOffset(CHIP.w, CHIP.h)
	Make.corner(swap, Theme.radius.sm)
	Make.stroke(swap, Theme.color.line, Theme.stroke.hair, 0.2)
	Make.solid(swap)
	swap.Parent = root
	local swapLabel = Make.text(swap, "Label", Loc.t("garage.layout", nil, "LAYOUT"), Theme.type.label, Theme.color.textDim)
	swapLabel.TextSize = CHIP.label
	swapLabel.Size = UDim2.new(1, 0, 0.42, 0)
	swapLabel.Position = UDim2.fromScale(0, 0.1)
	swapLabel.TextXAlignment = Enum.TextXAlignment.Center
	local swapWord = Make.text(swap, "Word", model.lookWord, Theme.type.title)
	swapWord.TextSize = CHIP.word
	swapWord.Size = UDim2.new(1, 0, 0.5, 0)
	swapWord.Position = UDim2.fromScale(0, 0.44)
	swapWord.TextXAlignment = Enum.TextXAlignment.Center
	swap.Activated:Connect(model.layout)

	------------------------------------------------------------------
	-- The pane.
	------------------------------------------------------------------
	local H = math.floor(bodyH * k.pane.h)
	local lean = Make.lean(H)
	local W = math.floor(room.X * k.pane.w) + k.pane.bleed
	local X = math.floor(room.X * k.pane.x)
	local top = bodyY + math.floor(bodyH * k.pane.y)
	-- What stands on it keeps inside the room, whatever the pane runs past.
	local inRoom = W - k.pane.bleed
	local function nearX(y: number): number
		return lean * (1 - y / H)
	end
	local function farX(y: number): number
		return math.min(W - lean * (y / H), inRoom)
	end
	local pane = Make.frame(root, "Pane")
	pane.Position = UDim2.fromOffset(X, top)
	pane.Size = UDim2.fromOffset(W, H)
	local glass = Make.panel(pane, "Glass", H, Theme.color.panel, GLASS.pane)
	glass.Size = UDim2.fromScale(1, 1)
	Make.solid(glass)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new(0, (GLASS.paneFoot - GLASS.pane) / (1 - GLASS.pane))
	fall.Parent = glass
	local edge = Make.panel(pane, "Edge", H, Theme.color.text, GLASS.edge, true)
	edge.Size = UDim2.fromScale(1, 1)
	local rim = Make.frame(pane, "Rim", Theme.color.gold, GLASS.rim)
	rim.Position = UDim2.fromOffset(lean + 6, 0)
	rim.Size = UDim2.fromOffset(W - lean - 12, 1)
	if not Motion.calm() then
		Motion.arrive(pane, Vector2.new(60, 0))
	end
	local pad = math.max(8, math.floor(H * k.pad))

	-- A row on the pane: where it starts and how wide it is, clear of the
	-- pane's slanted sides for the row's whole height.
	local function row(y: number, h: number): (number, number)
		local x0 = math.ceil(nearX(y)) + pad
		return x0, math.floor(farX(y + h)) - pad - x0
	end

	local y = pad
	-- J: OUTSIDE and INSIDE, and the picture window.
	local tabs: TabBar.Bar? = nil
	local window: Frame? = nil
	if model.look == "inside" then
		local tabH = math.max(math.floor(H * K.inside.tabs), least - 6)
		local x0, w = row(y, tabH)
		local bar = TabBar.new(pane, {
			vertical = false,
			width = math.floor((w - 4) / 2),
			height = tabH,
			gap = 4,
			slant = true,
			onPick = function(id: string)
				model.setCabin(id == "inside")
			end,
		})
		bar.root.Position = UDim2.fromOffset(x0, y)
		bar.set({
			{ id = "outside", label = "OUTSIDE" },
			{ id = "inside", label = "INSIDE" },
		})
		tabs = bar
		y += tabH + math.floor(pad * 0.7)
		local winH = math.floor(H * K.inside.window)
		local wx, ww = row(y, winH)
		local frame = Make.frame(pane, "Window", Color3.fromHex("#0E0A14"), 0)
		frame.Position = UDim2.fromOffset(wx, y)
		frame.Size = UDim2.fromOffset(ww, winH)
		frame.ClipsDescendants = true
		Make.corner(frame, Theme.radius.md)
		Make.stroke(frame, Theme.color.text, 1, GLASS.edge)
		window = frame
		-- A tap on it goes to what it shows.
		local go = Instance.new("TextButton")
		go.Name = "Go"
		go.BackgroundTransparency = 1
		go.Text = ""
		go.Size = UDim2.fromScale(1, 1)
		go.ZIndex = 5
		go.Parent = frame
		go.Activated:Connect(function()
			local has, inside = model.cabin()
			if has then
				model.setCabin(not inside)
			end
		end)
		y += winH + math.floor(pad * 0.8)
	end

	-- The name, as large as its row takes; the drive beside or under it.
	local nameSize = math.floor(H * k.name)
	local nx, nw = row(y, nameSize + 4)
	local name = Make.text(pane, "Name", "", Theme.type.hero, cream)
	name.Position = UDim2.fromOffset(nx, y)
	name.Size = UDim2.fromOffset(nw, nameSize + 4)
	name.TextTruncate = Enum.TextTruncate.None
	y += nameSize + 4 + math.floor(pad * 0.35)
	local chipH = math.max(math.floor(H * k.chip), 18)
	local cx = row(y, chipH)
	local chip = Make.slant(pane, "Drive", chipH, Theme.color.block, Theme.alpha.block)
	chip.Position = UDim2.fromOffset(cx, y)
	local chipWords = Make.text(chip, "Words", "", Theme.type.label, cream)
	chipWords.TextSize = math.floor(chipH * 0.62)
	chipWords.Size = UDim2.fromScale(1, 1)
	chipWords.TextXAlignment = Enum.TextXAlignment.Center

	-- The action at the pane's foot, the price over it, both to the right.
	local actionH = math.max(math.floor(H * k.actionH), least)
	local actionY = H - pad - actionH
	local ax, aw = row(actionY, actionH)
	local actionW = math.min(aw, math.max(math.floor(inRoom * k.actionW), 150))
	local action = Button.new(pane, {
		text = "",
		kind = "primary",
		width = actionW,
		height = actionH,
		style = { font = Theme.type.button.font, size = math.floor(actionH * 0.46) },
		sound = "",
		onActivated = model.buy,
	})
	action.root.Name = "Buy"
	action.root.Position = UDim2.fromOffset(ax + aw - actionW, actionY)
	local priceSize = math.floor(H * k.price)
	local priceY = actionY - priceSize - math.floor(pad * 0.6)
	local px, pw = row(priceY, priceSize)
	local price = CurrencyChip.new(pane, priceSize + 6)
	price.root.Name = "Price"
	price.root.AnchorPoint = Vector2.new(1, 0)
	price.root.Position = UDim2.fromOffset(px + pw, priceY - 3)
	-- (The chip's own block is the cash's; here the number stands bare.)
	local priceBack = price.root:FindFirstChild("Back")
	if priceBack and priceBack:IsA("ImageLabel") then
		priceBack.ImageTransparency = 1
	end

	------------------------------------------------------------------
	-- The strip: the cars for sale.
	------------------------------------------------------------------
	local stripY = bodyY + math.floor(bodyH * k.strip.y)
	local sizes = if touch then CARD.phone else CARD.pc
	local cardH = math.clamp(math.floor(bodyH * k.strip.h) - 6, sizes.min, sizes.max)
	local cardW = math.floor(cardH * CARD.aspect)
	local stripX = math.floor(room.X * k.strip.x0) + (if k.strip.x0 == 0 then margin else 0)
	-- (To the room's edge and, where the strip runs off the screen, past it
	-- as far as the pane does.)
	local stripW = math.floor(room.X * k.strip.x1) - stripX + (if k.strip.x1 == 1 then k.pane.bleed else -6)
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Strip"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.ScrollBarThickness = 0
	strip.ScrollingDirection = Enum.ScrollingDirection.X
	strip.AutomaticCanvasSize = Enum.AutomaticSize.X
	strip.CanvasSize = UDim2.new()
	strip.Position = UDim2.fromOffset(stripX, stripY)
	strip.Size = UDim2.fromOffset(stripW, cardH + 8)
	Make.solid(strip)
	strip.Parent = root
	local cardsRow = Make.frame(strip, "Cards")
	cardsRow.AutomaticSize = Enum.AutomaticSize.X
	cardsRow.Position = UDim2.fromOffset(2, 4)
	cardsRow.Size = UDim2.fromOffset(0, cardH)
	-- Slanted, a card overlaps the next by its lean less the gap.
	local list = Make.list(cardsRow, false, 0)
	list.Padding = UDim.new(0, -(Make.lean(cardH) - CARD.gap))
	type Shown = { car: Car, card: CarCard.Card }
	local shown: { Shown } = {}
	for i, car in model.cars do
		local card = CarCard.new(cardsRow, {
			width = cardW,
			height = cardH,
			name = car.name,
			image = car.image,
			invert = true,
		})
		card.root.Name = "Car_" .. car.id
		card.root.LayoutOrder = i
		table.insert(shown, { car = car, card = card })
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.AutoButtonColor = false
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = 6
		hit.Parent = card.root
		hit.MouseButton1Down:Connect(function()
			card.press(true)
		end)
		hit.MouseButton1Up:Connect(function()
			card.press(false)
		end)
		hit.MouseLeave:Connect(function()
			card.press(false)
		end)
		hit.Activated:Connect(function()
			model.pick(car.id)
		end)
	end

	------------------------------------------------------------------
	-- The arc under the car, its grip and its chevrons.
	------------------------------------------------------------------
	local arc = Make.frame(root, "Arc")
	arc.Size = UDim2.fromScale(1, 1)
	-- A drag that starts on it turns the car (GarageView lets it through).
	arc:SetAttribute("PassThrough", true)
	local pieces: { Frame } = {}
	for i = 1, ARC.pieces do
		local piece = Make.frame(arc, "Piece", Theme.color.gold, 0)
		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		-- Solid in the middle, clearing toward the ends.
		local t = math.abs((i - 0.5) / ARC.pieces * 2 - 1)
		piece.BackgroundTransparency = ARC.clear * t * t
		piece:SetAttribute("PassThrough", true)
		pieces[i] = piece
	end
	local grip = Make.frame(arc, "Grip", Theme.color.text, 0)
	grip.AnchorPoint = Vector2.new(0.5, 0.5)
	grip.Size = UDim2.fromOffset(ARC.grip, ARC.grip)
	grip.ZIndex = 2
	grip:SetAttribute("PassThrough", true)
	Make.corner(grip, ARC.grip)
	Make.stroke(grip, Theme.color.gold, 1.5, 0)
	local chevrons: { TextButton } = {}
	for n = 1, 2 do
		local b = Instance.new("TextButton")
		b.Name = if n == 1 then "TurnLeft" else "TurnRight"
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Size = UDim2.fromOffset(ARC.target, ARC.target)
		b.Text = ""
		b.Parent = arc
		-- Drawn, two strokes: the font's own chevron is a hair at this size.
		local dir = if n == 1 then -1 else 1
		for _, tilt in { -1, 1 } do
			local stroke = Make.frame(b, "Stroke", cream, 0)
			stroke.AnchorPoint = Vector2.new(0.5, 0.5)
			stroke.Position = UDim2.new(0.5, 0, 0.5, tilt * ARC.chevron * 0.17)
			stroke.Size = UDim2.fromOffset(ARC.chevron * 0.55, 3)
			stroke.Rotation = -dir * tilt * 40
			Make.corner(stroke, 2)
		end
		b.Activated:Connect(function()
			model.turn(if n == 1 then -1 else 1)
		end)
		chevrons[n] = b
	end
	-- The parabola through the rim's three seen points, in the root's pixels:
	-- p(u) for u from -1 (left) to 1 (right).
	local lastKey = ""
	local a0, a1, a2 = Vector2.zero, Vector2.zero, Vector2.zero
	local function at(u: number): Vector2
		-- Through a0 at -1, a1 at 0, a2 at 1.
		return a1 + (a2 - a0) * (u / 2) + ((a0 + a2) / 2 - a1) * (u * u)
	end
	local function layArc(): boolean
		local l, n, r = model.rim(ARC.out)
		if not l or not n or not r then
			return false
		end
		local origin = root.AbsolutePosition
		local scale = root.AbsoluteSize.X / room.X
		local key = `{math.floor(l.X)}|{math.floor(n.Y)}|{math.floor(r.X)}`
		if key == lastKey then
			return true
		end
		lastKey = key
		a0, a1, a2 = (l - origin) / scale, (n - origin) / scale, (r - origin) / scale
		for i = 1, ARC.pieces do
			local u0 = ((i - 1) / ARC.pieces * 2 - 1) * ARC.span
			local u1 = (i / ARC.pieces * 2 - 1) * ARC.span
			local p0, p1 = at(u0), at(u1)
			local d = p1 - p0
			local piece = pieces[i]
			piece.Position = UDim2.fromOffset((p0.X + p1.X) / 2, (p0.Y + p1.Y) / 2)
			piece.Size = UDim2.fromOffset(d.Magnitude + 1, ARC.thick)
			piece.Rotation = math.deg(math.atan2(d.Y, d.X))
		end
		for n2, b in chevrons do
			local e = at((if n2 == 1 then -1 else 1) * (ARC.span + 0.09))
			b.Position = UDim2.fromOffset(e.X, e.Y)
		end
		return true
	end
	local stepping = RunService.RenderStepped:Connect(function()
		if not alive then
			return
		end
		local ok = layArc()
		arc.Visible = ok
		if ok then
			local g = at(model.noseSide() * ARC.span * ARC.reach)
			grip.Position = UDim2.fromOffset(g.X, g.Y)
		end
	end)

	------------------------------------------------------------------
	-- Painted again: the pick, the price, the cash, the cabin.
	------------------------------------------------------------------
	local wasCash = model.cash()
	local function paint()
		local id = model.picked()
		local car: Car? = nil
		for _, e in shown do
			local on = e.car.id == id
			if on then
				car = e.car
			end
			e.card.set({ picked = on, word = Make.money(e.car.price), wordKind = "price", owned = false })
		end
		local nowCash = model.cash()
		cash.set(nowCash, nowCash == wasCash)
		wasCash = nowCash
		local has, inside = model.cabin()
		local bar = tabs
		if bar then
			bar.pick(if inside then "inside" else "outside", true)
			bar.root.Visible = has
		end
		local win = window
		if win then
			win.Visible = has
			local draw = model.window
			if has and draw then
				draw(win)
			end
		end
		if not car then
			name.Text = ""
			chip.Visible = false
			price.root.Visible = false
			action.setText("")
			action.setEnabled(false)
			return
		end
		local words = string.upper(car.name)
		name.Text = words
		-- As large as the pane's height asks, or as lets the name fit its row.
		local font = Theme.type.hero.font
		local across = wide(words, font, nameSize)
		name.TextSize = if across > nw then math.max(12, math.floor(nameSize * nw / across)) else nameSize
		chip.Visible = true
		chipWords.Text = car.drive
		chip.Size = UDim2.fromOffset(math.ceil(wide(car.drive, Theme.type.label.font, chipWords.TextSize)) + 2 * Make.lean(chipH) + 14, chipH)
		price.root.Visible = true
		price.set(car.price, true)
		action.setText(`BUY {Make.money(car.price)}`)
		action.setEnabled(true)
	end
	paint()

	return {
		root = root,
		scale = s,
		paint = paint,
		destroy = function()
			alive = false
			stepping:Disconnect()
			root:Destroy()
		end,
	}
end

return Dealer
