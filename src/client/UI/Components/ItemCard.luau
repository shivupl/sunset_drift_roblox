--!strict
-- An item's card: its picture on a soft glow of its rarity's colour, its
-- name, and one line under it that is either its price or what it is to you
-- (ON CAR, OWNED). The picked card's name strip turns to a light block with
-- dark words and the card steps out a little (docs/ui-direction.md pattern
-- E, selection by inversion). A card does not listen for taps itself: on a
-- phone a button in a scrolling row swallows the drag, so the screen that
-- owns the row tracks the finger and tells the card (`press`, `set`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))
local ItemPicture = require(script.Parent:WaitForChild("ItemPicture"))
local Prize = require(script.Parent:WaitForChild("Prize"))
local CardLooks = require(script.Parent:WaitForChild("CardLooks"))
local CarTiles = require(script.Parent:WaitForChild("CarTiles"))
local ClassMark = require(script.Parent:WaitForChild("ClassMark"))

local ItemCard = {}

-- What the line under the name is: a cash price (with the coin), a price
-- in another money (as written), "yours" (green tick), a plain note, or
-- nothing.
export type WordKind = "price" | "other" | "yours" | "note" | "none"
export type State = {
	picked: boolean,
	disabled: boolean,
	word: string,
	wordKind: WordKind,
	-- On your wishlist: a gold star in its top corner.
	starred: boolean?,
	-- The foot leads somewhere (VIP PACK, to the pack's showroom): these
	-- words in ink on a strip of gold foil, in place of `word`.
	link: string?,
}
export type Props = {
	width: number,
	height: number,
	name: string,
	-- A CaseConfig tier id, or nil for a thing with no rarity (a car, a plate).
	tier: string?,
	-- Paints the picture on its tile (opaque, square unless `wide`).
	draw: (tile: Frame) -> (),
	-- The picture is a ball (a colour), a banner (wide), or a photo that
	-- fills the tile's width (`image`).
	round: boolean?,
	wide: boolean?,
	image: string?,
	-- The picture is a brush stroke of this colour (a paint's swatch on the
	-- store's TODAY: concept store_today_D), in place of `draw`.
	stroke: Color3?,
	-- Picked, the card does not grow (a tight grid: grown, it ran over its
	-- neighbours and the grid's edge on the owner's phone, 2026-11-12).
	still: boolean?,
	-- The picture fills the art's room (a car's photo in the garage's grid).
	big: boolean?,
	-- Its outline runs from sand gold along the top to the plain hairline
	-- (the store's TODAY, concept store_today_push_H).
	rim: boolean?,
	-- Its picture the store's way (ItemPicture: a wet swatch of a colour, the
	-- part itself), in place of `draw` (the garage's "tiles" frame; the
	-- owner, 2026-11-27: "for the images and whatnot for each of the items -
	-- do it like you did for the store item").
	picture: ItemPicture.Picture?,
	-- A colour as a swatch and nothing else (the garage's "tiles" frame,
	-- concept garage11 F; the owner, 2026-11-27: "implement the right side
	-- like this"): no name, the picture fills the card down to its foot,
	-- which carries the price alone, or a tick alone on what is yours; the
	-- picked one's edge is the light block's colour.
	bare: boolean?,
	-- Optional crisp top-right badge (e.g. FWD/RWD/AWD on car cards, KSA/DUBAI
	-- on plate cards).
	chip: string?,
	-- Plate art: fills ~88% of card width at true 2.15:1 GCC proportions, no
	-- tile background or white stroke.
	plate: boolean?,
	-- Painted cutout car with lifted ground shadow (Make.painted) over a soft
	-- warm sunset glow, replacing the flat grey photo box.
	paintedCar: Make.Painted?,
	-- The chip's words' colour (nil: sand gold).
	chipTone: Color3?,
	-- No line under the name at all: the picture takes its room (a car's
	-- card in the garage, which has no price and no word).
	footless: boolean?,
	-- The words under the name that are not a price (ON CAR, OWNED, a note)
	-- in the label's letters at this size; nil: the small body letters
	-- (Theme.type.small), as the store has them.
	wordSize: number?,
	-- The name's largest size (nil: the label's 14), its strip as much taller
	-- as it needs; the price and the words under it are then `wordSize` too.
	-- (The garage; the owner, 2026-12-25: "why is the text so small for the
	-- car names, this is actually the same for all things in custom shop".)
	nameSize: number?,
	-- A car's class (Shop.carClass, or "pack"): its metal, dimmed, behind the
	-- car, and its mark in the corner (CarTiles.soft).
	class: string?,
	-- Only a pack has it: that pack's name (VIP). The card is the packs' foil
	-- (Prize) in place of its tier's ground, with the name on a gold plate
	-- where the tier's mark stands (the owner, 2026-12-23: "for the
	-- 'exclusive items' in the garage selector - make sure they are also a
	-- bit different").
	only: string?,
	-- A pack's own card in one of the two looks kept for later (CardLooks:
	-- "holo", "bar"); nil, as everywhere now: the foil.
	vipLook: string?,
	-- The picked card's outline (nil: sand gold).
	pickTone: Color3?,
}
export type Card = {
	root: Frame,
	-- The line under the name, for a screen that takes a tap on it apart
	-- from the card's (State.link).
	foot: Frame?,
	set: (s: State) -> (),
	press: (down: boolean) -> (),
	-- It has just been fitted or bought: it jumps and settles.
	pop: () -> (),
	-- A keyboard's ring round it.
	focus: (on: boolean) -> (),
}

-- A bare card (Props.bare): its foot's share of the card, the margin round
-- its swatch, its price's size (16 did not fit "10,000" beside its coin in a
-- card three across on a phone) and its tick's.
local BARE = { foot = 0.3, inset = 4, price = 14, tick = 18 }
-- A picture's square (Props.picture) as a share of the art's height (at
-- 1.08 a tyre's top touched the card's edge and a swatch's foot ran under
-- the picked card's name: the emulator, 2026-11-27); and the veil over it
-- while its item is off (the card's own colour, this see-through: a picture
-- is several images and has no one transparency to fade).
local PICTURE_SHARE = 0.98
local PICTURE_VEIL = 0.45
-- The name's strip as a share of the card's height: the label's letters, and
-- the garage's larger ones (Props.nameSize).
local NAME = { strip = 0.2, large = 0.23 }

function ItemCard.new(parent: Instance?, props: Props): Card
	local w, h = props.width, props.height
	local bare = props.bare == true
	-- A bare card's foot is taller: a coin and a price must read in it alone.
	local footH = if props.footless then 0 else math.floor(h * (if bare then BARE.foot else 0.2))
	local nameH = if bare then 0 else math.floor(h * (if props.nameSize then NAME.large else NAME.strip))
	local artH = h - footH - nameH

	local root = Make.frame(parent, "Card", Theme.color.panelHi, 0)
	root.Size = UDim2.fromOffset(w, h)
	root.ClipsDescendants = true
	Make.solid(root)
	Make.corner(root, Theme.radius.md)

	-- A look kept for later (CardLooks) draws what is behind the picture;
	-- the foil and a tier's ground are drawn below.
	local only = if bare then nil else props.only
	local dress: CardLooks.Dress? = nil
	if only and props.vipLook then
		dress = CardLooks.vip(props.vipLook, root, w, artH, nameH)
	end

	local line = if props.class then CarTiles.soft(root, props.class, w, artH) else nil
	local edge = Make.stroke(root, line or Theme.color.line, Theme.stroke.hair, 0.2)
	local rim: UIGradient? = nil
	if props.rim then
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Theme.color.gold),
			ColorSequenceKeypoint.new(0.45, Theme.color.line),
			ColorSequenceKeypoint.new(1, Theme.color.line),
		})
		run.Parent = edge
		rim = run
	end
	local scale = Make.scale(root)

	-- The ground, by tier (Theme.tierCard) or the packs' foil, then the
	-- light behind the picture (the spec §10.3) and a legendary's rays.
	local tierColor = if props.tier then TierMark.color(props.tier) elseif props.paintedCar then Theme.color.gold else Theme.color.line
	local worn = if props.tier and not bare and not only and not dress then Theme.tierCard[props.tier] else nil
	local ground = if worn then worn.ground else nil
	if ground or (only and not dress) then
		local face = Make.frame(root, "Ground", Color3.new(1, 1, 1), 0)
		face.Size = UDim2.fromScale(1, 1)
		Make.corner(face, Theme.radius.md)
		if ground then
			local fall = Instance.new("UIGradient")
			fall.Rotation = 90
			fall.Color = ground
			fall.Parent = face
		else
			Prize.foil(face)
		end
	end
	local rays = if dress then 1 elseif only then 0.45 elseif worn then worn.rays else 1
	if rays < 1 then
		-- (Down to the foot's band: cut at the name's strip, their end showed
		-- as a line across the card.)
		local window = Make.frame(root, "Light")
		window.Size = UDim2.fromOffset(w, artH + nameH)
		window.ClipsDescendants = true
		Shine.burst(window, w / 2, artH / 2, math.min(w, artH) * 0.72, 4, rays, Theme.tierRaySeconds)
	end
	local glow = Make.image(root, "Glow", Make.art.spot, (if worn and worn.light then worn.light else tierColor), if props.tier then (Theme.tierGlow[props.tier] or 0.45) elseif props.paintedCar then 0.62 else 0.8)
	glow.Visible = not bare and not only and not dress and not line
	glow.AnchorPoint = Vector2.new(0.5, 0.5)
	glow.Position = UDim2.new(0.5, 0, 0, artH / 2)
	-- (On a ground of its own the light is the picture's, not the card's.)
	glow.Size = if ground then UDim2.fromOffset(w * 0.95, artH * 1.05) else UDim2.fromOffset(w * 1.5, artH * 1.7)

	-- The outline's colours, and the light that runs round it.
	local rimColors = if dress then dress.rim elseif only then Prize.RIM elseif worn then worn.rim else nil
	local rimSeconds = if dress then dress.rimSeconds elseif only then Prize.RIM_SECONDS elseif worn then worn.rimSeconds else 0
	if rimColors and not rim then
		local run = Instance.new("UIGradient")
		run.Rotation = 90
		run.Color = rimColors
		run.Parent = edge
		rim = run
		CardLooks.round(run, rimSeconds)
	end

	local veil: Frame? = nil
	local tile = Make.frame(root, "Tile", Color3.new(1, 1, 1), 0)
	tile.AnchorPoint = Vector2.new(0.5, 0.5)
	tile.Position = UDim2.new(0.5, 0, 0, artH / 2)
	tile.ClipsDescendants = true
	local side = math.floor(artH * 0.72)
	if props.paintedCar then
		-- Painted cutout car with its real ground shadow, floating cleanly over
		-- the warm dusk stage glow (no flat grey box).
		tile.BackgroundTransparency = 1
		tile.ClipsDescendants = false
		local pCar = props.paintedCar
		local aspect = pCar.size.X / math.max(pCar.size.Y, 1)
		local maxW = w - 14
		local maxH = artH - 6
		local cw = math.min(maxW, math.floor(maxH * aspect))
		local ch = math.floor(cw / aspect)
		tile.Size = UDim2.fromOffset(cw, ch)
		tile.Position = UDim2.new(0.5, 0, 0, math.floor(artH * 0.54))
		local sb = pCar.shadowBox
		local sh = Make.image(tile, "Shadow", pCar.shadow, Color3.new(0, 0, 0), 0.35)
		sh.Position = UDim2.fromScale(sb.x, sb.y)
		sh.Size = UDim2.fromScale(sb.w, sb.h)
		sh.ScaleType = Enum.ScaleType.Stretch
		local carImg = Make.image(tile, "Car", pCar.image)
		carImg.Size = UDim2.fromScale(1, 1)
		carImg.ScaleType = Enum.ScaleType.Fit
		carImg.ZIndex = 2
	elseif props.plate then
		-- GCC license plate: fills ~88% of card width at true ~2.15:1 plate
		-- aspect ratio, bare with no grey frame or white stroke around it.
		tile.BackgroundTransparency = 1
		tile.ClipsDescendants = false
		local maxW = math.floor(w * 0.86)
		local maxH = math.max(artH - 10, 18)
		local pw = math.min(maxW, math.floor(maxH * 2.15))
		local ph = math.max(math.floor(pw / 2.15), 16)
		tile.Size = UDim2.fromOffset(pw, ph)
		local ok, err = pcall(function(): any
			props.draw(tile)
			return nil
		end)
		if not ok then
			warn(`[ItemCard] drawing plate {props.name}: {err}`)
		end
	elseif props.image then
		tile.BackgroundTransparency = 1
		tile.Size = UDim2.fromOffset(w - 8, artH - 6)
		local photo = Make.image(tile, "Photo", props.image)
		photo.Size = UDim2.fromScale(1, 1)
		photo.ScaleType = Enum.ScaleType.Fit
	elseif props.picture then
		-- A square as tall as the art's room (a hand's breadth off the card's
		-- sides), bare: the picture is its own shape.
		tile.BackgroundTransparency = 1
		tile.ClipsDescendants = false
		local s = math.floor(math.min(artH * PICTURE_SHARE, w - 8))
		tile.Size = UDim2.fromOffset(s, s)
		ItemPicture.paint(tile, props.picture)
		local off = Make.frame(tile, "Veil", Theme.color.panelHi, PICTURE_VEIL)
		off.Size = UDim2.fromScale(1, 1)
		off.ZIndex = 2
		off.Visible = false
		veil = off
	elseif props.stroke then
		tile.BackgroundTransparency = 1
		local s = math.floor(math.min(artH * 0.92, w - 12))
		tile.Size = UDim2.fromOffset(s, s)
		local swatch = Make.image(tile, "Stroke", Make.art.stroke, props.stroke)
		swatch.Size = UDim2.fromScale(1, 1)
		swatch.ScaleType = Enum.ScaleType.Fit
	else
		-- A bare ball (round): as big a circle as the swatch's room holds.
		local ball = math.min(w - 2 * BARE.inset, artH - BARE.inset)
		tile.Size = if bare and props.round then UDim2.fromOffset(ball, ball)
			elseif bare then UDim2.fromOffset(w - 2 * BARE.inset, artH - BARE.inset)
			elseif props.big then UDim2.fromOffset(w - 12, artH - 8)
			elseif props.wide then UDim2.fromOffset(math.min(w - 14, math.floor(side * 1.7)), math.floor(side * 0.62))
			else UDim2.fromOffset(side, side)
		if bare then
			-- From the card's top edge, the same margin as at its sides.
			tile.Position = UDim2.new(0.5, 0, 0, BARE.inset + (artH - BARE.inset) / 2)
		end
		Make.corner(tile, if props.round then Theme.radius.pill else Theme.radius.sm)
		Make.stroke(tile, Color3.new(1, 1, 1), Theme.stroke.hair, 0.75)
		local ok, err = pcall(function(): any
			props.draw(tile)
			return nil
		end)
		if not ok then
			warn(`[ItemCard] drawing {props.name}: {err}`)
		end
		if props.round or bare then
			-- What the item drew inside takes the ball's corners (a bare
			-- card's swatch: its tile's).
			for _, c in tile:GetChildren() do
				if c:IsA("Frame") and not c:FindFirstChildOfClass("UICorner") then
					Make.corner(c, if props.round then Theme.radius.pill else Theme.radius.sm)
				end
			end
		end
	end

	-- (The picture never moves: a legendary's and a pack's rose and settled
	-- until 2026-12-23, when the owner asked: "make sure the items in the
	-- boxes dont acutally move/wiggle".)

	-- Its mark, on a dark disc so it reads on its own colour, or the pack's
	-- name on its gold plate.
	if only then
		local plate = Prize.plate(root, only, math.max(13, math.floor(h * 0.13)))
		-- (Top right: a flame's pipe stands in the top left.)
		local at = if dress then dress.plateY else 5
		plate.AnchorPoint = Vector2.new(1, 0)
		plate.Position = UDim2.new(1, -at, 0, at)
		plate.ZIndex = 3
	elseif props.tier and TierMark.rank(props.tier) > 1 then
		local mark = TierMark.badge(root, props.tier, math.max(14, math.floor(h * 0.15)))
		mark.Position = UDim2.fromOffset(4, 4)
		mark.ZIndex = 3
	end

	if props.class and line then
		-- (The dealership's mark, on the disc a tier's stands on.)
		local size = math.max(16, math.floor(h * 0.16))
		local disc = Make.frame(root, "ClassBadge", Theme.color.ground, 0.25)
		disc.Size = UDim2.fromOffset(size, size)
		disc.Position = UDim2.fromOffset(5, 5)
		disc.ZIndex = 3
		Make.corner(disc, Theme.radius.pill)
		local mark = ClassMark.new(disc, props.class, math.floor(size * 0.66))
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.fromScale(0.5, 0.5)
	end

	if worn and worn.sheen > 0 then
		Shine.run(Shine.sheenOn(root, Theme.radius.md, worn.shine), worn.sheen)
	end

	local star = Make.text(root, "Star", "★", Theme.type.title, Theme.color.gold)
	star.AnchorPoint = Vector2.new(1, 0)
	star.Position = UDim2.new(1, -4, 0, 2)
	star.Size = UDim2.fromOffset(18, 18)
	star.TextXAlignment = Enum.TextXAlignment.Center
	star.Visible = false

	-- Optional top-right micro-badge (drivetrain on car cards, region on plates).
	if props.chip and props.chip ~= "" and not bare then
		local badge = Make.frame(root, "Chip", Theme.color.ground, 0.22)
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, -5, 0, 4)
		badge.AutomaticSize = Enum.AutomaticSize.X
		badge.Size = UDim2.fromOffset(0, if props.nameSize then 20 elseif props.wordSize then 18 else 14)
		badge.ZIndex = 4
		Make.corner(badge, 4)
		Make.pad(badge, 0, 5, 0, 5)
		local bt = Make.text(badge, "Text", props.chip, Theme.type.small, props.chipTone or Theme.color.gold)
		bt.AutomaticSize = Enum.AutomaticSize.X
		bt.Size = UDim2.fromScale(0, 1)
		bt.TextSize = if props.nameSize then 13 elseif props.wordSize then 11 else 9
		bt.TextTruncate = Enum.TextTruncate.None
	end

	-- The name: a strip that turns light when the card is picked.
	local strip = Make.frame(root, "Name", Theme.color.text, 1)
	strip.Position = UDim2.fromOffset(0, artH)
	strip.Size = UDim2.fromOffset(w, nameH)
	strip.Visible = not bare
	-- With no line under it the strip is the card's foot, so it takes the
	-- card's lower corners as the foot's band does below (a picked car's
	-- stood out past them, square: seen 2026-12-25).
	local ribbon = strip
	if props.footless then
		strip.ClipsDescendants = true
		ribbon = Make.frame(strip, "Band", Theme.color.text, 1)
		ribbon.AnchorPoint = Vector2.new(0, 1)
		ribbon.Position = UDim2.fromScale(0, 1)
		ribbon.Size = UDim2.new(1, 0, 1, Theme.radius.md)
		Make.corner(ribbon, Theme.radius.md)
	end
	-- The name's strip and letters while it is not picked. (The foil is
	-- bright: the name keeps a dark band of its own.)
	local stripTone = if dress then dress.strip elseif only then Theme.color.ground else Theme.color.text
	local stripAlpha = if dress then dress.stripAlpha elseif only then 0.12 else 1
	local nameTone = if dress then dress.ink elseif only then Theme.pack.vip.mid else Theme.color.text
	local name = Make.text(strip, "Text", props.name, Theme.type.label)
	-- One line: no taller than a line of its largest size, so a long name
	-- shrinks instead of wrapping onto a second (a tall card's strip had
	-- room for two: TODAY's "push", 2026-11-12).
	name.AnchorPoint = Vector2.new(0, 0.5)
	local nameSize = props.nameSize or Theme.type.label.size
	local side0 = if props.nameSize then 4 else 6
	name.Position = UDim2.new(0, side0, 0.5, 0)
	name.Size = UDim2.new(1, -2 * side0, 0, math.min(nameH, nameSize + 4))
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = nameSize
	cap.MinTextSize = 8
	cap.Parent = name

	-- The line under it.
	-- Its dark band takes the card's own lower corners: a square band in a
	-- round-cornered card stood out past the outline at both of them (the
	-- owner's phone, 2026-11-27: "there is still some overflow stuff that
	-- seems to be occuring in the boxes"; a UICorner rounds a frame, it does
	-- not cut what is inside it). The band is a rounded block taller than the
	-- foot by one radius, hung from the foot's bottom edge inside a window
	-- that cuts its upper corners off square.
	local foot = Make.frame(root, "Foot")
	foot.Position = UDim2.fromOffset(0, artH + nameH)
	foot.Size = UDim2.fromOffset(w, footH)
	foot.ClipsDescendants = true
	local band = Make.frame(foot, "Band", Theme.color.ground, if bare then 1 elseif dress then dress.band else 0.35)
	band.AnchorPoint = Vector2.new(0, 1)
	band.Position = UDim2.fromScale(0, 1)
	band.Size = UDim2.new(1, 0, 1, Theme.radius.md)
	Make.corner(band, Theme.radius.md)
	-- The foil a link stands on (State.link), in the band's shape.
	local gilt = Make.frame(foot, "Link", Color3.new(1, 1, 1), 0)
	gilt.AnchorPoint = Vector2.new(0, 1)
	gilt.Position = band.Position
	gilt.Size = band.Size
	gilt.Visible = false
	Make.corner(gilt, Theme.radius.md)
	Prize.foil(gilt, true)
	local row = Make.frame(foot, "Row")
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, footH)
	Make.list(row, false, 4)
	local coinSize = math.floor(footH * 0.6)
	local coin = Make.image(row, "Coin", Make.art.coin)
	coin.LayoutOrder = 1
	coin.Size = UDim2.fromOffset(coinSize, coinSize)
	local word = Make.text(row, "Word", "", Theme.type.number, Theme.color.gold)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromOffset(0, footH)
	word.TextTruncate = Enum.TextTruncate.None

	local focused = false
	local last: State? = nil
	local function paint()
		local s = last
		if not s then
			return
		end
		local picked = s.picked
		ribbon.BackgroundTransparency = if picked then 0 else stripAlpha
		ribbon.BackgroundColor3 = if picked then Theme.color.text else stripTone
		name.TextColor3 = if picked then Theme.color.ink else nameTone
		edge.Color = if focused then Theme.color.text
			elseif picked then (props.pickTone or (if bare then Theme.color.text else Theme.color.gold))
			elseif rim then Color3.new(1, 1, 1)
			else (line or Theme.color.line)
		edge.Thickness = if picked or focused then Theme.stroke.picked elseif dress then dress.rimWide elseif rimSeconds > 0 or line then Theme.stroke.rare else Theme.stroke.hair
		edge.Transparency = if picked or focused or rimColors then 0 else 0.2
		if rim then
			rim.Enabled = not (picked or focused)
		end
		local link = s.link
		local kind = if link then "other" else s.wordKind
		gilt.Visible = link ~= nil
		foot.Visible = kind ~= "none" and not props.footless
		coin.Visible = kind == "price"
		word.Text = if link then `{link}  ›` elseif kind == "yours" then (if bare then "✓" else `✓ {s.word}`) else s.word
		word.FontFace = if kind == "price" or kind == "other" then Theme.type.number.font elseif props.wordSize then Theme.type.label.font else Theme.type.small.font
		word.TextSize = if bare then (if kind == "yours" then BARE.tick else BARE.price)
			elseif link then math.min(Theme.type.number.size, math.floor(footH * 0.8))
			elseif kind == "price" or kind == "other" then math.max(Theme.type.number.size, if props.nameSize then (props.wordSize or 0) else 0)
			else (props.wordSize or Theme.type.small.size)
		word.TextColor3 = if link then Prize.INK elseif kind == "yours" then Theme.color.owned elseif kind == "note" then Theme.color.textDim else Theme.color.gold
		star.Visible = s.starred == true
		local fade = if s.disabled then Theme.alpha.off else 0
		tile.BackgroundTransparency = if props.image or props.stroke or props.picture or props.paintedCar or props.plate then 1 else fade
		if veil then
			veil.Visible = s.disabled
		end
		name.TextTransparency = fade
		word.TextTransparency = fade
	end

	local wasPicked = false
	local grown = if props.still then 1 else Theme.pickScale
	return {
		root = root,
		foot = foot,
		set = function(s: State)
			last = s
			paint()
			if s.picked ~= wasPicked then
				wasPicked = s.picked
				Motion.play(scale, Theme.motion.pick, { Scale = if s.picked then grown else 1 })
			end
		end,
		press = function(down: boolean)
			if down then
				Motion.play(scale, Theme.motion.pressDown, { Scale = Theme.pressScale })
			else
				Motion.play(scale, Theme.motion.pressUp, { Scale = if wasPicked then grown else 1 })
			end
		end,
		pop = function()
			if Motion.calm() then
				return
			end
			scale.Scale = Theme.pressScale
			Motion.play(scale, Theme.motion.pop, { Scale = if wasPicked then grown else 1 })
		end,
		focus = function(on: boolean)
			focused = on
			paint()
		end,
	}
end

return ItemCard
