--!strict
-- The store's TODAY in the "Sunset hajwala" theme: what Menu/Today puts on
-- the shelf, drawn as the owner's two picks of 2026-11-12 from the enhance
-- round ("lets leave the top menu bar for last, for now start with
-- implementing this 1:1 ... both versions for me to chose from"). The page
-- is the screen: it has all the room under the store's header, and no panel
-- of the store's behind it.
--
--   "polish" (concept store_today_polish_G: the layout TODAY had, built
--   2026-11-12 from store_today_B and D, with a richer finish). One painted
--   scene behind everything, edge to edge on the screen: a dusk highway,
--   palms, the game's own Kamri sliding across it. Over it one gold-edged
--   frame holding the week's set (a wide card in its top corner: the parts'
--   colours overlapping, the time left, the price and saving along its
--   foot), NEW DROPS and when they change on a dark slanted chip, and the
--   day's drops in one row along its foot; beside the frame the free daily
--   case, a tall card with the red toolbox, and under it the one action.
--
--   "push" (concept store_today_push_H). No scene behind and no frame: the
--   blurred road shows between the pieces. The week's set is a slanted
--   banner with its own picture, the time left on a tab at its top corner,
--   the parts as a row of balls under the name and the price on a slanted
--   block at its foot; the drops are taller cards with a gold top edge; the
--   case is a dark card, FREE in gold along its foot.
--
-- In both, the one action is under the case: OPEN TODAY'S CASE, or what the
-- picked drop or set takes (BUY 9,000, PUT IT ON MY CAR). The concepts show
-- it for the case alone and no way to buy a drop; here it follows the pick.
-- At the far end of the NEW DROPS line, for a drop you do not own, stand
-- its wishlist star and TRY ON. A small LAYOUT chip swaps the two while the
-- owner chooses (it goes with the one not picked).
--
-- The same Model as Menu/Shelf (the welcome still draws through that).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Shine = require(UI:WaitForChild("Shine"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local CaseFlight = require(UI:WaitForChild("CaseFlight"))
local CaseBlock = require(Components:WaitForChild("CaseBlock"))
local PackBanner = require(Components:WaitForChild("PackBanner"))
local DropCard = require(Components:WaitForChild("DropCard"))
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

local StoreShelf = {}

export type Shape = "round" | "wide" | "square"
export type Word = { text: string, kind: "cash" | "robux" | "owned" | "plain" }
-- "open" (the owner, 2026-11-13, of the car menu's looks over the game: "do
-- the same for the store page variants"; idea image store_flow/
-- flow_D_today_over_game): "polish" with its painted scene taken away, so
-- the game shows behind its pieces and the player's own car stands in the
-- open middle where the painted one was.
--
-- "stage" (the owner's pick of 2026-11-18 from the store's reference rounds,
-- concept store4/today_2_stage_tier: "this looks good, the case shoudl be
-- closed - if u click it it should open up and take u to the 'cases' page";
-- of the drops: "colors should be shown like this ... mods/accesories like
-- this ... when u click on it it should open another like confirm
-- page/popup"). "push" where it stands, with three changes. The daily case
-- has no card and no button: its name with its chip, the toolbox standing
-- free on a pool of light, a finger open, and the week's marks under it; a
-- tap anywhere on it runs the case's action, which opens today's case
-- (2026-11-19, the owner's pick of store6/today_a; until then it had the
-- word FREE and the action under it, and its lid lifted where it stood;
-- `flies` sends the toolbox to the CASE page instead, a look the owner
-- dropped). The drops are DropCards (a wet swatch for a colour, the
-- thing itself for a part, what kind of thing it is beside its rarity's
-- mark). And nothing on the shelf is "picked": a tap on a drop or the set
-- opens it (`open`), so the action is always the case's, and the NEW DROPS
-- line carries no star, no TRY ON and no LAYOUT chip.
export type Variant = "polish" | "push" | "open" | "stage"
export type Card = {
	key: string,
	name: string,
	rare: boolean,
	color: Color3,
	shape: Shape,
	draw: (tile: Frame) -> (),
	-- "stage": what kind of thing it is (PAINT, EXHAUST), and its picture:
	-- a swatch of `swatch` (how wet: `gloss`), or the part `object` tinted
	-- `tint` with `over` laid on it; with neither, `draw`.
	kind: string?,
	swatch: Color3?,
	gloss: number?,
	object: string?,
	tint: Color3?,
	box: Rect?,
	over: DropCard.Over?,
}
-- One of a set's parts, for the list its banner shows opened.
-- (`object`: a part with a picture of its own, a wheel or a lamp, tinted
-- `tint`. In the list its disc shows that; in the banner's row of balls every
-- part is `draw`'s, as on the garage's tiles.)
-- `shine`: a paint, whose disc catches the light.
export type Part = { name: string, draw: (tile: Frame) -> (), owned: () -> boolean, object: string?, tint: Color3?, shine: boolean? }
export type Hero = {
	key: string,
	name: string,
	color: Color3,
	parts: { (tile: Frame) -> () },
	off: string,
	-- "stage": with these a tap on the banner opens it where it stands (the
	-- list of the set's parts, BUY SET); without, the tap is `open`'s.
	items: { Part }?,
}
export type Clock = {
	-- How long until the drops change ("6h 32m"), and the set's line.
	drops: string,
	hero: string,
}
-- The packs on sale, shifting (Menu/Packs): in the week's set's place, and
-- the whole of the new first page (UI/Screens/StoreFront). `start` the one
-- up, `turned` told as they turn, `open` one's showroom, `buy` its purchase.
export type Packs = { look: string, lookWord: string, nextLook: () -> (), slides: { PackBanner.Slide }, start: number, turned: (i: number) -> (), open: (id: string) -> (), buy: (id: string) -> () }
export type Week = { days: number, at: () -> (number, number?) }
export type Model = {
	-- How the daily case stands (CaseBlock.LOOKS), and the chip that walks it.
	caseLook: { look: string, word: string, next: () -> () }?,
	touch: boolean,
	intro: boolean,
	-- Which of the two looks, what the chip that swaps them says ("1/2")
	-- and its press.
	variant: Variant,
	switchWord: string,
	switch: () -> (),
	hero: Hero?,
	packs: Packs?,
	case: Card,
	drops: { Card },
	chosen: () -> string,
	word: (key: string) -> Word,
	starred: (key: string) -> boolean,
	clock: () -> Clock,
	pick: (key: string) -> (),
	-- "stage": a tap on a drop or the set opens it; the case's lid has just
	-- lifted (its sound).
	open: ((key: string) -> ())?,
	lift: (() -> ())?,
	-- "stage", a set with `items`: BUY SET's press on the opened banner;
	-- whether the banner starts opened (the page built again while it was),
	-- and its being opened or shut by a tap.
	heroBuy: (() -> ())?,
	heroOpen: boolean?,
	heroOpened: ((open: boolean) -> ())?,
	-- "stage": the daily case's week, for its marks under the toolbox: how
	-- many days, and how many are behind the player and the one in reach.
	week: Week?,
	-- "stage": the case's tap sends the toolbox flying to the CASE page (the
	-- "fan" look of that page); otherwise the action just runs.
	flies: boolean?,
	-- The action for what is picked: its words, whether it can be pressed,
	-- and the press.
	foot: () -> { text: string, enabled: boolean },
	act: () -> (),
	-- A second action's words (TRY ON), nil for none, and its press.
	second: () -> string?,
	secondAct: () -> (),
	-- The picked drop's wishlist star: on, off, or nil for none; its press.
	wish: () -> boolean?,
	star: () -> (),
	tap: (target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?) -> (),
	busy: () -> boolean,
}
export type Built = { root: Frame, paint: () -> (), celebrate: (key: string) -> () }

-- "polish", measured off store_today_polish_G (1584 x 672; its frame is the
-- box from 90,125 to 1495,650: 1405 x 525) as shares of the room.
local POLISH = {
	pad = 0.016, -- inside the frame, of the width
	side = 0.252, -- the case's column, of the width
	setW = 0.489, -- the set's card
	setH = 0.343,
	setY = 0.032,
	lineY = 0.552, -- NEW DROPS: its top, and its chip's height
	lineH = 0.082,
	cardH = 0.314, -- a drop's card
	actionH = 0.147,
	caseGap = 0.028, -- the case to the action, of the height
	-- The scene. The room is the picture's box of `frameH` pixels from
	-- `frameTop` down; it is laid `over` times larger than that, since it
	-- must reach past the room to the screen's own edges (the top row, a
	-- notch's strips, a phone's home bar), lifted `lift` of the height, and
	-- so across that the car's tail (`carRight`, its pixels) ends on the
	-- frame's edge, as the concept draws it.
	frameTop = 125,
	frameH = 525,
	carRight = 1105,
	over = 1.06,
	lift = 0.02,
	-- The frame's fill falls dark toward its foot, under the drops: this
	-- see-through at its top, this at its foot.
	shade = { top = 1, foot = 0.45 },
}
-- "push", off store_today_push_H (its pieces span 265,140 to 1335,640: a
-- block 1070 x 500) as shares of that block. The block keeps the concept's
-- shape, as tall as the room less `margin` of it above and below.
local PUSH = {
	aspect = 1070 / 500,
	margin = 0.04,
	side = 0.257, -- the case's column, of the block's width
	sideGap = 0.019, -- the banner to that column
	bannerH = 0.45, -- of the block's height
	lineY = 0.514, -- NEW DROPS: its middle
	cardY = 0.56, -- the drops' top
	cardGap = 0.0103, -- between drops, of the width
	cardInset = 0.012, -- the drops start this far in
	cardsW = 0.719, -- and span this much
	caseH = 0.816,
	actionH = 0.15,
	-- The world behind is clearer than a store page's (the concept's road is
	-- lit): Menu/Today sets its dim by this.
}
-- Reference pixels that do not follow the room: the least the case's column
-- and the action may be, the NEW DROPS line's second button, the star, and
-- the chip that swaps the two looks.
local SIZES = {
	touch = { sideMin = 172, actionMin = 44, secondW = 92, switchW = 48, switchH = 44 },
	pc = { sideMin = 240, actionMin = 54, secondW = 120, switchW = 64, switchH = 46 },
}
-- A card picked grows; this much room is kept round the drops for it.
local INSET = 6
-- The longest words the action carries (OPEN TODAY'S CASE), and a capital's
-- width as a share of its size (PassCard's EM), for a size that fits.
local ACTION_LETTERS = 17
local EM = 0.5
-- A colour too dark to show on the dusk (a black, a limo tint) washes as the
-- panel's lighter step instead (PosterCard's rule).
local DARK_VALUE = 0.22

type Box = { x: number, y: number, w: number, h: number }
-- What a big card is told on every paint.
type PieceState = { picked: boolean, word: string, kind: ItemCard.WordKind, clock: string? }
type Piece = { root: Frame, set: (s: PieceState) -> (), press: (down: boolean) -> (), pop: () -> () }

-- "stage": the set's banner opened by a tap (the owner, 2026-11-19, of the
-- concept store8/set_c: "for the upper thing when u click it it should expand
-- down ... and display all the items that come in that pack and push the
-- other shop items out of the way"; then, of the five reference frames,
-- "this: [set_c]"). The banner's two slanted sides run on down to the foot of
-- the page's left side; the set's parts leave their row of balls for a list
-- down its leading side, each with its name; the price drops to a dark band
-- along the foot with BUY SET at its far end; and NEW DROPS and the drops
-- are pushed down off the page, a small tab at the page's foot bringing them
-- back (a tap on the panel does the same). Shares of the opened panel's
-- height, and of its width where said. `listTop`, `listFoot` and `footTop`
-- are also tools/concepts/panel_shade.swift's, which draws the dark behind
-- them: keep the two agreeing.
local OPEN = {
	-- The lower edge coming down and the drops going, seconds; the banner's
	-- own picture giving way to the panel's. (0.32 and 0.18 at first, each
	-- piece on its own: the owner, 2026-11-19, "make the animation/transition
	-- smoother". Then one 0.5 s move that every piece shares, on a quint
	-- curve; of that, "it lags a bit": measured at a steady 60 frames a
	-- second, so the lag was the curve, whose last 220 ms moved the edge
	-- under a pixel a frame, a crawl in whole-pixel steps. A cubic curve over
	-- 0.4 s crawls for 90 ms. The curve is `glide`'s.)
	seconds = 0.4,
	fade = 0.2,
	-- (The picture does not move or change: the banner's is the top of the
	-- panel's, Make.art.todaySetShut. It was another painting that gave way
	-- to the panel's, which slid 0.099 of the panel's height to bring its
	-- car to where the banner's had been; the owner, 2026-11-19: "i dont
	-- want it to look like the picture is resizing/lagging".)
	-- The names come in over the last of the move (from this share of it),
	-- and go in the first of it shutting.
	namesFrom = 0.2,
	listTop = 0.235,
	listFoot = 0.815,
	footTop = 0.83,
	-- The outline's foot: the lowest strip of the panel's outline (its lower
	-- edge and both rounded corners), of the panel's height. It is a piece of
	-- its own that rides the lower edge down, so the moving edge is the
	-- panel's real foot.
	foot = 40 / 632,
	-- BUY SET stands this far inside the panel's side, its foot and the
	-- band's top, pixels.
	buyGap = 5,
	-- And this far inside its slanted side.
	buySide = 12,
	-- A part's disc, its middle from the panel's left (of the width), and
	-- where its name starts and how tall its letters are.
	-- (The type and the discs measured against the reference again after the
	-- first build read small beside it, the owner: "the text/style needs to
	-- match more of the refference": names 0.062 to 0.082, discs 0.125 to
	-- 0.137, the price's row 0.105 to 0.125.)
	disc = 0.137,
	discX = 0.124,
	nameX = 0.195,
	nameW = 0.4,
	name = 0.082,
	-- The foot: the price's row, where it starts (of the width), and BUY
	-- SET (of the width; a finger high at least).
	price = 0.2,
	priceX = 0.03,
	-- A part's own picture on its disc, of the disc.
	object = 0.84,
	buyW = 0.3,
	buyMin = 40,
	buyWord = 0.5,
	-- A paint's disc catches the light: a white sheen across it, this
	-- see-through at its brightest.
	sheen = 0.55,
	-- The tab that brings the drops back: its height in pixels, and how far
	-- under the panel.
	tab = 24,
	tabGap = 4,
}

-- A move that takes `seconds` (none: at once).
local function glide(o: Instance, seconds: number, goal: { [string]: any })
	if seconds <= 0 then
		for k, v in goal do
			(o :: any)[k] = v
		end
		return
	end
	TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out), goal):Play()
end

local function kindOf(w: Word): ItemCard.WordKind
	return if w.kind == "cash" then "price" elseif w.kind == "robux" then "other" elseif w.kind == "owned" then "yours" else "note"
end

local function wordOf(w: Word): string
	return if w.kind == "owned" then (string.gsub(w.text, "^✓%s*", "")) else w.text
end

local function washOf(color: Color3): Color3
	local _, _, value = color:ToHSV()
	return if value < DARK_VALUE then Theme.color.line else color
end

-- An outline that runs from sand gold along the top to the plain hairline
-- (Panel's finish).
local function goldEdge(o: GuiObject, thickness: number): (UIStroke, UIGradient)
	local edge = Make.stroke(o, Color3.new(1, 1, 1), thickness, 0.05)
	local run = Instance.new("UIGradient")
	run.Rotation = 90
	run.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.gold),
		ColorSequenceKeypoint.new(0.5, Theme.color.line),
		ColorSequenceKeypoint.new(1, Theme.color.line),
	})
	run.Parent = edge
	return edge, run
