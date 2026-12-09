--!strict
-- The garage's button colours: the owner's pick of eleven schemes walked by a
-- COLORS button (2026-12-09: "for the customize garage lets go with option
-- 3"), "orange pick": the dusk blocks, the picked tile in the store's button
-- colour (Fade). The other ten, the COLORS button and the GarageColors
-- attribute are removed. It is:
--   tile  an unpicked part tile, MY CARS, BACK, REV and the sub-tabs' blocks:
--         its face (top to foot), the lip under it, its words
--   pick  the picked tile (nil: the store's button colour, Fade)
--   icon  an unpicked tile's icon (nil: the tile's words' colour)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local GarageColors = {}

export type Colors = { id: string, tile: Theme.Raised, pick: Theme.Raised?, icon: Color3? }

local PICKED: Colors = {
	id = "orange pick",
	tile = { top = Color3.fromHex("#20182B"), foot = Color3.fromHex("#20182B"), turn = 90, lip = Color3.fromHex("#0E0914"), ink = Theme.color.text },
}

function GarageColors.now(): Colors
	return PICKED
end

return GarageColors
