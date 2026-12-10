--!strict
-- The DEALERSHIP as a showroom (the owner's picks of 2026-11-13, concepts
-- dealer_F_turntable and dealer_J_inside: "ok implement these 2 ontop of
-- current dealership options"). The + card in MY CARS opens it (the menu's
-- `dealer` hook) in place of the menu's own list of cars for sale, which
-- stays as the third look:
--   floor    F: the showroom, a pane with the name, the price and BUY, the
--            cars for sale along the foot
--   inside   J: the same showroom with OUTSIDE and INSIDE, the cabin seen
--            from the driver's seat
--   list     the menu's list (Menu/Cars), paintings on the painted road
--   lot      the dealership dressed as the other menus (2026-12-10: "make
--            sure it matches a) the cars needs etc with game context and b)
--            the other UIs for the other pages. add a buy rent and test
--            drive option"): the store's panel on the right with BUY, RENT
--            and TEST DRIVE, BACK bottom left, the cars along the foot
--            (UI/Screens/DealerLot). The first, so what an unset attribute
--            draws.
-- The LocalPlayer attribute DealerLook names the one in use; the LAYOUT chip
-- on each walks to the next, while the owner chooses.
--
-- RENT and TEST DRIVE (server Rentals, ShopConfig.rent / testDrive) are the
-- lot's: renting is behind the confirm sheet as BUY is, a test drive is
-- free and starts at once. Either closes the view and puts you in the car.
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
-- takes the screen as the view opens (UI/Screens/Dealer draws it), holds
-- the pick, and hands the screen back as it closes.
--
-- BUY is behind the confirm sheet, as it is in the list, and the server's
-- (ShopAction "buyCar") decides. A car bought is driven: the view closes and
-- the car is asked for, as the list does. The way back (the title) closes
-- the view and opens the menu on MY CARS again.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shop = require(Shared:WaitForChild("Shop"))
local DriftStyles = require(Shared:WaitForChild("DriftStyles"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))
local CarCockpits = require(Shared:WaitForChild("CarCockpits"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))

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
local Screen = require(UI:WaitForChild("Screens"):WaitForChild("Dealer"))
local LotScreen = require(UI:WaitForChild("Screens"):WaitForChild("DealerLot"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))

local Dealer = {}

export type Look = "lot" | "floor" | "inside" | "list"
-- The LocalPlayer attribute that names the look, and the looks in the
-- LAYOUT chip's order. The showroom's floor first: it is the owner's newest
-- pick; the list is what there was before.
Dealer.ATTRIBUTE = "DealerLook"
Dealer.LOOKS = { "lot", "floor", "inside", "list" } :: { Look }

