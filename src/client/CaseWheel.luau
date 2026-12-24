--!strict
-- The daily case's reel in 3D (Shared.CaseReel, CaseConfig.reel; the owner,
-- 2026-12-25: "have it open and then spin through the options kind of above
-- the case - like a csgo case but in 3d over the case", and of the first one:
-- "the rolling and item reveal need to be way better"): solid cards with
-- their items standing clear of them, on a drum over the open box.
--   * They come up out of the box, small, and open out into the drum as it
--     starts to roll (T.deal, T.spin).
--   * They run right to left past a gold stud over and under the front card,
--     which each passing edge knocks. As the reel slows the front card
--     swells toward the camera, so the last few each have their moment.
--   * It stops (T.stop); the rest go dark, then swing away (T.win) while the
--     winner spins up and forward. At T.hit it faces the camera, its item
--     leaps off the card, and it stays there, turning slowly.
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
	-- The front card's tier at `t`.
	tier: (t: number) -> string,
	-- Where the winner's card is.
	at: () -> Vector3,
	destroy: () -> (),
}

local function sstep(a: number, b: number, x: number): number
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function outCubic(x: number): number
	return 1 - (1 - x) ^ 3
end
local function outBack(x: number): number
	local c = 1.7
	return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2
end
-- Slow away, fastest past the middle, and eased to a stop.
local function spinUp(x: number): number
	local w = x ^ 1.35
	return w * w * w * (w * (6 * w - 15) + 10)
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
-- A clear part carrying a picture on one side.
local function sheet(name: string, size: Vector2, canvas: Vector2, face: Enum.NormalId, over: number, parent: Instance): (Part, SurfaceGui)
	local p = block(name, Vector3.new(size.X, size.Y, 0.02), parent)
	p.Transparency = 1
	local g = Instance.new("SurfaceGui")
	g.Name = name
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	g.CanvasSize = canvas
	g.LightInfluence = 0
	g.ZOffset = over
	g.Parent = p
	return p, g
end

type Piece = { part: Part, size: Vector3, rel: CFrame }
type Body = {
	model: Folder,
	pieces: { Piece },
	metal: { Part },
	front: SurfaceGui,
	back: SurfaceGui,
	-- The item's own sheet, standing off the front.
	art: Part,
	artGui: SurfaceGui,
	-- The place on the reel it carries (0: none), and its size (1: whole).
	index: number,
	k: number,
	shown: boolean,
	-- Its edge's colour, and how far into the dark it is (0..1).
	color: Color3,
	dark: number,
	face: CaseFace.Face?,
	rear: Frame?,
}

