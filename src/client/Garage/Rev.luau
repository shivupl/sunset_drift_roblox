--!strict
-- REV in the garage: hold it and the turntable car's engine climbs, let go
-- and it falls, and from high revs the exhaust on the car pops and flames
-- (ref/garage-store-presentation.md §5.1, "Sound is the main feedback";
-- GarageConfig.rev). The turntable car is a still model with no engine of
-- its own (GarageView.staticCar), so the note is made here from the same
-- loops the car drives with (CarConfig.effects.engineAudio.layers),
-- blended the way EngineAudio blends them: idle against the rest by rpm,
-- low against high load by rpm, on-load against overrun by whether REV is
-- held. The exhaust showing sets its level (its engineVolume), so a tip
-- that is only tried on is heard before it is bought.
--
-- GaragePanel attaches it to each preview car and draws the button
-- (Rev.button); the view's lights follow the revs (GarageView.setGlow).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))

local Client = script.Parent.Parent
local ExhaustPops = require(Client:WaitForChild("ExhaustPops"))
local Hover = require(Client:WaitForChild("Hover"))
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Parts = require(script.Parent:WaitForChild("Looks"):WaitForChild("Parts"))

local Rev = {}

type Layer = { soundId: string, refRpm: number, volume: number, eq: { number } }
type Voice = { sound: Sound, refRpm: number, members: { string } }

local LAYER_NAMES = { "idle", "lowLoad", "highLoad", "overrun" }
local HALF_PI = math.pi / 2

local model: Model? = nil
local carId: string? = nil
local lookOf: (() -> CarLook.Look)? = nil
local voices: { Voice } = {}
local gains: { [string]: number } = {}
local conn: RBXScriptConnection? = nil