-- The garage's own: the attribute the HUD and the pop-outs stand down for,
-- and the layer its panel draws on.
local OPEN_ATTRIBUTE = "GarageOpen"
local DISPLAY_ORDER = 15
-- What a buy can answer (ShopService), as the list says it.
local MESSAGES: { [string]: string } = {
	cash = "Not enough cash",
	owned = "You own this car already",
	unavailable = "The dealer is unavailable right now. Nothing was charged",
	busy = "One moment, then try again",
	unknown = "That car is not for sale",
	again = "Try another car, or this one again soon",
}
-- The picture window (J): the car on the turntable again, small, seen the
-- other way (the cabin while you stand outside, the outside while you sit
-- in it), in a viewport of its own. A viewport has one flat light and no
-- room: the desert's painting stands behind it for the windscreen to show.
--   cabinFov, pitchDeg   the driver's eye in it
--   glass     the copy's glass is cleared to this, so the desert shows
--   outFov, outFrom      the outside view: its field of view and where the
--             eye stands from the car's middle, in the car's lengths (right,
--             up, ahead of the nose)
--   ambient, light, lightFrom   the viewport's light
local WINDOW = {
	cabinFov = 78,
	pitchDeg = -4,
	glass = 0.8,
	outFov = 32,
	outFrom = Vector3.new(0.75, 0.32, -1.35),
	ambient = Color3.fromRGB(150, 138, 128),
	light = Color3.fromRGB(255, 214, 170),
	lightFrom = Vector3.new(0.6, -0.55, 0.5),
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
-- When the screen was last built. The LAYOUT chip builds it again under the
-- finger that tapped it, so a tap this soon after is the same tap (a look
-- walked on by itself once in the emulator, 2026-11-13; not reproduced).
local builtAt = -math.huge
local LAYOUT_REST = 0.4

function Dealer.look(): Look
	local raw = player:GetAttribute(Dealer.ATTRIBUTE)
	local look: Look = if raw == "inside" then "inside"
		elseif raw == "list" then "list"
		elseif raw == "floor" then "floor"
		else "lot"
	return look
end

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

local function closeSheet()
	local sh = sheet
	sheet = nil
	if sh then
		sh.holder:Destroy()
	end
end

-- The picture window: a copy of the car on the turntable in a viewport,
-- the eye at the driver's (or outside, while the view's own eye is inside).
local function drawWindow(into: Frame)
	local had = into:FindFirstChild("Picture")
	local source = GarageView.preview()
	local _, inside = GarageView.hasCabin(), GarageView.inCabin()
	local key = `{selected}|{inside}`
	if had and had:GetAttribute("Shows") == key then
		return
	end
	if had then
		had:Destroy()
	end
	if not source then
		return
	end
	local picture = Make.frame(into, "Picture")
	picture.Size = UDim2.fromScale(1, 1)
	picture:SetAttribute("Shows", key)
	-- The desert behind (the showroom's back painting).
	local glassCfg = GarageThemes.themes.showroom.glass
	local backPainting = if glassCfg then glassCfg.back else nil
	local tile = if backPainting then backPainting.tiles[2] else nil
	if tile then
		local back = Make.image(picture, "Desert", tile)
		back.Size = UDim2.fromScale(1, 1)
		back.ScaleType = Enum.ScaleType.Crop
	end
	local port = Instance.new("ViewportFrame")
	port.Name = "Car"
	port.BackgroundTransparency = 1
	port.Size = UDim2.fromScale(1, 1)
	port.Ambient = WINDOW.ambient
	port.LightColor = WINDOW.light
	port.LightDirection = WINDOW.lightFrom
	port.ZIndex = 2
	port.Parent = picture
	local ok, err = pcall(function()
		local copy = source:Clone()
		local shadow = copy:FindFirstChild("GarageCarShadow")
		if shadow then
			shadow:Destroy()
		end
		local rig = copy:FindFirstChild("Rig")
		local chassis = if rig then rig:FindFirstChild("Chassis") else nil
		local mount = if chassis then chassis:FindFirstChild("BodyMount") else nil
		if not chassis or not chassis:IsA("BasePart") or not mount or not mount:IsA("Attachment") then
			error("the copy has no chassis")
		end
		copy.Parent = port
		local cam = Instance.new("Camera")
		cam.Parent = port
		port.CurrentCamera = cam
		local frame = chassis.CFrame * mount.CFrame
		local cockpit = CarCockpits.of(selected)
		if not inside and cockpit then
			-- The cabin: the driver's eye, looking ahead.
			local body = copy:FindFirstChild(VehicleRig.BODY)
			if body then
				for _, d in body:GetChildren() do
					if d:IsA("BasePart") and string.sub(d.Name, 1, 5) == "Glass" then
						d.Transparency = math.max(d.Transparency, WINDOW.glass)
					end
				end
			end
			local e = cockpit.eyeM
			local f = VehicleRig.scaleOf(ConfigLoader.entry(selected)) / ConfigLoader.current().units.metersPerStud
			cam.FieldOfView = WINDOW.cabinFov
			cam.CFrame = CFrame.new(frame * Vector3.new(e[1] * f, e[2] * f, e[3] * f)) * frame.Rotation * CFrame.Angles(math.rad(WINDOW.pitchDeg), 0, 0)
		else
			-- The outside: three quarters from ahead of the nose.
			local box, size = copy:GetBoundingBox()
			local len = math.max(size.X, size.Z)
			local from = WINDOW.outFrom
			local eye = box.Position + frame.Rotation * Vector3.new(from.X * len, from.Y * len, from.Z * len)
			cam.FieldOfView = WINDOW.outFov
			cam.CFrame = CFrame.lookAt(eye, box.Position)
		end
	end)
	if not ok then
		warn("[Dealer] the picture window:", err)
		picture:Destroy()
	end
end

-- The ROOM chip's word: which of the dealership's rooms ("2/3").
local function roomWord(): string
	local id = GarageThemes.dealer(player:GetAttribute(GarageThemes.DEALER_ATTRIBUTE))
	return `{table.find(GarageThemes.DEALER_ROOMS, id) or 1}/{#GarageThemes.DEALER_ROOMS}`
end

local function lookWord(look: Look): string
	return `{table.find(Dealer.LOOKS, look) or 1}/{#Dealer.LOOKS}`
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
			-- Out of the showroom and into the car, as the list does it.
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
	local look: Look = Dealer.look()
	local screenLook: Screen.Look = if look == "inside" then "inside" else "floor"
	local framing = if look == "lot" then "lot" else screenLook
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
	GarageView.setPanelOffset(GarageConfig.dealer.offset[framing], true)
	GarageView.setPanelLift(GarageConfig.dealer.lift[framing])
	if screenLook ~= "inside" and GarageView.inCabin() then
		-- F has no way back out of the cabin.
		GarageView.setCabin(false)
	end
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
	local function layout()
		if working or sheet or os.clock() - builtAt < LAYOUT_REST then
			return
		end
		local at = table.find(Dealer.LOOKS, Dealer.look()) or 1
		player:SetAttribute(Dealer.ATTRIBUTE, Dealer.LOOKS[at % #Dealer.LOOKS + 1])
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
	if look == "lot" then
		local lot = LotScreen.build(g, {
			lookWord = lookWord(look),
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
			layout = layout,
			room = nextRoom,
		})
		view = lot
		builtAt = os.clock()
		toast = Toast.new(g, lot.scale, 8)
		return
	end
	local v: Screen.View
	v = Screen.build(g, {
		look = screenLook,
		lookWord = lookWord(look),
		touch = touch,
		rowLeft = TopBar.rowLeft(),
		cars = cars :: any,
		picked = function()
			return selected
		end,
		cash = cashNow,
		cabin = function()
			return GarageView.hasCabin(), GarageView.inCabin()
		end,
		pick = pick,
		buy = buy,
		back = back,
		layout = layout,
		roomWord = roomWord(),
		room = nextRoom,
		setCabin = function(on: boolean)
			if working or sheet then
				return
			end
			if GarageView.setCabin(on) then
				GarageSounds.play("tap")
				-- The fade is the view's; the tabs and the window follow it.
				task.delay(GarageConfig.fadeSeconds + 0.03, function()
					if view == v then
						v.paint()
					end
				end)
			end
		end,
		window = if screenLook == "inside" then drawWindow else nil,
	})
	view = v
	builtAt = os.clock()
	toast = Toast.new(g, v.scale, 8)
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
	-- F's pane and strip run off the screen's right edge, past the safe
	-- area; what is read and tapped on them stays inside it.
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
	local next = after
	after = { menu = false, drive = nil }
	if next.drive then
		SpawnMenu.requestCar(next.drive)
	elseif next.menu then
		SpawnMenu.openTab("cars")
	end
end

-- From the + card: the showroom with `carId` (or the first car for sale) on
-- the turntable. False when the look in use is the menu's list, when there
-- is nothing for sale, or when the view could not open (it says why).
function Dealer.open(carId: string?): boolean
	if Dealer.look() == "list" then
		return false
	end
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
	-- The LAYOUT chip (or the attribute set by hand): the other showroom
	-- layout in place, or out to the menu's list.
	player:GetAttributeChangedSignal(Dealer.ATTRIBUTE):Connect(function()
		if not gui then
			return
		end
		if Dealer.look() == "list" then
			after = { menu = true, drive = nil }
			GarageView.leave()
		else
			build()
		end
	end)
end

return Dealer
