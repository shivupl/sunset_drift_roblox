--!strict
-- The distant Riyadh skyline, from a seeded random so every server draws the
-- same city.
--
-- One band of city along the right of the road, from behind the start line
-- to the city gateway: a thin, low, sand-coloured spread of blocks in two
-- rows, the middling towers of Olaya, and over them, each standing alone, the
-- towers Riyadh is known by, placed by hand (cityscape.landmarks). The sunset
-- side stays empty.
--
-- Buildings are boxes with a facade texture and a few emissive parts: at this
-- distance a window grid resolves to a smear, and the lights are what carry
-- it. All Persistent: a skyline that pops while driving is worse than the
-- memory it costs.
local WorldConfig = require(script.Parent.WorldConfig)
local Build = require(script.Parent.Build)
local RoadNetwork = require(script.Parent.RoadNetwork)
local CityConfig = require(script.Parent.City.CityConfig)
local AssetRegistry = require(script.Parent.AssetRegistry)
local WorldLighting = require(script.Parent.Lighting)

-- The backdrop city is lit at every time of day: it sits away from the sun
-- with the sky to itself, and a dark silhouette there is worth nothing.
--
-- The one care needed is that haze swallows a building body long before it
-- swallows an emissive part, so in daylight every light here is pulled back
-- by dayDim or the windows and strips float free of the towers they belong
-- to. Both are decided once per build.
local litWindows = true
local dayDim = 0

-- The faces that get the facade texture. Back went 2026-12-16: every
-- building faces the road and stands outside the fence, so no player ever
-- sees its back, and those 474 Textures were drawn for nobody.
local SIDE_FACES = { Enum.NormalId.Front, Enum.NormalId.Left, Enum.NormalId.Right }

type Config = WorldConfig.Config
type Context = RoadNetwork.Context
type Path = RoadNetwork.Path

local Cityscape = {}

type Site = {
	base: Vector3, -- ground position, studs
	facing: Vector3, -- toward the road
	widthM: number,
	depthM: number,
	heightM: number,
	tower: boolean,
}

