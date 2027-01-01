--!strict
-- The mods show of a pack's car (GarageConfig.packs.mods): the looks its panels
-- land in, one after another. Which comes next is read off the way the car
-- faces, so that what changed is always on the side turned to you.
local CarMods = require(script.Parent.CarMods)
local GarageConfig = require(script.Parent.GarageConfig)

local ModShow = {}

export type Show = GarageConfig.ModShow
export type Look = GarageConfig.ModLook

function ModShow.of(packId: string): Show?
	return GarageConfig.packs.mods[packId]
end

-- The look to land in with the car facing `deg` (0 the nose, 90 the right side):
-- of those not in `done`, the one seen best from there; nil once all are. The
-- car as it came is such a round's first, and not among them.
function ModShow.next(show: Show, deg: number, done: { [string]: boolean }): Look?
	local best: Look? = nil
	local least = math.huge
	for _, look in show.looks do
		local off = math.abs((deg - look.deg + 180) % 360 - 180)
		if not done[look.id] and off < least then
			best, least = look, off
		end
	end
	return best
end

-- What the car wears under its panels while they are up: the look's own parts
-- and no panel.
function ModShow.bare(show: Show, set: CarMods.Choices): CarMods.Choices
	local out = table.clone(set)
	for slot, option in show.off do
		out[slot] = option
	end
	return out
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
