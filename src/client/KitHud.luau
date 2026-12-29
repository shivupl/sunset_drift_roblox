--!strict
-- The game's own HUD and engine sound on a kit car.
--
-- The owner, 2026-12-13, settled on 1.6 Loose: "let me know if its possible
-- to replace this 1.6 HUD with my origional HUD from the game", then of the
-- sound and the gearbox "can we somehow mimik it actually working like a
-- regular car?", "yea go ahead and do that". The kit drives the car
-- untouched. This reads the car (its speed, its front wheels, the kit's
-- throttle, brake and R), runs the pretend gearbox (Shared.KitGearbox) and
-- hands the HUD and EngineAudio the state our own cars' sim would.
--
-- The drift score runs here too since hajwala-main (2026-12-15). Since
-- temp-sound (2026-12-29) the car sounds as the car of ours it wears (its
-- engine, its exhaust's pops), its revs climb with the gas in a slide
-- (Shared.KitRevs) and its tyres are TyreVoice's; other players hear it
-- through their own NearbyCars.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared.KitTune)
local KitGearbox = require(Shared.KitGearbox)
local KitRevs = require(Shared.KitRevs)
local Scoring = require(Shared.Scoring)
local ConfigLoader = require(Shared.ConfigLoader)
local Capsize = require(Shared.Capsize)
local Hud = require(script.Parent.Hud)
local ScoreController = require(script.Parent.ScoreController)
local EngineAudio = require(script.Parent.EngineAudio)
local TyreVoice = require(script.Parent.TyreVoice)

local KitNatl = require(script.Parent.KitNatl)

local KitHud = {}

local KMH_PER_STUD_S = 0.9144
-- At rest the kit's own throttle flickers between 0 and 0.05. Each flick read
-- as the gas going on, and the engine idled at 1,400 for 900 (2026-12-29).
local THROTTLE_REST = 0.06
-- The part the drift score is read from, as the server reads it (server
-- KitCar.SCORE_PART); a kit car without one: its seat.
local SCORE_PART = "TestBox"

-- The kit keeps setting its sounds' volume itself, so they are sent to a
-- silent group here instead. All of them: the owner, 2026-12-13, "get rid
-- of the noises and use my own".
local function quiet(): SoundGroup
	local g = SoundService:FindFirstChild("KitEngineQuiet")
	if g and g:IsA("SoundGroup") then
		return g
	end
	local made = Instance.new("SoundGroup")
	made.Name = "KitEngineQuiet"
	made.Volume = 0
	made.Parent = SoundService
	return made
end

