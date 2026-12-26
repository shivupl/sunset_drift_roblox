--!strict
-- The controls of MODS' clean looks (ModsList, ModsBoard, ModsDock, ModsCar).
-- The owner, 2026-12-27: "for the menu ui layout and everything please use a
-- lot more design principles and no need to follow the rest of the UI so
-- closely. make sure its just presented as cleanly as possible". So these have
-- a style of their own, and few rules, kept everywhere:
--   * cream is the current choice, and nothing else is cream-filled;
--   * orange is "changed from stock", a dot by the name, and nothing else is;
--   * one dark sheet, no boxes in boxes: space groups things, not outlines;
--   * one upright face, sentence case, two sizes;
--   * a choice is one track with a thumb that slides to what is picked.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsSet = require(script.Parent:WaitForChild("ModsSet"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsForm = {}

-- What a look is given: where it may draw (Screens/Garage), and what it gives
-- back. In the garage's drawing pixels: `left` to `right`, `top` to `foot` is
-- the car's room with the items' panel gone; `deck` where a line along the
-- foot may start, past BACK and REV; `panel` where the panel stood.
export type Area = {
	root: Frame,
	room: Vector2,
	left: number,
	right: number,
	top: number,
	foot: number,
	deck: number,
	panel: { x: number, y: number, w: number, h: number },
}
export type Layer = { paint: () -> (), destroy: () -> () }

local BODY = "rbxasset://fonts/families/BuilderSans.json"
ModsForm.color = {
	sheet = Color3.fromHex("#16111D"),
	ink = Theme.color.text,
	dark = Color3.fromHex("#16111D"), -- words on cream
	changed = Color3.fromHex("#FF8A4C"),
}
ModsForm.font = {
	strong = Font.new(BODY, Enum.FontWeight.Bold),
	plain = Font.new(BODY, Enum.FontWeight.Medium),
}
-- How see-through: the sheet, a track, a row under the pointer, a row that is
-- open, words that are not the point.
ModsForm.alpha = { sheet = 0.06, track = 0.9, over = 0.94, open = 0.93, quiet = 0.38 }
-- Drawing pixels. `text` is names, `small` is words in a track.
ModsForm.size = { pad = 12, gap = 6, corner = 16, inner = 10, text = 17, small = 15, control = 36, tabs = 40, dot = 7, switchW = 42, switchH = 24, label = 76 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsForm.text(parent: Instance, name: string, text: string, strong: boolean?, size: number?): TextLabel
	return Make.text(parent, name, text, { font = if strong then ModsForm.font.strong else ModsForm.font.plain, size = size or S.text }, C.ink)
end

function ModsForm.button(parent: Instance, name: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundColor3 = C.ink
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Parent = parent
	return b
end

function ModsForm.sheet(parent: Instance, name: string): Frame
	local f = Make.frame(parent, name, C.sheet, A.sheet)
	-- (Takes the pointer: nothing under it on the car answers.)
	f.Active = true
	Make.corner(f, S.corner)
	return f
end

function ModsForm.dot(parent: Instance): Frame
	local d = Make.frame(parent, "Changed", C.changed, 0)
	d.AnchorPoint = Vector2.new(0.5, 0.5)
	d.Size = UDim2.fromOffset(S.dot, S.dot)
	d.Visible = false
	Make.corner(d, Theme.radius.pill)
	return d
end

-- The dot just past the end of a name. TextBounds is in the screen's pixels
-- and the page is drawn scaled, so it is put back by the name's own height
-- (`tall`, drawing pixels).
function ModsForm.after(dot: Frame, name: TextLabel, tall: number)
	local function place()
		local k = math.max(name.AbsoluteSize.Y / tall, 0.01)
		dot.Position = UDim2.fromOffset(name.Position.X.Offset + name.TextBounds.X / k + 10, name.Position.Y.Offset + tall / 2)
	end
	place()
	name:GetPropertyChangedSignal("TextBounds"):Connect(place)
	name:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
end

-- Words on one track, `across` to a line, the thumb under the picked one.
-- `dots`: a mark by a word (a section with something changed).
export type Pick = { root: Frame, h: number, paint: (picked: string?, dots: { [string]: boolean }?) -> () }
export type PickSize = { w: number, h: number?, across: number?, text: number? }
function ModsForm.pick(parent: Instance, ctx: Types.Ctx, scroll: ScrollingFrame?, options: { CarMods.Option }, size: PickSize, onPick: (CarMods.Option) -> ()): Pick
	local lineH = size.h or S.control
	local across = size.across or #options
	local lines = math.ceil(#options / across)
	local root = Make.frame(parent, "Pick", C.ink, A.track)
	root.Size = UDim2.fromOffset(size.w, lineH * lines)
	Make.corner(root, S.inner)
	local inset = 3
	local each = (size.w - 2 * inset) / across
	local tall = (lineH * lines - 2 * inset) / lines
	local thumb = Make.frame(root, "Thumb", C.ink, 0)
	thumb.Size = UDim2.fromOffset(each, tall)
	thumb.Visible = false
	Make.corner(thumb, S.inner - inset + 1)
	local labels: { TextLabel } = {}
	local marks: { Frame } = {}
	local function at(i: number): UDim2
		return UDim2.fromOffset(inset + ((i - 1) % across) * each, inset + ((i - 1) // across) * tall)
	end
	local shown: number? = nil
	for i, o in options do
		local b = ModsForm.button(root, "Option_" .. o.id)
		b.Position = at(i)
		b.Size = UDim2.fromOffset(each, tall)
		b.ZIndex = 2
		local label = ModsForm.text(b, "Label", o.name, true, size.text or S.small)
		label.Size = UDim2.new(1, -6, 1, 0)
		label.Position = UDim2.fromOffset(3, 0)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextTruncate = Enum.TextTruncate.None
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = size.text or S.small
		cap.MinTextSize = 10
		cap.Parent = label
		labels[i] = label
		local mark = ModsForm.dot(b)
		mark.Position = UDim2.new(1, -9, 0, 9)
		marks[i] = mark
		ctx.tap(b, scroll, function()
			onPick(o)
		end)
		Hover.watch(b, function(over: boolean)
			if shown ~= i then
				label.TextTransparency = if over then 0 else A.quiet
			end
		end)
	end
	return {
		root = root,
		h = lineH * lines,
		paint = function(picked: string?, dots: { [string]: boolean }?)
			local to: number? = nil
			for i, o in options do
				local on = o.id == picked
				if on then
					to = i
				end
				labels[i].TextColor3 = if on then C.dark else C.ink
				labels[i].TextTransparency = if on then 0 else A.quiet
				marks[i].Visible = dots ~= nil and dots[o.id] == true
			end
			if to and shown and to ~= shown then
				Motion.play(thumb, Theme.motion.panel, { Position = at(to) })
			elseif to and not shown then
				thumb.Position = at(to)
			end
			thumb.Visible = to ~= nil
			shown = to
		end,
	}
end

export type Switch = { root: Frame, set: (on: boolean) -> () }
function ModsForm.switch(parent: Instance): Switch
	local w, h, inset = S.switchW, S.switchH, 3
	local root = Make.frame(parent, "Switch", C.ink, 0.8)
	root.Size = UDim2.fromOffset(w, h)
	Make.corner(root, Theme.radius.pill)
	local side = h - 2 * inset
	local knob = Make.frame(root, "Knob", C.ink, 0)
	knob.Size = UDim2.fromOffset(side, side)
	Make.corner(knob, Theme.radius.pill)
	local now: boolean? = nil
	return {
		root = root,
		set = function(on: boolean)
			if on == now then
				return
			end
			local to = { Position = UDim2.fromOffset(if on then w - inset - side else inset, inset) }
			if now == nil then
				knob.Position = to.Position
			else
				Motion.play(knob, Theme.motion.panel, to)
			end
			now = on
			root.BackgroundTransparency = if on then 0 else 0.8
			knob.BackgroundColor3 = if on then C.dark else C.ink
		end,
	}
end

-- An item's own choices, laid out in `cols` columns: its words, the side
-- under them, and the small ones that apply. Told how tall it stands. `bare`:
-- the words are drawn elsewhere (BOARD's pictures), so only what is under them.
export type Controls = { root: Frame, paint: () -> (), height: () -> number }
function ModsForm.controls(parent: Instance, ctx: Types.Ctx, scroll: ScrollingFrame?, item: ModsSet.Item, w: number, cols: number, bare: boolean?): Controls
	local root = Make.frame(parent, "Controls")
	local gap = if cols > 1 then S.pad else S.gap
	local cellW = math.floor((w - gap * (cols - 1)) / cols)
	-- Each cell: its frame, whether it shows now, and whether it takes a line.
	type Cell = { frame: Frame, h: number, wide: boolean, paint: () -> boolean }
	local cells: { Cell } = {}
	local function add(c: ModsSet.Control, named: boolean, hidden: boolean?)
		if c.switch then
			local b = ModsForm.button(root, "Switch_" .. c.id)
			b.Size = UDim2.fromOffset(cellW, S.control)
			local label = ModsForm.text(b, "Label", c.name, false, S.small)
			label.Size = UDim2.new(1, -S.switchW - 8, 1, 0)
			local switch = ModsForm.switch(b)
			switch.root.AnchorPoint = Vector2.new(1, 0.5)
			switch.root.Position = UDim2.fromScale(1, 0.5)
			ctx.tap(b, scroll, c.flip)
			table.insert(cells, { frame = b :: any, h = S.control, wide = false, paint = function()
				switch.set(c.on())
				return c.stop() == nil
			end })
			return
		end
		if not hidden then
			local many = #c.options > 4
			local cellWide = if many then w else cellW
			local frame = Make.frame(root, "Pick_" .. c.id)
			local lead = if named then S.label else 0
			if named then
				local label = ModsForm.text(frame, "Label", c.name, false, S.small)
				label.Size = UDim2.new(0, lead, 1, 0)
			end
			local pick = ModsForm.pick(frame, ctx, scroll, c.options, { w = cellWide - lead, across = if not many then nil elseif cols > 1 then 4 else 2 }, c.pick)
			pick.root.Position = UDim2.fromOffset(lead, 0)
			frame.Size = UDim2.fromOffset(cellWide, pick.h)
			table.insert(cells, { frame = frame, h = pick.h, wide = many, paint = function()
				pick.paint(c.now())
				return c.stop() == nil
			end })
		end
		-- Its sides, for each word that has them.
		for _, o in c.options do
			local more = o.more
			if more then
				local under = Make.frame(root, "Sides_" .. o.id)
				under.Size = UDim2.fromOffset(cellW, S.control)
				local sides: { CarMods.Option } = {}
				for i, m in more do
					local copy = table.clone(m)
					copy.name = ModsSet.say(m.name)
					sides[i] = copy
				end
				local line = ModsForm.pick(under, ctx, scroll, sides, { w = cellW }, c.pick)
				table.insert(cells, { frame = under, h = S.control, wide = false, paint = function()
					line.paint(c.side())
					return c.now() == o.id and c.stop() == nil
				end })
			end
		end
	end
	if item.lead then
		add(item.lead, false, bare)
	end
	for _, c in item.subs do
		add(c, true)
	end
	-- (Nothing to choose: why.)
	local why = ModsForm.text(root, "Why", "", false, S.small)
	why.Size = UDim2.fromOffset(w, S.control)
	why.TextTransparency = A.quiet
	local tall = 0
	local function paint()
		local x, y, lineH = 0, 0, 0
		local any = false
		for _, cell in cells do
			local on = cell.paint()
			cell.frame.Visible = on
			if on then
				any = true
				if x > 0 and (cell.wide or x >= cols) then
					x, y, lineH = 0, y + lineH + S.gap, 0
				end
				cell.frame.Position = UDim2.fromOffset(x * (cellW + gap), y)
				lineH = math.max(lineH, cell.h)
				x = if cell.wide then cols else x + 1
			end
		end
		local stop = if item.lead then item.lead.stop() else nil
		why.Text = stop or ""
		why.Visible = not any and not bare
		tall = if any then y + lineH elseif bare then 0 else S.control
		root.Size = UDim2.fromOffset(w, tall)
	end
	paint()
	return {
		root = root,
		paint = paint,
		height = function()
			return tall
		end,
	}
end

-- The stance's slider in this style.
function ModsForm.stance(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, w: number): (Frame, () -> ())
	return ModsStance.new(parent, ctx, mods, w, 13, false, { font = ModsForm.font.strong, ink = C.ink, quiet = A.quiet, say = ModsSet.say })
end
ModsForm.stanceH = ModsStance.height

-- The three sections' words. `paint` with the one showing.
function ModsForm.tabs(parent: Instance, ctx: Types.Ctx, sections: { ModsSet.Section }, w: number, onPick: (ModsSet.Section) -> ()): (Frame, (ModsSet.Section) -> ())
	local options: { CarMods.Option } = {}
	for i, s in sections do
		options[i] = { id = s.id, name = s.name }
	end
	local pick = ModsForm.pick(parent, ctx, nil, options, { w = w, h = S.tabs, text = S.text }, function(o)
		for _, s in sections do
			if s.id == o.id then
				onPick(s)
			end
		end
	end)
	pick.root.Name = "Sections"
	return pick.root, function(now: ModsSet.Section)
		local dots: { [string]: boolean } = {}
		for _, s in sections do
			dots[s.id] = s.changed()
		end
		pick.paint(now.id, dots)
	end
end

-- "Reset", words alone, there while the section has something to reset.
-- `ground`: on a piece of sheet of its own, where it stands over the car.
function ModsForm.reset(parent: Instance, ctx: Types.Ctx, onTap: () -> (), ground: boolean?): (TextButton, (ModsSet.Section) -> ())
	local b = ModsForm.button(parent, "Reset")
	b.Size = UDim2.fromOffset(64, S.control)
	Make.corner(b, S.inner)
	local label = ModsForm.text(b, "Label", Loc.t("garage.mods.reset", nil, "Reset"), true, S.small)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	ctx.tap(b, nil, onTap)
	local function tint(over: boolean)
		if ground then
			b.BackgroundColor3 = if over then C.sheet:Lerp(C.ink, 0.12) else C.sheet
			b.BackgroundTransparency = A.sheet
		else
			b.BackgroundTransparency = if over then A.track else 1
		end
	end
	tint(false)
	Hover.watch(b, tint)
	return b, function(now: ModsSet.Section)
		b.Visible = now.changed()
	end
end

return ModsForm
