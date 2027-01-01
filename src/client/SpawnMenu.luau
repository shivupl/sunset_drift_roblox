--!strict
-- The spawn menu: pick a car from the catalog and the server builds it in
-- your bay slot with you in the driver's seat.
--
-- It opens by itself once the world is built (you start on foot), and M,
-- the CARS button (a desktop) or the top bar's GARAGE and SETTINGS (a
-- phone, TopBar) open it again at any time, driving or not. Spawning while
-- driving replaces the car you are in. Every car comes from CarCatalog, so
-- a new catalog entry shows up with no code change.
--
-- The screen is the Menu's (ui-flow, 2026-10-12): CARS, PLATES and
-- SETTINGS in the frame the garage shares, in the layout the player picked.
-- Before, the car list was the car picker's panels (CarPicker, 2026-10-11)
-- and PLATES and SETTINGS this module's own panel on the UITheme tokens, a
-- different look the owner kept landing in ("tapping plates/settings jumps
-- to the old menu whose style is different"). This keeps what is not the
-- screen: the spawn request and its cooldown, the car you are in, the way
-- back in, and Roblox's touch controls.
--
-- The request is only a wish: the server checks the id, the cooldown and
-- whether a spawn is already building, and does the seating itself.
--
-- PHONE FIRST. Roblox's own touch controls (the thumbstick, the jump button)
-- are CoreGui and draw over any PlayerGui, so they took taps meant for the
-- menu: hidden while it is open (TouchControls, which also keeps them
-- hidden through a drive: closing the menu in a car must not hand the
-- thumbstick back mid-drive).
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared.ConfigLoader)
local VehicleRig = require(Shared.VehicleRig)
local Shop = require(Shared.Shop)
local LoadCover = require(script.Parent.LoadCover)
local Welcome = require(script.Parent.Welcome)
local TouchControls = require(script.Parent.TouchControls)
local CameraRig = require(script.Parent.CameraRig)
local Menu = require(script.Parent:WaitForChild("Menu"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))
-- CUSTOMIZE's way to the garage (GarageView needs nothing of the menu, so
-- no cycle; the panel's SHOP PLATES comes the other way, through SpawnMenu).
local Busy = require(script.Parent:WaitForChild("Busy"))
local GarageView = require(script.Parent:WaitForChild("Garage"):WaitForChild("GarageView"))

local SpawnMenu = {}

local ACTION = "HJ_SpawnMenu"

local remote: RemoteEvent? = nil
local currentCarId: string? = nil
local waitingUntil = 0
-- The garage view hides the way back in (SpawnMenu.setOpenButtonHidden).
local openButtonHidden = false

-- The way back into the menu is the top bar (TopBar, whose GARAGE took
-- the CARS button's place on a phone, 2026-10-11, and on a desktop too
-- since desktop-ui, 2026-10-14, when the CARS button went). It stays up
-- over the menu, which hangs under it (its lit button closes it,
-- 2026-10-13); only the garage view takes it down.
local function paintOpen()
	TopBar.setShown(not openButtonHidden)
end

local function busy(): boolean
	return os.clock() < waitingUntil
end

local function requestSpawn(id: string)
	if busy() or not remote then
		return
	end
	local cooldown = ConfigLoader.current().spawn.spawnCooldownSeconds
	waitingUntil = os.clock() + cooldown
	;(remote :: RemoteEvent):FireServer(id)
	Busy.untilSeated()
	SpawnMenu.close()
	task.delay(cooldown + 0.05, function()
		Menu.refresh()
	end)
end

local function sortedCars(): { { id: string, entry: VehicleRig.CarEntry } }
	local out = {}
	local mine = string.split(tostring(game:GetService("Players").LocalPlayer:GetAttribute("Cars") or ""), ",")
	for id, entry in ConfigLoader.catalog().cars do
		-- One set aside is on nobody's menu but its owner's.
		if Shop.isAside(id) and not Shop.ownsCar(mine, id) then
			continue
		end
		-- A hidden entry stays spawnable by id but is off the menu (the
		-- generated-body Kamri, since the store-body one replaced it).
		if not (entry :: any).hidden then
			table.insert(out, { id = id, entry = entry })
		end
	end
	table.sort(out, function(a, b)
		local oa, ob = a.entry.order or math.huge, b.entry.order or math.huge
		if oa ~= ob then
			return oa < ob
		end
		return a.entry.displayName < b.entry.displayName
	end)
	return out
end

function SpawnMenu.isOpen(): boolean
	return Menu.isOpen()
end

-- fn(true) as the menu takes the screen, fn(false) once it gives it back.
function SpawnMenu.watch(fn: (open: boolean) -> ())
	Menu.watch(fn)
end

export type OpenOptions = Menu.OpenOptions

