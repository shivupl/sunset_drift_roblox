--!strict
-- The street kits' rules as plain functions: which pieces show for a build, and
-- how low a car can sit. No Instances, no services, nothing calls it yet. Use
-- it, or move the logic into the game's own modules.
local KitRules = {}

export type Build = { [string]: string } -- slot id -> option; a missing slot is "stock"
export type Result = {
	show: { string }, -- kit pieces to draw, wheel pieces left out
	wheels: { string }?, -- kit wheel pieces, or nil for the car's own wheels
	hide: { [string]: boolean }, -- the car's own pieces to hide
	recolour: { [string]: any }, -- piece name (the car's or the kit's) -> look
	picks: { [string]: string }, -- the build after the Misc sets had their say
}

local function matches(name: string, pattern: string): boolean
	local stem = string.match(pattern, "^(.*)%*$")
	return if stem then string.sub(name, 1, #stem) == stem else name == pattern
end

-- `edited`: true if this car's OPTIONAL file is in the game. When it is not,
-- leave the options in kit.needsEdited out of the menu.
function KitRules.resolve(kit: any, build: Build, edited: boolean): Result
	local picks: Build = table.clone(build)
	local miscOn = {}
	for slot, set in kit.misc do
		if (build[slot] or "stock") ~= "stock" then
			table.insert(miscOn, slot)
			for other, option in set.sets do
				picks[other] = option
			end
		end
	end
	local function pick(slot: string): string
		return picks[slot] or "stock"
	end
	local function groupOn(group: string): boolean
		for _, pair in (kit.under[group] or {}) :: { { string } } do
			local now = pick(pair[1])
			if now == pair[2] or (pair[2] == "*" and now ~= "stock") then
				return true
			end
		end
		return false
	end

	-- What comes off: names from `hides`, patterns from the clashes and Misc.
	local off: { [string]: boolean } = {}
	local function take(list: { string }?)
		for _, name in (list or {}) :: { string } do
			off[name] = true
		end
	end
	for slot, options in kit.hides do
		take(options[pick(slot)])
	end
	take(kit.logoHides)
	take(kit.baseHides) -- the Camry only
	if groupOn("front") then
		take(kit.openHides)
	end
	local patterns: { string } = {}
	for _, clash in kit.clashes do
		if pick(clash.slot) == clash.option then
			table.move(clash.hide, 1, #clash.hide, #patterns + 1, patterns)
		end
	end
	for _, slot in miscOn do
		local hides = kit.misc[slot].hides
		table.move(hides, 1, #hides, #patterns + 1, patterns)
	end
	local function covered(name: string): boolean
		for _, pattern in patterns do
			if matches(name, pattern) then
				return true
			end
		end
		return false
	end

	-- Looks: Misc first, so that a paint finish wins over it.
	local recolour: { [string]: any } = if kit.baseRecolours then table.clone(kit.baseRecolours) else {}
	for _, misc in { true, false } do
		for slot, options in kit.recolours do
			if (string.match(slot, "^misc_") ~= nil) == misc then
				for name, look in options[pick(slot)] or {} do
					recolour[name] = look
				end
			end
		end
	end

	local hide: { [string]: boolean } = {}
	for name in off do
		if not kit.pieces[name] then
			hide[name] = true
		end
	end
	for _, pattern in patterns do
		if not kit.pieces[pattern] and not string.find(pattern, "*", 1, true) then
			hide[pattern] = true
		end
	end

	local show: { string } = {}
	for name, piece in kit.pieces do
		local slot, option = piece.slot, piece.option
		local on
		if slot == "split" or slot == "wheels" then
			on = false -- below
		elseif slot == "base" then
			on = true
		elseif slot == "inner" then
			on = groupOn(if option == "fenders" then "fenders" .. string.sub(name, -2) else option)
		else
			on = pick(slot) == option
			if slot == "brace" or slot == "misc_engine" then
				on = on and pick("bonnet") == "off"
			end
		end
		if on and not covered(name) and (edited or not piece.store) then
			table.insert(show, name)
		end
	end
	if edited then
		for whole, parts in kit.splits do
			local cut = false
			for _, part in parts do
				cut = cut or off[part] or recolour[part] ~= nil or covered(part)
			end
			if cut then
				hide[whole] = true
				for _, part in parts do
					if not off[part] and not covered(part) then
						table.insert(show, part)
					end
				end
			end
		end
	end
	table.sort(show)
	return { show = show, wheels = kit.wheelSets[pick("wheels")], hide = hide, recolour = recolour, picks = picks }
end

export type Stance = {
	front: number, rear: number, -- mm, 0 = level stock height
	camberFront: number, camberRear: number, -- degrees, top in
	widthFront: number, widthRear: number, -- mm out
	tyreSize: number, -- percent
}

local function place(steps: { number }, value: number): (number, number)
	local i = 1
	while i < #steps - 1 and value > steps[i + 1] do
		i += 1
	end
	return i, math.clamp((value - steps[i]) / (steps[i + 1] - steps[i]), 0, 1)
end

-- The lowest height (mm) at one end: no tyre in a panel, 25 mm off the ground.
function KitRules.minHeight(kit: any, stance: Stance, atEnd: "front" | "rear", wheels: string, miscOn: boolean): number
	local s = kit.stance
	local isFront = atEnd == "front"
	local size = stance.tyreSize / 100
	local i, p = place(s.sizeSteps, size)
	local j, q = place(s.camberSteps, if isFront then stance.camberFront else stance.camberRear)
	local k, r = place(s.widthStepsM, (if isFront then stance.widthFront else stance.widthRear) / 1000)
	local nc, nw = #s.camberSteps, #s.widthStepsM
	local lowest = -1000
	for set, ends in s.minHeightMm do
		local numbers = ends[atEnd] and ends[atEnd][wheels]
		if numbers and (set == "base" or miscOn) then
			local h = 0
			for _, a in { { i, 1 - p }, { i + 1, p } } do
				for _, b in { { j, 1 - q }, { j + 1, q } } do
					for _, c in { { k, 1 - r }, { k + 1, r } } do
						h += a[2] * b[2] * c[2] * numbers[(((a[1] - 1) * nc + b[1] - 1) * nw + c[1])]
					end
				end
			end
			lowest = math.max(lowest, h)
		end
	end
	local ground = 25 - (s.clearanceM[atEnd] + s.bodyLevelM[atEnd] - s.wheelRadiusM * (1 - size)) * 1000
	return math.ceil(math.max(lowest + 3, ground))
end

-- Both heights raised to what is allowed. `wheels`: "stock" or a wheel option.
-- `miscOn`: any of the front, rear or sides Misc sets is on.
function KitRules.clampHeights(kit: any, stance: Stance, wheels: string, miscOn: boolean): (number, number)
	local low = KitRules.minHeight(kit, stance, "front", wheels, miscOn)
	local lowRear = KitRules.minHeight(kit, stance, "rear", wheels, miscOn)
	local front, rear = math.max(stance.front, low), math.max(stance.rear, lowRear)
	-- A tipped body moves its arches back and forth: keep a little more.
	local tip = math.ceil(math.abs(front - rear) * 0.18)
	if tip > 0 then
		front, rear = math.max(front, low + tip), math.max(rear, lowRear + tip)
	end
	return front, rear
end

return KitRules
