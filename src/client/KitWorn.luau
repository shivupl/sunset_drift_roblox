--!strict
-- Which kit car wears a car of ours on this client (client KitCar dresses it).
-- While it does, our own car waits under the road, so what happens "on the
-- car" (exhaust pops, flames) belongs on the kit car's copy of it.
export type Worn = { car: Model, seat: BasePart, shell: Instance }

local KitWorn = {}

local worn: { [Model]: Worn } = {}

function KitWorn.set(ours: Model, w: Worn)
	worn[ours] = w
	w.car.Destroying:Once(function()
		if worn[ours] == w then
			worn[ours] = nil
		end
	end)
end

function KitWorn.of(ours: Model): Worn?
	local w = worn[ours]
	return if w and w.seat.Parent and w.shell.Parent then w else nil
end

return KitWorn
