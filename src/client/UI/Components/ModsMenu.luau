--!strict
-- PANEL's menu on the garage's MODS page (Shared.CarMods), in the items' panel
-- in place of its cards: the kit's families, each a tile with the car's own
-- part on it and how many of its parts are changed. What a tile opens is
-- ModsPlain. What is in a family: Shared.StreetKits/Menu.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Loc = require(UI:WaitForChild("Loc"))
local Motion = require(UI:WaitForChild("Motion"))
local Hover = require(Client:WaitForChild("Hover"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsMenu = {}

-- Drawing pixels. `gap`: between tiles. `wide`: BUILDS' tile is this much
-- taller than the rest.
local M = { gap = 6, wide = 1.15, badge = 20 }

-- The family's name as it is written.
function ModsMenu.name(family: CarMods.Family): string
	return Loc.t("garage.view." .. family.id, nil, family.name)
end

local function press(o: GuiObject): (boolean) -> ()
	local scale = Make.scale(o)
	return function(down: boolean)
		Motion.press(scale, down)
	end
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

-- The page's menu: the ready-made builds across the top, a tile a family
-- under them, all in sight (`h`: the room's height).
function ModsMenu.families(grid: ScrollingFrame, ctx: Types.Ctx, mods: Types.Mods, w: number, h: number, letters: number): () -> ()
	local root = Make.frame(grid, "Families")
	root.Size = UDim2.fromOffset(w, h)
	local rows = math.ceil((#mods.families - 1) / 2)
	local tileH = math.floor((h - rows * M.gap) / (rows + M.wide))
	local tileW = math.floor((w - M.gap) / 2)
	local paints: { () -> () } = {}
	for i, family in mods.families do
		local wide = i == 1
		local b = button(root, "Family_" .. family.id)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = Theme.color.line
		b.ClipsDescendants = true
		Make.corner(b, Theme.radius.md)
		local n = i - 2
		-- (One left over in the last row takes the row.)
		local alone = not wide and i == #mods.families and n % 2 == 0
		local th = if wide then h - rows * (tileH + M.gap) else tileH
		b.Size = UDim2.fromOffset(if wide or alone then w else tileW, th)
		b.Position = if wide then UDim2.new() else UDim2.fromOffset((n % 2) * (tileW + M.gap), h - (rows - n // 2) * (tileH + M.gap) + M.gap)
		local picture = Make.frame(b, "Picture")
		picture.Size = UDim2.fromScale(if wide then 0.6 else 1, 1)
		picture.Position = UDim2.fromScale(if wide then 0.4 else 0, 0)
		ModPicture.family(picture, mods.carId, family, mods.car)
		-- The foot darkens, so the name reads over the car.
		local shade = Make.frame(b, "Shade", Theme.color.ground, 0)
		shade.Size = UDim2.fromScale(1, 1)
		shade.ZIndex = 2
		Make.corner(shade, Theme.radius.md)
		local fall = Instance.new("UIGradient")
		fall.Rotation = if wide then 0 else 90
		fall.Transparency = if wide
			then NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) })
			else NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.9), NumberSequenceKeypoint.new(1, 0.1) })
		fall.Parent = shade
		local name = Make.text(b, "Label", ModsMenu.name(family), Theme.type.title, Theme.color.text)
		name.ZIndex = 3
		name.TextSize = if wide then letters + 4 else letters
		name.AnchorPoint = Vector2.new(0, if wide then 0.5 else 1)
		name.Position = if wide then UDim2.new(0, 10, 0.5, 0) else UDim2.new(0, 8, 1, -4)
		name.Size = UDim2.new(1, -16, 0, letters + 8)
		-- How many of its parts are changed; on BUILDS the build it wears.
		local badge = Make.frame(b, "Count", Theme.color.gold, 0)
		badge.ZIndex = 3
		badge.AnchorPoint = Vector2.new(1, 0)
		badge.Position = UDim2.new(1, -6, 0, 6)
		badge.Size = UDim2.fromOffset(M.badge, M.badge)
		Make.corner(badge, Theme.radius.pill)
		local count = Make.text(badge, "Amount", "", Theme.type.number, Theme.color.goldInk)
		count.TextSize = 14
		count.TextXAlignment = Enum.TextXAlignment.Center
		count.Size = UDim2.fromScale(1, 1)
		count.ZIndex = 3
		table.insert(paints, function()
			local on = if wide then 0 else mods.count(family)
			badge.Visible = on > 0
			count.Text = tostring(on)
		end)
		ctx.tap(b, grid, function()
			mods.open(family.id)
		end, press(b))
		Hover.watch(b, function(over: boolean)
			b.BackgroundColor3 = if over then Theme.color.line:Lerp(Theme.color.text, 0.12) else Theme.color.line
		end)
	end
	return function()
		for _, paint in paints do
			paint()
		end
	end
end

return ModsMenu
