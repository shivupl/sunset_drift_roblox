--!strict
-- The garage's customisation view: the camera, the turntable's spin and the
-- four lights the view brings with it. Asked by the owner on 2026-09-28
-- (docs/superpowers/specs/2026-09-28-garage-design.md sections 1 and 3).
-- Shared because the client runs the view and cannot require server
-- modules; the building itself is WorldConfig.garage on the server.
--
-- Positions are metres in the view frame: origin at the turntable's top
-- centre, -Z (LookVector) pointing into the garage (DoorZone's LookVector),
-- +X to the right as you look in from the door, +Y up. So +Z is toward the
-- door, where the camera is.
local GarageConfig = {}


-- Camera. The full framing (the `full` shot below): the whole car. Until
-- garage-polish (2026-10-05) it was the only one ("no zoom, no presets",
-- the 2026-09-28 brief); now each part has its close shot (`shots`).
-- The spec asked for 40 (a long lens flattens less and flatters the car),
-- but at 40 the distance that fits the kamri07 is 10.3 m, and at 35 degrees
-- round that put the eye in the display bay's front-left corner, inside the
-- tyre rack by the door (measured in Play 2026-09-28: 0.26 m from the side
-- wall). 50 brings it to 8.1 m. Lower is a longer lens and a farther eye.
GarageConfig.fovDeg = 50
GarageConfig.eyeHeightM = 1.5
-- Degrees round from the car's nose toward its right: 3/4 front right.
-- 30, not the spec's 35, keeps the eye clear of the side wall's rack.
-- An interior look may put the eye elsewhere (GarageThemes' `yawDeg`:
-- Sundown's is -30, the car's left, so its open doors are on the screen's
-- left); this is the eye of a look that does not say.
GarageConfig.yawDeg = 30
-- The side of the car the view opens on, degrees round from its nose toward
-- its right, wherever the eye is: 3/4 front right, the nose toward the
-- screen's right (the concept's car, and what every look showed at yaw 30).
GarageConfig.openFaceDeg = 30
-- Distance is computed from the car's bounding box; this is the margin
-- round it, so every car fits whatever its size.
GarageConfig.framingMargin = 1.15
-- The car's centre sits this fraction of the screen width right of the
-- middle, so the panel on the left does not cover it.
GarageConfig.screenOffset = 0.18
-- The same per garage layout (GaragePanel, 2026-10-12: a phone has
-- SHOWCASE's variants; SHADE is parked; DOCK went 2026-11-09): SHADE keeps
-- its panel on the left; SHOWCASE's variants put the car in the middle
-- between the words and the blocks down the right.
GarageConfig.layoutOffset = {
	showcase = -0.08, -- a PC's column 372 wide (2026-10-14; was -0.06 at 332)
	glass = -0.06,
	frame = -0.06,
	shade = 0.22,
	-- The overhaul's frame (client UI/Screens/Garage, 2026-11-11): a narrow
	-- rail on the left, nothing on the right, so the car sits a little
	-- right of the middle.
	sunset = 0.04,
	-- A phone's side panel (client UI/Screens/Garage `side`, 2026-11-12,
	-- concept garage_D): the panel and its rail take the right four tenths,
	-- so the car sits in the middle of what is left.
	sunsetSide = -0.2,
	-- A phone's two sheets (`sheets`, 2026-11-20): the categories' sheet on
	-- the left is a little narrower than the items' on the right, so the
	-- car's room between them sits a touch left of the screen's middle.
	sunsetSheets = -0.02,
	-- A phone's "two thumbs" (`thumbs`, 2026-11-12, concept garage_C): the
	-- categories' grid on the left is narrower than the items' panel on the
	-- right (162 against 240 of 844), so the middle of what is left is a
	-- twentieth of the screen left of its centre.
	sunsetThumbs = -0.05,
	-- A phone's "tiles" (`tiles`, 2026-11-27, concepts garage11 A and F): two
	-- thumbs' columns at two thumbs' widths, so the car stands where it did.
	sunsetTiles = -0.05,
	-- A phone's "pins" (`pins`, 2026-11-19, concept garage_k_pins_on_car):
	-- only the items' panel stands at a side (the right), and the categories
	-- are pinned round the car, so the car sits where the concept's does: its
	-- middle at 0.44 of the screen's width.
	-- (-0.06 is the concept's; a little further so EXHAUST's label clears
	-- both the car's tail and the panel.)
	sunsetPins = -0.075,
} :: { [string]: number }
-- A PC's garage stands the car in the middle of the room it leaves it
-- (the view's `offset`); the car turning on the turntable sweeps a little
-- off that middle, as the eye sees it, so it is nudged by this share of
-- the screen's width to the right. Measured 2026-12-17 (Studio, 1064 x 573
-- under the top bar, the Kamri): the sweep's every part's corners over a
-- full turn, every 3 degrees, against the room between the UI's pieces
-- (the owner: "adjust the camera positioning for each one ... make sure
-- its perfect from every angle with enough space"). The sweep's middle
-- stood 9 px left of the room's (PHONE + COLUMN, the PC's one layout
-- since that day).
GarageConfig.layoutNudge = {
	pcPhoneCol = 0.006,
} :: { [string]: number }
-- The same, up the screen: the car's middle sits this fraction of the
-- screen's height above the centre, for a layout whose items run along
-- the bottom (the overhaul's frame: the row and its sub-tabs take the
-- bottom third). The camera tips down to do it; it does not rise, so the
-- car is seen from the same height. A layout not listed: 0.
GarageConfig.layoutLift = {
	sunset = 0.1,
	-- A PC's garage (layoutNudge's measure): the sweep's middle on the
	-- middle of the room's height, from the top to REV. It stood 15 px low
	-- at 0.
	pcPhoneCol = 0.031,
} :: { [string]: number }

