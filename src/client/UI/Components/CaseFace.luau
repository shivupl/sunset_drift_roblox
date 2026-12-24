--!strict
-- A card on the daily case's reel (client/CaseWheel), in two layers: the
-- face (its rarity's foil round its rarity's ground, the emblem, the name
-- along the foot) and the item, a cut-out the store's way (ItemPicture) that
-- the wheel stands clear of the face, so the thing itself is in the round and
-- breaks the card's edge as it turns.
-- (The owner, 2026-12-25, of flat cards with the picture printed on them:
-- "the idea is there but needs to improve big time ... the rolling and item
-- reveal need to be way better".)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local Cases = require(Shared:WaitForChild("Cases"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent.Parent:WaitForChild("Make"))
local ItemPicture = require(script.Parent:WaitForChild("ItemPicture"))
local ClassMark = require(script.Parent:WaitForChild("ClassMark"))
local TierMark = require(script.Parent:WaitForChild("TierMark"))

local CaseFace = {}

-- What a finish is laid on: the store's silver.
local SILVER = Color3.fromRGB(228, 226, 220)
-- Shares of the card's width: the foil's line, the item (wider than the
-- card's inside: it overhangs), the emblem and its inset; of its height: the
-- item's middle, the name's strip and its letters at most.
local K = { rim = 0.026, art = 1.02, artY = 0.45, mark = 0.17, inset = 0.065, strip = 0.17, name = 0.1 }
CaseFace.ART = K.art
CaseFace.ART_Y = K.artY
-- A common card's foil, brushed steel: the other tiers have Theme.tierCard's.
local STEEL = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#6B676E")),
	ColorSequenceKeypoint.new(0.3, Color3.fromHex("#C8C5CC")),
	ColorSequenceKeypoint.new(0.55, Color3.fromHex("#858089")),
	ColorSequenceKeypoint.new(0.8, Color3.fromHex("#DAD7DE")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#6B676E")),
})

export type Face = {
	-- The face, and the item alone in a square `side` across.
	face: Frame,
	art: Frame,
	side: number,
	-- The name off the face (the winner's, which the screen says larger).
	bare: () -> (),
}

function CaseFace.tier(id: string): string
	return Cases.tierOf(id) or "common"
end

function CaseFace.itemName(id: string): string
	local item = CosmeticsConfig.find(id)
	return if item then item.name else id
end

-- Every picture a face can want, for whoever loads them ahead (AheadPlan) or
-- keeps them ready to draw (CaseWheel).
function CaseFace.pictures(): { string }
	local out: { string } = { ClassMark.SHEET, Make.art.spot }
	local function add(image: string)
		if image ~= "" and not table.find(out, image) then
			table.insert(out, image)
		end
	end
	for _, tier in CaseConfig.tiers do
		for _, id in Cases.pool(tier) do
			local item = CosmeticsConfig.find(id)
			local p = if item then ItemPicture.of(item, SILVER) else nil
			if p and p.swatch then
				add(Make.art.swatchBase)
				add(Make.art.swatchLo)
				add(Make.art.swatchHi)
			elseif p and p.object then
				add(p.object)
				if p.over then
					add(p.over.image)
				end
			end
		end
	end
	return out
end

-- What an item's own colour is, if it has one: a common card is lit by it,
-- so a run of them is not a run of grey.
local function own(item: CosmeticsConfig.Item?): Color3?
	return if item then item.color or item.flameColor or item.tipColor or item.stripColor or item.glassColor else nil
end

-- Draws it `w` x `h`, its corners `radius` round.
function CaseFace.new(id: string, w: number, h: number, radius: number): Face
	local tier = CaseFace.tier(id)
	local worn = Theme.tierCard[tier]
	local item = CosmeticsConfig.find(id)
	local white = Color3.new(1, 1, 1)

	local root = Make.frame(nil, "Face", white, 0)
	root.Size = UDim2.fromOffset(w, h)
	Make.corner(root, radius)
	local foil = Instance.new("UIGradient")
	foil.Rotation = 62
	foil.Color = (worn and worn.rim) or STEEL
	foil.Parent = root

	local rim = math.max(3, math.floor(w * K.rim))
	local inner = Make.frame(root, "Ground", white, 0)
	inner.Position = UDim2.fromOffset(rim, rim)
	inner.Size = UDim2.new(1, -2 * rim, 1, -2 * rim)
	inner.ClipsDescendants = true
	Make.corner(inner, radius - rim)
	local ground = Instance.new("UIGradient")
	ground.Rotation = 90
	ground.Color = (worn and worn.ground) or CaseConfig.reel.common
	ground.Parent = inner

	local artY = h * K.artY
	local tint = own(item)
	local light = Make.image(inner, "Light", Make.art.spot, (worn and worn.light) or (if tint then tint:Lerp(white, 0.3) else Theme.color.text), if worn and worn.light then 0.35 else 0.45)
	light.AnchorPoint = Vector2.new(0.5, 0.5)
	light.Position = UDim2.fromOffset(w / 2 - rim, artY - rim)
	light.Size = UDim2.fromOffset(w * 1.25, h * 0.95)
	-- the item's shadow on the card it stands off
	local shadow = Make.image(inner, "Shadow", Make.art.spot, Color3.new(0, 0, 0), 0.4)
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.fromOffset(w * 0.53 - rim, artY + h * 0.07 - rim)
	shadow.Size = UDim2.fromOffset(w * 0.9, h * 0.52)

	local mark = TierMark.new(inner, tier, math.floor(w * K.mark))
	mark.Position = UDim2.fromOffset(w * K.inset - rim, w * K.inset - rim)
	mark.ZIndex = 3

	local strip = Make.frame(inner, "NameStrip", Theme.color.ground, 0.18)
	strip.AnchorPoint = Vector2.new(0, 1)
	strip.Position = UDim2.fromScale(0, 1)
	strip.Size = UDim2.new(1, 0, 0, math.floor(h * K.strip))
	strip.ZIndex = 2
	Make.corner(strip, radius - rim)
	local name = Make.text(strip, "Name", string.upper(CaseFace.itemName(id)), Theme.type.hero)
	name.AnchorPoint = Vector2.new(0.5, 0.5)
	name.Position = UDim2.fromScale(0.5, 0.5)
	name.Size = UDim2.fromScale(0.9, 0.8)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextTruncate = Enum.TextTruncate.None
	name.TextWrapped = true
	name.TextScaled = true
	name.ZIndex = 3
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = math.max(8, math.floor(h * K.name))
	cap.MinTextSize = 6
	cap.Parent = name

	local side = math.floor(w * K.art)
	local art = Make.frame(nil, "Art")
	art.Size = UDim2.fromScale(1, 1)
	local picture = if item then ItemPicture.of(item, SILVER) else nil
	if picture then
		ItemPicture.paint(art, picture)
	elseif item and item.stripColor then
		-- A sun strip across the top of a windscreen, its own words on it. (A
		-- bare band of colour at first: it did not say what it was.)
		local glass = Make.frame(art, "Glass", white, 0)
		glass.AnchorPoint = Vector2.new(0.5, 0.5)
		glass.Position = UDim2.fromScale(0.5, 0.5)
		glass.Size = UDim2.fromScale(0.94, 0.6)
		Make.corner(glass, math.floor(h * 0.045))
		Make.stroke(glass, Color3.fromHex("#0C0A10"), math.max(3, math.floor(h * 0.012)), 0)
		local sky = Instance.new("UIGradient")
		sky.Rotation = 62
		sky.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHex("#2B3440")),
			ColorSequenceKeypoint.new(0.42, Color3.fromHex("#4A5765")),
			ColorSequenceKeypoint.new(0.5, Color3.fromHex("#8393A1")),
			ColorSequenceKeypoint.new(0.6, Color3.fromHex("#4A5765")),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#1C222B")),
		})
		sky.Parent = glass
		local band = Make.frame(glass, "Strip", if item.stripColor2 then white else item.stripColor, 0)
		band.Size = UDim2.fromScale(1, 0.42)
		Make.corner(band, math.floor(h * 0.045))
		if item.stripColor2 then
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(item.stripColor, item.stripColor2)
			g.Parent = band
		end
		if item.text and item.text ~= "" then
			local t = Make.text(band, "Words", item.text, Theme.type.title, item.textColor or Theme.color.text)
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromScale(0.5, 0.5)
			t.Size = UDim2.fromScale(0.86, 0.66)
			t.TextXAlignment = Enum.TextXAlignment.Center
			t.TextScaled = true
		end
	end

	return {
		face = root,
		art = art,
		side = side,
		bare = function()
			strip.Visible = false
		end,
	}
end

return CaseFace
