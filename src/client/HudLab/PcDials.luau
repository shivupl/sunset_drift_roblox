--!strict
-- A PC's speedometer: a full round dial in the bottom right, in place of
-- the half dial under the car (SunsetHud builds it when the screen is not
-- touch and ForceTouch is off; phones keep SunsetSpeedos).
--
-- The owner, 2026-12-16: "bring back other options for the odometer, full
-- not semi and put them on the right side. we had designed a couple
-- variations in another branch - bring those all back and let me cycle +
-- select." The five dials of that round (commit a47d5ee, drawn from the
-- concepts in assets/generated/ui/hud/drafts*), each redrawn so nothing
-- overlaps (that round was deleted as "very sloppy"):
--
--   TACH    drafts/A_classic_tach: a dark face, the thousands round it,
--           red from 6, a red needle, the gear on a light hub.
--   CORNER  drafts2/pc_A_corner_dial: thin marks that light with the revs,
--           no needle, the gear in a ring at the middle.
--   CREAM   drafts5/rustic_A_dashboard: a cream face in a dark bezel, dark
--           numerals, a red needle, the speed in a dark window.
--   BARS    drafts4/drive_B_cluster: thick bars round the face that fill
--           with the revs, the speed in the middle, the gear under it.
--   GLOW    drafts2/phone_A_tach: a black face, its numerals and needle lit
--           in the sunset orange, its red a deeper one.
--
-- Then, the same day: "make way more detailed better odometer ideas we had
-- created some better ones before". The better ones were the rendered
-- clusters of the October HUD trial (STREET's white tacho in a knurled
-- bezel, STREET D's smoked one in SODIUM and CARBON), made by the render
-- kit in art/hud. Four rendered dials on this scale come first, each a
-- face, a needle and a glass-and-cap image from art/hud/pcdials/make.py
-- (fine ticks at every 100 r/min, numerals, a red band, a bezel with depth,
-- a shaded face, a tapered needle with its shadow, a cap), the speed and
-- gear live over the speed window and the cap:
--
--   STREET  STREET's aftermarket tacho: a warm cream face in a knurled
--           dusk-black bezel, a red needle, a shift lamp on the bezel.
--   DUSK    a factory gauge at night: smoked plum in a sand-gold ring,
--           backlit cream print, a lit orange needle.
--   CARBON  carbon weave in a sunset-orange knurl, white print, an orange
--           needle, a shift lamp.
--   SAND    a turned sand-gold face in a polished bezel, ink print, an ink
--           needle.
--
-- Then, the same day: "basically recreate variants of the same quality of
-- the 'afters' in this artifact but for a full dial": the phone's five half
-- dials (SunsetSpeedos, polished 2026-12-08) made round, after STREET in the
-- cycle, behaving as the half dials do (see "The full five" below):
--
--   RING    a dark track round smoked glass that fills in one smooth sweep,
--           cream to gold to red toward the shift, a white dart on it.
--   GLOW    a black backlit face, a glowing needle passing behind the
--           numerals, the red zone lighting before the shift.
--   ARCH    nothing behind it, outlined marks, seven shift lamps over the
--           top lighting outside-in, all red at the shift; a white dart.
--   BARS    35 bars round smoked glass, gold from 5, red from 6, fading out
--           after a shift; a big speed, the gear on a pill.
--   BLADE   49 fine bars that turn gold then red together; the speed in the
--           middle, KM/H and the gear either side.
-- They took the ids "bars" and "glow"; the flat BARS and GLOW above are
-- "bars_flat" and "glow_flat" (FLAT BARS, FLAT GLOW).
--
-- Picked in Settings' SPEEDOMETER row on a PC, or cycled with N while
-- driving (HudLab), or a click on the dial: the LocalPlayer attribute
-- PcDial, one of the ids in `list`.
--
-- The layout rules every dial keeps, so nothing touches (the faults of the
-- first round: CORNER's speed sat on the ring, CREAM's window spilt over,
-- TACH's gear sat in the needle's path):
--   * From the rim in: the marks, a gap, the numerals, a gap, the needle's
--     tip. The needle never reaches the numerals. (The rendered four are
--     drawn as real gauges are: a tapered needle whose fine tip reaches
--     the minor ticks, passing over the numerals as it turns.)
--   * The needle turns only through the upper 270 degrees, so the gear
--     sits on the hub (the needle starts under it) and the speed sits in
--     the open foot, inside the 90 degrees the needle never enters.
--   * The scale runs 270 degrees, 0 at the lower left to 7 thousand at the
--     lower right, red from 6 (SunsetSpeedos' scale, so both read alike).
-- The five flat ones are drawn with frames and strokes. Sizes are a
-- 620-high screen's pixels; a UIScale grows them with the screen, and
-- shrinks them when a narrow window would push the dial toward the key
-- guide (see `fit` in build).
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CarConfig = require(Shared:WaitForChild("CarConfig"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local SunsetSpeedos = require(HudLab:WaitForChild("SunsetSpeedos"))

local PcDials = {}

PcDials.ATTRIBUTE = "PcDial"

-- The screen height the pixel sizes below are drawn for; the dial scales
-- with the screen from there, within SCALE_MIN..SCALE_MAX.
local REF_H = 620
local SCALE_MIN = 0.85
local SCALE_MAX = 2.2

local SIZE = 176 -- the dial's diameter: a third of a 620-high screen less a little, clear of the score
-- Its edge in from the screen's right and bottom, in screen px whatever the
-- dial's scale: the key guide's on the left (KeyGuide EDGE_X, EDGE_Y) and
-- the tiles' faces' (TopBar), so the HUD's corners keep one margin. (It was
-- 26 and 22 dial px: 24 and 20 on a 510-high window against the guide's 24
-- and 28 and the tiles' 16.)
local EDGE = 16
-- The share of the window's width the dial (with its margin) may take. The
-- key guide's row ends by 60% of the width (KeyGuide), so a dial within the
-- right 38% leaves a gap on any window: a tall, narrow one shrinks the dial
-- rather than running it into the keys.
local WIDTH_SHARE = 0.38

local FROM = -135 -- the scale's start, degrees from straight up (lower left)
local SWEEP = 270 -- its length: lower left round the top to lower right
local TOP = 7000 -- the scale's end, rpm (the engine stops at 6,800)
local RED = 6000 -- red from here
-- 1/s the needle closes on the revs: an exponential ease (about half the
-- way in one frame at 30 fps), so a shift's drop reads as a swing, not a
-- jump, and never overshoots the way a spring would.
local EASE = 20

local SHIFT_RPM = CarConfig.drivetrain.upshiftRpm
local HEAT_SPAN = 900 -- rpm before the shift over which the gear warms to red

local CREAM = Theme.color.text
local GOLD = Theme.color.gold
local ORANGE = Theme.color.accent
local INK = Theme.color.ink
local BLOCK = Theme.color.block
local RED_C = Color3.fromHex("#FF4A3D") -- the HUD's red (SunsetSpeedos')
local BLACK = Color3.fromHex("#0B0810")
local PAPER = Color3.fromHex("#F2E6D0") -- CREAM's face

local NUM = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Italic)
local NUM_UP = Font.new("rbxasset://fonts/families/RobotoCondensed.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)

export type Update = (v: any, dt: number, sliding: boolean?) -> ()
export type Draw = (rpm: number, v: any, dt: number) -> ()
-- `box`: the dial's size when it is not the round ones' SIZE square;
-- `flush`: it sits in the screen's very corner, no margin.
export type Dial = { id: string, name: string, build: (face: Frame, r: number) -> Draw, box: Vector2?, flush: boolean? }

------------------------------------------------------------------------
-- Drawing helpers. Everything sits in a square `face` of side 2r whose
-- middle is the dial's centre; distances are from that centre.
------------------------------------------------------------------------
local function gearWord(gear: number): string
	return if gear == -1 then "R" elseif gear == 0 then "N" else tostring(gear)
end

local function angleOf(rpm: number): number
	return FROM + SWEEP * math.clamp(rpm / TOP, 0, 1)
end

-- 0 until HEAT_SPAN below the shift, 1 at it.
local function heatOf(rpm: number): number
	return math.clamp((rpm - (SHIFT_RPM - HEAT_SPAN)) / HEAT_SPAN, 0, 1)
end

-- `from`, to gold, to `hot`.
local function warm(h: number, from: Color3, hot: Color3): Color3
	return if h < 0.5 then from:Lerp(GOLD, h * 2) else GOLD:Lerp(hot, h * 2 - 1)
end

local function at(r: number, deg: number, dist: number): UDim2
	local a = math.rad(deg)
	return UDim2.fromOffset(r + dist * math.sin(a), r - dist * math.cos(a))
end

local function disc(parent: Instance, name: string, d: number, color: Color3, alpha: number): Frame
	local f = W.frame(parent, name, color, alpha)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(d, d)
	W.corner(f, UDim.new(0.5, 0))
	return f
end

-- A mark: a bar from `inner` to `outer`, `wide` across, pointing out from
-- the centre at `deg`.
local function mark(parent: Instance, r: number, deg: number, inner: number, outer: number, wide: number, color: Color3, alpha: number): Frame
	local f = W.frame(parent, "Mark", color, alpha)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(wide, outer - inner)
	f.Position = at(r, deg, (inner + outer) / 2)
	f.Rotation = deg
	return f
end

local function text(parent: Instance, name: string, s: string, size: number, color: Color3, font: Font?): TextLabel
	local t = W.text(parent, name, s, font or NUM, color)
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.TextScaled = false
	t.TextSize = size
	t.Size = UDim2.fromOffset(size * 3, size * 1.2)
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.TextYAlignment = Enum.TextYAlignment.Center
	return t
end

-- The thousands, upright, centred on the circle of radius `dist`.
local function numerals(parent: Instance, r: number, dist: number, size: number, color: Color3, redColor: Color3)
	for i = 0, TOP // 1000 do
		local n = text(parent, "N" .. i, tostring(i), size, if i * 1000 >= RED then redColor else color, NUM_UP)
		n.Position = at(r, angleOf(i * 1000), dist)
	end
end

-- The ticks: a long one at each thousand, a short one between, both ending
-- at `outer`.
local function ticks(parent: Instance, r: number, outer: number, long: number, short: number, color: Color3, redColor: Color3)
	for i = 0, TOP // 500 do
		local rpm = i * 500
		local major = i % 2 == 0
		local c = if rpm >= RED then redColor else color
		mark(parent, r, angleOf(rpm), outer - (if major then long else short), outer, if major then 3 else 2, c, if major then 0 else 0.3)
	end
end

-- A needle from the centre to `tip`; the hub drawn over it hides its root.
-- Returns the frame that turns.
local function needle(parent: Instance, r: number, tip: number, wide: number, color: Color3): Frame
	local arm = W.frame(parent, "Needle")
	arm.AnchorPoint = Vector2.new(0.5, 0.5)
	arm.Size = UDim2.fromOffset(2 * r, 2 * r)
	arm.Position = UDim2.fromOffset(r, r)
	arm.ZIndex = 4
	local bar = W.frame(arm, "Bar", color, 0)
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Size = UDim2.fromOffset(wide, tip)
	bar.Position = UDim2.fromOffset(r, r)
	bar.ZIndex = 4
	W.corner(bar, UDim.new(0, math.ceil(wide / 2)))
	return arm
end

-- The hub: a disc over the needle's root with the gear in it.
local function hub(parent: Instance, r: number, d: number, fill: Color3, size: number, ink: Color3): (Frame, TextLabel)
	local h = disc(parent, "Hub", d, fill, 0)
	h.Position = UDim2.fromOffset(r, r)
	h.ZIndex = 5
	local g = text(h, "Gear", "1", size, ink, NUM_UP)
	g.Position = UDim2.fromScale(0.5, 0.5)
	g.ZIndex = 6
	return h, g
end

local function kmh(v: any): string
	return tostring(math.clamp(math.floor((tonumber(v.speed) or 0) + 0.5), 0, 999))
end

-- Marks lit up to the revs, written only when one changes.
type Lamp = { f: Frame, rpm: number, lit: boolean? }
local function light(lamps: { Lamp }, rpm: number, paint: (l: Lamp, lit: boolean) -> ())
	for _, l in lamps do
		local lit = l.rpm <= rpm
		if l.lit ~= lit then
			l.lit = lit
			paint(l, lit)
		end
	end
end

------------------------------------------------------------------------
-- The five dials. Radii are listed rim inward; r is 88.
------------------------------------------------------------------------

-- TACH: ticks 70-82, numerals at 57 (17 px), needle to 45, hub 32 across
-- with the gear, the speed 34 px at 44 below the centre, KM/H at 65.
local function tach(face: Frame, r: number): Draw
	local body = disc(face, "Face", 2 * r, BLOCK, 0.12)
	body.Position = UDim2.fromOffset(r, r)
	W.stroke(body, CREAM, 2, 0.35)
	ticks(face, r, r - 6, 12, 6, CREAM, RED_C)
	numerals(face, r, r - 31, 17, CREAM, RED_C)
	local arm = needle(face, r, r - 43, 3, RED_C)
	local h, gear = hub(face, r, 32, CREAM, 20, INK)
	local speed = text(face, "Speed", "0", 34, CREAM)
	speed.Position = UDim2.fromOffset(r, r + 44)
	local unit = text(face, "Unit", "KM/H", 10, GOLD, NUM_UP)
	unit.Position = UDim2.fromOffset(r, r + 65)
	return function(rpm: number, v: any)
		arm.Rotation = angleOf(rpm)
		speed.Text = kmh(v)
		gear.Text = gearWord(v.gear or 1)
		h.BackgroundColor3 = warm(heatOf(rpm), CREAM, RED_C)
	end
end

-- CORNER: no needle. Marks 76-84 (72-84 at a thousand), numerals at 61
-- (14 px), the gear ring 40 across at the centre, the speed 40 px at 42
-- below it and KM/H at 65 under the speed, as TACH's (the first cut had
-- KM/H over the figure and the figure down at the rim).
local function corner(face: Frame, r: number): Draw
	-- A dark face, lighter than TACH's, so the marks read over bright sand.
	local body = disc(face, "Face", 2 * r, BLOCK, 0.3)
	body.Position = UDim2.fromOffset(r, r)
	local lamps: { Lamp } = {}
	local n = 56 -- eight to a thousand: 4.7 px between marks at 2 px wide
	for i = 0, n do
		local rpm = TOP * i / n
		local major = i % 8 == 0
		local f = mark(face, r, angleOf(rpm), if major then r - 16 else r - 12, r - 4, if major then 3 else 2, CREAM, 0.7)
		table.insert(lamps, { f = f, rpm = rpm })
	end
	numerals(face, r, r - 27, 14, CREAM, RED_C)
	local ringF = disc(face, "GearRing", 40, BLOCK, 0.2)
	ringF.Position = UDim2.fromOffset(r, r)
	W.stroke(ringF, CREAM, 2, 0.3)
	local gear = text(face, "Gear", "1", 28, CREAM, NUM_UP)
	gear.Position = UDim2.fromOffset(r, r)
	gear.ZIndex = 2
	local unit = text(face, "Unit", "KM/H", 9, GOLD, NUM_UP)
	unit.Position = UDim2.fromOffset(r, r + 65)
	local speed = text(face, "Speed", "0", 40, CREAM)
	speed.Position = UDim2.fromOffset(r, r + 42)
	return function(rpm: number, v: any)
		light(lamps, rpm, function(l: Lamp, lit: boolean)
			l.f.BackgroundColor3 = if l.rpm >= RED then RED_C elseif lit then GOLD else CREAM
			l.f.BackgroundTransparency = if lit then 0 else 0.7
		end)
		speed.Text = kmh(v)
		gear.Text = gearWord(v.gear or 1)
		gear.TextColor3 = warm(heatOf(rpm), CREAM, RED_C)
	end
end

-- CREAM: bezel to 88, paper face 83, ticks 69-79, numerals at 57 (16 px),
-- needle to 45, ink hub 30 across, the speed window 48 x 24 at 43 below the
-- centre, KM/H at 62: as clear of the bezel as the numerals are (it sat on
-- the bezel at 74).
local function cream(face: Frame, r: number): Draw
	local bezel = disc(face, "Bezel", 2 * r, BLACK, 0.05)
	bezel.Position = UDim2.fromOffset(r, r)
	W.stroke(bezel, GOLD, 1, 0.4)
	local body = disc(face, "Face", 2 * r - 10, PAPER, 0)
	body.Position = UDim2.fromOffset(r, r)
	ticks(face, r, r - 9, 10, 5, INK, RED_C)
	numerals(face, r, r - 31, 16, INK, RED_C)
	local arm = needle(face, r, r - 43, 3, RED_C)
	local _, gear = hub(face, r, 30, INK, 18, PAPER)
	local win = W.frame(face, "Window", BLACK, 0)
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Size = UDim2.fromOffset(48, 24)
	win.Position = UDim2.fromOffset(r, r + 43)
	W.corner(win, UDim.new(0, 4))
	local speed = text(win, "Speed", "0", 22, PAPER)
	speed.Position = UDim2.fromScale(0.5, 0.5)
	local unit = text(face, "Unit", "KM/H", 9, INK, NUM_UP)
	unit.Position = UDim2.fromOffset(r, r + 62)
	return function(rpm: number, v: any)
		arm.Rotation = angleOf(rpm)
		speed.Text = kmh(v)
		gear.Text = gearWord(v.gear or 1)
		-- On the paper face the hub stays dark and its figure warms.
		gear.TextColor3 = warm(heatOf(rpm), PAPER, RED_C)
	end
end

-- BARS: 28 bars 66-82 (four to a thousand, 7 wide: 4.6 px apart at their
-- feet), numerals at 54 (13 px), the speed 44 px at the centre, KM/H at 25,
-- the gear block 22 across at 50.
local function bars(face: Frame, r: number): Draw
	local body = disc(face, "Face", 2 * r, BLOCK, 0.15)
	body.Position = UDim2.fromOffset(r, r)
	local lamps: { Lamp } = {}
	local n = 28
	for i = 0, n - 1 do
		local rpm = TOP * (i + 0.5) / n
		local f = mark(face, r, angleOf(rpm), r - 22, r - 6, 7, CREAM, 0.82)
		W.corner(f, UDim.new(0, 2))
		table.insert(lamps, { f = f, rpm = rpm })
	end
	numerals(face, r, r - 34, 13, CREAM, RED_C)
	local speed = text(face, "Speed", "0", 44, CREAM)
	speed.Position = UDim2.fromOffset(r, r)
	local unit = text(face, "Unit", "KM/H", 10, GOLD, NUM_UP)
	unit.Position = UDim2.fromOffset(r, r + 25)
	local block = W.frame(face, "GearBlock", CREAM, 0)
	block.AnchorPoint = Vector2.new(0.5, 0.5)
	block.Size = UDim2.fromOffset(22, 22)
	block.Position = UDim2.fromOffset(r, r + 50)
	W.corner(block, UDim.new(0, 4))
	local gear = text(block, "Gear", "1", 16, INK, NUM_UP)
	gear.Position = UDim2.fromScale(0.5, 0.5)
	return function(rpm: number, v: any)
		light(lamps, rpm, function(l: Lamp, lit: boolean)
			l.f.BackgroundColor3 = if l.rpm >= RED then RED_C elseif l.rpm >= SHIFT_RPM - 1200 then GOLD else CREAM
			l.f.BackgroundTransparency = if lit then 0 else 0.82
		end)
		speed.Text = kmh(v)
		gear.Text = gearWord(v.gear or 1)
		block.BackgroundColor3 = warm(heatOf(rpm), CREAM, RED_C)
	end
end

-- GLOW: TACH's layout lit in orange. Its red is deeper than the HUD's and
-- used for every red part (the first round's gear warmed to the HUD's red
-- while the marks used the deep one, and beside the orange that red read
-- as the same colour).
local GLOW_RED = Color3.fromHex("#E0262B")
local function glow(face: Frame, r: number): Draw
	local body = disc(face, "Face", 2 * r, BLACK, 0.08)
	body.Position = UDim2.fromOffset(r, r)
	W.stroke(body, ORANGE, 2, 0.55)
	ticks(face, r, r - 6, 12, 6, ORANGE, GLOW_RED)
	numerals(face, r, r - 31, 17, ORANGE, GLOW_RED)
	local arm = needle(face, r, r - 43, 3, ORANGE)
	local h, gear = hub(face, r, 32, BLACK, 20, ORANGE)
	W.stroke(h, ORANGE, 2, 0)
	local speed = text(face, "Speed", "0", 34, CREAM)
	speed.Position = UDim2.fromOffset(r, r + 44)
	local unit = text(face, "Unit", "KM/H", 10, ORANGE, NUM_UP)
	unit.Position = UDim2.fromOffset(r, r + 65)
	return function(rpm: number, v: any)
		arm.Rotation = angleOf(rpm)
		speed.Text = kmh(v)
		gear.Text = gearWord(v.gear or 1)
		gear.TextColor3 = warm(heatOf(rpm), ORANGE, GLOW_RED)
	end
end

------------------------------------------------------------------------
-- The rendered dials. Their art is 768 px square (art/hud/pcdials/make.py),
-- the dial's rim at ART_RIM from the middle, so the image is drawn
-- ART_HALF / ART_RIM times the dial's size and the rim lands on the dial's
-- edge (the rest is the drop shadow and the lamp). Every layout number
-- below is px of that art, as make.py's LAYOUT; k turns it into the dial's.
------------------------------------------------------------------------
local ART_HALF = 384
local ART_RIM = 360
local ART_WIN_Y = 222 -- the speed window's centre below the middle (make.py WIN)
local ART_SPEED = 96 -- the speed figure: 85% of the window's 112 px height
local ART_GEAR = 80 -- the gear figure on the cap (CAP_R 64: 128 across)
-- The needle's shadow is cast down and right whichever way the needle
-- points, so it is a separate image offset by this much (dial px).
local SHADOW_OFFSET = Vector2.new(1.5, 2.5)
-- The shift lamp lights this far under the upshift, so it is lit as the
-- shift comes, not after.
local LAMP_LEAD = 200

local SHADOW_ART = "rbxassetid://125249431488262" -- pcdial_needle_shadow
local LAMP_ART = "rbxassetid://122012890320729" -- pcdial_lamp_on: the lit lens over the housing

type Art = {
	face: string, -- bezel, face, print, the window and the lamp's housing
	needle: string, -- pointing straight up from the middle
	top: string, -- the cover glass and the centre cap
	lamp: boolean, -- the face has a shift lamp's housing
	speed: Color3, -- the speed figure
	gear: Color3, -- the gear figure on the dark cap, warming toward the shift
}

local function image(parent: Instance, name: string, id: string, size: number, z: number): ImageLabel
	local im = Instance.new("ImageLabel")
	im.Name = name
	im.Image = id
	im.BackgroundTransparency = 1
	im.BorderSizePixel = 0
	im.AnchorPoint = Vector2.new(0.5, 0.5)
	im.Size = UDim2.fromOffset(size, size)
	im.ZIndex = z
	im.Parent = parent
	return im
end

local function rendered(art: Art): (face: Frame, r: number) -> Draw
	return function(face: Frame, r: number): Draw
		local k = r / ART_RIM
		local side = 2 * ART_HALF * k
		local centre = UDim2.fromOffset(r, r)
		local base = image(face, "Art", art.face, side, 1)
		base.Position = centre
		local lamp: ImageLabel? = nil
		if art.lamp then
			local l = image(face, "Lamp", LAMP_ART, side, 2)
			l.Position = centre
			l.ImageTransparency = 1
			lamp = l
		end
		local shadow = image(face, "NeedleShadow", SHADOW_ART, side, 3)
		shadow.Position = UDim2.fromOffset(r + SHADOW_OFFSET.X, r + SHADOW_OFFSET.Y)
		local arm = image(face, "Needle", art.needle, side, 4)
		arm.Position = centre
		local top = image(face, "Glass", art.top, side, 5)
		top.Position = centre
		local speed = text(face, "Speed", "0", math.round(ART_SPEED * k), art.speed)
		speed.Position = UDim2.fromOffset(r, r + ART_WIN_Y * k)
		speed.ZIndex = 6
		local gear = text(face, "Gear", "1", math.round(ART_GEAR * k), art.gear, NUM_UP)
		gear.Position = centre
		gear.ZIndex = 6
		-- Fetch the art at once, so a switch is not blank for a frame or two.
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, { base, arm, top, shadow })
		end)
		local lit: boolean? = nil
		return function(rpm: number, v: any)
			local a = angleOf(rpm)
			arm.Rotation = a
			shadow.Rotation = a
			speed.Text = kmh(v)
			gear.Text = gearWord(v.gear or 1)
			gear.TextColor3 = warm(heatOf(rpm), art.gear, RED_C)
			if lamp then
				local on = rpm >= SHIFT_RPM - LAMP_LEAD
				if on ~= lit then
					lit = on
					lamp.ImageTransparency = if on then 0 else 1
				end
			end
		end
	end
