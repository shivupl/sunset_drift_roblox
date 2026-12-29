--!strict
-- The engine you hear, on the driver's client. The note itself is
-- EngineVoice's (a ladder of recordings per car, Shared.EngineSounds); this
-- decides what the engine does with the revs, throttle and gear the sim (or
-- the kit car's KitHud) reports, and when the exhaust pops.
--
-- Getting in starts the engine: a chime, the starter, the note catching with a
-- small flare; getting out plays the engine stopping (CarConfig.effects
-- .engineAudio).
--
-- What it does, all read off the same state:
--   * back on the gas the note kicks up over the revs and falls back;
--   * an upshift on the gas: the torque cut, a quiet knock, and the revs
--     shiver as the clutch bites (not in a slide, where the revs are loose);
--   * a downshift off the gas blips, and at speed may pop once;
--   * on the redline it cuts in and out, softly;
--   * a turbo car whistles as it fills and blows off when it is let go;
--   * a cammed engine's idle lopes;
--   * lifting off fast fires a crackle of exhaust pops, in a slide the
--     style's quicker flutter. Held long at high revs first, the exhaust is
--     hot and the crackle is longer.
-- This module only decides when: the pops themselves, their sound, flames and
-- relay are ExhaustPops' (the exhaust styles, 2026-10-04), wired through
-- onLift, onCut, onSingle and onFlutter in init.client.
--
-- History: until 2026-12-29 the note was four layers here, often one loop
-- stretched over all four, and in a kit car always the default car's, with no
-- pops (TUNING.md "Engines, exhaust and tyres").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)
local ConfigLoader = require(Shared.ConfigLoader)
local VehicleRig = require(Shared.VehicleRig)
local CarLook = require(Shared.CarLook)
local ExhaustStyles = require(Shared.ExhaustStyles)
local EngineSounds = require(Shared.EngineSounds)
local DriftControl = require(Shared.VehicleSim.DriftControl)
local EngineVoice = require(script.Parent.EngineVoice)

type VehicleState = Types.VehicleState

local EngineAudio = {}

-- The exhaust pop hooks (init.client wires them to ExhaustPops): a fast
-- lift starts a burst, rev 0..1 by how high the revs were
-- (ExhaustStyles.revFactor), over 1 with the exhaust hot; the throttle going
-- back on cuts what is left of it; a single pop on a shift or the limiter.
EngineAudio.onLift = nil :: ((model: Model, rev: number) -> ())?
EngineAudio.onCut = nil :: ((model: Model) -> ())?
EngineAudio.onSingle = nil :: ((model: Model) -> ())?
-- A lift with the car sideways: the exhaust style's drift flutter, in place
-- of onLift's burst (cut by onCut the same way).
EngineAudio.onFlutter = nil :: ((model: Model) -> ())?

local voice: EngineVoice.Voice? = nil
local carId: string? = nil

-- Event state.
local rng = Random.new()
local clock = 0 -- simulated seconds since attach
local lastGear = 1
local lastLoad = 0
-- When the throttle was last up: a lift is read the way the sim reads one
-- (DriftControl.liftStep), so a gamepad trigger's lift counts too.
local liftState = DriftControl.newLift()
local shiftAt = -math.huge
local blipAt = -math.huge
local punch = 0 -- rpm the note sits over it after the throttle goes on
local heardLoad = 0 -- the throttle the engine hears, eased (lift tapers off)
local heardGain = 0
local ignition = 0 -- 0 before the engine has started, 1 once it runs (fades in)
local caughtAt: number? = nil
local boost = 0
local valveAt = -math.huge
local heat = 0 -- how hot the exhaust is, 0 to 1
local knock: Sound? = nil
local valve: Sound? = nil
local stopping: Sound? = nil -- the engine stopping, loaded while it still runs
local chassisPart: BasePart? = nil
local attached: Model? = nil
local lastSimRpm = 0
-- The garage exhaust's sound profile (CosmeticsConfig: engineVolume scales
-- the engine, crackleChance the single pops' chances), read from the driven
-- car's Look and kept current while driving.
local exhaustVolume = 1
local exhaustCrackle = 1
local lookConn: RBXScriptConnection? = nil

