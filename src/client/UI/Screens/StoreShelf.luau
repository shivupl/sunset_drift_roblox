--!strict
-- The store's TODAY in the "Sunset hajwala" theme, built to the owner's
-- picks of 2026-11-12: concept store_today_B ("looks awsome") with pieces of
-- store_today_D ("could be incorperated somehow"), inside the store's own
-- frame ("uniform for all store tabs"). What Menu/Today puts on the shelf,
-- drawn from UI/Components only, over one picture that fills the frame's
-- panel:
--   * The scene: a dusk highway with the game's own Kamri sliding across it
--     (Make.art.todayScene; the concept's car is a real make).
--   * The week's set: a wide poster in the top corner, its parts' colours
--     overlapping, the time it has left, its price and saving along its foot.
--   * The free daily case: a tall poster down the far side, a red toolbox in
--     its middle (D's), FREE along its foot.
--   * The one action, under the case: OPEN TODAY'S CASE, or what the picked
--     drop or set takes (BUY 9,000, PUT IT ON MY CAR). The concepts show it
--     for the case alone and no way to buy a drop; here it follows the pick.
--   * NEW DROPS and when they change, on a dark chip; at that line's far
--     end, for a drop you do not own, its wishlist star and TRY ON.
--   * The day's drops: one row of cards along the foot (ItemCard), a colour
--     as a brush stroke of it (D's swatches).
-- The same Model as Menu/Shelf, the look it replaced on TODAY (the welcome
-- still draws through Menu/Shelf until it is rebuilt).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local PosterCard = require(Components:WaitForChild("PosterCard"))
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))
local Hover = require(UI.Parent:WaitForChild("Hover"))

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
	-- How long until the drops change ("6h 32m"), and the set's line.
	drops: string,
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

-- Measured off the concept (store_today_B: its panels span a box 1523 x
-- 532), as shares of the room. The side column is wider than the concept's
-- (0.19): the room here is narrower for its height, and OPEN TODAY'S CASE
-- must fit its button at a size that reads.
local K = {
	side = 0.26, -- the case's column, of the width
	set = 0.5, -- the set's poster, of the width (755 of 1523)
	setH = 0.27, -- and of the height (135 of 532, a little up for its foot)
	cardH = 0.31, -- a drop's card (138 of 532, up for a name that reads)
	action = 0.135, -- the action (70 of 532)
	-- The scene: which of the picture's spare width is cut when the room is
	-- narrower than it (1: all from its leading side, which brings the car
	-- toward the middle of what the posters leave clear).
	sceneCut = 1,
}
-- Reference pixels: the margin round the room, the gap between pieces, the
-- least the side column, the action, the set and a drop's card may be (and
-- the most), the NEW DROPS line and what stands at its end.
local SIZES = {
	touch = { pad = 10, gap = 8, sideMin = 172, actionMin = 44, setH = { 88, 112 }, cardH = { 96, 124 }, cardW = { 84, 124 }, lineH = 34, chipH = 24, secondW = 92 },
	pc = { pad = 16, gap = 12, sideMin = 240, actionMin = 54, setH = { 110, 170 }, cardH = { 130, 200 }, cardW = { 112, 176 }, lineH = 40, chipH = 28, secondW = 120 },
}
-- A card picked grows; this much room is kept round the drops for it.
local INSET = 6
-- The longest words the action carries (OPEN TODAY'S CASE), and a capital's
-- width as a share of its size (PassCard's EM), for a size that fits.
local ACTION_LETTERS = 17
local EM = 0.5

local function kindOf(w: Word): ItemCard.WordKind
	return if w.kind == "cash" then "price" elseif w.kind == "robux" then "other" elseif w.kind == "owned" then "yours" else "note"
end

local function wordOf(w: Word): string
	return if w.kind == "owned" then (string.gsub(w.text, "^✓%s*", "")) else w.text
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
	local W, H = width, height or 400
	local function X(x: number, w: number): number
		return if rtl then W - x - w else x
	end

	local root = Make.frame(parent, "Shelf")
	root.Size = UDim2.fromOffset(W, H)

	-- The scene, cut to the room's shape.
	local scene = Make.image(root, "Scene", Make.art.todayScene)
	scene.BackgroundColor3 = Theme.color.block
	scene.BackgroundTransparency = 0
	scene.Size = UDim2.fromScale(1, 1)
	Make.corner(scene, Theme.radius.md)
	local art = Make.art.todaySceneSize
	local aspect = W / H
	local bandW, bandH = art.X, art.X / aspect
	if bandH > art.Y then
		bandW, bandH = art.Y * aspect, art.Y
	end
	scene.ScaleType = Enum.ScaleType.Stretch
	scene.ImageRectOffset = Vector2.new((art.X - bandW) * K.sceneCut, (art.Y - bandH) / 2)
	scene.ImageRectSize = Vector2.new(bandW, bandH)

	local sideW = math.max(m.sideMin, math.floor(W * K.side))
	local sideX = W - m.pad - sideW
	local actionH = math.clamp(math.floor(H * K.action), m.actionMin, 68)
	-- A picked poster steps out a little: the gap to the action allows it.
	local caseH = H - 2 * m.pad - actionH - m.gap - 4
	local leftW = sideX - m.gap - m.pad
	local setW = math.min(leftW, math.floor(W * K.set))
	local setH = math.clamp(math.floor(H * K.setH), m.setH[1], m.setH[2])
	local cardH = math.clamp(math.floor(H * K.cardH), m.cardH[1], m.cardH[2])
	local rowY = H - m.pad - cardH
	local lineY = rowY - INSET - m.lineH

	type Shown = { key: string, item: ItemCard.Card?, poster: PosterCard.Poster?, root: Frame }
	local shown: { Shown } = {}
	local hero: PosterCard.Poster? = nil

	-- The week's set.
	local h = model.hero
	if h then
		local p = PosterCard.new(root, {
			width = setW,
			height = setH,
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
		p.root.Position = UDim2.fromOffset(X(m.pad, setW), m.pad)
		hero = p
		table.insert(shown, { key = h.key, poster = p, root = p.root })
		model.tap(p.root, nil, function()
			model.pick(h.key)
		end, p.press)
	end

	-- The daily case, and the action under it.
	local case = PosterCard.new(root, {
		width = sideW,
		height = caseH,
		label = "",
		title = string.upper(model.case.name),
		-- A dark card, as the concept's: the toolbox is its colour (a gold
		-- wash turned the whole card brown, seen 2026-11-12).
		color = Theme.color.line,
		rtl = rtl,
		art = function(holder: Frame)
			local box = Make.image(holder, "Toolbox", Make.art.toolbox)
			box.ScaleType = Enum.ScaleType.Fit
			box.Size = UDim2.fromScale(1, 1)
		end,
	})
	case.root.Name = "Card_" .. model.case.key
	case.root.Position = UDim2.fromOffset(X(sideX, sideW), m.pad)
	table.insert(shown, { key = model.case.key, poster = case, root = case.root })
	model.tap(case.root, nil, function()
		model.pick(model.case.key)
	end, case.press)

	local lean = Make.lean(actionH)
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = sideW,
		height = actionH,
		style = {
			font = Theme.type.button.font,
			size = math.min(math.floor(actionH * 0.42), math.floor((sideW - 2 * lean - 12) / (ACTION_LETTERS * EM))),
		},
		sound = "",
		onActivated = function()
			if not model.busy() then
				model.act()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(X(sideX, sideW), H - m.pad - actionH)

	-- The line over the drops: when they change, on a dark chip; at its far
	-- end the picked drop's star and TRY ON.
	local chip = Make.frame(root, "Clock")
	chip.AutomaticSize = Enum.AutomaticSize.X
	chip.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0.5)
	chip.Position = UDim2.fromOffset(if rtl then W - m.pad else m.pad, lineY + math.floor(m.lineH / 2))
	chip.Size = UDim2.fromOffset(0, m.chipH)
	Make.solid(chip)
	local chipBack = Make.slant(chip, "Back", m.chipH, Theme.color.block, Theme.alpha.block)
	chipBack.Size = UDim2.fromScale(1, 1)
	local chipLean = Make.lean(m.chipH)
	local chipRow = Make.frame(chip, "Row")
	chipRow.AutomaticSize = Enum.AutomaticSize.X
	chipRow.Size = UDim2.fromOffset(0, m.chipH)
	Make.pad(chipRow, 0, chipLean + 8, 0, chipLean + 6)
	local clockText = Make.text(chipRow, "Text", "", Theme.type.label)
	clockText.RichText = true
	clockText.AutomaticSize = Enum.AutomaticSize.X
	clockText.Size = UDim2.fromOffset(0, m.chipH)
	clockText.TextTruncate = Enum.TextTruncate.None

	local secondH = m.lineH - 2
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
	second.root.Position = UDim2.fromOffset(X(m.pad + leftW - m.secondW, m.secondW), lineY + 1)
	second.root.Visible = false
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
	star.Position = UDim2.fromOffset(X(m.pad + leftW - m.secondW - 6 - (secondH + 6), secondH + 6), lineY + 1)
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

	-- The drops: one row; more than fit scroll sideways.
	local n = math.max(#model.drops, 1)
	local cardW = math.clamp(math.floor((leftW - m.gap * (n - 1)) / n), m.cardW[1], m.cardW[2])
	local total = #model.drops * cardW + math.max(#model.drops - 1, 0) * m.gap
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Drops"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Position = UDim2.fromOffset(X(m.pad - INSET, leftW + 2 * INSET), rowY - INSET)
	scroll.Size = UDim2.fromOffset(leftW + 2 * INSET, cardH + 2 * INSET)
	scroll.ScrollingDirection = Enum.ScrollingDirection.X
	scroll.CanvasSize = UDim2.fromOffset(total + 2 * INSET, 0)
	-- No bar (at 0 thick a hairline still draws).
	scroll.ScrollBarThickness = 0
	scroll.ScrollBarImageTransparency = 1
	scroll.Parent = root
	local span = math.max(total, leftW)
	for i, c in model.drops do
		local x = (i - 1) * (cardW + m.gap)
		local card = ItemCard.new(scroll, {
			width = cardW,
			height = cardH,
			name = c.name,
			tier = RevealPlayer.tierOf(c.key),
			draw = c.draw,
			round = c.shape == "round",
			wide = c.shape == "wide",
			-- A colour is a brush stroke of it.
			stroke = if c.shape == "round" then c.color else nil,
		})
		card.root.Name = "Card_" .. c.key
		card.root.Position = UDim2.fromOffset(INSET + (if rtl then span - x - cardW else x), INSET)
		table.insert(shown, { key = c.key, item = card, root = card.root })
		model.tap(card.root, scroll, function()
			model.pick(c.key)
		end, card.press)
	end
	if rtl then
		scroll.CanvasPosition = Vector2.new(math.max(total - leftW, 0), 0)
	end

	-- Coming up: the pieces rise one after another.
	if model.intro then
		for i, sh in shown do
			Motion.arrive(sh.root, Vector2.new(0, Theme.slide * 0.6), (i - 1) * 0.03)
		end
	end

	local dim = "#" .. Theme.color.textDim:ToHex()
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
		clockText.Text = `NEW DROPS  <font color="{dim}">(refreshes in {clock.drops})</font>`
		local f = model.foot()
		action.setKind(if f.enabled then "primary" else "secondary")
		action.setEnabled(f.enabled)
		action.setText(f.text)
		local sw = model.second()
		second.root.Visible = sw ~= nil
		if sw then
			second.setText(sw)
		end
		local wish = model.wish()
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
