--!strict
-- A car's body mods: the parts that come off, get cut or are swapped on a car
-- with a street kit (StreetKits/Cars, nine of them). The owner, 2026-12-26:
-- customizing should be "bumper removals and more cultural stuff" over
-- colours; the Kamri '07's kit first, and on 2026-12-27 "all the stuff for the
-- rest of my street cars and their mods", with a new one for the Kamri.
--
-- Rules only, shared by the server (what may be saved), the garage (what is
-- offered) and client CarKit (what is drawn). A car's choices are {slot =
-- option}; they travel in its look (CarLook) as one short word, a letter for
-- the slot and a digit for the option ("A1B2"), then its stance, if it has one:
-- a "~" and a character a slider ("A1~gg0000"). THE ORDER OF `saved` BELOW, OF
-- ITS OPTIONS AND OF THE SLIDERS IS THEREFORE SAVED DATA: add new ones at the
-- end only.
--
-- StreetKits/KitRules, Slots and Cars are the kits as they were delivered
-- (street-kits/README.md); what the game changes in them is in StreetKits/Ours,
-- what it makes of them here and in StreetKits/Menu. A car with no mods has none of a kit's pieces, its base
-- ones neither; only its body stands at the kit's level (CarMods.level).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StreetKits = script.Parent.StreetKits
local KitRules = require(StreetKits.KitRules)
local Slots = require(StreetKits.Slots)
local Menu = require(StreetKits.Menu)
local Ours = require(StreetKits.Ours)
local CosmeticsConfig = require(script.Parent.CosmeticsConfig)

local CarMods = {}

export type Paint = { color: Color3, transparency: number?, material: Enum.Material? }
export type Piece = {
	mesh: string,
	slot: string, -- (or "base", "inner", "split", "wheels")
	option: string,
	sizeM: { number },
	offsetM: { number },
	color: Color3?,
	paint: boolean?, -- the car's own paint
	like: string?, -- looks as this piece of the car does
	look: string?, -- a picture (ReplicatedStorage.CarLooks)
	material: Enum.Material?,
	transparency: number?,
	store: boolean?,
}
export type Kit = {
	carId: string,
	misc: { [string]: { name: string, hides: { string }, sets: { [string]: string } } },
	splits: { [string]: { string } },
	hides: { [string]: { [string]: { string } } },
	clashes: { { slot: string, option: string, hide: { string } } },
	wheelSets: { [string]: { string } },
	caliperPieces: { string },
	stance: { bodyLevelM: { front: number, rear: number } },
	pieces: { [string]: Piece },
	logoHides: { string },
	-- The Kamri '07's alone.
	extraSlots: { { id: string, name: string, options: { string } } }?,
	extraOptions: { [string]: { string } }?,
	standsBack: { [string]: string }?,
	oldNames: { wheels: { [string]: string }, stance: { [string]: { [string]: number } } }?,
}
export type Choices = { [string]: string }
export type Menu = Menu.Menu
export type Section = Menu.Section
export type Group = Menu.Group
export type Item = Menu.Item
export type Panel = Menu.Panel
export type Picture = Menu.Picture

CarMods.STOCK = "stock"
CarMods.whole = Menu.whole
-- The word in a look: longer than any kit can need, and short enough for the
-- server's limit on an argument (CosmeticsService MAX_ARG_LENGTH).
CarMods.MAX_LENGTH = 64

type Loaded = { kit: Kit, menu: Menu }
local loaded: { [string]: Loaded } = {}
-- A car's kit, read the first time it is asked for: each is some 60 KB of
-- tables, and most players see a few of the nine.
local function of(carId: string): Loaded?
	local l = loaded[carId]
	if l then
		return l
	end
	local module = StreetKits.Cars:FindFirstChild(carId)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end
	local kit = (require :: any)(module) :: Kit
	Ours.put(carId, kit)
	local made: Loaded = { kit = kit, menu = Menu.of(carId, kit) }
	loaded[carId] = made
	return made
end

local ids: { [string]: number }? = nil

function CarMods.kitOf(carId: string): Kit?
	local l = of(carId)
	return if l then l.kit else nil
end

