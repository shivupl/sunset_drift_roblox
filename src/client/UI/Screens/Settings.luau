--!strict
-- The Sunset Hajwala Settings screen (2026-12-07), crafted 1:1 to match the
-- approved Sunset Settings concept:
--   * Top bar: rounded gold-rimmed slanted < BACK رجوع + wide slanted
--     DISPLAY / CONTROLS / AUDIO tabs + struck gold palm coin pill
--   * DISPLAY tab:
--       Left  (TIME OF DAY): full-height painted Riyadh Sunset & Night skyline
--             cards (Make.art.skySunset / skyNight) with large bold italic
--             SUNSET · الغروب / NIGHT · الليل labels, cream check badge, and
--             the compact live [ - ] 5:30 PM [ + ] manual clock stepper cleanly
--             seated in the TIME OF DAY header row (zero lost card height)
--       Right (DRIVING & DISPLAY): tall 40 px slanted rounded pills
--             (CAMERA, SPEEDOMETER, STEERING WHEEL), chunky sunset-orange
--             VISUAL EFFECTS toggles (TIRE SMOKE & FLAMES, SPEED LINES), and
--             the full AUDIO QUICK-BAR (ENGINE, UI, EXHAUST) filling the panel
--             with balanced vertical rhythm and zero empty dead space
--   * CONTROLS tab: Camera, Steering Wheel, Speedometer, Driver Arms, Clear UI
--   * AUDIO tab: full-width Engine, Exhaust & Wind, and UI sliders + Mute/Reset
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local SkyConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("SkyConfig"))

local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Sound = require(UI:WaitForChild("Sound"))
local Chrome = require(UI:WaitForChild("Chrome"))

local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local TopBar = require(Client:WaitForChild("TopBar"))
local Sky = require(Client:WaitForChild("Sky"))
local CameraViews = require(Client:WaitForChild("CameraViews"))
local SunsetSpeedos = require(Client:WaitForChild("HudLab"):WaitForChild("SunsetSpeedos"))
local SteeringWheels = require(Client:WaitForChild("SteeringWheels"))
local CockpitArms = require(Client:WaitForChild("CockpitArms"))
local ClearUi = require(Client:WaitForChild("ClearUi"))
local HudLab = require(Client:WaitForChild("HudLab"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))
local SettingsDeck = require(script.Parent:WaitForChild("SettingsDeck"))
local SettingsDeckBefore = require(script.Parent:WaitForChild("SettingsDeckBefore"))

local SettingsScreen = {}

local LOOK_ATTRIBUTE = "SettingsLook"

-- Which Settings is drawn (the LocalPlayer attribute SettingsLook): unset or
-- "one", the overhaul's one screen, and "cards", its four cards (the owner's
-- concepts 3 and 5 of 2026-12-09, being picked between: SettingsDeck);
-- "one_before" / "cards_before" the same two before their 1:1 match
-- (SettingsDeckBefore), for comparing;
-- "concept" the screen below, as it was until then; "borderless" that with
-- borderless panels; "classic" the menu's old board.
function SettingsScreen.look(): string
	local v = Players.LocalPlayer:GetAttribute(LOOK_ATTRIBUTE)
	if typeof(v) == "string" and (v == "classic" or v == "borderless" or v == "concept" or v == "cards" or v == "one_before" or v == "cards_before") then
		return v
	end
	return "one"
end

type Option = { id: string, label: string }
type ChoiceRowDef = {
	title: string,
	options: () -> { Option },
	current: () -> string,
	pick: (id: string) -> (),
}

local CAMERA_ROW: ChoiceRowDef = {
	title = "CAMERA",
	options = function()
		local out: { Option } = {}
		for _, v in CameraViews.list() do
			table.insert(out, { id = v.id, label = v.name })
		end
		return out
	end,
	current = function()
		return CameraViews.current().id
	end,
	pick = CameraViews.set,
}

local SPEEDO_ROW: ChoiceRowDef = {
	title = "SPEEDOMETER",
	options = function()
		local out: { Option } = {}
		for _, sp in SunsetSpeedos.list do
			table.insert(out, { id = sp.id, label = sp.name })
		end
		return out
	end,
	current = function()
		return SunsetSpeedos.current().id
	end,
	pick = SunsetSpeedos.set,
}

local WHEEL_ROW: ChoiceRowDef = {
	title = "STEERING WHEEL",
	options = function()
		local out: { Option } = {}
		for _, t in SteeringWheels.turns() do
			table.insert(out, { id = t.id, label = t.name })
		end
		return out
	end,
	current = function()
		return SteeringWheels.current().id
	end,
	pick = SteeringWheels.set,
}

local DESK_ROW: ChoiceRowDef = {
	title = "PC LAYOUT",
	options = function()
		local out: { Option } = {}
		for _, d in HudLab.desks() do
			table.insert(out, { id = d.id, label = d.name })
		end
		return out
	end,
	current = HudLab.currentDesk,
	pick = HudLab.setDesk,
}

local function getBoolPref(attr: string, defaultOn: boolean): boolean
	local v = Players.LocalPlayer:GetAttribute(attr)
	if type(v) == "boolean" then
		return v
	end
	return defaultOn
end

local function setBoolPref(attr: string, on: boolean)
	Players.LocalPlayer:SetAttribute(attr, on)
end

local function getNumPref(attr: string, defaultVal: number): number
	local v = Players.LocalPlayer:GetAttribute(attr)
	if type(v) == "number" then
		return math.clamp(v, 0, 1)
	end
	return defaultVal
end

local function setNumPref(attr: string, val: number)
	Players.LocalPlayer:SetAttribute(attr, math.clamp(val, 0, 1))
end

-- Deep warm charcoal-plum glass matching the concept's exact shading & lighting.
local function conceptPanel(parent: Instance, name: string, borderless: boolean): Frame
	local f = Make.frame(parent, name, Color3.new(1, 1, 1), 0.12)
	f.ClipsDescendants = true
	Make.corner(f, 14)
	Make.solid(f)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(43, 34, 52)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(32, 25, 42)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 19, 34)),
	})
	g.Parent = f
	-- Soft warm twilight bounce light from the top-left of each panel.
	local bounce = Make.image(f, "WarmBounce", Make.art.glow, Color3.fromRGB(232, 168, 108), 0.90)
	bounce.AnchorPoint = Vector2.new(0.5, 0.5)
	bounce.Position = UDim2.fromScale(0.28, 0.14)
	bounce.Size = UDim2.fromScale(1.1, 0.75)
	bounce.ZIndex = 0
	if not borderless then
		Make.stroke(f, Color3.fromRGB(214, 180, 132), 1.3, 0.26)
	end
	return f
