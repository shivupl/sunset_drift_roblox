--!strict
-- SUNSET's speed readouts (SunsetHud), switched via LocalPlayer attribute
-- HudSpeedo (Settings' SPEEDOMETER row).
--
-- Five bottom-centre half-dials (the ids are the cars they began as; a player
-- reads the names, which carry no real brand):
--   1. lfa      RING   a dark track that fills with the revs, a white dart
--   2. optitron GLOW   a black backlit cluster, a glowing red needle
--   3. gt3      ARCH   nothing behind it, outlined marks, seven shift lamps
--   4. forza    BARS   35 bars, five to a thousand
--   5. blade    BLADE  a low wide arc of bars, speed dead centre
-- (A sixth, "amg", was deleted by the owner 2026-12-08. The right-side BARS
-- ring before these is in BarsSpeedoBackup.luau.)
--
-- The owner, 2026-12-08: "try to fix/polish them all ... (fix text,
-- funcitionality for shifts(visually) and make them just look better":
--   * The scale ends at 7, red from 6. It ended at 9 while the engine stops
--     at 6,800 and the box shifts at 6,400, so no needle ever reached the red
--     and the red's flash could not play; GLOW's face said 8, so it also read
--     about a tenth low.
--   * A shift shows three ways: the gear (and the ring, the red zone, the
--     lamps or the bars) heats up toward the shift point, the gear rolls to
--     the next one, up for an upshift and down for a downshift, and the revs
--     fall at once. On the limiter the needle trembles; nothing blinks, since
--     a held drift sits there for seconds.
--   * The numerals are live text, drawn over the needle; the faces are
--     twice the size they were (tools/concepts/half_dials.py draws them).
--
-- RING is the owner's pick of 2026-12-08, "just see what you can do about the
-- visibility/opacity maybe to make it less distracting? again make that
-- dynamic/varying so i can test": its parts fade apart from each other (LOOKS,
-- the attribute HudSpeedoLook) and the whole of it by HudSpeedoOpacity. SOFT
-- is the pick of that day; the other looks stay behind the attribute. The
-- other dials stay in Settings and draw at full strength.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CarConfig = require(Shared:WaitForChild("CarConfig"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local LayoutD = require(HudLab:WaitForChild("LayoutD"))
local SunsetControls = require(HudLab:WaitForChild("SunsetControls"))
local Make = require(HudLab.Parent:WaitForChild("UI"):WaitForChild("Make"))

local SunsetSpeedos = {}

SunsetSpeedos.ATTRIBUTE = "HudSpeedo"
SunsetSpeedos.LOOK_ATTRIBUTE = "HudSpeedoLook"
SunsetSpeedos.OPACITY_ATTRIBUTE = "HudSpeedoOpacity" -- 0-1, over the look's own
-- true: RING's arc stays cream and only the gear tile heats up. A held drift
-- sits at the limiter, so the whole arc stands red for seconds.
SunsetSpeedos.CALM_ATTRIBUTE = "HudSpeedoCalm"

export type Update = (v: any, dt: number, sliding: boolean?) -> ()
export type Speedo = { id: string, name: string, tag: string, build: (root: Frame, touch: boolean) -> Update }

-- The scale the faces are drawn to: 0-7 thousand, red from 6.
local TOP_RPM = 7000
local RED_RPM = 6000
-- No car has its own (CarCatalog), so one pair serves every dial.
local SHIFT_RPM = CarConfig.drivetrain.upshiftRpm
local LIMIT_RPM = CarConfig.drivetrain.redlineRpm

local K = {
	heatFrom = 5000, -- rpm a sweep starts warming from cream, to gold, to red at the shift
	hotFrom = 5700, -- rpm the gear starts turning red
	needleHz = 8, -- the revs' spring: 6 Hz lagged the 0.08 s shift
	needleDamp = 0.8,
	rollSeconds = 0.16, -- one gear rolling to the next
	flashSeconds = 0.3, -- the gear's white flash on a shift, fading
	shiftPop = 5, -- the gear's kick on a shift
	barFall = 7, -- 1/s a bar goes out at: the last pull's bars linger a moment
	limitShake = 0.013, -- share of the sweep the needle trembles by on the limiter
	limitHz = 9,
	lampsFrom = 5000, -- rpm ARCH's first pair of lamps lights; the last at the shift
}

-- How strongly each part of RING is drawn, 0-1.
type Fade = {
	glass: number, -- the smoked half-disc behind it all
	track: number, -- the dark ring and its red end
	marks: number,
	numerals: number,
	sweep: number, -- the revs filling the ring
	needle: number,
	speed: number,
	unit: number,
	gear: number,
}
local FULL: Fade = { glass = 1, track = 1, marks = 1, numerals = 1, sweep = 1, needle = 1, speed = 1, unit = 1, gear = 1 }
local SOFT: Fade = { glass = 0.5, track = 0.6, marks = 0.45, numerals = 0.55, sweep = 0.6, needle = 0.7, speed = 1, unit = 0.7, gear = 0.85 }
local CLEAR: Fade = { glass = 0, track = 0.5, marks = 0.6, numerals = 0.75, sweep = 0.7, needle = 0.8, speed = 1, unit = 0.85, gear = 0.9 }
local LINE: Fade = { glass = 0, track = 0.5, marks = 0, numerals = 0, sweep = 0.6, needle = 0, speed = 1, unit = 0.75, gear = 0.85 }
-- AUTO mid-slide, when the eyes are on the road.
local SLIDE: Fade = { glass = 0, track = 0.22, marks = 0, numerals = 0, sweep = 0.3, needle = 0, speed = 0.6, unit = 0.35, gear = 0.5 }
local AUTO = {
	parked = 8, -- km/h: FULL below it, SOFT above
	hold = 0.9, -- s a slide's fade outlasts it, so a chain's gaps do not bring the dial back
}
local FADE_RATE = 7 -- 1/s: most of the way in about a third of a second

local LOOKS: { [string]: Fade } = { FULL = FULL, SOFT = SOFT, CLEAR = CLEAR, LINE = LINE, AUTO = SOFT }
local DEFAULT_LOOK = "SOFT" -- the owner's pick, 2026-12-08

-- RING's look and its strength.
function SunsetSpeedos.look(): string
	local id = Players.LocalPlayer:GetAttribute(SunsetSpeedos.LOOK_ATTRIBUTE)
	return if type(id) == "string" and LOOKS[id] then id else DEFAULT_LOOK
end

function SunsetSpeedos.calm(): boolean
	return Players.LocalPlayer:GetAttribute(SunsetSpeedos.CALM_ATTRIBUTE) == true
end

function SunsetSpeedos.opacity(): number
	local o = Players.LocalPlayer:GetAttribute(SunsetSpeedos.OPACITY_ATTRIBUTE)
	return if type(o) == "number" then math.clamp(o, 0, 1) else 1
end

local RED = Color3.fromHex("#FF4A2E") -- the faces' own red
local WHITE = Color3.new(1, 1, 1)
local CREAM = Theme.color.text
local GOLD = Color3.fromHex("#FFC65C")

local ART = {
	ringGlass = "rbxassetid://93776740606256",
	ringTrack = "rbxassetid://118344688102187",
	ringMarks = "rbxassetid://101097370608166",
	ringSweep = "rbxassetid://102138823087730",
	glow = "rbxassetid://88265972378899",
	glowRed = "rbxassetid://85130218940099",
	glowNeedle = "rbxassetid://121119809407605",
	arch = "rbxassetid://130657413986255",
	bars = "rbxassetid://113626085657689",
	blade = "rbxassetid://101303005263771",
	bar = "rbxassetid://130644342996700",
	dart = "rbxassetid://103362022692026",
}
-- A bar's picture is 64 x 192 with 6 px clear all round.
local BAR_FILL_W, BAR_FILL_H = 52 / 64, 180 / 192

local FONT_LEAN = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
local FONT_UP = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

-- Layers. Set on every leaf too, so they hold under either ZIndexBehavior.
local Z = { face = 1, live = 2, numerals = 3, read = 4, gear = 5 }

type Spec = {
	art: string,
	parts: { track: string, marks: string }?, -- RING: `art` is the glass alone, and the dial fades by LOOKS
	artW: number,
	artH: number,
	pivotY: number, -- the arc's centre, in the art's px
	radius: number, -- its radius, in the art's px
	widthH: number, -- dial width as a share of screen height
	sweep: number, -- degrees either side of straight up
	lift: number, -- px above the screen's foot
	font: Font,
	outline: boolean?, -- ARCH: heavy outlines, nothing behind it
	numeralsAt: number?, -- the numerals' radius, a share of the arc's
	needle: { art: string, from: number, to: number, aspect: number, color: Color3 }?,
	band: string?, -- a ring filled with the revs
	redLit: string?, -- the red zone lit, faded in toward the shift
	lamps: boolean?,
	bars: { count: number, from: number, width: number, flush: boolean }?, -- flush: every lit bar turns at once
	speedSize: number, -- shares of the dial's width
	speedY: number, -- shares of its height
	rowY: number,
	gearSize: number,
	gearKind: "slant" | "pill" | "text",
	gearColor: Color3, -- the tile's colour, or the number's own for "text"
	wings: number?, -- BLADE: KM/H and the gear this far either side of the speed
}

local function gearWord(gear: number): string
	return if gear == -1 then "R" elseif gear == 0 then "N" else tostring(gear)
end

-- Cream (or `from`), to gold, to red.
local function heat(h: number, from: Color3?): Color3
	return if h < 0.5 then (from or CREAM):Lerp(GOLD, h * 2) else GOLD:Lerp(RED, h * 2 - 1)
end

local function ramp(rpm: number, from: number, to: number): number
	return math.clamp((rpm - from) / math.max(to - from, 1), 0, 1)
end

local function text(parent: Instance, name: string, font: Font, color: Color3, z: number): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.FontFace = font
	t.TextColor3 = color
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.ZIndex = z
	t.Parent = parent
	return t
end

local function outline(o: GuiObject, transparency: number): UIStroke
	return W.stroke(o, Theme.color.ground, 1, transparency)
end

------------------------------------------------------------------------
-- The gear: a tile (or a bare number) whose number rolls to the next.
------------------------------------------------------------------------

export type Gear = { fade: (o: number) -> (), fit: (h: number) -> (), set: (gear: number) -> (), step: (dt: number, hot: number) -> () }
-- What the gear reads of a dial's Spec (PcDials' full dials pass their own).
export type GearSpec = { gearKind: "slant" | "pill" | "text", gearColor: Color3, font: Font, outline: boolean? }

local function buildGear(holder: Frame, spec: GearSpec): Gear
	local tile = W.frame(holder, "Gear")
	tile.AnchorPoint = Vector2.new(0.5, 0.5)
	tile.Position = UDim2.fromScale(0.5, 0.5)
	tile.Size = UDim2.fromScale(1, 1)
	tile.ZIndex = Z.gear
	local scale = Instance.new("UIScale")
	scale.Parent = tile

	local slant: ImageLabel? = nil
	local pill: Frame? = nil
	if spec.gearKind == "slant" then
		local s = Make.slant(tile, "Back", 18, spec.gearColor, 0, true)
		s.Size = UDim2.fromScale(1, 1)
		s.ZIndex = Z.gear
		slant = s
	elseif spec.gearKind == "pill" then
		local p = W.frame(tile, "Back", spec.gearColor, 0)
		p.Size = UDim2.fromScale(1, 1)
		p.ZIndex = Z.gear
		W.corner(p, UDim.new(0.22, 0))
		pill = p
	end
	local bare = spec.gearKind == "text"

	local window = W.frame(tile, "Window")
	window.Size = UDim2.fromScale(1, 1)
	window.ClipsDescendants = true
	window.ZIndex = Z.gear + 1
	local now = text(window, "Now", spec.font, WHITE, Z.gear + 1)
	local was = text(window, "Was", spec.font, WHITE, Z.gear + 1)
	local strokes: { UIStroke } = {}
	for _, t in { now, was } do
		t.Size = UDim2.fromScale(1, 1)
		t.Position = UDim2.fromScale(0.5, 0.5)
		if bare then
			table.insert(strokes, outline(t, if spec.outline then 0.08 else 0.4))
		end
	end
	was.Visible = false

	local pop = Motion.spring(1, 6, 0.5)
	local last: number? = nil
	local roll, dir, flash = 1, 1, 0

	return {
		fade = function(o: number)
			if slant then
				slant.ImageTransparency = 1 - o
			elseif pill then
				pill.BackgroundTransparency = 1 - o
			end
			now.TextTransparency, was.TextTransparency = 1 - o, 1 - o
		end,
		fit = function(h: number)
			holder.Size = UDim2.fromOffset(math.floor(h * (if slant then 1.55 elseif pill then 1.2 else 0.86) + 0.5), h)
			if slant then
				Make.shape(slant, h, true)
			end
			local size = math.floor(h * (if bare then 1 else 0.94) + 0.5)
			now.TextSize, was.TextSize = size, size
			for _, s in strokes do
				s.Thickness = math.max(1, h * (if spec.outline then 0.11 else 0.06))
			end
		end,
		set = function(gear: number)
			if gear == last then
				return
			end
			if last then
				was.Text = now.Text
				was.Visible = true
				roll, flash = 0, 1
				dir = if gear > last then 1 else -1
				Motion.kick(pop, K.shiftPop)
			end
			last = gear
			now.Text = gearWord(gear)
		end,
		step = function(dt: number, hot: number)
			if roll < 1 then
				roll = math.min(1, roll + dt / K.rollSeconds)
				local out = 1 - (1 - roll) ^ 2
				now.Position = UDim2.fromScale(0.5, 0.5 + dir * (1 - out))
				was.Position = UDim2.fromScale(0.5, 0.5 - dir * out)
				was.Visible = roll < 1
			end
			flash = math.max(0, flash - dt / K.flashSeconds)
			scale.Scale = Motion.step(pop, 1, dt)
			local color = heat(hot, spec.gearColor):Lerp(WHITE, flash * 0.85)
			if slant then
				slant.ImageColor3 = color
			elseif pill then
				pill.BackgroundColor3 = color
			end
			-- Dark on a light tile, white on a red one; never a mix of the two.
			local ink = if bare then color elseif hot > 0.8 and flash < 0.3 then WHITE else Theme.color.ink
			now.TextColor3, was.TextColor3 = ink, ink
		end,
	}
end

------------------------------------------------------------------------

local function halfDial(spec: Spec): (Frame, boolean) -> Update
	return function(root: Frame, touch: boolean): Update
		local box = W.frame(root, "Speedo")
		box.AnchorPoint = Vector2.new(0.5, 1)
		local pivotY = spec.pivotY / spec.artH
		local rim = spec.radius / spec.artW -- the arc's radius as a share of the dial's width

		local face = W.image(box, "Face", spec.art)
		face.ScaleType = Enum.ScaleType.Stretch
		face.ZIndex = Z.face

		local track: ImageLabel? = nil
		local marks: ImageLabel? = nil
		if spec.parts then
			local function part(name: string, art: string): ImageLabel
				local i = W.image(box, name, art)
				i.Size = UDim2.fromScale(1, 1)
				i.ScaleType = Enum.ScaleType.Stretch
				i.ZIndex = Z.face
				return i
			end
			track = part("Track", spec.parts.track)
			marks = part("Marks", spec.parts.marks)
		end

		local redLit: ImageLabel? = nil
		if spec.redLit then
			local r = W.image(box, "RedLit", spec.redLit)
			r.ScaleType = Enum.ScaleType.Stretch
			r.ImageTransparency = 1
			r.ZIndex = Z.face
			redLit = r
		end

		-- RING's fill: half a ring on a square round the dial's centre. A
		-- turning gradient hides what is past the revs, so it is one smooth
		-- arc and not a row of frames.
		local band: ImageLabel? = nil
		local cut = Instance.new("UIGradient")
		if spec.band then
			local b = W.image(box, "Band", spec.band)
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = UDim2.fromScale(0.5, pivotY)
			b.ZIndex = Z.live
			cut.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.498, 0),
				NumberSequenceKeypoint.new(0.502, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			cut.Parent = b
			band = b
		end

		local bars: { { image: ImageLabel, level: number, red: boolean, warm: boolean } } = {}
		if spec.bars then
			for i = 1, spec.bars.count do
				local b = W.image(box, "Bar" .. i, ART.bar)
				b.ScaleType = Enum.ScaleType.Stretch
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Rotation = -spec.sweep + 2 * spec.sweep * (i - 0.5) / spec.bars.count
				b.ZIndex = Z.live
				local starts = TOP_RPM * (i - 1) / spec.bars.count
				bars[i] = { image = b, level = -1, red = starts >= RED_RPM - 1, warm = starts >= K.heatFrom - 1 }
			end
		end

		-- A zero-size pivot at the arc's centre: turning it turns the needle.
		local pivot = W.frame(box, "Pivot")
		pivot.Position = UDim2.fromScale(0.5, pivotY)
		pivot.Size = UDim2.fromOffset(0, 0)
		pivot.ZIndex = Z.live
		local needle: ImageLabel? = nil
		if spec.needle then
			local n = W.image(pivot, "Needle", spec.needle.art)
			n.ScaleType = Enum.ScaleType.Stretch
			n.AnchorPoint = Vector2.new(0.5, 1)
			n.ImageColor3 = spec.needle.color
			n.ZIndex = Z.live
			needle = n
		end

		local numerals: { TextLabel } = {}
		local numeralStrokes: { UIStroke } = {}
		if spec.numeralsAt then
			for n = 0, TOP_RPM / 1000 do
				local t = text(box, "N" .. n, spec.font, if n * 1000 >= RED_RPM then RED:Lerp(WHITE, 0.16) else CREAM, Z.numerals)
				t.Text = tostring(n)
				table.insert(numeralStrokes, outline(t, if spec.outline then 0.08 else 0.35))
				table.insert(numerals, t)
			end
		end

		-- ARCH's shift lamps: pairs light from the outside in, the middle
		-- one at the shift.
		local lamps: { { frame: Frame, stage: number } } = {}
		if spec.lamps then
			for i = -3, 3 do
				local l = W.frame(box, "Lamp" .. i, Theme.color.ground, 0.3)
				l.AnchorPoint = Vector2.new(0.5, 0.5)
				l.ZIndex = Z.live
				W.corner(l)
				W.stroke(l, Theme.color.ground, 1.2, 0.15)
				table.insert(lamps, { frame = l, stage = 3 - math.abs(i) })
			end
		end

		local speed = text(box, "Speed", spec.font, WHITE, Z.read)
		speed.Position = UDim2.fromScale(0.5, spec.speedY)
		local speedStroke = outline(speed, if spec.outline then 0.08 else 0.4)

		local unit = text(box, "Unit", FONT_UP, CREAM, Z.read)
		unit.Text = "KM/H"
		unit.TextTransparency = if spec.outline then 0 else 0.18
		local unitStroke = outline(unit, if spec.outline then 0.08 else 0.5)

		local holder = W.frame(box, "GearHolder")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.ZIndex = Z.gear
		local gear = buildGear(holder, spec)

		local function fit()
			local size = root.AbsoluteSize
			if size.X < 1 or size.Y < 1 then
				return
			end
			local w = size.Y * spec.widthH
			local cx = size.X * 0.5
			if touch then
				local P = LayoutD.PLACES
				local lo = size.Y * (P.steerX + 2 * P.big + P.gap) + 8
				local hi = size.X - size.Y * (LayoutD.EDGE_R + (P.gasW + P.brakeW) * SunsetControls.PEDAL + P.gap) - 8
				w = math.max(math.min(w, hi - lo), size.Y * 0.34)
				cx = math.clamp(cx, lo + w * 0.5, math.max(lo + w * 0.5, hi - w * 0.5))
			end
			local bw = math.floor(w + 0.5)
			local bh = math.floor(w * spec.artH / spec.artW + 0.5)
			box.Size = UDim2.fromOffset(bw, bh)
			box.Position = UDim2.new(0, math.floor(cx), 1, -spec.lift)

			local rad = bw * rim
			local py = bh * pivotY
			-- A point on the dial, at an angle and a share of the arc's radius.
			local function at(deg: number, r: number): UDim2
				local a = math.rad(deg)
				return UDim2.fromOffset(bw * 0.5 + rad * r * math.sin(a), py - rad * r * math.cos(a))
			end

			if band then
				band.Size = UDim2.fromOffset(rad * 2, rad * 2)
			end
			if needle and spec.needle then
				local len = rad * (spec.needle.to - spec.needle.from)
				needle.Size = UDim2.fromOffset(len * spec.needle.aspect, len)
				needle.Position = UDim2.fromOffset(0, -rad * spec.needle.from)
			end
			if spec.bars then
				local mid = (spec.bars.from + 1) * 0.5
				local pitch = rad * mid * math.rad(2 * spec.sweep) / spec.bars.count
				for _, b in bars do
					b.image.Size = UDim2.fromOffset(pitch * spec.bars.width / BAR_FILL_W, rad * (1 - spec.bars.from) / BAR_FILL_H)
					b.image.Position = at(b.image.Rotation, mid)
				end
			end
			local numeral = math.max(9, math.floor(bw * 0.072 + 0.5))
			for i, t in numerals do
				t.TextSize = numeral
				t.Size = UDim2.fromOffset(numeral * 1.4, numeral)
				t.Position = at(-spec.sweep + 2 * spec.sweep * (i - 1) * 1000 / TOP_RPM, spec.numeralsAt or 1)
			end
			for _, s in numeralStrokes do
				s.Thickness = math.max(1, bw * (if spec.outline then 0.011 else 0.005))
			end
			for i, l in lamps do
				local d = math.max(4, math.floor(bw * 0.034 + 0.5))
				l.frame.Size = UDim2.fromOffset(d, d)
				l.frame.Position = at((i - 4) * 7.4, 1.085)
			end

			speed.TextSize = math.max(14, math.floor(bw * spec.speedSize + 0.5))
			speed.Size = UDim2.fromOffset(bw, speed.TextSize)
			speedStroke.Thickness = math.max(1, bw * (if spec.outline then 0.017 else 0.008))
			unit.TextSize = math.max(10, math.floor(bw * 0.064 + 0.5))
			unitStroke.Thickness = math.max(1, bw * (if spec.outline then 0.012 else 0.005))

			local gh = math.max(14, math.floor(bw * spec.gearSize + 0.5))
			gear.fit(gh)
			local gw = holder.Size.X.Offset
			local uw = math.ceil(unit.TextSize * 2.15)
			unit.Size = UDim2.fromOffset(uw, unit.TextSize)
			local y = math.floor(bh * spec.rowY + 0.5)
			if spec.wings then
				unit.Position = UDim2.fromOffset(bw * (0.5 - spec.wings), y)
				holder.Position = UDim2.fromOffset(bw * (0.5 + spec.wings), y)
			else
				-- KM/H and the gear, centred under the speed as a pair.
				local gap = math.floor(bw * 0.03 + 0.5)
				local x = (bw - uw - gap - gw) * 0.5
				unit.Position = UDim2.fromOffset(x + uw * 0.5, y)
				holder.Position = UDim2.fromOffset(x + uw + gap + gw * 0.5, y)
			end
		end
		root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()

		-- RING's fading. Text standing without the glass gets a firmer outline.
		local shown: { [string]: number } = {}
		local slideUntil = 0
		local function fade(kmh: number, sliding: boolean, dt: number)
			local id = SunsetSpeedos.look()
			local want = LOOKS[id]
			if id == "AUTO" then
				if sliding then
					slideUntil = os.clock() + AUTO.hold
				end
				want = if os.clock() < slideUntil then SLIDE elseif kmh < AUTO.parked then FULL else SOFT
			end
			local all = SunsetSpeedos.opacity()
			local k = 1 - math.exp(-FADE_RATE * dt)
			local moved = false
			for name, o in (want :: any) :: { [string]: number } do
				local to = o * all
				local was = shown[name]
				if was ~= to then
					shown[name] = if was and math.abs(to - was) > 0.004 then was + (to - was) * k else to
					moved = true
				end
			end
			if not moved then
				return
			end
			local now: Fade = shown :: any
			face.ImageTransparency = 1 - now.glass
			if track and marks then
				track.ImageTransparency = 1 - now.track
				marks.ImageTransparency = 1 - now.marks
			end
			if band then
				band.ImageTransparency = 1 - now.sweep
			end
			if needle then
				needle.ImageTransparency = 1 - now.needle
			end
			local bare = 1 - now.glass
			for i, t in numerals do
				t.TextTransparency = 1 - now.numerals
				numeralStrokes[i].Transparency = 1 - (0.65 + 0.2 * bare) * now.numerals
			end
			speed.TextTransparency = 1 - now.speed
			speedStroke.Transparency = 1 - (0.6 + 0.25 * bare) * now.speed
			unit.TextTransparency = 1 - 0.82 * now.unit
			unitStroke.Transparency = 1 - (0.5 + 0.3 * bare) * now.unit
			gear.fade(now.gear)
		end

		local revs = Motion.spring(0, K.needleHz, K.needleDamp)
		local shownSpeed = -1

		return function(v: any, dt: number, sliding: boolean?)
			if spec.parts then
				fade(v.speed or 0, sliding == true, dt)
			end
			local target = v.rpm or 0
			local f = math.clamp(Motion.step(revs, target / TOP_RPM, dt), 0, 1)
			if target >= LIMIT_RPM - 40 then
				f -= K.limitShake * (0.5 + 0.5 * math.sin(os.clock() * 2 * math.pi * K.limitHz))
			end
			local rpm = f * TOP_RPM
			local warm = ramp(rpm, K.heatFrom, SHIFT_RPM - 100)
			local hot = ramp(rpm, K.hotFrom, SHIFT_RPM - 100)
			local deg = -spec.sweep + 2 * spec.sweep * f

			pivot.Rotation = deg
			if band then
				cut.Rotation = deg
				band.ImageColor3 = if SunsetSpeedos.calm() then CREAM else heat(warm)
			end
			if redLit then
				redLit.ImageTransparency = 1 - hot
			end
			if spec.bars then
				for i, b in bars do
					local want = math.clamp(f * spec.bars.count - (i - 1), 0, 1)
					b.level = if want >= b.level then want else math.max(want, b.level - K.barFall * dt)
					local lit = if spec.bars.flush then heat(warm) elseif b.red then RED elseif b.warm then GOLD else CREAM
					local off = if b.red then RED else CREAM
					b.image.ImageColor3 = off:Lerp(lit, b.level)
					b.image.ImageTransparency = (if b.red then 0.62 else 0.8) * (1 - b.level)
				end
			end
			for _, l in lamps do
				local from = K.lampsFrom + (SHIFT_RPM - 100 - K.lampsFrom) * l.stage / 3
				local on = rpm >= from
				l.frame.BackgroundTransparency = if on then 0 else 0.3
				l.frame.BackgroundColor3 = if not on then Theme.color.ground elseif hot >= 1 then RED elseif l.stage >= 2 then Theme.color.accent else GOLD
			end

			local kmh = math.clamp(math.floor((v.speed or 0) + 0.5), 0, 999)
			if kmh ~= shownSpeed then
				shownSpeed = kmh
				speed.Text = tostring(kmh)
			end
			gear.set(v.gear or 1)
			gear.step(dt, hot)
		end
	end
end

local ring = halfDial({
	art = ART.ringGlass,
	parts = { track = ART.ringTrack, marks = ART.ringMarks },
	artW = 1024,
	artH = 528,
	pivotY = 480,
	radius = 440,
	widthH = 0.45,
	sweep = 84,
	lift = 2,
	font = FONT_LEAN,
	numeralsAt = 0.725,
	needle = { art = ART.dart, from = 0.85, to = 1.06, aspect = 0.48, color = WHITE },
	band = ART.ringSweep,
	speedSize = 0.205,
	speedY = 0.565,
	rowY = 0.845,
	gearSize = 0.105,
	gearKind = "slant",
	gearColor = CREAM,
})

local glow = halfDial({
	art = ART.glow,
	artW = 1024,
	artH = 528,
	pivotY = 480,
	radius = 440,
	widthH = 0.45,
	sweep = 84,
	lift = 2,
	font = FONT_UP,
	numeralsAt = 0.70,
	needle = { art = ART.glowNeedle, from = 0.5, to = 0.965, aspect = 0.42, color = WHITE },
	redLit = ART.glowRed,
	speedSize = 0.195,
	speedY = 0.575,
	rowY = 0.845,
	gearSize = 0.125,
	gearKind = "text",
	gearColor = Color3.fromHex("#FF8A4C"),
})

local arch = halfDial({
	art = ART.arch,
	artW = 1024,
	artH = 528,
	pivotY = 480,
	radius = 412,
	widthH = 0.46,
	sweep = 84,
	lift = 2,
	font = FONT_LEAN,
	outline = true,
	numeralsAt = 0.735,
	needle = { art = ART.dart, from = 0.80, to = 1.05, aspect = 0.5, color = WHITE },
	lamps = true,
	speedSize = 0.19,
	speedY = 0.6,
	rowY = 0.855,
	gearSize = 0.13,
	gearKind = "text",
	gearColor = GOLD,
})

local bars = halfDial({
	art = ART.bars,
	artW = 1024,
	artH = 528,
	pivotY = 480,
	radius = 432,
	widthH = 0.45,
	sweep = 84,
	lift = 2,
	font = FONT_LEAN,
	bars = { count = 35, from = 0.85, width = 0.62, flush = false },
	speedSize = 0.25,
	speedY = 0.50,
	rowY = 0.82,
	gearSize = 0.12,
	gearKind = "pill",
	gearColor = GOLD,
})

local blade = halfDial({
	art = ART.blade,
	artW = 1024,
	artH = 356,
	pivotY = 526,
	radius = 488,
	widthH = 0.50,
	sweep = 57,
	lift = 2,
	font = FONT_LEAN,
	bars = { count = 35, from = 0.895, width = 0.62, flush = true },
	speedSize = 0.205,
	speedY = 0.64,
	rowY = 0.68,
	gearSize = 0.125,
	gearKind = "text",
	gearColor = GOLD,
	wings = 0.22,
})

------------------------------------------------------------------------

local list: { Speedo } = {
	{ id = "lfa", name = "RING", tag = "1/5 RING", build = ring },
	{ id = "optitron", name = "GLOW", tag = "2/5 GLOW", build = glow },
	{ id = "gt3", name = "ARCH", tag = "3/5 ARCH", build = arch },
	{ id = "forza", name = "BARS", tag = "4/5 BARS", build = bars },
	{ id = "blade", name = "BLADE", tag = "5/5 BLADE", build = blade },
}

-- The pieces PcDials' full round RING, GLOW, ARCH, BARS and BLADE share
-- with these (the owner, 2026-12-16: "recreate variants of the same quality
-- of the 'afters' ... but for a full dial"): the rolling, heating gear, the
-- heat and its ramps, the timings, the needle and bar art, the faces' colours.
SunsetSpeedos.parts = {
	gear = buildGear,
	heat = heat,
	ramp = ramp,
	text = text,
	outline = outline,
	K = K,
	art = ART,
	barFill = Vector2.new(BAR_FILL_W, BAR_FILL_H),
	red = RED,
	gold = GOLD,
	fontLean = FONT_LEAN,
	fontUp = FONT_UP,
	limitRpm = LIMIT_RPM,
}

local byId: { [string]: Speedo } = {}
for _, sp in list do
	byId[sp.id] = sp
end

SunsetSpeedos.list = list
SunsetSpeedos.all = list

function SunsetSpeedos.current(): Speedo
	local id = Players.LocalPlayer:GetAttribute(SunsetSpeedos.ATTRIBUTE)
	return (if type(id) == "string" then byId[id] else nil) or list[1]
end

function SunsetSpeedos.set(id: string)
	Players.LocalPlayer:SetAttribute(SunsetSpeedos.ATTRIBUTE, id)
end

-- The readout in use, built in the HUD's root.
function SunsetSpeedos.build(root: Frame, touch: boolean): Update
	return SunsetSpeedos.current().build(root, touch)
end

-- The attribute HudOdoRev, for trying a dial while parked: a pull and a slow-down
-- through the car's own ratios and shift points, so it shows only revs the
-- car can make.
local demo = { kmh = 20, gear = 1, pulling = true }
function SunsetSpeedos.demo(dt: number): any
	local box = CarConfig.drivetrain
	local function rpmIn(gear: number): number
		return demo.kmh / 3.6 / (2 * math.pi * 0.33) * 60 * box.gearRatios[gear] * box.finalDrive
	end
	demo.kmh += dt * (if demo.pulling then 36 - demo.kmh * 0.09 else -55)
	if demo.kmh > 185 then
		demo.pulling = false
	elseif demo.kmh < 20 then
		demo.pulling = true
	end
	local rpm = rpmIn(demo.gear)
	if rpm >= box.upshiftRpm and demo.gear < #box.gearRatios then
		demo.gear += 1
	elseif rpm <= box.downshiftRpm and demo.gear > 1 then
		demo.gear -= 1
	end
	return { rpm = math.clamp(rpmIn(demo.gear), box.idleRpm, box.redlineRpm), speed = demo.kmh, gear = demo.gear }
end

return SunsetSpeedos
