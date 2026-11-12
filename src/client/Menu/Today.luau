--!strict
-- The store's TODAY (docs/superpowers/specs/2026-11-11-store-design.md;
-- the owner, 2026-11-11: "construct a full store ... use best roblox
-- practices", from ref/STORE_DESIGN.md's "rotation tab first"): the shelf
-- that changes, in the frame every screen shares.
--   * On the shelf (Menu/Shelf draws it: a hero, cards, motion; the owner,
--     2026-11-11: "not too blocky ... way more dynamic"): the week's
--     featured set, the free daily case (it opens on CASE), and today's
--     drops (Store.stock: cash ones, then Robux ones; a starred one that
--     is back comes first).
--   * Picked, the stage shows it big with how long it stays and the rule
--     that brings it back (Store.returnsWithin): a real clock, the
--     server's, and nothing leaves for good. TRY ON takes the item to the
--     garage, on your own car, before anything is paid.
--   * BUY for cash opens the confirm sheet; only its BUY charges
--     (UI_SYSTEM.md: nothing is ever charged from a single tap). BUY for
--     Robux opens Roblox's own prompt, which is the confirm. Nothing here
--     is random: the price and exactly what it buys are on screen first.
--   * The star beside the name puts a drop on your wishlist: the store
--     says so the day it is back.
-- What you own, wish for and can afford comes from Player attributes the
-- server sets; the server checks the shelf, the price and the cash again
-- on every purchase (CosmeticsService, ShopService).
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Store = require(Shared:WaitForChild("Store"))
local StoreConfig = require(Shared:WaitForChild("StoreConfig"))
local Shop = require(Shared:WaitForChild("Shop"))
local Cases = require(Shared:WaitForChild("Cases"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Hover = require(Client:WaitForChild("Hover"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local ItemArt = require(Looks:WaitForChild("ItemArt"))
local Page = require(script.Parent:WaitForChild("Page"))
local Shelf = require(script.Parent:WaitForChild("Shelf"))
local Reveal = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("RevealPlayer"))
local CarStage = require(script.Parent:WaitForChild("CarStage"))

local Today = {}

-- The keys of the blocks that are not single items.
local CASE = "case"
local SET = "set:"

-- The garage reads this to open on an item (GaragePanel's TRY_ATTRIBUTE).
local TRY_ATTRIBUTE = "GarageTryOn"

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
	return `R$ {n}`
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

	local function vip(): boolean
		return player:GetAttribute("PassVip") == true
	end

	local function caseReady(): boolean
		return Cases.ready({
			streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
			last = tonumber(player:GetAttribute("CaseLast")),
			grace = player:GetAttribute("CaseGrace") ~= false,
		}, Cases.day(now()))
	end

	local function featured(): StoreConfig.Set?
		return Store.featured(Store.week(now()))
	end

	-- Today's drops: the starred ones first, then as the shelf has them.
	local function drops(): { string }
		local shelf = Store.drops(Store.day(now()))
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
		return if item and not item.robux then Shop.price(item.price, vip()) else 0
	end

	-- A set's picture: its parts, up to four, in a square.
	local function drawSet(tile: Frame, set: StoreConfig.Set, touch: boolean)
		tile.BackgroundColor3 = Color3.fromHex("#15120C")
		for i = 1, math.min(#set.items, 4) do
			local item = CosmeticsConfig.find(set.items[i])
			if item then
				local cell = Kit.frame(tile, `Part{i}`, Color3.new(1, 1, 1), 0)
				cell.Position = UDim2.new(((i - 1) % 2) * 0.5, 1, ((i - 1) // 2) * 0.5, 1)
				cell.Size = UDim2.new(0.5, -2, 0.5, -2)
				cell.ClipsDescendants = true
				ItemArt.draw(cell, item, art(touch))
			end
		end
	end

	local function drawCase(tile: Frame, size: number)
		tile.BackgroundColor3 = Color3.fromHex("#2A2418")
		local word = Kit.text(tile, "Free", "FREE", size, Enum.FontWeight.Heavy, true, Parts.C.sodium)
		word.Size = UDim2.fromScale(1, 1)
		word.TextXAlignment = Enum.TextXAlignment.Center
	end

	local function itemEntry(item: CosmeticsConfig.Item): Types.Entry
		local cat = item.category :: string
		return {
			key = item.id,
			slot = cat,
			name = item.name,
			price = if item.robux then 0 else Shop.price(item.price, vip()),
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

	local page: Page.Page
	page = {
		tab = { id = "today", label = "TODAY", arabic = "اليوم", icon = Parts.ICON.decal },
		blur = 16,
		dim = 0.5,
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
			return { name = item.name, rare = rare, action = "buy", price = Shop.price(item.price, vip()) }
		end,
		action = function()
			local key = picked()
			if key == CASE then
				shell.open("case")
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
					price = Shop.price(item.price, vip()),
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
				local function card(e: Types.Entry, color: Color3, shape: Shelf.Shape): Shelf.Card
					return { key = e.key, name = e.name, rare = e.rare, color = color, shape = shape, draw = e.draw }
				end
				local drop: { Shelf.Card } = {}
				for _, id in drops() do
					local item = CosmeticsConfig.find(id)
					if item then
						local cat = item.category :: string
						table.insert(drop, card(itemEntry(item), colorOf(item), if ROUND[cat] then "round" elseif WIDE[cat] then "wide" else "square"))
					end
				end
				local hero: Shelf.Hero? = nil
				local set = featured()
				if set then
					local parts: { (tile: Frame) -> () } = {}
					local color: Color3? = nil
					local sum = 0
					for _, id in set.items do
						local item = CosmeticsConfig.find(id)
						if item then
							color = color or item.color
							sum += if set.robux then (item.robux or 0) else item.price
							table.insert(parts, function(tile: Frame)
								ItemArt.draw(tile, item, art(touch))
							end)
						end
					end
					local e = setEntry(set)
					local saved = if set.robux and sum > 0 then 1 - set.robux / sum else StoreConfig.setDiscount
					hero = {
						key = e.key,
						name = e.name,
						color = color or Parts.C.sodium,
						parts = parts,
						off = if saved > 0 then `-{math.floor(saved * 100 + 0.5)}%` else "",
					}
				end
				local built = Shelf.build(parent, width, height, {
					touch = touch,
					intro = introNext,
					hero = hero,
					case = card(caseEntry(), Parts.C.sodium, "square"),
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
							drops = `NEW DROPS IN {left(Store.untilReset(t))}`,
							fraction = 1 - Store.untilReset(t) / 86400,
							hero = `ENDS IN {left(Store.untilWeek(t))}`,
						}
					end,
					pick = function(key: string)
						if selected ~= key then
							selected = key
							shell.sound("tap")
							seen("view")
							shell.refresh()
						end
					end,
					tap = shell.tap,
					busy = shell.busy,
				})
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
		stage = function(frame: Frame, touch: boolean): Page.Stage
			-- The block picked, big on a soft light; under it how long it
			-- stays and the rule that brings it back; TRY ON bottom right.
			local holder = Kit.frame(frame, "Drop")
			holder.Size = UDim2.fromScale(1, 1)
			local spot = Kit.image(holder, "Spot", Art.spot, Kit.C.spot, 0.25)
			spot.AnchorPoint = Vector2.new(0.5, 0.5)
			spot.Position = UDim2.fromScale(0.5, 0.4)
			spot.Size = UDim2.fromScale(1, 1)
			local picture = Kit.frame(holder, "Picture", Color3.new(1, 1, 1), 0)
			picture.AnchorPoint = Vector2.new(0.5, 0.5)
			picture.Position = UDim2.fromScale(0.5, 0.36)
			picture.Size = UDim2.fromScale(0.5, 0.5)
			picture.ClipsDescendants = true
			local square = Instance.new("UIAspectRatioConstraint")
			square.AspectRatio = 1
			square.AspectType = Enum.AspectType.FitWithinMaxSize
			square.Parent = picture
			-- Its corners follow the item's shape (below): a paint is a ball,
			-- as on its card.
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, if touch then 12 else 16)
			corner.Parent = picture
			Kit.stroke(picture, Color3.new(1, 1, 1), 1, 0.8)
			-- Your car wearing the thing picked, where there is a car out and
			-- the thing shows on one (CarStage); the flat picture otherwise.
			local carHolder = Kit.frame(holder, "Car")
			carHolder.AnchorPoint = Vector2.new(0.5, 0.5)
			carHolder.Position = UDim2.fromScale(0.5, 0.33)
			carHolder.Size = UDim2.fromScale(1, 0.6)
			carHolder.Visible = false
			local carStage = CarStage.new(carHolder)
			local lineH = if touch then 16 else 20
			local lines = Kit.frame(holder, "Clock")
			lines.AnchorPoint = Vector2.new(0.5, 0)
			lines.Position = UDim2.new(0.5, 0, 0.36 + 0.25, if touch then 8 else 12)
			lines.Size = UDim2.new(1, -12, 0, lineH * 2)
			local ends = Kit.text(lines, "Ends", "", if touch then 13 else 16, Enum.FontWeight.ExtraBold, true, Parts.C.sodium)
			ends.Size = UDim2.new(1, 0, 0, lineH)
			ends.TextXAlignment = Enum.TextXAlignment.Center
			local back = Kit.text(lines, "Back", "", if touch then 11 else 13, Enum.FontWeight.Bold, true, Kit.C.text)
			back.Position = UDim2.fromOffset(0, lineH)
			back.Size = UDim2.new(1, 0, 0, lineH)
			back.TextXAlignment = Enum.TextXAlignment.Center
			-- A set's parts by name, a line each (what exactly it buys, a
			-- tick on the ones owned): under the clock on a PC, in the
			-- rule's place on a phone, whose stage is short.
			local partsText = if touch then 11 else 13
			local parts = Kit.text(holder, "Parts", "", partsText, Enum.FontWeight.Bold, false, Kit.C.text)
			parts.AnchorPoint = Vector2.new(0.5, 0)
			parts.Position = UDim2.new(0.5, 0, 0.36 + 0.25, (if touch then 8 else 12) + (if touch then lineH else 2 * lineH + 6))
			parts.Size = UDim2.new(1, -12, 0, (partsText + 4) * 4)
			parts.TextXAlignment = Enum.TextXAlignment.Center
			parts.TextYAlignment = Enum.TextYAlignment.Top
			parts.TextWrapped = true
			parts.TextTruncate = Enum.TextTruncate.None
			parts.LineHeight = 1.15
			-- TRY ON: the garage's CUSTOMIZE pill, for the item picked.
			local pill = Instance.new("TextButton")
			pill.Name = "TryOn"
			pill.AutoButtonColor = false
			pill.BorderSizePixel = 0
			pill.BackgroundColor3 = Kit.C.chip
			pill.BackgroundTransparency = 0.14
			pill.AnchorPoint = Vector2.new(1, 1)
			pill.Position = UDim2.new(1, -(if touch then 6 else 8), 1, -(if touch then 6 else 8))
			pill.Size = UDim2.fromOffset(if touch then 84 else 100, if touch then 26 else 30)
			pill.Text = "TRY ON"
			pill.TextColor3 = Kit.C.text
			pill.TextSize = if touch then 10 else 12
			pill.FontFace = Kit.font(Enum.FontWeight.ExtraBold, true)
			pill.ZIndex = 5
			Kit.corner(pill, if touch then 13 else 15)
			Kit.stroke(pill, Kit.C.green, 1, 0.3)
			pill.Parent = holder
			pill.Activated:Connect(function()
				local item = itemOf(picked())
				if item then
					tryOn(item)
				end
			end)
			Hover.watch(pill, function(over: boolean)
				pill.BackgroundTransparency = if over then 0 else 0.14
			end)

			local drawn = ""
			local drawnKey, drawnOwned = "", false
			return {
				refresh = function()
					local key = picked()
					local item, set = itemOf(key), setOf(key)
					local sig = key .. "|" .. tostring(if item then owns(item.id) elseif set then #Store.setMissing(set, owns) else caseReady())
					if sig ~= drawn then
						local first = drawn == ""
						drawn = sig
						-- The same block, owned now: it was just bought. A glow
						-- opens behind the picture, as behind its card.
						local ownedNow = if item then owns(item.id) elseif set then setOwned(set) else false
						if key == drawnKey and ownedNow and not drawnOwned then
							Shelf.burst(holder, picture.Position, if touch then 110 else 180, Parts.C.sodium, 0)
						end
						drawnKey, drawnOwned = key, ownedNow
						-- The car, when it can show this.
						local onCar = false
						if carStage then
							if item then
								local v = CarStage.viewFor(item.category :: string)
								if v then
									carStage.show({ item }, v)
									onCar = true
								end
							elseif set then
								local wears: { CosmeticsConfig.Item } = {}
								for _, id in set.items do
									local part = CosmeticsConfig.find(id)
									if part then
										table.insert(wears, part)
									end
								end
								carStage.show(wears, StoreConfig.carStage.setView)
								onCar = true
							end
						end
						carHolder.Visible = onCar
						picture.Visible = not onCar
						if onCar and not first then
							Parts.settle(carHolder, Parts.LIFT)
						end
						for _, c in picture:GetChildren() do
							if c:IsA("GuiObject") or c:IsA("UIGradient") then
								c:Destroy()
							end
						end
						picture.BackgroundColor3 = Color3.new(1, 1, 1)
						local cat = if item then item.category :: string else ""
						corner.CornerRadius = if ROUND[cat] then UDim.new(0.5, 0) else UDim.new(0, if touch then 12 else 16)
						square.AspectRatio = if WIDE[cat] then 1.7 else 1
						if item then
							ItemArt.draw(picture, item, art(touch))
							-- What the item drew inside takes the ball's corners.
							if ROUND[cat] then
								for _, c in picture:GetChildren() do
									if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
										local r = Instance.new("UICorner")
										r.CornerRadius = UDim.new(0.5, 0)
										r.Parent = c
									end
								end
							end
						elseif set then
							drawSet(picture, set, touch)
						elseif key == CASE then
							drawCase(picture, if touch then 26 else 36)
						end
						if not first then
							Parts.settle(picture, Parts.LIFT)
							-- A light across it: a new thing is on the stand.
							Shelf.sweep(picture, if ROUND[cat] then 999 else (if touch then 12 else 16), 0, true)
						end
					end
					-- The clock: the server's, never the device's.
					local t = now()
					if item then
						ends.Text = `ENDS IN {left(Store.untilReset(t))}`
						local days = backWithin(item)
						back.Text = if days > 0 then `BACK WITHIN {days} DAYS` else ""
					elseif set then
						ends.Text = `ENDS IN {left(Store.untilWeek(t))}`
						local weeks = #Store.sets()
						back.Text = if weeks > 1 and not touch then `BACK WITHIN {weeks} WEEKS` else ""
					else
						ends.Text = ""
						back.Text = ""
					end
					local names: { string } = {}
					if set then
						for _, id in set.items do
							local part = CosmeticsConfig.find(id)
							if part then
								table.insert(names, if owns(id) then `✓ {part.name}` else part.name)
							end
						end
					end
					parts.Text = table.concat(names, "\n")
					pill.Visible = item ~= nil and not owns(item.id) and shell.hooks.customize ~= nil
				end,
				destroy = function()
					if carStage then
						carStage.destroy()
					end
					holder:Destroy()
				end,
			}
		end,
		paint = function()
			local s = shelf
			if s and s.root.Parent then
				s.paint()
			end
		end,
		shown = function()
			introNext = true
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
	for _, name in { "Cosmetics", "Wishlist", "PassVip", "CaseLast" } do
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
				if name ~= "PassVip" then
					shell.fill()
				end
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
