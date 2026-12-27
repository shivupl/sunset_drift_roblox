--!strict
-- Your own car wearing something you do not own yet, as a picture in a box
-- (the owner, 2026-11-18, of a drop on the store's TODAY: "when u click on
-- it it should open another like confirm page/popup with this showing [the
-- car in that paint; the car with that flame at its exhaust]").
--
-- The car is the one you are driving, as it stands in the world: it is
-- dressed in the look to show, copied, and dressed back, all at once, so the
-- copy carries every part where the world had it (a ViewportFrame solves no
-- welds, so a car built inside one would fall apart). The copy stands in a
-- ViewportFrame under its own light. A ViewportFrame draws no particles, so
-- a flame is a picture laid where the car's exhaust comes out.
--
-- With no car out (on foot), there is nothing to show and `show` says so:
-- the caller draws the thing itself instead.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local Client = script.Parent.Parent
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local Make = require(script.Parent:WaitForChild("Make"))

local CarPreview = {}

export type Flame = { image: string, tint: Color3, core: Color3? }
export type View = "front" | "rear"

-- The picture's eye and light. `fov`: a long lens, so the car is not bent.
-- `front`, `rear`: where the eye stands, as a direction from the car's
-- middle in its own space (x its right, y up, z its tail). `fit`: the
-- eye's distance as a share of the one at which the car's widest face just
-- fills the box (under 1: a car seen from a corner is narrower than that
-- face); `back`: plus this share of the car's depth along the eye's line.
-- `lift`: the eye aims this share of the car's height above its middle, so
-- the car sits lower in the box, its wheels on the box's floor.
-- The light is the dealership window's (Dealer's WINDOW: a warm key from
-- the front left over a neutral ambient), a little brighter, since the
-- box's ground is dark.
local EYE = {
	fov = 24,
	front = Vector3.new(0.72, 0.3, -1),
	rear = Vector3.new(0.78, 0.3, 1),
	fit = 1,
	back = 0.3,
	lift = 0.14,
	-- With a flame to show: this much farther back, and the eye aims this
	-- share of the car's length past its tail, so the flame has room.
	flameFit = 1.14,
	flameAim = 0.14,
	ambient = Color3.fromRGB(170, 160, 156),
	light = Color3.fromRGB(255, 226, 196),
	lightFrom = Vector3.new(0.5, -0.6, 0.45),
}
-- The car's shadow on the box's floor: how dark (its transparency), how
-- much wider than the car is drawn, how tall as a share of the box.
local SHADOW = { alpha = 0.05, wide = 1.2, tall = 0.24 }
-- A flame's picture where the exhaust comes out: its height as a share of
-- the box's, how wide for that height, and the smaller hot copy at its root.
local FLAME = { h = 0.26, aspect = 4 / 3, core = 0.6 }

local function myCar(): Model?
	local cars = Workspace:FindFirstChild("Cars")
	if not cars then
		return nil
	end
	local player = Players.LocalPlayer
	for _, m in cars:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("OwnerUserId") == player.UserId then
			return m
		end
	end
	return nil
end

-- Whether there is a car to show.
function CarPreview.ready(): boolean
	return myCar() ~= nil
end

-- Draws the car in `box` wearing `wear` (a slot's item each), seen from
-- `view`; `flame` lays a flame at its exhaust. Returns what clears it, or
-- nil when there was no car to show (nothing is drawn then).
function CarPreview.show(box: GuiObject, wear: { [string]: string }, view: View, flame: Flame?): (() -> ())?
	local car = myCar()
	if not car then
		return nil
	end
	local carId = car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)
	if type(carId) ~= "string" then
		return nil
	end
	local worn = CarLook.decode(car:GetAttribute(CarLook.ATTRIBUTE))
	local shown = table.clone(worn) :: any
	for slot, id in wear do
		shown[slot] = id
	end
	return CarPreview.of(box, car, carId, worn, shown, view, flame)
end

