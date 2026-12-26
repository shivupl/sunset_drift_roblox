--!strict
-- The garage's MODS page (Shared.CarMods), in the items' panel in place of
-- its cards: a menu of the kit's families, each a tile with the car's own
-- part on it and how many of its parts are changed; and a family's page, a
-- row a part with a switch, or its choices side by side. (The owner,
-- 2026-12-27: "find a way to best sort all the optios (different menus for
-- each family and maybe on/off toggles if suitable".) BUILDS and STANCE are
-- the panel's own cards. What is in a family: CarKits/Kamri07Menu.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Fade = require(UI:WaitForChild("Fade"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local GarageColors = require(UI:WaitForChild("GarageColors"))
local Hover = require(Client:WaitForChild("Hover"))
local ExtraSwitch = require(script.Parent:WaitForChild("ExtraSwitch"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsMenu = {}

-- Drawing pixels. `gap`: between rows, and between tiles. A row: `pad` round
-- its inside, its name's line `nameH`, its words `segH` high, `segGap`
-- between them; one with a switch is `switchH` high in all. `wide`: BUILDS'
-- tile is this much taller than the rest.
local M = { gap = 6, pad = 8, nameH = 20, nameGap = 4, segH = 32, segGap = 4, switchH = 44, switchScale = 1.4, wide = 1.15, badge = 20 }

-- The family's name as it is written.
function ModsMenu.name(family: CarMods.Family): string
	return Loc.t("garage.view." .. family.id, nil, family.name)
end

local function press(o: GuiObject): (boolean) -> ()
	local scale = Make.scale(o)
	return function(down: boolean)
		Motion.press(scale, down)
	end
end

ModsMenu.press = press

local function button(parent: Instance, name: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Parent = parent
	return b
end

ModsMenu.button = button

local function moreOf(row: CarMods.Row, option: string): CarMods.Option?
	for _, o in (row.options or {}) :: { CarMods.Option } do
		for _, m in (o.more or {}) :: { CarMods.Option } do
			if m.id == option then
				return o
			end
		end
	end
	return nil
end

local function blocked(row: CarMods.Row, choices: CarMods.Choices): boolean
	local by = row.blocked
	return by ~= nil and table.find(by.options, choices[by.slot] or CarMods.STOCK) ~= nil
end

local function rowHeight(row: CarMods.Row, choices: CarMods.Choices): number
	if row.switch or blocked(row, choices) then
		return M.switchH
	end
	local h = M.pad + M.nameH + M.nameGap + M.segH + Theme.raisedLift + M.pad
	return if moreOf(row, choices[row.slot] or CarMods.STOCK) then h + M.segGap + M.segH + Theme.raisedLift else h
end

-- How tall a family's rows stand now.
function ModsMenu.height(family: CarMods.Family, choices: CarMods.Choices): number
	local h = -M.gap
	for _, row in family.rows do
		h += rowHeight(row, choices) + M.gap
	end
	return h
end

-- The page's menu: the ready-made builds across the top, a tile a family
-- under them, all in sight (`h`: the room's height).
function ModsMenu.families(grid: ScrollingFrame, ctx: Types.Ctx, mods: Types.Mods, w: number, h: number, letters: number): () -> ()
	local root = Make.frame(grid, "Families")
	root.Size = UDim2.fromOffset(w, h)
	local rows = math.ceil((#mods.families - 1) / 2)
	local tileH = math.floor((h - rows * M.gap) / (rows + M.wide))
	local tileW = math.floor((w - M.gap) / 2)
	local paints: { () -> () } = {}
	for i, family in mods.families do
		local wide = i == 1
		local b = button(root, "Family_" .. family.id)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = Theme.color.line
		b.ClipsDescendants = true
		Make.corner(b, Theme.radius.md)
		local n = i - 2
		-- (One left over in the last row takes the row.)
		local alone = not wide and i == #mods.families and n % 2 == 0
		local th = if wide then h - rows * (tileH + M.gap) else tileH
		b.Size = UDim2.fromOffset(if wide or alone then w else tileW, th)
		b.Position = if wide then UDim2.new() else UDim2.fromOffset((n % 2) * (tileW + M.gap), h - (rows - n // 2) * (tileH + M.gap) + M.gap)
		local picture = Make.frame(b, "Picture")
		picture.Size = UDim2.fromScale(if wide then 0.6 else 1, 1)
		picture.Position = UDim2.fromScale(if wide then 0.4 else 0, 0)
		ModPicture.family(picture, mods.carId, family, mods.car)
		-- The foot darkens, so the name reads over the car.
		local shade = Make.frame(b, "Shade", Theme.color.ground, 0)
		shade.Size = UDim2.fromScale(1, 1)
		shade.ZIndex = 2
		Make.corner(shade, Theme.radius.md)
		local fall = Instance.new("UIGradient")
		fall.Rotation = if wide then 0 else 90
		fall.Transparency = if wide
			then NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) })
			else NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.9), NumberSequenceKeypoint.new(1, 0.1) })
		fall.Parent = shade
		local name = Make.text(b, "Label", ModsMenu.name(family), Theme.type.title, Theme.color.text)
		name.ZIndex = 3
		name.TextSize = if wide then letters + 4 else letters
		name.AnchorPoint = Vector2.new(0, if wide then 0.5 else 1)
		name.Position = if wide then UDim2.new(0, 10, 0.5, 0) else UDim2.new(0, 8, 1, -4)
		name.Size = UDim2.new(1, -16, 0, letters + 8)
		-- How many of its parts are changed; on BUILDS the build it wears.
		local badge = Make.frame(b, "Count", Theme.color.gold, 0)
		badge.ZIndex = 3
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, -6, 0, 6)
		badge.Size = UDim2.fromOffset(M.badge, M.badge)
		Make.corner(badge, Theme.radius.pill)
		local count = Make.text(badge, "Amount", "", Theme.type.number, Theme.color.goldInk)
		count.TextSize = 14
		count.TextXAlignment = Enum.TextXAlignment.Center
		count.Size = UDim2.fromScale(1, 1)
		count.ZIndex = 3
		table.insert(paints, function()
			local on = if wide then 0 else mods.count(family)
			badge.Visible = on > 0
			count.Text = tostring(on)
		end)
		ctx.tap(b, grid, function()
			mods.open(family.id)
		end, press(b))
		Hover.watch(b, function(over: boolean)
			b.BackgroundColor3 = if over then Theme.color.line:Lerp(Theme.color.text, 0.12) else Theme.color.line
		end)
	end
	return function()
		for _, paint in paints do
			paint()
		end
	end
end

export type Segments = { root: Frame, paint: (picked: string?) -> () }

-- Words side by side, the picked one in the sub-tabs' orange.
-- (`tall`: their height, where there is more room than a row has.)
local function segments(parent: Instance, grid: ScrollingFrame?, ctx: Types.Ctx, options: { CarMods.Option }, w: number, letters: number, onPick: (CarMods.Option) -> (), tall: number?): Segments
	local root = Make.frame(parent, "Options")
	local segH = tall or M.segH
	root.Size = UDim2.fromOffset(w, segH + Theme.raisedLift)
	local tone = GarageColors.now().tile
	local each = math.floor((w - M.segGap * (#options - 1)) / #options)
	local paints: { (string?) -> () } = {}
	for i, o in options do
		local b = button(root, "Option_" .. o.id)
		b.Size = UDim2.fromOffset(each, segH)
		b.Position = UDim2.fromOffset((i - 1) * (each + M.segGap), 0)
		local face, lip = Make.raiseBox(b, o.color or tone.top, tone.lip, Theme.radius.sm)
		local wash = Instance.new("UIGradient")
		wash.Enabled = false
		wash.Parent = face
		local ring: UIStroke? = nil
		local label: TextLabel? = nil
		if o.color then
			local r = Make.stroke(face, Theme.color.text, 2, 0)
			r.Enabled = false
			ring = r
		else
			local l = Make.text(b, "Label", o.name, Theme.type.label, tone.ink)
			l.Position = UDim2.fromOffset(3, 0)
			l.Size = UDim2.new(1, -6, 1, 0)
			l.TextXAlignment = Enum.TextXAlignment.Center
			l.TextScaled = true
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = letters
			cap.MinTextSize = 8
			cap.Parent = l
			label = l
		end
		table.insert(paints, function(picked: string?)
			local on = o.id == picked
			local l, r = label, ring
			if r then
				r.Enabled = on
				return
			end
			local pick = GarageColors.now().pick or Fade.now()
			wash.Enabled = on
			wash.Color = ColorSequence.new(pick.top, pick.foot)
			wash.Rotation = pick.turn
			face.BackgroundColor3 = if on then Color3.new(1, 1, 1) else tone.top
			lip.BackgroundColor3 = if on then pick.lip else tone.lip
			if l then
				l.TextColor3 = if on then pick.ink else tone.ink
			end
		end)
		ctx.tap(b, grid, function()
			onPick(o)
		end, press(b))
	end
	return {
		root = root,
		paint = function(picked: string?)
			for _, paint in paints do
				paint(picked)
			end
		end,
	}
end

ModsMenu.segments = segments

-- The ready-made builds as words, `across` to a line.
function ModsMenu.builds(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, w: number, across: number, letters: number, tall: number): (Frame, () -> ())
	local cards = CarMods.cards(mods.carId, "builds")
	local lines = math.ceil(#cards / across)
	local lineH = tall + Theme.raisedLift + M.segGap
	local root = Make.frame(parent, "Builds")
	root.Size = UDim2.fromOffset(w, lines * lineH - M.segGap)
	local byKey: { [string]: CarMods.Card } = {}
	local all: { Segments } = {}
	for line = 1, lines do
		local options: { CarMods.Option } = {}
		for i = (line - 1) * across + 1, math.min(line * across, #cards) do
			local card = cards[i]
			byKey[card.key] = card
			table.insert(options, { id = card.key, name = string.upper(card.name) })
		end
		local s = segments(root, nil, ctx, options, w, letters, function(o)
			mods.wear(byKey[o.id])
		end, tall)
		s.root.Position = UDim2.fromOffset(0, (line - 1) * lineH)
		table.insert(all, s)
	end
	return root, function()
		local on: string? = nil
		for key, card in byKey do
			if mods.isOn(card) then
				on = key
			end
		end
		for _, s in all do
			s.paint(on)
		end
	end
end

-- A family's page: its rows, down the scrolling panel (which lays them out).
function ModsMenu.rows(grid: ScrollingFrame, ctx: Types.Ctx, mods: Types.Mods, family: CarMods.Family, w: number, letters: number): () -> ()
	local paints: { (CarMods.Choices) -> () } = {}
	local innerW = w - 2 * M.pad
	for i, row in family.rows do
		local b = button(grid, "Part_" .. row.slot)
		b.LayoutOrder = i
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = Theme.color.panelHi
		b.Size = UDim2.fromOffset(w, M.switchH)
		Make.corner(b, Theme.radius.md)
		local name = Make.text(b, "Label", row.name, Theme.type.title, Theme.color.text)
		name.TextSize = letters
		name.Position = UDim2.fromOffset(M.pad, 0)
		local why = Make.text(b, "Why", if row.blocked then row.blocked.says else "", Theme.type.label, Theme.color.textOff)
		why.TextXAlignment = Enum.TextXAlignment.Right
		why.AnchorPoint = Vector2.new(1, 0)
		why.Position = UDim2.new(1, -M.pad, 0, 0)
		why.Size = UDim2.new(0.5, 0, 0, M.switchH)
		why.Visible = false

		local turn = row.switch
		if turn then
			local switch = ExtraSwitch.new(b)
			switch.root.AnchorPoint = Vector2.new(1, 0.5)
			switch.root.Position = UDim2.new(1, -M.pad, 0.5, 0)
			Make.scale(switch.root).Scale = M.switchScale
			name.Size = UDim2.new(1, -2 * M.pad - ExtraSwitch.w * M.switchScale - 6, 0, M.switchH)
			local off, on = false, false
			table.insert(paints, function(choices: CarMods.Choices)
				off = blocked(row, choices)
				on = choices[row.slot] == turn
				switch.set(on ~= (row.takesOff == true))
				switch.root.Visible = not off
				why.Visible = off
				name.TextColor3 = if off then Theme.color.textOff else Theme.color.text
			end)
			ctx.tap(b, grid, function()
				if not off then
					mods.set(row, if on then CarMods.STOCK else turn)
				end
			end, press(b))
			Hover.watch(b, function(over: boolean)
				-- (Halfway only: the switch's own track is `line` while it is off.)
				b.BackgroundColor3 = if over and not off then Theme.color.panelHi:Lerp(Theme.color.line, 0.45) else Theme.color.panelHi
			end)
			continue
		end

		local options = (row.options or {}) :: { CarMods.Option }
		local function choose(option: CarMods.Option)
			mods.set(row, option.id, option.shot)
		end
		local top = segments(b, grid, ctx, options, innerW, letters - 2, choose)
		local y = M.pad + M.nameH + M.nameGap
		top.root.Position = UDim2.fromOffset(M.pad, y)
		-- What a word has under it, shown while it is the picked one.
		local under: { [string]: Segments } = {}
		for _, o in options do
			if o.more then
				local s = segments(b, grid, ctx, o.more, innerW, letters - 2, choose)
				s.root.Name = "More_" .. o.id
				s.root.Position = UDim2.fromOffset(M.pad, y + M.segH + Theme.raisedLift + M.segGap)
				s.root.Visible = false
				under[o.id] = s
			end
		end
		table.insert(paints, function(choices: CarMods.Choices)
			local now = choices[row.slot] or CarMods.STOCK
			local off = blocked(row, choices)
			local group = moreOf(row, now)
			top.root.Visible = not off
			top.paint(if group then group.id else now)
			for id, s in under do
				s.root.Visible = not off and group ~= nil and group.id == id
				s.paint(now)
			end
			why.Visible = off
			name.Size = if off then UDim2.new(0.5, 0, 0, M.switchH) else UDim2.fromOffset(innerW, M.nameH)
			name.Position = UDim2.fromOffset(M.pad, if off then 0 else M.pad - 1)
			name.TextColor3 = if off then Theme.color.textOff else Theme.color.text
			b.Size = UDim2.fromOffset(w, rowHeight(row, choices))
		end)
	end
	return function()
		local choices = mods.choices()
		for _, paint in paints do
			paint(choices)
		end
	end
end

ModsMenu.gap = M.gap

return ModsMenu
