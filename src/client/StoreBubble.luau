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
-- toolbox, and the owner took four to try in game ("implement 1,3,4,6 and
-- let me choose"), then kept two ("narrow the options down to options 1 and 4
-- but polish both. proportions lineup smoothness make sure effects dont get
-- cut off"); the tag and the medallion are deleted. By the LocalPlayer
-- attribute `BubbleLook` (1 or 2), walked by the BUBBLE chip by STORE:
--   1 box   (concept 1) the toolbox itself on STORE's corner, rocking and
--           hopping, light turning behind it, a red FREE ribbon under it,
--           STORE glowing
--   2 gold  (concept 6) nothing beside STORE: the tile itself gold and
--           glowing, its icon fading in turn with the toolbox, a red FREE
--           flag on its corner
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
local LOOKS = { "box", "gold" }
local TILE = 43 -- the tile the concepts were drawn against, px

local RED = { top = Color3.fromHex("#FF5A68"), foot = Color3.fromHex("#E3223F"), lip = Color3.fromHex("#8C1026") }
local RAY = Color3.fromRGB(255, 214, 120)
local WARM = Color3.fromRGB(255, 190, 90)
local WHITE = Color3.new(1, 1, 1)
-- The gold STORE of look 4: its face's two colours and its lip.
-- Deep enough that the tile's white icon and word still read on it.
local GOLD_TILE = { from = Color3.fromHex("#FFD75E"), to = Color3.fromHex("#F5A524"), lip = Color3.fromHex("#9A5A0C") }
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
	sway(g, 1.4, { ImageTransparency = dim })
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
		-- Its lights reach past STORE toward the screen's edge: not cut off
		-- at a notch's strip.
		g.ClipToDeviceSafeArea = false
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
		local id = LOOKS[lookNow()]

		if id == "box" then
			halo(under, px(21.5), px(21.5), px(104), WARM, 0.15, 0.55)
			burst(under, px(52), px(6), px(46), 3, 0.15, 14)
			-- The toolbox stands on STORE's far top corner, leaning; it rocks a
			-- little all the time and hops now and then. Its shadow on the tile
			-- thins as it leaves it.
			local foot = Vector2.new(px(53), px(21))
			local shade = Make.image(over, "Shade", Make.art.spot, Color3.new(), 0.55)
			shade.AnchorPoint = Vector2.new(0.5, 0.5)
			shade.Position = UDim2.fromOffset(foot.X, foot.Y - px(1))
			shade.Size = UDim2.fromOffset(px(34), px(9))
			local rock = point(over, "Rock", foot.X, foot.Y)
			rock.Rotation = 9
			rock.ZIndex = 2
			sway(rock, 1.3, { Rotation = 6 })
			local w = px(38)
			local box = Make.image(rock, "Toolbox", Make.art.toolbox)
			box.AnchorPoint = Vector2.new(0.5, 1)
			box.Size = UDim2.fromOffset(w, math.floor(w * TOOLBOX_TALL))
			-- The ribbon under it, its middle under the toolbox's.
			local rib = ribbon(over, free, px(15), px(11.5), math.max(1, px(1.2)))
			rib.AnchorPoint = Vector2.new(0.5, 0.5)
			rib.Position = UDim2.fromOffset(foot.X + px(1), foot.Y + px(6))
			rib.Rotation = -5
			rib.ZIndex = 3
			local squeeze = Make.scale(rib)
			hitAt(px(30), px(-16), px(46), px(52))
			-- The hop: up off the corner and down again, twice, the second
			-- small; the ribbon gives a little as it lands.
			loop(mine, 1.4, 3, function()
				for _, lift in { 9, 4 } do
					local t = 0.1 + lift * 0.012
					tween(box, t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Position = UDim2.fromOffset(0, -px(lift)) })
					tween(shade, t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { ImageTransparency = 0.85 })
					task.wait(t)
					tween(box, t, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Position = UDim2.fromOffset(0, 0) })
					tween(shade, t, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { ImageTransparency = 0.55 })
					task.wait(t)
					squeeze.Scale = 1.08
					tween(squeeze, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1 })
				end
			end)
		else
			halo(under, px(21.5), px(21.5), px(116), WARM, 0.2, 0.58)
			burst(under, px(21.5), px(21.5), px(56), 4, 0.18, 16)
			-- STORE's own tile, gold: its lip, its face's fade, and the
			-- toolbox taking turns with its icon (TileRaised's pieces).
			local face = tile and tile:FindFirstChild("Face")
			local top = face and face:FindFirstChild("Top")
			local lip = face and face:FindFirstChild("Lip")
			local lid = top and top:FindFirstChild("Lid")
			local icon = top and top:FindFirstChild("Icon")
			local drawing = icon and icon:FindFirstChild("Drawing")
			local paint = lid and lid:FindFirstChildOfClass("UIGradient")
			if top and top:IsA("GuiObject") and lip and lip:IsA("ImageLabel") and paint and icon and icon:IsA("ImageLabel") and drawing and drawing:IsA("ImageLabel") then
				local wasLip, wasPaint = lip.ImageColor3, paint.Color
				local wasIcon, wasDrawing = icon.ImageTransparency, drawing.ImageTransparency
				lip.ImageColor3 = GOLD_TILE.lip
				local keys = {}
				for i, k in wasPaint.Keypoints do
					keys[i] = ColorSequenceKeypoint.new(k.Time, if i <= #wasPaint.Keypoints / 2 then GOLD_TILE.from else GOLD_TILE.to)
				end
				paint.Color = ColorSequence.new(keys)
				local w = px(27)
				local b = Make.image(top, "CaseToolbox", Make.art.toolbox, nil, 1)
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Position = icon.Position
				b.Size = UDim2.fromOffset(w, math.floor(w * TOOLBOX_TALL))
				b.ZIndex = icon.ZIndex + 1
				local pop = Make.scale(b)
				planted = b
				undo = function()
					if lip.Parent then
						lip.ImageColor3 = wasLip
					end
					if paint.Parent then
						paint.Color = wasPaint
					end
					if icon.Parent then
						icon.ImageTransparency = wasIcon
					end
					if drawing.Parent then
						drawing.ImageTransparency = wasDrawing
					end
					b:Destroy()
				end
				-- The shop, then the toolbox, each two seconds: one fades as
				-- the other comes up to its size.
				local OUT, IN = Enum.EasingDirection.Out, Enum.EasingStyle.Quad
				loop(mine, 2, 4, function()
					tween(icon, 0.18, IN, OUT, { ImageTransparency = 1 })
					tween(drawing, 0.18, IN, OUT, { ImageTransparency = 1 })
					pop.Scale = 0.7
					tween(b, 0.18, IN, OUT, { ImageTransparency = 0 })
					tween(pop, 0.3, Enum.EasingStyle.Back, OUT, { Scale = 1 })
					task.wait(2)
					if gen == mine and b.Parent then
						tween(b, 0.18, IN, OUT, { ImageTransparency = 1 })
						tween(icon, 0.18, IN, OUT, { ImageTransparency = wasIcon })
						tween(drawing, 0.18, IN, OUT, { ImageTransparency = wasDrawing })
					end
				end)
			end
			-- The light across the tile's face.
			local glint = Make.frame(over, "Glint")
			glint.Size = UDim2.fromOffset(size.X, math.floor(size.Y * 109 / 120))
			local band = sheenOn(glint, px(11), 0.35)
			loop(mine, 0.5, 2.6, function()
				band.Offset = Vector2.new(-1, 0)
				tween(band, 0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, { Offset = Vector2.new(1, 0) })
			end)
			-- The flag on its far top corner, its middle on the corner.
			local flag = ribbon(over, free, px(14), px(11), math.max(1, px(1.2)))
			flag.AnchorPoint = Vector2.new(0.5, 0.5)
			flag.Position = UDim2.fromOffset(px(40), px(3))
			flag.Rotation = 7
			flag.ZIndex = 3
			sway(flag, 1.2, { Rotation = 2 })
			hitAt(px(18), px(-12), px(44), px(30))
		end

		chip.Text = `BUBBLE {lookNow()}/{#LOOKS}`
		chip.Position = UDim2.fromOffset(at.X + size.X + px(40), at.Y + size.Y + px(18))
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
