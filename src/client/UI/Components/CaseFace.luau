--!strict
-- The face of a card for something the daily case holds: its picture the
-- store's way (ItemPicture) on its rarity's ground (Theme.tierCard, the
-- garage boxes' own), its rarity's emblem in the corner and its name along
-- the foot. The same face on the cards of the opening's reel (client/
-- CaseWheel, on a SurfaceGui) and on the ones over the case in the store
-- (UI/Components/CaseBlock), so what the store shows is what goes by.
-- (The owner, 2026-12-25: "enhance the free case system as a whole".)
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
-- Shares of the card's height: the name's strip, its letters at most, the
-- picture's middle; of its width: the picture, the emblem and its inset.
local K = { strip = 0.2, name = 0.105, artY = 0.43, art = 0.8, mark = 0.19, inset = 0.05, bareArt = 0.84, bareY = 0.55, bareMark = 0.25 }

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

-- Draws it `w` x `h`, its corners `radius` round. `bare`: without its name,
-- for a card too small to read one on, its picture larger.
function CaseFace.new(parent: Instance?, id: string, w: number, h: number, radius: number, bare: boolean?): Frame
	local tier = CaseFace.tier(id)
	local worn = Theme.tierCard[tier]
	local root = Make.frame(parent, "Face", Color3.new(1, 1, 1), 0)
	root.Size = UDim2.fromOffset(w, h)
	root.ClipsDescendants = true
	Make.corner(root, radius)
	local ground = Instance.new("UIGradient")
	ground.Rotation = 90
	ground.Color = (worn and worn.ground) or CaseConfig.reel.common
	ground.Parent = root

	local side = math.floor(w * (if bare then K.bareArt else K.art))
	local artY = h * (if bare then K.bareY else K.artY)
	local light = Make.image(root, "Light", Make.art.spot, (worn and worn.light) or Theme.color.text, if tier == "common" then 0.72 else 0.4)
	light.AnchorPoint = Vector2.new(0.5, 0.5)
	light.Position = UDim2.fromOffset(w / 2, artY)
	light.Size = UDim2.fromOffset(w, h * 0.78)

	local item = CosmeticsConfig.find(id)
	local art = Make.frame(root, "Art")
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromOffset(w / 2, artY)
	art.Size = UDim2.fromOffset(side, side)
	local picture = if item then ItemPicture.of(item, SILVER) else nil
	if picture then
		ItemPicture.paint(art, picture)
	elseif item and item.stripColor then
		-- A sun strip: the strip itself, its own words across it.
		local strip = Make.frame(art, "Strip", if item.stripColor2 then Color3.new(1, 1, 1) else item.stripColor, 0)
		strip.AnchorPoint = Vector2.new(0.5, 0.5)
		strip.Position = UDim2.fromScale(0.5, 0.5)
		strip.Size = UDim2.fromScale(1.06, 0.34)
		Make.corner(strip, math.floor(h * 0.02))
		if item.stripColor2 then
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(item.stripColor, item.stripColor2)
			g.Parent = strip
		end
		if item.text and item.text ~= "" then
			local t = Make.text(strip, "Words", item.text, Theme.type.title, item.textColor or Theme.color.text)
			t.AnchorPoint = Vector2.new(0.5, 0.5)
			t.Position = UDim2.fromScale(0.5, 0.5)
			t.Size = UDim2.fromScale(0.86, 0.66)
			t.TextXAlignment = Enum.TextXAlignment.Center
			t.TextScaled = true
		end
	end

	local markSize = math.floor(w * (if bare then K.bareMark else K.mark))
	local mark = TierMark.new(root, tier, markSize)
	mark.Position = UDim2.fromOffset(w * K.inset, w * K.inset)
	mark.ZIndex = 3

	if bare then
		return root
	end
	local strip = Make.frame(root, "NameStrip", Theme.color.ground, 0.25)
	strip.AnchorPoint = Vector2.new(0, 1)
	strip.Position = UDim2.fromScale(0, 1)
	strip.Size = UDim2.fromOffset(w, math.floor(h * K.strip))
	strip.ZIndex = 2
	Make.corner(strip, radius)
	local name = Make.text(root, "Name", string.upper(CaseFace.itemName(id)), Theme.type.label)
	name.AnchorPoint = Vector2.new(0.5, 0.5)
	name.Position = UDim2.fromOffset(w / 2, h * (1 - K.strip / 2))
	name.Size = UDim2.fromOffset(w * 0.9, math.floor(h * K.strip * 0.84))
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextTruncate = Enum.TextTruncate.None
	name.TextWrapped = true
	name.TextScaled = true
	name.ZIndex = 3
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = math.max(8, math.floor(h * K.name))
	cap.MinTextSize = 6
	cap.Parent = name
	return root
end

return CaseFace
