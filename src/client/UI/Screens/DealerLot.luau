--!strict
-- The DEALERSHIP: round three's concept B, LINEUP, the one layout left (the
-- owner, 2026-12-10: "narrow to layout 2 - have the bottom scroll go the
-- whole way area, then for the right panel, decrease the vertical height to
-- be above the horizontal scroll. also polish and format everything in the
-- UI and just make it look way nicer/better. move back button to top left
-- for this one"). GALLERY, COMPARE and GARAGE (concepts A, C, D) and their
-- LAYOUT chip were removed that day.
--
--   the top row   DEALERSHIP beside Roblox's buttons; the cash in the corner
--   BACK          at the top left of the screen, under Roblox's button (the
--                 owner, same day: "put top left like below the roblox logo
--                 area"; every other menu keeps it at the foot)
--   the menu      2026-12-24: five ways to sort and filter, on trial
--                 (DealerMenus, attribute DealerMenu), and seven card looks
--                 (CarTiles, DealerCards); the ALL / SEDAN / SUV below is
--                 the history of the fifth, TABS
--   the rail      every car for sale along the whole foot, margin to
--                 margin, on a panel of its own, scrolling sideways;
--                 ALL / SEDAN / SUV stand on its top edge at the left, as
--                 the store's tabs stand on its page. The tab tapped takes
--                 the highlight, and a car of that kind the tile's: where
--                 the picked car is not of the kind, its first is picked
--                 (the owner, same day: "make sure the button hilighting
--                 works for when i select sedan suv etc": the highlight
--                 had stayed on ALL, and the rail could show no picked
--                 tile)
--   the card      over the rail at the right: the name and chips on a
--                 cream nameplate, the stats as two tiles side by side (the
--                 number large, the bar under it), BUY (carrying the price,
--                 NEED ... MORE when short) over RENT and TEST DRIVE. The
--                 owner's pick of four formats (2026-12-10: "lock in card
--                 2/4"); STACK, FLOAT and WIDE and their CARD chip were
--                 removed that day (last in commit cbe7dec), and the ROOM
--                 chip with them (the room is the Atrium View; the Golden
--                 View is kept in GarageThemes).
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
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Admin = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Admin"))
local AdminConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AdminConfig"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Sound = require(UI:WaitForChild("Sound"))
local Shine = require(UI:WaitForChild("Shine"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local ExtraSwitch = require(Components:WaitForChild("ExtraSwitch"))
local Panel = require(Components:WaitForChild("Panel"))
local Tick = require(Components:WaitForChild("Tick"))
local CarTiles = require(Components:WaitForChild("CarTiles"))
local DealerMenus = require(Components:WaitForChild("DealerMenus"))
local TierMark = require(Components:WaitForChild("TierMark"))
local Borrowed = require(UI.Parent:WaitForChild("Borrowed"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local DealerLot = {}

export type Car = {
	id: string,
	name: string,
	drive: string, -- RWD | FWD | AWD
	body: string, -- SEDAN | SUV
	price: number,
	rent: number,
	image: string?,
	-- common | rare | epic | legendary (Shop.carClass).
	class: string,
	-- What a VIP pays, where that is worth saying to who is not one.
	vipPrice: number?,
	-- Yours already: listed after the cars for sale, ticked (the owner,
	-- 2026-12-16: "show the ones i already own but at the end of the menu
	-- just put a tick icon top right like in the drive shift menu").
	owned: boolean?,
	-- The pack it comes with, when only a pack has it: no cash price, no
	-- rent, and BUY goes to the pack (2026-12-22).
	pack: string?,
}
-- What the car picked is to you now: seconds left on a rental of it,
-- seconds before it may be test driven again, and whether it is yours.
export type Status = { rentLeft: number?, againIn: number?, owned: boolean? }
export type Model = {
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
	-- `quiet`: no sound of its own (a tab's tap picked it).
	-- `near`: its neighbours on the list, the likeliest next.
	pick: (id: string, quiet: boolean?, near: { string }?) -> (),
	buy: () -> (),
	rent: () -> (),
	testDrive: () -> (),
	drive: () -> (),
	back: () -> (),
	-- The list's order (ShopConfig.carSorts): which it is in, and the next
	-- one, which answers with the cars' ids in it.
	sorted: () -> string,
	sort: () -> { string },
	-- To the VIP pack's showroom.
	vip: () -> (),
	-- The piece that comes off a car (DRIFT KIT, BUMPER): which one `id` has,
	-- if any; whether it is on the car shown; on or off.
	extra: { slot: (id: string) -> string?, on: () -> boolean, flip: () -> () },
}
export type View = {
	root: Frame,
	scale: number,
	-- Where the car's middle should stand, of the screen's width right of
	-- centre: the middle of the room the card leaves it.
	offset: number,
	-- A PC's layouts with the list at the right (GarageConfig.dealer.pc).
	listRight: boolean,
	paint: () -> (),
	destroy: () -> (),
}

-- Reference pixels, a phone's and a PC's.
--   margin      from the room's edges
--   name        the top row's name (the daily case's size)
--   pad         inside the card
--   carName     the car's name on the card, at most
--   chip        a chip's height (drive, body, the rental's clock)
--   buyH, pairH BUY's height, and RENT's and TEST DRIVE's (a finger's on a
--               phone); `gap` between them and between the card and rail
--   spread      the least room between the card's sections
--   statTile    the stat tiles' height, least and most
--   tab         the height of the menu's row (DealerMenus)
--   tile        the rail's tiles: height as a share of the room under the
--               top row, least and most; `railPad` inside the rail. Made a
--               step taller 2026-12-10 (the owner: "increase the height/
--               size of the bottom scroll menu by just a bit"; were 0.2,
--               72-88 on a phone and 0.17, 100-130 on a PC), and a step
--               again the same day ("slighting increaase the size of the
--               bottom scroll menu a bit"; were 0.23, 82-100 and 0.19,
--               112-146)
--   info        the card's width as a share of the room's, least and most
local M = {
	phone = {
		margin = 12,
		name = 24,
		pad = 12,
		carName = 30,
		chip = 22,
		buyH = 46,
		pairH = 42,
		gap = 8,
		spread = 6,
		statTile = { least = 36, most = 54 },
		tab = 30,
		tile = { share = 0.245, least = 88, most = 106 },
		railPad = 9,
		info = { share = 0.29, least = 232, most = 360 },
	},
	pc = {
		margin = 24,
		name = 30,
		pad = 18,
		carName = 42,
		chip = 28,
		buyH = 58,
		pairH = 50,
		gap = 10,
		spread = 10,
		statTile = { least = 54, most = 80 },
		tab = 38,
		tile = { share = 0.2, least = 118, most = 154 },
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
-- A tile's highlights: the picked one grows to Theme.pickScale (the rail's
-- padding leaves it room); under a mouse an unpicked face mixes this far
-- toward the hairline's colour and its edge turns gold at this transparency.
local LIT = { face = 0.35, edge = 0 }
-- The picked tile's cream rim where its look keeps its own ground.
local PICK_RIM = 3
-- How far the nameplate's words stand in from its sides, and the stat
-- tiles' from theirs, so the name, the chips and the stat words share one
-- left edge (the tiles' stood 2 px left of the name's on a phone).
local PLATE_PAD = 10
-- The stat bars: ten pieces, filled from the primary's top colour to its
-- foot's, the rest dark.
local BAR = { pieces = 10, gap = 2 }
-- The gap between stats in a PC's line, in gaps.
local STAT_GAP = 3
-- How far the name's letters stand over their label's foot, of their size
-- (measured 2026-12-17: 7.7 of 41.4 real px).
local NAME_BASE = 0.19

-- A PC's layout, RAIL (the owner, 2026-12-16, of the generated rounds: "for
-- dealership this looks ok, but i think it can be rows of 3, and the room
-- can just be moved a little bit to the left, then for the bottom thing,
-- make much better looking options they really dont need to be wrapped in a
-- box"; then variants of it, nine in all on a Studio chip: PLATE, FLOOR,
-- COLUMN, RAIL, TOP, CENTRE, SIDE, DOCK and the phone's BEFORE; then "lets
-- go with option 4, rail", the others and the chip removed): the cars three
-- across in a panel at the right, ALL / SEDAN / SUV over them, the car in
-- the room left of it; under the car, over a fade of the floor and with no
-- panel round them, the name and the stats over a thin gold line, TEST
-- DRIVE, RENT and BUY hanging under its far end. A phone keeps the rail and
-- card.
-- What finds a car among them stands over the list: DealerMenus, in the
-- versions the owner is choosing from. A shelf's or a collection's heading,
-- where the menu asks for one: on a PC a line over its rows (`h`, with `gap`
-- under it and `over` it), on a phone a block as tall as the tiles beside its
-- first (`w`); `word` its size.
local HEAD = { h = 24, gap = 6, over = 8, w = 24, word = 19, line = 3 }
-- The buttons that walk the looks (CarTiles, DealerMenus).
-- `right`: on a phone, how far their end is kept from the page's, for the cash.
local CHIP = { w = 176, wPhone = 142, h = 30, gap = 6, right = 182 }
-- How far the cash in hand reaches toward a car it does not buy yet: a line
-- along its tile's foot, its height and its middle's place in the padding,
-- and its lift on a SIGN tile, off the board's white line.
local REACH = { h = 3, at = 0.5, sign = 4 }
-- How far over the words a class's stripes fade out, of the tile's height.
local STRIPE_FADE = 0.22
-- Reference pixels.
--   list     the list panel's width, of the room's, least and most
--   listPad  inside it
--   tall     a tile's height for its width, least and most
--   rows     the rows in sight the tiles are made for
--   bigName  the car's name on the floor, at most
--   statH    a stat in a line: its word and number over its pieces
--   statW    one stat's width in that line, at most (two were 440 with
--            their gap; one, after DRIFT went, would have run 440 alone)
--   rowW     a row of the three buttons, at most
--   fade     the floor's fade: its height of the room's, and how see-
--            through at the foot
--   rule     the rail's gold line: thickness, see-through
--   side     from the floor's pieces to the list
local PC = {
	list = { share = 0.4, least = 460, most = 600 },
	listPad = 12,
	tall = { least = 0.85, most = 1.12 },
	rows = 3.3, -- the rows in sight, where the tiles' heights allow
	bigName = 66,
	-- The stat, the whole piece larger (2026-12-17: its word was 16 beside
	-- a name of 66 at 40 and 205; a quarter larger, 50 and 256, then the
	-- owner: "make the stat slightly smaller").
	statH = 45,
	statW = 230,
	rowW = 640,
	fade = { h = 0.36, foot = 0.25 },
	rule = { h = 2, see = 0.15 },
	side = 28,
	-- From the list's top to the first of a menu's tabs on its edge (EdgeTabs).
	edgeTop = 18,
	-- From the cash chip's foot to the list's edge, and the least room over
	-- the tabs inside it (the tabs level with BACK's top).
	cashGap = 6,
	topPadLeast = 6,
	-- The keys' binding, over the car's own (Garage/Looks/Keys' PRIORITY).
	keys = Enum.ContextActionPriority.High.Value + 50,
	-- The list's end shadows: their height of a tile's, see-through at
	-- their middle and dark end; a mouse's travel before it drags (real px).
	ends = { share = 0.45, mid = 0.55, dark = 0.15, slop = 8 },
	-- The dusk behind the name and the cash over the room's bright ceiling:
	-- its height of the room's under the top row, see-through at the top.
	sky = { h = 0.12, top = 0.5 },
}
-- An owned car's tick on its tile: the disc's size of the old drive word's
-- height, and its inset from the face's top and right edges, alike (the
-- owner, 2026-12-16: "make sure the tick icon is better aligned to the
-- corner and equedistant from both sides"; at 1024 x 603 it stood about
-- 2 real px from the face's top and 10 from its right, then 8 and 8 at
-- 0.8; then "move it a tiny tiny bit more into the corner": 0.6, 5.6 and 5.6),
-- of the tile's padding.
local TICK = { size = 1.7, inset = 0.6 }
-- A grid tile's insides, as TILE's: the name over the price, both at the
-- left.
local GRID_TILE = { photoY = 0.4, photoH = 0.54, photoW = 0.9, name = 0.115, word = 0.1, drive = 0.085, pad = 0.07 }
-- A PC's wide one (a shelf of one or two: the packs' cars, the legendaries):
-- the car larger, the name and the price on one line.
local WIDE_TILE = { photoY = 0.4, photoH = 0.68, photoW = 0.86, name = 0.13, word = 0.115, drive = 0.085, pad = 0.07 }

-- The BUMPER or DRIFT KIT switch (the owner, 2026-12-23: "also show the bumper
-- on/off button for it"): a straight dark block, its icon at the left. `w`:
-- its width in a PC's row and over a phone's rail, the word over the switch;
-- from `line` wide (a phone card's whole row) the switch stands at the right
-- end of the word's line instead.
local EXTRA = { w = 130, line = 160, icon = 28, pad = 12, gap = 10, word = 15 }
-- The gold PACK button's light: a pass every so many seconds and its
-- strength (the garage's: FOOT.sheen).
local GILT = { every = 3.5, strength = 0.35 }

type Painter = (car: Car, st: Status, cash: number) -> ()
type Rect = { x: number, y: number, w: number, h: number }

-- An unseen button over `o`, `w` wide and a thumb's height, for one too low to
-- tap surely. `at`: which of its heights lies on `o`'s same one (0.5 the
-- middles, 1 the feet).
local function thumb(o: GuiObject, w: number, at: number, press: () -> ())
	local b = Instance.new("TextButton")
	b.Name = "Thumb"
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.AnchorPoint = Vector2.new(0.5, at)
	b.Position = UDim2.fromScale(0.5, at)
	b.Size = UDim2.fromOffset(w, Theme.minTarget)
	b.ZIndex = 5
	Make.solid(b)
	b.Parent = o
	b.Activated:Connect(press)
end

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
	-- The top row beside Roblox's buttons: the name; the cash.
	------------------------------------------------------------------
	local chromeH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (mg + math.floor(chromeH / 2))
	local nameX = Chrome.pageTitleX(gui, s, mg)
	-- Every page's name, the same on each (Chrome.pageTitle).
	local head = Chrome.pageTitle(root, "cars.dealer", "garage")
	head.Position = UDim2.fromOffset(nameX, middle)
	local cash = Chrome.cash(root, touch, false, W, middle)
	cash.set(model.cash(), true)
	local bodyY = if up then 6 else mg + chromeH + 8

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
		w: number,
		root: GuiObject,
		set: (picked: boolean, word: string, rented: boolean, pack: boolean?, reach: number?) -> (),
		release: () -> (),
	}
	local shown: { Shown } = {}
	-- The two after a car on the list and the one before it.
	local function nearTo(id: string): { string }
		local seen: { string } = {}
		for _, e in shown do
			if e.root.Visible then
				table.insert(seen, e.car.id)
			end
		end
		local i = table.find(seen, id) or 0
		local out: { string } = {}
		for _, k in { i + 1, i - 1, i + 2 } do
			if seen[k] then
				table.insert(out, seen[k])
			end
		end
		return out
	end
	-- A mouse drag on a PC's list moved it: the press it began with picks
	-- nothing (MY CARS' strip's rule, Menu's TAP_SLOP_PX).
	local dragMoved = false
	local function addCard(parent: GuiObject, car: Car, w: number, h: number, order: number, stacked: boolean?)
		local T = if stacked then GRID_TILE elseif touch then TILE else WIDE_TILE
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
		local pad = px(T.pad)
		-- The picture's real box: it is fitted into the room it has.
		local art = Make.painted[car.id]
		local wordsTop = fh - pad - px(T.name) - (if stacked then math.floor(px(T.word) * 1.3) else 0)
		local function photoBox(left: number, top: number): { x: number, y: number, w: number, h: number }
			-- Under a banner the car has less height, its roof a little over it.
			local bh = if top > 0 then math.min(px(T.photoH), wordsTop - top - 2) else px(T.photoH)
			local bw = math.min((w - left) * T.photoW, bh * 2.2)
			local ratio = if art then art.size.X / art.size.Y else bw / bh
			local pw = math.min(bw, bh * ratio)
			local ph = pw / ratio
			return { x = left + (w - left - pw) / 2, y = (if top > 0 then wordsTop - 2 - ph else px(T.photoY) - ph / 2), w = pw, h = ph }
		end
		-- What its class puts behind the car (CarTiles).
		local dress = CarTiles.dress(CarTiles.now(), body, if car.pack then "pack" else car.class, w, fh, photoBox(0, 0), wordsTop - math.floor(pad * 0.5))
		local box = photoBox(dress.left, dress.top)
		local textX = dress.left + pad
		-- What the words stand on: the tile's own colour, coming up over the
		-- look from the foot (no word stands on a stripe: a pack's gold word was
		-- lost on its gold foil), or a hard-edged band of it.
		local grounds: { Frame } = {}
		local footY = if dress.foot == "fade" then wordsTop - math.floor(fh * STRIPE_FADE) else wordsTop - math.floor(pad * 0.5)
		local footShade = Make.frame(body, "FootShade", Theme.color.block, if dress.foot == "clear" then 1 else 0)
		footShade.Position = UDim2.fromOffset(dress.left, footY)
		footShade.Size = UDim2.fromOffset(w - dress.left, fh - footY)
		Make.corner(footShade, Theme.radius.md)
		table.insert(grounds, footShade)
		if dress.foot == "fade" then
			local rise = Instance.new("UIGradient")
			rise.Rotation = 90
			rise.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new((wordsTop - footY) / (fh - footY), 0),
				NumberSequenceKeypoint.new(1, 0),
			})
			rise.Parent = footShade
		else
			-- Square at its head: only the tile's own corners are round.
			local square = Make.frame(body, "FootHead", Theme.color.block, footShade.BackgroundTransparency)
			square.Position = UDim2.fromOffset(0, footY)
			square.Size = UDim2.fromOffset(w, Theme.radius.md)
			table.insert(grounds, square)
		end
		if car.image then
			if dress.shadow and art then
				local b2 = art.shadowBox
				-- (Kept off the words and inside the tile.)
				local ground = Make.frame(body, "Ground")
				ground.Size = UDim2.fromOffset(w, footY)
				ground.ClipsDescendants = true
				local shade = Make.image(ground, "Shadow", art.shadow)
				shade.Position = UDim2.fromOffset(box.x + b2.x * box.w, box.y + b2.y * box.h)
				shade.Size = UDim2.fromOffset(b2.w * box.w, b2.h * box.h)
			end
			local photo = Make.image(body, "Photo", car.image)
			photo.ScaleType = Enum.ScaleType.Fit
			photo.Position = UDim2.fromOffset(math.floor(box.x), math.floor(box.y))
			photo.Size = UDim2.fromOffset(math.ceil(box.w), math.ceil(box.h))
		end
		-- No drive word (FWD / RWD / AWD) on the tile (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
		if car.owned then
			-- The drive menu's tick in the top right corner, as far from the
			-- top as from the right.
			local n = math.floor(px(T.drive) * TICK.size)
			local disc = Tick.disc(body, n, 3)
			local inset = math.floor(pad * TICK.inset + 0.5)
			disc.AnchorPoint = Vector2.new(1, 0)
			disc.Position = UDim2.fromOffset(w - inset, inset)
		end
		-- The foot's line: the price at the right (the coin after it), the
		-- name in what is left.
		-- Stacked (a grid's tile): the name over the price, both at the left.
		local lineH = px(T.name)
		local wordS = px(T.word)
		local priceH = if stacked then math.floor(wordS * 1.3) else lineH
		local lineY = if stacked then fh - pad - priceH - lineH else fh - pad - lineH
		local priceW = if stacked then w - textX - pad else math.floor(wordS * 3.6 + wordS)
		local priceRow = Make.frame(body, "Price")
		priceRow.AnchorPoint = Vector2.new(if stacked then 0 else 1, 0)
		priceRow.Position = UDim2.fromOffset(if stacked then textX else w - pad, if stacked then fh - pad - priceH else lineY)
		priceRow.Size = UDim2.fromOffset(priceW, priceH)
		local pl = Make.list(priceRow, false, 3)
		pl.HorizontalAlignment = if stacked then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right
		pl.VerticalAlignment = Enum.VerticalAlignment.Center
		local word = Make.text(priceRow, "Number", "", Theme.type.number, Theme.color.gold)
		word.TextSize = wordS
		word.AutomaticSize = Enum.AutomaticSize.X
		word.Size = UDim2.fromOffset(0, priceH)
		word.TextTruncate = Enum.TextTruncate.None
		word.LayoutOrder = 1
		local coin = Make.image(priceRow, "Coin", Make.art.coin)
		coin.Size = UDim2.fromOffset(math.floor(wordS * 0.85), math.floor(wordS * 0.85))
		coin.LayoutOrder = 2
		local name = Make.text(body, "Name", string.upper(car.name), Theme.type.title, cream)
		name.Position = UDim2.fromOffset(textX, lineY)
		name.Size = UDim2.fromOffset(if stacked then w - textX - pad else w - textX - pad - priceW - 2, lineH)
		name.TextScaled = true
		name.TextTruncate = Enum.TextTruncate.None
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = lineH
		cap.MinTextSize = 7
		cap.Parent = name

		-- The cash in hand toward its price, while it is short.
		local track = Make.frame(body, "Reach", Theme.color.lip, 0.1)
		track.AnchorPoint = Vector2.new(0, 0.5)
		track.Position = UDim2.fromOffset(textX, fh - math.floor(pad * REACH.at) - (if dress.foot == "clear" then REACH.sign else 0))
		track.Size = UDim2.fromOffset(w - textX - pad, REACH.h)
		Make.corner(track, Theme.radius.pill)
		local got = Make.frame(track, "Got", Theme.color.gold, 0)
		Make.corner(got, Theme.radius.pill)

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
			-- (`clear`: the foot is there only while it is the picked one.)
			local foot = { BackgroundColor3 = colour, BackgroundTransparency = if dress.foot == "clear" and not picked then 1 else 0 }
			if instant then
				face.BackgroundColor3 = colour
				for _, g in grounds do
					g.BackgroundColor3 = foot.BackgroundColor3
					g.BackgroundTransparency = foot.BackgroundTransparency
				end
			else
				Motion.play(face, Theme.motion.fade, { BackgroundColor3 = colour })
				for _, g in grounds do
					Motion.play(g, Theme.motion.fade, foot)
				end
			end
			lip.BackgroundColor3 = if picked then light.lip else Theme.color.lip
			-- A look with its own ground keeps it when picked: a cream rim says it.
			local rimmed = picked and dress.ground
			edge.Thickness = if rimmed then PICK_RIM else Theme.stroke.hair
			edge.Transparency = if rimmed then 0 elseif picked then 1 elseif lit then LIT.edge else 0.35
			edge.Color = if rimmed then light.foot elseif lit and not picked then Theme.color.gold else Theme.color.line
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
			if dragMoved then
				return
			end
			model.pick(car.id, nil, nearTo(car.id))
		end)
		local entry: Shown = {
			car = car,
			w = w,
			root = b,
			release = release,
			-- `rented`: a word and no coin; `pack`: that word in the gold.
			-- `reach`: how much of the price the cash covers (nil: all of it).
			set = function(on: boolean, text: string, rented: boolean, pack: boolean?, reach: number?)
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
				local ink = if on then light.ink else dress.ink or cream
				name.TextColor3 = ink
				word.Text = text
				word.TextColor3 = if on then light.ink elseif rented and not pack then Theme.color.owned elseif reach and not dress.price and dress.foot ~= "clear" then Theme.color.textDim else dress.price or Theme.color.gold
				coin.Visible = not rented
				track.Visible = reach ~= nil
				got.Size = UDim2.fromScale(math.clamp(reach or 0, 0, 1), 1)
				got.BackgroundColor3 = if on then light.ink else Theme.color.gold
				track.BackgroundColor3 = if on then light.lip else Theme.color.lip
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
	-- `bare`: on the floor, not a tile, where the lip's dark is lost; the
	-- pieces not lit are a faint cream there.
	local function paintPieces(pieces: { Frame }, value: number, bare: boolean?)
		for k, p in pieces do
			local on = k <= value
			p.BackgroundColor3 = if on then low:Lerp(hot, 1 - (k - 1) / (BAR.pieces - 1)) elseif bare then cream else Theme.color.lip
			p.BackgroundTransparency = if on then 0 elseif bare then 0.82 else 0.25
		end
	end

	-- The stat tiles, side by side in (x, y, w, h): a dark block, the
	-- word at its top left, the number large in gold at its top right, the
	-- ten pieces along its foot; `padX` in from its sides.
	-- `stack`: one over the other, each `h` tall, `w` wide.
	local function statTiles(parent: GuiObject, x: number, y: number, w: number, h: number, padX: number, stack: boolean?)
		local n = #model.statNames
		local tw = if stack then w else math.floor((w - (n - 1) * m.gap) / n)
		local inPad = math.max(math.floor(h * 0.16), 5)
		local barH = math.max(math.floor(h * 0.14), 4)
		local topH = h - 2 * inPad - barH - math.floor(inPad * 0.5)
		type Tile = { pieces: { Frame }, number: TextLabel }
		local tiles: { Tile } = {}
		for i, word in model.statNames do
			local t = Make.frame(parent, `StatTile{i}`, Theme.color.block, 0)
			t.Position = if stack then UDim2.fromOffset(x, y + (i - 1) * (h + m.gap)) else UDim2.fromOffset(x + (i - 1) * (tw + m.gap), y)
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

	-- The chips: its class with the class's mark, the body (a PC's: a phone's
	-- plate has no room and its tabs say it), and a rental's clock or, for
	-- who is not one, the VIP's price in gold, which leads to the VIP pack;
	-- each a straight block as wide as its words.
	local function chipRow(parent: GuiObject, x: number, y: number, w: number): Frame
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
		-- No drive chip (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
		local classChip = Make.frame(chips, "Class")
		classChip.LayoutOrder = 1
		local bodyChip, bodyText = newChip("Body", 2, cream)
		bodyChip.Visible = not touch
		local vipChip = Instance.new("TextButton")
		vipChip.Name = "Vip"
		vipChip.Text = ""
		vipChip.AutoButtonColor = false
		vipChip.BackgroundColor3 = Theme.raised.gold.foot
		vipChip.BorderSizePixel = 0
		vipChip.LayoutOrder = 4
		vipChip.AutomaticSize = Enum.AutomaticSize.X
		vipChip.Size = UDim2.fromOffset(0, m.chip)
		Make.corner(vipChip, Theme.radius.sm)
		Make.solid(vipChip)
		vipChip.Parent = chips
		vipChip.Activated:Connect(model.vip)
		Hover.watch(vipChip, function(over: boolean)
			vipChip.BackgroundColor3 = if over then Theme.raised.gold.top else Theme.raised.gold.foot
		end)
		local vipText = Make.text(vipChip, "Words", "", Theme.type.label, Theme.raised.gold.ink)
		vipText.TextSize = math.floor(m.chip * 0.62)
		vipText.AutomaticSize = Enum.AutomaticSize.X
		vipText.Size = UDim2.fromOffset(0, m.chip)
		vipText.TextTruncate = Enum.TextTruncate.None
		Make.pad(vipText, 0, 8, 0, 8)
		if touch then
			-- A thumb's height round it, narrower than the chip: a wider one
			-- would stretch it (it is as wide as what it holds).
			thumb(vipChip, m.chip * 2, 0.5, model.vip)
		end
		local shownClass = ""
		local function paintClass(car: Car)
			local id = if car.pack then "pack" else car.class
			if shownClass == id then
				return
			end
			shownClass = id
			classChip:ClearAllChildren()
			-- A plain car's class is no news.
			classChip.Visible = id ~= "common"
			classChip.AutomaticSize = Enum.AutomaticSize.X
			classChip.Size = UDim2.fromOffset(0, m.chip)
			local backing = Make.frame(classChip, "Back", Theme.color.block, 0)
			backing.Size = UDim2.fromScale(1, 1)
			backing.ZIndex = 0
			Make.corner(backing, Theme.radius.sm)
			local n = math.floor(m.chip * 0.62)
			local left = 8
			if id ~= "pack" then
				local mark = TierMark.new(classChip, id, n)
				mark.Position = UDim2.fromOffset(7, math.floor((m.chip - n) / 2))
				left = 7 + n + 5
			end
			local t = Make.text(classChip, "Words", if id == "pack" then Loc.t("dealer.exclusive", nil, "EXCLUSIVE") else Loc.t("tier." .. id, nil, string.upper(id)), Theme.type.label, if id == "pack" then Theme.color.gold else TierMark.color(id))
			t.TextSize = n
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.fromOffset(0, m.chip)
			t.TextTruncate = Enum.TextTruncate.None
			Make.pad(t, 0, 8, 0, left)
		end
		local rentChip, rentText = newChip("Rented", 3, Theme.color.gold)
		table.insert(painters, function(car: Car, st: Status)
			paintClass(car)
			bodyText.Text = car.body
			local vip = car.vipPrice
			vipChip.Visible = vip ~= nil and not st.owned and not st.rentLeft and car.pack == nil
			if vip then
				vipText.Text = `{if touch then "VIP" else "WITH VIP"} {Make.money(vip)}  ›`
			end
			rentChip.Visible = st.rentLeft ~= nil
			if st.rentLeft then
				rentText.Text = `RENTED {Borrowed.clock(st.rentLeft)}`
			end
		end)
		return chips
	end

	-- A PC's: the car's name large at `h`, the letters' feet on `y + h`, in at
	-- most `w` (a long name comes down in size to fit), its chips in a row over
	-- it. The letters stand NAME_BASE of their size above their label's foot,
	-- so the label hangs that far under the line (2026-12-17: it stood on it,
	-- and the letters floated 12 over the stat's pieces). The chips stood
	-- after the name until 2026-12-24: with its class and the VIP's price
	-- among them they took the long names' room.
	local function nameRow(parent: GuiObject, x: number, y: number, w: number, h: number)
		local base = math.floor(h * NAME_BASE)
		local t = Make.text(parent, "CarName", "", Theme.type.hero, cream)
		t.Position = UDim2.fromOffset(x, y + base)
		t.TextSize = h
		t.Size = UDim2.fromOffset(w, h)
		t.TextTruncate = Enum.TextTruncate.None
		t.TextYAlignment = Enum.TextYAlignment.Bottom
		-- A smaller name is lifted so its feet stay on the line.
		local lifted = Make.pad(t, 0, 0, 0, 0)
		local chips = chipRow(parent, x, y - m.chip, w)
		table.insert(painters, function(car: Car)
			t.Text = string.upper(car.name)
			local size = h
			t.TextSize = size
			-- TextBounds is screen pixels; `k` of them to a reference pixel.
			local k = math.max(t.AbsoluteSize.X / w, 0.01)
			while size > 24 and t.TextBounds.X / k > w do
				size -= 2
				t.TextSize = size
			end
			lifted.PaddingBottom = UDim.new(0, base - math.floor(size * NAME_BASE))
			-- Down to a small name's head, a hand's breadth over it.
			chips.Position = UDim2.fromOffset(x, y + h - math.floor(size * 0.86) - m.chip)
		end)
	end

	-- A PC's: the stats in a line, each its word and gold number over its
	-- ten pieces.
	local function statLine(parent: GuiObject, x: number, y: number, w: number, h: number)
		local n = #model.statNames
		local gapX = STAT_GAP * m.gap
		local sw = math.floor((w - (n - 1) * gapX) / n)
		local barH = math.max(math.floor(h * 0.2), 4)
		local topH = h - barH - math.floor(h * 0.15)
		type Stat = { pieces: { Frame }, number: TextLabel }
		local stats: { Stat } = {}
		for i, word in model.statNames do
			local g = Make.frame(parent, `Stat{i}`)
			g.Position = UDim2.fromOffset(x + (i - 1) * (sw + gapX), y)
			g.Size = UDim2.fromOffset(sw, h)
			local wd = Make.text(g, "Word", word, Theme.type.title, cream)
			wd.TextSize = math.floor(topH * 0.62)
			wd.Size = UDim2.fromOffset(math.floor(sw * 0.75), topH)
			wd.TextTruncate = Enum.TextTruncate.None
			local num = Make.text(g, "Number", "", Theme.type.numberBig, Theme.color.gold)
			num.TextSize = topH
			num.AnchorPoint = Vector2.new(1, 0)
			-- The number leans: its top right corner runs past its own
			-- advance, and a label cuts what passes its edge (the 7's
			-- corner was cut, 2026-12-17). Room for the lean inside the
			-- label, the ink still ending at the pieces' end.
			local lean = math.ceil(topH * 0.14)
			num.Position = UDim2.fromOffset(sw, 0)
			num.Size = UDim2.fromOffset(math.floor(sw * 0.25) + lean, topH)
			num.TextXAlignment = Enum.TextXAlignment.Right
			Make.pad(num, 0, lean, 0, 0)
			local pieceW = (sw - (BAR.pieces - 1) * BAR.gap) / BAR.pieces
			local pieces: { Frame } = {}
			for k = 1, BAR.pieces do
				local p = Make.frame(g, `Piece{k}`, Theme.color.lip, 0.25)
				p.Position = UDim2.fromOffset(math.floor((k - 1) * (pieceW + BAR.gap)), h - barH)
				p.Size = UDim2.fromOffset(math.floor(pieceW), barH)
				Make.corner(p, 2)
				pieces[k] = p
			end
			-- The pieces on whole screen pixels: one width, one gap, ending
			-- at the stat's right edge, the word starting where they do.
			-- Laid in reference pixels they fell between screen pixels,
			-- each gap and width drawn a little differently (the owner,
			-- 2026-12-17: "some issues in the spacing"; a 2 gap was 1.25
			-- real px at this window).
			local function snap()
				local W = g.AbsoluteSize.X
				if W <= 0 then
					return
				end
				local k = W / sw
				local gapR = math.max(2, math.round(BAR.gap * k))
				local pwR = math.floor((W - (BAR.pieces - 1) * gapR) / BAR.pieces)
				local right = math.round(g.AbsolutePosition.X + W)
				local left = right - BAR.pieces * pwR - (BAR.pieces - 1) * gapR
				local footY = math.round(g.AbsolutePosition.Y + g.AbsoluteSize.Y)
				local bhR = math.max(math.round(barH * k), 3)
				local x0, y0 = g.AbsolutePosition.X, g.AbsolutePosition.Y
				local H = g.AbsoluteSize.Y
				-- As shares of the stat's own size: an offset is a whole
				-- number of reference pixels, which is not a whole screen one.
				for n2, p in pieces do
					p.Position = UDim2.fromScale((left + (n2 - 1) * (pwR + gapR) - x0) / W, (footY - bhR - y0) / H)
					p.Size = UDim2.fromScale(pwR / W, bhR / H)
				end
				wd.Position = UDim2.fromScale((left - x0) / W, 0)
			end
			g:GetPropertyChangedSignal("AbsoluteSize"):Connect(snap)
			g:GetPropertyChangedSignal("AbsolutePosition"):Connect(snap)
			snap()
			stats[i] = { pieces = pieces, number = num }
		end
		table.insert(painters, function(car: Car)
			local v = model.stats(car.id)
			for i, st in stats do
				paintPieces(st.pieces, v[i] or 0, true)
				st.number.Text = tostring(v[i] or 0)
			end
		end)
	end

	-- The stat line's width for its stats, PC.statW each, in at most `most`.
	local function lineW(most: number): number
		local n = #model.statNames
		return math.min(most, n * PC.statW + (n - 1) * STAT_GAP * m.gap)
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
	-- `flip`: TEST DRIVE first, so RENT stands next to a BUY after them.
	-- `only`: the cars it is for (a PC's row is narrower beside a switch).
	local function actionPair(parent: GuiObject, x: number, y: number, w: number, bh: number, flip: boolean?, only: ((car: Car) -> boolean)?)
		local pairW = math.floor((w - m.gap) / 2)
		local rentX = if flip then x + w - pairW else x
		local testX = if flip then x else x + w - pairW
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
		second.root.Position = UDim2.fromOffset(rentX, y + lift)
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
		third.root.Position = UDim2.fromOffset(testX, y + lift)
		fit(third, style.size)
		table.insert(painters, function(car: Car, st: Status, _cash: number)
			-- Yours: nothing to rent or try; DRIVE alone (on BUY's place).
			local on = not st.owned and car.pack == nil and (only == nil or only(car))
			second.root.Visible = on
			third.root.Visible = on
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

	-- The one orange BUY, carrying the price, or what is short. A car only a
	-- pack has shows the garage's gold PACK button there instead (the owner,
	-- 2026-12-23: "make the button for vip/starter pack styled like the
	-- custom shop button for the vip customizations"): straight, gold, a
	-- light across it. `packY`: where it stands for a car with no switch
	-- under it (a phone's card, whose lower row is then empty).
	local function buyButton(parent: GuiObject, x: number, y: number, w: number, bh: number, packY: number?)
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
			onActivated = function()
				if model.status(model.picked()).owned then
					model.drive()
				else
					model.buy()
				end
			end,
		})
		b.root.Name = "Buy"
		b.root.Position = UDim2.fromOffset(x, y + lift)
		fit(b, style.size)
		local gold = Button.new(parent, {
			text = "",
			kind = "primary",
			width = w,
			height = bh - lift,
			style = style,
			sound = "",
			straight = true,
			raised = true,
			tone = Theme.raised.gold,
			onActivated = model.buy,
		})
		gold.root.Name = "PackAction"
		fit(gold, style.size)
		local face = gold.root:FindFirstChild("Face")
		if face and face:IsA("GuiObject") then
			Shine.run(Shine.sheenOn(face, Theme.radius.md, GILT.strength), GILT.every)
		end
		table.insert(painters, function(car: Car, st: Status, nowCash: number)
			local need = car.price - nowCash
			local gilt = car.pack ~= nil and not st.owned
			b.root.Visible = not gilt
			gold.root.Visible = gilt
			local at = if packY and not model.extra.slot(car.id) then packY else y
			gold.root.Position = UDim2.fromOffset(x, at + lift)
			if st.owned then
				b.setText(Loc.t("dealer.drive", nil, "DRIVE"))
			elseif car.pack then
				gold.setText(`{car.pack} PACK  ›`)
			else
				b.setText(if need > 0 then `NEED {Make.money(need)} MORE` else `BUY {Make.money(car.price)}`)
			end
		end)
	end

	-- The switch of the piece that comes off the car picked; gone for a car
	-- without one. `at`: its place for that car.
	local function extraTile(parent: GuiObject, at: (car: Car, st: Status) -> Rect)
		local b = Instance.new("TextButton")
		b.Name = "Extra"
		b.Text = ""
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundTransparency = 1
		b.Visible = false
		b.Parent = parent
		b.Activated:Connect(model.extra.flip)
		local block = Theme.raised.block
		local face = Make.raiseBox(b, Color3.new(1, 1, 1), block.lip)
		local fall = Instance.new("UIGradient")
		fall.Rotation = block.turn
		fall.Color = ColorSequence.new(block.top, block.foot)
		fall.Parent = face
		-- The car tiles' hairline: the dark block is lost on the dark floor.
		Make.stroke(face, Theme.color.line, Theme.stroke.hair)
		local wash = Make.frame(b, "Wash", Color3.new(1, 1, 1), 0.92)
		wash.Size = UDim2.fromScale(1, 1)
		wash.Visible = false
		Make.corner(wash, Theme.radius.md)
		Hover.watch(b, function(over: boolean)
			wash.Visible = over
		end)
		local icon = ExtraSwitch.icon(b, EXTRA.icon)
		icon.tint(block.ink)
		icon.root.AnchorPoint = Vector2.new(0, 0.5)
		icon.root.Position = UDim2.new(0, EXTRA.pad, 0.5, 0)
		local word = Make.text(b, "Word", "", Theme.type.label, block.ink)
		word.TextXAlignment = Enum.TextXAlignment.Left
		local sw = ExtraSwitch.new(b)
		local textX = EXTRA.pad + EXTRA.icon + EXTRA.gap
		table.insert(painters, function(car: Car, st: Status)
			local slot = model.extra.slot(car.id)
			b.Visible = slot ~= nil
			if not slot then
				return
			end
			local r = at(car, st)
			local h = r.h - lift
			b.Position = UDim2.fromOffset(r.x, r.y)
			b.Size = UDim2.fromOffset(r.w, h)
			icon.show(slot)
			word.Text = ExtraSwitch.word(slot)
			if r.w >= EXTRA.line then
				word.TextSize = EXTRA.word + 1
				word.Position = UDim2.fromOffset(textX, 0)
				word.Size = UDim2.fromOffset(r.w - textX - EXTRA.pad - ExtraSwitch.w, h)
				sw.root.Position = UDim2.fromOffset(r.w - EXTRA.pad - ExtraSwitch.w, math.floor((h - ExtraSwitch.h) / 2))
			else
				local y = math.floor((h - EXTRA.word - 5 - ExtraSwitch.h) / 2)
				word.TextSize = EXTRA.word
				word.Position = UDim2.fromOffset(textX, y)
				word.Size = UDim2.fromOffset(r.w - textX - 4, EXTRA.word)
				sw.root.Position = UDim2.fromOffset(textX, y + EXTRA.word + 5)
			end
			sw.set(model.extra.on())
		end)
	end
	-- RENT and TEST DRIVE stand beside this car's switch.
	local function paired(car: Car, st: Status): boolean
		return not st.owned and car.pack == nil
	end

	------------------------------------------------------------------
	-- The list, a PC's or a phone's: the tiles laid out in the groups the
	-- menu over it asks for, each under its heading.
	------------------------------------------------------------------
	type Lister = {
		show: (groups: { DealerMenus.Group }, quiet: boolean?) -> (),
		jump: (i: number) -> (),
		reveal: () -> (),
		-- The car `dx` along or `dy` lines down from the picked one.
		step: (dx: number, dy: number) -> string?,
		-- Told which group stands at the list's start as it moves.
		seen: (i: number) -> (),
	}
	-- Nothing is picked while the screen is still being built: what the menu
	-- was left on may not show the car on the platform.
	local building = true
	local paint: () -> ()
	local settle: string? = nil
	-- `down`: rows of `cols` one under another, else one row across. `window`:
	-- the list's length in sight, `lead` the room before the first tile.
	local function lister(sc: ScrollingFrame, cells: Frame, down: boolean, cols: number, tw: number, th: number, window: number, lead: number): Lister
		local places: { [string]: Vector2 } = {}
		local starts: { number } = {}
		local heads: { Instance } = {}
		local at = 1
		local goal: number? = nil -- where a jump is taking it
		local self: Lister
		-- Reference pixels to the list's real ones.
		local function real(): number
			return s
		end
		-- Said where a menu's filters leave nothing.
		local none = Make.text(sc, "None", Loc.t("dealer.none", nil, "NO CARS"), Theme.type.title, cream)
		none.Size = UDim2.fromOffset(if down then cols * (tw + CARD.gap) else window, th)
		none.TextSize = 24
		none.TextXAlignment = Enum.TextXAlignment.Center
		none.Visible = false
		local function pos(): number
			return if down then sc.CanvasPosition.Y else sc.CanvasPosition.X
		end
		local function to(v: number): Vector2
			local canvas = if down then sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y else sc.AbsoluteCanvasSize.X - sc.AbsoluteWindowSize.X
			v = math.clamp(v, 0, math.max(canvas, 0))
			return if down then Vector2.new(0, v) else Vector2.new(v, 0)
		end
		local function heading(g: DealerMenus.Group, x: number, y: number)
			local class = g.class or "common"
			local colour = if class == "owned" then Theme.color.owned else Theme.carTile[class].mark
			local h = Make.frame(cells, "Head", colour, if down then 1 else 0)
			h.Position = UDim2.fromOffset(x, y)
			table.insert(heads, h)
			local word = Make.text(h, "Word", g.title or "", Theme.type.title, colour)
			word.TextTruncate = Enum.TextTruncate.None
			if down then
				h.Size = UDim2.fromOffset(cols * (tw + CARD.gap) - CARD.gap, HEAD.h)
				word.TextSize = HEAD.word
				word.AutomaticSize = Enum.AutomaticSize.X
				word.Size = UDim2.fromOffset(0, HEAD.h)
				-- (TextBounds is screen pixels.)
				local wide = math.ceil(word.TextBounds.X / s) + 10
				local line = Make.frame(h, "Line", colour, 0)
				line.AnchorPoint = Vector2.new(0, 0.5)
				line.Position = UDim2.new(0, wide, 0.5, 1)
				line.Size = UDim2.new(1, -wide, 0, HEAD.line)
				Make.corner(line, Theme.radius.pill)
			else
				h.Size = UDim2.fromOffset(HEAD.w, th - lift)
				Make.corner(h, Theme.radius.sm)
				word.AnchorPoint = Vector2.new(0.5, 0.5)
				word.Position = UDim2.fromScale(0.5, 0.5)
				word.Rotation = -90
				word.Size = UDim2.fromOffset(th - lift - 8, HEAD.w)
				word.TextXAlignment = Enum.TextXAlignment.Center
				word.TextColor3 = if class == "rare" or class == "epic" or class == "common" then Color3.new(1, 1, 1) else light.ink
				word.TextScaled = true
				local cap = Instance.new("UITextSizeConstraint")
				cap.MaxTextSize = math.floor(HEAD.w * 0.68)
				cap.MinTextSize = 7
				cap.Parent = word
			end
		end
		local function reveal()
			local p: Vector2? = places[model.picked()]
			if not p then
				return
			end
			goal = nil
			local k = real()
			if down then
				local a, b = p.Y * k, (p.Y + th) * k
				local now, win = pos(), sc.AbsoluteWindowSize.Y
				if a < now then
					sc.CanvasPosition = to(a - lead * k)
				elseif b > now + win then
					sc.CanvasPosition = to(b - win + lead * k)
				end
			else
				sc.CanvasPosition = to((p.X - (window - tw) / 2) * k)
			end
		end
		self = {
			seen = function() end,
			reveal = reveal,
			show = function(groups: { DealerMenus.Group }, quiet: boolean?)
				for _, h in heads do
					h:Destroy()
				end
				table.clear(heads)
				table.clear(places)
				table.clear(starts)
				local order: { [string]: number } = {}
				local widths: { [string]: number } = {}
				local n = 0
				local along = lead
				for i, g in groups do
					starts[i] = along - lead
					if g.title then
						if down then
							along += if i > 1 then HEAD.over else 0
							heading(g, lead, along)
							along += HEAD.h + HEAD.gap
						else
							heading(g, along, 0)
							along += HEAD.w + CARD.gap
						end
					end
					local across = cols
					local gw = tw
					if down and g.wide and #g.cars > 0 and #g.cars < cols then
						across = #g.cars
						gw = math.floor((cols * (tw + CARD.gap) - across * CARD.gap) / across)
					end
					for k, c in g.cars do
						n += 1
						widths[c.id] = gw
						order[c.id] = n
						if down then
							places[c.id] = Vector2.new(lead + (k - 1) % across * (gw + CARD.gap), along + (k - 1) // across * (th + CARD.gap))
						else
							places[c.id] = Vector2.new(along, 0)
							along += tw + CARD.gap
						end
					end
					if down then
						along += math.ceil(#g.cars / across) * (th + CARD.gap)
					end
				end
				-- A tile of another width than it was is made again.
				local remade = false
				for i, e in table.clone(shown) do
					local gw = widths[e.car.id]
					if gw and gw ~= e.w then
						e.root:Destroy()
						addCard(cells, e.car, gw, th, i, gw == tw and down)
						shown[i] = table.remove(shown) :: Shown
						remade = true
					end
				end
				local first: string? = nil
				local best = math.huge
				for _, e in shown do
					local p: Vector2? = places[e.car.id]
					e.root.Visible = p ~= nil
					if p then
						e.root.Position = UDim2.fromOffset(p.X, p.Y)
						if order[e.car.id] < best then
							best = order[e.car.id]
							first = e.car.id
						end
					end
				end
				table.sort(shown, function(p, q)
					return (order[p.car.id] or 999) < (order[q.car.id] or 999)
				end)
				none.Visible = n == 0
				local long = math.max(along - CARD.gap + lead, 0)
				cells.Size = if down then UDim2.new(1, 0, 0, long) else UDim2.fromOffset(long, th)
				if remade and not building then
					paint()
				end
				if quiet then
					sc.CanvasPosition = Vector2.zero
					return
				end
				local there = (places[model.picked()] :: Vector2?) ~= nil
				if building then
					settle = if there then nil else first
				elseif not there and first then
					sc.CanvasPosition = Vector2.zero
					model.pick(first, true, nearTo(first))
				end
				task.defer(reveal)
			end,
			jump = function(i: number)
				local v = to((starts[i] or 0) * real())
				local g = if down then v.Y else v.X
				goal = g
				at = i
				Motion.play(sc, Theme.motion.panel, { CanvasPosition = v })
				task.delay(Theme.motion.panel.seconds + 0.1, function()
					if goal == g then
						goal = nil
					end
				end)
			end,
			step = function(dx: number, dy: number): string?
				local here = places[model.picked()]
				local seen: { Shown } = {}
				local i = 0
				for _, e in shown do
					if e.root.Visible then
						table.insert(seen, e)
						if e.car.id == model.picked() then
							i = #seen
						end
					end
				end
				if #seen == 0 then
					return nil
				end
				if dx ~= 0 or not here then
					return seen[math.clamp(i + dx, 1, #seen)].car.id
				end
				-- The nearest line that way, and on it the car most nearly in line.
				local best: string? = nil
				local least = math.huge
				for _, e in seen do
					local p = places[e.car.id]
					local far = (p.Y - here.Y) * dy
					if far > 1 then
						local d = far * 10 + math.abs(p.X - here.X)
						if d < least then
							least = d
							best = e.car.id
						end
					end
				end
				return best
			end,
		}
		sc:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			-- A scroll that starts under a finger lets go of the tile it began on.
			for _, e in shown do
				e.release()
			end
			if goal then
				return
			end
			local now = pos() / real() + (if down then th else tw) * 0.4
			local i = 1
			for k, v in starts do
				if v <= now then
					i = k
				end
			end
			if i ~= at then
				at = i
				self.seen(i)
			end
		end)
		return self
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

	local centre = 0
	local sized: RBXScriptConnection? = nil
	local keysBound = false
	local shownList: Lister? = nil
	if touch then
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
		row.Position = UDim2.fromOffset(0, rp)
		for i, car in model.cars do
			addCard(row, car, tileW, tileH, i)
		end
		local list = lister(strip, row, false, 1, tileW, tileH, stripW, ends)
		shownList = list
		-- Once the rail's canvas has its size (as the screen opens, and after the
		-- menu changes which tiles show): set before, the place is clamped to
		-- the old canvas.
		sized = strip:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
			task.defer(list.reveal)
		end)
		-- The menu's row on the rail's top edge, as far as the switch beside the
		-- card (extraTile, below).
		local tabsY = railTop - m.tab - 4 + lift
		local menuX = mg + rp
		local menuRoot = Make.frame(root, "Menu")
		menuRoot.Size = UDim2.fromOffset(W, H)
		menuRoot.ZIndex = 2
		local menu = DealerMenus.build(DealerMenus.now(), {
			touch = true,
			parent = menuRoot,
			x = menuX, y = tabsY, w = W - mg - share(W, m.info) - 2 * m.gap - EXTRA.w - menuX, h = m.tab - lift,
			sheetUp = true,
			edge = { parent = menuRoot, x = menuX, y = railTop, w = W - mg - share(W, m.info) - 2 * m.gap - EXTRA.w - menuX },
			cars = model.cars :: any,
			cash = model.cash,
			show = list.show :: any,
			push = nil,
			jump = list.jump,
			sorted = model.sorted,
			sort = function(): string
				model.sort()
				return model.sorted()
			end,
		})
		list.seen = menu.seen
		if not Motion.calm() then
			Motion.arrive(menuRoot, Vector2.new(0, 40))
		end

		------------------------------------------------------------------
		-- The card at the right between the top row and a gap over the rail:
		-- the nameplate, the stat tiles, BUY over the pair.
		------------------------------------------------------------------
		local below = railTop - m.gap
		local iw = share(W, m.info)
		local cx = W - mg - iw
		local pad = m.pad
		local innerW = iw - 2 * pad
		-- The card's outline is drawn outside it (Panel's hairline), so the card
		-- starts that far under `top`: its top line is then level with BACK's
		-- top edge, which has no outline (the owner, 2026-12-10: "shift the
		-- right up pannel a tiny amout so that the top of it matches the heigh
		-- of the top of the left side back button"; both stood at `top`, and the
		-- card's line a hairline over BACK's).
		local cardTop = top + Theme.stroke.hair
		local ih = below - cardTop
		local card = panelAt("Panel", cx, cardTop, iw, ih, Vector2.new(40, 0))
		local plateH = 8 + m.carName + 4 + m.chip + 8
		local plate = Make.frame(card, "Plate")
		plate.Position = UDim2.fromOffset(pad, pad)
		plate.Size = UDim2.fromOffset(innerW, plateH)
		Make.raiseBox(plate, light.foot, light.lip, Theme.radius.md)
		nameText(plate, PLATE_PAD, 8, innerW - 2 * PLATE_PAD, m.carName, light.ink)
		chipRow(plate, PLATE_PAD, 8 + m.carName + 4, innerW - 2 * PLATE_PAD)
		local pairY = ih - pad - m.pairH
		local fromY = pad + plateH + lift
		-- The tiles and BUY between the nameplate and the pair. Three gaps: on a
		-- phone, where the card is short, all three alike (were 6, 6 and 8
		-- reference pixels: the buttons stood further apart than the tiles from
		-- them); where there is air, BUY keeps `gap` over the pair and the tiles
		-- stand in the middle of the rest.
		local free = pairY - fromY - m.buyH
		local tH = math.clamp(free - 3 * m.spread, m.statTile.least, m.statTile.most)
		local between = math.clamp(math.floor((free - tH) / 3), 2, m.gap)
		local buyY = pairY - between - m.buyH
		local g = math.max(math.floor((buyY - fromY - tH) / 2), 2)
		statTiles(card, pad, fromY + g, innerW, tH, PLATE_PAD)
		buyButton(card, pad, buyY, innerW, m.buyH, pairY + m.pairH - m.buyH)
		actionPair(card, pad, pairY, innerW, m.pairH)
		-- The switch in the card's lower row, where RENT and TEST DRIVE are not;
		-- beside them, over the rail's right end next to the card.
		extraTile(root, function(car: Car, st: Status): Rect
			if paired(car, st) then
				return { x = cx - m.gap - EXTRA.w, y = below - m.pairH, w = EXTRA.w, h = m.pairH }
			end
			return { x = cx + pad, y = cardTop + pairY, w = innerW, h = m.pairH }
		end)
		centre = (mg + cx) / 2
	else
		------------------------------------------------------------------
		-- A PC's: the list at the right, the car's pieces under the car.
		------------------------------------------------------------------
		local lp = PC.listPad
		local lw = share(W, PC.list)
		local lx = W - mg - lw
		-- Level with BACK (it started 64 px down, under Roblox's player list,
		-- which took a click on SUV; Dealer.luau hides that list while a PC's
		-- layout is open; the owner, 2026-12-16: "move the menu higher").
		-- Then (the owner, again: "the menu on the right can start where the
		-- top of the back button starts"): the tabs' tops level with BACK's,
		-- the panel's edge over them, kept PC.cashGap under the cash chip
		-- (its top pad shrinks to stay level when that is tight).
		local cashFoot = middle + math.ceil(chromeH / 2)
		local listTop = math.max(top - lp - lift, cashFoot + PC.cashGap)
		local topPad = math.max(top - lift - listTop, PC.topPadLeast)
		local tabH = m.tab
		local gridY = topPad + tabH + lp
		local innerW = lw - 2 * lp
		-- Room in each tile's cell for a picked one to grow.
		local grow = math.ceil(innerW / 3 * (Theme.pickScale - 1) / 2) + 1
		local tw = math.floor((innerW - 2 * CARD.gap - 2 * grow) / 3)
		local most = foot - listTop - gridY - lp
		-- About a third of a fourth row shows under three, cut across its
		-- picture, never through a name or price (COLUMN's shorter list cut
		-- its third row's prices at tiles as tall as wide).
		local th = math.clamp(math.floor((most - 2 * grow - 3 * CARD.gap) / PC.rows), math.floor(tw * PC.tall.least), math.floor(tw * PC.tall.most))
		-- To the foot: a fourth row, cut by the panel's edge, says there is
		-- more.
		local gridH = most
		local lh = gridY + gridH + lp
		local list = panelAt("List", lx, listTop, lw, lh, Vector2.new(40, 0))

		local sc = Instance.new("ScrollingFrame")
		sc.Name = "Grid"
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.ScrollingDirection = Enum.ScrollingDirection.Y
		sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
		sc.CanvasSize = UDim2.new()
		-- A thin bar, only where the cars run past the panel.
		sc.ScrollBarThickness = 4
		sc.ScrollBarImageColor3 = cream
		sc.ScrollBarImageTransparency = 0.5
		sc.Position = UDim2.fromOffset(lp, gridY)
		sc.Size = UDim2.fromOffset(innerW, gridH)
		Make.solid(sc)
		sc.Parent = list
		local cells = Make.frame(sc, "Cards")
		for i, car in model.cars do
			addCard(cells, car, tw, th, i, true)
		end
		local lines = lister(sc, cells, true, 3, tw, th, gridH, grow)
		shownList = lines
		sized = sc:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
			task.defer(lines.reveal)
		end)

		-- The ends: the panel's dusk over the tiles at an end the list runs
		-- on past (MY CARS' strip's, 2026-12-16), so the cut row says there is
		-- more and the last one does not end on a hard edge.
		local shadeH = math.floor(th * PC.ends.share)
		local function endShade(name: string, foot: boolean): Frame
			local f = Make.frame(list, name, Theme.color.panel, 1)
			f.ZIndex = sc.ZIndex + 1
			f.Position = UDim2.fromOffset(lp, if foot then gridY + gridH - shadeH else gridY)
			f.Size = UDim2.fromOffset(innerW - sc.ScrollBarThickness - 2, shadeH)
			local g = Instance.new("UIGradient")
			g.Rotation = if foot then 90 else 270
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, PC.ends.mid),
				NumberSequenceKeypoint.new(1, PC.ends.dark),
			})
			g.Parent = f
			return f
		end
		local shadeTop = endShade("ShadeTop", false)
		local shadeFoot = endShade("ShadeFoot", true)
		local endsOn = { top = false, foot = false }
		local function showShade(f: Frame, key: "top" | "foot", on: boolean)
			if endsOn[key] ~= on then
				endsOn[key] = on
				Motion.play(f, Theme.motion.fade, { BackgroundTransparency = if on then 0 else 1 })
			end
		end
		local function ends()
			local more = math.max(sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y, 0)
			local pos = sc.CanvasPosition.Y
			showShade(shadeTop, "top", more > 1 and pos > 1)
			showShade(shadeFoot, "foot", more > 1 and pos < more - 1)
		end
		sc:GetPropertyChangedSignal("CanvasPosition"):Connect(ends)
		sc:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(ends)
		sc:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(ends)
		task.defer(ends)

		-- A mouse drags the list too (MY CARS' strip's, the owner,
		-- 2026-12-16); the wheel and a finger already move it.
		local held: InputObject? = nil
		local heldY, heldCanvas = 0, 0
		local down = UserInputService.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			dragMoved = false
			local at = input.Position
			local pg = gui.Parent
			if not (pg and pg:IsA("PlayerGui")) then
				return
			end
			for _, o in pg:GetGuiObjectsAtPosition(at.X, at.Y) do
				if o == sc or o:IsDescendantOf(sc) then
					held = input
					heldY = at.Y
					heldCanvas = sc.CanvasPosition.Y
					return
				end
			end
		end)
		local moved = UserInputService.InputChanged:Connect(function(input: InputObject)
			if not held or input.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local dy = input.Position.Y - heldY
			if not dragMoved and math.abs(dy) > PC.ends.slop then
				dragMoved = true
				for _, e in shown do
					e.release()
				end
			end
			if dragMoved then
				local more = math.max(sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y, 0)
				sc.CanvasPosition = Vector2.new(0, math.clamp(heldCanvas - dy, 0, more))
			end
		end)
		local let = UserInputService.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				held = nil
			end
		end)
		sc.Destroying:Once(function()
			down:Disconnect()
			moved:Disconnect()
			let:Disconnect()
		end)
		local menu = DealerMenus.build(DealerMenus.now(), {
			touch = false,
			parent = list,
			x = lp, y = topPad + lift, w = innerW, h = tabH - lift,
			sheetUp = false,
			-- By its top corner, under the corner's round.
			edge = { parent = list, x = 1, y = PC.edgeTop, w = lx },
			cars = model.cars :: any,
			cash = model.cash,
			show = lines.show :: any,
			push = function(by: number)
				sc.Position = UDim2.fromOffset(lp, gridY + by)
				sc.Size = UDim2.fromOffset(innerW, gridH - by)
				shadeTop.Position = UDim2.fromOffset(lp, gridY + by)
				task.defer(lines.reveal)
			end,
			jump = lines.jump,
			sorted = model.sorted,
			sort = function(): string
				model.sort()
				return model.sorted()
			end,
		})
		lines.seen = menu.seen

		-- A PC's keys, as the garage and the menu have them (Garage/Looks/
		-- Keys): the arrows through the cars in sight (up and down a row),
		-- each reached picked, as a tile's click does; 1, 2, 3 ... the menu's
		-- (DealerMenus' `keys`); BACKSPACE BACK. Sunk, so the arrows do not also steer.
		local NUMBERS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4, [Enum.KeyCode.Five] = 5, [Enum.KeyCode.Six] = 6 }
		local STEPS = { [Enum.KeyCode.Left] = Vector2.new(-1, 0), [Enum.KeyCode.Right] = Vector2.new(1, 0), [Enum.KeyCode.Up] = Vector2.new(0, -1), [Enum.KeyCode.Down] = Vector2.new(0, 1) }
		local function onKey(_: string, state: Enum.UserInputState, input: InputObject): Enum.ContextActionResult
			if state ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Sink
			end
			if UserInputService:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end
			local key = input.KeyCode
			if key == Enum.KeyCode.Backspace then
				model.back()
				return Enum.ContextActionResult.Sink
			end
			local n = NUMBERS[key]
			if n then
				local go = menu.keys[n]
				if go then
					go()
				end
				return Enum.ContextActionResult.Sink
			end
			local step = STEPS[key]
			if step then
				local id = lines.step(step.X, step.Y)
				if id and id ~= model.picked() then
					Sound.play("tick")
					model.pick(id, nil, nearTo(id))
					task.defer(lines.reveal)
				end
			end
			return Enum.ContextActionResult.Sink
		end
		ContextActionService:BindActionAtPriority("DealerKeys", onKey, false, PC.keys, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.Up, Enum.KeyCode.Down, Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Backspace)
		keysBound = true

		-- The floor's fade, under everything, past the room's sides and foot.
		local fadeH = math.floor(H * PC.fade.h)
		local over = 160
		local shade = Make.frame(root, "FloorShade", Theme.color.ground, 0)
		shade.ZIndex = 0
		shade.Position = UDim2.fromOffset(-over, H - fadeH)
		shade.Size = UDim2.fromOffset(W + 2 * over, fadeH + over)
		local fall = Instance.new("UIGradient")
		fall.Rotation = 90
		fall.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(fadeH / (fadeH + over), PC.fade.foot),
			NumberSequenceKeypoint.new(1, PC.fade.foot),
		})
		fall.Parent = shade
		-- The same dusk at the top, behind DEALERSHIP and the cash, where
		-- the lower camera shows the ceiling's lit strips (2026-12-16).
		local skyH = math.floor(H * PC.sky.h)
		local sky = Make.frame(root, "SkyShade", Theme.color.ground, 0)
		sky.ZIndex = 0
		sky.Position = UDim2.fromOffset(-over, -over)
		sky.Size = UDim2.fromOffset(W + 2 * over, skyH + over)
		local rise = Instance.new("UIGradient")
		rise.Rotation = 90
		rise.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, PC.sky.top),
			NumberSequenceKeypoint.new(over / (skyH + over), PC.sky.top),
			NumberSequenceKeypoint.new(1, 1),
		})
		rise.Parent = sky

		-- The car's pieces, in a layer that arrives as one.
		local floor = Make.frame(root, "Floor")
		floor.Size = UDim2.fromOffset(W, H)
		local ax = mg
		local aw = lx - PC.side - mg
		local nameH = math.min(PC.bigName, m.carName * 2)
		-- TEST DRIVE, RENT and BUY in a row `w` wide at (x, y), BUY the widest.
		local function buttonRow(x: number, y: number, w: number, bh: number)
			local buyW = math.floor(w * 0.4)
			local pairW = w - buyW - m.gap
			local buyX = x + pairW + m.gap
			-- Beside a switch the row runs out to the left as far as the name's
			-- edge, and RENT and TEST DRIVE give up what is still short.
			local beside = EXTRA.w + m.gap
			local from = math.max(ax, x - beside)
			local function has(car: Car): boolean
				return model.extra.slot(car.id) ~= nil
			end
			actionPair(floor, x, y, pairW, bh, true, function(car: Car): boolean
				return not has(car)
			end)
			actionPair(floor, from + beside, y, buyX - m.gap - from - beside, bh, true, has)
			buyButton(floor, buyX, y, buyW, bh)
			-- Alone with BUY it stands next to it.
			extraTile(floor, function(car: Car, st: Status): Rect
				return { x = if paired(car, st) then from else buyX - beside, y = y, w = EXTRA.w, h = bh }
			end)
		end
		do -- the name and the stats over a thin gold line, the buttons under its far end
			local rw = math.min(aw, PC.rowW)
			local rowY = foot - m.buyH
			local ruleY = rowY - m.gap * 2
			local rule = Make.frame(floor, "Rule", Theme.color.gold, PC.rule.see)
			rule.Position = UDim2.fromOffset(ax, ruleY)
			rule.Size = UDim2.fromOffset(aw, PC.rule.h)
			local fadeIn = Instance.new("UIGradient")
			fadeIn.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.8, 0),
				NumberSequenceKeypoint.new(1, 1),
			})
			fadeIn.Parent = rule
			local sw = lineW(math.floor(aw * 0.42))
			local over2 = ruleY - m.gap * 2
			statLine(floor, ax + aw - sw, over2 - PC.statH, sw, PC.statH)
			nameRow(floor, ax, over2 - nameH, aw - sw - PC.side, nameH)
			buttonRow(ax + aw - rw, rowY, rw, m.buyH)
		end
		if not Motion.calm() then
			Motion.arrive(floor, Vector2.new(0, 40))
		end
		centre = (mg + lx) / 2
	end

	------------------------------------------------------------------
	-- Painted again: the pick, its state, the clocks, the cash.
	------------------------------------------------------------------
	local wasCash = model.cash()
	function paint()
		local id = model.picked()
		local car: Car? = nil
		for _, e in shown do
			local on = e.car.id == id
			if on then
				car = e.car
			end
			local st = model.status(e.car.id)
			local held = model.cash()
			local short = not (st.owned or st.rentLeft or e.car.pack) and held < e.car.price
			-- Yours: OWNED in the owned green, no coin (the owner, 2026-12-16:
			-- "instead of the money for owned cars write owned").
			e.set(on, if st.owned then Loc.t("state.owned", nil, "OWNED") elseif e.car.pack then `{e.car.pack} PACK` elseif st.rentLeft then "RENTED" else Make.money(e.car.price), st.rentLeft ~= nil or st.owned == true or e.car.pack ~= nil, e.car.pack ~= nil and not st.owned, if short then held / e.car.price else nil)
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

	-- Built: a car the menu shows is the picked one.
	building = false
	local wanted = settle
	if wanted then
		task.defer(function()
			if root.Parent and shownList then
				model.pick(wanted, true, nearTo(wanted))
			end
		end)
	end

	-- In Studio and for a playtest account (AdminConfig.testers; the owner,
	-- 2026-12-24: "make it so that playtesters can also switch between all
	-- options"), two buttons that walk the looks the owner is choosing from:
	-- their left half steps back, their right half on. Dealer draws the page
	-- again when one changes.
	if RunService:IsStudio() or Admin.tester(Players.LocalPlayer.UserId, AdminConfig) then
		local cw = if touch then CHIP.wPhone else CHIP.w
		local from = if touch then W - CHIP.right - 2 * cw - CHIP.gap else math.floor(centre) - cw - CHIP.gap / 2
		for i, chip in { { attribute = CarTiles.CARDS, all = CarTiles.LOOKS, now = CarTiles.now(), word = "CARDS" }, { attribute = DealerMenus.MENU, all = DealerMenus.LOOKS, now = DealerMenus.now(), word = "MENU" } } do
			local at = table.find(chip.all, chip.now) or 1
			local b = Instance.new("TextButton")
			b.Name = "Look_" .. chip.word
			b.AnchorPoint = Vector2.new(0, 0.5)
			b.Position = UDim2.fromOffset(from + (i - 1) * (cw + CHIP.gap), if touch then middle else top + 60)
			b.Size = UDim2.fromOffset(cw, CHIP.h)
			b.BackgroundColor3 = Theme.color.block
			b.BorderSizePixel = 0
			b.FontFace = Theme.type.label.font
			b.TextSize = if touch then 12 else 15
			b.TextColor3 = cream
			b.Text = `‹  {chip.word}  {string.upper(chip.now)} {at}/{#chip.all}  ›`
			b.ZIndex = 50
			Make.solid(b)
			Make.corner(b, Theme.radius.sm)
			b.Parent = root
			b.Activated:Connect(function(input: InputObject)
				local step = if input.Position.X < b.AbsolutePosition.X + b.AbsoluteSize.X / 2 then -1 else 1
				Players.LocalPlayer:SetAttribute(chip.attribute, chip.all[(at - 1 + step) % #chip.all + 1])
			end)
		end
	end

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
		listRight = not touch,
		paint = paint,
		destroy = function()
			tick:Disconnect()
			if keysBound then
				ContextActionService:UnbindAction("DealerKeys")
			end
			if sized then
				sized:Disconnect()
			end
			root:Destroy()
		end,
	}
end

return DealerLot
