--!strict
-- Settings (the owner, 2026-12-09: "the same button treatment and work do
-- for the settings page but also completely overhaul the settings page ...
-- the time adjustments should be there, audio, language (english arabic -
-- put flags also for each (saudi and uk or something)"). Of the five HTML
-- concepts the owner had 3 and 5 built in the game, then matched 1:1 to the
-- concepts, then picked this, concept 3 as first built (commit f7401dc):
-- "leets go with one screen before, just size and possition it like shop".
-- Time, sound and language on one screen, the sound three faders like a
-- mixer, DRIVING opening the rest over the right side. Then: "settings can
-- be bigger than it is now i didnt mean to make it exactly the same
-- proportion just scale it down a bit from origional size": the first
-- build's layout at LAYOUT's sizes, with BACK in the bottom left as the
-- store's.
-- The buttons are the store's and the garage's (Theme.raised): the dark block
-- over its lip, the light block for what is picked, the store's orange (Fade)
-- for a switch that is on.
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
local Store = require(script.Parent:WaitForChild("Store"))

local SettingsDeck = {}

-- The body's size and its panels' (the owner, 2026-12-09, set on a VARY
-- row in the game). First "scale it down a bit from origional size"; then
-- language "take up less space and almost match width of center sound",
-- DRIVING bigger "with the extra vert space", TIME OF DAY narrower, and
-- after TIME OF DAY alone was made shorter, "they should all be the same
-- height ... but also decrease height of sounds".
-- `size`: the body's scale against the first build's; `timeW`, `soundW`,
-- `langW`: each panel's width as a share of the first build's width (0.41,
-- 0.28, 0.31 then); `height`: on a PC, the three panels' one height as a
-- share of the room from the top row to BACK's row, from the top (on a
-- phone they reach the store page's foot instead: the owner, 2026-12-09,
-- "make the vert of the settings bottom go down to the bottom of the
-- store"); `drive`: DRIVING's
-- height over a control's (1.2 then); `head`: the panels' headings' size
-- over the first build's (the owner: "increase the size of the settings
-- headers ... its soo small right now").
local LAYOUT: { [string]: number } = { size = 0.94, timeW = 0.31, height = 0.9, soundW = 0.27, langW = 0.26, drive = 1.9, head = 1.25 }

-- VARY, in the top row where it moves nothing (the owner, 2026-12-09: "move
-- the vary menu to the top bar where it doesnt affect anything"): a tap on
-- its name picks the next knob, − and + set it. The values in use are the
-- LocalPlayer attribute SettingsVary ("size=0.94,timeW=..."), which the menu
-- redraws Settings on (Menu/init); unset, LAYOUT. It goes once the owner has
-- set them, and their numbers become LAYOUT.
type Knob = { id: string, label: string, step: number, min: number, max: number }
local KNOBS: { Knob } = {
	{ id = "size", label = "SIZE", step = 0.02, min = 0.6, max = 1.1 },
	{ id = "head", label = "HEADINGS", step = 0.05, min = 0.8, max = 2 },
	{ id = "timeW", label = "TIME W", step = 0.01, min = 0.2, max = 0.5 },
	{ id = "soundW", label = "SOUND W", step = 0.01, min = 0.18, max = 0.4 },
	{ id = "langW", label = "LANG W", step = 0.01, min = 0.16, max = 0.4 },
	{ id = "drive", label = "DRIVE H", step = 0.1, min = 1, max = 3 },
}
local VARY_ATTRIBUTE = "SettingsVary"
-- The knob VARY is on, kept while Settings is redrawn.
local knobAt = 1

local function varied(): { [string]: number }
	local out: { [string]: number } = {}
	for id, n in LAYOUT do
		out[id] = n
	end
	local v = Players.LocalPlayer:GetAttribute(VARY_ATTRIBUTE)
	if type(v) == "string" then
		for id, n in string.gmatch(v, "(%w+)=([%d%.]+)") do
			local x = tonumber(n)
			if out[id] ~= nil and x then
				out[id] = x
			end
		end
	end
	return out
end

local function setVaried(values: { [string]: number })
	local parts = {}
	for _, k in KNOBS do
		table.insert(parts, string.format("%s=%.2f", k.id, values[k.id]))
	end
	Players.LocalPlayer:SetAttribute(VARY_ATTRIBUTE, table.concat(parts, ","))
end

-- Where in the top row VARY ends: short of the cash (the store's room for
-- it, Store.luau's ROW.cash), reference pixels.
local VARY_RIGHT = { phone = 186, pc = 230 }

-- The room under the body BACK's row took (gap 8, height 36 or 42, margin 10
-- or 24) when the owner set the panels' widths; kept as their measure.
local FOOT_ROOM = { phone = 54, pc = 74 }

-- The least gap between BACK's right edge and the body's left on a phone,
-- reference pixels.
local BACK_CLEAR = 14

-- A colour along a sequence, `t` 0 to 1 (the clock's knob takes the day's
-- colour where it stands).
local function colorAt(seq: ColorSequence, t: number): Color3
	local kps = seq.Keypoints
	for i = 1, #kps - 1 do
		local a, b = kps[i], kps[i + 1]
		if t <= b.Time then
			return a.Value:Lerp(b.Value, (t - a.Time) / math.max(b.Time - a.Time, 1e-6))
		end
	end
	return kps[#kps].Value
end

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

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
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

	-- [ − ] the day's slider [ + ], and the time it is set to at the end of
	-- `head`, the panel's heading, so the slider has the row (the owner,
	-- 2026-12-09: "move the time up so slider has more space").
	local function timeRow(parent: Instance, w: number, h: number, head: Frame): Frame
		local row = Make.frame(parent, "Clock")
		row.Size = UDim2.fromOffset(w, h + lift)
		local gap = if touch then 6 else 10
		local bw = math.floor(h * 1.1)
		-- − and + drawn as bars: the display face's − is a short hyphen.
		local function step(name: string, plus: boolean, x: number, by: number)
			local r = raised(row, name, bw, h)
			r.root.Position = UDim2.fromOffset(x, 0)
			local barW, barH = math.floor(h * 0.36), math.max(3, math.floor(h * 0.1))
			for k, turn in (if plus then { 0, 90 } else { 0 }) :: { number } do
				local bar = Make.frame(r.face, "Bar" .. k, Theme.color.text, 0)
				bar.AnchorPoint = Vector2.new(0.5, 0.5)
				bar.Position = UDim2.fromScale(0.5, 0.5)
				bar.Size = UDim2.fromOffset(barW, barH)
				bar.Rotation = turn
				Make.corner(bar, 2)
			end
			r.root.Activated:Connect(function()
				Sound.play("tick")
				setHour(Sky.clockTime() + by)
			end)
		end
		step("Minus", false, 0, -CLOCK.step)
		step("Plus", true, w - bw, CLOCK.step)
		-- The knob's half is kept clear at each end, so it never meets − or +.
		local knobS = math.floor(h * 0.84)
		local trackX = bw + gap + math.floor(knobS / 2)
		local trackW = w - 2 * trackX
		local hit = hitBox(row, "Track")
		hit.Position = UDim2.fromOffset(trackX, 0)
		hit.Size = UDim2.fromOffset(trackW, h)
		-- The day's colours in a dark groove (the owner, 2026-12-09: "make
		-- the time of day clokc more visually better"); the rest of the day
		-- after the time set is dimmed, so the bar reads as the day so far.
		local railH = math.max(10, math.floor(h * 0.36))
		local groove = Make.frame(hit, "Groove", block.lip, 0)
		groove.AnchorPoint = Vector2.new(0.5, 0.5)
		groove.Position = UDim2.fromScale(0.5, 0.5)
		groove.Size = UDim2.new(1, railH, 0, railH + 6)
		Make.corner(groove, Theme.radius.pill)
		local rail = Make.frame(groove, "Rail", Color3.new(1, 1, 1), 0)
		rail.AnchorPoint = Vector2.new(0.5, 0.5)
		rail.Position = UDim2.fromScale(0.5, 0.5)
		rail.Size = UDim2.new(1, -6, 0, railH)
		Make.corner(rail, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Color = CLOCK_COLORS
		g.Parent = rail
		local ahead = Make.frame(rail, "Ahead", block.lip, 0.45)
		ahead.AnchorPoint = Vector2.new(1, 0)
		ahead.Position = UDim2.fromScale(1, 0)
		Make.corner(ahead, Theme.radius.pill)
		-- The knob wears the sky's colour where it stands.
		local k = knob(hit, knobS)
		local dot = Make.frame(k, "Dot", Color3.new(1, 1, 1), 0)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 0.5)
		dot.Size = UDim2.fromScale(0.46, 0.46)
		dot.ZIndex = 4
		Make.corner(dot, Theme.radius.pill)
		-- The heading's icon follows the sky: the sun, or the moon at night.
		local headIcon = head:FindFirstChild("Icon") :: ImageLabel?
		local headH = head.Size.Y.Offset
		local time = words(head, "Time", Sky.formatClock(), headH, Theme.color.gold)
		time.AnchorPoint = Vector2.new(1, 0)
		time.Position = UDim2.fromScale(1, 0)
		time.Size = UDim2.new(0.5, 0, 1, 0)
		time.TextXAlignment = Enum.TextXAlignment.Right
		drag(hit, false, function(f: number)
			-- To the nearest five minutes.
			setHour(math.floor((CLOCK.from + f * (CLOCK.to - CLOCK.from)) * 12 + 0.5) / 12)
		end)
		table.insert(painters, function()
			local c = Sky.clockTime()
			local f = math.clamp((c - CLOCK.from) / (CLOCK.to - CLOCK.from), 0, 1)
			k.Position = UDim2.fromScale(f, 0.5)
			dot.BackgroundColor3 = colorAt(CLOCK_COLORS, f)
			ahead.Size = UDim2.fromScale(1 - f, 1)
			ahead.Visible = f < 0.99
			time.Text = Sky.formatClock()
			if headIcon then
				local cell = if Sky.current() == "night" then ICON.moon else ICON.sun
				headIcon.ImageRectOffset =
					Vector2.new((cell % ART.cols) * ART.cell + ART.crop, (cell // ART.cols) * ART.cell + ART.crop)
			end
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

	-- ENGLISH or العربية, each in its own words, with its flag before it.
	local function langButton(parent: Instance, id: string, w: number, h: number): Raised
		local r = raised(parent, "Lang_" .. id, w, h, Theme.radius.lg)
		local group = Make.frame(r.root, "Group")
		group.AnchorPoint = Vector2.new(0.5, 0.5)
		group.Position = UDim2.fromScale(0.5, 0.5)
		group.AutomaticSize = Enum.AutomaticSize.X
		local list = Make.list(group, false, 12)
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		-- Flag and word fit the button's width (LANG W narrows it): ENGLISH
		-- is about 4.6 of its size wide.
		local flagW = math.min(math.floor(h * 0.42 * 1.5), if touch then 60 else 84, math.floor(w * 0.32))
		local f = flag(group, if id == "ar" then FLAG.ar else FLAG.en, flagW)
		f.LayoutOrder = 1
		local wordS = math.min(math.floor(h * 0.24), if touch then 20 else 26, math.floor((w - flagW - 28) / 4.6))
		-- Arabic reads smaller than the display face at one size.
		local t = words(group, "Word", if id == "ar" then "العربية" else "ENGLISH", wordS)
		t.LayoutOrder = 2
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, wordS + 6)
		group.Size = UDim2.fromOffset(0, h)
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
	-- The top: the screen's name, VARY and the cash; BACK under the body.
	------------------------------------------------------------------
	local L = varied()
	local rowH = Chrome.rowHeight(touch)
	local tabH = if touch then 36 else 42
	local onRow = Chrome.rowMiddle(gui, s)
	local rowLeft = TopBar.rowLeft()
	local margin = if touch then 14 else 24
	local middle = margin + math.floor(rowH / 2)
	local bodyY = if touch then 6 else 14
	-- The store page's foot on a phone, where the body ends too.
	local storeFoot: number? = nil
	local backH: number? = nil
	if onRow then
		middle = onRow
		-- As far under the top bar as the store's top, and two more (the
		-- owner, 2026-12-09: "make sure the gap between the top roblox bar
		-- and the top of settings is the same as store (if not a couple points
		-- more)"): its header's top on a phone, its page's on a PC.
		-- Then level with it exactly, as is the foot (the owner, 2026-12-09:
		-- "synthesize the vertical alignment between settings store and back
		-- button more"): on a phone the panels run from the store's tabs' top
		-- to its page's foot, and BACK, as tall as the tabs, ends there too.
		local at = Store.place(gui, ctx, s, room)
		-- (Rounded, not cut: an offset is whole pixels, and cutting left the
		-- panels a pixel short of both lines.)
		bodyY = if at.joined then math.floor(Store.tabsTop(at) + 0.5) else math.floor(at.panelY) + 2
		if at.joined then
			storeFoot, backH = Store.backLine(at)
		end
	else
		bodyY = margin + rowH + 8
	end
	local titleX = if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / s, margin) else margin

	local top = Make.frame(root, "Top")
	top.Size = UDim2.fromOffset(room.X, 0)
	-- The name in the top row, where BACK stood before it.
	local head = Make.frame(top, "Head")
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.Position = UDim2.fromOffset(titleX, middle)
	head.Size = UDim2.fromOffset(0, tabH + lift)
	head.AutomaticSize = Enum.AutomaticSize.X
	Make.list(head, false, if touch then 12 else 16)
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

	local cash = Chrome.cash(top, touch, false, room.X, middle)

	-- VARY: [ NAME ] [ − value + ], right of the name, short of the cash.
	do
		local h = tabH - lift - 4
		local nameW, stepW, valueW = 108, 36, 54
		local row = Make.frame(top, "Vary")
		row.AnchorPoint = Vector2.new(1, 0.5)
		row.Position = UDim2.fromOffset(room.X - (if touch then VARY_RIGHT.phone else VARY_RIGHT.pc), middle)
		row.Size = UDim2.fromOffset(nameW + 2 * stepW + valueW + 18, h + lift)
		Make.list(row, false, 6).VerticalAlignment = Enum.VerticalAlignment.Center
		Make.solid(row)
		local nameB = raised(row, "Knob", nameW, h, Theme.radius.sm)
		nameB.root.LayoutOrder = 1
		local nameL = words(nameB.face, "Label", "", if touch then 13 else 15, Theme.color.gold)
		centred(nameL)
		local value = words(row, "Value", "", if touch then 16 else 18)
		local function show()
			local k = KNOBS[knobAt]
			nameL.Text = "‹ " .. k.label .. " ›"
			value.Text = string.format("%.2f", varied()[k.id])
		end
		nameB.root.Activated:Connect(function()
			Sound.play("select")
			knobAt = knobAt % #KNOBS + 1
			show()
		end)
		local function stepper(name: string, sign: number, order: number)
			local b = raised(row, name, stepW, h, Theme.radius.sm)
			b.root.LayoutOrder = order
			centred(words(b.face, "Label", if sign < 0 then "–" else "+", if touch then 18 else 20))
			b.root.Activated:Connect(function()
				local k = KNOBS[knobAt]
				local now = varied()
				local n = math.clamp(now[k.id] + sign * k.step, k.min, k.max)
				now[k.id] = math.floor(n / k.step + 0.5) * k.step
				Sound.play("tick")
				setVaried(now)
			end)
		end
		stepper("Minus", -1, 2)
		show()
		value.Size = UDim2.fromOffset(valueW, h)
		value.TextXAlignment = Enum.TextXAlignment.Center
		value.LayoutOrder = 3
		stepper("Plus", 1, 4)
	end

	------------------------------------------------------------------
	-- The body.
	------------------------------------------------------------------
	-- Laid out as first built, then drawn at LAYOUT's `size`, centred, from
	-- under the top row down to BACK's row; each panel as wide as its share
	-- of the first build's width.
	local gap = if touch then 10 else 14
	local pad = if touch then 10 else 16
	local headS = math.floor((if touch then 17 else 22) * L.head)
	local ctrlH = if touch then 30 else 40
	-- The panels' widths were set by the owner against this room: from the
	-- top row down to the row BACK then had under the body (its gap, height
	-- and margin), so it stays the measure though BACK has moved.
	local foot = room.Y - (if touch then FOOT_ROOM.phone else FOOT_ROOM.pc)
	local fullH = math.max(math.floor((foot - bodyY) / L.size), 250)
	local avail = math.min(room.X - 2 * margin, math.floor(fullH * 2.4), 1180) - 2 * gap
	local bodyH = math.floor(fullH * L.height)
	if storeFoot then
		bodyH = math.floor((storeFoot - bodyY) / L.size + 0.5)
		-- BACK stands at the left beside the body: the body, centred, keeps
		-- its left edge BACK_CLEAR past BACK's right (the owner, 2026-12-09,
		-- on their phone: "back button seems to overlap a bit on settings
		-- page"). Narrowed, not moved, so it stays under the store's middle.
		local half = room.X / 2 - (Chrome.backRight(touch) + BACK_CLEAR)
		local shares = L.timeW + L.soundW + L.langW
		avail = math.min(avail, math.floor((2 * half / L.size - 2 * gap) / shares))
	end
	local tW = math.floor(avail * L.timeW)
	local sW = math.floor(avail * L.soundW)
	local lW = math.floor(avail * L.langW)
	local bodyW = tW + sW + lW + 2 * gap
	local body = Make.frame(root, "Body")
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.fromOffset(math.floor(room.X / 2), bodyY)
	body.Size = UDim2.fromOffset(bodyW, bodyH)
	Make.scale(body).Scale = L.size
	-- A tap on the body (a panel, or between two) is a tap on Settings, not
	-- one outside it that closes the menu (the owner, 2026-12-09: "make sure
	-- when i click the blue pannel aprt it doesnt count as me clicking behind
	-- and disappears").
	Make.solid(body)
	-- BACK at the left, its foot level with the body's, which is the store
	-- page's (Chrome.back), so both screens put it on the same spot; in the
	-- corner on a PC.
	local back = Chrome.back(
		root,
		"settings.title",
		touch,
		false,
		room,
		storeFoot,
		function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
		backH
	)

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

	-- Concept 3: three panels, the driving options a sheet over the right.
	-- TIME OF DAY: the two pictures stacked, the clock under them.
	do
		local p = panel(body, "Time", 0, 0, tW, bodyH)
		local inner, iw, ih = inside(p, pad)
		local timeHead = heading(inner, ICON.sun, "settings.time", headS)
		local top0 = headS + (if touch then 8 else 12)
		local cardsH = ih - top0 - ctrlH - lift - (if touch then 10 else 14)
		local ch = math.floor((cardsH - lift - (if touch then 6 else 10)) / 2)
		skyCard(inner, "sunset", iw, ch).Position = UDim2.fromOffset(0, top0)
		skyCard(inner, "night", iw, ch).Position = UDim2.fromOffset(0, top0 + ch + lift + (if touch then 6 else 10))
		timeRow(inner, iw, ctrlH, timeHead).Position = UDim2.fromOffset(0, ih - ctrlH - lift)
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
		local driveH = math.floor(ctrlH * L.drive)
		-- Its words grow with it only so far.
		local driveS = math.min(driveH, math.floor(ctrlH * 1.4))
		local area = ih - top0 - driveH - lift - (if touch then 12 else 18)
		local bh = math.floor((area - 2 * lift - (if touch then 8 else 12)) / 2)
		langButton(inner, "en", iw, bh).root.Position = UDim2.fromOffset(0, top0)
		langButton(inner, "ar", iw, bh).root.Position = UDim2.fromOffset(0, top0 + bh + lift + (if touch then 8 else 12))
		local d = raised(inner, "Driving", iw, driveH)
		d.root.Position = UDim2.fromOffset(0, ih - driveH - lift)
		local group = Make.frame(d.root, "Group")
		group.AnchorPoint = Vector2.new(0.5, 0.5)
		group.Position = UDim2.fromScale(0.5, 0.5)
		group.AutomaticSize = Enum.AutomaticSize.X
		group.Size = UDim2.fromOffset(0, driveH)
		Make.list(group, false, 8).VerticalAlignment = Enum.VerticalAlignment.Center
		icon(group, ICON.wheel, math.floor(driveS * 0.55)).LayoutOrder = 1
		local dw = words(group, "Word", Loc.t("settings.driving"), math.floor(driveS * 0.46))
		dw.AutomaticSize = Enum.AutomaticSize.X
		dw.Size = UDim2.fromOffset(0, driveH)
		dw.LayoutOrder = 2
		local more = words(group, "More", "›", math.floor(driveS * 0.6))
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
		Motion.arrive(back, Vector2.new(-Theme.slide, 0))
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
