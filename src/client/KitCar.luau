--!strict
-- The client's side of the kit car (KitTune has the owner's words; server
-- KitCar builds it). Five jobs:
--   * the switch: the top row's blue KIT tab and KitTune.KEY ask the server
--     for the kit car, and for your own car back after it;
--   * the look: our car bodies are built on each client, so the server has
--     none to give the kit car. This copies the body and wheels of the car
--     the kit car was built from (its attribute DressFrom) onto it, welded:
--     the body to its seat, each wheel to the kit's own wheel;
--   * the kit's traction control switched off as the car is entered
--     (KitTune.tcsOff), through the kit's own input hook;
--   * the old kit taken out of neutral as the car is entered (KitTune
--     .firstGearOnEntry): its automatic starts there;
--   * Space kept from jumping the driver out of a kit car (the kit's seat is
--     a plain VehicleSeat), and the kit's interface cleared when its car is
--     taken away (the kit clears it on getting out of the seat, not on the
--     car being destroyed).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared:WaitForChild("KitTune"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local DriftStyle = require(script.Parent.DriftStyle)
local TopBar = require(script.Parent.TopBar)
local TouchControls = require(script.Parent.TouchControls)
local KitTouch = require(script.Parent.KitTouch)
local KitCounterSteer = require(script.Parent.KitCounterSteer)
local KitCamera = require(script.Parent.KitCamera)
local KitCockpit = require(script.Parent.KitCockpit)
local KitHud = require(script.Parent.KitHud)
local KitPad = require(script.Parent.KitPad)
local UITheme = require(Shared:WaitForChild("UITheme"))

local KitCar = {}

local REMOTE = "KitCar"
local CAR_NAME = "KitCar"
-- How long the server's remote is waited for at the start, seconds. It is
-- made only where the place has the kit.
local REMOTE_WAIT = 60

local remote: RemoteEvent? = nil
-- The mode last asked for, or nil in our own car.
local current: string? = nil
local lastAsk = 0
-- A kit car takes about a second to build and open its seat.
local ASK_GAP = 1.5
-- The row of car buttons, drawn or removed (defined with KitCar.pick).
local drawPick: (show: boolean) -> ()

-- A copied piece is for looking at only.
local function looksOnly(part: BasePart)
	part.Anchored = false
	part.Massless = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
end

local function dress(car: Model)
	local fromName = car:GetAttribute("DressFrom")
	local frameInSeat = car:GetAttribute("FrameInSeat")
	local oursInChassis = car:GetAttribute("OursFrameInChassis")
	if type(fromName) ~= "string" or typeof(frameInSeat) ~= "CFrame" or typeof(oursInChassis) ~= "CFrame" then
		return
	end
	local folder = workspace:FindFirstChild("Cars")
	local ours = folder and folder:FindFirstChild(fromName)
	local seat = car:WaitForChild("DriveSeat", 10)
	local wheels = car:WaitForChild("Wheels", 10)
	local into = car:WaitForChild("Body", 10)
	if not ours or not ours:IsA("Model") or not seat or not seat:IsA("BasePart") or not wheels or not into then
		return
	end
	local body = ours:FindFirstChild("Body")
	local rig = ours:FindFirstChild("Rig")
	local chassis = ours.PrimaryPart
	if not body or not rig or not chassis then
		return
	end
	-- Both cars' frames on the road, now: a piece keeps its place in ours.
	local oursFrame = chassis.CFrame * oursInChassis
	local testFrame = seat.CFrame * frameInSeat
	-- A mode's trueSizeLook: the body at its real size, our catalog's scale
	-- taken back out about the point on the road between the axles.
	local mode = KitTune.modes[car:GetAttribute("KitMode") :: any]
	local s = 1
	local carId = ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	if mode and mode.trueSizeLook and type(carId) == "string" then
		s = 1 / VehicleRig.scaleOf(ConfigLoader.entry(carId))
	end
	-- Where a place on our car is on the kit car.
	local function onKit(at: CFrame): CFrame
		local rel = oursFrame:ToObjectSpace(at)
		return testFrame * (rel.Rotation + rel.Position * s)
	end
	local shell = Instance.new("Folder")
	shell.Name = "KitShell"
	local dressed: { [BasePart]: boolean } = {}
	for _, d in body:GetDescendants() do
		if not d:IsA("BasePart") then
			continue
		end
		local c = d:Clone()
		for _, x in c:GetDescendants() do
			if x:IsA("BasePart") or x:IsA("JointInstance") or x:IsA("WeldConstraint") or x:IsA("Constraint") or x:IsA("LuaSourceContainer") or x:IsA("Sound") then
				x:Destroy()
			end
		end
		looksOnly(c)
		if s ~= 1 then
			c.Size *= s
			for _, x in c:GetDescendants() do
				if x:IsA("Attachment") then
					x.Position *= s
				elseif x:IsA("SpecialMesh") and x.MeshType == Enum.MeshType.FileMesh then
					x.Scale *= s
				end
			end
		end
		local target = onKit(d.CFrame)
		local anchor: BasePart = seat
		-- A wheel's pieces are named for their corner (Wheel_FL, Tire_FL...).
		local corner = string.match(d.Name, "_([FR][LR])$")
		local kitWheel = if corner then wheels:FindFirstChild(corner) else nil
		local hub = if corner then rig:FindFirstChild("Hub_" .. corner) else nil
		if kitWheel and kitWheel:IsA("BasePart") and hub and hub:IsA("BasePart") then
			local hubAt = onKit(hub.CFrame)
			target += kitWheel.Position - hubAt.Position
			anchor = kitWheel
			dressed[kitWheel] = true
		end
		c.CFrame = target
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = anchor
		weld.Part1 = c
		weld.Parent = c
		c.Parent = shell
	end
	shell.Parent = into
	-- The driver's seat of the car it wears, for first person.
	KitCockpit.fit(car, shell, seat, ours, onKit, s)
	for wheel in dressed do
		wheel.Transparency = 1
	end
end

local function kitSeat(seat: Instance?): boolean
	local car = seat and seat.Parent
	return seat ~= nil and seat:IsA("VehicleSeat") and car ~= nil and car.Name == CAR_NAME and car:FindFirstChild("A-Chassis Tune") ~= nil
end

-- The kit's interface for this car in the PlayerGui, once the kit has put
-- it there.
local function interfaceOf(car: Instance): Instance?
	local gui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, g in if gui then gui:GetChildren() else {} do
		local ref = g:FindFirstChild("Car")
		if g.Name == "A-Chassis Interface" and ref and ref:IsA("ObjectValue") and ref.Value == car then
			return g
		end
	end
	return nil
end

-- One of the kit's own keys, pressed and let go through its input hook.
local function tap(hook: BindableEvent, key: Enum.KeyCode)
	hook:Fire({ KeyCode = key, UserInputState = Enum.UserInputState.Begin, UserInputType = Enum.UserInputType.Keyboard }, false)
	hook:Fire({ KeyCode = key, UserInputState = Enum.UserInputState.End, UserInputType = Enum.UserInputType.Keyboard }, false)
end

-- The old kit out of neutral as the car is entered: its own shift-up key,
-- once its dash says the engine is on.
local function firstGear(car: Instance, hum: Humanoid)
	local seat = car:FindFirstChild("DriveSeat")
	local tune = car:FindFirstChild("A-Chassis Tune")
	if not seat or not tune then
		return
	end
	local controls = (require :: any)(tune).Controls
	-- For as long as it takes: a store car's engine is off until its own
	-- Start button is pressed.
	while car.Parent and hum.SeatPart == seat do
		local face = interfaceOf(car)
		local drive = face and face:FindFirstChild("Drive")
		local hook = drive and drive:FindFirstChild("VirtualInput")
		local values = face and face:FindFirstChild("Values")
		local gear = values and values:FindFirstChild("Gear")
		local isOn = face and face:FindFirstChild("IsOn")
		if hook and hook:IsA("BindableEvent") and gear and isOn and isOn:IsA("BoolValue") and isOn.Value then
			if (gear :: any).Value ~= 0 then
				return
			end
			tap(hook, controls.ShiftUp)
		end
		task.wait(0.4)
	end
end

-- The kit's traction control off, as the recordings' driver has it: the
-- kit's own toggle key, sent through its own input hook once its dash says
-- it is on.
local function tcsOff(car: Instance, hum: Humanoid)
	local seat = car:FindFirstChild("DriveSeat")
	while car.Parent and seat and hum.SeatPart == seat do
		local face = interfaceOf(car)
		local drive = face and face:FindFirstChild("Drive")
		local hook = drive and drive:FindFirstChild("VirtualInput")
		local values = face and face:FindFirstChild("Values")
		local tcs = values and values:FindFirstChild("TCS")
		local isOn = face and face:FindFirstChild("IsOn")
		local tune = car:FindFirstChild("A-Chassis Tune")
		if hook and hook:IsA("BindableEvent") and tcs and tcs:IsA("BoolValue") and isOn and isOn:IsA("BoolValue") and isOn.Value and tune then
			-- The kit acts on the key coming up, and its dash value follows
			-- a frame or two later.
			local controls = (require :: any)(tune).Controls
			for _ = 1, 3 do
				if not tcs.Value then
					break
				end
				hook:Fire({ KeyCode = controls.ToggleTCS, UserInputState = Enum.UserInputState.End, UserInputType = Enum.UserInputType.Keyboard }, false)
				task.wait(0.3)
			end
			return
		end
		task.wait(0.2)
	end
end

local function watch(character: Model)
	local hum = character:WaitForChild("Humanoid", 10)
	if not hum or not hum:IsA("Humanoid") then
		return
	end
	local function apply()
		local seat = hum.SeatPart
		local inKit = kitSeat(seat)
		hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not inKit)
		TopBar.setKit(inKit)
		-- Our own car again without having asked (the kit car was lost):
		-- the row says so.
		if seat and not inKit then
			current = nil
		end
		drawPick(seat ~= nil)
		if inKit and seat and seat.Parent then
			-- A stock car is left as the kit ships it, its traction control
			-- on. It is still put in first: the kit starts in neutral, where
			-- the gas only revs the engine (measured 2026-12-12: 12 s at
			-- 7,259 rpm, 0 km/h). On a phone it gets our buttons like the
			-- other cars: the kit's own have no handbrake and no gears.
			local car = seat.Parent
			local mode = KitTune.modes[car:GetAttribute("KitMode") :: any]
			local stock = mode ~= nil and mode.stock == true
			if KitTune.tcsOff and not stock then
				task.spawn(tcsOff, car, hum)
			end
			if KitTune.firstGearOnEntry then
				task.spawn(firstGear, car, hum)
			end
			if KitTune.camera then
				task.spawn(KitCamera.run, car, hum, KitTune.camera)
			end
			if KitTune.gearbox and not stock then
				task.spawn(KitHud.run, car, hum, interfaceOf)
			end
			if mode and mode.counterSteer then
				task.spawn(KitCounterSteer.run, car, hum, interfaceOf, mode.counterSteer)
			end
			-- On a phone: our buttons for the kit's keys (the old kit has
			-- none), and Roblox's thumbstick out from under them.
			if KitTouch.isTouch() then
				TouchControls.hide("kit")
				if KitTune.ownControls and KitTune.gearbox and not stock then
					task.spawn(KitPad.run, car, hum, interfaceOf, KitCar.leave)
				else
					task.spawn(KitTouch.run, car, hum, interfaceOf, KitCar.leave)
				end
			end
		else
			-- The kit turns Roblox's own touch controls back on as it lets
			-- go; ours decide again.
			TouchControls.show("kit")
		end
	end
	hum:GetPropertyChangedSignal("SeatPart"):Connect(apply)
	apply()
