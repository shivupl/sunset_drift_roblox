--!strict
-- The admin panel's server half (the owner, 2026-12-19: "can u make me an
-- admin pannel"; picked: give cash and items, only my account). Client
-- AdminPanel asks through AdminAction (action, targetUserId?); this checks
-- the asker against AdminConfig on every call (Shared.Admin.allowed), finds
-- the target among the players in this server (the asker when none is
-- given), and makes the change in one durable write (Economy.transact,
-- Shared.Admin.apply). The attribute Admin marks the players allowed, so
-- the client knows to show the button; it is set here, and an attribute
-- the server sets cannot be forged by a client.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Admin = require(Shared:WaitForChild("Admin"))
local AdminConfig = require(Shared:WaitForChild("AdminConfig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local Economy = require(script.Parent.Economy)
local Remotes = require(script.Parent.Remotes)

local AdminService = {}

AdminService.ATTRIBUTE = "Admin"

local function context(): Admin.Context
	return {
		studio = RunService:IsStudio(),
		creatorType = game.CreatorType.Name,
		creatorId = game.CreatorId,
	}
end

local function known(): Admin.Known
	local items: { [string]: boolean } = {}
	for _, item in CosmeticsConfig.items do
		if not CosmeticsConfig.isStock(item.id) then
			items[item.id] = true
		end
	end
	local starters: { [string]: boolean } = {}
	for _, id in ShopConfig.starters do
		starters[id] = true
	end
	return { cars = ConfigLoader.catalog().cars, starters = starters, items = items }
end

function AdminService.start(remotes: Remotes.RemoteTable)
	local function mark(player: Player)
		player:SetAttribute(AdminService.ATTRIBUTE, Admin.allowed(player.UserId, context(), AdminConfig))
	end
	Players.PlayerAdded:Connect(mark)
	for _, player in Players:GetPlayers() do
		task.spawn(mark, player)
	end

	remotes.AdminAction.OnServerInvoke = function(player: Player, action: any, targetId: any): any
		-- Checked again here, not read off the attribute: a rank or the list
		-- may have changed since the player joined.
		if not Admin.allowed(player.UserId, context(), AdminConfig) then
			return { status = "denied" }
		end
		local target = if type(targetId) == "number" then Players:GetPlayerByUserId(targetId) else player
		if not target then
			return { status = "gone" }
		end
		if type(action) ~= "table" then
			return { status = "refused" }
		end
		local list = known()
		local outcome = Economy.transact(target, function(p: any): boolean
			return Admin.apply(p, action, list)
		end)
		if outcome == "ok" then
			print(`[Admin] {player.Name} -> {target.Name}: {action.kind} {tostring(action.id or action.amount or "")}`)
		end
		return { status = outcome }
	end
end

return AdminService
