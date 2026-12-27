--!strict
-- The garage menu's two buttons that stand out from the rest, MODS and MY
-- CARS (the owner, 2026-12-28: "make the mods panel and my cars panel each
-- stand out uniquely but not too much ... mods should stand out a tiny bit
-- more", then of the looks on the artifact "these all look solid implement
-- them all in game for me to chose from"). Named as on the artifact:
--   MODS     A the front end of the car on the turntable, B warm ground,
--            C a workshop stripe, D that car's front bumper by itself,
--            E the bumper on the warm ground
--   MY CARS  1 a painting of that car, 2 sand gold words, 3 a roller door's
--            slats, 4 up to three of the player's cars together
-- and TODAY, as each was. While the owner chooses, two chips beside REV walk
-- them (LocalPlayer attributes `ModsButton`, `CarsButton`); then the chips and
-- the looks not picked go.
--
-- The button's own code paints it first, picked or not; `dress` lays the look
-- over that. The page showing keeps the picked orange, so a look's own ground,
-- edge, stripe and slats are away then; its pictures stay.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarLook = require(Shared:WaitForChild("CarLook"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))

local TabLook = {}

export type Which = "mods" | "cars"
-- The first of each is what a player starts on.
local WALK: { [Which]: { string } } = {
	mods = { "E", "A", "B", "C", "D", "TODAY" },
	cars = { "1", "2", "3", "4", "TODAY" },
}
local ATTRIBUTE: { [Which]: string } = { mods = "ModsButton", cars = "CarsButton" }

local TODAY = "TODAY"
local GOLD = Theme.color.gold
local EMBER = Color3.fromRGB(255, 168, 88) -- B and E: the icon and the edge
local WARM: Theme.Raised = {
	top = Color3.fromRGB(118, 50, 40), foot = Color3.fromRGB(66, 27, 42), turn = 90,
	lip = Color3.fromRGB(34, 13, 22), ink = Theme.color.text,
}
local EDGE = 0.45 -- the thin edge's see-through
-- Reference pixels, on a phone and in a PC's column.
local STRIPE = { h = 7, step = 13, bar = 6, ground = Color3.fromRGB(22, 16, 28), up = 3 }
local SLAT = { step = 8, dark = Color3.fromRGB(8, 4, 13), light = Color3.fromRGB(255, 244, 232) }
-- One car: `w` wide, `right` of the button's right end. Three: each `step`
-- further left than the one before it, `y` from the middle, the front one first.
local ONE = { phone = { w = 60, right = 8 }, pc = { w = 52, right = 6 } }
local ROW = {
	phone = { w = 42, right = 7, step = 16, y = { 5, 2, -4 } },
	pc = { w = 33, right = 5, step = 8, y = { 6, 1, -5 } },
}
local ROOM = 8 -- between the word and the cars on a phone

function TabLook.now(which: Which): string
	local v = Players.LocalPlayer:GetAttribute(ATTRIBUTE[which])
	return if typeof(v) == "string" and table.find(WALK[which], v) then v else WALK[which][1]
end

function TabLook.next(which: Which)
	local walk = WALK[which]
	Players.LocalPlayer:SetAttribute(ATTRIBUTE[which], walk[(table.find(walk, TabLook.now(which)) or 0) % #walk + 1])
end

function TabLook.changed(which: Which, f: () -> ()): RBXScriptConnection
	return Players.LocalPlayer:GetAttributeChangedSignal(ATTRIBUTE[which]):Connect(f)
end

-- MODS stands on a block of its own (a PC's plain rows have none).
function TabLook.raised(): boolean
	return TabLook.now("mods") ~= TODAY
end

-- `showing`: the car on the turntable, its model once built, and its look now.
export type Showing = () -> (string, Model?, CarLook.Look)
export type Host = {
	button: GuiObject,
	face: Frame,
	lip: Frame,
	fade: UIGradient,
	icon: ImageLabel,
	word: TextLabel,
	phone: boolean,
	-- C: the icon and the word this much higher; MY CARS on a phone: this
	-- much room at the right end.
	lift: ((by: number) -> ())?,
	room: ((w: number?) -> ())?,
}

local function edge(face: Frame, color: Color3): UIStroke
	local s = Instance.new("UIStroke")
	s.Name = "Edge"
	s.Color = color
	s.Transparency = EDGE
	s.Parent = face
	return s
end

-- Over the face and under the words, as large as the face.
local function sheet(h: Host, class: "Frame" | "CanvasGroup"): GuiObject
	local g: GuiObject = if class == "Frame" then Instance.new("Frame") else Instance.new("CanvasGroup")
	g.Name = "Look"
	g.BackgroundTransparency = 1
	g.BorderSizePixel = 0
	-- (A phone's face is the button's own size; a PC row's stops a lip short.)
	g.Size = UDim2.new(1, 0, 1, if h.face.Parent == h.button then 0 else -Theme.raisedLift)
	g.ZIndex = if h.face.Parent == h.button then 0 else 1
	return g
end

------------------------------------------------------------------------
-- MODS.
------------------------------------------------------------------------

local function stripe(h: Host): GuiObject
	local g = sheet(h, "CanvasGroup")
	Make.corner(g, Theme.radius.md)
	local band = Make.frame(g, "Band", STRIPE.ground, 0)
	band.AnchorPoint = Vector2.new(0, 1)
	band.Position = UDim2.fromScale(0, 1)
	band.Size = UDim2.new(1, 0, 0, STRIPE.h)
	-- (As wide as a PC's column: what is past the button is cut.)
	for i = 0, 14 do
		local bar = Make.frame(band, "Bar", GOLD, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.new(0, i * STRIPE.step, 0.5, 0)
		bar.Size = UDim2.fromOffset(STRIPE.bar * 0.72, STRIPE.h * 2.2)
		bar.Rotation = 45
	end
	return g
end

local function melt(port: GuiObject, turn: number, keys: { { number } })
	local points = {}
	for _, k in keys do
		table.insert(points, NumberSequenceKeypoint.new(k[1], k[2]))
	end
	local g = Instance.new("UIGradient")
	g.Rotation = turn
	g.Transparency = NumberSequence.new(points)
	g.Parent = port
end

-- The car in the button, drawn again when it or its paint changes. A picture
-- that cannot be drawn yet (the car is still being built) is asked for again.
local SETTLE, WAIT, TRIES = 0.3, 0.75, 40
local function portrait(into: GuiObject, showing: Showing, draw: (Frame, string, () -> (Model?, CarLook.Look)) -> (), dress: (GuiObject) -> ()): () -> ()
	local asked = ""
	local turn = 0
	local shown: Frame? = nil
	return function()
		local id, _, look = showing()
		local key = ModPicture.lookKey(id, look)
		if key == asked then
			return
		end
		asked = key
		turn += 1
		local mine = turn
		task.spawn(function()
			task.wait(SETTLE)
			for _ = 1, TRIES do
				if turn ~= mine or not into.Parent then
					return
				end
				local box = Instance.new("Frame")
				box.Name = "Car"
				box.BackgroundTransparency = 1
				box.Size = UDim2.fromScale(1, 1)
				box.Parent = into
				draw(box, id, function()
					local _, model, now = showing()
					return model, now
				end)
				local t = 0
				while t < WAIT and #box:GetChildren() == 0 do
					t += task.wait()
				end
				local port = box:FindFirstChildWhichIsA("ViewportFrame")
				if port and turn == mine then
					dress(port)
					local old = shown
					shown = box
					if old then
						old:Destroy()
					end
					return
				end
				box:Destroy()
			end
		end)
	end
end

-- Returns what to call after each painting of the button.
function TabLook.mods(h: Host, showing: Showing?): (on: boolean) -> ()
	local built: string? = nil
	local made: { Instance } = {}
	local plain: { GuiObject } = {} -- away while the page shows
	local line: UIStroke? = nil
	local redraw: (() -> ())? = nil
	local function build(look: string)
		for _, m in made do
			m:Destroy()
		end
		table.clear(made)
		table.clear(plain)
		line, redraw = nil, nil
		h.icon.Visible = true
		local lift = h.lift
		if lift then
			lift(if look == "C" then STRIPE.up else 0)
		end
		if look == "B" or look == "E" then
			local s = edge(h.face, EMBER)
			line = s
			table.insert(made, s)
		end
		if look == "C" then
			local g = stripe(h)
			g.Parent = h.button
			table.insert(made, g)
			table.insert(plain, g)
		elseif showing and (look == "A" or look == "D" or look == "E") then
			local g = sheet(h, "Frame")
			local box = Make.frame(g, "Picture")
			local phone = h.phone
			-- (On a phone the picture stands where the icon was.)
			h.icon.Visible = not phone
			if look == "A" then
				box.Size = if phone then UDim2.new(1, 0, 1, -16) else UDim2.new(0, 100, 1, 0)
				box.Position = if phone then UDim2.new() else UDim2.new(1, -100, 0, 0)
				redraw = portrait(box, showing, ModPicture.nose, function(port)
					if phone then
						melt(port, 90, { { 0, 0 }, { 0.5, 0.05 }, { 0.95, 1 }, { 1, 1 } })
					else
						melt(port, 0, { { 0, 1 }, { 0.16, 1 }, { 0.5, 0.05 }, { 1, 0 } })
					end
				end)
			else
				box.Size = if phone then UDim2.new(1, -8, 1, -24) else UDim2.new(0, 62, 1, -6)
				box.Position = if phone then UDim2.fromOffset(4, 4) else UDim2.new(1, -69, 0, 3)
				redraw = portrait(box, showing, ModPicture.bumper, function() end)
			end
			g.Parent = h.button
			table.insert(made, g)
		end
		built = look
	end
	return function(on: boolean)
		local look = TabLook.now("mods")
		if look ~= built then
			build(look)
		end
		if redraw then
			redraw()
		end
		if line then
			line.Enabled = not on
		end
		for _, p in plain do
			p.Visible = not on
		end
		if on or look == TODAY then
			return
		end
		if look == "B" or look == "E" then
			h.face.BackgroundColor3 = Color3.new(1, 1, 1)
			h.fade.Color = ColorSequence.new(WARM.top, WARM.foot)
			h.fade.Rotation = WARM.turn
			h.lip.BackgroundColor3 = WARM.lip
			h.icon.ImageColor3 = EMBER
		elseif look == "C" then
			h.icon.ImageColor3 = GOLD
		end
	end
end

------------------------------------------------------------------------
-- MY CARS.
------------------------------------------------------------------------

local function slats(h: Host, tall: number): GuiObject
	local g = sheet(h, "Frame")
	for y = SLAT.step, tall - 7, SLAT.step do
		for i, c in { SLAT.dark, SLAT.light } do
			local l = Make.frame(g, "Slat", c, if i == 1 then 0.2 else 0.86)
			l.Position = UDim2.fromOffset(1, if i == 1 then y else y + 2)
			l.Size = UDim2.new(1, -2, 0, if i == 1 then 2 else 1)
		end
	end
	return g
end

-- `owned`: the player's cars, the best first. `own`: it wears a colour of the
-- COLOR button's, whose words keep that colour's ink.
function TabLook.cars(h: Host, tall: number, showing: Showing?, owned: (() -> { string })?): (on: boolean, own: boolean) -> ()
	local built = ""
	local made: { Instance } = {}
	local line: UIStroke? = nil
	local door: GuiObject? = nil
	local function build(look: string, cars: { string })
		for _, m in made do
			m:Destroy()
		end
		table.clear(made)
		line, door = nil, nil
		local extent = 0
		if look == "2" then
			local s = edge(h.face, GOLD)
			line = s
			table.insert(made, s)
		elseif look == "3" then
			local g = slats(h, tall)
			g.Parent = h.button
			door = g
			table.insert(made, g)
		elseif #cars > 0 then
			local g = sheet(h, "Frame")
			local one = if h.phone then ONE.phone else ONE.pc
			local row = if h.phone then ROW.phone else ROW.pc
			local alone = #cars == 1
			for i, id in cars do
				local art = Make.painted[id]
				local w = if alone then one.w else row.w
				local right = if alone then one.right else row.right + (i - 1) * row.step
				local img = Make.image(g, "Car_" .. id, art.image)
				img.AnchorPoint = Vector2.new(1, 0.5)
				img.Position = UDim2.new(1, -right, 0.5, if alone then 0 else row.y[i])
				img.Size = UDim2.fromOffset(w, math.round(w * art.size.Y / art.size.X))
				img.ZIndex = 10 - i
				extent = math.max(extent, right + w)
			end
			g.Parent = h.button
			table.insert(made, g)
		end
		local room = h.room
		if room then
			room(if extent > 0 then extent + ROOM else nil)
		end
	end
	return function(on: boolean, own: boolean)
		local look = TabLook.now("cars")
		local cars: { string } = {}
		if showing and (look == "1" or look == "4") then
			local id = showing()
			local all = { id }
			if look == "4" and owned then
				for _, other in owned() do
					if other ~= id then
						table.insert(all, other)
					end
				end
			end
			for _, car in all do
				if Make.painted[car] and #cars < #ROW.pc.y then
					table.insert(cars, car)
				end
			end
		end
		local key = `{look}|{table.concat(cars, ",")}`
		if key ~= built then
			built = key
			build(look, cars)
		end
		local bare = not on and not own
		if line then
			line.Enabled = bare
		end
		if door then
			door.Visible = bare
		end
		if look == "2" and bare then
			h.icon.ImageColor3 = GOLD
			h.word.TextColor3 = GOLD
		end
	end
end

------------------------------------------------------------------------
-- The chips that walk them, while the owner chooses.
------------------------------------------------------------------------

-- Side by side from `x`, their middle at `y`; `after` on every pick.
function TabLook.chips(root: GuiObject, x: number, y: number, busy: () -> boolean, after: () -> ()): { RBXScriptConnection }
	local wires: { RBXScriptConnection } = {}
	local function chip(which: Which, name: string, at: number)
		local b = Instance.new("TextButton")
		b.Name = "Look_" .. which
		b.AnchorPoint = Vector2.new(0, 0.5)
		b.Position = UDim2.fromOffset(at, y)
		b.Size = UDim2.fromOffset(120, 32)
		Make.solid(b)
		b.BackgroundColor3 = Theme.color.block
		b.BackgroundTransparency = Theme.alpha.block
		b.BorderSizePixel = 0
		b.FontFace = Theme.type.label.font
		b.TextSize = 14
		b.TextColor3 = Theme.color.text
		b.ZIndex = 30
		Make.corner(b, Theme.radius.md)
		local function say()
			b.Text = `{name}: {TabLook.now(which)}`
		end
		say()
		b.Activated:Connect(function()
			if not busy() then
				TabLook.next(which)
			end
		end)
		b.Parent = root
		table.insert(wires, TabLook.changed(which, function()
			say()
			after()
		end))
	end
	chip("mods", "MODS", x)
	chip("cars", "MY CARS", x + 126)
	return wires
end

return TabLook
