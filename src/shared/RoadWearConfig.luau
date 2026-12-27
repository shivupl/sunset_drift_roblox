--!strict
-- The road's wear (the realism pass, 2026-12-25): what traffic, drifting and
-- sand leave on asphalt, painted into one see-through picture that lies over
-- every slab. It is a picture and nothing else: no part, no height, nothing
-- for a wheel to meet. (Tyre tracks, seams and patches made of raised parts
-- were taken out on 2026-12-16: the owner saw "ridges and blocks".)
--
-- The server lays empty Textures on the slabs (World/RoadWear), because it
-- knows their size and direction; each client paints the picture once
-- (client RoadWear) and puts it in them, because an EditableImage does not
-- cross to clients. A client that cannot paint it shows the bare asphalt.
local RoadWearConfig = {}

RoadWearConfig.TAG = "HajwalaRoadWear"

-- How much of the picture shows with the LIGHT slider at 0, 0 to 1; the
-- slider takes it from there to all of it. The highway wears it always since
-- 2026-12-25 (the owner: "add some subtle ware and tare around the highway");
-- the meet's lot and the city's streets only on the slider, as before: the
-- lot's sandy edge beside the highway's made one brown stripe through the
-- asphalt at the spawn. 0 is bare asphalt.
RoadWearConfig.REST = "Rest" -- the Texture attribute that carries it
RoadWearConfig.rest = { highway = 0.8, lot = 0, city = 0, shoulder = 1, line = 1 }

-- Which of the three pictures a Texture gets.
--   highway   the carriageways and the solid lines along their edges
--   shoulder  the paved strip beside them, with the sand that has blown on it
--   plain     the meet's lot and the city: no lane paint, and only painted at
--             all once somebody moves the LIGHT slider
-- The first two are drawn from the road's outer edge inwards and in the
-- direction of travel, so both carriageways have their sand on the outside.
RoadWearConfig.KIND = "Picture"

-- The picture covers one carriageway of six lanes across (36 m) and this
-- much road along it, then repeats without a seam. 126 m is six of the lane
-- lines' 21 m steps (road.dashLengthM + dashGapM), so the worn paint in the
-- picture falls under every dash (120 until 2026-12-25).
RoadWearConfig.lanes = 6
RoadWearConfig.widthM = 36
RoadWearConfig.lengthM = 126
RoadWearConfig.dashM = 7
RoadWearConfig.dashStepM = 21
RoadWearConfig.shoulderM = 3 -- road.shoulderWidthM

-- Pixels: 3.5 cm across the road, 12 cm along it, which nobody sees along the
-- direction of travel. 4 MB; a phone's EditableImage budget holds it.
RoadWearConfig.size = Vector2.new(1024, 1024)
RoadWearConfig.shoulderSize = Vector2.new(96, 1024)

-- Colours laid over the asphalt (a dark warm grey under the sunset).
RoadWearConfig.rubber = Color3.fromRGB(16, 15, 16)
RoadWearConfig.sand = Color3.fromRGB(195, 141, 84) -- as the desert beside it renders over the old sand picture (170/132/92 while it was only a faint edge)
RoadWearConfig.dirt = Color3.fromRGB(112, 86, 62) -- dried mud and dust, browner than the sand
RoadWearConfig.paint = Color3.fromRGB(214, 207, 188) -- old lane paint, duller than the dashes
RoadWearConfig.asphalt = Color3.fromRGB(92, 88, 84) -- shows through where a solid line has flaked

-- Strengths, 0 to 1, as the opacity at the middle of each. About halved on
-- 2026-12-25, when the game went back to its softer light (the owner on the
-- realism pass: "a bit too much and takes away from our feeling before"):
-- there 0.34 / 0.16 / 0.2 / 0.1 / 0.62 / 0.5 / 0.4 made the whole road dark.
-- Later that day, for the highway always wearing it: the wide marks down (tracks
-- 0.16 to 0.13), the thin ones up (skids 0.34, cracks 0.25, sand 0.22), which
-- were too faint to find from the driver's seat.
RoadWearConfig.strength = {
	wheelTrack = 0.13, -- the two darker bands every lane gets
	oil = 0.08, -- the drip line down the middle of a lane
	blotch = 0.08, -- slow light and dark over tens of metres
	grain = 0.05, -- per pixel
	skid = 0.4, -- a drifter's black lines
	crack = 0.36, -- sealed cracks, thin tar lines
	crossCrack = 0.36,
	sand = 0.27, -- "plain" only: sand along both edges
	-- The owner, 2026-12-25: "clean up the sides and then add some dirt and do
	-- some more to the lane lines. just subtle but well planned stuff".
	bank = 0.92, -- sand lying on the shoulder
	veil = 0.3, -- the thin dust in front of it, reaching into the first lane
	film = 0.11, -- dust where no wheel runs, most in the outer lanes
	dirt = 0.26, -- a few dirty patches
	sandTrack = 0.34, -- sandy tyre lines where a car came back onto the road
	kerbFoot = 0.4, -- dust gathered along the median's kerb
	ghost = 0.34, -- worn-off paint round and under each dash
	flake = 0.8, -- asphalt showing through the solid edge lines
}
-- How far in from the shoulder's outer edge the sand lies: usually about
-- `bankM`, wandering by up to `bankSwayM` each way over a dozen metres. The
-- shoulder is 3 m, so now and then a tongue of it touches the edge line.
RoadWearConfig.bankM = 1.1
RoadWearConfig.bankSwayM = 1.5
-- Light and dark across the sand, a fraction of its colour: the marks and
-- the grain of the desert beside it. Flat, its far side was a drawn line.
RoadWearConfig.bankRipple = 0.16
RoadWearConfig.sandTracks = 3 -- pairs per picture
RoadWearConfig.edgeLineM = 0.4 -- middle of a solid line, in from the asphalt's edge
RoadWearConfig.edgeLineWidthM = 0.25
RoadWearConfig.trackHalfM = 0.82 -- lane centre to a wheel track
RoadWearConfig.trackWidthM = 0.36
RoadWearConfig.sandWidthM = 1.7
RoadWearConfig.skids = 9 -- pairs of lines per picture
RoadWearConfig.cracks = 7
-- Heat cracks across the road: thin, wandering, never edge to edge in one
-- line. Few, or they read as the slab seams that were taken out.
RoadWearConfig.crossCracks = 5
RoadWearConfig.crossCrackHalfM = 0.07 -- a picture row is 12 cm of road
RoadWearConfig.edgeCracks = 6 -- short ones where the asphalt breaks up beside the sand

return RoadWearConfig
