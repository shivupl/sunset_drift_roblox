--!strict
-- The Starter pack's pictures in the store: its real car as it comes (UI/OwnCar)
-- standing in the pack's own dunes, changing as it stands there: every couple of
-- seconds it is in other body mods, one fading over the other (the owner,
-- 2026-12-31: "make the caprice for the starter", "make some cool animation to
-- indicate all the customizations you can make to the caprice with the mods").
-- Drawn and not photographed, as the Kamri Lux was before it: the car follows
-- the pack by itself, and the place is one painting with no car in it.
--
-- `cut`: which picture it is: TODAY's banner, the panel that opens into, a
-- PASSES card, the showroom's small button. The banner is a painting as it is;
-- the others take the dunes out of one, on the cut's own slant and at the height
-- the car stands at there, with the sky and the sand drawn on above and below.
-- (Mocked up over the paintings first, 2027-01-01.)
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ModShow = require(Shared:WaitForChild("ModShow"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local OwnCar = require(UI:WaitForChild("OwnCar"))

local PackCar = {}

-- The two paintings: where their flat sand begins and what of them is taken
-- (shares of the height; gone by the line the flat sand begins at, which was a
-- hard edge behind the car), and their sky's colours from the top (read off them).
type Key = { at: number, color: Color3 }
type Painting = { size: Vector2, sand: number, from: number, to: number, soft: { number }, sky: { Key } }
local PAINTINGS: { [string]: Painting } = {
	banner = { size = Make.art.todayBannerSize, sand = 0.755, from = 0, to = 0.765, soft = { 0.05, 0.6 }, sky = { { at = 0, color = Color3.fromRGB(246, 150, 116) } } },
	panel = {
		size = Make.art.todaySetSize,
		sand = 0.755,
		from = 0.24,
		to = 0.765,
		soft = { 0.31, 0.62 },
		sky = { { at = 0.02, color = Color3.fromRGB(196, 119, 142) }, { at = 0.1, color = Color3.fromRGB(218, 129, 137) }, { at = 0.2, color = Color3.fromRGB(239, 138, 131) }, { at = 0.3, color = Color3.fromRGB(250, 145, 121) } },
	},
}
local SAND = Color3.fromRGB(212, 148, 151)
-- The last of the dusk over it: clear in the sky, this much at the sand's edge
-- and at the foot, so the car and its lamps are what is bright and words read.
local DUSK = { color = Color3.fromRGB(38, 22, 52), sky = 0.3, mid = { 0.6, 0.42 }, sand = 0.52, foot = 0.8 }
-- The car's own painting (until it is drawn) in that light.
local SHADE = Color3.fromRGB(204, 180, 194)

-- Each cut: its painting, where the sand begins on it (nil: the painting whole),
-- the car's middle and feet and the box it is fitted in (shares of the cut), and
-- whether it changes there (the small button is too small to read it, the opened
-- panel has its list to say it).
type Cut = { painting: string, size: Vector2, mask: string, sand: number?, x: number, foot: number, w: number, h: number, turns: boolean }
local CUTS: { [string]: Cut } = {
	banner = { painting = "banner", size = Make.art.todayBannerSize, mask = Make.art.todayBannerMask, x = 0.68, foot = 0.95, w = 0.5, h = 0.84, turns = true },
	panel = { painting = "banner", size = Make.art.todaySetSize, mask = Make.art.todaySetMask, sand = 0.37, x = 0.53, foot = 0.475, w = 0.62, h = 0.41, turns = false },
	card = { painting = "panel", size = Make.art.packCardSize, mask = Make.art.packCardMask, sand = 0.52, x = 0.5, foot = 0.665, w = 0.8, h = 0.46, turns = true },
	tab = { painting = "banner", size = Make.art.packTabSize, mask = Make.art.packTabMask, sand = 0.7, x = 0.72, foot = 0.95, w = 0.5, h = 0.84, turns = false },
}
-- A look stays this long and the next comes over it this fast, seconds.
local TURN = { hold = 1.9, fade = 0.55 }

export type Scene = { set: (on: boolean) -> () }

function PackCar.has(id: string): boolean
	return ModShow.of(id) ~= nil
end

local function gradient(o: GuiObject, colors: { Key }?, clear: { { number } }?)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	-- (Keys want to rise from 0 to 1: those above the picture are left out.)
	if colors then
		local keys: { ColorSequenceKeypoint } = {}
		local before = colors[1].color
		for _, c in colors do
			if c.at <= 0 then
				before = c.color
			elseif c.at < 1 then
				table.insert(keys, ColorSequenceKeypoint.new(c.at, c.color))
			end
		end
		table.insert(keys, 1, ColorSequenceKeypoint.new(0, before))
		table.insert(keys, ColorSequenceKeypoint.new(1, colors[#colors].color))
		g.Color = ColorSequence.new(keys)
	end
	if clear then
		local keys: { NumberSequenceKeypoint } = {}
		for _, c in clear do
			table.insert(keys, NumberSequenceKeypoint.new(math.clamp(c[1], 0, 1), c[2]))
		end
		g.Transparency = NumberSequence.new(keys)
	end
	g.Parent = o
end

-- The place with no car, filling `parent` in the shape of the cut.
local function place(parent: GuiObject, id: string, c: Cut)
	local p = PAINTINGS[c.painting]
	local image = Make.art.packPlace[id][c.painting]
	local function whole(name: string, picture: string, z: number, color: Color3?): ImageLabel
		local i = Make.image(parent, name, picture, color)
		i.Size = UDim2.fromScale(1, 1)
		i.ZIndex = z
		return i
	end
	local W, H = c.size.X, c.size.Y
	-- A height of the painting on the cut (shares of each).
	local scale, top = 1, 0
	if c.sand then
		-- (As wide between its slanted sides as the cut is.)
		scale = (W - Make.bannerLean(H)) / (p.size.X - Make.bannerLean(p.size.Y))
		top = c.sand * H - p.sand * scale * p.size.Y
	end
	local function on(y: number): number
		return (top + y * scale * p.size.Y) / H
	end
	if c.sand then
		local colors: { Key } = {}
		for _, k in p.sky do
			table.insert(colors, { at = on(k.at), color = k.color })
		end
		table.insert(colors, { at = on(p.soft[1]) + 0.01, color = p.sky[#p.sky].color })
		table.insert(colors, { at = on(p.soft[2]) - 0.05, color = SAND })
		table.insert(colors, { at = 1, color = SAND })
		gradient(whole("Sky", c.mask, 1, Color3.new(1, 1, 1)), colors)
		local dunes = Make.image(parent, "Dunes", image)
		dunes.ZIndex = 2
		dunes.ImageRectOffset = Vector2.new(0, p.from * p.size.Y)
		dunes.ImageRectSize = Vector2.new(p.size.X, (p.to - p.from) * p.size.Y)
		-- (Moved up or down, it is moved along the slant too.)
		dunes.Position = UDim2.fromScale(Make.bannerLean(H - top - scale * p.size.Y) / W, on(p.from))
		dunes.Size = UDim2.fromScale(scale * p.size.X / W, on(p.to) - on(p.from))
		local tall = p.to - p.from
		gradient(dunes, nil, { { 0, 1 }, { (p.soft[1] - p.from) / tall, 0 }, { (p.soft[2] - p.from) / tall, 0 }, { 1, 1 } })
	else
		whole("Dunes", image, 2)
	end
	gradient(whole("Dusk", c.mask, 3, DUSK.color), nil, {
		{ 0, 1 },
		{ math.clamp(on(DUSK.sky), 0.01, 0.9), 1 },
		{ math.clamp(on(DUSK.mid[1]), 0.02, 0.92), 1 - DUSK.mid[2] },
		{ math.clamp(on(p.sand), 0.03, 0.94), 1 - DUSK.sand },
		{ 1, 1 - DUSK.foot },
	})
end

-- The car alone in a box of its own (the purchase's sheet, the reveal): its
-- painting until it is drawn.
function PackCar.alone(parent: GuiObject, id: string)
	local art = Make.image(parent, "Painting", Make.art.packCar[id])
	art.ScaleType = Enum.ScaleType.Fit
	art.Size = UDim2.fromScale(1, 1)
	local box = Make.frame(parent, "Car")
	box.Size = UDim2.fromScale(1, 1)
	box.ZIndex = 2
	OwnCar.draw(box, OwnCar.pack(id), function(on: boolean)
		art.Visible = not on
	end, "page")
end

-- The whole picture in `parent`, which it fills: an ImageLabel in the cut's
-- shape, whose own ImageTransparency it goes by (a banner's pictures are faded one
-- into another that way). It changes only while `set` on.
function PackCar.scene(parent: ImageLabel, id: string, cut: string): Scene
	local c = CUTS[cut]
	place(parent, id, c)
	local show = ModShow.of(id)
	local carId = ShopConfig.packs[id].car
	local stand = Make.frame(parent, "Stand")
	stand.AnchorPoint = Vector2.new(0.5, 1)
	stand.Position = UDim2.fromScale(c.x, c.foot)
	stand.Size = UDim2.fromScale(c.w, c.h)
	stand.ZIndex = 4
	local painting = Make.image(stand, "Painting", Make.art.packCar[id], SHADE)
	painting.ScaleType = Enum.ScaleType.Fit
	painting.Size = UDim2.fromScale(1, 1)

	-- Every layer, how see-through it is by itself, and the look it is part of.
	type Turn = { box: Frame, ready: boolean, mix: NumberValue }
	local layers: { [any]: { clear: number, turn: Turn? } } = {}
	local function tone(turn: Turn?)
		local there = 1 - parent.ImageTransparency
		for image, l in layers do
			if not turn or l.turn == turn then
				image.ImageTransparency = 1 - (1 - l.clear) * there * (if l.turn then l.turn.mix.Value else 1)
			end
		end
	end
	local function layer(o: Instance, turn: Turn?)
		if o:IsA("ImageLabel") or o:IsA("ViewportFrame") then
			layers[o] = { clear = (o :: any).ImageTransparency, turn = turn }
			tone(turn)
		end
	end
	for _, o in parent:GetChildren() do
		layer(o)
	end
	layer(painting)
	parent:GetPropertyChangedSignal("ImageTransparency"):Connect(function()
		tone()
	end)

	local turns: { Turn } = {}
	local words: { string? } = { nil }
	local count = 1
	if show and c.turns and not Motion.calm() then
		for i, face in show.reel do
			words[i + 1] = ModShow.word(carId, face.set, face.stance)
			count = i + 1
		end
	end
	local function draw(i: number)
		local box = Make.frame(stand, "Car" .. i)
		box.Size = UDim2.fromScale(1, 1)
		box.ZIndex = 2
		box.Visible = i == 1
		local mix = Instance.new("NumberValue")
		mix.Value = 1
		mix.Parent = box
		local t: Turn = { box = box, ready = false, mix = mix }
		turns[i] = t
		mix.Changed:Connect(function()
			tone(t)
		end)
		-- (OwnCar lays the car in a few layers, again when its look changes.)
		box.ChildAdded:Connect(function(o: Instance)
			layer(o, t)
		end)
		box.ChildRemoved:Connect(function(o: Instance)
			layers[o] = nil
		end)
		OwnCar.draw(box, OwnCar.pack(id, words[i]), function(on: boolean)
			t.ready = on
			if i == 1 then
				painting.Visible = not on
			end
		end, "dusk")
	end
	draw(1)

	local run = 0
	local at = 1
	return {
		set = function(on: boolean)
			run += 1
			local mine = run
			if not on or count == 1 then
				return
			end
			task.spawn(function()
				while true do
					task.wait(TURN.hold)
					if run ~= mine or not parent:IsDescendantOf(game) then
						return
					end
					local cam = workspace.CurrentCamera
					local x = parent.AbsolutePosition.X
					-- (A page waiting at the side of the store's track rests.)
					if not cam or x + parent.AbsoluteSize.X <= 0 or x >= cam.ViewportSize.X or not turns[1].ready then
						continue
					end
					-- (Each look is drawn as its turn comes: a frame of 20 to 50 ms on a
					-- Mac, and all of them as the store opened made one long hitch.)
					local new, old = turns[at % count + 1], turns[at]
					if not new then
						draw(at % count + 1)
						continue
					elseif not new.ready then
						continue
					end
					at = at % count + 1
					-- The new one over the old, which goes once it is covered.
					old.box.ZIndex, new.box.ZIndex = 2, 3
					new.mix.Value = 0
					new.box.Visible = true
					TweenService:Create(new.mix, TweenInfo.new(TURN.fade, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Value = 1 }):Play()
					task.wait(TURN.fade + 0.05)
					new.mix.Value = 1
					old.box.Visible = false
				end
			end)
		end,
	}
end

return PackCar
