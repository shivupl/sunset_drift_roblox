--!strict
-- A PC's speedometer, bottom right, in place of the half dial under the car
-- (SunsetHud builds it when the screen is not touch and ForceTouch is off;
-- phones keep SunsetSpeedos).
--
-- Two, picked in Settings' SPEEDOMETER row (the LocalPlayer attribute
-- PcDial):
--
--   SWEEP   the one a player gets. An open ring in seven thick pieces, one
--           to a thousand, the last red, filling in one smooth sweep that
--           warms cream, gold, red toward the shift; a white dart at its
--           end; the speed in the middle, the gear between the ring's ends.
--   STRIP   24 leaning bars (the menus' lean) under the speed, gold from
--           5, red from 6; the gear on the left of the row.
--
-- History. 2026-12-16: fourteen full round dials in three rounds (five flat
-- ones drawn with frames, four rendered gauges, the phone's five half dials
-- made round), cycled with N or a click. 2026-12-17, the owner: "make way
-- better options for me to choose from as i am not a huge fan of the ones
-- we have right now for the PC layout"; three open ones were built with no
-- disc and no print (SWEEP, STRIP, and CORNER, a quarter ring round the
-- screen's corner), and the owner: "sweep and strip both good, default to
-- sweep and let strip be an option in settings display". The fourteen,
-- CORNER, the N key and the click were deleted then.
--
-- Art from tools/concepts/open_dials.py; sizes are its dial px, a 620-high
-- screen's pixels: a UIScale grows them with the screen, and shrinks them
-- when a narrow window would push the dial toward the key guide (see `fit`
-- in build).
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

local CREAM = Theme.color.text


export type Update = (v: any, dt: number, sliding: boolean?) -> ()
export type Draw = (rpm: number, v: any, dt: number) -> ()
-- `box`: the dial's size when it is not the round ones' SIZE square;
-- `flush`: it sits in the screen's very corner, no margin.
export type Dial = { id: string, name: string, build: (face: Frame, r: number) -> Draw, box: Vector2?, flush: boolean? }

local Parts = SunsetSpeedos.parts
local FULL_RED = Parts.red -- the half dials' own red and gold, so both match
-- All red from here, 200 r/min under the upshift: the shift light.
local FULL_SHIFT_AT = SHIFT_RPM - 200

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

local list: { Dial } = {
	{ id = "sweep", name = "SWEEP", build = sweepOpen, box = Vector2.new(SWEEP_BOX, SWEEP_BOX) },
	{ id = "strip", name = "STRIP", build = stripOpen, box = Vector2.new(STRIP_W, STRIP_H) },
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
	local face: Frame? = nil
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
		local f = W.frame(layer, "Speedo")
		f.AnchorPoint = Vector2.new(1, 1)
		local dial = PcDials.current()
		local box = dial.box or Vector2.new(SIZE, SIZE)
		f.Size = UDim2.fromOffset(box.X, box.Y)
		f.ZIndex = 3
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
