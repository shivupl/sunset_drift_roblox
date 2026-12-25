--!strict
--!optimize 2
-- Paints the road's wear (Shared.RoadWearConfig has the why) into
-- EditableImages, one per kind of picture, and puts each in the Textures the
-- server laid for it.
-- Everything repeats along the road without a seam: the noise is sampled on
-- a circle, and marks wrap round the end.
local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cfg = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadWearConfig"))

local RoadWear = {}

-- One line on the road: where it is across (metres) at t, 0 to 1 along it.
type Line = { from: number, length: number, half: number, strength: number, streak: number, at: (t: number) -> number }

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

local function skids(rng: Random): { Line }
	local lines: { Line } = {}
	for _ = 1, Cfg.skids do
		local from, length = rng:NextNumber(0, Cfg.lengthM), rng:NextNumber(18, 62)
		local x0 = rng:NextNumber(4, Cfg.widthM - 4)
		local x1 = math.clamp(x0 + rng:NextNumber(-9, 9), 3, Cfg.widthM - 3)
		local sway, turns = rng:NextNumber(0.4, 2.2), rng:NextNumber(0.6, 1.6)
		local slip = rng:NextNumber(0.5, 1.2)
		local strength = Cfg.strength.skid * rng:NextNumber(0.45, 1)
		for _, side in { -1, 1 } do
			table.insert(lines, {
				from = from + side * slip, -- a sideways car's rear wheels start apart
				length = length,
				half = rng:NextNumber(0.1, 0.15),
				strength = strength * rng:NextNumber(0.75, 1),
				streak = rng:NextNumber(0, 100),
				at = function(t: number)
					-- The pair closes up as the car goes sideways.
					local pair = 0.75 - 0.3 * math.sin(math.pi * t)
					return x0 + (x1 - x0) * smooth(t) + sway * math.sin(t * turns * math.pi * 2) * math.sin(math.pi * t) + side * pair
				end,
			})
		end
	end
	return lines
end

local function cracks(rng: Random): { Line }
	local lines: { Line } = {}
	local laneM = Cfg.widthM / Cfg.lanes
	for _ = 1, Cfg.cracks do
		local x0 = laneM * rng:NextInteger(1, Cfg.lanes - 1) + rng:NextNumber(-0.7, 0.7)
		local seed = rng:NextNumber(0, 100)
		table.insert(lines, {
			from = rng:NextNumber(0, Cfg.lengthM),
			length = rng:NextNumber(12, 50),
			half = rng:NextNumber(0.025, 0.045),
			strength = Cfg.strength.crack * rng:NextNumber(0.6, 1),
			streak = seed,
			at = function(t: number)
				return x0 + 0.5 * math.noise(t * 7, seed) + 0.12 * math.noise(t * 40, seed)
			end,
		})
	end
	for i = 1, Cfg.edgeCracks do
		local inM = rng:NextNumber(0.5, 1.8)
		local x0 = if i % 2 == 0 then inM else Cfg.widthM - inM
		local seed = rng:NextNumber(0, 100)
		table.insert(lines, {
			from = rng:NextNumber(0, Cfg.lengthM),
			length = rng:NextNumber(5, 16),
			half = rng:NextNumber(0.025, 0.04),
			strength = Cfg.strength.crack * rng:NextNumber(0.6, 1),
			streak = seed,
			at = function(t: number)
				return x0 + 0.7 * math.noise(t * 5, seed) + 0.15 * math.noise(t * 22, seed)
			end,
		})
	end
	return lines
end

-- A crack across the road: where it is along the road at each picture column
-- from `first` on.
type Cross = { alongM: number, first: number, strength: number, at: { number } }

local function crossCracks(rng: Random): { Cross }
	local all: { Cross } = {}
	for _ = 1, Cfg.crossCracks do
		local seed = rng:NextNumber(0, 100)
		local lengthM = rng:NextNumber(5, 15)
		local fromM = rng:NextNumber(0, Cfg.widthM - lengthM)
		local first = math.floor(fromM / Cfg.widthM * Cfg.size.X) + 1
		local last = math.floor((fromM + lengthM) / Cfg.widthM * Cfg.size.X)
		local at = table.create(last - first + 1, 0)
		for x = first, last do
			local m = x * Cfg.widthM / Cfg.size.X
			at[x - first + 1] = 1.3 * math.noise(m * 0.3, seed) + 0.35 * math.noise(m * 1.7, seed)
		end
		table.insert(all, {
			alongM = rng:NextNumber(0, Cfg.lengthM),
			first = first,
			strength = Cfg.strength.crossCrack * rng:NextNumber(0.6, 1),
			at = at,
		})
	end
	return all
