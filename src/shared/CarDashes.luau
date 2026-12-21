--!strict
-- The working dash gauges store cars came with, put back (the owner,
-- 2026-11-08: "yea put those guages back"; the Karolla and Altema
-- 2026-12-22). Each store model carried its
-- dials as invisible parts in front of the painted dials, with a
-- SurfaceGui each: a needle that turned, the backlit numbers, and a small
-- screen with the gear and the clock. The body build keeps meshes only, so
-- they were lost; client DashGauges rebuilds them from this and drives
-- them from the car's own speed, revs and gear.
--
-- Placement is the store part's, in car space as the catalog's offsetM
-- (metres before the car's scale, +X right, +Y up, forward -Z, from the
-- body mount), with its rotation (CFrame.fromEulerAnglesYXZ, degrees),
-- size and face, so each SurfaceGui lands where the store put it. Read
-- from the store models in Studio and moved into car space with
-- storecar.car_frame, 2026-11-08.
--
-- A needle is a bar from the canvas centre, pointing along the canvas's
-- left at 0 degrees, turned clockwise by zeroDeg + degPerUnit * value and
-- held between zeroDeg and maxDeg. Only the Krown Vik's dials are the store
-- kit as it was (its numbers 30 degrees apart from -30: 20 mph a step on
-- the speedometer, 1000 rpm on the tachometer); the Tahu's and Kamri SE's
-- store gauges did not line up with their printed dials, so theirs are
-- placed and fitted to the printed numbers, measured in Studio.
local CarDashes = {}

-- startPx: where the bar starts out from the centre (a needle whose hub is
-- hidden under a printed display shows only its outer part).
export type Needle = { color: Color3, widthPx: number, lengthPx: number, startPx: number? }
export type Labels = { texts: { string }, startDeg: number, stepDeg: number, redFrom: number?, textSize: number }
export type Dial = {
	name: string,
	posM: { number },
	rotationDeg: { number },
	sizeM: { number },
	face: Enum.NormalId,
	reads: "speedMph" | "rpm",
	zeroDeg: number,
	degPerUnit: number,
	maxDeg: number,
	needle: Needle,
	labels: Labels?,
	-- A picture drawn over the whole dial under its numbers (the Altema's
	-- store display drew its dial rings from one).
	ring: string?,
	-- How much the scene's light dims it: 0 glows like a backlit dial.
	lightInfluence: number,
}
export type Screen = {
	posM: { number },
	rotationDeg: { number },
	sizeM: { number },
	face: Enum.NormalId,
	canvas: { number },
	background: { image: string, color: Color3, transparency: number }?,
	-- Text centres, canvas pixels down from the top.
	clockY: number,
	clockSize: number,
	gearY: number,
	gearSize: number,
	lightInfluence: number,
}
export type Dash = { dials: { Dial }, screen: Screen? }

local WHITE = Color3.fromRGB(255, 255, 255)
local CANVAS = 210

-- The kit's needle: 2.1 px wide, 110 px long on its 210 px canvas, white.
local KIT_NEEDLE: Needle = { color = WHITE, widthPx = 2.1, lengthPx = 110 }
local KIT_SPEED: Labels = { texts = { "0", "20", "40", "60", "80", "100", "120", "140", "160" }, startDeg = -30, stepDeg = 30, textSize = 24 }
local KIT_REVS: Labels = { texts = { "0", "1", "2", "3", "4", "5", "6", "7" }, startDeg = -30, stepDeg = 30, redFrom = 8, textSize = 24 }

local function kitDial(name: string, reads: "speedMph" | "rpm", posM: { number }, rotationDeg: { number }, sizeM: { number }): Dial
	local speed = reads == "speedMph"
	return {
		name = name,
		posM = posM,
		rotationDeg = rotationDeg,
		sizeM = sizeM,
		face = Enum.NormalId.Bottom,
		reads = reads,
		zeroDeg = -30,
		degPerUnit = if speed then 30 / 20 else 30 / 1000,
		maxDeg = if speed then 210 else 180,
		needle = KIT_NEEDLE,
		labels = if speed then KIT_SPEED else KIT_REVS,
		lightInfluence = 0.2,
	}
end

local function kitScreen(posM: { number }, rotationDeg: { number }, sizeM: { number }): Screen
	return {
		posM = posM,
		rotationDeg = rotationDeg,
		sizeM = sizeM,
		face = Enum.NormalId.Bottom,
		canvas = { 100, 150 },
		background = { image = "rbxassetid://183229491", color = Color3.fromRGB(0, 170, 255), transparency = 0.3 },
		clockY = 75,
		clockSize = 28,
		gearY = 110,
		gearSize = 48,
		lightInfluence = 0,
	}
end

