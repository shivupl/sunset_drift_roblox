--!strict
-- SUNSET's cash (Versions.luau): the chip every screen of the overhaul
-- wears (UI/Chrome.cash), in the same top corner level with Roblox's
-- buttons, up whenever no screen is drawing its own: on foot and driving
-- (the owner, 2026-11-12: "have the coins thing stay at the top all the
-- time"). It was the HUD's gold price tag, there only while driving. A
-- menu's screen or the garage covers it and shows its own chip in the same
-- place, so the cash never moves.
--
-- Its gui is set up as the menu's (under Roblox's top bar, the chip lifted
-- into the bar's row: Chrome.rowMiddle), not as the HUD's, so the chip lands
-- on the same pixels as a screen's.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Client = script.Parent.Parent
local UI = Client:WaitForChild("UI")
local Make = require(UI:WaitForChild("Make"))
local Chrome = require(UI:WaitForChild("Chrome"))
local CurrencyChip = require(UI:WaitForChild("Components"):WaitForChild("CurrencyChip"))

local SunsetTop = {}

local player = Players.LocalPlayer

local gui: ScreenGui? = nil
local root: Frame? = nil
local chip: CurrencyChip.Chip? = nil
local scale = 1
local middle = 0 -- the row's middle, the gui's pixels (above its top: negative)
local wanted = false

local function touch(): boolean
	return UserInputService.TouchEnabled or player:GetAttribute("ForceTouch") == true
end

-- The screen this is drawn for: Studio's ScreenSim, as the menu's screens
-- (Looks/Parts.screen; not required here: Parts requires HudLab).
local function screen(g: ScreenGui): Vector2
	local sim = player:GetAttribute("ScreenSim")
	if typeof(sim) == "Vector2" and RunService:IsStudio() then
		return sim
	end
	return g.AbsoluteSize
end

local function cash(): number
	return tonumber(player:GetAttribute("Cash")) or 0
end

local function build()
	local g = gui
	if not g then
		return
	end
	local old = root
	if old then
		old:Destroy()
	end
	local isTouch = touch()
	local s, room = Theme.fit(isTouch, screen(g))
	scale = s
	local r = Make.frame(g, "Top")
	r.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(r).Scale = s
	-- With no top bar over this gui, a row of its own just under its top.
	local up = Chrome.rowMiddle(g, s) or (math.floor(Chrome.rowHeight(isTouch) / 2) + 8)
	middle = up * s
	local c = Chrome.cash(r, isTouch, false, room.X, up)
	c.set(cash(), true)
	root, chip = r, c
end

-- Up or not (HudLab: SUNSET in use, nothing covering the screen).
function SunsetTop.setShown(on: boolean)
	wanted = on
	local g = gui
	if g then
		g.Enabled = on
	end
end

-- The row's middle and the chip's height, in screen pixels measured as the
-- HUD's gui measures them (AbsolutePosition's space): the drift score
-- stands level with the chip.
function SunsetTop.row(): (number, number)
	local g = gui
	local y = if g then g.AbsolutePosition.Y else 0
	return y + middle, Chrome.rowHeight(touch()) * scale
end

function SunsetTop.scale(): number
	return scale
end

-- The chip's left edge, AbsolutePosition's pixels; nil while it is down.
function SunsetTop.left(): number?
	local c = chip
	if not c or not wanted then
		return nil
	end
	return c.root.AbsolutePosition.X
end

-- The chip's top-left and size in AbsolutePosition space; nil while it is down.
function SunsetTop.bounds(): (Vector2?, Vector2?)
	local c = chip
	if not c or not wanted then
		return nil, nil
	end
	return c.root.AbsolutePosition, c.root.AbsoluteSize
end

-- The coin's middle, AbsolutePosition's pixels: where a banked slide's
-- cash flies to.
function SunsetTop.coin(): Vector2?
	local c = chip
	local coin = c and c.root:FindFirstChild("Coin", true)
	if not coin or not coin:IsA("GuiObject") or not wanted then
		return nil
	end
	return coin.AbsolutePosition + coin.AbsoluteSize / 2
end

function SunsetTop.start()
	local g = Instance.new("ScreenGui")
	g.Name = "HajwalaCash"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- With the HUD (HudLab's gui is 6), under every screen.
	g.DisplayOrder = 6
	g.Enabled = wanted
	g.Parent = player:WaitForChild("PlayerGui")
	gui = g
	build()
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(build)
	for _, name in { "ForceTouch", "ScreenSim" } do
		player:GetAttributeChangedSignal(name):Connect(build)
	end
	player:GetAttributeChangedSignal("Cash"):Connect(function()
		local c = chip
		if c then
			c.set(cash())
		end
	end)
end

return SunsetTop
