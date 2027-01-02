--!strict
-- LOADING on the testers' pill (TesterPill, beside ADMIN and LIGHT) plays a
-- loading screen over the game, the next one at each press (the owner,
-- 2027-01-02: "make like a button where i can preview both loading screens in
-- game"). A join shows only one of them, by chance. For ADMIN's players and
-- in Studio, as LIGHT is.
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")

local TesterPill = require(script.Parent:WaitForChild("TesterPill"))

local LoadingPreview = {}

local player = Players.LocalPlayer

function LoadingPreview.start()
	local loading = ReplicatedFirst:WaitForChild("Loading")
	local Show = require(loading:WaitForChild("Show") :: any) :: any
	local looks = (require(loading:WaitForChild("LoadingConfig") :: any) :: any).looks :: { string }
	local nextUp = 1
	local half = TesterPill.add("LOADING", 3, false, function()
		-- (False while one is still playing.)
		if Show.replay(looks[nextUp]) then
			nextUp = nextUp % #looks + 1
		end
	end)
	local function allowed()
		half.setUp(player:GetAttribute("Admin") == true or RunService:IsStudio())
	end
	player:GetAttributeChangedSignal("Admin"):Connect(allowed)
	allowed()
end

return LoadingPreview
