--!strict
-- A car's body on its suspension: a weight with inertia, on four springs of
-- its own, worked out a small step at a time. For the eye only (client
-- KitSway draws it; KitTune.sway has the numbers and the owner's words).
--
-- It lives in the car's own frame: x to the right, y up, z to the back,
-- metres and seconds. Everything is for one unit of the body's mass, so a
-- spring is given by how fast the body rides on it and not by its N/m.
--   heave  metres up from rest
--   roll   radians, + = right side up
--   pitch  radians, + = nose up
local BodySprings = {}

export type Tune = {
	frontHz: number,
	rearHz: number,
	bump: number,
	rebound: number,
	antiRollFront: number,
	antiRollRear: number,
	antiPitch: number,
	stopM: number,
	stopPush: number,
	rollGyrationM: number,
	pitchGyrationM: number,
}

-- One wheel's place and what its spring is.
export type Corner = { x: number, z: number, k: number, up: number, down: number, load: number, bar: number, other: number }
-- The body: corners in the order front left, front right, rear left, rear right.
export type Body = { corners: { Corner }, rollArmM: number, pitchArmM: number, rollI: number, pitchI: number, travelM: number, droopM: number, stopM: number }
export type State = { heave: number, heaveV: number, roll: number, rollV: number, pitch: number, pitchV: number }
-- What the car feels: the push on the body from below as it stands and
-- drives (at rest 0, g, 0), and each wheel's height and speed over its rest.
export type Input = { push: Vector3, wheel: { number }, wheelV: { number } }

local G = 9.81
BodySprings.G = G
-- A step short enough for the rubber stops, the stiffest thing here.
local STEP = 1 / 240

function BodySprings.state(): State
	return { heave = 0, heaveV = 0, roll = 0, rollV = 0, pitch = 0, pitchV = 0 }
end

-- `frontM`, `rearM`: the axles from the middle of the weight. `cgM`: its
-- height over the roll axis. `travelM`: how far a wheel may come up into the
-- body; a car with little has springs as much stiffer as it needs.
function BodySprings.body(t: Tune, frontM: number, rearM: number, halfTrackM: number, cgM: number, travelM: number, droopM: number, stiff: number): Body
	local base = frontM + rearM
	local corners: { Corner } = {}
	for i = 1, 4 do
		local front = i <= 2
		local w = 2 * math.pi * (if front then t.frontHz else t.rearHz)
		-- The share of the weight this wheel carries.
		local share = (if front then rearM else frontM) / base / 2
		corners[i] = {
			x = if i % 2 == 1 then -halfTrackM else halfTrackM,
			z = if front then -frontM else rearM,
			k = w * w * share * stiff * stiff,
			up = 2 * w * t.bump * share * stiff,
			down = 2 * w * t.rebound * share * stiff,
			load = G * share,
			bar = w * w * share * stiff * stiff * (if front then t.antiRollFront else t.antiRollRear),
			other = if i % 2 == 1 then i + 1 else i - 1,
		}
	end
	return {
		corners = corners,
		rollArmM = cgM,
		pitchArmM = cgM * (1 - t.antiPitch),
		rollI = t.rollGyrationM * t.rollGyrationM,
		pitchI = t.pitchGyrationM * t.pitchGyrationM,
		travelM = travelM,
		droopM = droopM,
		-- A short travel has thinner rubber, or it would stand on it.
		stopM = math.min(t.stopM, travelM * 0.4),
	}
end

-- How far a wheel is pressed up into the body, metres.
function BodySprings.pressed(c: Corner, s: State, wheel: number): number
	return wheel - (s.heave + s.roll * c.x - s.pitch * c.z)
end

function BodySprings.step(t: Tune, b: Body, s: State, input: Input, dt: number)
	local left = math.clamp(dt, 0, 0.1)
	local stop = t.stopPush / (b.stopM * b.stopM)
	local p = { 0, 0, 0, 0 }
	while left > 1e-6 do
		local h = math.min(left, STEP)
		left -= h
		for i, c in b.corners do
			p[i] = BodySprings.pressed(c, s, input.wheel[i])
		end
		local lift, turnRoll, turnPitch = 0, 0, 0
		for i, c in b.corners do
			local v = input.wheelV[i] - (s.heaveV + s.rollV * c.x - s.pitchV * c.z)
			-- The spring, its damper and the bar to the wheel across: a push
			-- up on the body, and never a pull (the wheel would leave the road).
			local f = math.max(0, c.load + c.k * p[i] + (if v > 0 then c.up else c.down) * v + c.bar * (p[i] - p[c.other]))
			-- The rubber at both ends of the travel, harder the deeper.
			local deep = p[i] - (b.travelM - b.stopM)
			local hung = -p[i] - (b.droopM - b.stopM)
			if deep > 0 then
				f += stop * deep * deep + 2 * c.up * math.max(v, 0)
			elseif hung > 0 then
				f -= stop * hung * hung
			end
			lift += f
			turnRoll += f * c.x
			turnPitch -= f * c.z
		end
		s.heaveV += (lift - input.push.Y) * h
		s.rollV += (turnRoll + input.push.X * b.rollArmM) / b.rollI * h
		s.pitchV += (turnPitch - input.push.Z * b.pitchArmM) / b.pitchI * h
		s.heave += s.heaveV * h
		s.roll += s.rollV * h
		s.pitch += s.pitchV * h
	end
end

return BodySprings
