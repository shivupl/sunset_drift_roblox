--!strict
-- The pictures on the garage's MODS page (Shared.CarMods): the car itself,
-- dressed for a moment in what the picture shows, close up on the part. Drawn
-- once its meshes have loaded; still after that.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local CarLook = require(Shared:WaitForChild("CarLook"))
local BodyBuilder = require(Shared:WaitForChild("BodyBuilder"))
local VehicleRig = require(Shared:WaitForChild("VehicleRig"))
local Theme = require(Shared:WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local CarCosmetics = require(UI.Parent:WaitForChild("CarCosmetics"))

local ModPicture = {}

-- The view's lens and light, as CarPreview's.
local EYE = {
	fov = 24,
	ambient = Color3.fromRGB(170, 160, 156),
	light = Color3.fromRGB(255, 226, 196),
	lightFrom = Vector3.new(0.5, -0.6, 0.45),
}
-- One at a time, a frame apart: each dresses and copies the car.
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

-- Close-ups already drawn, by what is in them: a section shown again, or the
-- same part in another place, is a copy. Emptied when the car's own look
-- changes (its paint is in every one).
local drawn: { [string]: ViewportFrame } = {}
local drawnFor = ""
function ModPicture.lookKey(carId: string, worn: CarLook.Look): string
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
-- the pieces near that part are copied. `only`: just these pieces of it, and
-- the picture is of them (`want.at` and `want.span` in shares of their box and
-- its width). `tint`: the picture's light turned down to it.
-- The whole car fills a tile this many times as wide as it is high. (At 2.1 its
-- wheels were cut off along the foot of Randomize's.)
local LOW = 1.7
local function closeup(tile: Frame, carId: string, want: CarMods.Picture, wears: ((CarLook.Look) -> CarMods.Choices)?, car: () -> (Model?, CarLook.Look), only: { string }?, tint: Color3?)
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
			local look = ModPicture.lookKey(carId, worn)
			if look ~= drawnFor then
				for _, old in drawn do
					old:Destroy()
				end
				table.clear(drawn)
				drawnFor = look
			end
			local aspect = math.max(tile.AbsoluteSize.X, 1) / math.max(tile.AbsoluteSize.Y, 1)
			local key = `{shown.mods or ""}|{want.from}|{want.at}|{want.span}|{math.round(aspect * 20)}|{if only then #only else ""}`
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
			local drew = false
			if tint then
				port.ImageColor3 = tint
			end
			local ok, err = pcall(function(): any
				if other then
					CarCosmetics.apply(model, shown, carId)
				end
				-- What of the car can be seen, in the car's own space.
				local seen: { { part: BasePart, lo: Vector3, hi: Vector3 } } = {}
				local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
				for _, d in model:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency < 0.95 and (not only or table.find(only, d.Name)) then
						local at = base:ToObjectSpace(d.CFrame)
						local h = d.Size / 2
						local r, u, b = at.RightVector * h.X, at.UpVector * h.Y, at.LookVector * h.Z
						local reach = Vector3.new(math.abs(r.X) + math.abs(u.X) + math.abs(b.X), math.abs(r.Y) + math.abs(u.Y) + math.abs(b.Y), math.abs(r.Z) + math.abs(u.Z) + math.abs(b.Z))
						table.insert(seen, { part = d, lo = at.Position - reach, hi = at.Position + reach })
						lo, hi = lo:Min(at.Position - reach), hi:Max(at.Position + reach)
					end
				end
				if #seen == 0 then
					return nil -- (Not built yet: no picture.)
				end
				drew = true
				local half = (hi - lo) / 2
				local aim = (lo + hi) / 2 + half * want.at
				local span = (if only then half.X else half.Z) * 2 * want.span
				if want == CarMods.whole then
					-- (All of it in a long low tile too: its height decides.)
					span *= math.max(1, aspect / LOW)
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
			if ok and not drew then
				port:Destroy()
			elseif ok then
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

-- A section's tile on the menu: the car as it is now, with what the picture
-- wears on it too. `car`: the built car it is pictured on, and its look now.
function ModPicture.section(tile: Frame, carId: string, section: CarMods.Section, car: () -> (Model?, CarLook.Look))
	local wear = section.picture.wear
	closeup(tile, carId, section.picture, if wear then function(worn: CarLook.Look): CarMods.Choices
		local choices = CarMods.shown(carId, worn)
		for slot, option in wear do
			choices[slot] = option
		end
		return choices
	end else nil, car)
end

-- The whole car with these mods on and no others.
function ModPicture.whole(tile: Frame, carId: string, choices: CarMods.Choices, car: () -> (Model?, CarLook.Look))
	closeup(tile, carId, CarMods.whole, function(): CarMods.Choices
		return choices
	end, car)
end

-- The garage menu's MODS button (UI/Components/TabLook): the front of the car,
-- and its front bumper by itself, in its paint and with nothing of the kit on.
-- `noseTall`: in a phone's tile, whose foot the word stands on.
local BUTTON = {
	nose = { from = Vector3.new(0.52, 0.19, -1), at = Vector3.new(0.42, -0.1, -0.86), span = 0.27 } :: CarMods.Picture,
	noseTall = { from = Vector3.new(0.52, 0.19, -1), at = Vector3.new(0.12, -0.5, -0.86), span = 0.36 } :: CarMods.Picture,
	bumper = { from = Vector3.new(0.4, 0.26, -1), at = Vector3.zero, span = 1.06 } :: CarMods.Picture,
	tint = Color3.fromRGB(225, 215, 210),
}
function ModPicture.nose(tile: Frame, carId: string, car: () -> (Model?, CarLook.Look))
	local tall = tile.AbsoluteSize.X < tile.AbsoluteSize.Y * 1.5
	closeup(tile, carId, if tall then BUTTON.noseTall else BUTTON.nose, function(): CarMods.Choices
		return {}
	end, car, nil, BUTTON.tint)
end
-- The bumper is what the kit takes off for "off", so each car has its own. On
-- some it is one piece with the panels round it until a mod cuts them apart:
-- there the picture wears another mod that does (the Sonatta's bonnet). Nothing
-- else cuts the Krown Vik's, so its is the whole piece, with the grille.
local function freed(kit: CarMods.Kit): ({ string }, CarMods.Choices)
	local names = kit.hides.front_bumper.off
	local wear: CarMods.Choices = {}
	local own = false
	local wholes: { string } = {}
	for _, name in names do
		local piece = kit.pieces[name]
		if not piece then
			own = true
		elseif piece.slot == "split" and not table.find(wholes, piece.option) then
			table.insert(wholes, piece.option)
		end
	end
	local slots: { string } = {}
	for slot in kit.hides do
		if slot ~= "front_bumper" then
			table.insert(slots, slot)
		end
	end
	table.sort(slots)
	for _, whole in wholes do
		local cut = false
		for _, slot in slots do
			local off: { string } = kit.hides[slot].off or {}
			local touches = false
			for _, name in off do
				if table.find(names, name) then
					touches = false
					break
				end
				touches = touches or table.find(kit.splits[whole], name) ~= nil
			end
			if touches and not cut then
				wear[slot] = "off"
				cut = true
			end
		end
	end
	if next(wear) == nil and not own then
		return wholes, wear
	end
	return names, wear
end
function ModPicture.bumper(tile: Frame, carId: string, car: () -> (Model?, CarLook.Look))
	local kit = CarMods.kitOf(carId)
	if not kit then
		return
	end
	local names, wear = freed(kit)
	closeup(tile, carId, BUTTON.bumper, function(): CarMods.Choices
		return wear
	end, car, names, BUTTON.tint)
end

return ModPicture
