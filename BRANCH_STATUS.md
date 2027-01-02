# Branch status

**`temp-loading` (cut from `temp-work` 1e0c973; MERGED into `temp-work` 2027-01-02 on the owner's word, unpushed):** a real loading screen (UI_SYSTEM.md "The loading screen"), what the first minute needs fetched behind it, and the scenery built in under half the time (WORLD.md "The join"). Then cut down to a small buffer on the owner's word ("the loading screen is taking a while"): half the download, the far scenery after the lift, and a missed signal that could hold it 40 s. Then two new screens picked from eight concepts, Last light and Old clip, one by chance each join (the LOADING button under the cash plays them in turn). The owner: "both loading screens look good ... keep it like this for now". Not yet timed on a phone. Also here: MY CARS on a phone is the ribbon for good (the LAYOUT chip is gone), its live car pictures drawn as large as the paintings were, centred in their boxes and made ahead, so no old painting shows on a tap. The owner on all of it: "ok looks good".

**`temp-optimize` (cut from `temp-road-packs` b607ca5, 2027-01-01; MERGED into `temp-road-packs` the same day on the owner's word, unpushed; only the Kamri and the Kruzer 80 were compared before and after, the other cars' shadows were not):** the same picture for fewer draws (WORLD.md "Performance", "Shadows and shop windows"): cars cast only from the pieces that make their outline, seated drivers and cars waiting under the road cast none, the city's shop windows batch. Not measured on a phone. Not pushed.

**`temp-road-packs` (cut from `temp-sound` b609415, 2026-12-31; MERGED into `temp-sound` 2027-01-01 on the owner's word, `temp-optimize` with it, unpushed):** two separate jobs, separate commits. The old road: the highway goes on 2,880 m behind the start line, thinning into poor huts and houses (WORLD.md "The old road"). Not driven by the owner, not measured on a phone. The packs: the Kabris is the Starter's car, the Kamri Lux is set aside (`ShopConfig.aside`), the showroom's car lifts all its panels off, then shows each body mod and the stance once as its own side comes round, one turn and it ends, and the Starter's store pictures are photographs whose panels float off and back on (6a) (UI_SYSTEM.md "The packs and their showroom", TUNING.md "The packs"). Both rooms lit again. Seen in Studio on a PC's size, 2027-01-01. Not pushed.

**`temp-sound` (cut from `temp-work` 6f5b658, 2026-12-29; MERGED into `temp-work` 2027-01-02 on the owner's word, `temp-road-packs` and `temp-optimize` with it, unpushed):** engines, exhaust and tyres (TUNING.md "Engines, exhaust and tyres"): the owner's four-cylinder on every car (six engine sets, two with a whine, were out again on 2026-12-30: "dont alter the sounds themselves"), revs that hold in a slide in every drive, pops and flames in HAJWALA, tyre scrub, squeal, chirp and sand, and other players' cars heard. Sound and dial only. The tyres have their own volume in Settings, 70% unless moved. The owner, 2026-12-30: "ok ok not bad", with those changes. Then "make some options for the tire sounds im not a fan of this one": seven on a HUD button; picked "classic tire squeal, start at 70% volume", so CLASSIC alone is left (the others are in git, c880353). 2027-01-02: each car its own engine recordings (`EngineSounds.cars`; the owner: "have their own/different engine noise"), behaving as before, none with a whine; "sounds good", and the Kabris has the Altema's with its own starter. Not tried with a second player or on a phone. Not pushed.

**`temp-work` (cut from `temp-monetary` 94fc7e6, 2026-12-28):** the owner's overnight list, one commit each: number plates in the player list (a1ef26b), MY CARS drawing each car as it is now (8f4f68f), the loading ring (ee327c8), 6 m lanes (2724287), HAJWALA feeling faster (1262234) and its body on springs (391e2ed), picked over a four-corner suspension built after it (in git at fd36e30). The loading indicator is settled on the donut (`BusyDonut`; the other seven looks in git at 6bbe203). TUNING.md's last two sections have the knobs. Awaiting the owner's drive. Not pushed, not measured on a phone.

**Merged down, 2026-12-28 (the owner: "merge this basically down onto temp-monitary"):** `temp-garage-feel`, with `temp-mods-menu` and `temp-vehicle-mods` under it, is in `temp-monetary`, together with the STREET / DUNE / LUXURY tabs. Work on `temp-monetary`; the three branches stay as markers. Checked in Play at PC and phone size: the tabs in the dealership and MY CARS, a car with and without MODS picked under a tab, Randomize, a modded car driven out. Still uncommitted: the softer dust, waiting on its four pictures. Not measured on a phone.

**`temp-garage-feel` (cut from `temp-mods-menu` 8eb27f1, 2026-12-27):** the owner's `garage-feel-brief`, three commits, each revertable alone: the garage's car and camera on one ease with a drag that tilts (`GarageConfig.turn`), panels that fly off and on (87bee6c; taken out again the same day, too slow to cycle options), and a warmer room to compare, `majlisVivid` (T in Studio; `GarageThemes.MAIN` unchanged). Awaiting the owner's look. The brief's sunset opening on the left is not built (offered). On top of them, the MODS page re-sorted to the owner's list (Deletes, Damage, Stance, Parts) in all three looks, tyre size, ready builds and torn film gone (UI_SYSTEM.md "The MODS page"). Not measured on a phone. Then PANEL, which they called the clearest: the ready builds back as a big tile over four squares, and single parts light on the car under the pointer as in the other two. Then PANEL as one narrow sheet, menu and pages alike (188 wide, was 247), the car centred in the wider room. Then the Kamri's skirts kept on under any mod and made a line in Parts, new dust and film pictures on all nine cars, and a view of its own for every part; then Randomize in place of the ready builds; then PANEL settled as the MODS page, BOARD, DOCK, the chip and `ModsLook` deleted (tools/carbody/README.md "Body kits", TUNING.md "The MODS page's views").

**`temp-mods-menu` (cut from `temp-vehicle-mods` 6eed475, 2026-12-27):** the MODS page in three sections (Body, Stance, Extra) and three looks behind a chip: BOARD and DOCK (kept by the owner and reworked for clarity) and PANEL, its inner pages now plain ON / OFF lists; LIST and ON CAR are in 1f3d6bc, the first looks (WALKAROUND, HIGHLIGHT, BLUEPRINT, TOUR) in 6e0e00f; the stance as a slider; lights, exhaust and cabin held out (UI_SYSTEM.md "The MODS page"). Later the same day: kits for nine street cars from the owner's `street-kits` folder (the Kamri's first one replaced), four special parts a car, the stance as seven real sliders (tools/carbody/README.md "Body kits"). The look was picked on `temp-garage-feel` (PANEL). Awaiting: prices (all free), a phone test.

**`temp-vehicle-mods` (cut from `temp-monetary` 31db5a7, 2026-12-26):** the Kamri's body kit from the owner's `kamri07-port` folder, as a MODS page in the garage (UI_SYSTEM.md "The MODS page", tools/carbody/README.md "Body kits"). Looks only, no physics. 2026-12-27: the page re-sorted into a menu of seven families with switches and rows, the dust pictures uploaded, the kit's wheels, stickers and writing held out on the owner's word. Awaiting: the owner's look, prices (everything is free), and a phone test.

**`spawn-rework-temp` (cut from `temp-monetary` 1e5724e, 2026-12-26):** the spawn rebuilt as a desert rest stop with a karak cafe, a paved plaza, a plastered gate and planting; the station's palms, cars and price sign; planting round the garage (WORLD.md "The meet"). No game code touched. The owner: "ok that looks good merge down": merged into `temp-monetary` the same day; the branch stays as a marker. Not measured on a phone.

**`temp-saudi` (cut from `temp-light-slider` 30fc89e, 2026-12-25, so it has both LIGHT sliders):** the look of the road, the desert and the city made more Saudi (WORLD.md "The Saudi pass"). Second round the same day: swept dunes farther out, a thin low Riyadh skyline with its real towers, paler sand and road. Third round: 20 Riyadh towers cut to their real shapes over a carpet of low houses. Then the sand turned burnt orange after the owner's photo. Last, the old sand texture back, the highway's shoulders cleaned up, some dirt, worn lane lines. **Merged down into `temp-light-slider` 2026-12-26 on the owner's word (fast-forward, dddfe89); the branch is kept as a marker, and that one went on into `temp-monetary` the same day.**

**`temp-light-slider` (cut from `temp-monetary` 42ecfe7, 2026-12-25):** the LIGHT slider between the game's light and the realism pass's (WORLD.md "The LIGHT slider"); 0, the game as it is, is the default. Also the dealership's own slider (same section, "The dealership's own slider"), and a fix to the rooms' glow that `temp-monetary` does not have. Awaiting the owner's two numbers. Then: write each mix in as the light and take the sliders out, or take the sliders alone out (keep the glow fix). Since 2026-12-26 it also holds the Saudi pass (`temp-saudi`, above), so the branch is no longer one to drop whole. **Merged down into `temp-monetary` 2026-12-26 on the owner's word (fast-forward, 4fcd069), sliders included and still at 0; the branch is kept as a marker, work goes on in `temp-monetary`.**

**`garage-tweaks` (cut from `main` 193cb01, 2026-12-17; merged into `main` and deleted 2026-12-18, e36687e; `ui-final` was merged into `main` and deleted 2026-12-17):** the owner's five garage tweaks (UI_SYSTEM.md "The garage tweaks"): tyres, tail lights and the sun strips tab out, UNDERGLOW as COMING SOON, an EQUIP button for owned items, the store's COLOR button for MY CARS alone, one card size on every page of the right side, and the way out with the camera in front of a parked car. Then (same day): a visit from the road with no change puts the car back where it was, parked;  a change brings it out at the garage. Also on it (2026-12-17): chrome on the road keeps the paint's colour, the city's palms thinned from 550 to 155, and no scoring in TANTEEL and TAKHMEES (`DriveChoices.scoreOwnCars`). Checked in Studio on the PC layout and once in the phone layout; not driven by the owner. Open: the owner's colour pick for MY CARS (then the COLOR button goes), and whether the store's drops and sets and the daily case should stop giving tail lights, sun strips and tyres while the garage has no place to fit them.

**`map` (cut from `main` a6d5f3e, 2026-12-16; fast-forwarded into `main` at 733ed9d the same day, owner's yes):** the owner's map list. Roads flat (tyre tracks, seams and patches removed, paint thinned, highway median flush) and the city's medians and roundabout islands on mountable wedge kerbs (7fb86d0); the join no longer waits for the scenery, meshes load side by side, the skyline's aura and hidden facades trimmed (64783ed); the spawn rebuilt as a car meet (a606d73, 79e1c52; WORLD.md "The meet"); the owner's two palm picks, the realistic date palm in the city and the slim Narrakin palm outside it (d4b0a0c, 733ed9d; WORLD.md "Palms"). Seen by the owner in screenshots. The branch is kept.

**`trim` (cut from `hajwala-main` b5840c5, 2026-12-16), then merged into `main`:** the leftovers of the drive-feel search removed in five tested steps (TUNING.md "The trim"): the drive menu's old pictures and parked layouts with their switches, the 24 parked kit cars with the KIT row and `KitTouch`, the DRIFT / FWD / CLIPS tabs with `PhysicsModes` and the unused feels and recordings' modes, and the settled catch and camera choosers. 7,929 lines out, 460 in; the three drives measure as before. Backups pushed first: `backup/hajwala-main-2026-12-16` (b5840c5) and `backup/main-2026-12-16` (62652b9). Notes below about the removed pieces are history.

**`hajwala-main` (local, cut from `drive-test-temp` 2026-12-15):** the Hajwala kit car as the car you drive, by the owner's "ok go head and do just that on a new branch". Done: a spawn seats the player in the kit car directly, and the garage and the dealership park the car of ours it wears without seating the player in it (TUNING.md "The kit car as the car you drive"). The drift score runs in the kit car. EXIT gets the driver out on foot, with a prompt to get back in. The kit's sounds, dials and graphs are left off the car. The kit car is kept through a garage or dealership visit (the way out about 1 s, 4 s before); the first car of a session no longer comes bare. The lamps work in the kit car (headlights on G, brake and reverse lights) and its body copy follows the look whenever it changes. Holding the brake at a stop reverses it on every device, and Q / E no longer shift its gears. Natl in it polished: the nose held hands off, the steering let go gently as it comes down, the camera on two wheels left as the plain chase view (a framing like ours was tried and turned off as weird); a lift that does not get up is given up and no longer takes the steering. Switching cars no longer shows the plain car first: the car of ours is built out of sight and the player drives on in the kit car they have until the new one takes its place in one step. A bug check of the whole branch found one bug (the garage opened during a car pick seated the player in the plain car), fixed: the garage waits for the pick (TUNING.md "The garage opened during a car pick"). Roblox's own seat speed bar no longer shows over the odometer (2026-12-16). Still to do: exhaust flames and the horn on the kit car, the wait at a first spawn (about 3 s on foot while the kit car is built; the plain car is no longer seen meanwhile), and a drive by the owner on a phone. The keyboard exit key (F) and the kit's own auto-flip are not tried. TANTEEL and TAKHMEES stay as extras on the car of ours. `drive-test-temp` is left as it was. **The kit is in the place, not in git:** it can be rebuilt from Creator Store asset 75381340238286 with `scripts/kit_new.luau`, but a file copy in the repo needs the owner to save it from Studio (ServerStorage, right click the kit model, Save to File).

**`drive-test` (local, cut from `main` 2026-12-11)** is `main` with `drive-rework` merged in so
the owner can drive its feels beside main's: six feels (Main, Wide, Snappy, Old tyres, Hajwala
Control, Hajwala Quick; `ArcadeFeels.luau`), the main tune kept as main's, and drive-rework's
four extra camera views. Awaiting the owner's drive; see TUNING.md "On branch `drive-test`".
`light-polish` and `light-polish-temp` were merged into `main` the same day (fast-forward).

**`drive-test`, the physical drive (2026-12-11):** three more feels on Roblox's own wheels, joints and friction (`VehicleSim/Physical.luau`, `CarConfig.physical`; TUNING.md "physical"): Physics Raw, Physics Grip, Physics Hajwala, nine feels in all. Measured with the harness, not driven by a person; awaiting the owner's drive. The wheels are local to the driving client (a test build).

**`drive-test`, the store cars and the phone looks (2026-12-12):** after the kit car's phone controls, the owner: "ok yes do that then after can you make multiple buttons where i can switch through all? including these default store addon ones you talk of". The phone controls are laid out as the reference game's (the Mobile Support add-on's arrangement, dark, over a dash strip) with a LOOK chip for four looks, and the KIT tab steps four cars: Kit Classic and three free Creator Store hajwala cars as published. TUNING.md "The store cars" has the table. Then a button per car (2e990a9) and Kit Match: the pack's car set toward the recordings (launch, shift and the first 2.5 s of the tap match; it still over-rotates; TUNING.md "Kit Match"). Awaiting the owner's drive on a phone. Then the owner, after driving Kit Match ("not bad at all"), thought the other game is built on the Store Sedan and added a third recording (gas held, steering only): its dash agrees (first gear throughout with the rpm at a 9,000 limiter, a steady 14.6 km/h a second), so **Sedan Match** is the third button: the Sedan's car on its own fixed-grip wheels (front 0.187, rear 0.12), taller gearing. A tap swings it to about 175 degrees and it straightens itself under gas, twice the same; whether it can be swung on the arrows like the recording is the owner's to drive (TUNING.md "Sedan Match"). **Then the base turned out to be the newer kit:** the owner opened the other game on a computer and its controls panel says A-Chassis 1.6 on some cars and 1.7 on others. **AC 1.7** (the official 1.7.2 kit, front-wheel drive, a lever that latches) is now the first button; with the gas held it sits at the 7,500 limiter in first and shifts near 135 km/h, and with the lever on it gains speed as the fourth recording does (29 / 60 / 87 km/h at 5 / 10 / 15 s against 26 / 54 / 86). The owner's presses replayed did not reproduce their weave; awaiting their drive. The 1.6 car (`ac16`) is built but left off the switch: it does not pull away properly yet (TUNING.md "AC 1.7"). The owner on AC 1.7: "not great at all", the back wheels looked stationary, "way less physics"; asked to start from a car that has the chassis in it. No free bodied car on the newer kits was found, so the first two buttons are now the official kits untouched (**1.7 Stock**, **1.6 Stock**), awaiting their drive; changes go on one at a time from there. Then **1.7 Step** (first button): the stock 1.7 car with five straight-line numbers from the recordings (front-wheel drive, gearing, front grip, engine braking, handbrake force), turning untouched, awaiting their drive. Then three clips of a 1.6 car with the gas held (2026-12-12 night): **1.6 Step** is first on the buttons with their straight-line numbers (front-wheel drive, gearing for shifts at 135 and 217 km/h, a 7,500 limiter, the engine, front grip at one tyre temperature, the lever's force); the owner, mid-run: "make sure you are not making a corrupted loop of adjusting and just do what you know for sure", so turning was measured and written down (TUNING.md "1.6 Step") but not put in the car. Next: the owner's drive of 1.6 Step, then one turning number at a time, steering fade first.

**`drive-test`, the kit car on the old kit (2026-12-12):** the owner on the 1.7.2 kit cars below: "this doesnt match at all and im really confused. why is the settings different and the dash look completely different? please before we continue get a good understanding of all the avaialble chasis on roblox first". Read and measured since: the other game (the most played hajwala game) is the old 2017 line of A-Chassis with very little tyre grip, under its own dash and drive panel. The owner then recorded a straight launch and one arrow tap with hands off in that game (`straight.MP4`, `tap_turn.MP4`, untracked), and the three 1.7.2 cars are replaced by one: **Kit Classic**, the A-Chassis 6.81T kit, front-wheel drive, traction control off, every number set to those two recordings (`src/shared/KitTune.luau`, TUNING.md "The kit car"). Against the recordings: the launch matches second for second (132 km/h at 10 s, shift at 10.3 s), coasting 3.3 against 3.5 km/h a second, the tap's first 2.5 s match (9°, 21°, 80° against about 10°, 30°, side-on), then ours spins a full turn where theirs stops at about 150°. The old kit has no phone buttons and a big desktop dial (the owner: "i cant test on phone cuz there is a huge speedometer and no buttons for me to use"), so on a phone client `KitTouch` hides the kit's panels and draws arrows, GAS, BRAKE, LEVER, D / R and a small readout that press the kit's own keys; checked in the device emulator, not on a real phone. **The kit is in the place, not in git:** `ServerStorage.AChassis681T` (asset 1218274008) with `scripts/kit_patch.luau` run once. Also left in the place: `AChassis172_Official` (no longer used) and two study copies, `AC681T_Read` and `AC6C15_Read`; delete them when the owner says. Their dash and drive panel are not built. Measured by harness on the Kamri; nobody has driven it.

**`drive-test`, the kit cars (2026-12-12):** the owner on the Tuner modes: "horrible and not what im looking for. at all"; they are removed whole (6d54335, reverting 45b2d2b). A screenshot of the other game's drive panel then showed its car is front-wheel drive with traction control switched off (I had read all-wheel drive), and the owner agreed to the real kit on a test car: "rebuild these with no previous bias - only using this new info and maybe the screen recording a bit. and make another switch button(make it blue)". So the blue KIT tab while driving (Z) builds a real A-Chassis 1.7.2 car with your car's body, in the other game's three layouts (Kit Front, Kit Rear, Kit All), then gives your own car back. The kit runs on its own scripts and numbers; only what the screenshot and the recording show is changed (`src/shared/KitTune.luau`, TUNING.md "The kit cars"). Kit Front against the recording: launch 14.0 km/h a second (14.5), second gear on the limiter in a slide (the same), a 0.32 s arrow leaves it 22° to 26° out and held (22°). **The kit is in the place, not in git:** `ServerStorage.AChassis172_Official` (asset 13999609938) with `scripts/kit_patch.luau` run once; delete that model and the tab and the cars are gone. Our HUD, camera, scoring and sounds do not run on a kit car. Measured by harness on the Kamri; nobody has driven it; the kit's phone buttons were not pressed. Before launch: decide whether the kit stays in the place at all.

**`drive-test`, the kit mode (2026-12-12):** the owner drove the four recordings' modes ("again are not great") and gave a new recording of a popular Roblox hajwala game to analyse and replicate "exactly", without earlier bias. The game is the A-Chassis kit: stock ratios and shift points, all-wheel drive on stock wheels (0.41 grip), with a much taller final drive, no steering fade at speed, the weight in a small block, traction control not limiting, and a Turbo button (85 to 171 km/h at once). The mode is "Kit Hajwala", first on the CLIPS tab (N), on the physical drive with the kit's shift rule, rack, counter-steer and Turbo (T) added as settings (`CarConfig.physical`). Launch, gearing, Turbo and shift points match the recording; the two big slides match on turn-in and differ on how long they hold and when they come back. TUNING.md "The kit mode" has what was read, the recording-against-game table and the knobs (`frontShare`, `counterSteerAmt`, `wheelMassKg`). No phone Turbo button yet. Measured with the harness on the Kamri; awaiting the owner's drive.

**`drive-test`, the tap modes (2026-12-12):** the owner on the kit variations: "too much bias and incluence from our other modes ... create some new ones with no influence from our previous desisions. just based on the a chasis and the ... video. look at not only the car but also how the left/right steering is being tapped". Three modes, now the first three presses on the CLIPS tab: Kit Tap, Kit Tap Whip, Kit Tap Calm. Each is the kit mode's car with only the kit's own rules and numbers (the drive's split, the lock, the rack's two speeds, the steering fade); none of our assist rules. New in them: the arrows reach the rack as pressed, as in the kit (`CarConfig.physical.rawArrows`; keys and the phone's arrow buttons). Tuned by playing the recording's own presses into the car: the first swing now stops at 78° to 106° and is straight again at 12.0 to 12.6 s (the recording: 85°, 12.1 s; the kit mode: 107° to 113°, 13.3 s). Not matched: the recording's car rests side-on and at 57° hands off, ours pass through; a long arrow held after the car has come back still spins it. TUNING.md "The tap modes" has the reading of the taps, the tables and the knobs (`frontShare` first). Raw arrows were checked on the input code only, not with a real key or the phone's buttons. Awaiting the owner's drive.

**`drive-test`, the kit variations (2026-12-12):** the owner drove the kit mode ("closer but still not great, stick with the a chasis but create some more unique non biased modes") and three variations of it followed on the CLIPS tab (fourth to sixth now): Kit Hold (a held wheel rides side-on at about 80° and cannot spin), Kit Glide (the same rule on the kit's own car, 55°) and Kit Spin (a held wheel is a 360, and the rack catches it hands-off). They add four numbers to the physical drive's rack (`counterSteerAngleDeg`, `counterSteerLeadSeconds`, `counterSteerStopDegPerSec2`, `counterSteerHoldDeg`). Measured by harness on the Kamri only; awaiting the owner's drive. TUNING.md "The kit variations" has the tables and what falls short (the car leaves its line in a long slide; Turbo is still the T key only).

**`drive-test`, the recordings' modes (2026-12-12):** the owner drove the front-wheel-drive modes ("again no good. please look at all the videos i have uploaded to this folder and create a drift mode for each type i uploaded"). The six recordings are four kinds of driving, so there are four modes on their own CLIPS tab (N; `ClipModes`), all tunes of the arcade drive: Hajwala Game (the Roblox hajwala game recording: side-on in half a second, held, speed kept, camera behind the path), Cut-Up (the sim clips' weave as last measured), Street Racer and City Grip (the two November 11 recordings, which are grip driving with a little tail). Readings and measurements: TUNING.md "The recordings' modes". Awaiting the owner's drive.

**`drive-test`, the front-wheel-drive modes (2026-12-12):** the owner drove the three Physics feels ("nah none of these really hit ... needs to be way faster way looser at the back FWD mimiking real hajwala ... completely fresh modes - put a sepperate button for these ones"). Five modes on the same real wheels, on their own button (the top row's FWD tab while driving, or J; `src/shared/PhysicsModes.luau`, the attribute `PhysicsMode`): FWD Glide, Loose, Whip, Pendulum, Real. Front-driven, a tail at 0.3 to 0.45 grip, fronts that swivel to face the way the car travels (Real excepted) and a damper on the tail's swing. Measured with the harness: 0-100 in 4.5 s, 251 km/h at 12 s; a held wheel holds a 70 to 113 degree slide at 101 to 105 km/h from 112; let go, straight in about a second. TUNING.md "The front-wheel-drive modes" has the tables. Waiting on the owner's drive; the knobs are `yawDampNms`, `yawDampFreeNms`, `rearFriction`. The three Physics feels stay on the DRIFT tab.

**`main` is the only branch** (tidied 2026-09-22). Everything from `phase0-vehicle`,
`phase2-rig-body`, `phase3-cars` and `mobile-perf` is on it; those branches were fully merged
and deleted. Work happens on `main`, or on a short-lived branch merged back into it.
`car-lights-sounds` (lamps, horn, ignition, the store engine sets, the Batrol and Kruzer 80)
was merged into `main` and deleted on 2026-09-25.
`car-ls430` (the Lekzas) was merged into `main` and deleted on 2026-09-26.
`car-crownvic` (the Krown Vik and Krown Vik Fleet) was merged into `main` and deleted on 2026-09-26.
`plates` (number plates: Saudi, cash, unique registry; spec and plan in docs/superpowers) was
merged into `main` and deleted on 2026-09-27.
`plates-dubai` (Dubai, Abu Dhabi and Kuwait plate styles; the Kamri's grille badge spot filled; Kamri and
Lekzas front plates on the bumper) was merged into `main` and deleted on 2026-09-27.

**`drive-rework` (2026-11-27, branched from `ui-sunset`'s head of that day; local, not pushed or merged):
the driving, reworked.** The owner, setting the UI aside for a while: "make a new short term branch on top
of this - i want to rework the driving". Short-lived: it carries all of `ui-sunset` (so `store`,
`ui-polish` and `monetization` under it) and is meant to go back into it. The brief came the same day with three clips of a sim car cutting through highway traffic
(`ig_vids/`, untracked: 100 MB of screen recordings): "study those videos and then replicate that
exact drivestyle in my game ... you can make a coupel variations". Built as the arcade drive's new
tune, **the weave** (`CarConfig.arcade`, four laws added to `VehicleSim/Arcade.luau`: the swing's
pace, an angle that opens while held, the thrown wheel letting go at once, and a line that keeps a
weave in its lane; the camera stays put and looks down the road in a slide): slides that land near
25 degrees and open to 40, across in two thirds of a second, straight in 0.4 s, six even swings
within 3 m of their lane where the tune before went 68 m. TUNING.md "arcade" has the clips' timings
and the measured tables. Then, asked to "test it to make sure it drives exactly like the videos - if
not - rework it", the same manoeuvres were driven with real touch input, recorded and read the clips'
way, frame by frame: the slide in and the return already matched; a swing across landed too soon
(now shallower, `flickDipShare`), the swing was a touch quick (`swingRateDegPerSec` 125) and a slide
cost too little speed against the clips' dash (`driftDragG` 0.5). The same test found that a held
arrow could not steer the car at highway speed (the line held the path where it was, and the nose
swinging past straight gave back what little a slide turned it): the line now walks toward the
nose's side (`lineWalkDegPerSec`) and the slide lands softly, so a 1 s press turns the car 2.5
degrees and keeps it. TUNING.md "Tested against the clips" has the side-by-side numbers and what
still differs. Then (2026-11-28) "still doesnt seem the same as the video, remove all pervious
bias": read again measuring the camera's own turn, the clips' camera turns toward the car's nose
and the car sits off centre, so the angle read off the outline had been the car's turn in a
turning frame. CHASE is now the clips' camera (closer, level, fixed 75 degree view, following the
path and looking toward the nose; the old CHASE is HIGH), the slide 40 degrees with no opening, and
the feels Weave Tight (clip 4, 33) and Weave Wide (clip 2, 47) beside it; Weave 27 Nov keeps the
first weave. TUNING.md "Read again from scratch". Then (2026-12-05) "they are not like the video and do
not grant the same level of control": sliding, the wheel now steers the path (`steerPathG`, the line
off), so a right, a beat, a left takes a lane and lands straight in it (3.2 m, -0.3 degrees; the 28 Nov
weave 0 m) and a held slide goes where it points. TUNING.md "The wheel steers the path". The same day the CHASE camera followed the clips' way and the slide went
gentler ("lot of wierd camera modvements and ratios"), and then, "still sucks. literally i want the old
hajwala feel i had before this with more control": the main tune is the old hajwala tune again, its
camera too, with the nose answering sooner, the wheel steering the path and the nose slowing in time
(TUNING.md "Hajwala again, with more control"). Feels on I and the phone's DRIFT tab: Hajwala (main),
Hajwala Quick, Hajwala Old (narrowed to three by the owner the same day, then smoothed: the
quicker nose was "to snappy", TUNING.md "Smoother, and CLIP removed"); CAM: CHASE, CHASE 28,
CLOSE, FAR, DRIVER (CLIP removed). Waiting on the owner's drive: the knobs are `steerPathG`,
`angleResponseSeconds`, `yawBrakeShare`. Not done: any traffic to cut through (the clips' other half), a
closer camera (CLOSE on the CAM button is the nearest to the clips' framing), any car but the Kamri
measured on it.

**Where `ui-sunset` stands, 2026-11-27 (the owner: "take note of all these UI changes and ill come back to
them in a bit").** All of it is local and unpushed. What is settled, and what waits for the owner:
- **A phone's garage** is `GarageFrame` "tiles": two thumbs' grid of tiles at the left and the pins frame's
  panel at the right, each made from that frame's own code, the panel's cards showing every item the
  store's way (`UI/Components/ItemPicture`, shared with the store's drops). UI_SYSTEM.md "A phone's garage
  as tiles and an opened sheet" has the whole day's turns. Its polish is "glass", the owner's pick of
  2026-12-06 (`GaragePolish`; the LOOK chip and the Studio LEFT chip gone). The owner's phone has not seen the
  item pictures or the card-corner fix. A sub-tab is 25 px tall there, left alone on purpose. Kept behind
  attributes, not wanted now: `GarageRail` "wide", `GarageTiles` "opened" / "rows3" / "balls" / "buywide",
  `GarageArt` "flat", and the four older frames by `GarageFrame` alone. **2026-12-06** (back from
  drive-rework): the owner narrowed the frames to two, "tiles" (every LOOK polish kept) and "pins", both
  with the tiles' right side, so LAYOUT walks only those and pins' cards show the item pictures. **Waiting:**
  tiles or pins (LAYOUT still walks the two). EXHAUST's angles are picked: flames A, tips B
  (UI_SYSTEM.md "EXHAUST's angle"). The same day the garage went indoor (Sundown's room, doors shut, the light from overhead) and, after
  rounds of rooms, was narrowed by the owner to four, then to Majlis Garage, the main look (Old Garage, Body Shop and
  Collector behind T and the GarageTheme attribute; the ROOM chip gone; TUNING.md "Narrowed to four"). 
- **The Majlis Garage HUD & cards** were polished and locked in (2026-12-07):
  - **Left menu (`GarageRail` = `"clean2x"`):** Borderless 2×3 smoked-glass parts grid (`PAINT`, `WHEELS`, `PLATES`, `LIGHTS`, `SUN STRIPS`, `EXHAUST`) nudged slightly downward for breathing room under the top bar, with warm dusk-amber `MY CARS` anchored at the bottom-left flush with `REV`.
  - **Top chrome & REV (`GarageChrome` = `"left_rev"`, `GarageRev` = `"simple"`):** `< BACK` + slanted `KAMRI [FWD]` docked side-by-side in the top bar (never overlaps zoomed rear/plate shots), and a clean borderless smoked-dusk `REV` pill beside `MY CARS` that triggers a short `0.35 s` rev-up (`Rev.blip()`) and shoots exhaust flames after each tap (no impact-wrench drill sound when changing exhaust tips/flames). All tester chips (`LEFT`, `POS`, `CARDS`, `REV`) are removed; older rail/chrome/card modes stay reachable via attributes.
  - **Right-panel cards (`GarageCards` = `"polished"`):** `MY CARS` uses `Make.painted` car cutouts + lifted ground shadows over a warm dusk glow with top-right drivetrain chips (`FWD`/`RWD`/`AWD`); `PLATES` renders full-scale `2.15:1` GCC plates with real formatted plate codes (`RRR 7440`) and region chips (`KSA`, `DUBAI`, `ABU DHABI`, `KUWAIT`).
  - **Parked for Future Turbo Pack (`GarageRev` presets in `src/client/Garage/Rev.luau`):** Hold-to-rev motorsport `REV` button styles built during this pass — borderless Dusk Ember (`ember_clean`, `ember_accent`, `ember_text`, `ember` with live RPM strip) and Orange-Rimmed Smoked Dusk (`rim_clean`, `rim_text`, `rim_bar`, `tacho` with 6-segment live tachometer) — are kept intact in `Rev.luau` (reachable via `GarageRev` attribute) to reuse for a future Turbo Pack / boost gauge feature.
- **The driving screen's top row** is settled (2026-12-07): `tile_dusk_tint` — borderless 42×42 dark-dusk
  squircles with upright `STORE` / `CARS` / `TUNE` micro-labels, a subtle warm dusk-amber wash on `STORE`
  (no notification dot), and cool dark dusk on `CARS` and `TUNE`. The `ROW` and `COLOR` tester chips are
  gone; every other tile look and colour scheme stays reachable via the `TopRow` and `TileColors`
  attributes. Verified live in Studio Playtest that `Popouts` (`DAILY CASE FREE`) clears cleanly beneath
  the third tile.
- **Concept rounds closed without a build:** garage8, garage9, garage10 (layouts), garage12 (finishes: "too
  agressive ... just a polish"). The owner's word that day, kept in memory: polish a settled screen as small
  variations in the game, not as generated pictures.
- **Before launch:** `CaseConfig.unlimited = false`.
- The references page with every round and every built capture: claude.ai/artifact/XUKJTd83XEf3V3WZ8NWCxv.

**`ui-sunset` (2026-11-11, branched from `store` at `53ad962`; local, not pushed or merged): the UI
overhaul, phase 1 only.** The owner's brief: "Overhaul the game's entire UI so it looks premium, smooth
and cohesive, like a top mobile racing game, in our own 'Sunset hajwala' style", in four phases with a
stop for approval after the first. So far one document, `docs/ui-direction.md`: the audit of every
screen, what the twenty references in `materials/` teach, the direction (one car-hero frame for every
menu screen, the spec's palette, one theme and one component set) and twelve questions for the owner.
Nothing is built. `store` also gained, the same day, the presentation pass from
`ref/garage-store-presentation.md` (held REV, the reveal by tier, the daily case as a toolbox, your car
on the store's stage; the smoke wipe and the garage's light effects were built and removed).

**`store` (2026-11-11, branched from `ui-polish` at `99ecab9` with `monetization` merged in; local, not
pushed or merged): the full store.** The owner: "right now its showing the plates but plates should be an
element of the store as a whole ... construct a full store for me ... use best roblox practices" (from
`ref/STORE_DESIGN.md`), then "make everything asthetic also, not too blocky or anything and way more
dynamic". Asked, they chose: build on `ui-polish`; Robux buys items and passes directly (the 5 Nov cash
packs are gone); keep the daily case, cars for cash, the 10x earning and its prices, and the two passes.
Design: `docs/superpowers/specs/2026-11-11-store-design.md`. The top bar's STORE opens TODAY (a hero for
the week's set, the free case, the day's drops as cards: `Menu/Shelf.luau`), PLATES, CASE (it was DAILY)
and PASSES. A rotation every server agrees on from the clock (`Store.luau`, `StoreConfig.luau`): 4 cash
drops and 2 Robux looks a day, a set a week, each back within a published time; a wishlist; TRY ON into
the garage; spending and the store's funnel logged (`Analytics.luau`). Sixteen drops (eight were the
always-on rare items), five Robux looks and five sets; the thirteen new items' colours are unseen. Product
and pass ids are 0 until the owner makes them (a live game then shows the cash shelf only and no PASSES
tab). TUNING.md "Store" and UI_SYSTEM.md "The store". It carries `ui-polish` and `monetization`, so
merging it into `main` brings both; `drive-feel` and `drive-feel-scrappy` branch from `ui-polish` and do
not have it.
The same day, from two reference recordings the owner added (DRIVE: Highway, Driving Empire: "chose
starter car ... a license plate roll"): **the welcome** (`client/Welcome.luau`). A new player picks one of
three starter cars free (`ShopConfig.starters`: Kamri, Sonatta, Akord; the cars re-priced for today's
catalog), then picks a country and rolls a first plate, free and once (`PlateConfig.roll`, `PlateAction
"roll"`), and spawns in the car with the plate on. Notes on what the two games do:
`docs/superpowers/specs/2026-11-11-welcome-design.md`.

**`ui-polish` (2026-11-09, branched from `garage-aesthetics` at `fb048c9`, so it carries that branch's
garage looks; local, not pushed or merged): the PC pass over the whole UI, and the shop.** The owner: "do
some research on my game as a whole and try to perfect the UI even more for both mobile and PC. i think
mobile is a good place but PC needs some work still ... make a couple versions if needed. after that work on
the shop also as well as the garage if needed. for each make a couple variations that are equally well
thought through". An audit of every screen on a 1098x668 PC and an 844x346 phone (UI_SYSTEM.md "The PC
pass"), then:
- **For every PC screen:** the pointer is answered (`Hover`: every pressable lifts under the mouse); the
  keyboard works the menu and the garage (`Garage/Looks/Keys`: arrows, ENTER, Q and E, 1 to 9, BACKSPACE, C)
  (a line of keycaps saying so went on 2026-11-10: "remove this"); the cash tag is a PC's size (0.066 of the height, was a phone's 0.096);
  the top row's tabs are smoked so their words read over the sky; the panels take the screen (1232 wide).
- **The menu, the shop and the garage on a PC: two looks each, then the owner's picks** (2026-11-09: "current
  defaults are all good, keep those and remove the others"): SHOWROOM (three cards across) over GRID, the
  SHELF (plates for sale under your own, a PC's tier chips to narrow them) over COUNTER, SHOWCASE over DOCK.
  The others and their Settings rows were removed (UI_SYSTEM.md "The picks"). Then SHOWROOM on a PC "taking
  up too much space": three sizes tried (COMPACT, SIDE, FULL) and a
  SIZE tester; the owner picked 95% of FULL (2026-11-10), and the rest went.
- **Settings:** its third column ran out of the panel on both screens (554 px of rows in 516 on a PC, 411
  in 266 on a phone); a PC's board is four columns that fit, a phone's third column scrolls.
- **The garage on a PC:** the pointer and keys in SHOWCASE, the peek (the item under the pointer on the car).
- **No small lines** (the owner, 2026-11-09: "get rid of everywhere this small useless text that is typical
  of ai generated UIs"): the cars' blurbs, the plates' line and idle form hint, Settings' note and row
  words, the garage's "Previewing" / "On your Kamri" are gone, and CUSTOMIZE is back in the box's bottom
  right on a PC (UI_SYSTEM.md "No small lines": what went, what stayed and why).

**`garage-aesthetics` (2026-11-09, branched from `main` at `357a330`; local, not pushed or merged): the
garage's interior and lighting** (the owner: "work heavily on the garage aesthetics ... the interior ... the
lighting ... reflective of a tripleA title"). Interior looks in `GarageThemes` (T in Studio): three cozy
workshop looks, Tungsten main, After Hours and Golden Bay (the owner chose "an actual garage" but "more
cozy"; then picked Tungsten, "too dark", so it was brightened with a shop light on the car, its first cut
kept as Tungsten Low and a brighter pass as Tungsten Bright), and the first cut's Studio, Gallery and Workshop, each with its own view lights, a studio skybox for the paint, grading and depth of
field, and a soft shadow under the turntable car (TUNING.md "GarageThemes").

**`car-customization` (2026-11-08, branched from `main` at `ec8cb4d`; merged into `main` by fast-forward on
2026-11-09 at `5570e56`, not pushed; the owner: "ok now merge these changes onto main also"): more
car customization, tried on the Kamri (`kamri07`) first** (the owner: "for testing and development
purposes rn we will work on only the camry"). First: paint that catches the light (`PaintLooks`, TUNING.md
"PaintLooks"): the Sunset sun raised to 17.5 and, on the Kamri out in the world, the five garage finishes
retuned so each reads apart (2026-11-09; the first cut's clear coat made factory look like gloss), with
side variants on Studio's B.

**`first-person-arms` merged into `main` by fast-forward on 2026-11-08 at `68db38b`, not pushed**
(the owner: "ok this is all good now merge this branch onto main"). It took its whole line into
`main`: `drift-mechanics` (the arcade drive), `first-person` (the DRIVER view), `car-search` (the
five store cars and the uploaded pieces) and the arms experiment itself (client `CockpitArms`,
TUNING.md `camera.firstPerson.arms`; ARMS in SETTINGS switches them off). It also brought the
Hatch, Pickup and Cruiser's removal, first person for the Kamri, Lekzas and Batrol
(`tools/carbody/wheelcut.py`), the car menu photos and the working dash gauges (`CarDashes`).
The local branches are kept for now.

**`drift-mechanics` (2026-11-06, branched from `main` at `24b259d`; merged into `main` 2026-11-08 with `first-person-arms`):
the arcade drive.** The owner: "please just perfect the drifting here ... it needs to feel really
good for like the 10 year olds that are going to play this". `VehicleSim/Arcade.luau` replaces the
tyre model and every drift assist with a few continuous laws (TUNING.md "arcade"); two-wheel
driving still runs on the tyres. Side variants Main, Wide, Snappy and the old tyres
(`ArcadeFeels.luau`, I in Studio, the DRIFT tab on a phone). The earlier drive experiments (`five-drives`, `physics-drives`,
`natural-drift`) and the monetization work (`monetization`) are separate local branches.

**`ui-flow` (2026-10-12, branched from `tweaks-2` at `b2166f3`; merged into `main` by fast-forward
on 2026-10-14 at `9e46cea`, not yet pushed; the local branch is kept for now): the whole phone UI as
one frame.** The owner: "string together the entire UI from here for mobile. make
a couple different complete layouts but just stop it from being so choppy and disconnected". The
menu (`src/client/Menu`: CARS, PLATES, SETTINGS) draws through the garage's layouts, so the menu and
the garage share the words, EXIT, the HUD's own coins, the column, the action and one motion; one
layout choice (`UiLayout`: SHOWCASE, GLASS, FRAME, DOCK) for every screen. The car picker's layouts
(COMPACT, SHOWROOM, STRIP) and the old PLATES and SETTINGS panels are gone on this branch (they are
on `tweaks-2`). CARS and PLATES are then the old picker's SHOWROOM (two panels, its wide cards, a CARS | PLATES
switch, CUSTOMIZE on the car's stage; PICKER, FRAME, a side RAIL and a CUSTOMIZE button were tried
and went), and SETTINGS the BOARD (one panel: time-of-day tiles, HUD finish cards, the camera and
HUD layout as slanted choices). UI_SYSTEM.md "One frame for every screen" has the whole of it. Its last five commits were the owner's phone fixes, tested
one by one on `mobile-fixes` (deleted after merging): landscape lock, EXIT on the top row while driving,
tabs 40 tall with the art at 2x, the garage doorway as a box you are in at any speed, and MY CARS boxes
one size per tab.

**`desktop-ui` (2026-10-14, branched from `main` at `71b0fda`; merged into `main` 2026-10-14 by fast-forward at `65b3ecd`, not pushed; the local branch is kept for now): the PC screen.** The
owner: "put a small guide on which keys are for what", "the odometer and stuff should go on the
right", "the buttons and everything needs to be redone and spaced for pc", "make a couple different
full UI options ... implement them in game for me to switch between". Three desktop layouts (DASH,
STRIP, CLUSTER, at `a669f1a`) of where the readouts, the key guide (`HudLab/KeyGuide.luau`) and the
top row's tabs go; the top bar on a desktop with the keys on its tabs, the CARS button gone. The
owner picked DASH and asked for polish and variants, so the layouts are now DASH, DASH THIN and DASH
FADE (`HudLab/Desk.luau`, K or Settings' PC LAYOUT rows): the dial bottom right in all, the key guide
faint in three forms, the tabs' keys centred and light. UI_SYSTEM.md "The desktop HUD" has it; the canvas "Hajwala desktop
HUD" the drawings. The garage on a PC: 22 px margins; three sizes of SHOWCASE and three price
styles for its blocks were tried (K and J cycled them, `c9c6646`); the owner picked BIGGER and
BAND and had the others and the keys removed, so a PC's SHOWCASE is at BIGGER's numbers with the
price on a band. UI_SYSTEM.md "On a PC" has the numbers.

**`tweaks` (merged into `main` 2026-10-04 by fast-forward, pushed; the local branch is kept for now):
auto-flip and tyre smoke.** A capsized car is rolled back onto its wheels by a real torque about its long
axis (client and shared `AutoFlip`, `CarConfig.autoFlip`): steer and it heaves up off its edge and drops
onto its springs, even while it still slides; untouched, it rolls itself after 0.8 s at rest; the old
scripted roll is only the last resort for a car wedged where it can't roll. White tyre smoke from a
per-wheel tread-heat model (shared `TireHeat`, client `TireSmoke`): drifts, lock-ups, handbrake and
burnouts smoke, grip doesn't; it builds in and tails off; heat follows each tyre's load; every player
sees every car's smoke through a server-stamped `TireSmoke` attribute (`CarControls`). Roblox's
realistic smoke texture; road smoke laid by distance from the live contact patch as a continuous trail
(trail and wisps, a billow, a faint haze on a light breeze), hidden by the car's body (ZOffset 0.15 m);
the fronts' load shares swapped at the owner's request (`frontLoadSwap`); tan dust instead of smoke on
sand or dirt, its settings kept exactly as the owner signed them off. Specs in `AutoFlip.spec` and
`TireHeat.spec`; tuning history in TUNING.md (autoFlip, effects).

**`exhaust-flames` (merged into `main` 2026-10-05 by fast-forward and pushed with it; the local branch
is kept for now): exhaust pop styles.** The owner asked for "different exhaust flame variants but really cool ones" with audio "like the
sputter". Three new styles plus today's look as Classic (`ExhaustStyles`): Crackle (the default; a
thinning, irregular string of cracks), Blue Flame (even cracks, blue-violet torches) and 2-Step (an
even machine-gun beat). A fourth, Anti-Lag (a few big bangs and fireballs), was taken out completely
at the owner's word on 2026-10-05 ("get rid of the anti-lag one completely for now"); its last
version is commit `ca776e7`. A seeded rhythm (`ExhaustSputter`)
makes each burst; every pop is a real pop cut from a measured Creator Store recording
(`Sound.PlaybackRegion`) with its animated flipbook flame and a pooled flash light on the same frame
(`ExhaustPops`, `ExhaustFlames.flame`); the relay is one message a burst, rebuilt from its seed on every
client. In Studio, P cycles the style. Spec, research and plan in docs/superpowers
(`2026-10-04-exhaust-flame-*`); measurements in TUNING.md (`ExhaustStyles`). The owner tried them in
Play ("i think they work great") and asked for the rest to be merged. A final whole-branch review found
no critical issues; its fixes (texture fallback, the flash light's range, Classic's count, 2-Step's
beat, stale docs) went in before the merge. Open for the owner: the pop volumes (set by measured
peaks, not by ear). The styles became garage flames on `garage-tyres-flames`.

**`drift-feel` (2026-10-05, branched from `main` at `2d3e066`; merged into `main` the same day with
`drift-overhaul` and `speed-feel`, and deleted): drivetrains, drift styles, the feather and the drift
flutter.** The owner asked for the drift to differ by drivetrain
with several styles each to try in game, and for "the ability to kick off the exhaust during a drift
where the flames would also flutter". The sim drives front, rear or all four wheels
(`drivetrain.layout`; rear drive is the old path exactly); the Kamri and Hatch are front drive, the
Batrol and Kruzer 80 four-wheel drive, the rest rear drive. Seven styles (`DriftStyles`): Classic,
Power Over and High Angle on rear drive, Handbrake and Lift-Off on front drive, Rally and Drift Mode
on all-wheel drive, picked in the menu's Settings tab (per drivetrain, for the session) or with O /
Shift+O in Studio; none touches the lever, so the lever 360 measures 2.4-2.6 s on every one. A short
lift mid-drift (a feather) no longer ends the drift, and fires the exhaust style's flutter (dense
pops, overlapping flames) instead of its burst. Spec, research and plan in docs/superpowers
(`2026-10-05-drift-feel-*`); measurements in TUNING.md (`drift`, `DriftStyles`). Open for the
owner: which style each drivetrain defaults to, whether the choice is saved to the profile, front
drive's slower launch (0-100 4.2 s against 3.65), and the catch that now waits out a feather
(0.59-0.68 s against 0.53).

**`drift-overhaul` (2026-10-05, branched from `drift-feel` at `8574a08`; merged into `main` the same
day with `speed-feel`, and deleted): the drift overhaul.** The owner asked for "a full overhaul and perfection of the drifting system ... from throlle
bursts to stable trifting and the standdard hajwala 360s" with modes per drivetrain, and to keep the
sideways drifting "within the highway boundries". The line (`VehicleSim/Line.luau`) keeps a held slide,
a chain and a 360 on the highway (a held slide went 79 m sideways in 4 s; now 0-13 m by mode); in the
new modes the throttle sets the angle (gas widens, a lift tightens and flutters, a stab kicks with a
surge of drive), the wheel's into-dial is slower and capped, and new entries (power-over, the
double-tap clutch kick, the brake tap, the pivot) belong to their modes. Twelve modes: Hajwala, Kick,
High Angle (rear); Tafheet, Lift-Off, Pivot (front); Rally, Drift Mode, Tatweef (all-wheel); and
Classic on each, the drift-feel default kept for A/B. Studio's `DriftLab` attribute tries numbers live.
Research and design in docs/superpowers/specs (`2026-10-05-drift-overhaul-*`); measurements in TUNING.md
(`drift`, `line`, `DriftStyles`). Open for the owner: the defaults per drivetrain, how strong the line
is (`line.hold`), and whether the choice is saved to the profile.

**`speed-feel` (2026-10-05, branched from `drift-overhaul` at `78d12c3`; merged into `main` the same
day with `drift-overhaul` and `drift-feel`, and deleted): the driving made faster and made to feel
faster.** The owner: "overall game driving feels pretty slow ... needs to
feel at least 50% faster if not 2x", and chose both. More torque on every car (`drivetrain.powerScale`, 1.6),
a sixth gear, the top speed 330, a launch grip off the line; a wider speed view, a camera that no longer
trails a fast car, a faint high-speed shake, faint screen-edge speed lines and a wind roar
(`client/SpeedFeel`). Measured in TUNING.md (`drivetrain`, `camera`, `speedFeel`). Open for the owner:
whether earnings should be held level (`scoring.referenceSpeedKmh`), the wind sound (picked unheard),
and how strong the lines and shake are.

**`garage-tyres-flames` (2026-10-05, branched from `main` at `3b4116b`; merged into `main` with
`garage-polish` on 2026-10-06, and deleted): drift modes as tyres, flame styles as garage items.** The owner: "make the differnt driftmodes we made different
tire options in the garage instead of drift options in the car menu. by default start all at classic
... same for the tire flames. have classic be the default and the other flames purchasable in the
garage". Two new cosmetic slots, `tyre` and `flame`, appended after `tint` so every saved look reads
the same. Every car starts on Classic tyres (its drivetrain's Classic mode) and the Classic flame
(now `ExhaustStyles.default`); the nine other modes are tyres at 25,000 that fit only their
drivetrain (the server refuses the rest), and Crackle, 2-Step and Blue Flame are flames at 20,000,
30,000 and 40,000. WHEELS shows the car's tyres under its rims with the showing tyre's blurb; EXHAUST
shows the flames under the tips, and REV plays the flame showing. The DRIFT MODE section left the
Settings tab. This settles three open calls: the drift defaults (Classic), saving the choice (per car,
with the look), and whether flame styles become garage items (yes). Studio's O, Shift+O, P and
`DriftLab` still override what is fitted. Checked in Play: the rows and preview drew, buy and fit
worked, a rear-drive tyre was refused on the front-drive Hatch, and the fitted tyre and flame resolved
to their mode and style; specs 12587 passed, 14 failed (the VehicleRig baseline). Open for the owner:
the prices.

**`garage-polish` (2026-10-05, branched from `garage-tyres-flames` at `2c9f3ca`; merged into `main`
on 2026-10-06, and deleted): the garage made to go to each part.** The owner: "when selecting exhaust tips or flames, it should like
zoom into that part and for the flames, shoudl do a quick play of it ... overall improve and polish the
garage", choosing panel layout and sound and motion on top. Close camera shots per part
(`GarageConfig.shots`: the wheel, the windows, each lamp corner, the windscreen, the plate, the
exhaust), the car turned and held, the camera eased in; a drag goes back out. Tapping tips or a flame
plays a burst once the camera is there; headlight colours blink the lamps; TAIL LIGHTS has the brake
lights on. Sub-tabs replace the title rows (PAINT: COLOUR, TINT; WHEELS: RIMS, TYRES; LIGHTS;
EXHAUST: TIPS, FLAMES, REV); the badge moved onto the tile's corner, so cards are shorter. Sounds
(tab, tap, an impact wrench on a fit, a cash register on a purchase, error; picked unheard), a press
and pop on cards, the cash counting down, the grid sliding in. Spec
`docs/superpowers/specs/2026-10-05-garage-polish-design.md`. Light testing at the owner's word: specs
12682 passed, 14 failed (the VehicleRig baseline, on the branch and again on `main` after the merge); in Play the wheel, tail and exhaust shots framed,
a Blue Flame tap fired its burst from the preview's exhaust as the camera arrived, no errors. Open for
the owner: the shots' framings and the sounds (by ear), and the phone layout (not checked).

**`garage-ui-overhaul` (2026-10-06, branched from `main` at `60cdede`; merged into `main` on 2026-10-10,
fast-forward, with `hud-variants` on top of it; the local branch is kept for now): the garage panel redrawn.** The owner (a /goal): "polish the UI of the garage, a complete overhaul to make the UI
look better and more organized + appealing. try different styles". Three styles were mocked in the
Client over the real garage (a boxed panel with a swatch grid, full-bleed paint-chip cards, and a
box-less shade with a list) and the hybrid built: no panel box but a shade that fades into the garage
(its tail lets drags reach the turntable), one header row (GARAGE and the Arabic, the cash, a close
button), the categories as a rail of words with a sliding sodium marker, sub-tabs as words with a
sliding underline, FINISH a PAINT sub-tab of its own (its pills took three rows), colours as a
palette grid and everything else as a list, each item's state a word under its name, and a foot that
names what BUY buys. The panel is 420 px (46% of a phone). Spec
`docs/superpowers/specs/2026-10-06-garage-ui-overhaul-design.md`; rules in UI_SYSTEM.md. Specs 12692
passed, 14 failed (the VehicleRig baseline). In Play (desktop and `ForceTouch`): every category drew,
15 paints in view (was 4), a tip and a finish previewed with the foot naming them, a purchase counted
the cash down with its toast, collapse and the close button worked, no errors. Open for the owner: the
look itself, and a real phone (a 350 px tall screen fits the rail only at 40 px rows; checked in a
mock, not a device).

**`hud-variants` (2026-10-07, branched from `garage-ui-overhaul` at `da2cfc0`; merged into `main` on
2026-10-10, fast-forward at `d6733eb`; specs 12692 passed, 14 failed, the VehicleRig baseline; the local
branch is kept for now): driving
HUD and phone-control variants to try.** The owner, on the theme mockups: "these really arent that
good... for the phone it should be actual gas/break pedals and whatnot. i need a way more alive UI",
then "just take refference from any of those games, make some better variants for me to try", then
"the 'art' looks pretty bad... would benefit from some sort of image generation or higher detail".
Three variants (`src/client/HudLab`), switched by the STYLE button on screen, U on a keyboard, or the
`HudVariant` attribute; CLASSIC is the old HUD and controls (Hud.luau and Touch.luau hand over while a
variant is on): PRO after CarX Drift Racing 2 (a steering wheel, brushed pedals, a pull handbrake, a
chrome needle tacho, a drift-angle scale), MIDNIGHT after Midnight Racing: Tokyo (glass pedals and
slider, a see-through dial with a red needle, a timing bar, chevrons toward the slide), ARCADE after
Driving Empire (glossy toy pedals, a thumb pad, an LED speed dial, a coin cash pill the banked cash
flies into). All three: pedals give part throttle low on the plate, the needle springs and trembles
on the limiter, numbers roll, the screen edge glows with the chain, Arabic shouts on a 360, a natl and
x3. The art is SVG in `art/hud/<variant>/` rendered by `art/hud/render.py` (resvg; headless Chrome
hung on this Mac) and uploaded from Studio; ids in `HudLab/Art.luau`. Checked in Play with
ForceTouch: every variant drew and drove, the art loaded; type check clean. Round two: the owner liked
ARCADE's layout but "feels really ai, need deep UI" and wanted "the actual odometer and stuff", so
cluster variants on ARCADE's controls (`ArcadeControls.luau`, gauges in `Instruments.luau`), art
rendered by `art/hud/kit.py` (height maps lit as materials: rubber, leather, chrome, glass) and
`parts.py`: KRUZER (Tokyo Xtreme Racer 2025, the Land Cruiser's amber cluster: needle tacho with an LCD
speed and odometer, gear window, telltales, an inclinometer for the natl, a drift-angle gauge, a
dot-matrix drift display), STREET (Initial D Arcade Stage, CarX Street: white-face tacho, peak needle,
shift light, odometer drums, big italic gear and speed, red LED board, drilled pedals, a missile switch)
and KABRIS (the box Caprice's cluster: sweep speedometer, C-to-H tyre gauge, text lamps, sliding gear
pointer, walnut, a vacuum-fluorescent score display, a spinner knob, a pull knob). The odometer starts at
a per-car used mileage and adds the distance really driven; tyre heat is a slide's, cooling with grip. Round
three (2026-10-08): the owner's own mobile layout from the mockups (`LayoutD.luau`, `StreetHud.luau`) in
STREET's look, as STREET D (machined) and GHOST (smoked glass). On 2026-10-10 the owner kept STREET D and
had every other style removed, CLASSIC included ("remove all the other HUD layouts we have and keep
this"): `HudLab` is now the only HUD and phone controls, and Hud.luau and Touch.luau only hand over to it.
Then (same day) "make a couple variants of the same deisgn i can cycle through", "2 natl buttons that
show up one left one right" and subtler opacity: three finishes of layout D (`Finishes.luau`: STREET D,
SODIUM on the game's own UI_SYSTEM palette, CARBON), cycled by STYLE / U / Settings; NATL◀ and NATL▶ over
the steer buttons as the Q and E lean keys (the NATL toggle and lean slider are gone); every hit box the
shape you see; see-through faces and slots. Then "add some life to the UI as a whole, its very plain and
boring right now and blocky": versions of the whole HUD (`Versions.luau`, the UI button / Y): FLOW (no
plates, a small floating score with a grace-ring badge, a coin chip the banked cash flies into), SIDE (the
score as a combo meter down the right), BOARD (as it was). The owner liked FLOW; the live controls (ripples,
glints, glows, pedal strips) and the coin's spin and pop went ("remove all the wierd effects"). Open for the
owner: which finish, and the layout on a phone.

**`garage` (merged into `main` 2026-09-29 with `garage-r3`, and deleted).** The UI design system
(UI_SYSTEM.md, UITheme, UIKit; menus and HUD moved onto it), cosmetics (CosmeticsConfig, CarLook,
per-car looks saved on the server, drawn on every client), the garage workshop on the pad's left
wing, the walk-in customisation view and its panel (buy with confirm, equip). Spec and plan in
docs/superpowers. Open owner calls: finish look (mirror chrome needs Future lighting or
SurfaceAppearance maps), prices, `lights.key.brightness`, paintable pickup and cruiser shells.

Round 2 on `garage` (2026-09-28, commits `dde1061`..`e95b019`, the docs pass, `992a021` and the drive-out hold fixes; spec and plan in
docs/superpowers, `2026-09-28-garage-round2-*`): one exhaust standard on all ten cars (stock
outlets, attached tips and pipes, `ExhaustOutlet` attachments); layered exhaust flames seen by
everyone (`ExhaustFlames`, relayed by `CarControls`) and the REV preview; driving into the garage
and leaving seated in the car (`GarageService`); four paints, two rim finishes, two decals and
window tint, with Economy codec tests. Final Play pass: drive-in, buy and equip, REV, leave
seated, flames at speed, walk-in and the phone layout all worked; specs 3058 passed, 14 failed
(the VehicleRig baseline). One drive-out in five left the car on its side; fixed in `992a021`
(the car is held anchored through the seat until the driver's sim runs): 16 of 16 clean after,
dip at most 0.01 m. Still open for the owner: upshift and limiter pops (off by default), tint's mixed-version rollout,
and the pickup's pipe through its bumper.

**`garage-r3` (merged into `main` 2026-09-29, fast-forward, and deleted): garage round 3, branched
from `garage`.** Commits `0ee650f` (spec and plan) through the final pass ("Garage round 3: sun
strips rename, docs, final pass"); spec and plan in docs/superpowers, `2026-09-28-garage-round3-*`.
Exhaust tips modelled in Blender (rolled, quad pair, slash titanium, the new Big Oval) on EditableMesh
templates with a cylinder fallback and an optional uploaded-mesh path; pipes routed up into each car
(`riseM` per car); the windscreen strip moulded to each car's glass as 14 slats and renamed SUN STRIPS
in the panel (ids and the `decal` slot key unchanged). Final Play pass: drive-in, walk-in and two
drive-outs worked; every exhaust item's outlets sat on its tip mouths (0.12 mm at worst) and REV
flamed from them; strips shown on five cars; lift-off pops and flames on the same frame; specs 10189
passed, 14 failed (the VehicleRig baseline). The four tip meshes are uploaded (2026-09-29, `meshAssetId`, the slash with its heat
colours as a texture), so tips no longer use EditableMesh slots. Open for the owner: prices of the new items; once the owner's CarCatalog
changes (the kamri's new Body, Glass and Interior) are committed, rerun `python3 tools/cosmetics/strip_shapes.py`:
the committed kamri strip was fitted to the working copy's Glass, and on the committed catalog's Glass
it floats about 3.5 cm off the screen. With a kamri in view a client now keeps 5 EditableMesh slots
free for bodies (`tipMeshReserve` derives it from the catalog), so its tips are cylinders.

## Parked, superseded: exhaust backfire (`car-backfire`, local only, commit `d1f82d6`)

Pops and a flame burst at the exhaust tips, from the Kruzer 80 store model's A-Chassis
Backfire plugin, rebuilt on our sim (`src/client/Backfire.luau`, relayed by the server
`CarControls`, `effects.backfire` in CarConfig, on for the Kruzer only). The triggers worked
in a harness drive: a burst of 2-4 pops on lift-off above 4500 rpm and one on an upshift from
above 5500 rpm.

Why it is parked: the owner judged the flame animation poor (2026-09-25) and left it for now.
The store emitter (0.09 s puffs of one texture) is the weak part; the triggers and relay can
be kept if it is picked up again with a better flame.

Superseded on `garage` (round 2, 2026-09-28): `src/client/ExhaustFlames.luau` is the new
layered flame on every car's exhaust outlets, hooked to EngineAudio's pops (the lift-off burst;
upshift and limiter pops exist but are 0, off, by default, per the owner's 2026-09-22 ruling) and relayed through server `CarControls` (`ExhaustPops`). Its trigger and
relay ideas came from this branch; nothing of its code or look was merged. The branch can be
deleted once the owner agrees.

## Parked: the Kamri car body (uncommitted in the working tree)

The Kamri is a car body generated in the repo (`tools/carbody/kamri.py`), 10,108 triangles,
with baked textures on SurfaceAppearance looks and RIG_SPEC.md §7b describing the pipeline.
Bodies are mounted per client (`src/client/CarBodies.luau`, `src/shared/BodyBuilder.luau`),
and wheel travel comes from the suspension compression (`src/client/WheelVisuals.luau`).
Those parts are committed.

The latest car-rig changes (RIG_SPEC.md, RigBuilder, CarCatalog, VehicleRig, VehicleRig.spec,
tools/carbody) are deliberately **left uncommitted** at the owner's direction.

Why it is parked: the owner is making car models externally (2026-09-22) and the store cars
replaced it. Generated meshes no longer block it: the owner turned on "Allow Mesh / Image APIs"
on 2026-09-26, so generated pieces (the Batrol and Lekzas chrome) show in play without uploads.
