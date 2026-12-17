--!strict
-- Looking around while driving (the owner, 2026-10-10: "allow me to
-- freelook while driving, resets after i a) on phone let go or b) on pc
-- resets after a seccond or 2 in the same mouse position"). CameraRig swings
-- the chase camera round the car by yaw and pitch from here.
--
--   Mouse  hold the right button and move the mouse; the cursor stays put
--          while it looks, so the view turns as far as you like and the
--          cursor is where you left it. Let go and the view holds for
--          mouseHoldSeconds, then eases back behind the car. Any movement
--          used to look (the first cut), but then the cursor could not reach
--          a button without swinging the view (the owner, 2026-10-10: "having
--          the regular mouse cursor be freelook will make it hard to click
--          buttons").
--   Touch  a thumb dragging on the screen turns it, one that began away from
--          the controls (each control is Active, so a press on one arrives
--          already processed and is left to it). Lifted, the view holds for
--          touchHoldSeconds, then eases back. It sprang straight back at
--          first (the owner: "a bit less 'eslastic'").
--
-- The ease home starts and ends slowly (smoothstep over returnSeconds), so
-- the camera glides back rather than snapping. Yaw: + turns the view right,
-- all the way round. Pitch: + raises the camera to look down on the car.
-- Settings: CarConfig.camera.freeLook.
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))

local FreeLook = {}

local connections: { RBXScriptConnection } = {}
local yaw, pitch = 0, 0
local mouseDown = false -- the right button is held, looking
local thumb: InputObject? = nil -- the touch doing the looking
local thumbAt = Vector2.zero
local released = -math.huge -- os.clock() when the button or thumb let go
local byTouch = false -- the last look was a thumb's (its hold and return apply)
-- The ease home: from where the look was when it began, over `returnFor`.
local returning = false
local fromYaw, fromPitch, returnT, returnFor = 0, 0, 0, 1

-- Held still while two fingers pinch the kit camera's zoom (KitCamera): the
-- first of them is the looking thumb too.
local paused = false

-- The kit cars' chase camera (KitCamera, KitTune.camera.lookStays): the
-- look stays where the drag left it, with no ease home, between its own
-- pitch limits. Off, everything is as CarConfig.camera.freeLook says, and
-- a look left standing eases home by those rules.
local stays = false
local stayMinPitch: number?, stayMaxPitch: number? = nil, nil
-- While it stays: 0 holds it, more eases it home at this share a second,
-- once the drag has been let go for `stayHold` seconds.
local stayHome, stayHold = 0, 0
-- ... and whether the height (pitch) goes home with the turn.
local stayHomePitch = true

-- A look asked for from outside (the garage's way out, GarageConfig
-- .exitView): taken up by the next camera that steps, within `within`
-- seconds of the ask (the camera starts a moment later, and starting
-- resets the look). It is then a look like a dragged one: held for `hold`
-- seconds before our own cars' ease home, staying on a kit car until it
-- drives; a drag takes over at once.
local asked: { yaw: number, pitch: number, hold: number, by: number }? = nil

function FreeLook.show(yawDeg: number, pitchDeg: number, holdSeconds: number, within: number?)
	asked = { yaw = (yawDeg + 180) % 360 - 180, pitch = pitchDeg, hold = holdSeconds, by = os.clock() + (within or 10) }
end

function FreeLook.setStayHome(sharePerSecond: number, holdSeconds: number, pitchToo: boolean?)
	stayHome, stayHold = sharePerSecond, holdSeconds
	stayHomePitch = pitchToo ~= false
end

function FreeLook.setStay(on: boolean, minPitchDeg: number?, maxPitchDeg: number?)
	if stays and not on then
		-- Handed back: home after the usual hold, from now.
		released = os.clock()
	end
	stays = on
	stayMinPitch, stayMaxPitch = if on then minPitchDeg else nil, if on then maxPitchDeg else nil
end

function FreeLook.setPaused(on: boolean)
	paused = on
end

-- Whether it is listening (CameraRig stops it when our own car is left).
function FreeLook.running(): boolean
	return #connections > 0
end

