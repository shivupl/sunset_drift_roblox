--!strict
-- The cash: the coin and the number, in a chip. The number counts to a new
-- value instead of jumping (the spec §6: "Count, don't jump"); the first
-- value shown lands at once.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))

local CurrencyChip = {}

export type Chip = {
	root: Frame,
	-- `instant`: no count (the screen has just opened).
	set: (amount: number, instant: boolean?) -> (),
}

function CurrencyChip.new(parent: Instance?, height: number): Chip
	local root = Make.frame(parent, "Cash", Theme.color.ground, Theme.alpha.panel)
	root.AutomaticSize = Enum.AutomaticSize.X
	root.Size = UDim2.fromOffset(0, height)
	Make.corner(root, Theme.radius.pill)
	Make.stroke(root, Theme.color.gold, Theme.stroke.hair, 0.45)
	Make.pad(root, 0, math.floor(height * 0.4), 0, 3)
	Make.list(root, false, 6)
	local coin = Make.image(root, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(height - 6, height - 6)
	local number = Make.text(root, "Amount", "", Theme.type.numberBig, Theme.color.gold)
	number.LayoutOrder = 2
	number.AutomaticSize = Enum.AutomaticSize.X
	number.Size = UDim2.fromOffset(0, height)
	number.TextSize = math.min(Theme.type.numberBig.size, math.floor(height * 0.62))
	number.TextTruncate = Enum.TextTruncate.None

	local shown: number? = nil
	local stop: (() -> ())? = nil
	return {
		root = root,
		set = function(amount: number, instant: boolean?)
			local s = stop
			if s then
				s()
				stop = nil
			end
			local from = shown
			shown = amount
			if from == nil or instant then
				number.Text = Make.money(amount)
				return
			end
			stop = Motion.count(from, amount, function(n: number)
				number.Text = Make.money(n)
			end)
		end,
	}
end

return CurrencyChip
