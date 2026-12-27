--!strict
-- MODS, DOCK: no panel beside the car. One low sheet along the foot, and one
-- rule on it: words say where you are, pictures are what you pick. Along its
-- top the sections, then the open one's groups (STANCE: the end of the car),
-- then Reset; under them the group's things in one row, each a picture of the
-- car with it on.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CarMods = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CarMods"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Hover = require(Client:WaitForChild("Hover"))
local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsDock = {}

-- Drawing pixels: the words' line, a picture (`most`: as wide as one gets),
-- Reset; `sections`: their share of the line. `lift`, `near`: where the car
-- stands over it (shares of the screen, and the garage's own distance times
-- this; the dock is more of a phone's height).
local M = { words = 38, gap = 10, face = 98, most = 150, reset = 58, sections = 0.52, sectionsMost = 330, groupsMost = 270, lift = 0.13, liftTouch = 0.13, near = 0.9 }
local S = ModsForm.size

function ModsDock.build(area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods): ModsForm.Layer
	local w = area.right - area.deck
	local h = M.words + M.gap + M.face + 2 * S.pad
	local inner = w - 2 * S.pad
	local now = mods.sections[1]
	local sheet = ModsForm.sheet(area.root, "ModsDock")
	sheet.Position = UDim2.fromOffset(area.deck, area.foot - h)
	sheet.Size = UDim2.fromOffset(w, h)
	mods.room(((area.left + area.right) / 2 - area.room.X / 2) / area.room.X, if ctx.touch then M.liftTouch else M.lift, M.near)

	local touch: ModsTouch.Touch
	local paint: () -> ()
	local group: CarMods.Group? = nil
	-- The group last open in each section.
	local last: { [string]: CarMods.Group } = {}
	local words: ModsForm.Pick? = nil
	local row: Frame? = nil
	local paints: { () -> () } = {}

	local textSize = if ctx.touch then S.small - 1.5 else S.small
	local line = inner - M.reset - 2 * S.gap
	local sectionsW = math.min(math.floor(line * M.sections), M.sectionsMost)
	local groupsW = math.min(line - sectionsW, M.groupsMost)

	local function openRow()
		local old = row
		if old then
			old:Destroy()
		end
		paints = {}
		touch.show(nil)
		local made = Make.frame(sheet, "Row")
		made.Position = UDim2.fromOffset(S.pad, S.pad + M.words + M.gap)
		made.Size = UDim2.fromOffset(inner, M.face)
		row = made
		if now.slider then
			local sliders, by = ModsForm.stance(made, ctx, mods, inner, 3)
			sliders.Position = UDim2.fromOffset(0, math.floor((M.face - sliders.Size.Y.Offset) / 2))
			table.insert(paints, by)
			return
		end
		local g = group
		if g then
			local n = #g.items
			local each = math.min(math.floor((inner - S.gap * (n - 1)) / n), M.most)
			for i, item in g.items do
				local b, by = ModsForm.face(made, ctx, nil, mods, item, each, M.face)
				b.Position = UDim2.fromOffset((i - 1) * (each + S.gap), 0)
				table.insert(paints, by)
				Hover.watch(b, function(over: boolean)
					touch.show(if over then item.panels else nil)
				end)
			end
		end
	end

	-- What stands beside the sections: the groups' names, or the stance's ends.
	local function openWords()
		local old = words
		if old then
			old.root:Destroy()
		end
		words = nil
		local size: ModsForm.PickSize = { w = groupsW, h = M.words, text = textSize }
		if now.slider then
			words = ModsForm.ends(sheet, ctx, size, function()
				paint()
			end)
		elseif #now.groups > 1 then
			local options: { ModsForm.Option } = {}
			for i, g in now.groups do
				options[i] = { id = g.id, name = ModsMenu.group(g) or "" }
			end
			words = ModsForm.pick(sheet, ctx, nil, options, size, function(o)
				for _, g in now.groups do
					if g.id == o.id and g ~= group then
						group = g
						last[now.id] = g
						openRow()
						paint()
					end
				end
			end)
		end
		if words then
			words.root.Position = UDim2.fromOffset(S.pad + sectionsW + S.gap, S.pad)
		end
	end

	local function open(s: CarMods.Section, g: CarMods.Group?)
		now = s
		group = g or last[s.id] or s.groups[1]
		if group then
			last[s.id] = group
		end
		openWords()
		openRow()
		paint()
	end

	local tabs, paintTabs = ModsForm.tabs(sheet, ctx, mods.sections, { w = sectionsW, h = M.words, text = textSize }, function(s)
		if s ~= now then
			open(s)
			mods.shot(s.shot)
		end
	end)
	tabs.Position = UDim2.fromOffset(S.pad, S.pad)
	local reset, paintReset = ModsForm.reset(sheet, ctx, mods, function()
		mods.reset(now)
	end)
	reset.Size = UDim2.fromOffset(M.reset, M.words)
	reset.Position = UDim2.fromOffset(w - S.pad - M.reset, S.pad)

	paint = function()
		paintTabs(now)
		paintReset(now)
		local beside = words
		if beside then
			beside.paint(if group then group.id else nil)
		end
		for _, by in paints do
			by()
		end
	end

	touch = ModsTouch.new(ctx, mods, {
		tap = function(panel)
			local s, item = nil :: CarMods.Section?, nil :: CarMods.Item?
			if panel then
				s, item = CarMods.behind(mods.carId, now, panel.id)
			end
			if not s then
				return
			end
			local with: CarMods.Group? = nil
			for _, g in s.groups do
				if item and table.find(g.items, item) then
					with = g
				end
			end
			if s ~= now or (with and with ~= group) then
				open(s, with)
			end
			mods.shot(if item then item.shot else s.shot)
		end,
	})
	open(now)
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
