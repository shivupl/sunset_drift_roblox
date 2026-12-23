--!strict
-- The switch for what comes off a car (CarCosmeticMounts `extra`): DRIFT KIT
-- on the Karolla (SPOILER until 2026-12-23), BUMPER on the Kamri Lux. Its icon, its word and the
-- switch itself, for the garage's rail and column and, since 2026-12-23, the
-- dealership (the owner: "also show the bumper on/off button for it").
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))

local ExtraSwitch = {}

-- Its icon: drawn in the sheet's thin white lines (the sheet has no spare
-- cell with one). `size` square, as garageIcon. x, y, w, h in shares of it.
export type Icon = { root: Frame, show: (slot: string) -> (), tint: (c: Color3) -> () }
local ICONS: { [string]: { { number } } } = {
	-- The kit's wing on its two feet: the blade, its end plates, its feet, the boot's edge.
	kit = { { 0.08, 0.27, 0.84, 0.09 }, { 0.08, 0.2, 0.08, 0.28 }, { 0.84, 0.2, 0.08, 0.28 }, { 0.3, 0.34, 0.08, 0.34 }, { 0.62, 0.34, 0.08, 0.34 }, { 0.08, 0.68, 0.84, 0.08 } },
	-- A bumper from behind: its top edge, its two ends, its foot between the
	-- exhaust's cut-outs, the crease across it.
	bumper = { { 0.06, 0.3, 0.88, 0.08 }, { 0.06, 0.3, 0.08, 0.36 }, { 0.86, 0.3, 0.08, 0.36 }, { 0.06, 0.62, 0.2, 0.08 }, { 0.74, 0.62, 0.2, 0.08 }, { 0.24, 0.7, 0.52, 0.08 }, { 0.26, 0.47, 0.48, 0.07 } },
}
function ExtraSwitch.icon(parent: GuiObject, size: number): Icon
	local root = Make.frame(parent, "Icon")
	root.Size = UDim2.fromOffset(size, size)
	local sets: { [string]: Frame } = {}
	local bars: { Frame } = {}
	for slot, rects in ICONS do
		local set = Make.frame(root, slot)
		set.Size = UDim2.fromScale(1, 1)
		set.Visible = false
		for _, r in rects do
			local bar = Make.frame(set, "Bar", Color3.new(1, 1, 1), 0)
			bar.Position = UDim2.fromScale(r[1], r[2])
			bar.Size = UDim2.fromScale(r[3], r[4])
			Make.corner(bar, 2)
			table.insert(bars, bar)
		end
		sets[slot] = set
	end
	return {
		root = root,
		show = function(slot: string)
			for name, set in sets do
				set.Visible = name == slot
			end
		end,
		tint = function(c: Color3)
			for _, bar in bars do
				bar.BackgroundColor3 = c
			end
		end,
	}
end

function ExtraSwitch.word(slot: string): string
	return if slot == "bumper" then Loc.t("garage.bumper", nil, "BUMPER") else Loc.t("garage.kit", nil, "DRIFT KIT")
end

-- Its switch: gold with the knob right while on.
ExtraSwitch.w, ExtraSwitch.h = 28, 14
local PAD, SECONDS = 2, 0.12
export type Switch = { root: Frame, set: (on: boolean) -> () }
function ExtraSwitch.new(parent: GuiObject): Switch
	local w, h = ExtraSwitch.w, ExtraSwitch.h
	local root = Make.frame(parent, "Switch", Theme.color.line, 0)
	root.Size = UDim2.fromOffset(w, h)
	Make.corner(root, math.floor(h / 2))
	local side = h - 2 * PAD
	local knob = Make.frame(root, "Knob", Theme.color.text, 0)
	knob.Size = UDim2.fromOffset(side, side)
	Make.corner(knob, math.floor(side / 2))
	local now: boolean? = nil
	return {
		root = root,
		set = function(on: boolean)
			if on == now then
				return
			end
			local to = UDim2.fromOffset(if on then w - PAD - side else PAD, PAD)
			if now == nil then
				knob.Position = to
			else
				TweenService:Create(knob, TweenInfo.new(SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = to }):Play()
			end
			now = on
			root.BackgroundColor3 = if on then Theme.color.gold else Theme.color.line
			knob.BackgroundColor3 = if on then Theme.color.goldInk else Theme.color.textDim
		end,
	}
end

return ExtraSwitch
