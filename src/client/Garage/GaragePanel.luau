--!strict
-- The garage panel: the side panel of the customisation view (garage spec
-- docs/superpowers/specs/2026-09-28-garage-design.md §4 and §5). The owner's
-- rules, 2026-09-28: "Down one side, car fills the rest. Categories: my cars,
-- paint, wheels, plates, lights, sun strips, exhaust. Every change previews live
-- on the car. No confirm step until money is involved. Owned versus unowned
-- is unmistakable. Unowned previews with a price. Nothing is bought without
-- an explicit confirm. Thumb-reachable and readable at phone size."
--
-- GarageView owns the view (camera, turntable, the preview car, LEAVE by Esc
-- or gamepad B); this module is built on its onEnter and torn down on its
-- onLeave.
--
-- How it looks (2026-10-12, the owner: "now moving onto garage, implement
-- these 3 to let me chose from ... this time for both pc and phone"): in
-- the car picker's look (Looks/Parts), in the layout every screen follows
-- (Looks/Layouts, ui-flow: the menu's CARS, PLATES and SETTINGS draw
-- through the same layouts, so the garage and the menu are one frame):
--   SHOWCASE  (Looks/Showcase) the car big in the middle; the categories as
--             words down the left on a shade; the items as square blocks
--             down the right, lined up under the cash: SHOWCASE (on a
--             panel), GLASS (the panel see-through), FRAME (on a shade, the
--             blocks in an outlined tray). SHADES, EDGE, SHELF, CARD and
--             WIDE were tried and went (2026-10-12: "remove other modes").
--   DOCK      the categories as tabs in a dock along the bottom; a PC's
--             second layout until the owner kept SHOWCASE (2026-11-09:
--             "current defaults are all good, keep those and remove the
--             others"), and removed.
--   SHADE     (Looks/Shade) the garage-ui-overhaul's shade and rail of words,
--             the sub-tabs as words along the bottom. Parked (2026-10-12,
--             the owner on the phone: "i liked those 2 mobile layouts the
--             most so lets narrow it down to that for now"): out of the
--             lists, kept to come back to.
-- The cash is drawn here, where the HUD has it and as the HUD draws it
-- (Parts.hudCash), whatever the layout. The LAYOUT button in each cycles
-- the layouts for every screen; the choice is the LocalPlayer attribute
-- UiLayout and lasts the session. Each puts the car where its panels leave
-- room (GarageConfig.layoutOffset). The pieces slide in from their edges on
-- entering (Parts.intro); SHOP PLATES opens the menu's PLATES over the
-- panel in the same frame, and the panel hides under it (SpawnMenu.watch).
--
-- Behaviour:
--   * A tap applies the item to the turntable car at once
--     (CarCosmetics.apply on the draft look). An owned (or stock) item is also
--     equipped at once through CosmeticsAction ("equip" / "plate"); taps are
--     coalesced per slot, so a burst of taps sends the last one, never one
--     per tap (the server allows 4 actions a second).
--   * An unowned item only previews. There is at most one unbought preview:
--     choosing any other item drops it; switching category keeps it; leaving
--     the view or switching car drops it (the preview car is rebuilt with the
--     saved look).
--   * Each item's word (UI_SYSTEM.md "Shop items"): ON CAR for what is saved
--     on this car, ✓ OWNED, or the price; what shows on the car now is edged
--     green; rare items get the dusk diamond before the name.
--   * The action button: BUY with the preview's price opens a confirm sheet
--     (item, price, cash after, BUY / CANCEL); only the sheet's BUY charges
--     ("buy", then "equip"). On MY CARS it is DRIVE THIS; otherwise it reads
--     ON YOUR CAR and does nothing (an owned item goes on with a tap).
--   * MY CARS swaps the turntable car (GarageView.setCar); DRIVE THIS asks
--     for that car the way the spawn menu does and leaves the view.
--   * PLATES equips one of your plates on this car; SHOP PLATES opens the
--     menu's PLATES, which stays the one place plates are bought.
--   * WHEELS has the rims and the tyres, EXHAUST the tips and the flames
--     (garage-tyres-flames, 2026-10-05). A tyre is a drift mode: the list
--     has only the tyres for this car's drivetrain, and the note over it
--     says how the tyre showing drives. REV fires the flame showing, so a
--     flame is heard and seen before it is bought.
--   * Garage polish (2026-10-05, GarageConfig.views): a category with more
--     than one set of items has sub-tabs (PAINT: COLOUR, FINISH, TINT;
--     WHEELS: RIMS, TYRES; LIGHTS: HEADLIGHTS, TAIL LIGHTS; EXHAUST: TIPS,
--     FLAMES), one set each, remembered per category for the visit. Each
--     view has a camera shot (GarageView.focus): the camera goes to the
--     part; tapping the sub-tab again goes back in after a drag took it out.
--     Tapping tips or a flame plays a burst once the camera is there; a
--     headlight colour blinks the lamps. Sounds (GarageSounds) on a tab, a
--     preview, a fit, a purchase and an error; an item shrinks while pressed
--     and pops when it is fitted or bought; the cash counts down after a
--     purchase.
--   * H or gamepad Y fold the panel away (SHADE's pill too); the car
--     re-centres (GarageView.setPanelOpen) and a pill brings it back.
--
-- Taps on items are tracked here through UserInputService, not with
-- Activated, for the reason SpawnMenu's header gives: on a phone a GuiButton
-- inside a ScrollingFrame blocks the drag that scrolls it, and a touch that
-- moves a little never fires Activated. A press counts as a tap if it lifts
-- over the same item within TAP_SLOP_PX and the list did not scroll.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UITheme = require(Shared:WaitForChild("UITheme"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local Store = require(Shared:WaitForChild("Store"))
local StoreConfig = require(Shared:WaitForChild("StoreConfig"))
local Shop = require(Shared:WaitForChild("Shop"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local CarPlateMounts = require(Shared:WaitForChild("CarPlateMounts"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local PlateText = require(Shared:WaitForChild("PlateText"))
local PlateStyles = require(Shared:WaitForChild("PlateStyles"))
local Client = script.Parent.Parent
local UIKit = require(Client:WaitForChild("UIKit"))
local TouchControls = require(Client:WaitForChild("TouchControls"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local Reveal = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("RevealPlayer"))
local ModsLooks = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("ModsLooks"))
local ModPicture = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("ModPicture"))
local ItemPicture = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("ItemPicture"))
local SpawnMenu = require(Client:WaitForChild("SpawnMenu"))
local PackShow = require(Client:WaitForChild("PackShow"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local DealerMenu = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("DealerMenu"))
local CarArt = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local GarageView = require(script.Parent:WaitForChild("GarageView"))
local GarageSounds = require(script.Parent:WaitForChild("GarageSounds"))
local Rev = require(script.Parent:WaitForChild("Rev"))
local Looks = script.Parent:WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local ItemArt = require(Looks:WaitForChild("ItemArt"))
-- The overhaul's garage (2026-11-11): the screen, and the confirm and the
-- toast drawn over it, are the theme's.
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local GarageScreen = require(UI:WaitForChild("Screens"):WaitForChild("Garage"))
local Modal = require(UI:WaitForChild("Components"):WaitForChild("Modal"))
local Toast = require(UI:WaitForChild("Components"):WaitForChild("Toast"))

local GaragePanel = {}

type Category = CosmeticsConfig.Category
type Look = CarLook.Look
type Tab = "cars" | "paint" | "rims" | "plates" | "lights" | "exhaust" | "mods"
-- A cosmetic slot or the per-car plate.
type Slot = string

local player = Players.LocalPlayer

-- How far a finger may travel and still count as a tap rather than a
-- scroll (the spawn menu's value; an input threshold, not a drawn size).
local TAP_SLOP_PX = 14
-- How many times an equip or buy refused as "busy" (the server's rate limit) is
-- resent, one action's slot (1 / actionsPerSecond) apart, before the player
-- is told: 4 retries span the server's whole 1 s window.
local BUSY_RETRIES = 4
-- Draw order: the gui sits under the spawn menu (DisplayOrder 20) so SHOP
-- PLATES can open that menu over the panel, and under GarageView's fade (50).
local DISPLAY_ORDER = 15

-- The layout is the one every screen follows (Looks/Layouts, ui-flow).
local Layouts = require(Looks:WaitForChild("Layouts"))
local Keys = require(Looks:WaitForChild("Keys"))

-- The categories, with their Arabic for the titles (UI_SYSTEM.md "Arabic
-- with English": section titles are bilingual) and their icon (art/garage).
local TABS: { Types.TabDef } = {
	{ id = "cars", label = "MY CARS", arabic = "سياراتي", icon = Parts.ICON.cars },
	{ id = "paint", label = "PAINT", arabic = "صبغ", icon = Parts.ICON.paint },
	{ id = "rims", label = "WHEELS", arabic = "جنوط", icon = Parts.ICON.rims },
	{ id = "plates", label = "PLATES", arabic = "لوحات", icon = Parts.ICON.plates },
	{ id = "lights", label = "LIGHTS", arabic = "أنوار", icon = Parts.ICON.lights },
	-- SUN STRIPS (the "decal" slot) was a category here until 2026-12-17
	-- (GarageConfig.views has the owner's words); it comes back in an update.
	{ id = "exhaust", label = "EXHAUST", arabic = "اكزوز", icon = Parts.ICON.exhaust },
}

-- The body mods, on a car that has a kit (Shared.CarMods; 2026-12-26).
local MODS_TAB: Types.TabDef = { id = "mods", label = "MODS", arabic = "تعديل", icon = Parts.ICON.mods }
local function tabsFor(id: string): { Types.TabDef }
	local out = table.clone(TABS)
	if CarMods.kitOf(id) then
		table.insert(out, MODS_TAB)
	end
	return out
end

-- The sets shown as a palette, a grid of swatches: the ones that are
-- colours. Everything else is a list, a row per item (garage-ui-overhaul).
local PALETTES: { [string]: boolean } = { paint = true, tint = true, rims = true, head = true, tail = true }
-- List rows whose swatch is a banner.
local WIDE: { [string]: boolean } = { decal = true }

-- The confirm sheet's title: BUY THIS <word>.
local SHEET_WORDS: { [string]: string } = {
	paint = "PAINT",
	finish = "FINISH",
	rims = "RIM",
	head = "HEADLIGHT",
	tail = "TAIL LIGHT",
	decal = "SUN STRIP",
	exhaust = "EXHAUST",
	tint = "TINT",
	tyre = "TYRE",
	flame = "FLAME",
}

-- CosmeticsAction statuses, as the player reads them.
local MESSAGES: { [string]: string } = {
	cash = "Not enough cash. Nothing was charged",
	unavailable = "The garage shop is unavailable right now. Nothing was charged",
	busy = "One moment, then try again",
	unknown = "That item isn't available",
	notowned = "You don't own that yet",
	notinstock = "That drop has left the store. Nothing was charged",
	notforsale = "That isn't sold here. Nothing was charged",
}

type Tap = {
	gui: GuiObject,
	scroll: ScrollingFrame?,
	onTap: () -> (),
	onDown: ((down: boolean) -> ())?,
}

type Press = {
	tap: Tap,
	input: InputObject,
	origin: Vector2,
	canvas: Vector2,
	cancelled: boolean,
}

type Sheet = { ui: Modal.Sheet, update: () -> () }

local remote: RemoteFunction? = nil
local gui: ScreenGui? = nil
local view: Types.View? = nil
local viewRoot: GuiObject? = nil
-- The cash, where the driving HUD has it whatever the layout (Parts.hudCash).
local cashGui: ScreenGui? = nil
local cashPill: Parts.Cash? = nil
local restore: TextButton? = nil
local toastFn: Parts.Toast? = nil
local touch = false
local inside = false
local collapsed = false
local tab: Tab = "paint"
local carId = ""
local previewModel: Model? = nil
-- The one unbought item showing on the car.
local previewing: { slot: Slot, id: string }? = nil
-- Owned choices sent (or being sent) to the server, shown until the saved
-- look agrees. "" in the plate slot is the account's plate.
local want: { [Slot]: string } = {}
local sending: { [Slot]: boolean } = {}
-- Values the server said "done" to, waiting for the saved look to show them.
local confirmed: { [Slot]: string } = {}
-- Bumped on every enter, leave and car switch: replies from an earlier one
-- are ignored.
local epoch = 0
-- The owned plates changed while the PLATES list could not be rebuilt.
local platesDirty = false
-- The same for MY CARS: a car bought or rented, or a rental run out.
local carsDirty = false
local taps: { Tap } = {}
local press: Press? = nil
local sheet: Sheet? = nil
local lastApplied: string? = nil
-- Each category's sub-tab (GarageConfig.views), for this visit.
local subTab: { [string]: string } = {}
-- The cash as shown, and where it is heading: it counts down after a
-- purchase (GarageConfig.feel.cashCountSeconds).
local cashShown: number? = nil
local cashTarget: number? = nil
local cashToken = 0

------------------------------------------------------------------------
-- What the player owns and has saved (Player attributes from Economy).
------------------------------------------------------------------------

local function money(n: number): string
	return Parts.money(n)
end

local function cashNow(): number
	return tonumber(player:GetAttribute("Cash")) or 0
end

local function ownedIds(): { [string]: boolean }
	local out: { [string]: boolean } = {}
	local raw = player:GetAttribute("Cosmetics")
	if type(raw) == "string" then
		for id in string.gmatch(raw, "[^,]+") do
			out[id] = true
		end
	end
	return out
end

local function owns(id: string): boolean
	return CosmeticsConfig.isStock(id) or ownedIds()[id] == true
end

-- The cars MY CARS lists: yours, and one rented while its time lasts, as the
-- menu's MY CARS has them (Menu/Cars). It listed every car in the game until
-- 2026-12-25 (the owner: "in custom garage, mycars should only show the cars
-- i own").
local function ownsCar(id: string): boolean
	return Shop.ownsCar(string.split(tostring(player:GetAttribute("Cars") or ""), ","), id)
end

local function ownedPlates(): { string }
	local out: { string } = {}
	local raw = player:GetAttribute("Plates")
	if type(raw) == "string" then
		for k in string.gmatch(raw, "[^,]+") do
			table.insert(out, k)
		end
	end
	return out
end

-- The profile's looks. Empty encodes as "[]" (an empty Lua table is a JSON
-- array), so both "[]" and "{}" mean none.
local function looks(): { [string]: any }
	local raw = player:GetAttribute("Looks")
	if type(raw) ~= "string" or raw == "" then
		return {}
	end
	local ok, decoded = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	return if ok and type(decoded) == "table" then decoded else {}
end

-- This car's saved look; its plate only if the player still owns it.
local function savedLook(): Look
	local look = CarLook.clean(looks()[carId], owns)
	if look.plate and not table.find(ownedPlates(), look.plate) then
		look.plate = nil
	end
	return look
end

-- The drivetrain of a car ("RWD", "FWD", "AWD"): its tyres are the ones
-- that fit it (CosmeticsConfig.fits).
local function layoutOf(id: string): string
	return ConfigLoader.driftStyles().layoutOf(ConfigLoader.forCar(id))
end

local function carLayout(): string
	return layoutOf(carId)
end

-- The effective id in a slot: the item's id, or for the plate the key
-- ("" for the account's plate).
local function slotValue(look: Look, slot: Slot): string
	if slot == "plate" then
		return look.plate or ""
	elseif slot == CarLook.MODS then
		return look.mods or ""
	elseif table.find(CarLook.EXTRAS, slot) then
		return (look :: any)[slot] or ""
	end
	local item = CarLook.item(look, slot :: Category)
	-- A tyre that no longer fits the car (the catalog changed its
	-- drivetrain) drives as Classic (DriftStyle), so it shows as Classic.
	if item.layout ~= nil and item.layout ~= carLayout() then
		return CosmeticsConfig.stockId(slot :: Category)
	end
	return item.id
end

local function setSlot(look: Look, slot: Slot, value: string)
	if slot == "plate" then
		look.plate = if value == "" then nil else value
	elseif slot == CarLook.MODS or table.find(CarLook.EXTRAS, slot) then
		(look :: any)[slot] = if value == "" then nil else value
	else
		(look :: any)[slot] = value
	end
end

-- What the turntable car shows: the saved look, then choices on their way to
-- the server, then the unbought preview.
local function draftLook(saved: Look?): Look
	local look = table.clone(saved or savedLook())
	for slot, value in want do
		setSlot(look, slot, value)
	end
	local p = previewing
	if p then
		setSlot(look, p.slot, p.id)
	end
	return look
end

-- The plate a car carries for a per-car choice (PlateService.plateFor).
local function plateKeyFor(choice: string?): string?
	if choice and choice ~= "" then
		return choice
	end
	local equipped = player:GetAttribute("PlateEquipped")
	if type(equipped) == "string" and equipped ~= "" then
		return equipped
	end
	local default = player:GetAttribute("PlateDefault")
	return if type(default) == "string" then default else nil
end

-- A plate as a player reads it: "KSA ABJ 7" (PlatesPanel's wording).
local function shownPlate(key: string): string
	local typed = PlateText.typed(key)
	if not typed then
		return key
	end
	local code = PlateText.styleOf(key)
	for _, st in PlateText.STYLES do
		if st.code == code then
			return `{st.name} {typed}`
		end
	end
	return typed
end

local function plateFormat(): PlateStyles.Format
	local mounts = CarPlateMounts.cars[carId]
	local rear = if mounts then mounts.rear else nil
	return if rear and rear.format == "long" then "long" else "short"
end

-- The car this player has spawned, if any.
local function drivingId(): string?
	local folder = Workspace:FindFirstChild("Cars")
	if not folder then
		return nil
	end
	for _, m in folder:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("OwnerUserId") == player.UserId then
			local id = m:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
			return if type(id) == "string" then id else nil
		end
	end
	return nil
end

local function paintable(): boolean
	return CarCosmetics.paintable(carId)
end

-- Whether this car shows a slot's items at all: paint and finish need a
-- painted piece, the strip, tips and tint a spot (CarCosmetics.hasSpot).
-- Items the car can't show are greyed out and can't be chosen (final review
-- fix 5).
local function showsSlot(slot: string, canPaint: boolean, hasStrip: boolean, hasTips: boolean, hasWindows: boolean): boolean
	if slot == "paint" or slot == "finish" then
		return canPaint
	elseif slot == "decal" then
		return hasStrip
	elseif slot == "exhaust" or slot == "flame" then
		-- The flames come out of the tips' outlets (CarCosmetics.outlets).
		return hasTips
	elseif slot == "tint" then
		return hasWindows
	end
	return true
end

local function shows(slot: string): boolean
	return showsSlot(slot, paintable(), CarCosmetics.hasSpot(carId, "windscreen"), CarCosmetics.hasSpot(carId, "exhaust"), CarCosmetics.hasSpot(carId, "windows"))
end

local function carName(id: string): string
	return ConfigLoader.entry(id).displayName
end

------------------------------------------------------------------------
-- Talking to the server.
------------------------------------------------------------------------

local function invoke(...: any): string
	local r = remote
	if not r then
		return "unavailable"
	end
	local args = table.pack(...)
	local ok, reply = pcall(function()
		return r:InvokeServer(table.unpack(args, 1, args.n))
	end)
	if ok and type(reply) == "table" and type(reply.status) == "string" then
		return reply.status
	end
	return "unavailable"
end

------------------------------------------------------------------------
-- Swatches: what an item looks like, drawn in its box's swatch.
------------------------------------------------------------------------

-- The paint the turntable car shows now: a finish is drawn on it.
local function shownPaint(): Color3
	local item = CarLook.item(draftLook(), "paint")
	return item.color or ConfigLoader.entry(carId).body.paint
end

local function drawItemTile(tile: Frame, item: CosmeticsConfig.Item)
	-- Looks/ItemArt: the store's shelf draws its items the same way.
	ItemArt.draw(tile, item, { factory = ConfigLoader.entry(carId).body.paint, paint = shownPaint(), touch = touch })
end

------------------------------------------------------------------------
-- The category showing: its sub-tabs, its set, its items.
------------------------------------------------------------------------

-- The category's views (GarageConfig.views): its sub-tabs, or one.
local function views(): { GarageConfig.View }
	return GarageConfig.views[tab] or { { id = tab, label = "", shot = GarageConfig.FULL } }
end

-- The sub-tab showing: the one chosen this visit, else the first.
local function currentView(): GarageConfig.View
	local list = views()
	local chosen = subTab[tab]
	for _, v in list do
		if v.id == chosen then
			return v
		end
	end
	return list[1]
end

-- The cosmetic slot whose items show, or nil (MY CARS, PLATES).
local function category(): Category?
	local v = currentView().id
	local c: string? = nil
	if tab == "paint" then
		c = if v == "tint" then "tint" elseif v == "finish" then "finish" else "paint"
	elseif tab == "rims" then
		c = "rims"
	elseif tab == "lights" then
		-- UNDERGLOW has no items yet (GarageConfig.soon).
		c = if v == "head" then "head" else nil
	elseif tab == "exhaust" then
		c = if v == "flames" then "flame" else "exhaust"
	end
	return (c :: any) :: Category?
end

-- What an item costs: the same for everyone (the VIP's discount is off
-- cars alone since 2026-12-22).
local function priceOf(item: CosmeticsConfig.Item): number
	return item.price
end

-- The store's TRY ON (Menu/Today): the item to show on the car as the
-- garage opens, left on the player as "<item id>|<os.clock()>" (the menu
-- cannot call this module: it requires the menu). One left by a visit that
-- never arrived is ignored after TRY_SECONDS. The way back from the VIP
-- pack's showroom leaves one too (openPack).
local TRY_ATTRIBUTE = "GarageTryOn"
local TRY_SECONDS = 20

-- Not sold here, now: the daily case's, the VIP pass's, a Robux look
-- (the store sells it) or a drop on a day the store's shelf does not have
-- it (Store; a drop on today's shelf is bought here like any item).
local NOT_FOR_SALE: { [string]: string } = {
	CASE = "FROM THE DAILY CASE",
	VIP = "IN THE VIP PACK",
	STORE = "IN THE STORE",
	DROP = "IN THE STORE'S DROPS",
}
local function notForSale(item: CosmeticsConfig.Item?): string?
	if not item then
		return nil
	end
	local source = Store.source(item)
	if source == "vip" then
		return "VIP"
	end
	-- StoreConfig.sellAll: everything but the VIP pack's own is sold here
	-- for now.
	if StoreConfig.sellAll then
		return nil
	end
	if source == "case" then
		return "CASE"
	elseif source == "robux" then
		return "STORE"
	elseif source == "drop" and not Store.inStock(item.id, workspace:GetServerTimeNow()) then
		return "DROP"
	end
	return nil
end

local function entryOf(item: CosmeticsConfig.Item): Types.Entry
	local cat = item.category
	return {
		key = item.id,
		slot = cat,
		name = item.name,
		price = priceOf(item),
		rare = item.rare == true,
		shape = if PALETTES[cat] then "swatch" elseif WIDE[cat] then "wide" else "row",
		only = if item.vipOnly then string.upper(ShopConfig.passes.vip.name) else nil,
		fades = true,
		draw = function(tile: Frame)
			drawItemTile(tile, item)
		end,
		-- A finish is laid on the paint the car shows; a thing with no colour
		-- of its own (the factory's paint) takes the car's.
		picture = ItemPicture.of(item, if cat == "finish" then shownPaint() else ConfigLoader.entry(carId).body.paint),
	}
end

-- A plate's region chip ("KSA", "DUBAI", "ABU DHABI", "KUWAIT") and short
-- readable code ("VXJ 9912"), separated so the card shows region as a badge.
local function plateParts(key: string?): (string?, string?)
	if not key or key == "" then
		return nil, nil
	end
	local typed = PlateText.typed(key)
	local code = PlateText.styleOf(key)
	local region: string? = nil
	for _, st in PlateText.STYLES do
		if st.code == code then
			region = st.name
			break
		end
	end
	return region, typed or key
end

-- The MODS page's cards by key, as last listed.
local modCards: { [string]: CarMods.Card } = {}

local function entries(): { Types.Entry }
	local out: { Types.Entry } = {}
	if tab == "mods" then
		-- (BUILDS and STANCE; the menu and the other families have no cards:
		-- modsNow.)
		table.clear(modCards)
		local forCar = carId
		for _, card in CarMods.cards(carId, currentView().id) do
			modCards[card.key] = card
			table.insert(out, {
				key = card.key,
				slot = CarLook.MODS,
				name = card.name,
				price = 0,
				rare = false,
				shape = "row",
				fades = false,
				draw = function(tile: Frame)
					ModPicture.draw(tile, forCar, card, function()
						return previewModel, draftLook()
					end)
				end,
			})
		end
	elseif tab == "cars" then
		-- The rarest first (the owner, 2026-12-25: "put in decending order by
		-- default of rarity").
		for _, car in Shop.rankCars(SpawnMenu.cars(), "high") do
			local yours = ownsCar(car.id)
			if not yours and not Borrowed.rentLeft(car.id) then
				continue
			end
			local entry = car.entry
			local photo = CarArt.cars[car.id]
			table.insert(out, {
				key = car.id,
				slot = nil,
				name = entry.displayName,
				price = 0,
				rare = false,
				shape = "car",
				fades = false,
				-- No drive chip (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
				chip = if yours then nil else Loc.t("state.rented", nil, "RENTED"),
				class = if Shop.packOf(car.id) then "pack" else Shop.carClass(car.id),
				body = DealerMenu.body(car.id, entry.rig.massKg),
				paintedCar = Make.painted[car.id],
				draw = function(tile: Frame)
					if photo then
						-- The car picker's photo on a dark stage (used in "classic" cards).
						tile.BackgroundColor3 = Color3.fromHex("#2C2E33")
						local img = Instance.new("ImageLabel")
						img.Name = "Photo"
						img.BackgroundTransparency = 1
						img.Image = photo
						img.ScaleType = Enum.ScaleType.Fit
						img.Size = UDim2.fromScale(1, 1)
						img.Parent = tile
					else
						tile.BackgroundColor3 = entry.body.paint
					end
				end,
			})
		end
	elseif tab == "plates" then
		local format: PlateStyles.Format = plateFormat()
		local defaultKey = plateKeyFor("")
		local defRegion, defCode = plateParts(defaultKey)
		local options: { { key: string, name: string, chip: string? } } = {
			{ key = "", name = if defCode then defCode else "My plate", chip = defRegion },
		}
		for _, k in ownedPlates() do
			local region, code = plateParts(k)
			table.insert(options, { key = k, name = code or shownPlate(k), chip = region })
		end
		for _, o in options do
			table.insert(out, {
				key = o.key,
				slot = "plate",
				name = o.name,
				price = 0,
				rare = false,
				shape = "wide",
				fades = false,
				chip = o.chip,
				draw = function(tile: Frame)
					-- The plate art is the swatch, edges and all.
					tile.BackgroundTransparency = 1
					local edge = tile:FindFirstChildOfClass("UIStroke")
					if edge then
						edge:Destroy()
					end
					PlateStyles.draw(tile, plateKeyFor(o.key), format)
				end,
			})
		end
	else
		local cat = category()
		if cat then
			local layout = carLayout()
			for _, item in CosmeticsConfig.inCategory(cat :: Category) do
				-- Tyres: only the ones for this car's drivetrain. A Robux
				-- look is listed even before its product exists (it was
				-- hidden outside Studio until 2026-12-18, when the owner
				-- missed Violet lamps and Rose Gold rims: "u were supposed
				-- to add a violet", "a rose gold for rim colors under
				-- legendary"); it reads IN THE STORE like any Robux look.
				if CosmeticsConfig.fits(item, layout) then
					table.insert(out, entryOf(item))
				end
			end
			-- By rarity, plainest first, the factory's own before them all
			-- (the owner, 2026-12-18: "sort the displayed items by rarity
			-- also"); within a tier the cheapest first (2026-12-23; it was the
			-- catalog's order, so prices ran 15, 50, 10, 30), then the
			-- catalog's order. What only a pack has stands over them all.
			local at: { [string]: number } = {}
			for i, e in out do
				local rank = if CosmeticsConfig.isStock(e.key) then 0
					elseif e.only then #CaseConfig.tiers + 1
					else (table.find(CaseConfig.tiers, Reveal.tierOf(e.key)) or 1)
				at[e.key] = rank * 1e9 + (if rank == 0 then 0 else e.price * 1000) + i
			end
			table.sort(out, function(a, b)
				return at[a.key] < at[b.key]
			end)
		end
	end
	return out
end

-- What a category has on the turntable car now, drawn small beside its word
-- (Types.Ctx.fitted): the first of its sets, the plate, the car itself. The
-- draft, so a paint being tried shows.
local FIRST_SET: { [string]: Category } = { paint = "paint", rims = "rims", lights = "head", exhaust = "exhaust" }
local function fittedOf(id: string): Types.Entry?
	if id == "cars" then
		local photo = CarArt.cars[carId]
		if not photo then
			return nil
		end
		return {
			key = carId,
			slot = nil,
			name = "",
			price = 0,
			rare = false,
			shape = "car",
			fades = false,
			draw = function(tile: Frame)
				tile.BackgroundTransparency = 1
				local edge = tile:FindFirstChildOfClass("UIStroke")
				if edge then
					edge:Destroy()
				end
				local img = Instance.new("ImageLabel")
				img.Name = "Photo"
				img.BackgroundTransparency = 1
				img.Image = photo
				img.ScaleType = Enum.ScaleType.Fit
				img.Size = UDim2.fromScale(1, 1)
				img.Parent = tile
			end,
		}
	elseif id == "plates" then
		local choice = draftLook().plate or ""
		local key = plateKeyFor(choice)
		local format: PlateStyles.Format = plateFormat()
		return {
			key = `plate:{key or ""}:{format}`,
			slot = "plate",
			name = "",
			price = 0,
			rare = false,
			shape = "wide",
			fades = false,
			draw = function(tile: Frame)
				tile.BackgroundTransparency = 1
				local edge = tile:FindFirstChildOfClass("UIStroke")
				if edge then
					edge:Destroy()
				end
				PlateStyles.draw(tile, key, format)
			end,
		}
	end
	local set = FIRST_SET[id]
	if not set then
		return nil
	end
	local item = CosmeticsConfig.find(slotValue(draftLook(), set))
	return if item then entryOf(item) else nil
end

-- The line under the sub-tabs: why a set can't be fitted, or how the tyres
-- drive.
local function noteText(): string?
	local v = currentView().id
	if tab == "paint" then
		if v == "tint" then
			return if shows("tint") then nil else "This car's windows can't be tinted yet"
		end
		return if paintable() then nil else "This car's paint can't be changed yet"
	-- TYRES had a line here saying how the showing tyre drives (its drift
	-- mode's blurb). The arcade drive (2026-11-06) reads none of a drift
	-- mode's settings, so the tyres change nothing and the line described
	-- controls that are gone; it went (the owner, 2026-11-09: leave the
	-- tab "as placeholder options for now", maybe tyre colours later).
	elseif tab == "exhaust" then
		return if shows("exhaust") then nil else "This car has no spot for exhaust tips yet"
	elseif tab == "plates" then
		return if #ownedPlates() == 0 then "Plates you buy show here" else nil
	end
	return nil
end

------------------------------------------------------------------------
-- Items' states.
------------------------------------------------------------------------

-- What every item's state is read from, worked out once per repaint (the
-- looks decode JSON and the owned set splits a string).
type Context = {
	saved: Look,
	draft: Look,
	driving: string?,
	paintable: boolean,
	hasStrip: boolean,
	hasTips: boolean,
	hasWindows: boolean,
	owned: { [string]: boolean },
}

local function context(): Context
	local saved = savedLook()
	return {
		saved = saved,
		draft = draftLook(saved),
		driving = drivingId(),
		paintable = paintable(),
		hasStrip = CarCosmetics.hasSpot(carId, "windscreen"),
		hasTips = CarCosmetics.hasSpot(carId, "exhaust"),
		hasWindows = CarCosmetics.hasSpot(carId, "windows"),
		owned = ownedIds(),
	}
end
local paintCtx: Context? = nil

-- What leads to the VIP pack's showroom.
local function packWord(): string
	return Loc.t("action.vipPack", nil, "VIP PACK")
end

local function stateOf(e: Types.Entry): Types.EntryState
	local ctx = paintCtx or context()
	paintCtx = ctx
	local slot = e.slot
	if slot == nil then
		-- A car: its word is that it is the one you have out, else none (it
		-- was its drivetrain; (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere")).
		local driving = ctx.driving == e.key
		return {
			chosen = e.key == carId,
			disabled = false,
			word = if driving then "✓ DRIVING" else "",
			kind = if driving then "owned" else "note",
		}
	end
	if slot == CarLook.MODS then
		-- A body mod: free for now, on or off at a tap (tapMod).
		local card = modCards[e.key]
		local on = card ~= nil and CarMods.isOn(carId, ctx.draft, card)
		return {
			chosen = on,
			disabled = false,
			word = if on then "ON CAR" else Loc.t("state.free", nil, "FREE"),
			kind = if on then "oncar" else "robux",
		}
	end
	local disabled = not showsSlot(slot, ctx.paintable, ctx.hasStrip, ctx.hasTips, ctx.hasWindows)
	local onCar = slotValue(ctx.saved, slot) == e.key
	local owned = slot == "plate" or CosmeticsConfig.isStock(e.key) or ctx.owned[e.key] == true
	local word, kind: Types.WordKind
	local pack: string? = nil
	if disabled then
		word, kind = "", "none"
	elseif onCar then
		word, kind = "ON CAR", "oncar"
	elseif owned then
		word, kind = "✓ OWNED", "owned"
	elseif notForSale(CosmeticsConfig.find(e.key)) then
		word, kind = notForSale(CosmeticsConfig.find(e.key)) :: string, "note"
		pack = if e.only then packWord() else nil
	else
		word, kind = money(e.price), "price"
	end
	return {
		chosen = slotValue(ctx.draft, slot) == e.key,
		disabled = disabled,
		word = word,
		kind = kind,
		pack = pack,
	}
end

-- The action's word over an owned item that is tried on and not fitted.
local function equipWord(): string
	return Loc.t("action.equip", nil, "EQUIP")
end

-- What is tried on, if this page is its page. (The foot named whatever was
-- tried on last, wherever you went: PLATES said ROSE GOLD, BUY 20,000. Off
-- its page the thing stays on the car, and its page still offers it.)
local function triedHere(): { slot: string, id: string }?
	local p = previewing
	if not p then
		return nil
	end
	local slot: string? = if tab == "plates" then "plate" else category() :: string?
	return if p.slot == slot then p else nil
end

-- What the action button does and the line that names it.
local function foot(): Types.Foot
	if tab == "cars" then
		return { name = carName(carId), rare = false, action = "drive", price = 0, entry = nil }
	end
	local p = triedHere()
	if p and p.slot == "plate" then
		-- A plate of yours tried on: EQUIP puts it on this car.
		return { name = if p.id == "" then "My plate" else shownPlate(p.id), rare = false, action = "drive", price = 0, entry = nil, label = equipWord() }
	end
	if p then
		local item = CosmeticsConfig.find(p.id)
		if item and owns(p.id) then
			-- Yours, tried on: EQUIP fits it (the green action, as DRIVE
			-- THIS is: every layout draws that one live with its label).
			return { name = item.name, rare = item.rare == true, action = "drive", price = 0, entry = entryOf(item), label = equipWord() }
		end
		if item then
			local only = notForSale(item)
			if only == "VIP" then
				-- To the pack's showroom (doAction).
				return { name = item.name, rare = true, action = "drive", price = 0, entry = entryOf(item), label = packWord(), pack = true }
			elseif only then
				-- Tried on, not bought: the action says where it comes from.
				return {
					name = item.name,
					rare = item.rare == true,
					action = "wait",
					price = 0,
					entry = entryOf(item),
					label = NOT_FOR_SALE[only],
				}
			end
			return { name = item.name, rare = item.rare == true, action = "buy", price = priceOf(item), entry = entryOf(item) }
		end
	end
	local draft = draftLook()
	if tab == "mods" then
		-- A family's parts changed, and RESET for them; else the build.
		local family = CarMods.family(carId, currentView().id)
		if family and family.cards ~= "builds" then
			local n = CarMods.count(carId, draft, family)
			local name = if n == 0 then "Stock" elseif n == 1 then "1 mod on" else `{n} mods on`
			return { name = name, rare = false, action = if n > 0 then "clear" else "none", price = 0, entry = nil, label = Loc.t("action.reset", nil, "RESET") }
		end
		local build = CarMods.buildOn(carId, draft)
		local n = CarMods.count(carId, draft)
		return { name = if build then build.name elseif n == 1 then "1 mod on" else `{n} mods on`, rare = false, action = "none", price = 0, entry = nil }
	end
	if tab == "plates" then
		local key = slotValue(draft, "plate")
		return { name = if key == "" then "My plate" else shownPlate(key), rare = false, action = "oncar", price = 0, entry = nil }
	end
	local cat = category()
	if cat then
		local item = CosmeticsConfig.find(slotValue(draft, cat))
		if item then
			return { name = item.name, rare = item.rare == true, action = "oncar", price = 0, entry = entryOf(item) }
		end
	end
	return { name = "", rare = false, action = "none", price = 0, entry = nil }
end

------------------------------------------------------------------------
-- The car on the turntable, and repainting.
------------------------------------------------------------------------

local function toast(text: string, kind: "done" | "error" | "info")
	if kind == "error" then
		GarageSounds.play("error")
	end
	local t = toastFn
	if t then
		t(text, kind)
	end
end

-- A PC's peek: the item the pointer rests on, shown on the turntable car
-- over the draft without being picked (GarageConfig.peekSeconds).
local peek: { slot: string, id: string }? = nil
local peekToken = 0

local function applyPreview()
	local m = previewModel
	if not m or not m.Parent then
		return
	end
	local look = draftLook()
	local pk = peek
	if pk then
		setSlot(look, pk.slot :: Slot, pk.id)
	end
	local sig = `{carId}|{CarLook.encode(look)}|{look.plate or ""}|{plateKeyFor(look.plate) or ""}`
	if sig == lastApplied then
		return
	end
	lastApplied = sig
	local ok, err = pcall(function()
		CarCosmetics.apply(m, look, carId)
	end)
	if not ok then
		warn(`[GaragePanel] apply on {carId}: {err}`)
	end
	m:SetAttribute("Plate", plateKeyFor(look.plate))
end

-- A new session of choices (enter, leave, car switch): what was wanted or
-- sent for the last one is dropped, and its replies are ignored.
-- The pointer came to rest on `e`, or left the items (nil).
local function setPeek(e: Types.Entry?)
	peekToken += 1
	local mine = peekToken
	local slot = if e then e.slot else nil
	if not e or slot == nil or sheet ~= nil or not shows(slot) then
		if peek then
			peek = nil
			applyPreview()
		end
		return
	end
	task.delay(GarageConfig.peekSeconds, function()
		if mine ~= peekToken or not inside or sheet ~= nil then
			return
		end
		local id = e.key
		if slot == CarLook.MODS then
			-- (One that is on already: nothing to show.)
			local card = modCards[e.key]
			local draft = draftLook()
			if not card or CarMods.isOn(carId, draft, card) then
				return
			end
			id = CarMods.tapped(carId, draft, card) or ""
		end
		peek = { slot = slot, id = id }
		applyPreview()
	end)
end

local function newEpoch()
	peekToken += 1
	peek = nil
	epoch += 1
	table.clear(want)
	table.clear(sending)
	table.clear(confirmed)
end

-- The cash readout: straight to a rise, counting down to a fall (a
-- purchase) over GarageConfig.feel.cashCountSeconds.
local function showCash()
	local v = view
	if not v then
		return
	end
	local target = cashNow()
	if cashTarget == target then
		return
	end
	local from = cashShown
	cashTarget = target
	cashToken += 1
	local mine = cashToken
	-- A screen with its own chip counts for itself (CurrencyChip).
	local own = v.setCash
	if own then
		cashShown = target
		own(target, from == nil)
		return
	end
	local pill = cashPill
	if not pill then
		return
	end
	if from == nil or target >= from then
		cashShown = target
		pill.set(money(target))
		return
	end
	local info = UITheme.motion.panel
	local seconds = GarageConfig.feel.cashCountSeconds
	local t0 = os.clock()
	task.spawn(function()
		while cashToken == mine and view == v do
			local a = math.clamp((os.clock() - t0) / seconds, 0, 1)
			local shown = from + (target - from) * TweenService:GetValue(a, info.EasingStyle, info.EasingDirection)
			cashShown = shown
			pill.set(money(shown))
			if a >= 1 then
				break
			end
			task.wait()
		end
	end)
end

local fillTab: () -> ()
local buildView: (snap: boolean, still: boolean?) -> ()
-- Where the layout stands the car (MODS' looks move it and put it back).
local homeOffset, homeLift, homeFraming = GarageConfig.screenOffset, 0, 1

local function refresh()
	local v = view
	if not v or not inside then
		return
	end
	if platesDirty and not sheet then
		platesDirty = false
		if tab == "plates" then
			fillTab()
		end
	end
	if carsDirty and not sheet then
		carsDirty = false
		if tab == "cars" then
			fillTab()
		end
	end
	-- Choices the saved look now agrees with are settled.
	local saved = savedLook()
	for slot, value in want do
		if not sending[slot] and slotValue(saved, slot) == value then
			want[slot] = nil
			confirmed[slot] = nil
		end
	end
	applyPreview()
	paintCtx = nil
	v.refresh()
	paintCtx = nil
	showCash()
	local s = sheet
	if s then
		s.update()
	end
end

-- Fitted or bought: the item pops and settles.
local function popCard(key: string)
	local v = view
	if v then
		v.pop(key)
	end
end

------------------------------------------------------------------------
-- Choosing things.
------------------------------------------------------------------------

-- Sends the latest wanted value for a slot, then again if a newer tap came
-- while it was on its way: never more than one action in flight per slot.
local function sendEquip(slot: Slot)
	if sending[slot] then
		return
	end
	sending[slot] = true
	local myEpoch = epoch
	task.spawn(function()
		local forCar = carId
		local busyTries = 0
		while inside and epoch == myEpoch do
			local value = want[slot]
			if value == nil or confirmed[slot] == value then
				break
			end
			-- Whatever was confirmed before is superseded by this send: left
			-- set, it could later block a tap back to that value (review fix
			-- round 2).
			confirmed[slot] = nil
			local status
			if slot == "plate" then
				status = invoke("plate", forCar, if value == "" then nil else value)
			else
				status = invoke("equip", forCar, slot, if value == "" then nil else value)
			end
			-- A reply for another car or an earlier visit changes nothing here:
			-- that session's state is gone, and its own loop runs for it.
			if epoch ~= myEpoch then
				return
			end
			if want[slot] ~= value then
				busyTries = 0
				continue -- a newer tap; send that
			end
			if status == "busy" and busyTries < BUSY_RETRIES then
				-- The server's rate limit: wait one action's slot and resend
				-- the latest choice before saying anything.
				busyTries += 1
				task.wait(1 / CosmeticsConfig.actionsPerSecond)
				continue
			end
			if status ~= "done" then
				want[slot] = nil
				confirmed[slot] = nil
				toast(MESSAGES[status] or MESSAGES.unavailable, if status == "busy" then "info" else "error")
			elseif slotValue(savedLook(), slot) == value then
				want[slot] = nil
				confirmed[slot] = nil
			else
				confirmed[slot] = value -- shown until the saved look arrives
			end
			break
		end
		if epoch ~= myEpoch then
			return
		end
		sending[slot] = false
		refresh()
		-- A tap that came while the last reply was on its way.
		local latest = want[slot]
		if inside and latest ~= nil and confirmed[slot] ~= latest then
			sendEquip(slot)
		end
	end)
end

-- REV on the car on the turntable now, heard with the exhaust showing on
-- it (the draft, a peek included).
local function attachRev()
	local m = previewModel
	if m and m.Parent then
		Rev.attach(m, carId, function(): Look
			local look = draftLook()
			local pk = peek
			if pk then
				setSlot(look, pk.slot :: Slot, pk.id)
			end
			return look
		end)
	else
		Rev.detach()
	end
end

-- The camera to the view's part (GarageView.focus); arrived runs once it
-- is there.
local function focusView(arrived: (() -> ())?)
	GarageView.focus(currentView().shot, arrived)
end

-- What a tap shows besides the look: tips or a flame rev the car briefly once
-- the camera is on the exhaust, and it pops flames as the revs fall (Rev.blip;
-- no impact-wrench drill sound on tips/flames per owner 2026-12-07); a
-- headlight colour blinks the lamps.
local function autoPreview(slot: Category)
	if slot == "exhaust" or slot == "flame" then
		local m = previewModel
		if not m then
			return
		end
		focusView(function()
			if previewModel ~= m or not m.Parent then
				return
			end
			Rev.blip()
		end)
	elseif slot == "head" then
		GarageView.flashHeadlights()
	end
end

-- A part has just gone on the turntable car (tried on or fitted): its
-- sound by the set showing (GarageConfig.swapSound). A sound only: the
-- light across the part, the sparks and the outline flash that came with it
-- went the day they were built (the owner, 2026-11-11: "the effects in the
-- garage (sparkles/light flashes etc)" are "not great").
local function partOn()
	GarageSounds.play(GarageConfig.swapSound[currentView().id] or "fit")
end

local function chooseItem(slot: Category, id: string)
	if not shows(slot) then
		return
	end
	local p = previewing
	if p and p.slot == slot and p.id == id then
		-- The preview tapped again: show it again.
		GarageSounds.play("tap")
		autoPreview(slot)
		return
	end
	-- Choosing any other item drops the one tried on. An item only shows on
	-- the car until the action is pressed: BUY for one not owned, EQUIP for
	-- one that is (the owner, 2026-12-17: "there should be an equip button
	-- not that cliking something u own automatically eqips it when clicked").
	-- Until then a tap on an owned item fitted it at once.
	previewing = nil
	local changed = true
	if slotValue(draftLook(), slot) == id then
		-- What the car has: nothing to try. The car changed only if a
		-- tried-on item in this slot has just come off.
		changed = p ~= nil and p.slot == slot
		if not changed then
			GarageSounds.play("tap")
		end
	else
		previewing = { slot = slot :: string, id = id }
	end
	refresh()
	if changed then
		partOn()
	end
	autoPreview(slot)
end

-- The DRIFT KIT or BUMPER switch (what comes off this car): on or off at once, saved for this car (nothing to buy,
-- so nothing to EQUIP). The camera looks at it for a moment, then goes
-- back to the category open.
local extraToken = 0
local function flipExtra()
	local slot = CarCosmetics.extraSlot(carId)
	if not slot then
		return
	end
	want[slot] = if slotValue(draftLook(), slot) == "" then CarLook.OFF else ""
	sendEquip(slot)
	GarageView.carChanged()
	refresh()
	GarageSounds.play("fit")
	GarageView.focus(slot)
	extraToken += 1
	local mine = extraToken
	task.delay(GarageConfig.extraShotSeconds, function()
		if mine == extraToken and inside and GarageView.showing() == slot then
			focusView()
		end
	end)
end

-- The body mods changed: at once and saved for this car, as the BUMPER switch
-- is (free, so nothing to EQUIP, and a build is made up of many of them). The
-- camera goes to the part. `frees`: the garage's own item it takes the place
-- of (an exhaust tip, a tint).
local function putMods(word: string?, frees: string?, shot: string)
	previewing = nil
	peekToken += 1
	peek = nil
	want[CarLook.MODS] = word or ""
	sendEquip(CarLook.MODS)
	if frees then
		want[frees] = CosmeticsConfig.stockId(frees :: Category)
		sendEquip(frees)
	end
	GarageView.carChanged()
	refresh()
	partOn()
	GarageView.focus(shot)
end

-- A build's or a stance's card: on, or off again.
local function tapMod(key: string)
	local card = modCards[key]
	if not card then
		return
	end
	local draft = draftLook()
	if CarMods.isOn(carId, draft, card) and (card.key == "build/0" or card.option == CarMods.STOCK) then
		GarageSounds.play("tap")
		return
	end
	local word, frees = CarMods.tapped(carId, draft, card)
	putMods(word, frees, card.shot)
	popCard(key)
end

-- RESET: the open family's parts back to stock.
local function clearMods()
	local family = CarMods.family(carId, currentView().id)
	if family then
		putMods(CarMods.cleared(carId, draftLook(), family), nil, family.shot)
	end
end

local function choosePlate(key: string)
	-- Tried on, as an item is (chooseItem): EQUIP puts it on this car.
	local p = previewing
	previewing = nil
	local changed = true
	if slotValue(draftLook(), "plate") == key then
		changed = p ~= nil and p.slot == "plate"
	else
		previewing = { slot = "plate", id = key }
	end
	refresh()
	if changed then
		partOn()
	else
		GarageSounds.play("tap")
	end
end

-- EQUIP: the owned item (or plate) tried on goes on the car for good.
local function equipPreview()
	local p = previewing
	if not p then
		return
	end
	previewing = nil
	GarageSounds.play("tap")
	popCard(p.id)
	want[p.slot] = p.id
	sendEquip(p.slot)
	-- The way out is the garage's now, not back to the road (GarageView).
	GarageView.carChanged()
	refresh()
end

local function chooseCar(id: string)
	if id == carId then
		return
	end
	GarageSounds.play("tap")
	previewing = nil
	newEpoch()
	if not GarageView.setCar(id) then
		return -- another car was tapped meanwhile, and is up or on its way
	end
	previewModel = GarageView.preview()
	-- MODS is there or not by the car.
	local tabsChange = (CarMods.kitOf(id) ~= nil) ~= (CarMods.kitOf(carId) ~= nil)
	carId = id
	lastApplied = nil
	attachRev()
	-- The items read the car (the Factory swatch, paint, plate art); MY CARS
	-- itself only repaints, so its list keeps its scroll.
	if tabsChange then
		buildView(false, true)
	elseif tab ~= "cars" then
		fillTab()
	end
	refresh()
end

------------------------------------------------------------------------
-- The confirm sheet.
------------------------------------------------------------------------

-- Closes the open sheet, or only `which` if given: a buy reply that comes
-- back after the player left and re-entered must not close the new sheet.
local function closeSheet(which: Sheet?)
	local s = which or sheet
	if s and sheet == s then
		sheet = nil
	end
	if s then
		s.ui.holder:Destroy()
	end
end

local ctxNow: Types.Ctx? = nil

local function openSheet()
	local p = previewing
	local g, ctx = gui, ctxNow
	if sheet or not p or not g or not ctx then
		return
	end
	local item = CosmeticsConfig.find(p.id)
	if not item or notForSale(item) then
		return
	end
	local working = false
	local mine: Sheet
	local function cancel()
		closeSheet(mine)
		refresh()
	end
	local function buy()
		if working or cashNow() < priceOf(item) then
			return
		end
		working = true
		mine.update()
		local slot, id = p.slot, p.id
		local forCar = carId
		local myEpoch = epoch
		local status = invoke("buy", id)
		-- "busy" is the server's rate limit (an equip may be in flight):
		-- resend the buy one action's slot later, like sendEquip. Only this
		-- sheet's BUY gets here (final review fix 4).
		local buyTries = 0
		while status == "busy" and buyTries < BUSY_RETRIES and inside and epoch == myEpoch do
			buyTries += 1
			task.wait(1 / CosmeticsConfig.actionsPerSecond)
			status = invoke("buy", id)
		end
		if status == "done" or status == "owned" then
			if status == "done" and inside and epoch == myEpoch then
				GarageSounds.play("buy")
				popCard(id)
				-- Yours now (the server said so): its card by tier. An epic
				-- or better is answered by the car itself: a rev, and the
				-- pops as it falls.
				local tier = Reveal.tierOf(id)
				Reveal.item(id, entryOf(item).draw, {
					onOpen = if tier == "epic" or tier == "legendary" then function()
						Rev.blip()
					end else nil,
				})
			end
			-- The buy used one of the server's actions: a "busy" here is the
			-- rate limit, retried like sendEquip's.
			local fitted = invoke("equip", forCar, slot, id)
			local tries = 0
			while fitted == "busy" and tries < BUSY_RETRIES and inside and epoch == myEpoch do
				tries += 1
				task.wait(1 / CosmeticsConfig.actionsPerSecond)
				fitted = invoke("equip", forCar, slot, id)
			end
			if inside and epoch == myEpoch then
				local cur = previewing
				if cur and cur.id == id then
					previewing = nil
				end
				if fitted == "done" then
					if slotValue(savedLook(), slot) ~= id then
						-- Shown until the saved look arrives; already sent.
						want[slot] = id
						confirmed[slot] = id
					end
					-- The reveal's card has said so; no toast on top of it.
				else
					toast(`Bought {item.name}. Tap it, then EQUIP to fit it`, "info")
				end
			end
		elseif inside and epoch == myEpoch then
			toast(MESSAGES[status] or MESSAGES.unavailable, if status == "busy" then "info" else "error")
		end
		working = false
		closeSheet(mine)
		refresh()
	end
	local cat = item.category
	local v = view
	local ui = Modal.buy(g, if v and v.scale then v.scale else 1, {
		title = `BUY THIS {SHEET_WORDS[cat] or "ITEM"}`,
		name = item.name,
		price = priceOf(item),
		tier = Reveal.tierOf(item.id),
		draw = entryOf(item).draw,
		round = PALETTES[cat] == true,
	}, cancel, buy)
	mine = {
		ui = ui,
		update = function()
			ui.update(cashNow(), working)
		end,
	}
	sheet = mine
	mine.update()
end

------------------------------------------------------------------------
-- Tabs, sub-tabs and the layout.
------------------------------------------------------------------------

-- A PC's keyboard for the garage (Keys.bind, in GaragePanel.start).
local keys: Keys.Bound? = nil

fillTab = function()
	local v = view
	if not v then
		return
	end
	closeSheet()
	press = nil
	table.clear(taps)
	paintCtx = nil
	-- The boxes go: so does a peek at one of them.
	peekToken += 1
	if peek then
		peek = nil
		applyPreview()
	end
	v.fill()
	-- The list is new: the keyboard's ring goes with the old one.
	local k = keys
	if k then
		k.reset()
	end
end

local function chooseTab(id: string)
	if sheet then
		return
	end
	GarageSounds.play("tab")
	-- (MODS tapped again goes back to its menu.)
	if tab ~= id or (id == "mods" and currentView().id ~= "menu") then
		tab = id :: Tab
		subTab.mods = "menu"
		fillTab()
		refresh()
	end
	-- The camera to the category's part (again, after a drag took it out).
	focusView()
end

-- A sub-tab tapped: its set and its shot; the one showing tapped again
-- brings the camera back in after a drag took it out.
local function chooseView(id: string)
	if sheet then
		return
	end
	GarageSounds.play("tab")
	if subTab[tab] ~= id and currentView().id ~= id then
		subTab[tab] = id
		fillTab()
		refresh()
	end
	focusView()
end

-- The MODS page for a layout that draws its families (Types.Mods).
local function modsNow(): Types.Mods?
	if tab ~= "mods" then
		return nil
	end
	local forCar = carId
	return {
		carId = forCar,
		families = CarMods.families(forCar),
		family = CarMods.family(forCar, currentView().id),
		choices = function()
			return CarMods.shown(forCar, draftLook())
		end,
		count = function(family: CarMods.Family)
			return CarMods.count(forCar, draftLook(), family)
		end,
		set = function(row: CarMods.Row, option: string, shot: string?)
			local draft = draftLook()
			if sheet or (CarMods.shown(forCar, draft)[row.slot] or CarMods.STOCK) == option then
				return
			end
			local word, frees = CarMods.set(forCar, draft, row.slot, option)
			putMods(word, frees, shot or row.shot)
		end,
		open = function(id: string?)
			chooseView(id or "menu")
		end,
		car = function()
			return previewModel, draftLook()
		end,
		isOn = function(card: CarMods.Card)
			return CarMods.isOn(forCar, draftLook(), card)
		end,
		wear = function(card: CarMods.Card)
			local draft = draftLook()
			if sheet or CarMods.isOn(forCar, draft, card) then
				return
			end
			local word, frees = CarMods.tapped(forCar, draft, card)
			putMods(word, frees, card.shot)
		end,
		reset = function(slots: { string }?, shot: string?)
			if sheet then
				return
			end
			local draft = draftLook()
			local left: CarMods.Choices = {}
			if slots then
				left = CarMods.decode(forCar, draft.mods)
				for _, slot in slots do
					left[slot] = nil
				end
			end
			local word = CarMods.encode(forCar, left)
			if word ~= CarMods.clean(forCar, draft.mods) then
				putMods(word, nil, shot or GarageConfig.FULL)
			end
		end,
		shot = function(key: string, quiet: boolean?)
			if not quiet then
				GarageSounds.play("tab")
			end
			GarageView.focus(key)
		end,
		park = GarageView.park,
		room = function(offset: number?, lift: number?, near: number?)
			GarageView.setPanelOffset(offset or homeOffset)
			GarageView.setPanelLift(lift or homeLift)
			GarageView.setFraming(homeFraming * (near or 1))
			if not offset then
				GarageView.setStill(nil)
			end
		end,
		free = GarageView.free,
		at = GarageView.spot,
		middle = GarageView.middle,
		facing = GarageView.facing,
	}
end

local function tapEntry(e: Types.Entry)
	local slot = e.slot
	if slot == nil then
		chooseCar(e.key)
	elseif slot == "plate" then
		choosePlate(e.key)
	elseif slot == CarLook.MODS then
		tapMod(e.key)
	else
		chooseItem(slot :: Category, e.key)
	end
end

-- To the VIP pack's showroom, and back to this car with this item tried on
-- (the owner, 2026-12-23: "have instead of the price at the bottom to
-- purchase - something taking u to the VIP pack"; until then the card said
-- VIP in grey and the action was a dead IN THE VIP PACK).
local goingToPack = false
local function openPack(id: string)
	if sheet or goingToPack or not inside then
		return
	end
	goingToPack = true
	GarageSounds.play("tap")
	-- (Not "tried-on items came off": it comes back with the player.)
	local was = previewing
	previewing = nil
	local went = PackShow.open("vip", carId, function()
		player:SetAttribute(TRY_ATTRIBUTE, `{id}|{os.clock()}`)
	end)
	goingToPack = false
	if not went and inside then
		previewing = was
		refresh()
	end
end

local function doAction()
	if sheet then
		return
	end
	if tab == "cars" then
		if SpawnMenu.requestCar(carId) then
			GarageView.leave()
		else
			toast(MESSAGES.busy, "info")
		end
		return
	end
	if tab == "mods" then
		clearMods()
		return
	end
	local p = triedHere()
	if p then
		if p.slot == "plate" or owns(p.id) then
			equipPreview()
		elseif notForSale(CosmeticsConfig.find(p.id)) == "VIP" then
			openPack(p.id)
		else
			openSheet()
		end
	end
end

local function doExtra()
	if sheet then
		return
	end
	if tab == "plates" then
		-- The menu's PLATES in the same frame: the garage hides under it
		-- (SpawnMenu.watch) and EXIT brings it straight back.
		SpawnMenu.openTab("plates", { switch = true })
	end
end

-- The garage is the "Sunset hajwala" screen (client UI/Screens/Garage): on a
-- PC the frame round the car, on a phone "two thumbs" (the owner's pick of
-- 2026-11-12, concept garage_C: "for mobile only - this could be good i
-- think"): the categories under the left thumb, the items under the right.
-- A phone keeps its two earlier frames behind LAYOUT (the owner,
-- 2026-11-12, of the first two: "put both this one and the previous one for
-- me to swithc between in the mean time"): the side panel (concept
-- garage_D) and the PC's row. Since 2026-11-19 a phone's first is "pins"
-- (the owner, of concept garage_k_pins_on_car: "build this one"): the
-- categories pinned to the car, the items in one panel on the right; the
-- three before it stay behind LAYOUT. Since 2026-11-27 a phone's first is
-- "tiles" (the owner, of the garage11 round, which redrew two thumbs as they
-- had it on their phone: "implement the right side like this [F]: left like
-- this [A]"): two thumbs' bones with MY CARS wide over the parts' tiles and
-- the items in one opened sheet that holds the action. The choice is the
-- LocalPlayer attribute GarageFrame (one of FRAMES; anything else is the
-- first), for the session. On 2026-12-06 the owner narrowed them to two,
-- "tiles" and "pins", each with the tiles' right side: LAYOUT walks those
-- (FRAME_WALK) and the rest are reached by the attribute alone.
local FRAME_ATTRIBUTE = "GarageFrame"
local FRAMES = { "tiles", "sheets", "pins", "thumbs", "side", "row" }
local FRAME_WALK = { "tiles", "pins" }
local function frame(): string
	local f = player:GetAttribute(FRAME_ATTRIBUTE)
	return if typeof(f) == "string" and table.find(FRAMES, f) then f else FRAMES[1]
end
local function layout(): Types.Layout
	-- A PC's one garage (the owner, 2026-12-17: "lets go with layout 3",
	-- PHONE + COLUMN); a phone's frames below.
	if not UIKit.isTouch() then
		return GarageScreen.pc
	end
	do
		local f = frame()
		if f == "tiles" then
			return GarageScreen.tiles
		elseif f == "sheets" then
			return GarageScreen.sheets
		elseif f == "pins" then
			return GarageScreen.pins
		elseif f == "side" then
			return GarageScreen.side
		elseif f == "thumbs" then
			return GarageScreen.thumbs
		end
	end
	return GarageScreen.layout
end

local function setCollapsed(c: boolean)
	local root, r = viewRoot, restore
	-- Not under the menu: the panel stays hidden while it is up.
	if not inside or sheet or c == collapsed or not root or not r or SpawnMenu.isOpen() then
		return
	end
	collapsed = c
	root.Visible = not c
	r.Visible = c
	GarageView.setPanelOpen(not c)
end


-- A phone's next frame of the garage (the menu follows it too); the view is
-- built again by the attribute's change (GaragePanel.start). A PC has one.
local function nextLayout()
	if sheet then
		return
	end
	if UIKit.isTouch() then
		-- A phone's frames of the garage, in turn (FRAME_ATTRIBUTE).
		local at = table.find(FRAME_WALK, frame()) or 0
		player:SetAttribute(FRAME_ATTRIBUTE, FRAME_WALK[at % #FRAME_WALK + 1])
		GarageSounds.play("tab")
	end
end

local function makeCtx(g: ScreenGui): Types.Ctx
	return {
		touch = touch,
		screen = Parts.screen(g),
		top = nil,
		title = { en = "GARAGE", ar = "كراج" },
		tabs = tabsFor(carId),
		tab = function()
			return tab
		end,
		views = function()
			local out: { Types.ViewDef } = {}
			local list = views()
			if #list > 1 then
				for _, v in list do
					table.insert(out, { id = v.id, label = v.label })
				end
			end
			return out
		end,
		view = function()
			return currentView().id
		end,
		extra = function()
			-- REV was here on EXHAUST until 2026-11-11; it is Rev.button now,
			-- on every category.
			return if tab == "plates" then "shop" else nil
		end,
		note = noteText,
		soon = function()
			return if GarageConfig.soon[currentView().id] then Loc.t("garage.soon", nil, "COMING SOON") else nil
		end,
		entries = entries,
		stateOf = stateOf,
		foot = foot,
		carName = function()
			return carName(carId)
		end,
		-- Empty, so no garage look shows a drive chip (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
		carDrive = function()
			return ""
		end,
		mods = modsNow,
		act = {
			tab = chooseTab,
			view = chooseView,
			entry = tapEntry,
			action = doAction,
			extra = doExtra,
			leave = function()
				if not sheet then
					GarageView.leave()
				end
			end,
			nextLayout = nextLayout,
			collapse = function()
				setCollapsed(not collapsed)
			end,
			pack = function(e: Types.Entry)
				openPack(e.key)
			end,
		},
		comesOff = {
			slot = function()
				return CarCosmetics.extraSlot(carId)
			end,
			on = function()
				local slot = CarCosmetics.extraSlot(carId)
				return slot ~= nil and slotValue(draftLook(), slot) == ""
			end,
			flip = flipExtra,
		},
		tap = function(target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?)
			table.insert(taps, { gui = target, scroll = scroll, onTap = onTap, onDown = onDown })
		end,
		busy = function()
			return sheet ~= nil
		end,
		-- A PC's peek: the item under the pointer on the turntable car.
		peek = if touch then nil else setPeek,
		fitted = fittedOf,
		spot = function(id: string): Vector2?
			if id == "middle" then
				return GarageView.middle()
			end
			local sp = GarageConfig.pins.spots[id]
			return if sp then GarageView.spot(sp) else nil
		end,
	}
end

-- The chosen layout, built again (entering, a layout switch, a new screen
-- size, Studio's phone mode). Its pieces slide in, unless `still` (a new
-- screen size: the frame was up already).
buildView = function(snap: boolean, still: boolean?)
	local g = gui
	if not g or not inside then
		return
	end
	closeSheet()
	local old = view
	view = nil
	if old then
		old.destroy()
	end
	table.clear(taps)
	press = nil
	touch = UIKit.isTouch()
	-- The cash first: a layout lines its right side up under it.
	local oldCash = cashGui
	if oldCash then
		oldCash:Destroy()
	end
	-- Over the panel's gui: FRAME's right-hand shade runs up through the
	-- corner and would dim it.
	local ctx = makeCtx(g)
	ctxNow = ctx
	local l = layout()
	local v = l.build(g, ctx)
	view = v
	viewRoot = v.root
	-- The cash is the screen's own chip, in its top bar.
	cashGui, cashPill = nil, nil
	-- REV, held: in the place the screen keeps for it, on every category.
	Rev.button(v.revSlot or v.stage, function()
		return sheet ~= nil or SpawnMenu.isOpen() or not inside
	end)
	toastFn = Toast.new(g, v.scale or 1, v.barFoot or 60)
	homeLift = GarageConfig.layoutLift[l.id] or 0
	GarageView.setPanelLift(homeLift)
	collapsed = false
	local r = restore
	if r then
		r.Visible = false
	end
	GarageView.setPanelOpen(true)
	-- (A PC's layout: its car room's middle, nudged where the turning car's
	-- sweep stands off it; drawn smaller where its room is narrower than
	-- where it was measured: GarageConfig.layoutNudge, layoutFitW.)
	local offset = v.offset or GarageConfig.layoutOffset[l.id] or GarageConfig.screenOffset
	homeOffset = offset + (GarageConfig.layoutNudge[l.id] or 0)
	GarageView.setPanelOffset(homeOffset, snap)
	local framing = GarageConfig.layoutFraming[l.id] or 1
	local fitW, roomW = GarageConfig.layoutFitW[l.id], v.roomW
	if fitW and roomW and roomW > 0 then
		framing *= math.max(1, fitW / roomW)
	end
	homeFraming = framing
	GarageView.setFraming(framing)
	-- The pins frame's labels stand still, so its car does too.
	GarageView.setStill(if l.id == GarageScreen.pins.id then GarageConfig.pins.faceDeg else nil, snap)
	cashShown, cashTarget = nil, nil
	fillTab()
	refresh()
	if SpawnMenu.isOpen() then
		-- Built again under the menu (a layout picked in its SETTINGS): it
		-- stays hidden until the menu hands the screen back.
		v.root.Visible = false
	else
		v.intro(still == true)
	end
end

------------------------------------------------------------------------
-- Build and tear down.
------------------------------------------------------------------------

local function buildGui(): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name = "GaragePanel"
	g.ResetOnSpawn = false
	-- Not IgnoreGuiInset: the panel runs under Roblox's top bar, never
	-- beneath its buttons (a layout's shade alone bleeds up under it).
	g.IgnoreGuiInset = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.DisplayOrder = DISPLAY_ORDER
	g.Parent = player:WaitForChild("PlayerGui")
	-- The fold's way back: a pill at the left edge, mid height.
	local r = Parts.square(g, "Restore", 36, 64, nil, "›", nil)
	r.AnchorPoint = Vector2.new(0, 0.5)
	r.Position = UDim2.new(0, 8, 0.5, 0)
	r.BackgroundColor3 = Color3.fromHex("#18191C")
	r.BackgroundTransparency = 0.1
	r.Visible = false
	r.ZIndex = 5
	r.Activated:Connect(function()
		setCollapsed(false)
	end)
	restore = r
	toastFn = nil
	return g
end

local function teardown()
	closeSheet()
	local v = view
	view = nil
	if v then
		v.destroy()
	end
	local g = gui
	gui = nil
	if g then
		g:Destroy()
	end
	local cg = cashGui
	cashGui, cashPill = nil, nil
	if cg then
		cg:Destroy()
	end
	viewRoot, restore, toastFn, ctxNow = nil, nil, nil, nil
	table.clear(taps)
	press = nil
end

-- Set while the garage is up: HudLab's K (the desk layout) stands aside,
-- so the HUD can't change unseen behind the garage.
local OPEN_ATTRIBUTE = "GarageOpen"

-- Where each category's items are: its tab and sub-tab (GarageConfig.views).
local TRY_AT: { [string]: { tab: Tab, view: string } } = {
	paint = { tab = "paint", view = "colour" },
	finish = { tab = "paint", view = "finish" },
	tint = { tab = "paint", view = "tint" },
	rims = { tab = "rims", view = "rims" },
	head = { tab = "lights", view = "head" },
	exhaust = { tab = "exhaust", view = "tips" },
	flame = { tab = "exhaust", view = "flames" },
}

-- The item the store sent to be tried on, once.
local function takeTryOn(): CosmeticsConfig.Item?
	local p = Players.LocalPlayer
	local raw = p:GetAttribute(TRY_ATTRIBUTE)
	p:SetAttribute(TRY_ATTRIBUTE, nil)
	if type(raw) ~= "string" then
		return nil
	end
	local id, at = string.match(raw, "^(.-)|([%d%.]+)$")
	local when = tonumber(at)
	if not id or not when or os.clock() - when > TRY_SECONDS then
		return nil
	end
	return CosmeticsConfig.find(id)
end

-- Roblox's player list takes clicks in a strip at the screen's top right
-- (about 170 px wide and 64 px down, whether or not the list is drawn): on a
-- PC the panel's sub-tabs stand under it, and FINISH, TINT and UNDERGLOW
-- took no click in a 1064 px window (found 2026-12-17). It is off while the
-- garage is open, as the dealership has it (Dealer.playerList).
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

local function onEnter(id: string, preview: Model)
	teardown()
	inside = true
	Players.LocalPlayer:SetAttribute(OPEN_ATTRIBUTE, true)
	collapsed = false
	tab = "paint"
	carId = id
	previewModel = preview
	previewing = nil
	newEpoch()
	lastApplied = nil
	table.clear(subTab)
	attachRev()
	-- Sent from the store to try an item on: its tab, the item showing on
	-- the car as a preview (or just its tab, when it is owned or this car
	-- cannot show it).
	local try = takeTryOn()
	local tryAt = if try then TRY_AT[try.category] else nil
	if try and tryAt then
		tab = tryAt.tab
		subTab[tab] = tryAt.view
		if not owns(try.id) and shows(try.category) and CosmeticsConfig.fits(try, carLayout()) then
			previewing = { slot = try.category :: string, id = try.id }
		end
	end
	-- The spawn menu can be open over the view (it reopens on stepping out
	-- of a car); the panel takes the screen.
	SpawnMenu.close()
	SpawnMenu.setOpenButtonHidden(true)
	-- Roblox's own touch controls draw over any PlayerGui.
	TouchControls.hide("garage")
	playerList(false)
	local g = buildGui()
	gui = g
	buildView(true)
	-- A new screen size or Studio's phone mode lays it out again.
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if gui == g then
			buildView(false, true)
		end
	end)
	focusView()
	local shown = previewing
	if shown then
		autoPreview(shown.slot :: Category)
	end
	if try and tryAt then
		-- The list opens on it (thirty paints: the rare ones are a long way
		-- down). A frame on, once the grid has laid its cards out.
		local id = try.id
		task.spawn(function()
			task.wait()
			local v = view
			if inside and gui == g and v and v.focus then
				v.focus(id, true)
			end
		end)
	end
end

local function onLeave()
	-- The menu opened over the garage (SHOP PLATES, M) goes with it, before
	-- the modal is handed back: closed later it would put back the
	-- garage's (review, ui-flow).
	if SpawnMenu.isOpen() then
		SpawnMenu.close()
	end
	inside = false
	Players.LocalPlayer:SetAttribute(OPEN_ATTRIBUTE, nil)
	Rev.detach()
	-- Something tried on and not bought comes off with the view: say so
	-- (ref §8.1).
	-- (Not for an owned item or a plate left tried on: nothing to buy.)
	local left = previewing
	if left ~= nil and left.slot ~= "plate" and not owns(left.id) then
		GarageView.say(GarageConfig.previewDroppedText)
	end
	teardown()
	previewModel = nil
	previewing = nil
	newEpoch()
	SpawnMenu.setOpenButtonHidden(false)
	TouchControls.show("garage")
	playerList(true)
end

------------------------------------------------------------------------
-- Tap tracking for items.
------------------------------------------------------------------------

local function tapAt(position: Vector3): Tap?
	local pg = player:FindFirstChildOfClass("PlayerGui")
	if not pg then
		return nil
	end
	local ok, found = pcall(function()
		return pg:GetGuiObjectsAtPosition(position.X, position.Y)
	end)
	if not ok or not found then
		return nil
	end
	for _, o in found do
		for _, t in taps do
			if o == t.gui then
				return t
			end
		end
	end
	return nil
end

local function cancelPress()
	local p = press
	if p and not p.cancelled then
		p.cancelled = true
		local down = p.tap.onDown
		if down then
			down(false)
		end
	end
end

local function bindInput()
	UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
		if not inside or not view then
			return
		end
		-- H / gamepad Y fold the panel away and back (not while typing, nor
		-- under the menu).
		if ((io.KeyCode == Enum.KeyCode.H and not processed) or io.KeyCode == Enum.KeyCode.ButtonY) and not SpawnMenu.isOpen() then
			setCollapsed(not collapsed)
			return
		end
		if io.UserInputType ~= Enum.UserInputType.Touch and io.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		if press or sheet or collapsed or SpawnMenu.isOpen() then
			return
		end
		local t = tapAt(io.Position)
		if not t then
			return
		end
		local scroll = t.scroll
		press = {
			tap = t,
			input = io,
			origin = Vector2.new(io.Position.X, io.Position.Y),
			canvas = if scroll then scroll.CanvasPosition else Vector2.zero,
			cancelled = false,
		}
		local down = t.onDown
		if down then
			down(true)
		end
	end)
	UserInputService.InputChanged:Connect(function(io: InputObject)
		local p = press
		if not p or p.cancelled then
			return
		end
		if io ~= p.input and io.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local travel = (Vector2.new(io.Position.X, io.Position.Y) - p.origin).Magnitude
		local scroll = p.tap.scroll
		local scrolled = if scroll then (scroll.CanvasPosition - p.canvas).Magnitude else 0
		if travel > TAP_SLOP_PX or scrolled > 2 then
			cancelPress()
		end
	end)
	UserInputService.InputEnded:Connect(function(io: InputObject)
		local p = press
		if not p or p.input ~= io then
			return
		end
		press = nil
		local hit = tapAt(io.Position)
		local tapped = not p.cancelled and hit == p.tap
		local down = p.tap.onDown
		if down then
			down(false)
		end
		if tapped and inside then
			p.tap.onTap()
		end
	end)
end

------------------------------------------------------------------------

function GaragePanel.start(remotes: Folder)
	remote = remotes:WaitForChild("CosmeticsAction") :: RemoteFunction
	GarageSounds.start()
	-- This panel has its own EXIT.
	GarageView.setLeaveButton(false)
	GarageView.onEnter = onEnter
	GarageView.onLeave = onLeave
	bindInput()
	-- A PC's keyboard (Looks/Keys). On MY CARS the arrows put each car on
	-- the turntable as they reach it (it costs nothing); on the items they
	-- move a ring, since a tap there fits or previews. BACKSPACE is EXIT.
	keys = Keys.bind("Garage", {
		live = function()
			return inside and view ~= nil and not collapsed and not SpawnMenu.isOpen()
		end,
		view = function()
			return view
		end,
		ctx = function()
			return ctxNow
		end,
		sheet = function()
			local sh = sheet
			return if sh then sh.ui else nil
		end,
		browse = function()
			return tab == "cars"
		end,
		back = function()
			if inside and not sheet and tab == "mods" and currentView().id ~= "menu" then
				chooseView("menu")
			elseif inside and not sheet then
				GarageView.leave()
			end
		end,
	})
	for _, name in { "Cash", "Cosmetics", "Looks", "PlateEquipped", "PlateDefault" } do
		player:GetAttributeChangedSignal(name):Connect(refresh)
	end
	-- A plate bought in the spawn menu joins the PLATES list.
	player:GetAttributeChangedSignal("Plates"):Connect(function()
		-- Rebuilt by refresh(), and not while a confirm sheet is open (a
		-- rebuild clears the content, sheet included).
		platesDirty = true
		refresh()
	end)
	for _, name in { "Cars", "Rentals" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			carsDirty = true
			refresh()
		end)
	end
	-- MODS' other look, from its chip.
	player:GetAttributeChangedSignal(ModsLooks.ATTRIBUTE):Connect(function()
		if inside and tab == "mods" then
			subTab.mods = "menu"
			fillTab()
			refresh()
			focusView()
		end
	end)
	-- Studio's phone mode (and its simulated screen) lays the panel out
	-- again.
	for _, name in { "ForceTouch", "ScreenSim" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if inside then
				buildView(false, true)
			end
		end)
	end
	-- A layout picked here, in the menu or in Settings: every screen
	-- follows it.
	player:GetAttributeChangedSignal(Layouts.ATTRIBUTE):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal(FRAME_ATTRIBUTE):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageScroll"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageSheets"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageTiles"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageRail"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GaragePolish"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageArt"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageChrome"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageCards"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	player:GetAttributeChangedSignal("GarageRev"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	-- The garage dressed as the store or not (GarageDress).
	player:GetAttributeChangedSignal("GarageDress"):Connect(function()
		if inside then
			buildView(false)
		end
	end)
	-- The menu over the garage (SHOP PLATES, M): the panel and its coins
	-- hide under it, so the two frames never show at once, and come back
	-- in place as it goes.
	SpawnMenu.watch(function(open: boolean)
		if not inside then
			return
		end
		-- A confirm sheet of the garage's goes (it sits on the gui, not the
		-- panel); the fold's pill hides with the panel.
		if open then
			closeSheet()
		end
		local root, cg, r = viewRoot, cashGui, restore
		if root then
			root.Visible = not open and not collapsed
		end
		if cg then
			cg.Enabled = not open
		end
		if r then
			r.Visible = not open and collapsed
		end
		local v = view
		if not open and v and not collapsed then
			v.intro(true)
		end
	end)
end

return GaragePanel
