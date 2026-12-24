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
-- Then, the same day: "for the cards again, improve them - gold and exlusive
-- shoudl stand out more from epic and rare. like there should be an accending
-- order ... of appeal". Until then a class was its colour and little else (a
-- legendary flat amber, a pack's car a pale gold beside it). Now every look
-- has the same ladder, each class adding one thing to the one under it:
--   common     flat and muted
--   rare       flat
--   epic       a light crosses it now and then
--   legendary  gold metal, its light rolling, and a gold line round the tile
--   pack       the packs' own foil, rolling, a wider line round the tile, and
--              its words in gold on night where the others' are on cream
-- Rules from the owner's earlier rounds: the car's picture never moves; no
-- glow, no soft light, nothing running round a rim (the lines stand still).
-- Under Reduce Motion all of it stands still.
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
-- SIGN: its line's inset and thickness (`thick`: a legendary's and a pack's).
-- `every`: a light crosses an epic this often, seconds (the two over it have
-- a light of their own that never stops); `bands`: DUSK's, whose bands are
-- flat for every class.
local S = {
	inset = 4, line = 1.5, thick = { legendary = 2, pack = 3 } :: { [string]: number },
	every = { epic = 7 } :: { [string]: number },
	bands = { epic = 7, legendary = 4, pack = 3 } :: { [string]: number },
	strength = 0.45,
}
-- The banner: its height of the tile's, least and most; its words' of its own.
local B = { share = 0.17, least = 17, most = 30, word = 0.68 }
-- Metal: its light's lean, how far it rolls, and one way's seconds. On the
-- metal looks a rare's and an epic's stand still and are `satin`: this far
-- from polished to flat (all but a common's rolled, as bright as the gold:
-- no ladder).
local M = { turn = 24, far = 0.4, seconds = { legendary = 2.6 } :: { [string]: number }, satin = { rare = 0.62, epic = 0.5 } :: { [string]: number } }
-- The ladder's line round a tile, just inside its edge: its thickness, and
-- its metal. A legendary's is pale gold on its gold; a pack's the foil's own.
local function run(...: string): ColorSequence
	local list = { ... }
	local keys: { ColorSequenceKeypoint } = {}
	for i, hex in list do
		keys[i] = ColorSequenceKeypoint.new((i - 1) / (#list - 1), Color3.fromHex(hex))
	end
	return ColorSequence.new(keys)
end
local R = {
	thick = { legendary = 2, pack = 3 } :: { [string]: number },
	turn = 35,
	metal = { legendary = run("#C98A12", "#FFE9A8", "#FFFBEA", "#F5C24A", "#FFE9A8", "#C98A12"), pack = Prize.RIM } :: { [string]: ColorSequence },
	-- Gold with no dark in it, for a ground that dark words stand on.
	bright = run("#E9A82C", "#F7C348", "#FFF3C4", "#F7C348", "#E9A82C"),
}
-- A pack's car's words: gold on night.
local NIGHT = Color3.fromRGB(26, 20, 35)
-- The looks with a line of their own inside the edge (SIGN's): it is the
-- ladder's there.
local LINED = { sign = true, medal = true } :: { [string]: boolean }
-- LABEL's band of words: as the banner's, thinner (the car keeps its height).
local L = { share = 0.13, least = 14, most = 22 }
local T = { trim = 2 } -- TWOTONE's trim, thickness
local P = { side = 6 } -- POSTER: a pack's car's foil starts this far before the car on a wide tile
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

-- A light crossing `on` now and then, for the classes S.every names (`bands`:
-- S.bands).
local function crossing(on: GuiObject, class: string, bands: boolean?)
	local every = (if bands then S.bands else S.every)[class]
	if every then
		Shine.run(Shine.sheenOn(on, Theme.radius.md, S.strength), every)
	end
end

-- The ladder's material on `o`, flat in its class's colour until now: gold
-- metal for a legendary, the packs' foil for a pack's car, both rolling.
-- `bright`: for a ground that dark words stand on (the metal's ends and the
-- foil's are dark).
local function painted(o: Frame, class: string, bright: boolean?)
	if class == "pack" then
		o.BackgroundColor3 = WHITE
		Prize.foil(o, bright)
	elseif class == "legendary" then
		o.BackgroundColor3 = WHITE
		local g = Instance.new("UIGradient")
		g.Color = if bright then R.bright else Theme.carTile.legendary.metal
		g.Rotation = M.turn
		g.Offset = Vector2.new(-M.far, 0)
		g.Parent = o
		Shine.sway(g, M.seconds.legendary, { Offset = Vector2.new(M.far, 0) })
	end
end

-- Metal down to `h`: a rare's and an epic's satin and still (a light crosses
-- the epic's), a legendary's polished and rolling, a pack's car's the foil.
local function metal(body: GuiObject, class: string, w: number, h: number)
	local sheet = block(body, "Metal", WHITE, w, h)
	if class == "pack" then
		Prize.foil(sheet)
		return
	end
	local c = Theme.carTile[class] or Theme.carTile.common
	local colours = c.metal
	local satin = M.satin[class]
	if satin then
		local keys: { ColorSequenceKeypoint } = {}
		for i, k in colours.Keypoints do
			keys[i] = ColorSequenceKeypoint.new(k.Time, k.Value:Lerp(c.wall, satin))
		end
		colours = ColorSequence.new(keys)
	end
	local g = Instance.new("UIGradient")
	g.Color = colours
	g.Rotation = M.turn
	g.Parent = sheet
	crossing(sheet, class)
	local seconds = M.seconds[class]
	if seconds then
		g.Offset = Vector2.new(-M.far, 0)
		Shine.sway(g, seconds, { Offset = Vector2.new(M.far, 0) })
	end
end

-- The ladder's line round the tile, for the classes R.thick names.
local function rim(body: GuiObject, class: string, w: number, h: number)
	local thick = R.thick[class]
	if not thick then
		return
	end
	-- (A stroke is drawn outside its frame.)
	local f = Make.frame(body, "Rim")
	f.Position = UDim2.fromOffset(thick, thick)
	f.Size = UDim2.fromOffset(w - 2 * thick, h - 2 * thick)
	f.ZIndex = 3
	Make.corner(f, Theme.radius.md - thick)
	local g = Instance.new("UIGradient")
	g.Color = R.metal[class]
	g.Rotation = R.turn
	g.Parent = Make.stroke(f, WHITE, thick, 0)
end

-- The white line a road sign has inside its edge, a pack's in gold.
local function signLine(on: GuiObject, class: string, w: number, h: number)
	local line = Make.frame(on, "Line")
	line.Position = UDim2.fromOffset(S.inset, S.inset)
	line.Size = UDim2.fromOffset(w - 2 * S.inset, h - 2 * S.inset)
	Make.corner(line, Theme.radius.md - S.inset + 1)
	local stroke = Make.stroke(line, WHITE, S.thick[class] or S.line, if class == "common" then 0.6 else 0.05)
	if R.metal[class] then
		local g = Instance.new("UIGradient")
		g.Color = R.metal[class]
		g.Rotation = R.turn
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

local function draw(look: string, body: GuiObject, class: string, w: number, h: number, car: { x: number, y: number, w: number, h: number }, foot: number, head: number): Dress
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
		crossing(wall, class)
		return { ground = true, foot = "band", top = 0, bottom = 0, shadow = true }
	elseif look == "sign" then
		-- (A pack's car's board is night under its foil line, as it was.)
		local board = block(body, "Board", c.sign, w, h)
		if R.thick[class] then
			-- The ladder's metal behind the car only: the words keep the board
			-- (white on a gold whose light rolls was lost; a pack's car's
			-- board is night, and the black one was lost on it).
			painted(block(body, "Sheet", c.wall, w, foot + Theme.radius.md), class)
			local square = Make.frame(body, "BoardHead", c.sign, 0)
			square.Position = UDim2.fromOffset(0, foot)
			square.Size = UDim2.fromOffset(w, Theme.radius.md + 1)
		end
		signLine(body, class, w, h)
		crossing(board, class)
		return { ground = true, foot = "clear", top = 0, bottom = 0, shadow = true, ink = if class == "pack" then c.mark else WHITE, price = if class == "legendary" then WHITE else nil }
	elseif look == "banner" then
		if class == "common" then
			return { ground = false, foot = "fade", top = 0, bottom = 0, shadow = false }
		end
		local n = math.clamp(math.floor(h * B.share), B.least, B.most)
		if class == "pack" then
			-- The foil behind the car and a night banner with gold words (its
			-- pale foil banner stood as a legendary's gold one beside it).
			Prize.foil(block(body, "Foil", WHITE, w, foot + Theme.radius.md))
		end
		local band = Make.frame(body, "Banner")
		band.Size = UDim2.fromOffset(w, n)
		band.ClipsDescendants = true
		-- Rounded at the tile's own corners, square along its foot.
		local ground = block(band, "Ground", if class == "pack" then NIGHT else c.mark, w, n + Theme.radius.md)
		if class == "pack" then
			classWords(band, class, w, n, c.mark)
			return { ground = true, foot = "band", top = n, bottom = 0, shadow = true }
		end
		painted(ground, class, true)
		classWords(band, class, w, n, c.ink)
		crossing(ground, class)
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
		return { ground = true, foot = "clear", top = 0, bottom = 0, shadow = true, ink = if class == "pack" then c.mark else WHITE, price = if class == "legendary" then WHITE else nil }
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
		if class == "pack" then
			-- Night all over, the foil behind the car alone: between the name
			-- and the price, or beside them on a wide tile (its pale foil all
			-- over was a legendary's gold again, and no ink stands on the
			-- dark one as its light rolls).
			block(body, "Sheet", NIGHT, w, h)
			local wide = car.x > w * 0.25
			local cut = Make.frame(body, "Window")
			cut.ClipsDescendants = true
			if wide then
				local x = math.floor(car.x - P.side)
				cut.Position = UDim2.fromOffset(x, 0)
				cut.Size = UDim2.fromOffset(w - x, h)
				local foil = block(cut, "Foil", WHITE, w - x + Theme.radius.md, h)
				foil.Position = UDim2.fromOffset(-Theme.radius.md, 0)
				Prize.foil(foil)
			else
				cut.Position = UDim2.fromOffset(0, head)
				cut.Size = UDim2.fromOffset(w, foot - head)
				local foil = Make.frame(cut, "Foil", WHITE, 0)
				foil.Size = UDim2.fromScale(1, 1)
				Prize.foil(foil)
			end
			return { ground = true, foot = "clear", keep = true, top = 0, bottom = 0, shadow = true, ink = c.mark, price = c.mark }
		end
		local sheet = block(body, "Sheet", c.wall, w, h)
		painted(sheet, class, true)
		crossing(sheet, class)
		return { ground = true, foot = "clear", keep = true, top = 0, bottom = 0, shadow = true, ink = c.ink, price = if class == "common" then nil else c.ink }
	elseif look == "twotone" then
		local low = if class == "pack" then NIGHT else c.floor
		block(body, "Under", low, w, h)
		local paint = block(body, "Paint", c.wall, w, foot)
		painted(paint, class)
		crossing(paint, class)
		-- Square at its foot, under the trim.
		local under = Make.frame(body, "UnderHead", low, 0)
		under.Position = UDim2.fromOffset(0, foot - 1)
		under.Size = UDim2.fromOffset(w, Theme.radius.md)
		-- (The class's metal along it was lost: dark at both ends.)
		local trim = Make.frame(body, "Trim", Theme.color.text, 0)
		trim.Position = UDim2.fromOffset(0, foot - T.trim)
		trim.Size = UDim2.fromOffset(w, T.trim)
		return { ground = true, foot = "clear", top = 0, bottom = T.trim, shadow = true, ink = if class == "pack" then c.mark else WHITE, price = if class == "legendary" then WHITE elseif class == "pack" then c.mark else nil }
	end
	-- dusk
	local y = math.floor(car.y + car.h * W.horizon)
	local shades = { c.floor, c.floor:Lerp(c.wall, 0.5), c.wall, c.wall:Lerp(WHITE, if class == "common" then 0.12 else 0.3) }
	if class == "pack" then
		-- Its sky is the foil (four gold bands were a legendary's again).
		Prize.foil(block(body, "Sky", WHITE, w, y + Theme.radius.md))
	else
		-- (The first is the tile's own round head; the rest are square on it.)
		block(body, "Band1", shades[1], w, y)
		for i = 2, D.bands do
			local from = math.floor(y * (i - 1) / D.bands)
			local band = Make.frame(body, `Band{i}`, shades[i], 0)
			band.Position = UDim2.fromOffset(0, from)
			band.Size = UDim2.fromOffset(w, math.floor(y * i / D.bands) - from)
		end
	end
	local sand = Make.frame(body, "Ground", if class == "pack" then NIGHT:Lerp(c.floor, 0.35) else c.floor:Lerp(Theme.color.block, 0.35), 0)
	sand.Position = UDim2.fromOffset(0, y)
	sand.Size = UDim2.fromOffset(w, foot - y + 1)
	-- (Its bands are flat for every class: the light over them is its ladder.)
	local over = Make.frame(body, "Bands")
	over.Size = UDim2.fromOffset(w, foot)
	crossing(over, class, true)
	return { ground = true, foot = "band", top = 0, bottom = 0, shadow = true }
end

-- Draws `look` for `class` on `body`, a tile whose face is `w` by `h`; the
-- car's picture will stand at `car` (its real box, not the room it has), the
-- words from `foot` down, and a name over the car (HEADED) down to `head`.
function CarTiles.dress(look: string, body: GuiObject, class: string, w: number, h: number, car: { x: number, y: number, w: number, h: number }, foot: number, head: number): Dress
	local d = draw(look, body, class, w, h, car, foot, head)
	if not LINED[look] then
		rim(body, class, w, h)
	end
	-- A pack's car's label: gold on night, where the others' is cream.
	if class == "pack" and d.footColour then
		local gold = Theme.carTile.pack.mark
		d.footColour = NIGHT
		d.ink = gold
		d.price = gold
	end
	return d
end

return CarTiles
