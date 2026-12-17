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
local RunService = game:GetService("RunService")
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
local DriveDemo = require(Client:WaitForChild("DriveDemo"))
local KitCar = require(Client:WaitForChild("KitCar"))
local DriftStyle = require(Client:WaitForChild("DriftStyle"))
local DriveChoices = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("DriveChoices"))
local KitTune = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("KitTune"))
local Sky = require(Client:WaitForChild("Sky"))
local CameraViews = require(Client:WaitForChild("CameraViews"))
local SunsetSpeedos = require(Client:WaitForChild("HudLab"):WaitForChild("SunsetSpeedos"))
local PcDials = require(Client:WaitForChild("HudLab"):WaitForChild("PcDials"))
local CockpitArms = require(Client:WaitForChild("CockpitArms"))
local ClearUi = require(Client:WaitForChild("ClearUi"))
local HudLab = require(Client:WaitForChild("HudLab"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local Store = require(script.Parent:WaitForChild("Store"))

local SettingsDeck = {}
-- Told when the time slider is taken (true) and let go (false).
SettingsDeck.peeked = nil :: ((on: boolean) -> ())?

-- The body's size and its panels' (the owner, 2026-12-09, set on a VARY
-- row in the game, removed once they were happy: "remove the vary menu for
-- settings"). First "scale it down a bit from origional size"; then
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

-- The DRIVING sheet (the owner, 2026-12-15: "driver menu in settings - span
-- whole settings tab, replace the time of day panel on that one to show the
-- animated drive kind of thing from the drift menu layouts. to the right of
-- it redo the whole panel to seem cleaner and include the tune options if
-- user selects hajwala mode"). It was a sheet over SOUND and LANGUAGE alone,
-- TIME OF DAY left showing beside it. Now it stands in the whole body's
-- place, in two panels. Then (2026-12-15, of the first build, which had the
-- drives' blocks over the options and took a drive on a tap): "not bad but
-- it needs to be overall sectioned better and some sort of confirm/drive
-- button. also put a short description for each over the animation with
-- opacity dimming effect kind of like in layout 2". So: the left panel is
-- the drive (its three tabs, the picture of the one looked at, darkened
-- toward its foot under the tier, the name, a line about it and DRIVE, which
-- takes it), the right panel what the drive in use can be set to (DISPLAY,
-- and TUNE beside it in the kit car), each panel's parts parted by a line.
-- Then (2026-12-15): "make it basically match more of layout 2 hud shift
-- menu where its the whole pannel and where there is text etc its darked
-- out": the picture was a box inside the left panel under the heading and
-- the tabs; now it is the whole left panel, edge to edge, dark from its head
-- under the heading and the tabs and from its foot under the words.
-- Sizes are shares of a control's height or the heading's.
--   left: the drive's panel, of the body's width (TIME OF DAY's 0.37 of it
--     left three tabs 60 wide, their names 10 high).
--   tabName: a drive's name on its tab, of a control's height at most.
--   along: how far up the picture the car keeps (DriveDemo), between the
--     dark head and the dark foot (0.78 while the picture was a box under
--     the tabs).
--   headShade: the dark at the picture's head, in times the height of what
--     stands on it (`headRoom`); `headTop` how see-through it is at the top
--     and `headMid` at the foot of what stands there, clear at its end.
--   name, arabic, tier, about: the words on the picture's foot, in headings
--     high; `aboutLines` the room the line about a drive has
--     (3 at first left a gap under the name: each is two lines on a phone). `shade`: how
--     far up the picture its dark foot reaches (0 to 1), `shadeKnee` where
--     along that it has reached `shadeMid` see-through, `shadeFoot` at the
--     foot.
--   seg: DISPLAY and TUNE, each this share of the panel's width; `reset`
--     and `apply` likewise.
--   line: a tune row's name and number, in controls high (0.5 at first:
--     the number read small beside its bar, captured 2026-12-15), the name
--     `lineName` and the number `lineValue` of a control's height; `rail`
--     the bar's thickness and `knob` the knob's size, in controls high;
--     `markWide` the tick where the car's own number is; `off` how faint a
--     button is that has nothing to do.
-- The sheet's words were made larger (the owner, 2026-12-15: "increasae the
-- text size in the settings driving menu"). Before: tabName 0.42, tier 0.62,
-- about 0.6, lineName 0.46, lineValue 0.58, and the options' words (`word`:
-- a row's name, a block's label, a switch's name, DISPLAY / TUNE / RESET /
-- APPLY, of a control's height) 0.42 or 0.4. A block's label that does not
-- fit its block at `wrapUnder` of a control's height goes on two lines.
-- A row of more than `perLine` blocks stands on two lines of blocks with
-- `twoLines` rows' room (CAMERA's eight: "HAJWALA LOW" was 4 px high on a
-- phone in one line).
-- The picture panel's words larger again (the owner, 2026-12-15, later:
-- "increase the font size for all a bit in the animation panel"): tabName
-- 0.5 to 0.56, tier 0.74 to 0.86, name 1.1 to 1.26, arabic 0.9 to 1.02,
-- about 0.7 to 0.8 (the longest still on two lines, captured), and DRIVE's word
-- (`go`, of a control's height) 0.5 to 0.56.
local DRIVE = {
	left = 0.4,
	go = 0.56,
	word = 0.5,
	perLine = 5,
	twoLines = 1.7,
	wrapUnder = 0.34,
	wrapWord = 0.36,
	tabName = 0.56,
	along = 0.6,
	headShade = 1.5,
	headTop = 0.12,
	headMid = 0.3,
	name = 1.26,
	arabic = 1.02,
	tier = 0.86,
	about = 0.8,
	aboutLines = 2,
	shade = 0.62,
	shadeKnee = 0.38,
	shadeMid = 0.3,
	shadeFoot = 0.04,
	seg = 0.25,
	reset = 0.2,
	apply = 0.22,
	line = 0.62,
	lineName = 0.54,
	lineValue = 0.64,
	rail = 0.36,
	knob = 0.84,
	markWide = 2,
	off = 0.6,
}

-- The room under the body BACK's row took (gap 8, height 36 or 42, margin 10
-- or 24) when the owner set the panels' widths; kept as their measure.
local FOOT_ROOM = { phone = 54, pc = 74 }

-- The least gap between BACK's right edge and the body's left on a phone,
-- reference pixels.
local BACK_CLEAR = 14
-- Where the DRIVING sheet's back arrow may stand, the first the default,
-- all at the body's left ("for the settings thing i mean left side"): beside
-- the body level with its top, at its middle, at its foot; on the body's own
-- edge; at the screen's left edge. And its size against BACK's height. The
-- owner is picking with the chips (2026-12-17); delete the others and the
-- chips once they have.
local BACK_AT = { "top", "middle", "bottom", "tab", "edge" }
local BACK_SIZE = { least = 0.7, most = 1.6, step = 0.1 }
-- A look at the world through Settings while the time slider is held (the
-- owner, 2026-12-09: "when using the slider to select time of day, dim the
-- settings menu or make it more glassy/transparant so i can see how it looks
-- in game"): all but the slider and the time fades `ghost` of the way out
-- in `into` s and back in `back` s on letting go, and the menu lifts its dim
-- and blur (`SettingsDeck.peeked`, set by the menu).
local PEEK = { ghost = 0.88, into = 0.18, back = 0.25 }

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
-- And a dark line along their top, which showed as a gap under the picked
-- card's light rim (the owner, 2026-12-15: "settings menu day time image
-- has a line gap on the top"): the cards start `SKY_TOP` rows down.
local SKY_TOP = 6
local SKY_RECT = Vector2.new(510, 228 - SKY_TOP)

-- The DRIVING button's colour: the store's gold fade (UI/Fade). The owner,
-- 2026-12-15: "for the driving button on the settings page -bring the color
-- shifter from the shop buttons to that but have it only apply to that
-- driving button", then, of the nine fades and the dark block it was on a
-- test chip, "for the driving button go with gold". The chip and its
-- attribute are gone.
local DRIVING_FADE = "gold"

-- How long the drive menu's ask for the DRIVING sheet stands, seconds.
local SHEET_ASK = 2

-- The clock the slider runs over, hours: from 6 AM to midnight. Past `night`
-- the Night sky is picked (half way between the presets, 17.68 and 19.25;
-- 18.3 while Night was 18.9).
local CLOCK = { from = 6, to = 24, night = 18.47, step = 0.5 }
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

-- A tune number on its steps (KitTune.sliders); steps of 0.01 do not land on
-- the same float twice, so two are the same within half a step.
local function snapTo(value: number, item: KitTune.Slider): number
	local stepped = item.min + math.round((value - item.min) / item.step) * item.step
	return math.clamp(stepped, item.min, item.max)
end

local function sameStep(a: number, b: number, item: KitTune.Slider): boolean
	return math.abs(a - b) < item.step / 2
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

	-- The look through (PEEK): what stays solid, and what fades with how
	-- see-through it was.
	local keep: { Instance } = {}
	type Ghost = { o: any, props: { [string]: number } }
	local ghosts: { Ghost } = {}
	local peekAt, peekTo = 0, 0
	local peekConn: RBXScriptConnection? = nil
	local function kept(o: Instance): boolean
		for _, k in keep do
			if o == k or o:IsDescendantOf(k) then
				return true
			end
		end
		return false
	end
	local function gather()
		table.clear(ghosts)
		for _, o in root:GetDescendants() do
			if kept(o) then
				continue
			end
			local props: { [string]: number } = {}
			if o:IsA("GuiObject") then
				props.BackgroundTransparency = o.BackgroundTransparency
			end
			if o:IsA("TextLabel") or o:IsA("TextButton") then
				props.TextTransparency = o.TextTransparency
				props.TextStrokeTransparency = o.TextStrokeTransparency
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
				props.ImageTransparency = o.ImageTransparency
			elseif o:IsA("UIStroke") then
				props.Transparency = o.Transparency
			end
			if next(props) then
				table.insert(ghosts, { o = o, props = props })
			end
		end
	end
	local function ghostTo(a: number)
		for _, g in ghosts do
			for prop, from in g.props do
				g.o[prop] = from + (1 - from) * a
			end
		end
	end
	local function peek(on: boolean)
		local to = if on then PEEK.ghost else 0
		if to == peekTo then
			return
		end
		peekTo = to
		if on and peekAt == 0 then
			gather()
		end
		local hook = SettingsDeck.peeked
		if hook then
			hook(on)
		end
		if peekConn then
			return
		end
		peekConn = RunService.RenderStepped:Connect(function(dt: number)
			local rate = PEEK.ghost / (if peekTo > 0 then PEEK.into else PEEK.back)
			peekAt = if Motion.calm() then peekTo else peekAt + math.clamp(peekTo - peekAt, -rate * dt, rate * dt)
			ghostTo(peekAt)
			if peekAt == 0 then
				local c = peekConn
				if c then
					c:Disconnect()
				end
				peekConn = nil
				table.clear(ghosts)
				paintAll()
			end
		end)
	end

	-- A drag along `hit`: `onFrac` gets 0 to 1 from its left (or its foot);
	-- `onHold` is told when it is taken and let go.
	-- One slider at a time, and only from a press that began on it. (The
	-- owner, 2026-12-15: "for the sliders there is some sort of double
	-- pickup if i slide on and my finger also touches the other". A
	-- GuiObject's InputBegan also fires for a touch that slides onto it,
	-- so a finger dragging one rail and brushing the next took that one
	-- too, and every rail followed every touch that moved.)
	local dragBy: InputObject? = nil
	local function drag(hit: GuiButton, vertical: boolean, onFrac: (f: number) -> (), onHold: ((boolean) -> ())?)
		local dragging = false
		local function at(p: Vector3)
			local pos, size = hit.AbsolutePosition, hit.AbsoluteSize
			local f = if vertical
				then 1 - (p.Y - pos.Y) / math.max(size.Y, 1)
				else (p.X - pos.X) / math.max(size.X, 1)
			onFrac(math.clamp(f, 0, 1))
		end
		hit.InputBegan:Connect(function(io: InputObject)
			if io.UserInputState ~= Enum.UserInputState.Begin or dragBy ~= nil then
				return
			end
			if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragBy = io
				if onHold then
					onHold(true)
				end
				at(io.Position)
			end
		end)
		table.insert(cleanup, UserInputService.InputChanged:Connect(function(io: InputObject)
			-- (A touch is one object from its press to its lift: only the
			-- finger that took the rail moves it.)
			if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or (io.UserInputType == Enum.UserInputType.Touch and io == dragBy)) then
				at(io.Position)
			end
		end))
		table.insert(cleanup, UserInputService.InputEnded:Connect(function(io: InputObject)
			if dragging and (io.UserInputType == Enum.UserInputType.MouseButton1 or (io.UserInputType == Enum.UserInputType.Touch and io == dragBy)) then
				dragging = false
				dragBy = nil
				if onHold then
					onHold(false)
				end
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
		b.ImageRectOffset = Vector2.new(0, SKY_TOP)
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
		end, peek)
		table.insert(keep, row)
		table.insert(keep, time)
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
		labelW: number,
		room: number
	): Frame
		local row = Make.frame(parent, "Choice_" .. key)
		local gap = if touch then 5 else 8
		local n = #options
		-- More than `DRIVE.perLine` go on two lines, in the `room` the row
		-- has (CAMERA's eight in one line were 24 px wide on a phone, their
		-- names too small to read at any size).
		local two = n > DRIVE.perLine
		local per = if two then math.ceil(n / 2) else n
		local rowH = h
		if two then
			h = math.min(h, math.floor((room - 2 * lift - gap) / 2))
		end
		row.Size = UDim2.fromOffset(w, if two then 2 * (h + lift) + gap else h + lift)
		local name = words(row, "Name", Loc.t(key), math.floor(rowH * DRIVE.word))
		name.Size = UDim2.new(0, labelW, 1, -lift)
		-- Every row's blocks in the same columns, as wide as five fit.
		local cols = if two then per else math.max(n, 5)
		local bw = math.min(math.floor((w - labelW - gap * (cols - 1)) / cols), if touch then 92 else 120)
		local x = labelW
		for i, o in options do
			local r = raised(row, "Option_" .. o.id, bw, h, Theme.radius.sm)
			r.root.Position = UDim2.fromOffset(x + ((i - 1) % per) * (bw + gap), ((i - 1) // per) * (h + lift + gap))
			local fit = math.floor(bw / (#o.label * 0.62 + 1))
			local size = math.min(math.floor(h * DRIVE.word), fit)
			local longest = 0
			for word in string.gmatch(o.label, "%S+") do
				longest = math.max(longest, #word)
			end
			-- Two lines where one would be too small to read.
			local two = fit < h * DRIVE.wrapUnder and longest < #o.label
			if two then
				size = math.min(math.floor(h * DRIVE.wrapWord), math.floor(bw / (longest * 0.62 + 1)))
			end
			local t = words(r.root, "Label", o.label, size)
			centred(t)
			if two then
				t.TextWrapped = true
				t.LineHeight = 0.9
			end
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
		local name = words(row, "Name", Loc.t(key), math.floor(h * DRIVE.word))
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

	-- The driving options: the HUD's speedometer, the camera, the PC's layout
	-- on a PC, and four switches two by two. (The steering wheel's turn,
	-- REAL / HALF / QUARTER, was a row here until the owner, 2026-12-15:
	-- "remove the \"wheel\" options under drive settings". The setting
	-- itself, client SteeringWheels, is untouched and stays as it was set.)
	-- Returns how far down the switches begin (a line goes there).
	local function drivePage(parent: Instance, w: number, h: number): number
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
		-- The SPEEDOMETER row: on a PC SWEEP or STRIP bottom right
		-- (HudLab/PcDials, attribute PcDial), on touch the half dials.
		local rows: { { key: string, options: { Option }, current: () -> string, pick: (id: string) -> () } } = {
			if touch
				then {
					key = "settings.speedo",
					options = opts(SunsetSpeedos.list, function(v)
						return v.id, v.name
					end),
					current = function()
						return SunsetSpeedos.current().id
					end,
					pick = SunsetSpeedos.set,
				}
				else {
					key = "settings.speedo",
					options = opts(PcDials.list, function(v)
						return v.id, v.name
					end),
					current = function()
						return PcDials.current().id
					end,
					pick = PcDials.set,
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
		-- A row on two lines has `DRIVE.twoLines` rows' room.
		local count = 2
		for _, r in rows do
			count += if #r.options > DRIVE.perLine then DRIVE.twoLines else 1
		end
		local slot = math.floor(h / count)
		local rowH = math.min(slot - lift - 4, if touch then 32 else 42)
		local labelW = math.floor(w * 0.2)
		local rowsEnd = 0
		for _, r in rows do
			local room = math.floor(slot * (if #r.options > DRIVE.perLine then DRIVE.twoLines else 1))
			local row = choiceRow(list, r.key, r.options, r.current, r.pick, w, rowH, labelW, room)
			row.Position = UDim2.fromOffset(0, rowsEnd + math.floor((room - row.Size.Y.Offset) / 2))
			rowsEnd += room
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
			t.Position = UDim2.fromOffset(c * (half + 24), rowsEnd + r * slot + math.floor((slot - rowH) / 2))
		end
		return rowsEnd
	end

	------------------------------------------------------------------
	-- The top: the screen's name and the cash; BACK beside the body.
	------------------------------------------------------------------
	local L = LAYOUT
	local rowH = Chrome.rowHeight(touch)
	local onRow = Chrome.rowMiddle(gui, s)
	local rowLeft = TopBar.rowLeft()
	local margin = if touch then 14 else 24
	local middle = margin + math.floor(rowH / 2)
	local bodyY = if touch then 6 else 14
	-- The store page's foot on a phone, where the body ends too.
	local storeFoot: number? = nil
	local backH: number? = nil
	local pcTop: number?, pcFoot: number? = nil, nil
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
		bodyY = if at.joined and touch then math.floor(Store.tabsTop(at) + 0.5) else math.floor(at.panelY) + 2
		if at.joined and touch then
			storeFoot, backH = Store.backLine(at)
		elseif at.joined then
			-- A PC: laid out as it was, then drawn as tall as the store,
			-- from its tabs' top to its page's foot (see `size` below).
			pcTop = math.floor(Store.tabsTop(at) + 0.5)
			pcFoot = Store.backLine(at)
		end
	else
		bodyY = margin + rowH + 8
	end
	local titleX = if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / s, margin) else margin

	local top = Make.frame(root, "Top")
	top.Size = UDim2.fromOffset(room.X, 0)
	-- The name in the top row, where BACK stood before it.
	-- Every page's name, the same on each (Chrome.pageTitle).
	local head = Chrome.pageTitle(top, "settings.title", "settings")
	head.Position = UDim2.fromOffset(titleX, middle)

	local cash = Chrome.cash(top, touch, false, room.X, middle)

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
	-- The size it is drawn at. A PC's is what makes it as tall as the store's
	-- page and tabs, and it stands where they do (the owner, 2026-12-17:
	-- "dont make them so big or take up the whole screen"; Store.PAGE.pc is
	-- the knob for both).
	local size = L.size
	if pcTop and pcFoot then
		size = math.min((pcFoot - pcTop) / bodyH, L.size)
		bodyY = pcTop
	end
	local body = Make.frame(root, "Body")
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.fromOffset(math.floor(room.X / 2), bodyY)
	body.Size = UDim2.fromOffset(bodyW, bodyH)
	Make.scale(body).Scale = size
	-- A tap on the body (a panel, or between two) is a tap on Settings, not
	-- one outside it that closes the menu (the owner, 2026-12-09: "make sure
	-- when i click the blue pannel aprt it doesnt count as me clicking behind
	-- and disappears").
	Make.solid(body)
	-- Shuts the DRIVING sheet if it is up, and says whether it was.
	local shutSheet: (() -> boolean)? = nil
	-- An ✕ beside the body's top right corner since 2026-12-15 (Chrome.close;
	-- BACK stood bottom left): out of Settings from anywhere in it.
	local back = Chrome.close(root, touch, room, Vector2.new(room.X / 2 + bodyW * size / 2, bodyY), function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end, backH)
	-- And BACK for the DRIVING sheet alone, back to Settings' three panels
	-- (the owner, 2026-12-15: "the back button from driving menu should take
	-- u back to general settings menu"). It was the word BACK beside the
	-- body's top left; since 2026-12-17 its arrow alone on the same light
	-- block, outside the body ("just a back icon lined up outside( bottom
	-- right, top right middle right, edge. vary and let me pick)", then
	-- "i mean left side"): the places are BACK_AT and the size BACK_SIZE,
	-- the LocalPlayer's `SettingsBackAt` and `SettingsBackSize`, set by
	-- three chips in the bottom left while the sheet is up.
	local sheetBackH = backH or (if touch then 42 else 46)
	local sheetBack = Chrome.backIcon(root, false, sheetBackH, function()
		local shut = shutSheet
		if shut then
			Sound.play("select")
			shut()
		end
	end)
	sheetBack.Visible = false
	local backChips: { GuiObject } = {}
	do
		local bodyLeft = room.X / 2 - bodyW * size / 2
		local bodyFoot = bodyY + bodyH * size
		local backScale = Make.scale(sheetBack)
		local placeChip: TextButton? = nil
		local function sizeNow(): number
			local set = Players.LocalPlayer:GetAttribute("SettingsBackSize")
			return if type(set) == "number" then math.clamp(set, BACK_SIZE.least, BACK_SIZE.most) else 1
		end
		local function place()
			local id = Players.LocalPlayer:GetAttribute("SettingsBackAt")
			local at: string = if typeof(id) == "string" and table.find(BACK_AT, id) then id else BACK_AT[1]
			local k = sizeNow()
			local h = sheetBackH * k
			backScale.Scale = k
			local beside = math.max(4, bodyLeft - 8 - h)
			local middle = bodyY + (bodyFoot - bodyY) / 2 - h / 2
			local x, y = beside, bodyY
			if at == "middle" then
				y = middle
			elseif at == "bottom" then
				y = bodyFoot - h - lift * k
			elseif at == "tab" then
				-- On the body's own edge, no gap, at its middle.
				x = math.max(4, bodyLeft - h)
				y = middle
			elseif at == "edge" then
				-- At the screen's left edge, at the body's middle.
				x = if touch then 12 else 24
				y = middle
			end
			sheetBack.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
			if placeChip then
				placeChip.Text = string.format("BACK: %s  %d%%", string.upper(at), math.floor(k * 100 + 0.5))
			end
		end
		-- The owner's buttons, in Studio and in the game for its owner.
		local me = Players.LocalPlayer
		if RunService:IsStudio() or (game.CreatorType == Enum.CreatorType.User and me.UserId == game.CreatorId) then
			local function chipOf(name: string, text: string, w: number, x: number, fn: () -> ()): TextButton
				local chip = Instance.new("TextButton")
				chip.Name = name
				chip.AutoButtonColor = false
				chip.BackgroundColor3 = Theme.color.block
				chip.TextColor3 = Theme.color.text
				chip.FontFace = Theme.type.label.font
				chip.TextSize = 14
				chip.Text = text
				chip.Size = UDim2.fromOffset(w, 34)
				chip.AnchorPoint = Vector2.new(0, 1)
				chip.Position = UDim2.fromOffset(x, room.Y - 12)
				chip.ZIndex = 6
				chip.Visible = false
				chip.Parent = root
				Make.corner(chip, 6)
				chip.Activated:Connect(fn)
				table.insert(backChips, chip)
				return chip
			end
			local function grow(by: number)
				local now = math.floor(sizeNow() / BACK_SIZE.step + 0.5) * BACK_SIZE.step
				me:SetAttribute("SettingsBackSize", math.clamp(now + by, BACK_SIZE.least, BACK_SIZE.most))
			end
			placeChip = chipOf("BackAtChip", "", 170, 12, function()
				local id = me:GetAttribute("SettingsBackAt")
				local k = (if typeof(id) == "string" then table.find(BACK_AT, id) else nil) or 1
				me:SetAttribute("SettingsBackAt", BACK_AT[k % #BACK_AT + 1])
			end)
			chipOf("BackSmaller", "SMALLER", 84, 188, function()
				grow(-BACK_SIZE.step)
			end)
			chipOf("BackBigger", "BIGGER", 84, 278, function()
				grow(BACK_SIZE.step)
			end)
		end
		local c1 = me:GetAttributeChangedSignal("SettingsBackAt"):Connect(place)
		local c2 = me:GetAttributeChangedSignal("SettingsBackSize"):Connect(place)
		root.Destroying:Connect(function()
			c1:Disconnect()
			c2:Disconnect()
		end)
		place()
	end

	------------------------------------------------------------------
	-- The DRIVING sheet (DRIVE above): it takes the three panels' place.
	------------------------------------------------------------------
	local base: { Frame } = {}
	local D = DRIVE
	-- The drives the place can give: the kit car's only where the kit is.
	local drives: { DriveChoices.Choice } = {}
	for _, c in DriveChoices.choices do
		if c.kit == nil or KitCar.has(c.kit) then
			table.insert(drives, c)
		end
	end
	local function currentDrive(): DriveChoices.Choice
		return DriveChoices.current(KitCar.currentId(), DriftStyle.clip())
	end
	-- The kit car is swapped in where your car stands: on foot there is none.
	local function inCar(): boolean
		local character = player.Character
		local hum = character and character:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.SeatPart ~= nil
	end
	-- Taken at once, as every other choice in Settings is.
	local function takeDrive(c: DriveChoices.Choice)
		if c.kit then
			if inCar() then
				KitCar.pick(c.kit, true)
			end
		else
			if KitCar.currentId() then
				KitCar.pick("", true)
			end
			-- (Not if the kit car would not go yet: it was asked for a
			-- moment ago.)
			if c.feel and KitCar.currentId() == nil then
				DriftStyle.setDrive(c.feel, c.clip)
			end
		end
		paintAll()
	end

	-- The drive looked at (a tap on its tab): its picture, its words and
	-- DRIVE, which takes it. The one in use until another is tapped.
	local looked: DriveChoices.Choice = currentDrive()

	-- The looked-at drive's picture: the road up the panel, the car driving
	-- its move high on it, and on its darkened foot the drive's tier, its
	-- name, a line about it and DRIVE. Returns what starts and stops it (it
	-- plays only while the sheet is up).
	local function drivePicture(parent: Instance, w: number, h: number, headS: number, ctrlH: number, side: number, radius: number, headRoom: number): (on: boolean) -> ()
		local hold = Make.frame(parent, "Picture")
		hold.Size = UDim2.fromOffset(w, h)
		hold.ClipsDescendants = true
		local shows: { [string]: { canvas: CanvasGroup, handle: DriveDemo.Handle } } = {}
		for _, c in drives do
			local canvas, handle = DriveDemo.new(hold, c.id, Vector2.new(w, h), c.move, { up = true, radius = radius, along = D.along })
			canvas.Visible = false
			shows[c.id] = { canvas = canvas, handle = handle }
		end
		-- The picture goes dark toward its foot, under the words (as the
		-- drive menu's second layout does it).
		local shade = Make.frame(hold, "Shade", Theme.color.ground, 0)
		shade.AnchorPoint = Vector2.new(0, 1)
		shade.Position = UDim2.fromScale(0, 1)
		shade.Size = UDim2.fromScale(1, D.shade)
		shade.ZIndex = 4
		Make.corner(shade, radius)
		local dark = Instance.new("UIGradient")
		dark.Rotation = 90
		dark.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(D.shadeKnee, D.shadeMid),
			NumberSequenceKeypoint.new(1, D.shadeFoot),
		})
		dark.Parent = shade
		-- And from its head down past what stands there (the heading and
		-- the drives' tabs), `headRoom` high.
		if headRoom > 0 then
			local over = Make.frame(hold, "ShadeHead", Theme.color.ground, 0)
			over.Size = UDim2.fromOffset(w, math.floor(headRoom * D.headShade))
			over.ZIndex = 4
			Make.corner(over, radius)
			local fall = Instance.new("UIGradient")
			fall.Rotation = 90
			fall.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, D.headTop),
				NumberSequenceKeypoint.new(1 / D.headShade, D.headMid),
				NumberSequenceKeypoint.new(1, 1),
			})
			fall.Parent = over
		end
		local wide = w - 2 * side
		-- From the foot up: DRIVE, the line about it, the name, the tier.
		local go = raised(hold, "Go", wide, ctrlH)
		go.root.Position = UDim2.fromOffset(side, h - side - ctrlH - lift)
		go.root.ZIndex = 6
		local goT = words(go.root, "Label", "", math.floor(ctrlH * D.go))
		centred(goT)
		local y = h - side - ctrlH - lift - (if touch then 8 else 12)
		local aboutS = math.floor(headS * D.about)
		local aboutH = math.ceil(aboutS * 1.25 * D.aboutLines)
		local about = Make.text(hold, "About", "", Theme.type.body, Theme.color.text)
		about.TextSize = aboutS
		about.TextWrapped = true
		about.TextTruncate = Enum.TextTruncate.None
		about.TextYAlignment = Enum.TextYAlignment.Bottom
		about.Position = UDim2.fromOffset(side, y - aboutH)
		about.Size = UDim2.fromOffset(wide, aboutH)
		about.ZIndex = 5
		y -= aboutH + 4
		local nameS = math.floor(headS * D.name)
		local names = Make.frame(hold, "Names")
		names.Position = UDim2.fromOffset(side, y - nameS)
		names.Size = UDim2.fromOffset(wide, nameS)
		names.ZIndex = 5
		Make.list(names, false, 8).VerticalAlignment = Enum.VerticalAlignment.Bottom
		local name = words(names, "Name", "", nameS)
		name.AutomaticSize = Enum.AutomaticSize.X
		name.Size = UDim2.fromOffset(0, nameS)
		name.LayoutOrder = 1
		local arabic = words(names, "Arabic", "", math.floor(headS * D.arabic))
		arabic.AutomaticSize = Enum.AutomaticSize.X
		arabic.Size = UDim2.fromOffset(0, nameS)
		arabic.LayoutOrder = 2
		y -= nameS + 3
		local tierS = math.floor(headS * D.tier)
		local tier = words(hold, "Tier", "", tierS, Theme.color.gold)
		tier.Position = UDim2.fromOffset(side, y - tierS)
		tier.Size = UDim2.fromOffset(wide, tierS)
		tier.ZIndex = 5
		go.root.Activated:Connect(function()
			if looked.id == currentDrive().id or (looked.kit ~= nil and not inCar()) then
				return
			end
			Sound.play("select")
			takeDrive(looked)
		end)
		local shown: string? = nil
		local playing = false
		table.insert(painters, function()
			local c = looked
			-- DRIVE in the store's button colour while it has a drive to
			-- take; the dark block, faint, once that drive is the one in
			-- use (and for the kit car's on foot: there is no car to swap).
			if c.id == currentDrive().id then
				go.paint(block)
				goT.Text = Loc.t("settings.driving")
				goT.TextColor3 = block.ink
				goT.TextTransparency = D.off
			elseif c.kit ~= nil and not inCar() then
				go.paint(block)
				goT.Text = Loc.t("settings.drive")
				goT.TextColor3 = block.ink
				goT.TextTransparency = D.off
			else
				local tone = Fade.now()
				go.paint(tone)
				goT.Text = Loc.t("settings.drive")
				goT.TextColor3 = tone.ink
				goT.TextTransparency = 0
			end
			if c.id == shown then
				return
			end
			local was = shown and shows[shown]
			local new = shows[c.id]
			shown = c.id
			name.Text = c.name
			arabic.Text = c.arabic
			tier.Text = c.tier
			about.Text = c.about
			if was then
				was.canvas.Visible = false
				was.handle.setPlay(false)
			end
			local eased = was ~= nil and playing and not Motion.calm()
			if new then
				new.canvas.Visible = true
				new.handle.setPlay(playing)
				new.canvas.GroupTransparency = if eased then 1 else 0
				if eased then
					Motion.play(new.canvas, Theme.motion.fade, { GroupTransparency = 0 })
				end
			end
			-- The words come up with their picture.
			for _, t in { name, arabic, tier, about } do
				t.TextTransparency = if eased then 1 else 0
				if eased then
					Motion.play(t, Theme.motion.fade, { TextTransparency = 0 })
				end
			end
		end)
		return function(on: boolean)
			playing = on
			local now = shown and shows[shown]
			if now then
				now.handle.setPlay(on)
			end
		end
	end

	-- − and + drawn as bars (the display face's − is a short hyphen).
	local function stepBlock(parent: Instance, name: string, plus: boolean, h: number, pressed: () -> ()): Raised
		local r = raised(parent, name, math.floor(h * 1.1), h)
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
			pressed()
		end)
		return r
	end

	-- The kit car's TUNE numbers (KitTune.sliders, through KitCar.tuning):
	-- where each stands here, what the car was last told, and the car's own.
	-- A `live` number goes to the car as it is let go; the others wait for
	-- APPLY, which builds the car again once for both.
	local ITEMS = KitTune.sliders.items
	local tuneNow: { [string]: number } = {}
	local tuneSent: { [string]: number } = {}
	local tuneOwn: { [string]: number } = {}
	local tuneChanged: ((key: string, value: number) -> ())? = nil
	-- They are the looked-at drive's (the owner, 2026-12-15: "show tune
	-- button only for hajwala mode and auto shift to it in hajwala mode";
	-- TUNE had followed the drive in use, so it stayed up with another
	-- drive's tab picked and did not come with HAJWALA's tab). Before that
	-- car is taken they are its own numbers, to be set ahead: DRIVE then
	-- takes the car and sends what was set.
	local tuneFor: string? = nil
	local tuneLive = false
	local tuneLoaded = false
	local tell: (item: KitTune.Slider) -> ()
	local function loadTune()
		local id = looked.kit
		local live = id ~= nil and KitCar.currentId() == id
		if tuneLoaded and id == tuneFor and live == tuneLive then
			return
		end
		-- Set ahead, and the car is now under us: its numbers go to it.
		local carried = tuneLoaded and id ~= nil and id == tuneFor and live and not tuneLive
		tuneLoaded, tuneFor, tuneLive = true, id, live
		local t = if live then KitCar.tuning() else nil
		local own = if id then KitCar.tuneDefaults(id) else nil
		tuneChanged = if t then t.changed else nil
		for _, item in ITEMS do
			local ownV = snapTo(if own then own[item.key] or item.min else item.min, item)
			local was = tuneNow[item.key]
			tuneOwn[item.key] = ownV
			tuneSent[item.key] = snapTo(if t then t.values[item.key] or ownV else ownV, item)
			tuneNow[item.key] = if carried and was ~= nil then was else tuneSent[item.key]
		end
		if carried then
			for _, item in ITEMS do
				tell(item)
			end
		end
	end
	tell = function(item: KitTune.Slider)
		local changed = tuneChanged
		if changed and not sameStep(tuneNow[item.key], tuneSent[item.key], item) then
			tuneSent[item.key] = tuneNow[item.key]
			changed(item.key, tuneNow[item.key])
		end
	end
	local function tuneWaiting(): boolean
		-- (Nothing to send to before the car is taken: DRIVE sends it.)
		if tuneChanged == nil then
			return false
		end
		for _, item in ITEMS do
			if not item.live and not sameStep(tuneNow[item.key], tuneSent[item.key], item) then
				return true
			end
		end
		return false
	end
	-- Set ahead of taking the car: something here is not the car's own, and
	-- there is a car to swap for it. APPLY then takes the car, which sends
	-- them. (The owner, 2026-12-15: "the apply butten doesnt seems to
	-- highlight properly": opened from another drive, the numbers moved and
	-- APPLY stayed dark, lighting only once the kit car was the one driven.)
	local function tuneAhead(): boolean
		if tuneChanged ~= nil or looked.kit == nil or not inCar() then
			return false
		end
		for _, item in ITEMS do
			if not sameStep(tuneNow[item.key], tuneSent[item.key], item) then
				return true
			end
		end
		return false
	end
	local function tuneMoved(): boolean
		for _, item in ITEMS do
			if not sameStep(tuneNow[item.key], tuneOwn[item.key], item) then
				return true
			end
		end
		return false
	end

	-- A tune number: its name and its number over − a rail +.
	local function tuneRow(parent: Instance, item: KitTune.Slider, w: number, h: number): Frame
		local lineH = math.floor(h * D.line)
		local row = Make.frame(parent, "Tune_" .. item.key)
		row.Size = UDim2.fromOffset(w, lineH + 2 + h + lift)
		local name = words(row, "Name", item.label, math.floor(h * D.lineName))
		name.Size = UDim2.fromOffset(math.floor(w * 0.65), lineH)
		local value = words(row, "Value", "", math.floor(h * D.lineValue), Theme.color.gold)
		value.AnchorPoint = Vector2.new(1, 0)
		value.Position = UDim2.fromScale(1, 0)
		value.Size = UDim2.fromOffset(math.floor(w * 0.35), lineH)
		value.TextXAlignment = Enum.TextXAlignment.Right
		local y = lineH + 2
		local function step(by: number)
			tuneNow[item.key] = snapTo(tuneNow[item.key] + by, item)
			if item.live then
				tell(item)
			end
			paintAll()
		end
		local minus = stepBlock(row, "Minus", false, h, function()
			step(-item.step)
		end)
		minus.root.Position = UDim2.fromOffset(0, y)
		local plus = stepBlock(row, "Plus", true, h, function()
			step(item.step)
		end)
		local bw = plus.root.Size.X.Offset
		plus.root.Position = UDim2.fromOffset(w - bw, y)
		-- The knob's half is kept clear at each end, as the clock's is.
		local knobS = math.floor(h * D.knob)
		local trackX = bw + (if touch then 6 else 10) + math.floor(knobS / 2)
		local hit = hitBox(row, "Track")
		hit.Position = UDim2.fromOffset(trackX, y)
		hit.Size = UDim2.fromOffset(w - 2 * trackX, h)
		local railH = math.max(10, math.floor(h * D.rail))
		local groove = Make.frame(hit, "Groove", block.lip, 0)
		groove.AnchorPoint = Vector2.new(0.5, 0.5)
		groove.Position = UDim2.fromScale(0.5, 0.5)
		groove.Size = UDim2.new(1, railH, 0, railH + 6)
		Make.corner(groove, Theme.radius.pill)
		local rail = Make.frame(hit, "Rail", block.top, 0)
		rail.AnchorPoint = Vector2.new(0, 0.5)
		rail.Position = UDim2.fromScale(0, 0.5)
		rail.Size = UDim2.new(1, 0, 0, railH)
		local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
		local warm = Instance.new("UIGradient")
		warm.Parent = fill
		-- The cap left of the rail's start, so the bar begins round.
		local cap = Make.frame(rail, "Cap", Color3.new(1, 1, 1), 0)
		cap.AnchorPoint = Vector2.new(0.5, 0.5)
		cap.Position = UDim2.fromScale(0, 0.5)
		cap.Size = UDim2.fromOffset(railH, railH)
		Make.corner(cap, Theme.radius.pill)
		local mark = Make.frame(rail, "Own", Theme.color.text, 0.35)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Size = UDim2.new(0, D.markWide, 1, 6)
		mark.ZIndex = 2
		local k = knob(hit, knobS)
		local function share(v: number): number
			return (v - item.min) / (item.max - item.min)
		end
		drag(hit, false, function(f: number)
			tuneNow[item.key] = snapTo(item.min + f * (item.max - item.min), item)
			paintAll()
		end, function(held: boolean)
			if not held then
				if item.live then
					tell(item)
				end
				paintAll()
			end
		end)
		table.insert(painters, function()
			local v = tuneNow[item.key]
			if v == nil then
				return
			end
			local f = share(v)
			local tone = Fade.now()
			warm.Color = ColorSequence.new(tone.top, tone.foot)
			cap.BackgroundColor3 = tone.top
			fill.Size = UDim2.fromScale(f, 1)
			k.Position = UDim2.fromScale(f, 0.5)
			mark.Position = UDim2.fromScale(share(tuneOwn[item.key]), 0.5)
			value.Text = string.format(item.format, v)
		end)
		return row
	end

	-- A hairline across a panel, between two of its sections.
	local function rule(parent: Instance, y: number, w: number): Frame
		local line = Make.frame(parent, "Rule", Theme.color.text, PANEL.edge)
		line.Position = UDim2.fromOffset(0, y)
		line.Size = UDim2.fromOffset(w, 1)
		return line
	end

	local driveOpen = false
	local showDriving: (on: boolean) -> ()
	-- Opens the sheet looking at that drive (the drive menu's TUNE).
	local openOn: ((id: string) -> ())? = nil
	local fromMenu = false
	local function buildDriving()
		local rowGap = if touch then 8 else 12
		local between = if touch then 6 else 10
		local leftW = math.floor(bodyW * D.left)
		-- Left: the drive. Its heading, the three drives as tabs, and the
		-- picture of the one looked at with its words and DRIVE.
		local left = panel(body, "Sheet_drive", 0, 0, leftW, bodyH)
		left.Visible = false
		local lInner, liw = inside(left, pad)
		heading(lInner, ICON.wheel, "settings.driving", headS)
		local tabsY = headS + (if touch then 8 else 12)
		local n = math.max(#drives, 1)
		local bw = math.floor((liw - between * (n - 1)) / n)
		local longest = 1
		for _, c in drives do
			longest = math.max(longest, #c.name)
		end
		local tabS = math.min(math.floor(ctrlH * D.tabName), math.floor(bw / (longest * 0.62 + 1)))
		for i, c in drives do
			local r = raised(lInner, "Drive_" .. c.id, bw, ctrlH, Theme.radius.sm)
			r.root.Position = UDim2.fromOffset((i - 1) * (bw + between), tabsY)
			local t = words(r.root, "Label", c.name, tabS)
			centred(t)
			r.root.Activated:Connect(function()
				Sound.play("select")
				looked = c
				paintAll()
			end)
			table.insert(painters, function()
				local on = looked.id == c.id
				picked(r, t, on)
				-- The drive in use keeps its name in gold while another
				-- is looked at.
				if not on and currentDrive().id == c.id then
					t.TextColor3 = Theme.color.gold
				end
			end)
		end
		-- The picture is the whole panel, as a column of the drive menu's
		-- second layout is: the heading and the tabs stand on its
		-- darkened head, the words and DRIVE on its darkened foot.
		local picture = Make.frame(left, "Hold")
		picture.Size = UDim2.fromOffset(leftW, bodyH)
		lInner.ZIndex = 2
		local setPlaying = drivePicture(picture, leftW, bodyH, headS, ctrlH, pad, Theme.radius.lg, pad + tabsY + ctrlH + lift)

		-- Right: what the drive in use can be set to. DISPLAY's heading
		-- (two tabs, DISPLAY and TUNE, in the kit car), a line, then
		-- the page.
		local right = panel(body, "Sheet_options", leftW + gap, 0, bodyW - leftW - gap, bodyH)
		right.Visible = false
		local inner, iw, ih = inside(right, pad)
		local head = heading(inner, ICON.gauge, "settings.display", headS)
		head.Position = UDim2.fromOffset(0, math.floor((ctrlH - headS) / 2))
		local segs = Make.frame(inner, "Pages")
		segs.Size = UDim2.fromOffset(iw, ctrlH + lift)
		local tuneOn = false
		local segW = math.floor(iw * D.seg)
		local function seg(name: string, key: string, x: number, isTune: boolean)
			local r = raised(segs, name, segW, ctrlH, Theme.radius.sm)
			r.root.Position = UDim2.fromOffset(x, 0)
			local t = words(r.root, "Label", Loc.t(key), math.floor(ctrlH * D.word))
			centred(t)
			r.root.Activated:Connect(function()
				Sound.play("select")
				tuneOn = isTune
				paintAll()
			end)
			table.insert(painters, function()
				picked(r, t, tuneOn == isTune)
			end)
		end
		seg("Display", "settings.display", 0, false)
		seg("Tune", "settings.tune", segW + between, true)
		rule(inner, ctrlH + lift + math.floor(rowGap / 2), iw)

		local pageY = ctrlH + lift + rowGap + 1 + math.floor(rowGap / 2)
		local pageH = ih - pageY
		-- DISPLAY: the choices, a line, the switches.
		local display = Make.frame(inner, "Page_display")
		display.Position = UDim2.fromOffset(0, pageY)
		display.Size = UDim2.fromOffset(iw, pageH)
		rule(display, drivePage(display, iw, pageH), iw)
		-- TUNE: the three numbers, a line, RESET and APPLY at its foot.
		local tune = Make.frame(inner, "Page_tune")
		tune.Position = UDim2.fromOffset(0, pageY)
		tune.Size = UDim2.fromOffset(iw, pageH)
		local footH = ctrlH + lift
		local rowsH = pageH - footH - rowGap
		local slot = math.floor(rowsH / math.max(#ITEMS, 1))
		for i, item in ITEMS do
			local row = tuneRow(tune, item, iw, ctrlH)
			row.Position = UDim2.fromOffset(0, (i - 1) * slot + math.max(0, math.floor((slot - row.Size.Y.Offset) / 2)))
		end
		rule(tune, rowsH + math.floor(rowGap / 2), iw)
		local applyW, resetW = math.floor(iw * D.apply), math.floor(iw * D.reset)
		local reset = raised(tune, "Reset", resetW, ctrlH, Theme.radius.sm)
		reset.root.Position = UDim2.fromOffset(iw - applyW - between - resetW, pageH - footH)
		local resetT = words(reset.root, "Label", Loc.t("settings.reset"), math.floor(ctrlH * D.word))
		centred(resetT)
		reset.root.Activated:Connect(function()
			if not tuneMoved() then
				return
			end
			Sound.play("select")
			for _, item in ITEMS do
				tuneNow[item.key] = tuneOwn[item.key]
				if item.live then
					tell(item)
				end
			end
			paintAll()
		end)
		local apply = raised(tune, "Apply", applyW, ctrlH, Theme.radius.sm)
		apply.root.Position = UDim2.fromOffset(iw - applyW, pageH - footH)
		local applyT = words(apply.root, "Label", Loc.t("settings.apply"), math.floor(ctrlH * D.word))
		centred(applyT)
		apply.root.Activated:Connect(function()
			if tuneAhead() then
				Sound.play("select")
				takeDrive(looked)
				return
			end
			if not tuneWaiting() then
				return
			end
			Sound.play("select")
			for _, item in ITEMS do
				tell(item)
			end
			paintAll()
		end)

		-- Which page shows: TUNE is there only while the kit car's drive is
		-- the one looked at, and comes up by itself with it. (First among
		-- the sheet's painters to matter: it loads the numbers the rows
		-- then draw.)
		local wasKit = false
		table.insert(painters, 1, function()
			loadTune()
			local kit = looked.kit ~= nil
			if kit and not wasKit then
				tuneOn = true
			elseif not kit then
				tuneOn = false
			end
			wasKit = kit
			head.Visible = not kit
			segs.Visible = kit
			display.Visible = not tuneOn
			tune.Visible = tuneOn
			local waiting, moved = tuneWaiting() or tuneAhead(), tuneMoved()
			apply.paint(if waiting then Fade.now() else block)
			applyT.TextColor3 = if waiting then Fade.now().ink else block.ink
			applyT.TextTransparency = if waiting then 0 else D.off
			resetT.TextTransparency = if moved then 0 else D.off
		end)

		showDriving = function(on: boolean)
			if on == driveOpen then
				return
			end
			driveOpen = on
			for _, p in base do
				p.Visible = not on
			end
			left.Visible = on
			right.Visible = on
			-- (No BACK on a sheet the drive menu's TUNE opened: there
			-- is no Settings page it came from. The owner, 2026-12-15:
			-- "when i nav to the driving tune menu through this route-
			-- the back button shouldn't appear". The ✕ leaves.)
			sheetBack.Visible = on and not fromMenu
			for _, chip in backChips do
				chip.Visible = sheetBack.Visible
			end
			setPlaying(on)
			if on then
				-- The kit car made ready out of sight, as the drive menu
				-- does, so taking it is one step (KitTune.swap).
				if inCar() then
					for _, c in drives do
						if c.kit then
							KitCar.ready(c.kit)
						end
					end
				end
				looked = currentDrive()
				wasKit = false
				paintAll()
				Motion.arrive(left, Vector2.new(0, Theme.slide))
				Motion.arrive(right, Vector2.new(0, Theme.slide))
			else
				-- (Nothing is sent if the kit car was taken.)
				KitCar.ready(nil)
			end
		end
		shutSheet = function(): boolean
			if not driveOpen then
				return false
			end
			showDriving(false)
			return true
		end
		openOn = function(id: string)
			for _, c in drives do
				if c.id == id then
					fromMenu = true
					showDriving(true)
					looked = c
					paintAll()
				end
			end
		end
	end

	-- Concept 3: three panels, the driving options a sheet in their place.
	-- TIME OF DAY: the two pictures stacked, the clock under them.
	do
		local p = panel(body, "Time", 0, 0, tW, bodyH)
		table.insert(base, p)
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
		table.insert(base, p)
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
	buildDriving()
	do
		local p = panel(body, "Language", tW + gap + sW + gap, 0, lW, bodyH)
		table.insert(base, p)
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
		local wheel = icon(group, ICON.wheel, math.floor(driveS * 0.55))
		wheel.LayoutOrder = 1
		local dw = words(group, "Word", Loc.t("settings.driving"), math.floor(driveS * 0.46))
		dw.AutomaticSize = Enum.AutomaticSize.X
		dw.Size = UDim2.fromOffset(0, driveH)
		dw.LayoutOrder = 2
		local more = words(group, "More", "›", math.floor(driveS * 0.6))
		more.AutomaticSize = Enum.AutomaticSize.X
		more.Size = UDim2.fromOffset(0, driveH)
		more.LayoutOrder = 3
		d.root.Activated:Connect(function()
			Sound.play("select")
			showDriving(true)
		end)
		-- Its colour, and its words and wheel in the colour that stands
		-- out most on it (the owner, 2026-12-15: "change the driving text
		-- color as well for max contrast with each color").
		local tone = Fade.named(DRIVING_FADE)
		local ink = Fade.inkOn(tone)
		d.paint(tone)
		dw.TextColor3 = ink
		more.TextColor3 = ink
		wheel.ImageColor3 = ink
	end

	-- Opened by the drive menu's TUNE (the owner, 2026-12-15: "when i click
	-- tune in the hud menu - it should take me to the settings/drivings tune
	-- menu for hajwala"): the client's start leaves that drive's id and the
	-- clock in the attribute `SettingsSheet` ("hajwala@123.4"); a Settings
	-- built within `SHEET_ASK` seconds of it comes up on the sheet at that
	-- drive, its TUNE page with it. (By the clock and not cleared here: the
	-- menu builds this screen more than once as it opens, and the first
	-- build took the ask with it.)
	do
		local want = Players.LocalPlayer:GetAttribute("SettingsSheet")
		local id, at = nil, nil
		if typeof(want) == "string" then
			id, at = string.match(want, "^(.-)@(.+)$")
		end
		local open = openOn
		if open and id and at and os.clock() - (tonumber(at) or 0) < SHEET_ASK then
			open(id)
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
		PcDials.ATTRIBUTE,
		CameraViews.ATTRIBUTE,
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
			if peekTo > 0 then
				peekTo = 0
				local hook = SettingsDeck.peeked
				if hook then
					hook(false)
				end
			end
			local pc = peekConn
			if pc then
				pc:Disconnect()
			end
			-- The sheet's picture stops, and a kit car made ready for it
			-- and not taken is put away.
			showDriving(false)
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
