--!strict
-- The left menu's raised buttons (the owner, 2026-12-08: "the buttons have to
-- actually appear better looking not just a recolor"; then "implement in game
-- along with current options - sunset fade and raised"): a soft square with a
-- lip under it, the art drawn by the concept page itself
-- (tools/concepts/raised_tiles.py). Three layers: the lip with its shadow stays, the face goes down
-- onto it under a finger with the icon and the word on it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local Kit = require(script.Parent:WaitForChild("CarPicker"):WaitForChild("Kit"))
local Make = require(script.Parent:WaitForChild("UI"):WaitForChild("Make"))

local TileRaised = {}

-- `look`: "raised" one colour each, "fade" two. `word`: nil, no word. `wide`:
-- the icon before the word.
export type Options = { id: string, look: string, red: boolean, x: number, y: number, width: number, side: number, word: string?, wordSize: number, wide: boolean, glass: boolean }
export type Tile = { icon: ImageLabel, shade: (off: boolean) -> () }

local FACES = "rbxassetid://131848086532105"
local BODIES = "rbxassetid://101149040577674"
local CELL = 256
local ORDER = { "store", "garage", "customize", "exit" }
local ROW: { [string]: number } = { raised = 0, fade = 1 }
local RED_ROW = 2
local ICON_ROW = 3 -- FACES has the white icons, BODIES their shadows
-- The drawings' own units: a button is 120, a cell 160 round it.
local UNIT, SPAN, LEFT, TOP = 120, 160, 20, 16
local DRAWN = 58 -- an icon
local DOWN = 6 -- how far the face goes
local AT = { icon = 45, word = 88, alone = 55 } -- their middles; `alone`: no word under the icon
local ALONE_SCALE = 1.15
local GLASS, OFF = 0.35, 0.5
local DIP = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local LIFT = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function cell(parent: GuiObject, name: string, sheet: string, column: number, row: number): ImageLabel
	local i = Kit.image(parent, name, sheet)
	i.ImageRectSize = Vector2.new(CELL, CELL)
	i.ImageRectOffset = Vector2.new(column * CELL, row * CELL)
	return i
end

function TileRaised.build(b: GuiButton, o: Options): Tile
	local k = o.side / UNIT
	local at = table.find(ORDER, o.id) or 1
	local red = o.red and o.id == "exit"
	local column = if red then ROW[o.look] else at - 1
	local row = if red then RED_ROW else ROW[o.look]
	local function layer(parent: GuiObject, name: string, sheet: string): ImageLabel
		local i = cell(parent, name, sheet, column, row)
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
	local body = layer(face, "Body", BODIES)
	local top = Kit.frame(face, "Top")
	top.Size = UDim2.fromScale(1, 1)
	top.ZIndex = 2
	local lid = layer(top, "Lid", FACES)
	-- The icon is its shadow with the drawing over it: they move as one.
	local icon = cell(top, "Icon", BODIES, at - 1, ICON_ROW)
	local drawing = cell(icon, "Drawing", FACES, at - 1, ICON_ROW)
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
		local l = Make.text(top, "Label", o.word, Theme.type.small, Color3.new(1, 1, 1))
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
		body.ImageTransparency = ground
		lid.ImageTransparency = ground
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
