--!strict
-- A small banner for each pack, at the right of a pack's showroom, to go
-- between them (the owner, 2026-12-23, of square blocks beside BACK: "style
-- them way better", then "put it on the right side and put some kind of cool
-- effect on the vip button"). Each leans as the store's banner does and is
-- the pack's own car, cut close, with its name in its own metal, so it is
-- known without reading; the one you are in is inside a gold line.
-- The VIP's is alive in both states: its car shoots the Shabah's blue flame
-- past the button's edge, its tail lamps answering (PackLife), and a light
-- runs round its line, as on its PASSES card. Under Reduce Motion the flame
-- burns still and the light stands.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(UI.Parent:WaitForChild("Hover"))
local PackType = require(script.Parent:WaitForChild("PackType"))
local PackCar = require(script.Parent:WaitForChild("PackCar"))
local PackLife = require(script.Parent:WaitForChild("PackLife"))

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
	-- The same of a living one: dimmer than this its flame looked put out.
	alive = 0.85,
	-- The light on a living one's line: seconds a round.
	round = 4,
}
-- The packs whose button lives.
local LIVES: { [string]: boolean } = { vip = true }
local GOLD = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#FFF1CF")),
	ColorSequenceKeypoint.new(0.45, Theme.color.gold),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#B57A2E")),
})
-- A living one's line, the light in its middle: picked, and not.
local function run(rest: Color3, near: Color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, rest),
		ColorSequenceKeypoint.new(0.34, near),
		ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.66, near),
		ColorSequenceKeypoint.new(1, rest),
	})
end
local RUN = { picked = run(Color3.fromHex("#9A6A2A"), Theme.color.gold), other = run(Theme.color.line, Color3.fromHex("#9A6A2A")) }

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
	local lives = LIVES[id] == true
	local thick = if picked or lives then K.gold else K.line
	whole("Drop", mask, 1, thick, K.drop, Theme.color.ground, K.dropAlpha)
	local line = whole("Line", mask, 2, thick, 0, if picked or lives then Color3.new(1, 1, 1) else Theme.color.line)
	if picked or lives then
		local g = Instance.new("UIGradient")
		g.Color = if not lives then GOLD elseif picked then RUN.picked else RUN.other
		g.Rotation = if lives then 35 else 90
		g.Parent = line
		if lives and not Motion.calm() then
			TweenService:Create(g, TweenInfo.new(K.round, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 395 }):Play()
		end
	end
	whole("Ground", mask, 3, 0, 0, Theme.color.ground)
	-- (A drawn one is dimmed by a shade laid over it, a picture by itself.)
	local drawn = PackCar.has(id)
	local scene: ImageLabel
	if drawn then
		PackCar.scene(whole("Scene", mask, 4, 0, 0, Theme.color.ground), id, "tab")
		scene = whole("Dusk", mask, 5, 0, 0, Theme.color.ground)
	else
		scene = whole("Scene", Make.art.packTab[id], 4, 0, 0)
	end
	if lives then
		PackLife.new(root, id, "tab", 5).set(true)
	end
	local size = math.floor(h * K.name)
	local word = PackType.name(root, id, name, size)
	word.AnchorPoint = Vector2.new(0, 0.5)
	word.Position = UDim2.fromOffset(math.floor(Make.bannerLean(h) / 2 + h * K.pad), math.floor(h / 2))
	word.Size = UDim2.fromOffset(w * 0.6, size)
	word.ZIndex = 6

	local function paint(over: boolean)
		local show = if picked or (lives and over) then 1 elseif lives then K.alive elseif over then K.over else K.dusk
		scene.ImageTransparency = if drawn then show else 1 - show
		if not picked and not lives then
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
