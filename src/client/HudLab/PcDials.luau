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
-- Picked in Settings' SPEEDOMETER row on a PC, or cycled with N while
-- driving (HudLab), or a click on the dial: the LocalPlayer attribute
-- PcDial, one of the ids in `list`.
--
-- The layout rules every dial keeps, so nothing touches (the faults of the
-- first round: CORNER's speed sat on the ring, CREAM's window spilt over,
-- TACH's gear sat in the needle's path):
--   * From the rim in: the marks, a gap, the numerals, a gap, the needle's
--     tip. The needle never reaches the numerals.
--   * The needle turns only through the upper 270 degrees, so the gear
--     sits on the hub (the needle starts under it) and the speed sits in
--     the open foot, inside the 90 degrees the needle never enters.
--   * The scale runs 270 degrees, 0 at the lower left to 7 thousand at the
--     lower right, red from 6 (SunsetSpeedos' scale, so both read alike).
-- Drawn with frames and strokes, no images. Sizes are a 620-high screen's
-- pixels; a UIScale grows them with the screen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CarConfig = require(Shared:WaitForChild("CarConfig"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))

local PcDials = {}

PcDials.ATTRIBUTE = "PcDial"

-- The screen height the pixel sizes below are drawn for; the dial scales
-- with the screen from there, within SCALE_MIN..SCALE_MAX.
local REF_H = 620
local SCALE_MIN = 0.85
local SCALE_MAX = 2.2

local SIZE = 176 -- the dial's diameter: a third of a 620-high screen less a little, clear of the score
local RIGHT = 26 -- its edge in from the screen's right
local BOTTOM = 22 -- and from the bottom, as the key guide's on the left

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
export type Draw = (rpm: number, v: any) -> ()
export type Dial = { id: string, name: string, build: (face: Frame, r: number) -> Draw }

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

local list: { Dial } = {
	{ id = "tach", name = "TACH", build = tach },
	{ id = "corner", name = "CORNER", build = corner },
	{ id = "cream", name = "CREAM", build = cream },
	{ id = "bars", name = "BARS", build = bars },
	{ id = "glow", name = "GLOW", build = glow },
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
	local function fit()
		local h = root.AbsoluteSize.Y
		if h < 1 then
			return
		end
		local s = math.clamp(h / REF_H, SCALE_MIN, SCALE_MAX)
		scale.Scale = s
		layer.Size = UDim2.fromOffset(root.AbsoluteSize.X / s, h / s)
	end
	fit()
	local fitConn = root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local r = SIZE / 2
	local face: TextButton? = nil
	local draw: Draw = function(_rpm: number, _v: any) end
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
		f.Size = UDim2.fromOffset(SIZE, SIZE)
		f.Position = UDim2.new(1, -RIGHT, 1, -BOTTOM)
		f.ZIndex = 3
		f.Parent = layer
		f.Activated:Connect(PcDials.cycle)
		local holder = W.frame(f, "Face")
		holder.Size = UDim2.fromScale(1, 1)
		-- (The HUD's gui sorts siblings, so the parts' own ZIndex orders
		-- them within the dial and the layer's puts the dial over the rest.)
		draw = PcDials.current().build(holder, r)
		face = f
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
	end)

	local rpm = 0
	return function(v: any, dt: number, _sliding: boolean?)
		local target = tonumber(v.rpm) or 0
		rpm = math.clamp(rpm + (target - rpm) * (1 - math.exp(-EASE * dt)), 0, TOP * 1.02)
		draw(rpm, v)
	end
end

return PcDials
