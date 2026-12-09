--!strict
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
-- Then, the same day: "make sure it is 1:1 the concept images ... dont focus
-- on sizing etc just make sure proportionately and visually it is 1:1". So
-- every piece stands where the concept (settings_concepts.html, drawn at the
-- phone emulator's 1254 x 576 capture) put it: its numbers are the concept's
-- pixels, `u(n)` of them, one scale for the whole screen. The concept's two
-- faces too: Montserrat ExtraBold on the buttons and labels, Roboto Condensed
-- bold italic on headings, the clock, the cards' words and the title.
--
-- The buttons are the store's and the garage's (Theme.raised): the dark block
-- over its lip, the light block for what is picked, the store's orange (Fade)
-- for a switch that is on. The LocalPlayer attribute SettingsLook picks the
-- layout (UI/Screens/Settings.look); LOOK, beside the title, walks the two,
-- and their versions from before the 1:1 match, while the owner chooses.
--
-- Time is the sky's (client/Sky): the two pictures pick the preset, and the
-- time slider sets the clock from 6 AM to midnight, picking Sunset or Night
-- by itself as it crosses CLOCK.night. Sound is the three volume attributes
-- the game reads (unset is full). Language is Loc's: ENGLISH and العربية, each
-- with its flag (art/settings/make.py), set the attribute Loc.ATTRIBUTE, and
-- the menu rebuilds in it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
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
-- "one_before" / "cards_before" are the same two as first built that day,
-- before they were matched 1:1 (SettingsDeckBefore), kept so the owner can
-- compare the two in the game (the owner, 2026-12-09: "upload the before and
-- after ... so i can switch between them").
SettingsDeck.LOOKS = { "one", "cards", "one_before", "cards_before" }
SettingsDeck.LOOK_NAMES = {
	one = "ONE SCREEN",
	cards = "CARDS",
	one_before = "ONE SCREEN (BEFORE)",
	cards_before = "CARDS (BEFORE)",
} :: { [string]: string }
local LOOK_NAMES = SettingsDeck.LOOK_NAMES
local LOOK_ATTRIBUTE = "SettingsLook"

-- The icons (white, tinted) and the flags: art/settings/make.py's sheets.
local ART = {
	icons = "rbxassetid://120660374717226",
	cell = 128,
	cols = 5,
	-- The 24-unit icon is drawn 76 px wide in its 128 px cell: cut to it,
	-- an icon of `size` is the concept's svg of that width.
	crop = 26,
	flags = "rbxassetid://101253771770815",
	flagW = 240,
	flagH = 160,
}
local ICON = { sun = 0, moon = 1, sound = 2, language = 3, wheel = 4, engine = 5, exhaust = 6, tap = 7, gauge = 8 }
local FLAG = { en = 0, ar = 1 }

-- The sky pictures (Make.art.skySunset / skyNight, 540 x 256) have their
-- bottom right corner cut; the cards show them short of it.
local SKY_RECT = Vector2.new(510, 228)

-- The concept's own measures, its pixels: the body under the top row (from
-- its left edge to the cash's right one), and how far its top stands below
-- the row's middle.
local STAGE = { w = 1046, h = 430, below = 49 }
-- Not blown up past this on a big screen.
local MAX_SCALE = 1.1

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

-- The concept's colours: a panel's smoked dusk and its faint cream edge (a
-- sheet the concept's 97%, what it covers just showing through), the
-- game darkened behind the page, a divider between rows, a switch's dot.
local PANEL = { color = Color3.fromHex("#1B1423"), alpha = 0.12, edge = 0.87, sheet = 0.03 }
local DIM = { color = Color3.fromHex("#0B0710"), alpha = 0.65 }
local DIVIDER = 0.92
local DOT_OFF = Color3.fromHex("#8A7D93")
local SHADOW = Color3.fromHex("#0E0914")

-- The concept's faces. Roboto Condensed bold italic is Theme's display face;
-- the numbers' is the same, upright.
local COND = Theme.type.title.font
local COND_UP = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
local MONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal)

local function num(attr: string): number
	local v = Players.LocalPlayer:GetAttribute(attr)
	return if type(v) == "number" then math.clamp(v, 0, 1) else 1
end

local function bool(attr: string, default: boolean): boolean
	local v = Players.LocalPlayer:GetAttribute(attr)
	return if type(v) == "boolean" then v else default
end

-- A size in the concept's CSS pixels is the em; Roblox's TextSize is the
-- line, which is the em and the face's leading. So each face is drawn its
-- leading up to stand as large as in the concept (Montserrat's line is 1.22
-- em, Roboto Condensed's 1.17).
local LINE = { mont = 1.22, cond = 1.17 }
-- Arabic (UTF-8 lead bytes 0xD8 to 0xDB) is drawn in Roblox's fallback face,
-- small and light beside the concept's Cairo: half again and more up (the
-- concept's words measured against the game's, 2026-12-09), thickened by an
-- outline of its own colour.
local ARABIC_UP = 1.6
local ARABIC_THICK = 0.016
-- Roblox's Roboto Condensed stops at Bold, lighter than the concept's: an
-- outline of its own colour, this much of its size, brings it to weight.
local COND_THICK = 0.02

local function isArabic(text: string): boolean
	return string.find(text, "[\216-\219]") ~= nil
end

local function words(parent: Instance, name: string, text: string, size: number, font: Font?, color: Color3?): TextLabel
	local face = font or COND
	local t = Make.text(parent, name, text, Theme.type.title, color or Theme.color.text)
	t.FontFace = face
	local line = if face == COND or face == COND_UP then LINE.cond else LINE.mont
	local arabic = isArabic(text)
	if arabic then
		-- Upright, as the concept's Cairo is (the fallback leans with an
		-- italic face).
		t.FontFace = MONT
	end
	t.TextSize = math.floor(size * line * (if arabic then ARABIC_UP else 1) + 0.5)
	t.TextTruncate = Enum.TextTruncate.None
	local thickBy = if arabic then ARABIC_THICK elseif line == LINE.cond then COND_THICK else 0
	if thickBy > 0 then
		local thick = Make.stroke(t, t.TextColor3, math.max(0.4, t.TextSize * thickBy))
		thick.Name = "Thick"
		thick.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	end
	return t
end

-- A label's colour, its thickening outline with it.
local function ink(t: TextLabel, color: Color3)
	t.TextColor3 = color
	local thick = t:FindFirstChild("Thick")
	if thick and thick:IsA("UIStroke") then
		thick.Color = color
	end
end

-- How wide a word is in the buttons' face, measured in Gotham Black (the old
-- enum has no Montserrat; as wide as its ExtraBold, a touch more: room to spare).
local function wide(text: string, size: number): number
	local px = size * LINE.mont
	local ok, v = pcall(function()
		return TextService:GetTextSize(text, px, Enum.Font.GothamBlack, Vector2.new(4096, 4096)).X
	end)
	return if ok then v else math.floor(#text * px * 0.75)
end

local function icon(parent: Instance, cell: number, size: number, color: Color3?): ImageLabel
	local i = Make.image(parent, "Icon", ART.icons, color or Theme.color.gold)
	i.ImageRectSize = Vector2.new(ART.cell - 2 * ART.crop, ART.cell - 2 * ART.crop)
	i.ImageRectOffset = Vector2.new((cell % ART.cols) * ART.cell + ART.crop, (cell // ART.cols) * ART.cell + ART.crop)
	i.Size = UDim2.fromOffset(size, size)
	return i
end

local function flag(parent: Instance, which: number, w: number, radius: number): ImageLabel
	local f = Make.image(parent, "Flag", ART.flags)
	f.ImageRectSize = Vector2.new(ART.flagW, ART.flagH)
	f.ImageRectOffset = Vector2.new(which * ART.flagW, 0)
	f.Size = UDim2.fromOffset(w, math.floor(w * 2 / 3 + 0.5))
	Make.corner(f, radius)
	-- The concept's faint dark ring round it.
	Make.stroke(f, Color3.fromHex("#0E0914"), 1.5, 0.67)
	return f
end

local function centred(t: TextLabel)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.Size = UDim2.fromScale(1, 1)
end

-- Two crossed bars (✕) or a chevron (›): the faces have neither.
local function bars(parent: Instance, kind: "close" | "more", size: number, thick: number)
	local box = Make.frame(parent, if kind == "close" then "Close" else "More")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(size, size)
	for k = 1, 2 do
		local bar = Make.frame(box, "Bar" .. k, Theme.color.text, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		Make.corner(bar, Theme.radius.pill)
		if kind == "close" then
			bar.Position = UDim2.fromScale(0.5, 0.5)
			bar.Size = UDim2.fromOffset(size, thick)
			bar.Rotation = if k == 1 then 45 else -45
		else
			-- The concept's chevron: 6 across, 12 down in a 24 box.
			local arm = math.floor(size * 0.36 + 0.5)
			bar.Size = UDim2.fromOffset(arm, thick)
			bar.Position = UDim2.new(0.5, 0, 0.5, (if k == 1 then -1 else 1) * math.floor(arm * 0.35 + 0.5))
			bar.Rotation = if k == 1 then 45 else -45
		end
	end
	return box
end

local function build(gui: ScreenGui, ctx: Types.Ctx, look: string): Types.View
	local touch = ctx.touch
	local s, room = Theme.fit(touch, ctx.screen)
	local player = Players.LocalPlayer

	local root = Make.frame(gui, "SettingsDeck")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	------------------------------------------------------------------
	-- The concept's grid: `u(n)` is n of its pixels here.
	------------------------------------------------------------------
	local margin = if touch then 14 else 24
	local rowH = Chrome.rowHeight(touch)
	local middle = Chrome.rowMiddle(gui, s) or (margin + math.floor(rowH / 2))
	local k = math.min(
		(room.X - 2 * margin) / STAGE.w,
		(room.Y - middle - margin) / (STAGE.below + STAGE.h),
		MAX_SCALE
	)
	local function u(n: number): number
		return if n > 0 then math.max(1, math.floor(n * k + 0.5)) else math.floor(n * k + 0.5)
	end
	local bodyW, bodyH = u(STAGE.w), u(STAGE.h)
	local x0 = math.floor((room.X - bodyW) / 2)
	local y0 = middle + u(STAGE.below)
	local lift = u(6)

	-- The game behind the page, darkened as in the concept.
	local dim = Make.frame(root, "Dim", DIM.color, DIM.alpha)
	dim.Position = UDim2.fromOffset(-room.X, -room.Y)
	dim.Size = UDim2.fromOffset(room.X * 3, room.Y * 3)
	dim.ZIndex = 0

	local painters: { () -> () } = {}
	local cleanup: { RBXScriptConnection } = {}
	local function paintAll()
		for _, p in painters do
			p()
		end
	end

	local light, block = Theme.raised.light, Theme.raised.block

	-- A straight raised block (the garage's tiles): a face over its lip, `lift`
	-- under it. Its contents go on the face, which sinks part way onto the lip
	-- under a press. `paint` recolours it.
	type Raised = { root: TextButton, face: Frame, paint: (tone: Theme.Raised) -> () }
	local function raised(parent: Instance, name: string, w: number, h: number, radius: number): Raised
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.Text = ""
		b.BackgroundTransparency = 1
		b.BorderSizePixel = 0
		b.Size = UDim2.fromOffset(w, h)
		local face, lip = Make.raiseBox(b, block.top, block.lip, radius)
		lip.Position = UDim2.fromOffset(0, lift)
		local fade = Instance.new("UIGradient")
		fade.Parent = face
		local function paint(t: Theme.Raised)
			face.BackgroundColor3 = Color3.new(1, 1, 1)
			fade.Color = ColorSequence.new(t.top, t.foot)
			fade.Rotation = t.turn
			lip.BackgroundColor3 = t.lip
		end
		paint(block)
		local sink = math.floor(lift / 2)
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

	local function picked(r: Raised, label: TextLabel?, on: boolean)
		r.paint(if on then light else block)
		if label then
			ink(label, if on then light.ink else block.ink)
		end
	end

	-- A button of words: a raised block with its label in the middle.
	local function wordButton(parent: Instance, name: string, text: string, w: number, h: number, size: number, radius: number?): (Raised, TextLabel)
		local r = raised(parent, name, w, h, radius or u(11))
		local t = words(r.face, "Label", text, size, MONT)
		centred(t)
		return r, t
	end

	local function panel(parent: Instance, name: string, x: number, y: number, w: number, h: number): Frame
		local p = Make.frame(parent, name, PANEL.color, PANEL.alpha)
		p.Position = UDim2.fromOffset(x, y)
		p.Size = UDim2.fromOffset(w, h)
		Make.corner(p, u(18))
		Make.stroke(p, Theme.color.text, 1, PANEL.edge)
		return p
	end

	-- Something placed at the concept's x, y (its pixels) inside `parent`.
	local function at(o: GuiObject, x: number, y: number)
		o.Position = UDim2.fromOffset(u(x), u(y))
	end

	-- The concept's heading: a gold icon, its words in the display face.
	local function heading(parent: Instance, cell: number, key: string, x: number, y: number): Frame
		local row = Make.frame(parent, "Heading")
		row.Size = UDim2.fromOffset(u(400), u(24))
		at(row, x, y)
		local i = icon(row, cell, u(24))
		i.AnchorPoint = Vector2.new(0, 0.5)
		i.Position = UDim2.fromScale(0, 0.5)
		local t = words(row, "Title", Loc.t(key), u(23))
		t.Position = UDim2.fromOffset(u(34), 0)
		t.Size = UDim2.new(1, -u(34), 1, 0)
		return row
	end

	-- A drag along `hit`: `onFrac` gets 0 to 1 from its left (or its foot).
	local function drag(hit: GuiButton, vertical: boolean, onFrac: (f: number) -> ())
		local dragging = false
		local function to(p: Vector3)
			local pos, size = hit.AbsolutePosition, hit.AbsoluteSize
			local f = if vertical
				then 1 - (p.Y - pos.Y) / math.max(size.Y, 1)
				else (p.X - pos.X) / math.max(size.X, 1)
			onFrac(math.clamp(f, 0, 1))
		end
		hit.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				to(io.Position)
			end
		end)
		table.insert(cleanup, UserInputService.InputChanged:Connect(function(io: InputObject)
			if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch) then
				to(io.Position)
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

	-- The concept's knob: a light disc (white to cream) over its lip.
	local function knob(parent: Instance): Frame
		local size = u(32)
		local kb = Make.frame(parent, "Knob")
		kb.AnchorPoint = Vector2.new(0.5, 0.5)
		kb.Size = UDim2.fromOffset(size, size)
		kb.ZIndex = 3
		local under = Make.frame(kb, "Lip", light.lip, 0)
		under.Size = UDim2.fromScale(1, 1)
		under.Position = UDim2.fromOffset(0, u(4))
		Make.corner(under, Theme.radius.pill)
		local top = Make.frame(kb, "Face", Color3.new(1, 1, 1), 0)
		top.Size = UDim2.fromScale(1, 1)
		Make.corner(top, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new(light.top, light.foot)
		g.Rotation = 90
		g.Parent = top
		return kb
	end

	-- A track: the dark groove and its orange fill, `vertical` filling up.
	local function track(parent: Instance, thick: number, vertical: boolean): (Frame, Frame, UIGradient)
		local rail = Make.frame(parent, "Rail", block.lip, 0)
		Make.corner(rail, Theme.radius.pill)
		if vertical then
			rail.AnchorPoint = Vector2.new(0.5, 0)
			rail.Position = UDim2.fromScale(0.5, 0)
			rail.Size = UDim2.new(0, thick, 1, 0)
		else
			rail.AnchorPoint = Vector2.new(0, 0.5)
			rail.Position = UDim2.fromScale(0, 0.5)
			rail.Size = UDim2.new(1, 0, 0, thick)
		end
		local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
		Make.corner(fill, Theme.radius.pill)
		if vertical then
			fill.AnchorPoint = Vector2.new(0, 1)
			fill.Position = UDim2.fromScale(0, 1)
		end
		local g = Instance.new("UIGradient")
		-- The concept's fill: orange at its start (the left, or the foot),
		-- red at its end.
		g.Rotation = if vertical then 270 else 0
		g.Parent = fill
		return rail, fill, g
	end

	------------------------------------------------------------------
	-- The pieces each layout is made from, sized in the concept's pixels.
	------------------------------------------------------------------

	-- Sunset or Night, its picture: the light rim inside its edge and the
	-- tick when picked, its name at its foot.
	local function skyCard(parent: Instance, id: string, w: number, h: number): Frame
		local radius = u(14)
		local holder = Make.frame(parent, "Sky_" .. id)
		holder.Size = UDim2.fromOffset(w, h)
		local under = Make.frame(holder, "Lip", block.lip, 0)
		under.Size = UDim2.fromScale(1, 1)
		under.Position = UDim2.fromOffset(0, lift)
		Make.corner(under, radius)
		local b = Instance.new("ImageButton")
		b.Name = "Picture"
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Image = if id == "night" then Make.art.skyNight else Make.art.skySunset
		b.ImageRectSize = SKY_RECT
		b.ScaleType = Enum.ScaleType.Crop
		b.Size = UDim2.fromScale(1, 1)
		Make.corner(b, radius)
		b.Parent = holder
		-- The rim inside the edge (the concept's outline, 4 in from it).
		local rimT = math.max(2, u(4))
		local rim = Make.frame(b, "Rim")
		rim.Position = UDim2.fromOffset(rimT, rimT)
		rim.Size = UDim2.new(1, -2 * rimT, 1, -2 * rimT)
		Make.corner(rim, math.max(radius - rimT, 2))
		local rimLine = Make.stroke(rim, Theme.color.text, rimT)
		-- The name and its Arabic, on one line from the bottom left.
		local en, ar = Loc.both("settings." .. id)
		local line = Make.frame(b, "Name")
		line.AnchorPoint = Vector2.new(0, 1)
		line.Position = UDim2.new(0, u(16), 1, -u(10))
		line.Size = UDim2.fromOffset(w, u(30))
		local list = Make.list(line, false, u(8))
		list.VerticalAlignment = Enum.VerticalAlignment.Bottom
		for i, word in { en, ar } do
			local t = words(line, if i == 1 then "English" else "Arabic", word, if i == 1 then u(26) else u(16))
			t.AutomaticSize = Enum.AutomaticSize.X
			t.Size = UDim2.fromOffset(0, u(30))
			t.TextStrokeColor3 = SHADOW
			t.TextStrokeTransparency = 0.45
			t.LayoutOrder = i
		end
		-- The tick: a light disc over its lip.
		local tickS = u(34)
		local tick = Make.frame(b, "Tick")
		tick.AnchorPoint = Vector2.new(1, 0)
		tick.Position = UDim2.new(1, -u(12), 0, u(12))
		tick.Size = UDim2.fromOffset(tickS, tickS)
		local tickLip = Make.frame(tick, "Lip", light.lip, 0)
		tickLip.Size = UDim2.fromScale(1, 1)
		tickLip.Position = UDim2.fromOffset(0, u(3))
		Make.corner(tickLip, Theme.radius.pill)
		local disc = Make.frame(tick, "Face", Theme.color.text, 0)
		disc.Size = UDim2.fromScale(1, 1)
		Make.corner(disc, Theme.radius.pill)
		local mark = words(disc, "Mark", "✓", u(19), MONT, Theme.color.ink)
		centred(mark)
		-- (The fallback ✓ is thin: an outline of its own colour thickens it.)
		Make.stroke(mark, Theme.color.ink, 1).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		table.insert(painters, function()
			local on = Sky.current() == id
			rimLine.Enabled = on
			tick.Visible = on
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

	-- [ − ] the day's slider [ + ]  5:30 PM, the concept's 56 high.
	local function timeRow(parent: Instance, w: number): Frame
		local h = u(56)
		local row = Make.frame(parent, "Clock")
		row.Size = UDim2.fromOffset(w, h)
		local gap, bw, bh, tw = u(14), u(54), u(50), u(118)
		local function step(name: string, plus: boolean, x: number, by: number)
			-- The faces' − and + are thin fallbacks: bars, the concept's 16 by 3.5.
			local r = raised(row, name, bw, bh, u(11))
			for n = 1, if plus then 2 else 1 do
				local bar = Make.frame(r.face, "Bar" .. n, Theme.color.text, 0)
				bar.AnchorPoint = Vector2.new(0.5, 0.5)
				bar.Position = UDim2.fromScale(0.5, 0.5)
				bar.Size = UDim2.fromOffset(u(16), math.max(2, u(3.5)))
				bar.Rotation = if n == 2 then 90 else 0
				Make.corner(bar, 1)
			end
			r.root.AnchorPoint = Vector2.new(0, 0.5)
			r.root.Position = UDim2.new(0, x, 0.5, -math.floor(lift / 2))
			r.root.Activated:Connect(function()
				Sound.play("tick")
				setHour(Sky.clockTime() + by)
			end)
		end
		local trackW = w - 2 * bw - tw - 4 * gap
		step("Minus", false, 0, -CLOCK.step)
		step("Plus", true, bw + gap + trackW + gap, CLOCK.step)
		local hit = hitBox(row, "Track")
		hit.Position = UDim2.fromOffset(bw + gap, 0)
		hit.Size = UDim2.fromOffset(trackW, h)
		local rail = Make.frame(hit, "Rail", Color3.new(1, 1, 1), 0)
		rail.AnchorPoint = Vector2.new(0, 0.5)
		rail.Position = UDim2.fromScale(0, 0.5)
		rail.Size = UDim2.new(1, 0, 0, u(16))
		Make.corner(rail, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Color = CLOCK_COLORS
		g.Parent = rail
		local kb = knob(hit)
		local time = words(row, "Time", Sky.formatClock(), u(30))
		time.AnchorPoint = Vector2.new(1, 0)
		time.Position = UDim2.fromScale(1, 0)
		time.Size = UDim2.fromOffset(tw, h)
		time.TextXAlignment = Enum.TextXAlignment.Center
		drag(hit, false, function(f: number)
			-- To the nearest five minutes.
			setHour(math.floor((CLOCK.from + f * (CLOCK.to - CLOCK.from)) * 12 + 0.5) / 12)
		end)
		table.insert(painters, function()
			local c = Sky.clockTime()
			local f = math.clamp((c - CLOCK.from) / (CLOCK.to - CLOCK.from), 0, 1)
			kb.Position = UDim2.fromScale(f, 0.5)
			time.Text = Sky.formatClock()
		end)
		return row
	end

	local function setVolume(a: Audio, f: number)
		local v = math.floor(f * 20 + 0.5) / 20
		if math.abs(v - num(a.attr)) > 1e-3 then
			player:SetAttribute(a.attr, v)
		end
	end

	-- A volume as a fader (the concept's .vf): its icon over it, its name
	-- under it.
	local function fader(parent: Instance, a: Audio, w: number, h: number): Frame
		local col = Make.frame(parent, "Fader_" .. a.attr)
		col.Size = UDim2.fromOffset(w, h)
		local iconS, gap, nameH = u(26), u(14), u(17)
		local i = icon(col, a.icon, iconS)
		i.AnchorPoint = Vector2.new(0.5, 0)
		i.Position = UDim2.fromScale(0.5, 0)
		local name = words(col, "Name", Loc.t(a.key), u(14), MONT)
		name.AnchorPoint = Vector2.new(0, 1)
		name.Position = UDim2.fromScale(0, 1)
		name.Size = UDim2.new(1, 0, 0, nameH)
		name.TextXAlignment = Enum.TextXAlignment.Center
		local hit = hitBox(col, "Track")
		hit.AnchorPoint = Vector2.new(0.5, 0)
		hit.Position = UDim2.new(0.5, 0, 0, iconS + gap)
		hit.Size = UDim2.fromOffset(u(44), h - iconS - nameH - 2 * gap)
		local _, fill, g = track(hit, u(14), true)
		local kb = knob(hit)
		drag(hit, true, function(f: number)
			setVolume(a, f)
		end)
		table.insert(painters, function()
			local v = num(a.attr)
			local tone = Fade.now()
			g.Color = ColorSequence.new(tone.top, tone.foot)
			fill.Size = UDim2.fromScale(1, v)
			kb.Position = UDim2.fromScale(0.5, 1 - v)
		end)
		return col
	end

	-- A volume as a row (the concept's .sd, 62 high): icon, name, slider,
	-- its number.
	local function sliderRow(parent: Instance, a: Audio, w: number): Frame
		local h = u(62)
		local row = Make.frame(parent, "Slider_" .. a.attr)
		row.Size = UDim2.fromOffset(w, h)
		local iconS, gap, nameW, numW = u(30), u(16), u(170), u(56)
		local i = icon(row, a.icon, iconS)
		i.AnchorPoint = Vector2.new(0, 0.5)
		i.Position = UDim2.fromScale(0, 0.5)
		local name = words(row, "Name", Loc.t(a.key), u(18), MONT)
		name.Position = UDim2.fromOffset(iconS + gap, 0)
		name.Size = UDim2.fromOffset(nameW, h)
		local value = words(row, "Value", "", u(22), COND_UP)
		value.AnchorPoint = Vector2.new(1, 0)
		value.Position = UDim2.fromScale(1, 0)
		value.Size = UDim2.fromOffset(numW, h)
		value.TextXAlignment = Enum.TextXAlignment.Right
		local x = iconS + gap + nameW + gap
		local hit = hitBox(row, "Track")
		hit.Position = UDim2.fromOffset(x, 0)
		hit.Size = UDim2.fromOffset(w - x - gap - numW, h)
		local _, fill, g = track(hit, u(14), false)
		local kb = knob(hit)
		drag(hit, false, function(f: number)
			setVolume(a, f)
		end)
		table.insert(painters, function()
			local v = num(a.attr)
			local tone = Fade.now()
			g.Color = ColorSequence.new(tone.top, tone.foot)
			fill.Size = UDim2.fromScale(v, 1)
			kb.Position = UDim2.fromScale(v, 0.5)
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
		local r, t = wordButton(parent, "Mute", Loc.t(if muted() then "settings.unmute" else "settings.mute"), w, h, u(18))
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
	-- the word (`over`) or before it. `flagW` and the gap are the concept's.
	local function langButton(parent: Instance, id: string, w: number, h: number, over: boolean, flagW: number): Raised
		local r = raised(parent, "Lang_" .. id, w, h, u(16))
		local group = Make.frame(r.face, "Group")
		group.AnchorPoint = Vector2.new(0.5, 0.5)
		group.Position = UDim2.fromScale(0.5, 0.5)
		local list = Make.list(group, over, if over then u(18) else u(16))
		list.HorizontalAlignment = Enum.HorizontalAlignment.Center
		list.VerticalAlignment = Enum.VerticalAlignment.Center
		local f = flag(group, if id == "ar" then FLAG.ar else FLAG.en, u(flagW), u(5))
		f.LayoutOrder = 1
		-- The concept's 22 (English) and 26 (Arabic, a fifth up in words).
		local t = words(group, "Word", if id == "ar" then "العربية" else "ENGLISH", u(22), MONT)
		t.LayoutOrder = 2
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, u(30))
		if over then
			group.Size = UDim2.fromOffset(w, h)
		else
			group.AutomaticSize = Enum.AutomaticSize.X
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

	-- The concept's ✕: a dark block at the sheet's top right.
	local function closeButton(parent: Instance, w: number, h: number, right: number, top: number, onClose: () -> ())
		local r = raised(parent, "Close", u(w), u(h), u(11))
		r.root.AnchorPoint = Vector2.new(1, 0)
		r.root.Position = UDim2.new(1, -u(right), 0, u(top))
		r.root.ZIndex = 2
		bars(r.face, "close", u(17), math.max(2, u(3)))
		r.root.Activated:Connect(function()
			Sound.play("select")
			onClose()
		end)
	end

	-- A choice of a few (the concept's .li with its .seg): its name at the
	-- left, a block for each at the right, the picked one light, a hairline
	-- under it unless it is the last.
	type Option = { id: string, label: string }
	local function choiceRow(
		parent: Instance,
		key: string,
		cell: number?,
		options: { Option },
		current: () -> string,
		pick: (id: string) -> (),
		w: number,
		h: number,
		line: boolean
	): Frame
		local row = Make.frame(parent, "Choice_" .. key)
		row.Size = UDim2.fromOffset(w, h)
		local pad = u(6)
		local nameX = pad
		if cell then
			local i = icon(row, cell, u(26))
			i.AnchorPoint = Vector2.new(0, 0.5)
			i.Position = UDim2.new(0, pad, 0.5, 0)
			nameX = pad + u(26) + u(12)
		end
		local name = words(row, "Name", Loc.t(key), u(18), MONT)
		name.Position = UDim2.fromOffset(nameX, 0)
		name.AutomaticSize = Enum.AutomaticSize.X
		name.Size = UDim2.fromOffset(0, h)
		-- The blocks from the right, as the concept sizes them (46 high, 18 a
		-- side, 10 apart), drawn in a little less where they would not fit.
		local bh, gap = u(46), u(10)
		local size, side = u(16), u(18)
		local room = w - pad - nameX - wide(Loc.t(key), u(18)) - u(16)
		local function total(): number
			local sum = gap * (#options - 1)
			for _, o in options do
				sum += wide(o.label, size) + 2 * side
			end
			return sum
		end
		while total() > room and side > u(8) do
			side -= 1
		end
		while total() > room and size > u(11) do
			size -= 1
		end
		local x = w - pad
		for i = #options, 1, -1 do
			local o = options[i]
			local bw = wide(o.label, size) + 2 * side
			x -= bw
			local r, t = wordButton(row, "Option_" .. o.id, o.label, bw, bh, size)
			r.root.AnchorPoint = Vector2.new(0, 0.5)
			r.root.Position = UDim2.new(0, x, 0.5, -math.floor(lift / 2))
			x -= gap
			r.root.Activated:Connect(function()
				Sound.play("select")
				pick(o.id)
			end)
			table.insert(painters, function()
				picked(r, t, current() == o.id)
			end)
		end
		if line then
			local l = Make.frame(row, "Line", Color3.new(1, 1, 1), DIVIDER)
			l.AnchorPoint = Vector2.new(0, 1)
			l.Position = UDim2.fromScale(0, 1)
			l.Size = UDim2.new(1, 0, 0, 1)
		end
		return row
	end

	-- A switch (the concept's .tg, 66 by 36): its name, and the store's
	-- orange when on.
	local function toggleRow(parent: Instance, key: string, get: () -> boolean, set: (on: boolean) -> (), w: number, h: number, line: boolean): TextButton
		local row = hitBox(parent, "Toggle_" .. key)
		row.Size = UDim2.fromOffset(w, h)
		local pad = u(6)
		local name = words(row, "Name", Loc.t(key), u(18), MONT)
		name.Position = UDim2.fromOffset(pad, 0)
		name.Size = UDim2.new(1, -(pad + u(66) + u(16)), 1, 0)
		local sw = Make.frame(row, "Switch", Color3.new(1, 1, 1), 0)
		sw.AnchorPoint = Vector2.new(1, 0.5)
		sw.Position = UDim2.new(1, -pad, 0.5, 0)
		sw.Size = UDim2.fromOffset(u(66), u(36))
		Make.corner(sw, Theme.radius.pill)
		local g = Instance.new("UIGradient")
		g.Parent = sw
		local dotS, inset = u(28), u(4)
		local dot = Make.frame(sw, "Dot", Color3.new(1, 1, 1), 0)
		dot.AnchorPoint = Vector2.new(0, 0.5)
		dot.Size = UDim2.fromOffset(dotS, dotS)
		Make.corner(dot, Theme.radius.pill)
		if line then
			local l = Make.frame(row, "Line", Color3.new(1, 1, 1), DIVIDER)
			l.AnchorPoint = Vector2.new(0, 1)
			l.Position = UDim2.fromScale(0, 1)
			l.Size = UDim2.new(1, 0, 0, 1)
		end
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
				dot.Position = UDim2.new(1, -(dotS + inset), 0.5, 0)
			else
				g.Color = ColorSequence.new(block.lip)
				dot.BackgroundColor3 = DOT_OFF
				dot.Position = UDim2.new(0, inset, 0.5, 0)
			end
		end)
		return row
	end

	-- The driving options: the HUD's speedometer, the wheel, the camera, the
	-- PC's layout on a PC, then four switches two by two, rows of the
	-- concept's 76 (less where they would not fit in `h`), from the top or
	-- (`centre`) in the middle. `icons`: the gauge and the wheel before the
	-- first two names and the longer names (concept 5).
	local function drivePage(parent: Instance, w: number, h: number, colGap: number, icons: boolean, centre: boolean)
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
		local rows: { { key: string, cell: number?, options: { Option }, current: () -> string, pick: (id: string) -> () } } = {
			{
				key = if icons then "settings.speedoLong" else "settings.speedo",
				cell = if icons then ICON.gauge else nil,
				options = opts(SunsetSpeedos.list, function(v)
					return v.id, v.name
				end),
				current = function()
					return SunsetSpeedos.current().id
				end,
				pick = SunsetSpeedos.set,
			},
			{
				key = if icons then "settings.wheelLong" else "settings.wheel",
				cell = if icons then ICON.wheel else nil,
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
		local rh = math.min(u(76), math.floor(h / count))
		local top = if centre then math.floor((h - rh * count) / 2) else 0
		for i, r in rows do
			local row = choiceRow(list, r.key, r.cell, r.options, r.current, r.pick, w, rh, true)
			row.Position = UDim2.fromOffset(0, top + (i - 1) * rh)
		end
		local half = math.floor((w - colGap) / 2)
		local switches: { { key: string, get: () -> boolean, set: (on: boolean) -> () } } = {
			{
				key = if icons then "settings.smokeLong" else "settings.smoke",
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
			local c, r = (i - 1) % 2, (i - 1) // 2
			local t = toggleRow(list, sw.key, sw.get, sw.set, half, rh, r == 0)
			t.Position = UDim2.fromOffset(c * (half + colGap), top + (#rows + r) * rh)
		end
	end

	------------------------------------------------------------------
	-- The top: BACK, the screen's name, LOOK, the cash (the concept's row:
	-- BACK 136 by 46 at the body's left edge, the name 30 after it).
	------------------------------------------------------------------
	local top = Make.frame(root, "Top")
	top.Size = UDim2.fromOffset(room.X, 0)
	local head = Make.frame(top, "Head")
	local back = Chrome.title(head, {
		key = "settings.title",
		height = u(46),
		width = u(136),
		raised = true,
		arabic = false,
		rtl = false,
		onBack = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	back.AnchorPoint = Vector2.new(0, 0.5)
	back.Position = UDim2.fromOffset(x0, middle)
	-- The concept's BACK is in the buttons' face, upright.
	local row = back:FindFirstChild("Row")
	local backWord = row and row:FindFirstChild("Title")
	if backWord and backWord:IsA("TextLabel") then
		backWord.FontFace = MONT
		backWord.TextSize = math.floor(u(18) * LINE.mont + 0.5)
	end
	local en, ar = Loc.both("settings.title")
	local name = Make.frame(head, "Name")
	name.AnchorPoint = Vector2.new(0, 0.5)
	name.Position = UDim2.fromOffset(x0 + u(166), middle)
	name.Size = UDim2.fromOffset(u(400), u(46))
	local nameList = Make.list(name, false, u(14))
	nameList.VerticalAlignment = Enum.VerticalAlignment.Center
	for i, word in { en, ar } do
		local t = words(name, if i == 1 then "English" else "Arabic", word, if i == 1 then u(34) else u(20))
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, u(40))
		t.TextStrokeColor3 = SHADOW
		t.TextStrokeTransparency = 0.5
		t.LayoutOrder = i
	end

	-- LOOK: the owner's switch between the two layouts while choosing, in the
	-- row's empty middle (not in the concept: it goes with the pick).
	local lookAt = 1
	for i, id in SettingsDeck.LOOKS do
		if id == look then
			lookAt = i
		end
	end
	local lookText = `{LOOK_NAMES[look] or look}  {lookAt}/{#SettingsDeck.LOOKS}`
	local lookBtn = wordButton(head, "Look", lookText, wide(lookText, u(14)) + u(36), u(36), u(14))
	lookBtn.root.AnchorPoint = Vector2.new(0.5, 0.5)
	lookBtn.root.Position = UDim2.fromOffset(x0 + u(640), middle - math.floor(lift / 2))
	lookBtn.root.Activated:Connect(function()
		Sound.play("select")
		player:SetAttribute(LOOK_ATTRIBUTE, SettingsDeck.LOOKS[lookAt % #SettingsDeck.LOOKS + 1])
	end)

	local cash = Chrome.cash(top, touch, false, room.X, middle)

	------------------------------------------------------------------
	-- The body, the concept's 1046 by 430.
	------------------------------------------------------------------
	local body = Make.frame(root, "Body")
	body.Position = UDim2.fromOffset(x0, y0)
	body.Size = UDim2.fromOffset(bodyW, bodyH)

	-- A sheet over part of the body (solid), hidden until opened.
	local function sheet(name: string, x: number, w: number): Frame
		local p = panel(body, name, u(x), 0, u(w), bodyH)
		p.BackgroundTransparency = PANEL.sheet
		p.ZIndex = 5
		p.Visible = false
		return p
	end
	local function open(p: Frame)
		Sound.play("select")
		p.Visible = true
		Motion.arrive(p, Vector2.new(0, Theme.slide))
	end
	-- A box inside a parent at the concept's x, y, w, h.
	local function box(parent: Instance, name: string, x: number, y: number, w: number, h: number): Frame
		local f = Make.frame(parent, name)
		f.Position = UDim2.fromOffset(u(x), u(y))
		f.Size = UDim2.fromOffset(u(w), u(h))
		return f
	end

	if look == "cards" then
		-- Concept 5: four cards (250 by 416, 15 apart, 4 down), each opening
		-- its sheet over the whole body.
		local sheets: { [string]: Frame } = {}
		local cardW, cardH, footH = u(250), u(416), u(86)
		local contentH = cardH - footH

		local function card(i: number, id: string, key: string): Frame
			local r = raised(body, "Card_" .. id, cardW, cardH, u(18))
			r.root.Position = UDim2.fromOffset(u((i - 1) * 265), u(4))
			local word = words(r.face, "Word", Loc.t(key), u(28))
			word.Position = UDim2.new(0, 0, 1, -footH)
			word.Size = UDim2.new(1, 0, 0, footH)
			word.TextXAlignment = Enum.TextXAlignment.Center
			local content = Make.frame(r.face, "Content")
			content.Size = UDim2.fromOffset(cardW, contentH)
			r.root.Activated:Connect(function()
				local p = sheets[id]
				if p then
					open(p)
				end
			end)
			return content
		end

		-- TIME: the sky picked, edge to edge under the card's round top, its
		-- clock at the bottom left.
		do
			local c = card(1, "time", "settings.timeShort")
			-- The picture cut to the card's shape from its middle (the
			-- concept's `cover`), as two pieces: the top rounded, the rest
			-- square where it meets the card's foot.
			local radius = u(18)
			-- (The art's top rows are dark: it starts below them.)
			local skyTop = 4
			local rh = SKY_RECT.Y - skyTop
			local rw = rh * cardW / contentH
			local rx = (SKY_RECT.X - rw) / 2
			local function piece(name: string, y: number, h: number, round: boolean): ImageLabel
				local p = Make.image(c, name, Make.art.skySunset)
				p.ScaleType = Enum.ScaleType.Stretch
				p.ImageRectOffset = Vector2.new(rx, skyTop + rh * y / contentH)
				p.ImageRectSize = Vector2.new(rw, rh * h / contentH)
				p.Position = UDim2.fromOffset(0, y)
				p.Size = UDim2.fromOffset(cardW, h)
				if round then
					Make.corner(p, radius)
				end
				return p
			end
			local topPic = piece("SkyTop", 0, contentH, true)
			local footPic = piece("SkyFoot", radius, contentH - radius, false)
			local clock = words(c, "Clock", "", u(30))
			clock.ZIndex = 2
			clock.Position = UDim2.new(0, u(14), 1, -(u(10) + u(36)))
			clock.Size = UDim2.new(1, -u(28), 0, u(36))
			clock.TextStrokeColor3 = SHADOW
			clock.TextStrokeTransparency = 0.45
			table.insert(painters, function()
				local art = if Sky.current() == "night" then Make.art.skyNight else Make.art.skySunset
				topPic.Image = art
				footPic.Image = art
				clock.Text = Sky.formatClock()
			end)
		end
		-- SOUND: its icon (70), the three volumes as tracks (14 high, 20
		-- apart, 30 in from each side), in the middle.
		do
			local c = card(2, "sound", "settings.sound")
			local y = math.floor((contentH - u(182)) / 2)
			local i = icon(c, ICON.sound, u(70))
			i.AnchorPoint = Vector2.new(0.5, 0)
			i.Position = UDim2.new(0.5, 0, 0, y)
			for n, a in AUDIO do
				local holder = Make.frame(c, "Bar_" .. a.attr)
				holder.Position = UDim2.fromOffset(u(30), y + u(70 + 10 + 20) + (n - 1) * u(34))
				holder.Size = UDim2.fromOffset(cardW - 2 * u(30), u(14))
				local _, fill, g = track(holder, u(14), false)
				table.insert(painters, function()
					local tone = Fade.now()
					g.Color = ColorSequence.new(tone.top, tone.foot)
					fill.Size = UDim2.fromScale(num(a.attr), 1)
				end)
			end
		end
		-- LANGUAGE: the flag (120) and the word of the one in use, 22 apart.
		do
			local c = card(3, "lang", "settings.language")
			local y = math.floor((contentH - u(80 + 22 + 27)) / 2)
			local f = flag(c, FLAG.en, u(120), u(5))
			f.AnchorPoint = Vector2.new(0.5, 0)
			f.Position = UDim2.new(0.5, 0, 0, y)
			local w = words(c, "Word", if Loc.locale() == "ar" then "العربية" else "ENGLISH", u(22), MONT)
			w.Position = UDim2.fromOffset(0, y + u(80 + 22))
			w.Size = UDim2.new(1, 0, 0, u(27))
			w.TextXAlignment = Enum.TextXAlignment.Center
			table.insert(painters, function()
				local arabic = Loc.locale() == "ar"
				f.ImageRectOffset = Vector2.new((if arabic then FLAG.ar else FLAG.en) * ART.flagW, 0)
				w.Text = if arabic then "العربية" else "ENGLISH"
			end)
		end
		-- DRIVING: the wheel (96), the speedometer and the wheel's turn picked.
		do
			local c = card(4, "drive", "settings.driving")
			local y = math.floor((contentH - u(96 + 18 + 22)) / 2)
			local i = icon(c, ICON.wheel, u(96))
			i.AnchorPoint = Vector2.new(0.5, 0)
			i.Position = UDim2.new(0.5, 0, 0, y)
			local w = words(c, "Picked", "", u(18), MONT)
			w.Position = UDim2.fromOffset(0, y + u(96 + 18))
			w.Size = UDim2.new(1, 0, 0, u(22))
			w.TextXAlignment = Enum.TextXAlignment.Center
			table.insert(painters, function()
				w.Text = `{SunsetSpeedos.current().name} · {SteeringWheels.current().name}`
			end)
		end

		-- The sheets, each over the whole body with its ✕ (50 by 46, 18 in
		-- from the right, 16 down).
		local function full(id: string): Frame
			local p = sheet("Sheet_" .. id, 0, STAGE.w)
			closeButton(p, 50, 46, 18, 16, function()
				p.Visible = false
			end)
			sheets[id] = p
			return p
		end
		-- TIME: the two pictures side by side (489 by 266), the clock under.
		do
			local p = full("time")
			heading(p, ICON.sun, "settings.time", 26, 22)
			local skyW, skyH = u(489), u(266)
			at(skyCard(p, "sunset", skyW, skyH), 26, 66)
			at(skyCard(p, "night", skyW, skyH), 26 + 489 + 16, 66)
			at(timeRow(p, u(994)), 26, 352)
		end
		-- SOUND: three rows (62 high, 10 apart), MUTE ALL under them at the
		-- right, in the middle.
		do
			local p = full("sound")
			heading(p, ICON.sound, "settings.sound", 60, 56)
			for n, a in AUDIO do
				at(sliderRow(p, a, u(926)), 60, 98 + (n - 1) * 72)
			end
			local muteW = math.max(wide(Loc.t("settings.mute"), u(18)), wide(Loc.t("settings.unmute"), u(18))) + 2 * u(24)
			local m = muteButton(p, muteW, u(50))
			m.root.AnchorPoint = Vector2.new(1, 0)
			m.root.Position = UDim2.fromOffset(u(60 + 926), u(324))
		end
		-- LANGUAGE: the two side by side (392 by 338), the flag (150) over
		-- the word.
		do
			local p = full("lang")
			heading(p, ICON.language, "settings.language", 120, 22)
			at(langButton(p, "en", u(392), u(338), true, 150).root, 120, 62)
			at(langButton(p, "ar", u(392), u(338), true, 150).root, 120 + 392 + 22, 62)
		end
		-- DRIVING: the options in the middle of the sheet, 36 in a side.
		do
			local p = full("drive")
			heading(p, ICON.wheel, "settings.driving", 36, 26)
			drivePage(box(p, "Page", 36, 58, 974, 354), u(974), u(354), u(34), true, true)
		end
	else
		-- Concept 3: three panels (430, 290 and 298 wide, 14 apart), the
		-- driving options a sheet over the right two.
		-- TIME OF DAY: the two pictures stacked (390 by 129, 12 apart), the
		-- clock (56 high) at the foot.
		do
			local p = panel(body, "Time", 0, 0, u(430), bodyH)
			heading(p, ICON.sun, "settings.time", 20, 20)
			local skyH = u(129)
			at(skyCard(p, "sunset", u(390), skyH), 20, 64)
			at(skyCard(p, "night", u(390), skyH), 20, 64 + 129 + 12)
			at(timeRow(p, u(390)), 20, 354)
		end
		-- SOUND: three faders (286 high, 6 apart), MUTE ALL (48) at the foot.
		do
			local p = panel(body, "Sound", u(444), 0, u(290), bodyH)
			heading(p, ICON.sound, "settings.sound", 20, 20)
			local fw = (250 - 12) / 3
			for n, a in AUDIO do
				at(fader(p, a, u(fw), u(286)), 20 + (n - 1) * (fw + 6), 60)
			end
			at(muteButton(p, u(250), u(48)).root, 20, 362)
		end
		-- LANGUAGE: the two stacked (131 high, 14 apart), the flag (66)
		-- before the word; DRIVING (56) at the foot.
		do
			local p = panel(body, "Language", u(748), 0, u(298), bodyH)
			heading(p, ICON.language, "settings.language", 20, 20)
			at(langButton(p, "en", u(258), u(131), false, 66).root, 20, 60)
			at(langButton(p, "ar", u(258), u(131), false, 66).root, 20, 60 + 131 + 14)
			local d = raised(p, "Driving", u(258), u(56), u(11))
			at(d.root, 20, 354)
			local group = Make.frame(d.face, "Group")
			group.AnchorPoint = Vector2.new(0.5, 0.5)
			group.Position = UDim2.fromScale(0.5, 0.5)
			group.AutomaticSize = Enum.AutomaticSize.X
			group.Size = UDim2.fromOffset(0, u(56))
			Make.list(group, false, u(10)).VerticalAlignment = Enum.VerticalAlignment.Center
			icon(group, ICON.wheel, u(28)).LayoutOrder = 1
			local dw = words(group, "Word", Loc.t("settings.driving"), u(18), MONT)
			dw.AutomaticSize = Enum.AutomaticSize.X
			dw.Size = UDim2.fromOffset(0, u(56))
			dw.LayoutOrder = 2
			local more = Make.frame(group, "MoreBox")
			more.Size = UDim2.fromOffset(u(22), u(22))
			more.LayoutOrder = 3
			bars(more, "more", u(22), math.max(2, u(2.4)))
			-- The sheet over sound and language: its heading, the options from
			-- the top (rows of 76), ✕ (48 by 44) at its top right.
			local sp = sheet("Sheet_drive", 444, 602)
			closeButton(sp, 48, 44, 16, 14, function()
				sp.Visible = false
			end)
			heading(sp, ICON.wheel, "settings.driving", 24, 26)
			drivePage(box(sp, "Page", 24, 56, 554, 356), u(554), u(356), u(24), false, false)
			d.root.Activated:Connect(function()
				open(sp)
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
		barFoot = y0,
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
