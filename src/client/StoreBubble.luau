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
-- The first one, a flat gold pill with a square for a tail that swelled and
-- shrank, the owner called horrible the same day: "please be more creative
-- and polish it more". So four looks to choose from, each in the raised
-- language of the tile it hangs on (a face over a darker lip), each with a
-- move of its own instead of the swelling, by the LocalPlayer attribute
-- `BubbleLook` (1 to 4), walked by the BUBBLE chip under it:
--   1 tag      a white speech bubble with a tail, FREE in the sunset's red;
--              it nudges out of STORE twice every few seconds
--   2 sticker  the orange action's fade, white words and a white edge,
--              slapped on STORE's corner at a tilt; it wiggles, and a light
--              runs across it
--   3 badge    a small red FREE on STORE's corner, a ring going out from it
--   4 ticket   the game's slanted dark block edged in gold, gold words, a
--              warm light breathing behind it; it does not move
--
-- It stands wherever STORE stands (TopBar.storeRect), and is up only while
-- STORE is: not over a menu, the garage, the welcome or CLEAR UI. STORE stays
-- up while driving, so it does too.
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
local LOOKS = { "tag", "sticker", "badge", "ticket" }

local K = {
	-- Each look's height, a share of STORE's, and the least it may be, px.
	tall = { tag = 0.7, sticker = 0.58, badge = 0.42, ticket = 0.62 },
	least = { tag = 26, sticker = 22, badge = 16, ticket = 24 },
	word = { tag = 0.5, sticker = 0.54, badge = 0.62, ticket = 0.5 }, -- the word's size, a share of the height
	pad = 0.5, -- room each side of the word, a share of the height
	lip = 3, -- how far the lip shows under a face, px
	gap = 3, -- between STORE and what sticks out of it, px
	tilt = -6, -- the sticker's lean, degrees
	-- What takes the tap is at least this tall (UI_SYSTEM.md's tap target).
	tap = 44,
	-- STORE counts as at the left edge (the call beside it) while its middle
	-- is within this share of the screen's width; else it hangs under STORE.
	edge = 0.3,
	every = 2.6, -- seconds between a look's moves
	enter = 0.22, -- seconds to grow out of STORE when it comes up
	from = 0.7, -- the size it grows from
}

local RED = Theme.raised.primary.foot
local WARM = Color3.fromRGB(255, 146, 72)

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

local function fall(o: GuiObject, top: Color3, foot: Color3, turn: number)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(top, foot)
	g.Rotation = turn
	g.Parent = o
end

-- A word in its look's size, measured: the label and its width.
local function wordOf(parent: Instance, text: string, size: number, ink: Color3): (TextLabel, number)
	local l = Make.text(parent, "Word", text, Theme.type.label, ink)
	l.RichText = true
	l.TextSize = size
	l.TextTruncate = Enum.TextTruncate.None
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.Size = UDim2.fromScale(1, 1)
	return l, math.ceil(l.TextBounds.X)
end

-- A rounded face over its lip, in `body`.
local function raised(body: Frame, r: Theme.Raised, radius: number): Frame
	local lip = Make.frame(body, "Lip", r.lip, 0)
	lip.Position = UDim2.fromOffset(0, K.lip)
	lip.Size = UDim2.fromScale(1, 1)
	Make.corner(lip, radius)
	local face = Make.frame(body, "Face", Color3.new(1, 1, 1), 0)
	face.Size = UDim2.fromScale(1, 1)
	face.ZIndex = 2
	Make.corner(face, radius)
	fall(face, r.top, r.foot, r.turn)
	return face
end

-- `open`: shows a store page by its tab's id. `blocked`: true while a menu
-- or the welcome covers the screen.
function StoreBubble.start(open: (tab: string) -> (), blocked: () -> boolean)
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaStoreBubble"
	gui.ResetOnSpawn = false
	-- As the top row's gui: STORE stands in Roblox's top bar.
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 22
	gui.Parent = player:WaitForChild("PlayerGui")

	-- The holder is a point on STORE: what is built in it grows from there.
	local holder = Make.frame(gui, "Bubble")
	holder.Size = UDim2.fromOffset(0, 0)
	holder.Visible = false
	local scale = Make.scale(holder)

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

	local function tapped()
		Sound.play("select")
		open("today")
	end

	local function hitOn(body: GuiObject, tall: number)
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.AnchorPoint = Vector2.new(0.5, 0.5)
		hit.Position = UDim2.fromScale(0.5, 0.5)
		hit.Size = UDim2.new(1, 0, 0, tall)
		hit.ZIndex = 9
		hit.Parent = body
		hit.Activated:Connect(tapped)
	end

	-- Runs `move` every K.every while this build stands (not under Reduce
	-- Motion: the call is then still).
	local function loop(mine: number, first: number, move: () -> ())
		if Motion.calm() then
			return
		end
		task.spawn(function()
			task.wait(first)
			while gen == mine and gui.Parent do
				move()
				task.wait(K.every)
			end
		end)
	end

	-- Builds the look against STORE at `at`, `size` (this gui's pixels).
	local function build(at: Vector2, size: Vector2, beside: boolean)
		gen += 1
		local mine = gen
		for _, c in holder:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		local id = LOOKS[lookNow()]
		local h = math.max(math.floor(size.Y * K.tall[id] + 0.5), K.least[id])
		local text = math.floor(h * K.word[id] + 0.5)
		local pad = math.floor(h * K.pad + 0.5)
		local full, free = Loc.t("bubble.case"), Loc.t("bubble.free")
		local mover = Make.frame(holder, "Mover")
		mover.Size = UDim2.fromOffset(0, 0)
		local body = Make.frame(mover, "Body")
		body.ZIndex = 2

		if id == "tag" then
			-- FREE in the sunset's red, the rest dark.
			local a, b = string.find(full, free, 1, true)
			local rich = if a and b then `{string.sub(full, 1, a - 1)}<font color="#{RED:ToHex()}">{free}</font>{string.sub(full, b + 1)}` else full
			local light = Theme.raised.light
			local face = raised(body, light, math.floor(h * 0.36 + 0.5))
			local word, w = wordOf(face, rich, text, light.ink)
			word.ZIndex = 3
			local t = math.floor(h * 0.44 + 0.5)
			local reach = math.floor(t * 0.7 + 0.5)
			local tail = Make.frame(mover, "Tail", light.top:Lerp(light.foot, if beside then 0.5 else 0), 0)
			tail.AnchorPoint = Vector2.new(0.5, 0.5)
			tail.Rotation = 45
			tail.Size = UDim2.fromOffset(t, t)
			body.Size = UDim2.fromOffset(w + 2 * pad, h)
			if beside then
				holder.Position = UDim2.fromOffset(at.X + size.X + K.gap, at.Y + size.Y / 2)
				tail.Position = UDim2.fromOffset(reach, 0)
				body.AnchorPoint = Vector2.new(0, 0.5)
				body.Position = UDim2.fromOffset(reach, 0)
			else
				holder.Position = UDim2.fromOffset(at.X + size.X / 2, at.Y + size.Y + K.gap)
				tail.Position = UDim2.fromOffset(0, reach)
				body.AnchorPoint = Vector2.new(0.5, 0)
				body.Position = UDim2.fromOffset(0, reach)
			end
			-- The nudge: out of STORE and back, twice.
			local out = if beside then UDim2.fromOffset(6, 0) else UDim2.fromOffset(0, 6)
			loop(mine, 1.2, function()
				for _ = 1, 2 do
					tween(mover, 0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Position = out })
					task.wait(0.11)
					tween(mover, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Position = UDim2.fromOffset(0, 0) })
					task.wait(0.3)
				end
			end)
		elseif id == "sticker" then
			local r = Theme.raised.primary
			local radius = math.floor(h * 0.3 + 0.5)
			local face = raised(body, r, radius)
			Make.stroke(face, Color3.new(1, 1, 1), 1.5, 0)
			local word, w = wordOf(face, full, text, r.ink)
			word.ZIndex = 3
			body.Size = UDim2.fromOffset(w + 2 * pad, h)
			body.AnchorPoint = Vector2.new(0.12, 0.5)
			body.Rotation = K.tilt
			-- On STORE's far top corner, a little over the tile.
			holder.Position = UDim2.fromOffset(at.X + size.X - 2, at.Y + size.Y * 0.24)
			-- The light that runs across it: the face's own shape, clear but
			-- for one leaning band.
			local shine = Make.frame(face, "Shine", Color3.new(1, 1, 1), 0)
			shine.Size = UDim2.fromScale(1, 1)
			shine.ZIndex = 4
			Make.corner(shine, radius)
			local band = Instance.new("UIGradient")
			band.Rotation = 20
			band.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.38, 1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(0.62, 1),
				NumberSequenceKeypoint.new(1, 1),
			})
			band.Offset = Vector2.new(-1, 0)
			band.Parent = shine
			loop(mine, 1, function()
				for _, turn in { K.tilt - 7, K.tilt + 5, K.tilt - 3, K.tilt } do
					tween(body, 0.09, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, { Rotation = turn })
					task.wait(0.09)
				end
				band.Offset = Vector2.new(-1, 0)
				tween(band, 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Offset = Vector2.new(1, 0) })
			end)
		elseif id == "badge" then
			local word, w = wordOf(body, free, text, Color3.new(1, 1, 1))
			word.ZIndex = 3
			body.BackgroundColor3 = RED
			body.BackgroundTransparency = 0
			body.Size = UDim2.fromOffset(w + math.floor(h * 0.8 + 0.5), h)
			body.AnchorPoint = Vector2.new(0.5, 0.5)
			Make.corner(body, Theme.radius.pill)
			Make.stroke(body, Color3.new(1, 1, 1), 1.5, 0)
			-- Its middle on STORE's far top corner.
			holder.Position = UDim2.fromOffset(at.X + size.X - 3, at.Y + 3)
			-- The ring going out from it.
			local ring = Make.frame(mover, "Ring")
			ring.AnchorPoint = Vector2.new(0.5, 0.5)
			ring.Size = body.Size
			Make.corner(ring, Theme.radius.pill)
			local line = Make.stroke(ring, RED, 2, 1)
			local grow = Make.scale(ring)
			loop(mine, 0.8, function()
				grow.Scale = 1
				line.Transparency = 0.1
				tween(grow, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1.9 })
				tween(line, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 1 })
				task.wait(1.1)
				grow.Scale = 1
				line.Transparency = 0.1
				tween(grow, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = 1.9 })
				tween(line, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Transparency = 1 })
			end)
		else
			-- The ticket: the slanted block, gold round a dark middle.
			local lean = Make.lean(h)
			local _, w = wordOf(body, full, text, Theme.color.gold)
			body.Size = UDim2.fromOffset(w + 2 * pad + lean, h)
			local glow = Make.image(mover, "Glow", Make.art.glow, WARM, 0.45)
			glow.AnchorPoint = Vector2.new(0.5, 0.5)
			glow.Size = UDim2.fromOffset(math.floor(body.Size.X.Offset * 1.5), math.floor(h * 2.8))
			local rim = Make.image(body, "Rim", "", Theme.color.gold, 0)
			Make.shape(rim, h, true)
			rim.Size = UDim2.fromScale(1, 1)
			local back = Make.image(body, "Back", "", Theme.raised.block.top, 0)
			Make.shape(back, h - 4, true)
			back.Position = UDim2.fromOffset(2, 2)
			back.Size = UDim2.new(1, -4, 1, -4)
			back.ZIndex = 2
			local word = body:FindFirstChild("Word") :: TextLabel
			word.ZIndex = 3
			if beside then
				holder.Position = UDim2.fromOffset(at.X + size.X + K.gap, at.Y + size.Y / 2)
				body.AnchorPoint = Vector2.new(0, 0.5)
				glow.Position = UDim2.fromOffset(body.Size.X.Offset / 2, 0)
			else
				holder.Position = UDim2.fromOffset(at.X + size.X / 2, at.Y + size.Y + K.gap)
				body.AnchorPoint = Vector2.new(0.5, 0)
				glow.Position = UDim2.fromOffset(0, h / 2)
			end
			-- The light behind it breathes; the block is still.
			if not Motion.calm() then
				TweenService:Create(glow, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { ImageTransparency = 0.8 }):Play()
			end
		end
		hitOn(body, math.max(h, if id == "badge" then 30 else K.tap))

		chip.Text = `BUBBLE {lookNow()}/{#LOOKS}`
		chip.Position = UDim2.fromOffset(at.X + size.X + 10, at.Y + size.Y + 8)
	end

	local function show()
		up = true
		holder.Visible = true
		chip.Visible = true
		if Motion.calm() then
			scale.Scale = 1
			return
		end
		scale.Scale = K.from
		tween(scale, K.enter, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
	end

	local function hide()
		up = false
		gen += 1
		laid = ""
		holder.Visible = false
		chip.Visible = false
	end

	-- Builds against STORE's place; only when that, or the look, has changed.
	local function place(abs: Vector2, size: Vector2)
		local screen = gui.AbsoluteSize
		local key = `{abs.X},{abs.Y},{size.X},{size.Y},{screen.X},{lookNow()}`
		if key == laid then
			return
		end
		laid = key
		-- STORE's place in this gui's own pixels.
		local at = abs - gui.AbsolutePosition
		build(at, size, at.X + size.X / 2 < screen.X * K.edge)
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
		local at, size = nil, nil
		if want and not blocked() and not ClearUi.on() and player:GetAttribute("GarageOpen") ~= true then
			at, size = TopBar.storeRect()
		end
		if at and size and size.X > 0 then
			place(at, size)
			if not up then
				show()
			end
		elseif up then
			hide()
		end
	end)
end

return StoreBubble
