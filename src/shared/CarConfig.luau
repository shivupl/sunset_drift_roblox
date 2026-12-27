--!strict
-- Handling shared by every car. SI units unless the name says otherwise. Per-car geometry,
-- mass and meshes are in CarCatalog; a car's entry can override anything here.
-- See TUNING.md for what each field does and which way to move it.
-- Reloadable in play with the L key (ConfigLoader clones and re-requires this module).

local config = {
	units = {
		metersPerStud = 0.28,
		-- Effective gravity on the car in m/s². workspace.Gravity stays 196.2;
		-- the sim adds an upward counter-force so the car falls at this rate.
		-- 54.936 (= 196.2 * 0.28) makes the counter-force zero for A/B tests.
		gravity = 9.81,
	},

	body = {
		-- A car's geometry and mass are not here: each car's rig in
		-- CarCatalog supplies them, and VehicleRig.configFor writes them into
		-- a per-car copy of this config. These placeholders only give the
		-- fields their types; anything that reads them straight from CarConfig
		-- instead of the car's config gets zeros.
		massKg = 0,
		bodySize = { 0, 0, 0 }, -- length (Z), height (Y), width (X), metres
		centerOfMassOffset = { 0, 0, 0 }, -- from the box centre: {lateral, up, forward}
		wheelbase = 0,
		trackWidth = 0,
		wheelRadius = 0,
		wheelWidth = 0,
		shellMassFraction = 0,
		-- Aero and rolling losses are shared by every car unless an entry's
		-- tuning overrides them.
		dragCoefficient = 0.32,
		frontalArea = 2.2,
		airDensity = 1.2,
		rollingResistance = 0.015,
	},

	suspension = {
		restLength = 0.35, -- hardpoint to wheel centre at full droop
		travel = 0.2,
		rayMarginM = 0.05, -- extra ray length past full droop so a hanging wheel still reports the ground
		stiffness = 35000, -- N/m per corner
		damping = 2600, -- Ns/m per corner
		bumpStopStiffness = 350000, -- N/m past full travel
		antiRollFront = 8000, -- N/m of compression difference, front axle
		antiRollRear = 4000,
	},

	tires = {
		-- The rear peaks slightly later than the front and decays far more
		-- gently past it, so the front reaches its limit first (stable bias)
		-- and the rear gives warning before it lets go instead of stepping
		-- out the moment you turn at speed.
		-- falloffShape: 1 is a straight line from peak to floor, above 1 is
		-- shallow at first and steepens further out.
		-- riseShape: 1 is a straight line up to the peak, below 1 keeps the
		-- tire's bite near zero slip. The rear needs this, because moving its
		-- peak later would otherwise soften it everywhere below that peak and
		-- it would step out under power at cruise.
		-- deepSlideSlipDeg / deepSlideGripRatio: past the first floor the grip
		-- eases down again toward the deep ratio by 90 deg of slip. This is the
		-- 360 knob: it does not touch the 10-35 deg region a held drift lives
		-- in, but a car thrown fully sideways scrubs less and keeps turning.
		front = {
			grip = 1.05,
			peakSlipDeg = 8,
			riseShape = 0.85,
			slideSlipDeg = 25,
			-- Fronts keep most of their bite when thrown. They are what turns
			-- the car in a handbrake pull and what catches it at 40 degrees of
			-- counter-steer, so this is both initiation speed and authority
			-- at large angles.
			slideGripRatio = 0.85,
			falloffShape = 1.2,
			deepSlideSlipDeg = 50,
			-- 0.5, down from 0.75: in a 360 the fronts spend a second near 90
			-- degrees of slip, and at 0.75 they were the biggest single drag
			-- on the car. The rotation comes from the throw controller now,
			-- not from front bite, so the deep floor is a speed-carry knob.
			deepSlideGripRatio = 0.5,
			longitudinalGrip = 1,
		},
		rear = {
			-- Above the front now. A rear that out-grips the front is what
			-- "planted" means: turning at speed runs the fronts out first and
			-- the car pushes wide rather than stepping out. The handbrake cut
			-- was deepened to match so a deliberate throw still breaks it.
			grip = 1.06,
			peakSlipDeg = 9.5,
			riseShape = 0.55,
			-- The gentle falloff ends at 26 deg and the deep floor starts at 30:
			-- below ~25 deg (a held drift) the rear is still near full grip,
			-- past 30 it lets go progressively. With the first floor lasting to
			-- 40 deg the rear had 98% grip at 40 and a tapped handbrake snapped
			-- the car straight instead of letting it come round.
			slideSlipDeg = 26,
			-- Higher floor and a straighter falloff: grip goes away gradually
			-- past the peak, which is the warning the driver feels before it
			-- lets go, instead of holding then dropping off a cliff.
			slideGripRatio = 0.82,
			falloffShape = 1.4,
			-- Rear lets go deep: this is what lets the car keep rotating and
			-- carry its speed through a Ta'geed instead of scrubbing to a stop.
			-- Raised twice from 0.3 at 30 degrees. At 0.3 and again at 0.5 a
			-- car let go at 43 degrees with hands off kept rotating to 180.
			-- This floor only matters once the lever is released: a held
			-- handbrake cuts the rear to 0.08 regardless, so a Ta'geed still
			-- comes round, and a released slide now has enough rear to stop.
			deepSlideSlipDeg = 45,
			deepSlideGripRatio = 0.55,
			-- Drive grip as a multiple of the lateral peak. Launch was grip
			-- limited with the circle round: 0-60 in 3.8 s with the traction
			-- control hunting the edge. Tread bites harder along its rolling
			-- direction than across, so the rear gets an ellipse. This only
			-- touches how much throttle the rear takes before it spins; what
			-- it does sideways, and so every drift number, is unchanged.
			-- 1.55 with the TC floor at 0.7: 0-70 in 2.65 s and 0-100 in 3.9
			-- (1.4 / 0.6 was 3.0 and 4.35). Power-over at 40-60 km/h under
			-- full lock still peaks at 1-3 degrees, so the drift is untouched.
			-- 1.9 with the slip model's launch control: the owner found the
			-- launch still flat. 0-30 1.07 -> 1.0 s, 0-100 4.1 -> 3.6 s. It
			-- also pushes harder on the gas in a slide (a spinning rear's
			-- force is drive grip), so slipModel.slideRelief came down to match.
			longitudinalGrip = 1.9,
		},
		speedFadeMps = 1.0, -- lateral force fades to zero below this speed
		-- Slide momentum (Tire.scrubRelief): while the car is sideways, this
		-- fraction of the drag the tyres' lateral forces put against the
		-- velocity is handed back at the centre of mass. The force that bends
		-- the path and every yaw moment are untouched, so steering, throws and
		-- catches feel the same; a Tanteel chain or a Sefty 360 just stops
		-- scrubbing the car to a halt. Never below fromDeg of drift or
		-- minSpeedKmh, and never enough to push the car on.
		slideMomentum = {
			slideRelief = 0.38,
			leverRelief = 0.6,
			fromDeg = 10,
			fullDeg = 25,
			minSpeedKmh = 30,
			fullSpeedKmh = 60,
		},
		-- THE SLIP MODEL (VehicleSim/Wheel.luau). Each wheel carries its own
		-- spin; drive, brakes, engine braking and the handbrake are torques on
		-- it, and the tyre force comes from the slip angle and the slip ratio
		-- together, through the axle curves above, with grip falling off under
		-- load. A spinning rear in a slide pushes along its nose and lets the
		-- tail hang; a locked rear drags and lets it go. Off (enabled = false)
		-- is the legacy friction-circle tyre, kept as the A/B.
		slipModel = {
			enabled = true,
			peakSlipRatio = 0.12, -- a road tyre peaks around 10-15% slip
			lowSpeedMps = 3, -- floor on the slip ratio's denominator, for a calm standstill
			-- Grip lost per unit of load over static: the outside tyres in a
			-- slide and the rears under a launch grip less than their load
			-- alone says. Real road tyres are around 0.1.
			loadSensitivity = 0.08,
			loadFactorMin = 0.6,
			loadFactorMax = 1.25,
			wheelInertia = 1.4, -- kg m^2, a 17" road wheel and tyre
			-- Crank-side inertia reflected onto the rears through the gearing,
			-- so first gear spins up slowly and fifth flares.
			engineInertia = 0.15,
			substepSeconds = 0.003,
			-- The lever is a brake torque on the rears plus a grip cut. A full
			-- lock (2,500 Nm, past the ~2,200 the tyre can react) is what a
			-- real handbrake does, and measured it dragged a lever 360 from
			-- 110 down to 72 and cost every throw 4 km/h. 700 drags the rears
			-- well into slip without locking them, and the 0.6 cut lets the
			-- tail go: 20 degrees in 0.28 s, the 360 exits at 85.
			handbrakeTorque = 700,
			handbrakeGripCut = 0.6,
			-- The flick's rear grip cut for this model (steering has the
			-- legacy one). Real weight transfer and a spinning rear already
			-- swing the tail, so less of the stand-in is needed: at the
			-- legacy 0.35 a part-throttle flick from 100 rotated to 85-89
			-- degrees against the legacy car's 72-74; 0.5 gave 82-84 and
			-- 0.7 gives 76-79.
			flickRearGripMultiplier = 0.7,
			-- Launch control: under tractionControlBelowKmh, pointing straight,
			-- the throttle is capped at this fraction of the drive the rear
			-- tyres can put down at their peak slip, so a launch grips at the
			-- limit instead of spinning onto the sliding floor. Measured
			-- without it (the spin-and-cut loop only): 0-30 in 1.20 s and 7
			-- m/s^2 for the first second. Above 1 lets the rears spin up.
			launchGripUse = 1.0,
			-- Slide momentum for this model (see slideMomentum above). Pure
			-- physics scrubs almost as hard as the legacy tyre did (held slide
			-- 97 to 70, chain 96 to 76, lever 360 exit 70 with both at 0),
			-- so the relief stays. With the rear's drive grip at 1.9 a spinning
			-- rear pushes harder on the gas, so less is needed: at 0.25 / 0.7
			-- the held slide loses 6-7 km/h in 4 s, the chain 5, the lever 360
			-- exits at 83. The held slide is sensitive here: 0.2 lost 13, 0.3 lost 4.
			slideRelief = 0.25,
			leverRelief = 0.7,
		},
	},

	drivetrain = {
		-- Tafheet lives at 160-260 km/h. Bumped about a third over the first
		-- pass so highway speed arrives in a few seconds rather than ten,
		-- and another 15% later. Below about 100 km/h the launch is grip
		-- limited (8.6 kN on the rear axle, traction control hunting the
		-- edge) and torque makes no difference to it; above that, in third
		-- and up, the engine is the limit and this is what pulls 100-150.
		-- Every car's curve is multiplied by powerScale below, and the launch
		-- has launchGrip (speed-feel, 2026-10-05).
		torqueCurve = { { 1000, 380 }, { 2500, 550 }, { 4000, 640 }, { 5500, 620 }, { 6500, 500 }, { 7000, 0 } },
		-- A sixth gear for the higher top speed (speed-feel, 2026-10-05): the
		-- five-speed box ran out at the rev limiter near 270 km/h; 0.62 gives
		-- about 350 at 6800 rpm (0.68 gave 320 for the 300 limit; the owner
		-- then asked for 10% more overall), and the first five are untouched.
		-- 0.58 (for +20%) was too tall: the Kamri was slower to 280.
		gearRatios = { 3.5, 2.1, 1.4, 1.0, 0.8, 0.62 },
		reverseRatio = 3.2,
		finalDrive = 3.9,
		drivelineEfficiency = 0.9,
		-- Differential lock, 0 open to 1 welded. An open diff sends torque to
		-- the wheel with the least grip, so on two wheels the airborne rear
		-- takes it and the grounded one barely drives, which is why a real
		-- natl can run straight. A welded diff drives the grounded wheel
		-- alone and yaws the car. Partial lock keeps the welded feel in a
		-- four-wheel drift (loads stay close) and opens up when one lifts.
		diffLock = 0.25,
		-- Which wheels drive (DESIGN.md, Drivetrains). "RWD" is every car
		-- until the catalog says otherwise (the owner, 2026-10-05: "the drift
		-- style to differ slightly depending on the drivestyle of the vehicle
		-- (awd,rwd,fwd,etc)"). FWD drives the fronts; AWD splits by
		-- frontShare through a fixed centre diff. Drift styles set the split
		-- (DriftStyles).
		layout = "RWD",
		frontShare = 0.5,
		-- The front axle's diff under FWD and AWD, like diffLock for the
		-- rear: open enough that a lifted wheel on two wheels does not yaw
		-- the car.
		frontDiffLock = 0.25,
		idleRpm = 900,
		redlineRpm = 6800,
		upshiftRpm = 6400,
		downshiftRpm = 3000,
		shiftTime = 0.08, -- torque is cut for this long; 0.15 left a quarter-second flat spot at the 1-2
		-- In a slide (drift angle past slideShiftFromDeg) the box shifts up by
		-- the engine's own rpm, spin included, and never down. Measured
		-- before (2026-09-23): a held drift in 2nd at 70 km/h sat at
		-- 6720-6800 rpm on the limiter 94% of the time, because road speed
		-- said 4400 and wheelspin never upshifted; a handbrake throw could
		-- drop it to 1st mid-slide. Only above slideShiftMinKmh: a wheelspin
		-- launch wags the tail past 15 degrees, and without the floor the box
		-- shifted up under the spin (0-100 went from 3.6 s to 4.9 and 8.7).
		-- false is the old road-speed box everywhere.
		slideShift = true,
		slideShiftFromDeg = 15,
		slideShiftMinKmh = 40,
		-- A slide lasts this long after the angle drops back under
		-- slideShiftFromDeg (a transition swings through zero; the box hunted
		-- 3>4>3>2 through a chain), and takes the box up at most
		-- slideShiftMaxUpshifts gears (uncapped, a held drift at full
		-- throttle climbed 3>4>5). With 1, strong wheelspin brushes the
		-- limiter for part of a held slide (measured 16-42%, against 93%
		-- with no slide shifting); 2 keeps the revs lower but lets the box
		-- run up the gears. The owner's feel call.
		slideShiftHoldSeconds = 0.6,
		slideShiftMaxUpshifts = 1,
		spinRpmRate = 6000, -- rpm/s the engine climbs while the rear spins
		-- Lift-off is how a transition swings: engine braking loads the nose
		-- and lightens the rear for the flick. 40 was too little to feel.
		engineBrakeTorque = 90, -- Nm at redline, scales with rpm
		brakeForce = 14000, -- N total at full pedal
		brakeBias = 0.65, -- fraction on the front axle
		brakeFadeMps = 0.5, -- brakes fade to zero below this speed (no jitter at rest)
		reverseEngageMps = 0.5, -- below this speed, brake with no throttle selects reverse
		-- ...and only after the brake has been held that long while stopped,
		-- so braking to a standstill does not snap into reverse.
		reverseHoldSeconds = 0.4,
		-- Top speed as a limiter: drive fades over the last topSpeedFadeKmh so
		-- the ceiling is a plateau. It was 210 (the map's 400 m curve is at the
		-- grip limit at 220); 300 since speed-feel (2026-10-05: the owner,
		-- "overall game driving feels pretty slow ... needs to feel at least
		-- 50% faster if not 2x"; real tafheet runs 160-260), so that curve is a
		-- braking corner now. A car whose drag tops it out first never sees
		-- the limiter (the Pickup near 245, the Cruiser near 270). 330 from
		-- 300 when the owner asked for 10% more overall (2026-10-05: "instead
		-- of 20% do 10%, it feels to fast right now").
		topSpeedKmh = 330,
		topSpeedFadeKmh = 25,
		-- The game's pace: the torque curve times powerScale. 1.45, then 1.6
		-- for 10% more overall (2026-10-05), with the launch grip below: see
		-- TUNING.md (drivetrain) for the measured 0-100, 0-200 and top speeds.
		-- Up: quicker everywhere past the launch.
		powerScale = 1.6,
		-- The driven tyres' drive grip times launchGrip off the line, pointing
		-- straight (never in a slide, under the lever or on two wheels),
		-- fading out from launchGripFullKmh to launchGripEndKmh. Below about
		-- 100 km/h the launch is grip-limited, so power alone did nothing
		-- there. 1.4 to 140 km/h, then 1.54 to 155 for 10% more. Up: a harder
		-- launch.
		launchGrip = 1.54,
		launchGripFullKmh = 60,
		launchGripEndKmh = 155,
		-- Launch traction control, active under this speed. A loop, not a
		-- cap: the throttle multiplier winds down at cutRate while the rear
		-- spins and back up at recoverRate while it grips, never below min.
		-- With no TC the first two seconds of a launch sat at 7-23 km/h in
		-- wheelspin; a fixed 0.55 cap was slower still. The grip ceiling for
		-- 1,600 kg at this rear grip is about 5.3 s to 100.
		-- Active through the midrange too: measured at 64 km/h the rear was
		-- spinning at 82% of peak grip and the car pulled 3.6 m/s^2 instead of
		-- 4.7. Gated off above tractionControlMaxDriftDeg of slide and while the
		-- lever is in, so it never touches a drift.
		-- Left at 120 with the game's pace: the review feared front drive's
		-- fronts would spin from 120 to the 3-4 shift with 1.45 times the
		-- torque, but the Hatch runs 100-160 in 2.46-2.53 s with it at 120 or
		-- 160 alike, its fronts at their peak slip (11%), not past it
		-- (speed-feel, Play, 2026-10-05).
		tractionControlBelowKmh = 120,
		tractionControlMaxDriftDeg = 8,
		-- Floor raised and recovery quickened for the launch: at 0.35 and
		-- 1.2/s each spin cost half a second of throttle before the loop
		-- wound back to the edge.
		tractionControlMin = 0.7,
		tractionControlCutRate = 5,
		tractionControlRecoverRate = 4,
	},

	steering = {
		maxSteerDeg = 38,
		-- Quick hands. Lock to lock in a flick took 0.26 s at 240/360, a third
		-- of the whole initiation time.
		steerSpeedDegPerSec = 320,
		steerReturnDegPerSec = 520,
		-- Back to 0.15 from a trial at 0.2: the assist counter-steers against
		-- every initiation too, and at 0.2 it cost the handbrake a tenth of a
		-- second to 20 degrees. The taper and the rear bias do the stability.
		driftAssist = 0.15, -- 0..1, adds this fraction of the drift angle as counter-steer
		-- The assist fades out past these angles so it stops fighting a spin:
		-- at 90 deg of drift it was steering 13 deg against the rotation.
		driftAssistFadeStartDeg = 45,
		driftAssistFadeEndDeg = 75,
		-- When the driver's hands are off the wheel (|steer| under
		-- driftAssistHandsOffBelow) the assist rises to this, so lifting and
		-- straightening brings the car back on its own. Hands on, the driver's
		-- authority is untouched. It also runs under a held slide (lever or
		-- gas, wheel centred): there the controller holds the angle and the
		-- assist only aligns the fronts with the path, which is what keeps
		-- the speed in.
		driftAssistHandsOff = 0.7, -- 0.4 was 17 deg of counter-steer at 43 deg of slide, not enough to catch it
		driftAssistHandsOffBelow = 0.1,
		-- Speed-sensitive lock: km/h -> fraction of maxSteerDeg. Full lock for
		-- parking and low-speed work, tapering at highway speed so turning
		-- alone cannot pitch the car sideways.
		speedLockCurve = { { 0, 1 }, { 40, 1 }, { 90, 0.55 }, { 150, 0.32 }, { 220, 0.28 }, { 300, 0.28 } },
		-- The taper lifts back toward full lock as the car goes sideways, so a
		-- slide stays catchable at speed. Degrees of slip for full relief, and
		-- how much of the taper it lifts (0 disables it, 1 gives the whole
		-- wheel back).
		counterSteerReliefDeg = 25,
		counterSteerRelief = 1,
		-- A handbrake pull is a deliberate throw, so the taper
		-- lifts for that window (1 = full wheel, 0 = taper still applies).
		-- Without it a Ta'geed at 160 km/h has 13 deg of steer to start with.
		throwRelief = 1,
		-- Keep the throw relief for this long after the handbrake is let go
		-- so the wheel does not shrink to a third mid-spin.
		throwReliefTailSeconds = 1.5,
		-- The flick: a hard steer past flickFromLock one way, then the other
		-- way within flickWindowSeconds, is read as a deliberate throw and gets
		-- flickRelief of the taper back (1 = the whole wheel) for the throw
		-- tail. A held turn never trips it, so the taper that keeps the car
		-- planted on a bend is untouched. 0 disables the flick.
		flickFromLock = 0.5,
		flickWindowSeconds = 0.45,
		flickRelief = 1,
		-- The reversal also cuts rear grip for flickGripSeconds, standing in
		-- for the weight transfer a real pendulum turn gets. Without it the
		-- relief alone peaked at 10 degrees from 95 km/h.
		flickRearGripMultiplier = 0.35,
		flickGripSeconds = 0.5,
		-- The throw controller. While the lever is in (or for the flick
		-- window) the rate the drift angle changes is steered toward a
		-- target: the wheel's direction times throwYawRateDegPerSec, scaled
		-- by how far the wheel is turned. Full lock under the lever comes
		-- round for a 360; centred, the car holds whatever angle it has,
		-- which is a held slide; counter-steered, the angle comes back. The
		-- lever is permission. This replaced an onset impulse: a fixed kick
		-- was either too weak to start a 360 or, at 15,000 Nm, an
		-- unrecoverable whip. A rate target cannot run away, which is what
		-- keeps this off ice. Measured without any of it, a held lever from
		-- 110 km/h stalled at 180 degrees going backwards: the steered fronts
		-- fight the rotation past 90.
		-- Rate: 150 deg/s brings a 360 round in about 2.6 s. Higher spins
		-- faster and harder to time; lower is lazier and scrubs more speed
		-- because the car spends longer sideways.
		throwYawRateDegPerSec = 150,
		-- Nm per deg/s of error, capped at throwYawMaxTorque. The cap sets
		-- how hard the onset kicks and whether the controller can overpower
		-- the fronts in the backwards half of a spin; the gain sets how
		-- tightly the rate is held once there. The car's yaw inertia over
		-- this gain is the catch's time constant: at 250 it was 0.17 s and
		-- a full-lock turn-in carried 26 degrees past where the wheel was
		-- centred before the hold took; 600 makes it 0.07 s.
		throwYawGain = 600,
		throwYawMaxTorque = 16000,
		-- Filter on the path's own turn rate, which the controller adds to
		-- its target so "centred" means "hold the angle" on a curving path.
		throwPathFilterSeconds = 0.05,
		-- Centred wheel under the lever: once the angle has stopped moving
		-- (under throwHoldSettleDegPerSec) it is latched, and the controller
		-- asks for throwHoldGain deg/s of correction per degree off it,
		-- capped at the throw rate. Higher gain is a stiffer hold.
		-- 6, from 3: at 3 a slide handed to the gas at 14 degrees faded to
		-- straight in two seconds, the tyres' realigning beating a 12 deg/s
		-- correction; small angles need a stiffer hold than big ones.
		throwHoldGain = 6,
		throwHoldSettleDegPerSec = 25,
		-- Torque cap for the catch when the wheel is centred, higher than
		-- the onset cap so the yaw a full-lock turn-in built is absorbed
		-- in a few tenths instead of carrying the car 40 degrees past
		-- where the wheel was centred. The chassis has about 3,600 kg m^2
		-- of yaw inertia, so 60,000 stops 160 deg/s in 0.17 s, which is
		-- 13 degrees of travel; 32,000 was 25.
		throwHoldMaxTorque = 60000,
		-- The target fades to nothing below throwMinSpeedKmh and is full from
		-- throwFullSpeedKmh, so a second spin from a car that has scrubbed
		-- down to 50 is a struggle and a parking-lot pull does nothing. This
		-- is the "crazier tricks stay hard" knob: raise throwFullSpeedKmh and
		-- a 720 needs more entry speed.
		throwMinSpeedKmh = 30,
		throwFullSpeedKmh = 70,
		-- Past 90 degrees of drift the fade is lifted to this much authority
		-- so a spin that has run out of speed still comes round instead of
		-- stalling backwards with the lever in. Starting a spin is still
		-- gated by the speeds above.
		throwFinishAuthority = 0.6,
		-- With the lever out and the wheel centred the same authority brings
		-- the car back from anything past this angle, so letting go is
		-- always a catch. Under it the damping and the hands-off assist do
		-- the job on their own. The wheel overrides.
		throwFinishFromDeg = 25,
		-- Hands off past this angle and still rotating, the car carries on
		-- round rather than coming back the short way.
		throwFinishCarryDeg = 120,
		-- Throttle is the second permission. Gas past throwThrottleHold with
		-- the car already past throwThrottleHoldFromDeg of drift keeps the
		-- controller alive with the lever out, so a slide started on the
		-- lever is held on the gas: full rear grip, no lever drag, the
		-- wheel still the dial. Lift and the car comes back. Throttle alone
		-- never starts a slide (the angle gate), so the planted numbers for
		-- turning under power are untouched.
		throwThrottleHold = 0.8,
		throwThrottleHoldFromDeg = 20,
		-- Once on, the gas permission survives the straight moment of a
		-- transition and only drops after this long under the gate with
		-- the wheel centred (or when the gas is lifted).
		throwThrottleHoldGraceSeconds = 0.5,
		-- The lever arms the gas permission as well, so a hand-off from the
		-- lever to the gas holds whatever angle the car has; once on it
		-- keeps down to this angle, a lower bar than starting.
		throwThrottleHoldKeepDeg = 10,
		-- Yaw damping while the car is NOT being thrown (no lever, no flick
		-- window), Nm per degree per second of yaw rate. A slip-angle tyre
		-- model has almost no yaw stiffness once both axles are sliding: the
		-- front and rear forces point the same way and their moments cancel,
		-- so a released slide kept rotating at a constant 110 deg/s all the way
		-- to 180 with full counter-steer applied. Real tyres self-align as
		-- the rear comes back; this stands in for that. Off under the lever
		-- (the controller holds the rate there). Raise it for a car that
		-- settles faster after a slide, lower it for one that swings further.
		slideYawDamping = 130,
	},

	handbrake = {
		-- Lowered from 0.35 alongside the softer rear falloff. The rear now
		-- holds far more grip a few degrees past peak, which slowed the pull
		-- from 0.24 s to 0.33 s to reach 20 deg; cutting deeper puts that back
		-- without touching the falloff that made the car stable.
		-- 0.4 is a locked tyre, not ice. It was cut to 0.08 to make the pull
		-- fast enough, and that is what made every slide unrecoverable: with
		-- no rear friction the yaw rate hit 176 deg/s by 28 degrees of drift
		-- and kept climbing after the lever was let go. A locked wheel keeps
		-- sliding friction that damps yaw. The throw impulse in `steering`
		-- now does the initiation work instead.
		rearGripMultiplier = 0.45,
		-- 2,000, down from 8,000: at 8,000 the lever alone was 0.5 g of drag,
		-- 11 km/h for every second of a spin, before the tyres scrubbed
		-- anything. The rotation no longer needs it; what is left is the
		-- locked-rear feel and a little speed bleed under the lever.
		brakeForce = 1000, -- N total on the rear axle
		-- Grip comes back over this long after the lever is let go instead of
		-- snapping back in one step, so releasing mid-slide reads as a hand-off
		-- to throttle rather than a jolt.
		-- A tapped handbrake will not complete a 360 at any setting here
		-- (measured 255-346 deg): once the car travels backwards the rears
		-- roll again and their grip kills the rotation. A held handbrake
		-- keeps them locked and comes round in ~3.4 s, which is the real
		-- Ta'geed technique. 0.4 keeps a release mid-slide soft.
		-- 0.2, down from 0.4: with the lever let go at 43 degrees and hands off,
		-- 0.4 s of a still-cut rear was enough to spin the car to 175.
		releaseSeconds = 0.15,
	},

	-- How the pedals work a slide (VehicleSim/DriftControl.luau). These are
	-- the Classic style's numbers; DriftStyles sets them per style (the
	-- owner, 2026-10-05: drift styles by drivetrain, and "the ability to
	-- kick off the exhaust during a drift"). None of it acts while the lever
	-- is in, so the lever's 360s, holds and catches are the same everywhere.
	drift = {
		-- The feather: a lift this short keeps a gas-held slide (it used to
		-- drop at once: a 0.25 s lift took 30 degrees to 1 a second later,
		-- measured 2026-10-05), with the angle moving this fast toward
		-- straight meanwhile (- grows it: front drive's lift-off oversteer).
		-- The gas back on inside it kicks kickDeg more angle over kickSeconds
		-- (- pulls it in: the fronts pull straight). Lifting longer than this
		-- is the catch, as before.
		featherSeconds = 0.3,
		-- 50 and 8 from 25 and 5: a hands-off catch (lift and centre) waits out
		-- the feather first, and at 25 it took 0.82 s against 0.53 before
		-- the feather; at 50 it takes 0.59-0.68, and a 0.2 s feather dips the
		-- slide 3 degrees and the kick puts back all but 1-2 (Play,
		-- 2026-10-05).
		featherDegPerSec = 50,
		kickDeg = 8,
		kickSeconds = 0.2,
		-- A gas-held slide's angle eases toward straight this fast (front
		-- drive's slides fade), and is kept between holdMinDeg and
		-- holdMaxDeg at holdEaseDegPerSec.
		holdDecayDegPerSec = 0,
		holdMinDeg = 0,
		holdMaxDeg = 180,
		holdEaseDegPerSec = 30,
		-- The lift throw (0 off): lifting fast with the wheel past
		-- liftThrowSteer at liftThrowMinKmh or more, before the car is
		-- sideways, throws it with this permission and the rear's grip times
		-- liftThrowRearGrip, for liftThrowSeconds. Lift-off oversteer.
		liftThrow = 0,
		liftThrowSeconds = 0.5,
		liftThrowMinKmh = 60,
		liftThrowSteer = 0.5,
		liftThrowRearGrip = 1,
		-- What a lift is, for the lift throw and the exhaust (EngineAudio's
		-- bursts and drift flutter): the throttle under liftTo within
		-- liftWindowSeconds of having been at liftFrom or more. A gamepad
		-- trigger let go by hand passes through the middle over two or three
		-- frames, which a one-step edge missed (final review, 2026-10-05).
		-- EngineAudio's liftFrom is engineAudio.crackleLiftFrom.
		liftFrom = 0.6,
		liftTo = 0.1,
		liftWindowSeconds = 0.15,
		-- Power-over: past this much steer launch and traction control step
		-- aside (above 1: never), and the gas hold arms from
		-- steering.throwThrottleHoldFromDeg times gasHoldFromScale. With
		-- powerOverThrow above 0 the gas and that much wheel at
		-- powerOverMinKmh or more throw the car (that permission, the rear's
		-- grip times powerOverRearGrip) until the gas hold takes it.
		powerOverSteer = 2,
		powerOverMinKmh = 30,
		-- ...and no more than this: power-over is a low-gear move, and over it
		-- a full-key lane change on the highway must not throw the car.
		powerOverMaxKmh = 1000,
		powerOverThrow = 0,
		powerOverRearGrip = 1,
		gasHoldFromScale = 1,
		-- Times the car's slide momentum relief (slipModel.slideRelief); the
		-- lever's (leverRelief) is left alone.
		slideReliefScale = 1,
		-- Part throttle (a trigger): an armed hold stays on over keepThrottle
		-- (1: the gate, steering.throwThrottleHold, as before), tightening
		-- toward straight by up to partialDegPerSec the further it is off
		-- full gas. More gas, more angle.
		keepThrottle = 1,
		partialDegPerSec = 0,
		-- The kick's drive: the stab after a feather pushes the driven
		-- wheels this many times as hard for kickSeconds, the clutch dumped
		-- (a burst of wheelspin, revs and smoke). 1 is none.
		kickDriveScale = 1,
		-- The clutch-kick entry (0 off): on the gas with the wheel past
		-- kickThrowSteer at kickThrowMinKmh or more, before the car is
		-- sideways, a lift and the gas back inside featherSeconds throws it
		-- with this permission, the rear's grip times kickThrowRearGrip,
		-- for kickThrowSeconds.
		kickThrow = 0,
		kickThrowSeconds = 0.4,
		kickThrowMinKmh = 40,
		kickThrowSteer = 0.6,
		kickThrowRearGrip = 1,
		-- The brake entry (0 off): the brake pressed past brakeThrowFrom on the
		-- gas, with the wheel past brakeThrowSteer at brakeThrowMinKmh or
		-- more, before the car is sideways, throws it once per press:
		-- left-foot braking, the rally pendulum's brake. Off the gas the brake
		-- is only a brake (final review: braking into a corner threw Rally,
		-- a default).
		brakeThrow = 0,
		brakeThrowSeconds = 0.4,
		brakeThrowMinKmh = 50,
		brakeThrowSteer = 0.5,
		brakeThrowRearGrip = 1,
		brakeThrowFrom = 0.5,
		-- The pivot: brake and gas together in a held slide grow the angle
		-- this fast (left-foot braking). 0 is off.
		brakeGrowDegPerSec = 0,
		-- ...with the brake's force times this while it pivots: a light left
		-- foot (a key is a full brake, 14 kN, which would stop the car).
		brakeGrowBrakeScale = 1,
		-- The gas hold's ceiling: steering into a slide held without the
		-- lever or a flick (the gas hold, and the lift, brake, kick and power
		-- throws) adds no angle past this, so the wheel held into a slide
		-- takes it wider and the line (CarConfig.line) carries it that way,
		-- where it used to come round. 180 is none: full lock on the gas
		-- spins the car, the gas 360. The lever is never capped.
		dialMaxDeg = 180,
		-- Steering into a gas-held slide turns the angle at this share of
		-- steering.throwYawRateDegPerSec; counter-steer keeps the whole rate,
		-- so a transition swings through at full speed ("countersteer faster
		-- than steer-in", research 2026-10-05). 1 is the old dial.
		dialIntoScale = 1,
	},

	-- The line (VehicleSim/Line.luau): where a held slide goes. Off here,
	-- which is the car as it was (the Classic mode); the drift modes set it
	-- (DriftStyles). The owner, 2026-10-05: "make sure its easy to control
	-- the sideway drifting within the highway boundries". Measured before
	-- it, a slide held on the gas from 100 km/h with the wheel centred went
	-- 79 m sideways in 4 s, its path turned 74 degrees; a carriageway is
	-- 38 m.
	line = {
		-- How much of a held slide's own curve is taken out with the wheel
		-- centred: 0 is the tyres' circle, 1 dead straight on.
		hold = 0,
		-- Sideways g toward the steered side at full steer, on top: how fast
		-- the wheel moves a held slide across the lanes.
		steerG = 0,
		-- Under the lever the wheel turns the spin, so only this share of it
		-- aims the line; 0 sends a 360 straight on down the road.
		leverSteerShare = 0,
		-- The most the line ever adds, g.
		maxG = 1,
		-- It fades in from fromDeg of drift to fullDeg, and from minKmh to
		-- fullKmh, so turning and parking never feel it.
		fromDeg = 8,
		fullDeg = 16,
		minKmh = 30,
		fullKmh = 50,
		-- Steering into the slide lets this share of the hold go at full
		-- steer: the wheel held into a drift is a corner being taken, so the
		-- drift turns with the road.
		intoRelease = 0,
		-- Under the lever: its own hold, from straight up (a spin's onset is
		-- where its path turns), over its own speeds, so a highway 360 goes
		-- on down the road and a handbrake turn at city speed stays a turn.
		leverHold = 0,
		leverMinKmh = 60,
		leverFullKmh = 90,
	},

	twoWheel = {
		-- 20,000 from 12,000: the owner called the lift slow and heavy. With
		-- the roll damping it reached 30 degrees in about a second; this is
		-- about half that.
		-- 15,000. 18,000 was tried for a bigger first tip and came back as
		-- too strong and overwhelming, so this is back where it was.
		liftTorque = 15000, -- Nm extra while lifting
		-- 0.9 from 1.0: a fully cancelled pendulum is neutral and needs
		-- nothing from the driver. Leaving a tenth of gravity in makes the
		-- car want to come down the whole time, so it has to be worked.
		gravityCancel = 0.93, -- fraction of gravity's restoring torque cancelled while balanced (>1 leans off faster); 0.9 needed a tap every second
		targetRollDeg = 35, -- keep below atan(tire grip) or the base slides out from under the car
		-- Outward lean while balanced. Throttle already pushes the car outward
		-- on its own (only the grounded rear drives, so gas yaws the car away
		-- from the low side), so this stays small: at 400 the car leaned in at
		-- 12 deg/s under 0.4 throttle and a tap was erased in half a second.
		leanTorque = 150,
		instability = 8, -- Nm/deg extra outward push above targetRollDeg; 8 from 6 so a lean past the target runs away a little faster
		-- Spring about targetRollDeg while balanced, Nm per degree. Measured
		-- without it: holding Q at 90 km/h peaked at 37 degrees and sank
		-- back to 12 with the key still down, because the gravity cancel is
		-- a model and the real restoring torque was larger. The spring soaks
		-- up that error so the car holds; taps and steering move it about
		-- the hold. 0 restores the pure pendulum. Higher = stickier hold,
		-- less to do; lower = more balancing to do.
		-- 320 was a magnet: taps did nothing and holding the opposite key could
		-- not land the car. 120 covers the model error and leaves the rest to
		-- the driver.
		-- 90 from 160: less of a hold, more of a pendulum. The spring only
		-- has to cover the model error now that gravity itself does the
		-- pulling down.
		balanceSpring = 110,
		-- Symmetric: the spring holds the car near the target from both
		-- sides, so it hovers instead of going over. true is lift-only,
		-- which is what made a held key topple.
		balanceSpringOneSided = false,
		-- The spring winds down to balanceSpringFloor of itself over
		-- balanceSpringDecaySeconds with no tap toward the lifted side, and a
		-- tap winds it back to full. At the floor the model error wins and
		-- the car sinks home, so an ignored natl lands itself in a few
		-- seconds and a tap every couple of seconds keeps it up. Longer
		-- decay or a higher floor is a lazier ride; floor 1 never sinks.
		-- Measured at 90 km/h: a floor of 0.3 parked the ignored car at 15
		-- degrees for ever; 0.1 lets it come home.
		balanceSpringDecaySeconds = 3,
		balanceSpringFloor = 0.1,
		-- The gravity cancel winds down on the same envelope, to this
		-- fraction of itself. Needed because a fully cancelled pendulum is
		-- neutral at every angle: with the spring at its floor the ignored
		-- car hovered at 9 degrees instead of coming home. 0.8: at 0.85 the
		-- engine's extra torque on the grounded rear held an ignored car up
		-- for 7 s.
		balanceCancelFloor = 0.8,
		rollDamping = 60, -- Nm per deg/s; 60 from 80: 45 let a 20,000 lift overshoot to 58 degrees
		-- Lean input (Q/E, gamepad bumpers, touch LEAN buttons). Two gains
		-- because catching a lean needs more authority than adding to one.
		-- Sized against rollDamping: leanIn/rollDamping is roughly the degrees
		-- per second the car climbs while you hold the key, so 450/60 is about
		-- 7°/s in and 1800/60 about 30°/s back down.
		-- Taps have to compete with the two big levers the physics already
		-- gives the player: steering (a turn toward the low side drops the car,
		-- away lifts it) and throttle (only the grounded rear drives, so gas
		-- yaws the car away from the low side and holds it up). With the tap
		-- envelope a press lands its whole gain at once, then decays.
		leanInTorque = 5500, -- Nm at a fresh press toward the lifted side (go further up); a tap should visibly lift against the sag
		leanOutTorque = 4500, -- Nm at a fresh press toward the grounded side (come back down); 6000 dropped 16 degrees a tap, holding it lands the car
		tipRollDeg = 62, -- past this the mode releases and gravity finishes the fall (static tip is atan(halfTrack/comHeight) ≈ 56°)
		rimGripStartDeg = 42, -- roll where the tires start biting on rim/sidewall
		rimGripBoost = 0.7, -- extra grip fraction at full dig-in (10° past the start)
		landingDamping = 30, -- Nm per deg/s while coming down; 30 from 60 so the drop is a drop, not a float
		suspensionBias = 1.8, -- grounded-side stiffness multiplier while lifted
		-- Speed gates, like a real sidewall skier: nothing lifts at parking
		-- speed, full lift from fullLiftSpeedKmh, and the balance fades away
		-- below holdFadeSpeedKmh so a car that has slowed down settles.
		-- The owner's rule: nothing tips under 90 km/h. Full lift from 100.
		-- The hold fades out below 90 and is gone by 60, so a car that does
		-- not keep its speed up comes back down on its own, slowly.
		minLiftSpeedKmh = 90,
		fullLiftSpeedKmh = 100,
		holdFadeSpeedKmh = 60,
		-- Tap balance: a press gives its whole push at once, then decays
		-- toward leanHoldFloor over leanHoldDecaySeconds while held.
		-- Stabilise by tapping against the lean, not by holding.
		leanHoldDecaySeconds = 0.45,
		-- A fresh press ramps to full over this long rather than landing on
		-- one frame (with the tap boost, a tap jolted the roll rate by up to
		-- 106 deg/s in a step). Short enough that a tap still reads as a tap.
		leanAttackSeconds = 0.06,
		leanHoldFloor = 0.3,
		-- Same floor as the catch key: the in-key decays when held, so
		-- leaning on it stops pushing rather than carrying the car over.
		-- 1 makes a held key topple, which was tried and was too punishing.
		leanInHoldFloor = 0.3,
		-- The key toward the grounded side held this long is a landing, not a
		-- catch: the controller lets go and the car comes down. Measured
		-- without it, a held E got the car to 4 degrees and the spring then
		-- lifted it back to 11.
		landHoldSeconds = 0.5,
		-- The launch, the hang, the keep-up taps and the drop (the owner,
		-- 2026-09-24: "the first tap launches it into the tilt angle, later
		-- ones help keep it, and when it drops the bounce"). Measured before
		-- at 100 km/h: one tap reached 30 degrees in 0.49 s, overshot to 40.5
		-- at 0.79 and sank straight back, landing at 2.7 s; a tap every
		-- 1.5 s hovered at 9-15; the landing was lowered in and settled in
		-- 0.35 s with no rebound (0.95 degrees past level).
		-- Tried and taken out: easing the lift off near the target (the
		-- 39.6 peak is momentum, the easing moved it 0.9 degrees) and a
		-- full-spring hang after the handover (0.91 s above 28 against
		-- 0.75; the sag is the model error, not the spring winding down).
		-- A fresh tap toward the lifted side adds tapBoost of liftTorque,
		-- full once the car has sagged tapBoostFullDeg below the target and
		-- less the closer it is, fading over tapBoostSeconds. Nothing above
		-- the target, so tapping cannot flip it. At 0.5 sized by the sag as
		-- a fraction of the whole target, a tap at 25 degrees was 2,000 Nm
		-- and the car sagged 20 degrees a second between taps anyway.
		-- 0.6 over 0.5 s from 1 over 0.3 s (2026-09-24, the owner: taps
		-- "less jerky"); the carry below does the lingering now, so the
		-- boost only has to lift, not hold.
		tapBoost = 0.6,
		tapBoostFullDeg = 15,
		tapBoostSeconds = 0.5,
		-- The carry (the owner, 2026-09-24: "let the initial one carry out
		-- for a good amount, subsequent taps help it linger a bit more").
		-- After the launch the balance holds firmer for carrySeconds: all of
		-- gravity cancelled and carrySpring extra balanceSprings on top of
		-- the normal one, at full until the last carryFadeSeconds and then
		-- fading back to normal. A tap toward the lifted side opens a carry
		-- of carryTapSeconds. The catch key ends it. Measured before: one
		-- tap was above 25 degrees for 1.17 s and down at 2.6 s; a tap every
		-- 2 s was above 25 for 3 of 9 s. A spring that multiplied the normal
		-- one and faded over the whole carry barely helped (3x: 1.34 s above
		-- 25; 7x: 1.58; 21x: 2.1, holding 33 for a second and a half).
		carrySeconds = 2.5,
		carryTapSeconds = 1.2,
		carrySpring = 12,
		carryFadeSeconds = 1,
		-- The carry spring's torque is capped, so it holds near the angle but
		-- does not snatch a sagging car up (uncapped, a tap at 15 degrees
		-- jolted 214 deg/s in one step). The tap boost does the lifting.
		carryMaxTorque = 3000,
		-- Sagged under this with nothing pushing it up, the controller lets
		-- go and gravity drops the car, so it lands with speed (measured
		-- 66 deg/s at touchdown, against 20 when lowered all the way in).
		-- 0 lowers it all the way in, as before.
		dropReleaseDeg = 10,
		-- ...over this long, so the release is a fade, not a jolt (cut on one
		-- frame: 28 deg/s of roll-rate change in a step). A tap toward the
		-- lifted side during the fade catches it.
		dropFadeSeconds = 0.3,
		-- For touchdownSeconds after a two-wheel landing the suspension
		-- damping runs at touchdownDampingScale, so the drop rocks the car
		-- on its springs. With full damping it stopped dead: 1 degree past
		-- level, settled in 0.3 s. Only after a natl landing; ordinary
		-- driving never sees it.
		-- Smoothed (the owner, 2026-09-24: "smoothen out the jerk and the
		-- drop/post stop"): at 0.35 for 0.6 s and then snapping back, the
		-- touchdown hit 91 deg/s in a step and bounced the car back up to
		-- 11.8 degrees at 214 deg/s; now it starts at 0.6 and eases back to
		-- full damping across the window.
		touchdownSeconds = 0.8,
		touchdownDampingScale = 0.6,
		-- Giving up a lift that does not get the car up (TwoWheel has the
		-- rule): 0 = never, as Tanteel and Takhmees have always run. The
		-- Hajwala car sets them in KitTune.natl.over (2026-12-15).
		liftGiveUpSeconds = 0,
		liftMaxSeconds = 0,
		-- Steering is the strongest balance lever there is on two wheels: a
		-- turn toward the low side drops the car, away lifts it, and at 80 km/h
		-- a 0.3 s tap of 0.2 steer was enough to flip it. Scale the lock while
		-- lifted so a touch tap (which ramps to ~0.9 steer in 0.3 s) is a
		-- correction, not a roll-over. Measured at 0.35: a 0.5 tap away
		-- still tipped it; 0.22 leaves that as a catchable lean.
		steerScale = 0.3, -- 0.3 from 0.22: the wheel is the real balance lever and it should be felt
		-- Extra scale on a turn AWAY from the low side while lifted. That is
		-- the direction that flips the car; toward the low side is the catch
		-- and keeps the full steerScale.
		steerAwayScale = 0.5,
		-- Yaw damping while lifted, Nm per deg/s. The front-heavy spring yaw
		-- and any drive on the grounded rear turn the car; this is the
		-- driver's steady micro-corrections, so a natl can run straight.
		yawDamping = 250,
		sidePickLean = 0.2, -- |lean| above this picks the roll side; with none held the car rolls left
		sidePickRollDeg = 15, -- while lifting below this roll a lean the other way still flips the side
		balancedEntryMarginDeg = 5, -- lifting hands over to balancing this many degrees before targetRollDeg
		landedRollDeg = 3, -- below this roll the car counts as back on four wheels
	},

	input = {
		keyboardSteerRampPerSec = 4,
		keyboardSteerReturnPerSec = 8,
		-- Touch steer buttons: the wheel follows what they ask for at
		-- touchSteerRatePerSec (1/s of full lock). The buttons ramp their own
		-- ask first, 4.5/s out and 8/s back (HudLab/LayoutD.luau).
		touchSteerRatePerSec = 8,
		gamepadDeadzone = 0.12,
		triggerDeadzone = 0.05,
	},

	camera = {
		positionLag = 8, -- 1/s, how fast the camera position catches up
		directionLag = 4, -- 1/s, how fast the look direction catches up
		-- The first drive's arrival (the welcome, 2026-11-11; the owner, of
		-- the starter car's reveal: "continue to overall enhance the UI and
		-- fluidity of the whole experience, including where the car starts").
		-- The chase camera begins `yawDeg` round the car from behind it, so
		-- the first thing a new player sees is their car's nose and the plate
		-- they just rolled. It waits there `holdSeconds` (the welcome's dark
		-- cover lifts in that time: Welcome's COVER_OUT), then comes round to
		-- the driving view at `rate` (1/s, in place of directionLag) for
		-- `seconds`. Once, after the welcome; every other spawn starts
		-- behind the car as it always did. yawDeg 0 turns it off. A bigger
		-- yawDeg starts further round the front; a lower rate makes the
		-- swing slower; a longer hold shows the nose for longer.
		arrival = {
			yawDeg = 140,
			holdSeconds = 1.2,
			rate = 1.7,
			seconds = 2.6,
		},
		profileBlendRate = 3, -- 1/s, how fast profile parameters cross-fade
		minSpeedForSwingMps = 3, -- below this the camera ignores the velocity direction
		-- The camera swings toward the way the car travels (a profile's
		-- driftSwing) only while the nose is within this many degrees of
		-- it; past that the car is taken to be backing up or spun, and the
		-- camera stays behind the nose. 90 is what it always was. ClipModes'
		-- "Hajwala Game" rides at 96 to 104 degrees and asks for 135: at 90
		-- its camera came round to the nose (56 degrees off the path, 1.2 s
		-- into a held slide, measured 2026-12-12).
		swingMaxDeg = 90,
		driftProfileEnterDeg = 25, -- |drift angle| that switches to the drift profile
		driftProfileExitDeg = 12, -- and back to normal (hysteresis)
		-- The follow carries this share of the car's own velocity, so at a
		-- steady speed the camera trails only (1 - followAhead) of the
		-- v / positionLag it used to (speed-feel, 2026-10-05). It trailed
		-- 8.4 m extra at 240 km/h and the car shrank to a speck, which reads
		-- as slow; under acceleration it still pulls back, which reads as fast.
		-- 0 is the old follow.
		followAhead = 0.7,
		-- A faint shake at speed: up to maxDeg of pitch and yaw, from fromKmh
		-- to fullKmh, at about hz. Subtle: the car must never look unstable.
		shake = { fromKmh = 130, fullKmh = 320, maxDeg = 0.2, hz = 7 },
		-- The widest the view may get across, degrees. The profiles' FOVs are
		-- vertical, so a wide phone saw far more across than a 16:9 screen
		-- (19.5:9 at 96: 135 against 126). 126 is a 16:9 screen at 96; a
		-- 19.5:9 phone stops at 84 vertical.
		maxHorizontalFov = 126,
		-- Profiles: normal driving, sliding, and two-wheel. All distances in
		-- metres. lateralOffset is toward the lifted side while on two wheels
		-- (so the airborne wheels are in frame), toward the outside of the
		-- slide otherwise. rollFollow tilts the horizon with the car's roll.
		--
		-- Sliding, the camera follows the clips' (ig_vids; the owner,
		-- 2026-11-28, of the first try: "still doesnt seem the same as the
		-- video"). Read off them with the road's vanishing point: in a held
		-- slide their camera looks 0.37 of the slide's angle toward the nose
		-- and the car sits 0.21 of it off centre, the other way, at the same
		-- size, so the road turns in the frame and the car swings out to the
		-- side. Here: it follows from straight behind the car's path
		-- (driftSwing 1) and looks noseLook of the way toward the nose. In a
		-- slide held at 165 km/h (35 degrees): the camera 14 degrees off the
		-- path, the car 21 in the frame and 14 off centre (clip 4 at the same
		-- moment: about 10, 20 to 22 and 15; at 0.8 and 0.26 the car sat only
		-- 8 off centre). (2026-11-27 had it looking straight
		-- down the road, driftSwing 0.85 and no noseLook: the car turned in a
		-- still frame, which the clips never show.) The drift profile sits
		-- where normal does. Hajwala Old keeps the camera it had
		-- (ArcadeFeels).
		profiles = {
			normal = {
				distance = 7.5,
				height = 2.6,
				lookHeight = 0.8,
				lateralOffset = 0,
				-- 0 follow heading, 1 follow velocity. 0.3 again since
				-- 2026-12-05 (the hajwala camera; the weave's 1 and noseLook
				-- 0.4 were its feels' camera, ArcadeFeels at 0356564).
				driftSwing = 0.3,
				-- The look turns this share of the way toward the car's nose
				-- (CameraRig), so the road turns in the frame and the car sits
				-- off centre. 0 since 2026-12-05.
				noseLook = 0,
				-- The view widens with speed: 81 at 100 km/h, 92 at 200, 96 by
				-- 236 (was 0.08 up to 85 at 190; speed-feel, 2026-10-05). A wider
				-- view streams the roadside past faster at the edges.
				baseFov = 70,
				fovPerKmh = 0.11,
				maxFov = 96,
				rollFollow = 0,
			},
			-- Back and up for a slide past driftProfileEnterDeg (the hajwala
			-- camera again since 2026-12-05).
			drift = {
				distance = 8.5,
				height = 3.0,
				lookHeight = 0.8,
				lateralOffset = 0,
				driftSwing = 0.7,
				noseLook = 0,
				baseFov = 74,
				fovPerKmh = 0.1,
				maxFov = 98,
				rollFollow = 0,
			},
			twoWheel = {
				distance = 8.0,
				height = 2.0,
				lookHeight = 1.0,
				lateralOffset = 2.5,
				driftSwing = 0.15,
				noseLook = 0,
				baseFov = 72,
				fovPerKmh = 0.07,
				maxFov = 90,
				rollFollow = 0.35,
			},
		},
		-- Views to drive in, cycled with V or the CAM button (CameraViews;
		-- the owner, 2026-10-10: "create different views for when im driving
		-- the car (at least 5 for testing purposes, feels to far and zoomed out
		-- right now)"). Each one is where the normal profile sits and how wide
		-- it sees, metres and vertical degrees; the drift and two-wheel
		-- profiles keep their own pull-back, swing and tilt, scaled to it
		-- (distance, height and lateralOffset by the view's distance and
		-- height against normal's, the FOVs moved by the view's, the widening
		-- per km/h scaled so each reaches its maxFov at the same speed). FAR
		-- is the normal profile as it is, the camera from before views. The
		-- first is where a session starts: CHASE, with CLOSE and FAR the
		-- other two (the owner, after trying five: "make chase defauly have
		-- close and far be sepperate options"; LOW and HIGH went).
		--
		-- Heights are from the chassis's centre (1.0 m above the road on the
		-- Krown Vik Fleet). Closer in at the old height and aim, the car ran
		-- off the bottom of the screen (CLOSE at 5 m: its tail at 1.35 of the
		-- screen's height), so each view's height and aim were fitted in
		-- Studio on the Krown Vik Fleet, the biggest box (6.5 m with mirrors
		-- and tips), to keep the whole car on screen with the horizon showing.
		-- Parked, top to bottom of the screen: CHASE car 0.41-0.88, horizon
		-- at 0.30; CLOSE 0.34-0.96, 0.26; FAR 0.49-0.83, 0.33. A wider FOV
		-- with speed shrinks the car.
		--
		-- DRIVER is first person from the driver's seat (camera.firstPerson;
		-- the owner, 2026-11-07). Its distance and heights are unused; only
		-- the cars in CarCockpits have it, and V skips it on the rest.
		--
		-- `pivot` (m ahead of the chassis's centre) is the point the camera
		-- follows and looks at, and `pathFollow` takes the profiles' swing
		-- that share of the rest of the way to the car's path (1: the camera
		-- straight behind where the car is going, whatever the nose does).
		-- Both 0: the camera as it always was, on the car's middle. The
		-- HAJWALA views (the owner, 2026-12-05: "make some more car angles
		-- that resemble more the hajwala games where it looks like the front
		-- is moving and back is swinging") follow the front axle down the
		-- path, so in a slide the front stays where it is in the frame and
		-- the back swings out across it. A bigger pivot holds the nose
		-- stiller and swings the back further; a lower pathFollow turns the
		-- camera with the car again.
		views = {
			-- CHASE is the hajwala camera again since 2026-12-05 (the CHASE
			-- view until 2026-11-28), the owner wanting the old feel back.
			-- CLIP, the owner's clips' camera (a fixed place behind the car,
			-- turning late), was removed the same day at the owner's word
			-- ("can u remove the clip camera angle"); it is in git at 016475b.
			{ id = "chase", name = "CHASE", distance = 6.2, height = 1.75, lookHeight = 0.15, baseFov = 66, maxFov = 88, pivot = 0, pathFollow = 0, firstPerson = false },
			-- The front axle, the camera down the path, at CHASE's height.
			{ id = "hajwala", name = "HAJWALA", distance = 6.8, height = 1.9, lookHeight = 0.3, baseFov = 66, maxFov = 88, pivot = 1.4, pathFollow = 1, firstPerson = false },
			-- Lower and nearer, on the bonnet's front: the swing at its
			-- biggest across the frame.
			{ id = "hajwalaLow", name = "HAJWALA LOW", distance = 6.0, height = 1.3, lookHeight = 0.5, baseFov = 70, maxFov = 90, pivot = 2.0, pathFollow = 1, firstPerson = false },
			-- Higher and further back, turning a little with the car: the
			-- swing seen from above, the road ahead in view.
			{ id = "hajwalaHigh", name = "HAJWALA HIGH", distance = 8.0, height = 3.0, lookHeight = 0.2, baseFov = 64, maxFov = 86, pivot = 1.4, pathFollow = 0.8, firstPerson = false },
			-- The CHASE view from 2026-11-28 to 12-05.
			{ id = "chase28", name = "CHASE 28", distance = 4.35, height = 1.35, lookHeight = 1.35, baseFov = 75, maxFov = 75, pivot = 0, pathFollow = 0, firstPerson = false },
			{ id = "close", name = "CLOSE", distance = 5.3, height = 1.35, lookHeight = -0.25, baseFov = 64, maxFov = 84, pivot = 0, pathFollow = 0, firstPerson = false },
			{ id = "far", name = "FAR", distance = 7.5, height = 2.6, lookHeight = 0.8, baseFov = 70, maxFov = 96, pivot = 0, pathFollow = 0, firstPerson = false },
			{ id = "driver", name = "DRIVER", distance = 6.2, height = 1.75, lookHeight = 0.15, baseFov = 66, maxFov = 88, pivot = 0, pathFollow = 0, firstPerson = true },
		},
		-- The DRIVER view (CameraRig; the owner, 2026-11-07: "work on the
		-- first person view for all of them and the steering wheel moving
		-- also in first person"). The eye sits where CarCockpits puts it and
		-- moves rigidly with the car, roll and pitch included: the cabin is
		-- the frame, and a lagging eye showed the dash swimming about.
		firstPerson = {
			-- Vertical degrees, up to maxFov with speed at fovPerKmh. Wider
			-- than the chase views' 66 because the dash and pillars take the
			-- screen's edges; at 74 the roof lining took the top third in the
			-- sedans (Studio, 2026-11-07).
			baseFov = 70,
			fovPerKmh = 0.05,
			maxFov = 82,
			-- The car's own glass while in first person, as a
			-- LocalTransparencyModifier (0 as it is, 1 gone): a tint that
			-- reads as glass from outside is a milky sheet from a few
			-- centimetres away (the Krown Vik's, 2026-11-07). Other players
			-- still see it tinted.
			glassClear = 0.6,
			-- How far the view turns toward the way the car is travelling in
			-- a slide, as a fraction of the slide angle, up to
			-- lookIntoSlideMaxDeg: a driver looks where the car is going, not
			-- out of the windscreen at the verge. 0 keeps it on the bonnet.
			lookIntoSlide = 0.5,
			lookIntoSlideMaxDeg = 40,
			-- How fast the look into the slide follows (1/s).
			lookIntoSlideRate = 6,
			-- Free look (mouse right button, touch drag) turns the head this
			-- far each way, and up and down.
			maxLookYawDeg = 140,
			maxLookPitchDeg = 50,
			-- The speed shake, as a fraction of the chase camera's: the eye
			-- is fixed to the car, which already carries the road.
			shakeScale = 0.4,
			-- How far the steering wheel turns at full lock, each way: picked
			-- in SETTINGS (WHEEL TURN) and kept on the LocalPlayer attribute
			-- WheelTurn. The first is the default: REAL, a road car's turn
			-- (the owner, 2026-11-07, over HALF and QUARTER, which stay as
			-- choices: keep-design-variations). The wheel follows the front
			-- wheels' angle over steering.maxSteerDeg, so it counter-steers
			-- in a slide as the tyres do.
			wheelTurns = {
				{ id = "real", name = "REAL", deg = 450 },
				{ id = "half", name = "HALF", deg = 180 },
				{ id = "quarter", name = "QUARTER", deg = 90 },
			},
			-- Steering wheels turn only on cars this near the camera (m):
			-- from further no one can see one.
			wheelDrawDistanceM = 40,
			-- The driver's arms in first person (client CockpitArms; the
			-- owner, 2026-11-07: "can u try make it so that the characters
			-- arms also show? maybe as an experiment"). The avatar itself sits
			-- 0.1 to 0.4 m ahead of and below the eye (its shoulders would
			-- float in front of the camera), so these are copies of its arms,
			-- in its colours and shirt, drawn for this client only, from
			-- shoulders under the eye to the rim. Switched in SETTINGS (ARMS),
			-- the LocalPlayer attribute FirstPersonArms; on by default.
			arms = {
				-- Each shoulder from the eye, car metres: x out to each side,
				-- y below, z behind (+). An adult's shoulders sit about 0.2 m
				-- either side of the eyes' line and 0.25 m under them.
				shoulderM = { 0.2, -0.26, 0.06 },
				-- Segment lengths, car metres (an adult's: upper arm 0.30,
				-- forearm 0.27, hand to the grip 0.09). Longer arms bend less.
				upperArmM = 0.3,
				forearmM = 0.27,
				handM = 0.09,
				-- The avatar's arm thickness times this: a blocky avatar arm is
				-- thick for the length it is drawn at here (0.8 read chunky
				-- across a turn in the Sonatta).
				thickness = 0.7,
				-- Where each hand holds the rim: degrees each side of the top
				-- (60: ten to two).
				gripDeg = 60,
				-- The hands turn with the wheel up to this far, then let the
				-- rim slide through them. Past every wheel turn (REAL is 450),
				-- so they hold on all the way and cross over (the owner,
				-- 2026-11-07: "make sure the arms follow the wheels all the way
				-- ... even if they cross over"). 60 let the rim slide past ten
				-- to two turning to twelve and four, which kept the arms apart.
				followDeg = 720,
			},
		},
		-- Free look (FreeLook; the owner, 2026-10-10: "allow me to freelook
		-- while driving, resets after i a) on phone let go or b) on pc resets
		-- after a seccond or 2 in the same mouse position"). The camera swings
		-- round the car: all the way round across, minPitchDeg below to
		-- maxPitchDeg above.
		--   Mouse: the right button held, degPerPixel per pixel moved (any
		--   movement looked at first, which made buttons hard to click: the
		--   owner, "think of an alternative"). Let go, it holds
		--   mouseHoldSeconds, then glides home over mouseReturnSeconds.
		--   Touch: a drag away from the controls, degPerScreen per screen
		--   width (and up/down). Lifted, it holds touchHoldSeconds, then
		--   glides home over touchReturnSeconds. It sprang back at once at
		--   first (an ease at 6/s, about 0.5 s, fastest at the start; the
		--   owner: "on mobile have it be a bit less 'eslastic'").
		-- The glide starts and ends slowly (smoothstep), so it never snaps.
		freeLook = {
			degPerPixel = 0.25,
			mouseHoldSeconds = 1.5,
			mouseReturnSeconds = 0.6,
			degPerScreen = 180,
			touchHoldSeconds = 0.5,
			touchReturnSeconds = 0.9,
			minPitchDeg = -10,
			maxPitchDeg = 40,
		},
	},

	-- Speed you can feel (client SpeedFeel; speed-feel, 2026-10-05: the
	-- owner, "overall game driving feels pretty slow ... needs to feel at
	-- least 50% faster if not 2x"). The desert highway is wide and sparse,
	-- so little streams past the camera at any speed; these put something
	-- close by that does. Studio: the LocalPlayer attribute SpeedFeelKmh
	-- forces the speed the effects and the camera read (a parked car framed
	-- at 200 km/h).
	speedFeel = {
		-- Speed lines: faint thin lines in the outer ring of the screen,
		-- pointing at where the car is going and running outward, from
		-- fromKmh, densest at fullKmh. They stand in for the peripheral blur
		-- of real speed. (World-space particle streaks were tried first: seen
		-- end-on from a chase camera they read as smudges on the road.)
		lines = {
			fromKmh = 110, -- 140 to 280 until 2026-12-28 ("feel like 50% faster")
			fullKmh = 230,
			perSecond = 60, -- new lines a second at full (55, then +10%)
			lifetime = { 0.18, 0.3 }, -- seconds
			-- Where they run, as fractions of the screen's half-diagonal from
			-- the point the car is heading for: born at inner..mid, gone by
			-- outer. Never over the car: none within avoidDeg of straight down.
			innerRadius = 0.5,
			midRadius = 0.75,
			outerRadius = 1.1,
			avoidDeg = 35,
			length = { 0.08, 0.2 }, -- fractions of the half-diagonal, longer with speed
			thickness = 3, -- pixels
			-- At their brightest. 0.82 and 2 px were all but invisible in a still
			-- at 220 km/h; 0.7 and 3 px read at the edge of the eye.
			transparency = 0.7,
			color = Color3.fromRGB(255, 244, 230),
		},
		-- A wind roar under the engine, rising from fromKmh.
		wind = {
			soundId = "rbxassetid://116499982163496", -- "loop_wind_05", Creator Store
			fromKmh = 60,
			fullKmh = 280,
			volume = 0.45,
			pitchMin = 0.8,
			pitchMax = 1.25,
		},
	},

	road = {
		lengthM = 2000, -- straight
		widthM = 60,
		thicknessM = 1,
		dashLengthM = 6,
		dashGapM = 6,
		dashWidthM = 0.3,
		curveRadiusM = 400,
		curveSweepDeg = 30,
		curveSegments = 24,
		-- Transition pad: a wider stretch of the straight for left-right swings.
		padStartM = 900, -- distance from the start line
		padLengthM = 400,
		padWidthM = 160, -- total width including the road
		bayLengthM = 40,
		groundTileM = 500,
	},

	spawn = {
		-- Players start on foot and pick a car from the spawn menu. true
		-- parks their car in the bay at join instead, the Phase 0 way.
		autoSpawnOnJoin = false,
		-- Shortest gap between two spawn requests from one player.
		spawnCooldownSeconds = 1.5,
		-- Which CarCatalog car a player gets unless their "CarId" attribute
		-- names another. nil means the catalog's own default.
		carId = nil :: string?,
		-- Show the rig's collision box, ray origins and hubs as translucent
		-- parts over the body. For checking a new car's fit.
		showRig = false,
		spawnHeightM = 0.45, -- above rest height; the car drops and settles on spawn
		-- Leaving a car puts the driver beside the driver's door (ExitSpot):
		-- this much clear space from the car's side, and this far above the
		-- chassis centre so they land on their feet. The owner exited right
		-- under the car (2026-09-27).
		exitGapM = 1.0,
		exitLiftM = 0.5,
		slotStartM = -18, -- first bay slot, lateral; ten slots at the spacing must fit the bay width
		slotSpacingM = 4,
		settleSpeedMps = 0.5, -- a driverless car below this speed...
		settleSeconds = 1, -- ...for this long gets anchored
		fallBelowM = 30, -- a car this far under the road surface is re-parked
		-- A car picked from the menu replaces the old one where it stands (the
		-- owner, 2026-12-11; it went to the bay before): the ground is looked
		-- for this far under the old car, and with none the bay is used.
		swapRayM = 40,
	},

	-- Auto-flip (client AutoFlip, shared AutoFlip). Asked by the owner on
	-- 2026-10-04: "flips the car back over if it capsizes", seamlessly and
	-- naturally. A car you are driving that lies past tiltDeg (on its side or
	-- roof) and has come to rest for settleSeconds rolls back onto its wheels
	-- over its own edge, keeping its heading, in flipSeconds per 90 degrees of
	-- roll. The R reset (back to the road) is unchanged.
	autoFlip = {
		enabled = true,
		-- 75: well past a natl, which balances at 35 and lets go at 62
		-- (twoWheel.targetRollDeg / tipRollDeg), so a held natl never trips it.
		-- Capsized also means no wheel on the ground.
		tiltDeg = 75,
		-- Rolling it back (owner, 2026-10-04: the scripted roll was "to
		-- robotic"; "if i get into a flipped (upside down or flat state) i
		-- can like turn my wheels to reflip back to normal", and not wait).
		-- A capsized car resting on something is rolled by a real torque
		-- about its long axis while you steer: on its side either way rolls it
		-- back up the short way, on its roof (past roofChoiceDeg of roll) the
		-- way you steer picks the side it goes over. It heaves up off its
		-- edge, tips past the balance point and drops onto its springs; let
		-- go and it falls back. Untouched, after settleSeconds at rest it
		-- rolls itself the short way.
		steerDeadzone = 0.15,
		roofChoiceDeg = 135,
		-- It rolls at about this rate (degrees a second).
		rollRateDegPerSec = 120,
		-- How hard it chases that rate (per second; high, so it pushes at
		-- the cap until it is rolling) and the most torque it may use, as a
		-- multiple of what holds the car's weight at half its height off the
		-- edge it pivots on. At 2 it jumped to 115 deg/s within 0.05 s, which
		-- read as a machine (Studio, 2026-10-04); 1.5 and a push that builds
		-- over rollRampSeconds heave it up instead.
		rollGain = 20,
		rollTorqueG = 1.5,
		rollRampSeconds = 0.35,
		-- It lets go once this upright, and gravity and the springs finish.
		releaseTiltDeg = 40,
		-- Only a car lying on something can be rolled, so a tumble through
		-- the air can't be steered: the car's centre within half its
		-- cross-section's diagonal plus this of the ground, slower than
		-- rollMaxSpeedMps. That was 6 m/s, and a car on its roof slid a long
		-- way before it got that slow (owner, 2026-10-04: "make it so that i
		-- can flip back before coming to a complete halt ... right now i have
		-- to wait/slide quite a distance"): 40 lets it be rolled while it
		-- still slides. Rolling itself still waits for it to stop (restSpeedMps).
		groundGapM = 0.5,
		rollMaxSpeedMps = 40,
		-- And a roll only starts once it has stopped falling (m/s down).
		rollMaxFallMps = 1.5,
		-- If rolling itself hasn't got it up in this long (wedged against a
		-- wall, say), the scripted roll below takes over as a last resort.
		giveUpSeconds = 3,
		-- At rest means slower than this, turning slower than this, for this
		-- long: the roll has finished and the car is not about to right itself
		-- or still sliding on its side. Long enough to read as "it's over",
		-- short enough not to feel like waiting.
		restSpeedMps = 2,
		restSpinDegPerSec = 45,
		settleSeconds = 0.8,
		-- The scripted roll (last resort): 0.75 s for a car on its side, 1.5 s
		-- off its roof.
		flipSecondsPer90 = 0.75,
		-- Kept between its lowest corner and the ground while it rolls, so the
		-- edge it pivots on doesn't scrape through; 0 at the start and the landing.
		clearanceM = 0.03,
		-- After a flip it waits this long before it can flip again, so a car
		-- that lands on a slope and tips once more isn't flipped back and forth.
		cooldownSeconds = 2,
		-- Where it would stand up must be clear of walls, pillars and other
		-- cars. These sideways shifts (metres along its right) are tried in
		-- turn; if none is clear it stays down and R resets it.
		clearShiftsM = { 0, 0.5, -0.5, 1, -1, 1.5, -1.5, 2.2, -2.2 },
	},

	-- The physical drive (VehicleSim/Physical.luau): the car on Roblox's own
	-- physics, real wheels on CylindricalConstraints and SpringConstraints,
	-- Roblox's contact friction as the tyre. Branch drive-test, 2026-12-11;
	-- the owner: "work on some more variants that use the roblox inbuilt car
	-- system but tune it for my purposes of hajwala drifting dont put any
	-- limits or anything but just make it really fluid realistic physcis and
	-- nice". Off here; the feels "Physics ..." in ArcadeFeels turn it on and
	-- carry their own numbers. These numbers are the feel Physics Raw: nothing
	-- added to Roblox's wheels. The two things the other feels add are the
	-- caster (casterAlign) and the lock at speed (steerAtSpeedDeg). It reads the car's own drivetrain (torque curve, gears,
	-- brakes), suspension (spring, damper, travel) and body. What each
	-- number does to the drive, measured, is in TUNING.md "physical".
	physical = {
		enabled = false,
		-- The tyres: Roblox's friction coefficient of each axle's wheels
		-- (0..2). It is the sideways and the forward grip in g at once: a
		-- wheel that spins or locks spends it lengthways and has none left
		-- sideways, which is the whole of a power slide and a handbrake
		-- turn. Rear under front = the tail lets go first (drifts); rear over
		-- front = the nose pushes wide.
		frontFriction = 1.0,
		rearFriction = 0.95,
		-- How much the wheel's friction counts against the road's (Roblox
		-- averages the two by weight). 100 makes the wheel decide, so every
		-- surface grips alike; the DevForum's fix for a constraint car that
		-- wanders and goes slippery.
		frictionWeight = 100,
		-- Each wheel, kg. About twice a real one: light wheels on stiff
		-- springs jitter in Roblox's solver (DevForum, same guide).
		wheelMassKg = 40,
		-- The car's own spring and damper (suspension.stiffness, .damping)
		-- times these.
		springScale = 1,
		dampingScale = 1,
		-- The engine's torque (the car's curve and powerScale) times this.
		powerScale = 1,
		-- The foot brake (drivetrain.brakeForce) times this.
		brakeScale = 1,
		-- The lever: Nm holding each rear wheel still. Enough to lock it at
		-- any speed; lower lets the wheel creep round under the lever.
		handbrakeTorqueNm = 6000,
		-- The front wheels' lock and the rack's speed out and back.
		maxSteerDeg = 38,
		-- How far a full push of the wheel turns the fronts at speed: the
		-- full lock up to steerFadeFromKmh, this from steerFadeToKmh. It is
		-- about the angle a held wheel slides the car to (Roblox's friction
		-- pushes all it has at any slip angle). 38 = the full lock at any
		-- speed, which held at 130 km/h span the car every time (measured
		-- 2026-12-11).
		steerAtSpeedDeg = 38,
		steerFadeFromKmh = 30,
		steerFadeToKmh = 120,
		steerSpeedDegPerSec = 320,
		steerReturnDegPerSec = 520,
		-- The caster: how much the front wheels trail toward where the car
		-- is going by themselves, as a real car's do when the hands ease on
		-- the rim (0 none, 1 they point down the road). It is what catches
		-- a slide, and it gives way as the driver turns the wheel. Fades in
		-- between the two speeds so parking is all the driver's.
		casterAlign = 0,
		casterFromMps = 3,
		casterFullMps = 10,
		-- How far the trail may turn the fronts, degrees. At the lock (38)
		-- they trail as a car's do. Past 90 they are a trolley's wheels:
		-- they swivel to face the way the car travels at any angle, so
		-- they never drag sideways and the engine always pulls down the
		-- road (PhysicsModes; measured 2026-12-12: at the lock, a slide past
		-- about 60 degrees has the fronts dragging harder than the rears,
		-- and the car swaps ends and stops).
		casterMaxDeg = 38,
		-- 0: the trail gives way to the hands as they turn (the first three
		-- feels). 1: the hands turn the wheels from wherever the trail has
		-- them, so the lock is counted from the way the car travels.
		casterHands = 0,
		-- Which wheels the engine turns: nil is the car's own
		-- (drivetrain.layout), or "RWD", "FWD", "AWD".
		layout = nil :: string?,
		-- The gearbox waits this long after a shift before the next.
		shiftHoldSeconds = 0.3,
		-- The kit mode (ClipModes kitHajwala; the owner, 2026-12-12, of a
		-- recording of a popular Roblox hajwala game: "analyse it and see
		-- what they are using what base what tweaks what settings etc and
		-- try to replicate it exactly"). That game is the A-Chassis kit, and
		-- these are the things its drive does that ours did not; all are off
		-- at these numbers, so every other mode is as it was.
		-- The kit's automatic reads the car's speed over the ground,
		-- whichever way it points: side-on at 185 km/h it stays in second
		-- (the recording does). false = ours, the road's speed along the
		-- driven wheels, which is near nothing side-on and shifts down.
		shiftOnSpeed = false,
		-- The kit shifts down when the gear below would turn under this many
		-- rpm at the car's speed (its ShiftRPM 7000 less AutoDownThresh 1400
		-- = 5600; the recording's 2-1 at 108 km/h is 5,560). 0 = our rule
		-- (drivetrain.downshiftRpm in the gear the car is in).
		downshiftLowerRpm = 0,
		-- Turbo (the T key): a jump to this speed along the nose, km/h, when
		-- the car is slower than it; 0 = no Turbo. The recording: 85 to
		-- 171 km/h between two frames, and the button's bar full again
		-- 1.8 s later.
		turboKmh = 0,
		turboRechargeSeconds = 1.8,
		-- The kit's steering rack: the wheel is a share of the lock (-1..1)
		-- that moves at steerFracPerSec out and steerReturnFracPerSec back
		-- (its SteerSpeed .05 and ReturnSpeed .1 a tick, at 60 ticks), both
		-- slowed with speed down to steerSpeedMin of themselves by
		-- steerSpeedFadeKmh x (1 - steerSpeedMin), and eased into the last
		-- of the turn (its SteerSmoothing 3). The lock at speed is still
		-- steerAtSpeedDeg above. At 185 km/h a held wheel takes about 0.6 s
		-- to reach its 11 degrees: the recording's car does nothing for
		-- 0.3 s of a press, then goes. 0 = our rack (steerSpeedDegPerSec).
		steerFracPerSec = 0,
		steerReturnFracPerSec = 6,
		steerSpeedFadeKmh = 260,
		steerSpeedMin = 0.6,
		-- The kit's arrows (the Kit Tap modes; the owner, 2026-12-12: "look
		-- at not only the car but also how the left/right steering is being
		-- tapped to see how it actually works"). In the kit a pressed arrow
		-- is the whole ask at once and a released one is none: the rack
		-- above is the only ramp. Ours ramp the ask first (input
		-- keyboardSteerRampPerSec 4 a second, the phone's buttons 4.5), so
		-- one of the recording's 0.1 s taps reached the rack as 0.4 of an
		-- arrow. On, the keys and the phone's arrows reach the rack as
		-- pressed (Input.rawArrows; a stick is unchanged). Only with
		-- steerFracPerSec on: our own rack has no ramp of its own to tap
		-- against.
		rawArrows = false,
		-- The kit's counter-steer (its CSEnabled, on in the stock tune; part
		-- of the kit rack, so only with steerFracPerSec on): with the hands
		-- off the wheel (under counterSteerHands of it) and the car over
		-- counterSteerFromKmh, the rack turns into the slide by the share of
		-- the car's speed that is sideways, times this (1 = the full lock
		-- at a side-on slide; 0 = none). A front-driver with a loose tail
		-- swaps ends by itself without it: measured here with it off, the
		-- car was backwards 1.3 s after the Turbo with no one steering, and
		-- the recording's car runs straight hands-off.
		counterSteerAmt = 0,
		counterSteerHands = 0.1,
		counterSteerFromKmh = 10,
		-- The kit variations (ClipModes kitHold, kitGlide, kitSpin; the
		-- owner, 2026-12-12, of the kit mode: "closer but still not great,
		-- stick with the a chasis but create some more unique non biased
		-- modes for this type of hajwala gameplay. make it as satisfying
		-- and rewarding as possible"). Measured on the kit mode: a wheel
		-- held 1.6 s at 185 km/h span the car round for good (425 degrees
		-- in 5 s), because the kit's rule above reads the sideways share of
		-- the speed, which fades again past side-on, and only with the
		-- hands off.
		-- Over 0, the counter-steer reads the slide's angle instead: the
		-- full counterSteerAmt at this many degrees and at every angle past
		-- it, backwards included, so it catches a car that has gone round.
		-- With counterSteerHands over 1 it works under a held wheel too,
		-- and then a held wheel settles the slide where the two cancel:
		-- counterSteerAngleDeg / counterSteerAmt degrees.
		counterSteerAngleDeg = 0,
		-- It reads the angle the slide will have this many seconds on, so it
		-- lets go before the car is straight. 0 = it throws the car across
		-- and back, wider each time (measured: 34, then 74 degrees); more =
		-- the swing stops sooner.
		counterSteerLeadSeconds = 0,
		-- Over 0, it also counts on stopping a swing at this many degrees a
		-- second each second, and so starts to stop it that far ahead (the
		-- swing's speed squared over twice this). Measured without it: a
		-- throw from 75 degrees one way to the other went through at 200
		-- degrees a second and ran on to 120, past side-on, where the front
		-- wheels roll backwards and have little to pull with. Lower = it
		-- brakes a swing earlier, so swings are slower and never run past.
		counterSteerStopDegPerSec2 = 0,
		-- Over 0 (with counterSteerAngleDeg), the driver's wheel asks for a
		-- slide angle and the rack steers for it: a held wheel is this many
		-- degrees of slide, a released one is straight, and the rack is at
		-- its full lock while the car is counterSteerAngleDeg or more from
		-- what is asked. 0 = the wheel turns the front wheels, as in the
		-- kit, and the counter-steer only adds to it.
		counterSteerHoldDeg = 0,
		-- How much of the car's mass stays spread over the body's box; the
		-- rest sits in a block at the centre of mass. -1 = the rig's own
		-- (body.shellMassFraction, 0.35 on the Kamri). The kit's bodies are
		-- massless with all the weight in one block, and the recording's
		-- car pivots like it: 0 to 200 degrees a second in a quarter of a
		-- second at 185 km/h, which a car with its mass spread along its
		-- length cannot do on any tyre. Lower = quicker to start and stop
		-- turning. Set on the driver's own copy of the car while the mode
		-- is on, and put back after.
		shellMassShare = -1,
		-- A wheel whose tread runs this many m/s off the road's speed is
		-- spinning: it smokes and marks. Display only.
		spinSlipMps = 3,
		-- The slide damper, Nm per rad/s (0 = none, as in the first three
		-- feels). The owner, 2026-12-12, of those three: "nah none of these
		-- really hit ... needs to be way faster way looser at the back FWD
		-- mimiking real hajwala ... make some completely fresh modes". Their
		-- trouble, measured: Roblox's friction pushes all it has at any
		-- angle, so nothing slows a swinging tail and every held wheel was a
		-- spin. This is the one thing the fresh modes (PhysicsModes) add to
		-- Roblox's wheels: a torque against the nose turning relative to the
		-- way the car travels. It aims at no angle and holds none; it makes
		-- the wheel set how fast the tail swings. Raise it for a slower,
		-- heavier swing that stops sooner; lower it for a whip.
		yawDampNms = 0,
		-- The damper with the wheel let go, Nm per rad/s (0 = yawDampNms at
		-- all times); between the two by how far the wheel is turned.
		-- Measured on the Kamri at 112 km/h with 5,000 at all times: a
		-- half-second hold swung to 59 degrees and wagged back through 33
		-- the other way and 30 again; 10,000 at all times came back with 3
		-- over but swung to 34. Light under the hands and firm off them
		-- gives the quick swing and the clean return together.
		yawDampFreeNms = 0,
		-- It fades in between these speeds, m/s, so parking and town turns
		-- are Roblox's alone.
		yawDampFromMps = 3,
		yawDampFullMps = 10,
		-- Seconds the direction of travel is smoothed over before it is
		-- taken from the nose's turn (one frame's reading is noisy).
		yawDampPathSeconds = 0.1,
		-- Natl on these wheels (VehicleSim.physicalStep; 2026-12-15): the
		-- most a steer away from the lifted side may ask of the car, in g
		-- of sideways pull at the speed it is doing. Roblox's friction
		-- turns the car as hard as the wheels point, and a turn away from
		-- the lean throws the car over: at twoWheel's own steerScale and
		-- steerAwayScale (6.6 degrees of Takhmees' 44) a held arrow at 140
		-- km/h yawed it 88 deg/s and laid it on its side, where the tyre
		-- drive's car yaws 9 deg/s on the same input and peaks at 62
		-- degrees. Leaned 35 degrees the car is 0.38 g from its balance
		-- point, so this stays under that. Higher = turns away harder and
		-- nearer to going over.
		natlAwayG = 0.2,
		-- And how hard the nose is held up there with the arrows let go,
		-- Nm per deg/s, in place of twoWheel.yawDamping (250; an arrow
		-- held blends back to that, so the car still turns for it). On
		-- Takhmees' 0.41 tyres at 250 a lift onto the left wheels swung the
		-- nose 20 to 34 degrees left about 2.5 s in and the car came down
		-- (the right side held within 3); at 1,000 both sides hold within
		-- 3 degrees, and held at 1,000 under an arrow too the car did not
		-- turn for it (9 to 13 deg/s). Higher = straighter hands off.
		natlYawDampFree = 1000,
	},

	-- Drift feedback on the client: tire smoke, skid marks, and wheel models
	-- that spin up when driven loose or stop when locked. Purely visual; the
	-- physics never reads any of this.
	effects = {
		enabled = true,
		-- Below this speed there are no skid marks and no screech (smoke has
		-- its own rules below: a burnout smokes standing still).
		smokeMinSpeedMps = 3,
		-- White tyre smoke (client TireSmoke, shared TireHeat; owner,
		-- 2026-10-04: "create white tiresmoke while drifting", then "a fully
		-- comprehensive tire smoke system" that fades in and out "at
		-- appropriate times (i.e. drifting, starting stopping etc.)"). It was a
		-- faint grey (215 to 170, 0.55 see-through), driven by rear slip
		-- angle, only on your own car, and its sizes were passed to Roblox as
		-- studs, so the "1.6 m" puff was 0.45 m.
		--
		-- Real smoke is the tread vaporising once sliding has heated it, so
		-- each wheel has a heat: it rises with how fast the contact patch
		-- slides over the road (sideways in a drift, spinning in a burnout,
		-- dragged in a lock-up), cools when it grips, and the smoke follows
		-- the heat. All four wheels; everyone sees every car's smoke.
		tireHeat = {
			-- What a gripping tyre takes up without its tread sliding: a few
			-- degrees of slip angle, a few percent of spin or lock. Only the
			-- motion beyond it is sliding. Without it, plain cornering at 40
			-- km/h (fronts at 7 degrees, measured) slid 1.35 m/s and fast
			-- grippy corners would have smoked.
			gripSlipDeg = 8,
			gripSlipRatio = 0.12,
			-- Share of a front tyre's sideways slide that heats it. Owner,
			-- 2026-10-04: "tone it down a bit" (0.4: then the fronts smoked
			-- only when truly sideways), then "the front wheels have no tire
			-- smoke, make it more like it was before", with the front on the
			-- camera's side smoking: back to 1. In a drift the chase camera
			-- looks at the outside of the turn, and the outside front carries
			-- the weight, so it is the one that smokes (the far one less, and
			-- the body hides it). Sideways only: a front lock-up under braking
			-- (all along the tyre) smokes in full whatever this is.
			frontSideShare = 1,
			-- The two fronts take each other's load share (TireHeat.loadShares),
			-- so their smoke is the other way round: the front that would
			-- smoke hardest (the loaded outside one) smokes least, and the
			-- light inside one most. Owner, 2026-10-04: "the way the front 2
			-- tires smoke works, reverse it". false puts it back.
			frontLoadSwap = true,
			-- Slide speed (m/s, beyond the grip's share) where the tread
			-- starts heating, and where it heats flat out. 9: a committed
			-- drift at 60 km/h slides the rears about 7-9 m/s sideways past
			-- grip; a burnout's tread runs past it.
			slideStartMps = 1.5,
			slideFullMps = 8,
			-- Heating and cooling (per second). With these a full slide
			-- starts smoking after about 0.15 s and is at full smoke after
			-- about 0.7 s; once it grips, the wisps die away over about 1 s.
			-- Faster heating = smoke snaps on; slower cooling = longer tails.
			heatPerSec = 2.2,
			coolPerSec = 1.3,
			smokeHeat = 0.3, -- heat (0..1) where smoke starts
			wisp = 0.18, -- share of smoke a hot tyre keeps giving off once it grips again
		},
		-- How it looks (owner, 2026-10-04, second pass: "not bad but could
		-- definately be a lot better, more accurate and realistic"). The first
		-- pass drew Roblox's built-in smoke_main.dds: a 128 px grey blob that
		-- is never more than a third opaque, so however it was tinted it read
		-- as a soft grey ball. This is Roblox's own realistic smoke texture
		-- (from their volcano VFX tutorial): wispy, turbulent, near white. If
		-- it ever fails to load the built-in one stands in.
		smokeTexture = "rbxassetid://16830673704",
		smokeTextureFallback = "rbxasset://textures/particles/smoke_main.dds",
		smokeColor = Color3.fromRGB(255, 255, 255), -- at the tyre
		smokeColorEnd = Color3.fromRGB(232, 234, 238), -- as it thins out, a touch of blue-grey
		-- How much the scene's light tints it, and how much it glows by itself.
		-- Golden hour greys smoke that takes the scene's light fully (0.55
		-- influence with no glow read as fog in Studio, 2026-10-04).
		smokeLightInfluence = 0.25,
		smokeLightEmission = 0.12,
		-- The texture is a light warm grey at its brightest, and lit from
		-- behind at sunset the cloud read grey; 1.5 brings it back to white
		-- (Studio, 2026-10-04). Smoke only; dust keeps its ground colour.
		smokeBrightness = 1.5,
		-- Road smoke, from the tyre outward (drift footage; racing-sim smoke
		-- threads: it "doesn't have much velocity", "just hangs in the air,
		-- slowly ascending and dissolving"):
		--   trail: the fresh smoke, born where the tyre touches the road and
		--     left lying along its track;
		--   wisp: the trail's light twin, filling the stretches the trail
		--     leaves when the level is low;
		--   billow: the softer cloud it spreads into, rising slowly;
		--   haze: a faint bank left hanging for a few seconds on the breeze.
		-- Owner, 2026-10-04 (third pass): on the road it was "patchy", it
		-- "bursts clouds and doesn't follow the wheels", and "a bit too much
		-- ... smoke and opacity". It was thrown up to 6 m/s off the tread,
		-- emitted at a fixed rate a second with the rate swelling and dipping
		-- by 0.6 (so at 70 km/h puffs landed 1-2 m apart, in bunches), and
		-- born at the wheel's rest height whatever the springs were doing. Now
		-- each layer is laid by distance (shared TireHeat.puffRate: one puff
		-- every 1 / perMetre metres the tyre travels, never fewer than
		-- perSecond, for a burnout), born at the live contact patch and barely
		-- thrown, and thinner throughout.
		-- Per layer: `perMetre` and `perSecond` at full smoke, times the
		-- smoke level to `power` (2: only a real slide billows); `sizeM` at
		-- birth, a quarter of the way through and at the end (it spreads
		-- fastest at first); `transparency` at birth and halfway (clear at the
		-- end), reached `fadeIn` of the way through its life; `throw` the share of the tread's slide velocity it leaves with,
		-- up to `maxSpeedMps`; `drag` how many times a second it loses half
		-- its speed (Roblox's Drag); `riseMps` the speed it settles into
		-- climbing; `inherit` the share of the car's own velocity it keeps;
		-- `squash` at birth, a third of the way and at the end (Roblox's
		-- Squash: below 0 is wider than tall). A puff is a flat card facing
		-- the camera, and a round one low over the road cuts into it in a
		-- hard line; flattened, the cloud spreads along the road like real
		-- smoke settling, and the line all but goes (Studio, 2026-10-04).
		--
		-- The cost is the screen area the puffs cover, not their number: the
		-- second pass's first sizes (up to 5 and 8.5 m) took four tyres at full
		-- round a parked car from a 16.6 to a 38.4 ms median frame on the Mac.
		-- Owner, 2026-12-11 (branch light-polish-temp): "increase tire smoke
		-- size a bit and enhance smoothness/continuity overall". Every layer
		-- is about 15% bigger at the end of its life (trail 1.7 to 2 m, wisp
		-- 1.1 to 1.3, billow 3.2 to 3.7, haze 4.5 to 5.2). For continuity the
		-- trail and its wisps are born bigger (0.35 to 0.5 m, 0.25 to 0.36),
		-- laid closer (3 to 3.5 a metre: one every 0.29 m) and seen a little
		-- later (fadeIn 0.06 to 0.1, when a trail puff is already about 0.75 m
		-- across): Emit lays a whole frame's puffs at one point, so at 30
		-- frames a second and 90 km/h they land 0.83 m apart, and at 0.35 m
		-- the stream by the tyre showed as beads. The level also eases slower
		-- (smokeAttackSeconds 0.1 to 0.14, smokeReleaseSeconds 0.3 to 0.45),
		-- so smoke swells and thins instead of switching. Cost: puff area is
		-- up about a third; watch the frame time on a phone.
		-- smokeZOffsetM stays 0.15 with the bigger puffs (the owner, same day:
		-- "make sure the smoke does not go through the car for the wheel
		-- behind this was an issue we had a while ago dont repeat"): the pull
		-- toward the camera is what drew a far wheel's smoke over the body,
		-- not the puff's size. Checked parked, chase view, smoke let out of
		-- both fronts by hand: it shows round the car's outline only.
		smokeLayers = {
			trail = {
				perMetre = 3.5,
				perSecond = 14,
				power = 1,
				lifetime = { 0.9, 1.4 },
				sizeM = { 0.5, 1.1, 2 },
				transparency = { 0.45, 0.72 },
				fadeIn = 0.1,
				throw = 0.12,
				maxSpeedMps = 1.5,
				spreadDeg = 20,
				drag = 3,
				riseMps = 0.25,
				inherit = 0,
				rotSpeedDeg = 30,
				squash = { 0, -0.2, -0.2 },
			},
			-- The trail's light twin: let out at its own rate times (1 - level),
			-- so with the trail's (times level) every stretch of road gets a
			-- puff, full or light, whatever the level. A fading slide thins
			-- to wisps instead of breaking into dots (owner, 2026-10-04: "make
			-- sure it is continuous also").
			wisp = {
				perMetre = 3.5,
				perSecond = 14,
				power = 1,
				lifetime = { 0.6, 1 },
				sizeM = { 0.36, 0.72, 1.3 },
				transparency = { 0.75, 0.88 },
				fadeIn = 0.1,
				throw = 0.12,
				maxSpeedMps = 1.5,
				spreadDeg = 20,
				drag = 3,
				riseMps = 0.25,
				inherit = 0,
				rotSpeedDeg = 30,
				squash = { 0, -0.2, -0.2 },
			},
			billow = {
				perMetre = 1,
				perSecond = 5,
				power = 2,
				lifetime = { 2, 3 },
				sizeM = { 0.7, 2.1, 3.7 },
				transparency = { 0.6, 0.82 },
				-- Seen only once it has grown into the trail, so the cloud
				-- never shows as separate small balls.
				fadeIn = 0.18,
				throw = 0.1,
				maxSpeedMps = 1,
				spreadDeg = 40,
				drag = 1.5,
				riseMps = 0.4,
				inherit = 0,
				rotSpeedDeg = 12,
				squash = { 0, -0.4, -0.25 },
			},
			haze = {
				perMetre = 0.08,
				perSecond = 0.5,
				power = 2,
				lifetime = { 4, 6 },
				sizeM = { 2.3, 4, 5.2 },
				transparency = { 0.88, 0.93 },
				fadeIn = 0.2,
				throw = 0.03,
				maxSpeedMps = 0.4,
				spreadDeg = 180,
				drag = 0.6,
				riseMps = 0.25,
				inherit = 0,
				rotSpeedDeg = 5,
				squash = { -0.2, -0.35, -0.5 },
			},
		},
		-- How much of its smoke each axle lets out (TireHeat.axleShare): the
		-- wheel's level times this, never over full. The owner, 2026-12-11:
		-- "it should be more from the back wheels and reduced from the front
		-- smoke". 1 and 1 is the heat model untouched. Fronts at half still
		-- smoke whenever they did (a front-drive burnout, a lock-up, the
		-- scrub in a drift), only thinner; rears at 1.4 reach full smoke at
		-- about 70% of the slide that took, so a light slide already trails.
		smokeAxleGain = { front = 0.5, rear = 1.4 },
		-- Below this level the wisps thin out as well (TireHeat.streamShares),
		-- so a stream that is dying ends gently instead of stopping dead.
		smokeWispTaper = 0.15,
		-- Travel counted for laying smoke stops here (m/s), so a very fast
		-- slide doesn't pour out puffs without end.
		smokeTravelCapMps = 30,
		-- Fresh smoke rolls up off the road at this angle, not skimming it.
		smokePitchDeg = 10,
		-- The level the puffs are laid at eases toward the heat model's over
		-- these times (up, down), so a tyre whose load or slip flickers over
		-- a bump doesn't stutter puffs out in bursts.
		smokeAttackSeconds = 0.14,
		smokeReleaseSeconds = 0.45,
		-- The breeze the smoke drifts on, m/s along world X and Z. North is
		-- -Z (the sunset is on the left of a car heading down -Z, so west is
		-- -X); Riyadh's prevailing shamal comes from the north-north-west, so
		-- this blows it gently south-south-east. Smoke only: the world's
		-- GlobalWind (sky clouds) is untouched.
		smokeWindMps = { 0.4, 1.0 },
		-- Each puff is drawn this far toward the camera. It was 0.84 m, to keep
		-- big low puffs from cutting into the road in a hard line, but that
		-- also drew smoke up to 0.84 m behind the car's body in front of it:
		-- a far front wheel's smoke showed through the bonnet and wing while
		-- turning (owner, 2026-10-04: smoke "should only come from the wheels
		-- that are visable to me", the far one's "should not be visable
		-- through the car"). At 0.15 the body hides what is behind it, and
		-- the flattened, slowly rising puffs no longer cut the road (Studio,
		-- four tyres at full, chase view). Dust keeps its own 0.84.
		smokeZOffsetM = 0.15,
		-- Which road smoke our own cars lay. The owner, 2026-12-15: "make the
		-- tiresmoke for my other 2 modes be more like the hajwala mode".
		--   "kit": the A-Chassis kit car's own smoke, read off it in Play that
		--     day (`smokeKit`): one big soft white cloud from each rear tyre,
		--     standing where it was left for seconds.
		--   "layers": our own four layers above (trail, wisp, billow, haze),
		--     as it was. Sand and dirt dust is ours either way.
		--   "blend": both. Our four layers as they were, and behind them the
		--     kit's big cloud drawn our way (`smokeBlend`). The owner,
		--     2026-12-15, of "kit" after it was made bigger and given a
		--     drift: "still not great and doesnt look natural try to combine
		--     old with new".
		--   "one": one cloud a tyre, nothing laid over anything. The owner,
		--     2026-12-15, of "blend": "no dont overlap them just improve it
		--     using parts from each. the effect from the a chasis one". So
		--     the kit's effect (what the cloud does: `smokeKit`'s growth to
		--     14 studs, its 1 to 5 s life, hanging where it was left, the
		--     amount by how hard the tyre slides) in our look (`smokeOne`).
		smokeStyle = "one",
		-- "one"'s parts from ours: the wispy texture, the colours and the
		-- light (smokeTexture, smokeColor, smokeLight*, smokeBrightness), on
		-- all four tyres (the fronts at `smokeKit.frontShare`). `cloudClear`:
		-- how clear a puff is at birth (the kit's own: 0.8). `riseStuds`: a
		-- slow climb (studs/s2), as our smoke has; no drift any way. On sand
		-- the kit's sand cloud alone, as the kit lays it (by speed, from all
		-- four tyres), in the colour of the ground under the tyre as our
		-- dust is; `sandClear` at birth (the kit: 0.3; our dust is thinner).
		-- `amount`: the share of the kit's rate "one" lays, road and sand
		-- alike (the owner, 2026-12-15: "turn the overall volume of smoke
		-- down a bit more"; it was 1: 100 a second from a rear tyre at full,
		-- now 70).
		smokeOne = {
			amount = 0.7,
			cloudClear = 0.8,
			riseStuds = 1,
			sandClear = 0.45,
		},
		-- The kit's cloud as "blend" lays it. Its size, life and hanging in
		-- place are `smokeKit`'s; from ours it takes the wispy texture, the
		-- colours and the light (smokeTexture, smokeColor, smokeLight*,
		-- smokeBrightness: the kit's round grey puff lit wholly by the sunset
		-- is what read as unnatural, my reading). `cloudShare`: its share of
		-- `smokeKit.rate`, since our trail is already there. `cloudClear`:
		-- how clear a puff is at birth. `riseStuds`: it climbs at this
		-- studs/s2 in place of drifting any way. On sand our own dust stays
		-- and the kit's sand cloud is added at `sandShare` of its rate,
		-- `sandClear` at birth, by our dust level alone (a sliding or
		-- spinning tyre; not by speed alone as "kit" does).
		smokeBlend = {
			cloudShare = 0.3,
			cloudClear = 0.88,
			riseStuds = 1.5,
			sandShare = 0.35,
			sandClear = 0.6,
		},
		-- The kit's Smoke_road emitter as its script makes it: Roblox's
		-- built-in smoke puff, 0.87 studs at birth to 10 at the end, living 1
		-- to 5 s, each one four fifths clear (0.8), no speed of its own (it
		-- keeps the car's and loses it to `drag`), lit wholly by the scene.
		-- The kit gives 100 a second from a tyre well into a slide and none
		-- short of it (measured: none at a 30 degree slide, 100 from about
		-- 60); ours goes by our smoke level: `rate` at full, times the level
		-- to `power`.
		-- The owner, 2026-12-15, of that as it was copied: "make it more
		-- bigger kind of and diffused", "the front wheels can have smoke but
		-- just left" (read as less), "aim to replicate the sand tire smoke
		-- effect also". So, away from the kit's own numbers:
		--   `sizeScale` 1.4 on the kit's sizes (1.2 studs at birth to 14);
		--   `transparency` starts at 0.86 (the kit: 0.8): thinner, so the
		--     bigger cloud is not a thicker one;
		--   `speedStuds` and `spreadDeg`: each puff drifts off any way at up
		--     to this speed, so the cloud spreads and is not a string of
		--     balls (the kit: none);
		--   `frontShare`: the front tyres' share of `rate` (the kit car's
		--     fronts give none on the road, KitTune.frontRoadSmoke; `rearOnly`
		--     was this at 0).
		-- `sand`: the kit's Smoke_sand, read off it in Play the same day, in
		-- place of our dust on sand and dirt: the same puff in the kit's sand
		-- colour, 1.13 studs to 10, only three tenths clear at birth (so far
		-- thicker than the road's), from all four tyres. The kit gives 100 a
		-- second from a driven tyre as soon as it pulls, and from every tyre
		-- above about 55 km/h just driving straight (measured: the rears
		-- start between 48 and 59). Ours: full from `fullKmh`, none under
		-- `fromKmh`, or our own dust level (a spinning or sliding tyre) if
		-- that is more.
		smokeKit = {
			rate = 100,
			power = 1,
			frontShare = 0.35,
			sizeScale = 1.4,
			speedStuds = { 0, 3 },
			spreadDeg = 180,
			texture = "rbxasset://textures/particles/smoke_main.dds",
			lifetime = { 1, 5 },
			sizeStuds = { { 0, 0.87 }, { 0.2, 4.93 }, { 0.52, 8 }, { 1, 10 } },
			transparency = { { 0, 0.86 }, { 0.95, 1 }, { 1, 1 } },
			color = Color3.fromRGB(255, 255, 255),
			drag = 3,
			rotSpeed = 10,
			lightInfluence = 1,
			lightEmission = 0,
			inherit = 1,
			sand = {
				rate = 100,
				fromKmh = 10,
				fullKmh = 55,
				sizeScale = 1,
				sizeStuds = { { 0, 1.13 }, { 0.12, 3.75 }, { 0.52, 7.5 }, { 1, 10 } },
				transparency = { { 0, 0.3 }, { 0.95, 1 }, { 1, 1 } },
				color = Color3.fromRGB(207, 203, 167),
				rotSpeed = 1,
			},
		},
		-- Off the road: a tyre on sand or dirt doesn't smoke (it never grips
		-- hard enough to cook its tread), it throws the ground up as dust, at
		-- once, the colour of what it is on (a little paler: fine dust in the
		-- air). `amount` is when (shared TireHeat.dust): sliding from
		-- slideStartMps, full at slideFullMps; rolling fast lifts a thin trail
		-- too (up to rollMax at rollFullMps). It eases in over attackSeconds
		-- and settles over releaseSeconds. The ground under each tyre is
		-- checked by a ray, a few times a second.
		dust = {
			amount = {
				slideStartMps = 1,
				slideFullMps = 6,
				rollStartMps = 8,
				rollFullMps = 30,
				rollMax = 0.3,
			},
			attackSeconds = 0.08,
			releaseSeconds = 0.4,
			materials = {
				Enum.Material.Sand,
				Enum.Material.Ground,
				Enum.Material.Grass,
				Enum.Material.LeafyGrass,
				Enum.Material.Mud,
				Enum.Material.Snow,
				Enum.Material.Salt,
			},
			lighten = 0.3, -- share of the way from the ground's colour to white
			-- Its own look, copied from the smoke's when the owner signed it
			-- off (2026-10-04: on sand "it is perfect so preserve the way it
			-- works on sand exactly as is"), so tuning the road smoke never
			-- moves it: texture, light (influence, glow, brightness), how far
			-- toward the camera it is drawn, the breeze, the angle it is
			-- thrown up at, and its rate puffing by up to `pulse` about
			-- `pulseHz` times a second.
			texture = "rbxassetid://16830673704",
			lightInfluence = 0.25,
			lightEmission = 0.12,
			brightness = 1,
			zOffsetM = 0.84,
			windMps = { 0.4, 1.0 },
			pitchDeg = 15,
			pulse = 0.6,
			pulseHz = 1.8,
			layer = {
				rate = 28,
				power = 1,
				lifetime = { 1, 2 },
				sizeM = { 0.4, 1.6, 3.2 },
				transparency = { 0.3, 0.6 },
				throw = 0.55,
				maxSpeedMps = 7,
				spreadDeg = 35,
				drag = 2.2,
				riseMps = 0.1, -- fine dust barely climbs; it hangs and drifts
				inherit = 0,
				rotSpeedDeg = 20,
				squash = { 0, -0.3, -0.3 },
			},
		},
		-- The driver's client sends its four smoke levels to the server at
		-- most this often, and only when they change; the server puts them on
		-- the car for everyone (CarControls, TireSmoke attribute).
		smokeRelayHz = 10,
		-- Other players' cars smoke within this distance of the camera.
		remoteSmokeMaxM = 150,
		-- Smoke is the costliest effect on a phone (overdraw). Below this
		-- graphics quality level (1-10) the rates are scaled down by
		-- lowQualitySmokeScale.
		lowQualityLevel = 4,
		lowQualitySmokeScale = 0.5,
		skidSlipDeg = 9, -- lay rubber above this slip angle, or whenever the wheel is saturated
		skidLifetime = 8, -- seconds a mark stays on the road
		skidTransparency = 0.45,
		wheelSpinUpRate = 6, -- 1/s, how quickly a spinning wheel model winds up to engine speed
		-- Audio. Free Creator Store loops, checked to load and play in this
		-- place: the screech is zdjack's "skid_loop_01" (4842084452, 1.7 s)
		-- and follows rear slip. Empty ids play nothing.
		screechSoundId = "rbxassetid://4842084452",
		-- Mellowed a lot at the owner's request (2026-09-22, "remove the
		-- screechy tire noise or mellow it out a lot more"): a third of the
		-- old 0.6 volume, pitched down (was 0.9 to 1.3), highs cut, and it
		-- starts at 18 degrees of rear slip instead of smoke's 10, so a
		-- brisk corner is quiet and only a real slide is heard. Wheelspin
		-- alone holds it at screechSpinLevel (was 0.7).
		screechMaxVolume = 0.2,
		screechSlipStartDeg = 18,
		screechSlipFullDeg = 45,
		screechSpinLevel = 0.3,
		screechMinPitch = 0.8,
		screechMaxPitch = 0.95,
		screechEq = { 0, -3, -12 }, -- dB low, mid, high
		-- The engine: four layers crossfaded by rpm and throttle (client
		-- EngineAudio). Idle fades out just above idle rpm; low load hands
		-- to high load across loadBlendStartRpm..EndRpm; off throttle the
		-- two load layers hand to overrun. Each layer plays at
		-- (rpm / refRpm) ^ pitchExponent, so a real recorded loop wants its
		-- recorded rpm as refRpm and an exponent of 1.
		--
		-- The owner picked the SR20 set (2026-09-23): RedfieldBSAA's free
		-- "240sx" loops, a petrol four-cylinder recorded on and off throttle
		-- at fixed rpms, each checked to load in this place. refRpm is the
		-- rpm in each file's name. Other sets considered are listed on the
		-- engine-loops page; any of them swaps in by id and refRpm alone.
		-- Before this, all four layers were one free loop told apart by EQ
		-- ("Car-Engine-Loop", 80317022777602) at exponent 0.55. Layers that
		-- share an id still share one Sound and blend its EQ.
		engineAudio = {
			masterVolume = 0.5, -- the old single loop peaked at 0.5
			pitchExponent = 1, -- 1 = pitch exactly proportional to rpm
			idleFadeRpm = 700, -- idle is gone this far above idleRpm
			loadBlendStartRpm = 2500, -- low load starts handing to high load
			loadBlendEndRpm = 5000, -- and is gone by here
			gainSmoothSeconds = 0.05, -- de-click only; longer lags throttle
			-- The throttle the layers hear. Pressing blends to the on-load
			-- layers over loadAttackSeconds; lifting hands to overrun over
			-- loadReleaseSeconds, so the engine tapers off instead of
			-- dropping to half volume in one frame (measured before: 0.50 to
			-- 0.24 inside 50 ms; the owner, 2026-09-23: "the engine doesn't
			-- just go mute immediately, there is a taper"). Pops, punch and
			-- blips still read the pedal itself.
			loadAttackSeconds = 0.08,
			loadReleaseSeconds = 0.4,
			-- volume is relative to masterVolume; eq is dB {low, mid, high}.
			layers = {
				idle = { soundId = "rbxassetid://18964098649", refRpm = 1000, volume = 0.45, eq = { 0, 0, 0 } },
				lowLoad = { soundId = "rbxassetid://18964097758", refRpm = 2000, volume = 0.8, eq = { 0, 0, 0 } },
				highLoad = { soundId = "rbxassetid://18964096622", refRpm = 5000, volume = 1, eq = { 0, 0, 0 } },
				overrun = { soundId = "rbxassetid://18964097591", refRpm = 4000, volume = 0.5, eq = { 0, 0, 0 } },
			},
			-- One-shot events on top of the layers, each set off by the sim's
			-- own gear, rpm and throttle (the owner picked these four,
			-- 2026-09-22). Multipliers apply to every layer at once.
			--
			-- Upshift: the engine drops to shiftDipGain for shiftDipSeconds,
			-- the torque cut you hear on a real automatic. shiftSoundId adds
			-- a mechanical thunk; empty for now, the store had nothing that
			-- was not a metal crash.
			shiftDipGain = 0.55,
			shiftDipSeconds = 0.12,
			shiftSoundId = "",
			shiftSoundVolume = 0.4,
			-- Downshift off throttle: a rev-match blip, pitch up by blipPitch
			-- (a fraction) over blipRiseSeconds, back down over
			-- blipFallSeconds, a little louder while it lasts.
			blipPitch = 0.15,
			blipRiseSeconds = 0.05,
			blipFallSeconds = 0.3,
			-- Overrun crackle: lifting from above crackleLiftFrom throttle
			-- while over crackleMinKmh and crackleMinRpm fires a burst of
			-- exhaust pops. The owner (2026-09-22): only when going fast and
			-- letting off; the stray pops while coasting and braking are gone.
			-- (Single pops on hard upshifts and the limiter exist below, off
			-- by default under this ruling.) How the burst comes, sounds and
			-- looks is the exhaust style's (ExhaustStyles, 2026-10-04: the
			-- owner asked for "way cooler" flames and audio "like the
			-- sputter"); the garage round 2 pop and its 1-3 pops in 0.5 s
			-- are the Classic style. A lift from higher revs pops more: the
			-- burst's size is crackleRevFloor at crackleMinRpm, rising to all
			-- of it at the redline (ExhaustStyles.revFactor).
			crackleMinRpm = 4000,
			crackleMinKmh = 80,
			crackleLiftFrom = 0.6,
			crackleRevFloor = 0.6,
			-- The drift flutter: a lift with the car at least this far
			-- sideways and this fast fires the exhaust style's flutter instead
			-- of its burst (ExhaustStyles), at any revs, so feathering
			-- mid-drift flutters the flames while the drift carries on
			-- (drift.featherSeconds). The owner, 2026-10-05: "kick off the
			-- exhaust during a drift where the flames would also flutter".
			driftFlutterFromDeg = 12,
			driftFlutterMinKmh = 40,
			-- Single pops, each with its exhaust flame: an upshift from above
			-- crackleShiftRpm pops with crackleShiftChance, and sitting on the
			-- limiter pops about crackleLimiterPerSecond times a second, both
			-- times the exhaust item's crackleChance. The round-2 design
			-- (2026-09-28) asked for them, but the owner's 2026-09-22 ruling
			-- stands: pops only when going fast and letting off. So both are 0,
			-- off, by default; turning them on is the owner's call. 6000 rpm is
			-- a full-throttle shift (the box shifts at 6400), never a
			-- short-shift; about 0.35 and 1.2 were tried in Play (twin tips:
			-- two upshift pops in 9 s of full throttle).
			crackleShiftRpm = 6000,
			crackleShiftChance = 0,
			crackleLimiterPerSecond = 0,
			-- Punch, in sound only (the owner, 2026-09-22: getting back on
			-- the gas should rev it back up, the punch depending on speed).
			-- The sim's rpm is locked to the wheels, so this is an rpm offset
			-- for the audio, like a torque converter's slip. Pressing the
			-- throttle kicks the note up by punchRpm (times how far the pedal
			-- moved), falling back over punchDecaySeconds. The kick is full
			-- up to punchFullKmh and tapers to punchMinFactor by
			-- punchFadeKmh, since a slipping converter flares most at low
			-- speed. Lifting off has no offset: the owner wanted the
			-- slowdown natural, so the note falls only as the sim's rpm does
			-- (a 300 rpm artificial sag was tried and taken out).
			punchRpm = 1100,
			punchDecaySeconds = 0.5,
			punchFullKmh = 40,
			punchFadeKmh = 160,
			punchMinFactor = 0.35,
			-- Rev limiter: on throttle within limiterBandRpm of redline the
			-- engine cuts in and out limiterHz times a second, down to
			-- limiterDipGain. The gearbox upshifts at 6400, so in drive this
			-- is mostly wheelspin on a launch or in a slide, and reverse.
			-- Softened on the slide-gearbox branch (2026-09-23): 16 Hz hard
			-- cuts to 0.35 were a harsh buzz. Now each cut eases in and out
			-- (a raised cosine), about 11 a second, down to 0.6, with the
			-- pitch sagging limiterPitchDip at the bottom of each cut.
			limiterBandRpm = 100,
			limiterHz = 11,
			limiterDipGain = 0.6,
			limiterPitchDip = 0.04,
			-- Ignition, from the store Camry's own A-Chassis sounds (the owner,
			-- 2026-09-25: keep the engine sets, ignition, horn and start
			-- chime from the store cars' scripts). Getting in plays the chime
			-- for chimeSeconds (the file is a 5.5 s sequence; its first chime
			-- is enough), the starter startDelaySeconds later, and the engine
			-- layers fade in over fadeSeconds once crankSeconds have passed,
			-- so the car is heard starting rather than already running.
			-- Getting out plays offSoundId. Empty ids skip that sound.
			chimeSoundId = "rbxassetid://6183854229",
			chimeVolume = 0.35,
			chimeSeconds = 1.1,
			startSoundId = "rbxassetid://1235894410",
			startVolume = 0.8,
			startDelaySeconds = 0.35,
			crankSeconds = 0.9,
			fadeSeconds = 0.5,
			offSoundId = "rbxassetid://203785492",
			offVolume = 0.5,
		},
		-- The horn: H held (ButtonL3 on a pad). Played on the server so every
		-- player hears it, looped while held. From the store Camry's scripts;
		-- a car overrides the id in its tuning (the Kruzer 80 has its own).
		horn = {
			soundId = "rbxassetid://4896498829",
			volume = 0.8,
			rollOffMaxDistance = 300, -- studs
		},
		-- Lamps (CarLamps). G toggles the headlights (DPad up on a pad); the
		-- brake lights follow the brakes and the reverse lights the gear, and
		-- every player sees them (the server copies them onto the car).
		-- Plain lamp pieces (named by role: HeadLamps, TailLamps,
		-- ReverseLamps) turn Neon in these colours; a textured lamp piece
		-- drops its texture while lit (a texture hides the glow).
		-- Tail lamps sit at tailColor with the headlights on and brighten to
		-- brakeColor under braking. Only the lamps themselves light: no beams
		-- or glow on the ground (owner, 2026-09-25).
		lamps = {
			headlightsOnAtStart = true, -- the world is at sunset
			headColor = Color3.fromRGB(255, 244, 222),
			tailColor = Color3.fromRGB(130, 8, 10),
			brakeColor = Color3.fromRGB(255, 26, 26),
			reverseColor = Color3.fromRGB(245, 245, 240),
		},
	},

	-- Drift scoring. A slide opens past minAngleDeg above minSpeedKmh and
	-- banks after graceSeconds of going straight. See TUNING.md; the last
	-- block is server-side validation and is not a feel knob.
	scoring = {
		minAngleDeg = 12, -- drift angle a slide needs to stay open
		minSpeedKmh = 30, -- and the speed it needs
		graceSeconds = 1.2, -- straight for this long banks the slide
		spinOutSpeedKmh = 12, -- dropping under this mid-slide is a spin-out
		impactDecelKmhPerSec = 250, -- a sustained decel this hard is a crash
		impactSmoothSeconds = 0.15, -- window the speed drop is measured over
		-- Points per second at referenceAngleDeg and referenceSpeedKmh, x1.
		pointsPerSecond = 100,
		referenceAngleDeg = 45,
		referenceSpeedKmh = 100,
		maxAngleFactor = 2.5, -- ceiling on angle / referenceAngleDeg
		chainStep = 0.5, -- each direction change adds this to the multiplier
		chainMax = 5,
		minBankPoints = 50, -- anything smaller banks silently
		-- A completed 360 (the drift angle travelling a full turn inside one
		-- slide) adds this, times the chain multiplier, to the slide. About
		-- what two seconds fully sideways at 100 km/h pays, so a Ta'geed is
		-- worth roughly double the same time spent in a plain slide.
		spinBonusPoints = 500,
		-- Two wheels: past this roll the run pays natlPointsPerSecond at
		-- referenceSpeedKmh, scaled by speed, on top of any drift points.
		-- A natl at 90 km/h is worth about what a 30-degree slide is.
		natlMinRollDeg = 15,
		natlPointsPerSecond = 80,
		-- A capsize ends the run, banked as it stands, and nothing scores
		-- while the car lies there (the owner, 2026-12-11: a capsize "counts
		-- as the end of a run"). Capsized is both (shared Capsize): tilted
		-- this far from upright (75 is autoFlip.tiltDeg, where the car counts
		-- as on its side; a natl rides far below it)...
		capsizeTiltDeg = 75,
		-- ...and down on the ground: the lowest point of its box within this
		-- of it. The owner, the same day: not when "it flips without touching
		-- the ground", only "when the entire top of side hits and slides".
		capsizeGroundM = 0.3,
		-- 0.1 from 0.01 (monetization, 2026-11-05; the owner's guide: a strong
		-- 2,650-point run banked 26, so a four-digit plate was 11 hours and a
		-- single digit 278). Prices are worked back from this: TUNING.md.
		cashPerPoint = 0.1,
		-- Validation. The server scores every driven car from its own
		-- samples and never banks more than it saw.
		-- 390 with the top speed at 330 (speed-feel, 2026-10-05).
		maxPlausibleSpeedKmh = 390,
		teleportToleranceM = 8, -- movement beyond speed x dt plus this is a teleport
		-- ...plus this much time at the reported speed: a stall in replication
		-- at speed is not a teleport. A fixed 8 m was 0.19 s of travel at
		-- 150 km/h and 0.1 s at 300 (speed-feel review, 2026-10-05).
		teleportToleranceSeconds = 0.25,
		serverTolerance = 1.25, -- how far a claim may exceed the server's own total
		claimWindowSeconds = 1.5, -- how long a claim stays usable
		sampleHz = 20, -- server sampling rate
		autosaveSeconds = 120, -- cash autosave interval
	},

	-- Driver HUD (HudLab, layout D in a finish from Finishes.luau): the tacho
	-- with gear and speed, cash and records, the live slide score.
	hud = {
		enabled = true,
	},

	-- The arcade drive (VehicleSim/Arcade.luau; the owner, 2026-11-06: "it
	-- needs to feel really good for like the 10 year olds that are going to
	-- play this"). In place of the tyres and every drift assist while it is
	-- on; two-wheel driving still runs on the tyres. Studio: DriftLab
	-- `{"arcade":{"enabled":false}}` drives the old model for comparison.
	-- Accelerations are in g and per second, so every car shares them and
	-- keeps its own engine, gearbox, brakes, springs and weight.
	--
	-- The tune is the weave since 2026-11-27 (the owner, with three clips of
	-- a sim car cutting through highway traffic, ig_vids: "study those videos
	-- and then replicate that exact drivestyle in my game ... replicate it to
	-- be exactly like those refference videos"): shallower slides that swap
	-- sides quickly and carve a lane each swing. What the clips timed at, and
	-- what this measures, is in TUNING.md "arcade". The tune before it (55
	-- degree slides that run on down the road) is the feel "hajwala" in
	-- ArcadeFeels, number for number.
	arcade = {
		-- The main tune since 2026-12-05 is the old hajwala tune (the drive
		-- until 2026-11-27, the feel "hajwala") with more control. The owner,
		-- after the weave: "still sucks. literally i want the old hajwala feel
		-- i had before this with more control". The weave's numbers are in
		-- git (ArcadeFeels at 0356564); the comments below keep their history.
		enabled = true,
		-- Sideways grip in g. Gripping the car corners up to gripG and then
		-- slides; sliding the path bends at driftG toward the nose. Lower
		-- driftG = wider, longer slides; higher = tighter ones that turn more.
		-- 0.55 bent a held slide 34 m across the road in 2.5 s at 127 km/h;
		-- hajwala slides run down the highway, and so do the clips': their
		-- car goes past a truck a lane away at 40 degrees for a second and a
		-- half without closing on it (0.8 was tried for the weave first, on a
		-- misreading of them, and put one left-right 26 m across).
		gripG = 1.1,
		driftG = 0.3,
		-- ...that is the highway's (fastKmh and up). In town (slowKmh and
		-- under) a slide bends at driftGSlow so it still takes a corner: at
		-- 0.3 a full-lock slide at 50 km/h turned 12 deg/s and went into the
		-- wall sideways.
		driftGSlow = 0.75,
		-- Past 60 degrees the tyres scrub sideways and bite harder: by 120
		-- degrees the slide's grip has come this share of the way up to
		-- gripG, which is what slows a car that is side-on and turns its
		-- path toward the nose. 0.5 is what the drive always had. 0 leaves a
		-- side-on car its speed and its path (ClipModes' "Hajwala Game": in
		-- that recording a car rides side-on for 2.5 s within 5 km/h).
		scrubShare = 0.5,
		slowKmh = 50,
		fastKmh = 110,
		-- How fast the path swings round to follow the nose, per second.
		-- Higher alignRate = a tighter road car; lower driftAlignRate =
		-- floatier slides that keep their angle longer with the wheel let go.
		alignRate = 9,
		driftAlignRate = 1.6,
		-- The share of the sideways speed the tyres take that is handed back
		-- along the path. Sliding 0.85: a drift keeps its speed (kids lose
		-- interest in a slide that stops the car); gripping 0.25.
		keepSpeed = 0.85,
		gripKeepSpeed = 0.25,
		-- Gripping, the wheel asks for the yaw a car at that steer angle
		-- makes, capped here. Hard over at speed this is more than the
		-- tyres can follow, which is how a slide starts with no button. 110
		-- with steerAsk 8: the clips' car is at 25 degrees 0.35 s after
		-- leaving straight (75 and 3.5 took 0.5 s to 21).
		-- 75 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		maxYawRateDegPerSec = 75,
		-- Up to slideFromSteer of the wheel it asks no more yaw than the
		-- tyres can follow at that speed: a clean turn. From there the ask
		-- climbs to steerAsk times that at full lock, so holding the key down
		-- swings the tail out at once. A flat 1.7 slid nothing at 0.5,
		-- crept to 9 degrees in 1.5 s at 0.7, and made full lock sluggish.
		-- Lower slideFromSteer = slides start with less wheel.
		-- 3.5 and 0.5 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		steerAsk = 3.5,
		slideFromSteer = 0.5,
		-- How quickly the nose reaches what the wheel asks, seconds: the
		-- car's weight. Sliding it was heavier (0.2) while the swing had no
		-- pace of its own; swingRateDegPerSec is that now.
		-- (0.07 sliding with angleResponseSeconds 0.2: at 0.09 and 0.16 the
		-- nose came back 1.3 degrees past straight on letting go, the car
		-- followed it, and a slide gave back the 2 degrees it had turned the
		-- car's way. The clips' slides also land softly: 12, 8, 4 degrees over
		-- the last fifth of a second.)
		-- 0.12, 0.12, 650 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.) The old tune's 0.2 and 400
		-- left a 0.6 s tap's slide going for 1.8 s and the car still turning
		-- a second after the arrow was let go; 0.12 and 650 with
		-- angleResponseSeconds 0.25 settle it by 1.3 s. The owner, after
		-- driving it: "its to snappy ... not as fluid as my other one":
		-- the nose's old 0.2 and 400 are back (the swing's peak yaw 170
		-- degrees a second again, against 267 at 0.12 / 650 and the old
		-- tune's 155), and the wheel steering the path (steerPathG) keeps
		-- the tap settling: straight by 2 s, its turn done.
		yawResponseSeconds = 0.12,
		driftYawResponseSeconds = 0.2,
		maxYawAccelDegPerSec2 = 400,
		-- Sliding, full lock held opens the nose this far off the path; half
		-- lock half of it. The other way swings it across; centred
		-- straightens. What the clips show is the car turned in the frame
		-- while the camera turns about 0.37 of the slide toward the nose
		-- (2026-11-28, matched pose by pose against game frames of known
		-- angle): 20 to 22 degrees in the frame in clip 4 (the S2000, a
		-- slide of about 33), 30 to 32 in clip 2 (the Supra, about 47). 40
		-- sits between them, 25 to 26 in the frame; the feels "tight" and
		-- "wide" are the two clips. (42 on 2026-11-27 with a camera looking
		-- down the road showed 35 in the frame; 55 before that.)
		-- 34 since 2026-12-05 (was 40, now the feel "quick"): with the camera
		-- turning late and little (camera.clip) the car's turn in the frame is
		-- most of its slide, and 40 showed 27 to 35 there, more than the
		-- clips' 20 to 30; the owner wanted it "way more fluid and ideal for
		-- the cutting up". At 34 a cut shows 22 to 28.
		-- 55 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		driftAngleDeg = 55,
		-- It lands at angleStartShare of that and opens to all of it over
		-- angleBuildSeconds of sliding that way. 1 = the angle is there at
		-- once. The clips' slides do not open: from the nose passing 5
		-- degrees they are at 25 at 0.15 s, 34 at 0.25 s, 40 at 0.35 s, 44
		-- at 0.45 s and 47 at 0.55 s, and then sit. (The opening read on
		-- 2026-11-27, 0.62 over 0.3 s, was the camera turning after the car.)
		angleStartShare = 1,
		angleBuildSeconds = 0.3,
		-- A swing through straight from a held slide lands shallower by this
		-- share of driftAngleDeg, fading over flickBuildSeconds. Two swings
		-- read off the clips, from the frame the car is straight: 15 degrees
		-- at 0.3 to 0.36 s, 25 at 0.45 and 0.66 s, 40 at 0.95 s (one of them;
		-- the other was at 30 at 0.9 s). Without it: 25 at 0.29 s. With it,
		-- on the car: 15 at 0.2 s, 17 at 0.32 s, 23 at 0.52 s, 30 at 0.72 s,
		-- 35 at 0.9 s, 40 at 1.3 s.
		-- (0.55 on 2026-11-27, from reading the camera's turn as the car's:
		-- off now.)
		flickDipShare = 0,
		flickBuildSeconds = 0.35,
		-- Off the gas the angle tightens to this share of it; on the gas it
		-- opens back out. Lower = the pedal matters more.
		-- 0.65 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		liftAngleScale = 0.65,
		-- How long the nose takes to settle on that angle. Shorter is
		-- twitchier, longer is lazier and more swingy.
		-- 0.2 with swingRateDegPerSec 85: in the frame a slide is at 0.45,
		-- 0.72, 0.87 and 0.98 of its angle 0.1, 0.2, 0.3 and 0.4 s after it
		-- shows (clip 4: 0.45, 0.59, 0.70, 0.80), and a swing across lands at
		-- 0.2, 0.45, 0.57 and 0.9 of it 0.1 to 0.4 s after straight (clip 2:
		-- 0.25 to 0.45 at 0.2 s, 0.5 to 0.6 at 0.3, 0.7 at 0.45). The pace
		-- slows the swing, not the response: at 0.35 a 0.2 s tap at 150 km/h
		-- left the nose out 4 degrees for half a second, the tyres followed
		-- it, and the car went 10 m across (3 m now, as before).
		-- 0.25 since 2026-12-05 (with swingRateDegPerSec 65): the clips' cars
		-- swing 30 to 50 degrees a second in the frame; at 0.2 and 85 the
		-- Kamri swung up to 66.
		-- 0.4 (the old tune's, back the same day as "Hajwala with control"
		-- went to 0.25, the owner finding that "to snappy"; the weave's
		-- number is in git, ArcadeFeels at 0356564). The feel "quick" is 0.32.
		angleResponseSeconds = 0.4,
		-- The swing's pace: sliding, the nose closes on its angle no faster
		-- than this, so across is one even sweep (the clips: 25 to 30 degrees
		-- to straight in 0.25 to 0.3 s, 40 to straight in 0.4 to 0.45 s). 0 =
		-- no pace, the angle is chased as hard as angleResponseSeconds asks.
		-- (140 first: read off a recording the same way as the clips, 40 to
		-- straight took 0.35 s.)
		-- 0, no pace (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		swingRateDegPerSec = 0,
		-- ...and a spin's: past finishTurnFromDeg, where a let-go finishes
		-- the turn, the nose comes round at up to this instead (the tune
		-- before had no pace and its spins peaked at 370).
		spinRateDegPerSec = 360,
		-- The line: sliding at highway speed, a push square to the path of up
		-- to lineG against however far the path has turned since the slide
		-- began (all of it from lineFullDeg; a slide's own memory of that
		-- forgets over lineForgetSeconds, and gripping it is gone in
		-- lineGripForgetSeconds, so each slide starts from the way the car is
		-- going then), so a weave runs on down its lane and a slide held one
		-- way runs on down the road, as the clips' car does. What bends a
		-- slide is driftG and the engine, which pushes along the nose: on
		-- full gas at 130 km/h that is another 0.3 g. Four even 1.4 s holds
		-- from 130 km/h on full gas, Kamri, how far across the car got: 13 m
		-- at 0.3 from 1.5 degrees forgetting over 6 s; 5 m at 0.6 from 2.5;
		-- 3.2 m at 0.7 from 3 over 12 s; 2.2 m at this (35 m with no line, six
		-- 1.2 s holds from 150: a carriageway is 32 m). The highway is a
		-- 3.6 km straight; under lineSlowKmh the line is off and a slide takes
		-- its corner, and it is all there from lineFastKmh (on the slide's own
		-- 50 to 110 it straightened a slide leaving a town corner on the gas:
		-- full lock from 50 km/h turned the path 25 degrees in 2.5 s, 59
		-- before the line). 0 = off. Lower lineG = each slide takes the car
		-- further across (the feel "carve"); lower lineFullDeg = it comes in
		-- sooner.
		-- Off since 2026-12-05 (was 1.0), when the wheel took over steering
		-- the path (steerPathG below): it held the car in its lane where the
		-- owner wanted to place it. The feel "weave28" keeps it on.
		lineG = 0,
		lineFullDeg = 3,
		lineForgetSeconds = 12,
		lineGripForgetSeconds = 1,
		lineSlowKmh = 90,
		lineFastKmh = 130,
		-- ...and the line walks toward the side the nose is out on, this many
		-- degrees for each second of a held slide: the arrows' steering at
		-- highway speed. At 0 a held arrow slid the car straight on (a 1 s
		-- press turned the path 1.4 degrees the wrong way once it was over, a
		-- 2 s one moved the car 2.5 m) where a key or an arrow has nothing
		-- but a tap and a slide to steer with. The walk forgets over
		-- lineWalkSeconds: one held slide turns the car's way by up to the two
		-- multiplied (4 degrees) and little further, and a weave comes back
		-- toward its lane instead of running off to its first slide's side.
		-- On the Kamri from 150 km/h: a 0.2 s press turns the path 1.8
		-- degrees, 1 s 2.5 (5.6 m across over the next 2 s), 2 s 3.7; six
		-- even 1.2 s holds get 6.1 m across (7.6 m forgetting over 3 s; 1.4 to
		-- 2.5 m with no walk, and no steering). Higher lineWalkDegPerSec = a
		-- slide takes the car across sooner, and a weave wanders further.
		lineWalkDegPerSec = 2,
		lineWalkSeconds = 2,
		-- Sliding, the wheel steers the path instead of the path following
		-- the nose: full lock pushes it square to the path at steerPathG
		-- (steerPathGSlow in town, slowKmh and under), the same either way,
		-- nothing with the wheel centred (Arcade.luau, 2026-12-05). 0 = off,
		-- and then driftG, the line and its walk bend the path.
		-- The owner, 2026-12-05, of the weave: "they are not like the video
		-- and do not grant the same level of control". On the Kamri from 150
		-- km/h with the phone's arrow ramp, the weave of 2026-11-28 against
		-- this (0.55 / 0.9, line off):
		--   right 0.6 s then left 0.4 s: 1.8 m across in 3.5 s, path out 2.5
		--     degrees at most (a lane is 3.5 m) | 3.5 m by 1.4 s, path 5
		--   right 0.5 s then left 0.5 s: one lane over (3.2 m) and straight
		--     in it, path back to 0.1 degrees
		--   right held 1.5 s: the path turns 14 degrees (a held slide goes
		--     where it points; the line held it to 4)
		--   town, 60 km/h, full lock 2 s: the path turns 48 degrees (44)
		-- The clips' car crosses a lane in about a second at 30 to 40 degrees,
		-- its path 4 to 5 degrees off the road. Higher = each slide takes the
		-- car further across; lower = it runs on down its lane more.
		-- 0.45 / 0.85 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.) On the Kamri from 150 km/h, a
		-- 0.6 s tap: the old tune turned the car 11 degrees, still turning a
		-- second after the arrow was let go, and straight at 1.8 s; this, 6.6
		-- degrees, straight at 1.3 s. 0.6 / 1.0 since the nose went back to
		-- the old tune's pace (the owner: "to snappy"): with more of the turn
		-- in the path, less is in the nose, so a swing is smoother (peak yaw
		-- acceleration 416 against 577 at 0.45) and a right-left lands 6.0 m
		-- across (old tune 10.1).
		-- 0 on branch drive-test (2026-12-11; the owner: "let me test drive
		-- rework in game so add those variants to the current variants we
		-- have on main"): the main tune here is main's, the old hajwala
		-- drive, and 0.6 is the feel "Hajwala Control" (ArcadeFeels.CONTROL).
		steerPathG = 0,
		steerPathGSlow = 1.0,
		-- The nose turns no faster than it can stop from by the time it is
		-- where the wheel wants it, at this share of maxYawAccelDegPerSec2
		-- (Arcade.luau, 2026-12-05). 0 = off (the old tune and the weave).
		-- 0 on branch drive-test: 0.8 is the feel "Hajwala Control".
		yawBrakeShare = 0,
		-- A slide starts past slideStartDeg above slideMinKmh and ends under
		-- slideKeepDeg. Only the tyres' grip moves with it, and it eases:
		-- lost over gripLoseSeconds, back over gripReturnSeconds.
		-- 9 and 5 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		slideStartDeg = 9,
		slideKeepDeg = 5,
		-- The wheel thrown this far over at speed lets the tyres go at once
		-- (a key or a phone's arrow is there in 0.15 s), so a slide starts as
		-- a swing does and the path is not bent on the way in. Over 1 = never.
		-- 2, never (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.): a slide starts from a turn, the
		-- old swing.
		slideAtSteer = 2,
		slideMinKmh = 35,
		gripLoseSeconds = 0.1,
		-- 0.4 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.)
		gripReturnSeconds = 0.4,
		-- The lever: the wheel spins the car at up to this rate (a held lever
		-- goes all the way round), and it slows the car by handbrakeDecel m/s².
		handbrakeSpinDegPerSec = 200,
		handbrakeDecel = 2.5,
		-- Past this angle and still turning, a let-go finishes the turn the
		-- way it was going rather than unwinding it (a 360, not a 180 back).
		finishTurnFromDeg = 110,
		-- Speed a slide bleeds sideways, in g at 90 degrees. 0.08 let a held
		-- 52 degree slide on 0.8 gas gain 14 km/h, which reads as ice. The
		-- clips' dash, read three times a second: a slide on the gas gains 0
		-- to 7 km/h a second against 12 to 20 on a straight, one off it loses
		-- 8 to 13, and the car stays between 155 and 180 km/h. At 0.3 a 38
		-- degree slide on full gas gained 10 to 12 km/h a second on the Kamri
		-- (20 on a straight) and a weave ran from 150 to 240 km/h in eight
		-- seconds. 0.5 with the line (weave28) gained 9 to 10 km/h a second in
		-- a held 39 degree slide from 150 km/h; once the wheel steers the path
		-- (which costs no speed, where the old law bending the path toward the
		-- nose did) 0.5 gained the same and a town slide went from 60 to 120
		-- km/h in 2.4 s. At 0.9 the highway slide gains 2 to 4 km/h a second
		-- against 20 on the straight (1.2 lost 1 to 2).
		-- 0.6 (Hajwala with control, 2026-12-05; the weave's number is in git, ArcadeFeels at 0356564.): the old tune's 0.3 lost speed through the
		-- path bending toward the nose, which steering the path does not.
		-- 0.3 on branch drive-test (main's): 0.6 is the feel "Hajwala
		-- Control".
		driftDragG = 0.3,
		-- The most the engine and the brakes put down, in g.
		launchG = 0.95,
		brakeG = 1.1,
	},

	debug = {
		enabled = true,
		showOnTouch = false, -- the panel on phones too
		updateHz = 30, -- 10 quantised every timing measurement to a tenth of a second
		-- A spin is counted on the drift angle, unwrapped, from the moment
		-- the car is sideways past spinSlipDeg; straight (under it) for
		-- spinResetSeconds clears the count, and the short straight moment
		-- at the end of each rotation does not.
		spinSlipDeg = 20,
		spinResetSeconds = 0.5,
	},
}

export type Config = typeof(config)

return config
