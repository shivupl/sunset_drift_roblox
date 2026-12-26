--!strict
-- A car's body mods: the parts that come off, get cut or are swapped on a car
-- with a kit (the Kamri '07, CarKits/Kamri07Kit). The owner, 2026-12-26:
-- customizing should be "bumper removals and more cultural stuff" over
-- colours; then "port the Kamri kit into the game".
--
-- Rules only, shared by the server (what may be saved), the garage (what is
-- offered) and client CarKit (what is drawn). A car's choices are {slot =
-- option}; they travel in its look (CarLook) as one short word, a letter for
-- the slot and a digit for the option ("A1B2"). THE ORDER OF kit.slots AND OF
-- THEIR OPTIONS IS THEREFORE SAVED DATA: add new ones at the end only.
--
-- A car with no mods is untouched: the kit's own base pieces (the plain GL
-- look, the underbody) are on only while something else is.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CarKits = script.Parent.CarKits
local Kamri07Kit = require(CarKits.Kamri07Kit)
local Kamri07Ids = require(CarKits.Kamri07Ids)
local Kamri07Menu = require(CarKits.Kamri07Menu)
local CosmeticsConfig = require(script.Parent.CosmeticsConfig)

local CarMods = {}

export type Kit = typeof(Kamri07Kit)
export type Piece = Kamri07Kit.Piece
export type Paint = Kamri07Kit.Paint
export type Stance = Kamri07Kit.Stance
export type Choices = { [string]: string }
export type Menu = typeof(Kamri07Menu)

CarMods.STOCK = "stock"
-- The word in a look: longer than any kit can need, and short enough for the
-- server's limit on an argument (CosmeticsService MAX_ARG_LENGTH).
CarMods.MAX_LENGTH = 64

local kits: { [string]: { kit: Kit, ids: { [string]: number }, menu: Menu } } = {
	kamri07 = { kit = Kamri07Kit, ids = Kamri07Ids, menu = Kamri07Menu },
}

function CarMods.kitOf(carId: string): Kit?
	local k = kits[carId]
	return if k then k.kit else nil
end

function CarMods.meshId(carId: string, piece: string): number?
	local k = kits[carId]
	return if k then k.ids[piece] else nil
end

-- Whether a string could be a car's mods (any car's).
function CarMods.isWord(s: any): boolean
	return type(s) == "string" and #s > 0 and #s <= CarMods.MAX_LENGTH and string.gsub(s, "%a%d", "") == ""
end

local LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

-- The choices as their word; nil when everything is stock.
function CarMods.encode(carId: string, choices: Choices): string?
	local kit = CarMods.kitOf(carId)
	if not kit then
		return nil
	end
	local out = {}
	for i, slot in kit.slots do
		local n = table.find(slot.options, choices[slot.id] or CarMods.STOCK)
		if n and n > 1 then
			table.insert(out, string.sub(LETTERS, i, i) .. tostring(n - 1))
		end
	end
	return if #out > 0 then table.concat(out) else nil
end

-- The word's choices; whatever this car's kit does not have is dropped.
function CarMods.decode(carId: string, word: any): Choices
	local out: Choices = {}
	local kit = CarMods.kitOf(carId)
	if not kit or not CarMods.isWord(word) then
		return out
	end
	for letter, digit in string.gmatch(word, "(%a)(%d)") do
		local slot = kit.slots[string.find(LETTERS, letter, 1, true) :: number]
		local n = tonumber(digit) :: number
		local option = if slot and n > 0 then slot.options[n + 1] else nil
		if slot and option then
			out[slot.id] = option
		end
	end
	return out
end

-- A word as this car's kit would write it (junk dropped), or nil.
function CarMods.clean(carId: string, word: any): string?
	return CarMods.encode(carId, CarMods.decode(carId, word))
end

