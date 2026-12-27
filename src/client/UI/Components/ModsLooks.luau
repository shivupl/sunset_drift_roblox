--!strict
-- MODS' looks, while the owner chooses. Of the five of 2026-12-27 (LIST,
-- BOARD, DOCK, ON CAR, PANEL; commit 1f3d6bc) they kept three the same day:
-- "ok keep 2 and 3. for 5 - make a version where the menus beyond the images
-- for options are completely differnt and more clear fuck asthetics just as
-- clear as possible. 2 and 3 look solid but just itterate and imrpove both for
-- complete optimzal clarity". BOARD and DOCK are in one style
-- (ModsForm); PANEL is ModsPlain. The chip over the car walks them, the LocalPlayer
-- attribute ModsLook holds the one showing. When one is picked, the chip, the
-- attribute and the others go.
local Players = game:GetService("Players")

local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsBoard = require(script.Parent:WaitForChild("ModsBoard"))
local ModsDock = require(script.Parent:WaitForChild("ModsDock"))
local ModsPlain = require(script.Parent:WaitForChild("ModsPlain"))
local Types = require(script.Parent.Parent.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsLooks = {}

ModsLooks.ATTRIBUTE = "ModsLook"

type Build = (area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods) -> ModsForm.Layer
local ORDER: { { id: string, name: string, build: Build } } = {
	{ id = "board", name = "BOARD", build = ModsBoard.build },
	{ id = "dock", name = "DOCK", build = ModsDock.build },
	{ id = "panel", name = "PANEL", build = ModsPlain.build },
}

local function index(): number
	local id = Players.LocalPlayer:GetAttribute(ModsLooks.ATTRIBUTE)
	for i, look in ORDER do
		if look.id == id then
			return i
		end
	end
	return 1
end

-- What the chip says.
function ModsLooks.name(): string
	local i = index()
	return `{ORDER[i].name} {i}/{#ORDER}`
end

function ModsLooks.next()
	Players.LocalPlayer:SetAttribute(ModsLooks.ATTRIBUTE, ORDER[index() % #ORDER + 1].id)
end

-- What draws the look showing.
function ModsLooks.build(): Build
	return ORDER[index()].build
end

return ModsLooks
