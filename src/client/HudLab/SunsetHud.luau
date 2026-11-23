--!strict
-- SUNSET's driving HUD (Versions.luau), the overhaul's: what the owner
-- picked off the HUD concepts on 2026-11-12, piece by piece
-- (assets/generated/ui/hud; UI_SYSTEM.md "The driving HUD"):
--
--   Speed   one of SunsetSpeedos' (BARS, DIAL, ARC: the owner's crops, to
--           switch between in Settings).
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
local R = require(HudLab:WaitForChild("Readouts"))
local SunsetTop = require(HudLab:WaitForChild("SunsetTop"))
local SunsetSpeedos = require(HudLab:WaitForChild("SunsetSpeedos"))
local Desk = require(HudLab:WaitForChild("Desk"))
local KeyGuide = require(HudLab:WaitForChild("KeyGuide"))
local Client = HudLab.Parent
local Make = require(Client:WaitForChild("UI"):WaitForChild("Make"))
local TopBar = require(Client:WaitForChild("TopBar"))

local SunsetHud = {}

local K = {
	-- The score's block: its height is the cash's; these are shares of it.
	points = 0.58, -- the points' lettering
	chipH = 0.52, -- the multiplier's light block
	chipText = 0.38,
	-- The top row's other looks (TopBar.look().score; the owner's picks of
	-- 2026-11-22, concepts topbar4 C and G): the multiplier bare beside the
	-- points, and the points with no block at all, larger.
	multBare = 0.46,
	pointsBare = 0.86,
	-- How far the bare multiplier's words are pushed down their line, so
	-- they stand on the large points' baseline and do not read as a power.
	multDrop = 0.24,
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
local function edge(t: TextLabel): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = Theme.color.ground
	s.Thickness = 1.5
	s.Transparency = 0.45
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = t
	return s
end

------------------------------------------------------------------------

function SunsetHud.build(gui: ScreenGui, touch: boolean): any
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local root = W.frame(gui, "SunsetHud")
	root.Size = UDim2.fromScale(1, 1)

	local updateSpeed = SunsetSpeedos.build(root, touch)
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

	-- The score as the top row's look has it: its block with the multiplier
	-- on a light chip ("block"), the multiplier bare beside the points
	-- ("plain"), or no block, the points large on the scene with a dark
	-- edge ("bare"). The chain's line stays under all three: it is the one
	-- thing that says how long the chain has left.
	local pointsEdge, multEdge = edge(points), edge(mult)
	local function applyLook()
		local kind = TopBar.look().score
		local bare = kind == "bare"
		back.Visible = not bare
		chipBack.Visible = kind == "block"
		mult.TextColor3 = if kind == "block" then Theme.color.ink elseif bare then Theme.color.gold else Theme.color.text
		mult.TextSize = math.floor(h * (if kind == "block" then K.chipText else K.multBare))
		points.TextSize = math.floor(h * (if bare then K.pointsBare else K.points))
		pointsEdge.Enabled = bare
		multEdge.Enabled = bare
		-- Off its chip the multiplier takes the whole line's height.
		local multH = if kind == "block" then chipH else h
		chip.Size = UDim2.fromOffset(0, multH)
		mult.Size = UDim2.fromOffset(0, multH)
		local multPad = mult:FindFirstChildOfClass("UIPadding")
		if multPad then
			multPad.PaddingTop = UDim.new(0, if bare then math.floor(h * K.multDrop) else 0)
		end
		-- With no block the chain's line has no ground of its own: only its
		-- gold shows.
		track.BackgroundTransparency = if bare then 1 else 0
	end
	applyLook()
	local lookConn = TopBar.lookChanged(applyLook)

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
			lookConn:Disconnect()
			TopBar.setReserve(0)
			root:Destroy()
		end,
	}
end

return SunsetHud
