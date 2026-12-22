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
-- at its right the one orange BUY.
--   * The things are cards, gold foil where only the pack has it (Prize.card:
--     the owner's pick the same day of four on a chip).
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
	perks: { Perk },
	base: Color3, -- the car's own paint, for a finish's swatch
	cash: () -> number,
	-- What the BUY says, whether the pack is the player's, whether it is a
	-- tester's free one, to be given back.
	state: () -> { action: string, owned: boolean, ready: boolean, remove: boolean },
	before: () -> boolean,
	-- Where a thing is on the car now, in AbsolutePosition's pixels.
	spot: (key: string) -> Vector2?,
	pick: (pack: string) -> (),
	tap: (key: string) -> (),
	act: () -> (),
	rev: (on: boolean) -> (),
	flip: () -> (),
	remove: () -> (),
	skip: () -> (),
	back: () -> (),
}
export type View = {
	root: Frame,
	scale: number,
	light: (key: string, quiet: boolean?) -> (),
	show: (key: string) -> (),
	opened: () -> (),
	paint: () -> (),
	destroy: () -> (),
}

-- Reference pixels, a phone's and a PC's.
--   row      the things' height, `widest` one's width of it at most
--   buy      BUY; `remove` REMOVE's width
--   gap      between two things
--   side     the car's own buttons, side by side under the cash
--   tab      the packs' tabs
--   word     a button's words, of its height
--   name     the thing's name (a phone's 28 and a PC's 50 until the owner,
--            2026-12-22: "for the title make it a bit bigger"); `under` the
--            gold plate by it
local M = {
	phone = { margin = 12, row = 78, buy = Vector2.new(150, 48), remove = 100, gap = 6, side = Vector2.new(84, 40), tab = Vector2.new(86, 40), word = 0.42, name = 36, under = 16 },
	pc = { margin = 24, row = 132, buy = Vector2.new(270, 70), remove = 170, gap = 10, side = Vector2.new(118, 46), tab = Vector2.new(140, 50), word = 0.42, name = 66, under = 26 },
}
-- A thing's width of the row's height, at most.
local WIDEST = 1.35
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
	local n = #model.perks
	local onlyWord = `ONLY IN {string.upper(model.pack)}`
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
	type Tile = { perk: Perk, card: Prize.Card }
	local tiles: { [string]: Tile } = {}
	local showing = ""
	local function paintTiles()
		for key, t in tiles do
			t.card.pick(key == showing)
		end
	end

	local ch = m.row
	local cw = math.floor(math.min(ch * WIDEST, (W - 2 * mg - (n - 1) * m.gap) / n))
	local rowX = math.floor((W - n * cw - (n - 1) * m.gap) / 2)
	local rowY = foot - ch
	local size = Prize.textSize(things, cw - 14, ch * 0.31)
	for i, perk in model.perks do
		local card = Prize.card(root, things[i], cw, ch, size, `ONLY {string.upper(model.pack)}`, function()
			model.tap(perk.key)
		end)
		card.root.Position = UDim2.fromOffset(rowX + (i - 1) * (cw + m.gap) + cw / 2, foot - ch / 2)
		-- (Under the plain ones, so its breathing light stays behind them.)
		card.root.ZIndex = if perk.only then 3 else 4
		tiles[perk.key] = { perk = perk, card = card }
	end

	------------------------------------------------------------------
	-- BUY, at the right over the row, and a test pack's REMOVE beside it.
	------------------------------------------------------------------
	local buyFoot = rowY - math.floor(m.under * 0.9) - 4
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
		-- (The pack's own colours, as the button that led here.)
		tone = (Theme.pack[model.pack] or Theme.pack.starter).buy,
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
	local removeH = math.floor(math.min(m.buy.Y, m.remove * 0.4))
	local remove = small("REMOVE", Vector2.new(m.remove, removeH), buyX - m.gap - m.remove, buyFoot - removeH, "light", model.remove)

	------------------------------------------------------------------
	-- The top: the packs beside BACK, the car's own two under the cash.
	------------------------------------------------------------------
	local sd = m.side
	local sideTop = top + 2
	local flip = small("BEFORE", sd, W - mg - sd.X, sideTop, "block", model.flip)
	small("REV", sd, W - mg - 2 * sd.X - m.gap, sideTop, "block", nil, model.rev)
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
	-- Left of BUY, over the row.
	local ruleY = buyFoot
	local wordsW = buyX - m.remove - 3 * m.gap - mg
	local words = Make.frame(root, "Words")
	words.AnchorPoint = Vector2.new(0, 1)
	words.Position = UDim2.fromOffset(mg, ruleY - 5)
	words.Size = UDim2.fromOffset(wordsW, m.name + m.under + 8)
	words.ZIndex = 5
	local wordScale = Make.scale(words)
	local title = Make.text(words, "Name", "", Theme.type.hero)
	title.TextSize = m.name
	title.AnchorPoint = Vector2.new(0, 1)
	title.Position = UDim2.fromScale(0, 1)
	title.Size = UDim2.new(1, 0, 0, m.name)
	title.TextYAlignment = Enum.TextYAlignment.Bottom
	title.TextTruncate = Enum.TextTruncate.None
	Make.stroke(title, Theme.color.ground, 1.5, 0.45).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	local under = Make.text(words, "Under", "", Theme.type.title, gold)
	under.TextSize = m.under
	under.Size = UDim2.new(1, 0, 0, m.under + 2)
	Make.stroke(under, Theme.color.ground, 1.5, 0.45).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	-- What only the pack has says so on Prize's gold plate instead.
	local plate = Prize.plate(words, onlyWord, m.under + 2)
	plate.Visible = false

	local function stroke(name: string): Frame
		local f = Make.frame(root, name, gold, 0)
		f.ZIndex = 2
		f.Visible = false
		return f
	end
	local rule = stroke("Rule")
	rule.AnchorPoint = Vector2.new(0, 0.5)
	rule.Position = UDim2.fromOffset(mg, ruleY)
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
		local from = Vector2.new(mg + wide, ruleY)
		-- (Not where the thing is behind the row or the words themselves.)
		local behind = at ~= nil and at.Y > ruleY - m.name and at.X < from.X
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
		remove.root.Visible = st.remove
		cash.set(model.cash())
		paintTiles()
	end
	paint()

	return {
		root = root,
		scale = s,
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
