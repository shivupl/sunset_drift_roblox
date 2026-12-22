--!strict
-- The packs' lettering and their button, the same on TODAY's banner and the
-- PASSES cards (the owner, 2026-12-22: "see what else you can do next with
-- the text on the cards and the button ... just needs better styling as
-- looks kind of robotic": it was one white face, one weight, one size):
--   name   the pack's, large, in its own metal, light at its head
--   buy    the price, large, with Roblox's own sign, on the store's own
--          raised button (OPEN FREE's orange), its sides leaning as the
--          banner's do. For a day it had a tone per pack, a light on its rim
--          and an arrow; the owner, 2026-12-23: "button is a bit too different".
-- (A thing's name in two weights is Prize.words.) Colours: Theme.pack.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Button = require(script.Parent:WaitForChild("Button"))

local PackType = {}

-- The price's size, of the button's height.
local PRICE = 0.6
-- The name's shadow: how far down, of its size.
local DROP = 0.025
-- The Arabic beside it, of its size.
local ARABIC = 0.8

-- `arabic`: after it, in the same metal, a little smaller.
function PackType.name(parent: Instance, id: string, text: string, size: number, arabic: string?): Frame
	local said = if arabic then `{text} <font size="{math.floor(size * ARABIC)}">{arabic}</font>` else text
	local metal = Theme.pack[id] or Theme.pack.starter
	local root = Make.frame(parent, "Name")
	local function layer(name: string, color: Color3): TextLabel
		local l = Make.text(root, name, said, Theme.type.hero, color)
		l.RichText = true
		l.TextSize = size
		l.TextTruncate = Enum.TextTruncate.None
		l.Size = UDim2.fromScale(1, 1)
		return l
	end
	local shadow = layer("Shadow", Theme.color.ground)
	shadow.TextTransparency = 0.6
	shadow.Position = UDim2.fromOffset(0, math.max(1, math.floor(size * DROP + 0.5)))
	local face = layer("Face", Color3.new(1, 1, 1))
	face.ZIndex = 2
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	-- (Capitals fill the middle seven tenths of their line.)
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, metal.head),
		ColorSequenceKeypoint.new(0.2, metal.head),
		ColorSequenceKeypoint.new(0.52, metal.mid),
		ColorSequenceKeypoint.new(0.84, metal.foot),
		ColorSequenceKeypoint.new(1, metal.foot),
	})
	g.Parent = face
	return root
end

export type Buy = {
	button: Button.Button,
	-- `owned`: the pack is theirs, and `text` says so.
	set: (text: string, owned: boolean) -> (),
}

function PackType.buy(parent: Instance, w: number, h: number, onActivated: () -> ()): Buy
	local b = Button.new(parent, {
		text = "",
		kind = "primary",
		width = w,
		height = h,
		style = { font = Theme.type.button.font, size = math.floor(h * PRICE) },
		soft = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = onActivated,
	})
	return {
		button = b,
		set = function(text: string, owned: boolean)
			b.setKind(if owned then "secondary" else "primary")
			b.setText(text)
		end,
	}
end

return PackType
