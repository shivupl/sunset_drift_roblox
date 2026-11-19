--!strict
-- The store's CASE page as the owner picked it (2026-11-19, of the concepts
-- store6/open_mid and open_end: "exactly like this ... but remove uncommon,
-- just common, rare, epic, legendary. make it 1:1 what you just showed me";
-- the same two frames with four tiers, built to: assets/generated/ui/
-- screens/store7/case4_mid and case4_end). No panel: the page stands on the
-- game behind the store.
--
--   DAILY CASE, big, top left, its chip under it     CASE | SCRAP top right
--        the tiers as a fan of cards (name, chance, emblem),
--        lowest at the near end, legendary glowing at the far end
--                 the toolbox, open, light pouring out
--   the week's days, bottom left               OPEN TODAY'S CASE bottom right
--
-- As the page is shown the tiers fly out of the toolbox: each card starts
-- small in the light at its mouth, rises on a beam of its own colour and
-- settles into the fan (case4_mid is the middle of that). When the page was
-- reached by a tap on TODAY's toolbox, that toolbox flies here first
-- (UI/CaseFlight) and the tiers go as it lands.
--
-- Menu/Daily owns the case (its streak, odds, the opening); this draws what
-- it is handed and hands taps back.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local CaseFlight = require(UI:WaitForChild("CaseFlight"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local TabBar = require(Components:WaitForChild("TabBar"))

local StoreCase = {}

export type Tier = { key: string, name: string, color: Color3 }
export type Model = {
	touch: boolean,
	title: string,
	-- The chip under the title (FREE - EVERY DAY; what the case gave).
	chip: () -> string,
	-- Lowest first: the fan's order.
	tiers: { Tier },
	chance: (key: string) -> string,
	-- The week: how many days it has, how many are behind the player and
	-- the one in reach (nil: today's is taken).
	days: number,
	streak: () -> (number, number?),
	views: { { id: string, label: string } },
	view: string,
	setView: (id: string) -> (),
	foot: () -> { text: string, enabled: boolean },
	act: () -> (),
	-- The page has just been brought into view: the tiers fly out.
	arrive: boolean,
	busy: () -> boolean,
}
export type Built = { root: Frame, paint: () -> () }

-- Measured off case4_end (1584 x 672; its page is the box from 110,125 to
-- 1470,650: 1360 x 525) as shares of the page's HEIGHT there, 525: one
-- `unit`. The store's panel on a phone is squatter than that page (2.08 to
-- 1 against 2.59), so the unit is the smaller of the room's height and its
-- width over `wide`: the corner pieces keep to their corners, the toolbox to
-- the foot, and the fan stays clear of the title.
local K = {
	wide = 2.3,
	margin = 0.018, -- the corner pieces from the page's sides, of its width
	top = 0.015,
	foot = 0.042, -- the toolbox, the days and the action from the page's foot
	titleH = 0.15,
	titleW = 0.82,
	chipY = 0.181,
	chipH = 0.072,
	chipW = 0.38,
	tabH = 0.088,
	tabW = 0.228,
	dayH = 0.076,
	dayW = 0.08,
	dayGap = 0.004,
	actionH = 0.137,
	actionW = 0.55,
	-- The toolbox: its height; its mouth, where the light and the cards come
	-- from, this far up it and across it.
	boxH = 0.5,
	mouth = Vector2.new(0.51, 0.6),
	-- A tier's card, and the fan: the cards' middles lie on an arc over the
	-- toolbox, `spread` degrees from the first to the last, each turned as
	-- its place on the arc; `rx`, `ry` the arc's reach across and down,
	-- `top` its highest point, measured up from the toolbox's foot.
	cardW = 0.286,
	cardH = 0.38,
	fan = { spread = 54, rx = 1.245, ry = 1.52, top = 0.724 },
}
-- Reference pixels the pieces are never smaller than.
local SIZES = {
	touch = { tabH = 28, actionH = 44, dayH = 20 },
	pc = { tabH = 34, actionH = 54, dayH = 26 },
}
-- The light. `pool`: on the road under the toolbox; `rays`: out of its
-- mouth (the picture's width in units, how solid at rest and at the burst's
-- peak); `flash`: at the mouth as the cards come out; `shadow`: under the
-- toolbox. Colours as the concept's: sodium on the road, pale gold inside.
local LIGHT = {
	color = Color3.fromRGB(255, 176, 92),
	pale = Color3.fromRGB(255, 226, 170),
	pool = { size = Vector2.new(1.9, 0.5), rest = 0.15 },
	rays = { w = 0.95, rest = 0.3, peak = 0 },
	flash = { size = Vector2.new(0.75, 0.5), peak = 0.1 },
	shadow = { size = Vector2.new(0.86, 0.16), alpha = 0.15 },
}
-- A card. `fill`: its face, top to foot; `band`: its tier's colour laid over
-- the top of the face, this strong at the top edge and gone by this share of
-- the height; `edge`: its outline; `glow`: behind the best tier's card.
local CARD = {
	fill = { Color3.fromRGB(46, 35, 62), Color3.fromRGB(27, 21, 38) },
	band = { alpha = 0.45, reach = 0.42 },
	edge = 1.6,
	radius = 0.075, -- of the width
	nameY = 0.17,
	nameSize = 0.125,
	chanceY = 0.315,
	chanceSize = 0.105,
	artY = 0.66,
	artH = 0.36,
	disc = Color3.fromRGB(168, 168, 174),
	glow = { size = 1.75, alpha = 0.35 },
}
-- The tiers flying out. A card takes `seconds`, each starting `stagger`
-- after the one before, from `from` of its size at the mouth; it rises
-- toward a point `lift` units above its place and `lead` of the way across
-- to it before settling (a curve, as case4_mid catches it). Its beam is as
-- wide as this share of the card and gone by `beamBy` of the way. `wait`:
-- before the first, when the page was not flown to (its slide into view).
local BURST = {
	seconds = 0.6,
	stagger = 0.06,
	wait = 0.16,
	from = 0.12,
	lift = 0.3,
	lead = 0.55,
	beam = { wide = 0.75, alpha = 0.5, by = 0.75 },
	action = 0.35, -- when the action comes up, seconds
}

local ART: { [string]: string } = { legendary = Make.art.tierSun, epic = Make.art.tierEpic, rare = Make.art.tierRare }
local EM = 0.5

local function outBack(t: number): number
	local c1, c3 = 1.4, 2.4
	return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end
local function outCubic(t: number): number
	return 1 - (1 - t) ^ 3
end

type CardView = { root: Frame, scale: UIScale, beam: ImageLabel, chance: TextLabel, at: Vector2, turn: number, w: number }

local function tierCard(parent: Frame, tier: Tier, w: number, h: number, best: boolean): (Frame, UIScale, TextLabel)
	local root = Make.frame(parent, "Tier_" .. tier.key)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	root.ZIndex = 6
	local scale = Make.scale(root)
	if best then
		local glow = Make.image(root, "Glow", Make.art.glow, tier.color, 1 - CARD.glow.alpha)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.fromScale(0.5, 0.5)
		glow.Size = UDim2.fromScale(CARD.glow.size, CARD.glow.size)
	end
	local radius = math.floor(w * CARD.radius + 0.5)
	local face = Make.frame(root, "Face", Color3.new(1, 1, 1), 0)
	face.Size = UDim2.fromScale(1, 1)
	face.ZIndex = 2
	Make.corner(face, radius)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Color = ColorSequence.new(CARD.fill[1], CARD.fill[2])
	fall.Parent = face
	local edge = Make.stroke(face, tier.color, CARD.edge, if best then 0 else 0.2)
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local band = Make.frame(face, "Band", tier.color, 0)
	band.Size = UDim2.fromScale(1, 1)
	Make.corner(band, radius)
	local fade = Instance.new("UIGradient")
	fade.Rotation = 90
	fade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1 - CARD.band.alpha),
		NumberSequenceKeypoint.new(CARD.band.reach, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	fade.Parent = band

	local nameSize = math.floor(math.min(h * CARD.nameSize, (w * 0.9) / (math.max(#tier.name, 4) * EM)))
	local name = Make.text(face, "Name", tier.name, Theme.type.title, tier.color:Lerp(Color3.new(1, 1, 1), 0.15))
	name.TextSize = nameSize
	name.AnchorPoint = Vector2.new(0.5, 0.5)
	name.Position = UDim2.fromScale(0.5, CARD.nameY)
	name.Size = UDim2.new(1, 0, 0, nameSize + 4)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextTruncate = Enum.TextTruncate.None
	name.ZIndex = 3
	local chanceSize = math.floor(h * CARD.chanceSize)
	local chance = Make.text(face, "Chance", "", Theme.type.number, Theme.color.text)
	chance.TextSize = chanceSize
	chance.AnchorPoint = Vector2.new(0.5, 0.5)
	chance.Position = UDim2.fromScale(0.5, CARD.chanceY)
	chance.Size = UDim2.new(1, 0, 0, chanceSize + 4)
	chance.TextXAlignment = Enum.TextXAlignment.Center
	chance.TextTransparency = 0.12
	chance.ZIndex = 3

	local side = math.floor(h * CARD.artH)
	local image = ART[tier.key]
	if image then
		local size = (Make.art.tierArtSize :: { [string]: Vector2 })[tier.key]
		-- Its own soft light under the emblem.
		local halo = Make.image(face, "Halo", Make.art.glow, tier.color, 0.55)
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.fromScale(0.5, CARD.artY)
		halo.Size = UDim2.fromOffset(side * 1.9, side * 1.9)
		halo.ZIndex = 3
		local art = Make.image(face, "Art", image)
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromScale(0.5, CARD.artY)
		art.Size = if size and size.X < size.Y then UDim2.fromOffset(math.floor(side * size.X / size.Y), side) else UDim2.fromOffset(side, if size then math.floor(side * size.Y / size.X) else side)
		art.ZIndex = 4
	else
		-- The plainest tier: a plain disc.
		local disc = Make.frame(face, "Art", Color3.new(1, 1, 1), 0)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		disc.Position = UDim2.fromScale(0.5, CARD.artY)
		disc.Size = UDim2.fromOffset(math.floor(side * 0.8), math.floor(side * 0.8))
		disc.ZIndex = 4
		Make.corner(disc, Theme.radius.pill)
		local shade = Instance.new("UIGradient")
		shade.Rotation = 60
		shade.Color = ColorSequence.new(CARD.disc:Lerp(Color3.new(1, 1, 1), 0.25), CARD.disc:Lerp(Color3.new(0, 0, 0), 0.25))
		shade.Parent = disc
	end
	return root, scale, chance
end

function StoreCase.build(parent: Frame, width: number, height: number?, model: Model): Built
	local touch = model.touch
	local m = if touch then SIZES.touch else SIZES.pc
	local rtl = Loc.rtl()
	local W, H = width, height or 320
	local U = math.min(H, W / K.wide)
	local side = if rtl then -1 else 1
	local margin = math.floor(W * K.margin)
	-- A corner piece's left edge: `x` from the page's near side.
	local function X(x: number, w: number): number
		return if rtl then W - x - w else x
	end

	local root = Make.frame(parent, "Case")
	root.Size = UDim2.fromOffset(W, H)
	Make.solid(root)

	------------------------------------------------------------------
	-- The toolbox and its light.
	------------------------------------------------------------------
	local footY = H - math.floor(U * K.foot)
	local boxH = math.floor(U * K.boxH)
	local boxW = math.floor(boxH * Make.art.caseBoxSize.X / Make.art.caseBoxSize.Y)
	local boxX = math.floor(W / 2)
	local mouth = Vector2.new(boxX + (K.mouth.X - 0.5) * boxW, footY - K.mouth.Y * boxH)

	local pool = Make.image(root, "Pool", Make.art.glow, LIGHT.color, LIGHT.pool.rest)
	pool.AnchorPoint = Vector2.new(0.5, 0.5)
	pool.Position = UDim2.fromOffset(boxX, footY - math.floor(boxH * 0.12))
	pool.Size = UDim2.fromOffset(U * LIGHT.pool.size.X, U * LIGHT.pool.size.Y)
	local shadow = Make.image(root, "Shadow", Make.art.spot, Color3.new(0, 0, 0), LIGHT.shadow.alpha)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	-- (The picture keeps a margin under the toolbox: its foot is this far up.)
	shadow.Position = UDim2.fromOffset(boxX, footY - math.floor(boxH * 0.09))
	shadow.Size = UDim2.fromOffset(U * LIGHT.shadow.size.X, U * LIGHT.shadow.size.Y)
	local raysW = U * LIGHT.rays.w
	local rays = Make.image(root, "Rays", Make.art.caseRays, LIGHT.pale, LIGHT.rays.rest)
	rays.AnchorPoint = Vector2.new(0.5, 1)
	rays.Position = UDim2.fromOffset(mouth.X, mouth.Y + boxH * 0.1)
	rays.Size = UDim2.fromOffset(raysW, raysW * Make.art.caseRaysSize.Y / Make.art.caseRaysSize.X)
	rays.ZIndex = 4
	local raysScale = Make.scale(rays)
	local box = Make.image(root, "Toolbox", Make.art.caseBox)
	box.AnchorPoint = Vector2.new(0.5, 1)
	box.Position = UDim2.fromOffset(boxX, footY)
	box.Size = UDim2.fromOffset(boxW, boxH)
	box.ZIndex = 3
	local flash = Make.image(root, "Flash", Make.art.glow, LIGHT.pale, 1)
	flash.AnchorPoint = Vector2.new(0.5, 0.5)
	flash.Position = UDim2.fromOffset(mouth.X, mouth.Y)
	flash.Size = UDim2.fromOffset(U * LIGHT.flash.size.X, U * LIGHT.flash.size.Y)
	flash.ZIndex = 8

	------------------------------------------------------------------
	-- The tiers, fanned over it.
	------------------------------------------------------------------
	local cardW, cardH = math.floor(U * K.cardW), math.floor(U * K.cardH)
	local cards: { CardView } = {}
	local n = #model.tiers
	for i, tier in model.tiers do
		local a = if n > 1 then math.rad(-K.fan.spread / 2 + K.fan.spread * (i - 1) / (n - 1)) else 0
		local at = Vector2.new(
			boxX + side * math.sin(a) * K.fan.rx * U,
			footY - (K.fan.top - (1 - math.cos(a)) * K.fan.ry) * U
		)
		local beam = Make.image(root, "Beam_" .. tier.key, Make.art.glow, tier.color, 1)
		beam.AnchorPoint = Vector2.new(0.5, 0.5)
		beam.ZIndex = 5
		local card, scale, chance = tierCard(root, tier, cardW, cardH, i == n)
		card.Position = UDim2.fromOffset(at.X, at.Y)
		card.Rotation = side * math.deg(a)
		table.insert(cards, { root = card, scale = scale, beam = beam, chance = chance, at = at, turn = side * math.deg(a), w = cardW })
	end

	------------------------------------------------------------------
	-- The corners: the name and its chip, the views, the week, the action.
	------------------------------------------------------------------
	local titleSize = math.floor(U * K.titleH)
	local titleW = math.floor(U * K.titleW)
	local title = Make.text(root, "Title", string.upper(model.title), Theme.type.hero)
	title.TextSize = titleSize
	title.Position = UDim2.fromOffset(X(margin, titleW), math.floor(U * K.top))
	title.Size = UDim2.fromOffset(titleW, titleSize)
	title.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	title.TextScaled = true
	local titleCap = Instance.new("UITextSizeConstraint")
	titleCap.MaxTextSize = titleSize
	titleCap.MinTextSize = 12
	titleCap.Parent = title

	local chipH = math.max(18, math.floor(U * K.chipH))
	local chip = Make.frame(root, "Chip", Theme.color.text, 0)
	chip.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	chip.Position = UDim2.fromOffset(if rtl then W - margin else margin, math.floor(U * K.chipY))
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.Size = UDim2.fromOffset(0, chipH)
	Make.corner(chip, Theme.radius.pill)
	Make.pad(chip, 0, math.floor(chipH * 0.42), 0, math.floor(chipH * 0.42))
	local chipText = Make.text(chip, "Text", "", Theme.type.label, Theme.color.ink)
	chipText.TextSize = math.floor(chipH * 0.58)
	chipText.AutomaticSize = Enum.AutomaticSize.X
	chipText.Size = UDim2.fromScale(0, 1)
	chipText.TextTruncate = Enum.TextTruncate.None

	-- The page's two views, as the header's tabs are drawn.
	local tabH = math.max(m.tabH, math.floor(U * K.tabH))
	local tabW = math.floor(math.max(U * K.tabW, tabH * 2.5))
	local nest = Make.lean(tabH) - 3
	local views: TabBar.Bar? = nil
	if #model.views > 1 then
		local bar = TabBar.new(root, {
			vertical = false,
			slant = true,
			width = tabW,
			height = tabH,
			gap = -nest,
			style = { font = Theme.type.title.font, size = math.floor(tabH * 0.46) },
			rtl = rtl,
			onPick = function(id: string)
				if not model.busy() then
					model.setView(id)
				end
			end,
		})
		bar.root.Name = "Views"
		local defs: { TabBar.Tab } = {}
		for _, v in model.views do
			table.insert(defs, { id = v.id, label = Loc.t("store.view." .. string.lower(v.id), nil, v.label) })
		end
		bar.set(defs)
		local bw = bar.root.Size.X.Offset
		bar.root.Position = UDim2.fromOffset(X(W - margin - bw, bw), 0)
		bar.pick(model.view, true)
		views = bar
	end

	-- The week: a box a day, the one in reach light, and the last day's
	-- prize after them as a square on its corner.
	local dayH = math.max(m.dayH, math.floor(U * K.dayH))
	local dayW = math.floor(math.max(U * K.dayW, dayH * 1.02))
	local dayGap = math.max(1, math.floor(U * K.dayGap))
	local week = Make.frame(root, "Week")
	local weekW = model.days * (dayW + dayGap) + dayH
	week.Position = UDim2.fromOffset(X(margin, weekW), footY - dayH)
	week.Size = UDim2.fromOffset(weekW, dayH)
	type Day = { back: ImageLabel, word: TextLabel }
	local days: { Day } = {}
	for i = 1, model.days do
		local x = (i - 1) * (dayW + dayGap)
		local back = Make.slant(week, "Day" .. i, dayH, Theme.color.block, Theme.alpha.block)
		back.Position = UDim2.fromOffset(if rtl then weekW - x - dayW else x, 0)
		back.Size = UDim2.fromOffset(dayW, dayH)
		local word = Make.text(week, "Word" .. i, tostring(i), Theme.type.title, Theme.color.textDim)
		word.TextSize = math.floor(dayH * 0.56)
		word.Position = back.Position
		word.Size = back.Size
		word.TextXAlignment = Enum.TextXAlignment.Center
		word.ZIndex = 2
		days[i] = { back = back, word = word }
	end
	local prizeSide = math.floor(dayH * 0.44)
	local prize = Make.frame(week, "Prize")
	prize.AnchorPoint = Vector2.new(0.5, 0.5)
	local prizeX = model.days * (dayW + dayGap) + dayH * 0.5
	prize.Position = UDim2.fromOffset(if rtl then weekW - prizeX else prizeX, dayH / 2)
	prize.Size = UDim2.fromOffset(prizeSide, prizeSide)
	prize.Rotation = 45
	local prizeEdge = Make.stroke(prize, Theme.color.textDim, 1.4, 0)

	local actionH = math.max(m.actionH, math.floor(U * K.actionH))
	local actionW = math.floor(math.max(U * K.actionW, actionH * 4))
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = actionW,
		height = actionH,
		style = { font = Theme.type.button.font, size = math.min(math.floor(actionH * 0.42), math.floor((actionW - 2 * Make.lean(actionH) - 12) / (17 * EM))) },
		sound = "",
		onActivated = function()
			if not model.busy() then
				model.act()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(X(W - margin - actionW, actionW), footY - actionH)
	action.root.ZIndex = 7

	------------------------------------------------------------------
	-- The tiers flying out of the toolbox.
	------------------------------------------------------------------
	local token = 0
	-- Card `c`, `t` of the way from the mouth to its place.
	local function fly(c: CardView, t: number)
		local over = Vector2.new(mouth.X + (c.at.X - mouth.X) * BURST.lead, c.at.Y - BURST.lift * U)
		local e = outCubic(t)
		local p = mouth:Lerp(over, e):Lerp(over:Lerp(c.at, e), e)
		c.root.Position = UDim2.fromOffset(p.X, p.Y)
		c.root.Rotation = c.turn * (0.35 + 0.65 * e)
		c.scale.Scale = BURST.from + (1 - BURST.from) * math.clamp(outBack(t), 0, 1.2)
		-- Its beam: from the mouth to the card, in its colour, while it rises.
		local d = p - mouth
		local length = d.Magnitude
		local b = BURST.beam
		local shown = if t >= b.by then 0 else math.sin(math.pi * math.min(1, t / b.by))
		c.beam.Visible = shown > 0.01 and length > 4
		c.beam.Position = UDim2.fromOffset(mouth.X + d.X / 2, mouth.Y + d.Y / 2)
		c.beam.Size = UDim2.fromOffset(length * 1.25, c.w * c.scale.Scale * b.wide)
		c.beam.Rotation = math.deg(math.atan2(d.Y, d.X))
		c.beam.ImageTransparency = 1 - b.alpha * shown
	end
	local function settle()
		for _, c in cards do
			c.root.Visible = true
			c.root.Position = UDim2.fromOffset(c.at.X, c.at.Y)
			c.root.Rotation = c.turn
			c.scale.Scale = 1
			c.beam.Visible = false
		end
		rays.ImageTransparency = LIGHT.rays.rest
		raysScale.Scale = 1
		flash.ImageTransparency = 1
		box.ImageTransparency = 0
		action.root.Visible = true
	end
	-- Everything the burst brings, away: the toolbox alone (or not even it,
	-- while one is flying here).
	local function hold(boxToo: boolean)
		token += 1
		for _, c in cards do
			c.root.Visible = false
			c.beam.Visible = false
		end
		rays.ImageTransparency = 1
		flash.ImageTransparency = 1
		box.ImageTransparency = if boxToo then 1 else 0
		shadow.ImageTransparency = if boxToo then 1 else LIGHT.shadow.alpha
		action.root.Visible = false
	end
	local function burst(wait: number)
		token += 1
		local mine = token
		box.ImageTransparency = 0
		shadow.ImageTransparency = LIGHT.shadow.alpha
		if Motion.calm() then
			settle()
			return
		end
		-- (In Studio `StoreRate` slows it: CaseFlight.rate.)
		local rate = CaseFlight.rate()
		local each, stagger = BURST.seconds / rate, BURST.stagger / rate
		task.spawn(function()
			if wait > 0 then
				task.wait(wait / rate)
			end
			if token ~= mine or not root.Parent then
				return
			end
			-- The light comes up hard and eases back to how it rests.
			rays.ImageTransparency = 1
			raysScale.Scale = 0.6
			TweenService:Create(rays, TweenInfo.new(0.14 / rate, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = LIGHT.rays.peak }):Play()
			TweenService:Create(raysScale, TweenInfo.new(0.4 / rate, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			flash.ImageTransparency = LIGHT.flash.peak
			TweenService:Create(flash, TweenInfo.new(each, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = 1 }):Play()
			task.delay(0.3 / rate, function()
				if token == mine and rays.Parent then
					TweenService:Create(rays, TweenInfo.new(0.6 / rate, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { ImageTransparency = LIGHT.rays.rest }):Play()
				end
			end)
			task.delay(BURST.action / rate, function()
				if token == mine and action.root.Parent then
					action.root.Visible = true
					Motion.arrive(action.root, Vector2.new(0, Theme.slide * 0.5))
				end
			end)
			local t0 = os.clock()
			local total = each + stagger * (#cards - 1)
			while token == mine and root.Parent do
				local now = os.clock() - t0
				for i, c in cards do
					local t = math.clamp((now - stagger * (i - 1)) / each, 0, 1)
					c.root.Visible = now >= stagger * (i - 1)
					fly(c, t)
				end
				if now >= total then
					break
				end
				RunService.RenderStepped:Wait()
			end
			if token == mine and root.Parent then
				for _, c in cards do
					c.root.Position = UDim2.fromOffset(c.at.X, c.at.Y)
					c.root.Rotation = c.turn
					c.scale.Scale = 1
					c.beam.Visible = false
				end
			end
		end)
	end

	-- A picture that is not showing is not fetched (StoreShelf found the
	-- same of its lid): asked for now, so the burst has its light.
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ rays, flash, box })
		end)
	end)

	-- A toolbox landing from TODAY (UI/CaseFlight) is this one from then on.
	local forget = CaseFlight.arrive(box, function()
		if root.Parent then
			burst(0)
		end
	end)
	root.Destroying:Once(forget)
	if CaseFlight.flying() then
		hold(true)
	elseif model.arrive then
		hold(false)
		burst(BURST.wait)
	else
		settle()
	end

	local function paint()
		chipText.Text = model.chip()
		for i, c in cards do
			c.chance.Text = model.chance(model.tiers[i].key)
		end
		local done, reach = model.streak()
		for i, d in days do
			local lit = i == reach or (reach == nil and i == done)
			local behind = i <= done and not lit
			d.back.ImageColor3 = if lit then Theme.color.text elseif behind then Theme.color.gold else Theme.color.block
			d.back.ImageTransparency = if lit or behind then 0 else Theme.alpha.block
			d.word.TextColor3 = if lit or behind then Theme.color.ink else Theme.color.textDim
		end
		prizeEdge.Color = if done >= model.days then Theme.color.gold else Theme.color.textDim
		local f = model.foot()
		action.setKind(if f.enabled then "primary" else "secondary")
		action.setEnabled(f.enabled)
		action.setText(f.text)
		if views then
			views.pick(model.view)
		end
	end
	paint()

	return { root = root, paint = paint }
end

return StoreCase