local function smoothstepCurve(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function tinted(colour: Color3, rng: Random, variation: number): Color3
	local tint = rng:NextNumber(-variation, variation)
	return if tint < 0 then colour:Lerp(Color3.new(0, 0, 0), -tint) else colour:Lerp(Color3.new(1, 1, 1), tint)
end

local MATERIALS = { Enum.Material.Concrete, Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Slate }

-- A colour from the weighted LED palette.
local function pickLed(L: typeof(WorldConfig.cityscape.lights), rng: Random): Color3
	local total = 0
	for _, e in L.ledPalette do
		total += e.weight
	end
	local r = rng:NextNumber(0, total)
	for _, e in L.ledPalette do
		r -= e.weight
		if r <= 0 then
			return e.color
		end
	end
	return L.ledPalette[1].color
end

local function building(cfg: Config, ctx: Context, rng: Random, parent: Instance, site: Site)
	local c = cfg.cityscape
	local width, depth, height = ctx.s(site.widthM), ctx.s(site.depthM), ctx.s(site.heightM)
	local bodyColor = tinted(if site.tower then c.towerColor else c.color, rng, c.colorVariation)
	local material = MATERIALS[rng:NextInteger(1, #MATERIALS)]
	local yaw = rng:NextNumber(-0.25, 0.25)
	local up = Vector3.new(0, height / 2, 0)
	local cf = CFrame.lookAt(site.base + up, site.base + up + site.facing) * CFrame.Angles(0, yaw, 0)

	local body = Build.part({
		name = if site.tower then "Tower" else "Block",
		size = Vector3.new(width, height, depth),
		cframe = cf,
		color = bodyColor,
		material = material,
		parent = parent,
		castShadow = cfg.shadows.cityscape,
	})
	-- Tiled facade, three storeys a tile, tinted toward the body colour.
	AssetRegistry.facade(body, if site.tower then "glass" else "midRise", rng, SIDE_FACES, ctx.s(11), bodyColor:Lerp(Color3.new(1, 1, 1), 0.4), 0.1)

	-- A narrower tier on top of some, which breaks the box outline.
	local topY = height / 2
	if rng:NextNumber() < c.tierChance then
		local tw, td = width * rng:NextNumber(0.45, 0.75), depth * rng:NextNumber(0.5, 0.8)
		local th = height * rng:NextNumber(0.15, 0.35)
		Build.part({
			name = "Tier",
			size = Vector3.new(tw, th, td),
			cframe = cf * CFrame.new(rng:NextNumber(-0.15, 0.15) * width, height / 2 + th / 2, 0),
			color = bodyColor,
			material = material,
			parent = parent,
			castShadow = cfg.shadows.cityscape,
		})
		topY = height / 2 + th
	end

	local windowColor = if rng:NextNumber() < c.coolFraction then c.windowColorCool else c.windowColorWarm
	local inset = ctx.s(c.windowInsetM)
	-- A low block shows a few small lit windows, not bands.
	if not site.tower then
		for _ = 1, rng:NextInteger(c.blockLightsMin, c.blockLightsMax) do
			local w = ctx.s(rng:NextNumber(c.blockLightMinM, c.blockLightMaxM))
			Build.part({
				name = "Windows",
				size = Vector3.new(w, ctx.s(c.windowHeightM), inset),
				cframe = cf * CFrame.new(rng:NextNumber(-0.42, 0.42) * (width - w), rng:NextNumber(0.02, 0.4) * height, -depth / 2 - inset / 2),
				color = if litWindows then windowColor else bodyColor:Lerp(Color3.fromRGB(46, 54, 70), 0.55),
				material = if litWindows then Enum.Material.Neon else Enum.Material.Glass,
				parent = parent,
				transparency = math.min(0.95, rng:NextNumber(0, 0.4) + dayDim),
			})
		end
	end

	-- Lit window bands on the road-facing face, fewer now that the facade
	-- texture carries the grid; these are the floors that glow at dusk.
	local bands = if site.tower then rng:NextInteger(c.towerBandsMin, c.towerBandsMax) else 0
	for i = 1, bands do
		local frac = (i + rng:NextNumber(-0.2, 0.2)) / (bands + 1)
		local y = -height / 2 + height * math.clamp(frac, 0.08, 0.92)
		local segs = c.windowSegments
		local usable = width * rng:NextNumber(0.6, 0.92)
		local segW = usable / segs
		for sIdx = 1, segs do
			local x = -usable / 2 + segW * (sIdx - 0.5)
			Build.part({
				name = "Windows",
				size = Vector3.new(segW * rng:NextNumber(0.7, 0.98), ctx.s(c.windowHeightM), inset),
				cframe = cf * CFrame.new(x, y, -depth / 2 - inset / 2),
				color = if litWindows then windowColor else bodyColor:Lerp(Color3.fromRGB(46, 54, 70), 0.55),
				material = if litWindows then Enum.Material.Neon else Enum.Material.Glass,
				parent = parent,
				transparency = math.min(0.95, rng:NextNumber(0, 0.3) + dayDim),
			})
		end
	end

	-- Vertical LED strips up the corners of a share of the towers. At this
	-- distance the verticals are what read as a modern Gulf skyline; the
	-- window grid is already a smear by the time it gets to the road.
	local L = c.lights
	local ledColor = pickLed(L, rng)
	if site.tower and litWindows and rng:NextNumber() < L.ledStripChance then
		local sw = ctx.s(L.ledStripWidthM)
		local y0 = -height / 2 + height * L.ledStripFromFrac
		local sh = height * (L.ledStripToFrac - L.ledStripFromFrac)
		for _, sx in { -1, 1 } do
			Build.part({
				name = "LedStrip",
				size = Vector3.new(sw, sh, sw),
				cframe = cf * CFrame.new(sx * (width / 2 - sw / 2), y0 + sh / 2, -depth / 2 + sw / 2),
				color = ledColor,
				material = Enum.Material.Neon,
				parent = parent,
				transparency = math.min(0.9, L.ledTransparency + dayDim),
			})
		end
	end

	-- Lit rings round a share of the towers at random floors: one box a
	-- hair wider than the body each, so all four faces glow.
	if site.tower and litWindows and rng:NextNumber() < L.ringChance then
		local n = rng:NextInteger(L.ringsMin, L.ringsMax)
		local rh = ctx.s(L.ringHeightM)
		for i = 1, n do
			local frac = (i - rng:NextNumber(0, 0.6)) / n
			local y = -height / 2 + height * math.clamp(frac, 0.1, 0.95)
			Build.part({
				name = "LedRing",
				size = Vector3.new(width * 1.03, rh, depth * 1.03),
				cframe = cf * CFrame.new(0, y, 0),
				color = ledColor,
				material = Enum.Material.Neon,
				parent = parent,
				transparency = math.min(0.9, L.ledTransparency + dayDim),
			})
		end
	end

	-- A lit line along the roof of a share of the blocks, so the flat tops
	-- are not dead space between the towers.
	if not site.tower and litWindows and rng:NextNumber() < L.roofEdgeChance then
		Build.part({
			name = "RoofEdge",
			size = Vector3.new(width * 1.02, ctx.s(1.4), depth * 1.02),
			cframe = cf * CFrame.new(0, height / 2 - ctx.s(0.7), 0),
			color = L.roofEdgeColor,
			material = Enum.Material.Neon,
			parent = parent,
			transparency = math.min(0.92, 0.25 + dayDim),
		})
	end

	if site.tower then
		if rng:NextNumber() < c.crownChance then
			Build.part({
				name = "Crown",
				size = Vector3.new(width * 1.02, ctx.s(1.6), depth * 1.02),
				cframe = cf * CFrame.new(0, topY - ctx.s(1.2), 0),
				color = if litWindows then c.crownColor else bodyColor,
				material = if litWindows then Enum.Material.Neon else Enum.Material.Metal,
				parent = parent,
				transparency = math.min(0.9, 0.15 + dayDim),
			})
		end
		-- A lit needle on some towers, in the tower's LED colour.
		if litWindows and rng:NextNumber() < L.spireChance then
			local sh = ctx.s(L.spireHeightM)
			local sw = ctx.s(L.spireWidthM)
			Build.part({
				name = "Spire",
				size = Vector3.new(sw, sh, sw),
				cframe = cf * CFrame.new(0, topY + sh / 2, 0),
				color = ledColor,
				material = Enum.Material.Neon,
				parent = parent,
				transparency = math.min(0.9, L.ledTransparency + dayDim),
			})
			topY += sh
		elseif rng:NextNumber() < c.antennaChance then
			local ah = ctx.s(c.antennaHeightM)
			Build.part({
				name = "Antenna",
				size = Vector3.new(ctx.s(1.2), ah, ctx.s(1.2)),
				cframe = cf * CFrame.new(rng:NextNumber(-0.3, 0.3) * width, topY + ah / 2, 0),
				color = Color3.fromRGB(60, 60, 64),
				parent = parent,
			})
			topY += ah
		end
		if rng:NextNumber() < c.beaconChance then
			Build.part({
				name = "Beacon",
				size = Vector3.new(ctx.s(1.6), ctx.s(1.6), ctx.s(1.6)),
				cframe = cf * CFrame.new(0, topY + ctx.s(1), 0),
				color = c.beaconColor,
				material = Enum.Material.Neon,
				parent = parent,
			})
		end
	end
end


-- The aura (WorldConfig.cityscape.aura): haze curtains between the rows and
-- a glowing dome behind the band. Each is a line of invisible panels facing
-- the road, carrying an unlit SurfaceGui gradient whose transparency is
-- given at four heights, top to foot. The panels abut exactly and the
-- gradient is the same on each, so there is no seam. Toward either end of
-- the band a panel is cut into strips that fade out sideways, over endFadeM.
-- Six strips, not the sixteen it had until 2026-12-16: every strip is a
-- Frame with its own UIGradient, and each one drawn is a draw call. At 16
-- the aura's 288 frames cost about 136 of the 356 draw calls in the
-- driver's view at the spawn; at 6 the end fades step every 90 m, which at
-- 2 km and behind the haze reads the same.
local FADE_STRIPS = 6

type AuraLayer = {
	name: string,
	lateralM: number,
	heightM: number,
	groundColor: Color3,
	topColor: Color3,
	fade: { number }, -- transparency at the top, 2/3 up, 1/3 up and the foot
	brightness: number,
}

local function auraLayer(cfg: Config, ctx: Context, parent: Instance, frameAt: (number) -> CFrame, layer: AuraLayer)
	local c = cfg.cityscape
	local a = c.aura
	local band = c.band
	local fromM, toM = band.fromAlongM - a.endFadeM, band.toAlongM + a.endFadeM
	local count = math.ceil((toM - fromM) / a.panelM)
	local panelM = (toM - fromM) / count
	local transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, layer.fade[1]),
		NumberSequenceKeypoint.new(1 / 3, layer.fade[2]),
		NumberSequenceKeypoint.new(2 / 3, layer.fade[3]),
		NumberSequenceKeypoint.new(1, layer.fade[4]),
	})
	local colour = ColorSequence.new(layer.topColor, layer.groundColor)
	-- 0 at the faded-out tips of the band, 1 once endFadeM in.
	local function presence(alongM: number): number
		local t = math.min((alongM - fromM) / a.endFadeM, (toM - alongM) / a.endFadeM)
		return smoothstepCurve(t)
	end
	for i = 0, count - 1 do
		local startM = fromM + i * panelM
		local f = frameAt(startM + panelM / 2)
		local outward = f.RightVector * band.side
		local h = ctx.s(math.min(layer.heightM, 570))
		local pos = f.Position + outward * ctx.s(layer.lateralM) + Vector3.new(0, h / 2, 0)
		local panel = Build.part({
			name = layer.name,
			size = Vector3.new(ctx.s(panelM), h, ctx.s(1)),
			cframe = CFrame.lookAt(pos, pos - outward),
			color = layer.groundColor,
			parent = parent,
			transparency = 1,
		})
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Gradient"
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = a.pixelsPerStud
		gui.LightInfluence = 0
		gui.Brightness = layer.brightness
		gui.MaxDistance = 0 -- no limit: it is a backdrop
		gui.Parent = panel
		local faded = presence(startM) < 1 or presence(startM + panelM) < 1
		local strips = if faded then FADE_STRIPS else 1
		for k = 0, strips - 1 do
			-- The gui's left edge, seen from the road, is the part's +X. With
			-- the band on the right that is the later end of the stretch.
			local xc = (k + 0.5) / strips
			local alongM = if band.side > 0 then startM + panelM * (1 - xc) else startM + panelM * xc
			local strip = Instance.new("Frame")
			strip.Name = "Fill"
			strip.Position = UDim2.fromScale(k / strips, 0)
			strip.Size = UDim2.fromScale(1 / strips + 0.002, 1)
			strip.BorderSizePixel = 0
			strip.BackgroundColor3 = Color3.new(1, 1, 1)
			strip.BackgroundTransparency = if faded then 1 - presence(alongM) else 0
			strip.Parent = gui
			local grad = Instance.new("UIGradient")
			grad.Rotation = 90 -- top of the panel to its foot
			grad.Color = colour
			grad.Transparency = transparency
			grad.Parent = strip
		end
	end
