--!strict
-- The kit car: a real A-Chassis car to drive, tuned against the owner's
-- recordings of the most played hajwala game; HAJWALA on the drive menu,
-- and the car you drive since hajwala-main.
--
-- History. After every copy of that game made on our own drives was turned
-- down, the kit cars began on branch drive-test, 2026-12-12: first the
-- newest kit (1.7.2, "this doesnt match at all"), then the old 2017 kit
-- (6.81T) set to two recordings, then three free hajwala cars from the
-- Creator Store, then the 1.6 and 1.7 kits the other game is really built
-- on (its controls panel says A-Chassis 1.6 / 1.7), each changed one
-- recording-backed number at a time. The owner narrowed them to one, 1.6
-- Swing (`modes`); the other 24 were removed 2026-12-16 and are on the
-- branch backup/hajwala-main-2026-12-16. TUNING.md "The kit car" and the
-- sections after it have what was measured at each step.
--
-- The car is the official 1.6.6 kit, kept in ServerStorage as Kit_AC166
-- (made once in Edit by scripts/kit_new.luau; its scripts are not in this
-- repo), run by its own scripts. The values reach it as attributes on its
-- Tune module and on its tyre plugin (server KitCar sets them; kit_new
-- added the few lines that read them), so a value is a number, a string or
-- a true/false.
local BodySprings = require(script.Parent.BodySprings)
local KitGearbox = require(script.Parent.KitGearbox)
local KitSwing = require(script.Parent.KitSwing)

local KitTune = {}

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