function CarMods.meshId(carId: string, piece: string): number?
	local l = of(carId)
	local p = if l then l.kit.pieces[piece] else nil
	if not p then
		return nil
	end
	local all = ids or require(StreetKits.Ids)
	ids = all
	return all[p.mesh]
end

------------------------------------------------------------------------
-- The word.
------------------------------------------------------------------------

-- Every slot of every car, in the order their letters were given: the Kamri's
-- first kit's thirty, then the rest. STANCE is no letter any more (it was four
-- presets there): J is read, never written.
local CUTS = { "stock", "off", "left corner cut", "right corner cut", "both corners cut" }
local FILM = { "stock", "fresh", "torn" }
local ON = { "stock", "on" }
local saved: { { id: string, options: { string } } } = {
	{ id = "front_bumper", options = CUTS },
	{ id = "rear_bumper", options = CUTS },
	{ id = "fenders", options = { "stock", "left off", "right off", "both off" } },
	{ id = "bonnet", options = { "stock", "off", "hammered" } },
	{ id = "brace", options = { "stock", "bar" } },
	{ id = "grille", options = { "stock", "black mesh", "removed" } },
	{ id = "bumper_finish", options = { "stock", "unpainted black" } },
	{ id = "bonnet_finish", options = { "stock", "satin black" } },
	{ id = "wheels", options = { "stock", "steel with covers", "black steel", "7-spoke alloy", "multi-spoke", "twin-spoke", "deep-dish mesh", "chrome five-spoke" } },
	{ id = "stance", options = { "stock", "low", "qutb", "nose down", "tail down" } },
	{ id = "exhaust", options = { "stock", "big round tips", "twin tips", "open side pipe" } },
	{ id = "film_bonnet", options = FILM },
	{ id = "film_roof", options = FILM },
	{ id = "film_boot", options = FILM },
	{ id = "film_tape", options = { "stock", "blue tape" } },
	{ id = "stickers", options = ON },
	{ id = "write_screen", options = { "stock", "yard", "year", "road" } },
	{ id = "write_door", options = { "stock", "yard", "sunset", "easy", "qutb" } },
	{ id = "write_boot", options = { "stock", "yard" } },
	{ id = "dust", options = ON },
	{ id = "headlight_film", options = { "stock", "yellow" } },
	{ id = "parking_lights", options = { "stock", "orange" } },
	{ id = "fog_lamps", options = { "stock", "yellow", "clear" } },
	{ id = "tail_lights", options = { "stock", "smoked" } },
	{ id = "window_tint", options = { "stock", "clear", "dark" } },
	{ id = "sun_strip", options = { "stock", "dark" } },
	{ id = "plates", options = { "stock", "empty holders" } },
	{ id = "seats", options = { "stock", "white", "beige", "tan", "red" } },
	{ id = "seat_nylon", options = { "stock", "clear" } },
	{ id = "mirror_hanger", options = { "stock", "beads" } },
	{ id = "misc_front", options = ON },
	{ id = "misc_rear", options = ON },
	{ id = "misc_sides", options = ON },
	{ id = "misc_engine", options = ON },
	{ id = "skirts", options = { "stock", "off" } },
}
CarMods.saved = saved

local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
local STANCE = "stance"

-- Whether this car has such an option.
local function has(kit: Kit, slotId: string, option: string): boolean
	for _, slot in Slots.slots do
		if slot.id == slotId and table.find(slot.options, option) then
			return true
		end
	end
	for _, slot in (kit.extraSlots or {}) :: { { id: string, options: { string } } } do
		if slot.id == slotId and table.find(slot.options, option) then
			return true
		end
	end
	local more = if kit.extraOptions then kit.extraOptions[slotId] else nil
	return more ~= nil and table.find(more, option) ~= nil
end

------------------------------------------------------------------------
-- The stance: six sliders (Slots.stance), drawn only (client CarKit). As a
-- choice it is one string, a character a slider: how many steps it stands
-- from its low end.
------------------------------------------------------------------------

export type Slider = { id: string, min: number, max: number, stock: number, step: number }
export type Values = { [string]: number }
-- (A finger on a 300 px track is no finer than these.) The kits' seventh, the
-- tyres' size, has no step and so is no slider: the owner, 2026-12-27,
-- "completely remove tire size as an option".
local STEPS: Values = { front = 5, rear = 5, camberFront = 0.5, camberRear = 0.5, widthFront = 2.5, widthRear = 2.5 }
local sliders: { Slider } = {}
for _, s in Slots.stance do
	if STEPS[s.id] then
		table.insert(sliders, { id = s.id, min = s.min, max = s.max, stock = s.stock, step = STEPS[s.id] })
	end
