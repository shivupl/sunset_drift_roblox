--!strict
-- The controls of MODS' clean looks (ModsBoard, ModsDock).
-- The owner, 2026-12-27: "for the menu ui layout and everything please use a
-- lot more design principles and no need to follow the rest of the UI so
-- closely. make sure its just presented as cleanly as possible". So these have
-- a style of their own, and few rules, kept everywhere:
--   * cream is the current choice, and nothing else is cream-filled;
--   * words that can be tapped are never faint: what is not picked is only not
--     filled ("improve both for complete optimal clarity", the same day, when
--     an orange dot for "changed" also went: nothing said what it meant);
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
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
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
}
ModsForm.font = {
	strong = Font.new(BODY, Enum.FontWeight.Bold),
	plain = Font.new(BODY, Enum.FontWeight.Medium),
}
-- How see-through: the sheet, a track, words that are not picked, words that cannot be.
ModsForm.alpha = { sheet = 0.03, track = 0.88, quiet = 0.12, stopped = 0.6 }
-- Drawing pixels. `text` is names, `small` is words in a track.
ModsForm.size = { pad = 12, gap = 6, corner = 16, inner = 10, text = 17, small = 15, control = 36, tabs = 40, word = 20 }
local C, A, S = ModsForm.color, ModsForm.alpha, ModsForm.size

function ModsForm.text(parent: Instance, name: string, text: string, strong: boolean?, size: number?): TextLabel
	return Make.text(parent, name, text, { font = if strong then ModsForm.font.strong else ModsForm.font.plain, size = size or S.text }, C.ink)
end

-- As large as `size`, smaller (over two lines too, with TextWrapped) down to
-- `least` where its room is short. A UITextSizeConstraint is in the screen's
-- pixels whatever UIScale it is under (measured 2026-12-27: 15 at 0.86 and at
-- 1.15), so the garage's scale goes into it, or a big window has small words in
-- big boxes. Under 1 (a phone) it stays out: the words keep their size there.
function ModsForm.fit(t: TextLabel, size: number, least: number)
	local k = 1
	local at: Instance? = t.Parent
	while at do
		local scale = at:FindFirstChildOfClass("UIScale")
		k *= if scale then scale.Scale else 1
		at = at.Parent
	end
	t.TextTruncate = Enum.TextTruncate.None
	t.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize = math.floor(size * math.max(k, 1) + 0.5), least
	cap.Parent = t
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

-- Words on one track, `across` to a line, the thumb under the picked one.
export type Option = { id: string, name: string }
export type Pick = { root: Frame, h: number, paint: (picked: string?) -> () }
export type PickSize = { w: number, h: number?, across: number?, text: number? }
function ModsForm.pick(parent: Instance, ctx: Types.Ctx, scroll: ScrollingFrame?, options: { Option }, size: PickSize, onPick: (Option) -> ()): Pick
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
		ModsForm.fit(label, size.text or S.small, 10)
		labels[i] = label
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
		paint = function(picked: string?)
			local to: number? = nil
			for i, o in options do
				local on = o.id == picked
				if on then
					to = i
				end
				labels[i].TextColor3 = if on then C.dark else C.ink
				labels[i].TextTransparency = if on then 0 else A.quiet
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

