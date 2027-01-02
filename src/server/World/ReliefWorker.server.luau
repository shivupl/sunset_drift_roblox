--!strict
--!native
--!optimize 2
-- One of the terrain's workers: a copy of this stands in each Actor Relief
-- .share makes, and works out every n-th chunk of the desert on a core of its
-- own. Where it stands in the place (no Actor round it) it does nothing.
--
-- An Actor is a memory of its own: this reads the config and lays the road's
-- path and the dunes again (a quarter of a second, side by side with the
-- others), from the same seeds, so all of them agree.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local actorOrNil = script:GetActor()
if not actorOrNil then
	return
end
local actor = actorOrNil :: Actor
local reliefModule = actor.Parent :: ModuleScript
local World = reliefModule.Parent :: Instance
local Relief = require(reliefModule) :: any
local RoadNetwork = require(World:WaitForChild("RoadNetwork") :: ModuleScript) :: any
local WorldConfig = require(World:WaitForChild("WorldConfig") :: ModuleScript) :: any

actor:BindToMessageParallel("Shape", function(share: number, of: number, bay: Vector3?, rushUntil: number)
	local build = WorldConfig.build
	local path, ctx = RoadNetwork.plan(WorldConfig, nil)
	local survey = Relief.survey(WorldConfig, ctx, path, bay)
	local slots = {}
	for i = 1, build.workerBatch do
		slots[i] = Relief.slot()
	end
	local at, written, worked, steps = share, 0, 0, 0
	while at <= survey.count do
		-- The sand round the spawn, then a wait while the first player is still
		-- at the loading screen (World.letGo). Each frame of it counts as a
		-- step, or Relief.share would take this worker for a dead one.
		if at > survey.near and ReplicatedStorage:GetAttribute("SceneryHold") == true then
			task.synchronize()
			steps += 1
			actor:SetAttribute("Steps", steps)
			task.wait()
			task.desynchronize()
			continue
		end
		local stop = if at <= survey.near then survey.near else survey.count
		local began = os.clock()
		local turn = if began < rushUntil then build.rushYieldSeconds else build.deferredYieldSeconds
		local full = 0
		while full < build.workerBatch and at <= stop and os.clock() - began < turn do
			if survey.shape(at, slots[full + 1]) then
				full += 1
			end
			at += of
		end
		-- Terrain is only written in the serial phase.
		task.synchronize()
		for i = 1, full do
			survey.write(slots[i])
		end
		written += full
		worked += os.clock() - began
		steps += 1
		actor:SetAttribute("Steps", steps)
		task.wait()
		task.desynchronize()
	end
	task.synchronize()
	actor:SetAttribute("TallLeft", survey.tallest[-1])
	actor:SetAttribute("TallRight", survey.tallest[1])
	actor:SetAttribute("Worked", worked)
	actor:SetAttribute("Done", written)
end)
actor:SetAttribute("Ready", true)
