--!strict
-- The store's pop-outs (client Popouts; the owner, 2026-11-12, of the HUD
-- concepts' block hanging off the screen's left edge: "have the popouts
-- come from here like this but for like store packs and purchase
-- reminders"): one small block that slides out from the left edge under
-- the top row, says one true thing about the store (today's free case is
-- waiting, a drop you starred is back, the week's set, new drops, a pass),
-- and leaves. A tap on it opens that page.
--
-- They are a notice, not a nag (ref/STORE_DESIGN.md and the audience: kids
-- first): one at a time, each thing once a session (the case again when the
-- day turns), never over a slide or a menu, no countdown and nothing that
-- has to be dismissed. These numbers are how quiet they are.
local PopoutConfig = {}

-- Seconds the screen must have been clear (no menu, no garage, no welcome,
-- no slide in progress) before the first one. Up: a new player drives
-- longer before the store speaks.
PopoutConfig.firstDelay = 20

-- Seconds between one leaving and the next. Up: quieter. With five kinds
-- and each shown once, a session sees at most five, this far apart.
PopoutConfig.gap = 150

-- Seconds one stays out. The line under it runs down over this.
PopoutConfig.stay = 7

-- Which kinds may show, in the order they are offered (the first with
-- something to say wins). Remove a kind to turn it off.
--   case   today's free case is unopened               -> the store's CASE
--   wish   a drop you starred is on today's shelf       -> TODAY
--   set    the week's featured set, not all owned       -> TODAY
--   drops  today's shelf (once a store day)             -> TODAY
--   pass   a pass you do not own (its id must be made)  -> PASSES
PopoutConfig.kinds = { "case", "wish", "set", "drops", "pass" }

-- Where it hangs, a share of the room under Roblox's top bar, from its top:
-- a phone's just under the top row; a PC's lower, clear of the chat window
-- that opens in that corner.
PopoutConfig.top = { phone = 0.2, pc = 0.42 }

return PopoutConfig
