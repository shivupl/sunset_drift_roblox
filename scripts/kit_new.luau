-- Run once in Studio's Edit (command bar or execute_luau). Makes the two
-- cars on the newer A-Chassis line, out of the official kits inserted into
-- ServerStorage (sandboxed, as Studio inserts them). Kit_AC166 is the one
-- in use, 1.6 Swing's (KitTune.modes); Kit_AC172 was for the 1.7 kit cars
-- removed 2026-12-16.
--   AChassis166_Read      asset 75381340238286, "A-Chassis 1.6.6 Standalone"
--   AChassis172_Official  asset 13999609938, A-Chassis 1.7.2
-- The owner found the other game's controls panel says "A-Chassis 1.6" on
-- some cars and 1.7 on others (2026-12-12), so these are its base, not the
-- old 6.81T line. Each becomes a copy: Kit_AC166, Kit_AC172. Changed in a
-- copy, and nothing else:
--   * "A-Chassis Tune" and Plugins.Tires.Tune: a few lines at their end
--     that lay the module's attributes over its values (server KitCar sets
--     them on each car);
--   * Drive: a BindableEvent "VirtualInput" calling the kit's own
--     DealWithInput (1.7.2 ships one; 1.6.6 gets the same).
-- Scanned 2026-12-12 for remote requires, loadstring, getfenv, HttpService,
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

local function make(from: string, to: string)
	local root = ServerStorage:FindFirstChild(from)
	if not root then
		table.insert(done, `{to}: no {from} in ServerStorage`)
		return
	end
	local old = ServerStorage:FindFirstChild(to)
	if old then
		old:Destroy()
	end
	local source = if root:FindFirstChild("A-Chassis Tune") then root else root:FindFirstChildWhichIsA("Model")
	local car = source:Clone()
	car.Name = to
	local tune = car["A-Chassis Tune"]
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
	insert(tune.Plugins.Tires.Tune, "return Tune", [[
for key, value in script:GetAttributes() do
	Tune[key] = value
end]], false)
	local drive = tune["A-Chassis Interface"].Drive
	if not string.find(drive.Source, "VirtualInput", 1, true) then
		insert(drive, "UserInputService.InputEnded:connect(DealWithInput)", [[
local virtualInput = Instance.new("BindableEvent")
virtualInput.Name = "VirtualInput"
virtualInput.Event:Connect(DealWithInput)
virtualInput.Parent = script]], true)
	elseif not drive:FindFirstChild("VirtualInput") then
		local hook = Instance.new("BindableEvent")
		hook.Name = "VirtualInput"
		hook.Parent = drive
	end
	car.Parent = ServerStorage
	table.insert(done, `{to}: made`)
end

make("AChassis166_Read", "Kit_AC166")
make("AChassis172_Official", "Kit_AC172")
return table.concat(done, "; ")
