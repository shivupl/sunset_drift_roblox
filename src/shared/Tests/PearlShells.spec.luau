--!strict
-- PearlShells: every store car's pearl paints work around its curves (the
-- owner, 2026-12-19: "apply purple and ember to all other cas as well"). The
-- old Kamri (id kamri) has no painted pieces and keeps the whole-body shift.
local PearlShells = require(script.Parent.Parent.PearlShells)
local CarCatalog = require(script.Parent.Parent.CarCatalog)
local Tests = require(script.Parent)
type T = Tests.T

return function(t: T)
	local meshes = script.Parent.Parent:FindFirstChild("CarMeshes")
	t.ok(meshes ~= nil, "Shared.CarMeshes is there")
	for id in CarCatalog.cars do
		if id == "kamri" then
			continue
		end
		local s = PearlShells[id]
		t.ok(s ~= nil, `{id} has a pearl shell`)
		if s then
			t.ok(meshes ~= nil and meshes:FindFirstChild(s.mesh) ~= nil, `{id}'s shell mesh {s.mesh} is in CarMeshes`)
			t.ok(s.anchor ~= "" and s.anchorSize.X > 0 and s.anchorSize.Y > 0 and s.anchorSize.Z > 0, `{id}'s anchor has a size`)
		end
	end
	for id in PearlShells do
		t.ok(CarCatalog.cars[id] ~= nil, `{id} is a car in the catalogue`)
	end
end
