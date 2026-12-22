--!strict
-- Who may open the admin panel (the owner, 2026-12-19: "can u make me an
-- admin pannel"; asked who, they picked "only my account"). The server
-- checks this on every action (server AdminService, Shared.Admin.allowed);
-- the client only uses it to show the button.
return {
	-- The game's creator, when a user owns it (read from the game itself,
	-- so no user id is written here). A game owned by a group has no
	-- creator user: list the owner's id in userIds then.
	creator = true,
	-- Anyone playing in Studio (to test the panel with Studio's test
	-- players).
	studio = true,
	-- More admins by Roblox user id. Empty: the owner only.
	userIds = {} :: { number },
	-- Playtest accounts, by Roblox user id (the owner, 2026-12-22: "is there
	-- anyway for me to test this stuff from my playtesting account in roblox
	-- directly? the passes seem to be hidden there"). Not admins: on a live
	-- server they see the packs before the passes exist, get them free
	-- (saved, as a buyer's are) and can take them off again to buy twice,
	-- and have the store's SHOW OLD / SHOW NEW. The server checks this list.
	-- It ends for a pack the day it gets its pass id (ShopConfig.passes).
	-- Empty this before launch.
	testers = { 189607380 } :: { number }, -- Fixxz (also the game's creator)
}
