--!strict
-- The recordings' modes (ClipModes): each one only names keys its drive and
-- the camera's chase profiles have, with the type CarConfig gives them (a
-- typo would merge in silently and do nothing), and runs on one drive: the
-- arcade one, or for the kit mode the physical one (with the gearbox and
-- the body's drag it needs), or for the Tuner modes the tyre one (arcade
-- off, with every drift-style rule restated so the car's own style is not
-- on under it).
local Shared = script.Parent.Parent
local CarConfig = require(Shared.CarConfig)
local ClipModes = require(Shared.ClipModes)

-- A tyre-drive mode's sections: every key, however deep, is one CarConfig
-- has, with its type. A list (a curve, the gear ratios) is checked as a
-- whole.
local function fitsConfig(t: any, id: string, path: string, base: any, v: any)
	if type(v) == "table" and type(base) == "table" and #v == 0 and next(v) ~= nil then
		for k, inner in v do
			fitsConfig(t, id, `{path}.{k}`, base[k], inner)
		end
	else
		t.ok(type(base) == type(v), `mode {id}: {path} exists and is a {type(v)}`)
	end
end

local TYRE_SECTIONS = { "arcade", "body", "tires", "drivetrain", "steering", "handbrake", "drift", "line", "camera" }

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
		local onTyres = not onPhysical and mode.over.arcade ~= nil and mode.over.arcade.enabled == false
		for section, values in mode.over do
			if onTyres then
				t.ok(table.find(TYRE_SECTIONS, section) ~= nil, `mode {id} only changes the tyre drive's sections (found {section})`)
				if section ~= "camera" then
					fitsConfig(t, id, section, (CarConfig :: any)[section], values)
					continue
				end
			elseif onPhysical then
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
		if onTyres then
			-- The tyre drive runs when the other two are off; a car's drift
			-- style sets rules in drift and line, so a mode restates both
			-- whole, and switches the throw controller off.
			for k in CarConfig.drift :: any do
				t.ok(mode.over.drift ~= nil and mode.over.drift[k] ~= nil, `mode {id} restates drift.{k}`)
			end
			for k in CarConfig.line :: any do
				t.ok(mode.over.line ~= nil and mode.over.line[k] ~= nil, `mode {id} restates line.{k}`)
			end
			local steering = mode.over.steering
			t.ok(steering ~= nil and steering.throwMinSpeedKmh >= 1000, `mode {id} has the throw controller off`)
			t.ok(steering ~= nil and steering.rawArrows == true, `mode {id} takes the arrows as pressed`)
			local ratios = mode.over.drivetrain and mode.over.drivetrain.gearRatios
			if ratios then
				for i = 2, #ratios do
					t.ok(ratios[i] < ratios[i - 1], `mode {id}: gear {i} is taller than gear {i - 1}`)
				end
			end
			local curve = mode.over.tires and mode.over.tires.rearSpeedGrip
			if curve then
				for i = 2, #curve do
					t.ok(curve[i][1] > curve[i - 1][1], `mode {id}: rearSpeedGrip point {i} is at a higher speed`)
				end
			end
		elseif onPhysical then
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
		t.ok(listed[id] == true, `mode {id} is on the button's list`)
	end
	t.ok(ClipModes.resolve("nope") == nil and ClipModes.resolve("") == nil and ClipModes.resolve(nil) == nil, "an unknown or empty mode is off")
	t.ok(ClipModes.resolve(ClipModes.order[1]) == ClipModes.order[1], "a listed mode resolves to itself")
end
