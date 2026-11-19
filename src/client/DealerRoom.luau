--!strict
-- The dealership's floor look (DealerLook "floor") in layers, the daily case's
-- way (CaseLook; the owner, 2026-11-18: "once your done fully with this - use
-- a similar approach for the dealership"): the showroom of the enhance concept
-- dealership_A painted from the view's own eye, the car real on it.
--   * every car is framed from that one eye (GarageView.setFixedEye), fitted
--     by the field of view, so the one painting holds for all of them; the
--     camera only turns and zooms, so one flat wall of the painting behind the
--     car is exact (`wall`);
--   * the showroom's own parts, its painted outside and the turntable are
--     hidden while the painting is up; its lights stay on the car, and the
--     car turns on the painted turntable;
--   * under the car, the painting's floor projected onto the floor plane
--     (`floor`), which also covers the road and terrain beneath the hidden
--     showroom floor.
-- Numbers: GarageConfig.dealer.room; how the paintings were made:
-- tools/case_scene/README.md (the same tools).
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GarageConfig = require(Shared:WaitForChild("GarageConfig"))
local GarageView = require(script.Parent:WaitForChild("Garage"):WaitForChild("GarageView"))

local DealerRoom = {}

local on = false
local leavingNow = false
local undo: { () -> () } = {}

local function keep(fn: () -> ())
	table.insert(undo, fn)
end

local function asset(id: number): string
	return "rbxassetid://" .. tostring(id)
end

local function part(name: string, size: Vector3, cf: CFrame, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end

local function inPreview(d: Instance): boolean
	local a: Instance? = d
	while a do
		if a.Name == "GaragePreview" or a.Name == "GarageCarShadow" or a.Name == "DealerRoom" then
			return true
		end
		a = a.Parent
	end
	return false
end

local function build()
	local R = GarageConfig.dealer.room
	local vf = GarageView.viewFrame()
	if not vf or not R.wall then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "DealerRoom"
	folder.Parent = Workspace
	keep(function()
		folder:Destroy()
	end)

	-- the painting, on one wall square to the eye it was painted from
	local cam = vf * R.camera
	local th = math.tan(math.rad(R.fov / 2))
	local c = R.canvas
	local W = R.wall
	local unitH = 2 * W.depth * th
	local unitW = unitH * R.aspect
	local u0, u1 = -c.x / c.w, (c.W - c.x) / c.w
	local v0, v1 = -c.y / c.h, (c.H - c.y) / c.h
	local centre = cam.Position
		+ cam.LookVector * W.depth
		+ cam.RightVector * ((u0 + u1) / 2 - 0.5) * unitW
		- cam.UpVector * ((v0 + v1) / 2 - 0.5) * unitH
	local panelCF = CFrame.fromMatrix(centre, -cam.RightVector, cam.UpVector)
	local cols, rows = #W.tiles[1], #W.tiles
	local tw, tr = c.W / cols, c.H / rows
	local colW = (u1 - u0) * unitW / cols
	local height = (v1 - v0) * unitH
	local left = (u1 - u0) * unitW / 2
	for k = 1, cols do
		-- one panel per column (a SurfaceGui canvas past about 2048 px draws
		-- nothing); the outer two stretched `pad` frame widths further out
		local pad = W.pad * unitW
		local lo = left - k * colW - (if k == cols then pad else 0)
		local hi = left - (k - 1) * colW + (if k == 1 then pad else 0)
		local w, x = hi - lo, (hi + lo) / 2
		local col = part("Wall" .. k, Vector3.new(w, height, 0.1), panelCF * CFrame.new(x, 0, 0), folder)
		local g = Instance.new("SurfaceGui")
		g.Face = Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		g.CanvasSize = Vector2.new(tw, c.H)
		g.LightInfluence = 0
		g.Brightness = W.brightness
		g.Parent = col
		for r = 1, rows do
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Image = asset(W.tiles[r][k])
			img.ScaleType = Enum.ScaleType.Stretch
			img.Position = UDim2.fromOffset(0, (r - 1) * tr)
			img.Size = UDim2.fromOffset(tw, tr)
			img.Parent = g
		end
	end
	-- a dark solid wall behind it all (a picture this large would sort over the panels)
	local stop = part("Backstop", Vector3.new(W.depth * 8, W.depth * 5, 0.1), CFrame.fromMatrix(cam.Position + cam.LookVector * (W.depth + 20), -cam.RightVector, cam.UpVector), folder)
	stop.Transparency = 0
	stop.Material = Enum.Material.SmoothPlastic
	stop.Color = R.backstop

	-- the showroom's own parts, its painted outside and the turntable hidden
	local garage = Workspace:FindFirstChild("World") and (Workspace :: any).World:FindFirstChild("Garage")
	local hidden: { BasePart } = {}
	local faded: { [Decal]: number } = {}
	local off: { Instance } = {}
	local shadowed: { BasePart } = {}
	if garage then
		for _, d in garage:GetDescendants() do
			if inPreview(d) then
				continue
			end
			if d:IsA("BasePart") then
				-- hidden parts still cast the sun's shadows, and the painting's
				-- unlit panels still take them: no shadows from them either
				if d.LocalTransparencyModifier < 1 then
					d.LocalTransparencyModifier = 1
					table.insert(hidden, d)
				end
				if d.CastShadow then
					d.CastShadow = false
					table.insert(shadowed, d)
				end
			elseif d:IsA("Decal") then
				faded[d] = d.Transparency
				d.Transparency = 1
			elseif (d:IsA("SurfaceGui") or d:IsA("BillboardGui") or d:IsA("Beam") or d:IsA("ParticleEmitter")) and (d :: any).Enabled then
				(d :: any).Enabled = false
				table.insert(off, d)
			end
		end
	end
	keep(function()
		for _, p in hidden do
			p.LocalTransparencyModifier = 0
		end
		for d, t in faded do
			d.Transparency = t
		end
		for _, d in off do
			(d :: any).Enabled = true
		end
		for _, p in shadowed do
			p.CastShadow = true
		end
	end)

	-- the painting's floor, projected onto the floor plane from the same eye
	-- (tools/case_scene/floorbake.swift): it covers the road and terrain under
	-- the showroom's hidden floor, and from the eye it meets the wall exactly
	local F = R.floor
	-- four panels, one per cut (a 2048 canvas drew nothing either). A
	-- Top-face SurfaceGui draws its x toward the part's -Z and its y toward
	-- +X, so cut [i][j] is the i-th half along X and the j-th along -Z
	local fw, fd = (F.x[2] - F.x[1]) / 2, (F.z[2] - F.z[1]) / 2
	for ty = 1, 2 do
		for tx = 1, 2 do
			local cx = F.x[1] + fw * (ty - 0.5)
			local cz = F.z[2] - fd * (tx - 0.5)
			local fp = part("Floor" .. ty .. tx, Vector3.new(fw, 0.02, fd), vf * CFrame.new(cx, F.y, cz), folder)
			local fg = Instance.new("SurfaceGui")
			fg.Face = Enum.NormalId.Top
			fg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
			fg.CanvasSize = Vector2.new(1024, 1024)
			fg.LightInfluence = 0
			fg.Brightness = W.brightness
			fg.Parent = fp
			local img = Instance.new("ImageLabel")
			img.BackgroundTransparency = 1
			img.Image = asset(F.tiles[ty][tx])
			img.ScaleType = Enum.ScaleType.Stretch
			img.Size = UDim2.fromScale(1, 1)
			img.Parent = fg
		end
	end

	-- the car lit by the room, not by the sky: the showroom's sky lit it
	-- flat white from every side (EnvironmentDiffuseScale 1; with the sun and
	-- every lamp off it was still near white)
	local diffuse, specular, amb, out = Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.Ambient, Lighting.OutdoorAmbient
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = R.envDiffuse, R.envSpecular
	Lighting.Ambient, Lighting.OutdoorAmbient = R.ambient, R.outdoorAmbient
	keep(function()
		Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = diffuse, specular
		-- leaving the view, GarageInterior puts the world's ambient back
		-- itself, before this runs: writing the showroom's over it would
		-- leave the world lit like the showroom
		if not leavingNow then
			Lighting.Ambient, Lighting.OutdoorAmbient = amb, out
		end
	end)

	-- a contact shadow under the car, its footprint, turning with it (the
	-- garage's own shadow is too faint to hold the car on a painted floor)
	local SH = R.shadow
	local shadow = part("CarShadow", Vector3.new(1, 0.02, 1), vf, folder)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Top
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(640, 384)
	sg.LightInfluence = 0
	sg.Parent = shadow
	local simg = Instance.new("ImageLabel")
	simg.BackgroundTransparency = 1
	simg.Image = asset(SH.image)
	simg.ImageColor3 = Color3.new(0, 0, 0)
	simg.ImageTransparency = SH.transparency
	simg.Size = UDim2.fromScale(1, 1)
	simg.Parent = sg
	local sized: Model? = nil
	local foot = Vector2.new(1, 1)
	local sizedLong = "Z"
	local conn = RunService.RenderStepped:Connect(function()
		local m = GarageView.preview()
		if not m or not m.Parent then
			shadow.Transparency = 1
			sg.Enabled = false
			return
		end
		sg.Enabled = true
		if m ~= sized then
			sized = m
			-- the car's own extents, leaving out the garage's flat shadow
			local pv = m:GetPivot()
			local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.Name ~= "GarageCarShadow" and d.Transparency < 1 then
					local c = pv:PointToObjectSpace(d.Position)
					local h = d.Size / 2
					lo, hi = lo:Min(c - h), hi:Max(c + h)
				end
			end
			local size = if lo.X < hi.X then hi - lo else Vector3.new(6, 6, 16)
			-- the image's footprint is its middle 72% x 52% (ao.swift): its
			-- long side runs along the canvas's x, the part's -Z on a Top face
			foot = Vector2.new(math.max(size.X, size.Z) / SH.core.X, math.min(size.X, size.Z) / SH.core.Y)
			sizedLong = if size.X >= size.Z then "X" else "Z"
		end
		local cf = m:GetPivot()
		local long = if foot.X > 0 and sizedLong == "X" then cf.RightVector else cf.LookVector
		local yaw = math.atan2(-long.X, -long.Z)
		shadow.Size = Vector3.new(foot.Y, 0.02, foot.X)
		shadow.CFrame = CFrame.new(cf.Position.X, vf.Position.Y + SH.lift, cf.Position.Z) * CFrame.Angles(0, yaw, 0)
	end)
	keep(function()
		conn:Disconnect()
	end)
end

-- Up while the floor look is open; down for INSIDE, the list and on leaving
-- (`leaving`: the view has already put the world's own light back).
function DealerRoom.set(want: boolean, leaving: boolean?)
	if want == on then
		return
	end
	on = want
	leavingNow = leaving == true
	local R = GarageConfig.dealer.room
	GarageView.setFixedEye(if want then R.eyeDistanceM / 0.28 else nil)
	if want then
		build()
	else
		for i = #undo, 1, -1 do
			undo[i]()
		end
		table.clear(undo)
	end
end

return DealerRoom
