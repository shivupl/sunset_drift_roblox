--!strict
-- The left menu's raised buttons (the owner, 2026-12-08: "the buttons have to
-- actually appear better looking not just a recolor"; then "implement in game
-- along with current options - sunset fade and raised"): a soft square with a
-- lip under it, the art white (tools/concepts/raised_tiles.py) and coloured
-- here from TilePaint. The lip and its shadow stay; the face goes down onto
-- them under a finger with the icon and the word on it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))
local TilePaint = require(script.Parent:WaitForChild("TilePaint"))

local TileRaised = {}

-- `look`: "raised" one colour each, "fade" two. `word`: nil, no word. `wide`:
-- the icon before the word.
export type Options = { id: string, look: string, red: boolean, x: number, y: number, width: number, side: number, word: string?, wordSize: number, wide: boolean, glass: boolean }
export type Tile = { icon: ImageLabel, shade: (off: boolean) -> () }

local SHEET = "rbxassetid://123188611438397"
local CELL = 256
local ORDER = TilePaint.IDS
-- The sheet's cells: these four, a row of icons, a row of their shadows.
local LIP, SHADOW, FACE, SHINE = 0, 1, 2, 3
local ICON_ROW, CAST_ROW = 1, 2
-- The drawings' own units: a button is 120, a cell 160 round it.
local UNIT, SPAN, LEFT, TOP = 120, 160, 20, 16
local DRAWN = 58 -- an icon
local DOWN = 6 -- how far the face goes
local AT = { icon = 45, word = 88, alone = 55 } -- their middles; `alone`: no word under the icon
local ALONE_SCALE = 1.15
local GLASS, OFF = 0.35, 0.5
-- Where a look's two colours lie across a cell, in units from its middle
-- along the way they run: "raised" has its light only at the top.
local RUN: { [string]: { turn: number, from: number, to: number } } = {
	raised = { turn = 90, from = -63, to = -45.7 },
	fade = { turn = 70.7, from = -79.8, to = 38.8 },
}
local DIP = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local LIFT = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function cell(parent: GuiObject, name: string, column: number, row: number): ImageLabel
	local i = Kit.image(parent, name, SHEET)
	i.ImageRectSize = Vector2.new(CELL, CELL)
	i.ImageRectOffset = Vector2.new(column * CELL, row * CELL)
	return i
end

function TileRaised.build(b: GuiButton, o: Options): Tile
	local k = o.side / UNIT
	local at = table.find(ORDER, o.id) or 1
	local from, to, lipColor, main = TilePaint.raised(o.id, o.look, o.red and o.id == "exit")
	local ink = TilePaint.ink(main) or Color3.new(1, 1, 1)
	local function layer(parent: GuiObject, name: string, column: number): ImageLabel
		local i = cell(parent, name, column, 0)
		i.Position = UDim2.fromOffset(math.round(-LEFT * k), math.round(-TOP * k))
		i.Size = UDim2.fromOffset(math.round(o.width + 2 * LEFT * k), math.round(SPAN * k))
		if o.wide then
			-- Its middle drawn out, its corners kept.
			i.ScaleType = Enum.ScaleType.Slice
			i.SliceCenter = Rect.new(CELL / 2 - 1, CELL / 2 - 1, CELL / 2 + 1, CELL / 2 + 1)
			i.SliceScale = SPAN * k / CELL
		end
		return i
	end
	local face = Kit.frame(b, "Face")
	face.Position = UDim2.fromOffset(o.x, o.y)
	face.Size = UDim2.fromOffset(o.width, o.side)
	local shadow = layer(face, "Shadow", SHADOW)
	local lip = layer(face, "Lip", LIP)
	lip.ImageColor3 = lipColor
	local top = Kit.frame(face, "Top")
	top.Size = UDim2.fromScale(1, 1)
	top.ZIndex = 2
	local lid = layer(top, "Lid", FACE)
	local run = RUN[o.look]
	local turn = math.rad(run.turn)
	local span = (o.width / k + 2 * LEFT) * math.cos(turn) + SPAN * math.sin(turn)
	local paint = Instance.new("UIGradient")
	paint.Rotation = run.turn
	paint.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, from),
		ColorSequenceKeypoint.new(0.5 + run.from / span, from),
		ColorSequenceKeypoint.new(0.5 + run.to / span, to),
		ColorSequenceKeypoint.new(1, to),
	})
	paint.Parent = lid
	local shine = layer(top, "Shine", SHINE)
	-- The icon is its shadow with the drawing over it: they move as one.
	local icon = cell(top, "Icon", at - 1, CAST_ROW)
	local drawing = cell(icon, "Drawing", at - 1, ICON_ROW)
	drawing.ImageColor3 = ink
	drawing.Size = UDim2.fromScale(1, 1)
	local scale = if o.wide or not o.word then ALONE_SCALE else 1
	local drawn = DRAWN * k * scale
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Size = UDim2.fromOffset(math.round(SPAN * k * scale), math.round(SPAN * k * scale))
	icon.Position = UDim2.fromOffset(if o.wide then math.round(o.side * 0.55) else math.round(o.width / 2), math.round((if o.wide or not o.word then AT.alone else AT.icon) * k))
	icon.ZIndex = 2
	icon:SetAttribute("Drawn", drawn) -- TileMoves' measure: the cell is bigger than its drawing
	local label: TextLabel? = nil
	if o.word then
		local l = Make.text(top, "Label", o.word, Theme.type.small, ink)
		l.FontFace = Font.new(l.FontFace.Family, Enum.FontWeight.ExtraBold, l.FontFace.Style)
		l.TextSize = o.wordSize
		l.TextTruncate = Enum.TextTruncate.None
		l.ZIndex = 2
		l.AnchorPoint = Vector2.new(0, 0.5)
		if o.wide then
			local x = math.round(o.side * 0.55 + drawn / 2 + o.side * 0.16)
			l.TextXAlignment = Enum.TextXAlignment.Left
			l.Position = UDim2.fromOffset(x, math.round(AT.alone * k))
			l.Size = UDim2.new(1, -x, 0, o.wordSize + 4)
		else
			l.TextXAlignment = Enum.TextXAlignment.Center
			l.Position = UDim2.fromOffset(0, math.round(AT.word * k))
			l.Size = UDim2.new(1, 0, 0, o.wordSize + 4)
		end
		label = l
	end
	local function finger(io: InputObject): boolean
		return io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1
	end
	b.InputBegan:Connect(function(io: InputObject)
		if finger(io) then
			TweenService:Create(top, DIP, { Position = UDim2.fromOffset(0, math.round(DOWN * k)) }):Play()
		end
	end)
	b.InputEnded:Connect(function(io: InputObject)
		if finger(io) then
			TweenService:Create(top, LIFT, { Position = UDim2.new() }):Play()
		end
	end)
	local function shade(off: boolean)
		local ground = if off then OFF elseif o.glass then GLASS else 0
		for _, i in { shadow, lip, lid, shine } do
			i.ImageTransparency = ground
		end
		icon.ImageTransparency = if off then 0.45 else 0
		drawing.ImageTransparency = icon.ImageTransparency
		if label then
			label.TextTransparency = if off then 0.45 else 0
		end
	end
	shade(false)
	return { icon = icon, shade = shade }
end

return TileRaised
