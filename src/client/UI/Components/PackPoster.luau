--!strict
-- A pack's card on the store's PASSES (the owner, 2026-12-22: "in the store
-- itself it has to look way more appealing", and not bound to the slant). A
-- straight card that is nearly all picture: the pack's own place with its
-- real car standing in it, the name large at its head; at its foot the
-- three things it leads with, by name, how many more there are, and the
-- price beside them. (Until later that day it listed everything in the pack
-- in foil boxes: "it looks good but too crowded".) A tap anywhere opens the
-- showroom.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Button = require(script.Parent:WaitForChild("Button"))

local PackPoster = {}

export type Props = {
	id: string,
	width: number,
	height: number,
	title: string,
	-- What it leads with, and how many more things are in it.
	lead: { string },
	more: number,
	-- The letters in the longest of those names on any card beside this one.
	longest: number,
	buyHeight: number,
	onBuy: () -> (),
}
export type Card = {
	root: Frame,
	buy: Button.Button,
	set: (s: { owned: boolean, buy: string }) -> (),
	press: (down: boolean) -> (),
}

-- Shares of the card's height, and of its width where said.
local K = {
	nameY = 0.045, name = 0.17, nameW = 0.7,
	pad = 0.045, -- of the width
	-- The dark at the foot, and the words on it.
	dark = 0.52, foot = 0.045,
	line = 0.06, lineGap = 1.22, lineMax = 26,
	buyW = 0.4, -- of the width
	-- The scene behind (1024 x 706), its foot at the card's.
	sceneAspect = 1024 / 706,
}
-- Each pack's car on its card: the view, its width and middle of the card's
-- width, and where its near tyre stands, of the height.
local CARS: { [string]: { view: string, w: number, x: number, foot: number } } = {
	starter = { view = "front", w = 0.9, x = 0.52, foot = 0.65 },
	vip = { view = "back", w = 1.02, x = 0.53, foot = 0.65 },
}
local EM = 0.5

function PackPoster.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local root = Make.frame(parent, "PackPoster")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	-- The place, filling the card.
	local scene = Make.image(root, "Scene", Make.art.packPlace[props.id].scene)
	scene.Size = UDim2.fromScale(1, 1)
	scene.ScaleType = Enum.ScaleType.Stretch
	local wide = w / h
	if wide >= K.sceneAspect then
		local tall = 706 * K.sceneAspect / wide
		scene.ImageRectSize = Vector2.new(1024, tall)
		scene.ImageRectOffset = Vector2.new(0, (706 - tall) * 0.6)
	else
		local across = 1024 * wide / K.sceneAspect
		scene.ImageRectSize = Vector2.new(across, 706)
		scene.ImageRectOffset = Vector2.new((1024 - across) / 2, 0)
	end
	Make.corner(scene, Theme.radius.lg)
	Make.stroke(scene, Theme.color.gold, 1.5, 0.1)
	local dark = Make.frame(root, "Dark", Theme.color.ground, 0)
	dark.Size = UDim2.fromScale(1, 1)
	dark.ZIndex = 2
	Make.corner(dark, Theme.radius.lg)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(0.2, 1),
		NumberSequenceKeypoint.new(K.dark, 1),
		NumberSequenceKeypoint.new(0.76, 0.2),
		NumberSequenceKeypoint.new(1, 0.04),
	})
	fall.Parent = dark

	local pad = math.floor(w * K.pad)
	local size = math.floor(math.min(h * K.name, w * K.nameW / (#props.title * EM)))
	local title = Make.text(root, "Title", props.title, Theme.type.hero)
	title.TextSize = size
	title.TextTruncate = Enum.TextTruncate.None
	title.Position = UDim2.fromOffset(pad, math.floor(h * K.nameY))
	title.Size = UDim2.fromOffset(w * 0.8, size)
	title.ZIndex = 4

	local c = CARS[props.id]
	local pic = Make.art.packReal[props.id][c.view]
	local car = Make.image(root, "Car", pic.image)
	car.AnchorPoint = Vector2.new(0.5, pic.foot)
	car.Position = UDim2.fromScale(c.x, c.foot)
	car.Size = UDim2.fromOffset(w * c.w, w * c.w / pic.aspect)
	car.ZIndex = 3

	local foot = h - math.floor(h * K.foot)
	local buyH = props.buyHeight
	local buyW = math.floor(w * K.buyW)
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = buyW,
		height = buyH,
		style = { font = Theme.type.button.font, size = math.floor(buyH * 0.6) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = props.onBuy,
	})
	buy.root.Name = "Buy"
	buy.root.ZIndex = 5
	buy.root.Position = UDim2.fromOffset(w - pad - buyW, foot - buyH)

	-- The words: as large as the longest lets them be beside the price.
	local lines = table.clone(props.lead)
	if props.more > 0 then
		table.insert(lines, `+{props.more} MORE`)
	end
	local room = w - 3 * pad - buyW
	local text = math.floor(math.min(K.lineMax, h * K.line, room / (props.longest * EM)))
	local step = math.floor(text * K.lineGap)
	for i, words in lines do
		local last = i > #props.lead
		local l = Make.text(root, `Line{i}`, words, Theme.type.label, if last then Theme.color.gold else Theme.color.text)
		l.TextSize = text
		l.TextTruncate = Enum.TextTruncate.None
		l.Position = UDim2.fromOffset(pad, foot - (#lines - i + 1) * step)
		l.Size = UDim2.fromOffset(room, step)
		l.ZIndex = 4
	end

	return {
		root = root,
		buy = buy,
		set = function(s: { owned: boolean, buy: string })
			buy.setKind(if s.owned then "secondary" else "primary")
			buy.setText(s.buy)
		end,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
	}
end

return PackPoster
