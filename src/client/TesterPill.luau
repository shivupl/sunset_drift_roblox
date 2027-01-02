--!strict
-- ADMIN and LIGHT as one small pill (the owner, 2027-01-02: "find better
-- placement and formatting for the light and admin buttons"). They were two
-- 72 x 44 blocks at the left edge, over the steering on a phone, MY CARS'
-- ribbon and the garage's buttons.
--
-- The pill is the cash's kind of block, its words the chips' face, one half
-- each, the half whose panel is up turned light. While you drive or walk it
-- hangs under the cash, their far edges level. In the dealership, whose car
-- card stands there, it is left of the cash in the top row, and LIGHT alone
-- is on it. Over the menus, the garage, the packs' showroom and the case's
-- opening it is away, and with CLEAR UI on (F2 still opens the admin panel).
--
-- Who sees a half is its owner's to say (AdminPanel, LightSlider, and
-- LoadingPreview, which made them three the same day).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local ClearUi = require(script.Parent:WaitForChild("ClearUi"))

local TesterPill = {}

-- Pixels. `half`: a word's half; `under`: from the cash's foot; `beside`:
-- from its near edge; `reach`: what a finger gets over and under the pill
-- (44 in all); `inset`: the lit half inside the pill's edge.
local K = { half = 58, height = 28, under = 8, beside = 12, reach = 8, inset = 3, text = 13 }
-- How often its place is read again, s: the cash is drawn by whichever
-- screen is up, and widens with its number.
local EVERY = 0.2

export type Half = { setUp: (on: boolean) -> (), setLit: (on: boolean) -> () }
type Item = { b: TextButton, up: boolean, rooms: boolean }

local player = Players.LocalPlayer
local screen: ScreenGui? = nil
local pill: Frame? = nil
local items: { Item } = {}

-- The cash of a screen that is up.
local function cashOf(name: string): GuiObject?
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local g = pg and pg:FindFirstChild(name)
	if not g or not g:IsA("ScreenGui") or not g.Enabled then
		return nil
	end
	local cash = g:FindFirstChild("Cash", true)
	return if cash and cash:IsA("GuiObject") and cash.Visible and cash.AbsoluteSize.X > 0 then cash else nil
end

local function place()
	local g, p = screen, pill
	if not g or not p then
		return
	end
	local away = player:GetAttribute("PackShowOpen") == true or player:GetAttribute("CameraHeld") == true
	local cash: GuiObject? = nil
	local room = player:GetAttribute("GarageOpen") == true
	if not away and room then
		cash = cashOf("Dealer")
	elseif not away and not ClearUi.on() then
		-- With the top row: it goes under every menu and sheet.
		local pg = player:FindFirstChildOfClass("PlayerGui")
		local row = pg and pg:FindFirstChild("HajwalaTopBar")
		if row and row:IsA("ScreenGui") and row.Enabled then
			cash = cashOf("HajwalaCash")
		end
	end
	local n = 0
	for _, it in items do
		local on = it.up and (it.rooms or not room)
		it.b.Visible = on
		if on then
			n += 1
		end
	end
	if not cash or n == 0 then
		g.Enabled = false
		return
	end
	p.Size = UDim2.fromOffset(n * K.half, K.height)
	local at, size = cash.AbsolutePosition - g.AbsolutePosition, cash.AbsoluteSize
	if room then
		p.AnchorPoint = Vector2.new(1, 0.5)
		p.Position = UDim2.fromOffset(math.floor(at.X - K.beside), math.floor(at.Y + size.Y / 2))
	else
		p.AnchorPoint = Vector2.new(1, 0)
		p.Position = UDim2.fromOffset(math.floor(at.X + size.X), math.floor(at.Y + size.Y + K.under))
	end
	g.Enabled = true
end

local function build(): Frame
	local p = pill
	if p then
		return p
	end
	local g = Instance.new("ScreenGui")
	g.Name = "TesterPill"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Enabled = false
	local made = Make.frame(g, "Pill", Theme.color.block, Theme.alpha.block)
	Make.corner(made, math.floor(K.height / 2))
	Make.solid(made)
	Make.list(made, false, 0)
	screen, pill = g, made
	g.Parent = player:WaitForChild("PlayerGui")
	for _, name in { "GarageOpen", "PackShowOpen", "CameraHeld" } do
		player:GetAttributeChangedSignal(name):Connect(place)
	end
	ClearUi.changed(place)
	task.spawn(function()
		while true do
			-- The dealership's own screen is 20 and up; the HUD's player list
			-- (6) opens over the pill.
			g.DisplayOrder = if player:GetAttribute("GarageOpen") == true then 89 else 5
			place()
			task.wait(EVERY)
		end
	end)
	return made
end

-- A half of the pill. `rooms`: it is up in the dealership too.
function TesterPill.add(word: string, order: number, rooms: boolean, fn: () -> ()): Half
	local p = build()
	local b = Instance.new("TextButton")
	b.Name = word
	b.Text = ""
	b.AutoButtonColor = false
	b.BackgroundTransparency = 1
	b.LayoutOrder = order
	b.Size = UDim2.fromOffset(K.half, K.height + 2 * K.reach)
	b.Visible = false
	local lit = Make.frame(b, "Lit", Theme.color.text, 1)
	lit.AnchorPoint = Vector2.new(0.5, 0.5)
	lit.Position = UDim2.fromScale(0.5, 0.5)
	lit.Size = UDim2.fromOffset(K.half - 2 * K.inset, K.height - 2 * K.inset)
	Make.corner(lit, math.floor((K.height - 2 * K.inset) / 2))
	local t = Make.text(b, "Word", word, Theme.type.label)
	t.Size = UDim2.fromScale(1, 1)
	t.TextSize = K.text
	t.TextXAlignment = Enum.TextXAlignment.Center
	t.ZIndex = 2
	Make.solid(b)
	b.Activated:Connect(fn)
	b.Parent = p
	local item: Item = { b = b, up = false, rooms = rooms }
	table.insert(items, item)
	return {
		setUp = function(on: boolean)
			item.up = on
			place()
		end,
		setLit = function(on: boolean)
			lit.BackgroundTransparency = if on then 0 else 1
			t.TextColor3 = if on then Theme.color.ink else Theme.color.text
		end,
	}
end

return TesterPill
