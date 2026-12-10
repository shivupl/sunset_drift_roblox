--!strict
-- The DEALERSHIP, in four layouts on a LAYOUT chip in the top row, built
-- from round three's dealership concepts (the owner, 2026-12-10, of the
-- artifact's A to D: "i was looking for ones more in line with this ...
-- please do these"):
--
--   gallery  A: every car in a grid at the left (ALL / SEDAN / SUV), the
--            car in the middle, its card at the right (name, drive, the
--            stat bars, price, RENT / TEST DRIVE over BUY)
--   lineup   B: the cars along the foot (MY CARS' cards, between BACK and
--            the card), the card at the right
--   compare  C: the card at the left with each bar marked where your own
--            car's is (the tick), the cars in a column at the right
--   garage   D: as the garage: one panel at the right holds the tabs, the
--            cars two across and, at its foot, the name and price beside
--            BUY; the stat bars on a card of their own at the left with RENT
--            and TEST DRIVE under it; the car's name and drive in the top
--            row beside DEALERSHIP (the owner, 2026-12-10, of that concept:
--            "implement this in game", and "improve the current one to
--            match the asthetics of the image drafted ones more")
--
-- Dressed as the drafted concepts (2026-12-10): every car a straight raised
-- tile (the garage's, Make.raiseBox: a dark block over its lip, the car's
-- picture, its drive in the top corner, its name and price along the foot;
-- the picked one the cream block with dark words), where MY CARS' slanted
-- glass cards stood; ALL / SEDAN / SUV picked in the sunset gradient; the
-- drive and body chips straight blocks; the stat words in the titles' face.
--
-- The car for sale stands on the showroom's platform in three dimensions
-- (GarageView's "dealer" mode) in the space the layout leaves: `View.offset`
-- says where (the controller moves the camera). Chrome as every menu: the
-- name bare in the top row (with the ROOM and LAYOUT chips beside it), the
-- cash in the corner, BACK at the bottom left. RENT and TEST DRIVE (the
-- owner, 2026-12-10) stay in every layout beside the one orange BUY.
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

export type Layout = "gallery" | "lineup" | "compare" | "garage"
local LAYOUTS: { Layout } = { "gallery", "lineup", "compare", "garage" }
DealerLot.LAYOUTS = LAYOUTS
DealerLot.WORDS = { gallery = "GALLERY", lineup = "LINEUP", compare = "COMPARE", garage = "GARAGE" }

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
	layout: Layout,
	roomWord: string,
	touch: boolean,
	rowLeft: number?,
	cars: { Car },
	-- The stat words (TOP SPEED, ...) and a car's numbers, 0 to 10.
	statNames: { string },
	stats: (id: string) -> { number },
	-- The car of yours COMPARE marks the bars with.
	yours: { id: string, name: string }?,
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
	nextLayout: () -> (),
}
export type View = {
	root: Frame,
	scale: number,
	-- Where the car's middle should stand, of the screen's width right of
	-- centre: the middle of the room the layout leaves it.
	offset: number,
	paint: () -> (),
	destroy: () -> (),
}

-- Reference pixels, a phone's and a PC's.
--   margin      from the room's edges
--   name        the top row's name (the daily case's size)
--   pad         inside a panel
--   carName     the car's name on a card, at most
--   chip        a chip's height (drive, body, the rental's clock)
--   price       the price's size
--   buyH, pairH BUY's height, and RENT's and TEST DRIVE's (a finger's on a
--               phone); `gap` between them
--   stat        a stat row's height at most, `statGap` between rows
--   tab         ALL / SEDAN / SUV's height
--   card        LINEUP's cards: height as a share of the room under the
--               top row, least and most
--   share       each layout's panels as shares of the room's width, least
--               and most (gallery's grid and card, lineup's card, compare's
--               card and column, garage's panel and stat card)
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
		statGap = 5,
		tab = 30,
		card = { share = 0.25, least = 72, most = 92 },
		grid = { share = 0.34, least = 236, most = 430 },
		info = { share = 0.29, least = 218, most = 360 },
		column = { share = 0.22, least = 150, most = 260 },
		bigPanel = { share = 0.38, least = 262, most = 460 },
		statCard = { share = 0.27, least = 190, most = 320 },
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
		statGap = 8,
		tab = 38,
		card = { share = 0.2, least = 100, most = 150 },
		grid = { share = 0.3, least = 330, most = 470 },
		info = { share = 0.26, least = 330, most = 420 },
		column = { share = 0.19, least = 220, most = 300 },
		bigPanel = { share = 0.33, least = 380, most = 520 },
		statCard = { share = 0.24, least = 280, most = 380 },
	},
}
-- A strip or column tile's width for its height, the gap between tiles; a
-- grid tile's width for its height (the concept's D: about 1.6).
local CARD = { aspect = 1.8, gap = 6, tile = 1.6 }
-- A tile's insides, as shares of its face's height: the picture (its middle,
-- its height, of the width at most), the name's and price's line (their
-- size), the drive word's size, the padding.
local TILE = { photoY = 0.4, photoH = 0.58, photoW = 0.8, name = 0.17, word = 0.135, drive = 0.12, pad = 0.08 }
-- ROOM and LAYOUT: the dealership's two rooms and four layouts, while the
-- owner chooses.
local CHIP = { w = 84, h = 34, label = 9, word = 15 }
-- GARAGE's stat rows, bigger than a card's (the concept's: a card of the
-- bars alone), phone and PC: a row's height and the gap between rows.
local BIG_STAT = { phone = { row = 22, gap = 10 }, pc = { row = 32, gap = 14 } }
-- The stat bars: ten pieces, filled from the primary's top colour to its
-- foot's, the rest dark; your car's mark a cream line.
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
	-- The top row: the name bare beside Roblox's buttons with ROOM and
	-- LAYOUT after it, the cash.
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
	local rowList = Make.list(topRow, false, 10)
	rowList.VerticalAlignment = Enum.VerticalAlignment.Center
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

	-- ROOM and LAYOUT in a row of their own: in the top row after the name,
	-- or (GARAGE, whose top row carries the car's name) right of BACK.
	local pickers = Make.frame(topRow, "Pickers")
	pickers.LayoutOrder = 3
	pickers.AutomaticSize = Enum.AutomaticSize.X
	pickers.Size = UDim2.fromOffset(0, CHIP.h)
	Make.list(pickers, false, 8)
	local function chip(name: string, order: number, label: string, word: string, onTap: (TextLabel) -> ())
		local b = Instance.new("TextButton")
		b.Name = name
		b.LayoutOrder = order
		b.AutoButtonColor = false
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.BorderSizePixel = 0
		b.Text = ""
		b.Size = UDim2.fromOffset(CHIP.w, CHIP.h)
		Make.corner(b, Theme.radius.sm)
		Make.stroke(b, Theme.color.line, Theme.stroke.hair, 0.2)
		Make.solid(b)
		b.Parent = pickers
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
	end
	chip("Room", 2, Loc.t("dealer.room", nil, "ROOM"), model.roomWord, function(w: TextLabel)
		w.Text = model.room()
	end)
	local at = table.find(DealerLot.LAYOUTS, model.layout) or 1
	chip("Layout", 3, `LAYOUT {at}/{#DealerLot.LAYOUTS}`, DealerLot.WORDS[model.layout], function()
		model.nextLayout()
	end)

	local top = bodyY + 4
	local foot = H - mg
	local backH = if touch then 42 else 46
	-- Panels standing over BACK end a gap above its face.
	local overBack = foot - lift - backH - m.gap
	Chrome.back(root, "cars.dealer", touch, false, room, foot, model.back)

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

	-- A grid of cards `cols` across under ALL / SEDAN / SUV, filling the
	-- box at (x, y) of `w` by `h` in `parent`.
	local function grid(parent: GuiObject, x: number, y: number, w: number, h: number, cols: number)
		local tabW = math.floor((w - 2 * 4) / 3)
		local sc: ScrollingFrame
		local function filter(id: string)
			for _, e in shown do
				if e.root.Parent == sc then
					e.root.Visible = id == "ALL" or e.car.body == id
				end
			end
		end
		local bar = TabBar.new(parent, {
			vertical = false,
			width = tabW,
			height = m.tab - lift,
			gap = 4,
			raised = true,
			round = true,
			-- Picked in the sunset gradient, as the concepts draw it.
			pick = Theme.raised.primary,
			onPick = filter,
		})
		bar.root.Position = UDim2.fromOffset(x, y + lift)
		bar.set({
			{ id = "ALL", label = Loc.t("dealer.all", nil, "ALL") },
			{ id = "SEDAN", label = Loc.t("dealer.sedan", nil, "SEDAN") },
			{ id = "SUV", label = Loc.t("dealer.suv", nil, "SUV") },
		})
		bar.pick("ALL", true)
		local gy = y + m.tab + m.gap
		sc = scroller(parent, "Grid", x, gy, w, h - (gy - y), false)
		local cw = math.floor((w - (cols - 1) * CARD.gap) / cols)
		local ch = math.floor(cw / CARD.tile)
		local layout = Instance.new("UIGridLayout")
		layout.CellSize = UDim2.fromOffset(cw, ch)
		layout.CellPadding = UDim2.fromOffset(CARD.gap, CARD.gap)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = sc
		for i, car in model.cars do
			addCard(sc, car, cw, ch, i)
		end
		filter("ALL")
	end

	------------------------------------------------------------------
	-- The stat rows: the word, ten pieces, the number; with `mark`, a
	-- cream line where your own car's number falls.
	------------------------------------------------------------------
	local function statRows(parent: GuiObject, x: number, y: number, w: number, rowH: number, mark: boolean, gapY: number?): Painter
		local names = model.statNames
		local rowGap = gapY or m.statGap
		local wordW = math.floor(w * 0.42)
		local numW = math.floor(rowH * 1.1)
		local barX = x + wordW
		local barW = w - wordW - numW - 4
		local pieceW = (barW - (BAR.pieces - 1) * BAR.gap) / BAR.pieces
		local pieceH = math.floor(rowH * 0.62)
		local top = Theme.raised.primary.top
		local low = Theme.raised.primary.foot
		type Row = { pieces: { Frame }, number: TextLabel, mark: Frame? }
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
				p.BackgroundColor3 = low:Lerp(top, 1 - (k - 1) / (BAR.pieces - 1))
				pieces[k] = p
			end
			local n = Make.text(parent, `Stat{i}Number`, "", Theme.type.number, cream)
			n.TextSize = math.floor(rowH * 0.9)
			n.Position = UDim2.fromOffset(x + w - numW, ry)
			n.Size = UDim2.fromOffset(numW, rowH)
			n.TextXAlignment = Enum.TextXAlignment.Right
			local line: Frame? = nil
			if mark then
				local l = Make.frame(parent, `Stat{i}Yours`, cream)
				l.Size = UDim2.fromOffset(2, rowH)
				l.ZIndex = 3
				line = l
			end
			rows[i] = { pieces = pieces, number = n, mark = line }
		end
		return function(car: Car)
			local v = model.stats(car.id)
			local yours = if model.yours then model.stats(model.yours.id) else nil
			for i, row in rows do
				local value = v[i] or 0
				for k, p in row.pieces do
					local on = k <= value
					p.BackgroundColor3 = if on
						then low:Lerp(top, 1 - (k - 1) / (BAR.pieces - 1))
						else Theme.color.lip
					p.BackgroundTransparency = if on then 0 else 0.25
				end
				row.number.Text = tostring(value)
				local line = row.mark
				if line then
					local mine = if yours then yours[i] else nil
					line.Visible = mine ~= nil
					if mine then
						local px = barX + mine * (pieceW + BAR.gap) - BAR.gap / 2 - 1
						line.Position = UDim2.fromOffset(math.floor(px), y + (i - 1) * (rowH + rowGap))
					end
				end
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
	-- A card about the picked car, filling `holder` (w by h): its name,
	-- what it is, the stat bars, the price, RENT and TEST DRIVE over BUY.
	------------------------------------------------------------------
	type InfoOpts = {
		pad: number,
		name: number,
		chips: boolean,
		stats: boolean,
		mark: boolean,
		buttons: boolean,
		-- The price beside the name rather than on its own row.
		priceBeside: boolean?,
	}
	local function info(holder: GuiObject, w: number, h: number, o: InfoOpts)
		local pad = o.pad
		local innerW = w - 2 * pad
		local y = pad

		local nameW = if o.priceBeside then math.floor(innerW * 0.56) else innerW
		local carName = Make.text(holder, "CarName", "", Theme.type.hero, cream)
		carName.Position = UDim2.fromOffset(pad, y)
		carName.Size = UDim2.fromOffset(nameW, o.name)
		carName.TextScaled = true
		carName.TextTruncate = Enum.TextTruncate.None
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = o.name
		cap.MinTextSize = 12
		cap.Parent = carName
		local nameY = y
		y += o.name + 6

		-- The chips: a straight dark block as wide as its words.
		local driveText: TextLabel? = nil
		local bodyText: TextLabel? = nil
		local rentChip: Frame? = nil
		local rentText: TextLabel? = nil
		if o.chips then
			local chips = Make.frame(holder, "Chips")
			chips.Position = UDim2.fromOffset(pad, y)
			chips.Size = UDim2.fromOffset(innerW, m.chip)
			Make.list(chips, false, 5)
			local function newChip(name: string, order: number, ink: Color3): (Frame, TextLabel)
				local c = Make.frame(chips, name)
				c.LayoutOrder = order
				c.AutomaticSize = Enum.AutomaticSize.X
				c.Size = UDim2.fromOffset(0, m.chip)
				local back = Make.frame(c, "Back", Theme.color.block, 0)
				back.Size = UDim2.fromScale(1, 1)
				back.ZIndex = 0
				Make.corner(back, Theme.radius.sm)
				local t = Make.text(c, "Words", "", Theme.type.label, ink)
				t.TextSize = math.floor(m.chip * 0.62)
				t.AutomaticSize = Enum.AutomaticSize.X
				t.Size = UDim2.fromOffset(0, m.chip)
				t.TextTruncate = Enum.TextTruncate.None
				Make.pad(t, 0, 8, 0, 8)
				return c, t
			end
			local _, d = newChip("Drive", 1, cream)
			local _, b = newChip("Body", 2, cream)
			local rc, rt = newChip("Rented", 3, Theme.color.gold)
			driveText, bodyText, rentChip, rentText = d, b, rc, rt
			y += m.chip + 8
		end

		-- The buttons at the foot: the pair over BUY.
		local buyY = h - pad - m.buyH
		local pairY = buyY - m.gap - m.pairH
		local restY = if o.buttons then pairY - m.gap else h - pad

		-- The middle: COMPARE's key, the stat rows, the price at its foot
		-- (dropped where the rows would be too thin for a finger to read).
		local keyH = if o.mark and model.yours then math.floor(m.chip * 0.8) else 0
		-- Only a card with the buttons shows the price on its own row.
		local priceOwn = o.buttons and not o.priceBeside
		local rowH = 0
		if o.stats then
			local n = #model.statNames
			local function fit(withPrice: boolean): number
				local room = restY - y - keyH - (if keyH > 0 then 6 else 0) - (if withPrice then m.price + 8 else 0)
				return math.floor((room + m.statGap) / n) - m.statGap
			end
			rowH = fit(priceOwn)
			if priceOwn and rowH < 12 then
				priceOwn = false
				rowH = fit(false)
			end
			rowH = math.min(rowH, m.stat)
		end
		local keyName: TextLabel? = nil
		if keyH > 0 and model.yours then
			local key = Make.frame(holder, "Key")
			key.Position = UDim2.fromOffset(pad, y)
			key.Size = UDim2.fromOffset(innerW, keyH)
			local kl = Make.list(key, false, 6)
			kl.VerticalAlignment = Enum.VerticalAlignment.Center
			local sq = Make.frame(key, "Square", Theme.raised.primary.foot)
			sq.Size = UDim2.fromOffset(math.floor(keyH * 0.5), math.floor(keyH * 0.5))
			sq.LayoutOrder = 1
			local kn = Make.text(key, "Picked", "", Theme.type.label, cream)
			kn.TextSize = math.floor(keyH * 0.85)
			kn.AutomaticSize = Enum.AutomaticSize.X
			kn.Size = UDim2.fromOffset(0, keyH)
			kn.TextTruncate = Enum.TextTruncate.None
			kn.LayoutOrder = 2
			local ky = Make.text(key, "Yours", `|  ✓ {string.upper(model.yours.name)}`, Theme.type.label, cream)
			ky.TextSize = math.floor(keyH * 0.85)
			ky.AutomaticSize = Enum.AutomaticSize.X
			ky.Size = UDim2.fromOffset(0, keyH)
			ky.TextTruncate = Enum.TextTruncate.None
			ky.LayoutOrder = 3
			keyName = kn
			y += keyH + 6
		end
		local paintStats: Painter? = nil
		if o.stats and rowH > 0 then
			paintStats = statRows(holder, pad, y, innerW, rowH, o.mark and model.yours ~= nil)
		end

		-- The price: the coin and the number in gold; what is short beside
		-- it. On its own row over the buttons, or beside the name.
		local priceText: TextLabel? = nil
		local short: TextLabel? = nil
		if priceOwn or o.priceBeside then
			local priceRow = Make.frame(holder, "Price")
			if o.priceBeside then
				priceRow.Position = UDim2.fromOffset(pad + nameW, nameY + math.floor((o.name - m.price) / 2))
				priceRow.Size = UDim2.fromOffset(innerW - nameW, m.price)
			else
				priceRow.Position = UDim2.fromOffset(pad, restY - m.price)
				priceRow.Size = UDim2.fromOffset(innerW, m.price)
			end
			local priceList = Make.list(priceRow, false, 6)
			priceList.VerticalAlignment = Enum.VerticalAlignment.Center
			if o.priceBeside then
				priceList.HorizontalAlignment = Enum.HorizontalAlignment.Right
			end
			local coin = Make.image(priceRow, "Coin", Make.art.coin)
			coin.LayoutOrder = 1
			coin.Size = UDim2.fromOffset(math.floor(m.price * 0.8), math.floor(m.price * 0.8))
			local pt = Make.text(priceRow, "Number", "", Theme.type.numberBig, Theme.color.gold)
			pt.LayoutOrder = 2
			pt.TextSize = m.price
			pt.AutomaticSize = Enum.AutomaticSize.X
			pt.Size = UDim2.fromOffset(0, m.price)
			pt.TextTruncate = Enum.TextTruncate.None
			priceText = pt
			if not o.priceBeside then
				local sh = Make.text(priceRow, "Short", "", Theme.type.label, Theme.color.error)
				sh.LayoutOrder = 3
				sh.TextSize = math.floor(m.price * 0.55)
				sh.AutomaticSize = Enum.AutomaticSize.X
				sh.Size = UDim2.fromOffset(0, m.price)
				sh.TextTruncate = Enum.TextTruncate.None
				short = sh
			end
		end

		local buy: Button.Button? = nil
		if o.buttons then
			actionPair(holder, pad, pairY, innerW)
			local b1 = Button.new(holder, {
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
			b1.root.Name = "Buy"
			b1.root.Position = UDim2.fromOffset(pad, buyY + lift)
			buy = b1
		end

		table.insert(painters, function(car: Car, st: Status, nowCash: number)
			carName.Text = string.upper(car.name)
			if keyName then
				keyName.Text = string.upper(car.name)
			end
			if driveText and bodyText then
				driveText.Text = car.drive
				bodyText.Text = car.body
			end
			if rentChip and rentText then
				rentChip.Visible = st.rentLeft ~= nil
				if st.rentLeft then
					rentText.Text = `RENTED {Borrowed.clock(st.rentLeft)}`
				end
			end
			if paintStats then
				paintStats(car, st, nowCash)
			end
			local need = car.price - nowCash
			if priceText then
				priceText.Text = Make.money(car.price)
			end
			if short then
				short.Text = if need > 0 then `NEED {Make.money(need)} MORE` else ""
			end
			if buy then
				-- Without the price's row, BUY says what is short.
				buy.setText(if need > 0 and not short
					then `NEED {Make.money(need)} MORE`
					else `BUY {Make.money(car.price)}`)
			end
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
	-- The layout.
	------------------------------------------------------------------
	local centre = W / 2
	local full = { pad = m.pad, name = m.carName, chips = true, stats = true, mark = false, buttons = true }
	if model.layout == "gallery" then
		local gw = share(W, m.grid)
		local left = panelAt("Cars", mg, top, gw, overBack - top, Vector2.new(-40, 0))
		-- Two across: three (the concept's) left a tile's name too small to
		-- read (KROWN VIK FLEET at 7 px, measured in Studio).
		grid(left, m.pad, m.pad, gw - 2 * m.pad, overBack - top - 2 * m.pad, 2)
		local iw = share(W, m.info)
		local right = panelAt("Panel", W - mg - iw, top, iw, foot - top, Vector2.new(40, 0))
		info(right, iw, foot - top, full)
		centre = (mg + gw + W - mg - iw) / 2
	elseif model.layout == "compare" then
		local iw = share(W, m.info)
		local left = panelAt("Panel", mg, top, iw, overBack - top, Vector2.new(-40, 0))
		info(left, iw, overBack - top, {
			pad = m.pad,
			name = m.carName,
			-- On a phone the key line stands where the chips would: the
			-- bars need the height.
			chips = not touch,
			stats = true,
			mark = true,
			buttons = true,
		})
		local cw = share(W, m.column)
		local column = scroller(root, "Column", W - mg - cw, top, cw, foot - top, false)
		local list = Make.list(column, true, CARD.gap)
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		local ch = math.floor(cw / CARD.aspect)
		for i, car in model.cars do
			addCard(column, car, cw - 4, ch, i)
		end
		centre = (mg + iw + W - mg - cw) / 2
	elseif model.layout == "garage" then
		-- Round three's D as drawn: the panel at the right (ALL / SEDAN / SUV,
		-- the cars two across, a foot with the name and price beside BUY),
		-- the stat bars alone on a card at the left, the car's name and
		-- drive in the top row.
		local pw = share(W, m.bigPanel)
		local ph = foot - top
		local inner = pw - 2 * m.pad
		local right = panelAt("Panel", W - mg - pw, top, pw, ph, Vector2.new(40, 0))
		local footH = m.pad + m.buyH + m.pad
		local fy = ph - footH
		grid(right, m.pad, m.pad, inner, fy - m.pad, 2)
		local rule = Make.frame(right, "Rule", Theme.color.line, 0.3)
		rule.Position = UDim2.fromOffset(m.pad, fy)
		rule.Size = UDim2.fromOffset(inner, 1)
		local buyW = math.floor(inner * 0.52)
		local leftW = inner - buyW - m.gap
		local nameH = math.floor(m.buyH * 0.55)
		local priceH = m.buyH - nameH
		local nm = Make.text(right, "CarName", "", Theme.type.title, cream)
		nm.Position = UDim2.fromOffset(m.pad, fy + m.pad)
		nm.Size = UDim2.fromOffset(leftW, nameH)
		nm.TextScaled = true
		nm.TextTruncate = Enum.TextTruncate.None
		local nameCap = Instance.new("UITextSizeConstraint")
		nameCap.MaxTextSize = nameH
		nameCap.MinTextSize = 10
		nameCap.Parent = nm
		local priceRow = Make.frame(right, "Price")
		priceRow.Position = UDim2.fromOffset(m.pad, fy + m.pad + nameH)
		priceRow.Size = UDim2.fromOffset(leftW, priceH)
		local pl = Make.list(priceRow, false, 5)
		pl.VerticalAlignment = Enum.VerticalAlignment.Center
		local coin = Make.image(priceRow, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(math.floor(priceH * 0.7), math.floor(priceH * 0.7))
		local pt = Make.text(priceRow, "Number", "", Theme.type.number, Theme.color.gold)
		pt.LayoutOrder = 2
		pt.TextSize = math.floor(priceH * 0.8)
		pt.AutomaticSize = Enum.AutomaticSize.X
		pt.Size = UDim2.fromOffset(0, priceH)
		pt.TextTruncate = Enum.TextTruncate.None
		local buy = Button.new(right, {
			text = "",
			kind = "primary",
			width = buyW,
			height = m.buyH - lift,
			style = buttonStyle(m.buyH),
			sound = "",
			round = true,
			raised = true,
			onActivated = model.buy,
		})
		buy.root.Name = "Buy"
		buy.root.Position = UDim2.fromOffset(pw - m.pad - buyW, fy + m.pad + lift)

		-- The car's name and drive in the top row, after DEALERSHIP.
		local title = Make.frame(topRow, "Car")
		title.LayoutOrder = 2
		title.AutomaticSize = Enum.AutomaticSize.X
		title.Size = UDim2.fromOffset(0, rowH)
		Make.pad(title, 0, 0, 0, math.floor(m.name * 0.6))
		local tl = Make.list(title, false, 8)
		tl.VerticalAlignment = Enum.VerticalAlignment.Center
		local tn = Make.text(title, "Name", "", Theme.type.title, cream)
		tn.LayoutOrder = 1
		tn.TextSize = m.name
		tn.TextStrokeTransparency = 0.6
		tn.TextTruncate = Enum.TextTruncate.None
		tn.AutomaticSize = Enum.AutomaticSize.X
		tn.Size = UDim2.fromOffset(0, rowH)
		local chipH = math.floor(m.name * 0.78)
		local dc = Make.frame(title, "Drive", Theme.color.gold, 0)
		dc.LayoutOrder = 2
		dc.AutomaticSize = Enum.AutomaticSize.X
		dc.Size = UDim2.fromOffset(0, chipH)
		Make.corner(dc, Theme.radius.sm)
		local dt = Make.text(dc, "Words", "", Theme.type.label, Theme.color.goldInk)
		dt.TextSize = math.floor(chipH * 0.66)
		dt.AutomaticSize = Enum.AutomaticSize.X
		dt.Size = UDim2.fromOffset(0, chipH)
		dt.TextTruncate = Enum.TextTruncate.None
		Make.pad(dt, 0, 7, 0, 7)
		-- ROOM and LAYOUT right of BACK.
		pickers.Parent = root
		pickers.AnchorPoint = Vector2.new(0, 1)
		pickers.Position = UDim2.fromOffset(Chrome.backRight(touch) + m.gap + 4, foot - lift)

		-- The stat card at the left, RENT and TEST DRIVE under it, the two
		-- standing a little above the middle of the room beside the car.
		local sw = share(W, m.statCard)
		local bs = if touch then BIG_STAT.phone else BIG_STAT.pc
		local n = #model.statNames
		local sh = 2 * m.pad + n * bs.row + (n - 1) * bs.gap
		local groupH = sh + m.gap + m.pairH
		local sy = top + math.max(0, math.floor((overBack - top - groupH) * 0.42))
		local card = panelAt("Stats", mg, sy, sw, sh, Vector2.new(-40, 0))
		local paintStats = statRows(card, m.pad, m.pad, sw - 2 * m.pad, bs.row, false, bs.gap)
		actionPair(root, mg, sy + sh + m.gap, sw)

		table.insert(painters, function(car: Car, st: Status, nowCash: number)
			paintStats(car, st, nowCash)
			nm.Text = string.upper(car.name)
			pt.Text = Make.money(car.price)
			tn.Text = string.upper(car.name)
			dt.Text = car.drive
			local need = car.price - nowCash
			buy.setText(if need > 0 then `NEED {Make.money(need)} MORE` else `BUY {Make.money(car.price)}`)
		end)
		centre = (mg + sw + W - mg - pw) / 2
	else -- lineup
		-- The card runs the room's full height (the stat bars need it on a
		-- phone); the strip runs along the foot left of it, right of BACK.
		local iw = share(W, m.info)
		local ih = foot - top
		local right = panelAt("Panel", W - mg - iw, top, iw, ih, Vector2.new(40, 0))
		info(right, iw, ih, full)
		local cardH = math.clamp(math.floor((H - bodyY) * m.card.share), m.card.least, m.card.most)
		local cardW = math.floor(cardH * CARD.aspect)
		local stripTop = foot - cardH - 4
		local stripX = Chrome.backRight(touch) + m.gap
		local strip = scroller(root, "Strip", stripX, stripTop - 4, W - mg - iw - m.gap - stripX, cardH + 8, true)
		local row = Make.frame(strip, "Cards")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Position = UDim2.fromOffset(2, 4)
		row.Size = UDim2.fromOffset(0, cardH)
		local list = Make.list(row, false, 0)
		list.Padding = UDim.new(0, CARD.gap)
		for i, car in model.cars do
			addCard(row, car, cardW, cardH, i)
		end
		centre = (mg + W - mg - iw) / 2
	end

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
			root:Destroy()
		end,
	}
end

return DealerLot
