--!strict
-- The engines: which recordings each car is made of, and how they behave
-- (temp-sound, 2026-12-29; the owner: "really work on the exhuast and overall
-- sounds making the engine exhaust etc sound way better and act way better and
-- more satisfying"). Client EngineVoice plays a set, EngineAudio drives it.
--
-- Before this a car had at most four loops, and most had ONE, stretched from
-- idle to redline (the Tahu's and the Altema's was called "SciFiRev4" in the
-- store, the Krown Vik's was a supercar's), and every car in the HAJWALA
-- drive played the default four-cylinder. Now an engine is a ladder of
-- recordings at different revs, one ladder on the gas and one off it, so the
-- note is never stretched far from how it was recorded.
--
-- `rpm` and `rms` are measured, not the file's name: the revs from each loop's
-- own repeat (an engine repeats every two turns, so 120 / rpm seconds), which
-- also says how many cylinders it has (fours fire on the 4th order of that
-- cycle, sixes on the 6th, eights on the 8th). `rms` is how loud the file is;
-- a loop plays at `level / rms`, so no step of a ladder jumps out.
--
-- Where they come from: free Creator Store uploads (RedfieldBSAA,
-- XtravvaganzEr, flowersbythedoor). Like the loops before them they are
-- community recordings, whose first source is not stated.

local EngineSounds = {}

export type Loop = { id: string, rpm: number, rms: number }
export type Turbo = {
	whistle: string,
	whistleRms: number,
	whistleLevel: number,
	valve: string, -- the blow-off, when the driver lifts or it shifts
	valveVolume: number,
}
export type Set = { on: { Loop }, off: { Loop }, turbo: Turbo? }
export type Car = {
	set: string,
	-- The revs heard, as a share of the dial's: a big V8 is done at 5,900
	-- where the dial (one for every car) says 6,800.
	revs: number,
	gain: number,
	-- Added to the set's tone, dB low / mid / high: two cars on one set are
	-- still two cars.
	tone: { number },
	-- An uneven idle, rpm up and down (a cammed V8 lopes, a new four does not).
	lope: number,
}

local function loop(id: number, rpm: number, rms: number): Loop
	return { id = `rbxassetid://{id}`, rpm = rpm, rms = rms }
end

local V8_IDLE = loop(117994751614554, 730, 0.089)
local FOUR_IDLE = loop(121229774422345, 991, 0.033)
local SIX_IDLE = loop(115077340301690, 914, 0.031)

EngineSounds.sets = {
	-- The four-cylinder the owner picked on 2026-09-23, now with the steps
	-- that were left out then: nine of its recordings instead of four.
	four = {
		on = {
			loop(18964098649, 988, 0.040),
			loop(18964097758, 2000, 0.059),
			loop(18964096825, 3952, 0.107),
			loop(18964096622, 4955, 0.103),
			loop(18964097224, 5928, 0.086),
			loop(18964097359, 6916, 0.107),
		},
		off = {
			loop(18964098392, 988, 0.022),
			loop(18964098088, 2000, 0.028),
			loop(18964097591, 3952, 0.053),
			loop(18964096939, 5928, 0.046),
			loop(18964096265, 6937, 0.038),
		},
	},
	-- A second four, higher and raspier, from an exhaust microphone.
	fourRasp = {
		on = {
			FOUR_IDLE,
			loop(110949190034405, 2018, 0.033),
			loop(138609984202209, 3976, 0.098),
			loop(99202351421083, 5015, 0.073),
			loop(92800481766556, 6000, 0.097),
			loop(135137731524420, 6979, 0.100),
		},
		off = {
			FOUR_IDLE,
			loop(107080119125188, 1941, 0.021),
			loop(73650621886444, 3976, 0.038),
			loop(113163772440412, 5015, 0.040),
			loop(91964795086726, 6979, 0.083),
		},
	},
	-- A 3.5 V6: the family saloon's other engine.
	v6 = {
		on = {
			loop(125515468840912, 1000, 0.111),
			loop(82406244175904, 2018, 0.111),
			loop(106444701362600, 2938, 0.154),
			loop(112975941432096, 3849, 0.166),
			loop(75894787000882, 4812, 0.212),
			loop(115017324165233, 6698, 0.222),
		},
		off = {
			loop(118695203606690, 1009, 0.077),
			loop(109758180886763, 2024, 0.061),
			loop(130880491015545, 2904, 0.103),
			loop(85136641077618, 4826, 0.103),
			loop(104149184864510, 5708, 0.106),
			loop(94246168042559, 6679, 0.085),
		},
	},
	-- A big turbo straight six, for the desert cars.
	sixTurbo = {
		on = {
			SIX_IDLE,
			loop(112782349577202, 1994, 0.082),
			loop(107244297595928, 2982, 0.188),
			loop(121010301371894, 4024, 0.179),
			loop(118373005515555, 5015, 0.183),
			loop(91556447659207, 6072, 0.282),
			loop(134933196157808, 7085, 0.265),
		},
		off = {
			SIX_IDLE,
			loop(114409197777145, 2018, 0.017),
			loop(84395434292274, 2982, 0.022),
			loop(78388959730803, 4048, 0.033),
			loop(120035731710358, 4999, 0.040),
			loop(93656103511421, 6036, 0.061),
			loop(125550840286078, 7000, 0.084),
		},
		turbo = {
			whistle = "rbxassetid://92399548327666",
			whistleRms = 0.017,
			whistleLevel = 0.006,
			valve = "rbxassetid://114103687962804",
			valveVolume = 0.55,
		},
	},
	-- A new, big V8 from behind the car.
	v8 = {
		on = {
			V8_IDLE,
			loop(133533189111601, 1419, 0.468),
			loop(83636396281681, 2012, 0.432),
			loop(122123421877021, 2576, 0.302),
			loop(133787087587591, 3500, 0.255),
			loop(76086898721574, 4699, 0.239),
			loop(127755171814421, 5533, 0.361),
			loop(105429161368424, 6237, 0.326),
		},
		off = {
			V8_IDLE,
			loop(86239447234020, 1541, 0.295),
			loop(116965388652394, 2024, 0.289),
			loop(81735384487013, 2774, 0.185),
			loop(124878853417291, 3458, 0.153),
			loop(122584874789338, 4446, 0.223),
			loop(122827409006714, 5299, 0.272),
			loop(82650880585788, 6136, 0.209),
		},
	},
	-- An old small-block V8 with an uneven beat: the saloons of the nineties.
	-- (Its own recordings under 2,400 are poor, so the new V8's are used.)
	v8Old = {
		on = {
			V8_IDLE,
			loop(133533189111601, 1419, 0.468),
			loop(75922034967479, 2407, 0.211),
			loop(136962194880174, 3045, 0.343),
			loop(117120023557996, 3744, 0.280),
			loop(122169648116811, 4486, 0.339),
			loop(133722007652223, 5184, 0.362),
			loop(136790312264738, 5700, 0.397),
		},
		off = {
			V8_IDLE,
			loop(86239447234020, 1541, 0.295),
			loop(137025032278049, 2823, 0.188),
			loop(133231743491721, 4486, 0.276),
			loop(99019492896628, 5499, 0.321),
		},
	},
} :: { [string]: Set }

local function car(set: string, revs: number, gain: number, tone: { number }, lope: number): Car
	return { set = set, revs = revs, gain = gain, tone = tone, lope = lope }
end

-- Which car has which. A car not listed has `default`. To give a car another
-- engine, change its first word; `revs` lower is deeper.
EngineSounds.default = car("four", 1, 1, { 0, 0, 0 }, 12)
EngineSounds.cars = {
	kamri = car("four", 1, 1, { 0, 0, 0 }, 12),
	kamri12 = car("four", 1.03, 1, { -1, 1, 1 }, 12),
	kamri07 = car("v6", 1, 1, { 0, 1, 0 }, 16),
	kamrilux = car("v6", 0.96, 0.95, { 1, 0, -1 }, 10),
	karolla = car("fourRasp", 1.02, 0.95, { -1, 1, 1 }, 16),
	sonatta = car("fourRasp", 0.97, 1, { 1, 0, -1 }, 12),
	akord = car("four", 1.05, 1, { -1, 2, 2 }, 12),
	altema = car("v6", 1.03, 1, { -1, 2, 1 }, 14),
	hailuks = car("v6", 0.9, 1, { 2, 0, -2 }, 18),
	batrol = car("sixTurbo", 0.92, 1, { 2, 0, -1 }, 16),
	kruzer80 = car("sixTurbo", 0.96, 1, { 1, 1, 0 }, 18),
	kruzer300 = car("sixTurbo", 0.9, 0.95, { 2, -1, -2 }, 10),
	lekzas = car("v8", 0.94, 0.95, { 0, 1, 0 }, 12),
	tahu = car("v8", 0.86, 1, { 2, 0, -1 }, 20),
	ghawwasa = car("v8", 0.9, 0.95, { 1, 0, -2 }, 10),
	krownvik = car("v8Old", 0.86, 1, { 1, 0, -1 }, 26),
	krownvikfleet = car("v8Old", 0.84, 1.05, { 1, 1, 0 }, 30),
	kabris = car("v8Old", 0.88, 1.05, { 2, 1, 0 }, 40),
} :: { [string]: Car }

-- How loud a loop comes out (rms), on and off the gas, at idle and at the
-- top. The four-cylinder before was about 0.02 at idle and 0.05 flat out.
EngineSounds.level = {
	on = { 0.032, 0.074 },
	off = { 0.026, 0.040 },
}
-- The tone: dB low / mid / high with the foot off and flat out. The gas opens
-- it up. The middle is lifted because a phone's speaker plays next to nothing
-- under 500 Hz, and 40 to 85% of an engine is under 400.
EngineSounds.tone = {
	off = { 0, 1, -5 },
	on = { -1, 3, 1 },
}
-- Warmth: a little distortion that grows with the gas (0 none, 1 broken). Its
-- own loudness is taken back out (EngineMix.driveGain).
EngineSounds.drive = { off = 0.04, on = 0.18 }
-- Inside the car (first person): the outside is muffled.
EngineSounds.cabin = { withinStuds = 7, gain = 0.8, tone = { 2, -2, -9 }, seconds = 0.15 }
-- Loops quieter than this share are paused: two to four play at a time.
EngineSounds.silentUnder = 0.01

-- What the engine does, beyond following the revs.
EngineSounds.acts = {
	-- Started, it flares over idle and settles.
	startFlareRpm = 900,
	startFlareSeconds = 0.45,
	-- A shift on the gas: the drop (CarConfig shiftDip*), a short mechanical
	-- knock, and the revs shiver as the clutch bites.
	knock = "rbxassetid://84392040429544",
	knockVolume = 0.16,
	knockThrottle = 0.6,
	shiverRpm = 130,
	shiverHz = 7,
	shiverSeconds = 0.16,
	-- Held on the gas at high revs the exhaust gets hot, and letting go then
	-- pops for longer: `heatSeconds` over `heatRpm` to full, `heatMore` extra.
	heatRpm = 4800,
	heatSeconds = 1.8,
	coolSeconds = 1.5,
	heatMore = 0.7,
	-- Slowing from speed with the foot off, the box drops a gear with a blip
	-- and, this often, one pop. (Still the owner's rule of 2026-09-22: pops
	-- "only when going fast and letting off".) 0 turns it off.
	downshiftPop = 0.6,
	downshiftPopKmh = 80,
	-- The turbo: under this boost the valve stays shut; how fast it fills and
	-- empties; the least time between two blow-offs.
	valveBoost = 0.45,
	boostFromRpm = 2200,
	boostFullRpm = 4600,
	boostUpSeconds = 0.55,
	boostDownSeconds = 0.18,
	valveEverySeconds = 0.6,
}

-- Other players' cars: how many are heard at once (fewer on a phone), from
-- how near, and how loud next to your own.
EngineSounds.others = { most = 3, mostTouch = 2, withinStuds = 115, gain = 0.8, lookEverySeconds = 0.4 }

function EngineSounds.forCar(id: string?): (Set, Car)
	local c = (if id then EngineSounds.cars[id] else nil) or EngineSounds.default
	return EngineSounds.sets[c.set], c
end

return EngineSounds
