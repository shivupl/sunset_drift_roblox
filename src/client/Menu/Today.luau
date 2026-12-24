--!strict
-- The store's TODAY (docs/superpowers/specs/2026-11-11-store-design.md;
-- the owner, 2026-11-11: "construct a full store ... use best roblox
-- practices", from ref/STORE_DESIGN.md's "rotation tab first"): the shelf
-- that changes, in the frame every screen shares.
--   * On the shelf (UI/Screens/StoreShelf draws it since the overhaul; Menu/Shelf before: the owner,
--     2026-11-11: "not too blocky ... way more dynamic"): the week's
--     featured set, the free daily case (it opens on CASE), and today's
--     drops (Store.stock: cash ones, then Robux ones; a starred one that
--     is back comes first).
--   * Picked, the shelf's one action is the pick's (the shelf draws it,
--     under the case, since the owner's pick of 2026-11-12, concept
--     store_today_B: the page keeps no foot and its shelf fills the panel
--     edge to edge). The shelf's clock is a real one, the server's, and
--     nothing leaves for good (Store.returnsWithin). TRY ON takes the item
--     to the garage, on your own car, before anything is paid.
--   * BUY for cash opens the confirm sheet; only its BUY charges
--     (UI_SYSTEM.md: nothing is ever charged from a single tap). BUY for
--     Robux opens Roblox's own prompt, which is the confirm. Nothing here
--     is random: the price and exactly what it buys are on screen first.
--   * The star beside TRY ON puts a drop on your wishlist: the store says
--     so the day it is back.
--   * Since 2026-11-18 the page's default look is "stage" (the owner's
--     pick; UI_SYSTEM.md "The store's TODAY as stage"): nothing on the
--     shelf is picked. A tap on a drop or the set opens it on your car
--     (`openThing`, Modal.item), and that sheet's action is the one that
--     buys, with TRY ON and the star beside it; the action under the case
--     is always the case's, and a tap on the toolbox lifts its lid and
--     goes to CASE. The bullets above describe the looks before it, which
--     stay behind the StoreToday attribute.
-- What you own, wish for and can afford comes from Player attributes the
-- server sets; the server checks the shelf, the price and the cash again
-- on every purchase (CosmeticsService, ShopService).
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared:WaitForChild("Store"))
local StoreConfig = require(Shared:WaitForChild("StoreConfig"))
local Cases = require(Shared:WaitForChild("Cases"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))

local Client = script.Parent.Parent
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local ItemArt = require(Looks:WaitForChild("ItemArt"))
local Page = require(script.Parent:WaitForChild("Page"))
local Daily = require(script.Parent:WaitForChild("Daily"))
local Packs = require(script.Parent:WaitForChild("Packs"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(Client:WaitForChild("UI"):WaitForChild("Make"))
local Shelf = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("StoreShelf"))
local Front = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("StoreFront"))
local Reveal = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("RevealPlayer"))
local ItemPicture = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("ItemPicture"))
local CaseBlock = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("CaseBlock"))
local PackBanner = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("PackBanner"))
local CarPreview = require(Client:WaitForChild("UI"):WaitForChild("CarPreview"))

local Today = {}

-- The keys of the blocks that are not single items.
local CASE = "case"
local SET = "set:"

-- The garage reads this to open on an item (GaragePanel's TRY_ATTRIBUTE).
local TRY_ATTRIBUTE = "GarageTryOn"
-- Which of the store's looks is drawn, on the LocalPlayer; unset is
-- "stage", the owner's pick of 2026-11-18 from the store's reference rounds
-- (store4/today_2_stage_tier): the whole store as one sideways track
-- (UI/Screens/Store) with TODAY as StoreShelf's "stage" (the case standing
-- free, the drops as DropCards, a tap opening a drop on your car). The
-- looks before it stay behind the attribute, and their LAYOUT chip still
-- walks them all: "strip" (the track with TODAY as "push"), and TODAY a
-- page at a time as "polish", "push" and "open". "stage" has no chip, so
-- from it the attribute is the way back (Studio: Players > you).
local VARIANT_ATTRIBUTE = "StoreToday"
local AHEAD_ATTRIBUTE = "StoreDayAhead"
-- "stage": a tap on the week's set opens its banner where it stands (the
-- owner's pick of 2026-11-19, concept store8/set_c: the set's parts listed,
-- BUY SET, the drops pushed down). "sheet" brings back what the tap did
-- before: the set's sheet, your car wearing it, as a drop's tap still opens.
local SET_ATTRIBUTE = "StoreSet"
local LOOKS = { "stage", "strip", "polish", "push", "open" }
-- The first page is "stage" with the packs shifting in the week's set's
-- place (UI/Components/PackBanner); the set again once no pack is left to
-- sell. LocalPlayer attribute `StoreFront` = "new": UI/Screens/StoreFront, a
-- pack's painting across the whole screen, which had a button to toggle the
-- two for a day; the owner, 2026-12-22: "definately store old looks better".
local FRONT_ATTRIBUTE = "StoreFront"
-- What that banner says beside a pack's name and price: one of
-- PackBanner.LOOKS (unset: the first); a chip on the page walks them while
-- the owner picks (2026-12-23).
local BANNER_ATTRIBUTE = "PackLook"
-- How the daily case stands on the page: one of CaseBlock.LOOKS (unset: the
-- first); the CASE chip walks them while the owner chooses (2026-12-25).
local CASE_ATTRIBUTE = "CaseBlock"

