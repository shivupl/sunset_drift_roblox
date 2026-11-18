--[[
  CaseCard  (ModuleScript in ReplicatedStorage, next to CaseOpening)
  Builds the "DAILY CASE" tag and the result card (NEBULA / EPIC / EQUIP / COLLECT) in a ScreenGui.
  CaseOpening creates and drives it – you normally don't call it directly.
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

	-- result card
	local card = make("CanvasGroup", { Name = "ResultCard", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.958, 0.12),
		Size = UDim2.fromScale(0.295, 0.68), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
		GroupTransparency = 1, Rotation = 2, Visible = false }, gui)
	self.card, self.cardHome = card, card.Position
	make("UIGradient", { Rotation = 80, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("464050")),
		ColorSequenceKeypoint.new(0.5, Color3.fromHex("201C28")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("16131C")) }) }, card)
	make("UICorner", { CornerRadius = UDim.new(0.07, 0) }, card)
	make("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.8, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
	self.cardScale = make("UIScale", { Scale = 0.94 }, card)

	local pad = make("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, card)
	make("UIPadding", { PaddingTop = UDim.new(0.11, 0), PaddingBottom = UDim.new(0.065, 0), PaddingLeft = UDim.new(0.09, 0), PaddingRight = UDim.new(0.09, 0) }, pad)

	self.title = make("TextLabel", { Name = "Title", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.24), Text = "NEBULA",
		TextColor3 = Color3.fromHex("F6F0F7"), FontFace = font(Enum.FontWeight.Bold), TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left }, pad)
	self.titleScale = make("UIScale", {}, self.title)

	local rar = make("CanvasGroup", { Name = "Rarity", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.255), Size = UDim2.fromScale(1, 0.1) }, pad)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0.03, 0), SortOrder = Enum.SortOrder.LayoutOrder }, rar)
	self.rar = rar
	self.rarText = make("TextLabel", { LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.fromScale(0.42, 1), Text = "EPIC",
		FontFace = font(Enum.FontWeight.Bold), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left }, rar)
	self.badge = make("TextLabel", { LayoutOrder = 2, Size = UDim2.fromScale(0.17, 0.62), BorderSizePixel = 0, Text = "EPIC",
		TextColor3 = Color3.new(1, 1, 1), FontFace = font(Enum.FontWeight.Heavy), TextScaled = true }, rar)
	make("UICorner", { CornerRadius = UDim.new(0.2, 0) }, self.badge)
	make("UIPadding", { PaddingTop = UDim.new(0.14, 0), PaddingBottom = UDim.new(0.12, 0), PaddingLeft = UDim.new(0.1, 0), PaddingRight = UDim.new(0.1, 0) }, self.badge)

	local btns = make("CanvasGroup", { Name = "Buttons", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.15) }, pad)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.03, 0), SortOrder = Enum.SortOrder.LayoutOrder }, btns)
	self.btns = btns
	local function button(order, text, bg, fg)
		local b = make("TextButton", { LayoutOrder = order, AutoButtonColor = true, BackgroundColor3 = Color3.fromHex(bg), BorderSizePixel = 0,
			Size = UDim2.fromScale(0.485, 1), Text = text, TextColor3 = Color3.fromHex(fg), FontFace = font(Enum.FontWeight.Heavy), TextScaled = true }, btns)
		make("UICorner", { CornerRadius = UDim.new(0.14, 0) }, b)
		make("UIPadding", { PaddingTop = UDim.new(0.24, 0), PaddingBottom = UDim.new(0.22, 0) }, b)
		local sc = make("UIScale", {}, b)
		b.MouseButton1Down:Connect(function() tween(sc, 0.08, { Scale = 0.95 }) end)
		b.MouseButton1Up:Connect(function() tween(sc, 0.12, { Scale = 1 }) end)
		b.MouseLeave:Connect(function() tween(sc, 0.12, { Scale = 1 }) end)
		return b
	end
	self.equip = button(1, "EQUIP", "F7F0EA", "2A2430")
	self.collect = button(2, "COLLECT", "F2692B", "FFFFFF")
	self.equipped = false
	self.equip.Activated:Connect(function()
		self.equipped = not self.equipped
		self.equip.Text = self.equipped and "EQUIPPED" or "EQUIP"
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
	self.badge.Text, self.badge.BackgroundColor3 = string.upper(rarity), r.badge
	self.equipped = false
	self.equip.Text = "EQUIP"

	local card = self.card
	card.Visible = true
	card.Position = self.cardHome + UDim2.fromScale(0.16, 0)
	card.GroupTransparency = 1
	self.cardScale.Scale = 0.94
	tween(card, 0.5, { Position = self.cardHome, GroupTransparency = 0 })
	tween(self.cardScale, 0.5, { Scale = 1 })

	self.titleScale.Scale = 0.85
	self.title.TextTransparency = 1
	tween(self.titleScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.15)
	tween(self.title, 0.3, { TextTransparency = 0 }, nil, nil, 0.15)

	self.rar.GroupTransparency = 1
	self.rar.Position = UDim2.fromScale(0, 0.285)
	tween(self.rar, 0.4, { GroupTransparency = 0, Position = UDim2.fromScale(0, 0.255) }, nil, nil, 0.32)

	self.btns.GroupTransparency = 1
	self.btns.Position = UDim2.fromScale(0, 1.04)
	tween(self.btns, 0.4, { GroupTransparency = 0, Position = UDim2.fromScale(0, 1) }, nil, nil, 0.5)

	self.sheenGrad.Offset = Vector2.new(-1, 0)
	tween(self.sheenGrad, 0.9, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, 0.6)

	task.defer(function() -- hug the rarity word so the badge sits right next to it
		local w = self.rarText.TextBounds.X
		if w > 0 then self.rarText.Size = UDim2.new(0, math.ceil(w) + 4, 1, 0) end
	end)
end

function CaseCard:Hide()
	self.card.Visible = false
end

function CaseCard:Destroy()
	self.gui:Destroy()
end

return CaseCard
