--!strict
-- PANEL's menu on the garage's MODS page (Shared.CarMods), in the items' panel
-- in place of its cards: the page's four sections, each a tile with the car on
-- it and how many of its things are on. What a tile opens is ModsPlain. What is
-- in a section: Shared.StreetKits/Menu.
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

-- Drawing pixels. `gap`: between tiles.
local M = { gap = 6, badge = 20 }

-- A section's name, and a group's in it, as they are written.
function ModsMenu.name(section: CarMods.Section): string
	return Loc.t("garage.mods." .. section.id, nil, section.name)
end

function ModsMenu.group(group: CarMods.Group): string?
	return if group.name then Loc.t("garage.mods." .. group.id, nil, group.name) else nil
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

-- The page's menu: the sections one over the other, or two by two where the room
-- is wider than it is high, all in sight (`h`: the room's
-- height).
function ModsMenu.sections(grid: ScrollingFrame, ctx: Types.Ctx, mods: Types.Mods, w: number, h: number, letters: number): () -> ()
	local root = Make.frame(grid, "Sections")
	root.Size = UDim2.fromOffset(w, h)
	local cols = if h > w then 1 else 2
	local rows = math.ceil(#mods.sections / cols)
	local tileH = math.floor((h - (rows - 1) * M.gap) / rows)
	local tileW = math.floor((w - (cols - 1) * M.gap) / cols)
	local paints: { () -> () } = {}
	for i, section in mods.sections do
		local b = button(root, "Section_" .. section.id)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = Theme.color.line
		b.ClipsDescendants = true
		Make.corner(b, Theme.radius.md)
		b.Size = UDim2.fromOffset(tileW, tileH)
		b.Position = UDim2.fromOffset(((i - 1) % cols) * (tileW + M.gap), ((i - 1) // cols) * (tileH + M.gap))
		local picture = Make.frame(b, "Picture")
		picture.Size = UDim2.fromScale(1, 1)
		ModPicture.section(picture, mods.carId, section, mods.car)
		-- The foot darkens, so the name reads over the car.
		local shade = Make.frame(b, "Shade", Theme.color.ground, 0)
		shade.Size = UDim2.fromScale(1, 1)
		shade.ZIndex = 2
		Make.corner(shade, Theme.radius.md)
		local fall = Instance.new("UIGradient")
		fall.Rotation = 90
		fall.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.9), NumberSequenceKeypoint.new(1, 0.1) })
		fall.Parent = shade
		local name = Make.text(b, "Label", string.upper(ModsMenu.name(section)), Theme.type.title, Theme.color.text)
		name.ZIndex = 3
		name.TextSize = letters
		name.AnchorPoint = Vector2.new(0, 1)
		name.Position = UDim2.new(0, 8, 1, -4)
		name.Size = UDim2.new(1, -16, 0, letters + 8)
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
			local on = mods.count(section)
			badge.Visible = on > 0
			count.Text = tostring(on)
		end)
		ctx.tap(b, grid, function()
			mods.open(section.id)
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
