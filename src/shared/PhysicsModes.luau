--!strict
-- The front-wheel-drive modes on Roblox's own wheels (VehicleSim/Physical):
-- the car pulled by its front tyres with a tail that barely grips, as a
-- hajwala sedan is. They have their own button, apart from the DRIFT tab's
-- feels (the top row's FWD tab, or J): off, then each mode in turn. The
-- LocalPlayer attribute PhysicsMode names the one that is on; while one is
-- on, the feel (ArcadeFeels) is not read.
--
-- Branch drive-test, 2026-12-12. The owner, of the three Physics feels:
-- "nah none of these really hit review all the footage from the other
-- games and give it another go. needs to be way faster way looser at the
-- back FWD mimiking real hajwala. scan all forums for advice on it and make
-- some completely fresh modes - put a sepperate button for these ones".
--
-- What the footage and the forums said, and what each became here
-- (TUNING.md "physical" has the measurements):
-- - The hajwala game's recording: the car swings from straight to side-on
--   in about 0.6 s, rides side-on for 2 to 3 s, comes back in about 0.6 s,
--   and its speed stays within a tenth through all of it.
-- - Real hajwala is front-wheel drive: the fronts pull, the rears only
--   trail. With the rear driven, a sliding tail has no grip left and the
--   car loops (the three feels before); with the front driven, the tail
--   drags behind like an arrow's feathers and the car wants to be straight.
-- - Forum advice for a constraint car that slides: low friction on the
--   sliding wheels (0.45 on the DevForum's drift threads), a low centre of
--   mass, more engine. For a front-driver in the sims: the least grip the
--   rear can have, the slide started by lifting or the lever, held on the
--   gas with the fronts.
-- - What Roblox's friction lacks is anything that slows a swinging tail,
--   so each mode has the slide damper (physical.yawDampNms): it sets how
--   fast the tail swings on a held wheel and stops it on a released one.
local PhysicsModes = {}

export type Mode = {
	name: string,
	blurb: string,
	over: { [string]: any },
}

-- What every mode shares: front-wheel drive whatever the car's own layout,
-- grippy fronts (1.6; 2.0 was tried and spun the car on a one-second
-- hold), the engine at 1.6 times (the fronts spin to 200 km/h on it, so
-- the launch is all the grip there is), and fronts that swivel to face the
-- way the car travels with the hands turning them from there (casterMaxDeg
-- 180, casterHands 1), FWD Real excepted.
local function fwd(over: { [string]: any }): { [string]: any }
	local physical: { [string]: any } = {
		enabled = true,
		layout = "FWD",
		frontFriction = 1.6,
		rearFriction = 0.45,
		powerScale = 1.6,
		casterAlign = 1.0,
		casterMaxDeg = 180,
		casterHands = 1,
		yawDampNms = 10000,
	}
	for k, v in over do
		physical[k] = v
	end
	return { physical = physical }
end

PhysicsModes.modes = {
	-- The calm one: a tap of the wheel is a 34 degree slide that comes
	-- straight with nothing over, a held wheel a 70 degree one.
	fwdGlide = {
		name = "FWD Glide",
		blurb = "Smooth swing, clean return",
		over = fwd({}),
	},
	-- A slicker tail and a lighter damper under the hands: more angle for
	-- the same touch, and still a clean return off the wheel.
	fwdLoose = {
		name = "FWD Loose",
		blurb = "Slick tail, more angle per touch",
		over = fwd({ rearFriction = 0.3, yawDampNms = 6000, yawDampFreeNms = 10000 }),
	},
	-- The lightest damper under the hands: the quickest swing, side-on on a
	-- held wheel.
	fwdWhip = {
		name = "FWD Whip",
		blurb = "Fast swing to side-on",
		over = fwd({ rearFriction = 0.3, yawDampNms = 2500, yawDampFreeNms = 10000 }),
	},
	-- A light damper at all times: the tail swings back past straight and
	-- again, as a pendulum does.
	fwdPendulum = {
		name = "FWD Pendulum",
		blurb = "Tail wags back and forth",
		over = fwd({ rearFriction = 0.3, yawDampNms = 5000 }),
	},
	-- A real car's steering: 38 degrees of lock from the nose, the fronts
	-- trailing only that far. A flick slides and catches; a long hold takes
	-- the car past its lock, and then it swaps ends and stops.
	fwdReal = {
		name = "FWD Real",
		blurb = "Real lock: long holds spin it",
		over = fwd({ casterMaxDeg = 38, casterHands = 0 }),
	},
} :: { [string]: Mode }

-- The button's order; off comes before the first and after the last.
PhysicsModes.order = { "fwdGlide", "fwdLoose", "fwdWhip", "fwdPendulum", "fwdReal" }

-- The button (the top row's FWD tab while driving, and J): false takes it
-- away once a mode is picked or dropped.
-- The owner, 2026-12-13: "remove all the irrelevant drift options for right now" (the work is on the kit cars).
-- Back on, 2026-12-13 late: the owner wants "the other modes we were
-- shuffling though" beside the settled kit car, to narrow down from.
-- Off again, 2026-12-14: the owner, narrowing down, "remove the FWD modes
-- button".
PhysicsModes.button = false

-- The mode an attribute's value names, or nil for off.
function PhysicsModes.resolve(id: any): string?
	if type(id) == "string" and PhysicsModes.modes[id] then
		return id
	end
	return nil
end

return PhysicsModes
