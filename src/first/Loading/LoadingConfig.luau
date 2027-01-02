--!strict
-- The loading screen's numbers (ReplicatedFirst; what it is: init.client).
--
-- The owner, 2027-01-02: "it looks like we load right into the game i never
-- see the loading screen on my phone? but when in game some things spawn in
-- later ... preload some important stuff in the loading screen ... a) still
-- doesnt take that long (like ~5-7 seconds) and b) looks really
-- cool/asthetic".
local LoadingConfig = {}

-- Then, the same day: "the loading screen is taking a while right now ...
-- use the screen basically as a small buffer to preload the most important
-- things ... spawn area, car menu, skyline maybe and inital road piece and
-- then some of the shop. the other parts can load in within a couple secconds
-- of us joinning". So it waits for what can be seen or pressed at the spawn
-- and for nothing else; the server builds the far scenery once it has lifted
-- (WorldConfig.build.holdSeconds).

-- Seconds from its first frame. It never lifts before `least`, so it is seen
-- on a fast machine too (4.8 until then); from `most` on (6.2) it waits only
-- for the essentials.
LoadingConfig.least = 2.6
-- Of those, this many were really drawn: a phone can stand still for seconds
-- while the place arrives, and a screen nobody saw move is not a screen. A
-- frame counts for no more than `frame`; not waited for past `seenBy`.
LoadingConfig.seen = 1.6
LoadingConfig.frame = 0.4
LoadingConfig.seenBy = 5
LoadingConfig.most = 4.5
-- A slow phone can spend all of that downloading the place. What is fetched
-- behind the screen starts when the client does, so it gets this long after
-- that whatever the clock says (2 until then).
LoadingConfig.afterClient = 1
-- And never longer than this, essentials or not: a menu that answers late is
-- better than a picture for ever.
LoadingConfig.longest = 20

-- What it waits for, and the share of the way each is. `must`: without
-- these there is nothing under the screen to play. The rest is waited for
-- until `most`, and arrives by itself after that.
LoadingConfig.steps = {
	{ id = "game", share = 0.15 }, -- the place is here (DataModel.Loaded)
	{ id = "world", share = 0.1, must = true }, -- road, rest stop, garage (WorldReady)
	{ id = "client", share = 0.2, must = true }, -- our scripts are running
	{ id = "pictures", share = 0.15 }, -- what the first screen draws
	{ id = "car", share = 0.15 }, -- the meshes of the car about to be driven
	{ id = "place", share = 0.1 }, -- the spawn's own meshes and textures
	{ id = "horizon", share = 0.15 }, -- far dunes and Riyadh's skyline
} :: { { id: string, share: number, must: boolean? } }

-- The lift: the picture fades to what has come up under it.
LoadingConfig.liftSeconds = 0.6

-- Which looks (Looks/) a join picks from, by chance. The owner, 2027-01-02, of
-- eight concepts: "implement 2 and 8 in game". One name here is that one
-- always; "Painting" is the screen before them.
LoadingConfig.looks = { "LastLight", "OldClip" }
-- How long the LOADING button (client LoadingPreview) plays one over the game,
-- before it lifts.
LoadingConfig.replaySeconds = 5

-- Each look's own light as plain colour, top to bottom, until its first
-- picture has come.
LoadingConfig.dusk = {
	LastLight = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#8A6A76")),
		ColorSequenceKeypoint.new(0.6, Color3.fromHex("#C98A5E")),
		ColorSequenceKeypoint.new(0.68, Color3.fromHex("#5A4235")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#2A221F")),
	}),
	OldClip = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#4A3A40")),
		ColorSequenceKeypoint.new(0.32, Color3.fromHex("#8A5A3A")),
		ColorSequenceKeypoint.new(0.4, Color3.fromHex("#3E2A20")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#2A1C16")),
	}),
	Painting = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("#2A1B4A")),
		ColorSequenceKeypoint.new(0.38, Color3.fromHex("#8A3F63")),
		ColorSequenceKeypoint.new(0.54, Color3.fromHex("#D9774A")),
		ColorSequenceKeypoint.new(0.6, Color3.fromHex("#3A2730")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("#140F18")),
	}),
} :: { [string]: ColorSequence }

