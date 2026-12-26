--!strict
-- MODS, TOUR (2026-12-27): the whole kit as one walk, a part at a time, along
-- the foot of the screen. The places across the top with a mark for each of
-- their parts (gold where it is changed), ‹ and › under the thumbs, and
-- between them the part's choices as large pictures. The camera goes along.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsKit = require(script.Parent:WaitForChild("ModsKit"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local Panel = require(script.Parent:WaitForChild("Panel"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsTour = {}

-- Drawing pixels. `lift`: the car up the screen by this share of it, off the
-- deck.
local M = { pad = 8, tabH = 30, markH = 4, nameH = 22, cardH = 78, arrow = 46, gap = 6, lift = 0.13, reset = 78 }

-- One stop: a part of a place, or the place's own builds or slider.
type Stop = { zone: CarMods.Zone, row: CarMods.Row? }

function ModsTour.build(area: ModsKit.Area, ctx: Types.Ctx, mods: Types.Mods): ModsKit.Layer
	local root = Make.frame(area.root, "ModsTour")
	root.Size = UDim2.fromScale(1, 1)
	local zones = CarMods.zones(mods.carId)
	local stops: { Stop } = {}
	local first: { [string]: number } = {}
	for _, zone in zones do
		first[zone.id] = #stops + 1
		if zone.cards then
			table.insert(stops, { zone = zone })
		end
		for _, slot in zone.slots do
			local row = CarMods.row(mods.carId, slot)
			if row then
				table.insert(stops, { zone = zone, row = row })
			end
		end
	end
	local at = 1
	local go: (i: number, quiet: boolean?) -> ()

	local h = M.pad + M.tabH + M.gap + M.nameH + 2 + M.cardH + M.pad
	local w = area.right - area.deck
	mods.room(ModsKit.offset(area, area.left, area.right), M.lift)
	local deck = Panel.new(root, "Deck", { radius = Theme.radius.lg })
	deck.Position = UDim2.fromOffset(area.deck, area.foot - h)
	deck.Size = UDim2.fromOffset(w, h)
	local inner = w - 2 * M.pad

	-- The places, and their parts' marks.
	type Tab = { zone: CarMods.Zone, label: TextLabel, marks: { Frame } }
	local tabs: { Tab } = {}
	local each = math.floor((inner - 4 * (#zones - 1)) / #zones)
	for i, zone in zones do
		local b = ModsMenu.button(deck, "Place_" .. zone.id)
		b.Position = UDim2.fromOffset(M.pad + (i - 1) * (each + 4), M.pad - 4)
		b.Size = UDim2.fromOffset(each, M.tabH + 6)
		local label = Make.text(b, "Label", ModsKit.name(zone), Theme.type.label)
		label.Size = UDim2.new(1, 0, 1, -M.markH - 6)
		label.TextXAlignment = Enum.TextXAlignment.Center
		label.TextScaled = true
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize = area.letters - 1
		cap.MinTextSize = 8
		cap.Parent = label
		local n = math.max(#zone.slots, 1)
		local marks: { Frame } = {}
		local mw = (each - 8 - 3 * (n - 1)) / n
		for j = 1, n do
			local mark = Make.frame(b, "Mark", Theme.color.line, 0)
			mark.Position = UDim2.new(0, 4 + (j - 1) * (mw + 3), 1, -M.markH - 4)
			mark.Size = UDim2.fromOffset(mw, M.markH)
			Make.corner(mark, Theme.radius.pill)
			table.insert(marks, mark)
		end
		ctx.tap(b, nil, function()
			go(first[zone.id])
		end, ModsMenu.press(b))
		table.insert(tabs, { zone = zone, label = label, marks = marks })
	end

	-- The stop.
	local nameY = M.pad + M.tabH + M.gap
	local name = Make.text(deck, "Part", "", Theme.type.title)
	name.TextSize = area.letters + 1
	name.Position = UDim2.fromOffset(M.pad + M.arrow + M.gap, nameY)
	name.Size = UDim2.fromOffset(inner - 2 * (M.arrow + M.gap) - M.reset, M.nameH)
	local reset = ModsMenu.button(deck, "Reset")
	reset.Position = UDim2.fromOffset(M.pad + inner - M.arrow - M.gap - M.reset, nameY - 4)
	reset.Size = UDim2.fromOffset(M.reset, M.nameH + 6)
	local resetWord = Make.text(reset, "Label", Loc.t("action.reset", nil, "RESET"), Theme.type.label, Theme.color.gold)
	resetWord.TextSize = area.letters - 1
	resetWord.Size = UDim2.fromScale(1, 1)
	resetWord.TextXAlignment = Enum.TextXAlignment.Right
	ctx.tap(reset, nil, function()
		mods.reset(nil)
	end, ModsMenu.press(reset))
	local bodyY = nameY + M.nameH + 2
	for _, side in { -1, 1 } do
		local b = ModsKit.block(deck, ctx, if side < 0 then "Before" else "Next", if side < 0 then "‹" else "›", M.arrow, M.nameH + 2 + M.cardH - Theme.raisedLift, 28, function()
			go((at - 1 + side) % #stops + 1)
		end)
		b.button.Position = UDim2.fromOffset(if side < 0 then M.pad else M.pad + inner - M.arrow, nameY)
	end
	local bodyX = M.pad + M.arrow + M.gap
	local bodyW = inner - 2 * (M.arrow + M.gap)

	local body: Frame? = nil
	local paintBody: () -> () = function() end

	-- A part's choices, each a card with what it does to the car on it.
	local function choices(row: CarMods.Row): (Frame, () -> ())
		local f = Make.frame(deck, "Choices")
		f.Size = UDim2.fromOffset(bodyW, M.cardH)
		local options = CarMods.flat(row)
		local cw = math.min(math.floor((bodyW - M.gap * (#options - 1)) / #options), 150)
		local paints: { (string) -> () } = {}
		for i, o in options do
			local b = ModsMenu.button(f, "Choice_" .. o.id)
			b.Position = UDim2.fromOffset((i - 1) * (cw + M.gap), 0)
			b.Size = UDim2.fromOffset(cw, M.cardH)
			b.BackgroundTransparency = 0
			b.BackgroundColor3 = o.color or Theme.color.panelHi
			b.ClipsDescendants = true
			Make.corner(b, Theme.radius.md)
			local edge = Make.stroke(b, Theme.color.line, 1, 0)
			local pictured = false
			if not o.color then
				local tile = Make.frame(b, "Picture")
				tile.Size = UDim2.fromOffset(cw, M.cardH)
				ModPicture.draw(tile, mods.carId, { key = o.id, name = o.name, shot = row.shot, slot = row.slot, option = o.id }, mods.car)
				tile.Position = UDim2.new()
				tile.Size = UDim2.new(1, 0, 1, -16)
				-- (Its pieces may still be on their way: the ground it stands on is
				-- there at once.)
				pictured = tile:FindFirstChildWhichIsA("GuiObject") ~= nil or tile.BackgroundTransparency < 1 or tile.BackgroundColor3 == Theme.color.line
				tile.BackgroundTransparency = 1
			end
			local label = Make.text(b, "Label", o.name, Theme.type.label)
			label.TextXAlignment = Enum.TextXAlignment.Center
			label.TextScaled = true
			label.ZIndex = 3
			label.Position = if pictured or o.color then UDim2.new(0, 4, 1, -22) else UDim2.fromOffset(4, 0)
			label.Size = if pictured or o.color then UDim2.new(1, -8, 0, 20) else UDim2.new(1, -8, 1, 0)
			local cap = Instance.new("UITextSizeConstraint")
			cap.MaxTextSize = area.letters
			cap.MinTextSize = 8
			cap.Parent = label
			if o.color then
				label.TextColor3 = if (o.color.R + o.color.G + o.color.B) / 3 > 0.5 then Theme.color.ink else Theme.color.text
			end
			table.insert(paints, function(now: string)
				local on = now == o.id
				edge.Color = if on then Theme.color.text else Theme.color.line
				edge.Thickness = if on then 3 else 1
			end)
			ctx.tap(b, nil, function()
				mods.set(row, o.id, o.shot)
			end, ModsMenu.press(b))
		end
		local why = Make.text(f, "Why", "", Theme.type.title, Theme.color.textOff)
		why.Size = UDim2.fromScale(1, 1)
		return f, function()
			local now = mods.choices()
			local stop = CarMods.stopped(row, now)
			why.Text = stop or ""
			for _, c in f:GetChildren() do
				if c:IsA("GuiButton") then
					c.Visible = stop == nil
				end
			end
			for _, p in paints do
				p(now[row.slot] or CarMods.STOCK)
			end
		end
	end

	local function paint()
		local now = mods.choices()
		local stop = stops[at]
		for _, tab in tabs do
			local on = tab.zone == stop.zone
			tab.label.TextColor3 = if on then Theme.color.text else Theme.color.textDim
			for j, mark in tab.marks do
				local slot = tab.zone.slots[j] or tab.zone.cards
				local here = on and (stop.row == nil or stop.row.slot == slot)
				local changed = slot ~= nil and now[slot] ~= nil
				mark.BackgroundColor3 = if here then Theme.color.text elseif changed then Theme.color.gold else Theme.color.line
			end
		end
		reset.Visible = next(now) ~= nil
		paintBody()
	end

	function go(i: number, quiet: boolean?)
		at = i
		local old = body
		if old then
			old:Destroy()
		end
		local stop = stops[i]
		local row = stop.row
		name.Text = string.upper(if row then row.name else ModsKit.name(stop.zone))
		local f: Frame
		if row then
			f, paintBody = choices(row)
		else
			f, paintBody = ModsKit.cards(deck, ctx, mods, stop.zone.cards or "builds", bodyW, M.cardH, area.letters - 2)
		end
		f.Position = UDim2.fromOffset(bodyX, bodyY)
		body = f
		mods.shot(if row then row.shot else stop.zone.shot, quiet)
		paint()
	end
	go(1, true)

	return {
		paint = paint,
		destroy = function()
			root:Destroy()
			mods.room(nil)
		end,
	}
end

return ModsTour
