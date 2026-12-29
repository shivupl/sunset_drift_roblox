--!strict
-- Other players' cars, heard (temp-sound, 2026-12-29). Until then a car driven
-- by anyone else made no sound at all but its horn: every engine here is
-- played on its own driver's client only.
--
-- The nearest few driven cars (EngineSounds.others) get an engine and tyres of
-- their own. Nothing is sent: the revs come from the car's speed through the
-- same pretend gearbox (KitGearbox, KitRevs), and the gas is guessed from
-- whether it is gaining speed or sliding. Their exhaust pops already come by
-- the server (ExhaustPops).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local EngineSounds = require(Shared.EngineSounds)
local KitGearbox = require(Shared.KitGearbox)
local KitRevs = require(Shared.KitRevs)
local KitTune = require(Shared.KitTune)
local VehicleRig = require(Shared.VehicleRig)
local CarLook = require(Shared.CarLook)
local EngineVoice = require(script.Parent.EngineVoice)
local TyreVoice = require(script.Parent.TyreVoice)

local NearbyCars = {}

local KMH_PER_STUD_S = 0.9144
-- The gas is guessed from its speed along its way: gaining this many km/h a
-- second is flat out, and it is eased over this long.
local FLAT_OUT_KMH_S = 14
local GUESS_SECONDS = 0.25

type Heard = {
	seat: BasePart,
	voice: EngineVoice.Voice,
	tyres: TyreVoice.Voice,
	box: KitGearbox.State,
	revs: KitRevs.State,
	kmh: number,
	gain: number,
	gas: number,
	fade: number,
}

local heard: { [BasePart]: Heard } = {}

-- The car a seat belongs to, and the car of ours that says what it is (the
-- same one, or the one a kit car wears). nil: not a car's driving seat.
local function carOf(seat: BasePart): (Model?, Model?)
	local cars = workspace:FindFirstChild("Cars")
	if seat.Name == "DriveSeat" then
		local car = seat.Parent
		local from = car and car:GetAttribute("DressFrom")
		local ours = if cars and type(from) == "string" then cars:FindFirstChild(from) else nil
		if car and car:IsA("Model") and ours and ours:IsA("Model") then
			return car, ours
		end
		return nil, nil
	end
	local model: Instance? = seat
	while model and model.Parent ~= cars do
		model = model.Parent
	end
	if not model or not model:IsA("Model") then
		return nil, nil
	end
	local ok, handles = pcall(VehicleRig.handles, model)
	if ok and handles.seat == seat then
		return model, model
	end
	return nil, nil
end

local function drop(h: Heard)
	h.voice:destroy()
	h.tyres:destroy()
	heard[h.seat] = nil
end

local function choose()
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local O = EngineSounds.others
	local near: { { seat: BasePart, away: number } } = {}
	for _, player in Players:GetPlayers() do
		if player ~= Players.LocalPlayer then
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			local seat = hum and hum.SeatPart
			if seat then
				local away = (seat.Position - camera.CFrame.Position).Magnitude
				if away < O.withinStuds then
					table.insert(near, { seat = seat, away = away })
				end
			end
		end
	end
	table.sort(near, function(a, b)
		return a.away < b.away
	end)
	local most = if UserInputService.TouchEnabled then O.mostTouch else O.most
	local keep: { [BasePart]: boolean } = {}
	local n = 0
	for _, one in near do
		if n >= most then
			break
		end
		if heard[one.seat] then
			keep[one.seat] = true
			n += 1
			continue
		end
		local car, ours = carOf(one.seat)
		local cfg = KitTune.gearbox
		if car and ours and cfg then
			local id = ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
			local item = CarLook.item(CarLook.decode(ours:GetAttribute(CarLook.ATTRIBUTE)), "exhaust")
			heard[one.seat] = {
				seat = one.seat,
				voice = EngineVoice.new(one.seat, if type(id) == "string" then id else nil),
				tyres = TyreVoice.new(one.seat, car),
				box = KitGearbox.new(cfg),
				revs = KitRevs.new(),
				kmh = one.seat.AssemblyLinearVelocity.Magnitude * KMH_PER_STUD_S,
				gain = item.engineVolume or 1,
				gas = 0,
				fade = 0,
			}
			keep[one.seat] = true
			n += 1
		end
	end
	for seat, h in heard do
		if not keep[seat] then
			drop(h)
		end
	end
end

local function step(dt: number)
	local cfg = KitTune.gearbox
	if not cfg or dt <= 0 then
		return
	end
	for _, h in heard do
		local seat = h.seat
		if not seat.Parent then
			drop(h)
			continue
		end
		local velocity = seat.AssemblyLinearVelocity
		local kmh = velocity.Magnitude * KMH_PER_STUD_S
		local along = velocity:Dot(seat.CFrame.LookVector)
		local angle = if kmh > 5 then math.deg(math.atan2(velocity:Dot(seat.CFrame.RightVector), along)) else 0
		local reverse = kmh > 5 and kmh < 60 and math.abs(angle) > 165
		if reverse then
			angle = 0
		end
		KitGearbox.step(h.box, cfg, kmh, kmh, reverse, dt)
		-- Sideways it loses speed on the gas, so a slide it keeps up counts.
		local gaining = math.clamp((kmh - h.kmh) / dt / FLAT_OUT_KMH_S, -1, 1)
		local slide = math.clamp((math.abs(angle) - 15) / 20, 0, 1)
		local want = math.clamp(gaining + slide * 0.9, 0, 1)
		h.kmh = kmh
		h.gas += (want - h.gas) * (1 - math.exp(-dt / GUESS_SECONDS))
		h.fade = math.min(1, h.fade + dt / 0.4)
		local rpm = KitRevs.step(h.revs, KitRevs.config, h.box.rpm, h.gas, angle, kmh, cfg.redlineRpm, dt)
		local gain = EngineSounds.others.gain * h.fade
		h.voice:play(rpm, (rpm - cfg.idleRpm) / (cfg.redlineRpm - cfg.idleRpm), h.gas, gain * h.gain, 0, dt)
		h.tyres:play(angle, kmh, 0, true, gain, dt)
	end
end

function NearbyCars.start()
	RunService.RenderStepped:Connect(step)
	task.spawn(function()
		while true do
			choose()
			task.wait(EngineSounds.others.lookEverySeconds)
		end
	end)
end

return NearbyCars