end

-- How a big card answers a pick and a press: it steps out a little picked,
-- dips under a finger (PosterCard's, pattern E).
local function lift(root: GuiObject): ((on: boolean) -> (), (down: boolean) -> (), () -> ())
	local scale = Make.scale(root)
	local was = false
	local function rest(): number
		return if was then 1 + (Theme.pickScale - 1) / 2 else 1
	end
	return function(on: boolean)
		if on ~= was then
			was = on
			Motion.play(scale, Theme.motion.pick, { Scale = rest() })
		end
	end, function(down: boolean)
		if down then
			Motion.play(scale, Theme.motion.pressDown, { Scale = rest() * Theme.pressScale })
		else
			Motion.play(scale, Theme.motion.pressUp, { Scale = rest() })
		end
	end, function()
		if Motion.calm() then
			return
		end
		scale.Scale = rest() * Theme.pressScale
		Motion.play(scale, Theme.motion.pop, { Scale = rest() })
	end
end

-- The set's parts as balls that overlap, `d` across, from `x` (the row's
-- leading edge) with their middles on `y`; `gap`: apart by it instead.
local function balls(holder: GuiObject, draws: { (tile: Frame) -> () }, x: number, y: number, d: number, fromRight: boolean, gap: number?): { Frame }
	local out: { Frame } = {}
	local n = #draws
	local step = if gap then d + gap else math.floor(d * 0.66)
	local span = d + step * math.max(n - 1, 0)
	for i, draw in draws do
		local ball = Make.frame(holder, `Part{i}`, Color3.new(1, 1, 1), 0)
		ball.AnchorPoint = Vector2.new(0, 0.5)
		ball.Position = UDim2.fromOffset((if fromRight then x - span else x) + step * (i - 1), y)
		ball.Size = UDim2.fromOffset(d, d)
		ball.ZIndex = 1 + i
		ball.ClipsDescendants = true
		Make.corner(ball, Theme.radius.pill)
		Make.stroke(ball, Theme.color.ground, math.max(2, math.floor(d * 0.05)), 0)
		pcall(function(): any
			draw(ball)
			return nil
		end)
		for _, c in ball:GetChildren() do
			if c:IsA("GuiObject") then
				c.ZIndex = 1 + i
				if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
					Make.corner(c, Theme.radius.pill)
				end
			end
		end
		table.insert(out, ball)
	end
	return out
end

-- A price's row: the coin, the word, a chip (a set's saving). Returns the
-- row and what paints it.
local function priceRow(parent: GuiObject, height: number, chipText: string, rtl: boolean): (Frame, (st: PieceState, onLight: boolean) -> ())
	local row = Make.frame(parent, "Price")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, height)
	Make.list(row, false, math.max(5, math.floor(height * 0.18)), rtl)
	local coinSize = math.floor(height * 0.56)
	local coin = Make.image(row, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(coinSize, coinSize)
	local word = Make.text(row, "Word", "", Theme.type.number, Theme.color.gold)
	word.LayoutOrder = 2
	word.TextSize = math.floor(height * 0.52)
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, height)
	word.TextTruncate = Enum.TextTruncate.None
	local chip: TextLabel? = nil
	if chipText ~= "" then
		local c = Make.text(row, "Chip", chipText, Theme.type.label, Theme.color.goldInk)
		c.LayoutOrder = 3
		c.TextSize = math.floor(height * 0.4)
		c.BackgroundColor3 = Theme.color.gold
		c.BackgroundTransparency = 0
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, math.floor(height * 0.62))
		c.TextTruncate = Enum.TextTruncate.None
		Make.corner(c, Theme.radius.sm)
		Make.pad(c, 0, 7, 0, 7)
		chip = c
	end
	return row, function(st: PieceState, onLight: boolean)
		coin.Visible = st.kind == "price"
		word.Text = if st.kind == "yours" then `✓ {st.word}` else st.word
		word.TextColor3 = if st.kind == "yours" then Theme.color.owned
			elseif onLight then Theme.color.ink
			elseif st.kind == "note" then Theme.color.textDim
			else Theme.color.gold
		if chip then
			chip.Visible = st.kind ~= "yours"
		end
	end
end

-- A foot strip whose bottom corners follow its card's: a rounded block
-- taller than the strip, cut off square at the strip's top (PosterCard's;
-- Roblox does not clip to a rounded corner).
local function footStrip(card: GuiObject, height: number, radius: number): (Frame, Frame)
	local box = Make.frame(card, "Foot")
	box.AnchorPoint = Vector2.new(0, 1)
	box.Position = UDim2.fromScale(0, 1)
	box.Size = UDim2.new(1, 0, 0, height)
	box.ClipsDescendants = true
	local fill = Make.frame(box, "Fill", Theme.color.ground, 0.4)
	fill.Position = UDim2.fromOffset(0, -radius)
	fill.Size = UDim2.new(1, 0, 1, radius)
	Make.corner(fill, radius)
	return box, fill
end

----------------------------------------------------------------------
-- The week's set.
----------------------------------------------------------------------