end

local street = rendered({
	face = "rbxassetid://124504770873129",
	needle = "rbxassetid://83455923634154",
	top = "rbxassetid://89485371416218",
	lamp = true,
	speed = CREAM,
	gear = CREAM,
})
local dusk = rendered({
	face = "rbxassetid://102978576741180",
	needle = "rbxassetid://126010914540090",
	top = "rbxassetid://98125069038506",
	lamp = false,
	speed = CREAM,
	gear = GOLD,
})
local carbon = rendered({
	face = "rbxassetid://72155935613956",
	needle = "rbxassetid://119335416710391",
	top = "rbxassetid://73369831885508",
	lamp = true,
	speed = CREAM,
	gear = CREAM,
})
local sand = rendered({
	face = "rbxassetid://119727952873227",
	needle = "rbxassetid://116812435877337",
	top = "rbxassetid://98515521160618",
	lamp = false,
	speed = CREAM,
	gear = CREAM,
})

------------------------------------------------------------------------
-- The full five: the phone's half dials RING, GLOW, ARCH, BARS and BLADE
-- (SunsetSpeedos, as polished 2026-12-08) drawn round. The owner,
-- 2026-12-16: "basically recreate variants of the same quality of the
-- 'afters' in this artifact but for a full dial". Each keeps its half
-- dial's behaviour, through SunsetSpeedos.parts: the gear rolls up or down
-- to the next number, flashes and kicks, and heats from its own colour to
-- gold to red; the ring, red zone, lamps or bars heat with it; the needle
-- trembles on the limiter. Their faces are tools/concepts/full_dials.py
-- (one 768 px square per piece, the dial's whole side), the numerals,
-- speed and gear live text. Everything is red by FULL_SHIFT_AT, where the
-- rendered dials' lamp lights.
--
-- Layout, dial px from the centre (r 88): the arc and its marks round the
-- rim, the numerals inside them, the speed in the middle, and KM/H with the
-- gear as a pair in the open foot under it (BLADE: either side of the
-- speed), between the 0 and the 7.
------------------------------------------------------------------------
local Parts = SunsetSpeedos.parts
local FULL_RED = Parts.red -- the half dials' own red and gold, so both sets match
local FULL_SHIFT_AT = SHIFT_RPM - LAMP_LEAD -- all red here: the shift light, as the rendered dials' lamp
-- ARCH's seven lamps over the top: their circle, size and spacing (dial px,
-- degrees). 9 degrees leaves 3.6 px between their outlines; 80 keeps them
-- 4 px off the arc (outer edge 71.5) and inside the dial's square.
local LAMP_AT, LAMP_D, LAMP_STEP = 80, 6.5, 9
local FZ = { face = 1, live = 2, numerals = 3, read = 4 } -- the gear is 5 and 6 (SunsetSpeedos)