-- A piece that wears a picture (the dust, the dealer's stickers) needs that
-- picture among ReplicatedStorage.CarLooks (default.project.json).
local function pictured(piece: Piece): boolean
	if not piece.look then
		return true
	end
	local looks = ReplicatedStorage:FindFirstChild("CarLooks")
	return looks ~= nil and looks:FindFirstChild(piece.look) ~= nil
end

-- Whether an option can be shown: a picture it wears may not be in the game.
function CarMods.offered(carId: string, slotId: string, option: string): boolean
	local kit = CarMods.kitOf(carId)
	if not kit then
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
-- a tint), which is on this look.
local function stoodBack(kit: Kit, slot: string, look: { [string]: any }): boolean
	local item = kit.standsBack[slot]
	local id = if item then look[item] else nil
	return id ~= nil and not CosmeticsConfig.isStock(id)
end

------------------------------------------------------------------------
-- The garage's MODS page: every option a card, "slot/option", and the
-- ready-made builds "build/1".. ("build/0": the car as it came).
------------------------------------------------------------------------

export type Card = { key: string, name: string, shot: string, slot: string?, option: string?, build: { [string]: string }? }

-- A build without what this game cannot show yet (CarMods.offered).
local function buildOf(carId: string, build: { [string]: string }): Choices
	local out: Choices = {}
	for slot, option in build do
		if CarMods.offered(carId, slot, option) then
			out[slot] = option
		end
	end
	return out
end

function CarMods.cards(carId: string, view: string): { Card }
	local out: { Card } = {}
	local k = kits[carId]
	if not k then
		return out
	end
	if view == "builds" then
		table.insert(out, { key = "build/0", name = "Stock", shot = "full", build = {} })
		for i, b in k.kit.builds do
			table.insert(out, { key = `build/{i}`, name = k.menu.builds[i] or b.name, shot = "full", build = buildOf(carId, b.kit) })
		end
		return out
	end
	for _, slot in k.menu.slots do
		if slot.view ~= view then
			continue
		end
		for _, option in slot.options do
			if CarMods.offered(carId, slot.id, option.id) then
				table.insert(out, { key = `{slot.id}/{option.id}`, name = option.name, shot = slot.shot, slot = slot.id, option = option.id })
			end
		end
	end
	return out
end

-- Whether a look has a card's thing on.
function CarMods.isOn(carId: string, look: { [string]: any }, card: Card): boolean
	if card.build then
		return CarMods.encode(carId, card.build) == look.mods
	end
	local kit = CarMods.kitOf(carId)
	local slot = card.slot
	return kit ~= nil and slot ~= nil and CarMods.decode(carId, look.mods)[slot] == card.option and not stoodBack(kit, slot, look)
end

-- The word after a card is tapped: its thing on, or off again if it was on.
-- With it, the garage's own slot whose item it takes the place of, if any.
function CarMods.tapped(carId: string, look: { [string]: any }, card: Card): (string?, string?)
	local on = CarMods.isOn(carId, look, card)
	if card.build then
		return if on then nil else CarMods.encode(carId, card.build), nil
	end
	local kit = CarMods.kitOf(carId)
	local slot, option = card.slot, card.option
	if not kit or not slot or not option then
		return look.mods, nil
	end
	local choices = CarMods.decode(carId, look.mods)
	if on then
		choices[slot] = nil
	else
		choices[slot] = option
		-- (The strut bar shows with the bonnet off.)
		local need = kit.needs[slot]
		if need then
			choices[need[1]] = need[2]
		end
	end
	for other, need in kit.needs do
		if choices[need[1]] ~= need[2] then
			choices[other] = nil
		end
	end
	return CarMods.encode(carId, choices), if not on and stoodBack(kit, slot, look) then kit.standsBack[slot] else nil
end