end

-- Sandy tyre lines from the shoulder in: a car that ran wide and came back.
-- They start at the edge and thin out as the sand comes off the tyres.
local function sandTracks(rng: Random): { Line }
	local lines: { Line } = {}
	for i = 1, Cfg.sandTracks do
		local from = Cfg.lengthM * (i - 1 + rng:NextNumber(0.2, 0.8)) / Cfg.sandTracks
		local length, deep = rng:NextNumber(26, 44), rng:NextNumber(3.5, 8)
		local strength = Cfg.strength.sandTrack * rng:NextNumber(0.6, 1)
		for _, side in { 0, 1 } do
			table.insert(lines, {
				from = from + side * 2.5,
				length = length,
				half = rng:NextNumber(0.1, 0.14),
				strength = strength,
				streak = rng:NextNumber(0, 100),
				at = function(t: number)
					return deep * math.sin(t * math.pi / 2) + side * 1.5 - 0.4
				end,
			})
		end
	end
	return lines
end

-- Draws lines into a row of the picture: `into` is the cover per column.
local function drawLines(lines: { Line }, alongM: number, mPerPx: number, w: number, into: { number }, fadeOut: number)
	for _, line in lines do
		local t = ((alongM - line.from) % Cfg.lengthM) / line.length
		if t < 1 then
			local at = line.at(t)
			-- In quickly, out slowly, and uneven on the way.
			local fade = math.min(1, t * 8, (1 - t) * fadeOut) * (0.8 + 0.45 * math.noise(t * 25, line.streak))
			local a = line.strength * fade
			local first = math.max(1, math.floor((at - line.half * 1.6) / mPerPx))
			local last = math.min(w, math.ceil((at + line.half * 1.6) / mPerPx) + 1)
			for x = first, last do
				local d = math.abs((x - 0.5) * mPerPx - at) / line.half
				into[x] = math.max(into[x] or 0, math.clamp(2.2 - d * 1.6, 0, 1) * a)
			end
		end
	end
end

local TURN = math.pi * 2