type FullSpec = {
	face: string, -- the art under it all
	sweep: { a: string, b: string }?, -- RING's fill, in two pieces (full_dials.py)
	redLit: string?, -- GLOW's red zone lit, faded in toward the shift
	radius: number, -- the arc's radius, dial px: the art's R
	font: Font,
	outline: boolean?, -- ARCH: heavy outlines, nothing behind it
	numeralsAt: number?, -- the numerals' radius, a share of the arc's
	numeralSize: number?,
	needle: { art: string, from: number, to: number, aspect: number }?, -- shares of the arc's radius
	lamps: boolean?,
	bars: { count: number, from: number, width: number, flush: boolean }?,
	speedSize: number,
	speedY: number, -- px below the centre
	unitSize: number,
	rowY: number, -- KM/H and the gear, px below the centre
	gearSize: number,
	gearKind: "slant" | "pill" | "text",
	gearColor: Color3,
	wings: number?, -- BLADE: KM/H and the gear this far (px) either side of the centre
}

local function fullDial(spec: FullSpec): (face: Frame, r: number) -> Draw
	return function(face: Frame, r: number): Draw
		local R = spec.radius
		local thick = if spec.outline then 2 else 1 -- outlines: ARCH's stand on the road
		local function art(name: string, id: string, z: number): ImageLabel
			local i = image(face, name, id, 2 * r, z)
			i.Position = UDim2.fromOffset(r, r)
			return i
		end
		local base = art("Face", spec.face, FZ.face)
		local preload: { Instance } = { base }

		-- RING's fill: two pieces, each cut at the revs by a turning
		-- gradient (a half-plane through the centre), so it is one smooth
		-- arc. A runs to 45 degrees past the top, B from 43 to the end.
		local sweepA: ImageLabel? = nil
		local sweepB: ImageLabel? = nil
		local cutA, cutB = Instance.new("UIGradient"), Instance.new("UIGradient")
		if spec.sweep then
			local keys = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.498, 0),
				NumberSequenceKeypoint.new(0.502, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			local a, b = art("SweepA", spec.sweep.a, FZ.live), art("SweepB", spec.sweep.b, FZ.live)
			cutA.Transparency, cutB.Transparency = keys, keys
			cutA.Parent, cutB.Parent = a, b
			sweepA, sweepB = a, b
			table.insert(preload, a)
			table.insert(preload, b)
		end

		local redLit: ImageLabel? = nil
		if spec.redLit then
			local l = art("RedLit", spec.redLit, FZ.face)
			l.ImageTransparency = 1
			redLit = l
			table.insert(preload, l)
		end

		local bars: { { image: ImageLabel, level: number, red: boolean, warm: boolean } } = {}
		if spec.bars then
			local mid = R * (spec.bars.from + 1) / 2
			local pitch = mid * math.rad(SWEEP) / spec.bars.count
			for i = 1, spec.bars.count do
				local b = Instance.new("ImageLabel")
				b.Name = "Bar" .. i
				b.Image = Parts.art.bar
				b.BackgroundTransparency = 1
				b.BorderSizePixel = 0
				b.ScaleType = Enum.ScaleType.Stretch
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Rotation = FROM + SWEEP * (i - 0.5) / spec.bars.count
				b.Size = UDim2.fromOffset(pitch * spec.bars.width / Parts.barFill.X, R * (1 - spec.bars.from) / Parts.barFill.Y)
				b.Position = at(r, b.Rotation, mid)
				b.ImageTransparency = 1
				b.ZIndex = FZ.live
				b.Parent = face
				local starts = TOP * (i - 1) / spec.bars.count
				bars[i] = { image = b, level = -1, red = starts >= RED - 1, warm = starts >= Parts.K.heatFrom - 1 }
			end
		end

		-- A zero-size pivot at the centre: turning it turns the needle.
		local pivot = W.frame(face, "Pivot")
		pivot.Position = UDim2.fromOffset(r, r)
		pivot.Size = UDim2.fromOffset(0, 0)
		pivot.ZIndex = FZ.live
		if spec.needle then
			local len = R * (spec.needle.to - spec.needle.from)
			local n = Instance.new("ImageLabel")
			n.Name = "Needle"
			n.Image = spec.needle.art
			n.BackgroundTransparency = 1
			n.BorderSizePixel = 0
			n.ScaleType = Enum.ScaleType.Stretch
			n.AnchorPoint = Vector2.new(0.5, 1)
			n.Size = UDim2.fromOffset(len * spec.needle.aspect, len)
			n.Position = UDim2.fromOffset(0, -R * spec.needle.from)
			n.ZIndex = FZ.live
			n.Parent = pivot
			table.insert(preload, n)
		end

		if spec.numeralsAt then
			local size = spec.numeralSize or 13
			for i = 0, TOP // 1000 do
				local t = Parts.text(face, "N" .. i, spec.font, if i * 1000 >= RED then FULL_RED:Lerp(Color3.new(1, 1, 1), 0.16) else CREAM, FZ.numerals)
				t.Text = tostring(i)
				t.TextSize = size
				t.Size = UDim2.fromOffset(math.ceil(size * 1.4), size)
				t.Position = at(r, angleOf(i * 1000), R * spec.numeralsAt)
				local s = Parts.outline(t, if spec.outline then 0.08 else 0.35)
				s.Thickness = thick
			end
		end

		-- ARCH's lamps: pairs light from the outside in, the middle one at
		-- the shift, all red there.
		local lamps: { { frame: Frame, stage: number } } = {}
		if spec.lamps then
			for i = -3, 3 do
				local l = disc(face, "Lamp" .. i, LAMP_D, Theme.color.ground, 0.3)
				l.Position = at(r, i * LAMP_STEP, LAMP_AT)
				l.ZIndex = FZ.live
				W.stroke(l, Theme.color.ground, 1.2, 0.15)
				table.insert(lamps, { frame = l, stage = 3 - math.abs(i) })
			end
		end

		local speed = Parts.text(face, "Speed", spec.font, Color3.new(1, 1, 1), FZ.read)
		speed.TextSize = spec.speedSize
		speed.Size = UDim2.fromOffset(2 * r, spec.speedSize)
		speed.Position = UDim2.fromOffset(r, r + spec.speedY)
		Parts.outline(speed, if spec.outline then 0.08 else 0.4).Thickness = if spec.outline then 3 else 1.5

		local unit = Parts.text(face, "Unit", Parts.fontUp, CREAM, FZ.read)
		unit.Text = "KM/H"
		unit.TextSize = spec.unitSize
		unit.TextTransparency = if spec.outline then 0 else 0.18
		Parts.outline(unit, if spec.outline then 0.08 else 0.5).Thickness = thick
		local uw = math.ceil(spec.unitSize * 2.15)
		unit.Size = UDim2.fromOffset(uw, spec.unitSize)

		local holder = W.frame(face, "GearHolder")
		holder.AnchorPoint = Vector2.new(0.5, 0.5)
		holder.ZIndex = 5
		local gear = Parts.gear(holder, spec)
		gear.fit(spec.gearSize)
		local gw = holder.Size.X.Offset
		local y = r + spec.rowY
		if spec.wings then
			unit.Position = UDim2.fromOffset(r - spec.wings, y)
			holder.Position = UDim2.fromOffset(r + spec.wings, y)
		else
			-- KM/H and the gear, centred under the speed as a pair.
			local gap = 5
			local x = r - (uw + gap + gw) / 2
			unit.Position = UDim2.fromOffset(x + uw / 2, y)
			holder.Position = UDim2.fromOffset(x + uw + gap + gw / 2, y)
		end

		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, preload)
		end)

		local shownSpeed = -1
		return function(rpm: number, v: any, dt: number)
			-- On the limiter the needle trembles; nothing blinks, since a held
			-- drift sits there for seconds.
			local shown = rpm
			if (tonumber(v.rpm) or 0) >= Parts.limitRpm - 40 then
				shown -= TOP * Parts.K.limitShake * (0.5 + 0.5 * math.sin(os.clock() * 2 * math.pi * Parts.K.limitHz))
			end
			local f = math.clamp(shown / TOP, 0, 1)
			local warmth = Parts.ramp(shown, Parts.K.heatFrom, FULL_SHIFT_AT)
			local hot = Parts.ramp(shown, Parts.K.hotFrom, FULL_SHIFT_AT)
			local deg = FROM + SWEEP * f
			pivot.Rotation = deg
			if sweepA and sweepB then
				-- A shows [deg - 180, deg]; held at 45 past that, B takes over.
				cutA.Rotation = math.min(deg, 45)
				cutB.Rotation = deg
				sweepB.Visible = deg > 43
				local c = Parts.heat(warmth)
				sweepA.ImageColor3, sweepB.ImageColor3 = c, c
				sweepA.Visible = f > 0.002
			end
			if redLit then
				redLit.ImageTransparency = 1 - hot
			end
			if spec.bars then
				for i, b in bars do
					local want = math.clamp(f * spec.bars.count - (i - 1), 0, 1)
					b.level = if want >= b.level then want else math.max(want, b.level - Parts.K.barFall * dt)
					local lit = if spec.bars.flush then Parts.heat(warmth) elseif b.red then FULL_RED elseif b.warm then Parts.gold else CREAM
					local off = if b.red then FULL_RED else CREAM
					b.image.ImageColor3 = off:Lerp(lit, b.level)
					b.image.ImageTransparency = (if b.red then 0.62 else 0.8) * (1 - b.level)
				end
			end
			for _, l in lamps do
				local from = Parts.K.lampsFrom + (FULL_SHIFT_AT - Parts.K.lampsFrom) * l.stage / 3
				local on = shown >= from
				l.frame.BackgroundTransparency = if on then 0 else 0.3
				l.frame.BackgroundColor3 = if not on then Theme.color.ground elseif hot >= 1 then FULL_RED elseif l.stage >= 2 then ORANGE else Parts.gold
			end
			local k = math.clamp(math.floor((tonumber(v.speed) or 0) + 0.5), 0, 999)
			if k ~= shownSpeed then
				shownSpeed = k
				speed.Text = tostring(k)
			end
			gear.set(v.gear or 1)
			gear.step(dt, hot)
		end
	end
