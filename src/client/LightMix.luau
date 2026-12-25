--!strict
-- Mixes the game's light with the realism pass's on this player's screen
-- (Shared.LightMix has the why). Client Sky asks for the hour, the sun's
-- strength and the exposure (`numbers`) and says when the light round them is
-- to be set (`air`), so the player's Sunset and Night still choose the time.
--
-- The near end is read off Lighting the first time the slider leaves 0, and
-- put back exactly when it returns: until then this touches nothing.
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("LightMix"))
local RealSky = require(Shared:WaitForChild("RealSky"))
local RoadWear = require(script.Parent:WaitForChild("RoadWear"))
local WorldLights = require(script.Parent:WaitForChild("WorldLights"))

local LightMix = {}

-- The painted city is gone over at most this often while the slider moves.
local EVERY = 1 / 15

local player = Players.LocalPlayer
local amount = 0 -- what is shown
local picked = 0 -- where the slider stands
local resting = false -- a room has the light (Sky.indoors)

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function LightMix.amount(): number
	return amount
end

local function realAt(id: string, clock: number?): (RealSky.Air, number, number, number)
	if clock then
		local air, brightness, exposure = RealSky.at(clock)
		return air, clock, brightness, exposure
	end
	local o = RealSky.resolve(id)
	return o.air, o.clockTime, o.brightness, o.exposureCompensation
end

-- The hour, brightness and exposure, mixed from the game's own.
function LightMix.numbers(id: string, clock: number?, hour: number, brightness: number, exposure: number): (number, number, number)
	if amount <= 0 then
		return hour, brightness, exposure
	end
	local _, h, b, e = realAt(id, clock)
	return mix(hour, h, amount), mix(brightness, b, amount), mix(exposure, e, amount)
end

------------------------------------------------------------------------
-- The light round the sun.
------------------------------------------------------------------------

type Rest = { bottom: Color3, softness: number, diffuse: number, specular: number, moon: number, box: { bk: string, dn: string, ft: string, lf: string, rt: string, up: string } }
type Scene = { sky: Sky, haze: Atmosphere, bloom: BloomEffect, grade: ColorCorrectionEffect, rays: SunRaysEffect }
local own: RealSky.Air? = nil
local rest: Rest? = nil

local function scene(): Scene?
	local sky = Lighting:FindFirstChildOfClass("Sky")
	local haze = Lighting:FindFirstChildOfClass("Atmosphere")
	local bloom = Lighting:FindFirstChild("Glow")
	local grade = Lighting:FindFirstChild("Grade")
	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	if sky and haze and rays and bloom and bloom:IsA("BloomEffect") and grade and grade:IsA("ColorCorrectionEffect") then
		return { sky = sky, haze = haze, bloom = bloom, grade = grade, rays = rays }
	end
	return nil
end

local function read(s: Scene)
	own = {
		latitude = Lighting.GeographicLatitude,
		box = "own",
		turnDeg = s.sky.SkyboxOrientation.Y,
		stars = s.sky.StarCount,
		sunSize = s.sky.SunAngularSize,
		ambient = Lighting.Ambient,
		outdoorAmbient = Lighting.OutdoorAmbient,
		sun = Lighting.ColorShift_Top,
		haze = { density = s.haze.Density, offset = s.haze.Offset, color = s.haze.Color, decay = s.haze.Decay, glare = s.haze.Glare, haze = s.haze.Haze },
		bloom = { intensity = s.bloom.Intensity, size = s.bloom.Size, threshold = s.bloom.Threshold },
		grade = { contrast = s.grade.Contrast, saturation = s.grade.Saturation, tint = s.grade.TintColor },
		rays = { intensity = s.rays.Intensity, spread = s.rays.Spread },
		lampPools = 0,
	}
	rest = {
		bottom = Lighting.ColorShift_Bottom,
		softness = Lighting.ShadowSoftness,
		diffuse = Lighting.EnvironmentDiffuseScale,
		specular = Lighting.EnvironmentSpecularScale,
		moon = s.sky.MoonAngularSize,
		box = { bk = s.sky.SkyboxBk, dn = s.sky.SkyboxDn, ft = s.sky.SkyboxFt, lf = s.sky.SkyboxLf, rt = s.sky.SkyboxRt, up = s.sky.SkyboxUp },
	}
end