end

-- A panel's rows, one under another, in a frame of their own: a list on the
-- panel itself stacks its WarmBounce too, and that pushed CONTROLS and AUDIO
-- down to the panel's foot (seen 2026-12-08).
local function rowsIn(panel: Frame, gap: number, pad: number, side: number): Frame
	local f = Make.frame(panel, "Rows")
	f.Size = UDim2.fromScale(1, 1)
	Make.pad(f, pad, side, pad, side)
	Make.list(f, true, gap)
	return f
end

-- Bold italic cream section title (TIME OF DAY, DRIVING & DISPLAY).
local function panelTitle(parent: Instance, text: string, size: number): TextLabel
	local t = Make.text(parent, "Title_" .. text, text, Theme.type.title, Theme.color.text)
	t.Size = UDim2.new(1, 0, 0, size + 4)
	t.TextSize = size
	t.TextTruncate = Enum.TextTruncate.None
	return t
end

-- Slanted pill with crisp subtle corners (1:1 with concept pills, never puffy).
type RoundPill = {
	root: TextButton,
	fill: ImageLabel,
	edge: ImageLabel,
	label: TextLabel,
	scale: UIScale,
}
local function makeRoundPill(parent: Instance, name: string, text: string, height: number, textSize: number): RoundPill
	local b = Instance.new("TextButton")
	b.Name = name
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	Make.solid(b)

	-- Tighter slice scale gives crisp subtle rounded corners matching the concept.
	local slice = math.min(height / Make.art.panelHeight, 0.028)
	local fill = Make.image(b, "Fill", Make.art.round, Color3.fromRGB(50, 42, 64), 0.10)
	fill.ScaleType = Enum.ScaleType.Slice
	fill.SliceCenter = Make.art.roundSlice
	fill.SliceScale = slice
	fill.Size = UDim2.fromScale(1, 1)
	fill.ZIndex = 1

	local edge = Make.image(b, "Edge", Make.art.roundEdge, Color3.fromRGB(186, 172, 202), 0.62)
	edge.ScaleType = Enum.ScaleType.Slice
	edge.SliceCenter = Make.art.roundSlice
	edge.SliceScale = slice
	edge.Size = UDim2.fromScale(1, 1)
	edge.ZIndex = 2

	local lbl = Make.text(b, "Label", text, Theme.type.label, Theme.color.text)
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.TextXAlignment = Enum.TextXAlignment.Center
	lbl.TextSize = textSize
	lbl.TextScaled = true
	lbl.ZIndex = 3
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = textSize
	cap.MinTextSize = 8
	cap.Parent = lbl

	local sc = Make.scale(b)
	b.Parent = parent
	return { root = b, fill = fill, edge = edge, label = lbl, scale = sc }
end

-- Rounded gold-rimmed slanted < BACK رجوع button matching the concept top-left.
local function makeBackPill(parent: Instance, height: number, onBack: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = "Back"
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(math.floor(height * 3.15), height)
	Make.solid(b)

	local fill = Make.image(b, "Fill", Make.art.round, Color3.fromRGB(36, 28, 46), 0.12)
	fill.ScaleType = Enum.ScaleType.Slice
	fill.SliceCenter = Make.art.roundSlice
	fill.SliceScale = height / Make.art.panelHeight
	fill.Size = UDim2.fromScale(1, 1)
	fill.ZIndex = 1

	local edge = Make.image(b, "Edge", Make.art.roundEdge, Color3.fromRGB(218, 184, 134), 0.22)
	edge.ScaleType = Enum.ScaleType.Slice
	edge.SliceCenter = Make.art.roundSlice
	edge.SliceScale = height / Make.art.panelHeight
	edge.Size = UDim2.fromScale(1, 1)
	edge.ZIndex = 2

	local row = Make.frame(b, "Row")
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, height)
	row.ZIndex = 3
	Make.list(row, false, 6)

	local chev = Make.text(row, "Chev", "‹", Theme.type.title, Theme.color.text)
	chev.LayoutOrder = 1
	chev.AutomaticSize = Enum.AutomaticSize.X
	chev.Size = UDim2.fromScale(0, 1)
	chev.TextSize = math.floor(height * 0.62)
	chev.ZIndex = 3

	local word = Make.text(row, "Word", "BACK", Theme.type.title, Theme.color.text)
	word.LayoutOrder = 2
	word.AutomaticSize = Enum.AutomaticSize.X
	word.Size = UDim2.fromScale(0, 1)
	word.TextSize = math.floor(height * 0.44)
	word.TextTruncate = Enum.TextTruncate.None
	word.ZIndex = 3

	local ar = Make.text(row, "Arabic", "رجوع", Theme.type.title, Color3.fromRGB(238, 226, 212))
	ar.LayoutOrder = 3
	ar.AutomaticSize = Enum.AutomaticSize.X
	ar.Size = UDim2.fromScale(0, 1)
	ar.TextSize = math.floor(height * 0.42)
	ar.TextTruncate = Enum.TextTruncate.None
	ar.ZIndex = 3

	local sc = Make.scale(b)
	Hover.watch(b, function(over: boolean)
		fill.ImageColor3 = if over then Color3.fromRGB(68, 56, 84) else Color3.fromRGB(48, 39, 60)
		edge.ImageTransparency = if over then 0.05 else 0.28
	end)
	b.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(sc, true)
		end
	end)
	b.InputEnded:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(sc, false)
		end
	end)
	b.Activated:Connect(function()
		Sound.play("back")
		onBack()
	end)
	b.Parent = parent
	return b
end