end
CarMods.sliders = sliders
-- A stance saved while there were seven has a character more: not read.
local OLD_LENGTH = #sliders + 1
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"

-- The sliders' values as a choice; "stock" when all stand where they came.
function CarMods.stanceCode(values: Values): string
	local out = ""
	local same = true
	for _, s in sliders do
		local n = math.round((math.clamp(values[s.id] or s.stock, s.min, s.max) - s.min) / s.step)
		same = same and n == math.round((s.stock - s.min) / s.step)
		out ..= string.sub(DIGITS, n + 1, n + 1)
	end
	return if same then CarMods.STOCK else out
end

-- And back; nil: no such stance.
function CarMods.stanceValues(code: string?): Values?
	local out: Values = {}
	for i, s in sliders do
		if code == nil or code == CarMods.STOCK then
			out[s.id] = s.stock
			continue
		end
		local at = if #code == #sliders or #code == OLD_LENGTH then string.find(DIGITS, string.sub(code, i, i), 1, true) else nil
		local value = if at then s.min + (at - 1) * s.step else math.huge
		if value > s.max then
			return nil
		end
		out[s.id] = value
	end
	return out
end

-- A word's letters and its stance.
local function halves(s: string): (string, string?)
	local letters, stance = string.match(s, "^(%w*)~(%w+)$")
	if letters then
		return letters, stance
	end
	return s, nil
end

-- Whether a string could be a car's mods (any car's).
function CarMods.isWord(s: any): boolean
	if type(s) ~= "string" or #s == 0 or #s > CarMods.MAX_LENGTH then
		return false
	end
	local letters, stance = halves(s)
	return string.gsub(letters, "%a%d", "") == "" and (stance == nil or CarMods.stanceValues(stance) ~= nil)
end

-- The choices as their word; nil when everything is stock.
function CarMods.encode(carId: string, choices: Choices): string?
	local kit = CarMods.kitOf(carId)
	if not kit then
		return nil
	end
	local out = {}
	for i, slot in saved do
		local option = choices[slot.id]
		local n = if option and slot.id ~= STANCE and has(kit, slot.id, option) then table.find(slot.options, option) else nil
		if n and n > 1 then
			table.insert(out, string.sub(LETTERS, i, i) .. tostring(n - 1))
		end
	end
	local stance = choices[STANCE]
	local values = if stance then CarMods.stanceValues(stance) else nil
	local code = if values then CarMods.stanceCode(values) else CarMods.STOCK
	if code ~= CarMods.STOCK then
		table.insert(out, "~" .. code)
	end
	return if #out > 0 then table.concat(out) else nil
end

