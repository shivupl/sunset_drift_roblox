--!strict
-- What the daily case opening wears around the owner's scene, as the store,
-- Settings and the garage do (the owner, 2026-12-09: "daily case page
-- opening screen format it in the same way we polished store, settings and
-- custom garage. also put the back button in the same place"):
--   the name   DAILY CASE and its Arabic as bare words in the top row
--              beside Roblox's buttons, where Settings has its name
--   the cash   in the top corner, as on every screen (UI_SYSTEM.md "Uniform
--              chrome")
--   BACK       the light raised block at the bottom left (Chrome.back), its
--              foot on the store's page's foot on a phone (Store.lines), in
--              the corner where there is none; away once the result is up,
--              whose COLLECT is the same way out
-- What dropped is UI/Screens/CaseResult. (Until 2026-12-25 this dressed the
-- owner's CaseCard.)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Store = require(script.Parent:WaitForChild("Store"))
local Parts = require(UI.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Parts"))

local CaseTop = {}

-- How far from the screen's edge the name stands when Roblox's row is not
-- there to stand beside (reference pixels, Settings').
local MARGIN = { phone = 14, pc = 24 }
-- Puts the screen's chrome up; `onBack` runs on a tap of BACK. Returns its
-- removal, and what takes BACK away.
function CaseTop.show(onBack: () -> ()): (() -> (), () -> ())
	local player = Players.LocalPlayer
	local touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaCaseTop"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false -- as the menu's, so the store's lines hold here
	gui.DisplayOrder = 11 -- over the result (10)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local screen = Parts.screen(gui)
	local s, room = Theme.fit(touch, screen)
	local margin = if touch then MARGIN.phone else MARGIN.pc
	local root = Make.frame(gui, "CaseTop")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- The name, in the top row beside Roblox's buttons.
	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (margin + math.floor(rowH / 2))
	local nameX = Chrome.pageTitleX(gui, s, margin)
	-- Every page's name, the same on each (Chrome.pageTitle); no icon of
	-- its own in the top row.
	local head = Chrome.pageTitle(root, "case.title")
	head.Position = UDim2.fromOffset(nameX, middle)

	local cash = Chrome.cash(root, touch, false, room.X, middle)
	local function money(): number
		local c = player:GetAttribute("Cash")
		return if type(c) == "number" then c else 0
	end
	cash.set(money(), true)
	local conn = player:GetAttributeChangedSignal("Cash"):Connect(function()
		cash.set(money(), false)
	end)

	-- BACK where the store and Settings have it: on the store page's foot on
	-- a phone, as the store last drew it for this screen; else the corner.
	local lines = Store.lines
	local foot: number?, backH: number? = nil, nil
	if lines and lines.touch == touch and lines.screen == screen then
		foot, backH = lines.foot, lines.height
	end
	local done = false
	local back = Chrome.back(root, "case.title", touch, false, room, foot, function()
		if not done then
			done = true
			onBack()
		end
	end, backH)

	return function()
		done = true
		conn:Disconnect()
		gui:Destroy()
	end, function()
		back.Visible = false
	end
end

return CaseTop