function KitHud.run(car: Instance, hum: Humanoid, interfaceOf: (Instance) -> Instance?)
	local cfg = KitTune.gearbox
	local seat = car:FindFirstChild("DriveSeat")
	local wheels = car:FindFirstChild("Wheels")
	if not cfg or not seat or not seat:IsA("BasePart") then
		return
	end
	local fronts: { BasePart } = {}
	for _, name in { "FL", "FR", "F" } do
		local w = wheels and wheels:FindFirstChild(name)
		if w and w:IsA("BasePart") then
			table.insert(fronts, w)
		end
	end
	local group = quiet()
	-- Every sound of the kit's, wherever it sits; ours are named "Own_",
	-- "Engine_" (EngineVoice's) and "ExhaustPop" (ExhaustPops').
	local function hush(d: Instance)
		if not d:IsA("Sound") then
			return
		end
		for _, ours in { "Engine_", "Own_", "ExhaustPop" } do
			if string.sub(d.Name, 1, #ours) == ours then
				return
			end
		end
		d.SoundGroup = group
	end
	for _, d in car:GetDescendants() do
		hush(d)
	end
	local added = car.DescendantAdded:Connect(hush)

	-- The car of ours it wears says which engine and exhaust this is. (Until
	-- 2026-12-29 the kit car itself was asked, which has neither: every car
	-- in this drive had the default engine and none ever popped.)
	local fromName = car:GetAttribute("DressFrom")
	local cars = workspace:FindFirstChild("Cars")
	local wears = if cars and type(fromName) == "string" then cars:FindFirstChild(fromName) else nil
	EngineAudio.attach(if wears and wears:IsA("Model") then wears else car :: Model, seat)
	local tyres = TyreVoice.new(seat, car)
	local revs = KitRevs.new()
	-- Our own cars' wind, from their config, by speed.
	local game_ = ConfigLoader.current()
	local scored = car:FindFirstChild(SCORE_PART, true)
	local scorePart: BasePart = if scored and scored:IsA("BasePart") then scored else seat
	local windCfg = game_.speedFeel.wind
	local function loop(name: string, id: string): Sound?
		if id == "" then
			return nil
		end
		local snd = Instance.new("Sound")
		snd.Name = name
		snd.SoundId = id
		snd.Looped = true
		snd.Volume = 0
		snd.RollOffMaxDistance = 120
		snd.Parent = seat
		snd:Play()
		return snd
	end
	local wind = loop("Own_Wind", windCfg.soundId)
	local box = KitGearbox.new(cfg)
	local values: Instance? = nil
	local sinceHide = 1
	local held: { [GuiObject]: RBXScriptConnection } = {}
	local function read(name: string): any
		local v = values and values:FindFirstChild(name)
		return if v and v:IsA("ValueBase") then (v :: any).Value else nil
	end
	local conn: RBXScriptConnection
	conn = RunService.RenderStepped:Connect(function(dt: number)
		if not car.Parent or hum.SeatPart ~= seat then
			conn:Disconnect()
			added:Disconnect()
			for _, c in held do
				c:Disconnect()
			end
			EngineAudio.detach(seat)
			ScoreController.clear()
			tyres:destroy()
			if wind then
				wind:Destroy()
			end
			-- In our own car again its controller has the HUD already.
			if hum.SeatPart == nil then
				Hud.hide()
			end
			return
		end
		local face = interfaceOf(car)
		if not values or not values.Parent then
			values = face and face:FindFirstChild("Values")
		end
		-- Every panel of the kit's own (KitTune.touch.hide). Each is held
		-- hidden, not hidden now and then: on a real
		-- phone the kit switches its round arrow and pedal buttons back on
		-- by itself, and a sweep twice a second left them drawn under ours
		-- (the owner's capture, 2026-12-13: "why are these below...").
		sinceHide += dt
		if face and sinceHide > 0.5 then
			sinceHide = 0
			local names = KitTune.touch.hide
			for _, d in face:GetDescendants() do
				if d:IsA("GuiObject") and table.find(names, d.Name) and not held[d] then
					held[d] = d:GetPropertyChangedSignal("Visible"):Connect(function()
						if d.Visible then
							d.Visible = false
						end
					end)
					d.Visible = false
				end
			end
		end
		local velocity = seat.AssemblyLinearVelocity
		local road = velocity.Magnitude * KMH_PER_STUD_S
		local wheel = 0
		for _, w in fronts do
			wheel += w.AssemblyAngularVelocity.Magnitude * w.Size.Y / 2 * KMH_PER_STUD_S / #fronts
		end
		local kitGear = read("Gear")
		local reverse = type(kitGear) == "number" and kitGear < 0
		KitGearbox.step(box, cfg, road, wheel, reverse, dt)
		local throttle, brake = read("Throttle"), read("Brake")
		local frame = seat.CFrame
		local gas = if type(throttle) == "number" then math.clamp((throttle - THROTTLE_REST) / (1 - THROTTLE_REST), 0, 1) else 0
		local angle = if road > 5 then math.deg(math.atan2(velocity:Dot(frame.RightVector), velocity:Dot(frame.LookVector))) else 0
		-- The revs heard and shown: the road's, and what the gas adds to them
		-- pulling away and in a slide.
		local rpm = KitRevs.step(revs, KitRevs.config, box.rpm, gas, if reverse then 0 else angle, road, cfg.redlineRpm, dt)
		local state: any = {
			speedKmh = road,
			gear = box.gear,
			rpm = rpm,
			throttle = gas,
			brake = if type(brake) == "number" then math.clamp(brake, 0, 1) else 0,
			driftAngleDeg = angle,
			-- Client KitNatl's, while it runs on this car; without it a kit
			-- car cannot go up on two wheels: no NATL buttons.
			twoWheelMode = if KitNatl.state.on then KitNatl.state.mode else "off",
			natlOff = not KitNatl.state.on,
			rollDeg = KitNatl.state.rollDeg,
			rollMarginDeg = KitNatl.state.marginDeg,
		}
		-- In reverse the kit's throttle is the pedal that moves the car;
		-- EngineAudio reads the brake as the load there, as on our cars.
		if reverse then
			state.brake = state.throttle
		end
		local sfxPref = Players.LocalPlayer:GetAttribute("AudioSfx")
		local sfx = if type(sfxPref) == "number" then math.clamp(sfxPref, 0, 1) else 1
		-- Reversing is not sliding.
		tyres:play(if reverse then 0 else angle, road, math.max(0, wheel - road), true, 1, dt)
		if wind then
			local k = math.clamp((road - windCfg.fromKmh) / math.max(windCfg.fullKmh - windCfg.fromKmh, 1), 0, 1)
			wind.Volume = windCfg.volume * k * sfx
			wind.PlaybackSpeed = windCfg.pitchMin + (windCfg.pitchMax - windCfg.pitchMin) * k
		end
		-- The drift score (hajwala-main, 2026-12-15; it read zero in a kit
		-- car before): the same sample the server takes of the same part
		-- (ScoreService), so the claim and its figure agree.
		local sg = game_.scoring
		local kmh, driftDeg, rollDeg = Scoring.observe(scorePart.CFrame, scorePart.AssemblyLinearVelocity, game_.units.metersPerStud)
		ScoreController.step(
			{ speedKmh = kmh, driftAngleDeg = driftDeg, rollDeg = rollDeg } :: any,
			dt,
			Capsize.lying(scorePart, sg.capsizeTiltDeg, sg.capsizeGroundM / game_.units.metersPerStud, Players.LocalPlayer.Character)
		)
		Hud.update(state, ScoreController.state)
		EngineAudio.update(state, dt, revs.slide)
	end)
end

return KitHud
