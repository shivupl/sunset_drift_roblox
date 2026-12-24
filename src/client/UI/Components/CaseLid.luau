--!strict
-- The daily case on TODAY, alive (the owner, 2026-12-25, of three looks with
-- cards running over it: "the store preview of the case should not have that
-- wheel just the case like it was before but just make the animation etc
-- better"). The painted toolbox a finger open (Make.art.toolboxAjar), cut
-- along its seam: the body stands still and the lid breathes on its hinge,
-- letting the gold light inside out and nearly shutting on it again. (Until
-- then the whole box rocked from side to side every 1.7 s.)
--
-- The light round it (Shine.halo) breathes on the same beat, so lid and light
-- read as one thing. Under Reduce Motion the lid stands still, half open.

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))

local CaseLid = {}

-- All in the picture's own pixels (512 x 436), measured off it.
local PICTURE = Vector2.new(512, 436)
-- The lid's lower edge and the body's upper one, left to right: along the
-- front, round the two halves of the latch, along the end.
type Edge = { Vector2 }
local LID: Edge = { Vector2.new(0, 155), Vector2.new(40, 161), Vector2.new(177, 188), Vector2.new(178, 198), Vector2.new(221, 198), Vector2.new(222, 196), Vector2.new(395, 230), Vector2.new(424, 214), Vector2.new(492, 182), Vector2.new(512, 174) }
local BODY: Edge = { Vector2.new(0, 160), Vector2.new(40, 167), Vector2.new(177, 193), Vector2.new(178, 200), Vector2.new(221, 201), Vector2.new(222, 203), Vector2.new(395, 236), Vector2.new(424, 217), Vector2.new(492, 186), Vector2.new(512, 178) }
-- The front ends here: past it the seam climbs twice as steeply.
local CORNER = 395
-- Where the gold shows: inside the lid's own ends.
local GOLD = { from = 30, to = 484 }
-- The lid turns about the end of the seam at the back; how far (degrees) it
-- stands open at the breath's top and at its foot, and how far it is lifted.
local HINGE = Vector2.new(492, 184)
local OPEN = { turn = 4.4, lift = 4 }
local SHUT = { turn = 0.6, lift = 0 }
-- Seconds a half breath: Shine.halo's own.
CaseLid.BEAT = 1.4
-- The light over the gap: its middle, size, lean, and how see-through at the
-- breath's top and foot.
local POUR = { at = Vector2.new(208, 188), size = Vector2.new(520, 190), turn = 11, open = 0.25, shut = 0.72 }

local function edgeAt(edge: Edge, x: number): number
	for i = 2, #edge do
		local a, b = edge[i - 1], edge[i]
		if x <= b.X then
			return a.Y + (b.Y - a.Y) * math.clamp((x - a.X) / (b.X - a.X), 0, 1)
		end
	end
	return edge[#edge].Y
end
-- Upright slices from `from` to `to`, narrow enough that their steps along
-- the seam are under a screen pixel at the block's size.
local function slices(from: number, to: number, each: (x: number, z: number) -> ())
	local x = from
	while x < to do
		local z = math.min(x + (if x < CORNER then 8 else 5), to)
		each(x, z)
		x = z
	end
end

-- Draws it to fill `parent` (`w` pixels wide, at the picture's shape).
function CaseLid.new(parent: GuiObject, w: number)
	local k = w / PICTURE.X
	local whole = UDim2.fromOffset(PICTURE.X * k, PICTURE.Y * k)

	-- The gold inside, seen as the lid lifts: brightest along the middle.
	local gold = Make.frame(parent, "Gold")
	gold.Size = whole
	gold.ZIndex = 1
	slices(GOLD.from, GOLD.to, function(x: number, z: number)
		local mid = (x + z) / 2
		local lift = (HINGE.X - mid) * math.sin(math.rad(OPEN.turn)) + OPEN.lift
		local foot = math.max(edgeAt(BODY, x), edgeAt(BODY, z)) + 3
		local top = edgeAt(LID, mid) - lift - 6
		-- (Dark at both ends, where the box's own walls would stand.)
		local lit = math.clamp(math.min((mid - GOLD.from) / 90, (GOLD.to - mid) / 150), 0, 1)
		local s = Make.frame(gold, "Slice", Color3.new(1, 1, 1), 0)
		s.Position = UDim2.fromOffset(x * k, top * k)
		s.Size = UDim2.fromOffset((z - x) * k + 1, (foot - top) * k)
		Shine.fall(s, Color3.fromRGB(58, 24, 14):Lerp(Color3.fromRGB(176, 98, 26), lit), Color3.fromRGB(96, 40, 18):Lerp(Color3.fromRGB(255, 222, 132), lit), 90)
	end)

	-- The picture in upright slices, from its edge down (the body) or up to its
	-- edge (the lid). (A group each: drawn once into one picture, so no slice's
	-- edge shows as the lid turns.)
	local function half(name: string, on: Instance, at: Vector2, lid: boolean): CanvasGroup
		local g = Instance.new("CanvasGroup")
		g.Name = name
		g.BackgroundTransparency = 1
		g.BorderSizePixel = 0
		g.Position = UDim2.fromOffset(-at.X * k, -at.Y * k)
		g.Size = whole
		g.Parent = on
		slices(0, PICTURE.X, function(x: number, z: number)
			local y = math.floor(edgeAt(if lid then LID else BODY, (x + z) / 2) + 0.5)
			local from, to = if lid then 0 else y, if lid then y else PICTURE.Y
			-- (Each runs on under the next, or hairlines show between them.)
			local over = math.min(3, PICTURE.X - z)
			local s = Make.image(g, "Slice", Make.art.toolboxAjar)
			s.ImageRectOffset = Vector2.new(x, from)
			s.ImageRectSize = Vector2.new(z - x + over, to - from)
			s.Position = UDim2.fromOffset(x * k, from * k)
			s.Size = UDim2.fromOffset((z - x + over) * k, (to - from) * k)
		end)
		return g
	end
	half("Body", parent, Vector2.zero, false).ZIndex = 2
	local hinge = Shine.point(parent, "Hinge", HINGE.X * k, HINGE.Y * k)
	hinge.ZIndex = 3
	half("Lid", hinge, HINGE, true)

	local pour = Make.image(parent, "Pour", Make.art.glow, Shine.WARM, POUR.open)
	pour.AnchorPoint = Vector2.new(0.5, 0.5)
	pour.Position = UDim2.fromOffset(POUR.at.X * k, POUR.at.Y * k)
	pour.Size = UDim2.fromOffset(POUR.size.X * k, POUR.size.Y * k)
	pour.Rotation = POUR.turn
	pour.ZIndex = 4

	local function stand(o: { turn: number, lift: number }): { [string]: any }
		return { Rotation = o.turn, Position = UDim2.fromOffset(HINGE.X * k, (HINGE.Y - o.lift) * k) }
	end
	-- (It starts at the top of the breath, as the halo does.)
	for name, v in stand(if Motion.calm() then { turn = OPEN.turn / 2, lift = OPEN.lift / 2 } else OPEN) do
		(hinge :: any)[name] = v
	end
	Shine.sway(hinge, CaseLid.BEAT, stand(SHUT))
	Shine.sway(pour, CaseLid.BEAT, { ImageTransparency = POUR.shut })
end

return CaseLid