-- A thing that is on or off, as a picture of the car with it on (a deleted
-- panel's: with it gone), its name on a plate along the foot: on, the plate and
-- the edge are cream. One that cannot be turned now says why over its picture.
function ModsForm.face(parent: Instance, ctx: Types.Ctx, scroll: ScrollingFrame?, mods: Types.Mods, item: CarMods.Item, w: number, h: number): (TextButton, () -> ())
	-- (Two words on a narrow tile: over two lines.)
	local wordH = if w < 90 then S.word + 12 else S.word
	local b = ModsForm.button(parent, "Item_" .. item.id)
	b.Size = UDim2.fromOffset(w, h)
	b.BackgroundTransparency = A.track
	Make.corner(b, S.inner)
	local ring = Make.stroke(b, C.ink, 2)
	ring.Enabled = false
	local art = Make.frame(b, "Picture")
	art.Size, art.Position = UDim2.fromOffset(w - 6, h - wordH - 5), UDim2.fromOffset(3, 3)
	ModPicture.item(art, mods.carId, item, mods.car)
	local veil = Make.frame(b, "Veil", C.sheet, 0.25)
	veil.Size, veil.Position, veil.ZIndex = art.Size, art.Position, 3
	Make.corner(veil, S.inner - 3)
	local why = ModsForm.text(veil, "Why", "", true, S.small - 2)
	why.Position, why.Size, why.ZIndex = UDim2.fromOffset(3, 0), UDim2.new(1, -6, 1, 0), 3
	why.TextXAlignment = Enum.TextXAlignment.Center
	why.TextTruncate = Enum.TextTruncate.None
	why.TextWrapped = true
	local plate = Make.frame(b, "Name", C.ink, 1)
	plate.Position = UDim2.fromOffset(2, h - wordH - 1)
	plate.Size = UDim2.fromOffset(w - 4, wordH - 1)
	Make.corner(plate, S.inner - 3)
	local word = ModsForm.text(plate, "Label", item.name, true, S.small)
	word.Position, word.Size = UDim2.fromOffset(2, 0), UDim2.new(1, -4, 1, 0)
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.TextWrapped = true
	ModsForm.fit(word, S.small, 9)
	ctx.tap(b, scroll, function()
		mods.flip(item)
	end)
	Hover.watch(b, function(over: boolean)
		b.BackgroundTransparency = if over then A.track - 0.1 else A.track
	end)
	return b, function()
		local choices = mods.choices()
		local _, stop = CarMods.flipped(mods.carId, item, choices)
		local on = stop == nil and CarMods.reads(item, choices)
		ring.Enabled = on
		plate.BackgroundTransparency = if on then 0 else 1
		word.TextColor3 = if on then C.dark else C.ink
		veil.Visible = stop ~= nil
		why.Text = stop or ""
	end
end

-- The end of the car the stance's sliders are for: Both, Front, Rear.
function ModsForm.ends(parent: Instance, ctx: Types.Ctx, size: PickSize, changed: () -> ()): Pick
	local pick = ModsForm.pick(parent, ctx, nil, ModsStance.ends, size, function(o)
		ModsStance.at = o.id
		changed()
	end)
	pick.root.Name = "Ends"
	return {
		root = pick.root,
		h = pick.h,
		paint = function()
			pick.paint(ModsStance.at)
		end,
	}
end

-- The stance's sliders in this style, in `cols` columns.
function ModsForm.stance(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, w: number, cols: number): (Frame, () -> ())
	return ModsStance.new(parent, ctx, mods, w, S.small, { font = ModsForm.font.strong, ink = C.ink }, cols)
end

-- The sections' words. `paint` with the one showing.
function ModsForm.tabs(parent: Instance, ctx: Types.Ctx, sections: { CarMods.Section }, size: PickSize, onPick: (CarMods.Section) -> ()): (Frame, (CarMods.Section) -> ())
	local options: { Option } = {}
	for i, s in sections do
		options[i] = { id = s.id, name = ModsMenu.name(s) }
	end
	local pick = ModsForm.pick(parent, ctx, nil, options, size, function(o)
		for _, s in sections do
			if s.id == o.id then
				onPick(s)
			end
		end
	end)
	pick.root.Name = "Sections"
	return pick.root, function(now: CarMods.Section)
		pick.paint(now.id)
	end
end

-- "Reset", faint while the section has nothing to reset: it never comes or
-- goes, so nothing moves for it.
function ModsForm.reset(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, onTap: () -> ()): (TextButton, (CarMods.Section) -> ())
	local b = ModsForm.button(parent, "Reset")
	b.Size = UDim2.fromOffset(64, S.control)
	Make.corner(b, S.inner)
	local label = ModsForm.text(b, "Label", Loc.t("garage.mods.reset", nil, "Reset"), true, S.small)
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	local live = false
	ctx.tap(b, nil, function()
		if live then
			onTap()
		end
	end)
	b.BackgroundTransparency = A.track
	Hover.watch(b, function(over: boolean)
		b.BackgroundTransparency = if over and live then A.track - 0.1 else A.track
	end)
	return b, function(now: CarMods.Section)
		live = mods.count(now) > 0
		label.TextTransparency = if live then 0 else A.stopped
	end
end

return ModsForm
