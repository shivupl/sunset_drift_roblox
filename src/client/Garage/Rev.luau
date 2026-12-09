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
-- (Rev.button). Sound only: the view's lights rose with the revs at first
-- and that went with the garage's other light effects (the owner,
-- 2026-11-11: "sparkles/light flashes etc" are "not great").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))

local Client = script.Parent.Parent
local ExhaustPops = require(Client:WaitForChild("ExhaustPops"))
local UI = Client:WaitForChild("UI")
local Loc = require(UI:WaitForChild("Loc"))
local Make = require(UI:WaitForChild("Make"))
local GarageColors = require(UI:WaitForChild("GarageColors"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))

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
		local enginePref = Players.LocalPlayer:GetAttribute("AudioEngine")
		local engineScale = if type(enginePref) == "number" then math.clamp(enginePref, 0, 1) else 1
		v.sound.Volume = audio.masterVolume * exhaustVolume * math.sqrt(power) * (rest + (rev.gain - rest) * level) * engineScale
		v.sound.PlaybackSpeed = (rpm / v.refRpm) ^ audio.pitchExponent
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

-- The button: REV, held (UI/Components/Button, lit gold while it is held).
-- It fills `slot`, the place the garage's screen keeps for it: over the
-- action, a finger's width clear of BUY (ref §8.2: the buy button stays
-- away from REV). A PC holds GarageConfig.rev.key too. `busy`: a sheet is
-- open, presses do nothing. It goes with the slot.
function Rev.button(slot: GuiObject, busy: () -> boolean): Button.Button
	local size = slot.AbsoluteSize
	local scale = 1
	local s = slot:FindFirstAncestorWhichIsA("GuiObject")
	local us = s and s:FindFirstChildOfClass("UIScale")
	if us then
		scale = us.Scale
	end
	local w, h = size.X / scale, size.Y / scale
	if w <= 0 or h <= 0 then
		w, h = slot.Size.X.Offset, slot.Size.Y.Offset
	end
	local style = slot:GetAttribute("RevStyle")
	-- "simple" (default garage pick, 2026-12-07): clean borderless smoked-dusk
	-- pill; each tap (or R on PC) triggers a short rev-up (Rev.blip) and shoots
	-- exhaust flames right after. The stylized hold-to-rev presets below
	-- (ember_*, rim_*, tacho, etc.) are preserved for the future Turbo Pack.
	if style == "simple" then
		local b: Button.Button
		local flashGen = 0
		local function triggerRev()
			if busy() then
				return
			end
			local dur = Rev.blip()
			flashGen += 1
			local gen = flashGen
			b.setHeld(true)
			task.delay(if dur > 0 then dur else 0.25, function()
				if flashGen == gen and b.root.Parent then
					b.setHeld(false)
				end
			end)
		end
		b = Button.new(slot, {
			text = Loc.t("garage.rev"),
			kind = "block",
			straight = true,
			-- Raised as the store's BACK is, when the garage is dressed so
			-- (Garage's GarageDress, 2026-12-09); its face stands over the box.
			raised = slot:GetAttribute("RevRaised") == true,
			tone = if slot:GetAttribute("RevRaised") == true then GarageColors.now().tile else nil,
			width = w,
			height = h - (if slot:GetAttribute("RevRaised") == true then Theme.raisedLift else 0),
			sound = "",
			onActivated = triggerRev,
		})
		b.root.Name = "Rev"
		b.label.TextSize = 15
		if slot:GetAttribute("RevRaised") == true then
			b.root.Position = UDim2.fromOffset(0, Theme.raisedLift)
		end
		local key = GarageConfig.rev.key
		local keyDown = UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
			if not processed and input.KeyCode == key then
				triggerRev()
			end
		end)
		b.root.Destroying:Once(function()
			keyDown:Disconnect()
			Rev.hold(false)
		end)
		return b
	end

	local kind: Button.Kind = "light"
	local straight = false
	local customStraight = style == "ember_clean"
		or style == "ember_accent"
		or style == "ember_text"
		or style == "rim_clean"
		or style == "rim_text"
		or style == "rim_bar"
		or style == "ember"
		or style == "ignition"
		or style == "tacho"
	if style == "pill" then
		kind = "block"
		straight = true
	elseif style == "orange" or customStraight then
		kind = "primary"
		straight = customStraight
	elseif style == "dusk" or style == "slant_pro" then
		kind = "block"
	end

	-- Helper to build the exhaust glyph from the shared garage icon sheet.
	local function exhaustGlyph(parent: GuiObject, size: number, color: Color3): ImageLabel
		local icon = Make.image(parent, "Icon", Make.art.garageIcons, color)
		local sheet, crop = Make.art.garageIconCell, Make.art.garageIconCrop
		icon.ImageRectSize = Vector2.new(sheet - 2 * crop, sheet - 2 * crop)
		icon.ImageRectOffset = Vector2.new(6 * sheet + crop, crop)
		icon.Size = UDim2.fromOffset(size, size)
		return icon
	end

	local onStyleHold: ((on: boolean) -> ())? = nil
	local b: Button.Button
	local keyHeld = false
	b = Button.new(slot, {
		text = Loc.t("garage.rev"),
		kind = kind,
		straight = straight,
		width = w,
		height = h,
		onHold = function(on: boolean)
			if on and busy() then
				return
			end
			Rev.hold(on)
			if onStyleHold then
				onStyleHold(on)
			end
		end,
	})
	b.root.Name = "Rev"

	local rpmConn: RBXScriptConnection? = nil
	if customStraight then
		b.label.Visible = false
		local face = Make.frame(b.root, "Face", Color3.new(1, 1, 1), 0)
		face.Size = UDim2.fromScale(1, 1)
		face.ClipsDescendants = true
		face.ZIndex = 2
		Make.corner(face, 10)

		if style == "ember_clean" then
			-- 1/6 (v1a): Pure borderless dusk-ember pill matching MY CARS —
			-- exhaust icon + bold italic cream REV, zero bottom bar or glow clutter.
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(64, 35, 42), Color3.fromRGB(27, 19, 34))
			grad.Rotation = 90
			grad.Parent = face

			local row = Make.frame(face, "Row")
			row.AnchorPoint = Vector2.new(0.5, 0.5)
			row.Position = UDim2.fromScale(0.5, 0.5)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, h)
			row.ZIndex = 3
			Make.list(row, false, 7)

			local icon = exhaustGlyph(row, 19, Theme.color.accent)
			icon.LayoutOrder = 1
			icon.ZIndex = 3

			local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.LayoutOrder = 2
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.Size = UDim2.fromOffset(0, h)
			lbl.TextSize = 16
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 134, 62), Color3.fromRGB(206, 72, 28))
					icon.ImageColor3 = Theme.color.ink
					lbl.TextColor3 = Theme.color.ink
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(64, 35, 42), Color3.fromRGB(27, 19, 34))
					icon.ImageColor3 = Theme.color.accent
					lbl.TextColor3 = Theme.color.text
				end
			end
		elseif style == "ember_accent" then
			-- 2/6 (v1b): Borderless dusk-ember pill + exhaust icon + REV + one
			-- crisp 2 px sunset-orange underline (no track or glow bloom).
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(62, 34, 42), Color3.fromRGB(27, 19, 34))
			grad.Rotation = 90
			grad.Parent = face

			local row = Make.frame(face, "Row")
			row.AnchorPoint = Vector2.new(0.5, 0.5)
			row.Position = UDim2.new(0.5, 0, 0.5, -1)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, h - 4)
			row.ZIndex = 3
			Make.list(row, false, 7)

			local icon = exhaustGlyph(row, 19, Theme.color.accent)
			icon.LayoutOrder = 1
			icon.ZIndex = 3

			local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.LayoutOrder = 2
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.Size = UDim2.fromOffset(0, h - 4)
			lbl.TextSize = 16
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			local line = Make.frame(face, "Line", Theme.color.accent, 0.1)
			line.AnchorPoint = Vector2.new(0.5, 1)
			line.Position = UDim2.new(0.5, 0, 1, -4)
			line.Size = UDim2.fromOffset(42, 2)
			line.ZIndex = 3
			Make.corner(line, 2)

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 134, 62), Color3.fromRGB(206, 72, 28))
					icon.ImageColor3 = Theme.color.ink
					lbl.TextColor3 = Theme.color.ink
					line.BackgroundColor3 = Theme.color.ink
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(62, 34, 42), Color3.fromRGB(27, 19, 34))
					icon.ImageColor3 = Theme.color.accent
					lbl.TextColor3 = Theme.color.text
					line.BackgroundColor3 = Theme.color.accent
				end
			end
			rpmConn = RunService.RenderStepped:Connect(function()
				local r = Rev.revs()
				line.Size = UDim2.fromOffset(math.floor(42 + (w - 64) * r), 2)
			end)
		elseif style == "ember_text" then
			-- 3/6 (v1c): Ultra-minimal borderless dusk-ember pill — text-only
			-- warm sunset-orange REV centered cleanly (zero icons or bars).
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(70, 38, 42), Color3.fromRGB(28, 19, 34))
			grad.Rotation = 45
			grad.Parent = face

			local lbl = Make.text(face, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.accentHi)
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.TextXAlignment = Enum.TextXAlignment.Center
			lbl.TextSize = 17
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 138, 66), Color3.fromRGB(214, 78, 30))
					lbl.TextColor3 = Theme.color.ink
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(70, 38, 42), Color3.fromRGB(28, 19, 34))
					lbl.TextColor3 = Theme.color.accentHi
				end
			end
		elseif style == "rim_clean" then
			-- 4/6 (v3a): Simple smoked-dusk glass + crisp 1.5 px orange rim +
			-- exhaust icon + bold cream REV (no meter or glow clutter).
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(40, 28, 50), Color3.fromRGB(22, 16, 30))
			grad.Rotation = 90
			grad.Parent = face
			local rim = Make.stroke(face, Theme.color.accent, 1.5, 0.22)

			local row = Make.frame(face, "Row")
			row.AnchorPoint = Vector2.new(0.5, 0.5)
			row.Position = UDim2.fromScale(0.5, 0.5)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, h)
			row.ZIndex = 3
			Make.list(row, false, 7)

			local icon = exhaustGlyph(row, 19, Theme.color.accent)
			icon.LayoutOrder = 1
			icon.ZIndex = 3

			local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.LayoutOrder = 2
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.Size = UDim2.fromOffset(0, h)
			lbl.TextSize = 16
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(78, 40, 44), Color3.fromRGB(36, 20, 34))
					rim.Color = Theme.color.gold
					rim.Transparency = 0
					icon.ImageColor3 = Theme.color.gold
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(40, 28, 50), Color3.fromRGB(22, 16, 30))
					rim.Color = Theme.color.accent
					rim.Transparency = 0.22
					icon.ImageColor3 = Theme.color.accent
				end
			end
		elseif style == "rim_text" then
			-- 5/6 (v3b): Purest rimmed #3 — dark smoked-dusk pill, thin orange
			-- rim, centered bold cream REV (no icon, no bars).
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(40, 28, 50), Color3.fromRGB(22, 16, 30))
			grad.Rotation = 90
			grad.Parent = face
			local rim = Make.stroke(face, Theme.color.accent, 1.5, 0.22)

			local lbl = Make.text(face, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.TextXAlignment = Enum.TextXAlignment.Center
			lbl.TextSize = 17
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 134, 62), Color3.fromRGB(206, 72, 28))
					rim.Color = Theme.color.gold
					rim.Transparency = 0
					lbl.TextColor3 = Theme.color.ink
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(40, 28, 50), Color3.fromRGB(22, 16, 30))
					rim.Color = Theme.color.accent
					rim.Transparency = 0.22
					lbl.TextColor3 = Theme.color.text
				end
			end
		elseif style == "rim_bar" then
			-- 6/6 (v3c): Simplified #3 with live RPM — dark smoked-dusk pill,
			-- thin orange rim, clean REV text, and a single sleek RPM bar.
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(40, 28, 50), Color3.fromRGB(22, 16, 30))
			grad.Rotation = 90
			grad.Parent = face
			local rim = Make.stroke(face, Theme.color.accent, 1.5, 0.25)

			local lbl = Make.text(face, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.Position = UDim2.fromOffset(0, -3)
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.TextXAlignment = Enum.TextXAlignment.Center
			lbl.TextSize = 16
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			local track = Make.frame(face, "Track", Theme.color.line, 0.55)
			track.AnchorPoint = Vector2.new(0.5, 1)
			track.Position = UDim2.new(0.5, 0, 1, -6)
			track.Size = UDim2.new(1, -24, 0, 3)
			track.ZIndex = 3
			Make.corner(track, 2)

			local fill = Make.frame(track, "Fill", Theme.color.accent, 0)
			fill.Size = UDim2.fromScale(0.22, 1)
			fill.ZIndex = 4
			Make.corner(fill, 2)
			local fg = Instance.new("UIGradient")
			fg.Color = ColorSequence.new(Theme.color.accent, Theme.color.gold)
			fg.Parent = fill

			onStyleHold = function(on: boolean)
				rim.Color = if on then Theme.color.gold else Theme.color.accent
				rim.Transparency = if on then 0 else 0.25
				lbl.TextColor3 = if on then Theme.color.gold else Theme.color.text
			end
			rpmConn = RunService.RenderStepped:Connect(function()
				local r = Rev.revs()
				fill.Size = UDim2.fromScale(0.22 + 0.78 * r, 1)
			end)
		elseif style == "ember" then
			-- 1/4: Borderless dusk-ember pill matching MY CARS's exact shape,
			-- warm sunset-orange exhaust icon + crisp cream REV + glowing RPM strip.
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(62, 34, 42), Color3.fromRGB(27, 19, 34))
			grad.Rotation = 90
			grad.Parent = face

			local glow = Make.image(face, "Glow", Make.art.glow, Theme.color.accent, 0.72)
			glow.AnchorPoint = Vector2.new(0.5, 1)
			glow.Position = UDim2.new(0.5, 0, 1, 14)
			glow.Size = UDim2.new(1.15, 0, 0, 34)
			glow.ZIndex = 2

			local row = Make.frame(face, "Row")
			row.AnchorPoint = Vector2.new(0.5, 0.5)
			row.Position = UDim2.new(0.5, 0, 0.5, -1)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, h - 6)
			row.ZIndex = 3
			Make.list(row, false, 7)

			local icon = exhaustGlyph(row, 19, Theme.color.accent)
			icon.LayoutOrder = 1
			icon.ZIndex = 3

			local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.LayoutOrder = 2
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.Size = UDim2.fromOffset(0, h - 6)
			lbl.TextSize = 16
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			-- Subtle bottom ember bar that sweeps brighter as revs climb.
			local track = Make.frame(face, "Track", Color3.fromRGB(255, 122, 61), 0.72)
			track.AnchorPoint = Vector2.new(0.5, 1)
			track.Position = UDim2.new(0.5, 0, 1, -3)
			track.Size = UDim2.new(1, -20, 0, 3)
			track.ZIndex = 3
			Make.corner(track, 2)

			local fill = Make.frame(track, "Fill", Theme.color.accent, 0)
			fill.Size = UDim2.fromScale(0.28, 1)
			fill.ZIndex = 4
			Make.corner(fill, 2)
			local fg = Instance.new("UIGradient")
			fg.Color = ColorSequence.new(Theme.color.accent, Theme.color.gold)
			fg.Parent = fill

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 134, 62), Color3.fromRGB(206, 72, 28))
					glow.ImageTransparency = 0.35
					icon.ImageColor3 = Theme.color.ink
					lbl.TextColor3 = Theme.color.ink
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(62, 34, 42), Color3.fromRGB(27, 19, 34))
					glow.ImageTransparency = 0.72
					icon.ImageColor3 = Theme.color.accent
					lbl.TextColor3 = Theme.color.text
				end
			end
			rpmConn = RunService.RenderStepped:Connect(function()
				local r = Rev.revs()
				fill.Size = UDim2.fromScale(0.28 + 0.72 * r, 1)
			end)
		elseif style == "ignition" then
			-- 2/4: Sculpted sunset-orange ignition pill (straight 10 px radius
			-- matching MY CARS, smooth sunset fall gradient + crisp top sheen).
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(255, 148, 78), Color3.fromRGB(224, 84, 34))
			grad.Rotation = 90
			grad.Parent = face

			local sheen = Make.frame(face, "Sheen", Color3.new(1, 1, 1), 0.84)
			sheen.Position = UDim2.fromOffset(0, 0)
			sheen.Size = UDim2.new(1, 0, 0.45, 0)
			sheen.ZIndex = 2
			local sg = Instance.new("UIGradient")
			sg.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(1, 1),
			})
			sg.Rotation = 90
			sg.Parent = sheen

			local row = Make.frame(face, "Row")
			row.AnchorPoint = Vector2.new(0.5, 0.5)
			row.Position = UDim2.fromScale(0.5, 0.5)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, h)
			row.ZIndex = 3
			Make.list(row, false, 7)

			local icon = exhaustGlyph(row, 19, Theme.color.accentInk)
			icon.LayoutOrder = 1
			icon.ZIndex = 3

			local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.accentInk)
			lbl.LayoutOrder = 2
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.Size = UDim2.fromOffset(0, h)
			lbl.TextSize = 17
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			onStyleHold = function(on: boolean)
				if on then
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 198, 108), Color3.fromRGB(255, 122, 54))
				else
					grad.Color = ColorSequence.new(Color3.fromRGB(255, 148, 78), Color3.fromRGB(224, 84, 34))
				end
			end
		elseif style == "tacho" then
			-- 3/4: Motorsport dark-dusk glass with sunset-orange rim, flame icon,
			-- and a 6-segment live tachometer bar that lights up as you rev.
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.fromRGB(42, 29, 52), Color3.fromRGB(22, 16, 30))
			grad.Rotation = 90
			grad.Parent = face
			local rim = Make.stroke(face, Theme.color.accent, 1.5, 0.25)

			local glow = Make.image(face, "Glow", Make.art.glow, Theme.color.accent, 0.8)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			glow.Position = UDim2.fromScale(0.5, 0.5)
			glow.Size = UDim2.fromScale(1.1, 1.3)
			glow.ZIndex = 2

			local row = Make.frame(face, "Row")
			row.AnchorPoint = Vector2.new(0.5, 0)
			row.Position = UDim2.new(0.5, 0, 0, 5)
			row.AutomaticSize = Enum.AutomaticSize.X
			row.Size = UDim2.fromOffset(0, 24)
			row.ZIndex = 3
			Make.list(row, false, 6)

			local icon = Make.image(row, "Flame", Make.art.objFlame, Theme.color.accent)
			icon.LayoutOrder = 1
			icon.Size = UDim2.fromOffset(18, 18)
			icon.ScaleType = Enum.ScaleType.Fit
			icon.ZIndex = 3

			local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
			lbl.LayoutOrder = 2
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.Size = UDim2.fromOffset(0, 24)
			lbl.TextSize = 15
			lbl.TextTruncate = Enum.TextTruncate.None
			lbl.ZIndex = 3

			local meter = Make.frame(face, "Meter")
			meter.AnchorPoint = Vector2.new(0.5, 1)
			meter.Position = UDim2.new(0.5, 0, 1, -5)
			meter.Size = UDim2.new(1, -18, 0, 5)
			meter.ZIndex = 3
			Make.list(meter, false, 3)

			local segs: { Frame } = {}
			local segCount = 6
			local segColors = {
				Color3.fromRGB(232, 184, 109),
				Color3.fromRGB(242, 168, 92),
				Color3.fromRGB(252, 146, 72),
				Color3.fromRGB(255, 122, 61),
				Color3.fromRGB(255, 92, 54),
				Color3.fromRGB(244, 64, 58),
			}
			for i = 1, segCount do
				local seg = Make.frame(meter, "Seg_" .. i, segColors[i], 0.72)
				seg.LayoutOrder = i
				seg.Size = UDim2.new(1 / segCount, -3, 1, 0)
				seg.ZIndex = 3
				Make.corner(seg, 2)
				table.insert(segs, seg)
			end

			onStyleHold = function(on: boolean)
				rim.Transparency = if on then 0 else 0.25
				rim.Color = if on then Theme.color.gold else Theme.color.accent
				glow.ImageTransparency = if on then 0.5 else 0.8
				icon.ImageColor3 = if on then Theme.color.gold else Theme.color.accent
			end
			rpmConn = RunService.RenderStepped:Connect(function()
				local r = Rev.revs()
				local lit = math.floor(r * segCount + 0.35)
				for i, seg in segs do
					seg.BackgroundTransparency = if i <= math.max(lit, 1) then (if i <= lit then 0 else 0.35) else 0.78
				end
			end)
		end
	elseif style == "slant_pro" then
		-- 4/4: Refined slanted dark-dusk block (echoes top-bar < BACK & KAMRI)
		-- with sunset-orange exhaust icon, crisp cream REV, and amber under-bar.
		b.label.Visible = false
		local row = Make.frame(b.root, "Row")
		row.AnchorPoint = Vector2.new(0.5, 0.5)
		row.Position = UDim2.new(0.5, 0, 0.5, -1)
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, h - 6)
		row.ZIndex = 3
		Make.list(row, false, 6)

		local icon = exhaustGlyph(row, 18, Theme.color.accent)
		icon.LayoutOrder = 1
		icon.ZIndex = 3

		local lbl = Make.text(row, "Text", Loc.t("garage.rev"), Theme.type.button, Theme.color.text)
		lbl.LayoutOrder = 2
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.Size = UDim2.fromOffset(0, h - 6)
		lbl.TextSize = 16
		lbl.TextTruncate = Enum.TextTruncate.None
		lbl.ZIndex = 3

		local bar = Make.frame(b.root, "AccentBar", Theme.color.accent, 0.15)
		bar.AnchorPoint = Vector2.new(0.5, 1)
		bar.Position = UDim2.new(0.5, -3, 1, -4)
		bar.Size = UDim2.new(1, -28, 0, 3)
		bar.ZIndex = 3
		Make.corner(bar, 2)

		onStyleHold = function(on: boolean)
			icon.ImageColor3 = if on then Theme.color.goldInk else Theme.color.accent
			lbl.TextColor3 = if on then Theme.color.goldInk else Theme.color.text
			bar.BackgroundColor3 = if on then Theme.color.goldInk else Theme.color.accent
		end
	elseif style == "dusk" then
		b.label.TextColor3 = Theme.color.accent
	elseif style == "pill" then
		-- Borderless warm-amber tinted dusk pill (matches the settled STORE tile).
		b.root.BackgroundColor3 = Color3.new(1, 1, 1)
		b.root.BackgroundTransparency = 0.12
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(Color3.fromRGB(68, 38, 36), Color3.fromRGB(28, 18, 30))
		g.Rotation = 45
		g.Parent = b.root
		b.label.TextColor3 = Color3.fromRGB(255, 220, 178)
	end
	local key = GarageConfig.rev.key
	local keyDown = UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == key and not busy() then
			keyHeld = true
			Rev.hold(true)
			b.setHeld(true)
			if onStyleHold then
				onStyleHold(true)
			end
		end
	end)
	local keyUp = UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == key and keyHeld then
			keyHeld = false
			Rev.hold(false)
			b.setHeld(false)
			if onStyleHold then
				onStyleHold(false)
			end
		end
	end)
	b.root.Destroying:Once(function()
		keyDown:Disconnect()
		keyUp:Disconnect()
		if rpmConn then
			rpmConn:Disconnect()
		end
		Rev.hold(false)
	end)
	return b
end

return Rev
