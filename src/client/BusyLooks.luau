--!strict
-- What the loading indicator (client Busy) can look like, while the owner
-- picks one (2026-12-28: "make some options for the loading indicator and a
-- way for me to test them all", then "make them simple and polished"; client
-- BusyPicker is the way). Each is one plain shape with one movement, about 24
-- pixels, white (the sun and the donut's car are orange).
-- Drawn from frames: nothing to load, which a thing that says "loading" must
-- not need.
-- A look is built round the middle of what it is given; `draw(t, a)` sets it
-- for the time it has been up, seconds, and how far it is faded in, 0 to 1.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local BusyLooks = {}

export type Drawn = { root: Frame, draw: (t: number, a: number) -> () }
export type Look = {
	name: string,
	build: (parent: GuiObject) -> Drawn,
}

-- White, and orange for what moves on it. (In the theme's gold it went under
-- on the sand and the dusk: the owner, "color wise ... needs to stand out more".)
local MAIN, ORANGE = Theme.color.text, Theme.color.accent
local SUN = Theme.color.gold
local TAU = 2 * math.pi

-- A see-through of `alpha` (1 solid) at `a` of the way in.
local function through(alpha: number, a: number): number
	return 1 - alpha * a
end

-- How big each piece was asked to be. An offset is a whole number of pixels,
-- which put a curve's pieces in steps and made a small movement jump, so
-- everything in a look is placed in shares of what it stands in.
local sizes: { [GuiObject]: Vector2 } = setmetatable({}, { __mode = "k" }) :: any

-- `x`, `y` pixels from the middle of `parent`.
local function spot(parent: GuiObject, x: number, y: number): UDim2
	return UDim2.fromScale(0.5 + x / sizes[parent].X, 0.5 + y / sizes[parent].Y)
end

local function holder(parent: GuiObject, x: number, y: number): Frame
	local f = Instance.new("Frame")
	f.Name = "Look"
	sizes[f] = Vector2.new(x, y)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromOffset(x, y)
	f.BackgroundTransparency = 1
	f.Parent = parent
	return f
end

-- A block with its middle `x`, `y` from its parent's middle.
local function block(parent: GuiObject, x: number, y: number, w: number, h: number, color: Color3, turned: number?, radius: number?): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = spot(parent, x, y)
	f.Size = UDim2.fromScale(w / sizes[parent].X, h / sizes[parent].Y)
	sizes[f] = Vector2.new(w, h)
	f.BackgroundColor3 = color
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.Rotation = turned or 0
	if radius then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

local function circle(parent: GuiObject, across: number, thick: number, color: Color3): UIStroke
	local f = block(parent, 0, 0, across, across, color, 0, across)
	local s = Instance.new("UIStroke")
	s.Thickness = thick
	s.Color = color
	s.Transparency = 1
	s.Parent = f
	return s
end

-- A ring bright on one side and gone on the other, so its turn is seen.
local function tailed(parent: GuiObject, across: number, thick: number, turned: number): UIStroke
	local line = circle(parent, across, thick, MAIN)
	local tail = Instance.new("UIGradient")
	tail.Rotation = turned
	tail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.5, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	tail.Parent = line
	return line
end

-- The ring as it was built first.
local function ring(parent: GuiObject): Drawn
	local root = holder(parent, 24, 24)
	local line = tailed(root, 22, 3, 0)
	return { root = root, draw = function(t, a)
		root.Rotation = t * 1.1 * 360 % 360
		line.Transparency = through(1, a)
	end }
end

-- A five-spoke rim, turning.
local function wheel(parent: GuiObject): Drawn
	local root = holder(parent, 24, 24)
	local rim = circle(root, 22, 2, MAIN)
	local spokes: { Frame } = {}
	for i = 1, 5 do
		local at = i / 5 * TAU
		table.insert(spokes, block(root, math.sin(at) * 5.5, -math.cos(at) * 5.5, 2, 11, MAIN, math.deg(at), 1))
	end
	return { root = root, draw = function(t, a)
		root.Rotation = t * 0.8 * 360 % 360
		rim.Transparency = through(1, a)
		for _, s in spokes do
			s.BackgroundTransparency = through(1, a)
		end
	end }
end

-- A car sideways round a circle, its mark fading behind it.
local function donut(parent: GuiObject): Drawn
	local root = holder(parent, 24, 24)
	-- (The car is at the top, going right: the mark is bright there and
	-- on its left, gone on the right.)
	local mark = tailed(root, 20, 2, 20)
	local car = block(root, 1, -11, 11, 6, ORANGE, 35, 2)
	return { root = root, draw = function(t, a)
		root.Rotation = t * 0.9 * 360 % 360
		mark.Transparency = through(1, a)
		car.BackgroundTransparency = through(1, a)
	end }
end

-- A rev counter's marks, filling and falling back.
local function revs(parent: GuiObject): Drawn
	local root = holder(parent, 24, 24)
	local MARKS, SPAN = 7, 110
	local marks: { Frame } = {}
	for i = 1, MARKS do
		local at = math.rad(-SPAN + (i - 1) / (MARKS - 1) * 2 * SPAN)
		table.insert(marks, block(root, math.sin(at) * 11, 2 - math.cos(at) * 11, 3, 6, MAIN, math.deg(at), 1.5))
	end
	return { root = root, draw = function(t, a)
		local at = (0.5 - 0.5 * math.cos(t / 1.3 * TAU)) * (MARKS + 0.6)
		for i, m in marks do
			m.BackgroundTransparency = through(0.2 + 0.8 * math.clamp(at - i + 1, 0, 1), a)
		end
	end }
end

-- Three of the road's dashes, leaning as the buttons do, a light through them.
local function lanes(parent: GuiObject): Drawn
	local root = holder(parent, 28, 24)
	local all: { Frame } = {}
	for i = 1, 3 do
		table.insert(all, block(root, (i - 2) * 9, 0, 4, 16, MAIN, 14, 2))
	end
	return { root = root, draw = function(t, a)
		for i, d in all do
			local up = 0.5 + 0.5 * math.cos((t / 1.0 - i / 4.5) * TAU)
			d.BackgroundTransparency = through(0.2 + 0.8 * up * up, a)
		end
	end }
end

-- The sun over the desert's edge, up and down again.
local function sunset(parent: GuiObject): Drawn
	local root = holder(parent, 28, 24)
	local sky = block(root, 0, -3, 28, 18, MAIN)
	sky.ClipsDescendants = true
	local sun = block(sky, 0, 0, 18, 18, Color3.new(1, 1, 1), 0, 9)
	local warm = Instance.new("UIGradient")
	warm.Rotation = 90
	warm.Color = ColorSequence.new(SUN, ORANGE)
	warm.Parent = sun
	local edge = block(root, 0, 7, 28, 2, MAIN, 0, 1)
	return { root = root, draw = function(t, a)
		local up = 0.5 - 0.5 * math.cos(t / 1.8 * TAU)
		sun.Position = spot(sky, 0, 14 - up * 12)
		sun.BackgroundTransparency = through(1, a)
		edge.BackgroundTransparency = through(1, a)
	end }
end

-- Three dots, a light through them.
local function dots(parent: GuiObject): Drawn
	local root = holder(parent, 28, 24)
	local all: { Frame } = {}
	for i = 1, 3 do
		table.insert(all, block(root, (i - 2) * 10, 0, 6, 6, MAIN, 0, 3))
	end
	return { root = root, draw = function(t, a)
		for i, d in all do
			local up = 0.5 + 0.5 * math.cos((t / 1.1 - i / 4.5) * TAU)
			d.Position = spot(root, (i - 2) * 10, 1.5 - up * 3)
			d.BackgroundTransparency = through(0.3 + 0.7 * up, a)
		end
	end }
end

-- A thin line with a light running along it.
local function line(parent: GuiObject): Drawn
	local WIDE, RUN = 64, 24
	local root = holder(parent, WIDE, 3)
	local rail = block(root, 0, 0, WIDE, 3, MAIN, 0, 1.5)
	local run = block(root, 0, 0, RUN, 3, MAIN, 0, 1.5)
	return { root = root, draw = function(t, a)
		local p = 0.5 - 0.5 * math.cos(t / 1.5 * TAU)
		run.Position = spot(root, (p - 0.5) * (WIDE - RUN), 0)
		rail.BackgroundTransparency = through(0.2, a)
		run.BackgroundTransparency = through(1, a)
	end }
end

-- The same look in black and a pixel larger all round, to lie under another:
-- its dark edge, which keeps the white off a white car.
function BusyLooks.shade(look: Look, parent: GuiObject): Drawn
	local drawn = look.build(parent)
	for _, d in drawn.root:GetDescendants() do
		if d:IsA("Frame") then
			d.BackgroundColor3 = Color3.new(0, 0, 0)
			local line = d:FindFirstChildOfClass("UIStroke")
			if line then
				-- (A ring's line stands outside its frame.)
				line.Color = Color3.new(0, 0, 0)
				line.Thickness += 2
				d.Size -= UDim2.fromOffset(2, 2)
			else
				d.Size += UDim2.fromOffset(2, 2)
			end
		end
	end
	return drawn
end

BusyLooks.list = {
	{ name = "RING", build = ring },
	{ name = "WHEEL", build = wheel },
	{ name = "DONUT", build = donut },
	{ name = "REVS", build = revs },
	{ name = "LANES", build = lanes },
	{ name = "SUNSET", build = sunset },
	{ name = "DOTS", build = dots },
	{ name = "LINE", build = line },
} :: { Look }

return BusyLooks
