--!strict
-- The pages behind PANEL's pictures. The owner, 2026-12-27: "for 5 - make a
-- version where the menus beyond the images for options are completely
-- differnt and more clear fuck asthetics just as clear as possible". So there
-- is one control on them, a line that is ON or OFF, in words and in colour,
-- and nothing to open or to work out: what a family has is a list of such
-- lines (CarKits/Kamri07Menu `lines`). A line that cannot be turned says why
-- where its button was. BUILDS is a list of pictured names, one of them ON;
-- STANCE is the slider the owner asked for. The sheet is as tall as its list.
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
local ModsSet = require(script.Parent:WaitForChild("ModsSet"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsPlain = {}

-- Drawing pixels: the head's buttons, a line, the space between two groups, a
-- line's button, how far a line that belongs to the one over it stands in, a
-- build's line and its picture.
local M = { pad = 8, head = 38, backW = 62, resetW = 58, line = 37, group = 8, pillW = 56, pillH = 28, inset = 14, build = 50, pictureW = 86, bar = 3, text = 16 }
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

local function pill(parent: Instance): (Frame, (on: boolean) -> ())
	local f = Make.frame(parent, "State", TONE.off, 0)
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Position = UDim2.new(1, -6, 0.5, 0)
	f.Size = UDim2.fromOffset(M.pillW, M.pillH)
	Make.corner(f, 6)
	local word = text(f, "Label", "", true, M.text)
	word.Size = UDim2.fromScale(1, 1)
	word.TextXAlignment = Enum.TextXAlignment.Center
	return f, function(on: boolean)
		f.BackgroundColor3 = if on then TONE.on else TONE.off
		word.Text = if on then "ON" else "OFF"
	end
end

function ModsPlain.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local family = mods.family :: CarMods.Family
	local w, h = area.panel.w, area.panel.h
	local inner = w - 2 * M.pad
	local sheet = Make.frame(area.root, "ModsPlain", TONE.sheet, 0)
	sheet.Active = true
	sheet.Position = UDim2.fromOffset(area.panel.x, area.panel.y)
	Make.corner(sheet, 12)
	local paints: { () -> () } = {}

	local function button(parent: Instance, name: string, tone: Color3): TextButton
		local b = ModsForm.button(parent, name)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = tone
		Make.corner(b, 8)
		Hover.watch(b, function(over: boolean)
			b.BackgroundColor3 = if over then TONE.over else tone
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
	local title = text(sheet, "Title", ModsSet.say(ModsMenu.name(family)), true, M.text + 2)
	title.Position = UDim2.fromOffset(M.pad + M.backW + 4, M.pad)
	title.Size = UDim2.fromOffset(inner - M.backW - M.resetW - 8, M.head)
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.TextTruncate = Enum.TextTruncate.None
	title.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.MinTextSize = M.text + 2, 11
	cap.Parent = title
	local slots: { string } = if family.cards then { family.cards } else {}
	for _, row in family.rows do
		table.insert(slots, row.slot)
	end
	local reset = headButton("Reset", Loc.t("garage.mods.reset", nil, "Reset"), M.resetW, function()
		mods.reset(slots, family.shot)
	end)
	reset.Position = UDim2.fromOffset(w - M.pad - M.resetW, M.pad)
	-- (BUILDS has Stock on its list.)
	table.insert(paints, function()
		reset.Visible = family.cards ~= "builds" and mods.count(family) > 0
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

	if family.slider then
		local slider, by = ModsStance.new(list, ctx, mods, inner, 14, { font = ModsForm.font.strong, ink = TONE.ink, quiet = 0.35, say = ModsSet.say })
		y = slider.Size.Y.Offset
		table.insert(paints, by)
	elseif family.cards then
		for _, card in CarMods.cards(mods.carId, family.cards) do
			local b = button(list, "Build_" .. card.key, TONE.line)
			b.Position = UDim2.fromOffset(0, y)
			b.Size = UDim2.fromOffset(inner, M.build)
			local art = Make.frame(b, "Picture")
			art.Size, art.Position = UDim2.fromOffset(M.pictureW - 6, M.build - 6), UDim2.fromOffset(3, 3)
			ModPicture.build(art, mods.carId, card, mods.car)
			local name = text(b, "Label", ModsSet.say(card.name), true, M.text)
			name.Position = UDim2.fromOffset(M.pictureW, 0)
			name.Size = UDim2.fromOffset(inner - M.pictureW - M.pillW - 10, M.build)
			name.TextWrapped = true
			name.TextTruncate = Enum.TextTruncate.None
			local state, set = pill(b)
			set(true)
			-- (One of them is on: the others need no word.)
			table.insert(paints, function()
				state.Visible = mods.isOn(card)
			end)
			ctx.tap(b, list, function()
				mods.wear(card)
			end)
			y += M.build + 4
		end
	else
		for g, group in CarMods.lines(mods.carId, family.id) do
			if g > 1 then
				y += M.group
			end
			for _, line in group do
				local b = button(list, `Line_{line.slot}_{line.name}`, TONE.line)
				b.Position = UDim2.fromOffset(0, y)
				b.Size = UDim2.fromOffset(inner, M.line)
				local name = text(b, "Label", line.name, not line.sub, M.text)
				local x = if line.sub then M.inset + 10 else 10
				name.Position = UDim2.fromOffset(x, 0)
				name.Size = UDim2.new(1, -x - M.pillW - 10, 1, 0)
				local state, set = pill(b)
				local why = text(b, "Why", "", false, M.text - 2)
				why.TextColor3 = TONE.quiet
				why.TextXAlignment = Enum.TextXAlignment.Right
				why.Position = UDim2.fromOffset(0, 0)
				why.Size = UDim2.new(1, -10, 1, 0)
				table.insert(paints, function()
					local choices = mods.choices()
					local to, stop = CarMods.flipped(mods.carId, line, choices)
					set(CarMods.reads(line, choices))
					state.Visible = to ~= nil
					why.Text = if stop then ModsSet.say(stop) else ""
					name.TextColor3 = if to then TONE.ink else TONE.quiet
				end)
				ctx.tap(b, list, function()
					local to = CarMods.flipped(mods.carId, line, mods.choices())
					local row = CarMods.row(mods.carId, line.slot)
					if to and row then
						mods.set(row, to, line.shot)
					end
				end)
				y += M.line + 2
			end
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
	paint()
	return {
		paint = paint,
		destroy = function()
			sheet:Destroy()
		end,
	}
end

return ModsPlain
