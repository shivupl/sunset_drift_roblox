--!strict
-- The welcome's first step, CHOOSE YOUR STARTER CAR, in the "Sunset
-- hajwala" theme: the owner's pick of 2026-11-12 from the enhance round
-- (concept welcome_push_H, "the three cars parked on the highway shoulder
-- as the scene itself": "then do the same for this ... reiterate and view
-- until literally 1:1"). No panel: one painted scene fills the screen edge
-- to edge, the game's own three starters parked in a row on the shoulder of
-- the highway at sunset. Over it:
--   the title   a slanted dark block hanging from the screen's top, beside
--               Roblox's buttons, its words level with them
--   a pin       over each car's roof: its name and its drive on a small
--               slanted block, a stem down to the roof. The picked one is
--               the light block with dark words (selection by inversion). A
--               tap on a car or its pin picks. (Under each car at first, a
--               quarter of the screen wide: "the big buttons ... look too
--               huge rn - generate some options"; of the six the owner took
--               this one, 2026-11-12: "well go with the roof one".)
--   the action  bottom right: DRIVE KAMRI, the one orange button
-- The scene moves (the owner, the same day, of the first build, one still
-- picture: "see if there is a way you can make dynamic if that makes sense,
-- like not static somehow ... a mix of different/sepperated images and
-- physical stuff maybe"). It is layers now (`LIVE`): the empty road, and
-- each car an image of its own that
--   arrives   out of the low sun along its lane, growing as it nears, and
--             brakes to its place: the nose dips and rocks back, dust lifts
--             off its tyres;
--   answers   a pick: it rolls forward a little, its headlights come on and
--             light the road ahead, its starter is heard; the others dim;
--   leaves    when one is taken: the other two pull away one after the
--             other, lamps on, dust off the back wheels, faster and faster
--             past the camera and off the screen; the player's stands alone
--             for a beat, then drives off the same way and the scene goes
--             dark behind it. (They grew and faded where they stood at
--             first, a zoom and a fade and then a still picture: the owner,
--             2026-11-12, "improve the drive away animation its like a bit
--             of a slidehow right now". Nothing fades now: a car is on the
--             screen until it has driven off it.)
-- Sand blows low across the road behind them, and each car stands on its
-- own painted shadow (Make.art.welcomeCars: the car was painted on a plain
-- floor under the scene's sun and its shadow lifted off that floor; the
-- owner, of two drawn kinds before it: "make sure they actually kind of
-- look like they're on the road a bit more", then "still doesnt look like
-- actually realistic enought"). Parked, a car stands still:
-- the layers drifted slowly against each other at first, which read as the
-- cars "randomly inching left to right" (the owner, 2026-11-12), so that
-- went. What a car does is what a car does: nothing sparkles
-- or flashes (the owner's rule for the garage, 2026-11-11). Under Roblox's
-- Reduce Motion the cars stand parked and only the lamps and the dimming
-- answer; taken, the others are gone and the player's stands.
--
-- The first plate is rolled in this same scene (the owner's pick of
-- 2026-11-13, the flow round's plate_1 to plate_3: "go ahead and implement
-- your suggested plate roll workflow", and "use same level and depth as you
-- did with the inital car select animation"). `won` with `stay` leaves the
-- player's car where it stands; `plates` rolls it to where it leaves a side
-- of the road free (SCENE.stance) and hands that room to UI/Screens/
-- WelcomePlate, which draws the pane and the reel there. The plate won is
-- fitted on the car's own bumper (Make.art.welcomeCars' `plate`): the car
-- rocks as it is fitted, and drives off wearing it. `only` brings the scene
-- up with one car alone, for a player who has a starter and no plate yet.
--
-- In Studio the LocalPlayer attribute `WelcomeRate` is the scene's clock
-- (1 unset; 0.1 a tenth of the speed; 0 stands it still, for a capture).
--
-- It draws in a gui of its own that covers the whole screen (a notch's
-- strips and the top bar too), and keeps everything a finger must reach
-- inside the safe area the rest of the welcome is drawn in. Welcome owns the
-- choice and the talk with the server; this draws them and hands taps back.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("UI"):WaitForChild("Theme"))
local UI = script.Parent.Parent
local Make = require(UI:WaitForChild("Make"))
local Motion = require(UI:WaitForChild("Motion"))
local Loc = require(UI:WaitForChild("Loc"))
local Button = require(UI:WaitForChild("Components"):WaitForChild("Button"))
local Client = UI.Parent
local Hover = require(Client:WaitForChild("Hover"))
local TopBar = require(Client:WaitForChild("TopBar"))

local WelcomeCars = {}

-- Where the plate step's way back to the cars stands (the owner, 2026-11-13,
-- of the ‹ in the title: "put the back button somewhere else perhaps? make a
-- couple variations for where i could put it"). The LocalPlayer attribute
-- `WelcomeBack` picks; in Studio a chip beside SKIP walks them.
--   corner  a block of its own, ‹ BACK, under Roblox's buttons at the
--           screen's top left: where a phone's back is looked for
--   tab     ‹ BACK on the pane's top edge, beside its PICK A COUNTRY tab:
--           with the step it leaves (WelcomePlate draws it)
--   title   the ‹ before the title's words, the block the way back, as every
--           menu's title is (the first build)
WelcomeCars.BACK_ATTRIBUTE = "WelcomeBack"
WelcomeCars.BACK_LOOKS = { "corner", "tab", "title" }
function WelcomeCars.backLook(): string
	local v = Players.LocalPlayer:GetAttribute(WelcomeCars.BACK_ATTRIBUTE)
	return if type(v) == "string" and table.find(WelcomeCars.BACK_LOOKS, v) then v else WelcomeCars.BACK_LOOKS[1]
end

export type Car = { id: string, name: string, drive: string }
export type Model = {
	touch: boolean,
	-- The gui the rest of the welcome is in: its box is the screen's safe
	-- area. This screen's gui stands just under it.
	safe: ScreenGui,
	displayOrder: number,
	-- The starters, in the order they stand in the picture (ShopConfig's).
	cars: { Car },
	chosen: () -> string?,
	pick: (id: string) -> (),
	act: () -> (),
	-- Studio only: a small SKIP in the corner (Welcome's), nil for none.
	skip: (() -> ())?,
	-- A car sets off (`own`: the player's): Welcome's to be heard.
	leaving: ((id: string, own: boolean) -> ())?,
	-- A starter that is the player's already: the scene comes up with it
	-- alone, arriving at its plate stance, with no pins and no action.
	only: string?,
}
-- The room the first plate is rolled in, beside the player's car.
export type Stage = {
	-- The safe area, in reference pixels, and its size.
	root: Frame,
	room: Vector2,
	-- The side of the road the car leaves free, and the car's own box there.
	side: "left" | "right",
	left: number,
	right: number,
	-- The plate's place on the bumper, in the root's pixels: its middle, its
	-- size, and how far it is turned.
	holder: () -> (Vector2, Vector2, number),
	-- The plate that will be fitted is this wide for its height: its place
	-- takes that shape (SCENE.plateGrow). Call it before `holder` is read.
	shape: (aspect: number) -> (),
	-- The plate is fitted: `draw` paints it into its place, and the car rocks.
	wear: (draw: (into: Frame) -> ()) -> (),
	-- The car drives off. Yields until the scene is ready to go dark.
	leave: () -> (),
}
export type Built = {
	gui: ScreenGui,
	-- The safe area's size in reference pixels (what `plates` centres in).
	room: Vector2,
	-- Painted again: the pick, the action's words (`working`: the server is
	-- being asked) and a line for what went wrong ("" for nothing).
	paint: (working: boolean, note: string) -> (),
	-- The title's words.
	say: (en: string, ar: string) -> (),
	-- The car is the player's: the title says so, the others drive off and
	-- then it does. Yields until the scene is ready to go dark. With `stay`
	-- it stands where it is, for its plate, and this yields until the others
	-- are off the screen.
	won: (id: string, en: string, ar: string, stay: boolean?) -> (),
	-- The player's car takes its plate stance. Yields until it stands there.
	-- `beside`: the reference pixels the pane takes beside the car; the car
	-- then stands where the two of them are centred on the screen (nil:
	-- SCENE.stance's own `along`).
	plates: (id: string, beside: number?) -> Stage,
	-- The title is the way back (‹, and a tap on its block) while `onBack`
	-- is set; nil takes it away.
	backable: (onBack: (() -> ())?) -> (),
	-- Back to the pick, from the plate stance: the player's car backs to
	-- where it parked, the others come back up the road and park, the pins
	-- and the action come back. The pick stays.
	reopen: () -> (),
	-- The screen goes dark; returns the seconds that takes.
	cover: () -> number,
	destroy: () -> (),
}

-- The picture, in its own pixels (Make.art.welcomePlateSize, 1376 x 768).
--   carTop, carTopAt   the nearest car's roof, and how far down the screen
--     it stands (a share of the height: the concept's is 0.34).
--   tall     the picture is laid at least this many times the screen's
--     height, so it reaches under a phone's home bar.
--   cars     each starter's box, for a tap on the car itself.
--   rest     where each car stands: the middle of its foot on the road, and
--     its width.
local SCENE = {
	carTop = 310,
	carTopAt = 0.34,
	tall = 1.1,
	rest = {
		{ x = 398, y = 604, w = 500 },
		{ x = 760, y = 524, w = 472 },
		{ x = 1042, y = 478, w = 418 },
	},
	cars = {
		Rect.new(150, 310, 645, 600),
		Rect.new(525, 298, 995, 520),
		Rect.new(835, 292, 1250, 475),
	},
	-- Where each stands for its plate: the side of the road it leaves free
	-- for the pane, and how much further along its lane it rolls to do so
	-- (1: where it is). The nearest stands at the left, the pane on its right
	-- (the concept's own frame), and backs up a twelfth of its lane for it:
	-- where it parked and a little more. As it stood after rolling forward
	-- for the player's pick it was 38% of a phone's screen wide against the
	-- frame's 35%, and its nose is the pane's near bound, so the pane had
	-- four fifths of the frame's width and its plates were small or its
	-- names were. The middle one would stand under
	-- any pane, so it rolls a fifth further along its lane, toward the camera
	-- and the right, as the far one already stands, and the pane takes the
	-- left.
	stance = {
		{ side = "right", along = 0.92 },
		{ side = "left", along = 1.2 },
		{ side = "left", along = 1.03, nudge = 0.025 },
	} :: { { side: "left" | "right", along: number, nudge: number? } },
	-- `nudge`: the car alone stands this share of the room's width further
	-- right than where it and the pane are centred; the pane stays where it
	-- would have stood, so the gap between them grows by as much (the Akord:
	-- its tail was tucked under the pane's top corner; the owner, 2026-11-13,
	-- "have this car a tiny bit more to the right").
	-- Those `along`s are where a car stands when nothing says how wide the
	-- pane is. Told that (`plates`' `beside`), it stands where it and the pane
	-- are centred on the screen together, but never nearer the camera or
	-- farther from it than this (shares of its lane, as `along`): a car much
	-- smaller than parked reads as gone away, and one much larger runs off
	-- the screen.
	alongLimit = { min = 0.8, max = 1.25 },
	-- A fitted plate is this much wider than the holder painted on the
	-- bumper (Make.art.welcomeCars' `plate`), at the plate's own shape: the
	-- painted holders are the size of a real one seen from there, on which a
	-- plate cannot be told from a sticker (the first build stretched it into
	-- the holder's box). The picked frames draw it about this much larger.
	plateGrow = 1.5,
	-- Until it is fitted the holder is empty and dark, as the picked frames
	-- draw it (the paintings have a blank white plate there, on which a white
	-- plate arriving is hardly seen): a dark block this much larger than the
	-- painted blank, this see-through, coming up over this long as the car
	-- takes its stance.
	holder = { grow = 1.14, color = Color3.fromRGB(26, 22, 30), alpha = 0.06, seconds = 0.5 },
}
-- Shares of the room (the concepts', 1584 x 672): the title's block (how
-- far down the screen it hangs, and what it keeps clear at the far end), a
-- pin's block and the stem under it down to the roof (shares of the room's
-- height; the block is as wide as its words: the concept's is 0.074 high,
-- which on a phone put the drive's letters under 7 px), the action, and the
-- margins round it.
local SIZE = {
	title = 0.168,
	titleRight = 0.04,
	tagH = 0.09,
	stem = 0.046,
	actionW = 0.28,
	actionH = 0.15,
	marginX = 0.03,
	marginY = 0.05,
	-- The way back as a block of its own ("corner"): its height, and how far
	-- under the title's foot it stands, shares of the room's height.
	backH = 0.1,
	backGap = 0.035,
}
-- How the scene moves. Lengths are the picture's pixels unless said.
--   vanish    where the road's lines meet, off the picture's left edge (read
--     off its edge line and its centre line). A car's lane is the line from
--     there through where it stands, and its size is its share of the way
--     along it: so a car arriving grows as a real one would.
--   from, startAt, seconds   arriving: the share of its lane each starts at,
--     when each sets off (seconds from the screen coming up, the nearest
--     car first) and how long the run takes.
--   dip, dipSettle   braking: the nose goes down this many degrees over the
--     last of the run, then comes back level at this rate (1/s), easing out
--     of the dip and into level with no swing past it. (It rocked back and
--     forth at first, kicking straight into the rock as the car stopped: one
--     of "the little jerks ... after the first cars roll in", the owner,
--     2026-11-13.)
--   forward, roll, ease   picked: it rolls this share further along its
--     lane, on a spring of this rate (1/s) that sets off from still and
--     settles without overshoot (it eased at first, at its fastest the
--     moment it was tapped: a lurch, "after u select", the same message); the
--     lamps and the dimming ease at `ease` (1/s).
--   shade     an unpicked car's brightness while another is picked.
--   lamp, pool   the headlights' glow and the light on the road ahead, as
--     shares of the car's width; how see-through each is fully on.
--   leave     driving off. A car pulls away at one steady push toward the
--     camera, so on the screen it creeps, then rushes past: its size is one
--     over what is left of its way to the camera, as a real one's is.
--       accel   the push, in the nearest car's distance to the camera per
--         second squared (1.2: the nearest is off the screen in 1.1 s)
--       gap     the second of the others sets off this long after the first
--       squat, squatSeconds   the nose lifts this many degrees as it pulls,
--         and is level again after this long
--       own     the player's own drives off too, last (false: it stands)
--       beat    it stands alone this long once the others are off the screen
--       coverAfter   the dark starts this long after it sets off (the dark
--         takes COVER: the nearest car is twice its size as it closes)
--       stand   own = false: how long it stands before the dark
--       calmHold   Reduce Motion: how long it stands before the dark
--       trail   dust off the back wheel as it pulls: for how long, one cloud
--         every so often, where the wheel meets the road (shares of the
--         car's box), how long a cloud lasts
--   wisps     sand blowing low across the road: how many, reference pixels a
--     second, how see-through.
--   puff      dust off the tyres as a car stops or pulls away: how many, how
--     long each lasts, how see-through it starts.
local LIVE = {
	vanish = Vector2.new(-330, 260),
	from = 0.16,
	startAt = { 0.25, 0.6, 0.95 },
	seconds = 1.7,
	dip = 1.3,
	dipSettle = 7,
	forward = 0.045,
	roll = 7,
	ease = 8,
	shade = 0.82,
	lamp = { size = 0.2, on = 0.15 },
	pool = { size = 0.8, on = 0.6 },
	leave = {
		accel = 1.2,
		gap = 0.2,
		squat = 0.9,
		squatSeconds = 0.6,
		own = true,
		beat = 0.15,
		coverAfter = 0.55,
		stand = 0.7,
		calmHold = 1.6,
		trail = { seconds = 0.6, every = 0.06, at = Vector2.new(0.09, 0.73), life = 0.7 },
	},
	wisps = { count = 3, speed = 46, clear = 0.9 },
	puff = { count = 3, seconds = 0.7, clear = 0.62 },
	--   stance    rolling to where it stands for its plate (SCENE.stance): how
	--     long the roll takes, and how many degrees the nose lifts as it pulls
	--     and dips as it brakes.
	--   fit       the plate being fitted on the bumper: the nose is pushed down
	--     this many degrees and rocks back (how fast it dies, 1/s, and how fast
	--     it rocks, rad/s). Small: a hand on a bumper, not a kerb.
	stance = { seconds = 1.1, rock = 0.7 },
	fit = { dip = 0.9, decay = 6, rock = 13 },
}
-- The headlights' warm white and the sand in the air.
local LAMP_COLOR = Color3.fromRGB(255, 238, 200)
local SAND_COLOR = Color3.fromRGB(232, 196, 140)
-- A capital's width as a share of its size (the store's EM), for a title
-- that fits its block.
local EM = 0.5
-- Roblox's buttons sit this share of the inset's height under its middle
-- (Chrome's TOP_ROW_DROP).
local TOP_ROW_DROP = 5 / 58
-- The picked pin steps out by this; a pin comes up from this size, rising
-- from this far under its place (reference pixels). Both ease out with no
-- overshoot: they sprang past and back in 0.15 s at first (Theme.motion.pick,
-- from six tenths of their size), the rest of the owner's "little jerks"
-- (2026-11-13).
local PICK_SCALE = 1.05
local PIN_FROM = 0.88
local PIN_RISE = 8
local PIN_IN: Theme.Move = { seconds = 0.4, style = Enum.EasingStyle.Quint, dir = Enum.EasingDirection.Out }
local PIN_PICK: Theme.Move = { seconds = 0.3, style = Enum.EasingStyle.Quint, dir = Enum.EasingDirection.Out }
-- The action comes up once the cars stand, as gently, from this far under
-- its place (reference pixels).
local ACTION_IN = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local ACTION_RISE = 14
-- The title's ‹ (while there is a way back), as a share of its words' size.
local BACK_SIZE = 1.6
-- A capital of the pins' face is about this share of its size wide (only
-- where the engine cannot measure the words).
local PIN_EM = 0.66
local COVER = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

function WelcomeCars.build(model: Model): Built
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name = "HajwalaWelcomeScene"
	gui.ResetOnSpawn = false
	-- The whole screen: under the top bar and into a notch's strips.
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = model.displayOrder
	gui.Parent = player:WaitForChild("PlayerGui")
	-- Its size comes a frame after it is parented.
	local tries = 0
	while (gui.AbsoluteSize.X < 2 or model.safe.AbsoluteSize.X < 2) and tries < 30 do
		tries += 1
		task.wait()
	end
	local full = gui.AbsoluteSize
	local safePos = model.safe.AbsolutePosition - gui.AbsolutePosition
	local safeSize = model.safe.AbsoluteSize
	local touch = model.touch
	local s, room = Theme.fit(touch, safeSize)

	-- Nothing under it is pressed, and what the picture does not reach is
	-- the dusk ground, not the world.
	local back = Instance.new("TextButton")
	back.Name = "Back"
	back.AutoButtonColor = false
	back.Text = ""
	back.BorderSizePixel = 0
	back.BackgroundColor3 = Theme.color.ground
	back.Size = UDim2.fromScale(1, 1)
	back:SetAttribute(Hover.BLOCK, true)
	back.Parent = gui

	-- The safe area, in reference pixels.
	local root = Make.frame(gui, "Cars")
	root.Position = UDim2.fromOffset(safePos.X, safePos.Y)
	root.Size = UDim2.fromOffset(room.X, room.Y)
	Make.scale(root).Scale = s

	-- The picture: across the whole screen, its middle on the safe area's,
	-- two halves side by side (Make.art).
	local calm = Motion.calm()
	local art = Make.art.welcomePlateSize
	local leftIn, topIn = safePos.X / s, safePos.Y / s
	local rightIn = (full.X - safePos.X - safeSize.X) / s
	local bottomIn = (full.Y - safePos.Y - safeSize.Y) / s
	local side = math.max(leftIn, rightIn, 0)
	local k = math.max((room.X + 2 * side) / art.X, (room.Y + topIn + bottomIn) * SCENE.tall / art.Y)
	local pw, ph = art.X * k, art.Y * k
	local px = math.floor((room.X - pw) / 2)
	local py = math.floor(math.clamp(SCENE.carTopAt * room.Y - SCENE.carTop * k, room.Y + bottomIn - ph, -topIn))
	local halfW = math.ceil(pw / 2)
	-- Everything of the scene, under what is laid over it.
	local stage = Make.frame(root, "Stage")
	stage.Size = UDim2.fromScale(1, 1)
	local back2 = Make.frame(stage, "Road")
	back2.Position = UDim2.fromOffset(px, py)
	back2.Size = UDim2.fromOffset(halfW * 2, math.ceil(ph))
	local left = Make.image(back2, "Left", Make.art.welcomeBgLeft)
	left.Size = UDim2.fromOffset(halfW, math.ceil(ph))
	local right = Make.image(back2, "Right", Make.art.welcomeBgRight)
	-- A pixel under the first, so no line shows between them.
	right.Position = UDim2.fromOffset(halfW - 1, 0)
	right.Size = UDim2.fromOffset(halfW, math.ceil(ph))

	-- Sand blowing low across the road, along its run.
	type Wisp = { image: ImageLabel, at: number, y: number, speed: number }
	local wisps: { Wisp } = {}
	if not calm then
		for i = 1, LIVE.wisps.count do
			local w = Make.image(stage, `Wisp{i}`, Make.art.spot, SAND_COLOR, LIVE.wisps.clear)
			w.AnchorPoint = Vector2.new(0.5, 0.5)
			w.Size = UDim2.fromOffset(math.floor(room.X * (0.3 + 0.08 * i)), math.floor(room.Y * 0.05))
			w.Rotation = 14
			w.ZIndex = 2
			table.insert(wisps, { image = w, at = (i - 1) / LIVE.wisps.count, y = 0.5 + 0.13 * i, speed = LIVE.wisps.speed * (0.8 + 0.2 * i) })
		end
	end

	-- The cars, the farthest first so the nearest is drawn over it.
	type Tag = {
		id: string,
		root: Frame,
		back: ImageLabel,
		rim: Frame,
		stem: Frame,
		dot: Frame,
		name: TextLabel,
		chip: ImageLabel,
		chipText: TextLabel,
		scale: UIScale,
		picked: boolean,
		-- When it came up (the scene's clock): it rises into place from then.
		shownAt: number,
	}
	type Live = {
		id: string,
		-- Where it stands in the picture (ShopConfig.starters' order).
		slot: number,
		holder: Frame,
		-- The car itself, its lamps and its plate: what pitches as one.
		body: Frame,
		image: ImageLabel,
		-- Its plate's place on the bumper (empty until one is fitted), and the
		-- dark of the empty holder (clear until the car stands for its plate).
		plate: Frame,
		empty: Frame,
		shadow: ImageLabel,
		lamps: { ImageLabel },
		pool: ImageLabel,
		rest: { x: number, y: number, w: number },
		aspect: number,
		-- Where its pin stands: a point on its roof, shares of its box.
		roof: Vector2,
		-- Its way to the camera, in the nearest car's (the same car is as
		-- much smaller as it is farther).
		depth: number,
		tag: Tag?,
		forward: number,
		-- How fast `forward` is changing (the spring's).
		forwardV: number,
		lights: number,
		dim: number,
		stopped: boolean,
		-- Driving off: when it sets off (the scene's clock), that it has, when
		-- its next cloud of dust is due, and that it is off the screen.
		leftAt: number?,
		leaving: boolean,
		dustAt: number,
		gone: boolean,
		-- When it sets off along its lane (the scene's clock).
		startAt: number,
		-- Its plate stance: when it set off for it (or back from it), how far
		-- along its lane it set off from and goes to (1: where it parked),
		-- where it is on that way now, and that it stands there.
		stanceAt: number?,
		stanceFrom: number,
		stanceTo: number,
		stanceNow: number,
		settled: boolean,
		-- When a plate was fitted (the scene's clock): it rocks from then.
		knockAt: number?,
		-- Where its foot's middle is and how wide it is, in the room's pixels
		-- (`step`; its frame holds them as shares, see there).
		at: Vector2,
		width: number,
	}
	local lives: { Live } = {}
	local only = model.only
	for i, car in model.cars do
		local rest, cut = SCENE.rest[i], Make.art.welcomeCars[i]
		if not rest or not cut then
			break
		end
		if only and car.id ~= only then
			continue
		end
		local holder = Make.frame(stage, "Body_" .. car.id)
		holder.AnchorPoint = Vector2.new(0.5, 1)
		holder.ZIndex = 10 - i
		-- Its own painted shadow, lifted off the floor it was painted on
		-- (Make.art.welcomeCars): dark where the tyres touch and under the
		-- body, long across the road away from the sun.
		local shadowBox = cut.shadowBox
		local shadow = Make.image(holder, "Shadow", cut.shadow)
		shadow.Position = UDim2.fromScale(shadowBox.x, shadowBox.y)
		shadow.Size = UDim2.fromScale(shadowBox.w, shadowBox.h)
		-- The light its lamps throw on the road ahead (it faces the near
		-- right), under the car.
		local pool = Make.image(holder, "Pool", Make.art.spot, LAMP_COLOR, 1)
		pool.AnchorPoint = Vector2.new(0.5, 0.5)
		pool.Position = UDim2.fromScale(1.02, 1.0)
		pool.Size = UDim2.fromScale(LIVE.pool.size, LIVE.pool.size * 0.3 * cut.size.X / cut.size.Y)
		local body = Make.frame(holder, "Body")
		body.Size = UDim2.fromScale(1, 1)
		body.ZIndex = 2
		local image = Make.image(body, "Car", cut.image)
		image.Size = UDim2.fromScale(1, 1)
		local plate = Make.frame(body, "Plate")
		plate.AnchorPoint = Vector2.new(0.5, 0.5)
		plate.Position = UDim2.fromScale(cut.plate.x, cut.plate.y)
		plate.Size = UDim2.fromScale(cut.plate.w, cut.plate.h)
		plate.Rotation = cut.plate.turn
		plate.ZIndex = 3
		plate.Visible = false
		local empty = Make.frame(body, "Holder", SCENE.holder.color, 1)
		empty.AnchorPoint = Vector2.new(0.5, 0.5)
		empty.Position = plate.Position
		empty.Size = UDim2.fromScale(cut.plate.w * SCENE.holder.grow, cut.plate.h * SCENE.holder.grow)
		empty.Rotation = cut.plate.turn
		empty.ZIndex = 2
		Make.corner(empty, 2)
		local lamps: { ImageLabel } = {}
		for n, at in cut.lamps do
			local lamp = Make.image(body, `Lamp{n}`, Make.art.spot, LAMP_COLOR, 1)
			lamp.AnchorPoint = Vector2.new(0.5, 0.5)
			lamp.Position = UDim2.fromScale(at.X, at.Y)
			-- Round on the screen whatever the car's shape; the far lamp smaller.
			local d = LIVE.lamp.size * (if n == 1 then 1 else 0.7)
			lamp.Size = UDim2.fromScale(d, d * cut.size.X / cut.size.Y)
			lamp.ZIndex = 3
			table.insert(lamps, lamp)
		end
		-- Alone, it arrives at its plate stance.
		local stance = SCENE.stance[i]
		table.insert(lives, {
			id = car.id,
			slot = i,
			holder = holder,
			body = body,
			image = image,
			plate = plate,
			empty = empty,
			shadow = shadow,
			lamps = lamps,
			pool = pool,
			rest = rest,
			aspect = cut.size.X / cut.size.Y,
			roof = cut.roof,
			depth = SCENE.rest[1].w / rest.w,
			tag = nil,
			forward = 0,
			forwardV = 0,
			lights = 0,
			dim = 0,
			stopped = false,
			leftAt = nil,
			leaving = false,
			dustAt = 0,
			gone = false,
			startAt = if only then LIVE.startAt[1] else LIVE.startAt[i],
			stanceAt = if only then -1000 else nil,
			stanceFrom = 1,
			stanceTo = if only and stance then stance.along else 1,
			stanceNow = 1,
			settled = only ~= nil,
			knockAt = nil,
			at = Vector2.zero,
			width = 0,
		})
	end

	-- Dust off a car's tyres: a few soft clouds that swell and clear, at
	-- its rear wheel (`back`: a share of its width from its middle).
	local function puff(c: Live, back: number)
		if calm then
			return
		end
		local at = UDim2.fromOffset(c.at.X, c.at.Y)
		local w = c.width
		for n = 1, LIVE.puff.count do
			local cloud = Make.image(stage, "Dust", Make.art.spot, SAND_COLOR, LIVE.puff.clear)
			cloud.AnchorPoint = Vector2.new(0.5, 0.5)
			cloud.Position = UDim2.fromOffset(at.X.Offset + w * (back - 0.06 * n), at.Y.Offset - w * 0.04 * n)
			cloud.Size = UDim2.fromOffset(w * 0.16, w * 0.1)
			cloud.ZIndex = c.holder.ZIndex
			local grow = TweenInfo.new(LIVE.puff.seconds * (0.8 + 0.2 * n), Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			local t = TweenService:Create(cloud, grow, {
				Size = UDim2.fromOffset(w * (0.4 + 0.1 * n), w * (0.2 + 0.05 * n)),
				Position = cloud.Position + UDim2.fromOffset(-w * 0.08 * n, -w * 0.03 * n),
				ImageTransparency = 1,
			})
			t:Play()
			t.Completed:Once(function()
				cloud:Destroy()
			end)
		end
	end

	-- One cloud left on the road where a pulling wheel was: it swells, drifts
	-- back and clears.
	local function dust(x: number, y: number, w: number, z: number)
		local cloud = Make.image(stage, "Dust", Make.art.spot, SAND_COLOR, LIVE.puff.clear)
		cloud.AnchorPoint = Vector2.new(0.5, 0.5)
		cloud.Position = UDim2.fromOffset(x, y)
		cloud.Size = UDim2.fromOffset(w * 0.12, w * 0.08)
		cloud.ZIndex = z
		local t = TweenService:Create(cloud, TweenInfo.new(LIVE.leave.trail.life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(w * 0.36, w * 0.2),
			Position = UDim2.fromOffset(x - w * 0.06, y - w * 0.05),
			ImageTransparency = 1,
		})
		t:Play()
		t.Completed:Once(function()
			cloud:Destroy()
		end)
	end

	-- Every frame: where each car is on its lane, how it sits, what is lit.
	-- `now` is the scene's own clock (Studio's `WelcomeRate` slows or stops it).
	local now = 0
	local taken: string? = only
	local done = only ~= nil
	local stoppedCount = 0
	-- Set once the pins and the action are built (under this in the file).
	local showAction: (() -> ())? = nil
	-- A pin comes up: it grows a little and rises into its place (`step`).
	local function showTag(tag: Tag)
		tag.root.Visible = true
		tag.shownAt = now
		if not calm then
			local rest = if tag.picked then PICK_SCALE else 1
			tag.scale.Scale = rest * PIN_FROM
			Motion.play(tag.scale, PIN_IN, { Scale = rest })
		end
	end
	local rightEdge = room.X + rightIn
	local studio = RunService:IsStudio()
	local function step(dt: number)
		local rate = if studio then player:GetAttribute("WelcomeRate") else nil
		now += dt * (if typeof(rate) == "number" then math.max(rate, 0) else 1)
		for _, w in wisps do
			local a = (w.at + now * w.speed / (room.X * 1.6)) % 1
			w.image.Position = UDim2.fromOffset(-room.X * 0.3 + room.X * 1.6 * a, room.Y * w.y + room.X * 1.6 * (a - 0.5) * 0.18)
		end
		local chosen = taken or model.chosen()
		local blend = 1 - math.exp(-dt * LIVE.ease)
		for _, c in lives do
			if c.gone then
				continue
			end
			-- Along its lane: the run in, then where it stands.
			local a = if calm then 1 else math.clamp((now - c.startAt) / LIVE.seconds, 0, 1)
			local along = LIVE.from + (1 - LIVE.from) * (1 - (1 - a) ^ 4)
			local pitch = 0
			if not calm then
				if a < 1 then
					local b = math.clamp((a - 0.45) / 0.55, 0, 1)
					pitch = LIVE.dip * b * b * (3 - 2 * b)
				else
					-- Level again: eased out of the dip, no swing past level.
					local since = (now - c.startAt - LIVE.seconds) * LIVE.dipSettle
					pitch = LIVE.dip * (1 + since) * math.exp(-since)
				end
			end
			if a >= 1 and not c.stopped then
				-- It has pulled in: dust off its tyres, its pin comes up, and
				-- with the last car the action.
				c.stopped = true
				stoppedCount += 1
				puff(c, -0.3)
				local tag = c.tag
				if tag and not taken then
					showTag(tag)
				end
				if stoppedCount == #lives and showAction and not taken then
					showAction()
				end
			end
			-- To its plate stance (or back from it to where it parked): along
			-- its lane, the nose up as it pulls and down as it brakes (the
			-- other way round backing), dust off its tyres as it stops.
			local stanceAt = c.stanceAt
			if stanceAt then
				local p = if calm then 1 else math.clamp((now - stanceAt) / LIVE.stance.seconds, 0, 1)
				local way = c.stanceTo - c.stanceFrom
				c.stanceNow = c.stanceFrom + way * p * p * (3 - 2 * p)
				along *= c.stanceNow
				local far = math.abs(way) > 0.05
				if far and p < 1 then
					pitch -= LIVE.stance.rock * math.sin(2 * math.pi * p) * math.sign(way)
				end
				if p >= 1 and not c.settled then
					c.settled = true
					if far then
						puff(c, -0.3)
					end
				end
			end
			-- A plate fitted on its bumper: the nose is pushed down and rocks back.
			local knockAt = c.knockAt
			if knockAt then
				local since = now - knockAt
				pitch += LIVE.fit.dip * math.exp(-LIVE.fit.decay * since) * math.sin(LIVE.fit.rock * since)
			end
			-- Driving off: one steady push toward the camera; the nose up as
			-- it pulls.
			local leftAt = c.leftAt
			local away = 0
			if leftAt and now >= leftAt then
				away = now - leftAt
				if not c.leaving then
					c.leaving = true
					if c.tag then
						c.tag.root.Visible = false
					end
					local heard = model.leaving
					if heard then
						task.spawn(heard, c.id, c.id == taken)
					end
				end
			end
			-- Picked: forward a little, lamps on; the others dim. A car that
			-- drives has its lamps on and is not dimmed (the nearest passes
			-- right by the camera: dimmed, it went by grey).
			local mine = chosen == c.id
			if calm then
				c.forward, c.forwardV = if mine then 1 else 0, 0
			else
				-- A spring that is just not springy: off from still, no overshoot.
				local w = LIVE.roll
				local pull = w * w * ((if mine then 1 else 0) - c.forward) - 2 * w * c.forwardV
				c.forwardV += pull * math.min(dt, 1 / 30)
				c.forward += c.forwardV * math.min(dt, 1 / 30)
			end
			c.lights += ((if mine or c.leaving then 1 else 0) - c.lights) * blend
			c.dim += ((if chosen ~= nil and not mine and not c.leaving then 1 else 0) - c.dim) * blend
			along *= 1 + LIVE.forward * c.forward
			if c.leaving then
				-- (Never quite to the camera: it is off the screen long before.)
				local run = math.min(LIVE.leave.accel * away * away / 2, c.depth * 0.97)
				along *= c.depth / (c.depth - run)
				pitch -= LIVE.leave.squat * math.sin(math.pi * math.min(away / LIVE.leave.squatSeconds, 1))
			end
			local gx = LIVE.vanish.X + (c.rest.x - LIVE.vanish.X) * along
			local gy = LIVE.vanish.Y + (c.rest.y - LIVE.vanish.Y) * along
			local w = c.rest.w * k * along
			local h = w / c.aspect
			local x, y = px + gx * k, py + gy * k
			if c.leaving then
				if x - w / 2 > rightEdge or away > 4 then
					c.gone = true
					c.holder.Visible = false
					continue
				end
				local trail = LIVE.leave.trail
				if away <= trail.seconds and now >= c.dustAt then
					c.dustAt = now + trail.every
					dust(x - w / 2 + trail.at.X * w, y - h + trail.at.Y * h, w, c.holder.ZIndex)
				end
			end
			-- As shares of the room, not pixels: a frame's pixel offset is a
			-- whole number, so a car easing to a stop crept the last of the
			-- way a pixel at a time, a stutter at the end of every arrival and
			-- of the roll forward on a pick (measured 2026-11-13: the
			-- picked car's last steps 2, 1, 1 px apart; the owner's "little
			-- jerks"). A share is not rounded.
			c.at = Vector2.new(x, y)
			c.width = w
			c.holder.Position = UDim2.fromScale(x / room.X, y / room.Y)
			c.holder.Size = UDim2.fromScale(w / room.X, h / room.Y)
			c.body.Rotation = pitch
			local shade = 1 - (1 - LIVE.shade) * c.dim
			c.image.ImageColor3 = Color3.new(shade, shade, shade)
			for n, lamp in c.lamps do
				lamp.ImageTransparency = 1 - (1 - LIVE.lamp.on) * c.lights * (if n == 1 then 1 else 0.8)
			end
			c.pool.ImageTransparency = 1 - (1 - LIVE.pool.on) * c.lights
			-- Its pin rides on its roof, as a share as the car is: in whole
			-- pixels (to keep its words sharp, which under the screen's own
			-- scale they were not anyway) it stepped while the car glided.
			local tag = c.tag
			if tag and tag.root.Visible then
				local q = math.clamp((now - tag.shownAt) / PIN_IN.seconds, 0, 1)
				local rise = if calm then 0 else PIN_RISE * (1 - q) ^ 5
				tag.root.Position = UDim2.fromScale((x - w / 2 + c.roof.X * w) / room.X, (y - h + c.roof.Y * h + rise) / room.Y)
			end
		end
	end

	------------------------------------------------------------------
	-- The title: a block hanging from the screen's top, from Roblox's
	-- buttons to near the far edge.
	------------------------------------------------------------------
	local rowLeft = TopBar.rowLeft()
	local titleX = if rowLeft then math.max((rowLeft - model.safe.AbsolutePosition.X) / s, 10) else 10
	local titleFoot = math.floor(room.Y * SIZE.title)
	-- Its top is off the screen, so only its foot's corners show.
	local over = 14
	local titleH = titleFoot + topIn + over
	local titleW = math.floor(room.X * (1 - SIZE.titleRight) - titleX)
	local title = Make.slant(root, "Title", titleH, Theme.color.block, Theme.alpha.block, true)
	title.Position = UDim2.fromOffset(titleX, -topIn - over)
	title.Size = UDim2.fromOffset(titleW, titleH)
	local titleLean = Make.lean(titleH)
	-- Its words: level with Roblox's buttons, or in the block's middle
	-- where there are none.
	local inset = GuiService:GetGuiInset().Y
	local middle = if inset > 0 then inset * (0.5 + TOP_ROW_DROP) / s - topIn else titleFoot / 2
	local en, ar = Loc.both("welcome.cars.title")
	local inner = titleW - 2 * titleLean - 20
	local row = Make.frame(root, "TitleRow")
	row.Position = UDim2.fromOffset(titleX + titleLean + 10, middle - titleFoot / 2)
	row.Size = UDim2.fromOffset(inner, titleFoot)
	local rowList = Make.list(row, false, 10)
	rowList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	-- The concept's title is a warm cream, not the plain light of a label.
	local cream = Theme.color.text:Lerp(Theme.color.gold, 0.4)
	-- The way back, while there is one (`backable`): the menus' ‹ before the
	-- words, and a tap anywhere on the block, as on every menu's title
	-- (Chrome.title; the owner, 2026-11-13, of the plate step: "include a
	-- back button here").
	local backMark = Make.text(row, "Back", "‹", Theme.type.hero, Theme.color.textDim)
	backMark.AutomaticSize = Enum.AutomaticSize.X
	backMark.Size = UDim2.fromOffset(0, titleFoot)
	backMark.TextTruncate = Enum.TextTruncate.None
	backMark.LayoutOrder = 0
	backMark.Visible = false
	-- The glyph sits low in its line: lifted to the words' middle (Chrome's).
	Make.pad(backMark, 0, 6, 6, 0)
	local backHit = Instance.new("TextButton")
	backHit.Name = "BackHit"
	backHit.AutoButtonColor = false
	backHit.BackgroundTransparency = 1
	backHit.Text = ""
	backHit.Size = UDim2.fromScale(1, 1)
	backHit.ZIndex = 5
	backHit.Visible = false
	backHit.Parent = title
	local onBack: (() -> ())? = nil
	backHit.Activated:Connect(function()
		local f = onBack
		if f then
			f()
		end
	end)
	Hover.watch(backHit, function(over: boolean)
		backMark.TextColor3 = if over then Theme.color.text else Theme.color.textDim
	end)
	local words = Make.text(row, "Words", en, Theme.type.hero, cream)
	words.AutomaticSize = Enum.AutomaticSize.X
	words.Size = UDim2.fromOffset(0, titleFoot)
	words.TextTruncate = Enum.TextTruncate.None
	words.LayoutOrder = 1
	local wordsAr = Make.text(row, "WordsAr", ar, Theme.type.arabic, Theme.color.gold)
	wordsAr.AutomaticSize = Enum.AutomaticSize.X
	wordsAr.Size = UDim2.fromOffset(0, titleFoot)
	wordsAr.TextTruncate = Enum.TextTruncate.None
	wordsAr.LayoutOrder = 2
	local function say(text: string, arabic: string)
		-- As large as the block's height takes, or as fits its width with
		-- the Arabic beside it.
		local letters = math.max(utf8.len(text) :: number, 1) + math.max(utf8.len(arabic) :: number, 0) * 0.45 + 1 + (if backMark.Visible then 2 else 0)
		local size = math.min(math.floor(titleFoot * 0.52), math.floor(inner / (letters * EM)))
		words.Text = text
		words.TextSize = size
		-- The glyph is small for its size in this face: half as large again
		-- as the words, so it reads as the way back (at the words' size it
		-- was a speck beside them, seen in the emulator 2026-11-13).
		backMark.TextSize = math.floor(size * BACK_SIZE)
		wordsAr.Text = arabic
		wordsAr.TextSize = math.max(11, math.floor(size * 0.45))
		wordsAr.Visible = arabic ~= ""
	end
	say(en, ar)

	------------------------------------------------------------------
	-- A pin over each car's roof.
	------------------------------------------------------------------
	local tags: { Tag } = {}
	local tagH = math.floor(room.Y * SIZE.tagH)
	local stemH = math.floor(room.Y * SIZE.stem)
	local lean = Make.lean(tagH)
	local nameSize = math.floor(tagH * 0.58)
	local chipH = math.floor(tagH * 0.46)
	local chipW = math.floor(chipH * 2.1)
	-- How wide these words are at this size.
	local function wide(text: string, font: Font, size: number): number
		local ask = Instance.new("GetTextBoundsParams")
		ask.Text = text
		ask.Font = font
		ask.Size = size
		ask.Width = 4000
		local ok, bounds = pcall(function(): Vector2
			return TextService:GetTextBoundsAsync(ask)
		end)
		return if ok then bounds.X else (utf8.len(text) or #text) * size * PIN_EM
	end
	local function hit(parent: GuiObject, name: string, position: UDim2, size: UDim2, id: string, tag: Tag?): TextButton
		local b = Instance.new("TextButton")
		b.Name = name
		b.AutoButtonColor = false
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Position = position
		b.Size = size
		b.ZIndex = 5
		b.Parent = parent
		b.Activated:Connect(function()
			if not done then
				model.pick(id)
			end
		end)
		if tag then
			local function press(down: boolean)
				local rest = if tag.picked then PICK_SCALE else 1
				Motion.play(tag.scale, if down then Theme.motion.pressDown else Theme.motion.pressUp, { Scale = if down then rest * Theme.pressScale else rest })
			end
			b.MouseButton1Down:Connect(function()
				press(true)
			end)
			b.MouseButton1Up:Connect(function()
				press(false)
			end)
			b.MouseLeave:Connect(function()
				press(false)
			end)
		end
		return b
	end
	for i, car in model.cars do
		local box, live = SCENE.cars[i], lives[i]
		-- (A car alone is the player's already: nothing to pick.)
		if not box or not live or only then
			break
		end
		-- The car itself.
		hit(root, "Car_" .. car.id, UDim2.fromOffset(px + box.Min.X * k, py + box.Min.Y * k), UDim2.fromOffset(box.Width * k, box.Height * k), car.id, nil)

		local label = string.upper(car.name)
		local nameW = math.ceil(wide(label, Theme.type.hero.font, nameSize)) + 4
		-- The name alone: its drive chip is hidden (the owner, 2026-12-16: "remove the fwd awd rwd tags everywhere"), and
		-- the tag ends past the name as it started before it.
		local tw = nameW + 2 * lean + 18
		-- Its foot is the point on the roof: `step` moves it there, and it
		-- steps out about that point.
		local tag = Make.frame(root, "Plate_" .. car.id)
		tag.AnchorPoint = Vector2.new(0.5, 1)
		tag.Size = UDim2.fromOffset(tw, tagH + stemH)
		tag.Visible = false
		local scale = Make.scale(tag)
		local stem = Make.frame(tag, "Stem", Theme.color.block)
		stem.AnchorPoint = Vector2.new(0.5, 0)
		stem.Position = UDim2.new(0.5, 0, 0, tagH - 1)
		stem.Size = UDim2.fromOffset(2, stemH + 1)
		local dot = Make.frame(tag, "Dot", Theme.color.block)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5, 1)
		dot.Size = UDim2.fromOffset(6, 6)
		Make.corner(dot, 3)
		-- Solid to its foot (not Make.slant's smoked glass: over the bright
		-- road a block's lower half let the road through, and its words with
		-- it; seen in the emulator, 2026-11-12).
		local tagBack = Make.image(tag, "Back", "", Theme.color.block, Theme.alpha.block)
		Make.shape(tagBack, tagH, true)
		tagBack.Size = UDim2.fromOffset(tw, tagH)
		-- A gold hairline along its top edge (the concept's resting pins).
		local rim = Make.frame(tag, "Rim", Theme.color.gold, 0.35)
		rim.Position = UDim2.fromOffset(lean + 3, 0)
		rim.Size = UDim2.fromOffset(tw - lean - 8, 1)
		local name = Make.text(tag, "Name", label, Theme.type.hero, cream)
		name.TextSize = nameSize
		name.Position = UDim2.fromOffset(lean + 9, 0)
		name.Size = UDim2.fromOffset(nameW, tagH)
		name.TextTruncate = Enum.TextTruncate.None
		local chip = Make.slant(tag, "Drive", chipH, Theme.color.gold, 0, true)
		chip.AnchorPoint = Vector2.new(1, 0.5)
		chip.Position = UDim2.fromOffset(tw - lean - 7, math.floor(tagH * 0.54))
		chip.Size = UDim2.fromOffset(chipW, chipH)
		local chipText = Make.text(tag, "DriveText", car.drive, Theme.type.label, Theme.color.goldInk)
		chipText.TextSize = math.max(9, math.floor(chipH * 0.68))
		chipText.AnchorPoint = Vector2.new(1, 0.5)
		chipText.Position = chip.Position
		chipText.Size = chip.Size
		chipText.TextXAlignment = Enum.TextXAlignment.Center
		chip.Visible = false
		chipText.Visible = false
		local t: Tag = { id = car.id, root = tag, back = tagBack, rim = rim, stem = stem, dot = dot, name = name, chip = chip, chipText = chipText, scale = scale, picked = false, shownAt = -1000 }
		table.insert(tags, t)
		live.tag = t
		-- A finger's worth, whatever the block's size.
		hit(tag, "Hit_" .. car.id, UDim2.fromOffset(-6, math.min(0, tagH + stemH - 44)), UDim2.new(1, 12, 0, math.max(44, tagH + stemH)), car.id, t)
	end

	------------------------------------------------------------------
	-- The action, and over it a line for what went wrong.
	------------------------------------------------------------------
	local aw, ah = math.floor(room.X * SIZE.actionW), math.floor(room.Y * SIZE.actionH)
	local ax = math.floor(room.X * (1 - SIZE.marginX)) - aw
	local ay = math.floor(room.Y * (1 - SIZE.marginY)) - ah
	local names: { [string]: string } = {}
	local longest = 4
	for _, car in model.cars do
		names[car.id] = string.upper(car.name)
		longest = math.max(longest, utf8.len(car.name) :: number)
	end
	local action = Button.new(root, {
		text = "",
		kind = "primary",
		width = aw,
		height = ah,
		style = {
			font = Theme.type.button.font,
			-- DRIVE and the longest name fit.
			size = math.min(math.floor(ah * 0.5), math.floor((aw - 2 * Make.lean(ah) - 16) / ((longest + 6) * EM))),
		},
		sound = "",
		round = true,
		raised = true,
		onActivated = model.act,
	})
	action.root.Name = "Action"
	action.root.Position = UDim2.fromOffset(ax, ay)
	-- It comes up once the last car has pulled in (`step`).
	action.root.Visible = false
	showAction = function()
		if action.root.Visible then
			return
		end
		action.root.Visible = true
		if not calm then
			action.root.Position = UDim2.fromOffset(ax, ay + ACTION_RISE)
			TweenService:Create(action.root, ACTION_IN, { Position = UDim2.fromOffset(ax, ay) }):Play()
		end
	end
	local note = Make.text(root, "Note", "", Theme.type.label, Theme.color.error)
	note.AnchorPoint = Vector2.new(1, 1)
	note.Position = UDim2.fromOffset(ax + aw, ay - 6)
	note.Size = UDim2.fromOffset(math.floor(room.X * 0.6), 18)
	note.TextXAlignment = Enum.TextXAlignment.Right
	note.TextTruncate = Enum.TextTruncate.None

	local skipNow = model.skip
	if skipNow then
		local skip = Instance.new("TextButton")
		skip.Name = "StudioSkip"
		skip.AutoButtonColor = false
		skip.BorderSizePixel = 0
		skip.BackgroundColor3 = Theme.color.block
		skip.BackgroundTransparency = 0.2
		skip.AnchorPoint = Vector2.new(0, 1)
		skip.Position = UDim2.fromOffset(10, room.Y - 10)
		skip.Size = UDim2.fromOffset(110, 26)
		skip.Text = "SKIP (STUDIO)"
		skip.TextSize = 11
		skip.TextColor3 = Theme.color.textDim
		skip.FontFace = Theme.type.label.font
		Make.corner(skip, Theme.radius.sm)
		skip.Parent = root
		skip.Activated:Connect(skipNow)
	end

	-- The way back as a block of its own (`backLook` "corner"): under
	-- Roblox's buttons, at the screen's left, below the title's foot.
	local cornerH = math.floor(room.Y * SIZE.backH)
	local cornerText = "‹  BACK"
	local cornerSize = math.floor(cornerH * 0.5)
	local corner = Button.new(root, {
		text = cornerText,
		kind = "block",
		width = math.ceil(wide(cornerText, Theme.type.button.font, cornerSize)) + 2 * Make.lean(cornerH) + 24,
		height = cornerH,
		style = { font = Theme.type.button.font, size = cornerSize },
		round = true,
		onActivated = function()
			local f = onBack
			if f then
				f()
			end
		end,
	})
	corner.root.Name = "Back"
	corner.root.Position = UDim2.fromOffset(math.floor(room.X * SIZE.marginX), titleFoot + math.floor(room.Y * SIZE.backGap))
	corner.root.Visible = false
	corner.root.ZIndex = 6
	-- Shows the way back where `backLook` says (nil: nowhere).
	local function placeBack()
		local look = WelcomeCars.backLook()
		local on = onBack ~= nil
		local inTitle = on and look == "title"
		local inCorner = on and look == "corner"
		if corner.root.Visible ~= inCorner then
			corner.root.Visible = inCorner
			if inCorner and not calm then
				local home = corner.root.Position
				corner.root.Position = home + UDim2.fromOffset(0, -ACTION_RISE)
				TweenService:Create(corner.root, ACTION_IN, { Position = home }):Play()
			end
		end
		backHit.Visible = inTitle
		if backMark.Visible ~= inTitle then
			backMark.Visible = inTitle
			say(words.Text, wordsAr.Text)
		end
	end
	player:GetAttributeChangedSignal(WelcomeCars.BACK_ATTRIBUTE):Connect(placeBack)
	-- Studio only: a chip beside SKIP walks the places (inside a frame of
	-- its own: `won` stills the root's own buttons).
	if studio then
		local box = Make.frame(root, "StudioBackLook")
		box.Position = UDim2.fromOffset(128, room.Y - 36)
		box.Size = UDim2.fromOffset(130, 26)
		local chip = Instance.new("TextButton")
		chip.Name = "Chip"
		chip.AutoButtonColor = false
		chip.BorderSizePixel = 0
		chip.BackgroundColor3 = Theme.color.block
		chip.BackgroundTransparency = 0.2
		chip.Size = UDim2.fromScale(1, 1)
		chip.TextSize = 11
		chip.TextColor3 = Theme.color.textDim
		chip.FontFace = Theme.type.label.font
		Make.corner(chip, Theme.radius.sm)
		chip.Parent = box
		local function label()
			chip.Text = "BACK: " .. string.upper(WelcomeCars.backLook())
		end
		label()
		player:GetAttributeChangedSignal(WelcomeCars.BACK_ATTRIBUTE):Connect(label)
		chip.Activated:Connect(function()
			local looks = WelcomeCars.BACK_LOOKS
			local at = table.find(looks, WelcomeCars.backLook()) or 1
			player:SetAttribute(WelcomeCars.BACK_ATTRIBUTE, looks[at % #looks + 1])
		end)
	end

	local function paint(working: boolean, line: string)
		if done then
			return
		end
		local chosen = model.chosen()
		for _, t in tags do
			local on = t.id == chosen
			t.back.ImageColor3 = if on then Theme.color.text else Theme.color.block
			t.rim.Visible = not on
			t.stem.BackgroundColor3 = t.back.ImageColor3
			t.dot.BackgroundColor3 = t.back.ImageColor3
			t.name.TextColor3 = if on then Theme.color.ink else cream
			t.chip.ImageColor3 = if on then Theme.color.ink else Theme.color.gold
			t.chipText.TextColor3 = if on then Theme.color.text else Theme.color.goldInk
			if on ~= t.picked then
				t.picked = on
				Motion.play(t.scale, PIN_PICK, { Scale = if on then PICK_SCALE else 1 })
			end
		end
		local name = if chosen then names[chosen] else nil
		if working then
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText("…")
		elseif name then
			action.setKind("primary")
			action.setEnabled(true)
			action.setText(Loc.t("welcome.cars.drive", { name = name }, `DRIVE {name}`))
		else
			action.setKind("secondary")
			action.setEnabled(false)
			action.setText(Loc.t("welcome.cars.pick", nil, "PICK A CAR"))
		end
		note.Text = line
	end
	paint(false, "")

	-- Everything is built: the scene runs.
	step(0)
	local stepping = RunService.RenderStepped:Connect(step)
	gui.Destroying:Once(function()
		stepping:Disconnect()
	end)

	-- How long a car that sets off now is on the screen: until its near
	-- (left) edge has passed the screen's right.
	local function clearSeconds(c: Live): number
		local reach = (rightEdge - px - LIVE.vanish.X * k) / (k * (c.rest.x - LIVE.vanish.X - c.rest.w / 2))
		local grow = math.max(reach / (1 + LIVE.forward * c.forward), 1)
		return math.sqrt(2 * c.depth * (1 - 1 / grow) / LIVE.leave.accel)
	end

	return {
		gui = gui,
		room = room,
		paint = paint,
		say = say,
		won = function(id: string, text: string, arabic: string, stay: boolean?)
			done = true
			say(text, arabic)
			taken = id
			action.root.Visible = false
			note.Text = ""
			for _, c in root:GetChildren() do
				if c:IsA("TextButton") then
					c.Active = false
					-- (Studio's SKIP goes; the cars' are clear.)
					c.Visible = c.BackgroundTransparency == 1
				end
			end
			local leave = LIVE.leave
			if calm then
				-- Nothing drives: the others are gone, the player's stands.
				for _, c in lives do
					if c.id ~= id then
						c.gone = true
						c.holder.Visible = false
						if c.tag then
							c.tag.root.Visible = false
						end
					end
				end
				if not stay then
					task.wait(leave.calmHold)
				end
				return
			end
			-- The others pull away, the nearest first (its lane is the
			-- clearest); then the player's own, and the dark behind it.
			local at, clear = now, now
			local own: Live? = nil
			for _, c in lives do
				if c.id == id then
					own = c
				else
					c.leftAt = at
					if c.tag then
						c.tag.root.Visible = false
					end
					clear = math.max(clear, at + clearSeconds(c))
					at += leave.gap
				end
			end
			if stay then
				-- It stands for its plate: only the others go.
				while now < clear and gui.Parent do
					RunService.RenderStepped:Wait()
				end
				return
			end
			local dark = clear + leave.stand
			if own and leave.own then
				own.leftAt = clear + leave.beat
				dark = clear + leave.beat + leave.coverAfter
			end
			while now < dark and gui.Parent do
				RunService.RenderStepped:Wait()
			end
		end,
		plates = function(id: string, beside: number?): Stage
			local own: Live? = nil
			for _, c in lives do
				if c.id == id then
					own = c
				end
			end
			assert(own, "the scene has no such car")
			local mine: Live = own
			local stance = SCENE.stance[mine.slot]
			assert(stance, "the car has no plate stance")
			if mine.tag then
				mine.tag.root.Visible = false
			end
			-- Where along its lane the car and the pane beside it are centred:
			-- its middle on the screen is a straight line in how far along it
			-- is (`step`), so that is found at once. (The owner, 2026-11-13, of
			-- the far car's plate step, the pane against the screen's left and
			-- the car's nose cut by its right: "make sure this is somehow a
			-- little more centered".)
			local to = stance.along
			local nudge = if beside then (stance.nudge or 0) * room.X else 0
			if beside then
				local centre = (room.X + (if stance.side == "left" then beside else -beside)) / 2
				-- (It is the picked car: rolled its `forward` further.)
				local reach = (1 + LIVE.forward) * (mine.rest.x - LIVE.vanish.X)
				centre += nudge
				to = math.clamp(((centre - px) / k - LIVE.vanish.X) / reach, SCENE.alongLimit.min, SCENE.alongLimit.max)
			end
			if mine.stanceAt and mine.stanceAt < 0 then
				-- Alone, it arrives there: it has not set off yet.
				mine.stanceTo = to
			else
				mine.stanceAt = now
				mine.stanceFrom = mine.stanceNow
				mine.stanceTo = to
				mine.settled = false
			end
			if calm then
				mine.empty.BackgroundTransparency = SCENE.holder.alpha
			else
				TweenService:Create(mine.empty, TweenInfo.new(SCENE.holder.seconds), { BackgroundTransparency = SCENE.holder.alpha }):Play()
			end
			while gui.Parent and not (mine.stopped and mine.settled) do
				RunService.RenderStepped:Wait()
			end
			local at, width = mine.at, mine.width
			return {
				root = root,
				room = room,
				side = stance.side,
				-- (Where the pane keeps clear of: the car's box before its nudge.)
				left = at.X - width / 2 - nudge,
				right = at.X + width / 2 - nudge,
				holder = function(): (Vector2, Vector2, number)
					local p = mine.plate
					local middle = (p.AbsolutePosition + p.AbsoluteSize / 2 - root.AbsolutePosition) / s
					return middle, p.AbsoluteSize / s, p.Rotation
				end,
				shape = function(aspect: number)
					local p = mine.plate
					-- As wide as the holder and `plateGrow` more; its height
					-- follows from the plate's shape.
					p.Size = UDim2.fromScale(p.Size.X.Scale * SCENE.plateGrow, 1)
					local keep = Instance.new("UIAspectRatioConstraint")
					keep.AspectRatio = aspect
					keep.DominantAxis = Enum.DominantAxis.Width
					keep.Parent = p
				end,
				wear = function(draw: (into: Frame) -> ())
					draw(mine.plate)
					mine.plate.Visible = true
					mine.empty.Visible = false
					if not calm then
						mine.knockAt = now
					end
				end,
				leave = function()
					if calm or not LIVE.leave.own then
						task.wait(LIVE.leave.stand)
						return
					end
					mine.leftAt = now
					local dark = now + LIVE.leave.coverAfter
					while now < dark and gui.Parent do
						RunService.RenderStepped:Wait()
					end
				end,
			}
		end,
		backable = function(f: (() -> ())?)
			onBack = f
			placeBack()
		end,
		reopen = function()
			local was = taken
			done = false
			taken = nil
			say(en, ar)
			note.Text = ""
			-- What `won` stilled: the cars' taps and Studio's SKIP.
			for _, c in root:GetChildren() do
				if c:IsA("TextButton") then
					c.Active = true
					c.Visible = true
				end
			end
			-- The others come back up the road as they first came, one after
			-- the other; the player's backs to where it parked, its pin with it.
			local at = now
			for _, c in lives do
				if c.id == was then
					c.stanceAt = now
					c.stanceFrom = c.stanceNow
					c.stanceTo = 1
					c.settled = false
					if calm then
						c.empty.BackgroundTransparency = 1
					else
						TweenService:Create(c.empty, TweenInfo.new(SCENE.holder.seconds), { BackgroundTransparency = 1 }):Play()
					end
					if c.tag then
						showTag(c.tag)
					end
				elseif c.gone or c.leaving then
					c.gone = false
					c.leaving = false
					c.leftAt = nil
					c.holder.Visible = true
					c.startAt = at
					at += LIVE.startAt[2] - LIVE.startAt[1]
					if c.stopped then
						c.stopped = false
						stoppedCount -= 1
					end
					c.dustAt = 0
					c.forward, c.forwardV, c.lights = 0, 0, 0
				end
			end
		end,
		cover = function(): number
			local dark = Make.frame(gui, "Dark", Color3.new(0, 0, 0), 1)
			dark.Size = UDim2.fromScale(1, 1)
			dark.ZIndex = 20
			if Motion.calm() then
				dark.BackgroundTransparency = 0
				return 0
			end
			TweenService:Create(dark, COVER, { BackgroundTransparency = 0 }):Play()
			return COVER.Time
		end,
		destroy = function()
			gui:Destroy()
		end,
	}
end

return WelcomeCars
