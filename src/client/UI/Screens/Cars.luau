--!strict
-- The car menu in the "Sunset hajwala" theme, built to the owner's pick of
-- 2026-11-12 (concept cars_C, assets/generated/ui/picks: "i belive i chose
-- this one"; before it this drew layout B of their three mockups). From
-- Theme, Chrome and UI/Components only.
--
--   top     level with Roblox's own buttons, where the top row was (it is
--           gone while the menu is up: TopBar.ALONE): the title's block,
--           ‹ CARS سيارات, which is the way back, and the cash in the corner
--           ("have the coins thing stay at the top all the time ... move the
--           entire thing up and get rid of this row")
--   hero    one wide picture, a turntable in a dusk desert, with the car
--           picked standing on it; over it the car's name, its drive, the
--           star and what it is to you (IN USE, OWNED, its price);
--           CUSTOMIZE, a light block, on one side and the one big action
--           (RESPAWN, DRIVE THIS, BUY 45,000) on the other; the filters
--           (ALL RWD FWD AWD ★) as slanted tabs along its foot
--   strip   every car in a row that scrolls sideways: its name, a tick when
--           it is yours, its photo, its price or IN USE; the picked one
--           outlined in gold with a gold bar under it
--
-- The concept draws the cash inside the hero and a × in the far corner; the
-- cash stands in the screen's corner here as on every screen, and the title
-- is the way back as the store's is (Chrome).
--
-- A layout in the sense of Garage/Looks/Types, fed by Menu and the CARS
-- page (Menu/Cars), which draws the car's photo into `stage`. Mirrored in a
-- right-to-left language, but for the top, which keeps to Roblox's buttons.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local CarCard = require(Components:WaitForChild("CarCard"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local Cars = {}

-- Measured off the concept (cars_C, 1584 x 672: its hero 1500 x 362, a card
-- 250 x 170), as shares, so a phone and a PC keep its proportions.
local K = {
	-- The cards' height, of the room under the top (170 of 577).
	strip = 170 / 577,
	cardAspect = 250 / 170,
	-- Of the hero's height:
	name = 60 / 362, -- the car's name
	chip = 44 / 362, -- the drive and state chips
	actionH = 70 / 362,
	actionY = 227 / 362, -- the actions' top
	filterH = 45 / 362,
	-- Of the hero's width:
	actionW = 266 / 1500,
	filterW = 127 / 1500,
	padX = 28 / 1500,
	-- The car: its box's width, and how far up the hero its top may reach.
	carW = 0.52,
	carTop = 0.03,
	-- The stage picture (Make.art.carStage): the middle of the band shown
	-- when the hero is wider than it, and the line the car's wheels stand
	-- on, as shares of the picture's height. Set so the turntable sits low
	-- in the hero with its near rim at the foot, as the concept's does, and
	-- the car's wheels just clear the filters (seen at 724 x 354: with the
	-- band lower, 0.52, the car stood a fifth smaller than the concept's).
	stageMid = 0.44,
	stageGround = 0.71,
}
type Metrics = {
	margin: number,
	top: number, -- above the hero, under Roblox's row
	gap: number, -- hero to strip
	foot: number, -- under the strip
	radius: number,
	cardMin: number,
	cardMax: number,
	cardGap: number,
	-- The smallest an action and a filter may be: a finger's target on a
	-- phone (the concept's filters are 29 px there; the top row's own tabs,
	-- which the owner settled at 40 on 2026-10-14, are the floor).
	actionMin: number,
	filterMin: number,
	starW: number,
}
local PHONE: Metrics = {
	margin = 12,
	top = 6,
	gap = 8,
	foot = 6,
	radius = 18,
	cardMin = 100,
	cardMax = 136,
	cardGap = 8,
	actionMin = 46,
	filterMin = 40,
	starW = 44,
}
local PC: Metrics = {
	margin = 28,
	top = 8,
	gap = 12,
	foot = 14,
	radius = 22,
	cardMin = 130,
	cardMax = 190,
	cardGap = 12,
	actionMin = 52,
	filterMin = 36,
	starW = 40,
}
-- Round a card in the strip: room for its outline, and under it for the
-- picked one's gold bar.
local CARD_INSET = 3
local MARK_ROOM = 9

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()

	local root = Make.frame(gui, "Cars")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s
	local innerW = room.X - 2 * m.margin
	local function X(x: number, w: number): number
		return if rtl then innerW - x - w else x
	end

	----------------------------------------------------------------
	-- The top: the title and the cash, level with Roblox's buttons.
	----------------------------------------------------------------
	local rowH = Chrome.rowHeight(touch)
	local bodyY = m.top
	local rowX = ctx.rowX
	local onRow = false
	local middle = m.top + math.floor(rowH / 2)
	local titleX = m.margin
	local up = Chrome.rowMiddle(gui, s)
	if up and rowX then
		-- Beside Roblox's buttons, which keep to the left in every language.
		onRow = true
		middle = up
		titleX = math.max(rowX / s, 0)
	else
		-- No top bar over this gui: a row of the screen's own.
		bodyY = m.top + rowH + m.gap
	end
	local title = Chrome.title(root, {
		key = "cars.title",
		height = rowH,
		rtl = rtl and not onRow,
		onBack = function()
			if not ctx.busy() then
				ctx.act.leave()
			end
		end,
	})
	local titleRight = rtl and not onRow
	title.AnchorPoint = Vector2.new(if titleRight then 1 else 0, 0.5)
	title.Position = UDim2.fromOffset(if titleRight then room.X - titleX else titleX, middle)
	local cash = Chrome.cash(root, touch, rtl and not onRow, room.X, middle)

	----------------------------------------------------------------
	-- The hero: the stage, the car on it, and what is said over it.
	----------------------------------------------------------------
	local cardH = math.clamp(math.floor((room.Y - bodyY) * K.strip), m.cardMin, m.cardMax)
	local cardW = math.floor(cardH * K.cardAspect)
	local stripH = cardH + 2 * CARD_INSET + MARK_ROOM
	local stripY = room.Y - m.foot - stripH
	local heroH = stripY - m.gap - bodyY
	local hero = Make.image(root, "Hero", Make.art.carStage)
	hero.BackgroundColor3 = Theme.color.block
	hero.BackgroundTransparency = 0
	hero.Position = UDim2.fromOffset(m.margin, bodyY)
	hero.Size = UDim2.fromOffset(innerW, heroH)
	Make.corner(hero, m.radius)
	Make.solid(hero)
	-- The band of the picture the hero's shape shows.
	local art = Make.art.carStageSize
	local aspect = innerW / heroH
	local bandW, bandH = art.X, art.X / aspect
	if bandH > art.Y then
		bandW, bandH = art.Y * aspect, art.Y
	end
	local bandY = math.clamp(art.Y * K.stageMid - bandH / 2, 0, art.Y - bandH)
	hero.ScaleType = Enum.ScaleType.Stretch
	hero.ImageRectOffset = Vector2.new((art.X - bandW) / 2, bandY)
	hero.ImageRectSize = Vector2.new(bandW, bandH)

	local function px(share: number): number
		return math.floor(heroH * share + 0.5)
	end
	local padX = math.max(14, math.floor(innerW * K.padX))
	local padY = math.max(8, px(0.035))

	-- The car, its wheels on the turntable.
	local ground = math.floor((art.Y * K.stageGround - bandY) / bandH * heroH)
	local carH = ground - px(K.carTop)
	local carW = math.floor(innerW * K.carW)
	local shadow = Make.image(hero, "Shadow", Make.art.spot, Color3.new(0, 0, 0), 0.5)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.new(0.5, 0, 0, ground - px(0.03))
	shadow.Size = UDim2.fromOffset(math.floor(carH * 1.9), px(0.2))
	local stage = Make.frame(hero, "Stage")
	stage.AnchorPoint = Vector2.new(0.5, 1)
	stage.Position = UDim2.new(0.5, 0, 0, ground)
	stage.Size = UDim2.fromOffset(carW, carH)

	local nameS = math.clamp(px(K.name), 30, 60)
	local name = Make.text(hero, "Name", "", Theme.type.hero)
	name.TextSize = nameS
	name.Position = UDim2.fromOffset(X(padX, math.floor(innerW * 0.45)), padY)
	name.Size = UDim2.fromOffset(math.floor(innerW * 0.45), nameS + 4)
	name.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	name.ZIndex = 2

	-- A chip: a slanted block as wide as what it says.
	local chipH = math.clamp(px(K.chip), 26, 40)
	local function chip(parent: Instance, chipName: string): (Frame, ImageLabel, TextLabel, ImageLabel)
		local c = Make.frame(parent, chipName)
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, chipH)
		local back = Make.slant(c, "Back", chipH, Theme.color.block, 0)
		back.Size = UDim2.fromScale(1, 1)
		local row = Make.frame(c, "Row")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, chipH)
		local lean = Make.lean(chipH)
		Make.pad(row, 0, lean + 7, 0, lean + 5)
		Make.list(row, false, 5)
		local coin = Make.image(row, "Coin", Make.art.coin)
		coin.LayoutOrder = 1
		coin.Size = UDim2.fromOffset(math.floor(chipH * 0.62), math.floor(chipH * 0.62))
		coin.Visible = false
		local text = Make.text(row, "Text", "", Theme.type.label)
		text.LayoutOrder = 2
		text.TextSize = math.floor(chipH * 0.62)
		text.AutomaticSize = Enum.AutomaticSize.X
		text.Size = UDim2.fromOffset(0, chipH)
		text.TextTruncate = Enum.TextTruncate.None
		return c, back, text, coin
	end
	local chipsW = math.floor(innerW * 0.45)
	local chips = Make.frame(hero, "Chips")
	chips.Position = UDim2.fromOffset(X(padX - 2, chipsW), padY + nameS + 6)
	chips.Size = UDim2.fromOffset(chipsW, chipH)
	chips.ZIndex = 2
	Make.list(chips, false, 2, rtl)
	local drive, _, driveText = chip(chips, "Drive")
	drive.LayoutOrder = if rtl then 3 else 1
	local star = Instance.new("TextButton")
	star.Name = "Star"
	star.LayoutOrder = 2
	star.AutoButtonColor = false
	star.BackgroundTransparency = 1
	star.Text = "☆"
	star.FontFace = Theme.type.title.font
	star.TextSize = math.floor(chipH * 0.95)
	star.Size = UDim2.fromOffset(m.starW, math.max(chipH, m.starW))
	star.Parent = chips
	star.Activated:Connect(function()
		local f = ctx.act.star
		if f and not ctx.busy() then
			f()
		end
	end)
	Hover.watch(star, function(over: boolean)
		star.TextTransparency = if over then 0 else 0.1
	end)
	local state, stateBack, stateText, stateCoin = chip(chips, "State")
	state.LayoutOrder = if rtl then 1 else 3

	-- The filters along the hero's foot, and the actions over them.
	local filterH = math.clamp(px(K.filterH), m.filterMin, 52)
	local filterW = math.clamp(math.floor(innerW * K.filterW), 62, 120)
	local filterNest = Make.lean(filterH) - 3
	local filters = TabBar.new(hero, {
		vertical = false,
		slant = true,
		width = filterW,
		height = filterH,
		gap = -filterNest,
		style = { font = Theme.type.label.font, size = math.floor(filterH * 0.46) },
		rtl = rtl,
		onPick = function(id: string)
			if not ctx.busy() then
				ctx.act.view(id)
			end
		end,
	})
	filters.root.Name = "Filters"
	filters.root.ZIndex = 2
	local filterTabs: { TabBar.Tab } = {}
	for _, d in ctx.views() do
		table.insert(filterTabs, { id = d.id, label = if d.star then "★" else Loc.t("cars.filter." .. d.id, nil, d.label) })
	end
	filters.set(filterTabs)
	local filtersW = filters.root.Size.X.Offset
	filters.root.Position = UDim2.fromOffset(X(innerW - padX - filtersW, filtersW), heroH - filterH)

	local actionH = math.clamp(px(K.actionH), m.actionMin, 76)
	local actionW = math.clamp(math.floor(innerW * K.actionW), 176, 290)
	local actionY = math.min(px(K.actionY), heroH - filterH - 6 - actionH)
	local actionStyle: Theme.TextStyle = { font = Theme.type.button.font, size = math.floor(actionH * 0.44) }
	local custom: Button.Button? = nil
	local go = ctx.act.customize
	if go then
		local b = Button.new(hero, {
			text = Loc.t("cars.customize"),
			kind = "light",
			width = actionW,
			height = actionH,
			style = actionStyle,
			onActivated = function()
				if not ctx.busy() then
					go()
				end
			end,
		})
		b.root.Name = "Customize"
		b.root.ZIndex = 2
		b.root.Position = UDim2.fromOffset(X(padX - 4, actionW), actionY)
		custom = b
	end
	local action = Button.new(hero, {
		text = "",
		kind = "primary",
		width = actionW,
		height = actionH,
		style = actionStyle,
		sound = "",
		onActivated = function()
			if not ctx.busy() then
				ctx.act.action()
			end
		end,
	})
	action.root.Name = "Action"
	action.root.ZIndex = 2
	action.root.Position = UDim2.fromOffset(X(innerW - padX + 4 - actionW, actionW), actionY)

	----------------------------------------------------------------
	-- The strip: every car, in a row.
	----------------------------------------------------------------
	local strip = Instance.new("ScrollingFrame")
	strip.Name = "Strip"
	strip.BackgroundTransparency = 1
	strip.BorderSizePixel = 0
	strip.Position = UDim2.fromOffset(m.margin, stripY)
	strip.Size = UDim2.fromOffset(innerW, stripH)
	strip.ScrollingDirection = Enum.ScrollingDirection.X
	strip.AutomaticCanvasSize = Enum.AutomaticSize.X
	strip.CanvasSize = UDim2.new()
	-- No bar: the picked card's gold bar is the strip's only line (at 0 thick
	-- a hairline still drew under the cards, seen 2026-11-12).
	strip.ScrollBarThickness = 0
	strip.ScrollBarImageTransparency = 1
	Make.solid(strip)
	strip.Parent = root
	local cards = Make.frame(strip, "Cards")
	cards.AutomaticSize = Enum.AutomaticSize.X
	cards.Size = UDim2.fromOffset(0, stripH)
	Make.list(cards, false, m.cardGap, rtl).VerticalAlignment = Enum.VerticalAlignment.Top
	Make.pad(cards, CARD_INSET, CARD_INSET, 0, CARD_INSET)
	local note = Make.text(root, "Note", "", Theme.type.body, Theme.color.textDim)
	note.Position = UDim2.fromOffset(m.margin, stripY + math.floor(cardH / 2) - 10)
	note.Size = UDim2.fromOffset(innerW, 20)
	note.TextXAlignment = Enum.TextXAlignment.Center

	----------------------------------------------------------------
	-- Filling and painting.
	----------------------------------------------------------------
	type Shown = { entry: Types.Entry, card: CarCard.Card }
	local shown: { Shown } = {}
	local byKey: { [string]: Shown } = {}
	local ring: string? = nil
	-- The picked car last brought into sight, so a repaint does not pull the
	-- strip back from where a finger left it.
	local sighted: string? = nil

	local function fill()
		for _, c in cards:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		table.clear(shown)
		table.clear(byKey)
		ring = nil
		sighted = nil
		strip.CanvasPosition = Vector2.zero
		for i, e in ctx.entries() do
			local card = CarCard.new(cards, {
				width = cardW,
				height = cardH,
				name = e.name,
				image = e.image,
				rtl = rtl,
			})
			card.root.Name = "Item_" .. e.key
			card.root.LayoutOrder = i
			local item: Shown = { entry = e, card = card }
			table.insert(shown, item)
			byKey[e.key] = item
			ctx.tap(card.root, strip, function()
				ctx.act.entry(e)
			end, card.press)
		end
	end

	-- Scrolls the strip until the card is in sight.
	local function reveal(item: Shown, instant: boolean?)
		local c = item.card.root
		local at = c.AbsolutePosition.X - strip.AbsolutePosition.X + strip.CanvasPosition.X
		local w = c.AbsoluteSize.X
		local win = strip.AbsoluteSize.X
		local pos = strip.CanvasPosition.X
		local to: number? = nil
		if at < pos then
			to = math.max(at - 8 * s, 0)
		elseif at + w > pos + win then
			to = at + w - win + 8 * s
		end
		if to then
			if instant then
				strip.CanvasPosition = Vector2.new(to, 0)
			else
				Motion.play(strip, Theme.motion.panel, { CanvasPosition = Vector2.new(to, 0) })
			end
		end
	end

	local function refresh()
		filters.pick(ctx.view())
		local n = ctx.note()
		note.Text = n or ""
		note.Visible = n ~= nil
		local chosen: Shown? = nil
		for _, item in shown do
			local st = ctx.stateOf(item.entry)
			local kind: CarCard.WordKind = "none"
			if st.kind == "price" then
				kind = "price"
			elseif st.kind == "note" then
				kind = "use"
			end
			item.card.set({
				picked = st.chosen,
				word = if kind == "none" then "" else st.word,
				wordKind = kind,
				owned = st.kind ~= "price",
				starred = st.starred,
			})
			if st.chosen then
				chosen = item
			end
		end
		if chosen and sighted ~= chosen.entry.key then
			-- Once the row has laid out: the car you are in may be past the
			-- strip's end.
			local item = chosen
			local first = sighted == nil
			sighted = item.entry.key
			task.defer(function()
				if byKey[item.entry.key] == item then
					reveal(item, first)
				end
			end)
		end

		local carName = ctx.carName()
		local has = carName ~= ""
		name.Text = string.upper(carName)
		chips.Visible = has
		local d = ctx.carDrive()
		drive.Visible = d ~= ""
		driveText.Text = d
		local starred = if ctx.starred then ctx.starred() else nil
		star.Visible = starred ~= nil
		star.Text = if starred then "★" else "☆"
		star.TextColor3 = if starred then Theme.color.gold else Theme.color.text

		local f = ctx.foot()
		local a = f.action
		action.root.Visible = a ~= "none"
		if a == "buy" then
			action.setEnabled(true)
			action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
			-- Its price, with the coin, on a dark chip.
			state.Visible = true
			stateBack.ImageColor3 = Theme.color.block
			stateCoin.Visible = true
			stateText.Text = Make.money(f.price)
			stateText.TextColor3 = Theme.color.gold
		else
			action.setEnabled(a == "drive")
			action.setText(f.label or Loc.t("action.drive"))
			-- Yours: IN USE on a light chip for the one you are in, OWNED
			-- with its tick on a dark one.
			local info = if ctx.info then ctx.info() else nil
			local owned = info ~= nil and string.sub(info, 1, 3) == "✓"
			state.Visible = info ~= nil
			stateCoin.Visible = false
			stateText.Text = info or ""
			stateBack.ImageColor3 = if owned then Theme.color.block else Theme.color.text
			stateText.TextColor3 = if owned then Theme.color.owned else Theme.color.ink
		end
		local c = custom
		if c then
			c.root.Visible = has
		end
	end

	local function intro(switch: boolean)
		if switch then
			Motion.arrive(strip, Vector2.new(0, Theme.slide * 0.5))
			return
		end
		Motion.arrive(title, Vector2.new(0, -Theme.slide))
		Motion.arrive(hero, Vector2.new(0, -Theme.slide * 0.5))
		Motion.arrive(strip, Vector2.new(0, Theme.slide))
	end

	local function outro(): number
		if Motion.calm() then
			return 0
		end
		local group = Instance.new("CanvasGroup")
		group.Name = "Going"
		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.Size = UDim2.fromScale(1, 1)
		group.Parent = gui
		root.Parent = group
		Motion.play(group, Theme.motion.fade, { GroupTransparency = 1 })
		return Theme.motion.fade.seconds
	end

	return {
		root = root,
		stage = stage,
		scale = s,
		barFoot = bodyY + 8,
		setCash = cash.set,
		fill = fill,
		refresh = refresh,
		pop = function(key: string)
			local item = byKey[key]
			if item then
				item.card.pop()
			end
		end,
		-- One row: a PC's left and right arrows walk it.
		cols = function(): number
			return math.max(#shown, 1)
		end,
		focus = function(key: string?, quiet: boolean?)
			local old = if ring then byKey[ring] else nil
			if old then
				old.card.focus(false)
			end
			ring = nil
			local item = if key then byKey[key] else nil
			if item then
				if not quiet then
					ring = key
					item.card.focus(true)
				end
				reveal(item)
			end
		end,
		destroy = function()
			local p = root.Parent
			root:Destroy()
			if p and p:IsA("CanvasGroup") then
				p:Destroy()
			end
		end,
		intro = intro,
		outro = outro,
	}
end

Cars.layout = {
	id = "cars",
	name = "CARS",
	build = build,
} :: Types.Layout

return Cars
