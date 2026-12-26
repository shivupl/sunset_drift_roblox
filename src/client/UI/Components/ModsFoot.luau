--!strict
-- The line along the foot of the MODS looks that have no panel (ModsWalk,
-- ModsPanels): the arrows that turn the car with BUILDS and RESET between them,
-- or, with something picked, its choices and the way back.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsKit = require(script.Parent:WaitForChild("ModsKit"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsFoot = {}

-- The side the car comes in on (a shot's faceDeg): the nose from its right.
ModsFoot.start = 35

-- Drawing pixels: the buttons as high as BACK and REV beside them; an open
-- place's bar, its name (or the words of its parts) over its choices. `turn`:
-- an arrow's step, degrees.
local M = { footH = 40, arrow = 60, barPad = 8, nameH = 24, choiceH = 46, wideH = 78, turn = 60 }

export type Place = {
	name: string,
	-- Its parts; more than one, and their names are words to pick from.
	slots: { string },
	cards: string?, -- builds or the stance's slider, in place of parts
	shot: string?, -- the camera for every choice, in place of each one's own
	back: () -> (),
}
export type Foot = {
	whole: (builds: () -> ()) -> (),
	place: (p: Place) -> (),
	paint: () -> (),
	height: () -> number,
}

function ModsFoot.new(root: Frame, area: ModsKit.Area, ctx: Types.Ctx, mods: Types.Mods): Foot
	local w = area.right - area.deck
	local bar: Frame? = nil
	local paint: () -> () = function() end

	local function fresh(h: number): Frame
		local old = bar
		if old then
			old:Destroy()
		end
		local f = Make.frame(root, "Foot")
		f.Position = UDim2.fromOffset(area.deck, area.foot - h)
		f.Size = UDim2.fromOffset(w, h)
		f.ZIndex = 4
		bar = f
		return f
	end

	local function whole(builds: () -> ())
		local f = fresh(M.footH + Theme.raisedLift)
		for _, side in { -1, 1 } do
			local b = ModsKit.block(f, ctx, if side < 0 then "TurnLeft" else "TurnRight", if side < 0 then "‹" else "›", M.arrow, M.footH, 26, function()
				-- (To the next step round, wherever a drag left it.)
				local now = mods.facing() or ModsFoot.start
				local step = math.floor((now - ModsFoot.start) / M.turn + 0.5) + side
				mods.shot(GarageConfig.FULL)
				mods.park((ModsFoot.start + step * M.turn) % 360)
			end)
			b.button.Position = UDim2.fromOffset(if side < 0 then 0 else w - M.arrow, 0)
		end
		local each = math.min(150, math.floor((w - 2 * M.arrow - 24) / 2))
		local b = ModsKit.block(f, ctx, "Builds", ModsKit.name(CarMods.zones(mods.carId)[1]), each, M.footH, area.letters, builds)
		b.button.Position = UDim2.fromOffset(math.floor(w / 2) - each - 4, 0)
		local reset = ModsKit.block(f, ctx, "Reset", Loc.t("action.reset", nil, "RESET"), each, M.footH, area.letters, function()
			mods.reset(nil)
		end)
		reset.button.Position = UDim2.fromOffset(math.floor(w / 2) + 4, 0)
		paint = function()
			reset.label.TextTransparency = if next(mods.choices()) == nil then 0.6 else 0
		end
		paint()
	end

	local function place(p: Place)
		local inner = if p.cards then M.wideH else M.choiceH
		local h = M.barPad + M.nameH + 4 + inner + M.barPad
		local f = fresh(h)
		f.BackgroundTransparency = Theme.alpha.panel
		f.BackgroundColor3 = Theme.color.panel
		Make.corner(f, Theme.radius.lg)
		local back = ModsKit.block(f, ctx, "Back", "‹", 46, h - 2 * M.barPad - Theme.raisedLift, 28, p.back)
		back.button.Position = UDim2.fromOffset(M.barPad, M.barPad)
		local x = M.barPad + 46 + 10
		local innerW = w - x - M.barPad

		local rows: { CarMods.Row } = {}
		for _, slot in p.slots do
			local row = CarMods.row(mods.carId, slot)
			if row then
				table.insert(rows, row)
			end
		end
		local holder: Frame? = nil
		local paintHolder: () -> () = function() end
		local function put(made: Frame, by: () -> ())
			local old = holder
			if old then
				old:Destroy()
			end
			made.Position = UDim2.fromOffset(x, M.barPad + M.nameH + 4)
			holder, paintHolder = made, by
		end
		local function part(row: CarMods.Row)
			put(ModsKit.choices(f, ctx, mods, row, innerW, inner, area.letters, p.shot))
		end

		if #rows > 1 then
			-- The parts' names, the one showing in white, a changed one in gold.
			local now = rows[1]
			local labels: { TextLabel } = {}
			local line = Make.frame(f, "Parts")
			line.Position = UDim2.fromOffset(x, 0)
			line.Size = UDim2.fromOffset(innerW, M.barPad + M.nameH + 2)
			Make.list(line, false, 16)
			for i, row in rows do
				local b = ModsMenu.button(line, "Part_" .. row.slot)
				b.LayoutOrder = i
				b.AutomaticSize = Enum.AutomaticSize.X
				b.Size = UDim2.fromScale(0, 1)
				local label = Make.text(b, "Label", string.upper(row.name), Theme.type.title)
				label.TextSize = area.letters - 1
				label.AutomaticSize = Enum.AutomaticSize.X
				label.Size = UDim2.fromScale(0, 1)
				label.TextTruncate = Enum.TextTruncate.None
				table.insert(labels, label)
				ctx.tap(b, nil, function()
					now = row
					part(row)
					paint()
				end, ModsMenu.press(b))
			end
			part(now)
			paint = function()
				local choices = mods.choices()
				for i, label in labels do
					label.TextColor3 = if choices[rows[i].slot] then Theme.color.gold else Theme.color.text
					label.TextTransparency = if rows[i] == now then 0 else 0.45
				end
				paintHolder()
			end
		else
			local row = rows[1]
			local name = Make.text(f, "Part", string.upper(if row then row.name else p.name), Theme.type.title)
			name.TextSize = area.letters
			name.Position = UDim2.fromOffset(x, M.barPad)
			name.Size = UDim2.fromOffset(innerW, M.nameH)
			if row then
				part(row)
			else
				put(ModsKit.cards(f, ctx, mods, p.cards or "builds", innerW, inner, area.letters - 2))
			end
			paint = function()
				paintHolder()
			end
		end
		paint()
	end

	return {
		whole = whole,
		place = place,
		paint = function()
			paint()
		end,
		height = function()
			local f = bar
			return if f then f.Size.Y.Offset else 0
		end,
	}
end

return ModsFoot