-- A finish is drawn across a paint: this silver, so the finishes read
-- apart on the shelf whatever car you are in.
local SHELF_PAINT = Color3.fromHex("#A9ABAE")

-- How each category's swatch is shaped (the garage's: GaragePanel's
-- PALETTES and WIDE), and what it is called.
local ROUND: { [string]: boolean } = { paint = true, tint = true, rims = true, head = true, tail = true }
local WIDE: { [string]: boolean } = { decal = true }
local CATEGORY_WORDS: { [string]: string } = {
	paint = "PAINT",
	finish = "FINISH",
	rims = "RIMS",
	head = "HEADLIGHTS",
	tail = "TAIL LIGHTS",
	decal = "SUN STRIP",
	exhaust = "EXHAUST",
	tint = "WINDOW TINT",
	tyre = "TYRES",
	flame = "FLAMES",
}

-- The same, short enough for a drop's card ("stage": the owner, 2026-11-18,
-- "it should indicate somewhere, mod/paint, etc").
local CARD_WORDS: { [string]: string } = {
	paint = "PAINT",
	finish = "FINISH",
	rims = "RIMS",
	head = "LIGHTS",
	tail = "TAIL LIGHTS",
	decal = "SUN STRIP",
	exhaust = "EXHAUST",
	tint = "TINT",
	tyre = "TYRES",
	flame = "FLAME",
}
-- (A drop's picture on its card, "stage", is ItemPicture's: the garage's
-- cards show the same items the same way.)
-- Which side of the car an opened drop is seen from (CarPreview).
local REAR: { [string]: boolean } = { exhaust = true, flame = true, tail = true }

local MESSAGES: { [string]: string } = {
	cash = "Not enough cash. Nothing was charged",
	owned = "You own that already",
	notinstock = "That has left the store. Nothing was charged",
	notforsale = "That isn't sold for cash. Nothing was charged",
	unavailable = "The store is unavailable right now. Nothing was charged",
	busy = "One moment, then try again",
	unknown = "That isn't for sale",
}

local function robux(n: number): string
	return Make.robux(n)
end

-- A drop off the shelf is back within this many days (0: it never leaves).
local function backWithin(item: CosmeticsConfig.Item): number
	if item.robux then
		return Store.returnsWithin("robux")
	end
	return Store.returnsWithin("cash")
end

-- Time left, as coarse as it can be read at a glance: days and hours,
-- hours and minutes, or minutes and seconds in the last hour.
local function left(seconds: number): string
	local s = math.max(math.floor(seconds), 0)
	local d, h, m = s // 86400, (s % 86400) // 3600, (s % 3600) // 60
	if d > 0 then
		return `{d}d {h}h`
	elseif h > 0 then
		return `{h}h {m}m`
	end
	return `{m}m {s % 60}s`
end

