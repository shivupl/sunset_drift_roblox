--!strict
-- A pack's card on the store's PASSES (the owner, 2026-12-22: "it has to
-- look way more appealing", then, of two straight cards under the slanted
-- tabs: "the boxes themselves need some size/shape reworking to be more
-- harmoneous"). It leans as the tabs and TODAY's banner do and is nearly all
-- picture: the pack's real car in the pack's own place, one finished picture
-- in the card's own shape (tools/concepts/packs5_cut.py; the card keeps its
-- proportions, PackPoster.ASPECT), alive (PackLife), a light running round
-- its gold line. The name is large at its head; at its foot everything in
-- the pack rolls by (PackRoll) beside the price. A tap on the price buys,
-- anywhere else opens the showroom.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Button = require(script.Parent:WaitForChild("Button"))
local PackCar = require(script.Parent:WaitForChild("PackCar"))
local PackLife = require(script.Parent:WaitForChild("PackLife"))
local PackRoll = require(script.Parent:WaitForChild("PackRoll"))
local PackType = require(script.Parent:WaitForChild("PackType"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local PackPoster = {}

-- A card's width over its height.
PackPoster.ASPECT = Make.art.packCardSize.X / Make.art.packCardSize.Y

export type Props = {
	id: string,
	height: number,
	title: string,
	things: { Prize.Thing },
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
	nameY = 0.045, name = 0.17, nameW = 0.62,
	pad = 0.045, -- of the width
	-- The dark at the foot, and what stands on it.
	dark = 0.55, foot = 0.05,
	roll = 0.27,
	buyW = 0.29, -- of the width
	-- The light on its line: seconds a round.
	round = 5,
}
local EM = 0.5
local LINE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#9A6A2A")),
	ColorSequenceKeypoint.new(0.38, Theme.color.gold),
	ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
	ColorSequenceKeypoint.new(0.62, Theme.color.gold),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#9A6A2A")),
})

function PackPoster.new(parent: Instance?, props: Props): Card
	local h = props.height
	local w = math.floor(h * PackPoster.ASPECT + 0.5)
	local function leanAt(y: number): number
		return Make.bannerLean(h - y)
	end
	local root = Make.frame(parent, "PackPoster")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	local function whole(name: string, image: string, z: number, color: Color3?): ImageLabel
		local i = Make.image(root, name, image, color)
		i.Size = UDim2.fromScale(1, 1)
		i.ZIndex = z
		return i
	end
	if PackCar.has(props.id) then
		local scene = whole("Scene", Make.art.packCardMask, 1, Theme.color.ground)
		PackCar.scene(scene, props.id, "card").set(true)
	else
		whole("Scene", Make.art.packScene[props.id].card, 1)
		PackLife.new(root, props.id, "card", 2).set(true)
	end
	local dark = whole("Dark", Make.art.packCardMask, 3, Theme.color.ground)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.6),
		NumberSequenceKeypoint.new(0.22, 1),
		NumberSequenceKeypoint.new(K.dark, 1),
		NumberSequenceKeypoint.new(0.78, 0.25),
		NumberSequenceKeypoint.new(1, 0.05),
	})
	fall.Parent = dark
	local line = whole("Line", Make.art.packCardEdge, 4)
	local run = Instance.new("UIGradient")
	run.Color = LINE
	run.Rotation = 35
	run.Parent = line
	if not Motion.calm() then
		TweenService:Create(run, TweenInfo.new(K.round, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 395 }):Play()
	end

	local pad = math.floor(w * K.pad)
	local size = math.floor(math.min(h * K.name, w * K.nameW / (#props.title * EM)))
	local title = PackType.name(root, props.id, props.title, size, props.things[1].arabic)
	title.Position = UDim2.fromOffset(math.floor(leanAt(h * K.nameY + size / 2) + pad), math.floor(h * K.nameY))
	title.Size = UDim2.fromOffset(w * 0.8, size)
	title.ZIndex = 5

	-- The foot: what is in it, and the price, on one base line.
	local foot = h - math.floor(h * K.foot)
	local buyH = props.buyHeight
	local buyW = math.floor(w * K.buyW + Make.bannerLean(buyH))
	local pay = PackType.buy(root, buyW, buyH, props.onBuy)
	local buy = pay.button
	buy.root.Name = "Buy"
	buy.root.ZIndex = 6
	local buyX = math.floor(w - Make.bannerLean(h) + leanAt(foot) - pad - (buyW - Make.bannerLean(buyH)))
	buy.root.Position = UDim2.fromOffset(buyX, foot - buyH)
	local rollH = math.floor(h * K.roll)
	local rollX = math.floor(leanAt(foot) + pad)
	local roll = PackRoll.new(root, props.things, buyX - rollX - math.floor(pad / 2), rollH)
	roll.root.Position = UDim2.fromOffset(rollX, foot - rollH)
	roll.root.ZIndex = 5
	roll.set(true)

	return {
		root = root,
		buy = buy,
		set = function(s: { owned: boolean, buy: string })
			pay.set(s.buy, s.owned)
		end,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
	}
end

return PackPoster