end

-- A strip of light between two points of a building's front, in the
-- building's own frame (x right, y up, z -front).
local function lightLine(ctx: Context, parent: Instance, cf: CFrame, a: Vector3, b: Vector3, color: Color3, widthM: number)
	Build.part({
		name = "LedStrip",
		size = Vector3.new(ctx.s(widthM), ctx.s(widthM), (b - a).Magnitude),
		cframe = cf * CFrame.lookAt((a + b) / 2, b, if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis),
		color = color,
		material = Enum.Material.Neon,
		parent = parent,
	})
end

local function beacon(cfg: Config, ctx: Context, parent: Instance, cf: CFrame, y: number)
	Build.part({ name = "Beacon", size = Vector3.one * ctx.s(2), cframe = cf * CFrame.new(0, y + ctx.s(1), 0), color = cfg.cityscape.beaconColor, material = Enum.Material.Neon, parent = parent })
end

-- Lit floors across a front face: count bands between two heights.
local function litFloors(cfg: Config, ctx: Context, rng: Random, parent: Instance, cf: CFrame, width: number, front: number, y0: number, y1: number, count: number, color: Color3)
	for i = 1, count do
		local w = width * rng:NextNumber(0.3, 0.8)
		Build.part({
			name = "Windows",
			size = Vector3.new(w, ctx.s(cfg.cityscape.windowHeightM), ctx.s(0.5)),
			cframe = cf * CFrame.new(rng:NextNumber(-0.5, 0.5) * (width - w), y0 + (y1 - y0) * (i - rng:NextNumber(0.2, 0.8)) / count, front - ctx.s(0.3)),
			color = color,
			material = if litWindows then Enum.Material.Neon else Enum.Material.Glass,
			parent = parent,
			transparency = rng:NextNumber(0.1, 0.5),
		})
	end
