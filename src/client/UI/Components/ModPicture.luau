--!strict
-- The picture on a card of the garage's MODS page (Shared.CarMods): the
-- option's own pieces, stood in a small still 3D view; a colour alone for an
-- option that only recolours; the car's side for a stance; the whole car for
-- a ready-made build (CarPreview). Drawn once its meshes have loaded; still
-- after that.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local ConfigLoader = require(Shared:WaitForChild("ConfigLoader"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local CarPreview = require(UI:WaitForChild("CarPreview"))
local CarCosmetics = require(UI.Parent:WaitForChild("CarCosmetics"))

local ModPicture = {}

-- The view's lens and light, as CarPreview's. The eye stands on the piece's
-- own side of the car: in front of what is at the nose, behind what is at the
-- tail, outside a wheel.
local EYE = {
	fov = 24,
	ambient = Color3.fromRGB(170, 160, 156),
	light = Color3.fromRGB(255, 226, 196),
	lightFrom = Vector3.new(0.5, -0.6, 0.45),
	room = 1.08,
}
-- The stance's drawing, in shares of the tile: the ground line, two wheels,
-- the body over them; a drop is drawn this many times larger than it is.
local STANCE = { drop = 3.2, wheelR = 0.13, wheelY = 0.7, front = 0.22, rear = 0.78, bodyH = 0.17, bodyY = 0.5, carM = 4.8 }

-- A build's car, drawn larger than the store's: the box is small.
local BUILD_CLOSER = 0.86

type Item = { name: string, piece: any, id: number, at: CFrame }

local function ground(tile: Frame)
	-- A dusk ground the black parts and the white car both stand out on.
	tile.BackgroundColor3 = Theme.color.line
	local edge = tile:FindFirstChildOfClass("UIStroke")
	if edge then
		edge:Destroy()
	end
	-- As wide as the card allows: most of a car's panels are.
	tile.Size = UDim2.new(1, -10, 0, math.floor(tile.Size.Y.Offset * 1.2))
end

local function stance(tile: Frame, st: CarMods.Stance)
	local ink = Theme.color.text
	local holder = Make.frame(tile, "Stance")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(1, 1)
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1.6
	ratio.Parent = holder
	for _, x in { STANCE.front, STANCE.rear } do
		local wheel = Make.frame(holder, "Wheel", ink, 0)
		wheel.AnchorPoint = Vector2.new(0.5, 0.5)
		wheel.Position = UDim2.fromScale(x, STANCE.wheelY)
		wheel.Size = UDim2.fromScale(STANCE.wheelR * 1.25, STANCE.wheelR * 2)
		Make.corner(wheel, Theme.radius.pill)
	end
	local per = STANCE.drop / STANCE.carM * 1.6
	local front, rear = st.frontDropM * per, st.rearDropM * per
	local tilt = math.deg(math.atan((rear - front) / 1.6 / (STANCE.rear - STANCE.front)))
	for _, b in { { 0, 0.94, STANCE.bodyH }, { -0.17, 0.52, 0.17 } } do
		local bar = Make.frame(holder, "Body", ink, 0)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.fromScale(0.5, STANCE.bodyY + b[1] + (front + rear) / 2)
		bar.Size = UDim2.fromScale(b[2], b[3])
		bar.Rotation = tilt
		Make.corner(bar, 5)
	end
end

local function pieces3d(tile: Frame, carId: string, items: { Item }, side: Vector3)
	local entry = ConfigLoader.entry(carId)
	local mps = ConfigLoader.forCar(carId).units.metersPerStud
	local port = Instance.new("ViewportFrame")
	port.Name = "Part"
	port.BackgroundTransparency = 1
	port.Size = UDim2.fromScale(1, 1)
	port.Ambient, port.LightColor, port.LightDirection = EYE.ambient, EYE.light, EYE.lightFrom
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, item in items do
		local piece = item.piece
		if not BodyBuilder.has(item.id) then
			continue
		end
		local part = BodyBuilder.piece(piece, item.id, entry, mps, item.name)
		part.Anchored = true
		if piece.paint then
			part.Color = entry.body.paint
		end
		part.CFrame = item.at
		part.Parent = port
		lo, hi = lo:Min(item.at.Position - part.Size / 2), hi:Max(item.at.Position + part.Size / 2)
	end
	if lo.X > hi.X then
		port:Destroy()
		return
	end
	local size, middle = hi - lo, (lo + hi) / 2
	local dir = side.Unit
	local cam = Instance.new("Camera")
	cam.FieldOfView = EYE.fov
	local aspect = math.max(tile.AbsoluteSize.X, 1) / math.max(tile.AbsoluteSize.Y, 1)
	local half = math.tan(math.rad(EYE.fov) / 2)
	local across = math.abs(dir.X) * size.Z + math.abs(dir.Z) * size.X + math.abs(dir.Y) * size.Z * 0.3
	local tall = size.Y * (1 - math.abs(dir.Y)) + math.abs(dir.Y) * size.Z
	local distance = math.max(across / 2 / (half * aspect), tall / 2 / half) * EYE.room + size.Magnitude * 0.25
	cam.CFrame = CFrame.lookAt(middle + dir * distance, middle)
	cam.Parent = port
	port.CurrentCamera = cam
	port.Parent = tile
end

-- One build at a time, a frame apart: each dresses and copies the car.
local queue: { () -> () } = {}
local running = false
local function later(job: () -> ())
	table.insert(queue, job)
	if running then
		return
	end
	running = true
	task.spawn(function()
		while #queue > 0 do
			local nextJob = table.remove(queue, 1)
			if nextJob then
				local ok, err = pcall(function(): any
					nextJob()
					return nil
				end)
				if not ok then
					warn(`[ModPicture] {err}`)
				end
			end
			task.wait()
		end
		running = false
	end)
end

-- `car`: the built car a build is pictured on, and the look it wears now.
function ModPicture.draw(tile: Frame, carId: string, card: CarMods.Card, car: () -> (Model?, CarLook.Look))
	local kit = CarMods.kitOf(carId)
	if not kit then
		return
	end
	local build = card.build
	if build then
		ground(tile)
		local word = CarMods.encode(carId, build)
		task.spawn(function()
			BodyBuilder.fetchIds(CarMods.needed(carId, word, {}))
			later(function()
				local model, worn = car()
				if not tile:IsDescendantOf(game) or not model or model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) ~= carId then
					return
				end
				local shown = table.clone(worn)
				shown.mods = word
				CarPreview.of(tile, model, carId, worn, shown, "front", nil, BUILD_CLOSER)
			end)
		end)
		return
	end
	local slot, option = card.slot :: string, card.option :: string
	if slot == "stance" then
		ground(tile)
		-- (Stock: no drop.)
		stance(tile, kit.stances[option] or { frontDropM = 0, rearDropM = 0, frontTiltDeg = 0, rearTiltDeg = 0, trackM = 0 })
		return
	end

	local names: { string } = {}
	-- As it left the store: the car's own pieces that the slot's options hide.
	local stock: { [string]: any } = {}
	if option == CarMods.STOCK then
		-- (The shortest list: a bumper taken off takes its grille along.)
		local hides: { [string]: { string } } = kit.hides[slot] or {}
		local own: { string }? = nil
		for _, hidden in hides do
			if not own or #hidden < #own then
				own = hidden
			end
		end
		for _, piece in ConfigLoader.entry(carId).body.pieces :: { any } do
			if own and piece.meshId and table.find(own, piece.name) then
				stock[piece.name] = piece
				table.insert(names, piece.name)
			end
		end
	elseif slot == "wheels" then
		names = kit.wheelSets[option]
	else
		for name, piece in kit.pieces do
			local group = if piece.slot == "inner" then piece.option else nil
			local under = false
			for g, when in kit.under do
				if group and (g == group or (group == "fenders" and g == "fenders" .. string.sub(name, -2))) then
					for _, p in when do
						if p[1] == slot and (p[2] == option or (p[2] == "*" and option == "off")) then
							under = true
						end
					end
				end
			end
			if (piece.slot == slot and piece.option == option) or under then
				table.insert(names, name)
			end
		end
	end
	local recolours = kit.recolours[slot]
	local paints = if recolours then recolours[option] else nil
	if #names == 0 then
		-- A colour only.
		for _, paint in (paints or {}) :: { [string]: CarMods.Paint } do
			tile.BackgroundColor3 = paint.color
			tile.BackgroundTransparency = 0
			break
		end
		return
	end
	ground(tile)
	local mps = ConfigLoader.forCar(carId).units.metersPerStud
	local k = VehicleRig.scaleOf(ConfigLoader.entry(carId))
	task.spawn(function()
		local ids: { number } = {}
		local idOf: { [string]: number } = {}
		for _, name in names do
			local id = if stock[name] then stock[name].meshId else CarMods.meshId(carId, name)
			if id then
				table.insert(ids, id)
				idOf[name] = id
			end
		end
		BodyBuilder.fetchIds(ids)
		if not tile:IsDescendantOf(game) then
			return
		end
		local items: { Item } = {}
		local z = 0
		for _, name in names do
			local piece: any = stock[name] or kit.pieces[name]
			local at = VehicleRig.pieceCFrame(piece, mps, false, k)
			z += at.Position.Z / #names
			if idOf[name] then
				table.insert(items, { name = name, piece = piece, id = idOf[name], at = at })
			end
		end
		if #items == 0 then
			return
		end
		local side = if slot == "wheels" then Vector3.new(-1, 0.05, -0.35)
			elseif slot == "bonnet" or slot == "brace" or string.sub(slot, 1, 5) == "film_" then Vector3.new(0.35, 0.8, if z > 0 then 1 else -1)
			elseif slot == "write_door" or slot == "fenders" then Vector3.new(if (items[1].at.Position.X) > 0 then 1 else -1, 0.1, -0.15)
			-- (A cut on the left is seen from the left.)
			else Vector3.new(if string.find(option, "left", 1, true) then -0.6 else 0.6, 0.25, if z > 0 then 1 else -1)
		pieces3d(tile, carId, items, side)
	end)
end

-- A family's picture on the MODS page's menu: the car on the turntable as it
-- is now, near the part the family changes (CarKits/Kamri07Menu's `picture`),
-- or the whole of it (BUILDS). Only the pieces near that part are copied: the
-- page has seven of these.
function ModPicture.family(tile: Frame, carId: string, family: CarMods.Family, car: () -> (Model?, CarLook.Look))
	local want = family.picture
	local dressed: string? = nil
	task.spawn(function()
		if want and want.wear then
			BodyBuilder.fetchIds(CarMods.needed(carId, CarMods.encode(carId, want.wear), {}))
		end
		later(function()
			local model, worn = car()
			if not tile:IsDescendantOf(game) or not model or model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) ~= carId then
				return
			end
			if not want then
				CarPreview.of(tile, model, carId, worn, worn, "front", nil, BUILD_CLOSER)
				return
			end
			if want.wear then
				local choices = CarMods.shown(carId, worn)
				for slot, option in want.wear do
					choices[slot] = option
				end
				dressed = CarMods.encode(carId, choices)
			end
			local shown = table.clone(worn)
			shown.mods = dressed or worn.mods
			local port = Instance.new("ViewportFrame")
			port.Name = "Part"
			port.BackgroundTransparency = 1
			port.Size = UDim2.fromScale(1, 1)
			port.Ambient, port.LightColor, port.LightDirection = EYE.ambient, EYE.light, EYE.lightFrom
			local base = VehicleRig.handles(model).chassis.CFrame
			local ok, err = pcall(function(): any
				if dressed then
					CarCosmetics.apply(model, shown, carId)
				end
				-- What of the car can be seen, in the car's own space.
				local seen: { { part: BasePart, lo: Vector3, hi: Vector3 } } = {}
				local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
				for _, d in model:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 0.95 then
						local at = base:ToObjectSpace(d.CFrame)
						local h = d.Size / 2
						local r, u, b = at.RightVector * h.X, at.UpVector * h.Y, at.LookVector * h.Z
						local reach = Vector3.new(math.abs(r.X) + math.abs(u.X) + math.abs(b.X), math.abs(r.Y) + math.abs(u.Y) + math.abs(b.Y), math.abs(r.Z) + math.abs(u.Z) + math.abs(b.Z))
						table.insert(seen, { part = d, lo = at.Position - reach, hi = at.Position + reach })
						lo, hi = lo:Min(at.Position - reach), hi:Max(at.Position + reach)
					end
				end
				local half = (hi - lo) / 2
				local aim = (lo + hi) / 2 + half * want.at
				local span = half.Z * 2 * want.span
				for _, s in seen do
					local near = if want.only then table.find(want.only, s.part.Name) ~= nil else s.lo.Z < aim.Z + span and s.hi.Z > aim.Z - span
					if near then
						local copy = s.part:Clone()
						for _, d in copy:GetDescendants() do
							if not d:IsA("SurfaceAppearance") and not d:IsA("DataModelMesh") and not d:IsA("Decal") then
								d:Destroy()
							end
						end
						copy.Anchored = true
						copy.CFrame = base:ToObjectSpace(s.part.CFrame)
						copy.Parent = port
					end
				end
				local cam = Instance.new("Camera")
				cam.FieldOfView = EYE.fov
				local aspect = math.max(tile.AbsoluteSize.X, 1) / math.max(tile.AbsoluteSize.Y, 1)
				local distance = span / 2 / (math.tan(math.rad(EYE.fov) / 2) * aspect)
				cam.CFrame = CFrame.lookAt(aim + want.from.Unit * distance, aim)
				cam.Parent = port
				port.CurrentCamera = cam
				return nil
			end)
			if dressed then
				pcall(CarCosmetics.apply, model, worn, carId)
			end
			if ok then
				Make.corner(port :: any, Theme.radius.md)
				port.Parent = tile
			else
				port:Destroy()
				warn(`[ModPicture] {family.id}: {err}`)
			end
		end)
	end)
end

return ModPicture