-- Chamfered painted Riyadh Sunset or Night skyline card (1:1 with concept:
-- native 540x256 chamfered bottom-right silhouette, matching glowing rim PNG,
-- warm ambient halo, crisp bold italic SUNSET · الغروب / NIGHT · الليل).
local function makeSkyCard(
	parent: Instance,
	id: string,
	label: string,
	arabic: string,
	touch: boolean,
	onPick: () -> (),
	painters: { () -> () }
): Frame
	local wrap = Make.frame(parent, "SkyWrap_" .. id)

	-- Soft warm golden glow radiating onto the dark panel behind the active card.
	local halo = Make.image(wrap, "ActiveHalo", Make.art.glow, if id == "night" then Color3.fromRGB(134, 174, 255) else Color3.fromRGB(255, 196, 118), 0.72)
	halo.AnchorPoint = Vector2.new(0.5, 0.5)
	halo.Position = UDim2.fromScale(0.5, 0.5)
	halo.Size = UDim2.new(1, 24, 1, 22)
	halo.ZIndex = 0

	local b = Instance.new("TextButton")
	b.Name = "Sky_" .. id
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Size = UDim2.fromScale(1, 1)
	b.ZIndex = 2
	Make.solid(b)

	local sc = Make.scale(b)

	-- Pre-masked chamfered Riyadh artwork (native 540x256 ~2.11:1 ratio).
	local art = Make.image(b, "Art", if id == "night" then Make.art.skyNight else Make.art.skySunset)
	art.Size = UDim2.fromScale(1, 1)
	art.ScaleType = Enum.ScaleType.Stretch
	art.ZIndex = 1

	-- Exact chamfered glowing/subtle rim tracing all 4 edges + bottom-right cut.
	local rim = Make.image(b, "Rim", Make.art.skyRimOff, Color3.fromRGB(132, 146, 194), 0.45)
	rim.Size = UDim2.fromScale(1, 1)
	rim.ScaleType = Enum.ScaleType.Stretch
	rim.ZIndex = 3
	local rimGrad = Instance.new("UIGradient")
	rimGrad.Rotation = 35
	rimGrad.Color = ColorSequence.new(Color3.fromRGB(255, 250, 236), Color3.fromRGB(238, 198, 136))
	rimGrad.Parent = rim

	-- Large bold italic SUNSET · الغروب / NIGHT · الليل label bottom-left.
	local row = Make.frame(b, "LabelRow")
	row.AnchorPoint = Vector2.new(0, 1)
	row.Position = UDim2.new(0, 13, 1, -8)
	row.AutomaticSize = Enum.AutomaticSize.X
	row.Size = UDim2.fromOffset(0, if touch then 24 else 28)
	row.ZIndex = 4
	Make.list(row, false, 6)

	local labelSz = if touch then 17 else 21
	local nameLbl = Make.text(row, "Name", `{string.upper(label)} ·`, Theme.type.title, Theme.color.text)
	nameLbl.LayoutOrder = 1
	nameLbl.AutomaticSize = Enum.AutomaticSize.X
	nameLbl.Size = UDim2.fromScale(0, 1)
	nameLbl.TextSize = labelSz
	nameLbl.TextTruncate = Enum.TextTruncate.None
	nameLbl.ZIndex = 4
	local ns = Make.stroke(nameLbl, Color3.fromRGB(14, 10, 18), 1.4, 0.45)
	ns.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual

	local arLbl = Make.text(row, "Arabic", arabic, Theme.type.title, Theme.color.text)
	arLbl.LayoutOrder = 2
	arLbl.AutomaticSize = Enum.AutomaticSize.X
	arLbl.Size = UDim2.fromScale(0, 1)
	arLbl.TextSize = labelSz - 1
	arLbl.TextTruncate = Enum.TextTruncate.None
	arLbl.ZIndex = 4
	local as = Make.stroke(arLbl, Color3.fromRGB(14, 10, 18), 1.4, 0.45)
	as.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual

	-- Crisp circular cream check badge top-right when selected.
	local checkSz = if touch then 22 else 26
	local checkShadow = Make.frame(b, "CheckShadow", Color3.fromRGB(16, 10, 12), 0.65)
	checkShadow.AnchorPoint = Vector2.new(1, 0)
	checkShadow.Position = UDim2.new(1, -10, 0, 12)
	checkShadow.Size = UDim2.fromOffset(checkSz, checkSz)
	checkShadow.ZIndex = 4
	Make.corner(checkShadow, checkSz)

	local check = Make.frame(b, "Check", Theme.color.text, 0)
	check.AnchorPoint = Vector2.new(1, 0)
	check.Position = UDim2.new(1, -11, 0, 10)
	check.Size = UDim2.fromOffset(checkSz, checkSz)
	check.ZIndex = 5
	Make.corner(check, checkSz)
	local mark = Make.text(check, "Mark", "✓", Theme.type.title, Theme.color.ink)
	mark.Size = UDim2.fromScale(1, 1)
	mark.TextXAlignment = Enum.TextXAlignment.Center
	mark.TextSize = if touch then 14 else 16
	mark.ZIndex = 5

	local over = false
	Hover.watch(b, function(o: boolean)
		over = o
		if not (not Sky.isCustom() and Sky.current() == id) then
			rim.ImageTransparency = if over then 0.15 else 0.45
		end
	end)
	b.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(sc, true)
		end
	end)
	b.InputEnded:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(sc, false)
		end
	end)
	b.Activated:Connect(function()
		Sound.play("select")
		onPick()
	end)

	b.Parent = wrap
	table.insert(painters, function()
		local on = not Sky.isCustom() and Sky.current() == id
		halo.Visible = on
		check.Visible = on
		checkShadow.Visible = on
		rim.Image = if on then Make.art.skyRimOn else Make.art.skyRimOff
		rimGrad.Enabled = on
		rim.ImageColor3 = if on then Color3.new(1, 1, 1) else Color3.fromRGB(132, 146, 194)
		rim.ImageTransparency = if on then 0 else (if over then 0.15 else 0.45)
		art.ImageColor3 = if on then Color3.new(1, 1, 1) else Color3.fromRGB(224, 222, 236)
	end)
	return wrap
end

