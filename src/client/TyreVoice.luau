--!strict
-- One car's tyres, heard: the scrub and squeal of a slide, sand, and the
-- chirps (Shared.TyreSounds has the levels and why). KitHud and DriftEffects
-- have one for the driver's car, NearbyCars for other players'.
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local TyreSounds = require(Shared.TyreSounds)

local TyreVoice = {}
TyreVoice.__index = TyreVoice

-- How often it looks at what is under the car, seconds, and how far down.
local LOOK_EVERY = 0.2
-- (its seat or chassis sits about 3 over the road: nothing this near is a jump).
local LOOK_STUDS = 8

type One = { sound: Sound, loop: TyreSounds.Loop, level: number }
type Fields = {
	set: number, -- which of TyreSounds.sets it holds
	part: BasePart,
	car: Instance,
	scrub: One,
	squeal: One, -- (silent in a set without one)
	sand: One,
	chirp: Sound,
	clock: number,
	looked: number,
	onSand: boolean,
	flying: boolean,
	wayAt: { number }, -- when it was last well sideways: left, right
	chirped: number,
	launched: boolean,
	params: RaycastParams,
}
export type Voice = typeof(setmetatable({} :: Fields, TyreVoice))

local rng = Random.new()

local NONE: TyreSounds.Loop = { id = "", rms = 1, level = 0 }

-- One tone for every car's tyres (the picked set's, put on in `play`).
local function group(): SoundGroup
	local g = SoundService:FindFirstChild("TyreVoices")
	if g and g:IsA("SoundGroup") then
		return g
	end
	local made = Instance.new("SoundGroup")
	made.Name = "TyreVoices"
	made.Volume = 1
	local eq = Instance.new("EqualizerSoundEffect")
	eq.Parent = made
	made.Parent = SoundService
	return made
end

local function tone(set: TyreSounds.Set)
	local eq = group():FindFirstChildOfClass("EqualizerSoundEffect")
	if eq then
		eq.LowGain, eq.MidGain, eq.HighGain = set.tone[1], set.tone[2], set.tone[3]
	end
end

local function sound(part: BasePart, name: string, id: string, looped: boolean): Sound
	local s = Instance.new("Sound")
	-- "Own_": what KitHud leaves alone when it hushes the kit's own.
	s.Name = "Own_" .. name
	s.SoundId = id
	s.Looped = looped
	s.Volume = 0
	s.RollOffMaxDistance = 120
	s.SoundGroup = group()
	s.Parent = part
	return s
end

function TyreVoice.new(part: BasePart, car: Instance): Voice
	local function one(name: string, loop: TyreSounds.Loop): One
		return { sound = sound(part, name, loop.id, true), loop = loop, level = 0 }
	end
	local set, at = TyreSounds.set(Players.LocalPlayer:GetAttribute(TyreSounds.choice))
	tone(set)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { car }
	return setmetatable({
		set = at,
		part = part,
		car = car,
		scrub = one("Scrub", set.scrub),
		squeal = one("Squeal", set.squeal or NONE),
		sand = one("Sand", TyreSounds.sand),
		chirp = sound(part, "Chirp", TyreSounds.chirp.id, false),
		clock = rng:NextNumber(0, 100),
		looked = 0,
		onSand = false,
		flying = false,
		wayAt = { -math.huge, -math.huge },
		chirped = -math.huge,
		launched = false,
		params = params,
	} :: Fields, TyreVoice)
end

-- Another set picked while driving: the same voices, other recordings.
local function change(self: Voice, set: TyreSounds.Set, at: number)
	self.set = at
	tone(set)
	for one, loop in { [self.scrub] = set.scrub, [self.squeal] = set.squeal or NONE } do
		one.loop = loop
		one.sound.Playing = false
		one.sound.SoundId = loop.id
		one.sound.TimePosition = 0
	end
end

