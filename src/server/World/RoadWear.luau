--!strict
-- Lays the empty Textures the clients' road wear goes in (Shared
-- RoadWearConfig): one on the top of every asphalt slab of the highway, its
-- pad and the city's streets, and on the highway's shoulders and edge lines. Sizes and offsets are worked out here so the
-- wheel tracks run down the middle of each lane and carry on from one slab
-- to the next.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cfg = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RoadWearConfig"))

local RoadWear = {}

-- `lanes`: how many of the picture's lanes the slab's width shows. `rest`:
-- how much of it shows without the LIGHT slider.
local function lay(part: BasePart, lanes: number, mps: number, shift: number, rest: number)
	local alongX = part.Size.X > part.Size.Z
	local width = if alongX then part.Size.Z else part.Size.X
	local along = if alongX then part.Size.X else part.Size.Z
	local tileAcross = width * Cfg.lanes / lanes
	local tileAlong = Cfg.lengthM / mps
	local start = (if alongX then part.Position.X else part.Position.Z) - along / 2
	local t = Instance.new("Texture")
	t.Name = "RoadWear"
	t.Face = Enum.NormalId.Top
	t.Transparency = 1 -- the clients show it, once they have painted it
	t:SetAttribute(Cfg.REST, rest)
	t:SetAttribute(Cfg.KIND, "plain")
	t.Rotation = if alongX then 90 else 0
	t.StudsPerTileU = tileAcross
	t.StudsPerTileV = tileAlong
	-- A plain part counts the picture from its corner; a slab with a corner
	-- cut out of it (a union, at the roundabouts) from its middle.
	if part:IsA("UnionOperation") then
		t.OffsetStudsU = width / 2
		start += along / 2
	end
	-- Minus: an offset moves the picture along, so a slab further on needs it
	-- moved back. With a plus every line broke off at each slab's end (seen
	-- from above, 2026-12-25).
	t.OffsetStudsV = -(start + shift) % tileAlong
	CollectionService:AddTag(t, Cfg.TAG)
	t.Parent = part
end

-- The highway's own pictures are drawn from the road's outer edge inwards
-- and in the direction of travel, so each lies on its slab by where that is
-- in the world: the paint falls under the dashes, and the sand runs from the
-- shoulder over the edge line into the first lane without a break.
--
-- On a top face an unturned Texture counts from the slab's +X, +Z corner
-- towards -X, -Z, and one turned by 180 from the -X, -Z corner the other way;
-- an offset is added to the count (measured in Studio, 2026-12-25). The right
-- carriageway's outer edge is its +X one and it runs to -Z: unturned. The
-- left one is the other way about: turned.
local function layHighway(part: BasePart, kind: string, widthM: number, outerX: number, mps: number, rest: number)
	-- All of it by the end of the old road.
	local road = workspace:FindFirstChild("Road")
	local back = (road and road:GetAttribute("BackStuds") :: any) or 0
	if back > 0 then
		rest += (1 - rest) * math.clamp(part.Position.Z / back, 0, 1)
	end
	local right = outerX > 0
	local pos, size = part.Position, part.Size
	local tileU, tileV = widthM / mps, Cfg.lengthM / mps
	local t = Instance.new("Texture")
	t.Name = "RoadWear"
	t.Face = Enum.NormalId.Top
	t.Transparency = 1
	t:SetAttribute(Cfg.REST, rest)
	t:SetAttribute(Cfg.KIND, kind)
	t.StudsPerTileU = tileU
	t.StudsPerTileV = tileV
	-- A slab with a corner cut out of it (a union, where the highway meets the
	-- first roundabout) counts from its middle, not its corner, and that is
	-- the middle of what is left: its Position stays where the whole slab's
	-- was (10 m off, seen as paint between the dashes).
	local halfX, halfZ = size.X / 2, size.Z / 2
	if part:IsA("UnionOperation") then
		halfX, halfZ = 0, 0
		pos = part.ExtentsCFrame.Position
	end
	if right then
		t.OffsetStudsU = (outerX - (pos.X + halfX)) % tileU
		t.OffsetStudsV = -(pos.Z + halfZ) % tileV
	else
		t.Rotation = 180
		t.OffsetStudsU = ((pos.X - halfX) - outerX) % tileU
		-- A dash's length on, because it is counted from the dash's far end
		-- here, and three steps more so the two sides do not match.
		local shift = (Cfg.dashM + 3 * Cfg.dashStepM) / mps
		t.OffsetStudsV = ((pos.Z - halfZ) + shift) % tileV
	end
	CollectionService:AddTag(t, Cfg.TAG)
	t.Parent = part
end

function RoadWear.lay(world: Instance, mps: number): number
	local count = 0
	local function each(root: Instance?, name: string, lanes: number, rest: number)
		if not root then
			return
		end
		for _, inst in root:GetDescendants() do
			if inst:IsA("BasePart") and inst.Name == name then
				-- The far carriageway shows another stretch of the picture.
				lay(inst, lanes, mps, if inst.Position.X > 0 then 0 else 170, rest)
				count += 1
			end
		end
	end
	local road = workspace:FindFirstChild("Road")
	local halfWidth = (road and road:GetAttribute("HalfWidthStuds") :: any) or 0
	local function highway(root: Instance?, name: string, kind: string, widthM: number, rest: number)
		if not root then
			return
		end
		for _, inst in root:GetDescendants() do
			if inst:IsA("BasePart") and inst.Name == name then
				local side = if inst.Position.X > 0 then 1 else -1
				-- A shoulder is counted from its own outer edge (it stands
				-- further out beside the lot), the rest from the asphalt's.
				local outerX = if kind == "shoulder" then inst.Position.X + side * inst.Size.X / 2 else side * halfWidth
				layHighway(inst, kind, widthM, outerX, mps, rest)
				count += 1
			end
		end
	end
	highway(road and road:FindFirstChild("Surface"), "Asphalt", "highway", Cfg.widthM, Cfg.rest.highway)
	highway(road and road:FindFirstChild("Shoulders"), "Shoulder", "shoulder", Cfg.shoulderM, Cfg.rest.shoulder)
	-- The solid lines lie on the asphalt, so they need the picture too: dust
	-- runs over them, and where it says so they have flaked.
	highway(workspace:FindFirstChild("RoadDetail"), "EdgeLine", "highway", Cfg.widthM, Cfg.rest.line)
	-- One picture across a wing (48 m): a seam in the middle of it was a
	-- stripe of sand down the lot.
	each(road and road:FindFirstChild("TransitionPad"), "PadWing", 6, Cfg.rest.lot)
	each(road, "Bay", 6, Cfg.rest.lot)
	local city = world:FindFirstChild("City")
	local streets = city and city:FindFirstChild("Streets")
	each(streets, "Asphalt", 3.5, Cfg.rest.city) -- three lanes and the parking lane
	each(streets, "SideStreet", 2, Cfg.rest.city)
	return count
end

return RoadWear
