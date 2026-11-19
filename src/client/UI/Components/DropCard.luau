--!strict
-- A drop's card on the store's TODAY (the owner, 2026-11-18, of the store's
-- reference rounds: "colors should be shown like this [a wet swatch, a line
-- of its rarity's colour along the card's top, the price on a leaning tag],
-- mods/accesories like this [the thing itself: an exhaust tip with its
-- flame] ... also it should indicate somewhere, mod/paint, etc"; concepts
-- store4/today_2_stage_tier and today_6_glass_panel).
--
--   * A colour (a paint, a finish) is a swatch of it laid on wet: the
--     swatch's shape tinted, its shading and its highlights over it
--     (Make.art.swatch*, cut from one grey swatch by tools/concepts/
--     layers.swift), so every paint is the same wet stroke in its colour.
--   * A part is a picture of the part (Make.art.obj*), tinted where the item
--     has a colour of its own; a flame is the tip with its flame over it.
--   * What kind of thing it is stands beside its rarity's mark, top left.
--   * The outline runs from its rarity's colour along the top to the plain
--     hairline; a soft glow of the thing's own colour sits low behind it.
--
-- The same Card as ItemCard's (root, set, press, pop, focus), so a screen
-- can hold either. On TODAY it is never "picked": a tap opens the thing (the
-- store's item sheet), so it only dips under a finger. Where a screen does
-- pick its cards (PLATES), the picked one's outline goes gold; it does not
-- grow.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))
local ItemCard = require(script.Parent:WaitForChild("ItemCard"))

local DropCard = {}

-- A picture laid over a part's own (a flame over its tip), which starts at
-- its left middle: where that root stands in the picture's square and how
-- large it is, as shares; how far it is turned (degrees, clockwise); and its
-- two colours (the outer one, and a smaller copy at its root).
export type Over = { image: string, tint: Color3, core: Color3?, at: Vector2, size: Vector2, turn: number }
export type Props = {
	width: number,
	height: number,
	name: string,
	-- A CaseConfig tier id.
	tier: string?,
	-- PAINT, EXHAUST, FLAME: what kind of thing it is.
	kind: string,
	-- Its own colour: the glow behind it.
	color: Color3,
	-- A colour: the swatch's, and how wet it reads (the highlights' share,
	-- 0 a matte, 1 the wettest).
	swatch: Color3?,
	gloss: number?,
	-- A part: its picture, the colour it is tinted, where it stands in the
	-- picture's square (all of it when nil), and what lies over it.
	object: string?,
	tint: Color3?,
	box: Rect?,
	over: Over?,
	-- Neither: the thing paints itself on a tile (a sun strip's own design).
	draw: ((tile: Frame) -> ())?,
	wide: boolean?,
}

-- Shares of the card's height (off today_2_stage_tier's cards, 125 x 235):
-- the row its mark and kind stand in, the name, the price's tag; and of its
-- width: the tag, the picture.
local K = {
	top = 0.105,
	name = 0.15,
	foot = 0.2,
	tagW = 0.9,
	art = 0.84,
	-- The glow of the thing's own colour: how see-through.
	glow = 0.55,
}

