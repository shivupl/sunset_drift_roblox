--!strict
-- The small turning ring that says something is on its way: a car being
-- spawned or swapped, a room behind its black, the next car for the turntable
-- (the owner, 2026-12-28: "add a small tiny loading indicator between things
-- like spawning cars, switching cars, etc wherever there is a bit of a
-- buffer"). One ring for the whole game: in the middle of a black screen, else
-- under the top row, where no page has anything. A wait shorter than `after`
-- shows nothing, so a quick one never flickers.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Busy = {}

local LOOK = {
	size = 22, -- the ring, and how thick
	thick = 3,
	disc = 40, -- the dark round behind it over the world, and its see-through
	discAlpha = 0.35,
	top = 92, -- its middle, from the screen's top
	turn = 1.1, -- turns a second
	after = 0.25, -- a wait this long before it shows
	least = 0.35, -- once shown, at least this long
	fade = 0.15,
	order = 60, -- over the garage's black (GarageView, 50)
}
-- The longest it stays for a car that never comes.
local SEAT_SECONDS = 8

local waits: { [{}]: boolean } = {} -- each wait under way: whether behind a black
local disc: Frame? = nil
local ring: Frame? = nil
local stroke: UIStroke? = nil
local shownAt: number? = nil
local running = false

local function build(): (Frame, Frame, UIStroke)
	local d, r, s = disc, ring, stroke
	if d and r and s and d.Parent then
		return d, r, s
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaBusy"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = LOOK.order
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local back = Instance.new("Frame")
	back.Name = "Disc"
	back.AnchorPoint = Vector2.new(0.5, 0.5)
	back.Size = UDim2.fromOffset(LOOK.disc, LOOK.disc)
	back.BackgroundColor3 = Theme.color.ground
	back.BackgroundTransparency = 1
	back.BorderSizePixel = 0
	back.Visible = false
	back.Parent = gui
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = back
	local circle = Instance.new("Frame")
	circle.Name = "Ring"
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromOffset(LOOK.size, LOOK.size)
	circle.BackgroundTransparency = 1
	circle.Parent = back
	round:Clone().Parent = circle
	local line = Instance.new("UIStroke")
	line.Thickness = LOOK.thick
	line.Color = Theme.color.gold
	line.Transparency = 1
	line.Parent = circle
	-- Bright on one side and gone on the other: the turn is seen.
	local tail = Instance.new("UIGradient")
	tail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.45, 0.35),
		NumberSequenceKeypoint.new(1, 1),
	})
	tail.Parent = line
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	disc, ring, stroke = back, circle, line
	return back, circle, line
end

local function run()
	if running then
		return
	end
	running = true
	task.spawn(function()
		task.wait(LOOK.after)
		if next(waits) then
			local back, circle, line = build()
			local covered = false
			for _, black in waits do
				covered = covered or black
			end
			back.Position = if covered then UDim2.fromScale(0.5, 0.5) else UDim2.new(0.5, 0, 0, LOOK.top)
			back.Visible = true
			local ease = TweenInfo.new(LOOK.fade, Enum.EasingStyle.Quad)
			TweenService:Create(line, ease, { Transparency = 0 }):Play()
			TweenService:Create(back, ease, { BackgroundTransparency = if covered then 1 else LOOK.discAlpha }):Play()
			local began = os.clock()
			shownAt = began
			while next(waits) or os.clock() - began < LOOK.least do
				circle.Rotation = (circle.Rotation + RunService.RenderStepped:Wait() * 360 * LOOK.turn) % 360
			end
			TweenService:Create(line, ease, { Transparency = 1 }):Play()
			TweenService:Create(back, ease, { BackgroundTransparency = 1 }):Play()
			local gone = os.clock() + LOOK.fade
			while os.clock() < gone do
				circle.Rotation = (circle.Rotation + RunService.RenderStepped:Wait() * 360 * LOOK.turn) % 360
			end
			back.Visible = false
			shownAt = nil
		end
		running = false
		if next(waits) then
			run()
		end
	end)
end

-- A wait begins; call what it returns when it is over (more than once does no
-- harm). `covered`: behind a black screen.
function Busy.start(covered: boolean?): () -> ()
	local token = {}
	waits[token] = covered == true
	run()
	return function()
		waits[token] = nil
	end
end

-- For as long as `fn` runs, whatever becomes of it.
function Busy.during<T...>(fn: () -> T...): T...
	local done = Busy.start()
	local out = table.pack(pcall(fn))
	done()
	if not out[1] then
		error(out[2], 0)
	end
	return table.unpack(out :: any, 2, out.n)
end

-- Until the player sits in another seat than now: a car asked for is here.
function Busy.untilSeated()
	local character = Players.LocalPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end
	local was = hum.SeatPart
	local done = Busy.start()
	task.spawn(function()
		local by = os.clock() + SEAT_SECONDS
		while os.clock() < by and hum.Parent and hum.Health > 0 do
			local seat = hum.SeatPart
			if seat and seat ~= was then
				break
			end
			task.wait()
		end
		done()
	end)
end

-- Whether it is on the screen (Studio's checks).
function Busy.shown(): boolean
	return shownAt ~= nil
end

return Busy
