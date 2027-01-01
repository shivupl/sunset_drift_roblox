--!strict
-- The engine: its recordings, and how it behaves (temp-sound, 2026-12-29; the
-- owner: "really work on the exhuast and overall sounds making the engine
-- exhaust etc sound way better and act way better and more satisfying").
-- Client EngineVoice plays it, EngineAudio drives it.
--
-- One engine, the owner's own pick (2026-09-23, RedfieldBSAA's free "240sx"
-- set, a petrol four), on every car, as HAJWALA always had it. For a day each
-- kind of car had other recordings (a V6, a turbo six, two V8s). The owner,
-- 2026-12-30: "why does the camry sound like it has a supercharger in it",
-- "even the kruzer 300 sounds like it has a turbo in it. make sure you dont
-- alter the sounds themselves just upgraded how they sound/woork. stuff like
-- adding turbos, superchargers etc dont do that". So: no other engines, no
-- turbo, no added parts. (Those sets are in git, ba5efc5.)
--
-- The engine is a ladder of recordings at different revs, one on the gas and
-- one off it, so the note is stretched less than from one loop. This set's own
-- recordings at 6,000 and 7,000 are left out, as they were before: over 600 Hz
-- the 6,000 one has 36% of its sound in a single tone (the ones here 7 to
-- 19%, the V6 that was a "supercharger" 25%), and a slide holds the revs right
-- there, so it whined.
--
-- `rpm` and `rms` are measured, not the file's name: the revs from each loop's
-- own repeat (an engine repeats every two turns, so 120 / rpm seconds). `rms`
-- is how loud the file is; a loop plays at `level / rms`, so no step of the
-- ladder jumps out.

local EngineSounds = {}

export type Loop = { id: string, rpm: number, rms: number, region: NumberRange? }
export type Set = { on: { Loop }, off: { Loop } }

-- `from` and `to`, seconds: the part that loops, for a file whose end does not
-- meet its start (it ticked every few seconds). Found by matching the two.
local function loop(id: number, rpm: number, rms: number, from: number?, to: number?): Loop
	local region = if from and to then NumberRange.new(from, to) else nil
	return { id = `rbxassetid://{id}`, rpm = rpm, rms = rms, region = region }
end

-- The gas changes how loud and open a recording is; these two kinds have only
-- one ladder, so it plays on and off the gas.
local function both(ladder: { Loop }): Set
	return { on = ladder, off = ladder }
end

