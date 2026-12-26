--!strict
-- The pictures on the garage's MODS page (Shared.CarMods): the car itself,
-- dressed for a moment in what the picture shows. The whole of it for a
-- ready-made build (CarPreview), a close-up of one part for a choice or a
-- family. Drawn once its meshes have loaded; still after that.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local CarPreview = require(UI:WaitForChild("CarPreview"))
local CarCosmetics = require(UI.Parent:WaitForChild("CarCosmetics"))

local ModPicture = {}

-- The view's lens and light, as CarPreview's.
local EYE = {
	fov = 24,
	ambient = Color3.fromRGB(170, 160, 156),
	light = Color3.fromRGB(255, 226, 196),
	lightFrom = Vector3.new(0.5, -0.6, 0.45),
}
-- A build's car, drawn larger than the store's: the box is small.
local BUILD_CLOSER = 0.86
local BUILD_LOW = 2.3

-- One build at a time, a frame apart: each dresses and copies the car.
local queue: { () -> () } = {}
local running = false
local function later(job: () -> ())
	table.insert(queue, job)
	if running then
		return
	end
	running = true
	-- (Deferred: a tile is sized after it asks for its picture.)
	task.defer(function()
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

-- A ready-made build. `car`: the built car it is pictured on, and the look that
-- wears now.
function ModPicture.build(tile: Frame, carId: string, card: CarMods.Card, car: () -> (Model?, CarLook.Look))
	local word = CarMods.encode(carId, card.build or {})
	task.spawn(function()
		BodyBuilder.fetchIds(CarMods.needed(carId, word, {}))
		later(function()
			local model, worn = car()
			if not tile:IsDescendantOf(game) or not model or model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) ~= carId then
				return
			end
			local shown = table.clone(worn)
			shown.mods = word
			-- (A long low tile is filled by the car's height, not its length.)
			local aspect = tile.AbsoluteSize.X / math.max(tile.AbsoluteSize.Y, 1)
			CarPreview.of(tile, model, carId, worn, shown, "front", nil, BUILD_CLOSER * math.max(1, aspect / BUILD_LOW))
		end)
	end)
end

-- Close-ups already drawn, by what is in them: a section shown again, or the
-- same part in another place, is a copy. Emptied when the car's own look
-- changes (its paint is in every one).
local drawn: { [string]: ViewportFrame } = {}
local drawnFor = ""
local function lookKey(carId: string, worn: CarLook.Look): string
	local out = { carId }
	for key, value in worn :: { [string]: any } do
		if key ~= CarLook.MODS then
			table.insert(out, `{key}={value}`)
		end
	end
	table.sort(out)
	return table.concat(out, "|")
end

-- The car on the turntable near one part of it (`want`). `wears`: what it
-- wears of the kit in the picture, from its look now; nil: as it stands. Only
-- the pieces near that part are copied: a page has many of these.
-- `near`: in a tile squarer than NEAR, closer in with the foot of the view kept,
-- or its foot is all bare ground.
local NEAR = 2.2
local function closeup(tile: Frame, carId: string, want: CarMods.Picture, wears: ((CarLook.Look) -> CarMods.Choices)?, car: () -> (Model?, CarLook.Look), near: boolean?)
	local dressed: string? = nil
	task.spawn(function()
		if wears then
			local _, worn = car()
			BodyBuilder.fetchIds(CarMods.needed(carId, CarMods.encode(carId, wears(worn)), {}))
		end
		later(function()
			local model, worn = car()
			if not tile:IsDescendantOf(game) or not model or model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) ~= carId then
				return
			end
			local shown = table.clone(worn)
			if wears then
				dressed = CarMods.encode(carId, wears(worn)) or ""
				shown.mods = if dressed == "" then nil else dressed
			end
			local look = lookKey(carId, worn)
			if look ~= drawnFor then
				for _, old in drawn do
					old:Destroy()
				end
				table.clear(drawn)
				drawnFor = look
			end
			local aspect = math.max(tile.AbsoluteSize.X, 1) / math.max(tile.AbsoluteSize.Y, 1)
			local key = `{shown.mods or ""}|{want.from}|{want.at}|{want.span}|{math.round(aspect * 20)}`
			local kept = drawn[key]
			if kept then
				local copy = kept:Clone()
				copy.CurrentCamera = copy:FindFirstChildOfClass("Camera") :: Camera
				copy.Parent = tile
				return
			end
			local port = Instance.new("ViewportFrame")
			port.Name = "Part"
			port.BackgroundTransparency = 1
			port.Size = UDim2.fromScale(1, 1)
			port.Ambient, port.LightColor, port.LightDirection = EYE.ambient, EYE.light, EYE.lightFrom
			local base = VehicleRig.handles(model).chassis.CFrame
			local other = dressed ~= nil and shown.mods ~= worn.mods
			local ok, err = pcall(function(): any
				if other then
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
				if near and aspect < NEAR then
					local closer = span * math.sqrt(aspect / NEAR)
					aim += Vector3.new(0, (closer / aspect - span / NEAR) / 2, 0)
					span = closer
				end
				for _, s in seen do
					if s.lo.Z < aim.Z + span and s.hi.Z > aim.Z - span then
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
				local distance = span / 2 / (math.tan(math.rad(EYE.fov) / 2) * aspect)
				cam.CFrame = CFrame.lookAt(aim + want.from.Unit * distance, aim)
				cam.Parent = port
				port.CurrentCamera = cam
				return nil
			end)
			if other then
				pcall(CarCosmetics.apply, model, worn, carId)
			end
			if ok then
				Make.corner(port :: any, Theme.radius.md)
				drawn[key] = port:Clone()
				port.Parent = tile
			else
				port:Destroy()
				warn(`[ModPicture] {key}: {err}`)
			end
		end)
	end)
end

-- A family's picture on PANEL's menu: the car as it is now, near the part the
-- family changes (CarKits/Kamri07Menu's `picture`), or the whole of it (BUILDS).
function ModPicture.family(tile: Frame, carId: string, family: CarMods.Family, car: () -> (Model?, CarLook.Look))
	local want = family.picture
	if not want then
		later(function()
			local model, worn = car()
			if tile:IsDescendantOf(game) and model and model:GetAttribute(VehicleRig.CAR_ID_ATTRIBUTE) == carId then
				CarPreview.of(tile, model, carId, worn, worn, "front", nil, BUILD_CLOSER)
			end
		end)
		return
	end
	local wear = want.wear
	closeup(tile, carId, want, if wear then function(worn: CarLook.Look): CarMods.Choices
		local choices = CarMods.shown(carId, worn)
		for slot, option in wear do
			choices[slot] = option
		end
		return choices
	end else nil, car)
end

-- A choice on the car: the same view for every choice of a part, the rest of
-- the car as it came, so two pictures differ by the choice alone. One on the
-- car's left is seen from the left.
function ModPicture.choice(tile: Frame, carId: string, want: CarMods.Picture, wear: CarMods.Choices, left: boolean, car: () -> (Model?, CarLook.Look))
	local view = want
	if left then
		local flip = Vector3.new(-1, 1, 1)
		view = { from = want.from * flip, at = want.at * flip, span = want.span }
	end
	closeup(tile, carId, view, function(): CarMods.Choices
		return wear
	end, car, true)
end

return ModPicture