-- What a car with these choices is made of.
export type Built = {
	pieces: { string }, -- kit pieces on the body
	wheel: { string }?, -- kit pieces of one wheel, in place of the car's own
	hide: { [string]: boolean }, -- the car's own pieces taken off
	paints: { [string]: Paint }, -- the car's own pieces and the kit's, recoloured
	platesOff: string?, -- "all", or the one that is off (CarPlates' part names)
	stance: Stance?,
	sidePipe: boolean, -- the exhaust leaves under the door
}

local function isOn(choices: Choices, slot: string, option: string): boolean
	local now = choices[slot]
	if now == nil then
		return false
	end
	return option == "*" or now == option or (now == "both off" and (option == "left off" or option == "right off"))
end

local function matches(name: string, patterns: { string }): boolean
	for _, p in patterns do
		if string.find(name, "^" .. string.gsub(p, "%*", ".*") .. "$") then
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
	local choices = CarMods.decode(carId, word)
	if not kit or next(choices) == nil then
		return nil
	end
	for slot in kit.standsBack do
		if stoodBack(kit, slot, look) then
			choices[slot] = nil
		end
	end
	for slot, need in kit.needs do
		if choices[need[1]] ~= need[2] then
			choices[slot] = nil
		end
	end
	for name, piece in kit.pieces do
		if piece.slot ~= "wheels" and isOn(choices, piece.slot, piece.option) and not (have(name) and pictured(piece)) then
			choices[piece.slot] = nil
		end
	end
	local wheel = if choices.wheels then kit.wheelSets[choices.wheels] else nil
	for _, name in (wheel or {}) :: { string } do
		if not have(name) then
			wheel = nil
			break
		end
	end

	local clash: { string } = {}
	for _, c in kit.clashes do
		if choices[c.slot] == c.option then
			for _, p in c.hide do
				table.insert(clash, p)
			end
		end
	end
	local function under(name: string, piece: Piece): boolean
		-- ("fenders" is two groups, by the piece's side.)
		local group = piece.option .. (if piece.option == "fenders" then string.sub(name, -2) else "")
		for _, pair in (kit.under[group] or {}) :: { { string } } do
			if isOn(choices, pair[1], pair[2]) then
				return true
			end
		end
		return false
	end
	local on: { [string]: boolean } = {}
	local pieces: { string } = {}
	for name, piece in kit.pieces do
		local shown = if piece.slot == "base"
			then true
			elseif piece.slot == "inner" then under(name, piece)
			elseif piece.slot == "wheels" then false
			else isOn(choices, piece.slot, piece.option)
		if shown and have(name) and not matches(name, clash) then
			on[name] = true
			table.insert(pieces, name)
		end
	end
	table.sort(pieces)

	local hide: { [string]: boolean } = {}
	for slot, options in kit.hides do
		for option, names in options do
			if isOn(choices, slot, option) then
				for _, name in names do
					hide[name] = true
				end
			end
		end
	end
	for _, b in kit.baseHides do
		if have(b.with) then
			for _, name in b.hide do
				hide[name] = true
			end
		end
	end

	local paints: { [string]: Paint } = {}
	if on[kit.baseRecolours.with] then
		for name, paint in kit.baseRecolours.pieces do
			paints[name] = paint
		end
	end
	for slot, options in kit.recolours do
		local these = if choices[slot] then options[choices[slot]] else nil
		if not these then
			continue
		end
		local one: Paint? = nil
		for name, paint in these do
			paints[name] = paint
			one = paint
		end
		-- A finish goes on the kit's own painted panels of that slot too.
		for _, panel in (kit.finishOn[slot] or {}) :: { string } do
			for _, name in pieces do
				local piece = kit.pieces[name]
				if one and piece.slot == panel and piece.paint then
					paints[name] = one
				end
			end
		end
	end

	local platesOff: string? = nil
	for _, p in kit.platesOff do
		if choices[p.slot] == p.option and platesOff ~= "all" then
			platesOff = p.off
		end
	end
	return {
		pieces = pieces,
		wheel = wheel,
		hide = hide,
		paints = paints,
		platesOff = platesOff,
		stance = if choices.stance then kit.stances[choices.stance] else nil,
		sidePipe = choices.exhaust == "open side pipe",
	}
end

-- Every mesh those choices need, for fetching ahead (all of a wheel's and of
-- what shows under a panel too).
function CarMods.needed(carId: string, word: any, look: { [string]: any }): { number }
	local out: { number } = {}
	local built = CarMods.resolve(carId, word, look, function()
		return true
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