EngineSounds.sets = {
	-- The owner's pick of 2026-09-23 (RedfieldBSAA's free "240sx" set).
	four = {
		on = {
			loop(18964098649, 988, 0.040),
			loop(18964097758, 2000, 0.059),
			loop(18964096825, 3952, 0.107),
			loop(18964096622, 4955, 0.103),
		},
		off = {
			loop(18964098392, 988, 0.022),
			loop(18964098088, 2000, 0.028),
			loop(18964097591, 3952, 0.053),
		},
	},
	-- A small rev-happy four, heard from the engine bay.
	fourBright = {
		on = {
			loop(106426791603062, 984, 0.025),
			loop(87020554205567, 2010, 0.025),
			loop(137720399879173, 4003, 0.108, 0.040, 8.049),
			loop(108190597295564, 6030, 0.157, 0.010, 8.666),
		},
		off = {
			loop(72045247983478, 988, 0.016),
			loop(93246772541231, 2008, 0.020),
			loop(76640812598107, 3015, 0.027),
			loop(99140231895078, 5002, 0.073, 0.031, 8.651),
		},
	},
	-- The same kind of four from its tailpipe: nearly all low end.
	fourDeep = {
		on = {
			loop(139588897284727, 983, 0.134),
			loop(111319281401002, 2012, 0.126),
			loop(99336436103004, 4003, 0.275),
			loop(119575550426408, 6030, 0.265, 0.037, 8.658),
		},
		off = {
			loop(71214249118855, 988, 0.027),
			loop(76128879001077, 2008, 0.028),
			loop(87463191396135, 3010, 0.039, 0.040, 7.648),
			loop(85313071950082, 5002, 0.077),
		},
	},
	-- A raspy tailpipe. Its 5,000 is out (one tone at 15%).
	fourRasp = {
		on = {
			loop(121229774422345, 991, 0.033),
			loop(110949190034405, 2018, 0.033),
			loop(138609984202209, 3976, 0.098),
			loop(92800481766556, 6000, 0.097),
		},
		off = {
			loop(121229774422345, 991, 0.033),
			loop(107080119125188, 1941, 0.021),
			loop(73650621886444, 3976, 0.038),
			loop(91964795086726, 6979, 0.083, 0.040, 1.457),
		},
	},
	-- A harder-edged two litre. It has no 3,000 off the gas: the one on the gas fills in.
	fourHard = {
		on = {
			loop(137669138463366, 974, 0.097),
			loop(71575462356515, 2996, 0.201),
			loop(102771269196884, 5014, 0.258),
			loop(80707613880210, 6995, 0.254),
		},
		off = {
			loop(86644043755526, 982, 0.110),
			loop(71575462356515, 2996, 0.201),
			loop(117542300146629, 5002, 0.154),
			loop(114331833493330, 6995, 0.110),
		},
	},
	-- A flat four: uneven, a burble. Its idle's revs are a guess (too rough to read).
	fourFlat = {
		on = {
			loop(94039325004423, 1000, 0.041),
			loop(109892386863324, 2426, 0.065),
			loop(91590940513831, 4841, 0.106),
		},
		off = {
			loop(94039325004423, 1000, 0.041),
			loop(90374071470646, 2208, 0.101),
			loop(82727156549214, 3554, 0.107),
		},
	},
	-- A 3.5 litre V6. 4,498 is another maker's recording of the same engine; its own there had one tone at 14%.
	vSix = {
		on = {
			loop(130375902096051, 1080, 0.406),
			loop(87096974943069, 2670, 0.343),
			loop(122770583363173, 4498, 0.785, 0.031, 4.909),
			loop(92407952196739, 5584, 0.381),
		},
		off = {
			loop(130375902096051, 1080, 0.406),
			loop(106813308339545, 2412, 0.196),
			loop(74305003037561, 5648, 0.332),
		},
	},
	-- A smooth flat six. Its 5,000s are out (12%).
	sixFlat = {
		on = {
			loop(104619134617527, 940, 0.060),
			loop(94110584639320, 1908, 0.056),
			loop(89087359817244, 3005, 0.072),
			loop(73855239966925, 4003, 0.124),
		},
		off = {
			loop(93033914518577, 940, 0.018),
			loop(86274912313369, 1904, 0.022),
			loop(91819073460076, 3005, 0.015),
			loop(106105712742990, 4011, 0.025),
		},
	},
	-- A heavy straight six, most of it under 300 Hz. Its 5,000s are out (9%).
	sixLow = {
		on = {
			loop(94991982132459, 1002, 0.390),
			loop(124409451058163, 1963, 0.589, 0.013, 3.942),
			loop(97615517535379, 2969, 0.620, 0.025, 3.869),
			loop(137773811206832, 3955, 0.428, 0.025, 3.956),
		},
		off = {
			loop(109236036920965, 1000, 0.183),
			loop(89270386003508, 2001, 0.407, 0.016, 3.990),
			loop(113833239803106, 2965, 0.232),
			loop(72661323783749, 3947, 0.144, 0.031, 3.945),
		},
	},
	-- An older, rougher six. Its top one is out (14%).
	sixOld = both({
		loop(118118776699370, 691, 0.253),
		loop(74349927624363, 1039, 0.378),
		loop(138415970249159, 1973, 0.362),
		loop(138479697333325, 3580, 0.231),
		loop(114153122051403, 5400, 0.199),
	}),
	-- A modern six, clean all the way up.
	sixNew = {
		on = {
			loop(110850032687440, 878, 0.075),
			loop(97721250401841, 2016, 0.090),
			loop(128223411447059, 3817, 0.167),
			loop(97555590962366, 5798, 0.269),
		},
		off = {
			loop(110850032687440, 878, 0.075),
			loop(89794885911627, 2065, 0.039),
			loop(88398396714133, 4003, 0.135),
			loop(103115503470808, 5616, 0.176),
		},
	},
	-- A modern small-block V8, heard from the engine bay.
	eightSmall = {
		on = {
			loop(72216435285754, 1284, 0.087),
			loop(71409334425969, 2614, 0.089),
			loop(100659229161899, 4200, 0.214),
			loop(134186940990232, 5798, 0.227),
		},
		off = {
			loop(114429516081468, 744, 0.077),
			loop(100663488540961, 1607, 0.108),
			loop(82569864411746, 2820, 0.077),
			loop(91503589306067, 4209, 0.072),
		},
	},
	-- The same kind of V8 from its tailpipe. Over 4,417 it whines (13%).
	eightTruck = {
		on = {
			loop(134210605193907, 745, 0.066),
			loop(102651491030976, 1639, 0.113),
			loop(127907226630374, 3217, 0.135),
			loop(79154995116391, 4417, 0.198),
		},
		off = {
			loop(134210605193907, 745, 0.066),
			loop(80140432619212, 1621, 0.091),
			loop(130157886937298, 2816, 0.107),
			loop(71171379670104, 4200, 0.107),
		},
	},
	-- A loud, hard V8.
	eightMuscle = {
		on = {
			loop(71638368776858, 1001, 0.083),
			loop(115734524139816, 1455, 0.105, 0.016, 3.524),
			loop(91214292348789, 3033, 0.158, 0.013, 3.455),
			loop(100991819189589, 5040, 0.268),
			loop(125409250026752, 6030, 0.290),
		},
		off = {
			loop(91616306097432, 1000, 0.066),
			loop(117663517239368, 1472, 0.084),
			loop(99225214696345, 2987, 0.207),
			loop(136151607589057, 4603, 0.153),
			loop(124063096492315, 5939, 0.185),
		},
	},
	-- A soft, even V8.
	eightSoft = both({
		loop(80488285931074, 742, 0.452),
		loop(103913051614679, 1265, 0.105),
		loop(72923014873080, 2631, 0.324),
		loop(96392126188881, 4086, 0.207),
		loop(92979388097190, 6162, 0.226),
	}),
	-- An old American V8: lumpy. No idle of its own that is clean.
	eightOld = {
		on = {
			loop(118810800791332, 1625, 0.191),
			loop(109109714520670, 2800, 0.244),
			loop(122169648116811, 4477, 0.337),
			loop(136790312264738, 5700, 0.397),
		},
		off = {
			loop(104596324735369, 1325, 0.032),
			loop(137025032278049, 2824, 0.188),
			loop(133231743491721, 4477, 0.275),
			loop(99019492896628, 5506, 0.322),
		},
	},
	-- A big V8, deep.
	eightBig = {
		on = {
			loop(117994751614554, 731, 0.089),
			loop(133533189111601, 1420, 0.468),
			loop(133787087587591, 3497, 0.256),
			loop(76086898721574, 4691, 0.239),
			loop(127755171814421, 5533, 0.361),
		},
		off = {
			loop(117994751614554, 731, 0.089),
			loop(86239447234020, 1541, 0.295),
			loop(124878853417291, 3458, 0.153),
			loop(122827409006714, 5299, 0.272),
		},
	},
} :: { [string]: Set }

