--!strict
-- The drive menu: the three drives a player chooses between (Shared
-- .DriveChoices has the owner's words, the names and the sizes). The top
-- row's DRIVE button opens and shuts it, while driving our own car or the
-- kit car. Two of the drives are tunes of our own car (DriftStyle.setDrive);
-- the third swaps in the A-Chassis kit car (KitCar.pick) and is the one
-- with TUNE (the kit car's sliders).
--
-- One layout, `thirds`: three tall leaning pictures of the drives' moves
-- (client DriveDemo), the owner's pick of 2026-12-15 (DriveChoices.looks
-- has their words; the thirteen others were removed 2026-12-16 and are on
-- the branch backup/hajwala-main-2026-12-16). In reference pixels scaled
-- as one piece (Theme.fit).
local Lighting = game:GetService("Lighting")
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
local Chrome = require(UI:WaitForChild("Chrome"))
local Sound = require(UI:WaitForChild("Sound"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local DriveDemo = require(script.Parent:WaitForChild("DriveDemo"))
local HudLab = require(script.Parent:WaitForChild("HudLab"))
local TopBar = require(script.Parent:WaitForChild("TopBar"))
local TouchControls = require(script.Parent:WaitForChild("TouchControls"))
local DriftStyle = require(script.Parent.DriftStyle)
local KitCar = require(script.Parent.KitCar)

local DriveMenu = {}

local D = DriveChoices

local gui: ScreenGui? = nil
local isOpen = false
-- Until when a car swap asked from the menu may keep the seat empty.
local swapUntil = 0
-- The next drawing is the menu opening (it arrives), not a redraw.
local fresh = false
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
	return D.looks[1]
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

-- A drive's picture (client DriveDemo).
local function demo(parent: Instance, name: string, size: Vector2, move: string, props: DriveDemo.Props?): (CanvasGroup, DriveDemo.Handle)
	return DriveDemo.new(parent, name, size, move, props)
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

local function iconAt(): number
	return D.icons.pick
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
	local disc = Make.frame(parent, "Tick", K.color, 0)
	disc.AnchorPoint = Vector2.new(1, 0)
	disc.Position = UDim2.new(1, -Theme.space.sm, 0, Theme.space.sm)
	disc.Size = UDim2.fromOffset(n, n)
	disc.ZIndex = 6
	Make.corner(disc, n / 2)
	tickMark(disc, math.floor(n * K.size), Theme.color.ink)
	return disc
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

-- The page's own buttons for the drive looked at: DRIVE takes it and shuts
-- the page (IN USE, and off, on the one the car has already), and TUNE for
-- the drive you tune. `show` sets both for a drive and says whether TUNE
-- is up.
type Acts = { go: Button.Button, tuned: Button.Button?, show: (looked: DriveChoices.Choice) -> boolean }

-- Concept J. No panel: three tall pictures side by side, leaning as the
-- UI's slanted blocks lean, a car driving each drive's move up it; each
-- drive's tier, name and line on its picture's foot. The one looked at is
-- bright, the outline glides to it, its words step up and DRIVE comes up
-- under them (IN USE on the one the car has, which is ticked); the drive
-- you tune has TUNE at its head. A tap looks, DRIVE takes it (as `moves`).
local function thirdsOf(root: Frame, T: typeof(D.thirds))
	local P = D.page
	-- (The ✕ stands clear of the leaning pictures' top corner, and in the
	-- same place for the straight ones: where Settings' is.)
	local stage, rect = page(root, true, T.size, math.tan(math.rad(math.abs(D.thirds.lean))) * T.size.Y / 2, T.down)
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
		local canvas, handle = demo(cut, c.id, Vector2.new(W, H), c.move, { up = true, play = false, lean = T.lean, along = T.along, clear = D.motions.clear })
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
			to(col.canvas, Theme.motion.fade, { GroupColor3 = if on then Color3.new(1, 1, 1) else D.motions.still })
			-- Only the one looked at drives: it pulls away, the others roll
			-- to a stand.
			col.handle.ease(on, if atOnce then 0 elseif on then D.motions.ease else D.motions.stand)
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

local LAYOUTS: { [string]: (Frame) -> () } = { thirds = thirds }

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
	player.CharacterAdded:Connect(function(character)
		task.spawn(watch, character)
	end)
	if player.Character then
		task.spawn(watch, player.Character)
	end
end

return DriveMenu
