--!strict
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
--
-- The view is a camera's, not a clamp: it goes across the road after the
-- car a little late and only part of the way, and the car runs a little
-- ahead of its place while its tyres hold and falls back to it in a slide
-- (`demo.cam`). The car's cabin leans the way it is sliding, its smoke is
-- thrown back off the tyres and spreads, and scrub at the road's sides
-- goes by with the road.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))

local DriveDemo = {}

local M = DriveChoices.demo
local TAU = 2 * math.pi

export type Props = {
	-- The road runs up the screen (the car drives up it), not across.
	up: boolean?,
	-- The move plays; otherwise it stands drawn, the car mid-move.
	play: boolean?,
	radius: number?,
	-- The picture leans this many degrees (its sides, as the UI's slanted
	-- blocks lean; its head and foot are for the holder to cut level): the
	-- canvas comes back held by its middle, turned, taller than `size`.
	lean: number?,
	-- The car this many times its usual size for the road (a wide picture
	-- looked at large).
	zoom: number?,
	-- Where across the picture the road's middle lies (0.5 if not given),
	-- and where along it the car keeps (`demo.anchor` if not given).
	mid: number?,
	along: number?,
	-- Its smoke clears as it slows to a stand: what is left is its pace
	-- to this power (not given: the smoke stays as it was).
	clear: number?,
}

-- What a picture's holder may do with it: `scene` is what it is drawn in
-- (the canvas itself, or the upright frame in a leaning one), `setPlay`
-- starts and stops the move.
-- `ease`: it gathers speed or rolls to a stand over `seconds` (0: at once).
export type Handle = { scene: GuiObject, setPlay: (on: boolean) -> (), ease: (on: boolean, seconds: number) -> () }

type Puff = { disc: ImageLabel, born: number, u: number, v: number, du: number, dv: number, grow: number, thin: number }

-- The same "chance" number for the same `i`, 0 to 1: the scrub and the
-- smoke are uneven, and the same every time.
local function chance(i: number): number
	return (math.sin(i * 12.9898) * 43758.5453) % 1
end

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