-- Which engine each car has, no two the same but the Kabris and the Altema. To change a car's, change its
-- word here; "four" is the one they all had.
EngineSounds.cars = {
	kamri07 = "four",
	kamri12 = "fourBright",
	karolla = "fourDeep",
	akord = "fourRasp",
	sonatta = "fourHard",
	hailuks = "fourFlat",
	altema = "vSix",
	kamrilux = "sixFlat",
	batrol = "sixLow",
	kruzer80 = "sixOld",
	kruzer300 = "sixNew",
	-- The owner, 2027-01-02: "for the cabris, use the altema engine sound as
	-- well but its startup can remain the same" (the starter is CarCatalog's).
	-- Its V8 before, eightSmall, is on no car now.
	kabris = "vSix",
	tahu = "eightTruck",
	ghawwasa = "eightMuscle",
	lekzas = "eightSoft",
	krownvik = "eightOld",
	krownvikfleet = "eightBig",
} :: { [string]: string }

-- A car's recordings, by its id (the Kamri's for one without).
function EngineSounds.forCar(id: string?): Set
	return EngineSounds.sets[(if id then EngineSounds.cars[id] else nil) or "four"]
end

-- An uneven idle, rpm up and down.
EngineSounds.lope = 12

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
	-- A shift on the gas: the drop (CarConfig shiftDip*), then the revs shiver
	-- as the clutch bites.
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
}

-- Other players' cars: how many are heard at once (fewer on a phone), from
-- how near, and how loud next to your own.
EngineSounds.others = { most = 3, mostTouch = 2, withinStuds = 115, gain = 0.8, lookEverySeconds = 0.4 }

return EngineSounds
