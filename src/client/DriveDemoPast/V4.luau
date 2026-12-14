--!strict
-- KEPT TO COMPARE (2026-12-15): client DriveDemo as it was at e6d36ea,
-- the easy drive calmer and the hard one wilder, road studs going by.
-- Its numbers are DriveDemoPast/Demo4. The drive menu's ANIM button steps
-- the versions (DriveChoices.anims).
-- A drive's move, shown: a strip of desert highway seen from above at
-- dusk, a small car driving the move without end, the marks its tyres
-- leave where it slides and the smoke off them. The drive menu's picture
-- of each drive (client DriveMenu; Shared.DriveChoices `demo` has the
-- owner's words and every number), as Settings' tiles picture a time of
-- day.
--
-- The view follows the car: it keeps its place on the picture and the
-- road runs under it, so a move has no start and no end to cut to. A move
-- is where the car is at a time, in the road's own space: `U` along it
-- (growing for ever), `v` across it (0 its middle), `yaw` the car's nose
-- from the road's direction, turning toward +v. `up` stands the road on
-- its end, the car driving up the screen as it does in the game.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local Make = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("Make"))

local DriveDemo = {}

local M = require(script.Parent:WaitForChild("Demo4"))
local TAU = 2 * math.pi

export type Props = {
	-- The road runs up the screen (the car drives up it), not across.
	up: boolean?,
	-- The move plays; otherwise it stands drawn, the car mid-move.
	play: boolean?,
	radius: number?,
}

type Puff = { disc: Frame, born: number }

local function ease(x: number): number
	return x * x * (3 - 2 * x)
end

-- How far through its turn a spinning car is at `tau`: 0 before, 1 after.
local function turning(tau: number): number
	local S = M.spin
	local a = (tau / S.period) % 1
	return math.clamp((a - S.from) / (S.to - S.from), 0, 1)
end

-- Where the car's middle is at `tau` seconds, and where the view is along
-- the road: (U, v, view). `B` is the road picture's breadth and `V` the
-- speed it is driven at, both in the picture's pixels.
local function where(move: string, tau: number, B: number, V: number): (number, number, number)
	if move == "spin" then
		-- It comes down its lane, goes once round a ring and carries on;
		-- the road all but stops under it while it is going round.
		local S = M.spin
		local n = math.floor(tau / S.period)
		local a = tau / S.period - n
		local w = S.to - S.from
		local x = turning(tau)
		local lap = V * S.period * (1 - S.slow * w / 2)
		local view = n * lap + V * S.period * (a - S.slow * w * (x / 2 - math.sin(TAU * x) / (2 * TAU)))
		local turn = TAU * ease(x)
		local r = S.radius * B
		return view + r * math.sin(turn), -r * math.cos(turn), view
	elseif move == "slide" then
		return V * tau, M.slide.swing * B * math.sin(TAU * tau / M.slide.period), V * tau
	end
	return V * tau, M.weave.swing * B * math.sin(TAU * tau / M.weave.period), V * tau
end

-- The way it is travelling at `tau`: an angle from the road's direction.
local function travel(move: string, tau: number, B: number, V: number): number
	local u0, v0 = where(move, tau - 1 / 240, B, V)
	local u1, v1 = where(move, tau + 1 / 240, B, V)
	return math.atan2(v1 - v0, u1 - u0)
end

-- How far its nose is turned past the way it travels at `tau`: the slide.
local function slip(move: string, tau: number, B: number, V: number): number
	if move == "spin" then
		return math.rad(M.spin.nose) * math.sin(math.pi * turning(tau)) ^ M.spin.sharp
	elseif move == "slide" then
		-- Its nose is thrown across the road and held there, then thrown
		-- the other way: it points back at the middle from each side.
		local S = M.slide
		local swing = math.sin(TAU * tau / S.period + S.phase)
		local yaw = -math.rad(S.nose) * math.tanh(S.hold * swing) / math.tanh(S.hold)
		return yaw - travel(move, tau, B, V)
	end
	local W = M.weave
	return W.nose * travel(move, tau + W.lead * W.period, B, V) - travel(move, tau, B, V)
end

