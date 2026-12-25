--!strict
-- The shapes the meet is built from (Meet.luau, MeetCafe.luau): boxes and
-- cylinders in the bay's own frame, and the Najdi details that repeat on
-- every plastered wall there (2026-12-26).
--
-- Everything is a plain part. A crenel is one box turned on its corner with
-- its lower half inside the wall; a triangular vent is the same box in a dark
-- colour with its lower half behind a plaster band. So a stepped, pierced
-- parapet costs one part a tooth, with no mesh, no union and no download.
local Build = require(script.Parent.Build)
local AssetRegistry = require(script.Parent.AssetRegistry)

local MeetKit = {}

export type BoxOpts = {
	collide: boolean?,
	shadow: boolean?,
	turn: CFrame?, -- extra rotation about the box's centre
	transparency: number?,
}

export type Kit = {
	s: (m: number) -> number,
	mps: number,
	rng: Random,
	at: (x: number, y: number, z: number) -> CFrame,
	-- A box by its centre in x and z and its foot in y, metres.
	box: (parent: Instance, name: string, x: number, y0: number, z: number, sx: number, sy: number, sz: number, colour: Color3, material: Enum.Material, o: BoxOpts?) -> Part,
	-- A cylinder between two points of the bay's frame, metres.
	rod: (parent: Instance, name: string, a: Vector3, b: Vector3, diameterM: number, colour: Color3, material: Enum.Material, shadow: boolean?) -> Part,
	-- A tooth row along the top of a wall, from one end to the other.
	crenels: (parent: Instance, a: Vector3, b: Vector3, sizeM: number, pitchM: number, depthM: number, colour: Color3) -> (),
	-- A row of triangular vents over a band, on a face whose outside is
	-- `out` (a unit vector in the bay's frame).
	vents: (parent: Instance, a: Vector3, b: Vector3, out: Vector3, pitchM: number, hole: Color3, band: Color3) -> (),
	-- A stone-kerbed bed with shrubs and stones in it.
	bed: (parent: Instance, x0: number, z0: number, x1: number, z1: number, shrubs: number, kerb: Color3, fill: Color3) -> (),
	shrub: (parent: Instance, x: number, y: number, z: number, scale: number) -> (),
	prop: (parent: Instance, key: string, x: number, y: number, z: number, scale: number, yawDeg: number, shadow: boolean) -> Model?,
}

local SHRUBS = { "grassA", "grassB", "grassC", "grassD", "grassE" }

-- The plaster every wall of the meet wears: sun-baked mud plaster.
MeetKit.PLASTER = Enum.Material.Plaster

function MeetKit.new(bay: CFrame, s: (m: number) -> number, mps: number, seed: number, rock: Color3): Kit
	local rng = Build.rng(seed)

	local function at(x: number, y: number, z: number): CFrame
		return bay * CFrame.new(s(x), s(y), s(z))
	end

	local function box(parent: Instance, name: string, x: number, y0: number, z: number, sx: number, sy: number, sz: number, colour: Color3, material: Enum.Material, o: BoxOpts?): Part
		local opts: BoxOpts = o or {}
		return Build.part({
			name = name,
			size = Vector3.new(s(sx), s(sy), s(sz)),
			cframe = at(x, y0 + sy / 2, z) * (opts.turn or CFrame.identity),
			color = colour,
			material = material,
			parent = parent,
			collide = opts.collide,
			castShadow = opts.shadow,
			transparency = opts.transparency,
		})
	end

	local function rod(parent: Instance, name: string, a: Vector3, b: Vector3, diameterM: number, colour: Color3, material: Enum.Material, shadow: boolean?): Part
		local d = b - a
		local mid = (a + b) / 2
		-- A cylinder's axis is its X.
		local x = d.Unit
		local up = if math.abs(x.Y) > 0.99 then Vector3.zAxis else Vector3.yAxis
		local z = x:Cross(up).Unit
		local part = Build.part({
			name = name,
			size = Vector3.new(s(d.Magnitude), s(diameterM), s(diameterM)),
			cframe = bay * CFrame.fromMatrix(Vector3.new(s(mid.X), s(mid.Y), s(mid.Z)), x, z:Cross(x), z),
			color = colour,
			material = material,
			parent = parent,
			castShadow = shadow,
		})
		part.Shape = Enum.PartType.Cylinder
		return part
	end

	-- A square turned on its corner, standing in the plane of the wall that
	-- runs along `dir`.
	local function diamond(parent: Instance, name: string, p: Vector3, dir: Vector3, sizeM: number, depthM: number, colour: Color3, material: Enum.Material): Part
		local out = dir:Cross(Vector3.yAxis)
		return Build.part({
			name = name,
			size = Vector3.new(s(sizeM), s(sizeM), s(depthM)),
			cframe = bay * CFrame.fromMatrix(Vector3.new(s(p.X), s(p.Y), s(p.Z)), dir, Vector3.yAxis, out) * CFrame.Angles(0, 0, math.pi / 4),
			color = colour,
			material = material,
			parent = parent,
		})
	end

	local function along(a: Vector3, b: Vector3, pitchM: number, each: (p: Vector3, dir: Vector3) -> ())
		local d = b - a
		local n = math.max(1, math.floor(d.Magnitude / pitchM))
		for i = 0, n - 1 do
			each(a + d * ((i + 0.5) / n), d.Unit)
		end
	end

	local function crenels(parent: Instance, a: Vector3, b: Vector3, sizeM: number, pitchM: number, depthM: number, colour: Color3)
		along(a, b, pitchM, function(p, dir)
			diamond(parent, "Crenel", p, dir, sizeM, depthM, colour, MeetKit.PLASTER)
		end)
	end

	local function vents(parent: Instance, a: Vector3, b: Vector3, out: Vector3, pitchM: number, hole: Color3, band: Color3)
		along(a, b, pitchM, function(p, dir)
			diamond(parent, "Vent", p, dir, 0.32, 0.05, hole, Enum.Material.SmoothPlastic)
		end)
		local d = b - a
		local mid = (a + b) / 2 + out * 0.03
		local alongX = math.abs(d.X) > math.abs(d.Z)
		local len = d.Magnitude
		box(parent, "VentBand", mid.X, mid.Y - 0.25, mid.Z, if alongX then len else 0.1, 0.25, if alongX then 0.1 else len, band, MeetKit.PLASTER)
	end

	local function prop(parent: Instance, key: string, x: number, y: number, z: number, scale: number, yawDeg: number, shadow: boolean): Model?
		local model = AssetRegistry.place(key, at(x, y, z) * CFrame.Angles(0, math.rad(yawDeg), 0), scale, mps, parent, shadow)
		-- The pack's boulders are blue-grey; here they are the desert's stone.
		if model and (key == "rockA" or key == "rockB") then
			for _, d in model:GetDescendants() do
				if d:IsA("MeshPart") then
					d.TextureID = ""
					d.Color = rock
					d.Material = Enum.Material.Sandstone
				end
			end
		end
		return model
	end

	local function shrub(parent: Instance, x: number, y: number, z: number, scale: number)
		prop(parent, SHRUBS[rng:NextInteger(1, #SHRUBS)], x, y, z, scale, rng:NextNumber(0, 360), false)
	end

	local function bed(parent: Instance, x0: number, z0: number, x1: number, z1: number, shrubs: number, kerb: Color3, fill: Color3)
		local cx, cz, w, d = (x0 + x1) / 2, (z0 + z1) / 2, x1 - x0, z1 - z0
		local k, h = 0.2, 0.34
		box(parent, "BedFill", cx, 0, cz, w - k, 0.24, d - k, fill, Enum.Material.Sand)
		for _, side in { -1, 1 } do
			box(parent, "BedKerb", cx + side * (w - k) / 2, 0, cz, k, h, d, kerb, Enum.Material.Limestone)
			box(parent, "BedKerb", cx, 0, cz + side * (d - k) / 2, w - 2 * k, h, k, kerb, Enum.Material.Limestone)
		end
		for _ = 1, shrubs do
			shrub(parent, rng:NextNumber(x0 + 0.6, x1 - 0.6), 0.2, rng:NextNumber(z0 + 0.6, z1 - 0.6), rng:NextNumber(0.55, 1))
		end
		if shrubs >= 4 then
			prop(parent, "rockB", rng:NextNumber(x0 + 0.8, x1 - 0.8), 0.18, rng:NextNumber(z0 + 0.8, z1 - 0.8), rng:NextNumber(0.4, 0.7), rng:NextNumber(0, 360), false)
		end
	end

	return {
		s = s,
		mps = mps,
		rng = rng,
		at = at,
		box = box,
		rod = rod,
		crenels = crenels,
		vents = vents,
		bed = bed,
		shrub = shrub,
		prop = prop,
	}
end

-- A SurfaceGui on one face. glow 0 shades with the part it is on; over 0 it
-- is lit from behind, at that brightness, whatever the hour.
function MeetKit.face(part: BasePart, face: Enum.NormalId, pps: number, glow: number): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps
	gui.LightInfluence = if glow > 0 then 0 else 1
	gui.Brightness = math.max(glow, 1)
	gui.MaxDistance = 900
	gui.Adornee = part
	gui.Parent = part
	return gui
end

function MeetKit.label(parent: Instance, text: string, x: number, y: number, w: number, h: number, colour: Color3, font: Enum.Font): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromScale(x, y)
	l.Size = UDim2.fromScale(w, h)
	l.Text = text
	l.TextScaled = true
	l.Font = font
	l.TextColor3 = colour
	l.Parent = parent
	return l
end

function MeetKit.rect(parent: Instance, x: number, y: number, w: number, h: number, colour: Color3, transparency: number?): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromScale(w, h)
	f.BackgroundColor3 = colour
	f.BackgroundTransparency = transparency or 0
	f.Parent = parent
	return f
end

-- A painted square on its corner, centred at (x, y), `px` pixels a side.
function MeetKit.spot(parent: Instance, x: number, y: number, px: number, colour: Color3): Frame
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(x, y)
	f.Size = UDim2.fromOffset(px, px)
	f.Rotation = 45
	f.BackgroundColor3 = colour
	f.Parent = parent
	return f
end

return MeetKit
