--[[
  CaseClient  (LocalScript in StarterPlayer → StarterPlayerScripts)
  Test: press Play in Studio, then press O.
  In your game, call openCase() from your shop button / a RemoteEvent instead.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local CaseOpening = require(ReplicatedStorage:WaitForChild("CaseOpening"))
local scene = workspace:WaitForChild("CaseScene")
scene:WaitForChild("Toolbox"):WaitForChild("Root")

CaseOpening.Prepare(scene) -- closes the lid and hides the swatch until the reveal

local current
local function openCase(itemName, rarity)
	if current then return end
	current = CaseOpening.Play(scene, {
		name = itemName or "NEBULA",
		rarity = rarity or "Epic",
		onEquip = function(equipped)
			-- e.g. ReplicatedStorage.Remotes.EquipItem:FireServer(itemName, equipped)
		end,
		onCollect = function()
			current = nil
			-- e.g. ReplicatedStorage.Remotes.CollectItem:FireServer(itemName)
		end,
	})
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.O then openCase() end
end)