function DriveDemo.new(parent: Instance, name: string, size: Vector2, move: string, props: Props?): CanvasGroup
	local up = props ~= nil and props.up == true
	local length = if up then size.Y else size.X
	local breadth = if up then size.X else size.Y
	local k = math.clamp(breadth / M.car.per, M.car.least, M.car.most)
	local V = M.speed * k
	local anchor = (if up then M.anchor.up else M.anchor.across) * length

	-- A canvas group: it cuts what it holds to its rounded corners, turned
	-- things too (a plain frame's ClipsDescendants lets them through).
	local canvas = Instance.new("CanvasGroup")
	canvas.Name = name
	canvas.BorderSizePixel = 0
	canvas.BackgroundTransparency = 1
	canvas.Size = UDim2.fromOffset(size.X, size.Y)
	canvas.Parent = parent
	Make.corner(canvas, if props and props.radius then props.radius else 0)

	-- A place or a size in the picture's pixels, as a share of it: a
	-- moving thing set in whole pixels steps, and is seen to.
	local function px(x: number, y: number): UDim2
		return UDim2.fromScale(x / size.X, y / size.Y)
	end
	-- The road's space to the screen's: `u` is from the picture's start.
	local function at(u: number, v: number): (number, number)
		if up then
			return size.X / 2 + v, size.Y - u
		end
		return u, size.Y / 2 + v
	end
	-- A thing that goes with the road: laid in the road's space, moved as
	-- the view moves.
	local function carried(holder: Instance, layerName: string, z: number): Frame
		local f = Make.frame(holder, layerName)
		f.Size = UDim2.fromScale(1, 1)
		f.ZIndex = z
		return f
	end
	local function carry(f: Frame, by: number)
		f.Position = if up then px(0, by) else px(-by, 0)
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

	-- The ground: sand at both sides (lit on the sun's), the asphalt
	-- between, darker where wheels have worn it, its edge lines (the left
	-- one yellow, as the highway's is) and the dashes down its middle.
	local R = M.road
	local sand = band(0, breadth, Color3.new(1, 1, 1), 0)
	across(sand).Color = ColorSequence.new(R.sand, R.sandFar)
	local tar = band(0, 2 * R.tar * breadth, Color3.new(1, 1, 1), 0)
	across(tar).Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, R.tarEdge),
		ColorSequenceKeypoint.new(0.1, R.tarMid),
		ColorSequenceKeypoint.new(0.9, R.tarMid),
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
	local every = (R.dash + R.gap) * k
	local dashes = carried(canvas, "Dashes", 1)
	for i = -1, math.ceil(length / every) + 1 do
		local dash = Make.frame(dashes, "Dash", R.paint, R.dashAlpha)
		dash.AnchorPoint = Vector2.new(0.5, 0.5)
		local x, y = at(i * every, 0)
		dash.Position = px(x, y)
		dash.Size = if up then UDim2.fromOffset(paint, R.dash * k) else UDim2.fromOffset(R.dash * k, paint)
		Make.corner(dash, 1)
		for _, side in { -1, 1 } do
			local stud = Make.frame(dashes, "Stud", if side < 0 then R.yellow else R.paint, R.studAlpha)
			stud.AnchorPoint = Vector2.new(0.5, 0.5)
			local sx, sy = at((i + 0.5) * every, side * R.edge * breadth)
			stud.Position = px(sx, sy)
			stud.Size = UDim2.fromOffset(R.stud * k, R.stud * k)
			Make.corner(stud, 1)
		end
	end
	-- The low sun, from the screen's left as it is in the game.
	local sun = Make.frame(canvas, "Sun", R.sun, 0)
	sun.Size = UDim2.fromScale(1, 1)
	local glow = Instance.new("UIGradient")
	glow.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, R.sunAlpha), NumberSequenceKeypoint.new(R.sunReach, 1), NumberSequenceKeypoint.new(1, 1) })
	glow.Parent = sun

	-- The marks: each tyre's, as short strokes end to end, as heavy as the
	-- car is sliding there and none where it is not. (A group of their
	-- own, solid strokes seen through as one: laid see-through one over
	-- another they beaded where they lapped.) So many strokes are made
	-- once and used again and again, the oldest (long off the picture)
	-- taken for the newest.
	local C = M.car
	local K = M.mark
	local long, wide = C.long * k, C.wide * k
	local marks = Instance.new("CanvasGroup")
	marks.Name = "Marks"
	marks.BackgroundTransparency = 1
	marks.BorderSizePixel = 0
	marks.GroupTransparency = K.alpha
	marks.Size = UDim2.fromScale(1, 1)
	marks.ZIndex = 2
	marks.Parent = canvas
	local laid = carried(marks, "Laid", 1)
	-- Each tyre: which axle, which side, how heavy its mark.
	local wheels: { { number } } = { { -1, -1, 1 }, { -1, 1, 1 } }
	if M.fronts[move] then
		table.insert(wheels, { 1, -1, K.front })
		table.insert(wheels, { 1, 1, K.front })
	end
	local stride = K.step * k
	local strokes: { Frame } = {}
	for i = 1, #wheels * math.ceil(K.keep * length / stride) do
		local mark = Make.frame(laid, "Mark", K.color, 0)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Visible = false
		strokes[i] = mark
	end
	local nextStroke = 1
	local function stroke(a: Vector2, b: Vector2, heavy: number)
		local mark = strokes[nextStroke]
		nextStroke = nextStroke % #strokes + 1
		local ax, ay = at(a.X, a.Y)
		local bx, by = at(b.X, b.Y)
		local dx, dy = bx - ax, by - ay
		mark.Position = px((ax + bx) / 2, (ay + by) / 2)
		mark.Size = px(math.sqrt(dx * dx + dy * dy) + heavy * K.lap, heavy)
		mark.Rotation = math.deg(math.atan2(dy, dx))
		mark.Visible = true
	end

	-- The smoke off the back tyres: soft discs left on the road, that
	-- swell and clear.
	local F = M.smoke
	local drift = carried(canvas, "Smoke", 3)
	local puffs: { Puff } = {}
	for i = 1, F.count do
		local disc = Make.frame(drift, "Puff", F.color, 1)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		Make.corner(disc, 999)
		puffs[i] = { disc = disc, born = -math.huge }
	end
	local nextPuff, lastPuff = 1, -math.huge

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

	-- One moment of the move: the marks and smoke it leaves, and (when
	-- `seen`) the picture as it stands then.
	local last: { Vector2? } = {}
	local function moment(tau: number, seen: boolean)
		local U, v, view = where(move, tau, breadth, V)
		local s = slip(move, tau, breadth, V)
		local a = travel(move, tau, breadth, V) + s
		local sliding = math.abs(s)
		local cos, sin = math.cos(a), math.sin(a)
		for i, wheel in wheels do
			local now = Vector2.new(
				U + wheel[1] * C.axle * long * cos - wheel[2] * C.track * wide * sin,
				v + wheel[1] * C.axle * long * sin + wheel[2] * C.track * wide * cos
			)
			local from = last[i]
			if not from then
				last[i] = now
			else
				local gone = (now - from).Magnitude
				if gone >= stride then
					-- (Further than a few strides is a jump, a frame
					-- that took long: nothing is drawn across it.)
					if sliding >= K.from and gone < K.jump * stride then
						stroke(from, now, K.wide * k * wheel[3] * math.clamp(sliding / K.full, K.least, 1))
					end
					last[i] = now
				end
			end
		end
		if sliding >= F.from and tau - lastPuff >= F.every then
			lastPuff = tau
			local p = puffs[nextPuff]
			nextPuff = nextPuff % F.count + 1
			p.born = tau
			-- Off one back tyre, then the other.
			local side = if nextPuff % 2 == 0 then 1 else -1
			local x, y = at(U - C.axle * long * cos - side * C.track * wide * sin, v - C.axle * long * sin + side * C.track * wide * cos)
			p.disc.Position = px(x, y)
		end
		if not seen then
			return
		end
		local by = view - anchor
		carry(laid, by)
		carry(drift, by)
		carry(dashes, view % every)
		local x, y = at(anchor + U - view, v)
		car.Position = px(x, y)
		car.Rotation = math.deg(a) - (if up then 90 else 0)
		shadow.Position = px(x + C.drop * k, y + C.drop * k)
		shadow.Rotation = car.Rotation
		-- The front tyres point the way the car is going, not the way it
		-- faces: the opposite lock a slide is held on.
		local lock = math.clamp(-math.deg(s), -C.lock, C.lock)
		for _, tyre in steered do
			tyre.Rotation = lock
		end
		for _, p in puffs do
			local f = (tau - p.born) / F.life
			if f >= 1 then
				p.disc.BackgroundTransparency = 1
			else
				local d = (F.small + (F.large - F.small) * f ^ F.swell) * k
				p.disc.Size = px(d, d)
				p.disc.BackgroundTransparency = F.alpha + (1 - F.alpha) * f
			end
		end
	end

	-- It is met mid-move, the road behind it already marked.
	local period = if move == "spin" then M.spin.period elseif move == "slide" then M.slide.period else M.weave.period
	local rest = if move == "spin" then M.spin.rest elseif move == "slide" then M.slide.rest else M.weave.rest
	local tau = (1 + rest) * period
	for i = math.ceil(M.warm * 60), 1, -1 do
		moment(tau - i / 60, false)
	end
	moment(tau, true)
	if not (props ~= nil and props.play == true) or GuiService.ReducedMotionEnabled then
		return canvas
	end
	local beat: RBXScriptConnection? = nil
	beat = RunService.Heartbeat:Connect(function(dt: number)
		if not canvas:IsDescendantOf(game) then
			if beat then
				beat:Disconnect()
			end
			return
		end
		tau += math.min(dt, M.longest)
		moment(tau, true)
	end)
	return canvas
end

return DriveDemo