-- Whether a slot is out of the game for now (the menu's `held`).
local function held(slotId: string): boolean
	return table.find(Menu.held, slotId) ~= nil
end

-- The word's choices; whatever this car's kit does not have, or has out of the
-- game for now, is dropped.
function CarMods.decode(carId: string, word: any): Choices
	local out: Choices = {}
	local kit = CarMods.kitOf(carId)
	if not kit or not CarMods.isWord(word) then
		return out
	end
	local letters, stance = halves(word)
	for letter, digit in string.gmatch(letters, "(%a)(%d)") do
		local slot = saved[string.find(LETTERS, letter, 1, true) :: number]
		local n = tonumber(digit) :: number
		local option = if slot and n > 0 then slot.options[n + 1] else nil
		if not slot or not option or held(slot.id) then
			continue
		elseif slot.id == STANCE then
			-- (The first kit's presets, in the sliders' numbers.)
			local old = if kit.oldNames then kit.oldNames.stance[option] else nil
			if old then
				out[STANCE] = CarMods.stanceCode(old)
			end
		elseif has(kit, slot.id, option) then
			out[slot.id] = option
		end
	end
	local values = if stance then CarMods.stanceValues(stance) else nil
	if values then
		out[STANCE] = CarMods.stanceCode(values)
	end
	if out[STANCE] == CarMods.STOCK then
		out[STANCE] = nil
	end
	return out
end

-- Whether a word puts anything on this car. (One saved with only what is held
-- out of the game now does not.)
function CarMods.any(carId: string, word: any): boolean
	return next(CarMods.decode(carId, word)) ~= nil
end

-- A word as this car's kit would write it (junk dropped), or nil.
function CarMods.clean(carId: string, word: any): string?
	return CarMods.encode(carId, CarMods.decode(carId, word))
end

-- A piece that wears a picture (the dust, the film, the dealer's stickers) needs
-- that picture among ReplicatedStorage.CarLooks (default.project.json; ours are
-- drawn by tools/carbody/dustfilm.py).
function CarMods.lookOf(piece: Piece): string?
	return piece.look
end

local function pictured(piece: Piece): boolean
	local look = CarMods.lookOf(piece)
	if not look then
		return true
	end
	local looks = ReplicatedStorage:FindFirstChild("CarLooks")
	return looks ~= nil and looks:FindFirstChild(look) ~= nil
end

-- Whether an option can be shown: a picture it wears may not be in the game.
function CarMods.offered(carId: string, slotId: string, option: string): boolean
	local kit = CarMods.kitOf(carId)
	if not kit or held(slotId) or not has(kit, slotId, option) then
		return false
	end
	for _, piece in kit.pieces do
		if piece.slot == slotId and piece.option == option and not pictured(piece) then
			return false
		end
	end
	return true
end

-- Whether a kit's slot stands back for the garage's own item (an exhaust tip,
-- a tint), which is on this look: that item's slot.
local function stoodBack(kit: Kit, slot: string, look: { [string]: any }): string?
	local item = if kit.standsBack then kit.standsBack[slot] else nil
	local id = if item then look[item] else nil
	return if id ~= nil and not CosmeticsConfig.isStock(id) then item else nil
end

------------------------------------------------------------------------
-- The garage's MODS page (StreetKits/Menu): sections of things on or off.
------------------------------------------------------------------------

function CarMods.sections(carId: string): { Section }
	local k = of(carId)
	return if k then k.menu.sections else {}
end

function CarMods.section(carId: string, id: string): Section?
	for _, s in CarMods.sections(carId) do
		if s.id == id then
			return s
		end
	end
	return nil
end

-- Whether another part stops a slot's options going on, and what to say.
function CarMods.stopped(carId: string, slot: string, choices: Choices): string?
	local k = of(carId)
	for _, by in (if k then k.menu.blocked[slot] or {} else {}) :: { Menu.Blocked } do
		if table.find(by.options, choices[by.slot] or CarMods.STOCK) then
			return by.says
		end
	end
	return nil
end

-- What a tap makes of an item's slot now; nil, and why: it cannot be turned.
function CarMods.flipped(carId: string, item: Item, choices: Choices): (string?, string?)
	local why = CarMods.stopped(carId, item.slot, choices)
	if why then
		return nil, why
	end
	local to = item.flip[choices[item.slot] or CarMods.STOCK]
	return to, if to then nil else item.says
end

function CarMods.reads(item: Item, choices: Choices): boolean
	return table.find(item.on, choices[item.slot] or CarMods.STOCK) ~= nil
end

-- The car's own panels as buttons, and what a tap on one makes of its slot;
-- nil: it only finds its items.
function CarMods.panels(carId: string): { Panel }
	local k = of(carId)
	return if k then k.menu.panels else {}
end

function CarMods.struck(panel: Panel, choices: Choices): string?
	local tap, slot = panel.tap, panel.slot
	if not tap or not slot then
		return nil
	end
	local now = choices[slot] or CarMods.STOCK
	local pair = panel.pair
	if pair then
		if now == pair.both then
			return pair.other
		elseif now == pair.other then
			return pair.both
		end
	end
	return if now == tap then CarMods.STOCK else tap
end

-- The section and the item a panel of the car stands for, `first` before the
-- others.
function CarMods.behind(carId: string, first: Section, panel: string): (Section?, Item?)
	local order = { first }
	for _, s in CarMods.sections(carId) do
		if s ~= first then
			table.insert(order, s)
		end
	end
	for _, s in order do
		if table.find(s.panels, panel) then
			return s, nil
		end
		for _, group in s.groups do
			for _, item in group.items do
				if table.find(item.panels, panel) then
					return s, item
				end
			end
		end
	end
	return nil, nil
end

-- What a look shows of the kit: its choices, less what stands back for the
-- garage's own item.
function CarMods.shown(carId: string, look: { [string]: any }): Choices
	local kit = CarMods.kitOf(carId)
	local choices = CarMods.decode(carId, look.mods)
	if kit then
		for slot in (kit.standsBack or {}) :: { [string]: string } do
			if stoodBack(kit, slot, look) then
				choices[slot] = nil
			end
		end
	end
	return choices
end

-- Whether an item is not as the car came. (One it came with, `fitted`, is a
-- change when it is off.)
function CarMods.changed(item: Item, choices: Choices): boolean
	return CarMods.reads(item, choices) ~= (item.fitted == true)
end

-- How many of a section's items are changed, or of the whole page's (`section` nil);
-- a stance is one.
function CarMods.count(carId: string, look: { [string]: any }, section: Section?): number
	local choices = CarMods.shown(carId, look)
	local n = 0
	local counted: { Section } = if section then { section } else CarMods.sections(carId)
	for _, s in counted do
		if s.slider and choices[STANCE] then
			n += 1
		end
		for _, group in s.groups do
			for _, item in group.items do
				if CarMods.changed(item, choices) then
					n += 1
				end
			end
		end
	end
	return n
end

-- A part on by itself, with what it needs.
local function alone(slot: string, option: string): Choices
	local out: Choices = {}
	if option ~= CarMods.STOCK then
		out[slot] = option
		local need = Menu.needs[slot]
		if need then
			out[need[1]] = need[2]
		end
	end
	return out
end

-- The word with a slot set ("stock": back as it came). With it, the garage's
-- own slot whose item it takes the place of, if any.
function CarMods.set(carId: string, look: { [string]: any }, slot: string, option: string): (string?, string?)
	local kit = CarMods.kitOf(carId)
	if not kit then
		return look.mods, nil
	end
	local choices = CarMods.decode(carId, look.mods)
	choices[slot] = nil
	for with, value in alone(slot, option) do
		choices[with] = value
	end
	for other, need in Menu.needs do
		if choices[need[1]] ~= need[2] then
			choices[other] = nil
		end
	end
	return CarMods.encode(carId, choices), if option ~= CarMods.STOCK then stoodBack(kit, slot, look) else nil
end

-- The word with every item of a section as it came. (Item by item: a deleted
-- bumper and a cut one are one slot in two sections.)
function CarMods.cleared(carId: string, look: { [string]: any }, section: Section): string?
	local with = table.clone(look)
	if section.slider then
		with.mods = CarMods.set(carId, with, STANCE, CarMods.STOCK)
	end
	for _, group in section.groups do
		for _, item in group.items do
			local choices = CarMods.decode(carId, with.mods)
			if CarMods.changed(item, choices) then
				with.mods = CarMods.set(carId, with, item.slot, item.flip[choices[item.slot]])
			end
		end
	end
	return with.mods
end

-- A car's mods thrown together (Menu.random): never the ones it has on (`now`)
-- and never none. One the page would not let a player put on beside the others
-- is not among them.
local TRIES = 12
local function thrown(carId: string, rng: Random): string?
	local how = Menu.random
	local left: { Item } = {}
	for _, s in CarMods.sections(carId) do
		for _, group in s.groups do
			table.move(group.items, 1, #group.items, #left + 1, left)
		end
	end
	local look: { [string]: any } = {}
	for _ = 1, rng:NextInteger(how.items[1], how.items[2]) do
		local sum = 0
		for _, item in left do
			sum += how.odds[item.id] or 1
		end
		local at = rng:NextNumber(0, sum)
		for i, item in left do
			at -= how.odds[item.id] or 1
			if at <= 0 or i == #left then
				table.remove(left, i)
				local choices = CarMods.decode(carId, look.mods)
				local to = CarMods.flipped(carId, item, choices)
				if to and not CarMods.changed(item, choices) then
					look.mods = CarMods.set(carId, look, item.slot, to)
				end
				break
			end
		end
	end
	-- (A film, and then the bonnet under it off.)
	for slot in CarMods.decode(carId, look.mods) do
		if CarMods.stopped(carId, slot, CarMods.decode(carId, look.mods)) then
			look.mods = CarMods.set(carId, look, slot, CarMods.STOCK)
		end
	end
	if rng:NextNumber() < how.stance then
		local front = rng:NextNumber(how.low, how.high)
		local camber, width = rng:NextNumber(0, how.camber), rng:NextNumber(0, how.width)
		look.mods = CarMods.set(carId, look, STANCE, CarMods.stanceCode({
			front = front,
			rear = math.clamp(front + rng:NextNumber(-how.rake, how.rake), how.low, how.high),
			camberFront = camber,
			camberRear = camber,
			widthFront = width,
			widthRear = width,
		}))
	end
	return look.mods
end

function CarMods.random(carId: string, now: string?, rng: Random): string?
	local was = CarMods.clean(carId, now)
	for _ = 1, TRIES do
		local word = thrown(carId, rng)
		if word and word ~= was then
			return word
		end
	end
	return was
end

------------------------------------------------------------------------
-- What is drawn.
------------------------------------------------------------------------

-- What a car with these choices is made of.
export type Built = {
	pieces: { string }, -- kit pieces on the body
	wheel: { string }?, -- kit pieces of one wheel, in place of the car's own
	hide: { [string]: boolean }, -- the car's own pieces taken off
	paints: { [string]: Paint }, -- the car's own pieces and the kit's, recoloured
	dusty: { [string]: number }, -- those the dust colours (Ours.dust; Ours.ALL the rest), and how much
	platesOff: string?, -- "all", or the one that is off (CarPlates' part names)
	stance: Stance,
	sidePipe: boolean, -- the exhaust leaves under the door
}
-- How the body and the wheels are drawn at each end: the body up (metres, the
-- kit's level in it), the wheels' tops in (degrees) and out (metres).
export type End = { upM: number, tiltDeg: number, outM: number }
export type Stance = { front: End, rear: End }

local function drawn(kit: Kit, values: Values): Stance
	local level = kit.stance.bodyLevelM
	return {
		front = { upM = level.front + values.front / 1000, tiltDeg = values.camberFront, outM = values.widthFront / 1000 },
		rear = { upM = level.rear + values.rear / 1000, tiltDeg = values.camberRear, outM = values.widthRear / 1000 },
	}
end

CarMods.stanceOf = drawn

-- A car with no mods: its body at the kit's level, or its gaps over the front
-- and rear wheels are uneven (up to 38 mm, the Kamri SE and the Karolla).
function CarMods.level(kit: Kit): Stance
	return drawn(kit, CarMods.stanceValues(nil) :: Values)
end

-- The sliders kept to where the tyres clear the panels at full lock: the body
-- no lower than that (KitRules.clampHeights). Wheels that would need it more
-- than LIFT up stop further in, unless the player has it up there: the kit has
-- no height at all for the Kamri SE's front wheels past 20 mm out or the
-- Altema's past 50 mm, and a car that jumps up as it is widened looks broken.
local LIFT = 25
-- (The kits' rules still ask for the tyres' size: the car's own, always.)
local function ruled(values: Values): any
	local out = table.clone(values)
	out.tyreSize = 100
	return out
end
local function settle(kit: Kit, choices: Choices, values: Values, wheels: string)
	local misc = choices.misc_front ~= nil or choices.misc_rear ~= nil or choices.misc_sides ~= nil
	local top = sliders[1].max
	for _, e in { { "front", "widthFront" }, { "rear", "widthRear" } } do
		local room = math.max(values[e[1]], LIFT)
		while values[e[2]] > 0 and KitRules.minHeight(kit, ruled(values), e[1] :: any, wheels, misc) > room do
			values[e[2]] = math.max(values[e[2]] - STEPS[e[2]], 0)
		end
	end
	local front, rear = KitRules.clampHeights(kit, ruled(values), wheels, misc)
	values.front, values.rear = math.min(front, top), math.min(rear, top)
end

-- The sliders as the car stands (settle).
function CarMods.stanceNow(carId: string, choices: Choices): Values
	local kit = CarMods.kitOf(carId)
	local values = CarMods.stanceValues(choices[STANCE]) or CarMods.stanceValues(nil) :: Values
	if kit then
		settle(kit, choices, values, choices.wheels or CarMods.STOCK)
	end
	return values
end

-- What hides `name` with these choices: a panel that is off or cut takes what
-- sat on it along, and so does a special part.
local function covered(kit: Kit, picks: Choices, name: string): boolean
	local function matches(patterns: { string }): boolean
		for _, p in patterns do
			local stem = string.match(p, "^(.*)%*$")
			if p == name or (stem and string.sub(name, 1, #stem) == stem) then
				return true
			end
		end
		return false
	end
	for _, c in kit.clashes do
		if picks[c.slot] == c.option and matches(c.hide) then
			return true
		end
	end
	for slot, set in kit.misc do
		if picks[slot] == "on" and matches(set.hides) then
			return true
		end
	end
	return false
end

-- `look`: the garage's own items on the car (a slot stands back for one,
-- kit.standsBack). `have`: whether a piece's mesh is here; an option missing
-- one is left stock, so a panel never comes off with nothing in its place.
-- Nil on a car with no mods on.
function CarMods.resolve(carId: string, word: any, look: { [string]: any }, have: (piece: string) -> boolean): Built?
	local kit = CarMods.kitOf(carId)
	if not kit or next(CarMods.decode(carId, word)) == nil then
		return nil
	end
	local with = table.clone(look)
	with.mods = word
	local choices = CarMods.shown(carId, with)
	local function ready(name: string): boolean
		return have(name) and pictured(kit.pieces[name])
	end
	-- (`split`: the car's panels cut in parts, so one can come off alone.)
	local split = true
	local r: KitRules.Result
	repeat
		local again = false
		r = KitRules.resolve(kit, choices, split)
		for _, name in r.show do
			if not ready(name) then
				local slot = kit.pieces[name].slot
				if choices[slot] then
					choices[slot] = nil
					again = true
				elseif slot == "split" and split then
					split = false
					again = true
				end
			end
		end
	until not again
	local pieces: { string } = {}
	for _, name in r.show do
		if ready(name) then
			table.insert(pieces, name)
		end
	end
	local wheel = r.wheels
	for _, name in (r.wheels or {}) :: { string } do
		if not have(name) then
			wheel = nil
			break
		end
	end

	-- A plate leaves with what holds it, or with both holders empty.
	local noFront, noRear = covered(kit, r.picks, "Holder_Front"), covered(kit, r.picks, "Holder_Rear")
	local platesOff = if r.picks.plates == "empty holders" or (noFront and noRear) then "all" elseif noFront then "PlateFront" elseif noRear then "PlateRear" else nil

	local values = CarMods.stanceValues(choices[STANCE]) or CarMods.stanceValues(nil) :: Values
	settle(kit, choices, values, if wheel then r.picks.wheels else CarMods.STOCK)
	return {
		pieces = pieces,
		wheel = wheel,
		hide = r.hide,
		paints = r.recolour,
		dusty = Ours.dust(carId, kit, r.picks),
		platesOff = platesOff,
		stance = drawn(kit, values),
		sidePipe = choices.exhaust == "open side pipe",
	}
end

-- A piece another player's car goes without: its underside, seen by nobody at
-- a car's distance and the heaviest group of a kit (a stripped car is up to
-- 240,000 triangles; street-kits/README.md: "drop the underbody group first").
function CarMods.near(carId: string, piece: string): boolean
	local kit = CarMods.kitOf(carId)
	local p = if kit then kit.pieces[piece] else nil
	return p ~= nil and p.slot == "inner" and p.option == "underbody"
end

-- Every mesh those choices need, for fetching ahead (all of a wheel's and of
-- what shows under a panel too). `far`: another player's car.
function CarMods.needed(carId: string, word: any, look: { [string]: any }, far: boolean?): { number }
	local out: { number } = {}
	local built = CarMods.resolve(carId, word, look, function(piece)
		return not (far and CarMods.near(carId, piece))
	end)
	if built then
		for _, list in { built.pieces, built.wheel or {} } do
			for _, name in list do
				local id = CarMods.meshId(carId, name)
				if id and not table.find(out, id) then
					table.insert(out, id)
				end
			end
		end
	end
	return out
end

return CarMods
