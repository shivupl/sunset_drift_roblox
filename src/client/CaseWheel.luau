--!strict
-- The daily case's reel in 3D (Shared.CaseReel, CaseConfig.reel; the owner,
-- 2026-12-25: "have it open and then spin through the options kind of above
-- the case - like a csgo case but in 3d over the case"): real cards, metal
-- with their faces on both sides, on a drum standing over the open box.
--   * They leave the box as a deck and open out into the drum (T.deal).
--   * They run right to left past a gold pointer over and under the front
--     card, which each passing edge knocks (T.spin to T.stop).
--   * The winner's card settles under it, comes forward and turns once
--     (T.win), the rest fold up and go back into the box, and it stays in the
--     air over the box, facing the camera, while the result card comes.
-- Only the cards that show are in the world: a few bodies are handed on from
-- one place on the reel to the next. client/CaseFx steps it off the
-- opening's clock and gives it its sounds and light.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CaseReel = require(Shared:WaitForChild("CaseReel"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Components = script.Parent:WaitForChild("UI"):WaitForChild("Components")
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local CaseFace = require(Components:WaitForChild("CaseFace"))
local TierMark = require(Components:WaitForChild("TierMark"))

local CaseWheel = {}

local R = CaseConfig.reel
-- The camera stands this far round from the box's own front (CaseOpening's
-- prototype turned the box so): the drum faces the camera, not the box.
local TURN = 0.22

export type Wheel = {
	-- One frame, `t` on the opening's clock.
	step: (t: number) -> (),
	-- The pointer's place on the reel at `t` (CaseReel.at).
	place: (t: number) -> number,
	-- Where the winner's card is.
	at: () -> Vector3,
	destroy: () -> (),
}

