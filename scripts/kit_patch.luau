-- Run once in Studio's Edit (command bar or execute_luau) after inserting the
-- official A-Chassis 1.7.2 kit (Creator Store asset 13999609938) into
-- ServerStorage as "AChassis172_Official". The kit is in the place, not in
-- git; this is the only change made to it: a few lines at the end of its two
-- Tune modules that lay the module's attributes over its values. That is how
-- KitTune's numbers reach the kit while its scripts stay sandboxed as Studio
-- inserted them (server KitCar sets the attributes on each car it builds).
--   number / string / true-false attribute  -> Tune.<name>
--   Controls_<Name> = "<KeyCode name>"      -> Tune.Controls.<Name>
--   Ratios = "3.18,0,3.927,..."             -> Tune.Ratios (reverse, neutral, 1st...)
local MARK = "-- Hajwala test overrides"
local TAIL = MARK .. [[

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
end

return Tune]]
local kit = game:GetService("ServerStorage"):FindFirstChild("AChassis172_Official")
assert(kit, "no AChassis172_Official in ServerStorage")
local car = kit:FindFirstChild("A-Chassis Tune") and kit or kit:FindFirstChildWhichIsA("Model")
local tune = car:FindFirstChild("A-Chassis Tune")
local done = {}
for _, module in { tune, tune.Plugins.Tires.Tune } do
	local src = module.Source
	if string.find(src, MARK, 1, true) then
		table.insert(done, module.Name .. ": already patched")
	else
		local at = nil
		local from = 1
		while true do
			local a = string.find(src, "return Tune", from, true)
			if not a then
				break
			end
			at = a
			from = a + 1
		end
		assert(at, module:GetFullName() .. " has no 'return Tune'")
		module.Source = string.sub(src, 1, at - 1) .. TAIL .. "\n"
		table.insert(done, module.Name .. ": patched")
	end
end
return table.concat(done, "; ")
