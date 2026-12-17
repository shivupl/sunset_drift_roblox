--!strict
-- The store's screen in the "Sunset hajwala" theme (docs/ui-direction.md),
-- from Theme and UI/Components only. Laid out as the store references are,
-- not as the garage (the owner, 2026-11-11: "use the refference images for
-- store, garage obviously has car as hero but store? no need"). The frame
-- is the owner's pick of 2026-11-12 (concept store_passes_A: "specifically
-- make this uniform for all store tabs"), the same on every tab:
--
--   header  a slanted block, ‹ STORE المتجر, joined to the tabs (TODAY
--           PLATES CASE PASSES), each a slanted block, the picked one light.
--           It stands in the top row, beside Roblox's own buttons and up to
--           the cash, as the car menu's title does (the owner's picks of
--           2026-11-12, store_today_polish_G and store_today_push_H, both
--           draw it there: the panel under it takes the height that frees).
--           Where a gui has no top row over it, block and tabs sit over the
--           panel, exactly as wide as it. The cash alone top right: the top
--           row is gone while the store is up (TopBar.ALONE), so the STORE
--           block is the way back (the ‹ is ours; the concepts show no way
--           out).
--   panel   one dusk panel under them, holding
--   body    the page's content: TODAY's shelf and PASSES' cards fill it;
--           PLATES and CASE keep a feature panel on the left (the plate big,
--           the case and its week) with their cards beside it
--   foot    what is picked (its name, chip, a line such as its clock, the
--           wishlist star) and, on the right, a second button (TRY ON) and
--           the one big action (BUY, OPEN)
--
-- It is a layout in the sense of Garage/Looks/Types: Menu owns every choice
-- and the talk with the server (through the store's pages) and hands them
-- here through `ctx`; this draws them and hands taps back. Mirrored in a
-- right-to-left language.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Fade = require(UI:WaitForChild("Fade"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local Panel = require(Components:WaitForChild("Panel"))
local ItemCard = require(Components:WaitForChild("ItemCard"))
local TabBar = require(Components:WaitForChild("TabBar"))
local Chrome = require(UI:WaitForChild("Chrome"))
local RevealPlayer = require(Components:WaitForChild("RevealPlayer"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local TopBar = require(Client:WaitForChild("TopBar"))
local CaseFlight = require(UI:WaitForChild("CaseFlight"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local Store = {}

-- The store as one strip (the owner, 2026-11-13: "for the store have one
-- continuous kind of thing where it has the tabs up top but you can also
-- scroll right for other pages (passes, plates etc)"; idea images
-- assets/generated/ui/screens/store_flow, B and E). Every page of the store
-- stands side by side on one sideways track, the game behind them all; a
-- finger slides the track a page at a time, the tabs still jump to a page
-- and follow the one in view, and the next page's edge shows at the
-- screen's side. It is one of the looks the owner is choosing between, by
-- the LocalPlayer attribute TODAY's LAYOUT chip walks (Menu/Today):
-- "strip" draws this; "polish", "push" and "open" the store a page at a
-- time. Unset, or "stage", is the strip too: the owner's pick of 2026-11-18
-- ("i like this concept [TODAY on the strip] a lot"), with TODAY drawn as
-- its "stage" (UI/Screens/StoreShelf).
local FLOW_ATTRIBUTE = "StoreToday"
local PAGED: { [string]: boolean } = { polish = true, push = true, open = true }
function Store.strip(): boolean
	local look = Players.LocalPlayer:GetAttribute(FLOW_ATTRIBUTE)
	return not (type(look) == "string" and PAGED[look])
end
-- `dim`, `blur`: the game behind every page of the strip (Menu's dim and
-- blur; one measure, since the pages share the screen: a page at a time
-- each has its own). `gap`: between two pages. `seconds`: a page sliding
-- into view. `glass`: how see-through a page's panel is (a page at a time
-- it is all but solid; here the road shows in it, as the idea images draw).
-- `veil`: the dusk laid over a page that is not the one in view (its
-- transparency), so the edges showing at the screen's sides read as waiting
-- and the screen keeps one orange action (seen without it 2026-11-13: CASE's
-- OPEN beside PASSES' BUY).
Store.STRIP = { dim = 0.7, blur = 10, gap = 14, seconds = 0.32, glass = 0.2, veil = 0.45 }
-- Whether the pages beside the one in view show at the screen's sides while
-- it rests. Off since 2026-11-19 (the owner, of PLATES' edge beside TODAY:
-- "find a way to make this more seemless (the next page) instead of sticking
-- out like that and taking up page"): a neighbour shows only while the rail
-- is dragged or slides, so it comes in from the screen's edge and the page in
-- view has the screen to itself. true brings the edges back (with `veil`).
Store.STRIP.peek = false
-- A page's size, its header's with it (the owner, 2026-12-08: "reduce the
-- store page size overall", "just keep the exact same layout but make it
-- smaller", then, of five sizes: "vary 1 attached is a good size").
-- A PC's was 1, its tabs across the whole top row (the owner, 2026-12-17, of
-- the store and Settings on a PC: "dont make them so big or take up the whole
-- screen"): now a PC's page is a phone's, smaller in the middle of the room
-- with its tabs on it. `pc` is the knob for its size.
Store.PAGE = { phone = 0.76, pc = 0.72 }
-- BACK and the tabs stand on the page, as wide as it ("keep the
-- buttons with the menu as well"), and the two are one piece in the middle of
-- the room under the top bar ("moved down a little kind of centered below the
-- bar"). `drawn`: the page size the header and the pages' words were drawn
-- for, so what they are scaled from; `gap`: between the two at that size,
-- reference pixels; `up`: how far above the middle they stand, reference
-- pixels (the owner set it by hand, 2026-12-09: "go with 19 for the height";
-- a PC's room is tall enough to stand in its middle).
local JOIN = { drawn = 0.86, gap = 2, up = { phone = 19, pc = 0 } }
-- A finger's drag on the strip, real pixels but for the last two. `claim`:
-- how far before the drag is taken for a sideways one (or given up as an
-- up-and-down one, a page's own cards scrolling); `lean`: how many times
-- farther across than up it must have gone by then; `pull`: the share of a
-- page's width the rail must be dragged to go to the next page; `give`: how
-- much of the drag the rail follows past its first or last page.
local SWIPE = { claim = 10, lean = 1.5, pull = 0.14, give = 0.3 }

-- The header's blocks and the panel: a step darker and more solid than a
-- card (the concept's panel is near black-violet, its cards lighter on it).
local BLOCK = Theme.color.block
local BLOCK_ALPHA = Theme.alpha.block

-- The frame, measured off the concept (store_passes_A, 1584 x 672, its
-- panel 1011 wide) as shares of the frame's width, so a phone and a PC keep
-- its proportions.
-- The grid fits its cards to whole rows (`fill`): a card is never squatter
-- than this share of its own height, nor stretched past this.
local ROW_MIN = 0.72
local ROW_MAX = 1.3

local FRAME = {
	header = 77 / 1011, -- the header blocks' height
	gap = 10 / 1011, -- header to panel
	pad = 28 / 1011, -- inside the panel
	-- The panel's height, the concept's 485 of 1011: never taller.
	tall = 485 / 1011,
	-- From the header's top to the screen's foot (header, gap, panel, the
	-- margin under it: 599 of 1011): the frame is as wide as lets all of
	-- that fit the screen's height.
	stack = 599 / 1011,
	foot = 27 / 1011, -- under the panel
}
-- The header in the top row: what it keeps clear at its far end for the
-- cash (the chip with eight digits, its margin and a gap: reference pixels),
-- the tabs' words as a share of the row's height, and a capital's width as a
-- share of its size, for a size that fits the longest tab.
local ROW = {
	cash = { phone = 186, pc = 230 },
	tab = 0.46,
	em = 0.54,
	-- Between tabs that stand apart, px (the top row's "colours" look).
	apart = 4,
	-- From the page's name to the tabs, where they share the row (a PC).
	afterName = 16,
	-- The page's own margin under the row, and round a page that fills the
	-- screen (TODAY).
	top = { phone = 10, pc = 14 },
}
type Metrics = {
	margin: number,
	-- The most of the screen's width the frame may take. It is sized to
	-- fill the height as the concept's does (0.64 of the width of a screen
	-- 2.36 to 1; a phone here is nearer 2.1 to 1, so about 0.8 of it).
	frameMax: number,
	foot: number, -- the action's height, and the foot's
	actionW: number,
	secondW: number,
	featureShare: number, -- the feature panel's share of the body's width
	subH: number,
	subW: number,
	cardH: number,
	cardW: number,
	gap: number,
}
local PHONE: Metrics = {
	margin = 10,
	frameMax = 0.92,
	foot = 44,
	actionW = 230,
	secondW = 104,
	featureShare = 0.3,
	subH = 28,
	subW = 92,
	cardH = 104,
	cardW = 112,
	gap = 8,
}
local PC: Metrics = {
	margin = 24,
	frameMax = 0.82,
	foot = 58,
	actionW = 300,
	secondW = 150,
	featureShare = 0.32,
	subH = 34,
	subW = 132,
	cardH = 168,
	cardW = 168,
	gap = 12,
}
-- A banner's card (a plate) is this much wider than a square one.
local WIDE = 1.5

-- The Color test button's right edge from the room's right, in the top row:
-- where Settings' VARY sits (SettingsDeck VARY_RIGHT), clear of the cash.
local COLOR_RIGHT = 186

-- Where the store stands in a room (reference pixels): kept apart from the
-- build so another screen can be sized and placed as it is. `frameW` x `panelH` is the page as
-- drawn, at `frameX`, `panelY`; `page` its size on screen (PAGE). `joined`:
-- a phone's, BACK and the tabs on the page (JOIN), the header drawn
-- `headW` wide and scaled by `headK`, both centred on `x`, the header's
-- middle at `headY` and the page's at `pageY`.
export type Place = {
	y0: number,
	onRow: boolean,
	rowMiddle: number?,
	frameW: number,
	frameX: number,
	headerH: number,
	panelY: number,
	panelH: number,
	page: number,
	joined: boolean,
	headW: number,
	headK: number,
	x: number,
	headY: number,
	pageY: number,
}
function Store.place(gui: ScreenGui, ctx: Types.Ctx, s: number, room: Vector2): Place
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	-- Under the top row, which stays up over the menu.
	local topRef = math.ceil((ctx.topPx or 0) / s)
	local y0 = m.margin + topRef
	-- The header in the top row, when this gui has one over it.
	local rowMiddle = Chrome.rowMiddle(gui, s)
	local onRow = rowMiddle ~= nil and ctx.rowX ~= nil
	-- The frame: a column in the middle of the screen, one panel, and the
	-- header's blocks along its top unless they are in the top row.
	local stack = if onRow then FRAME.tall + FRAME.foot else FRAME.stack
	local frameW = math.min(math.floor(room.X * m.frameMax), math.floor((room.Y - y0) / stack))
	local frameX = math.floor((room.X - frameW) / 2)
	local headerH = if onRow then Chrome.rowHeight(touch) else math.floor(frameW * FRAME.header + 0.5)
	local panelY = if onRow then y0 else y0 + headerH + math.floor(frameW * FRAME.gap + 0.5)
	local panelH = math.min(room.Y - math.floor(frameW * FRAME.foot) - panelY, math.floor(frameW * FRAME.tall))
	local page = if touch then Store.PAGE.phone else Store.PAGE.pc
	-- The header and the page are one piece in the middle of the room, `up`
	-- above it.
	local joined = rowMiddle ~= nil
	local k = page / JOIN.drawn
	local headH, gap, pageH = headerH * k, JOIN.gap * k, panelH * page
	local top = math.max(math.floor((room.Y - headH - gap - pageH) / 2) - (if touch then JOIN.up.phone else JOIN.up.pc), 0)
	return {
		y0 = y0,
		onRow = onRow,
		rowMiddle = rowMiddle,
		frameW = frameW,
		frameX = frameX,
		headerH = headerH,
		panelY = panelY,
		panelH = panelH,
		page = page,
		joined = joined,
		headW = math.floor(frameW * JOIN.drawn),
		headK = k,
		x = frameX + math.floor(frameW / 2),
		headY = math.floor(top + headH / 2),
		pageY = math.floor(top + headH + gap + pageH / 2),
	}
end

-- The store's lines a phone's other screens line up with (`at` joined):
-- the top of its tabs, the foot of its page and the tabs' height, reference
-- pixels.
function Store.tabsTop(at: Place): number
	return at.headY - at.headerH * at.headK / 2
end
function Store.backLine(at: Place): (number, number)
	return at.pageY + at.panelH * at.page / 2, at.headerH * at.headK
end

-- BACK's line as the store last drew it (its page's foot and BACK's height,
-- reference pixels; nil where the store has no such page), for a screen
-- that stands outside the menu and puts its BACK on the same spot: the
-- daily case's opening (UI/Screens/CaseTop), reached from TODAY. `screen`
-- is the size it was drawn for.
export type Lines = { screen: Vector2, touch: boolean, foot: number?, height: number? }
Store.lines = nil :: Lines?

local function tierOf(e: Types.Entry): string?
	if e.tier then
		return e.tier
	end
	if e.slot == nil or e.slot == "plate" then
		return nil
	end
	return RevealPlayer.tierOf(e.key)
end

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local m = if touch then PHONE else PC
	local s, room = Theme.fit(touch, ctx.screen)
	local rtl = Loc.rtl()

	local root = Make.frame(gui, "Store")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	local fr = Store.place(gui, ctx, s, room)
	local y0, rowMiddle, onRow = fr.y0, fr.rowMiddle, fr.onRow
	local rowX = ctx.rowX
	local frameW, frameX, headerH = fr.frameW, fr.frameX, fr.headerH
	local pad = math.floor(frameW * FRAME.pad + 0.5)
	local panelY, panelH = fr.panelY, fr.panelH
	-- The header's own box: the row from Roblox's buttons to the cash, or
	-- the frame's width over the panel.
	local headX, headY, headW = frameX, y0, frameW
	-- The page's name, beside Roblox's buttons as on every page
	-- (Chrome.pageTitle; the owner, 2026-12-16: the store had none). Where
	-- the tabs share the row (a PC), they start after it.
	if rowMiddle and rowX then
		local name = Chrome.pageTitle(root, "store.title", "store")
		local nameX = Chrome.pageTitleX(gui, s, 0)
		name.Position = UDim2.fromOffset(nameX, rowMiddle)
		name.ZIndex = 5
		headX = math.ceil(rowX / s)
		if not fr.joined then
			headX = math.max(headX, math.ceil(nameX + Chrome.pageTitleWidth("store.title", true) + ROW.afterName))
		end
		headY = rowMiddle - math.floor(headerH / 2)
		headW = math.max(room.X - (if touch then ROW.cash.phone else ROW.cash.pc) - headX, 120)
	end
	-- The content's box inside the panel. A page is drawn in the panel's own
	-- box (`section`), so from here on places are counted from its corner.
	local left = pad
	local innerW = frameW - 2 * pad
	local function X(x: number, w: number): number
		return if rtl then frameW - x - w else x
	end
	-- Every page side by side, or the one showing.
	local of = ctx.of
	local strip = of ~= nil and #ctx.tabs > 1 and Store.strip()

	----------------------------------------------------------------
	-- The header.
	----------------------------------------------------------------
	-- `headW`: how wide: the top row's, or a phone's page's (JOIN).
	local function heading(headW: number): (Frame, TabBar.Bar)
		local header = Make.frame(root, "Header")
		header.Position = UDim2.fromOffset(headX, headY)
		header.Size = UDim2.fromOffset(headW, headerH)
		-- Over a page that paints the whole screen (TODAY's scene), as the cash is.
		header.ZIndex = 5
		Make.solid(header)
		local lean = Make.lean(headerH)
		-- Neighbouring blocks' leaning edges nest, a hairline of the scene
		-- between them.
		local nest = lean - 5

		-- The tabs raised and joined, a gap of the scene between two leaning
		-- edges, no line of colour under them (the owner's pick of 2026-12-08,
		-- "A, cleaned up"); or, where the top row's look paints each button
		-- apart (TopBar.tabColors), each its own painted block.
		local tabKind, _, tabWash = TopBar.tabColors()
		local tabGap = if tabKind == "apart" then -ROW.apart else nest
		-- The tabs share the header's width, so the row ends on the panel's
		-- edge (or where the cash's room starts). BACK is in the bottom left
		-- left (Chrome.back), no longer the header's first block.
		local count = math.max(#ctx.tabs, 1)
		local tabW = math.floor((headW + (count - 1) * tabGap) / count)
		-- Their words: the header's size, or what the longest fits its tab at.
		local longest = 1
		for _, t in ctx.tabs do
			longest = math.max(longest, utf8.len(Loc.t("store.tab." .. t.id, nil, t.label)) :: number)
		end
		local tabSize = math.min(math.floor(headerH * ROW.tab), math.floor((tabW - 2 * lean - 6) / (longest * ROW.em)))
		local tabs = TabBar.new(header, {
			vertical = false,
			slant = true,
			width = tabW,
			height = headerH,
			gap = -tabGap,
			raised = tabKind ~= "apart",
			washes = if tabKind == "apart" then tabWash else nil,
			style = { font = Theme.type.title.font, size = if onRow then tabSize else math.floor(headerH * 0.46) },
			rtl = rtl,
			onPick = function(id: string)
				if not ctx.busy() then
					ctx.act.tab(id)
				end
			end,
		})
		tabs.root.Name = "Tabs"
		local tabDefs: { TabBar.Tab } = {}
		for _, t in ctx.tabs do
			table.insert(tabDefs, { id = t.id, label = Loc.t("store.tab." .. t.id, nil, t.label) })
		end
		tabs.set(tabDefs)
		local tabsW = tabs.root.Size.X.Offset
		tabs.root.Position = UDim2.fromOffset(if rtl then 0 else headW - tabsW, 0)
		return header, tabs
	end
	local joined = fr.joined
	local header, tabs = heading(if joined then fr.headW else headW)

	-- The cash: the screen's top corner, level with Roblox's own buttons
	-- (Chrome). The menu's gui starts under the top bar, so that is above
	-- this screen's own top; a gui that starts at the screen's top instead
	-- keeps the cash level with the header. Beside Roblox's buttons it keeps
	-- to the right in every language (they keep to the left).
	local cash = Chrome.cash(root, touch, rtl and rowMiddle == nil, room.X, rowMiddle or (y0 + math.floor(headerH / 2)))
	cash.root.ZIndex = 5
	-- BACK at the left, its foot level with the page's on a phone (the owner,
	-- 2026-12-09: "back button bottom left", then "a better spot", then
	-- "slightly bigger" with the Color button out of its way); a PC's page
	-- leaves no room beside its foot, so there in the screen's corner.
	-- On a phone it is as tall as the tabs and its lip ends on the page's
	-- foot, as the tabs' lip lands on its top (the owner, 2026-12-09:
	-- "synthesize the vertical alignment between settings store and back
	-- button more"); Settings takes the same three lines from Store.place.
	local pageFoot: number? = nil
	local backH: number? = nil
	-- (A phone's lines only: a PC's ✕ and the daily case's BACK keep their
	-- own size and corner.)
	if fr.joined and touch then
		pageFoot, backH = Store.backLine(fr)
	end
	Store.lines = { screen = ctx.screen, touch = touch, foot = pageFoot, height = backH }
	-- Then an ✕ in place of BACK (Chrome.close, 2026-12-15): beside the
	-- page's top right corner, which is the tabs' right end on a phone, and
	-- as tall as they are.
	local pageSide = if fr.joined
		then Vector2.new(fr.x + fr.headW * fr.headK / 2, Store.tabsTop(fr))
		else Vector2.new(frameX + frameW, y0)
	local back = Chrome.close(root, touch, room, pageSide, function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end, backH)

	-- One page: its panel, foot and body, in `holder` (the panel's box),
	-- from `c`, the page's own context.
	type Section = {
		stage: Frame,
		fill: () -> (),
		refresh: () -> (),
		pop: (key: string) -> (),
		cols: () -> number,
		focus: (key: string?, quiet: boolean?) -> (),
		settle: (switch: boolean) -> (),
	}
	local function section(holder: Frame, c: Types.Ctx): Section
		local frame = Panel.new(holder, "Frame", { radius = Theme.radius.md })
		frame.BackgroundColor3 = BLOCK
		frame.BackgroundTransparency = if strip then Store.STRIP.glass else BLOCK_ALPHA + 0.04
		frame.Size = UDim2.fromOffset(frameW, panelH)

		----------------------------------------------------------------
		-- The foot: what is picked, and the actions.
		----------------------------------------------------------------
		local footY = panelH - pad - m.foot
		local action = Button.new(holder, {
			text = "",
			kind = "primary",
			width = m.actionW,
			height = m.foot,
			sound = "",
			onActivated = function()
				if not c.busy() then
					c.act.action()
				end
			end,
		})
		action.root.Name = "Action"
		action.root.Position = UDim2.fromOffset(X(left + innerW - m.actionW, m.actionW), footY)
		local second = Button.new(holder, {
			text = "",
			kind = "secondary",
			width = m.secondW,
			height = m.foot - 8,
			style = Theme.type.label,
			onActivated = function()
				local f = c.act.second
				if f and not c.busy() then
					f()
				end
			end,
		})
		second.root.Name = "Second"
		second.root.Position = UDim2.fromOffset(X(left + innerW - m.actionW - m.gap - m.secondW, m.secondW), footY + 4)
		second.root.Visible = false

		local subjectW = innerW - m.actionW - m.secondW - 2 * m.gap
		local subject = Make.frame(holder, "Subject")
		subject.Position = UDim2.fromOffset(X(left, subjectW), footY)
		subject.Size = UDim2.fromOffset(subjectW, m.foot)
		Make.solid(subject)
		local nameRow = Make.frame(subject, "NameRow")
		nameRow.Size = UDim2.new(1, 0, 0.6, 0)
		Make.list(nameRow, false, 8, rtl)
		local name = Make.text(nameRow, "Name", "", Theme.type.title)
		name.LayoutOrder = 1
		name.AutomaticSize = Enum.AutomaticSize.X
		name.Size = UDim2.fromScale(0, 1)
		name.TextTruncate = Enum.TextTruncate.None
		local chip = Make.frame(nameRow, "Chip", Theme.color.ground, Theme.alpha.panel)
		chip.LayoutOrder = 2
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.Size = UDim2.fromOffset(0, 18)
		Make.corner(chip, Theme.radius.pill)
		Make.stroke(chip, Theme.color.line, Theme.stroke.hair, 0)
		Make.pad(chip, 0, 8, 0, 8)
		local chipText = Make.text(chip, "Text", "", Theme.type.small)
		chipText.AutomaticSize = Enum.AutomaticSize.X
		chipText.Size = UDim2.fromScale(0, 1)
		chipText.TextTruncate = Enum.TextTruncate.None
		local star = Instance.new("TextButton")
		star.Name = "Star"
		star.LayoutOrder = 3
		star.AutoButtonColor = false
		star.BackgroundTransparency = 1
		star.Text = "☆"
		star.FontFace = Theme.type.title.font
		star.TextSize = Theme.type.title.size + 2
		star.TextColor3 = Theme.color.textDim
		star.Size = UDim2.fromOffset(28, 28)
		star.Parent = nameRow
		star.Activated:Connect(function()
			local f = c.act.star
			if f and not c.busy() then
				f()
			end
		end)
		Hover.watch(star, function(over: boolean)
			star.TextTransparency = if over then 0 else 0.1
		end)
		local info = Make.text(subject, "Info", "", Theme.type.label, Theme.color.gold)
		info.Position = UDim2.fromScale(0, 0.6)
		info.Size = UDim2.new(1, 0, 0.4, 0)
		info.TextXAlignment = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left

		----------------------------------------------------------------
		-- The body: the feature panel (when the page has a stage) and the
		-- content beside it.
		----------------------------------------------------------------
		local bodyY = pad
		local bodyH = footY - m.gap - bodyY
		-- Whether the page showing has a stage: set again on every fill, since
		-- moving between the store's tabs keeps this screen (Menu only rebuilds
		-- it for another group), and TODAY has none where CASE has one.
		local stageless = false
		local featureW = math.floor(innerW * m.featureShare)
		local feature = Panel.new(holder, "Feature", { radius = Theme.radius.md })
		-- A raised card on the frame's panel.
		feature.BackgroundColor3 = Theme.color.panelHi
		feature.BackgroundTransparency = 0
		feature.Position = UDim2.fromOffset(X(left, featureW), bodyY)
		feature.Size = UDim2.fromOffset(featureW, bodyH)
		feature.ClipsDescendants = true
		-- The soft light behind what stands on it.
		local spot = Make.image(feature, "Spot", Make.art.spot, Theme.color.gold, 0.82)
		spot.AnchorPoint = Vector2.new(0.5, 0.5)
		spot.Position = UDim2.fromScale(0.5, 0.45)
		spot.Size = UDim2.fromScale(1.3, 1)
		local stage = Make.frame(feature, "Stage")
		stage.Position = UDim2.fromOffset(m.gap, m.gap)
		stage.Size = UDim2.new(1, -2 * m.gap, 1, -2 * m.gap)

		local contentW = innerW
		-- A page that fills the screen (`bleed`) has this box: the room under
		-- the header; in the strip, its own page's.
		local bleedM = if touch then ROW.top.phone else ROW.top.pc
		local bleedX = if strip then 0 else bleedM - frameX
		local bleedW = if strip then frameW else room.X - 2 * bleedM
		local bleedH = if strip then panelH else room.Y - panelY - bleedM
		local content = Make.frame(holder, "Content")
		Make.solid(content)
		-- The feature panel shown or not, and the content beside it.
		-- The page draws its own action (PASSES): no foot, the form has its room.
		local footless = false
		-- The page's form is one picture, edge to edge in the panel (TODAY).
		local bleed = false
		local function layoutBody()
			stageless = if c.stageless then c.stageless() else false
			footless = if c.footless then c.footless() else false
			bleed = if c.bleed then c.bleed() else false
			subject.Visible = not footless
			feature.Visible = not stageless
			frame.Visible = not bleed
			if bleed then
				-- The page is the screen: all the room under the header, and no
				-- panel of the store's behind it.
				contentW = bleedW
				content.Position = UDim2.fromOffset(bleedX, 0)
				content.Size = UDim2.fromOffset(bleedW, bleedH)
				return
			end
			local contentX = left + (if stageless then 0 else featureW + m.gap)
			contentW = innerW - (if stageless then 0 else featureW + m.gap)
			content.Position = UDim2.fromOffset(X(contentX, contentW), bodyY)
			content.Size = UDim2.fromOffset(contentW, bodyH)
		end
		layoutBody()

		local subs = TabBar.new(content, {
			vertical = false,
			width = m.subW,
			height = m.subH,
			gap = 4,
			rtl = rtl,
			onPick = function(id: string)
				if not c.busy() then
					c.act.view(id)
				end
			end,
		})
		subs.root.Name = "Subs"
		local note = Make.text(content, "Note", "", Theme.type.small, Theme.color.textDim)
		note.TextXAlignment = if rtl then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right

		-- The form (a page's own top: the plate search) and the grid of cards.
		local formHolder = Make.frame(content, "FormHolder")
		local grid = Instance.new("ScrollingFrame")
		grid.Name = "Grid"
		grid.BackgroundTransparency = 1
		grid.BorderSizePixel = 0
		grid.ScrollingDirection = Enum.ScrollingDirection.Y
		grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
		grid.CanvasSize = UDim2.new()
		grid.ScrollBarThickness = if touch then 0 else 3
		grid.ScrollBarImageColor3 = Theme.color.gold
		grid.Parent = content
		local layout = Instance.new("UIGridLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.CellPadding = UDim2.fromOffset(m.gap, m.gap)
		layout.HorizontalAlignment = if rtl then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
		layout.Parent = grid
		Make.pad(grid, 6, 6, 6, 6)

		----------------------------------------------------------------
		-- Filling and painting.
		----------------------------------------------------------------
		type Shown = { entry: Types.Entry, card: ItemCard.Card }
		local shown: { Shown } = {}
		local byKey: { [string]: Shown } = {}
		local form: Types.Form? = nil
		local ring: string? = nil
		local cols = 1

		local function fill()
			layoutBody()
			for _, c in grid:GetChildren() do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
			local f = form
			if f then
				f.root:Destroy()
				form = nil
			end
			table.clear(shown)
			table.clear(byKey)
			ring = nil
			grid.CanvasPosition = Vector2.zero

			local y = 0
			local defs = c.views()
			local subTabs: { TabBar.Tab } = {}
			for _, d in defs do
				table.insert(subTabs, { id = d.id, label = Loc.t("store.view." .. string.lower(d.id), nil, d.label) })
			end
			subs.set(subTabs)
			subs.root.Visible = #defs > 1
			if #defs > 1 then
				local sw = subs.root.Size.X.Offset
				subs.root.Position = UDim2.fromOffset(if rtl then contentW - sw else 0, 0)
				note.Position = UDim2.fromOffset(if rtl then 0 else sw + m.gap, 0)
				note.Size = UDim2.fromOffset(math.max(contentW - sw - m.gap, 0), m.subH)
				y = m.subH + m.gap
			else
				note.Position = UDim2.fromOffset(0, 0)
				note.Size = UDim2.fromOffset(contentW, m.subH)
			end

			-- The page's form, over the cards or in their place.
			local fills = false
			local builder = if c.form then c.form() else nil
			-- The form's room: the body's, and the foot's under it when the page
			-- keeps none.
			local formH = if bleed then bleedH else bodyH - y + (if footless then m.gap + m.foot else 0)
			formHolder.Position = UDim2.fromOffset(0, y)
			formHolder.Size = UDim2.fromOffset(contentW, math.max(formH, 0))
			if builder then
				local made = builder(formHolder, contentW, false, nil, formH)
				form = made
				fills = made.fills
				if fills then
					made.root.Size = UDim2.fromOffset(contentW, formH)
				else
					-- A form over the cards says its own height (Size, not an
					-- automatic size, which settles a frame late).
					y += made.root.Size.Y.Offset + m.gap
				end
			end
			grid.Visible = not fills
			grid.Position = UDim2.fromOffset(0, y)
			grid.Size = UDim2.fromOffset(contentW, math.max(bodyH - y, 0))
			if fills then
				return
			end

			local entries = c.entries()
			local first = entries[1]
			local wide = first ~= nil and (first.shape == "wide" or first.shape == "car")
			local cw = if wide then math.floor(m.cardW * WIDE) else m.cardW
			-- As many across as fit, then share the row's spare width out.
			local usable = contentW - 12
			cols = math.max(1, math.floor((usable + m.gap) / (cw + m.gap)))
			cw = math.floor((usable - m.gap * (cols - 1)) / cols)
			-- A whole number of rows in the grid's window: at the card's own
			-- height the second row was cut by the action under it, and on CASE
			-- that hid two of the five tiers' odds (Studio's device emulator,
			-- 2026-11-12). The nearest count to what `cardH` tall cards give,
			-- never so many that a card is squatter than `rowMin` of its height.
			local window = math.max(bodyH - y, 0) - 12 -- the grid's own padding
			local rows = math.max(1, math.floor((window + m.gap) / (m.cardH + m.gap) + 0.5))
			local ch = math.floor((window - m.gap * (rows - 1)) / rows)
			if rows > 1 and ch < m.cardH * ROW_MIN then
				rows -= 1
				ch = math.floor((window - m.gap * (rows - 1)) / rows)
			end
			ch = math.min(ch, math.floor(m.cardH * ROW_MAX))
			layout.CellSize = UDim2.fromOffset(cw, ch)
			-- The window is those rows and no more: where a card stopped at its
			-- tallest, what was left under it showed a sliver of the next row
			-- (PLATES in the taller panel, the emulator, 2026-11-12).
			grid.Size = UDim2.fromOffset(contentW, rows * ch + m.gap * (rows - 1) + 12)
			for i, e in entries do
				local card = ItemCard.new(grid, {
					width = cw,
					height = ch,
					name = e.name,
					tier = tierOf(e),
					draw = e.draw,
					round = e.shape == "swatch",
					wide = e.shape == "wide",
					-- A tight grid: grown, the picked card ran over its neighbour
					-- (PLATES in the emulator, 2026-11-12; the garage's grid before).
					still = true,
				})
				card.root.Name = "Item_" .. e.key
				card.root.LayoutOrder = i
				local item: Shown = { entry = e, card = card }
				table.insert(shown, item)
				byKey[e.key] = item
				c.tap(card.root, grid, function()
					c.act.entry(e)
				end, card.press)
			end
		end

		local function refresh()
			if #c.views() > 1 then
				subs.pick(c.view())
			end
			note.Text = c.note() or ""
			for _, item in shown do
				local st = c.stateOf(item.entry)
				local kind: ItemCard.WordKind = "none"
				local word = st.word
				if st.kind == "oncar" then
					kind, word = "yours", Loc.t("state.onCar")
				elseif st.kind == "owned" then
					kind, word = "yours", (string.gsub(st.word, "^✓%s*", ""))
				elseif st.kind == "price" then
					kind = "price"
				elseif st.kind == "robux" then
					kind = "other"
				elseif st.kind == "note" then
					kind = "note"
				end
				item.card.set({ picked = st.chosen, disabled = st.disabled, word = word, wordKind = kind, starred = st.starred })
			end

			local f = c.foot()
			local a = f.action
			action.root.Visible = a ~= "none" and not footless
			if a == "buy" then
				action.setKind("primary")
				action.setEnabled(true)
				action.setText(f.label or `{Loc.t("action.buy")}  {Make.money(f.price)}`)
			elseif a == "drive" then
				action.setKind("primary")
				action.setEnabled(true)
				action.setText(f.label or Loc.t("action.drive"))
			else
				action.setKind("secondary")
				action.setEnabled(false)
				action.setText(f.label or Loc.t("action.onCar"))
			end
			local sw = if c.second then c.second() else nil
			second.root.Visible = sw ~= nil and not footless
			if sw then
				second.setText(sw)
			end

			name.Text = c.carName()
			local chipWord = c.carDrive()
			chip.Visible = chipWord ~= ""
			chipText.Text = chipWord
			local starred = if c.starred then c.starred() else nil
			star.Visible = starred ~= nil
			star.Text = if starred then "★" else "☆"
			star.TextColor3 = if starred then Theme.color.gold else Theme.color.textDim
			info.Text = if c.info then (c.info() or "") else ""
		end

		local function reveal(item: Shown)
			local c = item.card.root
			local at = c.AbsolutePosition.Y - grid.AbsolutePosition.Y + grid.CanvasPosition.Y
			local h = c.AbsoluteSize.Y
			local win = grid.AbsoluteSize.Y
			local pos = grid.CanvasPosition.Y
			if at < pos then
				Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, math.max(at - m.gap * s, 0)) })
			elseif at + h > pos + win then
				Motion.play(grid, Theme.motion.panel, { CanvasPosition = Vector2.new(0, at + h - win + m.gap * s) })
			end
		end

		local function settle(switch: boolean)
			if switch then
				-- Another tab: only the content settles in.
				Motion.arrive(content, Vector2.new(0, Theme.slide * 0.5))
				if not stageless then
					Motion.arrive(feature, Vector2.new(0, Theme.slide * 0.5))
				end
				return
			end
			Motion.arrive(frame, Vector2.new(0, Theme.slide))
			Motion.arrive(content, Vector2.new(0, Theme.slide))
			Motion.arrive(feature, Vector2.new(if rtl then Theme.slide else -Theme.slide, 0))
			Motion.arrive(subject, Vector2.new(0, Theme.slide))
			Motion.arrive(action.root, Vector2.new(0, Theme.slide))
			Motion.arrive(second.root, Vector2.new(0, Theme.slide))
		end

		return {
			stage = stage,
			fill = fill,
			refresh = refresh,
			pop = function(key: string)
				local item = byKey[key]
				if item then
					item.card.pop()
				end
			end,
			cols = function(): number
				return cols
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
			settle = settle,
		}
	end

	----------------------------------------------------------------
	-- The pages: the one showing in the panel's place, or all of them on
	-- one sideways track.
	----------------------------------------------------------------
	local page = fr.page
	local function pages(name: string): Frame
		local f = Make.frame(root, name)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(frameX + math.floor(frameW / 2), panelY + math.floor(panelH / 2))
		f.Size = UDim2.fromOffset(frameW, panelH)
		Make.scale(f).Scale = page
		return f
	end
	local sections: { [string]: Section } = {}
	local holders: { [string]: Frame } = {}
	local stages: { [string]: Frame }? = nil
	local track: Frame? = nil
	-- The strip: brings a page into view (nil a page at a time).
	local showPage: ((tab: string, instant: boolean?) -> ())? = nil
	-- The one page of a store drawn a page at a time.
	local single: Section? = nil
	-- The track, or that page's holder.
	local pageBox: Frame
	if strip and of then
		-- The track is one page wide, in the panel's place; nothing clips
		-- it, so the next page's edge shows at the screen's side and in a
		-- notch's strip. The rail in it carries every page, a page and a
		-- gap apart, and slides.
		local t = pages("Track")
		track, pageBox = t, t
		local n = #ctx.tabs
		local step = frameW + Store.STRIP.gap
		local rail = Make.frame(t, "Rail")
		rail.Size = UDim2.fromOffset(n * step, panelH)
		-- A finger sliding between two pages is not a tap outside the store.
		Make.solid(rail)
		-- Each page's place along the rail (0 the first; the last in a
		-- right-to-left language), and the page at each place.
		local place: { [string]: number } = {}
		local idAt: { [number]: string } = {}
		local each: { [string]: Frame } = {}
		local veils: { [number]: Frame } = {}
		local doors: { [number]: TextButton } = {}
		for i, tab in ctx.tabs do
			local at = if rtl then n - i else i - 1
			place[tab.id] = at
			idAt[at] = tab.id
			local h = Make.frame(rail, "Page_" .. tab.id)
			h.Position = UDim2.fromOffset(at * step, 0)
			h.Size = UDim2.fromOffset(frameW, panelH)
			holders[tab.id] = h
			local sec = section(h, of(tab.id))
			sections[tab.id] = sec
			each[tab.id] = sec.stage
			local veil = Make.frame(h, "Veil", Theme.color.ground, 1)
			veil.Size = UDim2.fromScale(1, 1)
			veil.ZIndex = 20
			Make.corner(veil, Theme.radius.md)
			veils[at] = veil
			-- A tap anywhere on a page waiting at the side brings it into
			-- view: an unseen button over it while it waits.
			local door = Instance.new("TextButton")
			door.Name = "Door"
			door.AutoButtonColor = false
			door.BackgroundTransparency = 1
			door.Text = ""
			door.Size = UDim2.fromScale(1, 1)
			door.ZIndex = 21
			door.Parent = h
			local id = tab.id
			door.Activated:Connect(function()
				if id ~= ctx.tab() and not ctx.busy() then
					ctx.act.tab(id)
				end
			end)
			doors[at] = door
		end
		stages = each

		local at = place[ctx.tab()] or 0
		local tween: Tween? = nil
		-- The pages showing: every one while the rail moves; at rest the one
		-- in view alone, unless the edges peek (Store.STRIP.peek).
		local function showAll(all: boolean)
			for id, h in holders do
				h.Visible = all or Store.STRIP.peek or place[id] == at
			end
		end
		local function slide(to: number, instant: boolean?)
			at = to
			if tween then
				tween:Cancel()
				tween = nil
			end
			local goal = UDim2.fromOffset(-to * step, 0)
			local still = instant or Motion.calm()
			-- (In Studio `StoreRate` slows it, with the case's flight: CaseFlight.rate.)
			local info = TweenInfo.new(Store.STRIP.seconds / CaseFlight.rate(), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			if still then
				rail.Position = goal
				showAll(false)
			else
				showAll(true)
				local tw = TweenService:Create(rail, info, { Position = goal })
				tween = tw
				tw.Completed:Connect(function(state: Enum.PlaybackState)
					if state == Enum.PlaybackState.Completed and tween == tw then
						tween = nil
						showAll(false)
					end
				end)
				tw:Play()
			end
			for where, door in doors do
				door.Visible = where ~= to
			end
			for where, veil in veils do
				local rest = if where == to then 1 else Store.STRIP.veil
				if still then
					veil.BackgroundTransparency = rest
				else
					TweenService:Create(veil, info, { BackgroundTransparency = rest }):Play()
				end
			end
		end
		slide(at, true)
		showPage = function(tab: string, instant: boolean?)
			local to = place[tab]
			if to and (to ~= at or instant) then
				slide(to, instant)
			end
		end

		-- A finger slides the rail: it follows the finger once the drag is
		-- plainly sideways, and on letting go settles on the next page if
		-- it was pulled far enough, else back. A drag that starts on a row
		-- that scrolls sideways itself (TODAY's drops when there are more
		-- than fit) is that row's.
		type Drag = { input: InputObject, origin: Vector2, mine: boolean, dead: boolean }
		local drag: Drag? = nil
		local function sideways(position: Vector3): boolean
			local ok, found = pcall(function()
				return Players.LocalPlayer:WaitForChild("PlayerGui"):GetGuiObjectsAtPosition(position.X, position.Y)
			end)
			if not ok or not found then
				return false
			end
			for _, o in found do
				if o:IsA("ScrollingFrame") and o.ScrollingDirection ~= Enum.ScrollingDirection.Y and o.AbsoluteCanvasSize.X > o.AbsoluteWindowSize.X + 2 then
					return true
				end
			end
			return false
		end
		local wires: { RBXScriptConnection } = {}
		table.insert(wires, UserInputService.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType ~= Enum.UserInputType.Touch or drag or ctx.busy() then
				return
			end
			local y = io.Position.Y - t.AbsolutePosition.Y
			if y < 0 or y > t.AbsoluteSize.Y or sideways(io.Position) then
				return
			end
			drag = { input = io, origin = Vector2.new(io.Position.X, io.Position.Y), mine = false, dead = false }
		end))
		table.insert(wires, UserInputService.InputChanged:Connect(function(io: InputObject)
			local d = drag
			if not d or d.input ~= io or d.dead then
				return
			end
			local dx, dy = io.Position.X - d.origin.X, io.Position.Y - d.origin.Y
			if not d.mine then
				if math.abs(dx) > SWIPE.claim and math.abs(dx) > SWIPE.lean * math.abs(dy) then
					d.mine = true
					if tween then
						tween:Cancel()
						tween = nil
					end
					-- The neighbours come in with the finger.
					showAll(true)
				elseif math.abs(dy) > SWIPE.claim then
					d.dead = true
					return
				else
					return
				end
			end
			local off = dx / (s * page)
			-- Past the first or the last page the rail gives a little.
			if (at == 0 and off > 0) or (at == n - 1 and off < 0) then
				off *= SWIPE.give
			end
			rail.Position = UDim2.fromOffset(math.floor(-at * step + off), 0)
		end))
		table.insert(wires, UserInputService.InputEnded:Connect(function(io: InputObject)
			local d = drag
			if not d or d.input ~= io then
				return
			end
			drag = nil
			if not d.mine then
				return
			end
			local off = (io.Position.X - d.origin.X) / (s * page)
			local to = at
			if off < -frameW * SWIPE.pull then
				to = math.min(at + 1, n - 1)
			elseif off > frameW * SWIPE.pull then
				to = math.max(at - 1, 0)
			end
			slide(to)
			local id = idAt[to]
			if id and id ~= ctx.tab() then
				-- The tabs and the menu follow the page in view.
				ctx.act.tab(id)
			end
		end))
		root.Destroying:Once(function()
			for _, w in wires do
				w:Disconnect()
			end
		end)
	else
		pageBox = pages("Page")
		single = section(pageBox, ctx)
	end
	if joined then
		local k = fr.headK
		Make.scale(header).Scale = k
		header.AnchorPoint = Vector2.new(0.5, 0.5)
		header.Position = UDim2.fromOffset(fr.x, fr.headY)
		pageBox.Position = UDim2.fromOffset(fr.x, fr.pageY)
		-- A word that fits itself to its box stops at a set size
		-- (UITextSizeConstraint), which a UIScale does not touch: the cap
		-- goes down with the page, so every word keeps its share.
		local done: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
		local function shrink(d: Instance)
			if d:IsA("UITextSizeConstraint") and not done[d] then
				done[d] = true
				d.MaxTextSize = math.max(math.floor(d.MaxTextSize * k + 0.5), d.MinTextSize)
			end
		end
		for _, o in { header, pageBox } do
			for _, d in o:GetDescendants() do
				shrink(d)
			end
			o.DescendantAdded:Connect(function(d: Instance)
				-- Once its maker has set it.
				task.defer(shrink, d)
			end)
		end
	end
	-- The buttons' colours, while the owner chooses (Fade); it goes then. In
	-- the top row left of the cash, where Settings has its VARY (the owner,
	-- 2026-12-09: "move the vary color button in store to make space for the
	-- back button"), or in the bottom right where there is no top row.
	if touch then
		local b = Instance.new("TextButton")
		b.Name = "Color"
		local rowY = rowMiddle
		if rowY then
			b.AnchorPoint = Vector2.new(1, 0.5)
			b.Position = UDim2.fromOffset(room.X - COLOR_RIGHT, rowY)
		else
			b.AnchorPoint = Vector2.new(1, 1)
			b.Position = UDim2.fromOffset(room.X - 12, room.Y - 12)
		end
		b.Size = UDim2.fromOffset(136, 32)
		Make.solid(b)
		b.BackgroundColor3 = BLOCK
		b.BackgroundTransparency = BLOCK_ALPHA
		b.BorderSizePixel = 0
		b.FontFace = Theme.type.label.font
		b.TextSize = 16
		b.TextColor3 = Theme.color.text
		b.ZIndex = 30
		Make.corner(b, Theme.radius.md)
		local function say()
			b.Text = `{string.upper(Fade.LIST[Fade.at()].id)}  {Fade.at()}/{#Fade.LIST}`
		end
		say()
		local wire = Fade.changed(say)
		b.Destroying:Once(function()
			wire:Disconnect()
		end)
		b.Activated:Connect(Fade.next)
		b.Parent = root
	end
	-- The page in view.
	local function now(): Section?
		return single or sections[ctx.tab()]
	end

	local filled: { [string]: boolean } = {}
	local function fill()
		local one = single
		if one then
			one.fill()
			return
		end
		-- The page in view again, and any not yet built.
		local at = ctx.tab()
		for _, tab in ctx.tabs do
			local sec = sections[tab.id]
			if sec and (tab.id == at or not filled[tab.id]) then
				filled[tab.id] = true
				sec.fill()
			end
		end
	end

	local function refresh()
		tabs.pick(ctx.tab())
		local one = single
		if one then
			one.refresh()
			return
		end
		for _, sec in sections do
			sec.refresh()
		end
	end

	local function intro(switch: boolean)
		local one = single
		if switch then
			if one then
				one.settle(true)
			end
			return
		end
		-- With its page, or down from the top row.
		Motion.arrive(header, Vector2.new(0, if joined then Theme.slide else -Theme.slide))
		Motion.arrive(cash.root, Vector2.new(0, -Theme.slide))
		Motion.arrive(back, Vector2.new(-Theme.slide, 0))
		if one then
			one.settle(false)
		elseif track then
			-- The track comes up as one (its pages are the pager's to place).
			Motion.arrive(track, Vector2.new(0, Theme.slide))
		end
	end

	-- Going: the whole screen fades as one (a CanvasGroup only for the
	-- moment it takes, so text stays crisp the rest of the time).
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
		root.Destroying:Once(function()
			group:Destroy()
		end)
		return Theme.motion.fade.seconds
	end

	local shownStage = now()
	return {
		root = root,
		stage = if shownStage then shownStage.stage else Make.frame(root, "Stage"),
		stages = stages,
		scale = s,
		barFoot = panelY,
		setCash = cash.set,
		fill = fill,
		refresh = refresh,
		show = showPage,
		pageOf = if showPage
			then function(piece: GuiObject): string?
				for id, h in holders do
					if piece:IsDescendantOf(h) then
						return id
					end
				end
				return nil
			end
			else nil,
		pop = function(key: string)
			local sec = now()
			if sec then
				sec.pop(key)
			end
		end,
		cols = function(): number
			local sec = now()
			return if sec then sec.cols() else 1
		end,
		focus = function(key: string?, quiet: boolean?)
			local sec = now()
			if sec then
				sec.focus(key, quiet)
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

Store.layout = {
	id = "store",
	name = "STORE",
	build = build,
} :: Types.Layout

return Store