end

-- Kingdom Centre: a slab whose top third is cut by a parabola, wide open
-- under a thin sky bridge and coming to a round foot, outlined in light.
local function kingdom(cfg: Config, ctx: Context, rng: Random, parent: Instance, cf: CFrame)
	local k = cfg.cityscape.landmarks.kingdom
	local c = cfg.cityscape
	local h, w, d = ctx.s(k.heightM), ctx.s(k.widthM), ctx.s(k.depthM)
	local colour = c.towerColor
	local metal = Enum.Material.Metal
	local slabH = h * k.archStartFrac
	local slab = Build.part({ name = "KingdomSlab", size = Vector3.new(w, slabH, d), cframe = cf * CFrame.new(0, slabH / 2, 0), color = colour, material = metal, parent = parent })
	AssetRegistry.facade(slab, "glass", rng, SIDE_FACES, ctx.s(11), colour:Lerp(Color3.new(1, 1, 1), 0.4), 0.1)
	local openH = h * (k.bridgeFrac - k.archStartFrac)
	local pillarW = w * k.pillarFrac
	local half = w / 2 - pillarW
	-- Height of the opening's edge at a distance from the middle.
	local function edge(x: number): number
		return openH * (x / half) ^ 2
	end
	local line = ctx.s(0.6)
	for _, side in { -1, 1 } do
		Build.part({ name = "KingdomPillar", size = Vector3.new(pillarW, openH, d), cframe = cf * CFrame.new(side * (w / 2 - pillarW / 2), slabH + openH / 2, 0), color = colour, material = metal, parent = parent })
		for i = 1, k.archSteps do
			local x0, x1 = half * (i - 1) / k.archSteps, half * i / k.archSteps
			local y0, y1 = edge(x0), edge(x1)
			local x = side * (x0 + x1) / 2
			if y0 > 0 then
				Build.part({ name = "KingdomArch", size = Vector3.new(x1 - x0, y0, d), cframe = cf * CFrame.new(x, slabH + y0 / 2, 0), color = colour, material = metal, parent = parent })
			end
			-- Tall face against the pillar, slope down toward the middle.
			Build.wedge({ name = "KingdomArch", size = Vector3.new(d, y1 - y0, x1 - x0), cframe = cf * CFrame.new(x, slabH + (y0 + y1) / 2, 0) * CFrame.Angles(0, side * math.pi / 2, 0), color = colour, material = metal, parent = parent })
			lightLine(ctx, parent, cf, Vector3.new(side * x0, slabH + y0, -d / 2 - line), Vector3.new(side * x1, slabH + y1, -d / 2 - line), c.windowColorCool, c.lights.ledStripWidthM)
		end
	end
	local bridgeH = h - slabH - openH
	Build.part({ name = "KingdomBridge", size = Vector3.new(w, bridgeH, d), cframe = cf * CFrame.new(0, h - bridgeH / 2, 0), color = colour, material = metal, parent = parent })
	lightLine(ctx, parent, cf, Vector3.new(-half, slabH + openH, -d / 2 - line), Vector3.new(half, slabH + openH, -d / 2 - line), c.windowColorCool, c.lights.ledStripWidthM)
	litFloors(cfg, ctx, rng, parent, cf, w * 0.9, -d / 2, slabH * 0.12, slabH * 0.95, 9, c.windowColorCool)
	beacon(cfg, ctx, parent, cf, h)
