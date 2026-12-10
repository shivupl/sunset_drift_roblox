--!strict
-- The menu's CARS, drawn since the overhaul by client UI/Screens/Cars (the
-- owner's pick of 2026-11-12, concept cars_polish_G; cars_C and layout B of
-- their mockups before it): the car picked, painted, on a turntable in the
-- road with its name, drive, star and price or OWNED; the drive filters
-- (ALL, RWD, FWD, AWD, the starred ones) beside it; every car in a strip
-- under it; DRIVE THIS (RESPAWN for the one you are in, BUY with the price
-- for one not owned) is the action. Its weight and length bars went with the
-- overhaul (the brief: names, prices and states only). Favourites last the
-- session.
--
-- Two lists since 2026-11-13 (the owner: "for the 'garage' it should be my
-- cars or smt and instead of showing all the other cars - there should be a
-- + button from where you can click and then browse other cars in a
-- dealership or something"). The menu opens on MY CARS: the cars you own
-- and, last in the strip, a + card. The + opens the DEALERSHIP: the cars
-- you do not own, each with its price, BUY behind the confirm sheet as it
-- was. The title's way back goes from the dealership to MY CARS, and from
-- MY CARS out of the menu. The dealership is this same screen with the
-- other list for now: the owner asked for concepts of a window of its own
-- (assets/generated/ui/screens/dealer/), and the + is where one will open.
--
-- A car's picture here is its painting (Make.painted: the game's own car
-- painted in the concept's style, with its own painted shadow), on the
-- cards and on the turntable; a car without one shows the older photo (the
-- game's car rendered on green: CarPicker/Art.cars).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Shop = require(Shared:WaitForChild("Shop"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local DriftStyles = require(Shared:WaitForChild("DriftStyles"))

local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local Client = script.Parent.Parent
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Borrowed = require(Client:WaitForChild("Borrowed"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))
local CarsScreen = require(UI:WaitForChild("Screens"):WaitForChild("Cars"))

local Cars = {}

type Car = {
	id: string,
	name: string,
	drive: string,
	kg: number,
	lengthM: number,
	photo: string?,
	paint: Color3,
}

-- The older photo standing in for a painting on the turntable: the car
-- fills about nine tenths of its 720 x 400 picture, its tyres standing this
-- far down it, so it is drawn this much wider than a painting's room and
-- hung from that line.
local PHOTO = { wide = 1.1, aspect = 400 / 720, foot = 0.9 }
-- A new pick rolls onto the turntable from this far along it, reference
-- pixels (Theme.motion.panel; nothing fades: the welcome's lesson, a car
-- that arrives drives).
local ROLL_IN = { touch = 36, pc = 56 }

local FILTERS: { Types.ViewDef } = {
	{ id = "all", label = "ALL" },
	{ id = "rwd", label = "RWD" },
	{ id = "fwd", label = "FWD" },
	{ id = "awd", label = "AWD" },
	{ id = "fav", label = "", star = true },
}

-- What a buy can answer (ShopService).
local MESSAGES: { [string]: string } = {
	cash = "Not enough cash. Nothing was charged",
	owned = "You own this car already",
	unavailable = "The dealer is unavailable right now. Nothing was charged",
	busy = "One moment, then try again",
	unknown = "That car is not for sale",
}

-- Cars cost cash (monetization, 2026-11-05): a car not owned shows its
-- price; BUY opens the confirm sheet, and a car bought spawns. The starters
-- are everyone's. What is owned comes from the Cars attribute the server
-- sets; the server checks again before it spawns anything.
function Cars.new(shell: Page.Shell, remotes: Folder?): Page.Page
	local player = Players.LocalPlayer
	local filter = "all"
	local query = ""
	local selected = ""
	local favs: { [string]: boolean } = {}
	-- Which list is up: the cars you own, or the ones for sale.
	local scope: "mine" | "dealer" = "mine"

	local function owned(id: string): boolean
		local csv = tostring(player:GetAttribute("Cars") or "")
		return Shop.ownsCar(string.split(csv, ","), id)
	end
	-- Yours to drive: owned, or rented from the dealership while its time
	-- lasts (server Rentals; 2026-12-10). A rented car is on MY CARS and
	-- says RENTED where an owned one says OWNED.
	local function mine(id: string): boolean
		return owned(id) or Borrowed.rentLeft(id) ~= nil
	end

	local function priceOf(id: string): number
		return Shop.price(Shop.carPrice(id), player:GetAttribute("PassVip") == true)
	end

	local function list(): { Car }
		local out: { Car } = {}
		for _, c in shell.hooks.cars() do
			local e = c.entry
			local tuning = e.tuning
			table.insert(out, {
				id = c.id,
				name = e.displayName,
				drive = DriftStyles.layoutOf({ drivetrain = (tuning and tuning.drivetrain) or {} }),
				kg = e.rig.massKg,
				lengthM = e.rig.collisionSizeM[3] * VehicleRig.scaleOf(e),
				photo = Art.cars[c.id],
				paint = e.body.paint,
			})
		end
		return out
	end

	local function find(id: string): Car?
		local all = list()
		for _, c in all do
			if c.id == id then
				return c
			end
		end
		return all[1]
	end

	local function visible(c: Car): boolean
		if query ~= "" and not string.find(string.lower(c.name), string.lower(query), 1, true) then
			return false
		end
		if filter == "fav" then
			return favs[c.id] == true
		end
		return filter == "all" or string.lower(c.drive) == filter
	end

	-- The cars of the list that is up: yours, or the ones for sale.
	local function inScope(): { Car }
		local out: { Car } = {}
		for _, c in list() do
			if mine(c.id) == (scope == "mine") then
				table.insert(out, c)
			end
		end
		return out
	end

	local function anyForSale(): boolean
		for _, c in list() do
			if not mine(c.id) then
				return true
			end
		end
		return false
	end

	-- To the other list, on a car of it; the screen is built again for its
	-- title.
	local function enter(to: "mine" | "dealer")
		if to == "dealer" then
			-- The showroom (client Dealer) is the dealership unless its look
			-- says the list here is (DealerLook): it takes the screen and
			-- closes the menu as it opens.
			local go = shell.hooks.dealer
			if go and go(nil) then
				return
			end
		end
		scope = to
		filter = "all"
		query = ""
		local cur = shell.hooks.current()
		local first = inScope()[1]
		selected = if to == "mine" and cur and mine(cur) then cur elseif first then first.id else ""
		shell.relayout()
	end

	local function toggleFav(id: string)
		if id == "" or id == CarsScreen.PLUS then
			return
		end
		if favs[id] then
			favs[id] = nil
		else
			favs[id] = true
		end
		if filter == "fav" then
			shell.fill()
		end
		shell.refresh()
	end

	local function picked(): Car?
		return find(selected)
	end

	local function drawPhoto(tile: Frame, c: Car)
		local photo = c.photo
		if photo then
			-- The car's photo on a card's ground.
			tile.BackgroundColor3 = Theme.color.panelHi
			local img = Make.image(tile, "Photo", photo)
			img.ScaleType = Enum.ScaleType.Fit
			img.Size = UDim2.fromScale(1, 1)
		else
			tile.BackgroundColor3 = c.paint
		end
	end

	local page: Page.Page
	page = {
		tab = { id = "cars", label = "CARS", arabic = "سيارات", icon = Parts.ICON.cars },
		-- The world behind, by the screen's look (UI/Screens/Cars' LOOKS): the
		-- painted road's backdrop is the dusk ground, all but solid (the
		-- owner's phone, 2026-11-12: their own car showed through beside it);
		-- the looks that came after (2026-11-13) show the game, dusk-tinted.
		blur = CarsScreen.look().blur,
		dim = CarsScreen.look().dim,
		dimColor = Theme.color.ground,
		views = function()
			return FILTERS
		end,
		view = function()
			return filter
		end,
		setView = function(id: string)
			if id ~= filter then
				filter = id
				shell.fill()
				shell.refresh()
			end
		end,
		note = function()
			if filter == "fav" and next(favs) == nil then
				return "Star a car to keep it here."
			end
			if query ~= "" and #page.entries() == 0 then
				return "No car matches that."
			end
			if scope == "dealer" and #inScope() == 0 then
				return "You own every car."
			end
			return nil
		end,
		title = function()
			return if scope == "dealer" then "cars.dealer" else "cars.mine"
		end,
		back = function()
			if scope == "dealer" then
				enter("mine")
				return true
			end
			return false
		end,
		entries = function()
			local out: { Types.Entry } = {}
			for _, c in inScope() do
				if visible(c) then
					table.insert(out, {
						key = c.id,
						slot = nil,
						name = c.name,
						price = 0,
						rare = false,
						shape = "car",
						fades = false,
						draw = function(tile: Frame)
							drawPhoto(tile, c)
						end,
						image = if Make.painted[c.id] then Make.painted[c.id].image else c.photo,
						chip = c.drive,
					})
				end
			end
			-- Last on MY CARS, whatever the filter: the way to the cars for
			-- sale (none once every car is owned).
			if scope == "mine" and anyForSale() then
				table.insert(out, {
					key = CarsScreen.PLUS,
					slot = nil,
					name = Loc.t("cars.dealer", nil, "DEALERSHIP"),
					price = 0,
					rare = false,
					shape = "car",
					fades = false,
					draw = function(_tile: Frame) end,
					image = nil,
					chip = nil,
				})
			end
			return out
		end,
		stateOf = function(e: Types.Entry): Types.EntryState
			if e.key == CarsScreen.PLUS then
				return { chosen = false, disabled = false, word = "", kind = "none", starred = false }
			end
			local inUse = e.key == shell.hooks.current()
			local c = find(e.key)
			if not mine(e.key) then
				return {
					chosen = e.key == selected,
					disabled = false,
					word = Parts.money(priceOf(e.key)),
					kind = "price",
					starred = favs[e.key] == true,
				}
			end
			local _ = c
			return {
				chosen = e.key == selected,
				disabled = false,
				word = if inUse then "IN USE" elseif not owned(e.key) then "RENTED" else "✓ OWNED",
				kind = if inUse or not owned(e.key) then "note" else "owned",
				starred = favs[e.key] == true,
			}
		end,
		tap = function(e: Types.Entry)
			if e.key == CarsScreen.PLUS then
				enter("dealer")
				return
			end
			if e.key ~= selected then
				selected = e.key
				shell.refresh()
			end
		end,
		foot = function(): Types.Foot
			local c = picked()
			local busy = shell.hooks.busy()
			local now = c ~= nil and c.id == shell.hooks.current()
			if c and not mine(c.id) then
				return { name = c.name, rare = false, note = c.drive, action = "buy", price = priceOf(c.id) }
			end
			return {
				name = if c then c.name else "",
				rare = false,
				action = if c == nil then "none" elseif busy then "wait" else "drive",
				price = 0,
				label = if busy then "…" elseif now then "RESPAWN" else "DRIVE THIS",
			}
		end,
		action = function()
			local c = picked()
			if not c then
				return
			end
			if not mine(c.id) then
				local r = remotes
				local action = if r then r:FindFirstChild("ShopAction") else nil
				if not action or not action:IsA("RemoteFunction") then
					shell.toast(MESSAGES.unavailable, "error")
					return
				end
				local id, name = c.id, c.name
				shell.sheet({
					title = "BUY THIS CAR",
					name = name,
					rare = false,
					what = "Yours to drive, every session",
					price = priceOf(id),
				}, function()
					local ok, reply = pcall(function()
						return action:InvokeServer("buyCar", id)
					end)
					local status = if ok and type(reply) == "table" then reply.status else "unavailable"
					if status == "done" then
						shell.sound("buy")
						shell.toast(`Bought the {name}`, "done")
						shell.hooks.spawn(id)
					else
						shell.sound("error")
						shell.toast(MESSAGES[status] or MESSAGES.unavailable, "error")
					end
					shell.refresh()
				end)
				return
			end
			if not shell.hooks.busy() then
				shell.hooks.spawn(c.id)
			end
		end,
		subject = function()
			local c = picked()
			if c then
				return c.name, c.drive
			end
			return "", ""
		end,
		starred = function()
			return favs[selected] == true
		end,
		star = function()
			toggleFav(selected)
		end,
		starEntry = toggleFav,
		picked = function(): string?
			local c = picked()
			return if c then c.id else nil
		end,
		search = {
			get = function()
				return query
			end,
			set = function(q: string)
				if q ~= query then
					query = q
					shell.fill()
					shell.refresh()
				end
			end,
		},
		form = function()
			return nil
		end,
		-- Beside the name: OWNED, or IN USE for the car you are in (a car
		-- not owned shows its price there instead: UI/Screens/Cars).
		info = function(): string?
			local c = picked()
			if not c or not mine(c.id) then
				return nil
			end
			if c.id == shell.hooks.current() then
				return "IN USE"
			end
			local left = Borrowed.rentLeft(c.id)
			return if not owned(c.id) and left then `RENTED {Borrowed.clock(left)}` else "✓ OWNED"
		end,
		stage = function(frame: Frame, touch: boolean): Page.Stage
			-- The screen's room for the car: as wide as a car stands, its
			-- foot the line the car's lowest tyre is on (the turntable's
			-- top). The car's box hangs from that line; its painted shadow
			-- lies under it, placed by the painting's own measure.
			local home = UDim2.fromScale(0.5, 1)
			local box = Make.frame(frame, "Car")
			box.SizeConstraint = Enum.SizeConstraint.RelativeXX
			box.Position = home
			local shadow = Make.image(box, "Shadow", "")
			local photo = Make.image(box, "Photo", "")
			photo.ScaleType = Enum.ScaleType.Fit
			photo.Size = UDim2.fromScale(1, 1)
			photo.ZIndex = 2
			local shownId: string? = nil
			return {
				refresh = function()
					local c = picked()
					box.Visible = c ~= nil
					if not c then
						return
					end
					local art = Make.painted[c.id]
					if art then
						box.AnchorPoint = Vector2.new(0.5, 1)
						box.Size = UDim2.fromScale(1, art.size.Y / art.size.X)
						photo.Image = art.image
						local sb = art.shadowBox
						shadow.Image = art.shadow
						shadow.Position = UDim2.fromScale(sb.x, sb.y)
						shadow.Size = UDim2.fromScale(sb.w, sb.h)
						shadow.Visible = true
					else
						box.AnchorPoint = Vector2.new(0.5, PHOTO.foot)
						box.Size = UDim2.fromScale(PHOTO.wide, PHOTO.wide * PHOTO.aspect)
						photo.Image = c.photo or ""
						shadow.Visible = false
					end
					if shownId ~= nil and shownId ~= c.id and not Motion.calm() then
						box.Position = home + UDim2.fromOffset(if touch then ROLL_IN.touch else ROLL_IN.pc, 0)
						Motion.play(box, Theme.motion.panel, { Position = home })
					else
						box.Position = home
					end
					shownId = c.id
				end,
				destroy = function()
					box:Destroy()
				end,
			}
		end,
		paint = function() end,
		shown = function()
			-- On the car you are in; else the one picked last; else the first.
			local look = CarsScreen.look()
			page.blur, page.dim = look.blur, look.dim
			-- The menu opens on MY CARS.
			scope = "mine"
			filter = "all"
			local cur = shell.hooks.current()
			if cur then
				selected = cur
			elseif selected == "" or not mine(selected) then
				local first = inScope()[1]
				selected = if first then first.id else ""
			end
		end,
	}
	for _, name in { "Cars", "PassVip", "Cash", "Rentals" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if shell.showing() == "cars" then
				-- A car bought leaves the dealership's list for MY CARS'.
				if name == "Cars" or name == "Rentals" then
					shell.fill()
				end
				shell.refresh()
			end
		end)
	end
	-- The dealership's LAYOUT chip, tapped on the list here: on to the
	-- showroom, with the car picked.
	player:GetAttributeChangedSignal("DealerLook"):Connect(function()
		if shell.showing() == "cars" and scope == "dealer" and player:GetAttribute("DealerLook") ~= "list" then
			local go = shell.hooks.dealer
			if go and go(if selected ~= "" then selected else nil) then
				scope = "mine"
			end
		end
	end)
	-- The screen's LAYOUT chip (or the attribute set by hand) names another
	-- look: its backdrop, and the screen built again.
	player:GetAttributeChangedSignal("CarsLook"):Connect(function()
		local look = CarsScreen.look()
		page.blur, page.dim = look.blur, look.dim
		if shell.showing() == "cars" then
			shell.relayout()
		end
	end)
	return page
end

return Cars
