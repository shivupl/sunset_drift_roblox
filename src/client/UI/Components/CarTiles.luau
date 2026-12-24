--!strict
-- What stands behind a car on its tile at the dealership, by its class:
-- painted metal down to the words. The owner, 2026-12-24, of twelve looks on
-- a CARDS button: "ok lets go with 4" (METAL; the other eleven and the button
-- went, git keeps them: b5a1488).
-- The classes climb as one ladder ("gold and exlusive shoudl stand out more
-- from epic and rare ... an accending order ... of appeal"), each adding one
-- thing to the one under it:
--   common     flat and muted
--   rare       satin metal
--   epic       satin metal, and the effect now and then or gently
--   legendary  polished gold, the effect in full, a gold line round the tile
--   pack       the packs' own foil, the effect in full, a wider foil line
-- The effect is what the owner is choosing now (same message: "then make
-- another vary tab for effects, instead of this sine effect see what else /
-- other kind of effects you can make"). In Studio and for a playtest account
-- an EFFECT button on the page walks them; the attribute DealerFx on the
-- LocalPlayer holds the pick, FIRST where there is none:
--   shine    what it had: a light crosses an epic, a top class's light rolls
--   still    nothing moves: the ladder is the metal and the line alone
--   shift    colour-shift paint: the metal drifts to a second colour and back
--   turn     the light turns on the metal, as on a brushed disc
--   glint    hard-edged glints cross it, a wide one and a thin one
--   speed    speed lines pass behind the car
--   blinds   the ground turns over in slats, as a roadside board does
--   scroll   the light stays at the middle of the list: it moves on a tile
--            only as the list is scrolled
-- Rules from the owner's earlier rounds: the car's picture never moves; no
-- glow, no soft light, no sparkles, nothing running round a rim (the lines
-- stand still). Under Reduce Motion all of it stands still.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Shine = require(UI:WaitForChild("Shine"))
local Motion = require(UI:WaitForChild("Motion"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local CarTiles = {}

CarTiles.FX = "DealerFx"
CarTiles.EFFECTS = { "shine", "still", "shift", "turn", "glint", "speed", "blinds", "scroll" }
-- What the page opens on until the owner picks: what it had.
CarTiles.FIRST = "shine"

type ByClass = { [string]: number }

local WHITE = Color3.new(1, 1, 1)
local function run(...: string): ColorSequence
	local list = { ... }
	local keys: { ColorSequenceKeypoint } = {}
	for i, hex in list do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), Color3.fromHex(hex))
	end
	return ColorSequence.new(keys)
end

-- Metal: its light's lean. A rare's and an epic's are `satin`: this far from
-- polished to flat (polished, they stood as bright as the gold: no ladder).
local M = { turn = 24, satin = { rare = 0.62, epic = 0.5 } :: ByClass }
-- The ladder's line round a tile, just inside its edge: its thickness, and
-- its metal. A legendary's is pale gold on its gold; a pack's the foil's own.
local R = {
	thick = { legendary = 2, pack = 3 } :: ByClass,
	turn = 35,
	metal = { legendary = run("#C98A12", "#FFE9A8", "#FFFBEA", "#F5C24A", "#FFE9A8", "#C98A12"), pack = Prize.RIM } :: { [string]: ColorSequence },
}

-- SHINE. `every`: a light crosses an epic this often, seconds, at `strength`;
-- `roll`: how far a top class's light rolls, of the tile, and one way's
-- seconds (a pack's are its foil's own).
local SHINE = {
	every = { epic = 7 } :: ByClass, strength = 0.45,
	roll = { legendary = { far = 0.4, seconds = 2.6 }, pack = { far = Prize.FOIL.roll, seconds = Prize.FOIL.seconds } } :: { [string]: { far: number, seconds: number } },
}
-- SHIFT: the colour each class drifts to (an epic's is satin as its own is),
-- and one way's seconds. Purple to magenta, gold to the sunset's orange, the
-- foil to itself with its copper and rose changed places.
local SHIFT = {
	to = {
		epic = run("#9A2C80", "#D645B0", "#EE9CD8", "#E056BE", "#B83896", "#9A2C80"),
		legendary = run("#7A2A0C", "#E3602A", "#FFD9B0", "#F0783C", "#A64214", "#7A2A0C"),
		pack = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#3B1D52")),
			ColorSequenceKeypoint.new(0.18, Color3.fromHex("#B4507A")),
			ColorSequenceKeypoint.new(0.38, Color3.fromHex("#F0B45E")),
			ColorSequenceKeypoint.new(0.48, Color3.fromHex("#FFF3CF")),
			ColorSequenceKeypoint.new(0.58, Color3.fromHex("#E8B86D")),
			ColorSequenceKeypoint.new(0.8, Color3.fromHex("#8E4A2C")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#3B1D52")),
		}),
	} :: { [string]: ColorSequence },
	seconds = { epic = 5, legendary = 3.4, pack = 2.6 } :: ByClass,
}
-- TURN. `sway`: an epic's light leans this many degrees further and back,
-- one way's seconds; `round`: a top class's goes all the way round in this
-- many seconds.
local TURN = { sway = { epic = 50 } :: ByClass, swaySeconds = 5, round = { legendary = 10, pack = 7 } :: ByClass }
-- GLINT: how often a pair crosses, seconds; how long it takes; its lean; how
-- solid the wide one and the thin one are (0 is solid white).
local GLINT = { every = { epic = 7, legendary = 3.2, pack = 2.2 } :: ByClass, across = 0.8, lean = 25, wide = 0.5, thin = 0.62 }
-- SPEED: how many lines, one's seconds across (each is up to `vary` slower,
-- and waits up to `wait` of its own time between passes), its length of the
-- tile's width (least, most), its thickness, how solid its head is, and
-- where down the metal they run (first, last: over the roof as well as
-- behind the car, which hid all but their ends when they ran at its height
-- alone, 1 px and a third clear). `dir`: 1 to the right (the cars' pictures
-- face left: what they pass goes right).
local SPEED = {
	n = { epic = 3, legendary = 5, pack = 7 } :: ByClass,
	seconds = { epic = 2, legendary = 1.2, pack = 0.9 } :: ByClass,
	vary = 0.5, wait = 0.6, long = { 0.35, 0.7 }, thick = { epic = 2, legendary = 2, pack = 3 } :: ByClass,
	alpha = 0.05, from = 0.08, to = 0.92, dir = 1,
}
-- BLINDS: a slat's width (about), how long one takes to turn, how far behind
-- its neighbour it starts, how long the second face stays and how long the
-- first. An epic's second face is its metal polished; a legendary's pale
-- gold; a pack's SHIFT's foil.
local BLINDS = {
	slat = 26, open = 0.32, step = 0.05,
	hold = { epic = 1.4, legendary = 2.4, pack = 1.8 } :: ByClass,
	rest = { epic = 6, legendary = 2.4, pack = 1.8 } :: ByClass,
	gold = run("#E9A82C", "#F7C348", "#FFF3C4", "#F7C348", "#E9A82C"),
}
-- SCROLL: how far the light is off a tile's middle when the tile is at its
-- list's edge, of the tile (a top class's as far as SHINE rolls it: further
-- and half the tile was the metal's dark end); `down`: how much its place
-- down the list counts beside its place across (a PC's list scrolls down, a
-- phone's rail across).
local SCROLL = { far = { epic = 0.3, legendary = 0.4, pack = 0.42 } :: ByClass, down = 0.8 }

function CarTiles.now(): string
	local id = Players.LocalPlayer:GetAttribute(CarTiles.FX)
	return if type(id) == "string" and table.find(CarTiles.EFFECTS, id) then id else CarTiles.FIRST
end

local function block(parent: GuiObject, name: string, w: number, h: number): Frame
	local f = Make.frame(parent, name, WHITE, 0)
	f.Size = UDim2.fromOffset(w, h)
	Make.corner(f, Theme.radius.md)
	return f
end

local function gradient(on: Instance, colours: ColorSequence, turn: number): UIGradient
	local g = Instance.new("UIGradient")
	g.Color = colours
	g.Rotation = turn
	g.Parent = on
	return g
end

-- A class's metal: a rare's and an epic's satin, a pack's car's the foil.
local function colours(class: string): ColorSequence
	if class == "pack" then
		return Prize.FOIL.ground
	end
	local c = Theme.carTile[class] or Theme.carTile.common
	local satin = M.satin[class]
	if not satin then
		return c.metal
	end
	local keys: { ColorSequenceKeypoint } = {}
	for i, k in c.metal.Keypoints do
		keys[i] = ColorSequenceKeypoint.new(k.Time, k.Value:Lerp(c.wall, satin))
	end
	return ColorSequence.new(keys)
end

local function turnOf(class: string): number
	return if class == "pack" then Prize.FOIL.turn else M.turn
end

-- For ever, one way.
local function round(o: Instance, seconds: number, goal: { [string]: any }, delay: number?)
	TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false, delay or 0), goal):Play()
