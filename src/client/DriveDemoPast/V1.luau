--!strict
-- KEPT TO COMPARE (2026-12-15): client DriveDemo as it was at 8501f39,
-- the first: the car drives up the strip once, stands, its marks fade, and it begins again.
-- Its numbers are DriveDemoPast/Demo1. The drive menu's ANIM button steps
-- the versions (DriveChoices.anims).
-- A drive's move, shown: a strip of road seen from above, a small car
-- driving it and the marks its back tyres leave. The drive menu's picture
-- of each drive (client DriveMenu; Shared.DriveChoices `demo` has the
-- owner's words and every number), as Settings' tiles picture a time of
-- day. The picked drive's plays over and over; the others stand finished.
--
-- A move is a path in the road's own space: `u` along it (0 to the
-- strip's length), `v` across it (0 its middle), `yaw` the car's nose
-- from the road's direction, turning toward +v. `up` stands the road on
-- its end, the car driving up the screen as it does in the game.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local Make = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Make"))

local DriveDemo = {}

local M = require(script.Parent:WaitForChild("Demo1"))
local TAU = 2 * math.pi

export type Props = {
	-- The road runs up the screen (the car drives up it), not across.
	up: boolean?,
	-- The move plays; otherwise it stands drawn, the car part way along.
	play: boolean?,
	radius: number?,
}

-- Where the car's middle is at `t` (0 to 1) of a move, in the road's space.
local function along(move: string, t: number, length: number, breadth: number): (number, number)
	local lead = M.lead * length
	local u = -lead + (length + 2 * lead) * t
	if move == "spin" then
		local S = M.spin
		local a = math.clamp((t - S.from) / (S.to - S.from), 0, 1)
		local turn = TAU * a * a * (3 - 2 * a)
		local r = S.radius * math.min(length, breadth)
		return u + r * math.sin(turn), -r * math.cos(turn)
	elseif move == "slide" then
		return u, M.slide.drift * breadth * math.sin(TAU * M.slide.turns * t)
	end
	return u, M.weave.swing * breadth * math.sin(TAU * M.weave.turns * t)
end

-- The way it is travelling at `t`: an angle from the road's direction.
local function travel(move: string, t: number, length: number, breadth: number): number
	local u0, v0 = along(move, t - 0.004, length, breadth)
	local u1, v1 = along(move, t + 0.004, length, breadth)
	return math.atan2(v1 - v0, u1 - u0)
end

-- Where its nose points at `t`: past the way it travels, as a sliding
-- car's does.
local function yaw(move: string, t: number, length: number, breadth: number): number
	if move == "spin" then
		local S = M.spin
		local a = math.clamp((t - S.from) / (S.to - S.from), 0, 1)
		return travel(move, t, length, breadth) + math.rad(S.nose) * math.sin(math.pi * a)
	elseif move == "slide" then
		local S = M.slide
		return travel(move, t, length, breadth) + math.rad(S.nose) * math.sin(TAU * S.turns * t + S.phase)
	end
	local W = M.weave
	return W.nose * travel(move, math.min(t + W.ahead, 1), length, breadth)
end

function DriveDemo.new(parent: Instance, name: string, size: Vector2, move: string, props: Props?): CanvasGroup
	local up = props ~= nil and props.up == true
	local length = if up then size.Y else size.X
	local breadth = if up then size.X else size.Y
	local k = math.clamp(breadth / M.car.per, M.car.least, M.car.most)

	-- A canvas group: it cuts what it holds to its rounded corners, turned
	-- things too (a plain frame's ClipsDescendants lets them through).
	local canvas = Instance.new("CanvasGroup")
	canvas.Name = name
	canvas.BorderSizePixel = 0
	canvas.BackgroundTransparency = 1
	canvas.Size = UDim2.fromOffset(size.X, size.Y)
	canvas.Parent = parent
	Make.corner(canvas, if props and props.radius then props.radius else 0)
	-- The asphalt, on a frame of its own: a gradient on the group itself
	-- tints everything in it (the light car came out road-coloured).
	local asphalt = Make.frame(canvas, "Asphalt", Color3.new(1, 1, 1), 0)
	asphalt.Size = UDim2.fromScale(1, 1)
	local ground = Instance.new("UIGradient")
	ground.Rotation = 90
	ground.Color = ColorSequence.new(M.road.top, M.road.foot)
	ground.Parent = asphalt

	-- The road's space to the screen's.
	local function at(u: number, v: number): (number, number)
		if up then
			return size.X / 2 + v, size.Y - u
		end
		return u, size.Y / 2 + v
	end
	local function turned(angle: number): number
		return math.deg(angle) - (if up then 90 else 0)
	end
	local function bar(holder: Instance, u: number, v: number, long: number, wide: number, color: Color3, alpha: number): Frame
		local f = Make.frame(holder, "Bar", color, alpha)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		local x, y = at(u, v)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = if up then UDim2.fromOffset(wide, long) else UDim2.fromOffset(long, wide)
		return f
	end

	-- The road's paint: its two edges, and the dashes down its middle.
	local R = M.road
	for _, side in { -1, 1 } do
		bar(canvas, length / 2, side * R.edge * breadth, length, math.max(1, R.line * k), R.paint, R.edgeAlpha)
	end
	local step = R.dash * k + R.gap * k
	for i = 0, math.ceil(length / step) do
		bar(canvas, i * step + R.dash * k / 2, 0, R.dash * k, math.max(1, R.line * k), R.paint, R.dashAlpha)
	end

	-- The marks: both back tyres, as short strokes end to end; the front
	-- tyres' too on a move that slides on all four (`fronts`).
	local axles: { number } = { -1 }
	if M.fronts[move] then
		table.insert(axles, 1)
	end
	local C = M.car
	local long, wide = C.long * k, C.wide * k
	-- (A group of their own, solid strokes seen through as one: laid see
	-- -through one over another they beaded where they lapped.)
	local marks = Instance.new("CanvasGroup")
	marks.Name = "Marks"
	marks.BackgroundTransparency = 1
	marks.BorderSizePixel = 0
	marks.GroupTransparency = M.mark.alpha
	marks.Size = UDim2.fromScale(1, 1)
	marks.Parent = canvas
	local strokes: { { Frame } } = {}
	local last: { Vector2 } = {}
	local function tyres(t: number): { Vector2 }
		local u, v = along(move, t, length, breadth)
		local a = yaw(move, t, length, breadth)
		local out = {}
		for _, axle in axles do
			for _, side in { -1, 1 } do
				local tu = u + axle * C.axle * long * math.cos(a) - side * C.track * wide * math.sin(a)
				local tv = v + axle * C.axle * long * math.sin(a) + side * C.track * wide * math.cos(a)
				local x, y = at(tu, tv)
				table.insert(out, Vector2.new(x, y))
			end
		end
		return out
	end
	last = tyres(0)
	for i = 1, M.steps do
		local now = tyres(i / M.steps)
		local pair = {}
		for s = 1, #now do
			local d = now[s] - last[s]
			local mark = Make.frame(marks, "Mark", M.mark.color, 0)
			mark.AnchorPoint = Vector2.new(0.5, 0.5)
			mark.Position = UDim2.fromOffset((now[s].X + last[s].X) / 2, (now[s].Y + last[s].Y) / 2)
			mark.Size = UDim2.fromOffset(d.Magnitude + M.mark.lap * k, M.mark.wide * k)
			mark.Rotation = math.deg(math.atan2(d.Y, d.X))
			Make.corner(mark, math.ceil(M.mark.wide * k / 2))
			table.insert(pair, mark)
		end
		table.insert(strokes, pair)
		last = now
	end

	-- The car: a light body, its glass, its lamps. Drawn nose to the right
	-- and turned as one piece.
	local car = Make.frame(canvas, "Car")
	car.AnchorPoint = Vector2.new(0.5, 0.5)
	car.Size = UDim2.fromOffset(long, wide)
	car.ZIndex = 3
	local shadow = Make.frame(car, "Shadow", C.shadow, C.shadowAlpha)
	shadow.Position = UDim2.fromOffset(C.drop * k, C.drop * k)
	shadow.Size = UDim2.fromScale(1, 1)
	Make.corner(shadow, math.floor(C.round * k + 0.5))
	local body = Make.frame(car, "Body", C.body, 0)
	body.Size = UDim2.fromScale(1, 1)
	body.ZIndex = 2
	Make.corner(body, math.floor(C.round * k + 0.5))
	for i, band in { C.rear, C.screen } do
		local glass = Make.frame(body, if i == 1 then "Rear" else "Screen", C.glass, 0)
		glass.Position = UDim2.fromScale(band[1], C.inset)
		glass.Size = UDim2.fromScale(band[2] - band[1], 1 - 2 * C.inset)
		glass.ZIndex = 3
		Make.corner(glass, math.max(1, math.floor(k + 0.5)))
	end
	for _, side in { 0, 1 } do
		local tail = Make.frame(body, "Tail", C.tail, 0)
		tail.AnchorPoint = Vector2.new(0, side)
		tail.Position = UDim2.new(0, 0, side, if side == 0 then k else -k)
		tail.Size = UDim2.fromOffset(math.max(1.5, C.lamp * k), math.max(2, C.lampWide * k))
		tail.ZIndex = 3
		local head = Make.frame(body, "Head", C.head, 0)
		head.AnchorPoint = Vector2.new(1, side)
		head.Position = UDim2.new(1, 0, side, if side == 0 then k else -k)
		head.Size = UDim2.fromOffset(math.max(1.5, C.lamp * k), math.max(2, C.lampWide * k))
		head.ZIndex = 3
	end

	local function place(t: number)
		local u, v = along(move, t, length, breadth)
		local x, y = at(u, v)
		car.Position = UDim2.fromOffset(x, y)
		car.Rotation = turned(yaw(move, t, length, breadth))
	end
	local function shown(t: number, alpha: number)
		local upTo = math.floor(t * M.steps)
		marks.GroupTransparency = alpha
		for i, pair in strokes do
			for _, mark in pair do
				mark.Visible = i <= upTo
			end
		end
	end

	local playing = props ~= nil and props.play == true and not GuiService.ReducedMotionEnabled
	if not playing then
		place(M.rest[move] or 0.6)
		shown(1, M.mark.alpha)
		return canvas
	end
	-- Over and over: the drive, a moment with its marks, the marks going.
	local T = M.time
	local began = os.clock()
	local beat: RBXScriptConnection? = nil
	beat = RunService.Heartbeat:Connect(function()
		if canvas.Parent == nil or not canvas:IsDescendantOf(game) then
			if beat then
				beat:Disconnect()
			end
			return
		end
		local e = (os.clock() - began) % (T.drive + T.hold + T.fade)
		if e < T.drive then
			local t = e / T.drive
			place(t)
			shown(t, M.mark.alpha)
		elseif e < T.drive + T.hold then
			place(1)
			shown(1, M.mark.alpha)
		else
			place(1)
			local f = (e - T.drive - T.hold) / T.fade
			shown(1, M.mark.alpha + (1 - M.mark.alpha) * f)
		end
	end)
	place(0)
	shown(0, M.mark.alpha)
	return canvas
end

return DriveDemo