end

-- The cars this place has, as the server lists them.
local function orderHere(): { string }
	local list = remote and remote:GetAttribute("Modes")
	return if type(list) == "string" then string.split(list, ",") else KitTune.order
end

-- One kit car by name ("" or nil: your own car back).
function KitCar.pick(id: string?)
	local r = remote
	local want = if id == "" then nil else id
	if not r or want == current or os.clock() - lastAsk < ASK_GAP then
		return
	end
	if want and not table.find(orderHere(), want) then
		return
	end
	lastAsk = os.clock()
	current = want
	r:FireServer(want or "")
	if want then
		local mode = KitTune.modes[want]
		DriftStyle.say(`KIT CAR: {string.upper(mode.name)} ({mode.blurb})`)
	else
		DriftStyle.say("KIT CAR: OFF")
	end
end

-- A button for each kit car and one for your own (the owner, 2026-12-12,
-- of the KIT tab stepping through four cars: "can you make individual
-- buttons for each of these modes"): a row under the top of the screen
-- while you sit in any car, the car you are in lit. Sizes: KitTune.pick.
local pickGui: ScreenGui? = nil
drawPick = function(show: boolean)
	local player = Players.LocalPlayer
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if pickGui then
		pickGui:Destroy()
		pickGui = nil
	end
	if not show or not remote or not playerGui then
		return
	end
	local P = KitTune.pick
	local camera = workspace.CurrentCamera
	local unit = (if camera then camera.ViewportSize.Y else KitTune.touch.designHeight) / KitTune.touch.designHeight
	unit = math.min(unit, P.maxUnit)
	local gui = Instance.new("ScreenGui")
	gui.Name = "KitPick"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = KitTune.touch.displayOrder
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, P.top * unit)
	-- So many across, then a second row (nine buttons do not fit a phone
	-- side by side).
	row.Size = UDim2.fromOffset((P.perRow * P.size.X + (P.perRow - 1) * P.gap) * unit, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Parent = gui
	local list = Instance.new("UIGridLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.CellSize = UDim2.fromOffset(P.size.X * unit, P.size.Y * unit)
	list.CellPadding = UDim2.fromOffset(P.gap * unit, P.gap * unit)
	list.FillDirectionMaxCells = P.perRow
	list.Parent = row
	local ids: { string } = table.clone(orderHere())
	table.insert(ids, "")
	for i, id in ids do
		local on = (id == "" and current == nil) or id == current
		local b = Instance.new("TextButton")
		b.Name = if id == "" then "Own" else id
		b.LayoutOrder = i
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.Size = UDim2.fromOffset(P.size.X * unit, P.size.Y * unit)
		b.BackgroundColor3 = if on then UITheme.color.sodium else UITheme.color.asphalt900
		b.BackgroundTransparency = if on then 0 else KitTune.touch.darkAlpha
		b.TextColor3 = if on then UITheme.color.asphalt900 else UITheme.color.paint
		b.FontFace = Font.new((UITheme.type :: any).display.family, (UITheme.type :: any).display.weight)
		b.TextSize = math.floor(P.text * unit)
		b.Text = if id == "" then P.own else string.upper(KitTune.modes[id].name)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, UITheme.radius.sm)
		c.Parent = b
		b.Activated:Connect(function()
			KitCar.pick(id)
			drawPick(true)
		end)
		b.Parent = row
	end
	gui.Parent = playerGui
	pickGui = gui
end

-- The next kit car, and your own car back after the last.
function KitCar.cycle()
	local r = remote
	if not r or os.clock() - lastAsk < ASK_GAP then
		return
	end
	lastAsk = os.clock()
	local order = orderHere()
	local i = if current then table.find(order, current) or 0 else 0
	local nextId = order[i + 1]
	current = nextId
	r:FireServer(nextId or "")
	if nextId then
		local mode = KitTune.modes[nextId]
		DriftStyle.say(`KIT CAR: {string.upper(mode.name)} ({mode.blurb})`)
	else
		DriftStyle.say("KIT CAR: OFF")
	end
	drawPick(true)
end

-- Out of the kit car, back to your own (the phone strip's EXIT).
function KitCar.leave()
	local r = remote
	if r and current then
		lastAsk = os.clock()
		current = nil
		r:FireServer("")
		DriftStyle.say("KIT CAR: OFF")
		drawPick(true)
	end
end

function KitCar.start()
	local player = Players.LocalPlayer
	if player.Character then
		task.spawn(watch, player.Character)
	end
	player.CharacterAdded:Connect(watch)
	workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == CAR_NAME and child:IsA("Model") then
			task.spawn(dress, child)
		end
	end)
	workspace.ChildRemoved:Connect(function(child: Instance)
		if child.Name ~= CAR_NAME then
			return
		end
		local gui = player:FindFirstChildOfClass("PlayerGui")
		for _, g in if gui then gui:GetChildren() else {} do
			local car = g:FindFirstChild("Car")
			if g.Name == "A-Chassis Interface" and car and car:IsA("ObjectValue") and (car.Value == child or car.Value == nil) then
				g:Destroy()
			end
		end
	end)
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == KitTune.KEY then
			KitCar.cycle()
		end
	end)
	-- The server makes its remote only where the place has the kit: the KIT
	-- tab is drawn from then.
	task.spawn(function()
		local found = ReplicatedStorage:WaitForChild(REMOTE, REMOTE_WAIT)
		if found and found:IsA("RemoteEvent") then
			remote = found
			TopBar.setKitHere(true)
			local character = player.Character
			local hum = character and character:FindFirstChildOfClass("Humanoid")
			drawPick(hum ~= nil and hum.SeatPart ~= nil)
		end
	end)
end

return KitCar
