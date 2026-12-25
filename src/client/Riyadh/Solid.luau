--!strict
-- Shapes for the far skyline, cut on this machine with GeometryService.
--
-- Everything is in metres, in the tower's own frame: the ground at y = 0, x
-- to the north (the left, seen from the road), the front toward -z. Shapes
-- are cut near the origin and moved out afterwards, since cutting three
-- kilometres away loses precision. `put` gives a shape its look and place.
local GeometryService = game:GetService("GeometryService")

local Solid = {}

export type Plane = { at: Vector3, out: Vector3 } -- everything past `at` toward `out` goes

export type Site = {
	frame: CFrame, -- studs
	parent: Instance,
}

export type Look = {
	name: string, -- LightMix.kinds goes by it
	color: Color3,
	material: Enum.Material?,
	variant: string?,
	transparency: number?,
}

local S = 1 / 0.28 -- studs per metre
local REACH_M = 520 -- a cutting block's side: over the tallest tower

function Solid.setScale(mps: number)
	S = 1 / mps
end

local OPTIONS = {
	SplitApart = false,
	RenderFidelity = Enum.RenderFidelity.Precise,
	CollisionFidelity = Enum.CollisionFidelity.Box,
}

local function toStuds(cf: CFrame): CFrame
	return cf.Rotation + cf.Position * S
end

local function raw(size: Vector3, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = size * S
	p.CFrame = toStuds(cf)
	return p
end

function Solid.block(size: Vector3, cf: CFrame): BasePart
	return raw(size, cf)
end

function Solid.ball(diameter: number, at: Vector3): BasePart
	local p = raw(Vector3.one * diameter, CFrame.new(at))
	p.Shape = Enum.PartType.Ball
	return p
end

-- Standing up, its foot at `at`.
function Solid.drum(radius: number, height: number, at: Vector3): BasePart
	local p = raw(Vector3.new(height, radius * 2, radius * 2), CFrame.new(at + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2))
	p.Shape = Enum.PartType.Cylinder
	return p
end

-- Lying down, along z.
function Solid.log(radius: number, length: number, at: Vector3): BasePart
	local p = raw(Vector3.new(length, radius * 2, radius * 2), CFrame.new(at) * CFrame.Angles(0, math.pi / 2, 0))
	p.Shape = Enum.PartType.Cylinder
	return p
end

function Solid.union(parts: { BasePart }): BasePart
	if #parts == 1 then
		return parts[1]
	end
	-- What comes back keeps the first part's position, so the most central
	-- one goes first: a part is culled by where it says it is.
	local sum = Vector3.zero
	for _, p in parts do
		sum += p.Position
	end
	local mid, best = sum / #parts, 1
	for i, p in parts do
		if (p.Position - mid).Magnitude < (parts[best].Position - mid).Magnitude then
			best = i
		end
	end
	local rest = table.clone(parts)
	local first = table.remove(rest, best) :: BasePart
	return GeometryService:UnionAsync(first, rest, OPTIONS)[1] :: BasePart
end

-- What a and every one of the others share. One at a time: given several,
-- IntersectAsync keeps what a shares with any of them.
function Solid.both(a: BasePart, others: { BasePart }): BasePart
	for _, o in others do
		a = GeometryService:IntersectAsync(a, { o }, OPTIONS)[1] :: BasePart
	end
	return a
end

function Solid.minus(a: BasePart, others: { BasePart }): BasePart
	return GeometryService:SubtractAsync(a, others, OPTIONS)[1] :: BasePart
end

-- A block standing on the ground with everything past each plane cut away:
-- any faceted tower.
function Solid.carve(size: Vector3, planes: { Plane }): BasePart
	local tools: { BasePart } = {}
	for i, p in planes do
		local out = p.out.Unit
		local up = if math.abs(out.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis
		tools[i] = raw(Vector3.one * REACH_M, CFrame.lookAlong(p.at + out * (REACH_M / 2), out, up))
	end
	return Solid.minus(raw(size, CFrame.new(0, size.Y / 2, 0)), tools)
end

-- A convex outline seen from the front, `depth` thick. The points go round
-- clockwise or not, either way.
function Solid.outline(points: { Vector2 }, depth: number, z: number?): BasePart
	local min, max, mid = points[1], points[1], Vector2.zero
	for _, p in points do
		min, max, mid = min:Min(p), max:Max(p), mid + p / #points
	end
	local tools: { BasePart } = {}
	for i, a in points do
		local b = points[i % #points + 1]
		local along = b - a
		-- An edge on the box itself needs no cut.
		if along.Magnitude > 0.01 and math.min(math.abs(along.X), math.abs(along.Y)) > 0.01 then
			local out = Vector2.new(along.Y, -along.X).Unit
			if out:Dot(mid - a) > 0 then
				out = -out
			end
			local at = (a + b) / 2 + out * (REACH_M / 2)
			table.insert(tools, raw(Vector3.new(REACH_M, REACH_M, depth + 20), CFrame.new(at.X, at.Y, z or 0) * CFrame.Angles(0, 0, math.atan2(out.Y, out.X))))
		end
	end
	local size, c = max - min, (min + max) / 2
	local block = raw(Vector3.new(size.X, size.Y, depth), CFrame.new(c.X, c.Y, z or 0))
	return if #tools > 0 then Solid.minus(block, tools) else block
end

-- A line of light (or a beam) through a row of points.
function Solid.stroke(points: { Vector3 }, width: number, into: { BasePart }?): { BasePart }
	local list = into or {}
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dir = (b - a).Unit
		local up = if math.abs(dir.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
		-- A little long, so the corners close.
		table.insert(list, raw(Vector3.new(width, width, (b - a).Magnitude + width * 0.4), CFrame.lookAlong((a + b) / 2, dir, up)))
	end
	return list
end

function Solid.put(site: Site, part: BasePart, look: Look): BasePart
	part.Name = look.name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	if part:IsA("PartOperation") then
		part.UsePartColor = true
	end
	part.Color = look.color
	part.Material = look.material or Enum.Material.SmoothPlastic
	if look.variant then
		part.MaterialVariant = look.variant
	end
	part.Transparency = look.transparency or 0
	part.CFrame = site.frame * part.CFrame
	part.Parent = site.parent
	return part
end

return Solid
