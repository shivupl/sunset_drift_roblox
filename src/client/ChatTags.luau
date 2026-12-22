--!strict
-- Chat, for the case (monetization, 2026-11-05): a drop the
-- server tells everyone about (CaseAnnounce: a Legendary from the daily
-- case, with the player's name and plate) as a system line and a toast.
-- TextChatService only; on the legacy chat nothing shows.
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local PlateText = require(Shared:WaitForChild("PlateText"))

local ChatTags = {}

local function escape(s: string): string
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function ChatTags.start(remotes: Folder)
	if TextChatService.ChatVersion ~= Enum.ChatVersion.TextChatService then
		return
	end
	local ev = remotes:WaitForChild("CaseAnnounce", 30)
	if ev and ev:IsA("RemoteEvent") then
		ev.OnClientEvent:Connect(function(name: any, plateKey: any, itemId: any, tier: any)
			if type(name) ~= "string" or type(itemId) ~= "string" or type(tier) ~= "string" then
				return
			end
			local item = CosmeticsConfig.find(itemId)
			local plate = if type(plateKey) == "string" then PlateText.typed(plateKey) else nil
			local who = if plate then `{escape(name)} [{escape(plate)}]` else escape(name)
			local color = (CaseConfig.tierColors[tier] or Color3.new(1, 1, 1)):ToHex()
			local tierWord = CaseConfig.tierNames[tier] or string.upper(tier)
			local text = `{who} opened a <font color="#{color}">{tierWord}</font> {escape(if item then item.name else itemId)} from the daily case!`
			local channels = TextChatService:FindFirstChild("TextChannels")
			local general = if channels then channels:FindFirstChild("RBXGeneral") else nil
			if general and general:IsA("TextChannel") then
				general:DisplaySystemMessage(text)
			end
		end)
	end
end

return ChatTags