function Today.new(shell: Page.Shell, remotes: Folder): Page.Page
	local player = Players.LocalPlayer
	local selected = ""
	-- The shelf drawn now (Shelf.build, on every fill), and whether the
	-- next one slides its pieces in (the page has just come up).
	local shelf: Shelf.Built? = nil
	local introNext = false
	-- "stage": the set's banner stands opened (a tap on it), so the page
	-- built again while it does (a purchase, a turned phone) builds it so.
	local setOpen = false
	-- The block just bought: the next shelf drawn (the one that shows it
	-- OWNED) celebrates its card, and the stage its picture.
	local bought: string? = nil
	-- The store day the list was last built for: a new day builds it again.
	local builtDay = -1
	-- The wishlist's "back today" is said once a store day.
	local saidDay = -1
	local lastSeen = 0

	local function now(): number
		return workspace:GetServerTimeNow()
	end

	local function csv(name: string): { string }
		return string.split(tostring(player:GetAttribute(name) or ""), ",")
	end

	local function owns(id: string): boolean
		return CosmeticsConfig.isStock(id) or table.find(csv("Cosmetics"), id) ~= nil
	end

	local function wished(id: string): boolean
		return table.find(csv("Wishlist"), id) ~= nil
	end

	local function caseReady(): boolean
		return Cases.ready({
			streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
			last = tonumber(player:GetAttribute("CaseLast")),
			grace = player:GetAttribute("CaseGrace") ~= false,
		}, Cases.day(now()))
	end

	-- The case's week, for its marks on the shelf: how many days are behind
	-- the player and the one in reach (nil: today's is taken), as the CASE
	-- page counts them.
	local function caseWeek(): (number, number?)
		local st: Cases.State = {
			streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
			last = tonumber(player:GetAttribute("CaseLast")),
			grace = player:GetAttribute("CaseGrace") ~= false,
		}
		local day = Cases.day(now())
		if not Cases.ready(st, day) then
			return Cases.cycleDay(st.streak), nil
		end
		local _, nxt = Cases.claim(st, day)
		local today = Cases.cycleDay(nxt.streak)
		return today - 1, today
	end

	-- The CASE page as a fan of tier cards, with the toolbox flying to it
	-- (Menu/Daily's attribute; the look the owner dropped, kept switchable).
	local function fan(): boolean
		return player:GetAttribute("StoreCase") == "fan"
	end

	local function caseLook(): string
		local id = player:GetAttribute(CASE_ATTRIBUTE)
		return if type(id) == "string" and table.find(CaseBlock.LOOKS, id) then id else CaseBlock.LOOKS[1]
	end
	local function bannerLook(): string
		local id = player:GetAttribute(BANNER_ATTRIBUTE)
		return if type(id) == "string" and table.find(PackBanner.LOOKS, id) then id else PackBanner.LOOKS[1]
	end

	local function featured(): StoreConfig.Set?
		return Store.featured(Store.week(now()))
	end

	-- Today's drops: the starred ones first, then as the shelf has them.
	-- (Studio: the LocalPlayer attribute StoreDayAhead shows the shelf of
	-- that many days on, to see other kinds of drop's cards and pictures;
	-- the server still sells only today's.)
	local function drops(): { string }
		local ahead = if RunService:IsStudio() then tonumber(player:GetAttribute(AHEAD_ATTRIBUTE)) or 0 else 0
		local shelf = Store.drops(Store.day(now()) + math.floor(ahead))
		local out: { string } = {}
		for _, id in shelf do
			if wished(id) and not owns(id) then
				table.insert(out, id)
			end
		end
		for _, id in shelf do
			if not table.find(out, id) then
				table.insert(out, id)
			end
		end
		return out
	end

	local function setOf(key: string): StoreConfig.Set?
		if string.sub(key, 1, #SET) ~= SET then
			return nil
		end
		local set = featured()
		return if set and set.id == string.sub(key, #SET + 1) then set else nil
	end

	local function itemOf(key: string): CosmeticsConfig.Item?
		if key == CASE or string.sub(key, 1, #SET) == SET then
			return nil
		end
		return CosmeticsConfig.find(key)
	end

	local function setOwned(set: StoreConfig.Set): boolean
		return #Store.setMissing(set, owns) == 0
	end

	local function art(touch: boolean): ItemArt.Car
		return { factory = SHELF_PAINT, paint = SHELF_PAINT, touch = touch }
	end

	-- The colour an item's card is washed in: its own.
	local function colorOf(item: CosmeticsConfig.Item): Color3
		return item.color or item.stripColor or item.flameColor or item.tipColor or item.glassColor or SHELF_PAINT
	end

	-- What a block costs in cash now (0 for a Robux one, or the case).
	local function priceOf(key: string): number
		local set = setOf(key)
		if set then
			return if set.robux then 0 else Store.setPrice(set, owns)
		end
		local item = itemOf(key)
		return if item and not item.robux then item.price else 0
	end

	-- A set's picture: its parts, up to four, in a square.
	local function drawSet(tile: Frame, set: StoreConfig.Set, touch: boolean)
		tile.BackgroundColor3 = Theme.color.ground
		for i = 1, math.min(#set.items, 4) do
			local item = CosmeticsConfig.find(set.items[i])
			if item then
				local cell = Make.frame(tile, `Part{i}`, Color3.new(1, 1, 1), 0)
				cell.Position = UDim2.new(((i - 1) % 2) * 0.5, 1, ((i - 1) // 2) * 0.5, 1)
				cell.Size = UDim2.new(0.5, -2, 0.5, -2)
				cell.ClipsDescendants = true
				ItemArt.draw(cell, item, art(touch))
			end
		end
	end

	local function drawCase(tile: Frame, size: number)
		tile.BackgroundColor3 = Theme.color.panel
		local word = Make.text(tile, "Free", "FREE", Theme.type.hero, Theme.color.gold)
		word.TextSize = size
		word.Size = UDim2.fromScale(1, 1)
		word.TextXAlignment = Enum.TextXAlignment.Center
	end

	local function itemEntry(item: CosmeticsConfig.Item): Types.Entry
		local cat = item.category :: string
		return {
			key = item.id,
			slot = cat,
			name = item.name,
			price = if item.robux then 0 else item.price,
			rare = item.rare == true,
			shape = if ROUND[cat] then "swatch" elseif WIDE[cat] then "wide" else "row",
			fades = false,
			draw = function(tile: Frame)
				ItemArt.draw(tile, item, art(shell.touch()))
			end,
		}
	end

	local function setEntry(set: StoreConfig.Set): Types.Entry
		return {
			key = SET .. set.id,
			slot = nil,
			name = set.name,
			price = if set.robux then 0 else Store.setPrice(set, owns),
			rare = true,
			shape = "row",
			fades = false,
			draw = function(tile: Frame)
				drawSet(tile, set, shell.touch())
			end,
		}
	end

	-- Just bought (the server said "done", or a Robux grant landed): the
	-- next shelf celebrates its card, and its reveal plays by tier
	-- (Reveal; a set's is its best item's, rare at least).
	local function won(key: string)
		bought = key
		local set = if string.sub(key, 1, #SET) == SET then Store.set(string.sub(key, #SET + 1)) else nil
		if set then
			Reveal.show({ tier = Reveal.top(set.items, "rare"), name = set.name, draw = setEntry(set).draw })
			return
		end
		local item = CosmeticsConfig.find(key)
		if item then
			Reveal.item(key, itemEntry(item).draw)
		end
	end
	-- A Robux purchase sent to Roblox's prompt: revealed when the grant
	-- arrives (the Cosmetics attribute), never before (ref §8.1).
	local pending: string? = nil

	local function caseEntry(): Types.Entry
		return {
			key = CASE,
			slot = nil,
			name = "Daily Case",
			price = 0,
			rare = false,
			shape = "row",
			fades = false,
			draw = function(tile: Frame)
				drawCase(tile, if shell.touch() then 15 else 18)
			end,
		}
	end

	-- Everything on the shelf, as the menu's entries (its keyboard and the
	-- confirm sheet's swatch read them; the shelf itself is Shelf's).
	local function entries(): { Types.Entry }
		local out: { Types.Entry } = {}
		table.insert(out, caseEntry())
		for _, id in drops() do
			local item = CosmeticsConfig.find(id)
			if item then
				table.insert(out, itemEntry(item))
			end
		end
		local set = featured()
		if set then
			table.insert(out, setEntry(set))
		end
		return out
	end

	-- The block picked, or the first when the one picked has left the shelf.
	local function picked(): string
		local list = entries()
		for _, e in list do
			if e.key == selected then
				return selected
			end
		end
		selected = if list[1] then list[1].key else ""
		return selected
	end

	local function shopAction(...: any): string
		local fn = remotes:FindFirstChild("ShopAction")
		if not fn or not fn:IsA("RemoteFunction") then
			return "unavailable"
		end
		local args = table.pack(...)
		local ok, reply = pcall(function()
			return fn:InvokeServer(table.unpack(args, 1, args.n))
		end)
		return if ok and type(reply) == "table" and type(reply.status) == "string" then reply.status else "unavailable"
	end

	local function cosmeticsAction(...: any): string
		local fn = remotes:FindFirstChild("CosmeticsAction")
		if not fn or not fn:IsA("RemoteFunction") then
			return "unavailable"
		end
		local args = table.pack(...)
		local ok, reply = pcall(function()
			return fn:InvokeServer(table.unpack(args, 1, args.n))
		end)
		return if ok and type(reply) == "table" and type(reply.status) == "string" then reply.status else "unavailable"
	end

	local function failed(status: string)
		shell.toast(MESSAGES[status] or MESSAGES.unavailable, "error")
	end

	-- A Robux purchase: Roblox's prompt for a product that exists; in
	-- Studio, one that does not yet is granted by the server's test grant.
	local function buyRobux(id: string, productId: number, name: string)
		if productId ~= 0 then
			pending = if Store.set(id) then SET .. id else id
			MarketplaceService:PromptProductPurchase(player, productId)
			return
		end
		task.spawn(function()
			local status = shopAction("testBuy", id)
			if status == "done" then
				won(if Store.set(id) then SET .. id else id)
				shell.sound("buy")
				shell.toast(`Studio: {name} granted (no Robux)`, "done")
			else
				failed(status)
			end
			shell.fill()
			shell.refresh()
		end)
	end

	local function fit(item: CosmeticsConfig.Item)
		local carId = shell.hooks.current()
		if not carId then
			return
		end
		local status = cosmeticsAction("equip", carId, item.category, item.id)
		if status == "done" then
			shell.sound("fit")
			shell.toast(`{item.name} is on your car`, "done")
		else
			shell.toast("Couldn't fit it. Try in the garage", "error")
		end
		shell.refresh()
	end

	-- To the garage with the item showing on your car (GarageView.visit
	-- through the menu's CUSTOMIZE hook; the panel reads the attribute).
	local function tryOn(item: CosmeticsConfig.Item)
		local go = shell.hooks.customize
		if not go or shell.busy() then
			return
		end
		shell.sound("tap")
		player:SetAttribute(TRY_ATTRIBUTE, `{item.id}|{os.clock()}`)
		shell.hooks.close()
		go(shell.hooks.current())
	end

	local function seen(what: string)
		local ev = remotes:FindFirstChild("StoreSeen")
		if ev and ev:IsA("RemoteEvent") and os.clock() - lastSeen > 1 / StoreConfig.seenPerSecond then
			lastSeen = os.clock()
			ev:FireServer(what)
		end
	end

	-- Which of the owner's two picks draws the page, while they choose.
	local function lookAt(): number
		return table.find(LOOKS, player:GetAttribute(VARIANT_ATTRIBUTE) :: any) or 1
	end
	local function variant(): Shelf.Variant
		local look = LOOKS[lookAt()]
		return if look == "stage" then "stage"
			elseif look == "push" or look == "strip" then "push"
			elseif look == "open" then "open"
			else "polish"
	end

	-- A tap on the daily case. "stage": today's case opens there and then, in
	-- its own room (the owner, 2026-11-19: "just have it go from the main
	-- page to the actual case opening page we built before. skip the odds
	-- etc"); the menu comes back to TODAY after it. With today's taken it
	-- says when the next comes: the store has no CASE page to go to ("remove
	-- the case tab from the store"). Where that page is a tab again
	-- (`StoreCase`), the other looks and the "fan" go to it.
	local function goCase()
		local tab = player:GetAttribute("StoreCase")
		local hasTab = type(tab) == "string" and tab ~= ""
		if (variant() == "stage" or not hasTab) and not fan() then
			if caseReady() then
				local open = Daily.open
				if open and open() then
					return
				end
			elseif not hasTab then
				shell.toast(`Next case in {left(Cases.untilNext(now()))}`, "info")
				return
			end
		end
		shell.open("case")
	end

	-- The daily case's lid lifting ("stage"): the opening's own lid sound.
	local function lidSound()
		local cfg = CaseConfig.show.sounds.lid
		local s = Instance.new("Sound")
		s.Name = "StoreCaseLid"
		s.SoundId = `rbxassetid://{cfg.id}`
		s.Volume = cfg.volume
		s.Parent = SoundService
		s.TimePosition = cfg.from
		s:Play()
		s.Ended:Once(function()
			s:Destroy()
		end)
	end

	-- A drop's wishlist star, for one not owned yet.
	local function wish(item: CosmeticsConfig.Item)
		if owns(item.id) then
			return
		end
		local on = not wished(item.id)
		task.spawn(function()
			local status = shopAction("wish", item.id, on)
			if status == "done" then
				if on then
					local days = backWithin(item)
					shell.toast(
						if days > 0 then `On your wishlist. It comes back within {days} days` else "On your wishlist",
						"info"
					)
				end
			elseif on then
				shell.toast("Your wishlist is full", "error")
			end
			shell.refresh()
		end)
	end

	-- A drop or the week's set, opened ("stage": a tap on its card): the
	-- car wearing it, what it is, its price, and the action that buys it
	-- (Modal.item through the menu; a cash price is charged by that action
	-- alone, a Robux one by Roblox's own prompt after it).
	-- The week's set bought where its banner stands opened ("stage": BUY SET
	-- on the panel a tap on the banner opens). A cash set is charged by this
	-- press, as the sheet's action charges a drop; a Robux one goes to
	-- Roblox's own prompt.
	local buyingSet = false
	local function buySet()
		local set = featured()
		if not set or buyingSet or shell.busy() or setOwned(set) then
			return
		end
		shell.sound("tap")
		if set.robux then
			buyRobux(set.id, set.productId or 0, set.name)
			return
		end
		buyingSet = true
		task.spawn(function()
			local status = shopAction("buySet", set.id)
			buyingSet = false
			if status == "done" then
				won(SET .. set.id)
				shell.sound("buy")
			else
				failed(status)
			end
			shell.refresh()
		end)
	end

	local function openThing(key: string)
		if shell.busy() then
			return
		end
		seen("view")
		shell.sound("tap")
		local set = setOf(key)
		if set then
			local wear: { [string]: string } = {}
			local color: Color3? = nil
			for _, id in set.items do
				local it = CosmeticsConfig.find(id)
				if it then
					wear[it.category :: string] = it.id
					color = color or it.color
				end
			end
			local owned = setOwned(set)
			local cash = if owned or set.robux then 0 else Store.setPrice(set, owns)
			shell.item({
				kind = "SET",
				name = set.name,
				tier = Reveal.top(set.items, "rare"),
				color = color or Theme.color.gold,
				price = cash,
				priceText = if owned then "OWNED" elseif set.robux then robux(set.robux) else Parts.money(cash),
				priceKind = if owned then "owned" elseif set.robux then "robux" else "cash",
				action = if owned then "IN YOUR GARAGE" elseif set.robux then `BUY  {robux(set.robux)}` else `BUY  {Parts.money(cash)}`,
				enabled = not owned,
				preview = function(box: Frame)
					return CarPreview.show(box, wear, "front", nil)
				end,
				draw = setEntry(set).draw,
			}, {
				act = function()
					if set.robux then
						buyRobux(set.id, set.productId or 0, set.name)
						return
					end
					local status = shopAction("buySet", set.id)
					if status == "done" then
						won(SET .. set.id)
						shell.sound("buy")
					else
						failed(status)
					end
				end,
			})
			return
		end
		local item = itemOf(key)
		if not item then
			return
		end
		local cat = item.category :: string
		local owned = owns(item.id)
		local cash = if owned or item.robux then 0 else item.price
		local inCar = shell.hooks.current() ~= nil
		local flame: CarPreview.Flame? = nil
		if cat == "flame" and item.flameColor then
			flame = { image = Make.art.objFlame, tint = item.flameColor, core = item.flameCore }
		end
		shell.item({
			kind = CATEGORY_WORDS[cat] or "ITEM",
			name = item.name,
			tier = Reveal.tierOf(item.id),
			color = colorOf(item),
			price = cash,
			priceText = if owned then "OWNED" elseif item.robux then robux(item.robux) else Parts.money(cash),
			priceKind = if owned then "owned" elseif item.robux then "robux" else "cash",
			action = if owned then (if inCar then "PUT IT ON MY CAR" else "IN YOUR GARAGE")
				elseif item.robux then `BUY  {robux(item.robux)}`
				else `BUY  {Parts.money(cash)}`,
			enabled = not owned or inCar,
			second = if not owned and shell.hooks.customize ~= nil then "TRY ON" else nil,
			starred = function(): boolean?
				return if owns(item.id) then nil else wished(item.id)
			end,
			preview = function(box: Frame)
				return CarPreview.show(box, { [cat] = item.id }, if REAR[cat] then "rear" else "front", flame)
			end,
			draw = itemEntry(item).draw,
			round = ROUND[cat] == true,
		}, {
			act = function()
				if owns(item.id) then
					fit(item)
				elseif item.robux then
					buyRobux(item.id, item.productId or 0, item.name)
				else
					local status = cosmeticsAction("buy", item.id)
					if status == "done" then
						won(item.id)
						shell.sound("buy")
					else
						failed(status)
					end
				end
			end,
			second = function()
				tryOn(item)
			end,
			star = function()
				shell.sound("tap")
				wish(item)
			end,
		})
	end

	-- A drop's picture on its card ("stage").
	local function pictured(c: Shelf.Card, item: CosmeticsConfig.Item): Shelf.Card
		local cat = item.category :: string
		c.kind = CARD_WORDS[cat] or ""
		-- The shelf's silver where a thing has no colour of its own.
		local picture = ItemPicture.of(item, SHELF_PAINT)
		if picture then
			c.swatch, c.gloss = picture.swatch, picture.gloss
			c.object, c.tint, c.box, c.over = picture.object, picture.tint, picture.box, picture.over
		end
		return c
	end

	-- The pack up on the page, kept while it is built again.
	local packAt = 1

	local page: Page.Page
	page = {
		tab = { id = "today", label = "TODAY", arabic = "اليوم", icon = Parts.ICON.decal },
		blur = Shelf.BLUR[variant()],
		dim = Shelf.DIM[variant()],
		views = function()
			return {}
		end,
		view = function()
			return ""
		end,
		setView = function() end,
		note = function()
			return nil
		end,
		entries = entries,
		stateOf = function(e: Types.Entry): Types.EntryState
			local chosen = e.key == picked()
			if e.key == CASE then
				return { chosen = chosen, disabled = false, word = "FREE", kind = "robux" }
			end
			local set = setOf(e.key)
			if set then
				if setOwned(set) then
					return { chosen = chosen, disabled = false, word = "✓ OWNED", kind = "owned" }
				end
				return {
					chosen = chosen,
					disabled = false,
					word = if set.robux then robux(set.robux) else Parts.money(e.price),
					kind = if set.robux then "robux" else "price",
				}
			end
			local item = itemOf(e.key)
			if item and owns(item.id) then
				return { chosen = chosen, disabled = false, word = "✓ OWNED", kind = "owned" }
			end
			return {
				chosen = chosen,
				disabled = false,
				word = if item and item.robux then robux(item.robux) else Parts.money(e.price),
				kind = if item and item.robux then "robux" else "price",
			}
		end,
		tap = function(e: Types.Entry)
			if variant() == "stage" then
				-- Nothing is picked: the case goes to its page, a drop opens.
				if e.key == CASE then
					goCase()
				else
					openThing(e.key)
				end
				return
			end
			if selected ~= e.key then
				selected = e.key
				seen("view")
				shell.refresh()
			end
		end,
		foot = function(): Types.Foot
			local key = picked()
			if key == CASE then
				if caseReady() then
					return { name = "Daily Case", rare = false, action = "buy", price = 0, label = "OPEN TODAY'S CASE" }
				end
				return { name = "Daily Case", rare = false, action = "drive", price = 0, label = "SEE THE CASE" }
			end
			local set = setOf(key)
			if set then
				if setOwned(set) then
					return { name = set.name, rare = true, action = "oncar", price = 0, label = "✓ OWNED" }
				elseif set.robux then
					return { name = set.name, rare = true, action = "buy", price = 0, label = `BUY  {robux(set.robux)}` }
				end
				return { name = set.name, rare = true, action = "buy", price = Store.setPrice(set, owns) }
			end
			local item = itemOf(key)
			if not item then
				return { name = "", rare = false, action = "none", price = 0 }
			end
			local rare = item.rare == true
			if owns(item.id) then
				-- Bought: on the car you are in with one more tap, or waiting
				-- in the garage.
				if shell.hooks.current() then
					return { name = item.name, rare = rare, action = "drive", price = 0, label = "PUT IT ON MY CAR" }
				end
				return { name = item.name, rare = rare, action = "oncar", price = 0, label = "IN YOUR GARAGE" }
			elseif item.robux then
				return { name = item.name, rare = rare, action = "buy", price = 0, label = `BUY  {robux(item.robux)}` }
			end
			return { name = item.name, rare = rare, action = "buy", price = item.price }
		end,
		action = function()
			local key = picked()
			if key == CASE then
				goCase()
				return
			end
			local set = setOf(key)
			if set then
				if setOwned(set) then
					return
				elseif set.robux then
					buyRobux(set.id, set.productId or 0, set.name)
					return
				end
				local missing = #Store.setMissing(set, owns)
				shell.sheet({
					title = "BUY THIS SET",
					name = set.name,
					rare = true,
					what = `{missing} {if missing == 1 then "item" else "items"}, yours on every car`,
					price = Store.setPrice(set, owns),
					entry = setEntry(set),
				}, function()
					local status = shopAction("buySet", set.id)
					if status == "done" then
						won(SET .. set.id)
						shell.sound("buy")
					else
						failed(status)
					end
				end)
				return
			end
			local item = itemOf(key)
			if not item then
				return
			end
			if owns(item.id) then
				task.spawn(fit, item)
			elseif item.robux then
				buyRobux(item.id, item.productId or 0, item.name)
			else
				shell.sheet({
					title = "BUY THIS DROP",
					name = item.name,
					rare = item.rare == true,
					what = `{CATEGORY_WORDS[item.category :: string] or "ITEM"}, yours on every car`,
					price = item.price,
					entry = itemEntry(item),
				}, function()
					local status = cosmeticsAction("buy", item.id)
					if status == "done" then
						won(item.id)
						shell.sound("buy")
					else
						failed(status)
					end
				end)
			end
		end,
		subject = function()
			local key = picked()
			if key == CASE then
				return "Daily Case", "FREE"
			end
			local set = setOf(key)
			if set then
				return set.name, "SET"
			end
			local item = itemOf(key)
			if item then
				return item.name, CATEGORY_WORDS[item.category :: string] or ""
			end
			return "TODAY", ""
		end,
		-- The star: the wishlist, for a drop not owned yet.
		starred = function(): boolean?
			local item = itemOf(picked())
			if not item or owns(item.id) then
				return nil
			end
			return wished(item.id)
		end,
		star = function()
			local item = itemOf(picked())
			if not item or owns(item.id) then
				return
			end
			local on = not wished(item.id)
			task.spawn(function()
				local status = shopAction("wish", item.id, on)
				if status == "done" then
					if on then
						local days = backWithin(item)
						shell.toast(
							if days > 0 then `On your wishlist. It comes back within {days} days` else "On your wishlist",
							"info"
						)
					end
				elseif on then
					shell.toast("Your wishlist is full", "error")
				end
				shell.refresh()
			end)
		end,
		form = function()
			return function(parent: Frame, width: number, _shade: boolean, _scroller: string?, height: number?): Types.Form
				local touch = shell.touch()
				local staged = variant() == "stage"
				if staged then
					-- Nothing on the shelf is picked: the action is the case's.
					selected = CASE
				end
				local function card(e: Types.Entry, color: Color3, shape: Shelf.Shape): Shelf.Card
					return { key = e.key, name = e.name, rare = e.rare, color = color, shape = shape, draw = e.draw }
				end
				local drop: { Shelf.Card } = {}
				for _, id in drops() do
					local item = CosmeticsConfig.find(id)
					if item then
						local cat = item.category :: string
						local c = card(itemEntry(item), colorOf(item), if ROUND[cat] then "round" elseif WIDE[cat] then "wide" else "square")
						table.insert(drop, if staged then pictured(c, item) else c)
					end
				end
				local hero: Shelf.Hero? = nil
				local set = featured()
				if set then
					local parts: { (tile: Frame) -> () } = {}
					local listed: { Shelf.Part } = {}
					local color: Color3? = nil
					local sum = 0
					for _, id in set.items do
						local item = CosmeticsConfig.find(id)
						if item then
							color = color or item.color
							sum += if set.robux then (item.robux or 0) else item.price
							local function draw(tile: Frame)
								ItemArt.draw(tile, item, art(touch))
							end
							table.insert(parts, draw)
							-- (Its picture as a drop's card draws it, where
							-- that is one picture: a wheel, a lamp.)
							local pic = pictured(card(itemEntry(item), colorOf(item), "square"), item)
							local plain = pic.box == nil and pic.over == nil
							table.insert(listed, {
								name = item.name,
								draw = draw,
								owned = function(): boolean
									return owns(item.id)
								end,
								object = if plain then pic.object else nil,
								tint = if plain then pic.tint else nil,
								shine = item.category == "paint" or item.category == "finish",
							})
						end
					end
					local e = setEntry(set)
					local saved = if set.robux and sum > 0 then 1 - set.robux / sum else StoreConfig.setDiscount
					hero = {
						key = e.key,
						name = e.name,
						color = color or Theme.color.gold,
						parts = parts,
						off = if saved > 0 then `-{math.floor(saved * 100 + 0.5)}%` else "",
						-- (`StoreSet` = "sheet": the banner's tap opens the
						-- set's sheet instead, as it did until 2026-11-19.)
						items = if staged and player:GetAttribute(SET_ATTRIBUTE) ~= "sheet" then listed else nil,
					}
				end
				local slides = if staged then Packs.slides() else {}
				local new = #slides > 0 and player:GetAttribute(FRONT_ATTRIBUTE) == "new"
				local shelfModel: Shelf.Model = {
					packs = if #slides > 0 then {
						look = bannerLook(),
						lookWord = `LOOK {table.find(PackBanner.LOOKS, bannerLook()) or 1}/{#PackBanner.LOOKS}`,
						nextLook = function()
							shell.sound("tab")
							local at = table.find(PackBanner.LOOKS, bannerLook()) or 1
							player:SetAttribute(BANNER_ATTRIBUTE, PackBanner.LOOKS[at % #PackBanner.LOOKS + 1])
							shell.fill()
							shell.refresh()
						end,
						slides = slides,
						start = math.min(packAt, #slides),
						turned = function(i: number)
							packAt = i
						end,
						open = function(id: string)
							shell.sound("tap")
							Packs.open(shell, remotes, id)
						end,
						buy = function(id: string)
							shell.sound("tap")
							Packs.buy(shell, remotes, id)
						end,
					} else nil,
					caseLook = {
						look = caseLook(),
						word = `CASE {table.find(CaseBlock.LOOKS, caseLook()) or 1}/{#CaseBlock.LOOKS}`,
						next = function()
							shell.sound("tab")
							local at = table.find(CaseBlock.LOOKS, caseLook()) or 1
							player:SetAttribute(CASE_ATTRIBUTE, CaseBlock.LOOKS[at % #CaseBlock.LOOKS + 1])
							shell.fill()
							shell.refresh()
						end,
					},
					touch = touch,
					intro = introNext,
					variant = variant(),
					switchWord = `{lookAt()}/{#LOOKS}`,
					switch = function()
						shell.sound("tab")
						player:SetAttribute(VARIANT_ATTRIBUTE, LOOKS[lookAt() % #LOOKS + 1])
						page.dim = Shelf.DIM[variant()]
						page.blur = Shelf.BLUR[variant()]
						introNext = true
						shell.relayout()
					end,
					hero = hero,
					case = card(caseEntry(), Theme.color.gold, "square"),
					drops = drop,
					chosen = picked,
					word = function(key: string): Shelf.Word
						if key == CASE then
							if caseReady() then
								return { text = "FREE", kind = "robux" }
							end
							return { text = `NEXT IN {left(Cases.untilNext(now()))}`, kind = "plain" }
						end
						local st = page.stateOf({ key = key, slot = nil, name = "", price = priceOf(key), rare = false, shape = "row", fades = false, draw = function() end })
						return { text = st.word, kind = if st.kind == "owned" then "owned" elseif st.kind == "robux" then "robux" else "cash" }
					end,
					starred = function(key: string): boolean
						return wished(key) and not owns(key)
					end,
					clock = function(): Shelf.Clock
						local t = now()
						return {
							drops = left(Store.untilReset(t)),
							hero = `{left(Store.untilWeek(t))} left`,
						}
					end,
					-- The one action follows the pick (the page's foot, as
					-- the store's own foot showed it).
					foot = function()
						local f = page.foot()
						if f.action == "buy" then
							return { text = f.label or `BUY  {Parts.money(f.price)}`, enabled = true }
						elseif f.action == "drive" then
							return { text = f.label or "DRIVE THIS", enabled = true }
						end
						return { text = f.label or "ON YOUR CAR", enabled = false }
					end,
					act = function()
						shell.sound("tap")
						page.action()
					end,
					second = function(): string?
						local f = page.second
						return if f then f() else nil
					end,
					secondAct = function()
						local f = page.secondAction
						if f then
							f()
						end
					end,
					wish = function(): boolean?
						return page.starred()
					end,
					star = function()
						shell.sound("tap")
						page.star()
					end,
					pick = function(key: string)
						if selected ~= key then
							selected = key
							shell.sound("tap")
							seen("view")
							shell.refresh()
						end
					end,
					open = openThing,
					heroBuy = buySet,
					heroOpen = setOpen,
					heroOpened = function(open: boolean)
						setOpen = open
						shell.sound("tap")
						if open then
							seen("view")
						end
					end,
					lift = lidSound,
					week = { days = CaseConfig.cycleDays, at = caseWeek },
					flies = fan(),
					tap = shell.tap,
					busy = shell.busy,
				}
				local built = if new then Front.build(parent, width, height, shelfModel) else Shelf.build(parent, width, height, shelfModel)
				introNext = false
				shelf = built
				local won = bought
				if won then
					bought = nil
					built.celebrate(won)
				end
				return { root = built.root, fills = true }
			end
		end,
		-- No stage in the store's screen (client UI/Screens/Store, 2026-11-11):
		-- the shelf fills it, the card picked steps out, and its clock is
		-- the foot's line. Until then the stage showed the pick big, and
		-- for a few hours your car wearing it (Menu/CarStage; the owner:
		-- "store? no need", so it went).
		stageless = true,
		-- The shelf is one picture across the store's panel, and draws the
		-- action itself, under the case (concept store_today_B, 2026-11-12).
		footless = true,
		bleed = true,
		stage = function(_frame: Frame, _touch: boolean): Page.Stage
			return { refresh = function() end, destroy = function() end }
		end,
		info = function(): string?
			local key = picked()
			local item, set = itemOf(key), setOf(key)
			local t = now()
			if item and not owns(item.id) then
				local days = backWithin(item)
				local ends = `ENDS IN {left(Store.untilReset(t))}`
				return if days > 0 then `{ends}  ·  BACK WITHIN {days} DAYS` else ends
			elseif set and not setOwned(set) then
				return `ENDS IN {left(Store.untilWeek(t))}`
			end
			return nil
		end,
		-- TRY ON: to the garage with the drop showing on your car.
		second = function(): string?
			local item = itemOf(picked())
			if item and not owns(item.id) and shell.hooks.customize ~= nil then
				return "TRY ON"
			end
			return nil
		end,
		secondAction = function()
			local item = itemOf(picked())
			if item then
				tryOn(item)
			end
		end,
		paint = function()
			local s = shelf
			if s and s.root.Parent then
				s.paint()
			end
		end,
		shown = function()
			introNext = true
			setOpen = false
			builtDay = Store.day(now())
			-- A starred drop that is back: said once a store day.
			if saidDay ~= builtDay then
				saidDay = builtDay
				local names: { string } = {}
				for _, id in Store.drops(builtDay) do
					local item = CosmeticsConfig.find(id)
					if item and wished(id) and not owns(id) then
						table.insert(names, item.name)
					end
				end
				if #names > 0 then
					task.delay(0.6, function()
						if shell.showing() == "today" then
							shell.toast(`Back today: {table.concat(names, ", ")}`, "info")
						end
					end)
				end
			end
		end,
	}

	-- The clock ticks while the page is up; a new store day (or the daily
	-- case's day turning) builds the shelf again.
	task.spawn(function()
		local caseWas = caseReady()
		while true do
			task.wait(1)
			if shell.showing() == "today" and not shell.busy() then
				local day, ready = Store.day(now()), caseReady()
				if day ~= builtDay or ready ~= caseWas then
					builtDay, caseWas = day, ready
					shell.fill()
				end
				shell.refresh()
			end
		end
	end)
	player:GetAttributeChangedSignal(AHEAD_ATTRIBUTE):Connect(function()
		if shell.showing() == "today" then
			shell.fill()
			shell.refresh()
		end
	end)
	for _, name in { "Cosmetics", "Wishlist", "PassVip", "PassStarter", "CaseLast" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			-- The Robux purchase waited for has been granted.
			local p = pending
			if p and name == "Cosmetics" then
				local set = if string.sub(p, 1, #SET) == SET then Store.set(string.sub(p, #SET + 1)) else nil
				if (set and #Store.setMissing(set, owns) == 0) or (not set and owns(p)) then
					pending = nil
					won(p)
				end
			end
			if shell.showing() == "today" then
				shell.fill()
				shell.refresh()
			end
		end)
	end
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, _productId: number, purchased: boolean)
		if userId == player.UserId and purchased and shell.showing() == "today" then
			shell.sound("buy")
			shell.toast("Thanks! It lands in your garage in a moment", "done")
		end
	end)
	return page
end

return Today
