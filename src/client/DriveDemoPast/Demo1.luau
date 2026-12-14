--!strict
-- The numbers of the drive pictures' animation as it was at 8501f39
-- (Shared.DriveChoices `demo` of that commit), kept for the owner to compare
-- the versions (client DriveDemoPast/V1; 2026-12-15: "the animations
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
	-- Dusk asphalt, lighter than the panel it lies on, its paint faint.
	road = {
		top = Color3.fromRGB(86, 76, 101), foot = Color3.fromRGB(58, 50, 71),
		paint = Color3.fromRGB(255, 244, 232), edge = 0.43, edgeAlpha = 0.74, dash = 12, gap = 16, dashAlpha = 0.5, line = 1.3,
	},
	-- (See-through as one sheet, 0 solid: at 2.6 wide and 0.22 they
	-- outweighed the car.)
	mark = { color = Color3.fromRGB(16, 11, 22), alpha = 0.38, wide = 2, lap = 1.4 },
	car = {
		per = 110, least = 0.9, most = 2,
		long = 26, wide = 12.5, round = 3,
		-- The back axle and the tyres' track, as shares of its length
		-- and width from its middle.
		axle = 0.3, track = 0.4,
		body = Color3.fromRGB(255, 244, 232), glass = Color3.fromRGB(30, 22, 40),
		-- Its two bands of glass, from and to along the car from its
		-- tail: the rear window, the windscreen. (One dark cabin with a
		-- roof over it read as a dark box at this size: captured.)
		rear = { 0.2, 0.3 }, screen = { 0.56, 0.72 }, inset = 0.12,
		tail = Color3.fromRGB(255, 61, 84), head = Color3.fromRGB(255, 200, 120), lamp = 1.6, lampWide = 2.6,
		shadow = Color3.fromRGB(13, 9, 18), shadowAlpha = 0.55, drop = 1.5,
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
