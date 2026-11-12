--!strict
-- SUNSET's driving HUD (Versions.luau), the overhaul's: what the owner
-- picked off the HUD concepts on 2026-11-12, piece by piece
-- (assets/generated/ui/hud; UI_SYSTEM.md "The driving HUD"):
--
--   Speed   "this kind of positioned/shaped speedometer": a shallow arc of
--           thin ticks at the bottom middle, between the thumbs (a PC's in
--           the bottom right corner, clear of the key guide), and under
--           its crown KM/H, the speed, a hairline, the gear. The ticks are
--           the revs: lit up to the engine's, a taller sand-gold tick at
--           its edge, the redline's ticks sunset orange. Nothing behind any
--           of it.
--   Score   "have the drift counter thing at the top here where the
--           speedometer is in this image": a slanted dark block in the top
--           row, between the row's tabs (TopBar) and the cash, up while a
--           slide is live and for a moment after: the points in sand gold,
--           the multiplier on a light block, and along its foot the chain's
--           grace running down. That is a PC's. On a phone the row's tabs
--           fill the room between Roblox's buttons and the cash (216 to
--           575 px on the owner's), so the block hangs centred just under
--           the row instead; it goes into the row wherever there is room.
--   Cash    not here: SunsetTop, up on foot too.
--   Keys    a PC's key guide, bottom left, as before (KeyGuide, in the
--           form Settings' PC LAYOUT picks: the owner, 2026-10-14, "put a
--           small guide on which keys are for what").
--   Shout   a 360, two wheels, a big chain, stamped left of the car as each
--           move ends (StreetHud's, in the overhaul's lettering).
--
-- No edge glow and no flash: the concepts have none, and the overhaul's
-- brief keeps effects off the screen (the owner, 2026-11-11, of the
-- garage's: "the effects ... are not great"). A banked slide's cash still
-- flies from the score to the coin; the chip counts up as it lands.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local LayoutD = require(HudLab:WaitForChild("LayoutD"))
local R = require(HudLab:WaitForChild("Readouts"))
local SunsetArt = require(HudLab:WaitForChild("SunsetArt"))
local SunsetTop = require(HudLab:WaitForChild("SunsetTop"))
local SunsetControls = require(HudLab:WaitForChild("SunsetControls"))
local Desk = require(HudLab:WaitForChild("Desk"))
local KeyGuide = require(HudLab:WaitForChild("KeyGuide"))
local Client = HudLab.Parent
local Make = require(Client:WaitForChild("UI"):WaitForChild("Make"))
local TopBar = require(Client:WaitForChild("TopBar"))

local SunsetHud = {}

local K = {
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
	maxRpm = 9000,
	-- The score's block: its height is the cash's; these are shares of it.
	points = 0.58, -- the points' lettering
	chipH = 0.52, -- the multiplier's light block
	chipText = 0.38,
	-- The least width it keeps in the row, and the room the top row leaves
	-- for it (TopBar.setReserve), in block heights: "88,888 x3" and its
	-- slants.
	minW = 2.7,
	reserve = 3,
	gap = 6, -- px between it and the row's end or the cash
	-- How long the score stays after a slide lets go, and after it banks.
	hold = 1.4,
	-- A banked slide's cash on its way to the coin.
	fly = 0.6,
}

-- The callout (StreetHud's): a little left of the car, tilted, never quite
-- in the same place twice.
local SHOUT_X, SHOUT_Y = 0.43, 0.44
local SHOUT_TILT = -8
local SHOUT_JITTER = 0.012
local SHOUT_JITTER_DEG = 3

type Flyer = { label: TextLabel, from: Vector2, to: Vector2, lift: number, t: number }

local function text(parent: Instance, name: string, style: Theme.TextStyle, color: Color3): TextLabel
	local t = Make.text(parent, name, "", style, color)
	t.TextTruncate = Enum.TextTruncate.None
	return t
end

-- A thin dark edge, so pale lettering reads over bright sand as over the
-- road (the concepts' own: "a thin dark outline so it reads over the sky").
local function edge(t: TextLabel)
	local s = Instance.new("UIStroke")
	s.Color = Theme.color.ground
	s.Thickness = 1.5
	s.Transparency = 0.45
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = t
end

------------------------------------------------------------------------
-- The speed: the arc and the readout under its crown.
------------------------------------------------------------------------

local function speedo(root: Frame, touch: boolean): (v: any, dt: number) -> ()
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
			gear.Text = if v.gear == -1 then "R" elseif v.gear == 0 then "N" else tostring(v.gear)
			Motion.kick(gearPop, 5)
		end
		gearScale.Scale = Motion.step(gearPop, 1, dt)
	end
end

------------------------------------------------------------------------

function SunsetHud.build(gui: ScreenGui, touch: boolean): any
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local root = W.frame(gui, "SunsetHud")
	root.Size = UDim2.fromScale(1, 1)

	local updateSpeed = speedo(root, touch)
	local guide: KeyGuide.Guide? = if touch then nil else KeyGuide.build(root, Desk.current().guide)

	------------------------------------------------------------------
	-- The score's block.
	------------------------------------------------------------------
	local _, h0 = SunsetTop.row()
	local h = math.max(24, math.floor(h0 + 0.5))
	local lean = Make.lean(h)
	local block = W.frame(root, "Score")
	block.AnchorPoint = Vector2.new(0.5, 0.5)
	block.Size = UDim2.fromOffset(math.floor(h * K.minW), h)
	block.Visible = false
	local blockScale = Instance.new("UIScale")
	blockScale.Parent = block
	local back = Make.slant(block, "Back", h, Theme.color.block, Theme.alpha.block)
	back.Size = UDim2.fromScale(1, 1)
	local row = W.frame(block, "Row")
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.fromScale(0.5, 0)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, h)
	Make.pad(row, 0, lean + 6, 0, lean + 6)
	Make.list(row, false, math.floor(h * 0.16))
	-- The block is as wide as its row needs, never under its least (set
	-- here, not by AutomaticSize: the slant and the line size from the
	-- block, and the two chased each other to 500 px).
	local function fitBlock()
		block.Size = UDim2.fromOffset(math.max(row.AbsoluteSize.X / math.max(blockScale.Scale, 0.01), math.floor(h * K.minW)), h)
	end
	row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitBlock)
	local points = text(row, "Points", Theme.type.numberBig, Theme.color.gold)
	points.LayoutOrder = 1
	points.AutomaticSize = Enum.AutomaticSize.X
	points.Size = UDim2.fromOffset(0, h)
	points.TextSize = math.floor(h * K.points)
	local chipH = math.floor(h * K.chipH)
	local chip = W.frame(row, "Mult")
	chip.LayoutOrder = 2
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, chipH)
	local chipScale = Instance.new("UIScale")
	chipScale.Parent = chip
	local chipBack = Make.slant(chip, "Back", chipH, Theme.color.text, 0)
	chipBack.Size = UDim2.fromScale(1, 1)
	local mult = text(chip, "Value", Theme.type.label, Theme.color.ink)
	mult.AutomaticSize = Enum.AutomaticSize.X
	mult.Size = UDim2.fromOffset(0, chipH)
	mult.TextSize = math.floor(h * K.chipText)
	mult.TextXAlignment = Enum.TextXAlignment.Center
	Make.pad(mult, 0, Make.lean(chipH) + 4, 0, Make.lean(chipH) + 4)
	-- The chain's grace, along the block's foot (its foot is the slant's
	-- left end: the line stops short of the lean).
	local track = W.frame(block, "Grace", Theme.color.line, 0)
	track.AnchorPoint = Vector2.new(0, 1)
	track.Position = UDim2.new(0, 5, 1, -3)
	track.Size = UDim2.new(1, -(lean + 8), 0, 2)
	local fill = W.frame(track, "Fill", Theme.color.gold, 0)
	fill.Size = UDim2.fromScale(0, 1)

	-- The top row keeps this much clear before the cash.
	TopBar.setReserve(math.floor(h * K.reserve) + 2 * K.gap)

	-- In the row when there is room between its end and the cash; under it,
	-- centred, when there is not.
	local function placeBlock()
		local origin = root.AbsolutePosition
		local size = root.AbsoluteSize
		local middle = SunsetTop.row()
		local y = middle - origin.Y
		local w = math.max(block.AbsoluteSize.X / math.max(blockScale.Scale, 0.01), h * K.minW)
		local rowEnd = TopBar.rowEnd()
		local cashLeft = SunsetTop.left()
		local lo = (if rowEnd then rowEnd - origin.X else 0) + K.gap
		local hi = (if cashLeft then cashLeft - origin.X else size.X) - K.gap
		if hi - lo >= w then
			block.Position = UDim2.fromOffset(math.clamp(size.X / 2, lo + w / 2, hi - w / 2), y)
		else
			block.Position = UDim2.fromOffset(size.X / 2, y + h + K.gap)
		end
	end

	------------------------------------------------------------------
	-- The callouts.
	------------------------------------------------------------------
	local shout = W.shout(root, "Shout", {
		font = Theme.type.hero.font,
		color = Theme.color.text,
		stroke = Theme.color.ground,
		strokeThickness = 4,
		subFont = Theme.type.label.font,
		subColor = Theme.color.gold,
		tilt = SHOUT_TILT,
	})
	W.box(shout.root, 0.56, 0.2)
	W.at(shout.root, SHOUT_X, SHOUT_Y)
	local function stamp(word: string, sub: string)
		shout.root.Rotation = SHOUT_TILT + (math.random() - 0.5) * 2 * SHOUT_JITTER_DEG
		shout.root.Position = UDim2.fromScale(SHOUT_X + (math.random() - 0.5) * 2 * SHOUT_JITTER, SHOUT_Y + (math.random() - 0.5) * 2 * SHOUT_JITTER)
		shout.fire(word, sub)
	end

	------------------------------------------------------------------

	local roller = Motion.roller()
	local blockPop = Motion.spring(1, 6, 0.6)
	local chipPop = Motion.spring(1, 5, 0.45)
	local held, heldUntil = 0, 0
	local dropped = false
	local wasShowing = false
	local flyers: { Flyer } = {}

	-- A banked slide's cash, from the score to the coin.
	local function fly(amount: number)
		local to = SunsetTop.coin()
		if not to then
			return
		end
		local origin = root.AbsolutePosition
		local label = text(root, "Fly", Theme.type.numberBig, Theme.color.gold)
		label.Text = "+" .. Motion.comma(amount)
		label.TextSize = math.floor(h * K.points * 0.8)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.AutomaticSize = Enum.AutomaticSize.XY
		label.ZIndex = 6
		edge(label)
		table.insert(flyers, {
			label = label,
			from = block.AbsolutePosition + block.AbsoluteSize / 2 - origin,
			to = to - origin,
			lift = root.AbsoluteSize.Y * 0.05,
			t = 0,
		})
	end

	local function update(v: any, dt: number)
		local now = os.clock()
		updateSpeed(v, dt)
		local kg = guide
		if kg then
			kg.update(dt)
		end

		local live = v.sliding
		if live then
			held, heldUntil = v.points, now + K.hold
			dropped = false
		end
		local showing = live or now < heldUntil
		if showing and not wasShowing then
			blockPop.x, blockPop.v = 0.85, 0
			placeBlock()
		end
		wasShowing = showing
		block.Visible = showing
		if showing then
			local p = Motion.roll(roller, if live then v.points else held, dt, 9)
			points.Text = if p > 0 then Motion.comma(p) else "0"
			points.TextColor3 = if dropped then Theme.color.textOff else Theme.color.gold
			mult.Text = R.mult(math.max(v.mult, 1))
			fill.Size = UDim2.fromScale(if live then math.clamp(v.chain, 0, 1) else 0, 1)
			placeBlock()
		end
		blockScale.Scale = Motion.step(blockPop, 1, dt)
		chipScale.Scale = Motion.step(chipPop, 1, dt)

		for i = #flyers, 1, -1 do
			local fl = flyers[i]
			fl.t += dt
			local k = math.clamp(fl.t / K.fly, 0, 1)
			local e = k * k * (3 - 2 * k)
			local pos = fl.from:Lerp(fl.to, e) - Vector2.new(0, math.sin(math.pi * k) * fl.lift)
			fl.label.Position = UDim2.fromOffset(pos.X, pos.Y)
			fl.label.TextTransparency = if k > 0.8 then (k - 0.8) / 0.2 else 0
			if k >= 1 then
				fl.label:Destroy()
				table.remove(flyers, i)
			end
		end
		shout.update(dt)
	end

	local function event(kind: string, a: number, b: number)
		local now = os.clock()
		if kind == "spin" then
			stamp("تخميسة!", `{if b > 1 then b * 360 else 360}  +{Motion.comma(a)}`)
			Motion.kick(blockPop, 3)
		elseif kind == "natl" then
			stamp("ترفيع!", string.format("%.1fs", a))
		elseif kind == "chain" then
			stamp("هجولة!", R.mult(a) .. " CHAIN")
		elseif kind == "mult" then
			Motion.kick(chipPop, 6)
		elseif kind == "banked" then
			held, heldUntil = a, now + K.hold
			dropped = false
			Motion.kick(blockPop, 3)
			if b > 0 then
				fly(b)
			end
		elseif kind == "dropped" then
			-- The points go grey and the block leaves sooner.
			dropped = true
			heldUntil = now + 0.7
		end
	end

	return {
		update = update,
		event = event,
		destroy = function()
			TopBar.setReserve(0)
			root:Destroy()
		end,
	}
end

return SunsetHud
