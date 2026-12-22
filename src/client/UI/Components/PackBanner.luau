--!strict
-- The packs on TODAY's banner, shifting from one to the next (the owner,
-- 2026-12-22; concept packs/concept2/today): the store's leaning banner with
-- the pack's place on it and its real car standing there, out over the
-- banner's top edge, the name, the first of what is in it, and a button to
-- its showroom.
--
-- A tap on the banner opens it where it stands, as the week's set did (the
-- owner, the same day: "it should be collapsable like before to show
-- everything"): its slanted sides run on down, the car moves over for its
-- other side (the VIP's front beside its lit exhausts, the Lux's open tail
-- beside its interior), and everything in the pack is listed by name over
-- the price. Another tap, or the page's NEW DROPS tab, shuts it. While it is
-- open the packs do not shift.
-- Pictures: tools/concepts/packs3_cut.py (Make.art.packReal, packPlace).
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
	-- The opened panel's height.
	openHeight: number,
	-- A phone: its page is this one drawn smaller, so it names fewer, larger.
	touch: boolean,
	slides: { Slide },
	start: number,
	turned: (i: number) -> (),
	-- The pack's showroom, and its purchase.
	view: (id: string) -> (),
	buy: (id: string) -> (),
	-- A button takes its own taps: the banner under it does not answer too.
	own: (o: GuiObject) -> (),
}
-- `root` is placed by the shut banner's middle; `hit` is what a tap lands on.
export type Banner = { root: Frame, hit: GuiObject, open: (on: boolean, seconds: number) -> () }

-- Shut: shares of the banner's height, and of its width where said.
local K = {
	-- The words' room: from the banner's leaning side to the car.
	room = 0.4, -- of the width
	pad = 0.1,
	nameY = 0.15, nameSize = 0.23,
	-- The first three things in it, one under the other: two by two, a
	-- phone's names were 6 px.
	thingsY = 0.275, thing = 0.12, few = 3, thingsW = 0.3, -- (thingsW: of the width)
	-- A phone names two, larger: three came out at 9 px.
	touchThing = 0.185, touchFew = 2,
	buyH = 0.22, buyFoot = 0.055, buyW = 0.3, buyMin = 34,
	-- The dark the words stand on: how see-through at the leading side.
	shade = 0.25,
	-- The car comes in from this far right, of the width.
	drift = 0.035,
	marks = 0.022,
	-- The chip that says how much there is, and opens it.
	more = 0.17, moreMin = 20,
}
-- Open: shares of the panel's height, and of its width where said.
local O = {
	listY = 0.5, listFoot = 0.8, cols = 3, gap = 4,
	footTop = 0.825, buttonGap = 6, buyW = 0.3, viewW = 0.26,
	-- The dark the list stands on, from here down.
	dark = 0.36,
	seconds = 0.4, fade = 0.2, listFrom = 0.45,
}
-- Each pack's two views of its car: `w` and `x` (its middle) of the banner's
-- or the panel's width, `foot` of the height where its near tyre stands. The
-- first is the one the shut banner shows: the side with the most to see.
type Stand = { w: number, x: number, foot: number }
local CARS: { [string]: { { view: string, shut: Stand?, open: Stand } } } = {
	starter = {
		{ view = "front", shut = { w = 0.52, x = 0.66, foot = 0.94 }, open = { w = 0.5, x = 0.37, foot = 0.485 } },
		{ view = "back", open = { w = 0.48, x = 0.77, foot = 0.455 } },
	},
	vip = {
		{ view = "back", shut = { w = 0.72, x = 0.7, foot = 0.92 }, open = { w = 0.56, x = 0.74, foot = 0.44 } },
		{ view = "front", open = { w = 0.44, x = 0.34, foot = 0.475 } },
	},
}
-- A capital's width, of its size.
local EM = 0.5

local function glide(o: Instance, seconds: number, goal: { [string]: any })
	if seconds <= 0 then
		for k, v in goal do
			(o :: any)[k] = v
		end
		return
	end
	TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), goal):Play()
end

