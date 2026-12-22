--!strict
-- A pack's card on the store's PASSES (the owner, 2026-12-22: "in the store
-- itself it has to look way more appealing", "make the things u get more
-- obvious", and not bound to the slant). A straight card: the pack's own
-- place across its top with its car standing in it, out over the card's
-- head, the name large at its head; under them everything the pack holds
-- by name (Prize.grid), what only it has in gold foil under its plate; the
-- price along the foot. A tap anywhere opens the showroom.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Button = require(script.Parent:WaitForChild("Button"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local PackPoster = {}

export type Props = {
	id: string,
	width: number,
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
	scene = 0.42,
	-- The strip of the store's painting shown: its empty left part (this
	-- much of the left half's width: the car starts past it), and its
	-- middle down the painting: the far view and the ground both.
	across = 0.84, at = 0.43,
	-- The car: its picture's width (of the card's), its middle across, and
	-- where its wheels stand (of the scene; `wheels` is where they are in
	-- the picture).
	carW = 0.86, carX = 0.64, carFoot = 0.9, wheels = 0.79,
	nameY = 0.02, name = 0.15, nameW = 0.5,
	pad = 0.04, gap = 0.014,
	plate = 0.062, plateMin = 14,
	foot = 0.035,
}
-- (Two: three across broke VIP's names in two, 8 px high on a phone.)
local COLS = 2
local EM = 0.5

function PackPoster.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local root = Make.frame(parent, "PackPoster")
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	local back = Make.frame(root, "Back", Theme.color.block, 0.04)
	back.Size = UDim2.fromScale(1, 1)
	Make.corner(back, Theme.radius.lg)
	Make.stroke(back, Theme.color.gold, 1.5, 0.1)
	local sceneH = math.floor(h * K.scene)
	local scene = Make.image(root, "Scene", Make.art.packFront[props.id].left)
	scene.ScaleType = Enum.ScaleType.Stretch
	scene.Size = UDim2.fromOffset(w, sceneH)
	-- (Half of a 16:9 painting, stretched to a square upload.)
	local tall = math.min(1024, 1024 * K.across * (8 / 9) * sceneH / w)
	scene.ImageRectSize = Vector2.new(1024 * K.across, tall)
	scene.ImageRectOffset = Vector2.new(0, math.clamp(1024 * K.at - tall / 2, 0, 1024 - tall))
	Make.corner(scene, Theme.radius.lg)
	-- Its foot gone into the card's dark.
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.72, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	fall.Parent = scene

	local pad = math.floor(w * K.pad)
	local size = math.floor(math.min(h * K.name, w * K.nameW / (#props.title * EM)))
	local title = Make.text(root, "Title", props.title, Theme.type.hero)
	title.TextSize = size
	title.TextTruncate = Enum.TextTruncate.None
	title.Position = UDim2.fromOffset(pad, math.floor(h * K.nameY))
	title.Size = UDim2.fromOffset(w * 0.6, size)
	-- (In front of the car: behind it, STARTER lost its last letters.)
	title.ZIndex = 4
	Make.stroke(title, Theme.color.ground, 2, 0.35).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual

	local carW = w * K.carW
	local carH = carW / Make.art.packCardCarAspect
	local wheelsY = sceneH * K.carFoot
	local shadow = Make.image(root, "Shadow", Make.art.spot, Color3.new(0, 0, 0), 0.25)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.fromOffset(w * K.carX, wheelsY - carH * 0.05)
	shadow.Size = UDim2.fromOffset(carW * 1.02, carH * 0.26)
	shadow.ZIndex = 2
	local car = Make.image(root, "Car", Make.art.packCardCar[props.id])
	car.AnchorPoint = Vector2.new(0.5, K.wheels)
	car.Position = UDim2.fromOffset(w * K.carX, wheelsY)
	car.Size = UDim2.fromOffset(carW, carH)
	car.ZIndex = 3

	local buyH = props.buyHeight
	local buyY = h - math.floor(h * K.foot) - buyH
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = w - 2 * pad,
		height = buyH,
		style = { font = Theme.type.button.font, size = math.floor(buyH * 0.54) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = props.onBuy,
	})
	buy.root.Name = "Buy"
	buy.root.ZIndex = 4
	buy.root.Position = UDim2.fromOffset(pad, buyY)

	local plateH = math.max(K.plateMin, math.floor(h * K.plate))
	local plate = Prize.plate(root, `ONLY IN {props.title}`, plateH)
	-- (Half over the picture's foot: the room is the names'.)
	local plateY = sceneH - math.floor(plateH / 2)
	plate.Position = UDim2.fromOffset(pad, plateY)
	plate.ZIndex = 5
	local gap = math.max(4, math.floor(h * K.gap))
	local top = plateY + plateH + gap
	local rows = math.ceil(#props.things / COLS)
	local room = buyY - 2 * gap - top
	local cell = math.floor(math.min((room - (rows - 1) * gap) / rows, h * 0.125))
	local grid = Prize.grid(root, props.things, w - 2 * pad, COLS, cell, gap)
	grid.Position = UDim2.fromOffset(pad, top + math.floor((room - grid.Size.Y.Offset) / 2))
	grid.ZIndex = 4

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
