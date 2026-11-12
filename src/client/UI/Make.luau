--!strict
-- The few instance builders the components share: a frame, a line of text,
-- a corner, a stroke, a row. They take their looks from Theme and nothing
-- else; a component never calls Instance.new for these itself.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))

local Make = {}

-- Images every screen may use: the slanted, shaded button shape (a 9-slice,
-- white, tinted by ImageColor3), a soft disc, the coin.
Make.art = {
	slant = "rbxassetid://118789381950876",
	slantSlice = Rect.new(40, 51, 222, 53),
	slantHeight = 104,
	spot = "rbxassetid://94717258950017",
	coin = "rbxassetid://117391161025187",
	-- A magnifying glass (white, tinted): Roblox's fonts have no glyph for it.
	search = "rbxassetid://81747364737978",
}

function Make.frame(parent: Instance?, name: string, color: Color3?, transparency: number?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color or Color3.new(1, 1, 1)
	f.BackgroundTransparency = if color then (transparency or 0) else 1
	f.Parent = parent
	return f
end

function Make.image(parent: Instance?, name: string, image: string, color: Color3?, transparency: number?): ImageLabel
	local i = Instance.new("ImageLabel")
	i.Name = name
	i.BackgroundTransparency = 1
	i.BorderSizePixel = 0
	i.Image = image
	i.ImageColor3 = color or Color3.new(1, 1, 1)
	i.ImageTransparency = transparency or 0
	i.Parent = parent
	return i
end

-- A line of text in one of Theme.type's styles, left aligned, not wrapped.
function Make.text(parent: Instance?, name: string, text: string, style: Theme.TextStyle, color: Color3?): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.BackgroundTransparency = 1
	t.BorderSizePixel = 0
	t.Text = text
	t.FontFace = style.font
	t.TextSize = style.size
	t.TextColor3 = color or Theme.color.text
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Center
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = parent
	return t
end

function Make.corner(o: GuiObject, radius: number): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = if radius >= Theme.radius.pill then UDim.new(0.5, 0) else UDim.new(0, radius)
	c.Parent = o
	return c
end

function Make.stroke(o: GuiObject, color: Color3, thickness: number, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end

function Make.pad(o: GuiObject, top: number, right: number, bottom: number, left: number): UIPadding
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top)
	p.PaddingRight = UDim.new(0, right)
	p.PaddingBottom = UDim.new(0, bottom)
	p.PaddingLeft = UDim.new(0, left)
	p.Parent = o
	return p
end

-- Children in a row (or a column), `gap` apart. `rtl` runs a row from the
-- right.
function Make.list(o: GuiObject, vertical: boolean, gap: number, rtl: boolean?): UIListLayout
	local l = Instance.new("UIListLayout")
	l.FillDirection = if vertical then Enum.FillDirection.Vertical else Enum.FillDirection.Horizontal
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, gap)
	l.VerticalAlignment = if vertical then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Center
	l.HorizontalAlignment = if rtl then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left
	l.Parent = o
	return l
end

function Make.scale(o: GuiObject): UIScale
	local s = Instance.new("UIScale")
	s.Parent = o
	return s
end

-- Marks `o` as part of a screen, not empty space: the menu closes on a
-- tap outside its screen (Menu's "Outside" button, under everything), and
-- it tells the two apart by this attribute on what is under the tap (the
-- old kit's panels carry it too: CarPicker/Kit.panel). Frames do not stop a
-- tap from reaching that button, Active or not.
Make.SOLID = "Panel"
function Make.solid(o: GuiObject)
	o:SetAttribute(Make.SOLID, true)
end

-- 1,234,567
function Make.money(n: number): string
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

return Make