end

local FULL_ART = {
	ring = "rbxassetid://73709575906232", -- full_ring_face: glass, track, marks
	ringA = "rbxassetid://79399408585655",
	ringB = "rbxassetid://108729440823822",
	glow = "rbxassetid://128722805300298",
	glowRed = "rbxassetid://77112341082993",
	arch = "rbxassetid://115588681595801",
	bars = "rbxassetid://82350094169384",
	blade = "rbxassetid://112555902338109",
}

-- Sizes: each speed is 0.45 of its arc's radius and the numerals 13 px, the
-- half dials' proportions; the KM/H and gear row sits in the open foot, 3 px
-- or more clear of the 0 and the 7 (measured from TextBounds at 1024 x 603).
-- RING: the fill heats cream, gold, red; a white dart rides the track.
local ringFull = fullDial({
	face = FULL_ART.ring,
	sweep = { a = FULL_ART.ringA, b = FULL_ART.ringB },
	radius = 80,
	font = Parts.fontLean,
	numeralsAt = 0.675, -- 3 px clear of the marks inside the track (0.725 as the half dial touched them)
	numeralSize = 13,
	needle = { art = Parts.art.dart, from = 0.85, to = 1.06, aspect = 0.48 },
	speedSize = 36,
	speedY = 2,
	unitSize = 10,
	rowY = 42,
	gearSize = 19,
	gearKind = "slant",
	gearColor = CREAM,
})

