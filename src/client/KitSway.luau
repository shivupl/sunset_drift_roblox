--!strict
-- The kit car's body moving on its springs, for the eye alone
-- (KitTune.sway has the owner's words and the numbers). The kit's own car
-- drives as it ships, unseen; the body it wears hangs from a joint of ours,
-- and this turns the joint: away from the pull in a slide, nose up on the
-- gas, down on the brakes, down as the car lands. The drawn wheels stay with
-- the kit's, so the arches move over them as over a real car's springs.
-- Nothing here has mass or touches anything, and nothing of the drive reads it.
-- (A four-corner suspension with a leaning driver was tried after it; the owner
-- drove both and took this one, 2026-12-28. The other is in git, fd36e30.)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitTune = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("KitTune"))
local CameraViews = require(script.Parent.CameraViews)

local KitSway = {}

-- A spring: where it is and how fast it moves.
export type Spring = { x: number, v: number }
export type Sway = {
	seat: BasePart,
	weld: Weld,
	pivot: Vector3, -- what the body turns about, in the seat's space
	give: number, -- 0 to 1, how much of the lean the car has room for
	last: Vector3?, -- the seat's velocity a frame ago
	pull: Vector3, -- the smoothed acceleration, the car's own axes, in g
	roll: Spring, -- degrees, + = right side up
	pitch: Spring, -- degrees, + = nose up
	heave: Spring, -- metres, + = up
}

-- One g on the scale of the world's metres.
local STUDS_PER_M = 1 / 0.28
local G = 9.81 * STUDS_PER_M
-- Farther than this from the camera nobody sees it.
local SEEN_STUDS = 350
-- A spring takes no longer a step than this: a hitch must not throw it.
local STEP = 1 / 120

function KitSway.spring(s: Spring, target: number, hz: number, damping: number, dt: number)
	local w = 2 * math.pi * hz
	local left = math.min(dt, 0.1)
	while left > 0 do
		local h = math.min(left, STEP)
		left -= h
		s.v += (w * w * (target - s.x) - 2 * damping * w * s.v) * h
		s.x += s.v * h
	end
end

-- Where the body settles under a pull, before the spring: a lean that grows
-- with it and flattens toward `most`, never past.
function KitSway.lean(perG: number, g: number, most: number): number
	return most * math.tanh(perG * g / most)
end

-- How much of it a car has room for: a lowered one sits on stiff springs, or
-- its sills would go into the road. `clearM` is the body's least height over
-- the road at rest.
function KitSway.giveOf(cfg: KitTune.Sway, clearM: number): number
	return math.clamp(clearM / cfg.clearM, cfg.giveLeast, 1)
end

-- The joint the body hangs from.
function KitSway.new(seat: BasePart, shell: Instance): (BasePart, Sway)
	local root = Instance.new("Part")
	root.Name = "SwayRoot"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
	root.CastShadow = false
	root.Anchored = false
	root.Massless = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.CFrame = seat.CFrame
	local weld = Instance.new("Weld")
	weld.Name = "SwayWeld"
	weld.Part0 = seat
	weld.Part1 = root
	weld.Parent = root
	root.Parent = shell
	return root, {
		seat = seat,
		weld = weld,
		pivot = Vector3.zero,
		give = 1,
		last = nil,
		pull = Vector3.zero,
		roll = { x = 0, v = 0 },
		pitch = { x = 0, v = 0 },
		heave = { x = 0, v = 0 },
	}
end

local function still(s: Sway)
	for _, spring in { s.roll, s.pitch, s.heave } do
		spring.x, spring.v = 0, 0
	end
	s.pull = Vector3.zero
	if s.weld.C0 ~= CFrame.identity then
		s.weld.C0 = CFrame.identity
	end
end

function KitSway.step(s: Sway, dt: number)
	local cfg = KitTune.sway
	local seat = s.seat
	local velocity = seat.AssemblyLinearVelocity
	local last = s.last
	s.last = velocity
	local camera = workspace.CurrentCamera
	local far = camera ~= nil and (camera.CFrame.Position - seat.Position).Magnitude > SEEN_STUDS
	-- In first person the eye is fixed to the seat: a cabin rocking round it
	-- would swim, so there the body stays put.
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local inside = humanoid ~= nil and humanoid.SeatPart == seat and CameraViews.kitFirstPerson()
	if not cfg or not last or dt <= 0 or far or inside then
		still(s)
		return
	end
	local world = (velocity - last) / dt
	-- Moved by hand (a respawn, the garage), not driven.
	if world.Magnitude > cfg.jumpG * G then
		world = Vector3.zero
	end
	local mine = seat.CFrame:VectorToObjectSpace(world) / G
	s.pull = s.pull:Lerp(mine, 1 - math.exp(-cfg.smooth * dt))
	local pull = s.pull
	-- On two wheels the lean is the whole car's: the body keeps still on it.
	local level = s.give * math.clamp((seat.CFrame.UpVector.Y - 0.9) / 0.08, 0, 1)
	KitSway.spring(s.roll, KitSway.lean(cfg.rollPerG, pull.X, cfg.rollMax) * level, cfg.rollHz, cfg.damping, dt)
	KitSway.spring(s.pitch, KitSway.lean(cfg.pitchPerG, -pull.Z, cfg.pitchMax) * level, cfg.pitchHz, cfg.damping, dt)
	local speed = math.clamp(velocity.Magnitude / (STUDS_PER_M * 30), 0, 1)
	local road = cfg.roadM * s.give * speed * 2 * math.noise(os.clock() * cfg.roadHz, 3.3)
	KitSway.spring(s.heave, KitSway.lean(cfg.heavePerG, -pull.Y, cfg.heaveMax) * level + road, cfg.heaveHz, cfg.damping, dt)
	s.weld.C0 = CFrame.new(s.pivot + Vector3.yAxis * (s.heave.x * STUDS_PER_M))
		* CFrame.Angles(math.rad(s.pitch.x), 0, math.rad(s.roll.x))
		* CFrame.new(-s.pivot)
end

return KitSway
