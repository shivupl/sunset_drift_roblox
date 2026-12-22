--!strict
-- A pack's showroom, drawn (client PackShow has the choices; the owner,
-- 2026-12-22: "build a store page for them as well and make it as
-- appealing, interactive, cool as possible with effects etc"). The room and
-- the pack's own car fill the screen; at the right a panel with STARTER and
-- VIP, a tile for each thing the pack holds, and the one orange BUY; under
-- the car the name of the thing shown, large, and REV, BEFORE and TEST
-- DRIVE.
--   * A tile stands empty until its part is on the car (`light`), so the
--     panel fills as the car is built.
--   * What only the pack has wears the gold edge and the running light the
--     legendary cards wear (Theme.tierCard).
--   * Money things (2x cash, the discount, the daily cash) count up in the
--     name under the car when they are tapped.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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
local Panel = require(Components:WaitForChild("Panel"))
local TabBar = require(Components:WaitForChild("TabBar"))
local ItemPicture = require(Components:WaitForChild("ItemPicture"))

local PackShow = {}

-- One thing the pack holds.
export type Perk = {
	key: string, -- a slot ("paint", ...), or car | boost | discount | daily
	name: string, -- under the car, large
	short: string, -- on its tile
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
	packs: { { id: string, name: string } },
	pack: string,
	perks: { Perk },
	base: Color3, -- the car's own paint, for a finish's swatch
	cash: () -> number,
	-- What the BUY says, whether the pack is the player's, whether the car
	-- can be test driven.
	state: () -> { action: string, owned: boolean, ready: boolean, test: string? },
	before: () -> boolean,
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
--   panel    its width, of the room's, least and most; `pad` inside it
--   tab      STARTER | VIP
--   gap      between tiles, and between the panel's sections
--   tile     a tile's height, least and most
--   buyH     BUY; `rowH` and `rowW` the three buttons under the car
--   rowWord, tabWord   their words, of the button's height
--   name     the name under the car, at most; `under` the gold line
local M = {
	phone = { margin = 12, panel = { share = 0.43, least = 290, most = 380 }, pad = 10, tab = 34, gap = 7, tile = { least = 56, most = 92 }, buyH = 48, rowH = 44, rowW = 112, rowWord = 0.36, tabWord = 0.48, name = 40, under = 18 },
	pc = { margin = 24, panel = { share = 0.36, least = 440, most = 560 }, pad = 18, tab = 46, gap = 12, tile = { least = 96, most = 156 }, buyH = 66, rowH = 56, rowW = 176, rowWord = 0.42, tabWord = 0.42, name = 72, under = 28 },
}
local COLUMNS = 3
-- A tile's insides, as shares of its height: the picture's middle and
-- height, the name's size.
local TILE = { photoY = 0.4, photoH = 0.62, name = 0.17, nameY = 0.84 }
-- The dusk under the words at the foot: its height of the room's, how
-- see-through at the foot.
local FADE = { h = 0.42, foot = 0.2 }
-- The gold light behind a tile's picture that only the pack has, and how
-- often the light runs across it and across BUY (seconds).
local ONLY = { glow = 0.45, run = 4.5, strength = 0.6 }
-- The name arriving under the car: from this scale.
local POP = 0.7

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

	-- The dusk the words stand on, past the room's sides and foot.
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
	-- The panel: the two packs, the tiles, BUY.
	------------------------------------------------------------------
	local pw = math.clamp(math.floor(W * m.panel.share), m.panel.least, m.panel.most)
	local px = W - mg - pw
	local inner = pw - 2 * m.pad
	local rows = math.ceil(#model.perks / COLUMNS)
	local fixed = 2 * m.pad + m.tab + m.gap + m.gap + m.buyH
	-- On a PC the panel is under the cash chip; a phone's chip is over it in
	-- the top row.
	local panelTop = top
	local tileH = math.clamp(math.floor((foot - panelTop - fixed - (rows - 1) * m.gap) / rows), m.tile.least, m.tile.most)
	local ph = fixed + rows * tileH + (rows - 1) * m.gap
	local panel = Panel.new(root, "Panel")
	panel.ZIndex = 3
	panel.Position = UDim2.fromOffset(px, panelTop + math.floor((foot - panelTop - ph) / 2))
	panel.Size = UDim2.fromOffset(pw, ph)
	Motion.arrive(panel, Vector2.new(60, 0))

	local tabGap = 8
	local bar = TabBar.new(panel, {
		vertical = false,
		width = math.floor((inner - tabGap * (#model.packs - 1)) / math.max(#model.packs, 1)),
		height = m.tab - lift,
		gap = tabGap,
		style = { font = Theme.type.button.font, size = math.floor(m.tab * m.tabWord) },
		raised = true,
		round = true,
		pick = Theme.raised.gold,
		onPick = model.pick,
	})
	bar.root.Position = UDim2.fromOffset(m.pad, m.pad + lift)
	local tabs = {}
	for _, p in model.packs do
		table.insert(tabs, { id = p.id, label = p.name })
	end
	bar.set(tabs)
	bar.pick(model.pack, true)

	type Tile = { perk: Perk, edge: UIStroke, inside: Frame, scale: UIScale, glow: ImageLabel?, band: UIGradient?, lit: boolean }
	local tiles: { [string]: Tile } = {}
	local showing = ""
	local tw = math.floor((inner - (COLUMNS - 1) * m.gap) / COLUMNS)
	local gridY = m.pad + m.tab + m.gap
	local function paintTiles()
		for key, t in tiles do
			local on = key == showing
			t.edge.Color = if on then Theme.color.text elseif t.perk.only and t.lit then gold else Theme.color.line
			t.edge.Thickness = if on then Theme.stroke.picked else Theme.stroke.hair
			t.edge.Transparency = if t.lit then 0 else 0.5
		end
	end
	-- Every tile's name at one size: what the longest fits at (a capital is
	-- about half its size wide, PassPoster's measure).
	local longest = 1
	for _, perk in model.perks do
		longest = math.max(longest, #perk.short)
	end
	local nameSize = math.max(9, math.min(math.floor(tileH * TILE.name), math.floor((tw - 10) / (longest * 0.48))))
	for i, perk in model.perks do
		local col, line = (i - 1) % COLUMNS, math.floor((i - 1) / COLUMNS)
		local b = Instance.new("TextButton")
		b.Name = "Tile_" .. perk.key
		b.Text = ""
		b.AutoButtonColor = false
		b.BackgroundColor3 = Theme.color.panelHi
		b.BackgroundTransparency = 0.25
		b.Size = UDim2.fromOffset(tw, tileH)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(m.pad + col * (tw + m.gap) + tw / 2, gridY + line * (tileH + m.gap) + tileH / 2)
		b.ClipsDescendants = true
		b.Parent = panel
		Make.corner(b, Theme.radius.md)
		local edge = Make.stroke(b, Theme.color.line, Theme.stroke.hair)
		local press = Make.scale(b)
		local inside = Make.frame(b, "Inside")
		inside.AnchorPoint = Vector2.new(0.5, 0.5)
		inside.Position = UDim2.fromScale(0.5, 0.5)
		inside.Size = UDim2.fromScale(1, 1)
		inside.Visible = false
		local scale = Make.scale(inside)
		local glow: ImageLabel? = nil
		if perk.only then
			local g = Make.image(inside, "Glow", Make.art.glow, gold, ONLY.glow)
			g.AnchorPoint = Vector2.new(0.5, 0.5)
			g.Position = UDim2.fromScale(0.5, TILE.photoY)
			g.Size = UDim2.fromOffset(tileH * 1.5, tileH * 1.5)
			glow = g
		end
		local art = Make.frame(inside, "Art")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromScale(0.5, TILE.photoY)
		art.ZIndex = 2
		local side = math.floor(tileH * TILE.photoH)
		art.Size = UDim2.fromOffset(side, side)
		local item = perk.item
		local picture = if item then ItemPicture.of(item, model.base) else nil
		if picture then
			ItemPicture.paint(art, picture)
		elseif perk.image then
			local im = Make.image(art, "Image", perk.image)
			im.ScaleType = Enum.ScaleType.Fit
			im.AnchorPoint = Vector2.new(0.5, 0.5)
			im.Position = UDim2.fromScale(0.5, 0.5)
			-- (A car is wide: it has the tile's width.)
			im.Size = if perk.key == "car" then UDim2.fromOffset(tw - 8, side) else UDim2.fromScale(1, 1)
		end
		if perk.mark then
			local mark = Make.text(art, "Mark", perk.mark, Theme.type.numberBig, if perk.image then Color3.new(1, 1, 1) else gold)
			mark.TextSize = math.floor(tileH * (if perk.image then 0.34 else 0.42))
			mark.AnchorPoint = Vector2.new(0.5, 0.5)
			mark.Position = UDim2.fromScale(0.5, 0.5)
			mark.Size = UDim2.fromOffset(tw, side)
			mark.TextXAlignment = Enum.TextXAlignment.Center
			mark.TextTruncate = Enum.TextTruncate.None
			mark.ZIndex = 3
			Make.stroke(mark, Theme.color.ground, 2, 0.2).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		end
		local name = Make.text(inside, "Name", perk.short, Theme.type.label)
		name.TextSize = nameSize
		name.AnchorPoint = Vector2.new(0.5, 0.5)
		name.Position = UDim2.fromScale(0.5, TILE.nameY)
		name.TextTruncate = Enum.TextTruncate.None
		name.Size = UDim2.new(1, -4, 0, math.floor(tileH * 0.24))
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.ZIndex = 3
		local band = Shine.sheenOn(inside, Theme.radius.md, ONLY.strength)
		tiles[perk.key] = { perk = perk, edge = edge, inside = inside, scale = scale, glow = glow, band = band, lit = false }
		b.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				Motion.press(press, true)
			end
		end)
		b.InputEnded:Connect(function()
			Motion.press(press, false)
		end)
		b.Activated:Connect(function()
			model.tap(perk.key)
		end)
	end

	local buy = Button.new(panel, {
		text = "",
		kind = "primary",
		width = inner,
		height = m.buyH - lift,
		style = { font = Theme.type.button.font, size = math.floor(m.buyH * 0.5) },
		straight = true,
		raised = true,
		sound = "",
		onActivated = model.act,
	})
	buy.root.Name = "Buy"
	buy.root.Position = UDim2.fromOffset(m.pad, ph - m.pad - m.buyH + lift)
	Shine.run(Shine.sheenOn(buy.root, Theme.radius.md, ONLY.strength), ONLY.run)

	------------------------------------------------------------------
	-- Under the car: the thing shown, and the car's own buttons.
	------------------------------------------------------------------
	local floor = Make.frame(root, "Floor")
	floor.ZIndex = 3
	floor.Size = UDim2.fromOffset(px, H)
	local fw = px - mg - m.gap
	local rowY = foot - m.rowH
	local bw = math.min(m.rowW, math.floor((fw - 2 * m.gap) / 3))
	local function small(name: string, at: number, kind: Button.Kind, tone: Theme.Raised?, on: (() -> ())?, hold: ((boolean) -> ())?): Button.Button
		local b = Button.new(floor, {
			text = name,
			kind = kind,
			width = bw,
			height = m.rowH - lift,
			style = { font = Theme.type.button.font, size = math.floor(m.rowH * m.rowWord) },
			straight = true,
			raised = true,
			tone = tone,
			onActivated = on,
			onHold = hold,
		})
		b.root.Name = name
		b.root.Position = UDim2.fromOffset(mg + (at - 1) * (bw + m.gap), rowY + lift)
		return b
	end
	small("REV", 1, "block", Theme.raised.block, nil, model.rev)
	local flip = small("BEFORE", 2, "block", Theme.raised.block, model.flip)
	local test = small("TEST DRIVE", 3, "light", nil, model.test)

	local words = Make.frame(floor, "Words")
	words.AnchorPoint = Vector2.new(0, 1)
	words.Position = UDim2.fromOffset(mg, rowY - m.gap)
	words.Size = UDim2.fromOffset(fw, m.name + m.under + 4)
	local wordScale = Make.scale(words)
	local title = Make.text(words, "Name", "", Theme.type.hero)
	title.Size = UDim2.fromOffset(fw, m.name)
	title.TextScaled = true
	title.TextYAlignment = Enum.TextYAlignment.Bottom
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = m.name
	cap.Parent = title
	local under = Make.text(words, "Under", "", Theme.type.title, gold)
	under.TextSize = m.under
	under.Position = UDim2.fromOffset(2, m.name + 2)
	under.Size = UDim2.fromOffset(fw, m.under + 2)

	local stopCount: (() -> ())? = nil
	local function show(key: string)
		local t = tiles[key]
		if not t then
			return
		end
		showing = key
		paintTiles()
		local stop = stopCount
		if stop then
			stop()
			stopCount = nil
		end
		local perk = t.perk
		under.Text = perk.under or ""
		local count = perk.count
		if count then
			stopCount = Motion.count(0, count.to, function(n: number)
				if title.Parent then
					title.Text = count.say(n)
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

	-- A tile filled: its picture pops, a light crosses it once; what only
	-- the pack has keeps the light coming.
	local function light(key: string, quiet: boolean?)
		local t = tiles[key]
		if not t or t.lit then
			return
		end
		t.lit = true
		t.inside.Visible = true
		if not quiet and not Motion.calm() then
			t.scale.Scale = POP
			Motion.play(t.scale, Theme.motion.pop, { Scale = 1 })
		end
		local band = t.band
		if band then
			if t.perk.only then
				Shine.run(band, ONLY.run)
			elseif not quiet and not Motion.calm() then
				Motion.play(band, { seconds = 0.7, style = Enum.EasingStyle.Sine, dir = Enum.EasingDirection.InOut }, { Offset = Vector2.new(1, 0) })
			end
		end
		local glow = t.glow
		if glow then
			Shine.sway(glow, Theme.tierBreatheSeconds, { ImageTransparency = ONLY.glow + 0.25 })
		end
		paintTiles()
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
		-- The car in the middle of the room left of the panel.
		offset = (px / 2 - W / 2) / W,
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
			root:Destroy()
		end,
	}
end

return PackShow
