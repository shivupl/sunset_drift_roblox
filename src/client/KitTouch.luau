--!strict
-- Phone controls for the kit cars (KitTune has the owner's words). The old
-- A-Chassis kit is keyboard, mouse and gamepad only, and its dash is a big
-- dial drawn for a desktop. The owner, 2026-12-12, of the first build of
-- the old kit: "i literally cannot do it.... like i cant test on phone cuz
-- there is a huge speedometer and no buttons for me to use".
--
-- First built as plain blocks. Then the reference game's controls were
-- traced to a free add-on for the old kit ("A-Chassis Mobile Support",
-- Creator Store asset 8406984706: `<` `>` as text, a short brake pedal and
-- a tall gas pedal with bars, a lever icon over them), recoloured dark, over
-- a dash strip of that game's own. Asked whether to lay ours out like that
-- and build a strip like theirs, the owner: "ok yes do that then after can
-- you make multiple buttons where i can switch through all? including
-- these default store addon ones you talk of".
--
-- So on a touch screen, while you sit in a kit car:
--   * arrows bottom left, brake and gas bottom right, the lever over the
--     brake: the add-on's arrangement, in the reference game's places;
--   * a strip bottom centre: gear, km/h, rpm over a red rpm bar, then
--     D / R, the gearbox mode, TCS, ABS and EXIT, each the kit's own key;
--   * a LOOK chip steps through how the controls are drawn
--     (KitTune.touch.looks): `dark` (the reference game's dark boxes),
--     `addon` (the add-on's own silver pedal pictures), `plain` (the first
--     build's worded blocks) and, in a store car that ships phone buttons
--     of its own, `own`: ours away and the car's shown as published.
-- Every button of ours presses the kit's own key through its input hook, so
-- what the car does with it is the kit's. Not built: the reference game's
-- Horn (the kit has none), Turbo and Stop.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared:WaitForChild("KitTune"))
local UITheme = require(Shared:WaitForChild("UITheme"))

local KitTouch = {}

local GUI_NAME = "KitTouch"

function KitTouch.isTouch(): boolean
	return UserInputService.TouchEnabled or Players.LocalPlayer:GetAttribute("ForceTouch") == true
end

local DISPLAY: Font = Font.new((UITheme.type :: any).display.family, (UITheme.type :: any).display.weight)

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

-- A bare button: `size` and `at` in `unit`s, `at` its near bottom corner
-- from the screen's bottom corner (`right`: the right one).
local function button(parent: Instance, name: string, size: Vector2, at: Vector2, right: boolean, unit: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.AutoButtonColor = false
	b.Active = true
	b.Text = ""
	b.FontFace = DISPLAY
	b.TextColor3 = UITheme.color.paint
	b.BackgroundColor3 = UITheme.color.asphalt900
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(size.X * unit, size.Y * unit)
	b.AnchorPoint = Vector2.new(if right then 1 else 0, 1)
	b.Position = UDim2.new(if right then 1 else 0, (if right then -at.X else at.X) * unit, 1, -at.Y * unit)
	b.Parent = parent
	return b
end

-- Runs for as long as `hum` sits in `car`: waits for the kit's interface
-- (`face`), builds the controls, removes them on the way out. `exit` is
-- what EXIT does.
function KitTouch.run(car: Instance, hum: Humanoid, face: (Instance) -> Instance?, exit: () -> ())
	if not KitTouch.isTouch() then
		return
	end
	local player = Players.LocalPlayer
	local seat = car:FindFirstChild("DriveSeat")
	local tune = car:FindFirstChild("A-Chassis Tune")
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not seat or not seat:IsA("BasePart") or not tune or not playerGui then
		return
	end
	local function seated(): boolean
		return car.Parent ~= nil and hum.SeatPart == seat
	end
	local hook: BindableEvent? = nil
	local values: Instance? = nil
	local kitFace: Instance? = nil
	while seated() and not hook do
		kitFace = face(car)
		local drive = kitFace and kitFace:FindFirstChild("Drive")
		local found = drive and drive:FindFirstChild("VirtualInput")
		values = kitFace and kitFace:FindFirstChild("Values")
		if found and found:IsA("BindableEvent") and values then
			hook = found
		else
			task.wait(0.2)
		end
	end
	if not hook or not values or not kitFace then
		return
	end
	local theFace: Instance = kitFace
	local kitTune = (require :: any)(tune)
	local controls = kitTune.Controls
	local old = playerGui:FindFirstChild(GUI_NAME)
	if old then
		old:Destroy()
	end

	local function send(key: Enum.KeyCode, down: boolean)
		(hook :: BindableEvent):Fire({
			KeyCode = key,
			UserInputState = if down then Enum.UserInputState.Begin else Enum.UserInputState.End,
			UserInputType = Enum.UserInputType.Keyboard,
		}, false)
	end
	local function tapKey(key: Enum.KeyCode)
		send(key, true)
		send(key, false)
	end
	local function value(name: string): any
		local v = (values :: Instance):FindFirstChild(name)
		return if v then (v :: any).Value else nil
	end

	local T = KitTune.touch
	local camera = workspace.CurrentCamera
	local unit = (if camera then camera.ViewportSize.Y else T.designHeight) / T.designHeight
	local gui = Instance.new("ScreenGui")
	gui.Name = GUI_NAME
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = T.displayOrder

	-- The car's own interface over the game's screens: at its published
	-- order (0) our cash row's layer took the presses meant for a store
	-- car's Start button and phone buttons (2026-12-12).
	if theFace:IsA("ScreenGui") then
		theFace.DisplayOrder = T.displayOrder + 1
	end

	-- The looks this car has: `own` only where the car ships phone buttons.
	local mode = KitTune.modes[car:GetAttribute("KitMode") :: any]
	local looks: { string } = {}
	for _, look in T.looks do
		if look ~= "own" or (mode and mode.ownButtons) then
			table.insert(looks, look)
		end
	end
	local function lookNow(): string
		local a = player:GetAttribute(T.lookAttribute)
		return if type(a) == "string" and table.find(looks, a) then a else looks[1]
	end

	-- The car's own panels. Hidden under our looks, shown again for `own`
	-- (the kit shows its phone buttons once, as the car is entered).
	local hidden: { [GuiObject]: boolean } = {}
	local function panels(hide: boolean)
		if hide then
			for _, d in theFace:GetDescendants() do
				if d:IsA("GuiObject") and table.find(T.hide, d.Name) and d.Visible then
					d.Visible = false
					hidden[d] = true
				end
			end
		else
			for panel in hidden do
				if panel.Parent then
					panel.Visible = true
				end
			end
			table.clear(hidden)
			-- The car's phone buttons are shown whether or not its own
			-- script did (the pack's stayed hidden in Studio's phone
			-- emulator, 2026-12-12).
			for _, d in theFace:GetDescendants() do
				if d:IsA("GuiObject") and table.find(T.ownPanels, d.Name) then
					d.Visible = true
				end
			end
		end
	end

	-- A store car's own engine button (its engine is off until it is
	-- pressed): 10 px tall on a phone as published, so under our looks it
	-- is made a finger's size and stood on the strip. Its own script still
	-- does the starting. `own` gives it its published place back.
	local starter: GuiObject? = nil
	local starterWas: { size: UDim2, position: UDim2, anchor: Vector2 }? = nil
	for _, d in theFace:GetChildren() do
		if d:IsA("GuiButton") and table.find(T.startButtons, d.Name) then
			starter = d
			starterWas = { size = d.Size, position = d.Position, anchor = d.AnchorPoint }
		end
	end
	local function placeStarter(ours: boolean)
		local b, was = starter, starterWas
		if not b or not was then
			return
		end
		if ours then
			b.AnchorPoint = Vector2.new(0.5, 1)
			b.Size = UDim2.fromOffset(T.start.X * unit, T.start.Y * unit)
			b.Position = UDim2.new(0.5, 0, 1, -(T.stripTop + T.stripBar + T.stripRow + T.startGap) * unit)
		else
			b.AnchorPoint = was.anchor
			b.Size = was.size
			b.Position = was.position
		end
	end

	-- Keys our buttons are holding down, let go when the controls are
	-- redrawn or removed.
	local held: { [Enum.KeyCode]: number } = {}
	local function releaseAll()
		for key, n in held do
			if n > 0 then
				send(key, false)
			end
		end
		table.clear(held)
	end

	-- A button held: the kit's key down while a finger is on it. `lit`
	-- redraws it pressed or not.
	local function hold(b: GuiObject, key: Enum.KeyCode, lit: (boolean) -> (), released: (() -> ())?)
		local function set(n: number)
			local was = (held[key] or 0) > 0
			held[key] = math.max(n, 0)
			local is = n > 0
			if was ~= is then
				send(key, is)
				lit(is)
				if not is and released then
					task.defer(released)
				end
			end
		end
		b.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				set((held[key] or 0) + 1)
			end
		end)
		b.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				set((held[key] or 0) - 1)
			end
		end)
	end

	-- A dark box, as the reference game's; `bars` slots across it for a pedal.
	local function darkBox(b: TextButton, bars: number): (boolean) -> ()
		b.BackgroundTransparency = T.darkAlpha
		corner(b, UITheme.radius.sm)
		local slots: { Frame } = {}
		for i = 1, bars do
			local slot = Instance.new("Frame")
			slot.BorderSizePixel = 0
			slot.BackgroundColor3 = UITheme.color.paint
			slot.BackgroundTransparency = T.slotAlpha
			slot.AnchorPoint = Vector2.new(0.5, 0.5)
			slot.Size = UDim2.new(0.62, 0, 0, math.max(2, math.floor(5 * unit)))
			slot.Position = UDim2.fromScale(0.5, i / (bars + 1))
			corner(slot, 2)
			slot.Parent = b
			table.insert(slots, slot)
		end
		return function(on: boolean)
			b.BackgroundTransparency = if on then T.darkAlpha * 0.4 else T.darkAlpha
			for _, slot in slots do
				slot.BackgroundColor3 = if on then UITheme.color.sodium else UITheme.color.paint
				slot.BackgroundTransparency = if on then 0.1 else T.slotAlpha
			end
		end
	end
	local function picture(b: TextButton, image: string): (boolean) -> ()
		local p = Instance.new("ImageLabel")
		p.BackgroundTransparency = 1
		p.Size = UDim2.fromScale(1, 1)
		p.ScaleType = Enum.ScaleType.Fit
		p.Image = image
		p.Parent = b
		return function(on: boolean)
			p.ImageColor3 = if on then Color3.fromRGB(170, 170, 170) else Color3.new(1, 1, 1)
		end
	end
	local function worded(b: TextButton, word: string, boxed: boolean): (boolean) -> ()
		b.Text = word
		b.TextSize = math.floor(b.AbsoluteSize.Y * (if boxed then 0.42 else 0.8))
		if boxed then
			b.BackgroundTransparency = UITheme.alpha.hud
			corner(b, UITheme.radius.md)
		end
		return function(on: boolean)
			if boxed then
				b.BackgroundColor3 = if on then UITheme.color.sodium else UITheme.color.asphalt900
				b.TextColor3 = if on then UITheme.color.asphalt900 else UITheme.color.paint
			else
				b.TextColor3 = if on then UITheme.color.sodium else UITheme.color.paint
			end
		end
	end

	-- What the per-frame update writes to; nil while the look is `own`.
	type Strip = { gear: TextLabel, speed: TextLabel, rpm: TextLabel, bar: Frame, drive: TextButton, mode: TextButton, tcs: TextButton, abs: TextButton }
	local strip: Strip? = nil
	local layer: Frame? = nil

	local function draw()
		releaseAll()
		if layer then
			layer:Destroy()
		end
		strip = nil
		local look = lookNow()
		panels(look ~= "own")
		placeStarter(look ~= "own")
		local root = Instance.new("Frame")
		root.Name = "Controls"
		root.BackgroundTransparency = 1
		root.Size = UDim2.fromScale(1, 1)
		root.Parent = gui
		layer = root
		if look == "own" then
			return
		end

		local left = button(root, "Left", T.arrow, T.leftAt, false, unit)
		local right = button(root, "Right", T.arrow, T.rightAt, false, unit)
		local gas = button(root, "Gas", T.gas, T.gasAt, true, unit)
		local brake = button(root, "Brake", T.brake, T.brakeAt, true, unit)
		local lever = button(root, "Lever", T.lever, T.leverAt, true, unit)
		local litLeft, litRight, litGas, litBrake, litLever
		if look == "addon" then
			litLeft = worded(left, "<", false)
			litRight = worded(right, ">", false)
			litGas = picture(gas, T.addon.gas)
			litBrake = picture(brake, T.addon.brake)
			litLever = picture(lever, T.addon.lever)
		elseif look == "plain" then
			litLeft = worded(left, "<", true)
			litRight = worded(right, ">", true)
			litGas = worded(gas, "GAS", true)
			litBrake = worded(brake, "BRAKE", true)
			litLever = worded(lever, "LEVER", true)
			gas.TextSize = math.floor(22 * unit)
			brake.TextSize = math.floor(22 * unit)
			lever.TextSize = math.floor(14 * unit)
		else
			darkBox(left, 0)
			darkBox(right, 0)
			litLeft = worded(left, "<", false)
			litRight = worded(right, ">", false)
			litGas = darkBox(gas, T.gasBars)
			litBrake = darkBox(brake, T.brakeBars)
			litLever = picture(lever, T.addon.lever)
		end
		hold(left, controls.SteerLeft, litLeft)
		hold(right, controls.SteerRight, litRight)
		hold(gas, controls.Throttle, litGas)
		hold(brake, controls.Brake, litBrake)
		-- The kit's lever is a switch at a standstill (it lets go with the
		-- key only while the car is moving): a finger lifted there would
		-- leave it on and the car held. So if it is still on after the
		-- finger, the key is pressed once more.
		if mode and mode.leverLatch then
			-- A lever that stays on, as the other game's does on a phone
			-- (the owner's fourth recording: red from the first frame to
			-- the last, at 110 km/h). The kit's key going down switches
			-- its handbrake; the key coming up is what lets it go on a
			-- moving car, so a tap here sends the key down and never up.
			local state = (values :: Instance):FindFirstChild("PBrake")
			-- One switch a tap: a finger can arrive as a touch and as a
			-- mouse press at once, and two would switch it on and off
			-- again (Studio's phone emulator, 2026-12-12).
			local lastTap = 0
			lever.InputBegan:Connect(function(input: InputObject)
				if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
					if os.clock() - lastTap < T.leverCheck then
						return
					end
					lastTap = os.clock()
					send(controls.PBrake, true)
				end
			end)
			if state and state:IsA("BoolValue") then
				litLever(state.Value)
				local changed: RBXScriptConnection
				changed = state.Changed:Connect(function()
					if lever.Parent then
						litLever(state.Value)
					else
						changed:Disconnect()
					end
				end)
			end
		else
			hold(lever, controls.PBrake, litLever, function()
				task.wait(T.leverCheck)
				if value("PBrake") == true and gui.Parent then
					tapKey(controls.PBrake)
				end
			end)
		end

		-- The strip: gear, speed, rpm; the rpm bar; the row of keys.
		local box = Instance.new("Frame")
		box.Name = "Strip"
		box.BorderSizePixel = 0
		box.BackgroundColor3 = UITheme.color.asphalt900
		box.BackgroundTransparency = T.darkAlpha
		box.AnchorPoint = Vector2.new(0.5, 1)
		box.Position = UDim2.new(0.5, 0, 1, 0)
		box.Size = UDim2.fromOffset(T.stripWidth * unit, (T.stripTop + T.stripBar + T.stripRow) * unit)
		box.Parent = root
		local function label(name: string, x: number, width: number, align: Enum.TextXAlignment, size: number): TextLabel
			local l = Instance.new("TextLabel")
			l.Name = name
			l.BackgroundTransparency = 1
			l.FontFace = DISPLAY
			l.TextColor3 = UITheme.color.paint
			l.TextSize = math.floor(size * unit)
			l.TextXAlignment = align
			l.Position = UDim2.new(x, 0, 0, 0)
			l.Size = UDim2.new(width, 0, 0, T.stripTop * unit)
			l.Parent = box
			return l
		end
		local gearLabel = label("Gear", 0.05, 0.12, Enum.TextXAlignment.Left, 20)
		local speedLabel = label("Speed", 0.17, 0.56, Enum.TextXAlignment.Center, 18)
		local rpmLabel = label("Rpm", 0.73, 0.22, Enum.TextXAlignment.Right, 15)
		local track = Instance.new("Frame")
		track.BorderSizePixel = 0
		track.BackgroundColor3 = UITheme.color.beaconDim
		track.Position = UDim2.fromOffset(0, T.stripTop * unit)
		track.Size = UDim2.new(1, 0, 0, T.stripBar * unit)
		track.Parent = box
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = UITheme.color.beacon
		bar.Size = UDim2.fromScale(0, 1)
		bar.Parent = track
		local keys = { "Drive", "Mode", "TCS", "ABS", "Exit" }
		local made: { [string]: TextButton } = {}
		for i, name in keys do
			local k = Instance.new("TextButton")
			k.Name = name
			k.AutoButtonColor = false
			k.BackgroundTransparency = 1
			k.FontFace = DISPLAY
			k.TextColor3 = UITheme.color.paint
			k.TextSize = math.floor(16 * unit)
			k.Text = string.upper(name)
			k.Position = UDim2.new((i - 1) / #keys, 0, 0, (T.stripTop + T.stripBar) * unit)
			k.Size = UDim2.new(1 / #keys, 0, 0, T.stripRow * unit)
			k.Parent = box
			made[name] = k
		end
		-- D / R: the kit's own shift keys, until the gear is on the other
		-- side of neutral. The kit takes them only in first, neutral and
		-- reverse.
		local shifting = false
		made.Drive.Activated:Connect(function()
			if shifting then
				return
			end
			shifting = true
			local toReverse = (value("Gear") or 0) >= 0
			for _ = 1, 3 do
				local g = value("Gear") or 0
				if not seated() or (toReverse and g < 0) or (not toReverse and g > 0) then
					break
				end
				tapKey(if toReverse then controls.ShiftDown else controls.ShiftUp)
				task.wait(T.shiftGap)
			end
			shifting = false
		end)
		made.Mode.Activated:Connect(function()
			tapKey(controls.ToggleTransMode)
		end)
		made.TCS.Activated:Connect(function()
			tapKey(controls.ToggleTCS)
		end)
		made.ABS.Activated:Connect(function()
			tapKey(controls.ToggleABS)
		end)
		made.Exit.Activated:Connect(exit)
		strip = { gear = gearLabel, speed = speedLabel, rpm = rpmLabel, bar = bar, drive = made.Drive, mode = made.Mode, tcs = made.TCS, abs = made.ABS }
	end

	-- The LOOK chip: the next look, kept for the session on the player.
	local chip = button(gui, "Look", T.chip, T.chipAt, false, unit)
	chip.BackgroundTransparency = T.darkAlpha
	chip.TextSize = math.floor(13 * unit)
	chip.ZIndex = 5
	corner(chip, UITheme.radius.sm)
	local function nameChip()
		chip.Text = `LOOK {table.find(looks, lookNow()) or 1}/{#looks}`
	end
	chip.Activated:Connect(function()
		local i = table.find(looks, lookNow()) or 1
		player:SetAttribute(T.lookAttribute, looks[i % #looks + 1])
		nameChip()
		draw()
	end)

	gui.Parent = playerGui
	nameChip()
	draw()

	local redline = if type(kitTune.Redline) == "number" then kitTune.Redline else 7000
	while seated() and gui.Parent do
		local s = strip
		if s then
			-- Our own HUD has the gear, speed and revs (client KitHud).
			local own = KitTune.gearbox ~= nil
			s.gear.Visible, s.speed.Visible, s.rpm.Visible = not own, not own, not own
			local track = s.bar.Parent
			if track and track:IsA("GuiObject") then
				track.Visible = not own
			end
			-- The HUD's speedo stands where these three keys were
			-- (measured 2026-12-13 on a 750 x 381 screen: the speedo 289
			-- to 460 across, AUTO / TCS / ABS 291 to 457). D and EXIT sit
			-- either side of it and stay.
			s.mode.Visible, s.tcs.Visible, s.abs.Visible = not own, not own, not own
			-- The kit may show one of its panels again itself.
			panels(true)
			local g = value("Gear") or 0
			local rpm = value("RPM") or 0
			s.gear.Text = if g < 0 then "R" elseif g == 0 then "N" else tostring(g)
			s.speed.Text = `{math.floor(seat.AssemblyLinearVelocity.Magnitude * T.kmhPerStud)} KM/H`
			s.rpm.Text = tostring(math.floor(rpm))
			s.bar.Size = UDim2.fromScale(math.clamp(rpm / redline, 0, 1), 1)
			s.drive.Text = if g < 0 then "R" else "D"
			local transmission = value("TransmissionMode")
			s.mode.Text = if type(transmission) == "string" then string.upper(transmission) else "AUTO"
			s.tcs.TextColor3 = if value("TCS") == false then UITheme.color.beacon else UITheme.color.paint
			s.abs.TextColor3 = if value("ABS") == false then UITheme.color.beacon else UITheme.color.paint
		end
		RunService.Heartbeat:Wait()
	end
	releaseAll()
	placeStarter(false)
	gui:Destroy()
end

return KitTouch