-- GLOW: the glowing needle starts half way out and passes behind the
-- numerals; the red zone lights toward the shift.
local glowFull = fullDial({
	face = FULL_ART.glow,
	redLit = FULL_ART.glowRed,
	radius = 80,
	font = Parts.fontUp,
	numeralsAt = 0.685, -- 3 px clear of the long marks (0.70 as the half dial: 2.4)
	numeralSize = 13,
	needle = { art = Parts.art.glowNeedle, from = 0.5, to = 0.965, aspect = 0.42 },
	speedSize = 36,
	speedY = 2,
	unitSize = 10,
	rowY = 42,
	gearSize = 23,
	gearKind = "text",
	gearColor = Color3.fromHex("#FF8A4C"),
})

-- ARCH: nothing behind it, outlined marks, the seven lamps over the top;
-- its arc is 70, smaller than the others' 80, to make room for them.
local archFull = fullDial({
	face = FULL_ART.arch,
	radius = 70,
	font = Parts.fontLean,
	outline = true,
	numeralsAt = 0.675, -- 3 px clear of the outlined marks (0.735 as the half dial overlapped them)
	numeralSize = 12,
	needle = { art = Parts.art.dart, from = 0.80, to = 1.03, aspect = 0.5 },
	lamps = true,
	speedSize = 32,
	speedY = 2,
	unitSize = 10,
	rowY = 38,
	gearSize = 22,
	gearKind = "text",
	gearColor = Parts.gold,
})

