--!strict
-- SUNSET's speed readouts (SunsetHud), to switch between: the LocalPlayer
-- attribute HudSpeedo (an id), Settings' SPEEDOMETER row. Each is one of the
-- owner's crops off the HUD concepts; all show the same three things (the
-- speed, the gear, the revs) and nothing else.
--
--   BARS  the owner, 2026-11-12, of concept drive_C's gauge: "do one with
--         the odometer like this". A half ring of short thick bars over the
--         pedals on the right, sweeping from the lower left up and over;
--         the bars are the revs (lit up to the engine's, the last of them
--         sunset orange), and inside the ring the speed, large, KM/H under
--         it and the gear on a light slanted chip. The first of the list:
--         the one a player gets.
--   DIAL  "and one like this", an earlier concept's: a small round dial at
--         the bottom middle, a thin rim over fine ticks with a warm end, a
--         needle for the revs, the gear in a ring at its hub, and the speed
--         in large numerals beside it with its leading zeros dimmed.
--   ARC   the one before them (the pick of 2026-11-12's first round): a
--         shallow arc of ticks at the bottom middle over KM/H, the speed, a
--         hairline, the gear. Kept to switch back to.
--
-- A PC has no pedals to sit over and a key guide along the bottom left, so
-- all three stand in its bottom right corner.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local LayoutD = require(HudLab:WaitForChild("LayoutD"))
local Art = require(HudLab:WaitForChild("Art"))
local SunsetArt = require(HudLab:WaitForChild("SunsetArt"))
local SunsetControls = require(HudLab:WaitForChild("SunsetControls"))
local Make = require(HudLab.Parent:WaitForChild("UI"):WaitForChild("Make"))

local SunsetSpeedos = {}

SunsetSpeedos.ATTRIBUTE = "HudSpeedo"

export type Update = (v: any, dt: number) -> ()

local K = {
	maxRpm = 9000,

	-- ARC ------------------------------------------------------------
	-- The arc's width, a share of the screen's height (the canvas of its
	-- art, ticks and margins: the ticks span 0.92 of it). On the owner's
	-- phone (724 x 354 under the top bar) the thumbs' controls leave 333 px
	-- between them; 0.76 is 269.
	arcWidth = 0.76,
	-- On a squarer screen (a tablet) the thumbs' controls stand closer
	-- together: the arc narrows to the room between them, this much clear
	-- of each (px), never under `arcMin` of the height.
	arcClear = 10,
	arcMin = 0.4,
	-- A PC's arc stands in the bottom right corner, a little smaller (the
	-- owner of the PC screen, 2026-10-14: "the odometer and stuff should go
	-- on the right"): at the bottom middle its readout sat on the key guide,
	-- which runs from the left to the middle of a 1078 px window.
	arcWidthDesk = 0.6,
	-- The whole instrument's height over its width: the arc's canvas
	-- (200 of 1024) and the readout hanging under its crown.
	box = 0.29,
	-- The readout's row, a share of the instrument's height, and its
	-- lettering as shares of the arc's width (the concept: the speed's
	-- capitals 0.09 of the arc's chord, KM/H well under half that).
	readH = 0.46,
	speed = 0.118,
	kmh = 0.05,
	gear = 0.1,
	-- Where the hairline between the speed and the gear stands along the
	-- width: a little right of the middle, so "KM/H 128 | 3" reads centred.
	divider = 0.6,
	-- How see-through the unlit ticks are (lit ones are solid).
	tickOff = 0.72,
	redOff = 0.55,
	-- The marker: a taller, thicker tick, in the canvas's pixels.
	markW = 7,
	markLen = 52,

	-- BARS -----------------------------------------------------------
	-- The ring's diameter, a share of the screen's height (the concept's is
	-- 0.42 of its screen; ours leaves the cash above it and HAND beside it
	-- alone), and its middle, measured in from the right edge and down from
	-- the top, shares of the height: over the pedals on a phone.
	barsSize = 0.36,
	barsRight = 0.2,
	barsTop = 0.37,
	-- A PC's: in the bottom right corner (its middle this far up from the
	-- foot).
	barsFootDesk = 0.2,
	-- The sweep, degrees clockwise from straight up, and how many bars: it
	-- starts at the lower left clear of HAND and ends just past 3 o'clock.
	barsFrom = -125,
	barsTo = 95,
	barsCount = 45,
	barsRed = 9, -- how many at the end are the redline
	-- A bar: where its middle sits on the radius, and its size, shares of
	-- the diameter.
	barsAt = 0.435,
	barLen = 0.105,
	barW = 0.02,
	barOff = 0.74, -- an unlit bar's transparency
	barsSpeed = 0.36, -- the speed's lettering, a share of the diameter
	barsKmh = 0.1,
	barsGearH = 0.16, -- the gear's chip

	-- DIAL -----------------------------------------------------------
	-- The dial's diameter, a share of the screen's height, and how far its
	-- hub stands above the screen's foot: lower than its radius, so the
	-- foot cuts the dial's blank lower part off, as the concept's.
	dialSize = 0.33,
	dialHub = 0.115,
	-- On a phone its hub stands this far left of the middle of the thumbs'
	-- room, so dial and numerals together sit centred.
	dialShift = 0.07,
	-- A PC's hub, in from the right edge.
	dialRightDesk = 0.4,
	-- The rim's sweep (hud_art.swift's gauge): -140 to 100 degrees.
	dialFrom = -140,
	dialTo = 100,
	dialFace = 0.3, -- the face's transparency
	-- The speed's lettering, a share of the diameter (0.4 ran well over the
	-- rim in Studio; the concept's just touches it).
	dialSpeed = 0.35,
	dialKmh = 0.085,
	dialRing = 0.36, -- the gear's ring, a share of the diameter
}

