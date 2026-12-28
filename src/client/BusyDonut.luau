--!strict
-- What the loading indicator (client Busy) looks like: a small orange car
-- sideways round a circle, laying its tyre mark as it goes. The owner's pick of
-- eight looks (2026-12-28: "go with the donut one but refine and polish it"; the
-- other seven are in git at 6bbe203). It is white with orange on what moves
-- ("color wise ... needs to stand out more") on nothing but its own dark edge.
-- Drawn from frames: nothing to load, which a thing that says "loading" must
-- not need.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local BusyDonut = {}

-- Pixels, and degrees clockwise from the top.
local D = {
	across = 22, -- the circle the car goes round
	turns = 0.9, -- a second
	-- The mark: round dots so close that they are one line, thinning and then
	-- fading towards its end. (A ring with a fade across it, as it was first, was
	-- as bright beside the car as opposite it.)
	mark = { from = 8, long = 285, step = 6, thick = 3, thin = 1, fade = 0.45 },
	-- The car from above, its nose turned in: long, wide, how far sideways.
	car = { long = 13, wide = 7, turned = 35, round = 2.5 },
	-- Its windscreen and rear window: how far ahead of its middle, long, wide.
	glass = { { 1.8, 2.4, 5 }, { -4, 1.4, 4.6 } },
	edge = 1, -- the dark edge, this far out all round
	markEdge = 0.24, -- how dark one dot's edge is (some four lie over each other)
	carEdge = 0.6,
}
local WHITE, ORANGE, DARK = Theme.color.text, Theme.color.accent, Color3.new(0, 0, 0)
local BOX = 40 -- what it stands in

-- A block with its middle at `x`, `y`. An offset is a whole number of pixels,
-- which put a curve's pieces in steps, so it is placed in shares of the box.
local function block(parent: GuiObject, x: number, y: number, w: number, h: number, color: Color3, turned: number, radius: number, z: number): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5 + x / BOX, 0.5 + y / BOX)
	f.Size = UDim2.fromScale(w / BOX, h / BOX)
	f.Rotation = turned
	f.BackgroundColor3 = color
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ZIndex = z
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = f
	f.Parent = parent
	return f
end

-- One in the middle of `parent`, with its dark edge or (on black) without.
-- What it returns sets it for the time it has been up, seconds, and how far it
-- is faded in, 0 to 1.
function BusyDonut.build(parent: GuiObject, edged: boolean): (t: number, a: number) -> ()
	local root = Instance.new("Frame")
	root.Name = "Donut"
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.Size = UDim2.fromOffset(BOX, BOX)
	root.BackgroundTransparency = 1
	root.Parent = parent

	local r = D.across / 2
	-- Each piece: how solid it is, and how far the car has to have gone.
	local pieces: { { frame: Frame, alpha: number, after: number } } = {}
	local function add(frame: Frame, alpha: number, after: number)
		table.insert(pieces, { frame = frame, alpha = alpha, after = after })
	end

	local m = D.mark
	for behind = 0, m.long, m.step do
		local p = behind / m.long
		local at = -math.rad(m.from + behind)
		local x, y = math.sin(at) * r, -math.cos(at) * r
		local size = m.thick + (m.thin - m.thick) * p
		local alpha = math.clamp((1 - p) / m.fade, 0, 1)
		add(block(root, x, y, size, size, WHITE, 0, size, 2), alpha, behind)
		if edged then
			local wide = size + 2 * D.edge
			add(block(root, x, y, wide, wide, DARK, 0, wide, 1), alpha * D.markEdge, behind)
		end
	end

	local c = D.car
	if edged then
		local out = 2 * D.edge
		add(block(root, 0, -r, c.long + out, c.wide + out, DARK, c.turned, c.round + D.edge, 3), D.carEdge, 0)
	end
	add(block(root, 0, -r, c.long, c.wide, ORANGE, c.turned, c.round, 4), 1, 0)
	local lean = math.rad(c.turned)
	for _, g in D.glass do
		local x, y = math.cos(lean) * g[1], math.sin(lean) * g[1] - r
		add(block(root, x, y, g[2], g[3], Theme.color.ground, c.turned, 0.8, 5), 1, 0)
	end

	local wasA, wasGone = -1, -1
	return function(t, a)
		local gone = t * D.turns * 360
		root.Rotation = gone % 360
		-- (Once the mark is laid and it is all there, only the turn is left.)
		local laid = math.min(gone, m.long + m.step)
		if a == wasA and laid == wasGone then
			return
		end
		wasA, wasGone = a, laid
		for _, piece in pieces do
			local here = math.clamp((laid - piece.after) / m.step, 0, 1)
			piece.frame.BackgroundTransparency = 1 - piece.alpha * a * (if piece.after == 0 then 1 else here)
		end
	end
end

return BusyDonut
