--!strict
-- What is loaded before it is asked for, and how gently (client Ahead).
-- The owner, 2026-12-23: "sometimes there seems to be some loading issues
-- with the showroom for the passes ... find some way for them to load
-- before i click it first ... optimize the preloading of each thing so that
-- it doesnt happen for too long at the loading and is spaced out so nothing
-- lags". Only the first few things hold the loading screen, and not for
-- long; the rest runs behind the game.
local PreloadConfig = {}

-- Behind the loading screen (client FirstLoad; the screen: src/first), as
-- fast as it goes: this many of the player's own cars, the newest first (a
-- new player's three starters), and the spawn's own folders in the World.
-- `profileSeconds`: how long it waits to know which player it is.
PreloadConfig.firstCars = 3
PreloadConfig.firstPlaces = { "Meet", "Garage", "Lamps" }
PreloadConfig.profileSeconds = 8
-- Everything else after that: this long between FirstLoad's last and the
-- first thing of the queue (3 s after the world was up until 2027-01-02, when
-- nothing went before it).
PreloadConfig.startSeconds = 1
-- Between one thing and the next (a car, a set of pictures).
PreloadConfig.gapSeconds = 0.4
-- Meshes fetched at a time for a car nobody has asked for yet. Measured in
-- Studio 2026-12-23: a mesh takes about half a second whatever the number,
-- and no number up to 16 costs a frame, so this is about sharing a phone's
-- connection. A car that IS asked for fetches all of its own at once.
PreloadConfig.meshesAtOnce = 6
-- Pictures fetched at a time.
PreloadConfig.picturesAtOnce = 4
-- It waits while the frames are slower than this (seconds, smoothed), or
-- while the game itself is waiting for more than `queue` other things; but
-- never longer than `waitSeconds` for one step, or a slow phone would never
-- have anything ready.
PreloadConfig.slowFrame = 0.045
PreloadConfig.queue = 30
PreloadConfig.waitSeconds = 3
-- The same for the likeliest first taps (the packs, the dealership's room),
-- which are few: with 3 the packs' pictures took 31 s to come in while the
-- world was still being built round a player who had just joined.
PreloadConfig.firstWaitSeconds = 0.5
-- One thing that has not come after this long is left for its own opening.
PreloadConfig.jobSeconds = 60
-- On a phone the cars of the dealership past the first few stop being
-- fetched ahead once the game uses this much memory (MB). The one that is
-- tapped always loads, and its neighbours after it.
PreloadConfig.touchMemoryMb = 1500

-- The black between places: it lifts when the room and the car are drawn,
-- or after `settleSeconds` whatever is still missing. `stallSeconds`: with
-- nothing on its way and nothing new for this long, there is nothing to
-- wait for (a picture the camera cannot see is never fetched).
PreloadConfig.settleSeconds = 2.5
PreloadConfig.stallSeconds = 0.4
-- How long a view, or a car out in the world, waits for a car's meshes before
-- it is built without the ones that will not come (30 until 2026-12-23: half a
-- minute of black).
PreloadConfig.viewMeshSeconds = 10
-- Those are asked for again after this long, and the body built whole when they
-- come (client LateBody). A picture of a car short of one is not taken, and
-- tried again after `pictureAgainSeconds` (client UI/OwnCar).
PreloadConfig.lateSeconds = 1
PreloadConfig.pictureAgainSeconds = 4
-- A new car on a lit turntable is drawn out of sight first, at the most
-- this long, so it stands there whole while the old one is still up.
PreloadConfig.warmSeconds = 1.5
-- How long a picture of your own car (client UI/OwnCar) waits for its meshes:
-- longer, since nobody waits for it (at 1.5 s a truck was drawn with two of
-- them still boxes, 2026-12-28).
PreloadConfig.pictureSeconds = 6
-- Those taken before MY CARS is opened (client AheadPlan) wait while you move
-- faster than this, studs a second.
PreloadConfig.stillSpeed = 8
-- How far behind the camera that is, studs (about where the turntable is
-- from the eye: the engine readies a mesh and its texture as finely as the
-- distance asks for), and how many pieces go into the
-- world in one frame.
PreloadConfig.warmBehind = 18
PreloadConfig.warmPieces = 40

-- While the store is up the packs' rooms and cars are kept ready to draw,
-- and while MY CARS is, the dealership's: from this long after the menu
-- opened, until this long after it closed. A car drawn out of sight stays
-- ready for about a minute (measured), so it is done again after that.
PreloadConfig.hintSeconds = 0.6
PreloadConfig.holdSeconds = 6
PreloadConfig.warmAgainSeconds = 45

-- Opening a menu far down the highway asks for the garage's building, which
-- every showroom stands in; again at the earliest after this long.
PreloadConfig.streamAgainSeconds = 20

return PreloadConfig