-- "polish": a wide card, the set's colour washing in from its leading side.
local function setCard(root: Frame, h: Hero, b: Box, rtl: boolean): Piece
	local radius = Theme.radius.lg - 2
	local card = Make.frame(root, "Card_" .. h.key, Color3.new(1, 1, 1), 0)
	card.Position = UDim2.fromOffset(b.x, b.y)
	card.Size = UDim2.fromOffset(b.w, b.h)
	Make.solid(card)
	Make.corner(card, radius)
	local color = washOf(h.color)
	local wash = Instance.new("UIGradient")
	wash.Rotation = if rtl then 180 else 0
	wash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(Theme.color.ground, 0.4)),
		ColorSequenceKeypoint.new(0.5, color:Lerp(Theme.color.panel, 0.72)),
		ColorSequenceKeypoint.new(1, Theme.color.panel),
	})
	wash.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.06),
		NumberSequenceKeypoint.new(0.6, 0.16),
		NumberSequenceKeypoint.new(1, 0.3),
	})
	wash.Parent = card
	local edge, run = goldEdge(card, Theme.stroke.hair)

	local pad = math.max(10, math.floor(b.h * 0.13))
	local footH = math.floor(b.h * 0.317)
	local topH = b.h - footH
	local align = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local half = math.floor(b.w * 0.56)
	local function line(name: string, text: string, style: Theme.TextStyle, color: Color3?, size: number, y: number): TextLabel
		local t = Make.text(card, name, text, style, color)
		t.TextSize = size
		t.AnchorPoint = Vector2.new(0, 0.5)
		t.Position = UDim2.fromOffset(if rtl then b.w - pad - half else pad, y)
		t.Size = UDim2.fromOffset(half, size + 4)
		t.TextXAlignment = align
		return t
	end
	local titleSize = math.floor(b.h * 0.2)
	line("Label", "SET", Theme.type.label, Theme.color.textDim, math.max(11, math.floor(b.h * 0.105)), math.floor(topH * 0.2))
	local title = line("Title", string.upper(h.name), Theme.type.hero, nil, titleSize, math.floor(topH * 0.51))
	title.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = titleSize
	cap.MinTextSize = 10
	cap.Parent = title
	local clock = line("Clock", "", Theme.type.label, Theme.color.gold, math.max(12, math.floor(b.h * 0.115)), math.floor(topH * 0.83))

	-- The parts, over the far half.
	local d = math.floor(math.min(topH * 0.74, (b.w - half - pad) / 3))
	balls(card, h.parts, if rtl then pad else b.w - pad, math.floor(topH / 2), d, not rtl)

	local _, fill = footStrip(card, footH, radius)
	local row, paintRow = priceRow(card, footH, h.off, rtl)
	row.AnchorPoint = Vector2.new(if rtl then 1 else 0, 1)
	row.Position = UDim2.new(if rtl then 1 else 0, if rtl then -pad else pad, 1, 0)

	local picked, press, pop = lift(card)
	return {
		root = card,
		set = function(st: PieceState)
			fill.BackgroundColor3 = if st.picked then Theme.color.text else Theme.color.ground
			fill.BackgroundTransparency = if st.picked then 0 else 0.4
			run.Enabled = not st.picked
			edge.Color = if st.picked then Theme.color.gold else Color3.new(1, 1, 1)
			edge.Thickness = if st.picked then Theme.stroke.picked else Theme.stroke.hair
			paintRow(st, st.picked)
			clock.Text = st.clock or ""
			picked(st.picked)
		end,
		press = press,
		pop = pop,
	}
end

-- "push": a slanted banner with its own picture.
-- What a banner that opens is told: how tall it stands opened, the set's
-- parts for its list, BUY SET's press, and what makes a control on it take
-- its own taps (else the banner under it would take them and shut).
-- The banner's outline is gold along its top and the plain hairline from
-- this share of its height down.
local EDGE_GOLD = 0.6
-- The packs' banner starts this much of the set's height lower.
local PACK_UNDER = 0.07
type Opens = { height: number, items: { Part }, buy: () -> (), own: (o: GuiObject) -> () }
-- `hit` is what a tap on the banner lands on (the banner, or the whole panel
-- once opened); `open` opens or shuts it over `seconds`.
type SetPiece = Piece & { hit: GuiObject, open: ((on: boolean, seconds: number) -> ())? }

-- The light that crosses the week's set: how strong (0 is solid white), how
-- often and how long it takes, seconds.
local GLINT = { strength = 0.6, every = 3.4, across = 1.1 }

