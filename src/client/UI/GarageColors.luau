--!strict
-- The garage's button colours, while the owner picks (the owner, 2026-12-09,
-- of the garage dressed as the store: "for pure positioning of everything -
-- use version 4. now for the different color variations etc. make some more
-- and let me cycle those"). The LocalPlayer attribute GarageColors names one;
-- the garage's COLORS button walks them (UI/Screens/Garage) and the garage
-- redraws (Garage/GaragePanel). Each is:
--   tile  an unpicked part tile, MY CARS, BACK, REV and the sub-tabs' blocks:
--         its face (top to foot), the lip under it, its words
--   pick  the picked tile (nil: the store's button colour, Fade)
--   icon  an unpicked tile's icon (nil: the tile's words' colour)
-- The first two are versions A and D as built that morning.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local GarageColors = {}

GarageColors.ATTRIBUTE = "GarageColors"

export type Colors = { id: string, tile: Theme.Raised, pick: Theme.Raised?, icon: Color3? }

local CREAM = Theme.color.text
local INK = Theme.color.ink
local hex = Color3.fromHex

local function block(top: string, lip: string, foot: string?): Theme.Raised
	return { top = hex(top), foot = hex(foot or top), turn = 90, lip = hex(lip), ink = CREAM }
end

local DUSK = block("#20182B", "#0E0914")
local GOLD: Theme.Raised = { top = hex("#F6D08A"), foot = hex("#E0A04E"), turn = 90, lip = hex("#8A5A22"), ink = INK }

GarageColors.LIST = {
	-- A: the dusk blocks, the picked tile light.
	{ id = "dusk", tile = DUSK, pick = Theme.raised.light },
	-- D: as A, the icons sand gold.
	{ id = "gold icons", tile = DUSK, pick = Theme.raised.light, icon = Theme.color.gold },
	-- The picked tile in the store's button colour.
	{ id = "orange pick", tile = DUSK },
	-- The picked tile sand gold, the icons too.
	{ id = "gold pick", tile = DUSK, pick = GOLD, icon = Theme.color.gold },
	-- Lighter purple blocks (the store's cards').
	{ id = "purple", tile = block("#32263F", "#1A1423"), pick = Theme.raised.light },
	-- Plum blocks, pink icons.
	{ id = "plum", tile = block("#43284A", "#1F1024"), pick = Theme.raised.light, icon = hex("#F6B8D2") },
	-- Dusk blocks over the orange's own red lip, the picked one orange.
	{ id = "red lip", tile = block("#20182B", "#97243C") },
	-- Light blocks with dark words, the picked one orange.
	{ id = "cream", tile = { top = CREAM, foot = hex("#EFE2D3"), turn = 90, lip = hex("#A8998C"), ink = INK } },
	-- Dusk to wine, orange icons, the picked one orange.
	{ id = "ember", tile = block("#34192B", "#0E0914", "#1E1420"), icon = hex("#FF9A5A") },
	-- Night blue blocks, pale blue icons.
	{ id = "night", tile = block("#1B2134", "#0A0E1A"), pick = Theme.raised.light, icon = hex("#9FC2FF") },
	-- Warm brown blocks, the picked one and the icons gold.
	{ id = "sand", tile = block("#3A2C1F", "#1A120B"), pick = GOLD, icon = Theme.color.gold },
} :: { Colors }

function GarageColors.at(): number
	local id = Players.LocalPlayer:GetAttribute(GarageColors.ATTRIBUTE)
	for i, c in GarageColors.LIST do
		if c.id == id then
			return i
		end
	end
	-- D's gold icons, the owner's "version 4", until a colour is picked.
	return 2
end

function GarageColors.now(): Colors
	return GarageColors.LIST[GarageColors.at()]
end

function GarageColors.next()
	Players.LocalPlayer:SetAttribute(GarageColors.ATTRIBUTE, GarageColors.LIST[GarageColors.at() % #GarageColors.LIST + 1].id)
end

return GarageColors
