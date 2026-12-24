--[[
  CaseCard  (ModuleScript in ReplicatedStorage, next to CaseOpening)
  Builds the "DAILY CASE" tag and the result card (NEBULA / EPIC / EQUIP / COLLECT) in a ScreenGui.
  CaseOpening creates and drives it – you normally don't call it directly.

  Hajwala, 2026-11-18: the card restyled to the enhance concept the owner asked to match
  ("build it 1:1 with same level of clairty and detail and lighting as take a or b or c";
  assets/generated/ui/screens/enhance2/case_C.png): dark glass with its gradient on an inner
  frame, so the text is no longer tinted grey by the CanvasGroup; a soft shadow under it;
  a small gold DAILY CASE over the item's name in big cream capitals; the rarity as one chip;
  EQUIP and COLLECT as large leaning buttons. The motion (slide in, title pop, rarity, buttons,
  sheen) is the owner's, unchanged. Measured off case_C as fractions of the screen / the card.

  Hajwala, 2026-12-25 ("enhance the free case system as a whole"): the first line is the rarity, in
  its colour, beside its emblem (UI/Screens/CaseTop adds it; DAILY CASE is the screen's own title
  already); under the name, what kind of thing it is and NEW, or what a duplicate paid; the card is
  as tall as that needs.
]]

local TweenService = game:GetService("TweenService")

local CaseCard = {}
CaseCard.__index = CaseCard

CaseCard.Rarity = {
	Common = { text = Color3.fromHex("C9CED8"), badge = Color3.fromHex("5B6170") },
	Uncommon = { text = Color3.fromHex("7FD99A"), badge = Color3.fromHex("2F8A55") }, -- Hajwala: the case's fifth tier
	Rare = { text = Color3.fromHex("6FB2FF"), badge = Color3.fromHex("2E6FD8") },
	Epic = { text = Color3.fromHex("A77DFF"), badge = Color3.fromHex("6A3FD8") },
	Legendary = { text = Color3.fromHex("FFC24A"), badge = Color3.fromHex("D98A12") },
}

-- Art (uploaded 2026-11-18): a white leaning button shape (440 x 220, the top edge 46 px right
-- of the bottom) tinted per button, and a soft square shadow.
local SLANT = "rbxassetid://73826631392746"
local SHADOW = "rbxassetid://72265882231198"

local FAMILY = "rbxasset://fonts/families/RobotoCondensed.json" -- closest built-in to Barlow Semi Condensed
local function font(weight) return Font.new(FAMILY, weight or Enum.FontWeight.Bold, Enum.FontStyle.Italic) end
local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function tween(o, time, props, style, dir, delay)
	local tw = TweenService:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Cubic, dir or Enum.EasingDirection.Out, 0, false, delay or 0), props)
	tw:Play()
	return tw
end

-- case_C, on its 1584 x 672 frame: the card 980..1512 x 125..615.
local CARD_POS, CARD_SIZE = UDim2.fromScale(0.955, 0.235), UDim2.fromScale(0.336, 0.6)
local SHADOW_ALPHA = 0.35

