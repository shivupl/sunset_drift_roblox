--!strict
-- What stands behind a car on its tile at the dealership, by its class: the
-- looks the owner is choosing from. In Studio and for a playtest account a
-- button on the page walks them; the attribute DealerCards on the LocalPlayer
-- holds the pick, FIRST where there is none.
-- 2026-12-24, of twelve: "for cards - narrow to 1,2,3,5,7 and make more using
-- these prefferences". Kept:
--   wall     a coloured wall and floor, the car on its own shadow
--   sign     a road sign's board, white line round it
--   banner   the class across the tile's head in both languages
--   metal    painted metal whose light rolls; a pack's is rose gold
--   swatch   a paint shop's chip: the class's colour over a cream label
-- What those have in common: the whole ground behind the car is the class's
-- colour (or metal), square to the tile, with one plain thing on it. What was
-- dropped put a shape there instead (a strip down the side, a licence plate,
-- kerb blocks, a frame, a sun, a slanted half, a folded corner; before them
-- tyre rings and racing stripes). So the new ones are of the first kind:
--   steel    METAL over SWATCH's cream label
--   medal    METAL over a dark foot, SIGN's line round both
--   label    WALL over a cream label, BANNER's words along the label's head
--   poster   the class's colour all over, the name large above the car
--   twotone  a two-tone paint job: the colour over its dark, a trim between
--   dusk     the wall in four flat bands, light at the ground
--   sadu     SWATCH with a Sadu weave's diamonds along the label's head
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

local CarTiles = {}

CarTiles.CARDS = "DealerCards"
CarTiles.LOOKS = { "wall", "sign", "banner", "metal", "swatch", "steel", "medal", "label", "poster", "twotone", "dusk", "sadu" }
-- What the page opens on until the owner picks: the first of the new ones.
CarTiles.FIRST = "steel"
-- The looks whose tile has the name over the car, not under it.
CarTiles.HEADED = { poster = true } :: { [string]: boolean }

-- What a look leaves for the tile to do.
export type Dress = {
	-- A ground of its own covers the tile: picked, the tile keeps it and its
	-- foot and rim turn cream (else the whole face does, as it always has).
	ground: boolean,
	-- What the words stand on: `fade` the tile's colour coming up from the
	-- foot, `band` a hard-edged block of it, `clear` nothing until picked.
	foot: "fade" | "band" | "clear",
	-- How much of the tile's head the look keeps for itself, and how much
	-- over the words.
	top: number,
	bottom: number,
	-- The words' and the price's colour on the look's own ground.
	ink: Color3?,
	price: Color3?,
	-- The car's painted shadow is drawn under it.
	shadow: boolean,
	-- The foot's colour until it is picked (the tile's own where nil).
	footColour: Color3?,
	-- With `clear`: the foot is the look's own when picked too.
	keep: boolean?,
}

local WHITE = Color3.new(1, 1, 1)
local W = { horizon = 0.62 } -- where the wall meets the floor, down the car's height
local S = { inset = 4, line = 1.5, every = { epic = 7, legendary = 5, pack = 3.5 } :: { [string]: number }, strength = 0.45 }
-- The banner: its height of the tile's, least and most; its words' of its own.
local B = { share = 0.17, least = 17, most = 30, word = 0.68 }
local M = { turn = 24, far = 0.4, seconds = { rare = 4.2, epic = 3.4, legendary = 2.6, pack = 3 } :: { [string]: number } }
-- LABEL's band of words: as the banner's, thinner (the car keeps its height).
local L = { share = 0.13, least = 14, most = 22 }
local T = { trim = 2 } -- TWOTONE's trim, thickness
local D = { bands = 4 }
-- SADU's band: its height of the tile's, least; its two lines; the diamonds'
-- height of what is between them, and the small one's in each.
local U = { share = 0.095, least = 10, line = 1.5, inner = 0.42, cloth = Color3.fromRGB(26, 20, 35), wool = Color3.fromRGB(250, 243, 230) }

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

-- The class's colour as flat paint, a pack's as its gold foil.
local function painted(o: Frame, class: string)
	if class == "pack" then
		o.BackgroundColor3 = WHITE
		Prize.foil(o, true)
	end
end

