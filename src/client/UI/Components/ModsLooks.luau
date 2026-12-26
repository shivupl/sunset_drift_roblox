--!strict
-- MODS' five looks, while the owner chooses (2026-12-27: "come up with clean
-- functional layouts for this mod thing as a whole ... implement a couple ideas
-- that i can cycle through"): the chip over the car walks them, the
-- LocalPlayer attribute ModsLook holds the one showing. "panel" is the page as
-- it was before (ModsMenu, in the items' panel: "not bad at all"). When one is
-- picked, the chip, the attribute and the others go.
local Players = game:GetService("Players")

local ModsKit = require(script.Parent:WaitForChild("ModsKit"))
local ModsWalk = require(script.Parent:WaitForChild("ModsWalk"))
local ModsPanels = require(script.Parent:WaitForChild("ModsPanels"))
local ModsPlan = require(script.Parent:WaitForChild("ModsPlan"))
local ModsTour = require(script.Parent:WaitForChild("ModsTour"))
local Types = require(script.Parent.Parent.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsLooks = {}

ModsLooks.ATTRIBUTE = "ModsLook"

type Build = (area: ModsKit.Area, ctx: Types.Ctx, mods: Types.Mods) -> ModsKit.Layer
local ORDER: { { id: string, name: string, build: Build? } } = {
	{ id = "walk", name = "WALKAROUND", build = ModsWalk.build },
	{ id = "panels", name = "HIGHLIGHT", build = ModsPanels.build },
	{ id = "plan", name = "BLUEPRINT", build = ModsPlan.build },
	{ id = "tour", name = "TOUR", build = ModsTour.build },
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