-- REV held (the button, the key), and held by a blip until this os.clock().
local held = false
local blipUntil = 0
-- The climb, 0 at rest to 1 held long enough; the revs are eased from it.
local climb = 0
local wasDown = false
local load = 0 -- the throttle the layers hear, eased
local level = 0 -- the whole note's fade, 0 silent to 1
-- Called with the revs (0..1) every frame they change (the view's lights).
local onRevs: ((revs: number) -> ())? = nil
local lastRevs = -1

local function down(): boolean
	return held or os.clock() < blipUntil
end

local function step(dt: number)
	local m, id = model, carId
	if not m or not m.Parent or #voices == 0 then
		return
	end
	local cfg = ConfigLoader.forCar(id)
	local audio = cfg.effects.engineAudio
	local drive = cfg.drivetrain
	local rev = GarageConfig.rev
	local isDown = down()

	if isDown then
		climb = math.min(1, climb + dt / math.max(rev.riseSeconds, 1e-3))
	else
		climb = math.max(0, climb - dt / math.max(rev.fallSeconds, 1e-3))
	end
	-- Quad out: quick off the bottom, easing into the top.
	local revs = 1 - (1 - climb) * (1 - climb)
	-- Let go from high up: the exhaust on the car pops.
	if wasDown and not isDown and climb >= rev.popFrom then
		local look = if lookOf then lookOf() else {}
		task.spawn(ExhaustPops.rev, m, look)
	end
	wasDown = isDown

	local rpm = drive.idleRpm + (drive.redlineRpm * rev.topFraction - drive.idleRpm) * revs
	local loadTau = if isDown then audio.loadAttackSeconds else audio.loadReleaseSeconds
	load += ((if isDown then 1 else 0) - load) * (1 - math.exp(-dt / math.max(loadTau, 1e-3)))

	-- Silent at rest unless restGain says otherwise; in and out without a click.
	local sounding = climb > 0 or isDown
	local want = if sounding then 1 else 0
	local k = math.min(1, dt / math.max(rev.fadeSeconds, 1e-3))
	level += (want - level) * k

	local offIdle = math.clamp((rpm - drive.idleRpm) / audio.idleFadeRpm, 0, 1) * HALF_PI
	local high = math.clamp((rpm - audio.loadBlendStartRpm) / (audio.loadBlendEndRpm - audio.loadBlendStartRpm), 0, 1) * HALF_PI
	local running = math.sin(offIdle)
	local target: { [string]: number } = {
		idle = math.cos(offIdle),
		lowLoad = running * math.sin(load * HALF_PI) * math.cos(high),
		highLoad = running * math.sin(load * HALF_PI) * math.sin(high),
		overrun = running * math.cos(load * HALF_PI),
	}
	local smooth = 1 - math.exp(-dt / math.max(audio.gainSmoothSeconds, 1e-3))
	local item = CarLook.item(if lookOf then lookOf() else {}, "exhaust")
	local exhaustVolume = item.engineVolume or 1
	local layers = (cfg.effects.engineAudio.layers :: any) :: { [string]: Layer }
	local rest = rev.restGain
	for _, name in LAYER_NAMES do
		gains[name] = (gains[name] or 0) + (target[name] - (gains[name] or 0)) * smooth
	end
	for _, v in voices do
		local power = 0
		for _, name in v.members do
			local g = gains[name] * layers[name].volume
			power += g * g
		end
		v.sound.Volume = audio.masterVolume * exhaustVolume * math.sqrt(power) * (rest + (rev.gain - rest) * level)
		v.sound.PlaybackSpeed = (rpm / v.refRpm) ^ audio.pitchExponent
	end

	if revs ~= lastRevs then
		lastRevs = revs
		local f = onRevs
		if f then
			f(revs)
		end
	end
end

-- Off the car: its sounds go, the revs are forgotten.
function Rev.detach()
	local c = conn
	if c then
		c:Disconnect()
		conn = nil
	end
	for _, v in voices do
		v.sound:Destroy()
	end
	table.clear(voices)
	table.clear(gains)
	model, carId, lookOf = nil, nil, nil
	held, blipUntil, climb, wasDown, load, level = false, 0, 0, false, 0, 0
	if lastRevs ~= 0 then
		lastRevs = 0
		local f = onRevs
		if f then
			f(0)
		end
	end
end

-- On the turntable car `m` (a GarageView preview): `look` is what shows on
-- it now, read when the revs are heard and when they pop.
function Rev.attach(m: Model, id: string, look: () -> CarLook.Look)
	Rev.detach()
	local cfg = ConfigLoader.forCar(id)
	if not cfg.effects.enabled then
		return
	end
	local ok, handles = pcall(VehicleRig.handles, m)
	if not ok then
		return
	end
	model, carId, lookOf = m, id, look
	local layers = (cfg.effects.engineAudio.layers :: any) :: { [string]: Layer }
	-- Layers sharing a loop share one Sound (EngineAudio: copies of one loop
	-- drift and comb).
	local byId: { [string]: Voice } = {}
	for _, name in LAYER_NAMES do
		local layer = layers[name]
		gains[name] = 0
		if layer and layer.soundId ~= "" then
			local voice = byId[layer.soundId]
			if not voice then
				local s = Instance.new("Sound")
				s.Name = "Rev_" .. name
				s.SoundId = layer.soundId
				s.Looped = true
				s.Volume = 0
				s.RollOffMaxDistance = 120
				s.Parent = handles.chassis
				s:Play()
				local v: Voice = { sound = s, refRpm = layer.refRpm, members = {} }
				byId[layer.soundId] = v
				table.insert(voices, v)
				voice = v
			end
			table.insert(voice.members, name)
		end
	end
	conn = RunService.RenderStepped:Connect(step)
end

-- REV pressed or let go.
function Rev.hold(on: boolean)
	held = on
end

-- One blip, as if REV were held GarageConfig.rev.blipSeconds: an exhaust
-- tip or flame tapped. Returns how long until its pops have played (the
-- old burst's wait), or 0 when blips are off and nothing was started.
function Rev.blip(): number
	local seconds = GarageConfig.rev.blipSeconds
	if seconds <= 0 or model == nil then
		return 0
	end
	blipUntil = os.clock() + seconds
	return seconds
end

-- The revs now, 0 at rest to 1.
function Rev.revs(): number
	return 1 - (1 - climb) * (1 - climb)
end

-- `f` hears the revs whenever they change (0 once the car is gone).
function Rev.watch(f: ((revs: number) -> ())?)
	onRevs = f
end

-- The button: REV, held. Bottom left of `stage` (the room the layout
-- leaves round the car), clear of the items and of BUY on the right (ref
-- §8.2: the buy button stays away from REV). A PC holds GarageConfig.rev.key
-- too. `busy`: a sheet is open, presses do nothing. Returns the button; it
-- goes with the stage.
function Rev.button(stage: GuiObject, touch: boolean, busy: () -> boolean): GuiButton
	-- EXIT's and the action's height (Showcase), so the foot of the screen
	-- reads as one row.
	local w, h = if touch then 92 else 112, if touch then 52 else 60
	local b = Instance.new("ImageButton")
	b.Name = "Rev"
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Image = Art.button
	b.ScaleType = Enum.ScaleType.Slice
	b.SliceCenter = Art.buttonSlice
	b.SliceScale = h / Art.buttonH
	b.ImageColor3 = Parts.C.grey
	b.AnchorPoint = Vector2.new(0, 1)
	b.Position = UDim2.new(0, 0, 1, 0)
	b.Size = UDim2.fromOffset(w, h)
	b.ZIndex = 3
	local label = Kit.text(b, "Label", "REV", if touch then 15 else 18, Enum.FontWeight.Heavy, true)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.ZIndex = 4
	-- The revs fill it from the left in sodium while they are up.
	local fill = Kit.frame(b, "Fill", Parts.C.sodium, 0.25)
	fill.AnchorPoint = Vector2.new(0, 1)
	fill.Position = UDim2.new(0, 14, 1, -8)
	fill.Size = UDim2.fromOffset(0, 3)
	fill.ZIndex = 4
	Kit.corner(fill, 2)
	local scale = Instance.new("UIScale")
	scale.Parent = b
	b.Parent = stage

	local pressed: InputObject? = nil
	local over = false
	local function paint()
		local on = held
		b.ImageColor3 = if on then Parts.C.sodium elseif over then Parts.C.grey:Lerp(Color3.new(1, 1, 1), 0.22) else Parts.C.grey
		label.TextColor3 = if on then Parts.C.buyInk else Kit.C.text
		TweenService:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = if on then 0.94 else 1 }):Play()
	end
	local function set(on: boolean)
		if on and busy() then
			return
		end
		Rev.hold(on)
		paint()
	end
	b.InputBegan:Connect(function(input: InputObject)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			pressed = input
			set(true)
		end
	end)
	-- Let go anywhere: a finger that slid off the button still ends the hold.
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		if pressed and (input == pressed or (pressed.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			pressed = nil
			set(false)
		end
	end)
	local key = GarageConfig.rev.key
	local keyDown = UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == key then
			set(true)
		end
	end)
	local keyUp = UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == key and pressed == nil then
			set(false)
		end
	end)
	Hover.watch(b, function(o: boolean)
		over = o
		paint()
	end)
	local bar = RunService.RenderStepped:Connect(function()
		fill.Size = UDim2.fromOffset(math.floor((w - 34) * Rev.revs() + 0.5), 3)
	end)
	b.Destroying:Once(function()
		ended:Disconnect()
		keyDown:Disconnect()
		keyUp:Disconnect()
		bar:Disconnect()
		Rev.hold(false)
	end)
	return b
end

return Rev
