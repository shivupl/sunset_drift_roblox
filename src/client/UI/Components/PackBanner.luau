--!strict
-- The packs on TODAY's banner, shifting from one to the next (the owner,
-- 2026-12-22): the store's leaning banner with the pack's real car in the
-- pack's own place, one finished picture (the owner, of a car laid over a
-- painting: "cars seem out of place from back drop"), the name, a little
-- of what is in it (LOOKS), and the price, a button that buys it. Name,
-- words and button stand on one line that leans as the banner does (the
-- owner, of three foil boxes and a square button there: "need to be changed
-- a lot to fit way more"). The picture lives (PackLife).
--
-- A tap on the banner goes to the pack's showroom, on the price to its
-- purchase (the owner, 2026-12-23: "when i clikc the pass card - it should
-- just take me to the store room. if i click the price - it should ask me to
-- purchase it"). Its corner chip, ALL 9, opens it where it stands, as the
-- week's set did (the owner, the day before: "it should be collapsable like
-- before to show everything"): its slanted sides run on down over the picture's whole
-- scene (the Starter's with its cabin let in), and everything in the pack is
-- listed by name over the price. The chip again, or the page's NEW DROPS tab,
-- shuts it. While it is open the packs do not shift.
-- Pictures: tools/concepts/packs6_cut.py (Make.art.packScene).
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Slides = require(UI:WaitForChild("Slides"))
local Button = require(script.Parent:WaitForChild("Button"))
local PackCar = require(script.Parent:WaitForChild("PackCar"))
local PackLife = require(script.Parent:WaitForChild("PackLife"))
local PackRoll = require(script.Parent:WaitForChild("PackRoll"))
local PackType = require(script.Parent:WaitForChild("PackType"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local PackBanner = {}

export type Slide = { id: string, name: string, price: string, things: { Prize.Thing } }
export type Props = {
	width: number,
	height: number,
	-- The opened panel's height.
	openHeight: number,
	-- What stands between the name and the price (PackBanner.LOOKS).
	look: string,
	slides: { Slide },
	start: number,
	turned: (i: number) -> (),
	-- The pack's showroom, and its purchase.
	view: (id: string) -> (),
	buy: (id: string) -> (),
	-- A button takes its own taps: the banner under it does not answer too.
	own: (o: GuiObject) -> (),
}
-- `root` is placed by the shut banner's middle; a tap on `hit` is for the
-- showroom (`visit`), on `more` for opening and shutting it.
export type Banner = { root: Frame, hit: GuiObject, visit: () -> (), more: GuiObject, open: (on: boolean, seconds: number) -> () }

-- Shut: shares of the banner's height, and of its width where said.
local K = {
	-- The words' room: from the banner's leaning side to the car.
	room = 0.4, -- of the width
	pad = 0.12,
	rollW = 0.36, buyW = 0.21, -- of the width
	-- The dark the words stand on: how see-through at the leading side.
	shade = 0.25,
	marks = 0.022,
	-- The chip that says how much there is, and opens it.
	more = 0.17, moreMin = 20,
}
-- What the shut banner says beside the name and the price: four looks for the
-- owner to pick from (2026-12-23, of a wheel of three names there: "button
-- is ... kind of squished next to the cycle words ... maybe there for the
-- narrow one - we dont need the cycle can do a couple variations"). Shares
-- of its height: the name's middle and size, the middle one's top and
-- height, the button's height and the gap under it.
--   name      nothing: the name, larger, and the price
--   line      the car's name, and how many more things there are
--   pictures  the things as small pictures, then how many more
--   wheel     the names turning by, two at a time
type Look = { nameY: number, name: number, midY: number, mid: number, buy: number, foot: number }
local LOOKS: { [string]: Look } = {
	name = { nameY = 0.31, name = 0.35, midY = 0, mid = 0, buy = 0.27, foot = 0.14 },
	line = { nameY = 0.21, name = 0.3, midY = 0.4, mid = 0.155, buy = 0.24, foot = 0.09 },
	pictures = { nameY = 0.2, name = 0.28, midY = 0.375, mid = 0.2, buy = 0.235, foot = 0.085 },
	wheel = { nameY = 0.175, name = 0.26, midY = 0.32, mid = 0.31, buy = 0.225, foot = 0.08 },
}
PackBanner.LOOKS = { "line", "name", "pictures", "wheel" }
-- "pictures": how many, and the gap between two, of one's side.
local SHOWN, SPACED = 4, 0.24
-- Open: shares of the panel's height, and of its width where said.
local O = {
	listY = 0.49, listFoot = 0.81, cols = 3, gap = 5,
	-- The block of things and the two buttons keep one margin and one gap;
	-- SHOWROOM is one column of the three, BUY the other two.
	margin = 10, footTop = 0.825, buyMin = 34,
	-- The dark the list stands on, from here down.
	dark = 0.4,
	seconds = 0.4, fade = 0.2, listFrom = 0.45,
}
-- The corner chip's room at its words' sides.
local MORE_PAD = 9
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

-- "line" and "pictures": what stands under the name, `tall` high.
local function told(parent: Instance, look: string, things: { Prize.Thing }, tall: number): Frame
	local root = Make.frame(parent, "Told")
	root.Size = UDim2.fromOffset(0, tall)
	root.AutomaticSize = Enum.AutomaticSize.X
	local function words(text: string, size: number, x: number, color: Color3): TextLabel
		local l = Make.text(root, "Words", text, Theme.type.label, color)
		l.RichText = true
		l.TextSize = size
		l.TextTruncate = Enum.TextTruncate.None
		l.AutomaticSize = Enum.AutomaticSize.X
		l.Position = UDim2.fromOffset(x, 0)
		l.Size = UDim2.fromOffset(0, tall)
		return l
	end
	-- (The car leads the list.)
	if look == "line" then
		words(`{things[1].name} <font color="#{Theme.color.text:ToHex()}">+ {#things - 1} MORE</font>`, tall, 0, Theme.color.gold)
		return root
	end
	-- (Not the car, which the banner is a picture of, nor the finish, whose
	-- swatch beside the paint's looks like the same one twice.)
	local step = math.floor(tall * (1 + SPACED))
	local n = 0
	for _, t in things do
		if n < SHOWN and t.key ~= "car" and t.key ~= "finish" then
			local art = Make.frame(root, "Art_" .. t.key)
			art.Position = UDim2.fromOffset(n * step, 0)
			art.Size = UDim2.fromOffset(tall, tall)
			PackRoll.picture(art, t, tall)
			n += 1
		end
	end
	local left = #things - 1 - n
	if left > 0 then
		words(`+{left}`, math.floor(tall * 0.72), n * step, Theme.color.text)
	end
	return root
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
	card.ClipsDescendants = true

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
	type Living = { set: (on: boolean) -> () }
	type Drawn = { art: ImageLabel, panel: ImageLabel, life: Living, wide: Living, words: Frame, roll: PackRoll.Roll?, told: Frame?, list: Frame }
	local drawn: { Drawn } = {}
	local pad = h * K.pad
	local look = LOOKS[props.look] or LOOKS.line
	for i, s in props.slides do
		local art: ImageLabel, panel: ImageLabel
		-- What moves on it, on the banner and on the opened panel.
		local life: Living, wide: Living
		if PackCar.has(s.id) then
			-- (The picture's own label holds the drawing and is the dusk behind it.)
			art = whole("Art_" .. s.id, Make.art.todayBannerMask, 1, Theme.color.ground)
			panel = panelLayer("Art_" .. s.id, Make.art.todaySetMask, 1, Theme.color.ground)
			life, wide = PackCar.scene(art, s.id, "banner"), PackCar.scene(panel, s.id, "panel")
		else
			local scene = Make.art.packScene[s.id]
			art = whole("Art_" .. s.id, scene.banner, 1)
			panel = panelLayer("Art_" .. s.id, scene.panel, 1)
			life = PackLife.new(card, s.id, "banner", 3)
			local on = Make.frame(window, "Wide")
			on.Size = UDim2.fromOffset(PW, PH)
			on.ZIndex = 3
			wide = PackLife.new(on, s.id, "panel", 1)
		end
		local words = Make.frame(root, "Words_" .. s.id)
		words.Position = UDim2.fromOffset(dx, 0)
		words.Size = UDim2.fromOffset(w, h)
		words.ZIndex = 7
		local size = math.floor(math.min(h * look.name, w * K.room / (#s.name * EM)))
		local name = PackType.name(words, s.id, s.name, size, s.things[1].arabic)
		name.AnchorPoint = Vector2.new(0, 0.5)
		name.Position = UDim2.fromOffset(math.floor(leanAt(h * look.nameY) + pad), math.floor(h * look.nameY))
		name.Size = UDim2.fromOffset(w * K.room, size)
		local midH = math.floor(h * look.mid)
		local midAt = UDim2.fromOffset(math.floor(leanAt(h * look.midY + midH) + pad), math.floor(h * look.midY))
		local roll: PackRoll.Roll?, said: Frame? = nil, nil
		if props.look == "wheel" then
			local r = PackRoll.new(words, s.things, math.floor(w * K.rollW), midH, true)
			r.root.Position = midAt
			roll = r
		elseif midH > 0 then
			local t = told(words, props.look, s.things, midH)
			t.Position = midAt
			said = t
		end
		-- Everything, on the opened panel, between its slanted sides.
		local listW = PW - (dx + lean) - 2 * O.margin
		local rows = math.ceil(#s.things / O.cols)
		local room = PH * (O.listFoot - O.listY)
		local cell = math.floor(math.min((room - (rows - 1) * O.gap) / rows, PH * 0.12))
		local list = Prize.slabs(root, s.things, listW, O.cols, cell, O.gap)
		list.Name = "List_" .. s.id
		local listY = math.floor(PH * O.listY + (room - list.Size.Y.Offset) / 2)
		list.Position = UDim2.fromOffset(math.floor((dx + lean) * (1 - (listY + list.Size.Y.Offset) / PH) + O.margin), listY)
		list.ZIndex = 7
		list.Visible = false
		drawn[i] = { art = art, panel = panel, life = life, wide = wide, words = words, roll = roll, told = said, list = list }
	end

	local clock: Slides.Clock
	local function id(): string
		return props.slides[clock.at()].id
	end
	-- Shut: the price, and a press on it the purchase.
	local buyH = math.floor(h * look.buy)
	local buyTop = math.floor(h * (1 - look.foot)) - buyH
	local function price(name: string, wide: number, high: number, on: () -> ()): PackType.Buy
		local b = PackType.buy(root, wide, high, on)
		b.button.root.Name = name
		b.button.root.ZIndex = 8
		props.own(b.button.root)
		return b
	end
	local view = price("Price", math.floor(w * K.buyW + Make.bannerLean(buyH)), buyH, function()
		props.buy(id())
	end)
	local see = view.button
	see.root.Position = UDim2.fromOffset(math.floor(dx + leanAt(buyTop + buyH) + pad), buyTop)
	-- Open: the showroom, and the purchase itself.
	local bandTop = PH * O.footTop
	local openH = math.max(O.buyMin, math.floor(PH - bandTop - O.margin - Theme.raisedLift))
	local openY = math.floor(PH - O.margin - openH)
	local left = (dx + lean) * (1 - (openY + openH) / PH) + O.margin
	local col = (PW - (dx + lean) - 2 * O.margin - (O.cols - 1) * O.gap) / O.cols
	local over = Make.bannerLean(openH)
	local buyW, viewW = math.floor(2 * col + O.gap + over), math.floor(col + over)
	local pay = price("Buy", buyW, openH, function()
		props.buy(id())
	end)
	local buy = pay.button
	buy.root.Position = UDim2.fromOffset(math.floor(left + col + O.gap), openY)
	local tour = Button.new(root, {
		text = "SHOWROOM",
		kind = "light",
		width = viewW,
		height = openH,
		style = { font = Theme.type.button.font, size = math.floor(openH * 0.46) },
		soft = true,
		raised = true,
		sound = "",
		onActivated = function()
			props.view(id())
		end,
	})
	tour.root.Name = "Showroom"
	tour.root.ZIndex = 8
	props.own(tour.root)
	tour.root.Position = UDim2.fromOffset(math.floor(left), openY)
	buy.root.Visible, tour.root.Visible = false, false

	-- The chip in the top corner: "ALL 9 ▼", "CLOSE ▲" once open; and the
	-- slides' marks beside it.
	local moreH = math.max(K.moreMin, math.floor(h * K.more))
	local more = Make.text(root, "More", "", Theme.type.label)
	more.TextSize = math.floor(moreH * 0.62)
	more.AutomaticSize = Enum.AutomaticSize.X
	more.Size = UDim2.fromOffset(0, moreH)
	more.AnchorPoint = Vector2.new(1, 0)
	-- (The top corner: at the foot it stood on the VIP's flames.)
	more.Position = UDim2.fromOffset(math.floor(dx + w - lean * 0.3 - pad * 0.7) - MORE_PAD, math.floor(h * 0.055))
	more.TextTruncate = Enum.TextTruncate.None
	more.ZIndex = 8
	-- (Its ground leans as the banner does; beside it, not in it: a label's
	-- children are drawn over its words.)
	local under = Make.image(root, "MoreGround", Make.art.chipSoft, Theme.color.ground, 0.25)
	under.ScaleType = Enum.ScaleType.Slice
	under.SliceCenter = Make.art.chipSoftSlice
	under.SliceScale = moreH / Make.art.chipHeight
	under.AnchorPoint = Vector2.new(1, 0)
	under.Position = more.Position + UDim2.fromOffset(MORE_PAD, 0)
	under.ZIndex = 7
	-- (What is pressed: a finger's size round the chip.)
	local moreHit = Make.frame(root, "MoreHit")
	moreHit.AnchorPoint = Vector2.new(1, 0.5)
	moreHit.Position = under.Position + UDim2.fromOffset(MORE_PAD, math.floor(moreH / 2))
	moreHit.ZIndex = 9
	Make.solid(moreHit)
	local marks, mark = Slides.marks(root, #props.slides, math.max(3, math.floor(h * K.marks + 0.5)))
	marks.ZIndex = 8
	marks.AnchorPoint = Vector2.new(1, 0.5)
	local function besideMore()
		local k = math.max(root.AbsoluteSize.X / PW, 0.01)
		under.Size = UDim2.fromOffset(math.ceil(more.AbsoluteSize.X / k) + 2 * MORE_PAD, moreH)
		moreHit.Size = UDim2.fromOffset(under.Size.X.Offset + 2 * MORE_PAD, math.max(moreH, math.ceil(Theme.minTarget / k)))
		marks.Position = UDim2.fromOffset(math.floor(more.Position.X.Offset - more.AbsoluteSize.X / k - MORE_PAD - 9), math.floor(more.Position.Y.Offset + moreH / 2))
	end
	more:GetPropertyChangedSignal("AbsoluteSize"):Connect(besideMore)
	besideMore()

	-- What moves on the pack up, once its picture is whole; the rest still.
	local function alive(wait: number)
		local i, now = clock.at(), opened
		for _, d in drawn do
			d.life.set(false)
			d.wide.set(false)
		end
		local function catch()
			if opened == now and clock.at() == i and root.Parent then
				local d = drawn[i]
				local l = if now then d.wide else d.life
				l.set(true)
			end
		end
		if wait > 0 then
			task.delay(wait, catch)
		else
			catch()
		end
	end
	clock = Slides.run(hit, #props.slides, props.start, function(at: number, instant: boolean)
		mark(at)
		view.set(props.slides[at].price, false)
		pay.set(props.slides[at].price, false)
		more.Text = `ALL {#props.slides[at].things}  ▼`
		local info = TweenInfo.new(Slides.FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for i, d in drawn do
			local on = i == at
			d.words.Visible = on
			if d.roll then
				d.roll.set(on)
			end
			d.panel.ZIndex = if on then 2 else 1
			-- (The one coming in is drawn over the one going, which stays
			-- until it is covered: two half-clear paintings would show the
			-- game through them.)
			d.art.ZIndex = if on then 2 else 1
			if on then
				-- (Set at once, not by a tween of no length: that ends a frame
				-- later, over the opened panel of a banner laid out again.)
				d.art.ImageTransparency = if instant then 0 else 1
				if not instant then
					Motion.arrive(d.words, Vector2.new(-10, 0))
					TweenService:Create(d.art, info, { ImageTransparency = 0 }):Play()
				end
			elseif instant then
				d.art.ImageTransparency = 1
			end
		end
		-- (Not on the first: the clock is not handed over yet.)
		if clock then
			alive(if instant then 0 else Slides.FADE)
		end
	end, props.turned)
	alive(0)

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
		alive(seconds)
		-- (The painting last shut under this one would stand behind it.)
		for _, d in drawn do
			if d ~= up then
				d.art.ImageTransparency = 1
			end
		end
		if up.roll then
			up.roll.set(not on)
		end
		-- (The list says it all.)
		if up.told then
			up.told.Visible = not on
		end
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

	return {
		root = root,
		hit = hit :: GuiObject,
		visit = function()
			props.view(id())
		end,
		more = moreHit :: GuiObject,
		open = open,
	}
end

return PackBanner
