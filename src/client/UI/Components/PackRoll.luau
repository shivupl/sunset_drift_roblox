--!strict
-- What a pack holds, rolling up through a few rows (the owner, 2026-12-22,
-- of three foil boxes on the banner: "the boxes ... and the button need to
-- be changed a lot to fit way more"): each thing's picture and its name,
-- large, no box round it; every thing in the pack comes by. The rows keep to
-- the slant they stand beside: each moves over as it climbs. Under Reduce
-- Motion the first ones stand.
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Prize = require(script.Parent:WaitForChild("Prize"))

local PackRoll = {}

export type Roll = { root: Frame, set: (on: boolean) -> () }

-- Seconds a row stands, and takes to move up one; a row's picture and
-- words, of its height; the gap between them.
local STAND, MOVE = 1.15, 0.38
local ART, WORDS, GAP = 1, 0.86, 0.25
-- A letter's width, of its size, over a whole name (measured in Studio:
-- 0.40 on "+1,500 CASH DAILY").
local EM = 0.42

-- `w`: a row's width; the frame is wider by the slant over its height.
function PackRoll.new(parent: Instance, things: { Prize.Thing }, w: number, row: number, rows: number): Roll
	local tall = row * rows
	local lean = Make.bannerLean(tall)
	local root = Make.frame(parent, "Roll")
	root.Size = UDim2.fromOffset(math.ceil(w + lean), tall)
	root.ClipsDescendants = true
	local side = math.floor(row * ART)
	local textX = math.floor(side * 1.15 + row * GAP)
	local longest = 1
	for _, t in things do
		longest = math.max(longest, #t.name)
	end
	local size = math.max(8, math.floor(math.min(row * WORDS, (w - textX) / (longest * EM))))
	-- A row goes out at the head and comes in at the foot fading: cut by the
	-- frame alone, half a word stood there. Its parts, and how see-through
	-- each is when the row stands.
	type Part = { o: Instance, key: string, base: number }
	type Line = { frame: Frame, parts: { Part } }
	local lines: { Line } = {}
	for i, t in things do
		local line = Make.frame(root, "Row_" .. t.key)
		line.Size = UDim2.fromOffset(w, row)
		local art = Make.frame(line, "Art")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromOffset(math.floor(side * 0.6), math.floor(row / 2))
		art.Size = UDim2.fromOffset(side, side)
		Prize.picture(art, t, side * 0.8, Theme.color.gold)
		-- (A car is drawn half as wide again as its square, over its name.)
		local image = art:FindFirstChild("Image")
		if (t.key == "car" or t.key == "cabin") and image and image:IsA("GuiObject") then
			image.Size = UDim2.fromScale(1.2, 1.2)
		end
		local name = Make.text(line, "Name", t.name, Theme.type.label, if t.only then Theme.color.gold else Theme.color.text)
		name.TextSize = size
		name.TextTruncate = Enum.TextTruncate.None
		name.Position = UDim2.fromOffset(textX, 0)
		name.Size = UDim2.new(1, -textX, 1, 0)
		local parts: { Part } = {}
		for _, o in line:GetDescendants() do
			if o:IsA("ImageLabel") then
				table.insert(parts, { o = o :: Instance, key = "ImageTransparency", base = o.ImageTransparency })
			elseif o:IsA("TextLabel") then
				table.insert(parts, { o = o :: Instance, key = "TextTransparency", base = o.TextTransparency })
			elseif o:IsA("UIStroke") then
				table.insert(parts, { o = o :: Instance, key = "Transparency", base = o.Transparency })
			end
		end
		lines[i] = { frame = line, parts = parts }
	end
	local n = #things
	local function draw(up: number)
		for i, line in lines do
			local at = (i - 1 - up) % n
			-- (The one going out at the head, not yet back at the foot.)
			if at > n - 1 then
				at -= n
			end
			line.frame.Visible = at < rows
			local shown = math.clamp(1 - 1.6 * math.max(-at, at - (rows - 1), 0), 0, 1)
			for _, p in line.parts do
				(p.o :: any)[p.key] = 1 - (1 - p.base) * shown
			end
			local y = at * row
			line.frame.Position = UDim2.fromOffset(Make.bannerLean(tall - y - row / 2), y)
		end
	end
	draw(0)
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
		-- On: from its first thing again.
		set = function(on: boolean)
			stop()
			root.Visible = on
			draw(0)
			if not on or n <= rows or Motion.calm() then
				return
			end
			local began = os.clock()
			link = RunService.Heartbeat:Connect(function()
				if not root:IsDescendantOf(game) then
					stop()
					return
				end
				local t = (os.clock() - began) / (STAND + MOVE)
				local k = math.clamp(((t % 1) * (STAND + MOVE) - STAND) / MOVE, 0, 1)
				draw(math.floor(t) + 1 - (1 - k) ^ 3)
			end)
		end,
	}
end

return PackRoll
