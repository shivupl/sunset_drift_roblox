--!strict
-- The cash: the coin and the number. Two looks:
-- "pill" (the owner, 2026-12-06, of the coin rounds: "lets do something like
--   this [coin2_A_pill] but with the better looking gold coin like this
--   [round one's struck coin]"): a dark pill with round ends, the gold coin
--   over its left end and a little taller than it, the number upright in
--   cream. The coin was cut out of concept coin/coin_A_endblock.png
--   (assets/generated/ui/coin/coin_gold.png). Every screen's cash (Chrome).
-- "slant": the coin and the number on a slanted dark block (the owner's
--   pick of 2026-11-12, concepts store_passes_A, garage_D and cars_C), the
--   cash until 2026-12-06; the dealership's price still wears it.
-- The number counts to a new value instead of jumping (the spec §6: "Count,
-- don't jump"); the first value shown lands at once.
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

export type Look = "pill" | "slant"

-- The struck gold coin of the pill (see the top of the file).
local COIN = "rbxassetid://101981017536077"
-- The pill's measures as shares of the chip's height (the coin's), off
-- concept coin2_A_pill: pill 126 px tall under a 158 px coin.
local PILL = {
	height = 0.8,
	-- The number's size, of the chip's height.
	text = 0.54,
	-- Space between the coin's edge and the number, and after the number.
	gap = 0.16,
	tail = 0.4,
	-- How see-through the pill is: a little of the sky shows (the concept).
	alpha = 0.12,
}

-- The number's face: the cash's numerals, upright (the pill is not slanted).
local UPRIGHT = Font.new(Theme.type.numberBig.font.Family, Enum.FontWeight.Bold, Enum.FontStyle.Normal)

local function pill(root: Frame, height: number): TextLabel
	local coinS = height
	local barH = math.floor(height * PILL.height)
	local l = Make.list(root, false, -math.floor(coinS / 2))
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	local coin = Make.image(root, "Coin", COIN)
	coin.LayoutOrder = 1
	coin.ZIndex = 2
	coin.Size = UDim2.fromOffset(coinS, coinS)
	local bar = Make.frame(root, "Back", Theme.color.block, PILL.alpha)
	bar.LayoutOrder = 2
	bar.AutomaticSize = Enum.AutomaticSize.X
	bar.Size = UDim2.fromOffset(0, barH)
	Make.corner(bar, Theme.radius.pill)
	Make.pad(bar, 0, math.floor(height * PILL.tail), 0, math.floor(coinS / 2 + height * PILL.gap))
	local number = Make.text(bar, "Amount", "", Theme.type.numberBig, Theme.color.text)
	number.FontFace = UPRIGHT
	number.AutomaticSize = Enum.AutomaticSize.X
	number.Size = UDim2.fromOffset(0, barH)
	number.TextSize = math.floor(height * PILL.text)
	number.TextTruncate = Enum.TextTruncate.None
	return number
end

local function slant(root: Frame, height: number): TextLabel
	local back = Make.slant(root, "Back", height, Theme.color.block, Theme.alpha.block)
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
	return number
end

-- `look` nil: "slant".
function CurrencyChip.new(parent: Instance?, height: number, look: Look?): Chip
	-- Named "Cash": the top row keeps clear of it (TopBar.cashLeft).
	local root = Make.frame(parent, "Cash")
	root.AutomaticSize = Enum.AutomaticSize.X
	root.Size = UDim2.fromOffset(0, height)
	Make.solid(root)
	local number = if look == "pill" then pill(root, height) else slant(root, height)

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
