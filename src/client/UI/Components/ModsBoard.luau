--!strict
-- MODS, BOARD: nothing opens and nothing is hidden. A line a part: its name,
-- then pictures of what it can be, stock first, so the columns read down (as
-- it came, altered, off). One tap is one change. The small switches (black
-- bumpers, the strut bar) are together under the parts.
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

local ModsBoard = {}

-- Drawing pixels. `wide`: the sheet, where the car leaves the room (a phone
-- keeps the panel's). `label`: a part's name, before its pictures; `head`: a
-- name over what it has. A picture is `picture` high, its word `word`.
local M = { wide = 304, label = 78, labelTouch = 62, head = 26, picture = 40, word = 16, between = 8, across = 3, builds = 4 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsBoard.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = if ctx.touch then area.panel.w else M.wide
	local inner = w - 2 * S.pad
	local sections = ModsSet.sections(mods)
	local now = sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsBoard")
	sheet.Position = UDim2.fromOffset(area.panel.x + area.panel.w - w, area.panel.y)
	sheet.ClipsDescendants = true
	local listY = S.pad + S.tabs + S.pad
	local list = Instance.new("ScrollingFrame")
	list.Name = "Parts"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 0
	list.ScrollBarImageTransparency = 1
	-- (Two pixels wider each way: a picked picture's ring.)
	list.Position = UDim2.fromOffset(S.pad - 2, listY)
	list.Parent = sheet
	local reset, paintReset = ModsForm.reset(sheet, ctx, function()
		mods.reset(now.slots, now.def.shot)
	end)

	type Part = { frame: Frame, paint: () -> number }
	local parts: { Part } = {}
	local stance: (() -> ())? = nil
	local touch: ModsTouch.Touch
	local paint: () -> ()

	-- A pick's words as pictures. Its height.
	local function pictures(parent: Frame, c: ModsSet.Control, w2: number, across: number): (() -> (), number)
		local each = math.floor((w2 - S.gap * (across - 1)) / across)
		local cellH = M.picture + M.word
		local rings: { [string]: { ring: UIStroke, word: TextLabel } } = {}
		for i, o in c.options do
			local b = ModsForm.button(parent, "Option_" .. o.id)
			-- (Off is the last column, whatever comes before it.)
			local at = if i == #c.options and i < across then across else i
			b.Position = UDim2.fromOffset(((at - 1) % across) * (each + S.gap), ((at - 1) // across) * (cellH + S.gap))
			b.Size = UDim2.fromOffset(each, cellH)
			b.BackgroundTransparency = A.track
			Make.corner(b, S.inner)
			local ring = Make.stroke(b, C.ink, 2)
			ring.Enabled = false
			local art = Make.frame(b, "Picture")
			art.Size = UDim2.fromOffset(each, M.picture)
			for _, card in CarMods.cards(mods.carId, "builds") do
				if card.key == o.id then
					ModPicture.draw(art, mods.carId, card, mods.car)
				end
			end
			if c.slot then
				ModPicture.draw(art, mods.carId, { key = `{c.slot}/{o.id}`, name = o.name, shot = "full", slot = c.slot, option = o.id }, mods.car)
			end
			-- (The drawing sets a card of its own size and ground.)
			art.Size, art.Position, art.BackgroundTransparency = UDim2.fromOffset(each - 8, M.picture - 4), UDim2.fromOffset(4, 4), 1
			local word = ModsForm.text(b, "Label", o.name, true, S.small - 1)
			word.Position = UDim2.fromOffset(2, M.picture - 1)
			word.Size = UDim2.new(1, -4, 0, M.word - 2)
			word.TextXAlignment = Enum.TextXAlignment.Center
			word.TextTruncate = Enum.TextTruncate.None
			word.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = S.small - 1
			cap.MinTextSize = 9
			cap.Parent = word
			rings[o.id] = { ring = ring, word = word }
			ctx.tap(b, list, function()
				c.pick(o)
			end)
			Hover.watch(b, function(over: boolean)
				b.BackgroundTransparency = if over then A.track - 0.06 else A.track
			end)
		end
		local lines = math.ceil(#c.options / across)
		return function()
			local id = c.now()
			for key, r in rings do
				r.ring.Enabled = key == id
				r.word.TextTransparency = if key == id then 0 else A.quiet
			end
		end, lines * cellH + (lines - 1) * S.gap
	end

	local function part(item: ModsSet.Item): Part
		local frame = Make.frame(list, "Part_" .. item.id)
		local lead = item.lead
		local name = ModsForm.text(frame, "Label", item.name, true)
		local dot = ModsForm.dot(frame)
		if lead and lead.slot and not lead.switch then
			-- A part of the car: its name, its pictures beside it, and under
			-- them the side, for a word that has sides.
			local x = if ctx.touch then M.labelTouch else M.label
			local w2 = inner - x
			local cellH = M.picture + M.word
			name.Size = UDim2.fromOffset(x - 8, cellH)
			name.TextWrapped = true
			name.TextTruncate = Enum.TextTruncate.None
			name.TextSize = S.small
			-- (In the corner over the name: a name of two lines has no end.)
			dot.Position = UDim2.fromOffset(S.dot / 2, 6)
			local shelf = Make.frame(frame, "Pictures")
			shelf.Position = UDim2.fromOffset(x, 0)
			shelf.Size = UDim2.fromOffset(w2, cellH)
			local paintLead = pictures(shelf, lead, w2, M.across)
			local alone = table.clone(item)
			alone.subs = {}
			local sides = ModsForm.controls(frame, ctx, list, alone, w2, 1, true)
			sides.root.Position = UDim2.fromOffset(x, cellH + S.gap)
			local why = ModsForm.text(frame, "Why", "", false, S.small)
			why.Position = UDim2.fromOffset(x, 0)
			why.Size = UDim2.fromOffset(w2, S.control)
			why.TextTransparency = A.quiet
			return { frame = frame, paint = function(): number
				local stop = lead.stop()
				dot.Visible = lead.changed()
				why.Text = stop or ""
				shelf.Visible = stop == nil
				name.Size = UDim2.fromOffset(x - 8, if stop then S.control else cellH)
				paintLead()
				sides.paint()
				local more = sides.height()
				return if stop then S.control elseif more > 0 then cellH + S.gap + more else cellH
			end }
		end
		local function mark()
			dot.Visible = item.changed()
		end
		if lead and lead.switch then
			-- There or not: its switch beside the name.
			name.Size = UDim2.new(1, -S.switchW - 20, 0, M.head)
			ModsForm.after(dot, name, M.head)
			local switch = ModsForm.switch(frame)
			switch.root.AnchorPoint = Vector2.new(1, 0)
			switch.root.Position = UDim2.new(1, 0, 0, 1)
			local b = ModsForm.button(frame, "Turn")
			b.Position = UDim2.fromOffset(0, -M.between / 2)
			b.Size = UDim2.new(1, 0, 0, M.head + M.between)
			ctx.tap(b, list, lead.flip)
			return { frame = frame, paint = function(): number
				mark()
				switch.set(lead.on())
				return M.head
			end }
		end
		-- The builds' pictures, or the films' words, under the name.
		name.Size = UDim2.new(1, -20, 0, M.head)
		ModsForm.after(dot, name, M.head)
		local shelf = Make.frame(frame, "Pictures")
		shelf.Position = UDim2.fromOffset(0, M.head)
		local paintLead: (() -> ())? = nil
		local shelfH = 0
		if lead then
			paintLead, shelfH = pictures(shelf, lead, inner, if ctx.touch then M.across else M.builds)
		end
		shelf.Size = UDim2.fromOffset(inner, shelfH)
		local controls = ModsForm.controls(frame, ctx, list, item, inner, 1, lead ~= nil)
		controls.root.Position = UDim2.fromOffset(0, M.head + shelfH)
		return { frame = frame, paint = function(): number
			mark()
			if paintLead then
				paintLead()
			end
			controls.paint()
			return M.head + shelfH + controls.height()
		end }
	end

	-- The parts' small switches, each once (both bumpers share the black).
	local function finishes(): Part?
		local subs: { ModsSet.Control } = {}
		local seen: { [string]: boolean } = {}
		for _, item in now.items do
			for _, c in item.subs do
				if item.lead and not seen[c.id] then
					seen[c.id] = true
					table.insert(subs, c)
				end
			end
		end
		if #subs == 0 then
			return nil
		end
		local all = table.clone(now.items[1])
		all.lead = nil
		all.subs = subs
		local frame = Make.frame(list, "Finishes")
		local controls = ModsForm.controls(frame, ctx, list, all, inner, if ctx.touch then 1 else 2)
		return { frame = frame, paint = function(): number
			controls.paint()
			return controls.height()
		end }
	end

	local function fill()
		for _, c in list:GetChildren() do
			c:Destroy()
		end
		list.CanvasPosition = Vector2.zero
		parts, stance = {}, nil
		touch.show(nil)
		if now.def.cards then
			local slider, by = ModsForm.stance(list, ctx, mods, inner)
			slider.Position = UDim2.fromOffset(2, 0)
			stance = by
			return
		end
		for _, item in now.items do
			local p = part(item)
			table.insert(parts, p)
			Hover.watch(p.frame, function(over: boolean)
				touch.show(if over then item.entry.panels else nil)
			end)
		end
		local last = finishes()
		if last then
			table.insert(parts, last)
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
	local tabs, paintTabs = ModsForm.tabs(sheet, ctx, sections, inner, show)
	tabs.Position = UDim2.fromOffset(S.pad, S.pad)

	paint = function()
		paintTabs(now)
		paintReset(now)
		local y = 2 -- (A picked picture's ring.)
		for _, p in parts do
			local h = p.paint()
			p.frame.Position = UDim2.fromOffset(2, y)
			p.frame.Size = UDim2.fromOffset(inner, h)
			y += h + M.between
		end
		if stance then
			stance()
			y = ModsForm.stanceH
		end
		list.CanvasSize = UDim2.fromOffset(0, y)
		local foot = if now.changed() then S.gap + S.control + S.gap else S.pad
		local listH = math.min(y, area.panel.h - listY - foot)
		list.Size = UDim2.fromOffset(inner + 4, listH)
		sheet.Size = UDim2.fromOffset(w, listY + listH + foot)
		reset.Position = UDim2.fromOffset(w - S.gap - reset.Size.X.Offset, listY + listH + S.gap)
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
