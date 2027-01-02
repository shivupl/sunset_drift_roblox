--!strict
-- The picture of a car you own as it is now: its paint, wheels, lights,
-- exhaust, mods and stance, on MY CARS' cards and buttons (the owner,
-- 2026-12-28: "however the preview for the mods panels works, should be the
-- same for the "my cars" menu like live update of how that exact car i own
-- looks"). Until then every one was the same painting (Make.painted).
--
-- The car is built once out of sight, dressed in its saved look, and copied
-- piece by piece into a ViewportFrame, as the MODS page's pictures are
-- (Components/ModPicture). The copy is kept while that look stands, so a menu
-- opened again shows it at once. A look saved while a picture is up redraws
-- it. The painting stays until the car can be drawn whole, and for good on a
-- phone short of memory (Ahead.short) or if the car cannot be built.
--
-- Not on MY CARS off the HUD (LOOKS' `waits`; the owner, 2027-01-02: "when i
-- click the other boxes it goes back to showing the other images instead of
-- these accurate renders"): there the small donut turns until the car is drawn,
-- the painting comes only if it cannot be, and memory does not stop it (your own
-- cars' meshes are fetched whatever the memory, AheadPlan). And your cars'
-- pictures are taken before the menu is opened (`ahead`).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local CarLamps = require(Shared:WaitForChild("CarLamps"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local CarMods = require(Shared:WaitForChild("CarMods"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local CarPlateMounts = require(Shared:WaitForChild("CarPlateMounts"))
local PreloadConfig = require(Shared:WaitForChild("PreloadConfig"))
local RealSky = require(Shared:WaitForChild("RealSky"))
local Shop = require(Shared:WaitForChild("Shop"))
local ShopConfig = require(Shared:WaitForChild("ShopConfig"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))

local Client = script.Parent.Parent
local BusyDonut = require(Client:WaitForChild("BusyDonut"))
local Ahead = require(Client:WaitForChild("Ahead"))
local CarCosmetics = require(Client:WaitForChild("CarCosmetics"))
local CarKit = require(Client:WaitForChild("CarKit"))
local CarPlates = require(Client:WaitForChild("CarPlates"))
local StandingCar = require(Client:WaitForChild("Garage"):WaitForChild("StandingCar"))
local Make = require(script.Parent:WaitForChild("Make"))

local OwnCar = {}

local player = Players.LocalPlayer

-- How a picture is taken: its eye (`fov`, `from`), its light, its shadow (two or
-- three rounds lying on the ground along the car: shares of the car's width and
-- length, and how see-through), and whether paint and glass mirror a sky.
export type Look = {
	fov: number,
	from: Vector3,
	ambient: Color3,
	light: Color3,
	lightFrom: Vector3,
	shine: boolean,
	shadow: { { number } },
	-- How far aside the LAYERS are drawn and the smallest piece kept (LEAST), as a
	-- share of what those say; nil: all of it.
	fine: number?,
	-- The donut while it is made, not the painting.
	waits: boolean?,
}
local LOOKS: { [string]: Look } = {
	-- The garage's cards and its MY CARS button: as the paintings have the car
	-- (its nose to the left, low enough to stand over you, a lens short enough
	-- that the near wheel is the big one), a low warm sun on the nose, the side
	-- in cool shade. (The owner, 2026-12-28, of the look below there: "undo the
	-- changes you just made to the garage one".)
	garage = {
		fov = 20,
		from = Vector3.new(-1, 0.3, -1).Unit,
		ambient = Color3.fromRGB(114, 110, 133),
		light = Color3.fromRGB(246, 217, 183),
		lightFrom = Vector3.new(0.14, -0.75, 0.64),
		shine = false,
		shadow = { { 1.75, 1.25, 0.05 }, { 1.3, 1.1, 0 } },
	},
	-- The MY CARS page, off the HUD's CARS (the owner, 2026-12-28: "for the right
	-- side pannel for my cars try to visually imrpove the car previews there",
	-- "the cars game panel ... in the main hud"): a warm sun on the bonnet and the
	-- nose, the side a step darker, the sky in the paint, and a dark shadow close
	-- under the floor (laid twice), which stands its tyres on the ground; under
	-- the garage's grey light a white car was a flat shape. The angle is the
	-- garage's: one turned further to you was tried ("keep the angle as it was
	-- before just improve it visually").
	page = {
		fov = 20,
		from = Vector3.new(-1, 0.3, -1).Unit,
		ambient = Color3.fromRGB(84, 80, 108),
		light = Color3.fromRGB(238, 210, 178),
		lightFrom = Vector3.new(0.12, -0.8, 0.6),
		shine = true,
		shadow = { { 1.5, 1.25, 0.1 }, { 1.12, 1.04, 0 }, { 1.12, 1.04, 0.2 } },
		waits = true,
	},
}
-- A phone's ribbon: the page's car, drawn finer. Sizes here are points, and a
-- phone has three pixels to one where the owner's screen has two at most, so
-- layers half a point aside doubled every edge there and pieces that show were
-- left out (the owner, 2027-01-02: "the car previews look horrible on phone").
LOOKS.phone = table.clone(LOOKS.page)
LOOKS.phone.fine = 2 / 3
-- What a shining look's paint and glass mirror: the game's sunset sky, in the
-- picture with the car. `dark`, `pale`: how much of it black and white paint
-- show (at a white car's share a black one went grey); a paint with more shine
-- of its own keeps that, and a matte one has none.
local SHINE = { box = "sunset", dark = 0.02, pale = 0.12, glass = 0.18, matte = "finish_matte" }
-- Glass is this much less see-through than on the car, or the picture's sky
-- shows through the cabin.
local GLASS = 0.7
-- A piece's box is bigger than the piece, which is round at its corners: the
-- car is fitted by its boxes' faces, each this share as wide. What still
-- stands past the box has this much more picture to stand in.
local FACE, ROOM = 0.6, 1.15
-- A piece smaller than this (studs) is measured as a point.
local SMALL = 1.5
-- What stands for a generated grille (`pictured`): a share of its size, and how
-- far towards the car it is moved, a share of its depth. (A grille bows back at
-- its ends: a block as deep as it is stuck out at the corner.)
local GRILLE = { size = Vector3.new(0.92, 0.95, 0.3), back = 0.35, color = Color3.fromRGB(22, 21, 24) }
-- The engine draws a ViewportFrame with hard, stepped edges, and at a card's
-- size they are most of the picture. So it is drawn four times, each a part of
-- a pixel aside, and laid over one another in equal shares: across, up (in
-- pixels), and how see-through that layer is.
local LAYERS: { { number } } = { { 0, 0, 0 }, { 0.5, 0, 1 / 2 }, { 0, 0.5, 2 / 3 }, { 0.5, 0.5, 3 / 4 } }
-- A piece smaller than this many pixels in its box is left out.
local LEAST = 1.2
-- Built this far under the camera, where nothing is seen.
local UNDER = 160
-- How long after a look is saved its picture is taken again: the car's own
-- attribute and the profile's come a moment apart.
local SETTLE = 0.25
-- The donut: shown after this long (a quick one never flickers), and given up
-- for the painting after this long (18 cars seen at once took 17 s, one by one).
-- `foot`: on a phone it stands in this much over the box's foot, pixels: the
-- picked car's box rises out of its bar, and its middle is the bar's edge.
local WAIT = { after = 0.25, most = 30, foot = 44 }
-- How often a picture taken ahead is tried when the car is short of a mesh.
local TRIES = 3
-- How see-through a picture is until all of it can be drawn (at 1 the engine
-- draws nothing, so it would fetch nothing).
local UNSEEN = 0.999

type Shot = { key: string, port: ViewportFrame, points: { Vector3 } }
type View = { carId: string, look: Look, box: GuiObject, list: ScrollingFrame?, key: string, ports: { ViewportFrame }, shadows: { ImageLabel }, shown: (on: boolean) -> (), settle: (() -> ())?, up: boolean? }

local kept: { [string]: Shot } = {} -- by car
local views: { [GuiObject]: View } = {}
local queue: { string } = {}
local running = false
local later: { [string]: boolean } = {} -- cars short of a mesh, asked for again
local early: { [string]: number } = {} -- cars taken ahead: tries left

-- A pack's car as it comes, not yours as you have it: "pack:starter", or
-- "pack:starter:F1" with those body mods on (OwnCar.pack). Drawn by the same
-- hand as one of yours.
local function lookOf(id: string): (string, CarLook.Look)
	local packId, word = string.match(id, "^pack:(%w+):?(.*)$")
	local pack = if packId then ShopConfig.packs[packId] else nil
	if not pack then
		return id, StandingCar.savedLook(id)
	end
	local look = Shop.packLook(pack) :: any
	look.mods = if word ~= "" then word else nil
	return pack.car, look
end

function OwnCar.pack(packId: string, word: string?): string
	return `pack:{packId}` .. (if word then ":" .. word else "")
end

local function keyOf(id: string): string
	local out: { string } = {}
	local _, look = lookOf(id)
	for slot, value in look :: { [string]: any } do
		if slot ~= "plate" then
			table.insert(out, `{slot}={value}`)
		end
	end
	table.sort(out)
	return table.concat(out, "|")
end

-- The car, copied in its own space (its nose along -Z).
-- A piece for the picture. A generated mesh (three cars still have some,
-- tools/carbody/README.md) turns into a plain box once the car it was made for
-- goes, and the picture outlives its car: the Hailuks stood there with a box for
-- a cabin. So of those, what is in the cabin is left out, and a piece of the
-- outside (they are grilles) is a thin dark block at the back of its room.
local function pictured(part: BasePart): BasePart?
	if part:IsA("MeshPart") and part.MeshContent.SourceType == Enum.ContentSourceType.Object then
		if string.find(part.Name, "Interior") or string.find(part.Name, "SteeringWheel") then
			return nil
		end
		local block = Instance.new("Part")
		block.Name = part.Name
		block.Size = part.Size * GRILLE.size
		block.Color = GRILLE.color
		block.Material = Enum.Material.SmoothPlastic
		return block
	end
	local copy = part:Clone()
	for _, d in copy:GetDescendants() do
		if not d:IsA("SurfaceAppearance") and not d:IsA("DataModelMesh") and not d:IsA("Decal") then
			d:Destroy()
		end
	end
	return copy
end

local function skyOf(): Sky
	local box = RealSky.boxes[SHINE.box]
	local sky = Instance.new("Sky")
	sky.SkyboxBk, sky.SkyboxDn, sky.SkyboxFt = box.bk, box.dn, box.ft
	sky.SkyboxLf, sky.SkyboxRt, sky.SkyboxUp = box.lf, box.rt, box.up
	return sky
end

-- Whether all of the car is here to be drawn, once its meshes (and its mods')
-- have been waited for. A picture is kept, so none is taken of a car short of a
-- piece (the owner, 2026-12-28: "there are these blocks that sometimes show up").
local function whole(id: string): boolean
	local carId, look = lookOf(id)
	local entry = ConfigLoader.entry(carId)
	BodyBuilder.preload(entry, PreloadConfig.viewMeshSeconds)
	if BodyBuilder.missing(entry) > 0 then
		return false
	end
	if look.mods then
		local need = CarMods.needed(carId, look.mods, look)
		BodyBuilder.fetchIds(need)
		for _, id in need do
			if not BodyBuilder.has(id) then
				return false
			end
		end
	end
	return true
end

local function take(id: string, key: string): Shot?
	local carId, look = lookOf(id)
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = "OwnCarPicture"
	folder.Parent = Workspace
	local port: ViewportFrame? = nil
	local points: { Vector3 } = {}
	local ok, err = pcall(function(): any
		local at = CFrame.new(camera.CFrame.Position - Vector3.yAxis * UNDER)
		local model = StandingCar.build(carId, "Car", at, folder, PreloadConfig.viewMeshSeconds)
		RunService.Heartbeat:Wait() -- (each step on a frame of its own)
		CarLamps.build(model)
		CarKit.fetch(model, carId, look)
		CarCosmetics.apply(model, look, carId)
		RunService.Heartbeat:Wait()
		local mounts = CarPlateMounts.cars[carId]
		if mounts then
			model:SetAttribute("Plate", StandingCar.plateFor(carId))
			CarPlates.place(model, mounts)
		end
		local parts: { BasePart } = {}
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.CastShadow = false
				table.insert(parts, d)
			end
		end
		Ahead.ready(parts :: any, PreloadConfig.pictureSeconds)
		local base = VehicleRig.handles(model).chassis.CFrame
		local p = Instance.new("ViewportFrame")
		p.Name = "OwnCar"
		p.BackgroundTransparency = 1
		p.Size = UDim2.fromScale(1, 1)
		local matte = (look :: { [string]: any }).finish == SHINE.matte
		for i, part in parts do
			if i % PreloadConfig.warmPieces == 0 then
				RunService.Heartbeat:Wait()
			end
			local copy = if part.Parent and part.Transparency < 0.95 then pictured(part) else nil
			if copy then
				copy.Anchored = true
				copy.CFrame = base:ToObjectSpace(part.CFrame)
				if copy.ClassName ~= part.ClassName then -- a grille's block
					copy.Position -= Vector3.zAxis * math.sign(copy.Position.Z) * part.Size.Z * GRILLE.back
				end
				if part.Transparency > 0.3 and part.Transparency < 0.8 and not string.find(part.Name, "Lamp") then
					copy.Transparency = part.Transparency * GLASS
					copy:SetAttribute("Shine", math.max(copy.Reflectance, SHINE.glass))
				elseif part:GetAttribute("Painted") and not matte then
					local _, _, pale = part.Color:ToHSV()
					copy:SetAttribute("Shine", math.max(copy.Reflectance, SHINE.dark + (SHINE.pale - SHINE.dark) * pale))
				end
				copy.Parent = p
				local h = part.Size / 2
				if part.Size.Magnitude < SMALL then
					table.insert(points, copy.CFrame.Position)
					continue
				end
				for corner = 0, 7 do
					local x = if corner % 2 == 0 then -h.X else h.X
					local y = if corner // 2 % 2 == 0 then -h.Y else h.Y
					local z = if corner // 4 == 0 then -h.Z else h.Z
					table.insert(points, copy.CFrame * Vector3.new(x, y * FACE, z * FACE))
					table.insert(points, copy.CFrame * Vector3.new(x * FACE, y, z * FACE))
					table.insert(points, copy.CFrame * Vector3.new(x * FACE, y * FACE, z))
				end
			end
		end
		port = p
		return nil
	end)
	folder:Destroy()
	local p = port
	if not ok or not p or #points == 0 then
		if not ok then
			warn(`[OwnCar] no picture of {carId}: {err}`)
		end
		if p then
			p:Destroy()
		end
		return nil
	end
	return { key = key, port = p, points = points }
end

-- Whether a box is on the screen, or no further off in its list than one
-- list's length.
local function inSight(v: View): boolean
	local list = v.list
	if not list then
		return true
	end
	local lo, hi = list.AbsolutePosition - list.AbsoluteWindowSize, list.AbsolutePosition + list.AbsoluteWindowSize * 2
	local a, b = v.box.AbsolutePosition, v.box.AbsolutePosition + v.box.AbsoluteSize
	return b.X > lo.X and a.X < hi.X and b.Y > lo.Y and a.Y < hi.Y
end

-- Whether the same picture already stands in another box on the screen (the card
-- that was tapped): then all of it can be drawn.
local function standing(v: View, key: string): boolean
	for _, o in views do
		if o ~= v and o.up and o.carId == v.carId and o.key == key and inSight(o) then
			return true
		end
	end
	return false
end

-- The donut in a box whose car is not drawn yet, in the painting's place.
local function await(v: View)
	local place = Make.frame(v.box, "Wait")
	place.Size = UDim2.fromScale(1, 1)
	place.ZIndex = 8
	if v.look == LOOKS.phone then
		place.AnchorPoint = Vector2.new(0, 1)
		place.Position = UDim2.fromScale(0, 1)
		place.Size = UDim2.new(1, 0, 0, WAIT.foot)
	end
	local began = os.clock()
	local draw: ((t: number, a: number) -> ())? = nil
	local step: RBXScriptConnection? = nil
	local function settle()
		v.settle = nil
		if step then
			step:Disconnect()
		end
		place:Destroy()
	end
	v.settle = settle
	v.shown(true)
	step = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		if views[v.box] ~= v then
			settle()
		elseif t > WAIT.most then
			settle()
			v.shown(false)
		elseif t > WAIT.after then
			local d = draw or BusyDonut.build(place, true)
			draw = d
			d(t, math.min(1, (t - WAIT.after) / 0.15))
		end
	end)
end

-- Lays a shot in its box: the car as large as the box holds, standing on the
-- box's foot in the middle.
local function lay(v: View, shot: Shot)
	local box, look = v.box, v.look
	local size = box.AbsoluteSize
	local aspect = math.max(size.X, 1) / math.max(size.Y, 1)
	-- (A pack's car in its mods stands where it stands without them, or it would
	-- jump as one follows the other.)
	local plain = kept[string.match(v.carId, "^pack:%w+") or ""]
	local points = if plain then plain.points else shot.points
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, p in points do
		lo, hi = lo:Min(p), hi:Max(p)
	end
	local tall = 2 * math.tan(math.rad(look.fov) / 2) -- the view's height a stud away
	local aim = (lo + hi) / 2
	local distance = (hi - lo).Magnitude / tall
	local at = CFrame.identity
	local left, right, low, high = 0, 0, 0, 0
	-- Where the car falls in the picture; then closer and across until it fits.
	for _ = 1, 4 do
		at = CFrame.lookAt(aim + look.from * distance, aim)
		left, right, low, high = math.huge, -math.huge, math.huge, -math.huge
		for _, p in points do
			local q = at:PointToObjectSpace(p)
			local x, y = q.X / -q.Z, q.Y / -q.Z
			left, right = math.min(left, x), math.max(right, x)
			low, high = math.min(low, y), math.max(high, y)
		end
		local grow = math.max((right - left) / (tall * aspect), (high - low) / tall)
		aim += (at.RightVector * (left + right) / 2 + at.UpVector * (low + high) / 2) * distance
		distance *= grow
	end
	-- (A car wider than the box is tall stands on its foot, not in its middle.)
	at = CFrame.lookAt(aim + look.from * distance, aim)
	local spare = (tall - (high - low)) / 2
	at += at.UpVector * spare * distance
	local pixel = tall / math.max(size.Y, 1) * (look.fine or 1)
	local first = shot.port:Clone()
	first.Ambient, first.LightColor, first.LightDirection = look.ambient, look.light, look.lightFrom
	for _, part in first:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		if part.Size.Magnitude < LEAST * pixel * distance then
			part:Destroy()
		elseif look.shine then
			part.Reflectance = part:GetAttribute("Shine") :: number? or part.Reflectance
		end
	end
	if look.shine then
		skyOf().Parent = first
	end
	-- Seen once all of it can be drawn: the engine lets go of meshes nothing on the
	-- screen uses, and a picture made a minute before its menu opened came in piece
	-- by piece (2027-01-02; a copy kept on the screen, all but clear, did not hold
	-- them).
	local unready = look.waits == true and not standing(v, shot.key)
	local ports: { ViewportFrame } = {}
	local fov = 2 * math.deg(math.atan(tall / 2 * ROOM))
	for i, layer in LAYERS do
		local port = if i == 1 then first else first:Clone()
		local cam = Instance.new("Camera")
		cam.FieldOfView = fov
		cam.CFrame = at * CFrame.Angles(layer[2] * pixel, layer[1] * pixel, 0)
		cam.Parent = port
		port.CurrentCamera = cam
		port.ImageTransparency = if unready then UNSEEN else layer[3]
		port.AnchorPoint = Vector2.new(0.5, 0.5)
		port.Position = UDim2.fromScale(0.5, 0.5)
		port.Size = UDim2.fromScale(ROOM, ROOM)
		port.ZIndex = 2 + i
		ports[i] = port
	end
	local old, oldShadows = v.ports, v.shadows
	-- Where a point falls in the box, in box heights from its middle.
	local function seen(p: Vector3): Vector2
		local q = at:PointToObjectSpace(p)
		return Vector2.new(q.X, -q.Y) / -q.Z / tall
	end
	-- A round lying on the ground is an ellipse from here: its long and short
	-- way, from what the car's width and length become.
	local ground = Vector3.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
	local shadows: { ImageLabel } = {}
	for _, s in look.shadow do
		local x, z = Vector3.xAxis * (hi.X - lo.X) / 2 * s[1], Vector3.zAxis * (hi.Z - lo.Z) / 2 * s[2]
		local x1, x2, z1, z2 = seen(ground - x), seen(ground + x), seen(ground - z), seen(ground + z)
		local a, b, middle = (x2 - x1) / 2, (z2 - z1) / 2, (x1 + x2 + z1 + z2) / 4
		local t = 0.5 * math.atan2(2 * a:Dot(b), a:Dot(a) - b:Dot(b))
		local long, short = a * math.cos(t) + b * math.sin(t), b * math.cos(t) - a * math.sin(t)
		local shadow = Make.image(box, "OwnShadow", Make.art.spot, Color3.new(0, 0, 0), s[3])
		shadow.AnchorPoint = Vector2.new(0.5, 0.5)
		shadow.Position = UDim2.fromScale(0.5 + middle.X / aspect, 0.5 + middle.Y)
		shadow.Size = UDim2.fromScale(2 * long.Magnitude / aspect, 2 * short.Magnitude)
		shadow.Rotation = math.deg(math.atan2(long.Y, long.X))
		shadow.Visible = not unready
		table.insert(shadows, shadow)
	end
	for _, port in ports do
		port.Parent = box
	end
	v.ports, v.shadows, v.key = ports, shadows, shot.key
	local function reveal()
		for _, port in old do
			port:Destroy()
		end
		for _, shadow in oldShadows do
			shadow:Destroy()
		end
		if v.ports ~= ports or views[box] ~= v then
			return
		end
		for i, port in ports do
			port.ImageTransparency = LAYERS[i][3]
		end
		for _, shadow in shadows do
			shadow.Visible = true
		end
		local settle = v.settle
		if settle then
			settle()
		end
		v.up = true
		v.shown(true)
	end
	if not unready then
		reveal()
		return
	end
	if #old == 0 and not v.settle then
		await(v)
	end
	task.spawn(function()
		Ahead.ready(first:GetChildren(), PreloadConfig.pictureSeconds)
		reveal()
	end)
end

local function wanted(carId: string): boolean
	if early[carId] then
		return true
	end
	for _, v in views do
		if v.carId == carId and v.box:IsDescendantOf(game) and inSight(v) then
			return true
		end
	end
	return false
end

local ask: (carId: string, first: boolean?) -> ()

local function work()
	if running then
		return
	end
	running = true
	task.spawn(function()
		while #queue > 0 do
			local carId = table.remove(queue, 1) :: string
			if wanted(carId) then
				local key = keyOf(carId)
				local have = kept[carId]
				if (not have or have.key ~= key) and not whole(carId) then
					local left = early[carId] or 0
					if left > 1 then
						early[carId] = left - 1
					else
						early[carId] = nil
					end
					-- (The painting stays up; the others need not wait for it.)
					if not later[carId] then
						later[carId] = true
						task.delay(PreloadConfig.pictureAgainSeconds, function()
							later[carId] = nil
							ask(carId)
						end)
					end
				elseif not have or have.key ~= key then
					local shot = take(carId, key)
					if shot then
						if have then
							have.port:Destroy()
						end
						kept[carId] = shot
						have = shot
					end
					early[carId] = nil
				else
					early[carId] = nil
				end
				if have and have.key == key then
					for _, v in views do
						if v.carId == carId and v.key ~= key and v.box:IsDescendantOf(game) then
							-- (One that fails must not stop the ones after it.)
							local ok, err = pcall(lay :: (...any) -> any, v, have)
							if not ok then
								warn(`[OwnCar] {carId}: {err}`)
							end
						end
					end
				end
				RunService.Heartbeat:Wait()
			end
		end
		running = false
	end)
end

-- `first`: before the others (the car picked, shown large).
function ask(carId: string, first: boolean?)
	local at = table.find(queue, carId)
	if at and first then
		table.remove(queue, at)
		at = nil
	end
	if not at then
		table.insert(queue, if first then 1 else #queue + 1, carId)
	end
	work()
end

-- Draws `carId` in `box` and keeps it as the car is until the box goes.
-- `shown` is told once the car stands there: take the painting away. `look`: of
-- LOOKS (nil: the garage's).
function OwnCar.draw(box: GuiObject, carId: string, shown: (on: boolean) -> (), look: string?)
	local up = views[box]
	if up and up.carId == carId then
		up.shown = shown
		shown(#up.ports > 0)
		return
	end
	OwnCar.clear(box)
	local how = LOOKS[look or "garage"]
	local have = kept[carId]
	if not have and not how.waits and Ahead.short() then
		return
	end
	local list = box:FindFirstAncestorOfClass("ScrollingFrame")
	local v: View = { carId = carId, look = how, box = box, list = list, key = "?", ports = {}, shadows = {}, shown = shown }
	views[box] = v
	local moved: RBXScriptConnection? = nil
	if list then
		-- (Scrolled into sight: its turn.)
		moved = list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if views[box] == v and v.key ~= keyOf(carId) and inSight(v) then
				ask(carId)
			end
		end)
	end
	box.Destroying:Once(function()
		if moved then
			moved:Disconnect()
		end
		if views[box] == v then
			views[box] = nil
		end
	end)
	-- (One taken before its look last changed stands there until the new one is.)
	if have and box.AbsoluteSize.Y > 1 then
		lay(v, have)
	elseif how.waits then
		await(v)
	end
	if v.key ~= keyOf(carId) then
		-- (A card is sized after it asks for its picture.)
		task.defer(ask, carId, list == nil)
	end
end

-- Takes the picture off a box (another car goes in it).
function OwnCar.clear(box: GuiObject)
	local v = views[box]
	if not v then
		return
	end
	views[box] = nil
	local settle = v.settle
	if settle then
		settle()
	end
	for _, port in v.ports do
		port:Destroy()
	end
	for _, shadow in v.shadows do
		shadow:Destroy()
	end
	v.shown(false)
end

-- Takes a car's picture before a box asks for it; yields until it is there, or
-- cannot be.
function OwnCar.ahead(carId: string)
	local have = kept[carId]
	if have and have.key == keyOf(carId) then
		return
	end
	early[carId] = TRIES
	ask(carId)
	while early[carId] do
		task.wait(0.1)
	end
end

-- A look saved: the pictures up are taken again if theirs is another now.
player:GetAttributeChangedSignal("Looks"):Connect(function()
	task.delay(SETTLE, function()
		local asked: { [string]: boolean } = {}
		for _, v in views do
			if not asked[v.carId] then
				asked[v.carId] = true
				if v.key ~= keyOf(v.carId) then
					ask(v.carId)
				end
			end
		end
	end)
end)

return OwnCar
