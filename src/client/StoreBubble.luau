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
-- toolbox. The owner tried four in game, kept two to be polished, and took
-- concept 6 ("lets go with option 2 - looks good"); the others, the toolbox
-- hopping on STORE's corner among them, and the BUBBLE chip are deleted.
-- What stands: nothing beside STORE. The tile itself is gold and glows, light
-- turning behind it, its icon fading in turn with the toolbox, a light
-- running across its face and a red FREE flag on its far top corner.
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
local Cases = require(Shared:WaitForChild("Cases"))

local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Shine = require(UI:WaitForChild("Shine"))
local sway, burst, halo, ribbon, sheenOn = Shine.sway, Shine.burst, Shine.halo, Shine.ribbon, Shine.sheenOn
local ClearUi = require(script.Parent:WaitForChild("ClearUi"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))

local StoreBubble = {}

local TILE = 43 -- the tile the concepts were drawn against, px

local WARM = Color3.fromRGB(255, 190, 90)
-- The gold STORE: its face's two colours and its lip.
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

local function tween(o: Instance, seconds: number, style: Enum.EasingStyle, dir: Enum.EasingDirection, goal: { [string]: any }): Tween
	local t = TweenService:Create(o, TweenInfo.new(seconds, style, dir), goal)
	t:Play()
	return t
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
		local face = tile and tile:FindFirstChild("Face")
		-- A desktop's tile (TileRaised's `desk`): its pictures drawn for its
		-- size (Make.art.deskTiles, roundSmall), and the light and the flag
		-- placed on its face, not on its button (which is bigger by the gap
		-- round it).
		local desk = face ~= nil and face:IsA("GuiObject") and face:GetAttribute("Desk") == true
		local faceAt, faceSize = Vector2.zero, size
		local faceTop = face and face:FindFirstChild("Top")
		local faceLid = faceTop and faceTop:FindFirstChild("Lid")
		if desk and face and face:IsA("GuiObject") then
			local tall = faceLid
			faceAt = Vector2.new(face.Position.X.Offset, face.Position.Y.Offset)
			faceSize = Vector2.new(face.Size.X.Offset, if tall and tall:IsA("GuiObject") then tall.Size.Y.Offset else face.Size.Y.Offset)
		end
		local mid = if desk then faceAt + faceSize / 2 else Vector2.new(px(21.5), px(21.5))

		halo(under, math.round(mid.X), math.round(mid.Y), px(116), WARM, 0.2, 0.58)
		local rays = burst(under, math.round(mid.X), math.round(mid.Y), px(56), 4, 0.18, 16)
		if desk then
			for _, ray in rays:GetDescendants() do
				if ray:IsA("ImageLabel") and ray.Name == "Rays" then
					local r = Make.art.deskRays
					ray.Image = Make.art.deskTiles
					ray.ImageRectOffset = r.Min
					ray.ImageRectSize = r.Max - r.Min
				end
			end
		end
		-- STORE's own tile, gold: its lip, its face's fade, and the
		-- toolbox taking turns with its icon (TileRaised's pieces).
		local top = face and face:FindFirstChild("Top")
		local lip = face and face:FindFirstChild("Lip")
		local lid = top and top:FindFirstChild("Lid")
		local icon = top and top:FindFirstChild("Icon")
		local drawing = icon and icon:FindFirstChild("Drawing")
		local paint = lid and lid:FindFirstChildOfClass("UIGradient")
		if top and top:IsA("GuiObject") and lip and lip:IsA("ImageLabel") and paint and icon and icon:IsA("ImageLabel") and drawing and drawing:IsA("ImageLabel") then
			-- A drawn lip (a desktop's, a circle's) is its background.
			local drawnLip = lip.Image == ""
			local wasLip, wasPaint = if drawnLip then lip.BackgroundColor3 else lip.ImageColor3, paint.Color
			local wasIcon, wasDrawing = icon.ImageTransparency, drawing.ImageTransparency
			if drawnLip then
				lip.BackgroundColor3 = GOLD_TILE.lip
			else
				lip.ImageColor3 = GOLD_TILE.lip
			end
			local keys = {}
			for i, k in wasPaint.Keypoints do
				keys[i] = ColorSequenceKeypoint.new(k.Time, if i <= #wasPaint.Keypoints / 2 then GOLD_TILE.from else GOLD_TILE.to)
			end
			paint.Color = ColorSequence.new(keys)
			local w = px(27)
			local b = Make.image(top, "CaseToolbox", Make.art.toolbox, nil, 1)
			if desk then
				local r = Make.art.deskToolbox
				b.Image = Make.art.deskTiles
				b.ImageRectOffset = r.Min
				b.ImageRectSize = r.Max - r.Min
			end
			b.AnchorPoint = Vector2.new(0.5, 0.5)
			b.Position = icon.Position
			b.Size = UDim2.fromOffset(w, math.floor(w * TOOLBOX_TALL))
			b.ZIndex = icon.ZIndex + 1
			local pop = Make.scale(b)
			planted = b
			undo = function()
				if lip.Parent then
					if drawnLip then
						lip.BackgroundColor3 = wasLip
					else
						lip.ImageColor3 = wasLip
					end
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
		local round = px(11)
		if desk and face then
			-- On the face alone, rounded as it is.
			local corner = faceLid and faceLid:FindFirstChildOfClass("UICorner")
			glint.Position = UDim2.fromOffset(faceAt.X, faceAt.Y)
			glint.Size = UDim2.fromOffset(faceSize.X, faceSize.Y)
			round = if corner then corner.CornerRadius.Offset else round
		end
		local band = sheenOn(glint, round, 0.35)
		loop(mine, 0.5, 2.6, function()
			band.Offset = Vector2.new(-1, 0)
			tween(band, 0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, { Offset = Vector2.new(1, 0) })
		end)
		-- The flag on its far top corner, its middle on the corner.
		local flag = ribbon(over, free, px(14), px(11), math.max(1, px(1.2)))
		flag.AnchorPoint = Vector2.new(0.5, 0.5)
		flag.Position = UDim2.fromOffset(px(40), px(3))
		if desk then
			-- Its middle on the face's top far corner, in from it as on a
			-- phone's (3 of 43 px), on whole pixels.
			flag.Position = UDim2.fromOffset(math.round(faceAt.X + faceSize.X - px(3)), math.round(faceAt.Y + px(1)))
			-- The flag's block from the picture drawn 40 px tall.
			for _, part in flag:GetChildren() do
				if part:IsA("ImageLabel") and part.Image == Make.art.round then
					part.Image = Make.art.roundSmall
					part.SliceCenter = Make.art.roundSmallSlice
					part.SliceScale = part.SliceScale * Make.art.panelHeight / Make.art.roundSmallHeight
				end
			end
		end
		flag.Rotation = 7
		flag.ZIndex = 3
		sway(flag, 1.2, { Rotation = 2 })
		hitAt(px(18), px(-12), px(44), px(30))
	end

	local function show()
		up = true
		under.Visible = true
		over.Visible = true
	end

	local function hide()
		up = false
		clear()
		laid = ""
		under.Visible = false
		over.Visible = false
	end

	-- Builds against STORE's place; only when that has changed, or the top row
	-- has redrawn the tile it had painted.
	local function place(abs: Vector2, size: Vector2, tile: GuiButton?)
		local key = `{abs.X},{abs.Y},{size.X},{size.Y}`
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
