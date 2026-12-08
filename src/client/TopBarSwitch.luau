--!strict
-- The left menu's test switches (the owner, 2026-12-08: "still thinking
-- between line and grid"; "more lively yet simple ... while keeping incons
-- the same"; "chose colors for even the new variants and also arrows to
-- actually move the layout as a whole"), under the drift score's switch at
-- the right (SunsetHud), on foot and in the car: a row of tabs over the open
-- one's rows. This file, and TopBar's use of it, go once the owner has
-- picked. TopBar.start gives the pages.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))

local TopBarSwitch = {}

-- `word`: what it says now; `press`: what a tap does; `wide`: its share of
-- the row (1); `holds`: held down, it presses again and again.
export type Choice = { word: () -> string, press: () -> (), on: () -> boolean, wide: number?, holds: boolean? }
-- `swatches`: colours in a panel beside the rows, and what a tap on one does.
export type Page = { name: string, rows: { { Choice } }, swatches: { Color3 }?, paint: ((c: Color3) -> ())? }

-- SunsetHud's SWITCH, a row further down; three rows end 3 px over HAND.
local PLACE = { top = 98, right = 8, width = 258, height = 24, step = 27, gap = 2 }
local SWATCH = { across = 8, side = 28, gap = 4, pad = 6, off = 6 }
local HOLD = { after = 0.35, every = 0.07 } -- s

local player = Players.LocalPlayer

-- `attributes`: painted again when one changes.
function TopBarSwitch.build(gui: ScreenGui, pages: { Page }, attributes: { string }): Frame
	local root = Kit.frame(gui, "MenuSwitch")
	root.AnchorPoint = Vector2.new(1, 0)
	root.Position = UDim2.new(1, -PLACE.right, 0, PLACE.top)
	root.Size = UDim2.fromOffset(PLACE.width, 2 * PLACE.step + PLACE.height)
	local open = 1
	local frames: { Frame } = {}
	local paints: { () -> () } = {}
	local function paintAll()
		for i, f in frames do
			f.Visible = i == open
		end
		for _, fn in paints do
			fn()
		end
	end
	local function build(parent: Frame, r: number, choices: { Choice })
		local f = Kit.frame(parent, "Row" .. r, Theme.color.ground, 0.14)
		f.Position = UDim2.fromOffset(0, r * PLACE.step)
		f.Size = UDim2.fromOffset(PLACE.width, PLACE.height)
		Kit.corner(f, 7)
		Kit.stroke(f, Theme.color.accent, 1.3, 0.35)
		local shares = 0
		for _, c in choices do
			shares += c.wide or 1
		end
		local x = PLACE.gap
		for _, c in choices do
			local w = (PLACE.width - PLACE.gap * (#choices + 1)) * (c.wide or 1) / shares
			local b = Instance.new("TextButton")
			b.Name = c.word()
			b.Position = UDim2.fromOffset(x, PLACE.gap)
			x += w + PLACE.gap
			b.Size = UDim2.new(0, w, 1, -2 * PLACE.gap)
			b.BorderSizePixel = 0
			b.FontFace = Theme.type.label.font
			b.TextSize = if c.holds then 18 else 11 -- an arrow
			Kit.corner(b, 5)
			b.Parent = f
			table.insert(paints, function()
				local lit = c.on()
				b.Text = c.word()
				b.BackgroundColor3 = if lit then Theme.color.gold else Theme.color.panelHi
				b.BackgroundTransparency = if lit then 0 else 0.35
				b.TextColor3 = if lit then Theme.color.ink else Theme.color.text
			end)
			b.Activated:Connect(function()
				c.press()
				paintAll()
			end)
			if c.holds then
				local held = 0
				b.MouseButton1Down:Connect(function()
					held += 1
					local mine = held
					task.wait(HOLD.after)
					while held == mine and root.Visible and gui.Enabled do
						c.press()
						task.wait(HOLD.every)
					end
				end)
				local function let()
					held += 1
				end
				b.MouseButton1Up:Connect(let)
				b.MouseLeave:Connect(let)
				b.InputEnded:Connect(let)
			end
		end
	end
	local tabs: { Choice } = {}
	for i, page in pages do
		table.insert(tabs, {
			word = function()
				return page.name
			end,
			press = function()
				open = i
			end,
			on = function()
				return open == i
			end,
		})
		local f = Kit.frame(root, page.name)
		f.Size = UDim2.fromScale(1, 1)
		frames[i] = f
		for r, choices in page.rows do
			build(f, r, choices)
		end
		local colors, press = page.swatches, page.paint
		if colors and press then
			local step = SWATCH.side + SWATCH.gap
			local panel = Kit.frame(f, "Swatches", Theme.color.ground, 0.14)
			panel.AnchorPoint = Vector2.new(1, 0)
			panel.Position = UDim2.fromOffset(-SWATCH.off, 0)
			panel.Size = UDim2.fromOffset(SWATCH.across * step - SWATCH.gap + 2 * SWATCH.pad, math.ceil(#colors / SWATCH.across) * step - SWATCH.gap + 2 * SWATCH.pad)
			panel.Active = true
			Kit.corner(panel, 9)
			Kit.stroke(panel, Theme.color.accent, 1.3, 0.35)
			for n, color in colors do
				local b = Instance.new("TextButton")
				b.Name = color:ToHex()
				b.Text = ""
				b.BorderSizePixel = 0
				b.BackgroundColor3 = color
				b.Position = UDim2.fromOffset(SWATCH.pad + (n - 1) % SWATCH.across * step, SWATCH.pad + (n - 1) // SWATCH.across * step)
				b.Size = UDim2.fromOffset(SWATCH.side, SWATCH.side)
				Kit.corner(b, 7)
				Kit.stroke(b, Theme.color.text, 1, 0.7)
				b.Parent = panel
				b.Activated:Connect(function()
					press(color)
				end)
			end
		end
	end
	build(root, 0, tabs)
	for _, name in attributes do
		player:GetAttributeChangedSignal(name):Connect(paintAll)
	end
	paintAll()
	return root
end

return TopBarSwitch
