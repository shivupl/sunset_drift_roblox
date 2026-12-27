--!strict
-- MODS, DOCK: no panel beside the car. One low sheet along the foot, and one
-- rule on it: words say where you are, pictures are what you pick. The
-- sections down its left; the section's parts along its top, each with what
-- it stands at; and under them the picked part's choices, every one a picture
-- of the car with it on, sides and all, so nothing is a second step.
-- (Until later on 2026-12-27 it was the other way round, the parts pictures
-- and their choices words; the owner: "itterate and imrpove both for complete
-- optimzal clarity".)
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

local ModsDock = {}

-- Drawing pixels: the sections' column, a part's word and state, a choice
-- (`most`: as wide as one gets), the switch at the choices' right. `lift`,
-- `near`: where the car stands over it (shares of the screen, and the garage's
-- own distance times this; the dock is more of a phone's height).
local M = { side = 88, part = 42, gap = 10, face = 90, most = 118, extra = 84, lift = 0.13, liftTouch = 0.13, near = 0.9 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsDock.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = area.right - area.deck
	local inH = M.part + M.gap + M.face
	local h = inH + 2 * S.pad
	local sections = ModsSet.sections(mods)
	local now = sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsDock")
	sheet.Position = UDim2.fromOffset(area.deck, area.foot - h)
	sheet.Size = UDim2.fromOffset(w, h)
	mods.room(((area.left + area.right) / 2 - area.room.X / 2) / area.room.X, if ctx.touch then M.liftTouch else M.lift, M.near)

	local x = S.pad + M.side + S.pad
	local inner = w - x - S.pad
	local stage = Make.frame(sheet, "Parts")
	stage.Position = UDim2.fromOffset(x, S.pad)
	stage.Size = UDim2.fromOffset(inner, inH)

	local touch: ModsTouch.Touch
	local paint: () -> ()
	local paints: { () -> () } = {}
	local picked: ModsSet.Item? = nil
	-- The part last picked in each section.
	local last: { [string]: string } = {}
	local shelf: Frame? = nil
	local shelfPaints: { () -> () } = {}

	-- A part's small switch: its name over it, at the right of the choices.
	local function extra(parent: Frame, c: ModsSet.Control)
		local b = ModsForm.button(parent, "Switch_" .. c.id)
		b.AnchorPoint = Vector2.new(1, 0)
		b.Position = UDim2.fromScale(1, 0)
		b.Size = UDim2.fromOffset(M.extra, M.face)
		local label = ModsForm.text(b, "Label", c.name, true, S.small)
		label.Position = UDim2.fromOffset(0, 6)
		label.Size = UDim2.new(1, 0, 0, 38)
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.None
		label.TextXAlignment = Enum.TextXAlignment.Center
		local switch = ModsForm.switch(b)
		switch.root.AnchorPoint = Vector2.new(0.5, 1)
		switch.root.Position = UDim2.new(0.5, 0, 1, -10)
		ctx.tap(b, nil, c.flip)
		table.insert(shelfPaints, function()
			b.Visible = c.stop() == nil
			switch.set(c.on())
		end)
	end

	local function pick(item: ModsSet.Item, go: boolean)
		picked = item
		last[now.id] = item.id
		local old = shelf
		if old then
			old:Destroy()
		end
		shelfPaints = {}
		local made = Make.frame(stage, "Choices")
		made.Position = UDim2.fromOffset(0, M.part + M.gap)
		made.Size = UDim2.fromOffset(inner, M.face)
		shelf = made
		local lead = item.lead
		if lead or item.entry.faces then
			local faces = ModsSet.faces(mods, item)
			local n = #faces
			local room = if lead and #item.subs > 0 then inner - M.extra - S.gap else inner
			local each = math.min(math.floor((room - S.gap * (n - 1)) / n), M.most)
			local pictures = Make.frame(made, "Pictures")
			pictures.Size = UDim2.fromOffset(room, M.face)
			for i, face in faces do
				local b, by = ModsForm.face(pictures, ctx, nil, mods, item.entry.picture, face, each, M.face)
				b.Position = UDim2.fromOffset((i - 1) * (each + S.gap), 0)
				table.insert(shelfPaints, by)
			end
			local why = ModsForm.text(made, "Why", "", true)
			why.Size = UDim2.fromScale(1, 1)
			table.insert(shelfPaints, function()
				local stop = if lead then lead.stop() else nil
				pictures.Visible = stop == nil
				why.Text = stop or ""
			end)
			if lead then
				for _, c in item.subs do
					extra(made, c)
				end
			end
		else
			-- (The films: a part each, in words.)
			local grid = ModsForm.controls(made, ctx, nil, item, inner, 2)
			table.insert(shelfPaints, function()
				grid.paint()
				grid.root.Position = UDim2.fromOffset(0, math.floor((M.face - grid.height()) / 2))
			end)
		end
		if go then
			mods.shot(item.entry.shot)
		end
	end

	local function fill()
		for _, c in stage:GetChildren() do
			c:Destroy()
		end
		paints, picked, shelf, shelfPaints = {}, nil, nil, {}
		touch.show(nil)
		if now.def.cards then
			local sliders, by = ModsForm.stance(stage, ctx, mods, inner, 4)
			sliders.Position = UDim2.fromOffset(0, math.floor((inH - sliders.Size.Y.Offset) / 2))
			table.insert(paints, by)
			return
		end
		-- The parts on one track, the picked one filled.
		local track = Make.frame(stage, "Track", C.ink, A.track)
		track.Size = UDim2.fromOffset(inner, M.part)
		Make.corner(track, S.inner)
		local each = inner / #now.items
		for i, item in now.items do
			local b = ModsForm.button(track, "Part_" .. item.id)
			b.Position = UDim2.fromOffset((i - 1) * each + 2, 2)
			b.Size = UDim2.fromOffset(each - 4, M.part - 4)
			Make.corner(b, S.inner - 2)
			local function line(name: string, y: number, tall: number, size: number, strong: boolean): TextLabel
				local label = ModsForm.text(b, name, "", strong, size)
				label.Position, label.Size = UDim2.fromOffset(3, y), UDim2.new(1, -6, 0, tall)
				label.TextXAlignment = Enum.TextXAlignment.Center
				label.TextTruncate = Enum.TextTruncate.None
				label.TextScaled = true
				local cap = Instance.new("UITextSizeConstraint")
				cap.MaxTextSize, cap.MinTextSize = size, 9
				cap.Parent = label
				return label
			end
			local name = line("Label", 3, 17, if ctx.touch then S.small - 1.5 else S.small, true)
			name.Text = item.name
			local state = line("State", 20, 15, if ctx.touch then S.small - 1.5 else S.small - 1, false)
			table.insert(paints, function()
				local on = picked == item
				b.BackgroundTransparency = if on then 0 else 1
				name.TextColor3 = if on then C.dark else C.ink
				state.TextColor3 = name.TextColor3
				state.Text = item.word()
			end)
			ctx.tap(b, nil, function()
				if picked ~= item then
					pick(item, true)
					paint()
				end
			end)
			Hover.watch(b, function(over: boolean)
				if picked ~= item then
					b.BackgroundTransparency = if over then A.track else 1
				end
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

	-- The sections, one over the other, and Reset under them.
	local names: { CarMods.Option } = {}
	for i, s in sections do
		names[i] = { id = s.id, name = s.name }
	end
	local tabs = ModsForm.pick(sheet, ctx, nil, names, { w = M.side, h = 35, across = 1, text = S.text - 1 }, function(o)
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
	reset.Size = UDim2.fromOffset(M.side, inH - tabs.h - S.gap)
	reset.Position = UDim2.fromOffset(S.pad, S.pad + tabs.h + S.gap)

	paint = function()
		tabs.paint(now.id)
		paintReset(now)
		for _, by in paints do
			by()
		end
		for _, by in shelfPaints do
			by()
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
