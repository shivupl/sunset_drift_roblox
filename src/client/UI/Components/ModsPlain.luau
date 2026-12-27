--!strict
-- The pages behind PANEL's pictures. The owner, 2026-12-27: "for 5 - make a
-- version where the menus beyond the images for options are completely
-- differnt and more clear fuck asthetics just as clear as possible". So there
-- is one control on them, a line that is ON or OFF, in words and in colour,
-- and nothing to open or to work out: a section is a list of such lines
-- (StreetKits/Menu). A deleted panel's word is DELETED, not ON, which under
-- "Rear bumper" would say that it is there. A line that cannot be turned says
-- why where its button was. STANCE is its sliders (ModsStance); BUILDS the same
-- lines, each with the car in that build. The sheet is as tall as its list. A
-- part's line under the pointer lights that part on the car (ModsMenu.touch).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Hover = require(Client:WaitForChild("Hover"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsPlain = {}

-- Drawing pixels: the head's buttons, a line, a group's name over its lines, a
-- line's button (`pillWide`: DELETED's); a build's line, least and most, and its
-- picture's width for its height.
local M = { pad = 8, head = 38, backW = 62, resetW = 58, line = 37, group = 26, pillW = 56, pillWide = 82, pillH = 28, bar = 3, text = 16, build = 54, buildMost = 92, picture = 1.6 }
local TONE = {
	sheet = Color3.fromHex("#121214"),
	line = Color3.fromHex("#242428"),
	over = Color3.fromHex("#34343A"),
	on = Color3.fromHex("#1E9E4A"),
	off = Color3.fromHex("#55555E"),
	ink = Color3.new(1, 1, 1),
	quiet = Color3.fromHex("#B9B9C0"),
}

local function text(parent: Instance, name: string, words: string, strong: boolean, size: number): TextLabel
	local t = ModsForm.text(parent, name, words, strong, size)
	t.TextColor3 = TONE.ink
	return t
end

local function pill(parent: Instance, w: number, onWord: string, offWord: string): (Frame, (on: boolean) -> ())
	local f = Make.frame(parent, "State", TONE.off, 0)
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Position = UDim2.new(1, -6, 0.5, 0)
	f.Size = UDim2.fromOffset(w, M.pillH)
	Make.corner(f, 6)
	local word = text(f, "Label", "", true, M.text)
	word.Size = UDim2.fromScale(1, 1)
	word.TextXAlignment = Enum.TextXAlignment.Center
	return f, function(on: boolean)
		f.BackgroundColor3 = if on then TONE.on else TONE.off
		word.Text = if on then onWord else offWord
	end
end

