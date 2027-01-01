--!strict
-- CarShadows: only pieces a car has, and never one whose shadow is the car's
-- own outline (a painted panel, a wheel).
local CarCatalog = require(script.Parent.Parent.CarCatalog)
local CarShadows = require(script.Parent.Parent.CarShadows)
local ConfigLoader = require(script.Parent.Parent.ConfigLoader)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	for key, names in CarShadows.idle do
		local id: string = key :: any
		t.ok(CarCatalog.cars[id] ~= nil, `{id} is a car in the catalogue`)
		local entry = ConfigLoader.entry(id)
		local painted: { [string]: boolean } = {}
		for _, piece in entry.body.pieces do
			painted[piece.name] = piece.paint == true
		end
		local seen: { [string]: boolean } = {}
		for _, name in names do
			t.ok(painted[name] ~= nil, `{id}'s {name} is a piece of its body`)
			t.ok(painted[name] ~= true, `{id}'s {name} is not painted`)
			t.ok(not seen[name], `{id}'s {name} is listed once`)
			seen[name] = true
			t.ok(CarShadows.isIdle(id, name), `{id}'s {name} is idle`)
		end
	end
	t.ok(not CarShadows.isIdle("kamri07", "P111"), "the Kamri's shell still casts")
	t.ok(not CarShadows.isIdle(nil, "P110"), "no car, no idle piece")
	-- And the body is made so.
	for _, name in { "P110", "P111" } do
		local casts = name == "P111"
		local part = Instance.new("Part")
		CarShadows.apply(part, "kamri07", name)
		t.ok(part.CastShadow == casts, `{name} casts: {part.CastShadow}`)
		t.ok((part:GetAttribute(CarShadows.IDLE) == true) ~= casts, `{name}'s mark`)
		part:Destroy()
	end
end
