--!strict
-- The recordings' modes (ClipModes): each one only names keys the arcade
-- drive and the camera's chase profiles have, with the type CarConfig gives
-- them (a typo would merge in silently and do nothing), and runs on the
-- arcade drive.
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
		for section, values in mode.over do
			t.ok(section == "arcade" or section == "camera", `mode {id} only changes arcade and camera (found {section})`)
			if section == "arcade" then
				for k, v in values do
					t.ok(type((CarConfig.arcade :: any)[k]) == type(v), `mode {id}: arcade.{k} exists and is a {type(v)}`)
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
		local arcade = mode.over.arcade
		t.ok(arcade ~= nil and arcade.enabled == true, `mode {id} runs on the arcade drive`)
		t.ok(mode.over.physical == nil, `mode {id} leaves the physical drive alone`)
	end
	for id in ClipModes.modes do
		t.ok(listed[id] == true, `mode {id} is on the button's list`)
	end
	t.ok(ClipModes.resolve("nope") == nil and ClipModes.resolve("") == nil and ClipModes.resolve(nil) == nil, "an unknown or empty mode is off")
	t.ok(ClipModes.resolve(ClipModes.order[1]) == ClipModes.order[1], "a listed mode resolves to itself")
end
