--!strict
-- What stands over OPEN FREE in the store's DAILY CASE block (the owner,
-- 2026-12-25: "enhance the free case system as a whole. visually how it looks
-- in the store first"): the open case and what it can give, on the same cards
-- that run past in the opening (CaseFace). Three looks for the owner to pick
-- from beside the block as it was ("now", StoreShelf's own), walked by the
-- CASE chip on TODAY (the LocalPlayer attribute `CaseBlock`):
--   * "bench": a panel of the opening's own workshop, the case on its bench
--     and the reel running over it;
--   * "reel": the same without the panel, standing free on the page;
--   * "fan": the case with a hand of cards standing out of it, a legendary
--     in the middle.
-- The cards move as whole cards or not at all; their pictures stay still.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local CaseFace = require(script.Parent:WaitForChild("CaseFace"))

local CaseBlock = {}
CaseBlock.LOOKS = { "bench", "reel", "fan", "now" }

export type Block = {
	-- The case's picture and its cards: what a press shrinks.
	scale: UIScale,
	-- The FREE flag's middle, in the block.
	flag: Vector2,
	-- Today's case waits, or has been opened.
	ready: (on: boolean) -> (),
}

-- The open case's picture (Make.art.caseBox) in its own pixels, and its front
-- rim: from its left corner to its right, the line things inside go behind.
local BOX = { size = Vector2.new(512, 412), rim = { Vector2.new(30, 163), Vector2.new(140, 184), Vector2.new(492, 157) }, foot = 392 }
-- Shares of the block's height, but `w` (of its width).
local K = {
	-- the case's foot and its width; the cards' middle and height
	foot = 0.685,
	w = 0.66,
	card = { y = 0.285, h = 0.25, gap = 0.06 },
	-- a card's height over its width, and the reel's seconds a card
	tall = 1.24,
	pace = 1.9,
	-- the hand (CaseConfig.front.hand): degrees between two, a card's height,
	-- how far over the turning point its middle is (of its height), the
	-- turning point under the rim
	fan = { step = 18, h = 0.285, out = 1.05, under = 0.115 },
	-- the pointer over and under the middle card
	tooth = 0.028,
	-- the panel (its top and foot; the cards run the panel's width)
	panel = { top = 0.03, foot = 0.885, wall = 83653523135045, wood = 100582051204487, tint = Color3.fromRGB(255, 240, 230), bench = 0.55 },
	-- the light behind the cards
	light = { across = 1.5, bright = 0.5, dim = 0.72 },
	-- after today's is opened: how dark it all stands
	opened = Color3.fromRGB(120, 112, 118),
}

local function rimAt(x: number): number
	local a, m, z = BOX.rim[1], BOX.rim[2], BOX.rim[3]
	if x <= m.X then
		return a.Y + (m.Y - a.Y) * math.clamp((x - a.X) / (m.X - a.X), 0, 1)
	end
	return m.Y + (z.Y - m.Y) * math.clamp((x - m.X) / (z.X - m.X), 0, 1)
end

-- A card's face with its rarity's line round it.
local function cardOf(parent: Instance, id: string, w: number, h: number): Frame
	local f = CaseFace.new(parent, id, w, h, math.floor(w * 0.11), true)
	local color = CaseConfig.reel.metal[CaseFace.tier(id)] or CaseConfig.reel.metal.common
	Make.stroke(f, color, math.max(1.5, w * 0.022), 0)
	return f
end

-- Draws `look` in `holder`, `w` x `h` (the whole block).
function CaseBlock.new(holder: Frame, look: string, w: number, h: number): Block
	local panel = look == "bench"
	if panel then
		local P = K.panel
		local top, tall = math.floor(h * P.top), math.floor(h * (P.foot - P.top))
		local card = Make.frame(holder, "Panel", Theme.color.ground, 0)
		card.Position = UDim2.fromOffset(0, top)
		card.Size = UDim2.fromOffset(w, tall)
		card.ClipsDescendants = true
		Make.corner(card, Theme.radius.lg)
		local wall = Make.image(card, "Wall", `rbxassetid://{P.wall}`, P.tint)
		-- (On behind the bench, whose rounded top corners it fills.)
		wall.Size = UDim2.fromScale(1, P.bench + 0.1)
		wall.ScaleType = Enum.ScaleType.Crop
		Make.corner(wall, Theme.radius.lg)
		local wood = Make.image(card, "Bench", `rbxassetid://{P.wood}`, P.tint)
		wood.Position = UDim2.fromScale(0, P.bench)
		wood.Size = UDim2.fromScale(1, 1 - P.bench)
		wood.ScaleType = Enum.ScaleType.Crop
		Make.corner(wood, Theme.radius.lg)
		-- darker to the top, for the title, and to the foot, for the button
		local veil = Make.frame(card, "Veil", Theme.color.ground, 0)
		veil.Size = UDim2.fromScale(1, 1)
		Make.corner(veil, Theme.radius.lg)
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.15),
			NumberSequenceKeypoint.new(0.24, 0.8),
			NumberSequenceKeypoint.new(0.66, 0.92),
			NumberSequenceKeypoint.new(1, 0.3),
		})
		run.Parent = veil
		-- the page's gold line, as round the banner beside it
		Make.stroke(card, Theme.color.gold, 1.2, 0.35)
	end

	local body = Make.frame(holder, "Case")
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromOffset(w / 2, h * 0.42)
	body.Size = UDim2.fromOffset(w, h)
	local scale = Make.scale(body)
	-- (Everything in it is placed in the block's own pixels.)
	local at = Make.frame(body, "At")
	at.Position = UDim2.fromOffset(0, math.floor(h * 0.5 - h * 0.42))
	at.Size = UDim2.fromOffset(w, h)

	local fan = look == "fan"
	local boxW = math.floor(w * K.w)
	local px = boxW / BOX.size.X
	local boxH = math.floor(BOX.size.Y * px)
	local boxX = math.floor((w - boxW) / 2)
	local boxY = math.floor(h * K.foot - BOX.foot * px)

	local lit = Make.frame(at, "Lit")
	lit.Size = UDim2.fromScale(1, 1)
	Shine.halo(lit, w / 2, h * (if fan then 0.33 else 0.4), w * K.light.across, Shine.WARM, K.light.bright, K.light.dim)
	local shadow = Make.image(at, "Shadow", Make.art.spot, Color3.new(0, 0, 0), 0.05)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.fromOffset(w / 2, boxY + BOX.foot * px * 0.97)
	shadow.Size = UDim2.fromOffset(boxW * 1.1, boxH * 0.24)
	local box = Make.image(at, "Box", Make.art.caseBox)
	box.Position = UDim2.fromOffset(boxX, boxY)
	box.Size = UDim2.fromOffset(boxW, boxH)
	local boxes: { ImageLabel } = { box }

	local stop: Tween? = nil
	-- (A group on the free reel, so its cards can fade out at the sides.)
	local row: GuiObject
	if look == "reel" then
		local group = Instance.new("CanvasGroup")
		group.Name = "Cards"
		group.BackgroundTransparency = 1
		group.BorderSizePixel = 0
		group.Parent = at
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0),
			NumberSequenceKeypoint.new(0.8, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Parent = group
		row = group
	else
		row = Make.frame(at, "Cards")
	end
	if fan then
		local F = K.fan
		row.Size = UDim2.fromScale(1, 1)
		row.ZIndex = 2
		local ch = math.floor(h * F.h)
		local cw = math.floor(ch / K.tall)
		local cx, cy = w / 2, boxY + rimAt(BOX.size.X / 2) * px + h * F.under
		local hand = CaseConfig.front.hand
		local mid = (#hand + 1) / 2
		for i, id in hand do
			local a = math.rad((i - mid) * F.step)
			local f = cardOf(row, id, cw, ch)
			f.AnchorPoint = Vector2.new(0.5, 0.5)
			f.Position = UDim2.fromOffset(cx + math.sin(a) * ch * F.out, cy - math.cos(a) * ch * F.out)
			f.Rotation = (i - mid) * F.step
			f.ZIndex = 10 - math.floor(math.abs(i - mid))
		end
		-- The case's front again over their feet, cut along its rim: a few
		-- upright slices of the same picture, each from the rim down.
		local front = Make.frame(at, "Front")
		front.Size = UDim2.fromScale(1, 1)
		front.ZIndex = 3
		local slices = 24
		local x0, x1 = BOX.rim[1].X, BOX.rim[3].X
		for i = 0, slices - 1 do
			local a, z = math.floor(x0 + (x1 - x0) * i / slices), math.floor(x0 + (x1 - x0) * (i + 1) / slices)
			local y = math.floor(rimAt((a + z) / 2))
			local s = Make.image(front, "Slice", Make.art.caseBox)
			s.ImageRectOffset = Vector2.new(a, y)
			-- (Each runs on under the next: cut edge to edge they showed gaps
			-- at a phone's size.)
			local over = math.min(12, x1 - z)
			s.ImageRectSize = Vector2.new(z - a + over, BOX.size.Y - y)
			s.Position = UDim2.fromOffset(boxX + a * px, boxY + y * px)
			s.Size = UDim2.fromOffset((z - a + over) * px, (BOX.size.Y - y) * px)
			table.insert(boxes, s)
		end
	else
		local ch = math.floor(h * K.card.h)
		local cw = math.floor(ch / K.tall)
		local pitch = cw + math.max(5, math.floor(cw * K.card.gap * 2))
		local cy = math.floor(h * K.card.y)
		row.Position = UDim2.fromOffset(0, cy - math.floor(ch / 2) - 4)
		row.Size = UDim2.fromOffset(w, ch + 8)
		row.ClipsDescendants = true
		row.ZIndex = 2
		local track = Make.frame(row, "Track")
		track.Size = UDim2.fromOffset(1, ch)
		local ids = CaseConfig.front.run
		-- Once round and as many again as the block shows, so it closes.
		local extra = math.ceil(w / pitch) + 1
		for i = 0, #ids + extra - 1 do
			local f = cardOf(track, ids[i % #ids + 1], cw, ch)
			f.Position = UDim2.fromOffset(i * pitch, 4)
		end
		-- (It starts with its best card under the pointer.)
		local home = math.floor(w / 2 - cw / 2)
		if home > 0 then
			for i = 1, math.ceil(home / pitch) do
				local f = cardOf(track, ids[(-i) % #ids + 1], cw, ch)
				f.Position = UDim2.fromOffset(-i * pitch, 4)
				end
		end
		track.Position = UDim2.fromOffset(home, 0)
		if not Motion.calm() then
			local tween = TweenService:Create(track, TweenInfo.new(#ids * K.pace, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Position = UDim2.fromOffset(home - #ids * pitch, 0) })
			tween:Play()
			stop = tween
		end
		local tooth = math.max(6, math.floor(h * K.tooth))
		for _, up in { true, false } do
			local t = Make.text(at, "Pointer", if up then "▼" else "▲", Theme.type.title, Theme.color.gold)
			t.TextSize = tooth * 2
			t.TextXAlignment = Enum.TextXAlignment.Center
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Size = UDim2.fromOffset(tooth * 4, tooth * 3)
			t.Position = UDim2.fromOffset(w / 2, cy + (if up then -1 else 1) * (ch / 2 + tooth * 0.35))
			t.ZIndex = 4
		end
	end

	return {
		scale = scale,
		flag = Vector2.new(w / 2 + boxW * 0.36, h * (if fan then 0.6 else 0.62)),
		ready = function(on: boolean)
			lit.Visible = on
			for _, b in boxes do
				b.ImageColor3 = if on then Color3.new(1, 1, 1) else K.opened
			end
			if stop then
				if on then
					stop:Play()
				else
					stop:Pause()
				end
			end
		end,
	}
end

return CaseBlock
