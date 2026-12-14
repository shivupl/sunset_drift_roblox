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
	t.eq(#KitTune.order, 1, "the switch holds the one car the owner settled on")
	t.ok(KitTune.pick.main == KitTune.order[1] and KitTune.pick.mainLabel == "KIT" and KitTune.modes[KitTune.pick.main] ~= nil, "the settled car has the red KIT button of its own")
	do
		local loose, drawn = KitTune.modes.loose16, KitTune.modes.loose16Drawn
		t.ok(drawn.drawnWheels == true and drawn.kitScale == nil and drawn.trueSizeLook == nil and drawn.tune == loose.tune and drawn.tires == loose.tires and drawn.counterSteer == loose.counterSteer, "drawn wheels is 1.6 Loose with only its wheels' look changed")
	end
	do
		local quick = KitTune.modes.loose16Quick
		t.ok(quick.swingShare ~= nil and quick.swingShare > 0 and quick.swingShare < 1 and quick.drawnWheels == true and quick.tune == KitTune.modes.loose16.tune and quick.tires == KitTune.modes.loose16.tires and KitTune.modes.loose16Drawn.swingShare == nil, "quick swing is drawn wheels with only its swing weight changed")
		local m = KitTune.modes :: any
		t.ok(m.loose16Arrow.counterSteer.againstDeg > 31 and m.loose16Arrow.tires == m.loose16.tires and m.loose16Arrow.swingShare == m.loose16Quick.swingShare, "the arrow step changes only the opposite arrow's reach")
		t.ok(m.loose16Rear.tires.RMaxFriction > m.loose16.tires.RMaxFriction and m.loose16Rear.counterSteer == m.loose16.counterSteer and m.loose16Rear.swingShare == m.loose16Quick.swingShare, "the rear step changes only the rear grip")
		t.ok(m.loose16Both.tires == m.loose16Rear.tires and m.loose16Both.counterSteer == m.loose16Arrow.counterSteer, "both is the two steps together")
		t.ok(m.loose16.counterSteer.againstDeg == nil and m.loose16Quick.counterSteer == m.loose16.counterSteer, "1.6 Loose and Quick Swing steer as they did")
		t.ok(m.loose16Front.tune.WeightDist > 52 and m.loose16Front.tires == m.loose16Rear.tires and m.loose16Front.swingShare == m.loose16Rear.swingShare and m.loose16.tune.WeightDist == nil, "the front step is Swing + Rear with only its weight moved forward")
		for _, item in KitTune.sliders.items do
			t.ok(item.min < item.max and item.step > 0 and (item.key == "rear" or item.key == "front" or item.key == "bite"), `the {item.key} slider has a range and a step`)
		end
		t.ok(m.loose16Rear.tires.RMaxFriction >= KitTune.sliders.items[1].min and m.loose16Rear.tires.RMaxFriction <= KitTune.sliders.items[1].max and m.loose16Front.tune.WeightDist >= KitTune.sliders.items[2].min and m.loose16Front.tune.WeightDist <= KitTune.sliders.items[2].max, "the cars' own numbers are inside their sliders")
		local one = m.loose16Swing
		t.ok(one.tires.RMaxFriction == 0.36 and one.tune.WeightDist == 72 and one.counterSteer.againstExtraDeg == 2.5 and one.swingShare == m.loose16Quick.swingShare and one.drawnWheels == true, "1.6 Swing starts at the owner's three numbers")
		local loose, small, big = KitTune.modes.loose16, KitTune.modes.loose16Small, KitTune.modes.loose16Big
		t.ok(small.trueSizeLook == true and small.kitScale == nil and small.tune == loose.tune and small.tires == loose.tires and small.counterSteer == loose.counterSteer, "the small body is 1.6 Loose with only its look changed")
		t.ok(big.kitScale == 1.2 and big.trueSizeLook ~= true and big.tune == loose.tune and big.tires == loose.tires, "the big kit is 1.6 Loose grown by our cars' scale")
		t.ok(loose.kitScale == nil and loose.trueSizeLook == nil, "1.6 Loose itself is left as it was")
		for key, value in KitTune.sizeNumbers16 do
			t.ok(value > 0, `the kit's {key} is a size to grow`)
		end
	end
	t.ok(KitTune.ownControls == true and KitTune.gearbox ~= nil, "the kit car wears the game's own controls and HUD")
	t.ok(KitTune.pad.steerFrom > 0 and KitTune.pad.steerFrom < 1, "a part-pressed steer still turns the kit car")
	t.eq(KitTune.order[1], "loose16Swing", "and it is 1.6 Swing")
	t.ok(KitTune.modes.loose16Before.tires.RMaxFriction > KitTune.modes.loose16.tires.RMaxFriction and KitTune.modes.loose16Before.tune.PBrakeForce < KitTune.modes.loose16.tune.PBrakeForce and KitTune.modes.loose16Before.counterSteer ~= nil, "the before car differs from 1.6 Loose only in what that round changed")
	t.ok(table.find(KitTune.parked, "control16") ~= nil and table.find(KitTune.parked, "loose16Before") ~= nil, "1.6 Control and 1.6 Before are kept, off the switch")
	do
		local control, loose = KitTune.modes.control16, KitTune.modes.loose16
		local cs = control.counterSteer
		t.ok(control.tune == loose.tune and control.tires == loose.tires, "1.6 Control is 1.6 Loose's car: only the steering help differs")
		t.ok(cs ~= nil and cs.holdDeg ~= nil and cs.maxDeg ~= nil and cs.maxDeg >= cs.holdDeg - 10 and cs.paceS ~= nil, "it limits how deep a slide goes and how fast it closes")
		t.ok(loose.counterSteer ~= nil and loose.counterSteer.holdDeg == nil and loose.counterSteer.paceS == nil, "1.6 Loose is left as it was")
		t.ok(KitTune.camera ~= nil and KitTune.camera.zoomMin < 1 and KitTune.camera.zoomMax > 1, "the camera can be pinched in and out from where it sits")
		t.ok(type(KitTune.driverSeat) == "boolean", "the driver's place is a switch")
		t.ok(KitTune.camera ~= nil and type(KitTune.camera.lookStays) == "boolean" and KitTune.camera.lookMinPitchDeg < 0 and KitTune.camera.lookMaxPitchDeg > 0, "the kit camera's drag has a stay switch and a pitch range")
		t.ok(KitTune.camera ~= nil and KitTune.camera.lookHomeKmh > 0 and KitTune.camera.lookHomeSeconds > 0 and KitTune.camera.lookHomeHoldSeconds >= 0, "the kit camera eases home when driving, by set numbers")
		t.ok(KitTune.camera ~= nil and KitTune.camera.wheelLockDeg > 0 and KitTune.camera.wheelLockDeg <= 90, "first person's steering wheel has a tyre angle for its full turn")
	end
	t.ok(KitTune.modes.loose16Before.tires.RMaxFriction > KitTune.modes.loose16.tires.RMaxFriction and KitTune.modes.loose16Before.tune.PBrakeForce < KitTune.modes.loose16.tune.PBrakeForce and KitTune.modes.loose16Before.counterSteer ~= nil, "the before car differs from 1.6 Loose only in what that round changed")
	t.ok(KitTune.camera ~= nil and KitTune.camera.followRate > 0 and KitTune.camera.backStuds > 0, "the kit cars have the travel-following camera")
	t.ok(KitTune.modes.loose16.counterSteer ~= nil and KitTune.modes.step16.counterSteer == nil and KitTune.modes.loose16.tune.FinalDrive == KitTune.modes.step16.tune.FinalDrive, "1.6 Loose is 1.6 Step plus turning, and 1.6 Step is left as it was")
	t.ok(KitTune.modes.loose17.tune.FinalDrive == KitTune.modes.step17.tune.FinalDrive and KitTune.modes.step17.tune.SteerDecay == nil and KitTune.modes.step17.tires.RMaxFriction == nil, "1.7 Loose is 1.7 Step plus turning, and 1.7 Step is left as it was")
	t.ok(KitTune.modes.step16.bare == true and KitTune.modes.step16.kit == KitTune.modes.stock16.kit, "the 1.6 step car is the 1.6 stock car physically")
	t.ok(KitTune.modes.step16.tires.RMaxFriction == nil and KitTune.modes.step16.tune.SteerDecay == nil, "the 1.6 step car carries nothing for turning yet")
	t.ok(KitTune.modes.step17.bare == true and KitTune.modes.step17.kit == KitTune.modes.stock17.kit, "the step car is the stock car physically")
	t.ok(KitTune.modes.stock17.stock == true and next(KitTune.modes.stock17.tune) == nil and next(KitTune.modes.stock17.tires) == nil, "a stock car carries no numbers of ours")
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
			t.ok(not mode.fitWheelSize or type(mode.tune.FinalDrive) == "number", `kit car {id} resizes its wheels only with a final drive to scale`)
			local wheels = mode.wheels
			if wheels then
				t.ok(mode.tiresAt == nil, `kit car {id} sets its wheels' own grip only where no grip plugin would write over it`)
				t.ok(wheels.front > 0 and wheels.rear > 0 and wheels.weight > 0, `kit car {id}'s wheel grip is positive`)
			end
			t.ok(next(mode.tires) == nil or mode.tiresAt ~= nil, `kit car {id} says where its tyre numbers go`)
			t.ok(mode.tune.Ratios == nil or type(mode.tune.Ratios) == "string", `kit car {id}: Ratios is the comma list the kit's patch reads`)
			carried(t, `modes.{id}.tune`, mode.tune)
			carried(t, `modes.{id}.tires`, mode.tires)
		end
	end
	for _, id in KitTune.parked do
		t.ok(KitTune.modes[id] ~= nil, `parked kit car {id} is a car`)
		t.ok(not listed[id], `parked kit car {id} is not on the switch too`)
	end
	for id in KitTune.modes do
		t.ok(listed[id] or table.find(KitTune.parked, id) ~= nil, `kit car {id} is on the switch, or parked on purpose`)
	end
	carried(t, "common", KitTune.common)
	t.ok(table.find(KitTune.touch.looks, "dark") == 1, "the reference game's dark look is the first phone look")
	t.ok(KitTune.swap.underM > 3 and KitTune.swap.underM < 30, "the waiting kit car is under the road, above where a car of ours is re-parked")
	t.ok(KitTune.swap.keepTook > 0 and KitTune.swap.keepTook < 1 and KitTune.swap.keepForS > 0, "the swap's speed hand-over ends")
end
