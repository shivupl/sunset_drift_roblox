--!strict
-- PANEL's menu on the garage's MODS page (Shared.CarMods), in the items' panel
-- in place of its cards: the ready-made builds, big, and under them the page's
-- four sections as squares (the owner, 2026-12-27: "add "builds" back to layout
-- 3 as a bigger thing and have the other as squares below"), each a tile with
-- the car on it and how many of its things are on. What a tile opens is
-- ModsPlain. What is in a section: Shared.StreetKits/Menu.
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
local ModsTouch = require(script.Parent:WaitForChild("ModsTouch"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsMenu = {}

-- Drawing pixels. `gap`: between tiles; `big`: the least of the room's height
-- BUILDS has: with less, the squares stand in one row, not two by two; `face`:
-- the build on BUILDS' tile while none is on (Stripped).
local M = { face = 3, gap = 6, badge = 20, big = 0.27, least = 10 }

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

-- The car answers on PANEL too, as it does in the other looks (the owner,
-- 2026-12-27: "the other 2 layouts i like the hover effect that they have ... try
-- to do the same for layout 3"): the panel of the car under the pointer lights,
-- and tapped it opens its section, or shows its line on the page that is open
-- (`here`). A line lights its own part (ModsPlain); this menu's tiles and the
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

-- The page's menu, all of it in sight (`h`: the room's height).
function ModsMenu.sections(grid: ScrollingFrame, ctx: Types.Ctx, mods: Types.Mods, w: number, h: number, letters: number): () -> ()
	local root = Make.frame(grid, "Sections")
	root.Size = UDim2.fromOffset(w, h)
	local paints: { () -> () } = {}

	local function tile(section: CarMods.Section, x: number, y: number, tileW: number, tileH: number, size: number, draw: (picture: Frame) -> ())
		local b = button(root, "Section_" .. section.id)
		b.BackgroundTransparency = 0
		b.BackgroundColor3 = Theme.color.line
		b.ClipsDescendants = true
		Make.corner(b, Theme.radius.md)
		b.Size = UDim2.fromOffset(tileW, tileH)
		b.Position = UDim2.fromOffset(x, y)
		local picture = Make.frame(b, "Picture")
		picture.Size = UDim2.fromScale(1, 1)
		draw(picture)
		-- The foot darkens, so the name reads over the car.
		local shade = Make.frame(b, "Shade", Theme.color.ground, 0)
		shade.Size = UDim2.fromScale(1, 1)
		shade.ZIndex = 2
		Make.corner(shade, Theme.radius.md)
		local fall = Instance.new("UIGradient")
		fall.Rotation = 90
		fall.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.9), NumberSequenceKeypoint.new(1, 0.1) })
		fall.Parent = shade
		local pad = if tileW < 90 then 5 else 8
		local name = Make.text(b, "Label", string.upper(ModsMenu.name(section)), Theme.type.title, Theme.color.text)
		name.ZIndex = 3
		name.TextScaled = true
		name.TextXAlignment = Enum.TextXAlignment.Left
		name.AnchorPoint = Vector2.new(0, 1)
		name.Position = UDim2.new(0, pad, 1, -4)
		name.Size = UDim2.new(1, -2 * pad, 0, size + 8)
		local cap = Instance.new("UITextSizeConstraint")
		cap.MaxTextSize, cap.MinTextSize = size, M.least
		cap.Parent = name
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

	-- Two by two, or in one row where that leaves BUILDS too little.
	local n = #mods.sections
	local cols = 2
	local side = math.floor((w - M.gap) / 2)
	local rows = math.ceil(n / cols)
	if h - rows * (side + M.gap) < h * M.big then
		cols, rows = n, 1
		side = math.floor((w - (n - 1) * M.gap) / n)
	end
	local top = h - rows * (side + M.gap)
	local builds = CarMods.section(mods.carId, "builds")
	if builds then
		-- (In the build that is on, or else the one that shows most.)
		local pictured = mods.builds[M.face]
		for _, build in mods.builds do
			if mods.wears(build) then
				pictured = build
			end
		end
		tile(builds, 0, 0, w, top, letters + 4, function(picture)
			ModPicture.build(picture, mods.carId, pictured, mods.car)
		end)
	end
	for i, section in mods.sections do
		local x, y = ((i - 1) % cols) * (side + M.gap), top + M.gap + ((i - 1) // cols) * (side + M.gap)
		tile(section, x, y, side, side, letters, function(picture)
			ModPicture.section(picture, mods.carId, section, mods.car)
		end)
	end
	return function()
		for _, paint in paints do
			paint()
		end
	end
end

return ModsMenu