-- Sleek warm-tinted [ - ] 5:30 PM [ + ] stepper seated in the TIME OF DAY header.
local function makeHeaderStepper(
	parent: Instance,
	height: number,
	onStep: (delta: number) -> (),
	painters: { () -> () }
): Frame
	local box = Make.frame(parent, "ManualTime", Color3.fromRGB(32, 25, 42), 0.14)
	box.AutomaticSize = Enum.AutomaticSize.X
	box.Size = UDim2.fromOffset(0, height)
	Make.corner(box, 8)
	Make.solid(box)
	local stroke = Make.stroke(box, Color3.fromRGB(214, 180, 132), 1.1, 0.48)
	Make.pad(box, 2, 3, 2, 3)
	Make.list(box, false, 7)

	local function btn(name: string, sym: string, delta: number, order: number)
		local b = Instance.new("TextButton")
		b.Name = name
		b.LayoutOrder = order
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.BackgroundColor3 = Color3.fromRGB(52, 42, 66)
		b.BackgroundTransparency = 0.08
		b.Size = UDim2.fromOffset(height - 4, height - 4)
		b.Text = sym
		b.FontFace = Theme.type.button.font
		b.TextSize = 15
		b.TextColor3 = Theme.color.text
		Make.corner(b, 6)
		local sc = Make.scale(b)
		Hover.watch(b, function(over: boolean)
			b.BackgroundColor3 = if over then Theme.color.accent else Color3.fromRGB(52, 42, 66)
			b.TextColor3 = if over then Theme.color.accentInk else Theme.color.text
		end)
		b.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				Motion.press(sc, true)
			end
		end)
		b.InputEnded:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				Motion.press(sc, false)
			end
		end)
		b.Activated:Connect(function()
			Sound.play("tick")
			onStep(delta)
		end)
		b.Parent = box
	end

	btn("Minus", "−", -0.5, 1)

	local clockLbl = Make.text(box, "Clock", Sky.formatClock(), Theme.type.label, Theme.color.text)
	clockLbl.LayoutOrder = 2
	clockLbl.AutomaticSize = Enum.AutomaticSize.X
	clockLbl.Size = UDim2.fromOffset(0, height - 4)
	clockLbl.TextSize = 12
	clockLbl.TextTruncate = Enum.TextTruncate.None

	btn("Plus", "+", 0.5, 3)

	table.insert(painters, function()
		local custom = Sky.isCustom()
		clockLbl.Text = Sky.formatClock()
		clockLbl.TextColor3 = if custom then Theme.color.accent else Theme.color.text
		stroke.Color = if custom then Theme.color.gold else Color3.fromRGB(214, 180, 132)
		stroke.Transparency = if custom then 0.08 else 0.48
	end)
	return box
end

-- Tall slanted rounded choice row matching the concept's CAMERA / SPEEDOMETER / STEERING WHEEL.
local function makeChoiceRow(
	parent: Instance,
	row: ChoiceRowDef,
	rowH: number,
	labelW: number,
	onChanged: () -> (),
	painters: { () -> () }
): Frame
	local holder = Make.frame(parent, "Row_" .. row.title)
	holder.Size = UDim2.new(1, 0, 0, rowH)

	local title = Make.text(holder, "Label", row.title, Theme.type.label, Color3.fromRGB(238, 226, 218))
	title.Size = UDim2.fromOffset(labelW, rowH)
	title.TextSize = 12
	title.TextTruncate = Enum.TextTruncate.None

	local bar = Make.frame(holder, "Choices")
	bar.Position = UDim2.fromOffset(labelW + 8, 0)
	bar.Size = UDim2.new(1, -(labelW + 8), 0, rowH)

	local opts = row.options()
	local count = math.max(#opts, 1)
	local gap = 4

	local pillFont = if count > 4 then 10 else 13
	for i, opt in opts do
		local pill = makeRoundPill(bar, "Opt_" .. opt.id, string.upper(opt.label), rowH, pillFont)
		pill.root.Position = UDim2.new((i - 1) / count, if i > 1 then 1 else 0, 0, 0)
		pill.root.Size = UDim2.new(1 / count, -(if count > 1 then gap else 0), 1, 0)

		local over = false
		local function paintOne()
			local on = row.current() == opt.id
			pill.fill.ImageColor3 = if on then Theme.color.text elseif over then Color3.fromRGB(66, 56, 82) else Color3.fromRGB(48, 40, 62)
			pill.fill.ImageTransparency = if on then 0 else 0.10
			pill.edge.ImageColor3 = if on then Theme.color.text else Color3.fromRGB(154, 140, 174)
			pill.edge.ImageTransparency = if on then 0 else (if over then 0.55 else 0.88)
			pill.label.TextColor3 = if on then Theme.color.ink else Color3.fromRGB(238, 228, 222)
		end

		Hover.watch(pill.root, function(o: boolean)
			over = o
			paintOne()
		end)
		pill.root.InputBegan:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				Motion.press(pill.scale, true)
			end
		end)
		pill.root.InputEnded:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				Motion.press(pill.scale, false)
			end
		end)
		pill.root.Activated:Connect(function()
			if row.current() ~= opt.id then
				Sound.play("select")
				row.pick(opt.id)
				onChanged()
			end
		end)
		table.insert(painters, paintOne)
	end

	return holder
end

-- Chunky inline sunset-orange toggle pill ON THE LEFT + bold italic label (1:1 concept).
local function makeInlineToggle(
	parent: Instance,
	label: string,
	get: () -> boolean,
	set: (boolean) -> (),
	onChanged: () -> (),
	painters: { () -> () }
): TextButton
	local b = Instance.new("TextButton")
	b.Name = "Toggle_" .. label
	b.AutoButtonColor = false
	b.Text = ""
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.AutomaticSize = Enum.AutomaticSize.X
	Make.solid(b)
	local sc = Make.scale(b)

	local track = Make.frame(b, "Track", Color3.fromRGB(70, 58, 90), 0)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, 0, 0.5, 0)
	track.Size = UDim2.fromOffset(44, 24)
	Make.corner(track, 24)

	local knob = Make.frame(track, "Knob", Theme.color.text, 0)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 3, 0.5, 0)
	knob.Size = UDim2.fromOffset(18, 18)
	Make.corner(knob, 18)

	local txt = Make.text(b, "Label", label, Theme.type.label, Theme.color.text)
	txt.Position = UDim2.fromOffset(50, 0)
	txt.AutomaticSize = Enum.AutomaticSize.X
	txt.Size = UDim2.fromScale(0, 1)
	txt.TextSize = 11
	txt.TextTruncate = Enum.TextTruncate.None

	local function paintOne()
		local on = get()
		track.BackgroundColor3 = if on then Color3.fromRGB(240, 114, 43) else Color3.fromRGB(70, 58, 90)
		Motion.play(knob, Theme.motion.panel, {
			Position = if on then UDim2.new(1, -21, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
		})
	end

	b.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(sc, true)
		end
	end)
	b.InputEnded:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
			Motion.press(sc, false)
		end
	end)
	b.Activated:Connect(function()
		Sound.play("select")
		set(not get())
		onChanged()
	end)
	b.Parent = parent
	table.insert(painters, paintOne)
	return b
