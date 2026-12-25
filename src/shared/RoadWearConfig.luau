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

-- The picture covers one carriageway of six lanes across (32 m) and this
-- much road along it, then repeats without a seam.
RoadWearConfig.lanes = 6
RoadWearConfig.widthM = 32
RoadWearConfig.lengthM = 120

-- Pixels: 3 cm across the road, 12 cm along it, which nobody sees along the
-- direction of travel. 4 MB; a phone's EditableImage budget holds it.
RoadWearConfig.size = Vector2.new(1024, 1024)

-- Colours laid over the asphalt (a dark warm grey under the sunset).
RoadWearConfig.rubber = Color3.fromRGB(16, 15, 16)
RoadWearConfig.sand = Color3.fromRGB(170, 132, 92) -- orange with the sand since 2026-12-25 (166/144/116 while it was pale)

-- Strengths, 0 to 1, as the opacity at the middle of each. About halved on
-- 2026-12-25, when the game went back to its softer light (the owner on the
-- realism pass: "a bit too much and takes away from our feeling before"):
-- there 0.34 / 0.16 / 0.2 / 0.1 / 0.62 / 0.5 / 0.4 made the whole road dark.
RoadWearConfig.strength = {
	wheelTrack = 0.16, -- the two darker bands every lane gets
	oil = 0.08, -- the drip line down the middle of a lane
	blotch = 0.08, -- slow light and dark over tens of metres
	grain = 0.05, -- per pixel
	skid = 0.34, -- a drifter's black lines
	crack = 0.25, -- sealed cracks, thin tar lines
	sand = 0.22, -- sand blown in along both edges
}
RoadWearConfig.trackHalfM = 0.82 -- lane centre to a wheel track
RoadWearConfig.trackWidthM = 0.36
RoadWearConfig.sandWidthM = 1.7
RoadWearConfig.skids = 9 -- pairs of lines per picture
RoadWearConfig.cracks = 7

return RoadWearConfig
