--!strict
-- The store's CASE, the daily case (docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Daily case"; the owner, 2026-11-05: "Daily case with streak. Straight
-- D1/D7 mechanic"). Free, one a day, in the frame every screen shares; a
-- page of the store since 2026-11-11 (it was the menu's DAILY), with
-- TODAY's first block calling it while it is unopened.
--   * CASE: the week's streak across the stage (day 7 is Rare or better),
--     today's odds by tier down the column (shown though a free case need
--     not show them: a case players trust), and OPEN. The server rolls
--     (CaseService); here the sealed case shakes, its lid goes, and what it
--     rolled comes up as a reveal by its tier (client Reveal), then the
--     drop: its tier, NEW or the scrap a duplicate gave, the VIP's cash,
--     and PUT IT ON MY CAR when you are driving. Until 2026-11-11 a reel
--     spun and landed on the drop; ref/garage-store-presentation.md §9:
--     "Never use a slot-machine or wheel visual", and a sealed toolbox in
--     its place.
--   * SCRAP: every item the case holds with what it costs in scrap; one not
--     owned and affordable crafts on a second tap (nothing is spent from a
--     single tap).
-- What the server has (streak, last day, scrap) comes from attributes it
-- sets; the day is the server's clock (GetServerTimeNow), so a phone set to
-- the wrong date cannot move it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cases = require(Shared:WaitForChild("Cases"))
local CaseReel = require(Shared:WaitForChild("CaseReel"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))

local Client = script.Parent.Parent
-- The overhaul (2026-11-11): the week, the case and the tiers are drawn
-- from the theme (client UI): the week is a progress track with a medal at
-- day 7, the tiers are cards marked by shape as well as colour.
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local TierMark = require(UI:WaitForChild("Components"):WaitForChild("TierMark"))
local ProgressTrack = require(UI:WaitForChild("Components"):WaitForChild("ProgressTrack"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))
local ItemArt = require(Looks:WaitForChild("ItemArt"))
local Reveal = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("RevealPlayer"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local Sky = require(Client:WaitForChild("Sky"))
local CaseLook = require(Client:WaitForChild("CaseLook"))
local CaseFx = require(Client:WaitForChild("CaseFx"))
local CaseResult = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("CaseResult"))
local CaseTop = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("CaseTop"))
local StoreCase = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("StoreCase"))
local StoreScreen = require(Client:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("Store"))
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Daily = {}

-- Opens today's case from anywhere in the menu (the store's TODAY: the
-- owner, 2026-11-19, of the toolbox there: "just have it go from the main
-- page to the actual case opening page we built before. skip the odds etc").
-- Set once the page exists; false when there is nothing to open (today's is
-- taken, one is opening).
Daily.open = nil :: (() -> boolean)?

local function showTier(rolled: string): string
	local forced = if game:GetService("RunService"):IsStudio() then Players.LocalPlayer:GetAttribute("CaseTier") else nil
	return if type(forced) == "string" and CaseConfig.tierColors[forced] then forced else rolled
end

