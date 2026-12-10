--!strict
-- The DEALERSHIP: round three's concept B, LINEUP, the one layout left (the
-- owner, 2026-12-10: "narrow to layout 2 - have the bottom scroll go the
-- whole way area, then for the right panel, decrease the vertical height to
-- be above the horizontal scroll. also polish and format everything in the
-- UI and just make it look way nicer/better. move back button to top left
-- for this one"). GALLERY, COMPARE and GARAGE (concepts A, C, D) and their
-- LAYOUT chip were removed that day.
--
--   the top row   DEALERSHIP beside Roblox's buttons, the ROOM and CARD
--                 chips; the cash in the corner
--   BACK          at the top left of the screen, under Roblox's button (the
--                 owner, same day: "put top left like below the roblox logo
--                 area"; every other menu keeps it at the foot)
--   the rail      every car for sale along the whole foot, margin to
--                 margin, on a panel of its own, scrolling sideways;
--                 ALL / SEDAN / SUV stand on its top edge at the left, as
--                 the store's tabs stand on its page
--   the card      over the rail at the right, in one of four formats on the
--                 CARD chip while the owner chooses (same day: "for the
--                 right side pannel think of some more ways/formats for
--                 it"; LocalPlayer attribute `DealerCard`):
--       stack     the name and chips, a hairline, the stat bars, the price,
--                 RENT and TEST DRIVE over BUY; the room between shared out
--                 evenly (the first, built before the ask)
--       plate     the name and chips on a cream nameplate, the stats as two
--                 tiles side by side (the number large, the bar under it),
--                 BUY (carrying the price) over RENT and TEST DRIVE
--       float     a short card at the top (name, chips, bars) and the
--                 buttons standing free over the room above the rail, the
--                 room seen between them; BUY carries the price (NEED ...
--                 MORE when short)
--       wide      a wide, low card in two columns (name, chips and price;
--                 the bars) over one row of RENT, TEST DRIVE and BUY, the
--                 car given the height
--
-- Every car is a straight raised tile (the garage's, Make.raiseBox: a dark
-- block over its lip, the car's picture, its drive in the top corner, its
-- name and price along the foot). Its highlights (same day: "make sure the
-- button heighlights work well"): the picked one turns the cream block with
-- dark words and grows a step, both eased; under a mouse an unpicked one
-- lights a step (Hover); a press sinks it about its middle, and a scroll
-- that starts on it lets it go, so a finger dragging the rail leaves no
-- tile pressed.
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
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Sound = require(UI:WaitForChild("Sound"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local Panel = require(Components:WaitForChild("Panel"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Borrowed = require(UI.Parent:WaitForChild("Borrowed"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local DealerLot = {}

export type Card = "stack" | "plate" | "float" | "wide"
local CARDS: { Card } = { "stack", "plate", "float", "wide" }
DealerLot.CARDS = CARDS
DealerLot.CARD_WORDS = { stack = "STACK", plate = "PLATE", float = "FLOAT", wide = "WIDE" }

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
	card: Card,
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
	nextCard: () -> (),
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
--   statTile    PLATE's stat tiles' height, least and most
--   tab         ALL / SEDAN / SUV: a tab's height and width
--   tile        the rail's tiles: height as a share of the room under the
--               top row, least and most; `railPad` inside the rail. Made a
--               step taller 2026-12-10 (the owner: "increase the height/
--               size of the bottom scroll menu by just a bit"; were 0.2,
--               72-88 on a phone and 0.17, 100-130 on a PC)
--   info        the card's width as a share of the room's, least and most;
--               `wide` WIDE's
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
		statTile = { least = 36, most = 54 },
		tab = 30,
		tabW = 82,
		tile = { share = 0.23, least = 82, most = 100 },
		railPad = 9,
		info = { share = 0.29, least = 232, most = 360 },
		wide = { share = 0.5, least = 380, most = 470 },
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
		statTile = { least = 54, most = 80 },
		tab = 38,
		tabW = 112,
		tile = { share = 0.19, least = 112, most = 146 },
		railPad = 12,
		info = { share = 0.26, least = 330, most = 420 },
		wide = { share = 0.42, least = 520, most = 640 },
	},
}
-- A tile's width for its height, the gap between tiles.
local CARD = { aspect = 1.75, gap = 8 }
-- A tile's insides, as shares of its face's height: the picture (its middle,
-- its height, of the width at most), the name's and price's line (their
-- size), the drive word's size, the padding.
local TILE = { photoY = 0.4, photoH = 0.58, photoW = 0.8, name = 0.17, word = 0.135, drive = 0.12, pad = 0.08 }
-- A tile's highlights: the picked one grows to Theme.pickScale (the rail's
-- padding leaves it room); under a mouse an unpicked face mixes this far
-- toward the hairline's colour and its edge turns gold at this transparency.
local LIT = { face = 0.35, edge = 0 }
-- The card's hairline shows only over a gap this tall (reference pixels).
local RULE_GAP = 12
-- PLATE: how far the nameplate's words stand in from its sides, and the stat
-- tiles' from theirs, so the name, the chips and the stat words share one
-- left edge (the tiles' stood 2 px left of the name's on a phone).
local PLATE_PAD = 10
-- ROOM and CARD: the dealership's two rooms and the card's four formats,
-- while the owner chooses.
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
	local light = Theme.raised.light
	local W, H = room.X, room.Y
	local mg = m.margin
	local lift = Theme.raisedLift

	local root = Make.frame(gui, "Dealer")
	root.Size = UDim2.fromOffset(W, H)
	Make.scale(root).Scale = s

	local painters: { Painter } = {}

	------------------------------------------------------------------
	-- The top row beside Roblox's buttons: the name, ROOM, CARD; the cash.
	------------------------------------------------------------------
	local chromeH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (mg + math.floor(chromeH / 2))
	local nameX = mg
	if up and model.rowLeft then
		nameX = math.max((model.rowLeft - gui.AbsolutePosition.X) / s, mg)
	end
	local topRow = Make.frame(root, "TopRow")
	topRow.AnchorPoint = Vector2.new(0, 0.5)
	topRow.AutomaticSize = Enum.AutomaticSize.X
	topRow.Position = UDim2.fromOffset(nameX, middle)
	topRow.Size = UDim2.fromOffset(0, math.max(chromeH, CHIP.h))
	local rowList = Make.list(topRow, false, 10)
	rowList.VerticalAlignment = Enum.VerticalAlignment.Center
	local head = Make.text(topRow, "Head", Loc.t("cars.dealer", nil, "DEALERSHIP"), Theme.type.title, cream)
	head.TextSize = m.name
	head.TextStrokeTransparency = 0.6
	head.TextTruncate = Enum.TextTruncate.None
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Size = UDim2.fromOffset(0, chromeH)
	head.LayoutOrder = 1
	local cash = Chrome.cash(root, touch, false, W, middle)
	cash.set(model.cash(), true)
	local bodyY = if up then 6 else mg + chromeH + 8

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
		b.Parent = topRow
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
	local cardAt = table.find(CARDS, model.card) or 1
	chip("Card", 3, `CARD {cardAt}/{#CARDS}`, DealerLot.CARD_WORDS[model.card], function()
		model.nextCard()
	end)

	local top = bodyY + 4
	local foot = H - mg

	-- BACK at the top left, under Roblox's button.
	local back = Chrome.back(root, "cars.dealer", touch, false, room, nil, model.back)
	back.AnchorPoint = Vector2.new(0, 0)
	back.Position = UDim2.fromOffset(mg, top)

	------------------------------------------------------------------
	-- The tiles: one per car for sale.
	------------------------------------------------------------------
	-- A tile: the face and its words repainted by `set` (picked, the word in
	-- the price's place, and whether that word is a rental's); `release`
	-- lets go of a press (a scroll started on it).
	type Shown = {
		car: Car,
		root: GuiObject,
		set: (picked: boolean, word: string, rented: boolean) -> (),
		release: () -> (),
	}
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
		-- The face stands its lip's lift over the tile's foot. The body is
		-- held by its middle, so a press and a pick scale it in place.
		local fh = h - lift
		local body = Make.frame(b, "Body")
		body.AnchorPoint = Vector2.new(0.5, 0.5)
		body.Position = UDim2.fromOffset(math.floor(w / 2), math.floor(h / 2))
		body.Size = UDim2.fromOffset(w, h)
		local scale = Make.scale(body)
		local faceBox = Make.frame(body, "Box")
		faceBox.Size = UDim2.fromOffset(w, fh)
		local face, lip = Make.raiseBox(faceBox, Theme.color.block, Theme.color.lip, Theme.radius.md)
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

		-- The highlights: picked, under the mouse, pressed.
		local picked: boolean? = nil
		local lit = false
		local pressed: InputObject? = nil
		local function rescale()
			local goal = (if picked then Theme.pickScale else 1) * (if pressed then Theme.pressScale else 1)
			Motion.play(scale, if pressed then Theme.motion.pressDown else Theme.motion.pick, { Scale = goal })
		end
		local function faceColour(): Color3
			if picked then
				return light.foot
			end
			return if lit then Theme.color.block:Lerp(Theme.color.line, LIT.face) else Theme.color.block
		end
		local function repaintFace(instant: boolean)
			local colour = faceColour()
			if instant then
				face.BackgroundColor3 = colour
			else
				Motion.play(face, Theme.motion.fade, { BackgroundColor3 = colour })
			end
			lip.BackgroundColor3 = if picked then light.lip else Theme.color.lip
			edge.Transparency = if picked then 1 elseif lit then LIT.edge else 0.35
			edge.Color = if lit and not picked then Theme.color.gold else Theme.color.line
		end
		local function release()
			if pressed then
				pressed = nil
				rescale()
			end
		end
		b.InputBegan:Connect(function(input: InputObject)
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
				pressed = input
				rescale()
			end
		end)
		-- Let go anywhere: a finger that slid off still ends the press.
		local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
			local p = pressed
			if p and (input == p or (p.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
				release()
			end
		end)
		b.Destroying:Once(function()
			ended:Disconnect()
		end)
		Hover.watch(b, function(o: boolean)
			if o and not lit and not picked then
				Sound.play("tick")
			end
			lit = o
			repaintFace(false)
		end)
		b.Activated:Connect(function()
			release()
			model.pick(car.id)
		end)
		local entry: Shown = {
			car = car,
			root = b,
			release = release,
			set = function(on: boolean, text: string, rented: boolean)
				local first = picked == nil
				if picked ~= on then
					picked = on
					repaintFace(first)
					if first then
						scale.Scale = if on then Theme.pickScale else 1
					else
						rescale()
					end
				end
				local ink = if on then light.ink else cream
				name.TextColor3 = ink
				drive.TextColor3 = ink
				word.Text = text
				word.TextColor3 = if on then light.ink elseif rented then Theme.color.owned else Theme.color.gold
				coin.Visible = not rented
			end,
		}
		table.insert(shown, entry)
	end

	local function scroller(parent: GuiObject, name: string, x: number, y: number, w: number, h: number): ScrollingFrame
		local sc = Instance.new("ScrollingFrame")
		sc.Name = name
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.ScrollBarThickness = 0
		sc.ScrollingDirection = Enum.ScrollingDirection.X
		sc.AutomaticCanvasSize = Enum.AutomaticSize.X
		sc.CanvasSize = UDim2.new()
		sc.Position = UDim2.fromOffset(x, y)
		sc.Size = UDim2.fromOffset(w, h)
		Make.solid(sc)
		sc.Parent = parent
		return sc
	end

	------------------------------------------------------------------
	-- The card's pieces, each with its painter.
	------------------------------------------------------------------
	local hot = Theme.raised.primary.top
	local low = Theme.raised.primary.foot
	local function paintPieces(pieces: { Frame }, value: number)
		for k, p in pieces do
			local on = k <= value
			p.BackgroundColor3 = if on then low:Lerp(hot, 1 - (k - 1) / (BAR.pieces - 1)) else Theme.color.lip
			p.BackgroundTransparency = if on then 0 else 0.25
		end
	end

	-- The stat rows: the word, ten pieces, the number.
	local function statRows(parent: GuiObject, x: number, y: number, w: number, rowH: number, rowGap: number)
		local wordW = math.floor(w * 0.42)
		local numW = math.floor(rowH * 1.1)
		local barX = x + wordW
		local barW = w - wordW - numW - 4
		local pieceW = (barW - (BAR.pieces - 1) * BAR.gap) / BAR.pieces
		local pieceH = math.floor(rowH * 0.62)
		type Row = { pieces: { Frame }, number: TextLabel }
		local rows: { Row } = {}
		for i, word in model.statNames do
			local ry = y + (i - 1) * (rowH + rowGap)
			local t = Make.text(parent, `Stat{i}`, word, Theme.type.title, cream)
			t.TextSize = math.floor(rowH * 0.82)
			t.Position = UDim2.fromOffset(x, ry)
			t.Size = UDim2.fromOffset(wordW - 4, rowH)
			local pieces: { Frame } = {}
			for k = 1, BAR.pieces do
				local p = Make.frame(parent, `Stat{i}_{k}`, Theme.color.lip, 0.25)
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
		table.insert(painters, function(car: Car)
			local v = model.stats(car.id)
			for i, r in rows do
				paintPieces(r.pieces, v[i] or 0)
				r.number.Text = tostring(v[i] or 0)
			end
		end)
	end

	-- PLATE's stat tiles, side by side in (x, y, w, h): a dark block, the
	-- word at its top left, the number large in gold at its top right, the
	-- ten pieces along its foot; `padX` in from its sides.
	local function statTiles(parent: GuiObject, x: number, y: number, w: number, h: number, padX: number)
		local n = #model.statNames
		local tw = math.floor((w - (n - 1) * m.gap) / n)
		local inPad = math.max(math.floor(h * 0.16), 5)
		local barH = math.max(math.floor(h * 0.14), 4)
		local topH = h - 2 * inPad - barH - math.floor(inPad * 0.5)
		type Tile = { pieces: { Frame }, number: TextLabel }
		local tiles: { Tile } = {}
		for i, word in model.statNames do
			local t = Make.frame(parent, `StatTile{i}`, Theme.color.block, 0)
			t.Position = UDim2.fromOffset(x + (i - 1) * (tw + m.gap), y)
			t.Size = UDim2.fromOffset(tw, h)
			Make.corner(t, Theme.radius.sm)
			Make.stroke(t, Theme.color.line, Theme.stroke.hair, 0.35)
			local wd = Make.text(t, "Word", word, Theme.type.title, cream)
			wd.Position = UDim2.fromOffset(padX, inPad)
			wd.Size = UDim2.fromOffset(math.floor((tw - 2 * padX) * 0.72), topH)
			wd.TextScaled = true
			wd.TextTruncate = Enum.TextTruncate.None
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = math.max(math.floor(topH * 0.6), 8)
			cap.MinTextSize = 8
			cap.Parent = wd
			local num = Make.text(t, "Number", "", Theme.type.numberBig, Theme.color.gold)
			num.TextSize = topH
			num.AnchorPoint = Vector2.new(1, 0)
			num.Position = UDim2.fromOffset(tw - padX, inPad)
			num.Size = UDim2.fromOffset(math.floor((tw - 2 * padX) * 0.28), topH)
			num.TextXAlignment = Enum.TextXAlignment.Right
			local barW = tw - 2 * padX
			local pieceW = (barW - (BAR.pieces - 1) * BAR.gap) / BAR.pieces
			local pieces: { Frame } = {}
			for k = 1, BAR.pieces do
				local p = Make.frame(t, `Piece{k}`, Theme.color.lip, 0.25)
				p.Position = UDim2.fromOffset(math.floor(padX + (k - 1) * (pieceW + BAR.gap)), h - inPad - barH)
				p.Size = UDim2.fromOffset(math.floor(pieceW), barH)
				Make.corner(p, 2)
				pieces[k] = p
			end
			tiles[i] = { pieces = pieces, number = num }
		end
		table.insert(painters, function(car: Car)
			local v = model.stats(car.id)
			for i, tile in tiles do
				paintPieces(tile.pieces, v[i] or 0)
				tile.number.Text = tostring(v[i] or 0)
			end
		end)
	end

	-- The car's name, as large as `h` and scaled down to fit `w`.
	local function nameText(parent: GuiObject, x: number, y: number, w: number, h: number, ink: Color3)
		local t = Make.text(parent, "CarName", "", Theme.type.hero, ink)
		t.Position = UDim2.fromOffset(x, y)
		t.Size = UDim2.fromOffset(w, h)
		t.TextScaled = true
		t.TextTruncate = Enum.TextTruncate.None
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = h
		cap.MinTextSize = 12
		cap.Parent = t
		table.insert(painters, function(car: Car)
			t.Text = string.upper(car.name)
		end)
	end

	-- The chips: the drive, the body, a rental's clock; each a straight
	-- dark block as wide as its words.
	local function chipRow(parent: GuiObject, x: number, y: number, w: number)
		local chips = Make.frame(parent, "Chips")
		chips.Position = UDim2.fromOffset(x, y)
		chips.Size = UDim2.fromOffset(w, m.chip)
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
		table.insert(painters, function(car: Car, st: Status)
			driveText.Text = car.drive
			bodyText.Text = car.body
			rentChip.Visible = st.rentLeft ~= nil
			if st.rentLeft then
				rentText.Text = `RENTED {Borrowed.clock(st.rentLeft)}`
			end
		end)
	end

	-- The price: the coin and the number in gold from the left; what is
	-- short at the right of `w`.
	local function priceRow(parent: GuiObject, x: number, y: number, w: number, h: number)
		local row = Make.frame(parent, "Price")
		row.Position = UDim2.fromOffset(x, y)
		row.Size = UDim2.fromOffset(w, h)
		local list = Make.list(row, false, 6)
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		local coin = Make.image(row, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(math.floor(h * 0.8), math.floor(h * 0.8))
		local pt = Make.text(row, "Number", "", Theme.type.numberBig, Theme.color.gold)
		pt.LayoutOrder = 2
		pt.TextSize = h
		pt.AutomaticSize = Enum.AutomaticSize.X
		pt.Size = UDim2.fromOffset(0, h)
		pt.TextTruncate = Enum.TextTruncate.None
		local short = Make.text(parent, "Short", "", Theme.type.label, Theme.color.error)
		short.TextSize = math.floor(h * 0.55)
		short.AnchorPoint = Vector2.new(1, 0)
		short.Position = UDim2.fromOffset(x + w, y)
		short.Size = UDim2.fromOffset(math.floor(w * 0.5), h)
		short.TextXAlignment = Enum.TextXAlignment.Right
		table.insert(painters, function(car: Car, _st: Status, nowCash: number)
			local need = car.price - nowCash
			pt.Text = Make.money(car.price)
			short.Text = if need > 0 then `NEED {Make.money(need)} MORE` else ""
		end)
	end

	local function buttonStyle(bh: number): Theme.TextStyle
		return { font = Theme.type.button.font, size = math.floor(bh * 0.4) }
	end
	-- A button's words scale down to fit it rather than spill out.
	local function fit(b: Button.Button, size: number)
		b.label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = size
		cap.MinTextSize = 8
		cap.Parent = b.label
		Make.pad(b.label, 0, 6, 0, 6)
	end

	-- RENT (or DRIVE, rented) and TEST DRIVE (or more time, rented) side
	-- by side, `w` wide and `bh` tall at (x, y) in `parent`.
	local function actionPair(parent: GuiObject, x: number, y: number, w: number, bh: number)
		local pairW = math.floor((w - m.gap) / 2)
		local style = buttonStyle(m.pairH)
		local second = Button.new(parent, {
			text = "",
			kind = "light",
			width = pairW,
			height = bh - lift,
			style = style,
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
		fit(second, style.size)
		local third = Button.new(parent, {
			text = "",
			kind = "block",
			width = pairW,
			height = bh - lift,
			style = style,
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
		fit(third, style.size)
		table.insert(painters, function(car: Car, st: Status, _cash: number)
			if st.rentLeft then
				second.setText(Loc.t("dealer.drive", nil, "DRIVE"))
				third.setText(`+{model.rentMinutes} MIN  {Make.money(car.rent)}`)
				third.setEnabled(true)
			else
				second.setText(`{Loc.t("dealer.rent", nil, "RENT")} {Make.money(car.rent)}`)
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

	-- The one orange BUY; `short`: saying what is short where the card has
	-- no price row (FLOAT).
	local function buyButton(parent: GuiObject, x: number, y: number, w: number, bh: number, short: boolean?)
		local style = buttonStyle(m.buyH)
		local b = Button.new(parent, {
			text = "",
			kind = "primary",
			width = w,
			height = bh - lift,
			style = style,
			sound = "",
			round = true,
			raised = true,
			onActivated = model.buy,
		})
		b.root.Name = "Buy"
		b.root.Position = UDim2.fromOffset(x, y + lift)
		fit(b, style.size)
		table.insert(painters, function(car: Car, _st: Status, nowCash: number)
			local need = car.price - nowCash
			b.setText(if short and need > 0 then `NEED {Make.money(need)} MORE` else `BUY {Make.money(car.price)}`)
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

	-- A stretch `region` tall holding the stat rows and `rest` more, in
	-- three even gaps: the rows' height (thinner where it is short), their
	-- block's height, the gap.
	local function spread(region: number, rest: number): (number, number, number)
		local n = #model.statNames
		local rowH = math.min(m.stat, math.floor((region - rest - 3 * m.spread - (n - 1) * m.statGap) / n))
		local statsH = n * rowH + (n - 1) * m.statGap
		return rowH, statsH, math.floor((region - statsH - rest) / 3)
	end
	-- A hairline `long` reference pixels long from (x, y), across or down,
	-- one device pixel thick whatever the screen's scale: drawn 1 reference
	-- pixel thick under a scale below 1 (a phone's), its two edges can round
	-- to the same pixel and the line is not drawn (FLOAT's measured 0 px
	-- tall at 750x323, 2026-12-10). So it is sized in device pixels and
	-- scaled back.
	local function hairline(parent: GuiObject, name: string, x: number, y: number, long: number, down: boolean)
		local r = Make.frame(parent, name, Theme.color.line, 0.35)
		r.Position = UDim2.fromOffset(x, y)
		if s < 1 then
			local run = math.floor(long * s + 0.5)
			r.Size = if down then UDim2.fromOffset(1, run) else UDim2.fromOffset(run, 1)
			Make.scale(r).Scale = 1 / s
		else
			r.Size = if down then UDim2.fromOffset(1, long) else UDim2.fromOffset(long, 1)
		end
	end
	-- The hairline under the chips, where the gap gives it air (not on a
	-- short phone card, where it would sit on the chips).
	local function rule(parent: GuiObject, x: number, y: number, w: number, g: number)
		if g >= RULE_GAP then
			hairline(parent, "Rule", x, y + math.floor(g / 2), w, false)
		end
	end

	------------------------------------------------------------------
	-- The rail along the whole foot, the tabs on its top edge.
	------------------------------------------------------------------
	local tileH = math.clamp(math.floor((H - bodyY) * m.tile.share), m.tile.least, m.tile.most)
	local tileW = math.floor(tileH * CARD.aspect)
	local rp = m.railPad
	local railH = rp + tileH + rp
	local railTop = foot - railH
	local rail = panelAt("Rail", mg, railTop, W - 2 * mg, railH, Vector2.new(0, 40))
	local stripW = W - 2 * mg - 2 * rp
	local strip = scroller(rail, "Strip", rp, 0, stripW, railH)
	-- The tiles a step in from the strip's ends, so the first and last have
	-- room to grow when picked.
	local ends = 6
	local row = Make.frame(strip, "Cards")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Position = UDim2.fromOffset(0, rp)
	row.Size = UDim2.fromOffset(0, tileH)
	local list = Make.list(row, false, CARD.gap)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	Make.pad(row, 0, ends, 0, ends)
	for i, car in model.cars do
		addCard(row, car, tileW, tileH, i)
	end
	-- A scroll that starts under a finger lets go of the tile it began on.
	strip:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
		for _, e in shown do
			e.release()
		end
	end)

	local function filter(id: string)
		for _, e in shown do
			e.root.Visible = id == "ALL" or e.car.body == id
		end
		strip.CanvasPosition = Vector2.zero
	end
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
	bar.root.Position = UDim2.fromOffset(mg + rp, railTop - m.tab - 4 + lift)
	bar.set({
		{ id = "ALL", label = Loc.t("dealer.all", nil, "ALL") },
		{ id = "SEDAN", label = Loc.t("dealer.sedan", nil, "SEDAN") },
		{ id = "SUV", label = Loc.t("dealer.suv", nil, "SUV") },
	})
	bar.pick("ALL", true)
	if not Motion.calm() then
		Motion.arrive(bar.root, Vector2.new(0, 40))
	end

	------------------------------------------------------------------
	-- The card, in the format on the CARD chip, at the right between the
	-- top row and a gap over the rail.
	------------------------------------------------------------------
	local below = railTop - m.gap
	local iw = if model.card == "wide" then share(W, m.wide) else share(W, m.info)
	local cx = W - mg - iw
	local pad = m.pad
	local innerW = iw - 2 * pad
	local from = Vector2.new(40, 0)
	local chipY = pad + m.carName + 6
	local headH = chipY + m.chip

	if model.card == "plate" then
		-- The nameplate, the stat tiles, BUY over the pair.
		local ih = below - top
		local card = panelAt("Panel", cx, top, iw, ih, from)
		local plateH = 8 + m.carName + 4 + m.chip + 8
		local plate = Make.frame(card, "Plate")
		plate.Position = UDim2.fromOffset(pad, pad)
		plate.Size = UDim2.fromOffset(innerW, plateH)
		Make.raiseBox(plate, light.foot, light.lip, Theme.radius.md)
		nameText(plate, PLATE_PAD, 8, innerW - 2 * PLATE_PAD, m.carName, light.ink)
		chipRow(plate, PLATE_PAD, 8 + m.carName + 4, innerW - 2 * PLATE_PAD)
		local pairY = ih - pad - m.pairH
		local fromY = pad + plateH + lift
		-- The tiles and BUY between the nameplate and the pair (no price
		-- row: BUY carries the price, and what is short). Three gaps: on a
		-- phone, where the card is short, all three alike (were 6, 6 and 8
		-- reference pixels: the buttons stood further apart than the tiles
		-- from them); where there is air, BUY keeps `gap` over the pair and
		-- the tiles stand in the middle of the rest.
		local free = pairY - fromY - m.buyH
		local tH = math.clamp(free - 3 * m.spread, m.statTile.least, m.statTile.most)
		local between = math.clamp(math.floor((free - tH) / 3), 2, m.gap)
		local buyY = pairY - between - m.buyH
		local g = math.max(math.floor((buyY - fromY - tH) / 2), 2)
		statTiles(card, pad, fromY + g, innerW, tH, PLATE_PAD)
		buyButton(card, pad, buyY, innerW, m.buyH, true)
		actionPair(card, pad, pairY, innerW, m.pairH)
	elseif model.card == "float" then
		-- The buttons free over the room above the rail; a short card at
		-- the top with the name, chips and bars (no price row: BUY carries
		-- the price, and what is short).
		local buyY = below - m.buyH
		local pairY = buyY - m.gap - m.pairH
		local n = #model.statNames
		local natural = headH + 2 * (m.spread + 6) + n * m.stat + (n - 1) * m.statGap + pad
		local ih = math.min(natural, pairY - m.gap - top)
		local card = panelAt("Panel", cx, top, iw, ih, from)
		nameText(card, pad, pad, innerW, m.carName, cream)
		chipRow(card, pad, chipY, innerW)
		local region = ih - pad - headH
		local rowH = math.min(m.stat, math.floor((region - 2 * m.spread - (n - 1) * m.statGap) / n))
		local statsH = n * rowH + (n - 1) * m.statGap
		local g = math.floor((region - statsH) / 2)
		rule(card, pad, headH, innerW, g)
		statRows(card, pad, headH + g, innerW, rowH, m.statGap)
		actionPair(root, cx, pairY, iw, m.pairH)
		buyButton(root, cx, buyY, iw, m.buyH, true)
	elseif model.card == "wide" then
		-- Two columns (name, chips, price | the bars) over one row of RENT,
		-- TEST DRIVE and BUY.
		local leftW = math.floor(innerW * 0.46)
		local rightX = pad + leftW + 2 * m.gap
		local rightW = iw - pad - rightX
		local colH = headH - pad + 8 + m.price
		local by = pad + colH + m.gap + 4
		local ih = by + m.buyH + pad
		local card = panelAt("Panel", cx, top, iw, ih, from)
		nameText(card, pad, pad, leftW, m.carName, cream)
		chipRow(card, pad, chipY, leftW)
		priceRow(card, pad, pad + colH - m.price, leftW, m.price)
		hairline(card, "Divide", pad + leftW + m.gap, pad, colH, true)
		local n = #model.statNames
		local rowGap = m.statGap * 2
		local rowH = math.min(m.stat + 4, math.floor((colH - (n - 1) * rowGap) / n))
		local statsH = n * rowH + (n - 1) * rowGap
		statRows(card, rightX, pad + math.floor((colH - statsH) / 2), rightW, rowH, rowGap)
		local buyW = math.floor(innerW * 0.38)
		actionPair(card, pad, by, innerW - buyW - m.gap, m.buyH)
		buyButton(card, pad + innerW - buyW, by, buyW, m.buyH)
	else -- stack
		-- The name and chips at the top, the pair over BUY at the foot, the
		-- bars and the price between in three even gaps.
		local ih = below - top
		local card = panelAt("Panel", cx, top, iw, ih, from)
		nameText(card, pad, pad, innerW, m.carName, cream)
		chipRow(card, pad, chipY, innerW)
		local buyY = ih - pad - m.buyH
		local pairY = buyY - m.gap - m.pairH
		local rowH, statsH, g = spread(pairY - headH, m.price)
		rule(card, pad, headH, innerW, g)
		statRows(card, pad, headH + g, innerW, rowH, m.statGap)
		priceRow(card, pad, headH + g + statsH + g, innerW, m.price)
		actionPair(card, pad, pairY, innerW, m.pairH)
		buyButton(card, pad, buyY, innerW, m.buyH)
	end
	local centre = (mg + cx) / 2

	-- The picked car's tile in the middle of the rail as the screen opens,
	-- once the rail's canvas has its size (set before, it is clamped to 0).
	local function reveal()
		local id = model.picked()
		for i, car in model.cars do
			if car.id == id then
				local x = ends + (i - 1) * (tileW + CARD.gap) - math.floor((stripW - tileW) / 2)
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
