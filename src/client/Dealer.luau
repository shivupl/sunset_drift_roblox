--!strict
-- The DEALERSHIP as a showroom. The + card in MY CARS opens it (the menu's
-- `dealer` hook): the dealership dressed as the other menus (2026-12-10:
-- "make sure it matches a) the cars needs etc with game context and b) the
-- other UIs for the other pages. add a buy rent and test drive option"):
-- the store's panel on the right with BUY, RENT and TEST DRIVE, BACK bottom
-- left, the cars along the foot (UI/Screens/DealerLot). Its ROOM chip walks
-- the dealership's two rooms. The other layouts (the showroom floor F,
-- inside J with its cabin view, and the menu's list) were removed the same
-- day: "get rid of the old layouts for the dealership, keep only this new
-- one u just made and the 2 room switch button".
--
-- RENT and TEST DRIVE (server Rentals, ShopConfig.rent / testDrive):
-- renting is behind the confirm sheet as BUY is, a test drive is free and
-- starts at once. Either closes the view and puts you in the car.
-- When a test drive's time is up the server takes the car back and the
-- showroom opens on it again.
--
-- The showroom is the garage's view opened as the dealership (GarageView's
-- "dealer" mode): the same turntable, the same drag to turn the car and the
-- same idle turn, with a car you do not own built on this client alone
-- (GarageView's static car, as the garage shows a car you are not in), in
-- the dealership's room and light (GarageThemes.DEALER) whatever look the
-- player's garage has. So going there is going to the garage, exactly as
-- the menu's CUSTOMIZE does: on foot you are stood at its door when you
-- leave; driving your own car, the car is parked there and you are put back
-- in it. This module is the garage panel's counterpart for that mode: it
-- takes the screen as the view opens (UI/Screens/DealerLot draws it), holds
-- the pick, and hands the screen back as it closes.
--
-- BUY is behind the confirm sheet and the server's (ShopAction "buyCar")
-- decides. A car bought is driven: the view closes and the car is asked
-- for. The way back (BACK) closes the view and opens the menu on MY CARS
-- again.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shop = require(Shared:WaitForChild("Shop"))
local DriftStyles = require(Shared:WaitForChild("DriftStyles"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))

local Client = script.Parent
local SpawnMenu = require(Client:WaitForChild("SpawnMenu"))
local TopBar = require(Client:WaitForChild("TopBar"))
local TouchControls = require(Client:WaitForChild("TouchControls"))
local Garage = Client:WaitForChild("Garage")
local GarageView = require(Garage:WaitForChild("GarageView"))
local GarageSounds = require(Garage:WaitForChild("GarageSounds"))
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Modal = require(UI:WaitForChild("Components"):WaitForChild("Modal"))
local Toast = require(UI:WaitForChild("Components"):WaitForChild("Toast"))
local LotScreen = require(UI:WaitForChild("Screens"):WaitForChild("DealerLot"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))

local Dealer = {}

-- The garage's own: the attribute the HUD and the pop-outs stand down for,
-- and the layer its panel draws on.
local OPEN_ATTRIBUTE = "GarageOpen"
local DISPLAY_ORDER = 15
-- What a buy, a rental or a test drive can answer (ShopService).
local MESSAGES: { [string]: string } = {
	cash = "Not enough cash",
	owned = "You own this car already",
	unavailable = "The dealer is unavailable right now. Nothing was charged",
	busy = "One moment, then try again",
	unknown = "That car is not for sale",
	again = "Try another car, or this one again soon",
}

local player = Players.LocalPlayer
local remotes: Folder? = nil
local gui: ScreenGui? = nil
local view: { scale: number, paint: () -> (), destroy: () -> () }? = nil
local toast: Toast.Show? = nil
local sheet: Modal.Sheet? = nil
local selected = ""
local working = false
-- What follows the view closing: the menu again (the way back), or the car
-- just bought.
local after: { menu: boolean, drive: string? } = { menu = false, drive = nil }
local sizeConn: RBXScriptConnection? = nil
local function owned(id: string): boolean
	local csv = tostring(player:GetAttribute("Cars") or "")
	return Shop.ownsCar(string.split(csv, ","), id)
end

local function priceOf(id: string): number
	return Shop.price(Shop.carPrice(id), player:GetAttribute("PassVip") == true)
end

local function cashNow(): number
	local c = player:GetAttribute("Cash")
	return if type(c) == "number" then c else 0
end

-- The cars for sale, in the menu's order.
local function forSale(): { LotScreen.Car }
	local out: { LotScreen.Car } = {}
	for _, c in SpawnMenu.cars() do
		if not owned(c.id) then
			local tuning = c.entry.tuning
			local art = Make.painted[c.id]
			table.insert(out, {
				id = c.id,
				name = c.entry.displayName,
				drive = DriftStyles.layoutOf({ drivetrain = (tuning and tuning.drivetrain) or {} }),
				price = priceOf(c.id),
				rent = Shop.rentPrice(Shop.carPrice(c.id), player:GetAttribute("PassVip") == true),
				-- What the car is in this game: the big four-by-fours (the
				-- natl cars) by their weight, the rest saloons.
				body = if c.entry.rig.massKg >= 2000 then "SUV" else "SEDAN",
				image = if art then art.image else nil,
			})
		end
	end
	return out
end

-- The layout on the LAYOUT chip (LotScreen.LAYOUTS), while the owner
-- chooses between round three's concepts A to D; GARAGE (D) first, the
-- one they pointed at with C (2026-12-09: "basically something like this").
local LAYOUT_ATTRIBUTE = "DealerLayout"
local function layoutNow(): LotScreen.Layout
	local v = player:GetAttribute(LAYOUT_ATTRIBUTE)
	if v == "gallery" then
		return "gallery"
	elseif v == "lineup" then
		return "lineup"
	elseif v == "compare" then
		return "compare"
	end
	return "garage"
end

-- The car of yours COMPARE marks the bars with: the first in the menu's
-- order.
local function yours(): { id: string, name: string }?
	for _, c in SpawnMenu.cars() do
		if owned(c.id) then
			return { id = c.id, name = c.entry.displayName }
		end
	end
	return nil
end

local function closeSheet()
	local sh = sheet
	sheet = nil
	if sh then
		sh.holder:Destroy()
	end
end

-- The ROOM chip's word: which of the dealership's rooms ("2/3").
local function roomWord(): string
	local id = GarageThemes.dealer(player:GetAttribute(GarageThemes.DEALER_ATTRIBUTE))
	return `{table.find(GarageThemes.DEALER_ROOMS, id) or 1}/{#GarageThemes.DEALER_ROOMS}`
end

local function buy()
	if working or sheet then
		return
	end
	local g, v = gui, view
	local id = selected
	if not g or not v or id == "" or owned(id) then
		return
	end
	local r = remotes
	local action = if r then r:FindFirstChild("ShopAction") else nil
	local say = toast
	if not action or not action:IsA("RemoteFunction") then
		if say then
			say(MESSAGES.unavailable, "error")
		end
		return
	end
	local name = ""
	for _, c in SpawnMenu.cars() do
		if c.id == id then
			name = c.entry.displayName
		end
	end
	GarageSounds.play("tap")
	local sh: Modal.Sheet
	sh = Modal.buy(g, v.scale, {
		title = "BUY THIS CAR",
		name = name,
		price = priceOf(id),
	}, closeSheet, function()
		if working then
			return
		end
		working = true
		sh.update(cashNow(), true)
		local ok, reply = pcall(function()
			return action:InvokeServer("buyCar", id)
		end)
		working = false
		local status = if ok and type(reply) == "table" then reply.status else "unavailable"
		closeSheet()
		if status == "done" then
			GarageSounds.play("buy")
						after = { menu = false, drive = id }
			GarageView.leave()
		else
			GarageSounds.play("error")
			local s2 = toast
			if s2 then
				s2(MESSAGES[status] or MESSAGES.unavailable, "error")
			end
		end
	end)
	sheet = sh
	sh.update(cashNow(), false)
end

-- When each car may be test driven again (os.clock): from the server's
-- answer, or from a test drive's end.
local againAt: { [string]: number } = {}

local function status(id: string): LotScreen.Status
	local wait = (againAt[id] or 0) - os.clock()
	return { rentLeft = Borrowed.rentLeft(id), againIn = if wait > 0 then wait else nil }
end

local function nameOf(id: string): string
	for _, c in SpawnMenu.cars() do
		if c.id == id then
			return c.entry.displayName
		end
	end
	return ""
end

local function shopAction(): RemoteFunction?
	local r = remotes
	local action = if r then r:FindFirstChild("ShopAction") else nil
	if action and action:IsA("RemoteFunction") then
		return action
	end
	local say = toast
	if say then
		say(MESSAGES.unavailable, "error")
	end
	return nil
end

-- Out of the showroom and into `id` (bought, rented or on a test drive).
local function driveAway(id: string)
	after = { menu = false, drive = id }
	GarageView.leave()
end

-- RENT: behind the confirm sheet, as BUY is; done, into the car. Rented
-- already, the same buys more time and stays.
local function rent()
	if working or sheet then
		return
	end
	local g, v = gui, view
	local id = selected
	if not g or not v or id == "" or owned(id) then
		return
	end
	local action = shopAction()
	if not action then
		return
	end
	local more = Borrowed.rentLeft(id) ~= nil
	GarageSounds.play("tap")
	local sh: Modal.Sheet
	sh = Modal.buy(g, v.scale, {
		title = if more then `RENT {ShopConfig.rent.minutes} MIN MORE` else `RENT FOR {ShopConfig.rent.minutes} MIN`,
		name = nameOf(id),
		price = Shop.rentPrice(Shop.carPrice(id), player:GetAttribute("PassVip") == true),
	}, closeSheet, function()
		if working then
			return
		end
		working = true
		sh.update(cashNow(), true)
		local ok, reply = pcall(function()
			return action:InvokeServer("rentCar", id)
		end)
		working = false
		local st = if ok and type(reply) == "table" then reply.status else "unavailable"
		closeSheet()
		if st == "done" then
			GarageSounds.play("buy")
			if more then
				local cur = view
				if cur then
					cur.paint()
				end
			else
				driveAway(id)
			end
		else
			GarageSounds.play("error")
			local say = toast
			if say then
				say(MESSAGES[st] or MESSAGES.unavailable, "error")
			end
		end
	end)
	sheet = sh
	sh.update(cashNow(), false)
end

-- TEST DRIVE: free, at once.
local function testDrive()
	if working or sheet then
		return
	end
	local id = selected
	if id == "" or owned(id) then
		return
	end
	local action = shopAction()
	if not action then
		return
	end
	working = true
	local ok, reply = pcall(function()
		return action:InvokeServer("testDrive", id)
	end)
	working = false
	local st = if ok and type(reply) == "table" then reply.status else "unavailable"
	if st == "done" then
		GarageSounds.play("buy")
		driveAway(id)
		return
	end
	if st == "again" and type(reply) == "table" and type(reply.wait) == "number" then
		againAt[id] = os.clock() + reply.wait
	end
	GarageSounds.play("error")
	local say = toast
	if say then
		say(MESSAGES[st] or MESSAGES.unavailable, "error")
	end
	local v = view
	if v then
		v.paint()
	end
end

-- DRIVE: a rented car, straight into it.
local function drive()
	if working or sheet or selected == "" or not Borrowed.rentLeft(selected) then
		return
	end
	GarageSounds.play("tap")
	driveAway(selected)
end

local function build()
	local g = gui
	if not g then
		return
	end
	closeSheet()
	local old = view
	if old then
		old.destroy()
	end
	local cars = forSale()
	local found = false
	for _, c in cars do
		found = found or c.id == selected
	end
	if not found and cars[1] then
		selected = cars[1].id
		GarageView.setCar(selected)
	end
	GarageView.setPanelOpen(true)
	local touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
	local function pick(id: string)
		if working or sheet or id == selected then
			return
		end
		GarageSounds.play("tap")
		selected = id
		GarageView.setCar(id)
		local cur = view
		if cur then
			cur.paint()
		end
	end
	local function back()
		if working or sheet then
			return
		end
		GarageSounds.play("tap")
		after = { menu = true, drive = nil }
		GarageView.leave()
	end
	local function nextRoom(): string
		if not working and not sheet then
			local rooms = GarageThemes.DEALER_ROOMS
			local at = table.find(rooms, GarageThemes.dealer(player:GetAttribute(GarageThemes.DEALER_ATTRIBUTE))) or 1
			player:SetAttribute(GarageThemes.DEALER_ATTRIBUTE, rooms[at % #rooms + 1])
			GarageSounds.play("tap")
			GarageView.refreshDealerRoom()
		end
		return roomWord()
	end
	local layout: LotScreen.Layout = layoutNow()
	local function nextLayout()
		if working or sheet then
			return
		end
		local all = LotScreen.LAYOUTS
		local at = table.find(all, layout) or 1
		player:SetAttribute(LAYOUT_ATTRIBUTE, all[at % #all + 1])
		GarageSounds.play("tap")
		-- After the tap's own handler: this screen is rebuilt under it.
		task.defer(build)
	end
	local lot = LotScreen.build(g, {
		layout = layout,
		statNames = GarageConfig.dealer.statNames,
		stats = function(id: string): { number }
			return GarageConfig.dealer.stats[id] or GarageConfig.dealer.default
		end,
		yours = yours(),
		nextLayout = nextLayout,
		roomWord = roomWord(),
		touch = touch,
		rowLeft = TopBar.rowLeft(),
		cars = cars,
		picked = function()
			return selected
		end,
		cash = cashNow,
		status = status,
		rentMinutes = ShopConfig.rent.minutes,
		pick = pick,
		buy = buy,
		rent = rent,
		testDrive = testDrive,
		drive = drive,
		back = back,
		room = nextRoom,
	})
	view = lot
	toast = Toast.new(g, lot.scale, 8)
	-- The car stands in the gap the layout leaves it.
	GarageView.setPanelOffset(lot.offset, true)
	GarageView.setPanelLift(GarageConfig.dealer.lift[layout] or 0)
	-- And as far back as the layout's gap wants it.
	GarageView.setFraming(GarageConfig.dealer.framing[layout] or 1)
end

local function onEnter(carId: string, _preview: Model)
	selected = carId
	after = { menu = false, drive = nil }
	working = false
	player:SetAttribute(OPEN_ATTRIBUTE, true)
	-- The menu the + was tapped in, the top row's button, Roblox's own
	-- touch controls: the showroom takes the screen, as the garage does.
	SpawnMenu.close()
	SpawnMenu.setOpenButtonHidden(true)
	TouchControls.hide("dealer")
	local g = Instance.new("ScreenGui")
	g.Name = "Dealer"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- The strip runs off the screen's edges, past the safe area; what is
	-- read and tapped on it stays inside it.
	g.ClipToDeviceSafeArea = false
	g.DisplayOrder = DISPLAY_ORDER
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	build()
	sizeConn = g:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if gui == g then
			build()
		end
	end)
end

local function onLeave()
	local conn = sizeConn
	sizeConn = nil
	if conn then
		conn:Disconnect()
	end
	closeSheet()
	local v = view
	view = nil
	if v then
		v.destroy()
	end
	toast = nil
	local g = gui
	gui = nil
	if g then
		g:Destroy()
	end
	working = false
	player:SetAttribute(OPEN_ATTRIBUTE, nil)
	SpawnMenu.setOpenButtonHidden(false)
	TouchControls.show("dealer")
	GarageView.setPanelLift(0)
	GarageView.setFraming(1)
	local next = after
	after = { menu = false, drive = nil }
	if next.drive then
		SpawnMenu.requestCar(next.drive)
	elseif next.menu then
		SpawnMenu.openTab("cars")
	end
end

-- From the + card: the showroom with `carId` (or the first car for sale) on
-- the turntable. False when there is nothing for sale or the view could
-- not open (it says why).
function Dealer.open(carId: string?): boolean
	local cars = forSale()
	if #cars == 0 then
		return false
	end
	local id = cars[1].id
	for _, c in cars do
		if c.id == carId then
			id = c.id
		end
	end
	return GarageView.visit(id, "dealer")
end

function Dealer.isOpen(): boolean
	return gui ~= nil
end

function Dealer.start(folder: Folder)
	remotes = folder
	GarageView.onDealerEnter = onEnter
	GarageView.onDealerLeave = onLeave
	SpawnMenu.onDealer(Dealer.open)
	for _, name in { "Cash", "PassVip" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			local v, sh = view, sheet
			if v then
				v.paint()
			end
			if sh then
				sh.update(cashNow(), working)
			end
		end)
	end
	-- A rental bought, run out or extended: the clocks and the buttons.
	player:GetAttributeChangedSignal("Rentals"):Connect(function()
		local v = view
		if v then
			v.paint()
		end
	end)
	-- A test drive's time is up and the server took the car back: the
	-- showroom opens on it again (as GTA's do), and that car waits its turn
	-- before another drive.
	player:GetAttributeChangedSignal("TestDriveBack"):Connect(function()
		local raw = player:GetAttribute("TestDriveBack")
		local id = if type(raw) == "string" then string.match(raw, "^([%w_]+):") else nil
		if not id then
			return
		end
		againAt[id] = os.clock() + ShopConfig.testDrive.again
		task.delay(0.6, function()
			if not gui and not owned(id) then
				Dealer.open(id)
			end
		end)
	end)
	-- A car bought elsewhere leaves the strip.
	player:GetAttributeChangedSignal("Cars"):Connect(function()
		if gui and not after.drive then
			build()
		end
	end)
end

return Dealer
