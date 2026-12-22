--!strict
-- The packs' lettering and their button, the same on TODAY's banner and the
-- PASSES cards (the owner, 2026-12-22: "see what else you can do next with
-- the text on the cards and the button ... just needs better styling as
-- looks kind of robotic": it was one white face, one weight, one size):
--   name   the pack's, large, in its own metal, light at its head
--   buy    the price, large, with Roblox's own sign; one that leads on to
--          the showroom has an arrow, past a leaning hairline
-- (A thing's name in two weights is Prize.words.) Colours: Theme.pack.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Button = require(script.Parent:WaitForChild("Button"))

local PackType = {}

-- The button: its price and arrow, of its height; the arrow's room, too.
local B = { price = 0.62, arrow = 0.8, room = 0.72, line = 0.5 }
-- The name's shadow: how far down, of its size.
local DROP = 0.025

function PackType.name(parent: Instance, id: string, text: string, size: number): Frame
	local metal = Theme.pack[id] or Theme.pack.starter
	local root = Make.frame(parent, "Name")
	local function layer(name: string, color: Color3): TextLabel
		local l = Make.text(root, name, text, Theme.type.hero, color)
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
	set: (id: string, text: string, owned: boolean) -> (),
}

-- `leads`: to the showroom, not to the purchase itself.
function PackType.buy(parent: Instance, w: number, h: number, leads: boolean, onActivated: () -> ()): Buy
	local b = Button.new(parent, {
		text = "",
		kind = "primary",
		width = w,
		height = h,
		style = { font = Theme.type.button.font, size = math.floor(h * B.price) },
		soft = true,
		raised = true,
		sound = "",
		onActivated = onActivated,
	})
	local room = math.floor(h * B.room)
	local lean = Make.bannerLean(h)
	local arrow = Make.text(b.root, "Arrow", "›", Theme.type.hero)
	arrow.TextSize = math.floor(h * B.arrow)
	arrow.TextXAlignment = Enum.TextXAlignment.Center
	arrow.TextTruncate = Enum.TextTruncate.None
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Size = UDim2.fromOffset(room, h)
	-- (The sign stands on the letters' foot line, not in the middle.)
	arrow.Position = UDim2.new(1, -math.floor(lean / 2), 0.5, -Theme.raisedLift - math.floor(h * 0.05))
	local line = Make.frame(b.root, "Line", Color3.new(1, 1, 1), 0.6)
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.new(1, -room - math.floor(lean / 2), 0.5, -Theme.raisedLift)
	line.Size = UDim2.fromOffset(1, math.floor(h * B.line))
	line.Rotation = math.deg(math.atan2(Make.bannerLean(1), 1))
	return {
		button = b,
		set = function(id: string, text: string, owned: boolean)
			local tone = (Theme.pack[id] or Theme.pack.starter).buy
			b.setKind(if owned then "secondary" else "primary")
			b.setTone(if owned then nil else tone)
			b.setText(text)
			-- The price stands in the middle of what the arrow leaves.
			local on = leads and not owned
			b.label.Size = if on then UDim2.new(1, -room - math.floor(lean / 2), 1, 0) else UDim2.fromScale(1, 1)
			arrow.Visible, line.Visible = on, on
			arrow.TextColor3, line.BackgroundColor3 = tone.ink, tone.ink
		end,
	}
end

return PackType
