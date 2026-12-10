--!strict
-- The DEALERSHIP as the other menus are now (the owner, 2026-12-10: "work on
-- the UI for the dealership - make sure it matches a) the cars needs etc
-- with game context and b) the other UIs for the other pages. add a buy rent
-- and test drive option"). The car for sale stands on the showroom's
-- platform in three dimensions (GarageView's "dealer" mode) and is turned by
-- dragging it; over it, in the store's, the garage's and MY CARS' dress:
--
--   top     the name bare in the top row beside Roblox's buttons (the daily
--           case's), the cash in the corner (Chrome); LAYOUT and ROOM under
--           the name while the owner chooses
--   panel   at the right, the store's dusk panel: the car's name; what it is
--           in this game (its drive, which sets its drift modes, and SEDAN or
--           SUV); its price in gold, and what is short when the cash is; at
--           its foot RENT (light) and TEST DRIVE (dark) side by side over BUY
--           (the one orange action), raised and round as MY CARS' are.
--           Rented, the two read DRIVE and +30 MIN (more time), and the
--           rental's clock is a chip beside the drive
--   strip   the cars for sale along the foot, MY CARS' cards, right of BACK
--   BACK    the light raised block at the bottom left (Chrome.back), its
--           foot level with the strip's
--
-- No small descriptive lines: names, prices, states and the reason BUY
-- cannot be done (UI_SYSTEM.md "No small lines").
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local CarCard = require(Components:WaitForChild("CarCard"))
local Panel = require(Components:WaitForChild("Panel"))
local Borrowed = require(UI.Parent:WaitForChild("Borrowed"))

local DealerLot = {}

export type Car = {
	id: string,
	name: string,
	drive: string, -- RWD | FWD | AWD
	body: string, -- SEDAN | SUV
	price: number,
	rent: number,
	image: string?,
}
-- What the car picked is to you now: seconds left on a rental of it, and
-- seconds before it may be test driven again.
export type Status = { rentLeft: number?, againIn: number? }
export type Model = {
	lookWord: string,
	roomWord: string,
	touch: boolean,
	rowLeft: number?,
	cars: { Car },
	picked: () -> string,
	cash: () -> number,
	status: (id: string) -> Status,
	rentMinutes: number,
	pick: (id: string) -> (),
	buy: () -> (),
	rent: () -> (),
	testDrive: () -> (),
	drive: () -> (),
	back: () -> (),
	layout: () -> (),
	room: () -> string,
}
export type View = {
	root: Frame,
	scale: number,
	paint: () -> (),
	destroy: () -> (),
}

-- Reference pixels, a phone's and a PC's.
--   margin      from the room's edges
--   name        the top row's name (the daily case's size)
--   panelW      the panel's width as a share of the room's, and its least
--               and most
--   pad         inside the panel
--   carName     the car's name on the panel, at most
--   chip        a chip's height (drive, body, the rental's clock)
--   price       the price's size
--   buyH, pairH BUY's height, and RENT's and TEST DRIVE's (a finger's on a
--               phone); `gap` between them
--   card        the strip's cards: height as a share of the room under the
--               top row, least and most
local M = {
	phone = {
		margin = 12,
		name = 24,
		panelW = { share = 0.37, least = 252, most = 300 },
		pad = 12,
		carName = 32,
		chip = 22,
		price = 24,
		buyH = 48,
		pairH = 44,
		gap = 8,
		card = { share = 0.25, least = 72, most = 92 },
	},
	pc = {
		margin = 24,
		name = 30,
		panelW = { share = 0.3, least = 330, most = 420 },
		pad = 18,
		carName = 44,
		chip = 28,
		price = 32,
		buyH = 60,
		pairH = 50,
		gap = 10,
		card = { share = 0.2, least = 100, most = 150 },
	},
}
-- A card's width for its height (MY CARS'), and the gap between two
-- cards' slanted sides.
local CARD = { aspect = 285 / 150, gap = 6 }
-- LAYOUT and ROOM, while the owner chooses (the old screen's chips).
local CHIP = { w = 84, h = 34, label = 9, word = 15 }

function DealerLot.build(gui: ScreenGui, model: Model): View
	local touch = model.touch
	local m = if touch then M.phone else M.pc
	local s, room = Theme.fit(touch, gui.AbsoluteSize)
	local cream = Theme.color.text

	local root = Make.frame(gui, "Dealer")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	------------------------------------------------------------------
	-- The top row: the name bare beside Roblox's buttons, the cash.
	------------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (m.margin + math.floor(rowH / 2))
	local nameX = m.margin
	if up and model.rowLeft then
		nameX = math.max((model.rowLeft - gui.AbsolutePosition.X) / s, m.margin)
	end
	local head = Make.text(root, "Head", Loc.t("cars.dealer", nil, "DEALERSHIP"), Theme.type.title, cream)
	head.TextSize = m.name
	head.TextStrokeTransparency = 0.6
	head.TextTruncate = Enum.TextTruncate.None
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Position = UDim2.fromOffset(nameX, middle)
	head.Size = UDim2.fromOffset(0, rowH)
	local cash = Chrome.cash(root, touch, false, room.X, middle)
	cash.set(model.cash(), true)
	local bodyY = if up then 6 else m.margin + rowH + 8

	-- LAYOUT and ROOM under the name.
	local function chip(name: string, label: string, word: string, y: number, onTap: (TextLabel) -> ()): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.BorderSizePixel = 0
		b.Text = ""
		b.Position = UDim2.fromOffset(m.margin, y)
		b.Size = UDim2.fromOffset(CHIP.w, CHIP.h)
		Make.corner(b, Theme.radius.sm)
		Make.stroke(b, Theme.color.line, Theme.stroke.hair, 0.2)
		Make.solid(b)
		b.Parent = root
		local l = Make.text(b, "Label", label, Theme.type.label, Theme.color.textDim)
		l.TextSize = CHIP.label
		l.Size = UDim2.new(1, 0, 0.42, 0)
		l.Position = UDim2.fromScale(0, 0.1)
		l.TextXAlignment = Enum.TextXAlignment.Center
		local w = Make.text(b, "Word", word, Theme.type.title)
		w.TextSize = CHIP.word
		w.Size = UDim2.new(1, 0, 0.5, 0)
		w.Position = UDim2.fromScale(0, 0.44)
		w.TextXAlignment = Enum.TextXAlignment.Center
		b.Activated:Connect(function()
			onTap(w)
		end)
		return b
	end
	chip("Layout", Loc.t("garage.layout", nil, "LAYOUT"), model.lookWord, bodyY + 8, function()
		model.layout()
	end)
	chip("Room", Loc.t("dealer.room", nil, "ROOM"), model.roomWord, bodyY + 8 + CHIP.h + 6, function(w: TextLabel)
		w.Text = model.room()
	end)

	------------------------------------------------------------------
	-- The strip along the foot, right of BACK, and BACK.
	------------------------------------------------------------------
	local cardH = math.clamp(math.floor((room.Y - bodyY) * m.card.share), m.card.least, m.card.most)
	local cardW = math.floor(cardH * CARD.aspect)
	local foot = room.Y - m.margin
	local stripTop = foot - cardH - 4
	local stripX = Chrome.backRight(touch) + m.gap
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Strip"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.ScrollBarThickness = 0
	strip.ScrollingDirection = Enum.ScrollingDirection.X
	strip.AutomaticCanvasSize = Enum.AutomaticSize.X
	strip.CanvasSize = UDim2.new()
	strip.Position = UDim2.fromOffset(stripX, stripTop - 4)
	strip.Size = UDim2.fromOffset(room.X - stripX, cardH + 8)
	Make.solid(strip)
	strip.Parent = root
	local cardsRow = Make.frame(strip, "Cards")
	cardsRow.AutomaticSize = Enum.AutomaticSize.X
	cardsRow.Position = UDim2.fromOffset(2, 4)
	cardsRow.Size = UDim2.fromOffset(0, cardH)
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
	Chrome.back(root, "cars.dealer", touch, false, room, foot, model.back)

	------------------------------------------------------------------
	-- The panel.
	------------------------------------------------------------------
	local panelW = math.clamp(math.floor(room.X * m.panelW.share), m.panelW.least, m.panelW.most)
	local panelTop = bodyY + 4
	local panelH = stripTop - m.gap - panelTop
	local panel = Panel.new(root, "Panel")
	panel.Position = UDim2.fromOffset(room.X - m.margin - panelW, panelTop)
	panel.Size = UDim2.fromOffset(panelW, panelH)
	if not Motion.calm() then
		Motion.arrive(panel, Vector2.new(40, 0))
	end
	local innerW = panelW - 2 * m.pad
	local y = m.pad

	local carName = Make.text(panel, "CarName", "", Theme.type.hero, cream)
	carName.Position = UDim2.fromOffset(m.pad, y)
	carName.Size = UDim2.fromOffset(innerW, m.carName)
	carName.TextScaled = true
	carName.TextTruncate = Enum.TextTruncate.None
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = m.carName
	cap.MinTextSize = 14
	cap.Parent = carName
	y += m.carName + 6

	-- The chips: a slanted dark block as wide as its words.
	local chips = Make.frame(panel, "Chips")
	chips.Position = UDim2.fromOffset(m.pad, y)
	chips.Size = UDim2.fromOffset(innerW, m.chip)
	Make.list(chips, false, 2)
	local chipLean = Make.lean(m.chip)
	local function newChip(name: string, order: number, ink: Color3): (Frame, TextLabel)
		local c = Make.frame(chips, name)
		c.LayoutOrder = order
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, m.chip)
		local back = Make.slant(c, "Back", m.chip, Theme.color.block, 0, true)
		back.Size = UDim2.fromScale(1, 1)
		local t = Make.text(c, "Words", "", Theme.type.label, ink)
		t.TextSize = math.floor(m.chip * 0.62)
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, m.chip)
		t.TextTruncate = Enum.TextTruncate.None
		Make.pad(t, 0, chipLean + 7, 0, chipLean + 7)
		return c, t
	end
	local _, driveText = newChip("Drive", 1, cream)
	local _, bodyText = newChip("Body", 2, cream)
	local rentChip, rentText = newChip("Rented", 3, Theme.color.gold)
	y += m.chip + 8

	-- The price: the coin and the number in gold; what is short beside it.
	local priceRow = Make.frame(panel, "Price")
	priceRow.Position = UDim2.fromOffset(m.pad, y)
	priceRow.Size = UDim2.fromOffset(innerW, m.price)
	local priceList = Make.list(priceRow, false, 6)
	priceList.VerticalAlignment = Enum.VerticalAlignment.Center
	local coin = Make.image(priceRow, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(math.floor(m.price * 0.8), math.floor(m.price * 0.8))
	local priceText = Make.text(priceRow, "Number", "", Theme.type.numberBig, Theme.color.gold)
	priceText.LayoutOrder = 2
	priceText.TextSize = m.price
	priceText.AutomaticSize = Enum.AutomaticSize.X
	priceText.Size = UDim2.fromOffset(0, m.price)
	priceText.TextTruncate = Enum.TextTruncate.None
	local short = Make.text(priceRow, "Short", "", Theme.type.label, Theme.color.error)
	short.LayoutOrder = 3
	short.TextSize = math.floor(m.price * 0.55)
	short.AutomaticSize = Enum.AutomaticSize.X
	short.Size = UDim2.fromOffset(0, m.price)
	short.TextTruncate = Enum.TextTruncate.None

	-- The actions at the panel's foot: the pair over BUY.
	local lift = Theme.raisedLift
	local buyY = panelH - m.pad - m.buyH
	local pairY = buyY - m.gap - m.pairH
	local pairW = math.floor((innerW - m.gap) / 2)
	local function style(h: number): Theme.TextStyle
		return { font = Theme.type.button.font, size = math.floor(h * 0.42) }
	end
	local second = Button.new(panel, {
		text = "",
		kind = "light",
		width = pairW,
		height = m.pairH - lift,
		style = style(m.pairH),
		round = true,
		raised = true,
		onActivated = function()
			if model.status(model.picked()).rentLeft then
				model.drive()
			else
				model.rent()
			end
		end,
	})
	second.root.Name = "Rent"
	second.root.Position = UDim2.fromOffset(m.pad, pairY + lift)
	local third = Button.new(panel, {
		text = "",
		kind = "block",
		width = pairW,
		height = m.pairH - lift,
		style = style(m.pairH),
		round = true,
		raised = true,
		tone = Theme.raised.block,
		onActivated = function()
			if model.status(model.picked()).rentLeft then
				model.rent()
			else
				model.testDrive()
			end
		end,
	})
	third.root.Name = "TestDrive"
	third.root.Position = UDim2.fromOffset(m.pad + innerW - pairW, pairY + lift)
	local buy = Button.new(panel, {
		text = "",
		kind = "primary",
		width = innerW,
		height = m.buyH - lift,
		style = style(m.buyH),
		sound = "",
		round = true,
		raised = true,
		onActivated = model.buy,
	})
	buy.root.Name = "Buy"
	buy.root.Position = UDim2.fromOffset(m.pad, buyY + lift)

	------------------------------------------------------------------
	-- Painted again: the pick, its state, the clocks, the cash.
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
			local st = model.status(e.car.id)
			e.card.set({
				picked = on,
				word = if st.rentLeft then "RENTED" else Make.money(e.car.price),
				wordKind = if st.rentLeft then "use" else "price",
				owned = false,
			})
		end
		local nowCash = model.cash()
		cash.set(nowCash, nowCash == wasCash)
		wasCash = nowCash
		local any = car ~= nil
		chips.Visible = any
		priceRow.Visible = any
		for _, b in { buy, second, third } do
			b.root.Visible = any
		end
		if not car then
			carName.Text = ""
			return
		end
		carName.Text = string.upper(car.name)
		driveText.Text = car.drive
		bodyText.Text = car.body
		local st = model.status(car.id)
		rentChip.Visible = st.rentLeft ~= nil
		if st.rentLeft then
			rentText.Text = `RENTED {Borrowed.clock(st.rentLeft)}`
		end
		priceText.Text = Make.money(car.price)
		local need = car.price - nowCash
		short.Text = if need > 0 then `NEED {Make.money(need)} MORE` else ""
		buy.setText(`BUY {Make.money(car.price)}`)
		if st.rentLeft then
			second.setText(Loc.t("dealer.drive", nil, "DRIVE"))
			second.setEnabled(true)
			third.setText(`+{model.rentMinutes} MIN  {Make.money(car.rent)}`)
			third.setEnabled(true)
		else
			second.setText(`{Loc.t("dealer.rent", nil, "RENT")} {Make.money(car.rent)}`)
			second.setEnabled(true)
			if st.againIn then
				third.setText(`AGAIN IN {Borrowed.clock(st.againIn)}`)
				third.setEnabled(false)
			else
				third.setText(Loc.t("dealer.test", nil, "TEST DRIVE"))
				third.setEnabled(true)
			end
		end
	end
	paint()

	-- The clocks tick once a second.
	local acc = 0
	local tick = RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc >= 1 then
			acc = 0
			paint()
		end
	end)

	return {
		root = root,
		scale = s,
		paint = paint,
		destroy = function()
			tick:Disconnect()
			root:Destroy()
		end,
	}
end

return DealerLot
