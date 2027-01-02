--!strict
-- The game's side of the loading screen (ReplicatedFirst.Loading draws it;
-- its module Gate is shared with it): what waits for the world, what waits
-- for the screen to lift, and which steps are done.
--
-- This drew a cover of its own until 2027-01-02, graphite with "Laying out
-- the desert", and only while the server was still building, so hardly
-- anyone saw it.
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadCover = {}

-- nil in a place without the screen: then nothing waits for it.
local loading = ReplicatedFirst:WaitForChild("Loading", 5)
local gateModule = loading and loading:WaitForChild("Gate", 5)
local Gate = if gateModule then require(gateModule :: any) :: any else nil

local function ready(): boolean
	-- nil means a server that never sets the flag (an older build): no wait.
	return ReplicatedStorage:GetAttribute("WorldReady") ~= false
end

-- Runs fn once the world is built; at once if it already is. For anything
-- that reads what the build leaves behind (WorldSettings, tagged lamps).
function LoadCover.whenReady(fn: () -> ())
	task.spawn(function()
		-- (Read, not waited for by its signal: that can be missed as the
		-- place arrives; see ReplicatedFirst Loading.)
		while not ready() do
			task.wait()
		end
		fn()
	end)
end

-- Runs fn as the loading screen lifts, which is never before the world is
-- there: for what the player sees first, which comes in under it.
function LoadCover.whenLifted(fn: () -> ())
	if Gate then
		Gate.whenLifted(function()
			LoadCover.whenReady(fn)
		end)
	else
		LoadCover.whenReady(fn)
	end
end

function LoadCover.isLifted(): boolean
	return not Gate or Gate.isLifted()
end

-- Whether the loading screen fetches this picture from its first moment.
function LoadCover.early(image: string): boolean
	local config = loading and loading:FindFirstChild("LoadingConfig")
	return config == nil or table.find((require(config :: any) :: any).early, image) ~= nil
end

-- One of LoadingConfig.steps is done.
function LoadCover.mark(id: string)
	if Gate then
		Gate.mark(id)
	end
end

return LoadCover
