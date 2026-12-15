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
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local KitTune = require(Shared:WaitForChild("KitTune"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CarLamps = require(Shared:WaitForChild("CarLamps"))
local CarCosmetics = require(script.Parent.CarCosmetics)
local CarPlates = require(script.Parent.CarPlates)
local DriftStyle = require(script.Parent.DriftStyle)
local TopBar = require(script.Parent.TopBar)
local TouchControls = require(script.Parent.TouchControls)
local KitTouch = require(script.Parent.KitTouch)
local KitCounterSteer = require(script.Parent.KitCounterSteer)
local KitCamera = require(script.Parent.KitCamera)
local KitCockpit = require(script.Parent.KitCockpit)
local KitHud = require(script.Parent.KitHud)
local KitLamps = require(script.Parent.KitLamps)
local KitPad = require(script.Parent.KitPad)
local KitNatl = require(script.Parent.KitNatl)
local KitSliders = require(script.Parent.KitSliders)
local UITheme = require(Shared:WaitForChild("UITheme"))

local KitCar = {}

-- Called as the player sits in a kit car, with the id of the car of ours
-- it wears (init: the car menu's current car).
KitCar.onEnter = nil :: ((carId: string?) -> ())?

local REMOTE = "KitCar"
-- Asked of the server in place of a mode: out of the kit car, on foot.
local OUT = "out"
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
-- How long after an ask a seat in our own car does not yet mean the kit car
-- was lost (the server builds a kit car in about 3 s, measured 2026-12-15).
local ASK_SETTLE_S = 6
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

-- A mode's drawnWheels: the wheels the player sees are not the kit's. The
-- kit drives as it ships, unseen; our car's wheels stay in its arches, at
-- the car's full size, and each frame take what the kit wheel of their
-- corner is doing: where its axle points (the steering), how fast it turns
-- (so much slower as the drawn tyre is bigger, to roll on the road without
-- slipping) and how high it stands in the body (the tyres' bottoms level).
-- The owner, 2026-12-13, of the small body that fits the kit ("drive a lot
-- better but it just looks wierd"): "just make the a chasis completely
-- transparent and make the car wheels mimk them exactly".
type Corner = {
	kit: BasePart,
	-- The drawn wheel's hub in the seat's space, as the body has it.
	hubInSeat: CFrame,
	-- 1, or -1 where the kit wheel's axle points the other way to ours.
	sign: number,
	radius: number,
	spin: number,
	pieces: { { weld: Weld, inHub: CFrame } },
	-- The kit's tyre smoke and tyre marks, moved under the drawn wheel
	-- (`moveEffects`), once the kit has made them.
	contact: Weld?,
	smoke: { { kit: ParticleEmitter, ours: ParticleEmitter } },
	marks: { { kit: Attachment, ours: Attachment } },
}
local drawnCars: { [Model]: { seat: BasePart, corners: { [string]: Corner } } } = {}
local drawing: RBXScriptConnection? = nil

local function drawWheels(dt: number)
	for car, drawn in drawnCars do
		local seat = drawn.seat
		if not car.Parent or not seat.Parent then
			drawnCars[car] = nil
			continue
		end
		for _, c in drawn.corners do
			local kit = c.kit
			if not kit.Parent then
				continue
			end
			local rel = seat.CFrame:ToObjectSpace(kit.CFrame)
			local axle = rel.XVector * c.sign
			local up = Vector3.yAxis - axle * axle.Y
			if up.Magnitude < 1e-3 then
				continue
			end
			local kitRadius = kit.Size.Y / 2
			local turning = (kit.AssemblyAngularVelocity - seat.AssemblyAngularVelocity):Dot(kit.CFrame.XVector * c.sign)
			c.spin = (c.spin + turning * dt * kitRadius / c.radius) % (2 * math.pi)
			local at = Vector3.new(c.hubInSeat.X, rel.Y - kitRadius + c.radius, c.hubInSeat.Z)
			local frame = CFrame.fromMatrix(at, axle, up.Unit) * CFrame.Angles(c.spin, 0, 0)
			for _, piece in c.pieces do
				piece.weld.C0 = frame * piece.inHub
			end
			-- The effects' place: on the road under the drawn wheel.
			local contact = c.contact
			if contact then
				local under = Vector3.new(at.X, rel.Y - kitRadius, at.Z)
				contact.C0 = CFrame.new(under)
				local offset = seat.CFrame:VectorToWorldSpace(under - Vector3.new(rel.X, rel.Y - kitRadius, rel.Z))
				for _, mark in c.marks do
					mark.ours.WorldPosition = mark.kit.WorldPosition + offset
				end
				for _, pair in c.smoke do
					if pair.kit.Parent then
						pair.ours.Enabled = pair.kit.Enabled
						pair.ours.Rate = pair.kit.Rate
					else
						pair.ours.Enabled = false
					end
				end
			end
		end
	end
	if next(drawnCars) == nil and drawing then
		drawing:Disconnect()
		drawing = nil
	end
end

-- The kit makes a block under each wheel a moment after it builds itself
-- (SmokePart: four smoke emitters it switches by name, and the tyre marks'
-- trails) and a second block whose two attachments it moves to the tyre's
-- edges on the road. Left alone both would show under the unseen kit wheel,
-- up to 38 cm inside the arch. So, on this client: a block of ours rides
-- under the drawn wheel carrying a copy of each emitter, switched and
-- rated as the kit's is each frame, with the kit's own made clear; and the
-- kit's trails are pointed at two attachments of ours that keep the kit's
-- places, moved over by the same step.
local function moveEffects(shell: Instance, seat: BasePart, c: Corner)
	local smokePart = c.kit:WaitForChild("SmokePart", 15)
	local trailPart = c.kit:WaitForChild("TrailAttachmentPart", 5)
	if not smokePart or not smokePart:IsA("BasePart") or not shell.Parent then
		return
	end
	-- The kit fills the block over the next moments.
	task.wait(1)
	local block = Instance.new("Part")
	block.Name = "DrawnContact"
	block.Size = smokePart.Size
	block.Transparency = 1
	block.CastShadow = false
	looksOnly(block)
	block.CFrame = smokePart.CFrame
	local weld = Instance.new("Weld")
	weld.Part0 = seat
	weld.Part1 = block
	weld.C0 = seat.CFrame:ToObjectSpace(CFrame.new(smokePart.Position))
	weld.Parent = block
	local clear = NumberSequence.new(1)
	for _, d in smokePart:GetChildren() do
		if d:IsA("ParticleEmitter") then
			local ours = d:Clone()
			ours.Enabled = false
			ours.Parent = block
			d.Transparency = clear
			table.insert(c.smoke, { kit = d, ours = ours })
		end
	end
	local a0 = trailPart and trailPart:FindFirstChild("TrailAttachment0")
	local a1 = trailPart and trailPart:FindFirstChild("TrailAttachment1")
	if a0 and a0:IsA("Attachment") and a1 and a1:IsA("Attachment") then
		local ours0, ours1 = Instance.new("Attachment"), Instance.new("Attachment")
		ours0.Parent, ours1.Parent = block, block
		table.insert(c.marks, { kit = a0, ours = ours0 })
		table.insert(c.marks, { kit = a1, ours = ours1 })
		for _, d in smokePart:GetChildren() do
			if d:IsA("Trail") then
				d.Attachment0, d.Attachment1 = ours0, ours1
			end
		end
	end
	block.Parent = shell
	c.contact = weld
end

-- The body copies this client has made: for each kit car the car of ours
-- it wears, how to take the copy again (a look changed) and how to show
-- that car's lamps on it.
type Shell = { ours: Model, refill: () -> (), lamps: () -> () }
local shells: { [Model]: Shell } = {}

-- A lamp's lens by its name (CarLamps lights these on the car of ours).
local function lampPiece(name: string): boolean
	for _, prefix in { "HeadLamps", "TailLamps", "ReverseLamps" } do
		if string.sub(name, 1, #prefix) == prefix then
			return true
		end
	end
	return false
end

local function dress(car: Model)
	local fromName = car:GetAttribute("DressFrom")
	local frameInSeat = car:GetAttribute("FrameInSeat")
	local oursInChassis = car:GetAttribute("OursFrameInChassis")
	if type(fromName) ~= "string" or typeof(frameInSeat) ~= "CFrame" or typeof(oursInChassis) ~= "CFrame" then
		return
	end
	-- The car of ours gets its body on this client a moment after it
	-- arrives (CarBodies mounts it). Since a spawn goes straight into the
	-- kit car (hajwala-main) the kit car can be here first: without this
	-- wait it was left bare, the kit's own grey body showing (found
	-- 2026-12-15: no copy on the first car of a session; one built later,
	-- on the way out of the garage, had hidden it).
	local ours: Instance? = nil
	local waited = false
	local by = os.clock() + KitTune.dressWaitS
	while car.Parent do
		local folder = workspace:FindFirstChild("Cars")
		ours = folder and folder:FindFirstChild(fromName)
		if (ours and ours:FindFirstChild("Body")) or os.clock() > by then
			break
		end
		waited = true
		task.wait(0.1)
	end
	if waited then
		-- Its look (paint, rims) goes on in the same step as the body.
		task.wait()
	end
	local seat = car:WaitForChild("DriveSeat", 10)
	local wheels = car:WaitForChild("Wheels", 10)
	local into = car:WaitForChild("Body", 10)
	if not car.Parent or not ours or not ours:IsA("Model") or not seat or not seat:IsA("BasePart") or not wheels or not into then
		return
	end
	local body = ours:FindFirstChild("Body")
	local rig = ours:FindFirstChild("Rig")
	local chassis = ours.PrimaryPart
	if not body or not rig or not chassis then
		return
	end
	-- Its garage look goes on after the body, and a part of it can take a
	-- moment (an exhaust tip's mesh): the copy waits for it, so it is never
	-- of the car as it left the factory (the owner, 2026-12-15: "make sure
	-- the customizations are always applied").
	local lookBy = os.clock() + KitTune.dressWaitS
	while car.Parent and ours.Parent and not CarCosmetics.ready(ours) and os.clock() < lookBy do
		task.wait(0.05)
	end
	if not car.Parent or not ours.Parent or not seat.Parent then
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
	local corners: { [string]: Corner } = {}
	local dressed: { [BasePart]: boolean } = {}
	local lenses: { { from: BasePart, to: BasePart } } = {}
	-- Every piece of the body as it is now. Run again when the look of the
	-- car of ours changes: the old copies go and new ones are made in the
	-- same step (the kit's tyre smoke blocks and the plates stay).
	local function fill()
		oursFrame = chassis.CFrame * oursInChassis
		testFrame = seat.CFrame * frameInSeat
		for _, old in shell:GetChildren() do
			if old.Name ~= "DrawnContact" and not old:GetAttribute("KitPlate") then
				old:Destroy()
			end
		end
		for _, corner in corners do
			corner.pieces = {}
			corner.radius = 0
		end
		table.clear(lenses)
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
			if lampPiece(d.Name) then
				table.insert(lenses, { from = d, to = c })
			end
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
				dressed[kitWheel] = true
				if corner and mode and mode.drawnWheels then
					-- Left in the arch, on a weld to the body that drawWheels
					-- turns.
					local hubInSeat = seat.CFrame:ToObjectSpace(hubAt)
					local found = corners[corner]
					if not found then
						local kitAxle = seat.CFrame:VectorToObjectSpace(kitWheel.CFrame.XVector)
						found = {
							kit = kitWheel,
							hubInSeat = hubInSeat,
							sign = if kitAxle:Dot(hubInSeat.XVector) < 0 then -1 else 1,
							radius = 0,
							spin = 0,
							pieces = {},
							contact = nil,
							smoke = {},
							marks = {},
						}
						corners[corner] = found
					end
					found.radius = math.max(found.radius, c.Size.X / 2, c.Size.Y / 2, c.Size.Z / 2)
					c.CFrame = target
					local turnable = Instance.new("Weld")
					turnable.Name = "DrawnWheelWeld"
					turnable.Part0 = seat
					turnable.Part1 = c
					turnable.C0 = seat.CFrame:ToObjectSpace(target)
					turnable.Parent = c
					table.insert(found.pieces, { weld = turnable, inHub = hubAt:ToObjectSpace(target) })
					c.Parent = shell
					continue
				end
				target += kitWheel.Position - hubAt.Position
				anchor = kitWheel
			end
			c.CFrame = target
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = anchor
			weld.Part1 = c
			weld.Parent = c
			c.Parent = shell
		end
	end
	fill()
	-- The lamps of the car of ours (lit there by CarLamps, for everyone),
	-- shown on the copies of its lenses.
	local function showLamps()
		for _, l in lenses do
			if l.from.Parent and l.to.Parent then
				l.to.Material = l.from.Material
				l.to.Color = l.from.Color
				l.to.Transparency = l.from.Transparency
				if l.from:IsA("MeshPart") and l.to:IsA("MeshPart") then
					l.to.TextureID = l.from.TextureID
				end
			end
		end
	end
	-- Our car's number plates too. They are not in its Body: client CarPlates
	-- builds them in a folder beside it, so the loop above left them behind
	-- and the kit car drove with none (the owner, 2026-12-14: "where are the
	-- plates at on the a chasis car? doesnt seem to be there"). Copies, as
	-- the body's pieces are, taken again when the plate is changed.
	local function wearPlates()
		for _, old in shell:GetChildren() do
			if old:GetAttribute("KitPlate") then
				old:Destroy()
			end
		end
		local plates = ours:FindFirstChild(CarPlates.FOLDER)
		if not plates or not chassis.Parent or not seat.Parent then
			return
		end
		-- Both frames now: by a later change our car is under the road.
		local from = chassis.CFrame * oursInChassis
		local to = seat.CFrame * frameInSeat
		for _, p in plates:GetChildren() do
			if not p:IsA("BasePart") then
				continue
			end
			local c = p:Clone()
			for _, x in c:GetDescendants() do
				if x:IsA("JointInstance") or x:IsA("WeldConstraint") then
					x:Destroy()
				end
			end
			looksOnly(c)
			c.Size *= s
			local rel = from:ToObjectSpace(p.CFrame)
			c.CFrame = to * (rel.Rotation + rel.Position * s)
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = seat
			weld.Part1 = c
			weld.Parent = c
			c:SetAttribute("KitPlate", true)
			c.Parent = shell
		end
	end
	wearPlates()
	local plateChanged = ours:GetAttributeChangedSignal("Plate"):Connect(function()
		task.defer(wearPlates)
	end)
	local platesBuilt = ours.ChildAdded:Connect(function(child)
		if child.Name == CarPlates.FOLDER then
			task.defer(wearPlates)
		end
	end)
	car.Destroying:Once(function()
		plateChanged:Disconnect()
		platesBuilt:Disconnect()
	end)
	shell.Parent = into
	if next(corners) ~= nil then
		drawnCars[car] = { seat = seat, corners = corners }
		-- Nothing of the kit is to be seen: its wheels are hidden below,
		-- and whatever else it shows or makes later (its arms and springs,
		-- a wheel's smoke block) here, on this client.
		local function unseen(d: Instance)
			if d:IsDescendantOf(shell) then
				return
			end
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 1
			elseif d:IsA("Constraint") then
				-- Its hinges, springs and sway bars are drawn (yellow and
				-- red), and showed where the kit's wheels are.
				d.Visible = false
			end
		end
		for _, d in car:GetDescendants() do
			unseen(d)
		end
		car.DescendantAdded:Connect(unseen)
		-- Again a little later: the kit switches its hinges and springs
		-- to drawn after it has built them (34 were back; 2026-12-13).
		for _, after in { 1, 3, 6 } do
			task.delay(after, function()
				if car.Parent then
					for _, d in car:GetDescendants() do
						unseen(d)
					end
				end
			end)
		end
		for _, c in corners do
			task.spawn(moveEffects, shell, seat, c)
		end
		if not drawing then
			drawing = RunService.RenderStepped:Connect(drawWheels)
		end
	end
	-- The driver's seat of the car it wears, for first person.
	KitCockpit.fit(car, shell, seat, ours, onKit, s)
	for wheel in dressed do
		wheel.Transparency = 1
	end
	local lampWatch: { RBXScriptConnection } = {}
	for _, name in { CarLamps.HEAD, CarLamps.BRAKE, CarLamps.REVERSE } do
		-- After CarLights has lit the car of ours on the same change.
		table.insert(lampWatch, ours:GetAttributeChangedSignal(name):Connect(function()
			task.defer(showLamps)
		end))
	end
	shells[car] = {
		ours = ours,
		refill = function()
			if not car.Parent or not shell.Parent or not body.Parent or not chassis.Parent or not seat.Parent then
				return
			end
			fill()
			KitCockpit.fit(car, shell, seat, ours, onKit, s)
			showLamps()
		end,
		lamps = showLamps,
	}
	car.Destroying:Once(function()
		shells[car] = nil
		for _, c in lampWatch do
			c:Disconnect()
		end
	end)
	showLamps()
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
		-- What is being sat in is the truth, not what was last asked for.
		-- In the kit car: it is the car it says it is (its KitMode). In our
		-- own car without having asked (the kit car was lost): none, but
		-- not while an ask is still on its way, or the seat change of our
		-- own car arriving a moment after the ask wiped it and the garage
		-- then said "Get out of the car first" from the kit car (the
		-- owner, 2026-12-15: "why can i now not enter the custom garage OR
		-- the dealership in hajwala car").
		if inKit and seat and seat.Parent then
			local mode = seat.Parent:GetAttribute("KitMode")
			if type(mode) == "string" and mode ~= "" then
				current = mode
			end
			-- Which car of ours it wears, for the car menu (init).
			local enter = KitCar.onEnter
			local from = seat.Parent:GetAttribute("DressFrom")
			local folder = workspace:FindFirstChild("Cars")
			local ours = if folder and type(from) == "string" then folder:FindFirstChild(from) else nil
			local id = if ours then ours:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) else nil
			if enter then
				task.spawn(enter, if type(id) == "string" then id else nil)
			end
		elseif seat then
			if os.clock() - lastAsk >= ASK_SETTLE_S then
				current = nil
			else
				task.delay(ASK_SETTLE_S, function()
					if hum.SeatPart == seat and os.clock() - lastAsk >= ASK_SETTLE_S then
						current = nil
						drawPick(true)
					end
				end)
			end
		end
		drawPick(seat ~= nil)
		if inKit and seat and seat.Parent then
			-- A stock car is left as the kit ships it, its traction control
			-- on. It is still put in first: the kit starts in neutral, where
			-- the gas only revs the engine (measured 2026-12-12: 12 s at
			-- 7,259 rpm, 0 km/h). On a phone it gets our buttons like the
			-- other cars: the kit's own have no handbrake and no gears.
			local car = seat.Parent
			-- The speed of the car it took the place of (server KitCar:
			-- this client has the car now, and saw it standing still).
			local enter = car:GetAttribute("EnterSpeed")
			if typeof(enter) == "Vector3" and seat:IsA("BasePart") then
				car:SetAttribute("EnterSpeed", nil)
				task.spawn(function()
					local by = os.clock() + KitTune.swap.keepForS
					while car.Parent and hum.SeatPart == seat and os.clock() < by do
						for _, d in car:GetDescendants() do
							if d:IsA("BasePart") and not d.Anchored then
								d.AssemblyLinearVelocity = enter
							end
						end
						RunService.Heartbeat:Wait()
						if seat.AssemblyLinearVelocity.Magnitude > KitTune.swap.keepTook * enter.Magnitude then
							break
						end
					end
				end)
			end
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
			if KitTune.natl and not stock then
				task.spawn(KitNatl.run, car, hum, interfaceOf)
			end
			-- The lamps of the car it wears: the headlights' key, the brake
			-- and reverse lights off the kit's own pedals and gear.
			task.spawn(KitLamps.run, car, hum, interfaceOf)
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

-- The TUNE panel's numbers for the kit car you are in (KitTune.sliders):
-- nil until the panel is opened, and again once another car is picked, so a
-- car picked from the row always drives as it is set.
local slid: KitSliders.Values? = nil
local sendQueued = false

local function dropSliders()
	slid = nil
	KitSliders.close()
	Players.LocalPlayer:SetAttribute(KitCounterSteer.BITE_ATTRIBUTE, nil)
end

local function sliderStart(id: string): KitSliders.Values
	local mode: any = KitTune.modes[id]
	return {
		rear = (mode.tires and mode.tires.RMaxFriction) or 0,
		front = (mode.tune and mode.tune.WeightDist) or KitTune.sliders.kitFront,
		bite = (mode.counterSteer and mode.counterSteer.againstExtraDeg) or 0,
	}
end

-- The drive menu's CATCH, its `front`: the front tyres' grip the server is
-- asked for with the panel's numbers (KitTune.catch); nil on the others.
local function catchGrip(): number?
	return KitTune.catchAt(Players.LocalPlayer:GetAttribute(KitTune.catch.attribute)).frontGrip
end

-- rear and front: the server builds the car again with them, where it
-- stands. Sent once the last ask is old enough, with the newest numbers.
local function sendSliders()
	if sendQueued then
		return
	end
	sendQueued = true
	task.delay(math.max(0, ASK_GAP - (os.clock() - lastAsk)), function()
		sendQueued = false
		local r, id, mine = remote, current, slid
		if r and id and mine then
			lastAsk = os.clock()
			r:FireServer(id, { rear = mine.rear, front = mine.front, grip = catchGrip() })
			DriftStyle.say(string.format("KIT CAR: REAR GRIP %.2f, FRONT WEIGHT %d%%", mine.rear, mine.front))
		end
	end)
end

-- The TUNE numbers of the kit car you are in, for whoever draws them: the
-- TUNE panel below, and Settings' DRIVING sheet (the owner, 2026-12-15:
-- "include the tune options if user selects hajwala mode"). `values` are
-- where they stand, `defaults` the car's own; `changed` takes a number to
-- the car (bite at once, rear and front by building the car again). nil
-- out of a kit car.
export type Tuning = { values: KitSliders.Values, defaults: KitSliders.Values, changed: (key: string, value: number) -> () }
function KitCar.tuning(): Tuning?
	local id = current
	if not id then
		return nil
	end
	local mine = slid or sliderStart(id)
	slid = mine
	return {
		values = mine,
		defaults = sliderStart(id),
		changed = function(key: string, value: number)
			mine[key] = value
			if key == "bite" then
				Players.LocalPlayer:SetAttribute(KitCounterSteer.BITE_ATTRIBUTE, value)
			elseif slid == mine then
				sendSliders()
			end
		end,
	}
end

-- A kit car's own TUNE numbers, whether or not you are in it (Settings
-- shows them for the drive looked at before it is taken).
function KitCar.tuneDefaults(id: string): KitSliders.Values?
	return if KitTune.modes[id] then sliderStart(id) else nil
end

-- CATCH stepped while in a kit car: the car is built again when the front
-- tyres' grip changes with it (to `front`, or off it).
local lastGrip: number? = nil
Players.LocalPlayer:GetAttributeChangedSignal(KitTune.catch.attribute):Connect(function()
	local grip = catchGrip()
	if grip ~= lastGrip then
		lastGrip = grip
		if current and KitCar.tuning() then
			sendSliders()
		end
	end
end)

local function toggleSliders()
	local t = if KitSliders.isOpen() then nil else KitCar.tuning()
	if not t then
		KitSliders.close()
		return
	end
	KitSliders.open(t.values, t.defaults, t.changed)
end

-- One kit car by name ("" or nil: your own car back).
-- `quiet`: nothing written on screen (the drive menu shows the pick).
function KitCar.pick(id: string?, quiet: boolean?)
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
	dropSliders()
	-- (A car picked while CATCH is on `front` is asked for with its grip.)
	local grip = if want then catchGrip() else nil
	r:FireServer(want or "", if grip then { grip = grip } else nil)
	if quiet then
		return
	end
	if want then
		local mode = KitTune.modes[want]
		DriftStyle.say(`KIT CAR: {string.upper(mode.name)} ({mode.blurb})`)
	else
		DriftStyle.say("KIT CAR: OFF")
	end
end

-- The drive menu is open: the server makes this kit car ready out of sight,
-- so taking it is one step (KitTune.swap). `nil`: the menu shut without it.
function KitCar.ready(id: string?)
	local r = remote
	if not r or current ~= nil then
		return
	end
	if id == nil then
		r:FireServer("", nil, true)
	elseif table.find(orderHere(), id) then
		r:FireServer(id, nil, true)
	end
end

-- The kit car asked for (nil: your own car), and whether the place has the
-- kit to build it from.
function KitCar.currentId(): string?
	return current
end

function KitCar.has(id: string): boolean
	return remote ~= nil and table.find(orderHere(), id) ~= nil
end

-- The TUNE panel (KitTune.sliders): opened in a kit car, shut if it is open.
function KitCar.tune()
	toggleSliders()
end

function KitCar.tuneOpen(): boolean
	return KitSliders.isOpen()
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
		-- The panel stays through its own rebuild of the car (the driver
		-- is out of the seat for a moment); it goes with the kit car.
		if not current then
			KitSliders.close()
		end
		return
	end
	local P = KitTune.pick
	if not P.on then
		return
	end
	local camera = workspace.CurrentCamera
	local unit = (if camera then camera.ViewportSize.Y else KitTune.touch.designHeight) / KitTune.touch.designHeight
	unit = math.min(unit, P.maxUnit)
	local gui = Instance.new("ScreenGui")
	gui.Name = "KitPick"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = KitTune.touch.displayOrder
	local cell = UDim2.fromOffset(P.size.X * unit, P.size.Y * unit)
	local function button(parent: Instance, name: string, order: number, text: string, fill: Color3, alpha: number, ink: Color3): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.LayoutOrder = order
		b.AutoButtonColor = false
		b.BorderSizePixel = 0
		b.Size = cell
		b.BackgroundColor3 = fill
		b.BackgroundTransparency = alpha
		b.TextColor3 = ink
		b.FontFace = Font.new((UITheme.type :: any).display.family, (UITheme.type :: any).display.weight)
		b.TextSize = math.floor(P.text * unit)
		b.Text = text
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, UITheme.radius.sm)
		c.Parent = b
		b.Parent = parent
		return b
	end
	local function car(parent: Instance, id: string, order: number): TextButton
		local on = (id == "" and current == nil) or id == current
		local b = button(
			parent,
			if id == "" then "Own" else id,
			order,
			if id == "" then P.own else string.upper(KitTune.modes[id].name),
			if on then UITheme.color.sodium else UITheme.color.asphalt900,
			if on then 0 else KitTune.touch.darkAlpha,
			if on then UITheme.color.asphalt900 else UITheme.color.paint
		)
		b.Activated:Connect(function()
			KitCar.pick(id)
			drawPick(true)
		end)
		return b
	end
	local here = orderHere()
	-- The line of its own: the settled car in red (KitTune.pick.main), your
	-- own car, and TUNE while in a kit car.
	local main = Instance.new("Frame")
	main.Name = "Main"
	main.BackgroundTransparency = 1
	main.AnchorPoint = Vector2.new(0.5, 0)
	main.Position = UDim2.new(0.5, 0, 0, P.top * unit)
	main.Size = UDim2.fromOffset(0, P.size.Y * unit)
	main.AutomaticSize = Enum.AutomaticSize.X
	main.Parent = gui
	local line = Instance.new("UIListLayout")
	line.FillDirection = Enum.FillDirection.Horizontal
	line.SortOrder = Enum.SortOrder.LayoutOrder
	line.Padding = UDim.new(0, P.gap * unit)
	line.Parent = main
	local mainHere = table.find(here, P.main) ~= nil
	if mainHere then
		local b = car(main, P.main, 1)
		b.Text = P.mainLabel
		b.BackgroundColor3 = UITheme.color.beacon
		b.BackgroundTransparency = 0
		b.TextColor3 = UITheme.color.paint
		if current == P.main then
			local edge = Instance.new("UIStroke")
			edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			edge.Color = UITheme.color.paint
			edge.Thickness = math.max(1, math.floor(P.mainEdge * unit))
			edge.Parent = b
		end
	end
	car(main, "", 2)
	if current then
		-- The TUNE panel's button, while in a kit car.
		local b = button(main, "Tune", 3, KitTune.sliders.button, UITheme.color.asphalt900, KitTune.touch.darkAlpha, UITheme.color.sodium)
		b.Activated:Connect(toggleSliders)
	end
	-- Under it, every other kit car on the switch.
	local row = Instance.new("Frame")
	row.Name = "Row"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.Position = UDim2.new(0.5, 0, 0, (P.top + P.size.Y + P.gap) * unit)
	-- So many across, then another row (they do not fit a phone side by
	-- side).
	row.Size = UDim2.fromOffset((P.perRow * P.size.X + (P.perRow - 1) * P.gap) * unit, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.Parent = gui
	local list = Instance.new("UIGridLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.CellSize = cell
	list.CellPadding = UDim2.fromOffset(P.gap * unit, P.gap * unit)
	list.FillDirectionMaxCells = P.perRow
	list.Parent = row
	for i, id in here do
		if not (mainHere and id == P.main) then
			car(row, id, i)
		end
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
	dropSliders()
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
-- (hajwala-main, 2026-12-15: it gave the car of ours back, seated, on its
-- own drive; with the kit car as the car you drive, EXIT gets you out of
-- it and stands you by the driver's door, as it does on our own cars.)
function KitCar.leave()
	local r = remote
	local character = Players.LocalPlayer.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not r or not character or not hum or not seat or not kitSeat(seat) then
		return
	end
	local car = seat.Parent
	dropSliders()
	r:FireServer(OUT)
	-- Our own character is ours to move (init's standBeside).
	task.spawn(function()
		local by = os.clock() + 1
		while hum.SeatPart and os.clock() < by do
			task.wait()
		end
		if hum.SeatPart or not seat:IsA("BasePart") or not seat.Parent then
			return
		end
		local driverAt = if car then car:GetAttribute("DriverInSeat") else nil
		local at = if typeof(driverAt) == "Vector3" then driverAt else Vector3.zero
		local s = ConfigLoader.current().units.metersPerStud
		local side = if at.X > 0 then 1 else -1
		character:PivotTo(seat.CFrame * CFrame.new(at.X + side * KitTune.exit.besideM / s, KitTune.exit.liftM / s, at.Z))
	end)
end

function KitCar.start()
	local player = Players.LocalPlayer
	if player.Character then
		task.spawn(watch, player.Character)
	end
	player.CharacterAdded:Connect(watch)
	-- The exit key on a keyboard (our own cars' F; the kit's use of F, its
	-- ignition, is off: KitTune.ignitionKey). Our pad reads the top row's
	-- EXIT only where it runs, on a touch screen.
	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and input.KeyCode == KitTune.exit.key then
			KitCar.leave()
		end
	end)
	workspace.ChildAdded:Connect(function(child: Instance)
		if child.Name == CAR_NAME and child:IsA("Model") then
			task.spawn(dress, child)
		end
	end)
	-- A look of the car of ours changed (the store, a TRY ON, the garage):
	-- the kit car wearing it takes its copy again.
	CarCosmetics.onApplied = function(model: Model)
		for _, sh in shells do
			if sh.ours == model then
				task.spawn(sh.refill)
			end
		end
	end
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
		-- With the row off the drive menu picks the kit car, not the key.
		if KitTune.pick.on and not processed and input.KeyCode == KitTune.KEY then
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