local function text(parent: Instance, name: string, style: Theme.TextStyle, color: Color3): TextLabel
	local t = Make.text(parent, name, "", style, color)
	t.TextTruncate = Enum.TextTruncate.None
	return t
end

-- A thin dark edge, so pale lettering reads over bright sand as over the
-- road.
local function edge(t: TextLabel)
	local s = Instance.new("UIStroke")
	s.Color = Theme.color.ground
	s.Thickness = 1.5
	s.Transparency = 0.45
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = t
end

local function gearWord(gear: number): string
	return if gear == -1 then "R" elseif gear == 0 then "N" else tostring(gear)
end

------------------------------------------------------------------------
-- ARC: a shallow arc of ticks, the readout under its crown.
------------------------------------------------------------------------

local function arc(root: Frame, touch: boolean): Update
	local A = SunsetArt.arc
	local box = W.frame(root, "Speedo")
	box.AnchorPoint = Vector2.new(0.5, 1)
	-- At the bottom middle; on a phone, in the room the thumbs' controls
	-- leave (LayoutD.PLACES: the arrows on the left, the brake on the right).
	local function fitBox()
		local size = root.AbsoluteSize
		local w = size.Y * K.arcWidth
		local cx = size.X / 2
		if touch then
			local P = LayoutD.PLACES
			local lo = size.Y * (P.steerX + 2 * P.big + P.gap) + K.arcClear
			local hi = size.X - size.Y * (LayoutD.EDGE_R + (P.gasW + P.brakeW) * SunsetControls.PEDAL + P.gap) - K.arcClear
			w = math.max(math.min(w, hi - lo), size.Y * K.arcMin)
			cx = math.clamp(cx, lo + w / 2, math.max(lo + w / 2, hi - w / 2))
		else
			w = size.Y * K.arcWidthDesk
			cx = size.X - size.Y * LayoutD.EDGE_R - w / 2
		end
		box.Size = UDim2.fromOffset(math.floor(w), math.floor(w * K.box))
		box.Position = UDim2.new(0, math.floor(cx), 1 - LayoutD.EDGE_B, 0)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBox)
	fitBox()

	-- The arc's canvas, at its own shape.
	local arc = W.frame(box, "Arc")
	arc.Size = UDim2.fromScale(1, (A.h / A.w) / K.box)
	local function layer(parent: Instance, name: string, image: string, color: Color3, alpha: number): ImageLabel
		local i = Make.image(parent, name, image, color, alpha)
		i.Size = UDim2.fromScale(1, 1)
		i.ScaleType = Enum.ScaleType.Stretch
		return i
	end
	layer(arc, "Off", SunsetArt.arcMain, Theme.color.text, K.tickOff)
	local redOff = layer(arc, "RedOff", SunsetArt.arcRed, Theme.color.accent, K.redOff)
	-- The lit part: the same ticks, solid, shown from the left up to the
	-- revs. The arc is shallow, so a straight cut at the marker's foot is a
	-- cut between two ticks.
	local clip = W.frame(arc, "Lit")
	clip.ClipsDescendants = true
	clip.Size = UDim2.fromScale(0.01, 1)
	local lit = W.frame(clip, "Canvas")
	layer(lit, "On", SunsetArt.arcMain, Theme.color.text, 0)
	layer(lit, "RedOn", SunsetArt.arcRed, Theme.color.accent, 0)
	local mark = W.frame(arc, "Mark", Theme.color.gold, 0)
	mark.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Size = UDim2.fromScale(K.markW / A.w, K.markLen / A.h)
	mark.ZIndex = 3

	-- The readout.
	local read = W.frame(box, "Read")
	read.AnchorPoint = Vector2.new(0, 1)
	read.Position = UDim2.fromScale(0, 1)
	read.Size = UDim2.fromScale(1, K.readH)
	local leftOf = W.frame(read, "Speed")
	leftOf.Size = UDim2.fromScale(K.divider, 1)
	local ll = Make.list(leftOf, false, 0)
	ll.HorizontalAlignment = Enum.HorizontalAlignment.Right
	ll.VerticalAlignment = Enum.VerticalAlignment.Top
	local kmh = text(leftOf, "Kmh", Theme.type.label, Theme.color.gold)
	kmh.Text = "KM/H"
	kmh.LayoutOrder = 1
	kmh.AutomaticSize = Enum.AutomaticSize.X
	kmh.TextYAlignment = Enum.TextYAlignment.Bottom
	edge(kmh)
	local speed = text(leftOf, "Value", Theme.type.hero, Theme.color.text)
	speed.LayoutOrder = 2
	speed.AutomaticSize = Enum.AutomaticSize.X
	speed.TextYAlignment = Enum.TextYAlignment.Bottom
	edge(speed)
	local bar = W.frame(read, "Divider", Theme.color.textDim, 0.25)
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Rotation = 13
	local rightOf = W.frame(read, "Gear")
	rightOf.Position = UDim2.fromScale(K.divider, 0)
	rightOf.Size = UDim2.fromScale(1 - K.divider, 1)
	local gear = text(rightOf, "Value", Theme.type.hero, Theme.color.gold)
	gear.TextYAlignment = Enum.TextYAlignment.Bottom
	edge(gear)
	local gearScale = Instance.new("UIScale")
	gearScale.Parent = gear

	-- Sizes follow the instrument's width (the screen's height).
	local function relayout()
		local w = box.AbsoluteSize.X
		local rowH = read.AbsoluteSize.Y
		if w < 1 or rowH < 1 then
			return
		end
		local sSpeed = math.max(12, math.floor(w * K.speed + 0.5))
		local sKmh = math.max(8, math.floor(w * K.kmh + 0.5))
		local sGear = math.max(10, math.floor(w * K.gear + 0.5))
		local pad = math.floor(w * 0.022 + 0.5)
		speed.TextSize = sSpeed
		speed.Size = UDim2.fromOffset(0, rowH)
		kmh.TextSize = sKmh
		-- Small lettering sits lower in its line than big: lifted so the
		-- two stand on one baseline.
		kmh.Size = UDim2.fromOffset(0, rowH - math.floor((sSpeed - sKmh) * 0.19 + 0.5))
		ll.Padding = UDim.new(0, math.floor(w * 0.02 + 0.5))
		local lp = leftOf:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
		lp.PaddingRight = UDim.new(0, pad)
		lp.Parent = leftOf
		gear.TextSize = sGear
		gear.Position = UDim2.fromOffset(pad, 0)
		gear.Size = UDim2.new(1, -pad, 0, rowH - math.floor((sSpeed - sGear) * 0.19 + 0.5))
		bar.Size = UDim2.fromOffset(math.max(1, math.floor(w * 0.006 + 0.5)), math.floor(sSpeed * 0.72))
		bar.Position = UDim2.new(K.divider, 0, 1, -math.floor(sSpeed * 0.2))
	end
	box:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	relayout()

	local revs = Motion.spring(0, 5, 0.85)
	local gearPop = Motion.spring(1, 6, 0.5)
	local lastGear = 0
	local lastSpeed = -1
	return function(v: any, dt: number)
		-- Revs to degrees along the arc.
		local f = math.clamp(Motion.step(revs, v.rpm / K.maxRpm, dt), 0, 1)
		local deg = A.from + (A.to - A.from) * f
		local a = math.rad(deg)
		local x = A.cx + A.r * math.sin(a)
		local edgeX = math.clamp((x + A.tickW / 2 + 1) / A.w, 0.01, 1)
		clip.Size = UDim2.fromScale(edgeX, 1)
		lit.Size = UDim2.fromScale(1 / edgeX, 1)
		-- The marker stands a little proud of the ticks, its foot level with theirs.
		local mr = A.r + (K.markLen - 34) / 2
		mark.Position = UDim2.fromScale((A.cx + mr * math.sin(a)) / A.w, (A.cy - mr * math.cos(a)) / A.h)
		mark.Rotation = deg
		local red = deg >= A.red
		mark.BackgroundColor3 = if red then Theme.color.accent else Theme.color.gold
		redOff.ImageTransparency = K.redOff

		local kmhNow = math.clamp(math.floor(v.speed + 0.5), 0, 999)
		if kmhNow ~= lastSpeed then
			lastSpeed = kmhNow
			speed.Text = tostring(kmhNow)
		end
		if v.gear ~= lastGear then
			lastGear = v.gear
			gear.Text = gearWord(v.gear)
			Motion.kick(gearPop, 5)
		end
		gearScale.Scale = Motion.step(gearPop, 1, dt)
	end
