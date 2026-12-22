--!strict
-- A thing a pack holds, with its picture and its name always on it (the
-- owner, 2026-12-22, of the pictures alone: "make the things u get more
-- obvious without having to click each item to see the name of what it is.
-- if its exclusive make sure its very obvious and has a way way way nicer
-- unique effect than just that shine pass animation"; and "you dont have to
-- follow to a tea the rest of the slanted format").
--   card   the showroom's: the picture over its name
--   grid   the store's: small ones side by side, the picture beside the name
--   cell, row, medal: the showroom's other looks (the owner choosing): the
--          picture over its name on a shared tray; a line of a list; a coin
-- What only the pack has is not the dark card with a gold line but a thing
-- of its own, the gold foil: the ground is foil whose light rolls over it
-- all the time, violet and rose at its edges as a hologram's; a bright point
-- runs round its rim; on a card, rays turn behind the thing, which floats,
-- a warm light breathes round the card, and a gold plate on its head says
-- ONLY and the pack's name. Under Reduce Motion it all stands still.
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Shine = require(UI:WaitForChild("Shine"))
local ItemPicture = require(script.Parent:WaitForChild("ItemPicture"))

local Prize = {}

-- `mark`: a word as its picture, or over it ("2x" on the coin).
export type Thing = { key: string, name: string, picture: ItemPicture.Picture?, image: string?, mark: string?, only: boolean }
export type Card = {
	root: TextButton,
	-- Filled: until then the card stands empty. `quiet`: at once.
	light: (quiet: boolean?) -> (),
	pick: (on: boolean) -> (),
}

local WHITE = Color3.new(1, 1, 1)
local function key(at: number, hex: string): ColorSequenceKeypoint
	return ColorSequenceKeypoint.new(at, Color3.fromHex(hex))
end
local FOIL = {
	-- The ground, corner to corner: night violet, copper, gold, its white
	-- heat, rose, violet.
	ground = ColorSequence.new({ key(0, "#3B1D52"), key(0.2, "#8E4A2C"), key(0.42, "#E8B86D"), key(0.52, "#FFF3CF"), key(0.62, "#F0B45E"), key(0.82, "#B4507A"), key(1, "#3B1D52") }),
	-- A small one's, brighter: dark words stand on it.
	small = ColorSequence.new({ key(0, "#D9974A"), key(0.3, "#F2CB84"), key(0.5, "#FFF6DC"), key(0.7, "#F2C274"), key(1, "#E39A78") }),
	-- The rim: gold with one bright point in it.
	rim = ColorSequence.new({ key(0, "#9A6A2A"), key(0.4, "#E8B86D"), key(0.5, "#FFFFFF"), key(0.6, "#E8B86D"), key(1, "#9A6A2A") }),
	turn = 35,
	-- How far its light rolls (of the card), and one way's seconds.
	roll = 0.42, seconds = 2.6,
	rimSeconds = 2.8,
}
local INK = Color3.fromHex("#2A1606")
-- A card, as shares of its height.
local K = {
	art = 0.5, artY = 0.36, only = 0.58, onlyY = 0.39, -- the picture and its middle
	name = 0.335, -- the name's band at the foot
	plate = 0.17, plateMin = 12, -- the ONLY plate
	rays = 0.62, rayAlpha = 0.45, raySeconds = 14,
	halo = 1.7, haloBright = 0.35, haloDim = 0.75,
	float = 0.035, floatSeconds = 1.5, tilt = 3,
	pop = 0.6,
}
-- A small one, of its height; `artW`: its picture at most, of its width.
local G = { art = 0.8, artW = 0.28, pad = 0.12 }
-- A capital's width, of its size (measured in Studio: 0.36 to 0.49).
local EM = 0.49

-- For ever, one way round.
local function round(o: Instance, seconds: number, goal: { [string]: any })
	if not Motion.calm() then
		TweenService:Create(o, TweenInfo.new(seconds, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), goal):Play()
	end
end

-- The foil on `o` (white), its light rolling.
local function foil(o: GuiObject, colors: ColorSequence)
	local g = Instance.new("UIGradient")
	g.Name = "Foil"
	g.Color = colors
	g.Rotation = FOIL.turn
	g.Offset = Vector2.new(-FOIL.roll, 0)
	g.Parent = o
	Shine.sway(g, FOIL.seconds, { Offset = Vector2.new(FOIL.roll, 0) })
end

local function rim(o: GuiObject, thick: number)
	local s = Make.stroke(o, WHITE, thick, 0)
	local g = Instance.new("UIGradient")
	g.Color = FOIL.rim
	g.Parent = s
	round(g, FOIL.rimSeconds, { Rotation = 360 })
	return s
end

-- The gold plate that says it: ONLY IN VIP. As wide as its words.
function Prize.plate(parent: Instance, text: string, h: number): Frame
	local f = Make.frame(parent, "Only", WHITE, 0)
	Make.corner(f, math.max(3, math.floor(h * 0.22)))
	foil(f, FOIL.small)
	Make.stroke(f, INK, 1, 0.35)
	local word = Make.text(f, "Word", text, Theme.type.hero, INK)
	word.TextSize = math.floor(h * 0.76)
	word.TextTruncate = Enum.TextTruncate.None
	word.TextXAlignment = Enum.TextXAlignment.Center
	word.Size = UDim2.fromScale(1, 1)
	word.ZIndex = 2
	f.Size = UDim2.fromOffset(math.ceil(#text * h * 0.76 * EM + h * 0.9), h)
	return f
end

-- The largest size at which every name stands in `w` by `h`, on one line or
-- on two, whichever is the larger for it.
function Prize.textSize(things: { Thing }, w: number, h: number): number
	local size = h
	for _, t in things do
		local words = string.split(t.name, " ")
		local one = math.min(h * 0.8, w / #t.name / EM)
		local two = 0
		for cut = 1, #words - 1 do
			local long = math.max(#table.concat(words, " ", 1, cut), #table.concat(words, " ", cut + 1))
			two = math.max(two, math.min(h / 2.05, w / long / EM))
		end
		size = math.min(size, math.max(one, two))
	end
	return math.max(7, math.floor(size))
end

local function drawn(art: Frame, t: Thing, markSize: number, ink: Color3)
	if t.picture then
		ItemPicture.paint(art, t.picture)
	elseif t.image then
		local im = Make.image(art, "Image", t.image)
		im.ScaleType = Enum.ScaleType.Fit
		im.AnchorPoint = Vector2.new(0.5, 0.5)
		im.Position = UDim2.fromScale(0.5, 0.5)
		-- (A car is long: it may fill the card's sides.)
		im.Size = if t.key == "car" then UDim2.fromScale(1.5, 1.2) else UDim2.fromScale(1, 1)
	end
	local mark = t.mark
	if mark then
		local word = Make.text(art, "Mark", mark, Theme.type.numberBig, if t.image then WHITE else ink)
		word.TextSize = math.floor(markSize)
		word.TextXAlignment = Enum.TextXAlignment.Center
		word.TextTruncate = Enum.TextTruncate.None
		word.AnchorPoint = Vector2.new(0.5, 0.5)
		word.Position = UDim2.fromScale(0.5, 0.5)
		word.Size = UDim2.fromScale(2, 1)
		word.ZIndex = 5
		if t.image then
			Make.stroke(word, Theme.color.ground, 2, 0.1).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		end
	end
end

local function named(parent: Instance, text: string, size: number, color: Color3): TextLabel
	local l = Make.text(parent, "Name", text, Theme.type.label, color)
	l.TextSize = size
	l.TextWrapped = true
	l.TextTruncate = Enum.TextTruncate.None
	l.LineHeight = 0.92
	return l
end

-- A showroom's card, placed by its middle.
function Prize.card(parent: Instance?, t: Thing, w: number, h: number, textSize: number, only: string, tap: () -> ()): Card
	local root = Instance.new("TextButton")
	root.Name = "Prize_" .. t.key
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	root.Parent = parent
	local press = Make.scale(root)

	local body = Make.frame(root, "Body", Theme.color.block, 0.15)
	body.Size = UDim2.fromScale(1, 1)
	body.ZIndex = 2
	Make.corner(body, Theme.radius.md)
	local edge = Make.stroke(body, Theme.color.line, 1, 0.5)
	local inside = Make.frame(root, "Inside")
	inside.AnchorPoint = Vector2.new(0.5, 0.5)
	inside.Position = UDim2.fromScale(0.5, 0.5)
	inside.Size = UDim2.fromScale(1, 1)
	inside.Visible = false
	inside.ZIndex = 3
	local scale = Make.scale(inside)

	-- The card's face: the foil, or the dark.
	local bandH = math.floor(h * K.name)
	local lit = false
	local function fill()
		local face = Make.frame(inside, "Face", WHITE, 0)
		face.Size = UDim2.fromScale(1, 1)
		face.ClipsDescendants = true
		face.ZIndex = 2
		Make.corner(face, Theme.radius.md)
		local art = Make.frame(inside, "Art")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.ZIndex = 4
		if t.only then
			local halo = Make.image(inside, "Halo", Make.art.glow, Shine.WARM, K.haloBright)
			halo.AnchorPoint = Vector2.new(0.5, 0.5)
			halo.Position = UDim2.fromScale(0.5, 0.5)
			halo.Size = UDim2.fromScale(K.halo, K.halo)
			Shine.sway(halo, 1.6, { ImageTransparency = K.haloDim })
			foil(face, FOIL.ground)
			Shine.burst(face, w / 2, h * K.onlyY, h * K.rays, 4, K.rayAlpha, K.raySeconds)
			rim(face, 2.5)
			local side = h * K.only
			art.Position = UDim2.fromScale(0.5, K.onlyY)
			art.Size = UDim2.fromOffset(side, side)
			local drop = Make.image(art, "Drop", Make.art.spot, Color3.new(0, 0, 0), 0.35)
			drop.AnchorPoint = Vector2.new(0.5, 0.5)
			drop.Position = UDim2.fromScale(0.5, 0.86)
			drop.Size = UDim2.fromScale(1, 0.34)
			drop.ZIndex = 0
			drawn(art, t, math.min(h * 0.36, w / (math.max(#(t.mark or ""), 1) * EM)), INK)
			if not Motion.calm() then
				art.Position = UDim2.fromScale(0.5, K.onlyY + K.float / 2)
				art.Rotation = -K.tilt
				-- (Each at its own pace: in step they read as one machine.)
				local pace = K.floatSeconds * (0.9 + 0.25 * math.random())
				Shine.sway(art, pace, { Position = UDim2.fromScale(0.5, K.onlyY - K.float / 2), Rotation = K.tilt })
			end
			local plate = Prize.plate(inside, only, math.max(K.plateMin, math.floor(h * K.plate)))
			plate.AnchorPoint = Vector2.new(0.5, 0.5)
			plate.Position = UDim2.fromScale(0.5, 0)
			plate.ZIndex = 6
		else
			local g = Instance.new("UIGradient")
			g.Rotation = 90
			g.Color = ColorSequence.new(Theme.color.panelHi, Theme.color.block)
			g.Parent = face
			Make.stroke(face, Theme.color.line, 1, 0.1)
			art.Position = UDim2.fromScale(0.5, K.artY)
			art.Size = UDim2.fromOffset(h * K.art, h * K.art)
			drawn(art, t, h * 0.24, Theme.color.gold)
		end
		-- The name, on its own dark band so it reads on the foil too.
		local band = Make.frame(face, "Band", Theme.color.ground, if t.only then 0.12 else 1)
		band.AnchorPoint = Vector2.new(0, 1)
		band.Position = UDim2.fromScale(0, 1)
		band.Size = UDim2.new(1, 0, 0, bandH)
		band.ZIndex = 3
		Make.corner(band, Theme.radius.md)
		local name = named(inside, t.name, textSize, if t.only then Color3.fromHex("#FFE2A6") else Theme.color.text)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.AnchorPoint = Vector2.new(0.5, 1)
		name.Position = UDim2.fromScale(0.5, 1)
		name.Size = UDim2.new(1, -4, 0, bandH)
		name.ZIndex = 5
	end

	root.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Motion.press(press, true)
		end
	end)
	root.InputEnded:Connect(function()
		Motion.press(press, false)
	end)
	root.Activated:Connect(tap)

	return {
		root = root,
		light = function(quiet: boolean?)
			if lit then
				return
			end
			lit = true
			fill()
			inside.Visible = true
			if not quiet and not Motion.calm() then
				scale.Scale = if t.only then K.pop * 0.7 else K.pop
				Motion.play(scale, Theme.motion.pop, { Scale = 1 })
			end
		end,
		pick = function(on: boolean)
			edge.Color = if on then Theme.color.text else Theme.color.line
			edge.Transparency = if on then 0 else 0.5
			edge.Thickness = if on then 3 else 1
		end,
	}
end

-- What the three plainer looks share: the button, its press, and the inside
-- that comes in as the part goes on.
local function piece(parent: Instance?, t: Thing, w: number, h: number, tap: () -> ()): (TextButton, Frame, UIScale)
	local root = Instance.new("TextButton")
	root.Name = "Prize_" .. t.key
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.Size = UDim2.fromOffset(w, h)
	root.Parent = parent
	local press = Make.scale(root)
	local inside = Make.frame(root, "Inside")
	inside.AnchorPoint = Vector2.new(0.5, 0.5)
	inside.Position = UDim2.fromScale(0.5, 0.5)
	inside.Size = UDim2.fromScale(1, 1)
	inside.Visible = false
	inside.ZIndex = 3
	local scale = Make.scale(inside)
	root.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Motion.press(press, true)
		end
	end)
	root.InputEnded:Connect(function()
		Motion.press(press, false)
	end)
	root.Activated:Connect(tap)
	return root, inside, scale
end

local function lights(inside: Frame, scale: UIScale): (quiet: boolean?) -> ()
	return function(quiet: boolean?)
		if inside.Visible then
			return
		end
		inside.Visible = true
		if not quiet and not Motion.calm() then
			scale.Scale = K.pop
			Motion.play(scale, Theme.motion.pop, { Scale = 1 })
		end
	end
end

local GOLD_INK = Color3.fromHex("#FFE2A6")

-- On a tray: the picture over its name, no box of its own; picked, a light
-- ground and a gold foot.
function Prize.cell(parent: Instance?, t: Thing, w: number, h: number, textSize: number, tap: () -> ()): Card
	local root, inside, scale = piece(parent, t, w, h, tap)
	local lit = Make.frame(root, "Lit", Theme.color.text, 0.86)
	lit.Size = UDim2.fromScale(1, 1)
	lit.Visible = false
	Make.corner(lit, Theme.radius.sm)
	local under = Make.frame(lit, "Foot", Theme.color.gold, 0)
	under.AnchorPoint = Vector2.new(0.5, 1)
	under.Position = UDim2.fromScale(0.5, 1)
	under.Size = UDim2.new(0.5, 0, 0, 3)
	local art = Make.frame(inside, "Art")
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.36)
	art.Size = UDim2.fromOffset(h * 0.52, h * 0.52)
	drawn(art, t, math.min(h * 0.3, w / (math.max(#(t.mark or ""), 1) * EM)), Theme.color.gold)
	local name = named(inside, t.name, textSize, if t.only then GOLD_INK else Theme.color.text)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.AnchorPoint = Vector2.new(0.5, 1)
	name.Position = UDim2.fromScale(0.5, 0.97)
	name.Size = UDim2.new(1, -4, 0.34, 0)
	return {
		root = root,
		light = lights(inside, scale),
		pick = function(on: boolean)
			lit.Visible = on
		end,
	}
end

-- A list's line: the picture, then the name; the foil on what only the pack
-- has.
function Prize.row(parent: Instance?, t: Thing, w: number, h: number, textSize: number, tap: () -> ()): Card
	local root, inside, scale = piece(parent, t, w, h, tap)
	local back = Make.frame(root, "Back", Theme.color.block, 0.15)
	back.Size = UDim2.fromScale(1, 1)
	Make.corner(back, Theme.radius.sm)
	local face = Make.frame(inside, "Face", if t.only then WHITE else Theme.color.block, if t.only then 0 else 0.05)
	face.Size = UDim2.fromScale(1, 1)
	Make.corner(face, Theme.radius.sm)
	if t.only then
		foil(face, FOIL.small)
		rim(face, 1.5)
	end
	local edge = Make.stroke(back, Theme.color.line, 1, 0.4)
	local side = h * 0.84
	local art = Make.frame(inside, "Art")
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromOffset(h * 0.72, h / 2)
	art.Size = UDim2.fromOffset(side, side)
	art.ZIndex = 2
	drawn(art, t, side / math.max(#(t.mark or "") * EM, 1.2), if t.only then INK else Theme.color.gold)
	local image = art:FindFirstChild("Image")
	if t.key == "car" and image and image:IsA("GuiObject") then
		image.Size = UDim2.fromScale(1.3, 1.2)
	end
	local name = named(inside, t.name, textSize, if t.only then INK else Theme.color.text)
	name.Position = UDim2.fromOffset(h * 1.36, 0)
	name.Size = UDim2.new(1, -h * 1.36 - 6, 1, 0)
	name.ZIndex = 2
	return {
		root = root,
		light = lights(inside, scale),
		pick = function(on: boolean)
			edge.Color = if on then Theme.color.text else Theme.color.line
			edge.Transparency = if on then 0 else 0.4
			edge.Thickness = if on then 3 else 1
		end,
	}
end

-- A coin, `h` of it the disc and the name under: gold foil struck with rays
-- for what only the pack has, dark for the rest.
function Prize.medal(parent: Instance?, t: Thing, w: number, h: number, textSize: number, tap: () -> ()): Card
	local root, inside, scale = piece(parent, t, w, h, tap)
	local d = math.floor(math.min(h * 0.68, w * 0.96))
	local function disc(on: GuiObject, name: string, color: Color3, clear: number): Frame
		local f = Make.frame(on, name, color, clear)
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.Position = UDim2.fromScale(0.5, 0)
		f.Size = UDim2.fromOffset(d, d)
		Make.corner(f, Theme.radius.pill)
		return f
	end
	local seat = disc(root, "Seat", Theme.color.block, 0.3)
	local edge = Make.stroke(seat, Theme.color.line, 1, 0.3)
	local face = disc(inside, "Face", if t.only then WHITE else Theme.color.block, 0)
	face.ClipsDescendants = true
	if t.only then
		foil(face, FOIL.ground)
		Shine.burst(face, d / 2, d / 2, d * 0.62, 2, K.rayAlpha, K.raySeconds)
		rim(face, 3)
	else
		Make.stroke(face, Theme.color.gold, 1, 0.55)
	end
	local art = Make.frame(inside, "Art")
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.new(0.5, 0, 0, d / 2)
	art.Size = UDim2.fromOffset(d * 0.62, d * 0.62)
	art.ZIndex = 4
	drawn(art, t, d * 0.8 / math.max(#(t.mark or "") * EM, 1.6), if t.only then INK else Theme.color.gold)
	local name = named(inside, t.name, textSize, if t.only then GOLD_INK else Theme.color.text)
	name.TextXAlignment = Enum.TextXAlignment.Center
	name.TextYAlignment = Enum.TextYAlignment.Top
	-- (Clear of the picked one's ring, 5 px outside the disc.)
	name.Position = UDim2.fromOffset(0, d + 7)
	name.Size = UDim2.new(1, 0, 1, -d - 7)
	name.ZIndex = 5
	Make.stroke(name, Theme.color.ground, 1.5, 0.4).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	return {
		root = root,
		light = lights(inside, scale),
		pick = function(on: boolean)
			edge.Color = if on then Theme.color.text else Theme.color.line
			edge.Transparency = if on then 0 else 0.3
			edge.Thickness = if on then 5 else 1
		end,
	}
end

-- Small ones, `cols` across, in reading order: `cell` tall, `gap` apart.
-- Returns the frame, whose height is theirs.
function Prize.grid(parent: Instance, things: { Thing }, w: number, cols: number, cell: number, gap: number): Frame
	local rows = math.ceil(#things / cols)
	local root = Make.frame(parent, "Prizes")
	root.Size = UDim2.fromOffset(w, rows * cell + (rows - 1) * gap)
	local cw = math.floor((w - (cols - 1) * gap) / cols)
	local pad = math.floor(cell * G.pad)
	local side = math.floor(math.min(cell * G.art, cw * G.artW))
	local textX = side + 2 * pad
	local textW = cw - textX - pad
	local size = Prize.textSize(things, textW, cell * 0.92)
	for i, t in things do
		local c = Make.frame(root, "Prize_" .. t.key, if t.only then WHITE else Theme.color.block, if t.only then 0 else 0.12)
		c.Position = UDim2.fromOffset(((i - 1) % cols) * (cw + gap), ((i - 1) // cols) * (cell + gap))
		-- (One left over at the foot takes the whole row.)
		c.Size = UDim2.fromOffset(if cols == 2 and i == #things and i % 2 == 1 then w else cw, cell)
		Make.corner(c, Theme.radius.sm)
		if t.only then
			foil(c, FOIL.small)
			rim(c, 1.5)
		else
			Make.stroke(c, Theme.color.line, 1, 0.3)
		end
		local art = Make.frame(c, "Art")
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromOffset(pad + side / 2, cell / 2)
		art.Size = UDim2.fromOffset(side, side)
		art.ZIndex = 2
		drawn(art, t, side / math.max(#(t.mark or "") * EM, 1), INK)
		local image = art:FindFirstChild("Image")
		if t.key == "car" and image and image:IsA("GuiObject") then
			image.Size = UDim2.fromScale(1.12, 1.12)
		end
		local name = named(c, t.name, size, if t.only then INK else Theme.color.text)
		name.Position = UDim2.fromOffset(textX, 0)
		name.Size = UDim2.new(0, textW, 1, 0)
		name.ZIndex = 2
	end
	return root
end

return Prize