function ModsPlain.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local section = mods.section :: CarMods.Section
	local w, h = area.panel.w, area.panel.h
	local inner = w - 2 * M.pad
	local sheet = Make.frame(area.root, "ModsPlain", TONE.sheet, 0)
	sheet.Active = true
	sheet.Position = UDim2.fromOffset(area.panel.x, area.panel.y)
	Make.corner(sheet, 12)
	local paints: { () -> () } = {}
	local touch: ModsTouch.Touch

	-- `lights`: what it is about on the car.
	local function button(parent: Instance, name: string, tone: Color3, lights: { string }?): TextButton
		local b = ModsForm.button(parent, name)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = tone
		Make.corner(b, 8)
		Hover.watch(b, function(over: boolean)
			b.BackgroundColor3 = if over then TONE.over else tone
			if lights then
				touch.show(if over then lights else nil)
			end
		end)
		return b
	end

	-- The head: back, where this is, and all of it as it came.
	local function headButton(name: string, words: string, wide: number, onTap: () -> ()): TextButton
		local b = button(sheet, name, TONE.line)
		b.Size = UDim2.fromOffset(wide, M.head)
		local label = text(b, "Label", words, true, M.text)
		label.Size = UDim2.fromScale(1, 1)
		label.TextXAlignment = Enum.TextXAlignment.Center
		ctx.tap(b, nil, onTap)
		return b
	end
	headButton("Back", "‹ Back", M.backW, function()
		mods.open(nil)
	end).Position = UDim2.fromOffset(M.pad, M.pad)
	local title = text(sheet, "Title", ModsMenu.name(section), true, M.text + 2)
	title.Position = UDim2.fromOffset(M.pad + M.backW + 4, M.pad)
	title.Size = UDim2.fromOffset(inner - M.backW - M.resetW - 8, M.head)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextTruncate = Enum.TextTruncate.None
	title.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize = M.text + 2, 11
	cap.Parent = title
	local reset = headButton("Reset", Loc.t("garage.mods.reset", nil, "Reset"), M.resetW, function()
		mods.reset(section)
	end)
	reset.Position = UDim2.fromOffset(w - M.pad - M.resetW, M.pad)
	table.insert(paints, function()
		reset.Visible = mods.count(section) > 0
	end)

	local top = M.pad + M.head + M.pad
	local list = Instance.new("ScrollingFrame")
	list.Name = "Lines"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = M.bar
	list.ScrollBarImageColor3 = TONE.ink
	list.ScrollBarImageTransparency = 0.3
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Position = UDim2.fromOffset(M.pad, top)
	list.Parent = sheet
	local y = 0

	if section.slider then
		local paint: () -> ()
		local ends = ModsForm.ends(list, ctx, { w = inner }, function()
			paint()
		end)
		local slider, by = ModsStance.new(list, ctx, mods, inner, M.text - 1, { font = ModsForm.font.strong, ink = TONE.ink }, 1)
		slider.Position = UDim2.fromOffset(0, ends.h + M.pad)
		y = ends.h + M.pad + slider.Size.Y.Offset
		paint = function()
			ends.paint()
			by()
		end
		table.insert(paints, paint)
	end
	if section.builds then
		local n = #mods.builds
		local tall = math.clamp(math.floor((h - top - M.pad) / n) - 4, M.build, M.buildMost)
		local wide = math.min(math.floor(tall * M.picture), math.floor(inner * 0.36))
		for _, build in mods.builds do
			local b = button(list, "Build_" .. build.id, TONE.line)
			b.Position = UDim2.fromOffset(0, y)
			b.Size = UDim2.fromOffset(inner, tall)
			local art = Make.frame(b, "Picture")
			art.Position = UDim2.fromOffset(3, 3)
			art.Size = UDim2.fromOffset(wide, tall - 6)
			ModPicture.build(art, mods.carId, build, mods.car)
			local name = text(b, "Label", build.name, true, M.text)
			name.Position = UDim2.fromOffset(wide + 8, 0)
			name.Size = UDim2.fromOffset(inner - wide - M.pillW - 18, tall)
			name.TextTruncate = Enum.TextTruncate.None
			-- (Scaled: a long word on a phone gets smaller, not cut in two.)
			name.TextWrapped, name.TextScaled = true, true
			local most = Instance.new("UITextSizeConstraint")
			most.MaxTextSize, most.MinTextSize = M.text, 11
			most.Parent = name
			local _, set = pill(b, M.pillW, "ON", "OFF")
			table.insert(paints, function()
				set(mods.wears(build))
			end)
			ctx.tap(b, list, function()
				mods.wear(build)
			end)
			y += tall + 4
		end
	end
	local deletes = section.id == "deletes"
	local pillW = if deletes then M.pillWide else M.pillW
	for g, group in section.groups do
		local named = ModsMenu.group(group)
		if named then
			y += if g > 1 then M.pad else 0
			local head = text(list, "Group_" .. group.id, named, true, M.text)
			head.Position = UDim2.fromOffset(2, y)
			head.Size = UDim2.fromOffset(inner - 4, M.group)
			y += M.group
		end
		for _, item in group.items do
			local b = button(list, "Line_" .. item.id, TONE.line, item.panels)
			b.Position = UDim2.fromOffset(0, y)
			b.Size = UDim2.fromOffset(inner, M.line)
			local name = text(b, "Label", item.name, true, M.text)
			name.Position = UDim2.fromOffset(10, 0)
			name.Size = UDim2.new(1, -pillW - 20, 1, 0)
			local state, set = pill(b, pillW, if deletes then "DELETED" else "ON", if deletes then "ON CAR" else "OFF")
			local why = text(b, "Why", "", false, M.text - 2)
			why.TextColor3 = TONE.quiet
			why.TextXAlignment = Enum.TextXAlignment.Right
			why.Size = UDim2.new(1, -10, 1, 0)
			table.insert(paints, function()
				local choices = mods.choices()
				local to, stop = CarMods.flipped(mods.carId, item, choices)
				set(CarMods.reads(item, choices))
				state.Visible = to ~= nil
				why.Text = stop or ""
				name.TextColor3 = if to then TONE.ink else TONE.quiet
			end)
			ctx.tap(b, list, function()
				mods.flip(item)
			end)
			y += M.line + 2
		end
	end
	list.CanvasSize = UDim2.fromOffset(0, y)
	local listH = math.min(y, h - top - M.pad)
	list.Size = UDim2.fromOffset(inner + M.pad - 1, listH)
	sheet.Size = UDim2.fromOffset(w, top + listH + M.pad)

	local function paint()
		for _, by in paints do
			by()
		end
	end
	-- The line of a panel tapped on the car, into sight.
	local function seek(id: string)
		local line = list:FindFirstChild("Line_" .. id)
		if line and line:IsA("GuiObject") then
			list.CanvasPosition = Vector2.new(0, line.Position.Y.Offset - M.group)
		end
	end
	touch = ModsMenu.touch(ctx, mods, function(item)
		seek(item.id)
	end)
	local sought = ModsMenu.sought
	ModsMenu.sought = nil
	if sought then
		seek(sought)
	end
	paint()
	return {
		paint = paint,
		destroy = function()
			touch.destroy()
			sheet:Destroy()
		end,
	}
end

return ModsPlain
