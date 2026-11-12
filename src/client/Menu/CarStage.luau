--!strict
-- The store's stage: your own car wearing the thing picked
-- (StoreConfig.carStage; ref/garage-store-presentation.md rule 1, "The car
-- is the hero"). The car you are driving is copied, still, into a
-- ViewportFrame; the item (or every part of a set) goes on over the look
-- saved on it, through the same CarCosmetics the garage uses, and the
-- camera sits where that kind of item shows: the whole car turning for a
-- paint, a wheel for rims, a corner for lamps. Nothing leaves the client:
-- it is a picture of what TRY ON would show.
--
-- A ViewportFrame draws no lamps, particles or SurfaceGuis and makes glass
-- far clearer than the world does, so flames, tyres, tint and sun strips
-- are not shown here (CarStage.viewFor), the plates are hidden rather than
-- blank, and the lighting is the frame's own fill and one direction.
-- One live frame, well under the reference's budget of 12.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local StoreConfig = require(Shared:WaitForChild("StoreConfig"))
local CosmeticsConfig = require(Shared:WaitForChild("CosmeticsConfig"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local CarLamps = require(Shared:WaitForChild("CarLamps"))

local Client = script.Parent.Parent
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))

local CarStage = {}

export type Stage = {
	root: ViewportFrame,
	-- The items shown on the car (one, or a set's), framed by `view` (a
	-- StoreConfig.carStage.views key).
	show: (items: { CosmeticsConfig.Item }, view: string) -> (),
	destroy: () -> (),
}

local CARS_FOLDER = "Cars"
-- What a still picture has no use for.
local STRIP = { "Sound", "ParticleEmitter", "LuaSourceContainer", "Light", "BillboardGui", "SurfaceGui", "Trail", "Beam", "Highlight" }
local PLATES = { PlateFront = true, PlateRear = true }
-- What CarCosmetics built on the car being copied (its sun strip, its
-- tips): taken off the copy, which is dressed afresh, or the copy would
-- wear both the old ones and the new.
local BUILT = { LookStrip = true, LookExhaust = true }

local function calm(): boolean
	local ok, on = pcall(function(): boolean
		return GuiService.ReducedMotionEnabled
	end)
	return ok and on
end

-- The car this player has out, or nil.
local function myCar(): Model?
	local cars = Workspace:FindFirstChild(CARS_FOLDER)
	local car = if cars then cars:FindFirstChild("Car_" .. Players.LocalPlayer.Name) else nil
	if car and car:IsA("Model") and type(car:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE)) == "string" then
		return car
	end
	return nil
end

-- The view for a kind of item, or nil when the stage cannot show it.
function CarStage.viewFor(category: string): string?
	return StoreConfig.carStage.show[category]
end

