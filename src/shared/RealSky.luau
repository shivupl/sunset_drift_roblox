--!strict
-- The far end of the LIGHT slider (client LightMix, Shared.LightMix): the
-- light of the realism pass of 2026-12-25, whole, for every hour. The game's
-- own light (RealSky, WorldConfig's goldenHour) is the near end and is not
-- touched. The owner first dropped this look ("a bit too much and takes away
-- from our feeling before"), then asked for "a slider between this, curent
-- lighting kind of thing, and the one u made at the 2 end".
--
-- THE DIRECTION: "The last hour of light in Riyadh". Every drive runs toward
-- a low sun, ahead and to the left, through desert dust. Few and strong
-- lights, dark cool shade: the sun is bright and the ambient is LOW.
--
-- It was made under LightingStyle Realistic, which a running game cannot
-- set; the place stays on Soft, for the near end.
export type Air = {
	-- The only lever on the sun's compass bearing. Measured off the driving
	-- direction (-Z) with Lighting:GetSunDirection at sunset: 60 is 127
	-- degrees (behind the car: what the game had, so every drive looked away
	-- from its own sunset), 0 is 66, -12 is 54, -20 is 45 (ahead, left).
	latitude: number,
	box: string, -- RealSky.boxes
	turnDeg: number, -- turns the painted sky so its sun stands at the real one
	stars: number,
	sunSize: number, -- Sky.SunAngularSize; the real sun is far smaller than the default 21
	ambient: Color3, -- under a roof
	outdoorAmbient: Color3, -- the shade out of doors: the sky's own blue
	sun: Color3, -- ColorShift_Top, what the sun (or the moon) adds to a lit face
	haze: { density: number, offset: number, color: Color3, decay: Color3, glare: number, haze: number },
	bloom: { intensity: number, size: number, threshold: number },
	grade: { contrast: number, saturation: number, tint: Color3 },
	rays: { intensity: number, spread: number },
	-- 0 to 1: how strongly the highway's lamps light the road under them.
	-- The owner had those pools removed at sunset (2026-09-27), where they
	-- read as stains; at night a lamp that lights nothing reads as fake.
	lampPools: number,
}
export type Option = {
	id: string, -- stored in the profile; never rename one players may have saved
	label: string, -- the button text
	clockTime: number, -- Lighting.ClockTime. Lower is more daytime; 0.05 is a visible step
	brightness: number, -- Lighting.Brightness: the sun's strength
	exposureCompensation: number, -- Lighting.ExposureCompensation; +-0.1 is a small step
	air: Air,
}

-- The painted skies. "sunset" is a photographed one (store 5133032250, "HD
-- Sunset Skybox", PeZsmistic; see AssetRegistry.skyboxes); "clear" is
-- Roblox's own, blue by day and deep blue with stars by night.
local boxes: { [string]: { bk: string, dn: string, ft: string, lf: string, rt: string, up: string } } = {
	sunset = {
		bk = "rbxassetid://5133008838",
		dn = "rbxassetid://5132998156",
		ft = "rbxassetid://5132998362",
		lf = "rbxassetid://5132998795",
		rt = "rbxassetid://5132998563",
		up = "rbxassetid://5132999149",
	},
	clear = {
		bk = "rbxasset://textures/sky/sky512_bk.tex",
		dn = "rbxasset://textures/sky/sky512_dn.tex",
		ft = "rbxasset://textures/sky/sky512_ft.tex",
		lf = "rbxasset://textures/sky/sky512_lf.tex",
		rt = "rbxasset://textures/sky/sky512_rt.tex",
		up = "rbxasset://textures/sky/sky512_up.tex",
	},
}

local SUN_LATITUDE = -12

local SUNSET: Air = {
	latitude = SUN_LATITUDE,
	box = "sunset",
	turnDeg = -73, -- the painted sun on the real one at latitude -12
	stars = 0,
	sunSize = 5,
	ambient = Color3.fromRGB(26, 26, 32),
	outdoorAmbient = Color3.fromRGB(48, 50, 62),
	sun = Color3.fromRGB(255, 176, 104),
	-- Dust: warm toward the sun, grey-violet away from it, and enough of it
	-- that the far road melts instead of ending.
	-- (A darker, redder decay, 110, 92, 104, turned the horizon behind the
	-- car a muddy brown.)
	haze = { density = 0.3, offset = 0.1, color = Color3.fromRGB(255, 204, 160), decay = Color3.fromRGB(150, 140, 165), glare = 0.45, haze = 1.4 },
	-- Only the sun, its glints and the lamps may bloom.
	bloom = { intensity = 0.35, size = 26, threshold = 1.6 },
	grade = { contrast = 0.1, saturation = 0.04, tint = Color3.fromRGB(255, 248, 240) },
	rays = { intensity = 0.05, spread = 0.7 },
	lampPools = 0,
}

local NIGHT: Air = {
	latitude = SUN_LATITUDE,
	box = "clear",
	turnDeg = 0,
	stars = 1200, -- a city's sky: few
	sunSize = 5,
	-- Lifted twice: a driver must see the lane beside the car between two
	-- lamps (40, 42, 54 and 78, 82, 104 left the road black there).
	ambient = Color3.fromRGB(56, 59, 75),
	outdoorAmbient = Color3.fromRGB(112, 118, 146),
	sun = Color3.fromRGB(120, 135, 180), -- the moon
	-- The city's sodium light in the dust along the horizon.
	haze = { density = 0.32, offset = 0, color = Color3.fromRGB(150, 116, 116), decay = Color3.fromRGB(56, 56, 84), glare = 0, haze = 1.6 },
	bloom = { intensity = 0.35, size = 20, threshold = 1.8 },
	grade = { contrast = 0.06, saturation = 0, tint = Color3.fromRGB(250, 248, 255) },
	rays = { intensity = 0, spread = 0.7 },
	lampPools = 1,
}

-- Midday, reached only with the Settings screen's clock buttons.
local DAY: Air = {
	latitude = SUN_LATITUDE,
	box = "clear",
	turnDeg = 0,
	stars = 0,
	sunSize = 5,
	-- Sand throws warm light back up at noon. (44/44/46, 84/90/104 and a
	-- white grade until 2026-12-25: the shade, the haze and a white car all
	-- went teal with the clear sky's own light.)
	ambient = Color3.fromRGB(60, 54, 48),
	outdoorAmbient = Color3.fromRGB(122, 108, 92),
	sun = Color3.fromRGB(70, 50, 28),
	haze = { density = 0.32, offset = 0.05, color = Color3.fromRGB(230, 208, 190), decay = Color3.fromRGB(190, 160, 140), glare = 0.1, haze = 2.2 },
	bloom = { intensity = 0.4, size = 24, threshold = 1.8 },
	grade = { contrast = 0.1, saturation = -0.14, tint = Color3.fromRGB(255, 240, 226) },
	rays = { intensity = 0.03, spread = 0.7 },
	lampPools = 0,
}

local RealSky = {
	-- What a new player sees, and what an unknown stored id falls back to.
	default = "sunset",
	options = {
		-- Sun 10 degrees up, 54 degrees left of the road ahead: the glare on
		-- the asphalt, the shadows raking back toward the camera. (Until
		-- 2026-12-25: 17.68, 1.36, -0.3, 3.5 degrees up and behind the car.)
		{ id = "sunset", label = "Sunset", clockTime = 17.2, brightness = 3, exposureCompensation = 0, air = SUNSET },
		-- The moon and the lamps. The hour is the owner's (2026-12-09: "make
		-- "night" preset 7:15"); 0.5 and 0.1 until 2026-12-25.
		{ id = "night", label = "Night", clockTime = 19.25, brightness = 2.2, exposureCompensation = 0.65, air = NIGHT },
	} :: { Option },
	boxes = boxes,
}

-- The option with this id, or nil.
function RealSky.find(id: string?): Option?
	for _, o in RealSky.options do
		if o.id == id then
			return o
		end
	end
	return nil
end

-- The option with this id, or the default one.
function RealSky.resolve(id: string?): Option
	return RealSky.find(id) or RealSky.find(RealSky.default) or RealSky.options[1]
end

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function RealSky.mix(a: Air, b: Air, t: number): Air
	-- What cannot be mixed (the painted sky) changes over in the middle.
	local near = if t < 0.5 then a else b
	return {
		latitude = mix(a.latitude, b.latitude, t),
		box = near.box,
		turnDeg = near.turnDeg,
		stars = near.stars,
		sunSize = mix(a.sunSize, b.sunSize, t),
		ambient = a.ambient:Lerp(b.ambient, t),
		outdoorAmbient = a.outdoorAmbient:Lerp(b.outdoorAmbient, t),
		sun = a.sun:Lerp(b.sun, t),
		haze = {
			density = mix(a.haze.density, b.haze.density, t),
			offset = mix(a.haze.offset, b.haze.offset, t),
			color = a.haze.color:Lerp(b.haze.color, t),
			decay = a.haze.decay:Lerp(b.haze.decay, t),
			glare = mix(a.haze.glare, b.haze.glare, t),
			haze = mix(a.haze.haze, b.haze.haze, t),
		},
		bloom = {
			intensity = mix(a.bloom.intensity, b.bloom.intensity, t),
			size = mix(a.bloom.size, b.bloom.size, t),
			threshold = mix(a.bloom.threshold, b.bloom.threshold, t),
		},
		grade = {
			contrast = mix(a.grade.contrast, b.grade.contrast, t),
			saturation = mix(a.grade.saturation, b.grade.saturation, t),
			tint = a.grade.tint:Lerp(b.grade.tint, t),
		},
		rays = { intensity = mix(a.rays.intensity, b.rays.intensity, t), spread = mix(a.rays.spread, b.rays.spread, t) },
		lampPools = mix(a.lampPools, b.lampPools, t),
	}
end

-- Any hour of the clock (the Settings screen's + and - step it), passing
-- exactly through the options above: the light, the sun's strength and the
-- exposure.
type Key = { hour: number, air: Air, brightness: number, exposure: number }
local function keys(): { Key }
	local sun = RealSky.resolve("sunset")
	local night = RealSky.resolve("night")
	-- The same painted sky in the morning, its sun over on the right where
	-- the sun rises.
	local dawn = table.clone(sun.air)
	dawn.turnDeg = sun.air.turnDeg - 108
	return {
		{ hour = 0, air = night.air, brightness = night.brightness, exposure = night.exposureCompensation },
		{ hour = 4.75, air = night.air, brightness = night.brightness, exposure = night.exposureCompensation },
		{ hour = 24 - sun.clockTime, air = dawn, brightness = sun.brightness, exposure = sun.exposureCompensation },
		{ hour = 8.75, air = DAY, brightness = 3, exposure = 0 },
		{ hour = 15.25, air = DAY, brightness = 3, exposure = 0 },
		{ hour = sun.clockTime, air = sun.air, brightness = sun.brightness, exposure = sun.exposureCompensation },
		{ hour = night.clockTime, air = night.air, brightness = night.brightness, exposure = night.exposureCompensation },
		{ hour = 24, air = night.air, brightness = night.brightness, exposure = night.exposureCompensation },
	}
end

function RealSky.at(clock: number): (Air, number, number)
	local hour = clock % 24
	local list = keys()
	for i = 2, #list do
		local a, b = list[i - 1], list[i]
		if hour <= b.hour then
			local t = (hour - a.hour) / math.max(b.hour - a.hour, 1e-3)
			return RealSky.mix(a.air, b.air, t), mix(a.brightness, b.brightness, t), mix(a.exposure, b.exposure, t)
		end
	end
	local last = list[#list]
	return last.air, last.brightness, last.exposure
end

return RealSky