function LightMix.air(id: string, clock: number?)
	if amount <= 0 and not own then
		return
	end
	local s = scene()
	if not s then
		return
	end
	if not own then
		read(s)
	end
	local near, base = own :: RealSky.Air, rest :: Rest
	local far = realAt(id, clock)
	local t = amount
	local air = RealSky.mix(near, far, t)

	Lighting.GeographicLatitude = air.latitude
	Lighting.Ambient = air.ambient
	Lighting.OutdoorAmbient = air.outdoorAmbient
	Lighting.ColorShift_Top = air.sun
	Lighting.ColorShift_Bottom = base.bottom:Lerp(Color3.new(), t)
	Lighting.ShadowSoftness = mix(base.softness, 0.12, t)
	Lighting.EnvironmentDiffuseScale = mix(base.diffuse, 1, t)
	Lighting.EnvironmentSpecularScale = mix(base.specular, 1, t)
	local box = if air.box == "own" then base.box else RealSky.boxes[air.box]
	if s.sky.SkyboxBk ~= box.bk then
		s.sky.SkyboxBk, s.sky.SkyboxDn, s.sky.SkyboxFt = box.bk, box.dn, box.ft
		s.sky.SkyboxLf, s.sky.SkyboxRt, s.sky.SkyboxUp = box.lf, box.rt, box.up
	end
	-- The painted sun keeps to the real one on the way: by the sun's bearing,
	-- not by the slider, except where the far end has another sky.
	local turn = if far.box == "sunset" then mix(near.turnDeg, far.turnDeg, t) else air.turnDeg
	s.sky.SkyboxOrientation = Vector3.new(0, turn, 0)
	s.sky.StarCount = air.stars
	s.sky.SunAngularSize = air.sunSize
	s.sky.MoonAngularSize = mix(base.moon, 2.6, t)
	s.haze.Density, s.haze.Offset, s.haze.Glare, s.haze.Haze = air.haze.density, air.haze.offset, air.haze.glare, air.haze.haze
	s.haze.Color, s.haze.Decay = air.haze.color, air.haze.decay
	s.bloom.Intensity, s.bloom.Size, s.bloom.Threshold = air.bloom.intensity, air.bloom.size, air.bloom.threshold
	s.grade.Contrast, s.grade.Saturation, s.grade.TintColor = air.grade.contrast, air.grade.saturation, air.grade.tint
	s.rays.Intensity, s.rays.Spread = air.rays.intensity, air.rays.spread
	WorldLights.setPools(air.lampPools)
end

------------------------------------------------------------------------
-- The city's neon and the skyline.
------------------------------------------------------------------------

type Own = { part: BasePart, kind: Config.Kind, clear: number, color: Color3, gui: SurfaceGui?, bright: number, walls: { { t: Texture, color: Color3 } } }
local parts: { [BasePart]: Own } = {}
local watching = false

local function paint(o: Own)
	local k, t = o.kind, picked
	local clear = if k.clear then math.max(k.clear, o.clear) elseif k.more then math.min(0.95, o.clear + k.more) else o.clear
	o.part.Transparency = mix(o.clear, clear, t)
	local color = k.color
	local lift = k.lift
	if lift then
		local c = o.color
		color = Color3.new(math.min(c.R * lift.X, 1), math.min(c.G * lift.Y, 1), math.min(c.B * lift.Z, 1))
	end
	if color then
		o.part.Color = o.color:Lerp(color, t)
	end
	-- (The picture over a skyline wall is the wall's colour, 0.4 toward white:
	-- World.Cityscape.)
	if color then
		for _, w in o.walls do
			w.t.Color3 = w.color:Lerp(color:Lerp(Color3.new(1, 1, 1), 0.4), t)
		end
	end
	if o.gui and k.gui then
		o.gui.Brightness = mix(o.bright, k.gui, t)
	end
end

local function meet(inst: Instance, far: boolean)
	local kind = Config.kinds[inst.Name]
	if not kind or not inst:IsA("BasePart") or parts[inst] or (kind.lift and not far) then
		return -- (`lift` is the far skyline's; the city's own walls stay)
	end
	local walls = {}
	if kind.lift then
		for _, c in inst:GetChildren() do
			if c:IsA("Texture") and c.Name == "Facade" then
				table.insert(walls, { t = c, color = c.Color3 })
			end
		end
	end
	local gui = if kind.gui then inst:FindFirstChildOfClass("SurfaceGui") else nil
	local o: Own = { part = inst, kind = kind, clear = inst.Transparency, color = inst.Color, gui = gui, bright = if gui then gui.Brightness else 0, walls = walls }
	parts[inst] = o
	paint(o)
end

local function city()
	if not watching then
		if picked <= 0 then
			return
		end
		local world = workspace:FindFirstChild("World")
		if not world then
			return
		end
		watching = true
		for _, name in { "Cityscape", "City" } do
			local root = world:FindFirstChild(name)
			if root then
				local far = name == "Cityscape"
				for _, d in root:GetDescendants() do
					meet(d, far)
				end
				-- (The city streams in as the player drives to it, and out:
				-- a part that comes back is a new one.)
				root.DescendantAdded:Connect(function(d: Instance)
					meet(d, far)
				end)
				root.DescendantRemoving:Connect(function(d: Instance)
					if d:IsA("BasePart") then
						parts[d] = nil
					end
				end)
			end
		end
		return
	end
	for _, o in parts do
		paint(o)
	end
end

------------------------------------------------------------------------

function LightMix.resting(): boolean
	return resting
end

-- A room has the light, or lets it go; true if what is shown changed.
function LightMix.rest(on: boolean): boolean
	resting = on
	local new = if on then 0 else picked
	local changed = new ~= amount
	amount = new
	return changed
end

-- `apply`: sets the whole light again (Sky's).
function LightMix.start(apply: () -> ())
	local due = false
	local function changed()
		local v = tonumber(player:GetAttribute(Config.ATTRIBUTE)) or 0
		local new = if v == v then math.clamp(v, 0, 1) else 0
		if new == picked then
			return
		end
		picked = new
		if not resting then
			amount = new
			apply()
		end
		if not due then
			due = true
			task.delay(EVERY, function()
				due = false
				city()
				RoadWear.set(picked)
			end)
		end
	end
	player:GetAttributeChangedSignal(Config.ATTRIBUTE):Connect(changed)
	RoadWear.set(0) -- the highway is a little worn wherever the slider stands
	changed()
end

return LightMix
