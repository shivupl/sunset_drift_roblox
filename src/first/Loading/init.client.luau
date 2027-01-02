--!strict
-- The loading screen: the first thing a player sees, on a phone too.
--
-- There was none of ours until 2027-01-02. Roblox's own went as soon as the
-- place was here, and the old cover (client LoadCover) only stood while the
-- server was still building, so a player was dropped straight into a desert
-- that was still arriving. This one stands in ReplicatedFirst, which reaches
-- a player before anything else does, and needs nothing but itself to draw.
--
-- What it looks like is one of Looks/, drawn by Show: each join picks one of
-- LoadingConfig.looks. The owner had eight concepts and took two (the same
-- day: "implement 2 and 8 in game"): LastLight and OldClip. Painting is the
-- look before them. In all three the picture itself is the progress: no bar,
-- no percentage, and nothing sparkles, flashes or explains itself in small
-- grey words (the owner's rules).
--
-- This script decides when it is over: Gate knows what has arrived, and
-- LoadingConfig has the numbers.
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local Config = require(script:WaitForChild("LoadingConfig"))
local Gate = require(script:WaitForChild("Gate"))
local Show = require(script:WaitForChild("Show"))

local player = Players.LocalPlayer

local id = Config.looks[Random.new():NextInteger(1, #Config.looks)]
if RunService:IsStudio() then
	-- To see one of them: its name in the attribute LoadingLook on this
	-- script (ReplicatedFirst.Loading) in Edit, before Play. A service's own
	-- attributes, ReplicatedFirst's too, are not here this early.
	local asked = script:GetAttribute("LoadingLook")
	if type(asked) == "string" and Config.dusk[asked] then
		id = asked
	end
end
local show = Show.new(id)
local look = show.look
ReplicatedFirst:RemoveDefaultLoadingScreen()
-- Chat is Roblox's own and would lie over the picture.
local chatWas = true
pcall(function()
	chatWas = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
end)

-- Its pictures have the connection to themselves first, for two seconds at
-- most.
task.spawn(function()
	while not look.loaded() and Gate.seconds() < 2 do
		RunService.Heartbeat:Wait()
	end
	local labels: { Instance } = {}
	for _, image in Config.early do
		local label = Instance.new("ImageLabel")
		label.Image = image
		table.insert(labels, label)
	end
	ContentProvider:PreloadAsync(labels)
end)

-- The two steps that can be told from here; the client marks the others.
task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	Gate.mark("game")
end)
task.spawn(function()
	-- (Set false before anything else the server does; see server init.)
	-- Read every frame, not waited for by its signal: on a server that was
	-- ready before this player came, the value arrives with the place and the
	-- signal need not fire, and the screen then stood for the whole of
	-- `longest` (40 s, seen 2027-01-02).
	while ReplicatedStorage:GetAttribute("WorldReady") ~= true do
		RunService.Heartbeat:Wait()
	end
	Gate.mark("world")
end)

local shown, finishing = 0, false
local frames, longest, seen, firstFrame = 0, 0, 0, 0
local stepping = RunService.RenderStepped:Connect(function(dt: number)
	frames += 1
	if frames == 1 then
		firstFrame = Gate.seconds()
	end
	longest = math.max(longest, dt)
	dt = math.min(dt, Config.frame)
	if look.come() then
		seen += dt
	end
	if finishing then
		shown = math.min(1, shown + dt / look.finish)
	else
		-- Towards what is done, a little past it so it is never still, and
		-- never faster than would end at `least`. A look with a pace goes on
		-- by itself meanwhile, or its story would stand and then jump.
		local share = Gate.share()
		local goal = share + 0.12 * (1 - share)
		if look.pace then
			goal = math.max(goal, seen / look.pace)
		end
		local step = (math.min(0.94, goal) - shown) * (1 - math.exp(-dt * 1.6))
		shown += math.clamp(step, 0, dt / Config.seen)
	end
	if not Gate.isLifted() then
		show.step(shown, dt)
	end
end)

local function drawnEnough(): boolean
	return (seen >= Config.seen and look.loaded()) or Gate.seconds() >= Config.seenBy
end
while Gate.seconds() < Config.least or not drawnEnough() or not Gate.ready() do
	RunService.Heartbeat:Wait()
end
if RunService:IsStudio() then
	player:SetAttribute("LoadingLog", string.format("%s lifted at %.2f s, %.2f of it shown, %d frames from %.1f s on, the longest %.2f s; in: %s; not in: %s", id, Gate.seconds(), shown, frames, firstFrame, longest, Gate.log(), table.concat(Gate.undone(), " ")))
	-- To look at it: tick LoadingHold on ReplicatedStorage in Edit, before
	-- Play; it stays up until that is unticked.
	while ReplicatedStorage:GetAttribute("LoadingHold") == true do
		RunService.Heartbeat:Wait()
	end
end
finishing = true
while shown < 1 do
	RunService.Heartbeat:Wait()
end
-- What comes up first builds itself under the picture, then it goes.
Gate.lift()
stepping:Disconnect()
task.wait(0.15)
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, chatWas)
end)
show.lift(Config.liftSeconds)
