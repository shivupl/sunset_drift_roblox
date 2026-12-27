--!strict
-- The garage menu's two buttons that stand out from the rest, MODS and MY
-- CARS (the owner, 2026-12-28: "make the mods panel and my cars panel each
-- stand out uniquely but not too much ... mods should stand out a tiny bit
-- more"; of the looks tried in the game: "on pc my cars: 4, phone : 2. for
-- mods button: e for both"):
--   MODS      warm ground, a thin warm edge, and the front bumper of the car
--             on the turntable in place of a phone's icon, at a PC row's end
--   MY CARS   on a PC that car and the player's best two others; on a phone
--             the key and the words in sand gold, with a thin gold edge
--
-- The button's own code paints it first, picked or not; what these return lays
-- the look over that. The page showing keeps the picked orange, so the ground,
-- the edge and the gold are away then; the pictures stay.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarLook = require(Shared:WaitForChild("CarLook"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local OwnCar = require(UI:WaitForChild("OwnCar"))
local ModPicture = require(script.Parent:WaitForChild("ModPicture"))

local TabLook = {}

local GOLD = Theme.color.gold
local EMBER = Color3.fromRGB(255, 168, 88) -- MODS' icon and edge
local WARM: Theme.Raised = {
	top = Color3.fromRGB(118, 50, 40), foot = Color3.fromRGB(66, 27, 42), turn = 90,
	lip = Color3.fromRGB(34, 13, 22), ink = Theme.color.text,
}
local EDGE = 0.45 -- the thin edge's see-through
-- The cars on a PC's MY CARS, in reference pixels. One: `w` wide, `right` of
-- the button's right end. Three: each `step` further left than the one before
-- it, `y` from the middle, the front one first.
local ONE = { w = 52, right = 6 }
local ROW = { w = 33, right = 5, step = 8, y = { 6, 1, -5 } }

-- `showing`: the car on the turntable, its model once built, and its look now.
export type Showing = () -> (string, Model?, CarLook.Look)
export type Host = {
	button: GuiObject,
	face: Frame,
	lip: Frame,
	fade: UIGradient,
	icon: ImageLabel,
	word: TextLabel,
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
local function sheet(h: Host): Frame
	local g = Make.frame(h.button, "Look")
	-- (A phone's face is the button's own size; a PC row's stops a lip short.)
	g.Size = UDim2.new(1, 0, 1, if h.face.Parent == h.button then 0 else -Theme.raisedLift)
	g.ZIndex = if h.face.Parent == h.button then 0 else 1
	return g
end

-- The car's bumper in the button, drawn again when the car or its paint
-- changes. A picture that cannot be drawn yet (the car is still being built)
-- is asked for again.
local SETTLE, WAIT, TRIES = 0.3, 0.75, 40
local function portrait(into: GuiObject, showing: Showing): () -> ()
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
				local box = Make.frame(into, "Car")
				box.Size = UDim2.fromScale(1, 1)
				ModPicture.bumper(box, id, function()
					local _, model, now = showing()
					return model, now
				end)
				local t = 0
				while t < WAIT and #box:GetChildren() == 0 do
					t += task.wait()
				end
				if box:FindFirstChildWhichIsA("ViewportFrame") and turn == mine then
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

-- MODS. Returns what to call after each painting of the button.
function TabLook.mods(h: Host, phone: boolean, showing: Showing?): (on: boolean) -> ()
	local line = edge(h.face, EMBER)
	local redraw: (() -> ())? = nil
	if showing then
		local box = Make.frame(sheet(h), "Picture")
		-- (On a phone the picture stands where the icon was.)
		h.icon.Visible = not phone
		box.Size = if phone then UDim2.new(1, -8, 1, -24) else UDim2.new(0, 62, 1, -6)
		box.Position = if phone then UDim2.fromOffset(4, 4) else UDim2.new(1, -69, 0, 3)
		redraw = portrait(box, showing)
	end
	return function(on: boolean)
		if redraw then
			redraw()
		end
		line.Enabled = not on
		if on then
			return
		end
		h.face.BackgroundColor3 = Color3.new(1, 1, 1)
		h.fade.Color = ColorSequence.new(WARM.top, WARM.foot)
		h.fade.Rotation = WARM.turn
		h.lip.BackgroundColor3 = WARM.lip
		h.icon.ImageColor3 = EMBER
	end
end

-- MY CARS on a phone, called after each painting as MODS' is.
function TabLook.gold(h: Host): (on: boolean) -> ()
	local line = edge(h.face, GOLD)
	return function(on: boolean)
		line.Enabled = not on
		if not on then
			h.icon.ImageColor3 = GOLD
			h.word.TextColor3 = GOLD
		end
	end
end

-- MY CARS on a PC. `owned`: the player's cars, the best first. What it returns
-- draws the cars again when they are others than before; each is the car as it
-- is now (UI/OwnCar).
function TabLook.cars(h: Host, showing: Showing, owned: () -> { string }): () -> ()
	local g = sheet(h)
	local built = ""
	return function()
		local id = showing()
		local cars: { string } = {}
		local function add(car: string)
			if Make.painted[car] and #cars < #ROW.y and not table.find(cars, car) then
				table.insert(cars, car)
			end
		end
		add(id)
		for _, other in owned() do
			add(other)
		end
		local key = table.concat(cars, ",")
		if key == built then
			return
		end
		built = key
		g:ClearAllChildren()
		local alone = #cars == 1
		for i, car in cars do
			local art = Make.painted[car]
			local w = if alone then ONE.w else ROW.w
			local box = Make.frame(g, "Car_" .. car)
			box.AnchorPoint = Vector2.new(1, 0.5)
			box.Position = UDim2.new(1, -(if alone then ONE.right else ROW.right + (i - 1) * ROW.step), 0.5, if alone then 0 else ROW.y[i])
			box.Size = UDim2.fromOffset(w, math.round(w * art.size.Y / art.size.X))
			box.ZIndex = 10 - i
			local img = Make.image(box, "Painting", art.image)
			img.Size = UDim2.fromScale(1, 1)
			OwnCar.draw(box, car, function(on: boolean)
				img.Visible = not on
			end)
		end
	end
end

return TabLook
