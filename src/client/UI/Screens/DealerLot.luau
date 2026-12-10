--!strict
-- The DEALERSHIP: round three's concept B, LINEUP, the one layout left (the
-- owner, 2026-12-10: "narrow to layout 2 - have the bottom scroll go the
-- whole way area, then for the right panel, decrease the vertical height to
-- be above the horizontal scroll. also polish and format everything in the
-- UI and just make it look way nicer/better. move back button to top left
-- for this one"). GALLERY, COMPARE and GARAGE (concepts A, C, D) and their
-- LAYOUT chip were removed that day.
--
--   the top row   BACK at the top left (where the other menus have it at
--                 the foot), DEALERSHIP, the ROOM chip; the cash in the
--                 corner
--   the rail      every car for sale along the whole foot, margin to
--                 margin, on a panel of its own, scrolling sideways;
--                 ALL / SEDAN / SUV stand on its top edge at the left, as
--                 the store's tabs stand on its page
--   the card      over the rail at the right: the car's name and chips, a
--                 hairline, the stat bars, the price (and what is short),
--                 RENT and TEST DRIVE over the one orange BUY; the room
--                 between its header and its buttons shared out evenly
--
-- Every car is a straight raised tile (the garage's, Make.raiseBox: a dark
-- block over its lip, the car's picture, its drive in the top corner, its
-- name and price along the foot; the picked one the cream block with dark
-- words), ALL / SEDAN / SUV picked in the sunset gradient, the chips
-- straight blocks.
--
-- The car for sale stands on the showroom's platform in three dimensions
-- (GarageView's "dealer" mode) in the room left of the card and over the
-- rail: `View.offset` says where (the controller moves the camera).
--
-- The stat bars are display numbers (GarageConfig.dealer.stats): every car
-- shares the arcade drive, so they are not read off the handling.
-- No small descriptive lines: names, prices, states, the stat words.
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
local Panel = require(Components:WaitForChild("Panel"))
local TabBar = require(Components:WaitForChild("TabBar"))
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
	roomWord: string,
	touch: boolean,
	rowLeft: number?,
	cars: { Car },
	-- The stat words (TOP SPEED, ...) and a car's numbers, 0 to 10.
	statNames: { string },
	stats: (id: string) -> { number },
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
	room: () -> string,
}
export type View = {
	root: Frame,
	scale: number,
	-- Where the car's middle should stand, of the screen's width right of
	-- centre: the middle of the room the card leaves it.
	offset: number,
	paint: () -> (),
	destroy: () -> (),
}

-- Reference pixels, a phone's and a PC's.
--   margin      from the room's edges
--   name        the top row's name (the daily case's size)
--   pad         inside the card
--   carName     the car's name on the card, at most
--   chip        a chip's height (drive, body, the rental's clock)
--   price       the price's size
--   buyH, pairH BUY's height, and RENT's and TEST DRIVE's (a finger's on a
--               phone); `gap` between them and between the card and rail
--   stat        a stat row's height at most, `statGap` between rows;
--               `spread` the least room between the card's sections
--   tab         ALL / SEDAN / SUV: a tab's height and width
--   tile        the rail's tiles: height as a share of the room under the
--               top row, least and most; `railPad` inside the rail
--   info        the card's width as a share of the room's, least and most
local M = {
	phone = {
		margin = 12,
		name = 24,
		pad = 12,
		carName = 30,
		chip = 22,
		price = 22,
		buyH = 46,
		pairH = 42,
		gap = 8,
		stat = 17,
		statGap = 6,
		spread = 6,
		tab = 30,
		tabW = 82,
		tile = { share = 0.2, least = 72, most = 88 },
		railPad = 8,
		info = { share = 0.29, least = 232, most = 360 },
	},
	pc = {
		margin = 24,
		name = 30,
		pad = 18,
		carName = 42,
		chip = 28,
		price = 30,
		buyH = 58,
		pairH = 50,
		gap = 10,
		stat = 26,
		statGap = 10,
		spread = 10,
		tab = 38,
		tabW = 112,
		tile = { share = 0.17, least = 100, most = 130 },
		railPad = 12,
		info = { share = 0.26, least = 330, most = 420 },
	},
}
-- A tile's width for its height, the gap between tiles.
local CARD = { aspect = 1.75, gap = 8 }
-- A tile's insides, as shares of its face's height: the picture (its middle,
-- its height, of the width at most), the name's and price's line (their
-- size), the drive word's size, the padding.
local TILE = { photoY = 0.4, photoH = 0.58, photoW = 0.8, name = 0.17, word = 0.135, drive = 0.12, pad = 0.08 }
-- The card's hairline shows only over a gap this tall (reference pixels).
local RULE_GAP = 12
-- ROOM: the dealership's two rooms, while the owner chooses.
local CHIP = { w = 84, h = 34, label = 9, word = 15 }
-- The stat bars: ten pieces, filled from the primary's top colour to its
-- foot's, the rest dark.
local BAR = { pieces = 10, gap = 2 }

