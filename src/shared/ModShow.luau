--!strict
-- The mods show of a pack's car (GarageConfig.packs.mods): which of its body
-- mods it wears at each point of its turn. Nothing but the way the car faces
-- decides it, so the show runs as smoothly back as forth under a hand.
local CarMods = require(script.Parent.CarMods)
local GarageConfig = require(script.Parent.GarageConfig)

local ModShow = {}

export type Show = GarageConfig.ModShow
export type Step = GarageConfig.ModStep

function ModShow.of(packId: string): Show?
	return GarageConfig.packs.mods[packId]
end

-- Whether a step is on with the car facing `deg` (0 the nose, 90 the right side).
function ModShow.isOn(step: Step, deg: number): boolean
	return (deg - step.from) % 360 < (step.to - step.from) % 360
end

-- What the car wears facing `deg`: the parts chosen, the stance (nil: as it
-- came) and the step named, the last one its turn has brought. `without`: steps
-- left out.
function ModShow.at(show: Show, deg: number, without: { [string]: boolean }?): (CarMods.Choices, CarMods.Values?, Step?)
	local choices: CarMods.Choices = {}
	local stance: CarMods.Values? = nil
	local named: Step? = nil
	local since = math.huge
	for _, step in show.steps do
		if (without and without[step.id]) or not ModShow.isOn(step, deg) then
			continue
		end
		for slot, option in step.set or {} :: { [string]: string } do
			choices[slot] = option
		end
		stance = step.stance or stance
		local ago = (deg - step.from) % 360
		if ago < since then
			named, since = step, ago
		end
	end
	return choices, stance, named
end

-- The word a look carries for that (CarLook `mods`); nil: nothing on.
function ModShow.word(carId: string, choices: CarMods.Choices, stance: CarMods.Values?): string?
	local all = table.clone(choices)
	if stance then
		all.stance = CarMods.stanceCode(stance)
	end
	return CarMods.encode(carId, all)
end

-- How many parts the garage has for a car.
function ModShow.count(carId: string): number
	local n = 0
	for _, section in CarMods.sections(carId) do
		for _, group in section.groups do
			n += #group.items
		end
	end
	return n
end

return ModShow