local function sstep(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function outBack(x: number): number
	local c = 1.1
	return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2
end
local function outExpo(x: number): number
	return if x >= 1 then 1 else 1 - 2 ^ (-9 * x)
end

local function block(name: string, size: Vector3, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.Parent = parent
	return p
end

type Piece = { part: Part, rel: CFrame }
type Body = {
	model: Folder,
	pieces: { Piece },
	metal: { Part },
	front: SurfaceGui,
	back: SurfaceGui,
	-- The place on the reel it carries (0: none).
	index: number,
	shown: boolean,
	-- Its metal, and how far into the dark it is (0..1).
	color: Color3,
	dark: number,
	face: Frame?,
	rear: Frame?,
}

-- `scene`'s box, `reel`: what is on it, `T`: CaseOpening's times.
function CaseWheel.new(folder: Instance, toolbox: Model, reel: CaseReel.Reel, T: { [string]: number }): Wheel
	local root = Instance.new("Folder")
	root.Name = "CaseWheel"
	root.Parent = folder
	local size, corner = R.card, R.corner
	local px = R.pixels
	local canvas = Vector2.new(math.floor((size.X - 2 * R.rim) * px), math.floor((size.Y - 2 * R.rim) * px))
	local round = math.floor((corner - R.rim) * px)

	-- Every card's face drawn once, before the box opens: a body takes the
	-- face of the place it is handed.
	local faces: { Frame } = {}
	for i, id in reel.items do
		faces[i] = CaseFace.new(nil, id, canvas.X, canvas.Y, round)
	end

	-- A picture is readied for drawing only once something on the screen
	-- wears it, so the reel's stand there out of sight from the start (as
	-- Ahead.hold does), while the box is still shut: without it the first
	-- opening of a session ran some cards past with nothing on them.
	local ready = Instance.new("ScreenGui")
	ready.Name = "HajwalaCaseReady"
	ready.ResetOnSpawn = false
	ready.DisplayOrder = -1000
	for i, image in CaseFace.pictures() do
		local l = Make.image(ready, "Picture", image, nil, 0.999)
		l.Size = UDim2.fromOffset(4, 4)
		l.Position = UDim2.fromOffset(4 * i, 0)
	end
	ready.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local function body(): Body
		local model = Instance.new("Folder")
		model.Name = "Card"
		local pieces: { Piece } = {}
		local metal: { Part } = {}
		local function add(name: string, s: Vector3, rel: CFrame): Part
			local p = block(name, s, model)
			p.Material = Enum.Material.Metal
			table.insert(pieces, { part = p, rel = rel })
			table.insert(metal, p)
			return p
		end
		-- A slab with round corners: two blocks across each other and a rod
		-- standing in each corner.
		add("Tall", Vector3.new(size.X - 2 * corner, size.Y, size.Z), CFrame.identity)
		add("Wide", Vector3.new(size.X, size.Y - 2 * corner, size.Z), CFrame.identity)
		for _, x in { -1, 1 } do
			for _, y in { -1, 1 } do
				local rod = add("Corner", Vector3.new(size.Z, 2 * corner, 2 * corner), CFrame.new(x * (size.X / 2 - corner), y * (size.Y / 2 - corner), 0) * CFrame.Angles(0, math.pi / 2, 0))
				rod.Shape = Enum.PartType.Cylinder
			end
		end
		local function sheet(name: string, face: Enum.NormalId, z: number): SurfaceGui
			local p = block(name, Vector3.new(size.X - 2 * R.rim, size.Y - 2 * R.rim, 0.02), model)
			p.Transparency = 1
			table.insert(pieces, { part = p, rel = CFrame.new(0, 0, z) })
			local g = Instance.new("SurfaceGui")
			g.Name = name
			g.Face = face
			g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			g.CanvasSize = canvas
			g.LightInfluence = 0
			g.ClipsDescendants = true
			g.Parent = p
			return g
		end
		return {
			model = model,
			pieces = pieces,
			metal = metal,
			front = sheet("Front", Enum.NormalId.Front, -(size.Z / 2 + 0.02)),
			back = sheet("Back", Enum.NormalId.Back, size.Z / 2 + 0.02),
			index = 0,
			shown = false,
			color = R.metal.common,
			dark = -1,
			face = nil,
			rear = nil,
		}
	end
	local spare: { Body } = {}
	local held: { [number]: Body } = {}

	-- The back of a card: its rarity's ground and its emblem, large.
	local function rear(b: Body, tier: string)
		if b.rear then
			b.rear:Destroy()
			b.rear = nil
		end
		local f = Make.frame(b.back, "Rear", Color3.new(1, 1, 1), 0)
		f.Size = UDim2.fromScale(1, 1)
		Make.corner(f, round)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		local worn = Theme.tierCard[tier]
		g.Color = (worn and worn.ground) or R.common
		g.Parent = f
		local mark = TierMark.new(f, tier, math.floor(canvas.X * 0.55))
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.fromScale(0.5, 0.5)
		b.rear = f
	end

	local function show(b: Body, on: boolean)
		if b.shown ~= on then
			b.shown = on
			b.model.Parent = if on then root else nil
		end
	end
	local function take(i: number): Body
		local b = held[i]
		if b then
			return b
		end
		local fresh = table.remove(spare) or body()
		held[i] = fresh
		fresh.index = i
		-- (Only its own: the face may stand on another body by now.)
		if fresh.face and fresh.face.Parent == fresh.front then
			fresh.face.Parent = nil
		end
		fresh.face = faces[i]
		faces[i].Parent = fresh.front
		local tier = CaseFace.tier(reel.items[i])
		fresh.color = R.metal[tier] or R.metal.common
		fresh.dark = -1
		-- (Only the winner ever turns its back.)
		fresh.back.Enabled = i == reel.win
		if i == reel.win then
			rear(fresh, tier)
		end
		return fresh
	end
	local function give(i: number)
		local b = held[i]
		if b then
			held[i] = nil
			show(b, false)
			table.insert(spare, b)
		end
	end

	-- The pointer: gold, over the front card and under it.
	local P = R.pointer
	local pointers: { { model: Folder, up: number, parts: { Piece } } } = {}
	for _, up in { 1, -1 } do
		local model = Instance.new("Folder")
		model.Name = if up == 1 then "PointerTop" else "PointerFoot"
		local parts: { Piece } = {}
		for _, side in { -1, 1 } do
			-- (A wedge is tall at its +Z: two, tall sides together, make a tooth.)
			local w = Instance.new("WedgePart")
			w.Anchored = true
			w.CanCollide = false
			w.CanQuery = false
			w.CanTouch = false
			w.CastShadow = false
			w.Material = Enum.Material.Neon
			w.Color = P.color
			w.Size = Vector3.new(0.5, P.size.Y, P.size.X / 2)
			w.Parent = model
			table.insert(parts, {
				part = (w :: any) :: Part,
				rel = CFrame.new(side * P.size.X / 4, -P.size.Y / 2, 0) * CFrame.Angles(0, if side == 1 then -math.pi / 2 else math.pi / 2, 0) * CFrame.Angles(0, 0, math.pi),
			})
		end
		table.insert(pointers, { model = model, up = up, parts = parts })
	end
	local pointing = false
	local knock, knockSpeed = 0, 0
	local lastEdge = CaseReel.edges(reel.from)
	local lastT: number? = nil

	-- Where everything stands. The box itself hops and tilts: the drum
	-- stands over where it rests.
	local rest = toolbox:GetPivot()
	local out = rest * CFrame.Angles(0, -TURN, 0) -- its -Z to the camera, its -X to the camera's right
	local drum = out * CFrame.new(0, R.height, R.radius - R.ahead)
	local stride = R.pitch / R.radius
	local winnerAt = (out * CFrame.new(0, R.winner.height, -R.winner.ahead)).Position

	local function place(t: number): number
		return CaseReel.at(reel, t - T.spin)
	end

	local parts: { BasePart } = {}
	local cfs: { CFrame } = {}
	local function lay(pieces: { Piece }, cf: CFrame)
		for _, e in pieces do
			table.insert(parts, e.part)
			table.insert(cfs, cf * e.rel)
		end
	end
	-- A card goes into the dark round the drum and is let go edge on. (Never
	-- faded: its slabs lie across each other, and half clear they showed.)
	local function shade(b: Body, dark: number)
		b.front.Brightness = R.bright[1] + (R.bright[2] - R.bright[1]) * dark
		if math.abs(b.dark - dark) > 0.01 then
			b.dark = dark
			local c = b.color:Lerp(R.shade, dark * 0.8)
			for _, p in b.metal do
				p.Color = c
			end
		end
	end

	local function step(t: number)
		table.clear(parts)
		table.clear(cfs)
		local p = place(t)
		local dealt = t >= T.deal
		local folded = math.clamp((t - T.win) / R.deck.back, 0, 1)
		local fold = folded * folded
		local middle = math.floor(p + 0.5)
		local reach = math.ceil(math.rad(R.sides) / stride)
		for i, b in held do
			if not dealt or math.abs(i - p) > reach + 0.5 or (folded >= 1 and i ~= reel.win) then
				give(i)
			end
		end
		if dealt then
			local eye = workspace.CurrentCamera.CFrame.Position
			for i = math.max(1, middle - reach), math.min(#reel.items, middle + reach) do
				local won = i == reel.win
				if folded >= 1 and not won then
					continue
				end
				local away = i - p
				local from = math.abs(i - reel.from)
				local a = math.clamp((t - T.deal - from * R.deck.wait) / R.deck.out, 0, 1)
				-- up out of the box, then apart
				local rise = if a >= 1 then 1 else outBack(a)
				local spread = sstep(0.25, 1, a) * (1 - sstep(0, 0.75, fold))
				rise *= 1 - fold
				if won then
					rise, spread = if a >= 1 then 1 else outBack(a), sstep(0.25, 1, a)
				end
				local turn = away * stride * spread
				local front = math.exp(-(away * 1.5) ^ 2) * spread
				local onDrum = drum * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -R.radius - R.push * front)
				local stack = from * R.deck.apart * (1 - spread)
				if t >= T.win and not won then
					stack = math.abs(i - reel.win) * R.deck.apart * (1 - spread)
				end
				local low = (R.deck.height - R.height) * (1 - rise)
				local cf = onDrum + Vector3.new(0, low, 0)
				if spread < 1 then
					-- (In the box the deck stands about the box's own middle.)
					cf += out:VectorToWorldSpace(Vector3.new(0, 0, (R.ahead - 0.6 + stack) * (1 - spread)))
				end
				local degrees = math.deg(math.abs(turn))
				local dark = sstep(0, R.sides, degrees)
				if won and t > T.win then
					local W = R.winner
					local w = math.clamp((t - T.win) / W.seconds, 0, 1)
					local k = outExpo(w)
					local after = t - T.win - W.seconds
					local ease = sstep(0, 1, after)
					local at = cf.Position:Lerp(winnerAt, k) + Vector3.new(0, math.sin(after * 1.7) * 0.18 * ease, 0)
					local face = CFrame.lookAt(at, Vector3.new(eye.X, at.Y + (eye.Y - at.Y) * 0.5, eye.Z))
					local spin = 2 * math.pi * (1 - (1 - w) ^ 3)
					cf = CFrame.new(at) * cf.Rotation:Lerp(face.Rotation, k) * CFrame.Angles(0, spin + W.turn * k + math.sin(after * 0.9) * W.sway * ease, 0)
					dark = 0
				end
				local b = take(i)
				shade(b, dark)
				show(b, degrees < R.sides or won)
				lay(b.pieces, cf)
			end
		end

		-- The pointer comes as the drum is open and goes as the winner leaves.
		local open = sstep(T.spin - 0.35, T.spin, t) * (1 - sstep(T.win, T.win + 0.25, t))
		local edge = CaseReel.edges(p)
		local dt = math.clamp(t - (lastT or t), 0, 0.1)
		lastT = t
		if edge > lastEdge then
			knockSpeed += P.knock * 22 * math.clamp(1.2 - math.abs(knock) / P.knock, 0, 1)
		end
		lastEdge = edge
		-- a stiff spring that hardly swings past upright: it leans the way the
		-- cards go
		knockSpeed += (-knock * P.back * P.back - knockSpeed * P.back * 1.8) * dt
		knock = math.clamp(knock + knockSpeed * dt, -P.knock, P.knock)
		if (open > 0) ~= pointing then
			pointing = open > 0
			for _, q in pointers do
				q.model.Parent = if pointing then root else nil
			end
		end
		if pointing then
			for _, q in pointers do
				local y = R.height + q.up * (size.Y / 2 * 1.02 + P.gap + P.size.Y + (1 - open) * 2.5)
				local cf = out * CFrame.new(0, y, -R.ahead - R.push - size.Z / 2) * CFrame.Angles(0, 0, if q.up == 1 then 0 else math.pi)
				lay(q.parts, cf * CFrame.Angles(0, 0, knock * q.up))
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end

	return {
		step = step,
		place = place,
		at = function(): Vector3
			local b = held[reel.win]
			if b and b.shown then
				return b.pieces[1].part.Position
			end
			return (out * CFrame.new(0, R.height, -R.ahead)).Position
		end,
		destroy = function()
			ready:Destroy()
			for _, f in faces do
				f:Destroy()
			end
			for _, b in held do
				b.model:Destroy()
			end
			for _, b in spare do
				b.model:Destroy()
			end
			for _, q in pointers do
				q.model:Destroy()
			end
			root:Destroy()
		end,
	}
end

return CaseWheel
