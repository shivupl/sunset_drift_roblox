--!strict
-- A picture that shifts between a few (the owner, 2026-12-22: "replace
-- whatever set is there right now with a shifting preview for the passes"):
-- the clock that turns them, and the marks that say which is up.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local Slides = {}

-- Seconds a slide stands, and one gives way to the next.
-- (5.5 until the packs' things rolled by on their banner: a slide stands
-- until most of them have been seen.)
Slides.EVERY = 9
Slides.FADE = 0.45

-- `hold`: the slide up stays (a banner opened).
export type Clock = { next: () -> (), at: () -> number, hold: (on: boolean) -> () }

-- Shows slide `start` at once, then the next every Slides.EVERY for as long
-- as `host` lives and is on screen. `show` paints it; `turned` is told.
function Slides.run(host: GuiObject, n: number, start: number, show: (i: number, instant: boolean) -> (), turned: (i: number) -> ()): Clock
	local at = math.clamp(start, 1, math.max(n, 1))
	local stood = 0
	local held = false
	local function go(i: number, instant: boolean)
		at = i
		stood = 0
		turned(at)
		show(at, instant or Motion.calm())
	end
	go(at, true)
	if n > 1 then
		local link: RBXScriptConnection
		link = RunService.Heartbeat:Connect(function(dt: number)
			if not host:IsDescendantOf(game) then
				link:Disconnect()
				return
			end
			-- (A page waiting at the side of the store's track stands still.)
			local cam = workspace.CurrentCamera
			local mid = host.AbsolutePosition.X + host.AbsoluteSize.X / 2
			if not cam or mid < 0 or mid > cam.ViewportSize.X then
				return
			end
			if held then
				return
			end
			stood += dt
			if stood >= Slides.EVERY then
				go(at % n + 1, false)
			end
		end)
	end
	return {
		next = function()
			if n > 1 then
				go(at % n + 1, false)
			end
		end,
		at = function()
			return at
		end,
		hold = function(on: boolean)
			held = on
			stood = 0
		end,
	}
end

-- The marks: the slide up long and gold, the others short and dim. `h` their
-- thickness; the frame is as wide as they are. Returns it and its painter.
function Slides.marks(parent: Instance, n: number, h: number): (Frame, (i: number) -> ())
	local long, short, gap = h * 6, h * 2.5, h * 1.5
	local row = Make.frame(parent, "Marks")
	row.Size = UDim2.fromOffset(long + (n - 1) * (short + gap), h)
	row.Visible = n > 1
	local marks: { Frame } = {}
	for i = 1, n do
		local m = Make.frame(row, `Mark{i}`, Theme.color.text, 0.45)
		Make.corner(m, Theme.radius.pill)
		marks[i] = m
	end
	return row, function(at: number)
		local x = 0
		for i, m in marks do
			local on = i == at
			local w = if on then long else short
			m.BackgroundColor3 = if on then Theme.color.gold else Theme.color.text
			m.BackgroundTransparency = if on then 0 else 0.45
			m.Position = UDim2.fromOffset(x, 0)
			m.Size = UDim2.fromOffset(w, h)
			x += w + gap
		end
	end
end

return Slides
