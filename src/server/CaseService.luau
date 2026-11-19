--!strict
-- The daily case's server half (docs/superpowers/specs/2026-11-05-monetization-design.md,
-- "Daily case"; Cases, CaseConfig). The owner, 2026-11-05: "Daily case
-- with streak. Straight D1/D7 mechanic".
--
-- CaseAction (RemoteFunction):
--   ("open")          today's free case: the streak moves (Cases.claim), a
--                     tier is rolled on the streak day's odds and an item
--                     picked; a duplicate turns to scrap; the VIP adds
--                     ShopConfig.vip.dailyCash (fixed, never the roll).
--   ("craft", itemId) a case item not owned, for Cases.craftCost of scrap.
-- Each is one durable write (Economy.transact); the reply is
-- { status, item?, tier?, duplicate?, scrap?, cash?, streak? }, status:
-- done | claimed (today's is open already) | owned | scrap | unknown |
-- unavailable | busy.
--
-- The roll uses the server's Random, drawn before the write: transact runs
-- its change twice (on a copy, then live), and both must agree. The day is
-- the server's clock in Riyadh (Cases.day). A drop at CaseConfig's
-- announceTier is told to every client (CaseAnnounce) with the player's name
-- and plate.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cases = require(Shared:WaitForChild("Cases"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Economy = require(script.Parent.Economy)
local Remotes = require(script.Parent.Remotes)

local CaseService = {}

type Reply = { status: string, item: string?, tier: string?, duplicate: boolean?, scrap: number?, cash: number?, streak: number? }

local rng = Random.new()
local budget: { [Player]: { at: number, n: number } } = {}
local busy: { [Player]: boolean } = {}
local announce: RemoteEvent? = nil

-- For CaseService.spec-style checks and the Studio harness: the clock.
CaseService.now = function(): number
	return os.time()
end

local function allowed(player: Player): boolean
	local now = os.clock()
	local b = budget[player]
	if not b or now - b.at >= 1 then
		budget[player] = { at = now, n = 1 }
		return true
	end
	b.n += 1
	return b.n <= CaseConfig.actionsPerSecond
end

local function owns(p: any, id: string): boolean
	return CosmeticsConfig.isStock(id) or table.find(p.cosmetics, id) ~= nil
end

-- CaseConfig.unlimited (everywhere) or unlimitedInStudio: every open is
-- today's first.
local UNLIMITED = CaseConfig.unlimited or (CaseConfig.unlimitedInStudio and RunService:IsStudio())

local function open(player: Player): Reply
	local today = Cases.day(CaseService.now())
	local u1, u2 = rng:NextNumber(), rng:NextNumber()
	local vip = player:GetAttribute("PassVip") == true
	local result: Reply = { status = "claimed" }
	local outcome = Economy.transact(player, function(p: any): boolean
		local ok, st = Cases.claim(p.case, today)
		if UNLIMITED then
			-- Rolled on the next streak day's odds; nothing about the day kept.
			ok, st = true, { streak = p.case.streak + 1, last = p.case.last, grace = p.case.grace }
		end
		if not ok then
			return false
		end
		local tier = Cases.rollTier(Cases.odds(Cases.cycleDay(st.streak)), u1)
		local id = Cases.pick(tier, u2)
		if not id then
			return false
		end
		if not UNLIMITED then
			p.case = st
		end
		local dup = owns(p, id)
		local scrap = 0
		if dup then
			scrap = Cases.scrapFor(tier)
			p.scrap += scrap
		else
			table.insert(p.cosmetics, id)
		end
		local cash = if vip then ShopConfig.vip.dailyCash else 0
		p.cash += cash
		result = { status = "done", item = id, tier = tier, duplicate = dup, scrap = scrap, cash = cash, streak = st.streak }
		return true
	end)
	if outcome == "ok" then
		local ev = announce
		local tier = result.tier
		if ev and tier and Cases.announces(tier) then
			ev:FireAllClients(player.DisplayName, player:GetAttribute("PlateEquipped"), result.item, tier)
		end
		return result
	elseif outcome == "refused" then
		return { status = "claimed" }
	end
	return { status = "unavailable" }
end

local function craft(player: Player, id: any): Reply
	if type(id) ~= "string" or #id > 64 then
		return { status = "unknown" }
	end
	local tier = Cases.tierOf(id)
	if not tier then
		return { status = "unknown" }
	end
	if Economy.owns(player, id) then
		return { status = "owned" }
	end
	local cost = Cases.craftCost(tier)
	local outcome = Economy.transact(player, function(p: any): boolean
		if owns(p, id) or p.scrap < cost then
			return false
		end
		p.scrap -= cost
		table.insert(p.cosmetics, id)
		return true
	end)
	if outcome == "ok" then
		return { status = "done", item = id, tier = tier }
	elseif outcome == "refused" then
		return { status = if Economy.owns(player, id) then "owned" else "scrap" }
	end
	return { status = "unavailable" }
end

local function action(player: Player, what: any, a: any): Reply
	if not allowed(player) or busy[player] then
		return { status = "busy" }
	end
	busy[player] = true
	local ok, reply = pcall(function(): Reply
		if what == "open" then
			return open(player)
		elseif what == "craft" then
			return craft(player, a)
		end
		return { status = "unknown" }
	end)
	busy[player] = nil
	if not ok then
		warn(`[Case] {player.Name}: {tostring(reply)}`)
		return { status = "unavailable" }
	end
	return reply
end

function CaseService.start(remotes: Remotes.RemoteTable)
	announce = remotes.CaseAnnounce
	remotes.CaseAction.OnServerInvoke = function(player: Player, what: any, a: any): any
		local ok, reply = pcall(action, player, what, a)
		return if ok then reply else { status = "unavailable" }
	end
	Players.PlayerRemoving:Connect(function(player)
		budget[player] = nil
		busy[player] = nil
	end)
end

return CaseService