function DriveDemo.new(parent: Instance, name: string, size: Vector2, move: string, props: Props?): (CanvasGroup, Handle)
	local up = props ~= nil and props.up == true
	local length = if up then size.Y else size.X
	local breadth = if up then size.X else size.Y
	local k = math.clamp(breadth / M.car.per, M.car.least, M.car.most) * (if props and props.zoom then props.zoom else 1)
	local tune = if move == "spin" then M.spin elseif move == "slide" then M.slide else M.weave
	local V = M.speed * k * tune.speed
	local anchor = (if props and props.along then props.along elseif up then M.anchor.up else M.anchor.across) * length
	local middle = (if props and props.mid then props.mid else 0.5) * breadth
	local lean = if props and props.lean then props.lean else 0
	-- How far past the picture's sides and ends the ground is drawn: the
	-- camera goes across the road, and a leaning picture shows a little
	-- past its upright self at each corner.
	local over = (M.cam.follow * 0.3 + (if lean ~= 0 then 0.5 * math.tan(math.rad(math.abs(lean))) * length / breadth else 0)) * breadth + 4
	local past = if lean ~= 0 then 0.5 * math.tan(math.rad(math.abs(lean))) * breadth + 4 else 0

	-- A canvas group: it cuts what it holds to its rounded corners, turned
	-- things too (a plain frame's ClipsDescendants lets them through).
	local canvas = Instance.new("CanvasGroup")
	canvas.Name = name
	canvas.BorderSizePixel = 0
	canvas.BackgroundTransparency = 1
	canvas.Size = UDim2.fromOffset(size.X, size.Y)
	canvas.Parent = parent
	Make.corner(canvas, if props and props.radius then props.radius else 0)
	-- What it is all drawn in. A leaning picture: the canvas is turned
	-- (its sides lean, it cuts along them) and the scene in it turned
	-- back, so the road stands upright between leaning sides.
	local scene: GuiObject = canvas
	if lean ~= 0 then
		local r = math.rad(math.abs(lean))
		canvas.AnchorPoint = Vector2.new(0.5, 0.5)
		canvas.Size = UDim2.fromOffset(size.X * math.cos(r), size.Y / math.cos(r) + size.X * math.sin(r) + 4)
		canvas.Rotation = lean
		local upright = Make.frame(canvas, "Scene")
		upright.AnchorPoint = Vector2.new(0.5, 0.5)
		upright.Position = UDim2.fromScale(0.5, 0.5)
		upright.Size = UDim2.fromOffset(size.X, size.Y)
		upright.Rotation = -lean
		scene = upright
	end

	-- A place or a size in the picture's pixels, as a share of it: a
	-- moving thing set in whole pixels steps, and is seen to.
	local function px(x: number, y: number): UDim2
		return UDim2.fromScale(x / size.X, y / size.Y)
	end
	-- The road's space to the screen's: `u` is from the picture's start.
	local function at(u: number, v: number): (number, number)
		if up then
			return middle + v, size.Y - u
		end
		return u, middle + v
	end
	-- A thing that goes with the road: laid in the road's space, moved as
	-- the view moves.
	local function carried(holder: Instance, layerName: string, z: number): Frame
		local f = Make.frame(holder, layerName)
		f.Size = UDim2.fromScale(1, 1)
		f.ZIndex = z
		return f
	end
	-- (`side`: across the road, as the camera goes after the car.)
	local function carry(f: Frame, by: number, side: number)
		f.Position = if up then px(side, by) else px(-by, side)
	end
	-- The ground that only goes across with the camera.
	local ground = carried(scene, "Ground", 1)
	-- A band along the whole road, `wide` across it, its middle at `v`.
	local function band(v: number, wide: number, color: Color3, alpha: number): Frame
		local f = Make.frame(ground, "Band", color, alpha)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		local x, y = at(length / 2, v)
		f.Position = UDim2.fromOffset(x, y)
		f.Size = if up then UDim2.fromOffset(wide, length + 2 * past) else UDim2.fromOffset(length + 2 * past, wide)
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
	local sand = band(breadth / 2 - middle, breadth + 2 * over, Color3.new(1, 1, 1), 0)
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
	local dashes = carried(scene, "Dashes", 1)
	for i = -1 - math.ceil(past / every), math.ceil((length + past) / every) + 1 do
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
	-- Scrub and stones in the sand, going by with the road: uneven, sparse,
	-- the same every `lap` of road.
	local G = M.scrub
	local lap = G.lap * k
	local scrub = carried(scene, "Scrub", 1)
	local sandFrom = R.tar * breadth + G.clear * k
	for copy = -1 - math.ceil(past / lap), math.ceil((length + past) / lap) do
		for i = 1, G.count do
			for _, side in { -1, 1 } do
				local n = i * 7 + (if side < 0 then 0 else 3)
				local reach = if side < 0 then middle + over - sandFrom else breadth - middle + over - sandFrom
				if reach > 0 then
					local stone = chance(n + 2) < G.stones
					local bit = Make.frame(scrub, "Bit", if stone then G.stone else G.color, G.alpha)
					bit.AnchorPoint = Vector2.new(0.5, 0.5)
					local x, y = at((copy + chance(n)) * lap, side * (sandFrom + chance(n + 1) * reach))
					bit.Position = px(x, y)
					local d = (G.small + (G.large - G.small) * chance(n + 3)) * k
					bit.Size = UDim2.fromOffset(d * (1 + 0.6 * chance(n + 4)), d)
					bit.Rotation = 180 * chance(n + 5)
					Make.corner(bit, 999)
				end
			end
		end
	end
	-- The low sun, from the screen's left as it is in the game.
	local sun = Make.frame(scene, "Sun", R.sun, 0)
	sun.Position = UDim2.fromOffset(-over - past, -over - past)
	sun.Size = UDim2.new(1, 2 * (over + past), 1, 2 * (over + past))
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
	marks.Parent = scene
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

	-- The smoke off the back tyres: soft discs (the UI's own soft spot, so
	-- none has an edge) thrown back off the tyre, slowing, swelling and
	-- clearing; no two the same size.
	local F = M.smoke
	local drift = carried(scene, "Smoke", 3)
	local puffs: { Puff } = {}
	for i = 1, F.count do
		local disc = Make.image(drift, "Puff", Make.art.spot, F.color, 1)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		disc.Visible = false
		puffs[i] = { disc = disc, born = -math.huge, u = 0, v = 0, du = 0, dv = 0, grow = 1, thin = 1 }
	end
	local nextPuff, lastPuff = 1, -math.huge

	-- The car, drawn nose to the right and turned as one piece: its
	-- shadow thrown away from the sun, its lamps' light ahead of it, four
	-- tyres (the front pair steered into the slide), the body, the glass
	-- with the roof over it, lamps and mirrors.
	-- (A soft dark under it first: it sits on the road.)
	local under = Make.image(scene, "Under", Make.art.spot, C.shadow, C.under)
	under.AnchorPoint = Vector2.new(0.5, 0.5)
	under.Size = UDim2.fromOffset(long * C.underGrow[1], wide * C.underGrow[2])
	under.ZIndex = 3
	local shadow = Make.frame(scene, "Shadow", C.shadow, C.shadowAlpha)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Size = UDim2.fromOffset(long, wide)
	shadow.ZIndex = 3
	Make.corner(shadow, math.floor(C.round * k + 0.5))
	local car = Make.frame(scene, "Car")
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
	-- The low sun on its paint: from the screen's left however the car
	-- is turned (the gradient is turned back as the car turns).
	local lit = part("Lit", 0, 1, 0, 1, Color3.new(1, 1, 1), 3, C.round)
	local sunOn = Instance.new("UIGradient")
	sunOn.Color = ColorSequence.new(C.litColor, C.shadeColor)
	sunOn.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, C.lit),
		NumberSequenceKeypoint.new(C.litReach, 1),
		NumberSequenceKeypoint.new(1, C.shade),
	})
	sunOn.Parent = lit
	local glass = part("Glass", C.cabin[1], C.cabin[2], C.inset, 1 - C.inset, C.glass, 4, 2)
	local roof = part("Roof", C.roof[1], C.roof[2], C.roofIn, 1 - C.roofIn, C.roofColor, 5, 1.4)
	for _, y in { 0, 1 } do
		local y0 = if y == 0 then C.lampIn else 1 - C.lampIn - C.lamp[2]
		part("Head", 1 - C.lamp[1], 1, y0, y0 + C.lamp[2], C.head, 4, 0.6)
		part("Tail", 0, C.lamp[1], y0, y0 + C.lamp[2], C.tail, 4, 0.6)
		local my = if y == 0 then -C.mirror[2] else 1
		part("Mirror", C.mirrorAt, C.mirrorAt + C.mirror[1], my, my + C.mirror[2], C.bodyEdge, 2, 0.5)
	end

	-- One moment of the move: the marks and smoke it leaves, and (when
	-- `seen`) the picture as it stands then.
	-- How much of the smoke shows: all of it, less as a picture that
	-- clears its smoke (`props.clear`) slows to a stand.
	local haze = 1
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
			local n = nextPuff
			nextPuff = nextPuff % F.count + 1
			p.born = tau
			-- Off one back tyre, then the other; thrown back along the
			-- car and a little aside, thicker the harder it slides.
			local side = if n % 2 == 0 then 1 else -1
			p.u = U - C.axle * long * cos - side * C.track * wide * sin
			p.v = v - C.axle * long * sin + side * C.track * wide * cos
			local aside = (chance(n) - 0.5) * 2 * F.spread
			p.du = (-cos * F.throw - sin * aside) * k
			p.dv = (-sin * F.throw + cos * aside) * k
			p.grow = F.even + (1 - F.even) * 2 * chance(n + 1)
			p.thin = 1 - (1 - F.alpha) * math.clamp(sliding / F.full, F.least, 1)
		end
		if not seen then
			return
		end
		-- The camera: across the road after the car, late and part of the
		-- way; the car ahead of its place while its tyres hold.
		local _, camV = where(move, tau - M.cam.lag, breadth, V)
		local side = -M.cam.follow * camV
		local ahead = M.cam.ride * long / (1 + (s / M.cam.rideAt) ^ 2)
		local by = view - ahead - anchor
		ground.Position = if up then px(side, 0) else px(0, side)
		carry(laid, by, side)
		carry(drift, by, side)
		carry(dashes, (view - ahead) % every, side)
		carry(scrub, (view - ahead) % lap, side)
		local x, y = at(anchor + U - view + ahead, v + side)
		car.Position = px(x, y)
		car.Rotation = math.deg(a) - (if up then 90 else 0)
		shadow.Position = px(x + C.drop * k, y + C.drop * k)
		shadow.Rotation = car.Rotation
		under.Position = px(x + C.drop * k / 2, y + C.drop * k / 2)
		under.Rotation = car.Rotation
		sunOn.Rotation = -car.Rotation
		-- The front tyres point the way the car is going, not the way it
		-- faces: the opposite lock a slide is held on.
		local lock = math.clamp(-math.deg(s), -C.lock, C.lock)
		for _, tyre in steered do
			tyre.Rotation = lock
		end
		-- Its cabin leans the way it is sliding.
		local roll = -C.roll * math.sin(s)
		glass.Position = UDim2.fromScale(C.cabin[1], C.inset + roll)
		roof.Position = UDim2.fromScale(C.roof[1], C.roofIn + roll)
		for _, p in puffs do
			local f = (tau - p.born) / F.life
			if f >= 1 then
				if p.disc.Visible then
					p.disc.Visible = false
				end
			else
				-- (Thrown fast and slowing: all of its way by the end.)
				local gone = F.life * (1 - (1 - f) ^ 2) / 2
				local px0, py0 = at(p.u + p.du * gone, p.v + p.dv * gone)
				p.disc.Position = px(px0, py0)
				local d = (F.small + (F.large - F.small) * f ^ F.swell) * k * p.grow
				p.disc.Size = px(d, d)
				local thin = p.thin + (1 - p.thin) * f ^ F.fade
				p.disc.ImageTransparency = 1 - (1 - thin) * haze
				p.disc.ImageColor3 = F.warm:Lerp(F.color, math.min(1, 2 * f))
				p.disc.Visible = true
			end
		end
	end

	-- It is met mid-move, the road behind it already marked.
	local tau = (1 + tune.rest) * tune.period
	for i = math.ceil(M.warm * 60), 1, -1 do
		moment(tau - i / 60, false)
	end
	moment(tau, true)
	local beat: RBXScriptConnection? = nil
	-- How fast its time runs (1: as it is driven) and where that is
	-- going, `gather` a second: a picture can roll to a stand and pull
	-- away again. Nothing runs while it stands.
	local pace, paceGoal, gather = 0, 0, math.huge
	local clear = if props then props.clear else nil
	local function stop()
		if beat then
			beat:Disconnect()
			beat = nil
		end
	end
	local function ease(on: boolean, seconds: number)
		if GuiService.ReducedMotionEnabled then
			on = false
		end
		paceGoal = if on then 1 else 0
		gather = if seconds > 0 then 1 / seconds else math.huge
		if gather == math.huge then
			pace = paceGoal
			if clear then
				haze = pace
				moment(tau, true)
			end
		end
		if pace == 0 and paceGoal == 0 then
			stop()
			return
		end
		if beat then
			return
		end
		beat = RunService.Heartbeat:Connect(function(dt: number)
			if not canvas:IsDescendantOf(game) then
				stop()
				return
			end
			local step = math.min(dt, M.longest)
			if pace ~= paceGoal then
				local by = gather * step
				pace = if pace < paceGoal then math.min(paceGoal, pace + by) else math.max(paceGoal, pace - by)
			end
			if clear then
				haze = pace ^ clear
			end
			if pace == 0 then
				moment(tau, true)
				stop()
				return
			end
			-- (Eased: it leaves and comes to its stand gently.)
			tau += step * pace * pace * (3 - 2 * pace)
			moment(tau, true)
		end)
	end
	local function setPlay(on: boolean)
		ease(on, 0)
	end
	setPlay(props ~= nil and props.play == true)
	return canvas, { scene = scene, setPlay = setPlay, ease = ease }
end

return DriveDemo