-- `toolbox`: the scene's box, `reel`: what is on it, `T`: CaseOpening's times.
function CaseWheel.new(folder: Instance, toolbox: Model, reel: CaseReel.Reel, T: { [string]: number }): Wheel
	local root = Instance.new("Folder")
	root.Name = "CaseWheel"
	root.Parent = folder
	local size, corner = R.card, R.corner
	local px = R.pixels
	local canvas = Vector2.new(math.floor(size.X * px), math.floor(size.Y * px))
	local round = math.floor(corner * px)
	local artSide = size.X * CaseFace.ART
	-- The item's middle over the card's.
	local artUp = (0.5 - CaseFace.ART_Y) * size.Y

	-- Every card's face drawn once, before the box opens: a body takes the
	-- face of the place it is handed.
	local faces: { CaseFace.Face } = {}
	for i, id in reel.items do
		faces[i] = CaseFace.new(id, canvas.X, canvas.Y, round)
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
			table.insert(pieces, { part = p, size = s, rel = rel })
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
		local function side(name: string, face: Enum.NormalId, z: number): SurfaceGui
			local p, g = sheet(name, Vector2.new(size.X, size.Y), canvas, face, 0, model)
			table.insert(pieces, { part = p, size = p.Size, rel = CFrame.new(0, 0, z) })
			return g
		end
		local art, artGui = sheet("Art", Vector2.new(artSide, artSide), Vector2.new(faces[1].side, faces[1].side), Enum.NormalId.Front, 1, model)
		return {
			model = model,
			pieces = pieces,
			metal = metal,
			front = side("Front", Enum.NormalId.Front, -(size.Z / 2 + 0.02)),
			back = side("Back", Enum.NormalId.Back, size.Z / 2 + 0.02),
			art = art,
			artGui = artGui,
			index = 0,
			k = 1,
			shown = false,
			color = R.metal.common,
			dark = -1,
			face = nil,
			rear = nil,
		}
	end
	local spare: { Body } = {}
	local held: { [number]: Body } = {}

	-- The back of a card: its rarity's foil and ground, and its emblem, large.
	local function rear(b: Body, tier: string)
		if b.rear then
			b.rear:Destroy()
			b.rear = nil
		end
		local worn = Theme.tierCard[tier]
		local f = Make.frame(b.back, "Rear", R.metal[tier] or R.metal.common, 0)
		f.Size = UDim2.fromScale(1, 1)
		Make.corner(f, round)
		local rim = math.floor(canvas.X * 0.026)
		local inner = Make.frame(f, "Ground", Color3.new(1, 1, 1), 0)
		inner.Position = UDim2.fromOffset(rim, rim)
		inner.Size = UDim2.new(1, -2 * rim, 1, -2 * rim)
		Make.corner(inner, round - rim)
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = (worn and worn.ground) or R.common
		g.Parent = inner
		local mark = TierMark.new(inner, tier, math.floor(canvas.X * 0.55))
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
		local old = fresh.face
		if old and old.face.Parent == fresh.front then
			old.face.Parent = nil
			old.art.Parent = nil
		end
		fresh.face = faces[i]
		faces[i].face.Parent = fresh.front
		faces[i].art.Parent = fresh.artGui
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

	-- The pointer: a gold stud, a square on its corner, over the front card
	-- and under it.
	local P = R.pointer
	local studs: { { part: Part, up: number } } = {}
	for _, up in { 1, -1 } do
		local wide = P.size * 1.6
		local part, gui = sheet("Pointer", Vector2.new(wide, wide), Vector2.new(128, 128), Enum.NormalId.Front, 3, root)
		part.Parent = nil
		local f = Make.frame(gui, "Stud", Color3.new(1, 1, 1), 0)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5, 0.5)
		f.Size = UDim2.fromScale(0.62, 0.62)
		f.Rotation = 45
		Make.corner(f, 8)
		Make.stroke(f, Theme.color.ground, 6, 0.1)
		local g = Instance.new("UIGradient")
		g.Rotation = 45
		g.Color = ColorSequence.new(Color3.fromHex("#FFE7A6"), Color3.fromHex("#C98A2B"))
		g.Parent = f
		table.insert(studs, { part = part, up = up })
	end
	local pointing = false
	local knock, knockSpeed = 0, 0
	local lastEdge = CaseReel.edges(reel.from)
	local lastT: number? = nil

	local rest = toolbox:GetPivot()
	local out = rest * CFrame.Angles(0, -TURN, 0) -- its -Z to the camera, its -X to the camera's right
	local drum = out * CFrame.new(0, R.height, R.radius - R.ahead)
	local stride = R.pitch / R.radius
	local W = R.winner
	local winnerAt = (out * CFrame.new(0, W.height, -W.ahead)).Position
	local turns = W.turns[CaseFace.tier(reel.items[reel.win])] or 1

	local function place(t: number): number
		return CaseReel.at(reel, t - T.spin)
	end

	local parts: { BasePart } = {}
	local cfs: { CFrame } = {}
	-- `k`: the card's size (only while it leaves the box); `off`: how far its
	-- item stands off it; `up`: how far that is over the card's middle.
	local function lay(b: Body, cf: CFrame, k: number, off: number, up: number)
		local resize = math.abs(b.k - k) > 1e-3
		for _, e in b.pieces do
			if resize then
				e.part.Size = e.size * k
			end
			table.insert(parts, e.part)
			table.insert(cfs, cf * CFrame.new(e.rel.Position * k) * e.rel.Rotation)
		end
		if resize then
			b.k = k
			b.art.Size = Vector3.new(artSide * k, artSide * k, 0.02)
		end
		table.insert(parts, b.art)
		table.insert(cfs, cf * CFrame.new(0, up * k, -(size.Z / 2 + off) * k))
	end
	-- A card goes into the dark round the drum and is let go edge on. (Never
	-- faded: its slabs lie across each other, and half clear they showed.)
	local function shade(b: Body, dark: number, glow: number)
		local lit = R.bright[1] + (R.bright[2] - R.bright[1]) * dark + glow
		b.front.Brightness = lit
		b.artGui.Brightness = lit
		if math.abs(b.dark - dark) > 0.01 then
			b.dark = dark
			local c = b.color:Lerp(R.shade, dark * 0.85)
			for _, p in b.metal do
				p.Color = c
			end
		end
	end

	local bared = false
	local function step(t: number)
		table.clear(parts)
		table.clear(cfs)
		local p = place(t)
		local dealt = t >= T.deal
		local leave = math.clamp((t - T.win) / R.leave, 0, 1)
		local hush = sstep(T.stop, T.win, t)
		-- how slow the reel runs, once it has been fast
		local speed = (place(t + 0.02) - place(t - 0.02)) / 0.04
		local slow = sstep(0, 1, 1 - speed / R.swell) * sstep(T.spin + R.accelerate, T.spin + R.accelerate + 0.8, t)
		local middle = math.floor(p + 0.5)
		local reach = math.ceil(math.rad(R.sides) / stride)
		for i, b in held do
			if not dealt or math.abs(i - p) > reach + 0.5 or (leave >= 1 and i ~= reel.win) then
				give(i)
			end
		end
		if dealt then
			local eye = workspace.CurrentCamera.CFrame.Position
			for i = math.max(1, middle - reach), math.min(#reel.items, middle + reach) do
				local won = i == reel.win
				if leave >= 1 and not won then
					continue
				end
				local away = i - p
				local from = math.abs(i - reel.from)
				-- up out of the box, growing, then apart
				local a = math.clamp((t - T.deal - from * R.deck.wait) / R.deck.out, 0, 1)
				local rise, spread = outCubic(a), sstep(0.2, 1, a)
				local k = R.deck.size + (1 - R.deck.size) * sstep(0, 0.8, a)
				local swung = if won then 0 else math.sign(away) * leave * leave * math.rad(R.sides)
				local turn = away * stride * spread + swung
				local front = math.exp(-(away * 1.35) ^ 2) * spread
				local push = R.push[1] + (R.push[2] - R.push[1]) * slow
				local cf = drum * CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -R.radius - push * front)
				cf += Vector3.new(0, (R.deck.height - R.height) * (1 - rise), 0)
				if spread < 1 then
					-- (In the box the deck stands about the box's own middle.)
					cf += out:VectorToWorldSpace(Vector3.new(0, 0, (R.ahead + from * R.deck.apart * (if away < 0 then -1 else 1)) * (1 - spread)))
				end
				local degrees = math.deg(math.abs(turn))
				local dark = math.max(sstep(4, R.sides, degrees), if won then 0 else hush * R.hush)
				local off, glow, up = R.pop[1], 0, artUp
				if won and t > T.win then
					local w = math.clamp((t - T.win) / W.seconds, 0, 1)
					local go = sstep(0, 1, w)
					local after = math.max(t - T.hit, 0)
					local ease = sstep(0, 1.2, after)
					local at = cf.Position:Lerp(winnerAt, go) + Vector3.new(0, W.arc * math.sin(math.pi * w) + math.sin(after * 1.5) * 0.14 * ease, 0)
					at += (eye - at).Unit * 1.4 * math.exp(-7 * after) * sstep(0.7, 1, w)
					local face = CFrame.lookAt(at, Vector3.new(eye.X, at.Y + (eye.Y - at.Y) * 0.6, eye.Z))
					local yaw = 2 * math.pi * turns * spinUp(w) + W.rest * go + math.sin(after * 0.95) * W.sway * ease
					cf = CFrame.new(at) * cf.Rotation:Lerp(face.Rotation, go) * CFrame.Angles(0, yaw, 0)
					dark = 0
					off = R.pop[1] + (R.pop[2] - R.pop[1]) * outBack(math.clamp((t - T.hit) / 0.38, 0, 1))
					-- (Its name off the card, the item has the whole of it.)
					up = artUp * (1 - go)
					glow = 0.5 * math.exp(-4 * after) * sstep(0.6, 1, w)
					-- (Its name goes from the card behind the spin: the screen
					-- says it.)
					if not bared and w > 0.5 then
						bared = true
						faces[i].bare()
					end
				end
				local b = take(i)
				shade(b, dark, glow)
				show(b, degrees < R.sides or won)
				lay(b, cf, k, off, up)
			end
		end

		-- The pointer comes as the drum is open and goes as the winner leaves.
		local open = sstep(T.spin, T.spin + 0.5, t) * (1 - sstep(T.win, T.win + 0.25, t))
		local edge = CaseReel.edges(p)
		local dt = math.clamp(t - (lastT or t), 0, 0.05)
		lastT = t
		if edge > lastEdge then
			knockSpeed += P.knock * P.back * 1.6 * math.clamp(1.2 - knock / P.knock, 0, 1)
		end
		lastEdge = edge
		-- a stiff spring, out and straight back
		knockSpeed += (-knock * P.back * P.back - knockSpeed * P.back * 1.7) * dt
		knock = math.clamp(knock + knockSpeed * dt, -0.05, P.knock)
		if (open > 0) ~= pointing then
			pointing = open > 0
			for _, q in studs do
				q.part.Parent = if pointing then root else nil
			end
		end
		if pointing then
			local push = R.push[1] + (R.push[2] - R.push[1]) * slow
			for _, q in studs do
				local y = R.height + q.up * (size.Y / 2 + P.gap + knock + (1 - open) * 2)
				table.insert(parts, q.part)
				table.insert(cfs, out * CFrame.new(0, y, -R.ahead - push - size.Z))
			end
		end
		if #parts > 0 then
			workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end

	return {
		step = step,
		place = place,
		tier = function(t: number): string
			return CaseFace.tier(reel.items[math.clamp(CaseReel.edges(place(t)), 1, #reel.items)])
		end,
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
				f.face:Destroy()
				f.art:Destroy()
			end
			for _, b in held do
				b.model:Destroy()
			end
			for _, b in spare do
				b.model:Destroy()
			end
			for _, q in studs do
				q.part:Destroy()
			end
			root:Destroy()
		end,
	}
end

return CaseWheel
