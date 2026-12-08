--!strict
-- The test panel for the drift score and the cash (the owner, 2026-12-08:
-- "add the options back and create more ... put the variation panel on the
-- left though"), beside the left menu's buttons while driving: a set of the
-- two made to go together, then each by itself, then where the score stands
-- and DEMO, a drift played over and over while parked. `HudScoreHideSwitch`
-- hides it. This file, and SunsetHud's use of it, go once the owner has picked.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local W = require(script.Parent:WaitForChild("Widgets"))

local ScoreSwitch = {}

-- A row: ‹ word › (`step`), or buttons side by side.
export type Choice = { word: () -> string, press: () -> (), on: (() -> boolean)? }
export type Row = { word: (() -> string)?, step: ((number) -> ())?, choices: { Choice }? }

-- Right of the left menu's column, over NATL, left of the car.
local PLACE = { touchX = 68, x = 16, top = 88, width = 214, height = 25, gap = 3, arrow = 38 }

function ScoreSwitch.build(root: Frame, touch: boolean, rows: { Row }): (Frame, () -> ())
	local panel = W.frame(root, "ScoreSwitch")
	panel.Position = UDim2.fromOffset(if touch then PLACE.touchX else PLACE.x, PLACE.top)
	panel.Size = UDim2.fromOffset(PLACE.width, #rows * (PLACE.height + PLACE.gap))
	panel.ZIndex = 20
	local paints: { () -> () } = {}
	local function paint()
		for _, fn in paints do
			fn()
		end
	end
	local function button(parent: Frame, name: string, x: number, w: number, c: Choice, size: number)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Position = UDim2.fromOffset(x, 2)
		b.Size = UDim2.fromOffset(w, PLACE.height - 4)
		b.BorderSizePixel = 0
		b.FontFace = Theme.type.label.font
		b.TextSize = size
		b.Parent = parent
		W.corner(b, UDim.new(0, 5))
		table.insert(paints, function()
			local lit = c.on ~= nil and c.on()
			b.Text = c.word()
			b.BackgroundColor3 = if lit then Theme.color.gold else Theme.color.panelHi
			b.BackgroundTransparency = if lit then 0 else 0.35
			b.TextColor3 = if lit then Theme.color.ink else Theme.color.text
		end)
		b.Activated:Connect(function()
			c.press()
			paint()
		end)
	end
	for i, row in rows do
		local f = W.frame(panel, "Row" .. i, Theme.color.ground, 0.14)
		f.Position = UDim2.fromOffset(0, (i - 1) * (PLACE.height + PLACE.gap))
		f.Size = UDim2.fromOffset(PLACE.width, PLACE.height)
		W.corner(f, UDim.new(0, 7))
		W.stroke(f, Theme.color.gold, 1.3, 0.35)
		local step, word, choices = row.step, row.word, row.choices
		if step and word then
			local function stepper(d: number): () -> ()
				return function()
					step(d)
				end
			end
			local function say(s: string): () -> string
				return function()
					return s
				end
			end
			local mid = PLACE.width - 2 * PLACE.arrow - 8
			button(f, "Prev", 2, PLACE.arrow, { word = say("‹"), press = stepper(-1) }, 18)
			button(f, "Word", PLACE.arrow + 4, mid, { word = word, press = stepper(1) }, 12)
			button(f, "Next", PLACE.arrow + mid + 6, PLACE.arrow, { word = say("›"), press = stepper(1) }, 18)
		elseif choices then
			local w = (PLACE.width - 2 * (#choices + 1)) / #choices
			for n, c in choices do
				button(f, "Choice" .. n, 2 + (n - 1) * (w + 2), w, c, 12)
			end
		end
	end
	paint()
	return panel, paint
end

return ScoreSwitch
