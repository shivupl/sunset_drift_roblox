--!strict
-- A cosmetic's picture, the store's way (the owner, 2026-11-18, of the
-- store's reference rounds: "colors should be shown like this [a wet
-- swatch] ... mods/accesories like this [the thing itself: an exhaust tip
-- with its flame]"; and 2026-11-27, of the garage's cards, flat discs and
-- dots until then: "for the images and whatnot for each of the items - do it
-- like you did for the store item"). One place says what a thing's picture
-- is and one draws it, so the store's drops (DropCard) and the garage's
-- cards (ItemCard's `picture`) cannot show the same item two ways.
--
--   * A colour (a paint, a finish) is a swatch of it laid on wet: the
--     swatch's shape tinted, its shading and its highlights over it
--     (Make.art.swatch*), so every paint is the same wet stroke in its
--     colour and a finish is how wet it reads.
--   * A part is a picture of the part (Make.art.obj*), tinted where the item
--     has a colour of its own; a flame is a picture of its own, the tip with
--     that style's fire (Make.art.flames; the owner, 2026-12-23: "for the
--     exhausts flames- please make the images better and more centered in
--     the boxes": they were one white flame tinted over a tip in the corner,
--     which is still what a style with no picture yet gets).
--   * A thing with a design of its own (a sun strip) has no picture here: it
--     paints itself on a tile, as before.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))

local ItemPicture = {}

-- A picture laid over a part's own (a flame over its tip), which starts at
-- its left middle: where that root stands in the picture's square and how
-- large it is, as shares; how far it is turned (degrees, clockwise); and its
-- two colours (the outer one, and a smaller copy at its root).
export type Over = { image: string, tint: Color3, core: Color3?, at: Vector2, size: Vector2, turn: number }
export type Picture = {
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
}

-- `finish`: how wet the swatch reads for a shiny (Glass) finish, plus
-- `perReflectance` for each unit of its reflectance, for the factory's and
-- for a matte (CaseLook's chip reads finishes the same way). `tip`, `flame`:
-- a flame is the tip, small in the picture's top corner, with its flame
-- leaving the tip's mouth (the tip's picture points down and right): the
-- tip's box, the flame's root, size and turn, as shares of the picture's
-- square. `glass`: a tint's pane is its film's colour lifted this far toward
-- white, since a limo's black would not show on the dusk.
local K = {
	finish = { shiny = 0.7, perReflectance = 2, factory = 0.45, matte = 0.08 },
	tip = Rect.new(0, 0, 0.68, 0.57),
	flame = { at = Vector2.new(0.46, 0.42), size = Vector2.new(0.95, 0.72), turn = 28 },
	glass = 0.22,
}

-- The item's picture, or nil for a thing that paints itself (a sun strip).
-- `base`: the colour a thing with none of its own is shown in: the paint a
-- finish is laid on, the factory's paint (the store's shelf: its silver; the
-- garage: the car's own).
function ItemPicture.of(item: CosmeticsConfig.Item, base: Color3): Picture?
	local cat = item.category :: string
	if cat == "paint" then
		return { swatch = item.color or base, gloss = 1 }
	elseif cat == "finish" then
		local k = K.finish
		return {
			swatch = base,
			gloss = if item.material == Enum.Material.Glass then math.clamp(k.shiny + k.perReflectance * (item.reflectance or 0), 0, 1)
				elseif CosmeticsConfig.isStock(item.id) then k.factory
				else k.matte,
		}
	elseif cat == "rims" then
		return { object = Make.art.objWheel, tint = item.color }
	elseif cat == "tyre" then
		return { object = Make.art.objTyre }
	elseif cat == "head" then
		return { object = Make.art.objHead, tint = item.color }
	elseif cat == "tail" then
		return { object = Make.art.objTail, tint = item.color }
	elseif cat == "exhaust" then
		return { object = Make.art.objTip, tint = item.tipColor }
	elseif cat == "flame" then
		local own = Make.art.flames[item.flameStyle or ""]
		if own then
			return { object = own }
		end
		local k = K.flame
		return {
			object = Make.art.objTip,
			box = K.tip,
			over = {
				image = Make.art.objFlame,
				tint = item.flameColor or Theme.color.accent,
				core = item.flameCore,
				at = k.at,
				size = k.size,
				turn = k.turn,
			},
		}
	elseif cat == "tint" then
		return { object = Make.art.objGlass, tint = (item.glassColor or Theme.color.line):Lerp(Color3.new(1, 1, 1), K.glass) }
	end
	return nil
end

-- Draws it to fill `art`, a square with nothing of its own.
function ItemPicture.paint(art: Frame, p: Picture)
	local function layer(name: string, image: string, color: Color3?, alpha: number?): ImageLabel
		local l = Make.image(art, name, image, color, alpha)
		l.Size = UDim2.fromScale(1, 1)
		l.ScaleType = Enum.ScaleType.Fit
		return l
	end
	local swatch, object = p.swatch, p.object
	if swatch then
		layer("Base", Make.art.swatchBase, swatch)
		layer("Shade", Make.art.swatchLo, Color3.new(0, 0, 0))
		layer("Wet", Make.art.swatchHi, Color3.new(1, 1, 1), 1 - math.clamp(p.gloss or 1, 0, 1))
	elseif object then
		local o = layer("Object", object, p.tint)
		local box = p.box
		if box then
			o.Position = UDim2.fromScale(box.Min.X, box.Min.Y)
			o.Size = UDim2.fromScale(box.Width, box.Height)
		end
		local over = p.over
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
	end
end

return ItemPicture