end

-- The Faisaliah: a slender pyramid of four corner wedges, its corner beams
-- lit from the ground to the tip, a golden globe three quarters up.
local function faisaliah(cfg: Config, ctx: Context, rng: Random, parent: Instance, cf: CFrame)
	local f = cfg.cityscape.landmarks.faisaliah
	local c = cfg.cityscape
	local h, w = ctx.s(f.heightM), ctx.s(f.baseWidthM)
	-- A CornerWedgePart's tall corner is at its local (+X, -Z) corner
	-- (probed with a raycast, since the docs do not say). Four of them, each
	-- a quarter footprint, rotated a quarter turn each with that corner at
	-- the centre, make a square pyramid with the apex in the middle.
	local half = w / 2
	for i = 0, 3 do
		Build.cornerWedge({
			name = "FaisaliahFace",
			size = Vector3.new(half, h, half),
			cframe = cf * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(-half / 2, h / 2, half / 2),
			color = c.towerColor,
			material = Enum.Material.Metal,
			parent = parent,
		})
	end
	for _, side in { -1, 1 } do
		lightLine(ctx, parent, cf, Vector3.new(side * half, 0, -half), Vector3.new(0, h, 0), c.crownColor, c.lights.ledStripWidthM * 0.8)
	end
	local globeD = ctx.s(f.globeDiameterM)
	local globe = Build.part({ name = "FaisaliahGlobe", size = Vector3.one * globeD, cframe = cf * CFrame.new(0, h * f.globeFrac, 0), color = Color3.fromRGB(255, 196, 110), material = if litWindows then Enum.Material.Neon else Enum.Material.Glass, parent = parent, transparency = 0.1 })
	globe.Shape = Enum.PartType.Ball
	for i = 1, 6 do
		local frac = i / 10
		Build.part({ name = "Windows", size = Vector3.new(w * (1 - frac) * 0.75, ctx.s(c.windowHeightM), ctx.s(0.5)), cframe = cf * CFrame.new(0, h * frac, -w * (1 - frac) / 2 - ctx.s(0.3)), color = c.windowColorWarm, material = if litWindows then Enum.Material.Neon else Enum.Material.Glass, parent = parent, transparency = rng:NextNumber(0.2, 0.55) })
	end
	beacon(cfg, ctx, parent, cf, h)
end

-- A glass tower with a roof sliced at a slope. cut is the slope's share of
-- the height, its sign which end is the low one.
local function cutTower(cfg: Config, ctx: Context, rng: Random, parent: Instance, cf: CFrame, heightM: number, widthM: number, cut: number, led: Color3)
	local c = cfg.cityscape
	local h, w = ctx.s(heightM), ctx.s(widthM)
	local d = w * 0.8
	local cutH = h * math.abs(cut)
	local bodyH = h - cutH
	local colour = tinted(c.towerColor, rng, 0.2)
	local body = Build.part({ name = "Tower", size = Vector3.new(w, bodyH, d), cframe = cf * CFrame.new(0, bodyH / 2, 0), color = colour, material = Enum.Material.SmoothPlastic, parent = parent })
	AssetRegistry.facade(body, "glass", rng, SIDE_FACES, ctx.s(11), colour:Lerp(Color3.new(1, 1, 1), 0.4), 0.1)
	local tall = if cut > 0 then -1 else 1
	Build.wedge({ name = "TowerCut", size = Vector3.new(d, cutH, w), cframe = cf * CFrame.new(0, bodyH + cutH / 2, 0) * CFrame.Angles(0, tall * math.pi / 2, 0), color = colour, material = Enum.Material.SmoothPlastic, parent = parent })
	local front = -d / 2 - ctx.s(0.5)
	local strip = c.lights.ledStripWidthM
	-- Up the tall edge and down the slope: the light draws the cut.
	lightLine(ctx, parent, cf, Vector3.new(tall * w / 2, h * 0.3, front), Vector3.new(tall * w / 2, h, front), led, strip)
	lightLine(ctx, parent, cf, Vector3.new(tall * w / 2, h, front), Vector3.new(-tall * w / 2, bodyH, front), led, strip)
	litFloors(cfg, ctx, rng, parent, cf, w * 0.9, -d / 2, h * 0.12, bodyH * 0.95, rng:NextInteger(3, 5), if rng:NextNumber() < c.coolFraction then c.windowColorCool else c.windowColorWarm)
