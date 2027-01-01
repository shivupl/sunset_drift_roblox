--!strict
-- What a pack holds, turning by on a wheel: the one in the middle is large
-- and clear, the one before it and the one after stand over and under it,
-- smaller and fainter, and each grows as it comes to the middle. (The owner,
-- 2026-12-22, of three foil boxes there: "need to be changed a lot to fit
-- way more"; then of three rows alike, stepping up together: "pretty good
-- now with the cycling of features - just needs better styling as looks kind
-- of robotic".) Every thing in the pack comes by, its picture beside its
-- name (Prize.words). They keep to the slant they stand beside. Under
-- Reduce Motion the first stands in the middle.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local PackRoll = {}

export type Roll = { root: Frame, set: (on: boolean) -> () }

-- Seconds one stands in the middle, and the next takes to come to it: it
-- sets off softly and settles, a spring with no bounce (`PULL`: how taut).
local STAND, MOVE, PULL = 1.25, 0.75, 9
-- The middle one's height, of the wheel's; how large and how clear the two
-- beside it are.
local MID, SMALL, FAINT = 0.44, 0.74, 0.62
-- The same where only the one after is shown (`pair`): the clear one's
-- height, and by when the one going up is gone (of a step).
local PAIR_MID, PAIR_GONE = 0.58, 0.55
-- A picture, words and the gap between, of the middle one's height.
local ART, WORDS, GAP = 1.05, 0.74, 0.26
-- A letter's width, of its size, over a whole name (measured in Studio:
-- 0.40 on "+1,500 CASH DAILY", 0.44 on "CHAMPAGNE WHEELS").
local EM = 0.455

-- A drawn car's picture, of its square.
local CAR = UDim2.fromScale(1.16, 0.75)

local function spring(t: number): number
	local function at(x: number): number
		return 1 - (1 + PULL * x) * math.exp(-PULL * x)
	end
	return at(t) / at(1)
end

-- A thing's picture in a square this wide, with no ground of its own.
function PackRoll.picture(art: Frame, t: Prize.Thing, side: number)
	Prize.picture(art, t, side * 0.8, Theme.color.gold)
	local image, car = art:FindFirstChild("Image"), art:FindFirstChild("Car")
	if car and car:IsA("GuiObject") then
		-- (The real car, drawn: a card's is wider than its square and ran into
		-- the name beside it here.)
		car.Size = CAR
		if image and image:IsA("GuiObject") then
			image.Size = CAR
		end
		return
	end
	if t.key == "car" and image and image:IsA("GuiObject") then
		image.Size = UDim2.fromScale(1.2, 1.2)
	elseif t.key == "cabin" and image and image:IsA("ImageLabel") then
		-- (A photograph: a small one with rounded corners.)
		image.ScaleType = Enum.ScaleType.Crop
		image.Size = UDim2.fromScale(1.12, 0.8)
		Make.corner(image, math.floor(side * 0.16))
	end
end

