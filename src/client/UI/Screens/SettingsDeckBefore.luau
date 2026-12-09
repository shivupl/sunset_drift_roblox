--!strict
-- The Settings overhaul's two layouts as first built on 2026-12-09 (commit
-- f7401dc), before they were matched 1:1 to the concepts (SettingsDeck). The
-- owner asked for the before and the after in the game to switch between:
-- SettingsLook "one_before" / "cards_before" draw this; LOOK walks all four
-- (SettingsDeck.LOOKS). Unchanged from that commit but for the look names.
--
-- Settings overhauled (the owner, 2026-12-09: "the same button treatment and
-- work do for the settings page but also completely overhaul the settings
-- page ... the time adjustments should be there, audio, language (english
-- arabic - put flags also for each (saudi and uk or something)"). Five HTML
-- concepts went on the references artifact; the owner asked for 3 and 5 in
-- the game, to pick between them there:
--   "one"   (concept 3): time, sound and language on one screen, the sound
--           three faders like a mixer, DRIVING opening the rest over the
--           right side;
--   "cards" (concept 5): four raised cards, TIME, SOUND, LANGUAGE and
--           DRIVING, each showing what it is set to now; a tap opens it as a
--           sheet over the cards.
-- The buttons are the store's and the garage's (Theme.raised): the dark block
-- over its lip, the light block for what is picked, the store's orange (Fade)
-- for a switch that is on. The LocalPlayer attribute SettingsLook picks the
-- layout (UI/Screens/Settings.look); LOOK, beside the title, walks the two
-- while the owner chooses.
--
-- Time is the sky's (client/Sky): the two pictures pick the preset, and the
-- time slider sets the clock from 6 AM to midnight, picking Sunset or Night
-- by itself as it crosses CLOCK.night. Sound is the three volume attributes
-- the game reads (unset is full). Language is Loc's: ENGLISH and العربية, each
-- with its flag (art/settings/make.py), set the attribute Loc.ATTRIBUTE, and
-- the menu rebuilds in it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Loc = require(UI:WaitForChild("Loc"))
local Fade = require(UI:WaitForChild("Fade"))

local Client = UI.Parent
local TopBar = require(Client:WaitForChild("TopBar"))
local Sky = require(Client:WaitForChild("Sky"))
local CameraViews = require(Client:WaitForChild("CameraViews"))
local SunsetSpeedos = require(Client:WaitForChild("HudLab"):WaitForChild("SunsetSpeedos"))
local SteeringWheels = require(Client:WaitForChild("SteeringWheels"))
local CockpitArms = require(Client:WaitForChild("CockpitArms"))
local ClearUi = require(Client:WaitForChild("ClearUi"))
local HudLab = require(Client:WaitForChild("HudLab"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local SettingsDeck = {}

-- The two layouts LOOK walks, in order, with the words it shows.
-- LOOK walks the after's list, so all four are one walk.
local After = require(script.Parent:WaitForChild("SettingsDeck"))
SettingsDeck.LOOKS = After.LOOKS
local LOOK_NAMES: { [string]: string } = After.LOOK_NAMES
local LOOK_ATTRIBUTE = "SettingsLook"

-- The icons (white, tinted) and the flags: art/settings/make.py's sheets.
local ART = {
	icons = "rbxassetid://120660374717226",
	cell = 128,
	cols = 5,
	crop = 22,
	flags = "rbxassetid://101253771770815",
	flagW = 240,
	flagH = 160,
}
local ICON = { sun = 0, moon = 1, sound = 2, language = 3, wheel = 4, engine = 5, exhaust = 6, tap = 7, gauge = 8 }
local FLAG = { en = 0, ar = 1 }

-- The sky pictures (Make.art.skySunset / skyNight, 540 x 256) have their
-- bottom right corner cut; the cards show them short of it.
local SKY_RECT = Vector2.new(510, 228)
-- How much of its width a tall card (cards' TIME) shows.
local SKY_TALL = 300

-- The clock the slider runs over, hours: from 6 AM to midnight. Past `night`
-- the Night sky is picked (half way between the presets, 17.68 and 18.9).
local CLOCK = { from = 6, to = 24, night = 18.3, step = 0.5 }
-- The day's colours along the slider, from morning to midnight.
local CLOCK_COLORS = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#9CC6EA")),
	ColorSequenceKeypoint.new(0.42, Color3.fromHex("#FFE0A0")),
	ColorSequenceKeypoint.new(0.6, Color3.fromHex("#FF9A4A")),
	ColorSequenceKeypoint.new(0.68, Color3.fromHex("#D04A5A")),
	ColorSequenceKeypoint.new(0.76, Color3.fromHex("#4A2F7A")),
	ColorSequenceKeypoint.new(0.9, Color3.fromHex("#1A1440")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#0E0B24")),
})

-- The three volumes the game reads (EngineAudio, SpeedFeel and ExhaustPops,
-- UI/Sound): unset is full.
type Audio = { attr: string, key: string, icon: number }
local AUDIO: { Audio } = {
	{ attr = "AudioEngine", key = "settings.engine", icon = ICON.engine },
	{ attr = "AudioSfx", key = "settings.exhaust", icon = ICON.exhaust },
	{ attr = "AudioUi", key = "settings.menu", icon = ICON.tap },
}

-- A panel: the concept's smoked dusk with a faint cream edge.
-- A sheet is solid: the light blocks under it showed through even 3%.
local PANEL = { color = Color3.fromHex("#1B1423"), alpha = 0.12, edge = 0.87, sheet = 0 }

local function num(attr: string): number
	local v = Players.LocalPlayer:GetAttribute(attr)
	return if type(v) == "number" then math.clamp(v, 0, 1) else 1
end

local function bool(attr: string, default: boolean): boolean
	local v = Players.LocalPlayer:GetAttribute(attr)
	return if type(v) == "boolean" then v else default
end

-- Arabic (UTF-8 lead bytes 0xD8 to 0xDB) is drawn in Roblox's fallback face,
-- which reads smaller than the display face: a fifth up.
local ARABIC_UP = 1.2

local function words(parent: Instance, name: string, text: string, size: number, color: Color3?): TextLabel
	local t = Make.text(parent, name, text, Theme.type.title, color or Theme.color.text)
	t.TextSize = if string.find(text, "[\216-\219]") then math.floor(size * ARABIC_UP) else size
	t.TextTruncate = Enum.TextTruncate.None
	return t
end

local function icon(parent: Instance, cell: number, size: number, color: Color3?): ImageLabel
	local i = Make.image(parent, "Icon", ART.icons, color or Theme.color.gold)
	i.ImageRectSize = Vector2.new(ART.cell - 2 * ART.crop, ART.cell - 2 * ART.crop)
	i.ImageRectOffset = Vector2.new((cell % ART.cols) * ART.cell + ART.crop, (cell // ART.cols) * ART.cell + ART.crop)
	i.Size = UDim2.fromOffset(size, size)
	return i
end

local function flag(parent: Instance, which: number, w: number): ImageLabel
	local f = Make.image(parent, "Flag", ART.flags)
	f.ImageRectSize = Vector2.new(ART.flagW, ART.flagH)
	f.ImageRectOffset = Vector2.new(which * ART.flagW, 0)
	f.Size = UDim2.fromOffset(w, math.floor(w * 2 / 3 + 0.5))
	Make.corner(f, 4)
	return f
end

-- A straight raised block (the garage's tiles): a face over its lip, the lip
-- Theme.raisedLift under the button's box. `paint` recolours it.
type Raised = { root: TextButton, face: Frame, paint: (tone: Theme.Raised) -> () }
local function raised(parent: Instance, name: string, w: number, h: number, radius: number?): Raised
	local b = Instance.new("TextButton")
	b.Name = name
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(w, h)
	local face, lip = Make.raiseBox(b, Theme.raised.block.top, Theme.raised.block.lip, radius or Theme.radius.md)
	local fade = Instance.new("UIGradient")
	fade.Parent = face
	local function paint(t: Theme.Raised)
		face.BackgroundColor3 = Color3.new(1, 1, 1)
		fade.Color = ColorSequence.new(t.top, t.foot)
		fade.Rotation = t.turn
		lip.BackgroundColor3 = t.lip
	end
	paint(Theme.raised.block)
	-- Pressed, the face sinks part way onto its lip.
	local sink = math.floor(Theme.raisedLift / 2)
	b.MouseButton1Down:Connect(function()
		face.Position = UDim2.fromOffset(0, sink)
	end)
	local function up()
		face.Position = UDim2.fromOffset(0, 0)
	end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
	b.Parent = parent
	return { root = b, face = face, paint = paint }
end

local function panel(parent: Instance, name: string, x: number, y: number, w: number, h: number): Frame
	local p = Make.frame(parent, name, PANEL.color, PANEL.alpha)
	p.Position = UDim2.fromOffset(x, y)
	p.Size = UDim2.fromOffset(w, h)
	Make.corner(p, Theme.radius.lg)
	Make.stroke(p, Theme.color.text, 1, PANEL.edge)
	return p
end

-- A panel's inside, `pad` in from each edge.
local function inside(p: Frame, pad: number): (Frame, number, number)
	local w, h = p.Size.X.Offset - 2 * pad, p.Size.Y.Offset - 2 * pad
	local f = Make.frame(p, "Inside")
	f.Position = UDim2.fromOffset(pad, pad)
	f.Size = UDim2.fromOffset(w, h)
	return f, w, h
end

-- An icon and a heading in a row, `size` high.
local function heading(parent: Instance, cell: number, key: string, size: number): Frame
	local row = Make.frame(parent, "Heading")
	row.Size = UDim2.new(1, 0, 0, size)
	local i = icon(row, cell, size)
	i.AnchorPoint = Vector2.new(0, 0.5)
	i.Position = UDim2.fromScale(0, 0.5)
	local t = words(row, "Title", Loc.t(key), size)
	t.Position = UDim2.fromOffset(size + 8, 0)
	t.Size = UDim2.new(1, -(size + 8), 1, 0)
	return row
end

local function centred(t: TextLabel)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.Size = UDim2.fromScale(1, 1)
end

local function build(gui: ScreenGui, ctx: Types.Ctx, look: string): Types.View
	local touch = ctx.touch
	local s, room = Theme.fit(touch, ctx.screen)
	local player = Players.LocalPlayer
	local lift = Theme.raisedLift

	local root = Make.frame(gui, "SettingsDeck")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	local painters: { () -> () } = {}
	local cleanup: { RBXScriptConnection } = {}
	local function paintAll()
		for _, p in painters do
			p()
		end
	end

	local light, block = Theme.raised.light, Theme.raised.block
	local function picked(r: Raised, label: TextLabel?, on: boolean)
		r.paint(if on then light else block)
		if label then
			label.TextColor3 = if on then light.ink else block.ink
		end
	end

	-- A drag along `hit`: `onFrac` gets 0 to 1 from its left (or its foot).
	local function drag(hit: GuiButton, vertical: boolean, onFrac: (f: number) -> ())
		local dragging = false
		local function at(p: Vector3)
			local pos, size = hit.AbsolutePosition, hit.AbsoluteSize
			local f = if vertical
				then 1 - (p.Y - pos.Y) / math.max(size.Y, 1)
				else (p.X - pos.X) / math.max(size.X, 1)
			onFrac(math.clamp(f, 0, 1))
		end
		hit.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				at(io.Position)
			end
		end)
		table.insert(cleanup, UserInputService.InputChanged:Connect(function(io: InputObject)
			if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch) then
				at(io.Position)
			end
		end))
		table.insert(cleanup, UserInputService.InputEnded:Connect(function(io: InputObject)
			if dragging and (io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch) then
				dragging = false
				Sound.play("tick")
			end
		end))
	end

	local function hitBox(parent: Instance, name: string): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.Text = ""
		b.BackgroundTransparency = 1
		b.BorderSizePixel = 0
		b.Parent = parent
		return b
	end

	-- A knob: a light disc over its lip.
	local function knob(parent: Instance, size: number): Frame
		local k = Make.frame(parent, "Knob")
		k.AnchorPoint = Vector2.new(0.5, 0.5)
		k.Size = UDim2.fromOffset(size, size)
		k.ZIndex = 3
		local under = Make.frame(k, "Lip", light.lip, 0)
		under.Size = UDim2.fromScale(1, 1)
		under.Position = UDim2.fromOffset(0, 3)
		Make.corner(under, Theme.radius.pill)
		local top = Make.frame(k, "Face", light.top, 0)
		top.Size = UDim2.fromScale(1, 1)
		Make.corner(top, Theme.radius.pill)
		return k
	end

	------------------------------------------------------------------
	-- The pieces each layout is made from.
	------------------------------------------------------------------

	-- Sunset or Night, its picture: the light rim and the tick when picked.
	local function skyCard(parent: Instance, id: string, w: number, h: number): Frame
		local holder = Make.frame(parent, "Sky_" .. id)
		holder.Size = UDim2.fromOffset(w, h)
		local under = Make.frame(holder, "Lip", block.lip, 0)
		under.Size = UDim2.fromScale(1, 1)
		under.Position = UDim2.fromOffset(0, lift)
		Make.corner(under, Theme.radius.md)
		local b = Instance.new("ImageButton")
		b.Name = "Picture"
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Image = if id == "night" then Make.art.skyNight else Make.art.skySunset
		b.ImageRectSize = SKY_RECT
		b.ScaleType = Enum.ScaleType.Crop
		b.Size = UDim2.fromScale(1, 1)
		Make.corner(b, Theme.radius.md)
		local rim = Make.stroke(b, Theme.color.text, 3)
		b.Parent = holder
		local en, ar = Loc.both("settings." .. id)
		local wordSize = math.clamp(math.floor(h * 0.17), 14, 26)
		local name = words(b, "Name", en, wordSize)
		name.AutomaticSize = Enum.AutomaticSize.X
		name.Position = UDim2.new(0, 10, 1, -(wordSize + 8))
		name.Size = UDim2.fromOffset(0, wordSize + 4)
		name.TextStrokeTransparency = 0.55
		local arabic = words(b, "Arabic", ar, math.floor(wordSize * 0.75))
		arabic.AutomaticSize = Enum.AutomaticSize.X
		arabic.Size = UDim2.fromOffset(0, wordSize + 4)
		arabic.TextStrokeTransparency = 0.55
		local tick = Make.frame(b, "Tick", Theme.color.text, 0)
		local tickS = math.clamp(math.floor(h * 0.2), 18, 30)
		tick.AnchorPoint = Vector2.new(1, 0)
		tick.Position = UDim2.new(1, -8, 0, 8)
		tick.Size = UDim2.fromOffset(tickS, tickS)
		Make.corner(tick, Theme.radius.pill)
		local mark = words(tick, "Mark", "✓", math.floor(tickS * 0.62), Theme.color.ink)
		centred(mark)
		table.insert(painters, function()
			local on = Sky.current() == id
			rim.Enabled = on
			tick.Visible = on
			arabic.Position = UDim2.new(0, 10 + name.AbsoluteSize.X / s + 8, 1, -(wordSize + 8))
		end)
		b.Activated:Connect(function()
			Sound.play("select")
			Sky.set(id)
		end)
		return holder
	end

	local function setHour(h: number)
		h = math.clamp(h, CLOCK.from, CLOCK.to - 1 / 60)
		local want = if h >= CLOCK.night then "night" else "sunset"
		if Sky.current() ~= want then
			Sky.set(want)
		end
		Sky.setClock(h)
	end

	-- [ − ] the day's slider [ + ]  5:30 PM
	local function timeRow(parent: Instance, w: number, h: number): Frame
		local row = Make.frame(parent, "Clock")
		row.Size = UDim2.fromOffset(w, h + lift)
		local gap = if touch then 6 else 10
		local bw = math.floor(h * 1.1)
		local tw = math.floor(h * 2.5)
		local function step(name: string, sym: string, x: number, by: number)
			local r = raised(row, name, bw, h)
			r.root.Position = UDim2.fromOffset(x, 0)
			local t = words(r.root, "Sym", sym, math.floor(h * 0.7))
			centred(t)
			r.root.Activated:Connect(function()
				Sound.play("tick")
				setHour(Sky.clockTime() + by)
			end)
		end
		step("Minus", "−", 0, -CLOCK.step)
		step("Plus", "+", w - tw - gap - bw, CLOCK.step)
		local trackX = bw + gap
		local trackW = w - tw - 2 * gap - 2 * bw - gap
		local hit = hitBox(row, "Track")
		hit.Position = UDim2.fromOffset(trackX, 0)
		hit.Size = UDim2.fromOffset(trackW, h)
		local rail = Make.frame(hit, "Rail", Color3.new(1, 1, 1), 0)
		rail.AnchorPoint = Vector2.new(0, 0.5)
		rail.Position = UDim2.fromScale(0, 0.5)
		rail.Size = UDim2.new(1, 0, 0, math.max(8, math.floor(h * 0.3)))
		Make.corner(rail, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Color = CLOCK_COLORS
		g.Parent = rail
		local k = knob(hit, math.floor(h * 0.68))
		local time = words(row, "Time", Sky.formatClock(), math.floor(h * 0.62))
		time.AnchorPoint = Vector2.new(1, 0)
		time.Position = UDim2.new(1, 0, 0, 0)
		time.Size = UDim2.fromOffset(tw, h)
		time.TextXAlignment = Enum.TextXAlignment.Center
		drag(hit, false, function(f: number)
			-- To the nearest five minutes.
			setHour(math.floor((CLOCK.from + f * (CLOCK.to - CLOCK.from)) * 12 + 0.5) / 12)
		end)
		table.insert(painters, function()
			local c = Sky.clockTime()
			local f = math.clamp((c - CLOCK.from) / (CLOCK.to - CLOCK.from), 0, 1)
			k.Position = UDim2.fromScale(f, 0.5)
			time.Text = Sky.formatClock()
		end)
		return row
	end

	-- A volume as a fader: its icon over it, its name under it.
	local function fader(parent: Instance, a: Audio, w: number, h: number): Frame
		local col = Make.frame(parent, "Fader_" .. a.attr)
		col.Size = UDim2.fromOffset(w, h)
		local iconS = if touch then 20 else 26
		local i = icon(col, a.icon, iconS)
		i.AnchorPoint = Vector2.new(0.5, 0)
		i.Position = UDim2.fromScale(0.5, 0)
		local nameH = if touch then 16 else 20
		local name = words(col, "Name", Loc.t(a.key), nameH - 3)
		name.AnchorPoint = Vector2.new(0, 1)
		name.Position = UDim2.fromScale(0, 1)
		name.Size = UDim2.new(1, 0, 0, nameH)
		name.TextXAlignment = Enum.TextXAlignment.Center
		local knobS = if touch then 22 else 28
		local top = iconS + 8 + math.floor(knobS / 2)
		local hit = hitBox(col, "Track")
		hit.AnchorPoint = Vector2.new(0.5, 0)
		hit.Position = UDim2.new(0.5, 0, 0, top)
		hit.Size = UDim2.fromOffset(knobS + 16, h - top - nameH - 8 - math.floor(knobS / 2))
		local rail = Make.frame(hit, "Rail", block.lip, 0)
		rail.AnchorPoint = Vector2.new(0.5, 0)
		rail.Position = UDim2.fromScale(0.5, 0)
		rail.Size = UDim2.new(0, if touch then 8 else 10, 1, 0)
		Make.corner(rail, Theme.radius.pill)
		local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
		fill.AnchorPoint = Vector2.new(0, 1)
		fill.Position = UDim2.fromScale(0, 1)
		Make.corner(fill, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Parent = fill
		local k = knob(hit, knobS)
		drag(hit, true, function(f: number)
			local v = math.floor(f * 20 + 0.5) / 20
			if math.abs(v - num(a.attr)) > 1e-3 then
				player:SetAttribute(a.attr, v)
			end
		end)
		table.insert(painters, function()
			local v = num(a.attr)
			local tone = Fade.now()
			g.Color = ColorSequence.new(tone.top, tone.foot)
			fill.Size = UDim2.fromScale(1, v)
			k.Position = UDim2.fromScale(0.5, 1 - v)
		end)
		return col
	end

	-- A volume as a row: icon, name, slider, its number.
	local function sliderRow(parent: Instance, a: Audio, w: number, h: number): Frame
		local row = Make.frame(parent, "Slider_" .. a.attr)
		row.Size = UDim2.fromOffset(w, h)
		local iconS = math.floor(h * 0.55)
		local i = icon(row, a.icon, iconS)
		i.AnchorPoint = Vector2.new(0, 0.5)
		i.Position = UDim2.fromScale(0, 0.5)
		local nameW = math.floor(w * 0.22)
		local name = words(row, "Name", Loc.t(a.key), math.floor(h * 0.42))
		name.Position = UDim2.fromOffset(iconS + 12, 0)
		name.Size = UDim2.fromOffset(nameW, h)
		local numW = math.floor(h * 1.3)
		local value = words(row, "Value", "", math.floor(h * 0.45))
		value.AnchorPoint = Vector2.new(1, 0)
		value.Position = UDim2.fromScale(1, 0)
		value.Size = UDim2.fromOffset(numW, h)
		value.TextXAlignment = Enum.TextXAlignment.Right
		local x = iconS + 12 + nameW + 10
		local hit = hitBox(row, "Track")
		hit.Position = UDim2.fromOffset(x, 0)
		hit.Size = UDim2.fromOffset(w - x - numW - 16, h)
		local rail = Make.frame(hit, "Rail", block.lip, 0)
		rail.AnchorPoint = Vector2.new(0, 0.5)
		rail.Position = UDim2.fromScale(0, 0.5)
		rail.Size = UDim2.new(1, 0, 0, math.max(8, math.floor(h * 0.24)))
		Make.corner(rail, Theme.radius.pill)
		local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
		Make.corner(fill, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Parent = fill
		local k = knob(hit, math.floor(h * 0.62))
		drag(hit, false, function(f: number)
			local v = math.floor(f * 20 + 0.5) / 20
			if math.abs(v - num(a.attr)) > 1e-3 then
				player:SetAttribute(a.attr, v)
			end
		end)
		table.insert(painters, function()
			local v = num(a.attr)
			local tone = Fade.now()
			g.Color = ColorSequence.new(tone.top, tone.foot)
			fill.Size = UDim2.fromScale(v, 1)
			k.Position = UDim2.fromScale(v, 0.5)
			value.Text = tostring(math.floor(v * 100 + 0.5))
		end)
		return row
	end

	-- MUTE ALL, and UNMUTE (the volumes as they were) once everything is off.
	local before: { [string]: number }? = nil
	local function muted(): boolean
		for _, a in AUDIO do
			if num(a.attr) > 1e-3 then
				return false
			end
		end
		return true
	end
	local function muteButton(parent: Instance, w: number, h: number): Raised
		local r = raised(parent, "Mute", w, h)
		local t = words(r.root, "Label", Loc.t("settings.mute"), math.floor(h * 0.48))
		centred(t)
		r.root.Activated:Connect(function()
			Sound.play("select")
			if muted() then
				local was = before
				for _, a in AUDIO do
					player:SetAttribute(a.attr, if was then was[a.attr] else 1)
				end
				before = nil
			else
				local was: { [string]: number } = {}
				for _, a in AUDIO do
					was[a.attr] = num(a.attr)
					player:SetAttribute(a.attr, 0)
				end
				before = was
			end
		end)
		table.insert(painters, function()
			local off = muted()
			t.Text = Loc.t(if off then "settings.unmute" else "settings.mute")
			picked(r, t, off)
		end)
		return r
	end

	-- ENGLISH or العربية, each in its own words, with its flag: the flag over
	-- the word (`over`) or before it.
	local function langButton(parent: Instance, id: string, w: number, h: number, over: boolean): Raised
		local r = raised(parent, "Lang_" .. id, w, h, Theme.radius.lg)
		local group = Make.frame(r.root, "Group")
		group.AnchorPoint = Vector2.new(0.5, 0.5)
		group.Position = UDim2.fromScale(0.5, 0.5)
		group.AutomaticSize = if over then Enum.AutomaticSize.Y else Enum.AutomaticSize.X
		local list = Make.list(group, over, if over then math.floor(h * 0.08) else 12)
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		local flagW = if over
			then math.min(math.floor(w * 0.5), math.floor(h * 0.45 * 1.5), 150)
			else math.min(math.floor(h * 0.42 * 1.5), if touch then 60 else 84)
		local f = flag(group, if id == "ar" then FLAG.ar else FLAG.en, flagW)
		f.LayoutOrder = 1
		local wordS = if over
			then math.min(math.floor(h * 0.12), if touch then 24 else 32)
			else math.min(math.floor(h * 0.24), if touch then 20 else 26)
		-- Arabic reads smaller than the display face at one size.
		local t = words(group, "Word", if id == "ar" then "العربية" else "ENGLISH", wordS)
		t.LayoutOrder = 2
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, wordS + 6)
		if over then
			group.Size = UDim2.fromOffset(w, 0)
		else
			group.Size = UDim2.fromOffset(0, h)
		end
		r.root.Activated:Connect(function()
			if Loc.locale() ~= id then
				Sound.play("select")
				Loc.set(id)
			end
		end)
		table.insert(painters, function()
			picked(r, t, Loc.locale() == id)
		end)
		return r
	end

	-- A choice of a few: its name, then a block for each, the picked one light.
	type Option = { id: string, label: string }
	local function choiceRow(
		parent: Instance,
		key: string,
		options: { Option },
		current: () -> string,
		pick: (id: string) -> (),
		w: number,
		h: number,
		labelW: number
	): Frame
		local row = Make.frame(parent, "Choice_" .. key)
		row.Size = UDim2.fromOffset(w, h + lift)
		local name = words(row, "Name", Loc.t(key), math.floor(h * 0.42))
		name.Size = UDim2.fromOffset(labelW, h)
		local gap = if touch then 5 else 8
		local n = #options
		-- Every row's blocks in the same columns, as wide as five fit.
		local cols = math.max(n, 5)
		local bw = math.min(math.floor((w - labelW - gap * (cols - 1)) / cols), if touch then 92 else 120)
		local x = labelW
		for i, o in options do
			local r = raised(row, "Option_" .. o.id, bw, h, Theme.radius.sm)
			r.root.Position = UDim2.fromOffset(x + (i - 1) * (bw + gap), 0)
			local t = words(r.root, "Label", o.label, math.min(math.floor(h * 0.4), math.floor(bw / (#o.label * 0.62 + 1))))
			centred(t)
			r.root.Activated:Connect(function()
				Sound.play("select")
				pick(o.id)
			end)
			table.insert(painters, function()
				picked(r, t, current() == o.id)
			end)
		end
		return row
	end

	-- A switch: its name, and the store's orange when on.
	local function toggleRow(parent: Instance, key: string, get: () -> boolean, set: (on: boolean) -> (), w: number, h: number): TextButton
		local row = hitBox(parent, "Toggle_" .. key)
		row.Size = UDim2.fromOffset(w, h)
		local name = words(row, "Name", Loc.t(key), math.floor(h * 0.4))
		name.Size = UDim2.new(1, -60, 1, 0)
		local sw = math.floor(h * 0.62)
		local track = Make.frame(row, "Switch", Color3.new(1, 1, 1), 0)
		track.AnchorPoint = Vector2.new(1, 0.5)
		track.Position = UDim2.fromScale(1, 0.5)
		track.Size = UDim2.fromOffset(math.floor(sw * 1.85), sw)
		Make.corner(track, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Parent = track
		local dot = Make.frame(track, "Dot", Color3.new(1, 1, 1), 0)
		dot.AnchorPoint = Vector2.new(0, 0.5)
		dot.Size = UDim2.fromOffset(sw - 6, sw - 6)
		Make.corner(dot, Theme.radius.pill)
		row.Activated:Connect(function()
			Sound.play("select")
			set(not get())
		end)
		table.insert(painters, function()
			local on = get()
			if on then
				local tone = Fade.now()
				g.Color = ColorSequence.new(tone.top, tone.foot)
				g.Rotation = tone.turn
				dot.BackgroundColor3 = Color3.new(1, 1, 1)
				dot.Position = UDim2.new(1, -(sw - 3), 0.5, 0)
			else
				g.Color = ColorSequence.new(block.lip)
				dot.BackgroundColor3 = Color3.fromHex("#8A7D93")
				dot.Position = UDim2.new(0, 3, 0.5, 0)
			end
		end)
		return row
	end

	-- The driving options: the HUD's speedometer, the wheel, the camera, the
	-- PC's layout on a PC, and four switches two by two.
	local function drivePage(parent: Instance, w: number, h: number)
		local list = Make.frame(parent, "Driving")
		list.Size = UDim2.fromOffset(w, h)
		local function opts<T>(src: { T }, read: (v: T) -> (string, string)): { Option }
			local out: { Option } = {}
			for _, v in src do
				local id, name = read(v)
				table.insert(out, { id = id, label = name })
			end
			return out
		end
		local rows: { { key: string, options: { Option }, current: () -> string, pick: (id: string) -> () } } = {
			{
				key = "settings.speedo",
				options = opts(SunsetSpeedos.list, function(v)
					return v.id, v.name
				end),
				current = function()
					return SunsetSpeedos.current().id
				end,
				pick = SunsetSpeedos.set,
			},
			{
				key = "settings.wheel",
				options = opts(SteeringWheels.turns(), function(v)
					return v.id, v.name
				end),
				current = function()
					return SteeringWheels.current().id
				end,
				pick = SteeringWheels.set,
			},
			{
				key = "settings.camera",
				options = opts(CameraViews.list(), function(v)
					return v.id, v.name
				end),
				current = function()
					return CameraViews.current().id
				end,
				pick = CameraViews.set,
			},
		}
		if not touch then
			table.insert(rows, { key = "settings.pc", options = opts(HudLab.desks(), function(v)
				return v.id, v.name
			end), current = HudLab.currentDesk, pick = HudLab.setDesk })
		end
		local count = #rows + 2
		local slot = math.floor(h / count)
		local rowH = math.min(slot - lift - 4, if touch then 32 else 42)
		local labelW = math.floor(w * 0.2)
		for i, r in rows do
			local row = choiceRow(list, r.key, r.options, r.current, r.pick, w, rowH, labelW)
			row.Position = UDim2.fromOffset(0, (i - 1) * slot + math.floor((slot - rowH - lift) / 2))
		end
		local half = math.floor((w - 24) / 2)
		local switches: { { key: string, get: () -> boolean, set: (on: boolean) -> () } } = {
			{
				key = "settings.smoke",
				get = function()
					return bool("FxSmoke", true)
				end,
				set = function(on: boolean)
					player:SetAttribute("FxSmoke", on)
				end,
			},
			{
				key = "settings.lines",
				get = function()
					return bool("FxSpeedLines", true)
				end,
				set = function(on: boolean)
					player:SetAttribute("FxSpeedLines", on)
				end,
			},
			{ key = "settings.arms", get = CockpitArms.on, set = CockpitArms.set },
			{ key = "settings.hud", get = ClearUi.on, set = ClearUi.set },
		}
		for i, sw in switches do
			local t = toggleRow(list, sw.key, sw.get, sw.set, half, rowH)
			local c, r = (i - 1) % 2, (i - 1) // 2
			t.Position = UDim2.fromOffset(c * (half + 24), (#rows + r) * slot + math.floor((slot - rowH) / 2))
		end
	end

	------------------------------------------------------------------
	-- The top: BACK, the screen's name, LOOK, the cash.
	------------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local tabH = if touch then 36 else 42
	local onRow = Chrome.rowMiddle(gui, s)
	local rowLeft = TopBar.rowLeft()
	local margin = if touch then 14 else 24
	local middle = margin + math.floor(rowH / 2)
	local bodyY = if touch then 6 else 14
	if onRow then
		middle = onRow
	else
		bodyY = margin + rowH + 8
	end
	local titleX = if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / s, margin) else margin

	local top = Make.frame(root, "Top")
	top.Size = UDim2.fromOffset(room.X, 0)
	local back = Chrome.title(top, {
		key = "settings.title",
		height = tabH,
		raised = true,
		arabic = false,
		rtl = false,
		onBack = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	-- BACK sizes itself to its word, so it, the name and LOOK stand in one row.
	local head = Make.frame(top, "Head")
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.Position = UDim2.fromOffset(titleX, middle)
	head.Size = UDim2.fromOffset(0, tabH + lift)
	head.AutomaticSize = Enum.AutomaticSize.X
	Make.list(head, false, if touch then 12 else 16)
	back.Parent = head
	back.LayoutOrder = 0
	local en, ar = Loc.both("settings.title")
	local nameS = if touch then 24 else 30
	local nameEn = words(head, "English", en, nameS)
	nameEn.AutomaticSize = Enum.AutomaticSize.X
	nameEn.Size = UDim2.fromOffset(0, tabH)
	nameEn.TextStrokeTransparency = 0.6
	nameEn.LayoutOrder = 1
	local nameAr = words(head, "Arabic", ar, math.floor(nameS * 0.72))
	nameAr.AutomaticSize = Enum.AutomaticSize.X
	nameAr.Size = UDim2.fromOffset(0, tabH)
	nameAr.TextStrokeTransparency = 0.6
	nameAr.LayoutOrder = 2

	-- LOOK: the owner's switch between the two layouts while choosing.
	local lookAt = 1
	for i, id in SettingsDeck.LOOKS do
		if id == look then
			lookAt = i
		end
	end
	local lookText = `{LOOK_NAMES[look] or look}  {lookAt}/{#SettingsDeck.LOOKS}`
	local lookBtn = raised(head, "Look", math.floor(#lookText * 8.2) + 28, tabH - lift - 6, Theme.radius.sm)
	lookBtn.root.LayoutOrder = 3
	local lookLbl = words(lookBtn.root, "Label", lookText, if touch then 13 else 15)
	centred(lookLbl)
	lookBtn.root.Activated:Connect(function()
		Sound.play("select")
		player:SetAttribute(LOOK_ATTRIBUTE, SettingsDeck.LOOKS[lookAt % #SettingsDeck.LOOKS + 1])
	end)

	local cash = Chrome.cash(top, touch, false, room.X, middle)

	------------------------------------------------------------------
	-- The body.
	------------------------------------------------------------------
	local bodyH = math.max(room.Y - bodyY - margin, 250)
	local bodyW = math.min(room.X - 2 * margin, math.floor(bodyH * 2.4), 1180)
	local body = Make.frame(root, "Body")
	body.Position = UDim2.fromOffset(math.floor((room.X - bodyW) / 2), bodyY)
	body.Size = UDim2.fromOffset(bodyW, bodyH)

	local gap = if touch then 10 else 14
	local pad = if touch then 10 else 16
	local headS = if touch then 17 else 22
	local ctrlH = if touch then 30 else 40

	-- A sheet over part of the body, with ✕ at its top right.
	local function sheet(name: string, x: number, w: number): (Frame, Frame, number, number)
		local p = panel(body, name, x, 0, w, bodyH)
		p.BackgroundTransparency = PANEL.sheet
		p.ZIndex = 5
		p.Visible = false
		local inner, iw, ih = inside(p, pad)
		local close = raised(inner, "Close", ctrlH + 6, ctrlH)
		close.root.AnchorPoint = Vector2.new(1, 0)
		close.root.Position = UDim2.fromScale(1, 0)
		-- The display face has no ✕: two crossed bars.
		for k, turn in { 45, -45 } do
			local bar = Make.frame(close.root, "Bar" .. k, Theme.color.text, 0)
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = UDim2.fromOffset(math.floor(ctrlH * 0.5), 3)
			bar.Rotation = turn
			Make.corner(bar, 2)
		end
		close.root.Activated:Connect(function()
			Sound.play("select")
			p.Visible = false
		end)
		return p, inner, iw, ih
	end
	local function open(p: Frame)
		Sound.play("select")
		p.Visible = true
		Motion.arrive(p, Vector2.new(0, Theme.slide))
	end

	if look == "cards_before" then
		-- Concept 5: four cards, each opening its sheet.
		local cardW = math.floor((bodyW - 3 * gap) / 4)
		local cardH = bodyH - lift
		local wordH = if touch then 40 else 56
		local sheets: { [string]: Frame } = {}

		local function card(i: number, id: string, key: string): (Raised, Frame, number, number)
			local r = raised(body, "Card_" .. id, cardW, cardH, Theme.radius.lg)
			r.root.Position = UDim2.fromOffset((i - 1) * (cardW + gap), 0)
			local word = words(r.root, "Word", Loc.t(key), if touch then 20 else 27)
			word.Position = UDim2.new(0, 0, 1, -wordH)
			word.Size = UDim2.new(1, 0, 0, wordH)
			word.TextXAlignment = Enum.TextXAlignment.Center
			local inset = if touch then 6 else 8
			local content = Make.frame(r.root, "Content")
			content.Position = UDim2.fromOffset(inset, inset)
			local cw, ch = cardW - 2 * inset, cardH - wordH - inset
			content.Size = UDim2.fromOffset(cw, ch)
			r.root.Activated:Connect(function()
				local p = sheets[id]
				if p then
					open(p)
				end
			end)
			return r, content, cw, ch
		end

		-- TIME: the sky picked, its clock.
		do
			local _, c, cw, ch = card(1, "time", "settings.timeShort")
			local pic = Make.image(c, "Sky", Make.art.skySunset)
			-- A tall card: the picture's right part, with the tower.
			pic.ImageRectOffset = Vector2.new(SKY_RECT.X - SKY_TALL, 0)
			pic.ImageRectSize = Vector2.new(SKY_TALL, SKY_RECT.Y)
			pic.ScaleType = Enum.ScaleType.Crop
			pic.Size = UDim2.fromOffset(cw, ch)
			Make.corner(pic, Theme.radius.md)
			local clock = words(pic, "Clock", "", if touch then 20 else 28)
			clock.Position = UDim2.new(0, 10, 1, -(if touch then 30 else 40))
			clock.Size = UDim2.new(1, -20, 0, if touch then 26 else 34)
			clock.TextStrokeTransparency = 0.5
			table.insert(painters, function()
				pic.Image = if Sky.current() == "night" then Make.art.skyNight else Make.art.skySunset
				clock.Text = Sky.formatClock()
			end)
		end
		-- SOUND: its icon, the three volumes as bars.
		do
			local _, c, cw, ch = card(2, "sound", "settings.sound")
			local iconS = math.floor(math.min(cw, ch) * 0.34)
			local i = icon(c, ICON.sound, iconS)
			i.AnchorPoint = Vector2.new(0.5, 0)
			i.Position = UDim2.new(0.5, 0, 0, math.floor(ch * 0.16))
			local barW = cw - 2 * math.floor(cw * 0.14)
			local barH = if touch then 7 else 10
			local y0 = math.floor(ch * 0.16) + iconS + math.floor(ch * 0.1)
			for k, a in AUDIO do
				local rail = Make.frame(c, "Bar_" .. a.attr, block.lip, 0)
				rail.AnchorPoint = Vector2.new(0.5, 0)
				rail.Position = UDim2.new(0.5, 0, 0, y0 + (k - 1) * (barH + (if touch then 10 else 16)))
				rail.Size = UDim2.fromOffset(barW, barH)
				Make.corner(rail, Theme.radius.pill)
				local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
				Make.corner(fill, Theme.radius.pill)
				local g = Instance.new("UIGradient")
				g.Parent = fill
				table.insert(painters, function()
					local tone = Fade.now()
					g.Color = ColorSequence.new(tone.top, tone.foot)
					fill.Size = UDim2.fromScale(num(a.attr), 1)
				end)
			end
		end
		-- LANGUAGE: the flag and the word of the one in use.
		do
			local _, c, cw, ch = card(3, "lang", "settings.language")
			local fw = math.min(math.floor(cw * 0.5), 120)
			local f = flag(c, FLAG.en, fw)
			f.AnchorPoint = Vector2.new(0.5, 0)
			f.Position = UDim2.new(0.5, 0, 0, math.floor(ch * 0.3))
			local w = words(c, "Word", if Loc.locale() == "ar" then "العربية" else "ENGLISH", if touch then 17 else 23)
			w.Position = UDim2.fromOffset(0, math.floor(ch * 0.3) + math.floor(fw * 2 / 3) + (if touch then 10 else 16))
			w.Size = UDim2.new(1, 0, 0, if touch then 22 else 30)
			w.TextXAlignment = Enum.TextXAlignment.Center
			table.insert(painters, function()
				local arabic = Loc.locale() == "ar"
				f.ImageRectOffset = Vector2.new((if arabic then FLAG.ar else FLAG.en) * ART.flagW, 0)
				w.Text = if arabic then "العربية" else "ENGLISH"
			end)
		end
		-- DRIVING: the wheel, the speedometer and the wheel's turn picked.
		do
			local _, c, cw, ch = card(4, "drive", "settings.driving")
			local iconS = math.floor(math.min(cw, ch) * 0.42)
			local i = icon(c, ICON.wheel, iconS)
			i.AnchorPoint = Vector2.new(0.5, 0)
			i.Position = UDim2.new(0.5, 0, 0, math.floor(ch * 0.22))
			local w = words(c, "Picked", "", if touch then 16 else 21)
			w.Position = UDim2.fromOffset(0, math.floor(ch * 0.22) + iconS + (if touch then 10 else 16))
			w.Size = UDim2.new(1, 0, 0, if touch then 20 else 26)
			w.TextXAlignment = Enum.TextXAlignment.Center
			table.insert(painters, function()
				w.Text = `{SunsetSpeedos.current().name} · {SteeringWheels.current().name}`
			end)
		end

		-- The sheets, each over the whole body.
		do
			local p, inner, iw, ih = sheet("Sheet_time", 0, bodyW)
			heading(inner, ICON.sun, "settings.time", headS)
			local top0 = headS + (if touch then 10 else 16)
			local cardH2 = ih - top0 - ctrlH - lift - (if touch then 12 else 18)
			local cw2 = math.floor((iw - gap) / 2)
			skyCard(inner, "sunset", cw2, cardH2).Position = UDim2.fromOffset(0, top0)
			skyCard(inner, "night", cw2, cardH2).Position = UDim2.fromOffset(cw2 + gap, top0)
			timeRow(inner, iw, ctrlH).Position = UDim2.fromOffset(0, ih - ctrlH - lift)
			sheets.time = p
		end
		do
			local p, inner, iw, ih = sheet("Sheet_sound", 0, bodyW)
			heading(inner, ICON.sound, "settings.sound", headS)
			local rh = if touch then 54 else 72
			local sw = math.min(iw, 760)
			local x0 = math.floor((iw - sw) / 2)
			local y0 = math.floor((ih - (3 * rh + ctrlH + lift + 14)) / 2) + math.floor(headS / 2)
			for k, a in AUDIO do
				sliderRow(inner, a, sw, rh).Position = UDim2.fromOffset(x0, y0 + (k - 1) * rh)
			end
			local m = muteButton(inner, if touch then 120 else 160, ctrlH)
			m.root.AnchorPoint = Vector2.new(1, 0)
			m.root.Position = UDim2.fromOffset(x0 + sw, y0 + 3 * rh + 14)
			sheets.sound = p
		end
		do
			local p, inner, iw, ih = sheet("Sheet_lang", 0, bodyW)
			heading(inner, ICON.language, "settings.language", headS)
			local top0 = headS + (if touch then 14 else 22)
			local bh = ih - top0 - lift - (if touch then 6 else 12)
			local bw = math.min(math.floor((iw - 2 * gap) / 2), math.floor(bh * 1.25))
			local x0 = math.floor((iw - (2 * bw + 2 * gap)) / 2)
			langButton(inner, "en", bw, bh, true).root.Position = UDim2.fromOffset(x0, top0)
			langButton(inner, "ar", bw, bh, true).root.Position = UDim2.fromOffset(x0 + bw + 2 * gap, top0)
			sheets.lang = p
		end
		do
			local p, inner, iw, ih = sheet("Sheet_drive", 0, bodyW)
			heading(inner, ICON.wheel, "settings.driving", headS)
			local top0 = headS + (if touch then 8 else 14)
			local page = Make.frame(inner, "Page")
			page.Position = UDim2.fromOffset(0, top0)
			page.Size = UDim2.fromOffset(iw, ih - top0)
			drivePage(page, iw, ih - top0)
			sheets.drive = p
		end
	else
		-- Concept 3: three panels, the driving options a sheet over the right.
		local avail = bodyW - 2 * gap
		local tW = math.floor(avail * 0.41)
		local sW = math.floor(avail * 0.28)
		local lW = avail - tW - sW

		-- TIME OF DAY: the two pictures stacked, the clock under them.
		do
			local p = panel(body, "Time", 0, 0, tW, bodyH)
			local inner, iw, ih = inside(p, pad)
			heading(inner, ICON.sun, "settings.time", headS)
			local top0 = headS + (if touch then 8 else 12)
			local cardsH = ih - top0 - ctrlH - lift - (if touch then 10 else 14)
			local ch = math.floor((cardsH - lift - (if touch then 6 else 10)) / 2)
			skyCard(inner, "sunset", iw, ch).Position = UDim2.fromOffset(0, top0)
			skyCard(inner, "night", iw, ch).Position = UDim2.fromOffset(0, top0 + ch + lift + (if touch then 6 else 10))
			timeRow(inner, iw, ctrlH).Position = UDim2.fromOffset(0, ih - ctrlH - lift)
		end
		-- SOUND: three faders, MUTE ALL under them.
		do
			local p = panel(body, "Sound", tW + gap, 0, sW, bodyH)
			local inner, iw, ih = inside(p, pad)
			heading(inner, ICON.sound, "settings.sound", headS)
			local top0 = headS + (if touch then 10 else 16)
			local fh = ih - top0 - ctrlH - lift - (if touch then 10 else 14)
			local fw = math.floor(iw / 3)
			for k, a in AUDIO do
				fader(inner, a, fw, fh).Position = UDim2.fromOffset((k - 1) * fw, top0)
			end
			muteButton(inner, iw, ctrlH).root.Position = UDim2.fromOffset(0, ih - ctrlH - lift)
		end
		-- LANGUAGE: the two stacked, DRIVING under them.
		local driving: Frame
		do
			local p = panel(body, "Language", tW + gap + sW + gap, 0, lW, bodyH)
			local inner, iw, ih = inside(p, pad)
			heading(inner, ICON.language, "settings.language", headS)
			local top0 = headS + (if touch then 10 else 16)
			local driveH = ctrlH + (if touch then 6 else 8)
			local area = ih - top0 - driveH - lift - (if touch then 12 else 18)
			local bh = math.floor((area - 2 * lift - (if touch then 8 else 12)) / 2)
			langButton(inner, "en", iw, bh, false).root.Position = UDim2.fromOffset(0, top0)
			langButton(inner, "ar", iw, bh, false).root.Position = UDim2.fromOffset(0, top0 + bh + lift + (if touch then 8 else 12))
			local d = raised(inner, "Driving", iw, driveH)
			d.root.Position = UDim2.fromOffset(0, ih - driveH - lift)
			local group = Make.frame(d.root, "Group")
			group.AnchorPoint = Vector2.new(0.5, 0.5)
			group.Position = UDim2.fromScale(0.5, 0.5)
			group.AutomaticSize = Enum.AutomaticSize.X
			group.Size = UDim2.fromOffset(0, driveH)
			Make.list(group, false, 8).VerticalAlignment = Enum.VerticalAlignment.Center
			icon(group, ICON.wheel, math.floor(driveH * 0.55)).LayoutOrder = 1
			local dw = words(group, "Word", Loc.t("settings.driving"), math.floor(driveH * 0.46))
			dw.AutomaticSize = Enum.AutomaticSize.X
			dw.Size = UDim2.fromOffset(0, driveH)
			dw.LayoutOrder = 2
			local more = words(group, "More", "›", math.floor(driveH * 0.6))
			more.AutomaticSize = Enum.AutomaticSize.X
			more.Size = UDim2.fromOffset(0, driveH)
			more.LayoutOrder = 3
			local sp, sInner, siw, sih = sheet("Sheet_drive", tW + gap, sW + gap + lW)
			heading(sInner, ICON.wheel, "settings.driving", headS)
			local top1 = headS + (if touch then 8 else 14)
			local page = Make.frame(sInner, "Page")
			page.Position = UDim2.fromOffset(0, top1)
			page.Size = UDim2.fromOffset(siw, sih - top1)
			drivePage(page, siw, sih - top1)
			driving = sp
			d.root.Activated:Connect(function()
				open(driving)
			end)
		end
	end

	local stage = Make.frame(root, "Stage")
	stage.Size = UDim2.fromOffset(0, 0)
	stage.Visible = false

	local unwatchSky = Sky.watch(function()
		if root.Parent then
			paintAll()
		end
	end)
	for _, attr in {
		SunsetSpeedos.ATTRIBUTE,
		CameraViews.ATTRIBUTE,
		SteeringWheels.ATTRIBUTE,
		CockpitArms.ATTRIBUTE,
		ClearUi.ATTRIBUTE,
		Fade.ATTRIBUTE,
		"HudDesk",
		"FxSmoke",
		"FxSpeedLines",
		"AudioEngine",
		"AudioUi",
		"AudioSfx",
	} do
		table.insert(cleanup, player:GetAttributeChangedSignal(attr):Connect(function()
			if root.Parent then
				paintAll()
			end
		end))
	end
	paintAll()
	-- The sky labels' Arabic stands after the English, which is measured once
	-- it has been laid out.
	task.defer(paintAll)

	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(head, Vector2.new(-Theme.slide, 0))
		Motion.arrive(cash.root, Vector2.new(Theme.slide, 0))
		Motion.arrive(body, Vector2.new(0, Theme.slide))
	end

	return {
		root = root,
		stage = stage,
		scale = s,
		barFoot = bodyY,
		setCash = cash.set,
		fill = function()
			paintAll()
		end,
		refresh = paintAll,
		pop = function(_key: string) end,
		cols = function(): number
			return 1
		end,
		focus = function(_key: string?, _quiet: boolean?) end,
		destroy = function()
			unwatchSky()
			for _, c in cleanup do
				c:Disconnect()
			end
			table.clear(cleanup)
			root:Destroy()
		end,
		intro = intro,
		outro = function(): number
			return 0
		end,
	}
end

SettingsDeck.build = build

return SettingsDeck
