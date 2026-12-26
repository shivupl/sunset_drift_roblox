--!strict
-- MODS, DOCK: no panel beside the car. One low sheet along the foot, read
-- left to right: the section, its parts as pictures, and under them the
-- picked part's choices. A part is always picked, so there is no way in or
-- out, and the car has the rest of the screen.
local UI = script.Parent.Parent
local Client = UI.Parent
local CarMods = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("CarMods"))
local Make = require(UI:WaitForChild("Make"))
local Hover = require(Client:WaitForChild("Hover"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsSet = require(script.Parent:WaitForChild("ModsSet"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsDock = {}

-- Drawing pixels: the sections' column, a part's picture and its name, the two
-- lines of choices. `lift`, `near`: where the car stands over it (shares of the
-- screen, and the garage's own distance times this; the dock is more of a
-- phone's height).
local M = { side = 92, picture = 46, name = 24, lift = 0.1, liftTouch = 0.13, near = 0.9 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsDock.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = area.right - area.deck
	local tileH = M.picture + M.name
	local choicesH = 2 * S.control + S.gap
	local h = S.pad + tileH + S.pad + choicesH + S.pad
	local sections = ModsSet.sections(mods)
	local now = sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsDock")
	sheet.Position = UDim2.fromOffset(area.deck, area.foot - h)
	sheet.Size = UDim2.fromOffset(w, h)
	mods.room(((area.left + area.right) / 2 - area.room.X / 2) / area.room.X, if ctx.touch then M.liftTouch else M.lift, M.near)

	local x = S.pad + M.side + S.pad
	local inner = w - x - S.pad
	local stage = Make.frame(sheet, "Stage")
	stage.Position = UDim2.fromOffset(x, S.pad)
	stage.Size = UDim2.fromOffset(inner, h - 2 * S.pad)

	local touch: ModsTouch.Touch
	local paint: () -> ()
	local paints: { () -> () } = {}
	local picked: ModsSet.Item? = nil
	-- The part last picked in each section.
	local last: { [string]: string } = {}
	local choices: ModsForm.Controls? = nil

	local function pick(item: ModsSet.Item, go: boolean)
		picked = item
		last[now.id] = item.id
		local old = choices
		if old then
			old.root:Destroy()
		end
		local lead = item.lead
		local alone = lead ~= nil and lead.switch
		-- (A lone switch is named; the others' words speak for themselves.)
		local made = ModsForm.controls(stage, ctx, nil, item, if alone then math.min(inner, 240) else inner, if alone then 1 else 2)
		made.root.Position = UDim2.fromOffset(0, tileH + S.pad)
		choices = made
		if go then
			mods.shot(item.entry.shot)
		end
	end

	local function fill()
		for _, c in stage:GetChildren() do
			c:Destroy()
		end
		paints, picked, choices = {}, nil, nil
		touch.show(nil)
		if now.def.cards then
			local slider, by = ModsForm.stance(stage, ctx, mods, inner)
			slider.Position = UDim2.fromOffset(0, math.floor((h - 2 * S.pad - ModsForm.stanceH) / 2))
			table.insert(paints, by)
			return
		end
		local n = #now.items
		local each = math.min(math.floor((inner - S.gap * (n - 1)) / n), 116)
		for i, item in now.items do
			local b = ModsForm.button(stage, "Part_" .. item.id)
			b.Position = UDim2.fromOffset((i - 1) * (each + S.gap), 0)
			b.Size = UDim2.fromOffset(each, tileH)
			b.BackgroundTransparency = A.track
			b.ClipsDescendants = true
			Make.corner(b, S.inner)
			local art = Make.frame(b, "Picture")
			art.Size = UDim2.fromOffset(each, M.picture)
			local family: CarMods.Family = { id = item.id, name = item.name, shot = item.entry.shot, rows = {}, picture = item.entry.picture }
			ModPicture.family(art, mods.carId, family, mods.car)
			local plate = Make.frame(b, "Name", C.ink, 1)
			-- (Inside the tile's round corners.)
			plate.Position = UDim2.fromOffset(3, M.picture + 1)
			plate.Size = UDim2.fromOffset(each - 6, M.name - 4)
			Make.corner(plate, S.inner - 3)
			local label = ModsForm.text(plate, "Label", item.name, true, S.small - 1)
			label.Size = UDim2.new(1, -6, 1, 0)
			label.Position = UDim2.fromOffset(3, 0)
			label.TextXAlignment = Enum.TextXAlignment.Center
			label.TextTruncate = Enum.TextTruncate.None
			label.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = S.small - 1
			cap.MinTextSize = 9
			cap.Parent = label
			local dot = ModsForm.dot(b)
			dot.Position = UDim2.new(1, -10, 0, 10)
			dot.ZIndex = 3
			table.insert(paints, function()
				local on = picked == item
				plate.BackgroundTransparency = if on then 0 else 1
				label.TextColor3 = if on then C.dark else C.ink
				label.TextTransparency = if on then 0 else A.quiet
				dot.Visible = item.changed()
			end)
			ctx.tap(b, nil, function()
				if picked ~= item then
					pick(item, true)
					paint()
				end
			end)
			Hover.watch(b, function(over: boolean)
				b.BackgroundTransparency = if over then A.track - 0.06 else A.track
				touch.show(if over then item.entry.panels else nil)
			end)
		end
		for _, item in now.items do
			if item.id == (last[now.id] or now.items[1].id) then
				pick(item, false)
			end
		end
	end

	local function show(s: ModsSet.Section)
		if s ~= now then
			now = s
			fill()
			mods.shot(s.def.shot)
			paint()
		end
	end

	-- The sections, one over the other.
	local names: { CarMods.Option } = {}
	for i, s in sections do
		names[i] = { id = s.id, name = s.name }
	end
	local tabs = ModsForm.pick(sheet, ctx, nil, names, { w = M.side, h = S.control + 2, across = 1, text = S.text - 1 }, function(o)
		for _, s in sections do
			if s.id == o.id then
				show(s)
			end
		end
	end)
	tabs.root.Name = "Sections"
	tabs.root.Position = UDim2.fromOffset(S.pad, S.pad)
	local reset, paintReset = ModsForm.reset(sheet, ctx, function()
		mods.reset(now.slots, now.def.shot)
	end)
	reset.Size = UDim2.fromOffset(M.side, h - 2 * S.pad - tabs.h - S.gap)
	reset.Position = UDim2.fromOffset(S.pad, S.pad + tabs.h + S.gap)

	paint = function()
		local dots: { [string]: boolean } = {}
		for _, s in sections do
			dots[s.id] = s.changed()
		end
		tabs.paint(now.id, dots)
		paintReset(now)
		for _, p in paints do
			p()
		end
		local c = choices
		if c then
			c.paint()
		end
	end

	touch = ModsTouch.new(ctx, mods, {
		takes = function()
			return true
		end,
		tap = function(panel)
			local s, item = nil :: ModsSet.Section?, nil :: ModsSet.Item?
			if panel then
				s, item = ModsSet.behind(sections, now, panel.id)
			end
			if s then
				show(s)
				if item and picked ~= item then
					pick(item, true)
					paint()
				end
			end
		end,
	})
	fill()
	paint()
	return {
		paint = paint,
		destroy = function()
			touch.destroy()
			sheet:Destroy()
			mods.room(nil)
		end,
	}
end

return ModsDock
