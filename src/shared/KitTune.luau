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
local KitTune = {}

-- The kit's name in ServerStorage (the place holds it, not git). Missing,
-- the blue button is not drawn.
KitTune.KIT = "AChassis681T"

-- Where the kit keeps its tyre numbers, under its Tune's Plugins: the
-- script whose table `tires` is laid over.
KitTune.tiresAt = { "[SS6] Dynamic Friction", "Simulated" }

-- The top row's blue KIT tab, and Z on a keyboard: the kit car, then back
-- to your own car.
KitTune.KEY = Enum.KeyCode.Z

-- How far ahead of the car you are in the kit car is put down, metres.
KitTune.aheadM = 9

-- The kit unanchors its car as the last step of building it; the driver is
-- seated this long after that, seconds (its seat is wired up a moment
-- later, and a driver seated before that gets no dash and no controls).
KitTune.seatWaitS = 2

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
	arrow = Vector2.new(92, 92), -- each arrow
	leftAt = Vector2.new(20, 18),
	rightAt = Vector2.new(124, 18),
	gas = Vector2.new(84, 136),
	gasAt = Vector2.new(20, 18),
	brake = Vector2.new(84, 100),
	brakeAt = Vector2.new(116, 18),
	small = Vector2.new(84, 52), -- the lever and the D / R button
	leverAt = Vector2.new(116, 130),
	gearAt = Vector2.new(212, 18),
	-- Between the kit's shift keys when D / R steps through neutral, s.
	shiftGap = 0.3,
	-- After a finger leaves LEVER, how long the kit's dash is given to say
	-- the lever is off before it is switched off for you, s.
	leverCheck = 0.15,
	readoutText = 22,
	readoutWidth = 260,
	readoutUp = 10,
	-- The kit's own speed scale for km/h (its gauges: a stud is 10 inches).
	kmhPerStud = (10 / 12) * 1.09728,
	-- The kit's panels hidden on a phone (children of its interface): the
	-- dial, the tyre wear picture, the key-binding window.
	hide = { "AC6T_Stock_Gauges", "[SS6] Dynamic Friction", "AC6_Controls_Module" },
}

-- Plugins of the kit left off the car (by name, under its Tune's Plugins).
-- AC6_Boost_Sound, the supercharger's whine: as published it sends the
-- server a missing pitch and volume for two of its three sounds every frame
-- (its line `local WP,WV,BP,BV,HP,HV = 0` sets only the first), and the
-- kit's sound handler errors on each one, some 60 errors a second
-- (measured 2026-12-12). The engine's own sound is another plugin and stays.
KitTune.dropPlugins = { "AC6_Boost_Sound" }

-- Laid over the kit's "A-Chassis Tune".
KitTune.tune = {
	LoadDelay = 0.5, -- kit: 3, the wait before the chassis builds itself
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

-- Laid over the kit's tyre numbers (`tiresAt`). The old kit's grip is the
-- wheel part's Roblox friction: `Target` is a rolling tyre's, `Min` what a
-- spinning or locked one falls to.
KitTune.tires = {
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

export type Mode = { name: string, blurb: string, tune: { [string]: any }, tires: { [string]: any } }

-- One car: the recordings are front-wheel drive. `name` is shown when it is
-- switched to.
KitTune.modes = {
	front = {
		name = "Kit Classic",
		blurb = "the old kit, front-wheel drive, set to your two recordings",
		tune = { Config = "FWD" }, -- kit: AWD
		tires = {},
	},
} :: { [string]: Mode }

KitTune.order = { "front" }

return KitTune
