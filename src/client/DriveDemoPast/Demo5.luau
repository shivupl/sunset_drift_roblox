--!strict
-- The numbers of the drive pictures' animation as it was before a0ceb51
-- (Shared.DriveChoices `demo` then), kept for the owner to compare the
-- versions (client DriveDemoPast/V5): the camera that goes after the car,
-- which the owner called jerky (2026-12-15).
return {
	-- The owner, 2026-12-14, of the first detailed pictures (the car
	-- drove up the strip once, stood, its marks faded, and it began
	-- again; only the picked one moved): "needs to be way way
	-- better... the animations and everything". So the view follows
	-- the car and the road runs under it, a move without an end, and
	-- all three play at once.
	-- How fast the road runs under the car (pixels a second, times
	-- the car's scale), where along the picture the car keeps
	-- (`up`: from its foot, the names stand on the foot's dark), how
	-- many seconds of marks are already on the road when it is first
	-- seen, and the longest step one frame may take.
	speed = 50,
	anchor = { up = 0.6, across = 0.5 },
	-- The owner, 2026-12-14, with the three concepts they took: "also
	-- make the animation way way better". The road was clamped under
	-- the car, which stood on one spot of the picture and turned;
	-- now the view is a camera's: it goes across the road after the
	-- car `lag` seconds late and `follow` of the way, and the car
	-- runs `ride` of its length ahead of its place while its tyres
	-- hold, back at it once it slides `rideAt` radians.
	cam = { follow = 0.32, lag = 0.16, ride = 0.42, rideAt = 0.3 },
	-- Scrub and stones in the sand going by (the sand stood still
	-- beside a running road): `count` a side every `lap` of road,
	-- `clear` of the asphalt, `small` to `large`, one in `stones` a
	-- pale stone.
	scrub = { lap = 230, count = 4, clear = 3, small = 1.4, large = 3.4, stones = 0.3, color = Color3.fromRGB(70, 56, 70), stone = Color3.fromRGB(196, 168, 150), alpha = 0.45 },
	warm = 4,
	longest = 0.1,
	-- The ground (the owner, 2026-12-14, picking this layout: "polish
	-- it more and make it 100x more deatailed cleaner and better"): a
	-- desert highway at dusk. Sand at both sides (nearer the low sun,
	-- then away from it), the asphalt between out to `tar` of the
	-- breadth each way, darker at its edges and where wheels have worn
	-- it (two ruts `rut` either side of each lane's middle, `lane`; at
	-- 0.86 see-through they striped the road, captured),
	-- a yellow line at its left edge and a white at its right, white
	-- dashes down its middle, and the sun's light from the left
	-- (`sunReach` of the way across; at 0.7 and 0.8 see-through, on
	-- sand of 178, 126, 92, it was an orange stripe down the
	-- picture's side).
	road = {
		sand = Color3.fromRGB(150, 112, 98), sandFar = Color3.fromRGB(110, 90, 102),
		tar = 0.42, tarMid = Color3.fromRGB(84, 76, 98), tarEdge = Color3.fromRGB(66, 58, 80),
		lane = 0.2, rut = 0.07, rutWide = 0.05, worn = Color3.fromRGB(30, 23, 40), wornAlpha = 0.95,
		paint = Color3.fromRGB(255, 244, 232), yellow = Color3.fromRGB(232, 184, 109),
		edge = 0.385, edgeAlpha = 0.25, dash = 13, gap = 17, dashAlpha = 0.3, line = 1.2,
		-- Road studs on both edge lines, one a dash's stride, going by
		-- with the road: the edges stood still while the middle ran.
		stud = 2.2, studAlpha = 0.35,
		sun = Color3.fromRGB(255, 122, 61), sunAlpha = 0.86, sunReach = 0.45,
	},
	-- A tyre's mark: none where the car slides less than `from`
	-- (radians between its nose and its way), `least` of its width
	-- there, all of it from `full`. (See-through as one sheet, 0
	-- solid: at 2.6 wide and 0.22 they outweighed the car.) A stroke
	-- every `step` pixels of the tyre's way, lapping the next by `lap`
	-- of its width; `keep` picture-lengths of them are kept for each
	-- tyre; a front tyre's is `front` as wide; nothing is drawn
	-- across more than `jump` steps at once.
	mark = { color = Color3.fromRGB(16, 11, 22), alpha = 0.32, wide = 2.3, front = 0.6, from = 0.1, full = 0.6, least = 0.5, step = 2.6, lap = 0.8, keep = 2.3, jump = 6 },
	-- The smoke off the back tyres while it slides more than `from`:
	-- a disc every `every` seconds, left on the road, swelling from
	-- `small` to `large` over `life` (fast at first: `swell` under 1)
	-- and clearing.
	-- (Sixteen discs a second apart stood where they were left and
	-- read as a row of bubbles; two plain discs one in the other, to
	-- thicken a puff's middle, read as rings: captured.) Now each is
	-- the UI's soft spot (Make.art.spot: no edge), thrown back along
	-- the car at `throw` and up to `spread` aside, slowing to a stop;
	-- sizes run from `even` to twice less that of the usual; it is
	-- thickest (`alpha` see-through) from a slide of `full` radians,
	-- `least` of that at `from`; it clears slowly at first (`fade`
	-- over 1).
	smoke = {
		color = Color3.fromRGB(255, 244, 232), alpha = 0.52, small = 10, large = 48, life = 1.15, swell = 0.55, every = 0.035, count = 36, from = 0.22,
		throw = 30, spread = 12, even = 0.7, full = 0.75, least = 0.45, fade = 1.4,
	},
	car = {
		-- (`per` 110 made a car a quarter of the road's width long: a
		-- real one is over half.)
		per = 92, least = 0.9, most = 2,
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
		-- How far its cabin leans the way it slides, a share of its
		-- width at a full sideways slide.
		roll = 0.055,
	},
	-- Each move comes round every `period` seconds; `rest` is where
	-- in it the car is first seen (and stands, where it does not
	-- play).
	-- TANTEEL: side to side, `swing` of the breadth each way; the
	-- nose turned `nose` times as far as the car travels, `lead` of a
	-- period ahead of it.
	-- (At 2.3 s, 0.17 and 1.3 its nose swung 50 degrees: the easy one
	-- looked as wild as the hard one, captured.)
	-- `speed`: how fast its road runs, against the others' (the hard
	-- one is the quick one).
	weave = { period = 2.9, swing = 0.15, nose = 1.2, lead = 0.07, rest = 0.1, speed = 1 },
	-- TAKHMEES: down its lane, then once right round a ring `radius`
	-- of the breadth between `from` and `to` of the period, the nose
	-- up to `nose` degrees inside the ring (`sharp` under 1 holds it
	-- there longer); the road slows by `slow` of its speed meanwhile.
	spin = { period = 3.4, from = 0.2, to = 0.84, radius = 0.19, slow = 0.85, nose = 56, sharp = 0.7, rest = 0.5, speed = 1 },
	-- HAJWALA: all but straight (`swing`), the car thrown sideways
	-- one way and then the other (`nose` degrees) and held there
	-- (`hold`: 1 a smooth swing, more a held slide and a quick
	-- change), `phase` radians ahead of where it is on the road.
	slide = { period = 2.5, swing = 0.14, nose = 72, hold = 2.6, phase = 0.3, rest = 0.2, speed = 1.3 },
	-- The moves that mark the road with all four tyres. (Sideways, a
	-- car's two back tyres run in one line: the slide's marks were a
	-- single thin stroke, captured 2026-12-14.)
	fronts = { slide = true } :: { [string]: boolean },
}
