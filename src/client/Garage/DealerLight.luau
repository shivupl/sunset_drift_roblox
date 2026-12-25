--!strict
-- Slides the dealership between its room as built and Shared.DealerLight's
-- (which has the why). GarageView opens it once the room is lit, tells it
-- each frame where the car stands, and closes it before it puts the world
-- back. At 0 nothing here is touched or built.
--
-- The mirror in the floor. Roblox has none, so the room and the car are built
-- a second time upside down under a floor that is a little see-through. A
-- thing's mirror picture cannot be made by turning it, except when its left
-- and right are alike: then turning it over about its length is the picture.
-- Boxes are, and so is a car but for its plate's letters.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("DealerLight"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local GarageThemes = require(Shared:WaitForChild("GarageThemes"))
local GarageInterior = require(script.Parent:WaitForChild("GarageInterior"))

local DealerLight = {}

local RING = 72 -- pieces of the platform's rim
local SYNC = 0.25 -- seconds between looks at the car's paint
local SETTLE = 0.15 -- after a piece is put on or taken off it

export type Garage = { folder: Folder, turntable: BasePart, viewFrame: CFrame }

type Near = { clock: number, latitude: number, brightness: number, exposure: number, ambient: Color3, outdoor: Color3, softness: number, diffuse: number }
type Tile = { part: BasePart, clear: number, gloss: number, material: Enum.Material }
type Scene = {
	room: Folder,
	lamps: { { light: Light, own: number, far: number } },
	lines: { [BasePart]: Color3 },
	tiles: { Tile },
	bed: { BasePart },
	aprons: { BasePart },
	rims: { BasePart },
	plate: Tile,
}
type Under = { part: BasePart, clear: number, guis: { SurfaceGui } }
type Car = { source: Model, model: Model, pairs: { { from: BasePart, to: BasePart } }, conns: { RBXScriptConnection }, dirtyAt: number? }

local player = Players.LocalPlayer
local garage: Garage? = nil
local lampsFolder: Folder? = nil
local near: Near? = nil
local scene: Scene? = nil
local mirror: Folder? = nil
local under: { Under } = {}
local lineCopies: { [BasePart]: Color3 } = {}
local car: Car? = nil
local coats: { [BasePart]: number } = {}
local coatOf: Model? = nil
local amount = 0
local lastSync = 0
local conn: RBXScriptConnection? = nil

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function mps(): number
	return ConfigLoader.current().units.metersPerStud
end

------------------------------------------------------------------------
-- The room's own numbers.
------------------------------------------------------------------------

local function tileOf(p: BasePart): Tile
	return { part = p, clear = p.Transparency, gloss = p.Reflectance, material = p.Material }
end

local function read(g: Garage): Scene?
	local room = GarageInterior.room()
	if not room then
		return nil
	end
	local s: Scene = { room = room, lamps = {}, lines = {}, tiles = {}, bed = {}, aprons = {}, rims = {}, plate = tileOf(g.turntable) }
	for _, d in room:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Name == "FloorTile" then
				table.insert(s.tiles, tileOf(d))
			elseif d.Name == "FloorBed" then
				table.insert(s.bed, d)
			elseif d.Name == "PlatformApron" then
				table.insert(s.aprons, d)
			elseif d.Name == "PlatformRim" then
				table.insert(s.rims, d)
			elseif Config.lines[d.Name] then
				s.lines[d] = d.Color
			end
		elseif d:IsA("SurfaceLight") and d.Parent and d.Parent.Name == "LightPanel" then
			table.insert(s.lamps, { light = d :: Light, own = d.Brightness, far = Config.panels })
		end
	end
	local folder = lampsFolder
	if folder then
		for _, d in folder:GetDescendants() do
			if d:IsA("Light") then
				table.insert(s.lamps, { light = d :: Light, own = d.Brightness, far = Config.fill })
			end
		end
	end
	return s
end

------------------------------------------------------------------------
-- The mirror.
------------------------------------------------------------------------

local function flip(v: Vector3): Vector3
	return Vector3.new(v.X, -v.Y, v.Z)
end

