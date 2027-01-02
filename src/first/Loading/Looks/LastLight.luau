--!strict
-- Last light (2027-01-02, the owner: "implement 2 and 8 in game"): down the
-- highway to Riyadh, and the sun is how far it is. It sinks between the
-- towers as the steps come in; the same road after dark comes up over it,
-- street lamps lit and the towers full of windows, and that is what lifts.
--
--   day    the road before sunset, with no sun in it
--   sun    a disc and its glow, in a frame that ends at the horizon
--   front  the lamp posts and the city again, cut out, to stand before it
--   night  the same road after dark, from the same spot to the pixel
local GuiService = game:GetService("GuiService")

local Kit = require(script.Parent.Parent:WaitForChild("Kit"))
local Loading = require(script.Parent.Parent:WaitForChild("LoadingConfig"))

local Config = Loading.lastLight
local ART = Config.size

local HIGH = { Color3.fromHex("#FFECBE"), Color3.fromHex("#FFC47A") } -- its top and foot
local LOW = { Color3.fromHex("#FFC46E"), Color3.fromHex("#FF6E3C") }
local GLOW = { Color3.fromHex("#FFBE78"), Color3.fromHex("#FF8C3C") }

return function(back: GuiObject): Kit.Look
	local stage = Instance.new("Frame")
	stage.Name = "Stage"
	stage.BackgroundTransparency = 1
	stage.Parent = back

	local day = Kit.image(stage, "Day", Config.day, 1)
	local sky = Instance.new("Frame")
	sky.Name = "Sky"
	sky.BackgroundTransparency = 1
	sky.ClipsDescendants = true
	sky.Size = UDim2.fromScale(1, Config.horizon / ART.Y)
	sky.ZIndex = 2
	sky.Parent = stage
	local glow = Kit.image(sky, "Glow", Config.glow, 1)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	local sun = Instance.new("Frame")
	sun.Name = "Sun"
	sun.AnchorPoint = Vector2.new(0.5, 0.5)
	sun.BorderSizePixel = 0
	sun.BackgroundColor3 = Color3.new(1, 1, 1)
	sun.BackgroundTransparency = 1
	sun.ZIndex = 2
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = sun
	local heat = Instance.new("UIGradient")
	heat.Rotation = 90
	heat.Parent = sun
	sun.Parent = sky
	local front = Kit.image(stage, "Front", Config.front, 3)
	front.Position = UDim2.fromScale(Config.frontAt.X / ART.X, Config.frontAt.Y / ART.Y)
	front.Size = UDim2.fromScale(Config.frontSize.X / ART.X, Config.frontSize.Y / ART.Y)
	local night = Kit.image(stage, "Night", Config.night, 4)

	local english, arabic = Kit.title(back, 5)
	for _, label in { english, arabic } do
		label.AnchorPoint = Vector2.new(0, 0.5)
	end

	local calm = GuiService.ReducedMotionEnabled
	local came, risen, dark = 0, 0, 0
	return {
		finish = 1.5,
		pace = Config.pace,
		come = function()
			return day.IsLoaded
		end,
		loaded = function()
			return day.IsLoaded and front.IsLoaded and night.IsLoaded
		end,
		step = function(size, shown, now, dt)
			local k = math.max(size.X / ART.X, size.Y / ART.Y)
			stage.Size = UDim2.fromOffset(ART.X * k, ART.Y * k)
			stage.Position = UDim2.fromOffset((size.X - ART.X * k) / 2, (size.Y - ART.Y * k) * Config.anchor)

			if day.IsLoaded then
				came = math.min(1, came + dt / 0.5)
			end
			Kit.show(day, came)
			Kit.show(front, if risen > 0 then came else 0)
			-- The sun waits for the city that stands before it.
			if came >= 1 and front.IsLoaded then
				risen = math.min(1, risen + dt / 0.5)
			end
			local low = Kit.ease(0.1, 0.9, shown)
			local y = Config.sunFrom + (Config.sunTo - Config.sunFrom) * shown
			-- (Still under Reduce Motion: it dims where it stands.)
			if calm then
				y = (Config.sunFrom + Config.horizon) / 2
			end
			local r = Config.sunRadius * (1 + 0.15 * shown)
			local there = risen * (1 - Kit.ease(0.9, 1, shown))
			sun.Position = UDim2.fromScale(Config.sunX / ART.X, y / Config.horizon)
			sun.Size = UDim2.fromScale(2 * r / ART.X, 2 * r * (1 - 0.06 * low) / Config.horizon)
			sun.BackgroundTransparency = 1 - there
			heat.Color = ColorSequence.new(HIGH[1]:Lerp(LOW[1], low), HIGH[2]:Lerp(LOW[2], low))
			glow.Position = sun.Position
			glow.Size = UDim2.fromScale(2 * Config.glowRadius / ART.X, 2 * Config.glowRadius / Config.horizon)
			glow.ImageColor3 = GLOW[1]:Lerp(GLOW[2], low)
			Kit.show(glow, there * Config.glowAmount)
			if night.IsLoaded then
				dark = Kit.ease(Config.nightFrom, 1, shown)
				Kit.show(night, dark)
			end

			local text = math.round(math.clamp(size.Y * 0.105, 32, 104))
			english.TextSize = text
			english.Size = UDim2.fromOffset(0, text)
			arabic.TextSize = math.round(text * 0.74)
			arabic.Size = UDim2.fromOffset(0, text)
			local gap = text * 0.28
			local x = (size.X - english.TextBounds.X - gap - arabic.TextBounds.X) / 2
			english.Position = UDim2.fromOffset(x, size.Y * Config.titleY)
			arabic.Position = UDim2.fromOffset(x + english.TextBounds.X + gap, size.Y * Config.titleY)
			english.TextTransparency = 1 - Kit.ease(0, 0.5, now)
			arabic.TextTransparency = 1 - Kit.ease(0.12, 0.62, now)
		end,
		lift = function(_, gone)
			-- By now the night covers the rest, so it alone fades.
			local covered = dark >= 1
			sky.Visible = false
			Kit.show(day, if covered then 0 else came * (1 - gone))
			Kit.show(front, if covered then 0 else came * (1 - gone))
			Kit.show(night, dark * (1 - gone))
			english.TextTransparency = math.min(1, gone * 2.4)
			arabic.TextTransparency = english.TextTransparency
		end,
	}
end
