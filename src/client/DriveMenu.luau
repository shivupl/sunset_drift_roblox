--!strict
-- The drive menu: the three drives a player chooses between (Shared
-- .DriveChoices has the owner's words, the names and the sizes). The top
-- row's DRIVE button opens and shuts it, while driving our own car or the
-- kit car. Two of the drives are tunes of our own car (DriftStyle.setDrive);
-- the third swaps in the A-Chassis kit car (KitCar.pick) and is the one
-- with TUNE (the kit car's sliders).
--
-- Six layouts for the owner to pick from, stepped by its LAYOUT button (the
-- LocalPlayer's attribute DriveMenuLook; DriveChoices.looks has what each
-- is): `posters`, `gate` and `tiles`, built from the UI's own pieces after
-- the owner called the first three "really bad", then those three (`cards`,
-- `rail`, `ladder`: plain rounded boxes), kept. Its ICON button steps the
-- top row's DRIVE icon (DriveChoices.icons). In reference pixels scaled as
-- one piece (Theme.fit).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Panel = require(UI:WaitForChild("Components"):WaitForChild("Panel"))
local Motion = require(UI:WaitForChild("Motion"))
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
-- The next drawing is the menu opening (it arrives), not a redraw.
local fresh = false
-- The drive just tapped: its block pops as it becomes the picked one.
local popped: string? = nil
-- Where the gate's knob stood when last drawn: it slides from there.
local knobAt: number? = nil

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
	popped = c.id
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

-- ---------------------------------------------------------------------
-- The second round (2026-12-14): the UI's own pieces.

local function iconAt(): number
	local n = Players.LocalPlayer:GetAttribute(D.icons.attribute)
	return if type(n) == "number" and D.icons.names[n] ~= nil then n else D.icons.pick
end

local function nextIcon()
	Players.LocalPlayer:SetAttribute(D.icons.attribute, iconAt() % #D.icons.names + 1)
end

-- The top row's DRIVE icon, as it is chosen now; `named`: that one of the
-- set instead (a drive's emblem).
local function iconImage(parent: Instance, size: number, color: Color3, named: string?): ImageLabel
	local I = D.icons
	local cell = ((if named then table.find(I.names, named) else nil) or iconAt()) - 1
	local i = Make.image(parent, "Icon", I.sheet, color)
	i.ImageRectSize = Vector2.new(I.cell, I.cell)
	i.ImageRectOffset = Vector2.new((cell % I.across) * I.cell, math.floor(cell / I.across) * I.cell)
	i.Size = UDim2.fromOffset(size, size)
	return i
end

-- The road dimmed behind a layout that stands in the middle; a tap on it
-- shuts the menu.
local function dim(root: Frame)
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.AutoButtonColor = false
	scrim.Text = ""
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = Theme.color.scrim
	scrim.BackgroundTransparency = D.scrim
	-- Past the safe area on every side: a notch's strip is dimmed too.
	scrim.Position = UDim2.fromScale(-0.5, -0.5)
	scrim.Size = UDim2.fromScale(2, 2)
	scrim.Parent = root
	scrim.Activated:Connect(DriveMenu.close)
end

-- The title: the chosen icon, DRIVE large, its Arabic in gold.
local function head(parent: Instance, height: number): Frame
	local row = Make.frame(parent, "Head")
	row.Size = UDim2.fromOffset(0, height)
	row.AutomaticSize = Enum.AutomaticSize.X
	local list = Make.list(row, false, Theme.space.sm)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	local icon = iconImage(row, math.floor(height * 0.8), Theme.color.gold)
	icon.LayoutOrder = 1
	local en = Make.text(row, "English", D.title, Theme.type.hero)
	en.LayoutOrder = 2
	en.AutomaticSize = Enum.AutomaticSize.X
	en.Size = UDim2.fromOffset(0, height)
	en.TextTruncate = Enum.TextTruncate.None
	local ar = Make.text(row, "Arabic", D.titleArabic, Theme.type.arabic, Theme.color.gold)
	ar.LayoutOrder = 3
	ar.TextSize = math.floor(Theme.type.hero.size * 0.8 + 0.5)
	ar.AutomaticSize = Enum.AutomaticSize.X
	ar.Size = UDim2.fromOffset(0, height)
	ar.TextTruncate = Enum.TextTruncate.None
	return row
end

-- How hard a drive is: its bars lit, the rest dim.
local function bars(parent: Instance, n: number, lit: Color3, off: Color3, offAlpha: number): Frame
	local B = D.level
	local f = Make.frame(parent, "Level")
	f.Size = UDim2.fromOffset(#B.heights * B.width + (#B.heights - 1) * B.gap, B.heights[#B.heights])
	for i, tall in B.heights do
		local bar = Make.frame(f, `Bar{i}`, if i <= n then lit else off, if i <= n then 0 else offAlpha)
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.new(0, (i - 1) * (B.width + B.gap), 1, 0)
		bar.Size = UDim2.fromOffset(B.width, tall)
		Make.corner(bar, 1)
	end
	return f
end

-- A drive's tier: its bars, then its word (EASY, MEDIUM, PRO).
local function tier(parent: Instance, c: DriveChoices.Choice, lit: Color3, off: Color3, offAlpha: number, word: Color3): Frame
	local row = Make.frame(parent, "Tier")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, D.level.heights[#D.level.heights])
	local list = Make.list(row, false, Theme.space.xs + 1)
	list.VerticalAlignment = Enum.VerticalAlignment.Bottom
	bars(row, c.level, lit, off, offAlpha).LayoutOrder = 1
	local w = Make.text(row, "Word", c.tier, Theme.type.label, word)
	w.LayoutOrder = 2
	w.TextSize = D.tierSize
	w.AutomaticSize = Enum.AutomaticSize.X
	w.Size = UDim2.fromOffset(0, D.tierSize)
	w.TextTruncate = Enum.TextTruncate.None
	return row
end

-- What the picked drive is, in a line or two.
local function about(parent: Instance, c: DriveChoices.Choice, size: Vector2): TextLabel
	local t = Make.text(parent, "About", c.about, Theme.type.body, Theme.color.text)
	t.TextSize = D.aboutSize
	t.TextWrapped = true
	t.TextTruncate = Enum.TextTruncate.None
	t.Size = UDim2.fromOffset(size.X, size.Y)
	return t
end

-- BACK and the two buttons the owner chooses with (ICON, LAYOUT), across
-- `width`: BACK at its start, the choosers at its end; `tight`: narrower
-- and all three from the start (the tiles, beside the gas pedal).
local function foot(parent: Instance, width: number, straight: boolean, tight: boolean?): Frame
	local row = Make.frame(parent, "Foot")
	row.Size = UDim2.fromOffset(width, D.press)
	local wb, wi, wl = if tight then 88 else 104, if tight then 88 else 96, if tight then 104 else 112
	local back = Button.new(row, { text = D.back, kind = "secondary", raised = true, tone = Theme.raised.block, round = not straight, straight = straight, width = wb, height = D.press, style = Theme.type.label, onActivated = DriveMenu.close })
	back.root.Name = "Back"
	local lay = Button.new(row, { text = `{D.layout} {table.find(D.looks, lookId())}/{#D.looks}`, kind = "quiet", round = not straight, straight = straight, width = wl, height = D.press, style = Theme.type.label, onActivated = nextLook })
	lay.root.Name = "Layout"
	local ico = Button.new(row, { text = `{D.icons.word} {iconAt()}/{#D.icons.names}`, kind = "quiet", round = not straight, straight = straight, width = wi, height = D.press, style = Theme.type.label, onActivated = nextIcon })
	ico.root.Name = "IconPick"
	if tight then
		ico.root.Position = UDim2.fromOffset(wb + Theme.space.xs, 0)
		lay.root.Position = UDim2.fromOffset(wb + wi + 2 * Theme.space.xs, 0)
	else
		lay.root.AnchorPoint = Vector2.new(1, 0)
		lay.root.Position = UDim2.fromScale(1, 0)
		ico.root.AnchorPoint = Vector2.new(1, 0)
		ico.root.Position = UDim2.new(1, -(wl + Theme.space.xs), 0, 0)
	end
	return row
end

-- TUNE: the screen's one orange, raised, live once you are in the car it
-- tunes.
local function tuneButton(parent: Instance, size: Vector2, on: boolean, straight: boolean): Button.Button
	local tb = Button.new(parent, { text = D.tune, kind = "primary", raised = true, fade = true, round = not straight, straight = straight, width = size.X, height = size.Y, style = Theme.type.button, onActivated = tune })
	tb.root.Name = "Tune"
	tb.setEnabled(on)
	return tb
end

-- A block's pop as it becomes the picked one (once: the tap that picked it).
local function pop(o: GuiObject, id: string, rest: number)
	local sc = Make.scale(o)
	if popped == id then
		sc.Scale = rest - 0.06
		Motion.play(sc, Theme.motion.pick, { Scale = rest })
	else
		sc.Scale = rest
	end
end

-- Three slanted posters over the dimmed road, edge to edge as a strip of
-- film: the Arabic is the picture on each, the bars say how hard. The
-- picked one is the raised light block; the tuned car's stands apart, edged
-- gold, TUNE hanging off its foot.
local function posters(root: Frame)
	local L = D.posters
	dim(root)
	local list = offered()
	local now = currentChoice()
	local lean = Make.lean(L.tall)
	local lift = Theme.raisedLift
	local width = 0
	for i, c in list do
		width += (if c.kit then L.wide[2] else L.wide[1]) + (if i > 1 then (if c.kit then L.apart else L.gap) - lean else 0)
	end
	local rowY = L.head + Theme.space.md
	local infoY = rowY + L.tall + lift + Theme.space.sm + 1
	local footY = infoY + L.info + Theme.space.sm
	local group = Make.frame(root, "Posters")
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.fromOffset(width, footY + D.press + lift)
	local h = head(group, L.head)
	h.Position = UDim2.fromOffset(lean, 0)
	local x = 0
	for i, c in list do
		local w = if c.kit then L.wide[2] else L.wide[1]
		if i > 1 then
			x += (if c.kit then L.apart else L.gap) - lean
		end
		local on = c.id == now.id
		local b = Instance.new("ImageButton")
		b.Name = c.id
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Image = ""
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(x + w / 2, rowY + L.tall / 2)
		b.Size = UDim2.fromOffset(w, L.tall)
		b.ZIndex = if on then 3 else 2
		b.Parent = group
		if on then
			local r = Theme.raised.light
			local lip = Make.card(b, "Lip", L.tall, r.lip)
			lip.Position = UDim2.fromOffset(0, lift + 1)
			lip.Size = UDim2.fromScale(1, 1)
			local face = Make.card(b, "Face", L.tall, r.top)
			face.Size = UDim2.fromScale(1, 1)
			Make.fall(face, r.top, r.foot)
		else
			local face = Make.card(b, "Face", L.tall, Theme.color.panelHi, Theme.alpha.block)
			face.Size = UDim2.fromScale(1, 1)
			Make.fall(face, Theme.color.panelHi, Theme.color.block)
			local edge = Make.card(b, "Edge", L.tall, if c.kit then Theme.color.gold else Theme.color.line, 0, true)
			edge.Size = UDim2.fromScale(1, 1)
		end
		local ink = if on then Theme.color.ink else Theme.color.text
		-- A slanted block's middle moves along it: what stands high on it
		-- stands right of what stands low.
		local function along(share: number): number
			return lean * (0.5 - share)
		end
		local em = iconImage(b, math.floor(L.tall * L.emblem), ink, c.emblem)
		em.ImageTransparency = if on then L.emblemAlpha else L.emblemDark
		em.AnchorPoint = Vector2.new(0.5, 0.5)
		em.Position = UDim2.new(0.5, along(0.46), 0.46, 0)
		local lv = tier(b, c, if on then Theme.color.ink else Theme.color.gold, if on then Theme.color.ink else Theme.color.line, if on then 0.8 else 0, if on then Theme.color.ink else Theme.color.gold)
		lv.Position = UDim2.fromOffset(lean * 0.9 + Theme.space.md, Theme.space.md)
		local ar = Make.text(b, "Arabic", c.arabic, Theme.type.arabic, ink)
		ar.TextSize = L.arabic
		ar.TextXAlignment = Enum.TextXAlignment.Center
		ar.AnchorPoint = Vector2.new(0.5, 0.5)
		ar.Position = UDim2.new(0.5, along(0.5), 0.5, 0)
		ar.Size = UDim2.new(1, -lean, 0, L.arabic + 16)
		local en = Make.text(b, "Name", c.name, Theme.type.title, ink)
		en.TextSize = L.name
		en.TextXAlignment = Enum.TextXAlignment.Center
		en.AnchorPoint = Vector2.new(0.5, 0.5)
		en.Position = UDim2.new(0.5, along(0.8), 0.8, 0)
		en.Size = UDim2.new(1, -lean, 0, L.name + 8)
		b.Activated:Connect(function()
			pick(c)
		end)
		pop(b, c.id, if on then L.grow else 1)
		x += w
	end
	-- The picked drive, said: its tier in gold, a line about it, and TUNE
	-- where it is the car that has one.
	local info = Panel.new(group, "Info", { radius = Theme.radius.md })
	info.Position = UDim2.fromOffset(0, infoY)
	info.Size = UDim2.fromOffset(width - lean, L.info)
	local word = Make.text(info, "Tier", now.tier, Theme.type.title, Theme.color.gold)
	word.Position = UDim2.fromOffset(Theme.space.lg, 0)
	word.Size = UDim2.new(0, L.tierRoom, 1, 0)
	local tuneRoom = 0
	for _, c in list do
		if c.kit then
			local tb = tuneButton(info, L.tune, now.kit ~= nil, false)
			tb.root.AnchorPoint = Vector2.new(1, 0.5)
			tb.root.Position = UDim2.new(1, -Theme.space.sm, 0.5, -lift / 2)
			tuneRoom = L.tune.X + Theme.space.md
		end
	end
	local line = about(info, now, Vector2.new(width - lean - L.tierRoom - 2 * Theme.space.lg - tuneRoom, L.info))
	line.Position = UDim2.fromOffset(Theme.space.lg + L.tierRoom, 0)
	local f = foot(group, width - lean, false)
	f.Position = UDim2.fromOffset(0, footY)
	if fresh then
		Motion.arrive(group, Vector2.new(0, Theme.space.lg))
	end
end

-- A gear lever's gate on a glass panel: the two ready-made drives share a
-- slot, the tuned car has a socket of its own at the end of a line, and
-- the knob slides to the one you tap.
local function gate(root: Frame)
	local L = D.gate
	dim(root)
	local list = offered()
	local now = currentChoice()
	local panel = Panel.new(root, "Panel")
	panel.Active = true
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromOffset(L.size.X, L.size.Y)
	head(panel, L.head).Position = UDim2.fromOffset(L.pad, Theme.space.md)
	local lip = Theme.color.lip
	-- The slot the ready-made drives share, and the line on to the socket.
	local first: number? = nil
	local lastOwn: number? = nil
	local kitX: number? = nil
	for i, c in list do
		local at = L.at[i]
		if c.kit then
			kitX = at
		else
			first = first or at
			lastOwn = at
		end
	end
	local reach = L.slot / 2 + Theme.space.sm
	if first and lastOwn then
		local slot = Make.frame(panel, "Slot", lip)
		slot.AnchorPoint = Vector2.new(0, 0.5)
		slot.Position = UDim2.fromOffset(first - reach, L.slotY)
		slot.Size = UDim2.fromOffset(lastOwn - first + 2 * reach, L.slot)
		Make.corner(slot, L.slot / 2)
		Make.stroke(slot, Theme.color.line, Theme.stroke.hair)
		if kitX then
			local line = Make.frame(panel, "Line", Theme.color.line)
			line.AnchorPoint = Vector2.new(0, 0.5)
			line.Position = UDim2.fromOffset(lastOwn + reach, L.slotY)
			line.Size = UDim2.fromOffset(kitX - L.socket / 2 - lastOwn - reach, Theme.stroke.picked)
		end
	end
	if kitX then
		local socket = Make.frame(panel, "Socket", lip)
		socket.AnchorPoint = Vector2.new(0.5, 0.5)
		socket.Position = UDim2.fromOffset(kitX, L.slotY)
		socket.Size = UDim2.fromOffset(L.socket, L.socket)
		Make.corner(socket, L.socket / 2)
		Make.stroke(socket, Theme.color.gold, Theme.stroke.picked)
	end
	local nowX = L.at[1]
	for i, c in list do
		local at = L.at[i]
		local on = c.id == now.id
		if on then
			nowX = at
		end
		local tap = Instance.new("TextButton")
		tap.Name = c.id
		tap.AutoButtonColor = false
		tap.BackgroundTransparency = 1
		tap.Text = ""
		tap.AnchorPoint = Vector2.new(0.5, 0)
		tap.Position = UDim2.fromOffset(at, L.head + Theme.space.lg)
		tap.Size = UDim2.fromOffset(160, L.slotY + L.socket / 2 + 26 - L.head - Theme.space.lg)
		tap.ZIndex = 4
		tap.Parent = panel
		tap.Activated:Connect(function()
			pick(c)
		end)
		local ar = Make.text(tap, "Arabic", c.arabic, Theme.type.arabic, if on then Theme.color.text else Theme.color.textDim)
		ar.TextSize = L.arabic
		ar.TextXAlignment = Enum.TextXAlignment.Center
		ar.Size = UDim2.new(1, 0, 0, L.arabic + 10)
		local en = Make.text(tap, "Name", c.name, Theme.type.title, if on then Theme.color.gold else Theme.color.textDim)
		en.TextSize = L.name
		en.TextXAlignment = Enum.TextXAlignment.Center
		en.Position = UDim2.fromOffset(0, L.arabic + 10)
		en.Size = UDim2.new(1, 0, 0, L.name + 6)
		local dot = Make.frame(panel, "Detent", Theme.color.line)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromOffset(at, L.slotY)
		dot.Size = UDim2.fromOffset(8, 8)
		Make.corner(dot, 4)
		local lv = tier(panel, c, Theme.color.gold, Theme.color.line, 0, if on then Theme.color.gold else Theme.color.textDim)
		lv.AnchorPoint = Vector2.new(0.5, 0)
		lv.Position = UDim2.fromOffset(at, L.slotY + L.socket / 2 + Theme.space.sm)
	end
	-- The knob: the light block's colours, a gold ring, over its own lip.
	local r = Theme.raised.light
	local knob = Make.frame(panel, "Knob")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(L.knob, L.knob)
	knob.ZIndex = 3
	local under = Make.frame(knob, "Lip", r.lip)
	under.Position = UDim2.fromOffset(0, Theme.raisedLift)
	under.Size = UDim2.fromScale(1, 1)
	Make.corner(under, L.knob / 2)
	local face = Make.frame(knob, "Face", r.top)
	face.Size = UDim2.fromScale(1, 1)
	Make.corner(face, L.knob / 2)
	Make.stroke(face, Theme.color.gold, Theme.stroke.picked)
	local fall = Instance.new("UIGradient")
	fall.Rotation = 90
	fall.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(r.foot.R / r.top.R, r.foot.G / r.top.G, r.foot.B / r.top.B))
	fall.Parent = face
	local pip = Make.frame(face, "Pip", Theme.color.ink)
	pip.AnchorPoint = Vector2.new(0.5, 0.5)
	pip.Position = UDim2.fromScale(0.5, 0.5)
	pip.Size = UDim2.fromOffset(8, 8)
	Make.corner(pip, 4)
	local home = UDim2.fromOffset(nowX, L.slotY - Theme.raisedLift / 2)
	if knobAt and knobAt ~= nowX and not fresh then
		knob.Position = UDim2.fromOffset(knobAt, L.slotY - Theme.raisedLift / 2)
		Motion.play(knob, Theme.motion.panel, { Position = home })
	else
		knob.Position = home
	end
	knobAt = nowX
	local line = about(panel, now, Vector2.new(L.size.X - 2 * L.pad, L.about))
	line.TextXAlignment = Enum.TextXAlignment.Center
	line.Position = UDim2.fromOffset(L.pad, L.slotY + L.socket / 2 + Theme.space.sm + D.level.heights[#D.level.heights] + Theme.space.sm)
	local f = foot(panel, L.size.X - 2 * L.pad - (if kitX then 150 + Theme.space.lg else 0), false)
	local footY = L.size.Y - D.press - Theme.raisedLift - Theme.space.md
	f.Position = UDim2.fromOffset(L.pad, footY)
	if kitX then
		local tb = tuneButton(panel, Vector2.new(150, D.press), now.kit ~= nil, false)
		tb.root.AnchorPoint = Vector2.new(1, 0)
		tb.root.Position = UDim2.fromOffset(L.size.X - L.pad, footY)
	end
	if fresh then
		Motion.arrive(panel, Vector2.new(0, Theme.space.lg))
	end
end

-- Raised tiles in the screen's top right corner, under the cash: the left
-- menu's kind, nothing dimmed. A dark bar with the title, then one row: the
-- three drives as square tiles (the Arabic over the name) and TUNE as a
-- fourth beside the car it tunes.
local function tiles(root: Frame)
	local L = D.tiles
	local list = offered()
	local now = currentChoice()
	local lift = Theme.raisedLift
	local width = 0
	local hasKit = false
	for i, c in list do
		width += L.tile + (if i > 1 then (if c.kit then L.apart else L.gap) else 0)
		hasKit = hasKit or c.kit ~= nil
	end
	if hasKit then
		width += L.gap + L.tile
	end
	local col = Make.frame(root, "Tiles")
	col.AnchorPoint = Vector2.new(1, 0)
	col.Position = UDim2.new(1, -L.side, 0, L.top)
	local bar = Make.frame(col, "Bar")
	bar.Size = UDim2.fromOffset(width, L.head)
	local block = Theme.raised.block
	Make.raiseBox(bar, block.top, block.lip, L.radius)
	local icon = iconImage(bar, math.floor(L.head * 0.66), Theme.color.gold)
	icon.AnchorPoint = Vector2.new(0, 0.5)
	icon.Position = UDim2.new(0, Theme.space.md, 0.5, 0)
	local en = Make.text(bar, "English", D.title, Theme.type.title)
	en.Position = UDim2.fromOffset(Theme.space.md + L.head * 0.66 + Theme.space.sm, 0)
	en.Size = UDim2.new(0.5, 0, 1, 0)
	local ar = Make.text(bar, "Arabic", D.titleArabic, Theme.type.arabic, Theme.color.gold)
	ar.TextSize = Theme.type.title.size
	ar.TextXAlignment = Enum.TextXAlignment.Right
	ar.AnchorPoint = Vector2.new(1, 0)
	ar.Position = UDim2.new(1, -Theme.space.md, 0, 0)
	ar.Size = UDim2.new(0.4, 0, 1, 0)
	local y = L.head + lift + L.gap
	local x = 0
	for i, c in list do
		if i > 1 then
			x += if c.kit then L.apart else L.gap
		end
		local on = c.id == now.id
		local r = if on then Theme.raised.light else block
		local b = Instance.new("TextButton")
		b.Name = c.id
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(x + L.tile / 2, y + L.tile / 2)
		b.Size = UDim2.fromOffset(L.tile, L.tile)
		b.Parent = col
		local face = Make.raiseBox(b, r.top, r.lip, L.radius)
		if on then
			local fall = Instance.new("UIGradient")
			fall.Rotation = r.turn
			fall.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(r.foot.R / r.top.R, r.foot.G / r.top.G, r.foot.B / r.top.B))
			fall.Parent = face
		else
			Make.glass(face)
			Make.stroke(face, if c.kit then Theme.color.gold else Theme.color.line, Theme.stroke.hair)
		end
		local lv = tier(b, c, if on then Theme.color.ink else Theme.color.gold, if on then Theme.color.ink else Theme.color.line, if on then 0.8 else 0, if on then Theme.color.ink else Theme.color.gold)
		lv.AnchorPoint = Vector2.new(0.5, 0)
		lv.Position = UDim2.new(0.5, 0, 0, Theme.space.sm)
		local a = Make.text(b, "Arabic", c.arabic, Theme.type.arabic, r.ink)
		a.TextSize = L.arabic
		a.TextXAlignment = Enum.TextXAlignment.Center
		a.Position = UDim2.fromScale(0, 0.3)
		a.Size = UDim2.fromScale(1, 0.38)
		local n = Make.text(b, "Name", c.name, Theme.type.label, r.ink)
		n.TextSize = L.name
		n.TextXAlignment = Enum.TextXAlignment.Center
		n.Position = UDim2.fromScale(0, 0.68)
		n.Size = UDim2.fromScale(1, 0.24)
		b.Activated:Connect(function()
			pick(c)
		end)
		pop(b, c.id, 1)
		x += L.tile
	end
	if hasKit then
		local tb = tuneButton(col, Vector2.new(L.tile, L.tile), now.kit ~= nil, true)
		tb.root.Position = UDim2.fromOffset(x + L.gap, y + lift)
	end
	y += L.tile + lift + L.gap
	local said = Make.frame(col, "Info")
	said.Position = UDim2.fromOffset(0, y)
	said.Size = UDim2.fromOffset(width, L.about)
	Make.raiseBox(said, block.top, block.lip, L.radius)
	about(said, now, Vector2.new(width - 2 * Theme.space.md, L.about)).Position = UDim2.fromOffset(Theme.space.md, 0)
	y += L.about + lift + L.gap
	local f = foot(col, width, true, true)
	f.Position = UDim2.fromOffset(0, y + lift)
	col.Size = UDim2.fromOffset(width, y + lift + D.press)
	if fresh then
		Motion.arrive(col, Vector2.new(Theme.space.xl, 0))
	end
end

local LAYOUTS: { [string]: (Frame) -> () } = { posters = posters, gate = gate, tiles = tiles, cards = cards, rail = rail, ladder = ladder }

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
	made.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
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
	made.Parent = playerGui
	LAYOUTS[lookId()](root)
	fresh = false
	popped = nil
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
	fresh = true
	knobAt = nil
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
	for _, name in { LOOK_ATTRIBUTE, D.icons.attribute } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if isOpen then
				draw()
			end
		end)
	end
	player.CharacterAdded:Connect(function(character)
		task.spawn(watch, character)
	end)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return DriveMenu