end

-- The PIF tower: two square prisms turned an eighth from one another, which
-- makes the faceted column, an angled crown, and the long crossed lines of
-- its facade drawn in light.
local function pifTower(cfg: Config, ctx: Context, rng: Random, parent: Instance, cf: CFrame)
	local p = cfg.cityscape.landmarks.kafd.pif
	local c = cfg.cityscape
	local h, w = ctx.s(p.heightM), ctx.s(p.widthM)
	local bodyH = h * 0.9
	for i = 0, 1 do
		local body = Build.part({ name = "Tower", size = Vector3.new(w * 0.86, bodyH, w * 0.86), cframe = cf * CFrame.new(0, bodyH / 2, 0) * CFrame.Angles(0, i * math.pi / 4, 0), color = c.towerColor, material = Enum.Material.SmoothPlastic, parent = parent })
		AssetRegistry.facade(body, "glass", rng, SIDE_FACES, ctx.s(11), c.towerColor:Lerp(Color3.new(1, 1, 1), 0.4), 0.1)
	end
	Build.wedge({ name = "TowerCut", size = Vector3.new(w * 0.8, h - bodyH, w * 0.86), cframe = cf * CFrame.new(0, (h + bodyH) / 2, 0) * CFrame.Angles(0, math.pi / 2, 0), color = c.towerColor, material = Enum.Material.SmoothPlastic, parent = parent })
	-- In front of the turned prism's corner, which would swallow them.
	local front = -w * 0.62
	local side = w * 0.34
	local steps = 4
	for i = 1, steps do
		local s = if i % 2 == 0 then 1 else -1
		local y0, y1 = bodyH * (i - 1) / steps, bodyH * i / steps
		lightLine(ctx, parent, cf, Vector3.new(s * side, y0, front), Vector3.new(-s * side, y1, front), c.windowColorCool, c.lights.ledStripWidthM)
	end
	lightLine(ctx, parent, cf, Vector3.new(-side, bodyH, front), Vector3.new(side, bodyH, front), c.windowColorCool, c.lights.ledStripWidthM)
	beacon(cfg, ctx, parent, cf, h)
end

-- Majdoul Tower: a stack of square slabs, each turned a little further.
local function majdoul(cfg: Config, ctx: Context, parent: Instance, cf: CFrame)
	local m = cfg.cityscape.landmarks.majdoul
	local c = cfg.cityscape
	local w, slabH = ctx.s(m.widthM), ctx.s(m.heightM) / m.slabs
	for i = 1, m.slabs do
		local turned = cf * CFrame.new(0, slabH * (i - 0.5), 0) * CFrame.Angles(0, math.rad(m.twistDeg) * (i - 1) / (m.slabs - 1), 0)
		Build.part({ name = "Tower", size = Vector3.new(w, slabH, w), cframe = turned, color = c.towerColor:Lerp(Color3.new(1, 1, 1), if i % 2 == 0 then 0.1 else 0.03), material = Enum.Material.SmoothPlastic, parent = parent })
		if i % 3 == 0 then
			Build.part({ name = "LedRing", size = Vector3.new(w * 1.03, ctx.s(c.lights.ringHeightM), w * 1.03), cframe = turned * CFrame.new(0, slabH / 2, 0), color = c.crownColor, material = Enum.Material.Neon, parent = parent })
		end
	end
	beacon(cfg, ctx, parent, cf, slabH * m.slabs)
end

-- Burj Rafal: a tall slab with a shorter one against it, and a needle.
local function rafal(cfg: Config, ctx: Context, rng: Random, parent: Instance, cf: CFrame)
	local r = cfg.cityscape.landmarks.rafal
	local c = cfg.cityscape
	local h, w = ctx.s(r.heightM), ctx.s(r.widthM)
	for _, slab in { { x = -0.2, w = 0.6, h = 0.9 }, { x = 0.32, w = 0.44, h = 0.72 } } do
		local sw, sh, d = w * slab.w, h * slab.h, w * 0.6
		local at = cf * CFrame.new(w * slab.x, 0, 0)
		local body = Build.part({ name = "Tower", size = Vector3.new(sw, sh, d), cframe = at * CFrame.new(0, sh / 2, 0), color = c.towerColor, material = Enum.Material.SmoothPlastic, parent = parent })
		AssetRegistry.facade(body, "glass", rng, SIDE_FACES, ctx.s(11), c.towerColor:Lerp(Color3.new(1, 1, 1), 0.4), 0.1)
		lightLine(ctx, parent, at, Vector3.new(-sw / 2, sh, -d / 2), Vector3.new(sw / 2, sh, -d / 2), c.crownColor, c.lights.ledStripWidthM)
		litFloors(cfg, ctx, rng, parent, at, sw * 0.9, -d / 2, sh * 0.15, sh * 0.92, 4, c.windowColorWarm)
	end
	lightLine(ctx, parent, cf, Vector3.new(-w * 0.2, h * 0.9, 0), Vector3.new(-w * 0.2, h, 0), c.crownColor, c.lights.spireWidthM)