type Painter = (car: Car, st: Status, cash: number) -> ()

local function share(roomX: number, t: { share: number, least: number, most: number }): number
	return math.clamp(math.floor(roomX * t.share), t.least, t.most)
end

function DealerLot.build(gui: ScreenGui, model: Model): View
	local touch = model.touch
	local m = if touch then M.phone else M.pc
	local s, room = Theme.fit(touch, gui.AbsoluteSize)
	local cream = Theme.color.text
	local W, H = room.X, room.Y
	local mg = m.margin
	local lift = Theme.raisedLift

	local root = Make.frame(gui, "Dealer")
	root.Size = UDim2.fromOffset(W, H)
	Make.scale(root).Scale = s

	local painters: { Painter } = {}

	------------------------------------------------------------------
	-- The top row beside Roblox's buttons: BACK, the name, ROOM; the cash.
	------------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (mg + math.floor(rowH / 2))
	local nameX = mg
	if up and model.rowLeft then
		nameX = math.max((model.rowLeft - gui.AbsolutePosition.X) / s, mg)
	end
	local topRow = Make.frame(root, "TopRow")
	topRow.AnchorPoint = Vector2.new(0, 0.5)
	topRow.AutomaticSize = Enum.AutomaticSize.X
	topRow.Position = UDim2.fromOffset(nameX, middle)
	topRow.Size = UDim2.fromOffset(0, math.max(rowH, CHIP.h))
	local rowList = Make.list(topRow, false, 12)
	rowList.VerticalAlignment = Enum.VerticalAlignment.Center
	-- BACK first, at the top left (here only: every other menu keeps it at
	-- the foot).
	local back = Chrome.back(root, "cars.dealer", touch, false, room, nil, model.back)
	back.AnchorPoint = Vector2.new(0, 0)
	back.LayoutOrder = 0
	back.Parent = topRow
	local head = Make.text(topRow, "Head", Loc.t("cars.dealer", nil, "DEALERSHIP"), Theme.type.title, cream)
	head.TextSize = m.name
	head.TextStrokeTransparency = 0.6
	head.TextTruncate = Enum.TextTruncate.None
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, rowH)
	head.LayoutOrder = 1
	local cash = Chrome.cash(root, touch, false, W, middle)
	cash.set(model.cash(), true)
	local bodyY = if up then 6 else mg + rowH + 8

	-- ROOM after the name.
	do
		local b = Instance.new("TextButton")
		b.Name = "Room"
		b.LayoutOrder = 2
		b.AutoButtonColor = false
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.BorderSizePixel = 0
		b.Text = ""
		b.Size = UDim2.fromOffset(CHIP.w, CHIP.h)
		Make.corner(b, Theme.radius.sm)
		Make.stroke(b, Theme.color.line, Theme.stroke.hair, 0.2)
		Make.solid(b)
		b.Parent = topRow
		local l = Make.text(b, "Label", Loc.t("dealer.room", nil, "ROOM"), Theme.type.label, Theme.color.textDim)
		l.TextSize = CHIP.label
		l.Size = UDim2.new(1, 0, 0.42, 0)
		l.Position = UDim2.fromScale(0, 0.1)
		l.TextXAlignment = Enum.TextXAlignment.Center
		local w = Make.text(b, "Word", model.roomWord, Theme.type.title)
		w.TextSize = CHIP.word
		w.Size = UDim2.new(1, 0, 0.5, 0)
		w.Position = UDim2.fromScale(0, 0.44)
		w.TextXAlignment = Enum.TextXAlignment.Center
		b.Activated:Connect(function()
			w.Text = model.room()
		end)
	end

	local top = bodyY + 4
	local foot = H - mg

	------------------------------------------------------------------
	-- The cards: one per car for sale, in whatever holds them.
	------------------------------------------------------------------
	-- A tile: the face and its words repainted by `set` (picked, the word in
	-- the price's place, and whether that word is a rental's).
	type Shown = { car: Car, root: GuiObject, set: (picked: boolean, word: string, rented: boolean) -> () }
	local shown: { Shown } = {}
	local function addCard(parent: GuiObject, car: Car, w: number, h: number, order: number)
		local b = Instance.new("TextButton")
		b.Name = "Car_" .. car.id
		b.LayoutOrder = order
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Size = UDim2.fromOffset(w, h)
		Make.solid(b)
		b.Parent = parent
		local press = Make.scale(b)
		-- The face stands its lip's lift over the tile's foot.
		local fh = h - lift
		local body = Make.frame(b, "Body")
		body.Size = UDim2.fromOffset(w, fh)
		local face, lip = Make.raiseBox(body, Theme.color.block, Theme.color.lip, Theme.radius.md)
		local edge = Make.stroke(face, Theme.color.line, Theme.stroke.hair, 0.35)
		local function px(k: number): number
			return math.max(math.floor(fh * k + 0.5), 1)
		end
		local pad = px(TILE.pad)
		if car.image then
			local photo = Make.image(body, "Photo", car.image)
			photo.ScaleType = Enum.ScaleType.Fit
			photo.AnchorPoint = Vector2.new(0.5, 0.5)
			photo.Position = UDim2.fromOffset(math.floor(w / 2), px(TILE.photoY))
			photo.Size = UDim2.fromOffset(math.floor(math.min(w * TILE.photoW, px(TILE.photoH) * 2.2)), px(TILE.photoH))
		end
		local drive = Make.text(body, "Drive", car.drive, Theme.type.label, cream)
		drive.TextSize = px(TILE.drive)
		drive.AnchorPoint = Vector2.new(1, 0)
		drive.Position = UDim2.fromOffset(w - pad, math.floor(pad * 0.6))
		drive.Size = UDim2.fromOffset(math.floor(w * 0.4), px(TILE.drive))
		drive.TextXAlignment = Enum.TextXAlignment.Right
		-- The foot's line: the price at the right (the coin after it), the
		-- name in what is left.
		local lineH = px(TILE.name)
		local lineY = fh - pad - lineH
		local wordS = px(TILE.word)
		local priceW = math.floor(wordS * 3.6 + wordS)
		local priceRow = Make.frame(body, "Price")
		priceRow.AnchorPoint = Vector2.new(1, 0)
		priceRow.Position = UDim2.fromOffset(w - pad, lineY)
		priceRow.Size = UDim2.fromOffset(priceW, lineH)
		local pl = Make.list(priceRow, false, 3)
		pl.HorizontalAlignment = Enum.HorizontalAlignment.Right
		pl.VerticalAlignment = Enum.VerticalAlignment.Center
		local word = Make.text(priceRow, "Number", "", Theme.type.number, Theme.color.gold)
		word.TextSize = wordS
		word.AutomaticSize = Enum.AutomaticSize.X
		word.Size = UDim2.fromOffset(0, lineH)
		word.TextTruncate = Enum.TextTruncate.None
		word.LayoutOrder = 1
		local coin = Make.image(priceRow, "Coin", Make.art.coin)
		coin.Size = UDim2.fromOffset(math.floor(wordS * 0.85), math.floor(wordS * 0.85))
		coin.LayoutOrder = 2
		local name = Make.text(body, "Name", string.upper(car.name), Theme.type.title, cream)
		name.Position = UDim2.fromOffset(pad, lineY)
		name.Size = UDim2.fromOffset(w - 2 * pad - priceW - 2, lineH)
		name.TextScaled = true
		name.TextTruncate = Enum.TextTruncate.None
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = lineH
		cap.MinTextSize = 7
		cap.Parent = name
		b.MouseButton1Down:Connect(function()
			press.Scale = Theme.pressScale
		end)
		b.MouseButton1Up:Connect(function()
			press.Scale = 1
		end)
		b.MouseLeave:Connect(function()
			press.Scale = 1
		end)
		b.Activated:Connect(function()
			press.Scale = 1
			model.pick(car.id)
		end)
		local light = Theme.raised.light
		local entry: Shown = {
			car = car,
			root = b,
			set = function(picked: boolean, text: string, rented: boolean)
				face.BackgroundColor3 = if picked then light.foot else Theme.color.block
				lip.BackgroundColor3 = if picked then light.lip else Theme.color.lip
				edge.Transparency = if picked then 1 else 0.35
				local ink = if picked then light.ink else cream
				name.TextColor3 = ink
				drive.TextColor3 = ink
				word.Text = text
				word.TextColor3 = if picked then light.ink elseif rented then Theme.color.owned else Theme.color.gold
				coin.Visible = not rented
			end,
		}
		table.insert(shown, entry)
	end

	local function scroller(parent: GuiObject, name: string, x: number, y: number, w: number, h: number, across: boolean): ScrollingFrame
		local sc = Instance.new("ScrollingFrame")
		sc.Name = name
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.ScrollBarThickness = 0
		sc.ScrollingDirection = if across then Enum.ScrollingDirection.X else Enum.ScrollingDirection.Y
		sc.AutomaticCanvasSize = if across then Enum.AutomaticSize.X else Enum.AutomaticSize.Y
		sc.CanvasSize = UDim2.new()
		sc.Position = UDim2.fromOffset(x, y)
		sc.Size = UDim2.fromOffset(w, h)
		Make.solid(sc)
		sc.Parent = parent
		return sc
	end

	------------------------------------------------------------------
	-- The stat rows: the word, ten pieces, the number.
	------------------------------------------------------------------
	local function statRows(parent: GuiObject, x: number, y: number, w: number, rowH: number, rowGap: number): Painter
		local names = model.statNames
		local wordW = math.floor(w * 0.42)
		local numW = math.floor(rowH * 1.1)
		local barX = x + wordW
		local barW = w - wordW - numW - 4
		local pieceW = (barW - (BAR.pieces - 1) * BAR.gap) / BAR.pieces
		local pieceH = math.floor(rowH * 0.62)
		local hot = Theme.raised.primary.top
		local low = Theme.raised.primary.foot
		type Row = { pieces: { Frame }, number: TextLabel }
		local rows: { Row } = {}
		for i, word in names do
			local ry = y + (i - 1) * (rowH + rowGap)
			local t = Make.text(parent, `Stat{i}`, word, Theme.type.title, cream)
			t.TextSize = math.floor(rowH * 0.82)
			t.Position = UDim2.fromOffset(x, ry)
			t.Size = UDim2.fromOffset(wordW - 4, rowH)
			local pieces: { Frame } = {}
			for k = 1, BAR.pieces do
				local p = Make.frame(parent, `Stat{i}_{k}`, Theme.color.lip, 0.1)
				p.Position = UDim2.fromOffset(math.floor(barX + (k - 1) * (pieceW + BAR.gap)), ry + math.floor((rowH - pieceH) / 2))
				p.Size = UDim2.fromOffset(math.floor(pieceW), pieceH)
				Make.corner(p, 2)
				pieces[k] = p
			end
			local n = Make.text(parent, `Stat{i}Number`, "", Theme.type.number, cream)
			n.TextSize = math.floor(rowH * 0.9)
			n.Position = UDim2.fromOffset(x + w - numW, ry)
			n.Size = UDim2.fromOffset(numW, rowH)
			n.TextXAlignment = Enum.TextXAlignment.Right
			rows[i] = { pieces = pieces, number = n }
		end
		return function(car: Car)
			local v = model.stats(car.id)
			for i, row in rows do
				local value = v[i] or 0
				for k, p in row.pieces do
					local on = k <= value
					p.BackgroundColor3 = if on then low:Lerp(hot, 1 - (k - 1) / (BAR.pieces - 1)) else Theme.color.lip
					p.BackgroundTransparency = if on then 0 else 0.25
				end
				row.number.Text = tostring(value)
			end
		end
	end

	------------------------------------------------------------------
	-- RENT (or DRIVE, rented) and TEST DRIVE (or more time, rented) side
	-- by side, `w` wide at (x, y) in `parent`.
	------------------------------------------------------------------
	local function buttonStyle(bh: number): Theme.TextStyle
		return { font = Theme.type.button.font, size = math.floor(bh * 0.4) }
	end
	local function actionPair(parent: GuiObject, x: number, y: number, w: number)
		local pairW = math.floor((w - m.gap) / 2)
		local second = Button.new(parent, {
			text = "",
			kind = "light",
			width = pairW,
			height = m.pairH - lift,
			style = buttonStyle(m.pairH),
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
		second.root.Position = UDim2.fromOffset(x, y + lift)
		local third = Button.new(parent, {
			text = "",
			kind = "block",
			width = pairW,
			height = m.pairH - lift,
			style = buttonStyle(m.pairH),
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
		third.root.Position = UDim2.fromOffset(x + w - pairW, y + lift)
		table.insert(painters, function(car: Car, st: Status, _cash: number)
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
		end)
	end

	------------------------------------------------------------------
	-- The card about the picked car, filling `holder` (w by h): the name
	-- and chips at the top, RENT and TEST DRIVE over BUY at the foot, and
	-- between them the stat bars and the price with the room shared out
	-- evenly (a hairline in the first gap).
	------------------------------------------------------------------
	local function info(holder: GuiObject, w: number, h: number)
		local pad = m.pad
		local innerW = w - 2 * pad

		local carName = Make.text(holder, "CarName", "", Theme.type.hero, cream)
		carName.Position = UDim2.fromOffset(pad, pad)
		carName.Size = UDim2.fromOffset(innerW, m.carName)
		carName.TextScaled = true
		carName.TextTruncate = Enum.TextTruncate.None
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = m.carName
		cap.MinTextSize = 12
		cap.Parent = carName

		-- The chips: a straight dark block as wide as its words.
		local chipY = pad + m.carName + 6
		local chips = Make.frame(holder, "Chips")
		chips.Position = UDim2.fromOffset(pad, chipY)
		chips.Size = UDim2.fromOffset(innerW, m.chip)
		Make.list(chips, false, 5)
		local function newChip(name: string, order: number, ink: Color3): (Frame, TextLabel)
			local c = Make.frame(chips, name)
			c.LayoutOrder = order
			c.AutomaticSize = Enum.AutomaticSize.X
			c.Size = UDim2.fromOffset(0, m.chip)
			local backing = Make.frame(c, "Back", Theme.color.block, 0)
			backing.Size = UDim2.fromScale(1, 1)
			backing.ZIndex = 0
			Make.corner(backing, Theme.radius.sm)
			local t = Make.text(c, "Words", "", Theme.type.label, ink)
			t.TextSize = math.floor(m.chip * 0.62)
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.fromOffset(0, m.chip)
			t.TextTruncate = Enum.TextTruncate.None
			Make.pad(t, 0, 8, 0, 8)
			return c, t
		end
		local _, driveText = newChip("Drive", 1, cream)
		local _, bodyText = newChip("Body", 2, cream)
		local rentChip, rentText = newChip("Rented", 3, Theme.color.gold)

		-- The buttons at the foot: the pair over BUY.
		local buyY = h - pad - m.buyH
		local pairY = buyY - m.gap - m.pairH

		-- Between the chips and the pair: the stat rows and the price, three
		-- even gaps around them (the rows thinner where the card is short).
		local from = chipY + m.chip
		local region = pairY - from
		local n = #model.statNames
		local rowH = math.min(m.stat, math.floor((region - m.price - 3 * m.spread - (n - 1) * m.statGap) / n))
		local statsH = n * rowH + (n - 1) * m.statGap
		local g = math.floor((region - statsH - m.price) / 3)
		local statY = from + g
		local priceY = statY + statsH + g

		-- The hairline only where the gap gives it air (not on a short phone
		-- card, where it would sit on the chips).
		if g >= RULE_GAP then
			local rule = Make.frame(holder, "Rule", Theme.color.line, 0.35)
			rule.Position = UDim2.fromOffset(pad, from + math.floor(g / 2))
			rule.Size = UDim2.fromOffset(innerW, 1)
		end
		local paintStats = statRows(holder, pad, statY, innerW, rowH, m.statGap)

		-- The price: the coin and the number in gold at the left, what is
		-- short at the right.
		local priceRow = Make.frame(holder, "Price")
		priceRow.Position = UDim2.fromOffset(pad, priceY)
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
		local short = Make.text(holder, "Short", "", Theme.type.label, Theme.color.error)
		short.TextSize = math.floor(m.price * 0.55)
		short.AnchorPoint = Vector2.new(1, 0)
		short.Position = UDim2.fromOffset(w - pad, priceY)
		short.Size = UDim2.fromOffset(math.floor(innerW * 0.5), m.price)
		short.TextXAlignment = Enum.TextXAlignment.Right

		actionPair(holder, pad, pairY, innerW)
		local buy = Button.new(holder, {
			text = "",
			kind = "primary",
			width = innerW,
			height = m.buyH - lift,
			style = buttonStyle(m.buyH),
			sound = "",
			round = true,
			raised = true,
			onActivated = model.buy,
		})
		buy.root.Name = "Buy"
		buy.root.Position = UDim2.fromOffset(pad, buyY + lift)

		table.insert(painters, function(car: Car, st: Status, nowCash: number)
			carName.Text = string.upper(car.name)
			driveText.Text = car.drive
			bodyText.Text = car.body
			rentChip.Visible = st.rentLeft ~= nil
			if st.rentLeft then
				rentText.Text = `RENTED {Borrowed.clock(st.rentLeft)}`
			end
			paintStats(car, st, nowCash)
			local need = car.price - nowCash
			priceText.Text = Make.money(car.price)
			short.Text = if need > 0 then `NEED {Make.money(need)} MORE` else ""
			buy.setText(`BUY {Make.money(car.price)}`)
		end)
	end

	local function panelAt(name: string, x: number, y: number, w: number, h: number, from: Vector2): Frame
		local p = Panel.new(root, name)
		p.Position = UDim2.fromOffset(x, y)
		p.Size = UDim2.fromOffset(w, h)
		if not Motion.calm() then
			Motion.arrive(p, from)
		end
		return p
	end

	------------------------------------------------------------------
	-- The rail along the whole foot, the tabs on its top edge, the card
	-- over it at the right.
	------------------------------------------------------------------
	local tileH = math.clamp(math.floor((H - bodyY) * m.tile.share), m.tile.least, m.tile.most)
	local tileW = math.floor(tileH * CARD.aspect)
	local rp = m.railPad
	local railH = rp + tileH + rp
	local railTop = foot - railH
	local rail = panelAt("Rail", mg, railTop, W - 2 * mg, railH, Vector2.new(0, 40))
	local strip = scroller(rail, "Strip", rp, 0, W - 2 * mg - 2 * rp, railH, true)
	local row = Make.frame(strip, "Cards")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Position = UDim2.fromOffset(0, rp)
	row.Size = UDim2.fromOffset(0, tileH)
	local list = Make.list(row, false, CARD.gap)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	for i, car in model.cars do
		addCard(row, car, tileW, tileH, i)
	end

	-- ALL / SEDAN / SUV standing on the rail at its left.
	local function filter(id: string)
		for _, e in shown do
			e.root.Visible = id == "ALL" or e.car.body == id
		end
		strip.CanvasPosition = Vector2.zero
	end
	local tabY = railTop - m.tab - 4
	local bar = TabBar.new(root, {
		vertical = false,
		width = m.tabW,
		height = m.tab - lift,
		gap = 4,
		raised = true,
		round = true,
		pick = Theme.raised.primary,
		onPick = filter,
	})
	bar.root.Position = UDim2.fromOffset(mg + rp, tabY + lift)
	bar.set({
		{ id = "ALL", label = Loc.t("dealer.all", nil, "ALL") },
		{ id = "SEDAN", label = Loc.t("dealer.sedan", nil, "SEDAN") },
		{ id = "SUV", label = Loc.t("dealer.suv", nil, "SUV") },
	})
	bar.pick("ALL", true)
	if not Motion.calm() then
		Motion.arrive(bar.root, Vector2.new(0, 40))
	end

	-- The card: from under the top row to a gap over the rail.
	local iw = share(W, m.info)
	local ih = railTop - m.gap - top
	local card = panelAt("Panel", W - mg - iw, top, iw, ih, Vector2.new(40, 0))
	info(card, iw, ih)
	local centre = (mg + W - mg - iw) / 2

	-- The picked car's tile in the middle of the rail as the screen opens,
	-- once the rail's canvas has its size (set before, it is clamped to 0).
	local function reveal()
		local id = model.picked()
		for i, car in model.cars do
			if car.id == id then
				local x = (i - 1) * (tileW + CARD.gap) - math.floor((W - 2 * mg - 2 * rp - tileW) / 2)
				strip.CanvasPosition = Vector2.new(math.max(x, 0), 0)
			end
		end
	end
	local sized: RBXScriptConnection?
	sized = strip:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
		local c = sized
		if c then
			c:Disconnect()
		end
		sized = nil
		task.defer(reveal)
	end)
	task.defer(reveal)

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
			e.set(on, if st.rentLeft then "RENTED" else Make.money(e.car.price), st.rentLeft ~= nil)
		end
		local nowCash = model.cash()
		cash.set(nowCash, nowCash == wasCash)
		wasCash = nowCash
		if not car then
			return
		end
		local st = model.status(car.id)
		for _, p in painters do
			p(car, st, nowCash)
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
		offset = (centre - W / 2) / W,
		paint = paint,
		destroy = function()
			tick:Disconnect()
			if sized then
				sized:Disconnect()
			end
			root:Destroy()
		end,
	}
end

return DealerLot