-- The blown sand, `d` metres in from the shoulder's outer edge: how much of
-- the ground it covers there. The shoulder's picture and the carriageway's
-- both read it (the carriageway from the shoulder's width on), so the sand
-- runs from one to the other. `reach` is bankReach at this row.
local function bankReach(v: number): number
	local cx, cy = math.cos(v * TURN), math.sin(v * TURN)
	return Cfg.bankM + Cfg.bankSwayM * (1.5 * math.noise(cx * 1.6, cy * 1.6, 7.7) + 0.7 * math.noise(cx * 6, cy * 6, 3.1))
end
local function blown(d: number, v: number, reach: number): number
	-- Leaning with the wind: further in is further along.
	local lean = (v + d * 0.9 / Cfg.lengthM) * TURN
	local cx, cy = math.cos(lean), math.sin(lean)
	local ragged = math.noise(d * 1.1, cx * 9, cy * 9) + 0.3 * math.noise(d * 5, cx * 45, cy * 45)
	local bank = math.clamp((reach - d) / 1.1 + 0.5 + 0.8 * ragged, 0, 1)
	-- Past the bank a thin veil, in streaks, gone about three metres on.
	local past = math.max(0, d - reach)
	local veil = math.exp(-past / 1.5) * math.clamp(0.55 + 1.3 * ragged, 0, 1)
	return math.max(smooth(bank) * Cfg.strength.bank, veil * Cfg.strength.veil)
end

-- The marks and grain in that sand, as a factor on its colour: long across
-- the road and short along it, as they lie in the desert.
local function ripple(d: number, cx: number, cy: number): number
	return 1 + Cfg.bankRipple * (1.4 * math.noise(d * 0.45, cx * 24, cy * 24) + 0.9 * math.noise(d * 0.25, cx * 5, cy * 5 + 9) + 0.8 * math.noise(d * 9, cx * 90, cy * 90))
end

local function paint(kind: string): EditableImage?
	local shoulder, highway = kind == "shoulder", kind == "highway"
	local size: Vector2 = if shoulder then Cfg.shoulderSize else Cfg.size
	local widthM = if shoulder then Cfg.shoulderM else Cfg.widthM
	local w, h = size.X, size.Y
	local image = AssetService:CreateEditableImage({ Size = size })
	if not image then
		return nil -- the device's budget for these is spent
	end
	local rng = Random.new(41)
	local S = Cfg.strength
	local mPerPx = widthM / w
	local laneM = Cfg.widthM / Cfg.lanes
	local lines: { Line } = {}
	local across: { Cross } = {}
	local sandy: { Line } = {}
	if not shoulder then
		lines = skids(rng)
		for _, line in cracks(rng) do
			table.insert(lines, line)
		end
		across = crossCracks(rng)
	end
	if highway then
		sandy = sandTracks(rng)
	end

	-- What does not change along the road, once per column.
	local track, oil, edge = table.create(w, 0), table.create(w, 0), table.create(w, 0)
	local film = table.create(w, 0) -- dust between the wheel tracks
	local ghost = table.create(w, 0) -- the old paint of a lane line
	local solid = table.create(w, false) -- under a solid edge line
	for x = 1, w do
		local m = (x - 0.5) * mPerPx
		local off = math.abs((m % laneM) - laneM / 2)
		if not shoulder then
			track[x] = math.exp(-((off - Cfg.trackHalfM) / Cfg.trackWidthM) ^ 2)
			oil[x] = math.exp(-(off / 0.3) ^ 2)
			edge[x] = math.min(m, Cfg.widthM - m) / Cfg.sandWidthM
		end
		if highway then
			film[x] = S.film * (1 - track[x]) * (1.3 - 0.9 * m / widthM)
			local line = math.round(m / laneM)
			if line >= 1 and line < Cfg.lanes then
				ghost[x] = math.clamp((0.24 - math.abs(m - line * laneM)) / 0.06, 0, 1)
			end
			local e = math.min(m, widthM - m)
			solid[x] = math.abs(e - Cfg.edgeLineM) < Cfg.edgeLineWidthM / 2
		end
	end

	local ROWS = 4 -- 16 until every load paints it (2026-12-25)
	local black, dusty = table.create(w, 0), table.create(w, 0)
	local rubber, sand, dirt, old, bare = Cfg.rubber, Cfg.sand, Cfg.dirt, Cfg.paint, Cfg.asphalt
	for top = 0, h - 1, ROWS do
		local pixels = buffer.create(w * ROWS * 4)
		for row = 0, ROWS - 1 do
			local v = (top + row) / h
			local alongM = v * Cfg.lengthM
			local cx, cy = math.cos(v * TURN), math.sin(v * TURN)
			table.clear(black)
			table.clear(dusty)
			drawLines(lines, alongM, mPerPx, w, black, 3)
			drawLines(sandy, alongM, mPerPx, w, dusty, 1)
			for _, c in across do
				local off = (alongM - c.alongM + Cfg.lengthM / 2) % Cfg.lengthM - Cfg.lengthM / 2
				if math.abs(off) < 2.5 then
					local n = #c.at
					for i, y in c.at do
						local cover = 1.5 - math.abs(off - y) / Cfg.crossCrackHalfM
						if cover > 0 then
							local x = c.first + i - 1
							local ends = math.min(1, i / 40, (n - i) / 40)
							black[x] = math.max(black[x] or 0, math.min(1, cover) * c.strength * ends)
						end
					end
				end
			end
			-- How much each lane's tracks and drip line show here.
			local wear = 0.8 + 0.5 * math.noise(cx * 3, cy * 3, 4.5)
			local reach = bankReach(v)
			-- 1 along a dash and a hand's width past its ends, 0 in the gaps.
			local dashAt = (alongM + Cfg.dashStepM / 2) % Cfg.dashStepM - Cfg.dashStepM / 2 - Cfg.dashM / 2
			local onDash = math.clamp((Cfg.dashM / 2 + 0.3 - math.abs(dashAt)) / 0.3, 0, 1)
			for x = 1, w do
				local m = (x - 0.5) * mPerPx
				local slow = math.noise(m * 0.16, cx * 5, cy * 5) + 0.5 * math.noise(m * 0.6, cx * 19, cy * 19)
				-- Bottom to top, colours already multiplied by their cover.
				local a, r, g, b = 0, 0, 0, 0
				if solid[x] then
					local flaked = 0.3 * math.noise(cx * 2, cy * 2, 1.3)
						+ math.noise(m * 5, cx * 28, cy * 28)
						+ 0.5 * math.noise(m * 14, cx * 80, cy * 80)
					a = S.flake * math.clamp((flaked - 0.3) * 5, 0, 1)
					r, g, b = bare.R * a, bare.G * a, bare.B * a
				elseif onDash > 0 and ghost[x] > 0 then
					a = S.ghost * ghost[x] * onDash * math.clamp(0.7 + 1.6 * math.noise(m * 6, cx * 60, cy * 60), 0, 1)
					r, g, b = old.R * a, old.G * a, old.B * a
				end
				local dark = track[x] * S.wheelTrack * wear + oil[x] * S.oil * (0.6 + slow) + S.blotch * math.max(0, slow) + S.grain * rng:NextNumber()
				dark = math.clamp(math.max(dark, black[x] or 0), 0, 0.85)
				a, r, g, b = dark + a * (1 - dark), rubber.R * dark + r * (1 - dark), rubber.G * dark + g * (1 - dark), rubber.B * dark + b * (1 - dark)
				local dust, tone = 0, 1
				if highway then
					local patch = S.dirt * math.clamp((math.noise(m * 0.3, cx * 7, cy * 7 + 20) + 0.35 * math.noise(m * 1.6, cx * 34, cy * 34) - 0.3) * 4, 0, 1)
					if patch > 0 then
						a, r, g, b = patch + a * (1 - patch), dirt.R * patch + r * (1 - patch), dirt.G * patch + g * (1 - patch), dirt.B * patch + b * (1 - patch)
					end
					dust = math.max(film[x] * math.clamp(0.7 + 1.5 * slow, 0, 1.4), dusty[x] or 0)
					local inner = widthM - m
					if m < 5 then
						dust = math.max(dust, blown(Cfg.shoulderM + m, v, reach))
						tone = ripple(Cfg.shoulderM + m, cx, cy)
					elseif inner < 1.2 then
						local foot = 0.3 + 0.7 * math.max(0, math.noise(cx * 9, cy * 9, 11) + 0.2)
						dust = math.max(dust, S.kerbFoot * math.clamp((foot - inner) / 0.35 + 0.5 + 0.8 * math.noise(m * 3, cx * 40, cy * 40), 0, 1))
					end
				elseif shoulder then
					dust, tone = blown(m, v, reach), ripple(m, cx, cy)
				elseif edge[x] < 1.6 then
					local out = edge[x] + 0.9 * math.noise(m * 1.3, cx * 24, cy * 24) - 0.1
					dust = S.sand * math.clamp(1 - out, 0, 1)
				end
				local lit = dust * tone
				a, r, g, b = dust + a * (1 - dust), sand.R * lit + r * (1 - dust), sand.G * lit + g * (1 - dust), sand.B * lit + b * (1 - dust)
				local i = (row * w + x - 1) * 4
				local k = if a > 0 then 255 / a else 0
				buffer.writeu8(pixels, i, math.min(255, r * k))
				buffer.writeu8(pixels, i + 1, math.min(255, g * k))
				buffer.writeu8(pixels, i + 2, math.min(255, b * k))
				buffer.writeu8(pixels, i + 3, math.floor(a * 255))
			end
		end
		image:WritePixelsBuffer(Vector2.new(0, top), Vector2.new(w, ROWS), pixels)
		if not shoulder or top % (ROWS * 8) == 0 then
			task.wait() -- a frame per strip, so the load never hitches
		end
	end
	return image
end

-- The LIGHT slider, 0 to 1. Each Texture goes from what it always shows (its
-- Rest attribute, the server's) to all of it.
local slider = 0
local pictures: { [string]: Content } = {}
local begun: { [string]: boolean } = {}

local function wear(inst: Instance)
	if inst:IsA("Texture") then
		local picture = pictures[inst:GetAttribute(Cfg.KIND) :: any]
		if picture then
			inst.TextureContent = picture
			local rest = tonumber(inst:GetAttribute(Cfg.REST)) or 0
			inst.Transparency = (1 - rest) * (1 - slider)
		end
	end
end
local function wearAll()
	for _, inst in CollectionService:GetTagged(Cfg.TAG) do
		wear(inst)
	end
end

local function start(kinds: { string })
	local due: { string } = {}
	for _, kind in kinds do
		if not begun[kind] then
			begun[kind] = true
			table.insert(due, kind)
		end
	end
	if #due == 0 then
		return
	end
	task.spawn(function()
		for _, kind in due do
			local ok, image = pcall(paint, kind)
			if ok and image then
				pictures[kind] = Content.fromObject(image)
				wearAll()
			else
				warn(`[RoadWear] {kind} left bare: {if ok then "no image budget" else image}`)
			end
		end
	end)
end

CollectionService:GetInstanceAddedSignal(Cfg.TAG):Connect(wear)

function RoadWear.set(share: number)
	slider = math.clamp(share, 0, 1)
	-- The shoulder first: it is small, and bare it looks the least finished.
	start({ "shoulder", "highway" })
	if slider > 0 or math.max(Cfg.rest.lot, Cfg.rest.city) > 0 then
		start({ "plain" })
	end
	wearAll()
end

return RoadWear
