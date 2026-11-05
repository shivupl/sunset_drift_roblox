--!strict
-- The menu's DAILY CASE (docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Daily case"; the owner, 2026-11-05: "Daily case with streak. Straight
-- D1/D7 mechanic"). Free, one a day, in the frame every screen shares.
--   * CASE: the week's streak across the stage (day 7 is Rare or better),
--     today's odds by tier down the column (shown though a free case need
--     not show them: a case players trust), and OPEN. The server rolls
--     (CaseService); here a reel spins and lands on what it rolled, then
--     the drop: its tier, NEW or the scrap a duplicate gave, the VIP's cash,
--     and PUT IT ON MY CAR when you are driving.
--   * SCRAP: every item the case holds with what it costs in scrap; one not
--     owned and affordable crafts on a second tap (nothing is spent from a
--     single tap).
-- What the server has (streak, last day, scrap) comes from attributes it
-- sets; the day is the server's clock (GetServerTimeNow), so a phone set to
-- the wrong date cannot move it.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cases = require(Shared:WaitForChild("Cases"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))

local Daily = {}

local VIEWS: { Types.ViewDef } = {
	{ id = "case", label = "CASE" },
	{ id = "scrap", label = "SCRAP" },
}

-- The reel: this many tiles, the drop near the end, spinning this long.
local REEL_TILES = 40
local REEL_WIN_AT = 34
local REEL_SECONDS = 3.6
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

type Drop = { item: string, tier: string, duplicate: boolean, scrap: number, cash: number }

local function tierColor(tier: string): Color3
	return CaseConfig.tierColors[tier] or Color3.new(1, 1, 1)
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
	tile.BackgroundColor3 = if item and item.color then item.color else tierColor(tier):Lerp(Color3.new(0, 0, 0), 0.55)
	local edge = tile:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	edge.Color = tierColor(tier)
	edge.Thickness = 2
	edge.Parent = tile
end

