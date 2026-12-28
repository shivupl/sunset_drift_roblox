--!strict
-- The body's first springs (2026-12-28, 391e2ed), kept beside the suspension
-- that replaced them so the owner can switch between the two in the game
-- (KitTune.swayFirst has the numbers; the switch is client SwaySwitch). Three
-- springs under one lump: lean, pitch and height, each pulled by what the car
-- feels. The wheels, the driver and the first-person eye take no part in it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitTune = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("KitTune"))

local KitSwayFirst = {}

-- A spring: where it is and how fast it moves.
type Spring = { x: number, v: number }
export type State = {
	pivot: Vector3, -- what the body turns about, in the seat's space
	give: number, -- 0 to 1, how much of the lean the car has room for
	pull: Vector3, -- the smoothed acceleration, the car's own axes, in g
	roll: Spring, -- degrees, + = right side up
	pitch: Spring, -- degrees, + = nose up
	heave: Spring, -- metres, + = up
}

-- One g on the scale of the world's metres.
local STUDS_PER_M = 1 / 0.28
local G = 9.81 * STUDS_PER_M
-- A spring takes no longer a step than this: a hitch must not throw it.
local STEP = 1 / 120

function KitSwayFirst.state(): State
	return {
		pivot = Vector3.zero,
		give = 1,
		pull = Vector3.zero,
		roll = { x = 0, v = 0 },
		pitch = { x = 0, v = 0 },
		heave = { x = 0, v = 0 },
	}
end

function KitSwayFirst.rest(s: State)
	for _, spring in { s.roll, s.pitch, s.heave } do
		spring.x, spring.v = 0, 0
	end
	s.pull = Vector3.zero
end

local function pullTo(s: Spring, target: number, hz: number, damping: number, dt: number)
	local w = 2 * math.pi * hz
	local left = math.min(dt, 0.1)
	while left > 0 do
		local h = math.min(left, STEP)
		left -= h
		s.v += (w * w * (target - s.x) - 2 * damping * w * s.v) * h
		s.x += s.v * h
	end
end

-- Where the body settles under a pull: a lean that grows with it and flattens
-- toward `most`, never past.
local function lean(perG: number, g: number, most: number): number
	return most * math.tanh(perG * g / most)
end

-- The middle of the wheels and the least height of the body over the road,
-- metres: a lowered car leans less.
function KitSwayFirst.fit(s: State, pivot: Vector3, clearM: number)
	local cfg = KitTune.swayFirst
	s.pivot = pivot
	s.give = math.clamp(clearM / cfg.clearM, cfg.giveLeast, 1)
end

-- The body from where the seat has it, a frame on. `last`: the seat's
-- velocity a frame ago.
function KitSwayFirst.step(s: State, seat: BasePart, last: Vector3, dt: number): CFrame
	local cfg = KitTune.swayFirst
	local velocity = seat.AssemblyLinearVelocity
	local world = (velocity - last) / dt
	-- Moved by hand (a respawn, the garage), not driven.
	if world.Magnitude > cfg.jumpG * G then
		world = Vector3.zero
	end
	s.pull = s.pull:Lerp(seat.CFrame:VectorToObjectSpace(world) / G, 1 - math.exp(-cfg.smooth * dt))
	local pull = s.pull
	-- On two wheels the lean is the whole car's: the body keeps still on it.
	local level = s.give * math.clamp((seat.CFrame.UpVector.Y - 0.9) / 0.08, 0, 1)
	pullTo(s.roll, lean(cfg.rollPerG, pull.X, cfg.rollMax) * level, cfg.rollHz, cfg.damping, dt)
	pullTo(s.pitch, lean(cfg.pitchPerG, -pull.Z, cfg.pitchMax) * level, cfg.pitchHz, cfg.damping, dt)
	local speed = math.clamp(velocity.Magnitude / (STUDS_PER_M * 30), 0, 1)
	local road = cfg.roadM * s.give * speed * 2 * math.noise(os.clock() * cfg.roadHz, 3.3)
	pullTo(s.heave, lean(cfg.heavePerG, -pull.Y, cfg.heaveMax) * level + road, cfg.heaveHz, cfg.damping, dt)
	return CFrame.new(s.pivot + Vector3.yAxis * (s.heave.x * STUDS_PER_M))
		* CFrame.Angles(math.rad(s.pitch.x), 0, math.rad(s.roll.x))
		* CFrame.new(-s.pivot)
end

return KitSwayFirst
