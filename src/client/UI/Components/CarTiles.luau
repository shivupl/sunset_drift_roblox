--!strict
-- What stands behind a car on its tile at the dealership, by its class: the
-- looks the owner is choosing from (2026-12-24, of the stripes: "need you to
-- go a different direction ... slightly too subtle. you can make some
-- variants of both for me to try"). In Studio a button on the page walks
-- them; the attribute DealerCards on the LocalPlayer holds the pick, the first one
-- where there is none.
--   wall     a coloured wall and floor, the car on its own shadow
--   sign     a road sign's board, white line round it
--   banner   the class across the tile's head in both languages, the car's
--            roof in front of it (the Arabic alone, huge behind the car, was
--            tried first: the car hid it)
--   strip    a licence plate's strip down the side, the class written up it
--   metal    painted metal whose light rolls; a pack's is rose gold
--   donut    the marks a car leaves going round
--   stripes  2026-12-24's first: racing stripes (CarStripes)
-- Rules from the owner's earlier rounds: the car's picture never moves; no
-- glow, no soft light, nothing running round a rim. Under Reduce Motion all
-- of it stands still.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local Loc = require(UI:WaitForChild("Loc"))
local Prize = require(script.Parent:WaitForChild("Prize"))
local CarStripes = require(script.Parent:WaitForChild("CarStripes"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local CarTiles = {}

CarTiles.CARDS = "DealerCards"
CarTiles.LOOKS = { "wall", "sign", "banner", "strip", "metal", "donut", "stripes" }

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
}

local WHITE = Color3.new(1, 1, 1)
local W = { horizon = 0.62 } -- where the wall meets the floor, down the car's height
local S = { inset = 4, line = 1.5, every = { epic = 7, legendary = 5, pack = 3.5 } :: { [string]: number }, strength = 0.45 }
-- The banner: its height of the tile's, least and most; its words' of its own.
local B = { share = 0.17, least = 17, most = 30, word = 0.68 }
local P = { share = 0.17, least = 18, most = 26, word = 0.62 }
local M = { turn = 24, far = 0.4, seconds = { rare = 4.2, epic = 3.4, legendary = 2.6, pack = 3 } :: { [string]: number } }
-- The donuts, across, of the tile's height: a pair of tyres to each.
local D = {
	rare = { 1.02 }, epic = { 1.2, 0.86 }, legendary = { 1.34, 1.02, 0.7 }, pack = { 1.34, 1.02, 0.7 },
	pair = 0.12, thick = 0.035, seconds = 7,
} :: any

function CarTiles.now(): string
	local id = Players.LocalPlayer:GetAttribute(CarTiles.CARDS)
	return if type(id) == "string" and table.find(CarTiles.LOOKS, id) then id else CarTiles.LOOKS[1]
end

local function block(parent: GuiObject, name: string, colour: Color3, w: number, h: number): Frame
	local f = Make.frame(parent, name, colour, 0)
	f.Size = UDim2.fromOffset(w, h)
	Make.corner(f, Theme.radius.md)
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
	elseif look == "donut" then
		local rings = D[class]
		if rings then
			local clip = Make.frame(body, "Donuts")
			clip.Position = UDim2.fromOffset(2, 2)
			clip.Size = UDim2.fromOffset(w - 4, foot)
			clip.ClipsDescendants = true
			for i, across in rings do
				for j = 0, 1 do
					local n = math.floor(h * (across - j * D.pair))
					local ring = Make.frame(clip, `Ring{i}{j}`)
					ring.AnchorPoint = Vector2.new(0.5, 0.5)
					ring.Position = UDim2.fromOffset(math.floor(car.x + car.w * 0.52), math.floor(car.y + car.h * 0.55))
					ring.Size = UDim2.fromOffset(n, n)
					Make.corner(ring, Theme.radius.pill)
					local s = Make.stroke(ring, c.mark, math.max(2, h * D.thick), 0)
					-- Fresh where the car is, worn away behind it.
					local g = Instance.new("UIGradient")
					g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.45, 0.1),
						NumberSequenceKeypoint.new(1, 0.85),
					})
					local turn = 40 + i * 130
					g.Rotation = turn
					g.Parent = s
					if not Motion.calm() then
						TweenService:Create(g, TweenInfo.new(D.seconds + i, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = turn + (if i % 2 == 0 then -360 else 360) }):Play()
					end
				end
			end
		end
		return { ground = false, foot = "fade", left = 0, top = 0, shadow = false }
	end
	CarStripes.new(body, class, w, h, Theme.radius.md)
	return { ground = false, foot = "fade", left = 0, top = 0, shadow = false }
end

return CarTiles