end

-- The TV tower: a concrete shaft, a glass ball near the top, a mast.
local function tvTower(cfg: Config, ctx: Context, parent: Instance, cf: CFrame)
	local t = cfg.cityscape.landmarks.tvTower
	local c = cfg.cityscape
	local h = ctx.s(t.heightM)
	local ballY = h * 0.72
	Build.part({ name = "Shaft", size = Vector3.new(ctx.s(8), ballY, ctx.s(8)), cframe = cf * CFrame.new(0, ballY / 2, 0), color = c.color, material = Enum.Material.Concrete, parent = parent })
	local ball = Build.part({ name = "Ball", size = Vector3.one * ctx.s(25), cframe = cf * CFrame.new(0, ballY, 0), color = c.towerColor, material = Enum.Material.Metal, parent = parent })
	ball.Shape = Enum.PartType.Ball
	Build.part({ name = "LedRing", size = Vector3.new(ctx.s(25.6), ctx.s(2.2), ctx.s(8)), cframe = cf * CFrame.new(0, ballY, -ctx.s(9)), color = c.crownColor, material = Enum.Material.Neon, parent = parent })
	Build.part({ name = "Mast", size = Vector3.new(ctx.s(2.4), h - ballY, ctx.s(2.4)), cframe = cf * CFrame.new(0, (h + ballY) / 2, 0), color = c.color, material = Enum.Material.Metal, parent = parent })
	beacon(cfg, ctx, parent, cf, h)
end

