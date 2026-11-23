--!strict
-- The top row the daily case opening wears: the title block (DAILY CASE, the
-- way out) beside Roblox's buttons and the cash in the top corner, as on every
-- other screen (UI_SYSTEM.md "Uniform chrome"; every enhance concept of the
-- case draws them: assets/generated/ui/screens/enhance2/case_A..C). The owner's
-- CaseCard draws the result; this only adds the row around it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Chrome = require(UI:WaitForChild("Chrome"))
local TopBar = require(UI.Parent:WaitForChild("TopBar"))

local CaseTop = {}

-- How far from the screen's edge the title stands when Roblox's row is not
-- there to stand beside (reference pixels, the dealership's).
local MARGIN = { phone = 12, pc = 28 }

-- Puts the row up; `onBack` runs on a tap of the title. Returns its removal.
function CaseTop.show(onBack: () -> ()): () -> ()
	local player = Players.LocalPlayer
	local touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaCaseTop"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 11 -- over the owner's CaseOpeningGui (10)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local s, room = Theme.fit(touch, gui.AbsoluteSize)
	local margin = if touch then MARGIN.phone else MARGIN.pc
	local root = Make.frame(gui, "CaseTop")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (margin + math.floor(rowH / 2))
	local titleX = margin
	local rowLeft = TopBar.rowLeft()
	if up and rowLeft then
		titleX = math.max((rowLeft - gui.AbsolutePosition.X) / s, 0)
	end
	local done = false
	local title = Chrome.title(root, {
		key = "case.title",
		named = true, -- the opening is not a menu page: it keeps its name
		height = rowH,
		arabic = false, -- the concepts' block carries the English only
		rtl = false,
		onBack = function()
			if not done then
				done = true
				onBack()
			end
		end,
	})
	title.AnchorPoint = Vector2.new(0, 0.5)
	title.Position = UDim2.fromOffset(titleX, middle)
	local cash = Chrome.cash(root, touch, false, room.X, middle)
	local function money(): number
		local c = player:GetAttribute("Cash")
		return if type(c) == "number" then c else 0
	end
	cash.set(money(), true)
	local conn = player:GetAttributeChangedSignal("Cash"):Connect(function()
		cash.set(money(), false)
	end)

	return function()
		done = true
		conn:Disconnect()
		gui:Destroy()
	end
end

return CaseTop
