--!strict
-- The drive menu: the three drives a player chooses between (Shared
-- .DriveChoices has the owner's words, the names and the sizes). The top
-- row's DRIVE button opens and shuts it, while driving our own car or the
-- kit car. Two of the drives are tunes of our own car (DriftStyle.setDrive);
-- the third swaps in the A-Chassis kit car (KitCar.pick) and is the one
-- with TUNE (the kit car's sliders).
--
-- Three layouts for the owner to pick from, stepped by its LAYOUT button
-- (the LocalPlayer's attribute DriveMenuLook): `cards`, `rail`, `ladder`.
-- Built from the UI kit (UI/Make, UI/Components/Button, Shared.UI.Theme),
-- in reference pixels scaled as one piece (Theme.fit).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local DriftStyle = require(script.Parent.DriftStyle)
local KitCar = require(script.Parent.KitCar)

local DriveMenu = {}

local LOOK_ATTRIBUTE = "DriveMenuLook"
local D = DriveChoices

local gui: ScreenGui? = nil
local isOpen = false
-- Until when a car swap asked from the menu may keep the seat empty.
local swapUntil = 0

local function lookId(): string
	local want = Players.LocalPlayer:GetAttribute(LOOK_ATTRIBUTE)
	return if type(want) == "string" and table.find(D.looks, want) then want else D.looks[1]
end

local function currentChoice(): DriveChoices.Choice
	return D.current(KitCar.currentId(), DriftStyle.clip())
end

-- The choices the place can give: the kit car's only where the kit is.
local function offered(): { DriveChoices.Choice }
	local list = {}
	for _, c in D.choices do
		if c.kit == nil or KitCar.has(c.kit) then
			table.insert(list, c)
		end
	end
	return list
end

local draw: () -> ()

local function pick(c: DriveChoices.Choice)
	if c.kit then
		if KitCar.currentId() ~= c.kit then
			swapUntil = os.clock() + D.swapSeconds
		end
		KitCar.pick(c.kit, true)
	else
		if KitCar.currentId() then
			swapUntil = os.clock() + D.swapSeconds
			KitCar.pick("", true)
		end
		if c.feel then
			DriftStyle.setDrive(c.feel, c.clip)
		end
	end
	draw()
end

local function tune()
	DriveMenu.close()
	if not KitCar.tuneOpen() then
		KitCar.tune()
	end
end

local function nextLook()
	local i = table.find(D.looks, lookId()) or 0
	Players.LocalPlayer:SetAttribute(LOOK_ATTRIBUTE, D.looks[i % #D.looks + 1])
end

-- The title as every screen's: English in its role, the Arabic after it.
local function title(parent: Instance, width: number, height: number): Frame
	local row = Make.frame(parent, "Title")
	row.Size = UDim2.fromOffset(width, height)
	local en = Make.text(row, "English", D.title, Theme.type.title)
	en.Size = UDim2.new(0.5, 0, 1, 0)
	local ar = Make.text(row, "Arabic", D.titleArabic, Theme.type.arabic, Theme.color.textDim)
	ar.TextSize = math.floor(Theme.type.title.size * 1.15 + 0.5)
	ar.AnchorPoint = Vector2.new(1, 0)
	ar.Position = UDim2.fromScale(1, 0)
	ar.Size = UDim2.new(0.5, 0, 1, 0)
	ar.TextXAlignment = Enum.TextXAlignment.Right
	return row
end

-- A panel's ground: the dusk panel with its hairline.
local function ground(parent: Instance, name: string, size: Vector2): Frame
	local f = Make.frame(parent, name, Theme.color.panel, Theme.alpha.panel)
	f.Size = UDim2.fromOffset(size.X, size.Y)
	f.Active = true
	Make.corner(f, Theme.radius.lg)
	Make.stroke(f, Theme.color.line, Theme.stroke.hair)
	return f
end

-- One drive as a card or a row: a block that turns light when it is the
-- one picked (the UI's selection is inversion), its name and, where the
-- layout has it, the Arabic.
local function block(parent: Instance, c: DriveChoices.Choice, size: Vector2, on: boolean, stacked: boolean, arabic: boolean): TextButton
	local b = Instance.new("TextButton")
	b.Name = c.id
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	b.Text = ""
	b.Size = UDim2.fromOffset(size.X, size.Y)
	b.BackgroundColor3 = if on then Theme.color.text else Theme.color.panelHi
	b.Parent = parent
	Make.corner(b, Theme.radius.md)
	Make.stroke(b, if on then Theme.color.text else Theme.color.line, if on then Theme.stroke.picked else Theme.stroke.hair)
	local ink = if on then Theme.color.ink else Theme.color.text
	local second = if on then Theme.color.ink else Theme.color.textDim
	if stacked then
		-- A card: the Arabic large in its middle, the name at its foot.
		local ar = Make.text(b, "Arabic", c.arabic, Theme.type.arabic, ink)
		ar.TextSize = Theme.type.hero.size
		ar.TextXAlignment = Enum.TextXAlignment.Center
		ar.Size = UDim2.new(1, 0, 0.62, 0)
		local en = Make.text(b, "Name", c.name, Theme.type.title, ink)
		en.TextXAlignment = Enum.TextXAlignment.Center
		en.Position = UDim2.fromScale(0, 0.62)
		en.Size = UDim2.new(1, 0, 0.3, 0)
	else
		local pad = Theme.space.md
		local en = Make.text(b, "Name", c.name, Theme.type.title, ink)
		en.Position = UDim2.fromOffset(pad, 0)
		en.Size = UDim2.new(if arabic then 0.6 else 1, -pad, 1, 0)
		if arabic then
			local ar = Make.text(b, "Arabic", c.arabic, Theme.type.arabic, second)
			ar.TextSize = math.floor(Theme.type.title.size * 1.15 + 0.5)
			ar.TextXAlignment = Enum.TextXAlignment.Right
			ar.AnchorPoint = Vector2.new(1, 0)
			ar.Position = UDim2.new(1, -pad, 0, 0)
			ar.Size = UDim2.new(0.4, -pad, 1, 0)
		end
	end
	b.Activated:Connect(function()
		pick(c)
	end)
	return b
end

local function place(o: GuiObject, x: number, y: number)
	o.Position = UDim2.fromOffset(x, y)
end

-- A panel in the middle of the screen: two cards, a line, the tuned car's
-- wider card with TUNE on it.
local function cards(root: Frame)
	local L = D.cards
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.AutoButtonColor = false
	scrim.Text = ""
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = Theme.color.scrim
	scrim.BackgroundTransparency = D.scrim
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.Parent = root
	scrim.Activated:Connect(DriveMenu.close)
	local list = offered()
	local width = 2 * L.pad
	for i, c in list do
		width += (if c.kit then L.wide else L.card.X) + (if i > 1 then L.gap else 0) + (if c.kit and i > 1 then L.gap + 1 else 0)
	end
	local panel = ground(root, "Panel", Vector2.new(math.max(width, 2 * L.pad + 260), L.panel.Y))
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	local inner = panel.Size.X.Offset - 2 * L.pad
	place(title(panel, inner, L.head), L.pad, L.pad / 2)
	local top = L.pad / 2 + L.head + L.gap / 2
	local x = L.pad + (inner - (width - 2 * L.pad)) / 2
	local now = currentChoice()
	for i, c in list do
		if c.kit and i > 1 then
			-- The tuned car stands apart from the two ready-made ones.
			local line = Make.frame(panel, "Line", Theme.color.line)
			line.Size = UDim2.fromOffset(1, L.card.Y)
			place(line, x + L.gap, top)
			x += 2 * L.gap + 1
		elseif i > 1 then
			x += L.gap
		end
		local w = if c.kit then L.wide else L.card.X
		local on = c.id == now.id
		local b = block(panel, c, Vector2.new(w, L.card.Y), on, true, true)
		place(b, x, top)
		if c.kit then
			-- TUNE on its card: the one orange on the screen, live once
			-- you are in that car.
			local tb = Button.new(b, { text = D.tune, kind = "primary", width = w - 2 * L.gap, height = D.press, style = Theme.type.label, onActivated = tune })
			tb.root.AnchorPoint = Vector2.new(0.5, 1)
			tb.root.Position = UDim2.new(0.5, 0, 1, -L.gap / 2)
			tb.setEnabled(on)
			for _, d in b:GetChildren() do
				if d:IsA("TextLabel") then
					d.Size = UDim2.new(1, 0, if d.Name == "Arabic" then 0.42 else 0.2, 0)
					d.Position = UDim2.fromScale(0, if d.Name == "Arabic" then 0.02 else 0.42)
				end
			end
		end
		x += w
	end
	local foot = top + L.card.Y + L.gap
	local back = Button.new(panel, { text = D.back, kind = "secondary", width = 96, height = D.press, style = Theme.type.label, onActivated = DriveMenu.close })
	place(back.root, L.pad, foot)
	local lay = Button.new(panel, { text = `{D.layout} {table.find(D.looks, lookId())}/{#D.looks}`, kind = "quiet", width = 110, height = D.press, style = Theme.type.label, onActivated = nextLook })
	lay.root.AnchorPoint = Vector2.new(1, 0)
	lay.root.Position = UDim2.fromOffset(panel.Size.X.Offset - L.pad, foot)
end

-- A strip under the top row, nothing over the road: three slanted blocks
-- and TUNE, English only.
local function rail(root: Frame)
	local L = D.rail
	local row = Make.frame(root, "Rail")
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, L.top)
	row.Size = UDim2.fromOffset(0, D.press)
	row.AutomaticSize = Enum.AutomaticSize.X
	Make.list(row, false, L.gap)
	local now = currentChoice()
	local order = 0
	local function gap()
		order += 1
		local g = Make.frame(row, "Gap")
		g.LayoutOrder = order
		g.Size = UDim2.fromOffset(L.group - L.gap, 1)
	end
	local list = offered()
	for i, c in list do
		if c.kit and i > 1 then
			gap()
		end
		order += 1
		local on = c.id == now.id
		local b = Button.new(row, {
			text = c.name,
			kind = if on then "light" else "secondary",
			width = L.block,
			height = D.press,
			style = Theme.type.label,
			onActivated = function()
				pick(c)
			end,
		})
		b.root.Name = c.id
		b.root.LayoutOrder = order
		if c.kit then
			order += 1
			local tb = Button.new(row, { text = D.tune, kind = "primary", width = L.tune, height = D.press, style = Theme.type.label, onActivated = tune })
			tb.root.Name = "Tune"
			tb.root.LayoutOrder = order
			tb.setEnabled(on)
		end
	end
	gap()
	order += 1
	local lay = Button.new(row, { text = `{D.layout} {table.find(D.looks, lookId())}/{#D.looks}`, kind = "quiet", width = 104, height = D.press, style = Theme.type.label, onActivated = nextLook })
	lay.root.Name = "Layout"
	lay.root.LayoutOrder = order
end

-- A panel at the right edge: three rows stacked, English and Arabic on
-- each, TUNE under the last.
local function ladder(root: Frame)
	local L = D.ladder
	local list = offered()
	local inner = L.width - 2 * L.pad
	local rowHeight = D.press
	local panel = ground(root, "Panel", Vector2.new(L.width, 100))
	panel.AnchorPoint = Vector2.new(1, 0.5)
	panel.Position = UDim2.new(1, -L.side, 0.5, 0)
	place(title(panel, inner, L.head), L.pad, L.pad / 2)
	local y = L.pad / 2 + L.head + L.gap / 2
	local now = currentChoice()
	for i, c in list do
		if c.kit and i > 1 then
			local line = Make.frame(panel, "Line", Theme.color.line)
			line.Size = UDim2.fromOffset(inner, 1)
			place(line, L.pad, y)
			y += L.gap + 1
		end
		local on = c.id == now.id
		local b = block(panel, c, Vector2.new(inner, rowHeight), on, false, true)
		place(b, L.pad, y)
		y += rowHeight + L.gap
		if c.kit then
			local tb = Button.new(panel, { text = D.tune, kind = "primary", width = inner, height = rowHeight, style = Theme.type.label, onActivated = tune })
			place(tb.root, L.pad, y)
			tb.setEnabled(on)
			y += rowHeight + L.gap
		end
	end
	local back = Button.new(panel, { text = D.back, kind = "secondary", width = 90, height = rowHeight, style = Theme.type.label, onActivated = DriveMenu.close })
	place(back.root, L.pad, y)
	local lay = Button.new(panel, { text = `{D.layout} {table.find(D.looks, lookId())}/{#D.looks}`, kind = "quiet", width = 108, height = rowHeight, style = Theme.type.label, onActivated = nextLook })
	lay.root.AnchorPoint = Vector2.new(1, 0)
	lay.root.Position = UDim2.fromOffset(L.width - L.pad, y)
	panel.Size = UDim2.fromOffset(L.width, y + rowHeight + L.pad)
end

local LAYOUTS: { [string]: (Frame) -> () } = { cards = cards, rail = rail, ladder = ladder }

draw = function()
	if gui then
		gui:Destroy()
		gui = nil
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not isOpen or not playerGui then
		return
	end
	local made = Instance.new("ScreenGui")
	made.Name = "DriveMenu"
	made.ResetOnSpawn = false
	made.DisplayOrder = D.displayOrder
	-- Drawn in reference pixels and scaled as one piece: the root is the
	-- whole screen once its scale is on it, so a layout places itself by
	-- the screen's edges and middle. (A ScreenGui has no size of its own
	-- until it is in the PlayerGui: it reads 800 x 600.)
	local camera = workspace.CurrentCamera
	local s = Theme.fit(Kit.isTouch(), if camera then camera.ViewportSize else Theme.ref.phone)
	local root = Make.frame(made, "Root")
	root.Size = UDim2.fromScale(1 / s, 1 / s)
	Make.scale(root).Scale = s
	made:SetAttribute("Look", lookId())
	LAYOUTS[lookId()](root)
	made.Parent = playerGui
	gui = made
end

function DriveMenu.isOpen(): boolean
	return isOpen
end

function DriveMenu.open()
	-- The kit car's sliders give way to the menu they were opened from.
	if KitCar.tuneOpen() then
		KitCar.tune()
	end
	isOpen = true
	draw()
end

function DriveMenu.close()
	isOpen = false
	draw()
end

function DriveMenu.toggle()
	if isOpen then
		DriveMenu.close()
	else
		DriveMenu.open()
	end
end

-- Out of every car: the menu goes with the drive it picks.
local function watch(character: Model)
	local hum = character:WaitForChild("Humanoid", 10)
	if not hum or not hum:IsA("Humanoid") then
		return
	end
	hum:GetPropertyChangedSignal("SeatPart"):Connect(function()
		-- A kit car is swapped in through a moment out of the seat: the
		-- menu stays for that.
		if hum.SeatPart == nil and isOpen then
			local wait = math.max(D.leaveSeconds, swapUntil - os.clock())
			task.delay(wait, function()
				if hum.SeatPart == nil and isOpen then
					DriveMenu.close()
				end
			end)
		elseif isOpen then
			draw()
		end
	end)
end

function DriveMenu.start()
	local player = Players.LocalPlayer
	-- A car starts on one of the three (an unpicked car's feel is Main,
	-- which is none of them).
	local first = D.find(D.start)
	if first and first.feel and DriftStyle.clip() == nil then
		DriftStyle.setDrive(first.feel, first.clip)
	end
	DriftStyle.onPicked(function()
		if isOpen then
			draw()
		end
	end)
	player:GetAttributeChangedSignal(LOOK_ATTRIBUTE):Connect(function()
		if isOpen then
			draw()
		end
	end)
	player.CharacterAdded:Connect(function(character)
		task.spawn(watch, character)
	end)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return DriveMenu
