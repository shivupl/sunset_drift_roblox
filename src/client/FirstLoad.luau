--!strict
-- What is fetched behind the loading screen: the few things a player meets in
-- their first minute, all at once and as fast as the connection goes, as
-- nothing is being played yet. Everything after that is client Ahead's, a
-- little at a time.
--
--   pictures  what the first screen draws: a new player's welcome (the road,
--             the three starters), or the cars painted in MY CARS
--   car       the meshes of the car about to be driven: the three starters
--             (any of them may be picked), or the player's own first few
--   place     the meshes and textures of the spawn itself
--
-- The screen does not wait for ever (ReplicatedFirst Loading, LoadingConfig):
-- what is late goes on loading behind the game.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local PreloadConfig = require(Shared:WaitForChild("PreloadConfig"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local LoadCover = require(script.Parent:WaitForChild("LoadCover"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))

local player = Players.LocalPlayer

local FirstLoad = {}

local function fetch(images: { string })
	local labels: { Instance } = {}
	for _, image in images do
		local label = Instance.new("ImageLabel")
		label.Image = image
		table.insert(labels, label)
	end
	ContentProvider:PreloadAsync(labels)
end

local function welcomePictures(): { string }
	local out = { Make.art.welcomeBgLeft, Make.art.welcomeBgRight }
	for _, car in Make.art.welcomeCars do
		table.insert(out, car.image)
		table.insert(out, car.shadow)
	end
	-- (The loading screen asked for these long ago: its own list, as this
	-- module is not there yet.)
	if RunService:IsStudio() then
		for _, image in out do
			if not LoadCover.early(image) then
				warn(`[FirstLoad] {image} is not in LoadingConfig.early`)
			end
		end
	end
	return out
end

-- The player's cars, the ones they have had longest last: the newest is the
-- likeliest to be driven.
local function ownCars(): { string }
	local own = string.split(tostring(player:GetAttribute("Cars") or ""), ",")
	local out: { string } = {}
	for i = #own, 1, -1 do
		if own[i] ~= "" and #out < PreloadConfig.firstCars then
			table.insert(out, own[i])
		end
	end
	return out
end

-- Every step on its own thread, marked as it comes; `after` once all have.
function FirstLoad.start(after: () -> ())
	local left = 3
	local function step(id: string, run: () -> ())
		task.spawn(function()
			local ok, err: any = pcall(function()
				run()
			end)
			if not ok then
				warn(`[FirstLoad] {id}: {err}`)
			end
			LoadCover.mark(id)
			left -= 1
			if left == 0 then
				after()
			end
		end)
	end
	local function profile(): boolean
		local waited = 0
		while player:GetAttribute("ProfileReady") ~= true and waited < PreloadConfig.profileSeconds do
			waited += task.wait()
		end
		return player:GetAttribute("Starter") == ""
	end
	step("pictures", function()
		if profile() then
			fetch(welcomePictures())
			return
		end
		local images: { string } = {}
		for _, id in ownCars() do
			local art = Make.painted[id]
			if art then
				table.insert(images, art.image)
				table.insert(images, art.shadow)
			end
		end
		fetch(images)
	end)
	step("car", function()
		local cars: { string } = if profile() then ShopConfig.starters else ownCars()
		local pending = #cars
		for _, id in cars do
			task.spawn(function()
				pcall(function()
					BodyBuilder.preload(ConfigLoader.entry(id), PreloadConfig.viewMeshSeconds)
				end)
				pending -= 1
			end)
		end
		while pending > 0 do
			task.wait()
		end
	end)
	step("place", function()
		while ReplicatedStorage:GetAttribute("WorldReady") == false do
			task.wait()
		end
		local world = Workspace:WaitForChild("World", 10)
		local roots: { Instance } = {}
		for _, name in PreloadConfig.firstPlaces do
			local folder = world and world:FindFirstChild(name)
			if folder then
				table.insert(roots, folder)
			end
		end
		ContentProvider:PreloadAsync(roots)
	end)
end

return FirstLoad
