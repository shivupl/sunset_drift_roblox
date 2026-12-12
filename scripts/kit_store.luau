-- Run once in Studio's Edit (command bar or execute_luau), after
-- scripts/kit_patch.luau's kit is in the place. Makes the three store cars
-- of the KIT tab (KitTune.modes) from free Creator Store uploads inserted
-- into ServerStorage under these names (sandboxed, as Studio inserts them):
--   Read_HajwalaPack   asset 16653372283, a pack of four hajwala cars
--   Read_HajwalaCamry  asset 14322757408, one front-wheel-drive sedan
--   Read_HajwalaTune   asset 16254272998, a tune with no car
-- Each becomes a copy the game builds from: Kit_StorePack, Kit_StoreSedan,
-- Kit_StoreTune. What is changed in a copy, and nothing else:
--   * its body, its wheels' rims and its extra parts are made invisible and
--     non-colliding (our car's body is put on; theirs are real makes), with
--     their lamps and effects off. The parts stay, for the scripts that
--     look for them;
--   * scripts beside the car's Tune (anti-collision helpers) and a Humanoid
--     used as a name tag are removed;
--   * the same patches as kit_patch.luau: attribute overrides at the end
--     of its Tune and in its tyre script, and the VirtualInput hook in its
--     Drive script. The as-published cars use them for keys and the load
--     delay only; Kit Match (KitTune.modes.match) tunes through them.
-- Their tune numbers, tyre numbers and plugins are as published. Scanned
-- 2026-12-12 for remote requires, loadstring, getfenv, HttpService,
-- purchases, teleports, InsertService and data stores: none.
local ServerStorage = game:GetService("ServerStorage")
local MARK = "-- Hajwala test overrides"
local done = {}

local function insert(module: any, anchor: string, text: string, after: boolean)
	local src = module.Source
	if string.find(src, MARK, 1, true) then
		return
	end
	local at, from = nil, 1
	while true do
		local a = string.find(src, anchor, from, true)
		if not a then
			break
		end
		at = a
		from = a + 1
	end
	assert(at, module:GetFullName() .. " has no '" .. anchor .. "'")
	local lineStart = at
	while lineStart > 1 and string.sub(src, lineStart - 1, lineStart - 1) ~= "\n" do
		lineStart -= 1
	end
	local lineEnd = string.find(src, "\n", at, true) or #src
	local cut = if after then lineEnd else lineStart - 1
	module.Source = string.sub(src, 1, cut) .. MARK .. "\n" .. text .. "\n" .. string.sub(src, cut + 1)
end

local function patch(tune: any)
	insert(tune, "return Tune", [[
for key, value in script:GetAttributes() do
	local control = string.match(key, "^Controls_(.+)$")
	if control then
		if Tune.Controls then
			Tune.Controls[control] = (Enum.KeyCode :: any)[value]
		end
	elseif key == "Ratios" and type(value) == "string" then
		local list = {}
		for n in string.gmatch(value, "[^,]+") do
			table.insert(list, tonumber(n))
		end
		Tune.Ratios = list
	else
		Tune[key] = value
	end
end]], false)
	insert(tune["A-Chassis Interface"].Drive, "UserInputService.InputEnded:connect(DealWithInput)", [[
	local virtualInput = Instance.new("BindableEvent")
	virtualInput.Name = "VirtualInput"
	virtualInput.Event:Connect(DealWithInput)
	virtualInput.Parent = script]], true)
	-- The tyre numbers, where the car has the grip plugin: read from the
	-- script's attributes (none are set on the as-published cars).
	local plugins = tune:FindFirstChild("Plugins")
	local grip = plugins and plugins:FindFirstChild("[SS6] Dynamic Friction")
	local simulated = grip and grip:FindFirstChild("Simulated")
	if simulated then
		insert(simulated, "local car = script.Parent.Parent.Car.Value", [[
for key, value in script:GetAttributes() do
	_WHEELTUNE[key] = value
end]], false)
	end
end

-- Everything of the car that is seen, unseen; the wheels' own parts (the
-- direct children of Wheels) are left to the game.
local function unseen(car: Instance)
	local wheels = car:FindFirstChild("Wheels")
	for _, d in car:GetDescendants() do
		local isWheel = wheels ~= nil and d.Parent == wheels
		local inTune = d:FindFirstAncestor("A-Chassis Tune") ~= nil
		if inTune then
			continue
		end
		if d:IsA("BasePart") and not isWheel and d.Name ~= "DriveSeat" then
			d.Transparency = 1
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.CastShadow = false
		elseif d:IsA("Decal") or d:IsA("Texture") then
			d.Transparency = 1
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
			(d :: any).Enabled = false
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
			d.Enabled = false
		elseif d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end
	for _, c in car:GetChildren() do
		if (c:IsA("LuaSourceContainer") and c.Name ~= "A-Chassis Tune") or c:IsA("Humanoid") then
			c:Destroy()
		end
	end
end

local function make(name: string, car: Instance)
	local old = ServerStorage:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local holder = Instance.new("Model")
	holder.Name = name
	car.Name = "Car"
	car.Parent = holder
	unseen(car)
	patch(car:FindFirstChild("A-Chassis Tune"))
	holder.Parent = ServerStorage
	table.insert(done, name)
end

local pack = ServerStorage:FindFirstChild("Read_HajwalaPack")
local packCar = pack and pack:FindFirstChild("2007 Toyota Camry Standard", true)
if packCar then
	make("Kit_StorePack", packCar:Clone())
end

local camry = ServerStorage:FindFirstChild("Read_HajwalaCamry")
local camryCar = camry and camry:FindFirstChildWhichIsA("Model")
if camryCar then
	make("Kit_StoreSedan", camryCar:Clone())
end

local storeTune = ServerStorage:FindFirstChild("Read_HajwalaTune")
local kit = ServerStorage:FindFirstChild("AChassis681T")
local kitCar = kit and (kit:FindFirstChild("A-Chassis Tune") and kit or kit:FindFirstChildWhichIsA("Model"))
if storeTune and kitCar then
	local car = kitCar:Clone()
	car:FindFirstChild("A-Chassis Tune"):Destroy()
	local t = storeTune:Clone()
	t.Name = "A-Chassis Tune"
	t.Parent = car
	make("Kit_StoreTune", car)
end
return "made: " .. table.concat(done, ", ")
