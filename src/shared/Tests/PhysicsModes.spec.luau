--!strict
-- The front-wheel-drive modes on Roblox's wheels (PhysicsModes): each one
-- only names keys the physical drive has, with the type CarConfig gives
-- them (a typo would merge in silently and do nothing), turns the drive on
-- and drives the front wheels.
local Shared = script.Parent.Parent
local CarConfig = require(Shared.CarConfig)
local PhysicsModes = require(Shared.PhysicsModes)

return function(t: any)
	t.ok(#PhysicsModes.order > 0, "there is at least one mode")
	local listed: { [string]: boolean } = {}
	for _, id in PhysicsModes.order do
		listed[id] = true
		local mode = PhysicsModes.modes[id]
		t.ok(mode ~= nil, `mode {id} is defined`)
		if not mode then
			continue
		end
		t.ok(mode.name ~= "" and mode.blurb ~= "", `mode {id} has a name and a line`)
		for section, values in mode.over do
			t.ok(section == "physical", `mode {id} only changes physical (found {section})`)
			for k, v in values do
				if k == "layout" then
					-- nil in CarConfig (the car's own layout), so no type to match.
					t.ok(v == "FWD", `mode {id} drives the front wheels`)
				else
					t.ok(type((CarConfig.physical :: any)[k]) == type(v), `mode {id}: physical.{k} exists and is a {type(v)}`)
				end
			end
		end
		local physical = mode.over.physical
		t.ok(physical ~= nil and physical.enabled == true, `mode {id} turns the physical drive on`)
		t.ok(physical ~= nil and physical.layout == "FWD", `mode {id} is front-wheel drive`)
		t.ok(physical ~= nil and physical.rearFriction < physical.frontFriction, `mode {id}: the tail grips less than the nose`)
	end
	for id in PhysicsModes.modes do
		t.ok(listed[id] == true, `mode {id} is on the button's list`)
	end
	t.ok(PhysicsModes.resolve("nope") == nil and PhysicsModes.resolve("") == nil and PhysicsModes.resolve(nil) == nil, "an unknown or empty mode is off")
	t.ok(PhysicsModes.resolve(PhysicsModes.order[1]) == PhysicsModes.order[1], "a listed mode resolves to itself")
end
