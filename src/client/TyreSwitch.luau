--!strict
-- The TYRES button: one tap, the next tyre sound (Shared.TyreSounds.sets; the
-- owner, 2026-12-30: "make some options for the tire sounds ... make a toggle
-- button on the hud for them"). It stands on LIGHT's right, for the same
-- players and in Studio, and says which one is on. Standing still, a tap also
-- plays the new one for a moment, so they can be gone through while parked.
-- It goes once one is picked.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local TyreSounds = require(Shared:WaitForChild("TyreSounds"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))

local TyreSwitch = {}

-- On LIGHT's right, in the row ADMIN and LIGHT make.
local S = { left = 168, width = 132, at = 0.62 }
-- The taste of one while parked: how long, its fade, and what counts as parked.
local TASTE = { seconds = 1.6, fade = 0.35, underKmh = 8 }

local player = Players.LocalPlayer

function TyreSwitch.start()
	local screen = Instance.new("ScreenGui")
	screen.Name = "TyreSwitch"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 89 -- as LIGHT's
	screen.IgnoreGuiInset = true
	screen.Enabled = false

	local button = Instance.new("TextButton")
	button.Name = "Next"
	button.FontFace = Theme.type.label.font
	button.TextSize = Theme.type.label.size
	button.TextColor3 = Theme.color.text
	button.BackgroundColor3 = Theme.color.block
	button.BackgroundTransparency = Theme.alpha.block
	button.BorderSizePixel = 0
	button.AnchorPoint = Vector2.new(0, 0.5)
	button.Position = UDim2.new(0, S.left, S.at, 0)
	button.Size = UDim2.fromOffset(S.width, Theme.minTarget)
	Make.corner(button, Theme.radius.sm)
	Make.stroke(button, Theme.color.line, Theme.stroke.hair)
	button.Parent = screen

	local function draw()
		local set, n = TyreSounds.set(player:GetAttribute(TyreSounds.choice))
		button.Text = `TYRES {n}/{#TyreSounds.sets}  {set.name}`
	end
	draw()
	player:GetAttributeChangedSignal(TyreSounds.choice):Connect(draw)

	local tasting: { Sound } = {}
	local turn = 0
	local function taste()
		turn += 1
		local mine = turn
		for _, s in tasting do
			s:Destroy()
		end
		tasting = {}
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and root.AssemblyLinearVelocity.Magnitude * 0.28 * 3.6 > TASTE.underKmh then
			return -- sliding, or about to: the car itself plays it
		end
		local set = TyreSounds.set(player:GetAttribute(TyreSounds.choice))
		local gain = TyreSounds.gain(player:GetAttribute(TyreSounds.attribute))
		local function one(loop: TyreSounds.Loop?, pitch: { number })
			if not loop then
				return
			end
			local s = Instance.new("Sound")
			s.SoundId = loop.id
			s.Looped = true
			s.Volume = loop.level / loop.rms * gain
			s.PlaybackSpeed = (pitch[1] + pitch[2]) / 2
			-- (The cars' own tone; there once a car has been built.)
			local group = SoundService:FindFirstChild("TyreVoices")
			if group and group:IsA("SoundGroup") then
				s.SoundGroup = group
			end
			s.Parent = SoundService
			s:Play()
			table.insert(tasting, s)
		end
		one(set.scrub, set.scrubPitch)
		one(set.squeal, set.squealPitch)
		task.delay(TASTE.seconds, function()
			if mine ~= turn then
				return
			end
			for _, s in tasting do
				TweenService:Create(s, TweenInfo.new(TASTE.fade), { Volume = 0 }):Play()
			end
			task.wait(TASTE.fade)
			if mine == turn then
				for _, s in tasting do
					s:Destroy()
				end
				tasting = {}
			end
		end)
	end

	button.Activated:Connect(function()
		local _, n = TyreSounds.set(player:GetAttribute(TyreSounds.choice))
		player:SetAttribute(TyreSounds.choice, n % #TyreSounds.sets + 1)
		taste()
	end)

	local function allowed()
		local room = player:GetAttribute("PackShowOpen") == true or player:GetAttribute("CameraHeld") == true or player:GetAttribute("GarageOpen") == true
		screen.Enabled = (player:GetAttribute("Admin") == true or RunService:IsStudio()) and not room
	end
	for _, name in { "Admin", "GarageOpen", "PackShowOpen", "CameraHeld" } do
		player:GetAttributeChangedSignal(name):Connect(allowed)
	end
	allowed()
	screen.Parent = player:WaitForChild("PlayerGui")

	-- All of them ready, so the next one is heard on the tap.
	local ids = {}
	for _, set in TyreSounds.sets do
		table.insert(ids, set.scrub.id)
		if set.squeal then
			table.insert(ids, set.squeal.id)
		end
	end
	task.spawn(function()
		local sounds = {}
		for _, id in ids do
			local s = Instance.new("Sound")
			s.SoundId = id
			table.insert(sounds, s)
		end
		pcall(function()
			ContentProvider:PreloadAsync(sounds)
		end)
	end)
end

return TyreSwitch