local function turn(dx: number, dy: number)
	if paused then
		return
	end
	local fl = ConfigLoader.current().camera.freeLook
	returning = false
	yaw = (yaw + dx + 180) % 360 - 180
	pitch = math.clamp(pitch + dy, stayMinPitch or fl.minPitchDeg, stayMaxPitch or fl.maxPitchDeg)
end

local function screen(): Vector2
	local cam = workspace.CurrentCamera
	return if cam then cam.ViewportSize else Vector2.new(1280, 720)
end

local function letGoMouse()
	if mouseDown then
		mouseDown = false
		released = os.clock()
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end

function FreeLook.start()
	FreeLook.stop()
	table.insert(
		connections,
		UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
			if processed then
				return -- on a control or a menu
			end
			if io.UserInputType == Enum.UserInputType.MouseButton2 then
				mouseDown, byTouch, returning = true, false, false
				UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
			elseif io.UserInputType == Enum.UserInputType.Touch and not thumb then
				thumb, byTouch, returning = io, true, false
				thumbAt = Vector2.new(io.Position.X, io.Position.Y)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputChanged:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.MouseMovement then
				if mouseDown then
					local k = ConfigLoader.current().camera.freeLook.degPerPixel
					turn(io.Delta.X * k, io.Delta.Y * k)
				end
			elseif io == thumb then
				local at = Vector2.new(io.Position.X, io.Position.Y)
				local d = at - thumbAt
				thumbAt = at
				local size = screen()
				local k = ConfigLoader.current().camera.freeLook.degPerScreen
				turn(d.X / math.max(size.X, 1) * k, d.Y / math.max(size.X, 1) * k)
			end
		end)
	)
	table.insert(
		connections,
		UserInputService.InputEnded:Connect(function(io: InputObject)
			if io.UserInputType == Enum.UserInputType.MouseButton2 then
				letGoMouse()
			elseif io == thumb then
				thumb = nil
				released = os.clock()
			end
		end)
	)
	-- Alt-tabbed away mid-look: the button's release never arrives here.
	table.insert(connections, UserInputService.WindowFocusReleased:Connect(letGoMouse))
end

function FreeLook.stop()
	for _, c in connections do
		c:Disconnect()
	end
	table.clear(connections)
	letGoMouse()
	yaw, pitch = 0, 0
	thumb = nil
	paused = false
	returning = false
	released = -math.huge
	stays = false
	stayMinPitch, stayMaxPitch = nil, nil
	stayHome, stayHold = 0, 0
end

-- The look this frame, degrees: held while the button or a thumb is down
-- and for a moment after, then easing home.
function FreeLook.step(dt: number): (number, number)
	local a = asked
	if a then
		asked = nil
		if os.clock() <= a.by and not mouseDown and not thumb then
			yaw, pitch = a.yaw, a.pitch
			returning = false
			byTouch = false
			-- Counted as let go `hold` seconds from now.
			released = os.clock() + a.hold
		end
	end
	if mouseDown or thumb or (yaw == 0 and pitch == 0) then
		return yaw, pitch
	end
	if stays then
		if stayHome > 0 and os.clock() - released >= stayHold then
			local k = math.exp(-stayHome * dt)
			yaw *= k
			if stayHomePitch then
				pitch *= k
			end
			if math.abs(yaw) < 0.2 then
				yaw = 0
				if stayHomePitch and math.abs(pitch) < 0.2 then
					pitch = 0
				end
			end
		end
		return yaw, pitch
	end
	local fl = ConfigLoader.current().camera.freeLook
	if not returning then
		if os.clock() - released < (if byTouch then fl.touchHoldSeconds else fl.mouseHoldSeconds) then
			return yaw, pitch
		end
		returning = true
		fromYaw, fromPitch, returnT = yaw, pitch, 0
		returnFor = math.max(if byTouch then fl.touchReturnSeconds else fl.mouseReturnSeconds, 1e-3)
	end
	returnT += dt
	local x = math.min(returnT / returnFor, 1)
	local k = 1 - x * x * (3 - 2 * x)
	yaw, pitch = fromYaw * k, fromPitch * k
	if x >= 1 then
		yaw, pitch, returning = 0, 0, false
	end
	return yaw, pitch
end

return FreeLook
