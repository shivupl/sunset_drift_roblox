--!strict
-- The DEALERSHIP as a showroom. The + card in MY CARS opens it (the menu's
-- `dealer` hook): the dealership dressed as the other menus (2026-12-10:
-- "make sure it matches a) the cars needs etc with game context and b) the
-- other UIs for the other pages. add a buy rent and test drive option"):
-- the card on the right with BUY, RENT and TEST DRIVE, BACK at the top left,
-- the cars on a rail along the whole foot (UI/Screens/DealerLot: round
-- three's LINEUP, the one layout kept, 2026-12-10). Its ROOM chip walks the
-- dealership's two rooms. The older layouts (the showroom floor F, inside J
-- with its cabin view, the menu's list; then GALLERY, COMPARE and GARAGE)
-- were removed.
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
local StarterGui = game:GetService("StarterGui")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shop = require(Shared:WaitForChild("Shop"))
local DriftStyles = require(Shared:WaitForChild("DriftStyles"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))

local Client = script.Parent
local SpawnMenu = require(Client:WaitForChild("SpawnMenu"))
local TopBar = require(Client:WaitForChild("TopBar"))
local TouchControls = require(Client:WaitForChild("TouchControls"))
local Garage = Client:WaitForChild("Garage")
local GarageView = require(Garage:WaitForChild("GarageView"))
local GarageInterior = require(Garage:WaitForChild("GarageInterior"))
local GarageSounds = require(Garage:WaitForChild("GarageSounds"))
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Modal = require(UI:WaitForChild("Components"):WaitForChild("Modal"))
local Toast = require(UI:WaitForChild("Components"):WaitForChild("Toast"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CarTiles = require(UI:WaitForChild("Components"):WaitForChild("CarTiles"))
local DealerMenus = require(UI:WaitForChild("Components"):WaitForChild("DealerMenus"))
local LotScreen = require(UI:WaitForChild("Screens"):WaitForChild("DealerLot"))
local Ahead = require(Client:WaitForChild("Ahead"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local PackShow = require(Client:WaitForChild("PackShow"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))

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

-- The pack a car comes with (STARTER, VIP), when only a pack has it: its
-- BUY goes to that pack's showroom (client PackShow).
local function packName(id: string): string?
	local pack = Shop.packOf(id)
	return if pack then string.upper(ShopConfig.passes[pack].name) else nil
end

-- The order the list is in (ShopConfig.carSorts), kept for the session.
local sortBy = ShopConfig.carSorts[1]

-- The cars for sale in that order (Shop.sortCars; until 2026-12-24 the
-- catalog's, which is the order they were built in), then the ones you own
-- (ticked; the owner, 2026-12-16: "show the ones i already own but at the end
-- of the menu").
local function forSale(): { LotScreen.Car }
	local out: { LotScreen.Car } = {}
	local vip = player:GetAttribute("PassVip") == true
	for pass = 1, 2 do
		for _, c in SpawnMenu.cars() do
			if owned(c.id) ~= (pass == 2) then
				continue
			end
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
				-- (GarageConfig.dealer.saloons: a heavy one that is a saloon.)
				body = if c.entry.rig.massKg >= 2000 and not GarageConfig.dealer.saloons[c.id] then "SUV" else "SEDAN",
				image = if art then art.image else nil,
				class = Shop.carClass(c.id),
				vipPrice = if not vip and Shop.carPrice(c.id) >= ShopConfig.vipShownFrom then Shop.price(Shop.carPrice(c.id), true) else nil,
				owned = pass == 2,
				pack = packName(c.id),
			})
		end
	end
	return Shop.sortCars(out, sortBy, cashNow())
end

-- The platform's light in the car's class (Theme.carClass `seam`).
local function lightFor(id: string, seconds: number)
	local class = Theme.carClass[if Shop.packOf(id) then "pack" else Shop.carClass(id)]
	GarageInterior.seam(if class then class.seam else nil, seconds)
end

local function closeSheet()
	local sh = sheet
	sheet = nil
	if sh then
		sh.holder:Destroy()
	end
end

-- The BUMPER or DRIFT KIT switch's choice (flipExtra, below).
local tried: boolean? = nil -- what was last chosen on the car picked
local saving = false

-- Sends the last choice, and again if it changed on the way.
local function saveExtra(id: string, slot: string)
	local r = remotes
	local action = if r then r:FindFirstChild("CosmeticsAction") else nil
	if saving or not action or not action:IsA("RemoteFunction") then
		return
	end
	saving = true
	local on: boolean? = nil
	while selected == id and tried ~= nil and tried ~= on do
		on = tried
		pcall(function()
			return action:InvokeServer("equip", id, slot, if on then nil else CarLook.OFF)
		end)
	end
	saving = false
end

-- Out of the dealership into that car, as it was on show: with its drift kit
-- off, it comes without (the owner, 2026-12-23: "one version where its a
-- regular car ... and then one drift version"). Saved before it is spawned.
local function driveAway(id: string)
	local slot = CarCosmetics.extraSlot(id)
	if slot and tried ~= nil then
		working = true
		saveExtra(id, slot)
		working = false
		if not gui then
			return -- left while it was saved
		end
	end
	after = { menu = false, drive = id }
	GarageView.leave()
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
	local pack = Shop.packOf(id)
	if pack then
		GarageSounds.play("tap")
		PackShow.open(pack, id)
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
			driveAway(id)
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
	return { rentLeft = Borrowed.rentLeft(id), againIn = if wait > 0 then wait else nil, owned = owned(id) }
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
-- RENT: behind the confirm sheet, as BUY is; done, into the car. Rented
-- already, the same buys more time and stays.
local function rent()
	if working or sheet then
		return
	end
	local g, v = gui, view
	local id = selected
	if not g or not v or id == "" or owned(id) or Shop.packOf(id) then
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

-- DRIVE: a rented car or one you own, straight into it.
local function drive()
	if working or sheet or selected == "" or not (Borrowed.rentLeft(selected) or owned(selected)) then
		return
	end
	GarageSounds.play("tap")
	driveAway(selected)
end

-- The BUMPER or DRIFT KIT switch (the owner, 2026-12-23: "also show the bumper
-- on/off button for it"). On the car shown at once, the camera going round to
-- the piece as the garage's does; a car you own keeps it (the garage's own
-- "equip"), any other is only tried, until it is bought, rented or test driven
-- (driveAway), and stands as it was when picked again.
local shotToken = 0

local function extraOn(): boolean
	if tried ~= nil then
		return tried
	end
	local slot = CarCosmetics.extraSlot(selected)
	return slot == nil or (GarageView.savedLook(selected) :: any)[slot] ~= CarLook.OFF
end

local function flipExtra()
	local id = selected
	local slot = CarCosmetics.extraSlot(id)
	local m = GarageView.preview()
	if working or sheet or not slot or not m or m:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) ~= id then
		return
	end
	local on = not extraOn()
	tried = on
	local look = table.clone(GarageView.savedLook(id)) :: any
	look[slot] = if on then nil else CarLook.OFF
	CarCosmetics.apply(m, look, id)
	GarageSounds.play("fit")
	GarageView.focus(slot)
	shotToken += 1
	local mine = shotToken
	task.delay(GarageConfig.extraShotSeconds, function()
		if mine == shotToken and gui and GarageView.showing() == slot then
			GarageView.focus(GarageConfig.FULL)
		end
	end)
	local v = view
	if v then
		v.paint()
	end
	if owned(id) then
		GarageView.carChanged()
		task.spawn(saveExtra, id, slot)
	end
end

local listWas: boolean? = nil
local function playerList(on: boolean)
	if not on and listWas == nil then
		listWas = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList)
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, false)
	elseif on and listWas ~= nil then
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.PlayerList, listWas)
		listWas = nil
	end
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
		tried = nil
		GarageView.setCar(selected)
		lightFor(selected, 0)
	end
	GarageView.setPanelOpen(true)
	local touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
	local function pick(id: string, quiet: boolean?, beside: { string }?)
		if working or sheet or id == selected then
			return
		end
		if not quiet then
			GarageSounds.play("tap")
		end
		selected = id
		tried = nil
		shotToken += 1
		-- The rail and the card answer the tap at once; the car follows when
		-- it can be drawn whole (GarageView.setCar yields until then).
		local cur = view
		if cur then
			cur.paint()
		end
		if not GarageView.setCar(id) or not gui or selected ~= id then
			return
		end
		lightFor(id, GarageConfig.dealer.seamSeconds)
		cur = view
		if cur then
			cur.paint()
		end
		-- Its neighbours on the list are the likeliest next.
		local near: { string } = {}
		if beside then
			for _, k in beside do
				table.insert(near, `car {k}`)
			end
		end
		if #near > 0 then
			Ahead.near(near)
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
	local lot = LotScreen.build(g, {
		statNames = GarageConfig.dealer.statNames,
		stats = function(id: string): { number }
			return GarageConfig.dealer.stats[id] or GarageConfig.dealer.default
		end,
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
		sorted = function()
			return sortBy
		end,
		sort = function(): { string }
			local all = ShopConfig.carSorts
			sortBy = all[(table.find(all, sortBy) or 0) % #all + 1]
			return Dealer.order()
		end,
		vip = function()
			if working or sheet then
				return
			end
			GarageSounds.play("tap")
			PackShow.open("vip", selected)
		end,
		extra = { slot = CarCosmetics.extraSlot, on = extraOn, flip = flipExtra },
	})
	view = lot
	toast = Toast.new(g, lot.scale, 8)
	-- The car stands in the room left of the card, over the rail.
	GarageView.setPanelOffset(lot.offset + GarageConfig.dealer.shift, true)
	-- Roblox's player list sits over a PC's list at the screen's top right
	-- and takes its clicks (SUV went to it, 2026-12-16): hidden while a PC's
	-- layout is open, given back as it was on leaving.
	playerList(not lot.listRight)
	local look = if lot.listRight then GarageConfig.dealer.pc else GarageConfig.dealer
	GarageView.setPanelLift(look.lift)
	GarageView.setFraming(look.framing)
end

local function onEnter(carId: string, _preview: Model)
	selected = carId
	tried = nil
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
	lightFor(selected, 0)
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
	playerList(true)
	local next = after
	after = { menu = false, drive = nil }
	if next.drive then
		SpawnMenu.requestCar(next.drive)
	elseif next.menu then
		SpawnMenu.openTab("cars")
	end
end

-- From the + card: the showroom with `carId` on the turntable, or the best
-- car the cash in hand buys (Shop.firstCar). False when there is nothing for sale or the view could
-- not open (it says why).
function Dealer.open(carId: string?): boolean
	local cars = forSale()
	if #cars == 0 then
		return false
	end
	local id = Shop.firstCar(cars, cashNow()) or cars[1].id
	for _, c in cars do
		if c.id == carId then
			id = c.id
		end
	end
	return GarageView.visit(id, "dealer")
end

-- The cars on the rail, in its order (client AheadPlan fetches them so).
function Dealer.order(): { string }
	local out: { string } = {}
	for _, c in forSale() do
		table.insert(out, c.id)
	end
	return out
end

-- The car it opens on.
function Dealer.first(): string?
	return Shop.firstCar(forSale(), cashNow())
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
	-- The looks the owner is choosing from (CarTiles, DealerMenus): the page is
	-- drawn again in the one just taken.
	for _, name in { CarTiles.CARDS, DealerMenus.MENU } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if gui and not sheet then
				build()
			end
		end)
	end
	-- A car bought elsewhere leaves the strip.
	player:GetAttributeChangedSignal("Cars"):Connect(function()
		if gui and not after.drive then
			build()
		end
	end)
end

return Dealer
