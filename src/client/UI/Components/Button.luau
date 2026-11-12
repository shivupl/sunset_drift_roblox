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
}
export type Button = {
	root: ImageButton,
	label: TextLabel,
	setText: (text: string) -> (),
	setKind: (kind: Kind) -> (),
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

	local b = Instance.new("ImageButton")
	b.Name = "Button"
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Image = Make.art.slant
	b.ScaleType = Enum.ScaleType.Slice
	b.SliceCenter = Make.art.slantSlice
	b.SliceScale = props.height / Make.art.slantHeight
	b.Size = UDim2.fromOffset(props.width, props.height)
	-- A dark kind is smoked glass; the orange and the light ones stay solid.
	Make.sheen(b)
	local label = Make.text(b, "Label", props.text, props.style or Theme.type.button)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.RichText = true
	label.TextTruncate = Enum.TextTruncate.None
	local scale = Make.scale(b)
	b.Parent = parent

	local function paint()
		local lit = held and kind ~= "primary"
		local fill = if lit then Theme.color.gold elseif over and enabled then OVER[kind] else FILL[kind]
		b.ImageColor3 = fill
		b.ImageTransparency = if enabled then (if kind == "quiet" then Theme.alpha.panel elseif kind == "block" then Theme.alpha.block else 0) else Theme.alpha.off
		label.TextColor3 = if not enabled then Theme.color.textOff elseif lit then Theme.color.goldInk else INK[kind]
		label.TextTransparency = 0
	end
	paint()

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
