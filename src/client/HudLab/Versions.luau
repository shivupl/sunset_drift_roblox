--!strict
-- Versions of the whole HUD, picked in Settings' HUD LAYOUT row (Y on a
-- keyboard; the UI button went with the phone top bar, 2026-10-11), apart
-- from the finish STYLE cycles (the owner, 2026-10-10: "make a couple
-- versions of the whole UI that are improvements and let me chose... make a
-- seppearate hud style button"). What was wrong with BOARD, in the owner's
-- words: "the middle score-counting part is too big for no raeson", "the
-- buttons - dead and lfieless", "coins/cash - same issue", "blocky".
--
--   SUNSET the overhaul's HUD (the owner's picks off the HUD concepts,
--          2026-11-12; UI_SYSTEM.md "The driving HUD"): bare steer arrows
--          and see-through pedal plates, a shallow arc of ticks over the
--          speed at the bottom middle, the drift score as a block in the top
--          row, the cash every screen wears. SunsetHud and SunsetControls
--          draw it; the finishes (STYLE) do not apply to it. The versions
--          before it stay here to switch back to.
--   BOARD  layout D as it was: the drift score on a plate across the top
--          middle, the cash on a long plate, buttons that only answer a
--          press.
--   FLOW   no plates: the score floats small at the top middle over a soft
--          shadow, the multiplier in a round badge whose ring is the
--          chain's grace running out, a thin angle line under it; the cash
--          a coin on a short chip, a banked slide's cash flying into it.
--          The owner, 2026-10-10: "flow looks good".
--   SIDE   the score off the middle altogether: a combo meter down the
--          right under the cash (badge, points, angle line), the middle
--          left to the car and the road; the cash a coin with no plate.
--
-- FLOW and SIDE had live controls too (ripples, glints, a steer glow, NATL
-- breathing, pedal light strips); they went the same day ("remove all the
-- wierd effects from all the buttons").
export type Version = {
	id: string,
	name: string,
}

local list: { Version } = {
	-- The first is the one a player gets.
	{ id = "sunset", name = "SUNSET" },
	{ id = "flow", name = "FLOW" },
	{ id = "side", name = "SIDE" },
	{ id = "board", name = "BOARD" },
}

local byId: { [string]: Version } = {}
for _, v in list do
	byId[v.id] = v
end

-- The version in use: the LocalPlayer attribute HudLayout, or the first.
local function current(): Version
	local id = game:GetService("Players").LocalPlayer:GetAttribute("HudLayout")
	return (if type(id) == "string" then byId[id] else nil) or list[1]
end

return {
	list = list,
	byId = byId,
	current = current,
}
