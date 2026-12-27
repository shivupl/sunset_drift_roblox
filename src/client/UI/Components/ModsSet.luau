--!strict
-- MODS in three sections (CarMods.sections) as things a menu can show: a
-- section's items, and each item's controls with what they stand at, so every
-- look after PANEL (ModsLooks) lists the same things and differs only in how.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local CarMods = require(Shared:WaitForChild("CarMods"))
local UI = script.Parent.Parent
local Loc = require(UI:WaitForChild("Loc"))
local Types = require(UI.Parent:WaitForChild("Garage"):WaitForChild("Looks"):WaitForChild("Types"))

local ModsSet = {}

-- One choice: words to pick from, or a switch. `sides`: the car's left,
-- right or both, under a pick whose word has them.
export type Control = {
	id: string,
	name: string,
	slot: string?,
	options: { CarMods.Option }, -- (a switch: none)
	switch: boolean,
	turn: string?, -- (a switch: the option it puts on)
	black: string?, -- a paint-it-black: its part, in a word (CarMods.Sub)
	now: () -> string?, -- the word picked; nil: none of them
	sides: () -> { CarMods.Option }?,
	side: () -> string,
	pick: (o: CarMods.Option) -> (),
	on: () -> boolean,
	flip: () -> (),
	stop: () -> string?, -- another part stops it: the words to say so
	changed: () -> boolean,
}
export type Item = {
	id: string,
	entry: CarMods.Entry,
	name: string,
	lead: Control?,
	subs: { Control },
	word: () -> string, -- what it stands at
	changed: () -> boolean,
	slots: { string },
}
export type Section = { id: string, def: CarMods.Section, name: string, items: { Item }, slots: { string }, changed: () -> boolean }

-- The kit's words are capitals; these menus are not.
function ModsSet.say(s: string): string
	return string.upper(string.sub(s, 1, 1)) .. string.lower(string.sub(s, 2))
end

-- "Left cut", "Both off".
function ModsSet.sided(side: CarMods.Option, of: CarMods.Option): string
	return `{ModsSet.say(side.name)} {string.lower(of.name)}`
end

local function plain(options: { CarMods.Option }): { CarMods.Option }
	local out: { CarMods.Option } = {}
	for i, o in options do
		local copy = table.clone(o)
		copy.name = ModsSet.say(o.name)
		out[i] = copy
	end
	return out
end

local function control(mods: Types.Mods, slot: string, sub: CarMods.Sub?): Control?
	local found = CarMods.row(mods.carId, slot)
	if not found then
		return nil
	end
	local row: CarMods.Row = found
	local options: { CarMods.Option } = plain(row.options or {})
	local function now(): string
		return mods.choices()[slot] or CarMods.STOCK
	end
	-- The word picked: the option itself, or the one it is a side of.
	local function group(): CarMods.Option?
		local id = now()
		for _, o in options do
			if o.id == id then
				return o
			end
			for _, m in (o.more or {}) :: { CarMods.Option } do
				if m.id == id then
					return o
				end
			end
		end
		return nil
	end
	local turn = row.switch
	return {
		id = slot,
		name = if sub then sub.name else row.name,
		slot = slot,
		options = options,
		switch = turn ~= nil,
		turn = turn,
		black = if sub then sub.black else nil,
		now = function()
			local o = group()
			return if o then o.id else nil
		end,
		sides = function()
			local o = group()
			local more = if o then o.more else nil
			return if more then plain(more) else nil
		end,
		side = now,
		pick = function(o: CarMods.Option)
			mods.set(row, o.id, o.shot)
		end,
		on = function()
			-- (`takesOff`: the switch stands on while the part is there.)
			return (now() == turn) ~= (row.takesOff == true)
		end,
		flip = function()
			if turn then
				mods.set(row, if now() == turn then CarMods.STOCK else turn)
			end
		end,
		stop = function()
			local why = CarMods.stopped(row, mods.choices())
			return if why then ModsSet.say(why) else nil
		end,
		changed = function()
			return now() ~= CarMods.STOCK
		end,
	}
end

-- The ready-made builds as one pick.
local function builds(mods: Types.Mods): Control
	local cards = CarMods.cards(mods.carId, "builds")
	local options: { CarMods.Option } = {}
	for i, card in cards do
		options[i] = { id = card.key, name = ModsSet.say(card.name) }
	end
	local function now(): string?
		for _, card in cards do
			if mods.isOn(card) then
				return card.key
			end
		end
		return nil
	end
	return {
		id = "builds",
		name = "Ready builds",
		slot = nil,
		options = options,
		switch = false,
		now = now,
		sides = function()
			return nil
		end,
		side = function()
			return ""
		end,
		pick = function(o: CarMods.Option)
			for _, card in cards do
				if card.key == o.id then
					mods.wear(card)
				end
			end
		end,
		on = function()
			return false
		end,
		flip = function() end,
		stop = function()
			return nil
		end,
		changed = function()
			local key = now()
			return key ~= nil and key ~= cards[1].key
		end,
	}
end