-- Last light. Places are pixels on the pictures at `size`; they were made at
-- that and are on Roblox 1024 wide (tools/concepts/loading_jobs.json,
-- assets/generated/ui/loading/final).
LoadingConfig.lastLight = {
	size = Vector2.new(1376, 768),
	day = "rbxassetid://103535416460093",
	night = "rbxassetid://118264773725220",
	front = "rbxassetid://103536526519608", -- lamp posts and city, cut out of `day`
	frontAt = Vector2.new(290, 60),
	frontSize = Vector2.new(870, 445),
	glow = "rbxassetid://79504697373101", -- UI/Make.art.glow
	horizon = 505,
	anchor = 0.72, -- which part a wide screen keeps: 0 the sky, 1 the road
	-- The sun: between the two towers, from `sunFrom` down to `sunTo`, where
	-- it is all under the horizon.
	sunX = 724,
	sunFrom = 300,
	sunTo = 582,
	sunRadius = 54,
	glowRadius = 430,
	glowAmount = 0.6,
	nightFrom = 0.5, -- the share at which the night starts to come up
	titleY = 0.15,
	pace = 5, -- s, sunset to night, if nothing else moves it on
}

-- The old clip.
LoadingConfig.oldClip = {
	size = Vector2.new(1376, 768),
	far = "rbxassetid://72718157107113",
	farSoft = "rbxassetid://76414778475048",
	near = "rbxassetid://137479852964728",
	nearSoft = "rbxassetid://108348285271056",
	-- The car on each, and how high on the screen it is held.
	farFocus = Vector2.new(693, 402),
	nearFocus = Vector2.new(688, 404),
	middle = 0.51,
	farZoom = 4.6, -- how close it gets before the near shot has taken over
	hand = 5, -- px at a screen 636 high: how unsteady it is held
	font = "rbxasset://fonts/families/RobotoMono.json",
	pace = 5,
}

-- The painting: TODAY's (client UI/Make.art.todayScene, the Kamri sliding at
-- dusk). 1024 wide, so a big desktop shows it a little soft.
LoadingConfig.painting = {
	picture = "rbxassetid://92500305848133",
	pictureSize = Vector2.new(1024, 434),
	-- The car's middle on it (shares), and where on the screen it goes when
	-- the screen is narrower than the painting.
	subject = Vector2.new(0.62, 0.55),
	subjectAt = 0.6,
	-- One slow push towards the car for as long as it is up: this much bigger
	-- after pushSeconds. Still under Reduce Motion.
	push = 0.09,
	pushSeconds = 9,
	-- The marks: two tyres' lines swinging across the road, as a car thrown
	-- from side to side lays them. Shares of the screen's height; `swings`
	-- whole swings across, the back tyre `lag` of one behind, so they cross.
	marks = {
		y = 0.918,
		swing = 0.031,
		swings = 2.5,
		lag = 0.17,
		thick = 0.0105,
		points = 72, -- across the screen (a Path2D holds 100)
	},
}

-- Fetched from the first moment, right after the painting, while the place
-- itself is still arriving: what stands under this screen when it lifts for a
-- new player, the car pick's road and three cars (client UI/Make.art
-- .welcomeBg*, .welcomeCars; in Studio FirstLoad says so if the two differ).
-- Until 2027-01-02 they were asked for once all our scripts ran.
LoadingConfig.early = {
	"rbxassetid://114959496240262",
	"rbxassetid://76744432018239",
	"rbxassetid://117270272110990",
	"rbxassetid://121641671572192",
	"rbxassetid://118283225819925",
	"rbxassetid://109743661084389",
	"rbxassetid://120800390432570",
	"rbxassetid://78113208194883",
}

return LoadingConfig