-- The same of any built car (the garage's on its turntable, for the MODS
-- page's builds): dressed in `shown`, copied, dressed back in `worn`.
-- `closer`: the eye at this share of its usual distance (a small box).
function CarPreview.of(box: GuiObject, car: Model, carId: string, worn: CarLook.Look, shown: CarLook.Look, view: View, flame: Flame?, closer: number?): (() -> ())?
	-- Dressed, copied, dressed back. A copy that failed still leaves the
	-- real car in its own look.
	local copy: Model? = nil
	local ok, err = pcall(function()
		CarCosmetics.apply(car, shown, carId)
		copy = car:Clone()
	end)
	pcall(CarCosmetics.apply, car, worn, carId)
	if not ok or not copy then
		warn(`[CarPreview] no picture of the car: {err}`)
		return nil
	end
	local model = copy :: Model
	for _, d in model:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Light") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	-- (The driver, seated: a character welded into the copy.)
	for _, d in model:GetDescendants() do
		if d:IsA("Humanoid") and d.Parent then
			d.Parent:Destroy()
		end
	end

	local port = Instance.new("ViewportFrame")
	port.Name = "Car"
	port.BackgroundTransparency = 1
	port.Size = UDim2.fromScale(1, 1)
	port.Ambient = EYE.ambient
	port.LightColor = EYE.light
	port.LightDirection = EYE.lightFrom
	port.Parent = box
	model.Parent = port

	-- The car's own frame (the chassis's: x its right, y up, its nose along
	-- Look), moved to the middle of what of the car can be seen: the rig's
	-- own parts are clear boxes larger than the body, so the model's
	-- bounding box would stand the eye too far back.
	local base: CFrame
	local okRig, handles = pcall(VehicleRig.handles, model)
	if okRig then
		base = handles.chassis.CFrame
	else
		base = (model:GetBoundingBox())
	end
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.95 then
			local h = d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local p = base:PointToObjectSpace(d.CFrame:PointToWorldSpace(Vector3.new(h.X * sx, h.Y * sy, h.Z * sz)))
						lo, hi = lo:Min(p), hi:Max(p)
					end
				end
			end
		end
	end
	if lo.X > hi.X then
		port:Destroy()
		return nil
	end
	local size = hi - lo
	-- The middle of the car, and the ground under it.
	local frame = base * CFrame.new((lo + hi) / 2)
	local cam = Instance.new("Camera")
	cam.FieldOfView = EYE.fov
	cam.Parent = port
	port.CurrentCamera = cam
	local dir = (if view == "rear" then EYE.rear else EYE.front).Unit
	-- Far enough that the car, seen at this angle, fits the box's width and
	-- its height the box's height.
	local aspect = math.max(box.AbsoluteSize.X, 1) / math.max(box.AbsoluteSize.Y, 1)
	local half = math.rad(EYE.fov) / 2
	local across = math.abs(dir.X) * size.Z + math.abs(dir.Z) * size.X
	local deep = math.abs(dir.X) * size.X + math.abs(dir.Z) * size.Z
	local fit = EYE.fit * (if flame then EYE.flameFit else 1)
	local distance = (math.max(across / 2 / (math.tan(half) * aspect), size.Y / 2 / math.tan(half)) * fit + deep * EYE.back) * (closer or 1)
	local aim = frame * Vector3.new(0, size.Y * EYE.lift, if flame then size.Z * EYE.flameAim else 0)
	local eye = frame:PointToWorldSpace(dir * distance)
	-- (Up is the car's own: it may stand on a slope.)
	cam.CFrame = CFrame.lookAt(eye, aim, frame.UpVector)
	-- (Drawn that large, the near end leaves the box first: the eye turns to
	-- the middle of what is seen of the car.)
	if closer then
		local low, high = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
		for corner = 0, 7 do
			local at = size / 2 * Vector3.new(if corner % 2 == 0 then -1 else 1, if corner // 2 % 2 == 0 then -1 else 1, if corner // 4 == 0 then -1 else 1)
			local p = cam.CFrame:PointToObjectSpace(frame * at)
			local flat = Vector2.new(p.X, p.Y) / math.max(-p.Z, 0.01)
			low, high = low:Min(flat), high:Max(flat)
		end
		-- (Part of the way: a car is rounder than its box, so the box's near
		-- corner stands out farther than its nose does.)
		local middle = (low + high) / 2 * 0.6
		cam.CFrame *= CFrame.Angles(0, -math.atan(middle.X), 0) * CFrame.Angles(math.atan(middle.Y), 0, 0)
	end
	local ty = math.tan(half)
	-- Where a point of the world falls in the box, as shares of it.
	local function seen(world: Vector3): Vector2?
		local p = cam.CFrame:PointToObjectSpace(world)
		if p.Z >= 0 then
			return nil
		end
		return Vector2.new(0.5 + (p.X / -p.Z) / (ty * aspect) / 2, 0.5 - (p.Y / -p.Z) / ty / 2)
	end

	-- Its shadow on the box's floor: a soft dark pool under the car, as wide
	-- as the car is drawn.
	local under = seen(frame * Vector3.new(0, -size.Y / 2, 0))
	if under then
		local wide = across / (2 * ty * aspect * distance)
		local shadow = Make.image(box, "Shadow", Make.art.spot, Color3.new(0, 0, 0), SHADOW.alpha)
		shadow.AnchorPoint = Vector2.new(0.5, 0.5)
		shadow.Position = UDim2.fromScale(under.X, under.Y)
		shadow.Size = UDim2.fromScale(wide * SHADOW.wide, SHADOW.tall)
		shadow.ZIndex = port.ZIndex - 1
	end

	-- A flame, where the first exhaust comes out.
	if flame then
		local outlets = CarCosmetics.outlets(model)
		local at: Vector3? = if outlets[1] then outlets[1].WorldPosition else nil
		if not at then
			-- No built outlet: the tail's corner on the eye's side, low.
			at = frame:PointToWorldSpace(Vector3.new(math.sign(dir.X) * size.X * 0.28, -size.Y * 0.3, size.Z / 2))
		end
		local spot = seen(at :: Vector3)
		if spot then
			local sx, sy = spot.X, spot.Y
			-- It leaves the car toward the picture's near side.
			local right = cam.CFrame:VectorToObjectSpace(frame.LookVector * -1).X >= 0
			local function lick(name: string, color: Color3, grow: number, z: number)
				local f = Make.image(box, name, flame.image, color)
				f.ScaleType = Enum.ScaleType.Fit
				f.AnchorPoint = Vector2.new(0, 0.5)
				f.Position = UDim2.fromScale(sx, sy)
				f.Size = UDim2.fromScale(FLAME.h * FLAME.aspect * grow / aspect, FLAME.h * grow)
				f.ZIndex = z
				if not right then
					f.AnchorPoint = Vector2.new(1, 0.5)
					f.Rotation = 180
				end
			end
			lick("Flame", flame.tint, 1, port.ZIndex + 1)
			if flame.core then
				lick("FlameCore", flame.core, FLAME.core, port.ZIndex + 2)
			end
		end
	end

	return function()
		port:Destroy()
		for _, name in { "Flame", "FlameCore", "Shadow" } do
			local f = box:FindFirstChild(name)
			if f then
				f:Destroy()
			end
		end
	end
end

return CarPreview
