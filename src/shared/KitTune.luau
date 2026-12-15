--!strict
-- The kit car (branch drive-test, 2026-12-12): a real A-Chassis car to
-- drive, tuned against two recordings of the most played hajwala game.
--
-- History. After every copy of that game made on our own drives was turned
-- down, the first kit cars (commit bdd0399) were the newest kit, A-Chassis
-- 1.7.2, in three drive layouts. The owner: "this doesnt match at all and im
-- really confused. why is the settings different and the dash look
-- completely different? please before we continue get a good understanding
-- of all the avaialble chasis on roblox first". Read and measured since:
-- that game idles at 700 rpm and has none of the new kit's phone controls or
-- assists, which is the old 2017 line of the kit (6.81T: wheels turned by
-- BodyAngularVelocity, grip that is plain Roblox wheel friction set by its
-- "[SS6] Dynamic Friction" plugin, no counter-steer or stability help). Its
-- dash and its drive panel are that game's own screens over the kit's
-- values; they are not built here.
--
-- Then the owner recorded two things in that game for me, front-wheel drive
-- with traction control off: "the straight one. the arrow one i pressed and
-- then took my hands of everything including the accelerator. see what u
-- can do" (`straight.MP4`, `tap_turn.MP4`). Every number below is set to
-- those two recordings and nothing else; TUNING.md "The kit car" has the
-- table of what they show against what this car does.
--
-- The car is the 6.81T kit (Creator Store asset 1218274008, kept in
-- ServerStorage as KIT; its scripts are not in this repo), run by its own
-- scripts. The values reach it as attributes on its Tune module and on its
-- tyre script (server KitCar sets them; scripts/kit_patch.luau added the
-- few lines that read them), so a value is a number, a string or a
-- true/false; `Ratios` is a comma list (reverse, neutral, first, second ...).
--
-- Then the store cars. Asked where the other game's dash comes from, I read
-- three free hajwala uploads from the Creator Store (all the same old kit,
-- front-wheel drive, with a phone add-on) and the owner: "can you make
-- multiple buttons where i can switch through all? including these default
-- store addon ones you talk of". So the KIT tab steps through four cars:
-- mine, then each of the three as it was published (`modes`), nothing of
-- theirs retuned. scripts/kit_store.luau makes their copies in the place.
local KitGearbox = require(script.Parent.KitGearbox)

local KitTune = {}

-- The top row's blue KIT tab, and Z on a keyboard: each kit car in turn
-- (`order`, the ones the place has), then back to your own car.
KitTune.KEY = Enum.KeyCode.Z

-- The kit unanchors its car as the last step of building it; the driver is
-- seated this long after that, seconds (its seat is wired up a moment
-- later, and a driver seated before that gets no dash and no controls).
KitTune.seatWaitS = 2

-- Changing to the kit car and back without the change being seen (the
-- owner, 2026-12-14: "make the transfer of cars more seemless/quick so the
-- user doesnt notice its a different car kind of"). The kit car is built
-- and held `underM` metres under the road where your car stands (out of
-- sight; CarConfig's spawn.fallBelowM, 30, re-parks a car of ours lower
-- than that, and ours waits at the same depth), then put in your car's
-- place in one step, at its speed if `keepSpeed`. `clearS`: the longest
-- the step waits for the driver to be out of the old seat; `sitAgainS`:
-- between one try at the new seat and the next.
-- `keepOverMs`: slower than this (m/s) it simply starts at rest;
-- `keepForS`: the longest the client goes on setting the speed while it
-- waits to be given the car, and `keepTook`: the share of it the car must
-- show for the speed to count as taken.
-- `keepThroughVisit`: the kit car driven into the garage or the dealership
-- is held under the road and put back on the way out, not built again (the
-- owner, 2026-12-15: "why is there such an extensive paude between
-- clicking dealership and getting to the dealership now", "remove the
-- black screens also now where they arent needed"; the way out was 3.7 to
-- 4.2 s of black while a new one built itself). A new one is still built
-- when the car or its look changed inside. False: built again each time.
KitTune.swap = { underM = 12, keepSpeed = true, clearS = 0.5, sitAgainS = 0.3, keepOverMs = 1, keepForS = 0.6, keepTook = 0.6, keepThroughVisit = true }

-- The lamps in the kit car (client KitLamps; the owner, 2026-12-15: "make
-- sure the lights work like they did before"). `brakeOver`: the kit's
-- brake value (0 to 1) above which the brake lights are on, the 0.05 our
-- own cars use on their brake pedal (CarControls).
KitTune.lamps = { brakeOver = 0.05 }

-- How long a client waits for the body of the car of ours before it copies
-- it onto the kit car (client KitCar `dress`): that body is mounted on each
-- client a moment after the car arrives, and at a spawn the kit car can
-- be there first.
KitTune.dressWaitS = 10

-- The driver is seated where our car's driver's seat is in the body drawn
-- over the kit, not on the kit's own seat in the middle of the car. Owner
-- 2026-12-13: "see if my character can be moved to appear more like he's in
-- the front seat ... in third person. it looks like my character is just in
-- the middle of the car as i can see him from the back window". The kit
-- makes its driver weightless, so the drive does not change. false puts the
-- driver back on the kit's seat.
KitTune.driverSeat = true

-- The kit's traction control is switched off as the car is entered, the way
-- the recordings' driver has it (the kit's own key, sent through its own
-- input).
KitTune.tcsOff = true

-- The old kit's automatic starts in neutral: with this on, the client
-- presses the kit's own shift-up key once as the car is entered, so the gas
-- moves it. Reverse stays the kit's way: Q twice (first, neutral, reverse),
-- then the gas backs the car up; E twice for first again. (Tried
-- 2026-12-12: reverse picked for the driver when the brake is held at a
-- standstill. The kit's reverse is driven by the gas, not the brake, so the
-- car sat still in reverse; removed.)
KitTune.firstGearOnEntry = true

-- Phone controls (client KitTouch): the old kit has none, and its dash is a
-- big dial for a desktop. The owner, 2026-12-12: "i cant test on phone cuz
-- there is a huge speedometer and no buttons for me to use". Sizes and
-- places are in units of a 354 px tall phone screen (the owner's, under the
-- top bar), scaled to the screen; a place is the block's near bottom corner
-- from the screen's bottom corner (left for the arrows, right for the
-- rest). Places follow the other game's recordings: arrows left, pedals
-- right.
KitTune.touch = {
	designHeight = 354,
	displayOrder = 20,
	-- How the controls are drawn, in the LOOK chip's order (client KitTouch
	-- has what each is). The pick is kept on the player in `lookAttribute`.
	looks = { "dark", "addon", "plain", "own" },
	lookAttribute = "KitButtons",
	-- Places off the reference game's recording (1212 x 560 there).
	arrow = Vector2.new(76, 96),
	leftAt = Vector2.new(8, 6),
	rightAt = Vector2.new(90, 6),
	gas = Vector2.new(80, 150),
	gasAt = Vector2.new(8, 6),
	brake = Vector2.new(72, 108),
	brakeAt = Vector2.new(94, 6),
	lever = Vector2.new(56, 44),
	leverAt = Vector2.new(102, 120),
	chip = Vector2.new(60, 32),
	chipAt = Vector2.new(8, 112),
	-- The strip, bottom centre: the readout row, the rpm bar, the keys.
	stripWidth = 260,
	stripTop = 30,
	stripBar = 3,
	stripRow = 44,
	-- A store car's own phone buttons (by name), shown for the `own` look.
	ownPanels = { "Buttons" },
	-- A store car's own engine button (by name, in its interface), made
	-- this big and stood this far over the strip under our looks.
	startButtons = { "Start" },
	start = Vector2.new(130, 40),
	startGap = 6,
	-- The dark look: how see-through a box is, and a pedal's slots.
	darkAlpha = 0.45,
	slotAlpha = 0.55,
	gasBars = 6,
	brakeBars = 4,
	-- The add-on's own pictures ("A-Chassis Mobile Support", Creator Store
	-- asset 8406984706), for the `addon` look and the lever.
	addon = {
		gas = "rbxassetid://8764467392",
		brake = "rbxassetid://8764468687",
		lever = "rbxassetid://8764470582",
	},
	-- Between the kit's shift keys when D / R steps through neutral, s.
	shiftGap = 0.3,
	-- After a finger leaves the lever, how long the kit's dash is given to
	-- say it is off before it is switched off for you, s.
	leverCheck = 0.15,
	-- The kit's own speed scale for km/h (its gauges: a stud is 10 inches).
	kmhPerStud = (10 / 12) * 1.09728,
	-- A car's own panels hidden on a phone under our looks (by name, in
	-- its interface): the old kit's dial, tyre picture and key window, and
	-- the store cars' gauges and phone buttons.
	hide = { "AC6T_Stock_Gauges", "[SS6] Dynamic Friction", "AC6_Controls_Module", "NFSHeat_Gauge", "Gauge", "Buttons", "Gauges", "Mobile", "Tires", "GForces", "Power Graphs", "Controls Module" },
}

