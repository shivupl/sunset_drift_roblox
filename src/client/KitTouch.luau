--!strict
-- Phone controls for the kit car (KitTune has the owner's words). The old
-- A-Chassis kit is keyboard, mouse and gamepad only, and its dash is a big
-- dial drawn for a desktop. The owner, 2026-12-12, of the first build of
-- the old kit: "i literally cannot do it.... like i cant test on phone cuz
-- there is a huge speedometer and no buttons for me to use".
--
-- So on a touch screen, while you sit in the kit car:
--   * the kit's own panels (KitTune.touch.hide) are hidden;
--   * arrows bottom left, brake and gas bottom right, the lever and a
--     D / R gear button above them. Each presses the kit's own key through
--     its input hook, so what the car does with it is the kit's;
--   * a small readout, bottom centre: gear, km/h, rpm, read from the kit's
--     own values.
-- The places are the other game's (its recordings: arrows left, pedals
-- right); the look is our tokens. Sizes and places are KitTune.touch.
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

local function font(spec: any): Font
	return Font.new(spec.family, spec.weight)
end

-- A dark rounded block with a word on it. `at` is its top left from the
-- screen's bottom corner (`right`: the right one), in `unit`s.
local function block(parent: Instance, word: string, size: Vector2, at: Vector2, right: boolean, unit: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = word
	b.AutoButtonColor = false
	b.Active = true
	b.Text = word
	b.FontFace = font((UITheme.type :: any).display)
	b.TextSize = math.floor(size.Y * unit * 0.42)
	b.TextColor3 = UITheme.color.paint
	b.BackgroundColor3 = UITheme.color.asphalt900
	b.BackgroundTransparency = UITheme.alpha.hud
	b.BorderSizePixel = 0
	b.Size = UDim2.fromOffset(size.X * unit, size.Y * unit)
	b.AnchorPoint = Vector2.new(if right then 1 else 0, 1)
	b.Position = UDim2.new(if right then 1 else 0, (if right then -at.X else at.X) * unit, 1, -at.Y * unit)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, UITheme.radius.md)
	corner.Parent = b
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = UITheme.stroke.hairline
	stroke.Color = UITheme.color.paint
	stroke.Transparency = 0.6
	stroke.Parent = b
	b.Parent = parent
	return b
end

-- Runs for as long as `hum` sits in `car`: waits for the kit's interface
-- (`face`), builds the controls, removes them on the way out.
function KitTouch.run(car: Instance, hum: Humanoid, face: (Instance) -> Instance?)
	if not KitTouch.isTouch() then
		return
	end
	local seat = car:FindFirstChild("DriveSeat")
	local tune = car:FindFirstChild("A-Chassis Tune")
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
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
	local controls = (require :: any)(tune).Controls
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

	local T = KitTune.touch
	local camera = workspace.CurrentCamera
	local unit = (if camera then camera.ViewportSize.Y else T.designHeight) / T.designHeight
	local gui = Instance.new("ScreenGui")
	gui.Name = GUI_NAME
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = T.displayOrder

	-- A button held: the kit's key down while a finger is on it.
	local function hold(b: TextButton, key: Enum.KeyCode, released: (() -> ())?)
		local fingers = 0
		local function set(n: number)
			local was = fingers > 0
			fingers = math.max(n, 0)
			local is = fingers > 0
			if was ~= is then
				send(key, is)
				if not is and released then
					task.defer(released)
				end
				b.BackgroundColor3 = if is then UITheme.color.sodium else UITheme.color.asphalt900
				b.TextColor3 = if is then UITheme.color.asphalt900 else UITheme.color.paint
			end
		end
		b.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				set(fingers + 1)
			end
		end)
		b.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				set(fingers - 1)
			end
		end)
		gui.Destroying:Connect(function()
			set(0)
		end)
	end

	hold(block(gui, "<", T.arrow, T.leftAt, false, unit), controls.SteerLeft)
	hold(block(gui, ">", T.arrow, T.rightAt, false, unit), controls.SteerRight)
	hold(block(gui, "GAS", T.gas, T.gasAt, true, unit), controls.Throttle)
	hold(block(gui, "BRAKE", T.brake, T.brakeAt, true, unit), controls.Brake)
	-- The kit's lever is a switch at a standstill (it lets go with the key
	-- only while the car is moving): a finger lifted there would leave it
	-- on and the car held. So if it is still on after the finger, the key
	-- is pressed once more.
	local lever = values:FindFirstChild("PBrake")
	hold(block(gui, "LEVER", T.small, T.leverAt, true, unit), controls.PBrake, function()
		task.wait(T.leverCheck)
		if lever and (lever :: any).Value == true and gui.Parent then
			send(controls.PBrake, true)
			send(controls.PBrake, false)
		end
	end)

	local gearValue = values:FindFirstChild("Gear")
	local rpmValue = values:FindFirstChild("RPM")
	local function gearNow(): number
		return if gearValue then (gearValue :: any).Value else 0
	end
	-- D / R: the kit's own shift keys, until the gear is on the other side
	-- of neutral. The kit takes them only in first, neutral and reverse.
	local gearButton = block(gui, "D", T.small, T.gearAt, true, unit)
	local shifting = false
	gearButton.Activated:Connect(function()
		if shifting then
			return
		end
		shifting = true
		local toReverse = gearNow() >= 0
		for _ = 1, 3 do
			if not seated() or (toReverse and gearNow() < 0) or (not toReverse and gearNow() > 0) then
				break
			end
			local key = if toReverse then controls.ShiftDown else controls.ShiftUp
			send(key, true)
			send(key, false)
			task.wait(T.shiftGap)
		end
		shifting = false
	end)

	local readout = Instance.new("TextLabel")
	readout.Name = "Readout"
	readout.BackgroundTransparency = 1
	readout.FontFace = font((UITheme.type :: any).display)
	readout.TextSize = math.floor(T.readoutText * unit)
	readout.TextColor3 = UITheme.color.paint
	readout.TextStrokeTransparency = 0.5
	readout.AnchorPoint = Vector2.new(0.5, 1)
	readout.Position = UDim2.new(0.5, 0, 1, -T.readoutUp * unit)
	readout.Size = UDim2.fromOffset(T.readoutWidth * unit, T.readoutText * unit * 1.3)
	readout.Parent = gui
	gui.Parent = playerGui

	-- The kit's own panels, hidden (the kit may show one again itself).
	local function hidePanels()
		for _, name in T.hide do
			local panel = (kitFace :: Instance):FindFirstChild(name)
			if panel and panel:IsA("GuiObject") and panel.Visible then
				panel.Visible = false
			end
		end
	end

	while seated() and gui.Parent do
		hidePanels()
		local g = gearNow()
		local kmh = math.floor(seat.AssemblyLinearVelocity.Magnitude * T.kmhPerStud)
		local rpm = if rpmValue then math.floor((rpmValue :: any).Value) else 0
		gearButton.Text = if g < 0 then "R" else "D"
		readout.Text = `{if g < 0 then "R" elseif g == 0 then "N" else tostring(g)}   {kmh} KM/H   {rpm}`
		RunService.Heartbeat:Wait()
	end
	gui:Destroy()
end

return KitTouch
