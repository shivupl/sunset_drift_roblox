--!strict
-- MODS, BOARD: nothing opens and nothing is hidden. A line a part: its name,
-- then pictures of the car with each choice on, stock first and off last, so
-- the columns read down. One tap is one change. Under a picked word with more
-- to it (Cut: left, right, both) is a line for that; painting parts black is
-- one line for all of them, at the foot.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CarMods = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarMods"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsSet = require(script.Parent:WaitForChild("ModsSet"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsBoard = {}

-- Drawing pixels. `wide`: the sheet, where the car leaves the room (a phone
-- keeps the panel's). `label`: a part's name, before its choices; `head`: a
-- name over what it has; `row`: a line of words or a switch; `bar`: the mark
-- that there is more under the sheet's foot; `reset`: Reset, beside the tabs.
local M = { wide = 336, label = 80, labelTouch = 60, pad = 10, tabs = 38, head = 30, picture = 54, row = 33, between = 6, across = 3, bar = 3, reset = 62, resetTouch = 48 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsBoard.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = if ctx.touch then area.panel.w else M.wide
	local inner = w - 2 * M.pad
	local labelW = if ctx.touch then M.labelTouch else M.label
	local restW = inner - labelW
	local cellW = math.floor((restW - S.gap * (M.across - 1)) / M.across)
	local sections = ModsSet.sections(mods)
	local now = sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsBoard")
	sheet.Position = UDim2.fromOffset(area.panel.x + area.panel.w - w, area.panel.y)
	sheet.ClipsDescendants = true
	local listY = M.pad + M.tabs + M.pad - 2
	local list = Instance.new("ScrollingFrame")
	list.Name = "Parts"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = M.bar
	list.ScrollBarImageColor3 = C.ink
	list.ScrollBarImageTransparency = 0.3
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	-- (Two pixels wider each way: a picked picture's ring. The bar is in the
	-- sheet's margin.)
	list.Position = UDim2.fromOffset(M.pad - 2, listY)
	list.Parent = sheet

	-- `paint` says how tall the line stands (0: not there now).
	type Line = { frame: Frame, paint: () -> number }
	local lines: { Line } = {}
	local stance: { paint: () -> (), h: number }? = nil
	local touch: ModsTouch.Touch
	local paint: () -> ()

	local function named(frame: Frame, text: string, tall: number): TextLabel
		local name = ModsForm.text(frame, "Label", text, true, S.small)
		name.Size = UDim2.fromOffset(labelW - 6, tall)
		name.TextWrapped = true
		name.TextTruncate = Enum.TextTruncate.None
		return name
	end

	-- A part of the car: its name, and its choices as pictures beside it.
	local function part(item: ModsSet.Item, lead: ModsSet.Control): Line
		local frame = Make.frame(list, "Part_" .. item.id)
		local name = named(frame, item.name, M.picture)
		local shelf = Make.frame(frame, "Pictures")
		shelf.Position = UDim2.fromOffset(labelW, 0)
		shelf.Size = UDim2.fromOffset(restW, M.picture)
		local paints: { () -> () } = {}
		local n = #lead.options
		-- (Two choices share the line: a gap in the middle reads as missing.)
		local each = if n < M.across then math.floor((restW - S.gap * (n - 1)) / n) else cellW
		for i, o in lead.options do
			local face: ModsSet.Face = {
				id = o.id, name = o.name, card = nil, picture = nil, left = false,
				wear = CarMods.alone(lead.slot :: string, o.id),
				on = function()
					return lead.now() == o.id
				end,
				pick = function()
					lead.pick(o)
				end,
			}
			local b, by = ModsForm.face(shelf, ctx, list, mods, item.entry.picture, face, each, M.picture)
			b.Position = UDim2.fromOffset((i - 1) * (each + S.gap), 0)
			table.insert(paints, by)
		end
		-- Under them: the sides, and what shows with a choice (the strut bar).
		local under = table.clone(item)
		under.subs = {}
		for _, sub in item.subs do
			if not sub.black then
				table.insert(under.subs, sub)
			end
		end
		local more = ModsForm.controls(frame, ctx, list, under, restW, 1, true)
		more.root.Position = UDim2.fromOffset(labelW, M.picture + S.gap)
		local why = ModsForm.text(frame, "Why", "", false, S.small)
		why.Position = UDim2.fromOffset(labelW, 0)
		why.Size = UDim2.fromOffset(restW, M.row)
		return { frame = frame, paint = function(): number
			local stop = lead.stop()
			shelf.Visible = stop == nil
			why.Text = stop or ""
			name.Size = UDim2.fromOffset(labelW - 6, if stop then M.row else M.picture)
			for _, by in paints do
				by()
			end
			more.paint()
			local tall = more.height()
			return if stop then M.row elseif tall > 0 then M.picture + S.gap + tall else M.picture
		end }
	end

	-- The ready-made builds: the name over pictures of the whole car, and the car
	-- as it came as a word beside the name (six pictures are two full rows).
	local function builds(item: ModsSet.Item): Line
		local frame = Make.frame(list, "Part_" .. item.id)
		local name = ModsForm.text(frame, "Label", item.name, true, S.small)
		name.Size = UDim2.fromOffset(inner, M.head - 3)
		local each = math.floor((inner - S.gap * (M.across - 1)) / M.across)
		local paints: { () -> () } = {}
		local faces = ModsSet.faces(mods, item)
		local plain = table.remove(faces, 1)
		if plain then
			local b = ModsForm.button(frame, "Option_stock")
			b.Position = UDim2.fromOffset(2 * (each + S.gap), 0)
			b.Size = UDim2.fromOffset(each, M.head - 3)
			Make.corner(b, S.inner)
			local word = ModsForm.text(b, "Label", "All stock", true, S.small)
			word.Size = UDim2.fromScale(1, 1)
			word.TextXAlignment = Enum.TextXAlignment.Center
			ctx.tap(b, list, plain.pick)
			table.insert(paints, function()
				local on = plain.on()
				b.BackgroundTransparency = if on then 0 else A.track
				word.TextColor3 = if on then C.dark else C.ink
			end)
		end
		for i, face in faces do
			local b, by = ModsForm.face(frame, ctx, list, mods, nil, face, each, M.picture)
			b.Position = UDim2.fromOffset(((i - 1) % M.across) * (each + S.gap), M.head + ((i - 1) // M.across) * (M.picture + S.gap))
			table.insert(paints, by)
		end
		local tall = M.head + math.ceil(#faces / M.across) * (M.picture + S.gap) - S.gap
		return { frame = frame, paint = function(): number
			for _, by in paints do
				by()
			end
			return tall
		end }
	end

	-- What this car alone has: a picture each, on or off by itself.
	local function specials(item: ModsSet.Item): Line
		local frame = Make.frame(list, "Part_" .. item.id)
		local name = ModsForm.text(frame, "Label", item.name, true, S.small)
		name.Size = UDim2.fromOffset(inner, M.head - 3)
		local each = math.floor((inner - S.gap) / 2)
		local tallest = M.picture + 14
		local paints: { () -> () } = {}
		local faces = ModsSet.faces(mods, item)
		for i, face in faces do
			local b, by = ModsForm.face(frame, ctx, list, mods, nil, face, each, tallest)
			b.Position = UDim2.fromOffset(((i - 1) % 2) * (each + S.gap), M.head + ((i - 1) // 2) * (tallest + S.gap))
			table.insert(paints, by)
		end
		local tall = M.head + math.ceil(#faces / 2) * (tallest + S.gap) - S.gap
		return { frame = frame, paint = function(): number
			for _, by in paints do
				by()
			end
			return tall
		end }
	end

	-- A thing with words for choices, or that is there or not.
	local function small(c: ModsSet.Control, id: string, name: string): Line
		local frame = Make.frame(list, "Part_" .. id)
		if c.switch then
			local b = ModsForm.button(frame, "Turn")
			b.Size = UDim2.new(1, 0, 1, 0)
			local label = ModsForm.text(b, "Label", name, true, S.small)
			label.Size = UDim2.new(1, -S.switchW - 8, 1, 0)
			local why = ModsForm.text(b, "Why", "", false, S.small)
			why.Size = UDim2.fromScale(1, 1)
			why.TextXAlignment = Enum.TextXAlignment.Right
			local switch = ModsForm.switch(b)
			switch.root.AnchorPoint = Vector2.new(1, 0.5)
			switch.root.Position = UDim2.fromScale(1, 0.5)
			ctx.tap(b, list, c.flip)
			return { frame = frame, paint = function(): number
				local stop = c.stop()
				switch.root.Visible = stop == nil
				why.Text = stop or ""
				switch.set(c.on())
				return M.row
			end }
		end
		named(frame, name, M.row).Size = UDim2.fromOffset(M.label, M.row)
		local pick = ModsForm.pick(frame, ctx, list, c.options, { w = inner - M.label, h = M.row }, c.pick)
		pick.root.Position = UDim2.fromOffset(M.label, 0)
		local why = ModsForm.text(frame, "Why", "", false, S.small)
		why.Position = UDim2.fromOffset(M.label, 0)
		why.Size = UDim2.fromOffset(inner - M.label, M.row)
		why.TextXAlignment = Enum.TextXAlignment.Right
		return { frame = frame, paint = function(): number
			local stop = c.stop()
			pick.root.Visible = stop == nil
			why.Text = stop or ""
			pick.paint(c.now())
			return M.row
		end }
	end

	-- What can be painted black, on one line: each on or off by itself.
	local function black(): Line?
		local found: { ModsSet.Control } = {}
		local seen: { [string]: boolean } = {}
		for _, item in now.items do
			for _, c in item.subs do
				if c.black and not seen[c.id] then
					seen[c.id] = true
					table.insert(found, c)
				end
			end
		end
		if #found == 0 then
			return nil
		end
		local frame = Make.frame(list, "Black")
		named(frame, "Paint black", M.row)
		local each = math.floor((restW - S.gap * (#found - 1)) / #found)
		local paints: { () -> () } = {}
		for i, c in found do
			local b = ModsForm.button(frame, "Turn_" .. c.id)
			b.Position = UDim2.fromOffset(labelW + (i - 1) * (each + S.gap), 0)
			b.Size = UDim2.fromOffset(each, M.row)
			Make.corner(b, S.inner)
			local word = ModsForm.text(b, "Label", c.black or c.name, true, S.small)
			word.Size = UDim2.fromScale(1, 1)
			word.TextXAlignment = Enum.TextXAlignment.Center
			ctx.tap(b, list, function()
				if not c.stop() then
					c.flip()
				end
			end)
			table.insert(paints, function()
				local on, stop = c.on(), c.stop() ~= nil
				b.BackgroundTransparency = if on then 0 else A.track
				word.TextColor3 = if on then C.dark else C.ink
				word.TextTransparency = if stop then A.stopped else 0
			end)
		end
		return { frame = frame, paint = function(): number
			for _, by in paints do
				by()
			end
			return M.row
		end }
	end

	local function fill()
		for _, c in list:GetChildren() do
			c:Destroy()
		end
		list.CanvasPosition = Vector2.zero
		lines, stance = {}, nil
		touch.show(nil)
		if now.def.cards then
			local sliders, by = ModsForm.stance(list, ctx, mods, inner, if ctx.touch then 1 else 2)
			sliders.Position = UDim2.fromOffset(2, 2)
			stance = { paint = by, h = sliders.Size.Y.Offset }
		end
		for _, item in now.items do
			local lead = item.lead
			local made: { Line } = {}
			if item.entry.cards then
				table.insert(made, builds(item))
			elseif item.entry.faces then
				table.insert(made, specials(item))
			elseif lead and lead.switch then
				table.insert(made, small(lead, item.id, item.name))
			elseif lead then
				table.insert(made, part(item, lead))
			else
				for _, c in item.subs do
					table.insert(made, small(c, c.id, c.name))
				end
			end
			for _, line in made do
				table.insert(lines, line)
				Hover.watch(line.frame, function(over: boolean)
					touch.show(if over then item.entry.panels else nil)
				end)
			end
		end
		local last = black()
		if last then
			table.insert(lines, last)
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
	local resetW = if ctx.touch then M.resetTouch else M.reset
	local tabs, paintTabs = ModsForm.tabs(sheet, ctx, sections, inner - resetW - S.gap, if ctx.touch then S.small - 1 else S.text, show)
	tabs.Position = UDim2.fromOffset(M.pad, M.pad)
	local reset, paintReset = ModsForm.reset(sheet, ctx, function()
		mods.reset(now.slots, now.def.shot)
	end)
	reset.Position = UDim2.fromOffset(w - M.pad - resetW, M.pad)
	reset.Size = UDim2.fromOffset(resetW, tabs.Size.Y.Offset)

	paint = function()
		paintTabs(now)
		paintReset(now)
		local y = 2 -- (A picked picture's ring.)
		if stance then
			stance.paint()
			y += stance.h + M.between
		end
		for _, line in lines do
			local h = line.paint()
			line.frame.Visible = h > 0
			if h > 0 then
				line.frame.Position = UDim2.fromOffset(2, y)
				line.frame.Size = UDim2.fromOffset(inner, h)
				y += h + M.between
			end
		end
		y = y - M.between + 2
		list.CanvasSize = UDim2.fromOffset(0, y)
		local listH = math.min(y, area.panel.h - listY - M.pad)
		list.Size = UDim2.fromOffset(inner + 2 + M.pad - 2, listH)
		sheet.Size = UDim2.fromOffset(w, listY + listH + M.pad)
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
				-- The part's line at the top of the board, the camera on it.
				local at = if item then list:FindFirstChild("Part_" .. item.id) else nil
				if item and at and at:IsA("Frame") then
					list.CanvasPosition = Vector2.new(0, at.Position.Y.Offset)
					mods.shot(item.entry.shot)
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
		end,
	}
end

return ModsBoard
