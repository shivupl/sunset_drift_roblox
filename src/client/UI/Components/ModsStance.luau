--!strict
-- STANCE as one slider (the owner, 2026-12-27: "for stance use a slider for
-- the 4 modes and assume its fully controllable- dont build it yet just
-- assume"): the knob slides freely with a finger, the car takes the stop
-- nearest it as it passes, and the knob settles on that stop when let go.
-- TO COME: heights between the stops, for which the kit would need drops as
-- numbers instead of its five stances (CarKits/Kamri07Kit `stances`).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Client = UI.Parent
local Make = require(UI:WaitForChild("Make"))
local Fade = require(UI:WaitForChild("Fade"))
local Motion = require(UI:WaitForChild("Motion"))
local GarageColors = require(UI:WaitForChild("GarageColors"))
local ModsMenu = require(script.Parent:WaitForChild("ModsMenu"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))
local Types = require(Client:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsStance = {}

-- Drawing pixels: the track's thickness, a stop's dot, the knob, the room the
-- track's line takes (a finger's), and the words' under it.
local M = { track = 6, dot = 10, knob = 28, hit = 44, words = 28, picture = 96 }
ModsStance.height = M.hit + M.words

-- `picture`: the stance drawn over the slider, where there is room. `style`:
-- the clean looks' own (ModsForm), in place of the garage's.
export type Style = { font: Font, ink: Color3, quiet: number, say: (string) -> string }
function ModsStance.new(parent: Instance, ctx: Types.Ctx, mods: Types.Mods, w: number, letters: number, picture: boolean?, style: Style?): (Frame, () -> ())
	local cards = CarMods.cards(mods.carId, "stance")
	local family = CarMods.family(mods.carId, "stance")
	local row: CarMods.Row = { slot = "stance", name = "Stance", shot = if family then family.shot else "side" }
	local top = if picture then M.picture + 10 else 0
	local root = Make.frame(parent, "Stance")
	root.Size = UDim2.fromOffset(w, top + ModsStance.height)

	local drawing: Frame? = nil
	if picture then
		local d = Make.frame(root, "Drawing", Theme.color.line, 0)
		d.Size = UDim2.fromOffset(w, M.picture)
		Make.corner(d, Theme.radius.md)
		drawing = d
	end

	-- The first and last stops stand half a word in from the ends.
	local n = #cards
	local each = w / n
	local function xOf(i: number): number
		return each * (i - 0.5)
	end
	local midY = top + M.hit / 2
	local track = Make.frame(root, "Track", Theme.color.line, 0)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.fromOffset(xOf(1), midY)
	track.Size = UDim2.fromOffset(xOf(n) - xOf(1), M.track)
	Make.corner(track, Theme.radius.pill)
	if style then
		track.BackgroundColor3, track.BackgroundTransparency = style.ink, 0.8
	end
	local lit = Make.frame(root, "Lit", Color3.new(1, 1, 1), 0)
	lit.AnchorPoint = Vector2.new(0, 0.5)
	lit.Position = track.Position
	Make.corner(lit, Theme.radius.pill)
	local pick = GarageColors.now().pick or Fade.now()
	local wash = Instance.new("UIGradient")
	wash.Color = ColorSequence.new(pick.top, pick.foot)
	wash.Parent = lit
	if style then
		wash.Enabled = false
		lit.BackgroundColor3 = style.ink
	end

	local words: { TextLabel } = {}
	for i, card in cards do
		local dot = Make.frame(root, "Stop", Theme.color.textDim, 0)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromOffset(xOf(i), midY)
		dot.Size = UDim2.fromOffset(M.dot, M.dot)
		dot.ZIndex = 2
		Make.corner(dot, Theme.radius.pill)
		local word = Make.text(root, "Word_" .. tostring(card.option), string.upper(card.name), Theme.type.label, Theme.color.text)
		word.Position = UDim2.fromOffset(each * (i - 1) + 1, top + M.hit)
		word.Size = UDim2.fromOffset(each - 2, M.words)
		word.TextXAlignment = Enum.TextXAlignment.Center
		word.TextYAlignment = Enum.TextYAlignment.Top
		word.TextTruncate = Enum.TextTruncate.None
		word.TextWrapped = true
		word.LineHeight = 0.9
		word.TextSize = letters
		if style then
			dot.BackgroundColor3 = style.ink
			word.FontFace, word.Text = style.font, style.say(card.name)
		end
		table.insert(words, word)
	end
	local knob = Make.frame(root, "Knob", Theme.color.text, 0)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Size = UDim2.fromOffset(M.knob, M.knob)
	knob.ZIndex = 3
	Make.corner(knob, Theme.radius.pill)
	Make.stroke(knob, Theme.color.ground, 2, 0.4)

	-- The whole of it takes the finger: a tap on a word goes to its stop.
	local pad = ModsMenu.button(root, "Slide")
	pad.Position = UDim2.fromOffset(0, top)
	pad.Size = UDim2.fromOffset(w, ModsStance.height)
	pad.ZIndex = 4

	local at = 0 -- the stop the car has
	local held: InputObject? = nil
	local function put(x: number)
		knob.Position = UDim2.fromOffset(x, midY)
		lit.Size = UDim2.fromOffset(math.max(x - xOf(1), 0), M.track)
	end
	local function settle()
		local x = xOf(math.max(at, 1))
		Motion.play(knob, Theme.motion.panel, { Position = UDim2.fromOffset(x, midY) })
		Motion.play(lit, Theme.motion.panel, { Size = UDim2.fromOffset(x - xOf(1), M.track) })
	end
	local function slide(px: number)
		local k = pad.AbsoluteSize.X / w
		if k <= 0 then
			return
		end
		local x = math.clamp((px - pad.AbsolutePosition.X) / k, xOf(1), xOf(n))
		put(x)
		local i = math.clamp(math.floor(x / each) + 1, 1, n)
		local card = cards[i]
		if i ~= at and card.option then
			mods.set(row, card.option)
		end
	end
	pad.InputBegan:Connect(function(io: InputObject)
		local t = io.UserInputType
		if held or ctx.busy() or (t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch) then
			return
		end
		held = io
		slide(io.Position.X)
	end)
	local moved = UserInputService.InputChanged:Connect(function(io: InputObject)
		local h = held
		if h and (io == h or (h.UserInputType == Enum.UserInputType.MouseButton1 and io.UserInputType == Enum.UserInputType.MouseMovement)) then
			slide(io.Position.X)
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(io: InputObject)
		local h = held
		if h and (io == h or io.UserInputType == h.UserInputType) then
			held = nil
			settle()
		end
	end)
	root.Destroying:Connect(function()
		moved:Disconnect()
		ended:Disconnect()
	end)

	return root, function()
		local now = mods.choices().stance or CarMods.STOCK
		local i = 1
		for j, card in cards do
			if card.option == now then
				i = j
			end
		end
		if i == at then
			return
		end
		local first = at == 0
		at = i
		for j, word in words do
			if style then
				word.TextColor3, word.TextTransparency = style.ink, if j == i then 0 else style.quiet
			else
				word.TextColor3 = if j == i then Theme.color.gold else Theme.color.textDim
			end
		end
		local d = drawing
		if d then
			for _, c in d:GetChildren() do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end
			ModPicture.draw(d, mods.carId, cards[i], mods.car)
			d.Size = UDim2.fromOffset(w, M.picture)
		end
		if first then
			put(xOf(i))
		elseif not held then
			settle()
		end
	end
end

return ModsStance