-- BARS: five bars to a thousand, gold from 5 and red from 6, fading after
-- a shift; no numerals, so the speed is the biggest of the five.
local barsFull = fullDial({
	face = FULL_ART.bars,
	radius = 80,
	font = Parts.fontLean,
	bars = { count = 35, from = 0.85, width = 0.62, flush = false },
	speedSize = 44,
	speedY = -2,
	unitSize = 11,
	rowY = 38,
	gearSize = 20,
	gearKind = "pill",
	gearColor = Parts.gold,
})

-- BLADE: seven finer bars to a thousand that all turn together; the speed
-- dead centre with KM/H and the gear level either side; the glass fades out
-- toward the arc's tips.
local bladeFull = fullDial({
	face = FULL_ART.blade,
	radius = 82,
	font = Parts.fontLean,
	bars = { count = 49, from = 0.895, width = 0.6, flush = true },
	speedSize = 38,
	speedY = 0,
	unitSize = 11,
	rowY = 2,
	gearSize = 23,
	gearKind = "text",
	gearColor = Parts.gold,
	wings = 50,
})

------------------------------------------------------------------------
-- The open three (2026-12-17). The owner: "for the speedomoeter make way
-- better options for me to choose from as i am not a huge fan of the ones
-- we have right now for the PC layout". Every dial before was a small
-- round gauge on a dark disc with fine print round it. These have no disc
-- and no print: the speed big, the revs one thick line that fills beside
-- it, the gear on a chip. Art from tools/concepts/open_dials.py; sizes are
-- its dial px. First in the cycle, the fourteen before kept after them.
--
--   SWEEP   an open ring in seven thick pieces, one to a thousand, the
--           last red, filling in one smooth sweep that warms cream, gold,
--           red toward the shift; a white dart at its end.
--   STRIP   24 leaning bars (the menus' lean) under the speed, gold from
--           5, red from 6; the gear on the left of the row.
--   CORNER  a quarter ring round the screen's own corner (no margin), the
--           speed inside it by the corner.
------------------------------------------------------------------------
local OPEN_ART = {
	sweepBed = "rbxassetid://70953504831062",
	sweepA = "rbxassetid://139624352358520",
	sweepB = "rbxassetid://72390747439098",
	cornerBed = "rbxassetid://126413738865778",
	cornerFill = "rbxassetid://128275867329261",
	stripBed = "rbxassetid://89722107421850",
	seg = "rbxassetid://71845304375334",
}
local OPEN_Z = { bed = 1, live = 2, read = 4 }
-- A turning gradient's cut: solid one side of the picture's middle.
local OPEN_CUT = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.498, 0),
	NumberSequenceKeypoint.new(0.502, 1),
	NumberSequenceKeypoint.new(1, 1),
})

local function openImage(parent: Instance, name: string, id: string, w: number, h: number, z: number): ImageLabel
	local im = image(parent, name, id, w, z)
	im.Size = UDim2.fromOffset(w, h)
	return im
end

type OpenRead = {
	speedSize: number,
	unitSize: number,
	gearSize: number,
	gearKind: "slant" | "pill" | "text",
	gearColor: Color3,
	bare: boolean?, -- nothing behind the numbers: heavier outlines
}
type OpenParts = {
	speed: TextLabel,
	unit: TextLabel,
	gear: Frame,
	-- The revs to draw (trembling on the limiter), 0-1 of the scale, how
	-- warm and how hot; sets the speed and steps the gear.
	step: (rpm: number, v: any, dt: number) -> (number, number, number),
}

