--!strict
-- The arcade drive (2026-11-06). The owner: "please just perfect the
-- drifting here - its been so long and i really dont like anything of what
-- we have - it needs to feel really good for like the 10 year olds that are
-- going to play this".
--
-- Every earlier drive stacked assists on a tyre model: a throw controller,
-- a flick timer, a gas hold, a feather, a kick, a line, each with its own
-- gate, latch and timer. Those gates are where the snaps and "limit stops"
-- came from. This is one small set of continuous laws instead. Nothing in it
-- switches on a threshold: the one drift flag only moves how much grip the
-- tyres have, and that grip eases in and out.
--
--   * The car goes where its nose points, as fast as the tyres allow. The
--     velocity turns toward the nose at alignRate (gripping) or
--     driftAlignRate (sliding), never harder than gripG / driftG. That cap
--     is the drift: turn the nose faster than the tyres can bend the path
--     and the car slides.
--   * The wheel turns the nose. Gently it is a road car (the yaw rate a
--     wheel at that angle gives). Hard over at speed it asks for more yaw
--     than the tyres can follow, so the tail steps out on its own: no button
--     needed. Once sliding, the wheel sets the angle (full lock = driftAngle,
--     half = half), the other way swings it across, let go and it
--     straightens.
--   * The handbrake (Space, the phone's lever) lets the tyres go and the
--     wheel spins the car round: a tap swings it out, held it goes all the
--     way round, and on release it finishes the turn the way it was going.
--   * A slide keeps its speed: most of the sideways speed the tyres take
--     away is handed back along the path (keepSpeed).
--
-- The weave (2026-11-27). The owner, with three clips of a sim car cutting
-- through highway traffic at 140 to 160 km/h (ig_vids): "study those videos
-- and then replicate that exact drivestyle in my game". Timed off them frame
-- by frame: a slide of 25 to 40 degrees held one to two seconds, the other
-- way across in about 0.65 s (30 degrees left, straight 0.3 s later, 25
-- right 0.35 s after that), the angle still opening to 40 for the next half
-- second of the hold, 40 back to straight in 0.4 s with no wobble, the speed
-- never dropping, and the car running on down its lane the whole time (it
-- goes past a truck a lane away at 40 degrees without closing on it). These
-- make that out of the laws above, each off for a feel that leaves its
-- number at the neutral value:
--
--   * The swing has a pace. Sliding, the nose closes on its angle no faster
--     than swingRateDegPerSec (0 = no cap), so a swing across is one even
--     sweep through straight, not a lunge that dies away. A spin (past
--     finishTurnFromDeg) comes round at its own, spinRateDegPerSec.
--   * The angle opens while the slide is held. It lands at angleStartShare
--     of driftAngleDeg and opens to all of it over angleBuildSeconds, so a
--     held slide is still moving (a flat trace reads as a limit stop) and a
--     quick left-right stays shallow. A swing across lands shallower still
--     (flickDipShare, fading over flickBuildSeconds).
--   * It starts sooner: the wheel thrown past slideAtSteer lets the tyres
--     go at once (and steerAsk, slideFromSteer, slideStartDeg are keener);
--     and it settles sooner (angleResponseSeconds, driftYawResponseSeconds).
--   * A weave runs on down the road. Sliding, the tyres bend the path
--     toward the nose (driftG), so the first slide of a left-right-left
--     leaves the whole weave pointing a few degrees its way: equal holds
--     each side took the car 35 m across in six seconds (a carriageway is
--     32 m), where the clips' car stays within a lane or two for a whole
--     clip. So the slide also pushes back against however far the path has
--     lately turned (bend, which forgets over lineForgetSeconds sliding
--     and lineGripForgetSeconds gripping), by up to lineG: a weave centres
--     on the way the car was going when it began, and a slide held one way
--     runs on down the road. Highway speeds only (lineSlowKmh up; in town a
--     slide still takes its corner), sliding only, square to the path so it
--     costs no speed, and at the centre of mass so the angle is untouched.
--     lineG 0 = off. The line itself walks toward the side the nose is out
--     on (lineWalkDegPerSec), so a held slide still takes the car that way.
--
-- Pure: no Roblox instances. VehicleSim turns the accelerations into forces.
local Arcade = {}

export type Config = {
	enabled: boolean,
	gripG: number,
	driftG: number,
	driftGSlow: number,
	scrubShare: number,
	slowKmh: number,
	fastKmh: number,
	alignRate: number,
	driftAlignRate: number,
	keepSpeed: number,
	gripKeepSpeed: number,
	maxYawRateDegPerSec: number,
	steerAsk: number,
	slideFromSteer: number,
	yawResponseSeconds: number,
	driftYawResponseSeconds: number,
	maxYawAccelDegPerSec2: number,
	driftAngleDeg: number,
	liftAngleScale: number,
	angleResponseSeconds: number,
	swingRateDegPerSec: number,
	spinRateDegPerSec: number,
	angleStartShare: number,
	angleBuildSeconds: number,
	flickDipShare: number,
	flickBuildSeconds: number,
	lineG: number,
	lineFullDeg: number,
	lineForgetSeconds: number,
	lineGripForgetSeconds: number,
	lineSlowKmh: number,
	lineFastKmh: number,
	lineWalkDegPerSec: number,
	lineWalkSeconds: number,
	steerPathG: number,
	steerPathGSlow: number,
	yawBrakeShare: number,
	slideStartDeg: number,
	slideKeepDeg: number,
	slideAtSteer: number,
	slideMinKmh: number,
	gripLoseSeconds: number,
	gripReturnSeconds: number,
	handbrakeSpinDegPerSec: number,
	handbrakeDecel: number,
	finishTurnFromDeg: number,
	driftDragG: number,
	launchG: number,
	brakeG: number,
}

export type State = {
	grip: number, -- 1 = the tyres hold, 0 = fully sliding
	drifting: boolean,
	held: number, -- -1..1: how long the car has been sliding, and which way (+ = nose right), eased over angleBuildSeconds
	bend: number, -- deg, + = right: how far the path has lately turned (forgets over lineForgetSeconds)
	lastCourse: number?, -- the way the car was travelling a step ago, while moving
	walk: number, -- deg, + = right: how far a held slide has walked its line toward the nose's side
	cross: number, -- 1 as a slide swings through straight from a held slide the other way, then fading over flickBuildSeconds
	lastSide: number, -- which side the nose was out on a step ago (-1, 0, 1)
}

export type Input = {
	throttle: number, -- 0..1
	steer: number, -- -1..1, + = right
	handbrake: boolean,
	vLong: number, -- m/s along the nose
	vLat: number, -- m/s to the nose's right
	yawRateDeg: number, -- + = turning right
	lockDeg: number, -- steering lock (steering.maxSteerDeg)
	wheelbaseM: number,
	gravity: number, -- m/s²
	grounded: number, -- 0..1, the share of wheels on the ground
	dt: number,
	-- The way the car is travelling over the ground, degrees, + = further
	-- right (any zero): what the line reads the path's turn from.
	courseDeg: number,
}

export type Output = {
	latAccel: number, -- m/s², along the body's right
	longAccel: number, -- m/s², along the nose (speed kept, slide drag, handbrake)
	yawAccelDeg: number, -- deg/s², + = right
	noseDeg: number, -- the nose's angle right of the velocity, ±180
	visualSteerDeg: number, -- the front wheels as drawn
	drifting: boolean,
	grip: number,
}

function Arcade.new(): State
	return { grip = 1, drifting = false, held = 0, bend = 0, walk = 0, cross = 0, lastSide = 0 }
end

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- ±180
local function wrap(deg: number): number
	return (deg + 180) % 360 - 180
end

function Arcade.step(cfg: Config, state: State, inp: Input): Output
	local dt = math.max(inp.dt, 1e-4)
	local vLong, vLat = inp.vLong, inp.vLat
	local speed = math.sqrt(vLong * vLong + vLat * vLat)
	local kmh = speed * 3.6
	local steer = math.clamp(inp.steer, -1, 1)
	-- The nose's angle right of the velocity: + = nose right of the path.
	local nose = if speed > 1 then -math.deg(math.atan2(vLat, vLong)) else 0
	local forward = vLong > -0.5

	-- 1. Sliding or not. Only moves the tyres' grip, which eases.
	local slideAngle = math.abs(nose)
	-- The wheel thrown past slideAtSteer at speed lets the tyres go at once,
	-- before the nose is out: waiting for slideStartDeg, the tyres held
	-- gripG for the first third of a second of every slide and bent the
	-- path 4 degrees its way, and a weave never got that back (23 m across
	-- in six seconds of even holds). Over 1 = never: the nose has to be out.
	local thrown = forward and kmh >= cfg.slideMinKmh and math.abs(steer) >= cfg.slideAtSteer
	if inp.handbrake and kmh >= cfg.slideMinKmh * 0.4 and forward then
		state.drifting = true
	elseif not state.drifting then
		state.drifting = thrown or (forward and kmh >= cfg.slideMinKmh and slideAngle >= cfg.slideStartDeg)
	else
		state.drifting = thrown or (kmh >= cfg.slideMinKmh * 0.6 and slideAngle >= cfg.slideKeepDeg)
	end
	local gripTarget = if state.drifting then 0 else 1
	local tau = if gripTarget < state.grip then cfg.gripLoseSeconds else cfg.gripReturnSeconds
	state.grip += (gripTarget - state.grip) * (1 - math.exp(-dt / math.max(tau, 1e-3)))
	local grip = state.grip
	local loose = 1 - grip

	-- 2. The path follows the nose: sideways speed dies away, capped by what
	-- the tyres can do. Sliding, most of what it takes is handed back along
	-- the path so the slide keeps its speed.
	local rate = lerp(cfg.driftAlignRate, cfg.alignRate, grip)
	-- Sliding grip by speed: in town (slowKmh and under) a slide still takes
	-- the corner (driftGSlow); on the highway (fastKmh and over) it runs on
	-- down the road (driftG).
	local fast = math.clamp((kmh - cfg.slowKmh) / math.max(cfg.fastKmh - cfg.slowKmh, 1), 0, 1)
	-- How far the path has lately turned (the line's), as it really went:
	-- the change in the way the car is travelling. Read, not summed from the
	-- pushes below, because the engine pushes along the nose too (as much of
	-- a slide's bend as the tyres on full gas, and a line that could not see
	-- it left a weave 27 m across where the laws alone gave 6); and read
	-- from the velocity itself, not worked out as the yaw less the change in
	-- the nose's angle, which was out by half the yaw gained in every step
	-- (it cancels over a swing only while every frame is as long as the
	-- last: one weave in three lost a degree and a half to it and went 12 m
	-- across where the others went 3). Only highway speeds count
	-- (lineSlowKmh up to lineFastKmh: a corner in town is a turn, not a
	-- wander), it never holds more than twice lineFullDeg, and gripping it
	-- is forgotten in lineGripForgetSeconds: a slide starts from the way the
	-- car is going then, whatever it did on the way there.
	local highway = math.clamp((kmh - cfg.lineSlowKmh) / math.max(cfg.lineFastKmh - cfg.lineSlowKmh, 1), 0, 1)
	if speed > 3 and forward then
		local last = state.lastCourse
		if last then
			state.bend += math.clamp(wrap(inp.courseDeg - last), -5, 5) * highway
		end
		state.lastCourse = inp.courseDeg
	else
		state.lastCourse = nil
	end
	-- The line walks toward the side the nose is out on, lineWalkDegPerSec
	-- of a held slide: with a key or a phone's arrow a slide is the only
	-- steering there is past a tap, and a line that held the path where it
	-- was left a held arrow sliding the car straight on (1 m a second
	-- across, and back to its old way on letting go). The walk forgets over
	-- lineWalkSeconds, so one held slide turns the car's way a few degrees
	-- and no further, and a weave, whose first slide would otherwise leave
	-- every swing after it off to that side, comes back to its lane.
	state.walk += (math.clamp(nose / 10, -1, 1) * cfg.lineWalkDegPerSec * (1 - grip) * highway - state.walk / math.max(cfg.lineWalkSeconds, 1e-3)) * dt
	local most = 2 * cfg.lineFullDeg
	local forget = math.exp(-dt / math.max(lerp(cfg.lineForgetSeconds, cfg.lineGripForgetSeconds, grip), 1e-3))
	state.bend = math.clamp(state.bend, -most, most) * forget
	-- (Gripping, the walk goes with the bend: the car's way now is the line.)
	state.walk *= lerp(1, forget, grip)
	local slideG = lerp(cfg.driftGSlow, cfg.driftG, fast)
	local capG = lerp(slideG, cfg.gripG, grip)
	-- Past 60 degrees the tyres are scrubbing sideways and bite harder, so
	-- the car comes round to follow its nose rather than skate backwards.
	local scrub = math.clamp((slideAngle - 60) / 60, 0, 1)
	capG += scrub * (cfg.gripG - capG) * cfg.scrubShare
	local cap = capG * inp.gravity * inp.grounded
	local latAccel = math.clamp(-vLat * (1 - math.exp(-rate * dt)) / dt, -cap, cap)
	local longAccel = 0
	-- The wheel steers the path (2026-12-05). The owner, of the weave: "they
	-- are not like the video and do not grant the same level of control".
	-- Measured on it: a right-then-left lane change left the path 2.3 degrees
	-- off and the car 12 m across in 3.5 s, because going in the path bent at
	-- the tyres' full grip and coming back only at the slide's (0.3 g) while
	-- the line pushed against both. In the clips the car is placed: it takes
	-- a lane in about a second at 30-40 degrees and is straight in it after.
	-- So sliding, the path bends by the wheel, not toward the nose: the wheel
	-- over pushes it square to the path at steerPathG (steerPathGSlow in town),
	-- the same strength either way, nothing once the wheel is centred. The
	-- nose still chases the wheel's angle, so the slide looks as before; it no
	-- longer drags the path round with it. Not on the lever, nor far round
	-- (past 60 degrees the old law brings the car round to follow its nose),
	-- so spins are unchanged. 0 = off (the path follows the nose, capped).
	local steerShare = 0
	if cfg.steerPathG > 0 and forward and speed > 1 and not inp.handbrake then
		steerShare = loose * (1 - math.clamp((slideAngle - 60) / 30, 0, 1))
		latAccel *= 1 - steerShare
		local pathG = lerp(cfg.steerPathGSlow, cfg.steerPathG, fast)
		local push = steer * pathG * inp.gravity * steerShare * inp.grounded
		-- Square to the path, to its right: vLong / speed of it across the
		-- body, -vLat / speed of it along the nose.
		latAccel += push * vLong / speed
		longAccel -= push * vLat / speed
	end
	if forward and speed > 1 then
		local vLat2 = vLat + latAccel * dt
		local lost = speed - math.sqrt(vLong * vLong + vLat2 * vLat2)
		local keep = lerp(cfg.keepSpeed, cfg.gripKeepSpeed, grip)
		longAccel += keep * math.max(lost, 0) / dt
		-- A little drag sideways, more the further round. Along the nose it
		-- also pushes the path away from the nose (at 37 degrees a third of
		-- it goes sideways), which the old law's bend toward the nose hid;
		-- where the wheel steers the path it acts along the path, so it only
		-- costs speed and the wheel alone moves the car across.
		local drag = cfg.driftDragG * inp.gravity * math.abs(math.sin(math.rad(nose))) * loose * inp.grounded
		longAccel -= drag * (1 - steerShare) + drag * steerShare * vLong / speed
		latAccel -= drag * steerShare * vLat / speed
	end
	if inp.handbrake and speed > 0.5 then
		longAccel -= cfg.handbrakeDecel * inp.grounded * (if vLong >= 0 then 1 else -1)
	end
	-- The line: sliding on the highway, a push square to the path against
	-- however far it has lately turned.
	if cfg.lineG > 0 and forward and speed > 1 then
		local back = -math.clamp((state.bend - state.walk) / math.max(cfg.lineFullDeg, 1e-3), -1, 1)
		local push = back * cfg.lineG * inp.gravity * loose * highway * inp.grounded
		local noseRad = math.rad(nose)
		latAccel += push * math.cos(noseRad)
		longAccel += push * math.sin(noseRad)
	end
	-- How fast the path is turning, + = right, from the push just worked out.
	local pathRate = if speed > 1 then math.deg((latAccel * vLong - longAccel * vLat) / (speed * speed)) else 0

	-- 3. The nose. Gripping, the wheel asks for the yaw a car at that steer
	-- angle makes (reversing turns the other way), capped. Sliding, the
	-- wheel sets the angle and the nose turns with the path to hold it.
	local steerRad = math.rad(steer * inp.lockDeg)
	local geometric = math.deg(vLong * math.tan(steerRad) / math.max(inp.wheelbaseM, 0.5))
	-- At speed a wheel at any angle asks for more yaw than the tyres can
	-- bend the path (0.3 steer at 100 km/h asked for 118 deg/s against 23):
	-- every lane change slid. So the ask is also held to what the tyres can
	-- follow at this speed. Up to slideFromSteer of the wheel that is all it
	-- asks, so the car corners; from there to full lock the ask climbs to
	-- steerAsk times it, so the tail steps out, and at full lock at once.
	local follow = math.deg(cfg.gripG * inp.gravity / math.max(speed, 1))
	local mag = math.abs(steer)
	local over = math.clamp((mag - cfg.slideFromSteer) / math.max(1 - cfg.slideFromSteer, 1e-3), 0, 1)
	over = over * over * (3 - 2 * over)
	-- Reversing never asks past what the tyres follow: full lock backwards
	-- slid 45 degrees at 46 km/h.
	local reach = 1 + (cfg.steerAsk - 1) * over
	if not forward then
		reach = 0.7
	end
	local limit = math.min(cfg.maxYawRateDegPerSec, mag * follow * reach)
	local gripYaw = math.clamp(geometric, -limit, limit)
	-- The gas widens it: full throttle holds driftAngle, a lift tightens it
	-- toward liftAngleScale of that, so the angle breathes with the pedal.
	-- ...and the hold opens it: it arrives at angleStartShare of it and
	-- reaches all of it once the car has been sliding that way a while
	-- (held follows the side the nose is out on, so the opening starts as
	-- the slide lands, not as the wheel goes over: timed from the wheel, a
	-- slide landed at 34 of its 42 degrees already). A swing across starts
	-- from the other side's hold, so it lands shallow and opens again.
	local side = math.clamp(nose / math.max(cfg.driftAngleDeg * cfg.angleStartShare, 1), -1, 1) * loose
	-- A swing across lands shallower still. In the clips a slide out of
	-- straight is at 25 degrees a quarter of a second after the nose goes,
	-- but one that has just swung through straight from the other side
	-- takes 0.45 to 0.6 s to reach 25 (the car's swing being caught), and
	-- is at 40 a second on. So as the nose crosses straight out of a held
	-- slide the angle drops by flickDipShare of driftAngleDeg, and that
	-- fades over flickBuildSeconds. 0 = a swing lands as a slide does.
	local nowSide = if nose > 0.5 then 1 elseif nose < -0.5 then -1 else state.lastSide
	if nowSide ~= state.lastSide then
		if state.lastSide ~= 0 and state.held * nowSide < 0 then
			state.cross = math.clamp(math.abs(state.held), 0, 1) * loose
		end
		state.lastSide = nowSide
	end
	if grip > 0.9 and slideAngle < 0.5 then
		state.lastSide = 0
	end
	state.cross *= math.exp(-dt / math.max(cfg.flickBuildSeconds, 1e-3))
	state.held += (side - state.held) * (1 - math.exp(-dt / math.max(cfg.angleBuildSeconds, 1e-3)))
	local build = math.clamp(state.held * (if steer >= 0 then 1 else -1), 0, 1)
	local open = math.max(lerp(math.clamp(cfg.angleStartShare, 0, 1), 1, build) - cfg.flickDipShare * state.cross, 0.1)
	local wantNose = steer * cfg.driftAngleDeg * open * lerp(cfg.liftAngleScale, 1, math.clamp(inp.throttle, 0, 1))
	local err = wrap(wantNose - nose)
	-- Far round and still turning: finish the turn the way it is going
	-- rather than unwinding it.
	if slideAngle >= cfg.finishTurnFromDeg and inp.yawRateDeg * err < 0 then
		err += if err < 0 then 360 else -360
	end
	local chase = err / math.max(cfg.angleResponseSeconds, 1e-3)
	-- It slows in time (2026-12-05): the nose can shed its turn no faster
	-- than maxYawAccelDegPerSec2, so it turns no faster than it can still
	-- stop from by the time it arrives (using yawBrakeShare of that, to
	-- spare some). Without it the hajwala tune with control came out of
	-- the lever's 360 at 470 degrees a second and went 77 past straight (the
	-- old tune 43). 0 = off.
	if cfg.yawBrakeShare > 0 then
		local stopFrom = math.sqrt(2 * cfg.maxYawAccelDegPerSec2 * cfg.yawBrakeShare * math.abs(err))
		chase = math.clamp(chase, -stopFrom, stopFrom)
	end
	if cfg.swingRateDegPerSec > 0 then
		-- The swing's pace; one already turning faster keeps its rate. A
		-- spin is not a swing: far enough round to be finished the way it
		-- is going, it comes round at spinRateDegPerSec (at the swing's
		-- pace the lever's 360 from 80 km/h took 2.4 s for 1.8 and was down
		-- to 33 km/h for 55; with no pace at all the weave's quick angle
		-- threw it past straight).
		local pace = math.max(cfg.swingRateDegPerSec, math.abs(inp.yawRateDeg - pathRate))
		if slideAngle >= cfg.finishTurnFromDeg then
			pace = math.max(pace, cfg.spinRateDegPerSec)
		end
		chase = math.clamp(chase, -pace, pace)
	end
	local driftYaw = pathRate + chase
	local yawTarget = lerp(driftYaw, gripYaw, grip)
	if inp.handbrake and forward then
		-- The lever: the wheel spins it, slower near a standstill.
		local spin = steer * cfg.handbrakeSpinDegPerSec * math.clamp(speed / 6, 0, 1)
		yawTarget = if math.abs(steer) > 0.1 then pathRate + spin else inp.yawRateDeg
	end
	local response = lerp(cfg.driftYawResponseSeconds, cfg.yawResponseSeconds, grip)
	local yawAccel = (yawTarget - inp.yawRateDeg) / math.max(response, 1e-3)
	yawAccel = math.clamp(yawAccel, -cfg.maxYawAccelDegPerSec2, cfg.maxYawAccelDegPerSec2) * inp.grounded

	-- The front wheels as drawn: the wheel's angle gripping; sliding they
	-- point down the path, the countersteer a real slide shows.
	local counter = math.clamp(-nose, -inp.lockDeg, inp.lockDeg)
	local visual = lerp(counter + steer * inp.lockDeg * 0.3, steer * inp.lockDeg, grip)

	return {
		latAccel = latAccel,
		longAccel = longAccel,
		yawAccelDeg = yawAccel,
		noseDeg = nose,
		visualSteerDeg = math.clamp(visual, -inp.lockDeg, inp.lockDeg),
		drifting = state.drifting,
		grip = grip,
	}
end

return Arcade