end

-- GLINT's pair on `sheet`: clear but for a wide bar and a thin one after it,
-- hard at their edges.
local function glints(sheet: Frame): UIGradient
	local over = Make.frame(sheet, "Glint", WHITE, 0)
	over.Size = UDim2.fromScale(1, 1)
	over.ZIndex = 8
	Make.corner(over, Theme.radius.md)
	local e = 0.001
	local band = Instance.new("UIGradient")
	band.Rotation = GLINT.lean
	band.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.4 + e, GLINT.wide),
		NumberSequenceKeypoint.new(0.5, GLINT.wide),
		NumberSequenceKeypoint.new(0.5 + e, 1),
		NumberSequenceKeypoint.new(0.535, 1),
		NumberSequenceKeypoint.new(0.535 + e, GLINT.thin),
		NumberSequenceKeypoint.new(0.56, GLINT.thin),
		NumberSequenceKeypoint.new(0.56 + e, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	band.Offset = Vector2.new(-1, 0)
	band.Parent = over
	return band
end

-- SPEED's lines over `body`'s metal, from under the tile's round head down
-- to `foot`.
local function lines(body: GuiObject, class: string, w: number, foot: number)
	local n = SPEED.n[class]
	local top = Theme.radius.md
	local clip = Make.frame(body, "Speed")
	clip.Position = UDim2.fromOffset(0, top)
	clip.Size = UDim2.fromOffset(w, foot - top)
	clip.ClipsDescendants = true
	local rng = Random.new(n)
	for i = 1, n do
		local long = math.floor(w * rng:NextNumber(SPEED.long[1], SPEED.long[2]))
		local share = SPEED.from + (SPEED.to - SPEED.from) * (i - 0.5) / n
		local y = math.floor((foot - top) * share)
		local line = Make.frame(clip, "Line", WHITE, SPEED.alpha)
		line.Size = UDim2.fromOffset(long, SPEED.thick[class])
		-- Solid at its head, clear at its tail.
		local tail = Instance.new("UIGradient")
		tail.Transparency = if SPEED.dir > 0 then NumberSequence.new(1, 0) else NumberSequence.new(0, 1)
		tail.Parent = line
		local from, to = -long, w
		if SPEED.dir < 0 then
			from, to = w, -long
		end
		line.Position = UDim2.fromOffset(from, y)
		local seconds = SPEED.seconds[class] * (1 + rng:NextNumber() * SPEED.vary)
		round(line, seconds, { Position = UDim2.fromOffset(to, y) }, rng:NextNumber() * seconds * SPEED.wait)
	end
end

-- BLINDS: `to` over `body`'s metal in slats, each opening from its left edge
-- a step after the one before it, then shutting the same way.
local function blinds(body: GuiObject, class: string, w: number, h: number, to: ColorSequence)
	local n = math.max(math.floor(w / BLINDS.slat + 0.5), 3)
	local slats: { { clip: Frame, w: number } } = {}
	for i = 1, n do
		local x0, x1 = math.floor((i - 1) * w / n), math.floor(i * w / n)
		local clip = Make.frame(body, "Slat")
		clip.Position = UDim2.fromOffset(x0, 0)
		clip.Size = UDim2.fromOffset(0, h)
		clip.ClipsDescendants = true
		-- The whole second face, held where the tile is: the slat is a window
		-- on it (its round head is the tile's).
		local face = block(clip, "Face", w, h)
		face.Position = UDim2.fromOffset(-x0, 0)
		gradient(face, to, turnOf(class))
		slats[i] = { clip = clip, w = x1 - x0 }
	end
	local wave = (n - 1) * BLINDS.step + BLINDS.open
	task.spawn(function()
		while true do
			task.wait(BLINDS.rest[class])
			if not slats[1].clip.Parent then
				return
			end
			for i, s in slats do
				TweenService:Create(s.clip, TweenInfo.new(BLINDS.open, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, (i - 1) * BLINDS.step), { Size = UDim2.fromOffset(s.w, h) }):Play()
			end
			task.wait(wave + BLINDS.hold[class])
			for i, s in slats do
				TweenService:Create(s.clip, TweenInfo.new(BLINDS.open, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, (i - 1) * BLINDS.step), { Size = UDim2.fromOffset(0, h) }):Play()
			end
			task.wait(wave)
		end
	end)
end

-- SCROLL: `g`'s light stands at the middle of the list `sheet` scrolls in,
-- so it moves on `sheet` only as `sheet` moves.
local function follow(sheet: Frame, g: UIGradient, far: number)
	local list: ScrollingFrame? = nil
	local function place()
		list = list or sheet:FindFirstAncestorWhichIsA("ScrollingFrame")
		local l = list
		if not l then
			return
		end
		local half = l.AbsoluteSize / 2
		if half.X < 1 or half.Y < 1 then
			return
		end
		local off = sheet.AbsolutePosition + sheet.AbsoluteSize / 2 - (l.AbsolutePosition + half)
		local t = off.X / half.X + off.Y / half.Y * SCROLL.down
		-- (A tile at the right has the light at its left.)
		g.Offset = Vector2.new(-math.clamp(t, -1, 1) * far, 0)
	end
	sheet:GetPropertyChangedSignal("AbsolutePosition"):Connect(place)
	place()
end

-- The ladder's line round the tile, for the classes R.thick names.
local function rim(body: GuiObject, class: string, w: number, h: number)
	local thick = R.thick[class]
	if not thick then
		return
	end
	-- (A stroke is drawn outside its frame.)
	local f = Make.frame(body, "Rim")
	f.Position = UDim2.fromOffset(thick, thick)
	f.Size = UDim2.fromOffset(w - 2 * thick, h - 2 * thick)
	f.ZIndex = 3
	Make.corner(f, Theme.radius.md - thick)
	gradient(Make.stroke(f, WHITE, thick, 0), R.metal[class], R.turn)
end

-- Draws `class`'s metal and the effect being tried on `body`, a tile whose
-- face is `w` by `h`, the words from `foot` down.
function CarTiles.dress(body: GuiObject, class: string, w: number, h: number, foot: number)
	-- (No further than the foot's square head hides: under the whole tile it
	-- showed as a light sliver round the foot's corners.)
	local tall = foot + Theme.radius.md
	local sheet = block(body, "Metal", w, tall)
	local g = gradient(sheet, colours(class), turnOf(class))
	local fx = CarTiles.now()
	if not Motion.calm() then
		if fx == "shine" then
			local roll = SHINE.roll[class]
			if roll then
				g.Offset = Vector2.new(-roll.far, 0)
				Shine.sway(g, roll.seconds, { Offset = Vector2.new(roll.far, 0) })
			elseif SHINE.every[class] then
				Shine.run(Shine.sheenOn(sheet, Theme.radius.md, SHINE.strength), SHINE.every[class])
			end
		elseif fx == "shift" then
			local to = SHIFT.to[class]
			if to then
				local over = block(body, "Shift", w, tall)
				over.BackgroundTransparency = 1
				gradient(over, to, turnOf(class))
				Shine.sway(over, SHIFT.seconds[class], { BackgroundTransparency = 0 })
			end
		elseif fx == "turn" then
			if TURN.sway[class] then
				Shine.sway(g, TURN.swaySeconds, { Rotation = g.Rotation + TURN.sway[class] })
			elseif TURN.round[class] then
				round(g, TURN.round[class], { Rotation = g.Rotation + 360 })
			end
		elseif fx == "glint" then
			if GLINT.every[class] then
				Shine.run(glints(sheet), GLINT.every[class], GLINT.across)
			end
		elseif fx == "speed" then
			if SPEED.n[class] then
				lines(body, class, w, foot)
			end
		elseif fx == "blinds" then
			if BLINDS.rest[class] then
				local to = if class == "epic" then Theme.carTile.epic.metal elseif class == "legendary" then BLINDS.gold else SHIFT.to.pack
				blinds(body, class, w, tall, to)
			end
		elseif fx == "scroll" then
			if SCROLL.far[class] then
				follow(sheet, g, SCROLL.far[class])
			end
		end
	end
	rim(body, class, w, h)
end

return CarTiles
