--!strict
-- MODS' looks, while the owner chooses. The first five (WALKAROUND, HIGHLIGHT,
-- BLUEPRINT, TOUR, PANEL; commit 6e0e00f) came to PANEL on 2026-12-27: "ok
-- pannel looks good but try to see what you can do to better organize and
-- present the stuff as seemlessly as possible ... make a couple variations".
-- These are those: the same three sections (ModsSet) in one style (ModsForm),
-- laid out four ways, and PANEL itself as it was, to compare. The chip over
-- the car walks them, the LocalPlayer attribute ModsLook holds the one
-- showing. When one is picked, the chip, the attribute and the others go.
local Players = game:GetService("Players")

local ModsForm = require(script.Parent:WaitForChild("ModsForm"))
local ModsList = require(script.Parent:WaitForChild("ModsList"))
local ModsBoard = require(script.Parent:WaitForChild("ModsBoard"))
local ModsDock = require(script.Parent:WaitForChild("ModsDock"))
local ModsCar = require(script.Parent:WaitForChild("ModsCar"))
local Types = require(script.Parent.Parent.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsLooks = {}

ModsLooks.ATTRIBUTE = "ModsLook"

type Build = (area: ModsForm.Area, ctx: Types.Ctx, mods: Types.Mods) -> ModsForm.Layer
local ORDER: { { id: string, name: string, build: Build? } } = {
	{ id = "list", name = "LIST", build = ModsList.build },
	{ id = "board", name = "BOARD", build = ModsBoard.build },
	{ id = "dock", name = "DOCK", build = ModsDock.build },
	{ id = "car", name = "ON CAR", build = ModsCar.build },
	{ id = "panel", name = "PANEL" },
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

-- The look showing, built; nil: the panel's own.
function ModsLooks.build(): Build?
	return ORDER[index()].build
end

return ModsLooks
