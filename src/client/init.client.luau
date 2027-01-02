--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = ReplicatedStorage:WaitForChild("Remotes") :: Folder
local driveStart = remotes:WaitForChild("DriveStart") :: RemoteEvent
local driveStop = remotes:WaitForChild("DriveStop") :: RemoteEvent
local reloadRemote = remotes:WaitForChild("ReloadConfig") :: RemoteEvent
local submitSlide = remotes:WaitForChild("SubmitSlide") :: RemoteEvent
local slideResult = remotes:WaitForChild("SlideResult") :: RemoteEvent
local loaded = remotes:WaitForChild("Loaded") :: RemoteEvent
local ConfigLoader = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ConfigLoader"))
local ExitSpot = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ExitSpot"))
local Capsize = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Capsize"))
local DriveChoices = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DriveChoices"))
-- The loading screen is moving while this runs, and all of it at once stood
-- it still (0.75 s on a fast machine, far more on a phone): a frame between
-- the heavy ones, where there was work enough since the last. Nothing here
-- may count on sharing a frame with the rest.
local breathed = os.clock()
local function breathe()
	if os.clock() - breathed > 0.05 then
		task.wait()
		breathed = os.clock()
	end
end
breathe()
local VehicleController = require(script.VehicleController)
breathe()
local Input = require(script.Input)
local DebugPanel = require(script.DebugPanel)
local Hud = require(script.Hud)
-- The driving HUD and the phone controls (layout D; STYLE or U cycles its finish).
local HudLab = require(script.HudLab)
HudLab.start()
local ScoreController = require(script.ScoreController)
local WorldLights = require(script.WorldLights)
local FarDunes = require(script.FarDunes)
local Riyadh = require(script.Riyadh)
breathe()
local SpawnMenu = require(script.SpawnMenu)
breathe()
local Menu = require(script:WaitForChild("Menu"))
local StoreBubble = require(script:WaitForChild("StoreBubble"))
local Welcome = require(script:WaitForChild("Welcome"))
local ChatTags = require(script:WaitForChild("ChatTags"))
local TopBar = require(script.TopBar)
local CameraViews = require(script.CameraViews)
local CarBodies = require(script.CarBodies)
local CarLights = require(script.CarLights)
local CarPlates = require(script.CarPlates)
local WheelVisuals = require(script.WheelVisuals)
local SteeringWheels = require(script.SteeringWheels)
local DashGauges = require(script.DashGauges)
local LoadCover = require(script.LoadCover)
local Sky = require(script.Sky)
local EngineAudio = require(script.EngineAudio)
local ExhaustPops = require(script.ExhaustPops)
local NearbyCars = require(script.NearbyCars)
local CarShade = require(script.CarShade)
local DriftStyle = require(script.DriftStyle)
local KitCar = require(script.KitCar)
local KitPad = require(script.KitPad)
local KitCamera = require(script.KitCamera)
local DriveMenu = require(script.DriveMenu)
local PaintLook = require(script.PaintLook)
local PearlChip = require(script.PearlChip)
local AdminPanel = require(script.AdminPanel)
local LightSlider = require(script.LightSlider)
local LoadingPreview = require(script.LoadingPreview)
local PearlShell = require(script.PearlShell)
local TireSmoke = require(script.TireSmoke)
breathe()
local GarageView = require(script.Garage.GarageView)
local GaragePanel = require(script.Garage.GaragePanel)
local Dealer = require(script.Dealer)
local PackShow = require(script.PackShow)
local AheadPlan = require(script.AheadPlan)
local FirstLoad = require(script.FirstLoad)
local TouchControls = require(script.TouchControls)

