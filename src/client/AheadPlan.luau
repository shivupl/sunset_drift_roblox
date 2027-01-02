--!strict
-- What client Ahead loads before it is asked for, in which order, and what
-- the menus' opening makes ready to draw at once.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))
local PreloadConfig = require(Shared:WaitForChild("PreloadConfig"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Shop = require(Shared:WaitForChild("Shop"))
local ModShow = require(Shared:WaitForChild("ModShow"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))

local Client = script.Parent
local Ahead = require(Client:WaitForChild("Ahead"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local Dealer = require(Client:WaitForChild("Dealer"))
local Menu = require(Client:WaitForChild("Menu"))
local Packs = require(Client:WaitForChild("Menu"):WaitForChild("Packs"))
local GarageInterior = require(Client:WaitForChild("Garage"):WaitForChild("GarageInterior"))
local ModsPlay = require(Client:WaitForChild("Garage"):WaitForChild("ModsPlay"))
local Make = require(Client:WaitForChild("UI"):WaitForChild("Make"))
local OwnCar = require(Client:WaitForChild("UI"):WaitForChild("OwnCar"))
local CaseFace = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("CaseFace"))
local ClassMark = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("ClassMark"))

local player = Players.LocalPlayer

local AheadPlan = {}

local function themePictures(id: string): { string }
	return Ahead.imagesIn(GarageThemes.themes[id])
end

local function packRooms(): { string }
	local out: { string } = {}
	for _, id in ShopConfig.packOrder do
		for _, image in themePictures(GarageConfig.packs.rooms[id]) do
			table.insert(out, image)
		end
	end
	return out
end

local function dealerRoom(): { string }
	local out = themePictures(GarageThemes.dealer(player:GetAttribute(GarageThemes.DEALER_ATTRIBUTE)))
	table.insert(out, GarageInterior.CAR_SHADOW)
	return out
end

local function painted(): { string }
	local out: { string } = {}
	for _, id in Dealer.order() do
		local art = Make.painted[id]
		if art then
			table.insert(out, art.image)
			table.insert(out, art.shadow)
		end
	end
	return out
end

local function driving(): boolean
	local character = player.Character
	local root = character and character.PrimaryPart
	return root ~= nil and root.AssemblyLinearVelocity.Magnitude > PreloadConfig.stillSpeed
end

-- The pictures of the player's own cars on MY CARS, before they are asked for
-- (the owner, 2027-01-02: "when i click the other boxes it goes back to showing
-- the other images": each was made when its card was first seen, a second or two
-- a car). `on`: asked before each car, may wait, false to stop.
local function ownPictures(on: () -> boolean)
	for _, id in Dealer.order() do
		if Shop.ownsCar(string.split(tostring(player:GetAttribute("Cars") or ""), ","), id) then
			if not on() then
				return
			end
			OwnCar.ahead(id)
		end
	end
end

local function plan(): { Ahead.Job }
	local out: { Ahead.Job } = {
		-- (One small sheet, on every menu that shows a rarity.)
		Ahead.pictures("rarity marks", function(): { string }
			return { ClassMark.SHEET }
		end),
		-- The car menu, then the store's first page: what is a tap away from
		-- the spawn (the owner, 2027-01-02: "spawn area, car menu ... and then
		-- some of the shop"). They came after the packs' rooms and cars.
		Ahead.pictures("painted cars", painted),
		Ahead.pictures("store packs", Packs.pictures),
		{
			id = "store banner",
			run = function()
				Ahead.keep(Packs.banner())
			end,
		},
		-- (The daily case's reel: one tap from the store's first page.)
		Ahead.pictures("case cards", CaseFace.pictures),
		Ahead.pictures("pack rooms", packRooms),
		Ahead.pictures("dealer room", dealerRoom),
	}
	for _, id in ShopConfig.packOrder do
		local pack = ShopConfig.packs[id]
		table.insert(out, Ahead.car(pack.car))
		table.insert(out, {
			id = `tips {id}`,
			run = function()
				CarCosmetics.fetchTips(pack.look.exhaust)
			end,
		})
	end
	-- What the mods show in its showroom puts on it (Garage/ModsPlay).
	for _, id in ShopConfig.packOrder do
		local pack = ShopConfig.packs[id]
		if ModShow.of(id) then
			table.insert(out, {
				id = `mods {id}`,
				run = function()
					if not Ahead.short() then
						BodyBuilder.fetchIds(ModsPlay.meshes(id, pack.car, Shop.packLook(pack) :: any))
					end
				end,
			})
		end
	end
	for _, job in out do
		job.first = true
	end
	-- (Not sooner: with the world still being built round you one frame was 6.6 s.)
	table.insert(out, {
		id = "own pictures",
		spare = true,
		run = function(go)
			ownPictures(function(): boolean
				-- Building a car takes a frame too long now and then (188 ms in
				-- Studio): not while you drive.
				while driving() or not go() do
					task.wait(0.1)
				end
				return true
			end)
		end,
	})
	local order = Dealer.order()
	local first = Dealer.first()
	if first then
		table.insert(out, Ahead.car(first))
	end
	-- The player's own next (the garage opens on them), then the rest of the
	-- rail in its order.
	local own = string.split(tostring(player:GetAttribute("Cars") or ""), ",")
	for _, id in order do
		if table.find(own, id) then
			table.insert(out, Ahead.car(id))
		end
	end
	for _, id in order do
		table.insert(out, Ahead.car(id, true))
	end
	return out
end

------------------------------------------------------------------------
-- A menu is up: what is one tap from it.
------------------------------------------------------------------------

local group: string? = nil
local drawnAt: { [string]: number } = {}

local function hint(now: string?)
	if now == group then
		return
	end
	group = now
	if now ~= "store" and now ~= "cars" then
		-- Not at once: the tap that closed the menu may be on its way to the
		-- very place these are for.
		task.delay(PreloadConfig.holdSeconds, function()
			if group == nil then
				Ahead.letGo()
			end
		end)
		return
	end
	-- The menu's own opening first.
	task.wait(PreloadConfig.hintSeconds)
	if group ~= now then
		return
	end
	Ahead.streamGarage()
	local cars: { string } = {}
	if now == "store" then
		local images = packRooms()
		table.move(Packs.cards(), 1, #Packs.cards(), #images + 1, images)
		Ahead.hold(images)
		for _, id in ShopConfig.packOrder do
			table.insert(cars, ShopConfig.packs[id].car)
		end
	else
		Ahead.hold(dealerRoom())
		-- (Those bought since, and those the strip has not come to yet.)
		if not Ahead.short() then
			task.spawn(ownPictures, function(): boolean
				return group == now
			end)
		end
		local first = Dealer.first()
		if first then
			cars[1] = first
		end
	end
	for _, id in cars do
		if os.clock() - (drawnAt[id] or -math.huge) > PreloadConfig.warmAgainSeconds then
			drawnAt[id] = os.clock()
			Ahead.warm(id, nil, function(): boolean
				return group == now
			end)
		end
	end
end

function AheadPlan.start()
	-- Studio: the game with none of this, to compare (tick AheadOff on
	-- ReplicatedStorage in Edit, before Play).
	if RunService:IsStudio() and ReplicatedStorage:GetAttribute("AheadOff") == true then
		return
	end
	Ahead.plan(plan())
	Ahead.start()
	Menu.watchPage(function(id: string?)
		hint(Menu.group(id))
	end)
end

return AheadPlan