-- A stage in `parent` (it fills it), or nil when there is no car to show.
function CarStage.new(parent: GuiObject): Stage?
	local source = myCar()
	if not source then
		return nil
	end
	local carId = source:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) :: string
	local saved = CarLook.decode(source:GetAttribute(CarLook.ATTRIBUTE))
	local was = source.Archivable
	source.Archivable = true
	local copy = source:Clone()
	source.Archivable = was
	if not copy then
		return nil
	end
	for _, d in copy:GetDescendants() do
		local gone = BUILT[d.Name] == true and d:IsA("Folder")
		for _, class in STRIP do
			if d:IsA(class) then
				gone = true
				break
			end
		end
		if gone then
			d:Destroy()
		elseif d:IsA("ProximityPrompt") then
			d.Enabled = false
		elseif d:IsA("BasePart") then
			d.Anchored = true
			if PLATES[d.Name] then
				-- Its numbers are a SurfaceGui, which a ViewportFrame does not
				-- draw: a blank white board otherwise.
				d.Transparency = 1
			end
		end
	end

	local cfg = StoreConfig.carStage
	local vp = Instance.new("ViewportFrame")
	vp.Name = "CarStage"
	vp.BackgroundTransparency = 1
	vp.Size = UDim2.fromScale(1, 1)
	vp.Ambient = cfg.ambient
	vp.LightColor = cfg.light
	vp.LightDirection = cfg.lightDirection
	local world = Instance.new("WorldModel")
	world.Parent = vp
	copy.Parent = world
	-- Its lamps lit, so a headlight or tail light colour shows on the lenses
	-- (CarCosmetics puts the look's colours on through CarLamps).
	copy:SetAttribute(CarLamps.HEAD, true)
	pcall(CarLamps.build, copy)
	local cam = Instance.new("Camera")
	cam.FieldOfView = cfg.fovDeg
	cam.Parent = vp
	vp.CurrentCamera = cam
	vp.Parent = parent

	-- The body's box, in the car's own frame: -Z the nose, +X its right.
	-- The body only (what is seen): the rig's unseen boxes make the model's
	-- own bounding box a fifth too big, and the car small in the frame
	-- (seen 2026-11-11).
	local frame = copy:GetPivot()
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	local okBody, handles = pcall(VehicleRig.handles, copy)
	local bodyRoot: Instance = if okBody and handles.body then handles.body else copy
	for _, d in bodyRoot:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local rel = frame:ToObjectSpace(d.CFrame)
			local h = d.Size / 2
			-- The part's box as it lies in the car's frame.
			local r, u, b = rel.RightVector, rel.UpVector, rel.LookVector
			local e = Vector3.new(
				math.abs(r.X) * h.X + math.abs(u.X) * h.Y + math.abs(b.X) * h.Z,
				math.abs(r.Y) * h.X + math.abs(u.Y) * h.Y + math.abs(b.Y) * h.Z,
				math.abs(r.Z) * h.X + math.abs(u.Z) * h.Y + math.abs(b.Z) * h.Z
			)
			lo = lo:Min(rel.Position - e)
			hi = hi:Max(rel.Position + e)
		end
	end
	local box: CFrame, size: Vector3 = copy:GetBoundingBox()
	if lo.X <= hi.X then
		box, size = frame * CFrame.new((lo + hi) / 2), hi - lo
	end
	local view: StoreConfig.StageView = cfg.views.car
	local turned = 0 -- degrees the whole-car framing has turned so far
	local shownSig = ""

	local function place()
		local at = vp.AbsoluteSize
		local aspect = if at.Y > 0 then at.X / at.Y else 1.3
		local tanV = math.tan(math.rad(cfg.fovDeg / 2))
		local tanH = tanV * aspect
		-- Far enough for the car's length across and its height up.
		local reach = math.max((size.Z / 2) / tanH, (size.Y / 2) / tanV) * cfg.margin + size.X / 2
		local yaw = math.rad(view.yawDeg + (if view.spins then turned else 0))
		local pitch = math.rad(view.pitchDeg)
		local dir = Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), -math.cos(yaw) * math.cos(pitch))
		local a = view.aim
		local aim = if a then Vector3.new(a.x * size.X / 2, (a.y - 0.5) * size.Y, -a.z * size.Z / 2) else Vector3.zero
		local target = box * aim
		-- The whole car: fitted. A close view: car lengths from its aim.
		local far = if a then size.Z * view.distance else reach * view.distance
		cam.CFrame = CFrame.lookAt(target + box:VectorToWorldSpace(dir) * far, target)
	end

	local still = calm()
	local tick = 0
	local conn = RunService.RenderStepped:Connect(function(dt: number)
		if not vp.Visible then
			return
		end
		if view.spins and not still and cfg.spinDegPerSec ~= 0 then
			turned = (turned + cfg.spinDegPerSec * dt) % 360
			-- Every other frame is plenty for a slow turn, and halves the
			-- frame's redraws on a phone.
			tick += 1
			if tick % 2 == 0 then
				place()
			end
		end
	end)
	local sized = vp:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

	local function show(items: { CosmeticsConfig.Item }, key: string)
		local v = cfg.views[key] or cfg.views.car
		local look: CarLook.Look = table.clone(saved)
		local sig = key
		for _, item in items do
			local slot = item.category :: string
			if cfg.show[slot] then
				(look :: any)[slot] = item.id
				sig ..= "|" .. item.id
			end
		end
		view = v
		if sig ~= shownSig then
			shownSig = sig
			-- On its own thread: building a tip style's mesh can yield, and
			-- this is called while the page paints.
			task.spawn(function()
				local ok, err = pcall(function()
					CarCosmetics.apply(copy, look, carId)
				end)
				if not ok then
					warn(`[CarStage] {carId}: {err}`)
				end
			end)
		end
		place()
	end

	return {
		root = vp,
		show = show,
		destroy = function()
			conn:Disconnect()
			sized:Disconnect()
			vp:Destroy()
		end,
	}
end

return CarStage
