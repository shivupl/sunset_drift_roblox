--!strict
-- What MODS' looks share of the page: a section's and a group's names as they are
-- written, a bare button, and the car's answer to the pointer on PANEL (its menu
-- and pages: ModsPlain). What is in a section: Shared.StreetKits/Menu.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Loc = require(UI:WaitForChild("Loc"))
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsMenu = {}

-- A section's name, and a group's in it, as they are written.
function ModsMenu.name(section: CarMods.Section): string
	return Loc.t("garage.mods." .. section.id, nil, section.name)
end

function ModsMenu.group(group: CarMods.Group): string?
	return if group.name then Loc.t("garage.mods." .. group.id, nil, group.name) else nil
end

local function button(parent: Instance, name: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Parent = parent
	return b
end

ModsMenu.button = button

-- The car answers on PANEL too, as it does in the other looks (the owner,
-- 2026-12-27: "the other 2 layouts i like the hover effect that they have ... try
-- to do the same for layout 3"): the panel of the car under the pointer lights,
-- and tapped it opens its section, or shows its line on the page that is open
-- (`here`). A line lights its own part (ModsPlain); the menu's tiles and the
-- builds light nothing: "the hover should be for each individual part not for the
-- larger menu options".
-- The item a page is opened for.
ModsMenu.sought = nil :: string?
function ModsMenu.touch(ctx: Types.Ctx, mods: Types.Mods, here: ((item: CarMods.Item) -> ())?): ModsTouch.Touch
	return ModsTouch.new(ctx, mods, {
		tap = function(panel)
			if not panel then
				return
			end
			local now = mods.section
			local s, item = CarMods.behind(mods.carId, now or mods.sections[1], panel.id)
			if not s then
				return
			elseif s ~= now then
				ModsMenu.sought = if item then item.id else nil
				mods.open(s.id)
			elseif item and here then
				here(item)
			end
			if item then
				mods.shot(item.shot, s ~= now)
			end
		end,
	})
end

return ModsMenu
