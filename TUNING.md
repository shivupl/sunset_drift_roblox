# TUNING — every CarConfig field

Legend for the goal columns: ↑ raise the value, ↓ lower it, — no direct effect.
Goals: OS = more oversteer (rear steps out easier, holds bigger angle);
INIT = easier drift initiation; 2W = more two-wheel stability.
For the opposite effect move the other way. Press L in play to reload.

## units
| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| metersPerStud | World scale. Leave at 0.28. | — | — | — |
| gravity | Effective gravity on the car. Lower = lighter car, less load, less grip everywhere, slower weight transfer. 54.9 disables the correction. | — | — | ↑ |

## body
Per-car geometry and mass are not in CarConfig any more: they are each car's `rig` in `CarCatalog.luau` (see RIG_SPEC.md), and `VehicleRig.configFor` writes them into `body` for that car. The direction columns still hold for those fields.
| Field (catalog rig field) | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| massKg (`rig.massKg`) | Total mass. More mass = more momentum in a slide, slower transitions. | — | ↓ | — |
| bodySize (`rig.collisionSizeM`, width/height/length) | Box dimensions. Height changes roll inertia and ground clearance. | — | — | — |
| centerOfMassOffset (`rig.centerOfMassM`, car space, forward is −Z) | Lower CoM = less roll, higher tip angle. Forward CoM = more front load = more rear slide, and more natural yaw toward the grounded side on two wheels. | forward ↑ | forward ↑ | lower (more negative Y) ↑ |
| wheelbase (`rig.wheelbaseM`) | Longer = more stable, slower rotation. | ↓ | ↓ | — |
| trackWidth (`rig.trackWidthM`) | Wider = higher two-wheel tip angle, less roll. | — | — | ↑ |
| wheelRadius (`rig.wheelRadiusM`) | Bigger = taller gearing, less drive force. The tyre mesh must be this radius. | — | ↓ | — |
| shellMassFraction (`rig.shellMassFraction`) | Share of mass in the shell vs ballast. Only affects where the ballast sits. | — | — | — |
| dragCoefficient / frontalArea / airDensity | Shared in CarConfig. Top speed and how fast a slide bleeds speed. | — | — | — |
| rollingResistance | Shared in CarConfig. Coast-down drag. | — | — | — |

## CarCatalog
| Field | What it does |
|---|---|
| defaultCarId | The car anyone gets who has not chosen one: the Kamri, which took the Phase 0 sedan's place and handling (measured against it below). |
| cars.&lt;id&gt;.scale | Uniform size, default 1 (every car in the catalog is 1.2). Multiplies every length of rig and body and rescales the size-only handling terms so the car drives the same (RIG_SPEC.md §8b). Up = bigger car. |
| cars.&lt;id&gt;.rig | Physics geometry and mass (table above). |
| cars.&lt;id&gt;.body | Paint colour, body pieces (car space) and wheel pieces (wheel space). RIG_SPEC.md §7. A piece's `look` (ReplicatedStorage.CarLooks) carries its colour, metalness and roughness maps; with `paint` the look's Color is the paint. |
| cars.&lt;id&gt;.tuning | Any part of CarConfig this car tunes differently, deep-merged (arrays replace). The Batrol stiffens its springs to 45000/4200 for its 2.2 t. |
| cars.&lt;id&gt;.displayName / blurb / order | The spawn menu card: name, one line under it, and position (low first, then by name). The card's last item is the car's drivetrain, read from `tuning.drivetrain.layout`. |
| cars.&lt;id&gt;.tuning.drivetrain.layout | Which wheels drive, as the real car: the Kamri (a Camry) `"FWD"`, the Batrol (a Patrol) and the Kruzer 80 (a Land Cruiser) `"AWD"`, every other car rear drive (no line). It picks which drift styles the car offers (`DriftStyles`); the style sets the split. |
| spawn.autoSpawnOnJoin (CarConfig) | false: players start on foot with the spawn menu open. true: a car is parked for them at join, the Phase 0 way. |
| spawn.spawnCooldownSeconds (CarConfig) | Shortest gap the server allows between two spawn requests from one player (1.5 s). |
| spawn.carId (CarConfig) | Overrides the default for everyone without a `CarId` attribute. |
| spawn.showRig (CarConfig) | Draws the collision box, hubs and seat translucent over the body, for fitting a new car. |

### Car personalities

The Pickup and the Cruiser, the first cars added with catalog entries alone (a rig, one body mesh and a `tuning` block), were removed on 2026-11-08 with the Hatch: none had a cabin for the first-person view. The Batrol and the Kruzer 80 still use the Pickup's measured springs and natl torques at the same 2.2 t. Their feel notes and measurements are in this file's history (before the removal commit).

**Kamri (Phase 3) against the sedan it replaced.** The Kamri keeps the sedan's mass, centre-of-mass height and shared tuning on its own real geometry: wheelbase 2.775 m (was 2.8), track 1.575 m (was 1.55), tyre radius 0.326 m (was 0.33), and a 1.2 m box (was 1.3) with the centre of mass 0.3 m below its centre (was 0.35), so the height above the road is the same. Measured with the same protocol:

| | Sedan | Kamri |
|---|---|---|
| Box centre above road at rest | 1.063 m | 0.998 m (predicted 0.999; smaller box, same centre of mass height) |
| 0–50 / 0–100 km/h | 1.59 / 3.67 s | 1.57 / 3.67 s |
| 100–0 km/h | 44.3 m | 44.7 m |
| Turn-in yaw at 0.1 s / 0.2 s, held at 3 s | 22.9 / 29.6 / 15.4 °/s | 23.9 / 29.6 / 15.2 °/s |
| Peak roll | 3.5° | 3.4° |
| Natl tap at 105 km/h | 41°, down at 2.6 s | 41°, down at 2.6 s |
| Lever 360 from 110 km/h | 2.59 s, 52 km/h | 2.58 s, 51 km/h |
| Slide held at gas 0.5 / 0.75 / 1.0 | 0.6 / 0.6 / 5.0 s | 0.5 / 1.1 / 5.0 s |

Every difference is within run-to-run spread, so the numbers above still describe the default car.

## suspension
| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| restLength | Ride height at full droop. | — | — | — |
| travel | Usable compression before the bump stop. | — | — | ↑ |
| rayMarginM | Extra ray length past full droop. Leave alone. | — | — | — |
| stiffness | Softer = more visible weight transfer, slower response. | — | — | ↑ |
| damping | Low = bouncy, high = dead. Aim for a bounce and a half. | — | — | ↑ |
| bumpStopStiffness | Keeps the body off the wheels when bottomed. | — | — | ↑ |
| antiRollFront | Stiffer front bar = front loses grip first = understeer. | ↓ | ↓ | — |
| antiRollRear | Stiffer rear bar = rear loses grip first = oversteer. | ↑ | ↑ | — |

## arcade (the drive; `VehicleSim/Arcade.luau`)

The drive since 2026-11-06 (the owner: "it needs to feel really good for like the 10 year olds that are going to play this"). While `arcade.enabled` is on it replaces the tyres and every drift assist below it (steering's throw and flick, handbrake grip, drift, line, the slip model); suspension, the engine and gearbox, brakes, effects and scoring are unchanged, and two-wheel driving (any `twoWheel` mode but idle) still runs on the tyres. Studio comparison: DriftLab `{"arcade":{"enabled":false}}` drives the old model.

How it drives: the car goes where its nose points as fast as the tyres let it (`alignRate`, capped at `gripG`); the wheel turns the nose. Up to `slideFromSteer` of the wheel the car only asks for the turn the tyres can follow; past it the ask climbs to `steerAsk` times that, and from `slideAtSteer` the tyres let go at once, so holding the key down steps the tail out with no button. Sliding, the tyres hold `driftG`, the wheel sets the angle (`driftAngleDeg` at full lock and full gas, `liftAngleScale` of it off the gas), the other way swings it across, centred straightens. The handbrake spins it (`handbrakeSpinDegPerSec`); let go far round and it finishes the turn (`finishTurnFromDeg`).

### The weave (the tune since 2026-11-27)

The owner, with three clips of a sim car cutting through highway traffic (`ig_vids/`, the top half of each): "study those videos and then replicate that exact drivestyle in my game ... replicate it to be exactly like those refference videos". What the clips show, timed frame by frame (60 fps recordings; angles read off the car's outline, good to about 5 degrees):

| In the clips | Measured |
|---|---|
| Speed | 155 to 180 km/h through clip 2 and 148 to 201 through clip 4, 5th gear (the rig's dash, read three times a second). A slide on the gas gains 0 to 7 km/h a second, one off it loses 8 to 13 (21 with the brakes), a straight gains 12 to 20. (First written here as "never dropping in a slide", from three frames: wrong.) |
| A slide | 25 to 40 degrees, held 1 to 2 s a side |
| Out of straight | 25 degrees 0.35 to 0.4 s after the nose starts to go |
| Across | 30 degrees one way, straight 0.3 s later, 25 the other way 0.35 s after that |
| Held | still opening: 25 as it lands, 40 half a second to a second on |
| Let go | 40 degrees to straight in 0.4 s, and it stays there |
| The path | runs on down its lane: it passes a truck a lane away at 40 degrees for 1.5 s without closing on it, and stays within a lane or two for a whole clip (2026-12-05: half right; a slide is also how it changes lanes, one lane a slide, see below) |
| The camera | behind the car along the way it is going: the road stays put and the car turns in the frame |

### Hajwala again, with more control (2026-12-05, third pass)

The owner, after the clips' camera and the gentler weave: "still sucks. literally i want the old hajwala feel i had before this with more control". The main tune is the drive until 2026-11-27 again (55 degree slides that start from a turn and swing, its camera: CHASE at 6.2 / 1.75 / 0.15, 66 widening to 88, the profiles' swing 0.3 and 0.7 and the drift profile back and up), with three changes for control: the nose answers sooner (`angleResponseSeconds` 0.25 from 0.4, `driftYawResponseSeconds` 0.12 from 0.2, `maxYawAccelDegPerSec2` 650 from 400), sliding the wheel steers the path (`steerPathG` 0.45, town 0.85; `driftDragG` 0.6 from 0.3 to keep a slide's speed as it was), and the nose slows in time to land where the wheel wants it (`yawBrakeShare` 0.8, a new law: it turns no faster than it can still stop from).

Kamri, harness with the phone's arrow ramp, full gas:

| | Hajwala Old (the feel "hajwala") | Hajwala (main) |
|---|---|---|
| 0.6 s tap at 150 km/h: the car's turn | 11.4°, still sliding at 1.4 s and turning on after the arrow was let go | 5.8°, done and straight by 1.4 s |
| Right 0.5 s, left 0.5 s at 150 | 10.8 m across, 1.6° off after | 7.0 m, 2.1° |
| Lever 360 from 80 km/h | 54° past straight | 26° past |
| Full lock held | 55° | 55° |

Feels: Hajwala (main), Hajwala More (`steerPathG` 0.65, nose quicker still), Hajwala Old (exactly the old drive). The owner then: "narrow it down to these 3 now": the weave's eight feels, Wide, Snappy and Old tyres were removed the same day (their numbers are in git, `ArcadeFeels.luau` at 0356564), with the spec's weave tests; the spec's slow-phone check (20 and 12 frames a second) now runs on the main tune. The sections below record the weave as it was measured.

### Smoother, and CLIP removed (2026-12-05, fourth pass)

The owner, after driving the three: "the new ones turning and control is easier but its to snappy if that makes sense? like not as fluid as my other one". Of the three control changes, the quicker nose was the snap: the slide reached its angle in 0.25 s (0.4 before) and the nose turned at up to 650 degrees a second per second (400). The nose's pace is the old tune's again (`angleResponseSeconds` 0.4, `driftYawResponseSeconds` 0.2, `maxYawAccelDegPerSec2` 400); the wheel steering the path stays, a little stronger (`steerPathG` 0.6, town 1.0, from 0.45 and 0.85), and the nose still slows in time to land (`yawBrakeShare` 0.8). With more of each turn in the path, less is in the nose, so the swing is smoother still.

On the Kamri with the harness and the phone's arrow ramp. "Snap" is the nose's peak turn rate and how fast that rate changes (from the heading every 0.1 s; one run each, so the second number varies by about 100 run to run):

| | Old (feel "hajwala") | First "with control" (0356564) | Hajwala now (main) | Hajwala Quick (`quick`) |
|---|---|---|---|---|
| 0.6 s tap at 150: the car's turn at 1.4 s / 2.4 s | 9.5° / 11.0° (still turning) | 6.6° / 5.9° | 7.0° / 7.3° (done) | 6.9° / 6.5° |
| the tap's snap | 57 °/s, 301 °/s² | 66, 531 | 54, 296 | 59, 395 |
| Right 0.5 s, left 0.5 s at 150: across after | 10.1 m | 6.7 m | 6.0 m | 6.2 m |
| the right-left's snap | 89, 394 | 125, 652 | 92, 403 | 104, 606 |
| Full lock 1.5 s, then the other way: snap | 155, 396 | 267, 1079 | 170, 416 | 197, 738 |
| Handbrake 360 from 80: furthest past straight | 49° | 26° (its own run, earlier) | 29° | 35° |
| Full-lock slide | 55° | 55° | 55° | 55° |

So Hajwala now swings as smoothly as the old tune (its snap numbers match the old tune's) while a tap's turn ends when it should and a right-left is a lane change (6 m, the old tune 10 m). Hajwala Quick (`angleResponseSeconds` 0.32, `driftYawResponseSeconds` 0.16, `maxYawAccelDegPerSec2` 520) sits between, for if the main one feels lazy. Feels: Hajwala, Hajwala Quick, Hajwala Old (Hajwala More, quicker than the first "with control", went). In the spec's sim the lever's spin is at the old tune's pace (-113 at 1.4 s against its -109; it was -58 with the quicker nose) and lands nearer straight (23 a second on, the old tune 37); its spec tests are set there now. If it feels lazy: `angleResponseSeconds` down (0.32 is Quick); if the car still goes too far on a tap: `steerPathG` up.

The owner also: "can u remove the "clip" camera angle". CLIP and its follow (`camera.clip`, a view's `follow`) are gone (in git at 016475b); the CAM button is CHASE, CHASE 28, CLOSE, FAR, DRIVER. CHASE (the hajwala camera) sits behind the car and aims between where the car points and where it is going: `driftSwing` 0.3 driving (mostly behind the car's back), 0.7 in a slide (mostly along its path, so the car's side shows as its tail swings out), turning toward that at `directionLag`.

### The clips' camera and a gentler slide (2026-12-05, second pass)

The owner, of the steering-the-path build: "it really really still doesnt feel the same at all- lot of wierd camera modvements and ratios. needs to be way more fluid and ideal for the cutting up type stuff". Clip 2 (a tunnel weave) shows the camera plainly: the tunnel's vanishing point stays within a few degrees of where it was while the car swings about 15% of the frame each way and turns in it. Solved from a straight-line frame of the Supra (its width and height, where its bumper, roof and the vanishing point sit): the camera is 3.1 m behind the rear bumper, 1.9 m up, with a 75 degree view, looking about 2.5 degrees down; it does not move nearer or further with speed. The game's CHASE turned toward the nose at once each frame and its distance changed with speed (2 m behind the bumper parked, 3.8 m at 150 km/h). CHASE is now that camera: `camera.clip` (turns late and smoothly, slides sideways late, keeps its place), at 5.2 m behind the Kamri's centre and 1.15 m above it (the Kamri is taller than the Supra). CHASE 28 keeps the follow before. Side by side with clip 2 through a weave, car size, height in the frame, the road holding still and the car swinging across it now agree.

With the camera turning little, the car's turn in the frame is most of its slide, and 40 degrees showed 27 to 35 there, against the clips' 20 to 30, swinging up to 66 degrees a second against their 30 to 50. The main slide is now 34 degrees (`driftAngleDeg`), `angleResponseSeconds` 0.25 and `swingRateDegPerSec` 65: a cut shows 22 to 28 in the frame. Weave Quick keeps 40 / 0.2 / 85; Weave Tight is 28 / 55, Weave Wide 44 / 0.2 / 100.

On a phone held sideways the car fills the same share of the screen's height as of the clips' frame, with more road at each side; the clips are a square cut from a wide recording.

### The wheel steers the path (2026-12-05)

The owner, after driving: "the drift modes u made - they are not like the video and do not grant the same level of control". Watched again, the clips' slide is how the car changes lanes: it takes a lane in about a second at 30 to 40 degrees, its path 4 to 5 degrees off the road, and is straight in the new lane after. The 28 Nov weave could not do that: sliding, its path bent toward the nose at `driftG` (0.3 g) while the line pushed it back, so the wheel set the car's angle and hardly moved it; and going in, the path bent at the tyres' full grip, coming back only at the slide's, so a lane change was lopsided.

Now, sliding, the wheel pushes the path square to itself at `steerPathG` (0.55 g; `steerPathGSlow` 0.9 in town), the same strength either way and nothing with the wheel centred; the nose still chases the wheel's angle as before, so the slide looks the same. Not on the lever, nor past 60 degrees (spins unchanged). The slide's drag acts along the path for that share (along the nose it pushed the path away from the nose, at 37 degrees a third of it sideways). The line is off (`lineG` 0). `driftDragG` 0.9 (from 0.5): the new push costs no speed, and at 0.5 a town slide went 60 to 120 km/h in 2.4 s.

Kamri, harness with the phone's arrow ramp (4.5/s out, 8/s back), full gas:

| From 150 km/h | Weave 28 Nov | Weave now |
|---|---|---|
| Right 0.5 s, a beat, left 0.5 s | 0.0 m across, path -1.2° after | 3.2 m (a lane), -0.3° |
| Right 0.5 s, left 0.5 s at once | | 5.8 m, 2.1° (the engine pushes along the nose while it is still out; a tap straightens it) |
| Right held 1.5 s | 2.1 m, path 3.1° | 7.4 m, 14.9° |
| Held 39° slide, speed | +9 to 10 km/h a second | +2 to 4 (clips 0 to 7; a straight +20) |
| Town, 60 km/h, full lock 2 s | path 44° | 48° |
| Lever 1.4 s from 80 km/h | 387° round | 383° |

Feels: Weave (main), Weave Sharp (`steerPathG` 0.75, quicker nose), Weave Tight and Weave Wide (the clips' two angles, steering the path), Weave 28 Nov and Weave Carve (the line, path following the nose), then the older ones. Higher `steerPathG` = each slide takes the car further across; lower = it runs on down its lane.

Also found: Studio had reopened (after a sign-in) on an old saved copy of the place without Rojo connected, so the drive tested that day was likely the build from before the weave; and the Kamri still runs on to 240 km/h on the straight (the clips stay at 155 to 180).

### Read again from scratch (2026-11-28)

The owner, after the tested weave: "continue if needed - still doesnt seem the same as the video, remove all pervious bias etc". Both earlier passes had read the slide's angle off the car's outline. Read again, measuring the same things the same way on the clips and on recordings of the game:

- **How far the camera turns.** The far scenery's sideways shift between frames (phase correlation on a band above the horizon), and the road's vanishing point. The clips' camera turns with the car: through clip 4's first slide it turned 26 degrees in all, about 8 of them before the tail stepped out (the driver turning in) and some of them the road's own long left-hand curve (the camera drifts left about 5 degrees a second over the whole clip). Against the road in a held slide it sits about 10 to 14 degrees toward the nose.
- **How far the car turns in the frame.** Matched pose by pose against game frames whose angle is known from the sim: clip 4 (the S2000) about 10, 12, 15, 17 and 20 degrees 0.1, 0.2, 0.3, 0.4 and 0.6 s after it shows, then 20 to 22 held; clip 2 (the Supra) 30 to 32 held. Back to straight in clip 4: 22, 15, 10, 5, 2 over 0.5 s.
- **Where the car sits.** In a held slide the clips' car is about 15 degrees off centre, away from the nose, at the same size.

So what the first passes measured, 25 opening to 40, was the car's turn in a camera that was itself turning; the opening was the camera catching up, and the angle against the path was larger. The game's camera looked straight down the road, so the same 41 degree slide showed as about 35 in the frame, the car stayed centred and the road did not move. Two things changed:

| | Clip 4 | Clip 2 | Game (main, held at 165 km/h) | Game before (27 Nov) |
|---|---|---|---|---|
| Car's turn in the frame, held | 20 to 22° | 30 to 32° | 20° (32 against the path, gas eased) to 24° (40, full gas) | about 35° |
| Camera off the path, held | about 10 to 14° | not read | 14° | 0 to 6° |
| Car off centre, held | about 15° | small | 14° | 0 |
| Car's rear across the frame, straight | 0.38 of the height | similar | 0.39 at 160 km/h | about 0.27 (CHASE then) |
| View widening with speed | none | none | none (75° fixed) | 66 → 88° |

- **The camera** (`camera.views` CHASE, `camera.profiles` `driftSwing` 1 and `noseLook` 0.4; HIGH is the old CHASE).
- **The slide**: 40 degrees against the path (`driftAngleDeg`; clip 4 is about 33, clip 2 about 47, and the feels "tight" and "wild" are those two), no opening (`angleStartShare` 1, `flickDipShare` 0), and the swing slowed by its pace rather than the response (`angleResponseSeconds` 0.2, `swingRateDegPerSec` 85): a slower response left the nose out a few degrees after a 0.2 s tap and the car went 10 m across (3 m now, as before).

In the frame, the game's main feel against the clips, from the moment the car has turned 5 degrees (harness with the keyboard's ramp, full gas): 12, 16, 21, 23, 24 at 0.1 to 0.5 s, then 24 held (clip 4: 10, 13, 15.5, 17.5, 19, then 20 to 22; the game gets there about 0.1 s sooner). Back to straight from 21 with the gas eased: 16, 10, 6, 2, 1 at 0.1 to 0.5 s (clip 4 from 22: 15, 10, 5, 2). The feels, held in the frame on full gas: Weave Tight 20 (clip 4: 20 to 22), Weave 24, Weave Wide 28 to 29 (clip 2: 30 to 32). A 0.2 s tap moves the car 3.0 m in Tight, 2.0 m in Wide.

On the road, main feel, Kamri, from 150 km/h on full gas: six even 1.2 s holds 6.8 m across at most (150 to 228 km/h); a 0.2 s press turns the path 1.9 degrees (3.0 m in 2 s), 1 s 3.1 (6.1 m), 2 s 3.9 (10.2 m); a 3 s hold 6.5 m and 150 to 161 km/h; on the gas a slide gains about 12 km/h a second at 150 km/h, off it loses 12; the lever's 360 from 80 km/h 1.7 s with 53 km/h left; a town slide from 50 km/h turns its path 48 degrees.

Still different: the clips' cars are a short S2000 and a Supra, the Kamri is longer and taller, so at the same angle its side shows more; the clips' drivers turn in before the tail steps out and ease the gas through a slide, which a key does not; the clips' roads curve; no traffic.

Some of the readings in the section below were wrong in the way described above (the "slow opening", the swing's shallow landing, the slide's angle); its speed readings off the dash stand.

### Tested against the clips (2026-11-27, second pass; partly wrong, see above)

The owner, after the first pass: "test it to make sure it drives exactly like the videos - if not - rework it". The test: the same manoeuvres driven on the emulated phone with real input (the gas held on W, the steer arrows held by touch), recorded, and read the same way as the clips, at 15 frames a second with both lined up on the frame the nose passes 5 degrees (a slide's first few degrees cannot be seen in either, so "from when it starts" reads late by about 0.07 s; the first pass compared the game's true start with the clips' seen one and came out 3 degrees slow when it was not). The game's numbers are its real nose angle off the path at those moments. Clip angles are read off the car's outline, good to about 5 degrees. (A sheet of matched frames went to the owner with the hand-over; it is not in the repo, being frames of someone else's clips.)

| Into a slide, after the nose passes 5° | Clip 4, 2.6 s | Clip 4, 7.1 s | Game |
|---|---|---|---|
| 0.1 s | 14° | 12° | 16° |
| 0.2 s | 25° | 20° | 23° |
| 0.3 s | 32° | 26° | 27° |
| 0.4 s | 35° | 30° | 30° |
| 0.5 s | 38° | 31° | 33° |
| 0.7 s | 40° | 33° | 37° |
| 0.9 to 1.1 s | 40° | 34° to 38° | 39° to 40° |

| Back to straight | Clips (three) | Game |
|---|---|---|
| 40° to 5° | 0.36 s | 0.42 s |
| 40° to straight | 0.40 to 0.45 s, the last 12° over a fifth of a second | 0.55 s, the last 7° over a fifth of a second, nothing past straight |

| Swing across, after the frame it is straight | Clip 2, 6.7 s | Clip 2, 2.7 s | Game |
|---|---|---|---|
| the last 25 to 30° before straight | 0.30 s | 0.25 s | 0.28 s |
| 0.2 s | 15° | 8° | 12° |
| 0.3 s | 20° | 15° | 16° |
| 0.45 s | 25° | 20° | 20° |
| 0.7 s | 32° | 27° | 27° |
| 0.9 s | 40° | 30° | 34° |

| Speed, km/h a second | Clips | Game (Kamri, full gas unless said) |
|---|---|---|
| A straight at 150 to 190 km/h | +12 to +20 | +17 to +25 |
| A slide on the gas | 0 to +7 | +11.6 at 150 km/h, +3.3 at 185 km/h; flat once a slide has landed (161 km/h for 0.8 s) |
| A slide off the gas | -8 to -13 | -12.1 |

What the test changed, in the order it found them:

- **The slide in** was already between the two clip slides; it opens a little sooner (`angleStartShare` 0.62, `angleBuildSeconds` 0.3, from 0.55 and 0.35).
- **A swing across lands shallower** than a slide out of straight (`flickDipShare`, `flickBuildSeconds`): it had reached 25 degrees 0.29 s after straight where the clips take 0.45 to 0.66 s.
- **The swing is a touch slower** (`swingRateDegPerSec` 125 from 140): read the clips' way, 40 degrees to straight had taken 0.35 s.
- **A slide costs more speed** (`driftDragG` 0.5 from 0.3): at 0.3 a slide on the gas gained 13.6 km/h a second at 150 km/h and 5.3 at 185, and lost 9.4 off it.
- **The arrows steer at highway speed** (`lineWalkDegPerSec`, `lineWalkSeconds`). With the line holding the path where it was, a held arrow slid the car straight on: a 1 s press turned the path 1.4 degrees the wrong way once it was over, and a 2 s one moved the car 2.5 m. A key or a phone's arrow has only a tap and a slide to steer with, so the line now walks toward the side the nose is out on.
- **The slide lands softly** (`angleResponseSeconds` 0.2, `driftYawResponseSeconds` 0.07, from 0.16 and 0.09): the nose came back 1.3 degrees past straight on letting go, the car followed it, and a slide gave back the direction it had gained. The clips' slides land softly too.

Steering with the arrows after it, from 150 km/h on full gas (press right, then nothing for 2 s; measured from the car's own direction when the press begins):

| Press | Nose | Path turned, 2 s on | Across, 2 s on |
|---|---|---|---|
| 0.1 s (a tap) | 0° | 0.7° | 1.1 m |
| 0.2 s | 6° | 1.8° | 2.8 m |
| 0.35 s | 20° | 1.8° | 3.1 m |
| 0.6 s | 29° | 2.1° | 4.0 m |
| 1.0 s | 37° | 2.5° | 5.6 m |
| 2.0 s | 41° | 3.7° | 10.0 m |

After it, same harness: six even 1.2 s holds from 150 km/h get 6.1 m across toward the first slide's side and are coming back (4.3 m at the end; 1.4 to 2.5 m before the arrows could steer), a 3 s hold goes 6.4 m across and gains 3.6 km/h a second, the lever's 360 from 80 km/h takes 1.8 s with 52 km/h left and finishes at 720, and a town slide from 50 km/h turns its path 49 degrees. The rows further down that give angles at times, and the feels' table, are the first pass's: a few hundredths of a second and a few metres out against these.

The weave's variants on this build, same harness from 150 km/h on full gas (the older feels were not re-run: nothing in them changed):

| Feel | Slide held 3 s | Six even 1.2 s holds, furthest across | 1 s press: path turned, across 2 s on | 3 s hold: across |
|---|---|---|---|---|
| Weave (`main`) | 41° | 6.1 m | 2.5°, 5.6 m | 6.4 m |
| Weave Carve (`carve`) | 41° | 10.6 m | 5.1°, 10.7 m | 11.4 m |
| Weave Wild (`wild`) | 52° | 6.9 m | 2.6°, 5.6 m | 6.1 m |

Still different from the clips, and left: a weave held flat on the gas climbs (150 to 238 km/h over six holds), because the clips' driver lifts or brakes into about half the slides and a key cannot; the Kamri pulls harder on a straight than the clips' cars above 150 km/h (the engine's, not the slide's); the clips' camera sits closer and lower (CLOSE is the nearest view); there is no traffic. Keyboard steering does nothing on a device with a touch screen while the touch controls are up (they claim the steering), which is how it was before.

A lesson from the test itself: the harness's reset had been setting the car down inside the road (the Kamri's chassis rests 3.6 studs above it; `PivotTo` at 3 studs sprang it up and sometimes left it a few degrees crooked, at 1.5 studs it threw it 29 studs into the air). Runs that "went 12 m across one time in three" in the first pass were partly that. Set it down at 3.7 studs and measure sideways travel from the car's own direction when the inputs begin.

What the tune before did against that (the feel "hajwala" now): 55 degrees, 1.0 s across, 0.7 s to straighten, a flat angle once there, and a left-right-left that left the road (below). Four laws were added to `Arcade.luau`, each off for a feel that leaves its number neutral:

- **The swing has a pace** (`swingRateDegPerSec`): sliding, the nose closes on its angle no faster than this, so across is one even sweep. A spin (past `finishTurnFromDeg`) comes round at `spinRateDegPerSec` instead.
- **The angle opens while held** (`angleStartShare`, `angleBuildSeconds`): a slide lands at that share of `driftAngleDeg` and opens to all of it, timed from when it lands. A swing across lands shallower still (`flickDipShare` of `driftAngleDeg` less, fading over `flickBuildSeconds`).
- **The thrown wheel lets go at once** (`slideAtSteer`): the tyres no longer hold `gripG` for the first third of a second of a slide, which bent the path 4 degrees its way before it began.
- **The line** (`lineG`, `lineFullDeg`, `lineForgetSeconds`, `lineGripForgetSeconds`, `lineSlowKmh`, `lineFastKmh`): sliding at highway speed, a push square to the path against however far the path has turned since the slide began. It reads the car's real direction of travel (`courseDeg`), because half of what bends a slide on full gas is the engine pushing along the nose. Off under `lineSlowKmh`: a slide in town still takes its corner. The line itself walks toward the side the nose is out on (`lineWalkDegPerSec`, forgetting over `lineWalkSeconds`), which is how a held arrow steers the car at highway speed.

The camera's part is in `camera.profiles` (`driftSwing` 0.85 gripping and sliding; the drift profile sits where normal does), and the older feels keep the camera they had.

Measured on the Kamri (front drive), Play, the harness with the keyboard's steer ramp (4/s out, 8/s back), full gas, 2026-11-27, first pass (before the test above moved four numbers). Nose angles are off the path; "across" is how far the car got sideways from where the inputs began.

| Input | Weave (the tune) | Hajwala (the tune before) |
|---|---|---|
| From 150 km/h, hold left 1.2 s | 8° at 0.3 s, 23° at 0.5 s, 31° at 0.7 s, 37° at 1.0 s, 39° at 1.2 s | not run on the car; the laws alone on a flat road: 2° at 0.3 s, 8° at 0.5 s, 17° at 0.7 s, 38° at 1.0 s, 49° at 1.2 s |
| ...then right for 1.2 s | 39° left at 1.3 s, through straight at 1.65 s, 25° right at 2.0 s, 35° at 2.4 s; yaw peak 137°/s | +50° to -53° in 1.0 s from 100 km/h (2026-11-06); yaw peak 157°/s in the six holds below |
| ...then let go (at 2.4 s) | 35° at 2.5 s, 7° at 2.8 s, 1° at 2.9 s, 1° past straight | 46° to 1° in 0.7 s from 100 km/h (2026-11-06) |
| Six even 1.2 s holds from 150 km/h (left first) | 1.9 to 2.9 m across (five runs), path within 2° | 68 m across (a carriageway is 32 m) |
| Four even 1.4 s holds from 130 km/h | 3.2 to 3.5 m (three runs) | not run |
| Hold right 3 s from 150 km/h | 41° held, 3.6 m across, path turned 2° | — |
| From 100 km/h: right 2 s, left 2 s, centred | +41°, -40°, straight; 8.6 m across (the line is still coming in under 130 km/h) | +53°, -54°, straight; 55 m across |
| Full lock held, then off the gas | 40° on the gas, 29° off it; 166 to 152 km/h in 1.5 s | — |
| Steer 0.3 / 0.5 at 100 km/h, gas 0.6 | 1° (clean turn, path 13° in 2.5 s) / 15° | 1° / 1-2° (2026-11-06) |
| A 0.12 s tap at 150 km/h | no slide; 1.4 m across, path 1° | — |
| Lever + full lock held from 80 km/h, gas 0.5 | 360 in 1.7 s at 54 km/h; let go at 3 s, it finished at 720 | 360 in 1.8 s at 55 km/h; finished at 810 |
| Town: full lock 2.5 s from 50 km/h, gas 0.5 | 34°, path turned 49° | 42°, path turned 55° |
| Launch | 0-100 in 3.3 s | 3.3 s (2026-11-06) |

Speed through a weave on full gas: 152 to 241 km/h over the six holds (the Kamri is still accelerating; the clips' cars sit at a steady speed).

Passes on the way: `driftG` 0.8 first, on a misreading of the clips as a lane a swing (on the laws alone one left-right went 26 m across; the clips run on down their lane, so it is 0.3 as it was); no line at all (35 m across in four 1.2 s holds from 150 km/h); the line pushing against a bend summed from its own pushes (23 to 27 m: it could not see the engine's push); the line from 0.3 g and 1.5 degrees forgetting over 6 s (13 m on the four 1.4 s holds from 130 km/h), 0.6 from 2.5 (5 m), 1.0 from 3 over 12 s (this); the bend worked out as the yaw less the change in the nose's angle (one run in three went 12 m: it was out by half the yaw gained each step, which only cancels while frames are all the same length); the line on the slide's own 50 to 110 km/h (a town slide on the gas turned 25 degrees for 49); the swing's pace on a spin too (the lever's 360 took 2.4 s and was down to 33 km/h).

**On branch `drive-test` (2026-12-11; the owner: "let me test drive rework in game so add those variants to the current variants we have on main"):** the feels are main's four (Main, Wide, Snappy, Old tyres) plus drive-rework's two, six in all. `CarConfig.arcade` is main's old hajwala tune again (`steerPathG` 0, `yawBrakeShare` 0, `driftDragG` 0.3), so "Hajwala Old" in the tables below is the feel Main here and is not listed twice; drive-rework's main tune ("Hajwala (main)" below) is the feel Hajwala Control (`ArcadeFeels.CONTROL`: `steerPathG` 0.6, `yawBrakeShare` 0.8, `driftDragG` 0.6), and Hajwala Quick is that with the quicker nose. The numbers in the tables below were measured on drive-rework and were not measured again on this branch; the specs' cases for them pass here. drive-rework's camera views (HAJWALA, HAJWALA LOW, HAJWALA HIGH, CHASE 28) come with it.

Side variants to compare by driving (`src/shared/ArcadeFeels.luau`; Studio's I cycles them, on a phone the top row's DRIFT tab while driving, in any server while `ArcadeFeels.phoneButton` is true (false takes the tab away once a feel is picked), or set the LocalPlayer attribute `ArcadeFeel`). Same harness; "weave" is the six even 1.2 s holds from 150 km/h, "100" is right 2 s, left 2 s, centred from 100 km/h:

| Feel | 100: held / swung | 100: across | Weave: across |
|---|---|---|---|
| Weave (`main`) | +41° / -40° | 8.6 m | 1.9 to 2.9 m |
| Weave Carve (`carve`: `driftG` 0.45, `lineG` 0.5 from 4 degrees) | +41° / -40° | 25 m | 8.3 m |
| Weave Wild (`wild`: `driftAngleDeg` 54, opening over 0.9 s, `swingRateDegPerSec` 120) | +48° / -43° | 9.1 m | 3.1 m |
| Hajwala (`hajwala`: the tune until 2026-11-27, with its camera) | +53° / -54° | 55 m | 68 m |
| Wide, Snappy (variants of Hajwala, as before) | 61° / 40° on 2026-11-06 | not run | not run |
| Old tyres (`arcade.enabled` false) | no slide, then spun out, on 2026-11-06 | not run | not run |

Knobs for feel: wider or tighter slides `driftAngleDeg`; how shallow one lands and how long it takes to open `angleStartShare`, `angleBuildSeconds` (and after a swing across `flickDipShare`, `flickBuildSeconds`); how fast it swings across `swingRateDegPerSec`; how fast it settles `angleResponseSeconds`; how soon a key press becomes a slide `slideAtSteer`, `steerAsk`; how far a slide takes the car across `lineG` (lower = further) and `driftG`; how hard the lever spins it `handbrakeSpinDegPerSec`, `spinRateDegPerSec`; speed kept in a slide `keepSpeed` and `driftDragG`.

Not measured: any car but the Kamri on this tune (the laws are in g and per second, and the tune before held within 4 degrees across six cars); a phone's real frame rate (the spec runs the weave at 20 and 12 frames a second on the laws alone and it holds); a gamepad's part-steer beyond 0.3 and 0.5.

### The tune before (2026-11-06 to 2026-11-27, the feel "hajwala")

Measured on the Kamri (front drive), Play, fixed inputs from 100 km/h (2026-11-06):

| Input | Nose angle | Notes |
|---|---|---|
| steer 0.3 / 0.5, gas 0.6 | 1° / 1-2° | clean turn |
| steer 0.75, gas 0.7 | 36° after 1.5 s | slide |
| full lock, gas 0.7 | 21° at 0.5 s, 47-48° held | speed 100 → 115-117 km/h held |
| full lock then centred | 46° → 1° in 0.7 s | no overshoot |
| full lock, then full the other way | +50° → -53° in 1.0 s, yaw peak 145°/s | the swing |
| lever 0.3 s + full lock, then 0.6 steer | 35°, held 28-34° | |
| lever + full lock held from 80 km/h | 360 in 1.8 s; let go at 443°, it finished at 720° | 80 → 56 km/h by the first 360 |
| full lock 2.5 s from 50 / 75 / 120 km/h, gas 0.5 | path turned 59° / 41° / 21° | sliding grip by speed (`driftGSlow` in town, `driftG` on the highway) |
| reverse, full lock, 3 s | nose within 8° of straight back | reverse never asks past what the tyres follow |
| launch, full gas | 0-60 2.0 s, 0-100 3.3 s | |
| every car, full lock 2 s then full the other way 2 s | held +49 to +50°, swung -49 to -53°, straight after letting go | body roll 3° (Hatch) to 7° (Kruzer 80); half steer slips 1-2° on all; Lekzas (rear), Kruzer 80 and Batrol (all-wheel), Pickup, Hatch, Kamri |

Earlier passes: a single `driftG` 0.3 bent a full-lock slide at 50 km/h only 12°/s, into a town wall sideways (now `driftGSlow` 0.75 under `slowKmh`); `driftG` 0.55 bent a held slide 34 m across the road in 2.5 s (now 0.3: 23 m); `driftDragG` 0.08 let a held slide gain 14 km/h (now 0.3: holds); a flat `steerAsk` 1.7 slid every lane change at 0.3 steer when it was the raw wheel geometry, and crept at 0.7.

Its side variants on 2026-11-06, same inputs (full lock 2 s, full the other way 2 s, centred) from 100 km/h: Main +49° / -51°, 146 km/h after 5.5 s; Wide (`driftAngleDeg` 70, `angleResponseSeconds` 0.55, `driftG` 0.22) +61° / -63°, 138 km/h; Snappy (`driftAngleDeg` 45, `angleResponseSeconds` 0.25) +40° / -41°, 154 km/h; Old tyres +1° (no slide), spun out to ±175°, 88 km/h.

## physical (the drive on Roblox's own wheels; `VehicleSim/Physical.luau`)

Branch `drive-test`, 2026-12-11. The owner: "work on some more variants that use the roblox inbuilt car system but tune it for my purposes of hajwala drifting dont put any limits or anything but just make it really fluid realistic physcis and nice". Roblox has no newer built-in car than `VehicleSeat` plus the physics constraints (checked in the engine reference that day), so this is that: each corner is a real Cylinder wheel on a `CylindricalConstraint` (slides on the suspension axis, spins on the axle) under a `SpringConstraint`, and Roblox's contact friction is the tyre. The engine, the brakes and the lever are the joints' motor torque; steering turns the front joints. The build follows the DevForum guide "How to Implement Vehicle Mechanics Using Constraints" (cylinders not meshes, `FrictionWeight` 100, wheels about twice real weight, the lever as rear motors held at zero).

- **Where it is on:** the feels Physics Raw, Physics Grip and Physics Hajwala (`ArcadeFeels`; the DRIFT tab or Studio's I), and the five front-wheel-drive modes on their own button (`PhysicsModes`; "The front-wheel-drive modes" below). `CarConfig.physical.enabled` is false otherwise.
- **What it reads from the car:** its torque curve, gears, brakes and layout (`drivetrain`), its spring, damper and travel (`suspension`), its mass, wheels and drag (`body`).
- **What it leaves out:** the natl (the two-wheel buttons do nothing in these feels), traction control, the launch grip, every drift assist.
- **A test build:** the wheels are made on the driving client only and removed when the feel changes or the driver gets out. Other players' clients would see the car without them.

| Field | Does | Move it |
|---|---|---|
| `frontFriction`, `rearFriction` | Each axle's grip in g, sideways and lengthways at once (a spinning or locked wheel has none left sideways) | Rear under front: the tail lets go first. Rear over front: planted, only the lever slides it. Over about 1.4 the car can roll: 1.4 / 1.6 rolled onto its side in a 120 km/h lever spin |
| `powerScale` | The engine's torque | Up: quicker, and the rear tyres spin in more gears. At 1 the car spins them in every gear to fifth |
| `casterAlign` | How much the fronts trail toward where the car is going by themselves (0 none, 1 fully); gives way as the wheel is turned | Up: a released slide catches itself. 0: only the driver catches it |
| `steerAtSpeedDeg`, `steerFadeFromKmh`, `steerFadeToKmh` | The lock a full push gives at speed | Down: a held wheel settles at a smaller slide. 38 is the full lock at any speed |
| `handbrakeTorqueNm` | How hard the lever holds each rear wheel | Down: the wheels creep under the lever and keep some side grip |
| `wheelMassKg`, `springScale`, `dampingScale`, `frictionWeight` | The wheel's weight, the car's spring and damper scaled, how much the wheel's friction counts against the road's | Light wheels on stiff springs jitter |
| `brakeScale`, `layout`, `shiftHoldSeconds`, `spinSlipMps` | Foot brake strength, driven wheels (nil = the car's own), the gearbox's wait between shifts, the wheelspin the smoke reads | |
| `shiftOnSpeed`, `downshiftLowerRpm` | The kit's gearbox: shifts by the car's speed (not the wheels', so wheelspin does not shift up), and down when the lower gear would be under this rpm (0 = our own rule) | Kit mode only: true, 5600 |
| `turboKmh`, `turboRechargeSeconds` | Turbo (T): the car and its wheels jump to this speed along the nose; the wait before it works again. 0 = no Turbo | Kit mode only: 171, 1.8 |
| `steerFracPerSec`, `steerReturnFracPerSec`, `steerSpeedFadeKmh`, `steerSpeedMin` | The kit's rack: locks a second out and back, slowed in a line with speed down to `steerSpeedMin` of itself at `steerSpeedFadeKmh` times (1 - min). 0 out = our own steering | Higher = quicker hands |
| `counterSteerAmt`, `counterSteerHands`, `counterSteerFromKmh` | The kit's counter-steer (with its rack only): hands off the wheel, it turns into the slide by the sideways share of the car's speed times this | Higher = straightens harder; 0 = none |
| `counterSteerAngleDeg`, `counterSteerLeadSeconds`, `counterSteerStopDegPerSec2`, `counterSteerHoldDeg` | The kit variations' rack (all 0 = the kit's rule above). The counter-steer reads the slide's angle, full at `counterSteerAngleDeg` and all the way round; where the angle will be `counterSteerLeadSeconds` on; and how far a swing runs before it can be stopped at `counterSteerStopDegPerSec2`. With `counterSteerHoldDeg` the driver's wheel asks for a slide of that many degrees and the rack steers for it | Hold 80, Glide 55; see "The kit variations" |
| `shellMassShare` | Share of the car's mass left in the body's box, the rest in the ballast block (-1 = as the rig built it). Low = easy to turn | Lower = quicker, wilder yaw |

**Measured 2026-12-11** in Studio with the driving harness, the Kamri (rear drive here, 1,612 kg) on the straight. Manoeuvres start at 120 or 130 km/h, the wheel ramped as a keyboard does (4/s out, 8/s back), then hands off for 4 to 5 s on part throttle. Drift is the angle between the nose and the path.

| Tune | Full gas from rest | Half-second flick of the wheel | Wheel held 1.5 s | Lever with full wheel |
|---|---|---|---|---|
| Physics Raw (1.0 / 0.95, power 1, no caster) | 34 km/h at 2 s, then the rear tyres spin and the car loops: 49 km/h best in 16 s | not measured | not measured | not measured |
| Physics Grip (1.1 / 1.25, power 0.5, caster 0.7) | 0-100 in 4.9 s, 171 km/h at 12 s, 1 degree of drift | 3 degrees, straight again in 0.3 s | not measured | 0.8 s: spins through 180 and stops |
| Physics Hajwala (1.2 / 1.0, power 0.6, caster 1, 25 degrees at speed) | 0-100 in 6.1 s, 151 km/h at 10 s, 7 degrees of drift | 38 degrees, 121 km/h kept, still sliding 38 degrees the other way 4 s later | 86 degrees at release, then spins to a stop | 0.4 s: spins through 180 |

Tried and left out: 1.2 / 1.15 with power 0.4 and no caster (0-100 5.8 s; a flick span it to 180); 1.4 / 1.6 with power 0.6 (0-100 3.8 s, rolled over in the lever spin); 1.15 / 1.05 with power 0.7 (looped on the launch); 0.75 / 0.7 with power 0.45 (25 degrees of drift on the launch, 84 km/h in 10 s: with little grip the engine spins the tyres at any useful power). Physics Grip's row was measured before the lock-at-speed and the caster's giving way to the hands were added; neither acts in those runs' steering phase.

**What the numbers say.** Roblox's friction is a plain coefficient: a tyre pushes with all it has at any slip angle, with no gentle build-up and no damping as a real tyre gives. So the car is either planted (rear over front) or, once the tail is out, keeps turning until the driver stops it. Nothing here holds a slide for the driver the way the arcade feels do; the harness does not countersteer, so whether a person can hold these slides is the owner's call by driving.


### The front-wheel-drive modes (`PhysicsModes`; the top row's FWD tab, or J)

Branch `drive-test`, 2026-12-12. The owner, of the three feels above: "nah none of these really hit review all the footage from the other games and give it another go. needs to be way faster way looser at the back FWD mimiking real hajwala. scan all forums for advice on it and make some completely fresh modes - put a sepperate button for these ones". Five modes on the same real wheels, on their own button: off, then each in turn (`PhysicsModes.order`; the LocalPlayer attribute `PhysicsMode`). While one is on the DRIFT tab's feel is not read.

**What was reviewed.**
- **The hajwala game's recording** (`ScreenRecording_11-04-2026`, 35 s, read at 3 frames a second): the car swings from straight to side-on in about 0.6 s, rides side-on for 2 to 3 s, comes back in about 0.6 s, never goes past side-on into a spin, and its speedometer stays between 100 and 117 through all of it (92 once, after 3 s side-on across the sand).
- **The other recordings:** the two of 11 November are other games' menus and stores with straight-line driving only; the three in `ig_vids/` are the sim clips already measured for the weave (TUNING.md "arcade").
- **Forums.** DevForum drift threads: low friction on the wheels that slide (0.45 is the number given), a low centre of mass, more engine; friction 2 with FrictionWeight 100 is "zero drift". Sim forums on front-drivers (GTPlanet): the rear on the least grip it can have, the slide started by lifting or the lever, held with the fronts on the gas. Real tafheet: the main move, tanteel, is slide after slide caught on opposite lock at 160 to 260 km/h.

**What they are built on, beyond the three feels.**
- **Front-wheel drive** whatever the car's own layout (`layout = "FWD"`), fronts at 1.6, rears at 0.45 or 0.3, the engine at 1.6 times.
- **Fronts that swivel** to face the way the car travels, at any angle (`casterMaxDeg` 180), with the hands turning them from there (`casterHands` 1). At a real lock the fronts drag sideways past about 60 degrees, harder than the rears, and the car swaps ends and stops (FWD Real keeps that). Swivelling, they never drag and the engine always pulls down the road, so a slide keeps its speed and a held wheel holds an angle. This is the one thing in them a real car does not have.
- **The slide damper** (`yawDampNms`, `yawDampFreeNms`): a torque against the nose turning relative to the way the car travels. It reads no angle and aims at none. Roblox's friction has nothing that slows a swinging tail; this sets how fast the tail swings on a held wheel and stops it on a released one.
- **Two fixes that also reach the three feels** (not re-measured on them): the gearbox reads the road's speed under the driven wheels (it read the body's forward speed, which is far less in a deep slide, and sat on the limiter of too low a gear); the caster keeps working side-on (it read the nose's forward speed, which is nothing at 90 degrees).

| Field | Does | Move it |
|---|---|---|
| `yawDampNms` | The damper while the wheel is turned, Nm per rad/s | Down: a quicker swing and more angle per touch. Up: slower and smaller |
| `yawDampFreeNms` | The damper with the wheel let go (0 = the same as turned) | Up: the tail settles with nothing over. Down toward `yawDampNms`: it wags |
| `yawDampFromMps`, `yawDampFullMps`, `yawDampPathSeconds` | The speeds it fades in between; how long the direction of travel is smoothed | |
| `casterMaxDeg` | How far the trail may turn the fronts | 38: a real car, spins past its lock. 180: they swivel |
| `casterHands` | 0: the trail gives way to the hands. 1: the hands turn the wheels from where the trail has them | |
| `rearFriction` | The tail's grip | Down: more angle per touch, a slower return |
| `frontFriction` | The nose's grip, and the launch (front-drive is all front grip) | 2.0 was quicker off the line (132 km/h at 5 s against 112) and spun the car on a one-second hold |

**Measured 2026-12-12** in Studio with the driving harness, the Kamri on the straight, full gas throughout, the wheel ramped as a keyboard does (4/s out, 8/s back) and held left for the time given, then let go. Launch, every mode: 0-100 in 4.5 s, 0-200 in 9.1 s, 251 km/h at 12 s, dead straight. Angles in degrees; "over" is how far the tail goes past straight on the way back, and again after that.

| Mode | 0.5 s hold from 112 km/h | 1 s hold from 112 | 3 s hold from 112 | 1 s hold from 187 |
|---|---|---|---|---|
| FWD Glide (rear 0.45, damper 10,000) | 35, straight 0.7 s after, 3 over | 64 at 1.2 s, straight 0.8 s after, 5 over | holds 70, speed 101 at its least | 66, 12 over then 15 |
| FWD Loose (rear 0.3, damper 6,000 turned / 10,000 let go) | 50, straight 0.8 s after, 5 over | 88, straight 1.1 s after, 10 over | holds 89, speed 105 | 93, 15 over |
| FWD Whip (rear 0.3, 2,500 / 10,000) | 65, straight 1.0 s after, 8 over | 113, straight 1.5 s after, 18 over | holds 113, speed 105 | 120, 12 over |
| FWD Pendulum (rear 0.3, 5,000 at all times) | 60, then 31 over and 30 again, calm after 3.2 s | 94, then 34 and 29 | holds 94, speed 105 | 100, then 31 and 24 |
| FWD Real (rear 0.45, 10,000, lock 38 from the nose) | 35, straight 0.7 s after, 3 over | goes past its lock to 115, speed down to 36 | not measured | not measured |

- **Speed through a slide:** never under the speed it started at in the half-second and one-second holds of the four swivelling modes; every one ended its 4 s after the slide between 184 and 196 km/h.
- **Where the car goes:** a half-second hold moved it 23 to 32 m to the side over the next 4 s; a 3 s hold carved 133 to 146 m. A 0.15 s tap in Glide: 6 degrees of slide, 9 m across in 3 s.
- **Left then right, a second each (Glide):** 63 degrees left, through straight 1 s into the right hold, 20 the other way, straight; the car ended 10 m from its line.
- **The lever, 0.4 s with full wheel (Glide):** 37 degrees, straight 0.7 s after. No more than the wheel alone does.
- **Body roll:** 5 to 7 degrees in all of these; 21 in an earlier 3 s hold from 187 km/h in Glide's tune.
- **Against the recording:** the hold side-on and the kept speed are there (Loose, Whip, Pendulum). The swing is slower: 1.1 s to side-on against about 0.6 s.

Not measured: any car but the Kamri, a person driving (the harness holds the gas flat and does not countersteer), the phone's buttons, the brake in a slide, two cars touching. The natl buttons do nothing in these modes, as in the three feels.

### The recordings' modes (`ClipModes`; the top row's CLIPS tab, or N)

The owner, 2026-12-12, after the front-wheel-drive modes: "again no good. please look at all the videos i have uploaded to this folder and create a drift mode for each type i uploaded". Off, then each in turn; while one is on, the arcade feel and the front-wheel-drive mode are not applied. All four are tunes of the arcade drive (`CarConfig.arcade`) with their own chase-camera numbers.

What the six recordings show, read frame by frame that day (strips at 1 to 10 frames a second):

| Recording | Kind of driving | Read off it |
|---|---|---|
| `ScreenRecording_11-04` (repo root): a Roblox hajwala game | Side-on slides both ways | Straight to side-on in 0.5 s at an even pace; held there 0.5 to 2.5 s (opening past 100° on the long hold); side-on one way to side-on the other in 1.0 s; 100 to 115 km/h throughout (side-on on tarmac: within 5 km/h a second either way; on sand 115 to 92 over 2.5 s); the road keeps its place in the frame and the car stays centred, so the camera is behind the way the car travels |
| `ig_vids/` (three clips): a sim car in highway traffic | Shallow slides thrown one way and the other | Measured 2026-11-27 to 12-05 (drive-system notes): about 22° (one car) and 31° (the other) in the frame, across in 0.65 s, 155 to 180 km/h, the car running on down its lane |
| `ScreenRecording_11-11 15-10`: a Roblox night street racer | Grip, the tail out in bends | No drifts as such. About 30° of tail in a bend, the car going round it; 102 to 76 km/h through the sharpest bend in about a second, back to 100 in about 5 s |
| `ScreenRecording_11-11 15-17`: a Roblox city driving game | Planted | A junction at 90 km/h with a little tail (92 to 85 km/h), then straight to 155 km/h. Most of the recording is menus |

| Mode | What it sets (beside the main tune) |
|---|---|
| **Hajwala Game** | `driftAngleDeg` 110 opening from 0.84 of it over 1.5 s held; an even swing (`swingRateDegPerSec` 220, `angleResponseSeconds` 0.15, `yawBrakeShare` 0.8 to land it); a half-pressed wheel throws it (`slideAtSteer` 0.5); side-on keeps speed and path (`scrubShare` 0, `driftDragG` 0, `driftG` 0.06, `keepSpeed` 1); `steerPathG` 0.35 so a short press moves the car over; camera behind the path (`driftSwing` 1, `swingMaxDeg` 135) |
| **Cut-Up** | The weave as last measured against the clips (2026-12-05): `driftAngleDeg` 34, `swingRateDegPerSec` 65, `steerPathG` 0.55, `driftDragG` 0.9, camera turning with the nose (`noseLook` 0.4) |
| **Street Racer** | Only the full wheel steps the tail out (`slideAtSteer` 2, `steerAsk` 2.6), to `driftAngleDeg` 30; the slide's path follows the nose (`driftG` 0.8) and costs speed (`driftDragG` 2.0) |
| **City Grip** | `gripG` 1.2, `steerAsk` 1.6, `driftAngleDeg` 18, `driftG` 0.95: the wheel alone asks for little more than the tyres give; the lever slides it |

Two numbers were added for them: `arcade.scrubShare` (how much harder the tyres bite past 60°; 0.5 is what the drive always had) and `camera.swingMaxDeg` (the camera follows the path only while the nose is within this of it; 90 is what it always was, and at 90 Hajwala Game's camera came round to the nose, 56° off the path 1.2 s into a held slide).

Measured 2026-12-12 with the harness: the Kamri, full gas, the wheel ramped as a keyboard's (4/s out, 8/s back), times from the press.

| Hajwala Game, from 100 km/h | Recording | Game |
|---|---|---|
| Wheel held: first movement to side-on | 0.5 s | 0.45 s (moves 0.23 s after the press, 80° at 0.67 s) |
| Held side-on | about 90°, past 100° on a long hold | 95° at 1 s, 98° at 1.5 s, 104° at 3 s |
| Side-on to side-on the other way | 1.0 s | 1.0 s (98° to 92° the other way) |
| Speed while held side-on | within 5 km/h a second | loses 7 km/h a second (123 to 110 over 1.8 s) |
| Let go: back to straight | 0.5 s (through to the other side) | 0.6 s, nothing over |
| Camera off the path, car's place across the screen | behind the path, centred | 3° at most, 0.49 to 0.51 |
| 3 s hold: path | walks off the road onto the sand in 2.5 s | course turns 34°, 42 m across by 4.2 s |
| 0.3 s press | not in the recording | 34°, straight again, 5 m across |
| Right 0.5 s, beat, left 0.5 s | not in the recording | 79°, then 63° the other way, 5 m across, course 0° |

| Other modes | Game |
|---|---|
| Cut-Up, 160 km/h: right 0.5 s, beat, left 0.5 s | 22°, then 22° the other way, 1 m across, course 0°; first movement 0.3 s after the press |
| Cut-Up, 160 km/h: wheel held 1.5 s | 33°, course turns 15°, camera 10° off the path toward the nose |
| Street Racer, 100 km/h: wheel held 1.5 s | 30° of tail, course turns 25°, speed 127 to 121 km/h while it slides on full gas (gaining about 30 km/h a second before it) |
| Street Racer, 100 km/h: right 0.5 s, beat, left 0.5 s | 8° and 5°: it grips; 14 m across |
| City Grip, 90 km/h: wheel held 1.5 s | 17° of tail, course turns 33° |
| City Grip, 90 km/h: right 0.5 s, beat, left 0.5 s | 5° and 3°; 11 m across |
| City Grip, 90 km/h: lever 0.6 s with the wheel held 1 s | 49° |

Not like the recordings: the Kamri gains speed far quicker than any of the recorded cars (100 to 160 km/h in 3 s on full gas; the street racer's car takes about 5 s for 76 to 100), so Street Racer loses little speed unless the foot comes off, and the hajwala game's car tops out near 115 km/h where ours runs on to 240. The modes change how the car slides, not its engine. Not checked: a person driving them, other cars, the phone's buttons, the lever in Hajwala Game beyond one run (95°, the same as the wheel), the tab's look on screen.

### The kit mode (`ClipModes.kitHajwala`, "Kit Hajwala"; seventh on the CLIPS tab, Turbo on T)

The owner, 2026-12-12, after the four recordings' modes ("again are not great"): "please reffer to the latest screen recording ... footage from drifting in one of roblox's most popular hajwala games right now. please analyse it and see what they are using what base what tweaks what settings etc and try to replicate it exactly. remove all previous bias while building this one out." The recording is `ScreenRecording_12-12-2026 00-54-35_1.mov` (repo root, untracked; 45.5 s at 60 frames a second), read frame by frame: the dash's gear, km/h and rpm on every frame, the arrow buttons' pressed state, and the car's angle to its path.

**What their game is built on.** The dash is the A-Chassis kit's (gear, km/h, rpm, a tach bar, Horn / Automatic / TCS / ABS / Exit), and the numbers on it are the kit's stock gearbox. A-Chassis drives each wheel with a motor on a Roblox cylinder and leaves the grip to Roblox's friction; our physical drive (`VehicleSim/Physical.luau`) is the same build, so this mode is that drive set up as the recording reads, not the arcade drive. Nothing of the kit's code is in the repo (it is MPL 2.0; its public source was read to learn the stock values).

| What | Read off the recording | Kit stock | So |
|---|---|---|---|
| Gear ratios | 51.5 rpm per km/h in first, 32.7 in second: 1.575 apart | 3.927 and 2.454: 1.60 apart | Stock ratios |
| Final drive | First runs to 146 km/h at the limiter, second to 229 | Far shorter | **Changed: much taller** |
| Limiter, shifts | 7,500 rpm; 2 to 1 at 108 km/h (5,600 rpm in first) | Redline 7,500; shift 7,000 less 1,400 | Stock, automatic in the kit's "Speed" mode |
| Driven wheels, grip | Launch on spinning wheels 14.5 km/h a second (4.0 m/s²); 184 km/h held through an 80° slide | AWD; a kit wheel keeps the part's friction (0.3, weight 1), which on asphalt (0.8, weight 0.3) Roblox makes 0.415 | Stock AWD, stock wheels: 0.41 g on four tyres is that launch |
| Traction control | Wheels sit on the limiter in every slide | TCS on | **Off, or not limiting** |
| Steering lock at speed | A 0.43 s press at 185 km/h swings the car 80° | Fades to a quarter (9.5°) by 195 km/h | **Changed: no fade** (with the fade the same press did nothing here) |
| Rack, counter-steer | No yaw for 0.28 s after a press; hands off, the car straightens | 3 locks a second out, 6 back, slower with speed; counter-steer 100% | Stock |
| Weight | Straight to 200° a second in under half a second | A car-sized weight block, 22 kg wheels | **Changed: the weight sits in a small block** (a car-sized block cannot turn that fast on 0.41 tyres) |
| Turbo | 85 to 171 km/h between two frames; the bar refills in 1.8 s | None | **Added by them** |
| Camera | Behind the way the car travels, not its nose, through 2 s side-on; no zoom | The kit has none of its own | Theirs |

**What the mode sets** (`ClipModes.kitHajwala.over`; the fields are in the `physical` table above): AWD at 47% front, both axles 0.41, full 38° lock at every speed, the kit's rack and counter-steer (`steerFracPerSec 3`, `steerReturnFracPerSec 6`, `counterSteerAmt 1`), the kit's shift rule (`shiftOnSpeed`, `downshiftLowerRpm 5600`), Turbo to 171 km/h with a 1.8 s recharge, the weight in the ballast (`shellMassShare 0.02`) and 22 kg wheels, the stock ratios on a 1.933 final drive (the Kamri's wheels are 0.391 m), the car's 1.6 times engine off, a torque curve read off the recording's pulls for the Kamri's 1,772 kg, no air drag, and a camera that follows the path (`driftSwing 1`, `noseLook 0`, no speed zoom).

**Measured 2026-12-12**, the Kamri on the highway with the harness. The two slides replay the recording's own presses on its clock, as raw left and right like its arrow buttons; nobody steers by what the car does, so the later part of each run drifts from the recording as any replay would.

| What | Recording | Game |
|---|---|---|
| Launch, full throttle | 0 to 82 km/h at 14.5 km/h a second | 0 to 81 in 6.2 s: 9.5 a second for the first 2 s, 14.0 after |
| Rpm on the launch | Gripping 1,100 to 1,741 at 19 to 34 km/h; lets go at 1,850; on the limiter from 46 km/h | 1,270 at 24 km/h, 1,579 at 30; on the limiter from about 47 |
| Turbo | 85 to 171 km/h at once, second gear, 176 km/h 0.4 s later | To 171 and second gear, 173 km/h 0.5 s later |
| Second gear, straight | 10 to 11 km/h a second | 10 km/h a second (167 to 202 in 3.5 s) |
| 2 to 1 on the brakes | 108 km/h | 107 km/h |
| Slide A (185 km/h; left 0.43 s, then right held 1.07 s): angle 0.5 / 0.7 / 0.9 / 1.1 s after the press | 25° / 55° / 70° / 80° | 14° / 44° / 69° / 90° |
| Slide A: peak, and when it comes back through straight | 80°, held 0.5 s; straight 1.95 s after the press, on to 65° the other way and held | 107°; straight 3.1 s after the press, no swing the other way |
| Slide A: speed through it | 184 to 185, then up to 192 | 186 down to 175 |
| Slide B (199 km/h; left 0.51 s, right held from 1.06 s): angle 0.6 / 0.8 / 1.0 / 1.2 s after the press | 40° / 65° / 80° / 90° | 35° / 56° / 73° / 87° |
| Slide B: held side-on | About 90° for 1.4 s | 87° to 94° for 0.6 s (over 70° for 1.0 s) |
| Slide B: speed lost | 196 to 177 | 200 to 192 |

**Where it differs.** The turn-in is theirs within about 10°; the car then swings further in slide A and comes back later (the recording's car is back and sliding the other way while ours is still returning), and it holds side-on for a shorter time in slide B. The first 2 s of the launch are slower. Not built: the Turbo button on the phone (T on the keyboard only), their "Stop" button, the limiter's bounce, TCS and ABS. Measured on the Kamri only, and no person has driven it.

**Tried on the way** (each replayed against slide A or B):

| Setup | Result |
|---|---|
| The car's 1.6 times engine left on | Wheels spin in second on the straight; no steering response; the recording's hook up |
| Kit stock lock (9.5° at speed), 50% front | The 0.43 s press does nothing: 0° throughout |
| Stock split, 40% front | The 0.3 s tap before slide A starts a slide the wrong way (-39°) |
| 50% front, counter-steer 1.6 | Slide A within 17° on average, speed 181 to 187 through it, caught at -58°; slide B only reaches 35° |
| 45% front | Slide B closest (side-on 1.4 s, 200 to 183 km/h); slide A's tap starts a -20° slide first |
| Wheels 12 kg | Over-rotates: 127° in slide A |
| Wheels 40 kg, more weight in the shell | Turn-in at half the recording's rate |
| Front-drive, 0.8 front and 0.6 rear | Slide A's angles within 15° on average, but 15 km/h lost in it (the recording loses none) |

**Knobs** (`ClipModes.kitHajwala.over`, or live through `DriftLab`): `drivetrain.frontShare` (lower = the tail steps out more readily and stays out longer); `physical.counterSteerAmt` (higher = straightens harder hands-off and catches the return sooner; lower = slides hang longer); `physical.wheelMassKg` and `shellMassShare` (lower = turns quicker and further); `frontFriction` / `rearFriction` together (the launch and how much speed a slide costs); `turboKmh`.

### The kit variations (`ClipModes.kitHold`, `kitGlide`, `kitSpin`; fourth to sixth on the CLIPS tab, Turbo on T)

The owner, 2026-12-12, of the kit mode: "closer but still not great, stick with the a chasis but create some more unique non biased modes for this type of hajwala gameplay. make it as satisfying and rewarding as possible and do any forum research or anything you want make a couple perfect variations". Each one is the kit mode (its gearbox, all-wheel drive, Turbo, weight block and camera) with a few numbers over it.

**What was wrong with the kit mode**, measured under fixed presses at 185 km/h (the tables below): a wheel held 1.6 s span the car round for good, a 0.45 s press wagged back the other way and had not settled 4 s later, and the slide was slow to start (6° half a second into a press). Two causes:
- The kit's counter-steer only works with the hands off, and it reads the sideways share of the speed, which fades again past side-on. Nothing stops a held wheel, and nothing catches a car that has gone past side-on.
- A sliding car's front tyres only steer it by pulling along the way they point; sideways they drag the same whichever way they are turned. So the turning is slow to start and slow to stop, and past side-on (the fronts rolling backwards) there is little of it.

**What the three do.** The rack is given the slide's angle to steer by (`counterSteerAngleDeg`), where the slide is heading (`counterSteerLeadSeconds`) and how far a swing runs on before it can be stopped (`counterSteerStopDegPerSec2`).
- **Kit Hold:** the wheel asks for the slide (`counterSteerHoldDeg 80`). Held, the car rides side-on; let go, it straightens; the other key swings it across. It cannot be spun. Lighter wheels (12 kg), a third more grip (0.55) and the engine up by the same third.
- **Kit Glide:** the same rule on the kit's own car (0.41 tyres, its engine, 22 kg wheels), asked for 55°. Slower swings, and no speed lost in them.
- **Kit Spin:** the wheel turns the car as in the kit and keeps turning it while held: 1.6 s of wheel is one full turn, 3 s is two. Hands off, the rack catches the car at the next straight from any angle. Hold's car.

**The same presses in each** (Kamri, harness, keyboard's steer ramp, throttle held, from 185 km/h, 2026-12-12; angles are the slide's, speeds are start > lowest > 4 to 6 s later):

| Press | Kit Hajwala | Kit Hold | Kit Glide | Kit Spin |
|---|---|---|---|---|
| Tap, 0.25 s | 12°, straight after 1.3 s | 30°, straight after 0.7 s | 13°, after 0.6 s | 22°, after 0.6 s |
| Press, 0.45 s | 29°, then 18° the other way, still 15° out at 4 s | 56°, straight after 1.2 s | 28°, after 1.0 s | 56°, after 1.3 s |
| Hold 1.6 s: slide at 0.5 / 0.75 / 1.0 / 1.5 s | 6° / 19° / 34° / 77° | 30° / 58° / 81° / 90° | 11° / 29° / 44° / 62° | 27° / 54° / 88° / 189° |
| Hold 1.6 s: then | Goes round for good (448° at 5 s) | Peaks at 92°, straight 0.7 s after letting go | Peaks at 64°, straight 0.9 s after | One full turn, done at 2.4 s, and stays straight |
| Hold 1.6 s: speed, km/h | 185 > 155 > 158 | 185 > 176 > 215 | 185 > 185 > 213 | 185 > 165 > 208 |
| Hold 3 s | Goes round for good (422° at 6 s), 185 > 149 | Rides at 76 to 93° for 2 s, straight 0.8 s after; 185 > 162 > 199 | Rides at 51 to 63°, straight 0.7 s after; 185 > 180 > 208 | Two full turns, straight at 4 s (ran 43° past, came back); 185 > 157 > 199 |
| Right 0.9 s, left 1.1 s, right 1.1 s | 82°, still 79° at the end of the left press, -39° two seconds after the last key | 83°, across to -60°, back to 77° (ran on to 101° after letting go), straight 1.0 s after; 185 > 182 > 215 | 53°, -50°, 28°, straight 0.9 s after; 185 > 185 > 221 | 146° and no swing back: straight 1.6 s after; 185 > 134 > 161 |
| Hands off, 3 s | 0° | 0° | 0° | 0° |

**At other speeds** (the same press and hold; Turbo lowered to 95 km/h for the first; the second is in third gear, where the engine pushes less):

| | Kit Hold | Kit Glide | Kit Spin |
|---|---|---|---|
| 100 km/h, press 0.45 s | 67° | 44° | 77° |
| 100 km/h, hold 1.6 s | 45° at 0.5 s, peaks at 89° | 27° at 0.5 s, peaks at 61° | One turn by 2.0 s |
| 233 km/h (Glide 218), press 0.45 s | 32° | 13° | 27° |
| 233 km/h (Glide 218), hold 1.6 s | 17° / 33° / 55° / 93° | 5° / 12° / 21° / 44°, peaks at 60° | One turn by 3.1 s |

**Launch** (throttle only): Hold and Spin 0 to 100 km/h in 5.5 s and 141 km/h at 8 s; Glide 7.5 s and 107 (the kit mode's). All three within 0.2 m of their line at 8 s. In reverse gear the wheel is the driver's (the slide reads 180° there): Hold backed up to 130 km/h in 9 s within 0.2° of straight.

**Where they fall short.**
- **The car leaves its line.** In a slide the engine pushes the way the nose points, so the path turns that way: 5 s after the start of a 1.6 s hold the car is 40 to 47 m to the side in Hold and Glide (the carriageway is 32 m wide), and about 20 m after Spin's full turn. Sliding the other way brings it back; holding one side takes it off the road.
- **Spin has no swing back past side-on.** The other key pressed with the car past 90° does little (the row above); the way out is on round.
- **Third gear is lazier.** Above 208 km/h each mode turns in about half as fast (the table above).
- **Not checked:** by hand (no person has driven them), on any car but the Kamri, on a phone (Turbo is the T key only), or by eye (no screenshots; the 12 kg wheels' ride was read as vertical speed, 0.06 m/s RMS against the kit mode's 0.02).

**Tried on the way** (same harness, same day):

| Tried | Result |
|---|---|
| The kit's counter-steer left on under a held wheel (`counterSteerHands 2`, `counterSteerAmt 1.3`) | Held the car near 80° for 1.5 s, then every return swung wider (34°, then 74°) |
| The same by angle with a 0.4 s lead | Held 88 to 106° and did not spin, but took 1.5 to 2 s to come back straight |
| 58% and 65% of the torque to the front | Catches came back from 65° and from 142°, but a 0.45 s press did nothing (2°) |
| A centre differential lock | No difference (30° / 62° / 83° / 90° without, 35° / 64° / 84° / 90° with); taken out again |
| A taller final drive with a 1.76 times engine, so the wheels spin to 400 km/h | A held wheel turned the car 17° |
| 12 kg wheels alone, on the kit's car | 80° one second into a hold (kit's car 58°) |
| 0.55 tyres and the engine up a third alone | 70° |
| A 50° lock for 38° | 60°: no gain, so the lock stays 38° |
| `counterSteerStopDegPerSec2` 300 for 450 (Hold) | The swing across was slower (-30° for -49°, 1.1 s after the other key) and stopped no cleaner |
| The rack's rule from 10 km/h (the kit's own start) | 3.6° of turn in the first second of a launch; 13 m off line by 142 km/h. From 40 km/h: 0.1 m |

**Forums.** The DevForum's kit threads name three levers for a drift tune and give no numbers: the wheels' own friction (their `CustomPhysicalProperties`), a weight block, and a little drive to the front wheels so a counter-steer has something to pull with. The last is what these modes lean on. The encyclopedia's account of tafheet is the car thrown left and right across a wide highway at speed (aksiyat), which is the press, other key, press row above.

**Knobs** (each mode's block in `src/shared/ClipModes.luau`, or live through `DriftLab`): `counterSteerHoldDeg` (the angle a held wheel rides at); `counterSteerStopDegPerSec2` (higher = faster swings that run past more; lower = slower, cleaner); `frontFriction` / `rearFriction` with `drivetrain.powerScale` kept in step (more = snappier and a quicker launch, and the car leaves its line faster); `wheelMassKg` (lower = quicker to start and stop turning); `steerFracPerSec` (the rack's own speed); for Spin, `counterSteerAmt` over `counterSteerAngleDeg` (how early the hands-off catch is at full lock).

### The tap modes (`ClipModes.kitTap`, `kitTapWhip`, `kitTapCalm`; the first three on the CLIPS tab, Turbo on T)

The owner, 2026-12-12, of the kit variations: "u are showing too much bias and incluence from our other modes we made before with the rubber banding etc. i want you to create some new ones with no influence from our previous desisions. just based on the a chasis and the ScreenRecording_12-12-2026 00-54-35_1.mov video. look at not only the car but also how the left/right steering is being tapped to see how it actually works so you can do a better job replicating it."

Nothing of ours is in these three: no rack that reads the slide's angle, no hold, no catch. Each is the kit mode's car with the kit's own steering and a few of the kit's own numbers changed.

**How the arrows are used in the recording** (9.4 to 27.2 s, all in second gear at 150 to 200 km/h, the engine at 7,000 to 7,440 rpm, on or near its limiter, whenever the car is sliding):
- The player feathers the arrows: runs of 0.08 to 0.12 s taps with 0.05 s gaps, about six a second (12 right taps at 14.4 to 16.2 s, 7 left at 16.7 to 18.0 s, 11 left at 23.3 to 25.1 s). Long presses are rare: 0.3 to 0.5 s to throw the car, 1.1 and 1.75 s to bring it back from side-on.
- In the kit a pressed arrow is the whole ask at once and a released one is none; the only ramp is the rack (3 locks a second out, 6 back, both times 0.6 above 104 km/h, eased into the last of the turn). Between taps the kit's counter-steer asks for the sideways share of the car's speed, so a run of taps against a deep slide is the same ask as a held arrow.
- Ours ramped the ask before the rack (4 a second on the keys, 4.5 on the phone's buttons, then 8), so a 0.1 s tap reached the rack as 0.4 of an arrow. `physical.rawArrows` sends the keys and the phone's arrows to the rack as pressed. Checked on the input code: one frame of a key is 1.000 with it on, 0.067 with it off. The phone's buttons and a real key press were not tried in play (the Studio tool's key presses did not reach the game).
- What the car does: a 0.32 s arrow puts the nose 22 degrees out and it stays there hands off; 0.43 s of the other arrow swings it through straight to 85 degrees the other way in half a second; the first arrow, held, stops it there and brings it back through straight 1.5 s later and 57 degrees out the other side, where light taps hold it. The swings look like a pendulum's: 80 to 90 degrees each way, 1.5 to 2.9 s from one crossing of straight to the next, 178 to 192 km/h throughout sequence one.

**Method.** The recording's presses (27 in 9.4 to 19.4 s, 18 in 19.3 to 27.2 s) were played into the car at the recording's speed, on its clock, and the slide's angle read every 0.1 s against the recording's (by eye off the frames, good to about 10 degrees). About 90 settings were tried this way. Two things limit it. The same car on the same presses differs from run to run (first swing 78 to 106 degrees over five runs), and once our car is 20 degrees from the recording's, the recording's next press no longer suits it, so only the first swing can be compared. A separate model of the car outside Studio was fitted to the same presses and gave smooth swings of the right size and timing, but its best numbers did not behave the same in Studio and none of them are used.

**Sequence one's first swing, the recording's presses** (the Kamri, 177 km/h; runs in brackets):

| | Recording | Kit Hajwala (2) | Kit Tap (5) | Kit Tap Whip (5) | Kit Tap Calm (2) |
|---|---|---|---|---|---|
| First 0.32 s arrow | 22° | 17° | 10° to 15° | 8° to 12° | 14° to 17° |
| Swing the other way stops at | 85° | 107° to 113° | 78° to 106° | 76° to 95° | 71° once; once it did not swing |
| Straight again at | 12.1 s | 13.3 to 13.4 s | 12.0 to 12.6 s | 12.0 to 12.3 s | after 13.7 s |
| Then out the other side | 57° | 12° to 21° by 13.7 s | 4° to 20° (133° once) | 30° to 37° (133° to 172° twice) | not by 13.7 s |
| Speed, 9.4 to 13.4 s | 177 to 192 | 174 to 187 | 177 to 191 | 172 to 191 | 177 to 194 |

Played on to the end, every one of them leaves the recording: Tap made three swings (78°, 133°, 77°) and span at about 16 s, Tap Whip three (89°, 37°, 109°) and span at 15.5 s, Kit Hajwala span at 18 s, and Tap Calm never span (slow swings of 79°, 39° and 85°, 117 m off its line). In sequence two the recording holds its car side-on with a 1.75 s arrow; Tap and Tap Whip had already come back by then and that arrow span them, and Tap Calm went to 75° (the recording: 90°), was straight again at 23.3 s (23.4 s) and 39° out the other side (70°).

**Plain presses at 180 km/h, throttle held** (one or two runs each):

| | Kit Hajwala | Kit Tap | Kit Tap Whip | Kit Tap Calm |
|---|---|---|---|---|
| 0.32 s arrow, then hands off | 19°, then wags 3° to 12° | 11° to 15°, settles at 4° to 8° | 4°, straight at once | 16°, back to 5° to 9° |
| 1 s arrow, then hands off: the slide | 94° | 83° to 88° | 62° to 80° | 65° to 67° |
| ...then back the other way | 96° | 52° to 54° | 42° to 58° | 29° to 30°, slowly |
| ...then | still out at 4.5 s | 24°, settling | 22°, settling | still coming back at 4.5 s |
| Speed in the 1 s arrow's run | 177 to 187 | 180 to 194 | 180 to 203 | 180 to 195 |

**What decided the numbers:**

| Tried on the kit mode's car, the recording's presses | Result |
|---|---|
| Rear drive only, on 0.41, 0.65 and 0.78 tyres, locks of 38° to 90° | The first 0.32 s arrow spins it every time |
| The drive's share to the front: 20% (35% and 40% alongside other changes) | Spins from the first or second press |
| 47% (the kit mode) | Whips on time, runs on to 107° to 113° |
| 50% and 52% | The swing stops at 80° to 95° and comes back on time |
| 55% and 60% | The first arrow no longer breaks it loose |
| Rear tyres at 0.46 with fronts at 0.41 | The same as 55%: no slide |
| Locks of 50° to 70° with the kit's rack | Runs on to 125° to 139°, or stalls at 69° and then spins |
| A fast rack (5 to 9.5 locks a second, no slowing with speed) with locks of 42° to 90° | The swing starts 0.3 s early and runs to 125° to 150° |
| The stock steering fade, 9.5° of lock at 195 km/h | No spin and almost no slide: 48° at most, 135 m off line |
| The fade to 15° and to 20° | Slow swings of 60° to 95°, no spin in 10 s (20° is Tap Calm) |
| Lighter wheels (8 kg) and less weight in the body's box | The first arrow is a 52° slide, then a spin |
| The kit's counter-steer at 1.6 | A little further round (117°) with the kit's rack |
| The rack's return at 6 a second (stock), a 1 s arrow then hands off | 76°, then 101° the other way: each swing bigger |
| The return at 10 | 62° to 80°, then 42° to 58°, then 22°: it straightens |

**Not matched:** the recording's car stays at 85° to 90° for 0.5 to 1.6 s under the opposite arrow and at 57° hands off, and ours pass through those angles without stopping; a 0.32 s arrow gives 22° there and 4° to 15° here; and none of the three survives a long arrow held after the car has come back.

**Knobs** (each mode's block in `src/shared/ClipModes.luau`, or live through `DriftLab`): `drivetrain.frontShare` (the main one, in steps of 0.01: lower = breaks loose from a lighter tap and runs further round; higher = harder to break loose, comes back sooner); `physical.maxSteerDeg` with `steerAtSpeedDeg` (more = comes back across harder); `steerReturnFracPerSec` (higher = the hands-off counter-steer arrives sooner and the car settles; 6 is the kit's stock); `steerFracPerSec` (how much one tap is worth); for Tap Calm, `steerAtSpeedDeg` (the lock at 195 km/h: 9.5 is the stock kit, 38 is no fade); `rawArrows` (false = our ramped arrows on the same car).

### The kit car (`KitTune`; the top row's blue KIT tab, or Z)

The owner, 2026-12-12, of the first kit cars (the newest kit, A-Chassis 1.7.2, in three drive layouts; commit bdd0399): "this doesnt match at all and im really confused. why is the settings different and the dash look completely different? please before we continue get a good understanding of all the avaialble chasis on roblox first". Then, with two recordings made for this in the other game (front-wheel drive, traction control off): "the straight one. the arrow one i pressed and then took my hands of everything including the accelerator. see what u can do". The three 1.7.2 cars are replaced by one car on the old kit, set to those two recordings and nothing else.

**What was learned about the kits.** The other game idles at 700 rpm, has none of the new kit's phone controls and none of its assists: that is the old 2017 line of A-Chassis. Its dash and its drive panel are that game's own screens over the kit's values (not built here). Read from the kits' code and measured with the same keys (front-wheel drive, traction control off, the kit's bare body, presses at 150 km/h):

| Kit | How it works | 0 to 100 km/h | One 0.32 s arrow |
|---|---|---|---|
| 6.81T, 2017 (asset 1218274008) | Wheels turned by `BodyAngularVelocity`; grip is the wheel part's Roblox friction, set every tick by its "[SS6] Dynamic Friction" plugin; no counter-steer, no stability help, no phone buttons; idle 700 | 6.9 s | 16° to 19°, straight in 1.5 s |
| 6C 1.5 (asset 5181235975) | The same line with a clutch; idle 950 | 6.2 s | 7° to 12°, straight |
| 1.7.2 (asset 13999609938) | Hinge motors, its own tyre model, stability control, counter-steer, phone buttons; idle 1000 | 5.6 s | 0° to 3° |

No kit slides as it comes: the other game's feel is the old kit with very little tyre grip.

**What it is.** The A-Chassis 6.81T kit, run by its own scripts: its engine, gearbox, steering, grip, dash, sounds. Not our sim: our HUD, camera, scoring, sounds, smoke and natl do not run on it. The blue KIT tab while driving (Z on a keyboard) builds it 9 m ahead of your car with your car's body, wheel positions and wheel size, and seats you in it; the next press puts you back in your own car. The kit is in the place, not in git (`ServerStorage.AChassis681T`, with `scripts/kit_patch.luau` run on it once: attribute overrides for its Tune and its tyre script, an input hook, gauges starting in KM/H); without it there is no KIT tab. Its scripts stay sandboxed as Studio inserted them.

**On a phone** (client `KitTouch`, sizes in `KitTune.touch`). The old kit has no phone buttons and its dash is a big desktop dial, so on a touch screen its panels are hidden and ours are drawn. First built as plain worded blocks (a489fca). The reference game's controls were then traced to a free add-on for the old kit ("A-Chassis Mobile Support", Creator Store asset 8406984706), recoloured dark, over a dash strip of that game's own, and the owner asked for ours laid out like it ("ok yes do that"). So: `<` `>` bottom left; a short brake and a tall gas pedal bottom right with the lever over the brake; a strip bottom centre with gear, km/h, rpm over a red rpm bar, then D / R, the gearbox mode, TCS, ABS and EXIT (each the kit's own key; EXIT gives your own car back). A LOOK chip over the arrows steps through how they are drawn (`touch.looks`, kept on the player in the attribute `KitButtons`): `dark` (the reference game's dark boxes), `addon` (the add-on's own silver pedal pictures), `plain` (the first build's blocks) and, in a store car that ships phone buttons, `own` (ours away, the car's shown as published). Not built: the reference game's Horn (the kit has none), Turbo and Stop. Checked by touch in Studio's phone emulator on the Store Pack car: its Start button starts the engine, GAS held reaches 93 km/h in 3 s, the chip steps `dark` > `addon` (picture loaded) > `plain` > `own`, and the car's own gas pedal drives it (89 km/h in 2.5 s).

**On a keyboard:** W / S or the arrows, A / D, Space for the lever, T traction control, Y ABS, E and Q gears. It is put in first gear as you get in; reverse is the kit's way: Q twice, then the gas backs it up; E twice for first again. The kit's own dash stays.

**What is changed from the kit's own numbers, and why** (everything else is the kit's stock value):

| Key | Kit | Here | From |
|---|---|---|---|
| `Config` | AWD | FWD | The recordings are front-wheel drive |
| Traction control | on | switched off as the car is entered | The same |
| `FinalDrive`, `Ratios` | 0.8; 16.6 / 12.3 / 9.8 ... (50 km/h in first) | 1; 6.461 / 3.983 / 2.9 / 2.3 | The dash: first gear to 132 km/h at about 7,400 rpm, second at 31.9 rpm per km/h. Server `KitCar` scales the final drive by the wheel size the body gives the car |
| `PeakRPM`, `Redline` | 6000, 7000 | 7050, 7400 | First gear sits at 7,360 to 7,490 rpm |
| `AutoShiftMode` | "RPM" | "Speed" | By rpm it would shift the moment the spinning wheels reach the limiter |
| `Horsepower` | 250 | 3000 | Enough to spin the fronts all through first, as theirs do; the launch is then set by front grip alone. 250 cannot turn the wheels on gearing this tall |
| `IdleThrottle` | 3 | 0 | Coasting loss, 3.5 km/h a second |
| `WeightDist` | 50 | 60 | A front-drive car's nose-heavy share (my call) |
| `tires.FTargetFriction` / `FMinFriction` | 0.7 / 0.1 | 0.15 / 0.075 | The launch: 14 km/h a second. 0.3 gave 110 km/h by 5 s |
| `tires.RTargetFriction` / `RMinFriction` | 0.7 / 0.1 | 0.08 / 0.04 | The tap. 0.15: straight again. 0.10: 6° and straight. 0.08: as below. 0.06: 63° at 1.7 s, 168° at 2.5 s |
| `tires.F/RFrictionWeight` | 1 | 100 | The wheel's friction decides, not the road material's |
| `tires.TireWearOn` | on | off | Grip that falls as the tyres wear is not in the recordings |
| AC6_Boost_Sound plugin | on | left off | As published it errors on the server about 60 times a second |
| Keys | P lever, M, R | Space lever; `[`, `]` | M and R are this game's keys |

**Measured 2026-12-12**, the Kamri's body, on the highway straight, driven through the kit's own input (keys pressed by the harness). The recordings' angles are read by eye from frames.

| | `straight.MP4` | Kit car |
|---|---|---|
| Speed at 1, 2, 3 ... 10 s, gas held from a stop (km/h) | 7, 22, 36, 50, 63, 77, 91, 105, 118, 132 | 9, 22, 35, 50, 63, 77, 91, 105, 118, 132 |
| Launch rate | about 14 km/h a second | 13.9 |
| Engine in first | 7,360 to 7,490 rpm, wheels spinning | up to 7,397 (6,360 at 2 s) |
| Shift to second | 135 km/h at 10.3 s | 132 km/h at 10.3 s |
| Second gear | 31.9 rpm per km/h | 32.2 |
| Coasting in second | 3.5 km/h a second | 3.3 |

| After a 0.45 s arrow at 147 km/h, gas let go 0.75 s after it, hands off | `tap_turn.MP4` | Kit car |
|---|---|---|
| 0.9 s after the press began | about 10° | 9° |
| 1.7 s | about 30° | 21° |
| 2.5 s | side-on | 80° |
| 3.4 s | about 150° | 199° |
| 4.2 s | back to about 110° | 287° |
| 5.0 s and on | side-on, onto the sand | on round through a full turn, facing forward again by 5.9 s |
| Speed at 2.5 / 3.4 / 4.2 / 5.0 / 5.9 / 6.8 s (km/h) | 140 / 119 / 110 / 100 / 77 / 51 | 144 / 131 / 116 / 101 / 93 / 77 |

**Where it differs.** The first 2.5 s match; after that theirs stops turning at about 150° and swings back to side-on, and ours goes on round a whole turn. Theirs also slows faster once side-on (about 20 km/h a second against 16), part of it on sand. A little more rear grip (0.10) does not slide at all from this press, so the gap is not in that one number.

**Not checked:** a person driving it; how it looks and sounds (no capture taken); any body but the Kamri; a real phone (the phone buttons were pressed in Studio's device emulator only, one at a time, never two fingers at once).

**Knobs** (`src/shared/KitTune.luau`, Kit Classic's `tune` and `tires` under `modes.classic`; to try one without stopping Play, the player's attribute `KitLab` on the server, JSON like `{"tires":{"RTargetFriction":0.1,"RMinFriction":0.05}}`, then switch to the kit car again):

#### The store cars (KIT tab, after Kit Classic)

The owner, 2026-12-12: "can you make multiple buttons where i can switch through all? including these default store addon ones you talk of". The KIT tab (Z) now steps Kit Classic > Kit Match (below) > Store Pack > Store Sedan > Store Tune > your own car. Then the owner: "can you make individual buttons for each of these modes": while you sit in any car a row under the top of the screen has one button per kit car and MY CAR, the one you are in lit (client `KitCar.pick`, sizes in `KitTune.pick`; checked by touch in the emulator: STORE SEDAN seats you in it, MY CAR gives yours back). The three store cars are free hajwala uploads from the Creator Store, all the old A-Chassis 6 line, driven **as published**: their tune, tyres and plugins untouched. Changed in their copies (`scripts/kit_store.luau`, run once in Edit; the copies are `ServerStorage.Kit_StorePack`, `Kit_StoreSedan`, `Kit_StoreTune`, in the place, not in git): bodies and rims unseen and non-colliding (they are real makes; our body is put on), helper scripts beside the Tune removed, and the same Tune-attribute and input-hook patches as the 6.81T kit, used for keys and the load delay only. Their wheels keep their own size (moved to our wheels' places), so their gearing is theirs. Scanned for remote requires, `loadstring`, `getfenv`, HttpService, purchases, teleports, InsertService and data stores: none.

| | Kit Classic | Store Pack | Store Sedan | Store Tune |
|---|---|---|---|---|
| Creator Store asset | 1218274008 (the kit) | 16653372283 (four cars, one tune; its 2007 sedan) | 14322757408 | 16254272998 (a tune, on the 6.81T kit's bare car) |
| Drive | FWD | FWD | FWD | FWD |
| Power, hp | 3000 | 300 | 550 | 300 |
| Peak / redline rpm | 7050 / 7400 | 6200 / 7600 | 5000 / 6800 | 6200 / 7600 |
| Final drive (x multiplier) | 1 | 4.06 x 1.5 | 4.06 x 1.5 | 4.06 x 1.5 |
| Shifts by | speed | rpm | speed | rpm |
| Steering lock in / out, deg | kit's | 41 / 37 | 36 / 37 | 41 / 37 |
| Tyre grip as set | 0.15 front, 0.08 rear | 0.7, a third with TCS off | 0.32 fixed (no grip plugin) | 0.7, a third with TCS off |
| Grip measured under gas, TCS off (front / rear) | 0.15 / 0.08 | 0.22 / 0.23 | 0.32 / 0.32 | 0.23 / 0.23 |
| Engine at entry | on | off: its own Start button | on | off: its own Start button |
| Phone buttons of its own | no | yes (the Mobile Support add-on) | yes (its own set) | no |
| Speed at 1..5 s of gas, km/h | 9, 22, 36, 50, 63 | 29, 58, 87, 116, 144 | 25, 50, 77, 102, 126 | 23, 47, 72, 92, 109 |
| Gear after 5 s | 1 | 6 | 6 | 4 |

The recording's car reads 7, 22, 36, 50, 63 km/h and is still in first at 10 s: none of the three store cars is the reference game's tune (they gain speed two to three times as fast and are through their gears in 5 s). What they share with it is the kit, front-wheel drive and the TCS-off grip drop.

Fixed on the way (server `KitCar`): the car is sent to a client whole (`ModelStreamingMode.Atomic`: a store car's 1,200 instances were still arriving when the kit's client scripts read `car.DriveSeat`), and the seat is shut until the kit has wired it (a driver standing where the next car appears sat on touch and got no dash). First gear and TCS-off now wait for the engine however long that takes. Left off: Store Sedan's two lamp plugins and Store Tune's lamp and `NFSHeat_Gauge` plugins (they look for parts or values the car has not).

#### Kit Match (the Store Pack's car set toward the recordings)

The owner, 2026-12-12: "try to pointpoint which of these modes the refference game was built on and tune it to drive similar. dont matter too much about degrees etc but more about fluitiy and control". **Which one:** all four cars are the same old kit, so the question is whose numbers. The three store tunes share the kit's stock gears (3.53, 2.04, 1.38, 1.03, 0.81, 0.64) on a 4.06 x 1.5 final drive. The recording's first gear (135 km/h at 7,050 rpm) fits those same gears on a final drive a third as short (4.06 x 0.5 measures 137 km/h at 7,270 rpm), and the phone layout is the pack's add-on, so the Store Pack's car is the base. Not provable beyond that. `KitTune.modes.match`, second on the switch.

**What the pack's own grip rule does, and why it is off.** As published, with TCS off a rolling tyre keeps a third of its grip and a dragging one all of it, and the wheel's friction is mixed with the road's (friction weight 1). Measured as published: a 0.45 s tap at 147 km/h turns the car 6 degrees and it does not slide. With the grip scaled down so it can slide (weight 100, front 0.31, rear 0.23, ratio 0.6) the same setting spun the car a full turn on one run and did nothing on the next two: under full gas the front wheels spin, and a spinning wheel does not steer. So Kit Match sets that ratio to 1 and uses a plain front-over-rear split, which repeats.

| | Recording | Kit Match (two runs) | Kit Classic | Store Pack as published |
|---|---|---|---|---|
| Speed at 1..10 s, km/h | 7, 22, 36, 50, 63, 77, 91, 105, 118, 132 | 10, 22, 35, 51, 67, 82, 97, 113, 128, 143 | 9, 22, 35, 50, 63, 77, 91, 105, 118, 132 | 29, 58, 87, 116, 144 (5 s) |
| First shift | 135 km/h, 10.3 s | 136 / 137 km/h, 9.6 s | 132 km/h, 10.3 s | through six gears in 5 s |
| Tap: degrees turned at 0.9 / 1.7 / 2.5 s | about 10 / 30 / 90 | 9 / 34 / 104 and 10 / 38 / 113 | 10 / 49 / 139 | 6, no slide |
| After that | to about 150, back to about 110, side-on | on round to about 320 by 5.9 s | on round | straight |
| Engine speed while launching | rises with the road speed | rises for 3 s, then the wheels spin at about 7,200 | rises with the road speed | - |

Where it still differs: after 2.5 s it keeps turning where the recording's car stops near 150 and comes back; and the front wheels spin from about 3 s into a launch. A counter-steer with the gas held (pressed at 45 degrees of slide) was tried on the earlier settings and on Kit Classic: neither comes straight cleanly (Kit Classic: 3.8 s, past side-on first). Whether the slide can be held and steered is a call for a person's thumbs, not the harness.

**Knobs** (`KitTune.modes.match`; live with the server attribute `KitLab`): `tires.RTargetFriction` 0.105 (with `RMinFriction` at half): lower = the tail goes sooner and further, higher = it holds; `tires.FTargetFriction` 0.20: the front's bite, and the launch's ceiling; `tune.Horsepower` 140: lower stops the launch wheelspin but slows it (80: rolling, 5 to 8 km/h a second); `tune.FDMult` 0.5: the gearing; `tune.SteerDecay` (pack 320): lower = less steering at speed, a gentler tap (220 measured 15 / 36 degrees at 0.9 / 1.7 s on other tyres).

**Not checked:** the tap in any store car (only the straight was driven); their sounds (two of the Sedan's sound ids fail to load: "not approved for the requester"); a keyboard player's view of their own gauges; a real phone; a person driving.

#### 1.6 Step (1.6 Stock with the straight-line numbers from the owner's 1.6 clips)

`KitTune.modes.step16`, first on the car buttons, `bare = true` on `Kit_AC166`. The owner's three clips of 2026-12-12 (23:13, 23:14, 23:15) are a 1.6-chassis car with the gas held throughout. Read off them frame by frame: speed, gear and rpm from the dash, arrow presses and the lever from the buttons.

What the clips say, straight line:

| Reading | Clip |
|---|---|
| Launch, first gear | 14.2 km/h a second (clip 1), 14.3 (clip 2), rpm 6,000 to 7,450 from 20 km/h (fronts spinning) |
| Shift 1>2 | 135 km/h, about 7,390 rpm before and 6,250 after |
| Shift 2>3 | 215 to 217 km/h, about 7,030 rpm before |
| Second gear held | 207 km/h at 7,300 to 7,490 rpm (the limiter is about 7,500) |
| Second gear pull | about 14 km/h a second; third about 9 |
| Clip 1, speed at 5 / 10 / 17 / 22 / 26 s of gas | 71 / 140 / 221 / 262 / 290 km/h |
| Lever lit, gas held (clip 3) | 5.7 km/h a second: 30 / 58 / 87 / 100 km/h at 6 / 11 / 16 / 18 s |
| Dirt median (clip 2) | crossed at 166 km/h with no net gain for 0.8 s, then climbs again; crossed sideways at 200, about 5 km/h a second lost |

Each step alone, gas held, on the 1.6 Stock car (harness, km/h at each second):

| Step | Setting (kit's value) | Measured | Clip |
|---|---|---|---|
| 1 | `Config = "FWD"` (AWD) | 14 29 44 59 at 1 to 4 s, shifts at 69 and 111 km/h | shifts at 135 and 217 |
| 2 | `FinalDrive = 1.516` (3.6) | bogs: 11 21 29 36 44, 1,500 rpm, no wheelspin; the kit's 208 lb-ft engine cannot spin the fronts on this gearing | 6,000+ rpm from 20 km/h |
| 3 | `Redline = 7500` (9000), `ShiftRPM = 7050` (8500), `HPLimit = 0`, torque 300 / 400 / 340 | shifts at 135 and 218; too slow in third (231 at 20 s) | 252 at 20 s |
| 3b | torque 400 / 650 / 550 | 16 32 49 66 82: first too quick (16.5 a second), third right | 14.2 |
| 4 | `FMaxFriction = 1.47` (1.7) | first 14.4 a second; second and third 17 to 19 as the tyres warm | 14 through second |
| 5 | tyres held at one temperature (`AmbientTemp`, `FMaxTemp`, `RMaxTemp` = 70), `FMaxFriction = 0.9` | first 14.4, second 16 | 14 |
| 6 | torque 500 / 720 / 330 (idle / peak / redline) | the table below | |

As saved, a fresh session, against clip 1 (seconds of gas):

| s | 1 | 2 | 3 | 4 | 5 | 8 | 10 | 12 | 14 | 16 | 17 | 20 | 22 | 24 | 26 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Ours | 14 | 29 | 43 | 56 | 69 | 105 | 125 | 139 | 171 | 204 | 219 | 246 | 264 | 278 | 289 |
| Clip 1 | 14 | 28 | 43 | 57 | 71 | 114 | 140 | 164 | 190 | 213 | 221 | 252 | 262 | 277 | 290 |

Shifts at 134 and 218 km/h. The gap is the top of first and the start of second: up to 25 km/h (about 1.5 s) behind between 110 and 190 km/h, level again from 217. The clip's car holds 14 km/h a second right up to the shift where ours fades from 100 km/h; not chased further.

Lever lit, gas held: `PBrakeForce = 270` (kit 3000; 320 gave 4.1 a second and 68 km/h at 18 s) gives 5 11 16 22 27 32 37 42 47 51 56 60 64 68 72 75 79 81: 5.3 a second fading to 4, 81 km/h at 18 s against the clip's 100. Short of the clip, left as is.

Sand: the 1.6 kit has no sand rule (`DirtBumps = 0`). From a stop on our sand, step 16 does 9 19 28 38 47 57 65 74 (9.5 a second against 14.4 on the road), and leaving the road at 240 km/h it kept gaining. The clips have no launch on sand to set this against.

Not in the car, measured only (turning; the owner stopped the adjusting here, 2026-12-12: "do what you know for sure... work incrementally"). The same two presses as clip 2, on step 16 with the straight-line numbers:

| Setting | 0.4 s press at 140 km/h | 0.47 s press at 205 km/h |
|---|---|---|
| Clip 2 | swings about 25 degrees, straight again in about 1 s, speed keeps rising | about 40 degrees at 0.6 s, 70 at 1.2 s, held 70 to 80 for 2.5 s and more; 207 to 193 km/h in 2.5 s |
| Kit steering, kit rear tyres (1.7) | heading 3 degrees, no slide | heading 1 degree, no slide |
| The same with `RMaxFriction = 0.5` | 3 degrees, no slide | 3 degrees, back in 1.4 s |
| `SteerDecay` and `SteerSpeedDecay` 2000 (kit 300), rear 0.5 | heading 11, slide 4, straight at 1 s | slide 63 degrees at 3 s, back by 4.5 s; 205 to 155 km/h |
| The same with rear 0.35 | heading 15, slide 7, straight at 1.5 s | spins to 160 degrees; 205 to 133 km/h |

What that settles: the kit's steering fade at speed (25% of lock and half the steering speed by 300 km/h) is why a tap does nothing on the stock cars; the reference car has little or none of it. What it does not settle: the clip's car slides further on a tap, holds its angle longer and loses far less speed doing it than either rear grip here, so rear grip alone is not the answer. On the 1.7 kit the same two numbers behaved differently (rear 0.5 spun the car at 140 km/h; rear 1.0 did nothing at 140 and 85 degrees at 200), so tyre numbers do not carry between the kits as values.

Looked into after (2026-12-13, nothing changed in the car), why the slide does not match:

- **The puzzle:** the clip's launch needs about 0.40 g of forward grip, yet its 60 to 70 degree slide at 205 km/h costs about 0.14 g (5 km/h a second). Our fixed-grip cars lost 11 to 14.
- **Tyre heat, ruled out as the kit ships:** the kit's tyre grip is `MaxFriction` less a cold loss, a hot loss and a dirt loss. Read from the source and measured on step 16 with the heat rule back on (fronts spinning, gas held): 22 C and 1.15 at rest, 25.6 C / 1.21 at 2 s, 36.6 C / 1.43 at 8 s; about 1.8 C a second and grip rising. The hot loss only starts near 90 C and at the 100 C cap leaves 1.25. So a few seconds of sliding never lowers grip on the stock numbers. Pinning the temperature (step 5) did not remove a slide rule.
- **Counter-steer, seen in the clip:** close crops of clip 2 at 18.9 to 20.2 s show the front wheels turned hard against the slide, toward the direction of travel, with no left press in that time (presses: R 17.37 for 0.47 s, R 19.47 for 0.1 s). The official 1.7.2 kit has this (`CSEnabled`, `CSAmt = 100`, `CSSteerThresh = 10`, `CSSpeedThresh = 10`: with the arrows released it steers the fronts by the car's sideways share of its speed); the official 1.6.6 kit does not. Spinning driven fronts pointed along the travel pull the car that way, which holds the angle and keeps the speed. The clip's car has it, so it is not the stock 1.6.6 steering.
- **Not the 1.7 kit's toggle:** the owner pressed U in the other game on that car and nothing showed on the dash (2026-12-13), so it is not the kit's `CSEnabled` feature with its light.
- **Soft steering, tried and not supported (2026-12-13):** the 1.6 kit holds each front wheel with a BodyGyro (`SteerMaxTorque` 50,000). If that were weak the road might push the wheels toward the travel in a slide. On step 16 with the fade off and rear 0.5, right 0.47 s at 205 km/h: at 50,000 and at 3,000 the runs are the same to the degree (slide to 57 to 58 degrees at 2.8 s, front wheels within 2 degrees of straight throughout, 205 to 159 km/h); at 150 the wheels flop 25 to 35 degrees out while driving straight and the car sticks at 106 km/h. So weaker force alone goes from rigid to flopping without a self-aligning range found; the kit's wheels have no caster trail (`FCaster` 0) to align them. Not searched between 150 and 3,000. The likelier reading is a counter-steer of the other game's own.
- **Also in those crops:** white smoke from both rear tyres through the slide, brown dust on the median, the body near flat.

Not checked: any of it in hands or on a real phone; braking; coasting (the clips never lift); body roll and bounce (the harness logged under 2 degrees of roll; the clips were not measured for it); the camera.

#### 1.6 Loose (1.6 Step with counter-steer of ours, the steering fade off and a looser rear)

`KitTune.modes.loose16`, second on the car buttons, built from `step16` in code. The owner's photo of the other game's controls panel (2026-12-13) reads "A-Chassis 1.6" and lists `ToggleCS` on U beside `Toggle TCS` on T and ABS on Y: their 1.6 has a counter-steer, which the official 1.6.6 kit in this place does not (no such key, no such code). Its dash shows a turbo boost gauge, a tach red from about 7, "MT" and a "DRIFT" word by the gear; the owner hears a turbo at idle on the 1.6 cars and not on the 1.7 ones.

Ours is client `KitCounterSteer` (a mode's `counterSteer` field): with the arrows released (the kit's `SteerT` under 0.1) and over 10 km/h it adds the car's slide angle times `gain` to what the kit set on each front wheel's steering gyro, moving at most `rateDegS` a second, inside the kit's own lock. It writes before physics; the kit writes after.

Right 0.47 s at 205 km/h, gas held:

| Car | Front wheels | Slide | Speed |
|---|---|---|---|
| Fade off, rear 0.5, no counter-steer | within 2 degrees of straight | 58 degrees at 2.8 s, straight at 4.8 s | 205 to 159 |
| 1.6 Loose (the same with `counterSteer` gain 1, 240 degrees a second) | 25 into the turn at 0.4 s, 7 against it at 0.8 s, straight at 1.2 s | 7 degrees at 0.8 s, straight at 1.2 s | never drops: 206 to 250 at 5.2 s |
| Clip 2 | into the turn to 0.5 s; against the slide from about 1.0 s on (crops every 0.2 s) | 25 at 0.6 s, 45 at 1.0 s, 60 to 70 from 1.4 s, held | 207 to 193 in 2.5 s |

That first cut (wheel angle = slide angle, 240 degrees a second) ended every slide: 7 degrees with rear 0.5, 20 degrees at 0.8 s and straight at 1.6 s with rear 0.35. Two things came out of the owner's PC recordings of 2026-12-13 (IMG_9409, IMG_9410, a phone filming the screen; both cars in manual, first gear throughout):

- **The engine sits on the limiter.** The older sedan reads about 7,300 rpm from 19 km/h to 96 (13 km/h a second); the newer one (tach to 10) about 9,000 at 165 km/h and still about 9,000 while it slides and spins down to 93. The driven wheels turn at the gear's top speed whatever the car is doing. The turbo needle is well up under throttle on both.
- **Engine torque is not what our slide lacked.** Idle / peak / redline 400 / 650 / 550 in place of 500 / 720 / 330: the same pull to the km/h (14 28 42 55 67 79 92 103 113 121 129 134 at 1 to 12 s) and the same caught slide (11 degrees). Reverted. In second at 205 km/h ours is already at 6,900 to 7,300 rpm.

What changed it (2026-12-13):

1. **The counter-steer's rule is the 1.7 kit's own**: wheel angle = the sideways share of the car's speed times the lock, moving at the kit's steering speed (100 degrees a second). At 20 degrees of slide the wheels are at a third of the lock, not at 20 degrees, so the slide can go on.
2. **`RMaxFriction = 0.35`** (was 0.5): with 0.5 the car has 3 degrees of slide 0.4 s into the press where the clip has 25 at 0.6 s.

As saved, right 0.47 s at 205 km/h, gas held, second gear:

| Time | Slide | Front wheels (against) | Speed | rpm | Front / rear wheel rad/s |
|---|---|---|---|---|---|
| 0.4 s | 4 | 26 into the turn | 206 | 7,300 | 214 / 190 |
| 0.8 s | 22 | 14 | 206 | 7,100 | 203 / 178 |
| 1.2 s | 36 | 21 | 205 | 7,300 | 207 / 157 |
| 1.6 s | 45 | 25 | 203 | 7,300 | 209 / 134 |
| 2.0 s | 50 | 27 | 199 | 7,300 | 206 / 115 |
| 2.5 s | 51 | 27 | 194 | 7,300 | 223 / 106 |
| 3.2 s | 25 | 14 | 186 | 6,600 | 223 / 143 |
| 3.6 to 4.4 s | 5 to 13 the other way | | 186 to 188 | | |
| 4.8 s | straight | 0 | 190, rising | 7,400 | 213 / 173 |

Against clip 2: slide 25 at 0.6 s, 45 at 1.0 s, 60 to 70 from 1.4 s and held past 2.5 s; 207 to 193 km/h in 2.5 s (ours 205 to 194); engine on the limiter and the fronts spinning through the slide (ours too). Ours builds about 0.4 s slower, peaks at 51 and starts back at 2.8 s.

Left 0.4 s at 140 km/h on the same car: wheels 28 degrees at 0.3 s, slide 5 degrees at 0.6 to 0.9 s, straight at 1.2 s, 140 to 183 km/h in 3 s. The clip swings about 25 degrees and is straight in about 1 s: the timing is there, the size is not.

Not checked: the saved file was not run again after saving (rear 0.35 was laid through `KitLab` over the saved counter-steer); in hands; a phone; whether a held lever changes it.

#### The kit cars' camera (`KitTune.camera`, client `KitCamera`)

The owner, 2026-12-13: "make it so my camera works the same way theirs does". Theirs, from the clips: the view stays along the direction of travel while the car turns in front of it (lane lines upright through a 60 to 70 degree slide; a car spun to face backwards still seen looking down the road), higher and closer than ours. Ours was Roblox's vehicle camera on the kit's seat, which turns to stay behind the car's nose.

The same slide on 1.6 Loose (right 0.47 s at 205 km/h), camera yaw against the car's and the travel's:

| | 1.0 s | 2.0 s | 2.5 s | 3.5 s | Distance from the seat | Down tilt |
|---|---|---|---|---|---|---|
| Car's nose | 39 | 69 | 72 | 28 | | |
| Direction of travel | 8 | 17 | 21 | 27 | | |
| Camera before (Roblox's) | 15 | 54 | 66 | 57 | 27 to 47 studs, wobbling | 18 |
| Camera now | 5 | 14 | 18 | 25 | 22.5 at rest, 25.5 at 205 km/h, steady | 29 |

| Field | Value | What it is |
|---|---|---|
| `backStuds` / `upStuds` | 19 / 12 | Behind the seat and above it; read off phone clip 1 at 6 s (see the comment). Raise `backStuds` to see more road. |
| `pitchDeg` | 29 | Down tilt, from the horizon's place in that frame. |
| `fov` | 70 | Roblox's own, as theirs. Parked: with speed it opens ("HAJWALA feels faster", at the end). |
| `followRate` | 3 | 1/s, how fast the view turns to the travel. Lower: lazier, the car swings more on screen. |
| `minKmh` | 15 | Under it, or backing up, the view is behind the car as it points. |

It is scripted, so the player cannot drag or zoom it (theirs can; clip 3 is zoomed further out). Back in our own car the camera is CameraRig's again (checked: Scriptable, field of view 66). `KitTune.camera = nil` gives Roblox's back. Not checked: on a phone; in the city's turns; how it reads in hands.

#### The tap clip (`ScreenRecording_12-13-2026 02-00-35`), and the rear at 0.32 (2026-12-13)

The owner's fourth phone clip of the other game's 1.6 car: gas held, short arrow taps of different lengths. Presses read from the buttons' brightness, checked against the frames (a lane line passing under a button also brightens it; those were dropped).

| Clip, press | Speed, gear | Their car |
|---|---|---|
| Right 0.10, 0.08, 0.08; left 0.10, 0.07, 0.07 | 72 to 124, first | nothing to see |
| Left 0.15; right 0.20; left 0.17 | 133, 158, 178 | a twitch |
| Left 0.20 | 194, second | about 8 degrees, straight inside 1 s, speed still rising |
| Right 0.37 | 214, shifts to third as it is pressed (rpm 6,800 to 5,300) | about 30 to 35 degrees from 1.0 to 2.0 s, straight at about 2.8 s, 214 to about 229 km/h at 2.5 s |
| (clip 2) left 0.40 | 140, second | about 25 degrees at 0.8 s, straight at 1.6 s |
| (clip 2) right 0.47 | 205, second on the limiter | 45 at 1.0 s, 60 to 70 from 1.4 s, held; 193 km/h at 2.5 s |

What the two long presses say together: the same car hangs at 60 to 70 degrees in second, on the limiter with the fronts spinning, and swings 30 and pulls itself straight in third, where the fronts are not spinning (5,500 rpm is road speed). Ours does the same thing for the same reason, so the model is right; the car was a little tight in both. The first replay missed only because ours shifts at 218 and was still in second at 214 (58 degrees, lost 16 km/h); pressed at 222 in third it gave the clip's shape.

1.6 Loose, the same presses, by rear grip (`RMaxFriction`), nothing else changed:

| Press | Clip | 0.35 (was) | 0.28 | 0.32 (saved) |
|---|---|---|---|---|
| Right 0.47 at 205, second: slide at 1.0 / 1.5 / 2.0 / 2.5 s | 45 / 60-70 / 60-70 / 60-70 | about 28 / 43 / 50 / 51 | 52 / 82 / 80 / 65 | 33 / 53 / 66 / 68 |
| the same: km/h at 2.5 s | 193 | 194 | 179 | 189 |
| Right 0.37 in third (222): peak, straight at, km/h at 2.5 s | 30-35, 2.8 s, gains about 15 | 23, 2.5 s, 229 | 44, 3.0 s, 218 (loses) | 29, 2.9 s, 225 |
| Left 0.20 at 194 | about 8 | 3 | 5 | 4 |
| Left 0.40 at 140 | about 25 | 5 | 8 | 7 |
| Taps of 0.07 to 0.10 s, 72 to 124 km/h | nothing | 0 to 1 | | |

Still off, written down and not chased: the 0.40 s tap at 140 (7 degrees against about 25). Tried one at a time on that tap alone: our counter-steer off, 10; steering twice as fast (`SteerSpeed` 0.12), 13; a 47 degree lock (`SteerRatio` 10), 12. Fast steering with the rear at 0.35 was then run on everything: the 0.20 s tap at 194 went to 18 degrees (clip about 8), so it was dropped. Wheelspin is not the difference: our rpm through second follows the clip's (6,268 at 140 against 6,262; 6,775 at 150 against 6,553 at 151). The slide in second also builds about 0.3 s later than the clip's.

Checked after saving, from the saved file with nothing laid over it: rear grip on the car 0.32; right 0.47 s at 205 gave 33 / 51 / 62 / 64 degrees at 1.0 / 1.5 / 2.0 / 2.5 s and 189 km/h.

Clip 1's "presses" (0.4 to 1.1 s, from the brightness reading) are not presses: the car stays straight through all of them while the road's edge line sits under the buttons. Only presses checked against the frames are used.

**Front tyre smoke off** (`KitTune.frontRoadSmoke = false`, server `KitCar`). The kit smokes any tyre at the limit of its grip. Measured on 1.6 Loose before: the front emitter on at 60 km/h in a straight launch and through the slide, the rears only in the slide. The clips: rear smoke in every slide, none from the fronts ever. After: fronts none at launch or sliding (their skid trails stay, 3 on), rears smoking at 2 s into the slide. No new errors on the client or server.

#### Big swings and catching them (2026-12-13)

The owner, after driving the 0.32 car: "a lot closer now but still not fully the same control on the large swings", and of what is wrong, "it goes too far and you can't catch it. not 100% sure". Every earlier test was one press, then hands off. The clips' sequences were read for what happens with long and opposite presses.

What the clips show:

| Clip | What |
|---|---|
| Clip 2, after the 0.47 s press at 205 | 60 to 70 degrees from 1.2 to 2.8 s, straight at about 4.2 s, 188 km/h, no swing back worth the name. Ours (0.32): peak 68 at 2.3 s, straight at 4.0 s, then 12 to 19 degrees the other way. |
| Long clip, 4 to 40 s: lever lit, gas held, first gear on the limiter | from rest to 100 km/h at 18 s, then a weave of 60 to 90 degrees each way with presses of 0.4 to 2 s, speed held between 91 and 110. A press the other way brings an 80 degree swing back through straight in about 0.8 s (one sequence, 23.6 to 25.2 s, by eye). |
| Long clip, 42 to 110 s: lever off, first gear | the same weave at 85 to 125 km/h, on the road and on the dirt. |
| Long clip, 110 to 126 s: second gear | to 173 km/h, a swing to about 80 or 90 degrees, 173 down to 118 km/h in 6 s. One swing at 70 s ends in a spin (104 to 31 km/h). Their car goes too far as well when held long. |

1.6 Loose on the same kinds of sequence (presses: right 0.5 or 0.8 s, then left, right, left of 1.0 s, 2 s apart):

| Sequence | Clip | 1.6 Loose |
|---|---|---|
| Lever and gas: km/h at 18 s | 100 | 81 (lever 270), 86 (lever 3000, saved) |
| Lever weave: swings | 60 to 90 | 26, 58, 40, 31 (270); 38, 55, 30, 41 (3000) |
| Lever weave: speed | holds 91 to 110 | 81 falling to 69; 85 falling to 73 |
| Lever off, first gear, from 100: swings | 60 to 90 | 52, back to 7 the other way, 44, 80 |
| the same: speed | 85 to 125 | 102 falling to 88 |
| Opposite press: time to bring a swing back through straight | about 0.8 s | 1.4 s (lever), about 2 s (lever off) |
| Right 0.47 s at 205, then left 0.5 s at 1.0 s | | 68 degrees, the same as with no left press at all |
| Right 0.8 s at 205, then left 0.8 s at 1.2 s | | 111 degrees, back at about 3.6 s, then 43 the other way |

So in numbers "can't catch it" is this: once ours is sliding, the opposite arrow does almost nothing for the first second (the counter-steer already has the front wheels as far round as the lock goes, 31 degrees, so the press adds nothing), and a swing takes about twice as long to bring back as theirs. Ours also loses more speed in a weave and swings less on the lever.

Tried on this, one at a time, not saved: the steering fade back on (the 0.47 s press then gives 3 degrees, and a 0.8 s press still goes to 93: wrong both ways); a 47 degree lock (the 0.8 s press 96 against 111, swing back 48; but the single 0.47 s press only 39 against the clip's 60 to 70). Saved: the lever locking the rear wheels (`PBrakeForce` 3000 on 1.6 Loose).

#### Vibration off, and 1.6 Loose's tyres tried on the 1.7 kit (2026-12-13)

The newer kits buzz the device on tyre slip (the tyre plugin's `Haptics`, "Controller" as shipped, which fires on any input type). `KitTune.tiresCommon = { Haptics = "Off" }` is laid on every kit car's tyre settings, the two stock cars too. Read back in Play on 1.7 Loose: `Haptics = Off`. Not felt on a phone.

The owner asked what would change if 1.6 Loose's settings moved to the 1.7 kit. Run, not saved: 1.7 Loose with `KitLab` tyres front 0.9, rear 0.35, temperature pinned at 70 (the 1.7 kit's own counter-steer, no `KitCounterSteer`). Right 0.47 s at 205 km/h, and left 0.4 s at 140:

| | To 205 km/h | Gear at 205 | Slide at 1.0 / 2.0 / 2.5 s | After | 205 → at 2.5 s | Tap at 140 |
|---|---|---|---|---|---|---|
| Clip 2 (their 1.6) | | 2 | 45 / 60-70 / 60-70 | held | 193 | about 25 |
| 1.6 Loose | about 16 s | 2 | about 28 / 50 / 51 | back at 3.6 s | 194 | 5 |
| 1.7 Loose as saved (front 1.28, rear 1.0) | 16.6 s | 3 | 4 / 0 / 0 (peak 6) | straight | 215, still gaining | |
| 1.7 kit with 1.6 Loose's tyres | 19.9 s | 3 | 22 / 48 / 61 | keeps turning: 83 at 3.5 s, 96 at 5 s, 160 km/h | 196 | 7 |

So on the 1.7 kit the same tyres slide as deep as the clip by 2.5 s but the car does not come back: it goes on round. It is 3 s slower to 205 km/h (front grip 0.9 against the 1.28 its straight line was matched with) and is in third there, where the 1.6 car is in second on the limiter. The small tap is as weak on both.

#### 1.7 Loose (1.7 Step with the steering fade off and a looser rear)

`KitTune.modes.loose17`, third on the car buttons, built from `step17` in code so the two cannot drift apart. The owner, 2026-12-13, of the other game against ours: "there back seems loose and fluid and flexible". The kit's counter-steer (`CSEnabled`, `CSAmt = 100`) is left as shipped; the owner's clip 2 shows the same thing happening (front wheels turned against the slide, no arrow pressed).

Front wheel angle is the wheel against the body; slide is the body against the direction of travel. Gas held, harness.

| Car | Press | Front wheels | Slide | Speed |
|---|---|---|---|---|
| 1.7 Step as saved | Left 0.4 s at 140 km/h | 5 degrees at 0.3 s, back to 0 by 0.9 s | 0 | 140 to 169 in 2.4 s |
| 1.7 Step as saved | Left 1.0 s with the lever lit, at 140 | 11 degrees at 0.9 s | 0 | 140 to 142 in 1.2 s |
| `SteerDecay`, `SteerSpeedDecay` 2000 (kit 260) and `RMaxFriction` 1.0 (kit 2.0) | Right 0.47 s at 200 | 13 into the turn at 0.3 s, then 8 to 14 against it from 0.9 to 3.9 s | 15 at 0.9 s, 30 to 32 from 2.1 to 3.0 s, 10 at 4.2 s, straight at 4.5 s | 200 to 178 at 3.9 s (5.5 km/h a second), 188 at 5.4 s |
| The same (run of 2026-12-12) | Left 0.4 s at 140 | not logged | 1 | 140 to 182 in 4 s |
| The same with rear 0.75, 0.5 (2026-12-12) | Right 0.47 s at 200 | not logged | spins: 128 and 161 degrees | 200 to 116, 200 to 125 |
| Clip 2 | 0.4 s at 140 / 0.47 s at 205 | turned hard against the slide | about 25, straight in 1 s / 60 to 70 held 2.5 s and more | rising / 207 to 193 in 2.5 s (5 a second) |

What matches: the long press makes a slide that holds, costs the clip's 5 km/h a second and straightens itself. What does not: the slide is half as deep (32 against 60 to 70), the counter-steer reaches 14 degrees where the clip's wheels point along the travel, and the 0.4 s tap at 140 still does nothing. The rear value is the one tried that worked, not a fit.

Not checked: the saved mode was not run again after saving (the numbers were laid through `KitLab`, the same merge); in hands; a phone.

#### 1.7 Step (1.7 Stock with the straight-line numbers, one at a time)

The owner (2026-12-12): "go step by step. just how it drives not the turning. just driving straight on road sand etc. tune everything that you know for sure right now". `KitTune.modes.step17` is 1.7 Stock physically (a mode's `bare = true`: its own body, wheels, suspension, collisions; no box of ours) with five numbers laid on it. Each was changed alone, through `KitLab`, and kept only where a number read off the owner's recordings said so. Steering, suspension, rear tyres, weight, engine and gears are the kit's. Traction control is switched off on entry (the recordings sit on the limiter from 3 km/h) and the phone lever latches.

| Step | Changed (kit's value) | The recording says | Before | After |
|---|---|---|---|---|
| 1 | `Config` "FWD" ("AWD") | front wheels spin on the limiter while the car gains speed slowly | 42 / 77 / 103 km/h at 1 / 2 / 3 s, no wheelspin | fronts at 7,400 rpm from 2 s; 19 / 37 / 55 km/h |
| 2 | `FinalDrive` 1.585 (3.621) | first gear to 135 km/h at 7,050 rpm (first recording) | shift to 2nd at 57 km/h | shift at 127 to 130 km/h |
| 3 | tyres `FMaxFriction` 1.28 (1.7) | 14.6 km/h a second on the limiter (third recording) | 20 (at 1.25: 14.2) | 14.7 |
| 4 | `EBrakeForce` 120 (500) | gas off loses 3.5 km/h a second (first recording) | 7.4 (at 0: 2.3) | 3.4 from 127 km/h; 4.7 from 152 |
| 5 | `PBrakeForce` 320 (1000) | lever lit, gas held: 26 / 54 / 86 / 99 km/h at 5 / 10 / 15 / 17.5 s (fourth recording) | 0 km/h for 22 s (at 370: 18 / 39 / 61) | 25 / 53 / 81 / 95 |

From the saved numbers in a fresh session, gas held, lever off: 13, 28, 43, 58, 73, 87, 102, 116, 127, 139, 152 km/h at 1 to 11 s, 7,400 rpm from 2 s, shift at 127 km/h. Lever lit: 25 / 53 / 81 / 98 km/h at 5 / 10 / 15 / 18 s at 7,300 to 7,400 rpm, the rear wheels turning.

- **Sand (step 6, 2026-12-12):** on our sand the kit's own rule (tyres `SandForce` 20, `DirtBumps` 100) held this car at 11 km/h with the fronts spinning, and a car leaving the road at 123 km/h stopped within 2 s. The owner's clip 2 (a 1.6 car) crosses the dirt median at 166 km/h and again sideways at 200 losing only a few km/h, and the 1.6 kit ships with no sand rule, so both are 0 here. Measured from a stop on sand: 12 25 39 52 65 78 90 102 km/h at 1 to 8 s (13 a second; the road gives 14.7). The clips have no launch on sand.
- **The recording's 108 to 116 km/h plateau** with the lever lit is not matched (this car is at 123 km/h after 29 s and still gaining); the owner was weaving through it, so it is not a straight-line number.
- **The kit car is built 2.7 degrees to the right of the car it is built ahead of** (found while measuring; not fixed).
- **Not checked:** in hands; a real phone; braking distance; top speed in the higher gears; anything with the arrows.

#### 1.7 Stock and 1.6 Stock (the official kits exactly as they ship)

The owner on AC 1.7 (2026-12-12): "not great at all... it looks like on this the back wheels are just completely stationary... way less physics", and "maybe if you first just used a car that has this chassis in it and worked on it through that first". AC 1.7 was the kit with its wheels moved and resized to the Kamri's, a box of ours on it and its tyres pinned to fixed grip. These two are the kits with none of that: a mode's `stock = true` lays nothing on the tune or tyres, leaves the wheels, the collision groups and the body alone, and adds no box. The official kits ship with no body to see (six invisible markers, a seat on four wheels), so the client still draws our car's look over them, as copies that weigh nothing and touch nothing. The driver is put in first gear on entry (the kit starts in neutral: 12 s of gas at 7,259 rpm and 0 km/h) and traction control is left on. On a phone they get our buttons: the kit's own have gas, brake and arrows but no handbrake and no gears.

No free Creator Store car with a body was found on the 1.6 / 1.7 kits: ten were inserted and read (recent Saudi sedans, drift cars, a 1.7.2 source pack that is text only), all on the old 6.x line or with no car in them, and removed again.

Measured with the harness, gas held, on the straight (2026-12-12):

| | 1.7 Stock | 1.6 Stock | AC 1.7 (lever off) |
|---|---|---|---|
| Drive | all four wheels | all four wheels | front wheels |
| km/h at 1 / 2 / 3 / 4 / 5 / 6 s | 42 / 77 / 103 / 124 / 144 / 156 | 16 / 44 / 69 / 84 / 104 / 113 | 13 / 29 / 44 / 58 / 73 / 87 |
| Gear at 6 s | 5th | 3rd | 1st, at 7,490 rpm |
| Front wheels against the road at 3 s | the same speed | the same speed | 108 rad/s against the rears' 34: spinning |
| A 0.4 s arrow tap at speed, gas held | 1 degree sideways | 1 degree sideways | (earlier: 90 degrees and more near 95 km/h) |

AC 1.7's rear wheels do turn with the lever off (34, 46, 57, 68 rad/s at 3 to 6 s, the drawn wheels with them); with the lever lit they are locked, which is what the owner saw.

- **Next, with the owner driving between steps:** front-wheel drive, then the gearing, then grip, one at a time, through `KitLab` or a new mode beside these.
- **Not checked:** how either drives in hands; a real phone; the handbrake; the look's wheels are our car's size (2.79 studs) drawn on the kit's 2.4, so they sit a little into the road.

#### AC 1.7 (the kit the other game is really built on)

The owner opened the other game on a computer, 2026-12-12: its controls panel reads "A-Chassis 1.6" on some cars and 1.7 on others, with a ToggleCS key, a turbo dial and a clutch. So its base is the newer A-Chassis line, not the old 6.81T one. My earlier call (below, "What was learned about the kits": "that is the old 2017 line") was wrong; the first 1.7.2 cars (bdd0399) failed on what I had changed in them (the whole steering lock at every speed, tyre numbers guessed from one recording), not on the kit. The owner's fourth recording (a 1.7 car: gas held, the lever red from the first frame to the last, every arrow press timed off its highlight) is what this car is set to.

**The two official kits, as they ship** (read copies in the place: `ServerStorage.AChassis166_Read`, Creator Store asset 75381340238286 "A-Chassis 1.6.6 Standalone", inserted with the owner's yes and scanned clean; `AChassis172_Official`):

| | 1.6.6 | 1.7.2 | The recordings |
|---|---|---|---|
| Limiter / shift | 9,000 / 8,500, by road speed | 7,500 / 7,000, by road speed | 8,100..9,000 in first (third); 7,400..7,500 in first (fourth); a shift at 7,050 (first) |
| Counter-steer | none | on, only with the arrows let go: the fronts turn toward the way the car travels | - |
| Tyre grip | FMaxFriction less what the tyre's temperature costs; `TireWearOn` is never read | the same, and `TireWearOn = false` pins it at the maximum | one steady gain with the wheels spinning |
| Handbrake | rear, 3,000 kgf, a switch that the key coming up lets go on a moving car | rear, 1,000 kgf, the same | latched on a phone |
| Lock left at speed | 25% by 300 km/h | 25% by 260 km/h | - |

**What AC 1.7 sets** (`KitTune.modes.ac17`, the first button and the first KIT press; the copy it is built from is `ServerStorage.Kit_AC172`, made by `scripts/kit_new.luau`): front-wheel drive, no stalling, the phone's automatic, `FinalDrive` 1.585 and `AutoUpThresh` 50 (the first recording's 52 rpm per km/h and its shift), tyres at one grip per axle (front 1.0, rear 0.47), and on a phone a lever that stays on (`leverLatch`: a tap sends the kit's key down and never up). Engine, steering, counter-steer and handbrake force are the kit's.

| | Recording | AC 1.7 (from the saved numbers, a fresh session) |
|---|---|---|
| Gas held, lever off: rpm | at the limiter in first | 7,440..7,490 from 3 s |
| Gas held, lever off: speed at 1..10 s | 14.6 km/h a second (third recording, a 1.6 car) | 12, 27, 42, 57, 72, 86, 99, 111, 123, 130 |
| First shift | 135 km/h at 7,050 rpm | between 130 and 142 km/h |
| Gas held, lever on: speed at 5 / 10 / 15 / 17.5 s | 26 / 54 / about 86 / 99, first gear, 7,400..7,500 | 29 / 60 / 87 / 89, first gear, 7,410..7,480 (rear 0.62: 13, 35, 61 at 4, 10, 18 s) |
| Lever on, top | 108..116 km/h | 96 at 17.5 s in one run, 89 in another |

**The owner's own presses replayed** (all 36 from the fourth recording at their times, gas and lever held) did not reproduce the 17 s weave: with the rears locked (0.47) the car is straight to 18 s (96 km/h), then the four 0.13..0.23 s taps there put it 98 to 123 degrees out and it never recovers its line; stronger counter-steer (`CSAmt` 180) and less lock at speed (`SteerDecay` 150, `MinSteer` 15) both ended the same way or sooner. With the rears only part braked (`PBrakeForce` 380, rear 0.8) it reaches the recording's 107..109 km/h plateau with no slide at all until 32 s, then one hold puts it 67..79 degrees out and down to 55 km/h. A replay is a poor test (the presses answered what the owner's car was doing), so this says the car is looser to a tap at 95 km/h than the recording's, not how it drives in hands.

**The 1.6 car is not on the switch** (`modes.ac16`, `Kit_AC166`; left out of `KitTune.order`): on the kit's gearing it sits 8 s near 1,900 rpm before pulling away, on the taller gearing its 208 lb-ft engine bogs at 1,500 rpm (15 km/h after 13 s), and with `PeakTorque` 450 the engine read 1 rpm. Found on the way: its tyres never read `TireWearOn`, and cold (22 degrees) they cost 0.62 of grip, which left a 0.47 rear with none; the mode pins the temperature at 70 (measured 0.99 / 0.46).

**Knobs** (`KitTune.modes.ac17`; live: the server attribute `KitLab`, then the car's button again): `tires.RMaxFriction` 0.47 (higher = a tail that holds, and a slower launch with the lever on); `tune.PBrakeForce` (kit 1,000; under about 400 the rears keep turning and keep some side grip); `tune.CSAmt` (kit 100) and the BackSlash key that switches the counter-steer; `tune.MinSteer` / `SteerDecay` / `SteerSpeed` (the arrows at speed); `tires.FMaxFriction` 1.0 (launch).

**Not checked:** how it drives in hands; a real phone; the handbrake while moving by touch (latched at a standstill by touch: on, off, on; the first tap after getting in did not show). The kit logs one error each time a car is put away ("A-Chassis Tune is not a valid member", its own Drive script, line 341). Two rows of buttons now: eight inside 116..634 px of the emulator's 750, the lower row ending at 125 px, above the lever (147) and the gas (156).

#### Sedan Match (the Store Sedan's car set toward the third recording)

The owner, 2026-12-12, after driving Kit Match ("not bad at all"): "i think that actually the refference is built on top of store sedan maybe", with a third recording of the other game: gas held from a standstill, steering only, one handbrake pull at 27 s. Read off its dash twice a second: first gear the whole way; the rpm at the limiter (8,100..9,000) from 26 km/h on; 26 to 135 km/h in 7.5 s, 14.6 km/h a second, a straight line; about 150..155 at the top; then 17 s of swinging side to side on the arrows alone between 95 and 155 km/h, the car past side-on (headlights to the camera) more than once and back each time.

**Why that points at the Sedan.** The store cars differ in two things, and the recording shows both. It never shifts with the rpm at the limiter: that is shifting by road speed, which only the Sedan's tune does (the Pack's shifts by rpm and goes up a gear the moment its wheels spin; Kit Match had to be switched to "Speed"). And it gains speed at one steady rate with its wheels spinning: grip that does not change with wheelspin, which is a car with no grip plugin, and only the Sedan has none (its wheels sit at one Roblox friction, 0.32). The Sedan as published does the same thing at its own numbers: rpm near its limiter from 0.5 s, a steady 25 km/h a second, front-wheel drive. Not proof: the recording's limiter (9,000) and gearing are not the Sedan's stock ones, and the first recording's car (rpm rising with speed, a shift at 135 km/h) was either another car or less power.

**What Sedan Match changes** (`KitTune.modes.sedanMatch`; nothing else on the car): `wheels` front 0.187 / rear 0.12 at weight 100 (the mode's new `wheels` field, laid on the wheels by server `KitCar.gripWheels` once the kit has built itself), `FDMult` 0.43, `Redline` 9000, `PeakRPM` 6000, `AutoUpThresh` 3000, `Horsepower` 400, `IdleRPM` 3000.

| | Third recording | Sedan Match | Store Sedan as published |
|---|---|---|---|
| Gear with the gas held | 1 throughout | 1 throughout | 2 by 1.5 s, 6 by 5 s |
| Rpm with the gas held | 8,100..9,000 from 26 km/h | 7,000..8,900 from 1 s | 5,600..6,700 |
| Gain per second, 26 to 135 km/h | 14.6 km/h | about 12 (26 at 2.0 s, 136 at 11.0 s; 14 from 60 km/h up) | 25 |
| Top in first gear, driving straight | about 155 (while swinging) | 170 | - |
| 0.45 s tap at 125 km/h, gas held, no other input | - | to 174 / 177 degrees in 4.5 s, then back to 47 / 32 by 7.5 s and on straight; 125 down to 38 km/h | - |

Tried on the way: 1,000 hp lifts the car off the road (the wheels' torque is taken against the body); 300 hp does not spin the fronts until 3.5 s; the stock 350 rpm idle on this gearing gives 2 km/h after a second; rear 0.145 and 0.13 only change lane from the tap (16 degrees), 0.12 slides; equal grip front and rear (0.187) turns 8 degrees. A one second counter-steer 0.65 s after the tap barely changed the swing (154 against 169 degrees at the peak, rear 0.12): at 140 km/h the kit leaves about 57% of its lock (`SteerDecay` 320, `MinSteer` 10) and spinning fronts steer little, where the recording's car answers the arrows all the way. That is the open difference.

**Knobs:** `wheels.rear` (lower = the tail goes sooner; 0.13 and up needs a held arrow), `wheels.front` (launch rate, and how hard the fronts pull the car straight), `tune.MinSteer` / `SteerDecay` (more lock at speed, for swinging it back on the arrows), `tune.Horsepower`. Live: the server attribute `KitLab`, `{"wheels":{"rear":0.14},"tune":{"MinSteer":40}}`, then press the car's button again.

**Not checked:** whether a person can swing it side to side as in the recording (fixed inputs only; no steering by feel); the handbrake; a real phone; the KIT row's seven buttons by touch (in code: all seven inside the emulator's 750 px, right edge 739.5).

- `tires.RTargetFriction` (with `RMinFriction` at half): how loose the tail is. Up for a car that comes back, down for one that spins sooner.
- `tires.FTargetFriction` (with `FMinFriction` at half): launch, and how hard the spinning fronts pull the nose.
- `tune.Ratios`, `FinalDrive`: gearing. Lower final drive is longer gears.
- `tune.Horsepower`: only matters once it is too low to spin the fronts.
- `tune.SteerSpeed`, `ReturnSpeed`, `MinSteer` (kit stock, not touched): how fast the rack follows an arrow, and how much lock is left at speed.

## tires.front / tires.rear
Part 2 set the rear (1.06) above the front (1.05): a rear that out-grips the front pushes wide
at speed instead of stepping out, which is what "planted" means. Initiation is paid for with
the throw controller and the lever's grip cut, not by softening the rear.

| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| grip | Peak friction. Rear lower than front = oversteer. | rear ↓ / front ↑ | rear ↓ | — |
| peakSlipDeg | Slip angle at peak. Lower rear = rear breaks away sooner. The rear is set later than the front so the front reaches its limit first. Moving it also moves that axle's stiffness, so change riseShape with it (see below). | rear ↓ | rear ↓ | — |
| riseShape | How the tire builds grip up to the peak. 1 is a straight line whose slope is 1/peakSlipDeg, so raising the peak on its own quietly softens the axle everywhere below it and the rear starts stepping out under power at cruise. Below 1 the curve is concave: full bite near zero slip, rounding over into the peak. Lower it to firm an axle up without moving where it lets go. | rear ↑ | rear ↑ | — |
| slideSlipDeg | Where the fade ends. Wider gap to peak = gentler fade = more progressive slide. | rear ↓ | rear ↓ | — |
| falloffShape | How the tire gives up grip past the peak. 1 is a straight line to the floor. Above 1 the first degrees past peak cost almost nothing and the loss steepens further out, which is the warning before the rear goes. Lower it toward 1 if you want the limit to arrive without notice. | rear ↓ | rear ↓ | — |
| slideGripRatio | Grip floor while sliding. Lower rear = bigger angles, harder to catch; higher = holds and recovers easier. Also sets how hard a handbrake pull can rotate the car, since a saturated tire sits at this value. | rear ↓ | rear ↓ | — |
| deepSlideSlipDeg / deepSlideGripRatio | Past deepSlideSlipDeg the floor eases toward the deep ratio by 90° of slip. It never touches the 10 to 35° region a held drift lives in. Since the throw controller took over the rotation this is purely a speed-carry knob for a 360: the lower both deep ratios, the less the car scrubs while fully sideways. Front 0.5 and rear 0.55 take a Ta'geed from 110 to 76 km/h; front 0.75 and rear 0.65 lost another 12. Front 0.4 was tried and slowed the tyres' own realigning after a bail. | rear ↓ | — | — |
| longitudinalGrip | Drive grip as a multiple of the lateral peak: the friction circle becomes an ellipse. Above 1 the axle puts more throttle down before it spins and nothing sideways changes, so every drift number is untouched. Rear 1.55 with the TC floor at 0.7: 0-30 in 1.05 s, 0-70 in 2.65, 0-100 in 3.9 (1.4 / 0.6 was 3.0 and 4.35; the original round circle was 3.8 to 60 and 6.3 to 100). Now 1.9 with the slip model's launch control: 0-30 1.02, 0-70 2.28, 0-100 3.64; power-over at 50 km/h under full lock peaks at 0.8°. On the slip model it also sets how hard a spinning rear pushes in a slide, so raising it carries more speed through tricks (lower slipModel.slideRelief to match). Front stays 1. | — | — | — |
| speedFadeMps | Speed below which lateral force fades. Only for parking jitter. | — | — | — |
| slideMomentum.slideRelief | Fraction of the tyres' sideways drag handed back while the car is sliding, at the centre of mass so nothing about the steering or yaw changes. This is the "does the car scrub to a halt in a chain" knob. 0 is the old car; at 0.38 a throw and four transitions on the gas from 96 km/h end at 87 (was 69) and a 43° slide held on the gas for 4 s loses 2 km/h (was 24). Lower it if long slides feel floaty; 0.55 held a slide at full speed. | — | — | — |
| slideMomentum.leverRelief | The same with the handbrake held, blended by the lever's level. A lever 360 sits on locked rears for two and a half seconds; at 0.6 one from 110 exits at 85 km/h (was 69) and a 720 at 63 (was 40). Lower it to make spins cost more speed again. | — | — | — |
| slideMomentum.fromDeg / fullDeg | Drift angle where the relief starts and is full (10 / 25). Below fromDeg nothing changes, so cornering, the grip limit and a straight-line lever pull are exactly as before. | — | — | — |
| slideMomentum.minSpeedKmh / fullSpeedKmh | Speed where it starts and is full (30 / 60), so a slow slide still stops. The relief is never allowed to push the car on: a slide can hold its speed on the gas, never gain it. | — | — | — |
| slipModel.enabled | The slip model: wheels with their own spin, tyre force from slip angle and slip ratio together, grip falling off with load (VehicleSim/Wheel.luau, DESIGN.md). false is the old friction-circle tyre, kept as the A/B; flip it and press L to compare in one session. Measured side by side the two match within a few hundredths on launch, pull, 360, 720 and two-wheel; the slip model catches faster (0.53 against 0.82 s) and carries a chain better (loses 5 against 9). | — | — | — |
| slipModel.peakSlipRatio | Slip ratio where drive and brake grip peak (0.12). Higher needs more wheelspin before the rear pushes; lower snaps to spin sooner. | ↓ | ↓ | — |
| slipModel.loadSensitivity / loadFactorMin / loadFactorMax | Grip lost per unit of load over static (0.08), clamped. Higher makes weight transfer matter more: lift-off and the flick swing harder, the loaded outside tyres give up sooner. | ↑ | ↑ | — |
| slipModel.wheelInertia / engineInertia | Wheel and crank inertia (the crank's reflected through the gearing, so first gear spins up slowly). Lower is a twitchier throttle-to-spin response. | — | — | — |
| slipModel.substepSeconds | Wheel spin integration step (3 ms). Only raise it if the client frame budget needs it. | — | — | — |
| slipModel.handbrakeTorque / handbrakeGripCut | The lever as a brake torque on each rear (700 Nm) and a grip cut on top (0.6). 2,500 locks the rears like a real handbrake and dragged a lever 360 from 110 to 72; 700 keeps it at 85 with a 0.27 s pull. More torque = slower spins, a harder-hitting throw. | — | ↑ | — |
| slipModel.flickRearGripMultiplier | The flick's rear grip cut in this model (0.7). The old tyre needs 0.35; weight transfer and wheelspin do the rest here. 0.35 flicked a part-throttle car to 85-89°, 0.5 to 82-84, 0.7 to 76-81. | ↓ | ↓ | — |
| slipModel.slideRelief / leverRelief | Slide momentum in this model (0.25 / 0.7). Off, pure physics scrubs a held slide from 97 to 70 and a chain from 96 to 76. With the rear's drive grip at 1.9 less is needed: 0.25 loses 6-7 km/h over a 4 s held slide and 5 over the chain. Sensitive: 0.2 lost 13 on the held slide, 0.3 lost 4. | — | — | — |
| slipModel.launchGripUse | Launch control: under tractionControlBelowKmh, pointing straight, the throttle is capped at this fraction of what the rear tyres can put down at their peak slip (plus the torque to spin the driveline up). 1.0: no wheelspin, 0-30 1.02 s, 0-100 3.64. Above 1 lets the rears spin up a little at the start; lower is a gentler launch. The old spin-and-cut loop alone gave 1.20 and 4.1. | — | — | — |

## drivetrain
| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| torqueCurve | Engine torque by rpm. More torque = more power-over. Raised about a third for tafheet speeds; launch is traction-limited so 0 to 100 barely moved (7.7 s), the gain is above 100 km/h. | ↑ | ↑ | — |
| gearRatios / finalDrive | Shorter (bigger numbers) = more drive force at speed = easier to break traction with throttle. A sixth gear (0.62, about 350 at the limiter; 0.68 for the 300 top speed) because the five-speed box ran out near 270 km/h. 0.58 was too tall: the Kamri got to 280 later. | ↑ | ↑ | — |
| reverseRatio | Reverse gearing. | — | — | — |
| drivelineEfficiency | Scales all drive force. | ↑ | ↑ | — |
| layout / frontShare / frontDiffLock | Which wheels drive (`"RWD"`, `"FWD"`, `"AWD"`; Drivetrain.axleShares), the front axle's share of the torque under AWD (a fixed-split centre diff), and the front axle's diff blend like diffLock. RWD is the old path exactly (shares 0/1, measured within noise of before). Front drive measured on the Kamri: 0-30/60/100 in 1.22/2.42/4.20 s against 1.06/1.95/3.65 on rear drive (a launch moves weight off the fronts), the lever 360 2.48 s at 78 km/h against 2.45 at 84, the natl unchanged (40 degrees, down at 3.4-3.5 s). All-wheel drive on the Batrol and Kruzer 80: launch, 360 and natl within a few hundredths of rear drive. The drift styles set frontShare (Rally 0.45, Drift Mode 0.15); the catalog sets layout. | — | — | — |
| diffLock | 0 open to 1 welded. An open diff sends torque to the wheel with least grip, so on two wheels the airborne rear takes it and the grounded one barely drives; that is why a natl can run straight. Welded drives the grounded wheel alone and yaws the car (measured: 11° of heading drift in 4 s at 0.4 throttle; 3° at full throttle with 0.25 and yaw damping). In a four-wheel drift the loads stay close so partial lock still feels welded. | ↑ | ↑ | ↓ |
| idleRpm / redlineRpm | Rev range. | — | — | — |
| upshiftRpm / downshiftRpm | Shift points. A later upshift keeps the engine in the fat part of the curve through a slide. | — | ↑ upshift | — |
| slideShift / slideShiftFromDeg / slideShiftMinKmh | In a slide (past this drift angle, above this speed) the box shifts up by the engine's own rpm, spin included, and never down. Off (false) is the road-speed box everywhere, which held drifts on the limiter 93% of the slide. The speed floor keeps wheelspin launches on the road-speed box (without it 0-100 went 3.6 to 4.9-8.7 s). | — | — | — |
| slideShiftHoldSeconds / slideShiftMaxUpshifts | How long a slide lasts after the angle drops (a transition swings through zero; 0 hunts gears through a chain), and how many gears one slide may shift up. 1: held drifts brush the limiter 16-42% of the slide; more keeps revs lower but climbs gears. | — | ↑ upshifts | — |
| shiftTime | Torque cut per shift. 0.08 s; 0.15 left a quarter-second flat spot at the 1-2 change around 58 km/h. | — | — | — |
| spinRpmRate | How fast rpm climbs while spinning. Cosmetic. | — | — | — |
| engineBrakeTorque | Weight shift forward on lift. More = sharper lift-off rotation and easier transitions. Raised from 40 to 90 because 40 was too little to feel at the wheelbase and mass of this car. | ↑ | ↑ | — |
| brakeForce / brakeBias | Pedal strength and split. More rear bias = brake-induced rotation. | bias ↓ | bias ↓ | — |
| brakeFadeMps | Anti-jitter at rest. | — | — | — |
| reverseEngageMps | Speed under which the car counts as stopped for selecting reverse. | — | — | — |
| topSpeedKmh / topSpeedFadeKmh | The ceiling, as a limiter: drive fades to nothing over the last fade band so the car sits at the top instead of hitting a wall. 300 / 25 from 210 / 20 (speed-feel, 2026-10-05: the owner, "overall game driving feels pretty slow ... needs to feel at least 50% faster if not 2x"), then 330 for 10% more ("it feels to fast" at +20%); the Pickup 280 and the Cruiser 315 in the catalog, ceilings drag keeps them under (at the 1.45 pace they topped out near 245 and 270). The map's 400 m curve is at the grip limit at 220, so past that it is a braking corner. |
| powerScale | The game's pace: the torque curve times this (`Drivetrain.torqueAt`), on every car. 1.6: 1.45, then 10% more at the owner's request (2026-10-05; a straight 10% on the pace numbers, not re-measured; +20% measured Krown Vik 0-100 2.42 s, 0-200 7.42, and the owner found it too fast). With launchGrip and the sixth gear at 1.45, measured flat-out from a standstill (before → after): Krown Vik (rear) 0-100 4.06 → 2.86 s, 0-150 7.81 → 5.42, 0-200 14.13 → 8.92, 203 → 263 km/h at 16 s; Kamri (front) 4.42 → 3.39, 7.68 → 5.71, 14.99 → 8.81, 202 → 267; Batrol (all) 5.36 → 3.97, 9.75 → 6.97, none → 11.33, 196 → 238. Drifts are unchanged in feel at the new speeds: Hajwala holds 39 degrees from 150 (145 → 138 km/h over 4 s, path 5 degrees, 8 m), a lever 360 from 160 comes round in 2.54 s and exits at 131, 1 m off its line; Rally holds 19 from 150 with no speed lost; the natl tap at 105 is the same at 1 or 1.45 (peak 36-37 degrees, down after 3.4 s). Front drive past traction control's 120: the Hatch runs 100-160 in 2.46-2.53 s with the cut-off at 120 or 160 alike, its fronts at their peak slip. Up: quicker everywhere past the launch. | ↑ | — | — |
| launchGrip / launchGripFullKmh / launchGripEndKmh | The driven tyres' drive grip times launchGrip off the line, pointing straight (only while traction control is allowed: never in a slide, under the lever or on two wheels, so no drift number moves), fading out from 60 to 155 km/h (140 at the 1.45 pace). Below about 100 km/h the launch is grip-limited, so power alone did nothing there. 1.54 (1.4, then 10% more). Up: a harder launch. | — | — | — |
| tractionControlBelowKmh / tractionControlMaxDriftDeg / tractionControlMin / tractionControlCutRate / tractionControlRecoverRate | Traction control, a loop that winds throttle down while the rear spins and back up while it grips. Active under the speed and only while the drift angle is under the max and the lever is out, so it never touches a slide. Measured: 0-100 went 7.3 s (fixed cap) to 6.3 s (loop through the midrange) to 4.4 s with the floor at 0.6, recovery at 4/s, the rear's longitudinalGrip at 1.4 and the torque up 15%. Below 100 km/h the launch is grip limited (8.6 kN on the rear axle) and torque does not move it; the torque is what pulls 100-150. A lower floor or slower recovery is a lazier launch. |
| reverseHoldSeconds | How long the brake must be held once stopped before reverse engages. Any throttle returns to drive and resets it. Raise if stopping hard drops you into reverse; lower if reversing out feels sticky. The gearbox is automatic and there is no manual shift, so this is the only gear choice a player makes. | — | — | — |

## steering
| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| maxSteerDeg | Lock. Must exceed the drift angles you want to hold minus assist. | ↑ | ↑ | — |
| steerSpeedDegPerSec | How fast the wheels turn in. Higher = snappier initiation, twitchier hold. | — | ↑ | — |
| steerReturnDegPerSec | How fast they return. | — | — | — |
| driftAssist | Automatic counter-steer fraction. Higher = easier hold, less skill. Keep low. Off on two wheels. | ↓ | — | — |
| driftAssistFadeStartDeg / driftAssistFadeEndDeg | The assist fades to nothing between these drift angles so it stops fighting a spin (at 90° it was steering 13° against the rotation). Lower both for easier 360s, raise for a car that always tries to catch itself. | — | — | — |
| speedLockCurve | Speed-sensitive lock, km/h to fraction of maxSteerDeg. Full lock for parking, tapering at highway speed so turning alone cannot pitch the car sideways. Raise the high-speed end if the car feels unresponsive at speed, lower it if a flick still breaks the rear loose. | ↑ high end | ↑ high end | — |
| counterSteerReliefDeg | Slip angle at which the taper is fully lifted, so a correction always gets the whole wheel. Lower = the full wheel comes back sooner in a slide. | — | — | — |
| counterSteerRelief | How much of the taper a correction lifts. 1 gives the whole wheel back, 0 disables the exception and the taper applies to counter-steer too, which makes big angles uncatchable at speed. | — | — | — |
| throwRelief | How much of the taper a deliberate throw lifts, while the handbrake is held. 1 = the wheel you actually turned, 0 = the taper still applies. Without it a Ta'geed at 160 km/h starts with 13° of steer and never comes round. | — | ↑ | — |
| throwReliefTailSeconds | How long the throw relief lingers after the lever is let go, so the wheel does not shrink to a third mid-spin. | — | ↑ | — |
| flickFromLock / flickWindowSeconds / flickRelief | The flick: a hard steer past flickFromLock one way then the other within the window is a deliberate throw and gets the taper back. A held turn never trips it. 0 relief disables it. | — | ↑ | — |
| flickRearGripMultiplier / flickGripSeconds | The reversal also cuts rear grip briefly, standing in for the weight transfer of a real pendulum turn. Lower = the flick breaks the rear harder. | — | ↓ | — |
| throwYawRateDegPerSec | The throw controller. While the lever is in (or for the flick window) the rate the drift angle changes is steered to the wheel's direction times this, scaled by how far the wheel is turned, on top of the path's own turn rate. Full lock under the lever comes round for a 360 (2.7 s at 150); centred, the car holds the angle it has; counter-steered, the angle comes back. It replaced a fixed onset impulse, which was either too weak for a 360 or an unrecoverable whip. Raise for faster spins that are harder to time; lower is lazier and scrubs more speed. | — | ↑ | — |
| throwYawGain / throwYawMaxTorque | Nm per deg/s of rate error and the cap on it while the wheel is turned. The cap sets how hard the onset kicks (20 degrees in 0.30 s from 95 km/h at 16,000) and whether the spin gets through the backwards half, where the steered fronts fight it. The gain over the chassis's yaw inertia (~3,600 kg m²) is the controller's time constant, 0.07 s at 600. | — | ↑ cap | — |
| throwHoldGain / throwHoldSettleDegPerSec / throwHoldMaxTorque | The held slide. Gain 6: at 3 a slide handed to the gas at 14 degrees faded to straight in two seconds, the tyres' realigning beating a 12 deg/s correction. Measured at 6: a 0.2 s tap hands off and holds 20 to 22 degrees, a 0.3 s tap 34 to 37. With the wheel centred under the lever the hold angle tracks the drift until it has stopped moving (under the settle rate), then latches, and the controller asks for holdGain deg/s per degree of error, capped at the throw rate. The hold gets its own torque cap, higher than the onset's, so the yaw a turn-in built is absorbed in a couple of tenths. Measured at gain 600 and cap 60,000 from 100 km/h: a 0.2 s tap of full lock settles at 22 degrees and stays there; full lock centred at 34 settles at 46; 0.4 steer centred at 31 settles at 37. At gain 250 and cap 32,000 the same full-lock case settled at 67. | — | — | — |
| throwPathFilterSeconds | Filter on the path's turn rate that the controller adds to its target. Shorter is more exact and noisier. | — | — | — |
| throwThrottleHold / throwThrottleHoldFromDeg / throwThrottleHoldKeepDeg / throwThrottleHoldGraceSeconds | Throttle as the second permission. The lever arms it too, so a hand-off from lever to gas holds whatever angle the car has; once on it keeps down to keepDeg, a lower bar than starting. Gas past the threshold with the car already past the angle keeps the controller alive with the lever out, so a slide started on the lever is held on the gas with full rear grip and no lever drag; once on it survives the straight moment of a transition and drops after the grace time under the gate with the wheel centred, or when the gas is lifted. Throttle alone never starts a slide. Measured from 100 km/h: a gas hold at 27 degrees bleeds 98 to 92 over 4 s (a lever hold 98 to 84); two flicks on the gas chain 30, 35, 31 degrees at 85 to 89 km/h; a 360 on the gas after a 0.3 s lever tap comes round in 2.3 s and exits at 63, on the lever 2.6 s and 76. Raise the angle to make the gas hold harder to keep. | — | — | — |
| throwMinSpeedKmh / throwFullSpeedKmh | The controller's authority fades to nothing at the low speed and is full from the high one. This is the "crazier tricks stay hard" knob: a 360 from 110 exits at 73 km/h, a 720 from 110 exits at 40, a 720 from 150 at 75. Raise the full speed and a second spin needs more entry speed. | — | — | — |
| throwFinishAuthority / throwFinishFromDeg / throwFinishCarryDeg | The catch. Lever in, past 90 degrees the speed fade is lifted to finishAuthority so a spin that has run out of speed finishes instead of stalling backwards. Lever out and wheel centred, past finishFromDeg the same authority brings the car back to straight, the short way, or on round if it is past carryDeg and still rotating. Measured hands off from 110 km/h: a bail at 150 degrees is straight in 1.9 s, at 110 in 1.5, at 60 in 0.9, at 28 in 1.4, all ending on zero with no swing past. The wheel overrides. Below finishFromDeg the damping and the hands-off assist do the job. 0 authority disables all of it. | — | — | — |
| slideYawDamping | Yaw damping while the driver is NOT throwing, Nm per deg/s. A slip-angle tyre model has no yaw stiffness once both axles slide, so a released slide kept rotating at 110 deg/s to 180 with full counter-steer on. This stands in for the rear's self-aligning and is what catches a released slide (let go at 28 degrees hands off: peaks about 60, settles straight). Off under the lever, where the controller holds the rate. | ↓ | ↓ | — |
| driftAssistHandsOff / driftAssistHandsOffBelow | When the wheel is centred (|steer| under the threshold) the assist rises to this and does not fade with angle. With no permission in, lift and straighten means "bring it back". Under a hold (lever or gas) the controller owns the angle and the assist only aligns the fronts with the path; that cut the speed a held slide bled from 23 km/h over 4 s to 6, because fronts sitting 27 degrees off the velocity were most of the drag. Hands on, the driver's authority is untouched. | — | — | — |

## handbrake
| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| rearGripMultiplier (0.45) | Rear grip while pulled. Lower = snaps out faster. This is the knob that pays for a softer rear falloff: the gentler the falloff, the deeper this has to cut to initiate in the same time. | ↓ | ↓ | — |
| brakeForce | Rear drag while pulled. 1,000 now; at 8,000 the lever alone was 0.5 g, 11 km/h for every second of a spin, and the throw controller does not need the drag for rotation. Raise it for a lever that visibly slows the car. | — | — | — |
| releaseSeconds | How long the grip takes to come back after the lever is let go. 0 snaps it back in one step, which jolts the car straight; longer hands the slide off to the throttle more gently. The throw controller is scaled by this fading level too, so the rotation lets go with the grip. | ↑ | — | — |

## drift (the pedals in a slide; `VehicleSim/DriftControl.luau`)

Asked by the owner on 2026-10-05: drift styles by drivetrain, "the ability to kick off the exhaust during a drift where the flames would also flutter like in drifting videos", and then the drift overhaul ("from throlle bursts to stable trifting and the standdard hajwala 360s"). These are the **Classic** mode's numbers, the car as it was; every mode sets its own (`DriftStyles`, below). None of the pedal knobs acts while the lever is in: the lever's 360s, holds and catches are the same on every mode. In the overhaul's modes **the throttle sets the angle** (research: a saturated rear trades side force for drive, so more gas is more angle): gas held widens a slide toward the band's top, a lift tightens it (and flutters the exhaust), a stab kicks it.

| Field | What it does | Which way |
|---|---|---|
| featherSeconds | A lift shorter than this keeps a gas-held slide (a feather), so the exhaust can be set off mid-drift. Not with the lever in: a lift under the lever drops the gas hold at once, as before, so letting go of the lever and the gas together is the catch it always was (and the lever stops a lift throw it meets). Before it, a 0.25 s lift took a 30-degree slide to 1 degree a second later; now 0.2 s lifts keep it at 27-30. A longer lift is the catch, as before, so a hands-off catch waits this long first. 0 is the old car. It is also the window for the clutch-kick entry (kickThrow). | Longer: more forgiving feathers, a later catch |
| featherDegPerSec | How the angle moves during a feather, + toward straight (rear drive regains grip on a lift), - away from it (front drive's lift-off oversteer, Rally's rotation). Classic 50: a hands-off catch takes 0.59-0.68 s (0.82 at 25, 0.53 with no feather) and a 0.2 s feather dips the slide 3 degrees. High Angle 55 for 0.25 s: the catch from 55 degrees in 0.90 s (35 for 0.3 s: 1.01). | Higher: a feather tightens more and the catch is quicker |
| kickDeg / kickSeconds | The gas back inside a feather adds this much angle over this long: the clutch-kick feel on rear drive, - pulls it in on front drive and Rally. Classic 8 (each 0.2 s lift-and-stab nets -2: 42 > 35 > 40); Hajwala 8 (39 > 35 > 42); Kick 14 (43 > 39 > 50). | Bigger: a bigger kick |
| kickDriveScale | The driven wheels' drive times this for kickSeconds after a stab: the clutch dumped, a burst of wheelspin, revs and smoke under the kick (research: about a 2x pulse for 0.15-0.3 s). Kick 2, Hajwala and High Angle 1.5. 1 is none. | Up: a bigger surge |
| holdDecayDegPerSec | A gas-held angle moves toward straight this fast; - grows it (the gas widens the slide toward holdMaxDeg). Research: 10-20 deg/s of throttle-driven growth (the slowest build-up fails least). Hajwala -12, Kick -15, High Angle and Drift Mode -10; front drive's gas pulls it straight (Tafheet 15: a 31-degree slide straight in about 2 s, gaining 96 to 128 km/h), Rally 6 to its floor. | - wider on the gas, + straighter |
| holdMinDeg / holdMaxDeg / holdEaseDegPerSec | A gas-held angle is kept between these, moved at this rate. Under the band it grows even through the straight moment of a transition. Hajwala 20-40 (holds 40), Kick 25-45 (45), High Angle 45-55 (54), Rally 15-30 (18), Drift Mode 25-40 (39), Tatweef 12-25 (21). | — |
| keepThrottle / partialDegPerSec | Part throttle (a trigger): over keepThrottle an armed hold stays, tightening toward straight by up to partialDegPerSec the further it is off full gas: the gamepad's throttle angle. Arming still takes steering.throwThrottleHold. 1 / 0: as before (any lift under the gate is a feather). Hajwala, Kick, High Angle and Drift Mode 0.35 / 25-35. A hold on part throttle lets go straight with the wheel centred for the grace, as on full gas, and may tighten under holdMinDeg; a trigger let go and pressed again still kicks as it passes through. | Lower keep: lighter throttle still holds |
| liftFrom / liftTo / liftWindowSeconds | What a lift is, for the lift throw and the exhaust's bursts and drift flutter (EngineAudio reads it through `DriftControl.liftStep`, with its own `crackleLiftFrom`): the throttle under liftTo within liftWindowSeconds of having been at liftFrom or more. A one-step edge missed a gamepad trigger let go by hand, which passes through the middle over two or three frames; now a 1 → 0.5 → 0.05 release mid-drift fires the flutter. Easing off over a third of a second is not a lift. | Longer window: slower lifts count |
| liftThrow / liftThrowSeconds / liftThrowMinKmh / liftThrowSteer / liftThrowRearGrip | The lift throw (0 off; Lift-Off has one): a lift (above) at liftThrowMinKmh or more with the wheel past liftThrowSteer, before the car is sideways, throws it with this permission and the rear's grip times liftThrowRearGrip for liftThrowSeconds. Lift-Off 0.3 for 0.4 s at 0.6 grip: a full-key lift at 100 peaks 32 degrees. | Up: a bigger swing |
| kickThrow / kickThrowSeconds / kickThrowMinKmh / kickThrowSteer / kickThrowRearGrip | The clutch-kick entry (0 off; Kick has it): on the gas with the wheel past kickThrowSteer at kickThrowMinKmh or more, before the car is sideways, a real lift (under liftTo: a trigger wobbling under the gate is not one) and the gas back inside featherSeconds throws it (FR Legends' double tap; hajwala's neutral drop at speed), with the drive surging. Kick 0.5 for 0.3 s at 0.7 grip: at 120 km/h, 20 degrees in 0.25 s, held at 44. | Up: a bigger kick |
| brakeThrow / brakeThrowSeconds / brakeThrowMinKmh / brakeThrowSteer / brakeThrowRearGrip / brakeThrowFrom | The brake entry (0 off): the brake past brakeThrowFrom **on the gas** (a left foot) with the wheel past brakeThrowSteer at brakeThrowMinKmh or more, before the car is sideways, throws it once per press (left-foot braking; the rally pendulum's brake). Off the gas the brake is only a brake: the final review found braking into a corner threw Rally, a default. Pivot 0.5 for 0.35 s at 0.6, Rally 0.45 at 0.6 (measured below). | Up: a bigger throw |
| brakeGrowDegPerSec / brakeGrowBrakeScale | The pivot (0 off): brake and gas together on a held slide grow it this fast, with the brake's force times brakeGrowBrakeScale meanwhile (a light left foot; a key is a full 14 kN brake). Pivot 35 / 0.25: 31 to 39 degrees in half a second, 97 to 94 km/h (25 netted +5 against the gas's pull). | Up: a faster pivot |
| powerOverSteer / powerOverMinKmh / powerOverMaxKmh / powerOverThrow / powerOverRearGrip / gasHoldFromScale | Power-over: past powerOverSteer launch and traction control step aside (above 1 never), and with powerOverThrow above 0 the gas and that much wheel between powerOverMinKmh and powerOverMaxKmh throw the car (that permission, the rear's grip times powerOverRearGrip) until the gas hold takes it, which it does from throwThrottleHoldFromDeg x gasHoldFromScale. Traction control aside alone never broke the rear (1-3 degrees at 50-80 km/h: the rear's drive grip is set for the launch). Kick 0.7 / 30 / 90 / 0.5 / 0.8 / 0.5: 20 degrees in 0.52 s from 60 km/h, held 46; over 90 (a highway lane change) never. | — |
| dialMaxDeg | The ceiling: steering into a slide held without the lever or a flick (the gas hold, and the lift, brake, kick and power throws) adds no angle past this, so the wheel held into a slide takes it wider and the line carries it that way, where it used to spin (Classic, from 70 km/h with the wheel held into it: round to 180). 180 is none: full lock on the gas spins the car, the gas 360 (Classic and Kick: 2.69-2.80 s). | Down: harder to over-rotate on the gas |
| dialIntoScale | Steering into a gas-held slide turns the angle at this share of the throw rate; counter-steer keeps the whole rate, so a transition swings through at full speed (research: countersteer about 1.5-2x faster than steer-in). 1 is the old dial (Classic, and Kick, which keeps the gas 360); the other new modes 0.25-0.6. | Down: the wheel grows the angle more gently |
| slideReliefScale | Times the car's slide momentum relief (slipModel.slideRelief); the lever's is its own. High Angle 1.3, Rally 1.4, Tatweef 1.3. | Up: more speed carried sideways |

## line (where a held slide goes; `VehicleSim/Line.luau`)

The owner, 2026-10-05: "make sure its easy to control the sideway drifting within the highway boundries". While a slide is held (the gas hold, a throw, the lever, and the throw's tail after it), a sideways push at the centre of mass takes the slide's own curve out and aims it with the wheel. At the centre of mass and square to the velocity, it has no yaw moment and does no work: the angle, the 360 and the catch are the throw controller's, the speed is the tyres'. Off (0) on Classic; the new modes set it. Measured on the Kamri at 100 km/h, wheel centred, 1-5 s of a gas-held slide (a carriageway is 38 m): Classic turned its path 73 degrees and went 81 m sideways; with the line, 7 degrees and 9 m (Hajwala), 0 and 0 (Tatweef). A lever 360 from 110 ended 20 degrees off and 22 m over on Classic, 5-7 and 3-4 m on the new modes; a six-swing Tanteel chain wandered 49 m on Classic, 3-8 m on the new modes.

| Field | What it does | Which way |
|---|---|---|
| hold | How much of a held slide's own curve is taken out with the wheel centred: 0 is the tyres' circle, 1 dead straight on. Hajwala 0.9 (9 m in 4 s, toward the nose), Kick 0.85 (13 m), Tafheet 0.95, Tatweef 1 (0 m). | Up: straighter |
| steerG | Sideways g toward the steered side at full steer: how fast the wheel moves a held slide across the lanes. 0.35 (Kick 0.3, Tatweef 0.5). | Up: quicker across |
| intoRelease | Steering into the slide lets this share of the hold go at full steer: the wheel held into a drift is a corner being taken (from 70 km/h, the path turns 41 degrees in 1.8 s at 54-66 degrees of slide). | Up: drifts take corners tighter |
| leverHold / leverSteerShare / leverMinKmh / leverFullKmh | Under the lever: its own hold from straight up (a spin's onset is where its path turns), only leverSteerShare of steerG (the wheel turns the spin), faded in over 60-90 km/h so a highway 360 goes on down the road and a handbrake turn at city speed stays a turn. | — |
| maxG | The most the line adds, 1 g (a held slide's tyres pull 0.8 g). | — |
| fromDeg / fullDeg / minKmh / fullKmh | It fades in from 8 to 16 degrees of drift and 30 to 50 km/h (not under the lever), so turning and parking never feel it. | — |

## DriftStyles (the drift modes; `src/shared/DriftStyles.luau`)

A mode is a name, a drivetrain, a one-line blurb and a partial CarConfig deep-merged over a copy of the car's own config, only on keys no catalog car tunes (spec'd), so each car keeps its character. The car's drivetrain picks which modes it can take; the first is its default. Each drivetrain has **Classic**, the drift-feel default, and three modes. **Picking one: the tyres** (garage-tyres-flames, 2026-10-05; the owner: "make the differnt driftmodes we made different tire options in the garage instead of drift options in the car menu. by default start all at classic"). Each mode but the Classics is a tyre in `CosmeticsConfig` (category `tyre`: `driftStyle`, `layout`), 25,000 each, bought once for every car of its drivetrain and fitted per car like rims; the free stock tyre (`tyre_classic`) is each drivetrain's Classic. The garage's WHEELS tab lists the car's own drivetrain's tyres under its rims, with the blurb of the tyre showing; the server refuses a tyre on a car of another drivetrain. The client's `DriftStyle` reads the tyre from the car's `Look` attribute, and a tyre that no longer fits (the catalog changed the car's drivetrain) drives as Classic. **In Studio:** O cycles the car's modes (LocalPlayer attributes `DriftStyle_RWD` / `_FWD` / `_AWD`, which win over the tyre), Shift+O every mode on any car (`DriftStyleAny`), with a label for 1.5 s. **L** reloads the modes' numbers too, and the Studio-only `DriftLab` attribute (a JSON partial config, e.g. `{"line":{"hold":0.8}}`) is merged over the car's styled config live. Design and research: `docs/superpowers/specs/2026-10-05-drift-overhaul-*.md`.

Measured with the harness at 54-59 fps with the keyboard's steer ramp emulated (Kamri for rear and front drive, Batrol for all-wheel drive; a slide is a 0.3 s lever tap with full key at 100 km/h handed to the gas, wheel let go; a burst is a 0.2 s lift and the gas back, shown as before > lowest > highest after):

| Mode | Drive | Held 1-5 s (angle, speed, path, sideways) | Bursts | 360 from 110 (time, exit, path, over) | Catch | Entry |
|---|---|---|---|---|---|---|
| **Hajwala** (default) | rear | 40° (sd 0.5), 96 → 90, 7°, 9 m | 39 > 35 > 42 | 2.54 s, 83, 7°, 3 m | 0.78 s | lever / flick; tapped lane change 2.6° |
| **Kick** | rear | 45°, 95 → 86, 11°, 13 m | 43 > 39 > 50 | 2.53 s, 83, 7°, 3 m; gas 360 2.80 s at 78 | 0.83 | power-over at 60: 20° in 0.52 s, holds 46; double tap at 120: 20° in 0.25 s, holds 44 |
| **High Angle** | rear | 54° (sd 0.6), 95 → 85, 7°, 9 m | 53 > 47 > 56 | 2.53 s, 83, 7°, 3 m | 0.90 | 0.6 s presses chain 41-53° inside 3 m |
| Classic | rear | 39°, 96 → 90, **73°, 81 m** | 39 > 32 > 37 | 2.54 s, 83, **20°, 22 m** | 0.72 | gas + lock at 50/80: 1-3° |
| **Tafheet** (default) | front | the lever: 42° for 3 s, 100 → 65, 12°, 3 m; the gas pulls it straight (31 → 0 in about 2 s, 96 → 128) | — | 2.55 s, 78, 7°, 4 m | 0.62 | lever |
| **Lift-Off** | front | short: the gas pulls it in at 12°/s | — | 2.55 s, 78, 6°, 4 m | 0.60 | full-key lift at 100: 32° |
| **Pivot** | front | the gas pulls it in; brake and gas together 31 → 39° in 0.5 s, 97 → 94 | — | lever | 0.68 | left-foot brake (gas and brake) at 100 with the key held: 46°; braking into a turn off the gas at 60: 8°, no throw |
| Classic | front | 22°, 99 → 98, **57°, 76 m** | — | 2.55 s, 78, **21°, 26 m** | — | — |
| **Rally** (default) | all, 45:55 | 18° (14-25), 97 → 95, 8°, 9 m | 24 > 18 > 25 | 2.83 s, 82, 5°, 3 m | 0.70 | left-foot brake at 100: 32°; braking into a turn off the gas at 60 / 90: 7° / 6° (Classic 8°) |
| **Drift Mode** | all, 20:80 | 39°, 96 → 89, 7°, 8 m | 41 > 36 > 42 | 2.62 s, 85, 6°, 4 m | 0.75 | chain 24-40° inside 5 m |
| **Tatweef** | all, 41:59 | 21° (sd 0.1), 97 → 94, **0°, 0 m** | — | 3.19 s, 79, 6°, 4 m | 0.70 | steered across the lanes |
| Classic | all | 33°, 96 → 83, **70°, 76 m** | — | 2.65 s, 83, **22°, 26 m** | — | — |

Launches are the car's own on every mode (Kamri rear drive 0-100 3.65-3.67 s, front drive 4.17-4.21; Batrol 5.13-5.17).

| Field | What it does | Which way |
|---|---|---|
| styles[].tuning | The mode's numbers: `line.*`, `drift.*` (above), `drivetrain.frontShare`, `tires.front.longitudinalGrip` (front and all-wheel drive take the rear's 1.9: at 2.3 the front-drive launch was 3.9 s but the 360 took 3.42 s and the catch 1.25), `steering.throwYawRateDegPerSec` (the 360's rate: Rally 140, Tatweef 125, the rest 150) and `steering.throwFinishFromDeg` 15 for front drive and Rally, 20 for Drift Mode (the hands-off catch's authority from there) | — |
| order | Shift+O's order; within a drivetrain the first is its default (Classic, the free tyre). The garage lists tyres in `CosmeticsConfig.items` order | — |
| layoutName | The drivetrain's name over the garage's tyres and on the spawn menu's cards | — |

**The owner's feel knobs for drifting:** which mode is each drivetrain's default (`order`) and what the tyres cost (`CosmeticsConfig` items, `price`); `line.hold` (how straight a held slide runs) and `line.steerG` (how fast the wheel moves it across); `holdDecayDegPerSec` with `holdMinDeg` / `holdMaxDeg` (how far the gas widens a slide); `featherDegPerSec` / `kickDeg` / `kickDriveScale` (how a lift and a stab feel); `dialMaxDeg` / `dialIntoScale` (how much the wheel grows the angle); `steering.throwYawRateDegPerSec` (how fast a 360 comes round); `FRONT_DRIVE_GRIP`; and each car's `layout` in the catalog.

## twoWheel
| Field | What it does | OS | INIT | 2W |
|---|---|---|---|---|
| liftTorque | Roll torque while lifting. **15,000** is the shipped value. 18,000 was tried for a bigger first tip and came back as too strong and overwhelming; 12,000 took a second and read as heavy; 20,000 with less damping overshot to 58 with the tip at 62. | — | — | ↓ (gentler arrival) |
| gravityCancel | Fraction of gravity's restoring torque cancelled while balanced. 1 = neutral pendulum, which needs nothing from the driver. 0.93 leaves enough gravity in that an ignored car drops back and lands in 3 s and a tap every 1.5 to 2 s keeps it; 0.9 needed one every second. This is the difficulty knob. | — | — | ↓ |
| targetRollDeg | Angle where lifting hands over to balancing. Keep below atan(tire grip) ≈ 45° or the base slides out. | — | — | ↓ |
| leanTorque | Constant outward push while balanced. Keep it small: throttle already pushes the car outward (only the grounded rear drives, so gas yaws the car away from the low side). At 400 the car leaned in at 12°/s under 0.4 throttle and a tap was erased in half a second; at 150 it wobbles slowly (from 40° up to 50° and back to 28° over 2 s with no input) and three E taps hold it at 40°. | — | — | ↓ |
| instability | Extra outward push per degree above targetRollDeg. 8. | — | — | ↓ |
| rollDamping | Resists roll rate while balanced. 60: this is the "heavy" knob. 80 made every tap answer slowly; 45 let the lift overshoot to 58°. | — | — | ↑ |
| leanInTorque | Gain of a fresh press toward the lifted side. With the tap envelope it lands all at once and decays, and it also rewinds the balance spring, which is most of what "keeps it up". 5,500. | — | — | ↓ |
| leanOutTorque | Gain of a fresh press toward the grounded side. This is the catch: 4,500 drops the car about 12° a tap; 6,000 was 16 and too much. Held, it lands the car in 0.35 s. | — | — | ↑ |
| tipRollDeg | Where the controller lets go. Set past the static tip (≈56°) so a tip is a real fall. | — | — | ↑ |
| rimGripStartDeg / rimGripBoost | Roll where rim dig-in starts and how much grip it adds. Without it the base slides out at ~45° and a tip is impossible. | — | — | ↓ boost |
| landingDamping | Softens the drop back to four wheels. 30: a drop should be a drop, not a float. | — | — | ↑ |
| suspensionBias | Loaded-side spring multiplier while lifted. | — | — | ↑ |
| minLiftSpeedKmh / fullLiftSpeedKmh | Nothing lifts below the first (90, the owner's rule: a tap at 75 does nothing, at 95 it lifts); lift torque scales up to full at the second (100). | — | — | ↑ min (harder to start) |
| holdFadeSpeedKmh | The balance controller's authority fades from full at minLiftSpeedKmh to nothing at this speed (60), so a car that stops keeping its speed up comes back down on its own even while the driver is tapping: measured, lifted at 100 with the gas off and a light brake, under 90 at 3.2 s and landed at 4.5 s. | — | — | ↓ |
| leanHoldDecaySeconds / leanHoldFloor / leanInHoldFloor | Tap envelopes. A fresh press lands the whole lean gain at once, then decays to the floor over the decay time while held. The catch key decays to leanHoldFloor (0.3), so a held catch is a landing. The key toward the lifted side decays to leanInHoldFloor, which is **0.3, the same as the catch key**: held, it stops pushing rather than carrying the car over. 1 makes a held key topple in 1.1 s, which was tried and came back as too punishing. | — | — | ↑ floor |
| balanceSpring | Spring toward targetRollDeg while balanced, Nm per degree. 320 was a magnet; 160 held the car by itself; 110 needs working. | — | — | ↑ |
| balanceSpringOneSided | **false**, the shipped setting: the spring works both ways, so it lifts a sagging car and pulls a high one back down, and the car settles to a hover near the target instead of going over. true makes it lift-only and silent above the target, which is what made leaning on the in-key topple. The two together (true plus leanInHoldFloor 1) are the unforgiving version. | — | — | false |
| balanceSpringDecaySeconds / balanceSpringFloor / balanceCancelFloor | The rhythm. The mode latches on a tap, and the spring then winds down to its floor over the decay time with no tap toward the lifted side; the gravity cancel winds down on the same envelope to its own floor (a fully cancelled pendulum is neutral at every angle, so without this the ignored car hovered at 9 degrees). Measured at 90 km/h: one tap lifts to 35 and the car lands itself in 4.4 s; a tap every 2 s holds 16 to 30; every 3 s is the edge. The engine's torque on the grounded rear holds the car up too, which is why the cancel floor went 0.85 to 0.8 with the torque bump. Longer decay or higher floors is a lazier ride; both floors at 1 never sinks. | — | — | ↑ decay |
| landHoldSeconds | The key toward the grounded side held this long is a landing, not a catch: the controller lets go and the car comes down in about half a second. | — | — | — |
| tapBoost / tapBoostFullDeg / tapBoostSeconds | The keep-up tap's lift: a pulse that swells to tapBoost of liftTorque halfway through tapBoostSeconds and back, full once the car has sagged tapBoostFullDeg below the target, less the closer it is, nothing above it (tapping cannot flip the car). 0.6 over 0.5 s; the carry does the lingering, so this only has to lift. | — | — | ↑ |
| carrySeconds / carryTapSeconds / carryFadeSeconds | The carry: after the launch (carrySeconds) and after each tap toward the lifted side (carryTapSeconds) the balance holds firmer, at full until the last carryFadeSeconds and then fading to normal. The catch key ends it at once. Measured at 100 km/h, one tap: above 25° for 2.5 s and down at 3.7 s (was 1.2 and 2.6); a tap every 2 s: above 25° for 5.2 of 9 s and never lands (was 3.0 and landed); every 1.5 s: holds 20-36° (was 11-34). Longer is a lazier ride. | — | — | ↑ |
| carrySpring / carryMaxTorque | How firm the carry is: carrySpring extra balanceSprings on the error from the target, capped at carryMaxTorque. The cap is what keeps it smooth: uncapped, a tap at 15° jolted the roll rate 214°/s in a step; capped at 3000, tap jolts are 16-31 (one rescue at the drop point, 69). A magnet-like hold is carrySpring up with no cap. | — | — | ↑ |
| dropReleaseDeg / dropFadeSeconds | Sagged under this with no tap toward the lifted side, the controller lets go over dropFadeSeconds (a one-frame cut was a jolt; a tap during the fade catches it) and gravity drops the car: it lands at 66°/s instead of being lowered in at 20. Lower keeps a slow-tapping driver up longer but lands softer; 0 lowers it all the way, as before. | — | — | ↓ |
| touchdownSeconds / touchdownDampingScale | After a two-wheel landing the suspension damping starts at this fraction and eases back to full over this long, so the drop rocks the car and then settles without a snap. 0.35 held flat for 0.6 s bounced it back up to 11.8° at 214°/s; 0.6 easing over 0.8 s is the shipped value. Lower scale or longer is a bouncier landing. Never touches ordinary driving. | — | — | — |
| leanAttackSeconds | A fresh lean press ramps to full over this long instead of landing on one frame. 0.06: short enough to read as a tap, long enough that the tap is not a jolt. | — | — | — |
| steerScale | Steering lock while lifted. 0.3: a 0.3 steer toward the low side for 0.3 s drops the car 17°, which is the lever a real skier uses. Steering is the strongest balance lever on two wheels (toward the low side drops the car, away lifts it) and at full lock a short tap flips it. Measured at 80 km/h with 0.22 and steerAwayScale 0.5: a 0.5 tap toward drops 10°, the same tap away leans 20° and is still catchable, a full-lock tap away tips. Raise for a twitchier, more expert car. | — | — | ↓ |
| steerAwayScale | Extra scale on a turn away from the low side while lifted, the direction that flips the car. Toward the low side keeps the full steerScale. | — | — | ↓ |
| yawDamping | Steady yaw damping while lifted, Nm per °/s: the driver's micro-corrections, so a natl runs straight. Measured at full throttle: 3° of heading drift over 4 s at 250. | — | — | ↑ |
| sidePickLean | Lean magnitude that picks the roll side (E/right = roll right). With nothing held, as when touch opens the mode with NATL, the car rolls left. | — | — | — |
| sidePickRollDeg | While lifting below this roll, a lean the other way still flips the side. This is what lets a touch player pick the side after NATL has already started the lift. | — | — | — |
| balancedEntryMarginDeg | Lifting hands over to balancing this many degrees before the target. | — | — | ↑ (earlier handover, less overshoot) |
| landedRollDeg | Roll under which the car counts as landed. | — | — | — |

## input
Lean is deliberately not ramped on any platform: balancing wants the torque the instant the
key or button goes down.

| Field | What it does |
|---|---|
| keyboardSteerRampPerSec / keyboardSteerReturnPerSec | Digital steer ramp. 4 = full lock in 0.25 s. |
| touchSteerRatePerSec | How fast the wheel chases the touch steer buttons, in full-locks per second (the buttons ramp their own ask first, 4.5/s out and 8/s back, in `HudLab/LayoutD.luau`). 8 = lock to lock in 0.25 s. Higher = snappier, lower = calmer. |
| gamepadDeadzone / triggerDeadzone | Stick and trigger deadzones. |

## camera
| Field | What it does |
|---|---|
| positionLag / directionLag | Smoothing rates (1/s). Lower = lazier camera. |
| arrival.yawDeg / holdSeconds / rate / seconds | The first drive after the welcome only (2026-11-11): the chase camera starts 140° round the car from behind (by its nose, the new plate in view), waits 1.2 s while the welcome's dark cover lifts, then comes behind at 1.7 /s (in place of directionLag) for 2.6 s. Every other spawn starts behind the car as before. Not seen in Play yet | yawDeg 0 turns it off; more yawDeg starts further round the front; lower rate is a slower swing; longer hold shows the nose for longer |
| profileBlendRate | How fast profile parameters cross-fade (1/s). |
| minSpeedForSwingMps | Below this the camera ignores velocity direction. |
| swingMaxDeg | The camera swings toward the way the car travels (a profile's driftSwing) only while the nose is within this many degrees of it; past that it stays behind the nose (the car is backing up or spun). 90; ClipModes' Hajwala Game, which rides past side-on, asks for 135. |
| driftProfileEnterDeg / driftProfileExitDeg | Drift angle that switches to the drift profile and back (hysteresis). |
| followAhead | The follow carries this share of the car's own velocity, so at a steady speed the camera trails only (1 - followAhead) of v / positionLag. 0.7 (speed-feel, 2026-10-05): at 0 it trailed 8.4 m extra at 240 km/h and the car shrank to a speck; under acceleration it still pulls back. 0 is the old follow. |
| shake | A faint pitch and yaw shake with speed, from fromKmh to fullKmh, up to maxDeg, at about hz (130 / 320 / 0.2 / 7; 300 / 0.18 before the extra 10%). Subtle: the car must never look unstable. 0 maxDeg is off. |

### camera.profiles.normal / drift / twoWheel
The two-wheel profile is active while lifting or balanced; the drift profile past the enter angle; normal otherwise.
| Field | What it does |
|---|---|
| distance / height / lookHeight | Where the camera sits and aims, metres. |
| lateralOffset | Sideways offset: toward the lifted side on two wheels (airborne wheels in frame), toward the outside of the slide in the drift profile. |
| driftSwing | 0 follows from behind the heading, 1 from behind the velocity direction. 1 in normal and drift since 2026-11-28 (the clips' camera). |
| noseLook | The look turns this share of the way from the car toward where its nose points, about the camera's own position (CameraRig), so in a slide the road turns in the frame and the car sits off centre. 0.4 in normal and drift since 2026-11-28 (the clips: 2026-11-28 in "arcade"); 0 on two wheels and in the feels from before the weave. |
| maxHorizontalFov (camera) | The widest the view may get across: 126 degrees, what a 16:9 screen sees at 96 vertical. The profiles' FOVs are vertical, so without it a 19.5:9 phone saw 135 across; it stops at 84 vertical there. |
| baseFov / fovPerKmh / maxFov | Speed-widened field of view (vertical, degrees). Normal 70 + 0.11 per km/h up to 96 (81 at 100, 92 at 200), drift 74 + 0.1 to 98, two-wheel 72 + 0.07 to 90; it was 0.08 up to 85 (speed-feel, 2026-10-05). A wider view streams the roadside past faster at the edges; the car looks smaller. |
| rollFollow | Fraction of the car's roll applied as horizon tilt. Two-wheel profile only, by default. |

### camera.views (client `CameraViews`)
Views to drive in, cycled with **V** or the phone's CAM button (left of STYLE); the name shows for a moment ("VIEW: CLOSE"). The choice is the LocalPlayer attribute `CamView` (a view's id) and lasts the session. The owner, 2026-10-10: "create different views for when im driving the car (at least 5 for testing purposes, feels to far and zoomed out right now)"; after trying five (with LOW, roof height looking level, and HIGH, looking down from 3.35 m): "make chase defauly have close and far be sepperate options". Each view is where the **normal** profile sits and how wide it sees; drift and two-wheel keep their own difference from normal, scaled: distance and lateralOffset by the view's distance over normal's, height by its height over normal's, lookHeight and both FOVs moved by the view's, fovPerKmh scaled so each view reaches its maxFov at the same speed. FAR is normal as it was, the camera from before views. The first view is where a session starts.

Heights are from the chassis's centre (1.0 m above the road on the Krown Vik Fleet). Closer in at the old height and aim, the car ran off the bottom of the screen (CLOSE at 5 m, 1.7 up, aim 0.8: its tail at 1.35 of the screen's height), so each view's height and aim (lookHeight; below 0 aims under the chassis's centre) were fitted in Studio on the Krown Vik Fleet, the biggest box (6.5 m with mirrors and tips), to keep the whole car on screen with the horizon showing. Measured parked, as fractions of the screen's height from the top:

| View | distance / height / lookHeight (m) | baseFov → maxFov | Car on screen | Horizon |
| CHASE 28 (CHASE 2026-11-28 to 12-05) | 4.35 / 1.35 / 1.35 | 75 fixed | rear 0.39 of the height across at 160 km/h, bumper's foot 0.89, roof 0.55 | 0.50 |
| CHASE (until 2026-11-28 and again since 12-05; HIGH, its duplicate, removed) | 6.2 / 1.75 / 0.15 | 66 → 88 | 0.41-0.88 | 0.30 |
| CLOSE | 5.3 / 1.35 / -0.25 | 64 → 84 | 0.34-0.96 | 0.26 |
| FAR | 7.5 / 2.6 / 0.8 | 70 → 96 (the old camera) | 0.49-0.83 | 0.33 |

CHASE 28 (CHASE from 2026-11-28 to 12-05) was fitted to the owner's clips (ig_vids; "arcade" below): each clip's frame is 1180 x 1300, and on a straight its car's rear is 0.38 of the frame's height across, the horizon level through the middle, the bumper's foot 0.89 down and the roof 0.58; the view does not widen with speed. Its distance is at rest: at 160 km/h positionLag and followAhead leave the camera about 1.8 m further back, which is where it was fitted (a run at 240 km/h shows the car smaller).

Closer: smaller distance. Lower: smaller height. Car higher on screen: smaller lookHeight (aims lower). Less zoomed out: smaller baseFov and maxFov. The car's tail sits behind the bottom-middle tacho in every view.

**The HAJWALA views** (2026-12-05; the owner: "make some more car angles that resemble more the hajwala games where it looks like the front is moving and back is swinging"). Two fields every view has, 0 on the others:
- `pivot`: metres toward the nose from the chassis's centre that the camera follows and looks at. On the front axle (1.4) the car turns about its front in the frame, so the front holds still and the back sweeps across. Bigger: the nose stiller, the back's swing bigger.
- `pathFollow`: takes the profiles' driftSwing that share of the rest of the way to 1, the camera straight behind the car's path whatever the nose does (not on two wheels). Lower: the camera turns with the car again and the swing shrinks.

| View | distance / height / lookHeight (m) | FOV | pivot | pathFollow |
|---|---|---|---|---|
| HAJWALA | 6.8 / 1.9 / 0.3 | 66 → 88 | 1.4 | 1 |
| HAJWALA LOW | 6.0 / 1.3 / 0.5 | 70 → 90 | 2.0 | 1 |
| HAJWALA HIGH | 8.0 / 3.0 / 0.2 | 64 → 86 | 1.4 | 0.8 |

Measured on the Kamri (Hajwala feel, phone ramp, 150 km/h, full lock right 1.5 s then left 1.5 s; peak slide 55 to 57 degrees). The nose and the tail bumper's place across the screen (0 the left edge, 1 the right), every frame from the first steer:

| View | Nose across | Nose's travel (summed) | Tail across | Tail's travel (summed) |
|---|---|---|---|---|
| CHASE | 0.45-0.55 | 0.20 | 0.43-0.57 | 0.28 |
| HAJWALA | 0.48-0.52 | 0.09 | 0.37-0.62 | 0.51 |
| HAJWALA LOW | 0.49-0.51 | 0.03 | 0.32-0.67 | 0.71 |
| HAJWALA HIGH | 0.48-0.52 | 0.08 | 0.40-0.60 | 0.42 |

In CHASE the whole car shifts about the middle; in the HAJWALA views the nose stays within a few hundredths of the centre and the tail swings nearly twice (HAJWALA) to two and a half times (LOW) as far, staying on screen.

**DRIVER** is the fourth view, first person (`camera.firstPerson` below). It is only for cars in `CarCockpits`; on any other car (only the generated Kamri, off the menu, since 2026-11-08) the view in use is CHASE and V skips DRIVER, while `CamView` keeps it for the next car with a cabin.

### camera.firstPerson (client `CameraRig`, `SteeringWheels`; `CarCockpits`)
First person from the driver's seat, with the steering wheel turning (the owner, 2026-11-07: "work on the first person view for all of them and the steering wheel moving also in first person"). The eye sits at the car's `CarCockpits.eyeM` and moves rigidly with the cabin, roll and pitch included. The local character is hidden on this client only. The chase camera keeps following underneath, so switching back is seamless.
| Field | What it does |
|---|---|
| baseFov / fovPerKmh / maxFov | Vertical degrees (70, +0.05 per km/h, up to 82). At 74 the roof lining took the top third of the screen in the sedans. Narrower = less roof and dash, more road. |
| glassClear | The car's own glass while in first person, as a LocalTransparencyModifier (0.6): the Krown Vik's tint was a milky sheet from the seat. Higher = clearer. Others still see it tinted. |
| lookIntoSlide / lookIntoSlideMaxDeg / lookIntoSlideRate | In a slide the view turns toward the way the car is travelling, by this fraction of the slide angle (0.5), at most 40°, following at 6/s. 0 keeps it on the bonnet. |
| maxLookYawDeg / maxLookPitchDeg | How far free look turns the head (140 each way, 50 up and down). The same drag that raises the chase camera looks down here. |
| shakeScale | The speed shake as a fraction of the chase camera's (0.4): the eye is fixed to the car, which already carries the road. |
| wheelTurns | How far the steering wheel turns at full lock, each way: REAL 450° (the owner's pick), HALF 180°, QUARTER 90°. Chosen in SETTINGS (WHEEL TURN), kept on the LocalPlayer attribute `WheelTurn`. The wheel follows the front hubs' angle over `steering.maxSteerDeg`, so it counter-steers in a slide as the tyres do, on every car this client sees. |
| wheelDrawDistanceM | Steering wheels turn only on cars this near the camera (40 m). |

**`arms`** (client `CockpitArms`; branch `first-person-arms`, an experiment; the owner, 2026-11-07: "can u try make it so that the characters arms also show?"). The avatar sits 0.1 to 0.4 m ahead of and below the eye, so its own shoulders would float in front of the camera; these are copies of its arms (its colours and shirt) for this client only, each bent at the elbow from a shoulder under the eye to a grip on the rim. ARMS in SETTINGS (the LocalPlayer attribute `FirstPersonArms`) switches them off.
| Field | What it does |
|---|---|
| shoulderM | Each shoulder from the eye, car metres: 0.2 out, 0.26 below, 0.06 behind. Lower shoulders: flatter forearms, less arm on screen. |
| upperArmM / forearmM / handM | Segment lengths (0.30 / 0.27 / 0.09 m, an adult's). Longer arms bend less at the elbow. |
| thickness | The avatar's arm thickness times this (0.7; 0.8 read chunky across a turn). |
| gripDeg | Where the hands hold the rim, degrees each side of the top (60: ten to two). |
| followDeg | The hands turn with the wheel this far, then the rim slides through them. 720: past every wheel turn, so they hold on all the way and the arms cross over (the owner: "make sure the arms follow the wheels all the way ... even if they cross over"). Checked at 180°, 270° and full lock (450°) on the Sonatta. 60 keeps the arms apart (ten to two turns only to twelve and four). |

Per car (`src/shared/CarCockpits.luau`): `eyeM` (0.29 m above and 0.62 m behind the wheel's centre, lowered where the lining still filled the view: Akord 0.05, Kamri SE 0.03, Krown Vik 0.04), and `wheel` (the pieces, the pivot and the column axis, fitted from the pieces' own triangles; every column leans back 18 to 28°). Higher eye: more bonnet and roof. Further back: smaller wheel.

### CarDashes (working dash gauges; client `DashGauges`)

The speed and rev needles in the dash of the car you drive, for the cars whose store model came with gauges (the owner, 2026-11-08: "yea put those guages back"). Each dial is an invisible part placed in car space (`posM`, `rotationDeg`, `sizeM`, like a catalog piece) with a SurfaceGui on `face`; the needle turns `zeroDeg + degPerUnit * value` degrees clockwise from the canvas's left, held at `maxDeg`. `reads` is `speedMph` (the dials are marked in mph) or `rpm`.

| Car | What it is | Needles |
|---|---|---|
| Krown Vik | the store kit as it was: white needles, backlit numbers (0-160 mph, 0-7 x1000) and a gear and clock screen, on its blank dial openings | -30 + 1.5 a mph; -30 + 0.03 a rpm |
| Tahu | its own red needles on its printed dials (the store kit was behind the dash, the wrong way round) | -7.5 + 1.67 a mph to 120; -9.8 + 0.03374 a rpm to 6000 |
| Kamri SE | its store blue needles, on square screens, the rev dial moved 4 cm onto the printed centre | -15.6 + 1.553 a mph to 140; -96 + 0.01572 a rpm to 8000 (its screen is turned a quarter) |

Measured in Studio: the Tahu's hubs sighted from two eyes, each needle fitted to its printed numbers (within 3 degrees). The Tahu and Kamri SE dials print their own needles, which stay visible at rest beneath ours. To move a needle onto a printed number, change `zeroDeg` (the whole sweep) or `degPerUnit` (the spread); `needle.lengthPx` / `widthPx` / `startPx` size it on its 210 px canvas.

### camera.freeLook (client `FreeLook`)
Looking around while driving (the owner, 2026-10-10: "allow me to freelook while driving, resets after i a) on phone let go or b) on pc resets after a seccond or 2 in the same mouse position"). The camera swings round the car from where the follow put it: yaw all the way round, pitch from minPitchDeg (lower, looking up) to maxPitchDeg (higher, looking down). The follow carries on underneath, so the glide home lands on a camera that kept up. The glide starts and ends slowly (smoothstep), so it never snaps.
| Field | What it does |
|---|---|
| degPerPixel | Mouse: degrees per pixel moved while the **right button** is held (0.25). The cursor stays put while it looks (MouseBehavior LockCurrentPosition), so the view turns as far as you like. Any movement looked at first, but then the cursor could not reach a button without swinging the view (the owner: "will make it hard to click buttons... thing of an alternative"). |
| mouseHoldSeconds / mouseReturnSeconds | Mouse: after the button lets go, the view holds this long (1.5), then glides home over this long (0.6). |
| degPerScreen | Touch: degrees per screen width dragged, across and up/down (180). Only a drag that starts away from the controls looks (each control is Active, so its press arrives processed). |
| touchHoldSeconds / touchReturnSeconds | Touch: after the thumb lifts, the view holds this long (0.5), then glides home over this long (0.9). It sprang back at once at first, fastest at the start (6/s, about 0.5 s; the owner: "on mobile have it be a bit less 'eslastic'"). Longer = calmer. |
| minPitchDeg / maxPitchDeg | How far the camera may swing below and above where the view puts it (-10 / 40). |

## speedFeel (client `SpeedFeel`)
Speed you can feel (speed-feel, 2026-10-05). The desert highway is wide and sparse, so little streams past the camera at any speed. **Studio:** the LocalPlayer attribute `SpeedFeelKmh` forces the speed these and the camera read, so a parked car can be framed at 200 km/h.

| Field | What it does |
|---|---|
| lines.fromKmh / fullKmh / perSecond | Faint speed lines in the outer ring of the screen, running out from the point the car is heading for: none under 110, 60 a second at 230 (140 and 280 until 2026-12-28). None in the DRIVER (first person) view, where they ran across the dash (the owner, 2026-12-11). Only while the car goes where the camera looks: through a lever 360 at 190 they fade out from 1.2 s, when the car is backwards, and come back as it comes round. World-space particle streaks were tried first and read as smudges on the road from a chase camera. |
| lines.lifetime / innerRadius / midRadius / outerRadius / avoidDeg | Each lives 0.18-0.3 s, born between 0.5 and 0.75 of the half-diagonal and gone by 1.1; none within 35 degrees of straight down, where the car is. |
| lines.length / thickness / transparency / color | 0.08-0.2 of the half-diagonal (longer with speed), 3 px, 0.7 at their brightest (0.82 and 2 px were all but invisible in a still at 220). |
| wind.soundId / fromKmh / fullKmh / volume / pitchMin / pitchMax | A wind roar under the engine (Creator Store "loop_wind_05"), rising from 60 to full at 280 km/h, to 0.45, its pitch 0.8 to 1.25. Empty id is off. |

## road
| Field | What it does |
|---|---|
| lengthM / widthM / thicknessM | The straight. Segments are split automatically under Roblox's 2048-stud part limit. |
| dashLengthM / dashGapM / dashWidthM | Centreline dashes. |
| curveRadiusM / curveSweepDeg / curveSegments | The gentle left curve at the end. |
| padStartM / padLengthM / padWidthM | Transition pad: a wider stretch of the straight (default 900 to 1300 m, 160 m wide) for left-right swings. Edge lines mark its start and end. |
| bayLengthM | Parking bay depth. The bay and the player spawn sit on the transition pad's right-hand wing when the preset has a pad, behind the start line otherwise. |
| groundTileM | Sand ground tile size; the plane covers the straight, the curve and 500 m of run-off. |

## spawn
| Field | What it does |
|---|---|
| spawnHeightM | Cars spawn this far above rest and settle on their springs. |
| slotStartM / slotSpacingM | Bay slot layout, one per player. |
| settleSpeedMps / settleSeconds | A driverless car below this speed for this long is anchored. |
| fallBelowM | A car this far under the road is re-parked in its bay (self-healing). A destroyed chassis respawns the car. |
| swapRayM | A car picked from the menu replaces the old one where it stands, upright and facing the same way (the owner, 2026-12-11; it went to the bay before). The ground is looked for this far under the old car (40 m); with none, with no car yet, or with the car held in the garage, the bay is used. Measured: old car at (148.8, -5647.3), new one settled at (149.2, -5647.3), same heading. |
| exitGapM / exitLiftM | Leaving a car puts the driver beside the driver's door: this much clear space from the car's side (1.0 m), this far above the chassis centre (0.5 m). Up the gap if players land against the door. |

## autoFlip
Client-side, for the car you are driving (client `AutoFlip`, maths in shared `AutoFlip`). Owner, 2026-10-04: flip the car back over "seamlessly/naturally" when it capsizes; then the scripted roll was "to robotic": "if i get into a flipped (upside down or flat state) i can like turn my wheels to reflip back to normal ... make it look more natural", without waiting. A capsized car lying on something is rolled by a real torque about its long axis (a `RightingTorque` on the chassis, apart from the sim's, which keeps running): steer and it heaves up off its edge, tips past the balance point and drops onto its springs; let go and it falls back. Untouched, after a moment at rest it rolls itself the same way. Only a car wedged where it can't roll gets the old scripted roll, as a last resort. The R reset (back to the road) is unchanged.

Measured on the Kamri 07 (Studio, 2026-10-04): off its side steering, upright in 0.6-0.7 s, landing with one small bounce, settled within 0.2 s more; off its roof steering, 1.7 s (it rolls over its side, about 3 m across the road); hands off, 0.7 s at rest then up, 1.5 s off its side and 2.7 s off its roof from when it landed.

| Field | What it does |
|---|---|
| enabled | Master switch. |
| tiltDeg | Past this lean from upright, with no wheel on the ground, it counts as capsized (on its side or roof). 75: a natl balances at 35 and lets go at 62, so a natl never trips it. Lower catches a car resting at an angle against a dune; never below 62. |
| steerDeadzone / roofChoiceDeg | Steering past 0.15 rolls it. On its side either way rolls it back up the short way (steering "into the ground" used to roll it on over the roof and round, 270 degrees and 4 m across the road); past 135 degrees of roll (on or near its roof) the way you steer picks the side it goes over. |
| rollRateDegPerSec | The roll rate it is driven toward (120 deg/s); past the balance point gravity speeds it to about 200 as it drops onto its wheels. Lower reads heavier. |
| rollGain / rollTorqueG / rollRampSeconds | How hard it chases that rate (20 a second, so it pushes at the cap until rolling), the most torque, as a multiple of what holds the car's weight at half its height off its edge (1.5), and how long the push takes to build (0.35 s). At 2 with no build-up it jumped to 115 deg/s within 0.05 s and read as a machine; this heaves it up. Too low and it can't lift off its side: never below about 1.2. |
| releaseTiltDeg | It lets go once this upright (40 degrees), past the balance point, and gravity and the springs finish the landing. |
| groundGapM / rollMaxSpeedMps / rollMaxFallMps | Only a car lying on something can be rolled: its centre within half the car's cross-section diagonal plus 0.5 m of the ground, slower than 40 m/s, and (to start) falling slower than 1.5 m/s, so a tumble through the air can't be steered. The speed limit was 6 m/s, and a car on its roof slid a long way before it got that slow (owner, 2026-10-04: "make it so that i can flip back before coming to a complete halt"); now it can be rolled while it still slides. Rolling itself still waits for it to stop. |
| restSpeedMps / restSpinDegPerSec / settleSeconds | Untouched, it rolls itself once it has been slower than this, turning slower than this, for this long (0.8 s): the crash has finished. Shorter = sooner. |
| giveUpSeconds | If rolling itself hasn't got it up in 3 s (wedged against a wall, say), the scripted roll below takes over. |
| flipSecondsPer90 | The scripted roll (last resort): how long per 90 degrees, 0.75 s off its side, 1.5 s off its roof. |
| clearanceM | Gap kept under the edge the scripted roll pivots on (0 at the start and the landing), so it lifts over the edge rather than scraping through. It pivots on its real outline (each part's corners, not a box round the car) and lands at its rest height with its tyres where they sit on loaded springs: off its side in 0.67 s with 0.26 m of lift, landing within 1 cm of its rest height; off its roof in 1.44 s with 0.69 m. |
| cooldownSeconds | After a scripted roll, how long before it can roll itself again (a car that lands on a slope and tips once more). |
| clearShiftsM | Where the scripted roll would stand it must be clear of walls, pillars and other cars, and so must the way there (checked every half metre, so it never rolls through a wall to a clear spot beyond). These sideways shifts are tried in turn; if none is clear it stays down and R resets it. Measured: against a wall at its roof it stood up 1.25 m clear of it; boxed in by walls 0.95 m each side it stayed down. |

## effects
Visual only; the physics never reads any of these. Client-side: skid marks and the screech for the car you are driving (DriftEffects); tyre smoke and dust on every car (TireSmoke, heat, load and dust model in shared TireHeat).

| Field | What it does |
|---|---|
| enabled | Master switch for smoke, marks and wheel spin-up. |
| smokeMinSpeedMps | Below this speed there are no skid marks and no screech. Smoke has its own rules (a burnout smokes standing still). |
| tireHeat.gripSlipDeg / gripSlipRatio | What a gripping tyre takes up without its tread sliding: 8 degrees of slip angle, 12% of spin or lock, both scaled with rolling speed. Only motion beyond it heats the tread. Without it plain cornering at 40 km/h (fronts at 7 degrees, measured) slid 1.35 m/s and fast grippy corners would smoke. Lower = smoke on harder cornering. |
| tireHeat.frontSideShare | Share of a front tyre's sideways slide that heats it (1). Owner, 2026-10-04: first "tone it down a bit" (0.4: then the fronts smoked only when the car was truly sideways), then "the front wheels have no tire smoke, make it more like it was before", with the front on the camera's side smoking. In a drift the chase camera looks at the outside of the turn, and the outside front carries the weight, so it smokes most (in a flick drift 1.0 against 0.3-0.5 for the far front, which the body hides). Lower to tone the fronts down again; 0 for no front drift smoke. Sideways only: a front lock-up under braking smokes in full whatever this is. |
| tireHeat.frontLoadSwap | The two fronts take each other's load share (true), so their smoke is the other way round: the loaded outside front of a drift, which would smoke hardest, smokes least and the light inside one most (flick drift: inside front 1.0, outside 0.2-0.5; without it, outside 1.0 and inside 0.3-0.5). Owner, 2026-10-04: "the way the front 2 tires smoke works, reverse it". false puts it back. The rears are untouched. |
| tireHeat.slideStartMps / slideFullMps | Contact-patch slide speed (beyond grip) where the tread starts heating, and where it heats flat out: 1.5 / 8 m/s. A committed drift at 60 km/h slides the rears 7-9 m/s. |
| tireHeat.heatPerSec / coolPerSec | How fast a sliding tread heats and how fast it cools (2.2 / 1.3). A full slide starts smoking after about 0.15 s and is at full smoke after about 0.7 s; once it grips the wisps die over about 1 s. Faster heating = smoke snaps on; slower cooling = longer tails. |
| tireHeat.smokeHeat / wisp | Heat where smoke starts (0.3), and the share of smoke a hot tyre keeps giving off the moment it grips (0.18), fading as it cools. |
| smokeAxleGain.front / rear | Each axle's share of its own smoke: the wheel's level times this, capped at full (0.5 / 1.4; the owner, 2026-12-11: "it should be more from the back wheels and reduced from the front smoke"). 1 / 1 is the heat model untouched. Lower `front` for less front smoke still (0 = none, also in a front-drive burnout); raise `rear` for rears that reach full smoke at a lighter slide. Not driven or measured. |
| (heat and load) | Each wheel's heat input is scaled by its share of the car's weight from the sim's per-wheel loads (shared `TireHeat.loadShares`; 1 = an even quarter), and so is how hard it tears rubber off once hot: friction follows load, so the loaded outside rear of a drift smokes hardest and the light inside one less (a 0.5 share in a full drift still smokes at about 0.6). Not a field: it follows the sim. |
| smokeTexture / smokeTextureFallback | Roblox's own realistic smoke texture (rbxassetid://16830673704, from their volcano VFX tutorial): wispy, turbulent, near white, nearly opaque at its core. The first pass drew the built-in `smoke_main.dds`, a 128 px grey blob never more than a third opaque, which read as a soft grey ball however it was tinted. If the texture fails to load every emitter falls back to the built-in one. |
| smokeColor / smokeColorEnd | White at the tyre, a touch of blue-grey (232, 234, 238) as it thins. |
| smokeLightInfluence / smokeLightEmission / smokeBrightness | How much the scene's light tints it (0.25), how much it glows by itself (0.12), and a brightness lift (1.5). The texture's brightest is a light warm grey, and backlit at sunset the cloud read grey at 1; 1.5 reads white at sunset and light grey at night under the street lamps (checked), not glowing. Dust keeps brightness 1, so it stays its ground's colour. |
| smokeLayers.trail / wisp / billow / haze | Road smoke, four layers per tyre, born at the live contact patch (where the wheel's weld puts it, so it follows the springs) and laid by distance with `Emit` (shared `TireHeat.puffRate`: one puff every 1 / `perMetre` metres the patch travels, never fewer than `perSecond`, for a burnout). **trail**: the fresh smoke lying along the tyre's track, 3 a metre (14 a second standing) times the level, 0.8-1.3 s, 0.35 to 1.7 m, 0.45 to 0.72 see-through. **wisp**: its light twin (0.6-1 s, 0.25 to 1.1 m, 0.75 to 0.88) at the same 3 a metre times (1 - level), so every third of a metre gets a puff, full or light, and a fading slide thins to wisps instead of breaking into dots (shared `TireHeat.streamShares`; below `smokeWispTaper` 0.15 the wisps thin too, so the stream ends gently). **billow**: the softer cloud, 1 a metre (5 a second) times level squared, 2-3 s, 0.6 to 3.2 m, 0.6 to 0.82, fading in over its first 18% so it is only seen once grown into the trail, never as separate small balls. **haze**: a faint bank, 0.08 a metre (0.5 a second) times level squared, 4-6 s, 2 to 4.5 m, 0.88 to 0.93, fading in over 20%. `fadeIn` per layer is that share of life. All barely thrown (0.12 of the tread's slide at most for the trail, up to 1.5 m/s) and none carried along with the car. Owner, 2026-10-04: on the road the second pass was "patchy", it "bursts clouds and doesn't follow the wheels", and "a bit too much ... smoke and opacity": it was thrown up to 6 m/s, let out at a fixed rate a second that swelled and dipped by 0.6 (so at 70 km/h puffs landed 1-2 m apart, in bunches), born at the wheel's rest height, and twice as opaque. Other fields per layer: `power` (level exponent), `lifetime`, `sizeM` (birth, quarter, end), `transparency` (birth, half; clear at the end), `throw` and `maxSpeedMps`, `spreadDeg`, `drag` (Roblox's: halvings of speed a second), `riseMps` (climb it settles into), `inherit` (share of the car's velocity), `rotSpeedDeg`, `squash` (birth, a third, end; below 0 is wider than tall). Cost: four tyres at full round a parked car, median frame 16.6 ms against 16.7 with no smoke (95th percentile 30.7 against 25.3) on the Mac. The second pass's first sizes (up to 5 and 8.5 m) had taken that to 38.4: the cost is the screen area the puffs cover. More `perMetre` = a denser trail; lower `transparency` = whiter. Since 2026-12-11 (branch light-polish-temp; the owner: "increase tire smoke size a bit and enhance smoothness/continuity"): every layer about 15% bigger at the end (trail 2 m, wisp 1.3, billow 3.7, haze 5.2); the trail and wisps born bigger (0.5 and 0.36 m), laid at 3.5 a metre and seen from `fadeIn` 0.1, so the stream by the tyre does not bead at low frame rates (`Emit` lays a frame's puffs at one point: 0.83 m apart at 30 fps and 90 km/h). Puff area is up about a third: not measured on a phone; for cost, lower `sizeM` or `perMetre` first. |
| smokeTravelCapMps | Travel counted for laying smoke stops at 30 m/s, so a very fast slide doesn't pour out puffs without end. |
| smokePitchDeg | Fresh smoke rolls up off the road at 10 degrees above the tread's slide, not skimming it. |
| smokeAttackSeconds / smokeReleaseSeconds | The level the puffs are laid at eases toward the heat model's (0.14 s up, 0.45 s down; 0.1 and 0.3 until 2026-12-11, slower so smoke swells and thins instead of switching), so a tyre whose load or slip flickers over a bump doesn't stutter out bursts. |
| squash (per layer) | Trail -0.2, billow -0.4 at a third of its life easing to -0.25, haze -0.2 to -0.5, dust -0.3. A puff is a flat card facing the camera, and a round one low over the road cuts into it in a hard line; flattened, the cloud spreads along the road like settling smoke and the line all but goes (Studio, 2026-10-04). |
| smokeWindMps | The breeze the smoke drifts on, m/s along world X and Z ({0.4, 1.0}): Riyadh's shamal from the north-north-west (north is -Z), gently south-south-east. Applied as each emitter's Acceleration (drag times ln 2 times the wind, which settles a puff at the wind's speed under Roblox's drag), so the world's GlobalWind and the sky's clouds are untouched. 0 for still air. Road smoke only; dust has its own copy. |
| smokeZOffsetM | Each road puff is drawn this far toward the camera (0.15 m). It was 0.84 m, to keep big low puffs from cutting into the road in a hard line, but that drew any smoke up to 0.84 m behind the car's body in front of it: a far front wheel's smoke showed over the bonnet and wing while turning (owner, 2026-10-04: smoke "should only come from the wheels that are visable to me", the far one's "should not be visable through the car"; reproduced with the camera at the rear quarter). At 0.15 the body hides the smoke behind it, which shows only once it rises above or trails out behind the car, and the flattened, slowly rising puffs no longer cut the road (four tyres at full, chase view). Don't raise it past about 0.2. Dust keeps its own 0.84. |
| dust | Off the road: a tyre on any of `materials` (sand, ground, grass, mud, snow, salt) doesn't smoke (it never grips hard enough to cook its tread; its heat cools), it throws the ground up as dust at once, coloured from what the ray under it hit (a part's Color, or Terrain's material colour) and `lighten` 0.3 of the way to white. `amount` (shared `TireHeat.dust`): sliding from 1 m/s, full at 6; a fast rolling tyre lifts a thin trail too (up to 0.3 at 30 m/s, from 8). Eases in over 0.08 s and settles over 0.4 s. `layer`: 28 a second, 1-2 s, 0.4 to 3.2 m, thrown at 0.55 of the tread's slide, barely climbing. One ray a wheel every fourth step finds the ground. Other players' cars get the same relayed level; each client's own ray decides smoke or dust. Dust keeps its own copy of everything it once shared with the smoke (`texture`, `lightInfluence` 0.25, `lightEmission` 0.12, `brightness` 1, `zOffsetM` 0.84, `windMps`, `pitchDeg` 15, and its rate puffing by `pulse` 0.6 about `pulseHz` 1.8 times a second), its own attachment at the wheel's rest contact patch and its running rate, so road smoke tuning never moves it. Owner, 2026-10-04: on sand "it is perfect so preserve the way it works on sand exactly as is". |
| smokeRelayHz | The driver's client sends its four smoke levels at most this often (10), only when they change; the server checks the driver and stamps them on the car as the `TireSmoke` attribute. Other players see the driver's curve about 0.2-0.3 s late, eased. |
| remoteSmokeMaxM | Other cars smoke within this distance of the camera (150 m). |
| lowQualityLevel / lowQualitySmokeScale | Below this graphics quality (1-10; Automatic counts as full) smoke and dust rates are scaled by 0.5. |
| skidSlipDeg | Lay rubber above this slip angle, or whenever a wheel is saturated (spinning or locked). |
| skidLifetime | Seconds a mark stays on the road. |
| skidTransparency | How dark the marks are. |
| wheelSpinUpRate | How fast a driven wheel that has broken loose visually winds up to engine speed, and how fast a locked wheel stops. |
| screechSpinLevel | How much wheelspin alone counts in the tyres' sound on our own cars (the rest of the tyres: "Engines, exhaust and tyres" at the end). |
| engineAudio.gainSmoothSeconds | Smoothing on layer volumes, only to stop clicks. Longer makes throttle stabs sound late. |
| engineAudio.loadAttackSeconds / loadReleaseSeconds | How fast the layers follow the throttle: pressing blends to on-load over the attack, lifting tapers to overrun over the release. Measured on a lift at 110 km/h: volume 0.50 to 0.26 over about 0.8 s (was inside 50 ms). Longer release = a lazier taper. |
| engineAudio.shiftDipGain / shiftDipSeconds | Upshift: the engine drops to this fraction of its volume for this long (the torque cut). Measured: 0.50 to 0.26 at each of the 1-2, 2-3 and 3-4 shifts. Lower or longer = a heavier shift. |
| engineAudio.blipPitch / blipRiseSeconds / blipFallSeconds | Off-throttle downshift: pitch rises by this fraction, then falls back, about 30% louder while it lasts. Braking from 200 km/h blips at 4-3, 3-2 and 2-1 (pitch peaks 1.58 to 1.72, volume 0.25 to 0.32). |
| engineAudio.crackleMinRpm / crackleMinKmh / crackleLiftFrom | Lifting from above crackleLiftFrom throttle while over both crackleMinKmh and crackleMinRpm starts an exhaust burst in the car's style (`ExhaustStyles`, below the flames table). Throttle back on cuts the rest. Raise the speed or rpm for rarer bursts. The pop sound, its loudness and the 1-3 pops in 0.5 s moved to the Classic style (2026-10-04). |
| engineAudio.driftFlutterFromDeg / driftFlutterMinKmh | A lift with the car at least this far sideways (12°) and this fast (40 km/h) fires the exhaust style's drift flutter instead of its burst, at any revs: feathering mid-drift flutters the flames while the drift carries on (`drift.featherSeconds`). Measured on the Kamri: three 0.2 s feathers in a held slide, 5 pops each, one flutter and one cut on the server per feather. Lower the angle for flutters on smaller slides. |
| engineAudio.crackleRevFloor | A lift from crackleMinRpm gets this share of the style's pops, rising to all of them at the redline (`ExhaustStyles.revFactor`; Classic's count ignores it). 0.6: a lift at 5,650 rpm measured scale 0.84 on the factory exhaust. Up for more pops from low revs. |
| engineAudio.crackleShiftRpm / crackleShiftChance / crackleLimiterPerSecond | Single pops, each with its flame: an upshift from above crackleShiftRpm (6000; the box shifts at 6400) pops with crackleShiftChance, and on the limiter about crackleLimiterPerSecond a second, both times the exhaust's crackleChance. **Both 0 (off) by default**: the owner's 2026-09-22 ruling is pops only when going fast and letting off; turning them on is the owner's call. Tried in Play at 0.35 / 1.2 (twin tips: two upshift pops in 9 s of full throttle; each sound and flame on the same frame). |
| engineAudio.punchRpm / punchDecaySeconds / punchFullKmh / punchFadeKmh / punchMinFactor | Sound only: pressing the throttle kicks the note up by punchRpm times the pedal travel, settling over punchDecaySeconds. Full kick up to punchFullKmh, tapering to punchMinFactor of it by punchFadeKmh. |
| engineAudio.limiterBandRpm / limiterHz / limiterDipGain / limiterPitchDip | On throttle within the band of redline, the engine eases down to limiterDipGain and back this many times a second, the pitch sagging by limiterPitchDip at the bottom of each cut. 11 Hz to 0.6 with 4%; it was 16 Hz hard cuts to 0.35, a harsh buzz. Lower Hz or a higher dip gain is gentler. |
| engineAudio.chimeSoundId / chimeVolume / chimeSeconds | Getting in plays this chime for chimeSeconds (the file is a 5.5 s sequence; the first chime is enough). From the store Camry's scripts. Empty id = none. |
| engineAudio.startSoundId / startVolume / startDelaySeconds / crankSeconds / fadeSeconds | The starter plays startDelaySeconds after getting in; once crankSeconds have passed the engine layers fade in over fadeSeconds, so the car is heard starting. Longer crank = a lazier start. |
| engineAudio.offSoundId / offVolume | Played on the car when you get out. Empty id = none. (Before 2026-12-29 it was a 0.4 s click.) |
| horn.soundId / volume / rollOffMaxDistance | The horn: H held (L3 on a pad), looped on the server so every player hears it. A car sets its own id in its tuning (the Kruzer 80 and Batrol use the Kruzer's store horn). |
| lamps.headlightsOnAtStart | Headlights on when you get in (the world is at sunset). G toggles them (D-pad up on a pad). |
| lamps.headColor / tailColor / brakeColor / reverseColor | Lamp colours. The car's own lamp pieces (HeadLamps, TailLamps, ReverseLamps) turn Neon in these; a textured lens drops its texture while lit. Tail lamps sit at tailColor with the headlights on and brighten to brakeColor braking. An opaque lens reads brighter than a glass one, so such a car sets a darker tailColor in its tuning (the Kruzer 80: 105, 5, 7). Nothing lights the ground. |

## scoring
A slide opens when the drift angle passes minAngleDeg while above minSpeedKmh, and accrues
`pointsPerSecond x (angle / referenceAngleDeg) x (speed / referenceSpeedKmh) x multiplier`
every second. Going straight for graceSeconds banks it. A completed 360 inside the slide adds
spinBonusPoints times the multiplier on top, measured on the drift angle unwrapped: one full
turn of the car relative to where it is going, whatever the path did.

| Field | What it does |
|---|---|
| minAngleDeg | Drift angle a slide needs to stay open. Lower = gentle cornering scores, higher = only real slides count. |
| minSpeedKmh | And the speed it needs. |
| graceSeconds | How long the car may be straight before the slide banks. This is what makes a left-right transition one long slide instead of two short ones, so raising it makes chaining easier and lowers the skill floor. |
| spinOutSpeedKmh | Falling under this mid-slide drops the run immediately. |
| impactDecelKmhPerSec | A sustained deceleration this hard counts as a crash and drops the run. Hard braking reads about 40, a wall reads several hundred. Lower it and firm braking will start killing runs. |
| impactSmoothSeconds | The window that deceleration is measured over. Must stay comfortably above 1 / scoring.sampleHz or the server will read replication jitter as a crash. |
| pointsPerSecond | Master payout knob. Points per second at the reference angle and speed at x1. |
| referenceAngleDeg / referenceSpeedKmh | What "one unit" of angle and speed means. Lower either one to make every slide pay more. Since speed-feel (2026-10-05) slides happen faster (150 instead of 100 is ordinary), so they pay about half again per second at the same angle; raise referenceSpeedKmh to about 140 to keep earnings where they were. Left at 100: the owner's call. |
| maxAngleFactor | Ceiling on the angle term, so a 179° slide is not worth four times a 45° one. |
| chainStep | How much each direction change adds to the multiplier. |
| chainMax | Ceiling on the multiplier. |
| minBankPoints | Slides worth less than this bank silently, so a twitch does not flash the HUD. |
| natlMinRollDeg / natlPointsPerSecond | Two wheels. Past the roll the run pays this many points per second at referenceSpeedKmh, scaled by speed, on top of any drift points, and the same grace window closes it. The server reads the roll off the replicated pose. 80 makes a natl at 90 km/h worth about what a 30-degree slide is; measured, a six-second ride banks about 430. |
| capsizeTiltDeg / capsizeGroundM | A capsize ends the run, banked as it stands, and nothing opens or scores while the car lies there (the owner, 2026-12-11). Capsized is both (shared `Capsize`): tilted this far from upright (75 degrees, the same as autoFlip.tiltDeg) and the lowest point of its chassis box within this of the ground (0.3 m), so a flip or roll through the air does not end it, only the side or the roof coming down. Measured on the Kamri dropped on its side and on its roof: not capsized while the gap under the box was 3.8, 1.5 and 0.55 studs or more, capsized from 0.27 studs (0.3 m is 1.07) and at rest (gap 0). Before, a car sliding along on its side kept paying as a natl. A lower tilt ends a run on a steeper natl; a larger gap ends it just before the body lands. |
| spinBonusPoints | Paid, times the multiplier, each time the drift angle travels a full 360 inside one slide; a 720 pays twice. 500 is about what two seconds fully sideways at 100 km/h earns, so a Ta'geed is worth roughly double the same time in a plain slide. The HUD flashes "360!" beside the live counter. The sign flip a spin makes at 180 is not a chain transition; only a crossing through straight is. |
| cashPerPoint | Points to cash. 0.1 = 1000 points is 100 cash (monetization, 2026-11-05: from 0.01, so a free player buys a cosmetic in an evening and a car in a week; prices were re-set against it, see `ShopConfig` below). The 2x Cash pass doubles what is banked (`ShopConfig.doubleCashMultiplier`). |

Validation. These are not feel knobs; they decide what the server will pay out. The server
scores every driven car from its own samples and never banks more than it saw.

| Field | What it does |
|---|---|
| maxPlausibleSpeedKmh | A sample faster than this throws the slide away. Set it above anything the car can actually reach: 390 with the top speed at 330 (speed-feel, 2026-10-05). |
| teleportToleranceM / teleportToleranceSeconds | Movement beyond speed x (the sample's time + teleportToleranceSeconds) + teleportToleranceM is a teleport and throws the slide away. The time term (0.25 s) is from the speed-feel review: a fixed 8 m was 0.19 s of travel at 150 km/h and 0.1 s at 300, so a replication stall gave honest slides away. |
| teleportToleranceM | Movement beyond `speed x dt` plus this counts as a teleport and throws the slide away. Too low and normal replication jitter will eat honest runs. |
| serverTolerance | How far a client's claim may exceed the server's own total before it is capped. It exists because the two sample at different rates; 1.25 means a cheat can gain at most 25% over an honest run of the same slide. |
| claimWindowSeconds | How long a submitted claim stays usable. Past it the server banks its own figure. |
| sampleHz | Server sampling rate per driven car. Raising it tightens validation and costs server time. |
| autosaveSeconds | Cash autosave interval. |

## hud
| Field | What it does |
|---|---|
| enabled | Show the driver HUD (layout D, `src/client/HudLab`, in the finish the player picked: the tacho with gear and speed, cash and records, the live slide score while sliding). |

## debug
| Field | What it does |
|---|---|
| enabled | Master switch for the tuning panel. |
| showOnTouch | Show it on phones too. |
| updateHz | Panel refresh rate. |
| spinSlipDeg / spinResetSeconds | The SPINS counter measures the drift angle unwrapped, from the moment the car is sideways past spinSlipDeg (seeded with the angle already built, so a full turn back to straight reads exactly 360), and keeps counting through the brief straight moment at the end of a rotation so a 720 reads as two. Straight for spinResetSeconds clears it. Display only; the scored version lives in `scoring`. |

---

# World (`src/server/World/WorldConfig.luau`)

Separate file from CarConfig and not live-reloadable: the world is built once
at server start, so a change here means restarting the server. `WORLD.md`
explains the architecture and the performance reasoning; this is the field
list. Scale comes from `CarConfig.units.metersPerStud`, so the world and the
car stay the same size.

## preset / presets
| Field | What it does |
|---|---|
| preset | Which layout to build. `testRoad` is the Phase 0 physics road (2 km straight, 400 m pad at 900 m, 400 m radius 30° curve) and keeping it is how tuning keeps its reference surface. `ringRoad` is a longer loop for driving. |
| presets.\<name\>.segments | List of `{ kind = "straight" | "curve", ... }` expanded into waypoints. A straight takes `lengthM`; a curve takes `radiusM`, `sweepDeg` and `direction` (-1 turns left). |
| presets.\<name\>.waypoints | An explicit `{ xM, zM, widthM, bankingDeg }` list, used instead of segments when present. |
| presets.\<name\>.pad | The wider stretch for left-right swings: `startM`, `lengthM`, `widthM`. |

## road
| Field | What it does |
|---|---|
| curveSegmentM | Arc length a curve is chopped into. Shorter is smoother and costs parts. At 400 m radius and 18 m steps the road sits 10 cm inside the true arc. |
| straightThresholdDeg | Heading change under which two segments merge into one part. |
| maxMergedRunM | Longest single merged part. **Raising this breaks streaming**: a part belongs to the region containing its centre, so a very long slab is absent until you are on top of it. Lower = more parts, smoother streaming. |
| jointOverlapM | How far curve segments overlap to close the gap on the outside edge. Raise if you see slivers on tight curves; do not raise far, it is overlap on a visible surface. |
| markingEpsilonM / markingThicknessM | How far paint and wear sit above the asphalt, and how thick. Raise epsilon if markings z-fight, lower it if the car feels a step. |
| dashLengthM / dashGapM / dashWidthM | Lane divider dashes. |
| edgeLineWidthM | Solid line at each road edge. |
| laneCount | Lanes per carriageway (6 now, on request; 6 m each in an 80 m corridor since 2026-12-28, 5.3 m in 72 m before). Lane width is not a field: it is (preset widthM - medianWidthM) / 2 / laneCount, so widen lanes with the preset's widthM and grow pad.widthM and CityConfig gateway.widthM by the same amount. `garage.lateralM` and `station.lateralM` move out by half of it, and `RoadWearConfig.widthM` is one carriageway, (widthM - medianWidthM) / 2, so the worn paint lies under the lines. Dividers are laneCount-1, so this drives part count as well as looks. |
| shoulderWidthM / kerbWidthM / kerbHeightM | The strip outside the paint, and the lip beyond it. Along the transition pad they follow the wing's outer edge instead of cutting across it. |
| padTaperM | Length of the flat asphalt triangle that leads into each end of the pad's wings (60 m), so the widening is a diagonal and not a step. Longer is gentler; it also sets how far before the pad the ordinary shoulder stops. |
| baySlotLines | Painted lines across the parking bay, one each side of every CarSpawner slot (pitch from CarConfig.spawn). |
| asphaltColor / padColor / shoulderColor / kerbColor / paintColor / bayColor | Surface tones. asphaltColor and padColor **tint the asphalt texture** (they multiply its colour map), so they sit near white and the map sets the grey; lower them to darken the road. So does shoulderColor since 2026-12-25 (a paved shoulder; it keeps concrete's friction). Kerb and bay are Concrete, so theirs is the colour you see. |
| outerKerb | The grey kerb line along the shoulder's far side. false since 2026-12-25 ("clean up the sides"); the median keeps its kerbs. |
| asphalt.colorMap / normalMap / studsPerTile | The road texture: ambientCG Asphalt031, a plain mid-grey asphalt. Must match the HajwalaAsphalt ids in default.project.json. |

### road.wear
Surface realism. None of it is geometry the car can feel.
| Field | What it does |
|---|---|
| slabTone | Per-slab colour jitter. 0 gives one flat colour over 2 km, which is the thing that reads as a prop; 0.07 (until 2026-12-16) made the 80 m slabs read as uneven blocks. 0.03 now. |
| (removed 2026-12-16) | The tyre tracks, slab seams and repair patches. Paint standing 3.5 cm proud, they read as raised ridges and blocks down the road (owner: "random track looking things going down the length that are a tiny bit elevated"). |
| markingWear | How far each dash's colour is pulled toward the road. 0 is crisp white, which no real road has. |
| markingFadeMax | Most a worn dash fades into the road. Mixed into the dash's colour, not Transparency, so markings stay opaque parts. 0.45 since 2026-12-25 (0.3). |
| markingChip | Most of a dash's length worn away, 0 to 1. 0.18; 0.06 before. |
| markingStretchM / markingJitter | Each lane line goes from fresher to more worn and back over about this far (110 m); the jitter is what single dashes add to it. |
| markingBroken | Share of dashes broken in two on the most worn stretches. 0.25; 0 for none. |
| markingDust / dustColor | Dust on the lines nearest the sand, outermost first. |
| stud.* | The small pale road studs in the gaps: `enabled`, `sizeM`, `missing` (share that has come off), `color`. Flat, never touched by a wheel. |
| medianLineColor (on `road` and on the city's `surface`) | The solid line along the median, yellow since 2026-12-25. Set it to paintColor's value for all white. |
| renderedAsphaltColor | The grey a dash fades toward: what the asphalt tint renders as (104, 102, 98), not the near-white tint. Re-pick it if asphaltColor moves a lot. |

## ground
| Field | What it does |
|---|---|
| tileM / marginM | Sand tile size and how far the desert reaches past the road. **tileM must stay under 573 m**: a Part axis caps at 2,048 studs and a bigger tile silently shrinks and leaves holes. |
| dunes.* | Low wedge ridges beyond the shoulder band: spacing, edge distances, size range. Non-collidable. |
| thicknessM / dropM | Slab thickness and how far the sand sits below the road. |
| color | One tone for the whole plane, from the SAND palette at the top of the file. It multiplies the sand map, so keep it light. |
| sand.* | The sand MaterialVariant: colour, normal and roughness image ids and studsPerTile (60: lower shows more grain near the car and repeats sooner). Must match HajwalaSand in default.project.json, which also sets its organic pattern. The colour is "Sand 005" again (owner, 2026-12-25); our own `drifts` pictures are still uploaded: colour 78798540571101, normal 107009787194862. normalMap 0 on purpose: the set's own makes lumps. roughnessMap is plain white, so matte; 0 leaves it out and brings a sheen. enabled false falls back to Roblox's sand. |

## the sand palette
Four constants at the top of `WorldConfig.luau` feed every sand surface in
the world: the plane, the terrain, the berm, the far dune field, the drifts,
the median and the city kerb dust. Change one and everything moves together;
that is the whole point, because six separate sand colours are what made
nothing match.

| Constant | Where it lands |
|---|---|
| SAND | Ground plane, terrain floor. |
| SAND_LIGHT | Shoulder drifts and wind-blown crest sand. |
| SAND_DARK | The median, on the Ground material, which renders redder than the sand: keep it a step yellower than SAND. |
| DUNE_SAND | The far dunes, a step redder than SAND because the haze washes them out. |

More orange: lower green and blue together (236/160/96 is Mars; 255/228/198 is
pale). Set by hand beside them, so move them too: `relief.gravelColor`,
`shoulderColor` and `RoadWearConfig.sand` (dust on the asphalt).

## duneField
The far dunes on the horizon. Every distance is metres from the road
centreline or along the road; the build prints the tallest crest angle next
to the sun's elevation, so check that line after changing heights.

| Field | What it does |
|---|---|
| enabled | false is the plain flat horizon. |
| side | `sun` reads Lighting at build time and puts them on the sunset side; `left` / `right` pin it. |
| startM / endM | Extent along the road; negative starts behind the start line. |
| rows | One entry a row: lateralM (how far out, give or take jitterM), heightM (its tallest), spacingM along the road, gapChance (dunes left out). Farther is paler. Under about 1 degree (heightM / lateralM of 0.017) the near sand hides a row. |
| minHeightFrac | The lowest dune of a row, as a share of heightM. |
| yawJitterDeg | How far a crest turns from running along the road. |
| minScale / maxScale | How much a shape is stretched along and across. |
| skylineEnds / cityGapM | Dunes across the road too, past both ends of the skyline by cityGapM; false leaves that side flat. |
| shapes | How many different shapes a client sweeps; more is more variety and more build time. |
| shape.* | The shape itself: heightM, lengthM, windwardDeg (the gentle side), slipFaceDeg (the steep one), swayM (how far the crest wanders), steps along the crest. |
| color / colorVariation | DUNE_SAND, give or take that much per dune. |

## road (dual carriageway)
| Field | What it does |
|---|---|
| medianWidthM | Width of the central reservation, taken out of the preset's total. 8 m now: a lamp post down the middle and a palm either side of it. Wider = more room for palms and a bigger gap to cross when you run wide on the inside. |
| medianColor / medianMaterial / medianDropM | The strip between carriageways. It is ground, so it collides. `medianDropM` 0 since 2026-12-16: at 0.04 the wheels caught the step coming back onto the asphalt. |
| kerbWidthM / kerbHeightM | A visual lip only; collision is off. |

There are no barriers beside the road: the berm is built but switched off
(`relief.enabled`) and the far dunes stand past the fence, so the desert is a flat
plane and running wide costs speed and dignity, not the run.

## relief
The border dunes, as terrain either side of the road. Everything in metres from the road centreline.

| Field | What it does |
|---|---|
| innerGapM / featherM | Where terrain may start past the asphalt, and a feather to nothing toward the pad and station (a safety; the mounds fade out well before either). |
| sinkM / shellM | How far the dune terrain sits under the plane, so a mound breaks the sand where its slope has begun; and how thick the solid sand shell is. |
| hummocks.* | Small mounds per km per side between the road and the dunes (0: that sand is flat), with the chance of a scrub tuft on top. |
| sandColor / gravelColor | Terrain tints; the sand is the plane's own tint, since terrain wears the plane's MaterialVariant. |
| chunkStuds | Voxel write chunk. 128 is 32 columns; bigger chunks mean fewer, larger writes. |

### relief.berm
The dune field: random soft mounds over the sand between a flat strip beside the road and the fence.

| Field | What it does |
|---|---|
| nearM / capNearM | Nothing of a dune shows nearer the centreline (or the start line, behind it) than this. **Move both to change the road-to-dune gap.** |
| cityMarginM | Flat sand kept round the city's grid, inside the fence circle. |
| field.perKm2 | Mounds per square km of usable sand. More is a busier field; about 100 covers 40 to 50%. |
| field.patchWavelengthM / field.minDensity | The slow noise that makes thick and thin stretches, and how empty the thinnest ones get. |
| field.maxOverlapM | No new mound where the others already stand this high, so overlaps are broad hills and not lumps. |
| field.pastFenceM | How far past the fence a mound may run: the fence goes over the dunes. |
| waves.baseM / waves.amplitudeM | The light waves under the mounds: their lowest height above the sunk base (keep it over sinkM or flat patches show) and the crest height over that. |
| waves.spacingM / waves.crestLengthM / waves.angleDeg / waves.detail | Crest to crest, length along a crest, turn off the road, and a finer octave as a fraction. Slope is roughly amplitude x 2 / spacing. |
| waves.startWanderM / waves.startWanderWavelengthM / waves.rampM | How far the wave start line wanders past nearM and how fast, and how far they take to rise from flush. |
| waves.pastFenceM / waves.fadeM | How far past the fence the waves carry on, and how much of that they spend easing out. |
| lengthM / nearSpreadM / farSpreadM / heightM | Ranges each mound is drawn from (low ones come out smaller all round). **Steepest slope is about 1.7 x height / spread**, so raise a spread or lower the height for calmer dunes. |
| yawDeg | Mounds turn off the road by up to this. |
| overlapM | Overlapping heights add, eased from the first value toward the second, so two tall mounds make a broad hill rather than a peak. |
| clearanceGapM | No mound within this of the petrol station's site. |
| endM / endTaperM | Where the dunes sink away before the city. |
| wallHeightM / wallPieceM | The invisible stop where the fence would be, only built when the fence is off. |

## fence
The chain-link border (`Fence.luau`).

| Field | What it does |
|---|---|
| fromRoadEdgeM / behindStartM | How far out the side fences stand (from the road edge) and how far behind the start line the cross fence is. The dune field fills out to them. |
| endM | Where the side fences stop when there is no city circle. |
| city.enabled / city.radiusM / city.clearM | The circle round the city: at least radiusM, at least clearM past the grid's corners, and always wide enough to meet the side fences, which run on until they do. |
| heightM / postSpacingM / postWidthM / railWidthM / postColor | The frame. |
| meshTextureId / meshTileM / meshTransparency | The chain-link mesh texture. |
| barbedWire / barbedHeightsM / barbedColor | Strands above the rail. |
| clearanceGapM / clearanceBlendM | How far the fence swings out round the station, and over what distance. |
| wallHeightM | The invisible stop in the fence. |

## duneLife
Sparse palms and scenes out in the dune field (`DuneLife.luau`). Counts are for the whole field, both sides.

| Field | What it does |
|---|---|
| oases / camps / majlis / wrecks / tyreStacks / waterTanks / camelGroups | How many of each scene to try to place. A scene that finds no flattish spot clear of the others is skipped. |
| ruins / areesh / wells / outcrops / drums / skeletons / markers | The second group of scenes: mud-brick ruins, palm-frond shades, wells, sandstone outcrops, oil drums, camel bones, painted markers with signposts. |
| lonePalms / acacias | Single trees (a lone palm is one or two). |
| sceneSpacingM / loneSpacingM | Clear ground between scenes, and round a lone tree. Raise for sparser. |
| nearMarginM / fenceMarginM / endMarginM / stationGapM | Keep-outs: past the flat strip and the city margin, inside the fence, short of the dunes' end (only without a city circle), and from the station. |
| maxMoundM | Never where a mound stands higher than this (its face). |

## lamps
| Field | What it does |
|---|---|
| spacingM | Distance between lamps. Drives both the rhythm of light and the part count. |
| bothSides | False alternates the outer sides and halves that part count. |
| medianLamps / medianSpacingM | Double-arm posts down the reservation at their own spacing (45 m, the outer spacing), offset half a spacing so each median post stands midway between two shoulder lamps. |
| useMesh | The post is one store mesh (AssetRegistry.highwayLamp: BryanROBLOXgamer10's "Street Lamp Light", pedestal, tapering pole, cobra arm and head in a single textured piece). Off, or if the mesh fails to load, the box stand-in below is built. |
| meshScale | The mesh is 10.6 m tall with the head 4.5 m out at scale 1; 1.15 makes a 12.2 m highway post reaching 5.1 m. Raise for a taller road, and the head moves out with it. |
| pairGapM | A median post is two mesh posts back to back; the second stands this far along the road (12 cm) so the two poles read as one thick pole and never share a surface. |
| setbackM | From the kerb to the pole (0.4 m now: the arm is shorter than the old boom, so the pole stands at the kerb to put the head over the outer lane). Nothing here collides. |
| lensSizeM / lensLitColor / lensLitTransparency / lensOffColor / lensOffTransparency | The lit panel under the head: a thin slab, warm-white Neon at an hour whose lamps are lit, pale glass otherwise. The light manager hangs its SpotLight from it. |
| poleHeightM / poleWidthM / armLengthM / headSizeM / poleColor / bulbColor / headOffColor | The box stand-in only. |
| jitterSeed / yawJitterDeg / heightJitter | Per-lamp variation. Zero makes a row read as a copied object. |
| highwayDownlights | Whether highway lamps take a pooled SpotLight. Off: the owner asked for no pools of light on the highway, so the lenses glow and nothing lights the road. City street lamps and the station canopy keep their lights either way. |
| lightColor / lightAngleDeg | Colour and cone of the pooled SpotLights (120 degrees, shining straight down from the lens: a pool on the road rather than a glow in the air). Brightness and range come from the time of day. |
| maxLiveLights | **Hard cap on Light instances in the whole client.** The pool is this size, so the cap cannot be violated. Raising it past about 16 is where Roblox starts to hurt. |
| lightUpdateInterval | How often the client re-picks which lamps are lit. Lower = tighter following, more CPU. Never per frame. |

## meet
The spawn bay as a car meet (`Meet.luau`). Every position is metres in the bay's frame: x across (+ toward the station), z along (+ back toward the start; the cars face -z).

| Field | What it does |
|---|---|
| enabled | The whole meet. Off leaves the bare bay (turn `road.baySlotLines` back on with it). |
| stall | Stall line length and width, and where the head line runs behind the row. The stalls follow `CarConfig.spawn` slots. |
| seed | The shrubs, stones and cushions' small turns. Another number, another scatter. |
| plaza | The paved ground behind the stalls, by its four edges. Flush (2 cm), collidable, grips as concrete. |
| spawnAt | Where the SpawnLocation is put, and the star with it; the character faces -z, at the cars. |
| shades / shade | The two timber shades: their x ranges; their z range and height. Keep the front (z0) past 7.6 or the chase camera clips the roof. |
| mast | The two floodlight masts: height and place. One lamp-pool head each. |
| gate | The way out: its z, half span, pillar width and height, the truss's depth, the sign's size and two words. |
| chevrons | Count, first tip, spacing and lateral of the painted chevrons from the gate to the merge. |
| cafe | The karak cafe: its footprint and height, the hatch, the tower, the door, the windows, the veranda and the floor seatings (x and width). |
| karak | The hatch's two words, and the board's items and prices. |
| fire / tables | The fire ring; the standing tables. |
| wall / wallX / wallFrontZ | The low stone walls: height, thickness, pier spacing; where they stand. |
| beds / palms / palm / desert | Planted beds (x0, z0, x1, z1, shrubs); palms (x, z, scale) and which palm; the clumps and trees in the sand toward the station. |
| footpath | How far the footpath runs out to the station, and its width. |
| colors | Every surface. `stone` and `paver` much paler burn out under the masts; `lamp` deeper blooms yellow-green. |
| accent | The sunset orange of هجولة on the gate. |

## build
How the world build is ordered against the join (WorldConfig `build`, `World/init.luau`).

| Field | What it does |
|---|---|
| deferScenery | Builds the scenery (desert terrain, fence, scatter, dune life, the city) after WorldReady, so the join waits only for the road, lamps, skyline, signs, station and garage. Measured 2026-12-16: in at 2.7 s (was about 18 s), the scenery done 20.8 s after boot. Off builds everything first, as before. |
| nearM, holdSeconds | The sand this near the spawn is laid at once (250 m); the rest of the scenery waits until the first player's loading screen has lifted, or this long (8 s). 0 for holdSeconds: no wait, and in Studio the player's own start goes from about 2 s to 10. |
| deferredYieldSeconds | While deferred, the terrain writer yields after this much work so the running server keeps its frame. Larger finishes sooner and hitches more. |
| rushSeconds, rushYieldSeconds | For this long after the start the turns are rushYieldSeconds instead: the first player is still at the loading screen. Up finishes no sooner past about 0.03 and holds up what the server sends. |
| reliefWorkers, workerBatch | How many Actors work the terrain out side by side (1 is none), and how many chunks each writes a frame. A bigger batch freezes the server longer a frame (96: 0.6 to 0.9 s). |
| workerStallSeconds | A worker silent this long is given up and its share done without it. |

## The loading screen (`src/first/Loading/LoadingConfig.luau`, 2027-01-02)

| Field | What it does |
|---|---|
| least, most | Seconds it is up at least (2.6), and from when on it waits only for the steps marked `must` (4.5). |
| afterClient | What is fetched behind it gets this long once our scripts run, whatever the clock says (1). |
| early | Pictures it fetches from its first moment: the car pick's road and cars. |
| seen, frame, seenBy | It was really drawn this long (1.6) before it lifts, a frozen frame counting as `frame` at most; not waited for past `seenBy` (5). |
| longest | It lifts after this, finished or not (20). |
| steps | What it waits for and the share of the way each is. |
| looks | Which screens a join picks from by chance: `LastLight`, `OldClip`, and the earlier `Painting`. One name is that one always. |
| liftSeconds, replaySeconds | The fade to the game (0.6), and how long the LOADING button plays one before it (5). |
| dusk | Each look's plain colours until its first picture has come. |
| lastLight / oldClip `.pace` | Seconds the whole story takes by itself (5). Up is calmer; the last of it then plays faster at the end. |
| lastLight.sunX, sunFrom, sunTo, sunRadius | The sun's path and size, in pixels of the 1376x768 picture. |
| lastLight.glowRadius, glowAmount, nightFrom | The glow round it, and the share of the way at which the night starts to come up (0.5). |
| lastLight.anchor, titleY | Which part a wide screen keeps (0 sky, 1 road), and where the title stands. |
| oldClip.farZoom, hand | How close the far shot gets before the near one takes over (4.6), and how unsteadily it is held (5 px). |
| painting.push, pushSeconds | The slow push towards the car. 0 is still. |
| painting.marks | The tyre marks: where, how far they swing, how many swings, how thick. |

What is fetched behind it: `PreloadConfig.firstCars`, `firstPlaces`.

## cityscape.aura
Haze and glow round the backdrop skyline (`Cityscape.luau`). Every layer is a line of invisible panels facing the road with an unlit SurfaceGui gradient.

| Field | What it does |
|---|---|
| enabled | The whole aura. |
| panelM / pixelsPerStud | Panel length along the band, and the gradient's resolution (it is smooth at any value). |
| endFadeM | How far the layers fade out past each end of the band. Each panel inside it is cut into `FADE_STRIPS` (6, in `Cityscape.luau`) frames that step the fade; every frame is a draw call, and at 16 strips the aura was about 136 of the 356 draw calls at the spawn (2026-12-16). |
| curtains[].lateralM / heightM / color | Where each haze curtain stands from the centreline, how tall, and its colour. |
| curtains[].fade / glow.fade | Transparency at four heights: top, 2/3 up, 1/3 up, foot. Lower numbers are denser. |
| glow.lateralM / heightM | The glow dome behind the band. 570 m is the tallest a layer can be (a part axis caps at 2,048 studs). |
| glow.groundColor / topColor | Its colour at the foot and at the top. |
| glow.brightness | Over 1 makes it bloom. |

## timeOfDay / timesOfDay
`timeOfDay` picks one of `dusk`, `goldenHour`, `blueHour`, `night`. Each preset:
| Field | What it does |
|---|---|
| clockTime | Sun height. At latitude 60: 17.4 = 7° up, 17.55 = 5°, 17.68 = 3.9° (golden hour now, and the Sunset option in SkyConfig), 17.75 = 3°, 17.88 = 1.5°. Lower = longer shadows and a darker sky. |
| geographicLatitude | **This is the sun azimuth control**, because Roblox has no other. 24.7 (real Riyadh) puts the evening sun 90° off the road, out of the driving view; 60 puts it 127°, ahead-left, in the windscreen with shadows diagonal across the asphalt. 80 is 147°, nearly dead ahead. |
| ambient / outdoorAmbient | Fill light. This is the readability knob: too low and the car disappears between lamps. |
| brightness | Sun strength. |
| exposureCompensation | Overall exposure. |
| colorShiftTop / colorShiftBottom | Tint on lit and unlit faces. What stops asphalt reading as grey plastic. |
| globalShadows | Master shadow switch for the hour. |
| atmosphere.density | Distance fade. The biggest "sells distance" knob, and the biggest risk: too high and the road edge vanishes, which is worse than the mood is good. Golden hour is 0.2: at 0.26 the backdrop skyline at 1.3 to 2.4 km was a grey ghost; below 0.18 the horizon goes hard. |
| atmosphere.offset | How far up the haze starts. |
| atmosphere.color | Horizon glow colour. |
| atmosphere.decay | Colour the sky falls to away from the sun. |
| atmosphere.glare | Brightness right around the sun. |
| atmosphere.haze | How far the atmosphere colour spreads up the dome. Above about 1 the warm tint reaches the zenith and mixes with blue into olive. |
| sunRays.enabled / intensity / spread | Light shafts. Keep intensity low; it is a full-screen post effect. |
| sky.useSkyObject | False draws Roblox's procedural dome, which tracks ClockTime but stays day-blue until the sun touches the horizon. True builds a Sky from `sky.skybox`. |
| sky.skybox | Six texture ids `{ bk, dn, ft, lf, rt, up }`. Golden hour ships a photographed sunset; swap the ids for a different sky. |
| sky.starCount / celestialBodiesShown / sunAngularSize | Only used when `useSkyObject` is true. |
| lamps.enabled / brightness / rangeM | Whether street lamps are lit at this hour, and how hard. |
| bloom.intensity / size / threshold | Glow round anything brighter than threshold: the skyline's Neon and aura glow, the lamp lenses, the sun. Lower threshold blooms more (and blows the sun out sooner). |
| grade.contrast / saturation / tint | A light colour grade over the whole frame. |

## SkyConfig (the player's time of day)
`src/shared/SkyConfig.luau`. The times of day a player can pick in the menu's Settings tab (Sunset, Night). Each client sets `ClockTime`, `Brightness` and `ExposureCompensation` over the world's preset, on that player's screen only; the choice is saved in the profile. Everything else (ambient, haze, the skybox) is the active `timesOfDay` preset. The client puts those three fields back whenever they change, which also undoes Properties-panel edits in Play. **To try values live in Studio:** in Play, switch the Explorer to the Client view, select Players > your name, and tick the `SkyFree` attribute. `ClockTime`, `Brightness` and `ExposureCompensation` on Lighting then keep whatever you type; untick it and the chosen option returns. It exists only in Studio. Put the numbers you like into SkyConfig.
| Field | What it does |
|---|---|
| default | What a new player sees (`sunset`). Keep `goldenHour`'s clockTime, brightness and exposure equal to it, or the world changes as a client starts. |
| options[].id | Saved in the profile. Never rename one that players may have saved; an unknown id falls back to the default. |
| options[].label | The button text. A new row adds a button. |
| options[].clockTime | The hour. Sunset 17.68 (sun about 3.5° up), Night 19.25, 7:15 PM (18.9, just below the horizon, until 2026-12-09: the owner, "make \"night\" preset 7:15"). Lower = more daytime; 0.05 is a visible step. |
| options[].brightness | The sun's strength. Sunset 1.36, Night 0.5. |
| options[].exposureCompensation | Overall exposure for that hour. Sunset −0.3, Night 0.1 (raised so the road reads between lamps). ±0.1 is a small step. |

## LightMix (the LIGHT slider)
`src/shared/LightMix.luau`, client `LightMix` and `LightSlider`; the why is in WORLD.md "The LIGHT slider". 0 = SkyConfig and `goldenHour` untouched.
| Field | What it does |
|---|---|
| kinds.&lt;part name&gt; | What that kind of city part becomes at 1: `clear` (how see-through), `more` (that much more see-through than its own), `color`, `lift` (its colour times this; far skyline only), `gui` (its glow's brightness). |
| lamps | The lamps' lights at 1 at night: sodium colour, brightness 2.2 (4.2 bleached the posts under Soft), cone angle, how far ahead of the camera they are ranked, and at most 6 on a touch screen. |
| RealSky.options / Air | The far end's light, field by field, per hour. The near end is never written here. |
| RoadWearConfig.rest | How much of the wear shows with the LIGHT slider at 0: `highway` 0.8, `shoulder` and `line` (the solid edge lines) 1, `lot` 0, `city` 0. Lower `highway` for a cleaner road; 0 is bare asphalt. |
| RoadWearConfig.crossCracks / edgeCracks / cracks / skids | How many of each in one 126 m picture. `sandTracks`: pairs of sandy tyre lines. |
| RoadWearConfig.bankM / bankSwayM / bankRipple | The sand on the shoulder: how far in it usually lies (1.1 m of 3), how far that wanders each way, and the light and dark across it. Lower bankM for a cleaner side. |
| RoadWearConfig.lengthM | 126, six lane-line steps of 21 m. Change it only by whole steps, or the worn paint leaves the dashes. |
| signage.wear (WorldConfig) | Signs: `fadeMax` sun fade, `rustMax` posts, `leanMaxDeg` lean of the small ones; `enabled` false for new signs. |
| RoadWearConfig.strength | How strong each mark is at 1: `film`, `dirt`, `sandTrack`, `kerbFoot` are the dirt; `ghost`, `flake` the lane paint; `bank`, `veil` the sand on the shoulder. |

## DealerLight (the dealership's LIGHT slider)
`src/shared/DealerLight.luau`, client `Garage/DealerLight`; WORLD.md "The dealership's own slider". All of it is the look at 1; 0 is the room as `GarageThemes` has it.
| Field | What it does |
|---|---|
| air.clockTime / latitude | Where the sun stands, found for the direction `toM` (view frame). Change `toM` and sweep again; they hold while the garage faces the way it does. |
| air.brightness | The car's lit side, 1.7. At 2.2 a white car burned out. |
| air.ambient, air.diffuse | The shade. Down is moodier, up is flatter. |
| panels / fill | The ceiling panels and the view's soft lamp, times this. |
| lineColor / seam | The light lines' amber; how bright the platform's class-coloured ring stays. |
| floor.clear | How strong the mirror is, 0.22. 0.35 fought the car's name. |
| floor.plate, reflectance, plainFrom | The same for the platform's plate; the sky in the stone; where marble swaps to plain stone. |
| coat.white / coat.black | Extra shine on the paint, by how dark it is. |
| picturePx | The window photograph's size in pixels, to turn it round in the mirror. |
| unseen, leastStuds | What the mirror leaves out. |

## shadows
Per-type switch. Shadow cost scales with the **number** of casters, not size.
| Field | What it does |
|---|---|
| lamps / signage / palms | On. Sparse, tall, and their long raking shadows across the road are most of the realism. |
| rocks / cityscape | Off. Too small and too far to pay for themselves. |
| fence | Off. The fence was 2,503 of 5,515 casters and stands 700 m from the road. `true` brings the post shadows back. |
| sceneryReachM | 150. Dune life further than this from the road edge casts no shadow. 0 = everything casts. Raise it if a camp near the road loses a shadow you miss. |

## signage
| Field | What it does |
|---|---|
| gantrySpacingM / gantryFirstM | How often an overhead gantry appears. |
| gantryHeightM / legColumnM / legSpreadM | Portal frame height (11 m, which leaves 6 m under the boards: they hang trussDepthM + panelHeightM + 0.3 m below it); each leg is two columns this thick, this far apart, with ties and diagonals between. |
| trussDepthM / chordM / bayM / braceM | The beam truss: depth, chord section, bay length (a vertical and a diagonal per bay), brace section. |
| panelWidthM / panelHeightM / panelColor / panelBlueColor / borderWidthM / borderColor / postColor / textColor | Boards: green direction, blue distance, the white border strip round each, galvanised steel, text. |
| gantryTexts / roadsideTexts | `{ arabic, english, shield }` rows. **Placeholders** — replace with real Riyadh route names. |
| roadsideEnabled / roadsideSpacingM / roadsideWidthM / roadsideHeightM / roadsidePostHeightM | Boards on twin posts between gantries, alternating sides and colours. |
| speedSigns.* | Red-ring speed signs on one post, both shoulders: spacing, first, the number, disc diameter, post height. |

## station
The petrol station (`Station.luau`). Metres in a local frame: u across the road (+ away from it), v along it (+ direction of travel), from the origin.
| Field | What it does |
|---|---|
| enabled / alongM / lateralM / yawDeg / scale | Where the site is: distance along the road and from the centreline (1500 m, 126 m, beside the bay), an extra turn and an overall scale. Aprons, keep-out and the pad edge-line openings all follow. |
| pumpCount | 4 to 6, split across the two islands. Six pumps are 216 triangles of pumps and hoses. |
| nameArabic / nameEnglish / shopArabic / shopEnglish / prices | Invented station branding and the totem's price rows. Every glyph is two triangles. |
| forecourt / forecourtPanels | The concrete lot's extent and how many bays it is split into (each bay its own tone). Keep u1 deep enough that the canopy's golden-hour shadow lands on concrete. |
| apronWidthM / apronFlareM / entryV / exitV | The drive-in and drive-out aprons from the pad edge: width, the flared mouth, and where along the lot each sits. |
| keepOutMarginM | How far the scatter stays off the whole site. |
| canopy.* | Centre, footprint, clearance (5.8 m soffit), fascia depth, column section and where the columns stand on the islands. |
| islands.* | The two islands' u positions, length, width and kerb height. |
| shop.* | Centre, depth, length, height and parapet of the shop. |
| pylon.* | The price totem: position, height, width and how far it turns toward oncoming traffic. |
| palms / parkedCars | The highway's palm: u, v, scale each. How many parked saloons. |
| colors.* | Every station colour: concrete and apron tints, brand green and gold, sandstone, glass, the warm strip lenses. |

## garage
The garage workshop (`Garage.luau`, WORLD.md "The garage"). Metres in a local frame: u along the front (+ to your right as you face the doors), v into the building (the front wall is at -depthM/2), from the building's centre.
| Field | What it does |
|---|---|
| enabled / alongM / lateralM / yawDeg / seed | Where it stands: 1,530 m along, 60 m left (the middle of the pad's left wing, across from the bay), doors turned yawDeg right of the direction of travel (90 faces the road from the left). Seed for tints, tyre marks, stains, stock. |
| widthM / depthM / eavesM / wallM / plinthM | Footprint (26 x 16), wall height (6.5), wall thickness, the darker base band. |
| displayU / liftU | Centres of the two bays: the open door and turntable, the shut door and lift. |
| door.widthM / door.heightM | The roller-door openings (5 x 4). The DoorZone is the open one. |
| shutterBox / shutterSlatM | The rolled-shutter box over each opening, and the closed shutter's painted slat pitch. |
| fascia.* | The sign over the doors: height, depth, projection, and the English / Arabic text (UITheme display font). |
| roof.* | Roof slab thickness, overhang, the ribbed edge's depth and rib pitch (ribs are painted frames: a smaller pitch costs frames). |
| window.* | The high window strip in the lift bay's back wall and its mullion pitch. |
| columns.* / beams.* | The two steel columns on the line between the bays, and the roof beams' positions and section. |
| floor.* / doorApronM | The slab (2 cm proud of the pad), its saw-cut pitch, and the concrete strip outside the doors. |
| turntable.* | Where along v, diameter (5.4 m), ring width, and the plate / ring top heights. Its spin rate is `GarageConfig.spinDegPerSec`. |
| backdrop.coveM | The 45 degree cove where the backdrop meets the floor. |
| lift.* | The two-post lift: along v, how high the car is raised (1.8 m; LiftCarSpot), post spacing and height. |
| doorZoneDepthM / exitSpot.* | The threshold box's depth (4 m, centred on the door line: 2 m out, 2 m in; a box you are in, not a line you cross, since 2026-10-14; ExitSpot at 3 m and the parked car at 7 m stay outside it); where a leaving player stands (outM outside the door) and the root height of that spot. |
| bakedLight.* | LightInfluence of the painted-on lit tone over the floor, linings, backdrop, ceiling and turntable: 0 fully self-lit, 1 only real light. Lower is brighter inside. Needed because the pool's lamps are dark at golden hour. |
| strips.* | Warm strip fittings: row offset from each bay's centre, fittings per row, length, spacing, hanger drop. Each lens is a pooled lamp head. |
| apron.* | Painted apron: number of bays, where they start, bay width and depth, line width, the lettering and arrow positions, the hatch depth. |
| tyreMarks.* / oilStains.* | How many, their transparency range, width / size range. Painted frames, not parts. |
| props | The workshop dressing: `{ kind, u, v, yawDeg, y?, widthM?, heightM?, load?, count? }`. Kinds: workbench, toolBoard, rollCab, compressor, hoseReel, shelf (load "tyres" or "boxes"), tyreStack, drum, jack, extinguisher. (u, v) is the back edge's middle for wall things (lined faces at u = +-12.66, v = +-7.66), the centre otherwise; yawDeg 0 backs onto the back wall, 90 the right, -90 the left, 180 the front. |
| beds / bedPalms | Planted beds at the building's far end and back (u0, v0, u1, v1, shrubs) and their palms (u, v, scale), in the meet's stone and sand. |
| keepOutMarginM | How far scatter and dune life stay off the building and apron (8). |
| colors.* | Every colour: sandstone (the station's), lining and dado, floor #8C8A84, backdrop #6E6A64, turntable #4A4C50, ring #2A2A2C, the sign (UITheme asphalt900, paint, sodium), strip #FFECC8, the lift, roll cab, compressor, racks, stock. |

## Which drives score (`DriveChoices.scoreOwnCars`, 2026-12-17)

The owner: "remove scoring from the other 2 non-hajwala modes". `scoreOwnCars = false`: a car of ours (TANTEEL, TAKHMEES) opens no scoring run on the server (`init.server`, `CarSpawner.driverChanged`) and the client neither counts nor claims one (`init.client`), so the HUD's counter does not show and no drift cash is paid in them. HAJWALA (the kit car) scores as before through `KitCar.onDriving`. True brings it back. Type-checked and the specs run; not driven.

## GarageConfig (the customisation view, shared)
`src/shared/GarageConfig.luau`, read by the client. Light positions are metres from the turntable's top centre in the view frame: -Z into the garage (DoorZone's LookVector), +X right as you look in, +Y up.
| Field | What it does |
|---|---|
| fovDeg / eyeHeightM / yawDeg / framingMargin / screenOffset | The full framing (MY CARS and PAINT's colours; the close shots below take its bearing): 50 degree lens (the spec's 40 put the eye 10.3 m out, in the bay's front-left corner inside the tyre rack), eye 1.5 m, 30 degrees round from the nose toward the right (3/4 front right; 35 crowded the side wall), margin round the body's bounding sphere, and how far right of centre the car sits (0.18 of the width) so the panel does not cover it. The camera turns to put the car there; it does not slide. Distances by rig box: 7.0 m (hatch) to 8.4 m (cruiser), the eye at least 1.9 m off the side wall and 2 m inside the door. Lower fovDeg = longer lens, farther eye. An interior look may put the eye on the car's other side (`GarageThemes` `yawDeg`; Sundown's is -30), and `openFaceDeg` (30) is the side of the car the view opens on wherever the eye is: 3/4 front right. |
| pins | A phone's "pins" frame (2026-11-19; UI_SYSTEM.md "A phone's garage as pins on the car"). `faceDeg` (-35): the side the car holds in that frame in place of the idle spin, degrees round from its nose toward its right; more negative shows more of the flank. It turns back resumeAfterSeconds after the last drag, on the garage's own ease (`turn.easeSeconds`). `spots`: by category, the point on the car its label's line ends on, written as a shot's aim (`aim`, `hub`, `box`); `near` puts it on the flank the eye is on. |
| layoutOffset | Where the car sits for each garage layout (GaragePanel, 2026-10-12), in place of screenOffset: shade 0.22 (its panel is on the left; SHADE is parked out of the layout list; DOCK's 0.2 went with DOCK, 2026-11-09), showcase, glass and frame -0.06 (the car in the middle, between the category words and the blocks on the right). Raise one to push the car right, out from under a left panel. sunsetPins -0.075 (the concept's -0.06, a little further so EXHAUST's label clears the car's tail and the panel). sunsetSheets -0.02 (the two sheets' frame: the left sheet is the narrower, so the room between them is a touch left of the middle). |
| layoutFraming | How much further back than the fit the full shot's eye stands, by layout (2026-11-20); not listed = 1. sunsetSheets 1.22: the two sheets leave the car 0.42 of the screen's width, and at 1 the Kamri side-on spanned 0.37 with both ends under the sheets; at 1.22 it stands clear (emulator). Larger = a smaller car. Close shots are not changed by it. |
| layoutNudge | A PC garage's car stands in the middle of the room the garage leaves it (the view's `offset`); this moves it that share of the screen's width right, where the turning car's sweep stands off that middle as the eye sees it (2026-12-17): pcPhoneCol 0.006 (the PC's one layout since that day; the layouts tried beside it are in the row below). Measured by projecting every part's corners over a full turn every 3 degrees (Studio, 1064 x 573 under the top bar, the Kamri). |
| layoutFitW | The car room's width (the body's reference pixels, 470 tall) the PC garage's framing was measured at: pcPhoneCol 432. A window narrower for its height (16:10, 4:3) leaves a narrower room and the framing grows in proportion, so the car keeps its space. |
| PC layouts, 2026-12-17 | The owner: "make sure its perfect from every angle with enough space". The sweep over a full turn against the room between the UI's pieces, before and after (gaps left / right / top / bottom, px): SHOWCASE at 1.22: car 463 wide in a 423 room, under the column and the panel; at 1.49 (lift 0.031): 21 / 21 / 177 / 194. FOOT BAR at 1.18, lift 0.08: 23 / 81 / 66 / 98; at 1.09, lift 0.06: 33 / 36 / 72 / 73. PHONE + COLUMN at 1.15: 24 / 38 / 183 / 148; at 1.13, lift 0.031: 25 / 27 / 161 / 165. SHOWCASE and FOOT BAR were removed the same day (PHONE + COLUMN picked). SHOWCASE's eye stopped at the bay's wall at about 1.27's distance, so the full shot's lens widens by the distance it was short (50 to 57.4 degrees there; GarageView `fullFov`). |
| viewHides | The garage shell's parts hidden on this screen while the view is up: RoofBeam and Beam, the dark steel beams under the roof that crossed right behind the cash and read as its shadow (the owner's phone, 2026-10-12). Add a part's name to hide it from the view too; empty shows the whole shell. |
| thresholdRangeM / fadeSeconds / noticeSeconds / exitCamera | The doorway is watched within 12 m (on foot the character's root; seated, the car's chassis, see driveIn); the fade is 0.2 s each way; a short notice (the car could not be shown) stays 3 s; on leaving the camera starts 4 m behind and 1.6 m above the character at ExitSpot. |
| exitView | Driving back out of the garage (2026-12-17, the owner: "have the camera positioned in front view of car and to some default zoom setting - not too far, also make sure that the car is stationary so it doesnt roll back into the garage"). `yawDeg` 180 stands the chase camera straight ahead of the nose looking back at the car (150 or 210: a front corner); `pitchDeg` raises it; `zoom` 0.8 is the kit camera's distance as a share of its own (5.0 m from the seat, measured; its pinch runs 0.45 to 1.8, smaller is closer); `holdSeconds` 4 is how long our own cars' camera waits before easing home (the kit car's stays until the car drives forwards over 15 km/h). `park` puts the kit car's lever on as it is handed over (client `KitPad.parkRun`); the first touch of the gas or the brake lets it go. Measured in Studio: lever on at hand-over, 0.01 studs/s for 5 s, off 0.6 s into the gas with the car at 9.6 studs/s. Not in first person. Our own cars (TANTEEL, TAKHMEES) get the camera only, no parking. |
| (the way out, by what was done inside) | The owner, 2026-12-17: "if i click tune on the right side button while driving but dont make changes to car, then i should just continue from the position where i left off. if i make a change to my car then i should come out of the garage. also when i leave the garage my car should be completely stationaty". A visit made in the car from the road (the top row's TUNE, the car menu's CUSTOMIZE) remembers the car, its saved look and the plate as it begins (client `GarageView.cameAfar`). Left with all three as they were, the car stands where it was taken from, upright, lever on, the camera behind as it was (server `GarageService` "driveBack"). With a change, or after driving in at the door, it comes out at the garage with `exitView`'s camera. Measured in Studio in the kit car: no change, back 1.1 studs from where it was (the kit car settling on its wheels), 0.00 to 0.01 studs/s from 0.6 s after seating for 8 s; paint bought, out at the garage 323 studs away, within 0.02 studs for 3.4 s, lever on both times. A part fitted with EQUIP counts as a change at once (`GarageView.carChanged`, 2026-12-18): the look's attributes arrive a moment after the tap, so BACK pressed right after EQUIP read the old look and went back to the road. Fitting the first part again still counts. |
| views / soon | The panel's sub-tabs per category. Since 2026-12-17 WHEELS is RIMS alone, LIGHTS is HEADLIGHTS and UNDERGLOW, and SUN STRIPS is not a category (the owner: tyres and tail lights removed, sun strips "entirely for now ... we will add this or flags or something later as part of an update"). `soon` lists the sub-tabs with nothing to pick: the panel says COMING SOON. The tyre, tail and decal items stay in `CosmeticsConfig`, on saved looks, in the daily case and in the store's drops and sets. |
| turn | How the garage's car and camera turn (2026-12-27, `garage-feel-brief`: the owner compared a web concept with the game and wanted its turning). One ease carries the turntable, the camera's place, its aim and its lens: `easeSeconds` 1/7 (63% there in 0.14 s). Measured in Studio, PAINT to EXHAUST's tips, 98 degrees round: car and camera both 98% there 0.55 s after the tap, and in step the whole way; before, the car took 1.1 s from 76 degrees and the camera a separate 0.8 s with a slow start. `dragDegPerPixel` 0.42: a drag moves where the car should face and the car eases after it (no flick any more). `tiltDegPerPixel` 0.16: an up or down drag tilts the eye round the car's middle, between `tiltMinDeg` 3 and `tiltMaxDeg` 30 (the lamps and ceiling clear it at 30). `tapPx` 8: a press is a tap, and leaves the camera alone, until it has moved this far. `idleSpin` false: the car stays where the player leaves it; true brings back the 8 degrees a second. The pins layout still goes back to its pose. The garage only: the dealership and the packs' showrooms keep the two rows below. |
| spinDegPerSec / dragDegPerPixel / inertiaSeconds / resumeAfterSeconds / maxFlickDegPerSec | The dealership's and the packs' turntable (the garage's is `turn`, which shares spinDegPerSec and resumeAfterSeconds): 8 degrees a second (measured 7.6 in Play), 0.35 degrees per pixel of drag (a 200 px drag turned it 76 degrees, auto-spin included), flick decay over 1 s capped at 360 degrees a second, and 3 s before auto-spin resumes. |
| driveIn.zoneMarginM / outM / clearM / leaveRangeM / blockedText / holdSeconds | Driving in (round 2 §3): driving your own car, the chassis's centre in DoorZone's box opens the view with that car at any speed (the 20 km/h limit, maxKmh and serverSlack, went on 2026-10-14: the car parks at once, so the walls never come into it). The server checks the chassis within zoneMarginM (6 m: about 3 m of travel over 100 ms of ping at 100 km/h, past the box's 2 m inside the door) of the zone's box, then parks the car outM (7 m) straight out from the zone's centre, facing out, anchored, prompt off; leaving seats the player back in it there. clearM (3 x 6 m) is the spot's footprint: any other car or player in it refuses the drive-in with blockedText. The parked ride height is the live chassis height over the floor, clamped between half the body's height and the bay's spawn height (half body + spawn.spawnHeightM). A drive-out is refused (walk-in exit instead) unless the character's root is within leaveRangeM (20 m) of DoorZone. On a drive-out the car stays anchored through the seating until the client's car controller runs and sends "go" (about 50 to 270 ms; VehicleController skips its sim step while the chassis is anchored, so no warnings); the server lets go after holdSeconds (2) if it never comes, or clears a hold whose player is no longer the driver. Un-anchored at the seat instead, the car fell for the 20 to 75 ms before the client's sim started and 2 in 5 drive-outs flipped (fix, 2026-09-28). Measured in Play 2026-09-28 (kamri07): drive-ins at 9.7 and ~15 km/h opened the view, parked at 7.00 m out, facing out (dot 1.00), 1.01 m chassis ride height kept; one at 74 km/h did nothing (then the limit). Final pass (same day, after the ride-height clamp): parked chassis 1.007 m over the pad against 1.003 m for the car settled after a normal spawn, tyres on the pad. outM down parks nearer the door (below ~5.7 a 5 m car's tail reaches ExitSpot). |
| shots | The close shots (garage-polish, 2026-10-05; the owner: "when selecting exhaust tips or flames, it should like zoom into that part and for the flames, shoudl do a quick play of it"). Each turns the turntable so the car shows the camera one side and holds it (no spin), and brings the camera in toward a point on the car: `faceDeg` (0 nose on, 90 the right side, 180 the rear), the aim (`hub` a wheel hub, `outlets` the exhaust outlets' middle, or `box`, a point in the body's box as fractions; a hub or outlets the car lacks falls back to `box`), `distanceM` (eye to aim, flat), `eyeHeightM`, optional `fovDeg`, `brake` (brake lights on). The camera keeps the full framing's bearing and only comes closer, so it never meets a wall. side (tint) 90°, 4.2 m, 1.35 m up; wheel (rims, tyres) the front-right hub, 75°, 3 m, 0.7 m (at 2.3 m the wheel filled the frame); head 35°, tail 150° with the brake lights; windscreen (sun strips) 10°, 3.6 m, 2.4 m up; plate 180°; exhaust (tips, flames) the outlets, 195° (REV's old angle: at 35 off square the right-hand flame ran off the screen), 3 m, 0.45 m (from 0.8 m the Krown Vik's factory pipe hid under its bumper). Closer: smaller distanceM. |
| shots: a panel each | `frontBumper` (330 degrees, the brief's -30), `grille` (336), `bonnet` (338, 3.3 m, 2.9 m up; was 22, 3.8, 2.3), `rearBumper` (145), `fenderLeft` / `fenderRight` (298 / 62) at 2.8 to 3.6 m (2026-12-27, `garage-feel-brief`), so the camera is on the panel as it comes off. The rear stays at 145: at the brief's -150 the MODS panel covered half the bumper. A right front corner is seen from 30 (`frontBumperRight`), a left rear one from 210 (`rearBumperLeft`). `frontLeft` and `bumperLeft` are gone. |
| focus.easeSeconds / arriveDeg | Outside the garage (its own is `turn`; arriveDeg is for both): the turntable eases to a shot's angle with a 0.25 s time constant (1.1 s from 76 degrees away, measured for REV); a shot's follow-up (a flame's burst) runs once the camera move (`UITheme.motion.camera`, 0.8 s, Sine in-out) is done and the turntable is within arriveDeg (1.5). A drag goes back out to the full framing; tapping the sub-tab again goes back in. |
| views | The panel's sub-tabs per category, each with its label and shot (`"full"` is the whole car, turning). A category with one view shows no sub-tabs. PAINT has COLOUR, FINISH and TINT: FINISH became a sub-tab of its own in the garage-ui-overhaul (2026-10-06), where its pills took three rows above the colours. How the panel looks is in UI_SYSTEM.md (the shade, the rail, palettes and lists). |
| headFlash | A headlight colour tapped: the lamps blink `blinks` (2) times, off 0.09 s, on 0.14 s. |
| sounds | The panel's sounds for this player (`GarageSounds`): tab (Roblox_UI_Small_Click), tap (Roblox_UI_Bright_Click, an unbought preview), fit (Pro Sound Effects impact wrench, an owned item fitted), buy (Pro Sound Effects cash register), error (Roblox_UI_Delete); ids and volumes, picked unheard for the owner. A sound that fails to load stays silent; volume 0 mutes one. |
| feel | An item's press scale (0.96), the pop when an item is fitted or bought (1.06 and back), the cash count-down after a purchase (0.6 s). |
| peekSeconds | A PC's peek (ui-polish, 2026-11-09): seconds the pointer must rest on an item before it shows on the turntable car, unpicked (0.12). 0 repaints the car at every swatch the pointer crosses; longer reads as lag. Checked in Play: resting on Sodium Orange painted the Kamri orange with the foot still naming Factory and the action still ON YOUR CAR. |
| previewLampsOn | The preview's headlights (and so its tails) are lit, so the Lights category shows. |
| aimHeightM | A view light with no `aimM` aims at the turntable centre this high (the car's middle). The view's lights themselves are the interior look's (GarageThemes below; until 2026-11-09 four lights lived here: key 1, fill 1.5, rim 1.5, under 0.4). Each is scaled per sky option by 2^(default exposure - option exposure), so at night (+0.4 stops) they run at 0.76. |
| bakedGlow / bakedGlowSkip | The interior's painted-on light per sky option: each panel's LightInfluence becomes 1 - (1 - built) * glow. Sunset 1 (as built), night 0.5. The sign (Fascia) is left alone. |

### Garage presentation (`GarageConfig.rev`, `swapSound`, `reveal`, `cantAfford`)
The owner, 2026-11-11: "work more on the UI as a whole including garage, store ... reffer to ... Garage store presentation" (`ref/garage-store-presentation.md`). Its numbers are the starting values; the owner judges them in play. Client `Garage/Rev`, `Reveal`, `Garage/Looks/Parts` (the shake). Built and removed the same day (the owner, 2026-11-11: "the strange transitions are not great tbh, also the effects in the garage (sparkles/light flashes etc)"): the tyre-smoke wipe in and out of the garage (`wipe`), the light, sparks and outline flash on a part going on (`swap`, `Garage/SwapFx`), the view's lights rising with the revs (`rev.glow`) and the reveal card's sparks.
| Field | What it does, and which way to move it |
|---|---|
| rev.riseSeconds / fallSeconds | REV held: rest to the top in 0.8 s, back in 0.6 s (the ref's). Shorter is snappier; longer reads as a heavier engine. |
| rev.topFraction | How far up the redline the held revs climb: 0.9 (6,120 rpm on the Kamri; measured in Play, the high-load loop at pitch 1.18). |
| rev.popFrom | Let go at or above this much of the climb and the exhaust on the car pops and flames (`ExhaustPops.rev`): 0.6. Lower pops on a light blip too; above 1 never pops. |
| rev.restGain / gain | The engine's level at rest (0: silent until REV is held; raise for an idle in the room) and while revved (1: the driving level). |
| rev.blipSeconds | An exhaust tip or flame tapped, and an epic or better bought: the car revs itself this long, then pops (0.5). 0: no blip. |
| rev.key | A PC holds R. |
| swapSound | The sound of a part going on by the panel's set: spray (colour, finish, tint), switch (head and tail lights), tap (sun strips); anything else the impact wrench (`fit`). The two new sounds are in `sounds`, picked unheard like the rest. |
| reveal.charge / hold | The wait before a reveal's card and how long it stays, by tier: charge 0 / 0.15 / 0.3 / 0.6 / 1 s, hold 0.9 to 2 s (common to legendary). Longer charge is more anticipation; 0 shows the card at once. |
| reveal.repeatShorten | A tier seen before this session plays its charge and hold times 0.5. 1: always in full. |
| reveal.dim / dimFrom | From `rare` up the screen dims by 0.5 behind the card and takes the tap (jump, then away); lesser tiers stand aside and taps go through. |
| reveal.tremblePx | The sealed card's shake while it charges, by tier (0, 0, 2, 4, 6 px: the card, never the camera). 0: still. |
| reveal.popSeconds / outSeconds / boxSeconds | The card's arrival (0.32 s), its going (0.18 s), and the daily case's shake before its lid goes (0.6 s). |
| cantAfford | BUY on the confirm sheet without the cash: the sheet shakes 7 px, 3 swings, over 0.3 s, with the error sound. |
| previewDroppedText | Said on leaving with an item tried on and not bought. |

## GarageThemes (the garage's interior looks; side variants)
`src/shared/GarageThemes.luau`, built by client `Garage/GarageInterior` over the server's shell and applied by `GarageView` while the view is open. The owner, 2026-11-09: "work heavily on the garage aesthetics. 1. the garage interior making it more appealing, you can create multiple versions ... 2. the garage lighting - needs to be optimal and needs to be best to show car edits". **In Studio, T cycles the looks while the view is open** (Bay Lights, Night Shift, Detail Bay, Sundown, Tungsten, Tungsten Bright, Tungsten Low, After Hours, Golden Bay, Studio, Gallery, Workshop), named on screen; the LocalPlayer attribute `GarageTheme` holds the choice; players get Bay Lights (`GarageThemes.MAIN`) since 2026-12-06 ("The indoor looks" below), Sundown before it, the owner's pick of 2026-11-12, built from the concept `garage_thumbs_polish_G`. A look may put the view's eye on the car's other side (`yawDeg`; Sundown's -30). Positions are view-frame metres (as GarageConfig); `room` holds the display bay's measured faces.

**Sundown (main, 2026-11-12).** The room is in WORLD.md "Interior looks". Its knobs, in `GarageThemes.themes.sundown`:
| Field | Now | What it does, which way |
|---|---|---|
| yawDeg | -30 | The view's eye, degrees round from the car's nose toward its right. Negative is the car's left: the doors on the screen's left. Toward 0 the eye goes to the door's axis and the back-left corner slides further left of the car. |
| bay.doors | z -4.8..-1.2 and -0.2..3.8 | Each doorway along the left wall. Read off the concept from the eye: the far door fills 30 to 40% of the screen's width, the near one 4 to 27%. |
| bay.doorHeightM | 3.9 | The doorways' height (the ceiling is 6.05). |
| bay.sky | 30 m out, 75 x 18 m, clear 0 / 0.15 / 0.85 | The evening outside: a glowing card with the sky painted over it. `clear` is how far the paint lets the glow through at the top, the middle and the horizon: higher is a brighter, whiter sky in the doors. `colors.skyGlow` is the glow. |
| bay.streaks | none (was along (0.594, 0.805), 4.6 and 6 m, clear 0.45) | A painted streak of sun on the floor inside each door, for a look whose sun does not come in. Sundown's does since 2026-11-13 (`env.sun`), so it has none. |
| env.sun | toM (-0.875, 0.277, 0.398); clockTime 8.32, latitude 84.5; brightness 1.7; colour 255,150,70; exposure -0.25 | **The view's own sun, through the doors** (below). `brightness` is how hard it lights what it reaches: at 3 the lit side of a white car was white. `color` is its orange. `exposure` is the whole picture's (the world's sunset is -0.3). `toM` is the way to the sun from the turntable; the hour and the latitude put it there. |
| pendants | 0.3 over the car, 1.5 by the wall; `colors.lamp` 255,244,230 | Higher over the car flattens a white car (0.5 until 2026-11-13: the flank stood at 254 of 255); by the wall it lights the brick. `lamp` is the light's colour (the bulbs glow `bulb`). |
| lights[1] (warm air from the far door) | 0.6 (1.0 before the sun) | Warm light round the car's back and roof. |
| lights[2] (warm air from the near door) | 1.0 (2.6 before the sun) | Warm light on the floor beside the car. |
| lights[3] (the panel on the eye's side) | 0.2, white (0.4 before) | The flank the screen shows. Higher flattens it. |
| env.ambient | 88, 78, 70 (108, 101, 94 before) | The room's own light. Higher flattens the car and lights the brick from wall to wall; at 64/56/52 the floor in front of the car was black. |
| env.grade | brightness 0, contrast 0.14, saturation -0.16, tint 255,240,224 | The picture's finish. Higher saturation turns the brick and the floor red under the evening's light. |
| env.bloom / env.dof | 0.45, 20, 1.5 / far 0.16 | The glow round the doors and the lamps (0.8 / 24 / 1.1 bled the doors across the wall); how soft the room is behind the car. |
| env.atmosphere | density 0, haze 0 | The world's haze while the view is open (the world's is 0.2 / 0.9). Above 0 the room fogs orange. |
| colors.floor / brick | 150,146,140 / 142,104,82 | Grey concrete; warm brown brick (150,92,66 came out three parts red to one green under the evening's light, the concept's two to one). |
| colors.skyGlow | 232,138,84 | The evening in the doors: orange at the top to gold at the horizon. At 255,226,170 the doors were two white panels. |

**The garage's sun (2026-11-13).** The owner, of the game beside the flow round's `garage_1_paint`: "continue to work on the lighting and stuff of the garage - you can see a clear difference here ... make sure it matches way more". The place's lighting is ShadowMap, where a lamp adds light to whatever is near it whichever way the surface faces: under lamps alone a car has no lit side and no shaded one, and a white car at Sundown's old levels was one flat white. Only the sun lights by the way a surface faces and casts shadows. So Sundown brings it in: while the view is open the client sets `Lighting.ClockTime` and `GeographicLatitude` so the sun stands outside the door wall, 16 degrees up and a little to the eye's side, with its own strength, colour and exposure (`GarageInterior.applyEnv`; `Sky.hold` keeps the player's sky from putting its hour back; all of it is restored on leaving). Its light comes through the two doorways, whose brick casts the shadows, crosses the floor under the car to the back and far walls, and gives the car a lit side, a shaded side and a shadow that turn with it on the turntable. The room's own light came down with it (the rows above).

Measured on the emulated phone, a factory-white Kamri side on, by region of the capture against the concept (`assets/generated/ui/refs/current/emu/built_garage_sun.jpg`):

| Region | Before (2026-11-12 values) | Now | Concept `garage_1_paint` |
|---|---|---|---|
| The car's flank | 254, 209, 157 at the first try, flat white in the owner's capture | 226, 178, 135 | 224, 163, 112 |
| Floor in front of the car | 110, 67, 37 | 76, 48, 29 | 71, 53, 48 |
| Back wall | 86, 22, 3 | 74, 24, 7 before the brick's new colour | 60, 32, 17 |

(The "before" column's floor and wall are the first try with the sun in, not the 2026-11-12 look, which was not measured this way.)

**The indoor looks (2026-12-06): Bay Lights, Detail Bay (main), and Night Shift (removed the same day).** The owner, of Sundown on their phone: "the garage itself, lighting needs a lot of work as the overall car color etc is flat. make it indoor and make maybe a couple variations - higher quality". Sundown's car is shaped only by the low sun at its doors, so a car turned away from them, or a dark one, was one flat tone (a navy Kamri read near black). The indoor looks are Sundown's room with the doors shut (`indoor = true`: the shutters stay down in the view and nothing outside is drawn) and the sun brought in from overhead instead: while the view is open the shell's roof and every shell part beyond the turntable (more than 0.5 m outside its rim, or above the ceiling) casts no shadow, so the look's sun falls through the ceiling as its lights would (`GarageInterior` `viewSet`). The roof and the bonnet are lit, the flanks fall off below them, the car throws a hard shadow on the turntable, and all of it turns with the car. The fixtures on the ceiling are where that light seems to come from: twin-tube battens (`battens`) or the honeycomb (`hexGrid`). The ROOM chip in a phone's garage (tiles and pins frames) walks `GarageThemes.walk`: Bay Lights, Night Shift, Detail Bay, Sundown. T in Studio walks every look.

| Look | The sun (`env.sun`) | The room | Knobs to move |
|---|---|---|---|
| Bay Lights | 64 degrees up, from the eye's side (`OVERHEAD`); 1.6, neutral white 255,246,234, exposure -0.15 | Sundown's brick, a darker floor (128,124,118), three battens over the car, the pendants at 1.0 by the back wall, ambient 64,60,58, the dark studio sky | `sun.brightness` (car and floor together), `env.ambient` (the shaded flank and the walls), `pendants` (the brick) |
| Detail Bay | 74 degrees up, nearly straight down (`ZENITH`); 1.7, 255,252,248, exposure -0.25 | White plaster (`wallMaterial`), a dark glossy floor (SmoothPlastic, Reflectance 0.16 in the view), the honeycomb, three white wall washes aimed away from the car, ambient 92,92,96, the light studio sky | `floorReflectView` (the panels in the floor), the washes' brightness (the walls) |

The suns' hours and latitudes come from the sweep below (each within 0.001 of its `toM`). Seen 2026-12-06 in Studio's phone emulator on the Kamri, white and painted navy (26,34,70), from the garage's visit camera: the navy read as navy in all three where Sundown's capture on the owner's phone showed it near black. **How it was seen:** the emulated phone took no clicks that day, so the view was opened by a second copy of `GarageView` required from the command bar. In that copy the studio skies never load (the command bar has no network) and the game's own copy keeps the shell's ceiling strips on (it does not know the view is open), so the captures turned the strips off and set the sky's faces by hand. In the game both happen by themselves. The lighting also takes a few seconds to settle after the shadows change; the first captures were taken too soon.

**Removed the same day: Night Shift, Carbon, Villa, Pit Lane and Sundown.** The owner, of the ROOM chip's ten: "remove variations 6 onwards" (Carbon, Villa, Pit Lane, Night Shift, Sundown). They are gone with what only they used (Villa's mashrabiya and palms, Pit Lane's stripe and rack, the glowing line at the walls' foot, Night Shift's sun, Sundown's evening outside the doors). Sundown's table stays in `GarageThemes` as `SUNDOWN`, out of the looks: its brick room is the one every indoor look is built in and its light is the dealership's. What was learnt from them: Limestone and Marble read rough and icy on a phone; a dark floor under the light sky needs its gloss low (0.05); a pale band of floor along the far walls is the floor's sheen at a low angle.

**The working garages (2026-12-06): Service Bay, Tuning Shop, Old Garage.** The owner, of the rooms on the ROOM chip: "5 or 1 looks good... make some more variations that actually look like a garage/workshop" (5 is Bay Lights, 1 Detail Bay). Each is one of those two lights (`shop` clones the look and may warm its sun and its ambient) over a real shop's kit, built in `GarageInterior` from shared pieces: `carLift` (a two-post lift, posts banded yellow and black), `toolWall` (a pegboard of spanners, screwdrivers, hammers, a saw, pliers), `workbench` (with a vise), `shelving`, `compressor`, `wallKit` (a hose reel and an extinguisher on the door wall), `floorKit` (jack stands, a creeper), `stains` (oil), `cautionColumn`, `tyreChanger`, `engineStand`, `rimWall`, `engineHoist`, `drums`. Their colours are `GarageThemes`' `KIT`. On the ROOM chip they follow Detail Bay and Bay Lights.

| Garage | Light | What is in it |
|---|---|---|
| Service Bay | Bay Lights | The lift behind the car to its right, the red roll cab, shelving, the bench and tool wall at the back left, banded columns, the compressor, the hose reel and extinguisher, jack stands, oil on stained concrete (118,114,108), the HAJWALA GARAGE board |
| Tuning Shop | Detail Bay | Twelve rims over two red roll cabs on the back wall's right half, the lit HAJWALA TUNING sign over them, an engine on a stand, the tyre changer; the bench, tool wall and shelving behind the car |
| Old Garage | Bay Lights, the sun warmer (255,228,190 at 1.5) and the room warmer (ambient 60,52,46) | Darker brick and concrete, two packed shelvings, an engine hoist, drums, tyres stacked about, more oil |

From the view's eye (front right, 1.5 m up) the back wall's left half is behind the car, so what shows a room is on the right half and the door wall: the show pieces go there (Tuning Shop's rims were first at the left, hidden). Oil as rectangles read as black squares; it is round faint blotches overlapping. Seen 2026-12-06 from a camera set at the view's eye. The pale floor along the far walls in every room is the floor's sheen at a low angle under the light from above (it changes with neither the floor's colour nor its Reflectance, and nothing shades the near floor).

**The fresh rooms (2026-12-06): Body Shop, Drift Team, Majlis Garage, Collector.** The owner: "remove variations 6 onwards. then make fresh variants while maintaining the lighting i like". Each is Detail Bay's or Bay Lights' light (`shop`) in a room unlike the working garages, its show pieces on the back wall's right half, beside the car from the view's eye.

| Room | Light | What is in it |
|---|---|---|
| Body Shop | Detail Bay | Doors and a bonnet on stands in primer and red (`panelStand`), two extraction fans high on the wall (`wallFan`), the BODY & PAINT board, paint tins on shelving, masking paper (`paperStand`), steel grates let into the floor (`floorGrate`) |
| Drift Team | Bay Lights | A wall of used tyres (`tyreWall`, stacks of three to six; behind the car at first, moved right), spare bumpers over it (`bumperWall`), the team's board, orange and dark banners from the beams (`banner`), the bench and an orange cab behind the car |
| Majlis Garage | Bay Lights, warm as Old Garage | Floor seating along the wall (`floorSeats`) under a Sadu weave (`saduHanging`: added when the seating alone sat low and small in the picture), a Sadu rug (`saduRug`), a low table with a dallah, cups and an incense burner (`coffeeTable`), the neon هجولة over it |
| Collector | Detail Bay | A leather sofa (`sofa`) under two framed posters (`poster`), a shelf of trophies (`trophyShelf`), an old fuel pump with its globe lit (`fuelPump`), the neon HAJWALA sign; the tool wall, two black cabs and shelving behind the car |

The ROOM chip walks Detail Bay, Bay Lights, the three working garages, then these four. Seen 2026-12-06 from a camera set at the view's eye on the navy Kamri.

**The earlier interiors, relit (2026-12-06): Tungsten, After Hours, Studio, Gallery, Workshop.** The owner: "can you include all the different interior versions we have had in the game but match the lighting to what it is now". The looks from before Sundown keep their rooms and take the light of now (`relight` in `GarageThemes`): Bay Lights' for the cozy looks and the workshop, Detail Bay's for the studio and the gallery. Their grading, studio sky, sun and view lights are the base's (their own softboxes and spots over the car lit it flat under ShadowMap); the lamps you can see stay lit at 0.5 at most (`LAMP_CAP`). Their eye is on the car's other side (`GarageConfig.yawDeg` 30, against the indoor rooms' -30), so Bay Lights' sun is mirrored across to it (`OVERHEAD_MIRROR`: 64 degrees up from the eye's side, hour 10.43 and latitude 34.9 by the same sweep, within 0.001) and so is the fill panel. `GarageInterior`'s `viewSet` lets an indoor look of any room (not only Sundown's) take its sun through the shell. They come last on the ROOM chip.

| Room | Light | What it is |
|---|---|---|
| Tungsten | Bay Lights, mirrored | The cozy workshop: brick back wall, enamel pendants, the HAJWALA MOTORS tin sign, a pegboard, the clock; the lift bay open beside it with a car up on the lift |
| After Hours | Bay Lights, mirrored | Tungsten's room with a red neon هجولة and one pendant |
| Studio | Detail Bay | Dark walls, tall softboxes, an orange cove line and turntable ring, smoked glass to the workshop, the honeycomb |
| Gallery | Detail Bay | The white infinity cove |
| Workshop | Bay Lights, mirrored | The building's own shell, plain, the orange turntable ring, the lift bay beside it |

Tungsten Bright, Tungsten Low and Golden Bay are relit too but stay behind T: they are Tungsten's room and differed only in their light. Sundown and the four removed the same day are not brought back; the dealership uses Detail Bay's light since 2026-12-09 ("The dealership's room"). Seen 2026-12-06 from a camera at each look's eye on the navy Kamri.

**Narrowed to four (2026-12-06): Majlis Garage (main), Old Garage, Body Shop, Collector.** The owner, of the fourteen on the ROOM chip: "narrow down to 5 6 8 9". The rest are removed with what only they used (in git before this commit, as the drive feels were when narrowed): Service Bay, Tuning Shop and Drift Team with their pieces (the car lift, the rim wall, the tyre changer, the engine stand, the tyre wall, the banners, the bumpers, the banded columns); and the earlier interiors with their builders (Tungsten and its Bright and Low, After Hours, Golden Bay, Studio, Gallery, Workshop: `buildCozy`, `buildStudio`, `buildGallery`, the shop lights, the wall lamp, the dust). Detail Bay and Bay Lights are no longer looks either: their tables stay as `GarageThemes.base`, the light the four are built from (as Sundown's stays as `SUNDOWN`, their room). Then the owner's pick of the four ("lets go with room 3"): Majlis Garage is the main look and the ROOM chip is gone; Studio's T and the GarageTheme attribute reach the other three (`order`). `GarageThemes.spec` checks them (indoor, a sun from overhead, a dressing each, the light budget). The sections above describe how each was reached.

**Majlis Garage Vivid (`majlisVivid`, 2026-12-27, the owner's `garage-feel-brief`).** The majlis room in a low warm sun with violet shade, to compare with Majlis Garage: T in Studio, or the LocalPlayer attribute `GarageTheme`. `MAIN` is unchanged. The brief's numbers were a start; from this eye its sun stood nearly behind the camera and lit a white car flat white, so these are what matched its picture (Kamri, turned 90 degrees, PAINT open, average RGB on the screen):

| Region | Majlis Garage | Brief's first numbers | Now | Brief's target |
|---|---|---|---|---|
| White car, shaded flank | 156,150,149 | 200,195,205 | 157,152,169 | 122,118,130 |
| Floor in front | 122,109,96 | 81,50,40 | 94,61,51 | 90,61,49 |
| Back wall | 110,68,51 | 186,97,60 | 90,52,39 | 64,35,26 |

(Majlis Garage's flank was read with the car a further 90 degrees round.) The white flank stays lighter than the target because darkening it took black and navy cars to nothing.

| Field | Brief | Now | Why |
|---|---|---|---|
| `env.sun` | toM -0.28,0.576,0.768 at 2.0 | the dealership's, -0.647,0.588,0.485 (clock 9.388, latitude 64.15) at 1.7 | A lit and a shaded side from this eye. Lower brightness if white burns out. |
| `ambient` | 66,58,80 | 84,74,104 | The shaded side of dark paint. Raise it, kept violet, if a side is too dark. |
| `env.reflect.diffuse` | 1 (the world's) | 0.4 | At 1 the sky lit the shaded side as pale as the lit one. |
| `env.grade` contrast / brightness | 0.16 / 0 | 0 / 0.02 | At 0.16 the shaded door read 0,0,1 on black and 0,1,21 on navy; now 6,7,12 on black. |
| `env.grade` saturation | 0.10 | 0.04 | The brick went orange. |
| `colors.brick` / `floor` | 146,92,66 / 96,82,76 | 72,53,44 / 102,89,84 | The wall and the floor against the target. |
| pendants | 1.6 | 1.1 | The same wall. |
| `sunThroughWall` | none | true | The left wall's shadow lay across the car's side. |
| `ringLineM` | none | 0.04 | The thin gold line round the plate. |

**Finding the hour and the latitude again** (they hold only while the garage faces the way it does in the world; in Studio the view warns if the sun stands more than about 5 degrees from `toM`): with the view open, in the Client datamodel, tick `SkyFree`, then sweep `Lighting.GeographicLatitude` over 60 to 90 and `Lighting.ClockTime` over 6 to 14 for the largest `Lighting:GetSunDirection():Dot(target)`, where `target` is `toM` taken through the garage's view frame (view-frame +x is world -z and +z is world +x as the garage stands now). A sun aimed further toward the eye than about half as far along the wall as into the room misses the near doorway. Not checked: the other looks under T (they have no `sun` and keep the player's sky), a PC window, Reduce Motion, the night sky option.
| colors.ring / plate / foot | 96,92,90 / 70,66,64 / 44,41,40 | The turntable's three tones. |

Seen in Studio's phone emulator on a factory-white Kamri (2026-11-12), first try against now:
| Field | First try | Now | Why |
|---|---|---|---|
| env.ambient | 80,66,56 | 98,84,72 | The floor and the far brick were black; at 112,96,84 a white car lost its shading. |
| colors.floor | 92,84,76 | 128,118,106 | Rendered near black under this light. |
| the far door's sun | 2.2 | 1.1 | With the pendants at 1.5 the car was one flat white. |
| pendants over the car | 1.5 | 0.9 | The same. |
| the near door's sun on the floor | 1.5 | 2.6 | The floor beside the car was as dark as the rest. |
| the eye's panel | 0.7 | 0.35 | Flattened a white flank. |
| sky brightness | 1.3 | 2.2 | The evening read as a dim orange wall. |
| the sun's glow | 6 rings | 16 fainter rings | The six showed as six discs through the far door. |
| turntable ring / plate | 30 / 50 grey | 112 / 86 | With the foot they were one black disc; the rim is Metal and shows the dark studio sky. |
| turntable foot | 0.42 m wide, over the rim | 0.3 m, under the rim's top | A black moat round the car. |
Second pass the same day, after the owner saw it ("ok better but lighting is still off, reffer to the image again"): the concept is bright and near neutral with the orange only where the sun is; the build was dim and orange all over.
| Field | Was | Now | Why |
|---|---|---|---|
| env.atmosphere | the world's (0.2 / 0.9, orange) | 0 / 0 | The haze fogged the room: the single largest part of the orange. |
| env.ambient | 98,84,72 | 108,101,94 | Near neutral: the floor reads grey, the car white. |
| env.grade tint / saturation | 255,238,218 / 0.04 | 255,248,238 / -0.04 | The warm tint made a white car peach and the brick a hot red. |
| pendants' light | the bulb's orange, 0.9 | near white, 0.5 | White light on the car; lower, so its panels and nose read. |
| the low floor light | 0.2, warm | none | It showed as an orange spot on the plate under the car. |
| the sky outside | painted, brightness 2.2 | a Neon card under the paint | A SurfaceGui's Brightness changed nothing; the Neon glows and blooms as the concept's doors do. |
| the sun on the floor | a spot only | painted streaks inside each door | The spot is a soft patch; the concept has streaks. |
| colors.floor | 128,118,106 | 150,146,140 | Brown under the old light; grey concrete now. |
| colors.brick | 128,72,52 | 150,92,66 | A dark saturated red; the concept's is a lit warm brown. |
Not judged: a PC's framing, other paints than white, the Night sky option, a real phone.

**The cozy looks (the main ones from 2026-11-09 to 2026-11-12).** On the first cut's Workshop look the owner said: "this one where it looks like an actual garage is the direction i want to head but why is it so bright/glowy? i wanted a more cozy kind of aesthetic ... with more ambient mechanic shop vibes. make some more variations". What glowed: a 1.4 softbox and two 1+ spots on a white car under the world's bloom (threshold 1.1), and the turntable ring as Neon. Research before building (warm 2700-3000 K light in layers; pools of light from visible fixtures, pendants with warm bulbs; a dim room with a faint cool fill from outside; lived-in clutter; from This Old House and Simple Lighting on garage lighting, and 80.lv on lighting closed game interiors) gave three looks over the real workshop, lit by its own lamps:
| Look | The room | The light |
|---|---|---|
| Tungsten (main; Tungsten Low is its first cut) | Red brick on the display bay's back wall (the shell's outside sandstone shows there once the photo backdrop goes, and read as a dirt wall), a pegboard of tools, a steel shelf of oil cans and boxes, a green tin HAJWALA MOTORS / هجولة sign, a clock, three green enamel pendants over the car, a twin-tube shop light on chains over the camera's side, a caged wall lamp, the shell's strips glowing low and warm, no ring glow. | The three pendants (2.0 each, straight down, warm), the shop light (0.6, neutral, on the car's flank), the wall lamp, a soft warm line down the doors, dusk blue from the door, a pool over the lift car beyond the columns, a low warm fill: 9 lights (10 live in Play with the campfire, of 12). |
| After Hours | The same room, strips off, one black pendant, a red neon هجولة on the brick. | One pendant (1.6), moonlight from the door, the neon's red spill (0.4), a dim warm line, the bench lamp beyond the columns, a small wall lamp: 6. Moodiest. |
| Golden Bay | The same room, rust-red pendants unlit, a red tin sign, dust drifting over the car. | The low sun through the door (2.2, across the car onto the brick), a warm bounce overhead, a cool sky fill from the window: 3. |

Measured live in Play (Tungsten, 2026-11-09, before and after):
| Field | First try | Now | Why |
|---|---|---|---|
| bakedGlowView | 0.35 | 0 | The shell's painted-on light lit the room flat and took the lamps' pools away. |
| pendant brightness | 1.1 | 1.6 | With the painted light off, 2.2 burned a white car; 1.6 is a warm pool with the paint reading. |
| env.ambient | 44,36,30 | 66,54,44 | At 44 the room went black past the pool (pegboard, shelf gone). |
| colors.brick | (sandstone showing) | 122,70,52 Brick | The bare wall read as dirt. |
| After Hours neon spill | 0.6 | 0.4 | It bathed the wall and a red car in red. |
A white car on Gloss in Tungsten Low reads warm cream with a sheen, no glow (checked live).

**Tungsten brighter (2026-11-09).** The owner picked Tungsten: "ok this one looks good ... but the lighting could use some work, too dark i think". In their screenshot the camera side of a white Kamri read muddy beige and the room went black past the pools. The first cut stays as Tungsten Low, and a brighter pass as Tungsten Bright. Measured live in Play on the turntable, Kamri in factory white and Beacon Red, the paint framing:
| Field | Tungsten Low | Tungsten Bright | Tungsten (main) | Why |
|---|---|---|---|---|
| env.ambient | 66,54,44 | 104,92,80 | 84,74,64 | Low: the room black past the pools. Bright: the whole room reads, but every face of the car gets the same light and a red flank went flat. Main: brick, sign, bench and floor read, the car keeps its shape. |
| pendant brightness | 1.6 | 2.0 | 2.0 | A brighter pool on the roof and turntable; 2.2 burned a white roof in the dark room. |
| shop light (new) | none | 1.0 | 0.6 | Neutral, from over the camera's side: the flank reads white, not beige. At 1.0 (with the panel at 1.0) a white flank burned and red went flat; at 0.45 it barely lifted the flank. |
| the warm panel down the doors | 0.45 | 1.0 | 0.45 | With the shop light on the flank, more panel only flattened it. |
| grade brightness / contrast / saturation | -0.02 / 0.1 / 0.06 | 0.03 / 0.1 / 0.06 | 0 / 0.12 / -0.06 | Red reads red, not neon, under the warm bulbs; the tint is less orange (255,244,230). |
With the main values a factory white Kamri reads white with shading on its roof and flank, and Beacon Red reads red; the pegboard, shelf and sign show (screenshots in the session, 2026-11-09).

The first cut's looks, kept to compare:
| Look | The room | The light |
|---|---|---|
| Studio | A dark detailing studio: black epoxy floor, charcoal walls, a lighter panel behind the turntable with HAJWALA / هجولة lit on it, two tall softboxes either side on the back wall and two on the left, an amber cove line where the walls meet the floor, an amber ring round the turntable, a honeycomb of LED bars over the car, smoked glass to the workshop on the column line. | A broad soft panel down from the honeycomb, two shoulder-height side strips (the long highlight down the doors), a key on the camera side, a cool rim from behind, a warm low fill, a wash down the back wall: 7 lights. |
| Gallery | A white photo studio: a curved cyclorama where the back wall meets the floor (no corner line), pale floor, a white partition, one framed light box overhead. | An overhead soft panel, two side panels, a key, a low fill: 5 lights. Brightest and most even; dark paints and tints read best. |
| Workshop | The workshop as built (lift bay, tools, strips) with the amber ring. | A softbox overhead, a warm key and rim, a side strip, a low fill: 5 lights. The one the owner found too bright and glowy. |

While the view is open every look also swaps in a studio skybox (`skies`, `tools/garage/studio_sky.py`): Roblox's Reflectance shows the Sky, not the room, so indoors a shiny car reflected sunset clouds and red gloss read pink; with the dark box red read deep with softbox streaks down the doors (measured on the turntable through the images' thumbnails, 2026-11-09). A sky is swapped in only once its three images load; a fresh upload is not served until it clears moderation, and until then the paint reflects the world's sky. The car gets a soft shadow on the plate (`GarageInterior.shadow`: seven stacked rounded rectangles, black, 16% each, the footprint plus 18% wide and 10% long), because no light in the view casts one under ShadowMap.

Measured live in Play (2026-11-09, Studio look, the kamri07, before and after):
| Field | First cut | Now | Why |
|---|---|---|---|
| colors.wall / env.ambient | 30,31,34 / 34,36,42 | 46,48,54 / 58,60,68 | A black void: only the lights and ring showed. Now a dark room with walls that read. |
| colors.ring | sodium 255,186,92 | 214,118,36, 20% transparent | Neon glows by its colour; sodium was a hard yellow ring, this reads amber. |
| key brightness | 1 | 0.7 | A factory white car blew out to flat white. |
| honeycomb height | 4.5 m | 5.1 m | At 4.5 it filled the top of the frame and pressed on the car; at 5.5 it left the frame. |
| hanging rods, thin wall LEDs | on | gone | Read as white lines across the car and floating lines on a dark wall; the softboxes replace them. |
| floor reflectance (view) | 0.14 | 0.09 | Softer streaks on the floor. |

| Field | What it does |
|---|---|
| themes[].colors | The look's palette; `ring` and `plate` restyle the shell's turntable ring (to Neon) and plate (to Metal) in every look. Neon parts glow by their colour: darker is a softer glow. |
| themes[].floorReflectView / floorReflect | The look's floor Reflectance with the view open (it shows the studio sky's panels) and closed (someone walking past sees the sunset in it, so near 0). |
| themes[].pendants / shopLights / wallLamp / signs / dust | The cozy looks' dressing: each pendant's shade position and the SpotLight it throws straight down (brightness 0 leaves it an unlit fixture); a twin-tube shop light on chains (centre, length along X) and the SpotLight it throws toward aimM, with shadows: the key on the car's flank; a lamp on an arm lighting the back wall from positionM toward aimM; a tin sign (lit by the room) or neon (glowing, blooming) on the back wall; motes drifting over the car. Lit pendants, shop lights and the wall lamp count toward the view's lights. |
| themes[].bakedGlowView | A factor on the interior's painted-on light (`GarageConfig.bakedGlow`) while the view is open: 0 in the cozy looks, so the room is lit by its lamps and keeps its shadows. |
| themes[].lights | The view's lights: type, positionM, aimM (default the car's middle), brightness, rangeM (the engine caps at 60 studs, 16.8 m), angleDeg, color, sizeM (a SurfaceLight's face). At most 10 (spec): the view suspends the lamp pool and a client holds 12 live lights, one a dune campfire. Counted in Play: 8 live lights in the view with Studio (7 + the campfire), 6 with Gallery and Workshop. **The owner's feel knobs:** Tungsten's `env.ambient` (84,74,64: higher shows more of the room but flattens the car, lower is moodier), its shop light's brightness (0.6: higher lifts the car's flank, too high burns white and flattens red) and its pendant brightness (2.0: the pool on the roof); in the first cut's looks, the key's brightness. |
| themes[].env | While the view is open: `sky` (the studio skybox), `ambient` (Lighting.Ambient: what unlit faces show; lower is moodier), `bloom` (over the world's Glow), `grade` (a ColorCorrection on top of the world's), `dof` (the background softens behind the car; focus follows the camera's distance to the car, the whole car stays sharp within inFocusRadiusM). All put back on leaving (checked in Play: the world sky, bloom 0.85/24/1.1, ambient and the floor's 0.02 back). |
| skies | Image ids per studio sky: one for the four walls, one up, one down (re-run the generator, upload with the MCP's upload_image, put the ids here). |
| order | The cycle; the first is the main look and every unknown choice falls back to it. |

Cost (counted in Play, 2026-11-09): Tungsten 70 parts (65 and the shop light's 5), Studio 190 (about 100 of them the honeycomb's bars), Gallery 21, Workshop none; all client-built, anchored, not colliding, no shadows.

## PaintLooks (how car paint catches the light; side variants)
`src/shared/PaintLooks.luau`, read by `CarCosmetics` (the finishes) and `Sky` (the hour). The owner, 2026-11-08: the cars looked flat, "so the sun has an effect on it". **In Studio, B cycles the looks** (Main, Finishes only, Wet, As before), named on screen; the LocalPlayer attribute `PaintLook` holds the choice; players get Main. Once the owner picks, the rest go.

What was measured that day, in Play, with five red and five white Kamris parked in open sun on the road (z −6200):
| Change | What it did |
|---|---|
| Sunset sky at 17.68 (sun 3.5° up) | Roblox gives a sun that low almost no direct light: a red ball had no lit side, every car one flat colour. Brightness 3.5, OutdoorAmbient a third lower or Atmosphere density 0.05 changed nothing. |
| 17.6 (4.8°) | Shading begins, still mostly flat. |
| 17.5 (6.0°) | A lit side, a shaded side, warm reflections; the road lit; still a sunset sky. |
| Reflectance 0.1 / 0.2 / 0.3 / 0.45 on the paint | 0.2 shows the sky on the boot and the sides away from the sun and reads as paint; 0.45 washes red toward pink. On factory white the coat alone is subtle; on red it is plain. |
| A warm SpotLight from the sun's side on each car | Glowed and lit a patch of road: dropped. |
| Metal | No different from SmoothPlastic on these meshes (as the garage found in 2026-09). |

**The finishes, 2026-11-09.** The first cut laid that 0.2 coat under every finish as a floor. The owner: "the factory finish on the camry looks more like the glossy one ... make sure there is an actual difference between the finishes". Measured with five red (Beacon Red) Kamris on the sand at 17.5, from the sun's side and against it:
| Finish | Under the 0.2 floor | Now (Main) | How it reads now |
|---|---|---|---|
| Factory | SmoothPlastic 0.2 | SmoothPlastic 0.1 (the car's own, at least) | Solid red |
| Gloss | Glass 0.2 | Glass 0.3 | Red with bright sky over the panels |
| Matte | SmoothPlastic 0, 20% darker, 30% less saturated | SmoothPlastic 0, 40% darker, 35% less saturated | Dull brick red (20%/30% read close to factory outdoors) |
| Metallic | Glass 0.2, 25% darker | Glass 0.35, 40% darker | Deep wine with a warm sheen |
| Chrome | Glass 0.2 (its own 0.15 was under the floor) | Glass 0.7, 40% less saturated | Pale tinted silver |

Under the floor, factory looked like gloss and metallic like chrome; now all five read apart, so none was cut. SmoothPlastic's reflectance barely shows outdoors (0.04 and 0.25 looked alike); Glass is what reads as shine. **The garage turntable has its own ladder** (`looks[].garage`), because its lit walls wash Glass toward pink: Glass 0.3 there was a pink car, 0.1 coral. It first kept the CosmeticsConfig ladder, and the owner then found "gloss and factory looks the same" on the Kamri (gloss was Glass 0, a faint sheen over factory). Measured there with the spin held, so every finish was seen from one angle, on Beacon Red:
| Finish (turntable) | Was | Now | How it reads |
|---|---|---|---|
| Factory | SmoothPlastic, own (0) | the same | Deep, flat red |
| Gloss | Glass 0 | Glass 0.04 | Lighter, with a sheen, still red |
| Metallic | Glass 0.05, 25% darker | Glass 0.06, 45% darker | Deep, muted red with a sheen (the old one read like the new gloss) |
| Matte, Chrome | CosmeticsConfig (20%/30% duller; Glass 0.15) | the same | |

A finish therefore looks a little different on the turntable and on the road; outdoors is where it is seen most.

**Chrome on the road keeps the colour (2026-12-17).** The owner sent Beacon Red from the road (salmon pink) beside the garage (red): "why does metalic red look like this in game and like this in the garage ... maybe its just the chrome that looks odd". It was chrome. On the road chrome was Glass 0.7 on a colour 40% less saturated; on the turntable it is CosmeticsConfig's Glass 0.15 with the colour untouched, so the garage showed a red car and the road a pink one. Tried on the kit car's body on the apron at 17.5, seen from the front: 0.7 with the grey, salmon pink; 0.5 on 25% darker, 0.55 on 15% darker and 0.6 on 20% darker, all red with a bright sheen. The road's chrome is now Glass 0.6, 20% darker, full saturation (`LADDER.finish_chrome`; 0.25 over metallic's 0.35, which the spec asks for). Metallic on the road (Glass 0.35, 40% darker) read deep red there and is unchanged. Not seen: the side facing the open sky, where any Glass is palest, and other colours. Wet's chrome (0.8, grey) is as it was.

| Field | What it does |
|---|---|
| looks[].garage | The same on the garage's turntable car (Main, Finishes only and Wet share it; As before has none). Gloss Glass 0.04, metallic Glass 0.06 45% darker; a finish not listed keeps CosmeticsConfig's. Past about 0.05 Glass goes coral there. |
| looks[].finishes | How each finish is painted on the cars in `cars` out in the world, by CosmeticsConfig finish id (material, reflectance, darken, desaturate; a finish with no material keeps the piece's own and reflects at least its own). Main and Finishes only use the ladder above; Wet takes every shiny finish a step wetter (factory 0.2, gloss 0.4, metallic 0.45, chrome 0.8, matte as is), still five apart on red; As before has none (the CosmeticsConfig finish everywhere). More reflectance on Glass = more sky and a paler colour; past about 0.3 red goes pink. |
| looks[].sunClockTime | The hour a SkyConfig option is shown at instead of its own, by option id: Main and Wet show Sunset at 17.5. Night keeps its own (19.25). This moves the sky, the sun and the whole world, not only cars. If the owner keeps it, write 17.5 into SkyConfig's sunset and WorldConfig's goldenHour and drop the field (until then the server builds at 17.68 and each client moves to 17.5 as it starts). |
| cars | The cars the finish ladders are tried on: `kamri07` only, as the owner asked ("for testing and development purposes rn we will work on only the camry"). Add an id to try another; the hour reaches every car. |

## CosmeticsConfig.render (how a garage look is drawn, shared)
`src/shared/CosmeticsConfig.luau`, read by `CarCosmetics` (client) and `CarLamps`. Each car's strip and tip spots are in `src/shared/CarCosmeticMounts.luau` (car frame, metres before scale, like `CarPlateMounts`).
| Field | What it does |
|---|---|
| brakeBrighten | A chosen tail colour's brake lamp is that colour this much brighter in HSV value (0.4): Deep Red tails #8A0508 brake at #C1070B (measured in Play). Smoked brakes dim (#670E11); raise this if braking gets lost. |
| stripThicknessM / stripPixelsPerM / stripDrawStuds | The sun strip's slats (the `decal` category, shown as SUN STRIPS): 4 mm thick, canvas 400 px per metre, not drawn past 250 studs. |
| stripSlats / stripOverlapM / stripGlassGapM | Garage round 3 §3: the strip is 14 flat slats moulded to the windscreen (`CarStripShapes`, written by `tools/cosmetics/strip_shapes.py` from each car's glass mesh). More slats follow a tighter curve at one part and one SurfaceGui each. Joins overlap by at least 2 x 4 mm; the generator widens a join until even the slats' corners overlap that much where the strip bends in the glass's plane (8-10 mm on most cars, 9 mm at the hatch, 11 mm at the pickup's outer joins, recomputed from `CarStripShapes` after the fix-round smoothing; raise it if a seam shows). The strip's two outer ends are not widened. The slats stand 6 mm off the nearest point of the glass under them (outside on opaque glass, behind it on see-through glass). Rerun the script after changing any of the three. Cost: 14 parts and 14 SurfaceGuis per strip car (99 instances); 8 strip cars in view (112 SurfaceGuis) measured the same frame time as none in Studio (16.7 ms mean at the 60 fps cap, 2026-09-28). |
| tipStyles | Garage round 3 §1: each exhaust item's `tipStyle` names one. `mesh` is its generated piece (`tools/cosmetics/exhaust_tips.py`, in `src/shared/CosmeticMeshes/ExhaustTips`): one mesh per style, so one EditableMesh (fix round 1: at most 4 in all; a client holds 8). rolled (single, twin), quad (`QuadPair`: a whole pair on its Y inlet, `pair = true`, so a quad has two pipes; the pieces, their pipes and the cylinder fallback's pipes all follow `pair` through `CarCosmeticMounts.pieceFrames`, final review), slash (titanium, `baked`: the mesh carries its heat colours) and oval (`tileAspect` 1.56, the panel tile). `meshAssetId`: the same mesh uploaded from `tools/cosmetics/out`; set, the style costs no EditableMesh (upload steps in `tools/cosmetics/README.md`). All four are uploaded (2026-09-29), so tips no longer use EditableMeshes; the generated pieces stay as the fallback if an asset fails to load. `textureAssetId`: the slash's heat colours as an image on its uploaded mesh (the importer drops vertex colours). `uploadedTipTurnDeg` 180: the importer turns an OBJ half round about Y; uploaded tips are turned back. The shapes (lengths, radii, lip, bore depth, slash angle, heat colours) are constants at the top of the generator, each with its why. |
| bakedTipColor / tipBoreColor / tipMeshReserve | The part colour of a baked mesh (#EEEDEA, near white so the heat colours show at their own value). Each tip's bore is a flat dark disc Part 1.6 cm in (a sphere SpecialMesh 1 cm deep, so it goes oval in the oval) in tipBoreColor #060607 SmoothPlastic; #141416 read brown-grey under the sunset. tipMeshReserve: a style takes an EditableMesh only if enough stay free after it for the largest generated car body, so car bodies come first; otherwise cylinder tips. CarCosmetics derives that from the catalog (the most distinct generated mesh pieces any car has) and uses it or `tipMeshReserve` (4, now only a floor), whichever is more. Measured in Play 2026-09-29 on the working-copy catalog (final review M1): kamri 5, krownvik 4, lekzas, batrol, krownvikfleet 1 each, the other five cars (kamri07, the default, among them) none; so the reserve is 5: with no generated car in view 3 tip styles can be meshes, with a kamri none. A short probe is remembered until a tip template frees a slot, so a client at the cap probes (and logs the engine's "Failed to create empty EditableMesh") once, not per look change. A style's mesh is freed when no car on the client wears it (measured: 5 free with a tip on, 6 with stock, on a client holding two generated bodies). |
| tipRadiusM / quadPairGapM / boreColor | 0.09 m: the round tips' outer radius (the generator builds Rolled, QuadPair and Slash at it, CosmeticsConfig.spec); quad tips are two pairs 0.2 m apart centre to centre (QuadPair is built for it). boreColor is the factory pipe's flush bore, and the cylinder fallback's. Before the car's scale (1.2 on every car now). |
| pipeRunFromM | 0.16 m: every tip's pipe ends forward `tips.pipeLengthM` ahead of a point this far in from the mouth (round 2's tip length, which each car's pipeLengthM was measured from), so the pipes still end hidden where they did. They now start inside the tip's inlet collar (20.5 cm in on Rolled, 23.5 on Slash, 21.5 on Oval, 33 on QuadPair's Y inlet). |
| pipeRadiusM / pipeOverlapM / pipeColor | The pipe each tip (or quad pair) sits on (0.04 m radius, dark metal), from 3 cm inside the inlet collar (0.046 m radius, spec-checked) forward to the end above, into the body or the car's own muffler, so no tip floats. |
| factoryPipeRadiusM / factoryBoreRadiusM / factoryPipeColor | The plain pipe built where a body has no pipe of its own (kamri): 0.032 m radius, 0.022 m bore, running forward the stock outlet's own `pipeLengthM` (kamri 0.35; defaults to the tips' run). It goes when tips go on. |
| pipeBendRadiusM / pipeBendMaxDeg / pipeBendSegments / pipeEndBuryM | Garage round 3 §2: every pipe (tips' and factory) runs straight to where round 2 ended it, then bends up into the body (`CarCosmeticMounts.pipeRoute`). Plain Parts, not an EditableMesh (a client holds 8): a cylinder per chord of the bend, a ball the pipe's size at each joint. 0.1 m centreline radius (2.5 pipe radii); a small rise bends only as far as it needs (a 4 cm rise: 73°, 3 chords), a large one bends the full 90° and runs straight up (kruzer80: 22 cm); a riser shorter than about a chord (5 cm) is folded into a lengthened last chord instead (fix round 1: the batrol's 1 cm riser depended on float rounding). 3 segments per 90° (30° chords, round from rear 3/4 and the side); up for a smoother bend up close, at 2 parts per segment per pipe. The end's whole rim sits pipeEndBuryM (2 cm) above the car's `riseM`, inside the body. Spec: the end at least riseM up, rim buried, the pipe's true top (a joint ball's r, a slanted end's r·cos) below the boot line, clear of the rear tyre (behind it, or inboard of its inner face from the catalog's `wheelWidthM`), for the mesh tips and the cylinder fallback alike. Thin margins: the batrol's bend clears the tyre lengthwise by 2 mm, the kruzer80's pipe is 2 mm inboard of its tyre's inner face, so raising `pipeBendRadiusM` or those cars' spread fails the spec. |
| pipeAxisRunM | A turned tip's pipe (the krownvik and fleet quad pairs, 10°) leaves along the tip's own axis for 5 cm past the inlet, then turns straight forward at a ball joint. |
| hangerBackM / hangerWidthM / hangerThickM / hangerColor / hangerMaxM | One dark rubber strap per pipe (#161617, Rubber), 8 cm behind the bend, 3 cm wide and 1.4 cm thick, from the pipe's centre up to riseM + pipeEndBuryM (into the body; its height is the one measured at the run's end). None where it would be taller than hangerMaxM (0.12 m): the kruzer80's would be a 32 cm strap (fix round 1). A detail for low views; lower hangerWidthM to make it quieter. |
| CarCosmeticMounts windscreen | The strip generator's inputs: `piece` (the glass piece, or a shell car's shell), `side` (inside behind see-through SmoothPlastic glass; outside on opaque glass, and on Glass-material glass, the Batrol's and Krown Vik's, where a SurfaceGui behind it does not draw), `heightM` (0.12), `topGapM` (how far under the glass's top edge the strip starts, down the glass: kamri07 0.1 so it clears the dark band under its roof edge), `ends` (`mesh`: to the glass's outline at the pillars, less `endInsetM` (Krown Vik 1.5 cm, Batrol 5.5 cm: their glass runs under the pillar trim; the Batrol's uninset strip, 1.40 m, stopped about 1 cm short of the pillar head-on but poked about 2-3 cm over the far A-pillar from the garage's front 3/4, where its flat end slat stands off the wrapping glass: a 2 cm inset still touched the pillar there, 5.5 cm clears it, measured 2026-09-29); `spot`: a shell whose screen is painted into its texture, `posM` picks the screen and `widthM` sets the ends by eye: pickup 1.25, cruiser 1.26). Rerun `tools/cosmetics/strip_shapes.py` after any change. |
| CarCosmeticMounts exhaust | One shape on every car (garage round 2 §1): `stock` (the car's own pipe mouths: posM at the mouth's centre, optional `dir` the way the pipe points, `factory = true` where we build the pipe), `tips` (posM: between a twin pair at the tips' mouth; spreadM: twin tips at ±spreadM/2, a single on stock[1]'s side, quad as two pairs; pipeLengthM: the pipe run forward) and `bumperZ` (the body's rear face just above the tips), plus optional `quadOuterBumperZ` (that face over a quad's outer two tips where the bumper curves forward; krownvik and fleet: the quad pair turns about 10° about Y so its outer mouth moves with it, `quadPairFrames`, the outlets following the tips' axis) and optional `quadSpreadM` (quad pair centres at ±quadSpreadM/2, where a one-pipe car's own pipe would sit in a pair's gap; batrol, kruzer80). Every tip mouth sits 2-5 cm past the face above it (3 cm on every car but the lekzas, 4.5), and over the car's own pipes where it can (a quad on a one-pipe car: a tip, not a gap, spec-checked). `CarCosmeticMounts.spec` holds every car to it. Garage round 3 §2 adds `riseM` (how far above the tips' pipe centre the body sits where the run ends; the pipe bends up that far plus `pipeEndBuryM`) and a factory outlet's own `riseM`; where the run already ends inside the body it is a nominal 0.04 (spec: > 0 on every car and factory outlet). |
| ExhaustOutlet attachments | `CarCosmetics.outlets(model)`: one Attachment per mouth of the exhaust fitted, at the mouth's centre, its LookVector (the attachment's -Z) out of the pipe. Stock: one per stock outlet. With tips: only the tips (they replace the whole exhaust); an own pipe left showing beside them (the other pipe of a twin under a single tip) gets no outlet. The flame contract; switching the exhaust item rebuilds them. |

**Exhaust spots, measured 2026-09-28** (near-orthographic captures from behind, the side and below, calibrated at ~700 px/m; car metres before scale):

| Car | Stock mouth(s) (x, y, z) and what they are | Tips y / mouth z / spread | bumperZ | Parts: stock / single / twin / quad |
|---|---|---|---|---|
| kamri | factory pipe (-0.55, 0.33, 2.47): no pipe on the generated body | 0.30 / 2.48 / 1.1 | 2.45 | 3 / 4 / 7 / 9 |
| krownvik | twin in Underbody (±0.715, 0.265, 2.655), 8° down | 0.265 / 2.78 / 1.43 (quad outer two at 2.745) | 2.75 (2.715 over the quad's outer tips) | 1 / 4 / 7 / 9 |
| krownvikfleet | twin in Underbody_6 (±0.715, 0.265, 2.665), 8° down | 0.265 / 2.79 / 1.43 (quad outer two at 2.755) | 2.76 (2.725 over the quad's outer tips) | 1 / 4 / 7 / 9 |
| lekzas | chrome tips Chrome_2 (±0.553, 0.325, 2.52), slightly down | 0.24 / 2.635 / 1.106 (fix round 1, from 0.30 / 2.62: the bumper underside sweeps down over the tips, 0.39 m at the mouth to 0.32 m 15 cm in) | 2.59 | 1 / 4 / 7 / 9 |
| kamri07 | slash-cut tips P50 off mufflers P31 (±0.565, 0.337, 2.31) | 0.31 / 2.43 / 1.13 | 2.40 | 1 / 4 / 7 / 9 |
| batrol | single in Trim (-0.666, 0.485, 2.395), 29° out to the left | 0.44 / 2.52 / 1.332 (quad pairs at ±0.566, `quadSpreadM` 1.132, so a tip covers its pipe) | 2.49 | 1 / 4 / 7 / 9 |
| kruzer80 | single in Chrome_13 (0.60, 0.643, 2.41), a little out and 8° down | 0.62 / 2.47 / 1.2 (quad pairs at ±0.5, `quadSpreadM` 1.0: its pipe showed beside the right pair) | 2.44 | 1 / 4 / 7 / 9 |

Parts per car are the `LookExhaust` folder: 1 invisible outlet holder, plus per tip a mesh (a quad: one per pair) and a bore disc, and per pipe the routed pipe (garage round 3 §2): a straight, 3 bend chords, 3 ball joints and a hanger (8 Parts; the kruzer80's is 9, a riser and its ball but no hanger; +2 for the leg of a turned quad pair on the krownvik and fleet), or per factory pipe its routed pipe and bore. All massless, non-colliding, unqueryable, unshadowed, welded. The Parts column in the spots table above is Task 1's (garage round 3, before routed pipes); the per-look table below has today's counts. Outlets per item: stock 1-2 (one per stock outlet); with tips, exactly the tip count (1, 2 or 4) on every car.

**Tips per look (garage round 3 §1, fix round 1, measured in Play 2026-09-28 on kamri07, lekzas, batrol, kruzer80, hatch):**

| Item | Style | Visible parts (+ holder) | Mesh triangles (plus disc and pipe Parts) | EditableMeshes on the client (once, shared by every car wearing it) |
|---|---|---|---|---|
| Single Chrome Tip | rolled | 3 (tip, bore disc, pipe) | 1,312 | 1 (Rolled) |
| Twin Chrome Tips | rolled | 6 | 2,624 | 1 |
| Quad Tips | quad | 8 (2 pairs, 4 discs, 2 pipes) | 3,968 (2 x 1,984 per pair) | 1 (QuadPair) |
| Burnt Titanium Twin | slash | 6 | 2,744 | 1 (Slash) |
| Big Oval Tip | oval | 3 | 1,394 | 1 (Oval) |

**Parts per look with routed pipes (garage round 3 §2, counted in Studio 2026-09-28, the LookExhaust folder with its holder; outlets unchanged):**

| Car | Stock | Single | Twin | Quad | Titanium | Oval |
|---|---|---|---|---|---|---|
| kamri (factory pipe) | 10 (was 3) | 11 (was 4) | 21 (was 7) | 23 (was 9) | 21 (was 7) | 11 (was 4) |
| lekzas, kamri07 | 1 | 11 | 21 | 23 | 21 | 11 |
| krownvik, krownvikfleet (turned quad pairs) | 1 | 11 | 21 | 27 | 21 | 11 |
| batrol (fix round 1: no riser) | 1 | 11 | 21 | 23 | 21 | 11 |
| kruzer80 (a riser, no hanger) | 1 | 12 | 23 | 25 | 23 | 12 |

The cylinder fallback routes its pipes the same way, one per tip and one per quad pair between the pair's two cylinders (fix round 1; it was four pipes at the tips' own x, which ran the pickup's outer two through its rear tyres): a fallback quad is 25 parts, 29 on the krownvik and fleet, 27 on the kruzer80. The pipe Parts are cylinders, balls and a block.

**riseM per car** (raycasts up through precise-collision copies of the body pieces, then checked by eye from under the car; the why for each is in `CarCosmeticMounts`): kamri 0.04 (inside the body; factory 0.04), krownvik and fleet 0.04 (into their own pipes and mufflers), lekzas 0.03 (underbody 2.7 cm up, under its own chrome pipes), kamri07 0.04 (into its own mufflers), batrol 0.09 (underbody 9.2 cm up), kruzer80 0.30 (floor 30.5 cm up: a full bend and a 22 cm riser, its end 8 mm under the spec's boot line).

All five on one client take 4 EditableMeshes; each is freed when no car wears it, and none is taken unless the body reserve (5 today, see tipMeshReserve) stays free, so a tip never displaces a car body. A look change that leaves the exhaust item as it is (paint, rims, lights, strips) no longer rebuilds the tips; a change of tip style takes the new template before letting go of the old (final review I1). Where no mesh can be had the tips are cylinders (same outlets). Final pass (2026-09-29): generated body pieces keep their EditableMesh for the whole session (`MeshData.template`), so once a client has shown a Krown Vik (4) and a Batrol (1), 3 slots stay free and every tip style is cylinders on that client until it rejoins. Uploading the four tips (`meshAssetId`) removed this (2026-09-29): with all four uploaded, a Krown Vik shows mesh quad, oval, single and titanium tips, measured in Play. The reserve and cylinder fallback now only matter if an asset fails to load. Parts per car in the table above count the quad as 9 (was 13).

**Finishes** (the FINISH items; retuned 2026-09-28 in the lit bay). Under ShadowMap the view's lights give no specular highlight, and Metal and Foil ignore Reflectance on these meshes. A red Lekzas at Metal with Reflectance 0.08, and again at 0.35, was the same flat red as SmoothPlastic. EnvironmentSpecularScale and EnvironmentDiffuseScale changed nothing indoors. Glass is the one material that picks up the view's lights, as a sheen. So the ladder is:

| Finish | Material and reflectance | Colour treatment | How it reads in the bay |
|---|---|---|---|
| factory | the car's own | none | flat |
| matte | SmoothPlastic | `darken` 0.2, `desaturate` 0.3 | dull, clearly flatter than factory (the old 8% darken could not be told from factory on red) |
| gloss | Glass, 0 | none | the colour, with a lit sheen on the bonnet, roof and flanks; gloss black reads as real gloss black |
| metallic | Glass, 0.05 | `darken` 0.25 | sheen over the whole panel: navy turns slate-silver, red turns a lighter pinkish red |
| pearl | Glass, 0.08 | none face-on; shifts with the viewing angle (below) | not yet looked at in the bay |

**Pearl in place of Chrome (2026-12-18).** The owner: "remove the 'chrome' paint finish and only keep that tied to colors like gold etc. instead can u create some sort of pearlescent paint finish like we see on many cars". Chrome (Glass 0.15; Glass 0.6 on the Kamri outdoors) is gone as a finish; the mirror look stays on the rims. Pearl has its price (50,000) and its place in the case (legendary).

Roblox has no clear-coat or iridescent material (SurfaceAppearance and the Material enum read that day), so pearl is built from three things (`Shared.Pearl`, client `PearlPaint`):

- **The whole body is one colour** that moves toward a second hue as the car turns: side-on or from above it carries `floor` (35%) of the second colour, seen along its length all of it. `CarCosmetics` marks every painted piece with the body's middle and the car's length, so all pieces take the same colour.
- **Nothing is laid over the paint.** A ForceField shell over each piece was tried for an edge sheen and removed the same day: the engine draws ForceField as a thin edge glow at low graphics quality and as a solid bright coat at high. My captures (quality Automatic) showed the glow; the owner's screen showed Midnight Purple pale pink ("my variations look nothing like ur screenshots"), reproduced by forcing `settings().Rendering.QualityLevel` to Level21. At transparency 0.88 it was still an even lilac wash, not an edge.
- **A paint material of our own** (later the same day; the owner of the colour shift alone: "there is nothing perlecent about them at all even remotely right now thry just look like regular purple in the day/night scenery"). The MaterialVariant `HajwalaPearl` on Metal (`default.project.json`; `render.pearl.material`, `variant`): mirror-smooth metal (metalness 1, roughness 0.08) with no pattern. `CarCosmetics` puts it on every pearl-painted piece whatever the look's finish ladder says, and clears `MaterialVariant` for every other finish. Its flat maps come from `tools/pearl_maps.py`.
  - **`minValue` (0.5)**: metal has no colour of its own in the shade, so a paint darker than this is brightened toward it by as much as it has colour (`Pearl.lift`: half saturation or more goes all the way, black barely moves). Up = dark paints paler under Pearl.
- **The light moves the colour** (`sunShift` 0.1, `Pearl.glance`). The whole body's hue turns 36 degrees one way looking into the sun and as far the other way with the sun behind the camera; nothing at night. The chase camera always sees the car along its length, so on the road the viewing angle alone never changed anything: this is what changes as the car turns. Up = a louder change. Measured in Play at top graphics quality from the game's chase camera, Midnight Purple: #4F3A90 (blue-violet) driving into the sun, #7C3A90 with the sun to the side, #903A75 (magenta) driving away from it.
- **Around the curves: a shell of our own** (`wrap` 0.4, `viewCurve` 1, `sunPush` 0.3, `greySat` 0.35, `rampSteps` 96; client `PearlShell`, `Shared.PearlShells`, `Pearl.ramp` / `Pearl.tone`). The owner, 2026-12-18, with four photos of colour-shift cars: "better but the perleceent effect is sitll not threre, it shoudl work around the curves of the car". Roblox shades one colour per part and no material turns its hue with the angle, so the whole-body shift above could never do this. What it does draw is a colour per point of a mesh of our own: a car listed in `PearlShells` has its painted pieces as one generated mesh (`tools/carbody/pearlshell.py`; the Kamri's 16 pieces, 39,827 store triangles, as 12,000 triangles and 7,712 points), laid over the body with the pieces under it hidden on this client, and every point takes a colour off a ramp by its own angle: the paint where the surface faces the eye, `wrap` of the colour wheel further where it lies edge-on, and `sunPush` further again where it faces the sun. Midnight Purple runs purple, magenta, red, orange. One mesh, so nothing steps at a panel gap.
  - **The knobs:** `wrap` up = more colours on the car at once (negative turns the other way round the wheel: the Ice variation is -0.3, toward blue); `viewCurve` over 1 keeps more of the car the paint's own colour, under 1 starts the travel sooner; `sunPush` up = the lit side differs more. Tried on Midnight Purple in the garage: 1.5 / 0.45 went yellow-green on surfaces seen edge-on, past the photos' orange; 1.5 / 0.35 was nearly all purple.
  - **Cost, measured in Play at top quality:** 16.66 ms a frame with the car still, 16.81 ms with the colours redrawn every frame (the sun moved each frame). A write of 1,900 colours to a 12,000-triangle mesh took 0.22 ms. The points are redrawn a quarter a frame, the quarters in turn, and only while the eye, the sun or the paint has moved.
  - **Limits:** it holds one of the client's 8 EditableMesh slots while any pearl Kamri is in the world, and needs the Mesh APIs setting in a published game; with neither, the pieces keep the whole-body shift. One mesh carries one set of colours, worked out for the pearl car the camera looks at, so a second pearl Kamri in view wears the first one's colours. A car with no entry in `PearlShells` (every car but the Kamri so far) keeps the whole-body shift.
  - **To add a car:** spawn it with Pearl on, list its tagged pieces (name, MeshSize, Size, CFrame relative to the first) in `assets/cars/<car>/pearl_pieces.json`, run the tool (it reads the meshes out of Studio's cache, so nothing is uploaded; about 4 minutes), add the entry.
- **Not metal any more, and two looks left** (2026-12-18, the owner once it worked round the curves: "a bit too shiney also narrow to either 1/2 for this", then "maybe too metallic is what i meant"). `HajwalaPearl` has no MetalnessMap now (`default.project.json`), so the paint is glossy but not a mirror: the white glare on the tail is gone and the colours read as paint. A mirror darkens the colour it carries, so `minValue` came down with it, 0.5 to 0.4 (at 0.5 Midnight Purple without the metal read hot pink). The PEARL button steps through Flip and Soft; Ice and Chameleon are deleted. A third, **Mid**, was added the same day (the owner: "another variant which's color is somewhere between the 2"): every number halfway between Flip's and Soft's (`wrap` 0.29 against 0.4 and 0.18), third on the button. **The knobs:** `minValue` down = dark paints stay darker; the gloss itself is the roughness map (20 of 255), which needs a new image uploaded to change.
- **Pearl Oud, a paint with pearl colours of its own** (2026-12-19; the owner, with five photos of candy maroon cars: "make a pearl red/maroon/oud that we have (whichever would work best)", and two of a red-orange one: "maybe a different red /orange pearl color as well"). Oud worn with the Pearl finish takes its own colours instead of the paint turned round the wheel (`render.pearlPaints.paint_oud`, `Pearl.paintLook`). This is the first of the pearl colours planned to replace the finish; the finish itself is unchanged. A look lists `stops`, its colours from darkest (the body turned away) to brightest (facing the sun), and where a point sits on them: `start + travel * away^viewCurve + sunPush * lit` (`Pearl.tone`; the main pearl is `start` 0, `travel` 1, as before). Two looks, N or the PEARL button cycles them while Oud is worn (attribute `PearlLook_paint_oud`):
  - **Wine** (first): #1C0309, #4E0A1C, #7E1230, #B81A40, #E23660; `start` 0.42, `viewCurve` 1.2, `sunPush` 0.45. The first cut (#7A0F22 in the middle, `start` 0.5, `viewCurve` 1.5) read as plain red at sunset in Play (#6E0107 to #8D161A on screen), so the colours lean to purple and the middle is lower.
  - **Ember**: #140405 to #F06A1E; `start` 0.45, `sunPush` 0.55. Maroon in the shade, orange-red where the sun is on it.
  - **The knobs:** `start` up = a brighter car everywhere; `sunPush` up = more of the bright end on the sun side; `viewCurve` down = the dark spreads in from the edges. Cars without a shell take the same colours for the whole body, lit only as far as the sun is behind the eye.
- **Pearl became paints; the Pearl finish is gone** (2026-12-19, the owner: "for the colors, pearl red, perl purple that we have made - sepperate them from the 'base" colors maybe and make them their own paint that works sepperately and can have the other finishes be applied to them ... remove pearl as a general finish"). Three paints marked `pearl` (`CosmeticsConfig.items`, 30,000 each, rare, store drops, legendary in the case in the finish's place): **Pearl Purple** (#2A1846, the old Midnight Purple under Pearl; its look is **Mid**, picked 2026-12-19: "for purple go with 3/3", so Flip and Soft are gone and its numbers are hueShift 0.06, lighten 0.12, desaturate 0.075, sheenMix 0.09, sunShift 0.075, wrap 0.29), **Pearl Red** (Wine, above) and **Pearl Ember** (Ember, above). Their numbers are `render.pearlPaints`; `pearlLooks` and Oud's pearl looks are gone, Oud is a plain colour again. Any finish goes on them: Factory and Gloss wear the pearl coat (`render.pearl.coat`: `HajwalaPearl`), Matte and Metallic their own material over the pearl colours (seen in Play: Pearl Red under Matte is satin, still dark at the edges and crimson where lit). The PEARL button shows only on a pearl paint with more than one look (none since Mid was picked). **Every store car works around its curves** (2026-12-19, the owner: "apply purple and ember to all other cas as well"): each has a shell (`Shared.PearlShells`, meshes `CarMeshes/<Car>Pearl`, 4,576 to 12,000 triangles, built by `tools/carbody/pearlshell.py` from `assets/cars/<car>/pearl_pieces.json`); only the old Kamri (`kamri`, no painted pieces) keeps the whole-body shift. A client builds one model's shell at a time (EditableMesh slots), on the car most in view; another model takes over once it has been the one in view for `SWITCH_HOLD` (1.5 s, client `PearlShell`; measured 1.8 to 1.9 s from turning the camera to the shell showing, on all ten). Other cars in view meanwhile wear the whole-body shift. The tool now tells mirrored left and right panels apart by which way they face (the Kruzer 80's right rear quarter had taken the left mesh and showed the door's inside), but only where two sizes tie exactly: with a looser margin its door frames took their mirror images and drew body-coloured bars across the windows (the owner's screenshot, 2026-12-19). Checked after: all eleven cars in Pearl Ember, both flanks, against the same car in plain paint. Matte's and Metallic's darkening applies to Pearl Purple (its colours come from the paint) but not to Red and Ember (their colours are their own stops).
  - **Its limit:** the body is still one colour at any moment. A colour that shades across one surface by angle would need per-vertex colours (EditableMesh), and the store cars' meshes are not ours: `CreateEditableMeshAsync` on three body pieces failed with "no permission to load asset" (2026-12-18).
- **Tried the same day at top quality and dropped:**
  - a mother-of-pearl colour map on the material (cyan, violet, pink, gold; 12 studs a tile; commit 771c2ae): each piece is mapped from its own middle, so the hues stepped at every panel edge, and they never moved (the owner: "its not the whole car continuous, its panel by panel... it is not dynamic to lighting whatsoever - static again... it should change in the light");
  - a flake normal map with a faint hue per flake (sandy up close; from the camera a flat matte at 3 studs a tile, a rough hide at 12);
  - coats over the paint: clear tinted SmoothPlastic or Metal, and mirror metal in teal (0.6 transparency) and pink (0.7): a transparent part blends evenly, so the car is simply a mix of the two colours;
  - mirror metal alone: reflections take the paint's tint, so it is one colour with a sheen;
  - three coloured lights riding with the car: a wash over the car and the road, not glints.

The first cut shifted each panel by its own angle and read as flat patches; the owner: "polish it big time and make sure it applies to car body as a whole and not just individual panels". The marks are a tag and attributes in the piece's own space, so the kit car's copies pearl too. A car in a ViewportFrame stays the paint's own colour.

Measured in Play on the Kamri in Midnight Purple (#2A1846): all 17 painted pieces the same colour on the kit car's copy, 34 shells (17 on our car, 17 on the copy); from the chase camera the body was #472458 (plum) with `floor` still 0; switching to Gloss left 0 marks and 0 shells.

**Side-on was plain paint at first** (`floor` 0). The garage looks at the car from its side (measured facing 0.999), so there Pearl looked like plain paint and N changed nothing to see; the owner: "no does not cycle?". With `floor` 0.35, pressing N in the garage gave four different bodies on Midnight Purple, the car side-on: Chameleon #3B1C3C there; the other three were read while the garage camera was still moving in (Flip #5C2D65, Soft #52396B, Ice #4A4C82), so their side-on colours are not recorded.

**Four variations to choose from** (`render.pearlLooks`; the **PEARL button** at the top, left of the cash, steps through them on the road and in the garage whenever a pearl car is about (client `PearlChip`; the owner: "make a physical button for it"); in Studio **N** does the same, or set the LocalPlayer attribute `PearlLook`). Captures of all four, road and garage: `docs/superpowers/artifacts/pearl-variations/`. The same car and camera:

| Look | What it is | Body from the chase camera | Sheen |
|---|---|---|---|
| `main` Flip | indigo to plum, a clear two-tone | #472458 | #F7B6FF at 0.4 |
| `soft` Soft | barely shifts, the sheen does the work | #3F2A59 | #E7CFFF at 0.3 |
| `ice` Ice | shifts the cold way, frosty | #3C3668 | #D5D9FF at 0.3 |
| `chameleon` Chameleon | a quarter of the colour wheel, loud | #471F36 | #FD9CA8 at 0.45 |

Once one is picked its numbers go into `render.pearl` and the others go.

| Field (`CosmeticsConfig.render.pearl`) | What it does | Which way to move it |
|---|---|---|
| `hueShift` (0.09) | How far round the colour wheel the second colour sits; 0.09 is about 32 degrees. Negative shifts the other way | Up = a louder flip; 0 = no hue change |
| `lighten` (0.14), `desaturate` (0.05) | The second colour is this far toward full brightness, and this much less saturated | Down if dark paints turn pale end-on (0.25 and 0.15 made Midnight Purple mauve) |
| `sheen` (#D6E4FF), `sheenMix` (0.06) | A pale blue-white mixed into the second colour, so white, black and grey pearl too | Up = icier |
| `curve` (1.2) | Over 1 keeps the paint's colour until the car is well turned | |
| `floor` (0.35) | The share of the second colour the body carries even side-on | Up = more pearl in the garage, less change as the car turns; 0 = plain paint side-on |
| `steps` (64), `interval` (0.05 s) | How finely and how often the body's colour is redrawn | |
| `finish_pearl.reflectance` (0.08; `PaintLooks` 0.4 on the Kamri outdoors, 0.5 in the Wet look) | The coat's shine | |

- **Rims:** chrome is Glass 0.15 (#B8BCC2) and gold is Glass 0.05 (#B8892E). Gold reads as bright gold with a sheen; chrome reads near white.
- **Round 2 additions** (2026-09-28, lit bay, kamri07 / lekzas / kruzer80 / krownvik / batrol / fleet): Candy Red rims (Glass 0, #A3161C) read as bright gloss red; Champagne (Glass 0.05, #C4AE84) as cream gold. The bay lifts and warms every paint, so the new paints were picked on the car, not the swatch: Najd Clay #6B4636 renders terracotta (#9A4B30 rendered as a second Sodium Orange), Oasis Teal #1E6B68 a bright teal, Gulf Blue #7A9BB5 a pale blue (it replaced a saffron that rendered as a second Sodium), Wadi Olive #474E36 a military olive (#5C5A3C read mustard beside Dune Gold). Sun strips: Natl (نطل, green on black) and White Strip (HAJWALA, black on white; the most readable strip from the view).
- **The knobs:** each finish item's `material`, `reflectance`, `darken` and `desaturate`. Glass reflectance is very steep: 0.04 already washes a colour.
- **Not reachable under ShadowMap:** a mirror chrome. Red chrome reads salmon.

Paint and finish only show on cars with `paint = true` body pieces; on a car with none `CarCosmetics.paintable(carId)` is false and the garage panel greys paint and finish out. Every car has them today (the single-shell Pickup and Cruiser that had none were removed 2026-11-08).
Likewise a car with no windscreen or exhaust spot in `CarCosmeticMounts` would get its SUN STRIPS or EXHAUST items greyed out (`CarCosmetics.hasSpot(carId, "windscreen" | "exhaust")`); every catalog car has both today, and `CarCosmeticMounts.spec` fails if a new car ships without them.

**Window tint** (garage round 2 §4, 2026-09-28; the TINT items, a third row under PAINT). Each car lists its glass pieces in `CarCosmeticMounts` `windows`: `side` (door, quarter and rear windows), `screen` (the windscreen alone) and `whole` (one piece that is the windscreen and other windows together: the lekzas, batrol and kamri all-round glass, and the krownvik's windscreen-roof-rear piece). A film puts every listed piece on SmoothPlastic in its `glassColor`, at `glassTransparency` for side, `screenTransparency` for screen and halfway between for whole. Factory puts each piece's colour, material and transparency back exactly (checked on all ten cars: no body part differs after a full look and back to stock).

| Film | side | screen | whole | Read in the lit bay |
|---|---|---|---|---|
| Light | 0.5 | 0.7 | 0.6 | clear, cabin plainly visible; lighter than the kamri07's factory doors (0.2) |
| Dark | 0.3 | 0.62 | 0.46 | smoked sides, cabin still visible through the windscreen |
| Limo | 0.12 | 0.55 | 0.335 | near-black sides with a little depth; windscreen still shows the dash and the strip |

- SmoothPlastic whatever the factory glass was: the krownvik's glass is white Glass at 0.3 and reads clear, and a dark colour on Glass at the same transparency went pitch black, strip and all.
- Absolute, not relative to factory: a film limited to "never clearer than factory" did nothing at all on the kamri07, whose doors are already 0.2.
- The strip stays readable under every film (inside strips on the lekzas, krownvik and fleet were checked at Limo; the lekzas's all-round glass was also checked at 0.2).
- A car with no `windows` would have TINT greyed out with "This car's windows can't be tinted yet"; every car has them, and `CarCosmeticMounts.spec` fails if a car ships without windows, or lists a piece its body does not have.
- **Rollout (owner's call):** `tint` is a new look slot. Economy now carries any stored slot it does not know across a save, so every slot after tint is safe on an older server, but servers already deployed without that carry drop tint on a known car when they save. Ship tint as a single-version rollout (no old servers alongside new ones), or accept that a tint chosen during the overlap can be lost.
- **The knobs:** each film's `glassTransparency` / `screenTransparency` / `glassColor`. Keep `screenTransparency` at 0.5 or more (the spec checks it and that it is above the side value), so windscreens stay legal-looking.

## cityscape
| Field | What it does |
|---|---|
| seed | Fixed, so every server draws the same city. |
| band | The backdrop skyline: a band along one side of the road (side +1 is the right, away from the sun) from fromAlongM to toAlongM (metres from the start line; negative is behind it), full density at densestAlongM easing to thinFraction at the ends. Each row is { nearM, farM (from the centreline), count (slots along the band), size and height ranges, towerChance }: two rows of low blocks at 1.3 to 1.5 and 1.55 to 2.3 km (towers are placed by hand under landmarks since 2026-12-25; a towerChance over 0 brings random ones back). `count` is the knob for a thinner or fuller city. Widen it with fromAlongM/toAlongM; move it with densestAlongM; bring it in with nearM, but past 2.5 km the haze takes it. |
| downtown | Olaya, the middling office towers between the landmarks: centred alongM from the start line, spread evenly over spreadM either way, between nearM and farM. Anything inside the city grid or within landmarks.clearM of a landmark is skipped. |
| landmarks | Riyadh's own towers. `towers` is the list, one row each: `kind` (which builder in client `Riyadh/Towers`), alongM, lateralM, heightM, widthM, depthM, turnDeg; `clearM` keeps the plain blocks off them; `palette` is every colour they wear, skins and lights. Move, resize or delete a row freely; a new shape needs a builder. |
| quarters | The low city at the towers' feet: blocks of houses widthM by depthM, an ordinary tall house heightM, in `rows` at lateralM from the road. `shapes` is how many different blocks are cut (the rest are copies), jitterM / turnDeg shake them out of line, `thinning` under 1 keeps them fuller toward the ends than the band. The near dunes hide the first 20 m or so. |
| HajwalaTower (default.project.json) | The towers' skin. `StudsPerTile` 150: lower makes the floors finer, and at 44 they vanished from the road. |
| lights | alwaysOn keeps the city lit at every hour; dayExtraTransparency pulls every light back in daylight (0 now: solid Neon is what survives the haze). ledStrip* are the vertical LED strips up tower corners, ledPalette the weighted colours they and the rings and spires come in (gold and cool white mostly, some magenta, cyan, green), ring* the lit rings round towers at random floors, roofEdge* the lit line along block roofs, spire* the lit needle on some towers. |
| tierChance / crownChance / antennaChance / antennaHeightM | A narrower tier on top of a share of buildings, a lit band at the top of towers, and an antenna on some. |
| windowSegments / blockLights* / towerBands* / windowHeightM / windowInsetM / windowColorWarm / windowColorCool / coolFraction | Emissive floor bands, split into segments of different brightness so floors read as lit and unlit, warm or cool per building. blockLights* are the few small lit windows on a low block. Cheaper than a texture and needing no asset. |
| color / towerColor / colorVariation | Blocks sand-coloured concrete, towers bluer (glass). The haze adds sky colour at this range, so both render paler. |
| beaconChance / beaconColor | Red aircraft warning lights on towers. |

## rural (the old road behind the start line)
Fractions are how far out: 0 at the start line, 1 at the road's end. WORLD.md "The old road".
| Field | What it does |
|---|---|
| presets.testRoad.backM | Its length in metres (2880, 80% of the highway). 0 takes the whole of it away. If it changes, move duneField.oldRoadStartM to 2,600 m past it. |
| lamps / medianLamps / medianPalms / palms / scrub / trees / rocks | `from`: all of them up to here; `to`: none past here. A `to` over 1 means some are left at the end. |
| scrubDry | The straw colour the bushes go toward. |
| road.slabDust / paintDust / dustColor | How far the asphalt and the paint go toward dust at the end. |
| road.dashWorn / dashGone / edgeGone / edgePieceM | More wear on the dashes, the share of dashes and of edge-line pieces missing at the end. |
| places | The huts by hand: metres behind the start line, side, and each thing's kind, distance from the road's edge, turn. Move or delete a line to move or delete a hut. |
| poles | The electricity line: side, from and to, spacing, height, sag, lean. |
| boards / speedSignsM / camelSignsM | The few signs. |
| roadEnd | The sand over the end (length, depth, lumps) and where the blocks stand. |

## scatter
| Field | What it does |
|---|---|
| seed | Fixed, so the desert is identical on every server. |
| useMeshes | Real meshes from AssetRegistry. Off, or a mesh that fails to load, gives the primitive stand-in. |
| palm.medianEnabled / medianClumpSpacingM / medianJitterM / medianMarginM / medianMaxPerClump | The planting down the reservation: a clump of up to medianMaxPerClump every spacing, jittered along and across, never inside the margin of a kerb. Sparse now (a pair every 90 m in the 8 m median) on request. |
| signage.camelSigns | The camel warnings: spacing, size, the glyph and the plate's words. |
| signage.speedSigns.limitArabic | The limit in Arabic numerals over the Latin ones; "" for the Latin alone. |
| palm.varietyFraction | Fraction of highway and dune palms that are the slim palm (Narrakin), the rest the realistic date palm (cube3D); 1 (the owner: slim palms outside the city, date palms in it). Both were the owner's picks on 2026-12-16 and cost about the same (date ~460, slim ~525 triangles each on screen at the spawn), so this is a look knob, not a cost one. The city's share is `furniture.slimPalmFraction` (0); the shop fronts and roundabouts use `furniture.cityPalm` (`datePalm`); the meet's planters `meet.planterPalm` (`slimPalm`). |
| palm.minScale / maxScale | Height range. Uniform height is the thing that reads as copied. |
| scrub.* | Desert clumps on the verges (AssetRegistry.scrubs: five grasses and shrubs plus the old bush) in clusters of clusterMin..clusterMax within clusterSpreadM every spacingM, and at `medianChance` between the median palms. minSizeM/maxSizeM is the clump size. spacingM 13 and clusterMax 3 since 2026-12-25 (9 and 4 before; the owner asked for less shrub). |
| tree.* | Acacia-style trees on the verge: spacing, jitter, chance, edge band, scale range (the mesh is 4.5 m at 1). |
| artifacts.campSpacingM / campJitterM / campChance | A roadside camp every spacing or so: a tent facing the road, a carpet in front of it, camels loitering beside. |
| artifacts.minEdgeM / maxEdgeM | How far out from the verge a camp can sit. |
| artifacts.camelsMin / camelsMax / camelSpreadM | Camels per camp and how far they wander from the tent. |
| artifacts.carpetChance / carpetSizeM | The carpet: a thin Part with a decal, twelve triangles. |
| artifacts.strayCamelSpacingM / strayCamelChance | Camels on their own between camps. |
| falloffStartM / falloffEndM | Density falls off with distance from the road, so the near shoulder reads as maintained and the far desert as empty. |
| palm.clumpSpacingM / clumpJitterM / minPerClump / maxPerClump / spreadM / minEdgeM / maxEdgeM | Outer palms go in loose clumps. Evenly spaced trees read as generated; clumps read as planted. A clump every 45 m (denser on request), up to four trees, out to 60 m from the road. |
| palm.minEdgeM / maxEdgeM | Band either side of the road they can occupy, measured from the kerb. |
| palm.trunkHeightM / trunkWidthM / frondCount / frondLengthM / frondWidthM | The primitive stand-in's proportions, used until a mesh is approved. |
| palm.leanMaxRad | Palms lean. A vertical pole reads as a lamp post. |
| rock.* / debris.* | Same spacing, jitter and edge-distance rules at lower density. |
| drift.* | Sand wedges on the shoulder: spacing, chance, and the length, width and height of each. Off since 2026-12-25: their square ends read as ramps. The sand is painted now (`RoadWearConfig.bankM`). |

## streaming
| Field | What it does |
|---|---|
| enabled | Records intent. `Workspace.StreamingEnabled` is a place setting; a runtime script cannot write it. |
| targetRadius / minRadius | Also place settings, and not exposed to Lua at all — set them in the Studio Properties panel. |
| roadPersistent | Keeps the road replicated always. **Leave this on.** The client owns vehicle physics, so a car that outruns the streamer finds no road under it and falls out of the world. |
| palmsPersistent | Keeps every palm replicated. Off, the median is bare ahead of the car at speed because the streamer cannot keep up. ~650 mesh pieces. |
| cityscapePersistent | Stops the horizon popping. ~300 small boxes. |

---

# City (`src/server/World/City/CityConfig.luau`)

Not live-reloadable either; restart the server.

| Field | What it does |
|---|---|
| originM / blocksX / blocksZ / blockM | Where the north-west roundabout sits (world metres) and how many blocks the grid grows east and south. Now 2 x 2 at 360 m: origin (-360, -2022) puts the central boulevard on the highway axis (x = 0). To grow it, keep originM.x = -blockM * gateway.i so the highway still lands on a boulevard. |
| gateway.i / gateway.widthM | Which first-row boulevard the highway feeds (1 now) and the width of that square, so the whole road lands on asphalt. |
| boulevard.widthM / medianWidthM / laneCount / parkingLaneM | The cross-section: 48 m kerb to kerb, an 8 m palm median, three 5.7 m lanes and a parking lane each way. |
| roundabout.paintedKerb / kerbBlack / kerbYellow | The black and yellow blocks on the ring kerb and the island's apron; false is plain concrete. |
| buildings.shopfront.* | Street-level shops: openChance is the share lit from inside (the rest are shuttered), brightness how strongly, paneM a pane's width. |
| surface.asphaltColor / sideStreetColor | Tint the asphalt texture like the highway's (near white). (The city's tyre tracks went with the highway's, 2026-12-16.) |
| boulevard.vergeM | The kerbed lawn between carriageway and parcels, both sides (18 m). It is also the room a roundabout ring has at the corners: keep radiusM under about vergeM + half the boulevard + 8, or the ring reaches the parcels. |
| sideStreet.widthM | 16 m, one lane each way plus parking. |
| roundabout.radiusM / gatewayRadiusM | Outer edge of the ring carriageway (48 m, 55 m at the gateway, where the highway's 79 m corridor runs in). Bigger is a better drift circle and eats more verge. |
| roundabout.islandRadiusM / gatewayIslandRadiusM / islandHeightM | The raised island; its kerb is the one raised thing in the city that collides. |
| roundabout.laneWidthM / splitterNoseRadiusM / kerbSegmentM | Ring lane marking width, the rounded median nose at each entry (half the median), and the length of the straight pieces the curved kerb is made of. |
| roundabout.kerbProudM / rimWidthM | How far the ring kerb stands above the lawn (0.03 m; at 0 they z-fight), and the asphalt band under and inside the kerb (1.5 m) that covers the ring disc's polygon edge. |
| roundabout.lampSetbackM / lampSpacingDeg | Mesh lamp posts round the ring: how far outside it and how far apart. |
| roundabout.palmsOnIsland / palmsOnGatewayExtra / lawnColor / shrubColor | Island planting: 5 palms in a ring (8 before 2026-12-17), 2 more at the gateway (4 before). |
| roundabout.monuments / monumentScale | The centrepieces, in turn round the grid: "dallah", "obelisk", "fountain". The gateway always gets the Riyadh arch. |
| lights.coolLed / warmLed | The city's two LED colours: cool for rings, strips and edges, warm for uplights and plinth lines. |
| lights.medianLed | An LED line along both median kerbs of every boulevard. |
| lights.towerStripChance / towerRingChance / towerRingsMin / towerRingsMax / stripWidthM | LED strips up box-tower corners and lit rings round them, in the skyline's palette. |
| lights.vergeLawnColor / vergePalmEveryLampGaps / vergePalmOffsetFrac | The verge lawn, and date palms with uplights down it: one midway between lamps, the two sides in turn, `vergePalmEveryLampGaps` (2) lamp gaps apart on one side (a pair every 26 m before 2026-12-17). 1 = a palm in every gap on alternating sides twice as often; 4 = half as many. |
| furniture.medianPalmSpacingM / medianPalmJitterM / hedgeSpacingM / pavementPalmChance | The city's palms, thinned 2026-12-17 (the owner: "city is littered with trees, scale that down and place them better"). A boulevard had five rows (median every 28 m, a verge pair every 26 m, a loose shop-front row each side): 474 street palms and 76 on the roundabouts, 550. Now the median's every 90 m (jitter 1.5 m), the verges' as above, the shop-front row off (`pavementPalmChance` 0; 0.55 before): 108 and 47, 155. Measured on the built city: no palm nearer than 24 m to a lamp post, none nearer than 34 m to another palm (mean 42 m). The median's hedges keep their 28 m (`hedgeSpacingM`), less any whose end would come within `hedgeClearOfPalmM` (2 m) of a median palm's trunk (found in the pre-merge check, 2026-12-18: at 90 m and 28 m the two met at 135 m and 225 m along a boulevard); 95 hedges stand, the nearest palm 4.3 m from a hedge's end. More palms: lower `medianPalmSpacingM` first. Not seen in a capture. |
| ramp.offRamp / onRamp / widthM | Waypoint lists { x, z, width } in world metres; empty now that the highway ends in the grid. For a side entry, start them just outside the highway kerb (35.4 m from the centreline) as a narrow taper. |
| surface.* | Slab thickness, run cap (streaming), colours, tone jitter, kerb dust, marking sizes, pavement width. |
| boulevard.medianKerbHeightM / medianKerbWidthM | The median's mountable kerb: a collidable wedge rising this high across this width (0.1 over 0.8 m, about 7 degrees). Until 2026-12-16 an upright 15 cm kerb without collision stood in front of a 17 cm collidable median, and the wheels snagged on the median's edge. |
| roundabout.apronWidthM | The island's mountable apron: collidable wedges from the ring's asphalt up to the island's 35 cm top over this width (2.4 m, about 8 degrees), so a wide drift rides up instead of tripping on the kerb. |
| districts | One row per block row, one entry per block: commercial, towers, plaza, residential, lot. |
| buildings.palette / accentPalette / accentChance / tone | Sand, cream and warm grey, the odd colour, per-part jitter. |
| buildings.meshChance / meshMinScale / meshMaxScale | Share of shop slots that take a textured mesh building (AssetRegistry.cityBlocks) instead of a box shop, and how far a mesh may be scaled to fill its frontage. 0 gives the all-box city back. |
| buildings.commercial.* | Shop row sizes, storeys, gap chance, setback, awning, fascia colours, sign chance. shopNames is the { arabic, english } list the shop signs and blade signs draw from; crenellationChance is the share of shops with a Najdi crenellated parapet; mashrabiyaChance the share with a timber lattice screen on the third storey; najdiVentChance the share with a row of diamond vents under the parapet. |
| buildings.litChance | Fraction of first-floor window segments that glow. 0: a lit strip on a textured wall read as a blank panel at golden hour. |
| buildings.residential.* | Lot size, wall height, gate, villa size and storeys, tier and dish chance. |
| buildings.towers.* | Podium size and storeys, tower storeys and width, glass and frame colours, setback chance, crown colour. meshChance is the share of tower spots that take a mesh tower (AssetRegistry.cityTowers), meshScales the scale range per mesh; a mesh tower is never wider than podiumMaxM. |
| buildings.plaza.* | Bay geometry for the few painted rows. |
| furniture.* | Palm, lamp, bin, bench, parked-car and signal densities. A parked car is five parts; parkedCarChance is the first thing to cut on a slow phone. lampMeshScale is the scale of the highway's mesh post used for city lamps (0.85, a 9 m post); lampHeightM and the rest of the lamp fields only size the box stand-in. |
| shadows.* | Which city things cast: buildings and palms yes, compound walls, lamps and furniture no. |

## technology / fogEnabled / debug
| Field | What it does |
|---|---|
| technology | The intended `Lighting.Technology`. A script can neither write nor read it, so this is a record and a reminder; set it by hand. `ShadowMap` is what the shadows are tuned for, `Voxel` is the mobile fallback and makes them blobby. |
| fogEnabled | Legacy distance fog. Off: Atmosphere does the fade, and fog thick enough to sell distance hides the road edge. |
| debug.report | Prints the per-system part and triangle report at build. |

# Plates (`src/shared/PlateConfig.luau`)

**The first plate's roll** (`roll`; the welcome, 2026-11-11, the owner: "a user selects what country plate they want for their first plate and then its like an rng thing"). Free, once per player, never sold or re-rolled for anything.

| Field | What it does | Which way |
|---|---|---|
| `roll.digits[style]` | The share (%) of rolls that give a plate with that many digits: 90 the style's cheapest tier (KSA 4 digits, the others 5), 10 the next tier up. The welcome shows them | More on the short tiers gives away plates that sell for 60,000 and up |
| `roll.tries` | Plates tried when a rolled one is already someone's (6) | |
| `roll.spinSeconds` / `roll.spinPlates` | The reel: 3.4 s, 26 plates pass | Longer builds more suspense and makes a new player wait |

Tried in Play (Studio, 2026-11-11): picked the Sonatta, rolled KSA and got `AVX 7111`: owned, fitted, on the spawned car; cash unchanged at 2,000,000; a second roll answered `rolled`, a second starter `owned`. On the phone view a Dubai roll gave `S 64504`.

Number plates (docs/superpowers/specs/2026-09-26-number-plates-design.md).

| Field | What it does | Which way |
|---|---|---|
| `prices.SA[1..4]` | Saudi cash price by number of digits (500,000 / 180,000 / 60,000 / 20,000; monetization 2026-11-05, from 500k / 200k / 75k / 20k) | Plates are the long chase: a 1-digit Saudi is weeks of play at `cashPerPoint` 0.1 |
| `prices.DU[1..5]` | Dubai cash price by number of digits (1,000,000 / 360,000 / 120,000 / 40,000 / 15,000); higher than Saudi as Dubai numbers are the prestige market | Scaled with Saudi, as above |
| `prices.AD[1..5]` | Abu Dhabi cash price by number of digits (900,000 / 315,000 / 100,000 / 35,000 / 12,000) | As above |
| `prices.KW[1..5]` | Kuwait cash price by number of digits (600,000 / 225,000 / 72,000 / 30,000 / 10,000) | As above |
| `repeatMultiplier` | Price multiplier for Saudi AAA letters or all-identical digits in either style (2) | Up to make those rarer |
| `pendingSeconds` | How long a purchase holds a plate while cash is taken (120) | Down frees abandoned claims sooner; never below about 20 s — a purchase can queue behind the 6 s per-key write limit twice plus the lock |
| `availabilityCacheSeconds` | How long a server trusts a "free" answer (30) | Down shows sold plates sooner, at a read per plate per search |
| `availabilityCacheMax` | Entries the availability cache holds before it is cleared (2000) | Up if legitimate searches are clearing it early; a player cycling plate strings would otherwise grow it for the life of the server |
| `historyLength` | Owner history lines kept on a plate key (5) | |
| `maxInputBytes` | Longest plate text accepted (64) | |
| `queriesPerSecond`, `actionsPerSecond` | Remote rate limits per player (2, 1) | Down if the DataStore budget runs short |
| `minReadBudget` | PlateQuery backs off to "busy" below this `GetRequestBudgetForRequestType(GetAsync)`, live store only (30) | Up to protect profile loads and plate settlement harder; down if searches feel throttled with budget to spare |
| `defaultPicks` | Tries to find a default plate nobody owns (3) | |
| `retrySeconds` | Retry period for an unfinished purchase or release (30) | |
| `studioCash` | Starting cash in Studio's fake store (2,000,000) | Studio only |
| `standoffM`, `thicknessM` | Plate offset from its spot and thickness (0.006, 0.01 m) | Up `standoffM` if a plate flickers against the body |
| `drawDistanceStuds` | Plates beyond this are not drawn (150) | Down for phone performance |

# Cosmetics (`src/shared/CosmeticsConfig.luau`)

The garage's items (docs/superpowers/specs/2026-09-28-garage-design.md), read by the server (`CosmeticsService`), the look renderer (`CarCosmetics`, `CarLamps`) and the garage panel. How a look is drawn is `render` (World section above, "CosmeticsConfig.render"), with the finish ladder.

| Field | What it does | Which way |
|---|---|---|
| `actionsPerSecond` | Garage actions (buy, equip, plate) a player may send per second through `CosmeticsAction`; more get "busy" (4) | Each is one tap, so 4 is well above a person and below a script. Down if the DataStore budget runs short |
| `CATEGORIES` | The look slots, in the order `CarLook.encode` writes them. `tint` (garage round 2) was added last, so every look string written before it encodes the same | Append only |
| `items[].id` | The permanent id stored on profiles (in the `Looks` string) | Never rename a shipped id; only add |
| `items[].price` | Cash price. 0 marks the category's free factory item (`stockId`), exactly one per category. Monetization (2026-11-05) set every other price to max(2,000, the old price / 4 to the nearest 500): 2,000 to 50,000 (chrome 50,000), tyres included. The VIP pass takes `ShopConfig.vip.discount` off at the till (`Shop.price`) | The owner sets them against how fast cash is earned (`ShopConfig` below) |
| `StoreConfig.sellAll` | For now `true` (the owner, 2026-12-18): the garage sells every item for its cash `price`, the case's, the VIP's, the Robux looks and off-shelf drops included. **Must be false before launch** | |
| `items[].caseOnly` / `vipOnly` | Not for sale: from the daily case (`CaseConfig.items`) or the VIP pass only; the server answers `notforsale` and the garage shows CASE / VIP. Such an item still carries a nonzero nominal `price`, since price 0 means the free stock item | |
| The factory look (stock items in `CosmeticsConfig`, `body.paint` in `CarCatalog`) | The same on every car since 2026-12-18. Tint: `tint_stock` carries the light film (0.5 sides, 0.7 windscreen). Rims: `rims_stock` paints the rim pieces chrome (`#B8BCC2`, Glass, reflectance 0.15); it and `rims_chrome` swapped looks at the owner's word the same day, so the Chrome item now wears the silver metal Factory had (163, 162, 165, reflectance 0.1). Metal-named rims are Metal, never Glass (Glass at 0.05 read as glossy paint): Gold and Rose Gold at 0.28 (0.18 first; the owner: "a bit more shiny"), Bronze and Copper at 0.1, Champagne at 0.06 (rare, kept under Gold at the owner's word); Candy Red and Electric Blue stay Glass as painted rims. Headlights: one `lamps.headColor` in `CarConfig` (255, 244, 222), never overridden per car. Paint: `body.paint` is 240, 240, 236 on every car but the Lekzas, which keeps its tan (211, 190, 150). A stock item with a colour is applied by `CarCosmetics` like a bought one, so it shows on the road, in the garage, the dealership and the previews | |
| `CaseConfig.items[id]` / `CaseConfig.shown[id]` | An item's rarity. `items` is also what the daily case drops at that tier, so moving an id there changes the case's pools, its scrap and its craft cost; `shown` is the rarity drawn for an item the case never drops (shelf, Robux, VIP). Regraded to the owner's table 2026-12-18: Najd Clay, Oasis Teal, Gulf Blue to rare; Riyadh Rose and Candy Red rims to epic; Oud and Gold rims to legendary; Champagne rims to common. Pools after (and Gloss Black rims removed, Gunmetal rims to rare, the same day): common 30 (Light tint became the factory tint and left the case), rare 13, epic 5, legendary 4. Headlights the same day (the owner gave no grades, so a first guess): Xenon White removed (it matched Factory), Ice Blue to rare, Mint shown rare, Violet shown epic; three added (Laser Blue `#2F6BFF` rare, Magenta `#FF3FA4` epic, Crimson `#FF2A2A` legendary and case only); pools then common 28, rare 15, epic 6, legendary 5; Champagne rims then moved to rare (common 27, rare 16). Their colours were deepened because a pale lamp glows white: Ice Blue `#4DB2FF`, Mint `#3DFFA0`, Violet `#8A5CFF`. The garage lists a Robux look even before its product exists | |
| `Theme.tierGlow` (`UI/Theme.luau`) | How see-through each tier's glow is behind an item's picture (`ItemCard`): common 0.8, rare 0.45, epic 0.3, legendary 0.15 (all were 0.45). Lower is brighter | |
| `Theme.tierCard` (`UI/Theme.luau`) | What a card wears by tier (`ItemCard`; rebuilt 2026-12-23, when each tier got a ground of its own instead of its colour washed over the violet card): `ground` the card's colours top to foot, `light` the glow behind the picture, `rim` the outline's colours and `rimSeconds` for a light to run once round it (0 still), `sheen` seconds between a band of light crossing it (0 never) at `shine` see-through, `rays` how see-through the light turning behind the picture is (1 none). Common: none. Rare: a blue ground, still. Epic: violet, rim 4 s, sheen every 6 s. Legendary: gold to bronze, rim 2.8 s, rays 0.35. One turn of the rays is `Theme.tierRaySeconds` 14. The picture itself never moves (`float` and `Theme.tierFloatSeconds` are gone: the owner, 2026-12-23, "make sure the items in the boxes dont acutally move/wiggle"). All of it stands still under Reduce Motion. The garage lists a category by tier, then price, stock first and what only a pack has last (`GaragePanel` `entries`) | |
| `items[].rare` | Shows the dusk diamond in the panel; nothing else | |
| `items[].color` | Paint: the body colour. Rims: the rim colour. Head / tail: the lamp colour (a tail's brake lamp is `render.brakeBrighten` brighter) | |
| `items[].material` / `reflectance` | Finish and rims: the material and reflectance painted pieces or rims take. Nil material keeps the car's own | Glass reflectance is steep: 0.04 already washes a colour (finish table above) |
| `items[].darken` / `desaturate` | Finish only: the paint colour's value and saturation this much lower (0..1). Matte 0.2 / 0.3, metallic 0.25 | Up for a duller, deeper base |
| `items[].text` / `textColor` / `stripColor` / `stripColor2` | Sun strip (`decal` items): the strip's text and colours; a second strip colour makes it a gradient | |
| `items[].tips` / `tipColor` / `tipMaterial` / `tipStyle` | Exhaust: how many tips (0, 1, 2 or 4), their colour and material, and their modelled shape (`render.tipStyles`). Chrome (single, twin, oval) is #C2C6CC Metal (fix round 1, from #D8DADD Foil, which crinkled close up and bloomed near white under the bay's lights): reads polished without bloom in the bay and at sunset | `tipMaterial` on the chrome items is the feel knob |
| `items[].glassColor` / `glassTransparency` / `screenTransparency` | Tint: the film's colour, and the transparency it gives side windows and the windscreen (an all-round piece takes halfway). Light 0.5 / 0.7, Dark 0.3 / 0.62, Limo 0.12 / 0.55 | Down for darker. Keep screen at least 0.5 and above side (window tint table above) |
| `items[].engineVolume` / `crackleChance` | Exhaust: multiplies the engine sound's volume and the number of pops (1.1 to 1.35, 1.3 to 2.5). In a style, the pop count goes as 1 + (crackleChance - 1) x the style's `chanceGain` (0.25-0.35; Classic 1), so a titanium crackle is ~1.5x a factory one, not 2.5x | Down if a tip is too loud; crackle scaling is not yet checked by ear |
| `items[].flameSize` / `flameCore` / `flameColor` | Exhaust: the flame profile. flameSize scales every flame length and size in every style (factory 0.9, single 1.2, twin 1.25, big oval 1.3, quad 1.4, titanium 1.5); flameCore is the hot core's colour at the mouth (factory #6C8CFF pale blue, sport #3A6BFF, quad #2E62FF, titanium #6A3CFF blue-violet); flameColor the tongue's body (#FF6A1A to #FF8A24). The two colours apply to Classic only; the other styles carry their own | Keep cores saturated: pale blues read white under bloom |

### `flames` (exhaust flames, `ExhaustFlames`): the Classic style

These are the garage round 2 flame, kept as the **Classic** exhaust style (`ExhaustStyles`, next section) to compare the new ones against. One pop is a layered burst at every `ExhaustOutlet` (CarCosmetics), all `Emit`, no Light. Built in Edit and Play on 2026-09-28 by freezing the effect at set ages (BEHAVIOURS, "Freeze a particle effect"), judged from the side, a drift 3/4, the chase cam at 100 km/h, at sunset and night, and on the garage turntable. Lengths are metres before the car's scale, times the item's flameSize.

| Layer | What it is | Particles per pop per outlet |
|---|---|---|
| `core` | Blue-white cone at the mouth, let out over 0.09 s, 0.05-0.08 s life, drawn nearest the camera | 5 |
| `flash` | Camera-facing glow on the mouth for 0.08 s, in the flameColor: the pop from straight behind, and the light the cap rules out | 1 |
| `tongue` | The flame body: 9-10 stretched particles over 0.08 s at 3-8 m/s with drag 6, fullest early and shrinking after, so it tapers; orange-yellow to the flameColor to deep red; rises 8 m/s² so it curls up as it dies | 9-10 |
| `lick` | A wider, fainter envelope round the tongue (5-6 over 0.09 s) | 5-6 |
| `sparks` | Hot flecks thrown back and falling, in the world | 0-3 |
| `smoke` | A faint dark wisp 0.06 s after, in the world | 1 |

Most per pop per outlet: 26 (spec: at most 30). A titanium lift-off (up to 8 pops) on twin tips is at most 416 particles over half a second, each alive under 0.25 s except smoke (1 s) and sparks (0.45 s).

| Field | What it does | Which way |
|---|---|---|
| `mouthLeadM` | Flames start this far out along the outlet, plus however far the mouth sits inside the bumper (bumperZ), so a recessed stock pipe (kamri07, ~9 cm in) still shows its core (0.015) | Up if a car's core hides in its bumper |
| `trailFullKmh` / `trailGain` | At speed the car-locked layers reach further back: speed times 1 + trailGain x (kmh / trailFullKmh, capped at 1). 160 / 1.2 (a style may set its own trailGain) | Up for longer flames at speed |
| `inheritVelocity` | Sparks and smoke keep this much of the car's velocity when born (0.8), so they fall back rather than drop at the tip | |
| `glowColor` / `glowAmount` / `glowSeconds` | A built tip (or factory pipe) is pulled this far toward this orange at each pop and eases back (0.6 over 0.45 s) | Down if the tips flash too much |
| `timeScale` | Studio inspection only: particle time for a harness to slow and freeze a pop. Must stay 1 (spec) | |
| `layers.*` | Each layer's texture (built-in `rbxasset://textures/particles/...` only, each checked to load), count, jetSeconds (let out over this long), lifetime, speed, spread, drag, riseMps2, size / transparency / squash keyframes, colours, lightEmission, brightness, locked (rides with the car), alongMotion (VelocityParallel), zOffsetM | Keep Brightness at or near 1 on coloured layers (BEHAVIOURS, "Colour past 1 goes white") |

### `ExhaustStyles` (exhaust pop styles; `ExhaustSputter`, `ExhaustPops`)

Asked by the owner on 2026-10-04: "different exhaust flame variants but really cool ones ... the audio has to be like the sputter". Design, research and plan: `docs/superpowers/specs/2026-10-04-exhaust-flame-variants-design.md`, `...-research.md`, `docs/superpowers/plans/2026-10-04-exhaust-flame-variants.md`. A lift-off is a **burst**: `ExhaustSputter.generate(pattern, seed, scale)` makes its pops (time, size class small/mid/big, level 0..1); each pop plays a real pop cut from a recording (`Sound.PlaybackRegion`) and fires its flame on the same frame, and the newest pop of any car moves the one pooled flash light. The driver sends one relay message a burst (kind, style, seed, scale); every client rebuilds the same burst. A lift mid-drift is a **flutter** instead (`styles[].flutter`, below; 2026-10-05).

| Style | Rhythm (pattern) | Sound | Look |
|---|---|---|---|
| `crackle` (Crackle) | 7-14 pops; gaps 30-70 ms easing to 120-300 ms, jittered by half; 1 in 5 a quick double (15-35 ms); mostly small, the odd big; fades to 0.45 | pops-and-bangs grains by size, six clean pops, one crack | ragged animated flame licks (~1 m plume at a big pop) over a blue root, an orange glint, a dark wisp; no sparks |
| `blue` (Blue Flame) | 3-6 sharp cracks, even 70-110 ms | small and mid pops pitched up 1.1-1.4 | a blue-violet torch (~1 m) with a white core and violet fringe, a blue light |
| `twostep` (2-Step) | 6-10 bangs on an even 90 ms beat (6% jitter; gaps within 12% of each other, spec'd under 17%) | the dense crackle's grains | fireball bursts with licks and sparks |
| `classic` (Classic, the default) | 1-3 pops in 0.5 s, whatever the revs (`revScaled` false) | "Car Backfire Exhaust" whole, 0.35 x 0.55-1, pitch 0.85-1.2 | the `flames` table above |

An Anti-Lag style (2-4 big bangs with fireballs, sparks and soot) was tried and taken out at the owner's word on 2026-10-05: "get rid of the anti-lag one completely for now" (its last version: commit `ca776e7`).

Measured in Play (kamri07, harness, lifting at 110-125 km/h, 2026-10-05): Crackle 8 pops thinning over about 1 s (0.08, 0.14, 0.28 double, 0.34, 0.48, 0.60, 0.82, 0.97 s); each pop's sound and light on the same frame; a stab of throttle stops the rest; one server message a burst and one a cut. Frame time with a quad exhaust bursting every 1.5 s: median 16.6-16.8 ms per style against 15.3-16.6 ms with none (Studio caps at 60 fps, so this shows no frame lost rather than a cost in ms).

| Field | What it does | Which way |
|---|---|---|
| `default` | The style every car uses | The owner's pick |
| `order` | The Studio switch's cycle; the index is what the relay sends | Append only (relayed numbers) |
| `styles[].pattern` | `kind` (burble or uniform), `count` (pops at scale 1), `maxPops`, `minGap`, `maxSeconds`, `first` (the first pop's size), `weightsStart`/`weightsEnd` (how likely small/mid/big are, eased over the burst), `fade` (the last pop's level), `levelJitter`; burble: `gapStart`/`gapEnd` (s), `jitter`, `doubleChance`/`doubleGap`; uniform: `spanSeconds` | Wider jitter reads as a burble, near zero as a 2-step; longer gapEnd = a longer tail |
| `styles[].flutter` | The drift flutter: what a lift with the car sideways fires instead of the burst (EngineAudio, `driftFlutterFromDeg`). A pattern like `pattern`, dense and mostly small so the flames overlap into a flickering tongue: Crackle 8-12 pops 30-50 ms apart easing to 80-140; Blue Flame 6-10 at 40-50 easing to 60-80; 2-Step 6-10 on an even 60 ms; Classic 3-5 at 40-70 ms. The gas back on cuts it. Relayed as its own kind (4). | Shorter gaps: a faster flicker |
| `styles[].chanceGain` | How much the exhaust's crackleChance adds pops | |
| `styles[].trailGain` | The style's own reach at speed for car-locked layers (0.4: at Classic's 1.2 Blue Flame's jets flew 2-4 m behind the car at 110 km/h, cut off) | Up for longer flames at speed |
| `styles[].sounds.{small,mid,big}` | `grains` (clip, from, to, gain), `pitch` range, `volume`: Volume = volume x gain x level | Volumes are first guesses by measured peak, not checked by ear |
| `styles[].classes.{small,mid,big}` | Multipliers on the layers' size, particle count and speed, and on the light, per pop size | |
| `styles[].light` | Colour, brightness at a full big pop, range (m), fade (s). Crackle 1.5 at 5 m, Blue 1.8 at 5 m, 2-Step 2 at 6 m: a first try at 6 at 12 m washed the whole car and road orange-white | Down if it lights too much |
| `lightMaxDistanceM` | The one flash light only answers pops this close to the camera (60 m), so a car across the map doesn't take it from the one in front of you | |
| `textureFallback` | A built-in stand-in for each Creator Store texture; ExhaustPops preloads the textures and a layer whose texture failed draws its stand-in, without the flipbook | |
| `styles[].revScaled` | false: the revs of the lift don't change the count (Classic) | |
| `styles[].layers` | As the `flames` layers plus `flipbook` (grid, OneShot), `from` (the smallest pop size that emits it), `colors` keyframes, `turn` | At most 40 particles a big pop per outlet (spec); flash glints 0.45-0.7 m at Brightness 1.2 (at 1.3 m and 2.2 two outlets' flashes burnt to a white blob) |
| `clipSeconds` | Measured clip lengths; the spec keeps every grain inside its clip | |
| `relayPerSecond` / `maxScale` | Server relay: 12 messages a second per player (feathering four times a second sends a flutter and a cut each time, 8; at 8 a fast keyboard feather's cuts could be dropped); a burst's scale at most 4 | |

**Picking one: the flames** (garage-tyres-flames, 2026-10-05; the owner: "have classic be the default and the other flames purchasable in the garage"). Each style is a flame in `CosmeticsConfig` (category `flame`: `flameStyle`, and `flameCore` / `flameColor` for its tile): Classic free (`flame_classic`, `ExhaustStyles.default`), Crackle 20,000, 2-Step 30,000, Blue Flame 40,000, first guesses. Bought once and fitted per car in the garage's EXHAUST tab under the tips (greyed out where the car has no tips: the flames come out of their outlets); REV plays the flame showing. The driver's client reads the flame from the car's `Look` attribute and other clients see the driver's style, since each burst carries it. The exhaust item still scales whichever flame is on (`crackleChance`, `flameSize`).

**Trying the styles (Studio only):** P cycles this client's style through `order`, over the fitted flame; a label shows its name for 1.5 s and the LocalPlayer attribute `FlameStyle` holds it (set it by hand to pick one, clear it to go back to the fitted flame).

**The owner's feel knobs for the flames:** `ExhaustStyles.default` (the free style; keep it the stock flame's `flameStyle`), the flames' prices in `CosmeticsConfig`, each style's `pattern` (`count`, `gapStart`/`gapEnd`, `jitter`: how much and how sputtery), `sounds.*.volume` (how loud), the layers' `size` and the classes' `size` (how big), `light.brightness`, the items' `flameSize` (bigger or smaller flames per exhaust), `trailGain` (how far flames reach at speed), and `crackleShiftChance` / `crackleLimiterPerSecond` (upshift and limiter pops; 0, off, by default per the owner's 2026-09-22 ruling).

**The owner's feel knobs for the garage:** the look's key brightness in `GarageThemes` (hotter highlight, more bloom on white), which look is main (`GarageThemes.order`), `GarageConfig.fovDeg` (longer lens, farther eye; the wall limits it), the finish items' `material` / `reflectance` / `darken` / `desaturate` (the finish ladder above), and `GarageConfig.bakedGlow` (how much painted-on light the interior keeps per sky option).

# Shop (`src/shared/ShopConfig.luau`, `Shop.luau`; server `ShopService`)

Monetization (docs/superpowers/specs/2026-11-05-monetization-design.md). Robux buys two passes here and looks in the store (below); it never buys cash (the owner, 2026-11-11: "Direct items and passes"; the 5 Nov cash packs are gone). Nothing bought touches handling, odds or the case.

| Field | What it does | Which way |
|---|---|---|
| `cars[id]` | Cash price of each car, re-priced 2026-12-24 to demand in the hajwala scene ("What the cars cost", below). 0 is free to everyone (the hidden generated Kamri only). `CarSpawner.canDrive` refuses a car not owned | Keep the guide's anchors (second car 25,000, mid 80,000, top 250,000); the class follows the price by itself |
| `carClasses` | The price each class starts at: rare 40,000, epic 90,000, legendary 200,000 (`Shop.carClass`). Drawn by `Theme.carClass` | A car changes class when its price crosses a line |
| `vipShownFrom` | The dealership shows a car's VIP price from this price up (40,000) | Down to show it on more cars |
| `starters` | The three cars a new player picks their first from, free, once (the welcome: `client/Welcome.luau`, `ShopAction "starter"`): the Kamri, the Sonatta, the Akord. The two not picked cost their price above | Any three catalog cars on the menu, the catalog's default among them (`Shop.spec`) |
| `newCarPrice` | A catalog car missing from `cars` costs this (50,000), so a new car is never free by accident | |
| `passes.double` / `passes.vip` | Game passes (129 and 449 R$; `passId` 0 until made). 2x Cash doubles banked cash; VIP is the chat tag, `vip.discount`, `vip.dailyCash` with each case and `vip.paint` | |
| `vip.discount` | Off cars and cosmetics, not plates (0.15); `Shop.price` rounds down to 100 | |
| `vip.dailyCash` | Cash added to each daily case a VIP opens (1,500): a fixed bonus, never better odds | |
| `rent.share` / `rent.round` / `rent.least` | Renting a car at the dealership (the owner, 2026-12-10: "add a buy rent and test drive option"): its price's share (0.05), rounded to 250, never under 1,000, the VIP's discount on top (`Shop.rentPrice`). Measured in Play: the Kruzer 80 (120,000) rented for 6,000; the Batrol is 12,500, the Kamri SE 1,750. Server `Rentals`, `ShopAction "rentCar"` | Up if renting the top car beats saving for it; down if nobody rents |
| `rent.minutes` | How long a rental lasts (30), real time from paying, saved with the profile (`rentals`, attribute `Rentals`), so it runs on while you are away and is never held over; renting again before it ends adds the minutes (measured: +1,795 s on 1,783 s left). A rented car is on MY CARS as RENTED and drives like your own; at its end the car is taken away and you stand where it was. Not yet seen running out (30 min) | Down to make it a taste |
| `testDrive.seconds` | A free test drive's length (120). Asking again mid-drive does not restart it; asking for another car ends the first. At its end the car is taken away and the dealership opens on it again (measured in Play: taken back at 113 s after the drive began spawning, showroom open 2 s later) | |
| `testDrive.again` | Seconds before the same car may be test driven again (300); other cars at once. The button reads AGAIN IN 4:36 meanwhile | Down if players complain, up if test drives replace renting |
| `doubleCashMultiplier` | The 2x Cash pass's factor on banked cash (2) | |
| `receiptsKept` | Purchase ids kept on a profile so a repeated `ProcessReceipt` grants a Robux item or set once (100) | Up only if a player could have more than this many unacknowledged receipts |
| `actionsPerSecond` | `ShopAction` calls per player per second (2) | |

### What the cars cost

The owner, 2026-12-24: "adjust prices according to actual real life demand in the space".

| Car | Was | Now | Class | Why |
|---|---|---|---|---|
| Sonatta | 20,000 | 18,000 | common | a starter |
| Akord | 20,000 | 22,000 | common | a starter; the Accord is named in the scene |
| Kamri | 20,000 | 25,000 | common | a starter; the Camry is the hajwala car |
| Karolla | 25,000 | 35,000 | common | comes with its drift kit |
| Kamri SE | 35,000 | 45,000 | rare | the newer Camry |
| Altema | 40,000 | 50,000 | rare | named in the scene, sold in the other games' packs |
| Krown Vik | 45,000 | 60,000 | rare | judgement: no evidence found either way |
| Krown Vik Fleet | 60,000 | 70,000 | rare | judgement |
| Tahu | 90,000 | 80,000 | rare | judgement: a family's car, not the scene's |
| Kabris | 55,000 | 85,000 | rare | the Caprice is the scene's other icon and belongs near 120,000; held back by its model, which the owner called "bad and not detailed" |
| Hailuks | 75,000 | 95,000 | epic | the Hilux: the scene's pickup, and holds its price |
| Kruzer 80 | 120,000 | 140,000 | epic | the Land Cruiser tops the resale lists |
| Lekzas | 160,000 | 165,000 | epic | judgement |
| Kruzer 300 | 200,000 | 215,000 | legendary | the dearest to buy new |
| Batrol | 250,000 | 250,000 | legendary | the Patrol Super Safari: Gulf demand brought it back |

Evidence: a Saudi field study (alraynews.net/articles/6286651.htm); Wikipedia, "Tafheet"; the CARS pass of Ksa Hajwala (roblox.com/game-pass/239177239); Hajwala X's passes (robipedia.com/game/hajwala-x-6119928106); resale lists (soum.sa, syarah.com, saudiauto.com.sa); the Super Safari's return (khaleejtimes.com, thedrive.com). It says which cars are wanted, not what a game should charge: the numbers between the anchors are still judgement, to be set against what sells. All fifteen bought come to 1,355,000 (was 1,215,000).


**Earn rate, measured** (Play, 2026-11-05, Pickup, harness with fixed inputs: full throttle 7 s from rest on the straight, then full lock and the handbrake 0.3 s, then the countersteer and throttle below held 8 s, then straight):

| Countersteer / throttle | Entry | What the slide did | Points | Cash at 0.1 |
|---|---|---|---|---|
| -0.4 / 0.8 | 134 km/h | swung round to about 165 deg and held it, 134 down to 47 km/h | 2,399 | 239 |
| -0.7 / 1.0 | 135 km/h | a full 360 and on round, 135 down to 48 km/h | 3,786 | 378 |
| -0.2 / 0.6 | 134 km/h | straightened at once | 73 | 7 (under minBankPoints: not shown) |
| 1.0 / 1.0 (no countersteer) | 36 km/h | spun out: the server drops it (`lastDrop` "spun out") | 0 | 0 |

So a held slide pays about 30 to 47 cash a second at 0.1. A player sliding a third of an hour banks roughly 35,000 to 55,000 an hour, two to three times the guide's estimate (16,000), so cars and plates come about that much sooner than the guide's table (a Batrol in roughly 5 to 7 hours of play, not 15). Not changed: the owner's call. The knobs are `CarConfig.scoring.cashPerPoint` (all earning at once) or the prices here and in PlateConfig and CosmeticsConfig.

Policy: on join `PolicyService` sets the Player attributes `PolicyRandomRestricted` and `PolicyTradingAllowed` (a failed lookup counts as restricted). Nothing paid is random today, so nothing reads them yet; any future paid random item must check the first.

# Store (`src/shared/StoreConfig.luau`, `Store.luau`; server `ShopService`, `CosmeticsService`; client `Menu/Today`, `Menu/Shelf`)

The store (docs/superpowers/specs/2026-11-11-store-design.md, from ref/STORE_DESIGN.md): the top bar's STORE opens TODAY, PLATES, CASE and PASSES. The garage is the permanent catalogue; TODAY is the shelf that changes. Every server shows the same shelf: it comes from the server's clock and `seed`, nothing stored.

| Field | What it does | Which way |
|---|---|---|
| `reset.hour` / `reset.utcOffsetHours` | The shelf changes every day at this hour on this clock (19:00, UTC+3: the evening in Riyadh). The daily case still turns at Riyadh's midnight (`CaseConfig`) | Later: the new shelf lands later in the evening |
| `graceSeconds` | A drop (or the week's set) can still be bought this long after its time ended (60): the buyer was looking at it when the clock turned | Up: more forgiving |
| `daily.cash` / `daily.robux` | Drops on the shelf a day: 3 cash, 1 Robux (the owner, 2026-11-19: four bigger boxes in the row six shared; it was 4 and 2). Measured: a cash drop is back within 11 days (it was 7, 16 in the pool), a Robux one within 9 (it was 5, 5 in the pool) | Up: more to look at, and each drop is back sooner |
| `seed` | Shuffles the rotation (20261111) | Changing it re-deals every day from then on: before launch only |
| `setDiscount` | A cash set costs its missing parts' sum less this (0.35), rounded down to 100 | Up: sets cheaper |
| `sets[]` | The featured sets, one a week in this order, from Thursday's reset. A cash set holds cash items; a Robux set (`robux`, `productId`) holds Robux items | Add a set: a table entry, no code |
| `robuxLadder` | The only Robux prices an item or set may have (49, 99, 199, 399, 799); `Store.spec` holds them to it | |
| `wishlistMax` | Drops a player may star to be told when they are back (12) | |
| `seenPerSecond` | `StoreSeen` funnel events a player may send a second (2) | |

**What is a drop** is the catalogue's: a `CosmeticsConfig` item with `drop = true` is sold for cash only on its days (8 rare items that were always on sale, and 8 new ones); one with `robux` (and `productId`, 0 until the owner makes the developer product) is sold for Robux only (5 new ones). A Robux item with no product is not offered in a live game and is test-bought in Studio. Everything else stays in the garage always; every category keeps at least two permanent items to earn (`Store.spec`).

**The rotation, measured** (Studio, 2026-11-11, `Store.returnsWithin`): 16 cash drops in 4 slots are dealt in 4-day cycles, so a cash drop is back within 7 days; 5 Robux items in 2 slots, within 5 days (Studio; none in a live game until the products exist); 5 sets (4 without the Robux one), each back within 5 weeks. The store shows these numbers.

**Server checks, tried in Play (2026-11-11, 2,000,000 Studio cash):**

| Tried | Reply | Cash |
|---|---|---|
| Buy a drop on today's shelf (Cherry, 6,000) | `done` | 2,000,000 to 1,994,000 |
| Buy it again | `owned` | unchanged |
| Buy a drop not on today's shelf (Chrome) | `notinstock` | unchanged |
| Buy a Robux item for cash (Lagoon) | `notforsale` | unchanged |
| Buy the week's set (Blackout: 25,500 of parts) | `done` | 1,990,000 to 1,973,500 (16,500) |
| Buy a set that is not the week's | `notinstock` | unchanged |
| Star a drop, a permanent item, an owned item | `done`, `unknown`, `owned` | |
| Studio test-buy of a Robux item and the Robux set | `done`: the items granted once | unchanged |

**The new items' colours are unseen.** The 8 new drops and 5 Robux items are hex guesses nobody has looked at in the garage or outdoors (`CosmeticsConfig`, "NOT YET SEEN"). The owner's to look at.

**The owner's knobs for the store:** the prices (`CosmeticsConfig` `price` and `robux`, `StoreConfig.sets`), `daily` (how much is on the shelf), `reset.hour`, `setDiscount`, which items are drops (`drop = true`), and the product ids (`productId`, `passId`: made in the Creator Dashboard).

**How TODAY is drawn** (`Menu/Shelf.luau`, the owner, 2026-11-11: "not too blocky ... way more dynamic"): `SIZES` (a phone's and a PC's hero and card heights, cards across), `CARD_H` (the range a drop card stretches in to fill the panel), `MOTION` (`stagger` between pieces sliding in, `pop` of a picked card, `sweep` and `sweepEvery` of the light across a rare card, `bob` of the hero's dots, `glow` of the waiting case), `GROW_PX` (how far a picked card steps out), and for a purchase `MOTION.burst` / `burstGrow` (the glow that opens behind the card bought and the stage's picture) and `celebrate` (how far the card jumps). The loops stop with Roblox's Reduce Motion setting. The welcome's own times are in `client/Welcome.luau` (`PRESS`, `PAGE_OUT` / `PAGE_IN`, `HEAD_POP`, `COVER_IN` / `COVER_OUT`, `SEAT_WAIT`).

# Daily case (`src/shared/CaseConfig.luau`, `Cases.luau`; server `CaseService`)

One free case a day (Riyadh midnight), cosmetics only, never sold.

| Field | What it does | Which way |
|---|---|---|
| `baseOdds` | Tier chances on cycle day 1: common 85, rare 11, epic 3.5, legendary 0.5 (%). Four tiers since 2026-11-19 (the owner: "remove uncommon"): until then common 60 and uncommon 25, and what was uncommon is common now (`items`), so rare and up drop as often as before. More generous: take from common, give to rare. Shown on the CASE page | Published: change them and the page changes with them |
| `streakStep` | Each streak day d multiplies the tiers above common by 1 + streakStep x (d - 1) (0.1: day 6 is x1.5), common takes the rest | Up for a steeper reward for coming back |
| `cycleDays` / `floorTier` | The streak runs in 7-day cycles; day 7 is renormalised to `floorTier` and up (rare) | |
| `resetUtcOffsetHours` | The day turns at midnight in this offset (3, Riyadh) | |
| grace | One missed day is forgiven per cycle; the grace comes back on cycle day 7 (`Cases.claim`) | |
| `scrap[tier]` | Scrap for a duplicate (common 5, rare 50, epic 150, legendary 500) | |
| `craftDuplicates` | A case item costs this many duplicates of its tier in scrap to craft (10) | Down makes the scrap path faster |
| `announceTier` | Tier and up that the server posts to every player's chat with name and plate (legendary) | |
| `items[id]` | The case's pool: item id to tier. Tyres (drift styles), stock items and VIP-only items are never in it | Add a `caseOnly` item to `CosmeticsConfig` and its tier here |
| `actionsPerSecond` | `CaseAction` calls per player per second (2) | |
| `unlimitedInStudio` | In Studio the case opens as often as you like; the day is not marked, the streak does not move | false: Studio keeps one a day |
| `unlimited` | The same on a live server too (the owner, 2026-11-19: "no opening limit for now /testing purposes"). `Cases.ready` answers true, so OPEN, TODAY's block and the bubble on STORE all show it ready; after COLLECT the page goes straight back to OPEN. Every open still rolls and grants | **false before players are let in**: it hands out the whole case |

## The case's show (`CaseConfig.show`, client `CaseFx.luau`)

The owner, 2026-11-19: "i dont really like the direction we're heading - please have
another look at the case opening animation and really enhance/polish it completely".
What was found wrong on the emulated phone, and what answers it:

| Found | Cause | Now |
|---|---|---|
| The box drawn in coarse blocks once the swatch is up | Case_DOF: the box a little out of focus is drawn from a low-resolution blur | The blur is off (`look.config.DepthOfField`) |
| The box flat, no lit side | ShadowMap: lamps do not shade by the way a surface faces | The sun stands in for the lamp (`look.sun`) |
| The first opening of a session starts on a black room and an unpainted box | Pictures are drawn late the first time; the box's painted look is only made ready once it is first drawn | Through black, held 2.3 s the first time and 0.35 s after (`curtain`) |
| No sound at all | The owner's timeline has none | Clips on the timeline's beats (`sounds`) |
| The swatch a silver pillow whatever dropped | One generated chrome face | Gone: the drop's own card off the reel (2026-12-25) |
| Every tier the same violet | The concepts draw violet | Every light and effect in the drop's tier colour (since 2026-12-25 the passing card's, then the drop's) |
| No way past the 4 s wait | | A tap anywhere runs the clock on to just before the reel stops (`ctrl:Skip`, `reel.hurry`) |
| The rising swatch leaves the top of the frame | The camera key at open + 1 s aimed at 1.12 m | Aimed at 1.2 m from 1.4 back |

| Field | What it does | Which way |
|---|---|---|
| `power[tier]` | How much of every effect a tier gets: 0.4 / 0.55 / 0.7 / 0.85 / 1. Sizes, counts and strengths are written for 1 | Up: a bigger moment for that tier |
| `saturate` / `pale` | Light is the tier's colour at full brightness with its saturation x1.5 (as UI colours they read grey as light: rare's first rays were white); rays, the column and the ring are that 0.22 of the way to white | |
| `curtain` | To black in 0.16 s on OPEN; held until the paintings are fetched (3 s at most) and drawn under it for 0.35 s (2.3 s the first opening of a session: measured unpainted at 2 s, painted by 3.5 s); cleared over 0.5 s; 0.2 s to black on COLLECT. The top row stands on the black on the way in | `first` down if a real phone paints sooner |
| `vignette` | Dark corners over the show, 0.25 see-through at their darkest | Up: lighter corners |
| `seam` | The lid's seam glowing between the latches and the lid: a glow 14 x 2.2 studs and a hot line 12 x 0.7, standing on the box's front (a picture facing the eye was cut by the lid). Strength is CaseOpening's own leak curve | |
| `inside` / `spill` / `plume` | The open box's inside, light on the bench in front, a glow over the opening; they follow how open the box is and its pulse | `alpha` up: stronger |
| `pillar` | A column of light out of the box: `kick` 0.9 at the opening, `stay` 0.22 after | |
| `flash` | The screen in the tier's colour as the winner lands: 0.26 solid at power 1, gone in about 0.4 s | `alpha` down for a calmer landing |
| `ring` | As the winner lands, a ring across the bench from 9 to 46 studs in 0.7 s | |
| `sparks` | 90 at power 1, thrown up at 14 to 34 studs a second, falling | 0.55 across read as snow on the phone; 0.34 now |
| `smoke` | 9 puffs rolling up out of the box | |
| `opening` | How much of every effect the box's opening gets, the same for all tiers: the reel has yet to tell (0.3; 0.6 until the owner, 2026-12-25: "a bit more subtle") | Up: a bigger opening, a smaller step to the win |
| `rays` / `halo` | Rays turning behind the winner's card once it has come forward (two layers, 14 and -22 degrees a second), and a soft glow | |
| `glitter` | Dust of light round the winner's card (45 a second as it comes, 10 after; 0.12 to 0.24 across). 80 / 22 at twice the size read as white blobs; the star glints were taken out with them (2026-12-25) | |
| `sounds` | Pro Sound Effects clips, picked by name and by their loudness over time read in Studio; **unheard**. `from` skips a clip's silent lead-in, `lead` starts it early so its loud part lands on the beat (the rising rush peaks on the lid opening) | Volume 0 silences one |

In Studio, on the LocalPlayer: `CaseRate` is the clock's speed (0 holds the frame),
`CaseSeek` jumps the clock to that second, `CaseTier` plays the show as that tier
whatever was rolled, on an item of that tier (what is granted, and what EQUIP fits,
stay what was rolled).

## The case's reel (`CaseConfig.reel`, `Shared.CaseReel`, client `CaseWheel.luau`)

The owner, 2026-12-25: "have it open and then spin through the options kind of above
the case - like a csgo case but in 3d over the case"; then "the rolling and item reveal
need to be way better". When each part happens is `CaseOpening.T`: latches 0.75, lid
1.15, cards out 1.6, spin 2.15, stop 7.95, winner away 8.55, landing 9.53, result 9.59
(it was 13.02 on a clock that started at 2.2). A legendary in Studio on the Mac: median
frame 16.7 ms, p99 27.1, the worst (80 ms) as the scene is built behind the black; **not
measured on a phone**.

| Field | What it does | Which way |
|---|---|---|
| `travel` / `seconds` | 36 cards in 5.8 s | Fewer seconds: a shorter wait; more cards: faster |
| `accelerate` / `power` | 0.7 s to full speed, then the speed falls as the square of the time left | `power` up: brakes harder, crawls longer |
| `off` / `settle` | Stops up to 0.32 of a card off its middle, then centres in 0.3 s | 0: always dead centre |
| `hurry` / `skipTo` | A tap: 7 times the speed, to 0.9 s before the stop | |
| `apart` | The same item not again within 5 cards | |
| `card` / `pitch` / `radius` / `sides` | A card 5.6 x 7.2 studs, 6.3 apart on a drum of 20, let go at 74 degrees round it | `radius` up: flatter, wider |
| `height` / `ahead` | The front card 11.7 over the box's foot, 1.2 toward the camera | `height` down: closer to the box, covering it |
| `push` / `swell` | The front card stands out 0.4 at speed and 3.4 at the stop, from under 11 cards a second | `push` equal: no swell |
| `pop` | The item stands 0.45 off its card, 1.5 once won | Up: more depth, more overhang as it turns |
| `bright` / `shade` / `hush` | Brightness under the pointer and at the side; the edge's dark; how much darker the rest go at the stop | |
| `deck` / `leave` | The way out of the box; the seconds the rest take to swing away (0.55) | |
| `winner` | How far it comes (4.4), how high, 1.05 s, its turns by tier (1, 1, 2, 3), its resting sway (0.24 rad) | `sway` 0: still |
| `pointer` | A gold stud 0.62 across over and under the card, knocked out 0.3 by each edge | `knock` 0: still |
| `warm` / `follow` | The lamp's light, and how fast it takes the passing card's colour (5 a second) | `follow` 0: stays warm until the win |
| `metal` / `common` | The cards' edges by tier; a common card's ground (the rest: `Theme.tierCard`) | |
| `sounds.tick` (in `show`) | Every edge past the pointer, higher and lighter when fast; **unheard** | Volume 0: silent |

The result's sizes are `SIZE` in `UI/Screens/CaseResult.luau`; the store's lid is
`CaseLid.BEAT`, `OPEN` and `SHUT` in `UI/Components/CaseLid.luau`.

## The dealership's stat bars, car lift and framing (`GarageConfig.dealer`, 2026-12-10)

- `stats[carId]`: TOP SPEED and DRIFT, 0 to 10 (`statNames`); a car not
  listed shows `default` (6, 6). Two since 2026-12-10 (the owner: "leave the
  'stats' thing alone just had speed and something else maybe"); ACCEL and
  GRIP were dropped. Display only: every car shares the arcade drive, so
  raising a number changes nothing on the road. The builder's guesses from
  weight and drive (RWD drifts best).
- `lift`: how far the car is raised, of the screen's height: 0.07 (one
  layout since 2026-12-10, LINEUP, whose rail takes the whole foot; it was
  0.06 when the strip stood between BACK and the card). Raise it if the car
  sits low behind the rail.
- `framing`: how much further back than the fit the camera stands
  (`GarageView.setFraming`, reset to 1 on leaving): 1.05, so the car clears
  the card and the rail. Raise it if the car is too big for its room, lower
  it if it looks lost. Not yet seen. (GARAGE, removed, had 1.25.)
- `shift`: how far right of the middle of the room left of the card the car
  and its platform stand, of the screen's width: 0.03 (2026-12-10, the owner:
  "move the platform a bit more to the right in the room, just a bit so its
  more centered", from 0 to 0.04; then "move it back to the left by 1%").
  On a phone the car stood about 0.145 of the width left
  of the screen's middle, now about 0.115. Raise it to
  centre the car more; past about 0.1 it starts to run behind the card.

## The dealership's room (`GarageThemes.DEALER`, 2026-12-10)

The Atrium View is the dealership's room, the owner's pick of two (2026-12-10:
"lock in ... room 1/2 although keep the other room stored in case for the
future"). The Golden View is kept: the ROOM chip that walked them is gone, and
the LocalPlayer attribute `DealerRoom` set to `bayGoldenView` (before the
dealership opens) stands it in that room; `GarageThemes.DEALER` names the room
in use. Both (`DEALER_ROOMS`) are built of parts in
Roblox's own materials under real lights (`showBay`, type `BayRoom`, client
`Garage/GarageBay.luau`). How they were reached, 2026-12-10:
- **Round four:** the owner walked twelve rooms and picked the daylight showroom.
- **Round five:** three were made in its direction (Showroom, Atrium, Golden Hour), and the owner answered: "room 3 lighting and color room 2 layout/setting. also remove the ring around the revolving plate on the ground", then "also make a version of 3 that is way way way more polished".
- **Removed:** Showroom and the plain Atrium. In both rooms the turntable has no ring on the floor: the gold disc (`TurntableGold`) is not built and the shell's steel rim (`TurntableRing`) is hidden.

- **Round seven:** "for both remove the gold ring on the ground and also really improve the backdrop in the windows big time. room 2s looks way better currently because of the sunset lighting", then "dont delete the current variations (except remove the gold ring) but add the improved versions on top as other variations" and "floor and cieling use room 1s". Two rooms with a photograph in the glass were added (below).
- **Then, the same day:** "u removed the wrong ring... i was talking about that thin gold kind of rotating half circle ring. the platform if anything u need to make look better", "narrow it down to 3 adn 4. then fix the reflecting floor overlapping issue at the back of 3 also", "for the platform - make sure its lined up and circular and clean and polished". The gold arc under the car is gone (UI_SYSTEM.md "No arc"), Golden Atrium and Golden Hour are removed (their rooms stay in the code as the views' bases), the turntable became a platform, and the floor is laid as tiles (below).

Picked 2026-12-10: the Atrium View is `DEALER`, the chip is gone, the Golden View is kept (above).

### The views (round seven, 2026-12-10)

- `bayAtriumView` (`DEALER`, the pick): the Golden Atrium with a photograph in its glass, the empty desert highway with its lamp posts running to a hazy city at sundown, one palm, the sun low on the right; and Golden Hour's sun path across the floor (`streak`).
- `bayGoldenView` (kept in store, `DealerRoom`): Golden Hour (drapes, sconces, lamps, desk) with the Golden Atrium's floor and roof (its stone, walnut beams, cove lines, slot lights, 5.7 m), and a photograph in its glass: palms either side of the low sun over dunes, the city faint on the horizon.
- **The photographs:** generated on RunComfy (nano-banana-2.1, 1K, $0.039 each; `tools/concepts/dealer_view_jobs.json`, `assets/generated/ui/dealer_room/view/`). In use: `atrium_B` (75680176852590) and `golden_A` (99504534892766). Uploaded and kept for a swap: `atrium_A` (83696883399363, dunes and palms) and `golden_B` (98192551960380, a wide dune sea). To swap, change `image`, `size`, `horizon` and `sunX` in `withView`'s call.
- **Placing (`window.photo`):** the picture is scaled to cover the outside card (1.8 m past the glass), its `horizon` (share down the picture) on the room's `horizonM`, and slid so its sun (`sunX`) sits over `sunDisc.x` as far as covering allows; the floor's sun path follows where the photo's sun lands. The drawn sky, sun, skyline, dunes and palms are not built under it.

### The platform (`platform`, round seven)

The turntable in both rooms, every circle on the plate's own axis (measured centred within 0.1 mm) and sized from the plate as built (5.40 m):
- **Plate:** the shell's spinning plate restyled `plate` (28, 25, 24) in Marble at `reflectance` 0.28, its painted light off.
- **Rim:** `PlatformRim`, brass (`rim`), 0.22 m round the plate, its top 12 mm over the floor (the shell's steel rim hidden).
- **Seam:** `PlatformSeam`, a bead of `seam` light (amber Neon) 26 mm wide round the plate's foot, under its top: 144 short pieces, not a disc.
- **Apron:** `PlatformApron`, a border of darker stone (`apron.color`, 32, 28, 27) `apron.widthM` 0.45 m round the rim, 6 mm over the floor, as glossy as the floor.
- **Gold line:** the plate's `inlay` (0.16 m in, 35 mm wide), 144 brass pieces 3 mm proud.
- **Rule:** faces that lie over each other stand at least 6 mm apart (floor, apron, rim, the plate's top at 18 mm); lines are rings of pieces so they cover nothing.
- Big round parts are polygons of about 32 sides: on the phone the apron's edge strays about a pixel from a circle.

### The floor (round seven)

With `tileM` and `seam` the floor is laid as tiles (`FloorTile`, 72 in each room) 12 mm apart over a bed in the joints' colour 15 mm down (`FloorBed`, `seamMaterial`). Until then one slab had joints laid 2 mm proud on it, and far off at the back they flickered against it. The wainscot also stops either side of the slat wall: the slats' dark ground stood 5 mm behind its face across 6 m by 1 m and flickered through it. Measured after in Play: no visible faces within 4 mm of each other at the back of either room.

### The showrooms (round six, 2026-12-10)

- `bayGoldenAtrium` (the default): the Atrium's layout in Golden Hour's colour and light.
  - **Walls and floor:** warm greige plaster over a dark walnut wainscot with a brass rail and an amber LED line, dark walnut columns, a dark polished stone floor in 1.8 m tiles (reflectance 0.16).
  - **Roof:** 5.7 m, dark walnut beams with amber cove lines, warm slot lights.
  - **Glass:** tall, on the left wall (5.6 m wide, floor to 5.0 m), on the sundown with the sun low on the horizon.
  - **Behind the car:** a walnut slat wall lit amber, with olive trees in dark pots and wheels on plinths either side.
  - **Right (side wall):** a tan leather lounge, then a lit niche with a wheel.
- `bayGolden`: Golden Hour polished.
  - **Behind the car:** the glass (7.2 m, floor to 4.6 m) framed by sheer drapes on a brass rod. Outside, a three-tone sunset (indigo, rose, amber) over two dune ridges, palm silhouettes and a far skyline, the sun low with its glow.
  - **Floor:** dark stone in 1.8 m tiles with brass inlaid joints (reflectance 0.2), and the low sun's path laid across it from the glass.
  - **Roof:** coffered, with brass trim under every beam and amber cove lines.
  - **Walls:** brass sconces with lit shades on the walnut columns.
  - **Left:** the lounge on a bordered rug between two brass floor lamps, each lighting its corner.
  - **Right:** the reception desk, slats and niches.

| Field | What it does | Which way |
|---|---|---|
| `ceilingM` | 5.7 (Golden Atrium) or 5.4 (Golden Hour); under the shell's 6.05 | |
| `floor` | Colour, material, `reflectance` (Roblox reflects the sky: the light studio's softboxes), laid as tiles every `tileM` over a bed in `seam` (`seamMaterial` Metal: brass joints) | Glossier: `reflectance` up |
| `wall` | Lit material and colour; reveal lines every `panelW` across and `panelH` up, above the wainscot (30: none, plain plaster) | |
| `wainscot` | Height, material, a joint every `seamM`, a `rail` with an LED line (`led`) under its lip, a skirting | |
| `columns` | Clad boxes with a rail band every `everyM` along each wall where nothing stands; `sconce` a brass wall light on each, its shade lit | |
| `ceiling` | Its colour; beams between the light rows (and the columns when `coffered`) in `beamMaterial`; `cove` a light line each side of every beam at the ceiling; `trim` a brass strip under every beam | |
| `lights` | Panels at `rowsZ` x `colsX`, each a Neon panel in a housing with a SurfaceLight down (`brightness`, `range`; no shadows) | Brighter room: `brightness` up |
| `washers` | A downlight every `everyM` by each wall where the eye sees it, a SpotLight aimed down the wall (56 degrees, 7 m): a scallop of light | |
| `window` | One, cut through `wall` (back or left), `centreM` along it: panes, transom, frame, reveal; the drawn outside (sky with an optional `mid` stop, horizon, sand, far skyline, `sunDisc` a low sun, `dunes` ridges, `palms` silhouettes); its glow and panes on the floor (`spill`); `streak` the sun's path on the floor; `drapes` sheer curtains 0.55 m each side on a brass rod; `photo` a photograph in place of the drawn outside (`image`, pixel `size`, `horizon` and `sunX` as shares of it) | |
| `slatWall` | Walnut slats behind the car, `led` along their head and foot, and a PointLight of that colour (7 m) | |
| `props` | `{ kind, wall, atM, lengthM?, color? }`: `lounge` (sofa, armchairs reaching 1.15 m past it, table, rug, pendant), `tv`, `plinth`, `planter` (an olive tree), `desk` (with its slat panel 0.25 m past it), `niche`, `lamp` (a brass floor lamp with a PointLight, 5 m). The columns and washers keep clear of them; the spec keeps each on its wall and clear of the rest and the window | |

No light casts shadows (ShadowMap draws them stepped on a phone). The props
cast the overhead sun's, so they stand on the floor. The car is lit from
nearly overhead (`ZENITH`), the sun 1.2 to 1.3.

Measured in Play on the emulated phone (750 x 381), starter car (round six and seven; the first two rooms since removed):
- **After the platform and tiles:** Atrium View and Golden View each 72 tiles, 144 seam and 144 gold-line pieces; Golden View 771 parts and 24 lights; no errors.
- **Golden Atrium:** 347 parts and 22 lights.
  - **Left:** the glass fills the left edge to x 165.
  - **Behind the car:** the slat wall at x 261 to 437, y 68 to 202.
  - **Right:** the lounge at x 532 to 589.
- **Golden Hour:** 447 parts and 24 lights.
  - **Behind the car:** the glass at x 250 to 459, y 56 to 203, with the drapes at x 228 to 478 under their rod (y 41 to 55), and the sun's path on the floor at x 244 to 399, y 200 to 247.
  - **Left:** the floor lamps at x 2 to 188, the lounge at x 67 to 161.
  - **Right:** the desk at x 505 to 542 and the niches at x 583 to 630.
- **Atrium View:** the photo (1104 x 889 px on the 1024 x 849 card) puts its horizon on the room's at 542 px and its sun at 0.67 of the card; the sun path on the floor at x 136 to 360, y 196 to 209.
- **Golden View:** the photo (1061 x 712 on 1024 x 697) puts its horizon at 432 px and its sun at 0.70 of the card (the cover allowed no further left than that). The glass is at x 219 to 459, the sun path under the photo's sun at x 315 to 431, y 201 to 251. 24 lights.
- **All rooms:** the chip walked all four, one room at a time, with no errors; no `TurntableGold` or `TurntableInlay` in any.

Not seen.

## The case room (`CaseConfig.look`, client `CaseLook.luau`)

The owner, 2026-11-18, of the enhance concepts beside the game: "combine lighting,
models, and piece image generation to replicate it better ... just like we did for
the origional starter car selection", then "build it 1:1 with same level of clairty
and detail and lighting as take a or b or c", "still doesnt look like its actually on
the table", "effects are lacking big time". The owner's CaseOpening still plays every
beat; CaseLook wraps it in layers while it plays and puts everything back on COLLECT.
How the paintings were made: `tools/case_scene/README.md`.

| Field | What it does | Which way |
|---|---|---|
| `camera` | CaseOpening's last camera key (prototype metres), its FOV, and the aspect of the frame the painting was made for (the emulator's 1222 x 562) | Change only if the owner's camera keys change; then the paintings need redoing |
| `canvas` | The painting's size and where the reveal frame sits in it | Fixed by the painting |
| `backdrop.depth` / `bench.depth` | Studs from that camera to the room's panels (68: between the back wall and the bench's far edge) and the bench's (38: just behind the box and its open lid, about 31 and 37) | Nearer: the room shifts more as the camera moves |
| `*.brightness` | The panels' SurfaceGui brightness (0.85: a touch deeper than painted, as in the concepts) | Up brighter |
| `*.rightPad` | Frame widths a wall runs on past the painting's right edge, for wider screens (0.15): a narrow panel of its own carrying the painting's last 96 pixels (until 2026-11-19 the last column itself was stretched that much, and read as a flat rectangle beside the shelf's post) | |
| `backstop` | A dark solid wall behind everything (90 studs): what an early beat finds past the painting's edge | |
| `exposure` / `grade` | ExposureCompensation (-0.3) and Case_Color brightness 0.03, saturation -0.2 while the case plays. The tiles are corrected for exactly these (measured: stored 34, 68, 102, 136, 170, 204, 255 showed 12, 45, 86, 128, 164, 192, 221) | Change them and redo the cuts |
| `dof` | Case_DOF far 0.08, radius 10 (the opening's own 0.22, 3 blurred the room away). Off since 2026-11-19 (`config.DepthOfField = false`): on the emulated phone the blur drew the box, a little out of focus once the swatch is up, as coarse blocks; that was the "pixelated box" | |
| `sun` | The sun as the lamp (2026-11-19). The place is ShadowMap, where lamps light without regard to the way a surface faces, so the box had no lit side: flat. While the case plays the sun stands where the lamp hangs: `to` (0.3, 0.8, -0.5 in the box's space: up, toward the camera, to its left), by `latitude` -6 and `config.ClockTime` 10.75, strength `config.Brightness` 2.2, tungsten `color`. The hidden room and lamp stop casting shadows meanwhile. In Studio the look warns when the sun is over about 5 degrees off | Find the hour again by sweeping latitude and ClockTime for the largest `Lighting:GetSunDirection():Dot(to in world space)` |
| `shadow` | The box's contact shadow: full under the 11.5 x 5.7 footprint, a tight ring, a soft tail; grows 0.12 and fades 0.15 per stud the box hops | Darker grounds harder |
| `skirt` | The box's walls darken toward the bench: unlit gradient from 0.45 down to 0.3 see-through at the foot | Lower `dark` darker |
| `lights` | Colour and BaseBrightness of each `Case_` light: warm lamp 3, rim 0.6, cool 0.5, reveal 0.7 (lerped 0.4 to the tier colour), the purple room lights 0, BoxLight violet 3 with range 9 (longer turned the box's outside lavender: this place's lights pass through walls) | |
| `config` | Written over CaseOpening.Config: dark ambient 24, 22, 28 (open 28, 25, 32), neutral tints, bloom 0.25 / 0.35 | |
| `enamel` | The box's walls in plain red metal while the case plays (2026-12-25; the painted look had a hard light line down the front). The chip of the drop (`swatch`) went the same day: the reel's card is the reveal | `color` |
| `halos` | Warm glows on the painted lamp (0.25 see-through) and window (0.4) | Each `alpha` down: stronger |
| `motes` | Dust in the lamp's light: 10 a second in a 26 x 18 x 14 box over the bench | |
| `sky` | Faces cut from the painting, swapped in for Lighting's sky while the case plays (what metal reflects) | |
| `fittings` | The box's latches, hinge and handle: Metal #5E5A57 | |


## 1.6 Control (2026-12-13)

The owner: "It goes too far and you can't catch it", then "instead of trying to match the clip to the exact degree try to match its general control", "as a separate mode". **1.6 Control** (`KitTune.modes.control16`) is 1.6 Loose's car and tyres; only the help on the wheel differs (client `KitCounterSteer`, the mode's `counterSteer`). It is third on the switch, after 1.6 Before and 1.6 Loose. None of its numbers is read off a clip.

What was found on the way (all at 205 km/h in second, gas held):

- A front tyre pushes the nose toward where the wheel points **measured from the line of travel**. Wheels short of that line hold a slide open; a few degrees past it they pull the car straight with everything the tyre has. 1.6 Loose's wheels never reach the line (31 degree lock, 60 degree slides), which is why an arrow against the slide did nothing.
- Steering alone could not land a catch. Wheels allowed to 70 degrees, an arrow adding to the counter-steer: a 41 degree slide came back in 0.3 s and went 153 the other way. Wheels placed on the line of travel: fine from 28 degrees, but from 80 it went 95 the other way and never settled. A lead from the car's turning rate made it worse. Dropped.
- What works: the wheels placed by the slide's angle for a catch, plus a limit on how fast a slide may close (its angle over `paceS`, plus a floor) and how fast it may open near `holdDeg`. The limit takes turning speed off the car directly; it is an assist of ours, not kit physics. The opening limit is eased (the owner: not "a hard wall", "just an ease").

"Reacting thumb" below is the harness holding the arrow against the slide whenever the slide it saw a moment ago was over a threshold, to stand in for a player catching; it is a check, not a driver to tune to.

| Run | 1.6 Loose | 1.6 Control |
|---|---|---|
| Right 0.8 s, then reacting thumb (15 degrees, 0.15 s late) | peak 118, 118 the other way, never straight | peak 50, 28 the other way, straight 1.5 s after release (0.2 s late) |
| Right 1.5 s, then reacting thumb | (not run; 0.8 s already spins) | peak 86, 24 the other way, straight 1.4 s after release, 202 km/h at 7 s |
| Right 0.8 s, slow thumb (25 degrees, 0.35 s late) | (not run) | peak 59, 25 the other way, one more 44 degree swing, straight at 4.1 s |
| Right 0.47 s, hands off | 68, straight at 4.0 s, 12 to 19 the other way | 59, straight at 2.8 s, 2 the other way, 219 km/h at 6 s |
| Weave: right 0.6, then left / right / left 0.9 s each | (earlier: an opposite press changed nothing) | -37, +47, -66, +51, straight 1.8 s after the last release, 180 km/h |
| Same weave from 100 km/h in first (`catchGraceS` 0.35) | 52 / 44 / 80, the opposite press takes 1.4 to 2 s | -26, +7, -71, +35: caught each time, too little swing through; re-run at 0.12 not done at this speed |

Knobs for the owner's feel calls: `holdDeg` (80: how deep), `holdEaseS` (0.25: how soft the limit), `paceS` (0.4: how long a slide takes to come back), `paceFloorHeldDegS` (90: how much a held arrow swings through to the other side), `catchGraceS` (0.12: how long a late thumb is forgiven; 0.35 gave a held arrow only 7 degrees of swing through, 0.12 gives 47). To try values without restarting Play (Studio only): the LocalPlayer attribute `KitSteerLab`, JSON of any `counterSteer` fields, read when the kit car is built.

The camera: two fingers off the buttons, or the mouse wheel, move it in and out along its own line (`KitTune.camera.zoomMin` 0.45, `zoomMax` 1.8); it still looks along the direction of travel. On every kit car. Not tried with real fingers.

Not done: sounds (nothing changed). Not checked: nothing driven by hand or on a phone; the pinch only type-checked.


## 1.6 Loose alone, with our HUD, engine sound and a pretend gearbox (2026-12-13)

The owner drove 1.6 Control ("horrible and snappy.... it completely changes the way the car drives and is hyper unrealisitc") and 1.6 Loose again ("it geuinely feels so close. lets narrow it down to just that"). The switch holds 1.6 Loose only; 1.6 Control and 1.6 Before are parked. Then: our HUD in place of the kit's, and of the sound and gearbox "can we somehow mimik it actually working like a regular car?".

Nothing here touches the drive. Client `KitHud` reads the kit car and hands our HUD and `EngineAudio` the state our own sim would; `Shared.KitGearbox` makes the gear and revs they show (`KitTune.gearbox`; nil gives the kit's dial and sounds back).

| Field | Value | What it does |
|---|---|---|
| `upKmh` | 45, 82, 125, 165, 218 | Road speed each gear is changed up at. 218 is where the real car goes from second to third, so that real change in pull has a shift to go with it |
| `topKmh` | 290 | Sixth gear's speed at `shiftRpm` (the car was at 266 km/h and climbing 23 s into a pull) |
| `shiftRpm` | 6200 | Revs at a shift. After each shift they fall to about 3,400, 4,100, 4,500, 4,700, 4,700 |
| `idleRpm`, `redlineRpm` | 900, 6800 | Our own cars' range: it is their sound and HUD |
| `downShare` | 0.85 | Changes down at 85% of the speed it changed up at |
| `spinShare`, `spinMaxRpm` | 0.3, 600 | Front wheels faster than the road lift the revs a little, never past `shiftRpm` |
| `fallRpmS`, `riseRpmS` | 20000, 12000 | How fast the shown revs may fall and rise: a shift is a drop of about a seventh of a second |

Measured on a full-throttle pull, then a lift at 254 km/h (the engine sound's pitch, 1.0 = its reference revs): the pitch climbs and drops at 45, 82, 125, 165 and 218 km/h, then falls smoothly on the lift with no shift down to 193. The real car underneath was in first to 130, second to 218, third after, at 5,300 to 7,500 rpm throughout. The first cut held the limiter for about a second before each shift (spin pushing past the shift point); fixed in the module and covered by its spec, not re-run in Play.

The kit's own Engine, Exhaust, Idle, Trans, Reverse and Supercharger sounds are sent to a silent group on the driver's client (`KitTune.kitSoundsQuiet`); its Turbo, Turbo2, BOV, wind, body and tyre sounds are left. On a phone the small readout's gear, speed, revs and bar are hidden, and the AUTO / TCS / ABS keys, which sat exactly under our speedo (speedo 289 to 460 px across on a 750 x 381 screen, the keys 291 to 457); D and EXIT stay either side.

Not done: the drift score reads zero in the kit car (scoring runs on our sim); other players still hear the kit's engine; no pops or flames from the exhaust. Not checked: nothing heard, nothing seen on a phone or in a capture; the overlap was read from the buttons' positions in code.


### Only our controls and our sounds on the kit car (2026-12-13)

The owner: "completely remove the chasis layout and use only mine", then "remove the controls completely uncluding the circular arrow buttons and up/down buttons... also get rid of the noises and use my own".

- **Controls** (`KitTune.ownControls`, client `KitPad`): on a phone the kit car gets the same controls our own cars do, and the buttons drawn for kit cars before (KitTouch: arrows, GAS, BRAKE, LEVER, D, EXIT, the LOOK chip) are not built. Every panel of the kit's own is hidden on any device. `KitPad` reads `Input.raw` each frame and holds the kit's keys for it. Reverse is the kit's own automatic. The lever is held, as ours is. The top row's exit leaves the kit car. No NATL buttons (`natlOff` in the state `KitHud` hands the HUD).
- **Sounds** (client `KitHud`): every sound in the kit car goes to a silent group on the driver's client. Ours play in their place: the engine (through the pretend gearbox), the tyre screech (`CarConfig.effects.screech*`, by the car's slide angle) and the wind (`speedFeel.wind`, by speed).

Measured in Play with the phone layout forced, pressing our own pedals with the mouse:

| Press | Result |
|---|---|
| GAS 2.5 s | 0 to 36 km/h, kit throttle 1.0 |
| BRAKE 6 s | stops, kit goes to reverse 1.4 s later, backs up at 27 km/h |
| GAS 5 s | kit back in first 0.6 s after the press, 71 km/h |

Kit sounds not silenced: 0. Kit panels still drawn: 0. KitTouch's gui: not built. No errors. Two cuts before this one are worth knowing: pressing the kit's shift keys for it and swapping the pedals in reverse made the car drive backwards on the gas (the kit already swaps them), then not move at all.

Not checked: the steer pad and the HAND button were not pressed (only the pedals); nothing heard; nothing on a real phone. Other players still hear the kit's sounds.

After the owner's phone capture showed the kit's own round arrow and pedal buttons under ours ("why are these below..."): the kit's panels are now held hidden (a `Visible` listener on each) instead of swept twice a second. The kit's `Mobile` frame (Tap, ModeSwitch, Jump, Tilt) only shows on a real touch device, so the desktop check above could not see it. Checked in Play by switching `Mobile` on 30 times: hidden again by the next frame every time. Still not seen on a real phone.

### The kit camera moves by a drag, and has first person (2026-12-13)

The owner: "the camera make it pinchable and movable", and "see if you can add a first person view for this that works just as good as our last one did for my own drive modes".

- **Drag to look (chase):** a thumb dragged off the controls (or the right mouse button) swings the camera round the car and up or down on the same radius; let go and it holds, then eases back behind the direction of travel. It is our own cars' `FreeLook`, so its numbers are `CarConfig.camera.freeLook` (touch: holds `touchHoldSeconds` 0.5, home in `touchReturnSeconds` 0.9; pitch -10 to +40 degrees). To make a look stay where it is put for longer, raise `touchHoldSeconds` (it changes our own cars too).
- **Pinch:** as before (`KitTune.camera.zoomMin` / `zoomMax`). While two fingers are down the drag is held still, so a pinch does not swing the view.
- **First person (DRIVER):** V, or the top row's CAMERA, steps the kit car between its chase camera and DRIVER (the LocalPlayer attribute `KitView`, apart from `CamView`, so the view picked for our own cars is left alone). It is our own cars' first person to the number (`CarConfig.camera.firstPerson`): the eye at the worn car's `CarCockpits` spot, fixed to the cabin, the head turning into the slide and by the drag, the speed shake, the view widening with speed, the glass cleared, the character hidden, the arms on a steering wheel that turns with the front tyres. Client `KitCockpit` carries the worn car's cabin over to the kit seat when the kit car is dressed. `KitTune.camera.wheelLockDeg` (31, 1.6 Loose's lock) is the tyre angle that shows the wheel's full turn.
- **Only cars with a cabin** (`CarCockpits`) have it, as with our own cars: in a kit car wearing a car with none, V does nothing.

Measured in Play, 2026-12-13, phone layout in the emulator (a click lands as a touch):

| Check | Result |
|---|---|
| Chase, drag 120 px right and 40 px down | camera 29 degrees round the car and 10 degrees higher, same 22.5 studs away; held, then home 1.4 s after letting go |
| V | chase (22.5 studs from the seat, looking 29 degrees down) to DRIVER (eye 4.1 studs from the kit seat, looking level along the car), toast "VIEW: DRIVER"; V again goes back, "VIEW: CHASE"; `CamView` untouched |
| DRIVER, the same drag | head 29 degrees right and 10 down, held, then home |
| Character and arms | character hidden in DRIVER, shown again in chase; arms drawn |
| Front tyres, right arrow held | +31.2 degrees (left -34.3): right is positive, as the wheel's turn expects |
| Errors | 0 |

Not checked: the test account owns only the plain Kamri, which has no cabin, so the checks above ran with the Kamri borrowing the store Kamri's cabin numbers for the session (not committed). The eye's place in a real cabin, the steering wheel piece turning and the arms sitting on it were not seen. A two-finger pinch cannot be sent from Studio. The top row's CAMERA button was not pressed (V was).

## The kit and our cars' size (2026-12-13)

The owner: "we never made the chasis fit for the current car... is that an issue?", then "make 2 solutions - one where the car is just downscaled and another where the chasis is upscaled and drive is corrected to match exactly and show me".

1.6 Loose is the kit as it ships (a mode's `bare`): its own wheelbase, track and wheels, with our car's body drawn over it. Our cars are drawn 1.2 times real size (`CarCatalog` `scale`); the kit is real size.

**The kit (1.6):** wheelbase 2.80 m, track 1.59 front and 1.62 rear, wheel radius 0.336 m.

| Car (at 1.2) | Wheelbase m | Track m | Wheel radius m | Wheels inward, each end cm | Inboard, each side cm | Tyre under the road cm |
|---|---|---|---|---|---|---|
| Sonatta | 3.28 | 1.93 | 0.41 | 24 | 16 | 7 |
| Kamri (plain) | 3.33 | 1.89 | 0.39 | 27 | 14 | 6 |
| Kamri (store) | 3.33 | 1.83 | 0.40 | 27 | 11 | 6 |
| Kamri SE | 3.33 | 2.08 | 0.43 | 27 | 24 | 9 |
| Akord | 3.36 | 1.97 | 0.41 | 28 | 18 | 7 |
| Kruzer 300 | 3.42 | 2.02 | 0.47 | 31 | 21 | 14 |
| Kruzer 80 | 3.42 | 1.93 | 0.57 | 31 | 16 | 23 |
| Krown Vik | 3.50 | 1.96 | 0.39 | 35 | 18 | 6 |
| Krown Vik Fleet | 3.50 | 1.91 | 0.41 | 35 | 15 | 7 |
| Lekzas | 3.51 | 1.86 | 0.42 | 36 | 12 | 8 |
| Tahu | 3.54 | 1.92 | 0.47 | 37 | 15 | 13 |
| Batrol | 3.56 | 2.00 | 0.51 | 38 | 19 | 18 |

Two cars beside 1.6 Loose on the switch (`KitTune.order`), 1.6 Loose itself untouched:

- **1.6 Small Body** (`loose16Small`, a mode's `trueSizeLook`): the body drawn at its real size (the catalog scale taken back out, client `KitCar`'s dress; first person's eye and wheel go with it, `KitCockpit`). The kit and its numbers are 1.6 Loose's, so the drive is the same car.
- **1.6 Big Kit** (`loose16Big`, a mode's `kitScale` 1.2): the kit's wheels 1.2 times as far apart and as big (server `KitCar` `growWheels`), with the numbers that go with size grown by the same (`KitTune.sizeNumbers16`: final drive, the three brake torques, the suspension's lengths, the CG height), and the weight block spread to resist turning 1.2 times as much (`widenWeight`: 1.80 x 4.55 m to 1.93 x 4.87 m at the same weight).

Measured in Play 2026-12-13, wearing the plain Kamri. Captures: `assets/generated/kitfit/`.

| | 1.6 Loose | 1.6 Small Body | 1.6 Big Kit |
|---|---|---|---|
| Kit wheelbase / track / wheel radius (m) | 2.80 / 1.59, 1.62 / 0.336 | the same | 3.35 / 1.90, 1.94 / 0.403 |
| Body drawn (m, wide x long) | 2.55 x 5.83 | 2.13 x 4.85 | 2.55 x 5.82 |
| Drawn tyre radius (m), its bottom against the kit wheel's | 0.391, 6 cm under | 0.326, 1 cm over | 0.391, 1 cm over |
| Body's weight (Roblox mass) | 52.3 | 52.3 | 52.3 |
| Resistance to turning (mass x studs squared) | 1561 | 1561 | 1851 (wanted 1873) |
| Centre of mass over the road (studs) | 1.35 | 1.35 | 1.69 |
| Gas from rest, km/h at 2 / 5 / 10 s | 28, 20 / 69, 60 / 125, 119 (two runs) | not run (the same kit) | 28 / 69 / 124 (two runs alike) |
| 205 km/h reached at | 16.2, 16.9 s | | 16.3, 16.2 s |
| Right arrow 0.47 s at 205: slide at 1 s | 31, 33 degrees | | 39, 38 |
| Deepest slide, and when | 64 at 2.4 s, 67 at 2.5 s | | 84 at 2.2 s, 85 at 2.2 s |
| Speed 2.5 s after the press | 190, 189 | | 183, 183 |
| 4 s after: slide, speed | 13 degrees 180, 14 degrees 179 | | 11 degrees 170, 12 degrees 171 |

What that says: the grown kit is 1.6 Loose in a straight line to within a run's spread, and not in a slide. The same press goes a quarter deeper (84 against 64 to 67 degrees) and costs 7 to 9 km/h more. Two things were tried on the way, in order:

1. With the axle blocks grown too (`AxleSize`), the body lost 7% of its weight to them (48.4) and the car pulled quicker (75 km/h at 5 s, 205 at 14.7 s) and slid to 82. Taken back out: the pull then matched.
2. Without the weight block spread (resistance to turning 1660, 6% over the kit's for wheels 20% further out): 84 degrees, 45 at 1 s. With it: 84 to 85, 38 to 39 at 1 s. The slide starts nearer the kit's; it ends as deep.

Left there and not chased (the owner's rule: no adjustment loops). Not grown, because the kit's patch reads only single values: the suspension's anchor offsets. Nothing was heard or driven by hand; 1.6 Small Body's pull and slide were not run, since its kit and numbers are 1.6 Loose's own.

### 1.6 Drawn Wheels: the kit unseen, the car's wheels in its arches (2026-12-13)

The owner, after driving both fits: the small body "does drive a lot better but it just looks wierd"; then, of drawing the wheels apart from the kit's: "just make the a chasis completely transparent and make the car wheels mimk them exactly? would this include effects and all".

`loose16Drawn` (a mode's `drawnWheels`), first after 1.6 Loose on the switch. The kit and its numbers are 1.6 Loose's, untouched, so the drive is the same car; the body is full size. Client `KitCar`:

- **Wheels (`drawWheels`):** the wheels the player sees stay in the body's arches on welds to the body. Each frame a wheel takes its kit wheel's axle direction (the steering), its turning (times the kit wheel's radius over the drawn tyre's, so the bigger tyre rolls on the road without slipping) and its height in the body (the two tyres' bottoms level).
- **Effects (`moveEffects`):** the kit's tyre smoke and tyre marks come from a block under each kit wheel. A block of ours rides under the drawn wheel with a copy of each smoke emitter, switched and rated as the kit's is each frame, the kit's own made clear; the kit's tyre-mark trails are pointed at two attachments of ours that keep the kit's places, moved over by the same step.
- **Nothing of the kit shows:** its parts are hidden on this client and its drawn hinges, springs and sway bars switched off (34 of them, yellow and red, showed where the kit's wheels are; the kit switches them on after it builds, so they are switched off again 1, 3 and 6 s later).

Measured in Play 2026-12-13, wearing the plain Kamri. Captures: `assets/generated/kitfit/4_drawn_wheels.jpg`, `5_drawn_wheels_steered.jpg`.

| Check | Result |
|---|---|
| Drawn tyres against the kit's wheels | 26 to 27 cm further out at each end, 14 to 15 cm at each side; bottoms level (0.0 cm) at all four |
| Kit parts still to be seen | 0 |
| Right arrow held at rest | kit front left axle 31.2 degrees, the drawn tyre turned 33.6 degrees about the upright (the kit's camber is in the reading) |
| Coasting at 35 and 57 km/h, front | kit 28.3 and 44.0 rad/s; drawn 24.4 and 37.8 (wanted 24.3 and 37.8) |
| The same, rear: the drawn tyre's rim speed against the road | 32.5 against 32.4 studs/s; 51.4 against 50.2 |
| A slide (right 0.6 s at 120 km/h), rear left, 211 frames | kit smoke on for 156, ours for 157 (a frame apart once), rate up to 100; tyre mark on for 143 |
| The smoke and mark's place | under the drawn tyre (0 cm across the road from its centre; 30 cm from the kit wheel) |
| Errors | 0 |

Not checked: nothing was seen moving (two still captures), driven by hand, or seen on a phone; the pull and the slide were not re-measured, since the kit and its numbers are 1.6 Loose's; only the plain Kamri was worn; another player's view of it was not seen. The cheat it is: the car grips where the kit's wheels are, up to 38 cm from where a tyre is drawn; the kit's hinges and springs still show on the other kit cars.

### The kit car's driver sits in our driver's seat (2026-12-13)

Owner: "it looks like my character is just in the middle of the car as i can
see him from the back window". `KitTune.driverSeat` (true; false puts the
driver back on the kit's own seat): on every kit car that wears our look, the
server moves the seat's weld so the driver is where our car's `DriverSeat`
top is in the body drawn over the kit (at real size on 1.6 Small Body). The
kit's own lean back (13 degrees) is kept. The kit makes its driver weightless
as they sit, so the drive is the same wherever they are; first person does
not use the character. It is done on the server, so other players see it too.

Measured on 1.6 Drawn Wheels wearing the plain Kamri:

| | kit car before | kit car now | our own car |
|---|---|---|---|
| driver left of the car's middle | 0 | 0.45 m (1.61 studs) | 0.46 m (1.63 studs) |
| driver's root over the road | not read | 0.90 m (3.21 studs) | 0.90 m (3.21 studs) |
| driver's root behind the front axle | not read | 1.89 m (6.75 studs) | 1.81 m (6.46 studs) |

The 8 cm further back is the kit's lean. Not seen in a picture, not seen from
another player's screen, and only the plain Kamri was worn.

### First person on the kit car: the hands follow the wheel (2026-12-13)

Owner: "the hands dont move". `KitCockpit` looked for the kit's front steering
gyro once, as the cabin was fitted; the kit makes it a moment after its car
appears, so it was not found, the rim's angle stayed 0, and neither the rim
nor the hands turned. It is now looked for when the wheel is turned. Read from
the code, not reproduced: the test account owns no car with a cabin, so first
person on the kit car is still unseen by me.

### The 15-53 recording: the swing stops near 70 degrees and comes back; ours goes past 90 (2026-12-13)

Owner: "a level of correcting back to center ... gives a lot of control and
allows me to swing a lot more times without fully losing control like which
frequently happens on mine". Read and measured, nothing changed.

**The recording** (`ScreenRecording_12-13-2026 15-53-40_1.MP4`, 51 s, gas held,
first gear throughout, 7,350 to 7,500 rpm while the car does 70 to 132 km/h, so
the front wheels spin the whole time). Arrow presses read off the buttons'
brightness at 30 frames a second; the car's angle by eye from crops, so about
10 degrees either way.

| Time, s | Arrows | The car |
|---|---|---|
| 9.47 to 10.07 | left 0.60 | nose goes left, 65 to 70 degrees by 10.4 (after the release) |
| 10.27 to 11.17 | right 0.90 (against the slide) | holds 65 to 70 for 0.5 s, straight at 11.2, on through to the right |
| 11.33 to 12.37 | left 1.03 (against the slide) | 70 to 75 right from 11.7 to 12.2, held |
| 12.37 to 12.83 | none | straight by 12.9, then 10 to 15 the other way |
| 14.87 to 16.67 | right 1.80 | about 90 degrees for 1.6 s; straight 0.6 s after the release |
| 26.83 to 31.90 | none for 5 s | the car is past 90 (nose toward the camera, about 160) from 26.5 to 27.3, comes back round the same way, straight at 28.5, 30 to 40 the other way, straight at 30. Speed 129 down to 70 km/h, back to 126 by 36 s |

Speed through the 9 to 19 s weave: 81 up to 106 km/h.

**1.6 Loose, the 9.47 to 19 s presses replayed from 83 km/h** (harness, kit
keys; our counter-steer on as it ships):

| | Recording | 1.6 Loose |
|---|---|---|
| After the first press (0.6 s) | 65 to 70 degrees | 12 |
| Second press held against the slide | holds 65 to 70, then straight in about 0.3 s | goes on to 101 at 3.0 s and stays 85 to 100 for 2.5 s |
| Deepest in the sequence | about 90 (the 1.8 s hold) | 108 |
| Speed over the sequence | 81 up to 106 km/h | 83 down to 48 km/h |
| Swings to both sides | every press | one side only: 101 and 108 one way, 26 at most the other |

And the 22 to 27 s presses replayed from 95 km/h: 16 degrees after the first
0.43 s press, 89 after the 0.73 s one, straight 2.4 s later.

Not explained yet. What the numbers point at, none of it tried: the
recording's car turns faster for the same push both into and out of a slide
(less to swing round: `WeightBSize`, wheel weights), and an arrow held against
the slide stops it within about 0.2 s where ours keeps turning 70 degrees more
(the front tyres' pull against the car's swing). On ours an arrow held against
the slide adds nothing, because our counter-steer already has the wheels there.

### 1.6 Quick Swing: the first step toward the 15-53 recording (2026-12-13)

`KitTune.modes.loose16Quick`: 1.6 Drawn Wheels with a mode's `swingShare` 0.6,
nothing else. The server (`KitCar.swingWeight`) makes the kit's weight block
shorter and narrower at the same weight and in the same place, until the whole
car is 0.6 times as hard to swing round (the block 1.80 x 4.55 m becomes
1.28 x 3.23 m; it does not collide). Lower = quicker into a slide and back
out; 1 or nil = the kit's own. 0.6 is a first value, not a fitted one.

The recording's 9.47 to 19 s presses from 83 km/h, gas held (harness):

| | Recording | 1.6 Loose | 1.6 Quick Swing |
|---|---|---|---|
| After the first press (0.6 s) | 65 to 70 degrees (already swinging) | 12 | 34 |
| Deepest | about 90 | 108 | 93 |
| Swings, in order | both sides, 65 to 90 | 101, 108 one way; 26 the other | 93 one way, 84 the other, 60 back |
| From the deepest back to straight | 0.3 to 0.6 s | 2.4 s | 1.4 to 2.4 s |
| Speed over the sequence | 81 up to 106 km/h | 83 down to 48 | 84 down to 67, then up |
| Straight after the last press | | 1.9 s | 1.3 s |

Pull from rest unchanged: 28 km/h at 2 s, 69 at 5 s (1.6 Loose 28, 69). Still
off: the swings go deeper than the recording's 65 to 75 and still cost speed
where the recording gains it. One run, not driven by hand.

### Steps 2 and 3 on 1.6 Quick Swing: both missed on their first values (2026-12-13)

Owner: "do 2 and 3". Each alone on 1.6 Quick Swing, the same replay (the 15-53
recording's 9.47 to 19 s presses from 83 km/h, gas held), one run each:

| | Recording | Quick Swing | + Arrow (`againstDeg` 45) | + Rear (`RMaxFriction` 0.38) | + Both |
|---|---|---|---|---|---|
| After the first press | 65 to 70 | 34 | 36 | 22 | 32 |
| Second press (against the slide) | through straight in 0.3 s, 70 the other way | 93 the other way by 2.8 s | through straight in 0.3 s, then right round (past 180) | 120 the other way | right round |
| Deepest | about 90 | 93 | spins | 120 | spins |
| Lowest speed | 81 (gains) | 67 | 12 | 46 | 7 |

- **`counterSteer.againstDeg`** (client `KitCounterSteer`; 1.6 Swing + Arrow):
  an arrow held against the slide turns the wheels this far in place of the
  kit's lock (31 to 35). Only the wheels' angle. At 45 asked the wheel read 37
  and the car now comes through straight as fast as the recording's, but the
  replay holds that arrow 0.3 s past straight (the recording's driver let go
  as the car crossed) and it goes right round. So the replay is not a fair
  test of this one once the cars part; it needs a hand on it.
- **`tires.RMaxFriction` 0.38** (1.6 Swing + Rear; 1.6 Loose 0.32): the swings
  went deeper, not shallower (120 against 93), and the first press did less.
  More rear grip is the wrong way at this speed.
- **Both** is worse than either and is parked (`loose16Both`).

Not chased further. Still open: what stops the recording's car near 70.

### 1.6 Swing + Front: the weight over the front wheels (2026-12-13)

Owner, after driving them: Swing + Rear "is not bad actually"; Swing + Arrow
"is horrible ... it feels like the weight is in the middle of the car when it
should feel like the weight/pin down is at the front ... too wild and spinny"
(Arrow is parked). `KitTune.modes.loose16Front` is Swing + Rear with the tune's
`WeightDist` 65 (the kit: 52): the weight block moved forward, nothing else.
Higher = more on the front wheels. A first value.

The same replay (the 15-53 recording's 9.47 to 19 s presses from 83 km/h):

| | Recording | Swing + Rear | Swing + Front |
|---|---|---|---|
| After the first press | 65 to 70 | 22 | 16 |
| The three big swings | 65 to 90 each | 120, 117, 63 | 118, 94, 78 |
| Lowest speed | 81 (gains) | 46 | 58 |
| Pull from rest, 2 s / 5 s | 28 / 69 km/h (its launch, 14 km/h a second) | 28 / 69 | 32 / 79 |

The later swings are shallower and it keeps more speed, but the first big one
is as deep, and the launch is now quicker than the recording's (more weight on
the driven wheels). One run, not driven by hand.

### The TUNE panel: rear grip, front weight and arrow bite on sliders (2026-12-13)

Owner: the rear "a tiny bit too grippy if u can make a slider or something for
it", "also make a slider for front weight", and on the swings "another big
place i think it still differs is bite when i click the other turn button".
While you sit in a kit car its row has a TUNE button; it opens three sliders
(drag the bar, or - / + for one step). `KitTune.sliders`, client `KitSliders`.

| Slider | Number | Range, step | Which way | How it is applied |
|---|---|---|---|---|
| REAR GRIP | `tires.RMaxFriction` | 0.20 to 0.50, 0.01 | lower = the tail lets go sooner and swings further | the car is built again where it stands (about 6 s) |
| FRONT WEIGHT | `tune.WeightDist`, percent | 40 to 75, 1 | higher = the nose pinned, the tail swings round it; also a quicker launch | built again |
| ARROW BITE | degrees past the kit's lock while an arrow is held against the slide | +0 to +15, 1 | higher = the opposite arrow pulls the car back harder; about +10 spun the car in the replay | live, no rebuild |

A slider starts at the car's own number and goes back to it when a car is
picked from the row. The server keeps rear and front inside these ranges
whatever a client sends (checked: 9 and -5 sent, 0.5 and 40 laid).

Checked by taps and a drag in the phone emulator: rear 0.38 to 0.36 by two
taps (the car's tyres read 0.36 after the rebuild), front 52 to 53 (the tune
read 53; at 60 the weight measured 0.60 of the way to the front axle), bite
+11 by a drag (the attribute read 11). The panel stays open through its own
rebuild. Each rebuild left one "A-Chassis Tune is not a valid member" error
in the log, from a script that is not ours (none of our code indexes it that
way); nothing else misbehaved. Not driven with the sliders moved, and not
seen on a real phone.

**The switch** now holds only 1.6 Swing + Rear and 1.6 Swing + Front (owner:
"get rid of the irrelevant modes (older ruled out ones)"). 1.6 Loose, Drawn
Wheels, Quick Swing, Small Body, Big Kit, Swing + Arrow and Swing + Both are
in `KitTune.parked` with the earlier ones: off the switch, their code kept.

### The kit camera's dragged view stays where it is put (2026-12-13)

Owner: "the camera is still not great as i cant move it around to the sides
and all ... doesnt seem to be using the same camera setup as refference". The
drag did work, but the view held half a second and eased home (our own cars'
rule), so it could not be left at the side. `KitTune.camera.lookStays` (true):
outside the car the view stays where the drag left it, all the way round;
`lookMinPitchDeg` -25 and `lookMaxPitchDeg` 45 (our own cars: -10 to 40) take
it from just over the road to nearly overhead. It still turns with the
direction of travel, so a side view stays a side view through a bend. First
person keeps our own rule (the head comes back), and stepping to DRIVER and
back brings the chase view behind the car again. Our own cars are unchanged
(`FreeLook.setStay`, off when the kit car is left).

Checked in the emulator, parked: a drag left the view 72 degrees round and 17
degrees down (resting: 0 and 29); 4 s and 7 s later it was still there. Not
checked while driving, on a real phone, or against the other game's camera
(whether theirs turns with the road at all is not known: their road is
straight in every clip).

**It eases back once the car drives forwards** (owner, the same day: "make it
ease back as well but when i start driving forwards slowly").
`KitTune.camera.lookHomeKmh` 15 (above it, and not backing up),
`lookHomeHoldSeconds` 1 (after the drag is let go), `lookHomeSeconds` 2.5
(each second it closes 1 / 2.5 of what is left; higher = slower). Parked or
slow it stays. Measured: dragged to 72 degrees round and 17 down, parked 4 s:
still 72 and 17. Gas from rest:

| Seconds | km/h | Round the car | Down |
|---|---|---|---|
| 1 | 14 | 72 | 17 |
| 2 | 27 | 50 | 21 |
| 3 | 42 | 33 | 23 |
| 4 | 55 | 23 | 25 |
| 6 | 81 | 10 | 27 |
| 8 | 104 | 5 | 28 |
| 10 | 124 | 2 | 29 (the resting view) |

### 1.6 Swing: the one kit car (2026-12-13)

Owner, after moving the TUNE sliders: "narow it down to just one of them and
start with these default values: rear grip 0.32, front weight 0.69, arrow bite
2". `KitTune.modes.loose16Swing` is the only car on the switch: 1.6 Quick
Swing (drawn wheels, `swingShare` 0.6) with `tires.RMaxFriction` 0.32,
`tune.WeightDist` 69 and `counterSteer.againstExtraDeg` 2 (degrees past the
kit's lock while an arrow is held against the slide). The sliders start from
those. Swing + Rear and Swing + Front are parked with the others.

Owner, later that day: "ok nevermind do rear grip : 0.36 , 70% front weight
arrow bite : +3 . make these the defaults". Not driven or measured by me.

| Default | Before | Now |
|---|---|---|
| Rear grip (`tires.RMaxFriction`) | 0.32 | 0.36 |
| Front weight (`tune.WeightDist`) | 69 | 70 |
| Arrow bite (`counterSteer.againstExtraDeg`) | 2 | 3 |

**Every mode back on the row, the settled car on a red KIT button
(2026-12-13, late).** Owner: "ive finalized on our current kit... so this and
the other modes we were shuffling though"; "on the top make a row and have kit
as a sepperate red button. then from there i will narrow down". `KitTune.order`
holds 1.6 Swing and the 24 cars that were parked (`KitTune.parked` is empty;
move an id there to take a car off). The row (client `KitCar.drawPick`,
`KitTune.pick`) is now two parts: a line with KIT (1.6 Swing, `pick.main`,
filled in UITheme's beacon red, a pale edge while you are in it), MY CAR and,
in a kit car, TUNE; under it the other 24, six across (`pick.perRow`, 5
before). The DRIFT, FWD and CLIPS tabs' switches are on again
(`ArcadeFeels.phoneButton`, `PhysicsModes.button`, `ClipModes.button`).

Read in the emulator (750 x 381): the buttons span x 63 to 687 and end at
y 252, five lines. A tap on KIT builds 1.6 Swing (edge on, TUNE appears); a
tap on 1.6 LOOSE builds that car and lights it, KIT stays red without its
edge. Not checked: a real phone, the three tabs by tapping them, any of the
24 cars other than 1.6 Loose, and none was driven.

Minutes later, owner: "no remove all the a chasis buttons for now - only show
the one we decided on". The 24 are parked again (`KitTune.parked`); the row
is the one line: KIT in red, MY CAR, and TUNE in the kit car. The DRIFT, FWD
and CLIPS tabs stay on.

Then, owner: "anything that uses a chasis make red and anything that doesnt
make blue. just change the button color and group". On the top row (client
`TopBar`, `DRIVE_BLOCK`): DRIFT, FWD and CLIPS (our own drive) are blue word
blocks standing together, then a gap, then KIT (the A-Chassis car) in red, as
on its own row. DRIFT was an icon disc; it is a word block now so it can take
the colour. Read in the emulator (750 wide): DRIFT x 301 to 361, FWD 365 to
415, CLIPS 419 to 479, all 266ee6; KIT 492 to 535, f0533f. Note the CLIPS
modes named Kit Tap, Kit Hold, Kit Glide, Kit Spin and Kit Hajwala are on our
own drive, not the A-Chassis kit, so they are under blue.

**A small button for each mode (2026-12-14).** Owner, narrowing down: "1.
remove the FWD modes button 2. for clips and drift, layout the modes as
sepperate buttons. do it in a way at the top where it doesnt blick my vivew.
make them smaller buttons maybe". `PhysicsModes.button` is off again. The top
row's DRIFT and CLIPS tabs are gone while `ModeButtons.on` (new
`Shared.ModeButtons`, client `ModePick`): in their place two blocks of small
blue buttons in the top corners while you sit in one of our own cars (not in
a kit car), the middle of the screen left clear. Left: the nine feels
(`ArcadeFeels.order`). Right: the eleven recordings' modes
(`ClipModes.order`). The one the car drives on is filled blue. A recordings'
mode tapped again goes off; a feel tapped takes any recordings' mode off
(`DriftStyle.pickFeel`, `pickClip`).

| Read in the emulator (750 x 381) | Feels | Clips |
|---|---|---|
| Across (x) | 62 to 262 | 542 to 742 |
| Down (y) | 47 to 116 | 47 to 140 |
| One button | 64 x 21 | 64 x 21 |

The KIT row sits between them (x 273 to 477). The left block starts at
`leftSide` 58, right of the STORE / GARAGE / CUSTOMIZE tiles (x 14 to 57; at
8 it lay over them). Taps: CUT-UP sets `ClipMode` cutUp and lights it; WIDE
then clears it, sets `ArcadeFeel` wide and lights that. Knobs: `size`, `gap`,
`perRow`, `top`, `restAlpha` (higher = fainter unlit buttons). Not checked: a
real phone, a desktop window, and no mode was driven.

Then, owner: "remove the following buttons: all 3 \"physics\" modes , city
drift, street racer, city grip, cut up, hajwala game". Off both lists, still
defined: Physics Raw, Physics Grip, Physics Hajwala (`ArcadeFeels.order`) and
Hajwala Game, Cut-Up, Street Racer, City Grip (`ClipModes.order`). No mode is
called City Drift. Left: six feels (Main, Wide, Snappy, Old Tyres, Hajwala
Control, Hajwala Quick) and seven recordings' modes (Kit Tap, Kit Tap Whip,
Kit Tap Calm, Kit Hold, Kit Glide, Kit Spin, Kit Hajwala).

Then: "lets narrow it down to 3: hajwala control, kit tap. and then the kit
button with the a chasis". `ArcadeFeels.order` is Hajwala Control alone and
`ClipModes.order` Kit Tap alone (the rest in `ClipModes.parked`, the other
feels still defined): one blue button in each top corner, the red KIT between.
An unpicked car used to drive on the feel Main, which now has no button, so
the buttons start the car on Hajwala Control (`ModeButtons.startOnFirst`);
Kit Tap switched off lands back on it. Off, an unpicked car is on Main again
with nothing lit.

**The drive menu (2026-12-14).** The three are now a player's choice, named
for the moves (the owner: "switch taakmees and tanteel"): `Shared
.DriveChoices`, client `DriveMenu`, the top row's DRIVE button; UI_SYSTEM.md
"The drive menu" has the layouts and what was read. Each drive's picture
(the road, the car, the marks and smoke, how fast the road runs under the
car (`speed`), and each move's `period`, swing and nose angle) is
`DriveChoices.demo`; a page's frame is `DriveChoices.page`. Since that
night the picture has a camera (`demo.cam`: more `follow` and the road goes
across further after the car, more `lag` and later; `ride` is how far the
car runs ahead while it grips), thrown soft smoke (`demo.smoke`: `alpha`
down for thicker, `throw` for how far back it goes), a cabin that leans
(`car.roll`), scrub in the sand (`demo.scrub`) and a road speed for each
move (`speed`); the three layouts from the generated concepts have their
sizes in `DriveChoices.tabs`, `.thirds` (`lean`, degrees) and `.slider`. Each has a `size`, the most its panel may be (reference pixels, in the page's middle): lower it for a smaller menu, and mind the words (`name`, `arabic`, `about`) still fit.

| Menu name | Is | Set by |
|---|---|---|
| TANTEEL · تنطيل | the feel Hajwala Control on our own car | `DriftStyle.setDrive("control")` |
| TAKHMEES · تخميس | the recordings' mode Kit Tap over it | `DriftStyle.setDrive("control", "kitTap")` |
| HAJWALA · هجولة | the A-Chassis kit car, 1.6 Swing, with TUNE | `KitCar.pick("loose16Swing")` |

A car starts on `DriveChoices.start` (Tanteel). The test switches are gone:
the corner buttons (`ModePick`, `ModeButtons`, deleted), the kit row
(`KitTune.pick.on = false`; true draws it again to try a parked car), the
KIT, DRIFT and CLIPS tabs and the Z key. Which is easier was not measured:
the names follow how the two were built, not a comparison run.

Checked in the emulator by taps: the row reads 1.6 SWING, MY CAR; the built
car's tyres read 0.32 and its tune 69; TUNE opens on REAR GRIP 0.32, FRONT
WEIGHT 69%, ARROW BITE +2. Not driven, no replay run on it.

### Taking the kit car without the change being seen (2026-12-14)

The owner: "when i select that mode can you do anything to make the
transfer of cars more seemless/quick so the user doesnt notice its a
different car kind of". Before, the kit car was built 9 m ahead of yours
while you stood beside your car, and coming back put you in your own car
where you had left it.

**What happens now** (server `KitCar` `prepare` and `switch`, numbers in
`KitTune.swap`):

- **Built out of sight, early.** As the drive menu opens the client asks
  for the kit car (client `KitCar.ready`); it is built and held `underM`
  (12 m) under the road beneath your car, and dressed there. You stay in
  your own car. BACK without taking it destroys it.
- **One step.** On DRIVE your own car goes under the road (held there; the
  re-park depth is 30 m) and the kit car is put where it stood, at its
  speed (`keepSpeed`). Coming back is the same the other way: your own car
  comes up where the kit car stands.
- **Speed is set by the driver's client.** The client has the car from the
  moment you sit and starts it from standing; the server leaves the speed
  on the car (`EnterSpeed`) and the client sets it until it shows
  (`keepForS`, `keepTook`). Slower than `keepOverMs` it starts at rest.

Measured in Play (emulator, harness and the menu by taps):

| | Before | After |
|---|---|---|
| DRIVE on Hajwala to seated, at rest | 2.82 s (built on the press) | 0.22 to 0.35 s |
| Where the kit car is | 9 m ahead | where yours stood (driver 0.27 studs off) |
| Back to your own car, at rest | where you left it | where the kit car stands, 0.16 to 0.35 s |
| Rolling at 70 km/h into the kit car | starts at rest | 46 km/h after 0.3 s |
| Rolling at 42 km/h back to your own | parked car | 41 km/h after 0.6 s |

- **Still seen:** the driver is out of a seat for about 0.08 s, and at
  speed jumps 6 to 10 studs to catch the car; the camera and the dash
  change to the kit's. Not judged by eye.
- **Knobs:** `underM` (lower hides it more surely, must stay above 30);
  `keepSpeed` false starts every swap at rest.

**2026-12-15.** The owner: "can u make arrow bite default at +2.5": 1.6
Swing's `counterSteer.againstExtraDeg` is 2.5 (3 before), and the ARROW BITE
slider steps by a half degree (`KitTune.sliders.items`, 1 before) so it can
show and return to it. Not driven or measured by me.

**The same day, later.** The owner: "make default tune 0.36 rear grpi, 72%
front weight, +3 arrow bite": 1.6 Swing's `WeightDist` is 72 (70 before;
the other two were already so). And of the TUNE panel: "it jsut like spawns
the chasis in with no body i think". A change on the panel builds the car
again, and since the swap above it is built from your own car while that
waits under the road, where `shapeOf` found no ground under it and gave no
shape: no box and no look of ours. It now takes the road from how the car
was put away. The bare chassis was not reproduced before the fix; after it,
measured in Play: the rebuilt car has its look (`DressFrom` set, 20 body
parts seen) and the panel's number (`WeightDist` 60 asked, 60 read); you
drive the old car on for 2.9 s while the new one is built under the road,
then are out of a seat 0.14 s and 1.03 studs from where you were. Sent by
the remote as the panel sends it, not by moving a slider.

### The TUNE panel in the UI's look (2026-12-14)

The owner: "improve the tuning menu for the a chasis a lot to match the
rest of the settings". It was a flat dark box of plain bars, and every move
of the rear or front bar built the car again (about 2.9 s each).

- **Drawn with the UI kit** (client `KitSliders`): the kit's panel, TUNE as
  its title, each number a row of its name and its value in gold over an
  amber rail with a cream knob, - and + either side for single steps, a
  tick on the rail at the car's own number.
- **APPLY.** Rear grip and front weight build the car again, so they wait
  for APPLY (orange once something is waiting): one build for both. Arrow
  bite is felt as it is let go (`live` on its item in `KitTune.sliders`).
- **RESET** puts the three back to the car's own numbers (APPLY still
  sends the two that build).
- **Sizes** in `KitTune.sliders`, reference pixels: `top`, `width`, `head`,
  `row`, `step` (a - or +: 44), `rail`, `thumb`.

Checked in the emulator by taps (five captures): the panel is 302 by 247 px
on the 381 px tall screen; + twice on rear grip then APPLY rebuilt the car
at 0.38 with its body; a drag took front weight to 46%; RESET read 0.36,
72%, +3 with both buttons off again; 0 errors. Not checked: a finger's drag
on a real phone, and how the changed numbers drive.

**Layouts.** The owner, the same message: "remove layouts 7 and onwards for
now": posters, gate, tiles, list, steps and detail are off the LAYOUT
button (`DriveChoices.parked`); the button reads 1/6. Their code stays.

### The kit car wears your number plates (2026-12-14)

The owner: "where are the plates at on the a chasis car? doesnt seem to be
there". The kit car's look is a copy of our car's `Body` folder, and the plates
are not in it: client `CarPlates` builds them in a `Plates` folder beside the
body, so the copy left them behind. Client `KitCar`'s `dress` now copies that
folder's parts too (`wearPlates`), welded to the kit's seat at the same place
on the car, and takes them again when our car's `Plate` attribute changes or
its plates are built again. No numbers to tune.

Measured in the emulator on the Kamri wearing the Kamri SE's plate spots (the
Kamri itself has none in `CarPlateMounts`, so it shows no plate on either
car): both plates on the kit car, 0.000 studs from their place on our car,
each with its drawing; built again on our car under the road, both copies were
replaced, 0.001 studs off; 0 client errors.

### Natl on Takhmees and Hajwala (2026-12-15)

The owner: "see if you are able ot make natl possible for the other 2 modes
(medium and pro) as they dont seem to have it". Only Tanteel had it: natl is
the controller in `Shared.VehicleSim.TwoWheel` (`CarConfig.twoWheel`), and it
was stepped only by the tyre drive. Takhmees runs on Roblox's own wheels
(`VehicleSim.physicalStep`, which returned before step 7), and Hajwala's car
is the A-Chassis kit, which no sim of ours steps (and `KitHud` told the HUD
`natlOff`, so its NATL buttons never showed). Both now step the same
controller with the same numbers; the keys are the same (Q / E, the phone's
NATL pair).

Measured with the harness at 120 km/h, a 0.12 s tap of the lean key, no
steering. "One tap" is a single tap; "taps" is one every 1.5 s for 7 to 8 s.

| | Tanteel (as it was) | Takhmees | Hajwala |
|---|---|---|---|
| Before | lifts | nothing | nothing, no NATL buttons |
| One tap: peak roll | 38 | 36 to 37 | 38 |
| One tap: time above 25 degrees | 0.8 s | 2.6 to 2.8 s | 2.7 s |
| One tap: down by | 4 s | 4.5 to 5.5 s | 4 s |
| Taps: time above 25 degrees | 5.9 of 9 s | 6.2 of 7 s | 6.1 of 8 s |
| Taps: heading wander, arrows off | 30 over 9 s | within 3 | 13 over 8 s |
| Arrow away from the lean, 1.5 s: peak roll | 62 | 41 to 44 | 41 to 42 |
| Arrow toward the lean, 1.5 s: lowest roll | 3 to 6 | 1 to 14 | 0 (down, up again on the next tap) |
| Other key held: down in | not run | not run | 1 s |

What each needed beyond the controller:

- **Takhmees** (`physicalStep`): the body the controller is told about is
  the chassis and the two wheels it carries up (each wheel is its own
  assembly there). Three things of its own:
  - The steering on two wheels is the tyre drive's (`twoWheel.steerScale`,
    `steerAwayScale`), and away from the lean it is also held to
    `physical.natlAwayG` (0.2 g of sideways pull at the speed the car is
    doing). Without that an arrow held away from the lean at 140 km/h yawed
    the car 88 deg/s and laid it on its side (roll 90); with it the peak is
    41 to 44. Higher = turns away harder and nearer to going over.
  - `physical.natlYawDampFree` (1,000 Nm per deg/s) holds the nose with the
    arrows let go; an arrow held blends back to `twoWheel.yawDamping` (250).
    At 250 alone a lift onto the left wheels swung the nose 20 to 34 degrees
    about 2.5 s in and the car came down. Higher = straighter hands off.
  - Nothing else: the lift, the hold, the taps and the landing are the
    controller's as they are.
- **Hajwala** (client `KitNatl`, numbers in `KitTune.natl`): the controller
  is stepped on the kit car's body and its roll torque is laid on the car by
  a `Torque` of ours on the seat; the drive stays the kit's.
  - The controller's numbers are scaled to the body: torques by this car's
    (weight x half track) over our car's, dampers by that over how much
    faster it swings. On 1.6 Swing: 0.76 and 0.99.
  - The kit holds its cars up against most of `workspace.Gravity` (its
    `#GRAVCOMP` forces: 8,436 of the body's 10,262), so the body falls at
    34.9 studs/s2, which is our cars' 9.81 m/s2. Scaled to all of gravity
    the lift threw the car to 55 degrees in 0.2 s.
  - `weight` (1.8) and `comHeight` (0.585) fit the reckoned body to the
    measured one. The car held at each angle at a standstill, the torque it
    took: 9,201 at 3.7 degrees, 8,092 at 18.5, 6,654 at 31.5, 5,781 at 38.1,
    3,765 at 51.5, 2,650 at 58.2, which is 3,294 x (2.85 cos - 0.79 sin).
    Reckoned from the parts alone (1,825 and 1.35) the lift (6,300) never
    got the wheels up and the hold dropped the car from 42 degrees in under
    a second. Another kit's car would want its own two numbers.
  - `steerToward` (0.3 of the kit's lock) and `awayG` (0.2) hold the kit's
    steering gyros while the car is up, and what `KitCounterSteer` adds to
    them. At the whole lock an arrow away from the lean yawed the car 54
    deg/s and put it on its side.
  - `torque`, `damping`, `yaw`, `lift`: plain multipliers on top of the
    rule, all 1. Studio only: the player's attribute `KitNatlLab`, JSON of
    any of those and of `weight`, `comHeight`, `steerToward`, `awayG`,
    `over` (controller fields as they are), is laid over them at once;
    `DbgKitNatl` reads the controller's mode.

Not done, and not checked:

- Steering toward the lean mostly brings either car down within 1.5 s
  instead of turning it (Tanteel dips to 3 to 6 degrees and turns 44).
  Takhmees' tyres are 0.41 and cannot carry a turn up there.
- (Since hajwala-main, 2026-12-15: natl scores in the kit car and its
  camera frames two wheels as ours does; "Natl in the Hajwala car
  polished" below.)
- Nothing was looked at: no captures, not driven by hand, not on a phone.
  The kit car's drawn wheels and smoke on two wheels are unseen.
- The feel is the owner's: `CarConfig.twoWheel` moves all three drives at
  once; `KitTune.natl.torque` / `damping` / `lift` move Hajwala alone.

### TUNE in Settings (2026-12-15)

The kit car's three numbers can also be set in Settings: DRIVING, then TUNE,
which is there while the drive is HAJWALA (UI_SYSTEM.md "Settings overhauled",
"The DRIVING sheet"). It reads and sets the same numbers as the TUNE panel
(client `KitCar.tuning()`), by the same rules: rear grip and front weight on
APPLY, arrow bite at once, RESET back to the car's own. The three drives can
be taken there too.

### The end of a swing: CATCH, four to choose from (2026-12-15)

The owner: "at the end of the swing when it reaches kind of the end and
pulls back, it feel like its a hard stop and quickly pulls back, not so
fluid"; arrow bite at 0 did not change it; then "implement solutions and let
me cycle through them", "do the 3 sepperately". The drive menu's title row
has a CATCH button (`KitTune.catch`, LocalPlayer attribute `KitCatch`); it
works on the kit car (HAJWALA) only. `choosing = false` hides it and `pick`
is the one kept.

Measured on 1.6 Swing with the harness: gas held, at 150 km/h right 0.7 s,
left 0.7 s, right 0.7 s, then hands off; read from the last arrow's release.
Two runs each. The weave does not repeat well (in some runs the slide had
already closed by the release, marked "none"), and the car leaves the road
sideways by 120 to 220 studs, so read these as a direction, not a spec.

| CATCH | What it changes | Slide at release | Fastest closing | Past straight the other way |
|---|---|---|---|---|
| 1 as is | nothing | 45, 53 deg | 108, 109 deg/s | 14, 15 deg |
| 2 ease | hands off and closing: the wheels counter-steer 0.45 of now, at 50 deg/s | 29 deg, none | 59 deg/s | 2 deg |
| 3 cap | closing no faster than angle / 0.6 s + 12 deg/s (36 under an arrow), nothing within 3 deg of straight | 40 deg, none | 65 deg/s | 1 deg |
| 4 front | front tyres 0.75 in place of 1.0 (the car is built again) | none, 84 deg | 184 deg/s | 51 deg |

What the as-is car does: a 45 to 53 degree slide closes at up to 109 deg/s,
goes 14 to 15 degrees past straight, and comes back. On `cap` the closing
runs 62, 58, 45, 34 deg/s and then stops at straight.

Knobs (`KitTune.catch.variants`): `closeGain` lower = slower back and deeper
swings; `rateDegS` lower = lazier wheels; `paceS` higher = slower back;
`paceFloorDegS` higher = brisker last few degrees; `paceStrength` higher =
the limit held more firmly (14 let a 18 degree slide close at 77 deg/s
against a limit of 42; 40 holds it); `frontGrip`.

Tried and taken out: a limit on how hard the swing turns round (70 deg/s2)
with `cap`; the weave then opened no slide at all.

Not checked: not hand-driven, not on a phone, no captures; `front` in its
second run swung to 84 degrees and back, so it may be worse, not better.

#### Second round: the far end of the swing (2026-12-15, later)

The owner: "none of those really solved the issue", with a recording (about
100 km/h, CATCH 2). Stepped frame by frame it shows the stop is at the far
end, not at straight: after an arrow one way, the opposite arrow is held;
the car whips to broadside in about 0.4 s, stands at that one angle for
about 0.9 s with the arrow still held, and is straight again 0.4 s later.
The first round worked only on the way back with the arrows released.

Measured as is (112 km/h, gas held, arrows 1.3 s each way): a slide opening
at 140 to 155 deg/s is still opening at 113 at 84 degrees and stopped at 94,
113 deg/s to nothing in 0.2 s. Another swing: 99 deg/s at 87 degrees,
stopped at 111 in 0.35 s. Shallow ones stop the same way (40 deg/s to
nothing in 0.13 s at 51 degrees).

CATCH now steps five (`KitTune.catch`); ease, cap and front are off the
button, in `KitTune.catch.parked`. All work on the car's turning, arrow held
or not.

| CATCH | What it does | Numbers |
|---|---|---|
| 1 as is | nothing | |
| 2 soft | a slide opens no faster than what is left to 95 degrees over 0.45 s | `holdDeg`, `holdEaseS` |
| 3 softer | the same over 0.8 s | |
| 4 slow back | a slide closes no faster than its angle / 0.5 s + 50 deg/s under an arrow (25 released) | `paceS`, `paceFloorHeldDegS`, `paceFloorDegS` |
| 5 both | 2 and 4 | |

Seen once on `softer`: a slide opening at 101 deg/s at 35 degrees ran 97,
85, 59, 56, 72, 37, 21, 11 deg/s over the next 0.8 s and stood at 74.

There is no before and after table: the same arrows gave a 21, a 54 and a
111 degree swing and a full spin in different runs of the as-is car, so the
harness cannot compare the options on this car. `slow back` and `both` were
not run at all. Knobs: `holdEaseS` higher = slower from earlier; `holdDeg`
lower = a shallower swing (below about 90 it becomes a limit of its own);
`paceS` higher and the floors lower = slower back.

Tried and taken out: a limit on how fast an opening slide may lose its
turning speed (220 and 130 deg/s2, the lost speed given back): the tyres
took it straight back and the swing still stopped at 230 to 300 deg/s2.

#### `softer` picked; 360s given back (2026-12-15, later still)

The owner: "ok 3 is the best. only issue now is that its way harder to do
those 360s". `KitTune.catch.pick = 3`; the button stays.

Measured (112 km/h, gas held, left 0.6 s then right held 3 s):

| | As is | `softer` before | `softer` after |
|---|---|---|---|
| The car turns | 382 deg (251 in another run, still turning) | stands at 91 deg of slide | 381 deg |

The ease now takes nothing while an arrow is held the way the car is
turning, or once a slide is past `holdDeg` (95). An arrow against the slide,
or none, is eased as before. About one run in three of this input opens no
slide at all on any setting, as is included (the front tyres spinning under
power at the gear change is my guess, not measured).

The owner's picture of a rear wheel hanging under its arch was not
reproduced: with `softer` stopping a 150 deg/s spin at 95 degrees the kit's
wheels stay within 0.14 studs of their place in the body and the body within
1.4 degrees of pitch, the same as as-is. The drawn wheel copies the kit
wheel's height in the body (client `KitCar` `drawWheels`), so a wheel that
low means the kit's rear was off the ground. Open.

CATCH narrowed to two the same day (the owner: "narrow down to as is and
catch 3"): 1 as is, 2 softer (the pick). soft, slow back and both joined
ease, cap and front in `KitTune.catch.parked`.

### The kit camera's turn: CAM, quick or lazy (2026-12-15)

The owner, of the other game's camera: "how is it so smooth and stuff. is it
some inbuilt mechanic". Read off its clip
(`ScreenRecording_12-13-2026 15-53-40`, 22.5 to 27 s, frame by frame): the
car stays on one spot of the screen; through a two second slide with the
nose 60 to 90 degrees round the view turned about 17 degrees, and went on
turning for a second after the car was straight (about 2 s to catch up, a
rate near 0.5 1/s); nothing zooms, widens or shakes with speed. Ours turned
to the travel at 3 1/s. Whether theirs is Roblox's own vehicle camera is not
settled: theirs tilts down 29 degrees (Roblox's rests at 18), and Roblox's
on our kit chased the nose (the table above, 2026-12-13).

The drive menu's CAM button (`KitTune.cameraFollow`, attribute `KitCam`)
steps the rate; `pick` is the one kept.

Measured (112 km/h, gas held, left 0.6 s, right 1.2 s, left 1.2 s; two runs
each; the car's nose swung 80 to 160 degrees):

| CAM | Rate | Travel swung over | View swung over | View turned in all | Car off the screen's middle |
|---|---|---|---|---|---|
| 1 quick | 3 | 25, 28 deg | 20, 25 deg | 45, 35 deg | 4, 5 px of 750 |
| 2 lazy | 0.6 | 28, 21 deg | 13, 5 deg | 17, 14 deg | 7, 6 px |

Lower rate = lazier. Not looked at: no captures, not on a phone. The chase
view has no pull-back or widening with speed to take out (checked in client
`KitCamera`: the distance and the field of view are fixed).

The owner the same day: "ok quick is better - only thing is when i do a 360
the camera turns a slight bit then resets". `cameraFollow.pick = 1`, the CAM
button off (`choosing = false`; lazy kept). The 360: the view left the
travel for the car's nose whenever the nose was more than 120 degrees off it
(the rule for backing up), then came back. Now that takes
`camera.reverseSeconds` of going backwards without a break. Measured with
1.2 s (112 km/h, left 0.6 s then right held): the nose backwards for 0.40
and 0.87 s, the view within 6 degrees of the travel throughout. Set to 2
after, for slower spins; 2 was not run. No before number was taken.

### ARROW BITE to +4 and on APPLY; CATCH settled (2026-12-15)

(CATCH itself was removed 2026-12-23: "The kit car's jerk and its two walls".)

The owner: "make max arrow bite 4", "make it so u have to click apply for
the arrow bite tune to apply as well", "narrow to catch 2".

- `KitTune.sliders` ARROW BITE: 0 to +4 in half steps (it went to +15), and
  no longer `live`: like REAR GRIP and FRONT WEIGHT it lights APPLY and goes
  to the car when APPLY is pressed, in the TUNE panel and in Settings' TUNE
  page. APPLY with only the bite changed does not build the car again.
- `KitTune.catch`: `choosing = false`, so the CATCH button is off the drive
  menu and the car has `softer` (`pick = 2`). As is and the parked ones are
  still in the table.

Checked by the type check only; not opened in Play.

### Our own cars lay the kit car's smoke (2026-12-15)

The owner: "make the tiresmoke for my other 2 modes be more like the hajwala
mode". `CarConfig.effects.smokeStyle = "kit"` (client `TireSmoke`);
`"layers"` gives our four layers back. Sand and dirt dust is unchanged.

The kit's road smoke, read off its `Smoke_road` emitter in Play, against
ours:

| | Kit car (now ours too, `smokeKit`) | Our layers |
|---|---|---|
| Texture | Roblox's built-in soft puff | the wispy volcano texture |
| Size | 0.87 studs at birth to 10 (0.24 to 2.8 m) | trail 0.5 to 2 m, billow to 3.7, haze to 5.2 |
| Life | 1 to 5 s | trail 0.9 to 1.4 s (haze longer) |
| Each puff | four fifths clear | trail about half clear |
| Movement | none of its own; keeps the car's speed and loses it (drag 3) | barely thrown, rises slowly |
| Light | the scene's, wholly | a quarter the scene's, brightened 1.5 |
| Amount | 100 a second from a tyre deep in a slide (none at a 30 degree slide, full from about 60) | by distance travelled |
| Tyres | rear only on the road | all four |

Ours gives `smokeKit.rate` (100 a second) times our own smoke level, so it
starts in shallower slides than the kit's does; `power` above 1 holds it
back to deeper ones. `rearOnly = false` smokes the fronts too. Other
players' cars are drawn the same way.

Checked: the emitter is on all four wheels with the kit's numbers, both
drives slid with the harness (TANTEEL to 53 degrees, TAKHMEES round to 180)
with 0 errors. Not looked at: no captures, so how it reads beside the kit
car's is unseen; frame time on a phone not measured (up to 100 puffs a
second a rear tyre living up to 5 s, as the kit car already lays).

#### Bigger and more diffused, a little from the fronts, and the kit's sand cloud (2026-12-15, later)

The owner: "make it more bigger kind of and diffused", "the front wheels can
have smoke but just left" (read as "less"), "aim to replicate the sand tire
smoke effect also". All in `CarConfig.effects.smokeKit`.

| | Kit car | Ours now | Knob |
|---|---|---|---|
| Road puff size | 0.87 to 10 studs | 1.22 to 14 | `sizeScale` 1.4 |
| Road puff at birth | 0.8 clear | 0.86 clear | `transparency` |
| Road puff's own drift | none | up to 3 studs/s, any way | `speedStuds`, `spreadDeg` |
| Front tyres on the road | none | 0.35 of the rears' | `frontShare` (0: none) |

The sand cloud (`smokeKit.sand`), in place of our dust on sand and dirt. The
kit's, read off its `Smoke_sand` in Play: the same puff in a sand colour
(207, 203, 167), 1.13 to 10 studs, 0.3 clear at birth (the road's is 0.8, so
far thicker), from all four tyres; 100 a second from a driven tyre as soon
as it pulls and from every tyre above about 55 km/h driving straight (the
rears began between 48 and 59 km/h).

Ours, measured with the harness, gas held from a stop, puffs a second from
each tyre:

| | 1 km/h | 33 | 63 | 95 and up |
|---|---|---|---|---|
| On sand (x = 160) | 0 | 44 | 99 | 100 |
| On asphalt (x = 60) | 0 | 0 | 0 | 0 |

`sand.fromKmh` / `fullKmh` (10 / 55) set where it starts and is full; a
spinning or sliding tyre gives it at any speed through our own dust level.
The strip at the road's middle (x = 0) is Ground, and clouds as sand does.
0 errors. Not looked at: no captures; frame time on a phone not measured,
and the sand cloud is the heaviest of these (four tyres, 100 a second each,
thick puffs living up to 5 s).

#### Old and new together: `smokeStyle = "blend"` (2026-12-15, later still)

The owner, of "kit" made bigger: "still not great and doesnt look natural
try to combine old with new". `"blend"` (now the setting; `"kit"` and
`"layers"` are still there):

- our four layers exactly as they were (trail, wisp, billow, haze), all four
  tyres, by our own rules;
- behind them the kit's big cloud (`smokeKit`: 1.22 to 14 studs, living 1 to
  5 s, hanging where it was left) at `smokeBlend.cloudShare` 0.3 of its rate
  (30 a second from a rear tyre at full, 10.5 from a front), drawn our way:
  our wispy texture, colours and light (a quarter the scene's, brightened
  1.5) in place of the kit's round puff lit wholly by the sunset; 0.88 clear
  at birth; no drift any way, a slow climb (`riseStuds` 1.5);
- on sand our own dust as it was, and the kit's sand cloud at `sandShare`
  0.35 of its rate, 0.6 clear at birth (the kit: 0.3), by our dust level
  only.

Measured with the harness at 90 km/h: on sand driving straight the sand
cloud gives 8 a second a tyre and our dust 7; sliding to 52 degrees, 35 and
33. On asphalt driving straight, 0 and 0. 0 errors. Why the kit's look read
as unnatural is my reading, not something the owner said. Not looked at: no
captures; frame time on a phone not measured.

#### One cloud a tyre: `smokeStyle = "one"` (2026-12-15, after "blend")

The owner, of "blend": "no dont overlap them just improve it using parts
from each. the effect from the a chasis one". `"one"` (now the setting;
`"blend"`, `"kit"` and `"layers"` are still there) lays a single cloud from
each tyre and none of our four layers:

| Part | Taken from | Value |
|---|---|---|
| Growth | the kit (`smokeKit`, `sizeScale` 1.4) | 1.22 to 14 studs |
| Life | the kit | 1 to 5 s |
| Movement | the kit | none of its own; keeps the car's speed and loses it (drag 3) |
| Amount | the kit's 100 a second at full, by our smoke level | fronts at `frontShare` 0.35 |
| Texture, colours | ours | the wispy texture, `smokeColor` to `smokeColorEnd` |
| Light | ours | a quarter the scene's, brightened 1.5 |
| Climb | ours | `smokeOne.riseStuds` 1 stud/s2 |
| Clear at birth | the kit's | `smokeOne.cloudClear` 0.8 |

On sand: the kit's sand cloud alone (our dust off), by speed from all four
tyres as the kit lays it, in the colour of the ground under the tyre as our
dust was, `smokeOne.sandClear` 0.45 at birth (the kit: 0.3).

Measured with the harness at 90 km/h: on sand driving straight 100 a second
a tyre, our old dust 0; on asphalt driving straight 0. In the asphalt slide
(to 52 degrees) the car crossed the Ground strip at the road's middle, so
its 44 a second while the seat was still over asphalt is not a clean
asphalt number. 0 errors. That the layers lay nothing is from the code, not
counted. Not looked at: no captures; frame time on a phone not measured.

`smokeOne.amount = 0.7` (2026-12-15, the owner: "turn the overall volume of
smoke down a bit more"): "one" lays this share of the kit's rate on road and
sand alike, so 70 a second from a rear tyre at full (it was 100), 24.5 from
a front, 70 from each tyre on sand at speed. Type checked only; not run in
Play.

### Hajwala's defaults 0.28 / 68 / +1.5, and no key stops its engine (2026-12-15)

The owner: "make default values for hajwala rear:0.28, front : 68 , bite
1.5" and "for hajwala make sure pressing e doesnt turn the engine off".

| 1.6 Swing (`KitTune.modes.loose16Swing`) | Before | Now |
|---|---|---|
| Rear grip (`tires.RMaxFriction`) | 0.36 | 0.28 |
| Front weight (`tune.WeightDist`) | 72 | 68 |
| Arrow bite (`counterSteer.againstExtraDeg`) | +2.5 | +1.5 |

The TUNE sliders start from these and RESET returns to them. How it drives
on them is not measured: the owner's numbers, their call.

The engine: E was pressed for real in Play, standing and at speed with the
gas held, and the engine stayed on each time (it is the natl key; it is
also the kit's shift up, which does nothing in its automatic). The kit key
that does stop the engine is F, beside it: the kit's Ignition script
switches the engine off on F (B on a gamepad) and wants a hold to start it
again. `KitTune.ignitionKey = false` has server `KitCar` switch that script
off on our kit cars (stock ones keep it). After it, with F then E pressed:
engine on, 0 errors.

### The kit camera keeps its dragged height (2026-12-15)

The owner: "i know it recenters but it should not recenter hieght
placement". Driving forwards the dragged view still eases back behind the
car (`lookHome*`), but only its turn: the height it was dragged to stays
(`KitTune.camera.lookHomeHeight = false`; true eases the height home too,
as before). Client `FreeLook.setStayHome` takes it. Type checked only; not
run in Play.

### The garage and the dealership from the kit car (2026-12-15)

The owner: "when in hajwala mode, why cant i customize the car or go to the
dealership? it makes me get out first". Why: the kit car is not the
player's own car, and `GarageView.visit` answered anyone seated in another
car with "Get out of the car first."

Now a visit from the kit car gives the player's own car back, goes in with
it, and takes the kit car again on the way out (`GarageView.setKit`, handed
in by the client's start: the garage cannot require `KitCar`). The own car
has to have been driven 0.6 s (`KIT_SETTLE_S`, since gone: see "The kit car
kept through a garage or dealership visit") before the garage takes it:
asked at once, the server parked the car at the garage and its swap back
then sat the player in it again, with no garage (seen in Play).

Run in Play from the kit car: CARS, CUSTOMIZE: the garage opened; BACK: in
the kit car again outside the garage, engine on. The dealership goes
through the same `visit` and was not run. One error in the log each time
the kit car is left, from the kit's own script ("#GRAVCOMP is not a valid
member of Part"); whether it was there before this change was not checked.

#### Both changes of car behind the black (2026-12-15, later)

The owner, of the change of car in plain sight: "why does it transfer me in
and out of the other car for both dealership and custom garage??? it makes
no sense". The garage's own black fade now comes first on the way in, and
on the way out it stays until the kit car is under the player again; the
kit car is made ready as the leave begins (`KitCar.ready`).

Logged in Play (CARS, CUSTOMIZE from the kit car, then BACK), the seat and
the fade each frame:

| | Seat changes | Screen then |
|---|---|---|
| In | kit car to own car at 0.9 to 1.0 s, out of it at 1.7 s | fully black from 0.8 s, clearing from 2.2 s |
| Out | into own car at 11.4 s, kit car at 14.0 s | fully black from 11.3 s, clearing from 14.7 s |

The black on the way out lasts 3.6 s (4.8 s before the kit car was made
ready early); how long it lasts from our own car was not measured. 0
errors. The dealership uses the same path and was not run.

`GarageConfig.kitFadeOutSeconds = 0.4` (2026-12-15, the owner: "make the
black screen inbetween fade out a tiny tiny bit better"): the black clears
over the kit car in 0.4 s, eased at both ends, after a visit made from it;
every other garage fade is still 0.2 s. Type checked only; not run in Play.

### Hajwala is the starting drive (2026-12-15)

The owner: "can you make the default/strarting mode the hajwala mode".
`DriveChoices.start = "hajwala"` ("tanteel" before); `startOwn = "tanteel"`
is what the player's own car is on under it, and where the place has no
kit. The kit car is taken once a session, the first time the player's own
car is driven (client `DriveMenu.takeStart`, from the client's DriveStart),
so a drive picked afterwards on the menu stays picked.

In Play from the welcome's skip: in the own car at 0.3 s, in the kit car at
3.3 s, engine on, 0 errors. That change of car is in plain sight (about 3 s
in the own car first, while the server builds the kit car). Not run:
picking TANTEEL afterwards and getting in and out of the car.

#### The kit car driven through the garage door (2026-12-15)

The owner: "physically driving into the garage with hajwala mode doesnt
work". The doorway was watched only for the player's own car
(`watchDriveIn`); it now watches the kit car's seat too and makes the same
visit as CUSTOMIZE. Driven in with the harness (gas held from 46 studs
out): the door reached at 2.2 s, fully black at 2.3 s, own car under the
player 2.6 to 3.4 s behind the black, the garage up at 3.8 s. The kit's own
"#GRAVCOMP is not a valid member of Part" error was logged once as the kit
car was left (it is not in the runs where the kit car is only entered).

#### The start into the kit car: no black (2026-12-15)

A black screen from the own car's arrival until the kit car was tried
(3.4 s of black, the time the server takes to build the kit car) and
removed the same day, with its code: the owner, "why is there a black
screen when i click drive for spawning in my car - there shouldnt be". The
start is as it was before: the own car arrives, and the kit car takes its
place where it stands about 3 s later, wearing the same body
(`DriveMenu.takeStart`).

#### The kit car asked for follows the seat (2026-12-15)

The owner: "why can i now not enter the custom garage OR the dealership in
hajwala car". Not reproduced in Studio (the garage and the dealership both
opened from the kit car, standing and at 71 studs/s). The hole found:
client `KitCar` forgot the kit car asked for whenever a seat change into
our own car reached it, also one arriving a moment after the ask (the
start asks the instant the own car is driven), and the garage then
answered "Get out of the car first" from the kit car. Now the seat says
which car it is: in the kit car its `KitMode`; in our own car none, but
only once the last ask is `ASK_SETTLE_S` (6 s) old.

### The kit car as the car you drive (branch hajwala-main, 2026-12-15)

The owner: "if i want to make hajwala my main mode does it make sense to
just redo everything for it", then "ok go head and do just that on a new
branch". Until now the kit car was a guest: the player was seated in the
car of ours first and moved into the kit car after, and moved back through
the car of ours for every garage or dealership visit. Each of those moves
was a place for things to go wrong (the black screens, "Get out of the car
first", the body's height).

Now the server does each change in one step and the player is never seated
in the car of ours unless they pick TANTEEL or TAKHMEES:

- **Spawn** (`CarSpawner.seatFirst`, set by server `KitCar`): the car of
  ours is built and held where it stands, the kit car is built from it, the
  car of ours goes under the road and the player is seated in the kit car.
  A spawn from the kit car (`CarSpawner.spawnAt`) puts the new car where
  the kit car stood.
- **Garage and dealership** (server `GarageService`, `cameBy`): from the
  kit car, `KitCar.giveBack` removes the kit car and stands the car of ours
  there with nobody in it, and the garage parks that. On the way out
  `KitCar.take` builds the kit car from the car as it is now and seats the
  player; the client asks for it to be built as the view starts to close
  (`GarageAction` "ready").
- **Our own drives** are as before: the drive menu asks for the car of ours
  back, and a player who did (`ownByChoice`) spawns in it until they pick
  HAJWALA again.

Removed: the client's `DriveMenu.takeStart`, and `GarageView`'s kit hooks
`leave`, `take`, `ready` with their waits.

| Logged in Play (Kamri, Studio) | Before | Now |
|---|---|---|
| Spawn: seated in the car of ours first | yes, 3.2 s | never |
| Spawn: press to seated in the kit car | 3.9 s | 3.1 s |
| Garage in: tap to garage on screen | 1.9 s | 0.5 s |
| Garage out: black | 3.6 s | 3.7 s |
| Dealership out: black | 3.8 s | 3.5 s |
| Seat changes on a garage round trip | 4 | 1 |
| Errors logged over spawn, garage, dealership | 1 to 2 (the kit's `#GRAVCOMP`) | 0 |

A respawn from the kit car (the car menu's RESPAWN): the new kit car
seated 2.7 s later where the old one stood, one kit car and one car of ours
in the world after; the kit's `#GRAVCOMP` error is logged once there. Our
own drive asked for from the kit car: seated in 0.17 s; the kit car asked
for again: 2.8 s.

Both cars still exist for each player (the car of ours is the body the kit
car copies, and what the garage shows). Not done yet: the wait at a first
spawn (the kit car could be built while the menu is up; the server learns
which car only as the player asks for it, so the client would have to say
ahead), and lights and exhaust flames on the kit car (nothing of ours
drives them there; not looked at in Play). The kit flips itself back over
(its `Tune.AutoFlip` is true; not tried), and the kit camera already takes
our speed shake (`KitCamera`, `SpeedFeel`).

Specs after the branch's changes (Edit, a fresh clone of Shared): 18,858
passed, 16 failed: the 14 known `VehicleRig.spec` ones from the uncommitted
car-rig files, and two in `GarageConfig.spec` (exhaust/tips and
exhaust/flames "frames the exhaust": expected `exhaust`, got `exhaustTips`
and `exhaustFlames`), a spec last changed 2026-10-06 and a config this
branch did not touch there.

#### The kit car kept through a garage or dealership visit (2026-12-15)

The owner, on a phone: "why is there such an extensive paude between
clicking dealership and getting to the dealership now? makes no sense at
all", "remove the black screens also now where they arent needed", "please
test for all these issues".

What took the time was the way out: the kit car was destroyed on the way
in and a new one built for the way out, 2.7 s under the black, with 0.6 s
more to let it drop onto its wheels. Now the car driven in is held under
the road (anchored, its seat shut) and put back (`KitTune.swap.
keepThroughVisit`, server `KitCar` `keep`; `giveBack` calls it, `switch`
finds it as the waiting car). It is used again only while the car of ours
and its look are what it was built from (the key now holds the car's id
and its `Look`; every car a player has is named the same, so the name
told nothing): changed inside, a new one is built as before. The extra
0.6 s is `GarageConfig.kitSettleSeconds`, now 0; the 0.4 s clearing the
owner asked for (`kitFadeOutSeconds`) stays.

Going in, far from the garage: its parts were asked of the server before
the black started, so the tap showed nothing for as long as the network
took (up to `visit.streamSeconds`, 5). The black now starts at the tap and
the ask is made under it. A second fade to a black already there no
longer waits its 0.2 s.

| Timed in Play (Studio, Kamri, tap to clear screen) | Before | Now |
|---|---|---|
| Dealership in, beside the garage, first of a session | 1.1 s | 1.3 s |
| Dealership in, beside the garage, after that | not timed | 0.55 s |
| Dealership in, 4,800 studs away: black starts | 0.35 s | 0.10 s |
| Dealership in, 4,800 studs away: showroom on screen | 1.3 s | 0.7 to 1.4 s |
| Dealership out | 4.2, 4.5 s | 1.05, 1.13 s |
| Garage in | 0.5 s | 0.5 s |
| Garage out | 3.7 s | 1.0 s |
| Garage out after the look changed inside | 3.7 s | 3.6 s |
| Driven in at the door: black to garage on screen | not timed | 0.3 s |

The first figure in each "in" row is one run each and within what two
runs of the same build differ by; nothing was made slower.

After a visit: the same kit car (a mark put on it stayed), its body copy
on it (292 pieces), one kit car in the place, one "Enter car" prompt on
its seat, 0 errors other than the kit's own `#GRAVCOMP` line. Driven by
the harness after two visits: 72 and 69 studs/s at 4 s, a 0.9 s arrow 42
degrees and 82 points / 8 cash, a 1.2 s arrow 67 degrees and 153 / 15
(before the visits: 69 to 72, 36 to 51 degrees). As the black lifts the
car has moved 0.0 to 1.8 studs from where it was put (0.1 to 1.5 studs/s);
once, after a harness drive, 9 studs. `kitSettleSeconds` hides that if it
is wanted back.

A studio wait on a phone's network is not in these numbers: Studio's
server is the same machine.

The first car of a session could be bare (found here, not asked for):
since a spawn goes straight into the kit car, the kit car could reach a
client before the body of the car of ours was mounted there, and the copy
found nothing to copy: the kit's own grey body showed (49 of its parts
drawn, no copy) until a visit built a new car. Client `KitCar` `dress`
now waits for that body (`KitTune.dressWaitS`, 10 s). Checked on one
fresh start after it: 292 pieces, none of the kit's own drawn.

It gave up after those 10 s, for good (2026-12-28, the owner: "sometimes when i
click drive on a car after loading in, only the chasis loads not the car... if i
click respawn then the car actually loads in"). On a slow load the body came
later than that. The copy now waits for the body as long as the car exists, with
the kit's own wheels and springs hidden and the loading indicator up; the 10 s is
only for the look. With every body held back 14 s on purpose:

| | Before | After |
|---|---|---|
| While the body is missing | bare wheels, springs and a box | nothing but the driver, and the loading indicator |
| Once it comes | still bare until a respawn | the car, 0.4 s later |
| A normal spawn | | unchanged: dressed at once |

#### Lamps and the look on the kit car (2026-12-15)

The owner: "make sure the lights work like they did before. also make sure
the customizations are always applied".

Lamps. Our own cars' lamps are set by `CarControls` off our sim, which
does not run on a kit car: nothing set them there, and the copy of the
body was taken once and never lit. Now client `KitLamps` does what
`CarControls` does, off the kit's own values (headlights on at the start
as the car's config says, G or D-pad up switches them, brake lights when
the kit's `Brake` is over `KitTune.lamps.brakeOver`, reverse lights when
its `Gear` is under 0), onto the lamp attributes of the car of ours the
kit car wears, through the same remote (server `CarControls.kitDriven`
lets the kit car's driver set them). `CarLamps` lights that car's lenses
on every client as before, and client `KitCar` copies each lens's state
onto its copy on the kit car whenever a lamp attribute changes.

The look. The copy was taken once, when the kit car arrived: a look
changed later (the store, a TRY ON) did not reach it, and a look still
going on (an exhaust tip's mesh can take a moment) could be missed.
`CarCosmetics` now says when a car's look has been put on
(`CarCosmetics.ready`, `onApplied`); the copy waits for the first, and is
taken again on each one after (`dress`'s `fill`: the old pieces go and
new ones are made in the same step; the tyre smoke blocks and the plates
stay, the first-person cabin is fitted again).

| Checked in Play (Kamri, the copy on the kit car) | Before | Now |
|---|---|---|
| Headlights at the start | off | on (1 of 1 lens lit) |
| Tail lights with the headlights | off | 6 of 6 lit, dim red |
| Braking at 17 studs/s | nothing | 6 of 6, bright red |
| Brake held at a standstill (the kit reverses) | nothing | 4 of 4 reverse lenses, white |
| G | nothing | headlights and tail lights off |
| A look of ten items put on while driving: pieces of the body / of the copy | 123 / 100 | 123 / 123 |
| Copies that differ from their piece in colour or material | not counted | 0 |
| The same after a garage visit | | 123 / 123, 0 |

After the look change: 71 studs/s at 4 s of gas (69 to 72 before), the
eight drawn wheel pieces turning in their arches, four smoke blocks, two
steering wheel welds, 0 errors. The lamp attributes were read on the
server too. Not seen: another player's view (one player in Studio), and
the horn (H), which is still not on the kit car.

Not found: the owner's "there is a 'speed' thing over my own odometer"
after leaving the dealership. In Studio's phone emulator the same things
are drawn before and after a visit, nothing of the kit's with a speed in
it exists since its dials were left off, and the kit's dials stayed
hidden when they were put back on for the test.

#### The kit's replaced plugins left off the car (2026-12-15)

The owner, of the kit car's weight: "havent we removed a lot of the
scripts". We had not: its panels were hidden and its sounds sent to a
silent group, and all of it still ran. 1.6 Swing now drops four of the
kit's plugins as it is built (`dropPlugins` on the mode in `KitTune`):
Sounds (ours play in their place; other players now hear none of the
kit's), Gauges, GForces and Power Graphs (our HUD is drawn). Aerodynamics,
Tires and the Controls Module stay: they are the drive.

| Counted in Play, Kamri, one driver | Before | Now |
|---|---|---|
| Kit car, pieces (without the body copy) | 919 | 715 |
| Kit car, sounds | 36 | 27 |
| Kit car, scripts running | 11 | 6 |
| Kit's dashboard on the driver's screen, pieces | 1,331 | 497 |
| Kit's dashboard, scripts running | 8 | 4 |
| Errors logged over a spawn and six runs | | 0 |

The drive, by the kit's harness on the road (gas held 4 s, the left arrow
held 0.9 s, gas kept on):

| | Before (2 runs) | Now (5 runs) |
|---|---|---|
| Speed at 4 s, studs/s | 69, 69 | 69 to 72 |
| Deepest angle, deg | 48 | 36 to 51 |

The angle moves 15 degrees from run to run with the same build, so this
does not show a change; it cannot show there is none smaller than that.

#### EXIT in the kit car (2026-12-15)

EXIT gave the car of ours back with the player seated in it, on our own
drive, and from then on the server took them for a player who had picked
it. Now it gets the driver out (`KitTune.exit`; the client asks the server
with "out" in place of a mode): they stand by the driver's door, the car
stays where it is with its seat shut to everyone, and a prompt on it
("Enter car", E, the driver alone) seats them again. On a keyboard the
exit key is F, as on our own cars.

Checked in Play: the top row's EXIT left the driver on their feet 1.4 m
outside their seat, the seat shut and the prompt on; E from there seated
them again. The kit logs its `#GRAVCOMP` error as its driver leaves.

#### The drift score in the kit car (2026-12-15)

It read zero: the client scored only what our own sim reported, and the
server sampled only cars of `CarSpawner`'s. Now server `KitCar` hands
`ScoreService` the part to sample as its driver sits (`KitCar.onDriving`,
`ScoreService.setDrivingPart` / `stopPart`): the box that stands where our
chassis does (`KitCar.SCORE_PART`), or the seat on a kit car with no box
(1.6 Swing has none). Client `KitHud` takes the same sample of the same
part (`Scoring.observe`) and steps `ScoreController` with it, so the claim
and the server's figure agree. The rules and the pay are `CarConfig
.scoring`, unchanged.

Driven with the kit's harness on the road (gas held 4 s to 69 studs/s, one
arrow held, gas kept on):

| Arrow held | Deepest angle | Points banked | Cash paid |
|---|---|---|---|
| 0.5 s | 12 deg | none (under `minAngleDeg`) | 0 |
| 0.9 s | 48 deg | 108 | 10 |
| 1.2 s | 68 deg | 180 | 18 |
| 1.6 s (spun to a stop) | 88 deg | dropped, as a spin-out is | 0 |

Before: no result and no cash for any of them.

#### Reverse on the brake, and Q / E no longer shift (2026-12-15)

The owner: holding S does not put the Hajwala car in reverse as it does in the other two drives, and Q and E still shift gears. The kit's automatic has two ways of working and picks one by itself every frame: on a touch screen "Old" (brake held at a stop gives reverse, gas at a stop gives first, the shift keys do nothing), on a keyboard or gamepad "New" (reverse and first only from its shift keys, Q and E). A test fired through the kit's `VirtualInput` from the phone emulator reads as touch, which is why it reversed there.

1.6 Swing's tune now carries `AutoShiftVers = "Old"` (`KitTune.modes.loose16Swing.tune`), so every device gets the touch screen's way. The kit's key for stepping into its Semi and Manual gearboxes, where Q and E shift again, moved to F15 on the keyboard and the gamepad (it was `[` and D-pad up, the headlights' button). Measured in Play with real key presses on a keyboard:

| Keys | Before | Now |
|---|---|---|
| S held at a stop, 4 s | brake on, stays in first, does not move | reverse in 0.5 s, backs up at 30 km/h |
| W held while backing up | (no reverse to leave) | stops, first 1.2 s after the press, 45 studs/s 2.5 s later |
| E, then Q twice, at 50 studs/s | shift up / down | gear stays 1, mode stays Auto |
| S held from 47 studs/s | brakes, stops, stays in first | stops in 2 s, reverse, backs up at 30 km/h |

0 errors. Natl on E / Q was not driven in this test.

#### Natl in the Hajwala car polished (2026-12-15)

The owner: "look into the NATL for hajwala mode and make sure its polished. see what you can do to further possible improve it". Measured first with the harness at 120 km/h, gas held, the lean key tapped 0.12 s (`OvLeanRight` / `OvLeanLeft`), the kit's keys through its `VirtualInput`.

Found working as it should, left alone: one tap lifts to 38 to 40 degrees and holds 2.7 s; taps every 1.5 s keep it up 6.2 to 6.6 of 9 s; either side lifts; the other key brings it down in about 1.3 s; under 90 km/h a tap does nothing (`twoWheel.minLiftSpeedKmh`, the owner's rule for every drive); the drift score pays for it (39 cash for one tap, 115 to 120 for the taps) since the kit car is scored; only the rear tyre on the road smokes, the lifted ones do not. On a keyboard, Q at first gear used to shift the kit into neutral as natl went up; that went with "Reverse on the brake" above.

Changed:

- **The nose with the arrows let go** (`KitTune.natl.yawFree`, 4): held that many times firmer than under an arrow, blended back by how much arrow the kit reads (its `SteerT`), as Takhmees' `physical.natlYawDampFree`. What is left is a steady pull of about 1 degree a second toward the lifted side from driving on one side's tyres, which damping cannot take out (10 was tried: 7 degrees).
- **Coming down with an arrow held** (`KitTune.natl.releaseS`, 0.5 s): the steering held while up (`steerToward`, `awayG`) is let go over that time, each way from where it was, up to the kit's lock and what `KitCounterSteer` adds past it. Before, the front wheels went from 10 to 32 degrees in one frame as the wheels touched.
- **The camera on two wheels** (`KitTune.camera.natlSide` 0.31, `natlRollFollow` 0.35, client `KitCamera`): the chase view moves aside toward the lifted side by 0.31 of its distance back and its horizon follows 0.35 of the roll, blended in and out at `camera.profileBlendRate`, as our own cars' two-wheel camera (`camera.profiles.twoWheel`: 2.5 m aside at 8 m back, 0.35). Before, the kit camera stayed straight behind. Not looked at in a capture. **Turned off the same day** (both 0): the owner, "natl camera, feels wierd.... should be kind of same as if regular"; on two wheels the kit camera is the plain chase view again, as before this change. Raise the two numbers again to bring the framing back.

| 120 km/h, gas held | Before | Now |
|---|---|---|
| Taps every 1.5 s, 9 s, arrows off: heading wander | 12 deg | 9 deg |
| Taps: time above 25 deg | 6.6 s | 6.2 s |
| Up, arrow toward the ground side 1.5 s: wheels' biggest change in one frame as it lands | 21 deg | 5 to 6 deg |
| Same: heading swing after landing, arrow still held | 62 deg | 46 to 61 deg (the held arrow at 140 km/h on four wheels) |
| Camera aside while up | 0 | 7 studs, lifted side |
| Camera horizon while up (car at 33 deg) | 0 | 10 deg |

0 errors.

Left for the owner, the knobs named:

- An arrow toward the lifted side does almost nothing while up at speed: `awayG` (0.2 g) gives 0.2 degrees of wheel at 140 km/h, so the car goes on as with no arrow. Higher = it turns that way, nearer to going over.
- An arrow toward the ground side brings the car down in about 1 s while turning about 8 deg/s (Tanteel dips to 3 to 6 degrees and turns 44): `steerToward` (0.3 of the lock). Lower = it stays up longer and turns less.
- Not seen: the drawn wheels and the camera in a capture, a phone's NATL buttons in the kit car, another player's view.

#### Natl that does not get up no longer takes the steering (2026-12-15)

The owner: "if the natl doesnt actually leave/land then i cant turn". Two causes, both found with the harness:

- The controller (`Shared.VehicleSim.TwoWheel`) left "lifting" only by reaching the balance angle. A lift that did not get there stayed "lifting" for good: a tap at 91 km/h, then slowing to 62, stayed "lifting" on four wheels for over 6 s, and once the car was past 95 km/h again it went up by itself with no tap.
- The kit car's steering was held to its two-wheel angles (`steerToward`, `awayG`) for as long as the controller was lifting or balanced, wheels down or not: through that 6 s the left arrow turned the front wheels 0.8 degrees, not 29. A lift into the inside of a turn that sank back onto four wheels held them the same way.

Now:

- **A lift that is not working is given up** (TwoWheel's new `liftGiveUpSeconds` and `liftMaxSeconds`): it lands when the speed is under `minLiftSpeedKmh`, when all four wheels have stayed down that long into it, or when it has run `liftMaxSeconds`. `CarConfig.twoWheel` has both at 0, which is never, so Tanteel and Takhmees run as before (they have the same controller and the same stuck lift, not measured); the Hajwala car sets 0.9 s and 3 s (`KitTune.natl.over`). A good lift leaves the ground 0.3 to 0.5 s in.
- **The steering is held only while the lifted side's wheels are off the road** (client `KitNatl`), closing to the held angles over `KitTune.natl.engageS` (0.15 s) as they leave and opening over `releaseS` (0.5 s) as they come down.

| 120 km/h unless said | Before | Now |
|---|---|---|
| Tap at 91 km/h, then braked to 62: mode | "lifting" for over 6 s | given up within 0.5 s |
| Same, left arrow held at 63 km/h: front wheels | 0.8 deg | 29 deg |
| Same, back past 95 km/h with no tap | went up by itself | stays down |
| Tap into the inside of a turn, sinks back onto four wheels: front wheels | held at 0.5 deg | free (18 deg on the way back to the arrow), then held once it is up |
| One tap: time above 25 deg | 2.7 s | 2.7 s |
| Taps every 1.5 s: time above 25 deg of 9 s, cash | 6.2 s, 120 | 6.3 s, 122 |

0 errors. Specs: 18,862 passed, the same 16 known failures.

Still by design (`awayG`, above): up on two wheels, the arrow toward the lifted side turns the wheels about 0.1 degrees at 140 km/h, so it can feel as if that arrow does nothing.

### Switching cars no longer shows the plain car first (2026-12-15)

The owner: "when i switch cars for some reason it seems to spawn the non hajwala variant first and then the other one... how does that work". A pick from the car menu built the new car of ours on the road (the plain car, on our own drive) and only then built the kit car from it, which takes the kit about 2.5 to 3 s; the kit car the player was in was taken away first, so they stood on foot beside the plain car until the kit car replaced it.

Now the car of ours is built held under the road, never seen (it is only the body the kit car wears: server `CarSpawner.bodyOnly` / `CarSpawner.hide`, set by server `KitCar`), and the player drives on in the kit car they have until the new one is ready, then the two change places in one step where the old one is, at its speed: the swap a drive taken from the DRIVE menu already made (`KitTune.swap`). If the kit car cannot be built, the car of ours comes up and is driven, as before. Players who picked TANTEEL or TAKHMEES are untouched.

Measured in Studio (re-picking the same car from the kit car, sampled every 0.05 s from the player's view):

| | Before | Now |
|---|---|---|
| Plain car seen on the road | 2.6 s | never |
| On foot, out of any car | 2.9 s | 0.1 s |
| In the new kit car after the pick | 3.5 s | 3.5 s |

The first spawn of a session takes the same path: after it the plain car was found held under the road and the player seated in the kit car; the wait itself (about 3 s on foot) was not timed again. No new errors on the client or the server.

### The garage opened during a car pick (2026-12-15, a bug check of the branch)

Found in a check of the whole branch, asked for by the owner ("can you to another full bug/issue check for this branch"). Since the fix above, the player drives on in the old kit car for the 2 to 3 s a picked car takes to build. Opened in those seconds, the garage parked the car (`KitCar.giveBack`), which cut the spawn off: 5 s later the player sat in the plain car of ours inside the garage, unanchored. Now the garage's drive-in waits for the spawn under its black (`GarageConfig.driveIn.waitSpawnS` = 10, then refused; server `CarSpawner.isSpawning`).

| Garage asked 1 s after a pick | Before | Now |
|---|---|---|
| Garage opens | at once (0.2 s) | after 2.3 s, the new kit car made first |
| 5 s later | seated in the plain car in the garage, unanchored | parked, on foot, kit car kept under the road |
| Drive out | | in the kit car, 0.4 s |
| A garage visit with no pick before it | 0.1 s | 0.1 s |

Also checked, no change needed: first spawn, a pick from the kit car, EXIT then a pick on foot, a death in the kit car (you respawn on foot and the car waits with its Enter car prompt, as our own cars do after a death), TANTEEL and back with picks in each, a garage visit and back. Every kit car wore its full body copy (105 parts); no kit car or car of ours was left behind. Server errors 0. The client logs one error from the kit's own script now and then as a kit car is swapped (`A-Chassis Interface.Tires.Simulated` line 276, `#GRAVCOMP is not a valid member of Part "Collision"`): the kit's tyre script runs one more frame on a car being taken away; nothing is seen. Type check clean on every file the branch touches; specs 18,862 passed, the same 16 known failures.

### Roblox's speed bar over the odometer (2026-12-16)

The owner, on PC and phone: "this speed thing sometimes randomly appears ... over the odometer" (a "Speed" label, a number and a yellow to red bar). It is Roblox's own display for a VehicleSeat, drawn while `HeadsUpDisplay` is on. Our own cars turn it off (`RigBuilder`); the 1.6 kit ships its DriveSeat with it on and turns it off only from its Gauges plugin, one of the kit's dials left off 1.6 Swing on this branch, so whether it showed depended on timing. Server `KitCar` now turns it off on every seat of a kit car as it is built.

| Kit car seat's speed bar | Before | Now |
|---|---|---|
| First spawn, after a car pick, after a garage visit | on (`Kit_AC166` ships it on) | off in all three |

### The kit car's body stood too high over its wheels (2026-12-15)

The owner's picture: the Hajwala car from the side, both wheels hanging
under their arches; "there is still a lot of glitchyness to it".

Cause: server `KitCar.shapeOf` took the road under our car at that instant
as where the body stands, so a car still dropping onto its springs after
spawning (or in the air, or bouncing) gave a body that much too high on
the kit car, for as long as that kit car lived. Since Hajwala became the
starting drive the kit car is taken the moment the own car spawns, which
is when it is highest.

| Kamri, road under the chassis centre | Studs |
|---|---|
| Standing at rest (`VehicleRig.restHeightM`) | 3.58 |
| As the kit car was dressed, before | 4.18 |
| As the kit car is dressed, now | 3.58 |

The body, its box and the driver's place are now taken from the standing
height (`Shape.stand`); where the kit car is put on the road is still the
road under the car (`frame`). After: the lowest large body panel's
underside 0.78 studs over the road (1.52 before), the rear tyre's centre
1.43. Not looked at in a capture. This is very likely the hanging wheel of
the earlier picture too (a kit car taken over a bump); not proven.


## The trim (2026-12-16)

The owner: "definately trim first" and "ok trim all step by step - testing
after each". Everything left over from the drive-feel search was taken out
of `hajwala-main` on branch `trim`, one commit per area. The branch before
it is kept as `backup/hajwala-main-2026-12-16` (and `main` before the merge
as `backup/main-2026-12-16`); the sections above stay as the record of what
each removed piece was and what it measured. The ServerStorage kit models
in the place were left alone.

| Step | What went | Lines removed (added) |
|---|---|---|
| A | The drive menu's old picture versions (`DriveDemoPast`) and its ANIM switch | 2,523 (6) |
| B | The drive menu's 13 parked layouts and its LAYOUT, ICON, MOTION and tick switches; `thirds`, the wheel icon, eased motion and the green tick folded in | 2,029 (56) |
| C | The 24 parked kit cars, the KIT row and Z key, `KitTouch` and its LOOK chip, the grown and stock kits' code, `scripts/kit_patch.luau`, `scripts/kit_store.luau`; 1.6 Swing written out flat | 2,297 (220) |
| D | The DRIFT, FWD and CLIPS tabs and the I, J, N keys; `PhysicsModes`; every arcade feel but `main` and `control`; every recordings' mode but Kit Tap (written as its base, the kit game's car, with its numbers over it) | 956 (156) |
| E | `KitTune.catch`'s variants and chooser (softer kept as plain numbers), the camera's follow chooser (3 kept), the front-grip ask | 126 (24) |
| All | 34 files | 7,929 (460) |

`VehicleSim/Physical.luau` stays: Kit Tap (TAKHMEES) drives on it.

Each step was checked the same way: the strict type check (no new lines),
the specs (the 16 failures are the uncommitted car-rig work throughout), the
three drives switched in Play, the drive menu's elements, and the drives
measured with the harnesses (3 s full throttle on the straight, then 1 s of
full right; the kit car through its own `VirtualInput`). The kept settings
were also compared whole: 1.6 Swing's tune, tyres, counter-steer, swing
share and drawn wheels; Kit Tap and Hajwala Control fully merged (the same
1,155 characters and hash before and after); the catch and the camera rate.

| Drive | Before the trim | Over steps C to E |
|---|---|---|
| TANTEEL: km/h at 3 s, turned, slide, km/h after | 93-95, 66, 47-48, 117-119 | 94-95, 66, 47-48, 118-119 |
| TAKHMEES | 34, 112-114, 96-97, 38 | 33, 109-125, 92-107, 37-38 |
| HAJWALA | 52-55, 35-41, 15-21, 63-66 | 51-54, 35-41, 16-21, 62-65 |

| Specs | Passed | Failed |
|---|---|---|
| Before | 18,862 | 16 |
| After B | 18,837 | 16 |
| After C | 18,724 | 16 |
| After D and E | 18,616 | 16 |

The passed count falls because the removed modes' checks went with them.
TAKHMEES's spread is the physical drive's own from run to run (its notes:
up to 20 degrees on the same presses); its numbers are unchanged. After D
the drive menu drew the same 80 elements with the same words, all about
0.5% smaller than the snapshot taken before: the screen-size scale
(`Theme.fit` on the viewport), which no step touched. Errors in Play: none
of ours; the kit's known `#GRAVCOMP` line as a car is rebuilt, three Creator
Store sounds refused to Studio and Studio's DataStore refusal.

## The packs (2026-12-22)

STARTER and VIP, the owner's sheet of 2026-12-22. `ShopConfig.packs` says what
each gives, `ShopConfig.passes` its price and pass id (0 until made in the
Creator Dashboard: not listed in a live game).

| | Starter, 149 | VIP, 499 |
|---|---|---|
| 2x cash (`boost`, seconds) | 3 days | 14 days |
| Car (only in the pack) | Kabris | Shabah |
| On it (`look`) | Silver, Metallic, Chrome wheels, Twin Chrome Tips | Royal Black, Champagne wheels, Limo tint, Burnt Titanium Twin, Blue Flame |
| As long as it is owned | | 20% off cars and rentals (`vip.discount`), +1,500 with every daily case (`vip.dailyCash`) |

- **Trying them on a live server** before the passes exist:
  `AdminConfig.testers`, a list of Roblox user ids (the owner's account Fixxz).
  A tester sees both packs, gets them free and saved, has REMOVE in the showroom
  beside DRIVE IT. The server checks the list
  (`ShopService` `mayTest`); it is not admin. REMOVE takes all of the pack's
  parts and the 2x time off the profile, a part owned from before included
  (`Shop.dropPack`). It ends for a pack once its `passId` is set: REMOVE the
  packs first, or their cars stay. Empty the list before launch.
- **2x never stacks.** A second boost adds its time (`Shop.grantPack`). The old
  permanent 2x CASH pass (`double`) is not listed; the server still honours it.
- **Only in VIP:** Royal Black, Champagne wheels and Blue Flame (`vipOnly`).
  They are out of the daily case and not sold, `StoreConfig.sellAll` or not.
- **Royal Black** has a `shine` of 0.06: the least its body reflects under any
  finish but Matte. At 0.22 it took the sky's blue and read navy.
- **The rooms' light** (`GarageThemes` packVip, packStarter; 2027-01-01): each has
  a light behind the car, for its edges. VIP: amber 1.4 behind, a cold 0.55 over the
  near side, `reflect.specular` 0.62: before, the black car's near side went into
  the floor (navy from about ambient 70 and 1.6 on the near light). Starter: 0.28 and
  0.16 of sunset behind (pink at 2 to 3), ambient down a quarter for shape. A
  stage's car has a second, closer shadow (`GarageInterior.shadow`).
- **`plainRims`** (`CarCosmeticMounts`, the Kabris): its rims' own picture, a black
  steel wheel with a bright cap, comes off under a wheel finish, which showed on
  the cap alone. In the garage and on the road too.
- **`off`** on a pack names the pieces its car comes without (none now: it was
  the Kamri Lux's back bumper). `Shop.packLook` is the whole look a pack puts on
  its car.
- **Set aside:** `ShopConfig.aside` lists cars that stay in the game but are not
  offered (the Kamri Lux since 2026-12-31: "set the lux corolla to the side for
  now"): not in the dealership, not for cash, rent or a test drive. Whoever has
  one keeps it. Take it off the list to bring it back.
- **The mods show** (`GarageConfig.packs.mods.starter`): one turn, then it ends.
  `spin` 12 degrees a second (up is a shorter show; the sides then come round
  faster than the panels can land), `after` the wait once the opening is done,
  `first` the swing to the front before the first lift (130 degrees a second,
  until the front is 270 to 325 degrees round; lifts anyway after 5 s), `looks`
  the mods in order, each with the side it goes on at (`at`: 0 the nose, 90 the
  right side, 180 the tail) and its `stance`, `span` 34 how far past that side it
  may still begin, `hurry` 60 how far off the next may be before the car swings
  round to it, `home` the last lift, `face` the MODS card's. `packs.fly`,
  seconds: `up` 0.95 the panels off and floating, `down` 0.36 the drop (lower is
  a harder landing), `rest` 1.1 landed before the next, `stand` 0.9 the body to
  another stance, `tint` a colour's, `part` a small part's; `bounceMm` 14 how far
  the body gives, `some` 0.5 of it when only a panel or two fly. How far each
  panel goes and which leaves first: `WAYS` in client `Garage/ModsPlay`.
  In Studio on the owner's Mac (2027-01-01), before and after: lifts of every
  panel, one about every 4 s without end / two; each mod shown over and over /
  once; stance LIFTED alone / lowered, wheels leaned and lifted; the whole show
  endless / 35.6 s. Not measured on a phone.
- **The packs' names turning by** (`UI/Components/PackRoll`): `STAND` 1.25 s
  one stands clear, `MOVE` 0.75 s the next takes to come, `PULL` 9 how taut its
  spring is (higher sets off faster), `SMALL` 0.74 and `FAINT` 0.62 the size and
  clearness of the ones beside it. `Prize.TAIL` 0.82 is the lighter word's size.
  Each pack's colours are `Theme.pack`. A banner slide stands
  `Slides.EVERY` 9 s (5.5 before the names rolled). `CAR` is a drawn car's
  picture beside its name: wider and it runs into the word.
- **What moves on the packs' pictures** (`UI/Components/PackLife`): `BURN` the
  flame's seconds, `LAMP` its lights' strength, low and high; `LIT` the
  Kamri Lux's lamps' seconds dark, coming up, on and going down; `APART` the
  Kabris's panels (`round` 9.4 s from one going to the next, `out` when they set
  off, `back` when they return, `way` 1.3 s the trip, `turn` between one and the
  next, `float` how far they drift while they hang), `PIECES` how far each goes,
  in the photograph's pixels; `DRIFT` the
  sand's strips (`strong` 0 takes it away, `speed` in widths a second).
- **The showroom** is `GarageConfig.packs`: `opening` times the build (raise
  `look` to stay longer on each part), `shots` the camera for each part,
  `rooms` each pack's stage, `opening.from` the paint the car arrives in,
  `spots` where on the car the line ends, `framing` how near the eye stands
  (lower is nearer), `lift` and `cover` where the car sits in the picture,
  `words` and `names` what the cards say, `flames` how often the VIP's car shoots
  its own (`every` 4.5 to 8 s, only with the tail within `within` 100 degrees of
  the eye: the car turns 8 degrees a second, so about 20 s of each turn has
  none), `switch` the packs whose showroom offers the others.
- **The two stages** are `GarageThemes.themes.packVip` and `packStarter` (kind
  "stage", built by `Garage/GarageStage`, `STAGE_LIFT_M` over the map): `sun`,
  `bright` and `exposure` light the car, `letters.brightness` the giant name (over
  1 it blooms white), `letters.heightM` its height (4.1 VIP, 2.8 STARTER: at 4.3
  the V ran under the VIP tab) and `letters.tint` a colour over its picture.
  `reflect` is how much of the sky the car takes (VIP 0.2 diffuse, 0.45
  specular, against the world's 1 and 1, which turned royal black navy).
  `contrast` and `saturation` are over the world's own grade, which adds 0.07
  and 0.08. `backdrop.brightness` is the far view's (VIP 0.42; 1 was a bright
  evening, which the owner liked less). `backdrop`: `tiles` left to right,
  `spanDeg` how much of the round they cover, `distanceM` how far, `skyM` the
  sky picture's height over them, `sky` the flat colour above that. `mirror` is
  how bright the wet roof's reflection is, `floor.transparency` how much of it
  shows. They are
  not in `GarageThemes.order`, so the garage never turns to one.
- **`shots.cabin`** is the eye inside the Kamri Lux (`inside` hides the giant
  name): raise `eyeHeightM` if the seats fill the picture. `packs.cabinLight` is
  its courtesy light.
- **A pack's car is never lent for a test drive** (`Rentals.testDrive` answers
  "notforsale"), and was never rented.
- **A borrowed car is taken back in HAJWALA too** (`CarSpawner.dropDriven`).
  Until 2026-12-22 the time ran out and the kit car stayed under its driver, so
  a rental or a test drive was kept until they left it.

## The kit car's jerk and its two walls (branch temp-driving, 2026-12-23)

The owner: "when im driving especially at lower speeds there is a constant
jerk happening", and "brick wall before 360 window and then if i turn past
that stop- then it autoflings me into the 360". Both measured with the
harness, gas held; the swings on a flat asphalt pad made for the session,
where the same input repeats.

**The jerk** was the kit's rev limiter. The front wheels spin to the redline
all through first gear; there the kit cuts the engine and brakes the wheels,
they fall from 150 km/h to the road's speed in two or three frames and bite.
Client `KitLimiter` now asks the wheels' motors for `KitTune.limiter.holdRpm`
(7,300) in place of 7,600, so the cut is never reached.

| From rest on the road, under 130 km/h | Before | After |
|---|---|---|
| Power cuts | 15 | 0 |
| Frames pulling backwards | 32 of 427 | 0 of 340 |
| Speed at 5 s / 9 s | 79 / 134 km/h | 89 / 159 km/h |

It is quicker because the cuts were costing pull. To have the old pace back,
lower `modes.loose16Swing.tires.FMaxFriction` (0.9), which also turns the
nose more lazily (not run).

**The walls** were two. (1) CATCH `softer`: a slide could open only as fast as
what was left to 95 degrees allowed, and past 95 nothing held it. (2) The
hinge that carries each front wheel stopped it exactly at the kit's lock,
34.3 degrees; the kit turns the wheels with a gyro, a force from outside the
car, and with a wheel on that stop the gyro turned the car: 450 deg/s2 against
the swing whatever its speed, down to nothing at about 95 degrees. That is
the "hard stop" of 2026-12-15 that CATCH was built to soften. CATCH is gone,
the stop is moved to `KitTune.steerStopDeg` (60), and the turning is slowed in
step with its own speed instead (`Shared.KitSwing`, `KitTune.swing`).

100 km/h, left held this long, then let go:

| Left held | Before: deepest slide, turned | After: deepest slide, turned | Hardest stop before / after |
|---|---|---|---|
| 0.9 s | 71, 39 deg | 84, 26 deg | 304 / 242 deg/s2 |
| 1.1 s | 76, 33 | 107, 12 | 431 / 244 |
| 1.3 s | 84, 32 | 139, 1 | 760 / 256 |
| 1.4 s | 94, 27 | 154, 9 | 1,051 / 258 |
| 1.5 s | right round, 414 | 158, 38 | |
| 1.6 s | right round, 411 | right round, 424 | |

Pressed again near the deepest point (let go at 1.2 s, pressed at 1.7) the
turning carries on at 30 to 50 deg/s and builds from there. Held 360s turn as before (one in
about 2.8 s from 100 km/h). Natl: a lift from 110 km/h went up, held about 4.5 s
on three taps and landed, the nose 8 degrees off by the end.

Knobs: `swing.dampFree` higher = shallower swings and a longer press for a
360 (1 gives 91, 122 and 151 for the first three rows, 3 was tried only with
the old stop in place). ARROW BITE used to push the wheels 1.5 degrees into
that stop, so it turned the car by the gyro; now it is 1.5 degrees of wheel
and may feel weaker. Trying numbers live (Studio): the LocalPlayer attributes
`KitSwingLab` (JSON, `{"dampFree":1}`) and `KitHoldRpm` (0 = the kit's bounce).

Not checked: driven by hand, a phone, a low frame rate, sand.

## Loaded before it is asked for (`PreloadConfig`, client `Ahead` and `AheadPlan`, 2026-12-23)

The owner: "sometimes there seems to be some loading issues with the showroom
for the passes ... find some way for them to load before i click it first ...
spaced out so nothing lags".

**What was wrong.** The black lifted as soon as a room was built, not when it
was drawn: on the VIP's first opening the backdrop was empty and the car came
in pieces. A mesh that failed three tries stayed a grey box all session, and
one stuck mesh could hold the black 30 s.

**What it does.** A few seconds after the world is up, one thing at a time:
the packs' rooms, the dealership's room, the packs' cars, the store's
pictures, the dealership's first car and its rail, your own cars, the other
cars. It steps aside for slow frames, for the game's own fetching and for a
view that is opening. The store up keeps the packs' rooms and cars ready to
draw; MY CARS does it for the dealership. A car picked moves its neighbours
on the rail up. The loading screen is not held by any of it
(client `FirstLoad` has the few things it does wait for).

Studio, this Mac, files already on its disk (a phone's first visit was not
measured):

| | Before | After |
|---|---|---|
| VIP, first opening: meshes / textures / pictures there as the black lifts | 0 of 89 / 0 of 51 / 1 of 8 | all |
| VIP, tap to the black lifting | 1.2 s | 0.9 to 1.2 s |
| Dealership, first opening: meshes there as the black lifts | 0 of 29 | all |
| Dealership, tap to the black lifting | 0.8 s | 1.1 to 1.3 s |
| STARTER to VIP and back (the second visit) | | 1.0 s, then 0.5 s |
| First 50 s after joining: frames / over 33 ms | 2,841 / 15 | 2,850 / 14 |
| Everything fetched, after joining | never | about 3.5 minutes, the packs in the first half minute |
| Memory with every car fetched | | about 50 MB more |

- `settleSeconds` (2.5): the longest the black waits for the last pieces. Lower
  opens sooner on a slow phone, with things still coming in.
- `viewMeshSeconds` (10): the longest a view, or a car in the world, waits for its
  meshes. The rest are left off (grey boxes stood in for them until 2026-12-28).
- `lateSeconds` (1): how soon the missing ones are asked for again; the body is
  built whole when they come. `pictureAgainSeconds` (4): the same for a picture of
  a car, which is not taken while a mesh is missing.
- `meshesAtOnce` (6), `picturesAtOnce` (4), `gapSeconds` (0.4): lower is
  gentler and slower.
- `slowFrame` (0.045 s), `queue` (30): when it steps aside. `waitSeconds` (3),
  `firstWaitSeconds` (0.5): for how long at the most.
- `warmSeconds` (1.5): the longest the old car stays on the turntable while the
  new one is made ready. The rail and the card answer the tap at once.
- `touchMemoryMb` (1500): past this a phone fetches no more of the dealership's
  cars ahead. A guess, not measured on a phone.

Studio's checks: the LocalPlayer's `AheadLeft` (things still to come) and
`AheadSettled` (what the last black waited for). `AheadOff` = true on
ReplicatedStorage, set in Edit, plays the game without any of it.

## The MODS page's views (`GarageConfig.shots`, `partShot`, 2026-12-27)
A shot with `aim = "part"` is framed by client `Garage/PartShot` on the part's own box, on every car alike.

| Field | What it does |
|---|---|
| part | the panel looked at (`StreetKits/Menu` panels), or `"body"` for the whole car |
| corner | -1 the part's left end, 1 its right: a cut corner; `partShot.cornerM` (0.8) is how wide a corner is |
| near | a part down both flanks is framed on the flank in view; one on the far side alone is looked at from there |
| faceDeg, upDeg | the side and the height it is seen from. Up is more from above |
| fill | the share of the room the part takes. Up is closer |
| partShot.roomW, roomH | the room between the menus, as shares of the screen (0.54, 0.72) |
| partShot.nearM, farM | how near and how far the eye may stand (2.3 to 6.2 m) |

Randomize: `Menu.random` (`src/shared/StreetKits/Menu.luau`). `items` how few and how many it puts on (4, 7): up is a wilder car. `odds` how likely an item is beside the others' 1 (dust 1.5, skirts and plate holders 0.5, tape 0.6). `stance` the share of rolls with one (0.75); `low`, `high` the body's height in mm (-70, 20), `rake` how far its ends may differ (20), `camber` degrees (7) and `width` mm (30) at most. `face` is what the car on the button wears.

The dust: `Ours.dusty` (`src/shared/StreetKits/Ours.luau`) is how far a paint goes toward the dust's colour under it: `all` on white 0.26, `dark` on black 0.42, `skirts` 0.6, `cut` and `dented` 0.4. Up is dirtier. How the dust itself lies is drawn in `tools/carbody/dustfilm.py`; a change there needs a new upload.

## HAJWALA feels faster (`KitTune.speedView`, `KitTune.glide`, 2026-12-28)
The owner: "visually game needs to feel like 50% faster while maintaining same lvel of control, gliding perhaps as a boost.... dont overcomplicate the driving more as the physics as we have them are right what i want. just see if you can add that extra speed going forward". The kit car's chase view had been the same at 0 and at 200 km/h, with none of our own cars' speed effects.

**The view** (client `KitCamera`): with speed it opens, comes in by as much as keeps the car its size, and sinks. How fast the road runs across the screen, against the old view at the same speed (reckoned from the camera's numbers over the road in view):

| km/h | 30 | 60 | 100 | 140 and up |
|---|---|---|---|---|
| Field of view (was 70) | 72 | 77 | 84 | 90 (a phone 88) |
| Road's speed on a PC | x1.04 | x1.16 | x1.33 | x1.51 |
| On a phone | x1.04 | x1.16 | x1.33 | x1.46 |

It also has our own cars' speed lines, wind and shake now (`speedFeel`, `camera.shake`). THE KNOB is `speedView.fov` (90): lower is calmer, 70 with `carSize` 1 and `lowerDeg` 0 is the old view; `speedView = nil` takes it all out.

**The glide** (client `KitGlide`): a push along the way the car is going, through its centre of mass, so it turns nothing. Only with the gas down, no arrow held and the car straight; gone before a slide is 12 degrees open. No engine, tyre or steering number changed. THE KNOB is `glide.pushStudsS2` (8; 0 is none; Studio, live: the player's attribute `KitGlideLab`).

| Harness, the straight, gas held | Without | With |
|---|---|---|
| 0 to 100 km/h | 5.7 s | 5.2 s |
| 0 to 140 | 8.2 s | 7.0 s |
| 0 to 200 | 11.4 s | 9.4 s |
| 100 to 200 | 5.7 s | 4.2 s |
| Left 0.5 s at 110 km/h, deepest slide (4 runs each) | 27 to 32 deg | 29 to 30 deg |
| Left 1.1 s at 110 km/h (2 runs each) | 103, 104 deg | 103, 103 deg |
| Across the road in 4.5 s after the 1.1 s hold | 54 m | 54 m |

The first try let it run on under an arrow until the slide opened: a half-second tap went 6 degrees deeper. Hence `arrow`.

## The body on its springs (`KitTune.sway`, 2026-12-28)
The owner: "make real physics with how the body appears to interact with the chasis not anythinge effecting gameplay just visual. swaying and suspension moving". HAJWALA's body and wheels had moved as one lump. Now the worn body hangs from a joint of its own (client `KitSway`) on three damped springs, pulled by the car's measured acceleration: it leans out of a slide, runs past and settles, lifts its nose on the gas, dives on the brakes, dips on a landing. The wheels stay on the road, so the arches move over them. Looks only: no mass, nothing of the drive reads it. Everyone near sees it on every kit car.

| Field | What it does |
|---|---|
| rollPerG, rollMax | THE KNOB: degrees of lean for each g sideways (6), 5 at most. Up is softer, more of a boat |
| pitchPerG, pitchMax | the same nose up and down (3.5, 2.6) |
| heavePerG, heaveMax | metres down for each g of landing (0.05, 0.06) |
| rollHz, pitchHz, heaveHz | how quick the springs are. Down is lazier |
| damping | 0.32; 1 settles without a sway, lower rocks longer |
| roadM, roadHz | the road felt at speed: 6 mm |
| clearM, giveLeast | a car with less than 0.2 m under it leans less, down to a quarter |

`KitTune.sway = nil` fixes the body again.

| Harness (Kamri) | |
|---|---|
| Slide opened at 110 km/h | 5.1 deg of lean, 4 to 5 through the first second |
| Gas, brakes | 2 deg nose up, 3.2 down |
| Straight, parked, in first person, on two wheels | none sideways; none at all in the last three (the eye rides on the seat, and a cabin rocking round it would swim) |
| Lowered on MODS (17 cm under it) | never nearer the road than 8.7 cm |
| The same swings as before it, 1.1 s (4 runs) | 100 to 103 deg against 103 |
| Cost | 0.06 ms a frame for each car within 350 studs |

**Picked** (the owner, 2026-12-28: "for now finalize to suspension 1"). A four-corner suspension with a leaning driver was built after it and compared on a SUSPENSION button; it and the button are out, in git at fd36e30 (`Shared.BodySprings`, client `SwaySwitch`).

**Trap: measure the room under a car from the kit's own wheels.** It was read from our car's hubs, which are copied hanging on a fresh spawn and 20 cm higher on a respawn from MY CARS, so the same car leaned 4.4 or 2.5 deg by chance. And only pieces 1.6 m or longer count: a slanted pipe's box hangs far under the pipe.

| 0.8 s swing from 71 km/h | Room under it | Lean | Nose up / dive | Least room |
|---|---|---|---|---|
| Kamri, spawned | 21 cm | 4.4 deg | +2.0 / -3.2 | 3.5 cm |
| Kamri, respawned in MY CARS (before: 2.5 deg) | 21 cm | 4.4 | +2.0 / -3.1 | 4.3 cm |
| Karolla | 13 cm | 2.6 | +1.2 / -1.8 | 3.9 cm |
| Krown Vik | 20 cm | 3.8 | +1.9 / -3.0 | -0.3 cm |
| Hailuks | 50 cm | 4.4 | +2.0 / -3.0 | 35.7 cm |

Least room is by the corners of each piece's box, a little lower than the bumper itself.

## Engines, exhaust and tyres (`EngineSounds`, `KitRevs`, `TyreSounds`; 2026-12-29)
The owner: "really work on the exhuast and overall sounds making the engine exhaust etc sound way better and act way better and more satisfying ... also add tire skretch noises on drifts albeit not too loud and annoying". Branch `temp-sound`. Sound and the dial only: nothing here reaches the car.

**What was wrong.** In HAJWALA, the drive everyone starts in, the kit car was asked which car it is and has no answer: every car had the default four-cylinder, and the exhaust never popped or flamed. Elsewhere most cars had one loop stretched from idle to redline (the Tahu's and the Altema's was called "SciFiRev4"). The revs followed the road alone, so they sank in a slide. The kit's throttle flickers 0 to 0.05 at rest and each flick counted as the gas going on, so it idled at about 1,400. Other players' cars were silent.

| | Before | Now |
|---|---|---|
| The engine in HAJWALA | one four-cylinder on every car, 4 recordings | each car its own (2027-01-02), 5 to 10 recordings, two to four playing at a time |
| Revs on the gas at 45 degrees, 90 km/h | the road's | 6,100, to 6,750 in a big swing |
| Idle in the kit car | about 1,400 | 900 |
| Exhaust pops and flames in HAJWALA | none | on every fast lift, flutter in a slide |
| Tyres, flat out (rms) | one 1.7 s loop, 0.024 | scrub 0.048 and squeal 0.036, under an engine at 0.074 (0.030 and 0.016 until 2026-12-30) |
| Other players' cars | silent | the nearest 3 (2 on a phone) |

How the recordings were chosen: each was read sample by sample in Studio (`AudioPlayer:GetWaveformAsync`), which gives its real revs, its cylinder count, its loudness and whether it loops cleanly. They are free community uploads; their first source is not stated.

**Every car its own engine (2027-01-02).** The owner: "the sounds shoudl definately be different.... like they should work the same but have their own/different engine noise". `EngineSounds.cars` says who has which, `EngineSounds.sets` holds the recordings; how an engine behaves, its loudness and its tone are still one setting for all of them.

| Car | Set | Kind |
|---|---|---|
| Kamri | `four` | four-cylinder, the owner's own pick of 2026-09-23 (the one all cars had) |
| Kamri SE | `fourBright` | small rev-happy four, from the engine bay |
| Karolla | `fourDeep` | the same kind of four, from the tailpipe |
| Akord | `fourRasp` | raspy four |
| Sonatta | `fourHard` | harder two litre |
| Hailuks | `fourFlat` | flat four, a burble |
| Altema | `vSix` | 3.5 V6 |
| Kamri Lux | `sixFlat` | smooth flat six |
| Batrol | `sixLow` | heavy straight six |
| Kruzer 80 | `sixOld` | older, rougher six |
| Kruzer 300 | `sixNew` | modern six |
| Kabris | `vSix` | the Altema's (the owner, the same day; its starter is still its own). Its V8 before, `eightSmall`, is on no car now |
| Tahu | `eightTruck` | the same kind of V8, from the tailpipe |
| Shabah | `eightMuscle` | loud V8 |
| Lekzas | `eightSoft` | soft, even V8 |
| Krown Vik | `eightOld` | old American V8 |
| Krown Vik Fleet | `eightBig` | big deep V8 |

They are kinds of engine, not recordings of these cars, and nothing was added to any of them. Every recording was measured first, and one that whines was left out: how much of all its sound is one single tone over 600 Hz is at most 8.1% here (the turbo six the owner heard had 27%). 14 files whose end did not meet their start loop a matched part of themselves (`region`). Nobody had heard them when they went in: the owner's ear decides.

**No added parts (2026-12-30).** For a day each kind of car had its own recordings, and the desert cars a turbo's whistle and blow-off. The owner: "why does the camry sound like it has a supercharger in it", "even the kruzer 300 sounds like it has a turbo in it. make sure you dont alter the sounds themselves just upgraded how they sound/woork. stuff like adding turbos, superchargers etc dont do that". They were right about the Kamri: the V6 came from a pack named for a sports car that is often supercharged. How much of the sound over 600 Hz sits in its one strongest tone:

| Recording | In one tone |
|---|---|
| `four`, on the gas (988 to 4,955 rpm) | 7 to 19% |
| The V6 (Kamri 07, Kamri Lux, Altema, Hailuks) at 4,800 | 25% |
| The turbo six (Batrol, Kruzers) at 5,000 to 7,000 | 40 to 43% |
| `four`'s own 6,000 rpm recording, also added that day and out again | 36% |

A slide holds the revs at 6,000 to 6,750, so that last one whined in every car. The old sets are in git (ba5efc5).

`EngineSounds`:

| Field | What it does |
|---|---|
| `cars` | Which set each car has. To change a car's engine, change its word. |
| `sets.*.on / off` | The recordings, on and off the gas, lowest first, each with its measured revs and loudness. |
| `lope` | How uneven the idle is, rpm up and down. |
| `level.on / off` | Loudness at idle and at the top, on and off the gas. The whole engine up or down. |
| `tone.off / on` | The gas opens the tone up from one to the other. The middle is lifted for phone speakers. |
| `drive` | Warmth (distortion). More is rougher. |
| `cabin` | First person: quieter and muffled. |
| `acts.shiver*` | The revs shivering after an upshift. |
| `acts.heat*` | Held over 4,800 rpm for 1.8 s the exhaust is hot, and the next lift crackles up to 1.7x as long. |
| `acts.downshiftPop` | Chance of one pop when it drops a gear off the gas over 80 km/h. 0 turns it off. |
| `others` | How many other cars are heard, from how near, how loud. |

`KitRevs.config` (every drive; our own cars' sim said 900 rpm at 180 km/h in a slide on the gas): `slideRpm` / `swingRpm` (what the gas holds in a slide), `fallRpmS` (how fast letting go drops it: lower hangs longer), `riseRpmS`, `launchRpm`, `wanderRpm`.

`TyreSounds`: `defaultVolume` is where the settings' TYRES slider stands until it is moved (0.7, the owner 2026-12-30: "start at 70% volume"; first 0.5). `levelsAt` (0.5) is the slider's place at which the levels are what is heard, so 70% is 1.4 times those and all the way up twice. The sound is CLASSIC, picked from seven ("go with classic tire squeal"; the others are in git, c880353): `scrub.level` is there all through a slide, `squeal.level` the shrill half on top (turn that down first), `scrubPitch` / `squealPitch` their pitch from slow to fast, `tone` low / mid / high in dB, `scrubDeg` / `squealDeg` and `scrubKmh` / `squealKmh` when each starts and is full, `chirp` the short bite on swapping sides or spinning up, `sand` off the road.

The pops themselves are still `ExhaustStyles`; when they come is `effects.engineAudio.crackle*`. The settings' ENGINE slider moves the engine, EXHAUST the pops and wind, TYRES the tyres (attribute `AudioTyres`).
