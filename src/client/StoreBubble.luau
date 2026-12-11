--!strict
-- The daily case's bubble: a small gold speech bubble that sticks out of the
-- top row's STORE button while today's free case is unopened, saying so, and
-- breathes a little. A tap on it opens the store, as STORE does.
--
-- The owner, 2026-12-11: "the free case popup that comes that we have right
-- now. it looks bad so remove it. instead have a little speechbuble type
-- thing that sticks out of the store icon saying free case or daily case ...
-- and pulsates maybe ... like other video games have". It replaced the
-- pop-outs (Popouts, PopoutConfig: the block that slid in from the screen's
-- left edge, 2026-11-12), which are deleted, with the other things that block
-- said (a starred drop back, the week's set, new drops, a pass).
--
-- It stands wherever STORE stands (TopBar.storeRect): beside it when STORE is
-- a tile at the screen's left edge, under it when STORE is on the row. It is
-- up only while STORE is: not over a menu, the garage, the welcome or CLEAR
-- UI. STORE stays up while driving, so the bubble does too.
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

local K = {
	-- The bubble's height: a share of STORE's, between these pixels.
	tall = 0.6,
	least = 22,
	most = 32,
	-- What takes the tap is at least this tall (UI_SYSTEM.md's tap target),
	-- centred on the bubble, which is shorter.
	tap = 44,
	word = 0.5, -- the word's size, a share of the bubble's height
	pad = 0.45, -- room each side of the word, a share of the height
	tail = 0.42, -- the tail's side (a square on its corner), a share of the height
	gap = 0.1, -- between STORE and the tail's point, a share of the height
	-- STORE counts as at the left edge (the bubble beside it) while its
	-- middle is within this share of the screen's width.
	edge = 0.3,
	-- The breath: up to this size and back, this many seconds each way. Up:
	-- louder. 1 is still.
	swell = 1.07,
	beat = 0.75,
	enter = 0.18, -- seconds to grow out of STORE when it comes up
	from = 0.8, -- the size it grows from
}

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

	-- The holder is a point: the tail's tip. The bubble grows from it.
	local holder = Make.frame(gui, "Bubble")
	holder.Size = UDim2.fromOffset(0, 0)
	holder.Visible = false
	local scale = Make.scale(holder)
	local gold = Theme.raised.gold
	local tail = Make.frame(holder, "Tail", gold.top, 0)
	tail.AnchorPoint = Vector2.new(0.5, 0.5)
	tail.Rotation = 45
	local body = Instance.new("TextButton")
	body.Name = "Open"
	body.Text = ""
	body.AutoButtonColor = false
	body.BorderSizePixel = 0
	body.BackgroundColor3 = Color3.new(1, 1, 1)
	body.ZIndex = 2
	body.Parent = holder
	local corner = Make.corner(body, 8)
	local fade = Instance.new("UIGradient")
	fade.Color = ColorSequence.new(gold.top, gold.foot)
	fade.Rotation = 90
	fade.Parent = body
	local word = Make.text(body, "Word", Loc.t("bubble.case"), Theme.type.label, gold.ink)
	word.TextTruncate = Enum.TextTruncate.None
	word.Size = UDim2.fromScale(1, 1)
	word.ZIndex = 3
	local function tapped()
		Sound.play("select")
		open("today")
	end
	body.Activated:Connect(tapped)
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.AnchorPoint = Vector2.new(0.5, 0.5)
	hit.Position = UDim2.fromScale(0.5, 0.5)
	hit.ZIndex = 4
	hit.Parent = body
	hit.Activated:Connect(tapped)

	local up = false
	local breath: Tween? = nil
	local laid = ""

	local function still()
		if breath then
			breath:Cancel()
			breath = nil
		end
	end

	local function show()
		up = true
		holder.Visible = true
		still()
		if Motion.calm() then
			scale.Scale = 1
			return
		end
		scale.Scale = K.from
		local grow = TweenService:Create(scale, TweenInfo.new(K.enter, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
		breath = grow
		grow.Completed:Once(function(state)
			if state ~= Enum.PlaybackState.Completed or breath ~= grow then
				return
			end
			local b = TweenService:Create(scale, TweenInfo.new(K.beat, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = K.swell })
			breath = b
			b:Play()
		end)
		grow:Play()
	end

	local function hide()
		up = false
		still()
		holder.Visible = false
	end

	-- Lays the bubble out against STORE's place; only when that has changed.
	local function place(at: Vector2, size: Vector2)
		local screen = gui.AbsoluteSize
		local key = `{at.X},{at.Y},{size.X},{size.Y},{screen.X},{screen.Y}`
		if key == laid then
			return
		end
		laid = key
		local h = math.clamp(math.floor(size.Y * K.tall + 0.5), K.least, K.most)
		word.TextSize = math.floor(h * K.word + 0.5)
		local w = math.ceil(word.TextBounds.X) + 2 * math.floor(h * K.pad + 0.5)
		local t = math.floor(h * K.tail + 0.5)
		local reach = t * 0.7 -- the tail's corner to its middle
		local gap = math.floor(h * K.gap + 0.5)
		-- STORE's place in this gui's own pixels.
		local x, y = at.X - gui.AbsolutePosition.X, at.Y - gui.AbsolutePosition.Y
		tail.Size = UDim2.fromOffset(t, t)
		body.Size = UDim2.fromOffset(w, h)
		hit.Size = UDim2.fromOffset(w, math.max(h, K.tap))
		corner.CornerRadius = UDim.new(0, math.floor(h * 0.36 + 0.5))
		local beside = x + size.X / 2 < screen.X * K.edge and x + size.X + gap + reach + w <= screen.X
		if beside then
			-- Out of STORE's right side, the tail pointing back at it.
			holder.Position = UDim2.fromOffset(x + size.X + gap, y + size.Y / 2)
			tail.Position = UDim2.fromOffset(reach, 0)
			tail.BackgroundColor3 = gold.top:Lerp(gold.foot, 0.5)
			body.AnchorPoint = Vector2.new(0, 0.5)
			body.Position = UDim2.fromOffset(reach, 0)
		else
			-- Hanging under STORE, the tail pointing up; kept on the screen.
			local mid = x + size.X / 2
			local left = math.clamp(mid - w / 2, 4, math.max(screen.X - w - 4, 4))
			holder.Position = UDim2.fromOffset(mid, y + size.Y + gap)
			tail.Position = UDim2.fromOffset(0, reach)
			tail.BackgroundColor3 = gold.top
			body.AnchorPoint = Vector2.new(0, 0)
			body.Position = UDim2.fromOffset(left - mid, reach)
		end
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