local function still(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
end

-- The height the floor mirrors about: the stone's top.
local function floorTop(s: Scene): number?
	local t = s.tiles[1]
	return if t then t.part.Position.Y + t.part.Size.Y / 2 else nil
end

-- The window's photograph, whose left is not its right: turned over it hangs
-- upside down and back to front, so its picture is read right to left.
local function turnPictures(p: BasePart)
	for _, d in p:GetDescendants() do
		if d:IsA("ImageLabel") and d.ScaleType == Enum.ScaleType.Stretch then
			local canvas = d:FindFirstAncestorOfClass("SurfaceGui")
			if canvas then
				local at, px = d.Position.X.Offset, Config.picturePx
				d.ImageRectOffset, d.ImageRectSize = Vector2.new(px.X, 0), Vector2.new(-px.X, px.Y)
				d.Position = UDim2.new(0, canvas.CanvasSize.X - at - d.Size.X.Offset, d.Position.Y.Scale, d.Position.Y.Offset)
			end
		end
	end
end

local function buildRoom(s: Scene, g: Garage, top: number): Folder
	local f = Instance.new("Folder")
	f.Name = "FloorMirror"
	table.clear(lineCopies)
	for _, d in s.room:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not Config.unseen[d.Name] and d.Position.Y > top and d.Size.Magnitude > Config.leastStuds then
			local c = d:Clone()
			for _, x in c:GetDescendants() do
				if x:IsA("Light") then
					x:Destroy()
				end
			end
			still(c)
			local cf = d.CFrame
			c.CFrame = CFrame.fromMatrix(Vector3.new(cf.X, 2 * top - cf.Y, cf.Z), -flip(cf.RightVector), flip(cf.UpVector), -flip(cf.LookVector))
			turnPictures(c)
			if s.lines[d] then
				lineCopies[c] = s.lines[d]
			end
			c.Parent = f
		end
	end
	-- The rim is a whole disc under the plate: a ring in its place.
	local inner = math.max(g.turntable.Size.X, g.turntable.Size.Y, g.turntable.Size.Z) / 2
	for _, rim in s.rims do
		local size = rim.Size
		local outer, thick = math.max(size.X, size.Y, size.Z) / 2, math.min(size.X, size.Y, size.Z)
		local crown = CFrame.new(g.viewFrame.X, rim.Position.Y + thick / 2 - 0.03, g.viewFrame.Z)
		for i = 0, RING - 1 do
			local p = Instance.new("Part")
			p.Name = "RimPiece"
			still(p)
			p.Color, p.Material, p.Reflectance = rim.Color, rim.Material, rim.Reflectance
			p.Size = Vector3.new(2 * math.pi * outer / RING * 1.02, 0.06, outer - inner)
			p.CFrame = crown * CFrame.Angles(0, i / RING * 2 * math.pi, 0) * CFrame.new(0, 0, -(outer + inner) / 2)
			p.Parent = f
		end
	end
	return f
end

-- What lies under the bay (the shell's slab and its painted concrete, the
-- garage's pad, the desert) is in the mirror's way: out of sight, on this
-- screen only, still there to stand on.
local function clearUnder(g: Garage, s: Scene, top: number)
	local r = GarageThemes.room
	local m = mps()
	local deep = r.ceilingY + 0.5
	local lo, hi = Vector3.new(r.leftX, -deep, r.backZ) / m, Vector3.new(r.splitX + 0.27, 0, r.frontZ) / m
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { s.room }
	for _, p in Workspace:GetPartBoundsInBox(g.viewFrame * CFrame.new((lo + hi) / 2), hi - lo, params) do
		-- (Things that stand on the floor reach over it.)
		local half = p.CFrame:VectorToObjectSpace(Vector3.yAxis):Abs():Dot(p.Size / 2)
		if p ~= g.turntable and p.Transparency < 1 and p.Position.Y + half <= top + 0.05 then
			local u: Under = { part = p, clear = p.Transparency, guis = {} }
			for _, c in p:GetChildren() do
				if c:IsA("SurfaceGui") and c.Enabled then
					c.Enabled = false
					table.insert(u.guis, c)
				end
			end
			p.Transparency = 1
			table.insert(under, u)
		end
	end
end

local function restoreUnder()
	for _, u in under do
		u.part.Transparency = u.clear
		for _, gui in u.guis do
			gui.Enabled = true
		end
	end
	table.clear(under)
end

local function dropCar()
	local c = car
	car = nil
	if c then
		for _, x in c.conns do
			x:Disconnect()
		end
		c.model:Destroy()
	end
end

local function buildCar(source: Model, into: Folder)
	dropCar()
	local copy = source:Clone()
	local from, to = source:GetDescendants(), copy:GetDescendants()
	local pairs: { { from: BasePart, to: BasePart } } = {}
	local junk: { Instance } = {}
	for i, d in to do
		for _, tag in CollectionService:GetTags(d) do
			CollectionService:RemoveTag(d, tag)
		end
		if d.Name == "GarageCarShadow" or d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Sound") or d:IsA("LuaSourceContainer") then
			table.insert(junk, d)
		elseif d:IsA("BasePart") then
			still(d)
			local o = from[i]
			if o and o:IsA("BasePart") and o.Name == d.Name then
				table.insert(pairs, { from = o, to = d })
			end
		end
	end
	for _, d in junk do
		d:Destroy()
	end
	for _, tag in CollectionService:GetTags(copy) do
		CollectionService:RemoveTag(copy, tag)
	end
	for name in copy:GetAttributes() do
		copy:SetAttribute(name, nil)
	end
	copy.Name = "MirrorCar"
	copy.Parent = into
	local c: Car = { source = source, model = copy, pairs = pairs, conns = {}, dirtyAt = nil }
	-- A kit tried on or off, a plate that came late: made again.
	local function dirty(d: Instance)
		if d:IsA("BasePart") or d:IsA("SurfaceGui") or d:IsA("Decal") then
			c.dirtyAt = os.clock() + SETTLE
		end
	end
	table.insert(c.conns, source.DescendantAdded:Connect(dirty))
	table.insert(c.conns, source.DescendantRemoving:Connect(dirty))
	car = c
end

local function sync(c: Car)
	for _, p in c.pairs do
		local a, b = p.from, p.to
		if a.Color ~= b.Color then
			b.Color = a.Color
		end
		if a.Transparency ~= b.Transparency then
			b.Transparency = a.Transparency
		end
		if a.Material ~= b.Material then
			b.Material = a.Material
		end
		if a.Reflectance ~= b.Reflectance then
			b.Reflectance = a.Reflectance
		end
	end
end

------------------------------------------------------------------------
-- The clear coat.
------------------------------------------------------------------------

local function coat(model: Model?)
	if model ~= coatOf then
		-- (The last car is gone, or going.)
		table.clear(coats)
		coatOf = model
	end
	if not model then
		return
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and string.sub(d.Name, 1, 4) == "Body" and coats[d] == nil and amount > 0 then
			coats[d] = d.Reflectance
		end
	end
	for p, own in coats do
		local _, _, light = p.Color:ToHSV()
		p.Reflectance = math.min(own + mix(Config.coat.black, Config.coat.white, light) * amount, 1)
	end
end

------------------------------------------------------------------------
-- The slider.
------------------------------------------------------------------------

local function dropMirror()
	dropCar()
	local f = mirror
	mirror = nil
	table.clear(lineCopies)
	if f then
		f:Destroy()
	end
	restoreUnder()
end

local function air(n: Near, t: number)
	local far = Config.air
	Lighting.GeographicLatitude = mix(n.latitude, far.latitude, t)
	Lighting.ClockTime = mix(n.clock, far.clockTime, t)
	Lighting.Brightness = mix(n.brightness, far.brightness, t)
	Lighting.ExposureCompensation = mix(n.exposure, far.exposure, t)
	Lighting.Ambient = n.ambient:Lerp(far.ambient, t)
	Lighting.OutdoorAmbient = n.outdoor:Lerp(far.ambient, t)
	Lighting.ShadowSoftness = mix(n.softness, far.softness, t)
	Lighting.EnvironmentDiffuseScale = mix(n.diffuse, far.diffuse, t)
end

local function dress(s: Scene, t: number)
	local on = t > 0
	for _, l in s.lamps do
		local b = l.own * mix(1, l.far, t)
		-- (GarageView scales its lamps from this whenever the hour moves.)
		if l.light:GetAttribute("BaseBrightness") ~= nil then
			l.light:SetAttribute("BaseBrightness", b)
		end
		l.light.Brightness = b
	end
	for p, own in s.lines do
		p.Color = own:Lerp(Config.lineColor, t)
	end
	for p, own in lineCopies do
		p.Color = own:Lerp(Config.lineColor, t)
	end
	GarageInterior.setSeamLevel(mix(1, Config.seam, t))
	local fl = Config.floor
	local plain = t >= fl.plainFrom
	for _, k in s.tiles do
		k.part.Transparency = mix(k.clear, fl.clear, t)
		k.part.Reflectance = mix(k.gloss, fl.reflectance, t)
		k.part.Material = if plain then Enum.Material.SmoothPlastic else k.material
	end
	local plate = s.plate
	plate.part.Transparency = mix(plate.clear, fl.plate, t)
	plate.part.Material = if plain then Enum.Material.SmoothPlastic else plate.material
	for _, p in s.bed do
		p.Transparency = if on then 1 else 0
	end
	for _, p in s.rims do
		p.Transparency = if on then 1 else 0
	end
	for _, p in s.aprons do
		p.Transparency = t
	end
end

local function apply()
	local g, n = garage, near
	if not g or not n then
		return
	end
	local v = tonumber(player:GetAttribute(Config.ATTRIBUTE)) or 0
	local t = if v == v then math.clamp(v, 0, 1) else 0
	if t == amount and scene then
		return
	end
	local was = amount
	amount = t
	if t <= 0 and was <= 0 then
		return
	end
	local s = scene
	if not s then
		s = read(g)
		scene = s
	end
	air(n, t)
	if not s then
		return
	end
	if t > 0 and not mirror then
		local top = floorTop(s)
		if top then
			local f = buildRoom(s, g, top)
			mirror = f
			clearUnder(g, s, top)
			f.Parent = g.folder
		end
	elseif t <= 0 then
		dropMirror()
	end
	dress(s, t)
	coat(coatOf)
end

-- The dealership is up and lit as its look says. `lamps`: the view's own.
function DealerLight.open(g: Garage, lamps: Folder?)
	DealerLight.close()
	garage, lampsFolder = g, lamps
	near = {
		clock = Lighting.ClockTime,
		latitude = Lighting.GeographicLatitude,
		brightness = Lighting.Brightness,
		exposure = Lighting.ExposureCompensation,
		ambient = Lighting.Ambient,
		outdoor = Lighting.OutdoorAmbient,
		softness = Lighting.ShadowSoftness,
		diffuse = Lighting.EnvironmentDiffuseScale,
	}
	conn = player:GetAttributeChangedSignal(Config.ATTRIBUTE):Connect(apply)
	apply()
end

-- Each frame, with the car where it now stands.
function DealerLight.follow(model: Model?)
	local g = garage
	if not g then
		return
	end
	if model ~= coatOf then
		coat(model)
	end
	if amount <= 0 then
		return
	end
	local s = scene
	if s and s.room ~= GarageInterior.room() then
		-- The room was built again under the view (the garage streamed back).
		dropMirror()
		scene = nil
		apply()
		s = scene
	end
	local f = mirror
	if not f or not s then
		return
	end
	local c = car
	if not model or not model.Parent then
		dropCar()
		return
	end
	local now = os.clock()
	if not c or c.source ~= model or (c.dirtyAt and now >= c.dirtyAt) then
		coat(model)
		buildCar(model, f)
		c = car
	end
	local top = floorTop(s)
	if not c or not top then
		return
	end
	if now - lastSync >= SYNC then
		lastSync = now
		sync(c)
	end
	local cf = model:GetPivot()
	c.model:PivotTo(CFrame.fromMatrix(Vector3.new(cf.X, 2 * top - cf.Y, cf.Z), -flip(cf.RightVector), flip(cf.UpVector), -flip(cf.LookVector)))
end

-- All as the room had it. The view puts the world's light back itself.
function DealerLight.close()
	local x = conn
	conn = nil
	if x then
		x:Disconnect()
	end
	local n, s = near, scene
	if amount > 0 then
		amount = 0
		dropMirror()
		if s and s.room.Parent then
			dress(s, 0)
		elseif s then
			s.plate.part.Transparency, s.plate.part.Material = s.plate.clear, s.plate.material
			GarageInterior.setSeamLevel(1)
		end
		coat(coatOf)
		if n then
			air(n, 0)
		end
	end
	table.clear(coats)
	coatOf = nil
	garage, lampsFolder, near, scene = nil, nil, nil, nil
end

return DealerLight
