--!strict
-- What the daily case opening wears around the owner's scene and card, as
-- the store, Settings and the garage do (the owner, 2026-12-09: "daily case
-- page opening screen format it in the same way we polished store, settings
-- and custom garage. also put the back button in the same place"):
--   the name   DAILY CASE and its Arabic as bare words in the top row
--              beside Roblox's buttons, where Settings has its name
--   the cash   in the top corner, as on every screen (UI_SYSTEM.md "Uniform
--              chrome")
--   BACK       the light raised block at the bottom left (Chrome.back), its
--              foot on the store's page's foot on a phone (Store.lines), in
--              the corner where there is none
--   the card   the owner's CaseCard (src/case) dressed from here, so their
--              file keeps its own look for a re-export: EQUIP and COLLECT
--              as the store's raised straight buttons (EQUIP the light one,
--              COLLECT in the store's button colour, Fade), the game's
--              fonts, the card a solid dusk panel as Settings' are, no
--              shadow under it
-- Until 2026-12-09 the row was a slanted DAILY CASE block that was also the
-- way out.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Chrome = require(UI:WaitForChild("Chrome"))
local Fade = require(UI:WaitForChild("Fade"))
local TierMark = require(UI:WaitForChild("Components"):WaitForChild("TierMark"))
local Store = require(script.Parent:WaitForChild("Store"))
local Parts = require(UI.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Parts"))

local CaseTop = {}

-- How far from the screen's edge the name stands when Roblox's row is not
-- there to stand beside (reference pixels, Settings').
local MARGIN = { phone = 14, pc = 24 }
-- The card as Settings' panels are: one dusk colour, nearly solid, a faint
-- hairline.
-- `ground`: how much of a rarity's own ground (Theme.tierCard) shows in it,
-- top to foot.
local CARD = { color = Color3.fromHex("#1B1423"), alpha = 0.12, edge = 0.87, ground = { 0.78, 0.6, 0.35 } }
-- EQUIP and COLLECT, shares of the card's button row: apart now that they
-- are straight (they overlapped while they leaned).
local BUTTONS = { equip = { x = 0, w = 0.42 }, collect = { x = 0.46, w = 0.54 } }

-- One of the card's buttons as a raised straight button: a lip, a face
-- `lift` above it in `r`'s fade, the words on the face.
local function raise(b: GuiButton, label: TextLabel?, r: Theme.Raised, s: number)
	local lift = math.max(math.floor(Theme.raisedLift * s + 0.5), 2)
	local radius = math.floor(Theme.radius.md * s + 0.5)
	if b:IsA("ImageButton") then
		b.ImageTransparency = 1
	end
	b.BackgroundTransparency = 1
	local layers: { Frame } = {}
	for i, c in { r.lip, Color3.new(1, 1, 1) } do
		local f = Instance.new("Frame")
		f.Name = if i == 1 then "Lip" else "Face"
		f.BorderSizePixel = 0
		f.BackgroundColor3 = c
		f.Size = UDim2.fromScale(1, 1)
		f.Position = UDim2.fromOffset(0, if i == 1 then 0 else -lift)
		f.ZIndex = 0
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius)
		corner.Parent = f
		f.Parent = b
		layers[i] = f
	end
	local g = Instance.new("UIGradient")
	g.Rotation = r.turn
	g.Color = ColorSequence.new(r.top, r.foot)
	g.Parent = layers[2]
	if label then
		label.ZIndex = 2
		label.Position = UDim2.fromOffset(0, -lift)
		label.TextColor3 = r.ink
		label.FontFace = Theme.type.button.font
	end
end

-- Dresses the owner's card (their CaseOpeningGui) as the store's screens
-- are; `s` is the screen's scale, `tier` what dropped: its colour is the
-- card's ground and its emblem stands on the first line. Anything not there
-- is left alone.
local function dress(cardGui: Instance, s: number, tier: string?)
	local card = cardGui:FindFirstChild("ResultCard")
	local shadow = cardGui:FindFirstChild("ResultShadow")
	if shadow and shadow:IsA("ImageLabel") then
		shadow.Image = ""
	end
	if not card then
		return
	end
	local glass = card:FindFirstChild("Glass")
	if glass and glass:IsA("Frame") then
		local g = glass:FindFirstChildOfClass("UIGradient")
		if g then
			g:Destroy()
		end
		glass.BackgroundColor3 = CARD.color
		glass.BackgroundTransparency = CARD.alpha
		local worn = if tier then Theme.tierCard[tier] else nil
		if worn and worn.ground then
			local keys: { ColorSequenceKeypoint } = {}
			for i, k in worn.ground.Keypoints do
				table.insert(keys, ColorSequenceKeypoint.new(k.Time, CARD.color:Lerp(k.Value, CARD.ground[i] or 0)))
			end
			local run = Instance.new("UIGradient")
			run.Rotation = 90
			run.Color = ColorSequence.new(keys)
			run.Parent = glass
			glass.BackgroundColor3 = Color3.new(1, 1, 1)
			glass.BackgroundTransparency = 0.04
		end
		local edge = glass:FindFirstChildOfClass("UIStroke")
		if edge then
			edge.Transparency = CARD.edge
			edge.Thickness = 1
		end
	end
	local content = card:FindFirstChild("Content")
	if not content then
		return
	end
	if tier then
		-- (A square as tall as the first line, whatever the card's size.)
		local mark = TierMark.new(content, tier, 10)
		mark.Name = "Emblem"
		mark.Size = UDim2.fromScale(0.15, 0.15)
		mark.SizeConstraint = Enum.SizeConstraint.RelativeYY
		mark.Position = UDim2.fromScale(-0.01, 0)
	end
	local fonts: { [string]: Theme.TextStyle } = { Kicker = Theme.type.title, Title = Theme.type.hero }
	for name, style in fonts do
		local t = content:FindFirstChild(name)
		if t and t:IsA("TextLabel") then
			t.FontFace = style.font
		end
	end
	local rarity = content:FindFirstChild("Rarity")
	if rarity then
		for _, t in rarity:GetChildren() do
			if t:IsA("TextLabel") then
				t.FontFace = Theme.type.label.font
			end
		end
	end
	local row = content:FindFirstChild("Buttons")
	if not row then
		return
	end
	-- (The owner's card makes EQUIP first, then COLLECT.)
	local order: { GuiButton } = {}
	for _, b in row:GetChildren() do
		if b:IsA("GuiButton") then
			table.insert(order, b)
		end
	end
	local looks = { { at = BUTTONS.equip, r = Theme.raised.light }, { at = BUTTONS.collect, r = Fade.now() } }
	for i, b in order do
		local look = looks[i]
		if look then
			b.Position = UDim2.fromScale(look.at.x, 0)
			b.Size = UDim2.fromScale(look.at.w, 1)
			local label = b:FindFirstChild("Label")
			raise(b, if label and label:IsA("TextLabel") then label else nil, look.r, s)
		end
	end
end

-- Puts the screen's chrome up and dresses the card in `cardGui` for a drop
-- of `tier`; `onBack` runs on a tap of BACK. Returns its removal.
function CaseTop.show(onBack: () -> (), cardGui: Instance?, tier: string?): () -> ()
	local player = Players.LocalPlayer
	local touch = UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaCaseTop"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false -- as the menu's, so the store's lines hold here
	gui.DisplayOrder = 11 -- over the owner's CaseOpeningGui (10)
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")

	local screen = Parts.screen(gui)
	local s, room = Theme.fit(touch, screen)
	local margin = if touch then MARGIN.phone else MARGIN.pc
	local root = Make.frame(gui, "CaseTop")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- The name, in the top row beside Roblox's buttons.
	local rowH = Chrome.rowHeight(touch)
	local up = Chrome.rowMiddle(gui, s)
	local middle = up or (margin + math.floor(rowH / 2))
	local nameX = Chrome.pageTitleX(gui, s, margin)
	-- Every page's name, the same on each (Chrome.pageTitle); no icon of
	-- its own in the top row.
	local head = Chrome.pageTitle(root, "case.title")
	head.Position = UDim2.fromOffset(nameX, middle)

	local cash = Chrome.cash(root, touch, false, room.X, middle)
	local function money(): number
		local c = player:GetAttribute("Cash")
		return if type(c) == "number" then c else 0
	end
	cash.set(money(), true)
	local conn = player:GetAttributeChangedSignal("Cash"):Connect(function()
		cash.set(money(), false)
	end)

	-- BACK where the store and Settings have it: on the store page's foot on
	-- a phone, as the store last drew it for this screen; else the corner.
	local lines = Store.lines
	local foot: number?, backH: number? = nil, nil
	if lines and lines.touch == touch and lines.screen == screen then
		foot, backH = lines.foot, lines.height
	end
	local done = false
	Chrome.back(root, "case.title", touch, false, room, foot, function()
		if not done then
			done = true
			onBack()
		end
	end, backH)

	if cardGui then
		dress(cardGui, s, tier)
	end

	return function()
		done = true
		conn:Disconnect()
		gui:Destroy()
	end
end

return CaseTop