end

-- Interactive horizontal audio slider matching the concept's glowing amber bar + cream thumb.
local function makeAudioSlider(
	parent: Instance,
	label: string,
	attr: string,
	defaultVal: number,
	showPct: boolean,
	onChanged: () -> (),
	painters: { () -> () },
	cleanup: { RBXScriptConnection }
): Frame
	local holder = Make.frame(parent, "Slider_" .. label)

	local lbl = Make.text(holder, "Label", label, Theme.type.label, Color3.fromRGB(240, 230, 222))
	lbl.Position = UDim2.fromOffset(0, 0)
	lbl.Size = UDim2.new(if showPct then 0.7 else 1, 0, 0, 16)
	lbl.TextSize = if showPct then 13 else 11
	lbl.TextTruncate = Enum.TextTruncate.None

	local pctLbl: TextLabel? = nil
	if showPct then
		local p = Make.text(holder, "Pct", "100%", Theme.type.label, Theme.color.gold)
		p.AnchorPoint = Vector2.new(1, 0)
		p.Position = UDim2.fromScale(1, 0)
		p.Size = UDim2.new(0.3, 0, 0, 16)
		p.TextXAlignment = Enum.TextXAlignment.Right
		p.TextSize = 13
		pctLbl = p
	end

	local hit = Instance.new("TextButton")
	hit.Name = "TrackHit"
	hit.AutoButtonColor = false
	hit.Text = ""
	hit.BackgroundTransparency = 1
	hit.BorderSizePixel = 0
	hit.AnchorPoint = Vector2.new(0, 1)
	hit.Position = UDim2.fromScale(0, 1)
	hit.Size = UDim2.new(1, 0, 0, 24)
	hit.Parent = holder

	local rail = Make.frame(hit, "Rail", Color3.fromRGB(46, 38, 60), 0.05)
	rail.AnchorPoint = Vector2.new(0, 0.5)
	rail.Position = UDim2.fromScale(0, 0.5)
	rail.Size = UDim2.new(1, 0, 0, 6)
	Make.corner(rail, 6)

	local fill = Make.frame(rail, "Fill", Color3.new(1, 1, 1), 0)
	fill.Size = UDim2.fromScale(defaultVal, 1)
	Make.corner(fill, 6)
	local fg = Instance.new("UIGradient")
	fg.Color = ColorSequence.new(Color3.fromRGB(232, 146, 86), Color3.fromRGB(248, 220, 174))
	fg.Parent = fill

	local thumb = Make.frame(hit, "Thumb", Theme.color.text, 0)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Position = UDim2.fromScale(defaultVal, 0.5)
	thumb.Size = UDim2.fromOffset(15, 15)
	thumb.ZIndex = 3
	Make.corner(thumb, 15)
	Make.stroke(thumb, Color3.fromRGB(42, 32, 52), 1.5, 0.2)

	local function paintOne()
		local v = getNumPref(attr, defaultVal)
		fill.Size = UDim2.fromScale(v, 1)
		thumb.Position = UDim2.fromScale(v, 0.5)
		if pctLbl then
			pctLbl.Text = `{math.floor(v * 100 + 0.5)}%`
		end
	end

	local dragging = false
	local function setFromX(x: number)
		local absW = rail.AbsoluteSize.X
		if absW <= 1 then
			return
		end
		local frac = math.clamp((x - rail.AbsolutePosition.X) / absW, 0, 1)
		local snapped = math.floor(frac * 20 + 0.5) / 20
		if math.abs(snapped - getNumPref(attr, defaultVal)) > 1e-3 then
			setNumPref(attr, snapped)
			onChanged()
		end
	end

	hit.InputBegan:Connect(function(io: InputObject)
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(io.Position.X)
		end
	end)
	table.insert(cleanup, UserInputService.InputChanged:Connect(function(io: InputObject)
		if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch) then
			setFromX(io.Position.X)
		end
	end))
	table.insert(cleanup, UserInputService.InputEnded:Connect(function(io: InputObject)
		if dragging and (io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch) then
			dragging = false
			Sound.play("tick")
		end
	end))

	table.insert(painters, paintOne)
	return holder
end

