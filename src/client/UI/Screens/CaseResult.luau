--!strict
-- What the daily case gave, under the thing itself (the owner, 2026-12-25, of
-- a panel beside the box that said the card's name again: "the ui layout for
-- collecting or whatever an item needs to be improved big time"). The winner
-- stands in the middle of the screen in the round (client/CaseWheel); this is
-- the foot of the screen under it, no panel, down the middle:
--   its rarity (emblem and word, in its colour), what kind of thing it is,
--   and NEW on the red flag, or what a duplicate paid;
--   its name, as large as fits, a legendary's in gold;
--   EQUIP and COLLECT. EQUIP only when there is a car to put it on; it says
--   EQUIPPED once it is.
-- CaseOpening drives it as it would the owner's CaseCard (data.card).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local Components = UI:WaitForChild("Components")
local Button = require(Components:WaitForChild("Button"))
local TierMark = require(Components:WaitForChild("TierMark"))
local Parts = require(UI.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Parts"))

local CaseResult = {}

export type Drop = {
	name: string,
	tier: string,
	-- What kind of thing it is, in capitals.
	kind: string?,
	-- What a duplicate paid in scrap (nil: it is new).
	scrap: number?,
	-- Whether there is a car to put it on.
	fits: boolean,
	-- Puts it on (yields); true once it is.
	equip: () -> boolean,
}

-- Reference pixels (Theme.fit), but `foot`: how far the buttons' foot is
-- over the screen's, of its height. Bottom up: the buttons, the name, the
-- rarity's line, and the gaps between them. (52: 44.6 on the owner's phone.)
local SIZE = {
	phone = { foot = 0.04, button = 52, equip = 150, collect = 190, name = 42, line = 24, gap = { 10, 0 } },
	pc = { foot = 0.05, button = 58, equip = 190, collect = 240, name = 64, line = 32, gap = { 16, 0 } },
}
-- The dark the words stand on, up from the foot: where it starts and how
-- solid it is at the bottom.
local SHADE = { from = 0.5, alpha = 0.06 }
local GOLD = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("#FFF6D2")),
	ColorSequenceKeypoint.new(0.5, Color3.fromHex("#FFCB45")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("#E58E1F")),
})

local function screen(name: string, inset: boolean, order: number): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = inset
	if inset then
		g.ScreenInsets = Enum.ScreenInsets.None -- under the notch too
	end
	g.DisplayOrder = order
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return g
end

