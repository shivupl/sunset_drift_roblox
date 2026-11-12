--!strict
-- A poster: the store's big card (docs/ui-direction.md pattern G, from the
-- store references: a card the size of a poster, its art large, a small
-- label and a big title at the top, a strip along its foot with the name's
-- price). The week's set, the free case, a pass. The thing's colour washes
-- down from its top corner; a rarity, when it has one, shows as its mark.
-- Picked, the foot strip turns to a light block with dark words and the
-- card steps out a little (pattern E). Like ItemCard it does not listen for
-- taps itself: the screen that owns it tracks the finger (`press`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local ItemCard = require(script.Parent:WaitForChild("ItemCard"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local PosterCard = {}

export type Props = {
	width: number,
	height: number,
	-- Small, over the title: SET, DAILY CASE, PASS.
	label: string,
	title: string,
	-- The thing's colour, washed in from the top corner.
	color: Color3,
	tier: string?,
	-- Draws the art into `holder` (it fills the card's middle).
	art: (holder: Frame) -> (),
	-- Lines listed under the title (a pass's perks), each with a tick.
	lines: { string }?,
	-- A chip beside the price (a set's saving: -35%).
	chip: string?,
	rtl: boolean?,
}
export type State = {
	picked: boolean,
	word: string,
	wordKind: ItemCard.WordKind,
	-- Under the title in gold: ENDS IN 1d 5h.
	clock: string?,
}
export type Poster = {
	root: Frame,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	pop: () -> (),
	focus: (on: boolean) -> (),
}

local DARK_VALUE = 0.22

function PosterCard.new(parent: Instance?, props: Props): Poster
	local w, h = props.width, props.height
	local rtl = props.rtl == true
	local pad = math.max(10, math.floor(math.min(w, h) * 0.07))
	local footH = math.max(26, math.floor(h * 0.16))
	local titleSize = math.clamp(math.floor(h * 0.13), 14, 30)

	local root = Make.frame(parent, "Poster", Color3.new(1, 1, 1), 0)
	root.Size = UDim2.fromOffset(w, h)
	root.ClipsDescendants = true
	Make.solid(root)
	Make.corner(root, Theme.radius.lg)
	-- The wash: the thing's colour in the top corner, into the panel. A
	-- colour too dark to show on the dusk (a black, a limo tint) washes as
	-- the panel's lighter step instead, so the card is not a hole.
	local color = props.color
	local _, _, value = color:ToHSV()
	if value < DARK_VALUE then
		color = Theme.color.line
	end
	local wash = Instance.new("UIGradient")
	wash.Rotation = if rtl then 118 else 62
	wash.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, color:Lerp(Theme.color.panel, 0.35)),
		ColorSequenceKeypoint.new(0.55, Theme.color.panel:Lerp(color, 0.1)),
		ColorSequenceKeypoint.new(1, Theme.color.panel),
	})
	wash.Parent = root
	local edge = Make.stroke(root, Theme.color.line, Theme.stroke.hair, 0.2)
	local scale = Make.scale(root)

	local align = if rtl then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
	local label = Make.text(root, "Label", props.label, Theme.type.label, Theme.color.textDim)
	label.Position = UDim2.fromOffset(pad, pad - 2)
	label.Size = UDim2.new(1, -2 * pad, 0, 14)
	label.TextXAlignment = align
	local title = Make.text(root, "Title", props.title, Theme.type.hero)
	title.TextSize = titleSize
	-- Without a label the title takes its place.
	local labelH = if props.label == "" then 0 else 12
	title.Position = UDim2.fromOffset(pad, pad + labelH)
	title.Size = UDim2.new(1, -2 * pad, 0, titleSize + 6)
	title.TextXAlignment = align
	local clock = Make.text(root, "Clock", "", Theme.type.label, Theme.color.gold)
	clock.Position = UDim2.fromOffset(pad, pad + labelH + 6 + titleSize)
	clock.Size = UDim2.new(1, -2 * pad, 0, 14)
	clock.TextXAlignment = align

	if props.tier and TierMark.rank(props.tier) > 1 then
		local mark = TierMark.new(root, props.tier, 14)
		mark.AnchorPoint = Vector2.new(if rtl then 0 else 1, 0)
		mark.Position = UDim2.new(if rtl then 0 else 1, if rtl then pad else -pad, 0, pad)
	end

	-- The middle: the art, or the lines. Under the title on a tall poster;
	-- on a wide one (the week's set, the case) beside the words, as tall as
	-- the card over its foot: under the title it was a sliver on a phone
	-- (seen 2026-11-11).
	local lines = props.lines
	local wide = w >= h * 1.5 and not (lines and #lines > 0)
	local top = pad + labelH + 24 + titleSize
	local middle = Make.frame(root, "Art")
	if wide then
		local artW = math.floor(w * 0.5) - pad
		middle.Position = UDim2.fromOffset(if rtl then pad else w - pad - artW, pad)
		middle.Size = UDim2.fromOffset(artW, h - footH - pad - 4)
		-- The words keep to their half.
		for _, t in { label, title, clock } do
			t.Size = UDim2.new(0.5, -pad, 0, t.Size.Y.Offset)
			if rtl then
				t.Position = UDim2.new(0.5, 0, 0, t.Position.Y.Offset)
			end
		end
	else
		middle.Position = UDim2.fromOffset(pad, top)
		middle.Size = UDim2.new(1, -2 * pad, 1, -(top + footH + 6))
	end
	if lines and #lines > 0 then
		Make.list(middle, true, 6)
		for i, line in lines do
			local row = Make.frame(middle, `Line{i}`)
			row.LayoutOrder = i
			row.Size = UDim2.new(1, 0, 0, 18)
			local tick = Make.text(row, "Tick", "✓", Theme.type.label, Theme.color.owned)
			tick.Size = UDim2.new(0, 16, 1, 0)
			tick.Position = UDim2.fromOffset(if rtl then 0 else 0, 0)
			local words = Make.text(row, "Words", line, Theme.type.body)
			words.Position = UDim2.fromOffset(18, 0)
			words.Size = UDim2.new(1, -18, 1, 0)
			words.TextXAlignment = align
		end
	else
		local ok, err = pcall(function(): any
			props.art(middle)
			return nil
		end)
		if not ok then
			warn(`[PosterCard] drawing {props.title}: {err}`)
		end
	end

	-- The foot: the name's price (or what it is to you), a chip beside it.
	-- Its fill is a rounded block taller than the foot, cut off square at the
	-- foot's top: so the strip's bottom corners follow the card's (a square
	-- strip stuck out past them, plain once the picked one turned light: the
	-- owner's phone, 2026-11-12; Roblox does not clip to a rounded corner).
	local footBox = Make.frame(root, "Foot")
	footBox.AnchorPoint = Vector2.new(0, 1)
	footBox.Position = UDim2.fromScale(0, 1)
	footBox.Size = UDim2.new(1, 0, 0, footH)
	footBox.ClipsDescendants = true
	local foot = Make.frame(footBox, "Fill", Theme.color.ground, 0.35)
	foot.Position = UDim2.fromOffset(0, -Theme.radius.lg)
	foot.Size = UDim2.new(1, 0, 1, Theme.radius.lg)
	Make.corner(foot, Theme.radius.lg)
	local row = Make.frame(footBox, "Row")
	row.AnchorPoint = Vector2.new(if rtl then 1 else 0, 0.5)
	row.Position = UDim2.new(if rtl then 1 else 0, if rtl then -pad else pad, 0.5, 0)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, footH)
	Make.list(row, false, 6, rtl)
	local coinSize = math.floor(footH * 0.6)
	local coin = Make.image(row, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(coinSize, coinSize)
	local word = Make.text(row, "Word", "", Theme.type.number, Theme.color.gold)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, footH)
	word.TextTruncate = Enum.TextTruncate.None
	local chip: TextLabel? = nil
	if props.chip and props.chip ~= "" then
		local c = Make.text(row, "Chip", props.chip, Theme.type.label, Theme.color.goldInk)
		c.LayoutOrder = 3
		c.BackgroundColor3 = Theme.color.gold
		c.BackgroundTransparency = 0
		c.AutomaticSize = Enum.AutomaticSize.X
		c.Size = UDim2.fromOffset(0, math.floor(footH * 0.62))
		c.TextTruncate = Enum.TextTruncate.None
		Make.corner(c, Theme.radius.sm)
		Make.pad(c, 0, 6, 0, 6)
		chip = c
	end

	local focused = false
	local wasPicked = false
	local last: State? = nil
	local function paint()
		local st = last
		if not st then
			return
		end
		local picked = st.picked
		foot.BackgroundColor3 = if picked then Theme.color.text else Theme.color.ground
		foot.BackgroundTransparency = if picked then 0 else 0.35
		edge.Color = if focused then Theme.color.text elseif picked then Theme.color.gold else Theme.color.line
		edge.Thickness = if picked or focused then Theme.stroke.picked else Theme.stroke.hair
		edge.Transparency = if picked or focused then 0 else 0.2
		local kind = st.wordKind
		coin.Visible = kind == "price"
		word.Text = if kind == "yours" then `✓ {st.word}` else st.word
		word.TextColor3 = if kind == "yours" then Theme.color.owned
			elseif picked then Theme.color.ink
			elseif kind == "note" then Theme.color.textDim
			else Theme.color.gold
		local c = chip
		if c then
			c.Visible = kind ~= "yours"
		end
		clock.Text = st.clock or ""
	end

	return {
		root = root,
		set = function(st: State)
			last = st
			paint()
			if st.picked ~= wasPicked then
				wasPicked = st.picked
				Motion.play(scale, Theme.motion.pick, { Scale = if st.picked then 1 + (Theme.pickScale - 1) / 2 else 1 })
			end
		end,
		press = function(down: boolean)
			local rest = if wasPicked then 1 + (Theme.pickScale - 1) / 2 else 1
			if down then
				Motion.play(scale, Theme.motion.pressDown, { Scale = rest * Theme.pressScale })
			else
				Motion.play(scale, Theme.motion.pressUp, { Scale = rest })
			end
		end,
		pop = function()
			if Motion.calm() then
				return
			end
			local rest = if wasPicked then 1 + (Theme.pickScale - 1) / 2 else 1
			scale.Scale = rest * Theme.pressScale
			Motion.play(scale, Theme.motion.pop, { Scale = rest })
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return PosterCard
