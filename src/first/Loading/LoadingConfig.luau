--!strict
-- The loading screen's numbers (ReplicatedFirst; what it is: init.client).
--
-- The owner, 2027-01-02: "it looks like we load right into the game i never
-- see the loading screen on my phone? but when in game some things spawn in
-- later ... preload some important stuff in the loading screen ... a) still
-- doesnt take that long (like ~5-7 seconds) and b) looks really
-- cool/asthetic".
local LoadingConfig = {}

-- Seconds from its first frame. It never lifts before `least`, so it is seen
-- on a fast machine too; from `most` on it waits only for the essentials.
LoadingConfig.least = 4.8
-- Of those, this many were really drawn: a phone can stand still for seconds
-- while the place arrives, and a screen nobody saw move is not a screen. A
-- frame counts for no more than `frame`; not waited for past `seenBy`.
LoadingConfig.seen = 2.2
LoadingConfig.frame = 0.4
LoadingConfig.seenBy = 8
LoadingConfig.most = 6.2
-- A slow phone can spend all of that downloading the place. What is fetched
-- behind the screen starts when the client does, so it gets this long after
-- that whatever the clock says.
LoadingConfig.afterClient = 2
-- And never longer than this, essentials or not: a menu that answers late is
-- better than a picture for ever.
LoadingConfig.longest = 40

-- What it waits for, and the share of the marks each lays. `must`: without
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

-- The last of the marks, once everything is in, and the lift.
LoadingConfig.finishSeconds = 0.35
LoadingConfig.liftSeconds = 0.6

-- The painting: TODAY's (client UI/Make.art.todayScene, the Kamri sliding at
-- dusk), which was on Roblox already. 1024 wide, so a big desktop shows it a
-- little soft.
LoadingConfig.picture = "rbxassetid://92500305848133"
LoadingConfig.pictureSize = Vector2.new(1024, 434)
-- The car's middle on it (shares), and where on the screen it goes when the
-- screen is narrower than the painting.
LoadingConfig.subject = Vector2.new(0.62, 0.55)
LoadingConfig.subjectAt = 0.6
-- One slow push towards the car for as long as it is up: this much bigger
-- after pushSeconds. Still under Reduce Motion.
LoadingConfig.push = 0.09
LoadingConfig.pushSeconds = 9

-- The marks: two tyres' lines swinging across the road, as a car thrown from
-- side to side lays them. Shares of the screen's height; `swings` whole
-- swings across, the back tyre `lag` of one behind, so they cross.
LoadingConfig.marks = {
	y = 0.918,
	swing = 0.031,
	swings = 2.5,
	lag = 0.17,
	thick = 0.0105,
	points = 72, -- across the screen (a Path2D holds 100)
}

return LoadingConfig
