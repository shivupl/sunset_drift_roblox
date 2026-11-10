--!strict
-- The looks the menu's CARS and PLATES are drawn in (ui-polish,
-- 2026-11-09; the owner: "PC needs some work still ... make a couple
-- versions"), as the garage has its layouts (Garage/Looks/Layouts).
--
--   SHOWROOM  the picked car first: big on a stage at the left with its
--             lines, the list beside it. A phone's only look (the owner
--             picked it there, 2026-10-12), and a PC's first.
--   GRID      the list first, a PC's: every car on one screen, the picked
--             one in a tray along the foot (Looks/Grid).
--
-- The choice is the LocalPlayer attribute MenuLook (it lasts the session),
-- picked in Settings' MENU LAYOUT row, a PC's. SETTINGS is the BOARD in
-- either.
local Players = game:GetService("Players")

local Client = script.Parent.Parent.Parent
local Kit = require(Client:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local Showroom = require(script.Parent:WaitForChild("Showroom"))
local Grid = require(script.Parent:WaitForChild("Grid"))

local MenuLooks = {}

MenuLooks.ATTRIBUTE = "MenuLook"

local SHOWROOM: Types.Layout = { id = "showroom", name = "SHOWROOM", build = Showroom.build }
local GRID: Types.Layout = { id = "grid", name = "GRID", build = Grid.build }

MenuLooks.phone = { SHOWROOM } :: { Types.Layout }
MenuLooks.pc = { SHOWROOM, GRID } :: { Types.Layout }

function MenuLooks.all(): { Types.Layout }
	return if Kit.isTouch() then MenuLooks.phone else MenuLooks.pc
end

function MenuLooks.current(): Types.Layout
	local id = Players.LocalPlayer:GetAttribute(MenuLooks.ATTRIBUTE)
	local list = MenuLooks.all()
	for _, l in list do
		if l.id == id then
			return l
		end
	end
	return list[1]
end

function MenuLooks.set(id: string)
	Players.LocalPlayer:SetAttribute(MenuLooks.ATTRIBUTE, id)
end

return MenuLooks
