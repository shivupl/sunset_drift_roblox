--!strict
-- The daily case's call on screen (the owner's guide, 2026-11-05: "Opens
-- from the garage or a prompt on join"): a sodium pill under the top bar,
-- DAILY CASE READY with the streak day, while today's case is unopened and
-- the menu is closed. Tapping it opens the store's CASE page. It comes back
-- when the day turns (midnight in Riyadh, the server's clock).
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Cases = require(Shared:WaitForChild("Cases"))
local CaseConfig = require(Shared:WaitForChild("CaseConfig"))

local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Parts = require(script.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Parts"))

local DailyPrompt = {}

function DailyPrompt.start(open: () -> (), menuOpen: () -> boolean)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "DailyPrompt"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 14
	gui.Parent = player:WaitForChild("PlayerGui")

	local touch = Kit.isTouch()
	local pill = Instance.new("TextButton")
	pill.Name = "Pill"
	pill.AutoButtonColor = true
	pill.BackgroundColor3 = Parts.C.sodium
	pill.TextColor3 = Parts.C.buyInk
	pill.FontFace = Kit.font(Enum.FontWeight.Heavy)
	pill.TextSize = if touch then 12 else 14
	pill.AnchorPoint = Vector2.new(0.5, 0)
	pill.Size = UDim2.fromOffset(if touch then 210 else 250, if touch then 30 else 34)
	pill.Visible = false
	pill.Parent = gui
	Kit.corner(pill, 17)
	pill.Activated:Connect(open)

	local function state(): Cases.State
		return {
			streak = tonumber(player:GetAttribute("CaseStreak")) or 0,
			last = tonumber(player:GetAttribute("CaseLast")),
			grace = player:GetAttribute("CaseGrace") ~= false,
		}
	end

	local function paint()
		local inset = GuiService.TopbarInset
		pill.Position = UDim2.new(0.5, 0, 0, inset.Max.Y + 8)
		local st = state()
		local today = Cases.day(workspace:GetServerTimeNow())
		-- Only once the profile is in (CaseGrace is set with it).
		local loaded = player:GetAttribute("CaseGrace") ~= nil
		local ready = loaded and Cases.ready(st, today)
		-- Not over the garage (GaragePanel's GarageOpen): it sat on the
		-- panel's sub-tabs (seen 2026-11-11, trying an item on from the store).
		pill.Visible = ready and not menuOpen() and player:GetAttribute("GarageOpen") ~= true
		if ready then
			local _, nxt = Cases.claim(st, today)
			local d = Cases.cycleDay(nxt.streak)
			pill.Text = if d == CaseConfig.cycleDays then "DAILY CASE · DAY 7 · RARE+" else `DAILY CASE READY · DAY {d}`
		end
	end

	for _, name in { "CaseStreak", "CaseLast", "CaseGrace" } do
		player:GetAttributeChangedSignal(name):Connect(paint)
	end
	task.spawn(function()
		while gui.Parent do
			paint()
			task.wait(1)
		end
	end)
end

return DailyPrompt
