--!strict
-- MODS' PANEL look: one narrow sheet by the screen's right edge, its menu and
-- the pages behind it. The owner, 2026-12-27: "for 5 - make a version where the
-- menus beyond the images for options are completely differnt and more clear
-- fuck asthetics just as clear as possible"; then "it is clear definately but
-- see if you can improve it even more and potnetially reduce the width overall
-- of the right side menu". So: menu and pages are the same sheet in the same
-- place (the menu was the garage's own panel, in other letters and colours),
-- `M.wide` across where the items' panel is 246, and no taller than what is on
-- it; the car's room is that much wider and the car stands in its middle.
--   menu    how many mods are on, and Reset (all of them); BUILDS as a big
--           picture, the four sections as squares under it ("add "builds" back
--           to layout 3 as a bigger thing and have the other as squares below")
--   a page  its name, which goes back, and Reset (its own); a list of lines
--           (StreetKits/Menu), each ON or OFF by one tap
-- A line that is on is green from end to end and says so; one that is off has
-- only its word (it had a grey button: twelve of them on DAMAGE said nothing
-- and took a fifth of the width). A deleted panel's word is DELETED, not ON,
-- which beside "Rear bumper" would say that it is there. A line that cannot be
-- turned says why in that place. On a PC a page's lines close up until all of
-- them are in sight; a finger's keep their height, and the list scrolls.
-- STANCE is its sliders (ModsStance). A part's line under the pointer lights
-- that part on the car (ModsMenu.touch); the menu's tiles and the builds do not.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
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
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsPlain = {}

-- Drawing pixels. `wide`: the sheet (188 is the least where "Front bumper" and
-- DELETED stand on a line whole); `side`: from the car's room to it. A line's
-- height at most, and at least on a PC (`least`); a group's name over its
-- lines. `plate`: the name under a picture, which runs `under` it; BUILDS' tile at most and at least,
-- a build's. `face`: the build on BUILDS' tile while none is on (Stripped).
local M = {
	wide = 188, side = 8, pad = 8, gap = 6, corner = 14, inner = 8,
	head = 34, reset = 54, line = 37, least = 24, between = 2, group = 22, bar = 3,
	plate = 24, under = 10, big = 116, bigLeast = 64, build = 74, buildTouch = 86, badge = 18,
	text = 15, word = 13, title = 17, tiny = 9, why = 84, face = 3,
}
-- The garage's dusk, darker; green is what is on, and nothing else is.
local TONE = {
	sheet = ModsForm.color.sheet,
	line = Color3.fromHex("#2A2335"),
	over = Color3.fromHex("#3B3249"),
	on = Color3.fromHex("#1E9E4A"),
	onOver = Color3.fromHex("#25B257"),
	ink = Color3.new(1, 1, 1),
	quiet = Color3.fromHex("#BDB5C8"),
}

-- (Smaller, or over two lines, but never cut.)
local function text(parent: Instance, name: string, words: string, size: number): TextLabel
	local t = ModsForm.text(parent, name, words, true, size)
	t.TextColor3 = TONE.ink
	t.TextWrapped = true
	ModsForm.fit(t, size, M.tiny)
	return t
end

function ModsPlain.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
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
	local builds = CarMods.section(mods.carId, "builds")
	if not section then
		local side = math.floor((inner - M.gap) / 2)
		local rows = math.ceil(#mods.sections / 2)
		local tall = math.min(side, math.floor((room - (if builds then M.bigLeast + M.gap else 0) - (rows - 1) * M.gap) / rows))
		if builds then
			-- (In the build that is on, or else the one that shows most.)
			local pictured = mods.builds[M.face]
			for _, build in mods.builds do
				if mods.wears(build) then
					pictured = build
				end
			end
			local big = math.clamp(room - rows * (tall + M.gap), M.bigLeast, M.big)
			local b, _, label = card(list, "Section_" .. builds.id, ModsMenu.name(builds), inner, big, 0, function(picture)
				ModPicture.build(picture, mods.carId, pictured, mods.car)
			end)
			label.Size = UDim2.fromOffset(50, M.plate)
			local which = text(b, "Which", "", M.word)
			which.TextXAlignment = Enum.TextXAlignment.Right
			which.Position = UDim2.fromOffset(62, big - M.plate)
			which.ZIndex = 3
			which.Size = UDim2.fromOffset(inner - 70, M.plate)
			table.insert(paints, function()
				which.Text = ""
				for _, build in mods.builds do
					if mods.wears(build) then
						which.Text = build.name
					end
				end
			end)
			ctx.tap(b, list, function()
				mods.open(builds.id)
			end, press(b))
			y = big + M.gap
		end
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
		local ends = ModsForm.ends(list, ctx, { w = inner }, function()
			paint()
		end)
		local slider, by = ModsStance.new(list, ctx, mods, inner, M.text, { font = ModsForm.font.strong, ink = TONE.ink }, 1)
		slider.Position = UDim2.fromOffset(0, ends.h + M.pad)
		y = ends.h + M.pad + slider.Size.Y.Offset
		paint = function()
			ends.paint()
			by()
		end
		table.insert(paints, paint)
	elseif section.builds then
		local n = #mods.builds
		local tall = if ctx.touch then M.buildTouch else math.clamp(math.floor((room + M.gap) / n) - M.gap, M.build, M.buildTouch)
		for _, build in mods.builds do
			local b, set, label = card(list, "Build_" .. build.id, build.name, inner, tall, 0, function(picture)
				ModPicture.build(picture, mods.carId, build, mods.car)
			end)
			b.Position = UDim2.fromOffset(0, y)
			label.Size = UDim2.fromOffset(inner - 50, M.plate)
			local state = text(b, "State", "", M.word)
			state.TextXAlignment = Enum.TextXAlignment.Right
			state.Position = UDim2.fromOffset(inner - 42, tall - M.plate)
			state.ZIndex = 3
			state.Size = UDim2.fromOffset(34, M.plate)
			table.insert(paints, function()
				local on = mods.wears(build)
				set(on)
				state.Text = if on then "ON" else "OFF"
				state.TextColor3 = if on then TONE.ink else TONE.quiet
			end)
			ctx.tap(b, list, function()
				mods.wear(build)
			end)
			y += tall + M.gap
		end
		y -= M.gap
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
