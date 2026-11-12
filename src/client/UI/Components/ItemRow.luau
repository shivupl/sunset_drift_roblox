--!strict
-- An item as a row of a list: its picture at the leading end, its name, and
-- under the name the one line that is its price or what it is to you (ON
-- CAR, OWNED). ItemCard's twin for a narrow column (the phone garage's
-- "two thumbs" frame, concept garage_C; the owner, 2026-11-12, of that
-- column: "find a way to clean up the right side menu a bit"): the rows are
-- flat, parted by a hairline, with no card, glow or outline of their own,
-- and the picked one is the only block, light with dark words (selection by
-- inversion, docs/ui-direction.md pattern E).
--
-- As a card, a row does not listen for taps: the screen that owns the list
-- tracks the finger and tells it (`press`, `set`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local ItemCard = require(script.Parent:WaitForChild("ItemCard"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local ItemRow = {}

export type Props = {
	width: number,
	height: number,
	name: string,
	tier: string?,
	-- Paints the picture on its tile (opaque).
	draw: (tile: Frame) -> (),
	-- The picture is a ball (a colour) or a banner (a sun strip, a plate, a
	-- car's photo); neither: a square.
	round: boolean?,
	wide: boolean?,
	-- No hairline under it (the list's last row).
	last: boolean?,
}

local K = {
	pad = 8, -- from the row's ends to its picture and its words
	gap = 9, -- between the picture and the words
	-- The picture's height as a share of the row's, and a banner's width as
	-- a multiple of that.
	tile = 0.68,
	banner = 1.7,
	-- The two lines, shares of the row's height: the name over the word.
	nameY = 0.12,
	nameH = 0.42,
	wordY = 0.52,
	wordH = 0.36,
	coin = 0.3, -- the coin's side
}

function ItemRow.new(parent: Instance?, props: Props): ItemCard.Card
	local w, h = props.width, props.height
	local root = Make.frame(parent, "Row")
	root.Size = UDim2.fromOffset(w, h)
	Make.solid(root)
	local scale = Make.scale(root)

	-- The picked row's light block, and the keyboard's ring on it.
	local back = Make.frame(root, "Back", Theme.color.text, 1)
	back.Size = UDim2.fromScale(1, 1)
	Make.corner(back, Theme.radius.sm)
	local ring = Make.stroke(back, Theme.color.text, Theme.stroke.picked, 1)
	local line = Make.frame(root, "Line", Theme.color.line, 0.35)
	line.AnchorPoint = Vector2.new(0, 1)
	line.Position = UDim2.new(0, K.pad, 1, 0)
	line.Size = UDim2.new(1, -2 * K.pad, 0, 1)
	line.Visible = not props.last

	local side = math.floor(h * K.tile)
	local tileW = if props.wide then math.floor(side * K.banner) else side
	local tile = Make.frame(root, "Tile", Color3.new(1, 1, 1), 0)
	tile.AnchorPoint = Vector2.new(0, 0.5)
	tile.Position = UDim2.new(0, K.pad, 0.5, 0)
	tile.Size = UDim2.fromOffset(tileW, side)
	tile.ClipsDescendants = true
	Make.corner(tile, if props.round then Theme.radius.pill else Theme.radius.sm)
	Make.stroke(tile, Color3.new(1, 1, 1), Theme.stroke.hair, 0.75)
	local ok, err = pcall(function(): any
		props.draw(tile)
		return nil
	end)
	if not ok then
		warn(`[ItemRow] drawing {props.name}: {err}`)
	end
	if props.round then
		-- What the item drew inside takes the ball's corners.
		for _, c in tile:GetChildren() do
			if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
				Make.corner(c, Theme.radius.pill)
			end
		end
	end

	local textX = K.pad + tileW + K.gap
	local markW = 0
	if props.tier and TierMark.rank(props.tier) > 1 then
		local size = math.max(10, math.floor(h * 0.24))
		local mark = TierMark.new(root, props.tier, size)
		mark.AnchorPoint = Vector2.new(1, 0.5)
		mark.Position = UDim2.new(1, -K.pad, 0.5, 0)
		markW = size + 6
	end
	local textW = w - textX - K.pad - markW

	local name = Make.text(root, "Name", props.name, Theme.type.label)
	name.Position = UDim2.fromOffset(textX, math.floor(h * K.nameY))
	name.Size = UDim2.fromOffset(textW, math.floor(h * K.nameH))
	name.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = Theme.type.label.size + 1
	cap.MinTextSize = 9
	cap.Parent = name

	local wordH = math.floor(h * K.wordH)
	local wordRow = Make.frame(root, "Word")
	wordRow.Position = UDim2.fromOffset(textX, math.floor(h * K.wordY))
	wordRow.Size = UDim2.fromOffset(textW, wordH)
	Make.list(wordRow, false, 4).VerticalAlignment = Enum.VerticalAlignment.Center
	local coinSize = math.max(10, math.floor(h * K.coin))
	local coin = Make.image(wordRow, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(coinSize, coinSize)
	local word = Make.text(wordRow, "Text", "", Theme.type.number, Theme.color.gold)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, wordH)
	word.TextTruncate = Enum.TextTruncate.None

	local focused = false
	local last: ItemCard.State? = nil
	local function paint()
		local s = last
		if not s then
			return
		end
		local picked = s.picked
		back.BackgroundTransparency = if picked then 0 else 1
		ring.Transparency = if focused and not picked then 0 else 1
		line.Visible = not props.last and not picked
		name.TextColor3 = if picked then Theme.color.ink else Theme.color.text
		local kind = s.wordKind
		wordRow.Visible = kind ~= "none"
		coin.Visible = kind == "price"
		word.Text = if kind == "yours" then `✓ {s.word}` else s.word
		local money = kind == "price" or kind == "other"
		word.FontFace = if money then Theme.type.number.font else Theme.type.small.font
		word.TextSize = math.min(if money then Theme.type.number.size else Theme.type.small.size, wordH)
		-- On the light block gold and green wash out: dark words there.
		word.TextColor3 = if picked then Theme.color.ink
			elseif kind == "yours" then Theme.color.owned
			elseif kind == "note" then Theme.color.textDim
			else Theme.color.gold
		local fade = if s.disabled then Theme.alpha.off else 0
		tile.BackgroundTransparency = fade
		name.TextTransparency = fade
		word.TextTransparency = fade
	end

	return {
		root = root,
		set = function(s: ItemCard.State)
			last = s
			paint()
		end,
		press = function(down: boolean)
			if down then
				Motion.play(scale, Theme.motion.pressDown, { Scale = Theme.pressScale })
			else
				Motion.play(scale, Theme.motion.pressUp, { Scale = 1 })
			end
		end,
		pop = function()
			if Motion.calm() then
				return
			end
			scale.Scale = Theme.pressScale
			Motion.play(scale, Theme.motion.pop, { Scale = 1 })
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return ItemRow
