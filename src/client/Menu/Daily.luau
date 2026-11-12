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
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cases = require(Shared:WaitForChild("Cases"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))

local Client = script.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Art = require(Client:WaitForChild("CarPicker"):WaitForChild("Art"))
local Looks = Client:WaitForChild("Garage"):WaitForChild("Looks")
local Types = require(Looks:WaitForChild("Types"))
local Parts = require(Looks:WaitForChild("Parts"))
local Page = require(script.Parent:WaitForChild("Page"))
local ItemArt = require(Looks:WaitForChild("ItemArt"))
local Reveal = require(Client:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("RevealPlayer"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))

local Daily = {}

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
		-- The server has rolled and granted: the case shakes and opens, then
		-- the drop's reveal by tier. Nothing here changes what was won.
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
		tab = { id = "case", label = "CASE", arabic = "صندوق", icon = Parts.ICON.decal },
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

			-- The case: a sealed toolbox in the middle of the stage, its lid
			-- on while today's is unopened. OPEN shakes it and the lid goes
			-- (stageSpin), then the drop's reveal plays over the screen.
			local tileW = if touch then 64 else 84
			-- As wide as the stage lets it be, within reason: 2.5 tiles was
			-- small in a PC's stage (seen 2026-11-11).
			local stageW = frame.AbsoluteSize.X
			local caseW = math.floor(math.clamp(if stageW > 0 then stageW * 0.62 else tileW * 3, tileW * 2.2, tileW * 4.2))
			local caseH = math.floor(caseW * 0.5)
			local box = Kit.frame(holder, "Box")
			box.AnchorPoint = Vector2.new(0.5, 0.5)
			box.Position = UDim2.fromScale(0.5, 0.56)
			box.Size = UDim2.fromOffset(caseW, caseH + math.floor(caseH * 0.5))
			local body = Kit.frame(box, "Body", Color3.new(1, 1, 1), 0)
			body.AnchorPoint = Vector2.new(0.5, 1)
			body.Position = UDim2.fromScale(0.5, 1)
			body.Size = UDim2.fromOffset(caseW, caseH)
			Kit.corner(body, 10)
			Kit.gradient(body, Color3.fromHex("#4A3A1E"), Color3.fromHex("#241C10"))
			Kit.stroke(body, Parts.C.sodium, 1.5, 0.45)
			-- A band across it and the latch on the band.
			local band = Kit.frame(body, "Band", Color3.new(0, 0, 0), 0.72)
			band.Position = UDim2.fromScale(0, 0.42)
			band.Size = UDim2.new(1, 0, 0, math.max(3, math.floor(caseH * 0.07)))
			local latch = Kit.frame(body, "Latch", Parts.C.sodium, 0)
			latch.AnchorPoint = Vector2.new(0.5, 0)
			latch.Position = UDim2.new(0.5, 0, 0, -2)
			latch.Size = UDim2.fromOffset(math.floor(caseW * 0.14), math.floor(caseH * 0.3))
			Kit.corner(latch, 4)
			local lid = Kit.frame(box, "Lid", Color3.new(1, 1, 1), 0)
			lid.AnchorPoint = Vector2.new(0.5, 1)
			local lidHome = UDim2.new(0.5, 0, 1, -caseH + 4)
			lid.Position = lidHome
			lid.Size = UDim2.fromOffset(caseW + 10, math.floor(caseH * 0.3))
			Kit.corner(lid, 8)
			Kit.gradient(lid, Color3.fromHex("#6A532B"), Color3.fromHex("#3A2D18"))
			Kit.stroke(lid, Parts.C.sodium, 1.5, 0.3)
			-- The handle: a hoop over the lid.
			local handle = Kit.frame(box, "Handle")
			handle.AnchorPoint = Vector2.new(0.5, 1)
			handle.Position = UDim2.new(0.5, 0, 1, -caseH - math.floor(caseH * 0.26))
			handle.Size = UDim2.fromOffset(math.floor(caseW * 0.3), math.floor(caseH * 0.22))
			Kit.corner(handle, 8)
			Kit.stroke(handle, Color3.fromHex("#6A532B"), 3, 0)
			handle.ZIndex = 0
			local glowIn = Kit.image(box, "Glow", Art.spot, Parts.C.sodium, 1)
			glowIn.AnchorPoint = Vector2.new(0.5, 0.5)
			glowIn.Position = UDim2.new(0.5, 0, 1, -caseH)
			glowIn.Size = UDim2.fromOffset(caseW, caseW)
			glowIn.ZIndex = 0

			local openToken = 0
			-- Sealed (today's is unopened) or open and empty.
			local function setSealed(sealed: boolean)
				openToken += 1
				box.Rotation = 0
				box.Position = UDim2.fromScale(0.5, 0.56)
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
				local c = tierColor(d.tier)
				glowIn.ImageColor3 = c
				local okCalm, isCalm = pcall(function(): boolean
					return game:GetService("GuiService").ReducedMotionEnabled
				end)
				local calm = okCalm and isCalm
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
							box.Position = UDim2.new(0.5, rng:NextNumber(-r, r), 0.56, rng:NextNumber(-r, r))
						end
						glowIn.ImageTransparency = 1 - 0.5 * a
						task.wait()
					end
					if openToken ~= mine or not box.Parent then
						return
					end
					-- The lid goes: up, turning, away.
					box.Rotation = 0
					box.Position = UDim2.fromScale(0.5, 0.56)
					latch.Visible = false
					handle.Visible = false
					body.BackgroundTransparency = 0.35
					local out = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
					TweenService:Create(lid, out, { Position = lidHome + UDim2.fromOffset(caseW * 0.2, -caseH * 1.3), Rotation = 24, BackgroundTransparency = 1 }):Play()
					TweenService:Create(glowIn, out, { Size = UDim2.fromOffset(caseW * 2.2, caseW * 2.2), ImageTransparency = 1 }):Play()
					task.delay(0.36, function()
						if openToken == mine and lid.Parent then
							lid.Visible = false
							lid.BackgroundTransparency = 0
							glowIn.Size = UDim2.fromOffset(caseW, caseW)
						end
					end)
				end)
			end

			-- The drop's word under the case.
			local result = Kit.text(holder, "Result", "", if touch then 14 else 18, Enum.FontWeight.Heavy, true, Kit.C.text)
			result.AnchorPoint = Vector2.new(0.5, 0)
			result.Position = UDim2.new(0.5, 0, 0.56, math.floor(caseH * 0.75) + 10)
			result.Size = UDim2.new(1, -16, 0, if touch then 32 else 42)
			result.TextWrapped = true
			result.TextTruncate = Enum.TextTruncate.None
			result.TextXAlignment = Enum.TextXAlignment.Center
			result.RichText = true

			setSealed(ready())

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
					-- Sealed again once a new day's case is ready.
					if not rolling and not d and ready() and not lid.Visible then
						setSealed(true)
					end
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
