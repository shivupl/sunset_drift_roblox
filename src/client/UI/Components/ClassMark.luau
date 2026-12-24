--!strict
-- A car class's mark at the dealership: on the classes' strip (DealerMenu)
-- and on the picked car's chip (DealerLot). The owner, 2026-12-24, of the
-- strip: "icons and everything needs to look way better overall that menu
-- needs to be way way cleaner". They were TierMark's at 15 px (a dot of 8,
-- a diamond of 9, a ring one pixel thick) beside a star from the font. Now
-- one set, each a solid shape that fills the same box, a step more to each
-- class up:
--   common     a dot
--   rare       a diamond
--   epic       eight points
--   legendary  a star
--   pack       a crown
--   ALL        four squares
-- Drawn from frames and the font's own star (the only such sign Roblox's
-- faces have besides the dot and the diamond: a hexagon, a queen and the rest
-- come out as empty boxes), so it needs no image and is sharp at any size.
-- The garage keeps TierMark's.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local ClassMark = {}

-- Shares of the box (18 to its side).
local K = {
	box = 18,
	dot = 11,
	-- The diamond's and the eight points' square, before it is turned.
	square = 11,
	-- The star: its letter's size.
	star = 22,
	-- ALL's squares, and half the gap between two.
	all = 6, gap = 1,
	-- The crown: a band, a body over it, three points on the body (squares on
	-- their corners, the middle one larger), a stem with a jewel in the
	-- middle and a horn with one leaning out at each side. (Three points on a
	-- band alone stood 18 by 9: a comb, and pale at this size.)
	crown = {
		band = { y = 5.5, w = 16, h = 4 },
		body = { y = 2.5, w = 16, h = 3 },
		points = { y = 1, apart = 5.3, side = 6.4, middle = 7.6 },
		horn = { x = 6.6, y = -1.2, w = 2.6, h = 7, lean = 16, jewelX = 7.6, jewelY = -4.6, jewel = 3.4 },
		stem = { y = -2.5, w = 2.6, h = 6, jewelY = -5.4, jewel = 3.6 },
	},
}

-- The packs' cars' colour among the classes': their rose, not their gold,
-- which is the legendary's beside it.
local ROSE = Theme.carTile.pack.metal.Keypoints[4].Value

function ClassMark.colour(id: string): Color3
	if id == "ALL" then
		return Theme.color.text
	elseif id == "pack" then
		return ROSE
	end
	return Theme.tier[id] or Theme.tier.common
end

-- The mark of `id`, `n` to its side. Answers with what paints it: `ink`
-- while it stands on its own colour, nil for its own colour.
function ClassMark.new(parent: Instance?, id: string, n: number): (Frame, (ink: Color3?) -> ())
	local own = ClassMark.colour(id)
	local u = n / K.box
	local holder = Make.frame(parent, "ClassMark")
	holder.Size = UDim2.fromOffset(n, n)
	local frames: { Frame } = {}
	local letter: TextLabel? = nil
	local function piece(name: string, x: number, y: number, w: number, h: number, radius: number?, turn: number?): Frame
		local f = Make.frame(holder, name, own, 0)
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, x, 0.5, y)
		f.Size = UDim2.fromOffset(w, h)
		f.Rotation = turn or 0
		if radius then
			Make.corner(f, radius)
		end
		table.insert(frames, f)
		return f
	end
	-- (Whole pixels for what is not turned: a half one is a blurred edge.)
	local function whole(k: number): number
		return math.max(math.floor(k * u + 0.5), 1)
	end
	if id == "ALL" then
		local d = whole(K.all)
		local g = whole(K.gap)
		for i = 0, 3 do
			local sx = if i % 2 == 0 then -1 else 1
			local sy = if i < 2 then -1 else 1
			-- (Held by the corner next the middle, so the gap is whole too.)
			local f = piece(`Square{i}`, sx * g, sy * g, d, d, math.max(math.floor(1.5 * u), 1))
			f.AnchorPoint = Vector2.new(if sx < 0 then 1 else 0, if sy < 0 then 1 else 0)
		end
	elseif id == "rare" then
		piece("Diamond", 0, 0, K.square * u, K.square * u, math.max(math.floor(u), 1), 45)
	elseif id == "epic" then
		piece("PointsA", 0, 0, K.square * u, K.square * u)
		piece("PointsB", 0, 0, K.square * u, K.square * u, nil, 45)
	elseif id == "legendary" then
		local t = Make.text(holder, "Star", "★", Theme.type.title, own)
		t.Size = UDim2.fromScale(1, 1)
		t.TextSize = math.floor(K.star * u)
		t.TextXAlignment = Enum.TextXAlignment.Center
		t.TextTruncate = Enum.TextTruncate.None
		letter = t
	elseif id == "pack" then
		local c = K.crown
		piece("Band", 0, c.band.y * u, c.band.w * u, c.band.h * u, math.max(math.floor(u), 1))
		piece("Body", 0, c.body.y * u, c.body.w * u, c.body.h * u)
		for i = -1, 1 do
			local side = (if i == 0 then c.points.middle else c.points.side) * u
			piece(`Point{i}`, i * c.points.apart * u, c.points.y * u, side, side, nil, 45)
		end
		for _, s in { -1, 1 } do
			piece(`Horn{s}`, s * c.horn.x * u, c.horn.y * u, c.horn.w * u, c.horn.h * u, nil, s * c.horn.lean)
			piece(`HornJewel{s}`, s * c.horn.jewelX * u, c.horn.jewelY * u, c.horn.jewel * u, c.horn.jewel * u, Theme.radius.pill)
		end
		piece("Stem", 0, c.stem.y * u, c.stem.w * u, c.stem.h * u)
		piece("StemJewel", 0, c.stem.jewelY * u, c.stem.jewel * u, c.stem.jewel * u, Theme.radius.pill)
	else
		local d = whole(K.dot)
		piece("Dot", 0, 0, d, d, Theme.radius.pill)
	end
	return holder, function(ink: Color3?)
		local colour = ink or own
		for _, f in frames do
			f.BackgroundColor3 = colour
		end
		if letter then
			letter.TextColor3 = colour
		end
	end
end

return ClassMark
