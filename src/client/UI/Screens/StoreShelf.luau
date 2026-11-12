--!strict
-- The store's TODAY in the "Sunset hajwala" theme (docs/ui-direction.md):
-- what Menu/Today puts on the shelf, drawn from UI/Components only, laid out
-- as the store references are (posters across the top, a row of tall cards
-- under them; the owner, 2026-11-11: "use the refference images for
-- store").
--   * The week's set: a wide poster, its parts' colours overlapping in its
--     middle, the time it has left under its title, its price and saving
--     along its foot.
--   * The free daily case: a poster beside it, a toolbox in its middle.
--   * The drops' clock: when the shelf changes, and the day running out.
--   * The day's drops: a row of tall cards (ItemCard), each on a glow of
--     its rarity; a wished one carries a star.
-- The same Model as Menu/Shelf, the look it replaces on TODAY (the welcome
-- still draws through Menu/Shelf until it is rebuilt).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Components = UI:WaitForChild("Components")
local ItemCard = require(Components:WaitForChild("ItemCard"))
local PosterCard = require(Components:WaitForChild("PosterCard"))
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))

local StoreShelf = {}

export type Shape = "round" | "wide" | "square"
export type Word = { text: string, kind: "cash" | "robux" | "owned" | "plain" }
export type Card = {
	key: string,
	name: string,
	rare: boolean,
	color: Color3,
	shape: Shape,
	draw: (tile: Frame) -> (),
}
export type Hero = {
	key: string,
	name: string,
	color: Color3,
	parts: { (tile: Frame) -> () },
	off: string,
}
export type Clock = {
	drops: string,
	fraction: number,
	hero: string,
}
export type Model = {
	touch: boolean,
	intro: boolean,
	hero: Hero?,
	case: Card,
	drops: { Card },
	chosen: () -> string,
	word: (key: string) -> Word,
	starred: (key: string) -> boolean,
	clock: () -> Clock,
	pick: (key: string) -> (),
	tap: (target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?) -> (),
	busy: () -> boolean,
}
export type Built = { root: Frame, paint: () -> (), celebrate: (key: string) -> () }

-- Measures, reference pixels: the top row's height, the clock line's, the
-- gap, the drops in a row at most, a drop card's least and most height.
local SIZES = {
	touch = { heroH = 96, clockH = 20, gap = 8, across = 6, cardH = { 104, 180 } },
	pc = { heroH = 200, clockH = 26, gap = 12, across = 6, cardH = { 170, 280 } },
}
-- The set's share of the top row; the case has the rest.
local HERO_SHARE = 0.64
-- A card picked grows; this much room is kept round the pieces for it.
local INSET = 6

local function kindOf(w: Word): ItemCard.WordKind
	return if w.kind == "cash" then "price" elseif w.kind == "robux" then "other" elseif w.kind == "owned" then "yours" else "note"
end

local function wordOf(w: Word): string
	return if w.kind == "owned" then (string.gsub(w.text, "^✓%s*", "")) else w.text
end

-- A small toolbox drawn from frames: the case's poster art.
local function toolbox(holder: Frame, color: Color3)
	local box = Make.frame(holder, "Toolbox")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.52)
	box.Size = UDim2.fromScale(0.7, 0.8)
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.6
	ratio.Parent = box
	local body = Make.frame(box, "Body", color:Lerp(Theme.color.ground, 0.55), 0)
	body.AnchorPoint = Vector2.new(0.5, 1)
	body.Position = UDim2.fromScale(0.5, 1)
	body.Size = UDim2.fromScale(1, 0.66)
	Make.corner(body, Theme.radius.sm)
	Make.stroke(body, color, Theme.stroke.hair, 0.3)
	local band = Make.frame(body, "Band", Theme.color.ground, 0.4)
	band.Position = UDim2.fromScale(0, 0.4)
	band.Size = UDim2.fromScale(1, 0.08)
	local lid = Make.frame(box, "Lid", color:Lerp(Theme.color.ground, 0.35), 0)
	lid.AnchorPoint = Vector2.new(0.5, 1)
	lid.Position = UDim2.fromScale(0.5, 0.36)
	lid.Size = UDim2.fromScale(1.06, 0.2)
	Make.corner(lid, Theme.radius.sm)
	Make.stroke(lid, color, Theme.stroke.hair, 0.2)
	local latch = Make.frame(box, "Latch", color, 0)
	latch.AnchorPoint = Vector2.new(0.5, 0)
	latch.Position = UDim2.fromScale(0.5, 0.3)
	latch.Size = UDim2.fromScale(0.14, 0.2)
	Make.corner(latch, 3)
	local handle = Make.frame(box, "Handle")
	handle.AnchorPoint = Vector2.new(0.5, 1)
	handle.Position = UDim2.fromScale(0.5, 0.17)
	handle.Size = UDim2.fromScale(0.32, 0.17)
	Make.corner(handle, Theme.radius.sm)
	Make.stroke(handle, color:Lerp(Theme.color.ground, 0.35), 3, 0)
