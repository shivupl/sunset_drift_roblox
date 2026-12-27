--!strict
-- STANCE: seven sliders (CarMods.sliders): how high the car sits, how far its
-- wheels lean in and stand out, front and rear, and its tyres' size. The car
-- follows the finger. A height stops where the tyres would come through the
-- panels at the lean, width and size they have (CarMods.stanceNow).
--
-- Until later on 2026-12-27 it was one slider over four presets, the kit
-- having no more ("for stance use a slider for the 4 modes and assume its
-- fully controllable- dont build it yet just assume"); the new kits have it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsStance = {}

-- Drawing pixels: a slider's words, its track's line (a finger's room), the
-- track, the mark where it came from the factory, the knob; between sliders.
local M = { words = 17, hit = 27, track = 5, mark = 11, knob = 20, gapX = 16, gapY = 8 }
-- In one column (a phone's side panel) all seven have to be in sight: a finger
-- on a slider moves it, so it cannot also scroll the list to the last one.
local TIGHT = { words = 14, hit = 22, track = 5, mark = 11, knob = 19, gapX = 0, gapY = 4 }

local NAMES: { [string]: string } = {
	front = "Front height", rear = "Rear height",
	camberFront = "Front camber", camberRear = "Rear camber",
	widthFront = "Front width", widthRear = "Rear width",
	tyreSize = "Tyre size",
}
-- (`narrow`: no room for the "mm" beside "Front height".)
local function read(id: string, value: number, narrow: boolean): string
	if id == "tyreSize" then
		return `{value}%`
	elseif id == "camberFront" or id == "camberRear" then
		return `{value}°`
	end
	return `{if value > 0 then "+" else ""}{math.round(value)}{if narrow then "" else " mm"}`
end

-- The look it is in: its letters, its colour.
export type Style = { font: Font, ink: Color3 }
-- `cols`: 1, 2 (front beside rear) or 4 (front over rear).
function ModsStance.new(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, w: number, letters: number, style: Style, cols: number): (Frame, () -> ())
	local root = Make.frame(parent, "Stance")
	local M = if cols == 1 then TIGHT else M
	local cellH = M.words + M.hit
	local cellW = (w - (cols - 1) * M.gapX) / cols
	local rows = if cols == 4 then 2 elseif cols == 2 then 4 else #CarMods.sliders
	root.Size = UDim2.fromOffset(w, rows * (cellH + M.gapY) - M.gapY)

	local held: { input: InputObject, at: (px: number) -> (), drop: () -> () }? = nil
	local paints: { (CarMods.Values) -> () } = {}
	local function raw(): CarMods.Values
		return CarMods.stanceValues(mods.choices().stance) or CarMods.stanceValues(nil) :: CarMods.Values
	end

	for i, s in CarMods.sliders do
		local col, row = 0, i - 1
		if cols == 2 then
			col, row = (i - 1) % 2, (i - 1) // 2
		elseif cols == 4 then
			col, row = (i - 1) // 2, (i - 1) % 2
		end
		-- (The last one alone in its row takes the row.)
		local cw = if cols == 2 and i == #CarMods.sliders then w else cellW
		local cell = Make.frame(root, "Slider_" .. s.id)
		cell.Position = UDim2.fromOffset(col * (cellW + M.gapX), row * (cellH + M.gapY))
		cell.Size = UDim2.fromOffset(cw, cellH)
		local function text(name: string, words: string, align: Enum.TextXAlignment): TextLabel
			local t = Make.text(cell, name, words, Theme.type.label, style.ink)
			t.Size = UDim2.fromOffset(cw, M.words)
			t.TextXAlignment = align
			t.TextSize = letters
			t.FontFace = style.font
			return t
		end
		text("Label", NAMES[s.id], Enum.TextXAlignment.Left)
		local value = text("Value", "", Enum.TextXAlignment.Right)

		local from, to = M.knob / 2, cw - M.knob / 2
		local midY = M.words + M.hit / 2
		local function xOf(v: number): number
			return from + (to - from) * math.clamp((v - s.min) / (s.max - s.min), 0, 1)
		end
		local function bar(name: string, clear: number): Frame
			local f = Make.frame(cell, name, style.ink, clear)
			f.AnchorPoint = Vector2.new(0, 0.5)
			f.Position = UDim2.fromOffset(from, midY)
			f.Size = UDim2.fromOffset(to - from, M.track)
			Make.corner(f, Theme.radius.pill)
			return f
		end
		bar("Track", 0.8)
		local lit = bar("Lit", 0)
		local zero = xOf(s.stock)
		local mark = bar("Stock", 0.4)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.fromOffset(zero, midY)
		mark.Size = UDim2.fromOffset(2, M.mark)
		local knob = Make.frame(cell, "Knob", style.ink, 0)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Size = UDim2.fromOffset(M.knob, M.knob)
		knob.ZIndex = 3
		Make.corner(knob, Theme.radius.pill)
		Make.stroke(knob, Theme.color.ground, 2, 0.4)

		local shown: number? = nil
		local mine = false
		-- The knob to x, the lit part from the factory's mark to it.
		local function put(x: number, ease: boolean)
			local a = { Position = UDim2.fromOffset(x, midY) }
			local b = { Position = UDim2.fromOffset(math.min(x, zero), midY), Size = UDim2.fromOffset(math.abs(x - zero), M.track) }
			if ease then
				Motion.play(knob, Theme.motion.panel, a)
				Motion.play(lit, Theme.motion.panel, b)
			else
				knob.Position = a.Position
				lit.Position, lit.Size = b.Position, b.Size
			end
		end

		-- The whole of it takes the finger, its words too.
		local pad = ModsMenu.button(cell, "Slide")
		pad.Size = UDim2.fromOffset(cw, cellH)
		pad.ZIndex = 4
		local function code(v: number): string
			local values = raw()
			values[s.id] = v
			return CarMods.stanceCode(values)
		end
		local wants = s.stock
		local function at(px: number)
			local k = pad.AbsoluteSize.X / cw
			if k <= 0 then
				return
			end
			local x = math.clamp((px - pad.AbsolutePosition.X) / k, from, to)
			put(x, false)
			local v = s.min + math.round((x - from) / (to - from) * (s.max - s.min) / s.step) * s.step
			if v ~= wants then
				wants = v
				mods.slide(code(v), false)
			end
		end
		pad.InputBegan:Connect(function(io: InputObject)
			local t = io.UserInputType
			if held or ctx.busy() or (t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch) then
				return
			end
			mine = true
			wants = raw()[s.id]
			held = { input = io, at = at, drop = function()
				mine = false
				mods.slide(code(wants), true)
				put(xOf(shown or s.stock), true)
			end }
			at(io.Position.X)
		end)
		table.insert(paints, function(now)
			local v = now[s.id]
			value.Text = read(s.id, v, cols == 4)
			if v ~= shown and not mine then
				put(xOf(v), shown ~= nil)
			end
			shown = v
		end)
	end

	local moved = UserInputService.InputChanged:Connect(function(io: InputObject)
		local h = held
		if h and (io == h.input or (h.input.UserInputType == Enum.UserInputType.MouseButton1 and io.UserInputType == Enum.UserInputType.MouseMovement)) then
			h.at(io.Position.X)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(io: InputObject)
		local h = held
		if h and (io == h.input or io.UserInputType == h.input.UserInputType) then
			held = nil
			h.drop()
		end
	end)
	root.Destroying:Connect(function()
		moved:Disconnect()
		ended:Disconnect()
	end)

	return root, function()
		local now = CarMods.stanceNow(mods.carId, mods.choices())
		for _, paint in paints do
			paint(now)
		end
	end
end

return ModsStance
