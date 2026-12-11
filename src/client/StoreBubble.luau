--!strict
-- The daily case's call on the top row's STORE button, up while today's free
-- case is unopened. A tap on it opens the store, as STORE does.
--
-- The owner, 2026-12-11: "the free case popup that comes that we have right
-- now. it looks bad so remove it. instead have a little speechbuble type
-- thing that sticks out of the store icon saying free case or daily case ...
-- and pulsates maybe ... like other video games have". It replaced the
-- pop-outs (Popouts, PopoutConfig: the block that slid in from the screen's
-- left edge, 2026-11-12), which are deleted, with the other things that block
-- said (a starred drop back, the week's set, new drops, a pass).
--
-- Two rounds drawn from plain shapes were thrown out the same day (a gold
-- pill: "horrible"; then four raised bubbles, tag / sticker / badge / ticket:
-- "these all suck can you be a lot more creative"; and "the store icon also
-- can glow"). So six concepts were drawn on a page with the game's own red
-- toolbox, and the owner took four to choose from in game ("implement
-- 1,3,4,6 and let me choose"), by the LocalPlayer attribute `BubbleLook`
-- (1 to 4), walked by the BUBBLE chip under STORE:
--   1 box    (concept 1) the toolbox itself on STORE's corner, hopping, light
--            turning behind it, a red FREE ribbon under it, STORE glowing
--   2 tag    (concept 3) a gold price tag tied to STORE on a string, swinging,
--            a light running across it
--   3 medal  (concept 4) the open case in a gold ring clipped to STORE, light
--            turning behind the box, a ring going out, a red FREE ribbon
--   4 gold   (concept 6) nothing beside STORE: the tile itself gold and
--            glowing, its icon changing places with the toolbox, a red FREE
--            flag on its corner
-- Every number below is the concept page's, in its units: a 43 px tile.
--
-- It stands wherever STORE stands (TopBar.storeRect), and is up only while
-- STORE is: not over a menu, the garage, the welcome or CLEAR UI. STORE stays
-- up while driving, so it does too. Still under Reduce Motion.
--
-- In Studio, the LocalPlayer attribute BubbleNow = true shows it whatever the
-- case's state.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Cases = require(Shared:WaitForChild("Cases"))

local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local ClearUi = require(script.Parent:WaitForChild("ClearUi"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))

local StoreBubble = {}

local LOOK_ATTRIBUTE = "BubbleLook"
local LOOKS = { "box", "tag", "medal", "gold" }
local TILE = 43 -- the tile the concepts were drawn against, px

local RED = { top = Color3.fromHex("#FF5A68"), foot = Color3.fromHex("#E3223F"), lip = Color3.fromHex("#8C1026") }
local GOLD = Theme.raised.gold
local RAY = Color3.fromRGB(255, 214, 120)
local WARM = Color3.fromRGB(255, 190, 90)
local WHITE = Color3.new(1, 1, 1)
-- The gold STORE of look 4: its face's two colours and its lip.
local GOLD_TILE = { from = Color3.fromHex("#FFF0B8"), to = Color3.fromHex("#F0BC4E"), lip = Color3.fromHex("#8C6328") }
local TOOLBOX_TALL = 442 / 512 -- the closed toolbox's picture, height over width

local player = Players.LocalPlayer

-- Whether today's free case is waiting.
local function waiting(): boolean
	if RunService:IsStudio() and player:GetAttribute("BubbleNow") == true then
		return true
	end
	-- Only once the profile is in (CaseGrace is set with it).
	if player:GetAttribute("CaseGrace") == nil then
		return false
	end
	return Cases.ready({
		streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
		last = tonumber(player:GetAttribute("CaseLast")),
		grace = player:GetAttribute("CaseGrace") ~= false,
	}, Cases.day(workspace:GetServerTimeNow()))
end

local function lookNow(): number
	local n = player:GetAttribute(LOOK_ATTRIBUTE)
	return if type(n) == "number" and LOOKS[n] then n else 1
end

local function tween(o: Instance, seconds: number, style: Enum.EasingStyle, dir: Enum.EasingDirection, goal: { [string]: any }): Tween
	local t = TweenService:Create(o, TweenInfo.new(seconds, style, dir), goal)
	t:Play()
	return t
end

-- For ever, there and back.
local function sway(o: Instance, seconds: number, goal: { [string]: any })
	if not Motion.calm() then
		TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), goal):Play()
	end
end

local function fall(o: GuiObject, top: Color3, foot: Color3, turn: number)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, foot)
	g.Rotation = turn
	g.Parent = o