-- `shown` runs as it comes up.
function CaseResult.new(drop: Drop, shown: () -> ()): any
	local touch = UserInputService.TouchEnabled or Players.LocalPlayer:GetAttribute("ForceTouch") == true
	local m = if touch then SIZE.phone else SIZE.pc

	-- The dark at the foot, over the whole screen, under everything else.
	local under = screen("HajwalaCaseShade", true, 9)
	local shade = Make.frame(under, "Shade", Theme.color.ground, 1)
	shade.Position = UDim2.fromScale(0, SHADE.from)
	shade.Size = UDim2.fromScale(1, 1 - SHADE.from)
	local run = Instance.new("UIGradient")
	run.Rotation = 90
	run.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.45, 0.45),
		NumberSequenceKeypoint.new(1, SHADE.alpha),
	})
	run.Parent = shade

	local gui = screen("HajwalaCaseResult", false, 10)
	local s, room = Theme.fit(touch, Parts.screen(gui))
	local root = Make.frame(gui, "CaseResult")
	root.Size = UDim2.fromOffset(room.X, room.Y)
	root.Visible = false
	Make.scale(root).Scale = s

	local card: any = {}
	local mid = room.X / 2
	local buttonY = math.floor(room.Y * (1 - m.foot)) - m.button
	local nameY = buttonY - m.gap[1] - Theme.raisedLift - m.name / 2
	local lineY = nameY - m.name / 2 - m.gap[2] - m.line / 2

	-- The rarity's line: as wide as its words, about the middle.
	local line = Make.frame(root, "Line")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.fromOffset(mid, lineY)
	line.Size = UDim2.fromOffset(0, m.line)
	line.AutomaticSize = Enum.AutomaticSize.X
	local list = Make.list(line, false, math.floor(m.line * 0.32))
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local order = 0
	local function put(o: GuiObject)
		order += 1
		o.LayoutOrder = order
	end
	local function word(text: string, color: Color3)
		local t = Make.text(line, "Word", text, Theme.type.title, color)
		t.TextSize = math.floor(m.line * 0.86)
		t.AutomaticSize = Enum.AutomaticSize.X
		t.Size = UDim2.fromOffset(0, m.line)
		t.TextTruncate = Enum.TextTruncate.None
		put(t)
	end
	put(TierMark.new(line, drop.tier, m.line))
	word(string.upper(drop.tier), TierMark.color(drop.tier))
	if drop.kind then
		word(drop.kind, Theme.color.text)
	end
	if drop.scrap then
		word(`DUPLICATE  +{drop.scrap} SCRAP`, Theme.color.gold)
	else
		-- (In a box of its own: the list would undo its lean.)
		local flag = Shine.ribbon(line, "NEW", math.floor(m.line * 0.92), math.floor(m.line * 0.62), 2)
		put(flag)
	end

	local name = Make.text(root, "Name", string.upper(drop.name), Theme.type.hero, if drop.tier == "legendary" then Color3.new(1, 1, 1) else Theme.color.text)
	name.AnchorPoint = Vector2.new(0.5, 0.5)
	name.Position = UDim2.fromOffset(mid, nameY)
	name.Size = UDim2.fromOffset(room.X * 0.86, m.name * 1.1)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextTruncate = Enum.TextTruncate.None
	name.TextScaled = true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = m.name
	cap.Parent = name
	if drop.tier == "legendary" then
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = GOLD
		g.Parent = name
	end
	local nameScale = Make.scale(name)

	local gap = math.floor(m.button * 0.28)
	local wide = m.collect + (if drop.fits then m.equip + gap else 0)
	local style = { font = Theme.type.button.font, size = math.floor(m.button * 0.5) }
	local buttons: { GuiObject } = {}
	local function button(text: string, kind: any, x: number, w: number, act: () -> ()): Button.Button
		local b = Button.new(root, {
			text = text,
			kind = kind,
			width = w,
			height = m.button,
			style = style,
			straight = true,
			raised = true,
			fade = kind == "primary",
			sound = "",
			onActivated = act,
		})
		b.root.Position = UDim2.fromOffset(math.floor(x), buttonY)
		table.insert(buttons, b.root)
		return b
	end
	if drop.fits then
		local busy = false
		local equip: Button.Button
		equip = button("EQUIP", "light", mid - wide / 2, m.equip, function()
			if busy then
				return
			end
			busy = true
			if drop.equip() then
				equip.setText("EQUIPPED")
				equip.setEnabled(false)
			else
				busy = false
			end
		end)
		equip.root.Name = "Equip"
	end
	button("COLLECT", "primary", mid + wide / 2 - m.collect, m.collect, function()
		if card.OnCollect then
			card.OnCollect()
		end
	end).root.Name = "Collect"

	-- The name lands with the card (CaseOpening.T.hit), then its line, then
	-- the buttons.
	function card:Show()
		root.Visible = true
		shown()
		local function play(o: Instance, seconds: number, wait: number, goal: { [string]: any })
			TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, wait), goal):Play()
		end
		shade.BackgroundTransparency = 1
		play(shade, 0.35, 0, { BackgroundTransparency = 0 })
		if Motion.calm() then
			return
		end
		nameScale.Scale = 1.3
		name.TextTransparency = 1
		play(nameScale, 0.32, 0, { Scale = 1 })
		play(name, 0.16, 0, { TextTransparency = 0 })
		local rise = room.Y - lineY
		for i, o in { line :: GuiObject, table.unpack(buttons) } do
			local home = o.Position
			o.Position = home + UDim2.fromOffset(0, rise)
			play(o, 0.5, if i == 1 then 0.12 else 0.3 + 0.07 * i, { Position = home })
		end
	end
	function card:Hide()
		root.Visible = false
		shade.BackgroundTransparency = 1
	end
	function card:SetTag() end
	function card:Destroy()
		gui:Destroy()
		under:Destroy()
	end
	return card
end

return CaseResult
