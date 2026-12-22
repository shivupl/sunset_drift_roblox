--!strict
-- The cars whose pearl paints work around their curves (the owner,
-- 2026-12-18, with photos of colour-shift cars: "it shoudl work around the
-- curves of the car"). Roblox shades one colour per part, so such a car has
-- a shell of our own: its painted pieces as one generated mesh
-- (tools/carbody/pearlshell.py, src/shared/CarMeshes/<mesh>), which client
-- PearlShell lays over the body and colours point by point. A car with no
-- entry keeps the whole-body colour shift (client PearlPaint). Every
-- store car but the old Kamri (id kamri, no painted pieces) has one since
-- 2026-12-19 (the owner: "apply purple and ember to all other cas as well").
--
--   mesh        the module under Shared.CarMeshes
--   anchor      the painted piece the shell's space is (the first piece in
--               assets/cars/<car>/pearl_pieces.json)
--   anchorSize  that piece's Size on the car the pieces were read from: the
--               shell is scaled by the piece's size on the car it goes on
--
--   extra       the mesh's triangles (from 0) that are the piece that comes
--               off (CarCosmeticMounts `extra`), left out while it is off.
--               The tool prints them for a piece marked "own" in
--               pearl_pieces.json. (The Karolla's: the pieces keep their
--               order in a mesh that was not simplified, so the triangles of
--               the pieces before it, and its own.)
--
-- To add a car: spawn it in a pearl paint, list its tagged pieces as
-- pearl_pieces.json has them, run the tool, add the entry.
export type Shell = { mesh: string, anchor: string, anchorSize: Vector3, extra: { first: number, count: number }? }

local PearlShells: { [string]: Shell } = {
	kamri07 = { mesh = "Kamri07Pearl", anchor = "P102", anchorSize = Vector3.new(1.30543, 4.74686, 5.02886) },
	akord = { mesh = "AkordPearl", anchor = "Body_9", anchorSize = Vector3.new(8.23586, 5.43343, 21.3634) },
	batrol = { mesh = "BatrolPearl", anchor = "Body", anchorSize = Vector3.new(20.9349, 6.58543, 8.39529) },
	hailuks = { mesh = "HailuksPearl", anchor = "Body_2", anchorSize = Vector3.new(7.36286, 5.73686, 9.288) },
	kabris = { mesh = "KabrisPearl", anchor = "Body_14", anchorSize = Vector3.new(8.43043, 5.712, 18.94543) },
	kamrilux = { mesh = "KamriluxPearl", anchor = "Body_8", anchorSize = Vector3.new(1.64186, 5.45786, 17.88557), extra = { first = 12000, count = 1500 } },
	karolla = { mesh = "KarollaPearl", anchor = "Body_12", anchorSize = Vector3.new(7.275, 4.97143, 17.15186), extra = { first = 2751, count = 640 } },
	ghawwasa = { mesh = "GhawwasaPearl", anchor = "Body_8", anchorSize = Vector3.new(8.07514, 5.08629, 21.07543) },
	altema = { mesh = "AltemaPearl", anchor = "Body_2", anchorSize = Vector3.new(7.94271, 5.33529, 9.95143) },
	kamri12 = { mesh = "Kamri12Pearl", anchor = "Body_4", anchorSize = Vector3.new(9.61457, 5.60571, 20.2924) },
	krownvik = { mesh = "KrownvikPearl", anchor = "Body_9", anchorSize = Vector3.new(8.38286, 5.46043, 15.9416) },
	krownvikfleet = { mesh = "KrownvikfleetPearl", anchor = "Body_2", anchorSize = Vector3.new(8.43086, 3.42943, 15.3754) },
	kruzer300 = { mesh = "Kruzer300Pearl", anchor = "Body_9", anchorSize = Vector3.new(8.427, 2.22257, 16.7477) },
	kruzer80 = { mesh = "Kruzer80Pearl", anchor = "Body_14", anchorSize = Vector3.new(7.72886, 6.042, 19.5703) },
	lekzas = { mesh = "LekzasPearl", anchor = "Body_3", anchorSize = Vector3.new(7.79014, 5.53671, 15.9951) },
	sonatta = { mesh = "SonattaPearl", anchor = "Body", anchorSize = Vector3.new(8.77114, 5.55557, 12.4976) },
	tahu = { mesh = "TahuPearl", anchor = "Body_7", anchorSize = Vector3.new(8.19857, 6.39129, 20.5324) },
}

return PearlShells