-- A needle on a dial printed on the dash (the Tahu): the kit's
-- orientation (face toward the driver), a 9 cm square screen, no numbers.
local TAHU_RED = Color3.fromRGB(190, 30, 20)
local function tahuDial(name: string, reads: "speedMph" | "rpm", posM: { number }, zeroDeg: number, degPerUnit: number, top: number): Dial
	return {
		name = name,
		posM = posM,
		rotationDeg = { -0.128, -89.665, 110.846 },
		sizeM = { 0.09, 0.0604, 0.09 },
		face = Enum.NormalId.Bottom,
		reads = reads,
		zeroDeg = zeroDeg,
		degPerUnit = degPerUnit,
		maxDeg = zeroDeg + degPerUnit * top,
		needle = { color = TAHU_RED, widthPx = 4, lengthPx = 93 },
		lightInfluence = 0.2,
	}
end

CarDashes.cars = {
	-- Its store model carried the Krown Vik's kit, but behind the dash face
	-- and the wrong way round (speedometer where the tachometer is), so
	-- nothing of it ever showed. Its dials are printed on the dash, needles
	-- and all: these are its own needles on them instead, red like the
	-- printed ones, 1 cm in front of the dial faces, the centres found by
	-- sighting the printed hubs from two eyes (2026-11-08) and the angles
	-- fitted to the printed numbers (within 3 degrees): revs -9.8 + 0.03374
	-- a rpm to 6000, speed -7.5 + 1.67 a mph to 120. The printed needles
	-- still show beneath, at rest.
	tahu = {
		dials = {
			tahuDial("Speed", "speedMph", { -0.3519, 1.1318, -0.8728 }, -7.5, 1.67, 120),
			tahuDial("Revs", "rpm", { -0.4603, 1.1289, -0.8768 }, -9.8, 0.03374, 6000),
		},
	},
	-- The same kit; in the store model nothing drove it, so its needles sat
	-- at zero there too.
	krownvik = {
		dials = {
			kitDial("Speed", "speedMph", { -0.4854, 0.9025, -0.5293 }, { 0.396, -90.918, 113.322 }, { 0.1124, 0.0607, 0.1124 }),
			kitDial("Revs", "rpm", { -0.3007, 0.9051, -0.5264 }, { 0.396, -90.918, 113.322 }, { 0.1124, 0.0607, 0.1124 }),
		},
		screen = kitScreen({ -0.3929, 0.9127, -0.5194 }, { 0.396, -90.918, 113.322 }, { 0.0726, 0.0507, 0.0507 }),
	},
	-- Its own first-person gauge script drew blue needles, but its speedo
	-- screen was stretched 2:1 (the needle shrank as it rose) and its rev
	-- needle turned 4 cm left of the printed rev counter's centre, in the
	-- store model too. So: square screens, the rev dial moved onto the
	-- printed centre (measured from the driver's view, 2026-11-08), and
	-- both needles fitted to the printed numbers (within 3 degrees): speed
	-- -15.6 + 1.553 a mph to 140, revs -6 + 0.01572 a rpm to 8000. The rev
	-- screen is turned a quarter round from the speedo's (its 0 points up),
	-- so its angles are 90 less; its hub is under the printed display, so
	-- only the needle's outer part shows. Its gear and clock screen sat
	-- behind the dash, and the car prints its own displays: left out.
	kamri12 = {
		dials = {
			{
				name = "Speed",
				posM = { -0.3965, 0.9169, -0.7809 },
				rotationDeg = { 5.718, -88.887, -93.111 },
				sizeM = { 0.1854, 0.035, 0.1854 },
				face = Enum.NormalId.Top,
				reads = "speedMph",
				zeroDeg = -15.6,
				degPerUnit = 1.553,
				maxDeg = -15.6 + 1.553 * 140,
				needle = { color = Color3.fromRGB(0, 0, 255), widthPx = 4, lengthPx = 78 },
				lightInfluence = 0,
			},
			{
				name = "Revs",
				posM = { -0.5027, 0.9064, -0.7732 },
				rotationDeg = { -88.699, 76.673, 103.072 },
				sizeM = { 0.11, 0.0397, 0.11 },
				face = Enum.NormalId.Top,
				reads = "rpm",
				zeroDeg = -96,
				degPerUnit = 0.01572,
				maxDeg = -96 + 0.01572 * 8000,
				needle = { color = Color3.fromRGB(0, 0, 255), widthPx = 4, lengthPx = 88, startPx = 52 },
				lightInfluence = 0,
			},
		},
	},
	-- The Karolla (2026-12-22, the owner: "make sure to maintain any
	-- cool/useful scripts"): its kit turned two red needles on Motors over
	-- the dials printed on its cluster mesh, speed -0.0132 rad a stud/s
	-- (1.331 degrees a mph in the kit's 10-inch studs) held at 4.5 rad,
	-- revs -0.000479 rad a rpm. Placed on each needle's hub, square to its
	-- turning axis, the canvas upright; zeroDeg is where the store needle
	-- rests (its bar runs along its part's -Z: BlockMesh offset). Its
	-- third, a boost gauge on the dash top, reads a turbo our cars do not
	-- have: left out.
	karolla = {
		dials = {
			{
				name = "Speed",
				posM = { -0.3217, 0.8182, -0.5970 },
				rotationDeg = { 0.03, -90.44, 107.366 },
				sizeM = { 0.1127, 0.0049, 0.1127 },
				face = Enum.NormalId.Bottom,
				reads = "speedMph",
				zeroDeg = -30.78,
				degPerUnit = 1.33068,
				maxDeg = -30.78 + 257.83,
				needle = { color = Color3.fromRGB(255, 0, 0), widthPx = 5, lengthPx = 87, startPx = -25 },
				lightInfluence = 0.2,
			},
			{
				name = "Revs",
				posM = { -0.4403, 0.8174, -0.5954 },
				rotationDeg = { 0.03, -90.443, 107.555 },
				sizeM = { 0.1127, 0.0049, 0.1127 },
				face = Enum.NormalId.Bottom,
				reads = "rpm",
				zeroDeg = -90.72,
				degPerUnit = 0.02746,
				maxDeg = -90.72 + 0.02746 * 9000,
				needle = { color = Color3.fromRGB(255, 0, 0), widthPx = 5, lengthPx = 87, startPx = -25 },
				lightInfluence = 0.2,
			},
		},
	},
	-- The Altema (2026-12-22, as the Karolla): its whole cluster was a
	-- store display (a SurfaceGui on the part Dash.D, 811 x 322), so
	-- without it the cluster is blank. Rebuilt from it: the revs dial on
	-- the left and the speed dial on the right, each a 245 px square with
	-- its ring picture and its numbers every 33.75 degrees from straight
	-- down (0 to 180 mph, 0 to 8 thousand rpm), a red needle, and the gear
	-- between them. Each region is a part of its own with the display's
	-- turn, moved into car space with storecar.car_frame.
	altema = {
		dials = {
			{
				name = "Revs",
				posM = { -0.4439, 0.9137, -0.8104 },
				rotationDeg = { 0.884, -89.704, 120.754 },
				sizeM = { 0.0929, 0.0129, 0.0905 },
				face = Enum.NormalId.Bottom,
				reads = "rpm",
				zeroDeg = -90,
				degPerUnit = 33.75 / 1000,
				maxDeg = -90 + 33.75 * 8,
				needle = { color = Color3.fromRGB(255, 0, 0), widthPx = 3, lengthPx = 94 },
				labels = { texts = { "0", "1", "2", "3", "4", "5", "6", "7", "8" }, startDeg = -90, stepDeg = 33.75, textSize = 24 },
				ring = "rbxassetid://64378494",
				lightInfluence = 0.2,
			},
			{
				name = "Speed",
				posM = { -0.2569, 0.9166, -0.8114 },
				rotationDeg = { 0.884, -89.704, 120.754 },
				sizeM = { 0.0929, 0.0129, 0.0905 },
				face = Enum.NormalId.Bottom,
				reads = "speedMph",
				zeroDeg = -90,
				degPerUnit = 33.75 / 20,
				maxDeg = -90 + 33.75 * 9,
				needle = { color = Color3.fromRGB(255, 0, 0), widthPx = 3, lengthPx = 94 },
				labels = {
					texts = { "0", "20", "40", "60", "80", "100", "120", "140", "160", "180" },
					startDeg = -90,
					stepDeg = 33.75,
					textSize = 24,
				},
				ring = "rbxassetid://64378494",
				lightInfluence = 0.2,
			},
		},
		screen = {
			posM = { -0.3503, 0.9126, -0.8095 },
			rotationDeg = { 0.884, -89.704, 120.754 },
			sizeM = { 0.0856, 0.0129, 0.0599 },
			face = Enum.NormalId.Bottom,
			canvas = { 100, 140 },
			clockY = 45,
			clockSize = 20,
			gearY = 107,
			gearSize = 37,
			lightInfluence = 0,
		},
	},
} :: { [string]: Dash }

CarDashes.CANVAS = CANVAS

function CarDashes.of(carId: string?): Dash?
	return if carId then CarDashes.cars[carId] else nil
end

-- A needle's turn for a reading, degrees, held on the dial.
function CarDashes.needleDeg(dial: Dial, value: number): number
	return math.clamp(dial.zeroDeg + dial.degPerUnit * math.max(value, 0), dial.zeroDeg, dial.maxDeg)
end

return CarDashes