local function itemOf(mods: Types.Mods, entry: CarMods.Entry): Item
	local lead = if entry.cards then builds(mods) elseif entry.slot then control(mods, entry.slot) else nil
	local subs: { Control } = {}
	local slots: { string } = {}
	if entry.slot then
		table.insert(slots, entry.slot)
	end
	for _, sub in entry.subs do
		local c = control(mods, sub.slot, sub)
		if c then
			table.insert(subs, c)
			table.insert(slots, sub.slot)
		end
	end
	return {
		id = entry.id,
		entry = entry,
		name = entry.name,
		lead = lead,
		subs = subs,
		slots = slots,
		word = function()
			if lead then
				local why = lead.stop()
				if why then
					return why
				elseif lead.switch then
					return if lead.on() then "On" else "Off"
				end
				local id = lead.now()
				for _, o in lead.options do
					if o.id == id then
						for _, m in (lead.sides() or {}) :: { CarMods.Option } do
							if m.id == lead.side() then
								return ModsSet.sided(m, o)
							end
						end
						return o.name
					end
				end
				return "Your mix"
			end
			local n = 0
			for _, c in subs do
				if c.changed() then
					n += 1
				end
			end
			return if n == 0 then "Off" else `{n} on`
		end,
		changed = function()
			if lead and lead.changed() then
				return true
			end
			for _, c in subs do
				if c.changed() then
					return true
				end
			end
			return false
		end,
	}
end

-- An item's lead choice as pictures to pick from, stock first and every side a
-- picture of its own, so nothing is a second step. None: it has no lead.
-- `picture`: its own view, on an item whose faces are its parts (each on or
-- off by itself).
export type Face = { id: string, name: string, card: CarMods.Card?, picture: CarMods.Picture?, wear: CarMods.Choices, left: boolean, on: () -> boolean, pick: () -> () }
function ModsSet.faces(mods: Types.Mods, item: Item): { Face }
	local out: { Face } = {}
	if item.entry.faces then
		for i, sub in item.entry.subs do
			local part = item.subs[i]
			table.insert(out, { id = sub.slot, name = part.name, card = nil, picture = sub.picture, wear = if sub.picture then sub.picture.wear or {} else {}, left = false, on = part.on, pick = part.flip })
		end
		return out
	end
	local c = item.lead
	if not c then
		return out
	end
	if item.entry.cards then
		for _, card in CarMods.cards(mods.carId, "builds") do
			table.insert(out, { id = card.key, name = ModsSet.say(card.name), card = card, picture = nil, wear = {}, left = false, on = function()
				return mods.isOn(card)
			end, pick = function()
				mods.wear(card)
			end })
		end
		return out
	end
	local slot = c.slot :: string
	local function add(o: CarMods.Option, name: string)
		table.insert(out, {
			id = o.id,
			name = name,
			card = nil,
			picture = nil,
			wear = CarMods.alone(slot, o.id),
			left = string.sub(o.id, 1, 4) == "left",
			on = function()
				return (mods.choices()[slot] or CarMods.STOCK) == o.id
			end,
			pick = function()
				local row = CarMods.row(mods.carId, slot)
				if row then
					mods.set(row, o.id, o.shot)
				end
			end,
		})
	end
	local turn = c.turn
	if turn then
		-- (`takesOff`: as it came it is there, so stock is On.)
		local row = CarMods.row(mods.carId, slot)
		local there = row ~= nil and row.takesOff == true
		add({ id = CarMods.STOCK, name = "" }, if there then "On" else "Off")
		add({ id = turn, name = "" }, if there then "Off" else "On")
		return out
	end
	for _, o in c.options do
		if o.more then
			for _, m in o.more do
				add(m, ModsSet.sided(m, o))
			end
		else
			add(o, o.name)
		end
	end
	return out
end

function ModsSet.sections(mods: Types.Mods): { Section }
	local out: { Section } = {}
	for _, def in CarMods.sections(mods.carId) do
		local items: { Item } = {}
		local slots: { string } = if def.cards then { def.cards } else {}
		for _, entry in def.entries do
			local item = itemOf(mods, entry)
			table.insert(items, item)
			for _, slot in item.slots do
				if not table.find(slots, slot) then
					table.insert(slots, slot)
				end
			end
		end
		table.insert(out, {
			id = def.id,
			def = def,
			name = Loc.t("garage.mods." .. def.id, nil, def.name),
			items = items,
			slots = slots,
			changed = function()
				local choices = mods.choices()
				for _, slot in slots do
					if choices[slot] then
						return true
					end
				end
				return false
			end,
		})
	end
	return out
end

-- The item a panel of the car stands for, `first`'s own before the others'.
function ModsSet.behind(sections: { Section }, first: Section, panel: string): (Section?, Item?)
	local order = { first }
	for _, s in sections do
		if s ~= first then
			table.insert(order, s)
		end
	end
	for _, s in order do
		if table.find(s.def.panels, panel) then
			return s, nil
		end
		for _, item in s.items do
			if table.find(item.entry.panels, panel) then
				return s, item
			end
		end
	end
	return nil, nil
end

return ModsSet