local function enginePref(): number
	local pref = Players.LocalPlayer:GetAttribute("AudioEngine")
	return if type(pref) == "number" then math.clamp(pref, 0, 1) else 1
end

local function oneShot(part: BasePart, name: string, id: string): Sound
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = id
	s.RollOffMaxDistance = 120
	s.Parent = part
	return s
end

local function strike(s: Sound?, volume: number, pitch: number)
	if s then
		s.Volume = volume * enginePref()
		s.PlaybackSpeed = pitch
		s.TimePosition = 0
		s:Play()
	end
end

-- `model` is a car of ours: its CarId picks the engine and its Look the
-- exhaust. `onPart`: that car is worn by a kit car (client KitHud), whose part
-- the sounds go on.
function EngineAudio.attach(model: Model, onPart: BasePart?)
	EngineAudio.detach()
	local id = model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	carId = if type(id) == "string" then id else nil
	local cfg = ConfigLoader.forCar(carId)
	if not cfg.effects.enabled then
		return
	end
	local chassis = onPart or VehicleRig.handles(model).chassis
	chassisPart = chassis
	attached = model
	local function readLook()
		local item = CarLook.item(CarLook.decode(model:GetAttribute(CarLook.ATTRIBUTE)), "exhaust")
		exhaustVolume = item.engineVolume or 1
		exhaustCrackle = item.crackleChance or 1
	end
	readLook()
	lookConn = model:GetAttributeChangedSignal(CarLook.ATTRIBUTE):Connect(readLook)
	voice = EngineVoice.new(chassis, carId)
	local set = EngineSounds.forCar(carId)
	knock = oneShot(chassis, "Engine_knock", EngineSounds.acts.knock)
	valve = if set.turbo then oneShot(chassis, "Engine_valve", set.turbo.valve) else nil

	-- Ignition: the chime now, the starter a moment later; the engine stays
	-- silent until it has cranked (update brings it in).
	local audio = cfg.effects.engineAudio
	stopping = if audio.offSoundId ~= "" then oneShot(chassis, "Engine_off", audio.offSoundId) else nil
	if audio.chimeSoundId ~= "" then
		local chime = oneShot(chassis, "Engine_chime", audio.chimeSoundId)
		chime.Volume = audio.chimeVolume
		chime:Play()
		task.delay(audio.chimeSeconds, function()
			if chime.Parent then
				chime:Destroy()
			end
		end)
	end
	if audio.startSoundId ~= "" then
		local start = oneShot(chassis, "Engine_start", audio.startSoundId)
		start.Volume = audio.startVolume
		task.delay(audio.startDelaySeconds, function()
			if start.Parent then
				start:Play()
			end
		end)
		start.Ended:Once(function()
			start:Destroy()
		end)
	end
end

