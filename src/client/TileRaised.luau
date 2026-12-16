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

-- `look`: "raised" one colour each, "fade" two. `word`: nil, no word.
-- `red`: the icon red, the rest as it was. `layout`: the icon over the word ("under"), before it, the two in the
-- button's middle ("beside"), or large, faint and cut off by the button's far
-- end ("behind"). `iconScale`: 1 unless given. `round`: a circle, drawn here
-- and not from the sheet.
export type Layout = "under" | "beside" | "behind"
-- `desk`: a desktop's tile (the owner, 2026-12-16: "good quality not just
-- blown up"): drawn from DESK_ART, its icon `icon` px, `gap` px over the word,
-- the two one block in the face's middle with the same room above and below
-- (DESK_WORD), not at a phone's places scaled up.
export type Desk = { icon: number, gap: number }
export type Options = { id: string, look: string, red: boolean, x: number, y: number, width: number, side: number, word: string?, wordSize: number, layout: Layout, iconScale: number?, round: boolean?, glass: boolean, desk: Desk? }
export type Tile = { icon: ImageLabel, shade: (off: boolean) -> (), hover: (on: boolean) -> () }

-- tools/concepts/raised_tiles.py, 1024 x 1024: Roblox shrinks an upload over
-- 1024 on a side, so a fifth column (91739481886387, 1280 wide, loaded as
-- 1023 x 614) threw every cell off; later icons go in a fourth row instead
-- (2026-12-16, DEALERSHIP's key; the sheet before it was 123188611438397).
-- `cell`: a cell's side, px. A desktop's sheet is the same drawing at 160 px
-- cells (raised_tiles_desk.png, 640 x 640): its 52 px tile draws a cell 69 px,
-- which the 256 px cells shrank 3.7 times at 1x; 160 is 2.3 times at 1x and
-- near 1:1 on a 2x screen.
type Art = { sheet: string, cell: number }
local PHONE_ART: Art = { sheet = "rbxassetid://113039655806897", cell = 256 }
local DESK_ART: Art = { sheet = "rbxassetid://70588830916838", cell = 160 }
-- Smooth shapes shrunk to size: bilinear (Default), never Pixelated; set
-- here so the choice is made, not inherited.
local RESAMPLE = Enum.ResamplerMode.Default
local ORDER = TilePaint.IDS
-- The sheet's cells: these four, a row of icons, a row of their shadows, then
-- each later icon beside its shadow in the last row (iconCell).
local LIP, SHADOW, FACE, SHINE = 0, 1, 2, 3
local ICON_ROW, CAST_ROW, LATER_ROW = 1, 2, 3
local ACROSS_CELLS = 4
-- The drawings' own units: a button is 120, a cell 160 round it.
local UNIT, SPAN, LEFT, TOP = 120, 160, 20, 16
local DRAWN = 58 -- an icon
local FOOT = 109 -- where the face ends and its lip starts
local DOWN = 6 -- how far the face goes
-- How far the face rises off its lip under a mouse (a desktop, 2026-12-16:
-- the press's own move the other way, a third of it, so a pointer reads as
-- "this lifts, a click sinks it" without anything new drawn).
local HOVER = 3
local AT = { icon = 45, word = 88, alone = 55 } -- their middles; `alone`: no word under the icon
-- A desktop's word: Bold, not a phone's ExtraBold (its counters close up at
-- 12 px), with a hairline of the tile's own lip colour round it so it stays
-- sharp on the light end of a fade. `cap`: a capital's height over the text
-- size (Builder Sans), what the even room is measured to.
local DESK_WORD = { weight = Enum.FontWeight.Bold, stroke = 1, strokeAlpha = 0.55, cap = 0.7 }
local FACE_TOP = 1 -- where the face starts, units (raised_tiles.py's FACE)
local ALONE_SCALE = 1.15
-- Each drawing's width, as a share of DRAWN.
local ACROSS: { [string]: number } = { store = 1, garage = 1.1, customize = 0.98, exit = 0.92, dealer = 0.92 }
local BESIDE = 0.15 -- the room between the icon and its word, as a share of the height
-- "behind": the icon, its middle from the far end and from the top, where the
-- word starts; `round`: the corners that cut it off.
local BEHIND = { icon = 112, right = 46, top = 62, word = 26, alpha = 0.5, round = 26 }
local ROUND = { drop = 5, shadow = 0.3 } -- a circle's shadow: units under its lip, how dark
local GLASS, OFF = 0.35, 0.5
-- Where a look's two colours lie across a cell, in units from its middle
-- along the way they run: "raised" has its light only at the top.
local RUN: { [string]: { turn: number, from: number, to: number } } = {
	raised = { turn = 90, from = -63, to = -45.7 },
	fade = { turn = 70.7, from = -79.8, to = 38.8 },
}
local DIP = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local LIFT = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- The column and row of icon `at` (from 0, TilePaint.IDS' order), or its
-- shadow's.
local function iconCell(at: number, cast: boolean): (number, number)
	if at < ACROSS_CELLS then
		return at, if cast then CAST_ROW else ICON_ROW
	end
	return 2 * (at - ACROSS_CELLS) + (if cast then 1 else 0), LATER_ROW
end

local function cell(art: Art, parent: GuiObject, name: string, column: number, row: number): ImageLabel
	local i = Kit.image(parent, name, art.sheet)
	i.ImageRectSize = Vector2.new(art.cell, art.cell)
	i.ImageRectOffset = Vector2.new(column * art.cell, row * art.cell)
	i.ResampleMode = RESAMPLE
	return i
end

-- `icon` and `label` side by side with their middle on the middle of
-- `parent`, `y` down it. `across`: the icon's drawing; `gap`: between them.
-- The icon moves about its own place (TileMoves), so the two stand in a frame
-- that is as wide as they are.
function TileRaised.pair(parent: GuiObject, icon: GuiObject, label: TextLabel, across: number, gap: number, y: number)
	local pair = Kit.frame(parent, "Pair")
	pair.AnchorPoint = Vector2.new(0.5, 0.5)
	pair.Position = UDim2.new(0.5, 0, 0, y)
	pair.ZIndex = 2
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.Position = UDim2.new(0, math.round(across / 2), 0.5, 0)
	icon.Parent = pair
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.AnchorPoint = Vector2.new(0, 0.5)
	label.Position = UDim2.new(0, math.round(across + gap), 0.5, 0)
	label.Size = UDim2.fromOffset(parent.Size.X.Offset, label.TextSize + 4)
	label.Parent = pair
	-- The word's width is known once its font is in.
	local function fit()
		pair.Size = UDim2.fromOffset(math.round(across + gap + label.TextBounds.X), label.TextSize + 4)
	end
	label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
end

function TileRaised.build(b: GuiButton, o: Options): Tile
	local k = o.side / UNIT
	local desk = o.desk
	local art = if desk then DESK_ART else PHONE_ART
	local at = table.find(ORDER, o.id) or 1
	local from, to, lipColor, main = TilePaint.raised(o.id, o.look)
	local ink = TilePaint.ink(main) or Color3.new(1, 1, 1)
	local out = math.round(LEFT * k) -- the same at both ends, so they match
	local function layer(parent: GuiObject, name: string, column: number): ImageLabel
		local i = cell(art, parent, name, column, 0)
		i.Position = UDim2.fromOffset(-out, math.round(-TOP * k))
		i.Size = UDim2.fromOffset(o.width + 2 * out, math.round(SPAN * k))
		if o.width ~= o.side then
			-- Its middle drawn out, its corners kept.
			i.ScaleType = Enum.ScaleType.Slice
			local half = art.cell / 2
			i.SliceCenter = Rect.new(half - 1, half - 1, half + 1, half + 1)
			i.SliceScale = SPAN * k / art.cell
		end
		return i
	end
	-- A circle as wide as a face is tall, `down` units below the face's place.
	local across = math.round(FOOT * k)
	local function circle(parent: GuiObject, name: string, down: number, color: Color3): ImageLabel
		local i = Kit.image(parent, name, "")
		i.BackgroundColor3 = color
		i.Position = UDim2.fromOffset(math.round((o.width - across) / 2), math.round(down * k))
		i.Size = UDim2.fromOffset(across, across)
		Kit.corner(i, math.ceil(across / 2))
		return i
	end
	local face = Kit.frame(b, "Face")
	face.Position = UDim2.fromOffset(o.x, o.y)
	face.Size = UDim2.fromOffset(o.width, o.side)
	local shadow = if o.round then circle(face, "Shadow", UNIT - FOOT + ROUND.drop, Color3.new()) else layer(face, "Shadow", SHADOW)
	local lip = if o.round then circle(face, "Lip", UNIT - FOOT, lipColor) else layer(face, "Lip", LIP)
	lip.ImageColor3 = lipColor
	local top = Kit.frame(face, "Top")
	top.Size = UDim2.fromOffset(o.width, o.side)
	top.ZIndex = 2
	local lid = if o.round then circle(top, "Lid", 0, Color3.new(1, 1, 1)) else layer(top, "Lid", FACE)
	local run = RUN[o.look]
	local turn = math.rad(run.turn)
	local span = (o.width / k + 2 * LEFT) * math.cos(turn) + SPAN * math.sin(turn)
	local off = 0 -- from a cell's middle to what is painted
	if o.round then
		span = FOOT * (math.cos(turn) + math.sin(turn))
		off = (SPAN / 2 - TOP - FOOT / 2) * math.sin(turn)
	end
	local paint = Instance.new("UIGradient")
	paint.Rotation = run.turn
	paint.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, from),
		ColorSequenceKeypoint.new(math.max(0.5 + (run.from + off) / span, 0.001), from),
		ColorSequenceKeypoint.new(0.5 + (run.to + off) / span, to),
		ColorSequenceKeypoint.new(1, to),
	})
	paint.Parent = lid
	local shine = if o.round then Kit.image(top, "Shine", "") else layer(top, "Shine", SHINE)
	local behind = o.layout == "behind"
	local holder: GuiObject = top
	local cutIn = math.ceil((LEFT + 2) * k - out + 0.5) -- inside the face's light edge
	if behind then
		-- A plain frame cuts off nothing that is turned, as the wrench is.
		local cut = Instance.new("CanvasGroup")
		cut.Name = "Cut"
		cut.BackgroundTransparency = 1
		cut.Position = UDim2.fromOffset(cutIn, cutIn)
		cut.Size = UDim2.fromOffset(o.width - 2 * cutIn, math.floor((TOP + FOOT) * k) - math.round(TOP * k) - cutIn)
		cut.ZIndex = shine.ZIndex
		Kit.corner(cut, math.round(BEHIND.round * k))
		cut.GroupTransparency = BEHIND.alpha
		cut.Parent = top
		shine.ZIndex += 1
		holder = cut
	end
	-- The icon is its shadow with the drawing over it: they move as one.
	local castColumn, castRow = iconCell(at - 1, true)
	local drawColumn, drawRow = iconCell(at - 1, false)
	local icon = cell(art, holder, "Icon", castColumn, castRow)
	local drawing = cell(art, icon, "Drawing", drawColumn, drawRow)
	drawing.ImageColor3 = if o.red then TilePaint.RED else ink
	drawing.Size = UDim2.fromScale(1, 1)
	local alone = o.layout == "beside" or not o.word
	local scale = (if behind then BEHIND.icon / DRAWN elseif alone then ALONE_SCALE else 1) * (o.iconScale or 1)
	-- A desktop's icon is its own size in px, the word under it.
	local centred = desk ~= nil and o.word ~= nil and o.layout == "under"
	if desk and centred then
		scale = desk.icon / (DRAWN * k)
	end
	local drawn = DRAWN * k * scale
	-- The icon's and the word's middles, units: a desktop's the icon's box, the
	-- gap and the word's capitals as one block, centred down the face.
	local iconAt, wordAt = AT.icon, AT.word
	if desk and centred then
		local block = desk.icon + desk.gap + o.wordSize * DESK_WORD.cap
		local blockTop = (FACE_TOP + (FOOT - FACE_TOP) / 2) * k - block / 2
		iconAt = (blockTop + desk.icon / 2) / k
		wordAt = (blockTop + desk.icon + desk.gap + o.wordSize * DESK_WORD.cap / 2) / k
	end
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	local box = math.round(SPAN * k * scale)
	if desk then
		-- Even, so its middle on a whole pixel leaves its edges on whole pixels
		-- too (an odd box drew the drawing half a pixel off, soft).
		box = 2 * math.round(SPAN * k * scale / 2)
	end
	icon.Size = UDim2.fromOffset(box, box)
	icon.Position = if behind
		then UDim2.new(1, cutIn - math.round(BEHIND.right * k), 0, math.round(BEHIND.top * k) - cutIn)
		else UDim2.fromOffset(math.round(o.width / 2), math.round((if alone then AT.alone else iconAt) * k))
	icon.ZIndex = 2
	icon:SetAttribute("Drawn", drawn) -- TileMoves' measure: the cell is bigger than its drawing
	local label: TextLabel? = nil
	local wordEdge: UIStroke? = nil
	if o.word then
		local l = Make.text(top, "Label", o.word, Theme.type.small, ink)
		l.FontFace = Font.new(l.FontFace.Family, if desk then DESK_WORD.weight else Enum.FontWeight.ExtraBold, l.FontFace.Style)
		if desk then
			local edge = Instance.new("UIStroke")
			edge.Color = lipColor
			edge.Thickness = DESK_WORD.stroke
			edge.Transparency = DESK_WORD.strokeAlpha
			edge.Parent = l
			wordEdge = edge
		end
		l.TextSize = o.wordSize
		l.TextTruncate = Enum.TextTruncate.None
		l.ZIndex = 3
		l.AnchorPoint = Vector2.new(0, 0.5)
		if o.layout == "beside" then
			TileRaised.pair(top, icon, l, drawn * (ACROSS[o.id] or 1), o.side * BESIDE, math.round(AT.alone * k))
		else
			local x = if behind then math.round(BEHIND.word * k) else 0
			l.TextXAlignment = if behind then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
			l.Position = UDim2.fromOffset(x, math.round((if behind then AT.alone else wordAt) * k))
			l.Size = UDim2.new(1, -x, 0, o.wordSize + 4)
		end
		label = l
	end
	local function finger(io: InputObject): boolean
		return io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1
	end
	-- Where the face rests: 0, or a little up under a mouse.
	local rest = 0
	local shaded = false
	b.InputBegan:Connect(function(io: InputObject)
		if finger(io) then
			TweenService:Create(top, DIP, { Position = UDim2.fromOffset(0, math.round(DOWN * k)) }):Play()
		end
	end)
	b.InputEnded:Connect(function(io: InputObject)
		if finger(io) then
			TweenService:Create(top, LIFT, { Position = UDim2.fromOffset(0, rest) }):Play()
		end
	end)
	local function hover(on: boolean)
		rest = if on and not shaded then -math.max(math.round(HOVER * k), 1) else 0
		TweenService:Create(top, LIFT, { Position = UDim2.fromOffset(0, rest) }):Play()
	end
	-- Only on a change: the top row repaints often (a pointer over any of its
	-- buttons), and StoreBubble fades this icon in turn with its toolbox.
	local last: boolean? = nil
	local function shade(off: boolean)
		if off == last then
			return
		end
		last = off
		shaded = off
		if off and rest ~= 0 then
			hover(false)
		end
		local ground = if off then OFF elseif o.glass then GLASS else 0
		for _, i in { shadow, lip, lid, shine } do
			i.ImageTransparency = ground
		end
		if o.round then
			shadow.BackgroundTransparency = 1 - (1 - ground) * ROUND.shadow
			lip.BackgroundTransparency = ground
			lid.BackgroundTransparency = ground
		end
		icon.ImageTransparency = if behind then 1 elseif off then 0.45 else 0
		drawing.ImageTransparency = if off then 0.45 else 0
		if label then
			label.TextTransparency = if off then 0.45 else 0
		end
		if wordEdge then
			-- Faded with the word, or it stands round nothing.
			wordEdge.Transparency = 1 - (1 - DESK_WORD.strokeAlpha) * (if off then 0.55 else 1)
		end
	end
	shade(false)
	return { icon = icon, shade = shade, hover = hover }
end

return TileRaised
