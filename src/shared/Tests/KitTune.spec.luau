--!strict
-- The kit car's numbers (KitTune): the car on the switch is defined and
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
	t.eq(#KitTune.order, 1, "the switch holds the one car the owner settled on")
	t.eq(KitTune.order[1], "loose16Swing", "and it is 1.6 Swing")
	do
		local one = KitTune.modes.loose16Swing
		t.ok(one.tires.RMaxFriction == 0.28 and one.tune.WeightDist == 68 and one.counterSteer ~= nil and one.counterSteer.againstExtraDeg == 1.5, "1.6 Swing has the owner's defaults: rear 0.28, front 68, arrow +1.5")
		t.ok(one.swingShare ~= nil and one.swingShare > 0 and one.swingShare < 1 and one.drawnWheels == true, "it swings easier and wears our car's wheels drawn in the arches")
		for _, item in KitTune.sliders.items do
			t.ok(item.min < item.max and item.step > 0 and (item.key == "rear" or item.key == "front" or item.key == "bite"), `the {item.key} slider has a range and a step`)
		end
		t.ok(one.tires.RMaxFriction >= KitTune.sliders.items[1].min and one.tires.RMaxFriction <= KitTune.sliders.items[1].max and one.tune.WeightDist >= KitTune.sliders.items[2].min and one.tune.WeightDist <= KitTune.sliders.items[2].max, "its defaults are within the sliders' ranges")
	end
	t.ok(KitTune.gearbox ~= nil, "the kit car wears the game's own HUD")
	t.ok(KitTune.pad.steerFrom > 0 and KitTune.pad.steerFrom < 1, "a part-pressed steer still turns the kit car")
	t.ok(KitTune.camera ~= nil and KitTune.camera.zoomMin < 1 and KitTune.camera.zoomMax > 1, "the camera can be pinched in and out from where it sits")
	t.ok(type(KitTune.driverSeat) == "boolean", "the driver's place is a switch")
	t.ok(KitTune.camera ~= nil and type(KitTune.camera.lookStays) == "boolean" and KitTune.camera.lookMinPitchDeg < 0 and KitTune.camera.lookMaxPitchDeg > 0, "the kit camera's drag has a stay switch and a pitch range")
	t.ok(KitTune.camera ~= nil and KitTune.camera.lookHomeKmh > 0 and KitTune.camera.lookHomeSeconds > 0 and KitTune.camera.lookHomeHoldSeconds >= 0, "the kit camera eases home when driving")
	t.ok(KitTune.camera ~= nil and KitTune.camera.wheelLockDeg > 0 and KitTune.camera.wheelLockDeg <= 90, "first person's steering wheel has a tyre angle for its full turn")
	t.ok(KitTune.camera ~= nil and KitTune.camera.followRate > 0 and KitTune.camera.backStuds > 0, "the kit car has the travel-following camera")
	local layouts = { FWD = true, RWD = true, AWD = true }
	local listed: { [string]: boolean } = {}
	for _, id in KitTune.order do
		t.ok(not listed[id], `{id} is on the switch once`)
		listed[id] = true
		local mode = KitTune.modes[id]
		t.ok(mode ~= nil, `kit car {id} is defined`)
		if mode then
			t.ok(mode.name ~= "" and mode.blurb ~= "", `kit car {id} has a name and a line`)
			t.ok(mode.tune.Config == nil or layouts[mode.tune.Config] == true, `kit car {id} names a drive layout the kit has, or keeps its own`)
			t.ok(mode.kit ~= "", `kit car {id} names its model in ServerStorage`)
			t.ok(next(mode.tires) == nil or mode.tiresAt ~= nil, `kit car {id} says where its tyre numbers go`)
			carried(t, `modes.{id}.tune`, mode.tune)
			carried(t, `modes.{id}.tires`, mode.tires)
		end
	end
	for id in KitTune.modes do
		t.ok(listed[id], `kit car {id} is on the switch`)
	end
	carried(t, "common", KitTune.common)
	t.ok(KitTune.swap.underM > 3 and KitTune.swap.underM < 30, "the waiting kit car is under the road, above where a car of ours is re-parked")
	t.ok(KitTune.swap.keepTook > 0 and KitTune.swap.keepTook < 1 and KitTune.swap.keepForS > 0, "the swap's speed hand-over ends")
end