function Cityscape.build(cfg: Config, ctx: Context, path: Path, parent: Instance): Folder
	local c = cfg.cityscape
	local folder = Build.folder("Cityscape", parent)
	local model = Instance.new("Model")
	model.Name = "Skyline"
	model.Parent = folder

	local lampsLit = WorldLighting.timeOfDay(cfg).lamps.enabled
	litWindows = c.lights.alwaysOn or lampsLit
	dayDim = if lampsLit then 0 else c.lights.dayExtraTransparency
	local rng = Build.rng(c.seed)
	local totalM = RoadNetwork.lengthM(path)

	-- The road frame at a distance along it, extrapolated straight past
	-- either end so the band can start behind the start line.
	local function frameAt(alongM: number): CFrame
		if alongM < 0 then
			local p = path[1]
			return p.cframe + p.cframe.LookVector * ctx.s(alongM)
		elseif alongM > totalM then
			local p = path[#path]
			return p.cframe + p.cframe.LookVector * ctx.s(alongM - totalM)
		end
		return RoadNetwork.sample(path, alongM).cframe
	end

	-- Nothing from the backdrop may land in the city grid's streets.
	local keep = {
		minX = ctx.s(CityConfig.originM.x - 60),
		maxX = ctx.s(CityConfig.originM.x + CityConfig.blocksX * CityConfig.blockM + 60),
		minZ = ctx.s(CityConfig.originM.z - CityConfig.blocksZ * CityConfig.blockM - 60),
		maxZ = ctx.s(CityConfig.originM.z + 60),
	}
	local function inGrid(pos: Vector3): boolean
		return CityConfig.enabled and pos.X > keep.minX and pos.X < keep.maxX and pos.Z > keep.minZ and pos.Z < keep.maxZ
	end
	local band = c.band
	local function siteAt(alongM: number, lateralM: number, widthM: number, depthM: number, heightM: number, tower: boolean): Site
		local f = frameAt(alongM)
		local outward = f.RightVector * band.side
		return {
			base = f.Position + outward * ctx.s(lateralM),
			facing = -outward,
			widthM = widthM,
			depthM = depthM,
			heightM = heightM,
			tower = tower,
		}
	end
	-- Density along the band: 1 at densestAlongM, thinFraction at the ends.
	local function density(alongM: number): number
		local reach = math.max(band.densestAlongM - band.fromAlongM, band.toAlongM - band.densestAlongM)
		local t = math.clamp(math.abs(alongM - band.densestAlongM) / reach, 0, 1)
		local ease = t * t * (3 - 2 * t)
		return 1 - ease * (1 - band.thinFraction)
	end

	-- True for an Olaya tower that would stand against a landmark.
	local marks = c.landmarks
	local function crowds(alongM: number): boolean
		if marks.enabled then
			for _, m in { marks.faisaliah, marks.olayaTwins, marks.kingdom, marks.majdoul } :: { { alongM: number } } do
				if math.abs(alongM - m.alongM) < marks.clearM then
					return true
				end
			end
		end
		return false
	end

	-- The band, row by row, stratified along its length so there are no
	-- bald patches, and thinned by the density curve so it has a middle.
	for _, row in band.rows do
		local slot = (band.toAlongM - band.fromAlongM) / row.count
		for i = 1, row.count do
			local alongM = band.fromAlongM + (i - 1) * slot + rng:NextNumber(0, slot)
			if rng:NextNumber() <= density(alongM) then
				local lateral = rng:NextNumber(row.nearM, row.farM)
				local tower = rng:NextNumber() < row.towerChance
				local width = rng:NextNumber(row.minWidthM, row.maxWidthM)
				local depth = rng:NextNumber(row.minWidthM, row.maxWidthM)
				local height = if tower then rng:NextNumber(row.towerMinHeightM, row.towerMaxHeightM) else rng:NextNumber(row.minHeightM, row.maxHeightM)
				if tower then
					width *= rng:NextNumber(0.35, 0.6)
					depth *= rng:NextNumber(0.35, 0.6)
				end
				local site = siteAt(alongM, lateral, width, depth, height, tower)
				if not inGrid(site.base) then
					building(cfg, ctx, rng, model, site)
				end
			end
		end
	end

	-- Olaya, spread evenly so no two stand in one another.
	local dt = c.downtown
	if dt.enabled then
		for i = 1, dt.count do
			local alongM = dt.alongM + ((i - rng:NextNumber(0.1, 0.9)) / dt.count * 2 - 1) * dt.spreadM
			local lateral = rng:NextNumber(dt.nearM, dt.farM)
			local width = rng:NextNumber(dt.minWidthM, dt.maxWidthM)
			local depth = rng:NextNumber(dt.minWidthM, dt.maxWidthM)
			local height = rng:NextNumber(dt.minHeightM, dt.maxHeightM)
			local site = siteAt(alongM, lateral, width, depth, height, true)
			if not inGrid(site.base) and not crowds(alongM) then
				building(cfg, ctx, rng, model, site)
			end
		end
	end

	-- The aura: haze between the rows, city glow behind.
	local a = c.aura
	if a.enabled then
		for i, cu in a.curtains do
			auraLayer(cfg, ctx, model, frameAt, {
				name = `Haze{i}`,
				lateralM = cu.lateralM,
				heightM = cu.heightM,
				groundColor = cu.color,
				topColor = cu.color,
				fade = cu.fade,
				brightness = 1,
			})
		end
		local g = a.glow
		auraLayer(cfg, ctx, model, frameAt, {
			name = "CityGlowDome",
			lateralM = g.lateralM,
			heightM = g.heightM,
			groundColor = g.groundColor,
			topColor = g.topColor,
			fade = g.fade,
			brightness = g.brightness,
		})
	end

	-- Landmarks, each facing the road.
	if marks.enabled then
		local function at(alongM: number, lateralM: number): CFrame
			local site = siteAt(alongM, lateralM, 0, 0, 0, true)
			return CFrame.lookAt(site.base, site.base + site.facing)
		end
		tvTower(cfg, ctx, model, at(marks.tvTower.alongM, marks.tvTower.lateralM))
		faisaliah(cfg, ctx, rng, model, at(marks.faisaliah.alongM, marks.faisaliah.lateralM))
		kingdom(cfg, ctx, rng, model, at(marks.kingdom.alongM, marks.kingdom.lateralM))
		majdoul(cfg, ctx, model, at(marks.majdoul.alongM, marks.majdoul.lateralM))
		rafal(cfg, ctx, rng, model, at(marks.rafal.alongM, marks.rafal.lateralM))
		local twins = marks.olayaTwins
		for _, side in { -1, 1 } do
			cutTower(cfg, ctx, rng, model, at(twins.alongM + side * twins.gapM / 2, twins.lateralM), twins.heightM, twins.widthM, side * 0.14, c.crownColor)
		end
		local kafd = marks.kafd
		pifTower(cfg, ctx, rng, model, at(kafd.alongM, kafd.lateralM))
		for _, t in kafd.towers do
			cutTower(cfg, ctx, rng, model, at(kafd.alongM + t.along, kafd.lateralM + t.back), t.heightM, t.widthM, t.cut, pickLed(c.lights, rng))
		end
	end

	-- Never streamed out: the horizon must not pop while driving.
	if cfg.streaming.enabled and cfg.streaming.cityscapePersistent then
		local ok = pcall(function()
			model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		end)
		if not ok then
			warn("[World] could not set ModelStreamingMode on the skyline")
		end
	end

	return folder
end

return Cityscape