-- On a phone: the kit's own panels hidden and our controls in their place
-- (client KitPad, KitHud). Its first phone controls (client KitTouch: the
-- owner, 2026-12-12, "i cant test on phone cuz there is a huge speedometer
-- and no buttons for me to use") were replaced by our own on 2026-12-13
-- and removed 2026-12-16.
KitTune.touch = {
	-- Over the HUD; the TUNE panel stands one over it.
	displayOrder = 20,
	-- After a finger leaves the lever, how long the kit's dash is given to
	-- say it is off before it is switched off for you, s.
	leverCheck = 0.15,
	-- The kit's own panels, held hidden on every device while our HUD is
	-- drawn (by name, in its interface): its dials, tyre picture, key
	-- window and phone buttons.
	hide = { "AC6T_Stock_Gauges", "[SS6] Dynamic Friction", "AC6_Controls_Module", "NFSHeat_Gauge", "Gauge", "Buttons", "Gauges", "Mobile", "Tires", "GForces", "Power Graphs", "Controls Module" },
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

-- A kit car's numbers.
--   kit          its model in ServerStorage (scripts/kit_new.luau made it
--                from the official 1.6.6 kit)
--   tune, tires  laid on the kit's Tune and on its tyre plugin (`tiresAt`)
--   dropPlugins  the kit's own plugins taken out (ours draw in their place)
--   drawnWheels  the kit unseen and unchanged under our car, our car's
--                wheels drawn in the arches copying the kit's
--   swingShare   how much easier it swings round (server KitCar.swingWeight)
--   counterSteer our counter-steer (client KitCounterSteer)
export type Mode = {
	name: string,
	blurb: string,
	kit: string,
	tune: { [string]: any },
	tires: { [string]: any },
	tiresAt: { string }?,
	dropPlugins: { string },
	swingShare: number?,
	drawnWheels: boolean?,
	counterSteer: { gain: number, minKmh: number, rateDegS: number, steerThresh: number, againstDeg: number?, againstExtraDeg: number?, maxDeg: number?, holdDeg: number?, catchMinDeg: number?, catchPastDeg: number?, catchReturnS: number?, catchDamp: number?, catchRateDegS: number?, catchGraceS: number? }?,
}

-- The one kit car, 1.6 Swing (the owner's pick of 2026-12-13, its numbers
-- settled 2026-12-15). It was built in steps, each a car of its own to
-- drive beside the one before (TUNING.md has each with what was measured):
--   1.6 Step         the stock 1.6 kit with the straight-line numbers read
--                    off the owner's three 1.6 clips ("1.6 Step")
--   1.6 Loose        the steering fade off, a looser rear, a firmer lever
--                    and our counter-steer ("1.6 Loose": the other game's
--                    "back seems loose and fluid and flexible")
--   1.6 Drawn Wheels our car at full size over the kit, its wheels drawn
--                    in the arches ("The kit and our cars' size")
--   1.6 Quick Swing  easier to swing round and back ("1.6 Quick Swing")
--   1.6 Swing        rear grip, front weight and the opposite arrow's bite
--                    on the TUNE sliders, set by the owner ("Hajwala's
--                    defaults": rear 0.28, front 68, arrow +1.5)
-- The other 24 kit cars (the 6.81T kit's Kit Classic, the Creator Store
-- cars, the 1.7 kits, 1.6 Control and the steps above) were removed
-- 2026-12-16, by the owner's "ok trim all step by step"; they are on the
-- branch backup/hajwala-main-2026-12-16. This is the car as those steps
-- left it, written out in one place.
KitTune.modes = {
	loose16Swing = {
		name = "1.6 Swing",
		blurb = "the one kit car: rear 0.28, front 68%, arrow +1.5",
		kit = "Kit_AC166",
		tune = {
			-- kit: "AWD". The fronts spin and the car gains slowly, as in
			-- the clips.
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
			-- 1,500 rpm. Set so the time to each speed follows clip 1: 69
			-- km/h at 5 s (clip 71), 218 at 17 s (221), 263 at 22 s (262),
			-- 288 at 26 s (290).
			HPLimit = 0,
			IdleTorque = 500,
			PeakTorque = 720,
			RedlineTorque = 330,
			-- 1.6 Loose: kit: 300 km/h for both. A tap does nothing with
			-- them.
			SteerDecay = 2000,
			SteerSpeedDecay = 2000,
			-- The lever locks the rear wheels, as the kit ships (3000) and as
			-- the owner says of the other game (2026-12-13: "when i
			-- handbrake in their game ... the backwheels lock up and the
			-- front goes"). 1.6 Step's 270 was set on grippy rears, where
			-- locked wheels dragged the car down; on these loose rears a
			-- locked wheel drags little. Lever and gas from rest, km/h at
			-- 18 s: 270 gave 81, 3000 gives 86, the clip 100.
			PBrakeForce = 3000,
			-- 1.6 Swing: the weight over the front wheels, percent (the TUNE
			-- panel's front weight). The owner's defaults, in turn: 69,
			-- 70, 72, then 2026-12-15 "make default values for hajwala
			-- rear:0.28, front : 68 , bite 1.5".
			WeightDist = 68,
			-- The gearbox works the same on every device: holding the brake
			-- at a stop puts it in reverse and the gas puts it back in
			-- first. The kit does that only on a touch screen ("Old"); on a
			-- keyboard or gamepad it changes itself to "New", where reverse
			-- and first come only from its shift keys, Q and E (the natl
			-- keys here). The owner, 2026-12-15: "if i hold s enough or
			-- break enough should i switch into reverse ... like in the
			-- other 2 modes". In "Old" its automatic ignores the shift keys.
			AutoShiftVers = "Old",
			-- Its key for its Semi and Manual gearboxes (where Q and E shift
			-- again) moved to F15, a key no player presses; on a gamepad it
			-- was D-pad up, the headlights' button (KitLamps).
			Controls = {
				ToggleTransMode = Enum.KeyCode.F15,
				ContlrToggleTMode = Enum.KeyCode.F15,
			},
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
			-- kit: 1.7. The rear (the TUNE panel's rear grip): 1.6 Loose's
			-- 0.32 for the owner's "there back seems loose and fluid and
			-- flexible", then the owner's defaults 0.32, 0.36, 0.28.
			RMaxFriction = 0.28,
		},
		tiresAt = { "Tires", "Tune" },
		-- The kit's plugins we have replaced are left off the car, not
		-- hidden (hajwala-main, 2026-12-15; the owner, of the kit car's
		-- weight: "havent we removed a lot of the scripts"): its engine
		-- sounds (ours play), its dials, its g-force dial and its power
		-- graph (our HUD is drawn). Its aerodynamics, tyres and controls
		-- stay: they are the drive.
		dropPlugins = { "Sounds", "Gauges", "GForces", "Power Graphs" },
		drawnWheels = true,
		swingShare = 0.6,
		-- `againstExtraDeg`: the arrow against a slide turns the wheels
		-- this much further (the TUNE panel's arrow bite; the owner's
		-- defaults +2, +3, +2.5, then +1.5).
		counterSteer = { gain = 1, minKmh = 10, rateDegS = 100, steerThresh = 0.1, againstExtraDeg = 1.5 },
	},
} :: { [string]: Mode }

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
-- stays behind the car as it points. (The owner, 2026-12-15, asked how the
-- other game's camera is so smooth; its clip read near 0.5, so 0.6 was
-- offered beside 3 on the drive menu's CAM button, and the owner: "ok quick
-- is better". The button and the choice were removed 2026-12-16.)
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

-- How the chase view goes with speed (client KitCamera). The owner,
-- 2026-12-28: "visually game needs to feel like 50% faster while maintaining
-- same lvel of control ... dont overcomplicate the driving more as the physics
-- as we have them are right what i want". Until then this view was the same at
-- 0 and at 200 km/h (our own cars' has widened since 2026-10-05).
-- From `fromKmh` to `fullKmh` the view opens to `fov` and comes in by as much
-- as keeps the car its own size on the screen (times `carSize`), and lower by
-- `lowerDeg`: nearer the road, it streams past faster. Parked it is
-- KitTune.camera as before. Where the view looks, and how it follows a slide,
-- are untouched.
--   fov       higher = faster, and the edges stretch more
--   carSize   the car's size at speed over its size parked
--   lowerDeg  higher = lower to the road
--   rate      how fast the view follows the speed, 1/s
-- nil: the same view at every speed.
KitTune.speedView = { fromKmh = 15, fullKmh = 140, fov = 90, carSize = 0.9, lowerDeg = 4, rate = 3 } :: { fromKmh: number, fullKmh: number, fov: number, carSize: number, lowerDeg: number, rate: number }?

-- The glide (client KitGlide). The owner, the same day: "gliding perhaps as a
-- boost.... just see if you can add that extra speed going forward". A push
-- along the way the car is going, with the gas down, no arrow held and the
-- car straight.
-- Nothing of the kit's own is changed: no engine, tyre or steering number.
--   pushStudsS2       THE KNOB: how hard, studs/s2 at full. 0: no glide
--   fromKmh, fullKmh  it comes in between these (the launch is the kit's)
--   easeKmh, topKmh   and is gone by the second
--   slideFromDeg, slideToDeg  whole up to the first angle of slide, none
--                     from the second: a drift never feels it
--   arrow             none with the steering in by more than this: left on, it
--                     made a half-second tap's slide 6 degrees deeper
--   levelUp           the car's own up, at least this upright (not on two wheels)
--   inSeconds         how long it takes to come in; it goes out at once
--   carrySeconds      ... but not for the gas letting go this briefly: the
--                     kit lifts it to change gear near 135 km/h, and the push
--                     was gone for a second there
export type Glide = { pushStudsS2: number, fromKmh: number, fullKmh: number, easeKmh: number, topKmh: number, slideFromDeg: number, slideToDeg: number, arrow: number, levelUp: number, inSeconds: number, carrySeconds: number }
KitTune.glide = { pushStudsS2 = 8, fromKmh = 30, fullKmh = 60, easeKmh = 190, topKmh = 250, slideFromDeg = 4, slideToDeg = 12, arrow = 0.1, levelUp = 0.97, inSeconds = 0.6, carrySeconds = 0.4 } :: Glide?

-- The body on its suspension (Shared.BodySprings works it out, client KitSway
-- draws it). The owner, 2026-12-28: "make real physics with how the body
-- appears to interact with the chasis not anythinge effecting gameplay just
-- visual. swaying and suspension moving", and of the first try (three springs
-- under one lump): "it should be really realistic and be extremely well done,
-- satisfyingand detailed". The kit pulls 0.8 g in a slide and 1 g on the
-- brakes, but leans 1.3 degrees and moves its wheels under 2 cm: a toy. A
-- soft family sedan leans 5 to 7 for each g; this one is an old one on worn
-- dampers, 7.4.
--   springs.frontHz, rearHz  THE KNOB: how fast the body rides on its springs.
--                     Lower = softer: more lean, longer rocking
--   springs.bump, rebound  the dampers, going down and coming back up, of
--                     what would stop it dead. Lower rocks longer
--   springs.antiRollFront, antiRollRear  the bars across, of the springs
--   springs.antiPitch how much of the dive and squat the arms hold back
--   springs.stopM, stopPush  the rubber at the ends of the travel: how thick,
--                     and how hard at the bottom of it, m/s2
--   springs.rollGyrationM, pitchGyrationM  how spread its weight is
--   cgShare, rollAxisM  the weight's height, of the car's; the height it
--                     leans about. A tall car leans more by itself
--   travelShare, travelM  how far a wheel comes up into the body: this much of
--                     the room under the car, between these. A lowered car
--                     has little, and springs as much stiffer
--   stiffMost         ... at the most
--   droopM            how far a wheel hangs down with no weight on it
--   droopHz           how fast it drops there
--   road              the road's own waves under each wheel, front then rear:
--                     { length, height } in metres
--   casterDeg         the front wheels lean into the way they are turned
--   camberShare       how much of the body's lean its wheels take
--   liftFromUp, liftToUp  up on two wheels between these (the car's own up)
--   tippedShare       how much of its weight leans the body there
--   headLevel         first person: how much of the lean the head holds level
--   jumpMs            a change of speed in one frame that is the car being
--                     moved, not driven, m/s
-- nil: the body fixed, as it was.
export type Sway = {
	springs: BodySprings.Tune,
	cgShare: number,
	rollAxisM: number,
	travelShare: number,
	travelM: { number },
	stiffMost: number,
	droopM: number,
	droopHz: number,
	road: { { number } },
	casterDeg: number,
	camberShare: number,
	liftFromUp: number,
	liftToUp: number,
	tippedShare: number,
	headLevel: number,
	jumpMs: number,
}
KitTune.sway = {
	springs = {
		frontHz = 1.12,
		rearHz = 1.24,
		bump = 0.13,
		rebound = 0.22,
		antiRollFront = 0.08,
		antiRollRear = 0.03,
		antiPitch = 0,
		stopM = 0.03,
		stopPush = 45,
		rollGyrationM = 0.6,
		pitchGyrationM = 1.25,
	},
	cgShare = 0.42,
	rollAxisM = 0.12,
	travelShare = 0.52,
	travelM = { 0.025, 0.12 },
	stiffMost = 1.9,
	droopM = 0.08,
	droopHz = 3.5,
	road = { { 11, 0.006 }, { 2.3, 0.0022 } },
	casterDeg = 7,
	camberShare = 0.3,
	liftFromUp = 0.99,
	liftToUp = 0.95,
	tippedShare = 0.35,
	headLevel = 0.35,
	jumpMs = 12,
} :: Sway?

-- The first try at it, kept to compare (the owner, 2026-12-28: "put a toggle
-- so i can switch between the 2 itterations"): SUSPENSION 1 on client
-- SwaySwitch's button, moved by KitSwayFirst. Its numbers as they were.
--   rollPerG, rollMax    degrees of lean for each g sideways, and the most
--   pitchPerG, pitchMax  the same nose up on the gas, down on the brakes
--   heavePerG, heaveMax  metres down for each g of landing
--   ...Hz, damping       how quick the springs are; 1 settles without a sway
--   roadM, roadHz        the road felt through them at speed, metres
--   smooth, jumpG        1/s over the pull; more g than this is a car moved
--   clearM, giveLeast    a car with less than this under it leans less
KitTune.swayFirst = {
	rollPerG = 6,
	rollMax = 5,
	pitchPerG = 3.5,
	pitchMax = 2.6,
	heavePerG = 0.05,
	heaveMax = 0.06,
	rollHz = 1.3,
	pitchHz = 1.5,
	heaveHz = 1.9,
	damping = 0.32,
	roadM = 0.006,
	roadHz = 5,
	smooth = 14,
	jumpG = 12,
	clearM = 0.2,
	giveLeast = 0.25,
}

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

-- How a swing opens (Shared.KitSwing, applied by client KitCounterSteer).
-- The owner, 2026-12-23: "brick wall before 360 window and then if i turn
-- past that stop- then it autoflings me into the 360". Two walls were
-- there, both ours to take out:
--   * the CATCH of 2026-12-15 ("softer"): a slide could open only as fast
--     as what was left to 95 degrees over 0.8 s, held hard, and past 95 (or
--     with the arrow pressed again) nothing was taken at all. Left held 1.4
--     s and let go: stopped dead at 85 degrees, 1,051 deg/s2. 1.5 s: right
--     round by itself, 414 degrees;
--   * the steering's stop (`steerStopDeg` below), which is the "hard stop"
--     CATCH was built to soften.
-- In their place the turning is slowed in step with its own speed, with no
-- angle in it: the longer the arrow, the deeper the swing, then round.
--   dampFree  1/s at broadside, arrows released or held against the slide.
--             Higher = shallower swings, a 360 asks for a longer press. At
--             100 km/h, the deepest slide after left held 0.9 / 1.1 / 1.3 s:
--             0 gives 112 / 143 / 155, 1 gives 91 / 122 / 151, 2 gives 84 /
--             107 / 138.
--   dampInto  the same with the arrow held the way the car turns: 0 leaves
--             a held 360 to the tyres. 1 made it uneven (123, down to 93,
--             up to 211 deg/s in one turn).
KitTune.swing = { dampFree = 2, dampInto = 0 } :: KitSwing.Config

-- Where the front wheels' own hinge stops them, degrees. The kit puts the
-- stop exactly on its lock (34.3) and turns the wheels with a gyro, a force
-- from outside the car. A wheel resting on the stop cannot turn further, so
-- the gyro turned the whole car instead: the turning fell by 450 deg/s2
-- whatever its speed and stopped at nothing, near 95 degrees of slide. The
-- wheels are held at their angles by the gyro anyway, so the stop is moved
-- out of reach. Measured, the same swing: 420 deg/s2 at the end with the
-- stop at 34.3, 245 with it at 60.
KitTune.steerStopDeg = 60

-- The engine speed the driven wheels are held at when they spin (client
-- KitLimiter). The owner, 2026-12-23: "especially at lower speeds there is
-- a constant jerk happening". With the gas held the fronts spin up to the
-- redline all through first gear, and the kit's limiter there cuts the
-- engine and brakes the wheels: from 150 km/h to the road's speed in two or
-- three frames, they bite, and the car's pull went from +5.5 to -4 m/s2
-- every half second (in a slide, a kick on the nose). Held just under the
-- redline it never cuts. Has to stay between ShiftRPM and Redline.
KitTune.limiter = { holdRpm = 7300 } :: { holdRpm: number }

-- The owner, 2026-12-13, with the before and after cars on the row: "remove
-- all the irrelevant buttons / modes"; then, after driving 1.6 Control
-- ("horrible and snappy") and 1.6 Loose again ("it geuinely feels so
-- close. lets narrow it down to just that"): 1.6 Loose alone.
-- 2026-12-13, the two size fits beside it for the owner to compare.
-- Then 1.6 Drawn Wheels, first on the row after it: the one being tried.
-- Late that day (the owner: "on the top make a row and have kit as a
-- sepperate red button. then from there i will narrow down"): 1.6 Swing
-- first, on its own red KIT button, then every other
-- kit car that had been parked, for the owner to narrow down. To take one
-- off, it was parked.
-- Then, the same evening: "no remove all the a chasis buttons for now -
-- only show the one we decided on". The other 24 were parked again, and
-- removed 2026-12-16 (KitTune.modes).
KitTune.order = { "loose16Swing" }

return KitTune