-- A tier's tile on the odds list: dark in the tier's colour, its gem in
-- the middle and how many items it holds (a flat block of the colour read
-- as an empty swatch, 2026-11-05).
local function tierArt(tile: Frame, tier: string)
	local c = tierColor(tier)
	tile.BackgroundColor3 = c:Lerp(Color3.new(0, 0, 0), 0.8)
	tile.BackgroundTransparency = 0
	tile.ClipsDescendants = true
	local shade = Instance.new("UIGradient")
	shade.Rotation = 90
	shade.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150))
	shade.Parent = tile
	local edge = Instance.new("UIStroke")
	edge.Color = c
	edge.Thickness = 1.5
	edge.Transparency = 0.35
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Parent = tile
	-- The glow behind the gem, then the gem: a square on its corner.
	local glow = Kit.frame(tile, "Glow", c, 0.82)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromScale(0.5, 0.46)
	glow.Size = UDim2.fromScale(0.62, 0.62)
	local ga = Instance.new("UIAspectRatioConstraint")
	ga.AspectRatio = 1
	ga.DominantAxis = Enum.DominantAxis.Height
	ga.Parent = glow
	Kit.corner(glow, 999)
	local gem = Kit.frame(tile, "Gem", c, 0)
	gem.AnchorPoint = Vector2.new(0.5, 0.5)
	gem.Position = UDim2.fromScale(0.5, 0.46)
	gem.Size = UDim2.fromScale(0.3, 0.3)
	gem.Rotation = 45
	local a = Instance.new("UIAspectRatioConstraint")
	a.AspectRatio = 1
	a.DominantAxis = Enum.DominantAxis.Height
	a.Parent = gem
	Kit.corner(gem, 4)
	local shine = Instance.new("UIGradient")
	shine.Rotation = -45
	shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170))
	shine.Parent = gem
	local n = #Cases.pool(tier)
	local count = Kit.text(tile, "Count", `{n} item{if n == 1 then "" else "s"}`, 12, Enum.FontWeight.Bold, false, c:Lerp(Color3.new(1, 1, 1), 0.35))
	count.AnchorPoint = Vector2.new(0.5, 1)
	count.Position = UDim2.new(0.5, 0, 1, -6)
	count.Size = UDim2.new(1, -12, 0, 16)
	count.TextXAlignment = Enum.TextXAlignment.Center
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

	local function equipDrop()
		local d = drop
		local carId = shell.hooks.current()
		local item = if d then CosmeticsConfig.find(d.item) else nil
		local fn = remotes:FindFirstChild("CosmeticsAction")
		if not d or not carId or not item or not fn or not fn:IsA("RemoteFunction") then
			return
		end
		local ok, reply = pcall(function()
			return fn:InvokeServer("equip", carId, item.category, d.item)
		end)
		if ok and type(reply) == "table" and reply.status == "done" then
			shell.sound("fit")
			shell.toast(`{item.name} is on your car`, "done")
		else
			shell.sound("error")
			shell.toast("Couldn't fit it. Try in the garage", "error")
		end
		drop = nil
		shell.refresh()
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
		local spin = stageSpin
		if spin then
			spin(d)
			task.wait(REEL_SECONDS + 0.2)
		end
		rolling = false
		drop = d
		shell.sound("buy")
		local extra = if d.duplicate then ` (duplicate: +{d.scrap} scrap)` else ""
		shell.toast(`{tierName(d.tier)}: {itemName(d.item)}{extra}`, "done")
		shell.refresh()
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
		}
	end

	local page: Page.Page
	page = {
		tab = { id = "daily", label = "DAILY", arabic = "يومي", icon = Parts.ICON.decal },
		blur = 16,
		dim = 0.5,
		views = function()
			return VIEWS
		end,
		view = function()
			return view
		end,
		setView = function(id: string)
			if id ~= view and (id == "case" or id == "scrap") then
				view = id
				shell.fill()
				shell.refresh()
			end
		end,
		note = function()
			if view == "scrap" then
				return `{scrap()} scrap. Duplicates turn to scrap; {CaseConfig.craftDuplicates} of a tier craft one you choose`
			end
			local streak, d = nextDay()
			local head = if ready() then `Day {d} of {CaseConfig.cycleDays}` else `Opened. Day {d} of {CaseConfig.cycleDays}`
			return `{head} · {streak}-day streak · today's odds`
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
					return { name = "", rare = false, note = "Pick an item to craft", action = "oncar", price = 0, label = "PICK AN ITEM" }
				end
				local cost = Cases.craftCost(tier)
				local name, note = itemName(id), tierName(tier)
				if owns(id) then
					return { name = name, rare = false, note = note, action = "oncar", price = 0, label = "✓ OWNED" }
				elseif scrap() < cost then
					return { name = name, rare = false, note = note, action = "oncar", price = 0, label = `NEED {cost} SCRAP` }
				end
				local armed = os.clock() - armedAt <= ARM_SECONDS
				return { name = name, rare = tier == "legendary", note = note, action = "buy", price = 0, label = if armed then "TAP AGAIN TO CRAFT" else `CRAFT  ·  {cost} SCRAP` }
			end
			if rolling then
				return { name = "DAILY CASE", rare = false, note = "Opening", action = "wait", price = 0, label = "OPENING…" }
			end
			local d = drop
			if d then
				local item = CosmeticsConfig.find(d.item)
				local name = itemName(d.item)
				if shell.hooks.current() and item then
					return { name = name, rare = d.tier == "legendary", note = tierName(d.tier), action = "buy", price = 0, label = "PUT IT ON MY CAR" }
				end
				return { name = name, rare = d.tier == "legendary", note = tierName(d.tier), action = "oncar", price = 0, label = "IN YOUR GARAGE" }
			end
			if ready() then
				local _, cd = nextDay()
				return { name = "DAILY CASE", rare = false, note = `Day {cd}`, action = "buy", price = 0, label = "OPEN TODAY'S CASE" }
			end
			return { name = "DAILY CASE", rare = false, note = "Opened today", action = "oncar", price = 0, label = `NEXT CASE IN {countdown()}` }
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
			return nil
		end,
		stage = function(frame: Frame, touch: boolean): Page.Stage
			local holder = Kit.frame(frame, "Case")
			holder.Size = UDim2.fromScale(1, 1)
			holder.ClipsDescendants = true

			-- The week: seven boxes, done ones filled, today's ringed.
			local boxW = if touch then 34 else 44
			local strip = Kit.frame(holder, "Week")
			strip.AnchorPoint = Vector2.new(0.5, 0)
			strip.Position = UDim2.new(0.5, 0, 0, if touch then 4 else 8)
			-- As wide as the stage allows, up to the boxes' own size: a
			-- narrow stage (a small window) clipped day 1 and day 7.
			local days = CaseConfig.cycleDays
			strip.Size = UDim2.new(1, -16, 0, boxW + 16)
			local cap = Instance.new("UISizeConstraint")
			cap.MaxSize = Vector2.new(boxW * days + 6 * (days - 1), math.huge)
			cap.Parent = strip
			local boxes: { Frame } = {}
			for i = 1, days do
				local b = Kit.frame(strip, `Day{i}`, Color3.fromHex("#2A2418"), 0.1)
				b.Position = UDim2.new((i - 1) / days, 3, 0, 0)
				b.Size = UDim2.new(1 / days, -6, 0, boxW)
				local square = Instance.new("UIAspectRatioConstraint")
				square.AspectRatio = 1
				square.DominantAxis = Enum.DominantAxis.Width
				square.Parent = b
				Kit.corner(b, 6)
				local n = Kit.text(b, "N", tostring(i), if touch then 13 else 16, Enum.FontWeight.Heavy, false, Kit.C.text)
				n.Size = UDim2.fromScale(1, 1)
				n.TextXAlignment = Enum.TextXAlignment.Center
				if i == CaseConfig.cycleDays then
					local plus = Kit.text(strip, "Rare", "RARE+", if touch then 8 else 10, Enum.FontWeight.Bold, false, tierColor("rare"))
					plus.Position = UDim2.new((i - 1) / days, 0, 0, boxW + 2)
					plus.Size = UDim2.new(1 / days, 0, 0, 12)
					plus.TextXAlignment = Enum.TextXAlignment.Center
				end
				boxes[i] = b
			end

			-- The reel: a clipped window, a marker down its middle.
			local tileW = if touch then 64 else 84
			local window = Kit.frame(holder, "Reel", Color3.fromHex("#15120C"), 0.2)
			window.AnchorPoint = Vector2.new(0.5, 0.5)
			window.Position = UDim2.fromScale(0.5, 0.56)
			window.Size = UDim2.new(0.92, 0, 0, tileW + 16)
			window.ClipsDescendants = true
			Kit.corner(window, 10)
			local track = Kit.frame(window, "Track")
			track.Size = UDim2.fromOffset(REEL_TILES * (tileW + 8), tileW)
			track.Position = UDim2.fromOffset(0, 8)
			local marker = Kit.frame(window, "Marker", Parts.C.sodium, 0)
			marker.AnchorPoint = Vector2.new(0.5, 0)
			marker.Position = UDim2.fromScale(0.5, 0)
			marker.Size = UDim2.new(0, 3, 1, 0)
			marker.ZIndex = 5

			local function fillTrack(win: Drop?)
				for _, c in track:GetChildren() do
					c:Destroy()
				end
				local rng = Random.new()
				local _, d = nextDay()
				local odds = Cases.odds(if win then Cases.cycleDay(math.max(state().streak, 1)) else d)
				for i = 1, REEL_TILES do
					local id: string?
					if win and i == REEL_WIN_AT then
						id = win.item
					else
						id = Cases.pick(Cases.rollTier(odds, rng:NextNumber()), rng:NextNumber())
					end
					local t = Kit.frame(track, `T{i}`, Color3.new(0, 0, 0), 0)
					t.Position = UDim2.fromOffset((i - 1) * (tileW + 8), 0)
					t.Size = UDim2.fromOffset(tileW, tileW)
					Kit.corner(t, 8)
					if id then
						swatch(t, id)
						local label = Kit.text(t, "Name", itemName(id), if touch then 8 else 10, Enum.FontWeight.Bold, false, Kit.C.text)
						label.AnchorPoint = Vector2.new(0, 1)
						label.Position = UDim2.new(0, 3, 1, -2)
						label.Size = UDim2.new(1, -6, 0, if touch then 20 else 24)
						label.TextWrapped = true
						label.TextStrokeTransparency = 0.4
					end
				end
			end

			-- The drop's word under the reel.
			local result = Kit.text(holder, "Result", "", if touch then 14 else 18, Enum.FontWeight.Heavy, true, Kit.C.text)
			result.AnchorPoint = Vector2.new(0.5, 0)
			result.Position = UDim2.new(0.5, 0, 0.56, math.floor(tileW / 2) + 18)
			result.Size = UDim2.new(1, -16, 0, if touch then 32 else 42)
			result.TextWrapped = true
			result.TextTruncate = Enum.TextTruncate.None
			result.TextXAlignment = Enum.TextXAlignment.Center
			result.RichText = true

			fillTrack(nil)
			track.Position = UDim2.new(0.5, -math.floor(tileW / 2) - 2 * (tileW + 8), 0, 8)

			stageSpin = function(d: Drop)
				fillTrack(d)
				local startX = -math.floor(tileW / 2)
				track.Position = UDim2.new(0.5, startX, 0, 8)
				-- A little short of dead centre, as a real reel lands.
				local jitter = Random.new():NextInteger(-math.floor(tileW * 0.3), math.floor(tileW * 0.3))
				local endX = startX - (REEL_WIN_AT - 1) * (tileW + 8) + jitter
				TweenService:Create(
					track,
					TweenInfo.new(REEL_SECONDS, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
					{ Position = UDim2.new(0.5, endX, 0, 8) }
				):Play()
				result.Text = ""
			end

			local function paintWeek()
				local open = ready()
				local _, today = nextDay()
				for i, b in boxes do
					local done = if open then i < today else i <= today
					local isToday = i == today
					b.BackgroundColor3 = if done then Parts.C.sodium else Color3.fromHex("#2A2418")
					local n = b:FindFirstChild("N") :: TextLabel?
					if n then
						n.TextColor3 = if done then Parts.C.buyInk else Kit.C.text
					end
					local ring = b:FindFirstChildOfClass("UIStroke")
					if isToday and open then
						local r: UIStroke = ring or Instance.new("UIStroke")
						r.Thickness = 2
						r.Color = Parts.C.sodium
						r.Parent = b
					elseif ring then
						ring:Destroy()
					end
				end
			end

			return {
				refresh = function()
					paintWeek()
					local d = drop
					if d and not rolling then
						local c = tierColor(d.tier):ToHex()
						local tail = if d.duplicate then `duplicate · +{d.scrap} scrap` else "NEW · yours for every car"
						if d.cash > 0 then
							tail ..= ` · +{Parts.money(d.cash)} VIP cash`
						end
						-- Two lines: one line ran past a stage's width and cut the tail.
						local small = math.floor(result.TextSize * 0.7)
						result.Text = `<font color="#{c}">{tierName(d.tier)}</font>  {itemName(d.item)}\n<font size="{small}" transparency="0.35">{tail}</font>`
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
		paint = function() end,
		shown = function()
			drop = nil
		end,
	}

	-- The countdown ticks while the page is up; the day turning makes the
	-- case ready again.
	task.spawn(function()
		while true do
			task.wait(1)
			if shell.showing() == "daily" and not rolling then
				shell.refresh()
			end
		end
	end)
	for _, name in { "CaseStreak", "CaseLast", "Scrap", "Cosmetics" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if shell.showing() == "daily" and not rolling then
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
