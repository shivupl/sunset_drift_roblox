--!strict
-- The recordings' modes (ClipModes): each one only names keys its drive and
-- the camera's chase profiles have, with the type CarConfig gives them (a
-- typo would merge in silently and do nothing), and runs on one drive: the
-- arcade one, or for the kit mode the physical one (with the gearbox and
-- the body's drag it needs).
local Shared = script.Parent.Parent
local CarConfig = require(Shared.CarConfig)
local ClipModes = require(Shared.ClipModes)

return function(t: any)
	t.ok(#ClipModes.order > 0, "there is at least one mode")
	local listed: { [string]: boolean } = {}
	for _, id in ClipModes.order do
		listed[id] = true
		local mode = ClipModes.modes[id]
		t.ok(mode ~= nil, `mode {id} is defined`)
		if not mode then
			continue
		end
		t.ok(mode.name ~= "" and mode.blurb ~= "", `mode {id} has a name and a line`)
		local onPhysical = mode.over.physical ~= nil
		for section, values in mode.over do
			if onPhysical then
				t.ok(
					section == "physical" or section == "drivetrain" or section == "body" or section == "camera",
					`mode {id} only changes physical, drivetrain, body and camera (found {section})`
				)
			else
				t.ok(section == "arcade" or section == "camera", `mode {id} only changes arcade and camera (found {section})`)
			end
			if section == "arcade" or section == "physical" or section == "drivetrain" or section == "body" then
				for k, v in values do
					local base = ((CarConfig :: any)[section] :: any)[k]
					-- physical.layout is nil in CarConfig (the car's own) and a
					-- string in a mode.
					local fits = type(base) == type(v) or (section == "physical" and k == "layout" and type(v) == "string")
					t.ok(fits, `mode {id}: {section}.{k} exists and is a {type(v)}`)
				end
			elseif section == "camera" then
				for k, profiles in values do
					if k == "swingMaxDeg" then
						t.ok(type(profiles) == "number" and type(CarConfig.camera.swingMaxDeg) == "number", `mode {id}: camera.swingMaxDeg is a number`)
						continue
					end
					t.ok(k == "profiles", `mode {id}: camera only changes profiles and swingMaxDeg (found {k})`)
					for profile, numbers in profiles do
						local base = (CarConfig.camera.profiles :: any)[profile]
						t.ok(profile == "normal" or profile == "drift", `mode {id}: camera profile {profile} is a chase one`)
						for field, v in numbers do
							t.ok(base ~= nil and type(base[field]) == type(v), `mode {id}: camera.{profile}.{field} exists and is a {type(v)}`)
						end
					end
				end
			end
		end
		if onPhysical then
			t.ok(mode.over.physical.enabled == true, `mode {id} runs on the physical drive`)
			t.ok(mode.over.arcade == nil, `mode {id} leaves the arcade drive alone`)
			local ratios = mode.over.drivetrain and mode.over.drivetrain.gearRatios
			if ratios then
				for i = 2, #ratios do
					t.ok(ratios[i] < ratios[i - 1], `mode {id}: gear {i} is taller than gear {i - 1}`)
				end
			end
		else
			local arcade = mode.over.arcade
			t.ok(arcade ~= nil and arcade.enabled == true, `mode {id} runs on the arcade drive`)
		end
	end
	for id in ClipModes.modes do
		t.ok(listed[id] == true or table.find(ClipModes.parked, id) ~= nil, `mode {id} is on the button's list, or parked on purpose`)
		t.ok(not (listed[id] and table.find(ClipModes.parked, id)), `mode {id} is not both listed and parked`)
	end
	t.ok(ClipModes.resolve("nope") == nil and ClipModes.resolve("") == nil and ClipModes.resolve(nil) == nil, "an unknown or empty mode is off")
	t.ok(ClipModes.resolve(ClipModes.order[1]) == ClipModes.order[1], "a listed mode resolves to itself")
end
