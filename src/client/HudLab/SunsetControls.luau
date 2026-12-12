--!strict
-- SUNSET's phone controls (Versions.luau): layout D's places and behaviour
-- (LayoutD: the owner's own layout, the steer pad that works as the arrow
-- keys do, a NATL over each arrow, HAND over the brake), drawn as the owner
-- picked off the HUD concepts on 2026-11-12: "i like how sleak the controls
-- are here, not obstrucing anything". Nothing has a body: the arrows are
-- bare chevrons, the pedals flat plates the road shows through (their holes
-- are holes), HAND and the NATL pair their icons alone (HAND on a plate of
-- the pedals' glass was tried first: a grey slab beside the brake, its dark
-- icon lost over the road). Under a thumb a control fills in; lit (HAND held, the side the car
-- is up on) it turns sand gold. No halo, no shading.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local HudLab = script.Parent
local W = require(HudLab:WaitForChild("Widgets"))
local Motion = require(HudLab:WaitForChild("Motion"))
local Art = require(HudLab:WaitForChild("Art"))
local SunsetArt = require(HudLab:WaitForChild("SunsetArt"))
local LayoutD = require(HudLab:WaitForChild("LayoutD"))

local SunsetControls = {}

local K = {
	-- How see-through a control is with no thumb on it, and under one. The
	-- concept's plates and arrows are a pale wash over the road (about 0.6);
	-- held they fill most of the way, never to a solid white slab.
	rest = 0.58,
	held = 0.12,
	-- A plate's wash is paler than a bare arrow's: it covers more road.
	plateRest = 0.68,
	plateHeld = 0.25,
	-- HAND's plate: its corners as a share of its side (the pedals' are 52
	-- of 400).
	plateCorner = 0.16,
	-- An icon's share of its button: the chevron fills its box, HAND's and
	-- NATL's icons sit in theirs as they did on the round buttons.
	chevron = 0.86,
	icon = 0.6,
	-- How far a press shrinks a control.
	press = 0.07,
	-- The NATL pair under HAND's line, a share of the height (6 px on a
	-- phone): room for the top row's left column, which the owner wanted
	-- lower (2026-12-07). They end just above the steering pad.
	natlDrop = 0.015,
	-- HAND under its old line, a share of the height (11 px on a phone).
	-- The owner, 2026-12-11: "move the parking brake button just a bit
	-- lower". Its box still ends 0.055 above the brake's plate.
	handDrop = 0.03,
	-- A second HAND on the steering side, in the right NATL's place, while
	-- the car stands (the owner, 2026-12-11: "also add to right side as
	-- well while stopped (in place of natl while car is stopped"): the
	-- thumb on the gas cannot reach the one over the brake. It shows under
	-- this speed and stays while a thumb holds it; NATL has the place from
	-- twoWheel.minLiftSpeedKmh (90), so the two never meet.
	handStillKmh = 8,
}

-- The pedals' size against layout D's (0.2 x 0.5 and 0.37 x 0.23 of the
-- screen's height). The owner, 2026-11-12, of them on their phone: "the
-- pedals here can be reduced in size". At 0.75 the gas is 53 x 133 px and
-- the brake 98 x 62 there, still more than a finger's target each way.
-- SunsetHud reads it: the speed arc takes the room they give back.
SunsetControls.PEDAL = 0.75

local function place(o: GuiObject, x: number, y: number, w: number, h: number)
	o.AnchorPoint = Vector2.new(0.5, 0.5)
	o.Position = UDim2.fromScale(x, y)
	o.Size = UDim2.fromScale(w, h)
end

type Glass = {
	root: Frame,
	setLit: (on: boolean) -> (),
	setShown: (on: boolean) -> (),
	setDown: (on: boolean) -> (),
	update: (dt: number) -> (),
}

type GlassProps = {
	image: string,
	-- A cell of an icon sheet (offset, size); nil: the whole image.
	rect: { offset: Vector2, size: Vector2 }?,
	share: number, -- the icon's share of the button
	turn: number?, -- degrees
	plate: boolean, -- a glass plate under the icon (HAND)
	onPress: ((boolean) -> ())?,
}

-- A control with no body: its icon, on a glass plate or on nothing. Its
-- hit box is the whole button. onPress(true) as a thumb lands, (false) as
-- it lifts; with none it takes no touches and setDown shows it held.
local function glass(parent: Instance, name: string, t: W.Tracker, props: GlassProps): Glass
	local root = W.frame(parent, name)
	local body = W.frame(root, "Body")
	body.Size = UDim2.fromScale(1, 1)
	local scale = Instance.new("UIScale")
	scale.Parent = body
	local plate: Frame? = nil
	if props.plate then
		local p = W.frame(body, "Plate", Theme.color.text, K.plateRest)
		p.Size = UDim2.fromScale(1, 1)
		W.corner(p, UDim.new(K.plateCorner, 0))
		plate = p
	end
	local ico = W.image(body, "Icon", props.image)
	local rect = props.rect
	if rect then
		ico.ImageRectOffset = rect.offset
		ico.ImageRectSize = rect.size
	end
	ico.Size = UDim2.fromScale(props.share, props.share)
	W.at(ico, 0.5, 0.5)
	ico.Rotation = props.turn or 0
	ico.ZIndex = 2

	local isDown, lit, shown = false, false, true
	local press = Motion.spring(0, 10, 0.7)
	local glow = Motion.spring(0, 8, 1)
	local vis = Motion.spring(1, 7, 1)
	local function setDown(on: boolean)
		isDown = on
	end
	local tap = props.onPress
	if tap then
		W.claim(t, root, function()
			if not shown or isDown then
				return
			end
			setDown(true)
			tap(true)
		end, nil, function()
			if isDown then
				setDown(false)
				tap(false)
			end
		end)
	end

	local function update(dt: number)
		local d = math.clamp(Motion.step(press, if isDown then 1 else 0, dt), 0, 1)
		local g = math.clamp(Motion.step(glow, if lit then 1 else 0, dt), 0, 1)
		local v = math.clamp(Motion.step(vis, if shown then 1 else 0, dt), 0, 1)
		root.Visible = v > 0.02
		scale.Scale = (1 - K.press * d) * (0.85 + 0.15 * v)
		local on = math.max(d, g)
		local p = plate
		if p then
			-- On a plate the icon is ink: cut out of the glass.
			local a = K.plateRest + (K.plateHeld - K.plateRest) * on
			p.BackgroundTransparency = a + (1 - a) * (1 - v)
			p.BackgroundColor3 = Theme.color.text:Lerp(Theme.color.gold, g)
			ico.ImageColor3 = Theme.color.ink
			ico.ImageTransparency = (0.35 - 0.3 * on) + (0.65 + 0.3 * on) * (1 - v)
		else
			local a = K.rest + (K.held - K.rest) * on
			ico.ImageColor3 = Theme.color.text:Lerp(Theme.color.gold, g)
			ico.ImageTransparency = a + (1 - a) * (1 - v)
		end
	end
	return {
		root = root,
		setLit = function(on: boolean)
			lit = on
		end,
		setShown = function(on: boolean)
			shown = on
			if not on and isDown then
				-- A control that goes away under a thumb lets go.
				isDown = false
				if tap then
					tap(false)
				end
			end
		end,
		setDown = setDown,
		update = update,
	}
end

function SunsetControls.build(gui: ScreenGui, api: any): any
	-- Keep out of a notch and the home bar.
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local P = LayoutD.PLACES
	local t = W.tracker()
	-- A CanvasGroup, so CLEAR UI can stop drawing every control at once
	-- (setHidden) while each one still takes its thumb.
	local root = Instance.new("CanvasGroup")
	root.Name = "SunsetControls"
	root.BorderSizePixel = 0
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Parent = gui
	local left = LayoutD.corner(root, "Left", false)
	local right = LayoutD.corner(root, "Right", true)
	local eb, er = LayoutD.EDGE_B, LayoutD.EDGE_R
	local gasW, gasH = P.gasW * SunsetControls.PEDAL, P.gasH * SunsetControls.PEDAL
	local brakeW, brakeH = P.brakeW * SunsetControls.PEDAL, P.brakeH * SunsetControls.PEDAL
	local all: { Glass } = {}
	local function add(g: Glass): Glass
		table.insert(all, g)
		return g
	end
	local function cell(i: number): { offset: Vector2, size: Vector2 }
		return { offset = Vector2.new((i % 4) * P.iconCell, (i // 4) * P.iconCell), size = Vector2.new(P.iconCell, P.iconCell) }
	end

	-- Steering: the two chevrons are one pad (LayoutD's: the side of it the
	-- thumb is on now is the direction, as the arrow keys).
	local steer = 0
	local side = 0
	local steerL = add(glass(left, "SteerLeft", t, { image = SunsetArt.chevron, share = K.chevron, plate = false }))
	local steerR = add(glass(left, "SteerRight", t, { image = SunsetArt.chevron, share = K.chevron, turn = 180, plate = false }))
	local xL = P.steerX + P.big / 2
	local xR = xL + P.big + P.gap
	local steerY = 1 - P.steerB - P.big / 2
	place(steerL.root, xL, steerY, P.big, P.big)
	place(steerR.root, xR, steerY, P.big, P.big)
	local pad = W.frame(left, "SteerPad")
	pad.ZIndex = 6
	local padL, padR = P.steerX - 0.02, xR + P.big / 2 + 0.03
	local padTop = steerY - P.big / 2 - 0.02
	pad.Position = UDim2.fromScale(padL, padTop)
	pad.Size = UDim2.fromScale(padR - padL, 1 - padTop)
	local function steerAt(p: Vector2)
		local split = left.AbsolutePosition.X + left.AbsoluteSize.Y * (xL + xR) / 2
		side = if p.X < split then -1 else 1
		steerL.setDown(side < 0)
		steerR.setDown(side > 0)
	end
	W.claim(t, pad, steerAt, steerAt, function()
		side = 0
		steerL.setDown(false)
		steerR.setDown(false)
	end)

	-- A NATL over each arrow, once the car can lift.
	local rowY = steerY - P.big / 2 - P.gap - P.natl / 2
	local natlL = add(glass(left, "NatlLeft", t, {
		image = Art.icons,
		rect = cell(P.icon.natlL),
		share = K.icon + 0.2,
		plate = false,
		onPress = function(down: boolean)
			api.leanLeft(down)
		end,
	}))
	local natlR = add(glass(left, "NatlRight", t, {
		image = Art.icons,
		rect = cell(P.icon.natlR),
		share = K.icon + 0.2,
		plate = false,
		onPress = function(down: boolean)
			api.leanRight(down)
		end,
	}))
	place(natlL.root, xL, rowY + K.natlDrop, P.natl, P.natl)
	place(natlR.root, xR, rowY + K.natlDrop, P.natl, P.natl)
	natlL.setShown(false)
	natlR.setShown(false)

	-- The pedals, and HAND over the brake.
	local function skin(image: string, minValue: number): W.PedalSkin
		return { image = image, minValue = minValue, depth = 0.04, rest = K.plateRest, held = K.plateHeld, color = Theme.color.text }
	end
	local gas = W.pedal(right, "Gas", skin(SunsetArt.pedalGas, 0.45), t, function(v: number)
		api.throttle(v)
	end)
	place(gas.root, 1 - er - gasW / 2, 1 - eb - gasH / 2, gasW, gasH)
	local brakeX = 1 - er - gasW - P.gap - brakeW / 2
	local brake = W.pedal(right, "Brake", skin(SunsetArt.pedalBrake, 0.5), t, function(v: number)
		api.brake(v)
	end)
	place(brake.root, brakeX, 1 - eb - brakeH / 2, brakeW, brakeH)
	-- Two HANDs, one lever: either thumb holds it, both light.
	local hand: Glass
	local handStill: Glass
	local heldRight, heldStill = false, false
	local function pull()
		local on = heldRight or heldStill
		api.handbrake(on)
		hand.setLit(on)
		handStill.setLit(on)
	end
	hand = add(glass(right, "Hand", t, {
		image = Art.icons,
		rect = cell(P.icon.hand),
		share = K.icon + 0.2,
		plate = false,
		onPress = function(down: boolean)
			heldRight = down
			pull()
		end,
	}))
	place(hand.root, brakeX, rowY + K.handDrop, P.big, P.big)
	handStill = add(glass(left, "HandStill", t, {
		image = Art.icons,
		rect = cell(P.icon.hand),
		share = K.icon + 0.2,
		plate = false,
		onPress = function(down: boolean)
			heldStill = down
			pull()
		end,
	}))
	place(handStill.root, xR, rowY + K.natlDrop, P.natl, P.natl)
	local natlReady = false

	return {
		update = function(dt: number)
			local want = side
			-- Back toward centre (or across it) at the faster rate.
			local back = want == 0 or (steer ~= 0 and math.sign(want) ~= math.sign(steer))
			local rate = if back then P.steerBack else P.steerOut
			if api.rawArrows() then
				-- The kit drive's arrows: the press as it is; its rack ramps.
				steer = want
			else
				steer = if steer < want then math.min(want, steer + rate * dt) else math.max(want, steer - rate * dt)
			end
			api.steer(steer)
			gas.update(dt)
			brake.update(dt)
			for _, g in all do
				g.update(dt)
			end
		end,
		setSpeed = function(kmh: number)
			handStill.setShown(not natlReady and (heldStill or math.abs(kmh) < K.handStillKmh))
		end,
		setHidden = function(on: boolean)
			root.GroupTransparency = if on then 1 else 0
		end,
		setNatl = function(ready: boolean, upSide: number)
			natlReady = ready
			natlL.setShown(ready)
			natlR.setShown(ready)
			natlL.setLit(upSide < 0)
			natlR.setLit(upSide > 0)
		end,
		destroy = function()
			W.release(t)
			root:Destroy()
		end,
	}
end

return SunsetControls
