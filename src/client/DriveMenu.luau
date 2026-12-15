--!strict
-- The drive menu: the three drives a player chooses between (Shared
-- .DriveChoices has the owner's words, the names and the sizes). The top
-- row's DRIVE button opens and shuts it, while driving our own car or the
-- kit car. Two of the drives are tunes of our own car (DriftStyle.setDrive);
-- the third swaps in the A-Chassis kit car (KitCar.pick) and is the one
-- with TUNE (the kit car's sliders).
--
-- Layouts for the owner to pick from, stepped by its LAYOUT button (the
-- LocalPlayer's attribute DriveMenuLook; DriveChoices.looks has what each
-- is and the owner's words). First the three built from the generated
-- concepts they took (`tabs`, `thirds`, `slider`), then three more pages
-- (`moves`, `stage`, `split`), then `posters`, `gate`, `tiles`, `list`,
-- `steps`, `detail`, all built from the UI's own pieces (the slanted card,
-- the glass panel, raised blocks, the orange fade). Its ICON button steps the top
-- row's DRIVE icon (DriveChoices.icons). In reference pixels scaled as one
-- piece (Theme.fit).
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local DriveChoices = require(Shared:WaitForChild("DriveChoices"))
local KitTune = require(Shared:WaitForChild("KitTune"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Panel = require(UI:WaitForChild("Components"):WaitForChild("Panel"))
local Motion = require(UI:WaitForChild("Motion"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Sound = require(UI:WaitForChild("Sound"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local DriveDemo = require(script.Parent:WaitForChild("DriveDemo"))
local DemoPast = script.Parent:WaitForChild("DriveDemoPast")
local HudLab = require(script.Parent:WaitForChild("HudLab"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))
local TouchControls = require(script.Parent:WaitForChild("TouchControls"))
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
-- A page's screen as it is drawn: its size in reference pixels, the middle
-- of Roblox's own row of buttons over it (nil where there is none), and
-- whether the HUD, the top row and the controls are put away for it.
local room = Vector2.zero
local rowMiddle: number? = nil
local aside = false
-- TUNE was pressed on a page before the car it tunes was there: its
-- sliders open once you are in it.
local tuneWhenIn = false
local BLUR = "DriveMenuBlur"
-- A layout that shows a change of drive where it stands (nothing rebuilt,
-- its pictures never starting again): the look and icon it was drawn for,
-- and what it does when the drive changes.
local live: { look: string, icon: number, update: () -> () }? = nil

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

-- Which version of the pictures' animation plays (DriveChoices.anims): the
-- owner's choosing, or the pick.
local function animAt(): number
	local A = D.anims
	local n = Players.LocalPlayer:GetAttribute(A.attribute)
	return if A.choosing and type(n) == "number" and A.names[n] ~= nil then n else A.pick
end

-- When the pictures move (DriveChoices.motions).
local function motionAt(): number
	local A = D.motions
	local n = Players.LocalPlayer:GetAttribute(A.attribute)
	return if A.choosing and type(n) == "number" and A.names[n] ~= nil then n else A.pick
end

local function nextMotion()
	Players.LocalPlayer:SetAttribute(D.motions.attribute, motionAt() % #D.motions.names + 1)
end

-- The mark on the drive the car has, and its colour (DriveChoices.ticks).
local function tickAt(): number
	local K = D.ticks
	local n = Players.LocalPlayer:GetAttribute(K.attribute)
	return if K.choosing and type(n) == "number" and K.names[n] ~= nil then n else K.pick
end

local function tickColorAt(): number
	local K = D.ticks
	local n = Players.LocalPlayer:GetAttribute(K.color.attribute)
	return if K.choosing and type(n) == "number" and K.color.names[n] ~= nil then n else K.color.pick
end

local function nextAnim()
	Players.LocalPlayer:SetAttribute(D.anims.attribute, animAt() % #D.anims.names + 1)
end

-- A drive's picture in that version: client DriveDemo, or one of the kept
-- older ones (DriveDemoPast), which have no handle of their own and do not
-- lean.
local function demo(parent: Instance, name: string, size: Vector2, move: string, props: DriveDemo.Props?): (CanvasGroup, DriveDemo.Handle)
	local n = animAt()
	if n >= #D.anims.names then
		return DriveDemo.new(parent, name, size, move, props)
	end
	local past = require(DemoPast:WaitForChild("V" .. n)) :: any
	local canvas: CanvasGroup, made: any = past.new(parent, name, size, move, props)
	local handle: any = made or { scene = canvas, setPlay = function(_on: boolean) end }
	-- (None of the older ones can ease: it starts and stops at once.)
	if not handle.ease then
		handle.ease = function(on: boolean, _seconds: number)
			handle.setPlay(on)
		end
	end
	return canvas, handle
end

local function pick(c: DriveChoices.Choice)
	if c.kit == nil then
		tuneWhenIn = false
	end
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

-- TUNE: the menu shuts and Settings' DRIVING sheet opens on that drive's
-- TUNE page (the owner, 2026-12-15: "when i click tune in the hud menu - it
-- should take me to the settings/drivings tune menu for hajwala"), whether
-- or not you are in its car: the sheet sets the numbers ahead and its DRIVE
-- takes the car. `DriveMenu.onTune` is set by the client's start (this
-- module does not know the menu); without it, the kit car's own sliders as
-- before.
DriveMenu.onTune = nil :: ((c: DriveChoices.Choice) -> ())?
local function tune(c: DriveChoices.Choice?)
	DriveMenu.close()
	local to = DriveMenu.onTune
	local of = c or currentChoice()
	if to then
		to(of)
	elseif not KitCar.tuneOpen() then
		KitCar.tune()
	end
end

local function nextLook()
	local i = table.find(D.looks, lookId()) or 0
	Players.LocalPlayer:SetAttribute(LOOK_ATTRIBUTE, D.looks[i % #D.looks + 1])
end

local function iconAt(): number
	local n = Players.LocalPlayer:GetAttribute(D.icons.attribute)
	-- (Only while the owner is choosing: the pick otherwise.)
	return if D.icons.choosing and type(n) == "number" and D.icons.names[n] ~= nil then n else D.icons.pick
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
local function dim(root: Frame, alpha: number?)
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.AutoButtonColor = false
	scrim.Text = ""
	scrim.BorderSizePixel = 0
	scrim.BackgroundColor3 = Theme.color.scrim
	scrim.BackgroundTransparency = alpha or D.scrim
	if fresh then
		-- The road dims as the menu opens.
		scrim.BackgroundTransparency = 1
		Motion.play(scrim, Theme.motion.panel, { BackgroundTransparency = alpha or D.scrim })
	end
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
	lay.root.Visible = D.choosing
	ico.root.Visible = D.icons.choosing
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

-- The picked drive, said, on a glass strip: its tier in gold, the line
-- about it, and TUNE at its end where a drive that has one is offered.
local function said(parent: Instance, size: Vector2, now: DriveChoices.Choice, list: { DriveChoices.Choice }): Frame
	local info = Panel.new(parent, "Info", { radius = Theme.radius.md })
	info.Size = UDim2.fromOffset(size.X, size.Y)
	local word = Make.text(info, "Tier", now.tier, Theme.type.title, Theme.color.gold)
	word.AutomaticSize = Enum.AutomaticSize.X
	word.TextTruncate = Enum.TextTruncate.None
	word.Position = UDim2.fromOffset(Theme.space.lg, 0)
	word.Size = UDim2.new(0, 0, 1, 0)
	-- The longest tier word's room, so the line starts at one place whichever is picked.
	local room = 0
	for _, c in list do
		room = math.max(room, #c.tier)
	end
	local startX = Theme.space.lg + room * D.tierAdvance + Theme.space.md
	local tuneRoom = 0
	for _, c in list do
		if c.kit then
			local tb = tuneButton(info, Vector2.new(D.tuneWide, D.press), now.kit ~= nil, false)
			tb.root.AnchorPoint = Vector2.new(1, 0.5)
			tb.root.Position = UDim2.new(1, -Theme.space.sm, 0.5, -Theme.raisedLift / 2)
			tuneRoom = D.tuneWide + Theme.space.md
		end
	end
	about(info, now, Vector2.new(size.X - startX - Theme.space.md - tuneRoom, size.Y)).Position = UDim2.fromOffset(startX, 0)
	return info
end

-- A straight raised block's face: the picked one's light fall, or the dark
-- block with its hairline (gold on the tuned car's).
local function raisedFace(b: GuiObject, c: DriveChoices.Choice, on: boolean, radius: number): Theme.Raised
	local r = if on then Theme.raised.light else Theme.raised.block
	local face = Make.raiseBox(b, r.top, r.lip, radius)
	if on then
		local fall = Instance.new("UIGradient")
		fall.Rotation = r.turn
		fall.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(r.foot.R / r.top.R, r.foot.G / r.top.G, r.foot.B / r.top.B))
		fall.Parent = face
	else
		Make.glass(face)
		Make.stroke(face, if c.kit then Theme.color.gold else Theme.color.line, Theme.stroke.hair)
	end
	return r
end

local function tierOn(parent: Instance, c: DriveChoices.Choice, on: boolean): Frame
	return tier(parent, c, if on then Theme.color.ink else Theme.color.gold, if on then Theme.color.ink else Theme.color.line, if on then 0.8 else 0, if on then Theme.color.ink else Theme.color.gold)
end

local function tapBlock(parent: Instance, c: DriveChoices.Choice): TextButton
	local b = Instance.new("TextButton")
	b.Name = c.id
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.Text = ""
	b.Parent = parent
	b.Activated:Connect(function()
		pick(c)
	end)
	return b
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
	said(group, Vector2.new(width - lean, L.info), now, list).Position = UDim2.fromOffset(0, infoY)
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
		local ar = Make.text(tap, "Arabic", c.arabic, Theme.type.arabic, Theme.color.text)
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

-- The plain one: a glass panel of three rows, everything said on each
-- (its tier, its names, its line), nothing to tap to learn what a drive
-- is. The picked row is the raised light block; TUNE is on the tuned car's.
local function rows(root: Frame)
	local L = D.list
	dim(root)
	local offer = offered()
	local now = currentChoice()
	local lift = Theme.raisedLift
	local inner = L.width - 2 * L.pad
	local panel = Panel.new(root, "Panel")
	panel.Active = true
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	head(panel, L.head).Position = UDim2.fromOffset(L.pad, L.pad - Theme.space.xs)
	local y = L.pad + L.head + Theme.space.sm
	for _, c in offer do
		local on = c.id == now.id
		local b = tapBlock(panel, c)
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(L.pad + inner / 2, y + L.row / 2)
		b.Size = UDim2.fromOffset(inner, L.row)
		local r = raisedFace(b, c, on, Theme.radius.md)
		local lv = tierOn(b, c, on)
		lv.AnchorPoint = Vector2.new(0, 0.5)
		lv.Position = UDim2.new(0, Theme.space.md, 0.5, 0)
		local tuneRoom = 0
		if c.kit then
			local tb = tuneButton(b, Vector2.new(L.tune, D.press), on, false)
			tb.root.AnchorPoint = Vector2.new(1, 0.5)
			tb.root.Position = UDim2.new(1, -Theme.space.sm, 0.5, -lift / 2)
			tuneRoom = L.tune + Theme.space.md
		end
		local en = Make.text(b, "Name", c.name, Theme.type.title, r.ink)
		en.Position = UDim2.fromOffset(L.nameX, Theme.space.xs + 1)
		en.Size = UDim2.fromOffset(160, 24)
		local ar = Make.text(b, "Arabic", c.arabic, Theme.type.arabic, if on then r.ink else Theme.color.gold)
		ar.TextSize = L.arabic
		ar.TextXAlignment = Enum.TextXAlignment.Right
		ar.AnchorPoint = Vector2.new(1, 0)
		ar.Position = UDim2.new(1, -(Theme.space.md + tuneRoom), 0, Theme.space.xs)
		ar.Size = UDim2.fromOffset(120, 26)
		local line = about(b, c, Vector2.new(inner - L.nameX - Theme.space.md - tuneRoom, L.row - 30))
		line.TextSize = L.about
		line.TextColor3 = r.ink
		line.TextYAlignment = Enum.TextYAlignment.Top
		line.Position = UDim2.fromOffset(L.nameX, 28)
		pop(b, c.id, 1)
		y += L.row + lift + L.gap
	end
	foot(panel, inner, false).Position = UDim2.fromOffset(L.pad, y + Theme.space.xs)
	panel.Size = UDim2.fromOffset(L.width, y + Theme.space.xs + D.press + lift + L.pad - Theme.space.xs)
	if fresh then
		Motion.arrive(panel, Vector2.new(0, Theme.space.lg))
	end
end

-- The bars themselves, large: three raised blocks on one line, each taller
-- than the one before, so the order reads before a word does. The picked
-- one's line stands under them with TUNE.
local function steps(root: Frame)
	local L = D.steps
	dim(root)
	local offer = offered()
	local now = currentChoice()
	local lift = Theme.raisedLift
	local width = #offer * L.wide + (#offer - 1) * L.gap
	local tallest = 0
	for _, c in offer do
		tallest = math.max(tallest, L.tall[c.level])
	end
	local baseY = L.head + Theme.space.sm + tallest
	local infoY = baseY + lift + Theme.space.sm
	local footY = infoY + L.info + Theme.space.sm
	local group = Make.frame(root, "Steps")
	group.AnchorPoint = Vector2.new(0.5, 0.5)
	group.Position = UDim2.fromScale(0.5, 0.5)
	group.Size = UDim2.fromOffset(width, footY + D.press + lift)
	head(group, L.head)
	for i, c in offer do
		local on = c.id == now.id
		local tall = L.tall[c.level]
		local b = tapBlock(group, c)
		b.AnchorPoint = Vector2.new(0.5, 1)
		b.Position = UDim2.fromOffset((i - 1) * (L.wide + L.gap) + L.wide / 2, baseY)
		b.Size = UDim2.fromOffset(L.wide, tall)
		local r = raisedFace(b, c, on, Theme.radius.lg)
		local lv = tierOn(b, c, on)
		lv.AnchorPoint = Vector2.new(0.5, 0)
		lv.Position = UDim2.new(0.5, 0, 0, Theme.space.md)
		local en = Make.text(b, "Name", c.name, Theme.type.title, r.ink)
		en.TextSize = L.name
		en.TextXAlignment = Enum.TextXAlignment.Center
		en.AnchorPoint = Vector2.new(0, 1)
		en.Position = UDim2.new(0, 0, 1, -Theme.space.sm)
		en.Size = UDim2.new(1, 0, 0, L.name + 6)
		local ar = Make.text(b, "Arabic", c.arabic, Theme.type.arabic, r.ink)
		ar.TextSize = L.arabic
		ar.TextXAlignment = Enum.TextXAlignment.Center
		ar.AnchorPoint = Vector2.new(0, 0.5)
		ar.Position = UDim2.new(0, 0, 0, (Theme.space.md + D.level.heights[#D.level.heights] + tall - Theme.space.sm - L.name - 6) / 2)
		ar.Size = UDim2.new(1, 0, 0, L.arabic + 10)
		pop(b, c.id, 1)
	end
	said(group, Vector2.new(width, L.info), now, offer).Position = UDim2.fromOffset(0, infoY)
	foot(group, width, false).Position = UDim2.fromOffset(0, footY)
	if fresh then
		Motion.arrive(group, Vector2.new(0, Theme.space.lg))
	end
end

-- Names down the left, the picked one large on the right: its name in
-- both scripts, its tier, its line, TUNE if it has one.
local function detail(root: Frame)
	local L = D.detail
	dim(root)
	local offer = offered()
	local now = currentChoice()
	local lift = Theme.raisedLift
	local panel = Panel.new(root, "Panel")
	panel.Active = true
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	head(panel, L.head).Position = UDim2.fromOffset(L.pad, L.pad - Theme.space.xs)
	local top = L.pad + L.head + Theme.space.sm
	local y = top
	for _, c in offer do
		local on = c.id == now.id
		local tb = Button.new(panel, {
			text = `{c.name}  <font size="{D.tierSize}">{c.tier}</font>`,
			kind = if on then "light" else "secondary",
			raised = on,
			round = true,
			width = L.tab.X,
			height = L.tab.Y,
			style = Theme.type.title,
			onActivated = function()
				pick(c)
			end,
		})
		tb.root.Name = c.id
		tb.root.Position = UDim2.fromOffset(L.pad, y + (if on then lift else 0))
		y += L.tab.Y + lift + L.gap
	end
	local tall = y - L.gap - top
	local paneX = L.pad + L.tab.X + Theme.space.lg
	local wide = L.width - L.pad - paneX
	local pane = Make.frame(panel, "Pane", Theme.color.ground, 0.35)
	pane.Position = UDim2.fromOffset(paneX, top)
	pane.Size = UDim2.fromOffset(wide, tall)
	Make.corner(pane, Theme.radius.md)
	Make.stroke(pane, if now.kit then Theme.color.gold else Theme.color.line, Theme.stroke.hair)
	local inset = Theme.space.lg
	local em = iconImage(pane, math.floor(tall * L.emblem), Theme.color.text, now.emblem)
	em.ImageTransparency = D.posters.emblemDark
	em.AnchorPoint = Vector2.new(1, 1)
	em.Position = UDim2.new(1, -inset, 1, -inset / 2)
	local en = Make.text(pane, "Name", now.name, Theme.type.hero)
	en.Position = UDim2.fromOffset(inset, Theme.space.sm)
	en.Size = UDim2.fromOffset(wide * 0.6, 40)
	local ar = Make.text(pane, "Arabic", now.arabic, Theme.type.arabic, Theme.color.gold)
	ar.TextSize = L.arabic
	ar.TextXAlignment = Enum.TextXAlignment.Right
	ar.AnchorPoint = Vector2.new(1, 0)
	ar.Position = UDim2.new(1, -inset, 0, Theme.space.xs)
	ar.Size = UDim2.fromOffset(wide * 0.4, 48)
	tierOn(pane, now, false).Position = UDim2.fromOffset(inset, 56)
	local line = about(pane, now, Vector2.new(wide - 2 * inset, 44))
	line.TextSize = L.about
	line.TextYAlignment = Enum.TextYAlignment.Top
	line.Position = UDim2.fromOffset(inset, 80)
	if now.kit then
		local tb = tuneButton(pane, Vector2.new(D.tuneWide, D.press), true, false)
		tb.root.AnchorPoint = Vector2.new(1, 1)
		tb.root.Position = UDim2.new(1, -Theme.space.sm, 1, -(Theme.space.sm + lift))
	end
	local footY = top + tall + lift + Theme.space.sm
	foot(panel, L.width - 2 * L.pad, false).Position = UDim2.fromOffset(L.pad, footY)
	panel.Size = UDim2.fromOffset(L.width, footY + D.press + lift + L.pad - Theme.space.xs)
	if fresh then
		Motion.arrive(panel, Vector2.new(0, Theme.space.lg))
	end
end


------------------------------------------------------------------------
-- The pages (the owner, 2026-12-14, of the six above: "too quick and
-- baseless and unpolished"): the menu as a screen of its own, as Settings
-- is, each drive a picture of its move (DriveDemo).

type Rect = { x: number, y: number, w: number, h: number }

-- The page's frame: the road dimmed, one panel between BACK's corner and
-- the same room on the right, the title where the top row was, BACK at the
-- panel's foot, the two buttons the owner chooses with in the other corner.
local function page(root: Frame, bare: boolean?, small: Vector2?, aside: number?, high: number?): (Frame, Rect)
	local P = D.page
	local touch = Kit.isTouch()
	dim(root, P.dim)
	local x = Chrome.backRight(touch) + P.beside
	local rect: Rect = { x = x, y = P.top, w = room.X - 2 * x, h = room.Y - P.top - P.foot }
	local title = head(root, 36)
	title.AnchorPoint = Vector2.new(0, 0.5)
	if rowMiddle then
		-- Beside Roblox's own buttons, where Settings' name stands (the
		-- owner, 2026-12-15: "align the page title better to the right of
		-- the roblox logo and stuff on top just like the headers for
		-- settings"): the top row's left edge, or the page's where the
		-- row has none.
		local rowLeft = TopBar.rowLeft()
		local sc = root:FindFirstChildOfClass("UIScale")
		local k = if sc then sc.Scale else 1
		local titleX = if rowLeft then math.max((rowLeft - root.AbsolutePosition.X) / k, P.titleMargin) else rect.x + Theme.space.xs
		title.Position = UDim2.fromOffset(titleX, rowMiddle)
	else
		-- No row over the screen: the title takes the page's top.
		title.Position = UDim2.fromOffset(rect.x + Theme.space.xs, P.top + 18)
		rect.y += 40
		rect.h -= 40
	end
	-- The cash, in its corner as on every page (the HUD's own is away).
	local cash = Chrome.cash(root, touch, false, room.X, rowMiddle or (P.top + 18))
	cash.set(tonumber(Players.LocalPlayer:GetAttribute("Cash")) or 0, true)
	-- (`bare`: no panel, only its place: the layout fills the page itself.)
	local panel = if bare then Make.frame(root, "Page") else Panel.new(root, "Page")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromOffset(rect.x + rect.w / 2, rect.y + rect.h / 2)
	panel.Size = UDim2.fromOffset(rect.w, rect.h)
	if fresh and not Motion.calm() then
		-- It opens from a little small, about its middle.
		local sc = Make.scale(panel)
		sc.Scale = P.openFrom
		Motion.play(sc, Theme.motion.panel, { Scale = 1 })
	end
	-- BACK and the two choosers keep their places by the whole page;
	-- `small`: the panel is that size at most, in the page's middle.
	local foot, headY = rect.y + rect.h, rect.y
	if small then
		local w, h = math.min(small.X, rect.w), math.min(small.Y, rect.h)
		-- (`high`: this far under where Settings' body starts, the ✕'s own top, not
		-- the page's middle. The owner, 2026-12-15: "move the tiles up a
		-- bit kind of where the settings menu starts maybe vertically".)
		rect = { x = rect.x + (rect.w - w) / 2, y = if high then rect.y + P.close.drop + high else rect.y + (rect.h - h) / 2, w = w, h = h }
		panel.Position = UDim2.fromOffset(rect.x + rect.w / 2, rect.y + rect.h / 2)
		panel.Size = UDim2.fromOffset(rect.w, rect.h)
	end
	-- The way out: Settings' ✕ beside the page's top right corner (the
	-- owner, 2026-12-15: "change the back button to the same x for settings
	-- in same place"; BACK stood bottom left until then). `aside`: how far
	-- a layout's own shapes stand out past that corner (leaning pictures).
	-- From the page's top, not a small panel's, by P.close: where
	-- Settings' stands on the screen.
	Chrome.close(root, touch, room, Vector2.new(rect.x + rect.w + (aside or 0), headY + P.close.drop), DriveMenu.close, if touch then P.close.height else nil)
	local _ = foot
	-- The owner's two choosers, small, in the corner BACK leaves free.
	local wide = x - 2 * Theme.space.sm
	local rowWide = math.floor(wide * P.rowButton)
	local lay = Button.new(root, { text = `{D.layout} {table.find(D.looks, lookId())}/{#D.looks}`, kind = "quiet", round = true, width = rowWide, height = D.press, style = Theme.type.label, onActivated = nextLook })
	lay.root.Name = "Layout"
	-- And when the pictures move, beside it.
	local mot = Button.new(root, { text = `{D.motions.word} {motionAt()}/{#D.motions.names}`, kind = "quiet", round = true, width = rowWide, height = D.press, style = Theme.type.label, onActivated = nextMotion })
	mot.root.Name = "Motion"
	mot.root.LayoutOrder = 5
	mot.root.Parent = title
	mot.root.Visible = D.motions.choosing
	-- And the in-use mark's shape and colour.
	local K = D.ticks
	local tik = Button.new(root, { text = `{K.word} {tickAt()}/{#K.names}`, kind = "quiet", round = true, width = rowWide, height = D.press, style = Theme.type.label, onActivated = function()
		Players.LocalPlayer:SetAttribute(K.attribute, tickAt() % #K.names + 1)
	end })
	tik.root.Name = "TickPick"
	tik.root.LayoutOrder = 6
	tik.root.Parent = title
	tik.root.Visible = K.choosing
	local col = Button.new(root, { text = `{string.upper(K.color.names[tickColorAt()])} {tickColorAt()}/{#K.color.names}`, kind = "quiet", round = true, width = rowWide, height = D.press, style = Theme.type.label, onActivated = function()
		Players.LocalPlayer:SetAttribute(K.color.attribute, tickColorAt() % #K.color.names + 1)
	end })
	col.root.Name = "TickColor"
	col.root.LayoutOrder = 7
	col.root.Parent = title
	col.root.Visible = K.choosing
	-- And how a swing ends on the kit car (KitTune.catch), the owner's
	-- chooser of 2026-12-15.
	local C = KitTune.catch
	local _, catchN = KitTune.catchAt(Players.LocalPlayer:GetAttribute(C.attribute))
	local cat = Button.new(root, { text = `{C.word} {catchN}/{#C.names} {string.upper(C.names[catchN])}`, kind = "quiet", round = true, width = math.floor(rowWide * 1.5), height = D.press, style = Theme.type.label, onActivated = function()
		Players.LocalPlayer:SetAttribute(C.attribute, catchN % #C.names + 1)
	end })
	cat.root.Name = "CatchPick"
	cat.root.LayoutOrder = 8
	cat.root.Parent = title
	cat.root.Visible = C.choosing
	-- And how fast the kit camera turns to the travel (KitTune.cameraFollow).
	local F = KitTune.cameraFollow
	local _, camN = KitTune.cameraRate(Players.LocalPlayer:GetAttribute(F.attribute))
	local camPick = Button.new(root, { text = `{F.word} {camN}/{#F.names} {string.upper(F.names[camN])}`, kind = "quiet", round = true, width = math.floor(rowWide * 1.5), height = D.press, style = Theme.type.label, onActivated = function()
		Players.LocalPlayer:SetAttribute(F.attribute, camN % #F.names + 1)
	end })
	camPick.root.Name = "CamPick"
	camPick.root.LayoutOrder = 9
	camPick.root.Parent = title
	camPick.root.Visible = F.choosing
	-- (At the column's head, not its foot: there they stood beside the
	-- page's own button, a finger's slip from it.)
	-- (Beside the page's title since 2026-12-15, the owner: "move the
	-- layout button next to page title"; it stood at the right, under the
	-- cash.)
	lay.root.LayoutOrder = 4
	lay.root.Parent = title
	local ico = Button.new(root, { text = `{D.icons.word} {iconAt()}/{#D.icons.names}`, kind = "quiet", round = true, width = wide, height = D.press, style = Theme.type.label, onActivated = nextIcon })
	ico.root.Name = "IconPick"
	ico.root.AnchorPoint = Vector2.new(1, 0)
	ico.root.Position = UDim2.fromOffset(room.X - Theme.space.sm, headY)
	lay.root.Visible = D.choosing
	ico.root.Visible = D.icons.choosing
	-- And the animation's versions, under LAYOUT.
	local ani = Button.new(root, { text = `{D.anims.word} {animAt()}/{#D.anims.names}`, kind = "quiet", round = true, width = wide, height = D.press, style = Theme.type.label, onActivated = nextAnim })
	ani.root.Name = "AnimPick"
	ani.root.AnchorPoint = Vector2.new(1, 0)
	ani.root.Position = UDim2.fromOffset(room.X - Theme.space.sm, headY + 2 * (D.press + Theme.space.xs))
	ani.root.Visible = D.anims.choosing
	return panel, rect
end

-- A small dark pill over a picture: a drive's tier, or the tag on the one
-- you tune.
local function pill(parent: Instance, name: string): Frame
	local P = D.page
	local f = Make.frame(parent, name, Theme.color.ground, 0.18)
	f.AutomaticSize = Enum.AutomaticSize.X
	f.Size = UDim2.fromOffset(0, P.chip)
	Make.corner(f, P.chip / 2)
	Make.pad(f, 0, Theme.space.sm, 0, Theme.space.sm)
	local list = Make.list(f, false, 0)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	return f
end

local function tunableTag(parent: Instance): Frame
	local tag = pill(parent, "Tunable")
	Make.stroke(tag, Theme.color.gold, Theme.stroke.hair)
	local w = Make.text(tag, "Word", D.tunable, Theme.type.label, Theme.color.gold)
	w.TextSize = D.tierSize
	w.AutomaticSize = Enum.AutomaticSize.X
	w.Size = UDim2.fromOffset(0, D.page.chip)
	w.TextTruncate = Enum.TextTruncate.None
	return tag
end

-- A drive's tier and, on the one you tune, its tag: a row of pills.
local function tags(parent: Instance, c: DriveChoices.Choice): Frame
	local row = Make.frame(parent, "Tags")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, D.page.chip)
	Make.list(row, false, Theme.space.xs)
	local level = pill(row, "Tier")
	level.LayoutOrder = 1
	tier(level, c, Theme.color.gold, Theme.color.text, 0.75, Theme.color.text)
	if c.kit then
		tunableTag(row).LayoutOrder = 2
	end
	return row
end

-- A drive's name in both scripts, on one line.
local function names(parent: Instance, c: DriveChoices.Choice, size: number, arabic: number, color: Color3, second: Color3): Frame
	local row = Make.frame(parent, "Names")
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, size + 6)
	local list = Make.list(row, false, Theme.space.sm)
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	local en = Make.text(row, "Name", c.name, Theme.type.title, color)
	en.LayoutOrder = 1
	en.TextSize = size
	en.AutomaticSize = Enum.AutomaticSize.X
	en.Size = UDim2.fromOffset(0, size + 6)
	en.TextTruncate = Enum.TextTruncate.None
	local ar = Make.text(row, "Arabic", c.arabic, Theme.type.arabic, second)
	ar.LayoutOrder = 2
	ar.TextSize = arabic
	ar.AutomaticSize = Enum.AutomaticSize.X
	ar.Size = UDim2.fromOffset(0, size + 6)
	ar.TextTruncate = Enum.TextTruncate.None
	return row
end

-- The picked thing's mark, as Settings' tile has: a light disc, a tick.
-- A tick, drawn: a short stroke down to its corner and a long one up from
-- it, round-ended, in a square `size` across held by its middle.
local function tickMark(parent: Instance, size: number, color: Color3): Frame
	local box = Make.frame(parent, "Mark")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromOffset(size, size)
	box.ZIndex = 6
	local thick = math.max(2, size * D.ticks.thick)
	-- (From, to, as shares of the square: its corner is low and left of
	-- the middle.)
	for _, leg in { { 0.16, 0.52, 0.4, 0.76 }, { 0.4, 0.76, 0.86, 0.26 } } do
		local dx, dy = (leg[3] - leg[1]) * size, (leg[4] - leg[2]) * size
		local bar = Make.frame(box, "Leg", color, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale((leg[1] + leg[3]) / 2, (leg[2] + leg[4]) / 2)
		bar.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + thick, thick)
		bar.Rotation = math.deg(math.atan2(dy, dx))
		bar.ZIndex = 6
		Make.corner(bar, thick / 2)
	end
	return box
end

local function ticked(parent: Instance): Frame
	local n = D.page.tick
	local K = D.ticks
	local kind = K.names[tickAt()]
	local color = K.color.values[tickColorAt()]
	local filled = kind == "disc" or kind == "square"
	local round = if kind == "square" or kind == "box" then n * K.round else n / 2
	local disc = Make.frame(parent, "Tick", color, if filled then 0 else 1)
	disc.AnchorPoint = Vector2.new(1, 0)
	disc.Position = UDim2.new(1, -Theme.space.sm, 0, Theme.space.sm)
	disc.Size = UDim2.fromOffset(n, n)
	disc.ZIndex = 6
	Make.corner(disc, round)
	if kind == "ring" or kind == "box" then
		-- (The outline is drawn inside the mark's own size: a smaller
		-- frame in its middle wears the line.)
		local ring = Make.frame(disc, "Ring")
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.fromScale(0.5, 0.5)
		ring.Size = UDim2.fromOffset(n - 2 * K.line, n - 2 * K.line)
		Make.corner(ring, math.max(1, round - K.line))
		local stroke = Make.stroke(ring, color, K.line)
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end
	tickMark(disc, math.floor(n * (K.size :: { [string]: number })[kind]), if filled then Theme.color.ink else color)
	return disc
end

-- A drive's picture as a thing to tap: its road, its move (playing on the
-- picked one), and round it the outline that says which is picked.
local function picture(parent: Instance, c: DriveChoices.Choice, size: Vector2, on: boolean, up: boolean): (TextButton, CanvasGroup)
	local b = tapBlock(parent, c)
	b.Size = UDim2.fromOffset(size.X, size.Y)
	local canvas = demo(b, "Road", size, c.move, { up = up, play = on, radius = Theme.radius.md })
	if not on then
		-- The two not picked stand back a little.
		canvas.GroupColor3 = Color3.fromRGB(205, 198, 214)
	end
	local rim = Make.frame(b, "Rim")
	rim.Size = UDim2.fromScale(1, 1)
	rim.ZIndex = 5
	Make.corner(rim, Theme.radius.md)
	Make.stroke(rim, if on then Theme.color.text elseif c.kit then Theme.color.gold else Theme.color.line, if on then Theme.stroke.picked else Theme.stroke.hair, if on or c.kit == nil then 0 else 0.35)
	if on then
		ticked(b)
	end
	return b, canvas
end

-- The dark that words stand on at a picture's foot.
local function shade(canvas: CanvasGroup, tall: number, deep: boolean?)
	local f = Make.frame(canvas, "Shade", Theme.color.ground, 0)
	f.AnchorPoint = Vector2.new(0, 1)
	f.Position = UDim2.fromScale(0, 1)
	f.Size = UDim2.new(1, 0, 0, tall)
	f.ZIndex = 4
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	-- (`deep`: all but solid under the words, where a road's edge line
	-- would run through them.)
	g.Transparency = if deep
		then NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 0.4), NumberSequenceKeypoint.new(0.6, 0.05), NumberSequenceKeypoint.new(1, 0.02) })
		else NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 0.25), NumberSequenceKeypoint.new(1, 0.05) })
	g.Parent = f
end

-- TUNE on a page: the sliders, or first the car they tune (they open
-- once you are in it).
local function pageTune(parent: Instance, c: DriveChoices.Choice, size: Vector2, kind: Button.Kind?): Button.Button
	local tb = Button.new(parent, { text = D.tune, kind = kind or "primary", raised = true, fade = true, round = true, width = size.X, height = size.Y, style = Theme.type.button, onActivated = function()
		if DriveMenu.onTune or KitCar.currentId() == c.kit then
			tune(c)
		else
			tuneWhenIn = true
			pick(c)
		end
	end })
	tb.root.Name = "Tune"
	return tb
end

-- The picked drive's line, and TUNE beside it when it is the one you tune.
local function line(parent: Instance, now: DriveChoices.Choice, size: Vector2): Frame
	local P = D.page
	local row = Make.frame(parent, "Line")
	row.Size = UDim2.fromOffset(size.X, size.Y)
	local roomX = size.X
	if now.kit then
		local tb = pageTune(row, now, Vector2.new(P.tune, D.press))
		tb.root.AnchorPoint = Vector2.new(1, 0.5)
		tb.root.Position = UDim2.new(1, 0, 0.5, -Theme.raisedLift / 2)
		roomX -= P.tune + Theme.space.lg
	end
	local t = about(row, now, Vector2.new(roomX, size.Y))
	t.TextSize = P.about
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.LineHeight = 1.1
	return row
end

-- One of `moves`' strips of road, and what of it changes with the pick.
type Strip = {
	c: DriveChoices.Choice,
	on: boolean?,
	-- A pointer is on it (a PC).
	over: boolean,
	button: TextButton,
	canvas: CanvasGroup,
	rim: UIStroke,
	tick: Frame,
	tickScale: UIScale,
	arabic: TextLabel,
	scale: UIScale,
}

-- Three strips of road side by side, a car driving each drive's move up
-- it without end: what each drive does, seen, all three at once. The
-- one looked at is outlined and lit, the one the car has now is ticked;
-- under them a strip set into the page says the one looked at, and at its
-- end the page's button drives it (TUNE before it on the drive you tune).
-- A tap looks, DRIVE takes it and shuts the page: looking at the kit car's
-- drive does not swap the car in. All of it is shown where the page stands
-- (the outline and the line change): nothing is built again and no
-- picture starts over.
local function moves(root: Frame)
	local P = D.page
	local panel, rect = page(root)
	local list = offered()
	local innerW, innerH = rect.w - 2 * P.pad, rect.h - 2 * P.pad
	local tileW = math.floor((innerW - (#list - 1) * P.gap) / #list)
	local tileH = innerH - P.gap - P.info
	local strips: { Strip } = {}
	-- The drive being looked at: a tap looks, the page's button drives it.
	local looked = currentChoice()
	local update: (atOnce: boolean) -> ()
	for i, c in list do
		local b = Instance.new("TextButton")
		b.Name = c.id
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Parent = panel
		b.Activated:Connect(function()
			if looked ~= c then
				Sound.play("tab")
			end
			looked = c
			update(false)
		end)
		local middle = P.pad + (i - 1) * (tileW + P.gap) + tileW / 2
		-- Held by its middle: it dips and pops about it.
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(middle, P.pad + tileH / 2)
		b.Size = UDim2.fromOffset(tileW, tileH)
		local canvas = demo(b, "Road", Vector2.new(tileW, tileH), c.move, { up = true, play = true, radius = Theme.radius.md })
		shade(canvas, P.shade)
		-- A little dark at its head too, under the pills.
		local top = Make.frame(canvas, "Head", Theme.color.ground, 0)
		top.Size = UDim2.new(1, 0, 0, P.headShade)
		top.ZIndex = 4
		local fall = Instance.new("UIGradient")
		fall.Rotation = 90
		fall.Transparency = NumberSequence.new(0.45, 1)
		fall.Parent = top
		local rim = Make.frame(b, "Rim")
		rim.Size = UDim2.fromScale(1, 1)
		rim.ZIndex = 5
		Make.corner(rim, Theme.radius.md)
		local edge = Make.stroke(rim, Theme.color.line, Theme.stroke.hair, P.rimOff)
		local tick = ticked(b)
		local t = tags(b, c)
		t.Position = UDim2.fromOffset(Theme.space.sm, Theme.space.sm)
		t.ZIndex = 6
		local n = names(b, c, P.name, P.arabic, Theme.color.text, Theme.color.text)
		n.AnchorPoint = Vector2.new(0, 1)
		n.Position = UDim2.new(0, Theme.space.md, 1, -Theme.space.sm)
		n.ZIndex = 6
		-- Under a finger it dips, as every block of the UI does.
		local sc = Make.scale(b)
		local strip: Strip
		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				Motion.play(sc, Theme.motion.pressDown, { Scale = (if strip.on then P.grow else 1) * P.dip })
			end
		end)
		b.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				Motion.play(sc, Theme.motion.pressUp, { Scale = if strip.on then P.grow else 1 })
			end
		end)
		-- Under a PC's pointer its outline lights, as a button lifts.
		b.MouseEnter:Connect(function()
			if not Kit.isTouch() then
				strip.over = true
				if not strip.on then
					Sound.play("tick")
				end
				update(false)
			end
		end)
		b.MouseLeave:Connect(function()
			if strip.over then
				strip.over = false
				update(false)
			end
		end)
		-- As the page opens they come up one after another.
		if fresh then
			Motion.arrive(b, Vector2.new(0, P.rise), (i - 1) * P.stagger)
		end
		strip = { c = c, over = false, button = b, canvas = canvas, rim = edge, tick = tick, tickScale = Make.scale(tick), arabic = n:FindFirstChild("Arabic") :: TextLabel, scale = sc }
		table.insert(strips, strip)
	end

	-- The picked drive, said.
	local info = Make.frame(panel, "Info", Theme.color.ground, P.stripAlpha)
	info.Position = UDim2.fromOffset(P.pad, P.pad + tileH + P.gap)
	info.Size = UDim2.fromOffset(innerW, P.info)
	Make.corner(info, Theme.radius.md)
	Make.stroke(info, Theme.color.line, Theme.stroke.hair, 0.35)
	local said = Make.text(info, "About", "", Theme.type.body, Theme.color.text)
	said.Position = UDim2.fromOffset(Theme.space.lg, 0)
	said.TextSize = P.about
	said.TextWrapped = true
	said.TextTruncate = Enum.TextTruncate.None
	said.TextYAlignment = Enum.TextYAlignment.Center
	said.LineHeight = 1.1
	-- The page's button, at the strip's end where a thumb is: DRIVE takes
	-- the drive looked at and shuts the page; on the one already driven it
	-- says so and is off. TUNE stands before it on the drive you tune.
	local tall = P.info - 2 * P.stripPad - Theme.raisedLift
	local go = Button.new(info, { text = D.go, kind = "primary", sound = "switch", raised = true, fade = true, round = true, width = P.act[2], height = tall, style = Theme.type.button, onActivated = function()
		local want = looked
		if want ~= currentChoice() then
			pick(want)
		end
		DriveMenu.close()
	end })
	go.root.Name = "Go"
	go.root.AnchorPoint = Vector2.new(1, 0)
	go.root.Position = UDim2.new(1, -P.stripPad, 0, P.stripPad)
	local tuned: Button.Button? = nil
	for _, c in list do
		if c.kit then
			local tb = pageTune(info, c, Vector2.new(P.act[1], tall), "light")
			tb.root.AnchorPoint = Vector2.new(1, 0)
			tb.root.Position = UDim2.new(1, -P.stripPad - P.act[2] - P.actGap, 0, P.stripPad)
			tuned = tb
			break
		end
	end
	if fresh then
		Motion.arrive(info, Vector2.new(0, P.rise), #list * P.stagger)
	end

	update = function(atOnce: boolean)
		local now = currentChoice()
		if not table.find(list, looked) then
			looked = now
		end
		local function to(o: Instance, move: Theme.Move, goal: { [string]: any })
			if atOnce then
				for key, value in goal do
					(o :: any)[key] = value
				end
			else
				Motion.play(o, move, goal)
			end
		end
		for _, s in strips do
			local on = s.c == looked
			local driven = s.c == now
			to(s.rim, Theme.motion.fade, { Color = if on or s.over then Theme.color.text else Theme.color.line, Thickness = if on then Theme.stroke.picked else Theme.stroke.hair, Transparency = if on then 0 elseif s.over then P.rimOver else P.rimOff })
			-- The two not picked stand back a little.
			to(s.canvas, Theme.motion.fade, { GroupColor3 = if on then Color3.new(1, 1, 1) else P.back })
			to(s.arabic, Theme.motion.fade, { TextColor3 = if on then Theme.color.gold else Theme.color.text })
			-- The one looked at stands a little forward of the others
			-- (as a picked card grows everywhere in the UI).
			if on ~= s.on then
				s.button.ZIndex = if on then 2 else 1
				to(s.scale, Theme.motion.pick, { Scale = if on then P.grow else 1 })
			end
			-- The tick is on the drive the car has now.
			if driven and not s.tick.Visible and not atOnce then
				s.tickScale.Scale = P.tickFrom
				Motion.play(s.tickScale, Theme.motion.pop, { Scale = 1 })
			end
			s.tick.Visible = driven
			s.on = on
		end
		local same = looked == now
		go.setText(if same then D.inUse else D.go)
		go.setKind(if same then "quiet" else "primary")
		go.setEnabled(not same)
		local tune = tuned ~= nil and looked.kit ~= nil
		if tuned then
			tuned.root.Visible = tune
		end
		said.Size = UDim2.fromOffset(innerW - Theme.space.lg - Theme.space.md - P.stripPad - P.act[2] - (if tune then P.act[1] + P.actGap else 0), P.info)
		if said.Text ~= looked.about then
			said.Text = looked.about
			if not atOnce then
				said.TextTransparency = 1
				Motion.play(said, Theme.motion.panel, { TextTransparency = 0 })
			end
		end
	end
	update(true)
	live = { look = lookId(), icon = iconAt(), update = function()
		update(false)
	end }
end

-- The page's own buttons for the drive looked at: DRIVE takes it and shuts
-- the page (IN USE, and off, on the one the car has already), and TUNE for
-- the drive you tune. `show` sets both for a drive and says whether TUNE
-- is up.
type Acts = { go: Button.Button, tuned: Button.Button?, show: (looked: DriveChoices.Choice) -> boolean }

local function acts(parent: Instance, list: { DriveChoices.Choice }, goSize: Vector2, tuneSize: Vector2, looked: () -> DriveChoices.Choice): Acts
	local go = Button.new(parent, { text = D.go, kind = "primary", sound = "switch", raised = true, fade = true, round = true, width = goSize.X, height = goSize.Y, style = Theme.type.button, onActivated = function()
		local want = looked()
		if want ~= currentChoice() then
			pick(want)
		end
		DriveMenu.close()
	end })
	go.root.Name = "Go"
	local tuned: Button.Button? = nil
	for _, c in list do
		if c.kit then
			tuned = pageTune(parent, c, tuneSize, "light")
			break
		end
	end
	return {
		go = go,
		tuned = tuned,
		show = function(c: DriveChoices.Choice): boolean
			local same = c == currentChoice()
			go.setText(if same then D.inUse else D.go)
			go.setKind(if same then "quiet" else "primary")
			go.setEnabled(not same)
			local tune = tuned ~= nil and c.kit ~= nil
			if tuned then
				tuned.root.Visible = tune
			end
			return tune
		end,
	}
end

-- A line of words changing to another: the new one comes up into place.
local function say(label: TextLabel, text: string, home: UDim2, atOnce: boolean)
	if label.Text == text then
		return
	end
	label.Text = text
	if not atOnce then
		label.TextTransparency = 1
		label.Position = home + UDim2.fromOffset(0, 6)
		Motion.play(label, Theme.motion.panel, { TextTransparency = 0, Position = home })
	end
end

-- One wide picture at a time, each drive's own: the one shown plays, and
-- gives way to the next by passing it (the next comes from the side it
-- stands on in the list). `dress` is given each picture as it is made.
local function pictures(parent: Instance, list: { DriveChoices.Choice }, size: Vector2, props: DriveDemo.Props, dress: (canvas: CanvasGroup) -> ()): (Frame, (i: number, atOnce: boolean) -> ())
	local hold = Make.frame(parent, "Pictures")
	hold.Size = UDim2.fromOffset(size.X, size.Y)
	hold.ClipsDescendants = true
	local shows: { { canvas: CanvasGroup, handle: DriveDemo.Handle } } = {}
	for i, c in list do
		local canvas, handle = demo(hold, c.id, size, c.move, props)
		canvas.Visible = false
		dress(canvas)
		shows[i] = { canvas = canvas, handle = handle }
	end
	local shown = 0
	return hold, function(i: number, atOnce: boolean)
		if i == shown then
			return
		end
		local from = shown
		shown = i
		local new = shows[i]
		new.canvas.Visible = true
		new.handle.setPlay(true)
		if atOnce or from == 0 or Motion.calm() then
			new.canvas.Position = UDim2.new()
			new.canvas.GroupTransparency = 0
			for j, other in shows do
				if j ~= i then
					other.canvas.Visible = false
					other.handle.setPlay(false)
				end
			end
			return
		end
		local dir = if i > from then 1 else -1
		local swap = D.page.swap
		new.canvas.ZIndex = 2
		new.canvas.Position = UDim2.fromOffset(dir * swap, 0)
		new.canvas.GroupTransparency = 1
		Motion.play(new.canvas, Theme.motion.panel, { Position = UDim2.new(), GroupTransparency = 0 })
		for j, other in shows do
			if j ~= i and other.canvas.Visible then
				other.canvas.ZIndex = 1
				Motion.play(other.canvas, Theme.motion.panel, { Position = UDim2.fromOffset(-dir * swap, 0), GroupTransparency = 1 })
				task.delay(Theme.motion.panel.seconds, function()
					if shown ~= j and other.canvas.Parent then
						other.canvas.Visible = false
						other.handle.setPlay(false)
					end
				end)
			end
		end
	end
end

-- A hairline round a picture.
local function rimOn(parent: Instance, like: GuiObject): Frame
	local rim = Make.frame(parent, "Rim")
	rim.Position = like.Position
	rim.Size = like.Size
	rim.ZIndex = 2
	Make.corner(rim, Theme.radius.md)
	Make.stroke(rim, Theme.color.line, Theme.stroke.hair)
	return rim
end

-- A tab's words: its name, and under it its bars and tier; `on`: as they
-- read on the light block.
local function tabWords(parent: Instance, c: DriveChoices.Choice, on: boolean): Frame
	local T = D.tabs
	local ink = if on then Theme.color.ink else Theme.color.text
	local n = Make.text(parent, "Name", c.name, Theme.type.title, ink)
	n.TextSize = T.name
	n.TextXAlignment = Enum.TextXAlignment.Center
	n.TextTruncate = Enum.TextTruncate.None
	n.AnchorPoint = Vector2.new(0.5, 0.5)
	n.Position = UDim2.new(0.5, 0, 0.5, -9)
	n.Size = UDim2.new(1, 0, 0, T.name + 4)
	local t = tierOn(parent, c, on)
	t.AnchorPoint = Vector2.new(0.5, 0.5)
	t.Position = UDim2.new(0.5, 0, 0.5, 13)
	-- The drive the car has: a small tick in the tab's corner.
	local n2 = 16
	local disc = Make.frame(parent, "Tick", if on then Theme.color.ink else Theme.color.text, 0)
	disc.AnchorPoint = Vector2.new(1, 0)
	disc.Position = UDim2.new(1, -Theme.space.sm, 0, Theme.space.sm)
	disc.Size = UDim2.fromOffset(n2, n2)
	Make.corner(disc, n2 / 2)
	local mark = Make.text(disc, "Mark", "✓", Theme.type.label, if on then Theme.color.text else Theme.color.ink)
	mark.TextSize = 11
	mark.Size = UDim2.fromScale(1, 1)
	mark.TextXAlignment = Enum.TextXAlignment.Center
	return disc
end

-- Concept K. Three tabs along the panel's head, the light block sliding
-- to the one looked at (its words dark where the block is over them);
-- under them one wide picture of that drive's move, the car driving it
-- across; on the picture's foot its Arabic name, its line, and the page's
-- buttons. A tap looks, DRIVE takes it (as `moves`).
local function tabs(root: Frame)
	local P, T = D.page, D.tabs
	local panel, rect = page(root, false, T.size)
	local list = offered()
	local innerW, innerH = rect.w - 2 * P.pad, rect.h - 2 * P.pad
	local tabW = (innerW - (#list - 1) * T.gap) / #list
	local looked = currentChoice()
	local update: (atOnce: boolean) -> ()
	local function tabAt(i: number): number
		return (i - 1) * (tabW + T.gap)
	end
	local row = Make.frame(panel, "Tabs")
	row.Position = UDim2.fromOffset(P.pad, P.pad)
	row.Size = UDim2.fromOffset(innerW, T.tall)
	local ticks: { { c: DriveChoices.Choice, disc: Frame } } = {}
	for i, c in list do
		local b = Instance.new("TextButton")
		b.Name = c.id
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Position = UDim2.fromOffset(tabAt(i), 0)
		b.Size = UDim2.fromOffset(tabW, T.tall)
		b.Parent = row
		raisedFace(b, c, false, Theme.radius.md)
		table.insert(ticks, { c = c, disc = tabWords(b, c, false) })
		b.Activated:Connect(function()
			if looked ~= c then
				Sound.play("tab")
			end
			looked = c
			update(false)
		end)
	end
	-- The light block: it slides; the dark words in it stand still (they
	-- are held where the tabs are, and it cuts them to itself).
	local thumb = Make.frame(row, "Thumb")
	thumb.Size = UDim2.fromOffset(tabW, T.tall)
	thumb.ZIndex = 2
	raisedFace(thumb, list[1], true, Theme.radius.md)
	local clip = Make.frame(thumb, "Clip")
	clip.Size = UDim2.fromScale(1, 1)
	clip.ClipsDescendants = true
	local still = Make.frame(clip, "Still")
	still.Size = UDim2.fromOffset(innerW, T.tall)
	for i, c in list do
		local w = Make.frame(still, c.id)
		w.Position = UDim2.fromOffset(tabAt(i), 0)
		w.Size = UDim2.fromOffset(tabW, T.tall)
		table.insert(ticks, { c = c, disc = tabWords(w, c, true) })
	end

	local top = T.tall + Theme.raisedLift + P.gap
	local size = Vector2.new(innerW, innerH - top)
	local hold, show = pictures(panel, list, size, { radius = Theme.radius.md, zoom = T.zoom, mid = T.mid }, function(canvas)
		shade(canvas, T.shade, true)
	end)
	hold.Position = UDim2.fromOffset(P.pad, P.pad + top)
	rimOn(panel, hold)
	local over = Make.frame(panel, "Over")
	over.Position = hold.Position
	over.Size = hold.Size
	over.ZIndex = 3
	local tall = D.press
	local acted = acts(over, list, Vector2.new(P.act[2], tall), Vector2.new(P.act[1], tall), function()
		return looked
	end)
	local footY = -Theme.space.md - Theme.raisedLift
	acted.go.root.AnchorPoint = Vector2.new(1, 1)
	acted.go.root.Position = UDim2.new(1, -Theme.space.md, 1, footY)
	if acted.tuned then
		-- (At the picture's head: beside DRIVE it left the line too
		-- narrow for two rows on the small panel.)
		acted.tuned.root.AnchorPoint = Vector2.new(1, 0)
		acted.tuned.root.Position = UDim2.new(1, -Theme.space.md, 0, Theme.space.md)
	end
	local said = Make.text(over, "About", "", Theme.type.body, Theme.color.text)
	said.AnchorPoint = Vector2.new(0, 1)
	said.TextSize = T.about
	said.TextWrapped = true
	said.TextTruncate = Enum.TextTruncate.None
	said.TextYAlignment = Enum.TextYAlignment.Bottom
	said.LineHeight = 1.1
	local saidAt = UDim2.new(0, Theme.space.lg, 1, -Theme.space.md)
	said.Position = saidAt
	local arabic = Make.text(over, "Arabic", "", Theme.type.arabic, Theme.color.gold)
	arabic.AnchorPoint = Vector2.new(0, 1)
	arabic.TextSize = T.arabic + 3
	arabic.TextTruncate = Enum.TextTruncate.None
	arabic.Size = UDim2.fromOffset(200, T.arabic + 10)
	local arabicAt = UDim2.new(0, Theme.space.lg, 1, -Theme.space.md - 2 * T.about * 1.1 - 6)
	arabic.Position = arabicAt

	update = function(atOnce: boolean)
		local now = currentChoice()
		if not table.find(list, looked) then
			looked = now
		end
		local i = table.find(list, looked) or 1
		local goal, back = UDim2.fromOffset(tabAt(i), 0), UDim2.fromOffset(-tabAt(i), 0)
		if atOnce then
			thumb.Position = goal
			still.Position = back
		else
			Motion.play(thumb, Theme.motion.panel, { Position = goal })
			Motion.play(still, Theme.motion.panel, { Position = back })
		end
		for _, t in ticks do
			t.disc.Visible = t.c == now
		end
		show(i, atOnce)
		acted.show(looked)
		said.Size = UDim2.fromOffset(innerW - Theme.space.lg - 2 * Theme.space.md - P.act[2], 2 * T.about * 1.1 + 4)
		say(said, looked.about, saidAt, atOnce)
		say(arabic, looked.arabic, arabicAt, atOnce)
	end
	update(true)
	live = { look = lookId(), icon = iconAt(), update = function()
		update(false)
	end }
end

-- Concept F. One wide picture of the drive looked at, its name large on
-- the picture's right over its line; under it one slider with a stop for
-- each drive, its tier over the stop and its name under: the knob is
-- dragged, or a stop tapped, and the track is gold up to it. The page's
-- buttons stand at the slider's end.
local function slider(root: Frame)
	local P, S = D.page, D.slider
	local panel, rect = page(root, false, S.size)
	local list = offered()
	local innerW, innerH = rect.w - 2 * P.pad, rect.h - 2 * P.pad
	local looked = currentChoice()
	local update: (atOnce: boolean) -> ()
	local size = Vector2.new(innerW, innerH - P.gap - S.zone)
	local hold, show = pictures(panel, list, size, { radius = Theme.radius.md, zoom = S.zoom, mid = S.mid, along = S.along }, function(canvas)
		-- The dark its name stands on, at the picture's right.
		local f = Make.frame(canvas, "Shade", Theme.color.ground, 0)
		f.Size = UDim2.fromScale(1, 1)
		f.ZIndex = 4
		local g = Instance.new("UIGradient")
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.62, 0.18), NumberSequenceKeypoint.new(1, 0.04) })
		g.Parent = f
	end)
	hold.Position = UDim2.fromOffset(P.pad, P.pad)
	rimOn(panel, hold)
	local over = Make.frame(panel, "Over")
	over.Position = hold.Position
	over.Size = hold.Size
	over.ZIndex = 3
	local function right(name: string, style: Theme.TextStyle, color: Color3, textSize: number, y: number, tall: number): (TextLabel, UDim2)
		local t = Make.text(over, name, "", style, color)
		t.TextSize = textSize
		t.TextXAlignment = Enum.TextXAlignment.Right
		t.TextTruncate = Enum.TextTruncate.None
		t.AnchorPoint = Vector2.new(1, 0)
		t.Size = UDim2.fromOffset(S.aboutWide, tall)
		local home = UDim2.new(1, -Theme.space.lg, 0, y)
		t.Position = home
		return t, home
	end
	local name, nameAt = right("Name", Theme.type.hero, Theme.color.text, S.name, Theme.space.md, S.name + 6)
	local arabic, arabicAt = right("Arabic", Theme.type.arabic, Theme.color.gold, S.arabic, Theme.space.md + S.name + 4, S.arabic + 8)
	local said, saidAt = right("About", Theme.type.body, Theme.color.text, S.about, Theme.space.md + S.name + S.arabic + 18, 3 * S.about * 1.1 + 4)
	said.TextWrapped = true
	said.TextYAlignment = Enum.TextYAlignment.Top
	said.LineHeight = 1.1

	local zone = Make.frame(panel, "Slider")
	zone.Position = UDim2.fromOffset(P.pad, P.pad + size.Y + P.gap)
	zone.Size = UDim2.fromOffset(innerW, S.zone)
	local tall = D.press
	local acted = acts(zone, list, Vector2.new(P.act[2], tall), Vector2.new(P.act[2], tall), function()
		return looked
	end)
	acted.go.root.AnchorPoint = Vector2.new(1, 1)
	acted.go.root.Position = UDim2.new(1, 0, 1, -Theme.raisedLift)
	if acted.tuned then
		acted.tuned.root.AnchorPoint = Vector2.new(1, 0)
		acted.tuned.root.Position = UDim2.new(1, 0, 0, 0)
	end
	local trackW = innerW - P.act[2] - Theme.space.xl
	local x1, xn = S.inset, trackW - S.inset
	local function stopAt(i: number): number
		return x1 + (i - 1) / math.max(#list - 1, 1) * (xn - x1)
	end
	local midY = S.zone / 2
	local over2 = 6
	local track = Make.frame(zone, "Track", Theme.color.ground, 0.35)
	track.Position = UDim2.fromOffset(x1 - over2, midY - S.track / 2)
	track.Size = UDim2.fromOffset(xn - x1 + 2 * over2, S.track)
	Make.corner(track, 999)
	Make.stroke(track, Theme.color.line, Theme.stroke.hair)
	local fill = Make.frame(zone, "Fill", Theme.color.gold, 0)
	fill.Position = track.Position
	fill.Size = UDim2.fromOffset(over2, S.track)
	Make.corner(fill, 999)
	local stops: { { c: DriveChoices.Choice, name: TextLabel, word: TextLabel, scale: UIScale } } = {}
	for i, c in list do
		local dot = Make.frame(zone, "Stop", Theme.color.text, 0.4)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromOffset(stopAt(i), midY)
		dot.Size = UDim2.fromOffset(4, 4)
		Make.corner(dot, 999)
		local t = tier(zone, c, Theme.color.gold, Theme.color.text, 0.75, Theme.color.textDim)
		t.AnchorPoint = Vector2.new(0.5, 1)
		t.Position = UDim2.fromOffset(stopAt(i), midY - S.knob / 2 - 8)
		local n = Make.text(zone, c.id, c.name, Theme.type.title, Theme.color.textDim)
		n.TextSize = S.stop
		n.TextXAlignment = Enum.TextXAlignment.Center
		n.TextTruncate = Enum.TextTruncate.None
		n.AnchorPoint = Vector2.new(0.5, 0.5)
		n.Position = UDim2.fromOffset(stopAt(i), midY + S.knob / 2 + 8 + S.stop / 2)
		n.Size = UDim2.fromOffset(2 * S.inset + 20, S.stop + 4)
		table.insert(stops, { c = c, name = n, word = t:FindFirstChild("Word") :: TextLabel, scale = Make.scale(n) })
	end
	local knob = Make.frame(zone, "Knob")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(S.knob, S.knob)
	knob.ZIndex = 3
	raisedFace(knob, list[1], true, 999)
	local knobScale = Make.scale(knob)
	local function place(x: number, move: Theme.Move?)
		local kp = UDim2.fromOffset(x, midY - Theme.raisedLift / 2)
		local fs = UDim2.fromOffset(x - x1 + over2, S.track)
		if move then
			Motion.play(knob, move, { Position = kp })
			Motion.play(fill, move, { Size = fs })
		else
			knob.Position = kp
			fill.Size = fs
		end
	end
	-- The whole slider takes a finger: the knob goes after it, the drive
	-- nearest is looked at, and let go it settles on that drive's stop.
	local hit = Instance.new("TextButton")
	hit.Name = "Hit"
	hit.AutoButtonColor = false
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.Size = UDim2.fromOffset(trackW, S.zone)
	hit.ZIndex = 4
	hit.Parent = zone
	local held: InputObject? = nil
	local function follow(io: InputObject)
		local x = math.clamp((io.Position.X - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1) * trackW, x1, xn)
		place(x, Theme.motion.pressDown)
		local c = list[math.floor((x - x1) / (xn - x1) * (#list - 1) + 0.5) + 1]
		if c ~= looked then
			looked = c
			Sound.play("tab")
			update(false)
		end
	end
	hit.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			held = io
			Motion.play(knobScale, Theme.motion.pressDown, { Scale = S.held })
			follow(io)
		end
	end)
	local changed = UserInputService.InputChanged:Connect(function(io: InputObject)
		local h = held
		if h and (io == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and io.UserInputType == Enum.UserInputType.MouseMovement)) then
			follow(io)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(io: InputObject)
		local h = held
		if h and (io == h or io.UserInputType == h.UserInputType) then
			held = nil
			Motion.play(knobScale, Theme.motion.pressUp, { Scale = 1 })
			place(stopAt(table.find(list, looked) or 1), Theme.motion.pop)
		end
	end)
	zone.Destroying:Connect(function()
		changed:Disconnect()
		ended:Disconnect()
	end)

	update = function(atOnce: boolean)
		local now = currentChoice()
		if not table.find(list, looked) then
			looked = now
		end
		local i = table.find(list, looked) or 1
		if not held then
			place(stopAt(i), if atOnce then nil else Theme.motion.pop)
		end
		for _, st in stops do
			local on = st.c == looked
			local goal = { TextColor3 = if on then Theme.color.text else Theme.color.textDim }
			if atOnce then
				st.name.TextColor3 = goal.TextColor3
				st.scale.Scale = if on then S.held else 1
			else
				Motion.play(st.name, Theme.motion.fade, goal)
				Motion.play(st.scale, Theme.motion.pick, { Scale = if on then S.held else 1 })
			end
			st.word.TextColor3 = if on then Theme.color.gold else Theme.color.textDim
		end
		show(i, atOnce)
		acted.show(looked)
		say(name, looked.name, nameAt, atOnce)
		say(arabic, looked.arabic, arabicAt, atOnce)
		say(said, looked.about, saidAt, atOnce)
	end
	update(true)
	live = { look = lookId(), icon = iconAt(), update = function()
		update(false)
	end }
end

-- Concept J. No panel: three tall pictures side by side, leaning as the
-- UI's slanted blocks lean, a car driving each drive's move up it; each
-- drive's tier, name and line on its picture's foot. The one looked at is
-- bright, the outline glides to it, its words step up and DRIVE comes up
-- under them (IN USE on the one the car has, which is ticked); the drive
-- you tune has TUNE at its head. A tap looks, DRIVE takes it (as `moves`).
local function thirdsOf(root: Frame, T: typeof(D.thirds))
	local P = D.page
	-- (An older animation does not lean: the pictures stand straight.)
	if animAt() < D.anims.leans then
		T = (D :: any).upright
	end
	-- (The ✕ stands clear of the leaning pictures' top corner, and in the
	-- same place for the straight ones: where Settings' is.)
	local stage, rect = page(root, true, T.size, math.tan(math.rad(math.abs(D.thirds.lean))) * T.size.Y / 2, T.down)
	local motion = D.motions.names[motionAt()]
	local list = offered()
	local H = rect.h
	local lean = math.rad(T.lean)
	local tan = math.tan(lean)
	local off = H * tan
	local W = (rect.w - off - (#list - 1) * T.gap) / #list
	local function middle(i: number): number
		return off / 2 + W / 2 + (i - 1) * (W + T.gap)
	end
	-- A column's left side at `y` down the page.
	local function left(i: number, y: number): number
		return middle(i) - W / 2 + (H / 2 - y) * tan
	end
	local looked = currentChoice()
	local update: (atOnce: boolean) -> ()
	-- The pictures lean in one group that cuts their heads and feet level.
	local cut = Instance.new("CanvasGroup")
	cut.Name = "Thirds"
	cut.BackgroundTransparency = 1
	cut.BorderSizePixel = 0
	cut.Size = UDim2.fromScale(1, 1)
	cut.Parent = stage
	local over = Make.frame(stage, "Over")
	over.Size = UDim2.fromScale(1, 1)
	over.ZIndex = 2
	local rise = D.press + Theme.raisedLift + Theme.space.sm
	type Third = { c: DriveChoices.Choice, canvas: CanvasGroup, handle: DriveDemo.Handle, stack: Frame, rest: UDim2, go: Button.Button, goAt: UDim2, tick: Frame, tune: Button.Button?, tag: Frame? }
	local cols: { Third } = {}
	for i, c in list do
		local canvas, handle = demo(cut, c.id, Vector2.new(W, H), c.move, { up = true, play = motion == "all", lean = T.lean, along = T.along, clear = if motion == "eased" then D.motions.clear else nil })
		-- (A picture with no lean is not placed by its middle unless told.)
		canvas.AnchorPoint = Vector2.new(0.5, 0.5)
		canvas.Position = UDim2.fromOffset(middle(i), H / 2)
		local dark = Make.frame(handle.scene, "Shade", Theme.color.ground, 0)
		dark.AnchorPoint = Vector2.new(0.5, 1)
		dark.Position = UDim2.fromScale(0.5, 1)
		dark.Size = UDim2.new(1.8, 0, 0, T.shade)
		dark.ZIndex = 4
		local fall = Instance.new("UIGradient")
		fall.Rotation = 90
		fall.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 0.05) })
		fall.Parent = dark
		-- What takes the tap leans as the picture does.
		local b = Instance.new("TextButton")
		b.Name = c.id
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromOffset(middle(i), H / 2)
		b.Size = UDim2.fromOffset(W * math.cos(lean), H - W * math.sin(lean) - 2)
		b.Rotation = T.lean
		b.Parent = over
		b.Activated:Connect(function()
			if looked ~= c then
				Sound.play("tab")
			end
			looked = c
			update(false)
		end)
		-- Its words, on its foot: they are cut at the picture's foot, so
		-- its button comes up from under it.
		local words = Make.frame(over, "Words")
		words.Position = UDim2.fromOffset(middle(i) - W / 2 - off / 2, 0)
		words.Size = UDim2.fromOffset(W + off, H)
		words.ClipsDescendants = true
		-- (In `words` a column's left side at `y` is (H - y) * tan.)
		local tallest = 124
		local x = (T.foot + tallest) * tan + T.pad
		local wide = W + T.foot * tan - T.pad - x
		local stack = Make.frame(words, "Stack")
		stack.AnchorPoint = Vector2.new(0, 1)
		stack.AutomaticSize = Enum.AutomaticSize.Y
		stack.Size = UDim2.fromOffset(wide, 0)
		local rest = UDim2.fromOffset(x, H - T.foot)
		stack.Position = rest
		Make.list(stack, true, 2)
		local head = Make.frame(stack, "Head")
		head.LayoutOrder = 1
		head.Size = UDim2.new(1, 0, 0, T.arabic + 4)
		local level = tier(head, c, Theme.color.gold, Theme.color.text, 0.75, Theme.color.gold)
		level.AnchorPoint = Vector2.new(0, 1)
		level.Position = UDim2.new(0, 1, 1, -3)
		local ar = Make.text(head, "Arabic", c.arabic, Theme.type.arabic, Theme.color.gold)
		ar.TextSize = T.arabic
		ar.TextXAlignment = Enum.TextXAlignment.Right
		ar.TextTruncate = Enum.TextTruncate.None
		ar.AnchorPoint = Vector2.new(1, 0)
		ar.Position = UDim2.fromScale(1, 0)
		ar.Size = UDim2.new(0.5, 0, 1, 0)
		local n = Make.text(stack, "Name", c.name, Theme.type.title, Theme.color.text)
		n.LayoutOrder = 2
		n.TextSize = T.name
		n.TextTruncate = Enum.TextTruncate.None
		n.Size = UDim2.new(1, 0, 0, T.name + 4)
		local a = Make.text(stack, "About", c.about, Theme.type.body, Theme.color.text)
		a.LayoutOrder = 3
		a.TextSize = T.about
		a.TextWrapped = true
		a.TextTruncate = Enum.TextTruncate.None
		a.TextYAlignment = Enum.TextYAlignment.Top
		a.LineHeight = 1.1
		a.AutomaticSize = Enum.AutomaticSize.Y
		a.Size = UDim2.new(1, 0, 0, 0)
		local go = Button.new(words, { text = D.go, kind = "primary", sound = "switch", raised = true, fade = true, round = true, width = W - 2 * T.pad - 2, height = D.press, style = Theme.type.button, onActivated = function()
			if c ~= currentChoice() then
				pick(c)
			end
			DriveMenu.close()
		end })
		go.root.Name = "Go"
		go.root.AnchorPoint = Vector2.new(0, 1)
		local goAt = UDim2.fromOffset(T.foot * tan + T.pad, H - T.foot - Theme.raisedLift)
		go.root.Position = goAt
		-- At its head: the tick on the drive the car has, and on the one
		-- you tune its tag, TUNE in its place while it is looked at.
		local tick = ticked(over)
		tick.AnchorPoint = Vector2.new(1, 0)
		tick.Position = UDim2.fromOffset(left(i, T.pad + P.tick / 2) + W - T.pad, T.pad)
		local tuneB: Button.Button? = nil
		local tag: Frame? = nil
		if c.kit then
			local tb = pageTune(over, c, Vector2.new(T.tune, D.press), "light")
			tb.root.Position = UDim2.fromOffset(left(i, T.pad + D.press / 2) + T.pad, T.pad)
			tuneB = tb
			local tg = tunableTag(over)
			tg.Position = UDim2.fromOffset(left(i, T.pad + P.chip / 2) + T.pad, T.pad)
			tag = tg
		end
		cols[i] = { c = c, canvas = canvas, handle = handle, stack = stack, rest = rest, go = go, goAt = goAt, tick = tick, tune = tuneB, tag = tag }
	end
	-- The outline: two leaning sides and a level head and foot, as one
	-- piece that glides to the drive looked at.
	local sel = Make.frame(over, "Picked")
	sel.AnchorPoint = Vector2.new(0.5, 0)
	sel.Size = UDim2.fromOffset(W + off, H)
	for _, sx in { 0, W } do
		local side = Make.frame(sel, "Side", Theme.color.text, 0)
		side.AnchorPoint = Vector2.new(0.5, 0.5)
		side.Position = UDim2.fromOffset(off / 2 + sx, H / 2)
		side.Size = UDim2.fromOffset(T.line, H / math.cos(lean))
		side.Rotation = T.lean
	end
	local headLine = Make.frame(sel, "Head", Theme.color.text, 0)
	headLine.Position = UDim2.fromOffset(off, 0)
	headLine.Size = UDim2.fromOffset(W, T.line)
	local footLine = Make.frame(sel, "Foot", Theme.color.text, 0)
	footLine.Position = UDim2.fromOffset(0, H - T.line)
	footLine.Size = UDim2.fromOffset(W, T.line)

	update = function(atOnce: boolean)
		local now = currentChoice()
		if not table.find(list, looked) then
			looked = now
		end
		local function to(o: Instance, move: Theme.Move, goal: { [string]: any })
			if atOnce then
				for key, value in goal do
					(o :: any)[key] = value
				end
			else
				Motion.play(o, move, goal)
			end
		end
		for i, col in cols do
			local on = col.c == looked
			local driven = col.c == now
			to(col.canvas, Theme.motion.fade, { GroupColor3 = if on then Color3.new(1, 1, 1) elseif motion == "eased" then D.motions.still else T.back })
			-- Only the one looked at drives, unless they all do.
			if motion ~= "all" then
				col.handle.ease(on, if motion ~= "eased" or atOnce then 0 elseif on then D.motions.ease else D.motions.stand)
			end
			-- Its words step up, and its button comes up under them.
			to(col.stack, Theme.motion.panel, { Position = if on then col.rest + UDim2.fromOffset(rise * tan, -rise) else col.rest })
			to(col.go.root, Theme.motion.panel, { Position = if on then col.goAt else col.goAt + UDim2.fromOffset(-(rise + T.foot) * tan, rise + T.foot) })
			col.go.setText(if driven then D.inUse else D.go)
			col.go.setKind(if driven then "quiet" else "primary")
			col.go.setEnabled(on and not driven)
			col.tick.Visible = driven
			if col.tune and col.tag then
				col.tune.root.Visible = on
				col.tag.Visible = not on
			end
			if on then
				to(sel, Theme.motion.panel, { Position = UDim2.fromOffset(middle(i), 0) })
			end
		end
	end
	update(true)
	live = { look = lookId(), icon = iconAt(), update = function()
		update(false)
	end }
end

local function thirds(root: Frame)
	thirdsOf(root, D.thirds)
end

-- `thirds` with its pictures standing straight (D.upright: no lean).
local function upright(root: Frame)
	thirdsOf(root, (D :: any).upright)
end

-- The three as raised blocks down the left, the picked one the light
-- block; on the right its move playing large, its line under it.
local function stage(root: Frame)
	local P, S = D.page, D.stage
	local panel, rect = page(root)
	local list = offered()
	local now = currentChoice()
	local innerW, innerH = rect.w - 2 * P.pad, rect.h - 2 * P.pad
	local blockH = math.floor((innerH - (#list - 1) * P.gap) / #list) - Theme.raisedLift
	for i, c in list do
		local on = c == now
		local b = tapBlock(panel, c)
		b.Position = UDim2.fromOffset(P.pad, P.pad + (i - 1) * (blockH + Theme.raisedLift + P.gap))
		b.Size = UDim2.fromOffset(S.side, blockH)
		local r = raisedFace(b, c, on, Theme.radius.md)
		local n = names(b, c, S.name, S.arabic, r.ink, if on then r.ink else Theme.color.gold)
		n.AnchorPoint = Vector2.new(0, 0.5)
		n.Position = UDim2.new(0, Theme.space.lg, 0.5, -11)
		local row = Make.frame(b, "Under")
		row.AutomaticSize = Enum.AutomaticSize.X
		row.Size = UDim2.fromOffset(0, D.level.heights[#D.level.heights])
		row.AnchorPoint = Vector2.new(0, 0.5)
		row.Position = UDim2.new(0, Theme.space.lg, 0.5, 15)
		local rl = Make.list(row, false, Theme.space.md)
		rl.VerticalAlignment = Enum.VerticalAlignment.Bottom
		tierOn(row, c, on).LayoutOrder = 1
		if c.kit then
			local w = Make.text(row, "Tunable", D.tunable, Theme.type.label, if on then r.ink else Theme.color.gold)
			w.LayoutOrder = 2
			w.TextSize = D.tierSize
			w.AutomaticSize = Enum.AutomaticSize.X
			w.Size = UDim2.fromOffset(0, D.tierSize)
			w.TextTruncate = Enum.TextTruncate.None
		end
		pop(b, c.id, 1)
	end
	local x = P.pad + S.side + P.gap + Theme.space.xs
	local w = innerW - S.side - P.gap - Theme.space.xs
	local h = innerH - P.gap - P.info
	local canvas = demo(panel, "Road", Vector2.new(w, h), now.move, { play = true, radius = Theme.radius.md })
	canvas.Position = UDim2.fromOffset(x, P.pad)
	local rim = Make.frame(panel, "Rim")
	rim.Position = canvas.Position
	rim.Size = canvas.Size
	Make.corner(rim, Theme.radius.md)
	Make.stroke(rim, Theme.color.line, Theme.stroke.hair)
	line(panel, now, Vector2.new(w - Theme.space.xs, P.info)).Position = UDim2.fromOffset(x + Theme.space.xs, P.pad + h + P.gap)
end

-- A panel's small heading, as Settings' are.
local function heading(parent: Instance, text: string, color: Color3): TextLabel
	local t = Make.text(parent, "Heading", text, Theme.type.title, color)
	t.TextSize = D.page.heading
	t.Size = UDim2.new(1, 0, 0, D.page.heading + 4)
	return t
end

-- Two panels: the two tunes of your own car, ready to drive, and the car
-- you tune, apart, with its TUNE. Every drive's line is always there.
local function split(root: Frame)
	local P, S = D.page, D.split
	local panel, rect = page(root)
	-- The page's one panel is the frame only: its two halves are the panels.
	panel.BackgroundTransparency = 1
	for _, child in panel:GetChildren() do
		if child:IsA("UIStroke") or child:IsA("UIGradient") then
			child:Destroy()
		end
	end
	local list = offered()
	local now = currentChoice()
	local own: { DriveChoices.Choice }, tuned: DriveChoices.Choice? = {}, nil
	for _, c in list do
		if c.kit then
			tuned = c
		else
			table.insert(own, c)
		end
	end
	local leftW = if tuned then math.floor((rect.w - P.gap) * S.left) else rect.w
	local left = Panel.new(panel, "Ready")
	left.Size = UDim2.fromOffset(leftW, rect.h)
	heading(left, D.ready, Theme.color.text).Position = UDim2.fromOffset(P.pad + 2, P.pad - 2)
	local top = P.pad + P.heading + Theme.space.sm
	local rowH = math.floor((rect.h - top - P.pad - (#own - 1) * P.gap) / math.max(#own, 1))
	for i, c in own do
		local on = c == now
		local y = top + (i - 1) * (rowH + P.gap)
		local b = picture(left, c, Vector2.new(S.picture, rowH), on, false)
		b.Position = UDim2.fromOffset(P.pad, y)
		pop(b, c.id, 1)
		-- The words beside it pick it too.
		local words = tapBlock(left, c)
		words.Name = c.id .. "Words"
		words.Position = UDim2.fromOffset(P.pad + S.picture + Theme.space.md, y)
		words.Size = UDim2.fromOffset(leftW - 2 * P.pad - S.picture - Theme.space.md, rowH)
		names(words, c, S.name, S.arabic, Theme.color.text, Theme.color.gold)
		local t = tier(words, c, Theme.color.gold, Theme.color.line, 0, Theme.color.gold)
		t.Position = UDim2.fromOffset(0, S.name + 12)
		local a = about(words, c, Vector2.new(leftW - 2 * P.pad - S.picture - Theme.space.md, rowH - S.name - 36))
		a.TextSize = S.about
		a.TextYAlignment = Enum.TextYAlignment.Top
		a.Position = UDim2.fromOffset(0, S.name + 36)
	end
	if not tuned then
		return
	end
	local c = tuned
	local on = c == now
	local rightW = rect.w - leftW - P.gap
	local right = Panel.new(panel, "Own", { line = false })
	right.Position = UDim2.fromOffset(leftW + P.gap, 0)
	right.Size = UDim2.fromOffset(rightW, rect.h)
	Make.stroke(right, Theme.color.gold, Theme.stroke.hair, 0.3)
	heading(right, D.own, Theme.color.gold).Position = UDim2.fromOffset(P.pad + 2, P.pad - 2)
	local innerW = rightW - 2 * P.pad
	local tuneH = D.press + Theme.raisedLift
	local wordsH = S.name + 36 + 3 * (S.about + 3)
	local picH = rect.h - top - P.pad - tuneH - wordsH - 2 * Theme.space.sm
	local b = picture(right, c, Vector2.new(innerW, picH), on, false)
	b.Position = UDim2.fromOffset(P.pad, top)
	pop(b, c.id, 1)
	local words = tapBlock(right, c)
	words.Name = c.id .. "Words"
	words.Position = UDim2.fromOffset(P.pad, top + picH + Theme.space.sm)
	words.Size = UDim2.fromOffset(innerW, wordsH)
	names(words, c, S.name, S.arabic, Theme.color.text, Theme.color.gold)
	tier(words, c, Theme.color.gold, Theme.color.line, 0, Theme.color.gold).Position = UDim2.fromOffset(0, S.name + 12)
	local a = about(words, c, Vector2.new(innerW, wordsH - S.name - 36))
	a.TextSize = S.about
	a.TextYAlignment = Enum.TextYAlignment.Top
	a.Position = UDim2.fromOffset(0, S.name + 36)
	local tb = pageTune(right, c, Vector2.new(innerW, D.press))
	tb.root.AnchorPoint = Vector2.new(0, 1)
	tb.root.Position = UDim2.new(0, P.pad, 1, -P.pad - Theme.raisedLift)
end

-- Concept N: three short rows hanging under the top row's DRIVE button, the
-- picked one the light block, each with its level's bars. Nothing behind it
-- is dimmed or put away; a tap on a row takes the drive and shuts the menu,
-- a tap anywhere else shuts it.
local function drop(root: Frame)
	local L = D.drop
	-- (Clear: it only catches the tap outside.)
	dim(root, 1)
	local offer = offered()
	local now = currentChoice()
	local lift = Theme.raisedLift
	local inner = L.width - 2 * L.pad
	local tall = 2 * L.pad + #offer * (L.row + lift) + (#offer - 1) * L.gap
	-- Under the DRIVE button where the top row has it; under the row's
	-- middle of the screen where it does not.
	local x, y = room.X / 2, L.under
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local bar = playerGui and playerGui:FindFirstChild("HajwalaTopBar")
	local button = bar and bar:FindFirstChild("DRIVE", true)
	local sc = root:FindFirstChildOfClass("UIScale")
	local k = if sc then sc.Scale else 1
	if button and button:IsA("GuiObject") and button.AbsoluteSize.X > 0 then
		local at = (button.AbsolutePosition - root.AbsolutePosition) / k
		x = at.X + button.AbsoluteSize.X / k / 2
		y = at.Y + button.AbsoluteSize.Y / k + L.under
	end
	x = math.clamp(x, L.edge + L.width / 2, room.X - L.edge - L.width / 2)
	local panel = Panel.new(root, "Panel")
	panel.Active = true
	panel.AnchorPoint = Vector2.new(0.5, 0)
	panel.Position = UDim2.fromOffset(math.floor(x), math.floor(y))
	panel.Size = UDim2.fromOffset(L.width, tall)
	local rowY = L.pad
	for _, c in offer do
		local on = c.id == now.id
		local b = Instance.new("TextButton")
		b.Name = c.id
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Position = UDim2.fromOffset(L.pad, rowY)
		b.Size = UDim2.fromOffset(inner, L.row)
		b.Parent = panel
		local ink = Theme.color.gold
		if on then
			local r = Theme.raised.light
			Make.raiseBox(b, r.top, r.lip, Theme.radius.sm)
			ink = r.ink
		end
		local name = Make.text(b, "Name", c.name, Theme.type.title, ink)
		name.TextSize = L.name
		name.Position = UDim2.fromOffset(Theme.space.md, 0)
		name.Size = UDim2.new(1, -2 * Theme.space.md, 1, 0)
		name.TextTruncate = Enum.TextTruncate.None
		local lv = bars(b, c.level, ink, ink, 1)
		lv.AnchorPoint = Vector2.new(1, 0.5)
		lv.Position = UDim2.new(1, -Theme.space.md, 0.5, 0)
		b.Activated:Connect(function()
			if not on then
				pick(c)
			end
			DriveMenu.close()
		end)
		rowY += L.row + lift + L.gap
	end
	-- The way to the other layouts while the owner chooses (2026-12-15:
	-- "let me switch between that one and the other ones"): a small chip
	-- under the panel, as the pages' LAYOUT button; it goes with the pick.
	local chip = Instance.new("TextButton")
	chip.Name = "Layout"
	chip.AutoButtonColor = false
	chip.BackgroundColor3 = Theme.raised.block.top
	chip.BackgroundTransparency = 0.2
	chip.BorderSizePixel = 0
	chip.AnchorPoint = Vector2.new(0.5, 0)
	chip.Position = UDim2.new(0.5, 0, 1, L.under)
	chip.Size = UDim2.fromOffset(L.chip.X, L.chip.Y)
	chip.FontFace = Theme.type.label.font
	chip.TextSize = 13
	chip.TextColor3 = Theme.color.text
	chip.Text = `{D.layout} {table.find(D.looks, lookId())}/{#D.looks}`
	chip.Parent = panel
	Make.corner(chip, Theme.radius.sm)
	Make.solid(chip)
	chip.Activated:Connect(nextLook)
	chip.Visible = D.choosing
	if fresh then
		Motion.arrive(panel, Vector2.new(0, -Theme.space.sm))
	end
end

local LAYOUTS: { [string]: (Frame) -> () } = { upright = upright, drop = drop, tabs = tabs, thirds = thirds, slider = slider, moves = moves, stage = stage, split = split, posters = posters, gate = gate, tiles = tiles, list = rows, steps = steps, detail = detail }

-- A page has the screen to itself: the driving HUD, the top row and the
-- controls are put away while one is up, and the road is blurred.
local function setAside(on: boolean)
	if on == aside then
		return
	end
	aside = on
	HudLab.setCovered(on)
	TopBar.setShown(not on)
	if on then
		TouchControls.hide("driveMenu")
	else
		TouchControls.show("driveMenu")
	end
	-- The road goes soft as the page opens and comes back as it shuts.
	local blur = Lighting:FindFirstChild(BLUR)
	if on then
		if not blur then
			blur = Instance.new("BlurEffect")
			blur.Name = BLUR;
			(blur :: BlurEffect).Size = 0
			blur.Parent = Lighting
		end
		Motion.play(blur :: Instance, Theme.motion.panel, { Size = D.page.blur })
	elseif blur then
		Motion.play(blur, Theme.motion.fade, { Size = 0 })
		task.delay(Theme.motion.fade.seconds, function()
			if not aside then
				blur:Destroy()
			end
		end)
	end
end

draw = function()
	if gui and gui.Parent and isOpen and live and not fresh and live.look == lookId() and live.icon == iconAt() then
		live.update()
		popped = nil
		return
	end
	live = nil
	if gui then
		gui:Destroy()
		gui = nil
	end
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	setAside(isOpen and playerGui ~= nil and D.pages[lookId()] == true)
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
	room = made.AbsoluteSize / s
	rowMiddle = Chrome.rowMiddle(made, s)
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
	for _, c in offered() do
		if c.kit then
			KitCar.ready(c.kit)
		end
	end
	draw()
end

function DriveMenu.close()
	tuneWhenIn = false
	if isOpen then
		-- (Nothing is sent if the kit car was just taken.)
		KitCar.ready(nil)
	end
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
			local now = currentChoice()
			if tuneWhenIn and now.kit ~= nil and KitCar.currentId() == now.kit then
				tuneWhenIn = false
				tune()
			else
				draw()
			end
		end
	end)
end

-- The starting drive, when it is a kit car (D.start): taken as the player's
-- own car is first driven. The place may say it has the kit a moment after
-- that, so it is waited for; `still` says the own car is still being driven
-- and nothing else has it (a garage visit).
local START_WAIT_S = 6

-- Black over everything, at once (DriveChoices.startCover); the function
-- returned clears it. nil when the start is not a kit car here.
function DriveMenu.startCover(): (() -> ())?
	local c = D.find(D.start)
	if not (c and c.kit) then
		return nil
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaStartCover"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 10000
	gui.ScreenInsets = Enum.ScreenInsets.None
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BorderSizePixel = 0
	f.Active = true
	f.Parent = gui
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local cleared = false
	return function()
		if cleared then
			return
		end
		cleared = true
		local t = TweenService:Create(f, TweenInfo.new(D.startCover.fadeOutSeconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { BackgroundTransparency = 1 })
		t.Completed:Once(function()
			gui:Destroy()
		end)
		t:Play()
	end
end

function DriveMenu.takeStart(still: () -> boolean, clear: (() -> ())?)
	local c = D.find(D.start)
	local kit = c and c.kit
	if not kit then
		if clear then
			clear()
		end
		return
	end
	task.spawn(function()
		local t0 = os.clock()
		local asked = false
		while os.clock() - t0 < (if asked then D.startCover.maxSeconds else START_WAIT_S) do
			if asked then
				-- In the kit car: the black clears once it has settled.
				local character = Players.LocalPlayer.Character
				local hum = character and character:FindFirstChildOfClass("Humanoid")
				if hum and hum.SeatPart and hum.SeatPart.Name == "DriveSeat" then
					task.wait(D.startCover.settleSeconds)
					break
				end
			elseif not still() or KitCar.currentId() ~= nil then
				break
			elseif KitCar.has(kit) then
				KitCar.pick(kit, true)
				asked = true
			end
			task.wait(if asked then 0.05 else 0.25)
		end
		if clear then
			clear()
		end
	end)
end

function DriveMenu.start()
	local player = Players.LocalPlayer
	-- A car starts on one of the three (an unpicked car's feel is Main,
	-- which is none of them).
	local first = D.find(D.start)
	if first and first.kit then
		first = D.find(D.startOwn)
	end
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
	-- (Another animation is another picture: the page is built again.)
	for _, name in { D.anims.attribute, D.motions.attribute, D.ticks.attribute, D.ticks.color.attribute, KitTune.catch.attribute, KitTune.cameraFollow.attribute } do
		player:GetAttributeChangedSignal(name):Connect(function()
			if isOpen then
				live = nil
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
