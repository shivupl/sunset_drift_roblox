--!strict
-- MODS, BLUEPRINT (2026-12-27): the car's plan from above, its nose to the
-- left, in the panel. Every part is a shape on it: plain as it came, gold
-- where it is changed, an empty outline where it is off, so the whole car reads
-- at a glance. A tap on a place brings its parts up under the plan and the
-- camera to it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsKit = require(script.Parent:WaitForChild("ModsKit"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local Panel = require(script.Parent:WaitForChild("Panel"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsPlan = {}

local M = { pad = 8, planH = 112, wordH = 34, gap = 6, footH = 42 }

-- The plan, in shares of its box: x from the nose to the tail, y across the
-- car. `slot`: the part a shape is (its state colours it); `side`: the half of
-- a part that can go one side at a time.
type Shape = { x: number, y: number, w: number, h: number, slot: string?, side: string?, r: number? }
local SHAPES: { Shape } = {
	-- The wheels, under the rest: the stance.
	{ x = 0.15, y = 0, w = 0.13, h = 0.12, slot = "stance", r = 4 },
	{ x = 0.15, y = 0.88, w = 0.13, h = 0.12, slot = "stance", r = 4 },
	{ x = 0.73, y = 0, w = 0.13, h = 0.12, slot = "stance", r = 4 },
	{ x = 0.73, y = 0.88, w = 0.13, h = 0.12, slot = "stance", r = 4 },
	-- The nose: the bumper's two corners, the grille between them.
	{ x = 0, y = 0.1, w = 0.07, h = 0.3, slot = "front_bumper", side = "right", r = 8 },
	{ x = 0, y = 0.6, w = 0.07, h = 0.3, slot = "front_bumper", side = "left", r = 8 },
	{ x = 0.02, y = 0.42, w = 0.05, h = 0.16, slot = "grille", r = 3 },
	{ x = 0.085, y = 0.06, w = 0.25, h = 0.13, slot = "fenders", side = "right", r = 6 },
	{ x = 0.085, y = 0.81, w = 0.25, h = 0.13, slot = "fenders", side = "left", r = 6 },
	{ x = 0.085, y = 0.21, w = 0.25, h = 0.58, slot = "bonnet", r = 8 },
	-- The cabin: the windscreen, the roof, the rear glass.
	{ x = 0.35, y = 0.12, w = 0.08, h = 0.76, slot = "window_tint", r = 6 },
	{ x = 0.445, y = 0.14, w = 0.25, h = 0.72, slot = "film_roof", r = 8 },
	{ x = 0.71, y = 0.16, w = 0.07, h = 0.68, slot = "window_tint", r = 6 },
	{ x = 0.795, y = 0.1, w = 0.12, h = 0.8, slot = "film_boot", r = 8 },
	{ x = 0.93, y = 0.1, w = 0.07, h = 0.39, slot = "rear_bumper", side = "right", r = 8 },
	{ x = 0.93, y = 0.51, w = 0.07, h = 0.39, slot = "rear_bumper", side = "left", r = 8 },
}
-- The places a finger takes on it, from the nose back.
local TAPS: { { zone: string, x: number, w: number } } = {
	{ zone = "front", x = -0.02, w = 0.16 },
	{ zone = "bonnet", x = 0.14, w = 0.2 },
	{ zone = "cabin", x = 0.34, w = 0.45 },
	{ zone = "rear", x = 0.79, w = 0.23 },
}

-- What a shape shows: "off", "changed" or "stock".
local function stateOf(shape: Shape, choices: CarMods.Choices): string
	local slot = shape.slot
	local now = if slot then choices[slot] else nil
	if not now then
		return "stock"
	end
	local side = shape.side
	if side then
		-- "left corner cut", "both off"; a word with no side in it is the whole part.
		local one = string.find(now, "left", 1, true) or string.find(now, "right", 1, true)
		if one and not string.find(now, side, 1, true) then
			return "stock"
		end
	end
	return if string.find(now, "off", 1, true) or string.find(now, "cut", 1, true) or now == "removed" then "off" else "changed"
end

function ModsPlan.build(area: ModsKit.Area, ctx: Types.Ctx, mods: Types.Mods): ModsKit.Layer
	local box = area.panel
	local root = Make.frame(area.root, "ModsPlan")
	root.Size = UDim2.fromScale(1, 1)
	local panel = Panel.new(root, "Panel", { radius = Theme.radius.lg })
	panel.Position = UDim2.fromOffset(box.x, box.y)
	panel.Size = UDim2.fromOffset(box.w, box.h)
	local w = box.w - 2 * M.pad
	local zones = CarMods.zones(mods.carId)
	local open: CarMods.Zone = zones[2]
	local show: (zone: CarMods.Zone, look: boolean) -> ()

	mods.room(ModsKit.offset(area, area.left, box.x - 8), nil)

	-- The plan.
	local plan = Make.frame(panel, "Plan")
	plan.Position = UDim2.fromOffset(M.pad, M.pad)
	plan.Size = UDim2.fromOffset(w, M.planH)
	local planPaints: { (CarMods.Choices) -> () } = {}
	for i, shape in SHAPES do
		local f = Make.frame(plan, "Shape_" .. (shape.slot or tostring(i)), Theme.color.line, 0)
		f.Position = UDim2.fromScale(shape.x, shape.y)
		f.Size = UDim2.fromScale(shape.w, shape.h)
		Make.corner(f, shape.r or 4)
		local edge = Make.stroke(f, Theme.color.textDim, 1, 0.3)
		table.insert(planPaints, function(choices: CarMods.Choices)
			local st = stateOf(shape, choices)
			f.BackgroundColor3 = if st == "changed" then Theme.color.gold else Theme.color.line
			f.BackgroundTransparency = if st == "off" then 1 else 0
			edge.Color = if st == "stock" then Theme.color.textDim else Theme.color.gold
			edge.Transparency = if st == "stock" then 0.3 else 0
		end)
	end
	-- Which place is open: a light edge round it.
	local ring = Make.frame(plan, "Open")
	ring.ZIndex = 3
	Make.corner(ring, Theme.radius.sm)
	local ringEdge = Make.stroke(ring, Theme.color.text, 2, 0)
	for _, t in TAPS do
		for _, zone in zones do
			if zone.id == t.zone then
				local b = ModsMenu.button(plan, "Place_" .. zone.id)
				b.Position = UDim2.fromScale(t.x, -0.02)
				b.Size = UDim2.fromScale(t.w, 1.04)
				b.ZIndex = 4
				ctx.tap(b, nil, function()
					show(zone, true)
				end)
			end
		end
	end

	-- What is not one place on it: BUILDS, STANCE, FILM & DUST.
	type Word = { zone: CarMods.Zone, block: ModsKit.Block }
	local words: { Word } = {}
	local wordY = M.pad + M.planH + M.gap + 2
	for _, zone in zones do
		if zone.cards or zone.id == "film" then
			local each = math.floor((w - 2 * 4) / 3)
			local block = ModsKit.block(panel, ctx, "Place_" .. zone.id, ModsKit.name(zone), each, M.wordH, area.letters - 3, function()
				show(zone, true)
			end)
			block.button.Position = UDim2.fromOffset(M.pad + #words * (each + 4), wordY)
			table.insert(words, { zone = zone, block = block })
		end
	end

	-- The place open: its name and RESET at the foot, its parts between.
	local listY = wordY + M.wordH + Theme.raisedLift + M.gap
	local footY = box.h - M.pad - M.footH
	local grid = Instance.new("ScrollingFrame")
	grid.Name = "Parts"
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.AutomaticCanvasSize = Enum.AutomaticSize.Y
	grid.CanvasSize = UDim2.new()
	grid.ScrollBarThickness = 3
	grid.ScrollBarImageColor3 = Theme.color.text
	grid.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	grid.Position = UDim2.fromOffset(M.pad, listY)
	grid.Size = UDim2.fromOffset(w + 5, footY - listY - M.gap)
	grid.Parent = panel
	Make.list(grid, true, ModsMenu.gap)
	local name = Make.text(panel, "Showing", "", Theme.type.title)
	name.TextSize = area.letters + 2
	name.Position = UDim2.fromOffset(M.pad + 2, footY)
	name.Size = UDim2.fromOffset(w - 100, M.footH)
	local reset = ModsKit.block(panel, ctx, "Reset", Loc.t("action.reset", nil, "RESET"), 92, M.footH - Theme.raisedLift, area.letters, function()
		mods.reset(if open.cards == "builds" then nil elseif open.cards then { open.cards } else open.slots, open.shot)
	end)
	reset.button.Position = UDim2.fromOffset(M.pad + w - 92, footY)

	local cards: Frame? = nil
	local paintOpen: () -> () = function() end
	local function paint()
		local choices = mods.choices()
		for _, p in planPaints do
			p(choices)
		end
		for _, word in words do
			word.block.tone(word.zone == open)
			word.block.label.Text = ModsKit.name(word.zone)
		end
		local any = if open.cards == "builds" then next(choices) ~= nil else ModsKit.count(open, choices) > 0
		reset.button.Visible = any
		paintOpen()
	end

	function show(zone: CarMods.Zone, look: boolean)
		open = zone
		local old = cards
		if old then
			old:Destroy()
			cards = nil
		end
		for _, c in grid:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		grid.CanvasPosition = Vector2.zero
		grid.Visible = zone.cards == nil
		ringEdge.Enabled = false
		for _, t in TAPS do
			if t.zone == zone.id then
				ringEdge.Enabled = true
				ring.Position = UDim2.new(t.x, 1, -0.03, 0)
				ring.Size = UDim2.new(t.w, -2, 1.06, 0)
			end
		end
		name.Text = ModsKit.name(zone)
		if zone.cards then
			local f: Frame
			if zone.cards == "builds" then
				f, paintOpen = ModsMenu.builds(panel, ctx, mods, w, 2, area.letters - 2, 36)
			else
				f, paintOpen = ModsStance.new(panel, ctx, mods, w, area.letters - 5, footY - listY > 190)
			end
			f.Position = UDim2.fromOffset(M.pad, listY)
			cards = f
		else
			local rows: { CarMods.Row } = {}
			for _, slot in zone.slots do
				local row = CarMods.row(mods.carId, slot)
				if row then
					table.insert(rows, row)
				end
			end
			paintOpen = ModsMenu.rows(grid, ctx, mods, { id = zone.id, name = zone.name, shot = zone.shot, rows = rows }, w, area.letters)
		end
		if look then
			mods.shot(zone.shot)
		end
		paint()
	end
	show(open, false)

	return {
		paint = paint,
		destroy = function()
			root:Destroy()
			mods.room(nil)
		end,
	}
end

return ModsPlan
