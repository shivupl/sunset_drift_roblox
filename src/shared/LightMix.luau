--!strict
-- The LIGHT slider (the owner, 2026-12-25: "is it possible for u to make a
-- slider between this, curent lighting kind of thing, and the one u made at
-- the 2 end"). 0 is the game as it is, exactly; 1 the realism pass. This holds
-- what slides besides the light itself (Shared.RealSky): the city's neon, the
-- far skyline's walls, the lamps, the road's wear (Shared.RoadWearConfig).
-- Client LightMix moves it all on one player's screen; client LightSlider is
-- the panel. The number is the LocalPlayer's attribute, so it can be typed in
-- Studio too.
local LightMix = {}

LightMix.ATTRIBUTE = "LightMix"

-- One kind of part, by its name in World.Cityscape or World.City, at 1:
--   clear   how see-through it stands (its own at 0)
--   more    this much more see-through than its own instead
--   color   its colour
--   lift    its colour times this (red, green, blue)
--   gui     its SurfaceGui's brightness
export type Kind = { clear: number?, more: number?, color: Color3?, lift: Vector3?, gui: number? }

local GONE: Kind = { clear = 1 }
local WARM: Kind = { clear = 0.5, color = Color3.fromRGB(255, 138, 66) }
local WHITE: Kind = { clear = 0.5, color = Color3.fromRGB(255, 226, 190) }
-- Concrete and glass in the sun, not a dark silhouette for lights to stand on
-- (blocks from 62, 56, 54 to 158, 144, 128; towers from 36, 42, 60 to 104,
-- 114, 126).
local BLOCK = Vector3.new(2.55, 2.57, 2.37)
local TOWER = Vector3.new(2.89, 2.71, 2.1)

LightMix.kinds = {
	-- The lit outlines: strips up corners, rings, roof edges, kerb lines.
	LedStrip = GONE,
	LedRing = GONE,
	RoofEdge = GONE,
	Crown = GONE,
	Spire = GONE,
	MedianLed = GONE,
	IslandLed = GONE,
	-- What a boulevard does have, turned down and warm.
	PlinthLed = WARM,
	NameWallLed = WARM,
	Uplight = WARM,
	ArchLed = WHITE,
	ObeliskEdge = WHITE,
	ObeliskRing = WHITE,
	NoseBollardLed = WHITE,
	-- The skyline's lit floors and the glow in the haze behind it.
	Windows = { more = 0.4 },
	CityGlowDome = { gui = 1 },
	Block = { lift = BLOCK },
	Tower = { lift = TOWER },
	TowerCut = { lift = TOWER },
	Tier = { lift = BLOCK },
} :: { [string]: Kind }

-- The street lamps' lights with the highway's joined in (at night).
LightMix.lamps = {
	color = Color3.fromRGB(255, 184, 108), -- sodium
	-- 4.2 on temp-lighting, under LightingStyle Realistic; under Soft that
	-- bleached the posts and the kerb white.
	brightness = 2.2,
	angle = 136,
	aheadStuds = 130,
	touch = 6, -- at most this many on a phone
}

return LightMix
