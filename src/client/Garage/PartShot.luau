--!strict
-- Where the garage's camera stands for one part of a car's body kit (a shot with
-- `part`, GarageConfig.shots): looking at the middle of that part and as near as
-- its size lets it, on every car alike. Shots by hand were set on the Kamri and
-- only roughly right on the other eight (the owner, 2026-12-27: "refine and
-- adjust all viewing angles for each edit/part to make sure it is viewed at the
-- optimal angle").
--
-- The part's box is read off the car's and the kit's data, not off the car: a
-- bumper is looked at in the same place whether it is on, cut or gone.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))

local PartShot = {}

-- A box, in metres, in the car's own space (x its right, y up, z its tail).
export type Box = { mid: Vector3, half: Vector3 }

local boxes: { [string]: Box } = {}
local none: { [string]: boolean } = {}

-- The box of a panel (Shared StreetKits/Menu `panels`), or of them all (BODY);
-- nil: this car has none.
local BODY = "body"
local function boxOf(carId: string, id: string): Box?
	local key = `{carId}/{id}`
	local known = boxes[key]
	if known or none[key] then
		return known
	end
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	local function take(piece: any)
		local at, size = piece.offsetM, piece.sizeM
		local mid, half = Vector3.new(at[1], at[2], at[3]), Vector3.new(size[1], size[2], size[3]) / 2
		lo, hi = lo:Min(mid - half), hi:Max(mid + half)
	end
	local kit = CarMods.kitOf(carId)
	for _, panel in CarMods.panels(carId) do
		if panel.id ~= id and id ~= BODY then
			continue
		end
		for _, name in panel.pieces do
			local own = if kit then kit.pieces[name] else nil
			if own then
				take(own)
			end
		end
		for _, piece in ConfigLoader.entry(carId).body.pieces do
			if table.find(panel.pieces, piece.name) then
				take(piece)
			end
		end
	end
	if lo.X > hi.X then
		none[key] = true
		return nil
	end
	local box: Box = { mid = (lo + hi) / 2, half = (hi - lo) / 2 }
	boxes[key] = box
	return box
end

-- What a shot is of: the part's box, or one corner of it (`corner`: x -1 its left
-- to 1 its right, as wide as `cornerM`; the whole length of the piece that way).
function PartShot.box(carId: string, sh: GarageConfig.Shot): Box?
	local box = if sh.part then boxOf(carId, sh.part) else nil
	local corner = sh.corner
	-- (Both flanks' box put the middle of the picture inside the car: the Kamri's
	-- rear door strips stood behind the menu.)
	if box and sh.near and box.half.X > math.abs(box.mid.X) then
		corner = math.sign(math.sin(math.rad(sh.faceDeg)))
	end
	if box and corner then
		local half = math.min(GarageConfig.partShot.cornerM / 2, box.half.X)
		return {
			mid = box.mid + Vector3.new(corner * (box.half.X - half), 0, 0),
			half = Vector3.new(half, box.half.Y, box.half.Z),
		}
	end
	return box
end

-- A shot as this car takes it: a `near` part that is on the far side alone (the
-- Krown Vik Fleet's pillar light) is looked at from there.
local turned: { [string]: GarageConfig.Shot } = {}
function PartShot.on(carId: string?, key: string): GarageConfig.Shot?
	local sh = GarageConfig.shots[key]
	local box = if carId and sh and sh.near and sh.part then boxOf(carId, sh.part) else nil
	if not box or math.abs(box.mid.X) <= box.half.X or box.mid.X * math.sin(math.rad(sh.faceDeg)) > 0 then
		return sh
	end
	local known: GarageConfig.Shot? = turned[key]
	if known then
		return known
	end
	local other = table.clone(sh)
	other.faceDeg = 360 - sh.faceDeg
	turned[key] = other
	return other
end

-- Where the eye looks (in the car's space, metres) and from how far, for the box
-- to stand in the middle of the room between the menus and take `fill` of it;
-- `tanH` and `tanV` are the lens's. As the eye sees it: a near corner is drawn
-- larger, so the middle of the picture is not the middle of the box.
local ROUNDS = 5
function PartShot.frame(box: Box, sh: GarageConfig.Shot, tanH: number, tanV: number): (Vector3, number)
	local P = GarageConfig.partShot
	local face, up = math.rad(sh.faceDeg), math.rad(sh.upDeg or 0)
	local toEye = Vector3.new(math.sin(face) * math.cos(up), math.sin(up), -math.cos(face) * math.cos(up))
	local right = Vector3.yAxis:Cross(toEye).Unit
	local top = toEye:Cross(right)
	local fill = sh.fill or 1
	local wide, tall = tanH * P.roomW * fill, tanV * P.roomH * fill
	local aim, d = Vector3.zero, P.farM
	for _ = 1, ROUNDS do
		local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
		for i = 0, 7 do
			local corner = Vector3.new(if i % 2 == 0 then -1 else 1, if i // 2 % 2 == 0 then -1 else 1, if i // 4 == 0 then -1 else 1)
			local at = box.half * corner - aim
			local away = math.max(d - at:Dot(toEye), 0.2)
			local x, y = at:Dot(right) / away, at:Dot(top) / away
			x0, x1, y0, y1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y)
		end
		aim += (right * (x0 + x1) + top * (y0 + y1)) / 2 * d
		d = math.clamp(d * math.max((x1 - x0) / 2 / wide, (y1 - y0) / 2 / tall), P.nearM, P.farM)
	end
	return box.mid + aim, d
end

return PartShot
