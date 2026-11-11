--!strict
-- What the store logs to Roblox's analytics (ref/STORE_DESIGN.md: "Log the
-- funnel (shop opened, item viewed, purchased) ... earned versus purchased
-- currency"): cash spent, by what it bought, and the store's funnel.
-- AnalyticsService:LogEconomyEvent and :LogFunnelStepEvent, each in a
-- pcall: analytics never fails a purchase, and Studio has no backend.
local AnalyticsService = game:GetService("AnalyticsService")

local Analytics = {}

-- The one earned currency's name in the economy charts.
local CURRENCY = "Cash"

-- Cash spent in a shop: `sku` is what it bought (an item, set or car id).
function Analytics.spent(player: Player, amount: number, sku: string)
	if amount <= 0 then
		return
	end
	local balance = tonumber(player:GetAttribute("Cash")) or 0
	pcall(function()
		AnalyticsService:LogEconomyEvent(
			player,
			Enum.AnalyticsEconomyFlowType.Sink,
			CURRENCY,
			amount,
			balance,
			Enum.AnalyticsEconomyTransactionType.Shop.Name,
			sku
		)
	end)
end

-- One step of a funnel (`session` ties a player's steps together).
function Analytics.funnel(player: Player, name: string, session: string, step: number, stepName: string)
	pcall(function()
		AnalyticsService:LogFunnelStepEvent(player, name, session, step, stepName)
	end)
end

return Analytics
