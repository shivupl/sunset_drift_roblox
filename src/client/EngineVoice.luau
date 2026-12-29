--!strict
-- One engine, playing: the recordings of its set (Shared.EngineSounds) on a
-- part, at the revs, load and loudness it is told each frame. The driver's
-- car (EngineAudio), the garage's REV (Garage/Rev) and other players' cars
-- (NearbyCars) each have one.
--
-- Every recording is a Sound; the two around the revs play, on the gas and
-- off it, and the rest are paused, so two to four play at a time. They share a
-- SoundGroup, which has the tone and the warmth on it once.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local EngineSounds = require(Shared.EngineSounds)
local EngineMix = require(Shared.EngineMix)

local EngineVoice = {}
EngineVoice.__index = EngineVoice

-- Recordings that would not load here: left out of every ladder from then on.
local failed: { [string]: boolean } = {}

type Playing = { sound: Sound, rpm: number }
type Fields = {
	part: BasePart,
	set: EngineSounds.Set,
	car: EngineSounds.Car,
	group: SoundGroup,
	eq: EqualizerSoundEffect,
	drive: DistortionSoundEffect,
	loops: { [string]: Playing },
	whistle: Sound?,
	volumes: { [string]: number },
	load: number,
	inside: number,
	dead: boolean,
}
export type Voice = typeof(setmetatable({} :: Fields, EngineVoice))

local function without(ladder: { EngineSounds.Loop }): { EngineSounds.Loop }
	local kept = {}
	for _, l in ladder do
		if not failed[l.id] then
			table.insert(kept, l)
		end
	end
	return kept
end

local function sound(voice: Fields, name: string, id: string): Sound
	local s = Instance.new("Sound")
	-- "Engine_": what KitHud leaves alone when it hushes the kit's own.
	s.Name = "Engine_" .. name
	s.SoundId = id
	s.Looped = true
	s.Volume = 0
	s.RollOffMaxDistance = 120
	s.SoundGroup = voice.group
	s.Parent = voice.part
	return s
end

-- `carId`'s engine, on `part`, silent until `set` is called.
function EngineVoice.new(part: BasePart, carId: string?): Voice
	local set, car = EngineSounds.forCar(carId)
	local group = Instance.new("SoundGroup")
	group.Name = "EngineVoice"
	group.Volume = 1
	local drive = Instance.new("DistortionSoundEffect")
	drive.Level = 0
	drive.Priority = 2
	drive.Parent = group
	local eq = Instance.new("EqualizerSoundEffect")
	eq.LowGain, eq.MidGain, eq.HighGain = 0, 0, 0
	eq.Priority = 1
	eq.Parent = group
	group.Parent = SoundService
	local fields: Fields = {
		part = part,
		set = { on = without(set.on), off = without(set.off), turbo = set.turbo },
		car = car,
		group = group,
		eq = eq,
		drive = drive,
		loops = {},
		whistle = nil,
		volumes = {},
		load = 0,
		inside = 0,
		dead = false,
	}
	local made: { Sound } = {}
	for _, ladder in { fields.set.on, fields.set.off } do
		for _, l in ladder do
			if not fields.loops[l.id] then
				local s = sound(fields, tostring(l.rpm), l.id)
				fields.loops[l.id] = { sound = s, rpm = l.rpm }
				table.insert(made, s)
			end
		end
	end
	if set.turbo then
		fields.whistle = sound(fields, "whistle", set.turbo.whistle)
	end
	local self = setmetatable(fields, EngineVoice)
	task.spawn(function()
		local lost = false
		ContentProvider:PreloadAsync(made, function(id: string, status: Enum.AssetFetchStatus)
			if status == Enum.AssetFetchStatus.Failure or status == Enum.AssetFetchStatus.TimedOut then
				failed[id] = true
				lost = true
				warn(`[EngineVoice] {id} did not load ({status.Name}); its neighbours cover it`)
			end
		end)
		if lost and not self.dead then
			self.set = { on = without(set.on), off = without(set.off), turbo = set.turbo }
		end
	end)
	return self
end

-- Whether the camera is in the car (first person): the outside is muffled.
local function cameraInside(part: BasePart): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - part.Position).Magnitude < EngineSounds.cabin.withinStuds
end

-- This frame: `rpm` on the dial, `u` how far up it is (0 idle to 1 redline),
-- `load` 0 to 1, `gain` over everything, `boost` the turbo's 0 to 1.
function EngineVoice.play(self: Voice, rpm: number, u: number, load: number, gain: number, boost: number, dt: number)
	if self.dead then
		return
	end
	local S = EngineSounds
	local heard = rpm * self.car.revs
	local pref = Players.LocalPlayer:GetAttribute("AudioEngine")
	local loud = gain * self.car.gain * (if type(pref) == "number" then math.clamp(pref, 0, 1) else 1)
	local inside = if cameraInside(self.part) then 1 else 0
	self.inside += (inside - self.inside) * (1 - math.exp(-dt / S.cabin.seconds))
	loud *= 1 + (S.cabin.gain - 1) * self.inside
	local d = S.drive.off + (S.drive.on - S.drive.off) * load
	self.drive.Level = d
	loud *= EngineMix.driveGain(d)
	local function tone(i: number): number
		return S.tone.off[i] + (S.tone.on[i] - S.tone.off[i]) * load + self.car.tone[i] + S.cabin.tone[i] * self.inside
	end
	self.eq.LowGain, self.eq.MidGain, self.eq.HighGain = tone(1), tone(2), tone(3)

	EngineMix.volumes(self.set, heard, load, u, self.volumes)
	for id, l in self.loops do
		local v = self.volumes[id] or 0
		local s = l.sound
		local on = v >= S.silentUnder and loud > 1e-4
		if on then
			s.Volume = v * loud
			s.PlaybackSpeed = heard / l.rpm
		end
		if s.Playing ~= on then
			s.Playing = on
		end
	end
	local w, turbo = self.whistle, self.set.turbo
	if w and turbo then
		w.Volume = turbo.whistleLevel / turbo.whistleRms * boost * boost * loud
		w.PlaybackSpeed = 0.7 + 0.55 * boost
		local on = boost > 0.1 and loud > 1e-4
		if w.Playing ~= on then
			w.Playing = on
		end
	end
end

function EngineVoice.destroy(self: Voice)
	if self.dead then
		return
	end
	self.dead = true
	for _, l in self.loops do
		l.sound:Destroy()
	end
	if self.whistle then
		self.whistle:Destroy()
	end
	self.group:Destroy()
end

return EngineVoice
