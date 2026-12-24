--!strict
-- What stands behind a car on its tile at the dealership, by its class: the
-- looks the owner is choosing from (2026-12-24, of the stripes: "need you to
-- go a different direction ... slightly too subtle. you can make some
-- variants of both for me to try"). In Studio a button on the page walks
-- them; the attribute DealerCards on the LocalPlayer holds the pick, FIRST
-- where there is none.
--   wall     a coloured wall and floor, the car on its own shadow
--   sign     a road sign's board, white line round it
--   banner   the class across the tile's head in both languages, the car's
--            roof in front of it (the Arabic alone, huge behind the car, was
--            tried first: the car hid it)
--   strip    a licence plate's strip down the side, the class written up it
--   metal    painted metal whose light rolls; a pack's is rose gold
-- Then, of those (their 6 and 7, tyre rings and racing stripes, removed: the
-- owner, the same day: "make some new card options(remove 6and 7)"):
--   plate    the words on a licence plate, the class its strip at the end
--   swatch   a paint shop's chip: the class's colour over a cream label
--   kerb     the car on a street's painted kerb, the class's colour and black
--   frame    a collector's card: a thick frame and foot of the class's colour
--   sun      a flat sun behind the car, the ground under it
--   split    the tile cut on the buttons' slant, half of it the class's
--   corner   the class's folded corner with its mark, and a line under it all
-- Rules from the owner's earlier rounds: the car's picture never moves; no
-- glow, no soft light, nothing running round a rim. Under Reduce Motion all
-- of it stands still.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Shine = require(UI:WaitForChild("Shine"))
local Loc = require(UI:WaitForChild("Loc"))
local Prize = require(script.Parent:WaitForChild("Prize"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local CarTiles = {}

CarTiles.CARDS = "DealerCards"
CarTiles.LOOKS = { "wall", "sign", "banner", "strip", "metal", "plate", "swatch", "kerb", "frame", "sun", "split", "corner" }
-- What the page opens on until the owner picks: the first of the new ones.
CarTiles.FIRST = "plate"

-- What a look leaves for the tile to do.
export type Dress = {
	-- A ground of its own covers the tile: picked, the tile keeps it and its
	-- foot and rim turn cream (else the whole face does, as it always has).
	ground: boolean,
	-- What the words stand on: `fade` the tile's colour coming up from the
	-- foot, `band` a hard-edged block of it, `clear` nothing until picked.
	foot: "fade" | "band" | "clear",
	-- How much of the tile's left side the look keeps for itself.
	left: number,
	-- And of its head.
	top: number,
	-- The words' and the price's colour on the look's own ground.
	ink: Color3?,
	price: Color3?,
	-- The car's painted shadow is drawn under it.
	shadow: boolean,
	-- The foot's colour until it is picked (the tile's own where nil).
	footColour: Color3?,
	-- With `clear`: the foot is the look's own when picked too.
	keep: boolean?,
	-- Kept clear of the words at the tile's right end.
	right: number?,
}

local WHITE = Color3.new(1, 1, 1)
local W = { horizon = 0.62 } -- where the wall meets the floor, down the car's height
local S = { inset = 4, line = 1.5, every = { epic = 7, legendary = 5, pack = 3.5 } :: { [string]: number }, strength = 0.45 }
-- The banner: its height of the tile's, least and most; its words' of its own.
local B = { share = 0.17, least = 17, most = 30, word = 0.68 }
local P = { share = 0.17, least = 18, most = 26, word = 0.62 }
local M = { turn = 24, far = 0.4, seconds = { rare = 4.2, epic = 3.4, legendary = 2.6, pack = 3 } :: { [string]: number } }
-- PLATE: its edge from the tile's, its line, the strip's share of its width.
local L = { edge = 4, line = 1.5, strip = 0.15, least = 17, most = 28, white = Color3.fromRGB(250, 247, 240), ink = Color3.fromRGB(26, 20, 35) }
-- KERB: its height of the tile's, a block's length of its height.
local E = { share = 0.075, least = 6, long = 2.1, black = Color3.fromRGB(18, 14, 24) }
local F = { edge = 5 } -- the frame's thickness
local U = { share = 0.86, horizon = 0.7 } -- the sun, of the car's room; its ground, down the car
local C = { share = 0.52, mark = 0.42, line = 4 } -- the corner, of the tile's height; its mark
local TURN = 12 -- the buttons' slant, degrees

function CarTiles.now(): string
	local id = Players.LocalPlayer:GetAttribute(CarTiles.CARDS)
	return if type(id) == "string" and table.find(CarTiles.LOOKS, id) then id else CarTiles.FIRST
end

local function block(parent: GuiObject, name: string, colour: Color3, w: number, h: number, radius: number?): Frame
	local f = Make.frame(parent, name, colour, 0)
	f.Size = UDim2.fromOffset(w, h)
	Make.corner(f, radius or Theme.radius.md)
	return f
end

-- A light crossing `on` now and then, for the classes S.every names.
local function crossing(on: GuiObject, class: string)
	local every = S.every[class]
	if every then
		Shine.run(Shine.sheenOn(on, Theme.radius.md, S.strength), every)
	end
end

-- Draws `look` for `class` on `body`, a tile whose face is `w` by `h`; the
-- car's picture will stand at `car` (its real box, not the room it has), the
-- words from `foot` down.
function CarTiles.dress(look: string, body: GuiObject, class: string, w: number, h: number, car: { x: number, y: number, w: number, h: number }, foot: number): Dress
	local c = Theme.carTile[class] or Theme.carTile.common
	if look == "wall" then
		-- (No further than the foot's square head hides: under the whole tile it
		-- showed as a light sliver round the foot's corners.)
		local wall = block(body, "Wall", c.wall, w, foot + Theme.radius.md)
		if class == "pack" then
			wall.BackgroundColor3 = WHITE
			Prize.foil(wall, true)
		end
		local y = math.floor(car.y + car.h * W.horizon)
		local floor = Make.frame(body, "Ground", c.floor, 0)
		floor.Position = UDim2.fromOffset(0, y)
		floor.Size = UDim2.fromOffset(w, foot - y + 1)
		if class == "legendary" then
			crossing(wall, class)
		end
		return { ground = true, foot = "band", left = 0, top = 0, shadow = true }
	elseif look == "sign" then
		local board = block(body, "Board", c.sign, w, h)
		local line = Make.frame(board, "Line")
		line.Position = UDim2.fromOffset(S.inset, S.inset)
		line.Size = UDim2.fromOffset(w - 2 * S.inset, h - 2 * S.inset)
		Make.corner(line, Theme.radius.md - S.inset + 1)
		local stroke = Make.stroke(line, WHITE, S.line, if class == "common" then 0.6 else 0.05)
		if class == "pack" then
			local g = Instance.new("UIGradient")
			g.Color = Prize.RIM
			g.Rotation = 30
			g.Parent = stroke
		end
		crossing(board, class)
		return { ground = true, foot = "clear", left = 0, top = 0, shadow = true, ink = WHITE, price = if class == "legendary" then WHITE else nil }
	elseif look == "banner" then
		if class == "common" then
			return { ground = false, foot = "fade", left = 0, top = 0, shadow = false }
		end
		local n = math.clamp(math.floor(h * B.share), B.least, B.most)
		local band = Make.frame(body, "Banner")
		band.Size = UDim2.fromOffset(w, n)
		band.ClipsDescendants = true
		-- Rounded at the tile's own corners, square along its foot.
		local ground = block(band, "Ground", c.mark, w, n + Theme.radius.md)
		if class == "pack" then
			ground.BackgroundColor3 = WHITE
			Prize.foil(ground, true)
		end
		local key = if class == "pack" then "dealer.exclusive" else "tier." .. class
		local words = { Loc.t(key, nil, string.upper(class)) }
		local arabic = Loc.arabic(key)
		if arabic and not Loc.rtl() then
			words[2] = arabic
		end
		for i, text in words do
			local t = Make.text(band, `Word{i}`, text, if i == 1 then Theme.type.title else Theme.type.arabic, c.ink)
			t.Position = UDim2.fromOffset(8, 0)
			t.Size = UDim2.fromOffset(w - 16, n)
			t.TextSize = math.floor(n * B.word)
			t.TextXAlignment = if i == 1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
			t.TextTruncate = Enum.TextTruncate.None
		end
		if class == "legendary" then
			crossing(ground, class)
		end
		return { ground = false, foot = "fade", left = 0, top = n, shadow = false }
	elseif look == "strip" then
		if class == "common" then
			return { ground = false, foot = "fade", left = 0, top = 0, shadow = false }
		end
		local n = math.clamp(math.floor(w * P.share), P.least, P.most)
		local strip = Make.frame(body, "Strip")
		strip.Size = UDim2.fromOffset(n, h)
		strip.ClipsDescendants = true
		-- Rounded at the tile's own corners, square where the tile goes on.
		local ground = block(strip, "Ground", c.mark, n + Theme.radius.md, h)
		if class == "pack" then
			ground.BackgroundColor3 = WHITE
			Prize.foil(ground, true)
		end
		local mark = Make.frame(strip, "Mark")
		local m = math.floor(n * 0.7)
		mark.Position = UDim2.fromOffset(math.floor((n - m) / 2), math.floor((n - m) / 2) + 3)
		mark.Size = UDim2.fromOffset(m, m)
		if class ~= "pack" then
			TierMark.badge(mark, class, m)
		end
		local word = Make.text(strip, "Word", if class == "pack" then Loc.t("dealer.exclusive", nil, "EXCLUSIVE") else Loc.t("tier." .. class, nil, string.upper(class)), Theme.type.title, c.ink)
		word.AnchorPoint = Vector2.new(0.5, 0.5)
		word.Rotation = -90
		local room = h - (if class == "pack" then 12 else m + 14)
		word.Position = UDim2.fromOffset(math.floor(n / 2), h - 5 - math.floor(room / 2))
		word.Size = UDim2.fromOffset(room, n)
		word.TextXAlignment = Enum.TextXAlignment.Center
		word.TextTruncate = Enum.TextTruncate.None
		word.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = math.floor(n * P.word)
		cap.MinTextSize = 6
		cap.Parent = word
		return { ground = false, foot = "fade", left = n, top = 0, shadow = false }
	elseif look == "metal" then
		local sheet = block(body, "Metal", WHITE, w, foot + Theme.radius.md)
		local g = Instance.new("UIGradient")
		g.Color = c.metal
		g.Rotation = M.turn
		g.Parent = sheet
		local seconds = M.seconds[class]
		if seconds then
			g.Offset = Vector2.new(-M.far, 0)
			Shine.sway(g, seconds, { Offset = Vector2.new(M.far, 0) })
		end
		return { ground = true, foot = "band", left = 0, top = 0, shadow = true }
	elseif look == "plate" then
		local top = foot - 1
		local ph = h - top - L.edge
		local pw = w - 2 * L.edge
		if class ~= "common" then
			-- The class's paint behind the car, dusked: the plate is the bright part.
			local wall = block(body, "Wall", c.floor, w, h)
			crossing(wall, class)
		end
		local plate = block(body, "Plate", L.white, pw, ph, Theme.radius.sm)
		plate.Position = UDim2.fromOffset(L.edge, top)
		Make.stroke(plate, L.ink, L.line, 0)
		local n = math.clamp(math.floor(w * L.strip), L.least, L.most)
		-- Rounded at the plate's own end, square where its words are.
		local clip = Make.frame(plate, "Strip")
		clip.AnchorPoint = Vector2.new(1, 0)
		clip.Position = UDim2.fromScale(1, 0)
		clip.Size = UDim2.new(0, n, 1, 0)
		clip.ClipsDescendants = true
		local strip = Make.frame(clip, "Ground", c.mark, 0)
		strip.Position = UDim2.fromOffset(-Theme.radius.md, 0)
		strip.Size = UDim2.new(1, Theme.radius.md, 1, 0)
		Make.corner(strip, Theme.radius.sm)
		if class == "pack" then
			strip.BackgroundColor3 = WHITE
			Prize.foil(strip, true)
		end
		local line = Make.frame(plate, "Line", L.ink, 0)
		line.AnchorPoint = Vector2.new(1, 0)
		line.Position = UDim2.new(1, -n, 0, 0)
		line.Size = UDim2.new(0, L.line, 1, 0)
		local m = math.min(n - 6, ph - 8)
		if class ~= "pack" then
			local mark = TierMark.badge(clip, class, m)
			mark.BackgroundTransparency = 0
			mark.AnchorPoint = Vector2.new(0.5, 0.5)
			mark.Position = UDim2.fromScale(0.5, 0.5)
		end
		return { ground = true, foot = "clear", keep = true, left = 0, top = 0, right = n + L.edge - 2, shadow = class ~= "common", ink = L.ink, price = L.ink }
	elseif look == "swatch" then
		local paint = block(body, "Paint", c.wall, w, foot + Theme.radius.md)
		if class == "pack" then
			paint.BackgroundColor3 = WHITE
			Prize.foil(paint, true)
		end
		crossing(paint, class)
		local ink = Theme.raised.light.ink
		return { ground = true, foot = "band", left = 0, top = 0, shadow = true, ink = ink, price = ink, footColour = Theme.raised.light.foot }
	elseif look == "kerb" then
		local n = math.max(math.floor(h * E.share), E.least)
		block(body, "Road", if class == "common" then c.floor else c.floor:Lerp(E.black, 0.25), w, foot + Theme.radius.md)
		local kerb = Make.frame(body, "Kerb", E.black, 0)
		kerb.Position = UDim2.fromOffset(0, foot - n)
		kerb.Size = UDim2.fromOffset(w, n + 1)
		-- As many as end on the colour at both sides.
		local count = math.max(math.floor(w / (n * E.long)), 3)
		count += 1 - count % 2
		local long = w / count
		for i = 0, count - 1, 2 do
			local b = Make.frame(kerb, `Block{i}`, if class == "common" then WHITE else c.mark, 0)
			b.Position = UDim2.fromOffset(math.floor(i * long + 0.5), 0)
			b.Size = UDim2.new(0, math.floor((i + 1) * long + 0.5) - math.floor(i * long + 0.5), 1, 0)
		end
		return { ground = true, foot = "band", left = 0, top = 0, shadow = true }
	elseif look == "frame" then
		local card = block(body, "Card", c.mark, w, h)
		if class == "pack" then
			card.BackgroundColor3 = WHITE
			Prize.foil(card, true)
		end
		crossing(card, class)
		local window = Make.frame(body, "Window", Theme.color.block, 0)
		window.Position = UDim2.fromOffset(F.edge, F.edge)
		window.Size = UDim2.fromOffset(w - 2 * F.edge, foot - F.edge - 1)
		Make.corner(window, Theme.radius.sm)
		return { ground = true, foot = "clear", keep = true, left = 0, top = 0, shadow = false, ink = c.ink, price = c.ink }
	elseif look == "sun" then
		block(body, "Sky", Theme.color.block, w, foot + Theme.radius.md)
		local y = math.floor(car.y + car.h * U.horizon)
		local sky = Make.frame(body, "Clip")
		sky.Size = UDim2.fromOffset(w, y)
		sky.ClipsDescendants = true
		local n = math.floor(math.min(foot * U.share, w * 0.7))
		local sun = Make.frame(sky, "Sun", c.mark, 0)
		sun.AnchorPoint = Vector2.new(0.5, 0)
		sun.Position = UDim2.fromOffset(math.floor(w / 2), math.max(math.floor(h * 0.045), y - math.floor(n * 0.8)))
		sun.Size = UDim2.fromOffset(n, n)
		Make.corner(sun, Theme.radius.pill)
		if class == "pack" then
			sun.BackgroundColor3 = WHITE
			Prize.foil(sun, true)
		end
		local sand = Make.frame(body, "Sand", c.floor, 0)
		sand.Position = UDim2.fromOffset(0, y)
		sand.Size = UDim2.fromOffset(w, foot - y + 1)
		return { ground = true, foot = "band", left = 0, top = 0, shadow = true }
	elseif look == "split" then
		block(body, "Dark", Theme.color.block, w, foot + Theme.radius.md)
		local half = block(body, "Half", c.wall, w, foot + Theme.radius.md)
		if class == "pack" then
			half.BackgroundColor3 = c.metal.Keypoints[4].Value
		end
		local g = Instance.new("UIGradient")
		g.Rotation = TURN
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.497, 1),
			NumberSequenceKeypoint.new(0.503, 0),
			NumberSequenceKeypoint.new(1, 0),
		})
		g.Parent = half
		return { ground = true, foot = "band", left = 0, top = 0, shadow = true }
	end
	-- corner
	if class == "common" then
		return { ground = false, foot = "fade", left = 0, top = 0, shadow = false }
	end
	local n = math.floor(h * C.share)
	local fold = block(body, "Fold", c.mark, n, n)
	local g = Instance.new("UIGradient")
	g.Rotation = 45
	if class == "pack" then
		fold.BackgroundColor3 = WHITE
		g.Color = c.metal
	end
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.495, 0),
		NumberSequenceKeypoint.new(0.505, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = fold
	local m = math.floor(n * C.mark)
	if class ~= "pack" then
		local mark = TierMark.badge(body, class, m)
		mark.BackgroundTransparency = 0
		mark.Position = UDim2.fromOffset(math.floor(n * 0.08), math.floor(n * 0.08))
	else
		local star = Make.text(body, "Star", "★", Theme.type.title, c.ink)
		star.TextSize = m
		star.TextXAlignment = Enum.TextXAlignment.Center
		star.Position = UDim2.fromOffset(math.floor(n * 0.06), math.floor(n * 0.06))
		star.Size = UDim2.fromOffset(m, m)
	end
	-- Under the words, along the tile's foot: the class's line.
	local rule = Make.frame(body, "Rule")
	rule.Position = UDim2.fromOffset(0, h - C.line)
	rule.Size = UDim2.fromOffset(w, C.line)
	rule.ClipsDescendants = true
	rule.ZIndex = 2
	local paint = block(rule, "Paint", c.mark, w, h)
	paint.Position = UDim2.fromOffset(0, C.line - h)
	return { ground = false, foot = "fade", left = 0, top = 0, shadow = false }
end

return CarTiles
