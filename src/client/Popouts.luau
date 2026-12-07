--!strict
-- The store's pop-outs (PopoutConfig says what they are and how quiet): a
-- slanted dark block that slides out from the screen's left edge under the
-- top row, as the block in the owner's pick (2026-11-12, concept drive_C's
-- left tab: "have the popouts come from here like this but for like store
-- packs and purchase reminders"): one line in sand gold, a light chip
-- hanging off its foot, and a thin line under it that runs down while it
-- stays. A tap opens the page it speaks of. It replaced the daily case's
-- pill (DailyPrompt, 2026-11-05), which sat under the top bar's middle in
-- the old look.
--
-- What it may say, each once a session and only when true:
--   case   DAILY CASE · FREE          today's free case is unopened
--   wish   <item> · BACK TODAY        a drop you starred is on the shelf
--   set    <set> · THIS WEEK          the featured set, not all owned
--   drops  NEW DROPS · TODAY          today's shelf has something you lack
--   pass   <pass> · R$ <price>        a pass you do not own
--
-- In Studio, set the LocalPlayer attribute PopoutNow to a kind ("case",
-- "wish", "set", "drops", "pass") to see that one at once; it says nothing
-- when that kind has nothing true to say.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local PopoutConfig = require(Shared:WaitForChild("PopoutConfig"))
local Cases = require(Shared:WaitForChild("Cases"))
local Store = require(Shared:WaitForChild("Store"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local ClearUi = require(script.Parent:WaitForChild("ClearUi"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))
local ScoreController = require(script.Parent:WaitForChild("ScoreController"))

local Popouts = {}

-- Reference pixels (Theme.ref), measured off the concept's tab: the block
-- as tall as the cash, its line in the title's lettering, the chip under
-- half its height and hanging a third of itself below the block's foot.
local K = {
	height = 52,
	title = 26,
	padLeft = 16,
	padRight = 16,
	chipH = 22,
	chipText = 13,
	chipX = 20,
	chipDrop = 8, -- how far the chip hangs below the block's foot
	lineY = 22, -- the line's distance under the block's foot
	lineShare = 0.62, -- its length, a share of the block's
	-- The block runs this far off the screen's edge, so no left end shows
	-- (a phone's notch strip is screen too).
	bleed = 260,
	-- Screen pixels kept under the top row's left column (TopBar.columnFoot:
	-- STORE and GARAGE as tiles at this edge, 2026-11-22), which the block
	-- would otherwise slide in behind.
	-- 10 until the column held three (the wrench, 2026-12-07): 4 keeps the
	-- block off the steering pad.
	columnClear = 4,
}

local PASS_ATTRIBUTE: { [string]: string } = { double = "PassDouble", vip = "PassVip" }

type Offer = { key: string, title: string, chip: string, tab: string }

local player = Players.LocalPlayer

local function now(): number
	return workspace:GetServerTimeNow()
end

local function csv(name: string): { string }
	return string.split(tostring(player:GetAttribute(name) or ""), ",")
end

local function owns(id: string): boolean
	return CosmeticsConfig.isStock(id) or table.find(csv("Cosmetics"), id) ~= nil
end

-- What each kind has to say now, or nil.
local OFFER: { [string]: () -> Offer? } = {
	case = function(): Offer?
		-- Only once the profile is in (CaseGrace is set with it).
		if player:GetAttribute("CaseGrace") == nil then
			return nil
		end
		local day = Cases.day(now())
		local ready = Cases.ready({
			streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
			last = tonumber(player:GetAttribute("CaseLast")),
			grace = player:GetAttribute("CaseGrace") ~= false,
		}, day)
		if not ready then
			return nil
		end
		return { key = `case:{day}`, title = Loc.t("popout.case"), chip = Loc.t("popout.free"), tab = "today" }
	end,
	wish = function(): Offer?
		local day = Store.day(now())
		local wished = csv("Wishlist")
		for _, id in Store.drops(day) do
			local item = CosmeticsConfig.find(id)
			if item and table.find(wished, id) and not owns(id) then
				return { key = `wish:{day}:{id}`, title = string.upper(item.name), chip = Loc.t("popout.back"), tab = "today" }
			end
		end
		return nil
	end,
	set = function(): Offer?
		local week = Store.week(now())
		local set = Store.featured(week)
		if not set or #Store.setMissing(set, owns) == 0 then
			return nil
		end
		return { key = `set:{week}`, title = string.upper(set.name), chip = Loc.t("popout.week"), tab = "today" }
	end,
	drops = function(): Offer?
		local day = Store.day(now())
		for _, id in Store.drops(day) do
			if not owns(id) then
				return { key = `drops:{day}`, title = Loc.t("popout.drops"), chip = Loc.t("popout.today"), tab = "today" }
			end
		end
		return nil
	end,
	pass = function(): Offer?
		for _, id in { "double", "vip" } do
			local pass = ShopConfig.passes[id]
			-- A pass not made yet (id 0) is not on sale; Studio shows it, as
			-- the PASSES page does.
			local onSale = pass ~= nil and (pass.passId ~= 0 or RunService:IsStudio())
			if pass and onSale and player:GetAttribute(PASS_ATTRIBUTE[id]) ~= true then
				return { key = `pass:{id}`, title = string.upper(pass.name), chip = `R$ {pass.robux}`, tab = "passes" }
			end
		end
		return nil
	end,
}

-- `open`: shows a store page by its tab's id. `blocked`: true while a menu
-- or the welcome covers the screen.
function Popouts.start(open: (tab: string) -> (), blocked: () -> boolean)
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaPopout"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- Out to the screen's very edge, over a notch's strip.
	gui.ClipToDeviceSafeArea = false
	gui.DisplayOrder = 14
	gui.Parent = player:WaitForChild("PlayerGui")

	local seen: { [string]: boolean } = {}
	local card: Frame? = nil
	local token = 0

	local function touch(): boolean
		return UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
	end

	local function screen(): Vector2
		local sim = player:GetAttribute("ScreenSim")
		if typeof(sim) == "Vector2" and RunService:IsStudio() then
			return sim
		end
		return gui.AbsoluteSize
	end

	-- Away at once (a menu has opened over it) or sliding back out.
	local function hide(slide: boolean)
		local c = card
		card = nil
		token += 1
		if not c then
			return
		end
		if not slide then
			c:Destroy()
			return
		end
		local w = c.AbsoluteSize.X / math.max(Theme.fit(touch(), screen()), 0.01)
		Motion.play(c, Theme.motion.panel, { Position = UDim2.fromOffset(-(w + K.bleed), c.Position.Y.Offset) })
		task.delay(Theme.motion.panel.seconds + 0.05, function()
			c:Destroy()
		end)
	end

	local function show(offer: Offer)
		hide(false)
		token += 1
		local mine = token
		local isTouch = touch()
		local s, room = Theme.fit(isTouch, screen())
		local root = Make.frame(gui, "Root")
		root.Size = UDim2.fromOffset(room.X, room.Y)
		Make.scale(root).Scale = s
		local top = math.floor(room.Y * (if isTouch then PopoutConfig.top.phone else PopoutConfig.top.pc))
		local columnFoot = TopBar.columnFoot()
		if columnFoot then
			top = math.max(top, math.ceil((columnFoot + K.columnClear - gui.AbsolutePosition.Y) / s))
		end
		local lean = Make.lean(K.height)

		local c = Make.frame(root, "Popout")
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, K.height)
		c.Position = UDim2.fromOffset(-(room.X * 0.6 + K.bleed), top)
		local back = Make.slant(c, "Back", K.height, Theme.color.block, Theme.alpha.block)
		back.Position = UDim2.fromOffset(-K.bleed, 0)
		back.Size = UDim2.new(1, K.bleed, 1, 0)
		local row = Make.frame(c, "Row")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, K.height)
		Make.pad(row, 0, lean + K.padRight, 0, K.padLeft)
		local title = Make.text(row, "Title", offer.title, Theme.type.hero, Theme.color.gold)
		title.TextSize = K.title
		title.AutomaticSize = Enum.AutomaticSize.X
		title.Size = UDim2.fromOffset(0, K.height)
		title.TextTruncate = Enum.TextTruncate.None

		-- The chip, hanging off the block's foot.
		local chip = Make.frame(c, "Chip")
		chip.AutomaticSize = Enum.AutomaticSize.X
		chip.Size = UDim2.fromOffset(0, K.chipH)
		chip.Position = UDim2.fromOffset(K.chipX, K.height - K.chipH + K.chipDrop)
		chip.ZIndex = 2
		local chipBack = Make.slant(chip, "Back", K.chipH, Theme.color.text, 0)
		chipBack.Size = UDim2.fromScale(1, 1)
		chipBack.ZIndex = 2
		local word = Make.text(chip, "Word", offer.chip, Theme.type.label, Theme.color.ink)
		word.TextSize = K.chipText
		word.AutomaticSize = Enum.AutomaticSize.X
		word.Size = UDim2.fromOffset(0, K.chipH)
		word.TextTruncate = Enum.TextTruncate.None
		word.ZIndex = 3
		local chipLean = Make.lean(K.chipH)
		Make.pad(word, 0, chipLean + 6, 0, chipLean + 6)

		-- The line: how long it stays.
		local track = Make.frame(c, "Stay", Theme.color.ground, 0.4)
		track.Position = UDim2.fromOffset(K.padLeft, K.height + K.lineY)
		track.Size = UDim2.new(K.lineShare, 0, 0, 2)
		local fill = Make.frame(track, "Fill", Theme.color.text, 0)
		fill.Size = UDim2.fromScale(1, 1)

		-- The whole block is the button (the chip and the line with it).
		local hit = Instance.new("TextButton")
		hit.Name = "Open"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.Position = UDim2.fromOffset(-K.bleed, 0)
		hit.Size = UDim2.new(1, K.bleed, 1, K.chipDrop)
		hit.ZIndex = 5
		hit.Parent = c
		hit.Activated:Connect(function()
			if token ~= mine then
				return
			end
			Sound.play("select")
			hide(false)
			open(offer.tab)
		end)

		card = c
		seen[offer.key] = true
		c.Destroying:Once(function()
			root:Destroy()
		end)
		Motion.play(c, Theme.motion.panel, { Position = UDim2.fromOffset(0, top) })
		TweenService:Create(fill, TweenInfo.new(PopoutConfig.stay, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
		task.delay(PopoutConfig.stay, function()
			if token == mine then
				hide(true)
			end
		end)
	end

	-- The first kind, in the config's order, with something unsaid to say.
	local function nextOffer(): Offer?
		for _, kind in PopoutConfig.kinds do
			local f = OFFER[kind]
			local offer = if f then f() else nil
			if offer and not seen[offer.key] then
				return offer
			end
		end
		return nil
	end

	local function covered(): boolean
		return blocked() or ClearUi.on() or player:GetAttribute("GarageOpen") == true
	end

	if RunService:IsStudio() then
		player:GetAttributeChangedSignal("PopoutNow"):Connect(function()
			local kind = player:GetAttribute("PopoutNow")
			local f = if type(kind) == "string" then OFFER[kind] else nil
			local offer = if f then f() else nil
			if offer then
				show(offer)
			end
		end)
	end

	task.spawn(function()
		local quiet = 0
		local shownAny = false
		local lastGone = 0
		local was = false
		while gui.Parent do
			local dt = task.wait(0.5)
			local up = card ~= nil
			if was and not up then
				lastGone = os.clock()
			end
			was = up
			if covered() then
				quiet = 0
				if up then
					hide(false)
				end
			elseif ScoreController.state.active then
				-- Never over a slide; one already out stays its time.
				quiet = 0
			else
				quiet += dt
			end
			local due = if shownAny then os.clock() - lastGone >= PopoutConfig.gap and quiet >= 3 else quiet >= PopoutConfig.firstDelay
			if not up and due then
				local offer = nextOffer()
				if offer then
					shownAny = true
					show(offer)
				end
			end
		end
	end)
end

return Popouts