-- Opens the menu on a page ("cars", "plates", "settings"), or switches to
-- it if the menu is open. The garage's SHOP PLATES opens PLATES with
-- `switch`: the frame stays, and EXIT hands the garage back at once.
function SpawnMenu.openTab(which: string, opts: OpenOptions?)
	-- A new player's welcome (the starter car, the first plate) has the
	-- screen until it is done.
	if Welcome.isOpen() then
		return
	end
	-- Roblox's own touch controls are CoreGui and draw over any PlayerGui;
	-- modal hides them so they cannot take taps meant for the menu.
	TouchControls.hide("menu")
	Menu.open(which, opts)
	paintOpen()
end

-- The top row's buttons: the page (or the group's, "store") opens, or
-- closes if it is the one up.
function SpawnMenu.toggleTab(which: string)
	if Menu.isOpen() and (Menu.page() == which or Menu.group(Menu.page()) == which) then
		SpawnMenu.close()
	else
		SpawnMenu.openTab(which)
	end
end

function SpawnMenu.open()
	SpawnMenu.openTab(Menu.page())
end

-- The store again, on the page of it a pack's showroom was opened from:
-- TODAY's banner leads there as well as PASSES (2026-12-23).
function SpawnMenu.backToStore()
	local page = Menu.page()
	SpawnMenu.openTab(if Menu.group(page) == "store" then page else "passes")
end

function SpawnMenu.close()
	if not Menu.isOpen() then
		return
	end
	Menu.close()
	TouchControls.show("menu")
	paintOpen()
end

-- Asks for a car exactly as SPAWN does (same cooldown). False if a spawn
-- is still cooling down.
function SpawnMenu.requestCar(id: string): boolean
	if busy() or not remote then
		return false
	end
	requestSpawn(id)
	return true
end

-- The catalog cars in menu order (the garage's MY CARS uses the same order).
function SpawnMenu.cars(): { { id: string, entry: VehicleRig.CarEntry } }
	return sortedCars()
end

-- Hides the way back in (the top bar) while the garage view fills the
-- screen; M still opens the menu.
function SpawnMenu.setOpenButtonHidden(hidden: boolean)
	openButtonHidden = hidden
	paintOpen()
end

function SpawnMenu.toggle()
	if SpawnMenu.isOpen() then
		SpawnMenu.close()
	else
		SpawnMenu.open()
	end
end

-- The car the player is in now, so CARS opens on it and reads RESPAWN. nil
-- when on foot is fine: the last car stays marked.
function SpawnMenu.setCurrent(carId: string?)
	if carId then
		currentCarId = carId
	end
	Menu.refresh()
end

-- The showroom's opener (client Dealer, which requires this module, so it
-- hands itself in): the menu's + card asks it first.
local dealerOpen: ((carId: string?) -> boolean)? = nil
function SpawnMenu.onDealer(open: (carId: string?) -> boolean)
	dealerOpen = open
end

-- A pack's showroom's opener (client PackShow), handed in the same way: the
-- store's PASSES asks it.
local packOpen: ((packId: string) -> boolean)? = nil
function SpawnMenu.onPack(open: (packId: string) -> boolean)
	packOpen = open
end

function SpawnMenu.start(remotes: Folder)
	remote = remotes:WaitForChild("SpawnCar") :: RemoteEvent
	Menu.start({
		cars = sortedCars,
		spawn = SpawnMenu.requestCar,
		current = function()
			return currentCarId
		end,
		busy = busy,
		close = SpawnMenu.close,
		customize = GarageView.visit,
		dealer = function(carId: string?): boolean
			local go = dealerOpen
			return go ~= nil and go(carId)
		end,
		pack = function(packId: string): boolean
			local go = packOpen
			return go ~= nil and go(packId)
		end,
	}, remotes)
	ContextActionService:BindAction(ACTION, function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			SpawnMenu.toggle()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.M)
	-- The top bar lights the button of the showing page's group (STORE for
	-- any of the store's pages).
	Menu.watchPage(function(id: string?)
		TopBar.setOpen(Menu.group(id))
	end)
	paintOpen()
	-- You start on foot: as the load cover goes (at once if the world is
	-- built already), a new player gets the welcome (Welcome: pick a
	-- starter car, roll a first plate) and spawns in the car picked;
	-- everyone else the menu, as before.
	LoadCover.whenLifted(function()
		-- On its own thread: the welcome waits for the profile and the player.
		task.spawn(Welcome.run, remotes, function(carId: string)
			currentCarId = carId
			-- The first drive: the camera arrives round the car's nose.
			CameraRig.arrive()
			requestSpawn(carId)
		end, function()
			SpawnMenu.openTab("cars")
		end)
	end)
end

return SpawnMenu
