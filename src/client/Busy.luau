--!strict
-- The small turning ring that says something is on its way: a car being
-- spawned or swapped, a room behind its black, the next car for the turntable
-- (the owner, 2026-12-28: "add a small tiny loading indicator between things
-- like spawning cars, switching cars, etc wherever there is a bit of a
-- buffer"). One for the whole game: in the middle of a black screen, else over
-- the car, a third of the way down. It stands on nothing: its dark disc is gone
-- (the owner: "i dont really like the background blue thing", "slightly more
-- vertically centered"), and a shadow under the shape itself keeps the gold off
-- the sand and the sky. A wait shorter than `after` shows nothing, so a quick
-- one never flickers.
-- What it looks like is one of BusyLooks, by the LocalPlayer's attribute
-- `BusyLook` (client BusyPicker), until the owner has picked: 1, the ring.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local BusyLooks = require(script.Parent:WaitForChild("BusyLooks"))

local Busy = {}
Busy.ATTRIBUTE = "BusyLook"

local LOOK = {
	down = 0.3, -- its middle, a share of the screen's height from the top
	shadow = 0.7, -- how dark the shadow is
	drop = 1, -- how far under the shape it lies, pixels
	after = 0.25, -- a wait this long before it shows
	least = 0.35, -- once shown, at least this long
	fade = 0.15,
	order = 60, -- over the garage's black (GarageView, 50)
}
-- The longest it stays for a car that never comes.
local SEAT_SECONDS = 8

local waits: { [{}]: boolean } = {} -- each wait under way: whether behind a black
local gui: ScreenGui? = nil
local shownAt: number? = nil
local running = false

-- Which look is on.
function Busy.look(): number
	local n = Players.LocalPlayer:GetAttribute(Busy.ATTRIBUTE)
	return if type(n) == "number" and BusyLooks.list[n] then n else 1
end

local function screen(): ScreenGui
	local had = gui
	if had and had.Parent then
		return had
	end
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaBusy"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = LOOK.order
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = g
	return g
end

-- A look and its shadow, where it goes, and what draws them.
local function put(n: number, covered: boolean): (Frame, (t: number, a: number) -> ())
	local look = BusyLooks.list[n]
	local back = Instance.new("Frame")
	back.Name = "Place"
	back.AnchorPoint = Vector2.new(0.5, 0.5)
	back.Position = if covered then UDim2.fromScale(0.5, 0.5) else UDim2.fromScale(0.5, LOOK.down)
	back.Size = UDim2.fromOffset(40, 40)
	back.BackgroundTransparency = 1
	local under = if covered then nil else BusyLooks.shade(look, back) -- (black on black)
	if under then
		under.root.Position += UDim2.fromOffset(0, LOOK.drop)
	end
	local drawn = look.build(back)
	local function draw(t: number, a: number)
		if under then
			under.draw(t, a * LOOK.shadow)
		end
		drawn.draw(t, a)
	end
	draw(0, 0)
	back.Parent = screen()
	return back, draw
end

-- Whether any wait is behind a black screen.
local function behindBlack(): boolean
	for _, black in waits do
		if black then
			return true
		end
	end
	return false
end

local function run()
	if running then
		return
	end
	running = true
	task.spawn(function()
		task.wait(LOOK.after)
		if next(waits) then
			local covered = behindBlack()
			local n = Busy.look()
			local back, draw = put(n, covered)
			local began = os.clock()
			shownAt = began
			local a = 0
			while true do
				local up = next(waits) ~= nil or os.clock() - began < LOOK.least
				local dt = RunService.RenderStepped:Wait()
				a = math.clamp(a + (if up then dt else -dt) / LOOK.fade, 0, 1)
				if not up and a <= 0 then
					break
				end
				-- Another look picked, or the screen gone black meanwhile.
				local now = if next(waits) then behindBlack() else covered
				if Busy.look() ~= n or now ~= covered then
					n, covered = Busy.look(), now
					back:Destroy()
					back, draw = put(n, covered)
				end
				draw(os.clock() - began, a)
			end
			back:Destroy()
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