end

-- A frame that is only a point: what is in it turns about that point.
local function point(parent: Instance, name: string, x: number, y: number): Frame
	local f = Make.frame(parent, name)
	f.Size = UDim2.fromOffset(0, 0)
	f.Position = UDim2.fromOffset(x, y)
	return f
end

-- Light turning about a point: the case's fan of rays (its source at the
-- middle of its foot) `n` times round, `reach` long. Returns the point.
local function burst(parent: Instance, x: number, y: number, reach: number, n: number, alpha: number, seconds: number): Frame
	local spin = point(parent, "Burst", x, y)
	local wide = reach * Make.art.caseRaysSize.X / Make.art.caseRaysSize.Y
	for i = 1, n do
		local arm = point(spin, "Arm", 0, 0)
		arm.Rotation = (i - 1) * 360 / n
		local ray = Make.image(arm, "Rays", Make.art.caseRays, RAY, alpha)
		ray.AnchorPoint = Vector2.new(0.5, 1)
		ray.Size = UDim2.fromOffset(wide, reach)
	end
	if not Motion.calm() then
		TweenService:Create(spin, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()
	end
	return spin
end

-- A soft light, breathing.
local function halo(parent: Instance, x: number, y: number, across: number, color: Color3, bright: number, dim: number)
	local g = Make.image(parent, "Halo", Make.art.glow, color, bright)
	g.AnchorPoint = Vector2.new(0.5, 0.5)
	g.Position = UDim2.fromOffset(x, y)
	g.Size = UDim2.fromOffset(across, across)
	sway(g, 0.8, { ImageTransparency = dim })
end

-- The red FREE ribbon: the game's slanted block, white edged, over its lip.
-- `wide`: nil, as wide as its word needs.
local function ribbon(parent: Instance, text: string, h: number, size: number, edge: number, wide: number?): Frame
	local body = Make.frame(parent, "Ribbon")
	local word = Make.text(body, "Word", text, Theme.type.label, WHITE)
	word.TextSize = size
	word.TextTruncate = Enum.TextTruncate.None
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.Size = UDim2.fromScale(1, 1)
	word.ZIndex = 4
	local w = wide or (math.ceil(word.TextBounds.X) + 2 * Make.lean(h) + math.floor(h * 0.5))
	body.Size = UDim2.fromOffset(w, h)
	local lip = Make.image(body, "Lip", "", RED.lip)
	Make.shape(lip, h, true)
	lip.Position = UDim2.fromOffset(0, math.max(2, math.floor(h * 0.14 + 0.5)))
	lip.Size = UDim2.fromScale(1, 1)
	if edge > 0 then
		local rim = Make.image(body, "Rim", "", WHITE)
		Make.shape(rim, h, true)
		rim.Size = UDim2.fromScale(1, 1)
		rim.ZIndex = 2
	end
	local face = Make.image(body, "Face", "", WHITE)
	Make.shape(face, h - 2 * edge, true)
	face.Position = UDim2.fromOffset(edge, edge)
	face.Size = UDim2.new(1, -2 * edge, 1, -2 * edge)
	face.ZIndex = 3
	fall(face, RED.top, RED.foot, 90)
	return body
end

-- A light that runs across `over` now and then: its own shape, clear but for
-- one leaning band. `run(mine)` starts it.
local function sheenOn(over: GuiObject, radius: number, strength: number): UIGradient
	local shine = Make.frame(over, "Sheen", WHITE, 0)
	shine.Size = UDim2.fromScale(1, 1)
	shine.ZIndex = 8
	Make.corner(shine, radius)
	local band = Instance.new("UIGradient")
	band.Rotation = 20
	band.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.38, 1),
		NumberSequenceKeypoint.new(0.5, strength),
		NumberSequenceKeypoint.new(0.62, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	band.Offset = Vector2.new(-1, 0)
	band.Parent = shine
	return band
end

-- `open`: shows a store page by its tab's id. `blocked`: true while a menu
-- or the welcome covers the screen.
function StoreBubble.start(open: (tab: string) -> (), blocked: () -> boolean)
	local pg = player:WaitForChild("PlayerGui")
	-- Two layers: the light behind STORE's tiles (the top row's gui is 22)
	-- and what stands over them.
	local function layer(name: string, order: number): (ScreenGui, Frame)
		local g = Instance.new("ScreenGui")
		g.Name = name
		g.ResetOnSpawn = false
		-- As the top row's gui: STORE stands in Roblox's top bar.
		g.IgnoreGuiInset = true
		g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		g.DisplayOrder = order
		g.Parent = pg
		-- The holder's corner is STORE's.
		local h = Make.frame(g, "Bubble")
		h.Size = UDim2.fromOffset(0, 0)
		h.Visible = false
		return g, h
	end
	local _, under = layer("HajwalaStoreBubbleUnder", 21)
	local gui, over = layer("HajwalaStoreBubble", 23)

	-- The chip that walks the looks while the owner chooses.
	local chip = Instance.new("TextButton")
	chip.Name = "LookChip"
	chip.AutoButtonColor = false
	chip.BorderSizePixel = 0
	chip.BackgroundColor3 = Theme.color.ground
	chip.BackgroundTransparency = 0.25
	chip.FontFace = Theme.type.small.font
	chip.TextSize = 10
	chip.TextColor3 = Theme.color.text
	chip.Size = UDim2.fromOffset(74, 22)
	chip.Visible = false
	chip.Parent = gui
	Make.corner(chip, 6)
	chip.Activated:Connect(function()
		Sound.play("select")
		player:SetAttribute(LOOK_ATTRIBUTE, lookNow() % #LOOKS + 1)
	end)

	local up = false
	local laid = ""
	local gen = 0
	-- What the standing look changed on STORE's own tile, undone; and what of
	-- its own it put in the tile (gone when the top row redraws it).
	local undo: (() -> ())? = nil
	local planted: Instance? = nil

	local function tapped()
		Sound.play("select")
		open("today")
	end

	local function hitAt(x: number, y: number, w: number, h: number)
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.Position = UDim2.fromOffset(x, y)
		hit.Size = UDim2.fromOffset(w, h)
		hit.ZIndex = 20
		hit.Parent = over
		hit.Activated:Connect(tapped)
	end

	-- Runs `move` every `every` seconds while this build stands.
	local function loop(mine: number, first: number, every: number, move: () -> ())
		if Motion.calm() then
			return
		end
		task.spawn(function()
			task.wait(first)
			while gen == mine and gui.Parent do
				move()
				task.wait(every)
			end
		end)
	end

	local function clear()
		gen += 1
		if undo then
			undo()
			undo = nil
		end
		planted = nil
		for _, h in { under, over } do
			for _, c in h:GetChildren() do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
		end
	end

	-- Builds the look on STORE: `at` its corner and `size` its size in this
	-- gui's pixels, `tile` the button.
	local function build(at: Vector2, size: Vector2, tile: GuiButton?)
		clear()
		local mine = gen
		under.Position = UDim2.fromOffset(at.X, at.Y)
		over.Position = UDim2.fromOffset(at.X, at.Y)
		local u = size.Y / TILE
		local function px(n: number): number
			return math.floor(n * u + 0.5)
		end
		local free = Loc.t("bubble.free")
		local full = Loc.t("bubble.case")
		local id = LOOKS[lookNow()]

		if id == "box" then
			halo(under, px(21.5), px(21.5), px(96), WARM, 0.25, 0.65)
			burst(under, px(48), px(8), px(40), 5, 0.45, 9)
			-- The toolbox, leaning, its foot on STORE's corner.
			local w = px(38)
			local box = Make.image(over, "Toolbox", Make.art.toolbox)
			box.AnchorPoint = Vector2.new(0.5, 1)
			box.Size = UDim2.fromOffset(w, math.floor(w * TOOLBOX_TALL))
			local rest = UDim2.fromOffset(px(52), px(20))
			box.Position = rest
			box.Rotation = 8
			box.ZIndex = 2
			local rib = ribbon(over, free, px(15), px(11.5), math.max(1, px(1.2)))
			rib.Position = UDim2.fromOffset(px(36), px(18))
			rib.Rotation = -5
			rib.ZIndex = 3
			hitAt(px(30), px(-16), px(46), px(52))
			-- The hop: up off the corner and down again, twice, the second small.
			loop(mine, 1.2, 2.4, function()
				for _, lift in { 8, 3 } do
					tween(box, 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Position = rest - UDim2.fromOffset(0, px(lift)), Rotation = 2 })
					task.wait(0.14)
					tween(box, 0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out, { Position = rest, Rotation = 8 })
					task.wait(0.34)
				end
			end)
		elseif id == "tag" then
			-- It hangs from a point on STORE's top corner and swings about it.
			local arm = point(over, "Swing", px(41), px(5))
			arm.Rotation = -9
			sway(arm, 1.1, { Rotation = 9 })
			local cord = Make.frame(arm, "String", Theme.color.text, 0)
			cord.AnchorPoint = Vector2.new(0.5, 0.5)
			cord.Position = UDim2.fromOffset(px(7.3), px(3.25))
			cord.Size = UDim2.fromOffset(px(16), math.max(1, px(1.4)))
			cord.Rotation = 24
			local w, h = px(74), px(30)
			local tag = Make.frame(arm, "Tag")
			tag.AnchorPoint = Vector2.new(0.5, 0.5)
			tag.Position = UDim2.fromOffset(px(51), px(12.3))
			tag.Size = UDim2.fromOffset(w, h)
			tag.Rotation = 9
			-- A tag's outline: a point at its near end (a square on its
			-- corner), then the block; once for the lip, once for the face.
			local half = h / 2
			local side = math.floor(h / math.sqrt(2) + 0.5)
			local function plate(name: string, down: number, top: Color3, foot: Color3, z: number): Frame
				local p = Make.frame(tag, name)
				p.Position = UDim2.fromOffset(0, down)
				p.Size = UDim2.fromScale(1, 1)
				p.ZIndex = z
				local tip = Make.frame(p, "Tip", WHITE, 0)
				tip.AnchorPoint = Vector2.new(0.5, 0.5)
				tip.Position = UDim2.fromOffset(half, half)
				tip.Size = UDim2.fromOffset(side, side)
				tip.Rotation = 45
				fall(tip, top, foot, 45)
				local near = Make.frame(p, "Near", WHITE, 0)
				near.Position = UDim2.fromOffset(half, 0)
				near.Size = UDim2.fromOffset(half, h)
				fall(near, top, foot, 90)
				local far = Make.frame(p, "Far", WHITE, 0)
				far.Position = UDim2.fromOffset(half + px(4), 0)
				far.Size = UDim2.fromOffset(w - half - px(4), h)
				Make.corner(far, px(4))
				fall(far, top, foot, 90)
				return far
			end
			plate("Lip", math.max(2, px(2.6)), GOLD.lip, GOLD.lip, 1)
			local face = plate("Face", 0, Color3.fromHex("#F8D994"), GOLD.foot, 2)
			local band = sheenOn(face, px(4), 0.3)
			local hole = Make.frame(tag, "Hole", Color3.fromHex("#3B2A1A"), 0)
			hole.AnchorPoint = Vector2.new(0.5, 0.5)
			hole.Position = UDim2.fromOffset(px(9), half)
			hole.Size = UDim2.fromOffset(px(6), px(6))
			hole.ZIndex = 4
			Make.corner(hole, Theme.radius.pill)
			Make.stroke(hole, Theme.color.text, 1, 0)
			local tb = Make.image(tag, "Toolbox", Make.art.toolbox)
			tb.Position = UDim2.fromOffset(px(16), px(4.5))
			tb.Size = UDim2.fromOffset(px(24), math.floor(px(24) * TOOLBOX_TALL))
			tb.ZIndex = 4
			-- FREE over the rest of the line (FREE CASE: CASE).
			local a, b = string.find(full, free, 1, true)
			local other = if a and b then string.gsub(string.sub(full, 1, a - 1) .. string.sub(full, b + 1), "^%s+", "") else ""
			other = string.gsub(other, "%s+$", "")
			for i, line in { { text = free, y = 3.5, size = 14, ink = Color3.fromHex("#C81F3A") }, { text = other, y = 16.5, size = 10.5, ink = GOLD.ink } } do
				local l = Make.text(tag, "Word" .. i, line.text, Theme.type.label, line.ink)
				l.TextSize = px(line.size)
				l.TextTruncate = Enum.TextTruncate.None
				l.Position = UDim2.fromOffset(px(42), px(line.y))
				l.Size = UDim2.fromOffset(w - px(44), px(line.size))
				l.ZIndex = 5
			end
			hitAt(px(44), px(-6), px(92), px(50))
			loop(mine, 0.9, 2.2, function()
				band.Offset = Vector2.new(-1, 0)
				tween(band, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Offset = Vector2.new(1, 0) })
			end)
		elseif id == "medal" then
			local d = px(46)
			local cx, cy = px(60), px(20)
			-- What clips it to STORE: a square on its corner, in the ring's gold.
			local link = Make.frame(over, "Link", GOLD.top, 0)
			link.AnchorPoint = Vector2.new(0.5, 0.5)
			link.Position = UDim2.fromOffset(px(40), cy)
			link.Size = UDim2.fromOffset(px(8), px(8))
			link.Rotation = 45
			-- The ring going out.
			local ping = Make.frame(over, "Ping")
			ping.AnchorPoint = Vector2.new(0.5, 0.5)
			ping.Position = UDim2.fromOffset(cx, cy)
			ping.Size = UDim2.fromOffset(d, d)
			Make.corner(ping, Theme.radius.pill)
			local line = Make.stroke(ping, Color3.fromHex("#FFCF6A"), math.max(1.5, px(2)), 1)
			local grow = Make.scale(ping)
			-- The medal and its ribbon bob as one.
			local bob = point(over, "Bob", 0, 0)
			bob.ZIndex = 2
			sway(bob, 1.2, { Position = UDim2.fromOffset(0, -px(2.5)) })
			-- A plain frame cuts off nothing that turns: the rays do.
			local disc = Instance.new("CanvasGroup")
			disc.Name = "Disc"
			disc.BorderSizePixel = 0
			disc.BackgroundColor3 = Color3.fromHex("#2A1B36")
			disc.AnchorPoint = Vector2.new(0.5, 0.5)
			disc.Position = UDim2.fromOffset(cx, cy)
			disc.Size = UDim2.fromOffset(d, d)
			disc.Parent = bob
			Make.corner(disc, Theme.radius.pill)
			local warm = Make.image(disc, "Warm", Make.art.glow, Color3.fromHex("#B0567A"), 0.35)
			warm.AnchorPoint = Vector2.new(0.5, 0.5)
			warm.Position = UDim2.fromScale(0.5, 0.62)
			warm.Size = UDim2.fromScale(1.5, 1.5)
			local rays = burst(disc, d / 2, d * 0.6, px(40), 6, 0.35, 8)
			rays.ZIndex = 2
			local cw = px(31)
			local case = Make.image(disc, "Case", Make.art.caseBox)
			case.AnchorPoint = Vector2.new(0.5, 0.5)
			case.Position = UDim2.fromScale(0.5, 0.48)
			case.Size = UDim2.fromOffset(cw, math.floor(cw * Make.art.caseBoxSize.Y / Make.art.caseBoxSize.X))
			case.ZIndex = 3
			local ring = Make.frame(bob, "Ring")
			ring.AnchorPoint = Vector2.new(0.5, 0.5)
			ring.Position = UDim2.fromOffset(cx, cy)
			ring.Size = UDim2.fromOffset(d, d)
			ring.ZIndex = 2
			Make.corner(ring, Theme.radius.pill)
			Make.stroke(ring, GOLD.top, math.max(2, px(2.4)), 0)
			local rib = ribbon(bob, free, px(14), px(11), 0, px(36))
			rib.Position = UDim2.fromOffset(px(42), px(35))
			rib.ZIndex = 3
			hitAt(px(36), px(-4), px(48), px(56))
			loop(mine, 0.6, 1.8, function()
				grow.Scale = 1
				line.Transparency = 0.1
				tween(grow, 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1.7 })
				tween(line, 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 1 })
			end)
		else
			halo(under, px(21.5), px(21.5), px(110), WARM, 0.15, 0.6)
			burst(under, px(21.5), px(21.5), px(52), 6, 0.5, 10)
			-- STORE's own tile, gold: its lip, its face's fade, and the
			-- toolbox taking turns with its icon (TileRaised's pieces).
			local face = tile and tile:FindFirstChild("Face")
			local top = face and face:FindFirstChild("Top")
			local lip = face and face:FindFirstChild("Lip")
			local lid = top and top:FindFirstChild("Lid")
			local icon = top and top:FindFirstChild("Icon")
			local paint = lid and lid:FindFirstChildOfClass("UIGradient")
			if top and top:IsA("GuiObject") and lip and lip:IsA("ImageLabel") and paint and icon and icon:IsA("GuiObject") then
				local wasLip, wasPaint = lip.ImageColor3, paint.Color
				lip.ImageColor3 = GOLD_TILE.lip
				local keys = {}
				for i, k in wasPaint.Keypoints do
					keys[i] = ColorSequenceKeypoint.new(k.Time, if i <= #wasPaint.Keypoints / 2 then GOLD_TILE.from else GOLD_TILE.to)
				end
				paint.Color = ColorSequence.new(keys)
				local w = px(31)
				local b = Make.image(top, "CaseToolbox", Make.art.toolbox, nil, 1)
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Position = icon.Position
				b.Size = UDim2.fromOffset(w, math.floor(w * TOOLBOX_TALL))
				b.ZIndex = icon.ZIndex + 1
				local pop = Make.scale(b)
				planted = b
				local wasShown = icon.Visible
				undo = function()
					if lip.Parent then
						lip.ImageColor3 = wasLip
					end
					if paint.Parent then
						paint.Color = wasPaint
					end
					if icon.Parent then
						icon.Visible = wasShown
					end
					b:Destroy()
				end
				-- The shop, then the toolbox, each two seconds.
				loop(mine, 2, 4, function()
					icon.Visible = false
					b.ImageTransparency = 0
					pop.Scale = 0.6
					tween(pop, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
					task.wait(2)
					if gen == mine and b.Parent then
						b.ImageTransparency = 1
						icon.Visible = wasShown
					end
				end)
			end
			-- The light across the tile's face.
			local glint = Make.frame(over, "Glint")
			glint.Size = UDim2.fromOffset(size.X, math.floor(size.Y * 109 / 120))
			local band = sheenOn(glint, px(11), 0.2)
			loop(mine, 0.5, 2, function()
				band.Offset = Vector2.new(-1, 0)
				tween(band, 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Offset = Vector2.new(1, 0) })
			end)
			local flag = ribbon(over, free, px(14), px(11), math.max(1, px(1.2)))
			flag.Position = UDim2.fromOffset(px(26), px(-5))
			flag.Rotation = 6
			flag.ZIndex = 3
			sway(flag, 1, { Rotation = -1 })
			hitAt(px(22), px(-12), px(44), px(30))
		end

		chip.Text = `BUBBLE {lookNow()}/{#LOOKS}`
		chip.Position = UDim2.fromOffset(at.X + size.X + px(34), at.Y + size.Y + px(14))
	end

	local function show()
		up = true
		under.Visible = true
		over.Visible = true
		chip.Visible = true
	end

	local function hide()
		up = false
		clear()
		laid = ""
		under.Visible = false
		over.Visible = false
		chip.Visible = false
	end

	-- Builds against STORE's place; only when that, or the look, has changed,
	-- or the top row has redrawn the tile a look had painted.
	local function place(abs: Vector2, size: Vector2, tile: GuiButton?)
		local key = `{abs.X},{abs.Y},{size.X},{size.Y},{lookNow()}`
		local lost = planted ~= nil and (planted :: Instance).Parent == nil
		if key == laid and not lost then
			return
		end
		laid = key
		-- STORE's place in this gui's own pixels.
		build(abs - gui.AbsolutePosition, size, tile)
	end

	-- The case's state changes a few times a day: looked at twice a second.
	-- STORE's place is followed every frame (the row slides in).
	local want = false
	task.spawn(function()
		while gui.Parent do
			want = waiting()
			task.wait(0.5)
		end
	end)
	RunService.RenderStepped:Connect(function()
		local at, size, tile = nil, nil, nil
		if want and not blocked() and not ClearUi.on() and player:GetAttribute("GarageOpen") ~= true then
			at, size, tile = TopBar.storeRect()
		end
		if at and size and size.X > 0 then
			place(at, size, tile)
			if not up then
				show()
			end
		elseif up then
			hide()
		end
	end)
end

return StoreBubble