end

------------------------------------------------------------------------
-- BARS: a half ring of bars over the pedals, the speed inside it.
------------------------------------------------------------------------

local function bars(root: Frame, touch: boolean): Update
	local box = W.frame(root, "Speedo")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	local function fitBox()
		local size = root.AbsoluteSize
		local d = math.floor(size.Y * K.barsSize)
		local cy = if touch then size.Y * K.barsTop else size.Y * (1 - K.barsFootDesk)
		box.Size = UDim2.fromOffset(d, d)
		box.Position = UDim2.fromOffset(math.floor(size.X - size.Y * K.barsRight), math.floor(cy))
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBox)
	fitBox()

	-- A soft dark blot behind the numerals: they stand on sky, city and
	-- sand in turn.
	local shade = W.image(box, "Shade", Art.soft)
	shade.ImageTransparency = 0.5
	shade.Size = UDim2.fromScale(0.86, 0.86)
	W.at(shade, 0.5, 0.52)

	local n = K.barsCount
	local ring: { Frame } = {}
	for i = 1, n do
		local deg = K.barsFrom + (K.barsTo - K.barsFrom) * (i - 1) / (n - 1)
		local a = math.rad(deg)
		local red = i > n - K.barsRed
		local b = W.frame(box, "Bar", if red then Theme.color.accent else Theme.color.text, K.barOff)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(0.5 + K.barsAt * math.sin(a), 0.5 - K.barsAt * math.cos(a))
		b.Size = UDim2.fromScale(K.barW, K.barLen)
		b.Rotation = deg
		ring[i] = b
	end

	local speed = text(box, "Value", Theme.type.hero, Theme.color.text)
	speed.AnchorPoint = Vector2.new(0.5, 0.5)
	speed.Position = UDim2.fromScale(0.5, 0.47)
	speed.Size = UDim2.fromScale(0.8, 0.4)
	speed.TextXAlignment = Enum.TextXAlignment.Center
	edge(speed)
	local kmh = text(box, "Kmh", Theme.type.label, Theme.color.text)
	kmh.Text = "KM/H"
	kmh.AnchorPoint = Vector2.new(0.5, 0.5)
	kmh.Position = UDim2.fromScale(0.44, 0.72)
	kmh.Size = UDim2.fromScale(0.4, 0.14)
	kmh.TextXAlignment = Enum.TextXAlignment.Center
	edge(kmh)
	-- The gear: dark on a light slanted chip, at the ring's open lower right.
	local chip = W.frame(box, "Gear")
	chip.AnchorPoint = Vector2.new(0.5, 0.5)
	chip.Position = UDim2.fromScale(0.78, 0.72)
	local chipScale = Instance.new("UIScale")
	chipScale.Parent = chip
	local chipBack = Make.slant(chip, "Back", 32, Theme.color.text, 0)
	chipBack.Size = UDim2.fromScale(1, 1)
	local gear = text(chip, "Value", Theme.type.hero, Theme.color.ink)
	gear.Size = UDim2.fromScale(1, 1)
	gear.TextXAlignment = Enum.TextXAlignment.Center

	local function relayout()
		local d = box.AbsoluteSize.X
		if d < 1 then
			return
		end
		speed.TextSize = math.max(14, math.floor(d * K.barsSpeed + 0.5))
		kmh.TextSize = math.max(8, math.floor(d * K.barsKmh + 0.5))
		local h = math.max(12, math.floor(d * K.barsGearH + 0.5))
		chip.Size = UDim2.fromOffset(math.floor(h * 1.5), h)
		chipBack.SliceScale = h / Make.art.slantHeight
		gear.TextSize = math.floor(h * 0.82)
	end
	box:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	relayout()

	local revs = Motion.spring(0, 5, 0.85)
	local gearPop = Motion.spring(1, 6, 0.5)
	local lastLit, lastGear, lastSpeed = -1, 0, -1
	return function(v: any, dt: number)
		local f = math.clamp(Motion.step(revs, v.rpm / K.maxRpm, dt), 0, 1)
		local lit = math.floor(f * n + 0.5)
		if lit ~= lastLit then
			lastLit = lit
			for i, b in ring do
				b.BackgroundTransparency = if i <= lit then 0 else K.barOff
			end
		end
		local kmhNow = math.clamp(math.floor(v.speed + 0.5), 0, 999)
		if kmhNow ~= lastSpeed then
			lastSpeed = kmhNow
			speed.Text = tostring(kmhNow)
		end
		if v.gear ~= lastGear then
			lastGear = v.gear
			gear.Text = gearWord(v.gear)
			Motion.kick(gearPop, 5)
		end
		chipScale.Scale = Motion.step(gearPop, 1, dt)
	end