-- `slide`: how loose the revs are, 0 to 1 (KitRevs); a car of ours leaves it.
function EngineAudio.update(state: VehicleState, dt: number, slide: number?)
	local v = voice
	if not v then
		return
	end
	local cfg = ConfigLoader.forCar(carId)
	local audio = cfg.effects.engineAudio
	local drive = cfg.drivetrain
	local A = EngineSounds.acts
	local set, car = EngineSounds.forCar(carId)
	local simRpm = state.rpm
	local kmh = math.abs(state.speedKmh)
	local loose = slide or 0
	local span = math.max(drive.redlineRpm - drive.idleRpm, 1)
	-- The pedals swap meaning in reverse (Drivetrain), so the brake is the
	-- engine's load there; otherwise reversing sounds like lifting off.
	local throttle = math.clamp(if state.gear == -1 then state.brake else state.throttle, 0, 1)
	clock += dt

	-- Punch: the note kicks over the revs when the throttle goes on, less the
	-- faster the car goes and the less room there is under the redline.
	local pressed = throttle - lastLoad
	if pressed > 0 then
		local fade = math.clamp((kmh - audio.punchFullKmh) / (audio.punchFadeKmh - audio.punchFullKmh), 0, 1)
		local factor = 1 - (1 - audio.punchMinFactor) * fade
		local room = math.clamp((drive.redlineRpm - simRpm) / span, 0, 1)
		punch = math.min(audio.punchRpm, punch + audio.punchRpm * pressed * factor * room)
	end
	punch *= math.exp(-dt / math.max(audio.punchDecaySeconds, 1e-3))

	-- The engine catches after the starter has cranked, flares and settles.
	local flare = 0
	if clock >= audio.startDelaySeconds + audio.crankSeconds then
		local caught = caughtAt or clock
		caughtAt = caught
		ignition = math.min(1, ignition + dt / math.max(audio.fadeSeconds, 1e-3))
		flare = A.startFlareRpm * math.exp(-(clock - caught) / A.startFlareSeconds)
	end

	-- Lifting tapers off; pressing comes in quickly.
	local loadTau = if throttle > heardLoad then audio.loadAttackSeconds else audio.loadReleaseSeconds
	heardLoad += (throttle - heardLoad) * (1 - math.exp(-dt / math.max(loadTau, 1e-3)))

	-- The turbo fills with revs and gas, and empties when it is let go.
	if set.turbo then
		local want = heardLoad * math.clamp((simRpm - A.boostFromRpm) / (A.boostFullRpm - A.boostFromRpm), 0, 1)
		boost += (want - boost) * (1 - math.exp(-dt / (if want > boost then A.boostUpSeconds else A.boostDownSeconds)))
	end
	local function blowOff(share: number)
		if set.turbo and boost >= A.valveBoost and clock - valveAt >= A.valveEverySeconds then
			valveAt = clock
			strike(valve, set.turbo.valveVolume * share * boost, rng:NextNumber(0.94, 1.06))
		end
	end

	-- Gear changes into or out of reverse are not shifts.
	local gear = state.gear
	local shiftedUp, droppedOne = false, false
	if gear >= 1 and lastGear >= 1 and gear ~= lastGear and loose < 0.5 then
		if gear > lastGear then
			shiftedUp = true
			if throttle >= 0.1 then
				shiftAt = clock
			end
			if throttle >= A.knockThrottle then
				strike(knock, A.knockVolume, rng:NextNumber(0.9, 1.02))
				blowOff(0.6)
			end
		elseif throttle < 0.1 then
			blipAt = clock
			droppedOne = true
		end
	end
	lastGear = gear

	-- The exhaust heats up held at high revs on the gas.
	if throttle > 0.6 and simRpm >= A.heatRpm then
		heat = math.min(1, heat + dt / A.heatSeconds)
	else
		heat *= math.exp(-dt / A.coolSeconds)
	end

	local model = attached
	if model then
		local fast = simRpm >= audio.crackleMinRpm and kmh >= audio.crackleMinKmh
		local lifted = DriftControl.liftStep(liftState, throttle, audio.crackleLiftFrom, cfg.drift.liftTo, cfg.drift.liftWindowSeconds, dt)
		-- In a slide the lift flutters instead (feathering mid-drift).
		local sideways = math.abs(state.driftAngleDeg) >= audio.driftFlutterFromDeg and kmh >= audio.driftFlutterMinKmh
		if lifted then
			blowOff(1)
			if sideways and EngineAudio.onFlutter then
				EngineAudio.onFlutter(model)
			elseif fast and EngineAudio.onLift then
				local rev = ExhaustStyles.revFactor(simRpm, audio.crackleMinRpm, drive.redlineRpm, audio.crackleRevFloor)
				EngineAudio.onLift(model, rev * (1 + A.heatMore * heat))
			end
		end
		-- Back on the throttle cancels what is left of a burst.
		if throttle >= 0.1 and lastLoad < 0.1 and EngineAudio.onCut then
			EngineAudio.onCut(model)
		end
		-- Single pops: a gear dropped off the gas at speed; and, off by
		-- default, an upshift from high rpm and now and then on the limiter
		-- (the exhaust's crackleChance scales those two).
		if EngineAudio.onSingle then
			if droppedOne and kmh >= A.downshiftPopKmh and rng:NextNumber() < A.downshiftPop then
				EngineAudio.onSingle(model)
			elseif shiftedUp and lastSimRpm >= audio.crackleShiftRpm and rng:NextNumber() < audio.crackleShiftChance * exhaustCrackle then
				EngineAudio.onSingle(model)
			end
			local onLimiter = simRpm >= drive.redlineRpm - audio.limiterBandRpm and throttle > 0.5
			if onLimiter and rng:NextNumber() < audio.crackleLimiterPerSecond * exhaustCrackle * dt then
				EngineAudio.onSingle(model)
			end
		end
	end
	lastLoad = throttle
	lastSimRpm = simRpm

	local rpm = simRpm + punch + flare
	local gain, pitch = 1, 1
	local sinceShift = clock - shiftAt
	if sinceShift < audio.shiftDipSeconds then
		gain = audio.shiftDipGain
	elseif sinceShift < audio.shiftDipSeconds + 4 * A.shiverSeconds then
		local after = sinceShift - audio.shiftDipSeconds
		rpm += A.shiverRpm * math.exp(-after / A.shiverSeconds) * math.sin(2 * math.pi * A.shiverHz * after)
	end
	local sinceBlip = clock - blipAt
	if sinceBlip < audio.blipRiseSeconds + audio.blipFallSeconds then
		local b = if sinceBlip < audio.blipRiseSeconds
			then sinceBlip / audio.blipRiseSeconds
			else 1 - (sinceBlip - audio.blipRiseSeconds) / audio.blipFallSeconds
		pitch = 1 + audio.blipPitch * b
		gain *= 1 + 0.3 * b
	end
	if simRpm >= drive.redlineRpm - audio.limiterBandRpm and throttle > 0.5 then
		-- Each cut eases in and out (a raised cosine) rather than switching:
		-- the hard square wave buzzed.
		local cut = 0.5 - 0.5 * math.cos(2 * math.pi * ((clock * audio.limiterHz) % 1))
		gain *= 1 - (1 - audio.limiterDipGain) * cut
		pitch *= 1 - audio.limiterPitchDip * cut
	end
	-- The idle's unevenness, gone a little above idle.
	local idling = math.clamp(1 - (rpm - drive.idleRpm) / 700, 0, 1)
	rpm += car.lope * idling * (math.sin(clock * 9.1) + 0.7 * math.sin(clock * 23.7 + math.sin(clock * 1.3)))
	rpm = math.clamp(rpm, drive.idleRpm * 0.92, drive.redlineRpm)

	-- A few frames of smoothing so a stab of throttle does not click.
	heardGain += (gain * ignition - heardGain) * (1 - math.exp(-dt / math.max(audio.gainSmoothSeconds, 1e-3)))
	v:play(rpm * pitch, math.clamp((rpm - drive.idleRpm) / span, 0, 1), heardLoad, heardGain * exhaustVolume, boost, dt)
end

-- `onPart`: only if it is that part's engine (a kit car left for a car of ours,
-- whose engine may have started already).
function EngineAudio.detach(onPart: BasePart?)
	if onPart and chassisPart ~= onPart then
		return
	end
	-- The engine stopping, left on the car to finish playing.
	local off = stopping
	if off and off:IsDescendantOf(workspace) and ignition > 0 then
		off.Ended:Once(function()
			off:Destroy()
		end)
		strike(off, ConfigLoader.forCar(carId).effects.engineAudio.offVolume, 1)
	elseif off then
		off:Destroy()
	end
	stopping = nil
	if voice then
		voice:destroy()
		voice = nil
	end
	if knock then
		knock:Destroy()
	end
	if valve then
		valve:Destroy()
	end
	knock, valve = nil, nil
	if lookConn then
		lookConn:Disconnect()
		lookConn = nil
	end
	chassisPart, attached, carId = nil, nil, nil
	exhaustVolume, exhaustCrackle = 1, 1
	lastSimRpm, lastGear, lastLoad = 0, 1, 0
	liftState = DriftControl.newLift()
	shiftAt, blipAt, valveAt = -math.huge, -math.huge, -math.huge
	punch, heardLoad, heardGain, ignition, boost, heat, clock = 0, 0, 0, 0, 0, 0, 0
	caughtAt = nil
end

return EngineAudio
