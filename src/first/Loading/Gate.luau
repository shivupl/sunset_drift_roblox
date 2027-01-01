--!strict
-- What the loading screen knows: which steps are done, and when it lifts.
-- The screen (init.client, in ReplicatedFirst) and the game's own scripts
-- (client LoadCover) require this same module, so they share it.
local LoadingConfig = require(script.Parent:WaitForChild("LoadingConfig"))

local Gate = {}

local done: { [string]: boolean } = {}
local clientAt: number? = nil
local lifted = false
local waiting: { () -> () } = {}
local began = os.clock()
local log: { string } = {} -- what came in at which second

-- A step is done. Safe to call twice.
function Gate.mark(id: string)
	if not done[id] then
		done[id] = true
		table.insert(log, string.format("%s %.1f", id, os.clock() - began))
		if id == "client" then
			clientAt = os.clock()
		end
	end
end

function Gate.seconds(): number
	return os.clock() - began
end

-- The share of the work that is done, 0 to 1.
function Gate.share(): number
	local have, all = 0, 0
	for _, step in LoadingConfig.steps do
		all += step.share
		if done[step.id] then
			have += step.share
		end
	end
	return have / all
end

-- Whether what is done is enough by now.
function Gate.ready(): boolean
	local now = Gate.seconds()
	if now >= LoadingConfig.longest then
		return true
	end
	local all, must = true, true
	for _, step in LoadingConfig.steps do
		if not done[step.id] then
			all = false
			if step.must then
				must = false
			end
		end
	end
	if all then
		return true
	end
	local since = if clientAt then os.clock() - clientAt else 0
	return must and now >= LoadingConfig.most and since >= LoadingConfig.afterClient
end

-- The screen is about to go: whatever comes up first builds itself under it.
function Gate.lift()
	if lifted then
		return
	end
	lifted = true
	for _, fn in waiting do
		task.spawn(fn)
	end
	table.clear(waiting)
end

function Gate.isLifted(): boolean
	return lifted
end

-- Runs fn when the screen lifts; at once if it has.
function Gate.whenLifted(fn: () -> ())
	if lifted then
		task.spawn(fn)
	else
		table.insert(waiting, fn)
	end
end

function Gate.log(): string
	return table.concat(log, ", ")
end

-- What is still missing.
function Gate.undone(): { string }
	local out: { string } = {}
	for _, step in LoadingConfig.steps do
		if not done[step.id] then
			table.insert(out, step.id)
		end
	end
	return out
end

return Gate