end

-- The set's parts as balls that overlap, in the poster's middle.
local function parts(holder: Frame, draws: { (tile: Frame) -> () })
	local n = #draws
	if n == 0 then
		return
	end
	local row = Make.frame(holder, "Parts")
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.Size = UDim2.fromScale(1, 1)
	-- The holder's size in the screen's own pixels (its Size: the poster
	-- lays a wide card's art out in offsets; AbsoluteSize would carry the
	-- screen's UIScale).
	local size = Vector2.new(holder.Size.X.Offset, holder.Size.Y.Offset)
	-- A ball as tall as the room, no wider than the row lets them overlap.
	local h = math.max(size.Y, 30)
	local d = math.min(h * 0.92, size.X / (1 + 0.7 * math.max(n - 1, 0)))
	local step = d * 0.7
	local span = d + step * (n - 1)
	for i, draw in draws do
		local ball = Make.frame(row, `Part{i}`, Color3.new(1, 1, 1), 0)
		ball.AnchorPoint = Vector2.new(0, 0.5)
		ball.Position = UDim2.new(0.5, math.floor(-span / 2 + step * (i - 1)), 0.5, 0)
		ball.Size = UDim2.fromOffset(d, d)
		ball.ZIndex = 1 + i
		ball.ClipsDescendants = true
		Make.corner(ball, Theme.radius.pill)
		Make.stroke(ball, Theme.color.panel, 3, 0)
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
	end
end

function StoreShelf.build(parent: Frame, width: number, height: number?, model: Model): Built
	local touch = model.touch
	local m = if touch then SIZES.touch else SIZES.pc
	local rtl = Loc.rtl()
	local room = height or 400
	local w = width - 2 * INSET

	local root = Make.frame(parent, "Shelf")
	root.Size = UDim2.fromOffset(width, room)
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Scroll"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.fromScale(1, 1)
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarThickness = if touch then 0 else 3
	scroll.ScrollBarImageColor3 = Theme.color.gold
	scroll.Parent = root

	-- The drops' height: what the top row and the clock leave, between its
	-- ends; on a phone it may need a scroll, never a cut card.
	local over = 2 * INSET + m.heroH + m.gap + m.clockH + m.gap
	local cardH = math.clamp(math.floor(room - over), m.cardH[1], m.cardH[2])
	local across = m.across
	local cardW = math.floor((w - m.gap * (across - 1)) / across)

	local function X(x: number, cw: number): number
		return INSET + (if rtl then w - x - cw else x)
	end

	type Shown = { key: string, item: ItemCard.Card? , poster: PosterCard.Poster?, root: Frame }
	local shown: { Shown } = {}
	local hero: PosterCard.Poster? = nil
	local case: PosterCard.Poster

	-- The top row.
	local heroW = if model.hero then math.floor((w - m.gap) * HERO_SHARE) else 0
	local h = model.hero
	if h then
		local p = PosterCard.new(scroll, {
			width = heroW,
			height = m.heroH,
			label = "SET",
			title = h.name,
			color = h.color,
			tier = "rare",
			chip = h.off,
			rtl = rtl,
			art = function(holder: Frame)
				parts(holder, h.parts)
			end,
		})
		p.root.Name = "Card_" .. h.key
		p.root.Position = UDim2.fromOffset(X(0, heroW), INSET)
		hero = p
		table.insert(shown, { key = h.key, poster = p, root = p.root })
		model.tap(p.root, scroll, function()
			model.pick(h.key)
		end, p.press)
	end
	local caseX = if model.hero then heroW + m.gap else 0
	local caseW = w - caseX
	case = PosterCard.new(scroll, {
		width = caseW,
		height = m.heroH,
		label = "FREE",
		title = model.case.name,
		color = Theme.color.gold,
		rtl = rtl,
		art = function(holder: Frame)
			toolbox(holder, Theme.color.gold)
		end,
	})
	case.root.Name = "Card_" .. model.case.key
	case.root.Position = UDim2.fromOffset(X(caseX, caseW), INSET)
	table.insert(shown, { key = model.case.key, poster = case, root = case.root })
	model.tap(case.root, scroll, function()
		model.pick(model.case.key)
	end, case.press)

	-- The clock: when the drops change, and the day running out.
	local clockY = INSET + m.heroH + m.gap
	local clockText = Make.text(scroll, "Clock", "", Theme.type.label, Theme.color.text)
	clockText.Position = UDim2.fromOffset(X(0, math.floor(w * 0.4)), clockY)
	clockText.Size = UDim2.fromOffset(math.floor(w * 0.4), m.clockH)
	clockText.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local barW = math.floor(w * 0.58)
	local bar = Make.frame(scroll, "Day", Theme.color.line, 0.2)
	bar.AnchorPoint = Vector2.new(0, 0.5)
	bar.Position = UDim2.fromOffset(X(w - barW, barW), clockY + m.clockH / 2)
	bar.Size = UDim2.fromOffset(barW, 4)
	Make.corner(bar, Theme.radius.pill)
	local fill = Make.frame(bar, "Fill", Theme.color.gold, 0)
	fill.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0)
	fill.Position = UDim2.fromScale(if rtl then 1 else 0, 0)
	fill.Size = UDim2.fromScale(0, 1)
	Make.corner(fill, Theme.radius.pill)

	-- The drops.
	local dropY = clockY + m.clockH + m.gap
	for i, c in model.drops do
		local col = (i - 1) % across
		local line = math.floor((i - 1) / across)
		local card = ItemCard.new(scroll, {
			width = cardW,
			height = cardH,
			name = c.name,
			tier = RevealPlayer.tierOf(c.key),
			draw = c.draw,
			round = c.shape == "round",
			wide = c.shape == "wide",
		})
		card.root.Name = "Card_" .. c.key
		card.root.Position = UDim2.fromOffset(X(col * (cardW + m.gap), cardW), dropY + line * (cardH + m.gap))
		table.insert(shown, { key = c.key, item = card, root = card.root })
		model.tap(card.root, scroll, function()
			model.pick(c.key)
		end, card.press)
	end
	local lines = math.max(math.ceil(#model.drops / across), 1)
	scroll.CanvasSize = UDim2.fromOffset(0, dropY + lines * (cardH + m.gap) - m.gap + INSET)

	-- Coming up: the pieces rise one after another.
	if model.intro then
		for i, sh in shown do
			Motion.arrive(sh.root, Vector2.new(0, Theme.slide * 0.6), (i - 1) * 0.03)
		end
	end

	local function paint()
		local chosen = model.chosen()
		local clock = model.clock()
		for _, sh in shown do
			local w2 = model.word(sh.key)
			local item = sh.item
			if item then
				item.set({ picked = sh.key == chosen, disabled = false, word = wordOf(w2), wordKind = kindOf(w2), starred = model.starred(sh.key) })
			end
			local poster = sh.poster
			if poster then
				poster.set({
					picked = sh.key == chosen,
					word = wordOf(w2),
					wordKind = kindOf(w2),
					clock = if poster == hero then clock.hero else nil,
				})
			end
		end
		clockText.Text = clock.drops
		fill.Size = UDim2.fromScale(math.clamp(clock.fraction, 0, 1), 1)
	end
	paint()

	return {
		root = root,
		paint = paint,
		celebrate = function(key: string)
			for _, sh in shown do
				if sh.key == key then
					local item, poster = sh.item, sh.poster
					if item then
						item.pop()
					elseif poster then
						poster.pop()
					end
				end
			end
		end,
	}
end

return StoreShelf
