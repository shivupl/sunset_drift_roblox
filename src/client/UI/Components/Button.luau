--!strict
-- The button: the slanted shape every action in the UI wears. Primary (the
-- sunset orange: one per screen), secondary, quiet, light (the light block
-- with dark words, for a second action over a picture), and off. It dips under
-- a press and comes back, lifts under a PC's pointer, and sounds when it
-- acts (Theme.motion, Theme.sound). `onHold` makes it a held button (REV):
-- it reports down and up instead of a click.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Fade = require(UI:WaitForChild("Fade"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local Button = {}

export type Kind = "primary" | "secondary" | "quiet" | "light" | "block"
export type Props = {
	text: string,
	kind: Kind?,
	width: number,
	height: number,
	style: Theme.TextStyle?,
	-- The sound of it acting (a Theme.sound key); "" for none.
	sound: string?,
	onActivated: (() -> ())?,
	onHold: ((down: boolean) -> ())?,
	-- Rounder corners, as a finger-high block in the picked frames has
	-- (Make.round; the first plate's ROLL, seq_B_pick).
	round: boolean?,
	-- The orange as those frames paint it: lighter at its top than its foot
	-- (Make.fall), and when off still orange, faded, its words too, so it
	-- reads as the action to come. Only while it is primary.
	face: { top: Color3, foot: Color3 }?,
	-- Its sides parallel to the store's banner (Make.chip's "button"), for a
	-- button that stands on that banner's panel.
	banner: boolean?,
	-- Its sides parallel to the PLATES poster's (Make.art.chipPoster), for
	-- the button that stands on that poster.
	poster: boolean?,
	-- Not slanted: a rounded block, for an action that fills the foot of a
	-- straight panel (the garage's sheets; the owner, 2026-11-20: "but
	-- straight not slanted").
	straight: boolean?,
	-- Raised as the left menu's buttons are (Theme.raised), while it is the
	-- orange or the light kind: a face over a darker lip, `lift` px above the
	-- button's box. Off, the face fades where it stands and the lip goes.
	raised: boolean?,
	-- The raised orange in the store's colour instead (Fade).
	fade: boolean?,
	-- The banner's lean with rounder corners, lit along its top (the packs'
	-- button; the owner, 2026-12-22, of the plain one: "looks kind of
	-- robotic"). With `raised`.
	soft: boolean?,
	-- Raised in these colours instead of its kind's (the garage's BACK and
	-- REV in the garage's colours, GarageColors).
	tone: Theme.Raised?,
}
export type Button = {
	root: ImageButton,
	label: TextLabel,
	setText: (text: string) -> (),
	setKind: (kind: Kind) -> (),
	-- Other colours to be raised in; nil: its kind's.
	setTone: (tone: Theme.Raised?) -> (),
	-- Off: faded, silent, does nothing.
	setEnabled: (on: boolean) -> (),
	-- Lit as held (a key holding it, not a finger).
	setHeld: (on: boolean) -> (),
	shake: () -> (),
}

local FILL: { [string]: Color3 } = {
	primary = Theme.color.accent,
	secondary = Theme.color.panelHi,
	quiet = Theme.color.panel,
	-- The light block with dark words (the car menu's CUSTOMIZE, concept
	-- cars_C): a second action that must read over a picture.
	light = Theme.color.text,
	-- A header's dark block, all but solid (the phone garage's EXIT: the
	-- see-through quiet one was lost over the garage's wall sign, the
	-- owner's phone 2026-11-12).
	block = Theme.color.block,
}
local OVER: { [string]: Color3 } = {
	primary = Theme.color.accentHi,
	secondary = Theme.color.line,
	quiet = Theme.color.panelHi,
	light = Color3.new(1, 1, 1),
	block = Theme.color.panelHi,
}
local INK: { [string]: Color3 } = {
	primary = Theme.color.accentInk,
	secondary = Theme.color.text,
	quiet = Theme.color.textDim,
	light = Theme.color.ink,
	block = Theme.color.text,
}

function Button.new(parent: Instance, props: Props): Button
	local kind: Kind = props.kind or "secondary"
	local enabled = true
	local over = false
	local held = false
	local tone = props.tone

	local b = Instance.new("ImageButton")
	b.Name = "Button"
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.ScaleType = Enum.ScaleType.Slice
	if props.straight then
		b.Image = ""
		b.BackgroundTransparency = 0
		b.BorderSizePixel = 0
		Make.corner(b, Theme.radius.md)
	elseif props.poster then
		b.Image = Make.art.chipPoster
		b.SliceCenter = Make.art.chipPosterSlice
		b.SliceScale = props.height / Make.art.chipHeight
	elseif props.soft then
		b.Image = Make.art.chipSoft
		b.SliceCenter = Make.art.chipSoftSlice
		b.SliceScale = props.height / Make.art.chipHeight
	elseif props.banner then
		b.Image = Make.art.chipButton
		b.SliceCenter = Make.art.chipButtonSlice
		b.SliceScale = props.height / Make.art.chipHeight
	elseif props.round then
		b.Image = Make.art.round
		b.SliceCenter = Make.art.roundSlice
		b.SliceScale = props.height / Make.art.panelHeight
	else
		b.Image = Make.art.slant
		b.SliceCenter = Make.art.slantSlice
		b.SliceScale = props.height / Make.art.slantHeight
	end
	b.Size = UDim2.fromOffset(props.width, props.height)
	-- A dark kind is smoked glass; the orange and the light ones stay solid.
	-- A painted face is its own fall instead (one gradient to an image).
	local face = props.face
	local fall: UIGradient? = nil
	if face then
		fall = Make.fall(b, face.top, face.foot)
	else
		Make.sheen(b)
	end
	local label = Make.text(b, "Label", props.text, props.style or Theme.type.button)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.RichText = true
	label.TextTruncate = Enum.TextTruncate.None
	local scale = Make.scale(b)
	-- Raised: two blocks of the button's own shape under its words. (The
	-- button's own image cannot be the lip: its glass finish would let the
	-- road through it.)
	local lift = Theme.raisedLift
	local lip: GuiObject? = nil
	local top: GuiObject? = nil
	local fade = Instance.new("UIGradient")
	if props.raised then
		local function layer(name: string, z: number, y: number): GuiObject
			local l: GuiObject
			if props.straight then
				local f = Make.frame(b, name, Color3.new(1, 1, 1), 0)
				Make.corner(f, Theme.radius.md)
				l = f
			else
				local i = Make.image(b, name, b.Image)
				i.ScaleType = Enum.ScaleType.Slice
				i.SliceCenter = b.SliceCenter
				i.SliceScale = b.SliceScale
				l = i
			end
			l.ZIndex = z
			l.Position = UDim2.fromOffset(0, y)
			l.Size = UDim2.fromScale(1, 1)
			return l
		end
		lip = layer("Lip", -1, 0)
		local t = layer("Face", 0, -lift)
		fade.Parent = t
		top = t
		if props.soft then
			-- Light from above: over the face's upper half, and on its rim.
			local function light(name: string, image: string, from: number, to: number)
				local i = Make.image(t, name, image)
				i.ScaleType = Enum.ScaleType.Slice
				i.SliceCenter = b.SliceCenter
				i.SliceScale = b.SliceScale
				i.Size = UDim2.fromScale(1, 1)
				local g = Instance.new("UIGradient")
				g.Rotation = 90
				g.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, from),
					NumberSequenceKeypoint.new(to, 1),
					NumberSequenceKeypoint.new(1, 1),
				})
				g.Parent = i
			end
			light("Light", Make.art.chipSoft, 0.72, 0.55)
			light("Rim", Make.art.chipSoftRim, 0.25, 0.7)
		end
	end
	b.Parent = parent

	local function paint()
		local lit = held and kind ~= "primary"
		local painted = face ~= nil and kind == "primary"
		local fill = if lit then Theme.color.gold elseif over and enabled then OVER[kind] else FILL[kind]
		if painted and face then
			fill = if over and enabled then face.top:Lerp(Color3.new(1, 1, 1), 0.15) else face.top
		end
		if fall then
			fall.Enabled = painted
		end
		local sheer = if enabled then (if kind == "quiet" then Theme.alpha.panel elseif kind == "block" then Theme.alpha.block else 0) else Theme.alpha.off
		b.ImageColor3 = fill
		b.ImageTransparency = sheer
		if props.straight then
			b.BackgroundColor3 = fill
			b.BackgroundTransparency = sheer
		end
		label.TextColor3 = if painted then INK[kind] elseif not enabled then Theme.color.textOff elseif lit then Theme.color.goldInk else INK[kind]
		label.TextTransparency = if painted and not enabled then Theme.alpha.off else 0
		local l, t = lip, top
		if l and t then
			local r: Theme.Raised? = if props.fade and kind == "primary" then Fade.now() elseif tone then tone else Theme.raised[kind]
			l.Visible = r ~= nil and enabled
			t.Visible = r ~= nil
			label.Position = UDim2.fromOffset(0, if r then -lift else 0)
			if r then
				b.ImageTransparency = 1
				b.BackgroundTransparency = 1
				local white = Color3.new(1, 1, 1)
				local light = if over and enabled then 0.15 else 0
				fade.Rotation = r.turn
				fade.Color = ColorSequence.new(r.top:Lerp(white, light), r.foot:Lerp(white, light))
				local off = if enabled then 0 else Theme.alpha.off
				if props.straight then
					l.BackgroundColor3 = r.lip
					t.BackgroundTransparency = off
				else
					(l :: ImageLabel).ImageColor3 = r.lip;
					(t :: ImageLabel).ImageTransparency = off
				end
				label.TextColor3 = r.ink
				label.TextTransparency = off
			end
		end
	end
	paint()
	if props.fade then
		local wire = Fade.changed(paint)
		b.Destroying:Once(function()
			wire:Disconnect()
		end)
	end

	local pressed: InputObject? = nil
	local function setDown(on: boolean)
		Motion.press(scale, on)
		if props.onHold then
			held = on
			paint()
			props.onHold(on)
		end
	end
	b.InputBegan:Connect(function(input: InputObject)
		local t = input.UserInputType
		if enabled and (t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) then
			pressed = input
			setDown(true)
		end
	end)
	-- Let go anywhere: a finger that slid off still ends the press.
	local ended = UserInputService.InputEnded:Connect(function(input: InputObject)
		local p = pressed
		if p and (input == p or (p.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then
			pressed = nil
			setDown(false)
		end
	end)
	b.Activated:Connect(function()
		if not enabled or props.onHold then
			return
		end
		local s = props.sound
		if s ~= "" then
			Sound.play(s or "select")
		end
		local f = props.onActivated
		if f then
			f()
		end
	end)
	Hover.watch(b, function(o: boolean)
		if o and not over and enabled then
			Sound.play("tick")
		end
		over = o
		paint()
	end)
	b.Destroying:Once(function()
		ended:Disconnect()
		if held and props.onHold then
			props.onHold(false)
		end
	end)

	return {
		root = b,
		label = label,
		setText = function(text: string)
			label.Text = text
		end,
		setKind = function(k: Kind)
			kind = k
			paint()
		end,
		setTone = function(t: Theme.Raised?)
			tone = t
			paint()
		end,
		setEnabled = function(on: boolean)
			enabled = on
			paint()
		end,
		setHeld = function(on: boolean)
			if held ~= on then
				held = on
				Motion.press(scale, on)
				paint()
			end
		end,
		shake = function()
			Motion.shake(b)
		end,
	}
end

return Button
