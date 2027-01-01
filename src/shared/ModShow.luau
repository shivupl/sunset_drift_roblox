--!strict
-- The mods show of a pack's car (GarageConfig.packs.mods): one turn of it, each
-- mod going on as the car's own side for it comes round, so that what changes is
-- always what is turned to you.
local CarMods = require(script.Parent.CarMods)
local GarageConfig = require(script.Parent.GarageConfig)

local ModShow = {}

export type Show = GarageConfig.ModShow
export type Look = GarageConfig.ModLook

function ModShow.of(packId: string): Show?
	return GarageConfig.packs.mods[packId]
end

local function past(deg: number, at: number, span: number): boolean
	return (deg - at) % 360 <= span
end

-- The look whose side faces the eye with the car at `deg` (0 the nose, 90 the
-- right side), of those not in `done`; nil: none there now. The first before any
-- other: they build on it, and the whole car's lift ends at the last one's side.
function ModShow.next(show: Show, deg: number, done: { [string]: boolean }): Look?
	for i, look in show.looks do
		if not done[look.id] then
			if past(deg, look.at, show.span) then
				return look
			elseif i == 1 then
				return nil
			end
		end
	end
	return nil
end

-- Whether all have been on and the car faces as it should for the last lift.
function ModShow.home(show: Show, deg: number, done: { [string]: boolean }): boolean
	for _, look in show.looks do
		if not done[look.id] then
			return false
		end
	end
	return past(deg, show.home.at, show.home.span)
end

-- How far the car has yet to turn for what comes next, degrees; 0: it is there.
function ModShow.ahead(show: Show, deg: number, done: { [string]: boolean }): number
	local least = math.huge
	for i, look in show.looks do
		if not done[look.id] then
			least = math.min(least, if past(deg, look.at, show.span) then 0 else (look.at - deg) % 360)
			if i == 1 then
				return least
			end
		end
	end
	if least == math.huge then
		return if past(deg, show.home.at, show.home.span) then 0 else (show.home.at - deg) % 360
	end
	return least
end

-- What the car wears while panels are up between two looks: the next one's parts,
-- and off every panel it changes (`all`: every one there is). The second: whether
-- any panel leaves at all.
function ModShow.air(show: Show, was: CarMods.Choices, set: CarMods.Choices, all: boolean): (CarMods.Choices, boolean)
	local out = table.clone(set)
	if all then
		for slot, option in show.off do
			out[slot] = option
		end
		return out, true
	end
	local any = false
	for slot, bare in show.off do
		local a, b = was[slot] or CarMods.STOCK, set[slot] or CarMods.STOCK
		local tinted = false
		for finish, of in show.tints do
			tinted = tinted or (of == slot and was[finish] ~= set[finish])
		end
		if a ~= b then
			-- (A wing of the two: that one alone.)
			out[slot] = if b == CarMods.STOCK then a elseif a == CarMods.STOCK then b else bare
			any = true
		elseif tinted and a == CarMods.STOCK then
			out[slot] = bare
			any = true
		end
	end
	return out, any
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
