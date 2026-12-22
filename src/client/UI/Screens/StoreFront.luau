--!strict
-- The store's first page, NEW (the owner, 2026-12-22: "it has to look way
-- more appealing so that the user gets the chance to click it", and "if you
-- want to redo the layout of the store as whole ... put a button for me to
-- toggle old/new"; concepts packs/concept2/new_vip and new_starter). The
-- whole screen is a pack's painting, edge to edge, shifting between the
-- packs; at the left its name, very large, and everything in it by name,
-- what only it has in gold foil; its price at the right; along the foot one row: the daily case, its toolbox standing out of
-- its tile, and the day's drops. A tap on the painting opens the pack's
-- showroom, on a drop its sheet, on the case the case. The old page is
-- UI/Screens/StoreShelf; both are given the same Model, and Menu/Today
-- carries the button between them.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local Slides = require(UI:WaitForChild("Slides"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local DropCard = require(Components:WaitForChild("DropCard"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local Prize = require(Components:WaitForChild("Prize"))
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))
local Shelf = require(script.Parent:WaitForChild("StoreShelf"))

local StoreFront = {}

-- Shares of the page's room (its height; its width where said).
local K = {
	-- The words at the left.
	nameY = 0, nameSize = 0.235, nameW = 0.44, -- (nameW: of the width)
	-- The gold plate stands beside the name, on its foot.
	plateFoot = 0.205, plate = 0.06, plateGap = 0.02, -- (plateGap: of the width)
	thingsY = 0.255, thing = 0.085, thingsH = 0.34, thingsW = 0.45, -- (thingsW: of the width)
	-- The price, at the right over the drops.
	buyH = 0.15, buyW = 0.27, -- (buyW: of the width)
	-- The row along the foot.
	rowY = 0.71,
	caseW = 0.24, -- of the width
	gap = 0.012, -- of the width
	-- The toolbox: how tall, of the row, and how much of it stands over it.
	box = 0.86, out = 0.4,
	open = 0.42, -- OPEN FREE, of the row
	-- The line over the drops.
	lineH = 0.075,
	marks = 0.016,
}
-- Least sizes a finger needs, reference pixels.
local LEAST = { buy = 44, open = 36 }
local THING_GAP = 4
-- The painting: this much wider than the screen, from its left edge (`spare`: past a
-- phone's screen each side, for a notch on one side alone), which
-- moves the car off the list; and the dark under the words and the row: how see-through
-- at the leading side and at the foot.
local SCENE = { wide = 1.05, spare = 44, aspect = 16 / 9, side = 0.35, foot = 0.12, top = 0.45 }
-- While the store's track slides the painting goes with its page, and is
-- clear by the time the page is this far off, of its width.
local GONE = 0.6
local EM = 0.5

function StoreFront.build(parent: Frame, width: number, height: number?, model: Shelf.Model): Shelf.Built
	local packs = model.packs :: Shelf.Packs
	local W, H = width, height or 400
	local root = Make.frame(parent, "Front")
	root.Size = UDim2.fromOffset(W, H)

	------------------------------------------------------------------
	-- The painting, the whole screen's.
	------------------------------------------------------------------
	local scene = Make.frame(root, "Scene", Theme.color.ground, 0)
	scene.ClipsDescendants = true
	scene.ZIndex = 0
	Make.solid(scene)
	type Drawn = { halves: { ImageLabel }, words: Frame, clear: NumberValue }
	local drawn: { Drawn } = {}
	-- How clear the painting is while its page slides away.
	local away = 0
	local function pair(id: string): { ImageLabel }
		local art = Make.art.packFront[id]
		local out: { ImageLabel } = {}
		for i, image in { art.left, art.right } do
			local l = Make.image(scene, `{id}{i}`, image)
			l.ScaleType = Enum.ScaleType.Stretch
			out[i] = l
		end
		return out
	end
	local function shade(name: string, turn: number, keys: { NumberSequenceKeypoint }): Frame
		local f = Make.frame(scene, name, Theme.color.ground, 0)
		f.Size = UDim2.fromScale(1, 1)
		f.ZIndex = 4
		local g = Instance.new("UIGradient")
		g.Rotation = turn
		g.Transparency = NumberSequence.new(keys)
		g.Parent = f
		return f
	end
	local P = NumberSequenceKeypoint.new
	local shades = {
		shade("Side", 0, { P(0, SCENE.side), P(0.2, SCENE.side + 0.1), P(0.52, 1), P(1, 1) }),
		shade("Foot", 90, { P(0, SCENE.top), P(0.24, 1), P(0.5, 1), P(0.86, SCENE.foot), P(1, SCENE.foot) }),
	}

	local function paintClear()
		for _, d in drawn do
			local t = 1 - (1 - d.clear.Value) * (1 - away)
			for _, l in d.halves do
				l.ImageTransparency = t
			end
		end
		scene.BackgroundTransparency = away
		for _, f in shades do
			f.BackgroundTransparency = away
		end
	end
	-- The screen's box in this page's pixels: the page stands centred across
	-- it at rest, and is drawn at the store's own scale.
	local function lay()
		local gui = root:FindFirstAncestorOfClass("ScreenGui")
		local s = root.AbsoluteSize.X / W
		if not gui or s <= 0 then
			return
		end
		-- (The whole viewport: the gui's own box stops at the top row's
		-- inset and a notch's strips.)
		local cam = workspace.CurrentCamera
		local full = if cam then cam.ViewportSize else gui.AbsoluteSize
		local inset = GuiService:GetGuiInset()
		local spare = if model.touch then SCENE.spare else 2
		local sw, sh = (full.X + 2 * spare) / s, full.Y / s + 4
		local top = (gui.AbsolutePosition.Y - root.AbsolutePosition.Y - (if gui.IgnoreGuiInset then 0 else inset.Y)) / s - 2
		scene.Position = UDim2.fromOffset(W / 2 - sw / 2, top)
		scene.Size = UDim2.fromOffset(sw, sh)
		-- The painting covers it, whole across and from the top down: the
		-- car stands in its upper half and the row is over its foot.
		local pw = math.max(sw * SCENE.wide, sh * SCENE.aspect)
		local ph = pw / SCENE.aspect
		for _, d in drawn do
			for i, l in d.halves do
				-- (A pixel under the first, so no line shows between.)
				l.Position = UDim2.fromOffset((if i == 2 then pw / 2 - 1 else 0), 0)
				l.Size = UDim2.fromOffset(pw / 2 + 1, ph)
			end
		end
		local mid = root.AbsolutePosition.X + root.AbsoluteSize.X / 2 - gui.AbsolutePosition.X
		local off = math.abs(mid - gui.AbsoluteSize.X / 2) / root.AbsoluteSize.X
		local now = math.clamp((off - 0.05) / GONE, 0, 1)
		if now ~= away then
			away = now
			paintClear()
		end
	end

	------------------------------------------------------------------
	-- The pack that is up: its name, its discs, its price.
	------------------------------------------------------------------
	-- What a tap on the painting lands on (over the row, under the tabs).
	local rowY = math.floor(H * K.rowY)
	local hit = Make.frame(root, "Hit")
	hit.Size = UDim2.fromOffset(W, rowY)
	hit.ZIndex = 1
	Make.solid(hit)
	for i, s in packs.slides do
		local words = Make.frame(root, "Words_" .. s.id)
		words.Size = UDim2.fromOffset(W, rowY)
		words.ZIndex = 2
		local size = math.floor(math.min(H * K.nameSize, W * K.nameW / (#s.name * EM)))
		local name = Make.text(words, "Name", s.name, Theme.type.hero)
		name.TextSize = size
		name.TextTruncate = Enum.TextTruncate.None
		name.TextYAlignment = Enum.TextYAlignment.Center
		name.Position = UDim2.fromOffset(0, math.floor(H * K.nameY))
		name.Size = UDim2.fromOffset(W * K.nameW, math.floor(H * K.nameSize))
		local plate = Prize.plate(words, `ONLY IN {s.name}`, math.max(14, math.floor(H * K.plate)))
		plate.AnchorPoint = Vector2.new(0, 1)
		local function beside()
			local s = math.max(root.AbsoluteSize.X / W, 0.01)
			plate.Position = UDim2.fromOffset(math.floor(name.TextBounds.X / s + W * K.plateGap), math.floor(H * K.plateFoot))
		end
		name:GetPropertyChangedSignal("TextBounds"):Connect(beside)
		beside()
		-- (Over the case's lid, however many there are.)
		local rows = math.ceil(#s.things / 2)
		local cell = math.floor(math.min(H * K.thing, (H * K.thingsH - (rows - 1) * THING_GAP) / rows))
		local grid = Prize.grid(words, s.things, math.floor(W * K.thingsW), 2, cell, THING_GAP)
		grid.Position = UDim2.fromOffset(0, math.floor(H * K.thingsY))
		local clear = Instance.new("NumberValue")
		clear.Value = 1
		clear.Changed:Connect(paintClear)
		clear.Parent = root
		drawn[i] = { halves = pair(s.id), words = words, clear = clear }
	end
	local clock: Slides.Clock
	local function openPack()
		if not model.busy() then
			packs.open(packs.slides[clock.at()].id)
		end
	end
	local buyH = math.max(LEAST.buy, math.floor(H * K.buyH))
	local buyW = math.floor(W * K.buyW)
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = buyW,
		height = buyH,
		style = { font = Theme.type.button.font, size = math.floor(buyH * 0.52) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = function()
			if not model.busy() then
				packs.buy(packs.slides[clock.at()].id)
			end
		end,
	})
	buy.root.Name = "Buy"
	buy.root.ZIndex = 3
	buy.root.Position = UDim2.fromOffset(W - buyW, rowY - math.max(16, math.floor(H * K.lineH)) - 10 - buyH)
	local face = buy.root:FindFirstChild("Face")
	if face and face:IsA("GuiObject") then
		Shine.run(Shine.sheenOn(face, Theme.radius.md, 0.5), 3.4)
	end
	model.tap(hit, nil, openPack)
	model.tap(buy.root, nil, function() end)

	------------------------------------------------------------------
	-- The row: the daily case, and the drops.
	------------------------------------------------------------------
	local rowH = H - rowY
	local gap = math.floor(W * K.gap)
	local caseW = math.floor(W * K.caseW)
	local case = Make.frame(root, "Card_" .. model.case.key, Theme.color.block, 0.1)
	case.AnchorPoint = Vector2.new(0.5, 0.5)
	case.Position = UDim2.fromOffset(math.floor(caseW / 2), rowY + math.floor(rowH / 2))
	case.Size = UDim2.fromOffset(caseW, rowH)
	case.ZIndex = 2
	Make.corner(case, Theme.radius.md)
	Make.solid(case)
	local caseEdge = Make.stroke(case, Theme.color.gold, 1.5, 0.1)
	local caseScale = Make.scale(case)
	local box = Make.art.caseBoxSize
	local boxH = rowH * K.box
	local toolbox = Make.image(case, "Toolbox", Make.art.toolboxAjar)
	toolbox.ScaleType = Enum.ScaleType.Fit
	toolbox.AnchorPoint = Vector2.new(0.5, 0)
	toolbox.Position = UDim2.fromOffset(caseW / 2, -math.floor(boxH * K.out))
	toolbox.Size = UDim2.fromOffset(boxH * box.X / box.Y, boxH)
	toolbox.ZIndex = 3
	local openH = math.max(LEAST.open, math.floor(rowH * K.open))
	local pad = math.floor(rowH * 0.07)
	local open = Button.new(case, {
		text = "",
		kind = "primary",
		width = caseW - 2 * pad,
		height = openH,
		style = { font = Theme.type.button.font, size = math.floor(openH * 0.5) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = model.act,
	})
	open.root.Name = "Open"
	open.root.ZIndex = 4
	open.root.Position = UDim2.fromOffset(pad, rowH - pad - openH)
	model.tap(case, nil, function()
		if not model.busy() then
			model.act()
		end
	end, function(down: boolean)
		Motion.press(caseScale, down)
	end)
	model.tap(open.root, nil, function() end)

	-- When the drops change, over them, and the slides' marks at the far end.
	local dropsX = caseW + gap
	local dropsW = W - dropsX
	local lineH = math.max(16, math.floor(H * K.lineH))
	local line = Make.text(root, "Clock", "", Theme.type.label)
	line.RichText = true
	line.TextSize = math.floor(lineH * 0.82)
	line.TextTruncate = Enum.TextTruncate.None
	line.Position = UDim2.fromOffset(dropsX, rowY - lineH - 3)
	line.Size = UDim2.fromOffset(dropsW * 0.6, lineH)
	line.ZIndex = 2
	local marks, mark = Slides.marks(root, #packs.slides, math.max(3, math.floor(H * K.marks + 0.5)))
	marks.AnchorPoint = Vector2.new(1, 0.5)
	marks.Position = UDim2.fromOffset(W, rowY - 3 - math.floor(lineH / 2))
	marks.ZIndex = 3
	if #packs.slides > 1 then
		-- (The marks are thin: a finger's box round them turns the slide.)
		local turn = Make.frame(root, "Turn")
		turn.AnchorPoint = Vector2.new(1, 0.5)
		turn.Position = marks.Position
		turn.Size = UDim2.fromOffset(math.max(marks.Size.X.Offset + 24, Theme.minTarget), Theme.minTarget)
		turn.ZIndex = 3
		Make.solid(turn)
		model.tap(turn, nil, function()
			clock.next()
		end)
	end

	type Shown = { key: string, card: ItemCard.Card }
	local shown: { Shown } = {}
	local n = math.max(#model.drops, 1)
	local cardW = math.floor((dropsW - gap * (n - 1)) / n)
	for i, c in model.drops do
		local card = DropCard.new(root, {
			width = cardW,
			height = rowH,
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
		card.root.Name = "Card_" .. c.key
		card.root.AnchorPoint = Vector2.new(0.5, 0.5)
		card.root.Position = UDim2.fromOffset(dropsX + (i - 1) * (cardW + gap) + math.floor(cardW / 2), rowY + math.floor(rowH / 2))
		card.root.ZIndex = 2
		table.insert(shown, { key = c.key, card = card })
		model.tap(card.root, nil, function()
			local go = model.open
			if go then
				go(c.key)
			end
		end, card.press)
	end

	------------------------------------------------------------------
	-- Turning.
	------------------------------------------------------------------
	clock = Slides.run(root, #packs.slides, packs.start, function(at: number, instant: boolean)
		mark(at)
		buy.setText(packs.slides[at].price)
		local info = TweenInfo.new(Slides.FADE, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for i, d in drawn do
			local on = i == at
			d.words.Visible = on
			-- (The one coming in is over the one going, which stands until
			-- it is covered.)
			for _, l in d.halves do
				l.ZIndex = if on then 2 else 1
			end
			if instant then
				d.clear.Value = if on then 0 else 1
			elseif on then
				d.clear.Value = 1
				TweenService:Create(d.clear, info, { Value = 0 }):Play()
				Motion.arrive(d.words, Vector2.new(-14, 0))
			end
		end
	end, packs.turned)
	root:GetPropertyChangedSignal("AbsolutePosition"):Connect(lay)
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(lay)
	lay()
	paintClear()

	if model.intro then
		Motion.arrive(case, Vector2.new(0, Theme.slide * 0.6))
		for i, sh in shown do
			Motion.arrive(sh.card.root, Vector2.new(0, Theme.slide * 0.6), i * 0.05)
		end
	end

	local gold = "#" .. Theme.color.gold:ToHex()
	local function paint()
		local free = model.word(model.case.key)
		local ready = free.kind ~= "plain"
		toolbox.Image = if ready then Make.art.toolboxAjar else Make.art.toolbox
		caseEdge.Color = if ready then Theme.color.gold else Theme.color.line
		open.setKind(if ready then "primary" else "secondary")
		open.setText(if ready then "OPEN FREE" else free.text)
		line.Text = `NEW DROPS  <font color="{gold}">{model.clock().drops}</font>`
		for _, sh in shown do
			local w = model.word(sh.key)
			sh.card.set({
				picked = false,
				disabled = false,
				word = Shelf.wordOf(w),
				wordKind = Shelf.kindOf(w),
				starred = model.starred(sh.key),
			})
		end
	end
	paint()
	return {
		root = root,
		paint = paint,
		celebrate = function(key: string)
			for _, sh in shown do
				if sh.key == key then
					sh.card.pop()
				end
			end
		end,
	}
end

return StoreFront