function CaseCard.new(player)
	local self = setmetatable({}, CaseCard)
	local gui = make("ScreenGui", { Name = "CaseOpeningGui", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
	self.gui = gui

	-- DAILY CASE tag (bottom edge)
	local tag = make("TextLabel", { Name = "DailyCaseTag", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.435, 1),
		Size = UDim2.fromScale(0.12, 0.055), BackgroundColor3 = Color3.fromHex("2A2140"), BorderSizePixel = 0,
		Text = "DAILY CASE", TextColor3 = Color3.fromHex("F1ECF7"), FontFace = font(), TextScaled = true }, gui)
	make("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.16, 0), PaddingLeft = UDim.new(0.1, 0), PaddingRight = UDim.new(0.1, 0) }, tag)
	self.tag = tag

	-- the card's shadow, under it (outside the CanvasGroup so it is not clipped)
	self.shadow = make("ImageLabel", { Name = "ResultShadow", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
		Image = SHADOW, ImageColor3 = Color3.new(0, 0, 0), ImageTransparency = 1, Visible = false,
		Size = UDim2.fromScale(CARD_SIZE.X.Scale * 1.25, CARD_SIZE.Y.Scale * 1.2),
		Position = UDim2.fromScale(CARD_POS.X.Scale - CARD_SIZE.X.Scale / 2, CARD_POS.Y.Scale + CARD_SIZE.Y.Scale / 2 + 0.03) }, gui)
	self.shadowHome = self.shadow.Position

	-- result card: a clear CanvasGroup (for the fade) holding the glass
	local card = make("CanvasGroup", { Name = "ResultCard", AnchorPoint = Vector2.new(1, 0), Position = CARD_POS,
		Size = CARD_SIZE, BackgroundTransparency = 1, BorderSizePixel = 0,
		GroupTransparency = 1, Visible = false }, gui)
	self.card, self.cardHome = card, card.Position
	make("UICorner", { CornerRadius = UDim.new(0.055, 0) }, card)
	self.cardScale = make("UIScale", { Scale = 0.94 }, card)

	local glass = make("Frame", { Name = "Glass", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1) }, card)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("2C2635")),
		ColorSequenceKeypoint.new(0.55, Color3.fromHex("201B28")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("17131D")) }) }, glass)
	make("UICorner", { CornerRadius = UDim.new(0.055, 0) }, glass)
	make("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.84, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, glass)

	local pad = make("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, card)
	make("UIPadding", { PaddingTop = UDim.new(0.085, 0), PaddingBottom = UDim.new(0.075, 0), PaddingLeft = UDim.new(0.085, 0), PaddingRight = UDim.new(0.06, 0) }, pad)

	self.kicker = make("TextLabel", { Name = "Kicker", BackgroundTransparency = 1, Position = UDim2.fromScale(0.155, 0.012), Size = UDim2.fromScale(0.84, 0.125), Text = "",
		TextColor3 = Color3.fromHex("E2B872"), FontFace = font(Enum.FontWeight.Bold), TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left }, pad)

	self.title = make("TextLabel", { Name = "Title", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.17), Size = UDim2.fromScale(1, 0.31),
		Text = "NEBULA", TextColor3 = Color3.fromHex("F7F0E7"), FontFace = font(Enum.FontWeight.Heavy), TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left }, pad)
	self.titleScale = make("UIScale", {}, self.title)

	local rar = make("CanvasGroup", { Name = "Rarity", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.52), Size = UDim2.fromScale(1, 0.125) }, pad)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0.03, 0), SortOrder = Enum.SortOrder.LayoutOrder }, rar)
	self.rar = rar
	-- the rarity word stays for the API; the chip carries it in this look
	self.rarText = make("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.fromScale(0, 1), Text = "EPIC",
		FontFace = font(Enum.FontWeight.Bold), TextScaled = true, Visible = false }, rar)
	self.badge = make("TextLabel", { LayoutOrder = 2, Size = UDim2.fromScale(0.36, 1), BorderSizePixel = 0, Text = "EPIC",
		BackgroundColor3 = Color3.fromHex("3A3441"), TextColor3 = Color3.new(1, 1, 1), FontFace = font(Enum.FontWeight.Bold), TextScaled = true }, rar)
	make("UICorner", { CornerRadius = UDim.new(0.22, 0) }, self.badge)
	make("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.18, 0), PaddingLeft = UDim.new(0.1, 0), PaddingRight = UDim.new(0.1, 0) }, self.badge)
	-- Hajwala: NEW / DUPLICATE +SCRAP, in the card's gold, beside the rarity
	self.note = make("TextLabel", { LayoutOrder = 3, Size = UDim2.fromScale(0.5, 1), BorderSizePixel = 0, Text = "NEW", Visible = false,
		BackgroundColor3 = Color3.fromHex("3A3441"), BackgroundTransparency = 1, TextColor3 = Color3.fromHex("E2B872"),
		FontFace = font(Enum.FontWeight.Bold), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left }, rar)
	make("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.18, 0) }, self.note)

	-- case_C: the buttons 1008..1480 x 465..575, EQUIP a little narrower than COLLECT, their
	-- leaning edges overlapping
	local btns = make("CanvasGroup", { Name = "Buttons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.27, 0) }, pad)
	self.btns = btns
	local function button(x, w, text, bg, fg)
		local b = make("ImageButton", { AutoButtonColor = true, BackgroundTransparency = 1, Image = SLANT, ImageColor3 = Color3.fromHex(bg),
			ScaleType = Enum.ScaleType.Stretch, Position = UDim2.fromScale(x, 0), Size = UDim2.fromScale(w, 1) }, btns)
		local label = make("TextLabel", { Name = "Label", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = text,
			TextColor3 = Color3.fromHex(fg), FontFace = font(Enum.FontWeight.Heavy), TextScaled = true }, b)
		make("UIPadding", { PaddingTop = UDim.new(0.27, 0), PaddingBottom = UDim.new(0.25, 0), PaddingLeft = UDim.new(0.14, 0), PaddingRight = UDim.new(0.14, 0) }, label)
		local sc = make("UIScale", {}, b)
		b.MouseButton1Down:Connect(function() tween(sc, 0.08, { Scale = 0.95 }) end)
		b.MouseButton1Up:Connect(function() tween(sc, 0.12, { Scale = 1 }) end)
		b.MouseLeave:Connect(function() tween(sc, 0.12, { Scale = 1 }) end)
		return b, label
	end
	self.equip, self.equipLabel = button(0, 0.44, "EQUIP", "F7F0E8", "241E2A")
	self.collect = button(0.41, 0.59, "COLLECT", "FF7A3D", "FFF4E8")
	self.equipped = false
	self.equip.Activated:Connect(function()
		self.equipped = not self.equipped
		self.equipLabel.Text = self.equipped and "EQUIPPED" or "EQUIP"
		if self.OnEquip then self.OnEquip(self.equipped) end
	end)
	self.collect.Activated:Connect(function() if self.OnCollect then self.OnCollect() end end)

	-- light sheen sweep
	local sheen = make("Frame", { Name = "Sheen", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 5 }, card)
	self.sheenGrad = make("UIGradient", { Rotation = 20, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) }) }, sheen)
	return self
end

function CaseCard:SetTag(alpha)
	-- Hajwala: the top row now carries DAILY CASE (UI/Screens/CaseTop), so the bottom
	-- tag stays hidden (case_A..C draw none)
	alpha = 0
	self.tag.Visible = alpha > 0.01
	self.tag.BackgroundTransparency = 1 - alpha
	self.tag.TextTransparency = 1 - alpha
end

function CaseCard:Show(data)
	data = data or {}
	local rarity = data.rarity or "Epic"
	local r = CaseCard.Rarity[rarity] or CaseCard.Rarity.Epic
	self.title.Text = string.upper(data.name or "NEBULA")
	self.rarText.Text, self.rarText.TextColor3 = string.upper(rarity), r.text
	-- Hajwala: the rarity on the first line, in the game's own tier colour when given; the chip says
	-- what kind of thing it is
	self.kicker.Text, self.kicker.TextColor3 = string.upper(rarity), data.color or r.text
	self.badge.Text, self.badge.TextColor3 = data.kind or "", Color3.fromHex("F7F0E7")
	self.badge.Visible = data.kind ~= nil
	-- Hajwala: a second chip beside the rarity: NEW, or what a duplicate turned into
	self.note.Visible = data.note ~= nil
	if data.note then self.note.Text = data.note end
	self.equipped = false
	self.equipLabel.Text = "EQUIP"

	local card = self.card
	card.Visible = true
	card.Position = self.cardHome + UDim2.fromScale(0.16, 0)
	card.GroupTransparency = 1
	self.cardScale.Scale = 0.94
	tween(card, 0.5, { Position = self.cardHome, GroupTransparency = 0 })
	tween(self.cardScale, 0.5, { Scale = 1 })
	local sh = self.shadow
	sh.Visible = true
	sh.Position = self.shadowHome + UDim2.fromScale(0.16, 0)
	sh.ImageTransparency = 1
	tween(sh, 0.5, { Position = self.shadowHome, ImageTransparency = SHADOW_ALPHA })

	self.titleScale.Scale = 0.85
	self.title.TextTransparency = 1
	tween(self.titleScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.15)
	tween(self.title, 0.3, { TextTransparency = 0 }, nil, nil, 0.15)

	self.rar.GroupTransparency = 1
	self.rar.Position = UDim2.fromScale(0, 0.55)
	tween(self.rar, 0.4, { GroupTransparency = 0, Position = UDim2.fromScale(0, 0.52) }, nil, nil, 0.32)

	self.btns.GroupTransparency = 1
	self.btns.Position = UDim2.fromScale(0, 1.04)
	tween(self.btns, 0.4, { GroupTransparency = 0, Position = UDim2.fromScale(0, 1) }, nil, nil, 0.5)

	self.sheenGrad.Offset = Vector2.new(-1, 0)
	tween(self.sheenGrad, 0.9, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0.6)

	task.defer(function() -- the chip hugs its word
		local w = self.badge.TextBounds.X
		if w > 0 then self.badge.Size = UDim2.new(0, math.ceil(w / 0.8) + 4, 1, 0) end
		local n = self.note.TextBounds.X
		if n > 0 then self.note.Size = UDim2.new(0, math.ceil(n) + 4, 1, 0) end
	end)
end

function CaseCard:Hide()
	self.card.Visible = false
	self.shadow.Visible = false
end

function CaseCard:Destroy()
	self.gui:Destroy()
end

return CaseCard
