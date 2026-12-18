--!strict
-- The cars whose Pearl finish works around their curves (the owner,
-- 2026-12-18, with photos of colour-shift cars: "it shoudl work around the
-- curves of the car"). Roblox shades one colour per part, so such a car has
-- a shell of our own: its painted pieces as one generated mesh
-- (tools/carbody/pearlshell.py, src/shared/CarMeshes/<mesh>), which client
-- PearlShell lays over the body and colours point by point. A car with no
-- entry keeps the whole-body colour shift (client PearlPaint).
--
--   mesh        the module under Shared.CarMeshes
--   anchor      the painted piece the shell's space is (the first piece in
--               assets/cars/<car>/pearl_pieces.json)
--   anchorSize  that piece's Size on the car the pieces were read from: the
--               shell is scaled by the piece's size on the car it goes on
--
-- To add a car: spawn it with Pearl on, list its tagged pieces as
-- pearl_pieces.json has them, run the tool, add the entry.
export type Shell = { mesh: string, anchor: string, anchorSize: Vector3 }

local PearlShells: { [string]: Shell } = {
	kamri07 = { mesh = "Kamri07Pearl", anchor = "P102", anchorSize = Vector3.new(1.30543, 4.74686, 5.02886) },
}

return PearlShells
