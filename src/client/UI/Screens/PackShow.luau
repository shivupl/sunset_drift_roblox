--!strict
-- A pack's showroom, drawn (client PackShow has the choices). The owner,
-- 2026-12-22, of the first one, which stood in the dealership's room with
-- the dealership's side panel: "it needs to look very different to the
-- dealership in all ways"; so concepts packs/concept2/show_vip and
-- show_starter: the pack's own place out of doors fills the screen
-- (Garage/GarageStage), its name standing behind the car, and nothing is on
-- a panel. Arranged again the same day ("try to move around the elements, the
-- boxes the price the title etc to optimize and make it look more
-- asthetic"): at the top left BACK and a tab for each pack; under the cash
-- the car's own two buttons, small; at the foot everything the pack holds
-- across the whole width; and between the car and that row one line: at its
-- left the thing shown, large, a gold line from it to the thing on the car,
-- at its right TEST DRIVE and the one orange BUY.
--   * How the things are drawn is the owner's to choose (LOOKS, on a chip a
--     tester alone sees): "foil" cards, each thing a card, gold foil where
--     only the pack has it; "tray", one dark glass tray, what only the pack
--     has under one gold bracket; "list", a column of names down the left
--     with the car moved over; "medals", coins.
--   * A thing stands empty until its part is on the car (`light`), so the
--     row fills as the car is built.
--   * Money things (2x cash, the discount, the daily cash) count up in the
--     name when they are tapped, and have no line: they are not on the car.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Shine = require(UI:WaitForChild("Shine"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local ItemPicture = require(Components:WaitForChild("ItemPicture"))
local Prize = require(Components:WaitForChild("Prize"))

local PackShow = {}

-- One thing the pack holds.
export type Perk = {
	key: string, -- a slot ("paint", ...), or car | boost | discount | daily
	name: string, -- over BUY, large
	label: string, -- on its card
	under: string?, -- the gold line under the name
	only: boolean, -- nothing else sells it
	item: CosmeticsConfig.Item?,
	image: string?, -- its tile's picture, when it is not an item's
	mark: string?, -- a word over that picture ("2x"), or alone
	-- The name counts up to `to` as it is shown: `say` words the number.
	count: { to: number, say: (n: number) -> string }?,
}
export type Model = {
	touch: boolean,
	pack: string,
	-- Every pack, for the tabs.
	packs: { { id: string, name: string } },
	-- How the things are drawn (LOOKS), and the chip that turns them.
	look: string,
	turn: { word: string, act: () -> () }?,
	perks: { Perk },
	base: Color3, -- the car's own paint, for a finish's swatch
	cash: () -> number,
	-- What the BUY says, whether the pack is the player's, whether the car
	-- can be test driven.
	state: () -> { action: string, owned: boolean, ready: boolean, test: string? },
	before: () -> boolean,
	-- Where a thing is on the car now, in AbsolutePosition's pixels.
	spot: (key: string) -> Vector2?,
	pick: (pack: string) -> (),
	tap: (key: string) -> (),
	act: () -> (),
	rev: (on: boolean) -> (),
	flip: () -> (),
	test: () -> (),
	skip: () -> (),
	back: () -> (),
}
export type View = {
	root: Frame,
	scale: number,
	offset: number,
	light: (key: string, quiet: boolean?) -> (),
	show: (key: string) -> (),
	opened: () -> (),
	paint: () -> (),
	destroy: () -> (),
}

PackShow.LOOKS = { "foil", "tray", "list", "medals" }

-- Reference pixels, a phone's and a PC's.
--   row      the things' height; `list` a line's of the column, at most, its
--            width, and how many columns
--   buy      BUY; `test` TEST DRIVE's width
--   gap      between two things
--   side     the car's own buttons, side by side under the cash
--   tab      the packs' tabs
--   word     a button's words, of its height
--   name     the thing's name, at most; `under` the gold plate by it
local M = {
	phone = { margin = 12, row = 78, list = { h = 40, w = 132, cols = 2 }, buy = Vector2.new(150, 48), test = 118, gap = 6, side = Vector2.new(84, 40), tab = Vector2.new(86, 40), word = 0.42, name = 28, under = 15 },
	pc = { margin = 24, row = 132, list = { h = 58, w = 292, cols = 1 }, buy = Vector2.new(270, 70), test = 190, gap = 10, side = Vector2.new(118, 46), tab = Vector2.new(140, 50), word = 0.42, name = 50, under = 24 },
}
-- A thing's width of the row's height, at most.
local WIDEST: { [string]: number } = { foil = 1.35, tray = 1.4, medals = 1.15 }
-- The tray: its glass, and the bracket over what only the pack has.
local TRAY = { glass = 0.22, pad = 6, line = 2 }
-- The dusk under the row: its height of the room's, how see-through at the
-- foot.
local FADE = { h = 0.42, foot = 0.12 }
-- The light across BUY: how often, seconds, and how strong.
local GLINT = { run = 4.5, strength = 0.6 }
-- The name arriving: from this scale.
local POP = 0.8
-- The line from the name to the thing: its thickness, the ring on the thing,
-- and how fast it draws itself (seconds).
local LINE = { thick = 1.5, ring = 9, seconds = 0.28 }

function PackShow.build(gui: ScreenGui, model: Model): View
	local touch = model.touch
	local m = if touch then M.phone else M.pc
	local s, room = Theme.fit(touch, gui.AbsoluteSize)
	local W, H = room.X, room.Y
	local mg = m.margin
	local lift = Theme.raisedLift
	local gold = Theme.color.gold

	local root = Make.frame(gui, "PackShow")
	root.Size = UDim2.fromOffset(W, H)
	Make.scale(root).Scale = s

	-- A tap on the car while it is being built finishes it.
	local skip: TextButton? = Instance.new("TextButton")
	do
		local b = skip :: TextButton
		b.Name = "Skip"
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Size = UDim2.fromScale(1, 1)
		b.ZIndex = 1
		b.Parent = root
		b.Activated:Connect(model.skip)
	end

	-- The top row, as every page has it.
	local up = Chrome.rowMiddle(gui, s)
	local chromeH = Chrome.rowHeight(touch)
	local middle = up or (mg + math.floor(chromeH / 2))
	local head = Chrome.pageTitle(root, "store.title", "store")
	head.Position = UDim2.fromOffset(Chrome.pageTitleX(gui, s, mg), middle)
	local cash = Chrome.cash(root, touch, false, W, middle)
	cash.set(model.cash(), true)
	local top = (if up then 6 else mg + chromeH + 8) + 4
	local foot = H - mg
	local back = Chrome.back(root, "store.title", touch, false, room, nil, model.back)
	back.AnchorPoint = Vector2.new(0, 0)
	back.Position = UDim2.fromOffset(mg, top)

	-- The dusk the row stands on, past the room's sides and foot.
	local over = 160
	local fadeH = math.floor(H * FADE.h)
	local shade = Make.frame(root, "FloorShade", Theme.color.ground, 0)
	shade.ZIndex = 0
	shade.Position = UDim2.fromOffset(-over, H - fadeH)
	shade.Size = UDim2.fromOffset(W + 2 * over, fadeH + over)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(fadeH / (fadeH + over), FADE.foot),
		NumberSequenceKeypoint.new(1, FADE.foot),
	})
	fall.Parent = shade

	------------------------------------------------------------------
	-- The things.
	------------------------------------------------------------------
	local kind = model.look
	local listed = kind == "list"
	local n = #model.perks
	local onlyWord = `ONLY IN {string.upper(model.pack)}`
	local things: { Prize.Thing } = {}
	local onlies = 0
	for i, perk in model.perks do
		local item = perk.item
		things[i] = {
			key = perk.key,
			name = perk.label,
			picture = if item then ItemPicture.of(item, model.base) else nil,
			image = perk.image,
			mark = perk.mark,
			only = perk.only,
		}
		if perk.only then
			onlies += 1
		end
	end
	type Tile = { perk: Perk, card: Prize.Card }
	local tiles: { [string]: Tile } = {}
	local showing = ""
	local function paintTiles()
		for key, t in tiles do
			t.card.pick(key == showing)
		end
	end

	-- Where the line of words and buttons has its foot: over the row, or the
	-- screen's own foot beside a list.
	local rowY = foot
	-- The room left of the car, a list's.
	local taken = 0
	if listed then
		local L = m.list
		local listY = top + chromeH + 14
		local rows = math.ceil(n / L.cols)
		local lh = math.floor(math.min(L.h, (foot - listY - (rows - 1) * m.gap) / rows))
		local size = Prize.textSize(things, L.w - lh * 1.36 - 8, lh * 0.8)
		taken = L.cols * L.w + (L.cols - 1) * m.gap
		for i, perk in model.perks do
			local card = Prize.row(root, things[i], L.w, lh, size, function()
				model.tap(perk.key)
			end)
			local col, line = (i - 1) % L.cols, (i - 1) // L.cols
			card.root.Position = UDim2.fromOffset(mg + col * (L.w + m.gap) + L.w / 2, listY + line * (lh + m.gap) + lh / 2)
			card.root.ZIndex = 4
			tiles[perk.key] = { perk = perk, card = card }
		end
	else
		local ch = m.row
		local gap = if kind == "tray" then 2 else m.gap
		local cw = math.floor(math.min(ch * WIDEST[kind], (W - 2 * mg - (n - 1) * gap - (if kind == "tray" then 2 * TRAY.pad else 0)) / n))
		local rowW = n * cw + (n - 1) * gap
		local rowX = math.floor((W - rowW) / 2)
		rowY = foot - ch
		local size = Prize.textSize(things, cw - (if kind == "foil" then 14 else 8), ch * (if kind == "medals" then 0.28 else 0.31))
		if kind == "tray" then
			local tray = Make.frame(root, "Tray", Theme.color.ground, TRAY.glass)
			tray.Position = UDim2.fromOffset(rowX - TRAY.pad, rowY - TRAY.pad)
			tray.Size = UDim2.fromOffset(rowW + 2 * TRAY.pad, ch + TRAY.pad)
			tray.ZIndex = 2
			Make.corner(tray, Theme.radius.md)
			Make.stroke(tray, Theme.color.line, 1, 0.3)
			rowY -= TRAY.pad
			if onlies > 0 then
				-- One bracket over what only the pack has, its words in its
				-- middle.
				local bracket = Make.frame(root, "OnlyLine", gold, 0)
				local bw = onlies * cw + (onlies - 1) * gap
				bracket.Position = UDim2.fromOffset(rowX, rowY - 1)
				bracket.Size = UDim2.fromOffset(bw, TRAY.line)
				bracket.ZIndex = 5
				local head = Prize.plate(root, onlyWord, m.under)
				head.AnchorPoint = Vector2.new(0, 0.5)
				head.Position = UDim2.fromOffset(math.floor(math.max(rowX, rowX + (bw - head.Size.X.Offset) / 2)), rowY)
				head.ZIndex = 6
			end
		end
		for i, perk in model.perks do
			local function tap()
				model.tap(perk.key)
			end
			local card = if kind == "tray"
				then Prize.cell(root, things[i], cw, ch - 4, size, tap)
				elseif kind == "medals" then Prize.medal(root, things[i], cw, ch, size, tap)
				else Prize.card(root, things[i], cw, ch, size, `ONLY {string.upper(model.pack)}`, tap)
			card.root.Position = UDim2.fromOffset(rowX + (i - 1) * (cw + gap) + cw / 2, foot - ch / 2)
			-- (Under the plain ones, so its breathing light stays behind them.)
			card.root.ZIndex = if perk.only then 3 else 4
			tiles[perk.key] = { perk = perk, card = card }
		end
	end

	------------------------------------------------------------------
	-- BUY and TEST DRIVE, at the right over the row.
	------------------------------------------------------------------
	local buyFoot = if listed then foot else rowY - math.floor(m.under * 0.9) - 4
	local buyX = W - mg - m.buy.X
	local buyY = buyFoot - m.buy.Y
	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = m.buy.X,
		height = m.buy.Y - lift,
		style = { font = Theme.type.button.font, size = math.floor(m.buy.Y * 0.54) },
		straight = true,
		raised = true,
		fade = true,
		sound = "",
		onActivated = model.act,
	})
	buy.root.Name = "Buy"
	buy.root.ZIndex = 5
	buy.root.Position = UDim2.fromOffset(buyX, buyY + lift)
	local buyFace = buy.root:FindFirstChild("Face")
	if buyFace and buyFace:IsA("GuiObject") then
		Shine.run(Shine.sheenOn(buyFace, Theme.radius.md, GLINT.strength), GLINT.run)
	end
	local function small(name: string, size: Vector2, x: number, y: number, tone: Button.Kind, on: (() -> ())?, hold: ((boolean) -> ())?): Button.Button
		local b = Button.new(root, {
			text = name,
			kind = tone,
			width = size.X,
			height = size.Y - lift,
			style = { font = Theme.type.button.font, size = math.floor(size.Y * m.word) },
			straight = true,
			raised = true,
			tone = if tone == "block" then Theme.raised.block else nil,
			onActivated = on,
			onHold = hold,
		})
		b.root.Name = name
		b.root.ZIndex = 5
		b.root.Position = UDim2.fromOffset(x, y + lift)
		return b
	end
	local testY = buyFoot - math.min(m.buy.Y, m.test * 0.4)
	local test = small("TEST DRIVE", Vector2.new(m.test, buyFoot - testY), buyX - m.gap - m.test, testY, "light", model.test)

	------------------------------------------------------------------
	-- The top: the packs beside BACK, the car's own two under the cash.
	------------------------------------------------------------------
	local sd = m.side
	local sideTop = top + 2
	local flip = small("BEFORE", sd, W - mg - sd.X, sideTop, "block", model.flip)
	small("REV", sd, W - mg - 2 * sd.X - m.gap, sideTop, "block", nil, model.rev)
	local turn = model.turn
	if turn then
		small(turn.word, Vector2.new(2 * sd.X + m.gap, sd.Y), W - mg - 2 * sd.X - m.gap, sideTop + sd.Y + m.gap, "block", turn.act)
	end
	local tabX = mg + back.Size.X.Offset + m.gap * 2
	for _, p in model.packs do
		local up = p.id == model.pack
		small(p.name, m.tab, tabX, top, if up then "light" else "block", if up then nil else function()
			model.pick(p.id)
		end)
		tabX += m.tab.X + m.gap
	end

	------------------------------------------------------------------
	-- The thing shown: its name, and the line to it.
	------------------------------------------------------------------
	-- Left of the buttons over the row; over them, at the right, by a list.
	local ruleY = if listed then buyY - 12 else buyFoot
	local wordsW = if listed then W - 2 * mg - taken - 20 else buyX - m.test - 3 * m.gap - mg
	local align = if listed then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local edge = if listed then 1 else 0
	local wordsX = if listed then W - mg else mg
	local words = Make.frame(root, "Words")
	words.AnchorPoint = Vector2.new(edge, 1)
	words.Position = UDim2.fromOffset(wordsX, ruleY - 5)
	words.Size = UDim2.fromOffset(wordsW, m.name + m.under + 8)
	words.ZIndex = 5
	local wordScale = Make.scale(words)
	local title = Make.text(words, "Name", "", Theme.type.hero)
	title.TextSize = m.name
	title.AnchorPoint = Vector2.new(0, 1)
	title.Position = UDim2.fromScale(0, 1)
	title.Size = UDim2.new(1, 0, 0, m.name)
	title.TextXAlignment = align
	title.TextYAlignment = Enum.TextYAlignment.Bottom
	title.TextTruncate = Enum.TextTruncate.None
	Make.stroke(title, Theme.color.ground, 1.5, 0.45).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	local under = Make.text(words, "Under", "", Theme.type.title, gold)
	under.TextSize = m.under
	under.Size = UDim2.new(1, 0, 0, m.under + 2)
	under.TextXAlignment = align
	Make.stroke(under, Theme.color.ground, 1.5, 0.45).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	-- What only the pack has says so on Prize's gold plate instead.
	local plate = Prize.plate(words, onlyWord, m.under + 2)
	plate.AnchorPoint = Vector2.new(edge, 0)
	plate.Position = UDim2.fromScale(edge, 0)
	plate.Visible = false

	local function stroke(name: string): Frame
		local f = Make.frame(root, name, gold, 0)
		f.ZIndex = 2
		f.Visible = false
		return f
	end
	local rule = stroke("Rule")
	rule.AnchorPoint = Vector2.new(edge, 0.5)
	rule.Position = UDim2.fromOffset(wordsX, ruleY)
	local arm = stroke("Arm")
	arm.AnchorPoint = Vector2.new(0.5, 0.5)
	local ring = stroke("Ring")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Size = UDim2.fromOffset(LINE.ring, LINE.ring)
	Make.corner(ring, Theme.radius.pill)
	Make.stroke(ring, Theme.color.ground, 1.5, 0.3)
	local shownAt = 0
	local follow = RunService.RenderStepped:Connect(function()
		if showing == "" then
			return
		end
		local wide = title.TextBounds.X / math.max(s, 0.01)
		wide = math.min(wide, wordsW)
		local k = if Motion.calm() then 1 else math.clamp((os.clock() - shownAt) / LINE.seconds, 0, 1)
		k = 1 - (1 - k) ^ 3
		rule.Visible = true
		rule.Size = UDim2.fromOffset(wide * k, LINE.thick)
		local px = model.spot(showing)
		local at = if px then (px - root.AbsolutePosition) / s else nil
		local from = Vector2.new(if listed then wordsX - wide else wordsX + wide, ruleY)
		-- (Not where the thing is behind the row or the words themselves.)
		local behind = at ~= nil and at.Y > ruleY - m.name and (if listed then at.X > from.X else at.X < from.X)
		local ok = at ~= nil and k >= 1 and at.Y < rowY - 10 and at.X < W and at.X > 0 and not behind
		arm.Visible, ring.Visible = ok, ok
		if ok and at then
			local by = at - from
			arm.Position = UDim2.fromOffset(from.X + by.X / 2, from.Y + by.Y / 2)
			arm.Size = UDim2.fromOffset(by.Magnitude, LINE.thick)
			arm.Rotation = math.deg(math.atan2(by.Y, by.X))
			ring.Position = UDim2.fromOffset(at.X, at.Y)
		end
	end)

	local stopCount: (() -> ())? = nil
	local function show(key: string)
		local t = tiles[key]
		if not t then
			return
		end
		showing = key
		shownAt = os.clock()
		paintTiles()
		local stop = stopCount
		if stop then
			stop()
			stopCount = nil
		end
		local perk = t.perk
		plate.Visible = perk.only
		under.Text = if perk.only then "" else perk.under or ""
		local count = perk.count
		if count then
			stopCount = Motion.count(0, count.to, function(v: number)
				if title.Parent then
					title.Text = count.say(v)
				end
			end)
		else
			title.Text = perk.name
		end
		if not Motion.calm() then
			wordScale.Scale = POP
			Motion.play(wordScale, Theme.motion.pop, { Scale = 1 })
		end
	end

	-- A card filled as its part goes on.
	local function light(key: string, quiet: boolean?)
		local t = tiles[key]
		if t then
			t.card.light(quiet)
		end
	end

	local function paint()
		local st = model.state()
		buy.setText(st.action)
		buy.setEnabled(st.ready)
		flip.setText(if model.before() then "AFTER" else "BEFORE")
		test.root.Visible = st.test ~= nil
		if st.test then
			test.setText(st.test)
		end
		cash.set(model.cash())
		paintTiles()
	end
	paint()

	return {
		root = root,
		scale = s,
		-- The car in the middle, or in the middle of what a list leaves.
		-- (No further than this: past it the car's near end ran off a phone,
		-- whose list is two wide.)
		offset = if listed then math.min((mg + taken) / 2 / W, 0.12) else 0,
		light = light,
		show = show,
		opened = function()
			local b = skip
			skip = nil
			if b then
				b:Destroy()
			end
		end,
		paint = paint,
		destroy = function()
			local stop = stopCount
			if stop then
				stop()
			end
			follow:Disconnect()
			root:Destroy()
		end,
	}
end

return PackShow
