--!strict
-- A pack's real car, drawn alone as it comes (UI/OwnCar), where its picture is
-- small and has no place behind it: the purchase's sheet, the reveal and the
-- showroom's tile. The store's big pictures are photographs (Make.art.packScene;
-- the owner, 2027-01-01, of the Kabris drawn in the dunes: "the main image for it
-- should be an image, not a 3d render").
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ModShow = require(Shared:WaitForChild("ModShow"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local OwnCar = require(UI:WaitForChild("OwnCar"))

local PackCar = {}

function PackCar.has(id: string): boolean
	return ModShow.of(id) ~= nil
end

-- Its painting until it is drawn.
function PackCar.alone(parent: GuiObject, id: string)
	local art = Make.image(parent, "Painting", Make.art.packCar[id])
	art.ScaleType = Enum.ScaleType.Fit
	art.Size = UDim2.fromScale(1, 1)
	local box = Make.frame(parent, "Car")
	box.Size = UDim2.fromScale(1, 1)
	box.ZIndex = 2
	OwnCar.draw(box, OwnCar.pack(id), function(on: boolean)
		art.Visible = not on
	end, "page")
end

return PackCar
