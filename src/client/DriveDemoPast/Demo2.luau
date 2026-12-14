--!strict
-- The numbers of the drive pictures' animation as it was at e8d21b8
-- (Shared.DriveChoices `demo` of that commit), kept for the owner to compare
-- the versions (client DriveDemoPast/V2; 2026-12-15: "the animations
-- themselves- let me see all you have generated and pick which is best").
return {
	-- Strokes a tyre's mark is made of, and how far past each end of
	-- the strip the car starts and leaves (a share of its length).
	steps = 72,
	lead = 0.16,
	-- Seconds: the drive, a moment with its marks, the marks going.
	time = { drive = 2.6, hold = 0.7, fade = 0.5 },
	-- Where the car stands on a drive that is not playing.
	rest = { weave = 0.6, spin = 0.57, slide = 0.64 } :: { [string]: number },
	-- The ground (the owner, 2026-12-14, picking this layout: "polish
	-- it more and make it 100x more deatailed cleaner and better"): a
	-- desert highway at dusk. Sand at both sides (nearer the low sun,
	-- then away from it), the asphalt between out to `tar` of the
	-- breadth each way, darker at its edges and where wheels have worn
	-- it (two ruts `rut` either side of each lane's middle, `lane`; at
	-- 0.86 see-through they striped the road, captured),
	-- a yellow line at its left edge and a white at its right, white
	-- dashes down its middle, and the sun's light from the left.
	road = {
		sand = Color3.fromRGB(178, 126, 92), sandFar = Color3.fromRGB(142, 104, 92),
		tar = 0.44, tarMid = Color3.fromRGB(80, 71, 94), tarEdge = Color3.fromRGB(62, 54, 75),
		lane = 0.21, rut = 0.07, rutWide = 0.05, worn = Color3.fromRGB(30, 23, 40), wornAlpha = 0.94,
		paint = Color3.fromRGB(255, 244, 232), yellow = Color3.fromRGB(232, 184, 109),
		edge = 0.4, edgeAlpha = 0.3, dash = 12, gap = 16, dashAlpha = 0.35, line = 1.3,
		sun = Color3.fromRGB(255, 122, 61), sunAlpha = 0.8,
	},
	-- A tyre's mark: none where the car slides less than `from`
	-- (radians between its nose and its way), `least` of its width
	-- there, all of it from `full`. (See-through as one sheet, 0
	-- solid: at 2.6 wide and 0.22 they outweighed the car.)
	mark = { color = Color3.fromRGB(16, 11, 22), alpha = 0.3, wide = 2.4, from = 0.07, full = 0.5, least = 0.5 },
	-- The smoke off the back tyres while it slides more than `from`:
	-- a disc every `every` seconds, swelling from `small` to `large`
	-- over `life` and clearing; a standing car has `still` of them
	-- behind it, `stillGap` of the way apart.
	smoke = { color = Color3.fromRGB(255, 244, 232), alpha = 0.72, small = 6, large = 17, life = 0.75, every = 0.07, count = 12, from = 0.16, still = 3, stillGap = 0.035 },
	car = {
		per = 110, least = 0.9, most = 2,
		long = 27, wide = 12.5, round = 3.2,
		-- The axles and the tyres' track, as shares of its length and
		-- width from its middle.
		axle = 0.3, track = 0.42,
		-- Paint, darker down its sides; the glass, the roof over it
		-- (so a windscreen, a rear window and two side windows show).
		body = Color3.fromRGB(255, 246, 236), bodyEdge = Color3.fromRGB(214, 200, 190),
		glass = Color3.fromRGB(34, 26, 46), cabin = { 0.25, 0.73 }, inset = 0.11,
		roofColor = Color3.fromRGB(244, 233, 222), roof = { 0.37, 0.6 }, roofIn = 0.2,
		-- Tyres (their length and width as shares of the car's, their
		-- middle this far in from its side) and how far the front pair
		-- steers into a slide, degrees.
		rubber = Color3.fromRGB(20, 14, 26), tyre = { 0.2, 0.17 }, tyreOut = 0.03, lock = 38,
		-- Lamps (length, width, how far in from the side), their light
		-- on the road ahead (a share of the car's length), mirrors.
		tail = Color3.fromRGB(255, 61, 84), head = Color3.fromRGB(255, 214, 150), lamp = { 0.07, 0.2 }, lampIn = 0.07,
		beam = 0.55, beamAlpha = 0.8,
		mirror = { 0.06, 0.09 }, mirrorAt = 0.62,
		shadow = Color3.fromRGB(13, 9, 18), shadowAlpha = 0.6, drop = 2,
	},
	-- TANTEEL: side to side. `swing` of the breadth each way, `turns`
	-- along the strip; the nose turned `nose` times as far as the car
	-- travels, a little `ahead` of it.
	weave = { swing = 0.19, turns = 1.25, nose = 1.4, ahead = 0.03 },
	-- TAKHMEES: one turn right round between `from` and `to` of the
	-- way, on a circle `radius` of the strip's smaller side, the nose
	-- up to `nose` degrees inside the circle.
	spin = { from = 0.2, to = 0.8, radius = 0.21, nose = 52 },
	-- HAJWALA: all but straight, the car sideways one way and then the
	-- other (`nose` degrees).
	slide = { drift = 0.12, turns = 1, nose = 72, phase = 0.5 },
	-- The moves that mark the road with all four tyres. (Sideways, a
	-- car's two back tyres run in one line: the slide's marks were a
	-- single thin stroke, captured 2026-12-14.)
	fronts = { slide = true } :: { [string]: boolean },
}
