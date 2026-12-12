-- Run once in Studio's Edit (command bar or execute_luau) after inserting the
-- A-Chassis 6.81T kit (Creator Store asset 1218274008, "A-Chassis 6.81T by
-- Novena") into ServerStorage as "AChassis681T". The kit is in the place, not
-- in git; these are the only changes made to it, and its scripts stay
-- sandboxed as Studio inserted them:
--   1. "A-Chassis Tune": a few lines at its end that lay the module's
--      attributes over its values (server KitCar sets them on each car):
--        number / string / true-false attribute  -> Tune.<name>
--        Controls_<Name> = "<KeyCode name>"      -> Tune.Controls.<Name>
--        Ratios = "6.5,0,6.461,..."              -> Tune.Ratios (reverse, neutral, 1st...)
--   2. "[SS6] Dynamic Friction".Simulated (the kit's tyre grip): the same,
--      over its _WHEELTUNE table.
--   3. Drive: a BindableEvent "VirtualInput" beside the kit's own input
--      connections, calling the kit's own DealWithInput (client KitCar
--      presses the kit's keys through it: traction control off, first gear).
--   4. Its gauges start in KM/H (the kit: MPH; a click on the speed still
--      steps through its three units).
local MARK = "-- Hajwala test overrides"
local kit = game:GetService("ServerStorage"):FindFirstChild("AChassis681T")
assert(kit, "no AChassis681T in ServerStorage")
local car = kit:FindFirstChild("A-Chassis Tune") and kit or kit:FindFirstChildWhichIsA("Model")
local tune = car:FindFirstChild("A-Chassis Tune")
local done = {}

-- Puts `text` on its own lines before (or after) the last line holding
-- `anchor`.
local function insert(module: any, anchor: string, text: string, after: boolean)
	local src = module.Source
	if string.find(src, MARK, 1, true) then
		table.insert(done, module.Name .. ": already patched")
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
	table.insert(done, module.Name .. ": patched")
end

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

local friction = tune.Plugins["[SS6] Dynamic Friction"].Simulated
insert(friction, "local car = script.Parent.Parent.Car.Value", [[
for key, value in script:GetAttributes() do
	_WHEELTUNE[key] = value
end]], false)

local drive = tune["A-Chassis Interface"].Drive
insert(drive, "UserInputService.InputEnded:connect(DealWithInput)", [[
	local virtualInput = Instance.new("BindableEvent")
	virtualInput.Name = "VirtualInput"
	virtualInput.Event:Connect(DealWithInput)
	virtualInput.Parent = script]], true)

local gauges = tune.Plugins.AC6T_Stock_Gauges.Gauges_AC6
do
	local src = gauges.Source
	if string.find(src, MARK, 1, true) then
		table.insert(done, gauges.Name .. ": already patched")
	else
		insert(gauges, "gauges.Speed.MouseButton1Click:connect(function()", [[
for i,v in pairs(gauges.Speedo:GetChildren()) do
	v.Visible=v.Name==UNITS[currentUnits].units or v.Name=="Needle" or v.Name=="lns"
end]], false)
		src = gauges.Source
		local a, b = string.find(src, "local currentUnits = 1", 1, true)
		assert(a, "gauges: no currentUnits")
		gauges.Source = string.sub(src, 1, a - 1) .. "local currentUnits = 2" .. string.sub(src, b + 1)
	end
end
return table.concat(done, "; ")
