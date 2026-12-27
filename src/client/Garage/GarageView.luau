--!strict
-- The garage's customisation view. Asked by the owner on 2026-09-28:
-- "Crossing the threshold switches to the customisation view: camera moves
-- onto the car on a turntable, panel comes up, character control drops
-- away. Leaving returns them to their character outside." The design is
-- docs/superpowers/specs/2026-09-28-garage-design.md sections 1 to 3; the
-- numbers are GarageConfig.
--
-- On foot, walking in through the open door (the character's root in
-- DoorZone's box, 2 m either side of the door line) fades to asphalt950, drops the controls,
-- hides the character, suspends the world lamp pool and lights the display
-- bay with the view's own four lights, builds the preview car on the
-- turntable and puts the camera on one fixed framing. The turntable turns
-- slowly; a drag outside any UI spins it. LEAVE (button, Esc, gamepad B)
-- reverses all of it and stands the character at ExitSpot, facing out.
--
-- The cars shown here (the preview and the raised car in the lift bay) are
-- client-only models with no physics: a minimal rig that satisfies
-- VehicleRig.handles, with BodyBuilder's body mounted on it (staticCar
-- below). Why not clone the player's spawned car: there may be none (a
-- player can walk in before spawning), the panel's MY CARS swaps to cars
-- the player is not driving, and the lift car is never anyone's; one path
-- serves all three. The rig costs a handful of invisible instances.
--
-- Driving in (garage round 2 §3, the owner on 2026-09-28: "also add the
-- ability to not only walk in but drive a car in as well"): seated as the
-- driver of your own car, the chassis's centre in DoorZone's box, at any
-- speed (2026-10-14), fades out and asks the server
-- (GarageAction "driveIn", server/GarageService), which unseats the player
-- and parks the car on the drive-out spot facing out; the view then opens
-- with that car. Leaving after a drive-in asks for "driveOut", which seats
-- the player back in the car there, ready to drive away; if that fails (the
-- car was replaced or taken) they stand at ExitSpot as after a walk-in.
-- Closing the view any other way (died, respawned, seated elsewhere) sends
-- "release", so the parked car's prompt comes back.
--
-- The panel is the GaragePanel's (Task 7); this module only offers the
-- hooks below and a fallback LEAVE button the panel can hide.
--
-- Shots (garage-polish, 2026-10-05; GarageConfig.shots): the panel asks
-- for the shot of the category or sub-tab showing (focus). The full shot
-- is the framing above, the turntable turning; a close shot turns the car
-- to show the camera one side, holds it, and brings the camera in toward a
-- point on it (a wheel hub, the exhaust outlets, a point in the body's
-- box), the move eased over UITheme.motion.camera. A drag goes back out to
-- the full shot.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))
local PreloadConfig = require(Shared:WaitForChild("PreloadConfig"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarLamps = require(Shared:WaitForChild("CarLamps"))
local CarPlateMounts = require(Shared:WaitForChild("CarPlateMounts"))
local UITheme = require(Shared:WaitForChild("UITheme"))
local SkyConfig = require(Shared:WaitForChild("SkyConfig"))
local Client = script.Parent.Parent
local Ahead = require(Client:WaitForChild("Ahead"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local CarKit = require(Client:WaitForChild("CarKit"))
local CarPlates = require(Client:WaitForChild("CarPlates"))
local UIKit = require(Client:WaitForChild("UIKit"))
local WorldLights = require(Client:WaitForChild("WorldLights"))
local Sky = require(Client:WaitForChild("Sky"))
local VehicleController = require(Client:WaitForChild("VehicleController"))
local FreeLook = require(Client:WaitForChild("FreeLook"))
local CameraViews = require(Client:WaitForChild("CameraViews"))
local GarageInterior = require(script.Parent:WaitForChild("GarageInterior"))
local DealerLight = require(script.Parent:WaitForChild("DealerLight"))
local PartShot = require(script.Parent:WaitForChild("PartShot"))

local GarageView = {}

-- Hooks for the panel. onEnter fires once the preview is on the turntable,
-- before the fade lifts; onLeave once the player stands outside again.
GarageView.onEnter = nil :: ((carId: string, preview: Model) -> ())?
GarageView.onLeave = nil :: (() -> ())?
-- The same two for the dealership (the view opened with `visit(id,
-- "dealer")`): its own screen takes the place of the panel.
GarageView.onDealerEnter = nil :: ((carId: string, preview: Model) -> ())?
GarageView.onDealerLeave = nil :: (() -> ())?
-- The same for a pack's showroom (client PackShow).
GarageView.onPackEnter = nil :: ((carId: string, preview: Model) -> ())?
GarageView.onPackLeave = nil :: (() -> ())?

local player = Players.LocalPlayer

local RENDER_STEP = "GarageView"
local LEAVE_ACTION = "GarageLeave"
local PREVIEW_NAME = "GaragePreview"
local LIFT_CAR_NAME = "GarageLiftCar"
local LIGHTS_NAME = "GarageViewLights"
local NO_PREVIEW_TEXT = "The garage couldn't show this car. Try again in a moment."
local FIND_INTERVAL = 1 -- seconds between looks for the garage while it is not here

type Garage = {
	folder: Folder,
	turntable: BasePart,
	viewFrame: CFrame, -- the turntable's top centre, -Z into the garage
	door: BasePart,
	exit: BasePart,
}

type Preview = {
	model: Model,
	carId: string,
	pivot: CFrame, -- the chassis relative to the turntable frame, before the spin
	centreY: number, -- studs above the turntable top of the car's middle
	radius: number, -- studs, half the body's bounding diagonal
	handles: VehicleRig.Handles,
	lo: Vector3, -- the body's box in car space (studs, from the body mount)
	hi: Vector3,
	-- The soft shadow under it (GarageInterior.shadow), moved with the spin.
	shadow: BasePart,
}

local state: "outside" | "entering" | "inside" | "leaving" = "outside"
-- What the view is open as: the garage, or the dealership (the showroom in
-- place of the player's look, a car not owned, UI/Screens/DealerLot in place
-- of the panel), or a pack's showroom ("pack", client PackShow: a pack's car
-- in `packRoom`). `wantMode` is what the next entering will be (visit sets it;
-- walking or driving in is always the garage).
export type Mode = "garage" | "dealer" | "pack"
-- A pack's room (a GarageThemes look), set before its visit (setPackRoom).
local packRoom: string? = nil
local mode: Mode = "garage"
local wantMode: Mode = "garage"
local garage: Garage? = nil
local preview: Preview? = nil
local lightsFolder: Folder? = nil
local plateHome: CFrame? = nil -- the turntable plate's CFrame before any spin
local savedFov: number? = nil
-- The view was opened by driving in: leaving asks to be seated again.
local drivenIn = false
local connections: { RBXScriptConnection } = {}

-- The spin, radians about the turntable's axis.
local angle = 0
local dragging: InputObject? = nil
local dragX = 0
local dragVel = 0 -- rad/s, smoothed, while dragging
local lastMove = 0
local releaseVel = 0
local releaseAt = -math.huge
local lastDrag = -math.huge
-- The garage's own turning (GarageConfig.turn): where the car is on its way to
-- face, radians as `angle`; how high the eye has been dragged, radians over
-- the level (nil: the framing's own height); where the press began, and
-- whether it has moved far enough to be a drag.
local goalAngle = 0
local tilt: number? = nil
local pressAt = Vector2.zero
local dragLive = false
-- The side the full framing holds the car at in place of the idle spin
-- (GarageView.setStill; the pins frame, GarageConfig.pins.faceDeg); nil: it
-- spins.
local stillDeg: number? = nil
-- How much further back than the full shot's fit the eye stands, for a
-- layout that leaves the car less room (GarageConfig.layoutFraming).
local framing = 1
-- How far short of a wall the eye stops, metres (cameraCFrame).
local WALL_CLEAR = 0.5
-- The shot showing (GarageConfig.shots, or GarageConfig.FULL), and the
-- move into it: the camera and lens when it began, and when. onArrive runs
-- once the move is done and the turntable is at the shot's angle; a drag,
-- a car switch, another focus or leaving drops it uncalled.
local shot = GarageConfig.FULL
local moveFrom: CFrame? = nil
local fovFrom = GarageConfig.fovDeg
local moveAt = -math.huge
local onArrive: (() -> ())? = nil
-- The camera as last placed, where the next move starts from.
local lastCam: CFrame? = nil
local lastFov = GarageConfig.fovDeg
-- Bumped by every headlight flash, so a newer one takes over.
local flashToken = 0

-- The framing's sideways offset (fraction of the screen width), eased.
-- openOffset: where the car sits with the panel open, the panel's layout's
-- (GaragePanel, GarageConfig.layoutOffset).
local panelOpen = true
local openOffset = GarageConfig.screenOffset
-- How far up the screen the car's middle sits while the panel is open (a
-- fraction of its height; GarageConfig.layoutLift, GarageView.setPanelLift).
local openLift = 0
local offsetFrom, offsetTo, offsetAt = 0, 0, -math.huge

local gui: ScreenGui? = nil
local fadeFrame: Frame? = nil
local leaveButton: TextButton? = nil
local leaveButtonWanted = true

local function mps(): number
	return ConfigLoader.current().units.metersPerStud
end

------------------------------------------------------------------------
-- The garage's parts.
------------------------------------------------------------------------

local lastGarage: Garage? = nil
local function findGarage(): Garage?
	local g = garage
	if g and g.folder.Parent and g.turntable.Parent and g.door.Parent and g.exit.Parent then
		return g
	end
	local last = garage or lastGarage
	garage = nil
	local world = Workspace:FindFirstChild("World")
	local folder = world and world:FindFirstChild("Garage")
	if not folder or not folder:IsA("Folder") or folder:GetAttribute("GarageRoot") ~= true then
		return nil
	end
	local turntable = folder:FindFirstChild("Turntable")
	local door = folder:FindFirstChild("DoorZone")
	local exit = folder:FindFirstChild("ExitSpot")
	local frame = if turntable then turntable:GetAttribute("ViewFrame") else nil
	if not (turntable and turntable:IsA("BasePart") and door and door:IsA("BasePart") and exit and exit:IsA("BasePart")) then
		return nil
	end
	if typeof(frame) ~= "CFrame" then
		return nil
	end
	-- The same garage streamed out and back: the same record with its new
	-- parts, because GarageInterior builds in the record it was given. (A new
	-- one each time left it with the old frame, and after a drive to the city
	-- a pack's place was built on the ground, 260 m under its car.)
	if last and last.folder == folder then
		last.turntable, last.door, last.exit = turntable, door, exit
		garage, lastGarage = last, last
		return last
	end
	local made: Garage = { folder = folder, turntable = turntable, viewFrame = frame, door = door, exit = exit }
	garage, lastGarage = made, made
	return made
end

------------------------------------------------------------------------
-- A car with no physics: a minimal rig for BodyBuilder.mount.
------------------------------------------------------------------------

local function inert(p: BasePart)
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
end

-- A client-only car standing with its car-space origin (the ground under
-- the middle, RIG_SPEC) at `at`, nose along at's LookVector. The rig holds
-- only what VehicleRig.handles asks for, all inert: an anchored chassis the
-- body is welded to, the hubs where the wheels rest, and a disabled seat,
-- prompt and actuators. Nothing here simulates.
local function staticCar(carId: string, name: string, at: CFrame, parent: Instance, seconds: number?): Model
	local cfg = ConfigLoader.forCar(carId)
	local entry = ConfigLoader.entry(carId)
	local s = cfg.units.metersPerStud
	local size = cfg.body.bodySize
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute(VehicleRig.CAR_ID_ATTRIBUTE, carId)
	local rig = Instance.new("Model")
	rig.Name = VehicleRig.RIG
	rig.Parent = model

	local mountM = VehicleRig.bodyMountM(cfg)
	local chassis = Instance.new("Part")
	chassis.Name = VehicleRig.CHASSIS
	chassis.Size = Vector3.new(size[3], size[2], size[1]) / s
	inert(chassis)
	chassis.Anchored = true
	chassis.CFrame = at * CFrame.new(-mountM / s)
	chassis.Parent = rig
	model.PrimaryPart = chassis

	local bodyMount = Instance.new("Attachment")
	bodyMount.Name = VehicleRig.BODY_MOUNT
	bodyMount.Position = mountM / s
	bodyMount.Parent = chassis

	for _, w in VehicleRig.WHEELS do
		local ray = Instance.new("Attachment")
		ray.Name = VehicleRig.rayOriginName(w.name)
		ray.Position = VehicleRig.rayOriginM(cfg, w) / s
		ray.Parent = chassis
		-- The wheel at rest on the ground: the car-space wheel centre.
		local hubOffset = CFrame.new((mountM + VehicleRig.wheelCentreCarM(cfg, w)) / s)
		local hub = Instance.new("Part")
		hub.Name = VehicleRig.hubName(w.name)
		hub.Size = Vector3.one * 0.4
		inert(hub)
		hub.CFrame = chassis.CFrame * hubOffset
		hub.Parent = rig
		local wheelMount = Instance.new("Attachment")
		wheelMount.Name = VehicleRig.WHEEL_MOUNT
		wheelMount.Parent = hub
		local weld = Instance.new("Weld")
		weld.Name = VehicleRig.WHEEL_WELD
		weld.Part0 = chassis
		weld.Part1 = hub
		weld.C0 = hubOffset
		weld.Parent = hub
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = VehicleRig.SEAT
	seat.Size = Vector3.one
	inert(seat)
	seat.Disabled = true
	seat.CFrame = chassis.CFrame
	seat.Parent = rig
	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = seat

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = VehicleRig.PROMPT
	prompt.Enabled = false
	prompt.Parent = chassis
	local force = Instance.new("VectorForce")
	force.Name = VehicleRig.FORCE
	force.Enabled = false
	force.Parent = chassis
	local torque = Instance.new("Torque")
	torque.Name = VehicleRig.TORQUE
	torque.Enabled = false
	torque.Parent = chassis

	model.Parent = parent
	BodyBuilder.mount(model, cfg, entry, seconds)
	return model
end

-- The body's bounding box in car space (studs, origin at the body mount):
-- its centre and half its diagonal. The body only: the rig's invisible
-- boxes would widen it.
local function bodyBox(model: Model): (Vector3, number, Vector3, Vector3)
	local handles = VehicleRig.handles(model)
	local frame = handles.bodyMount.WorldCFrame
	local lo = Vector3.one * math.huge
	local hi = -lo
	local body = handles.body
	if body then
		for _, part in body:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 then
				local rel = frame:ToObjectSpace(part.CFrame)
				local h = part.Size / 2
				local r = rel.Rotation
				-- The part's box turned into car space: |R| * half size.
				local ext = Vector3.new(
					math.abs(r.XVector.X) * h.X + math.abs(r.YVector.X) * h.Y + math.abs(r.ZVector.X) * h.Z,
					math.abs(r.XVector.Y) * h.X + math.abs(r.YVector.Y) * h.Y + math.abs(r.ZVector.Y) * h.Z,
					math.abs(r.XVector.Z) * h.X + math.abs(r.YVector.Z) * h.Y + math.abs(r.ZVector.Z) * h.Z
				)
				lo = lo:Min(rel.Position - ext)
				hi = hi:Max(rel.Position + ext)
			end
		end
	end
	if lo.X > hi.X then
		-- No visible piece: a box the size of the rig's chassis.
		local half = handles.chassis.Size / 2
		return Vector3.zero, half.Magnitude, -half, half
	end
	return (lo + hi) / 2, (hi - lo).Magnitude / 2, lo, hi
end

------------------------------------------------------------------------
-- Which car, with which look and plate.
------------------------------------------------------------------------

local function myCar(): Model?
	local cars = Workspace:FindFirstChild("Cars")
	if not cars then
		return nil
	end
	for _, m in cars:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("OwnerUserId") == player.UserId then
			return m
		end
	end
	return nil
end

local function currentCarId(): string
	local car = myCar()
	local id = car and car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	return ConfigLoader.resolveCarId(if type(id) == "string" then id else nil)
end

-- The saved look for this car as the server last sent it: the spawned car's
-- own Look when it is this car, else the profile's Looks.
local function savedLook(carId: string): CarLook.Look
	local car = myCar()
	if car and car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) == carId then
		return CarLook.decode(car:GetAttribute(CarLook.ATTRIBUTE))
	end
	local raw = player:GetAttribute("Looks")
	if type(raw) ~= "string" then
		return {}
	end
	local ok, looks = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(looks) ~= "table" then
		return {}
	end
	-- The server already dropped anything not owned.
	return CarLook.clean(looks[carId], function(_: string): boolean
		return true
	end)
end

-- The plate this car would carry (PlateService.plateFor, read from the
-- replicated attributes).
local function plateFor(carId: string): string?
	local car = myCar()
	if car and car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) == carId then
		local p = car:GetAttribute("Plate")
		return if type(p) == "string" then p else nil
	end
	local chosen = savedLook(carId).plate
	local owned = player:GetAttribute("Plates")
	if type(chosen) == "string" and type(owned) == "string" and table.find(string.split(owned, ","), chosen) then
		return chosen
	end
	local equipped = player:GetAttribute("PlateEquipped")
	if type(equipped) == "string" and equipped ~= "" then
		return equipped
	end
	local default = player:GetAttribute("PlateDefault")
	return if type(default) == "string" then default else nil
end

------------------------------------------------------------------------
-- The preview on the turntable.
------------------------------------------------------------------------

-- Bumped by every buildPreview and by every preview taken down.
-- CarCosmetics.apply can yield (building a tip style's mesh), so two quick
-- MY CARS taps could both build; only the latest may become the preview, and
-- an older one that finishes after it (or after the view has closed) is
-- thrown away (garage round 3 final review M4: it stayed on the turntable,
-- holding its tip template, until the player left).
local previewBuild = 0

local function destroyPreview()
	previewBuild += 1
	local p = preview
	preview = nil
	onArrive = nil
	if p then
		p.model:Destroy()
	end
end

-- `covered`: nobody sees the turntable (under a visit's black), so there is
-- nothing to keep up meanwhile.
local function buildPreview(g: Garage, carId: string, covered: boolean?): Preview?
	previewBuild += 1
	local build = previewBuild
	-- With the view up, the car on the turntable stays until the next one can
	-- be drawn whole (2026-12-23: it went at the tap, and the new one came in
	-- a piece at a time over a second or two).
	if state == "inside" and not covered then
		Ahead.busy(true)
		local ok, err = pcall(Ahead.warm :: (...any) -> any, carId, nil, function(): boolean
			return build == previewBuild
		end)
		Ahead.busy(false)
		if not ok then
			warn(`[GarageView] warming {carId}: {err}`)
		end
		if build ~= previewBuild then
			return preview
		end
	end
	destroyPreview()
	build = previewBuild
	local model: Model? = nil
	local ok, err = pcall(function()
		local m = staticCar(carId, PREVIEW_NAME, g.viewFrame, g.folder, PreloadConfig.viewMeshSeconds)
		model = m
		if GarageConfig.previewLampsOn then
			m:SetAttribute(CarLamps.HEAD, true)
		end
		CarLamps.build(m)
		local look = savedLook(carId)
		CarKit.fetch(m, carId, look)
		CarCosmetics.apply(m, look, carId)
		local mounts = CarPlateMounts.cars[carId]
		if mounts then
			m:SetAttribute("Plate", plateFor(carId))
			CarPlates.place(m, mounts)
		end
	end)
	local m = model
	if build ~= previewBuild then
		-- A newer preview was asked for while this one was being built.
		if m then
			m:Destroy()
		end
		return preview
	end
	if not ok or not m then
		warn(`[GarageView] preview for {carId} failed: {err}`)
		if m then
			m:Destroy()
		end
		return nil
	end
	local centre, radius, lo, hi = bodyBox(m)
	-- The chassis relative to the turntable frame: turned so the nose faces
	-- the door (car -Z along the frame's +Z), the body's middle on the axis.
	local mountM = VehicleRig.bodyMountM(ConfigLoader.forCar(carId))
	local pivot = CFrame.Angles(0, math.pi, 0) * CFrame.new(-centre.X, 0, -centre.Z) * CFrame.new(-mountM / mps())
	local footprint = Vector2.new(hi.X - lo.X, hi.Z - lo.Z) * mps()
	local p: Preview = {
		model = m,
		carId = carId,
		pivot = pivot,
		centreY = centre.Y,
		radius = radius,
		handles = VehicleRig.handles(m),
		lo = lo,
		hi = hi,
		shadow = GarageInterior.shadow(m, footprint),
	}
	preview = p
	-- The shot's lamps on the new car (the tail shot's brake lights).
	local sh = GarageConfig.shots[shot]
	m:SetAttribute(CarLamps.BRAKE, sh ~= nil and sh.brake == true)
	CarLamps.apply(m)
	return p
end

------------------------------------------------------------------------
-- The view's lights: the interior look's (GarageThemes, GarageInterior).
------------------------------------------------------------------------

-- The view lights' brightness factor under the player's sky option (see
-- GarageConfig.aimHeightM's note): the same exposure on the car whichever sky.
local function exposureScale(): number
	if GarageInterior.ownsExposure() then
		return 1
	end
	local base = SkyConfig.resolve(nil).exposureCompensation
	local chosen = SkyConfig.resolve(Sky.current()).exposureCompensation
	return 2 ^ (base - chosen)
end

local function scaleLights()
	local folder = lightsFolder
	if not folder then
		return
	end
	local k = exposureScale()
	for _, light in folder:GetDescendants() do
		local base = light:GetAttribute("BaseBrightness")
		if light:IsA("Light") and type(base) == "number" then
			light.Brightness = base * k
		end
	end
end

local function makeLights(g: Garage)
	local old = lightsFolder
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = LIGHTS_NAME
	local s = mps()
	local aimDefault = g.viewFrame * Vector3.new(0, GarageConfig.aimHeightM / s, 0)
	for _, def in GarageInterior.lights() do
		local aim = if def.aimM then g.viewFrame * (def.aimM / s) else aimDefault
		local anchor = Instance.new("Part")
		anchor.Name = def.type
		local face = (def.sizeM or 0.2) / s
		anchor.Size = Vector3.new(face, face, 0.2)
		inert(anchor)
		anchor.Anchored = true
		local at = g.viewFrame * (def.positionM / s)
		anchor.CFrame = CFrame.lookAt(at, aim)
		local light: Light
		if def.type == "SpotLight" then
			local l = Instance.new("SpotLight")
			l.Face = Enum.NormalId.Front
			l.Angle = def.angleDeg
			light = l
		elseif def.type == "SurfaceLight" then
			local l = Instance.new("SurfaceLight")
			l.Face = Enum.NormalId.Front
			l.Angle = def.angleDeg
			light = l
		else
			light = Instance.new("PointLight")
		end
		light:SetAttribute("BaseBrightness", def.brightness)
		light.Brightness = def.brightness
		light.Color = def.color
		light.Shadows = def.shadows == true
		-- Range is capped at 60 studs by the engine.
		;(light :: any).Range = math.min(def.rangeM / s, 60)
		light.Parent = anchor
		anchor.Parent = folder
	end
	folder.Parent = g.folder
	lightsFolder = folder
	scaleLights()
end

------------------------------------------------------------------------
-- The interior's painted-on light per sky option.
------------------------------------------------------------------------

-- Strong tables, not weak-keyed: an Instance held only as a weak key can
-- lose its entry while the Instance lives on (measured 2026-09-28: the
-- night glow never applied). Entries go when their Instance leaves.
local bakedBuilt: { [SurfaceGui]: number } = {}

local function bakedGlow(): number
	-- The interior look dims it while the view is open (GarageThemes
	-- bakedGlowView), so the look's own lights do the lighting.
	return (GarageConfig.bakedGlow[Sky.current()] or 1) * GarageInterior.bakedScale()
end

local function applyBaked(g: SurfaceGui, glow: number)
	local built = bakedBuilt[g]
	if built == nil then
		local host = g.Adornee or g.Parent
		if g.LightInfluence >= 1 or (host and GarageConfig.bakedGlowSkip[host.Name]) then
			return
		end
		built = g.LightInfluence
		bakedBuilt[g] = built
		g.Destroying:Once(function()
			bakedBuilt[g] = nil
		end)
	end
	assert(built)
	g.LightInfluence = 1 - (1 - built) * glow
end

local watchedBaked: Folder? = nil
local function watchBaked(folder: Folder)
	if watchedBaked == folder then
		return
	end
	watchedBaked = folder
	local glow = bakedGlow()
	for _, d in folder:GetDescendants() do
		if d:IsA("SurfaceGui") then
			applyBaked(d, glow)
		end
	end
	-- Parts streaming in later.
	folder.DescendantAdded:Connect(function(d)
		if d:IsA("SurfaceGui") then
			applyBaked(d, bakedGlow())
		end
	end)
end

local function reapplyBaked()
	local glow = bakedGlow()
	for g in bakedBuilt do
		if g.Parent then
			applyBaked(g, glow)
		end
	end
end

------------------------------------------------------------------------
-- The character.
------------------------------------------------------------------------

local function characterParts(): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return character, hum, if root and root:IsA("BasePart") then root else nil
end

-- The character's visible pieces, collected once on entering; each frame
-- only re-hides a piece something else has shown again.
local hiddenParts: { any } = {} -- BaseParts and Decals

local function setHidden(hidden: boolean)
	if hidden then
		local character = player.Character
		if not character then
			return
		end
		table.clear(hiddenParts)
		for _, d in character:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				table.insert(hiddenParts, d)
				d.LocalTransparencyModifier = 1
			end
		end
	else
		for _, d in hiddenParts do
			d.LocalTransparencyModifier = 0
		end
		table.clear(hiddenParts)
	end
end

-- The shell's parts the view hides (GarageConfig.viewHides): the roof
-- beams behind the cash.
local hiddenShell: { BasePart } = {}

local function setShellHidden(hidden: boolean)
	for _, p in hiddenShell do
		p.LocalTransparencyModifier = 0
	end
	table.clear(hiddenShell)
	local g = garage
	if not hidden or not g then
		return
	end
	for _, d in g.folder:GetDescendants() do
		if d:IsA("BasePart") and table.find(GarageConfig.viewHides, d.Name) then
			d.LocalTransparencyModifier = 1
			table.insert(hiddenShell, d)
		end
	end
end

local function keepHidden()
	for _, d in hiddenParts do
		if d.LocalTransparencyModifier ~= 1 then
			d.LocalTransparencyModifier = 1
		end
	end
end

-- The PlayerModule's controls, by the documented route
-- (PlayerScripts.PlayerModule:GetControls()), looked up without waiting:
-- in the Studio session of 2026-09-28 PlayerScripts held no PlayerModule,
-- and a WaitForChild there hung the fade on black. Requiring the copy under
-- StarterPlayer instead would make a second, separate ControlModule (and
-- its Enable could build a second set of touch controls), so it is not
-- used. The character's root is anchored on this client as well, which
-- drops control whether or not the module was found.
local function controlModule(): any
	local ok, module = pcall(function(): any
		local scripts = player:FindFirstChild("PlayerScripts")
		local classic = scripts and scripts:FindFirstChild("PlayerModule")
		if classic and classic:IsA("ModuleScript") then
			return ((require :: any)(classic)):GetControls()
		end
		return nil
	end)
	return if ok then module else nil
end

local anchoredRoot: BasePart? = nil

local function setControls(enabled: boolean)
	local ctl = controlModule()
	if ctl then
		pcall(function()
			if enabled then
				ctl:Enable()
			else
				ctl:Disable()
			end
		end)
	end
	if enabled then
		local root = anchoredRoot
		anchoredRoot = nil
		if root then
			root.Anchored = false
		end
	else
		local _, _, root = characterParts()
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
			root.Anchored = true
			anchoredRoot = root
		end
	end
end

------------------------------------------------------------------------
-- The screen: fade and the fallback LEAVE button.
------------------------------------------------------------------------

local function ensureGui(): (ScreenGui, Frame)
	local g, f = gui, fadeFrame
	if g and f and g.Parent then
		return g, f
	end
	local screen = Instance.new("ScreenGui")
	screen.Name = "GarageView"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.DisplayOrder = 50 -- over the panel, so the fade covers it too
	local fade = Instance.new("Frame")
	fade.Name = "Fade"
	UIKit.edgeToEdge(fade, screen)
	fade.BorderSizePixel = 0
	fade.BackgroundColor3 = UITheme.color.asphalt950
	fade.BackgroundTransparency = 1
	fade.Visible = false
	fade.ZIndex = 10
	fade.Parent = screen
	local touch = UIKit.isTouch()
	local button = UIKit.button(screen, "LEAVE", "secondary", touch)
	-- Bottom right: the top corners belong to the Roblox top bar, and the
	-- panel docks on the left.
	button.AnchorPoint = Vector2.new(1, 1)
	local inset = UITheme.px(UITheme.space.xl, touch)
	button.Position = UDim2.new(1, -inset, 1, -inset)
	button.Visible = false
	button.Activated:Connect(function()
		GarageView.leave()
	end)
	screen.Parent = player:WaitForChild("PlayerGui")
	gui, fadeFrame, leaveButton = screen, fade, button
	return screen, fade
end

-- A short line of text at the foot of the screen, gone after a moment.
local function notice(text: string)
	local screen = ensureGui()
	local touch = UIKit.isTouch()
	local box = Instance.new("Frame")
	box.Name = "Notice"
	box.AnchorPoint = Vector2.new(0.5, 1)
	box.Position = UDim2.new(0.5, 0, 1, -UITheme.px(UITheme.space.xxxl, touch) * 2)
	box.AutomaticSize = Enum.AutomaticSize.XY
	box.BackgroundColor3 = UITheme.color.asphalt900
	box.BackgroundTransparency = UITheme.alpha.panel
	box.BorderSizePixel = 0
	box.ZIndex = 20 -- over the fade
	UIKit.corner(box, "md")
	UIKit.pad(box, "md")
	local label = UIKit.text(box, text, "body", "paint", touch, false)
	label.ZIndex = 21
	box.Parent = screen
	task.delay(GarageConfig.noticeSeconds, function()
		box:Destroy()
	end)
end

-- The kit car (Hajwala) is the car the player drives; the car of ours it
-- wears is what the garage and the dealership take. The server does the
-- whole change (GarageService: the kit car goes, the car of ours is parked
-- with nobody in it; on the way out a kit car is built from it again and
-- the player seated in that), so the player is never moved through the car
-- of ours (hajwala-main, 2026-12-15; before, this client asked for its own
-- car back, waited to be seated in it, and asked for the kit car again
-- after: the owner, "why does it transfer me in and out of the other car",
-- and "why can i now not enter the custom garage OR the dealership in
-- hajwala car"). Client KitCar hands these in (it cannot be required from
-- here: its top row requires the menus).
-- `park`: the kit car's lever on as it is handed over; `zoom`: its
-- camera's distance (GarageConfig.exitView).
export type KitHooks = { current: () -> string?, seated: () -> boolean, park: (() -> ())?, zoom: ((z: number) -> ())? }
local kit: KitHooks? = nil
local kitBack = false -- this visit was made from the kit car
-- A visit made from the road in the car (the top row's TUNE, the car
-- menu's CUSTOMIZE): the car and its look as it began. Left with both as
-- they were, the car goes back to where it was; with a change it comes
-- out of the garage (the owner, 2026-12-17; server GarageService
-- "driveBack").
local cameAfar: string? = nil
-- Something was fitted this visit (GaragePanel's EQUIP says so). The look's
-- attributes come from the server a moment after the tap, so BACK pressed
-- right after EQUIP still read the old look and sent the car back to the
-- road (found in the pre-merge check, 2026-12-18). Fitting the first part
-- again counts as a change too.
local fitted = false
function GarageView.carChanged()
	fitted = true
end
local function lookNow(): string
	local car = myCar()
	local id = car and car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	return `{id}|{player:GetAttribute("Looks")}|{player:GetAttribute("PlateEquipped")}`
end
local KIT_WAIT_S = 8 -- how long to wait to be seated in the kit car again

-- A visit is under way (going in, inside or coming out).
function GarageView.busy(): boolean
	return state ~= "outside"
end

function GarageView.setKit(hooks: KitHooks)
	kit = hooks
end

local function fade(to: number, seconds: number?)
	local _, f = ensureGui()
	-- There already (a second ask under the same black): no wait.
	if math.abs(f.BackgroundTransparency - to) < 0.01 then
		f.Visible = to < 1
		return
	end
	f.Visible = true
	local info = if seconds then TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) else TweenInfo.new(GarageConfig.fadeSeconds, Enum.EasingStyle.Quad)
	local t = TweenService:Create(f, info, { BackgroundTransparency = to })
	t:Play()
	t.Completed:Wait()
	f.Visible = to < 1
end

------------------------------------------------------------------------
-- Framing and the spin, every frame while in the view.
------------------------------------------------------------------------

local function currentOffset(now: number): number
	local info = UITheme.motion.panel
	local a = math.clamp((now - offsetAt) / info.Time, 0, 1)
	return offsetFrom + (offsetTo - offsetFrom) * TweenService:GetValue(a, info.EasingStyle, info.EasingDirection)
end

-- The full framing's lens: GarageConfig.fovDeg, or wider where a wall
-- stopped the eye short of the framing's distance (cameraCFrame).
local fullFov = GarageConfig.fovDeg

local function cameraCFrame(g: Garage, p: Preview?, now: number): CFrame
	local cam = Workspace.CurrentCamera
	local s = mps()
	local tanV = math.tan(math.rad(GarageConfig.fovDeg / 2))
	local radius = if p then p.radius else 2.5 / s
	local centreY = if p then p.centreY else GarageConfig.aimHeightM / s
	-- Far enough that the body's bounding sphere, with the margin, fits
	-- the vertical field of view; every car fits whatever its size.
	local d = radius * GarageConfig.framingMargin * framing / tanV
	local eyeY = GarageConfig.eyeHeightM / s
	local dy = eyeY - centreY
	local flat = math.sqrt(math.max(d * d - dy * dy, 0))
	local up = tilt
	if up and mode == "garage" then
		-- Dragged up or down: round the car's middle, no nearer.
		eyeY, flat = centreY + d * math.sin(up), d * math.cos(up)
	end
	-- Round from the nose (toward the door, +Z) to the car's right, which
	-- faces -X of the frame while the nose faces the door.
	local yaw = math.rad(GarageInterior.yawDeg())
	local eye = g.viewFrame * Vector3.new(-math.sin(yaw) * flat, eyeY, math.cos(yaw) * flat)
	local centre = g.viewFrame * Vector3.new(0, centreY, 0)
	-- Stood further back than the fit (a layout's framing over 1), the eye
	-- stops short of a wall between it and the car: the dealership's PC
	-- layouts at 1.2 put it inside the showroom's Pier behind a Krown Vik
	-- Fleet, and the screen showed only the wall's blur (2026-12-16).
	if framing > 1 then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = if p then { p.model } else {}
		local toEye = eye - centre
		local hit = Workspace:Raycast(centre, toEye.Unit * (toEye.Magnitude + WALL_CLEAR / s), params)
		if hit then
			local far = toEye.Magnitude
			eye = centre + toEye.Unit * math.max(hit.Distance - WALL_CLEAR / s, 0)
			-- And the lens widens by as much, so the car is drawn as small
			-- as the framing asks (a PC garage layout tried 2026-12-17,
			-- SHOWCASE, at 1.49 stopped at 1.27's distance and the turning
			-- car passed under its column and its panel; a narrow window
			-- can ask as far, GarageConfig.layoutFitW).
			local near = (eye - centre).Magnitude
			if near > 0 and near < far then
				tanV *= far / near
			end
		end
	end
	fullFov = math.deg(2 * math.atan(tanV))
	local cf = CFrame.lookAt(eye, centre)
	-- Turn the camera left (not slide it: the bay is 13 m wide and a slide
	-- put the eye through the side wall, measured 2026-09-28) so the car's
	-- middle sits `offset` of the screen width right of centre, where the
	-- panel on the left does not cover it.
	local vp = if cam then cam.ViewportSize else Vector2.new(16, 9)
	local tanH = tanV * vp.X / math.max(vp.Y, 1)
	local tip = if panelOpen then -math.atan(openLift * 2 * tanV) else 0
	return cf * CFrame.Angles(0, math.atan(currentOffset(now) * 2 * tanH), 0) * CFrame.Angles(tip, 0, 0)
end

-- Where a close shot looks, in the world: the middle of its part, the named
-- hub, the exhaust outlets' middle, or its point in the body's box.
local function aimPoint(p: Preview, sh: GarageConfig.Shot, part: Vector3?): Vector3
	if part then
		return p.handles.bodyMount.WorldCFrame * (part * VehicleRig.scaleOf(ConfigLoader.entry(p.carId)) / mps())
	end
	if sh.aim == "hub" and sh.hub then
		local hub = p.handles.hubs[sh.hub]
		if hub and hub.part.Parent then
			return hub.part.Position
		end
	elseif sh.aim == "outlets" then
		local outlets = CarCosmetics.outlets(p.model)
		if #outlets > 0 then
			local sum = Vector3.zero
			for _, a in outlets do
				sum += a.WorldPosition
			end
			return sum / #outlets
		end
	end
	local lo, hi = p.lo, p.hi
	local c, half = (lo + hi) / 2, (hi - lo) / 2
	-- Car space: +X the car's right, -Z its nose.
	local at = Vector3.new(c.X + sh.box.x * half.X, lo.Y + sh.box.y * (hi.Y - lo.Y), c.Z - sh.box.z * half.Z)
	return p.handles.bodyMount.WorldCFrame * at
end

-- A close shot's camera: on the full framing's bearing, distanceM back
-- from the aim and eyeHeightM over the turntable, turned like the full
-- framing so the aim sits screenOffset right of centre.
-- `ahead`: radians the turntable has yet to turn; the aim is where the part
-- will be then, so the camera and the car set out for one place together.
local function closeCFrame(g: Garage, p: Preview, sh: GarageConfig.Shot, now: number, ahead: number?): CFrame
	local cam = Workspace.CurrentCamera
	local s = mps()
	local yaw = math.rad(GarageInterior.yawDeg())
	local bearing = g.viewFrame:VectorToWorldSpace(Vector3.new(-math.sin(yaw), 0, math.cos(yaw)))
	local tanV = math.tan(math.rad((sh.fovDeg or GarageConfig.fovDeg) / 2))
	local vp = if cam then cam.ViewportSize else Vector2.new(16, 9)
	local tanH = tanV * vp.X / math.max(vp.Y, 1)
	local box = PartShot.box(p.carId, sh)
	local part: Vector3?, away = nil, 0
	if box then
		part, away = PartShot.frame(box, sh, tanH, tanV)
	end
	local aim = aimPoint(p, sh, part)
	if ahead then
		aim = g.viewFrame * CFrame.Angles(0, ahead, 0) * g.viewFrame:PointToObjectSpace(aim)
	end
	local eye: Vector3
	if part then
		local up = math.rad(sh.upDeg or 0)
		eye = aim + (bearing * math.cos(up) + Vector3.yAxis * math.sin(up)) * away / s
	else
		local flat = aim + bearing * (sh.distanceM / s)
		eye = Vector3.new(flat.X, (g.viewFrame * Vector3.new(0, sh.eyeHeightM / s, 0)).Y, flat.Z)
	end
	local cf = CFrame.lookAt(eye, aim)
	local tip = if panelOpen then -math.atan(openLift * 2 * tanV) else 0
	return cf * CFrame.Angles(0, math.atan(currentOffset(now) * 2 * tanH), 0) * CFrame.Angles(tip, 0, 0)
end

-- The turntable angle that shows the camera a shot's side: angle 0 has the
-- nose to the door, with the camera yawDeg round toward the car's right.
local function shotAngle(sh: GarageConfig.Shot): number
	return math.rad(sh.faceDeg - GarageInterior.yawDeg())
end

-- A pack's place: its name, shown or not.
local function letters(on: boolean)
	local g = garage
	if not g then
		return
	end
	for _, d in g.folder:GetDescendants() do
		if d.Name == "StageLetters" then
			local face = d:FindFirstChildOfClass("SurfaceGui")
			if face then
				face.Enabled = on
			end
		end
	end
end

-- Switches the shot; the move starts from wherever the camera is.
local function setShot(key: string)
	if key == shot then
		return
	end
	local was = GarageConfig.shots[shot]
	shot = key
	moveFrom = lastCam
	fovFrom = lastFov
	moveAt = os.clock()
	local sh = GarageConfig.shots[key]
	if sh then
		tilt = nil -- (the full framing after it is at its own height)
	else
		-- Back to the full framing: spin again straight away, not after the
		-- drag pause.
		lastDrag = os.clock() - GarageConfig.resumeAfterSeconds
		releaseVel = 0
	end
	-- A pack's name stands right outside the car's windows: gone while the
	-- camera is in the cabin, back once it is out through the glass.
	if sh and sh.inside then
		letters(false)
	elseif was and was.inside then
		task.delay(UITheme.motion.camera.Time * 0.6, function()
			local now = GarageConfig.shots[shot]
			if not (now and now.inside) then
				letters(true)
			end
		end)
	end
	local p = preview
	if p and p.model.Parent then
		p.model:SetAttribute(CarLamps.BRAKE, sh ~= nil and sh.brake == true)
		CarLamps.apply(p.model)
	end
end

-- The shortest way round from one angle to another, radians.
local function wayRound(from: number, to: number): number
	return (to - from + math.pi) % (2 * math.pi) - math.pi
end

-- The garage's turntable, one frame on (GarageConfig.turn): `angle` eases to
-- `goalAngle`, `k` of the way. Whether it is there.
local function turn(sh: GarageConfig.Shot?, now: number, dt: number, k: number): boolean
	if sh then
		goalAngle = shotAngle(sh)
	elseif not dragging and now - lastDrag >= GarageConfig.resumeAfterSeconds then
		if stillDeg then
			-- The pins' pose: their labels need it.
			goalAngle = math.rad(stillDeg - GarageInterior.yawDeg())
		elseif GarageConfig.turn.idleSpin then
			goalAngle += math.rad(GarageConfig.spinDegPerSec) * dt
		end
	end
	angle += wayRound(angle, goalAngle) * k
	return math.abs(wayRound(angle, goalAngle)) < math.rad(GarageConfig.focus.arriveDeg)
end

local function step(dt: number)
	local g = garage
	if state ~= "inside" or not g or not g.folder.Parent then
		return
	end
	local now = os.clock()
	local sh = PartShot.on(if preview then preview.carId else nil, shot)
	local atAngle = true
	-- The garage's one ease; the dealership and the packs keep their own.
	local ease: number? = if mode == "garage" then 1 - math.exp(-dt / GarageConfig.turn.easeSeconds) else nil
	if ease then
		atAngle = turn(sh, now, dt, ease)
	elseif sh and not dragging then
		-- A close shot holds the car at its angle: the shortest way round,
		-- eased (exponential approach).
		local delta = (shotAngle(sh) - angle + math.pi) % (2 * math.pi) - math.pi
		angle += delta * (1 - math.exp(-dt / GarageConfig.focus.easeSeconds))
		atAngle = math.abs(delta) < math.rad(GarageConfig.focus.arriveDeg)
	elseif not dragging then
		local left = 1 - (now - releaseAt) / GarageConfig.inertiaSeconds
		if left > 0 then
			angle += releaseVel * left * dt
		end
		if now - lastDrag >= GarageConfig.resumeAfterSeconds then
			angle += math.rad(GarageConfig.spinDegPerSec) * dt
		end
	end
	angle %= 2 * math.pi
	local spin = CFrame.Angles(0, angle, 0)
	local home = plateHome
	if home then
		g.turntable.CFrame = g.viewFrame * spin * g.viewFrame:Inverse() * home
	end
	local p = preview
	if p and p.model.Parent then
		p.model:PivotTo(g.viewFrame * spin * p.pivot)
		-- Flat on the plate, a hair above it, centred on the axis (the body's
		-- middle is on it, buildPreview).
		p.shadow.CFrame = g.viewFrame * spin * CFrame.new(0, p.shadow.Size.Y / 2 + 0.01, 0)
		DealerLight.follow(p.model)
	end
	local cam = Workspace.CurrentCamera
	if cam then
		local want = if sh and p then closeCFrame(g, p, sh, now, if ease then wayRound(angle, goalAngle) else nil) else cameraCFrame(g, p, now)
		local wantFov = if sh then (sh.fovDeg or GarageConfig.fovDeg) else fullFov
		-- The move: from where the camera was to the shot's live framing
		-- (the aim follows the car as the turntable turns), eased.
		local info = UITheme.motion.camera
		local a = math.clamp((now - moveAt) / info.Time, 0, 1)
		local k = TweenService:GetValue(a, info.EasingStyle, info.EasingDirection)
		local from = moveFrom
		local cf = if from and k < 1 then from:Lerp(want, k) else want
		local fov = fovFrom + (wantFov - fovFrom) * k
		local there = a >= 1
		if ease then
			-- From where the camera is, not where the move began. (Nothing to
			-- come from as the garage opens: it is placed.)
			local was = lastCam
			cf = if was then was:Lerp(want, ease) else want
			fov = if was then lastFov + (wantFov - lastFov) * ease else wantFov
			there = (cf.Position - want.Position).Magnitude * mps() < GarageConfig.turn.arriveM
		end
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = fov
		cam.CFrame = cf
		lastCam, lastFov = cf, fov
		local done = onArrive
		if done and there and atAngle then
			onArrive = nil
			task.spawn(done)
		end
	end
	-- The default camera scripts may set it back while the character is
	-- close to the camera; keep it hidden.
	keepHidden()
end

------------------------------------------------------------------------
-- Dragging the turntable.
------------------------------------------------------------------------

-- True if a visible piece of UI (the panel, a button) is under the point.
local function overUi(pos: Vector3): boolean
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return false
	end
	for _, o in playerGui:GetGuiObjectsAtPosition(pos.X, pos.Y) do
		local screen = o:FindFirstAncestorOfClass("ScreenGui")
		-- PassThrough: drawn but not in the way, like the garage panel's
		-- shade fading out past the panel (garage-ui-overhaul).
		if o ~= fadeFrame and o.Visible and (screen == nil or screen.Enabled) and not o:GetAttribute("PassThrough") and (o:IsA("GuiButton") or o.BackgroundTransparency < 1) then
			return true
		end
	end
	return false
end

-- Whether a press there (an input's Position) would take hold of the car: no
-- button or panel in the way.
function GarageView.free(pos: Vector2): boolean
	return state == "inside" and not overUi(Vector3.new(pos.X, pos.Y, 0))
end

local function onInputBegan(input: InputObject, processed: boolean)
	if state ~= "inside" or processed or dragging then
		return
	end
	local t = input.UserInputType
	if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then
		return
	end
	if overUi(input.Position) then
		return
	end
	dragging = input
	if mode == "garage" then
		-- A tap until it has moved (onInputChanged).
		pressAt = Vector2.new(input.Position.X, input.Position.Y)
		dragLive = false
		return
	end
	-- Looking round: back out to the whole car.
	onArrive = nil
	setShot(GarageConfig.FULL)
	dragX = input.Position.X
	dragVel = 0
	lastMove = os.clock()
	releaseVel = 0
	lastDrag = os.clock()
end

local function onInputChanged(input: InputObject)
	local d = dragging
	if not d then
		return
	end
	local mouse = d.UserInputType == Enum.UserInputType.MouseButton1
	if (mouse and input.UserInputType ~= Enum.UserInputType.MouseMovement) or (not mouse and input ~= d) then
		return
	end
	local now = os.clock()
	if mode == "garage" then
		local T = GarageConfig.turn
		local at = Vector2.new(input.Position.X, input.Position.Y)
		local by = at - pressAt
		if not dragLive then
			if by.Magnitude < T.tapPx then
				return
			end
			-- Looking round: back out to the whole car, facing as it does now.
			dragLive = true
			onArrive = nil
			if shot ~= GarageConfig.FULL then
				goalAngle = angle
				setShot(GarageConfig.FULL)
			end
		end
		pressAt = at
		lastDrag = now
		goalAngle += math.rad(by.X * T.dragDegPerPixel)
		-- Down lifts the eye, as if the car were tipped by the finger.
		local p = preview
		local high = tilt
		if not high and p then
			local d = p.radius * GarageConfig.framingMargin * framing / math.tan(math.rad(GarageConfig.fovDeg / 2))
			high = math.asin(math.clamp((GarageConfig.eyeHeightM / mps() - p.centreY) / d, -1, 1))
		end
		if high then
			tilt = math.clamp(high + math.rad(by.Y * T.tiltDegPerPixel), math.rad(T.tiltMinDeg), math.rad(T.tiltMaxDeg))
		end
		return
	end
	local dx = input.Position.X - dragX
	dragX = input.Position.X
	local da = math.rad(dx * GarageConfig.dragDegPerPixel)
	angle += da
	local sample = da / math.max(now - lastMove, 1 / 240)
	dragVel = dragVel * 0.5 + sample * 0.5
	lastMove = now
	lastDrag = now
end

local function onInputEnded(input: InputObject)
	local d = dragging
	if not d or (input ~= d and input.UserInputType ~= d.UserInputType) then
		return
	end
	dragging = nil
	local now = os.clock()
	if mode == "garage" then
		-- (The car eases the rest of the way by itself.)
		if dragLive then
			lastDrag = now
		end
		return
	end
	-- Held still before letting go: no flick.
	local cap = math.rad(GarageConfig.maxFlickDegPerSec)
	releaseVel = if now - lastMove > 0.1 then 0 else math.clamp(dragVel, -cap, cap)
	releaseAt = now
	lastDrag = now
end

------------------------------------------------------------------------
-- In and out.
------------------------------------------------------------------------

local function disconnectAll()
	for _, c in connections do
		c:Disconnect()
	end
	table.clear(connections)
	pcall(function()
		RunService:UnbindFromRenderStep(RENDER_STEP)
	end)
	ContextActionService:UnbindAction(LEAVE_ACTION)
end

local function seatedNow(): boolean
	local _, hum = characterParts()
	return hum ~= nil and hum.SeatPart ~= nil
end

-- The camera back to the default one, unless the character is seated: then
-- the car camera (CameraRig) owns it and setting Custom would fight it.
-- Idempotent: restore() and restoreEssentials() both call it, so savedFov
-- is only forgotten once the whole leave is over (forgetFov).
local function restoreCamera()
	local cam = Workspace.CurrentCamera
	if cam and not seatedNow() then
		local _, hum = characterParts()
		cam.FieldOfView = savedFov or 70
		cam.CameraType = Enum.CameraType.Custom
		if hum then
			cam.CameraSubject = hum
		end
	end
end

local function forgetFov()
	savedFov = nil
end

-- GarageAction (server/GarageService) -> its status, or "unavailable".
local function garageAction(what: string): string
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild("GarageAction")
	if not remote or not remote:IsA("RemoteFunction") then
		return "unavailable"
	end
	local ok, reply = pcall(function(): any
		return remote:InvokeServer(what)
	end)
	if ok and type(reply) == "table" and type(reply.status) == "string" then
		return reply.status
	end
	return "unavailable"
end

-- Stand the character at ExitSpot, facing out, with the camera behind it
-- (not when it is seated, dead or gone).
local function standAtExit()
	local g = garage
	local character, hum, root = characterParts()
	if g and g.exit.Parent and character and root and hum and not hum.SeatPart and hum.Health > 0 then
		character:PivotTo(g.exit.CFrame)
		local c = GarageConfig.exitCamera
		local s = mps()
		local cam = Workspace.CurrentCamera
		if cam then
			local eye = g.exit.CFrame * Vector3.new(0, c.upM / s, c.backM / s)
			cam.CFrame = CFrame.lookAt(eye, g.exit.Position)
		end
	end
end

-- After a drive-in: back in the parked car ("driveOut"), and true once the
-- car controller has it; false (nothing changed) when the server could not.
-- The way out in the car (GarageConfig.exitView): the camera in front of
-- the car at its own distance, and the kit car's lever on.
local function exitView(resumed: boolean)
	local ev = GarageConfig.exitView
	local k = kit
	if kitBack and k then
		if ev.park and k.park then
			k.park()
		end
		if k.zoom and not resumed then
			k.zoom(ev.zoom)
		end
	end
	-- Back on the road where it was: the camera as it was, behind.
	if resumed then
		return
	end
	-- (CameraViews.kitFirstPerson reads false until the kit camera runs.)
	local first = if kitBack then Players.LocalPlayer:GetAttribute(CameraViews.KIT_ATTRIBUTE) == "driver" else CameraViews.current().firstPerson
	if not first then
		FreeLook.show(ev.yawDeg, ev.pitchDeg, ev.holdSeconds)
	end
end

local function driveBackOut(): boolean
	local resumed = cameAfar ~= nil and not fitted and cameAfar == lookNow()
	cameAfar = nil
	fitted = false
	exitView(resumed)
	-- The server holds the car anchored through the seating until "go": let
	-- go before this client's sim runs, it fell and could land on its side
	-- (GarageConfig.driveIn.holdSeconds). "go" goes as soon as the car
	-- controller runs, not after "driveOut" returns (the server's seating
	-- checks the seat held for 0.3 s first): VehicleSim warns every step it
	-- drives an anchored chassis (BEHAVIOURS.md), so the hold is kept short.
	task.spawn(function()
		local deadline = os.clock() + 3
		while os.clock() < deadline do
			-- "waiting": the seat has not reached the server yet; ask again.
			if VehicleController.isDriving() and garageAction("go") ~= "waiting" then
				return
			end
			task.wait(0.03)
		end
	end)
	if garageAction(if resumed then "driveBack" else "driveOut") ~= "ok" then
		return false
	end
	local k = kit
	if kitBack and k then
		-- Out in the kit car: seated by the server, no car controller.
		local t0 = os.clock()
		while os.clock() - t0 < KIT_WAIT_S and not k.seated() do
			task.wait(0.05)
		end
		return true
	end
	-- DriveStart follows the seat; wait for the car camera before the fade
	-- lifts, so the default camera does not show for a frame.
	local deadline = os.clock() + 3
	while not VehicleController.isDriving() and os.clock() < deadline do
		task.wait()
	end
	return true
end

-- Where the view stands for a room: on the garage's turntable, or, for a
-- pack's own place (GarageThemes kind "stage"), straight up over it, clear of
-- the world. Called before the room is built: the car, the lights, the camera
-- and the room all stand in this frame.
local function stand(g: Garage, room: string?)
	local home = g.turntable:GetAttribute("ViewFrame")
	if typeof(home) ~= "CFrame" then
		return
	end
	local look = if room then GarageThemes.themes[room] else nil
	g.viewFrame = if look and look.kind == "stage" then home * CFrame.new(0, GarageThemes.STAGE_LIFT_M / mps(), 0) else home
end

-- Everything the view changed, put back. `outside`: stand the character at
-- ExitSpot (not when it is seated, dead or gone).
local function restore(outside: boolean)
	disconnectAll()
	dragging = nil
	DealerLight.close()
	destroyPreview()
	local lf = lightsFolder
	lightsFolder = nil
	if lf then
		lf:Destroy()
	end
	local g = garage
	local home = plateHome
	plateHome = nil
	if g and home and g.turntable.Parent then
		g.turntable.CFrame = home
	end
	WorldLights.resume()
	GarageInterior.viewClose()
	if outside then
		standAtExit()
	end
	restoreCamera()
	setHidden(false)
	setShellHidden(false)
	-- The player's own look back in the room (after the shell is as the
	-- view found it: the showroom hides more of it than their look does).
	if g then
		stand(g, nil)
	end
	GarageInterior.force(nil)
	setControls(true)
	local b = leaveButton
	if b then
		b.Visible = false
	end
end

-- The parts of restore that must happen whatever failed, each on its own,
-- so one error cannot leave the player anchored, hidden or blind.
local function restoreEssentials()
	local function dropScene()
		destroyPreview()
		local lf = lightsFolder
		lightsFolder = nil
		if lf then
			lf:Destroy()
		end
		local g, home = garage, plateHome
		plateHome = nil
		if g and home and g.turntable.Parent then
			g.turntable.CFrame = home
		end
	end
	for _, fn in { disconnectAll, DealerLight.close, dropScene, WorldLights.resume, GarageInterior.viewClose, restoreCamera } :: { () -> () } do
		local ok, err = pcall(fn :: () -> any)
		if not ok then
			warn("[GarageView]", err)
		end
	end
	if garage then
		pcall(stand, garage, nil)
	end
	for _, step in { { setHidden, false }, { setShellHidden, false }, { GarageInterior.force, nil }, { setControls, true } } :: { { any } } do
		local ok, err = pcall(step[1], step[2])
		if not ok then
			warn("[GarageView]", err)
		end
	end
	local b = leaveButton
	if b then
		b.Visible = false
	end
end

local function leaveNow(outside: boolean)
	if state ~= "inside" then
		return
	end
	state = "leaving"
	-- The kit car to go back to is made ready while the car is driven
	-- out, so taking it under the black is one step.
	if kitBack then
		task.spawn(garageAction, "ready")
	end
	local was = mode
	local driven = drivenIn
	drivenIn = false
	if seatedNow() then
		-- The car camera and the seat weld take over now, not after the fade.
		pcall(function()
			RunService:UnbindFromRenderStep(RENDER_STEP)
		end)
		pcall(setControls, true)
	end
	local ok, err = xpcall(function(): any
		fade(0)
		-- After a drive-in the player goes back into the car, so not to
		-- ExitSpot first; only if the car is not there to go back to.
		restore(outside and not driven)
		if driven then
			if outside and not seatedNow() then
				if not driveBackOut() then
					standAtExit()
				end
			else
				task.spawn(garageAction, "release")
			end
		end
		return nil
	end, debug.traceback)
	if not ok then
		warn("[GarageView] leaving failed:", err)
		if driven then
			task.spawn(garageAction, "release")
		end
	end
	-- Always, even after an error: the player walks away free.
	restoreEssentials()
	forgetFov()
	-- Back into the kit car the visit was made from, while the screen is
	-- still black, so neither change of car is seen (left on foot: not).
	local back, k = kitBack, kit
	kitBack = false
	if back and k and k.seated() then
		if GarageConfig.kitSettleSeconds > 0 then
			task.wait(GarageConfig.kitSettleSeconds)
		end
		pcall(fade, 1, GarageConfig.kitFadeOutSeconds)
	else
		pcall(fade, 1)
	end
	state = "outside"
	mode = "garage"
	local cb = if was == "dealer" then GarageView.onDealerLeave elseif was == "pack" then GarageView.onPackLeave else GarageView.onLeave
	if cb then
		task.spawn(cb)
	end
end

-- The room a mode is shown in; nil: the player's own look.
local function roomOf(m: Mode): string?
	if m == "dealer" then
		return GarageThemes.dealer(Players.LocalPlayer:GetAttribute(GarageThemes.DEALER_ATTRIBUTE))
	elseif m == "pack" then
		return packRoom or GarageThemes.DEALER
	end
	return nil
end

local function enterHook(m: Mode): ((carId: string, preview: Model) -> ())?
	return if m == "dealer" then GarageView.onDealerEnter elseif m == "pack" then GarageView.onPackEnter else GarageView.onEnter
end

local function leaveHook(m: Mode): (() -> ())?
	return if m == "dealer" then GarageView.onDealerLeave elseif m == "pack" then GarageView.onPackLeave else GarageView.onLeave
end

-- The black stays until the car and what the camera sees of the room are
-- drawn, for a short while at the most (PreloadConfig.settleSeconds). Until
-- 2026-12-23 it lifted as soon as they were built, and on a first visit the
-- backdrop was empty and the car came in pieces (measured on the VIP's: none
-- of 89 meshes and 1 of 8 pictures were there).
local function settle()
	local p = preview
	local roots: { Instance } = {}
	local room = GarageInterior.room()
	if room then
		table.insert(roots, room)
	end
	if p then
		table.insert(roots, p.model)
	end
	local ok, err = pcall(Ahead.settle :: (...any) -> any, roots, function(): boolean
		return state == "inside"
	end)
	if not ok then
		warn(`[GarageView] settling: {err}`)
	end
end

local function enterNow(g: Garage, carIdArg: string?)
	if state ~= "outside" then
		return
	end
	state = "entering"
	mode, wantMode = wantMode, "garage"
	local _, hum = characterParts()
	if hum then
		-- Hooked before anything else, so a death or a seat during the fade in
		-- is not missed (the checks after entering catch those).
		table.insert(connections, hum.Died:Connect(function()
			task.spawn(leaveNow, false)
		end))
		table.insert(connections, hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
			if hum.SeatPart then
				-- Seated (the spawn menu put them in a car): stop driving the
				-- camera and let go of the root at once, so the car camera and
				-- the seat weld take over; then close the view without moving
				-- the character.
				pcall(function()
					RunService:UnbindFromRenderStep(RENDER_STEP)
				end)
				pcall(setControls, true)
				task.spawn(leaveNow, false)
			end
		end))
	end
	local carId = carIdArg or currentCarId()
	local p: Preview? = nil
	-- Its meshes are asked for from the tap on, not once it is black.
	task.spawn(BodyBuilder.preload, ConfigLoader.entry(ConfigLoader.resolveCarId(carId)), PreloadConfig.viewMeshSeconds)
	local ok, err = xpcall(function(): any
		fade(0)
		setControls(false)
		setHidden(true)
		-- The dealership's showroom in place of the player's look (before
		-- the shell is hidden and the lights are made: both read the look).
		stand(g, roomOf(mode))
		GarageInterior.force(roomOf(mode))
		setShellHidden(true)
		local cam = Workspace.CurrentCamera
		if cam then
			savedFov = cam.FieldOfView
			cam.CameraType = Enum.CameraType.Scriptable
		end
		WorldLights.suspend()
		makeLights(g)
		GarageInterior.viewOpen()
		if mode == "dealer" then
			DealerLight.open(g, lightsFolder)
		end
		plateHome = g.turntable.CFrame
		-- The car's 3/4 front right to the eye, whichever side the look's
		-- eye is on.
		angle = math.rad(GarageConfig.openFaceDeg - GarageInterior.yawDeg())
		goalAngle, tilt, lastCam = angle, nil, nil
		-- The full framing, placed at once (no move from the world camera).
		shot = GarageConfig.FULL
		moveFrom, moveAt, onArrive = nil, -math.huge, nil
		fovFrom = GarageConfig.fovDeg
		releaseVel, releaseAt, lastDrag = 0, -math.huge, -math.huge
		panelOpen = true
		offsetFrom, offsetTo, offsetAt = openOffset, openOffset, -math.huge
		p = buildPreview(g, carId)
		state = "inside"
		RunService:BindToRenderStep(RENDER_STEP, Enum.RenderPriority.Camera.Value + 1, step)
		step(0)
		return nil
	end, debug.traceback)
	if not ok then
		warn("[GarageView] entering failed:", err)
		local rok, rerr = pcall(restore :: (boolean) -> any, false)
		if not rok then
			warn("[GarageView]", rerr)
		end
		restoreEssentials()
		forgetFov()
		if drivenIn then
			drivenIn = false
			if not driveBackOut() then
				standAtExit()
			end
		end
		pcall(fade, 1)
		state = "outside"
		return
	end
	table.insert(connections, UserInputService.InputBegan:Connect(function(input, processed)
		-- Esc leaves; the Roblox menu may take it first, so it is read here
		-- whether or not the game "processed" it. Not while typing in a box.
		if input.KeyCode == Enum.KeyCode.Escape and (state :: string) == "inside" and not UserInputService:GetFocusedTextBox() then
			task.spawn(leaveNow, true)
			return
		end
		-- Studio's T: the next interior look (GarageThemes).
		if input.KeyCode == Enum.KeyCode.T and not processed and RunService:IsStudio() and (state :: string) == "inside" and mode == "garage" then
			local t = GarageInterior.cycle()
			notice(`GARAGE: {string.upper(t.name)} ({t.blurb})`)
			return
		end
		onInputBegan(input, processed)
	end))
	table.insert(connections, UserInputService.InputChanged:Connect(onInputChanged))
	table.insert(connections, UserInputService.InputEnded:Connect(onInputEnded))
	ContextActionService:BindActionAtPriority(LEAVE_ACTION, function(_, inputState: Enum.UserInputState)
		if inputState == Enum.UserInputState.Begin then
			task.spawn(leaveNow, true)
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonB)
	-- Died or seated while the fade ran: out at once.
	if hum and (hum.Health <= 0 or hum.SeatPart) then
		leaveNow(false)
		return
	end
	local built = p
	if not built then
		-- No car to show: say so and step back out, rather than open an
		-- empty turntable. onLeave still fires, for the panel.
		notice(NO_PREVIEW_TEXT)
		leaveNow(true)
		return
	end
	local b = leaveButton
	if b then
		b.Visible = leaveButtonWanted
	end
	local cb = enterHook(mode)
	if cb then
		task.spawn(cb, carId, built.model)
	end
	settle()
	if (state :: string) ~= "inside" then
		return -- left under the black: that fade is the leaving's
	end
	-- (Whatever the panel asked for as it was built, the car and the camera
	-- are there when the black lifts.)
	if mode == "garage" then
		angle, lastCam = goalAngle, nil
	end
	fade(1)
end

local function enter(g: Garage, carId: string?)
	Ahead.busy(true)
	local ok, err = pcall(enterNow :: (...any) -> any, g, carId)
	Ahead.busy(false)
	if not ok then
		error(err, 0)
	end
end

------------------------------------------------------------------------
-- The threshold and the lift car, watched from start().
------------------------------------------------------------------------

-- DoorZone is a box you are in, not a line you cross (2026-10-14; the
-- owner: "when i enter the garage at some angles or to fast it often
-- doesnt take me to the custom page/ui"): a crossing was one frame's
-- side against the last's, and a fast or angled entry could have the
-- root or the chassis's centre skip the 0.6 m box or miss its width at
-- the frame it crossed. Now any frame with it in the box, after a frame
-- with it out (so standing at ExitSpot after leaving does not go back
-- in), opens the view. nil: not known (far away, or just left).
local wasInDoor: boolean? = nil
local wasCarInDoor: boolean? = nil

-- Is the point (in DoorZone's space) in its box?
local function inDoor(g: Garage, rel: Vector3): boolean
	local half = g.door.Size / 2
	return math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z
end

local function watchThreshold()
	if state ~= "outside" then
		wasInDoor = nil
		return
	end
	local g = garage
	local _, hum, root = characterParts()
	if not g or not g.door.Parent or not hum or not root or hum.SeatPart or hum.Health <= 0 then
		wasInDoor = nil
		return
	end
	local rel = g.door.CFrame:PointToObjectSpace(root.Position)
	if rel.Magnitude > GarageConfig.thresholdRangeM / mps() then
		wasInDoor = nil
		return
	end
	local now = inDoor(g, rel)
	local was = wasInDoor
	wasInDoor = now
	if now and was == false then
		wasInDoor = nil
		wantMode = "garage"
		task.spawn(enter, g)
	end
end

-- Driving in: the car's chassis, while this player drives their own car.

-- `afar`: from the menu's CUSTOMIZE anywhere on the map ("bringIn": the
-- server skips the doorway and stands the player beside the parked car).
local function driveIn(g: Garage, carId: string, afar: boolean?)
	if state ~= "outside" then
		return
	end
	if not afar then
		-- Driven in at the door: the garage, whatever a visit last asked for.
		wantMode = "garage"
	end
	state = "entering"
	-- Black first, while the server parks the car, so the jump to the apron
	-- and the step out of the seat are not seen.
	local fading = true
	task.spawn(function()
		pcall(fade, 0)
		fading = false
	end)
	cameAfar = if afar then lookNow() else nil
	fitted = false
	local status = garageAction(if afar then "bringIn" else "driveIn")
	while fading do
		task.wait()
	end
	if status ~= "ok" then
		if status == "blocked" then
			notice(GarageConfig.driveIn.blockedText)
		end
		pcall(fade, 1)
		state = "outside"
		kitBack = false
		return
	end
	drivenIn = true
	-- Out of the seat and the car controller stopped (DriveStop) before the
	-- view takes the camera and the character.
	local _, hum = characterParts()
	local deadline = os.clock() + 2
	while os.clock() < deadline and ((hum and hum.SeatPart) or VehicleController.isDriving()) do
		task.wait()
	end
	if afar then
		-- The server stood the character beside the car: the garage streams
		-- in around them now, so its parts are found again (the ones found
		-- before may have gone).
		local until_ = os.clock() + GarageConfig.visit.streamSeconds
		local found = findGarage()
		while not found and os.clock() < until_ do
			task.wait(0.1)
			found = findGarage()
		end
		if found then
			g = found
		end
	end
	state = "outside"
	enter(g, carId)
end

local function watchDriveIn()
	-- The kit car driven through the door: the same visit as its CUSTOMIZE
	-- (the owner, 2026-12-15: "physically driving into the garage with
	-- hajwala mode doesnt work"; only the player's own car was watched).
	local k = kit
	if k and k.current() ~= nil then
		local g = garage
		local _, hum = characterParts()
		local seat = hum and hum.SeatPart
		if state ~= "outside" or not g or not g.door.Parent or not hum or not seat or hum.Health <= 0 or not k.seated() then
			wasCarInDoor = nil
			return
		end
		local rel = g.door.CFrame:PointToObjectSpace(seat.Position)
		if rel.Magnitude > GarageConfig.thresholdRangeM / mps() then
			wasCarInDoor = nil
			return
		end
		local now = inDoor(g, rel)
		local was = wasCarInDoor
		wasCarInDoor = now
		if now and was == false then
			wasCarInDoor = nil
			GarageView.visit()
		end
		return
	end
	local car = VehicleController.currentCar()
	if not car then
		wasCarInDoor = nil
		return
	end
	local g = garage
	local _, hum = characterParts()
	if state ~= "outside" or not g or not g.door.Parent or not hum or not hum.SeatPart or hum.Health <= 0 then
		wasCarInDoor = nil
		return
	end
	-- Only your own car: the view and the parking are for the owner.
	if car:GetAttribute("OwnerUserId") ~= player.UserId or not hum.SeatPart:IsDescendantOf(car) then
		wasCarInDoor = nil
		return
	end
	local chassis = car.PrimaryPart
	if not chassis then
		wasCarInDoor = nil
		return
	end
	local rel = g.door.CFrame:PointToObjectSpace(chassis.Position)
	if rel.Magnitude > GarageConfig.thresholdRangeM / mps() then
		wasCarInDoor = nil
		return
	end
	local now = inDoor(g, rel)
	local was = wasCarInDoor
	wasCarInDoor = now
	if now and was == false then
		wasCarInDoor = nil
		local id = car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
		task.spawn(driveIn, g, ConfigLoader.resolveCarId(if type(id) == "string" then id else nil))
	end
end

local liftBuilt: { [Folder]: boolean } = {} -- strong: see bakedBuilt

local function buildLiftCar(g: Garage)
	if liftBuilt[g.folder] then
		return
	end
	local spot = g.folder:FindFirstChild("LiftCarSpot")
	if not spot or not spot:IsA("BasePart") then
		return -- not streamed in yet; the next look tries again
	end
	liftBuilt[g.folder] = true
	g.folder.Destroying:Once(function()
		liftBuilt[g.folder] = nil
	end)
	local id = spot:GetAttribute("CarId")
	local carId = ConfigLoader.resolveCarId(if type(id) == "string" then id else nil)
	local ok, err = pcall(function()
		local m = staticCar(carId, LIFT_CAR_NAME, spot.CFrame, g.folder)
		CarLamps.build(m) -- stock, lamps off
	end)
	if not ok then
		warn(`[GarageView] lift car {carId} failed: {err}`)
	end
end

------------------------------------------------------------------------
-- The panel's handles.
------------------------------------------------------------------------

-- Rebuilds the preview for another car, keeping the spin. Yields until it
-- stands there; false when a later pick (or leaving) took its place.
function GarageView.setCar(carId: string): boolean
	local g = garage
	if state ~= "inside" or not g then
		return false
	end
	local id = ConfigLoader.resolveCarId(carId)
	local p = buildPreview(g, id)
	return p == nil or p.carId == id
end

-- Waits until what is on show is drawn (settle), for a screen with a cover
-- of its own (the packs' STARTER / VIP switch).
function GarageView.settle()
	if state == "inside" then
		settle()
	end
end

-- What the view is open as (the garage when it is not open).
function GarageView.mode(): Mode
	return mode
end

-- The room a pack is shown in, now if its showroom is up.
function GarageView.setPackRoom(id: string)
	packRoom = id
	local g = garage
	if g and state == "inside" and mode == "pack" then
		stand(g, id)
		GarageInterior.force(id)
	end
end

-- From one mode to another with the view up (the dealership to a pack's
-- showroom and back): the one's screen goes, the room and the car change,
-- the other's comes, under the same black as a visit. False when the view
-- is not up.
function GarageView.turnInto(as: Mode, carId: string): boolean
	local g = garage
	if state ~= "inside" or not g or as == mode then
		return false
	end
	fade(0)
	if state ~= "inside" then
		return false
	end
	local out = leaveHook(mode)
	if out then
		out()
	end
	mode = as
	shot = GarageConfig.FULL
	moveFrom, moveAt, onArrive = nil, -math.huge, nil
	goalAngle, tilt, lastCam = angle, nil, nil
	DealerLight.close()
	stand(g, roomOf(as))
	GarageInterior.force(roomOf(as))
	if as == "dealer" then
		DealerLight.open(g, lightsFolder)
	end
	local p = buildPreview(g, ConfigLoader.resolveCarId(carId), true)
	local cb = enterHook(as)
	if p and cb then
		cb(carId, p.model)
	elseif not p then
		task.spawn(leaveNow, true)
		return false
	end
	settle()
	if state ~= "inside" then
		return false
	end
	fade(1)
	return true
end

-- Shows a shot (GarageConfig.shots, or GarageConfig.FULL), and runs
-- arrived (if given) once the camera and the turntable are there: at once
-- if they already are. A later focus, a drag, a car switch or leaving
-- drops arrived uncalled. False when the view is not open.
function GarageView.focus(key: string, arrived: (() -> ())?): boolean
	if state ~= "inside" or not preview then
		return false
	end
	if key ~= GarageConfig.FULL and not GarageConfig.shots[key] then
		key = GarageConfig.FULL
	end
	setShot(key)
	onArrive = arrived
	return true
end

-- The shot the camera is on or on its way to (a drag puts it at FULL).
function GarageView.showing(): string
	return shot
end

-- The headlights blink (GarageConfig.headFlash), for a headlight colour
-- tapped; a newer flash takes over.
function GarageView.flashHeadlights()
	local p = preview
	if state ~= "inside" or not p then
		return
	end
	flashToken += 1
	local mine = flashToken
	local m = p.model
	local F = GarageConfig.headFlash
	local function set(on: boolean)
		if m.Parent then
			m:SetAttribute(CarLamps.HEAD, on)
			CarLamps.apply(m)
		end
	end
	task.spawn(function()
		for _ = 1, F.blinks do
			if flashToken ~= mine then
				return
			end
			set(false)
			task.wait(F.offSeconds)
			set(GarageConfig.previewLampsOn)
			task.wait(F.onSeconds)
		end
	end)
end

-- A short line at the foot of the screen (the panel's own toast goes with
-- the panel; this outlives it: what is said on the way out).
function GarageView.say(text: string)
	notice(text)
end

-- A car's saved look, as its preview is dressed (the dealership's BUMPER and
-- DRIFT KIT switch goes from it).
function GarageView.savedLook(carId: string): CarLook.Look
	return savedLook(carId)
end

-- The car on the turntable, for CarCosmetics.apply.
function GarageView.preview(): Model?
	local p = preview
	return if p then p.model else nil
end

-- The car's middle sits right of centre with the panel open, centred with
-- it closed; the framing eases between the two with the panel's motion.
function GarageView.setPanelOpen(open: boolean)
	if open == panelOpen then
		return
	end
	panelOpen = open
	local now = os.clock()
	offsetFrom = currentOffset(now)
	offsetTo = if open then openOffset else 0
	offsetAt = now
end

-- Where the car sits with the panel open, for the panel's layout: eased
-- there, or at once with `snap` (the view just opened).
-- The car's middle this fraction of the screen's height above the centre
-- while the panel is open (a layout whose items run along the bottom).
function GarageView.setPanelLift(lift: number)
	openLift = lift
end

-- The full framing holds the car at `deg` (a shot's faceDeg) in place of the
-- idle spin, turning back to it after a drag; nil: the spin again. `snap`:
-- there at once (a frame built as the view opens).
-- The full shot's distance for the layout showing: `k` times the fit
-- (GarageConfig.layoutFraming; 1 as it was).
function GarageView.setFraming(k: number)
	framing = k
end

function GarageView.setStill(deg: number?, snap: boolean?)
	stillDeg = deg
	if deg and snap and shot == GarageConfig.FULL and not dragging then
		angle = math.rad(deg - GarageInterior.yawDeg()) % (2 * math.pi)
		goalAngle = angle
	end
end

-- Where the full framing puts the car's middle on the screen (the panel's
-- offset and lift taken), in the pixels a ScreenGui's AbsolutePosition is
-- in: where it stands whatever the camera is doing now.
function GarageView.middle(): Vector2?
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil
	end
	local vp = cam.ViewportSize
	return Vector2.new(vp.X * (0.5 + openOffset), vp.Y * (0.5 - openLift)) - GuiService:GetGuiInset()
end

-- A point on the turntable car (GarageConfig.Spot) as the eye sees it, in
-- the pixels a ScreenGui's AbsolutePosition is in; nil when the view is not
-- open or the point is behind it.
function GarageView.spot(sp: GarageConfig.Spot): Vector2?
	local p, cam = preview, Workspace.CurrentCamera
	if state ~= "inside" or not p or not p.model.Parent or not cam then
		return nil
	end
	local mount = p.handles.bodyMount.WorldCFrame
	-- The flank the eye is on: +1 the car's right.
	local side = if not sp.near or mount:PointToObjectSpace(cam.CFrame.Position).X >= 0 then 1 else -1
	local at: Vector3? = nil
	if sp.aim == "hub" and sp.hub then
		local name = if sp.near then string.sub(sp.hub, 1, 1) .. (if side > 0 then "R" else "L") else sp.hub
		local hub = p.handles.hubs[name]
		if hub and hub.part.Parent then
			at = hub.part.Position
		end
	elseif sp.aim == "outlets" then
		local outlets = CarCosmetics.outlets(p.model)
		if #outlets > 0 then
			local sum = Vector3.zero
			for _, a in outlets do
				sum += a.WorldPosition
			end
			at = sum / #outlets
		end
	end
	if not at then
		local lo, hi = p.lo, p.hi
		local c, half = (lo + hi) / 2, (hi - lo) / 2
		-- Car space: +X the car's right, -Z its nose (aimPoint).
		at = mount * Vector3.new(c.X + sp.box.x * side * half.X, lo.Y + sp.box.y * (hi.Y - lo.Y), c.Z - sp.box.z * half.Z)
	end
	local v = cam:WorldToScreenPoint(at :: Vector3)
	if v.Z <= 0 then
		return nil
	end
	return Vector2.new(v.X, v.Y)
end

function GarageView.setPanelOffset(offset: number, snap: boolean?)
	if offset == openOffset then
		return
	end
	openOffset = offset
	if not panelOpen then
		return
	end
	local now = os.clock()
	offsetFrom = if snap then offset else currentOffset(now)
	offsetTo = offset
	offsetAt = if snap then -math.huge else now
end

-- The fallback LEAVE button; the panel hides it when it has its own.
function GarageView.setLeaveButton(visible: boolean)
	leaveButtonWanted = visible
	local b = leaveButton
	if b then
		b.Visible = visible and state == "inside"
	end
end

function GarageView.isOpen(): boolean
	return state == "inside"
end

function GarageView.leave()
	task.spawn(leaveNow, true)
end

-- To the garage from anywhere: CUSTOMIZE in the car menu (the owner,
-- 2026-10-14: "clicking customize should take me to the actual garage"),
-- with the car the menu had picked on the turntable. On foot it is a
-- walk-in from where you stand (the view hides the character; LEAVE
-- stands you at the door as ever). Driving your own car it is a drive-in
-- from afar: the server parks the car on the drive-out spot and stands you
-- beside it ("bringIn"), and LEAVE seats you back in it. In someone else's
-- car, or a passenger, it says so and nothing moves. The world streams
-- (WorldConfig.streaming) around the character, so far from the garage
-- its parts may not be on this client: the folder's DoorPosition (the
-- server's, on an instance that is always here) is asked to stream in
-- first, and on foot the character is stood at the exit spot before the
-- view opens, so the building stays streamed in while it is up (tried
-- without, 2026-10-14: the turntable came in and the building did not).
-- After a bring-in the server has stood the character beside the car, so
-- the garage is found again before the view opens. False when it could
-- not go.
local function streamInGarage(): Garage?
	local g = findGarage()
	if g then
		return g
	end
	local world = Workspace:FindFirstChild("World")
	local folder = world and world:FindFirstChild("Garage")
	local at = folder and folder:GetAttribute("DoorPosition")
	if typeof(at) == "Vector3" then
		pcall(function()
			player:RequestStreamAroundAsync(at, GarageConfig.visit.streamSeconds)
		end)
		g = findGarage()
	end
	return g
end

function GarageView.visit(carId: string?, as: Mode?): boolean
	if state ~= "outside" then
		return false
	end
	wantMode = as or "garage"
	-- Far from the garage its parts are asked for first, which takes as long
	-- as the network does: under the black from the tap on, not a wait with
	-- nothing on screen (the owner, 2026-12-15: "why is there such an
	-- extensive paude between clicking dealership and getting to the
	-- dealership now. makes no sense at all").
	local here = findGarage()
	if not here then
		state = "entering"
		pcall(fade, 0)
		here = streamInGarage()
		state = "outside"
	end
	if not here then
		pcall(fade, 1)
		notice(GarageConfig.visit.noGarageText)
		return false
	end
	local g: Garage = here
	local character, hum = characterParts()
	if not character or not hum or hum.Health <= 0 then
		pcall(fade, 1)
		return false
	end
	local id = carId or currentCarId()
	if hum.SeatPart then
		local car = VehicleController.currentCar()
		if car and car:GetAttribute("OwnerUserId") == player.UserId and hum.SeatPart:IsDescendantOf(car) then
			task.spawn(driveIn, g, id, true)
			return true
		end
		local k = kit
		if k and k.seated() then
			kitBack = true
			task.spawn(driveIn, g, id, true)
			return true
		end
		pcall(fade, 1)
		notice(GarageConfig.visit.seatedText)
		return false
	end
	character:PivotTo(g.exit.CFrame)
	task.spawn(enter, g, id)
	return true
end

function GarageView.start()
	ensureGui()
	-- The interior look changed (Studio's T): the view's lights follow.
	GarageInterior.start(function()
		local g = garage
		if state == "inside" and g then
			makeLights(g)
		end
	end, function()
		reapplyBaked()
	end)
	-- A respawn while in the view: the old character is gone, put the rest
	-- back.
	player.CharacterAdded:Connect(function()
		if state == "inside" then
			task.spawn(leaveNow, false)
		end
	end)
	-- The sky option changes the hour; the painted-on light and the view's
	-- lights follow.
	Lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
		reapplyBaked()
		scaleLights()
	end)
	RunService.Heartbeat:Connect(function()
		if garage then
			watchThreshold()
			watchDriveIn()
		end
	end)
	task.spawn(function()
		-- Looks for the garage until it is here, and again after a rebuild,
		-- for as long as this player is in the game.
		while player.Parent do
			local g = findGarage()
			if g then
				buildLiftCar(g)
				watchBaked(g.folder)
				GarageInterior.apply(g)
			end
			task.wait(FIND_INTERVAL)
		end
	end)
end

return GarageView