-- The garage shell's parts hidden while the view is up, on this screen
-- only: the dark steel beams under the roof crossed right behind the cash
-- and read as its shadow (the owner's phone, 2026-10-12: "remove ... the
-- shaddow next ot the coins", "a shaddow behind the coins thing to the
-- right"). Names in the shell (server World/Garage).
GarageConfig.viewHides = { "RoofBeam", "Beam" } :: { string }

-- Entering and leaving (spec section 2).
-- The threshold is only watched while the character's root is this close
-- to the doorway; while seated the car's chassis is watched instead
-- (driveIn below).
GarageConfig.thresholdRangeM = 12
GarageConfig.fadeSeconds = 0.2 -- to asphalt950 and back, each way
-- The black clearing over the kit car (Hajwala) after a visit made from
-- it: a little slower and eased at both ends, where the others are 0.2 s.
-- The owner, 2026-12-15: "make the black screen inbetween fade out a tiny
-- tiny bit better".
GarageConfig.kitFadeOutSeconds = 0.4
-- Seated in the kit car this long before that black lifts. 0.6 while a new
-- kit car was built for the way out and dropped onto its wheels; 0 since
-- the same car is put back (KitTune.swap.keepThroughVisit; the owner,
-- 2026-12-15: "remove the black screens also now where they arent needed").
GarageConfig.kitSettleSeconds = 0
-- How long a short message (the car could not be shown) stays up.
GarageConfig.noticeSeconds = 3
-- On leaving, the camera starts this far behind and above the character
-- standing at ExitSpot (facing out), so it does not swing round from the
-- turntable framing. The default camera takes over from there.
GarageConfig.exitCamera = { backM = 4, upM = 1.6 }
-- Driving back out (the owner, 2026-12-17: "when you leave the garage after
-- customizing, have the camera positioned in front view of car and to some
-- default zoom setting - not too far, also make sure that the car is
-- stationary so it doesnt roll back into the garage"):
--   yawDeg    where the chase camera stands, turned round the car from
--             behind it: 180 is straight ahead of the nose, looking back at
--             the car; 150 or 210 a front corner.
--   pitchDeg  raised (+) or lowered from the chase camera's own height.
--   zoom      the kit car's camera distance as a share of its own
--             (KitTune.camera backStuds / upStuds; its pinch runs 0.45 to
--             1.8): 0.8 is a little closer than the drive's. Smaller is
--             closer.
--   holdSeconds  our own cars' camera (TANTEEL, TAKHMEES) eases home by
--             itself; it stays in front this long first. The kit car's
--             stays until the car drives forwards (KitTune.camera.lookHome*).
--   park      the kit car's lever goes on as it is handed over, and comes
--             off at the first touch of the gas or the brake.
-- A drag or a pinch moves the camera as always. Not in first person.
GarageConfig.exitView = { yawDeg = 180, pitchDeg = 0, zoom = 0.8, holdSeconds = 4, park = true }

-- Driving in (garage round 2 §3; the owner, 2026-09-28: "also add the
-- ability to not only walk in but drive a car in as well"). While seated
-- as the driver of your own car, the chassis's centre in DoorZone's box
-- (WorldConfig.garage.doorZoneDepthM) opens the view with that car, at
-- any speed: the server parks it on the spot at once, so the walls never
-- come into it (a 20 km/h limit, maxKmh, went on 2026-10-14; the owner:
-- "when i enter the garage ... to fast it often doesnt take me to the
-- custom page/ui ... everytime you go in, it brings the customize UI up").
--   zoneMarginM: how far past DoorZone's box (sideways, and along the
--     car's travel) the chassis may be when the server checks; the car
--     keeps rolling while the request is in flight (28 m/s at 100 km/h,
--     about 3 m over 100 ms of ping, on top of the box's 2 m inside the
--     door), so 6 m.
--   outM: the drive-out spot, measured from DoorZone's centre straight out
--     of the door along the ground; the car's middle parks there facing
--     away from the door. 7, so that a 5 m car's tail (2.5 m) stays clear
--     of ExitSpot (3.15 m from the zone's centre) with room to stand, and
--     the nose short of the painted arrow (8.4 m out) - the car sits on the
--     keep-clear hatch in front of the open door.
--   clearM: a car of anyone else's, or another player, within this box
--     (the parking spot's footprint, width x length, metres) refuses the
--     drive-in, so a parked car never lands on another car or a person.
--   leaveRangeM: the server seats a player back in the parked car only if
--     their character's root is this close to DoorZone's centre. In the
--     view the character stands beside the parked car (about 7 m out) or
--     at ExitSpot (3 m), so 20 is generous; anything farther is not a
--     leave from the garage and gets the walk-in exit instead.
--   blockedText: shown when the spot is taken and the drive-in refused.
--   holdSeconds: on driving out the car stays anchored, seated, until the
--     client's car controller runs and says "go" (a free car fell until
--     then and 2 in 5 drive-outs ended on their side, 2026-09-28); if the
--     client never says so, the server lets go after this long. Longer
--     only matters for a client that hangs; shorter risks the fall again
--     on a slow one.
--   waitSpawnS: a drive-in asked while a picked car is still being built
--     (the kit car, 2 to 3 s) waits this long for it under the black, then
--     is refused (2026-12-15).
GarageConfig.driveIn = {
	zoneMarginM = 6,
	outM = 7,
	clearM = Vector2.new(3, 6),
	leaveRangeM = 20,
	blockedText = "Someone's parked out front. Try again in a moment.",
	holdSeconds = 2,
	waitSpawnS = 10,
}

-- How much further back than the fit the full shot's eye stands, by the
-- panel's layout (GarageView.setFraming); a layout not listed is 1. A
-- phone's two sheets leave the car 0.42 of the screen's width between them:
-- at 1 a car turned side-on reached under both (the Kamri spanned 0.37 of
-- the width with its ends behind the sheets, emulator 2026-11-20). Larger =
-- a smaller car.
GarageConfig.layoutFraming = {
	sunsetSheets = 1.22,
	-- A PC's garage (layoutNudge's measure): the turning car's sweep as
	-- wide as its room less a twentieth of it at each side. It was 483 px
	-- in the room's 544 at 1.15. Larger = a smaller car.
	pcPhoneCol = 1.13,
} :: { [string]: number }
-- The car room's width that was measured at, in the body's reference
-- pixels (470 tall; client UI/Screens/Garage `roomW`): a window narrower
-- for its height (16:10, 4:3) leaves a narrower room, and the car is drawn
-- smaller in proportion so it keeps its space (GaragePanel).
GarageConfig.layoutFitW = {
	pcPhoneCol = 432,
} :: { [string]: number }

-- CUSTOMIZE in the car menu takes you to the garage from anywhere (the
-- owner, 2026-10-14: "clicking customize should take me to the actual
-- garage"): on foot as a walk-in, driving your own car as a drive-in from
-- afar (GarageService "bringIn" parks it on the drive-out spot). What is
-- said when it cannot:
--   seatedText: in a car that is not yours to park (a passenger, someone
--     else's car).
--   noGarageText: the garage is not built or not on this client yet.
--   standBesideM: after a bring-in the player stands this far to the
--     right of the parked car, on the apron (within driveIn.leaveRangeM).
--   streamSeconds: how long to wait for the garage's parts to stream in
--     when CUSTOMIZE is tapped far from it (the world streams at 2,048
--     studs; the highway is longer).
GarageConfig.visit = {
	seatedText = "Get out of the car first.",
	noGarageText = "The garage is not here yet.",
	standBesideM = 3,
	streamSeconds = 5,
}

-- How the garage's car and camera turn (garage-feel-brief, 2026-12-27; the
-- owner compared a web concept with the game: "how the car and camera turn"
-- was better there). A tap used to start two moves on different curves, the
-- turntable's (fast start) and the camera's (a fixed 0.8 s, slow start), so
-- the car swung first and the camera came after. Now one ease carries the
-- turntable, the camera's place, its aim and its lens together. The garage
-- only: the dealership and the packs' showrooms keep the numbers below this
-- table and `focus`.
--   easeSeconds: the ease's time constant: 63% there after this long, settled
--     in about four of them (0.6 s). Larger = heavier.
--   dragDegPerPixel: a sideways drag moves where the car should face, and the
--     car eases after it (that weight stands in for the old flick).
--   tiltDegPerPixel / tiltMinDeg / tiltMaxDeg: an up or down drag tilts the
--     eye round the car's middle, between these heights over the level (the
--     concept has 1 to 48; the lamps and the ceiling are in the way here).
--   tapPx: a press counts as a drag once it has moved this far. Until then it
--     is a tap, and does nothing to the camera.
--   idleSpin: true brings back the slow turn (spinDegPerSec) after a drag;
--     false, the car stays where the player leaves it.
--   arriveM: the camera is "there" this close to its place, for what waits
--     on it (REV's burst), with the car within focus.arriveDeg.
GarageConfig.turn = {
	easeSeconds = 1 / 7,
	dragDegPerPixel = 0.42,
	tiltDegPerPixel = 0.16,
	tiltMinDeg = 3,
	tiltMaxDeg = 30,
	tapPx = 8,
	idleSpin = false,
	arriveM = 0.02,
}

-- Turntable (the drag, the flick and the ease of the dealership and the packs;
-- the garage's are `turn` above. spinDegPerSec and resumeAfterSeconds are for
-- all of them).
GarageConfig.spinDegPerSec = 8
GarageConfig.dragDegPerPixel = 0.35 -- a horizontal drag outside the panel spins it
GarageConfig.inertiaSeconds = 1 -- a flick's spin decays to nothing over this
GarageConfig.resumeAfterSeconds = 3 -- auto-spin comes back this long after the last drag
-- A flick's release speed is capped here, so one hard swipe does not spin
-- the car in a blur.
GarageConfig.maxFlickDegPerSec = 360
-- Close shots (garage-polish; the owner, 2026-10-05: "when selecting
-- exhaust tips or flames, it should like zoom into that part and for the
-- flames, shoudl do a quick play of it ... overall improve and polish the
-- garage"). Each category and sub-tab of the panel has a shot (`views`).
-- A close shot turns the turntable so the car shows the camera one side
-- and holds it there (no spin), and the camera comes in toward a point on
-- the car. The camera keeps the full framing's bearing and only comes
-- closer, so it never meets a wall: the eye is the aim point moved
-- distanceM back toward the full framing's eye, eyeHeightM over the
-- turntable's top, turned like the full framing so the aim sits
-- screenOffset right of centre. A drag goes back out to `full`.
--   faceDeg: which way the car faces the camera, degrees round from its
--     nose toward its right: 0 nose on, 90 the right side, 180 the rear.
--   aim: "hub" (the wheel `hub` names, VehicleRig.WHEELS), "outlets" (the
--     exhaust outlets' middle, CarCosmetics.outlets) or "box"; `box` is
--     the point in the body's bounding box, as fractions: x -1 left to 1
--     right, y 0 bottom to 1 top, z -1 rear to 1 front. A hub or outlets
--     the car lacks falls back to `box`.
--   distanceM / eyeHeightM: the eye from the aim (flat), and its height.
--   fovDeg: the lens, default fovDeg above. brake: the brake lights on.
-- Numbers are first framings, checked in Play on the Krown Vik.
export type Shot = {
	faceDeg: number,
	aim: string,
	hub: string?,
	box: { x: number, y: number, z: number },
	distanceM: number,
	eyeHeightM: number,
	fovDeg: number?,
	brake: boolean?,
	inside: boolean?, -- the eye is in the cabin
	-- With aim "part" (a car with a body kit): the panel looked at, or its corner
	-- (-1 the car's left, 1 its right); how far up the eye is, degrees; how much
	-- of the room between the menus the part takes, 1 all of it.
	part: string?,
	corner: number?,
	-- A part down both flanks: framed on the one in view (Garage/PartShot).
	near: boolean?,
	upDeg: number?,
	fill: number?,
}
GarageConfig.shots = {
	-- The side windows, square on: the tint.
	side = { faceDeg = 90, aim = "box", box = { x = 1, y = 0.68, z = 0 }, distanceM = 4.2, eyeHeightM = 1.35 },
	-- The front-right wheel, low and a little from the front: rims, tyres.
	-- At 2.3 m the wheel filled the frame and the arch was cut off (Krown
	-- Vik, Play 2026-10-05).
	wheel = { faceDeg = 75, aim = "hub", hub = "FR", box = { x = 1, y = 0.25, z = 0.6 }, distanceM = 3, eyeHeightM = 0.7 },
	-- The front-right corner: the headlights.
	head = { faceDeg = 35, aim = "box", box = { x = 0.6, y = 0.55, z = 1 }, distanceM = 3, eyeHeightM = 1 },
	-- The rear-right corner, brake lights on: the tail lights.
	tail = { faceDeg = 150, aim = "box", box = { x = 0.6, y = 0.6, z = -1 }, distanceM = 3, eyeHeightM = 1.1, brake = true },
	-- The windscreen's top from in front and above: the sun strip.
	windscreen = { faceDeg = 10, aim = "box", box = { x = 0, y = 0.85, z = 0.3 }, distanceM = 3.6, eyeHeightM = 2.4 },
	-- The rear, square on: the plate.
	plate = { faceDeg = 180, aim = "box", box = { x = 0, y = 0.35, z = -1 }, distanceM = 2.8, eyeHeightM = 0.9 },
	-- The exhaust: REV's old angle (garage round 2 §2), a rear 3/4 15
	-- degrees past square on, where both tips and their flames sat clear
	-- of the panel (turnDeg 35 put the right-hand flame off the screen's
	-- edge; Play, Kamri, titanium, 2026-09-28). Low: from 0.8 m the Krown
	-- Vik's factory pipe was hidden under its bumper (Play, 2026-10-05).
	exhaust = { faceDeg = 195, aim = "outlets", box = { x = 0, y = 0.2, z = -1 }, distanceM = 3, eyeHeightM = 0.45 },
	-- EXHAUST's two tabs since the owner's picks of 2026-12-06 ("the current
	-- exhaust angle sucks, can you imrpove it to something like this from the
	-- side [a rear 3/4 of the right flank, the eye about roof high] but maybe
	-- closer", then of three angles built: "1 for flames 2 for tips"). Both
	-- on the right flank's side of the rear, a flame needing room behind
	-- the car and a tip the closest look. A third, more from the side (120
	-- degrees, 3 m, 0.8 m up), was not taken. The shot above stays for
	-- anything that asks for "exhaust".
	-- Flames: the picture's angle, closer. 128 degrees: at 145 the rear
	-- filled it, the flank a sliver (Play, Kamri, the tiles layout's
	-- offset).
	exhaustFlames = { faceDeg = 128, aim = "outlets", box = { x = 0, y = 0.2, z = -1 }, distanceM = 3.4, eyeHeightM = 1.0 },
	-- Tips: the same side, low and close, the tips large. 2.7 m: at 2.4 the
	-- roof was cut off.
	exhaustTips = { faceDeg = 135, aim = "outlets", box = { x = 0, y = 0.2, z = -1 }, distanceM = 2.7, eyeHeightM = 0.55 },
	-- The whole car from the right rear: the DRIFT KIT switch, whose wing,
	-- exhaust, wheels and seats all change (its spoiler alone, close on the
	-- boot lid at 3.4 m, until 2026-12-23).
	kit = { faceDeg = 130, aim = "box", box = { x = 0, y = 0.5, z = -0.25 }, distanceM = 5.2, eyeHeightM = 1.5 },
	-- The MODS page's own: one a part, framed on that part's own box on every car
	-- (`part`, client Garage/PartShot; `partShot` below). A car's nose is seen
	-- from its left, the side the look's sun is on (GarageThemes.majlisVivid),
	-- its tail from its right. `box` is for a car without the part.
	-- (Until 2026-12-27 one point of the body's box and one distance for all
	-- nine cars, and the roof, the boot, the dust and the skirts had no view of
	-- their own.)
	frontBumper = { faceDeg = 328, aim = "part", part = "front_bumper", upDeg = 11, fill = 0.8, box = { x = 0, y = 0.38, z = 0.75 }, distanceM = 3.6, eyeHeightM = 1.1 },
	rearBumper = { faceDeg = 148, aim = "part", part = "rear_bumper", upDeg = 11, fill = 0.8, box = { x = 0, y = 0.38, z = -0.75 }, distanceM = 3.6, eyeHeightM = 1.15 },
	-- A cut corner, looked at along its own diagonal.
	cutFrontLeft = { faceDeg = 312, aim = "part", part = "front_bumper", corner = -1, upDeg = 9, fill = 0.75, box = { x = -0.6, y = 0.38, z = 0.75 }, distanceM = 2.8, eyeHeightM = 1 },
	cutFrontRight = { faceDeg = 48, aim = "part", part = "front_bumper", corner = 1, upDeg = 9, fill = 0.75, box = { x = 0.6, y = 0.38, z = 0.75 }, distanceM = 2.8, eyeHeightM = 1 },
	cutRearLeft = { faceDeg = 228, aim = "part", part = "rear_bumper", corner = -1, upDeg = 9, fill = 0.75, box = { x = -0.6, y = 0.38, z = -0.75 }, distanceM = 2.8, eyeHeightM = 1 },
	cutRearRight = { faceDeg = 132, aim = "part", part = "rear_bumper", corner = 1, upDeg = 9, fill = 0.75, box = { x = 0.6, y = 0.38, z = -0.75 }, distanceM = 2.8, eyeHeightM = 1 },
	-- The bonnet from above its left headlamp; the engine bay, from higher still.
	bonnet = { faceDeg = 335, aim = "part", part = "bonnet", upDeg = 34, fill = 0.8, box = { x = 0, y = 0.5, z = 0.65 }, distanceM = 3.3, eyeHeightM = 2.9 },
	bay = { faceDeg = 342, aim = "part", part = "bonnet", upDeg = 47, fill = 0.9, box = { x = 0, y = 0.5, z = 0.65 }, distanceM = 3.3, eyeHeightM = 2.9 },
	roof = { faceDeg = 328, aim = "part", part = "roof", upDeg = 38, fill = 0.7, box = { x = 0, y = 1, z = 0 }, distanceM = 4, eyeHeightM = 3.4 },
	boot = { faceDeg = 152, aim = "part", part = "boot", upDeg = 36, fill = 0.62, box = { x = 0, y = 0.7, z = -0.85 }, distanceM = 3, eyeHeightM = 2.6 },
	grille = { faceDeg = 342, aim = "part", part = "grille", upDeg = 9, fill = 0.62, box = { x = 0, y = 0.42, z = 0.85 }, distanceM = 2.8, eyeHeightM = 1.0 },
	fenderLeft = { faceDeg = 294, aim = "part", part = "fender_left", upDeg = 9, fill = 0.72, box = { x = -0.65, y = 0.38, z = 0.55 }, distanceM = 3.3, eyeHeightM = 1.1 },
	fenderRight = { faceDeg = 66, aim = "part", part = "fender_right", upDeg = 9, fill = 0.72, box = { x = 0.65, y = 0.38, z = 0.55 }, distanceM = 3.3, eyeHeightM = 1.1 },
	-- The dust: all of the car, a flank and the glass to the eye.
	dust = { faceDeg = 308, aim = "part", part = "body", upDeg = 14, fill = 1.02, box = { x = 0, y = 0.45, z = 0.1 }, distanceM = 5, eyeHeightM = 1.7 },
	skirts = { faceDeg = 310, aim = "part", part = "skirts", upDeg = 6, fill = 1, box = { x = 0, y = 0.2, z = 0 }, distanceM = 5, eyeHeightM = 0.8 },
	ownFront = { faceDeg = 328, aim = "part", part = "misc_front", upDeg = 11, fill = 0.8, box = { x = 0, y = 0.42, z = 0.8 }, distanceM = 4.2, eyeHeightM = 1.1 },
	ownRear = { faceDeg = 148, aim = "part", part = "misc_rear", upDeg = 11, fill = 0.8, box = { x = 0, y = 0.4, z = -0.9 }, distanceM = 3.6, eyeHeightM = 1.1 },
	ownSides = { faceDeg = 294, aim = "part", part = "misc_sides", near = true, upDeg = 9, fill = 0.85, box = { x = 0, y = 0.4, z = 0 }, distanceM = 4.6, eyeHeightM = 1.1 },
	holders = { faceDeg = 162, aim = "part", part = "rear_bumper", upDeg = 9, fill = 0.75, box = { x = 0, y = 0.4, z = -0.9 }, distanceM = 3, eyeHeightM = 1 },
	-- The stance: the flank nearly square on and low, both wheels in sight.
	stance = { faceDeg = 286, aim = "box", box = { x = 0, y = 0.34, z = 0 }, distanceM = 5.4, eyeHeightM = 0.85 },
	-- The same side, lower: the BUMPER switch.
	bumper = { faceDeg = 145, aim = "box", box = { x = 0, y = 0.4, z = -0.9 }, distanceM = 3.6, eyeHeightM = 1.1 },
	-- In the cabin, from between the front seats' backs to the dash: the
	-- Kamri Lux's (GarageConfig.packs.cabin). Its numbers are that car's.
	cabin = { faceDeg = 165.5, aim = "box", box = { x = -0.13, y = 0.72, z = 0.26 }, distanceM = 1.42, eyeHeightM = 1.62, fovDeg = 70, inside = true },
} :: { [string]: Shot }
-- The shots of a part (`part` above; client Garage/PartShot). `roomW`, `roomH`:
-- the share of the screen free between the garage's columns and under its top row
-- (measured on a PC, 1839 x 1080: 0.57 and 0.8). `nearM`, `farM`: the eye no nearer
-- the part and no farther than this. `cornerM`: a bumper's corner is this wide.
GarageConfig.partShot = { roomW = 0.54, roomH = 0.72, nearM = 2.3, farM = 6.2, cornerM = 0.8 }
-- The shot with no close-up: the full framing above, the turntable turning.
GarageConfig.FULL = "full"
-- The DRIFT KIT or BUMPER switch is no category: its shot is held this long, then the
-- camera goes back to the category open (a drag or another tap ends it).
GarageConfig.extraShotSeconds = 2.5

-- A phone's "pins" frame (client UI/Screens/Garage `pins`; the owner,
-- 2026-11-19, of concept garage_k_pins_on_car: "build this one"): each
-- category is a label pinned to the part of the car it changes, a thin line
-- from the label to the part.
--   faceDeg: the labels stand still, so the car must too: in this frame the
--     full framing holds the car at this side (degrees round from its nose
--     toward its right, as a shot's faceDeg) in place of the idle spin. -35
--     is the concept's: the nose to the screen's left, the near flank in
--     sight. A drag still turns it; resumeAfterSeconds after the last one it
--     turns back (where the spin would have come back), on the garage's
--     own ease (turn.easeSeconds).
--   spots: by category, the point its line ends on, written as a shot's aim
--     is (`aim`, `hub`, `box`). `near`: on the flank the eye is on, whichever
--     that is (box.x's sign and the hub's side follow the eye), so a line
--     never runs through the car to its far side.
export type Spot = { aim: string, hub: string?, box: { x: number, y: number, z: number }, near: boolean? }
GarageConfig.pins = {
	faceDeg = -35,
	spots = {
		-- The door's skin, under the glass.
		paint = { aim = "box", box = { x = 1, y = 0.5, z = -0.15 }, near = true },
		-- The front wheel on the near flank: the one in sight at this pose,
		-- and the one WHEELS' close shot shows, so the line holds there too
		-- (the rear one, the concept's, is behind the body at -35).
		rims = { aim = "hub", hub = "FR", box = { x = 1, y = 0.22, z = 0.62 }, near = true },
		-- The front plate.
		plates = { aim = "box", box = { x = 0, y = 0.3, z = 1 } },
		-- The near headlight.
		lights = { aim = "box", box = { x = 0.8, y = 0.5, z = 0.97 }, near = true },
		-- The windscreen's top edge.
		decal = { aim = "box", box = { x = 0, y = 0.9, z = 0.28 } },
		-- The pipes.
		exhaust = { aim = "outlets", box = { x = 0, y = 0.22, z = -1 } },
	} :: { [string]: Spot },
}

-- Moving between shots, outside the garage (its own is `turn`; arriveDeg is
-- for both): the camera takes UITheme.motion.camera (0.8 s,
-- Sine in-out) from wherever it was; the turntable eases to the shot's
-- angle with this time constant (seconds) and has arrived within
-- arriveDeg, when a shot's onArrive (REV's burst) runs. 0.25 s took about
-- 1.1 s from 76 degrees away (measured for REV, 2026-09-28).
GarageConfig.focus = { easeSeconds = 0.25, arriveDeg = 1.5 }

-- The panel's views: per category, its sub-tabs in order (more than one
-- shows them as a row of words), each with its label and shot. One view
-- shows no sub-tabs. ids are the panel's, not stored anywhere.
export type View = { id: string, label: string, shot: string }
GarageConfig.views = {
	cars = { { id = "cars", label = "MY CARS", shot = "full" } },
	-- FINISH is a sub-tab of its own (garage-ui-overhaul, 2026-10-06): the
	-- finish pills above the colours took three rows.
	paint = {
		{ id = "colour", label = "COLOUR", shot = "full" },
		{ id = "finish", label = "FINISH", shot = "full" },
		{ id = "tint", label = "TINT", shot = "side" },
	},
	-- 2026-12-17 (the owner's garage tweaks): TYRES, TAIL LIGHTS and the SUN
	-- STRIPS category are out of the garage ("remove the sunstrips tab
	-- entirely for now ... we will add this or flags or something later as
	-- part of an update", "also remove tires option", "remove tail lights,
	-- replace with underglow but no options yet, say coming soon"). Their
	-- items stay in CosmeticsConfig and on saved looks; nothing here lists
	-- them. UNDERGLOW has no items: the panel says COMING SOON
	-- (GarageConfig.soon), the whole car in view (the "side" shot, TINT's,
	-- stood the car under the panel with no items to look at).
	rims = { { id = "rims", label = "RIMS", shot = "wheel" } },
	plates = { { id = "plates", label = "PLATES", shot = "plate" } },
	lights = { { id = "head", label = "HEADLIGHTS", shot = "head" }, { id = "underglow", label = "UNDERGLOW", shot = "full" } },
	-- The body mods of a car with a street kit (Shared.CarMods; the Kamri
	-- '07's, 2026-12-26, nine cars since 2026-12-27). The owner: "something that is more important for
	-- customizing is not so much colors etc but like bumper removals and more
	-- cultural stuff". A tap on a card takes the camera to its part.
	-- MENU is the menu of sections, the rest a section each (what is in
	-- them: StreetKits/Menu, the owner's list of 2026-12-27): no sub-tabs, a
	-- Back over the one open.
	mods = {
		{ id = "menu", label = "MODS", shot = "full" },
		{ id = "deletes", label = "DELETES", shot = "full" },
		{ id = "wear", label = "DAMAGE", shot = "full" },
		{ id = "stance", label = "STANCE", shot = "side" },
		{ id = "parts", label = "PARTS", shot = "full" },
	},
	exhaust = { { id = "tips", label = "TIPS", shot = "exhaustTips" }, { id = "flames", label = "FLAMES", shot = "exhaustFlames" } },
} :: { [string]: { View } }

-- The sub-tabs with nothing to pick yet: the panel shows COMING SOON in
-- place of items (a GarageConfig.views id).
GarageConfig.soon = { underglow = true } :: { [string]: boolean }

-- A headlight colour tapped: the lamps blink this many times, off for
-- offSeconds and back on for onSeconds each, so the colour reads lit.
GarageConfig.headFlash = { blinks = 2, offSeconds = 0.09, onSeconds = 0.14 }
-- The panel's sounds, for this player only (client Garage/GarageSounds):
-- a category or sub-tab, an unbought item previewed, an owned item
-- fitted, a purchase, an error. Picked unheard for the owner to try
-- (garage-polish, 2026-10-05): Roblox's own UI set (clicks, Delete) and
-- Pro Sound Effects' (Creator Store, licensed by Roblox) impact wrench and
-- cash register. A sound that fails to load is skipped. volume 0 mutes one.
GarageConfig.sounds = {
	tab = { id = "rbxassetid://15675032796", volume = 0.5 }, -- Roblox_UI_Small_Click
	tap = { id = "rbxassetid://15675059323", volume = 0.45 }, -- Roblox_UI_Bright_Click
	fit = { id = "rbxassetid://9117704306", volume = 0.3 }, -- Pneumatic Impact Wrench Drill On Off 4 (SFX), 1.1 s
	buy = { id = "rbxassetid://9113728049", volume = 0.5 }, -- Cash Register 2 (SFX), 1.7 s
	error = { id = "rbxassetid://15675075163", volume = 0.45 }, -- Roblox_UI_Delete
	-- Parts going on, by kind (swapSound below; 2026-11-11, unheard like
	-- the rest, Pro Sound Effects on the Creator Store): paint and tint,
	-- and the lamps.
	spray = { id = "rbxassetid://9113046623", volume = 0.4 }, -- Aerosol Spray Can 4 (SFX), 1.2 s
	switch = { id = "rbxassetid://9119717523", volume = 0.5 }, -- Switch Click On Or Off Toggle Button 2 (SFX), 0.4 s
} :: { [string]: { id: string, volume: number } }

-- The panel's motion (garage-polish): a card shrinks to pressScale while
-- pressed, pops to popScale and back when its item is fitted or bought,
-- and the cash readout counts down over cashCountSeconds after a purchase.
GarageConfig.feel = { pressScale = 0.96, popScale = 1.06, cashCountSeconds = 0.6 }

-- A PC's peek (ui-polish, 2026-11-09): the item the pointer rests on shows
-- on the turntable car, unpicked, until the pointer leaves it; a click
-- still previews or fits as before. Seconds the pointer must rest first,
-- so sweeping across a palette does not repaint the car at every swatch:
-- 0.12 feels immediate and skips a swatch crossed in passing; 0 repaints
-- at each, longer reads as lag.
GarageConfig.peekSeconds = 0.12

-- The preview's headlights (and so its tails) are on, so the Lights
-- category's colours show on the turntable; off would leave the lenses as
-- plain glass.
GarageConfig.previewLampsOn = true

-- The view's lights are the interior look's (GarageThemes.themes[].lights,
-- 2026-11-09; until then four lights lived here: key, fill, rim, under).
-- A light with no aimM aims at the turntable's centre this far up (the
-- car's middle). The client scales every view light by
-- 2^(default exposure - the sky option's exposure), so the car reads the
-- same under either sky (night is +0.4 stops; a white car blew out under the
-- key without it, measured 2026-09-28).
GarageConfig.aimHeightM = 0.6

-- The interior's painted-on light (WorldConfig.garage.bakedLight: SurfaceGuis
-- at a LightInfluence below 1) per sky option (SkyConfig ids). The client
-- sets each panel to 1 - (1 - built) * glow: 1 keeps the built value, 0
-- turns the paint into ordinary lit paint. Options not listed keep 1.
-- Night 0.5, measured 2026-09-28: at night the lamp pool lights the strip
-- fittings when a player is near, and at 1 the interior read flat and
-- whitish through the door; at 0 it read as real light pools but would go
-- dark whenever the pool is lighting other lamps. Sunset keeps what the
-- build verified (the pool is dark at golden hour).
GarageConfig.bakedGlow = { sunset = 1, night = 0.5 } :: { [string]: number }
-- Parts whose SurfaceGui glows on purpose (the sign) are left alone.
-- So are the pack showrooms' far view and letters (2026-12-22): lit by the
-- scene, each flat panel of the painting took the light at its own angle, 4-6
-- of 255 brighter than its neighbour, and the sky showed upright bands.
-- Self-lit the joins measure under 1.5.
GarageConfig.bakedGlowSkip = { Fascia = true, StageFar = true, StageMirror = true, StageSky = true, StageLetters = true } :: { [string]: boolean }

------------------------------------------------------------------------
-- Presentation (the owner, 2026-11-11: "work more on the UI as a whole
-- including garage, store ... reffer to ... Garage store presentation";
-- ref/garage-store-presentation.md). Its numbers are the starting values
-- here; TUNING.md "Garage presentation" says which way each moves.
------------------------------------------------------------------------

-- REV (ref §5.1: "Every exhaust, horn and backfire item can be revved and
-- heard instantly"): a button in the garage on every category, held. The
-- turntable car's engine climbs while it is held and falls when it is let
-- go, in the car's own engine loops (CarConfig.effects.engineAudio) at the
-- level of the exhaust showing (bought or only tried on), and letting go
-- from high revs fires that exhaust's pops and flames (ExhaustPops.rev,
-- what the tap-once REV on the EXHAUST row did until now).
--   riseSeconds / fallSeconds: rest to the top held, and back (ref: 0.8,
--     0.6). Shorter is snappier; longer reads as a heavier engine.
--   topFraction: of the car's redline the held revs climb to.
--   popFrom: let go at or above this much of the climb (0..1) and the
--     exhaust pops. Lower pops on a light blip too; above 1 never pops.
--   restGain: the engine's level standing still, times its driving idle.
--     0: silent until REV is held (a car driven in is idling outside, and
--     two idles of one loop comb); raise for an idle in the room.
--   gain: the revs' level, times the driving level.
--   fadeSeconds: the note comes in and goes out over this (no click).
--   blipSeconds: an exhaust tip or flame tapped revs itself once, as if
--     REV were held this long (ref: "auto-revs once (0.5 s blip)"); 0: no
--     blip, only the pops.
--   key: a PC holds this key.
GarageConfig.rev = {
	-- 2026-12-07: tightened for a short, punchy rev-up that always shoots
	-- exhaust flames right after each tap (0.35 / 0.52 = 0.67 >= popFrom 0.6).
	riseSeconds = 0.52,
	fallSeconds = 0.45,
	topFraction = 0.9,
	popFrom = 0.6,
	restGain = 0,
	gain = 1,
	fadeSeconds = 0.08,
	blipSeconds = 0.35,
	key = Enum.KeyCode.R,
}

-- A part going on is heard, by kind (swapSound). Its light across the
-- part, sparks and outline flash (a `swap` table here, client
-- Garage/SwapFx) were built and removed the same day: the owner,
-- 2026-11-11, "the effects in the garage (sparkles/light flashes etc)" are
-- "not great". So were the view's lights rising with the revs (rev.glow)
-- and the tyre-smoke wipe on the way in and out (`wipe`: "the strange
-- transitions are not great"); the plain fade (fadeSeconds) is back.
-- What a part going on sounds like, by the panel's set (a GarageConfig.views
-- id): a key of `sounds`. A set not listed plays `fit`, the impact wrench
-- every fit had until now (ref §7: "rims get an air wrench ... paint a spray
-- hiss, lights an electrical click").
GarageConfig.swapSound = {
	colour = "spray",
	finish = "spray",
	tint = "spray",
	head = "switch",
	tail = "switch",
	decal = "tap",
	-- (MODS: the films and the dust, which are not bolted on.)
	film = "tap",
	-- 2026-12-07: no impact-wrench drilling noise when swapping exhaust tips or flames.
	tips = "",
	flames = "",
} :: { [string]: string }

-- Leaving with an item tried on and not bought (ref §8.1): this is said.
GarageConfig.previewDroppedText = "Tried-on items came off. Buy one to keep it"

-- BUY without the cash (ref §6, "Price can't afford"): the button shakes
-- this far, this many times, over this long, and turns the warning red.
GarageConfig.cantAfford = { px = 7, cycles = 3, seconds = 0.3 }

-- The reveal (ref §9, "Every unlock gets a reveal beat, scaled by rarity"):
-- the moment after something becomes yours (bought in the garage or the
-- store, opened from the daily case) a card of it comes up, by tier
-- (CaseConfig.tiers; an item the case does not hold is rare when marked
-- rare, epic when sold for Robux, otherwise common). It only ever plays
-- after the server has said the thing is yours. A tap at any point jumps
-- to the card; another sends it away.
--   charge: the wait before the card, seconds: the dim and the glow
--     building (ref: none, 0.3, 0.6, 1.0). This is
--     the anticipation; 0 for a tier shows its card at once.
--   hold: how long the card then stays before going by itself.
--   repeatShorten: a tier seen before this session plays its charge and
--     hold times this (ref: 0.5).
--   dim: how dark the screen goes behind it from `dimFrom` up (0 none).
--   tremblePx: the sealed card shakes this much while it charges, by
--     tier (the card, not the camera: the owner had camera shake taken
--     off the drive feels, 2026-11-10). 0: still.
--   popSeconds / outSeconds: the card's arrival and its going.
--   boxSeconds: the daily case's shake before it opens.
GarageConfig.reveal = {
	charge = { common = 0, rare = 0.3, epic = 0.6, legendary = 1 } :: { [string]: number },
	hold = { common = 0.9, rare = 1.3, epic = 1.6, legendary = 2 } :: { [string]: number },
	repeatShorten = 0.5,
	dim = 0.5,
	dimFrom = "rare",
	tremblePx = { common = 0, rare = 2, epic = 4, legendary = 6 } :: { [string]: number },
	popSeconds = 0.32,
	outSeconds = 0.18,
	-- The daily case shakes this long before its lid goes and the reveal
	-- plays (ref: "it shakes over 0.6 s, the lid bursts").
	boxSeconds = 0.6,
}

-- The dealership (GarageView's "dealer" mode, UI/Screens/DealerLot,
-- 2026-12-10). The same turntable, drag and spin as the garage, in the
-- dealership's room (GarageThemes.DEALER), with a car the player does not
-- own. One layout, round three's LINEUP (the owner, 2026-12-10: "narrow to
-- layout 2"; GALLERY, COMPARE and GARAGE removed): the card at the right,
-- the cars on a rail along the whole foot. The screen says where the room
-- left of the card has its middle and the car is turned to stand in it.
--   lift      how far the car is raised, of the screen's height: the rail
--             takes the foot, so it stands higher than in the garage. Was
--             0.06 with the strip between BACK and the card. The builder's
--             guess; not yet seen.
--   framing   how much further back than the fit the camera stands
--             (GarageView.setFraming; 1 is the garage's fit). GARAGE (D),
--             removed, stood it at 1.25.
--   shift     how far right of the room's middle the car (and its
--             platform) stands, of the screen's width: the middle of the
--             room left of the card read a little far left (the owner,
--             2026-12-10: "move the platform a bit more to the right in the
--             room, just a bit so its more centered"; was 0). With the
--             STACK card on a phone the car stood about 0.145 left of the
--             screen's middle; 0.04 brought it to about 0.105, then 0.03
--             ("move it back to the left by 1%") to about 0.115.
--   pc        a PC's layout, RAIL, with the list at the right
--             (DealerLot; a phone keeps the rail): the room left of it is
--             narrower, so the camera stands further back (at 1.05 the
--             Batrol ran off the screen's left at 1024 x 603). First 1.2
--             with the car 0.09 up; then the owner: "move everything a bit
--             higher or maybe the view or something so there isnt soo much
--             floor": 1.1 and 0, the car bigger and lower, its turntable
--             just over the name (the Batrol side-on still clear of the
--             screen's left and the list, 2026-12-16).
--   statNames the stat bars' words. One, TOP SPEED (the owner, 2026-12-16:
--             "remove drift as a scale option"). Were TOP SPEED and DRIFT
--             (2026-12-10: "leave the 'stats' thing alone just had speed
--             and something else maybe"), and four before (ACCEL and GRIP).
--   stats     each car's bars, 0 to 10, in statNames' order. DISPLAY ONLY:
--             every car shares the arcade drive (CarConfig.arcade), so these
--             are not read off the handling. The builder's guesses from
--             each car's weight and drive (RWD drifts best), for the owner
--             to set. A car not listed shows `default`.
GarageConfig.dealer = {
	lift = 0.07,
	framing = 1.05,
	shift = 0.03,
	pc = { framing = 1.1, lift = 0 },
	-- The platform's light from one car's class to the next's (Theme.carClass).
	seamSeconds = 0.35,
	statNames = { "TOP SPEED" },
	-- What each car is for: the tabs over the dealership's list and MY CARS'
	-- (DealerMenu). The owner's own list, 2026-12-27 ("sort the cars as so"):
	-- "style becomes the tabs, and rarity stays as the card colour ... Swap
	-- your SEDAN and SUV tabs for these". (Those two went by weight, with the
	-- Shabah named a saloon by hand.) A new car needs its line here
	-- (GarageConfig.spec).
	styles = {
		kamri = "STREET",
		kamri07 = "STREET",
		kamrilux = "STREET",
		kamri12 = "STREET",
		karolla = "STREET",
		sonatta = "STREET",
		akord = "STREET",
		altema = "STREET",
		kabris = "STREET",
		krownvik = "STREET",
		krownvikfleet = "STREET",
		batrol = "DUNE",
		kruzer80 = "DUNE",
		kruzer300 = "DUNE",
		hailuks = "DUNE",
		tahu = "DUNE",
		ghawwasa = "LUXURY",
		lekzas = "LUXURY",
	} :: { [string]: string },
	default = { 6 },
	stats = {
		kamri = { 6 },
		kamri07 = { 6 },
		kamri12 = { 7 },
		sonatta = { 6 },
		akord = { 6 },
		krownvik = { 7 },
		krownvikfleet = { 7 },
		lekzas = { 8 },
		tahu = { 6 },
		kruzer80 = { 6 },
		kruzer300 = { 7 },
		hailuks = { 6 },
		kabris = { 7 },
		kamrilux = { 6 },
		karolla = { 6 },
		ghawwasa = { 7 },
		altema = { 6 },
		batrol = { 7 },
	} :: { [string]: { number } },
}

-- A pack's showroom (GarageView's "pack" mode, client PackShow and
-- UI/Screens/PackShow; the owner, 2026-12-22: "build a store page for them
-- as well and make it as appealing, interactive, cool as possible with
-- effects etc"). The pack's real car on the turntable: it arrives as the
-- factory made it and the pack goes on a part at a time, the camera going
-- to each; then every part is a tile that sends the camera to it.
--   rooms    each pack's own place out of doors (GarageThemes kind
--            "stage"). For their first hours they were the dealership's two
--            rooms; the owner, 2026-12-22: "it needs to look very different
--            to the dealership in all ways".
--   cover    seconds to black, and back, between one pack's place and the
--            other's
--   framing, lift   as GarageConfig.dealer's
--   opening  seconds: `first` the factory car alone, `travel` the camera on
--            its way to a part before it goes on, `look` on the part after,
--            `tile` between the tiles that need no camera
--   shots    the shot a part is shown in (GarageConfig.shots, or FULL)
--   sounds   what a part going on sounds like (GarageConfig.sounds); an
--            exhaust or a flame revs the car instead
export type ModLook = { id: string, name: string, at: number, set: { [string]: string }, stance: { [string]: number }?, spot: Spot }
export type ModShow = {
	name: string,
	spin: number,
	after: number,
	first: { spin: number, from: number, to: number, wait: number },
	face: { [string]: string },
	off: { [string]: string },
	tints: { [string]: string },
	whole: Spot,
	span: number,
	hurry: number,
	home: { at: number, span: number },
	looks: { ModLook },
}
GarageConfig.packs = {
	rooms = { starter = "packStarter", vip = "packVip" } :: { [string]: string },
	framing = 0.9,
	lift = 0.07,
	cover = 0.16,
	-- Where the line from a thing's name ends on the car (Spot, as the
	-- phone's pins).
	spots = {
		paint = { aim = "box", box = { x = 1, y = 0.5, z = -0.15 }, near = true },
		finish = { aim = "box", box = { x = 0.6, y = 0.62, z = 0.7 }, near = true },
		rims = { aim = "hub", hub = "FR", box = { x = 1, y = 0.22, z = 0.62 }, near = true },
		tint = { aim = "box", box = { x = 0.9, y = 0.78, z = -0.1 }, near = true },
		exhaust = { aim = "outlets", box = { x = 0, y = 0.22, z = -1 } },
		flame = { aim = "outlets", box = { x = 0, y = 0.22, z = -1 } },
	} :: { [string]: Spot },
	opening = { first = 0.7, travel = 0.6, look = 0.65, cabin = 1.3, tile = 0.12, from = { starter = "paint_sand", vip = "paint_silver" } :: { [string]: string } },
	words = { paint = "PAINT", finish = "FINISH", rims = "WHEELS", tint = "TINT" } :: { [string]: string },
	-- Names too long for a card.
	names = { exhaust_twin = "CHROME TIPS", exhaust_titanium = "TITANIUM TIPS" } :: { [string]: string },
	order = { "paint", "finish", "rims", "tint", "exhaust", "flame" },
	-- What a finish's picture is laid on: a darker steel than the silver paint
	-- beside it, or the two were the same picture twice.
	finishOn = Color3.fromHex("#4E5866"),
	-- The packs whose showroom offers the others, when it was opened from the
	-- store or the dealership on that pack (the owner, 2026-12-23: "if i click
	-- vip from store i shouldnt have the option to view starter from there ...
	-- but from starter let me go back and fourth").
	switch = { starter = true } :: { [string]: boolean },
	-- A pack whose car shoots its flames by itself as it stands there (the
	-- owner, 2026-12-23: "for the vip - have it shoot flames every now and
	-- then while inspecting/rotation"). Seconds: `first` after the car is
	-- dressed, `every` between two; `within`: only while the tail is this many
	-- degrees or less from facing the eye, or they burn unseen.
	flames = { vip = { first = 2.5, every = NumberRange.new(4.5, 8), within = 100 } } :: { [string]: { first: number, every: NumberRange, within: number } },
	-- A pack whose car's own cabin is a thing to see (the owner,
	-- 2026-12-22: "the camry should show the interior"): its card's name; the
	-- camera goes in (shots.cabin). None since the Kabris took the Kamri Lux's
	-- place in the Starter (2026-12-31); the Lux's was { starter = "LUX INTERIOR" }.
	cabin = {} :: { [string]: string },
	-- The mods show (the owner, 2026-12-31: "make some cool animation to
	-- indicate all the customizations you can make to the caprice with the mods.
	-- smooth, createice and continuous"; 2027-01-01, of the picture whose panels
	-- float off: "it should be really cool 3d version of 6a, lift and land ...
	-- jus a quick lift and" land; then, of it lifting every panel for every mod
	-- without end: "while it rotates it should show each thing like 1/2 times and
	-- be respective of what the angle is at that point of the rotiation - not go
	-- on endlessly. also it should show the stance briefly"). One turn: seen from
	-- the front all its panels lift off at once and land; then each mod goes on as
	-- its own side comes round, only the panels it is about leaving the car, and
	-- stays on; at the front again all of them fly back on together, and that is
	-- the end of it.
	--   name     its card's; `count` is put before it (every part the garage
	--            has for the car). Also what a whole car's landing is called
	--   spin     degrees a second: a round is 30 s
	--   after    seconds the finished car stands named before the show begins
	--   first    the first lift is seen from the front, where the bonnet and the
	--            nose are (the opening ends at the tail): the car swings round at
	--            `spin` degrees a second until its front is `from` to `to` the
	--            eye, and the panels leave as it slows (past 325 they would land
	--            too late for the nose, and it a whole turn away). Lifts anyway
	--            after `wait` seconds (a hand holding the car)
	--   hurry    it swings round like that too when the next mod is further off
	--            than this many degrees (the car turned by hand, one missed)
	--   face     what the car wears on the card's picture
	--   off      every panel off: what the car wears while all are up
	--   tints    a finish, and the panel that leaves to come back in it
	--   whole    where the name's line ends with the car as it came
	--   span     a mod begins while the car is at its `at` or this many degrees
	--            past it (a hand may turn the car: what was missed comes the next
	--            time its side does)
	--   home     the same for the last lift, once all of them have been on
	--   looks    one after another: the side facing the eye as it begins, `at`
	--            (0 the nose, 90 its right side, 180 the tail, 270 its left), the
	--            parts on from there (CarMods; each keeps the ones before it), the
	--            `stance` in mm and degrees (CarMods.sliders), and where the line
	--            from the name ends. Leave 36 degrees between two whose panels
	--            fly: 3 s, a flight and a second to look
	mods = {
		starter = {
			name = "BODY MODS",
			spin = 12,
			after = 1.6,
			first = { spin = 130, from = 270, to = 325, wait = 5 },
			face = { misc_front = "on", front_bumper = "off", bonnet_finish = "satin black" },
			off = { front_bumper = "off", rear_bumper = "off", fenders = "both off", bonnet = "off" },
			tints = { bonnet_finish = "bonnet" },
			whole = { aim = "box", box = { x = 0.3, y = 0.58, z = 0.68 } },
			span = 34,
			hurry = 60,
			home = { at = 338, span = 50 },
			looks = {
				{ id = "nose", name = "BARRED NOSE", at = 335, set = { misc_front = "on", front_bumper = "off", bonnet_finish = "satin black" }, spot = { aim = "box", box = { x = 0, y = 0.44, z = 1 } } },
				{ id = "engine", name = "TWIN RED FILTERS", at = 20, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off" }, spot = { aim = "box", box = { x = 0.35, y = 0.58, z = 0.72 } } },
				{ id = "low", name = "LOWERED", at = 65, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off" }, stance = { front = -70, rear = -70 }, spot = { aim = "hub", hub = "FR", box = { x = 1, y = 0.2, z = 0.6 } } },
				{ id = "wide", name = "WHEELS LEANED", at = 108, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off" }, stance = { front = -70, rear = -70, camberFront = 12, camberRear = 12, widthFront = 50, widthRear = 50 }, spot = { aim = "hub", hub = "RR", box = { x = 1, y = 0.2, z = -0.6 } } },
				{ id = "bare", name = "BARE BACK END", at = 152, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off", misc_rear = "on", rear_bumper = "off" }, stance = { front = -70, rear = -70, camberFront = 12, camberRear = 12, widthFront = 50, widthRear = 50 }, spot = { aim = "box", box = { x = 0, y = 0.2, z = -0.98 } } },
				{ id = "flaps", name = "RED MUD FLAPS", at = 207, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off", misc_rear = "on", rear_bumper = "off", misc_sides = "on" }, spot = { aim = "box", box = { x = -0.9, y = 0.12, z = -0.78 } } },
				{ id = "fender", name = "FENDER OFF", at = 246, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off", misc_rear = "on", rear_bumper = "off", misc_sides = "on", fenders = "left off" }, spot = { aim = "box", box = { x = -0.95, y = 0.5, z = 0.62 } } },
				{ id = "high", name = "LIFTED", at = 292, set = { misc_front = "on", front_bumper = "off", misc_engine = "on", bonnet = "off", misc_rear = "on", rear_bumper = "off", misc_sides = "on", fenders = "left off" }, stance = { front = 55, rear = 55 }, spot = { aim = "hub", hub = "FL", box = { x = -1, y = 0.3, z = 0.6 } } },
			},
		},
	} :: { [string]: ModShow },
	-- How it is played (client Garage/ModsPlay). Seconds: `up` the panels off and
	-- floating (they leave quickly and slow all the way), `down` the drop,
	-- `rest` landed, at the least, `stand` the body to another stance, `tint` a
	-- panel's new colour in the air, `part` a small part going on or off.
	-- `bounceMm` how far the body comes up as they all leave and dips under them
	-- landing; `some` of it when only a panel or two do.
	fly = { up = 0.95, down = 0.36, rest = 1.1, stand = 0.9, tint = 0.5, part = 0.6, bounceMm = 14, some = 0.5 },
	-- The pack's car in Arabic, after its name and on the pack's previews (the
	-- owner, 2026-12-23: "for the ghost thing it would be cool if u put the
	-- arabic name also"): al-shabah, "the ghost", what the car is called there
	-- (the owner's own check, the same day; not shaikh, which differs by dots).
	arabic = { vip = "الشبح" } :: { [string]: string },
	-- Its courtesy light, on all the while: the seats show through the glass
	-- from outside too. From the driver's seat, studs.
	cabinLight = { at = Vector3.new(1.7, 2.2, 1), brightness = 1.1, range = 9, color = Color3.fromRGB(255, 226, 196) },
	shots = { paint = "full", finish = "head", rims = "wheel", tint = "side", exhaust = "exhaustTips", flame = "exhaustFlames", cabin = "cabin" } :: { [string]: string },
	sounds = { paint = "spray", finish = "spray", rims = "fit", tint = "spray" } :: { [string]: string },
}

return GarageConfig
