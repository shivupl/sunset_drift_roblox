--!strict
-- STANCE: how high the car sits, how far its wheels lean in and how far they
-- stand out, three sliders for both ends of the car or for one of them
-- (`ends`). The car follows the finger. A height stops where the tyres would
-- come through the panels at the lean and width they have (CarMods.stanceNow).
--
-- The owner, 2026-12-27: "for stance use a slider for the 4 modes and assume
-- its fully controllable", then of the menu "STANCE (Both, Front or Rear)
-- Height, Camber, Width ... completely remove tire size as an option". Between
-- the two it was seven sliders at once, the tyres' size the last.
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
local M = { words = 17, hit = 27, track = 5, mark = 11, knob = 20, gapX = 20, gapY = 8 }
-- On a phone all three have to be in sight: a finger on a slider moves it, so
-- it cannot also scroll the list to the last one.
local TIGHT = { words = 15, hit = 25, track = 5, mark = 11, knob = 20, gapX = 16, gapY = 4 }

-- The ends it can be for, and the one it is, kept while the garage is open.
ModsStance.ends = { { id = "both", name = "Both" }, { id = "front", name = "Front" }, { id = "rear", name = "Rear" } }
ModsStance.at = "both"

type Kind = { id: string, name: string, front: string, rear: string, unit: string, signed: boolean }
local KINDS: { Kind } = {
	{ id = "height", name = "Height", front = "front", rear = "rear", unit = " mm", signed = true },
	{ id = "camber", name = "Camber", front = "camberFront", rear = "camberRear", unit = "°", signed = false },
	{ id = "width", name = "Width", front = "widthFront", rear = "widthRear", unit = " mm", signed = true },
}
local SLIDERS: { [string]: CarMods.Slider } = {}
for _, s in CarMods.sliders do
	SLIDERS[s.id] = s
end

-- (Both ends, and they differ: the front's and the rear's.)
local function read(kind: Kind, front: number, rear: number): string
	local function one(v: number): string
		return `{if kind.signed and v > 0 then "+" else ""}{if kind.signed then math.round(v) else v}`
	end
	return (if front == rear then one(front) else `{one(front)} / {one(rear)}`) .. kind.unit
end

-- The look it is in: its letters, its colour.
export type Style = { font: Font, ink: Color3 }
-- `cols`: 1 (one over the other) or 3 (side by side).
function ModsStance.new(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, w: number, letters: number, style: Style, cols: number): (Frame, () -> ())
	local root = Make.frame(parent, "Stance")
	local M = if ctx.touch then TIGHT else M
	local cellH = M.words + M.hit
	local cw = (w - (cols - 1) * M.gapX) / cols
	root.Size = UDim2.fromOffset(w, math.ceil(#KINDS / cols) * (cellH + M.gapY) - M.gapY)

	local held: { input: InputObject, at: (px: number) -> (), drop: () -> () }? = nil
	local paints: { (CarMods.Values) -> () } = {}
	local function raw(): CarMods.Values
		return CarMods.stanceValues(mods.choices().stance) or CarMods.stanceValues(nil) :: CarMods.Values
	end

	for i, kind in KINDS do
		-- (Both ends' sliders run the same.)
		local s = SLIDERS[kind.front]
		local function ends(): { string }
			local at = ModsStance.at
			return if at == "front" then { kind.front } elseif at == "rear" then { kind.rear } else { kind.front, kind.rear }
		end
		local function of(values: CarMods.Values): (number, number)
			local ids = ends()
			return values[ids[1]], values[ids[#ids]]
		end
		local cell = Make.frame(root, "Slider_" .. kind.id)
		cell.Position = UDim2.fromOffset(((i - 1) % cols) * (cw + M.gapX), ((i - 1) // cols) * (cellH + M.gapY))
		cell.Size = UDim2.fromOffset(cw, cellH)
		local function text(name: string, words: string, align: Enum.TextXAlignment): TextLabel
			local t = Make.text(cell, name, words, Theme.type.label, style.ink)
			t.Size = UDim2.fromOffset(cw, M.words)
			t.TextXAlignment = align
			t.TextSize = letters
			t.FontFace = style.font
			return t
		end
		text("Label", kind.name, Enum.TextXAlignment.Left)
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
			for _, id in ends() do
				values[id] = v
			end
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
			local a, b = of(raw())
			wants = (a + b) / 2
			held = { input = io, at = at, drop = function()
				mine = false
				mods.slide(code(wants), true)
				put(xOf(shown or s.stock), true)
			end }
			at(io.Position.X)
		end)
		table.insert(paints, function(now)
			-- (Both, and they differ: the knob stands between them.)
			local a, b = of(now)
			local v = (a + b) / 2
			value.Text = read(kind, a, b)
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
