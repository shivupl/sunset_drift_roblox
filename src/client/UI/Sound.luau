--!strict
-- The UI's sounds, played from Theme.sound, for this player only. One Sound
-- per kind under SoundService in the "UI" group (the spec §5.2: UI sounds
-- have their own group, so a slider can turn them down), restarted on each
-- play so a burst of taps never piles up, its pitch varied a little each
-- time as the spec's table says. One that fails to load stays silent.
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Sound = {}

local GROUP_NAME = "UI"
local FOLDER_NAME = "UiSounds"

local sounds: { [string]: Sound } = {}
local failed: { [string]: boolean } = {}
local rng = Random.new()
local started = false

-- Builds and preloads them; once. Called by the first screen that needs
-- one, before its first tap can.
function Sound.start()
	if started then
		return
	end
	started = true
	local group = SoundService:FindFirstChild(GROUP_NAME)
	if not group or not group:IsA("SoundGroup") then
		local g = Instance.new("SoundGroup")
		g.Name = GROUP_NAME
		g.Parent = SoundService
		group = g
	end
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	local list: { Instance } = {}
	for kind, def in Theme.sound do
		local s = Instance.new("Sound")
		s.Name = kind
		s.SoundId = def.id
		s.Volume = def.volume
		s.SoundGroup = group :: SoundGroup
		s.Parent = folder
		sounds[kind] = s
		table.insert(list, s)
	end
	folder.Parent = SoundService
	task.spawn(function()
		ContentProvider:PreloadAsync(list, function(id: string, status: Enum.AssetFetchStatus)
			if status ~= Enum.AssetFetchStatus.Success then
				failed[id] = true
			end
		end)
	end)
end

-- Plays one of Theme.sound from its start.
function Sound.play(kind: string)
	Sound.start()
	local s = sounds[kind]
	local def = Theme.sound[kind]
	if not s or not def or failed[s.SoundId] or def.volume <= 0 then
		return
	end
	local pref = game:GetService("Players").LocalPlayer:GetAttribute("AudioUi")
	local mult = if type(pref) == "number" then math.clamp(pref, 0, 1) else 1
	if def.volume * mult <= 0 then
		return
	end
	s.Volume = def.volume * mult
	s.PlaybackSpeed = 1 + rng:NextNumber(-def.pitch, def.pitch)
	s.TimePosition = 0
	s:Play()
end

return Sound