local function setBanner(root: Frame, h: Hero, b: Box, opens: Opens?): SetPiece
	-- The banner leans: its side is this far right of its foot's at `y`.
	local leanPx = b.h * Make.art.todayBannerLean / Make.art.todayBannerSize.Y
	local function leanAt(y: number): number
		return math.floor(leanPx * (1 - y / b.h))
	end
	-- Opened, its two slanted sides run on down: the panel's foot stands `dx`
	-- left of the banner's, and the panel is `PW` by `PH`. (Not opening, the
	-- panel is the banner.)
	local PH = if opens then opens.height else b.h
	local dx = math.floor(leanPx * PH / b.h - leanPx + 0.5)
	local PW = b.w + dx
	-- The outline's foot is a piece of its own while the banner can open
	-- (OPEN.foot): this tall.
	local footH = if opens then math.floor(PH * OPEN.foot + 0.5) else 0
	-- Everything stands in the panel's box; the banner is its top right part.
	-- (The box turns about the banner's middle, so the banner dips under a
	-- finger where it stands.)
	local cx, cy = dx + math.floor(b.w / 2), math.floor(b.h / 2)
	local holder = Make.frame(root, "Card_" .. h.key)
	holder.AnchorPoint = Vector2.new(cx / PW, cy / PH)
	holder.Position = UDim2.fromOffset(b.x - dx + cx, b.y + cy)
	holder.Size = UDim2.fromOffset(PW, PH)
	-- (Under everything else: BUY SET, over it, takes its own taps.)
	local hit = Make.frame(holder, "Hit")
	hit.Position = UDim2.fromOffset(dx, 0)
	hit.Size = UDim2.fromOffset(b.w, b.h)
	Make.solid(hit)

	local washColor = washOf(h.color):Lerp(Theme.color.ground, 0.45)
	-- The set's colour, over a picture's leading third.
	local function washed(image: ImageLabel)
		local fade = Instance.new("UIGradient")
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.2),
			NumberSequenceKeypoint.new(0.28, 0.5),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		fade.Parent = image
	end
	-- An outline gold along its top, the plain hairline from `plainFrom` of
	-- its height down.
	local function edged(image: ImageLabel, plainFrom: number): UIGradient
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.color.gold),
			ColorSequenceKeypoint.new(plainFrom, Theme.color.line),
			ColorSequenceKeypoint.new(1, Theme.color.line),
		})
		run.Parent = image
		return run
	end

	-- The opened panel, under the banner: a window on it that grows downward.
	local window: Frame? = nil
	local buy: Button.Button? = nil
	local names: { TextLabel } = {}
	if opens then
		local w = Make.frame(holder, "Open")
		w.Size = UDim2.fromOffset(PW, b.h)
		w.ClipsDescendants = true
		w.Visible = false
		window = w
		local function layer(name: string, image: string, color: Color3?): ImageLabel
			local i = Make.image(w, name, image, color)
			i.Size = UDim2.fromOffset(PW, PH)
			return i
		end
		layer("Art", Make.art.todaySet)
		washed(layer("Wash", Make.art.todaySetMask, washColor))
		layer("Shade", Make.art.todaySetShade, Theme.color.ground)
		-- (Its outline less the foot, which rides the lower edge.)
		local outline = layer("Edge", Make.art.todaySetEdge)
		outline.Size = UDim2.fromOffset(PW, PH - footH)
		outline.ImageRectSize = Vector2.new(Make.art.todaySetSize.X, Make.art.todaySetSize.Y * (1 - footH / PH))
		-- (Gold as far down as the banner's own outline is and no further,
		-- so the two are one colour wherever both stand. Its gold ran 0.6 of
		-- the panel's height, past the banner's foot: as the panel's outline
		-- took over, the banner's lower left turned gold beside a plain foot,
		-- the owner, 2026-11-19, "some golden edge leak happens".)
		edged(outline, EDGE_GOLD * (b.h - footH) / (PH - footH))
		-- BUY SET: at the far end of the foot's band, the raised block every
		-- menu's action is, its foot clear of the panel's slanted side.
		local gap = OPEN.buyGap
		local bandH = PH - math.floor(PH * OPEN.footTop)
		local buyH = math.max(OPEN.buyMin, bandH - 2 * gap - Theme.raisedLift)
		local buyW = math.floor(PW * OPEN.buyW)
		local buyTop = PH - gap - buyH
		-- (The panel's right side at the button's foot.)
		local sideAt = PW - (dx + leanPx) * (buyTop + buyH) / PH
		local button = Button.new(w, {
			text = "BUY SET",
			kind = "primary",
			width = buyW,
			height = buyH,
			style = { font = Theme.type.button.font, size = math.min(math.floor(buyH * OPEN.buyWord), math.floor((buyW - 16) / (7 * EM))) },
			straight = true,
			raised = true,
			fade = true,
			sound = "",
			onActivated = opens.buy,
		})
		button.root.Name = "Buy"
		button.root.Position = UDim2.fromOffset(math.floor(sideAt - OPEN.buySide - buyW), buyTop)
		opens.own(button.root)
		buy = button
	end

	-- The banner as it stands shut: its picture, the set's colour over its
	-- leading third, its outline. (Everything on it is laid out in its box.)
	local card = Make.frame(holder, "Shut")
	card.Position = UDim2.fromOffset(dx, 0)
	card.Size = UDim2.fromOffset(b.w, b.h)
	-- (A banner that opens shows the top of its panel's painting.)
	local art = Make.image(card, "Art", if opens then Make.art.todaySetShut else Make.art.todayBanner)
	art.Size = UDim2.fromScale(1, 1)
	local wash = Make.image(card, "Wash", Make.art.todayBannerMask, washColor)
	wash.Size = UDim2.fromScale(1, 1)
	washed(wash)
	-- A light crosses the banner now and then, in its own leaning shape
	-- ("TODAY comes alive", 2026-12-11).
	local glint = Make.image(card, "Glint", Make.art.todayBannerMask, Color3.new(1, 1, 1))
	glint.Size = UDim2.fromScale(1, 1)
	Shine.run(Shine.band(glint, GLINT.strength), GLINT.every, GLINT.across)
	-- (Over the two blocks in its corners, whose outer sides are its own.
	-- Less its foot while it can open: the panel's foot piece is that.)
	local edge = Make.image(card, "Edge", Make.art.todayBannerEdge)
	edge.Size = UDim2.fromScale(1, 1 - footH / b.h)
	edge.ImageRectSize = Vector2.new(Make.art.todayBannerSize.X, Make.art.todayBannerSize.Y * (1 - footH / b.h))
	edge.ZIndex = 2
	local run = edged(edge, EDGE_GOLD)
	local pad = math.floor(b.h * 0.1)

	-- The set's name, and the time left on a dark chip beside it (the owner's
	-- pick of 2026-12-08, "A, cleaned up"; the chip was the banner's top
	-- corner, its words a third smaller).
	local words = string.upper(h.name)
	local titleSize = math.min(math.floor(b.h * 0.23), math.floor(b.w * 0.42 / (math.max(#words, 1) * EM)))
	local titleY = math.floor(b.h * 0.22)
	local head = Make.frame(card, "Head")
	head.AnchorPoint = Vector2.new(0, 0.5)
	head.AutomaticSize = Enum.AutomaticSize.X
	head.Position = UDim2.fromOffset(leanAt(titleY) + pad, titleY)
	head.Size = UDim2.fromOffset(0, titleSize + 6)
	Make.list(head, false, math.floor(b.h * 0.07)).VerticalAlignment = Enum.VerticalAlignment.Center
	local title = Make.text(head, "Title", words, Theme.type.hero)
	title.LayoutOrder = 1
	title.TextSize = titleSize
	title.AutomaticSize = Enum.AutomaticSize.X
	title.Size = UDim2.fromOffset(0, titleSize + 6)
	title.TextTruncate = Enum.TextTruncate.None
	local clock = Make.text(head, "Clock", "", Theme.type.label)
	clock.LayoutOrder = 2
	clock.TextSize = math.floor(b.h * 0.125)
	clock.BackgroundColor3 = Theme.color.ground
	clock.BackgroundTransparency = 0.15
	clock.AutomaticSize = Enum.AutomaticSize.X
	clock.Size = UDim2.fromOffset(0, math.floor(b.h * 0.185))
	clock.TextTruncate = Enum.TextTruncate.None
	Make.corner(clock, Theme.radius.sm)
	Make.pad(clock, 0, 9, 0, 9)

	-- The parts: a row of balls under the name.
	local d = math.floor(b.h * 0.26)
	local ballsY = math.floor(b.h * 0.515)
	local discs = balls(card, h.parts, leanAt(ballsY) + pad - 2, ballsY, d, false, math.floor(b.h * 0.04))

	-- The price, on the banner's lower corner.
	local priceH = math.floor(b.h * 0.31)
	local block = Make.frame(card, "PriceBlock")
	block.AutomaticSize = Enum.AutomaticSize.X
	block.AnchorPoint = Vector2.new(0, 1)
	block.Position = UDim2.fromOffset(0, math.floor(b.h * 0.975))
	block.Size = UDim2.fromOffset(0, priceH)
	local row, paintRow = priceRow(block, priceH, h.off, false)
	-- (Its words start under the balls' leading side.)
	Make.pad(row, 0, 10, 0, pad + 2)

	-- Opening: the balls go to their rows down the panel's leading side, a
	-- name beside each; the price to the foot's band; the banner's picture
	-- gives way to the panel's as the window on that grows.
	local open: ((on: boolean, seconds: number) -> ())? = nil
	local footPiece: ImageLabel? = nil
	local w = window
	if opens and w then
		local n = math.max(#opens.items, 1)
		local rowH = PH * (OPEN.listFoot - OPEN.listTop) / n
		local discOpen = math.min(PH * OPEN.disc, rowH - 6)
		type Mover = { o: GuiObject, scale: UIScale, home: UDim2, away: UDim2, grown: number }
		local movers: { Mover } = {}
		-- The outline's foot: the panel's lower edge and both its rounded
		-- corners, one piece that is the banner's foot shut and the panel's
		-- opened and rides the window's lower edge between the two (both
		-- sides lean alike, so the foot is the same shape at any height: it
		-- only shifts along the slant). The moving edge was a straight
		-- hairline short of both sides, over the window's square cut, while
		-- the banner's own foot faded where it stood: the owner, 2026-11-19,
		-- of "the edges ... during the animation".
		local foot = Make.image(holder, "Foot", Make.art.todaySetEdge, Theme.color.line)
		foot.Size = UDim2.fromOffset(PW, footH)
		foot.ImageRectSize = Vector2.new(Make.art.todaySetSize.X, Make.art.todaySetSize.Y * footH / PH)
		foot.ImageRectOffset = Vector2.new(0, Make.art.todaySetSize.Y * (1 - footH / PH))
		local footShut, footOpen = UDim2.fromOffset(dx, b.h - footH), UDim2.fromOffset(0, PH - footH)
		foot.Position = footShut
		footPiece = foot
		for i, disc in discs do
			local y = PH * OPEN.listTop + rowH * (i - 0.5)
			local shown = opens.items[i]
			local object = if shown then shown.object else nil
			if shown and shown.shine then
				local sheen = Make.frame(disc, "Sheen", Color3.new(1, 1, 1), 0)
				sheen.Size = UDim2.fromScale(1, 1)
				sheen.ZIndex = disc.ZIndex
				Make.corner(sheen, Theme.radius.pill)
				local across = Instance.new("UIGradient")
				across.Rotation = 55
				across.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.3, OPEN.sheen),
					NumberSequenceKeypoint.new(0.5, 1),
					NumberSequenceKeypoint.new(0.75, 0.8),
					NumberSequenceKeypoint.new(1, 1),
				})
				across.Parent = sheen
			end
			if shown and object then
				local back = Make.frame(disc, "ObjectBack", Theme.color.ground, 0)
				back.Size = UDim2.fromScale(1, 1)
				back.ZIndex = disc.ZIndex
				Make.corner(back, Theme.radius.pill)
				local image = Make.image(disc, "Object", object, shown.tint)
				image.AnchorPoint = Vector2.new(0.5, 0.5)
				image.Position = UDim2.fromScale(0.5, 0.5)
				image.Size = UDim2.fromScale(OPEN.object, OPEN.object)
				image.ScaleType = Enum.ScaleType.Fit
				image.ZIndex = disc.ZIndex
			end
			table.insert(movers, {
				o = disc :: GuiObject,
				scale = Make.scale(disc),
				home = disc.Position,
				-- (A disc grows about its leading side's middle.)
				away = UDim2.fromOffset(math.floor(PW * OPEN.discX - discOpen / 2) - dx, math.floor(y)),
				grown = discOpen / d,
			})
			local part = opens.items[i]
			if part then
				local name = Make.text(card, `Name{i}`, string.upper(part.name), Theme.type.title)
				name.TextSize = math.max(11, math.floor(PH * OPEN.name))
				name.AnchorPoint = Vector2.new(0, 0.5)
				name.Position = UDim2.fromOffset(math.floor(PW * OPEN.nameX) - dx, math.floor(y))
				name.Size = UDim2.fromOffset(math.floor(PW * OPEN.nameW), math.floor(rowH))
				name.RichText = true
				name.TextTransparency = 1
				names[i] = name
			end
		end
		local bandH = PH - math.floor(PH * OPEN.footTop)
		local grown = PH * OPEN.price / priceH
		table.insert(movers, {
			o = block :: GuiObject,
			scale = Make.scale(block),
			home = block.Position,
			away = UDim2.fromOffset(math.floor(PW * OPEN.priceX) - dx, PH - math.floor((bandH - priceH * grown) / 2)),
			grown = grown,
		})
		local opened = false
		open = function(on: boolean, seconds: number)
			opened = on
			if on then
				w.Visible = true
			end
			hit.Position = UDim2.fromOffset(if on then 0 else dx, 0)
			hit.Size = if on then UDim2.fromOffset(PW, PH) else UDim2.fromOffset(b.w, b.h)
			glide(w, seconds, { Size = UDim2.fromOffset(PW, if on then PH else b.h) })
			glide(foot, seconds, { Position = if on then footOpen else footShut })
			for _, mv in movers do
				glide(mv.o, seconds, { Position = if on then mv.away else mv.home })
				glide(mv.scale, seconds, { Scale = if on then mv.grown else 1 })
			end
			-- (The names: in over the last of it, out in the first.)
			local wait = if on then seconds * OPEN.namesFrom else 0
			local span = if on then seconds - wait else seconds * OPEN.namesFrom
			local function named()
				if opened == on then
					for _, name in names do
						glide(name, span, { TextTransparency = if on then 0 else 1 })
					end
				end
			end
			if wait > 0 then
				task.delay(wait, named)
			else
				named()
			end
			-- The banner's own picture: gone early going down, back late
			-- coming up, so the panel's is whole behind it either way.
			local fade = math.min(seconds, OPEN.fade * seconds / OPEN.seconds)
			local function picture()
				if opened == on then
					for _, image in { art, wash, edge } do
						glide(image, fade, { ImageTransparency = if on then 1 else 0 })
					end
				end
			end
			if on or seconds <= 0 then
				picture()
			else
				task.delay(seconds - fade, picture)
			end
			if not on then
				local function shut()
					if not opened then
						w.Visible = false
					end
				end
				if seconds <= 0 then
					shut()
				else
					task.delay(seconds, shut)
				end
			end
		end
	end

	local picked, dip, pop = lift(holder)
	-- (A banner that opens does not dip under a finger: the dip shrank it for
	-- the length of the press and its spring back overshot while the panel
	-- was already opening, so every edge moved twice. Its answer to a tap is
	-- the opening. One that opens a sheet dips as every card does.)
	local function press(down: boolean)
		if not open then
			dip(down)
		end
	end
	return {
		root = holder,
		hit = hit :: GuiObject,
		open = open,
		set = function(st: PieceState)
			run.Enabled = not st.picked
			edge.ImageColor3 = if st.picked then Theme.color.gold else Color3.new(1, 1, 1)
			if footPiece then
				footPiece.ImageColor3 = if st.picked then Theme.color.gold else Theme.color.line
			end
			paintRow(st, false)
			clock.Text = st.clock or ""
			picked(st.picked)
			if buy then
				buy.root.Visible = st.kind ~= "yours"
			end
			if opens then
				local tick = `  <font color="#{Theme.color.owned:ToHex()}">✓</font>`
				for i, name in names do
					local part = opens.items[i]
					name.Text = string.upper(part.name) .. (if part.owned() then tick else "")
				end
			end
		end,
		press = press,
		pop = pop,
	}
end

----------------------------------------------------------------------
-- The free daily case.
----------------------------------------------------------------------

-- A tall dark card: its name, the red toolbox, its word along the foot.
-- "polish" picked turns the foot to a light block with dark words; "push"
-- keeps the foot dark, its word in gold in the middle, and a picked card's
-- outline goes gold all round.
local function caseCard(root: Frame, c: Card, b: Box, push: boolean, rtl: boolean): Piece
	local radius = Theme.radius.lg
	local card = Make.frame(root, "Card_" .. c.key, Color3.new(1, 1, 1), 0)
	card.Position = UDim2.fromOffset(b.x, b.y)
	card.Size = UDim2.fromOffset(b.w, b.h)
	card.ClipsDescendants = true
	Make.solid(card)
	Make.corner(card, radius)
	local wash = Instance.new("UIGradient")
	wash.Rotation = 62
	wash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.panelHi),
		ColorSequenceKeypoint.new(0.5, Theme.color.panel),
		ColorSequenceKeypoint.new(1, Theme.color.block),
	})
	wash.Transparency = NumberSequence.new(if push then 0.04 else 0.1)
	wash.Parent = card
	local edge, run = goldEdge(card, if push then Theme.stroke.hair else Theme.stroke.picked)

	local pad = math.max(10, math.floor(b.w * 0.075))
	local footH = math.floor(b.h * (if push then 0.15 else 0.16))
	local titleSize = math.floor(math.min(b.h * 0.105, (b.w - 2 * pad) / (10 * 0.5)))
	local title = Make.text(card, "Title", string.upper(c.name), Theme.type.hero)
	title.TextSize = titleSize
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromOffset(pad, math.floor(b.h * 0.135))
	title.Size = UDim2.new(1, -2 * pad, 0, titleSize + 6)
	title.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	title.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = titleSize
	cap.MinTextSize = 10
	cap.Parent = title

	local boxTop = math.floor(b.h * 0.25)
	local box = Make.image(card, "Toolbox", Make.art.toolbox)
	box.ScaleType = Enum.ScaleType.Fit
	box.Position = UDim2.fromOffset(pad, boxTop)
	box.Size = UDim2.fromOffset(b.w - 2 * pad, b.h - footH - boxTop - math.floor(b.h * 0.04))

	local _, fill = footStrip(card, footH, radius)
	local word = Make.text(card, "Word", "", Theme.type.hero, Theme.color.gold)
	word.TextSize = math.floor(footH * 0.5)
	word.AnchorPoint = Vector2.new(0, 1)
	word.Position = UDim2.new(0, pad, 1, 0)
	word.Size = UDim2.new(1, -2 * pad, 0, footH)
	word.TextXAlignment = if push then Enum.TextXAlignment.Center elseif rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	word.TextScaled = true
	local wordCap = Instance.new("UITextSizeConstraint")
	wordCap.MaxTextSize = math.floor(footH * 0.5)
	wordCap.MinTextSize = 9
	wordCap.Parent = word

	local picked, press, pop = lift(card)
	return {
		root = card,
		set = function(st: PieceState)
			local light = st.picked and not push
			fill.BackgroundColor3 = if light then Theme.color.text else Theme.color.ground
			fill.BackgroundTransparency = if light then 0 else 0.4
			word.Text = st.word
			word.TextColor3 = if light then Theme.color.ink elseif st.kind == "note" then Theme.color.textDim else Theme.color.gold
			-- Picked, the outline is gold all round; resting, "push" fades
			-- it to the hairline and "polish" keeps a quieter gold.
			run.Enabled = not st.picked
			edge.Color = if st.picked then Theme.color.gold else Color3.new(1, 1, 1)
			edge.Thickness = if st.picked then Theme.stroke.picked else Theme.stroke.hair
			picked(st.picked)
		end,
		press = press,
		pop = pop,
	}
end

-- "stage": no card and, since 2026-11-19, no button (the owner, of the
-- concept store6/today_a: "do this kind of [its case: the name with its chip,
-- the toolbox a finger open, the week's seven marks]"). The case's name with
-- its chip beside it, the toolbox standing free on a pool of warm light, a
-- finger open while today's case waits, and under it the week's days. The
-- whole of it is the tap: today's case opens (Menu/Today). Shares of the
-- column, which is the
-- block's whole height: off today_a (its block is 140 to 640 down, 500).
local STAGE = {
	-- The banner and the drops under it are as wide as "push" makes them
	-- (PUSH.side, sideGap: the owner, 2026-11-19, "extend the image thing
	-- [the set's banner] to its origional length", after a day when the case's
	-- column was widened into it). The case stands `caseGap` of the block's
	-- width past the banner and may reach `reach` past the block's own edge,
	-- into the margin, for the room its name and chip need; the block and
	-- that reach are centred together on the page, never nearer its edges
	-- than `edge` (reference pixels).
	-- (0.04, and 0.02 further right, until the owner's pick of 2026-12-08,
	-- "A, cleaned up", whose OPEN FREE wants the width.)
	caseGap = 0.012,
	reach = 0.05,
	edge = 6,
	-- A little more room than "push" between the banner, the NEW DROPS line
	-- and the drops, and between two drops (the same request: "increase
	-- overall spacing in this page a bit"): the line's middle and the drops'
	-- top, of the block's height, and the gap between drops, of its width.
	lineY = 0.53,
	cardY = 0.585,
	cardGap = 0.016,
	-- The name's middle and its size.
	titleY = 0.075,
	titleSize = 0.085,
	boxY = 0.165, -- the toolbox's box: from here ...
	boxH = 0.42, -- ... at most this tall, and this share of the column's width
	boxW = 0.74,
	-- OPEN FREE: its foot (its lip's), its height (a finger's at least), how
	-- far inside the column's sides and its words' size, of its height.
	openFoot = 0.86,
	openH = 0.15,
	openIn = 0.05,
	openWord = 0.5,
	-- The shut toolbox's picture, whose shape the box takes.
	aspect = 512 / 442,
	-- The week: its marks' middle, how far across they run (of the column),
	-- a mark's size, the line between two, and the number in each, of it.
	weekY = 0.955,
	weekW = 0.94,
	mark = 0.07,
	weekLine = 0.006,
	weekWord = 0.66,
	-- The warm light the toolbox stands in (tuned live in the emulator,
	-- 2026-11-18, against the concept): its colour; a pool on the road at
	-- the toolbox's foot and a wider glow behind it, each with its middle
	-- and size in the toolbox's box, and how see-through. Both reach far past
	-- the toolbox: a glow its own size hides behind it (seen: nothing showed
	-- at 1.6 wide).
	light = Color3.fromRGB(255, 176, 92),
	pool = { at = Vector2.new(0.5, 0.93), size = Vector2.new(2.1, 0.8), rest = 0.25 },
	back = { at = Vector2.new(0.5, 0.55), size = Vector2.new(1.9, 1.8), rest = 0.6 },
	-- Its shadow on the road: how dark (its transparency), its size in the
	-- box's, where its middle stands.
	shadow = { alpha = 0.05, size = Vector2.new(1, 0.22), at = Vector2.new(0.52, 0.92) },
	-- The free case's call while today's waits (the owner, 2026-12-11: "liven
	-- up the store", then concept 1 of the store's page, "TODAY comes alive":
	-- the gold STORE tile's lights on the case itself). Rays turn behind the
	-- toolbox (`reach` of the box's width long, this see-through, a turn in
	-- `turn` seconds) in a breathing light (`halo` of its width across); the
	-- toolbox rocks every `rest` seconds (degrees, and a hop in its own
	-- heights); a red FREE flag leans on its top corner (`flag` of the box's
	-- height tall, its middle at `flagAt` in the box); a light crosses OPEN
	-- FREE and the week's set every `every` seconds; a ring leaves today's
	-- mark every `ring` seconds, growing to `ringTo` times the mark.
	call = {
		reach = 0.9, rays = 0.55, turn = 18,
		halo = 1.7, haloBright = 0.45, haloDim = 0.75,
		rest = 1.7, rock = { { -6, -0.05 }, { 5, -0.065 }, { -3, -0.02 }, { 0, 0 } }, step = 0.2,
		flag = 0.2, flagAt = Vector2.new(0.86, 0.2),
		sheen = 0.5, every = 3.4,
		ring = 1.6, ringTo = 2.1,
	},
	-- Each picture's box in the shut one's, so the three toolboxes' bodies
	-- lie on each other (measured off the trimmed pictures, 512 x 442, 512 x
	-- 436 and 512 x 489: their bodies' left edges and feet): left, top,
	-- right, bottom as shares. The open one's lid stands above the box.
	frames = {
		shut = Rect.new(0, 0, 1, 1),
		ajar = Rect.new(0, 0.009, 1, 0.995),
		open = Rect.new(0.003, -0.129, 1.018, 0.994),
	},
}
type StagePiece = Piece & { open: (done: () -> ()) -> (), button: Button.Button }
local function caseStage(root: Frame, c: Card, b: Box, lift: (() -> ())?, week: Week?, rtl: boolean, flies: boolean, act: () -> (), look: string): StagePiece
	local holder = Make.frame(root, "Card_" .. c.key)
	holder.Position = UDim2.fromOffset(b.x, b.y)
	holder.Size = UDim2.fromOffset(b.w, b.h)
	Make.solid(holder)

	-- The owner's looks of 2026-12-25 (CaseBlock); "now" is the toolbox below.
	local block = if look ~= "now" then CaseBlock.new(holder, look, b.w, b.h) else nil

	local titleSize = math.floor(b.h * STAGE.titleSize)
	local title = Make.text(holder, "Title", string.upper(c.name), Theme.type.hero)
	title.TextSize = titleSize
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromOffset(b.w / 2, math.floor(b.h * STAGE.titleY))
	title.Size = UDim2.fromOffset(b.w, titleSize + 6)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextTruncate = Enum.TextTruncate.None

	local boxW = math.floor(math.min(b.w * STAGE.boxW, b.h * STAGE.boxH * STAGE.aspect))
	local boxH = math.floor(boxW / STAGE.aspect)
	local box = Make.frame(holder, "Toolbox")
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Position = UDim2.fromOffset(b.w / 2, math.floor(b.h * STAGE.boxY))
	box.Size = UDim2.fromOffset(boxW, boxH)
	box.Visible = block == nil
	local scale = if block then block.scale else Make.scale(box)
	type Light = { at: Vector2, size: Vector2, rest: number }
	local function light(lightName: string, k: Light): ImageLabel
		local l = Make.image(box, lightName, Make.art.glow, STAGE.light, k.rest)
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.fromScale(k.at.X, k.at.Y)
		l.Size = UDim2.fromScale(k.size.X, k.size.Y)
		return l
	end
	light("Back", STAGE.back)
	light("Light", STAGE.pool)
	local K = STAGE.call
	local call = Make.frame(box, "Call")
	call.Size = UDim2.fromScale(1, 1)
	call.Visible = false
	Shine.burst(call, boxW / 2, boxH * 0.55, boxW * K.reach, 4, K.rays, K.turn)
	Shine.halo(call, boxW / 2, boxH * 0.6, boxW * K.halo, Shine.WARM, K.haloBright, K.haloDim)
	local shadow = Make.image(box, "Shadow", Make.art.spot, Color3.new(0, 0, 0), STAGE.shadow.alpha)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.fromScale(STAGE.shadow.at.X, STAGE.shadow.at.Y)
	shadow.Size = UDim2.fromScale(STAGE.shadow.size.X, STAGE.shadow.size.Y)
	local function frame(frameName: string, image: string, r: Rect, shown: boolean): ImageLabel
		local i = Make.image(box, frameName, image, nil, if shown then 0 else 1)
		i.Position = UDim2.fromScale(r.Min.X, r.Min.Y)
		i.Size = UDim2.fromScale(r.Width, r.Height)
		i.ZIndex = 2
		return i
	end
	local shut = frame("Shut", Make.art.toolbox, STAGE.frames.shut, false)
	local ajar = frame("Ajar", Make.art.toolboxAjar, STAGE.frames.ajar, true)
	-- The pictures the flight to CASE swaps to are not on the page, so they
	-- are not fetched until asked for (seen 2026-11-18: IsLoaded false until
	-- shown): asked for now, or the lid would come up as nothing.
	task.spawn(function()
		local ahead: { Instance } = { shut, ajar }
		for _, image in { Make.art.toolboxOpen, Make.art.caseBox } do
			local i = Instance.new("ImageLabel")
			i.Image = image
			table.insert(ahead, i)
		end
		pcall(function()
			ContentProvider:PreloadAsync(ahead)
		end)
	end)

	-- The week's days: a mark each, joined by a line, the last a square on
	-- its corner; behind the player filled gold, the one in reach filled
	-- light and larger.
	type Mark = { ring: UIStroke, dot: Frame, word: TextLabel }
	local marks: { Mark } = {}
	if week and week.days > 1 then
		local n = week.days
		local size = math.max(8, math.floor(b.h * STAGE.mark))
		local span = b.w * STAGE.weekW - size
		local x0 = b.w / 2 - span / 2
		local y = math.floor(b.h * STAGE.weekY)
		local thick = math.max(1, math.floor(b.h * STAGE.weekLine + 0.5))
		local wordSize = math.max(9, math.floor(size * STAGE.weekWord))
		local function xOf(i: number): number
			local a = (i - 1) / (n - 1)
			return x0 + span * (if rtl then 1 - a else a)
		end
		for i = 1, n do
			local last = i == n
			if i < n then
				local from, to = math.min(xOf(i), xOf(i + 1)), math.max(xOf(i), xOf(i + 1))
				local line = Make.frame(holder, "Line" .. i, Theme.color.text, 0.35)
				line.AnchorPoint = Vector2.new(0, 0.5)
				line.Position = UDim2.fromOffset(from + size / 2, y)
				line.Size = UDim2.fromOffset(to - from - size, thick)
			end
			local dot = Make.frame(holder, "Day" .. i, Theme.color.block, 0)
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Position = UDim2.fromOffset(xOf(i), y)
			dot.Size = UDim2.fromOffset(if last then size * 0.86 else size, if last then size * 0.86 else size)
			if last then
				dot.Rotation = 45
			else
				Make.corner(dot, Theme.radius.pill)
			end
			local ring = Make.stroke(dot, Theme.color.text, 1.4, 0.15)
			local word = Make.text(holder, "Word" .. i, tostring(i), Theme.type.title)
			word.ZIndex = 2
			word.TextSize = wordSize
			word.AnchorPoint = Vector2.new(0.5, 0.5)
			word.Position = UDim2.fromOffset(xOf(i), y)
			word.Size = UDim2.fromOffset(size * 2, wordSize + 4)
			word.TextXAlignment = Enum.TextXAlignment.Center
			marks[i] = { dot = dot, ring = ring, word = word }
		end
	end

	-- OPEN FREE, or when the next case comes (the owner's pick of
	-- 2026-12-08; the toolbox alone was the tap from 2026-11-19, and still
	-- is one).
	local openH = math.max(40, math.floor(b.h * STAGE.openH))
	local openW = math.floor(b.w * (1 - 2 * STAGE.openIn))
	local button = Button.new(holder, {
		text = "OPEN FREE",
		kind = "primary",
		width = openW,
		height = openH,
		style = { font = Theme.type.button.font, size = math.floor(openH * STAGE.openWord) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = act,
	})
	button.root.Name = "Open"
	button.root.Position = UDim2.fromOffset(math.floor((b.w - openW) / 2), math.floor(b.h * STAGE.openFoot) - openH)
	button.root.ZIndex = 3

	-- The call's other parts: the flag, the light across OPEN FREE, the ring
	-- on today's mark.
	local flagH = math.max(13, math.floor(boxH * K.flag))
	local flag = Shine.ribbon(holder, Loc.t("bubble.free"), flagH, math.floor(flagH * 0.66), math.max(1, math.floor(flagH * 0.1)))
	flag.AnchorPoint = Vector2.new(0.5, 0.5)
	flag.Position = UDim2.fromOffset(b.w / 2 + boxW * (K.flagAt.X - 0.5), math.floor(b.h * STAGE.boxY) + boxH * K.flagAt.Y)
	if block then
		flag.Position = UDim2.fromOffset(block.flag.X, block.flag.Y)
	end
	flag.Rotation = 7
	flag.ZIndex = 4
	flag.Visible = false
	Shine.sway(flag, 0.9, { Rotation = 2 })
	local sheen: GuiObject? = nil
	local face = button.root:FindFirstChild("Face")
	if face and face:IsA("GuiObject") then
		local band = Shine.sheenOn(face, Theme.radius.md, K.sheen)
		sheen = band.Parent :: GuiObject
		Shine.run(band, K.every)
	end
	local ring = Make.frame(holder, "Ring")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Visible = false
	Make.corner(ring, Theme.radius.pill)
	local ringLine = Make.stroke(ring, Theme.color.text, 1.4, 0.1)
	local ringScale = Make.scale(ring)
	if not Motion.calm() then
		local info = TweenInfo.new(K.ring, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, -1)
		ringScale.Scale = 0.8
		TweenService:Create(ringScale, info, { Scale = K.ringTo }):Play()
		TweenService:Create(ringLine, info, { Transparency = 1 }):Play()
	end
	local ringAt: number? = nil

	-- The toolbox rocks while it calls: a few quick leans and a hop, then rest.
	local rocking = 0
	local ajarHome = UDim2.fromScale(STAGE.frames.ajar.Min.X, STAGE.frames.ajar.Min.Y)
	local function rock(on: boolean)
		rocking += 1
		local mine = rocking
		ajar.Rotation = 0
		ajar.Position = ajarHome
		if not on or Motion.calm() then
			return
		end
		task.spawn(function()
			while mine == rocking and holder.Parent do
				task.wait(K.rest)
				for _, k in K.rock do
					if mine ~= rocking then
						return
					end
					TweenService:Create(ajar, TweenInfo.new(K.step, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
						Rotation = k[1],
						Position = ajarHome + UDim2.fromScale(0, k[2]),
					}):Play()
					task.wait(K.step)
				end
			end
		end)
	end

	-- Whether today's case waits: the toolbox a finger open, or shut.
	local ready = true
	local hidden = false
	local calling = false
	local function show()
		shut.ImageTransparency = if hidden or ready then 1 else 0
		ajar.ImageTransparency = if hidden or not ready then 1 else 0
		shadow.ImageTransparency = if hidden then 1 else STAGE.shadow.alpha
		local calls = ready and not hidden
		call.Visible = calls
		flag.Visible = calls
		if sheen then
			sheen.Visible = calls
		end
		ring.Visible = calls and ringAt ~= nil and not Motion.calm()
		if block then
			block.ready(ready)
		elseif calls ~= calling then
			calling = calls
			rock(calls)
		end
	end

	return {
		root = holder,
		button = button,
		set = function(st: PieceState)
			-- (The word is FREE while today's waits, else when the next comes.)
			ready = st.kind ~= "note"
			button.setKind(if ready then "primary" else "secondary")
			button.setText(if ready then "OPEN FREE" else st.word)
			ringAt = nil
			if week then
				local done, reach = week.at()
				for i, mk in marks do
					local lit = i == reach or (reach == nil and i == done)
					if lit and i < #marks then
						ringAt = i
						ring.Position = mk.dot.Position
						ring.Size = mk.dot.Size
					end
					local behind = i <= done and not lit
					local on = if behind then Theme.color.gold else Theme.color.text
					mk.dot.BackgroundColor3 = if lit or behind then on else Theme.color.block
					mk.ring.Color = if i == #marks then Theme.color.gold else on
					mk.word.TextColor3 = if lit or behind then Theme.color.ink else mk.ring.Color
				end
			end
			show()
		end,
		press = function(down: boolean)
			if hidden then
				return
			end
			if down then
				Motion.play(scale, Theme.motion.pressDown, { Scale = Theme.pressScale })
			else
				Motion.play(scale, Theme.motion.pressUp, { Scale = 1 })
			end
		end,
		pop = function() end,
		-- `done` is the case's action. `flies`: it changes the page, and the
		-- toolbox leaves for the CASE page first.
		open = function(done: () -> ())
			if hidden then
				return
			end
			if not flies or block then
				done()
				return
			end
			if lift and not Motion.calm() then
				lift()
			end
			scale.Scale = 1
			CaseFlight.fly({
				box = box,
				ajar = { image = Make.art.toolboxAjar, rect = STAGE.frames.ajar },
				open = { image = Make.art.toolboxOpen, rect = STAGE.frames.open },
				hide = function(on: boolean)
					hidden = on
					if holder.Parent then
						show()
					end
				end,
			}, done)
		end,
	}
end

function StoreShelf.build(parent: Frame, width: number, height: number?, model: Model): Built
	local touch = model.touch
	local m = if touch then SIZES.touch else SIZES.pc
	local rtl = Loc.rtl()
	local W, H = width, height or 400
	local stage = model.variant == "stage"
	local push = model.variant == "push" or stage
	local function X(x: number, w: number): number
		return if rtl then W - x - w else x
	end
	local function boxAt(x: number, y: number, w: number, h: number): Box
		return { x = X(x, w), y = y, w = w, h = h }
	end

	local root = Make.frame(parent, "Shelf")
	root.Size = UDim2.fromOffset(W, H)

	------------------------------------------------------------------
	-- Where everything stands.
	------------------------------------------------------------------
	local setBox: Box, caseBox: Box, actionBox: Box
	-- The NEW DROPS line (its top and height), the drops' row and a drop's
	-- width, the gap between drops, and where the layout's chip stands.
	local leftX: number, leftW: number, lineY: number, lineH: number
	local rowY: number, cardH: number, gap: number
	local switchBox: Box
	-- "stage": how tall the set's banner stands opened (the block), and the
	-- block's foot.
	local openH, blockFoot = 0, H
	if push then
		local k = PUSH
		local bh = math.floor(H * (1 - 2 * k.margin))
		local bw = math.floor(bh * k.aspect)
		if bw > W then
			bw = W
			bh = math.floor(bw / k.aspect)
		end
		local bx, by = math.floor((W - bw) / 2), math.floor((H - bh) / 2)
		if stage then
			bx = math.max(STAGE.edge, math.floor((W - bw * (1 + STAGE.reach)) / 2))
		end
		openH, blockFoot = bh, by + bh
		local sideW = math.max(m.sideMin, math.floor(bw * k.side))
		local sideX = bx + bw - sideW
		local bannerW = sideX - math.floor(bw * k.sideGap) - bx
		local actionH = math.max(m.actionMin, math.floor(bh * k.actionH))
		setBox = boxAt(bx, by, bannerW, math.floor(bh * k.bannerH))
		if stage then
			-- The case: no action under it, the block's height, from past the
			-- banner to a little past the block (STAGE.caseGap, reach).
			local caseX = bx + bannerW + math.floor(bw * STAGE.caseGap)
			local caseR = math.min(W - STAGE.edge, bx + bw + math.floor(bw * STAGE.reach))
			caseBox = boxAt(caseX, by, caseR - caseX, bh)
		else
			caseBox = boxAt(sideX, by, sideW, math.floor(bh * k.caseH))
		end
		actionBox = boxAt(sideX, by + bh - actionH, sideW, actionH)
		-- ("stage": the drops span the banner exactly, edge to edge under it.)
		leftX = if stage then bx else bx + math.floor(bw * k.cardInset)
		leftW = if stage then bannerW else math.min(math.floor(bw * k.cardsW), sideX - 4 - leftX)
		lineH = math.max(24, math.floor(bh * 0.08))
		lineY = by + math.floor(bh * (if stage then STAGE.lineY else k.lineY)) - math.floor(lineH / 2)
		rowY = by + math.floor(bh * (if stage then STAGE.cardY else k.cardY))
		cardH = by + bh - rowY
		gap = math.max(6, math.floor(bw * (if stage then STAGE.cardGap else k.cardGap)))
		-- The whole block counts as the screen: a tap between its pieces
		-- does not close the store.
		local block = Make.frame(root, "Block")
		block.Position = UDim2.fromOffset(bx, by)
		block.Size = UDim2.fromOffset(bw, bh)
		Make.solid(block)
		-- The chip: in the margin beside the block, or over the banner's
		-- far corner where there is none.
		local roomLeft = bx - 6
		switchBox = if roomLeft >= m.switchW then boxAt(bx - 6 - m.switchW, by + bh - m.switchH, m.switchW, m.switchH)
			-- (The banner's picture end, which is its right in every language:
			-- mirrored, the chip lay over the set's name, seen 2026-11-13.)
			else { x = setBox.x + bannerW - m.switchW - 30, y = by + 6, w = m.switchW, h = m.switchH }
	else
		local k = POLISH
		local pad = math.max(10, math.floor(W * k.pad))
		local sideW = math.max(m.sideMin, math.floor(W * k.side))
		local sideX = W - pad - sideW
		local mainW = sideX - pad
		local actionH = math.max(m.actionMin, math.floor(H * k.actionH))
		local actionY = H - pad - actionH
		setBox = boxAt(pad, math.floor(H * k.setY), math.min(math.floor(W * k.setW), mainW - 2 * pad), math.floor(H * k.setH))
		caseBox = boxAt(sideX, 0, sideW, actionY - math.floor(H * k.caseGap))
		actionBox = boxAt(sideX, actionY, sideW, actionH)
		leftX = pad
		leftW = mainW - pad - math.floor(pad * 0.6)
		lineH = math.max(24, math.floor(H * k.lineH))
		lineY = math.floor(H * k.lineY)
		cardH = math.floor(H * k.cardH)
		rowY = H - pad - cardH
		gap = math.max(6, math.floor(pad * 0.7))
		switchBox = boxAt(mainW - math.floor(pad * 0.6) - m.switchW, math.floor(H * k.setY), m.switchW, m.switchH)

		-- The scene: the whole screen's, in two halves side by side, laid
		-- so its frame is this room. "open" has none: the game is its scene.
		if model.variant ~= "open" then
			local art = Make.art.todayPlateSize
			local scale = H / k.frameH * k.over
			local sw, sh = art.X * scale, art.Y * scale
			local sx = math.floor(mainW - k.carRight * scale)
			local sy = math.floor(-k.frameTop * scale - H * k.lift)
			local halfW = math.ceil(sw / 2)
			local left = Make.image(root, "SceneLeft", Make.art.todayPlateLeft)
			left.Position = UDim2.fromOffset(sx, sy)
			left.Size = UDim2.fromOffset(halfW, math.ceil(sh))
			local right = Make.image(root, "SceneRight", Make.art.todayPlateRight)
			-- A pixel under the first, so no line of the road shows between.
			right.Position = UDim2.fromOffset(sx + halfW - 1, sy)
			right.Size = UDim2.fromOffset(halfW, math.ceil(sh))
		end

		-- The frame round everything, a faint line; and the gold-edged one
		-- that holds the set and the drops, its foot shaded under them.
		local outer = Make.frame(root, "Outer")
		outer.Size = UDim2.fromOffset(W, H)
		Make.corner(outer, Theme.radius.lg)
		Make.stroke(outer, Theme.color.line, Theme.stroke.hair, 0.35)
		Make.solid(outer)
		local main = Make.frame(root, "Main", Theme.color.ground, 0)
		main.Position = UDim2.fromOffset(X(0, mainW), 0)
		main.Size = UDim2.fromOffset(mainW, H)
		Make.corner(main, Theme.radius.lg)
		local shade = Instance.new("UIGradient")
		shade.Rotation = 90
		shade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, k.shade.top),
			NumberSequenceKeypoint.new(0.5, k.shade.top),
			NumberSequenceKeypoint.new(1, k.shade.foot),
		})
		shade.Parent = main
		goldEdge(main, Theme.stroke.hair + 0.5)
	end

	type Shown = { key: string, item: ItemCard.Card?, piece: Piece?, root: Frame }
	local shown: { Shown } = {}
	local heroKey: string? = nil

	-- The week's set. "stage", with its parts listed: a tap opens the banner
	-- where it stands, and the rest of the page's left side is pushed down
	-- off it (`pushRest`, set where that is built); another shuts it.
	local heroOpen = false
	local heroSet: { open: ((on: boolean, seconds: number) -> ())? }? = nil
	local pushRest: ((on: boolean, seconds: number) -> ())? = nil
	local lookChip: GuiObject? = nil
	local function openHero(on: boolean, instant: boolean)
		local p = heroSet
		local open = if p then p.open else nil
		if not open or on == heroOpen then
			return
		end
		heroOpen = on
		local seconds = if instant or Motion.calm() then 0 else OPEN.seconds / CaseFlight.rate()
		open(on, seconds)
		if lookChip then
			lookChip.Visible = not on
		end
		if pushRest then
			pushRest(on, seconds)
		end
	end
	local function tapHero(on: boolean)
		if model.busy() then
			return
		end
		openHero(on, false)
		local said = model.heroOpened
		if said then
			said(on)
		end
	end
	local packs = model.packs
	local h = if packs then nil else model.hero
	if packs then
		-- (A little lower and shorter than the set's banner, so the car's
		-- roof stands over its top edge and clear of the tabs.)
		local under = math.floor(setBox.h * PACK_UNDER)
		local banner = PackBanner.new(root, {
			width = setBox.w,
			height = setBox.h - under,
			slides = packs.slides,
			start = packs.start,
			turned = packs.turned,
			openHeight = openH - under,
			look = packs.look,
			view = function(id: string)
				if not model.busy() then
					packs.open(id)
				end
			end,
			buy = function(id: string)
				if not model.busy() then
					packs.buy(id)
				end
			end,
			own = function(o: GuiObject)
				model.tap(o, nil, function() end)
			end,
		})
		heroSet = banner
		banner.root.Position = UDim2.fromOffset(setBox.x + math.floor(setBox.w / 2), setBox.y + under + math.floor((setBox.h - under) / 2))
		banner.root.ZIndex = 2
		model.tap(banner.hit, nil, banner.visit)
		model.tap(banner.more, nil, function()
			tapHero(not heroOpen)
		end)
	end
	if h then
		local p: Piece
		local target: GuiObject
		if push then
			local items, buy = h.items, model.heroBuy
			local opens: Opens? = nil
			if stage and items and #items > 0 and buy then
				opens = {
					height = openH,
					items = items,
					buy = function()
						if not model.busy() then
							buy()
						end
					end,
					own = function(o: GuiObject)
						model.tap(o, nil, function() end)
					end,
				}
			end
			local banner = setBanner(root, h, setBox, opens)
			heroSet = banner
			p, target = banner, banner.hit
		else
			p = setCard(root, h, setBox, rtl)
			target = p.root
		end
		heroKey = h.key
		table.insert(shown, { key = h.key, piece = p, root = p.root })
		local set = heroSet
		local opening = set ~= nil and set.open ~= nil
		model.tap(target, nil, function()
			local open = model.open
			if opening then
				tapHero(not heroOpen)
			elseif stage and open then
				open(h.key)
			else
				model.pick(h.key)
			end
		end, p.press)
	end

	-- The daily case, and the action under it. "stage": a tap on either
	-- lifts the toolbox's lid, then the action runs.
	local staged: StagePiece? = nil
	local function act()
		if model.busy() then
			return
		end
		if staged and model.foot().enabled then
			staged.open(function()
				if root.Parent and not model.busy() then
					model.act()
				end
			end)
		else
			model.act()
		end
	end
	if stage then
		local piece = caseStage(root, model.case, caseBox, model.lift, model.week, rtl, model.flies == true, act, if model.caseLook then model.caseLook.look else "now")
		staged = piece
		-- (OPEN FREE takes its own taps: the case under it does not answer
		-- them too.)
		model.tap(piece.button.root, nil, function() end)
	end
	local case: Piece = staged or caseCard(root, model.case, caseBox, push, rtl)
	table.insert(shown, { key = model.case.key, piece = case, root = case.root })
	model.tap(case.root, nil, function()
		if staged then
			act()
		else
			model.pick(model.case.key)
		end
	end, case.press)

	local lean = Make.lean(actionBox.h)
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = actionBox.w,
		height = actionBox.h,
		style = {
			font = Theme.type.button.font,
			size = math.min(math.floor(actionBox.h * 0.42), math.floor((actionBox.w - 2 * lean - 12) / (ACTION_LETTERS * EM))),
		},
		sound = "",
		onActivated = act,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(actionBox.x, actionBox.y)
	-- ("stage" since 2026-11-19: the case itself is the tap.)
	action.root.Visible = not stage

	-- The line over the drops: when they change ("polish": on a dark
	-- slanted chip); at its far end the picked drop's star and TRY ON.
	local chipH = lineH
	local chip = Make.frame(root, "Clock")
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	chip.Position = UDim2.fromOffset(if rtl then W - leftX else leftX, lineY)
	chip.Size = UDim2.fromOffset(0, chipH)
	local chipLean = Make.lean(chipH)
	if not push then
		Make.solid(chip)
		local chipBack = Make.slant(chip, "Back", chipH, Theme.color.block, Theme.alpha.block)
		chipBack.Size = UDim2.fromScale(1, 1)
	end
	local chipRow = Make.frame(chip, "Row")
	chipRow.AutomaticSize = Enum.AutomaticSize.X
	chipRow.Size = UDim2.fromOffset(0, chipH)
	Make.pad(chipRow, 0, chipLean + 8, 0, if stage then 2 elseif push then 8 else chipLean + 6)
	local clockText = Make.text(chipRow, "Text", "", Theme.type.label)
	clockText.TextSize = math.max(12, math.floor(chipH * (if stage then 0.75 else 0.5)))
	clockText.RichText = true
	clockText.AutomaticSize = Enum.AutomaticSize.X
	clockText.Size = UDim2.fromOffset(0, chipH)
	clockText.TextTruncate = Enum.TextTruncate.None

	local secondH = math.max(lineH - 2, 26)
	local secondY = lineY + math.floor((lineH - secondH) / 2)
	local second = Button.new(root, {
		text = "",
		kind = "light",
		width = m.secondW,
		height = secondH,
		style = Theme.type.label,
		onActivated = function()
			if not model.busy() then
				model.secondAct()
			end
		end,
	})
	second.root.Name = "Second"
	second.root.Position = UDim2.fromOffset(X(leftX + leftW - m.secondW, m.secondW), secondY)
	second.root.Visible = false
	-- While the owner chooses what the packs' banner says: the next look.
	if packs then
		local w = math.floor(secondH * 3.4)
		local next = Button.new(root, {
			text = packs.lookWord,
			kind = "block",
			width = w,
			height = secondH,
			style = { font = Theme.type.button.font, size = math.floor(secondH * 0.6) },
			sound = "",
			onActivated = function()
				if not model.busy() then
					packs.nextLook()
				end
			end,
		})
		next.root.Name = "Look"
		next.root.Visible = not heroOpen
		lookChip = next.root
		next.root.Position = UDim2.fromOffset(X(leftX + leftW - w, w), secondY)
		model.tap(next.root, nil, function() end)
	end
	-- While the owner chooses how the case stands: the next look.
	local caseLook = model.caseLook
	if caseLook and stage then
		local w = math.floor(secondH * 3.6)
		local chip = Button.new(root, {
			text = caseLook.word,
			kind = "block",
			width = w,
			height = secondH,
			style = { font = Theme.type.button.font, size = math.floor(secondH * 0.6) },
			sound = "",
			onActivated = function()
				if not model.busy() then
					caseLook.next()
				end
			end,
		})
		chip.root.Name = "CaseLook"
		local x = leftX + leftW - w - (if packs then math.floor(secondH * 3.4) + 6 else 0)
		chip.root.Position = UDim2.fromOffset(X(x, w), secondY)
		model.tap(chip.root, nil, function() end)
	end
	local star = Instance.new("TextButton")
	star.Name = "Star"
	star.AutoButtonColor = false
	star.BackgroundColor3 = Theme.color.block
	star.BackgroundTransparency = Theme.alpha.block
	star.BorderSizePixel = 0
	star.Text = "☆"
	star.FontFace = Theme.type.title.font
	star.TextSize = math.floor(secondH * 0.62)
	star.Size = UDim2.fromOffset(secondH + 6, secondH)
	star.Position = UDim2.fromOffset(X(leftX + leftW - m.secondW - 6 - (secondH + 6), secondH + 6), secondY)
	star.Visible = false
	Make.corner(star, Theme.radius.sm)
	Make.solid(star)
	star.Parent = root
	star.Activated:Connect(function()
		if not model.busy() then
			model.star()
		end
	end)
	Hover.watch(star, function(over: boolean)
		star.TextTransparency = if over then 0 else 0.1
	end)

	-- The drops: one row, sharing its width; more than fit scroll sideways.
	local n = math.max(#model.drops, 1)
	-- (Six drops still share the row: a day's own five and one back from a
	-- wishlist. A seventh scrolls.)
	local least = math.floor(cardH * (if push then 0.5 else 0.7))
	local cardW = math.max(least, math.floor((leftW - gap * (n - 1)) / n))
	-- From one card's left edge to the next's. (The drops share the row's
	-- width whatever their count: four are bigger than six, in the same row.)
	local step = cardW + gap
	local total = math.floor((#model.drops - 1) * step) + cardW
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Drops"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(X(leftX - INSET, leftW + 2 * INSET), rowY - INSET)
	scroll.Size = UDim2.fromOffset(leftW + 2 * INSET, cardH + 2 * INSET)
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.CanvasSize = UDim2.fromOffset(total + 2 * INSET, 0)
	-- No bar (at 0 thick a hairline still draws).
	scroll.ScrollBarThickness = 0
	scroll.ScrollBarImageTransparency = 1
	scroll.Parent = root
	local span = math.max(total, leftW)
	for i, c in model.drops do
		local x = math.floor((i - 1) * step)
		local card = if stage
			then DropCard.new(scroll, {
				width = cardW,
				height = cardH,
				name = string.upper(c.name),
				tier = RevealPlayer.tierOf(c.key),
				color = c.color,
				swatch = c.swatch,
				gloss = c.gloss,
				object = c.object,
				tint = c.tint,
				box = c.box,
				over = c.over,
				draw = c.draw,
				wide = c.shape == "wide",
			})
			else ItemCard.new(scroll, {
			width = cardW,
			height = cardH,
			name = string.upper(c.name),
			tier = RevealPlayer.tierOf(c.key),
			draw = c.draw,
			round = c.shape == "round",
			wide = c.shape == "wide",
			-- A colour is a brush stroke of it.
			stroke = if c.shape == "round" then c.color else nil,
			rim = push,
		})
		card.root.Name = "Card_" .. c.key
		-- About its middle, so a picked card grows evenly into the room
		-- kept round the row (from its corner a tall card's foot was cut).
		card.root.AnchorPoint = Vector2.new(0.5, 0.5)
		card.root.Position = UDim2.fromOffset(INSET + (if rtl then span - x - cardW else x) + math.floor(cardW / 2), INSET + math.floor(cardH / 2))
		table.insert(shown, { key = c.key, item = card, root = card.root })
		model.tap(card.root, scroll, function()
			local open = model.open
			if stage and open then
				open(c.key)
			else
				model.pick(c.key)
			end
		end, card.press)
	end
	if rtl then
		scroll.CanvasPosition = Vector2.new(math.max(total - leftW, 0), 0)
	end

	-- The set's banner opened pushes NEW DROPS and the drops down off the
	-- page by as much as it grew; a small tab under it, at the page's foot,
	-- says where they went and brings them back.
	if heroSet and heroSet.open then
		local tabH = OPEN.tab
		local tab = Make.frame(root, "DropsTab")
		tab.AutomaticSize = Enum.AutomaticSize.X
		tab.AnchorPoint = Vector2.new(0.5, 0)
		tab.Position = UDim2.fromOffset(setBox.x + math.floor(setBox.w / 2), blockFoot + OPEN.tabGap)
		tab.Size = UDim2.fromOffset(0, tabH)
		tab.Visible = false
		Make.solid(tab)
		local tabBack = Make.slant(tab, "Back", tabH, Theme.color.block, Theme.alpha.block)
		tabBack.Size = UDim2.fromScale(1, 1)
		local tabLean = Make.lean(tabH)
		local tabRow = Make.frame(tab, "Row")
		tabRow.AutomaticSize = Enum.AutomaticSize.X
		tabRow.Size = UDim2.fromOffset(0, tabH)
		Make.pad(tabRow, 0, tabLean + 8, 0, tabLean + 10)
		Make.list(tabRow, false, 4, false)
		local tabWord = Make.text(tabRow, "Text", "NEW DROPS", Theme.type.label)
		tabWord.LayoutOrder = 1
		tabWord.TextSize = math.max(11, math.floor(tabH * 0.5))
		tabWord.AutomaticSize = Enum.AutomaticSize.X
		tabWord.Size = UDim2.fromOffset(0, tabH)
		tabWord.TextTruncate = Enum.TextTruncate.None
		-- (A glyph, not the top row's "back" mark turned: a label in a list
		-- kept its Rotation at 0 on screen, seen 2026-11-19.)
		local arrow = Make.text(tabRow, "Arrow", "▼", Theme.type.label)
		arrow.LayoutOrder = 2
		arrow.TextSize = math.max(8, math.floor(tabH * 0.36))
		arrow.Size = UDim2.fromOffset(math.floor(tabH * 0.6), tabH)
		arrow.TextXAlignment = Enum.TextXAlignment.Center
		model.tap(tab, nil, function()
			tapHero(false)
		end)

		local grew = openH - setBox.h
		local chipHome, scrollHome = chip.Position, scroll.Position
		pushRest = function(on: boolean, seconds: number)
			local by = UDim2.fromOffset(0, if on then grew else 0)
			if not on then
				chip.Visible = true
				scroll.Visible = true
			end
			glide(chip, seconds, { Position = chipHome + by })
			glide(scroll, seconds, { Position = scrollHome + by })
			if not on then
				tab.Visible = false
			end
			-- (Gone once they are down: a drop under the page's foot is not
			-- to be tapped. The tab comes as they go.)
			local function gone()
				if heroOpen then
					chip.Visible = false
					scroll.Visible = false
					tab.Visible = true
					tabBack.ImageTransparency, tabWord.TextTransparency, arrow.TextTransparency = 1, 1, 1
					local t = if seconds > 0 then 0.18 else 0
					glide(tabBack, t, { ImageTransparency = Theme.alpha.block })
					glide(tabWord, t, { TextTransparency = 0 })
					glide(arrow, t, { TextTransparency = 0 })
				end
			end
			if not on then
				return
			elseif seconds <= 0 then
				gone()
			else
				-- (The move is all but over well before its last frame.)
				task.delay(seconds * 0.6, gone)
			end
		end
		if model.heroOpen then
			openHero(true, true)
		end
	end

	-- The chip that swaps the two looks, while the owner chooses.
	local swap = Instance.new("TextButton")
	swap.Name = "Layout"
	swap.AutoButtonColor = false
	swap.BackgroundColor3 = Theme.color.block
	swap.BackgroundTransparency = Theme.alpha.block
	swap.BorderSizePixel = 0
	swap.Text = ""
	swap.Position = UDim2.fromOffset(switchBox.x, switchBox.y)
	swap.Size = UDim2.fromOffset(switchBox.w, switchBox.h)
	Make.corner(swap, Theme.radius.sm)
	Make.stroke(swap, Theme.color.line, Theme.stroke.hair, 0.2)
	Make.solid(swap)
	swap.Parent = root
	swap.Visible = not stage
	local swapLabel = Make.text(swap, "Label", "LAYOUT", Theme.type.label, Theme.color.textDim)
	swapLabel.TextSize = 10
	swapLabel.Size = UDim2.new(1, 0, 0.42, 0)
	swapLabel.Position = UDim2.fromScale(0, 0.1)
	swapLabel.TextXAlignment = Enum.TextXAlignment.Center
	local swapWord = Make.text(swap, "Word", model.switchWord, Theme.type.title)
	swapWord.TextSize = 16
	swapWord.Size = UDim2.new(1, 0, 0.5, 0)
	swapWord.Position = UDim2.fromScale(0, 0.44)
	swapWord.TextXAlignment = Enum.TextXAlignment.Center
	swap.Activated:Connect(function()
		if not model.busy() then
			model.switch()
		end
	end)

	-- Coming up: the pieces rise one after another.
	if model.intro then
		for i, sh in shown do
			Motion.arrive(sh.root, Vector2.new(0, Theme.slide * 0.6), (i - 1) * 0.06)
		end
	end

	local dim, gold = "#" .. Theme.color.textDim:ToHex(), "#" .. Theme.color.gold:ToHex()
	local function paint()
		-- ("stage": nothing on the shelf is picked.)
		local chosen = if stage then "" else model.chosen()
		local clock = model.clock()
		for _, sh in shown do
			local w2 = model.word(sh.key)
			local item = sh.item
			if item then
				item.set({ picked = sh.key == chosen, disabled = false, word = wordOf(w2), wordKind = kindOf(w2), starred = model.starred(sh.key) })
			end
			local piece = sh.piece
			if piece then
				piece.set({
					picked = sh.key == chosen,
					word = wordOf(w2),
					kind = kindOf(w2),
					clock = if sh.key == heroKey then clock.hero else nil,
				})
			end
		end
		clockText.Text = if stage
			then `NEW DROPS  <font color="{gold}">{clock.drops}</font>`
			else `NEW DROPS  <font color="{dim}">(refreshes in {clock.drops})</font>`
		local f = model.foot()
		action.setKind(if f.enabled then "primary" else "secondary")
		action.setEnabled(f.enabled)
		action.setText(f.text)
		local sw = if stage then nil else model.second()
		second.root.Visible = sw ~= nil
		if sw then
			second.setText(sw)
		end
		local wish = if stage then nil else model.wish()
		star.Visible = wish ~= nil
		star.Text = if wish then "★" else "☆"
		star.TextColor3 = if wish then Theme.color.gold else Theme.color.text
	end
	paint()

	return {
		root = root,
		paint = paint,
		celebrate = function(key: string)
			for _, sh in shown do
				if sh.key == key then
					local item, piece = sh.item, sh.piece
					if item then
						item.pop()
					elseif piece then
						piece.pop()
					end
				end
			end
		end,
	}
end

-- The dim behind each look (Page.dim: the dim's transparency): the scene
-- covers the world in "polish"; "push" shows the road, lit as its concept's;
-- "open" shows the game, a little dusk over it and a light blur, as the car
-- menu's looks over the game do (UI/Screens/Cars' LOOKS).
StoreShelf.kindOf = kindOf
StoreShelf.wordOf = wordOf
StoreShelf.DIM = { polish = 0.5, push = 0.7, open = 0.75, stage = 0.7 }
StoreShelf.BLUR = { polish = 16, push = 16, open = 6, stage = 16 }

return StoreShelf
