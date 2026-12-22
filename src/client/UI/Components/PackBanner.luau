--!strict
-- The packs on TODAY's banner, shifting from one to the next (the owner,
-- 2026-12-22; concept packs/concept2/today): the store's leaning banner with
-- the pack's painting, its car standing out over the banner's top edge, the
-- name, the first of what is in it by name, and its price. A tap opens its showroom.
-- Pictures: tools/concepts/packs2_cut.py.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Slides = require(UI:WaitForChild("Slides"))
local Button = require(script.Parent:WaitForChild("Button"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local PackBanner = {}

export type Slide = { id: string, name: string, price: string, things: { Prize.Thing } }
export type Props = {
	width: number,
	height: number,
	slides: { Slide },
	start: number,
	turned: (i: number) -> (),
	open: (id: string) -> (),
}
export type Banner = { root: Frame, buy: Button.Button, press: (down: boolean) -> (), tap: () -> () }

-- Shares of the banner's height, and of its width where said.
local K = {
	-- The words' room: from the banner's leaning side to the car.
	room = 0.4, -- of the width
	pad = 0.1,
	nameY = 0.14, nameSize = 0.23,
	-- The first three things in it, one under the other: two by two, a
	-- phone's names were 6 px.
	thingsY = 0.255, thing = 0.12, few = 3, thingsW = 0.3, -- (thingsW: of the width)
	buyH = 0.22, buyFoot = 0.055, buyW = 0.27, buyMin = 34,
	-- The dark the words stand on: how see-through at the leading side.
	shade = 0.25,
	-- The car comes in from this far right, of the width.
	drift = 0.035,
	marks = 0.022,
}
-- A capital's width, of its size.
local EM = 0.5

function PackBanner.new(parent: Instance?, props: Props): Banner
	local w, h = props.width, props.height
	local lean = Make.bannerLean(h)
	local function leanAt(y: number): number
		return lean * (1 - y / h)
	end
	local root = Make.frame(parent, "Packs")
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
	local shade = whole("Shade", Make.art.todayBannerMask, 3, Theme.color.ground)
	local fade = Instance.new("UIGradient")
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, K.shade),
		NumberSequenceKeypoint.new(0.24, K.shade + 0.2),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = shade
	local edge = whole("Edge", Make.art.todayBannerEdge, 4)
	local run = Instance.new("UIGradient")
	run.Rotation = 90
	run.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.gold),
		ColorSequenceKeypoint.new(0.6, Theme.color.line),
		ColorSequenceKeypoint.new(1, Theme.color.line),
	})
	run.Parent = edge

	type Drawn = { art: ImageLabel, car: ImageLabel, words: Frame }
	local drawn: { Drawn } = {}
	local pad = h * K.pad
	for i, s in props.slides do
		local art = whole("Art_" .. s.id, Make.art.packBanner[s.id], 1)
		local car = Make.image(root, "Car_" .. s.id, Make.art.packBannerCar[s.id])
		car.AnchorPoint = Vector2.new(0, 1)
		car.Size = UDim2.fromOffset(w, w / Make.art.packBannerCarAspect)
		car.ZIndex = 5
		local words = Make.frame(root, "Words_" .. s.id)
		words.Size = UDim2.fromScale(1, 1)
		words.ZIndex = 6
		local size = math.floor(math.min(h * K.nameSize, w * K.room / (#s.name * EM)))
		local name = Make.text(words, "Name", s.name, Theme.type.hero)
		name.TextSize = size
		name.TextTruncate = Enum.TextTruncate.None
		name.AnchorPoint = Vector2.new(0, 0.5)
		name.Position = UDim2.fromOffset(math.floor(leanAt(h * K.nameY) + pad), math.floor(h * K.nameY))
		name.Size = UDim2.fromOffset(w * K.room, size)
		local few = table.move(s.things, 1, math.min(#s.things, K.few), 1, {} :: { Prize.Thing })
		local grid = Prize.grid(words, few, math.floor(w * K.thingsW), 1, math.floor(h * K.thing), 3)
		grid.Position = UDim2.fromOffset(math.floor(leanAt(h * K.thingsY) + pad * 0.6), math.floor(h * K.thingsY))
		drawn[i] = { art = art, car = car, words = words }
	end

	local clock: Slides.Clock
	local function openNow()
		props.open(props.slides[clock.at()].id)
	end
	local buyH = math.max(K.buyMin, math.floor(h * K.buyH))
	local buyTop = math.floor(h * (1 - K.buyFoot)) - buyH
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = math.floor(w * K.buyW),
		height = buyH,
		style = { font = Theme.type.button.font, size = math.floor(buyH * 0.52) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = openNow,
	})
	buy.root.Name = "Buy"
	buy.root.ZIndex = 7
	buy.root.Position = UDim2.fromOffset(math.floor(leanAt(buyTop) + pad), buyTop)

	local marks, mark = Slides.marks(root, #props.slides, math.max(3, math.floor(h * K.marks + 0.5)))
	marks.ZIndex = 7
	marks.AnchorPoint = Vector2.new(1, 1)
	marks.Position = UDim2.fromOffset(math.floor(w - lean - pad), math.floor(h * (1 - K.buyFoot)))

	local home = UDim2.fromScale(0, 1)
	clock = Slides.run(root, #props.slides, props.start, function(at: number, instant: boolean)
		mark(at)
		buy.setText(props.slides[at].price)
		local info = TweenInfo.new(if instant then 0 else Slides.FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for i, d in drawn do
			local on = i == at
			d.words.Visible = on
			-- (The one coming in is drawn over the one going, which stays
			-- until it is covered: two half-clear paintings would show the
			-- game through them.)
			d.art.ZIndex = if on then 2 else 1
			if on then
				if not instant then
					d.art.ImageTransparency = 1
					d.car.ImageTransparency = 1
					d.car.Position = home + UDim2.fromScale(K.drift, 0)
					Motion.arrive(d.words, Vector2.new(-10, 0))
				end
				TweenService:Create(d.art, info, { ImageTransparency = 0 }):Play()
				TweenService:Create(d.car, info, { ImageTransparency = 0, Position = home }):Play()
			else
				TweenService:Create(d.car, info, { ImageTransparency = 1 }):Play()
				if instant then
					d.art.ImageTransparency = 1
				end
			end
		end
	end, props.turned)

	return {
		root = root,
		buy = buy,
		press = function(down: boolean)
			Motion.press(scale, down)
		end,
		tap = openNow,
	}
end

return PackBanner
