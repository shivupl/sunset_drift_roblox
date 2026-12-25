--!strict
--!optimize 2
-- Paints the road's wear (Shared.RoadWearConfig has the why) into one
-- EditableImage and puts it in every Texture the server laid for it.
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

local function paint(): EditableImage?
	local w, h = Cfg.size.X, Cfg.size.Y
	local image = AssetService:CreateEditableImage({ Size = Cfg.size })
	if not image then
		return nil -- the device's budget for these is spent
	end
	local rng = Random.new(41)
	local S = Cfg.strength
	local mPerPx = Cfg.widthM / w
	local laneM = Cfg.widthM / Cfg.lanes
	local lines = skids(rng)
	for _, line in cracks(rng) do
		table.insert(lines, line)
	end
	local across = crossCracks(rng)

	-- What does not change along the road, once per column.
	local track, oil, edge = table.create(w, 0), table.create(w, 0), table.create(w, 0)
	for x = 1, w do
		local m = (x - 0.5) * mPerPx
		local off = math.abs((m % laneM) - laneM / 2)
		track[x] = math.exp(-((off - Cfg.trackHalfM) / Cfg.trackWidthM) ^ 2)
		oil[x] = math.exp(-(off / 0.3) ^ 2)
		edge[x] = math.min(m, Cfg.widthM - m) / Cfg.sandWidthM
	end

	local rubber, sand = Cfg.rubber, Cfg.sand
	local ROWS = 4 -- 16 until every load paints it (2026-12-25)
	local TURN = math.pi * 2
	local black = table.create(w, 0)
	for top = 0, h - 1, ROWS do
		local pixels = buffer.create(w * ROWS * 4)
		for row = 0, ROWS - 1 do
			local v = (top + row) / h
			local alongM = v * Cfg.lengthM
			local cx, cy = math.cos(v * TURN), math.sin(v * TURN)
			table.clear(black)
			for _, line in lines do
				local t = ((alongM - line.from) % Cfg.lengthM) / line.length
				if t < 1 then
					local at = line.at(t)
					-- In quickly, out slowly, and uneven on the way.
					local fade = math.min(1, t * 8, (1 - t) * 3) * (0.8 + 0.45 * math.noise(t * 25, line.streak))
					local a = line.strength * fade
					local first = math.max(1, math.floor((at - line.half * 1.6) / mPerPx))
					local last = math.min(w, math.ceil((at + line.half * 1.6) / mPerPx) + 1)
					for x = first, last do
						local d = math.abs((x - 0.5) * mPerPx - at) / line.half
						local cover = math.clamp(2.2 - d * 1.6, 0, 1) * a
						black[x] = math.max(black[x] or 0, cover)
					end
				end
			end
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
			for x = 1, w do
				local m = x * mPerPx
				local slow = math.noise(m * 0.16, cx * 5, cy * 5) + 0.5 * math.noise(m * 0.6, cx * 19, cy * 19)
				local dark = track[x] * S.wheelTrack * wear + oil[x] * S.oil * (0.6 + slow) + S.blotch * math.max(0, slow) + S.grain * rng:NextNumber()
				dark = math.clamp(math.max(dark, black[x] or 0), 0, 0.85)
				local dust = 0
				if edge[x] < 1.6 then
					local reach = edge[x] + 0.9 * math.noise(m * 1.3, cx * 24, cy * 24) - 0.1
					dust = S.sand * math.clamp(1 - reach, 0, 1)
				end
				-- Sand over rubber: one colour and one opacity for the two.
				local alpha = dust + dark * (1 - dust)
				local k = if alpha > 0 then dust / alpha else 0
				local i = (row * w + x - 1) * 4
				buffer.writeu8(pixels, i, math.floor((rubber.R + (sand.R - rubber.R) * k) * 255))
				buffer.writeu8(pixels, i + 1, math.floor((rubber.G + (sand.G - rubber.G) * k) * 255))
				buffer.writeu8(pixels, i + 2, math.floor((rubber.B + (sand.B - rubber.B) * k) * 255))
				buffer.writeu8(pixels, i + 3, math.floor(alpha * 255))
			end
		end
		image:WritePixelsBuffer(Vector2.new(0, top), Vector2.new(w, ROWS), pixels)
		task.wait() -- a frame per strip, so the load never hitches
	end
	return image
end

-- The LIGHT slider, 0 to 1. Each Texture goes from what it always shows (its
-- Rest attribute, the server's) to all of it.
local slider = 0
local begun = false
local function clearness(t: Texture): number
	local rest = tonumber(t:GetAttribute(Cfg.REST)) or 0
	return (1 - rest) * (1 - slider)
end
local function start()
	task.spawn(function()
		local ok, image = pcall(paint)
		if not ok or not image then
			warn(`[RoadWear] bare asphalt: {if ok then "no image budget" else image}`)
			return
		end
		local content = Content.fromObject(image)
		local function wear(inst: Instance)
			if inst:IsA("Texture") then
				inst.TextureContent = content
				inst.Transparency = clearness(inst)
			end
		end
		CollectionService:GetInstanceAddedSignal(Cfg.TAG):Connect(wear)
		for _, inst in CollectionService:GetTagged(Cfg.TAG) do
			wear(inst)
		end
	end)
end

function RoadWear.set(share: number)
	slider = math.clamp(share, 0, 1)
	if not begun and (slider > 0 or math.max(Cfg.rest.highway, Cfg.rest.lot, Cfg.rest.city) > 0) then
		begun = true
		start()
	end
	for _, inst in CollectionService:GetTagged(Cfg.TAG) do
		if inst:IsA("Texture") then
			inst.Transparency = clearness(inst)
		end
	end
end

return RoadWear
