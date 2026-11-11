--!strict
-- What a cosmetic looks like in a box's swatch: its paint under a soft
-- light, a finish as a highlight across the car's paint, rims, lamps and
-- tips as dots, a sun strip with its words, a film over sand, a flame's
-- colours. It was the garage panel's own (GaragePanel.drawItemTile); the
-- store's shelf (Menu/Today) sells the same items, so both draw through
-- this (2026-11-11).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local UITheme = require(Shared:WaitForChild("UITheme"))
local UIKit = require(script.Parent.Parent.Parent:WaitForChild("UIKit"))

local ItemArt = {}

local C = UITheme.color

-- The car the item is shown for: its catalog paint (the Factory paint
-- swatch), the paint it shows now (a finish is drawn on it), and whether
-- the screen is a phone's (spacing).
export type Car = { factory: Color3, paint: Color3, touch: boolean }

-- A finish swatch's highlight: the car's paint is lifted toward white by
-- this much at the swatch's top corner for a shiny (Glass) finish, plus
-- FINISH_SHINE_PER_REFLECTANCE for each unit of reflectance, so Gloss,
-- Metallic and Chrome read as a ladder (0.35, 0.5, 0.8).
local FINISH_SHINE = 0.35
local FINISH_SHINE_PER_REFLECTANCE = 3

local function space(name: string, touch: boolean): number
	return UITheme.px((UITheme.space :: any)[name], touch)
end

local function tileBlank(tile: Frame)
	-- Nothing to draw: a dark swatch, outlined by its ring.
	tile.BackgroundColor3 = C.asphalt700
end

-- n dots in a row across the swatch's middle (rims, lights, tips, tyres).
-- aspect: a dot this many times wider than tall (the Big Oval Tip).
local function tileCircles(tile: Frame, n: number, color: Color3, touch: boolean, aspect: number?)
	tileBlank(tile)
	local row = Instance.new("Frame")
	row.Name = "Dots"
	row.BackgroundTransparency = 1
	row.Size = UDim2.fromScale(1, 1)
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, space("xs", touch))
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.Parent = row
	row.Parent = tile
	local dots: { Frame } = {}
	for i = 1, n do
		local dot = Instance.new("Frame")
		dot.BackgroundColor3 = color
		dot.BorderSizePixel = 0
		dot.LayoutOrder = i
		UIKit.corner(dot, "pill")
		-- A dark tip (Quad Tips) would vanish on the swatch without an edge.
		UIKit.stroke(dot, "asphalt500", UITheme.stroke.hairline)
		dot.Parent = row
		table.insert(dots, dot)
	end
	-- As big as fits: every dot across the swatch with a margin, and no
	-- taller than three fifths of it.
	local wide = aspect or 1
	local function fit()
		local size = tile.AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			return
		end
		local room = size.X - 2 * space("sm", touch) - (n - 1) * space("xs", touch)
		local d = math.floor(math.min(room / (n * wide), size.Y * 0.6))
		d = math.max(d, 4)
		for _, dot in dots do
			dot.Size = UDim2.fromOffset(math.floor(d * wide), d)
		end
	end
	fit()
	tile:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
end

function ItemArt.draw(tile: Frame, item: CosmeticsConfig.Item, car: Car)
	local touch = car.touch
	local c = item.category
	if c == "paint" then
		if item.color then
			tile.BackgroundColor3 = item.color
		else
			-- Factory: the car's own catalog paint.
			tile.BackgroundColor3 = car.factory
		end
		-- A soft light across the top, so a colour reads as paint.
		local g = Instance.new("UIGradient")
		g.Rotation = 120
		g.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.55, 0.55, 0.55))
		g.Parent = tile
	elseif c == "finish" then
		-- The car's paint in this finish: darkened and greyed as the finish
		-- does (CarCosmetics), with a highlight across a shiny one, so the
		-- finishes read as a ladder at a glance (garage-ui-overhaul).
		local h, s, v = car.paint:ToHSV()
		local base = Color3.fromHSV(h, s * (1 - (item.desaturate or 0)), v * (1 - (item.darken or 0)))
		local shine = if item.material == Enum.Material.Glass then FINISH_SHINE + FINISH_SHINE_PER_REFLECTANCE * (item.reflectance or 0) else 0
		tile.BackgroundColor3 = Color3.new(1, 1, 1)
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, base:Lerp(C.lens, shine)),
			ColorSequenceKeypoint.new(0.5, base),
			ColorSequenceKeypoint.new(1, base:Lerp(C.asphalt950, shine * 0.3)),
		})
		g.Rotation = 35
		g.Parent = tile
	elseif c == "rims" or c == "head" or c == "tail" then
		if item.color then
			tileCircles(tile, 1, item.color, touch)
		else
			tileBlank(tile)
		end
	elseif c == "decal" then
		if item.stripColor then
			tile.BackgroundColor3 = item.stripColor
			if item.stripColor2 then
				local g = Instance.new("UIGradient")
				g.Color = ColorSequence.new(item.stripColor, item.stripColor2)
				g.Parent = tile
			end
			if item.text and item.text ~= "" then
				local t = UIKit.text(tile, item.text, "label", "paint", touch, false)
				t.TextColor3 = item.textColor or C.paint
				t.AnchorPoint = Vector2.new(0.5, 0.5)
				t.Position = UDim2.fromScale(0.5, 0.5)
			end
		else
			tileBlank(tile)
		end
	elseif c == "exhaust" then
		local n = item.tips or 0
		if n > 0 and item.tipColor then
			local style = if item.tipStyle then CosmeticsConfig.render.tipStyles[item.tipStyle] else nil
			tileCircles(tile, n, item.tipColor, touch, style and style.tileAspect)
		else
			tileBlank(tile)
		end
	elseif c == "tint" then
		-- The film over sand, as the desert looks through a side window.
		if item.glassColor and item.glassTransparency then
			tile.BackgroundColor3 = C.sand
			local film = Instance.new("Frame")
			film.Name = "Film"
			film.BorderSizePixel = 0
			film.Size = UDim2.fromScale(1, 1)
			film.BackgroundColor3 = item.glassColor
			film.BackgroundTransparency = item.glassTransparency
			film.Parent = tile
		else
			tileBlank(tile)
		end
	elseif c == "tyre" then
		-- Every tyre looks alike: it is how it drives that differs (the note
		-- over the list).
		tileCircles(tile, 1, C.asphalt900, touch)
	elseif c == "flame" then
		-- The style's colours, from the hot core at the mouth to its body.
		if item.flameCore and item.flameColor then
			tile.BackgroundColor3 = Color3.new(1, 1, 1)
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new(item.flameCore, item.flameColor)
			g.Parent = tile
		else
			tileBlank(tile)
		end
	else
		tileBlank(tile)
	end
end

return ItemArt