print("[Hajwala] client boot")
-- A phone plays in landscape only (the owner, 2026-10-14: "when i startup
-- the game it should automatically lock the screen to landscape").
-- StarterGui's ScreenOrientation (default.project.json) is the default for
-- every PlayerGui; it is set here as well, for one made before that
-- property reached it. LandscapeSensor: either way up, never portrait.
Players.LocalPlayer:WaitForChild("PlayerGui").ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
-- What a player meets first, fetched behind the loading screen; then what the
-- menus need, a little at a time.
FirstLoad.start(function()
	LoadCover.whenReady(AheadPlan.start)
end)
-- Roblox's thumbstick is drawn over any gui of ours, the loading screen too.
TouchControls.hide("loading")
LoadCover.whenLifted(function()
	TouchControls.show("loading")
	-- The server has held the far scenery back for this.
	loaded:FireServer()
end)
-- Lamp lights follow the camera whether or not the player is driving. They
-- read WorldSettings once, and that folder only exists after the build.
LoadCover.whenReady(WorldLights.start)
breathe()
-- Every car's body is built here, and every car not driven by this client
-- gets its wheel travel here.
CarBodies.start()
CarLights.start()
CarPlates.start()
-- Exhaust pops: EngineAudio decides when (a fast lift, the throttle back on,
-- an upshift or limiter pop); ExhaustPops plays the burst in the exhaust
-- style with its sounds and flames and sends it on, so every player sees
-- the same burst; everyone else's come as the server relays them.
EngineAudio.onLift = function(model: Model, rev: number)
	ExhaustPops.lift(model, rev)
end
EngineAudio.onCut = function(model: Model)
	ExhaustPops.cut(model)
end
EngineAudio.onSingle = function(model: Model)
	ExhaustPops.single(model)
end
-- A lift mid-drift: the style's flutter (feathering flutters the flames).
EngineAudio.onFlutter = function(model: Model)
	ExhaustPops.flutter(model)
end
ExhaustPops.start(remotes)
NearbyCars.start()
CarShade.start()
-- Drift styles: the Settings tab picks one per drivetrain; in Studio O and
-- Shift+O cycle them.
DriftStyle.start()
PaintLook.start()
-- Pearl's variations, while the owner chooses one.
PearlChip.start()
-- The owner's admin panel (only for players the server marks Admin).
task.spawn(AdminPanel.start)
-- The LIGHT slider beside it, between the game's light and the realistic one.
task.spawn(LightSlider.start)
task.spawn(LoadingPreview.start)
PearlShell.start()
WheelVisuals.localCar = VehicleController.currentCar
WheelVisuals.start()
SteeringWheels.start()
-- Tyre smoke: the car this client drives sends its levels through this
-- remote; every other car's smoke comes from the levels its driver sent.
TireSmoke.setRemotes(remotes)
TireSmoke.start(VehicleController.currentCar)
ScoreController.onSpin = function(bonus: number, spins: number)
	Hud.flashSpin(bonus, spins)
end
ScoreController.submit = function(points: number)
	submitSlide:FireServer(points)
end
slideResult.OnClientEvent:Connect(function(points: number, cash: number)
	Hud.flashResult(points, cash)
end)
VehicleController.onState = function(state, dt)
	local car = VehicleController.currentCar()
	local chassis = car and car.PrimaryPart
	local cfg = ConfigLoader.current()
	local capsized = chassis ~= nil
		and Capsize.lying(
			chassis,
			cfg.scoring.capsizeTiltDeg,
			cfg.scoring.capsizeGroundM / cfg.units.metersPerStud,
			Players.LocalPlayer.Character
		)
	-- (Our own cars do not score: DriveChoices.scoreOwnCars.)
	if DriveChoices.scoreOwnCars then
		ScoreController.step(state, dt, capsized)
	end
	Hud.update(state, ScoreController.state)
	DebugPanel.update(state)
	DashGauges.update(VehicleController.currentCar(), state)
end
VehicleController.onReload = function()
	local cfg, err = ConfigLoader.reload()
	if err then
		warn("[Hajwala] config reload failed:", err)
	else
		print("[Hajwala] config reloaded")
	end
	VehicleController.setConfig(cfg)
	reloadRemote:FireServer()
end
driveStart.OnClientEvent:Connect(function(carArg: Model?, carName: string?)
	-- A car the server built a moment ago can arrive after this event, in
	-- which case the instance comes through as nil: wait for it by name.
	local car = carArg
	if not car and type(carName) == "string" then
		local folder = workspace:WaitForChild("Cars", 10)
		local found = folder and folder:WaitForChild(carName, 10)
		car = if found and found:IsA("Model") then found else nil
	end
	if not car then
		warn("[Hajwala] DriveStart for a car that never arrived")
		return
	end
	VehicleController.start(car, remotes)
	local id = car:GetAttribute("CarId")
	SpawnMenu.setCurrent(if type(id) == "string" then id else nil)
	-- The top row's driving tabs (EXIT; CAMERA and STYLE on a desktop).
	TopBar.setDriving(true)
end)
-- Stepping out: our own character is ours to move (the server's move alone
-- lost to it, and the owner landed under the car, 2026-09-27), so once the
-- seat has let go, stand beside the driver's door (ExitSpot).
local function standBeside(car: Model)
	local character = game:GetService("Players").LocalPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum then
		return
	end
	local deadline = os.clock() + 1
	while hum.SeatPart and os.clock() < deadline do
		task.wait()
	end
	if hum.SeatPart or not car.Parent then
		return
	end
	local cfg = ConfigLoader.current()
	local spot = ExitSpot.cframe(car, cfg.spawn.exitGapM, cfg.spawn.exitLiftM, cfg.units.metersPerStud)
	if spot then
		character:PivotTo(spot)
	end
end

driveStop.OnClientEvent:Connect(function()
	local car = VehicleController.currentCar()
	VehicleController.stop()
	DashGauges.detach()
	ScoreController.clear()
	Hud.hide()
	DebugPanel.hide()
	TopBar.setDriving(false)
	if car then
		task.spawn(standBeside, car)
	end
end)

-- The time of day this player picked (Settings tab), before the menu that
-- shows it.
Sky.start(remotes)
-- Players start on foot; the spawn menu opens and puts them in a car.
SpawnMenu.start(remotes)
-- The top bar, right of Roblox's buttons: STORE (the store's pages: TODAY,
-- PLATES, CASE, PASSES), GARAGE (the car menu) and SETTINGS always; the
-- camera's views and EXIT while driving (DRIFT too on a phone, the drift
-- mode switch; STYLE on a desktop with an older HUD version on); a page's
-- button closes it when it is the one up. RESET left the
-- row (2026-10-13). A desktop's tabs wear their keys (M, F, V, U) and the
-- CARS button went (desktop-ui, 2026-10-14).
TopBar.start({
	store = function()
		SpawnMenu.toggleTab("store")
	end,
	garage = function()
		SpawnMenu.toggleTab("cars")
	end,
	-- Straight to the garage with the car being driven, as CUSTOMIZE in the
	-- car menu goes; LEAVE puts you back in it.
	customize = function()
		GarageView.visit()
	end,
	-- The same pulse as E: the car controller sends ExitCar on its next step.
	exit = function()
		Input.pulse("exit")
	end,
	view = CameraViews.cycle,
	style = HudLab.cycle,
	settings = function()
		SpawnMenu.toggleTab("settings")
	end,
	-- DRIVE: the menu of the three drives (Shared.DriveChoices).
	drive = DriveMenu.toggle,
	-- DEALERSHIP's tile: the showroom, as MY CARS' DEALERSHIP opens it
	-- (Dealer.open, the + card's way). With nothing left for sale it cannot
	-- open: MY CARS instead, where that shows.
	dealer = function()
		if not Dealer.open(nil) then
			SpawnMenu.openTab("cars")
		end
	end,
})
KitCar.start()
-- The garage and the dealership from the kit car: the server parks the
-- car of ours it wears and builds the kit car again after (GarageView
-- .setKit, server GarageService).
GarageView.setKit({
	current = KitCar.currentId,
	seated = function()
		local character = Players.LocalPlayer.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.SeatPart ~= nil and hum.SeatPart.Name == "DriveSeat"
	end,
	park = KitPad.park,
	zoom = KitCamera.zoomTo,
})
-- The kit car is what a spawn seats the player in (server KitCar
-- .seatFirst), with no DriveStart: the car menu is told which car it is.
KitCar.onEnter = function(carId: string?)
	SpawnMenu.setCurrent(carId)
end
-- The drive menu's TUNE opens Settings on its DRIVING sheet, at that drive
-- (UI/Screens/SettingsDeck reads the attribute as it is built: the drive's
-- id and the clock, good for two seconds).
DriveMenu.onTune = function(c)
	Players.LocalPlayer:SetAttribute("SettingsSheet", `{c.id}@{os.clock()}`)
	SpawnMenu.openTab("settings")
end
DriveMenu.start()
-- The daily case's bubble: it sticks out of the top row's STORE button
-- while today's free case is unopened; a tap opens the store. It took over
-- from the pop-outs at the screen's left edge (2026-12-11), as they had from
-- the daily case's pill (2026-11-05). Then chat's VIP tag and the case's
-- Legendary line.
StoreBubble.start(function(tab: string)
	SpawnMenu.openTab(tab)
end, function(): boolean
	-- Not over the menu, nor over a new player's welcome.
	return Menu.isOpen() or Welcome.isOpen()
end)
ChatTags.start(remotes)
-- Walking into the garage opens the customisation view; the lift bay's
-- raised car is built once the garage is here.
GarageView.start()
-- The panel down the view's left side: preview, buy with a confirm, equip.
GaragePanel.start(remotes)
PackShow.start(remotes)
Dealer.start(remotes)
-- All there is to run is running: the loading screen may lift.
LoadCover.mark("client")
-- The horizon, cut on this machine: after everything a player can press (it
-- was begun in the middle of it until the owner's "the loading screen is
-- taking a while", 2027-01-02). It has what is left of the screen's time and
-- a new player's car pick, which covers the world.
do
	local left = 2
	for _, build in { FarDunes.start, Riyadh.start } do
		task.spawn(function()
			pcall(build)
			left -= 1
			if left == 0 then
				LoadCover.mark("horizon")
			end
		end)
	end
end
