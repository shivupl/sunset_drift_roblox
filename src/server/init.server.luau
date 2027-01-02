--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared.ConfigLoader)
local DriveChoices = require(Shared.DriveChoices)
local VehicleSim = require(Shared.VehicleSim)
local MeshPost = require(script.MeshPost)
local World = require(script.World)
local Remotes = require(script.Remotes)
local CarSpawner = require(script.CarSpawner)
local ScoreService = require(script.ScoreService)
local CarControls = require(script.CarControls)
local KitCar = require(script.KitCar)
local PlateService = require(script.PlateService)
local SkyService = require(script.SkyService)
local CosmeticsService = require(script.CosmeticsService)
local GarageService = require(script.GarageService)
local ShopService = require(script.ShopService)
local CaseService = require(script.CaseService)
local Economy = require(script.Economy)
local Rentals = require(script.Rentals)
local AdminService = require(script.AdminService)

print("[Hajwala] server boot")
MeshPost.stow()
local config = ConfigLoader.current()
-- Remotes before the world: the build takes tens of seconds and the player who
-- started this server is already in it, with a client that boots nothing (no
-- HUD, no menu) until the Remotes folder exists. WorldReady tells that client
-- when the build is done and a car can actually be spawned.
ReplicatedStorage:SetAttribute("WorldReady", false)
local remotes = Remotes.create()
MeshPost.start(remotes.PearlMesh)
remotes.Loaded.OnServerEvent:Connect(World.letGo)
local world = World.build()
local road = world.road
CarSpawner.setSimFactory(function(model: Model, cfg: ConfigLoader.Config): CarSpawner.Sim
	-- VehicleSim.Sim is a metatable type; cast to the spawner's structural Sim interface.
	return (VehicleSim.new(model, cfg) :: any) :: CarSpawner.Sim
end)
-- A car of ours is scored only where DriveChoices.scoreOwnCars says so;
-- taking one still ends whatever run the player had.
CarSpawner.driverChanged = function(player: Player, model: Model?)
	ScoreService.setDriving(player, if DriveChoices.scoreOwnCars then model else nil)
end
CarSpawner.configChanged = ScoreService.setConfig
-- Before ScoreService.start, which starts Economy: plates hook its profile loads.
PlateService.start(remotes)
-- After PlateService (it chains onto the onLoaded hook PlateService sets),
-- and like it before ScoreService.start so no profile load is missed.
CosmeticsService.start(remotes)
-- Monetization (2026-11-05): the store and the daily case, also before the
-- profiles load (ShopService chains onto onLoaded for the passes). Cars cost
-- cash: the spawner asks the profile.
ShopService.start(remotes)
CaseService.start(remotes)
-- The owner's admin panel: give cash, cars and items (AdminConfig).
AdminService.start(remotes)
CarSpawner.canDrive = Economy.ownsCar
-- Owned, rented or on a test drive (the dealership, 2026-12-10).
Rentals.start()
ScoreService.start(config, remotes)
CarSpawner.start(config, road, remotes)
CarControls.kitDriven = function(player: Player): Model?
	return if KitCar.driving(player) then CarSpawner.carOf(player) else nil
end
CarControls.start(remotes)
-- The kit cars (drive-test, 2026-12-12): real A-Chassis cars on the blue KIT
-- tab. Off where the place has no kit.
KitCar.onDriving = function(player: Player, part: BasePart, on: boolean)
	if on then
		ScoreService.setDrivingPart(player, part)
	else
		ScoreService.stopPart(player, part)
	end
end
KitCar.start()
SkyService.start(remotes)
GarageService.start(remotes)
ReplicatedStorage:SetAttribute("WorldReady", true)
print("[Hajwala] ready")