-- Plays the owner's CaseOpening module in its scene, with the game held off
-- around it: the menu and top bar aside, the car camera stood off
-- (CameraRig.HELD), the player's sky held (Sky resets the hour and brightness
-- the module sets), and the world's own grading, sun shafts, focus, blur and
-- haze off (the sunset grade turned the bench's room red, 2026-11-17).
-- Everything is put back on COLLECT, before `data.onCollect` runs. The
-- screen goes through black on the way in and on the way out (CaseFx), and
-- the show around the opening plays with it: sounds, light in the drop's
-- tier colour, sparks.
local function playOpening(module: ModuleScript, scene: Instance, data: { [string]: any })
	local CaseOpening = (require :: any)(module)
	local player = game:GetService("Players").LocalPlayer
	local shell = data.shell
	data.shell = nil
	-- The room in layers around the owner's scene (CaseLook: painted room
	-- and bench, the lights to the painting), put back on COLLECT.
	local lookInfo = data.look
	data.look = nil
	local show = CaseFx.open(CaseOpening) -- to black; the opening's clock held
	Sky.indoors("case", true)
	local leave: (() -> ())?, stage: CaseLook.Stage? = nil, nil
	if lookInfo then
		leave, stage = CaseLook.enter(scene, CaseOpening)
	end
	local off: { [Instance]: boolean } = {}
	for _, fx in Lighting:GetChildren() do
		if (fx:IsA("ColorCorrectionEffect") or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect") or fx:IsA("BlurEffect") or fx:IsA("BloomEffect")) and fx.Enabled and string.sub(fx.Name, 1, 5) ~= "Case_" then
			off[fx] = true
			fx.Enabled = false
		end
	end
	local air = Lighting:FindFirstChildOfClass("Atmosphere")
	local density = air and air.Density
	if air then
		air.Density = 0
	end
	Sky.hold(true)
	player:SetAttribute("CameraHeld", true)
	if shell then
		shell.aside(true)
	end
	local collect = data.onCollect
	local topDown: (() -> ())? = nil
	local leaving, left = false, false
	data.onCollect = function()
		-- (Whoever calls this stops the opening when it returns: a second
		-- tap waits for the first to be through the black.)
		if leaving then
			while not left do
				task.wait()
			end
			return
		end
		leaving = true
		show.close(function()
			if topDown then
				topDown()
				topDown = nil
			end
			if leave then
				leave()
			end
			for fx in off do
				if fx.Parent then
					(fx :: any).Enabled = true
				end
			end
			if air and density then
				air.Density = density
			end
			Sky.hold(false)
			player:SetAttribute("CameraHeld", nil)
			if shell then
				shell.aside(false)
			end
			if collect then
				collect()
			end
			-- (After the opening is stopped, which puts back the light it found.)
			task.defer(Sky.indoors, "case", false)
		end)
		left = true
	end
	local goneBack: (() -> ())? = nil
	data.card = CaseResult.new(data.result, function()
		if goneBack then
			goneBack()
		end
	end)
	local ctrl = CaseOpening.Play(scene, data)
	show.play(ctrl, stage, if lookInfo then lookInfo.tier else "common", if lookInfo then lookInfo.reel else nil)
	-- What every screen wears (CaseTop: the name, the cash, BACK at the
	-- bottom left until the result is up).
	-- BACK closes the opening as COLLECT does: the drop is already granted,
	-- this only skips the rest of the show.
	topDown, goneBack = CaseTop.show(function()
		data.onCollect()
		ctrl:Stop()
	end)
end

-- The LocalPlayer attribute that brings back the page as a fan of tier
-- cards over the open toolbox, reached from TODAY by the toolbox flying to it
-- (UI/Screens/StoreCase, UI/CaseFlight: built 2026-11-19 to the owner's pick
-- of the concepts store6/open_mid and open_end, and dropped the same day on
-- sight: "looks shitty right now, actually just have it go from the main
-- page to the actual case opening page"). Set to "fan" for that; unset, the
-- page is the store's panel as before and TODAY's toolbox opens the case.
local LOOK_ATTRIBUTE = "StoreCase"

local VIEWS: { Types.ViewDef } = {
	{ id = "case", label = "CASE" },
	{ id = "scrap", label = "SCRAP" },
}

-- The reveal can be tapped away; if it never reports back, the page stops
-- waiting for it after this.
local REVEAL_WAIT = 8
-- The craft's second tap must come within this.
local ARM_SECONDS = 3

local MESSAGES: { [string]: string } = {
	claimed = "Today's case is open already. Come back tomorrow",
	owned = "You own that already",
	scrap = "Not enough scrap",
	unavailable = "The case is unavailable right now. Try again in a moment",
	busy = "One moment, then try again",
	unknown = "That can't be crafted",
}

local CATEGORY_WORDS: { [string]: string } = {
	paint = "PAINT",
	finish = "FINISH",
	rims = "RIMS",
	head = "HEADLIGHTS",
	tail = "TAIL LIGHTS",
	decal = "DECAL",
	exhaust = "EXHAUST",
	tint = "WINDOW TINT",
	flame = "FLAMES",
}

-- The drawn case's colours: the painted toolbox's red and its steel
-- fittings (Make.art.toolbox, sampled from the picture).
local CASE_RED = Color3.fromRGB(196, 52, 44)
local CASE_STEEL = Color3.fromRGB(196, 190, 184)
-- What the case gave, standing in the opened case until the page is left:
-- the open case was an empty faded box with the drop only named under it
-- (seen in the emulator, 2026-11-12). Its side against the case's height,
-- and how much of it stays down behind the case's front wall. It is put
-- there, not animated: the reveal card has just played.
-- (0.8 and 0.35 first: the case's wall cut a ball's middle off.)
local WON_SIDE = 0.75
local WON_SUNK = 0.25
-- The categories whose picture is a ball (the reveal card's rule).
local WON_ROUND: { [string]: boolean } = { paint = true, tint = true, rims = true, head = true, tail = true }

type Drop = { item: string, tier: string, duplicate: boolean, scrap: number, cash: number }

local function tierColor(tier: string): Color3
	return TierMark.color(tier)
end

local function tierName(tier: string): string
	return CaseConfig.tierNames[tier] or string.upper(tier)
end

local function percent(p: number): string
	if p == 0 then
		return "—"
	elseif p < 1 then
		return string.format("%.2f%%", p)
	elseif math.abs(p - math.floor(p + 0.5)) < 0.005 then
		return string.format("%d%%", math.floor(p + 0.5))
	end
	return string.format("%.1f%%", p)
end

-- The item's colour on a tile: its own (paint, rims, lights) or its tier's.
local function swatch(tile: GuiObject, id: string)
	local item = CosmeticsConfig.find(id)
	local tier = Cases.tierOf(id) or "common"
	tile.BackgroundColor3 = if item and item.color then item.color else tierColor(tier):Lerp(Theme.color.panel, 0.55)
	local edge = tile:FindFirstChildOfClass("UIStroke") or Make.stroke(tile, tierColor(tier), Theme.stroke.picked, 0)
	edge.Color = tierColor(tier)
end

-- A tier's picture on its odds card: its mark, large, on the tier's colour
-- deep in the dusk.
local function tierArt(tile: Frame, tier: string)
	local c = tierColor(tier)
	tile.BackgroundColor3 = c:Lerp(Theme.color.panel, 0.78)
	tile.BackgroundTransparency = 0
	local mark = TierMark.new(tile, tier, 30)
	mark.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Position = UDim2.fromScale(0.5, 0.5)
	-- (Its item count went: it sat under the mark in a tile too small for
	-- both, and the card already says the tier and its odds.)
end

function Daily.new(shell: Page.Shell, remotes: Folder): Page.Page
	local player = Players.LocalPlayer
	local view = "case"
	local rolling = false
	local drop: Drop? = nil
	local pickedCraft = ""
	local armedAt = 0
	-- The stage's hooks, set while it is drawn.
	local stageSpin: ((d: Drop) -> ())? = nil
	-- "fan": the page as drawn now, and whether its next build is the page
	-- coming into view (its tiers fly out then).
	local built: StoreCase.Built? = nil
	local arriveNext = false

	-- Whether the page draws itself (the "fan" look, on the store's rail).
	-- Its SCRAP view keeps the store's own panel and list.
	local function staged(): boolean
		return StoreScreen.strip() and player:GetAttribute(LOOK_ATTRIBUTE) == "fan"
	end

	local function now(): number
		return workspace:GetServerTimeNow()
	end

	local function state(): Cases.State
		return {
			streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
			last = tonumber(player:GetAttribute("CaseLast")),
			grace = player:GetAttribute("CaseGrace") ~= false,
		}
	end

	local function ready(): boolean
		return Cases.ready(state(), Cases.day(now()))
	end

	-- The streak and cycle day the next open would be (or today's, if open).
	local function nextDay(): (number, number)
		local st = state()
		if not ready() then
			return st.streak, Cases.cycleDay(st.streak)
		end
		local _, nxt = Cases.claim(st, Cases.day(now()))
		return nxt.streak, Cases.cycleDay(nxt.streak)
	end

	local function scrap(): number
		return tonumber(player:GetAttribute("Scrap")) or 0
	end

	local function owns(id: string): boolean
		local csv = tostring(player:GetAttribute("Cosmetics") or "")
		return table.find(string.split(csv, ","), id) ~= nil
	end

	local function countdown(): string
		local s = math.floor(Cases.untilNext(now()))
		local h, m = s // 3600, (s % 3600) // 60
		return if h > 0 then `{h}h {m}m` else `{m}m {s % 60}s`
	end

	local function invoke(what: string, a: any?): any
		local fn = remotes:FindFirstChild("CaseAction")
		if not fn or not fn:IsA("RemoteFunction") then
			return { status = "unavailable" }
		end
		local ok, reply = pcall(function()
			return fn:InvokeServer(what, a)
		end)
		return if ok and type(reply) == "table" then reply else { status = "unavailable" }
	end

	local function allItems(): { string }
		local out: { string } = {}
		for i = #CaseConfig.tiers, 1, -1 do
			for _, id in Cases.pool(CaseConfig.tiers[i]) do
				table.insert(out, id)
			end
		end
		return out
	end

	local function itemName(id: string): string
		local item = CosmeticsConfig.find(id)
		return if item then item.name else id
	end

	-- (True once it is on the car.)
	local function equipDrop(): boolean
		local d = drop
		local carId = shell.hooks.current()
		local item = if d then CosmeticsConfig.find(d.item) else nil
		local fn = remotes:FindFirstChild("CosmeticsAction")
		if not d or not carId or not item or not fn or not fn:IsA("RemoteFunction") then
			return false
		end
		local ok, reply = pcall(function()
			return fn:InvokeServer("equip", carId, item.category, d.item)
		end)
		local fitted = ok and type(reply) == "table" and reply.status == "done"
		if fitted then
			shell.sound("fit")
			shell.toast(`{item.name} is on your car`, "done")
		else
			shell.sound("error")
			shell.toast("Couldn't fit it. Try in the garage", "error")
		end
		drop = nil
		shell.refresh()
		return fitted
	end

	local function openCase()
		if rolling or not ready() then
			return
		end
		rolling = true
		drop = nil
		shell.refresh()
		local reply = invoke("open")
		if reply.status ~= "done" or type(reply.item) ~= "string" or type(reply.tier) ~= "string" then
			rolling = false
			shell.sound("error")
			shell.toast(MESSAGES[reply.status] or MESSAGES.unavailable, "error")
			shell.refresh()
			return
		end
		local d: Drop = {
			item = reply.item,
			tier = reply.tier,
			duplicate = reply.duplicate == true,
			scrap = tonumber(reply.scrap) or 0,
			cash = tonumber(reply.cash) or 0,
		}
		-- The server has rolled and granted. Nothing here changes what was
		-- won. The owner's case opening (2026-11-18,
		-- design_handoff_roblox_case_opening 2: ReplicatedStorage.CaseOpening,
		-- played in workspace.CaseScene): the latches let go, the lid opens
		-- and what the case holds runs past over it on a reel (2026-12-25,
		-- Shared.CaseReel) that stops on the drop, which comes to the front
		-- with its result under it (UI/Screens/CaseResult); EQUIP puts it on the car there and then,
		-- COLLECT closes. The menu stands aside meanwhile, and what of the
		-- game's own light would fight the scene's is held off (playOpening).
		local scene = Workspace:FindFirstChild("CaseScene")
		local opening = ReplicatedStorage:FindFirstChild("CaseOpening")
		if scene and opening and opening:IsA("ModuleScript") then
			local done, equipped = false, false
			local item = CosmeticsConfig.find(d.item)
			-- (Studio: the LocalPlayer attribute CaseTier names a tier to play
			-- the opening in instead, on an item of that tier, for seeing a
			-- legendary's without rolling one; the drop granted, and what EQUIP
			-- fits, stay what was rolled.)
			local tier, seen = showTier(d.tier), d.item
			if tier ~= d.tier then
				seen = Cases.pick(tier, math.random()) or d.item
			end
			local rng = Random.new()
			local reel = CaseReel.build(seen, Cases.odds(Cases.cycleDay(tonumber(reply.streak) or 1)), function(): number
				return rng:NextNumber()
			end)
			local kind = CosmeticsConfig.find(seen)
			playOpening(opening, scene, {
				shell = shell,
				look = { tier = tier, reel = reel },
				result = {
					name = itemName(seen),
					tier = tier,
					kind = if kind then CATEGORY_WORDS[kind.category :: string] else nil,
					scrap = if d.duplicate then d.scrap else nil,
					fits = item ~= nil and shell.hooks.current() ~= nil,
					equip = function(): boolean
						drop = d
						equipped = equipDrop()
						return equipped
					end,
				},
				onCollect = function()
					done = true
				end,
			})
			while not done do
				task.wait(0.05)
			end
			rolling = false
			-- (While the limit is off for testing the page goes straight back
			-- to OPEN: the drop standing in the case would hold the button.)
			drop = if equipped or CaseConfig.unlimited then nil else d
			shell.refresh()
			return
		end
		-- No CaseScene in this place: the case shakes and opens on the stage,
		-- then the drop's reveal by tier.
		local spin = stageSpin
		if spin then
			spin(d)
			task.wait(GarageConfig.reveal.boxSeconds)
		end
		shell.sound("buy")
		local gone = false
		local item = CosmeticsConfig.find(d.item)
		Reveal.show({
			tier = d.tier,
			name = itemName(d.item),
			line = if d.duplicate then `DUPLICATE  +{d.scrap} SCRAP` else nil,
			round = item ~= nil and (item.category == "paint" or item.category == "tint" or item.category == "rims" or item.category == "head" or item.category == "tail"),
			draw = function(tile: Frame)
				if item then
					local neutral = Color3.fromRGB(228, 226, 220)
					ItemArt.draw(tile, item, { factory = neutral, paint = neutral, touch = shell.touch() })
				else
					swatch(tile, d.item)
				end
			end,
			onDone = function()
				gone = true
			end,
		})
		local t0 = os.clock()
		while not gone and os.clock() - t0 < REVEAL_WAIT do
			task.wait(0.05)
		end
		rolling = false
		drop = d
		shell.refresh()
	end

	Daily.open = function(): boolean
		if rolling or not ready() then
			return false
		end
		task.spawn(openCase)
		return true
	end

	local function craft()
		local id = pickedCraft
		local tier = Cases.tierOf(id)
		if not tier or owns(id) or scrap() < Cases.craftCost(tier) then
			return
		end
		if os.clock() - armedAt > ARM_SECONDS then
			armedAt = os.clock()
			shell.sound("tap")
			shell.refresh()
			task.delay(ARM_SECONDS, function()
				shell.refresh()
			end)
			return
		end
		armedAt = 0
		local reply = invoke("craft", id)
		if reply.status == "done" then
			shell.sound("buy")
			shell.toast(`Crafted {itemName(id)}`, "done")
		else
			shell.sound("error")
			shell.toast(MESSAGES[reply.status] or MESSAGES.unavailable, "error")
		end
		shell.fill()
		shell.refresh()
	end

	local function tierEntry(tier: string, pct: number): Types.Entry
		return {
			key = tier,
			slot = nil,
			name = tierName(tier),
			price = 0,
			rare = tier == "legendary",
			shape = "row",
			fades = false,
			draw = function(tile: Frame)
				tierArt(tile, tier)
			end,
			chip = percent(pct),
			tier = tier,
		}
	end

	local function itemEntry(id: string): Types.Entry
		local item = CosmeticsConfig.find(id)
		return {
			key = id,
			slot = nil,
			name = itemName(id),
			price = 0,
			rare = (Cases.tierOf(id) or "") == "legendary",
			shape = "row",
			fades = false,
			draw = function(tile: Frame)
				swatch(tile, id)
			end,
			chip = if item then CATEGORY_WORDS[item.category :: string] else nil,
			tier = Cases.tierOf(id),
		}
	end

	local page: Page.Page
	page = {
		tab = { id = "case", label = "CASE", arabic = "صندوق", icon = Parts.ICON.decal },
		blur = 16,
		dim = 0.5,
		views = function()
			-- ("fan": the CASE view draws the two tabs itself.)
			return if staged() and view == "case" then {} else VIEWS
		end,
		view = function()
			return view
		end,
		setView = function(id: string)
			if id ~= view and (id == "case" or id == "scrap") then
				view = id
				local own = staged() and view == "case"
				page.footless, page.bleed = own, own
				shell.fill()
				shell.refresh()
			end
		end,
		-- (A line over each list, "Day 3 of 7 · 5-day streak · today's
		-- odds" and what scrap is, went with the menu's other small lines:
		-- the owner, 2026-11-09, Page.STAT_ROW. The week's boxes show the
		-- day, the sub-tab says SCRAP and the subject's chip how much.)
		note = function()
			return nil
		end,
		entries = function()
			local out: { Types.Entry } = {}
			if view == "scrap" then
				for _, id in allItems() do
					table.insert(out, itemEntry(id))
				end
				return out
			end
			local _, d = nextDay()
			local odds = Cases.odds(d)
			for i = #CaseConfig.tiers, 1, -1 do
				local tier = CaseConfig.tiers[i]
				table.insert(out, tierEntry(tier, odds[tier]))
			end
			return out
		end,
		stateOf = function(e: Types.Entry): Types.EntryState
			if view == "scrap" then
				local tier = Cases.tierOf(e.key) or "common"
				local mine = owns(e.key)
				return {
					chosen = e.key == pickedCraft,
					disabled = false,
					word = if mine then "✓ OWNED" else `{Cases.craftCost(tier)} SCRAP`,
					kind = if mine then "owned" else "note",
				}
			end
			local _, d = nextDay()
			return { chosen = false, disabled = false, word = percent(Cases.odds(d)[e.key] or 0), kind = "note" }
		end,
		tap = function(e: Types.Entry)
			if view == "scrap" and pickedCraft ~= e.key then
				pickedCraft = e.key
				armedAt = 0
				shell.sound("tap")
				shell.refresh()
			end
		end,
		foot = function(): Types.Foot
			if view == "scrap" then
				local id = pickedCraft
				local tier = Cases.tierOf(id)
				if not tier then
					return { name = "", rare = false, action = "oncar", price = 0, label = "PICK AN ITEM" }
				end
				local cost = Cases.craftCost(tier)
				local name = itemName(id)
				if owns(id) then
					return { name = name, rare = false, action = "oncar", price = 0, label = "✓ OWNED" }
				elseif scrap() < cost then
					return { name = name, rare = false, action = "oncar", price = 0, label = `NEED {cost} SCRAP` }
				end
				local armed = os.clock() - armedAt <= ARM_SECONDS
				return { name = name, rare = tier == "legendary", action = "buy", price = 0, label = if armed then "TAP AGAIN TO CRAFT" else `CRAFT  ·  {cost} SCRAP` }
			end
			if rolling then
				return { name = "DAILY CASE", rare = false, action = "wait", price = 0, label = "OPENING…" }
			end
			local d = drop
			if d then
				local item = CosmeticsConfig.find(d.item)
				local name = itemName(d.item)
				if shell.hooks.current() and item then
					return { name = name, rare = d.tier == "legendary", action = "buy", price = 0, label = "PUT IT ON MY CAR" }
				end
				return { name = name, rare = d.tier == "legendary", action = "oncar", price = 0, label = "IN YOUR GARAGE" }
			end
			if ready() then
				return { name = "DAILY CASE", rare = false, action = "buy", price = 0, label = "OPEN TODAY'S CASE" }
			end
			return { name = "DAILY CASE", rare = false, action = "oncar", price = 0, label = `NEXT CASE IN {countdown()}` }
		end,
		action = function()
			if view == "scrap" then
				task.spawn(craft)
			elseif drop then
				task.spawn(equipDrop)
			elseif ready() then
				task.spawn(openCase)
			end
		end,
		subject = function()
			local d = drop
			if d and view == "case" then
				return itemName(d.item), tierName(d.tier)
			end
			return "DAILY CASE", if view == "scrap" then `{scrap()} SCRAP` else "FREE · EVERY DAY"
		end,
		starred = function()
			return nil
		end,
		star = function() end,
		form = function()
			if not (staged() and view == "case") then
				return nil
			end
			return function(parent: Frame, width: number, _shade: boolean, _scroller: string?, height: number?): Types.Form
				local tiers: { StoreCase.Tier } = {}
				for _, tier in CaseConfig.tiers do
					table.insert(tiers, { key = tier, name = tierName(tier), color = tierColor(tier) })
				end
				local arrive = arriveNext
				arriveNext = false
				local made = StoreCase.build(parent, width, height, {
					touch = shell.touch(),
					title = "DAILY CASE",
					chip = function(): string
						local d = drop
						if d and not rolling then
							return `{string.upper(itemName(d.item))}  ·  {if d.duplicate then `+{d.scrap} SCRAP` else "NEW"}`
						end
						return if ready() then "FREE - EVERY DAY" else `NEXT CASE IN {countdown()}`
					end,
					tiers = tiers,
					chance = function(key: string): string
						local _, d = nextDay()
						return percent(Cases.odds(d)[key] or 0)
					end,
					days = CaseConfig.cycleDays,
					streak = function(): (number, number?)
						local open = ready()
						local _, today = nextDay()
						return if open then today - 1 else today, if open then today else nil
					end,
					views = { { id = "case", label = "CASE" }, { id = "scrap", label = "SCRAP" } },
					view = view,
					setView = function(id: string)
						shell.sound("tab")
						page.setView(id)
					end,
					foot = function()
						local f = page.foot()
						return { text = f.label or "", enabled = f.action == "buy" }
					end,
					act = function()
						shell.sound("tap")
						page.action()
					end,
					arrive = arrive,
					busy = shell.busy,
				})
				built = made
				return { root = made.root, fills = true }
			end
		end,
		stage = function(frame: Frame, touch: boolean): Page.Stage
			local holder = Make.frame(frame, "Case")
			holder.Size = UDim2.fromScale(1, 1)
			holder.ClipsDescendants = true
			local days = CaseConfig.cycleDays
			local size = frame.AbsoluteSize
			local scale = 1
			local us = frame:FindFirstAncestorWhichIsA("GuiObject")
			while us and not us:FindFirstChildOfClass("UIScale") do
				us = us.Parent :: any
			end
			local found = us and us:FindFirstChildOfClass("UIScale")
			if found then
				scale = found.Scale
			end
			local w = math.max(size.X / scale, 120)

			-- The week: a track to day 7's medal (Rare or better).
			local track = ProgressTrack.new(holder, {
				-- Room at the ends for day 7's medal, a square on its corner.
				width = w - 28,
				steps = days,
				medals = { [days] = tierColor(CaseConfig.floorTier) },
			})
			track.root.AnchorPoint = Vector2.new(0.5, 0)
			track.root.Position = UDim2.new(0.5, 0, 0, 4)

			-- The case: a sealed toolbox, its lid on while today's waits.
			local tileW = if touch then 64 else 84
			local caseW = math.floor(math.clamp(w * 0.62, tileW * 2.2, tileW * 4.2))
			local caseH = math.floor(caseW * 0.5)
			local box = Make.frame(holder, "Box")
			box.AnchorPoint = Vector2.new(0.5, 0.5)
			box.Position = UDim2.fromScale(0.5, 0.5)
			box.Size = UDim2.fromOffset(caseW, caseH + math.floor(caseH * 0.5))
			local gold = Theme.color.gold
			-- The toolbox's red and steel, off the painted one on TODAY
			-- (Make.art.toolbox): this page drew a brown and gold box, a
			-- different case from the one the shelf promises (seen side by
			-- side in the emulator, 2026-11-12). It stays drawn: its lid
			-- lifts as it opens.
			local red, redLid, steel = CASE_RED, CASE_RED:Lerp(Color3.new(0, 0, 0), 0.22), CASE_STEEL
			local body = Make.frame(box, "Body", red, 0)
			body.AnchorPoint = Vector2.new(0.5, 1)
			body.Position = UDim2.fromScale(0.5, 1)
			body.Size = UDim2.fromOffset(caseW, caseH)
			Make.corner(body, Theme.radius.md)
			Make.stroke(body, redLid, Theme.stroke.hair, 0)
			local band = Make.frame(body, "Band", Theme.color.ground, 0.6)
			band.Position = UDim2.fromScale(0, 0.42)
			band.Size = UDim2.new(1, 0, 0, math.max(3, math.floor(caseH * 0.07)))
			local latch = Make.frame(body, "Latch", steel, 0)
			latch.AnchorPoint = Vector2.new(0.5, 0)
			latch.Position = UDim2.new(0.5, 0, 0, -2)
			latch.Size = UDim2.fromOffset(math.floor(caseW * 0.14), math.floor(caseH * 0.3))
			Make.corner(latch, 4)
			local lid = Make.frame(box, "Lid", redLid, 0)
			lid.AnchorPoint = Vector2.new(0.5, 1)
			local lidHome = UDim2.new(0.5, 0, 1, -caseH + 4)
			lid.Position = lidHome
			lid.Size = UDim2.fromOffset(caseW + 10, math.floor(caseH * 0.3))
			Make.corner(lid, Theme.radius.sm)
			Make.stroke(lid, red, Theme.stroke.hair, 0.2)
			local handle = Make.frame(box, "Handle")
			handle.AnchorPoint = Vector2.new(0.5, 1)
			handle.Position = UDim2.new(0.5, 0, 1, -caseH - math.floor(caseH * 0.26))
			handle.Size = UDim2.fromOffset(math.floor(caseW * 0.3), math.floor(caseH * 0.22))
			Make.corner(handle, Theme.radius.sm)
			Make.stroke(handle, steel:Lerp(Theme.color.ground, 0.35), 3, 0)
			local glowIn = Make.image(box, "Glow", Make.art.spot, gold, 1)
			glowIn.AnchorPoint = Vector2.new(0.5, 0.5)
			glowIn.Position = UDim2.new(0.5, 0, 1, -caseH)
			glowIn.Size = UDim2.fromOffset(caseW, caseW)
			glowIn.ZIndex = 0

			local openToken = 0
			local function setSealed(sealed: boolean)
				openToken += 1
				box.Rotation = 0
				box.Position = UDim2.fromScale(0.5, 0.5)
				lid.Position = lidHome
				lid.Rotation = 0
				lid.Visible = sealed
				handle.Visible = sealed
				latch.Visible = sealed
				glowIn.ImageTransparency = 1
				body.BackgroundTransparency = if sealed then 0 else 0.35
			end

			stageSpin = function(d: Drop)
				setSealed(true)
				local mine = openToken
				local seconds = GarageConfig.reveal.boxSeconds
				glowIn.ImageColor3 = tierColor(d.tier)
				local calm = Motion.calm()
				task.spawn(function()
					local t0 = os.clock()
					local rng = Random.new()
					while openToken == mine and box.Parent do
						local a = (os.clock() - t0) / seconds
						if a >= 1 then
							break
						end
						if not calm then
							-- Harder as it comes to the end.
							local r = 1 + 4 * a
							box.Rotation = rng:NextNumber(-r, r) * 0.6
							box.Position = UDim2.new(0.5, rng:NextNumber(-r, r), 0.5, rng:NextNumber(-r, r))
						end
						glowIn.ImageTransparency = 1 - 0.5 * a
						task.wait()
					end
					if openToken ~= mine or not box.Parent then
						return
					end
					-- The lid goes: up, turning, away.
					box.Rotation = 0
					box.Position = UDim2.fromScale(0.5, 0.5)
					latch.Visible = false
					handle.Visible = false
					body.BackgroundTransparency = 0.35
					Motion.play(lid, Theme.motion.pop, { Position = lidHome + UDim2.fromOffset(caseW * 0.2, -caseH * 1.3), Rotation = 24, BackgroundTransparency = 1 })
					Motion.play(glowIn, Theme.motion.pop, { Size = UDim2.fromOffset(caseW * 2.2, caseW * 2.2), ImageTransparency = 1 })
					task.delay(Theme.motion.pop.seconds + 0.05, function()
						if openToken == mine and lid.Parent then
							lid.Visible = false
							lid.BackgroundTransparency = 0
							glowIn.Size = UDim2.fromOffset(caseW, caseW)
						end
					end)
				end)
			end

			-- The drop, in the opened case: behind the front wall, over the glow.
			local won: Frame? = nil
			local wonId = ""
			local function setWon(d: Drop?)
				local id = if d then d.item else ""
				if id == wonId then
					return
				end
				wonId = id
				if won then
					won:Destroy()
					won = nil
				end
				if not d then
					body.BackgroundTransparency = if lid.Visible then 0 else 0.35
					return
				end
				body.BackgroundTransparency = 0
				local item = CosmeticsConfig.find(d.item)
				local side = math.floor(caseH * WON_SIDE)
				local tile = Make.frame(box, "Won", Color3.new(1, 1, 1), 0)
				tile.AnchorPoint = Vector2.new(0.5, 1)
				tile.Position = UDim2.new(0.5, 0, 1, -caseH + math.floor(side * WON_SUNK))
				tile.Size = UDim2.fromOffset(side, side)
				tile.ClipsDescendants = true
				tile.ZIndex = 0
				local round = item ~= nil and WON_ROUND[item.category :: string] == true
				local corner = Instance.new("UICorner")
				corner.CornerRadius = if round then UDim.new(0.5, 0) else UDim.new(0, math.floor(side * 0.14))
				corner.Parent = tile
				if item then
					local neutral = Color3.fromRGB(228, 226, 220)
					ItemArt.draw(tile, item, { factory = neutral, paint = neutral, touch = touch })
				else
					swatch(tile, d.item)
				end
				if round then
					for _, c in tile:GetChildren() do
						if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
							local r = Instance.new("UICorner")
							r.CornerRadius = UDim.new(0.5, 0)
							r.Parent = c
						end
					end
				end
				local edge = tile:FindFirstChildOfClass("UIStroke") or Make.stroke(tile, tierColor(d.tier), Theme.stroke.picked, 0)
				edge.Color = tierColor(d.tier)
				won = tile
			end

			-- The drop's word under the case.
			local result = Make.text(holder, "Result", "", Theme.type.title)
			result.AnchorPoint = Vector2.new(0.5, 1)
			result.Position = UDim2.new(0.5, 0, 1, -4)
			result.Size = UDim2.new(1, -8, 0, 38)
			result.TextWrapped = true
			result.TextTruncate = Enum.TextTruncate.None
			result.TextXAlignment = Enum.TextXAlignment.Center
			result.RichText = true
			-- It fits its room whatever it says: a long name once wrapped and
			-- pushed the line under it out of the panel (emulator, 2026-11-12).
			result.TextScaled = true
			local resultCap = Instance.new("UITextSizeConstraint")
			resultCap.MaxTextSize = result.TextSize
			resultCap.MinTextSize = 9
			resultCap.Parent = result

			setSealed(ready())

			local function paintWeek()
				local open = ready()
				local _, today = nextDay()
				track.set(if open then today - 1 else today, if open then today else nil)
			end

			return {
				refresh = function()
					paintWeek()
					local d = drop
					-- Sealed again once a new day's case is ready.
					if not rolling and not d and ready() and not lid.Visible then
						setSealed(true)
					end
					setWon(if rolling then nil else d)
					if d and not rolling then
						-- Only what the row under the stage does not say: that row
						-- has the name and the tier, so this is new or duplicate
						-- and what a duplicate paid, in the tier's colour. (It
						-- repeated both over a small grey line; the owner wants
						-- no small descriptive text.)
						local c = tierColor(d.tier):ToHex()
						local tail = if d.duplicate then `DUPLICATE · +{d.scrap} SCRAP` else "NEW"
						if d.cash > 0 then
							tail ..= ` · +{Make.money(d.cash)} VIP CASH`
						end
						result.Text = `<font color="#{c}">{tail}</font>`
					elseif not rolling then
						result.Text = if ready() then "" else `Next case in {countdown()}`
					end
				end,
				destroy = function()
					stageSpin = nil
					holder:Destroy()
				end,
			}
		end,
		paint = function()
			local b = built
			if b and b.root.Parent then
				b.paint()
			end
		end,
		shown = function()
			drop = nil
			arriveNext = true
			local own = staged() and view == "case"
			page.stageless, page.footless, page.bleed = staged(), own, own
		end,
		-- "fan": the CASE view is the page itself across the store's panel,
		-- its action its own; the SCRAP view keeps the panel, the list and
		-- the foot, with no feature panel beside them.
		stageless = staged(),
		footless = staged(),
		bleed = staged(),
	}

	-- The countdown ticks while the page is up; the day turning makes the
	-- case ready again.
	task.spawn(function()
		while true do
			task.wait(1)
			if shell.showing() == "case" and not rolling then
				shell.refresh()
			end
		end
	end)
	for _, name in { "CaseStreak", "CaseLast", "Scrap", "Cosmetics" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if shell.showing() == "case" and not rolling then
				if name == "Scrap" or name == "Cosmetics" then
					shell.fill()
				end
				shell.refresh()
			end
		end)
	end
	return page
end

return Daily