-- The speed, KM/H and the gear, unplaced: each dial sets their places.
local function openRead(face: Frame, spec: OpenRead): OpenParts
	local font = Parts.fontLean
	local speed = Parts.text(face, "Speed", font, Color3.new(1, 1, 1), OPEN_Z.read)
	speed.TextSize = spec.speedSize
	speed.Size = UDim2.fromOffset(spec.speedSize * 2.2, spec.speedSize)
	Parts.outline(speed, if spec.bare then 0.08 else 0.25).Thickness = if spec.bare then 2.5 else 2

	local unit = Parts.text(face, "Unit", Parts.fontUp, CREAM, OPEN_Z.read)
	unit.Text = "KM/H"
	unit.TextSize = spec.unitSize
	unit.Size = UDim2.fromOffset(math.ceil(spec.unitSize * 2.3), spec.unitSize)
	Parts.outline(unit, if spec.bare then 0.08 else 0.4).Thickness = if spec.bare then 2 else 1

	local holder = W.frame(face, "GearHolder")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.ZIndex = 5
	local gear = Parts.gear(holder, { gearKind = spec.gearKind, gearColor = spec.gearColor, font = font })
	gear.fit(spec.gearSize)

	local shownSpeed = -1
	return {
		speed = speed,
		unit = unit,
		gear = holder,
		step = function(rpm: number, v: any, dt: number): (number, number, number)
			local shown = rpm
			if (tonumber(v.rpm) or 0) >= Parts.limitRpm - 40 then
				shown -= TOP * Parts.K.limitShake * (0.5 + 0.5 * math.sin(os.clock() * 2 * math.pi * Parts.K.limitHz))
			end
			local k = math.clamp(math.floor((tonumber(v.speed) or 0) + 0.5), 0, 999)
			if k ~= shownSpeed then
				shownSpeed = k
				speed.Text = tostring(k)
			end
			local hot = Parts.ramp(shown, Parts.K.hotFrom, FULL_SHIFT_AT)
			gear.set(v.gear or 1)
			gear.step(dt, hot)
			return math.clamp(shown / TOP, 0, 1), Parts.ramp(shown, Parts.K.heatFrom, FULL_SHIFT_AT), hot
		end,
	}
end

-- A dart across a ring of radius R about `centre`, turned by its pivot.
local function openDart(face: Frame, centre: Vector2, R: number, from: number, to: number): Frame
	local pivot = W.frame(face, "Pivot")
	pivot.Position = UDim2.fromOffset(centre.X, centre.Y)
	pivot.Size = UDim2.fromOffset(0, 0)
	pivot.ZIndex = OPEN_Z.live + 1
	local len = R * (to - from)
	local n = openImage(pivot, "Dart", Parts.art.dart, len * 0.48, len, OPEN_Z.live + 1)
	n.ScaleType = Enum.ScaleType.Stretch
	n.AnchorPoint = Vector2.new(0.5, 1)
	n.Position = UDim2.fromOffset(0, -R * from)
	return pivot
end

local function preloadAll(list: { Instance })
	task.spawn(function()
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end)
end

local SWEEP_BOX = 196
local function sweepOpen(face: Frame, _r: number): Draw
	local c = SWEEP_BOX / 2
	local R = 90 -- the ring's outer edge (open_dials.py)
	local bed = openImage(face, "Bed", OPEN_ART.sweepBed, SWEEP_BOX, SWEEP_BOX, OPEN_Z.bed)
	local a = openImage(face, "SweepA", OPEN_ART.sweepA, SWEEP_BOX, SWEEP_BOX, OPEN_Z.live)
	local b = openImage(face, "SweepB", OPEN_ART.sweepB, SWEEP_BOX, SWEEP_BOX, OPEN_Z.live)
	local cutA, cutB = Instance.new("UIGradient"), Instance.new("UIGradient")
	for _, im in { bed, a, b } do
		im.Position = UDim2.fromOffset(c, c)
	end
	cutA.Transparency, cutB.Transparency = OPEN_CUT, OPEN_CUT
	cutA.Parent, cutB.Parent = a, b
	local pivot = openDart(face, Vector2.new(c, c), R, 0.84, 1.05)

	local read = openRead(face, { speedSize = 60, unitSize = 12, gearSize = 24, gearKind = "slant", gearColor = CREAM })
	read.speed.Position = UDim2.fromOffset(c, c - 6)
	read.unit.Position = UDim2.fromOffset(c, c + 29)
	read.gear.Position = UDim2.fromOffset(c, c + 58) -- between the ring's two ends (they stop 64 under the middle)
	preloadAll({ bed, a, b })

	return function(rpm: number, v: any, dt: number)
		local f, warmth = read.step(rpm, v, dt)
		local deg = FROM + SWEEP * f
		pivot.Rotation = deg
		-- A shows [deg - 180, deg]; held at 45 past the top, B takes over.
		cutA.Rotation = math.min(deg, 45)
		cutB.Rotation = deg
		a.Visible = f > 0.002
		b.Visible = deg > 43
		local color = Parts.heat(warmth)
		a.ImageColor3, b.ImageColor3 = color, color
	end
end

-- STRIP's bars, as open_dials.py lays them.
local STRIP_W, STRIP_H = 198, 88
local STRIP_BARS, STRIP_PITCH, STRIP_FIRST = 24, 8.2, 4.4
local STRIP_ROW = 78 -- the bars' middle, px down the box
local function stripOpen(face: Frame, _r: number): Draw
	local bed = openImage(face, "Bed", OPEN_ART.stripBed, 201.5, 20, OPEN_Z.bed)
	bed.AnchorPoint = Vector2.new(0, 0.5)
	bed.Position = UDim2.fromOffset(-2, STRIP_ROW)
	local bars: { { image: ImageLabel, level: number, lit: Color3 } } = {}
	for i = 1, STRIP_BARS do
		local s = openImage(face, "Bar" .. i, OPEN_ART.seg, 10.75, 18, OPEN_Z.live)
		s.Position = UDim2.fromOffset(STRIP_FIRST + (i - 1) * STRIP_PITCH, STRIP_ROW)
		s.ImageTransparency = 1
		local starts = TOP * (i - 1) / STRIP_BARS
		bars[i] = { image = s, level = -1, lit = if starts >= RED - 200 then FULL_RED elseif starts >= Parts.K.heatFrom - 1 then Parts.gold else CREAM }
		s.ImageColor3 = bars[i].lit
	end

	local read = openRead(face, { speedSize = 62, unitSize = 12, gearSize = 26, gearKind = "slant", gearColor = CREAM, bare = true })
	-- The row over the bars: the gear at its left, the speed and KM/H at its
	-- right, all standing on the speed's own baseline.
	read.speed.AnchorPoint = Vector2.new(1, 0.5)
	read.speed.TextXAlignment = Enum.TextXAlignment.Right
	read.speed.Position = UDim2.fromOffset(STRIP_W - 34, 34)
	read.unit.AnchorPoint = Vector2.new(0, 0.5)
	read.unit.TextXAlignment = Enum.TextXAlignment.Left
	read.unit.Position = UDim2.fromOffset(STRIP_W - 29, 50)
	read.gear.Position = UDim2.fromOffset(22, 42)
	preloadAll({ bed, bars[1].image })

	return function(rpm: number, v: any, dt: number)
		local f = read.step(rpm, v, dt)
		for i, b in bars do
			local want = math.clamp(f * STRIP_BARS - (i - 1), 0, 1)
			-- A bar lights at once and goes out over a moment, so a shift's
			-- drop trails off instead of snapping.
			local level = if want >= b.level then want else math.max(want, b.level - Parts.K.barFall * dt)
			if level ~= b.level then
				b.level = level
				b.image.ImageTransparency = 1 - level
			end
		end
	end
end

