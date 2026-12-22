--!strict
-- The top left of a pack's showroom: BACK, and a small banner for each pack
-- (the owner, 2026-12-23, of a white slanted BACK beside two square blocks:
-- "for the back/starter/vip buttons. style them way better"). All of them
-- lean as the store's banner does and share one dark, one line and one
-- shape. A pack's is its own car, cut close, with its name in its own metal, so it is known without reading; the one you are in is
-- bright inside a gold line, the other stands in the dusk.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(UI.Parent:WaitForChild("Hover"))
local PackType = require(script.Parent:WaitForChild("PackType"))

local PackTabs = {}

-- A pack's button: its width over its height (its picture's own).
PackTabs.ASPECT = Make.art.packTabSize.X / Make.art.packTabSize.Y

-- Shares of a button's height, but for the lines (px).
local K = {
	line = 1.5, gold = 2.5,
	-- The shadow under it: how far down (px), how see-through.
	drop = 3, dropAlpha = 0.5,
	name = 0.42, pad = 0.2,
	-- How much of a pack's picture shows: not picked, under the pointer.
	dusk = 0.5, over = 0.75,
	-- BACK's arrow: an arm's length and thickness, and the word.
	arm = 0.27, thick = 3, word = 0.44, gap = 0.2,
}
-- A capital's width, of its size.
local EM = 0.5
local GOLD = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#FFF1CF")),
	ColorSequenceKeypoint.new(0.45, Theme.color.gold),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#B57A2E")),
})

-- The press, over all of it, at least a finger high.
local function presses(root: Frame, h: number, on: () -> (), over: (o: boolean) -> ())
	local scale = Make.scale(root)
	local b = Instance.new("TextButton")
	b.Name = "Press"
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	local reach = math.max(0, math.ceil((Theme.minTarget - h) / 2))
	b.Position = UDim2.fromOffset(0, -reach)
	b.Size = UDim2.new(1, 0, 1, 2 * reach)
	b.ZIndex = 10
	b.Parent = root
	b.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Motion.press(scale, true)
		end
	end)
	b.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
			Motion.press(scale, false)
		end
	end)
	b.Activated:Connect(on)
	Hover.watch(b, over)
end

-- BACK: the dark block in a thin line, its arrow gold.
function PackTabs.back(parent: Instance, text: string, w: number, h: number, on: () -> ()): Frame
	local root = Make.frame(parent, "Back")
	root.Size = UDim2.fromOffset(w, h)
	local function block(name: string, inset: number, y: number, z: number, color: Color3, alpha: number): ImageLabel
		local i = Make.image(root, name, Make.art.packTabMask, color, alpha)
		i.ScaleType = Enum.ScaleType.Slice
		i.SliceCenter = Make.art.packTabSlice
		i.SliceScale = (h - 2 * inset) / Make.art.packTabSize.Y
		i.Position = UDim2.fromOffset(inset, inset + y)
		i.Size = UDim2.fromOffset(w - 2 * inset, h - 2 * inset)
		i.ZIndex = z
		return i
	end
	block("Drop", 0, K.drop, 1, Theme.color.ground, K.dropAlpha)
	local line = block("Line", 0, 0, 2, Theme.color.line, 0)
	local face = block("Face", K.line, 0, 3, Theme.color.block, 0)

	local size = math.floor(h * K.word)
	local arm = math.floor(h * K.arm)
	local gap = math.floor(h * K.gap)
	local wide = #text * size * EM
	local x = (w - (arm * 0.7 + gap + wide)) / 2
	local off = (arm - K.thick) * 0.3536
	for i, turn in { -45, 45 } do
		local bar = Make.frame(root, "Arm" .. i, Theme.color.gold, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.new(0, x + arm * 0.35, 0.5, if i == 1 then -off else off)
		bar.Size = UDim2.fromOffset(arm, K.thick)
		bar.Rotation = turn
		bar.ZIndex = 4
		Make.corner(bar, 2)
	end
	local word = Make.text(root, "Word", text, Theme.type.hero)
	word.TextSize = size
	word.TextTruncate = Enum.TextTruncate.None
	word.Position = UDim2.fromOffset(math.floor(x + arm * 0.7 + gap), 0)
	word.Size = UDim2.new(0, math.ceil(wide), 1, 0)
	word.ZIndex = 4

	presses(root, h, on, function(over: boolean)
		face.ImageColor3 = if over then Theme.color.panelHi else Theme.color.block
		line.ImageColor3 = if over then Theme.color.gold else Theme.color.line
	end)
	return root
end

-- A pack's own: `picked` is the one you are in, whose press does nothing.
function PackTabs.pack(parent: Instance, id: string, name: string, h: number, picked: boolean, on: () -> ()): Frame
	local w = math.floor(h * PackTabs.ASPECT + 0.5)
	local root = Make.frame(parent, "Pack_" .. id)
	root.Size = UDim2.fromOffset(w, h)
	local function whole(layer: string, image: string, z: number, grow: number, y: number, color: Color3?, alpha: number?): ImageLabel
		local i = Make.image(root, layer, image, color, alpha)
		i.Position = UDim2.fromOffset(-grow, y - grow)
		i.Size = UDim2.fromOffset(w + 2 * grow, h + 2 * grow)
		i.ZIndex = z
		return i
	end
	local mask = Make.art.packTabMask
	local thick = if picked then K.gold else K.line
	whole("Drop", mask, 1, thick, K.drop, Theme.color.ground, K.dropAlpha)
	local line = whole("Line", mask, 2, thick, 0, if picked then Color3.new(1, 1, 1) else Theme.color.line)
	if picked then
		local g = Instance.new("UIGradient")
		g.Color = GOLD
		g.Rotation = 90
		g.Parent = line
	end
	whole("Ground", mask, 3, 0, 0, Theme.color.ground)
	local scene = whole("Scene", Make.art.packTab[id], 4, 0, 0)
	local size = math.floor(h * K.name)
	local word = PackType.name(root, id, name, size)
	word.AnchorPoint = Vector2.new(0, 0.5)
	word.Position = UDim2.fromOffset(math.floor(Make.bannerLean(h) / 2 + h * K.pad), math.floor(h / 2))
	word.Size = UDim2.fromOffset(w * 0.6, size)
	word.ZIndex = 5

	local function paint(over: boolean)
		local show = if picked then 1 elseif over then K.over else K.dusk
		scene.ImageTransparency = 1 - show
		if not picked then
			line.ImageColor3 = if over then Theme.color.gold else Theme.color.line
		end
	end
	paint(false)
	if not picked then
		presses(root, h, on, paint)
	end
	return root
end

return PackTabs
