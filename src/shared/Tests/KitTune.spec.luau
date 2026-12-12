--!strict
-- The kit cars' numbers (KitTune): every mode on the switch is defined and
-- names a drive layout the kit knows, and every value is one an attribute
-- can carry to the kit's Tune modules (a table would be dropped with a
-- warning, and the kit would run on its own number).
local Shared = script.Parent.Parent
local KitTune = require(Shared.KitTune)

local function carried(t: any, where: string, values: { [string]: any })
	for key, value in values do
		if key == "Controls" then
			t.ok(type(value) == "table", `{where}.Controls is a table of keys`)
			for name, code in value do
				t.ok(typeof(code) == "EnumItem" and (code :: EnumItem).EnumType == Enum.KeyCode, `{where}.Controls.{name} is a KeyCode`)
			end
		else
			local kind = type(value)
			t.ok(kind == "number" or kind == "string" or kind == "boolean", `{where}.{key} is a number, a string or a true/false`)
		end
	end
end

return function(t: any)
	t.ok(#KitTune.order > 0, "there is at least one kit car")
	t.eq(KitTune.order[1], "front", "front-wheel drive is the first press, as the screenshot's panel has it lit")
	local layouts = { FWD = true, RWD = true, AWD = true }
	local listed: { [string]: boolean } = {}
	for _, id in KitTune.order do
		t.ok(not listed[id], `{id} is on the switch once`)
		listed[id] = true
		local mode = KitTune.modes[id]
		t.ok(mode ~= nil, `kit car {id} is defined`)
		if mode then
			t.ok(mode.name ~= "" and mode.blurb ~= "", `kit car {id} has a name and a line`)
			t.ok(layouts[mode.tune.Config] == true, `kit car {id} names a drive layout the kit has`)
			carried(t, `modes.{id}.tune`, mode.tune)
			carried(t, `modes.{id}.tires`, mode.tires)
		end
	end
	for id in KitTune.modes do
		t.ok(listed[id], `kit car {id} is on the switch`)
	end
	carried(t, "tune", KitTune.tune)
	carried(t, "tires", KitTune.tires)
	t.ok(KitTune.tune.Ratios == nil or type(KitTune.tune.Ratios) == "string", "Ratios, if set, is the comma list the kit's patch reads")
end