function DropCard.new(parent: Instance?, props: Props): ItemCard.Card
	local w, h = props.width, props.height
	local topH = math.max(14, math.floor(h * K.top))
	local nameH = math.floor(h * K.name)
	local footH = math.floor(h * K.foot)
	local artY = topH + 2
	local artH = h - artY - nameH - footH - 2

	local root = Make.frame(parent, "Card", Color3.new(1, 1, 1), 0)
	root.Size = UDim2.fromOffset(w, h)
	root.ClipsDescendants = true
	Make.solid(root)
	Make.corner(root, Theme.radius.md)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Theme.color.panelHi),
		ColorSequenceKeypoint.new(0.6, Theme.color.panel),
		ColorSequenceKeypoint.new(1, Theme.color.block),
	})
	fall.Parent = root
	local tierColor = if props.tier then TierMark.color(props.tier) else Theme.color.line
	local ranked = props.tier ~= nil and TierMark.rank(props.tier) > 1
	local edge = Make.stroke(root, Color3.new(1, 1, 1), if ranked then Theme.stroke.hair + 0.5 else Theme.stroke.hair, 0.05)
	local run = Instance.new("UIGradient")
	run.Rotation = 90
	run.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, if ranked then tierColor else Theme.color.line:Lerp(Theme.color.text, 0.25)),
		ColorSequenceKeypoint.new(0.3, Theme.color.line),
		ColorSequenceKeypoint.new(1, Theme.color.line),
	})
	run.Parent = edge
	local scale = Make.scale(root)

	-- The thing's own colour, low behind it. A colour too dark to glow on
	-- the dusk (a black, a limo tint) glows as its rarity's instead.
	local _, _, value = props.color:ToHSV()
	local glow = Make.image(root, "Glow", Make.art.spot, if value < 0.25 then tierColor else props.color, K.glow)
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.fromOffset(w / 2, artY + artH * 0.62)
	glow.Size = UDim2.fromOffset(w * 1.5, artH * 1.25)

	-- Its mark and what kind of thing it is.
	local markSize = math.max(9, math.floor(topH * 0.72))
	local x = 6
	if props.tier and ranked then
		local mark = TierMark.new(root, props.tier, markSize)
		mark.AnchorPoint = Vector2.new(0, 0.5)
		mark.Position = UDim2.fromOffset(x, 3 + topH / 2)
		x += markSize + 4
	end
	local kind = Make.text(root, "Kind", props.kind, Theme.type.label, Theme.color.textDim)
	kind.AnchorPoint = Vector2.new(0, 0.5)
	kind.Position = UDim2.fromOffset(x, 3 + topH / 2)
	kind.Size = UDim2.fromOffset(w - x - 6, topH)
	kind.TextScaled = true
	local kindCap = Instance.new("UITextSizeConstraint")
	kindCap.MaxTextSize = math.max(9, math.floor(topH * 0.68))
	kindCap.MinTextSize = 7
	kindCap.Parent = kind

	local star = Make.text(root, "Star", "★", Theme.type.title, Theme.color.gold)
	star.AnchorPoint = Vector2.new(1, 0)
	star.Position = UDim2.new(1, -4, 0, 1)
	star.Size = UDim2.fromOffset(topH + 2, topH + 2)
	star.TextSize = topH
	star.TextXAlignment = Enum.TextXAlignment.Center
	star.Visible = false

	-- The picture.
	local side = math.floor(math.min(artH, w * K.art))
	local art = Make.frame(root, "Art")
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromOffset(w / 2, artY + artH / 2)
	art.Size = UDim2.fromOffset(side, side)
	local function layer(name: string, image: string, color: Color3?, alpha: number?): ImageLabel
		local l = Make.image(art, name, image, color, alpha)
		l.Size = UDim2.fromScale(1, 1)
		l.ScaleType = Enum.ScaleType.Fit
		return l
	end
	local swatch, object = props.swatch, props.object
	if swatch then
		layer("Base", Make.art.swatchBase, swatch)
		layer("Shade", Make.art.swatchLo, Color3.new(0, 0, 0))
		layer("Wet", Make.art.swatchHi, Color3.new(1, 1, 1), 1 - math.clamp(props.gloss or 1, 0, 1))
	elseif object then
		local o = layer("Object", object, props.tint)
		local box = props.box
		if box then
			o.Position = UDim2.fromScale(box.Min.X, box.Min.Y)
			o.Size = UDim2.fromScale(box.Width, box.Height)
		end
		local over = props.over
		if over then
			-- (A GuiObject turns about its middle: the middle is placed so
			-- the picture's root stays where `at` says.)
			local turn = math.rad(over.turn)
			local function flame(name: string, color: Color3, grow: number)
				local f = Make.image(art, name, over.image, color)
				f.ScaleType = Enum.ScaleType.Stretch
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				local fw, fh = over.size.X * grow, over.size.Y * grow
				f.Position = UDim2.fromScale(over.at.X + fw / 2 * math.cos(turn), over.at.Y + fw / 2 * math.sin(turn))
				f.Size = UDim2.fromScale(fw, fh)
				f.Rotation = over.turn
			end
			flame("Over", over.tint, 1)
			if over.core then
				flame("Core", over.core, 0.6)
			end
		end
	elseif props.draw then
		local tile = Make.frame(art, "Tile", Color3.new(1, 1, 1), 0)
		tile.AnchorPoint = Vector2.new(0.5, 0.5)
		tile.Position = UDim2.fromScale(0.5, 0.5)
		tile.Size = if props.wide then UDim2.new(1, 0, 0.42, 0) else UDim2.fromScale(0.8, 0.8)
		tile.ClipsDescendants = true
		Make.corner(tile, Theme.radius.sm)
		Make.stroke(tile, Color3.new(1, 1, 1), Theme.stroke.hair, 0.75)
		local draw = props.draw
		local ok, err = pcall(function(): any
			draw(tile)
			return nil
		end)
		if not ok then
			warn(`[DropCard] drawing {props.name}: {err}`)
		end
	end

	local name = Make.text(root, "Name", props.name, Theme.type.label)
	name.AnchorPoint = Vector2.new(0.5, 0.5)
	name.Position = UDim2.fromOffset(w / 2, h - footH - nameH / 2)
	name.Size = UDim2.fromOffset(w - 10, math.min(nameH, Theme.type.label.size + 4))
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextScaled = true
	-- A long name shrinks to fit, it is never cut (MIDNIGHT PURPLE read
	-- "MIDNIGHT..." on a narrow card: the owner's phone, 2026-11-19).
	name.TextTruncate = Enum.TextTruncate.None
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = Theme.type.label.size
	cap.MinTextSize = 6
	cap.Parent = name

	-- The price: a dark leaning tag on the card's foot. (Its row is the
	-- tag's sibling, never its child: a child of a slanted block stretches.)
	local tagH = footH - 3
	local tagW = math.floor(w * K.tagW)
	local tag = Make.frame(root, "Price")
	tag.AnchorPoint = Vector2.new(0.5, 1)
	tag.Position = UDim2.new(0.5, 0, 1, -3)
	tag.Size = UDim2.fromOffset(tagW, tagH)
	local back = Make.slant(tag, "Back", tagH, Theme.color.ground, 0.25)
	back.Size = UDim2.fromScale(1, 1)
	local row = Make.frame(tag, "Row")
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, tagH)
	Make.list(row, false, 4)
	local coinSize = math.floor(tagH * 0.62)
	local coin = Make.image(row, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(coinSize, coinSize)
	local word = Make.text(row, "Word", "", Theme.type.number, Theme.color.gold)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, tagH)
	word.TextTruncate = Enum.TextTruncate.None
	local priceSize = math.min(Theme.type.number.size, math.floor(tagH * 0.62))

	-- A keyboard's ring round it, or (where a screen does pick its cards:
	-- the store's PLATES) the picked one's gold outline.
	local focused, picked = false, false
	local function ring()
		local lit = focused or picked
		edge.Thickness = if lit then Theme.stroke.picked else (if ranked then Theme.stroke.hair + 0.5 else Theme.stroke.hair)
		edge.Color = if focused then Theme.color.text elseif picked then Theme.color.gold else Color3.new(1, 1, 1)
		run.Enabled = not lit
	end

	return {
		root = root,
		set = function(s: ItemCard.State)
			local k = s.wordKind
			tag.Visible = k ~= "none"
			coin.Visible = k == "price"
			word.Text = if k == "yours" then `✓ {s.word}` else s.word
			word.FontFace = if k == "price" or k == "other" then Theme.type.number.font else Theme.type.small.font
			word.TextSize = if k == "price" or k == "other" then priceSize else math.min(Theme.type.small.size, priceSize)
			word.TextColor3 = if k == "yours" then Theme.color.owned elseif k == "note" then Theme.color.textDim else Theme.color.gold
			star.Visible = s.starred == true
			if s.picked ~= picked then
				picked = s.picked
				ring()
			end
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
			ring()
		end,
	}
end

return DropCard
