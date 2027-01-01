--!strict
-- The menu: CARS, the STORE and SETTINGS (ui-flow, 2026-10-12, the owner:
-- "string together the entire UI ... make a couple different complete
-- layouts but just stop it from being so choppy and disconnected").
--
-- The store (2026-11-11, the owner: "right now its showing the plates but
-- plates should be an element of the store as a whole"; ref/STORE_DESIGN.md,
-- docs/superpowers/specs/2026-11-11-store-design.md) is a group of pages
-- under the top bar's STORE: TODAY (the day's drops, the week's set, the
-- free case's call), PLATES, CASE (the daily case) and PASSES. The top
-- bar's GARAGE opens CARS and its gear SETTINGS: three groups (GROUPS), a
-- page's header showing the pages of its own group.
--
-- It is drawn by the garage's layouts (Garage/Looks, the one the player
-- picked: Layouts), so the menu and the garage are one frame: the words
-- (here CARS, PLATES, SETTINGS), EXIT and LAYOUT, the coins exactly as the
-- driving HUD has them, the column under the coins, the action at the
-- bottom right, the subject in the middle. Before this the car list was the
-- car picker's own panels and PLATES and SETTINGS were the old spawn
-- menu's, each in its own look and place.
--
-- One motion for all of it (Parts.intro): opening, the world behind blurs
-- and dims and the pieces come in from the edges they live on; a page
-- swaps its column and subject in place, which ease up; closing, they go
-- back out the way they came. Opened over the garage (its SHOP PLATES) the
-- frame is already there, so only the content changes, and EXIT hands the
-- garage back the same way (Menu.watch: the garage hides under the menu).
--
-- SpawnMenu owns opening and closing (M, the CARS button, the top bar),
-- spawning and its cooldown, and the touch controls' modal; this owns the
-- screen.
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local UIKit = require(Client:WaitForChild("UIKit"))
local HudLab = require(Client:WaitForChild("HudLab"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Layouts = require(Looks:WaitForChild("Layouts"))
local Keys = require(Looks:WaitForChild("Keys"))
local Showroom = require(script:WaitForChild("Looks"):WaitForChild("Showroom"))
local Board = require(script:WaitForChild("Looks"):WaitForChild("Board"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))
local GarageSounds = require(Client:WaitForChild("Garage"):WaitForChild("GarageSounds"))
local Page = require(script:WaitForChild("Page"))
local Cars = require(script:WaitForChild("Cars"))
local Plates = require(script:WaitForChild("Plates"))
local Settings = require(script:WaitForChild("Settings"))
local Today = require(script:WaitForChild("Today"))
local Passes = require(script:WaitForChild("Passes"))
local Daily = require(script:WaitForChild("Daily"))
-- The overhaul (2026-11-11): the store's pages draw through its screen, and
-- every page's confirm and toast are the theme's.
local UIFolder = Client:WaitForChild("UI")
local StoreScreen = require(UIFolder:WaitForChild("Screens"):WaitForChild("Store"))
local CarsScreen = require(UIFolder:WaitForChild("Screens"):WaitForChild("Cars"))
local SettingsScreen = require(UIFolder:WaitForChild("Screens"):WaitForChild("Settings"))
local SettingsDeck = require(UIFolder:WaitForChild("Screens"):WaitForChild("SettingsDeck"))
local Theme = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Modal = require(UIFolder:WaitForChild("Components"):WaitForChild("Modal"))
local Toast = require(UIFolder:WaitForChild("Components"):WaitForChild("Toast"))
local RevealPlayer = require(UIFolder:WaitForChild("Components"):WaitForChild("RevealPlayer"))

local Menu = {}

-- Over the garage panel (15) and its coins (16), under the load cover.
local DISPLAY_ORDER = 20
-- How far a finger may travel and still count as a tap (the spawn menu's).
local TAP_SLOP_PX = 14
-- How the world goes behind the menu: the dim and the blur ease in over
-- this, and out a little quicker.
local SCENE_IN = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local SCENE_OUT = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

export type OpenOptions = {
	-- Opened from a screen in the same frame (the garage's SHOP PLATES): no
	-- slide in, and closing hands that screen back at once, no slide out.
	switch: boolean?,
}

type Tap = { gui: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())? }
type Press = { tap: Tap, input: InputObject, origin: Vector2, canvas: Vector2, cancelled: boolean }
type Sheet = { ui: Modal.Sheet, update: () -> () }

local player = Players.LocalPlayer
local hooks: Page.Hooks? = nil
local gui: ScreenGui? = nil
local dim: Frame? = nil
local blur: BlurEffect? = nil
local cashGui: ScreenGui? = nil
local cashPill: Parts.Cash? = nil
local view: Types.View? = nil
local ctxNow: Types.Ctx? = nil
-- The subjects drawn in the layout's stage: one, or one a page where the
-- screen draws every page of the group (View.stages).
local stageViews: { Page.Stage } = {}
local toastFn: Toast.Show? = nil
local pages: { [string]: Page.Page } = {}
-- The pages by the top bar's button that opens them, in the order their
-- header shows them. The store's first is TODAY (STORE_DESIGN.md:
-- "rotation tab first"); a page that has nothing to show is left out when
-- the menu starts (PASSES with no pass made yet: "hide tabs with nothing
-- in them").
-- CASE is not a page of the store (the owner, 2026-11-19: "remove the case
-- tab from the store", after "just have it go from the main page to the
-- actual case opening page"): the daily case lives on TODAY, whose toolbox
-- opens it. The page itself is still made (Menu/Daily owns the opening), and
-- a caller that asks for it is given TODAY (`resolve`). With the LocalPlayer
-- attribute `StoreCase` set when the menu starts ("fan", or "tab" for the
-- store's panel) it is a tab again, second, beside TODAY, where the owner
-- had put it that morning ("rearrange the pages to put cases before plates").
local CASE_TAB_ATTRIBUTE = "StoreCase"
local GROUPS: { { id: string, pages: { string } } } = {
	{ id = "cars", pages = { "cars" } },
	{ id = "store", pages = { "today", "case", "plates", "passes" } },
	{ id = "settings", pages = { "settings" } },
}
-- Each group's tabs, and the group each page is in (Menu.start).
local tabsOf: { [string]: { Types.TabDef } } = {}
local groupOf: { [string]: string } = {}
local pageId = "cars"
local isOpen = false
-- Closed but still going out (its pieces sliding off): the screen is not
-- given back yet.
local leaving = false
-- Bumped on every open and close: a close's delayed teardown checks it.
local serial = 0
-- Opened with `switch`: closing hands the screen under back at once.
local switched = false
-- Told when the menu takes the screen and when it gives it back (the
-- garage panel hides under it).
local watchers: { (open: boolean) -> () } = {}
-- Told the page showing as it changes, nil as the menu closes (the top
-- bar lights its button).
local pageWatchers: { (id: string?) -> () } = {}
local taps: { Tap } = {}
local press: Press? = nil
local sheet: Sheet? = nil
-- Where the last touch or click came down while the menu was open: the
-- tap-outside button checks it too, so a drag that starts on a list and
-- lets go past the panel (a fling) is not a tap outside.
local downAt: Vector3? = nil

local function tell(open: boolean)
	for _, fn in watchers do
		task.spawn(fn, open)
	end
end

local function tellPage(id: string?)
	for _, fn in pageWatchers do
		task.spawn(fn, id)
	end
end


local function page(): Page.Page
	return pages[pageId]
end

local function touch(): boolean
	return Kit.isTouch()
end

local function cashNow(): number
	return tonumber(player:GetAttribute("Cash")) or 0
end

------------------------------------------------------------------------
-- The world behind: dimmed and blurred to the page's measure.
------------------------------------------------------------------------

-- The tweens running on them, so a newer one (or the close's reset) can
-- stop them: a page's blur still easing in after the menu had gone left
-- the world blurred while driving (review, ui-flow).
local sceneTweens: { Tween } = {}

local function stopScene()
	for _, t in sceneTweens do
		t:Cancel()
	end
	table.clear(sceneTweens)
end

-- The page's dim and blur.
local function backdrop(): (number, number)
	local p = page()
	if groupOf[pageId] == "store" and StoreScreen.strip() then
		-- The store as one strip: one backdrop under all its pages.
		return StoreScreen.STRIP.dim, StoreScreen.STRIP.blur
	end
	if pageId == "settings" and SettingsScreen.look() ~= "classic" then
		-- Luminous twilight blur matching the Sunset Settings concept: softly
		-- blurs harsh highway signs while keeping the sky colour/time shift vivid.
		return 0.68, 6
	end
	return p.dim, p.blur
end

local function scene(on: boolean, info: TweenInfo)
	stopScene()
	local dimTo, blurTo = backdrop()
	local d, b = dim, blur
	if d then
		if on then
			d.BackgroundColor3 = page().dimColor or Color3.new(0, 0, 0)
		end
		local t = TweenService:Create(d, info, { BackgroundTransparency = if on then dimTo else 1 })
		table.insert(sceneTweens, t)
		t:Play()
	end
	if b then
		local t = TweenService:Create(b, info, { Size = if on then blurTo else 0 })
		table.insert(sceneTweens, t)
		t:Play()
	end
end

-- Settings' time slider held: the world shows clear while it is (dim and
-- blur gone), and the page's measure comes back on letting go.
local PEEK_IN = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local PEEK_OUT = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
SettingsDeck.peeked = function(on: boolean)
	if not isOpen or pageId ~= "settings" then
		return
	end
	if not on then
		scene(true, PEEK_OUT)
		return
	end
	stopScene()
	local tweens: { Tween } = {}
	local d, b = dim, blur
	if d then
		table.insert(tweens, TweenService:Create(d, PEEK_IN, { BackgroundTransparency = 1 }))
	end
	if b then
		table.insert(tweens, TweenService:Create(b, PEEK_IN, { Size = 0 }))
	end
	for _, t in tweens do
		table.insert(sceneTweens, t)
		t:Play()
	end
end

------------------------------------------------------------------------
-- Painting.
------------------------------------------------------------------------

local function refresh()
	local v = view
	if not v or not isOpen then
		return
	end
	v.refresh()
	if v.stages then
		-- Every page of the group is on the screen.
		local group: { Types.TabDef } = tabsOf[groupOf[pageId]] or {}
		for _, t in group do
			pages[t.id].paint()
		end
	else
		page().paint()
	end
	for _, st in stageViews do
		st.refresh()
	end
	local own = v.setCash
	if own then
		own(cashNow())
	end
	local pill = cashPill
	if pill then
		pill.set(Parts.money(cashNow()))
	end
	local s = sheet
	if s then
		s.update()
	end
end

local function closeSheet(which: Sheet?)
	local s = which or sheet
	if s and sheet == s then
		sheet = nil
		TopBar.setBusy(false)
	end
	if s then
		s.ui.holder:Destroy()
	end
end

-- A PC's keyboard for the menu (Keys.bind, in Menu.start).
local keys: Keys.Bound? = nil

-- A fill asked for while the confirm sheet was up (a plate bought lands
-- in the Plates attribute before the buy returns): done once it closes,
-- so the sheet is not torn down mid-purchase.
local fillPending = false

-- The column built again for the page showing.
local function fill()
	local v = view
	if not v or not isOpen then
		return
	end
	if sheet then
		fillPending = true
		return
	end
	fillPending = false
	press = nil
	if v.stages then
		-- A strip of pages fills the one in view: the other pages' taps
		-- stay, and what the fill destroyed goes from the list.
		v.fill()
		local g = gui
		for i = #taps, 1, -1 do
			if not g or not taps[i].gui:IsDescendantOf(g) then
				table.remove(taps, i)
			end
		end
	else
		table.clear(taps)
		v.fill()
	end
	-- The list is new: the keyboard's ring goes with the old one.
	local k = keys
	if k then
		k.reset()
	end
end

-- The subject drawn again in the layout's stage.
local function drawStage()
	for _, old in stageViews do
		old.destroy()
	end
	table.clear(stageViews)
	local v = view
	if not v then
		return
	end
	local each = v.stages
	if each then
		for id, frame in each do
			if not pages[id].stageless then
				table.insert(stageViews, pages[id].stage(frame, touch()))
			end
		end
	elseif not page().stageless then
		table.insert(stageViews, page().stage(v.stage, touch()))
	end
end

local function toast(text: string, kind: string)
	if kind == "error" then
		GarageSounds.play("error")
	end
	local t = toastFn
	if t then
		t(text, kind)
	end
end

local function openSheet(info: Parts.SheetInfo, buy: () -> ())
	local g, ctx = gui, ctxNow
	if sheet or not isOpen or not g or not ctx then
		return
	end
	local working = false
	local mine: Sheet
	local function done()
		closeSheet(mine)
		if fillPending then
			fill()
		end
		refresh()
	end
	-- The theme's confirm (UI/Components/Modal), for every page.
	local v = view
	local scale = if v and v.scale then v.scale else (Theme.fit(ctx.touch, ctx.screen))
	local e = info.entry
	local ui = Modal.buy(g, scale, {
		title = info.title,
		name = info.name,
		price = info.price,
		tier = if e then (e.tier or (if e.slot ~= nil and e.slot ~= "plate" then RevealPlayer.tierOf(e.key) else nil)) else nil,
		draw = if e then e.draw else nil,
		round = e ~= nil and e.shape == "swatch",
	}, done, function()
		if working or cashNow() < info.price then
			return
		end
		working = true
		mine.update()
		buy()
		working = false
		done()
	end)
	mine = {
		ui = ui,
		update = function()
			ui.update(cashNow(), working)
		end,
	}
	sheet = mine
	TopBar.setBusy(true)
	mine.update()
end

-- A thing on the shelf, opened (Modal.item; the store's TODAY since
-- 2026-11-18: a tap on a drop opens it on the car, and this sheet's action
-- is the one that spends). `act` may yield (a purchase): the sheet waits on
-- it and closes after; `second` (TRY ON) runs once the sheet has closed;
-- `star` leaves it open.
local function openItem(info: Modal.ItemInfo, acts: { act: () -> (), second: (() -> ())?, star: (() -> ())? })
	local g, ctx = gui, ctxNow
	if sheet or not isOpen or not g or not ctx then
		return
	end
	local working = false
	local mine: Sheet
	local function done()
		closeSheet(mine)
		if fillPending then
			fill()
		end
		refresh()
	end
	local v = view
	local scale = if v and v.scale then v.scale else (Theme.fit(ctx.touch, ctx.screen))
	local ui = Modal.item(g, scale, info, {
		close = done,
		act = function()
			if working or (info.priceKind == "cash" and cashNow() < info.price) then
				return
			end
			working = true
			mine.update()
			acts.act()
			working = false
			done()
		end,
		second = function()
			done()
			local f = acts.second
			if f then
				f()
			end
		end,
		star = function()
			local f = acts.star
			if f then
				f()
			end
		end,
	})
	mine = {
		ui = ui,
		update = function()
			ui.update(cashNow(), working)
		end,
	}
	sheet = mine
	TopBar.setBusy(true)
	mine.update()
end

------------------------------------------------------------------------
-- The screen: the layout, built for the page showing.
------------------------------------------------------------------------

local build: (switch: boolean) -> ()
-- The gui's size the screen was last built for, and when the menu last
-- opened: a size that settles just after opening (a gui enabled for the
-- first time) builds again with the opening's slide, not a settle.
local builtFor = Vector2.zero
-- Where the top row started when the screen was drawn (TopBar.rowLeft).
local builtRow: number? = nil
local openedAt = 0

-- The layout a page is drawn in: CARS and PLATES the car picker's
-- SHOWROOM (the owner, 2026-10-12, of PICKER, SHOWROOM and FRAME tried:
-- "lets go with showroom for the cars menu"), SETTINGS the BOARD (the
-- canvas's "B. Settings": "implement this version that we had planned but
-- remove the buttons at the bottom"). The screen's layout (Layouts) is
-- the garage's now. A PC had a second look for CARS and PLATES, GRID
-- (ui-polish, 2026-11-09); it went when the owner kept SHOWROOM ("current
-- defaults are all good, keep those and remove the others").
local SHOWROOM: Types.Layout = { id = "showroom", name = "SHOWROOM", build = Showroom.build }
local BOARD: Types.Layout = { id = "board", name = "BOARD", build = Board.build }
-- The store's pages draw through the overhaul's store screen (client
-- UI/Screens/Store, 2026-11-11); CARS and SETTINGS keep theirs until they
-- are rebuilt.
local function layoutFor(id: string): Types.Layout
	if groupOf[id] == "store" then
		return StoreScreen.layout
	elseif id == "cars" then
		-- The owner's pick of 2026-11-12 (concept cars_polish_G).
		return CarsScreen.layout
	end
	if id == "settings" then
		return if SettingsScreen.look() == "classic" then BOARD else SettingsScreen.layout
	end
	return SHOWROOM
end

local function choosePage(id: string)
	if sheet or not isOpen or not pages[id] then
		return
	end
	if id == pageId then
		return
	end
	GarageSounds.play("tab")
	local was = pageId
	pageId = id
	tellPage(id)
	page().shown()
	if layoutFor(was) ~= layoutFor(id) or groupOf[was] ~= groupOf[id] then
		-- Another look, or another group's pages in the header: the screen
		-- built again, coming in from its edges.
		build(false)
		scene(true, SCENE_IN)
		return
	end
	local strip = view
	local show = if strip then strip.show else nil
	if show then
		-- Every page is on the screen already: this one slides into view,
		-- built again now that it has been told it is showing (PLATES deals
		-- its plates for sale then: built before, it showed one of them as
		-- OWNED, seen 2026-11-13).
		show(id)
		fill()
		refresh()
		scene(true, SCENE_IN)
		return
	end
	fill()
	drawStage()
	refresh()
	scene(true, SCENE_IN)
	local v = view
	if v then
		v.intro(true)
	end
end

-- Said by the next build's toast (the build the layout's change starts
-- would drop a toast shown now).
local pendingToast: string? = nil

local function nextLayout()
	if sheet or not isOpen then
		return
	end
	GarageSounds.play("tab")
	local nxt = Layouts.after()
	pendingToast = `LAYOUT: {nxt.name}`
	Layouts.set(nxt.id)
end

-- Drawing pixels the layout leaves clear at the top for the phone's top
-- row, which stays up over the menu (TopBar.foot); nil with no row.
local function clearance(g: ScreenGui): number?
	local foot = TopBar.foot()
	if not foot then
		return nil
	end
	local s = Parts.scaleFor(touch(), Parts.screen(g))
	return math.max(0, (foot - g.AbsolutePosition.Y) / s)
end

local makeCtx: (g: ScreenGui, cash: ScreenGui, only: string?) -> Types.Ctx
makeCtx = function(g: ScreenGui, cash: ScreenGui, only: string?): Types.Ctx
	-- `only`: one page's context whichever is showing (Ctx.of). A press on
	-- a page of the strip that is not the one in view brings it into view
	-- and does nothing more.
	local function page(): Page.Page
		return if only then pages[only] else pages[pageId]
	end
	local function here(): boolean
		if only and only ~= pageId then
			choosePage(only)
			return false
		end
		return true
	end
	return {
		touch = touch(),
		screen = Parts.screen(g),
		top = clearance(g),
		title = { en = "HAJWALA", ar = "هجولة" },
		-- The header's pages: the showing page's group.
		tabs = tabsOf[groupOf[pageId]] or {},
		tab = function()
			return pageId
		end,
		of = if only then nil else function(id: string): Types.Ctx
			return makeCtx(g, cash, id)
		end,
		views = function()
			return page().views()
		end,
		view = function()
			return page().view()
		end,
		extra = function()
			return nil
		end,
		note = function()
			return page().note()
		end,
		entries = function()
			return page().entries()
		end,
		stateOf = function(e: Types.Entry)
			return page().stateOf(e)
		end,
		foot = function()
			return page().foot()
		end,
		carName = function()
			local name = page().subject()
			return name
		end,
		carDrive = function()
			local _, chip = page().subject()
			return chip
		end,
		starred = function()
			return page().starred()
		end,
		form = function()
			return page().form()
		end,
		info = function()
			local f = page().info
			return if f then f() else nil
		end,
		second = function()
			local f = page().second
			return if f then f() else nil
		end,
		titleKey = function()
			local f = page().title
			return if f then f() else nil
		end,
		back = function()
			local f = page().back
			return f ~= nil and f()
		end,
		stageless = function()
			return page().stageless == true
		end,
		footless = function()
			return page().footless == true
		end,
		bleed = function()
			return page().bleed == true
		end,
		topPx = (function(): number?
			local foot = TopBar.foot()
			return if foot then math.max(0, foot - g.AbsolutePosition.Y) else nil
		end)(),
		rowX = (function(): number?
			local left = TopBar.rowLeft()
			return if left then math.max(0, left - g.AbsolutePosition.X) else nil
		end)(),
		act = {
			tab = choosePage,
			view = function(id: string)
				if not sheet and here() then
					GarageSounds.play("tab")
					page().setView(id)
				end
			end,
			entry = function(e: Types.Entry)
				if not sheet and here() then
					GarageSounds.play("tap")
					page().tap(e)
				end
			end,
			action = function()
				if not sheet and here() then
					GarageSounds.play("tap")
					page().action()
				end
			end,
			extra = function() end,
			leave = function()
				local h = hooks
				if h and not sheet then
					h.close()
				end
			end,
			nextLayout = nextLayout,
			collapse = function() end,
			second = function()
				local f = page().secondAction
				if f and not sheet and here() then
					f()
				end
			end,
			star = function()
				if here() then
					GarageSounds.play("tap")
					page().star()
				end
			end,
			starEntry = function(e: Types.Entry)
				local fn = page().starEntry
				if fn and not sheet then
					GarageSounds.play("tap")
					fn(e.key)
				end
			end,
			-- CUSTOMIZE: to the garage with the car picked (the owner,
			-- 2026-10-14: "clicking customize should take me to the actual
			-- garage"). The menu closes and the garage's own fade takes
			-- over; nil (no hook) hides the button.
			customize = if hooks and hooks.customize
				then function()
					local hk = hooks
					local go = hk and hk.customize
					if go and not sheet then
						GarageSounds.play("tap")
						local pk = page().picked
						local id = if pk then pk() else nil
						hk.close()
						go(id)
					end
				end
				else nil,
		},
		search = {
			get = function()
				local s = page().search
				return if s then s.get() else ""
			end,
			set = function(q: string)
				local s = page().search
				if s then
					s.set(q)
				end
			end,
			has = function()
				return page().search ~= nil
			end,
		},
		tap = function(target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?)
			table.insert(taps, { gui = target, scroll = scroll, onTap = onTap, onDown = onDown })
		end,
		-- A sheet is up, or the menu is going out: its buttons are dead.
		busy = function()
			return sheet ~= nil or not isOpen
		end,
		-- Under a simulated screen the coins are not where the layout is.
		coins = if Parts.screen(g) == g.AbsoluteSize then Parts.coinAnchor(g, cash) else nil,
	}
end

local function dropView()
	closeSheet()
	local g = gui
	local oldToast = g and g:FindFirstChild("Toast")
	if oldToast then
		oldToast:Destroy()
	end
	for _, st in stageViews do
		st.destroy()
	end
	table.clear(stageViews)
	local v = view
	view = nil
	if v then
		v.destroy()
	end
	table.clear(taps)
	press = nil
end

local function dropCash()
	local cg = cashGui
	cashGui, cashPill = nil, nil
	if cg then
		cg:Destroy()
	end
end

-- The coins, as the HUD has them now (its finish and version).
local function makeCash(): ScreenGui
	dropCash()
	local cg, cp = Parts.hudCash("MenuCash", DISPLAY_ORDER + 1, player:WaitForChild("PlayerGui"))
	cashGui, cashPill = cg, cp
	cp.set(Parts.money(cashNow()))
	return cg
end

build = function(switch: boolean)
	local g = gui
	if not g then
		return
	end
	dropView()
	local l = layoutFor(pageId)
	-- The overhaul's screens carry their own cash chip.
	local themed = l == StoreScreen.layout or l == CarsScreen.layout or l == SettingsScreen.layout
	local cg: ScreenGui
	if themed then
		dropCash()
		cg = g
	else
		cg = makeCash()
	end
	local ctx = makeCtx(g, cg)
	ctxNow = ctx
	local v = l.build(g, ctx)
	view = v
	local t: Toast.Show = if v.scale then Toast.new(g, v.scale, v.barFoot or 60) else Parts.toast(g, ctx)
	toastFn = t
	builtFor = g.AbsoluteSize
	builtRow = TopBar.rowLeft()
	v.fill()
	drawStage()
	refresh()
	v.intro(switch)
	local said = pendingToast
	pendingToast = nil
	if said then
		t(said, "info")
	end
end

------------------------------------------------------------------------
-- Taps on blocks, through UserInputService: a button in a phone's
-- ScrollingFrame never sees Activated (SpawnMenu's header has the story).
------------------------------------------------------------------------

local function tapAt(position: Vector3): Tap?
	local ok, found = pcall(function()
		return player:WaitForChild("PlayerGui"):GetGuiObjectsAtPosition(position.X, position.Y)
	end)
	if not ok or not found then
		return nil
	end
	for _, o in found do
		for _, t in taps do
			if o == t.gui then
				return t
			end
		end
	end
	return nil
end

local function cancelPress()
	local p = press
	if p and not p.cancelled then
		p.cancelled = true
		local down = p.tap.onDown
		if down then
			down(false)
		end
	end
end

local function bindInput()
	UserInputService.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType ~= Enum.UserInputType.Touch and io.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		if isOpen then
			downAt = io.Position
		end
		if not isOpen or press or sheet then
			return
		end
		local t = tapAt(io.Position)
		if not t then
			return
		end
		local scroll = t.scroll
		press = {
			tap = t,
			input = io,
			origin = Vector2.new(io.Position.X, io.Position.Y),
			canvas = if scroll then scroll.CanvasPosition else Vector2.zero,
			cancelled = false,
		}
		local down = t.onDown
		if down then
			down(true)
		end
	end)
	UserInputService.InputChanged:Connect(function(io: InputObject)
		local p = press
		if not p or p.cancelled then
			return
		end
		if io ~= p.input and io.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local travel = (Vector2.new(io.Position.X, io.Position.Y) - p.origin).Magnitude
		local scroll = p.tap.scroll
		local scrolled = if scroll then (scroll.CanvasPosition - p.canvas).Magnitude else 0
		if travel > TAP_SLOP_PX or scrolled > 2 then
			cancelPress()
		end
	end)
	UserInputService.InputEnded:Connect(function(io: InputObject)
		local p = press
		if not p or p.input ~= io then
			return
		end
		press = nil
		local tapped = not p.cancelled and tapAt(io.Position) == p.tap
		local down = p.tap.onDown
		if down then
			down(false)
		end
		if tapped and isOpen then
			-- On a page of the strip that is not the one in view: to it.
			local v = view
			local owner = if v and v.pageOf then v.pageOf(p.tap.gui) else nil
			if owner and owner ~= pageId then
				choosePage(owner)
			else
				p.tap.onTap()
			end
		end
	end)
end

------------------------------------------------------------------------

function Menu.isOpen(): boolean
	return isOpen
end

-- Open, or still going out: what is under it should not come back yet
-- (the top bar, the CARS button).
function Menu.covering(): boolean
	return isOpen or leaving
end

function Menu.page(): string
	return pageId
end

-- The group a page is in ("cars", "store", "settings"): the top bar's
-- button that stands for it.
function Menu.group(id: string?): string?
	return if id then groupOf[id] else nil
end

-- A page id, or a group's (the top bar's "store": its first page, TODAY,
-- every time: the shelf that changed is what the store opens on).
local function resolve(id: string?): string?
	if id and pages[id] then
		-- A page that is in no group (CASE) is not a screen: its group's
		-- first page, which is where the daily case now is.
		if not groupOf[id] then
			local first = tabsOf.store and tabsOf.store[1]
			return if first then first.id else nil
		end
		return id
	end
	local list = if id then tabsOf[id] else nil
	if list and list[1] then
		return list[1].id
	end
	return nil
end

-- Opens on `id`, a page or a group (or switches to it if open already).
function Menu.open(id: string?, opts: OpenOptions?)
	local g = gui
	if not g then
		return
	end
	local o: OpenOptions = opts or {}
	id = resolve(id)
	if id and pages[id] then
		if isOpen then
			choosePage(id)
			return
		end
		pageId = id
	end
	if isOpen then
		return
	end
	serial += 1
	isOpen = true
	leaving = false
	switched = o.switch == true
	openedAt = os.clock()
	g.Enabled = true
	HudLab.setCovered(true)
	page().shown()
	build(switched)
	tell(true)
	tellPage(pageId)
	if o.switch then
		-- The frame was on screen already: the world behind goes straight
		-- to this page's measure.
		stopScene()
		local dimTo, blurTo = backdrop()
		local d, b = dim, blur
		if d then
			d.BackgroundColor3 = page().dimColor or Color3.new(0, 0, 0)
			d.BackgroundTransparency = dimTo
		end
		if b then
			b.Size = blurTo
		end
	else
		scene(true, SCENE_IN)
	end
end

-- Closes: the pieces go back out and the world comes back, or, opened
-- over the garage, the garage takes the screen back at once.
function Menu.close()
	if not isOpen then
		return
	end
	isOpen = false
	leaving = true
	serial += 1
	local mine = serial
	closeSheet()
	tellPage(nil)
	local handBack = switched
	switched = false
	local function finish()
		if serial ~= mine then
			return -- opened again meanwhile
		end
		leaving = false
		dropView()
		dropCash()
		local g = gui
		if g then
			g.Enabled = false
		end
		stopScene()
		local d, b = dim, blur
		if d then
			d.BackgroundTransparency = 1
		end
		if b then
			b.Size = 0
		end
		HudLab.setCovered(false)
		tell(false)
	end
	if handBack then
		finish()
		return
	end
	local v = view
	local t = if v then v.outro() else 0
	scene(false, SCENE_OUT)
	task.delay(math.max(t, SCENE_OUT.Time), finish)
end

-- fn(true) as the menu takes the screen, fn(false) once it has given it
-- back.
-- fn(id) as the page showing changes, fn(nil) as the menu closes.
function Menu.watchPage(fn: (id: string?) -> ())
	table.insert(pageWatchers, fn)
end

function Menu.watch(fn: (open: boolean) -> ())
	table.insert(watchers, fn)
end

-- The car you are in changed, or a spawn's cooldown ended.
function Menu.refresh()
	refresh()
end

function Menu.start(h: Page.Hooks, remotes: Folder)
	hooks = h
	GarageSounds.start()
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaMenu"
	g.ResetOnSpawn = false
	-- Under Roblox's top bar, as the garage panel's gui: the layouts are
	-- drawn for that room, and their shades bleed past it.
	g.IgnoreGuiInset = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.DisplayOrder = DISPLAY_ORDER
	g.Enabled = false
	-- The world behind, dimmed edge to edge (under Roblox's top bar and
	-- into a notch's strip: UIKit.edgeToEdge).
	local d = Kit.frame(g, "Dim", Color3.new(0, 0, 0), 1)
	UIKit.edgeToEdge(d, g)
	d.ZIndex = 0
	d:SetAttribute("PassThrough", true)
	dim = d
	-- A tap outside the panels closes the menu (the owner, 2026-10-13: "i
	-- should also be able to leave the menu by clicking outside"): a clear
	-- button under everything the layout draws. The frames over it do not
	-- keep a tap from it, Active or not (a tap on a car card activated it
	-- and closed the menu; the owner, 2026-10-14), so it looks at what is
	-- under the tap itself, where it came down and where it let go: over a
	-- panel (Kit.panel's attribute) either time, the tap was for the panel
	-- (a drag down a list that lets go past it closed the menu, 2026-10-14).
	-- PassThrough: drawn but not in the way, so a list's
	-- finger scrolling (Parts.touchScroll) does not take it for a button
	-- over the list (it did, and only the rail scrolled the car menu; the
	-- owner's phone, 2026-10-14).
	local outside = Instance.new("TextButton")
	outside.Name = "Outside"
	outside.AutoButtonColor = false
	outside.BackgroundTransparency = 1
	outside.BorderSizePixel = 0
	outside.Text = ""
	UIKit.edgeToEdge(outside, g)
	outside.ZIndex = 0
	outside:SetAttribute("PassThrough", true)
	outside.Activated:Connect(function(io: InputObject)
		local hk = hooks
		if not (isOpen and not sheet and hk) then
			return
		end
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if pg then
			local down = downAt
			for _, at in { io.Position, down or io.Position } do
				for _, o in pg:GetGuiObjectsAtPosition(at.X, at.Y) do
					if o:GetAttribute("Panel") == true and o:IsDescendantOf(g) then
						return
					end
				end
			end
		end
		GarageSounds.play("tap")
		hk.close()
	end)
	outside.Parent = g
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	local b = Instance.new("BlurEffect")
	b.Name = "HajwalaMenuBlur"
	b.Size = 0
	-- Off while there is nothing to blur: on, a phone may still draw the
	-- whole screen again for it, all the way down the highway.
	b.Enabled = false
	b:GetPropertyChangedSignal("Size"):Connect(function()
		b.Enabled = b.Size > 0
	end)
	b.Parent = Lighting
	blur = b

	local shell: Page.Shell = {
		hooks = h,
		touch = touch,
		refresh = refresh,
		fill = fill,
		toast = toast,
		sound = GarageSounds.play,
		tap = function(target: GuiObject, scroll: ScrollingFrame?, onTap: () -> (), onDown: ((boolean) -> ())?)
			table.insert(taps, { gui = target, scroll = scroll, onTap = onTap, onDown = onDown })
		end,
		sheet = openSheet,
		item = openItem,
		busy = function()
			return sheet ~= nil or not isOpen
		end,
		showing = function()
			return if isOpen then pageId else nil
		end,
		relayout = function()
			if isOpen then
				build(false)
				-- The page's dim may have changed with its layout (TODAY's
				-- two looks).
				scene(true, SCENE_IN)
			end
		end,
		open = function(id: string)
			if isOpen and groupOf[id] then
				choosePage(id)
			end
		end,
		aside = function(on: boolean)
			local g = gui
			if g then
				g.Enabled = isOpen and not on
			end
			TopBar.setShown(not on)
			scene(isOpen and not on, if on then TweenInfo.new(0) else SCENE_IN)
		end,
	}
	pages.cars = Cars.new(shell, remotes)
	pages.plates = Plates.new(shell, remotes)
	pages.settings = Settings.new(shell)
	pages.today = Today.new(shell, remotes)
	pages.case = Daily.new(shell, remotes)
	if Passes.any() then
		pages.passes = Passes.new(shell, remotes)
	end
	for _, group in GROUPS do
		local list: { Types.TabDef } = {}
		local caseTab = Players.LocalPlayer:GetAttribute(CASE_TAB_ATTRIBUTE)
		for _, id in group.pages do
			local pg = pages[id]
			if pg and (id ~= "case" or (type(caseTab) == "string" and caseTab ~= "")) then
				table.insert(list, pg.tab)
				groupOf[id] = group.id
			end
		end
		tabsOf[group.id] = list
	end
	-- The store's funnel (ShopService's StoreSeen): told each time the
	-- store comes up from somewhere else.
	local inGroup: string? = nil
	Menu.watchPage(function(id: string?)
		local group = Menu.group(id)
		if group == "store" and inGroup ~= "store" then
			local seen = remotes:FindFirstChild("StoreSeen")
			if seen and seen:IsA("RemoteEvent") then
				seen:FireServer("open")
			end
		end
		inGroup = group
	end)
	bindInput()
	-- A PC's keyboard (Looks/Keys): the arrows pick a car as they go (it
	-- costs nothing); on PLATES they move a ring, since a tap there fits a
	-- plate. C is CUSTOMIZE on the car picked.
	keys = Keys.bind("Menu", {
		live = function()
			return isOpen and view ~= nil
		end,
		view = function()
			return view
		end,
		ctx = function()
			return ctxNow
		end,
		sheet = function()
			local sh = sheet
			return if sh then sh.ui else nil
		end,
		browse = function()
			return pageId == "cars"
		end,
		letters = {
			[Enum.KeyCode.C] = function()
				local c = ctxNow
				local fn = if c then c.act.customize else nil
				if fn and pageId == "cars" then
					fn()
				end
			end,
		},
	})

	-- A new screen size, Studio's phone mode or a new layout lays it out
	-- again; a new HUD finish or version redraws the coins to match it.
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if isOpen and g.AbsoluteSize ~= builtFor then
			build(not (os.clock() - openedAt < 0.3 and not switched))
		end
	end)
	-- The top row settling after the screen is up (a phone at the start,
	-- where the car menu opens on its own): the names and the cash beside
	-- Roblox's buttons go where the row now starts.
	TopBar.rowPlaced:Connect(function()
		if isOpen and TopBar.rowLeft() ~= builtRow then
			build(true)
		end
	end)
	for _, name in { "ForceTouch", "ScreenSim" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if isOpen then
				build(true)
			end
		end)
	end
	player:GetAttributeChangedSignal(Layouts.ATTRIBUTE):Connect(function()
		if isOpen then
			build(false)
		end
	end)
	-- Settings' layout, and the language picked on it (the menu redrawn in
	-- it, the owner's request of 2026-12-09).
	for _, name in { "SettingsLook", "Language" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if isOpen and pageId == "settings" then
				build(true)
				scene(true, SCENE_IN)
			end
		end)
	end
	for _, name in { "HudVariant", "HudLayout" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if isOpen then
				makeCash()
			end
		end)
	end
	player:GetAttributeChangedSignal("Cash"):Connect(refresh)
end

return Menu
