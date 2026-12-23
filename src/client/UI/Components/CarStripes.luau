--!strict
-- A car's class on its tile at the dealership: racing stripes painted across
-- the tile behind the car (Theme.carClass says how many, where and in what).
-- The owner, 2026-12-24: "put effects on the cars ... make them different and
-- more subtle than in the garage for the cosmetics". Flat paint in the game's
-- own slant: no glow, no rays, nothing round the rim, and the car never
-- moves. How many there are says the class as well as their colour does.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local CarStripes = {}

-- The slant, degrees (the buttons'). One crossing of a legendary's light, its
-- seconds and how much of the tile it covers either side of its middle.
local TURN = 12
local LIGHT = { seconds = 1.1, half = 0.16 }

-- The stripes as one hard-edged gradient over the whole tile: seen through
-- everywhere but on them, so the tile's round corners cut them and a thin one
-- keeps its slant (the slanted picture's ends squash when it is thin).
local function mask(o: GuiObject, stripes: { { x: number, w: number } }, w: number, h: number)
	local turn = math.rad(TURN)
	local span = w * math.cos(turn) + h * math.sin(turn)
	local soft = 0.6 / span -- about a pixel from clear to paint
	local keys = { NumberSequenceKeypoint.new(0, 1) }
	for _, s in stripes do
		local from = 0.5 + (s.x - 0.5) * w * math.cos(turn) / span
		local to = from + s.w * w * math.cos(turn) / span
		table.insert(keys, NumberSequenceKeypoint.new(from - soft, 1))
		table.insert(keys, NumberSequenceKeypoint.new(from + soft, 0))
		table.insert(keys, NumberSequenceKeypoint.new(to - soft, 0))
		table.insert(keys, NumberSequenceKeypoint.new(to + soft, 1))
	end
	table.insert(keys, NumberSequenceKeypoint.new(1, 1))
	local g = Instance.new("UIGradient")
	g.Rotation = TURN
	g.Transparency = NumberSequence.new(keys)
	g.Parent = o
end

-- On `parent`, a tile's face `w` by `h`, behind whatever is put there next.
function CarStripes.new(parent: GuiObject, class: string, w: number, h: number, radius: number)
	local c = Theme.carClass[class]
	if not c or #c.stripes == 0 then
		return
	end
	if not c.foil and c.every <= 0 then
		local flat = Make.frame(parent, "Stripes", c.colour, 0)
		flat.Size = UDim2.fromOffset(w, h)
		Make.corner(flat, radius)
		mask(flat, c.stripes, w, h)
		return
	end
	-- Paint that moves has to run along the stripes, not across them: a sheet
	-- of it behind the same mask.
	local group = Instance.new("CanvasGroup")
	group.Name = "Stripes"
	group.BackgroundTransparency = 1
	group.BorderSizePixel = 0
	group.Size = UDim2.fromOffset(w, h)
	Make.corner(group, radius)
	mask(group, c.stripes, w, h)
	group.Parent = parent
	local sheet = Make.frame(group, "Sheet", Color3.new(1, 1, 1), 0)
	sheet.Size = UDim2.fromScale(1, 1)
	if c.foil then
		Prize.foil(sheet, true)
		return
	end
	local g = Instance.new("UIGradient")
	g.Rotation = TURN - 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, c.colour),
		ColorSequenceKeypoint.new(0.5 - LIGHT.half, c.colour),
		ColorSequenceKeypoint.new(0.5, c.light),
		ColorSequenceKeypoint.new(0.5 + LIGHT.half, c.colour),
		ColorSequenceKeypoint.new(1, c.colour),
	})
	g.Offset = Vector2.new(0, 1)
	g.Parent = sheet
	if Motion.calm() then
		return
	end
	task.spawn(function()
		while group.Parent do
			g.Offset = Vector2.new(0, 1)
			TweenService:Create(g, TweenInfo.new(LIGHT.seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Offset = Vector2.new(0, -1) }):Play()
			task.wait(c.every)
		end
	end)
end

return CarStripes
