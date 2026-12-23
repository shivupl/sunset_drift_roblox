--!strict
-- Where the driver sits in each car with a cabin: the first-person camera's
-- eye (CameraRig, the DRIVER view) and the steering wheel that turns with
-- the front wheels (client SteeringWheels). The owner, 2026-11-07: "work on
-- the first person view for all of them and the steering wheel moving also
-- in first person".
--
-- Car space as the catalog's offsetM: metres before the car's scale, +X
-- right, +Y up, forward -Z, from the body mount (tools/carbody/README.md).
--
-- A car with no entry has no first person: the DRIVER view is skipped on it
-- and its camera stays outside (the owner chose that for a car with no
-- cabin, over drawing the view through an empty shell; the cabin-less
-- Hatch, Pickup and Cruiser were then removed, 2026-11-08). The generated
-- Kamri, off the menu, has none.
--
-- wheel.pieces are the catalog body pieces that make the steering wheel;
-- they turn about the line through pivotM along axis, the steering column.
-- Both were fitted from the pieces' own triangles (Studio's mesh cache via
-- tools/carbody/carprobe.py, or the generated piece's buffers): axis the
-- direction the wheel's triangles spread least along (its face normal,
-- pointing back at the driver), pivotM the centre of their extent across
-- the wheel's face, so the rim turns round its own middle. Every wheel came
-- out tilted 18 to 28 degrees back from upright, as real columns are, and
-- each piece's extent matched its catalog sizeM. The diameter is the
-- fitted extent across the face.
--
-- eyeM is 0.29 m above and 0.62 m behind the wheel's centre, about where a
-- seated adult's eyes sit (a sedan's comes out 1.17 m off the road). At
-- 0.33 the roof lining filled the top 35 to 40% of the screen in the Akord,
-- Kamri SE and Krown Vik (Studio, 2026-11-07, at the view's 74 degrees).
local CarCockpits = {}

export type Wheel = {
	pieces: { string },
	pivotM: { number },
	axis: { number },
	-- The rim's middle, where hands hold it (first-person arms): half the
	-- fitted diameter less 12 mm of rim.
	radiusM: number,
}

export type Cockpit = {
	eyeM: { number },
	wheel: Wheel?,
}

local function behind(pivot: { number }, up: number, back: number): { number }
	return { pivot[1], pivot[2] + up, pivot[3] + back }
end

local EYE_UP_M = 0.29
local EYE_BACK_M = 0.62

-- lowerM: how much lower than the default this car's eye sits, where its
-- roof lining or sun visor still filled the top of the view.
local RIM_M = 0.012

local function cockpit(pieces: { string }, pivotM: { number }, axis: { number }, diameterM: number, lowerM: number?): Cockpit
	return {
		eyeM = behind(pivotM, EYE_UP_M - (lowerM or 0), EYE_BACK_M),
		wheel = { pieces = pieces, pivotM = pivotM, axis = axis, radiusM = diameterM / 2 - RIM_M },
	}
end

CarCockpits.cars = {
	tahu = cockpit({ "SteeringWheel" }, { -0.4042, 1.1233, -0.6836 }, { -0.001, 0.4277, 0.9039 }, 0.398),
	sonatta = cockpit({ "SteeringWheel" }, { -0.4034, 0.8794, -0.4032 }, { 0.0021, 0.4185, 0.9082 }, 0.414),
	-- A deep windscreen header: the lining still took the top third at the
	-- default height.
	akord = cockpit({ "SteeringWheel" }, { -0.3973, 0.8814, -0.4882 }, { 0, 0.3891, 0.9212 }, 0.385, 0.05),
	kamri12 = cockpit({ "SteeringWheel" }, { -0.4123, 0.8987, -0.5182 }, { -0.0102, 0.4696, 0.8828 }, 0.432, 0.03),
	-- Its wheel is the store kit's seven parts (rim, spokes, pad, buttons).
	kruzer300 = cockpit(
		{ "SteeringWheel", "SteeringWheel_2", "SteeringWheel_3", "SteeringWheel_4", "SteeringWheel_5", "SteeringWheel_6", "SteeringWheel_7" },
		{ -0.4242, 1.2207, -0.3195 },
		{ 0, 0.4084, 0.9128 },
		0.415
	),
	-- The older store cars predate the SteeringWheel role: their wheel is a
	-- cabin piece of its own, found by the store kit's names (the Fleet's
	-- "SteeringWheel_Meshpart", the Kruzer 80's mesh under its "SW" model)
	-- or, on the Krown Vik, the wheel-sized mesh at its "SW" pivot.
	-- Its big sun visors hang low.
	krownvik = cockpit({ "Interior_2" }, { -0.3891, 0.872, -0.2313 }, { 0, 0.3928, 0.9196 }, 0.400, 0.04),
	krownvikfleet = cockpit({ "Interior_2" }, { -0.382, 0.8945, -0.272 }, { 0.0011, 0.4135, 0.9105 }, 0.398),
	kruzer80 = cockpit({ "Interior_5" }, { -0.3954, 1.4408, -0.3207 }, { -0.0023, 0.3039, 0.9527 }, 0.289),
	-- Wheels built into a cabin mesh, cut out by tools/carbody/wheelcut.py,
	-- which also fits these numbers (the owner, 2026-11-08: "implement the
	-- full first person for the rest of the cars with interiors"). The
	-- Kamri's is its store kit's rim and spoke bar; the Lekzas's four islands
	-- of the black cabin mesh; the Batrol's spread over four meshes (black
	-- rim, wood segments, grey hub plate). Eyes lowered where the roof lining
	-- filled the top of the view at the default height: the Lekzas, a low
	-- saloon, a third of it (a quarter at 7 cm down); the Kamri, lining and
	-- sun visor, nearly a third.
	kamri07 = cockpit({ "SteeringWheel_P85", "SteeringWheel_P69" }, { -0.3838, 0.8851, -0.4146 }, { -0.0002, 0.3578, 0.9338 }, 0.343, 0.03),
	lekzas = cockpit({ "SteeringWheel" }, { -0.3577, 0.9598, -0.4093 }, { 0.0002, 0.4154, 0.9096 }, 0.357, 0.07),
	batrol = cockpit({ "SteeringWheel", "SteeringWheel_Wood", "SteeringWheel_Trim" }, { -0.5045, 1.1334, -0.3291 }, { 0.0011, 0.2387, 0.9711 }, 0.466),
	-- The Kabris's wheel is the store kit's parts (rim, three spoke bars).
	kabris = cockpit({ "SteeringWheel", "SteeringWheel_2", "SteeringWheel_3", "SteeringWheel_4" }, { -0.3924, 0.8876, -0.3612 }, { 0, 0.2646, 0.9644 }, 0.401),
	-- The Hailuks's wheel spread over three textured cabin meshes (rim,
	-- spokes, the pad's side), its emblem dropped (2026-12-21).
	hailuks = cockpit({ "SteeringWheel", "SteeringWheel_2", "SteeringWheel_3" }, { -0.4144, 1.1232, -0.5993 }, { -0.0098, 0.3552, 0.9347 }, 0.410),
	-- The Kamri Lux's plain wheel, its badged spoke piece dropped (2026-12-22).
	kamrilux = cockpit({ "SteeringWheel" }, { -0.3978, 0.8888, -0.4666 }, { 0.0013, 0.3658, 0.9307 }, 0.382),
	-- The Karolla's sport wheel and its quick-release hub, eight store parts;
	-- the column leans 35 degrees back, as a drift build's does. The last is
	-- the plain wheel of its street version (CarCosmeticMounts `extra`).
	karolla = cockpit({ "SteeringWheel", "SteeringWheel_2", "SteeringWheel_3", "SteeringWheel_4", "SteeringWheel_5", "SteeringWheel_6", "SteeringWheel_7", "SteeringWheel_8", "SteeringWheel_Street" }, { -0.3768, 0.7452, -0.4752 }, { -0.0005, 0.5766, 0.817 }, 0.336),
	-- The Shabah's wood-rimmed wheel, three textured store parts and the
	-- horn button's disc (made plain, its star dropped).
	ghawwasa = cockpit({ "SteeringWheel", "SteeringWheel_2", "SteeringWheel_3", "SteeringWheel_4" }, { -0.3967, 0.7811, -0.2125 }, { -0.0146, 0.3009, 0.9535 }, 0.411),
	-- The Altema's wheel, three store parts.
	altema = cockpit({ "SteeringWheel", "SteeringWheel_2", "SteeringWheel_3" }, { -0.3511, 0.9303, -0.4745 }, { -0.0051, 0.4844, 0.8748 }, 0.403),
} :: { [string]: Cockpit }

function CarCockpits.of(carId: string?): Cockpit?
	return if carId then CarCockpits.cars[carId] else nil
end

return CarCockpits