function PackBanner.new(parent: Instance?, props: Props): Banner
	local w, h = props.width, props.height
	local lean = Make.bannerLean(h)
	-- Opened, its two slanted sides run on down: the panel's foot stands `dx`
	-- left of the banner's.
	local PH = props.openHeight
	local dx = math.floor(lean * PH / h - lean + 0.5)
	local PW = w + dx
	local function leanAt(y: number): number
		return lean * (1 - y / h)
	end
	local root = Make.frame(parent, "Packs")
	root.AnchorPoint = Vector2.new((dx + w / 2) / PW, (h / 2) / PH)
	root.Size = UDim2.fromOffset(PW, PH)
	local hit = Make.frame(root, "Hit")
	hit.Position = UDim2.fromOffset(dx, 0)
	hit.Size = UDim2.fromOffset(w, h)
	Make.solid(hit)

	-- The opened panel, a window on it that grows downward, under the shut
	-- banner. (Laid as Screens/StoreShelf lays the week's set: its outline's
	-- foot is a piece of its own that rides the moving edge.)
	local footH = math.floor(PH * 40 / 632 + 0.5)
	local window = Make.frame(root, "Open")
	window.Size = UDim2.fromOffset(PW, h)
	window.ClipsDescendants = true
	window.Visible = false
	local card = Make.frame(root, "Shut")
	card.Position = UDim2.fromOffset(dx, 0)
	card.Size = UDim2.fromOffset(w, h)
	card.ZIndex = 2

	local function edged(image: ImageLabel, plainFrom: number)
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.color.gold),
			ColorSequenceKeypoint.new(plainFrom, Theme.color.line),
			ColorSequenceKeypoint.new(1, Theme.color.line),
		})
		run.Parent = image
	end
	local function panelLayer(name: string, image: string, z: number, color: Color3?): ImageLabel
		local i = Make.image(window, name, image, color)
		i.Size = UDim2.fromOffset(PW, PH)
		i.ZIndex = z
		return i
	end
	local dark = panelLayer("Dark", Make.art.todaySetMask, 3, Theme.color.ground)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(0.16, 1),
		NumberSequenceKeypoint.new(O.dark, 1),
		NumberSequenceKeypoint.new(O.listY, 0.3),
		NumberSequenceKeypoint.new(1, 0.08),
	})
	fall.Parent = dark
	local outline = panelLayer("Edge", Make.art.todaySetEdge, 4)
	outline.Size = UDim2.fromOffset(PW, PH - footH)
	outline.ImageRectSize = Vector2.new(Make.art.todaySetSize.X, Make.art.todaySetSize.Y * (1 - footH / PH))
	edged(outline, 0.6 * (h - footH) / (PH - footH))

	local function whole(name: string, image: string, z: number, color: Color3?): ImageLabel
		local i = Make.image(card, name, image, color)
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
	edge.Size = UDim2.fromScale(1, 1 - footH / h)
	edge.ImageRectSize = Vector2.new(Make.art.todayBannerSize.X, Make.art.todayBannerSize.Y * (1 - footH / h))
	edged(edge, 0.6)
	local foot = Make.image(root, "Foot", Make.art.todaySetEdge, Theme.color.line)
	foot.Size = UDim2.fromOffset(PW, footH)
	foot.ImageRectSize = Vector2.new(Make.art.todaySetSize.X, Make.art.todaySetSize.Y * footH / PH)
	foot.ImageRectOffset = Vector2.new(0, Make.art.todaySetSize.Y * (1 - footH / PH))
	foot.ZIndex = 3
	local footShut, footOpen = UDim2.fromOffset(dx, h - footH), UDim2.fromOffset(0, PH - footH)
	foot.Position = footShut

	local opened = false
	type Car = { o: ImageLabel, shut: { Position: UDim2, Size: UDim2 }?, open: { Position: UDim2, Size: UDim2 } }
	type Drawn = { art: ImageLabel, panel: ImageLabel, cars: { Car }, words: Frame, few: Frame, list: Frame }
	local drawn: { Drawn } = {}
	local pad = h * K.pad
	for i, s in props.slides do
		local place = Make.art.packPlace[s.id]
		local art = whole("Art_" .. s.id, place.banner, 1)
		local panel = panelLayer("Art_" .. s.id, place.panel, 1)
		local cars: { Car } = {}
		for n, c in CARS[s.id] do
			local pic = Make.art.packReal[s.id][c.view]
			local car = Make.image(root, `Car_{s.id}_{c.view}`, pic.image)
			car.AnchorPoint = Vector2.new(0.5, pic.foot)
			car.ZIndex = if c.view == "front" then 6 else 5
			local function stand(at: Stand, x0: number, wide: number, tall: number)
				return {
					Position = UDim2.fromOffset(math.floor(x0 + at.x * wide), math.floor(at.foot * tall)),
					Size = UDim2.fromOffset(math.floor(at.w * wide), math.floor(at.w * wide / pic.aspect)),
				}
			end
			local shut = c.shut
			local entry: Car = { o = car, shut = if shut then stand(shut, dx, w, h) else nil, open = stand(c.open, 0, PW, PH) }
			for k, v in (entry.shut or entry.open) :: { [string]: any } do
				(car :: any)[k] = v
			end
			if not shut then
				car.ImageTransparency = 1
			end
			cars[n] = entry
		end
		local words = Make.frame(root, "Words_" .. s.id)
		words.Position = UDim2.fromOffset(dx, 0)
		words.Size = UDim2.fromOffset(w, h)
		words.ZIndex = 7
		local size = math.floor(math.min(h * K.nameSize, w * K.room / (#s.name * EM)))
		local name = Make.text(words, "Name", s.name, Theme.type.hero)
		name.TextSize = size
		name.TextTruncate = Enum.TextTruncate.None
		name.AnchorPoint = Vector2.new(0, 0.5)
		name.Position = UDim2.fromOffset(math.floor(leanAt(h * K.nameY) + pad), math.floor(h * K.nameY))
		name.Size = UDim2.fromOffset(w * K.room, size)
		Make.stroke(name, Theme.color.ground, 1.5, 0.5).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		local first = table.move(s.things, 1, math.min(#s.things, if props.touch then K.touchFew else K.few), 1, {} :: { Prize.Thing })
		local few = Prize.grid(words, first, math.floor(w * K.thingsW), 1, math.floor(h * (if props.touch then K.touchThing else K.thing)), 3)
		few.Position = UDim2.fromOffset(math.floor(leanAt(h * K.thingsY) + pad * 0.6), math.floor(h * K.thingsY))
		-- Everything, on the opened panel, clear of both slanted sides.
		local side = (dx + lean) * (1 - O.listY) + 8
		local listW = math.floor(PW - side - (dx + lean) * O.listFoot - 8)
		local rows = math.ceil(#s.things / O.cols)
		local room = PH * (O.listFoot - O.listY)
		local cell = math.floor(math.min((room - (rows - 1) * O.gap) / rows, PH * 0.12))
		local list = Prize.grid(root, s.things, listW, O.cols, cell, O.gap)
		list.Name = "List_" .. s.id
		list.Position = UDim2.fromOffset(math.floor(side), math.floor(PH * O.listY + (room - list.Size.Y.Offset) / 2))
		list.ZIndex = 7
		list.Visible = false
		drawn[i] = { art = art, panel = panel, cars = cars, words = words, few = few, list = list }
	end

	local clock: Slides.Clock
	local function id(): string
		return props.slides[clock.at()].id
	end
	local function button(name: string, kind: Button.Kind, wide: number, high: number, on: () -> ()): Button.Button
		local b = Button.new(root, {
			text = "",
			kind = kind,
			width = wide,
			height = high,
			style = { font = Theme.type.button.font, size = math.floor(high * 0.5) },
			straight = true,
			raised = true,
			fade = kind == "primary",
			sound = "",
			onActivated = on,
		})
		b.root.Name = name
		b.root.ZIndex = 8
		props.own(b.root)
		return b
	end
	-- Shut: to the showroom, with the price on it.
	local buyH = math.max(K.buyMin, math.floor(h * K.buyH))
	local buyTop = math.floor(h * (1 - K.buyFoot)) - buyH
	local see = button("View", "primary", math.floor(w * K.buyW), buyH, function()
		props.view(id())
	end)
	see.root.Position = UDim2.fromOffset(math.floor(dx + leanAt(buyTop) + pad), buyTop)
	-- Open: the showroom, and the purchase itself.
	local bandTop = PH * O.footTop
	local openH = math.max(K.buyMin, math.floor(PH - bandTop - O.buttonGap - 4 - Theme.raisedLift))
	local openY = math.floor(PH - O.buttonGap - openH)
	local right = PW - (dx + lean) * (openY + openH) / PH - 10
	local buyW, viewW = math.floor(PW * O.buyW), math.floor(PW * O.viewW)
	local buy = button("Buy", "primary", buyW, openH, function()
		props.buy(id())
	end)
	buy.root.Position = UDim2.fromOffset(math.floor(right - buyW), openY)
	local tour = button("Showroom", "light", viewW, openH, function()
		props.view(id())
	end)
	tour.setText("SHOWROOM")
	tour.root.Position = UDim2.fromOffset(math.floor(right - buyW - 8 - viewW), openY)
	buy.root.Visible, tour.root.Visible = false, false

	-- The chip in the top corner: "ALL 9 ▼", "CLOSE ▲" once open; and the
	-- slides' marks beside it.
	local moreH = math.max(K.moreMin, math.floor(h * K.more))
	local more = Make.text(root, "More", "", Theme.type.label)
	more.TextSize = math.floor(moreH * 0.62)
	more.BackgroundColor3 = Theme.color.ground
	more.BackgroundTransparency = 0.2
	more.AutomaticSize = Enum.AutomaticSize.X
	more.Size = UDim2.fromOffset(0, moreH)
	more.AnchorPoint = Vector2.new(1, 0)
	-- (The top corner: at the foot it stood on the VIP's flames.)
	more.Position = UDim2.fromOffset(math.floor(dx + w - lean * 0.3 - pad * 0.7), math.floor(h * 0.055))
	more.TextTruncate = Enum.TextTruncate.None
	more.ZIndex = 8
	Make.corner(more, Theme.radius.sm)
	Make.pad(more, 0, 8, 0, 8)
	local marks, mark = Slides.marks(root, #props.slides, math.max(3, math.floor(h * K.marks + 0.5)))
	marks.ZIndex = 8
	marks.AnchorPoint = Vector2.new(1, 0.5)
	local function besideMore()
		local k = math.max(root.AbsoluteSize.X / PW, 0.01)
		marks.Position = UDim2.fromOffset(math.floor(more.Position.X.Offset - more.AbsoluteSize.X / k - 10), math.floor(more.Position.Y.Offset + moreH / 2))
	end
	more:GetPropertyChangedSignal("AbsoluteSize"):Connect(besideMore)
	besideMore()

	local function carsTo(d: Drawn, on: boolean, seconds: number)
		for _, c in d.cars do
			local shut = c.shut
			glide(c.o, seconds, (if on or not shut then c.open else shut) :: any)
			glide(c.o, if on then seconds else math.min(seconds, O.fade), { ImageTransparency = if on or shut then 0 else 1 })
		end
	end
	clock = Slides.run(hit, #props.slides, props.start, function(at: number, instant: boolean)
		mark(at)
		see.setText(`VIEW  {props.slides[at].price}`)
		buy.setText(props.slides[at].price)
		more.Text = `ALL {#props.slides[at].things}  ▼`
		local info = TweenInfo.new(if instant then 0 else Slides.FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for i, d in drawn do
			local on = i == at
			d.words.Visible = on
			d.panel.ZIndex = if on then 2 else 1
			-- (The one coming in is drawn over the one going, which stays
			-- until it is covered: two half-clear paintings would show the
			-- game through them.)
			d.art.ZIndex = if on then 2 else 1
			local lead = d.cars[1]
			local home = (lead.shut or lead.open).Position
			if on then
				if not instant then
					d.art.ImageTransparency = 1
					lead.o.ImageTransparency = 1
					lead.o.Position = home + UDim2.fromOffset(w * K.drift, 0)
					Motion.arrive(d.words, Vector2.new(-10, 0))
				end
				TweenService:Create(d.art, info, { ImageTransparency = 0 }):Play()
				TweenService:Create(lead.o, info, { ImageTransparency = 0, Position = home }):Play()
			else
				TweenService:Create(lead.o, info, { ImageTransparency = 1 }):Play()
				if instant then
					d.art.ImageTransparency = 1
				end
			end
		end
	end, props.turned)

	local function open(on: boolean, seconds: number)
		opened = on
		clock.hold(on)
		local up = drawn[clock.at()]
		if on then
			window.Visible = true
		end
		hit.Position = UDim2.fromOffset(if on then 0 else dx, 0)
		hit.Size = if on then UDim2.fromOffset(PW, PH) else UDim2.fromOffset(w, h)
		glide(window, seconds, { Size = UDim2.fromOffset(PW, if on then PH else h) })
		glide(foot, seconds, { Position = if on then footOpen else footShut })
		carsTo(up, on, seconds)
		-- (The painting last shut under this one would stand behind it.)
		for _, d in drawn do
			if d ~= up then
				d.art.ImageTransparency = 1
			end
		end
		up.few.Visible = not on
		see.root.Visible = not on
		marks.Visible = not on and #props.slides > 1
		more.Text = if on then "CLOSE  ▲" else `ALL {#props.slides[clock.at()].things}  ▼`
		-- The banner's own picture gone early going down, back late coming
		-- up, so the panel's is whole behind it either way.
		local span = O.fade * seconds / O.seconds
		local function picture()
			if opened == on then
				for _, image in { up.art, edge } do
					glide(image, span, { ImageTransparency = if on then 1 else 0 })
				end
				shade.Visible = not on
			end
		end
		-- The list and the two buttons, as the window's edge has passed them.
		local function listed()
			if opened == on then
				up.list.Visible = on
				buy.root.Visible, tour.root.Visible = on, on
				if on and seconds > 0 then
					Motion.arrive(up.list, Vector2.new(0, 14))
				end
			end
		end
		if on then
			picture()
			if seconds > 0 then
				task.delay(seconds * O.listFrom, listed)
			else
				listed()
			end
		else
			listed()
			if seconds > 0 then
				task.delay(seconds - span, picture)
				task.delay(seconds, function()
					if not opened then
						window.Visible = false
					end
				end)
			else
				picture()
				window.Visible = false
			end
		end
	end

	return { root = root, hit = hit :: GuiObject, open = open }
end

return PackBanner
