--!strict
-- Roblox's own touch controls (the thumbstick, the jump button) are CoreGui:
-- they draw over any PlayerGui and take taps meant for it, and only
-- UserInputService.ModalEnabled hides them. Four things want them hidden,
-- overlapping: a drive (the thumbstick would sit under our steer pad), the
-- menu, the garage and the welcome.
--
-- Each used to remember what the switch was when it opened and put that
-- back when it closed. That broke whenever two overlapped out of order: the
-- welcome opens on foot (remembers "shown"), the starter car spawns and the
-- drive hides them, the welcome closes and shows them again, and a new
-- player's first drive had the thumbstick on top of the steering arrows
-- (seen in Studio's device emulator, 2026-11-12). So nobody remembers
-- now: each says while it wants them hidden, and they show only when
-- nobody does.
local UserInputService = game:GetService("UserInputService")

local TouchControls = {}

local hiders: { [string]: boolean } = {}

local function apply()
	UserInputService.ModalEnabled = next(hiders) ~= nil
end

-- `who` wants them hidden ("drive", "menu", "garage", "welcome"), until it
-- calls `show`. Safe to call twice.
function TouchControls.hide(who: string)
	hiders[who] = true
	apply()
end

function TouchControls.show(who: string)
	hiders[who] = nil
	apply()
end

return TouchControls
