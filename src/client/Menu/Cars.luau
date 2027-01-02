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
-- (and rent) and, last in the strip, a + card that opens the DEALERSHIP
-- (client Dealer, UI/Screens/DealerLot: the cars you do not own, with BUY,
-- RENT and TEST DRIVE). The dealership was once this same screen with the
-- other list; that list went with the dealership's other layouts on
-- 2026-12-10 ("get rid of the old layouts for the dealership, keep only
-- this new one").
--
-- A car's picture here is the car itself as you have it now, paint, wheels
-- and mods (UI/OwnCar, 2026-12-28), on the cards and on the turntable. Until
-- that can be drawn it is its painting (Make.painted: the game's own car
-- painted in the concept's style, with its own painted shadow); a car without one shows the older photo (the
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
local OwnCar = require(UI:WaitForChild("OwnCar"))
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
-- Your own car there (UI/OwnCar; the owner, 2026-12-28: "for the right side
-- pannel for my cars try to visually imrpove the car previews there"): its box,
-- of the room's width and height, how far down the room its foot is, and the
-- light on the ground it stands on, of the room. ("make them a bit smaller and
-- move them down a tiny bit", the same day: 0.88 of the size, 0.05 lower.)
local OWN = { wide = 0.985, high = 0.88, foot = 1.05, floor = Color3.fromRGB(196, 104, 116), floorW = 1.14, floorH = 0.37, floorY = 0.98, sheer = 0.35 }
-- On a phone's ribbon the car stands over the bar, as its painting did: its box
-- is of the room's width both ways (`high` too), not of the bar's height, which
-- left it 66 points wide in a room of 173 (the owner, 2027-01-02: "keep the
-- origional phone layout but just add the new car previews ... the car previews
-- look horrible on phone").
local OWN_TOUCH = { wide = 0.96, high = 0.44, foot = 1.06, floorW = 1.0, floorH = 0.13, floorY = 0.98 }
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

-- The starters are everyone's; the rest are bought at the dealership. What
-- is owned comes from the Cars attribute the server sets; the server checks
-- again before it spawns anything.
function Cars.new(shell: Page.Shell, _remotes: Folder?): Page.Page
	local player = Players.LocalPlayer
	local filter = "all"
	local query = ""
	local selected = ""
	local favs: { [string]: boolean } = {}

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

	-- The cars on MY CARS: yours to drive.
	local function inScope(): { Car }
		local out: { Car } = {}
		for _, c in list() do
			if mine(c.id) then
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

	-- The + card: the dealership takes the screen and closes the menu as it
	-- opens.
	local function toDealer()
		local go = shell.hooks.dealer
		if not (go and go(nil)) then
			shell.sound("error")
			shell.toast("The dealer is unavailable right now", "error")
		end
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

	-- The car picked, while it is yours (a rental can run out under it:
	-- then the first of yours).
	local function picked(): Car?
		if mine(selected) then
			return find(selected)
		end
		return inScope()[1]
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
		-- The world behind (UI/Screens/Cars' backdrop): the game, dusk-tinted.
		blur = CarsScreen.backdrop.blur,
		dim = CarsScreen.backdrop.dim,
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
			return nil
		end,
		title = function()
			return "cars.mine"
		end,
		back = function()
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
						ownCar = c.id,
						-- No drive chip (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
					})
				end
			end
			-- Last on MY CARS, whatever the filter: the way to the cars for
			-- sale (none once every car is owned).
			if anyForSale() then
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
				toDealer()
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
			return {
				name = if c then c.name else "",
				rare = false,
				action = if c == nil then "none" elseif busy then "wait" else "drive",
				price = 0,
				label = if busy then "…" elseif now then "RESPAWN" else "DRIVE",
			}
		end,
		action = function()
			local c = picked()
			if not c then
				return
			end
			if not shell.hooks.busy() then
				shell.hooks.spawn(c.id)
			end
		end,
		subject = function()
			local c = picked()
			if c then
				-- The name alone, no drive chip (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere").
				return c.name, ""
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
			-- (Both roll in with `roll`: the painting's box and, in its
			-- place once drawn, your own car's.)
			local roll = Make.frame(frame, "Roll")
			roll.Size = UDim2.fromScale(1, 1)
			local floor = Make.image(roll, "Floor", Make.art.spot, OWN.floor, OWN.sheer)
			floor.AnchorPoint = Vector2.new(0.5, 0.5)
			floor.Position = UDim2.fromScale(0.5, OWN.floorY)
			floor.Size = UDim2.fromScale(OWN.floorW, OWN.floorH)
			floor.Visible = false -- your own car's: the painting has its own shadow
			local own = Make.frame(roll, "Own")
			own.AnchorPoint = Vector2.new(0.5, 1)
			own.Position = UDim2.fromScale(0.5, OWN.foot)
			own.Size = UDim2.fromScale(OWN.wide, OWN.high)
			if touch then
				floor.SizeConstraint = Enum.SizeConstraint.RelativeXX
				floor.Position = UDim2.fromScale(0.5, OWN_TOUCH.floorY)
				floor.Size = UDim2.fromScale(OWN_TOUCH.floorW, OWN_TOUCH.floorH)
				own.SizeConstraint = Enum.SizeConstraint.RelativeXX
				own.Position = UDim2.fromScale(0.5, OWN_TOUCH.foot)
				own.Size = UDim2.fromScale(OWN_TOUCH.wide, OWN_TOUCH.high)
			end
			local box = Make.frame(roll, "Car")
			box.Position = home
			box.SizeConstraint = Enum.SizeConstraint.RelativeXX
			local shadow = Make.image(box, "Shadow", "")
			local photo = Make.image(box, "Photo", "")
			photo.ScaleType = Enum.ScaleType.Fit
			photo.Size = UDim2.fromScale(1, 1)
			photo.ZIndex = 2
			local shownId: string? = nil
			return {
				refresh = function()
					local c = picked()
					roll.Visible = c ~= nil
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
						roll.Position = UDim2.fromOffset(if touch then ROLL_IN.touch else ROLL_IN.pc, 0)
						Motion.play(roll, Theme.motion.panel, { Position = UDim2.new() })
					else
						roll.Position = UDim2.new()
					end
					shownId = c.id
					OwnCar.draw(own, c.id, function(on: boolean)
						box.Visible, floor.Visible = not on, on
					end, if touch then "phone" else "page")
				end,
				destroy = function()
					roll:Destroy()
				end,
			}
		end,
		paint = function() end,
		shown = function()
			-- On the car you are in; else the one picked last; else the first.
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
				-- A car bought or rented joins MY CARS; a rental run out leaves.
				if name == "Cars" or name == "Rentals" then
					shell.fill()
				end
				shell.refresh()
			end
		end)
	end
	-- The attribute set by hand ("stage": the menu before the overhaul's):
	-- the screen built again.
	for _, attribute in { "CarsLook" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if shell.showing() == "cars" then
				shell.relayout()
			end
		end)
	end
	return page
end

return Cars
