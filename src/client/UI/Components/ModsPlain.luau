--!strict
-- The garage's MODS page: one narrow sheet by the screen's right edge, its menu
-- and the pages behind it. The owner chose it of three on 2026-12-27 ("looks good
-- now just finalize to panel 3/3"; BOARD and DOCK, the other two, are in
-- 99aa47e). It came from "for 5 - make a version where the
-- menus beyond the images for options are completely differnt and more clear
-- fuck asthetics just as clear as possible"; then "it is clear definately but
-- see if you can improve it even more and potnetially reduce the width overall
-- of the right side menu". So: menu and pages are the same sheet in the same
-- place (the menu was the garage's own panel, in other letters and colours),
-- `M.wide` across where the items' panel is 246, and no taller than what is on
-- it; the car's room is that much wider and the car stands in its middle.
--   menu    how many mods are on, and Reset (all of them); RANDOMIZE as a big
--           button, the four sections as squares under it ("instead of a builds
--           button, make a randomize button with like a randomize icon ... and
--           some image in the background": the car itself, dimmed)
--   a page  its name, which goes back, and Reset (its own); a list of lines
--           (StreetKits/Menu), each ON or OFF by one tap
-- A line that is on is green from end to end and says so; one that is off has
-- only its word (it had a grey button: twelve of them on DAMAGE said nothing
-- and took a fifth of the width). A deleted panel's word is DELETED, not ON,
-- which beside "Rear bumper" would say that it is there. A line that cannot be
-- turned says why in that place. On a PC a page's lines close up until all of
-- them are in sight; a finger's keep their height, and the list scrolls.
-- STANCE is its sliders (ModsStance). A part's line under the pointer lights
-- that part on the car (ModsMenu.touch); the menu's tiles do not.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Menu = require(Shared:WaitForChild("StreetKits"):WaitForChild("Menu"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(Client:WaitForChild("Hover"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local ShuffleIcon = require(script.Parent:WaitForChild("ShuffleIcon"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsPlain = {}

-- Where it may draw (Screens/Garage), and what it gives back. In the garage's
-- drawing pixels: `left`: where the car's room starts; `panel`: where the
-- items' panel stands on the other pages.
export type Area = { root: Frame, room: Vector2, left: number, panel: { x: number, y: number, w: number, h: number } }
export type Layer = { paint: () -> (), destroy: () -> () }

-- Drawing pixels. `wide`: the sheet (188 is the least where "Front bumper" and
-- DELETED stand on a line whole); `side`: from the car's room to it. A line's
-- height at most, and at least on a PC (`least`); a group's name over its
-- lines. `plate`: the name under a picture, which runs `under` it; RANDOMIZE at most and at least, and
-- its icon's height.
local M = {
	wide = 188, side = 8, pad = 8, gap = 6, corner = 14, inner = 8,
	head = 34, reset = 54, line = 37, least = 24, between = 2, group = 22, bar = 3,
	plate = 24, under = 10, big = 116, bigLeast = 64, icon = 36, badge = 18,
	text = 15, word = 13, title = 17, tiny = 9, why = 84,
}
-- The garage's dusk, darker; green is what is on, and nothing else is.
local TONE = {
	sheet = ModsForm.color.sheet,
	dim = 0.45, -- the dusk over RANDOMIZE's picture, so its icon stands out
	line = Color3.fromHex("#2A2335"),
	over = Color3.fromHex("#3B3249"),
	on = Color3.fromHex("#1E9E4A"),
	onOver = Color3.fromHex("#25B257"),
	ink = Color3.new(1, 1, 1),
	quiet = Color3.fromHex("#BDB5C8"),
}

-- (Smaller, or over two lines, but never cut.)
local function text(parent: Instance, name: string, words: string, size: number): TextLabel
	local t = ModsForm.text(parent, name, words, size)
	t.TextColor3 = TONE.ink
	t.TextWrapped = true
	ModsForm.fit(t, size, M.tiny)
	return t
end

function ModsPlain.build(area: Area, ctx: Types.Ctx, mods: Types.Mods): Layer
	local section = mods.section
	local w, most = M.wide, area.panel.h
	local inner = w - 2 * M.pad
	local x = area.panel.x + area.panel.w - w
	local sheet = Make.frame(area.root, "ModsPlain", TONE.sheet, ModsForm.alpha.sheet)
	sheet.Active = true
	sheet.Position = UDim2.fromOffset(x, area.panel.y)
	Make.corner(sheet, M.corner)
	-- The car in the middle of the room this leaves it.
	mods.room(((area.left + x - M.side) / 2 - area.room.X / 2) / area.room.X)
	local paints: { () -> () } = {}
	local touch: ModsTouch.Touch

	-- `lights`: what it is about on the car. Painted with whether it is on.
	local function button(parent: Instance, name: string, lights: { string }?, strip: Frame?): (TextButton, (on: boolean) -> ())
		local b = ModsForm.button(parent, name)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = TONE.line
		Make.corner(b, M.inner)
		local on, over = false, false
		local function tint()
			b.BackgroundColor3 = if on then (if over then TONE.onOver else TONE.on) else (if over then TONE.over else TONE.line)
			if strip then
				strip.BackgroundColor3 = b.BackgroundColor3
			end
		end
		Hover.watch(b, function(is: boolean)
			over = is
			tint()
			if lights then
				touch.show(if is then lights else nil)
			end
		end)
		return b, function(is: boolean)
			on = is
			tint()
		end
	end

	-- A picture over its name, and what stands at the name's end.
	local function card(parent: Instance, name: string, words: string, cw: number, ch: number, under: number, draw: (picture: Frame) -> ()): (TextButton, (on: boolean) -> (), TextLabel)
		-- (A close-up runs `under` the name, whose ground covers its lower
		-- corners: they are rounded, as its upper ones. A whole car stands over it.)
		local strip = Make.frame(parent, "Strip", TONE.line, 0)
		local b, set = button(parent, name, nil, strip)
		b.Size = UDim2.fromOffset(cw, ch)
		b.ClipsDescendants = true
		local art = Make.frame(b, "Picture")
		art.Size = UDim2.fromOffset(cw, ch - M.plate + under)
		draw(art)
		strip.Position = UDim2.fromOffset(0, ch - M.plate)
		strip.Size = UDim2.fromOffset(cw, under)
		strip.ZIndex = 2
		strip.Parent = b
		local label = text(b, "Label", words, M.text)
		label.Position = UDim2.fromOffset(8, ch - M.plate)
		label.Size = UDim2.fromOffset(cw - 16, M.plate)
		label.ZIndex = 3
		return b, set, label
	end
	local function press(b: GuiObject): (boolean) -> ()
		local scale = Make.scale(b)
		return function(down: boolean)
			Motion.press(scale, down)
		end
	end

	-- The head: where this is (on a page, the way back too), and all of it off.
	local resetW = M.reset
	local title: TextLabel
	if section then
		local b = button(sheet, "Back")
		b.Position = UDim2.fromOffset(M.pad, M.pad)
		b.Size = UDim2.fromOffset(inner - resetW - M.gap, M.head)
		local mark = text(b, "Mark", "‹", M.title + 7)
		mark.Position = UDim2.fromOffset(9, -2)
		mark.Size = UDim2.fromOffset(12, M.head)
		title = text(b, "Title", ModsMenu.name(section), M.title)
		title.Position = UDim2.fromOffset(25, 0)
		title.Size = UDim2.new(1, -31, 1, 0)
		ctx.tap(b, nil, function()
			mods.open(nil)
		end)
	else
		title = text(sheet, "Title", "", M.title)
		title.Position = UDim2.fromOffset(M.pad + 4, M.pad)
		title.Size = UDim2.fromOffset(inner - resetW - M.gap - 4, M.head)
	end
	local reset = button(sheet, "Reset")
	reset.Position = UDim2.fromOffset(w - M.pad - resetW, M.pad)
	reset.Size = UDim2.fromOffset(resetW, M.head)
	local resetWord = text(reset, "Label", Loc.t("garage.mods.reset", nil, "Reset"), M.text)
	resetWord.Position = UDim2.fromOffset(3, 0)
	resetWord.Size = UDim2.new(1, -6, 1, 0)
	resetWord.TextXAlignment = Enum.TextXAlignment.Center
	ctx.tap(reset, nil, function()
		if section then
			mods.reset(section)
		else
			ctx.act.action()
		end
	end)
	table.insert(paints, function()
		if section then
			reset.Visible = mods.count(section) > 0
		else
			local foot = ctx.foot()
			title.Text = foot.name
			reset.Visible = foot.action == "clear"
		end
	end)

	local top = M.pad + M.head + M.gap
	local room = most - top - M.pad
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

	-- The menu: all of it in sight, the squares lower where the room is short.
	if not section then
		local side = math.floor((inner - M.gap) / 2)
		local rows = math.ceil(#mods.sections / 2)
		local tall = math.min(side, math.floor((room - M.bigLeast - rows * M.gap) / rows))
		local big = math.clamp(room - rows * (tall + M.gap), M.bigLeast, M.big)
		local dice, _, word = card(list, "Randomize", Loc.t("garage.mods.random", nil, "Randomize"), inner, big, 0, function(picture)
			ModPicture.whole(picture, mods.carId, Menu.random.face, mods.car)
		end)
		word.TextXAlignment = Enum.TextXAlignment.Center
		local dim = Make.frame(dice, "Dim", TONE.sheet, TONE.dim)
		dim.Size = UDim2.fromOffset(inner, big - M.plate)
		dim.ZIndex = 2
		Make.corner(dim, M.inner)
		local icon = ShuffleIcon.new(dice, math.min(M.icon, big - M.plate - 8))
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromOffset(inner / 2, (big - M.plate) / 2)
		icon.ImageColor3 = TONE.ink
		icon.ZIndex = 3
		ctx.tap(dice, list, mods.random, press(dice))
		y = big + M.gap
		for i, s in mods.sections do
			local b, _, label = card(list, "Section_" .. s.id, ModsMenu.name(s), side, tall, M.under, function(picture)
				ModPicture.section(picture, mods.carId, s, mods.car)
			end)
			b.Position = UDim2.fromOffset(((i - 1) % 2) * (side + M.gap), y + ((i - 1) // 2) * (tall + M.gap))
			-- How many of its things are on.
			local badge = Make.frame(b, "Count", TONE.on, 0)
			badge.AnchorPoint = Vector2.new(1, 0.5)
			badge.Position = UDim2.fromOffset(side - 4, tall - M.plate / 2)
			badge.Size = UDim2.fromOffset(M.badge, M.badge)
			badge.ZIndex = 3
			Make.corner(badge, 6)
			local count = text(badge, "Amount", "", M.word)
			count.TextXAlignment = Enum.TextXAlignment.Center
			count.Size = UDim2.fromScale(1, 1)
			count.ZIndex = 3
			table.insert(paints, function()
				local n = mods.count(s)
				badge.Visible = n > 0
				count.Text = tostring(n)
				label.Size = UDim2.fromOffset(side - 12 - (if n > 0 then M.badge else 0), M.plate)
			end)
			ctx.tap(b, list, function()
				mods.open(s.id)
			end, press(b))
		end
		y += rows * (tall + M.gap) - M.gap
	elseif section.slider then
		local paint: () -> ()
		local ends = ModsForm.ends(list, ctx, inner, function()
			paint()
		end)
		local slider, by = ModsStance.new(list, ctx, mods, inner, M.text, { font = ModsForm.font, ink = TONE.ink })
		slider.Position = UDim2.fromOffset(0, ends.h + M.pad)
		y = ends.h + M.pad + slider.Size.Y.Offset
		paint = function()
			ends.paint()
			by()
		end
		table.insert(paints, paint)
	end

	-- The lines.
	local groups: { CarMods.Group } = if section then section.groups else {}
	local deletes = section ~= nil and section.id == "deletes"
	local count, over = 0, 0
	for g, group in groups do
		count += #group.items
		over += (if ModsMenu.group(group) then M.group else 0) + (if g > 1 then M.gap else 0)
	end
	local lineH = M.line
	if count > 0 and not ctx.touch then
		lineH = math.clamp(math.floor((room - over) / count) - M.between, M.least, M.line)
	end
	local stateW = if deletes then 50 else 28
	for g, group in groups do
		local named = ModsMenu.group(group)
		if g > 1 then
			y += M.gap
		end
		if named then
			local head = text(list, "Group_" .. group.id, named, M.text)
			head.Position = UDim2.fromOffset(4, y)
			head.Size = UDim2.fromOffset(inner - 8, M.group)
			y += M.group
		end
		for _, item in group.items do
			local b, set = button(list, "Line_" .. item.id, item.panels)
			b.Position = UDim2.fromOffset(0, y)
			b.Size = UDim2.fromOffset(inner, lineH)
			local name = text(b, "Label", item.name, M.text)
			name.Position = UDim2.fromOffset(9, 0)
			local state = text(b, "State", "", M.word)
			state.TextXAlignment = Enum.TextXAlignment.Right
			state.AnchorPoint = Vector2.new(1, 0)
			state.Position = UDim2.new(1, -8, 0, 0)
			table.insert(paints, function()
				local choices = mods.choices()
				local to, stop = CarMods.flipped(mods.carId, item, choices)
				local on = to ~= nil and CarMods.reads(item, choices)
				local wide = if to then stateW else M.why
				set(on)
				name.Size = UDim2.new(1, -wide - 21, 1, 0)
				name.TextColor3 = if to then TONE.ink else TONE.quiet
				state.Size = UDim2.new(0, wide, 1, 0)
				state.TextColor3 = if on then TONE.ink else TONE.quiet
				state.Text = if not to then stop or "" elseif deletes then (if on then "DELETED" else "ON CAR") elseif on then "ON" else "OFF"
			end)
			ctx.tap(b, list, function()
				mods.flip(item)
			end)
			y += lineH + M.between
		end
	end

	list.CanvasSize = UDim2.fromOffset(0, y)
	local listH = math.min(y, room)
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
			mods.room(nil)
		end,
	}
end

return ModsPlain
