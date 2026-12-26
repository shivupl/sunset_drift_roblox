--!strict
-- MODS, LIST: one sheet as tall as what is on it. A line a part, its name and
-- what it stands at; a tap opens the line in place, one at a time, and the
-- camera goes there. Pointing at a line lights that part on the car, and a
-- tap on the car opens its line.
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Theme = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsSet = require(script.Parent:WaitForChild("ModsSet"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsList = {}

-- Drawing pixels: a line, the margin before its name, and what is under an
-- open one.
local M = { row = 44, lead = 10, foot = 10 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

type Line = { item: ModsSet.Item, frame: Frame, paint: () -> (), open: boolean }

function ModsList.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = area.panel.w
	local inner = w - 2 * S.pad
	local sections = ModsSet.sections(mods)
	local now = sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsList")
	sheet.Position = UDim2.fromOffset(area.panel.x, area.panel.y)
	sheet.ClipsDescendants = true

	local listY = S.pad + S.tabs + S.gap
	local list = Instance.new("ScrollingFrame")
	list.Name = "Lines"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	list.Position = UDim2.fromOffset(S.pad, listY)
	list.Parent = sheet

	local lines: { Line } = {}
	local stance: (() -> ())? = nil
	local contentH = 0
	local touch: ModsTouch.Touch
	local paint: () -> ()
	local open: string? = nil

	local reset, paintReset = ModsForm.reset(sheet, ctx, function()
		mods.reset(now.slots, now.def.shot)
	end)

	-- Everything in its place: the lines down the list, the sheet round them.
	local function place(still: boolean)
		local y = 0
		local function move(o: GuiObject, goal: { [string]: any })
			if still then
				for k, v in goal do
					(o :: any)[k] = v
				end
			else
				Motion.play(o, Theme.motion.panel, goal)
			end
		end
		for _, line in lines do
			local h = M.row
			local controls = line.frame:FindFirstChild("Controls")
			if line.open and controls and controls:IsA("Frame") then
				h += controls.Size.Y.Offset + M.foot
			end
			move(line.frame, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(inner, h) })
			y += h + 2
		end
		if stance then
			y = ModsForm.stanceH
		end
		contentH = y
		list.CanvasSize = UDim2.fromOffset(0, contentH)
		local foot = if now.changed() then S.gap + S.control + S.gap else S.pad
		local room = area.panel.h - listY - foot
		local listH = math.min(contentH, room)
		list.Size = UDim2.fromOffset(inner, listH)
		move(sheet, { Size = UDim2.fromOffset(w, listY + listH + foot) })
		reset.Position = UDim2.fromOffset(w - S.gap - reset.Size.X.Offset, listY + listH + S.gap)
	end

	local function toggle(id: string?)
		open = if open == id then nil else id
		for _, line in lines do
			line.open = line.item.id == open
			if line.open then
				mods.shot(line.item.entry.shot)
			end
		end
		if not open then
			mods.shot(now.def.shot)
		end
		paint()
	end

	local function fill()
		for _, c in list:GetChildren() do
			c:Destroy()
		end
		lines, stance = {}, nil
		touch.show(nil)
		if now.def.cards then
			local slider, by = ModsForm.stance(list, ctx, mods, inner)
			slider.Position = UDim2.new()
			stance = by
			return
		end
		for _, item in now.items do
			local frame = Make.frame(list, "Line_" .. item.id, C.ink, 1)
			frame.ClipsDescendants = true
			Make.corner(frame, S.inner)
			local head = ModsForm.button(frame, "Head")
			head.Size = UDim2.fromOffset(inner, M.row)
			local dot = ModsForm.dot(head)
			local name = ModsForm.text(head, "Label", item.name, true)
			name.Position = UDim2.fromOffset(M.lead, 0)
			name.Size = UDim2.new(0.62, -M.lead, 1, 0)
			ModsForm.after(dot, name, M.row)
			local lead = item.lead
			-- A part that is only there or not has its switch on the line.
			local alone = lead ~= nil and lead.switch
			local switch: ModsForm.Switch? = nil
			local word: TextLabel? = nil
			local controls: ModsForm.Controls? = nil
			if alone then
				local s = ModsForm.switch(head)
				s.root.AnchorPoint = Vector2.new(1, 0.5)
				s.root.Position = UDim2.new(1, -10, 0.5, 0)
				switch = s
			else
				local t = ModsForm.text(head, "Word", "", false, S.small)
				t.AnchorPoint = Vector2.new(1, 0)
				t.Position = UDim2.new(1, -10, 0, 0)
				t.Size = UDim2.new(0.5, 0, 1, 0)
				t.TextXAlignment = Enum.TextXAlignment.Right
				word = t
				local made = ModsForm.controls(frame, ctx, list, item, inner - 2 * 8, 1)
				made.root.Position = UDim2.fromOffset(8, M.row)
				controls = made
			end
			local line: Line
			local over = false
			local function tint()
				frame.BackgroundTransparency = if line.open then A.open elseif over then A.over else 1
			end
			line = { item = item, frame = frame, open = item.id == open, paint = function()
				dot.Visible = item.changed()
				if switch and lead then
					switch.set(lead.on())
				end
				if word then
					word.Text = item.word()
					word.TextTransparency = if line.open then 0 else A.quiet
				end
				if controls then
					controls.paint()
				end
				tint()
			end }
			table.insert(lines, line)
			ctx.tap(head, list, function()
				if alone and lead then
					lead.flip()
				else
					toggle(item.id)
				end
			end)
			Hover.watch(head, function(on: boolean)
				over = on
				touch.show(if on then item.entry.panels else nil)
				tint()
			end)
		end
	end

	local tabs, paintTabs = ModsForm.tabs(sheet, ctx, sections, inner, function(s)
		if s ~= now then
			now, open = s, nil
			fill()
			mods.shot(s.def.shot)
			paint()
		end
	end)
	tabs.Position = UDim2.fromOffset(S.pad, S.pad)

	local first = true
	paint = function()
		paintTabs(now)
		paintReset(now)
		for _, line in lines do
			line.paint()
		end
		if stance then
			stance()
		end
		place(first)
		first = false
	end

	touch = ModsTouch.new(ctx, mods, {
		takes = function()
			return true
		end,
		tap = function(panel)
			if not panel then
				return
			end
			local s, item = ModsSet.behind(sections, now, panel.id)
			if not s then
				return
			end
			if s ~= now then
				now, open = s, nil
				fill()
			end
			if not item then
				mods.shot(s.def.shot)
				paint()
			elseif item.lead and item.lead.switch then
				item.lead.flip()
			elseif open ~= item.id then
				toggle(item.id)
			end
			paint()
		end,
	})
	fill()
	paint()
	return {
		paint = paint,
		destroy = function()
			touch.destroy()
			sheet:Destroy()
		end,
	}
end

return ModsList