end

------------------------------------------------------------------------
-- DIAL: a small round dial at the bottom middle, the speed beside it.
------------------------------------------------------------------------

local function dial(root: Frame, touch: boolean): Update
	local box = W.frame(root, "Speedo")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	local speed = text(root, "SpeedoValue", Theme.type.hero, Theme.color.text)
	speed.RichText = true
	speed.AnchorPoint = Vector2.new(0, 1)
	speed.AutomaticSize = Enum.AutomaticSize.X
	speed.TextYAlignment = Enum.TextYAlignment.Bottom
	speed.ZIndex = 4
	edge(speed)
	local kmh = text(root, "SpeedoKmh", Theme.type.label, Theme.color.textDim)
	kmh.Text = "KM/H"
	kmh.AnchorPoint = Vector2.new(1, 1)
	kmh.AutomaticSize = Enum.AutomaticSize.X
	kmh.TextYAlignment = Enum.TextYAlignment.Bottom
	kmh.ZIndex = 4
	edge(kmh)
	local function fitBox()
		local size = root.AbsoluteSize
		local d = math.floor(size.Y * K.dialSize)
		local cx: number
		if touch then
			-- The middle of the room the thumbs' controls leave.
			local P = LayoutD.PLACES
			local lo = size.Y * (P.steerX + 2 * P.big + P.gap)
			local hi = size.X - size.Y * (LayoutD.EDGE_R + (P.gasW + P.brakeW) * SunsetControls.PEDAL + P.gap)
			cx = math.clamp(size.X / 2, lo + d / 2, math.max(lo + d / 2, hi - d)) - size.Y * K.dialShift
		else
			cx = size.X - size.Y * K.dialRightDesk
		end
		local cy = size.Y * (1 - K.dialHub)
		local foot = math.floor(size.Y * (1 - LayoutD.EDGE_B))
		box.Size = UDim2.fromOffset(d, d)
		box.Position = UDim2.fromOffset(math.floor(cx), math.floor(cy))
		local sSpeed = math.max(14, math.floor(d * K.dialSpeed + 0.5))
		speed.TextSize = sSpeed
		speed.Size = UDim2.fromOffset(0, sSpeed)
		speed.Position = UDim2.fromOffset(math.floor(cx + d * 0.2), foot)
		local sKmh = math.max(8, math.floor(d * K.dialKmh + 0.5))
		kmh.TextSize = sKmh
		kmh.Size = UDim2.fromOffset(0, sKmh + 2)
		kmh.Position = UDim2.fromOffset(math.floor(cx + d * 0.17), foot)
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBox)

	local face = W.image(box, "Face", Art.disc)
	face.ImageColor3 = Theme.color.block
	face.ImageTransparency = K.dialFace
	local rim = W.image(box, "Rim", SunsetArt.gaugeMain)
	rim.ImageColor3 = Theme.color.text
	rim.ZIndex = 2
	local red = W.image(box, "Red", SunsetArt.gaugeRed)
	red.ImageColor3 = Theme.color.accent
	red.ZIndex = 2
	-- The needle turns about the hub: a holder the dial's size carries it.
	local turn = W.frame(box, "Needle")
	turn.Size = UDim2.fromScale(1, 1)
	turn.ZIndex = 3
	local needle = W.frame(turn, "Line", Theme.color.text, 0.15)
	needle.AnchorPoint = Vector2.new(0.5, 1)
	needle.Position = UDim2.fromScale(0.5, 0.5 - K.dialRing / 2 - 0.02)
	needle.Size = UDim2.fromScale(0.012, 0.21)
	needle.ZIndex = 3
	-- The hub: the gear in a ring.
	local hub = W.image(box, "Hub", Art.disc)
	hub.ImageColor3 = Theme.color.ground
	hub.ImageTransparency = 0.15
	hub.Size = UDim2.fromScale(K.dialRing, K.dialRing)
	W.at(hub, 0.5, 0.5)
	hub.ZIndex = 4
	local ring = W.image(hub, "Ring", Art.ring)
	ring.ImageColor3 = Theme.color.text
	ring.ZIndex = 4
	local gear = text(hub, "Value", Theme.type.hero, Theme.color.text)
	gear.Size = UDim2.fromScale(1, 1)
	gear.TextXAlignment = Enum.TextXAlignment.Center
	gear.ZIndex = 5
	local gearScale = Instance.new("UIScale")
	gearScale.Parent = gear
	box:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		gear.TextSize = math.max(10, math.floor(box.AbsoluteSize.X * K.dialRing * 0.62))
	end)
	fitBox()

	local revs = Motion.spring(0, 5, 0.7)
	local gearPop = Motion.spring(1, 6, 0.5)
	local lastGear, lastSpeed = 0, -1
	return function(v: any, dt: number)
		local f = math.clamp(Motion.step(revs, v.rpm / K.maxRpm, dt), 0, 1.03)
		turn.Rotation = K.dialFrom + (K.dialTo - K.dialFrom) * f
		local kmhNow = math.clamp(math.floor(v.speed + 0.5), 0, 999)
		if kmhNow ~= lastSpeed then
			lastSpeed = kmhNow
			-- Three places, the empty ones dimmed: an odometer's drums.
			local digits = tostring(kmhNow)
			local zeros = string.rep("0", 3 - #digits)
			speed.Text = if zeros ~= "" then `<font transparency="0.72">{zeros}</font>{digits}` else digits
		end
		if v.gear ~= lastGear then
			lastGear = v.gear
			gear.Text = gearWord(v.gear)
			Motion.kick(gearPop, 5)
		end
		gearScale.Scale = Motion.step(gearPop, 1, dt)
	end
end

------------------------------------------------------------------------

export type Speedo = { id: string, name: string, build: (root: Frame, touch: boolean) -> Update }

-- In the order Settings lists them; the first is the one a player gets.
local list: { Speedo } = {
	{ id = "bars", name = "BARS", build = bars },
	{ id = "dial", name = "DIAL", build = dial },
	{ id = "arc", name = "ARC", build = arc },
}
local byId: { [string]: Speedo } = {}
for _, sp in list do
	byId[sp.id] = sp
end

SunsetSpeedos.list = list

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

return SunsetSpeedos
