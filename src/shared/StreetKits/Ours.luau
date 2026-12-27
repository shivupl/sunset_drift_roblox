--!strict
-- What the game changes in the kits as they were delivered (StreetKits/Cars,
-- which a new delivery is copied over): put on a kit once, as CarMods reads it.
--
-- The Kamri's file made the car another one with the first mod, whatever it
-- was: the lip, the side skirts and the rear valance went (P60 to P63), a panel
-- closed the sunroof, the badge and the lamps changed. The owner, 2026-12-27:
-- "why do the skirt things that wrap around the bottom of the car disappear when
-- i make any mod adjustment? make that skirt a mod feature under parts". So a
-- mod changes itself alone, and the skirts are a slot.
local Ours = {}

-- A car whose skirts are pieces of their own. `front` and `rear` hang on the
-- bumpers and go with them, off or cut.
type Skirts = { front: { string }, rear: { string }, sides: { string } }
local SKIRTS: { [string]: Skirts } = {
	kamri07 = { front = { "P63" }, rear = { "P60", "P61" }, sides = { "P62" } },
}
Ours.SKIRTS = "skirts"

-- The dust's pieces were cut to the panels as the factory made them: on these
-- there is none, so with the dust on they are coloured toward it instead
-- (client CarKit), by this much. The skirts are in the heaviest of it.
-- `all` is every other painted piece: a thin coat, so the seams between the
-- dust's pieces and the middle of a bumper, where there is none, are not clean.
-- It is thicker on dark paint (`dark`), where a clean fleck shows far more: at
-- 0.26 the blue Karolla kept a clean nose and blue flecks along its trim, and at
-- 0.42 the white Kamri would be a tan car (2026-12-27).
Ours.dusty = { skirts = 0.6, cut = 0.4, dented = 0.4, all = 0.26, dark = 0.42 }
Ours.ALL = "all"

local function without(list: { string }?, gone: { string }): { string }
	local out: { string } = {}
	for _, name in (list or {}) :: { string } do
		if not table.find(gone, name) then
			table.insert(out, name)
		end
	end
	return out
end

local function joined(...: { string }): { string }
	local out: { string } = {}
	for _, list in { ... } do
		table.move(list, 1, #list, #out + 1, out)
	end
	return out
end

-- The dust is see-through by degrees. A part at Transparency 0 has that drawn as
-- a pattern of dots (it showed on the glass); from 0.02 on the engine blends it.
Ours.dustTransparency = 0.02
-- The film was a flat white (238, 240, 240): on a white car, nothing. It wears a
-- picture of its folds now (tools/carbody/dustfilm.py).
Ours.film = "SK_Film"

function Ours.put(carId: string, kit: any)
	for _, piece in kit.pieces do
		if piece.slot == "dust" then
			piece.transparency = Ours.dustTransparency
		elseif piece.slot == "film_bonnet" or piece.slot == "film_roof" or piece.slot == "film_boot" then
			piece.look = Ours.film
		end
	end
	local skirts = SKIRTS[carId]
	if skirts then
		local whole = joined(skirts.front, skirts.sides, skirts.rear)
		kit.openHides = without(kit.openHides, whole)
		kit.extraSlots = kit.extraSlots or {}
		table.insert(kit.extraSlots, { id = Ours.SKIRTS, name = "Skirts", options = { "stock", "off" } })
		kit.hides[Ours.SKIRTS] = { off = whole }
		for slot, hung in { front_bumper = skirts.front, rear_bumper = skirts.rear } do
			local hides = kit.hides[slot] :: { [string]: { string } }
			for option, names in hides do
				hides[option] = joined(names, hung :: { string })
			end
		end
		-- And are bare plastic with them.
		for _, pieces in kit.recolours.bumper_finish do
			local _, bare = next(pieces)
			for _, name in joined(skirts.front, skirts.rear) do
				pieces[name] = bare
			end
		end
	end
	if carId == "kamri07" then
		kit.baseHides, kit.baseRecolours = nil, nil
		for name, piece in kit.pieces do
			if piece.slot ~= "base" then
				continue
			elseif name == "Emblem_Front" then
				-- (The badge that sits on the mesh; the grille keeps its own.)
				piece.slot, piece.option = "grille", "black mesh"
			elseif name == "RoofCover" then
				kit.pieces[name] = nil
			else
				-- The lamps' insides: to be seen with a panel open.
				piece.slot, piece.option = "inner", "front"
			end
		end
	end
end

-- The thin coat over a paint: `all` on white, `dark` on black.
function Ours.coat(paint: Color3): number
	local light = 0.299 * paint.R + 0.587 * paint.G + 0.114 * paint.B
	return Ours.dusty.dark + (Ours.dusty.all - Ours.dusty.dark) * light
end

-- The pieces that show the dust as a colour, and how much of it (ALL: the rest).
function Ours.dust(carId: string, kit: any, picks: { [string]: string }): { [string]: number }
	local out: { [string]: number } = {}
	if picks.dust ~= "on" then
		return out
	end
	out[Ours.ALL] = Ours.dusty.all
	local skirts = SKIRTS[carId]
	if skirts then
		for _, name in joined(skirts.front, skirts.sides, skirts.rear) do
			out[name] = Ours.dusty.skirts
		end
	end
	for name, piece in kit.pieces do
		if piece.paint and piece.store then
			if piece.option == "both corners cut" and picks[piece.slot] == piece.option then
				out[name] = Ours.dusty.cut
			elseif piece.option == "hammered" and picks.bonnet == "hammered" then
				out[name] = Ours.dusty.dented
			end
		end
	end
	return out
end

return Ours