local function build(gui: ScreenGui, ctx: Types.Ctx): Types.View
	local touch = ctx.touch
	local s, room = Theme.fit(touch, ctx.screen)
	local look = SettingsScreen.look()
	if look == "one" or look == "cards" then
		return SettingsDeck.build(gui, ctx, look)
	end
	if look == "one_before" or look == "cards_before" then
		return SettingsDeckBefore.build(gui, ctx, look)
	end
	local borderless = look == "borderless"

	local root = Make.frame(gui, "SunsetSettings")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- Top bar 1:1 with concept: < BACK رجوع + wide slanted DISPLAY / CONTROLS / AUDIO + coin pill.
	local rowH = Chrome.rowHeight(touch)
	local tabH = if touch then 36 else 42
	local onRow = Chrome.rowMiddle(gui, s)
	local rowLeft = TopBar.rowLeft()
	local margin = if touch then 14 else 24
	local middle = margin + math.floor(rowH / 2)
	local bodyY = if touch then 6 else 14
	if onRow then
		middle = onRow
	else
		bodyY = margin + rowH + 8
	end
	local titleX = if onRow and rowLeft then math.max((rowLeft - gui.AbsolutePosition.X) / s, margin) else margin

	local top = Make.frame(root, "Top")
	top.Size = UDim2.fromOffset(room.X, 0)

	local back = makeBackPill(top, tabH, function()
		if not ctx.busy() then
			ctx.act.leave()
		end
	end)
	back.AnchorPoint = Vector2.new(0, 0.5)
	back.Position = UDim2.fromOffset(titleX, middle)

	local cash = Chrome.cash(top, touch, false, room.X, middle)

	-- Center-aligned slanted top tabs cleanly fitted between < BACK and cash pill.
	local tabsLeft = titleX + back.Size.X.Offset + (if touch then 10 else 18)
	local tabsRight = room.X - (if touch then 178 else 224)
	local tabGap = if touch then 6 else 10
	local tabW = math.clamp(math.floor((tabsRight - tabsLeft - 2 * tabGap) / 3), 82, if touch then 112 else 148)
	local totalTabsW = 3 * tabW + 2 * tabGap
	local tabsX = tabsLeft + math.max(0, math.floor((tabsRight - tabsLeft - totalTabsW) / 2))

	local tabBar = Make.frame(top, "Tabs")
	tabBar.AnchorPoint = Vector2.new(0, 0.5)
	tabBar.Position = UDim2.fromOffset(tabsX, middle)
	tabBar.AutomaticSize = Enum.AutomaticSize.X
	tabBar.Size = UDim2.fromOffset(0, tabH)
	Make.list(tabBar, false, tabGap)

	local activeTab = "display"
	local tabPills: { { id: string, pill: RoundPill } } = {}
	local tabPages: { [string]: Frame } = {}

	local function setTab(id: string)
		activeTab = id
		for pid, pageFrame in tabPages do
			pageFrame.Visible = pid == id
		end
		for _, tp in tabPills do
			local on = tp.id == id
			tp.pill.fill.ImageColor3 = if on then Theme.color.text else Color3.fromRGB(48, 39, 60)
			tp.pill.fill.ImageTransparency = if on then 0 else 0.24
			tp.pill.edge.ImageColor3 = if on then Theme.color.text else Color3.fromRGB(196, 184, 210)
			tp.pill.edge.ImageTransparency = if on then 0 else 0.42
			tp.pill.label.TextColor3 = if on then Theme.color.ink else Theme.color.text
		end
	end

	local tabDefs = {
		{ id = "display", label = "DISPLAY" },
		{ id = "controls", label = "CONTROLS" },
		{ id = "audio", label = "AUDIO" },
	}
	for i, td in tabDefs do
		local tp = makeRoundPill(tabBar, "Tab_" .. td.id, td.label, tabH, if touch then 13 else 15)
		tp.root.LayoutOrder = i
		tp.root.Size = UDim2.fromOffset(tabW, tabH)
		tp.root.Activated:Connect(function()
			Sound.play("select")
			setTab(td.id)
		end)
		table.insert(tabPills, { id = td.id, pill = tp })
	end

	local painters: { () -> () } = {}
	local cleanup: { RBXScriptConnection } = {}
	local function paintAll()
		for _, p in painters do
			p()
		end
	end

	local sunsetOpt = SkyConfig.find("sunset") or SkyConfig.options[1]
	local nightOpt = SkyConfig.find("night") or SkyConfig.options[#SkyConfig.options]

	local contentY = bodyY
	local contentH = math.max(room.Y - contentY - margin, 250)
	-- Lock the two-panel container to the concept's ~2.04:1 aspect ratio so
	-- ultrawide phones never stretch the sky cards or right-panel rows flat.
	local contentW = math.min(room.X - 2 * margin, math.floor(contentH * 2.06), 1020)
	local contentX = math.floor((room.X - contentW) / 2)

	local body = Make.frame(root, "Body")
	body.Position = UDim2.fromOffset(contentX, contentY)
	body.Size = UDim2.fromOffset(contentW, contentH)

	local colGap = if touch then 14 else 20
	local pad = if touch then 14 else 18

	----------------------------------------------------------------
	-- TAB 1: DISPLAY (1:1 Concept Two-Panel Hero, exact card proportions)
	----------------------------------------------------------------
	local displayPage = Make.frame(body, "Page_display")
	displayPage.Size = UDim2.fromScale(1, 1)
	tabPages.display = displayPage

	local leftW = math.floor(contentW * 0.46)
	local rightW = contentW - leftW - colGap

	-- Left Panel: TIME OF DAY + header-inline [ - ] 5:30 PM [ + ] + exact 2.11:1 chamfered cards.
	local leftPanel = conceptPanel(displayPage, "TimePanel", borderless)
	leftPanel.Size = UDim2.fromOffset(leftW, contentH)
	Make.pad(leftPanel, pad, pad, pad, pad)

	local headerH = if touch then 26 else 30
	local timeHeader = Make.frame(leftPanel, "TimeHeader")
	timeHeader.Size = UDim2.new(1, 0, 0, headerH)

	local timeTitle = panelTitle(timeHeader, "TIME OF DAY", if touch then 17 else 21)
	timeTitle.Size = UDim2.new(0.48, 0, 1, 0)

	local stepper = makeHeaderStepper(timeHeader, headerH, function(delta: number)
		Sky.stepClock(delta)
		paintAll()
	end, painters)
	stepper.AnchorPoint = Vector2.new(1, 0.5)
	stepper.Position = UDim2.fromScale(1, 0.5)

	local innerH = contentH - 2 * pad
	local cardsTop = headerH + (if touch then 8 else 11)
	local cardGap = if touch then 8 else 11
	local cardsH = math.max(innerH - cardsTop, 160)
	local cardH = math.floor((cardsH - cardGap) / 2)

	local sunCard = makeSkyCard(leftPanel, sunsetOpt.id, sunsetOpt.label, "الغروب", touch, function()
		Sky.set(sunsetOpt.id)
		paintAll()
	end, painters)
	sunCard.Position = UDim2.fromOffset(0, cardsTop)
	sunCard.Size = UDim2.new(1, 0, 0, cardH)

	local nightCard = makeSkyCard(leftPanel, nightOpt.id, nightOpt.label, "الليل", touch, function()
		Sky.set(nightOpt.id)
		paintAll()
	end, painters)
	nightCard.Position = UDim2.fromOffset(0, cardsTop + cardH + cardGap)
	nightCard.Size = UDim2.new(1, 0, 0, cardH)

	-- Right Panel: DRIVING & DISPLAY (SPEEDOMETER, STEERING WHEEL, VISUAL EFFECTS, AUDIO QUICK-BAR).
	local rightPanel = conceptPanel(displayPage, "DrivePanel", borderless)
	rightPanel.Position = UDim2.fromOffset(leftW + colGap, 0)
	rightPanel.Size = UDim2.fromOffset(rightW, contentH)
	Make.pad(rightPanel, pad, pad, pad, pad)

	local driveTitle = panelTitle(rightPanel, "DRIVING & DISPLAY", if touch then 17 else 21)
	driveTitle.Position = UDim2.fromOffset(0, 0)

	local quickH = if touch then 54 else 60
	local audioBlockH = quickH + 22
	local fxBlockH = if touch then 48 else 54
	local topChoicesY = if touch then 36 else 42
	local choiceH = if touch then 36 else 42
	local rowGap = if touch then 14 else 18
	local labelW = if touch then 94 else 118

	local y = topChoicesY
	local spdRow = makeChoiceRow(rightPanel, SPEEDO_ROW, choiceH, labelW, paintAll, painters)
	spdRow.Position = UDim2.fromOffset(0, y)
	y += choiceH + rowGap

	local whlRow = makeChoiceRow(rightPanel, WHEEL_ROW, choiceH, labelW, paintAll, painters)
	whlRow.Position = UDim2.fromOffset(0, y)

	-- VISUAL EFFECTS balanced evenly between STEERING WHEEL and the AUDIO divider.
	local divY = innerH - quickH - 26
	local fxY = math.floor((y + choiceH + divY - fxBlockH) / 2)
	local fxHead = Make.text(rightPanel, "FxHead", "VISUAL EFFECTS", Theme.type.label, Theme.color.text)
	fxHead.Position = UDim2.fromOffset(0, fxY)
	fxHead.Size = UDim2.new(1, 0, 0, 17)
	fxHead.TextSize = if touch then 12 else 14

	local fxRow = Make.frame(rightPanel, "FxRow")
	fxRow.Position = UDim2.fromOffset(0, fxY + 21)
	fxRow.Size = UDim2.new(1, 0, 0, 26)
	Make.list(fxRow, false, if touch then 14 else 22)

	local fxSmoke = makeInlineToggle(fxRow, "TIRE SMOKE & FLAMES", function()
		return getBoolPref("FxSmoke", true)
	end, function(on: boolean)
		setBoolPref("FxSmoke", on)
	end, paintAll, painters)
	fxSmoke.LayoutOrder = 1
	fxSmoke.Size = UDim2.fromOffset(0, 26)

	local fxLines = makeInlineToggle(fxRow, "SPEED LINES", function()
		return getBoolPref("FxSpeedLines", true)
	end, function(on: boolean)
		setBoolPref("FxSpeedLines", on)
	end, paintAll, painters)
	fxLines.LayoutOrder = 2
	fxLines.Size = UDim2.fromOffset(0, 26)

	local _ = audioBlockH
	local _ = fxBlockH

	-- Subtle hairline divider between VISUAL EFFECTS and AUDIO QUICK-BAR (matches concept).
	local fxDiv = Make.frame(rightPanel, "FxDivider", Color3.fromRGB(142, 124, 164), 0.62)
	fxDiv.AnchorPoint = Vector2.new(0, 1)
	fxDiv.Position = UDim2.new(0, 0, 1, -(quickH + 26))
	fxDiv.Size = UDim2.new(1, 0, 0, 1)

	-- AUDIO QUICK-BAR anchored flush to the foot of the right panel.
	local audioHead = Make.text(rightPanel, "AudioHead", "AUDIO QUICK-BAR", Theme.type.label, Theme.color.text)
	audioHead.AnchorPoint = Vector2.new(0, 1)
	audioHead.Position = UDim2.new(0, 0, 1, -(quickH + 5))
	audioHead.Size = UDim2.new(1, 0, 0, 17)
	audioHead.TextSize = if touch then 13 else 14

	local audioTray = Make.frame(rightPanel, "AudioTray", Color3.fromRGB(38, 31, 50), 0.22)
	audioTray.AnchorPoint = Vector2.new(0, 1)
	audioTray.Position = UDim2.fromScale(0, 1)
	audioTray.Size = UDim2.new(1, 0, 0, quickH)
	Make.corner(audioTray, 11)
	if not borderless then
		Make.stroke(audioTray, Color3.fromRGB(156, 140, 174), 1.1, 0.52)
	end
	Make.pad(audioTray, 8, 14, 7, 14)

	local s1 = makeAudioSlider(audioTray, "ENGINE", "AudioEngine", 0.85, false, paintAll, painters, cleanup)
	s1.Size = UDim2.new(1 / 3, -12, 1, 0)
	local s2 = makeAudioSlider(audioTray, "UI", "AudioUi", 0.85, false, paintAll, painters, cleanup)
	s2.Position = UDim2.new(1 / 3, 6, 0, 0)
	s2.Size = UDim2.new(1 / 3, -12, 1, 0)
	local s3 = makeAudioSlider(audioTray, "EXHAUST", "AudioSfx", 0.85, false, paintAll, painters, cleanup)
	s3.Position = UDim2.new(2 / 3, 12, 0, 0)
	s3.Size = UDim2.new(1 / 3, -12, 1, 0)

	----------------------------------------------------------------
	-- TAB 2: CONTROLS
	----------------------------------------------------------------
	local controlsPage = Make.frame(body, "Page_controls")
	controlsPage.Size = UDim2.fromScale(1, 1)
	controlsPage.Visible = false
	tabPages.controls = controlsPage

	local halfW = math.floor((contentW - colGap) / 2)
	local ctrlLeft = conceptPanel(controlsPage, "CtrlLeft", borderless)
	ctrlLeft.Size = UDim2.fromOffset(halfW, contentH)
	local ctrlLeftRows = rowsIn(ctrlLeft, if touch then 14 else 18, pad, pad)
	panelTitle(ctrlLeftRows, "CAMERA & STEERING", if touch then 18 else 22).LayoutOrder = 1
	local cCam = makeChoiceRow(ctrlLeftRows, CAMERA_ROW, if touch then 38 else 42, if touch then 96 else 118, paintAll, painters)
	cCam.LayoutOrder = 2
	local cWhl = makeChoiceRow(ctrlLeftRows, WHEEL_ROW, if touch then 38 else 42, if touch then 96 else 118, paintAll, painters)
	cWhl.LayoutOrder = 3
	if not touch then
		local cDesk = makeChoiceRow(ctrlLeftRows, DESK_ROW, 42, 118, paintAll, painters)
		cDesk.LayoutOrder = 4
	end

	local ctrlRight = conceptPanel(controlsPage, "CtrlRight", borderless)
	ctrlRight.Position = UDim2.fromOffset(halfW + colGap, 0)
	ctrlRight.Size = UDim2.fromOffset(contentW - halfW - colGap, contentH)
	local ctrlRightRows = rowsIn(ctrlRight, if touch then 14 else 18, pad, pad)
	panelTitle(ctrlRightRows, "COCKPIT & HUD", if touch then 18 else 22).LayoutOrder = 1
	local cSpd = makeChoiceRow(ctrlRightRows, SPEEDO_ROW, if touch then 38 else 42, if touch then 96 else 118, paintAll, painters)
	cSpd.LayoutOrder = 2
	local cArms = makeInlineToggle(ctrlRightRows, "FIRST-PERSON DRIVER ARMS", CockpitArms.on, CockpitArms.set, paintAll, painters)
	cArms.LayoutOrder = 3
	cArms.Size = UDim2.fromOffset(0, 28)
	local cClear = makeInlineToggle(ctrlRightRows, "CLEAR UI (HIDE HUD)", ClearUi.on, ClearUi.set, paintAll, painters)
	cClear.LayoutOrder = 4
	cClear.Size = UDim2.fromOffset(0, 28)

	----------------------------------------------------------------
	-- TAB 3: AUDIO
	----------------------------------------------------------------
	local audioPage = conceptPanel(body, "Page_audio", borderless)
	audioPage.Size = UDim2.fromScale(1, 1)
	audioPage.Visible = false
	tabPages.audio = audioPage
	local audioRows = rowsIn(audioPage, if touch then 14 else 18, pad, pad + 6)
	panelTitle(audioRows, "AUDIO MIXER", if touch then 18 else 22).LayoutOrder = 1

	local a1 = makeAudioSlider(audioRows, "ENGINE & REV VOLUME", "AudioEngine", 0.85, true, paintAll, painters, cleanup)
	a1.LayoutOrder = 2
	a1.Size = UDim2.new(1, 0, 0, 44)
	local a2 = makeAudioSlider(audioRows, "EXHAUST POPS & WIND", "AudioSfx", 0.85, true, paintAll, painters, cleanup)
	a2.LayoutOrder = 3
	a2.Size = UDim2.new(1, 0, 0, 44)
	local a3 = makeAudioSlider(audioRows, "UI & GARAGE CLICKS", "AudioUi", 0.85, true, paintAll, painters, cleanup)
	a3.LayoutOrder = 4
	a3.Size = UDim2.new(1, 0, 0, 44)

	local btnRow = Make.frame(audioRows, "AudioActions")
	btnRow.LayoutOrder = 5
	btnRow.Size = UDim2.new(1, 0, 0, 38)
	Make.list(btnRow, false, 10)

	local resetPill = makeRoundPill(btnRow, "ResetAudio", "RESET DEFAULTS", 38, 12)
	resetPill.root.LayoutOrder = 1
	resetPill.root.Size = UDim2.fromOffset(162, 38)
	resetPill.fill.ImageColor3 = Theme.color.text
	resetPill.fill.ImageTransparency = 0
	resetPill.edge.ImageTransparency = 1
	resetPill.label.TextColor3 = Theme.color.ink
	resetPill.root.Activated:Connect(function()
		Sound.play("select")
		setNumPref("AudioEngine", 0.85)
		setNumPref("AudioSfx", 0.85)
		setNumPref("AudioUi", 0.85)
		paintAll()
	end)

	local mutePill = makeRoundPill(btnRow, "MuteAll", "MUTE ALL", 38, 12)
	mutePill.root.LayoutOrder = 2
	mutePill.root.Size = UDim2.fromOffset(128, 38)
	mutePill.fill.ImageColor3 = Color3.fromRGB(62, 53, 76)
	mutePill.fill.ImageTransparency = 0.12
	mutePill.root.Activated:Connect(function()
		setNumPref("AudioEngine", 0)
		setNumPref("AudioSfx", 0)
		setNumPref("AudioUi", 0)
		paintAll()
	end)

	local stage = Make.frame(root, "Stage")
	stage.Size = UDim2.fromOffset(0, 0)
	stage.Visible = false

	local unwatchSky = Sky.watch(function()
		if root.Parent then
			paintAll()
		end
	end)
	local player = Players.LocalPlayer
	for _, attr in {
		SunsetSpeedos.ATTRIBUTE,
		CameraViews.ATTRIBUTE,
		ClearUi.ATTRIBUTE,
		"HudDesk",
		"FxSmoke",
		"FxSpeedLines",
		"AudioEngine",
		"AudioUi",
		"AudioSfx",
	} do
		table.insert(cleanup, player:GetAttributeChangedSignal(attr):Connect(function()
			if root.Parent then
				paintAll()
			end
		end))
	end

	setTab(activeTab)
	paintAll()

	local function intro(switch: boolean)
		if switch then
			return
		end
		Motion.arrive(back, Vector2.new(-Theme.slide, 0))
		Motion.arrive(tabBar, Vector2.new(0, -Theme.slide))
		Motion.arrive(cash.root, Vector2.new(Theme.slide, 0))
		Motion.arrive(body, Vector2.new(0, Theme.slide))
	end

	return {
		root = root,
		stage = stage,
		scale = s,
		barFoot = bodyY,
		setCash = cash.set,
		fill = function()
			paintAll()
		end,
		refresh = paintAll,
		pop = function(_key: string) end,
		cols = function(): number
			return 1
		end,
		focus = function(_key: string?, _quiet: boolean?) end,
		destroy = function()
			unwatchSky()
			for _, c in cleanup do
				c:Disconnect()
			end
			table.clear(cleanup)
			root:Destroy()
		end,
		intro = intro,
		outro = function(): number
			return 0
		end,
	}
end

SettingsScreen.layout = {
	id = "sunsetSettings",
	name = "SUNSET SETTINGS",
	build = build,
} :: Types.Layout

return SettingsScreen