-- The row of buttons, one for each kit car and one for your own (client
-- KitCar), in the phone controls' units (`touch.designHeight`).
KitTune.pick = {
	-- Off since 2026-12-14: the drive menu (Shared.DriveChoices, client
	-- DriveMenu) picks the kit car and opens TUNE; the owner, "cleanup the
	-- reamining test UI". true draws the row again, for trying a parked car.
	on = false,
	-- From the top of the screen (under Roblox's own bar).
	top = 44,
	size = Vector2.new(92, 34),
	gap = 6,
	-- Buttons across before a second row starts (5 until the whole list
	-- came back, 2026-12-13: 24 cars are four rows of six on a phone).
	perRow = 6,
	-- The settled car, on a button of its own on the line above the rest
	-- with MY CAR and TUNE (the owner: "have kit as a sepperate red
	-- button"): its word and its red (UITheme's beacon), always filled;
	-- a pale edge of this many units while you are in it.
	main = "loose16Swing",
	mainLabel = "KIT",
	mainEdge = 2,
	text = 13,
	own = "MY CAR",
	-- On a tall desktop window the row stops growing here.
	maxUnit = 1.6,
}

-- The TUNE panel (client KitSliders; a TUNE button on the kit cars' row
-- while you are in one): numbers the owner moves on the phone between
-- drives. 2026-12-13: of the rear, "a tiny bit too grippy if u can make a
-- slider or something for it"; "also make a slider for front weight"; and
-- of the swings, "another big place i think it still differs is bite when
-- i click the other turn button".
--   rear:  the rear tyres' grip (`tires.RMaxFriction`). Lower = the tail
--          lets go sooner and swings further.
--   front: the share of the weight on the front wheels, percent
--          (`tune.WeightDist`). Higher = the nose pinned, the tail swings
--          round it.
--   bite:  degrees past the kit's lock the wheels turn while an arrow is
--          held against the slide (client KitCounterSteer). 0 = the kit's
--          lock. At about 10 the replay spun the car ("too wild and
--          spinny"), so small steps.
-- rear and front rebuild the car where it stands (the server lays them
-- like a mode's own numbers, within these ranges); bite goes to the client's
-- counter-steer. All three wait for APPLY since 2026-12-15. A slider
-- starts at the car's own number and goes back to it when the car is
-- picked again.
-- `live`: felt at once as it is moved (the client alone uses it); the
-- others build the car again, so they wait for APPLY.
export type Catch = {
	closeGain: number?,
	rateDegS: number?,
	paceS: number?,
	paceFloorDegS: number?,
	paceFloorHeldDegS: number?,
	holdDeg: number?,
	holdEaseS: number?,
	paceStrength: number?,
	paceFrom: number?,
	frontGrip: number?,
}
export type Slider = { key: string, label: string, min: number, max: number, step: number, format: string, live: boolean? }
KitTune.sliders = {
	items = {
		{ key = "rear", label = "REAR GRIP", min = 0.2, max = 0.5, step = 0.01, format = "%.2f" },
		{ key = "front", label = "FRONT WEIGHT", min = 40, max = 75, step = 1, format = "%d%%" },
		-- (Steps of a half since 2026-12-15, for the owner's default of
		-- +2.5: whole degrees and "+%d" before.)
		-- (To +4 at most and waiting for APPLY as the other two do, the
		-- owner, 2026-12-15: "make max arrow bite 4", "make it so u have
		-- to click apply for the arrow bite tune to apply as well"; it went
		-- to +15 and was felt as it was moved, `live = true`.)
		{ key = "bite", label = "ARROW BITE", min = 0, max = 4, step = 0.5, format = "+%g" },
	} :: { Slider },
	-- The kit's own front share, for a car whose tune does not set one.
	kitFront = 52,
	-- The panel (client KitSliders), in the UI's reference pixels, drawn
	-- with the UI kit as Settings and the drive menu are (the owner,
	-- 2026-12-14: "improve the tuning menu for the a chasis a lot to match
	-- the rest of the settings"; it was a flat dark box of plain bars in
	-- the phone controls' units, and every move of a bar built the car
	-- again). `top`: under the top row. `head`: the row of its title and
	-- its two buttons. A row is its words (`label`) over its line: - and +
	-- (`step` square, a thumb's size: 25 was too small to hit, 2026-12-13)
	-- either side of the rail (`rail` thick, its knob `thumb` across,
	-- `held` times that under a finger). `mark`: the tick on the rail
	-- where the car's own number is.
	top = 70,
	width = 340,
	pad = 12,
	head = 50,
	press = 44,
	row = 62,
	label = 16,
	gap = 6,
	step = 44,
	rail = 6,
	thumb = 20,
	held = 1.2,
	mark = Vector2.new(2, 12),
	applyWide = 104,
	resetWide = 84,
	openFrom = 0.97,
	button = "TUNE",
	apply = "APPLY",
	reset = "RESET",
}

-- Laid over every kit car's "A-Chassis Tune": nothing that changes how it
-- drives.
KitTune.common = {
	LoadDelay = 0.5, -- kit: 3, the wait before the chassis builds itself
	-- Keys only, merged into the kit's own: two of its keys are ones this
	-- game uses (M opens our GARAGE, R is a row key), and its lever is on
	-- Space as in our own cars (kit: P). Client KitCar stops Space jumping
	-- the driver out of the seat.
	Controls = {
		PBrake = Enum.KeyCode.Space,
		ToggleTransMode = Enum.KeyCode.LeftBracket,
		ToggleMouseDrive = Enum.KeyCode.RightBracket,
	},
} :: { [string]: any }

-- Kit Classic's numbers, laid over the 6.81T kit's "A-Chassis Tune".
local classicTune = {
	Config = "FWD", -- kit: AWD; the recordings are front-wheel drive
	-- The recordings' dash: first gear holds to 132 km/h with the engine at
	-- about 7,400, then second at 31.9 rpm for each km/h. On the kit's own
	-- 2.6 stud wheel that is these ratios with a final drive of 1 (kit:
	-- 0.8 with 16.6 / 12.3 / 9.8 ..., which is 50 km/h in first). Server
	-- KitCar scales the final drive by the wheel our car's body gives it.
	-- Measured: shift at 132 km/h, 32.3 rpm per km/h in second.
	FinalDrive = 1,
	Ratios = "6.5,0,6.461,3.983,2.9,2.3",
	PeakRPM = 7050, -- kit: 6000
	Redline = 7400, -- kit: 7000; the recording's first gear sits at 7,360 to 7,490
	-- The automatic shifts by road speed (kit: by rpm, which would shift
	-- the moment the spinning front wheels reach the limiter).
	AutoShiftMode = "Speed",
	-- Enough to keep the front wheels spinning all the way through first,
	-- as the recording's do (rpm at the limiter from 2 s to 10 s): the
	-- launch is then set by the front tyres' grip alone, not by this (kit:
	-- 250, which cannot turn the wheels at all on gearing this tall).
	Horsepower = 3000,
	-- No push with the pedal up (kit: 3% throttle at idle, which on this
	-- much power is a real shove). The recording's car loses 3.5 km/h a
	-- second coasting in second; measured here 3.4.
	IdleThrottle = 0,
	WeightDist = 60, -- kit: 50; a front-drive car's nose-heavy share
} :: { [string]: any }

-- Kit Classic's tyres, laid over the kit's tyre numbers (`tiresAt`). The old
-- kit's grip is the wheel part's Roblox friction: `Target` is a rolling
-- tyre's, `Min` what a spinning or locked one falls to.
local classicTires = {
	-- No tyre wear (kit: on, grip falling as the tyres are used up).
	TireWearOn = false,
	-- The wheel's friction decides against the road's (kit: 1, an even
	-- share with whatever the road's material is).
	FFrictionWeight = 100,
	RFrictionWeight = 100,
	-- Front grip from the straight recording: 14 km/h a second on spinning
	-- front wheels, 0 to 132 km/h in 10 s (kit: 0.7). 0.3: 110 km/h by 5 s.
	-- 0.15: 14.0 km/h a second, 133 at 10 s.
	FTargetFriction = 0.15,
	FMinFriction = 0.075,
	-- Rear grip from the tap recording: one 0.45 s arrow at 147 km/h, the
	-- gas let go 0.75 s after it, hands off. Theirs is about 30 degrees out
	-- at 1.7 s and side-on at 2.5 s. 0.15: straight again (0 degrees).
	-- 0.10: 6 degrees and straight. 0.08: 29 degrees at 1.7 s, 91 at 2.5 s.
	-- 0.06: 63 and 168.
	RTargetFriction = 0.08,
	RMinFriction = 0.04,
} :: { [string]: any }

export type Mode = {
	name: string,
	blurb: string,
	-- The car's name in ServerStorage (the place holds it, not git). A
	-- mode whose car is missing is left off the switch.
	kit: string,
	tune: { [string]: any },
	tires: { [string]: any },
	-- Where the kit keeps its tyre numbers, under its Tune's Plugins: the
	-- script `tires` is laid over. Only a kit patched to read them.
	tiresAt: { string }?,
	-- Plugins of the kit left off the car (by name, under its Tune's Plugins).
	dropPlugins: { string },
	-- The kit's wheels made the size of our car's (the final drive goes
	-- with them). Off, a wheel keeps the kit's size and is only moved.
	fitWheelSize: boolean,
	-- The car ships phone buttons of its own (the LOOK chip's `own`).
	ownButtons: boolean,
	-- The wheels' own Roblox friction, front and rear, for a car with no
	-- grip plugin (the store sedan): the same grip whether a wheel holds
	-- or spins. `weight` 100 makes the number literal against the road's.
	wheels: { front: number, rear: number, weight: number }?,
	-- The phone lever stays on after a tap and goes off with the next
	-- (off: on only while a finger is on it).
	leverLatch: boolean?,
	-- The two ways to make the car and the chassis the same size (the
	-- owner, 2026-12-13: "make 2 solutions - one where the car is just
	-- downscaled and another where the chasis is upscaled and drive is
	-- corrected to match exactly"). Our cars are drawn 1.2 times real size
	-- (CarCatalog `scale`); the kit is real size, so on 1.6 Loose every
	-- car's wheels sat 24 to 38 cm inside its arches at each end
	-- (TUNING.md "The kit and our cars' size").
	--   trueSizeLook: the body drawn over the kit at its real size (its
	--     catalog scale taken back out, client KitCar). Nothing of the
	--     drive changes.
	--   kitScale: the kit itself grown by this, wheels and their spacing
	--     (server KitCar), with every number of its tune that is a length
	--     or a torque at the wheel grown with it (KitTune.sizeNumbers16).
	trueSizeLook: boolean?,
	kitScale: number?,
	-- How hard the car is to swing round, as a share of the kit's own (1 or
	-- nil = the kit's). Under 1 the car turns faster for the same tyre
	-- forces, into a slide and back out of it: the weight block is made
	-- shorter and narrower at the same weight, nothing else (server KitCar
	-- `swingWeight`). The owner's 15-53 recording, 2026-12-13: its car stops
	-- a swing near 70 degrees and is straight again in half a second, where
	-- ours went past 90 and hung there. Lower = quicker both ways.
	swingShare: number?,
	-- The third way (the owner, 2026-12-13, after driving both: the small
	-- body "does drive a lot better but it just looks wierd"): the kit as
	-- it ships and the body at its full size, with the wheels the player
	-- sees left in the body's arches and made to copy the kit's unseen
	-- ones (client KitCar `drawWheels`). Nothing of the drive changes.
	drawnWheels: boolean?,
	-- The kit exactly as it ships: its own body, wheels, tune, tyres, keys,
	-- phone buttons and dash. Nothing in `tune`, `tires` or KitTune.common
	-- is laid on it, and nothing of ours is drawn over it.
	stock: boolean?,
	-- The stock car physically (its own body, wheels and collisions, no
	-- box of ours, our look drawn over) with `tune` and `tires` laid on it.
	bare: boolean?,
	-- Counter-steer of ours for a kit that has none (client
	-- `KitCounterSteer`): with the arrows released the front wheels turn by
	-- the sideways share of the car's speed times the lock times `gain`, at most `rateDegS` degrees a
	-- second, above `minKmh`; an arrow share of `steerThresh` hands the
	-- wheels back to the driver.
	counterSteer: { gain: number, minKmh: number, rateDegS: number, steerThresh: number, againstDeg: number?, againstExtraDeg: number?, maxDeg: number?, holdDeg: number?, catchMinDeg: number?, catchPastDeg: number?, catchReturnS: number?, catchDamp: number?, catchRateDegS: number?, catchGraceS: number?, paceS: number?, paceFloorDegS: number?, paceFloorHeldDegS: number?, paceStrength: number?, holdEaseS: number? }?,
	-- true: this car's front tyres smoke on the road whatever
	-- KitTune.frontRoadSmoke says (the "before" car).
	frontRoadSmoke: boolean?,
}

-- The cars on the switch. `name` is shown when it is switched to. The three
-- store cars are as their uploaders published them: their tune, their
-- tyres, their plugins. Only their bodies are not shown (ours is put on;
-- they are real makes) and `common` is laid over them. What each one is:
-- TUNING.md "The kit cars".
-- The two cars on the newer kits (modes.ac16 / ac17, where the why is).
-- Shared by both: front-wheel drive; no stalling (the other game has no
-- ignition); the automatic picking drive and reverse by itself from a stop
-- ("Old": the kit's own choice on a phone); one grip per axle whether a
-- tyre holds or spins, which is what the recordings' steady launches show.
--
-- NOT READY, and so not in `order`: measured 2026-12-12, on the kit's own
-- gearing it sits 8 s at about 1,900 rpm before pulling away (then 10 km/h
-- a second at 7,500 rpm), and on the taller gearing below its 208 lb-ft
-- engine bogs at 1,500 rpm (15 km/h after 13 s); with PeakTorque 450 the
-- engine read 1 rpm and never pulled. Its clutch and engine want reading
-- before more numbers are tried.
local AC16_TUNE: { [string]: any } = {
	Config = "FWD", -- kit: AWD
	Stall = false,
	AutoShiftVers = "Old",
	FinalDrive = 1.585, -- kit: 3.6
}
local AC16_TIRES: { [string]: any } = {
	-- This kit never reads TireWearOn: a tyre's grip is FMaxFriction less
	-- what its temperature costs, and a cold tyre (22 degrees) costs 0.62,
	-- which left a 0.47 rear with none at all. The temperature is pinned
	-- where it costs 0.01 (measured: 0.99 front, 0.46 rear).
	AmbientTemp = 70,
	FMaxTemp = 70,
	RMaxTemp = 70,
	SaveHeatData = false,
	FDirtLoss = 0,
	RDirtLoss = 0,
	FMaxFriction = 1.0, -- kit: 1.7
	RMaxFriction = 0.47, -- kit: 1.7
}
-- The 1.7.2 car. Engine as the kit ships it: a 7,500 limiter, shifting at
-- 7,000 by road speed (the fourth recording sits at 7,400..7,500 in first;
-- the first one shifts at 7,050).
local AC17_TUNE: { [string]: any } = {
	Config = "FWD", -- kit: AWD
	Stall = false,
	AutoShiftVers = "Old",
	-- Ours are drawn (KitTouch); the kit's own phone buttons stay away.
	Mobile = false,
	-- The first recording's dash: 52 rpm for each km/h in first, the shift
	-- at 135 km/h and 7,050 rpm. On the kit's own 2.4 stud wheel (server
	-- KitCar scales it to our wheel). Measured with the gas held: first
	-- gear to 128..138 km/h. Kit: 3.621, which shifts at 78; 1.93 shifted
	-- at 107.
	FinalDrive = 1.585,
	-- The shift 50 rpm over ShiftRPM, as the first recording's (kit: -200).
	AutoUpThresh = 50,
	-- U is one of this game's row keys.
	Controls = { ToggleCS = Enum.KeyCode.BackSlash },
}
local AC17_TIRES: { [string]: any } = {
	-- One grip per axle, no heat or wear (this kit does read it).
	TireWearOn = false,
	-- Front: the gas-held launch. Measured 12, 28, 43, 57, 71, 85, 98
	-- km/h at 1..7 s with the rpm at 7,440..7,480 (the third recording:
	-- 14.6 km/h a second). Kit: 1.7.
	FMaxFriction = 1.0,
	-- Rear: the fourth recording's launch with the lever latched, where
	-- the locked rear tyres drag against the front ones' pull: 26, 54, 99
	-- km/h at 5, 10, 17.5 s. Measured here: 0.62 gives 13, 35, 61 at 4,
	-- 10, 18 s; 0.47 gives 30, 60, 96 at 5, 10, 17.5 s. Kit: 2.0.
	RMaxFriction = 0.47,
	-- The kit brakes and shakes a car whose tyres are on sand; our
	-- highway's shoulders are sand and the other game's road has none.
	SandForce = 0,
	DirtBumps = 0,
}

KitTune.modes = {
	classic = {
		name = "Kit Classic",
		blurb = "the old kit, set to your two recordings",
		kit = "AChassis681T",
		tune = classicTune,
		tires = classicTires,
		tiresAt = { "[SS6] Dynamic Friction", "Simulated" },
		-- AC6_Boost_Sound, the supercharger's whine: as published it sends
		-- the server a missing pitch and volume for two of its three sounds
		-- every frame (its line `local WP,WV,BP,BV,HP,HV = 0` sets only the
		-- first), and the kit's sound handler errors on each one, some 60
		-- errors a second (measured 2026-12-12). The engine's own sound is
		-- another plugin and stays.
		dropPlugins = { "AC6_Boost_Sound" },
		fitWheelSize = true,
		ownButtons = false,
	},
	-- The Store Pack's car set toward the recordings. The owner, 2026-12-12,
	-- of the store cars: "your right i think the other games are built on
	-- these", then "try to pointpoint which of these modes the refference
	-- game was built on and tune it to drive similar. dont matter too much
	-- about degrees etc but more about fluitiy and control". The recording's
	-- gearing fits the pack's stock gears on a final drive a third as
	-- short (first gear to 135 km/h), so the pack's car is the base.
	match = {
		name = "Kit Match",
		blurb = "the store pack's car, tuned to your recordings",
		kit = "Kit_StorePack",
		tune = {
			-- pack: 1.5. Its stock gears then run first to 137 km/h at 7,270
			-- rpm (recording: 135 at 7,050).
			FDMult = 0.5,
			-- pack: 300, which on this gearing and grip only spins the
			-- wheels. 150 measured 15 km/h a second (recording 13.9) with
			-- the wheels spinning from 3 s on; 80 keeps them rolling but
			-- gains only 5 to 8.
			Horsepower = 140,
			IdleThrottle = 0, -- pack: 3; coasting loses 2.6 km/h a second (recording 3.5)
			AutoShiftMode = "Speed", -- pack: "RPM", which shifts up on wheelspin at 4 km/h
			PeakRPM = 7050, -- pack: 6200
			Redline = 7400, -- pack: 7600
		},
		-- The grip is the wheels' own friction and nothing else, front over
		-- rear. The pack's own rule (a rolling tyre keeps a third of its
		-- grip with TCS off, a dragging one all of it) was tried first and
		-- is a knife edge here: one setting spun the car on one run and did
		-- nothing on the next two, because under full gas the front wheels
		-- spin and the arrows do nothing. With it off (ratio 1) two runs
		-- agree: 6 / 3, 23 / 16, 86 / 75 degrees at 0.9, 1.7 and 2.5 s, then
		-- round to about 180 (recording 10, 30, 90, 150).
		tires = {
			TireWearOn = false,
			TCSOffRatio = 1, -- pack: 1/3
			WheelspinRatio = 1, -- pack: 1/1.1
			WheelLockRatio = 0.5, -- pack: 1/2; a wheel sliding side-on
			FFrictionWeight = 100, -- pack: 1 (the road's own grip mixed in)
			RFrictionWeight = 100,
			FTargetFriction = 0.20, -- pack: 0.7
			FMinFriction = 0.10,
			-- The knob for how readily the tail goes: lower = sooner and
			-- further round, higher = it holds (0.14 and up did not slide
			-- from a tap in the same family of trials).
			RTargetFriction = 0.105, -- pack: 0.7
			RMinFriction = 0.0525,
		},
		tiresAt = { "[SS6] Dynamic Friction", "Simulated" },
		dropPlugins = {},
		fitWheelSize = false,
		ownButtons = true,
	},
	-- Creator Store asset 16653372283, a pack of four hajwala cars with one
	-- tune: this is its 2007 sedan.
	pack = {
		name = "Store Pack",
		blurb = "a free hajwala pack's car, as published",
		kit = "Kit_StorePack",
		tune = {},
		tires = {},
		dropPlugins = {},
		fitWheelSize = false,
		ownButtons = true,
	},
	-- Creator Store asset 14322757408, one front-wheel-drive hajwala sedan.
	sedan = {
		name = "Store Sedan",
		blurb = "a free hajwala sedan, as published",
		kit = "Kit_StoreSedan",
		tune = {},
		tires = {},
		-- Its lamp plugins look for lamp parts of its own body.
		dropPlugins = { "LightAddon", "EpicLights_V3BETA2" },
		fitWheelSize = false,
		ownButtons = true,
	},
	-- The newer A-Chassis line, which the other game is built on: the owner
	-- opened it on a computer (2026-12-12) and its controls panel says
	-- "A-Chassis 1.6" on some cars and 1.7 on others. The official kits'
	-- stock limiters are the two in the recordings (1.6.6: 9,000, shifting
	-- at 8,500; 1.7.2: 7,500, shifting at 7,000; both by road speed). Set
	-- here: the drive layout, the gearing off the dash, grip from the
	-- gas-held launches, and a lever that stays on (KitTouch), as the
	-- owner drives it. Steering and the kit's counter-steer are stock.
	ac16 = {
		name = "AC 1.6",
		blurb = "the official 1.6.6 kit, set to your white sedan recording",
		kit = "Kit_AC166",
		tune = AC16_TUNE,
		tires = AC16_TIRES,
		tiresAt = { "Tires", "Tune" },
		dropPlugins = {},
		fitWheelSize = true,
		ownButtons = false,
		leverLatch = true,
	},
	-- The owner, 2026-12-12, after AC 1.7 ("not great at all... way less
	-- physics", its back wheels looked stationary): "maybe if you first
	-- just used a car that has this chassis in it and worked on it through
	-- that first". No free Creator Store car with a body turned out to be
	-- on the 1.6 / 1.7 kits (ten looked at; all on the old 6.x line), so
	-- these two are the official kits themselves, which ship as a plain
	-- block car: all-wheel drive, their own tyres, nothing changed.
	stock17 = {
		name = "1.7 Stock",
		blurb = "the official 1.7.2 kit exactly as it ships",
		kit = "Kit_AC172",
		tune = {},
		tires = {},
		dropPlugins = {},
		fitWheelSize = false,
		ownButtons = true,
		stock = true,
	},
	stock16 = {
		name = "1.6 Stock",
		blurb = "the official 1.6.6 kit exactly as it ships",
		kit = "Kit_AC166",
		tune = {},
		tires = {},
		dropPlugins = {},
		fitWheelSize = false,
		ownButtons = true,
		stock = true,
	},
	-- The owner, 2026-12-12, with the two stock cars in hand: "go step by
	-- step. just how it drives not the turning. just driving straight on
	-- road sand etc. tune everything that you know for sure right now".
	-- This is 1.7 Stock (same body, wheels, suspension, steering and rear
	-- tyres) with five numbers changed, each one alone and measured against
	-- a number read off the owner's recordings (TUNING.md "1.7 Step" has
	-- every run). Traction control is switched off on entry as for the
	-- other cars: the recordings sit on the limiter from 3 km/h.
	step17 = {
		name = "1.7 Step",
		blurb = "1.7 Stock with the straight-line numbers from your recordings",
		kit = "Kit_AC172",
		tune = {
			-- kit: "AWD". The recordings' cars spin their front wheels on
			-- the limiter while the car gains speed slowly. Alone: fronts
			-- at the limiter from 2 s, 18 km/h a second.
			Config = "FWD",
			-- kit: 3.621 (first gear ends at 57 km/h). First recording:
			-- first gear runs to 135 km/h at 7,050 rpm. Measured: the
			-- shift at 127 to 130 km/h, on the kit's own shift rule.
			FinalDrive = 1.585,
			-- kit: 500 (gas off at 130 km/h lost 7.4 km/h a second; at 0
			-- it lost 2.3). First recording: 3.5. Measured: 3.4.
			EBrakeForce = 120,
			-- kit: 1000, which holds the car still against the engine
			-- (22 s of gas, 0 km/h). Fourth recording, lever lit the whole
			-- run: 26 / 54 / 86 / 99 km/h at 5 / 10 / 15 / 17.5 s. At 370:
			-- 18 / 39 / 61. At 320: 25 / 53 / 81 / 95. The rear wheels
			-- keep turning (89 rad/s at 98 km/h); the rear tyres are the
			-- kit's.
			PBrakeForce = 320,
		},
		tires = {
			-- kit: 1.7 (20 km/h a second with the fronts spinning). Third
			-- recording: 14.6 km/h a second from 26 to 135 km/h. At 1.25:
			-- 14.2. At 1.28: 14.7. The kit's wear and heat stay on.
			FMaxFriction = 1.28,
			-- kit: 20 and 100, which hold this car at 11 km/h on our sand
			-- and stop it in 2 s from 123 km/h. Clip 2 crosses the dirt
			-- median at 166 km/h and again at 200, in dust, losing a few
			-- km/h. Off, as the 1.6 kit ships (it has no sand rule).
			SandForce = 0,
			DirtBumps = 0,
		},
		tiresAt = { "Tires", "Tune" },
		dropPlugins = {},
		fitWheelSize = false,
		ownButtons = false,
		-- The fourth recording's lever is lit from the first frame to the
		-- last with both thumbs busy: it latches.
		leverLatch = true,
		bare = true,
	},
	-- The owner's three clips of 2026-12-12 (23:13, 23:14, 23:15; gas held
	-- throughout, a car whose panel says 1.6), read frame by frame: speed,
	-- rpm, gear, arrow presses and lever. This is 1.6 Stock physically with
	-- only the straight-line numbers those clips settle (TUNING.md
	-- "1.6 Step" has every run). Nothing here is for turning: the owner,
	-- mid-run, "make sure you are not making a corrupted loop of adjusting
	-- and just do what you know for sure... work incrementally".
	step16 = {
		name = "1.6 Step",
		blurb = "1.6 Stock with the straight-line numbers from your 1.6 clips",
		kit = "Kit_AC166",
		tune = {
			-- kit: "AWD". As 1.7 Step: the fronts spin, the car gains slowly.
			Config = "FWD",
			-- kit: 3.6 (124 rpm per km/h in first). The clips shift 1>2 at
			-- 135 km/h and 2>3 at 217, the kit's own gear spacing (1.62),
			-- at about 7,050 rpm. Measured: shifts at 135 and 218.
			FinalDrive = 1.516,
			-- kit: 9000 and 8500. The clips never read above 7,490 rpm.
			Redline = 7500,
			ShiftRPM = 7050,
			-- The engine. kit: 208 lb-ft peak, 89 at idle, 169 at the
			-- redline, capped at 400 hp, which on this gearing bogs at
			-- 1,500 rpm with no wheelspin (11, 21, 29 km/h at 1, 2, 3 s;
			-- the clips sit at 6,000 to 7,400 rpm from 20 km/h). Set so the
			-- time to each speed follows clip 1: 69 km/h at 5 s (clip 71),
			-- 218 at 17 s (221), 263 at 22 s (262), 288 at 26 s (290).
			-- Slower than the clip between 125 and 160 km/h by up to 1.3 s.
			HPLimit = 0,
			IdleTorque = 500,
			PeakTorque = 720,
			RedlineTorque = 330,
			-- kit: 3000. Clip 3, lever lit: 5.7 km/h a second, 100 km/h at
			-- 18 s. At 320: 4.1 and 68. At 270: 5.3 fading to 4, 81 at
			-- 18 s. Still short of the clip; left here, not chased.
			PBrakeForce = 270,
		},
		tires = {
			-- The kit's tyres start cold and grip harder as they warm, so
			-- second and third gear pulled 17 km/h a second where the clips
			-- hold 14.2 through both. Held at one temperature, the grip is
			-- one number.
			AmbientTemp = 70,
			FMaxTemp = 70,
			RMaxTemp = 70,
			SaveHeatData = false,
			-- kit: 1.7. Clips 1 and 2: 14.2 and 14.3 km/h a second in
			-- first. Measured: 14.4.
			FMaxFriction = 0.9,
		},
		tiresAt = { "Tires", "Tune" },
		dropPlugins = {},
		fitWheelSize = false,
		ownButtons = false,
		leverLatch = true,
		bare = true,
	},
	ac17 = {
		name = "AC 1.7",
		blurb = "the official 1.7.2 kit, set to your latest recording",
		kit = "Kit_AC172",
		tune = AC17_TUNE,
		tires = AC17_TIRES,
		tiresAt = { "Tires", "Tune" },
		dropPlugins = {},
		fitWheelSize = true,
		ownButtons = false,
		leverLatch = true,
	},
	-- The store sedan's car set toward the owner's third recording
	-- (2026-12-12, gas held from a standstill, steering only until one
	-- handbrake pull at 27 s). The owner's hunch was that the other game is
	-- built on this car rather than the pack's, and the recording agrees
	-- on the two things that tell the store cars apart:
	--   * the rpm sits at the limiter (8,100..9,000) from 26 km/h to 155
	--     and the car never leaves first gear: shifting by road speed,
	--     which only this store tune does (the pack's shifts by rpm and
	--     goes up a gear the moment its wheels spin);
	--   * it gains 14.6 km/h every second the whole way with its wheels
	--     spinning: grip that does not change with wheelspin, which is a
	--     car with no grip plugin. Only this one has none.
	-- So: its fixed wheels at lower grip, taller gearing, a 9,000 limiter.
	sedanMatch = {
		name = "Sedan Match",
		blurb = "the store sedan's car, tuned to your third recording",
		kit = "Kit_StoreSedan",
		tune = {
			-- First gear to 173 km/h at 9,000 rpm on this car's 2.48 stud
			-- wheel: the first recording's 52 rpm per km/h.
			FDMult = 0.43,
			-- The dash's limiter in the recording.
			Redline = 9000,
			PeakRPM = 6000,
			-- Never out of first below the limiter, as in the recording:
			-- the up-shift speed is the one at PeakRPM + this.
			AutoUpThresh = 3000,
			-- Enough to spin the fronts from the first half second and hold
			-- them at the limiter. 1,000 lifted the car off the road; 300
			-- did not spin them until 3.5 s.
			Horsepower = 400,
			-- The engine's curve gives next to nothing at the stock 350 rpm
			-- idle on this gearing (2 km/h after a second).
			IdleRPM = 3000,
		},
		tires = {},
		-- Front 0.187: the stock 0.32 gains 25 km/h a second, the
		-- recording 14.6. Rear: 0.145 and 0.13 only change lane from a
		-- 0.45 s tap at 125 km/h (16 degrees); 0.12 swings to about 175
		-- degrees and the car pulls itself straight under gas, twice the
		-- same. The owner's knob for how easily the tail goes.
		wheels = { front = 0.187, rear = 0.12, weight = 100 },
		dropPlugins = { "LightAddon", "EpicLights_V3BETA2" },
		fitWheelSize = false,
		ownButtons = true,
	},
	-- Creator Store asset 16254272998, a hajwala tune with no car: on the
	-- 6.81T kit's bare car.
	tune = {
		name = "Store Tune",
		blurb = "a free hajwala tune, as published",
		kit = "Kit_StoreTune",
		tune = {},
		tires = {},
		-- NFSHeat_Gauge reads a boost value the 6.81T kit's car has not
		-- ("Boost is not a valid member", 2026-12-12).
		dropPlugins = { "Lights [FE+]", "NFSHeat_Gauge" },
		fitWheelSize = false,
		ownButtons = false,
	},
} :: { [string]: Mode }

-- Set up but not handed over: `ac16` is left off until it drives (see
-- AC16_TUNE). The server builds only cars in `order`, so to test it put
-- it there.
-- The owner, 2026-12-13: "remove all the irrelevant drift options for right
-- now". The switch keeps the four cars being worked on (the two Step cars
-- and the two Loose ones built from them); every other car stays set up
-- here, off the switch. To bring one back, move its id to `order`.
-- 2026-12-13, late: the owner, with 1.6 Swing settled ("ive finalized on
-- our current kit"), wants "this and the other modes we were shuffling
-- though" on the row again to narrow down from: nothing is parked now, the
-- whole list is on the switch (KitTune.order).
-- Minutes later: "remove all the a chasis buttons for now - only show the
-- one we decided on". Parked again, every one.
KitTune.parked = { "loose16Rear", "loose16Front", "loose16", "loose16Drawn", "loose16Quick", "loose16Small", "loose16Big", "loose16Arrow", "loose16Both", "loose16Before", "control16", "ac16", "step16", "step17", "loose17", "stock17", "stock16", "ac17", "classic", "match", "sedanMatch", "pack", "sedan", "tune" }
-- 1.7 Loose: 1.7 Step with the first two turning numbers, kept beside it
-- so the owner can drive both. The owner, 2026-12-13, of the other game
-- against ours: "there back seems loose and fluid and flexible". Their clip
-- 2 shows the front wheels turned against a slide with no arrow pressed,
-- which is this kit's own counter-steer (CSEnabled, left as shipped).
-- Measured, a 0.47 s press at 200 km/h (TUNING.md "1.7 Loose"): the car
-- slides to 32 degrees, holds it about 2 s, loses 5.5 km/h a second and
-- straightens itself; the clip slides to 60 to 70 and loses 5.
do
	local step = KitTune.modes.step17
	local loose = table.clone(step)
	loose.name = "1.7 Loose"
	loose.blurb = "1.7 Step with the steering fade off and a looser rear"
	local tune = table.clone(step.tune)
	-- kit: 260 km/h for both. By 200 km/h the kit has cut the lock and the
	-- steering speed so far that a 0.4 s tap turns the wheels 5 degrees
	-- and a 1 s hold 11, and the car does not swing at all. The clip's car
	-- swings 25 degrees on a 0.4 s tap at 140 km/h. 2000 is no fade.
	tune.SteerDecay = 2000
	tune.SteerSpeedDecay = 2000
	loose.tune = tune
	local tires = table.clone(step.tires)
	-- kit: 2.0, over a front of 1.28: the rear never lets go. 1.0 is the
	-- one value run with the fade off that slid and came back (0.5 and
	-- 0.75 spun the car round). Not searched further.
	tires.RMaxFriction = 1.0
	loose.tires = tires
	KitTune.modes.loose17 = loose
end

-- 1.6 Loose: 1.6 Step with the turning pieces, kept beside it. The 1.6 kit
-- has no counter-steer; the owner's clip shows one (see KitCounterSteer).
do
	local step = KitTune.modes.step16
	local loose = table.clone(step)
	loose.name = "1.6 Loose"
	loose.blurb = "1.6 Step with counter-steer, the steering fade off and a looser rear"
	local tune = table.clone(step.tune)
	-- kit: 300 km/h for both. As 1.7 Loose: a tap does nothing with them.
	tune.SteerDecay = 2000
	tune.SteerSpeedDecay = 2000
	-- The lever locks the rear wheels, as the kit ships (3000) and as the
	-- owner says of the other game (2026-12-13: "when i handbrake in
	-- their game ... the backwheels lock up and the front goes"). 1.6
	-- Step's 270 was set on grippy rears, where locked wheels dragged the
	-- car down; on this car's 0.32 rears a locked wheel drags little.
	-- Lever and gas from rest, km/h at 18 s: 270 gave 81, 3000 gives 86,
	-- the clip 100. The weave on the lever swings a little wider with it.
	tune.PBrakeForce = 3000
	loose.tune = tune
	local tires = table.clone(step.tires)
	-- kit: 1.7. The owner: "there back seems loose and fluid and
	-- flexible". 0.5 with the counter-steer: the car turns in too slowly
	-- (3 degrees of slide at 0.4 s, the clip has 25 at 0.6 s) and is caught
	-- at 11. 0.35: 22 degrees at 0.8 s, 50 at 2 s, back by itself at 3.6 s,
	-- 205 to 194 km/h in 2.5 s (the clip: 207 to 193). TUNING.md
	-- "1.6 Loose".
	-- 0.35 until 2026-12-13, then set between two measured values against
	-- two clips (TUNING.md "1.6 Loose", the tap clip). Right 0.47 s at 205
	-- in second: 0.35 gave 51 degrees, 0.28 gave 83, the clip holds 60 to
	-- 70; 0.32 gives 68. Right 0.37 s in third at 214 to 222: 0.35 gave 23,
	-- 0.28 gave 44 and lost speed, the clip shows about 30 to 35 and gains
	-- speed; 0.32 gives 29 and gains.
	tires.RMaxFriction = 0.32
	loose.tires = tires
	-- The 1.7 kit's counter-steer as it ships: full lock at a full sideways
	-- slide (its CSAmt 100), above 10 km/h, arrows under a tenth. 100
	-- degrees a second is the 1.6 kit's own steering speed with the fade
	-- off (.055 of lock a tick: the 31 degree lock in 0.3 s), which the 1.7
	-- kit's counter-steer also moves at.
	loose.counterSteer = { gain = 1, minKmh = 10, rateDegS = 100, steerThresh = 0.1 }
	KitTune.modes.loose16 = loose
end

-- The 1.6 kit's numbers that go with its size, at the kit's own values
-- (its Tune module, read 2026-12-13); a mode's `kitScale` multiplies each
-- (the mode's own value where it has one). Why each one:
--   * FinalDrive: a wheel k times bigger covers k times the road per turn
--     and pushes with 1/k the force from the same torque. k times the
--     final drive puts back both: the same km/h at the same rpm, the same
--     push at the tyre.
--   * BrakeForce, PBrakeForce, EBrakeForce: the kit applies them as a
--     torque at the wheel (Drive: `#BV.MotorMaxTorque`), so the same 1/k.
--   * The suspension's lengths: the kit builds its arms and springs from
--     these, in studs, round each wheel.
--   * CGHeight: studs over the wheels' centres.
-- Left alone, because the kit sets them by weight and not by size: the
-- car's weight and each wheel's (a bigger wheel is made less dense, so it
-- spins up the same against the same push), the springs' stiffness and
-- damping, the tyres' grip, the engine. AxleSize (the 1.5 stud blocks a
-- wheel hangs on) too: they have weight by their size, and grown they took
-- 7% of the weight from the body (52.3 to 48.4 of Roblox's mass; measured
-- 2026-12-13). Not grown, because they are tables
-- and the kit's patch reads only single values: the weight block's size
-- (already a real car's, 1.80 x 4.55 m) and the suspension's anchor
-- offsets (0.4 and 0.5 studs).
-- The wheels are also further from the car's middle, so the same tyre
-- forces turn it harder: server KitCar's `widenWeight` spreads the weight
-- block out to resist that much more. What no number puts back: the same
-- turn rate slides tyres that far out more. TUNING.md has what it measured.
KitTune.sizeNumbers16 = {
	FinalDrive = 3.6,
	BrakeForce = 4000,
	PBrakeForce = 3000,
	EBrakeForce = 500,
	FSusLength = 1.2,
	RSusLength = 1.2,
	FPreCompress = 0.2,
	RPreCompress = 0.2,
	FExtensionLim = 0.5,
	RExtensionLim = 0.5,
	FCompressLim = 0.3,
	RCompressLim = 0.3,
	FWsBoneLen = 4,
	RWsBoneLen = 4,
	CGHeight = 0.1,
} :: { [string]: number }

do
	local loose = KitTune.modes.loose16
	local small = table.clone(loose)
	small.name = "1.6 Small Body"
	small.blurb = "1.6 Loose with the car drawn at its real size, to fit the chassis"
	small.trueSizeLook = true
	KitTune.modes.loose16Small = small
	local big = table.clone(loose)
	big.name = "1.6 Big Kit"
	big.blurb = "1.6 Loose with the chassis grown 1.2 times, to fit the car"
	-- Our cars' catalog scale.
	big.kitScale = 1.2
	KitTune.modes.loose16Big = big
	local drawn = table.clone(loose)
	drawn.name = "1.6 Drawn Wheels"
	drawn.blurb = "1.6 Loose at full size, its wheels drawn in the arches"
	drawn.drawnWheels = true
	KitTune.modes.loose16Drawn = drawn
	-- The first single step toward the 15-53 recording (owner: "yea go
	-- ahead"): 1.6 Drawn Wheels with 0.6 of the kit's resistance to being
	-- swung round. A first value, not a fitted one.
	local quick = table.clone(drawn)
	quick.name = "1.6 Quick Swing"
	quick.blurb = "1.6 Drawn Wheels, easier to swing round and back"
	quick.swingShare = 0.6
	KitTune.modes.loose16Quick = quick
	-- Steps 2 and 3 toward the same recording (owner: "do 2 and 3"), each
	-- alone on 1.6 Quick Swing and then both, so each can be driven by
	-- itself. First values, not fitted ones.
	-- 2: an arrow held against the slide turns the wheels to 45 degrees
	-- (the kit's lock is 31 to 35). Higher = the opposite arrow pulls the
	-- car back harder.
	local arrow = table.clone(quick)
	arrow.name = "1.6 Swing + Arrow"
	arrow.blurb = "Quick Swing, the opposite arrow turns the wheels further"
	local against = table.clone(loose.counterSteer :: any)
	against.againstDeg = 45
	arrow.counterSteer = against
	KitTune.modes.loose16Arrow = arrow
	-- 3: the rear tyres' grip 0.38 (1.6 Loose: 0.32, set against the 205
	-- km/h clips). Higher = the tail holds more, a swing stops sooner.
	local rear = table.clone(quick)
	rear.name = "1.6 Swing + Rear"
	rear.blurb = "Quick Swing with more rear grip"
	local firmer = table.clone(loose.tires :: any)
	firmer.RMaxFriction = 0.38
	rear.tires = firmer
	KitTune.modes.loose16Rear = rear
	-- 4 (owner 2026-12-13, after driving them: Swing + Rear "is not bad
	-- actually", Swing + Arrow "is horrible ... it feels like the weight is
	-- in the middle of the car when it should feel like the weight/pin down
	-- is at the front ... too wild and spinny"): Swing + Rear with the
	-- weight moved forward, 65% on the front wheels (the kit: 52). The
	-- block is moved, not changed. Higher = the nose is pinned and the tail
	-- swings round it; a first value, not a fitted one.
	local front = table.clone(rear)
	front.name = "1.6 Swing + Front"
	front.blurb = "Swing + Rear with the weight over the front wheels"
	local forward = table.clone(loose.tune :: any)
	forward.WeightDist = 65
	front.tune = forward
	KitTune.modes.loose16Front = front
	-- The one car on the switch (owner, 2026-12-13, after moving the TUNE
	-- sliders: "narow it down to just one of them and start with these
	-- default values: rear grip 0.32, front weight 0.69, arrow bite 2").
	-- Quick Swing's swing weight, with those three as its own numbers; the
	-- sliders start from them.
	local swing = table.clone(quick)
	swing.name = "1.6 Swing"
	-- The owner, later that day, after trying 0.32 / 70 / +3: "ok nevermind
	-- do rear grip : 0.36 , 70% front weight arrow bite : +3 . make these
	-- the defaults" (0.32, 69 and +2 before).
	-- The owner, 2026-12-14: "make default tune 0.36 rear grpi, 72% front
	-- weight, +3 arrow bite" (70 before).
	-- The owner, 2026-12-15: "can u make arrow bite default at +2.5" (+3
	-- before).
	-- The owner, 2026-12-15, later: "make default values for hajwala
	-- rear:0.28, front : 68 , bite 1.5" (0.36, 72 and +2.5 before).
	swing.blurb = "the one kit car: rear 0.28, front 68%, arrow +1.5"
	-- The kit's plugins we have replaced are left off the car, not hidden
	-- (hajwala-main, 2026-12-15; the owner, of the kit car's weight:
	-- "havent we removed a lot of the scripts"; we had hidden its panels
	-- and silenced its sounds, and all of it still ran): its engine sounds
	-- (ours play; without them other players hear none of the kit's), its
	-- dials, its g-force dial and its power graph (our HUD is drawn). Its
	-- aerodynamics, tyres and controls stay: they are the drive.
	swing.dropPlugins = { "Sounds", "Gauges", "GForces", "Power Graphs" }
	local swingTires = table.clone(loose.tires :: any)
	swingTires.RMaxFriction = 0.28
	swing.tires = swingTires
	local swingTune = table.clone(loose.tune :: any)
	swingTune.WeightDist = 68
	-- The gearbox works the same on every device: holding the brake at a
	-- stop puts it in reverse (the brake then backs it up) and the gas puts
	-- it back in first. The kit does that only on a touch screen ("Old");
	-- on a keyboard or gamepad it changes itself to "New", where reverse
	-- and first come only from its shift keys, Q and E (the natl keys
	-- here). The owner, 2026-12-15: "if i hold s enough or break enough
	-- should i switch into reverse ... like in the other 2 modes", then
	-- "that doesnt work... also q and e still do something else like
	-- downshift/upshift". In "Old" its automatic ignores the shift keys.
	swingTune.AutoShiftVers = "Old"
	-- Its key for stepping into its Semi and Manual gearboxes (where Q and
	-- E shift again) moved to F15, a key no player presses; on a gamepad
	-- it was D-pad up, the headlights' button (KitLamps).
	swingTune.Controls = {
		ToggleTransMode = Enum.KeyCode.F15,
		ContlrToggleTMode = Enum.KeyCode.F15,
	}
	swing.tune = swingTune
	local swingSteer = table.clone(loose.counterSteer :: any)
	swingSteer.againstExtraDeg = 1.5
	swing.counterSteer = swingSteer
	KitTune.modes.loose16Swing = swing
	local both = table.clone(arrow)
	both.name = "1.6 Swing + Both"
	both.blurb = "Quick Swing with the arrow's reach and the rear grip"
	both.tires = firmer
	KitTune.modes.loose16Both = both
end

-- 1.6 Before: 1.6 Loose as it was before the tap clip's round, beside it so
-- the owner can drive one after the other (2026-12-13: "make a before and
-- after for these changes"). What that round changed and this puts back:
-- the rear grip (0.35, now 0.32), the lever (270, now locking the rears)
-- and the front tyres' road smoke (on, now off). The camera and the
-- vibration switch are the same on every car.
do
	local after = KitTune.modes.loose16
	local before = table.clone(after)
	before.name = "1.6 Before"
	before.blurb = "1.6 Loose before the tap clip: tighter rear, softer lever, front smoke"
	local tune = table.clone(after.tune)
	tune.PBrakeForce = KitTune.modes.step16.tune.PBrakeForce
	before.tune = tune
	local tires = table.clone(after.tires)
	tires.RMaxFriction = 0.35
	before.tires = tires
	before.frontRoadSmoke = true
	KitTune.modes.loose16Before = before
end

-- 1.6 Control: 1.6 Loose aimed at the feel and not the clips' degrees. The
-- owner, 2026-12-13: "It goes too far and you can't catch it", then
-- "instead of trying to match the clip to the exact degree try to match its
-- general control", "as a separate mode". The car is 1.6 Loose down to the
-- tyres; only the hands on the wheel change (client `KitCounterSteer`).
-- What stopped a catch on 1.6 Loose: in a deep slide the counter-steer
-- already holds the kit's whole 31 degree lock, so an arrow against the
-- slide adds nothing, and the fronts still point 30 to 40 degrees short of
-- where the car is going (TUNING.md "Big swings and catching them").
do
	local control = table.clone(KitTune.modes.loose16)
	control.name = "1.6 Control"
	control.blurb = "1.6 Loose with wheels that reach a deep slide and an arrow that catches it"
	control.counterSteer = {
		gain = 1,
		minKmh = 10,
		steerThresh = 0.1,
		rateDegS = 100,
		-- Each is described in client `KitCounterSteer`; the runs are in
		-- TUNING.md "1.6 Control". None is read off a clip: they are ours,
		-- set for a slide a thumb can catch. The feel knobs, for the owner:
		-- `holdDeg` is how deep a slide may go (it eases to a stop there
		-- over `holdEaseS`: "just an ease", not "a hard wall"); `paceS` is
		-- how long a slide takes to come back (smaller is snappier);
		-- `paceFloorHeldDegS` is how much swing a held arrow carries to the
		-- other side (0 lands straight every time); `catchGraceS` is how
		-- long a late thumb is forgiven (0.35 stopped a weave: a held arrow
		-- swung 7 degrees through, 0.12 swings 47).
		maxDeg = 75,
		holdDeg = 80,
		holdEaseS = 0.25,
		catchMinDeg = 10,
		catchPastDeg = 6,
		catchReturnS = 0.5,
		catchDamp = 0.1,
		catchRateDegS = 500,
		catchGraceS = 0.12,
		paceS = 0.4,
		paceFloorDegS = 20,
		paceFloorHeldDegS = 90,
		paceStrength = 12,
	}
	KitTune.modes.control16 = control
end

-- Laid on every car's tyre settings before its own, a stock car's too (it
-- is not a drive number). The newer kits buzz the device whenever a
-- tyre slips (their tyre plugin's `Haptics`, "Controller" as shipped), and
-- these cars' fronts slip nearly all the time. The owner, 2026-12-13:
-- "turn the vibrations off".
KitTune.tiresCommon = { Haptics = "Off" } :: { [string]: any }

-- Road smoke from the front tyres. The kit smokes any tyre at the limit of
-- its grip, and these front-drive cars' fronts are there from launch to
-- the top of second (measured 2026-12-13: the front emitter on at 60 km/h
-- and all through a slide). The other game's clips show smoke from the
-- rear tyres in every slide and none from the fronts, at launch or
-- sliding; the owner, 2026-12-13: "it also looks like there almost always
-- is no tire smoke from the front tires". false takes the fronts' road
-- smoke away (their skid marks, and sand and dirt dust, stay).
KitTune.frontRoadSmoke = false

-- The camera in every kit car (client `KitCamera`); nil gives Roblox's own
-- back. Read off the owner's phone clip 1 at 6 s (67 km/h, straight): the
-- horizon sits 186 px above the middle of a 462 px tall frame, which at
-- Roblox's 70 degree view is 29 degrees of down tilt; the car's rear, 7
-- studs wide, is 150 px across 149 px below the middle, which puts the
-- camera about 17 studs from it: 10 behind the bumper (19 behind the car's
-- middle) and 14 over it. `upStuds` is from the seat, about 2 studs under
-- that. `followRate` (1/s) is how fast the view turns to the direction of
-- travel: at 3 it is a third of a second behind, enough to see a weave
-- swing and not enough to hide a slide. Under `minKmh`, or backing up, it
-- stays behind the car as it points.
KitTune.camera = {
	backStuds = 19,
	upStuds = 12,
	pitchDeg = 29,
	fov = 70,
	followRate = 3,
	minKmh = 15,
	-- Pinch or the mouse wheel: from under half the distance to nearly
	-- twice it. Our guess at a comfortable range; nothing read off a clip.
	zoomMin = 0.45,
	zoomMax = 1.8,
	-- First person (the owner, 2026-12-13): the steering wheel shows its
	-- full turn (SETTINGS' WHEEL TURN) at this many degrees of front tyre,
	-- 1.6 Loose's lock. Everything else of first person is our own cars'
	-- (CarConfig.camera.firstPerson), and the drag to look is theirs too
	-- (CarConfig.camera.freeLook).
	wheelLockDeg = 31,
	-- The chase view dragged round the car stays where it is put (owner,
	-- 2026-12-13: "i cant move it around to the sides and all"); false
	-- gives our own cars' rule back (it holds half a second, then eases
	-- home). Its pitch, degrees from the resting view: down to just over
	-- the road, up to nearly overhead (our own cars: -10 to 40).
	lookStays = true,
	-- ... and eases back behind the car once it is driving forwards
	-- (owner, 2026-12-13: "make it ease back as well but when i start
	-- driving forwards slowly"): above `lookHomeKmh`, not backing up, and
	-- `lookHomeHoldSeconds` after the drag is let go, the view closes on
	-- home by 1 / `lookHomeSeconds` of what is left each second (at 2.5:
	-- half way in 1.7 s, nearly there in about 8). Higher seconds = slower.
	-- Parked or slow it stays put.
	lookHomeKmh = 15,
	lookHomeSeconds = 2.5,
	lookHomeHoldSeconds = 1,
	-- Only the turn goes home: the height the view was dragged to stays
	-- (owner, 2026-12-15: "i know it recenters but it should not recenter
	-- hieght placement"). true eases the height home with it, as before.
	lookHomeHeight = false,
	lookMinPitchDeg = -25,
	lookMaxPitchDeg = 45,
	-- Going backwards counts as backing up (the view behind the car as it
	-- points) only once it has lasted this long. The owner, 2026-12-15, of
	-- a 360: "the camera turns a slight bit then resets": while the nose
	-- was more than 120 degrees off the travel the view left the travel
	-- for the spinning nose, then came back. A 360 is through that in
	-- under a second (measured after: nose backwards for 0.40 and 0.87 s,
	-- the view within 6 degrees of the travel all through). 1.2 was run;
	-- 2 leaves room for a slower spin and was not run. Backing up on
	-- purpose, the view comes round behind the car this long after.
	reverseSeconds = 2,
	-- On two wheels (client KitNatl up) the chase view frames the car as
	-- our own cars' two-wheel camera does (CarConfig camera.profiles
	-- .twoWheel: 2.5 m aside at 8 m back, a 0.35 share of the roll): it
	-- moves aside toward the lifted side by this share of its distance
	-- back, and its horizon follows `natlRollFollow` of the car's roll,
	-- blended in and out at camera.profileBlendRate. The kit camera had
	-- neither (2026-12-15, the owner: "make sure [natl is] polished"). 0
	-- and 0 give the plain chase view on two wheels too: back to 0 and 0
	-- the same day (it was 0.31 and 0.35; the owner: "natl camera, feels
	-- wierd.... should be kind of same as if regular").
	natlSide = 0,
	natlRollFollow = 0,
} :: { natlSide: number, natlRollFollow: number, lookHomeHeight: boolean, reverseSeconds: number, backStuds: number, upStuds: number, pitchDeg: number, fov: number, followRate: number, minKmh: number, zoomMin: number, zoomMax: number, wheelLockDeg: number, lookStays: boolean, lookHomeKmh: number, lookHomeSeconds: number, lookHomeHoldSeconds: number, lookMinPitchDeg: number, lookMaxPitchDeg: number }?

-- How fast the kit camera turns to the direction of travel, for the owner
-- to choose from (the drive menu's CAM button; the LocalPlayer's attribute
-- `KitCam`, 1 to #names; `choosing` false hides the button and `pick` is
-- the one). `rates` are `camera.followRate`s, 1/s. The owner, 2026-12-15,
-- of the other game's camera: "how is it so smooth". Read off its clip
-- (`ScreenRecording_12-13-2026 15-53-40`, 22.5 to 27 s): through a two
-- second slide with the nose 60 to 90 degrees round, the view turned about
-- 17 degrees and went on turning for a second after the car was straight,
-- so about 2 s to catch up, a rate near 0.5; the car stays on one spot of
-- the screen throughout. Ours at 3 is there in a third of a second, so in a
-- weave the view swings with every change of direction. Lower = lazier.
KitTune.cameraFollow = {
	attribute = "KitCam",
	word = "CAM",
	-- The owner, 2026-12-15: "ok quick is better". The button is off; lazy
	-- stays here.
	choosing = false,
	pick = 1,
	names = { "quick", "lazy" },
	rates = { 3, 0.6 },
}

function KitTune.cameraRate(value: any): (number, number)
	local F = KitTune.cameraFollow
	local n = if F.choosing and type(value) == "number" and F.rates[value] ~= nil then value else F.pick
	return F.rates[n], n
end

-- The game's own HUD and engine sound on the kit cars (client `KitHud`),
-- fed by a pretend gearbox (Shared.KitGearbox, which says why); nil gives
-- the kit's dial and sounds back. A stock car keeps the kit's.
-- The revs are our own cars' range (CarConfig: idle 900, redline 6800),
-- since it is their engine sound and their HUD that read them. The shift
-- speeds are ours, six gears spread up to the car's top speed, with one on
-- 218 km/h, where 1.6 Loose really changes from second to third. Changed
-- at 6,200 the revs fall to 3,400, 4,100, 4,500, 4,700 and 4,700 in turn; top gear
-- reaches 6,200 at 290 km/h (the car was at 266 and climbing 23 s into a pull).
-- Feel knobs for the owner: the shift speeds, `shiftRpm` (how high it revs
-- before a shift), `fallRpmS` (how sharp the drop at a shift is: 20,000 is
-- about a seventh of a second), `spinShare` and `spinMaxRpm` (how much
-- spinning tyres lift the note).
KitTune.gearbox = {
	upKmh = { 45, 82, 125, 165, 218 },
	topKmh = 290,
	shiftRpm = 6200,
	idleRpm = 900,
	redlineRpm = 6800,
	downShare = 0.85,
	spinShare = 0.3,
	spinMaxRpm = 600,
	reverseKmh = 50,
	fallRpmS = 20000,
	riseRpmS = 12000,
} :: KitGearbox.Config?

-- On a phone, the game's own controls in place of the buttons drawn for
-- kit cars, and every panel of the kit's hidden on any device (client
-- `KitPad`, which says how reverse and the lever are covered). The owner,
-- 2026-12-13: "completely remove the chasis layout and use only mine".
-- false gives KitTouch's buttons back. It needs `gearbox` (our HUD) on.
KitTune.ownControls = true
-- The kit's own ignition key (its Ignition script: F on a keyboard, B on a
-- gamepad, switches the engine off, and only a hold of it starts it again).
-- false switches that script off, so no key stops the engine. The owner,
-- 2026-12-15: "for hajwala make sure pressing e doesnt turn the engine off"
-- (E itself was measured not to: it is the natl key and the kit's shift up,
-- which does nothing in its automatic; F beside it is the one that does).
-- Stock kit cars keep theirs.
KitTune.ignitionKey = false
-- EXIT in the kit car (hajwala-main, 2026-12-15): the driver gets out and
-- stands by the driver's door, the car stays where it is, and they get
-- back in by a prompt on it. (Before, EXIT gave the car of ours back and
-- kept the player on our own drive.)
--   besideM: how far outside the driver's seat they stand, metres;
--   liftM: how far above the seat, so they land on their feet;
--   promptM: from how far the prompt shows; promptText: what it says, as
--     our own cars' does; key: the keyboard's exit key, as our own cars'.
KitTune.exit = { besideM = 1.4, liftM = 0.6, promptM = 4, promptText = "Enter car", key = Enum.KeyCode.F }
KitTune.pad = {
	-- An analog steer past this share presses the kit's arrow key.
	steerFrom = 0.3,
}

-- Natl (two wheels) on a kit car (client `KitNatl`; the owner, 2026-12-15:
-- "see if you are able ot make natl possible for the other 2 modes (medium
-- and pro) as they dont seem to have it"). The controller and its numbers
-- are our own cars' (CarConfig.twoWheel), scaled to the kit car's body:
--   torques by  (mass x gravity x half track) of this car over `like`'s,
--   dampers by  that, over how much faster this car swings: the root of
--               (gravity / half track) here over `like`'s.
-- Gravity is what really pulls the body: the kit holds its cars up
-- against most of workspace.Gravity (its #GRAVCOMP forces; client KitNatl
-- measures what is left: 34.9 studs/s2 on 1.6 Swing, our own cars' 9.81
-- m/s2 at 0.28 m a stud). On 1.6 Swing, with `weight` below, the torques
-- come to 0.76 of ours and the swing is as quick as ours (0.99).
-- The timings (how long a tap holds, how fast the hold winds down) are the
-- driver's and are not scaled. nil: no natl on kit cars.
KitTune.natl = {
	-- The car the controller's numbers were found on (CarConfig's Kamri).
	like = { massKg = 1600, halfTrackM = 0.79 },
	torques = { "liftTorque", "leanTorque", "instability", "leanInTorque", "leanOutTorque", "balanceSpring", "carryMaxTorque" },
	dampers = { "rollDamping", "landingDamping" },
	-- On top of the rule, for tuning: 1 is the rule alone.
	torque = 1,
	damping = 1,
	yaw = 1,
	-- The lift's own torque, on top of `torque`.
	lift = 1,
	-- The body as measured over the body as reckoned from its parts (its
	-- mass, what gravity leaves of it, where its wheels and its centre of
	-- mass are). 1.6 Swing held at each angle at a standstill, 2026-12-15,
	-- the torque it took:
	--   roll  3.7  7.9  12.1  18.5  24.9  31.5  38.1  44.7  51.5  58.2
	--   T    9201 8944  8629  8092  7431  6654  5781  4815  3765  2650
	-- which is weight x (2.85 cos - 0.79 sin) with a weight of 3,294,
	-- where the parts give 1,825 and a centre of mass 1.35 studs up. So
	-- the weight is 1.8 of the reckoned one and the height 0.585 of it.
	-- (Reckoned alone, the hold let the car drop from 42 degrees in under
	-- a second, and the lift, at 6,300, never got the wheels up.) A car of
	-- another kit would want its own two numbers.
	weight = 1.8,
	comHeight = 0.585,
	-- Fields of the controller's laid over the scaled ones as they are.
	-- A lift that does not get the car up is given up (TwoWheel's
	-- liftGiveUpSeconds): all four wheels still down 0.9 s into it, the
	-- speed under 90, or 3 s gone. The owner, 2026-12-15: "if the natl
	-- doesnt actually leave/land then i cant turn". A tap at 91 km/h then
	-- slowing stayed "lifting" on four wheels for 6 s, the front wheels
	-- held to 0.8 degrees under an arrow, and the car went up by itself
	-- once it was past 95 again. A good lift leaves the ground 0.3 to 0.5
	-- s in. Lower = a slow lift is given up sooner.
	over = { liftGiveUpSeconds = 0.9, liftMaxSeconds = 3 } :: { [string]: any },
	-- The steering while the car is up, laid on the kit's steering gyros
	-- (and on what KitCounterSteer adds to them). At the kit's whole lock
	-- (31 degrees) an arrow held away from the lifted side at 130 km/h
	-- yawed 1.6 Swing 54 deg/s and put it on its side; held toward it, it
	-- brought the car down in 1.5 s.
	--   steerToward: share of the kit's lock toward the lifted side, our
	--     own cars' twoWheel.steerScale.
	--   awayG: away from it, the wheel angle that asks this much sideways
	--     pull (in g) at the speed the car is doing, as CarConfig's
	--     physical.natlAwayG. Higher = turns away harder and nearer to
	--     going over.
	steerToward = 0.3,
	awayG = 0.2,
	-- With the arrows let go the nose is held this many times firmer than
	-- under an arrow (an arrow held blends back to 1), as Takhmees'
	-- physical.natlYawDampFree (1,000 over twoWheel.yawDamping's 250). At 1
	-- the nose wandered 12 degrees over 9 s of taps at 120 km/h, arrows off
	-- (2026-12-15, the owner: "look into the NATL for hajwala mode and make
	-- sure its polished"). Higher = straighter hands off.
	yawFree = 4,
	-- Coming down with an arrow held, the steering held while up is let go
	-- over this many seconds, not at once: at once the front wheels went
	-- from 10 to 32 degrees in a frame as the wheels touched and the car
	-- swung 62 degrees. Higher = gentler back to the whole lock.
	releaseS = 0.5,
	-- The steering is held only while the lifted side's wheels are off
	-- the road, not for as long as the controller is lifting or balanced
	-- (on four wheels it is the kit's whole lock: "if the natl doesnt
	-- actually leave/land then i cant turn"), and it closes to the held
	-- angles over this many seconds as they leave. Higher = softer as
	-- the car goes up, with more of a held arrow left for a moment.
	engageS = 0.15,
	-- A wheel is down when the road is within this many radii under it,
	-- along the car's own down (leaned 35 degrees it is 1.22 radii away).
	reach = 1.45,
	-- The speed the lift's gates read (minLiftSpeedKmh), as KitHud's dial.
	kmhPerStudS = 0.9144,
}

-- The end of a swing, for the owner to choose from (the drive menu's CATCH
-- button; the LocalPlayer's attribute `KitCatch`, 1 to #names; `choosing`
-- false hides the button and `pick` is the one). The owner, 2026-12-15: "at
-- the end of the swing when it reaches kind of the end and pulls back, it
-- feel like its a hard stop and quickly pulls back, not so fluid"; arrow
-- bite at 0 did not change it.
-- The first round (ease, cap, front: `parked` below) worked on the way back
-- to straight with the arrows released, and "none of those really solved
-- the issue". The owner's recording (2026-12-15, about 100 km/h, an arrow
-- held nearly all the time) shows where it is: the car whips to broadside
-- in about 0.4 s, stands at that one angle for about 0.9 s, and is straight
-- again 0.4 s after the arrow changes. Measured the same way here (112
-- km/h, gas held, arrows 1.3 s each way): the slide opens at 140 to 155
-- deg/s up to 67 degrees, is still opening at 113 at 84 degrees, and is
-- stopped at 94: 113 deg/s to nothing in 0.2 s. That is the hard stop.
-- All of these work on the car's turning itself (client KitCounterSteer),
-- arrow held or not:
--   as is       nothing changed.
--   soft        a slide may open no faster than what is left to `holdDeg`
--               over `holdEaseS` seconds, so it slows from further out
--               and arrives; it is not stopped dead.
--   softer      the same over a longer time: slower from earlier still.
--   slow back   a slide may close no faster than its angle over `paceS`
--               seconds plus a floor (`paceFloorHeldDegS` under an arrow,
--               `paceFloorDegS` released).
--   both        soft and slow back.
-- `holdDeg` is about where the deep swings stop by themselves (94, 111 in
-- two runs), so the ease shapes the way there. A shallow swing, caught at
-- 50 degrees, is not touched by it. `paceStrength` (1/s): how firmly a
-- limit is held. `paceFrom`: nothing is taken within this many degrees of
-- straight, where the slide's speed is mostly noise.
-- (Tried for soft and taken out: a limit on how fast an opening slide may
-- lose its turning speed, 220 and 130 deg/s2, giving back what the car
-- lost over it. The tyres took it straight back: the swing still stopped
-- at 230 to 300 deg/s2.)
KitTune.catch = {
	attribute = "KitCatch",
	word = "CATCH",
	-- The button is off since the owner's "narrow to catch 2" (2026-12-15):
	-- softer is what the car has.
	choosing = false,
	-- The owner, 2026-12-15: "ok 3 is the best. only issue now is that its
	-- way harder to do those 360s". It is what the car has until the button
	-- is tapped. The 360: with the arrow held the way the car is turning,
	-- or once a slide is past `holdDeg`, soft and softer take nothing
	-- (measured, tap left 0.6 s then right held at 112 km/h: as is turns
	-- 382 degrees; softer stood at 91 before this and turns 381 after).
	pick = 2,
	-- Narrowed to two, the owner, 2026-12-15: "narrow down to as is and
	-- catch 3". soft, slow back and both are in `parked`.
	names = { "as is", "softer" },
	variants = {
		{},
		{ holdDeg = 95, holdEaseS = 0.8, paceStrength = 40 },
	} :: { Catch },
	-- The first round, off the button (TUNING.md "The end of a swing" has
	-- what each measured): ease (the wheels counter-steer less while a
	-- released slide closes), cap (the closing limit alone, released), and
	-- front (the front tyres' grip; the server builds the car again).
	parked = {
		ease = { closeGain = 0.45, rateDegS = 50 },
		cap = { paceS = 0.6, paceFloorDegS = 12, paceStrength = 40, paceFrom = 3 },
		front = { frontGrip = 0.75 },
		soft = { holdDeg = 95, holdEaseS = 0.45, paceStrength = 40 },
		slowBack = { paceS = 0.5, paceFloorDegS = 25, paceFloorHeldDegS = 50, paceStrength = 40, paceFrom = 3 },
		both = { holdDeg = 95, holdEaseS = 0.45, paceS = 0.5, paceFloorDegS = 25, paceFloorHeldDegS = 50, paceStrength = 40, paceFrom = 3 },
	} :: { [string]: Catch },
	-- What the server lets a client ask for the front tyres.
	gripMin = 0.5,
	gripMax = 1.0,
}

-- The kit's own panels hidden while our HUD is up, on a desktop too.
KitTune.hudHides = { "Gauges", "Gauge", "AC6T_Stock_Gauges", "NFSHeat_Gauge" }

-- The owner, 2026-12-13, with the before and after cars on the row: "remove
-- all the irrelevant buttons / modes"; then, after driving 1.6 Control
-- ("horrible and snappy") and 1.6 Loose again ("it geuinely feels so
-- close. lets narrow it down to just that"): 1.6 Loose alone.
-- 2026-12-13, the two size fits beside it for the owner to compare.
-- Then 1.6 Drawn Wheels, first on the row after it: the one being tried.
-- Late that day (the owner: "on the top make a row and have kit as a
-- sepperate red button. then from there i will narrow down"): 1.6 Swing
-- first, on its own red KIT button (KitTune.pick.main), then every other
-- kit car that had been parked, for the owner to narrow down. To take one
-- off, move its id to KitTune.parked.
-- Then, the same evening: "no remove all the a chasis buttons for now -
-- only show the one we decided on". The other 24 are parked again; the
-- row is KIT, MY CAR and TUNE.
KitTune.order = { "loose16Swing" }

-- The catch a player's attribute names (Studio or not: it is the owner's
-- chooser), or the pick.
function KitTune.catchAt(value: any): (Catch, number)
	local C = KitTune.catch
	local n = if C.choosing and type(value) == "number" and C.variants[value] ~= nil then value else C.pick
	return C.variants[n], n
end

return KitTune
