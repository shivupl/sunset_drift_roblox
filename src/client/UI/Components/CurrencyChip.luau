--!strict
-- The cash: the coin and the number, on a slanted dark block (the owner's
-- pick of 2026-11-12, concepts store_passes_A, garage_D and cars_C; it was a
-- round pill). The number counts to a new value instead of jumping (the
-- spec §6: "Count, don't jump"); the first value shown lands at once.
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
	-- Named "Cash": the top row keeps clear of it (TopBar.cashLeft).
	local root = Make.frame(parent, "Cash")
	root.AutomaticSize = Enum.AutomaticSize.X
	root.Size = UDim2.fromOffset(0, height)
	Make.solid(root)
	local back = Make.slant(root, "Back", height, Theme.color.ground:Lerp(Theme.color.panel, 0.6), 0.04)
	back.Size = UDim2.fromScale(1, 1)
	local row = Make.frame(root, "Row")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, height)
	local lean = Make.lean(height)
	Make.pad(row, 0, lean + 8, 0, lean + 2)
	Make.list(row, false, 6)
	local coin = Make.image(row, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	-- The concept's coin is 60 of the block's 84.
	local coinS = math.floor(height * 0.72)
	coin.Size = UDim2.fromOffset(coinS, coinS)
	local number = Make.text(row, "Amount", "", Theme.type.numberBig, Theme.color.gold)
	number.LayoutOrder = 2
	number.AutomaticSize = Enum.AutomaticSize.X
	number.Size = UDim2.fromOffset(0, height)
	number.TextSize = math.floor(height * 0.56)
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
