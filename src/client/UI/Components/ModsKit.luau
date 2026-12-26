--!strict
-- What the MODS looks that go round the car share (ModsWalk,
-- ModsPanels, ModsPlan, ModsTour): where they may draw, what a part or a place has on it, and one
-- part's choices as a line of buttons.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local GarageColors = require(UI:WaitForChild("GarageColors"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModsStance = require(script.Parent:WaitForChild("ModsStance"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsKit = {}

-- In the garage's drawing pixels. The stage is the car's whole room, the
-- items' panel gone (left, right, top, foot); `deck` where a line along the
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
	letters: number,
}
export type Layer = { paint: () -> (), destroy: () -> () }

-- A place's name. (Three have the page's own words.)
function ModsKit.name(zone: CarMods.Zone): string
	local own = zone.id == "front" or zone.id == "bonnet" or zone.id == "rear"
	return Loc.t((if own then "garage.mods." else "garage.view.") .. zone.id, nil, zone.name)
end

-- How many of a place's parts are changed.
function ModsKit.count(zone: CarMods.Zone, choices: CarMods.Choices): number
	local n = if zone.cards and choices[zone.cards] then 1 else 0
	for _, slot in zone.slots do
		if choices[slot] then
			n += 1
		end
	end
	return n
end

-- What a part is now, in its choices' words.
function ModsKit.word(row: CarMods.Row, choices: CarMods.Choices): string
	local now = choices[row.slot] or CarMods.STOCK
	for _, o in CarMods.flat(row) do
		if o.id == now then
			return o.name
		end
	end
	return ""
end

-- A share of the screen for the car's middle: the middle of the room between
-- two of the area's edges.
function ModsKit.offset(area: Area, from: number, to: number): number
	return ((from + to) / 2 - area.room.X / 2) / area.room.X
end

-- A raised block with a word on it, the garage's own button.
export type Block = { button: TextButton, label: TextLabel, tone: (picked: boolean) -> () }
function ModsKit.block(parent: Instance, ctx: Types.Ctx, name: string, text: string, w: number, h: number, letters: number, onTap: () -> ()): Block
	local b = ModsMenu.button(parent, name)
	b.Size = UDim2.fromOffset(w, h)
	local tile = GarageColors.now().tile
	local face, lip = Make.raiseBox(b, tile.top, tile.lip, Theme.radius.sm)
	local label = Make.text(b, "Label", text, Theme.type.label, tile.ink)
	label.Size = UDim2.new(1, -8, 1, 0)
	label.Position = UDim2.fromOffset(4, 0)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = letters
	cap.MinTextSize = 8
	cap.Parent = label
	ctx.tap(b, nil, onTap, ModsMenu.press(b))
	return {
		button = b,
		label = label,
		tone = function(picked: boolean)
			local light = Theme.raised.light
			face.BackgroundColor3 = if picked then light.foot else tile.top
			lip.BackgroundColor3 = if picked then light.lip else tile.lip
			label.TextColor3 = if picked then light.ink else tile.ink
		end,
	}
end

-- One part's choices, side by side; what stops it, in their place. `shot`: the
-- camera for all of them, in place of each one's own.
function ModsKit.choices(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, row: CarMods.Row, w: number, h: number, letters: number, shot: string?): (Frame, () -> ())
	local root = Make.frame(parent, "Choices")
	root.Size = UDim2.fromOffset(w, h)
	local line = ModsMenu.segments(root, nil, ctx, CarMods.flat(row), w, letters, function(o)
		mods.set(row, o.id, shot or o.shot)
	end, h - Theme.raisedLift)
	local why = Make.text(root, "Why", "", Theme.type.title, Theme.color.textOff)
	why.Size = UDim2.fromScale(1, 1)
	why.TextXAlignment = Enum.TextXAlignment.Center
	return root, function()
		local choices = mods.choices()
		local stop = CarMods.stopped(row, choices)
		line.root.Visible = stop == nil
		why.Text = stop or ""
		line.paint(choices[row.slot] or CarMods.STOCK)
	end
end

-- What a place shows that is not parts: the builds, or the stance's slider.
function ModsKit.cards(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, cards: string, w: number, h: number, letters: number): (Frame, () -> ())
	if cards == "builds" then
		local tall = math.floor((h - 4) / 2) - Theme.raisedLift
		return ModsMenu.builds(parent, ctx, mods, w, 4, letters, tall)
	end
	return ModsStance.new(parent, ctx, mods, w, math.min(letters, 13))
end

return ModsKit