local function chirp(self: Voice, share: number)
	local C = TyreSounds.chirp
	if share <= 0 or self.clock - self.chirped < C.everySeconds or self.onSand then
		return
	end
	self.chirped = self.clock
	local cut = C.cuts[rng:NextInteger(1, #C.cuts)]
	local s = self.chirp
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(cut[1], cut[2])
	s.PlaybackSpeed = rng:NextNumber(C.pitch[1], C.pitch[2])
	s.Volume = C.volume * share
	s.TimePosition = cut[1]
	s:Play()
end

-- This frame. `angleDeg` signed; `spinKmh` how much faster than the road the
-- driven wheels turn; `down` false with the wheels off the ground.
function TyreVoice.play(self: Voice, angleDeg: number, kmh: number, spinKmh: number, down: boolean, gain: number, dt: number)
	self.clock += dt
	if self.clock - self.looked > LOOK_EVERY then
		self.looked = self.clock
		local hit = workspace:Raycast(self.part.Position, Vector3.yAxis * -LOOK_STUDS, self.params)
		-- The dunes are terrain; the sand beside the road is parts.
		self.onSand = hit ~= nil and (hit.Instance:IsA("Terrain") or hit.Material == Enum.Material.Sand)
		self.flying = hit == nil
	end
	local loud = gain * TyreSounds.gain(Players.LocalPlayer:GetAttribute(TyreSounds.attribute))
	local set, at = TyreSounds.set(Players.LocalPlayer:GetAttribute(TyreSounds.choice))
	if at ~= self.set then
		change(self, set, at)
	end
	down = down and not self.flying
	local scrub, squeal, sand = 0, 0, 0
	if down then
		scrub, squeal, sand = TyreSounds.levels(angleDeg, kmh, spinKmh, self.onSand)
	end
	local t = self.clock
	-- Two slow waves that never line up, one for each half.
	local w1 = math.sin(t * 2.3) * 0.6 + math.sin(t * 5.9 + 1) * 0.4
	local w2 = math.sin(t * 3.1 + 2) * 0.6 + math.sin(t * 7.7) * 0.4
	local function step(one: One, want: number, wave: number, pitch: { number }, up: number)
		local tau = if want > one.level then TyreSounds.attack else TyreSounds.release
		one.level += (want - one.level) * (1 - math.exp(-dt / tau))
		local s = one.sound
		if one.level < 0.01 or one.loop == NONE then
			if s.Playing then
				s.Playing = false
			end
			return
		end
		s.Volume = one.loop.level / one.loop.rms * one.level * (1 + TyreSounds.levelWander * wave) * loud
		s.PlaybackSpeed = (pitch[1] + (pitch[2] - pitch[1]) * up) * (1 + TyreSounds.wander * wave)
		if not s.Playing then
			s.Playing = true
		end
	end
	local fast = math.clamp(kmh / 140, 0, 1)
	step(self.scrub, scrub, w1, set.scrubPitch, fast)
	step(self.squeal, squeal, w2, set.squealPitch, fast)
	step(self.sand, sand, w1, TyreSounds.sandPitch, fast)

	-- Swapping sides, and spinning up from rest.
	local C = TyreSounds.chirp
	local rolling = math.abs(angleDeg) < 100
	if down and rolling and math.abs(angleDeg) >= C.swapDeg and kmh >= C.fromKmh then
		local mine, other = if angleDeg > 0 then 1 else 2, if angleDeg > 0 then 2 else 1
		if self.clock - self.wayAt[other] < C.withinS and self.wayAt[mine] < self.wayAt[other] then
			chirp(self, loud * set.chirp)
		end
		self.wayAt[mine] = self.clock
	end
	if kmh < C.launchUnderKmh and spinKmh > C.launchSpinKmh then
		if not self.launched then
			self.launched = true
			chirp(self, loud * set.chirp * 0.8)
		end
	elseif spinKmh < 3 then
		self.launched = false
	end
end

function TyreVoice.destroy(self: Voice)
	self.scrub.sound:Destroy()
	self.squeal.sound:Destroy()
	self.sand.sound:Destroy()
	self.chirp:Destroy()
end

return TyreVoice
