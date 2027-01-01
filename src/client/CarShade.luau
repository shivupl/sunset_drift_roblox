--!strict
-- What need not cast a shadow in a car, on this client (Shared.CarShadows
-- says why: a car's shadow is more than half of a frame's draws).
--
--   * The pieces of its body the panels around them shade already.
--     BodyBuilder makes them without a shadow and marks them (IDLE); a copy
--     of the body (client KitCar) is marked with it.
--   * Whoever sits in it: under its roof, 18 parts and their hats drawn four
--     times over for a shadow no one can see.
--
--   * A car waiting under the road while its owner drives the kit car
--     (server KitCar's stash): its shadow was drawn there all the same, 120k
--     triangles for each player who had taken a car at the spawn.
--
-- In first person the driver's own car and body cast as they always did
-- (`inside`): up close the shade on the arms and the wheel moves with them.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CarShadows = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarShadows"))

local CarShade = {}

local firstPerson = false
local shown: Instance? = nil -- the body first person gave its shadows back

-- The parts of each character made to cast none, to give back what they had.
local quiet: { [Model]: { [BasePart]: boolean } } = {}

local function hush(character: Model, part: Instance)
	local had = quiet[character]
	if had and part:IsA("BasePart") and part.CastShadow then
		had[part] = true
		part.CastShadow = false
	end
end

local function look(character: Model, hum: Humanoid)
	local seat = hum.SeatPart
	local mine = character == Players.LocalPlayer.Character
	local want = seat ~= nil and seat:IsA("VehicleSeat") and not (mine and firstPerson)
	local had = quiet[character]
	if want and not had then
		quiet[character] = {}
		for _, d in character:GetDescendants() do
			hush(character, d)
		end
	elseif had and not want then
		quiet[character] = nil
		for part in had do
			part.CastShadow = true
		end
	end
end

local function follow(character: Model)
	local hum = character:WaitForChild("Humanoid", 30)
	if not hum or not hum:IsA("Humanoid") or not character.Parent then
		return
	end
	hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
		look(character, hum)
	end)
	-- A hat or a limb that comes while they sit.
	character.DescendantAdded:Connect(function(d)
		hush(character, d)
	end)
	character.Destroying:Once(function()
		quiet[character] = nil
	end)
	look(character, hum)
end

local function cast(body: Instance, on: boolean)
	for _, part in body:GetChildren() do
		if part:IsA("BasePart") and part:GetAttribute(CarShadows.IDLE) then
			part.CastShadow = on
		end
	end
end

-- The body the driver is in first person in, nil: out of it. Asked every
-- frame by the cameras; it only works when that changes.
function CarShade.inside(body: Instance?)
	if body == shown then
		return
	end
	local was = shown
	shown = body
	firstPerson = body ~= nil
	if was then
		cast(was, false)
	end
	if body then
		cast(body, true)
	end
	local character = Players.LocalPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if character and hum then
		look(character, hum)
	end
end

-- `body` was filled again (client KitCar): in first person in it, its new
-- pieces cast too.
function CarShade.refilled(body: Instance)
	if body == shown then
		cast(body, true)
	end
end

-- How deep a car of ours is before it counts as put away, in studs below
-- the road's 0: they wait about 40 down (KitTune.swap), and no dune or
-- kerb a car can reach is under 20.
local AWAY_Y = -20
local ASLEEP = "ShadowAsleep" -- on a part whose shadow is off for that

type Away = { body: Instance, came: RBXScriptConnection }
local away: { [Model]: Away } = {}

local function sleep(part: Instance)
	if part:IsA("BasePart") and part.CastShadow then
		part.CastShadow = false
		part:SetAttribute(ASLEEP, true)
	end
end

-- Gives a part of a car put away, or a copy of one (client KitCar dresses
-- the kit car from it), the shadow it has on the road.
function CarShade.wake(part: Instance)
	if part:IsA("BasePart") and part:GetAttribute(ASLEEP) then
		part.CastShadow = true
		part:SetAttribute(ASLEEP, nil)
	end
end

-- Every frame, so a car is never seen without its shadow: one height a car.
local function putAway()
	local cars = workspace:FindFirstChild("Cars")
	if not cars then
		return
	end
	for model, was in away do
		if model.Parent ~= cars then
			was.came:Disconnect()
			away[model] = nil
		end
	end
	for _, model in cars:GetChildren() do
		if not model:IsA("Model") then
			continue
		end
		local was: Away? = away[model]
		local body = model:FindFirstChild("Body")
		local down = body ~= nil and model:GetPivot().Position.Y < AWAY_Y
		if was and (not down or was.body ~= body) then
			was.came:Disconnect()
			away[model] = nil
			for _, d in was.body:GetDescendants() do
				CarShade.wake(d)
			end
			was = nil
		end
		if down and body and not was then
			for _, d in body:GetDescendants() do
				sleep(d)
			end
			away[model] = { body = body, came = body.DescendantAdded:Connect(sleep) }
		end
	end
end

function CarShade.start()
	RunService.PreRender:Connect(putAway)
	local function watch(player: Player)
		player.CharacterAdded:Connect(follow)
		local character = player.Character
		if character then
			task.spawn(follow, character)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
end

return CarShade
