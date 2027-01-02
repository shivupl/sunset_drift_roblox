--!strict
-- The loading screen on the glass: the full-screen sheet, and the look on it
-- (Looks/). The screen itself (init.client) drives one with what has really
-- arrived; `replay` plays one over the game (client LoadingPreview), so both can
-- be looked at on a phone without joining again.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Kit = require(script.Parent:WaitForChild("Kit"))
local Config = require(script.Parent:WaitForChild("LoadingConfig"))
local looks = script.Parent:WaitForChild("Looks")

local Show = {}

export type Show = {
	look: Kit.Look,
	step: (shown: number, dt: number) -> (),
	-- Seconds it has really been drawn, a frozen frame counting as
	-- Config.frame at most.
	drawn: () -> number,
	-- Fades it away and takes it down. Yields.
	lift: (seconds: number) -> (),
}

function Show.new(id: string): Show
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaLoading"
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ClipToDeviceSafeArea = false
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 1000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- An empty one in the safe area, to read where a notch ends.
	local safe = Instance.new("ScreenGui")
	safe.Name = "HajwalaLoadingSafe"
	safe.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	safe.ResetOnSpawn = false
	safe.Parent = playerGui

	-- A button, so no tap reaches what is being built underneath. Until the
	-- first picture has come it is that picture's own light as plain colour.
	local back = Instance.new("TextButton")
	back.Name = "Back"
	back.AutoButtonColor = false
	back.Text = ""
	back.BorderSizePixel = 0
	back.BackgroundColor3 = Color3.new(1, 1, 1)
	back.ClipsDescendants = true
	back.Size = UDim2.fromScale(1, 1)
	local dusk = Instance.new("UIGradient")
	dusk.Rotation = 90
	dusk.Color = Config.dusk[id]
	dusk.Parent = back
	back.Parent = gui

	local look: Kit.Look = (require(looks:WaitForChild(id)) :: any)(back)
	gui.Parent = playerGui

	local now = 0
	return {
		look = look,
		drawn = function()
			return now
		end,
		step = function(shown, dt)
			now += dt
			local size = gui.AbsoluteSize
			if size.X > 0 then
				local left = math.max(0, safe.AbsolutePosition.X - gui.AbsolutePosition.X)
				local right = math.max(0, size.X - left - safe.AbsoluteSize.X)
				look.step(size, shown, now, dt, left, if safe.AbsoluteSize.X > 0 then right else 0)
			end
		end,
		lift = function(seconds)
			local gone = 0
			while gone < 1 do
				gone = math.min(1, gone + math.min(RunService.RenderStepped:Wait(), Config.frame) / seconds)
				local soft = Kit.ease(0, 1, gone)
				back.BackgroundTransparency = soft
				look.lift(gui.AbsoluteSize, soft)
			end
			gui:Destroy()
			safe:Destroy()
		end,
	}
end

local playing = false
-- Plays a look over the game, as if everything came in Config.replaySeconds.
-- True once it is over; false, at once, while another is playing.
function Show.replay(id: string): boolean
	if playing then
		return false
	end
	playing = true
	local show = Show.new(id)
	local shown = 0
	while shown < 1 do
		local dt = math.min(RunService.RenderStepped:Wait(), Config.frame)
		if show.look.come() or show.drawn() > 3 then
			shown = math.min(1, shown + dt / Config.replaySeconds)
		end
		show.step(shown, dt)
	end
	show.lift(Config.liftSeconds)
	playing = false
	return true
end

return Show