-- `w`: a name's room, `tall` the wheel's height; the frame is wider by the
-- slant over that height. `pair`: a phone's, whose page is drawn smaller:
-- the clear one stands at the head, larger, and only the next is under it.
function PackRoll.new(parent: Instance, things: { Prize.Thing }, w: number, tall: number, pair: boolean?): Roll
	local mid = math.floor(tall * (if pair then PAIR_MID else MID))
	-- The clear one's centre, and from it to its neighbour's.
	local centre = if pair then mid / 2 else tall / 2
	local step = if pair then tall / 2 else (tall - mid) / 4 + mid / 2
	local root = Make.frame(parent, "Roll")
	root.Size = UDim2.fromOffset(math.ceil(w + Make.bannerLean(tall)), tall)
	root.ClipsDescendants = true
	local side = math.floor(mid * ART)
	local textX = math.floor(side + mid * GAP)
	local longest = 1
	for _, t in things do
		longest = math.max(longest, Prize.letters(t))
	end
	local size = math.max(9, math.floor(math.min(mid * WORDS, (w - textX) / (longest * EM))))
	-- Its parts, and how see-through each is when it stands in the middle.
	type Part = { o: Instance, key: string, base: number }
	type Line = { frame: Frame, scale: UIScale, parts: { Part }, shown: number }
	local lines: { Line } = {}
	for i, t in things do
		local line = Make.frame(root, "Row_" .. t.key)
		line.AnchorPoint = Vector2.new(0, 0.5)
		line.Size = UDim2.fromOffset(w, mid)
		local scale = Make.scale(line)
		local art = Make.frame(line, "Art")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromOffset(math.floor(side / 2), math.floor(mid / 2))
		art.Size = UDim2.fromOffset(side, side)
		PackRoll.picture(art, t, side)
		local name = Make.text(line, "Name", "", Theme.type.label, if t.only then Theme.color.gold else Theme.color.text)
		name.RichText = true
		name.Text = Prize.words(t, size, true)
		name.TextSize = size
		name.TextTruncate = Enum.TextTruncate.None
		name.Position = UDim2.fromOffset(textX, 0)
		name.Size = UDim2.new(1, -textX, 1, 0)
		local parts: { Part } = {}
		local entry: Line = { frame = line, scale = scale, parts = parts, shown = 1 }
		local function take(o: Instance): (string?, number)
			local key: string? = if o:IsA("ImageLabel") or o:IsA("ViewportFrame")
				then "ImageTransparency"
				elseif o:IsA("TextLabel") then "TextTransparency"
				elseif o:IsA("UIStroke") then "Transparency"
				elseif o:IsA("Frame") and o.BackgroundTransparency < 1 then "BackgroundTransparency"
				else nil
			if key then
				local base = (o :: any)[key]
				table.insert(parts, { o = o, key = key, base = base })
				return key, base
			end
			return nil, 0
		end
		for _, o in line:GetDescendants() do
			take(o)
		end
		-- (A real car is drawn a little later, and again at another size: it goes
		-- as faint as its line. Left out, the last of it stood over the clear one.)
		line.DescendantAdded:Connect(function(o: Instance)
			local key, base = take(o)
			if key then
				(o :: any)[key] = 1 - (1 - base) * entry.shown
			end
		end)
		line.DescendantRemoving:Connect(function(o: Instance)
			for k = #parts, 1, -1 do
				if parts[k].o == o then
					table.remove(parts, k)
				end
			end
		end)
		lines[i] = entry
	end
	local n = #things
	local function draw(up: number)
		for i, line in lines do
			-- How far below the middle: -1 the one before, 1 the one after.
			local at = (i - 1 - up + n / 2) % n - n / 2
			local off = math.abs(at)
			line.frame.Visible = off < 1.6
			if off < 1.6 then
				local near = math.min(off, 1)
				-- Clear in the middle, faint beside it, gone at the edge.
				local shown = if off <= 1 then 1 - (1 - FAINT) * near else FAINT * math.clamp(1 - (off - 1) / 0.5, 0, 1)
				if pair and at < 0 then
					shown = math.clamp(1 - off / PAIR_GONE, 0, 1)
				end
				line.shown = shown
				for _, p in line.parts do
					(p.o :: any)[p.key] = 1 - (1 - p.base) * shown
				end
				line.scale.Scale = 1 - (1 - SMALL) * near
				local y = centre + at * step
				line.frame.Position = UDim2.fromOffset(Make.bannerLean(tall - y), y)
			end
		end
	end
	draw(0)
	-- Which it set off from, and how many have come by since.
	local first, reached = 0, 0
	local link: RBXScriptConnection? = nil
	local function stop()
		local l = link
		link = nil
		if l then
			l:Disconnect()
		end
	end
	root.Destroying:Connect(stop)
	return {
		root = root,
		-- On: from the thing after the last one that stood clear, so that
		-- the ones at the end are seen too where the wheel is only up for a
		-- few (the banner's packs shift).
		set = function(on: boolean)
			if link then
				first = (first + reached + 1) % n
				reached = 0
			end
			stop()
			root.Visible = on
			draw(first)
			if not on or n < 2 or Motion.calm() then
				return
			end
			local began = os.clock()
			local still = false
			link = RunService.Heartbeat:Connect(function()
				if not root:IsDescendantOf(game) then
					stop()
					return
				end
				local t = (os.clock() - began) / (STAND + MOVE)
				local k = math.clamp(((t % 1) * (STAND + MOVE) - STAND) / MOVE, 0, 1)
				-- (Drawn once as it comes to stand, then left.)
				if k > 0 or not still then
					draw(first + math.floor(t) + spring(k))
				end
				reached = math.floor(t)
				still = k == 0
			end)
		end,
	}
end

return PackRoll