-- Metal down to `h`, its light rolling.
local function metal(body: GuiObject, class: string, w: number, h: number)
	local sheet = block(body, "Metal", WHITE, w, h)
	local g = Instance.new("UIGradient")
	g.Color = (Theme.carTile[class] or Theme.carTile.common).metal
	g.Rotation = M.turn
	g.Parent = sheet
	local seconds = M.seconds[class]
	if seconds then
		g.Offset = Vector2.new(-M.far, 0)
		Shine.sway(g, seconds, { Offset = Vector2.new(M.far, 0) })
	end
end

-- The white line a road sign has inside its edge, a pack's in gold.
local function signLine(on: GuiObject, class: string, w: number, h: number)
	local line = Make.frame(on, "Line")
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
end

-- The class's word at the left of `on`, the Arabic at its right.
local function classWords(on: GuiObject, class: string, w: number, h: number, ink: Color3)
	local key = if class == "pack" then "dealer.exclusive" else "tier." .. class
	local words = { Loc.t(key, nil, string.upper(class)) }
	local arabic = Loc.arabic(key)
	if arabic and not Loc.rtl() then
		words[2] = arabic
	end
	for i, text in words do
		local t = Make.text(on, `Word{i}`, text, if i == 1 then Theme.type.title else Theme.type.arabic, ink)
		t.Position = UDim2.fromOffset(8, 0)
		t.Size = UDim2.fromOffset(w - 16, h)
		t.TextSize = math.floor(h * B.word)
		t.TextXAlignment = if i == 1 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right
		t.TextTruncate = Enum.TextTruncate.None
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
		painted(wall, class)
		local y = math.floor(car.y + car.h * W.horizon)
		local floor = Make.frame(body, "Ground", c.floor, 0)
		floor.Position = UDim2.fromOffset(0, y)
		floor.Size = UDim2.fromOffset(w, foot - y + 1)
		if class == "legendary" then
			crossing(wall, class)
		end
		return { ground = true, foot = "band", top = 0, bottom = 0, shadow = true }
	elseif look == "sign" then
		local board = block(body, "Board", c.sign, w, h)
		signLine(board, class, w, h)
		crossing(board, class)
		return { ground = true, foot = "clear", top = 0, bottom = 0, shadow = true, ink = WHITE, price = if class == "legendary" then WHITE else nil }
	elseif look == "banner" then
		if class == "common" then
			return { ground = false, foot = "fade", top = 0, bottom = 0, shadow = false }
		end
		local n = math.clamp(math.floor(h * B.share), B.least, B.most)
		local band = Make.frame(body, "Banner")
		band.Size = UDim2.fromOffset(w, n)
		band.ClipsDescendants = true
		-- Rounded at the tile's own corners, square along its foot.
		local ground = block(band, "Ground", c.mark, w, n + Theme.radius.md)
		painted(ground, class)
		classWords(band, class, w, n, c.ink)
		if class == "legendary" then
			crossing(ground, class)
		end
		return { ground = false, foot = "fade", top = n, bottom = 0, shadow = false }
	elseif look == "metal" then
		metal(body, class, w, foot + Theme.radius.md)
		return { ground = true, foot = "band", top = 0, bottom = 0, shadow = true }
	elseif look == "swatch" or look == "steel" or look == "sadu" then
		if look == "steel" then
			metal(body, class, w, foot + Theme.radius.md)
		else
			local paint = block(body, "Paint", c.wall, w, foot + Theme.radius.md)
			painted(paint, class)
			crossing(paint, class)
		end
		local bottom = 0
		if look == "sadu" then
			-- Whole diamonds, point to point: nothing turned is cut at an edge
			-- (Roblox does not clip a rotated piece).
			bottom = math.max(math.floor(h * U.share), U.least)
			local cloth = Make.frame(body, "Sadu", U.cloth, 0)
			cloth.Position = UDim2.fromOffset(0, foot - bottom)
			cloth.Size = UDim2.fromOffset(w, bottom + 1)
			for i = 0, 1 do
				local line = Make.frame(cloth, "Line", c.mark, 0)
				line.AnchorPoint = Vector2.new(0, i)
				line.Position = UDim2.fromScale(0, i)
				line.Size = UDim2.new(1, 0, 0, U.line)
			end
			local tall = bottom - 2 * U.line - 1
			local count = math.max(math.floor(w / tall), 1)
			local each = w / count
			local function diamond(name: string, colour: Color3, at: number, n: number)
				local d = Make.frame(cloth, name, colour, 0)
				d.AnchorPoint = Vector2.new(0.5, 0.5)
				d.Position = UDim2.new(0, at, 0.5, 0)
				d.Size = UDim2.fromOffset(n, n)
				d.Rotation = 45
			end
			for i = 1, count do
				local at = (i - 0.5) * each
				-- (A square's side is its diagonal over the root of two.)
				local colour = if i % 2 == 0 then U.wool else c.mark
				diamond("Diamond", colour, at, tall / math.sqrt(2))
				diamond("Middle", U.cloth, at, tall * U.inner / math.sqrt(2))
			end
		end
		local ink = Theme.raised.light.ink
		return { ground = true, foot = "band", top = 0, bottom = bottom, shadow = true, ink = ink, price = ink, footColour = Theme.raised.light.foot }
	elseif look == "medal" then
		metal(body, class, w, foot + Theme.radius.md)
		-- The foot, square at its head.
		local base = block(body, "Base", c.sign, w, h - foot)
		base.Position = UDim2.fromOffset(0, foot)
		local square = Make.frame(body, "BaseHead", c.sign, 0)
		square.Position = UDim2.fromOffset(0, foot)
		square.Size = UDim2.fromOffset(w, Theme.radius.md)
		signLine(body, class, w, h)
		return { ground = true, foot = "clear", top = 0, bottom = 0, shadow = true, ink = WHITE, price = if class == "legendary" then WHITE else nil }
	elseif look == "label" then
		-- A common car has no word: the plain label.
		local n = if class == "common" then 0 else math.clamp(math.floor(h * L.share), L.least, L.most)
		local wall = block(body, "Wall", c.wall, w, foot + Theme.radius.md)
		painted(wall, class)
		crossing(wall, class)
		if n > 0 then
			local band = Make.frame(body, "Band", if class == "pack" then U.cloth else c.floor, 0)
			band.Position = UDim2.fromOffset(0, foot - n)
			band.Size = UDim2.fromOffset(w, n + 1)
			classWords(band, class, w, n, if class == "pack" then c.mark else WHITE)
		end
		local ink = Theme.raised.light.ink
		return { ground = true, foot = "band", top = 0, bottom = n, shadow = true, ink = ink, price = ink, footColour = Theme.raised.light.foot }
	elseif look == "poster" then
		local sheet = block(body, "Sheet", c.wall, w, h)
		painted(sheet, class)
		crossing(sheet, class)
		return { ground = true, foot = "clear", keep = true, top = 0, bottom = 0, shadow = true, ink = c.ink, price = if class == "common" then nil else c.ink }
	elseif look == "twotone" then
		block(body, "Under", c.floor, w, h)
		local paint = block(body, "Paint", c.wall, w, foot)
		painted(paint, class)
		crossing(paint, class)
		-- Square at its foot, under the trim.
		local under = Make.frame(body, "UnderHead", c.floor, 0)
		under.Position = UDim2.fromOffset(0, foot - 1)
		under.Size = UDim2.fromOffset(w, Theme.radius.md)
		-- (The class's metal along it was lost: dark at both ends.)
		local trim = Make.frame(body, "Trim", Theme.color.text, 0)
		trim.Position = UDim2.fromOffset(0, foot - T.trim)
		trim.Size = UDim2.fromOffset(w, T.trim)
		return { ground = true, foot = "clear", top = 0, bottom = T.trim, shadow = true, ink = WHITE, price = if class == "legendary" or class == "pack" then WHITE else nil }
	end
	-- dusk
	local y = math.floor(car.y + car.h * W.horizon)
	local shades = { c.floor, c.floor:Lerp(c.wall, 0.5), c.wall, c.wall:Lerp(WHITE, if class == "common" then 0.12 else 0.3) }
	-- (The first is the tile's own round head; the rest are square on it.)
	block(body, "Band1", shades[1], w, y)
	for i = 2, D.bands do
		local from = math.floor(y * (i - 1) / D.bands)
		local band = Make.frame(body, `Band{i}`, shades[i], 0)
		band.Position = UDim2.fromOffset(0, from)
		band.Size = UDim2.fromOffset(w, math.floor(y * i / D.bands) - from)
	end
	local sand = Make.frame(body, "Ground", c.floor:Lerp(Theme.color.block, 0.35), 0)
	sand.Position = UDim2.fromOffset(0, y)
	sand.Size = UDim2.fromOffset(w, foot - y + 1)
	return { ground = true, foot = "band", top = 0, bottom = 0, shadow = true }
end

return CarTiles
