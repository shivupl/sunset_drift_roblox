--!strict
-- KEPT TO COMPARE (2026-12-15): client DriveDemo as it was at e8d21b8,
-- detailed: a desert highway, a real small car, marks only where it slides, smoke.
-- Its numbers are DriveDemoPast/Demo2. The drive menu's ANIM button steps
-- the versions (DriveChoices.anims).
-- A drive's move, shown: a strip of desert highway seen from above at
-- dusk, a small car driving the move, the marks its tyres leave where it
-- slides and the smoke off them. The drive menu's picture of each drive
-- (client DriveMenu; Shared.DriveChoices `demo` has the owner's words and
-- every number), as Settings' tiles picture a time of day. The picked
-- drive's plays over and over; the others stand finished.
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

local M = require(script.Parent:WaitForChild("Demo2"))
local TAU = 2 * math.pi

export type Props = {
	-- The road runs up the screen (the car drives up it), not across.
	up: boolean?,
	-- The move plays; otherwise it stands drawn, the car part way along.
	play: boolean?,
	radius: number?,
}

type Puff = { disc: Frame, born: number, x: number, y: number }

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

-- How far its nose is turned past the way it travels at `t`: the slide.
local function slip(move: string, t: number, length: number, breadth: number): number
	if move == "spin" then
		local S = M.spin
		local a = math.clamp((t - S.from) / (S.to - S.from), 0, 1)
		return math.rad(S.nose) * math.sin(math.pi * a)
	elseif move == "slide" then
		local S = M.slide
		return math.rad(S.nose) * math.sin(TAU * S.turns * t + S.phase)
	end
	local W = M.weave
	return W.nose * travel(move, math.min(t + W.ahead, 1), length, breadth) - travel(move, t, length, breadth)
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
	-- A band along the whole road, `wide` across it, its middle at `v`.
	local function band(v: number, wide: number, color: Color3, alpha: number): Frame
		local f = Make.frame(canvas, "Band", color, alpha)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		local x, y = at(length / 2, v)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = if up then UDim2.fromOffset(wide, length) else UDim2.fromOffset(length, wide)
		return f
	end
	-- A gradient across the road (0 its -v side, 1 its +v side).
	local function across(f: Frame): UIGradient
		local g = Instance.new("UIGradient")
		g.Rotation = if up then 0 else 90
		g.Parent = f
		return g
	end

	-- The ground: sand at both sides, the asphalt between, darker where
	-- wheels have worn it, its edge lines (the left one yellow, as the
	-- highway's is) and the dashes down its middle.
	local R = M.road
	local sand = band(0, breadth, Color3.new(1, 1, 1), 0)
	across(sand).Color = ColorSequence.new(R.sand, R.sandFar)
	local tar = band(0, 2 * R.tar * breadth, Color3.new(1, 1, 1), 0)
	across(tar).Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, R.tarEdge),
		ColorSequenceKeypoint.new(0.12, R.tarMid),
		ColorSequenceKeypoint.new(0.88, R.tarMid),
		ColorSequenceKeypoint.new(1, R.tarEdge),
	})
	for _, lane in { -1, 1 } do
		for _, rut in { -1, 1 } do
			band(lane * R.lane * breadth + rut * R.rut * breadth, R.rutWide * breadth, R.worn, R.wornAlpha)
		end
	end
	local paint = math.max(1, R.line * k)
	band(-R.edge * breadth, paint, R.yellow, R.edgeAlpha)
	band(R.edge * breadth, paint, R.paint, R.edgeAlpha)
	local step = (R.dash + R.gap) * k
	for i = 0, math.ceil(length / step) do
		local dash = Make.frame(canvas, "Dash", R.paint, R.dashAlpha)
		dash.AnchorPoint = Vector2.new(0.5, 0.5)
		local x, y = at(i * step + R.dash * k / 2, 0)
		dash.Position = UDim2.fromOffset(x, y)
		dash.Size = if up then UDim2.fromOffset(paint, R.dash * k) else UDim2.fromOffset(R.dash * k, paint)
		Make.corner(dash, 1)
	end
	-- The low sun, from the screen's left as it is in the game.
	local sun = Make.frame(canvas, "Sun", R.sun, 0)
	sun.Size = UDim2.fromScale(1, 1)
	local glow = Instance.new("UIGradient")
	glow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, R.sunAlpha), NumberSequenceKeypoint.new(0.7, 1), NumberSequenceKeypoint.new(1, 1) })
	glow.Parent = sun

	-- The marks: each tyre's, as short strokes end to end, as heavy as the
	-- car is sliding there and none where it is not. (A group of their
	-- own, solid strokes seen through as one: laid see-through one over
	-- another they beaded where they lapped.)
	local C = M.car
	local long, wide = C.long * k, C.wide * k
	local marks = Instance.new("CanvasGroup")
	marks.Name = "Marks"
	marks.BackgroundTransparency = 1
	marks.BorderSizePixel = 0
	marks.GroupTransparency = M.mark.alpha
	marks.Size = UDim2.fromScale(1, 1)
	marks.ZIndex = 2
	marks.Parent = canvas
	local axles: { number } = { -1 }
	if M.fronts[move] then
		table.insert(axles, 1)
	end
	local function pose(t: number): (number, number, number, number)
		local u, v = along(move, t, length, breadth)
		local s = slip(move, t, length, breadth)
		return u, v, travel(move, t, length, breadth) + s, s
	end
	local function tyres(t: number): { Vector2 }
		local u, v, a = pose(t)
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
	local strokes: { { Frame } } = {}
	local last = tyres(0)
	for i = 1, M.steps do
		local now = tyres(i / M.steps)
		local sliding = math.abs(slip(move, (i - 0.5) / M.steps, length, breadth))
		local row = {}
		if sliding >= M.mark.from then
			local heavy = M.mark.wide * k * math.clamp(sliding / M.mark.full, M.mark.least, 1)
			for s = 1, #now do
				local d = now[s] - last[s]
				local mark = Make.frame(marks, "Mark", M.mark.color, 0)
				mark.AnchorPoint = Vector2.new(0.5, 0.5)
				mark.Position = UDim2.fromOffset((now[s].X + last[s].X) / 2, (now[s].Y + last[s].Y) / 2)
				mark.Size = UDim2.fromOffset(d.Magnitude + heavy, heavy)
				mark.Rotation = math.deg(math.atan2(d.Y, d.X))
				Make.corner(mark, math.ceil(heavy / 2))
				table.insert(row, mark)
			end
		end
		table.insert(strokes, row)
		last = now
	end

	-- The smoke off the back tyres: soft discs that swell and clear.
	local K = M.smoke
	local puffs: { Puff } = {}
	for i = 1, K.count do
		local disc = Make.frame(canvas, "Smoke", K.color, 1)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		disc.ZIndex = 3
		Make.corner(disc, 999)
		puffs[i] = { disc = disc, born = -math.huge, x = 0, y = 0 }
	end
	local function backAxle(t: number): (number, number)
		local u, v, a = pose(t)
		return at(u - C.axle * long * math.cos(a), v - C.axle * long * math.sin(a))
	end
	local function drawPuff(p: Puff, age: number)
		local f = math.clamp(age / K.life, 0, 1)
		local d = (K.small + (K.large - K.small) * f) * k
		p.disc.Position = UDim2.fromOffset(p.x, p.y)
		p.disc.Size = UDim2.fromOffset(d, d)
		p.disc.BackgroundTransparency = if age < 0 or f >= 1 then 1 else K.alpha + (1 - K.alpha) * f
	end

	-- The car, drawn nose to the right and turned as one piece: its
	-- shadow thrown away from the sun, its lamps' light ahead of it, four
	-- tyres (the front pair steered into the slide), the body, the glass
	-- with the roof over it, lamps and mirrors.
	local shadow = Make.frame(canvas, "Shadow", C.shadow, C.shadowAlpha)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Size = UDim2.fromOffset(long, wide)
	shadow.ZIndex = 3
	Make.corner(shadow, math.floor(C.round * k + 0.5))
	local car = Make.frame(canvas, "Car")
	car.AnchorPoint = Vector2.new(0.5, 0.5)
	car.Size = UDim2.fromOffset(long, wide)
	car.ZIndex = 4
	local function part(partName: string, x0: number, x1: number, y0: number, y1: number, color: Color3, z: number, round: number): Frame
		local f = Make.frame(car, partName, color, 0)
		f.Position = UDim2.fromScale(x0, y0)
		f.Size = UDim2.fromScale(x1 - x0, y1 - y0)
		f.ZIndex = z
		if round > 0 then
			Make.corner(f, math.max(1, math.floor(round * k + 0.5)))
		end
		return f
	end
	local beam = part("Beam", 0.96, 0.96 + C.beam, 0.02, 0.98, C.head, 1, 0)
	local fall = Instance.new("UIGradient")
	fall.Transparency = NumberSequence.new(C.beamAlpha, 1)
	fall.Parent = beam
	local steered: { Frame } = {}
	for _, x in { 0.5 - C.axle, 0.5 + C.axle } do
		for _, y in { C.tyreOut, 1 - C.tyreOut } do
			local tyre = part("Tyre", x - C.tyre[1] / 2, x + C.tyre[1] / 2, y - C.tyre[2] / 2, y + C.tyre[2] / 2, C.rubber, 2, 0.8)
			if x > 0.5 then
				table.insert(steered, tyre)
			end
		end
	end
	local body = part("Body", 0, 1, 0, 1, Color3.new(1, 1, 1), 3, C.round)
	local sides = Instance.new("UIGradient")
	sides.Rotation = 90
	sides.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.bodyEdge),
		ColorSequenceKeypoint.new(0.22, C.body),
		ColorSequenceKeypoint.new(0.78, C.body),
		ColorSequenceKeypoint.new(1, C.bodyEdge),
	})
	sides.Parent = body
	part("Glass", C.cabin[1], C.cabin[2], C.inset, 1 - C.inset, C.glass, 4, 2)
	part("Roof", C.roof[1], C.roof[2], C.roofIn, 1 - C.roofIn, C.roofColor, 5, 1.4)
	for _, y in { 0, 1 } do
		local y0 = if y == 0 then C.lampIn else 1 - C.lampIn - C.lamp[2]
		part("Head", 1 - C.lamp[1], 1, y0, y0 + C.lamp[2], C.head, 4, 0.6)
		part("Tail", 0, C.lamp[1], y0, y0 + C.lamp[2], C.tail, 4, 0.6)
		local my = if y == 0 then -C.mirror[2] else 1
		part("Mirror", C.mirrorAt, C.mirrorAt + C.mirror[1], my, my + C.mirror[2], C.bodyEdge, 2, 0.5)
	end

	local function place(t: number)
		local u, v, a, s = pose(t)
		local x, y = at(u, v)
		car.Position = UDim2.fromOffset(x, y)
		car.Rotation = turned(a)
		shadow.Position = UDim2.fromOffset(x + C.drop * k, y + C.drop * k)
		shadow.Rotation = car.Rotation
		-- The front tyres point the way the car is going, not the way it
		-- faces: the opposite lock a slide is held on.
		local lock = math.clamp(-math.deg(s), -C.lock, C.lock)
		for _, tyre in steered do
			tyre.Rotation = lock
		end
	end
	local function shown(t: number, alpha: number)
		local upTo = math.floor(t * M.steps)
		marks.GroupTransparency = alpha
		for i, row in strokes do
			for _, mark in row do
				mark.Visible = i <= upTo
			end
		end
	end

	local playing = props ~= nil and props.play == true and not GuiService.ReducedMotionEnabled
	if not playing then
		local rest = M.rest[move] or 0.6
		place(rest)
		shown(1, M.mark.alpha)
		-- The smoke it has just left behind it.
		for i = 1, math.min(K.still, K.count) do
			local t = rest - i * K.stillGap
			if math.abs(slip(move, t, length, breadth)) >= K.from then
				local p = puffs[i]
				p.x, p.y = backAxle(t)
				drawPuff(p, K.life * i / (K.still + 1))
			end
		end
		return canvas
	end
	-- Over and over: the drive, a moment with its marks, the marks going.
	local T = M.time
	local began = os.clock()
	local nextPuff, lastPuff = 1, -math.huge
	local beat: RBXScriptConnection? = nil
	beat = RunService.Heartbeat:Connect(function()
		if not canvas:IsDescendantOf(game) then
			if beat then
				beat:Disconnect()
			end
			return
		end
		local now = os.clock()
		local e = (now - began) % (T.drive + T.hold + T.fade)
		if e < T.drive then
			local t = e / T.drive
			place(t)
			shown(t, M.mark.alpha)
			if now - lastPuff >= K.every and math.abs(slip(move, t, length, breadth)) >= K.from then
				lastPuff = now
				local p = puffs[nextPuff]
				nextPuff = nextPuff % K.count + 1
				p.born = now
				p.x, p.y = backAxle(t)
			end
		elseif e < T.drive + T.hold then
			place(1)
			shown(1, M.mark.alpha)
		else
			place(1)
			local f = (e - T.drive - T.hold) / T.fade
			shown(1, M.mark.alpha + (1 - M.mark.alpha) * f)
		end
		for _, p in puffs do
			drawPuff(p, now - p.born)
		end
	end)
	place(0)
	shown(0, M.mark.alpha)
	return canvas
end

return DriveDemo
