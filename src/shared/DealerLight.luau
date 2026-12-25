--!strict
-- The dealership's own LIGHT slider (the owner, 2026-12-25: "see if u can make
-- the dealership showroom lighting also more realistic, make a slider as well
-- for that"). 0 is the Atrium View as it is, exactly; 1 the room below. The
-- number is the LocalPlayer's attribute; client Garage/DealerLight moves the
-- room, client LightSlider's bar moves the number.
--
-- What was unreal at 0, seen on a white car: the sun stood overhead and the
-- twelve ceiling panels and the studio sky filled in every side, so the body
-- was one flat white; the marble mirrored nothing; the light lines burned
-- yellow.
local DealerLight = {}

DealerLight.ATTRIBUTE = "DealerLight"

-- Lighting at 1. The sun is the only light that shapes a car (GarageThemes'
-- `sun`): here from the window's side, half way up and a little ahead, so the
-- roof and the shoulder are lit and the flank falls off into shade.
DealerLight.air = {
	-- Found by a sweep for `toM` in the view frame: 1.0000 (UI_SYSTEM.md "The
	-- garage's sun"). They hold while the garage faces the way it does.
	toM = Vector3.new(-0.64, 0.6, 0.48),
	clockTime = 9.423,
	latitude = 63.28,
	brightness = 1.7, -- the car's lit side; at 2.2 a white car burned out
	exposure = -0.2,
	ambient = Color3.fromRGB(52, 45, 42), -- the shade; down is moodier
	softness = 0.35,
	-- How much the white studio sky fills in the shade. At 1 (the room's own)
	-- a white car stays white all round whatever the sun does.
	diffuse = 0.3,
}

-- The ceiling panels' and the view's own soft lamp's brightness, times this.
-- (Lamps light a car the same on every side.) The wall washers stay.
DealerLight.panels = 0.25
DealerLight.fill = 0

-- The light lines: a lamp's amber, not a burning yellow. The platform's seam
-- is the car's class: it keeps its colour, this much as bright.
DealerLight.lines = { Cove = true, RailLed = true, SlatLed = true }
DealerLight.lineColor = Color3.fromRGB(214, 128, 62)
DealerLight.seam = 0.7

-- The polished floor. It mirrors the car and the room: the same things built
-- again upside down under a stone that lets `clear` of them through.
DealerLight.floor = {
	clear = 0.22, -- how strong the mirror is; 0.35 fought the car's name
	plate = 0.55, -- the platform's plate, over the stone, so it lets more by
	reflectance = 0.03, -- of the sky (0.16 at 0): the mirror does that now
	-- Marble's white veins lie over the mirror like a net: plain polished
	-- stone from here up (a material cannot fade).
	plainFrom = 0.35,
}

-- The window's photograph as Roblox keeps it, in pixels (GarageThemes'
-- bayAtriumView; read with CreateEditableImageAsync): the mirror reads it
-- right to left. A new photograph needs its own.
DealerLight.picturePx = Vector2.new(1023, 824)

-- A clear coat on the body's paint, on top of its own: the least on white,
-- the most on black. A black car's shape is all in what it reflects (at 0.06
-- the Shabah's flank was one black shape), and a white one's washes out.
DealerLight.coat = { white = 0.05, black = 0.17 }

-- What the floor does not show: what lies in it, and the small things (their
-- mirror is a pixel or two, and each is one more part to draw).
DealerLight.unseen = {
	FloorTile = true, FloorBed = true, PlatformSeam = true, PlatformRim = true, PlatformApron = true, TurntableInlay = true, Rug = true,
	Slat = true, WainscotJoint = true, WasherCan = true, WasherLamp = true, LightHousing = true, Spoke = true, Hub = true,
	RimWell = true, RimLip = true, ChairLeg = true, SofaLeg = true, ColumnTrim = true, Reveal = true, PendantRod = true,
}
DealerLight.leastStuds = 0.5 -- nothing smaller either

return DealerLight
