--!strict
-- A pack's card on the store's PASSES (the owner, 2026-12-22: "in the store
-- itself it has to look way more appealing", and not bound to the slant). A
-- straight card that is nearly all picture: the pack's real car in the
-- pack's own place, one finished picture (tools/concepts/packs4_cut.py), the
-- VIP's exhausts burning, the name large at its head; at its foot the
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
local PackFlame = require(script.Parent:WaitForChild("PackFlame"))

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
	-- The scene, and how much of what a wide card cuts goes from its top.
	scene = Vector2.new(1024, 988), cutTop = 0.5,
}
local EM = 0.5

function PackPoster.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local root = Make.frame(parent, "PackPoster")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	-- The scene, filling the card.
	local art = Make.art.packScene[props.id]
	local cover = Make.frame(root, "Cover")
	cover.Size = UDim2.fromScale(1, 1)
	cover.ClipsDescendants = true
	local scene = Make.image(cover, "Scene", art.card)
	scene.Size = UDim2.fromScale(1, 1)
	scene.ScaleType = Enum.ScaleType.Stretch
	local full = K.scene
	local shown = if w / h >= full.X / full.Y then Vector2.new(full.X, full.X * h / w) else Vector2.new(full.Y * w / h, full.Y)
	local from = Vector2.new((full.X - shown.X) / 2, (full.Y - shown.Y) * K.cutTop)
	scene.ImageRectSize = shown
	scene.ImageRectOffset = from
	Make.corner(scene, Theme.radius.lg)
	local dark = Make.frame(root, "Dark", Theme.color.ground, 0)
	dark.Size = UDim2.fromScale(1, 1)
	dark.ZIndex = 2
	Make.corner(dark, Theme.radius.lg)
	-- (On the dark, which nothing clips.)
	Make.stroke(dark, Theme.color.gold, 1.5, 0.1)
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

	local flame = art.flame
	if flame then
		-- (Laid on the whole picture, of which the card shows a piece.)
		local on = Make.frame(cover, "Whole")
		on.Position = UDim2.fromScale(-from.X / shown.X, -from.Y / shown.Y)
		on.Size = UDim2.fromScale(full.X / shown.X, full.Y / shown.Y)
		on.ZIndex = 2
		PackFlame.new(on, flame.card, 1).set(true)
	end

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
