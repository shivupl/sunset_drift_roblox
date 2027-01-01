# Car bodies from the Creator Store

Every car from the store goes through the same steps and comes out split,
named and debadged the same way. Later customisation (paint, lamp colours,
plates, maybe decals and underglow) then works on every car without per-car
code.

## The body standard

**Piece names** are a role, then an optional detail after an underscore
(`Body`, `Body_Scoop`, `Trim_Grille`). Customisation finds pieces by role.

| Role | What it is | Drawn as |
|---|---|---|
| `Body` | Painted panels, and anything painted body colour (mirror caps, scoops, a spare wheel cover) | `paint = true` |
| `Glass` | Windows | the store's tint, `castShadow = false` |
| `HeadLamps` | The front lamp **lenses**: the piece a headlight colour goes on | `castShadow = false` |
| `TailLamps` | Rear lamp lenses | `castShadow = false` |
| `Indicators`, `ReverseLamps`, `FogLamps` | The other lamps | `castShadow = false` |
| `Chrome` | Bright trim | the store's colour |
| `Trim` | Black and grey plastic, grilles, lamp housings | the store's colour |
| `Underbody` | Floor, arch liners, suspension parts seen through the arches | the store's colour |
| `Interior` | The cabin, kept whole (the owner's rule) | `castShadow = false` |
| `SteeringWheel` | The steering wheel, a piece of its own so the first-person view can turn it (2026-11-07). Cut out of the cabin mesh where the store model has it built in | `castShadow = false` |
| `Tyre`, `Rim`, `Rim_Face` | Wheel pieces, one left wheel mirrored to all four | tyre `Rubber` |

**Debadging.** Every maker's logo and every piece of model lettering goes:
grille, boot or tailgate, wheel centres, steering wheel, cabin. A badge that is
its own part is dropped. A badge inside a bigger mesh is cut out of that
mesh, and the mesh ships as a generated piece (`src/shared/CarMeshes/<Car>`)
or, better, is uploaded (below). Plate text goes too; the plate recess stays
blank for the game's own plates.

**Placement.** Car space as in RIG_SPEC.md: metres, front −Z, left −X,
origin on the ground under the wheelbase centre. Scale the store model so its
wheel centres sit on the real car's wheelbase.

**Triangles.** Keep the interior whole (the owner's rule). Drop what is
never seen: internals hidden inside the body (as on the Kamri), roof gear
(racks, boxes, jerry cans, roof spares, light bars), and plain parts and
unions the body builder cannot use. Keep the car's own wheels, simplified
with `simplify.py` into OBJs for upload so they still look right and fit.
Record the triangle count before and after in the catalog comment.

**The plate spot.** Every car keeps its plate mount or recess, blank. A bare
black block that reads as a hole is painted body colour (`paintParts` in
`storecar.py`) until the game's own plates go on it. Nothing may cover it:
a tailgate spare that hides a lamp or the plate is shrunk and moved
(`spare` in `storecar.py`), not left overlapping.

## Store scripts: what we keep

Store cars come with A-Chassis scripts. We never run them; we read them for
their sound ids, settings and which parts do what, and rebuild what is worth
having on our own systems (the owner's call, 2026-09-25). Record every id you
take in the car's catalog entry, next to where it is used. Keep this file
current: when the standard changes, change it here in the same commit.

| Keep | Where it goes |
|---|---|
| Engine sound set (the loops and the rpm they were recorded at) | One of our sets per car since 2027-01-02 (`EngineSounds.cars`, TUNING.md "Engines, exhaust and tyres"): a new car needs a line there, or it has the Kamri's. Never a car's own loops with a turbo or supercharger in them |
| Ignition: start chime, starter, engine off | `effects.engineAudio` (`chimeSoundId`, `startSoundId`, `offSoundId`); the defaults are the store Camry's |
| Horn | the car's `tuning.effects.horn.soundId` (server `CarControls`, H to hold) |
| Lights | **the car's own lamp parts, our script.** The store model's built-in lamp meshes are kept and given the lamp roles; our `CarLamps` switches them (below). The store's light script is not run, but it is the best guide to which parts are the lamps (the parts it switches) and their colours, so read it to assign the roles. The Kamri and Batrol lamps are their store lamps this way |

| Leave | Why |
|---|---|
| A-Chassis itself: drive, tune, gauges, control plugins | our sim and HUD do these |
| Spotlights and beams at the lamps or exhausts | nothing lights the ground (the owner, 2026-09-25) |
| Backfire | tried on the Kruzer 80 and parked: the flame looked poor (`car-backfire`, BRANCH_STATUS.md) |
| Anything else (screens, decals, sirens) | not wanted so far; ask first |

Read again for first person (2026-11-08), every store car's scripts. Dash
gauges (speed and rev needles on SurfaceGuis over the dials) are now kept:
`src/shared/CarDashes.luau`, drawn by client `DashGauges` from the car's
own speed, revs and gear. Load the store model in Studio and look from the
seat before trusting its gauge parts: the Krown Vik's kit sat on its dial
openings and is used as it was; the Tahu's was the same kit behind its
dash and the wrong way round, so its needles are placed on its printed
dials (hubs sighted from two eyes, angles fitted to the printed numbers);
the Kamri SE's needles were stretched and off-centre, so they are refitted
the same way. Not taken yet, the owner decides: doors, bonnet and boot that
open on click (Tahu, Akord, Kruzer 80, Kruzer 300), power windows (Kruzer
300, Tahu), wipers (Kruzer 300), the Tahu's odometer. The Kruzer 300's
digital cluster and screens carry the other maker's name.

## Lamps

The lamps are always the car's **own built-in lamp parts** from the store
model, never an overlay added on top. `CarLamps` finds them by role name
(`HeadLamps*`, `TailLamps*`, `ReverseLamps*`) and lights them:

- A plain lens turns Neon in the lamp colour (`CarConfig` `effects.lamps`)
  and gets its own material, colour and transparency back when off.
- A textured lens (lamps painted into a shared texture, like the Kruzer
  80's) drops its texture while lit, since a texture hides the glow. Find
  which mesh carries the lamp photos by the faces' texture coordinates
  (`rbxcache.decode(..., with_uvs=True)` against the texture's lamp region)
  and give that part the lamp role.
- Tail lamps sit dim with the headlights on and jump to bright under
  braking. An opaque lens looks brighter than a glass one, so such a car
  takes a darker `tailColor` in its tuning (the Kruzer 80: 105, 5, 7).
- One mesh holding several lamps (the Kruzer 80's tail cluster: amber,
  reverse and red in one) glows as one until it is split into separate
  pieces, which means an upload.
- Light the part that has the lamp's visible shape. Some kits hide plain
  boxes inside the lamps to carry their lights (the Krown Vik's `F`, `R`):
  those stay trim. A lamp photo painted into a shared mesh is split out by
  texture coordinates (`split` under `cuts` in `storecar.py`), and a clear
  cover over a lamp lights with it, since it is the whole lamp face.
- Nothing lights the ground: no headlight beams, no brake glow.

## Plates

Every playable car carries a front and a rear number plate spot
(`src/shared/CarPlateMounts.luau`, keyed by car id), and every client draws
the plate from the car's `Plate` attribute (`src/client/CarPlates.luau`,
`src/shared/PlateStyles.luau`; design in
`docs/superpowers/specs/2026-09-26-number-plates-design.md`).

- **Frame:** car space in metres before the car's scale, the same as the
  catalog's `offsetM`. A front plate faces -Z, a rear plate +Z; `tiltDeg`
  leans the top in toward the car.
- **Format:** `short` (33.5 × 15.5 cm) or `long` (55 × 11 cm),
  whichever fills the recess. The plate is that size times the car's scale.
  Every plate style (Saudi; Dubai, `2026-09-27-dubai-plates-design.md`;
  Abu Dhabi and Kuwait, `2026-09-27-abu-dhabi-kuwait-plates-design.md`)
  comes in both formats, so a spot takes any style with no per-car work.
  Long plates differ a little by style (Saudi and Dubai 55 cm, Abu Dhabi and
  Kuwait 52 cm): the plate part takes the size of the plate shown, centred
  on the same spot.
- **Plate spot on the body:** keep the recess or bracket bare and
  uncovered (the body standard above). The plate goes on it.
- **Measuring, exact:** when the store model has a plate part, run
  `python3 tools/carbody/storecar.py <car> --spots <part>,<part>` for its
  centre, size and tilt. It prints `tiltDeg` with the sign CarPlateMounts
  uses (positive leans the top in toward the car), so enter it as printed.
- **Measuring, by eye:** spawn the car and call `CarPlates.place(car, mounts)`
  from the Client datamodel with trial numbers; screenshot front and
  behind; adjust.
- The contract lives here until the owner's rig rework lands in
  `RIG_SPEC.md`.

## Steps for a new car

1. Render the model in Studio (Edit, loaded with `game:GetObjects`, never
   inserted into the place) and dump every MeshPart to
   `assets/cars/<car>/parts.json`: mesh id, texture, colour, material,
   transparency, Size, CFrame, MeshSize. `storedump.luau` (a ModuleScript in
   Studio) prints them to Studio's log and leaves the model at the show spot
   with each part's index as its `DumpIndex` attribute (to colour or hide
   parts by index); `storedump.py <car>` writes parts.json with each mesh's
   triangles from the cache.
2. Look for badges: colour one part at a time and take screen captures.
3. If a badge is inside a mesh, get that mesh from Studio's asset cache:
   `rbxcache.py <Size x y z>` finds it by proportions. Save it as
   `assets/cars/<car>/<piece>_source.obj`, split it into connected islands to
   find the badge ones, and list a box around each under `cuts` in
   `storecar.py`: whole islands inside a box are removed, and the rest ships as
   a generated piece plus `<piece>.obj` for upload (the Lekzas chrome). A badge
   painted into a shared texture is cut by texture coordinates instead
   (`uvBoxes`, u and v from the top left of the texture; save the source with
   its texture coordinates), and the piece keeps its texture (the Krown Vik
   grille). A badge painted in the middle of a surface that must stay (a logo
   on an airbag pad) is painted out instead: `uvFlatten` points those faces at
   one plain spot of the texture (the Krown Vik Fleet's steering wheel).
   Raised lettering is often a tiny part with hundreds of triangles:
   drop it. Decals and `Texture` objects never reach the game (the body
   builder takes mesh and texture ids only), so plates and stickers drawn as
   decals go by themselves.
4. Add the car to `CARS` in `storecar.py`: the role of every part (lamp
   lenses included), what to drop (roof gear, badges, lettering, plain parts
   and unions), textures to drop or parts to make plain, the four tyres, a
   part at the front, the real wheelbase. It levels and turns the model from its wheel centres and
   writes the catalog lines with the triangle count. (`batrol.py` is the
   older one-car version, kept because its chrome is rebuilt.)
   Then look at every side in Studio for branding the part list missed:
   lettering is often a thin strip of its own, or in a shared texture.
   Heavy meshes that must stay (wheels) are simplified with `simplify.py`
   into OBJs for upload; until then the store mesh is used.
   For the Pearl finish to work around the car's curves it needs a shell
   of its own: `pearlshell.py` (its header has the steps; TUNING.md
   "Pearl in place of Chrome"). Without one the car keeps the whole-body
   colour shift.
   A wheel piece whose texture carries a badge (a logo on the centre cap)
   is drawn plain instead: `wheelLook` gives its colour and material.
5. Read its scripts (above) and take the engine set, horn and ignition ids
   into the entry's `tuning.effects`. Work `refRpm` out from the kit's own
   pitch rule. Check each id loads in Play: store sounds can be private
   ("not authorized"), and then the car keeps the shared sound.
6. Add the catalog entry, check `VehicleRig.validate`, spawn it, and measure
   it with the harness. Look at the wheels from both sides next to the store
   model: a store model can have its wheel faces pointing into the car
   (`wheelFlip` in `storecar.py`). Check the lamps lit, braking and reversing from
   behind and in front, and add its plate spots to CarPlateMounts
   ("Plates" above) and check them front and behind, before calling it done.
   Give it its tab, STREET, DUNE or LUXURY (`GarageConfig.dealer.styles`).
7. The garage spots (CarCosmeticMounts: windows, the windscreen strip,
   the exhaust). `carprobe.py <car>` measures the body in car space with
   rays from the store meshes: `rear x y` for the bumper face over the tips,
   `up x z y0` for the underside over the pipe's end (riseM), `near` for the
   pieces round a point. Then `tools/cosmetics/strip_shapes.py --only <car>`
   (with the windscreen's MeshSize and faces in glass_meshes.json) fits the
   strip and leaves the other cars' strips alone.

## Body kits (CarMods, 2026-12-26)

A kit is a car's extra pieces (cut bumpers, an engine bay, bare arches, film, foam) and the rules for which store pieces each option hides. Nine street cars have one since 2026-12-27: Kamri, Kamri SE, Akord, Altema, Kabris, Karolla, Krown Vik, Krown Vik Fleet, Sonatta. They were made outside the repo and handed over as `street-kits/` (its README has every slot; the folder is the owner's and not in git). It replaced the Kamri's first kit (`kamri07-port/`, commits up to c68ec06).

| File | What it is |
|---|---|
| `src/shared/StreetKits/Cars/<car>.luau` | a car's pieces (size, place, colour), what each option hides, its stance table, its four special parts |
| `src/shared/StreetKits/Slots.luau` | the slots, options and builds, the same on every car |
| `src/shared/StreetKits/KitRules.luau` | the kit's own rules (height limits by lean, width and tyre) |
| `src/shared/StreetKits/Ids.luau` | the 1,476 mesh ids, listed from the owner's Studio import (`street-kits/list-ids.luau`) |
| `src/shared/StreetKits/Menu.luau` | the garage's MODS page: its four sections and what is in each, names, pictures, camera shots, what is held out (`Menu.held`), the car's panels |
| `src/shared/StreetKits/Ours.luau` | what the game changes in the files above (the Kamri's skirts, how dust and film are drawn): a new delivery does not undo it |
| `tools/carbody/dustfilm.py` | draws the dust's four pictures, the film's and its folds: `python3 tools/carbody/dustfilm.py OUT_DIR` (about 16 s) |
| `src/shared/CarMods.luau` | the rules, shared by server and client (saved word, what stands back for what) |
| `src/client/CarKit.luau` | puts the pieces on a car, on every client |

The first three rows are the owner's files as delivered (one type cast changed in `KitRules`), so a new delivery is copied over them; then list the ids again.

- **Saved as a short word** in the look (`mods = "A1C1~cc0a00"`: slot letter, option number; after `~` the six stance values; a seventh, the tyre size of the first day, is read past). **The order of slots and options in `CarMods` `saved` is saved data:** add at the end, never reorder or remove. The first kit's four stance presets still read.
- **The server checks it** (`CosmeticsService.setMods`): the car owned, the word cleaned to what the kit has.
- **Looks only.** Pieces have no weight and do not collide. A stance moves the drawn body and wheels; the suspension, tyres and centre of mass are untouched. Measured on the Karolla in HAJWALA, every kind of mod on and slammed: 52.3296 with, 52.3296 without.
- **Stance is six free values:** height, lean and width, front and rear. The kits as delivered have a tyre size too; the owner took it out (2026-12-27), so `CarMods` gives `KitRules` the car's own (100 %) and nothing reads it. The builds in `Slots` are not used (the page's Randomize took their place, `CarMods.random`). A height stops where the tyres would come through the panels at full lock (`KitRules.clampHeights`). A width that would need more than 25 mm of lift stops earlier (`CarMods` `LIFT`), unless the player raised the car: only the Altema's and the Kamri SE's front width, at the far end.
- **A mod changes itself alone.** The Kamri's kit had a plain base-model look that came with the first mod, whatever it was: the skirts (P60 to P63) off, the sunroof shut, other lamps and badge. The owner took it for a fault (2026-12-27: "why do the skirt things ... disappear when i make any mod adjustment?"), so `Ours` takes it out and the skirts are a line of their own, Parts > Skirts, on by default. The front lip goes with a front bumper that is cut or off, the rear pair with the rear one. `Tests/CarMods.spec` holds it.
- **Garage items and kit options for the same place:** the last one chosen shows, the other goes back to stock. **The Karolla's drift kit comes off while any mod is on** (its bumpers are not the ones the kit cuts) and returns with RESET.
- **A plate goes with what carries it:** `PlateFront` or `PlateRear` alone when its bumper is off, or both on the player's choice.
- **Far cars do without the underbody pieces** (`CarMods.near`), which are seen only from close by.
- **Dust and film are pictures of ours** (`dustfilm.py`, 2026-12-27; "the dirt/dust does not look realistic or good at all"), declared in `default.project.json` under `ReplicatedStorage.CarLooks` as `SK_Dust_Top`, `_Side`, `_Screen`, `_Glass` (`AlphaMode` Transparency) and `SK_Film` (a colour and a normal map), shared by all nine cars. A piece whose picture is not declared there is not offered (`CarMods.offered`). The first upload's `K07_Dust_*` are still in the saved place, twice over, and read by nothing.
- **The dust's pieces stand at Transparency 0.02** (`Ours.dustTransparency`): at 0 the engine draws a see-through picture as a pattern of dots.
- **Under the dust the paint itself takes a thin coat of its colour** (`Ours.dusty`, `Ours.coat`), 0.26 of it on white to 0.42 on black, so the seams and the middle of a bumper, where the kit has no dust piece, are not clean; skirts, cut and hammered panels take more. Known: on the Kamri a hand's breadth of the bumper's dust comes through the front lip beside the fog lamp.
- **Wheels, stickers, writing, the exhaust, the lamps and the cabin are held out** (`Menu.held`, the owner 2026-12-27). Their pieces are in the kits. To bring one back: take its slot off that list and give it an item in a section; stickers also need their picture uploaded and declared.
- **A piece hidden by a cut or missing panel is neither fetched nor missed** (`CarMods.resolve`).
- **Another car's kit:** its file in `StreetKits/Cars`, its ids, and its line in `CarMods`' list; `Tests/CarMods.spec` then covers it.

## Finding store cars
Since 2026-11-07 every new car must also work in the first-person view
(the owner: "since i want a first person view also available for players i
need to redo the car search from ground up i think to make sure the interior
is there and the wheel and whatnot can move", and keep "the
triangle/vertices ... not too too much"). What a candidate needs:
- **A cabin seen from the driver's seat:** dash, dials, seats. Store cars
  often have seat parts but no cabin (the Land Cruiser 300 Sahara is a hollow
  shell), so look from the seat; the seat count proves nothing.
- **A steering wheel of its own,** so it can turn with the wheel. A-Chassis
  cars usually carry it as `Misc.SW`. A wheel built into the cabin mesh can be
  cut out by its islands the way badges are (`cuts` in `storecar.py`), at the
  cost of a generated piece until it is uploaded.
- **Left-hand drive** (Saudi roads).
- **Triangles:** body under about 100,000 at full detail, compared with the
  Kruzer 80's 137,884 (about 87,500 once its wheels are uploaded), the Lekzas'
  47,070 and the Krown Vik's 31,890. Wheels do not count against this: the
  standard simplifies them.

**Scanning.** Search the store (Studio MCP `search_asset`, free models; the
Arabic words for hajwala, هجولة, also find Saudi uploads), then:
1. Put `storescan.luau` in a ModuleScript in ServerStorage (Edit) and call it
   with about six ids at a time. Studio runs one script at a time, so calls
   go one after another.
2. Run `storescan.py` (the `rbxcache.py` venv) for each car's body and wheel
   triangles from Studio's own mesh cache. Studio will not give a script
   another creator's mesh (EditableMesh "no permission"), so the cache is the
   only way to count them.
3. Look at the survivors from outside and from the driver's seat in Studio,
   midday light (`Lighting.ClockTime`, put back after).

**Shortlist, 2026-11-07** (about 60 scanned; 16 kept their body under 160,000;
body and wheel triangles at full detail; "own part" means the steering wheel
is a separate part):

| Store model | Asset | Body | Wheels | Steering wheel | Cabin |
|---|---|---|---|---|---|
| 2012 Chevrolet Tahoe LTZ | 1370195897 | 38,752 | 5,360 | own part | full dash |
| 2006 Hyundai Sonata V6 | 9547275128 | 64,800 | (in body) | own part | photo-textured dash and dials |
| 2008 Honda Accord | 4913850907 | 67,801 | 21,996 | own part | full dash and dials |
| 2018 Lexus LX 570 V8 | 5882014754 | 70,042 | (in body) | own part | wood and leather, dials, screen |
| 2017 Nissan Patrol | 8255487895 | 71,818 | 15,816 | built in | basic, dark |
| 2012 Toyota Camry SE | 17767054086 | 73,965 | 14,460 | own part | textured dash, lit dials, screen |
| 2022 Toyota Land Cruiser 300 | 116150803764919 | 83,089 | 12,716 | own part | full dash, flat shading |
| 2013 Chevrolet Caprice | 106538814504056 | 86,978 | 3,360 | store page says it turns; not found by name | wood trim, dials; police box on the dash |
| 2019 Toyota Land Cruiser VXR | 16431614375 | 94,379 | 5,596 | built in | full dash and screen |
| 2023 Dodge Challenger SRT | 13904284505 | 133,157 | 33,060 | own part | excellent; heavy |
| Toyota Land Cruiser 200 | 14083131046 | 146,761 | 33,024 | own part | the best cabin found; heavy |

Turned down: the Land Cruiser 300 Sahara (10789549372, no cabin), the 1995
Supra (14947487233, right-hand drive), a Camry hajwala build (14322757408,
plain dash, the same Camry as the Kamri), the 2022 Hilux GR-S (15680293902,
its seat part is in the wrong place; not checked by hand), and the rest for
weight: most store Patrols, Super Safaris, LX570s, Caprices and newer Camrys
run 160,000 to 1,000,000 triangles.

## Generated pieces and EditableMesh

A generated piece is decoded into an EditableMesh on each client. That needs
"Allow Mesh / Image APIs" on (Studio: File > Game Settings > Security), and a
published game only gets it with the owner ID verified. The owner turned it
on for this experience on 2026-09-26. Without it the piece is left off the car
(it used to be a grey box, which covered the Batrol). Each generated piece also
goes into its car's upload file (below); once uploaded and given its
`meshId` (which wins over `mesh`), no setting is needed.

A client can hold only 8 EditableMeshes at once, whatever their size
(BEHAVIOURS.md, measured 2026-09-28), and a MeshPart made from one goes blank
when it is destroyed. So a generated piece's template (`MeshData.acquire`)
holds its slot while any car on that client shows it, and the last car to let
go frees it (`MeshData.release`, from `BodyBuilder.mount`). One car fits (the
most is the Kamri SE's 6), but a server with a few generated-piece cars in
view runs out, and the pieces that missed stay off those cars (one warning;
the next car tries again). Until 2026-11-07 every template was kept for the
session, and the fifth new store car spawned in a row came up without its
tail lamps and grille. The garage's modelled exhaust tips (`tools/cosmetics`,
the same buffers plus an optional per-position `colors` buffer that `MeshData`
reads) share the 8, count their users the same way, and back off below a
reserve so bodies come first. **Uploading a car's pieces is the real fix**: an
uploaded mesh takes no slot at all.

## First person (CarCockpits)

A car with a cabin gets an entry in `src/shared/CarCockpits.luau`: the
steering wheel's pieces (role `SteeringWheel`, or an older car's cabin piece
that is the wheel), the pivot and column axis they turn about, and the eye.
Fit the wheel from its triangles: the axis is the direction they spread
least along (pointing back at the driver), the pivot the centre of their
extent across the face. Store meshes come from `carprobe.soup(car)` (Studio's
mesh cache); a generated piece from its own buffers. Then look from the seat
in Play (`CamView = "driver"`, the car on open road; the spawn bay puts some
cars through the sign posts) and lower the eye where the roof lining fills
the top of the view. The spec checks the pieces exist and the pivot sits
inside them. A car with no cabin has no entry, and the DRIVER view skips it.

**A wheel built into the cabin** (`wheelcut.py`, 2026-11-08): the tool cuts
it out of every store mesh it is part of and fits the column the same way.
It takes whole islands inside mesh-space boxes where the wheel is islands of
its own (the Lekzas), or every face in a slab across the wheel's plane where
the rim is welded to the dash (the Batrol, whose wheel was in four meshes:
the black cabin, the wood trim, a grey hub plate in the exterior trim and
four inlays in the glass). What is left of each mesh and the wheel ship as
generated pieces in `CarMeshes/<Car>Cabin` until uploaded; the source meshes
are kept as `assets/cars/<car>/<piece>_source.obj`. After a cut, turn the
wheel in Play and look for anything left behind on the dash. `--fit` fits a
wheel that is already parts of its own (the Kamri). Every car with a cabin
has first person now.

## Shadows: which pieces cast

A car's shadow is drawn four times a frame, one draw for each piece that
casts, seen or not. `shadows.py` holds every car's outline against the light
from 42 sides, with its mods' panels on and off, and lists the pieces that can
stop casting without the outline moving (`src/shared/CarShadows.luau`, which
`BodyBuilder` reads). Painted panels, glass and wheels always cast. After
adding a car or changing its pieces, run it again (the steps are at the top of
the file; it needs Blender, nothing is downloaded). A car it has not seen casts
as its catalogue entry says, so skipping it costs frames, not looks.

## Uploading generated pieces

`python3 tools/carbody/upload_objs.py` writes `assets/cars/upload/<Car>.obj`,
one per car still using generated pieces (not the owner's generated Kamri):
every piece an object named `<Car>_<Piece>`, decoded from the same buffers the
game reads, centred, and turned half round about Y beforehand because the
importer turns an OBJ half round on the way in.

1. Studio: File > Import 3D, pick `AllCars.obj` (every car at once) or one car's file, keep Studio Default (each object
   stays its own MeshPart), import. The importer uploads each mesh.
2. Run `tools/carbody/upload_ids.luau` in Edit: one line per piece with its
   new mesh id, its MeshSize and the generated sizeM to compare.
3. Put each id on its catalog piece as `meshId`, keeping `mesh`, `sizeM`,
   `offsetM` and the look (`meshId` wins). Check the car in Play from
   outside and from the seat, then delete the imported model.

Uploaded 2026-11-07 (`AllCars.obj`, one import): all 24 generated pieces of
Akord, Batrol, Kamri SE, Krown Vik, Krown Vik Fleet, Kruzer 300, Lekzas,
Sonatta and Tahu. Every MeshSize matched its sizeM exactly, and the vertex
centroids matched the generated meshes unturned, so the pre-turn is right.
In Play each of those cars drew every piece from its upload with all 8
EditableMesh slots still free. A car added later gets its pieces uploaded
the same way before it ships.

Uploaded 2026-11-08 (`LekzasCabin.obj` and `BatrolCabin.obj`, imported
separately): the first-person cuts, `BatrolCabin` (Interior, Interior_Wood,
Trim, Glass and three SteeringWheel pieces) and `LekzasCabin` (Interior_4,
SteeringWheel). Every MeshSize matched its sizeM exactly; in Play both cars
drew every piece from its upload and their wheels turned.

## Cars

| Car | Store asset | Script | Notes |
|---|---|---|---|
| Kamri (`kamri07`) | 876308553 | `store_body.py` (experiments) | Store meshes by id; badge parts dropped. Predates the standard: most pieces are still named `P<n>`, but its lamps have roles (`HeadLamps_P64`, `TailLamps_*`, `ReverseLamps_*`, `Indicators_P35`). Its own Camry engine set; the default ignition and horn are its own. Plate spots by eye (boot-lid recess, front bumper band). Steering wheel: its own parts, renamed `SteeringWheel_P85` and `SteeringWheel_P69`; the maker's emblem on the pad (P184) dropped. |
| Batrol (`batrol`) | 8941542327 | `batrol.py` | Store meshes by id; grille and tailgate badges cut from the chrome. Lamp pieces have roles (red glass tail lamps); its own horn. Plate spots by eye (tailgate recess left of the spare, front over the intake slot). Steering wheel cut out of four meshes by `wheelcut.py` (generated `BatrolCabin`). |
| Kruzer 80 (`kruzer80`) | 13118106368 | `storecar.py` | Store meshes by id, interior kept; roof gear, badges and lettering dropped; own wheels; tailgate spare kept, shrunk to 0.8 to clear the right tail lamp; plate mount painted. Headlamp lens and tail clusters are textured lenses; darker tail colour. Its own engine loop and horn. 163,478 to 137,884 triangles, about 87,500 once the simplified rim and hub are uploaded. Plate spots: rear exact (`--spots`, the store mount), front by eye |
| Lekzas (`lekzas`) | 5405292580 | `storecar.py` | Store meshes by id, interior kept; grille emblem, boot emblem and both boot scripts cut out of the chrome (`Chrome_3`, uploaded). Its own lamps: glass headlamp lens, red glass tail lamps and high brake light, the white strip as reverse. Its own engine loop (refRpm 6260 from the plugin's pitch rule); no horn or ignition in the model, so the shared ones. 51,081 to 47,070 triangles. Plate spots by eye (boot recess, front bumper band). Steering wheel cut out of the black cabin mesh by `wheelcut.py` (generated `LekzasCabin`). |
| Krown Vik (`krownvik`) | 2930898738 | `storecar.py` | Picked over 14407499990 on looks. Store meshes by id, interior kept; the maker's oval cut out of the grille and boot badge by texture coordinates (generated `Trim_2`, `Trim_4`, textured); wheel caps, steering-wheel badge and the raised boot lettering dropped. Lamps: the textured lamp faces (headlamps and corner lamps split out of the grille mesh, the tail-light mesh) plus the clear headlamp and reverse covers; the kit's `F`/`R` boxes stay trim. Darker tail colour (opaque lenses). Its own engine loop (refRpm 5000 from its kit's pitch rule), startup and horn; its door chime is private, so the shared chime. 32,976 to 31,890 triangles. Plate spots exact (`--spots`, the store plate parts) |
| Krown Vik Fleet (`krownvikfleet`) | 14407499990 | `storecar.py` | The fleet-trim Crown Vic (black grille, steel wheels); the owner asked for both. Store meshes by id, interior kept; grille and boot badges and both plates are parts of their own and dropped; the airbag's oval painted out (`uvFlatten`); the engine under the bonnet dropped. Its lamps are parts of their own: headlamp, lens, corner parking lamps and tinted covers light as the whole front lamp. No scripts or sounds in the model: the Krown Vik's engine, startup and horn. Its left rims and caps face into the car in the store model, so they are turned to face out (`wheelFlip`). Wheel SurfaceAppearances do not carry over. 27,355 to 27,017 triangles. Plate spots exact (`--spots`, the store plate brackets) |
| Tahu (`tahu`) | 1370195897 | `storecar.py` | Store meshes by id, interior kept; engine bay dropped; grille and tailgate bowties and the tailgate lettering are parts of their own and dropped; the model name over each front door's moulding cut out of the door chrome (generated `Chrome_3`, `Chrome_5`), the airbag's bowtie painted out (`uvFlatten`, generated `SteeringWheel`); the rims' texture (a bowtie on the cap) left off for plain metal (`wheelLook`). Its lamps are the kit's own lamp parts (F, FLI/FRI, R, RLI/RRI, RV, the fog and high brake lamps). Its own engine loop (refRpm 6936 from its kit's pitch rule), startup and horn. 44,112 to 31,321 triangles. Plate spots exact (`--spots`, the store plate parts) |
| Sonatta (`sonatta`) | 9547275128 | `storecar.py` | Store meshes by id, interior kept; engine dropped. Big shared meshes: the maker's badge front and back, its name, the model name and the engine badge are islands of the chrome and cut (generated `Chrome`); the window trim's texture carries the grille badge's backing (cut) and the tail lamps, whose islands are split out as the `TailLamps` piece (`split` by mesh-space `boxes`; generated `Trim_2`, `TailLamps`; red, amber and reverse glow as one); the airbag's badge painted out (generated `SteeringWheel`). Headlamps: the textured lamp units, whole. Its wheels are plain parts with decals, so the Batrol's wheel. Its own horn, startup and engine loop (refRpm a first guess). 64,800 store triangles (with the Batrol's wheels, 84,186). Plate spots exact (`--spots`, the store plate parts) |
| Akord (`akord`) | 4913850907 | `storecar.py` | Store meshes by id, interior kept; the maker's badge and its surround cut out of the grille chrome (generated `Chrome_6`), the boot badge and the script name out of the boot chrome (generated `Chrome_2`); no badge on its steering wheel. Lamps: the clear headlamp covers (the whole lamp face), the red cluster lenses with their cover and round lamps, the boot-lid bars, the kit's reverse lamps; the kit's light box inside the headlamps stays trim. No pipe in its meshes: a factory exhaust. Its own wheels, horn, startup and engine loop (refRpm 6650 from its kit's pitch rule). 89,797 to 87,874 triangles. Plate spots exact (`--spots`, the store plate parts) |
| Kamri SE (`kamri12`) | 17767054086 | `storecar.py` | Store meshes by id, interior kept. One part is nothing but badges (the maker's emblem front and back, the model name, the trim badge) and is dropped, with the shark-fin aerial (5,081 triangles), the horns behind the bumper and the invisible kit parts. The emblem's backing in the grille, cut, left a black oval, so it is split out and painted (a `split` with `paint`; generated `Trim_4`, `Body_7`); the tail and fog lamps are islands of the textured trim, split out (generated `Trim_3`, `TailLamps`, `FogLamps`); the airbag's emblem painted out (generated `SteeringWheel`); the tyres' lettered texture left off (`wheelLook`). Plates are decals on plain parts (dropped); their parts give the spots. Its own wheels and horn; no engine loop in its kit, so the shared one. 88,425 to 76,722 triangles |
| Kruzer 300 (`kruzer300`) | 116150803764919 | `storecar.py` | Store meshes by id, interior kept. Every badge is a part of its own and dropped: the maker's emblem on the grille, the tailgate, the airbag and the wheel centres, the tailgate lettering, the side trim badge; the tyres' lettered texture left off; the gauge display and the invisible kit parts dropped. The black oval behind the grille emblem split out of the grille plastic and painted (generated `Trim_19`, `Body_12`); a faint round recess stays moulded in the tailgate panel. Its lamps are the kit's own lamp parts with the red lenses lit as the lamp face. The steering wheel's eight parts are `SteeringWheel` pieces. No plate parts: plate spots from `carprobe.py` and checked by eye. No pipe in its meshes: a factory exhaust. Its own wheels, horn, chime, startup and engine loop (refRpm 7000). 95,805 to 88,763 triangles |
| Hailuks (`hailuks`) | 5867303328 | `storecar.py` | The mid-2000s Japanese double-cab pickup; the owner's pick from the in-game shots of eight store cars (2026-12-21). Store meshes by id, interior kept; the engine and its bay, a second untextured copy of the door cards, the plates and stickers (plain parts and decals) dropped. Every badge is raised lettering in the one chrome mesh, cut out by islands (generated `Chrome`): the grille emblem, the model name on the front bumper, the tailgate's maker name, model name and trim badge, and the model name and engine badge on both front doors (found in Play). The grille emblem's black backing stays: a blank dark mount. The steering wheel is built into four textured cabin meshes: cut out by `wheelcut.py` (generated `HailuksCabin`), the maker's emblem on its pad dropped. The store model's roof lining is a plain part, so the roof was see-through from the seat: a lining built from the roof's own faces turned inward, 8 mm in (`addInside`), is merged into the untextured cabin piece `Interior_8` so it takes no mesh slot. The A-pillars, the windscreen header and the windscreen's surround (in the trim mesh) face out only too and showed sky round the windscreen from the seat; their faces turned inward join the same piece (`pillars`, `surround`; found by rays from the driver's eye, 2026-12-21). Eight generated pieces, every EditableMesh slot a client has: upload them. Its lamps are the kit's own lamp parts (the headlamp unit and its cover, fog lamps, `Brake`, `RV`, the amber `Left`/`Right` strips). Its own wheels, engine loop (refRpm 6650 from its kit's pitch rule) and startup; no horn, so the shared one. No pipe or underbody in its meshes: a factory exhaust. 137,158 to 116,171 triangles. Plate spots exact (`--spots`, the store plate parts) |
| Kabris (`kabris`) | 120976833845234 | `storecar.py` | The early-2010s full-size police saloon; the owner's pick from the same shots (2026-12-21: "and the caprice also actually"). Store meshes by id, interior kept; the kit's invisible lamp shapes, the hubcaps (invisible), the plates (plain parts) dropped. Badges are raised islands in three meshes, cut out (found in Play): the maker's bowtie and the model name on the boot's black strip (generated `Trim_2`), the bowtie on the grille and on its surround (`Trim_10`, `Trim_11`); the bowtie on the steering wheel's hub is a part of its own (28), dropped. The doors' window frames are light grey in the store model (a police two-tone) and are painted. Its steering wheel is four parts of its own (rim, spoke bars). Three generated pieces: upload them. Lamps: the lit headlamp inserts under the clear front lenses, the red tail lenses (its kit's light parts are invisible Neon shapes). Its own wheels, horn, chime, startup, idle loop (refRpm 800) and exhaust loop (refRpm 5880 from its kit's pitch rule 0.3 + rpm / 8400). No pipe in its meshes: a factory exhaust. 185,465 to 117,753 triangles. Plate spots exact (`--spots`, the store plate parts) |
| Kamri Lux (`kamrilux`) | 8781961149 | `storecar.py` | The late-2000s family saloon in a hajwala luxury trim (tan leather, purple ambient strips); the owner's pick from the wider search page (2026-12-22). Store meshes by id, interior kept. Badges are parts of their own, dropped: the boot's emblem and model name (91), the grille emblem and its backing (31, 22), the steering wheel's badged spoke piece (115; the plain wheel 114 under it stays), the maker's logos on the front headrests (116, 117). Its kit has no engine loop, and its horn and start sounds are private to their maker (they do not load in our game), so the shared engine, horn and start. Lamps: its own head, tail, reverse and indicator parts. Its own twin pipes (Trim_4). Factory paint its store blue (152, 194, 219). No generated pieces. 164,314 to 153,088 triangles. Plate spots exact (`--spots`, Parts 118, 119). The store car has no rear bumper piece; `Body_Bumper` is the Kamri's (`P40`, the same store body), added to the catalog entry by hand (storecar.py does not write it) and taken off with the garage's BUMPER switch (2026-12-22), the dark structure behind it showing. 154,986 triangles with it |
| Karolla (`karolla`) | 11898899178 | `storecar.py` | The 1990s compact saloon in a drift build (buckets, quick-release wheel, wing); the owner's pick from the wider search page (2026-12-22). Store meshes by id, interior kept; the turbo kit under the bonnet dropped (never seen shut), the intercooler seen through the bumper made plain. Badges: the boot's maker name (184) and the steering wheel hub's emblem (249), dropped; the seat maker's tags (33, 36, 38, 41) dropped. The radio's printed lettering carried its maker's name (`Interior_18`, mesh 7545233653), dropped by hand 2026-12-23. One glass mesh holds every window (whole-car tint). Its own wheels, horn, start, idle loop (refRpm 950) and exhaust loop (refRpm 5600 from its kit's rule 0.3 + rpm / 8000). Its own single pipe (Trim_7, Trim_8) on the right. Factory paint its store blue (0, 16, 176). No generated pieces. 137,526 to 108,599 triangles. Plate spots exact (`--spots`, the plate blanks 171, 153; the front sits off to the left, as the build's does). Its wing (187, `Body_13`) is its own piece over a whole boot, so the garage has a SPOILER switch for it: `spoiler` in CarCosmeticMounts and, for the pearl shell, its triangles in PearlShells (`first`, `count`: work them out again if the shell is) Its street version (2026-12-23, the DRIFT KIT switch): ten hidden pieces (`Street_*`, `SteeringWheel_Street`, `Rim_Street`) added to the catalog by hand from meshes other cars already use, which `storecar.py` does not write: put them back after a rebuild. |
| Shabah (`ghawwasa`) | 11146456458 | `storecar.py` | The 1990s full-size luxury saloon (Saudi's "ghost"; named Ghawwasa until 2026-12-22); the owner's pick from the wider search page (2026-12-22). Store meshes by id, interior kept (wood dash; the maker's see-through tint layers over the cabin stay as cabin pieces). Dropped: the bonnet's star (12), the boot's badges (5), the plates (6, 78), the boot's subwoofers and load, the bonnet's and boot lid's undersides. The horn button's emblem disc (46) is kept plain dark (its star is in its texture; without it the wheel's hub is a hole). Its own wheels, horn, start, idle loop (refRpm 794) and rev and release loops (refRpm 6825 from its kit's rule 0.09 + rpm / 7500); RWD (its kit says AWD). Lamps: the headlamp inserts and the tail clusters with the textured covers in front of them (the covers' photos hid their glow), the high brake lamp. No pipe in its meshes: a factory exhaust. Factory paint its store black (17, 17, 17). No generated pieces. 140,077 to 123,512 triangles. Plate spots exact (`--spots`, 78, 6) |
| Altema (`altema`) | 4055256248 | `storecar.py` | The mid-2010s family saloon; the owner's pick from the wider search page (2026-12-22). Store meshes by id, interior kept; every invisible mesh (its kit's shells) dropped. Badges: the boot's emblem and model name (283) dropped; the maker's ring emblem and name are islands in the grille's chrome (6) and the black grille behind it (15), cut out (`cuts`, generated `Trim` and `Trim_3`): upload them. Its wheels are a photo of a rim (the maker's logo on its cap) on an invisible disc and a union tyre, so it wears the Akord's wheel (its size to the millimetre). Its own horn, start and engine loop (refRpm 5395 from its kit's rule -0.03 + 1.05 rpm / 5500); FWD (its kit says AWD). Its own twin outlets in the diffuser (Trim_8). Factory paint its store white (248, 248, 248). 175,425 to 163,122 triangles. Plate spots exact (`--spots`, the Plate parts 113, 279) |

The pack cars (Hatch, Pickup, Cruiser), older single-mesh bodies with no
cabin, were removed on 2026-11-08.