local CORNER_BOX = 204
local CORNER_FROM, CORNER_SPAN = -85, 80 -- degrees from straight up: just over the foot to just short of the side
local function cornerOpen(face: Frame, _r: number): Draw
	local R = 192
	local at0 = Vector2.new(CORNER_BOX, CORNER_BOX) -- the ring's centre: the screen's corner
	local bed = openImage(face, "Bed", OPEN_ART.cornerBed, CORNER_BOX, CORNER_BOX, OPEN_Z.bed)
	bed.Position = UDim2.fromOffset(CORNER_BOX / 2, CORNER_BOX / 2)
	-- The fill's picture is a square about the corner, three quarters of it
	-- off the screen, so the gradient's cut passes through the ring's centre.
	local fill = openImage(face, "Fill", OPEN_ART.cornerFill, CORNER_BOX * 2, CORNER_BOX * 2, OPEN_Z.live)
	fill.Position = UDim2.fromOffset(at0.X, at0.Y)
	local cut = Instance.new("UIGradient")
	cut.Transparency = OPEN_CUT
	cut.Parent = fill
	local pivot = openDart(face, at0, R, 0.925, 1.025)

	local read = openRead(face, { speedSize = 66, unitSize = 12, gearSize = 24, gearKind = "pill", gearColor = Parts.gold })
	local right = CORNER_BOX - 20
	read.speed.AnchorPoint = Vector2.new(1, 0.5)
	read.speed.TextXAlignment = Enum.TextXAlignment.Right
	read.speed.Position = UDim2.fromOffset(right, CORNER_BOX - 76)
	read.unit.AnchorPoint = Vector2.new(1, 0.5)
	read.unit.TextXAlignment = Enum.TextXAlignment.Right
	read.unit.Position = UDim2.fromOffset(right, CORNER_BOX - 32) -- the row's foot 20 off the screen's, as its side
	read.gear.Position = UDim2.fromOffset(right - read.unit.Size.X.Offset - 8 - read.gear.Size.X.Offset / 2, CORNER_BOX - 32)
	preloadAll({ bed, fill })

	return function(rpm: number, v: any, dt: number)
		local f, warmth = read.step(rpm, v, dt)
		local deg = CORNER_FROM + CORNER_SPAN * f
		pivot.Rotation = deg
		cut.Rotation = deg
		fill.Visible = f > 0.002
		fill.ImageColor3 = Parts.heat(warmth)
	end
end

-- The open three first (SWEEP is the dial a PC starts on), then the
-- rendered four.
-- The full five next (the owner's half dials made round). They took over
-- the ids "bars" and "glow": the flat ones of those names are "bars_flat"
-- and "glow_flat", kept as every earlier variation is.
local list: { Dial } = {
	{ id = "sweep", name = "SWEEP", build = sweepOpen, box = Vector2.new(SWEEP_BOX, SWEEP_BOX) },
	{ id = "strip", name = "STRIP", build = stripOpen, box = Vector2.new(STRIP_W, STRIP_H) },
	{ id = "corner_open", name = "CORNER", build = cornerOpen, box = Vector2.new(CORNER_BOX, CORNER_BOX), flush = true },
	{ id = "street", name = "STREET", build = street },
	{ id = "ring", name = "RING", build = ringFull },
	{ id = "glow", name = "GLOW", build = glowFull },
	{ id = "arch", name = "ARCH", build = archFull },
	{ id = "bars", name = "BARS", build = barsFull },
	{ id = "blade", name = "BLADE", build = bladeFull },
	{ id = "dusk", name = "DUSK", build = dusk },
	{ id = "carbon", name = "CARBON", build = carbon },
	{ id = "sand", name = "SAND", build = sand },
	{ id = "tach", name = "TACH", build = tach },
	{ id = "corner", name = "CORNER", build = corner },
	{ id = "cream", name = "CREAM", build = cream },
	{ id = "bars_flat", name = "FLAT BARS", build = bars },
	{ id = "glow_flat", name = "FLAT GLOW", build = glow },
}
PcDials.list = list

function PcDials.current(): Dial
	local id = Players.LocalPlayer:GetAttribute(PcDials.ATTRIBUTE)
	for _, d in list do
		if d.id == id then
			return d
		end
	end
	return list[1]
end

function PcDials.set(id: string)
	Players.LocalPlayer:SetAttribute(PcDials.ATTRIBUTE, id)
end

-- The next dial (N while driving, or a click on the dial).
function PcDials.cycle()
	local i = table.find(list, PcDials.current()) or 0
	PcDials.set(list[i % #list + 1].id)
end

-- The dial in use, bottom right of the HUD's root. A new pick redraws the
-- dial alone, so a switch mid-drift leaves the rest of the HUD as it is.
function PcDials.build(root: Frame): Update
	local layer = W.frame(root, "PcDial")
	layer.Size = UDim2.fromScale(1, 1)
	layer.ZIndex = 3
	local scale = Instance.new("UIScale")
	scale.Parent = layer
	-- Scales with the window's height, never past WIDTH_SHARE of its width,
	-- and stays pinned bottom right: rerun on every resize of the HUD's root
	-- and of the camera's viewport (a window dragged mid-drive).
	local face: TextButton? = nil
	local function fit()
		local w, h = root.AbsoluteSize.X, root.AbsoluteSize.Y
		if h < 1 or w < 1 then
			return
		end
		local dial = PcDials.current()
		local wide = if dial.box then dial.box.X else SIZE
		local edge = if dial.flush then 0 else EDGE
		local s = math.min(math.clamp(h / REF_H, SCALE_MIN, SCALE_MAX), (WIDTH_SHARE * w - edge) / wide)
		scale.Scale = s
		layer.Size = UDim2.fromOffset(w / s, h / s)
		local f = face
		if f then
			f.Position = UDim2.new(1, -edge / s, 1, -edge / s)
		end
	end
	local fitConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	-- The root's size follows the viewport a frame later at most; fit again
	-- once it has, and follow a new camera if the old one is replaced.
	local viewConn: RBXScriptConnection? = nil
	local function watchCamera()
		if viewConn then
			viewConn:Disconnect()
		end
		local cam = workspace.CurrentCamera
		viewConn = if cam
			then cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				task.defer(fit)
			end)
			else nil
	end
	watchCamera()
	local camConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)

	local draw: Draw = function(_rpm: number, _v: any, _dt: number) end
	local function make()
		local old = face
		if old then
			old:Destroy()
		end
		-- A button the size of the dial, drawn as nothing: a click cycles.
		local f = Instance.new("TextButton")
		f.Name = "Speedo"
		f.Text = ""
		f.AutoButtonColor = false
		f.BackgroundTransparency = 1
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(1, 1)
		local dial = PcDials.current()
		local box = dial.box or Vector2.new(SIZE, SIZE)
		f.Size = UDim2.fromOffset(box.X, box.Y)
		f.ZIndex = 3
		f.Parent = layer
		f.Activated:Connect(PcDials.cycle)
		local holder = W.frame(f, "Face")
		holder.Size = UDim2.fromScale(1, 1)
		-- (The HUD's gui sorts siblings, so the parts' own ZIndex orders
		-- them within the dial and the layer's puts the dial over the rest.)
		draw = dial.build(holder, box.X / 2)
		face = f
		fit() -- its place and scale: both follow the dial's own box
	end
	make()
	local pickConn = Players.LocalPlayer:GetAttributeChangedSignal(PcDials.ATTRIBUTE):Connect(function()
		if layer.Parent then
			make()
		end
	end)
	layer.Destroying:Once(function()
		fitConn:Disconnect()
		pickConn:Disconnect()
		camConn:Disconnect()
		if viewConn then
			viewConn:Disconnect()
		end
	end)

	local rpm = 0
	return function(v: any, dt: number, _sliding: boolean?)
		local target = tonumber(v.rpm) or 0
		rpm = math.clamp(rpm + (target - rpm) * (1 - math.exp(-EASE * dt)), 0, TOP * 1.02)
		draw(rpm, v, dt)
	end
end

return PcDials
