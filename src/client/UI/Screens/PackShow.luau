--!strict
-- A pack's showroom, drawn (client PackShow has the choices). The owner,
-- 2026-12-22, of the first one, which stood in the dealership's room with
-- the dealership's side panel: "it needs to look very different to the
-- dealership in all ways"; so concepts packs/concept2/show_vip and
-- show_starter: the pack's own place out of doors fills the screen
-- (Garage/GarageStage), its name standing behind the car, and nothing is on
-- a panel. Along the foot a card for each thing in the pack, its picture and
-- its name (UI/Components/Prize), and the one orange BUY at the end; over
-- BUY the name of the thing shown, a gold line under it that runs to the
-- thing on the car; at the right the car's own buttons; at the left the
-- other pack, one tap away.
--   * A card stands empty until its part is on the car (`light`), so the
--     row fills as the car is built.
--   * What only the pack has is Prize's gold foil, not a dark card (the
--     owner, the same day: "if its exclusive make sure its very obvious and
--     has a way way way nicer unique effect").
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
	-- The other pack: its name and its car's picture.
	other: { id: string, name: string, image: string }?,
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

-- Reference pixels, a phone's and a PC's.
--   card     the row's height
--   buy      BUY: its width, least and most, and its height
--   gap      between two in the row
--   side     the car's own buttons, stacked at the right
--   word     their words, of a button's height
--   name     the thing's name, at most; `under` the gold plate under it
--   peek     the other pack's card
local M = {
	phone = { margin = 12, card = 84, buy = { least = 132, most = 200, h = 58 }, gap = 6, side = { w = 104, h = 40, gap = 6 }, word = 0.4, name = 26, under = 15, peek = { w = 100, h = 62 } },
	pc = { margin = 24, card = 136, buy = { least = 220, most = 300, h = 92 }, gap = 10, side = { w = 160, h = 54, gap = 9 }, word = 0.42, name = 46, under = 24, peek = { w = 176, h = 108 } },
}
-- A card's width of its height, at most.
local WIDEST = 0.95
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
	-- The row: a card for each thing, and BUY.
	------------------------------------------------------------------
	local ch = m.card
	local n = #model.perks
	local cw = math.floor(math.min(ch * WIDEST, (W - 2 * mg - m.buy.least - n * m.gap) / n))
	local buyW = math.floor(math.clamp(W - 2 * mg - n * (cw + m.gap), m.buy.least, m.buy.most))
	local rowX = math.floor((W - n * (cw + m.gap) - buyW) / 2)
	local rowY = foot - ch
	local buyX = rowX + n * (cw + m.gap)
	local buyH = m.buy.h
	local buyY = foot - buyH

	local things: { Prize.Thing } = {}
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
	end
	local textSize = Prize.textSize(things, cw - 16, ch * 0.32)
	type Tile = { perk: Perk, card: Prize.Card }
	local tiles: { [string]: Tile } = {}
	local showing = ""
	local function paintTiles()
		for key, t in tiles do
			t.card.pick(key == showing)
		end
	end
	for i, perk in model.perks do
		local card = Prize.card(root, things[i], cw, ch, textSize, `ONLY {string.upper(model.pack)}`, function()
			model.tap(perk.key)
		end)
		card.root.Position = UDim2.fromOffset(rowX + (i - 1) * (cw + m.gap) + cw / 2, rowY + ch / 2)
		-- (Under the plain ones, so its breathing light stays behind them.)
		card.root.ZIndex = if perk.only then 3 else 4
		tiles[perk.key] = { perk = perk, card = card }
	end

	local buy = Button.new(root, {
		text = "",
		kind = "primary",
		width = buyW,
		height = buyH - lift,
		style = { font = Theme.type.button.font, size = math.floor(buyH * 0.46) },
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

	------------------------------------------------------------------
	-- The car's own buttons, at the right; the other pack, at the left.
	------------------------------------------------------------------
	local sd = m.side
	local function small(name: string, at: number, kind: Button.Kind, on: (() -> ())?, hold: ((boolean) -> ())?): Button.Button
		local b = Button.new(root, {
			text = name,
			kind = kind,
			width = sd.w,
			height = sd.h - lift,
			style = { font = Theme.type.button.font, size = math.floor(sd.h * m.word) },
			straight = true,
			raised = true,
			tone = if kind == "block" then Theme.raised.block else nil,
			onActivated = on,
			onHold = hold,
		})
		b.root.Name = name
		b.root.ZIndex = 3
		b.root.Position = UDim2.fromOffset(W - mg - sd.w, top + (at - 1) * (sd.h + sd.gap) + lift)
		return b
	end
	small("REV", 1, "block", nil, model.rev)
	local flip = small("BEFORE", 2, "block", model.flip)
	local test = small("TEST DRIVE", 3, "light", model.test)

	local other = model.other
	if other then
		local pk = m.peek
		local b = Instance.new("TextButton")
		b.Name = "Other"
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Size = UDim2.fromOffset(pk.w, pk.h)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(mg + pk.w / 2, math.floor((top + chromeH + rowY) / 2))
		b.ZIndex = 3
		b.Parent = root
		local press = Make.scale(b)
		local body = Make.frame(b, "Back", Theme.color.block, 0.12)
		body.Size = UDim2.fromScale(1, 1)
		Make.corner(body, Theme.radius.md)
		Make.stroke(body, gold, 1.5, 0.15)
		local car = Make.image(b, "Car", other.image)
		car.ScaleType = Enum.ScaleType.Fit
		car.AnchorPoint = Vector2.new(0.5, 0.5)
		car.Position = UDim2.fromScale(0.5, 0.36)
		car.Size = UDim2.fromScale(0.86, 0.72)
		local word = Make.text(b, "Word", `‹  {other.name}`, Theme.type.button)
		word.TextSize = math.floor(pk.h * 0.25)
		word.TextXAlignment = Enum.TextXAlignment.Center
		word.AnchorPoint = Vector2.new(0.5, 1)
		word.Position = UDim2.fromScale(0.5, 0.96)
		word.Size = UDim2.fromScale(1, 0.32)
		word.ZIndex = 2
		b.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Motion.press(press, true)
			end
		end)
		b.InputEnded:Connect(function()
			Motion.press(press, false)
		end)
		b.Activated:Connect(function()
			model.pick(other.id)
		end)
	end

	------------------------------------------------------------------
	-- The thing shown: its name over BUY, and the line to it.
	------------------------------------------------------------------
	-- (Over the row: a long name runs left across the cards' heads, and the
	-- line must not pass behind them.)
	local ruleY = rowY - 12
	local wordsR = buyX + buyW
	local words = Make.frame(root, "Words")
	words.AnchorPoint = Vector2.new(1, 1)
	words.Position = UDim2.fromOffset(wordsR, ruleY + m.under + 10)
	words.Size = UDim2.fromOffset(math.floor(W * 0.5), m.name + m.under + 14)
	words.ZIndex = 3
	local wordScale = Make.scale(words)
	local title = Make.text(words, "Name", "", Theme.type.hero)
	title.TextSize = m.name
	title.Size = UDim2.new(1, 0, 0, m.name)
	title.TextXAlignment = Enum.TextXAlignment.Right
	title.TextYAlignment = Enum.TextYAlignment.Bottom
	title.TextTruncate = Enum.TextTruncate.None
	Make.stroke(title, Theme.color.ground, 1.5, 0.55).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	local under = Make.text(words, "Under", "", Theme.type.title, gold)
	under.TextSize = m.under
	under.AnchorPoint = Vector2.new(0, 1)
	under.Position = UDim2.fromScale(0, 1)
	under.Size = UDim2.new(1, 0, 0, m.under + 2)
	under.TextXAlignment = Enum.TextXAlignment.Right
	Make.stroke(under, Theme.color.ground, 1.5, 0.55).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual

	-- What only the pack has says so on Prize's gold plate instead.
	local plate = Prize.plate(words, `ONLY IN {string.upper(model.pack)}`, m.under + 2)
	plate.AnchorPoint = Vector2.new(1, 1)
	plate.Position = UDim2.fromScale(1, 1)
	plate.Visible = false

	local function stroke(name: string): Frame
		local f = Make.frame(root, name, gold, 0)
		f.ZIndex = 2
		f.Visible = false
		return f
	end
	local rule = stroke("Rule")
	rule.AnchorPoint = Vector2.new(1, 0.5)
	rule.Position = UDim2.fromOffset(wordsR, ruleY)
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
		if wide > W * 0.5 then
			wide = W * 0.5
		end
		local k = if Motion.calm() then 1 else math.clamp((os.clock() - shownAt) / LINE.seconds, 0, 1)
		k = 1 - (1 - k) ^ 3
		rule.Visible = true
		rule.Size = UDim2.fromOffset(wide * k, LINE.thick)
		local px = model.spot(showing)
		local at = if px then (px - root.AbsolutePosition) / s else nil
		local from = Vector2.new(wordsR - wide, ruleY)
		-- (Not where the thing is behind the row or the words themselves.)
		local ok = at ~= nil and k >= 1 and at.Y < rowY - 10 and at.X < W and at.X > 0 and not (at.X > from.X and at.Y > ruleY - m.name)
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
		-- The car in the middle: nothing stands beside it.
		offset = 0,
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
