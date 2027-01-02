# WORLD — the Riyadh highway environment

Everything in the world is built from code at server start, from
`src/server/World/WorldConfig.luau`. Nothing is hand-placed and nothing lives
only in the place file. Change a number in the config and restart the server.

## Modules

| Module | Builds |
|---|---|
| `init.luau` | Entry point. Builds once, in order, and prints a part and triangle report. |
| `WorldConfig.luau` | Every tunable, in metres and degrees, grouped by system. |
| `RoadNetwork.luau` | The path, both carriageways, the median, shoulders, kerbs, ground, bay, spawn; and the markings and wear, which it puts in a separate streamed `RoadDetail` model. |
| `Lighting.luau` | Lamp posts on both shoulders and down the median (one store mesh each), sky, atmosphere, every Lighting setting. |
| `Signage.luau` | Lattice gantries with a framed board over each carriageway, roadside boards on twin posts, speed-limit signs. |
| `Station.luau` | The petrol station beside the parking bay: canopy, pump islands, shop, forecourt, aprons, price totem (printed on both faces), parked cars, palms. Primitives, but for the cars and palms. |
| `Garage.luau` | The two-bay workshop on the pad's left wing, across the road from the bay: turntable, backdrop, lift, dressing, apron. Primitives only. |
| `Cityscape.luau` | The backdrop skyline: a low beige city along the right of the road, its haze and glow, and where Riyadh's own towers stand (client `Riyadh` builds those). |
| `Scatter.luau` | Palms, scrub clusters, acacia trees, rocks, debris, dune ridges, and the roadside camps: tent, carpet, camels. |
| `Dunes.luau` | Where the far dunes on the horizon stand. Each client builds them (`src/client/FarDunes.luau`). |
| `Relief.luau` | The near desert and the edge of the world as one terrain surface: floor, berm, crest, back slope, plus the invisible stop. |
| `Materials.luau` | The sand and asphalt MaterialVariants, stamped across everything after the build. |
| `AssetRegistry.luau` | Mesh props by id, the loader, and the provenance of everything vetted. |

There is no barrier module any more. Nothing stands between the road and the
sand, and nothing on the map collides except the ground: the asphalt, the
median strip, the shoulders and the sand tiles. Kerbs are a 3 cm visual lip
(7 cm until 2026-12-16) with collision off, because a collidable step at
200 km/h is a launch ramp. The median is level with the asphalt (it was
4 cm down, and the wheels caught that step). The road carries no wear made
of parts: the tyre tracks, seams and repair patches read as raised ridges and
blocks and were removed 2026-12-16; markings are 2.7 cm proud, not 4.5. Its
wear is one flat picture (below, "Wear and tear").
| `Build.luau` | Part and wedge construction. Not in the original module list; it exists so the performance flags are set in exactly one place instead of six. |
| `src/client/WorldLights.luau` | The light manager. Client-side because "nearest to the camera" only means something there. |

### Wear and tear (2026-12-25)

The owner: "add some subtle ware and tare around the highway", then "the road
itself clean up the sides and then add some dirt and do some more to the lane
lines. just subtle but well planned stuff".

- **How it is drawn:** see-through pictures laid flat on the asphalt
  (`Shared.RoadWearConfig`, server `World/RoadWear`, client `RoadWear`), with
  no parts and no height. `highway` is one carriageway wide (36 m) and 126 m
  long, `shoulder` is 3 m wide and as long. Both are placed by world position,
  from the road's outer edge inwards, so they run on across slab joins and
  both carriageways have their sand on the outside. `plain`, for the meet's lot
  and the city, is only painted once somebody moves the LIGHT slider.
- **126 m** is six of the lane lines' 21 m steps, so the worn paint in the
  picture falls under every dash.
- **The sides:** the shoulder is paved like the road, with sand lying on its
  outer part in a wandering edge (about 1.1 m in, now and then up to the edge
  line). Before it was a flat brown concrete strip with a grey kerb line and
  square-ended sand wedges; both are off (`road.outerKerb`,
  `scatter.drift.enabled`). The sand's colour was matched to the desert beside
  it from captures: 136/79/41 against 135/83/40, before the last small step.
- **Driving is unchanged:** the shoulder keeps concrete's friction (0.70 on all
  16 pieces, read in Play), also on pieces cut for the roundabout.
- **Dirt:** a thin film where no wheel runs, a few dirty patches, dust along
  the median's kerb, and three pairs of sandy tyre lines coming back onto the
  road. Faint wheel tracks, drift marks and thin cracks as before.
- **Lane lines:** each line goes from fresher to more worn and back over about
  110 m; the most worn dashes are chipped, dusty or broken in two. The solid
  edge lines have flaked. A small flat road stud sits in most gaps.
- **Signs:** each has its own sun fade and rust, by colour alone; the ones on
  posts lean up to 2 degrees each way. Gantries stay straight. No parts added.
- **How much shows:** `rest.highway` 0.8 at all times. The lot and the city show
  none until the slider moves: on the lot, two sandy edges met in one brown
  stripe at the spawn.
- **Cost:** 134 see-through layers (90 highway slabs, 28 edge lines, 16
  shoulders). World parts 21,313 to 22,833, mostly the 1,499 studs, all in the
  streamed `RoadDetail`. Painting while loading, on the owner's Mac: shoulder
  0.08 s over 32 frames (worst 5.0 ms), highway 0.57 s over 256 (worst 6.1 ms).
  No phone measured.
- **Published games:** an EditableImage needs "Enable Mesh / Image APIs" in the
  game's settings. Without it the road and shoulder are bare asphalt; dashes,
  studs and signs still show their wear. Uploading the two pictures once would
  end both this and the painting.

## The path is the backbone

A preset is a list of segment descriptors (`straight`, `curve`) that expands
into a waypoint list, or an explicit waypoint list. `RoadNetwork.toPath` turns
that into path points carrying a stud position, a travel-aligned CFrame, the
half width and the distance travelled.

Every other system places itself by sampling that path, so moving a waypoint
moves the lamps, signs and planting with it. Two helpers do most of
the work:

- `ribbon` emits anything that runs along the road at a lateral offset —
  asphalt, median, shoulders, kerbs, edge lines.
- `repeatAlong` places a thing every N metres — dashes, markers, lamps,
  gantries, posts.

`testRoad` is the main highway: a 3.6 km straight from the start line to the
city, with the 400 m transition pad (spawn bay, station) at 1.3 km, and since
2026-12-31 2.9 km of old road behind the start line ("The old road"). It began
as the Phase 0 layout, a 2 km straight with the pad at 900 m and a 30 degree
curve at the end. The curve went when the city moved onto the road's end,
and the straight was extended on request: 400 m more before the pad and
1.2 km more between the pad and the city (1.9 km now, 700 m before). A preset's `widthM` is the whole corridor; `road.medianWidthM`
comes out of the middle and each carriageway gets half of what is left, so
120 with a 14 m median is two 53 m five-lane carriageways.
`RoadNetwork.layout` is the one place that arithmetic lives, and lamps,
signs, markings, wear and planting all read from it. The `Road` model
keeps the attributes `CarSpawner` and `VehicleController` read
(`HalfWidthStuds`, `LengthStuds`, `SurfaceY`, `BayCFrame`, `StartCFrame`), so
the vehicle code needed no changes.

## Geometry decisions

**Merging, and its limit.** Consecutive path points whose headings agree
within `straightThresholdDeg` are emitted as one part. But merging to the
engine's 2048 stud cap is a trap: a part belongs to the streaming region
containing its *centre*, so a 2048 stud slab is absent until you are nearly on
top of it. The first build did exactly that and the client held six road
parts while the car drove into a void. `maxMergedRunM` (80 m) is the
compromise — a 2 km carriageway is 28 slabs instead of a thousand, and each
streams when you approach it.

**Joints.** Segments overlap only where the road turns. Overlapping on a
straight puts two coplanar top faces in the same place and z-fights; on a
curve the faces meet at an angle, resolve cleanly, and the overlap closes the
wedge gap on the outside edge.

**Boxes, not cylinders.** A Roblox cylinder is roughly 100 triangles and a box
is 12.

**Signs are modelled, not sourced.** Every "highway sign" on the store is
a plain-part build of a US exit sign, so the gantries are built here the
way a Saudi motorway gantry is built: a lattice portal frame, each leg two
galvanised columns with ties and diagonals on a concrete base, the beam a
truss of two chords with verticals and a diagonal every bay, and a green
board hung under it on brackets over each carriageway, with a white border
strip round the face and stiffening rails on the back. Roadside boards
stand on twin posts and alternate green direction boards with blue
distance boards; a red-ring speed sign stands every 500 m on both
shoulders. About 130 parts a gantry, four gantries.

**The lamp post is one mesh.** A box pole with a box arm and a box head never
read as a lamp, from any distance: the owner called them out. The post is now
a single textured store mesh (BryanROBLOXgamer10's "Street Lamp Light",
`AssetRegistry.highwayLamp`: concrete pedestal, tapering pole, the curved
cobra arm and the head in one piece), cloned from one template at 1.15 for a
12.2 m highway post with the head 5.1 m out, and the pole a hand past the
kerb so the head hangs over the outer lane. The lens under the head is a
separate thin part, because the mesh has none: warm-white Neon at an hour
whose lamps are lit, pale glass otherwise, and it carries the light manager's
tag. A median post is two of the mesh back to back, the second 12 cm along
the road so the poles never share a surface and shimmer. The box build
survives only as the stand-in for when the mesh cannot load.

**Windows are parts, not a texture.** A texture would be one draw per building
instead of three or four, but it needs an asset to vet and upload, it is a
large-surface draw, and at 2.6 km a window grid resolves to a smear anyway.
Three or four Neon bands per building cost 12 triangles each and need no
asset.

**Meshes load one way only.** `MeshPart.MeshId` is not writable from a
script, so a registry that news up a MeshPart and sets the id is a silent
no-op. The loader uses `AssetService:CreateMeshPartAsync` once per mesh id,
caches the result, and clones it for every placement. That is what makes
planting six hundred mesh pieces at server start take under two seconds, and
it is also the anti-script guarantee: the Creator Store model the id came from
never enters the game, only the bare mesh does.

**Terrain is parts, and sized under the cap.** The sand is 550 m tiles. The
first pass used 900 m tiles, a Part axis silently caps at 2,048 studs, and
the desert had holes in it near the curve. Undulation is low ridges built from
two wedges back to back, most of each sunk into the plane, scattered beyond
the shoulder band from the same seeded random as everything else.

**The far dunes are swept shapes, built on each client.** (Ellipsoids until
2026-12-25; terrain is ruled out by streaming, EditableMesh by a security
setting, and the store has no smooth dune.) `GeometryService:SweepPartAsync`
moves a dune's cross-section (windward side 15 degrees, slip face 31) along a
winding crest and gives a MeshPart. Two traps: the mesh exists only on the
machine that swept it, so a server's dune is invisible to every player; and
its Position is where the sweep's origin was, not the middle of its box, so
placing by the box buried every dune. The server lays them out and writes the
list as JSON on ReplicatedStorage's `FarDunes` attribute (about 5 KB); each
client sweeps six shapes and copies them.

**All the sand comes from one palette.** Six different sand colours had
accumulated across the ground plane, the dune field, the berm, the terrain,
the drifts and the median, which is why nothing matched. `WorldConfig` now
opens with three: a ground tone, a lighter wind-blown tone for crests and
drifts, and a darker one for compacted and shadowed ground. Every sand
surface in the world takes one of those three. Terrain renders about 1.15
times brighter than a part for the same tint, so the terrain tints sit one
step darker to come out as the same sand; that was matched from the air,
where the strip and the plane meet over the berm's back.

**The far dunes are back on since 2026-12-25** ("The Saudi pass" below); the
rest of this paragraph is from before that.

**The borders are off: plain flat sand.** The terrain strip, the berm and
the far dune field are all built and all disabled (`relief.enabled`,
`duneField.enabled`, `ground.dunes.enabled`). The owner asked for the desert
to go back to a plain flat plane, so it is the plane, the sand material, the
roadside scatter and nothing else; nothing stops the car leaving the road,
and running wide costs speed, not the run. The paragraphs below describe the
borders as built, for when they are wanted back.

**The near desert and the berm are one terrain surface.** A strip of smooth
terrain runs either side of the road, and it carries the whole cross-section
from a single height function: the desert floor from 40 m past the asphalt,
the berm rising out of that same floor to a crest, and a back slope down to
the plane. Because it is one function there is no seam in it. The berm used
to be a separate stack of wedges and boxes standing on the plane and every
one of its cut edges showed. The rise is a smoothstep, so it has no kink
where it leaves the floor and none at the crest, and its steepest point is
exactly 1.5 × height ÷ rise width: 15.6° on the driving side, 7.7° on the
sun side. The foot and the crest height wander along the road from a slow
noise, so the crest is a dune line rather than an extruded ramp. Two octaves
of undulation, a few hundred hummocks with scrub tufts (a nabkha is a bush
that caught sand) and gravel patches as a second terrain material run over
the whole strip, berm included.

Terrain is used here and nowhere else in the world because it only reaches
the client inside the streaming radius, and this strip is the one piece of
sand the car is ever near. Cost is held down two ways: the sand is a shell
3.5 m thick rather than solid to the plane, since nothing digs, and each
chunk writes only the vertical band its own surface occupies. 4.5 M cells,
about 2 s of the build.

**Measured from the driver's seat.** On the driving side the car climbs from
166 m out, reaches the crest at 237 m and 13.8 m up, and is held there with
98 km/h scrubbed down to 8. On the sun side it climbs from 250 m, tops out at
275 m and 6.8 m, and rolls back down to the road at 125 km/h, so that side
doubles as a banked turn-around rather than a stop.

**The invisible stop belongs to the terrain module.** It is a queryable
colliding ribbon on the crest, built from the same crest number the
heightfield used, so it cannot drift off the top. Queryable because a
colliding part with `CanQuery` off is not honoured reliably, and nothing else
raycasts out there.

**The ground plane is one tone.** An earlier pass split the near tiles four
by four and gave each a noise tint to break up the sheet. From the air that
drew the tile grid on the desert as hard-edged rectangles, which is worse
than a flat sheet, and it cost 600 parts. The plane is only ever seen beyond
the berm anyway, where the haze has it.

**Two material variants, both place assets.** Sand is the CC0 set "Sand 005"
(3Dtextures via PixelHix), colour map only, with our own plain white roughness
map: that is what makes it matte, since the set's own gave a wet sheen and
leaving it out gives some. Our `tools/sand/sand.py drifts` pictures (soft wind
waves, real bumps) replaced it for part of 2026-12-25, until the owner asked
for "the texture that we had before". Asphalt is
ambientCG Road007 colour via Euvanoa with a Poly Haven asphalt_01 normal via
dorndaft, tiled at 7 m. Only the carriageways, shoulders, pad and bay are Asphalt;
kerbs and every marking are Concrete, so the paint stays crisp
over a grainy surface. A MaterialVariant's maps cannot be written by a game
script — it needs plugin capability, and trying it in a server script throws
and takes the whole world build down — so both are declared in
`default.project.json` under MaterialService and the runtime only looks them
up, warning and falling back to the stock material if one is missing.

**The skyline's windows follow the lamps.** They are Neon only at a time of
day whose lamps are lit. A Neon slab in daylight is not a lit window, it is a
sticker, and golden-hour haze swallows a building body long before it
swallows an emissive part, so unlit-time Neon bands read as orange bars
floating on the horizon with nothing behind them. At golden hour they are
glass instead. The city's own shopfronts are left lit: they only read as bars
from an altitude no player reaches.

**The backdrop skyline is a band along the right of the road**, on the side
away from the sun, from 500 m behind the start line to 3.3 km. (It was a ring
round the road, then one cluster, then until 2026-12-25 a dense band of some
400 buildings.) Riyadh is a low, flat, sand-coloured city with a few towers
everybody can name standing apart over it, so the two rows are low blocks
only and every tall thing is placed by hand: see "The Saudi pass". It stays
inside 2.5 km because golden-hour haze takes nearly everything past that.

**And it is lit at every time of day.** A dark silhouette out there is worth
nothing, and away from the sun the city has the sky to itself. Warm and cool
window bands, a lit crown on most of the plain towers, a lit roofline on more
than half the blocks, red beacons, vertical LED strips up tower corners and
lit rings round about a third of them; the strips and rings draw from one weighted
palette, mostly gold and cool white with the odd magenta, cyan and green,
the way Riyadh's towers actually light up. The verticals are what read as a
modern Gulf skyline at this distance: they still catch the eye long after
the window grid has become a smear. (A wide, low, faint Neon slab of sodium
haze used to wash the base of the cluster; the aura below replaced it, since
its hard edge read as a slab.) The one care needed is that haze swallows
a building body long before it swallows an emissive part, so in daylight
every light here is pulled back by `lights.dayExtraTransparency`, or the
windows and strips float free of the towers they belong to.

**The aura: haze in front, glow behind.** On its own the band read as lit boxes, so the owner asked for it to sit in haze with its lights popping.
- **Haze curtains:** three layers stand between the rows, at 1,230, 1,580 and 2,000 m, 170 to 340 m tall. Each is dense at the ground and clear by its top, so the towers fade down into dust and the lights show through.
- **Glow dome:** behind the whole band, at 2,500 m, stands a glow of city light: warm orange at the ground to a dusky violet at 570 m. It stays strong well above the tallest towers, so it shows round their tops, and its brightness (2.6) is over 1, so the bloom picks it up.
- **How they are built:** every layer is a line of invisible panels facing the road, each carrying an unlit SurfaceGui with a UIGradient. There is no texture to upload and no edge to give it away. Toward either end of the band a panel is cut into 16 strips that fade out sideways over 900 m.
- **Lights:** the lights are thicker and more numerous (LED strips 2.4 m, rings 2.1 m on seven in ten towers, four to eight window bands, near-white window colours). The building bodies are darker (62/56/54, towers 36/42/60), so the lights have something to stand out from.
- **Bloom and grade:** every time of day now carries a Bloom effect and a light colour grade (`bloom`, `grade`).
- **Hour:** golden hour moved very slightly toward night: ClockTime 17.68 (sun about 3.9 degrees up, was 5), brightness 1.95, exposure -0.25, ambient a touch lower. Undone on 2026-09-27, when the owner wanted the sky "slightly more daytime like it was before": back to ClockTime 17.55, brightness 2.2, exposure -0.15 and the earlier ambient. A day later (2026-09-28) the owner tried hours live and kept two, which players now pick in the menu's Settings tab (`SkyConfig`), then retuned them live the same day: Sunset ClockTime 17.68, brightness 1.36, exposure -0.3; Night 18.9, 0.5, 0.1 (its hour moved to 19.25, 7:15 PM, on 2026-12-09 at the owner's word). Each client sets those three over the preset on its own screen; the preset's own values match Sunset, the default, and the earlier ambient stays.

Two things found on the way:
- **SurfaceGuis render at 9,000 studs.** The first dome looked missing only because it stood behind the towers with its top nearly clear.
- **Band-end fades:** a UIGradient on a CanvasGroup did not fade the band ends in a SurfaceGui, hence the strips.

## The border: a dune field and a chain-link fence (`Relief.luau`, `Fence.luau`)

Each side of the highway has three zones:
- **Flat sand**, for the first 100 m or so (330 ft) past the road edge. Nothing of a dune comes nearer the centreline than 140 m.
- **A dune field** of soft rounded mounds, scattered at random from there right out to the fence, and behind the start line too. Mounds are up to about 3.5 m high. Under them, light waves roll unbroken from a wandering start line to the fence and beyond it, so once the dunes begin the ground never goes back to flat.
- **A chain-link fence**, 700 m (about 2,300 ft) past the road edge, 739 m from the centreline, and 800 m behind the start line: the edge of the playable area. It runs over the dunes, which carry on under it and past it. At the far end the side fences run on into a **circle round the city**, 800 m in radius, so the highway and the city are one fenced ground. It was 250 ft, then 250 m, then 400 m; the owner asked for it further back each time, the last time with the dune field doubled.

**Round the city** the dunes carry on inside the fence circle, with 120 m of flat sand kept round the city's grid. The circle is centred on the grid, at least 150 m clear of its corners and wide enough to meet the side fences, which run on to about 3,680 m and join it there. `Relief.border` works the circle out (`cityCentre`, `cityRadiusM`, `junctionM`), and the fence, the terrain, Scatter and DuneLife all read it. Two shared tests decide where dunes and props may go: `insideFence(along, lateral)` covers the corridor closed at the junction plus the circle, and `clearOf(along, lateral)` measures clearance from the flat strip and the city margin.

Measured with the doubled field:
- **Mounds:** 619.
- **Cover:** 88 to 100% from 180 m out to the fence at 739 m.
- **City:** no terrain on the city grid; 91% cover in a ring 650 to 760 m from the city centre.
- **Fence:** 2,264 posts, 3,459 parts; 3,140 m of it on the circle.
- **Build time:** relief builds in 9 to 11 s. The first build of the doubled field took 40 s; heights are now worked out on a grid two voxels apart and interpolated per column, and the sand shell is 2 m thick (was 3.5).
- **Collision:** driven at the side fence and at the city circle, the car stopped at 737.8 m (fence 739.4) and 798.6 m (circle 800), upright.

**The dunes** began as 231 separate mounds scattered over the sand, before the field doubled. Each is an ellipse 90 to 220 m long with its own height and width, and low ones are smaller all round. Most follow a slow common drift, each turned a little off it, up to 20 degrees from the road. A slow noise makes the field thick in some stretches and thin in others, leaving bays of flat sand. No mound is placed where the others already stand 0.8 m high, so overlaps make broad hills and never lumps on a shoulder. Each mound keeps its whole visible rim out of the flat strip, no more than 30 m past the fence, and 30 m from the petrol station's site.

**The light waves** are a smooth noise layer with long crests: 200 m along each crest, about 60 m from crest to crest, turned 25 degrees off the road, plus a finer octave at 30%. They stand 0.35 to about 1.2 m above the sunk base, so the plane never shows through in patches.
- **Start:** they rise from nothing over 60 m, flush, from a start line that wanders up to 45 m past the flat strip.
- **Fence:** they keep full height to 30 m past the fence and ease out by 70 m, so the fence stands on them and no edge shows near it.
- **Station and city:** they fade out round the station's site and sink away before the city with the mounds.

The owner asked for the dunes to "continue till the fenceline in light waves".

The profile is (1 - q)^3, whose slope and curvature both run out at the rim, so a mound leaves the sand at a grazing angle with no foot line. Slopes are 15 degrees at most. There is no swell or ripple noise.

History: the dunes were first one continuous humped ridge, then a chain of mounds along the road. The owner found both read as a line and wanted them random, out to the fence.

Measured (terrain raycasts every 10 m along and 4 m across):
- **Extent:** the nearest dune is 148 m from the centreline and the farthest 420 m.
- **Cover:** 11% at 140 to 180 m, 40 to 48% in each 40 m band from 180 to 380 m, and 20% at 380 to 420 m. Behind the start line it is 53%.
- **Height and speed:** the tallest point is 3.7 m. Relief builds in 3.9 s.
- **From the road:** layered low humps at every distance under the skyline, under a degree above the driver's eye.
- **With the waves:** the start line is 148 m from the centreline at its nearest, typically 180 m, and 260 m at most (round the station). Past it there is no flat sand at all out to 420 m, with 97 to 100% cover in every band from 220 m to the fence. The tallest point, a mound on a wave, is 4.6 m; the steepest slope is 16 degrees. Relief builds in 6.3 s.

They are the only terrain. The flat sand is the desert plane itself, and the dunes wear the plane's sand MaterialVariant (the base material override) and tint. They are sunk 0.15 m, and every chunk writes to the same depth, so there are no seams. The terrain pass only scans chunks that have a mound nearby, and finds each column's nearest road point by walking from the previous column's. Scanning every road point per column took 35 s once the field reached the fence.

**Terrain draws a surface half a voxel (2 studs, 0.56 m) above where its occupancy puts it.** This was measured on flats: filling to height t renders the top at t + 2 studs, exactly. `Relief` fills to half a voxel under the height it wants. Before that fix every dune stood 0.56 m proud, which was the ledge along the old berm's foot.

**The fence runs over the dunes.** Each post stands on the sand under it. Wherever the sand stays within 0.35 m of a straight line (and 0.1 m sideways), one run of panel, rail, wire and wall covers it, and each post reaches up to its run's rail. So the rail is straight between bends, and a panel's foot floats or sinks by at most 0.35 m. The invisible wall reaches 1.35 m under the run.

Terrain written in the relief pass is not raycastable for a while, and the fence first came out standing on the plane, buried in the dunes. `Fence` now waits until a spot where it crosses a dune reads as sand.

Measured: 1,399 of 1,461 posts stand on dunes, each post's foot sits on the sand, and the fence is 1,881 parts in 84 runs (1,576 parts when it was all on the flat).

**The fence** has these parts:
- **Posts:** galvanised square posts every 6 m, casting long shadows at golden hour.
- **Rail and wire:** a top rail and two strands of barbed wire.
- **Mesh:** a tiled Texture on an invisible panel, so the desert, the props beyond and the skyline show through. It mips to a faint grey veil at a distance.

Where the line is straight and level, one panel, rail, pair of strands and invisible wall cover up to 400 m (59 runs in all), with 1,246 posts. The whole fence is 1,541 parts, about 18,500 triangles.

It swings out round the back of the station (20 m past its site), closes across behind the start line, and stops at 3,540 m, short of the city gateway. A 150 m invisible wall stands in it.

`Relief.border` is the shared lookup for the dune height function (`heightAt(along, lateral)`) and the fence line; the terrain, the fence and Scatter all read it. Scatter keeps props off the mounds (scrub may stand on a flank below 0.8 m), plants the waves between them (sitting on the terrain), and plants the desert outside the fence again, where it shows through the mesh.

Measured in Play:
- **Collision:** driven from 170 m out at 45 degrees across the waves and mounds, full throttle, the car reached 204 km/h. It stopped at 438 m against the fence at 439 m and stayed flat (upright 0.99). Before the waves, the same run reached 182 km/h and tilted about 30 degrees over a mound.
- **Frame rate:** with the fence at 250 m, the same with the fence hidden as shown.

## The Saudi pass (2026-12-25, branch `temp-saudi`)

The owner: "see how u can make everything from the highways to the desert to
the city feel more like saudi. roads, sand color, light dunes in distance
etc." The light, the sky and the city's light lines were left alone. The same
day, after a look: "make the dunes more distant and more realistic", "thin
down the skyline city more and make it resemble riyad way way more", "change
the sand texture and color maybe to resembe saudi middle of desert areas and
roads". The table is after both rounds.

| What | Before | Now |
|---|---|---|
| Sand | 198/172/132, a flat mustard, 20 studs a tile with a normal map | 255/200/145 over the same picture at 60 studs a tile, no normal map, fully matte, organic pattern: burnt-orange sand matched to the owner's photo of a 4x4 on the dunes. Rendered at Sunset 146/91/45, green 0.62 and blue 0.30 of red, against 0.62 and 0.32 in the photo (it was pale, 255/228/198, for a day: 0.74 and 0.52). Median, shoulder, dust on the road, gravel and far dunes moved with it |
| Asphalt tint | 182/182/186 | 240/234/224, sun-bleached; the shoulder paved, with sand lying on it |
| Line along the median | off-white | yellow, on the highway and the boulevards; the outer line stays white |
| Far dunes | none | 120 swept dunes in three rows, 1.6, 2.15 and 2.75 km out, each row taller and paler; the tallest crest 2.3 degrees, the sun at 3.9. On the skyline's side only past both ends of the city |
| Skyline | some 400 buildings, half of them random towers up to 400 m | a few dozen plain low blocks and up to 15 office towers (62 to 150 m) behind the named towers |
| Riyadh's towers | Kingdom Centre and the Faisaliah in the crowd | 20 by hand, cut to their real shapes: see "Riyadh's towers" below |
| Low city at their feet | none | 39 quarters of about 40 flat-roofed sand-coloured houses each, orange street lamps between them |
| Highway trees | slim palms, round acacias | the same: date palms in the median, flat acacias and thinner palm clumps were tried and taken out the same day ("tone those changes down") |
| Verge scrub | a cluster of 1 to 4 every 9 m | 1 to 3 every 13 m |
| Signs | four placeholder names | six real places and roads, Arabic numerals beside Latin ones, camel warnings |
| Roundabout kerbs | plain concrete | black and yellow blocks (no parts added) |
| City lawns | 96/122/70 | 122/124/78, dusty |
| Shopfronts | 80 black glass boxes | about 7 in 10 lit from inside, the rest shuttered |

- **Nobody can reach a dune.** They do not collide. The nearest row's centre
  line is 1,470 m out at the least and a dune is at most 573 m across, so
  every foot is over 1,180 m from the road; the fence is at 700.
- **Cost, before the towers were cut to shape:** the whole world is 22,105
  parts against 26,629 after the first round. From the highway, facing the dunes: 209 draw
  calls and 160 thousand triangles against 204 and 157 with them hidden; GPU
  7.99 ms against 8.22, so nothing measurable. Sweeping and placing them took
  0.39 s spread over several frames (Studio on the Mac; no phone measured).
- **The far rows arrive late.** In Studio the back dunes and the skyline are
  drawn 30 to 60 s after the join.
- **At LIGHT 1 the sun's bright stripe is on the asphalt only.** The sand had
  one too until its white roughness map (2026-12-25).
- **Not true to life:** the exit numbers and distances on the signs are made
  up. The yellow line follows the American manual Saudi roads look like;
  no Saudi source was found for it. Yellow and black kerbs are "no parking"
  in Saudi Arabia.
- Shop air conditioners hung in front of the shops' names; they sit above now.

### Riyadh's towers (third round, 2026-12-25)

The owner: "make the skyline city resembling riyad far more realistic and
exact while keeping the same whilsical element to it". The glow, the haze and
the lit lines are the whimsical part and stayed; the shapes under them were
boxes and are now cut to the real outlines, measured off photographs.

- **Who builds what:** server `Cityscape` places them and leaves the list on
  ReplicatedStorage (attribute `Riyadh`); client `Riyadh` builds them
  (`Towers` the buildings, `Solid` the cutting), since a cut shape made on the
  server never reaches a player.
- **Left to right from the road:**

| Tower | What makes it itself |
|---|---|
| Burj Rafal | two round lobes, a scooped roof, two masts; stands alone |
| KAFD | slim faceted PIF tower, a pair with a lit slot between them, eight sloping roofs round them |
| Majdoul | 46 floors each turned a little, two lit edges winding up it |
| Olaya pair | two leaning towers facing each other, white light up the gap |
| Al Anoud | a quarter-round top with red light rows |
| Kingdom Centre | a lens-shaped slab, the deep opening with its thin bridge, blue rim |
| The sail | a blue-lit bow against a mast, crossed braces |
| Framed office | a white frame round dark glass |
| Faisaliah | curved taper, three lit braced storeys, the glass ball, the golden lantern |
| TV tower | a flared pod on a shaft, red and white mast |

- **The skin** is `HajwalaTower` (default.project.json), the glass picture the
  city's facades already use, at 150 studs a tile so floors show from the road.
- **The plain offices** lost their needle spires and half their lit rings,
  which drew the eye from the real towers.
- **Cost:** the server's skyline is 390 parts (867 before) and the world 21,628;
  the client adds 242. Facing KAFD: 223 draw calls and 72 thousand triangles,
  against 154 and 39 with the towers and quarters hidden. Cutting them takes
  about 1.4 s spread out; the worst frame meanwhile was 20 ms (Studio on the
  Mac; no phone measured).
- **Checked** at Sunset, at Night and at LIGHT 1, where they are pale shapes in
  dust like the rest.
- **Not exact:** they stand closer together than in the city, and widths are
  read off photographs.

## The old road (`Rural.luau`, `WorldConfig.rural`, 2026-12-31)

The highway goes on behind the start line, away from the city: 2,880 m more
(the owner: "extend by about 80% the current length of the road", "have the
trees and stuff become more sparse as you go. and it becomes more rural with
shitty huts and houses").

**Distances back there are negative.** The start line stays the origin and
distance 0, so the pad, the station, the gantries and the city keep their
places. `presets.testRoad.backM` is the length; `RoadNetwork.startM(path)` is
where the road begins (-2,880), `RoadNetwork.frame` a frame at any distance
(on past both ends) and `RoadNetwork.outness` how far out a spot is: 0 at the
start line, 1 at the road's end. Everything that thins is a range of that.

- **Laid after, not instead.** Dashes, far dunes, lamps and mounds of the old
  road are second passes, so the highway's own stay where they were. The old
  dunes that closed the road behind the start line are taken out where the
  road now runs. DuneLife's scenes were dealt again over the longer field.
- **What thins, in order:** median lamps (none past 16%), lamps (34%), median
  palms (42%), palms (50%), then trees; scrub and rocks never quite go, and
  the scrub turns to straw.
- **The road ages:** slabs fade to dust, dashes go missing, edge lines break
  off in 63 m pieces, and the wear picture comes up to full by the end.
- **Huts:** `rural.places`, 15 places by hand, closer together toward the end:
  mud houses (some half down), block houses nobody finished, tin shacks,
  plaster houses with a yard, a shut grocery, camel pens, a water tower,
  wrecks, drums, tyres, washing. Builders in Rural.luau, hollow, no two the
  same. Walls collide. A wooden electricity line runs down one side.
- **The end:** the desert covers it. A skin of terrain comes over the last
  95 m in tongues (flat ellipsoids read as pancakes), behind a row of concrete
  blocks with gaps a car fits through. R resets a car out there onto the road.

| | Before | After |
|---|---|---|
| Road | 3,600 m | 6,480 m |
| World parts | 23,694 | about 30,000 |
| Border dunes | 624 | 973 |
| Far dunes | 120 | 170 |
| Terrain chunks | 5,772 in 34.7 s | 8,836 in 29 to 33 s |
| Scenery ready behind the join | 41.6 s | 36.3 s |

The times are single runs in Studio and vary by several seconds. Not measured
on a phone; a player only holds what streams in round them.

## Life in the dune field (`DuneLife.luau`)

Palms, acacias and small Middle Eastern scenes stand out on the dunes, anywhere inside the fence past the flat strip, including round the city. Everything is sparse, so the field never looks crowded; the counts doubled with the field, and the second group of scenes was added then.

| Scene | Count | What it is |
|---|---|---|
| Oasis | 12 | A clump of 3 to 6 palms with scrub and rocks. |
| Camp | 8 | A tent facing the road, a carpet in front, a small fire, camels. |
| Majlis | 6 | An open-air sitting area: carpet, floor cushions with backrests on three sides, a brass tray with a dallah and finjan cups, a fire. |
| Wreck | 5 | An old saloon left to the sand: sun-faded, no wheels, sunk and tipped, its tyres in a heap. |
| Tyre stacks | 8 | Stacks of old tyres, the kind drifters mark a spot with. |
| Water tanker | 5 | A tanker trailer and a trough with camels at it. |
| Camels | 10 groups | Two to four strays. |
| Ruin | 5 | A crumbling mud-brick enclosure: broken walls, a doorway, a corner tower, rubble. |
| Areesh | 6 | A palm-frond shade on four poles over a carpet, cushions and a cool box. |
| Well | 5 | A ring of stones, a wooden frame, a rope and a bucket. |
| Outcrop | 12 | A low sandstone rock (the dune-field outcrop meshes, scaled down) with boulders. |
| Drums | 8 | Rusting oil drums, one on its side. |
| Skeleton | 6 | A camel's bleached bones: spine, ribs, skull, leg bones. |
| Marker | 6 | A painted red-and-white stone and a leaning signpost with two blank boards. |
| Lone trees | 48 palm spots, 28 acacias | One or two palms on their own, and single acacias. |

**Placement rules.** Each scene needs a flattish spot and keeps these distances:
- 150 m from other scenes (the small ones 90 m, a lone tree 40 m);
- 25 m past the flat strip or the city margin, 18 m inside the fence, 35 m from the petrol station;
- off any mound standing more than 0.6 m high.

Scenes face the road; round the city they face the city. Fires carry a small warm PointLight. Nothing collides.

**Measured in Play:** every scene above was placed, with 124 palms and 62 camels, in 1,537 parts (about 558k triangles by estimate, mostly palm and camel meshes).

**Screenshot trap:** `screen_capture` with a camera far from the Studio editor's real camera draws the terrain at coarse level of detail. Low scenes came out buried in blobs that are not there. Move `workspace.CurrentCamera` (and its Focus) to the spot for a few seconds first.

## The LIGHT slider: this light, or the realism pass's

Branch `temp-light-slider`, 2026-12-25. The owner had dropped the realism pass
("a bit too much and takes away from our feeling before", branch
`backup/realism-full-2026-12-25`), then asked for "a slider between this,
curent lighting kind of thing, and the one u made at the 2 end". 0 is the game
as it is, and the default for everybody; 1 is that pass.

- **Who sees it:** LIGHT beside ADMIN on the pill under the cash, for the players the server
  marks Admin and in Studio. It moves that player's own screen only and is not
  saved. The LocalPlayer attribute `LightMix` (0 to 1) is the same number.
- **What slides:** the sun's place, strength and colour, exposure, shade, haze,
  bloom, grade, sun rays (`Shared.RealSky`, both hours and the Settings clock);
  the city's and skyline's lit outlines out, the lit windows down, the
  skyline's walls lighter (`Shared.LightMix.kinds`, by part name); the
  highway's lamps lighting the road at night; the rest of the painted wear
  (the highway shows 0.8 of it at 0 too, see "Wear and tear")
  (`Shared.RoadWearConfig`; EditableImages, painted while loading).
- **What cannot:** `LightingStyle` (Realistic or Soft) is a place setting no
  running game may write, so the far end runs under Soft: duller reflections
  than the pass had. Left out on purpose: its props, car paint and glass, lit
  rooms at night, and the rooms' own looks. The painted sky does not blend: it
  turns with the sun, and at night swaps for the clear sky partway.
- **Rooms** (garage, dealership, packs, the case) are lit as at 0 wherever it
  stands: `Sky.indoors` takes the slider's share out before a room reads
  Lighting and puts it back after.
- **Checked in Play:** to 1 and back to 0 at sunset and at night, every
  Lighting field and all 5,368 skyline parts returned to their own values; the
  dealership's Lighting at 0.6 was the same as at 0. GPU on the Mac, one
  highway view: 5.6 and 6.1 ms at 0, 6.1 and 6.9 ms at 1. No phone measured.
- **At 1 the skyline is pale towers in dust.** Automatic graphics quality can
  also drop it whole for some seconds; that is the engine's, at any setting.

### The dealership's own slider

Same day, the owner: "see if u can make the dealership showroom lighting also
more realistic, make a slider as well for that". In the dealership the same
LIGHT button and bar move that room instead: attribute `DealerLight`, 0 (the
Atrium View, the default) to 1. Numbers in `Shared.DealerLight`, the work in
client `Garage/DealerLight`. The garage and the packs' rooms do not take it.

- **What slides:** the sun comes from the window's side, half way up, so a car
  has a lit side and a shaded one (at 0 a white car is one flat white: the
  ceiling panels and the white studio sky fill every side); the panels and the
  sky's fill down; the light lines amber instead of yellow, the platform's seam
  at 0.7; a clear coat on the paint, more on black than on white.
- **The floor mirrors the car and the room.** Roblox has no such reflection, so
  both are built again upside down under a slightly see-through floor. The
  room's copy is made when the slider first leaves 0 and dropped at 0. The
  garage's own slab, pad and the sand under it are hidden on that player's
  screen while it is up.
- **Limits:** the car is drawn twice; a number plate's letters are not a
  true mirror image; the floor's marble swaps to plain polished
  stone at 0.35 (a material cannot fade).
- **Checked in Play:** 0 to 1 and back, 0 of about 1,390 room and Lighting
  values differ; to the VIP room and back, and out to the road, everything is
  restored; no new errors. On the Mac: 61 fps and 8.2 to 8.4 ms GPU at 0, 60
  fps and 8.7 ms at 1; the first move off 0 took 58 ms once. No phone measured.
- **A bug found on the way, fixed at 0 too:** a room's glow was written to the
  first BloomEffect in Lighting, which could be the daily case's, leaving the
  garage and the dealership under the road's strong glow (0.85 for 0.2).
  `GarageInterior.bloomEffect` now asks for the world's by name, `Glow`.

## Lighting and the time of day

`timeOfDay` selects a preset from `timesOfDay`: `goldenHour` (default),
`dusk`, `blueHour`, `night`. Each carries its own ClockTime, latitude,
ambient, brightness, colour shift, atmosphere, sun rays, whether street lamps
are lit and whether to use a painted skybox.

**Sun azimuth is a latitude, not a setting.** Roblox exposes no azimuth
control. Measured with `Lighting:GetSunDirection`: at Riyadh's real 24.7
degrees the evening sun sits exactly 90 degrees off the road, so driving down
it you look at a blue sky with the sunset off-screen to both sides and every
shadow runs straight across. At latitude 60 the sun swings to 127 degrees —
ahead and to the left — so the warm sky is in the windscreen and palm shadows
run diagonally across the asphalt toward the camera. That is what golden hour
uses. The number is a lever on the look, not a claim about geography.

**The skybox is painted, and that is why the sky is warm.** The procedural
dome stays day-blue until the sun is actually on the horizon and only then
turns warm, by which point the road is too dark. Golden hour uses a
photographed sunset skybox (six textures, no scripts, nothing branded; the
provenance is in `AssetRegistry.skyboxes`). Dusk and night keep the procedural
dome, which is correct for them because they want it dark.

**Lamps are on at golden hour, gently.** With the box heads a lit Neon slab
in daylight read as a yellow sticker; under the mesh head a warm-white lens
reads as a highway coming on at sunset, which is the hour this is. The
twelve pooled lights are SpotLights now, hung under the lens and shining
straight down in a 120 degree cone, so the light lands on the road as a pool
rather than glowing the air above the head; brightness and range still come
from the time of day, so night is brighter and longer than golden hour.
The owner then asked for the highway's downlights to go (2026-09-27):
`lamps.highwayDownlights = false` leaves the highway lenses untagged, so
they glow but the pool never reaches them and nothing lights the road. The
city's street lamps and the station canopy still share the twelve lights.

### Two settings a script cannot touch

Both must be set by hand in Studio. A runtime script cannot write them, and
`Lighting.Technology` cannot even be read back.

| Setting | Where | Value |
|---|---|---|
| `Lighting.Technology` | Lighting, Properties panel | `ShadowMap` |
| `Workspace.StreamingTargetRadius` / `StreamingMinRadius` | Workspace, Properties panel | 2048 / 512 |

`Workspace.StreamingEnabled` is already on. Under Voxel the raking shadows
this hour is built around do not render, and the scene falls flat.

## The meet (`Meet.luau`, `MeetCafe.luau`, `MeetKit.luau`)

The spawn bay, dressed as a hajwala car meet (2026-12-16; the owner: the
spawn "needs to be way more coherent and detailed including where you spawn
where the car spawns"), and rebuilt on 2026-12-26 as a small desert rest stop
(the owner: "further rework refine and polish the spawn, details buildings
etc ... integrated with the environment around ... without braking any game
mechanics"). What the game reads did not move: the bay's frame, the stalls,
the spawn. Everything is in the bay's frame (WorldConfig `meet`), in the
order a player meets it:

- **Where you stand.** An eight-point star in a paved plaza, 2 cm proud of
  the lot, with a timber shade to either side and nothing between you and the
  way out. `PlayerSpawn` is moved onto the star (measured: 0, 8).
- **Where your car is.** Ten marked, numbered stalls, 4 m by 6 m, exactly
  CarSpawner's slots. The lot under them is the wing's own asphalt now; in
  dark concrete it was a black square. It keeps concrete's
  `CustomPhysicalProperties`, as do the plaza and footpath, because the kit
  car's tyres use real contact friction.
- **The way out.** Two plastered pillars with stepped teeth and a light steel
  truss carrying هجولة / HAJWALA on both faces, then four painted chevrons.
- **Behind you.** A Najdi karak cafe: mud plaster on a stone foot, a corner
  tower, white teeth and triangular vents, palm beams, a painted door, lit
  lattice windows, a hatch with a striped awning and a priced board, a
  veranda with two floor seatings, a water cooler (ماء سبيل). In front of it
  a fire ring with a mud bench and three standing tables.
- **Round it.** Low stone walls with sand blown against them, planted beds,
  the highway's palm, scrub and sandstone boulders in the sand toward the
  station.

Rules it keeps: nothing over 3 m high nearer the cars than z 7.6 (the chase
camera swings there); nothing collides but the flush ground and the cafe's
walls (8 of 963 parts); planters by the gate are no wider than its pillars, as
stall 1 drives out past the left one. A mast has one live light: two burnt the
paving white. Lamp cores are a pale warm (255, 219, 180): a deeper orange in
Neon blooms yellow-green. `MeetKit` holds the shapes (a tooth is one box on
its corner, half in the wall; a vent is the same box in a dark colour behind a
band), and the garage's planting uses it too.

| | Before | 2026-12-26 |
|---|---|---|
| Meet parts | 137 | 963 |
| Of them colliding | walkway, footpath | those two and the cafe's 6 walls |
| Station parts | 126 | 91 |
| Frame at the spawn, looking at the cafe (Studio on the owner's Mac) | 16.7 ms without the meet | 16.7 ms with it (capped at 60) |
| Triangles drawn in that view | 280,000 without it | 332,000 with it |

Not measured on a phone. A kit car driven straight out of stall 1 reached 119
km/h past the chevrons, its height never changing.

Signs do not stand on the pad or its tapers (`Signage.luau` `onPad`).

## The petrol station (`Station.luau`)

Since 2026-12-26 its palms are the highway's slim palm and its two parked cars
the city's saloon (`AssetRegistry`): the part-built ones, nine flat wedges on a
post and boxes with painted windows, looked it beside the rebuilt meet. The
rest is still parts, and where the text below says "no meshes" it means that.

The first structure in the game: a ring-road station, named نجمة الدرب /
NAJMAT AL DARB (invented, no real brand), set back beside the parking bay on
the transition pad's right-hand wing. Everything comes from
`WorldConfig.station` in a local frame (u across the road, v along it,
metres): position, turn, scale and pump count (4 to 6). Nothing is placed by
hand.

**Built, not sourced.** The free store kits vetted in Sep 2026 were a branded
US station, a Russian one, one made of 24 unions and a 268-part kit with 12
meshes in a brand's red and yellow. Every one was over the triangle budget
before any detail. A canopy is a slab, columns and a fascia, and a shop is
walls and glass, so the station is boxes and wedges only: no meshes (the
highway's date-palm mesh alone measured about 1,500 triangles), no unions, no
cylinders, no scripts.

**Detail as paint.** Lane arrows, drain grates, oil stains, tyre scuffs and
bay lines are Frames on one transparent sheet over the forecourt. The brand
stripe, name and gold star on the fascia, the pump screens, the bumper
stripes, the prices and the shelf stock behind the glass are Frames and text
on faces of parts that exist anyway. Those still render as quads, two
triangles a frame or a glyph, so they count against the budget. That is why
the price totem is printed on its road face only and the canopy's short ends
carry the Arabic alone.

**Layout.** The forecourt is 86 x 134 m of four concrete bays, each its own
tone, 12 mm above the road. A 14 m asphalt apron with flared mouths joins it
to the pad at each end: entry upstream, exit downstream. The pad's painted
edge line is cut open where each one crosses. The canopy (22 x 36 m, 5.8 m
clear, a 1.6 m fascia with a warm LED line) sits on the road side over two
islands of three pumps. The sandstone shop, with glass front, lintel sign,
awning, rooftop AC and a water tank, sits at the back of the lot beside two
parked cars. The 14 m price totem stands 40 m before the entrance, turned
toward oncoming traffic, and is what a driver sees first.

**Placed for the sun.** At golden hour the sun is 5 degrees up over the far
side of the highway. It lights the road-facing fronts, and the canopy throws
a shadow about 60 m long away from the road and down the direction of
travel. The forecourt runs back far enough for that shadow to land on the
concrete, and the shop stands upstream, clear of it.

**Collision.** Only the ground surfaces the car drives on, the four canopy
columns (inside the islands) and the shop's walls, glass and door collide.
Pumps, islands, bumpers, bins, bollards, the totem, cars and palms do not.
Measured in Play: through the entry apron and straight across a pump island
at 149 km/h with no speed lost, the same 120 m run down the middle lane as on
a highway lane (5.6 s, 135 km/h exit, 4 runs), out through the exit apron at
124 km/h, and a dead stop at a column and at the shop wall. The scatter keeps
off the whole site (`Station.keepOut`).

**Lights.** The six warm strips in the soffit are tagged lamp heads, so they
draw from the client manager's pool of twelve. With the car parked under the
canopy six of the twelve live lights are on the canopy. The station creates
no Light instances of its own.

**Cost.** 126 parts: 1,372 triangles of geometry plus 616 of painted quads,
1,988 in all, counted exactly (a box is 12, a wedge 8, a frame or glyph 2).
Roblox's `Stats.SceneTriangleCount` does not count plain parts at all
(adding 100 boxes changed it by 0), so it cannot be used to check this. 56
parts cast shadows: canopy, columns, shop shell, totem, palms. 60 fps with
Studio focused, under the canopy and on the bay, vsync-capped either way.

## The garage (`Garage.luau`)

A two-bay workshop the player walks into on foot, where the customisation
view takes over (asked by the owner on 2026-09-28; the design is
`docs/superpowers/specs/2026-09-28-garage-design.md`). Everything comes from
`WorldConfig.garage` in a local frame (u along the front, + to your right as
you face the doors; v into the building; metres from its centre). The
view's camera and spin are in the shared `src/shared/GarageConfig.luau`,
because the client runs the view; the interior's looks and the view's
lights are in `src/shared/GarageThemes.luau` (below, "Interior looks").

**Driving in.** A player driving their own car slowly through the open
door gets the same view (client `GarageView`, server `GarageService`): the
car parks 7 m straight out from the DoorZone's centre, facing the road, on
the keep-clear hatch (no marker part: the spot is computed from DoorZone and
`GarageConfig.driveIn.outM`), and leaving seats them back in it. The tail
of a 5 m car stays clear of ExitSpot (3.15 m out) and the nose short of the
painted arrow (8.4 m out).

Measured in the final round-2 Play pass (2026-09-28, kamri07, harness at
8-12 km/h): five drive-ins, each opening the view about 4.4 s after the
throttle came on from 11 m out. The parked car sat 7.00 m out, centred,
facing out (dot 1.00), its chassis 1.007 m over the pad against 1.003 m for
the same car settled after a normal spawn, all four tyre bottoms at the
pad: on its wheels, not floating or sunk. Leaving seated the player in it
every time, with the car ready to drive (60 km/h 3 s later). Once in five,
the car was found on its side a few seconds after the leave: un-anchored at
the seat, it fell until the client's sim started and the first suspension
step threw it. Fixed in `992a021` (the car stays anchored through the seat
until the client's car controller runs): 16 of 16 drive-outs clean after,
dip at most 0.01 m, tilt 0.6 degrees (round-2 task-3 report).

**Why there.** The pad's left wing (X -84..-36 m, Z -1700..-1300 m) is 48 x
400 m of flat, collidable, empty asphalt straight across the highway from
the spawn bay and the station. The garage stands in the middle of it at
along 1,530 m, 64 m left (world X -64, Z -1530), doors facing the road
(+X), so it is the first building a player sees on the left and one
carriageway's walk away. The right wing is full.

**The building.** 26 x 16 m, 6.5 m eaves, sandstone-rendered block (the
station's palette) with a darker plinth, a ribbed steel roof edge, downpipes
and an AC unit on the end the spawn sees, which also carries the painted
trades. Two 5 x 4 m roller-door openings: the display bay's (left, nearer
the spawn) is open, its shutter rolled into the box over it; the lift bay's
is shut. Over them a dark fascia (UITheme asphalt900) with GARAGE and كراج
in the UI's display face (Oswald), the Arabic in sodium, lit by three
sodium lamps on arms. One high window strip in the lift bay's back wall.

**Inside.** Sealed concrete floor (#8C8A84) with saw cuts, tyre-mark arcs
from both doors and oil under the lift; pale painted block with a dark dado
and a yellow line; two steel columns and roof beams; eight warm strip
fittings on hangers, two rows per bay. The display bay is kept clean: a
flat warm-grey backdrop (#6E6A64) with a 45 degree cove at the floor, and a
5.4 m diamond-plate turntable flush in a darker ring, 3 m in front of it.
The lift bay has a blue two-post lift with arms out to pads (the client
builds a raised kamri07 on `LiftCarSpot`), a bench with a vice under a
shadow board of spanners, a hammer and screwdrivers, a red roll cab, a
compressor piped to a hose reel, a tyre rack, a rack of stock, two tyre
stacks, an oil drum and a trolley jack. A second tyre rack, a tool board
and an extinguisher sit in the display bay by the door.

**Detail as paint, not Decals.** The spec asked for tyre marks and oil
stains as flat parts; they are Frames on the floor's SurfaceGui instead
(two triangles each, no sorting of dozens of see-through parts on a
phone). No image assets anywhere.

**Painted-on light.** The strip lenses are `HajwalaLamp` lamp heads, so the
client pool lights them at night when a player is near. At golden hour
the pool's lamps are dark, and with the back wall toward the low sun the
inside rendered near black through the open door (the floor about 50/255).
So the floor, the linings, the backdrop, the ceiling, the tool boards and
the turntable carry a SurfaceGui of their own colour at a LightInfluence
below 1 (`bakedLight`): a lit tone that needs no Light. The view's own four
lights add on top. The garage creates no Light instances.

**At night** (the Night sky option, measured 2026-09-28) the pool does light
the strip fittings when a player is near. With the painted light as built,
the inside read flat and whitish through the door. With none at all it read
as real pools of light, but it would go dark whenever the pool is lighting
other lamps. So the client scales the painted light per sky option
(`GarageConfig.bakedGlow`: sunset 1, night 0.5, LightInfluence = 1 - (1 -
built) x glow; the sign is left alone). Inside the view at night, the four
view lights are scaled down by the night exposure (0.76), so the car reads
the same under either sky.

**The customisation view** (the client's `Garage/GarageView.luau`):
- **Entering:** the character's root is in `DoorZone`'s box (2 m either
  side of the door line), on foot, having been out of it, or the chassis
  of your own car is, at any speed, while you drive it (Driving in,
  above; until 2026-10-14 the root or chassis had to cross a 0.6 m box
  inward, below 20 km/h, and a fast or angled entry skipped it: "i just go
  into the structure"). The screen fades, control drops away (the root is anchored on
  the client), the character hides, and the lamp pool is suspended.
- **Lights and the cap:** the view makes its look's lights on invisible
  anchors in the bay and suspends the lamp pool (since 2026-11-09 the
  look's: Studio 7, Gallery and Workshop 5; counted in Play: 8 live lights
  in the view with Studio, the 7 and the campfire). Before the looks, four: Measured on the client
  (2026-09-28, final Play pass, every Light instance in the workspace):
  in the view, 5 = the four view lights + one DuneLife campfire; outside,
  13 = 12 pooled lamp lights + that campfire. The campfire is pre-existing
  (DuneLife, not the garage) and sits outside the pool's
  `maxLiveLights` (12) count either way; the garage adds no Light of its
  own.
- **The preview car:** a client-only, anchored, physics-free car on a
  minimal rig, turned with the plate.
- **The camera:** fixed 3/4 front right at 50 degrees, 7 to 8.4 m out,
  depending on the car.
- **The raised car in the lift bay:** built the same way (the kamri07,
  stock, lamps off).
- **Leaving** puts the character at `ExitSpot`, facing the road (0.06 m
  from it, measured), or after a drive-in back in the driver's seat of the
  parked car.
- **Exhaust flames make no light.** The flames (`ExhaustFlames`, on the
  driven car and on the turntable's REV) are particles and a brief colour
  glow on the tip, never a Light instance, so they add nothing to the live
  light count. Counted again in the round-2 final pass (every Light in the
  client's workspace): 5 in the view, REV flames included; 13 outside,
  with titanium flames firing at 126 km/h; none under the car.
- **Finishes under ShadowMap** (measured 2026-09-28 on a Lekzas and a kamri07, in red and in navy). The view's lights give no specular highlight, and Metal and Foil ignore Reflectance on these meshes. Before the retune, gloss, metallic and chrome looked like flat plastic. Glass is the material that answers the view's lights, so the finishes are now a Glass ladder (TUNING.md, CosmeticsConfig), and the fill light is a softbox over the car.
  - After, side by side: factory is flat; matte is duller; gloss has a lit sheen on the bonnet, roof and flanks; metallic is sheen over a deeper base (navy turns slate); chrome is pale silver.
  - A mirror chrome is out of reach without Future lighting or SurfaceAppearance maps.
- **Frame time in the view:** the same as outside (67 to 73 ms in this
  Studio, where the whole world runs at about 14 fps either way).

**The apron.** Painted on one transparent sheet over the pad: three
nose-in bays with wheel stops in front of the lift bay, a yellow hatched
keep-clear box in front of the open door, an arrow to it and GARAGE / كراج
on the road side, reading for someone facing the doors. A 2.4 m concrete
strip runs along the front. Yellow bollards guard the piers.

**Collision.** Walls, piers, lintels, the closed shutter, the window, the
roof, the columns, the backdrop, the floor, the door strip and the
turntable and its ring collide (22 parts); nothing else does.

**The client's handles** (directly under the `Garage` folder, which has
`GarageRoot = true`): `Turntable` (`GarageRole = "turntable"`, and
`ViewFrame`: its top centre looking into the garage), `DoorZone` (invisible
5 x 4 x 4 m box centred on the door line, LookVector into the garage), `ExitSpot`
(3 m outside the door, facing out, at root height 0.9 m), `LiftCarSpot`
(the raised car's tyre-bottom centre, 1.8 m up, nose to the back wall) and
`Backdrop`.

**Keep-out.** `Garage.keepOut(cfg, ctx, path, p, marginM)` is the building
plus the apron out to the lettering, with an 8 m margin. The scatter and
dune life ask it. Measured on a full build: no scatter or dune-life part
inside it (one sand drift was, until the drifts went on 2026-12-25).

**Interior looks** (2026-11-09, `GarageThemes`, client `Garage/GarageInterior`;
TUNING.md "GarageThemes"). The owner asked for the interior and its lighting
to read like a AAA garage. Each client dresses the display bay over the
shell, so every player sees the same room; nothing collides or replicates.
A look to compare with the main one since 2026-12-27: `majlisVivid`, the majlis
room in a low warm sun with violet shade (TUNING.md "Majlis Garage Vivid").
**The main look since 2026-11-12 is Sundown** (the owner, of the concept
`garage_thumbs_polish_G`: "try to replicate this interior for the garage ...
keep the current ui but the interior and positioning try to replicate as
best you can"): a brick workshop at the end of the day. The display bay's
left wall is brick with two roller doors open in it (3.6 and 4 m wide, 3.9
high, steel frames, the rolled shutters' boxes over them), the evening
outside; brick on the back wall and behind the line of columns (the lift
bay is out of the picture); a sealed concrete floor; a dark ceiling with
three steel beams; steel columns in the corner, between the doors and on
the back wall; five dark enamel pendants hung at 4.3 to 4.5 m; along the
back wall a bench with cans and a red toolbox under a board shelf, a tyre
hung up, a red roll cab, a black tool chest and a low cabinet; tyres
stacked by the doors, a drum and cartons in the far corner; the turntable
in a steel rim with a dark line round its foot. **The eye is on the car's
other side** for this look (`yawDeg` -30 in the look: about (4.1, 1.5, 7.0)
in the view frame), so the doors fill the screen's left and the back-left
corner sits just left of the car, as the concept has them; the view opens
on the same 3/4 front right (`GarageConfig.openFaceDeg`). **The doors are
the view's own set:** while the view is open the shell's left wall, its
lining, plinth and the AC unit on it are hidden on that client and stop
casting shadows, and outside the doors stand a glowing card of evening sky
and dunes (a Neon card, the sky painted over it in Frames on a SurfaceGui
and thinning toward the horizon so the card's glow comes through; no
image; 75 x 18 m, 30 m out) and sand over the pad; with the view shut the
wall is back and a steel shutter fills each doorway, so from outside the
building is whole. The world's own sun is behind the back-left corner there
((-0.59, 0.07, -0.80) in the view frame, measured) but does not reach in:
the warm light across the car's back and the floor is two of the look's
own spots through the doors, and the sun's streak on the floor inside each
door is painted (a strip along the light's way, fading out). **The room's
light is near neutral and the world's haze is off in the view**
(`env.atmosphere`: the world's evening Atmosphere, density 0.2 and haze
0.9, orange, fogged the room; with it and a warm ambient and grade the
first build was dim and orange from wall to wall, and the owner said
"lighting is still off, reffer to the image again"). Leaving puts the haze
back (checked: 0.2 / 0.9 again, the wall and shutters back). Seen in Studio's phone emulator only (14 fps, low detail): there the
view's lights take about ten seconds to come up after the view opens,
Tungsten's the same. Cost: 138 client parts while the view is open (the
sky card, the ground and the two streaks among them; two shutters in their
place while it is shut), five casting shadows (the left wall's brick), and
18 painted frames.
Until then the main look was Tungsten, one of three cozy looks the owner asked for
after the first cut's workshop read "so bright/glowy" (Tungsten, After
Hours, Golden Bay): the real workshop with red brick on the display bay's
back wall, a pegboard, oil-can shelves, a tin sign and a clock, lit by three
warm enamel pendants over the car, a twin-tube shop light over the camera's
side (the key on the car's flank, added when the owner found the first cut
"too dark"; that cut stays as Tungsten Low, and a brighter pass as Tungsten
Bright) and a wall lamp, the shell's painted-on light off in the view so the
lamps make pools. The first cut's looks stay
after them. Studio is a dark detailing studio: black epoxy floor,
charcoal walls, tall softboxes on the walls, a honeycomb of LED bars over the
turntable, an amber ring round the plate and an amber cove line at the foot
of the walls, the game's name lit on the panel behind the car, and smoked
glass to the workshop on the column line. Gallery is a white cyclorama with
an overhead light box; Workshop is the room as built, relit. Studio and
Gallery hide the shell's backdrop and the display bay's strip fittings and
dressing on that client; every look recolours the ring (Neon) and plate.
While the view is open the look also brings its lights, a studio skybox (the
paint and floor reflect the Sky, not the room: indoors red gloss reflected
sunset clouds and read pink), ambient, bloom, a grade and depth of field, all
put back on leaving; and the car gets a soft shadow on the plate, since no
view light casts one under ShadowMap. Cost: Tungsten 70 client parts, Studio 190 (about
100 the honeycomb's bars), Gallery 21, Workshop none.

**Cost.** 308 parts, ~5,900 triangles by the build estimate (23 cylinders
at 108: the turntable and ring, 16 tyres, the compressor tank, drum and
funnel, the extinguisher, the hose reel), plus 421 painted frames and 10
labels (about 860 triangles of quads and the glyphs). The triangle knob:
the display bay's tyre rack (the `shelf` props entry at u -12.66, v -5.2)
is five tyres and a rack, about 600 of those triangles; dropping that
entry is the cheapest cut that leaves the lift bay as it is. 27 parts cast shadows
(the shell, the roof, the lift, the sign). Built in 0.02 to 0.14 s.

The build's own lines (final Play pass, 2026-09-28, `testRoad`):

```
[World] garage: 308 parts, ~5900 tris by estimate, 0.03 s
[World]   garage       308 parts  ~  5900 tris
[World]   TOTAL      27985 parts  ~4321548 tris (whole world, not one viewpoint)
```

So the garage is 1.1% of the world's parts and 0.14% of its estimated
triangles (the station is 126 parts, ~1,372 tris). On the client the folder
holds 412 parts: the 308 built plus the raised kamri07 on the lift, which
the client builds.

**Seen from the spawn bay** (100 m away, across the carriageways). In this
Studio, at Automatic graphics quality while it runs at about 14 fps, the
garage is not drawn at all from the bay: it appears from about 78 m. A test
box at the same spot showed the cut is by distance, not by the garage's
parts. With the quality forced to level 10 it is drawn from the bay: sign,
doors and lit interior read as the first building on the left. A phone on
low quality may not show it from the spawn either; the apron and the
fascia's sodium lamps are what show first once it is drawn.

## The city section (`src/server/World/City/`)

A Riyadh-style city where the highway is going. The 3.6 km straight ends in
the city's gateway roundabout, an 88 m square the full 80 m of highway
lands on; the highway centreline is the grid's central boulevard, the grid
grows one block either side of it and two blocks south, and the skyline's
downtown cluster with its two landmarks stands beyond the grid's far edge,
so the towers rise dead ahead down the highway. The first build sat the
city off to one side with ramps and ringed the whole desert with low
blocks; the owner read the rings as random clusters of tiny buildings and
wanted the city ahead, so the rings and the ramps went (the ramp code
stays, driven by empty lists) and the old 30 degree curve at the end of
the straight went with them. Nothing hand-placed: `CityConfig.luau` and a
seeded random.

**Spawn.** The parking bay and the player spawn are on the transition
pad's right-hand wing (1,300 to 1,700 m down the road, off to the side of
the traffic) whenever the preset has a pad; a 40 m marked slab a
centimetre proud of the wing so the two never fight, ten slots across it,
with a painted line each side of every slot. Without a pad they fall back
to behind the start line. The spawn pad itself is invisible; it used to be
a white block on the wing.

**The pad is part of the road.** Each wing now widens in over a 60 m flat
asphalt triangle (a WedgePart on its side) at both ends instead of starting
with a square corner, a painted edge line runs round the wing and along the
diagonals, and the outer shoulder and kerb follow the wing's outer edge
rather than cutting straight across the pad, which used to split the wing
from the carriageway with a kerb line.

**Skyline.** The backdrop band along the right of the road, densest near
the start with the downtown cluster and the two landmarks there; see the
skyline notes above. It skips the city grid.

**Streets** (`Streets.luau`). A 2 x 2 grid of blocks 360 m across, about
770 m on a side. It was 4 x 2 at 420 m (1.7 km wide); the owner asked for
smaller and more refined, so the detail goes into each frontage instead.
Boulevards are 44 m kerb to kerb: an 8 m palm median, three 5 m lanes and a
3 m parking lane each way, with an LED line along both median kerbs, and
an 18 m kerbed lawn verge either side between the carriageway and the
parcels, planted with date palms on warm uplights: the wide green verge of
a Riyadh boulevard, and the room a roundabout ring needs at the corners.
Every parcel stands back behind its verge. Each block has one 16 m side street each way through its middle,
meeting at a plain crossing and ending at the boulevard kerbs, which cuts
the block into four parcels. Streets are slabs at the highway surface
height with the sand 5 cm below, so a slab that has not streamed in is a
step, not a hole; roundabout squares are their own slab and segments run
between them so nothing coplanar overlaps. Kerbs and pavements are drawn
per parcel (which is what leaves the kerb gap where a side street enters)
and do not collide. Boulevard markings are in a streamed `StreetDetail`
folder: worn dashes, parking-lane and median lines (the tyre tracks went
2026-12-16). The median's kerbs are collidable wedges that ramp 10 cm up
over 0.8 m, and each roundabout island has a 2.4 m mountable apron of
wedges up to its 35 cm top, so wheels ride up rather than snag (until
2026-12-16 a non-colliding kerb stood in front of a 17 cm collidable
edge). The towers' piazza is 3 cm up, not 10. Ramps, when a preset lists any, are waypoint paths
through the same `RoadNetwork.ribbon` the highway uses.

**Buildings** (`Buildings.luau`). Each parcel is filled by its block's
district. The owner cut the villa blocks after the first build, and the
grid later came down to four blocks: commercial and towers either side of
the highway's arrival, then the plaza (the meet spot) and commercial
behind them, and the skyline's downtown beyond the far edge
(with a keep-out so no backdrop building lands in a street). *Commercial*: rows of shops along both boulevard frontages and one
side street, 18 to 36 m wide, 3 to 7 storeys, gaps between some; each has a
glazed shopfront, a coloured fascia, an awning on most, a lit sign on some,
a ground-floor colonnade on a third, balconies on the second and third
floors of nearly half, AC units hung on the front (the mesh), a blue blade
sign off the corner on some, a rooftop billboard on a tenth, pilasters on
some, a stain band at the base, a parapet lip with a row of Najdi
crenellations on two in five, AC units and a water tank on the roof. Most
carry a shop sign with the name in Arabic over English (pharmacy, grocery,
laundry, gold, perfumes and so on), an opaque box so the lettering reads;
a half-transparent Neon box bloomed over its own text. The lit window
strips are off: on a textured wall at golden hour they read as blank pale
panels. The interior
is a car park. *Residential*: walled villa compounds 28 x 30 m around all
four edges, one in ten left empty; each a 2.4 m compound wall with a gate
on the street side, a 2 or 3 storey house set back inside it, half with a
smaller upper tier, a dish on most roofs, a wall AC unit (the mesh) at
first-floor height. *Towers*: four podium-and-tower blocks, the podium
three storeys with shopfronts on every face, the tower 14 to 30 storeys of
glass with mullions and floor bands, half with a setback, a lit crown, a
plant room. *Plaza*: all four parcels are one flat asphalt slab each with a
few worn rows of bays through the middle, bollards and planters along the
edges, lamps through it; this is the meet spot. One parcel used to be a
mosque; the owner had it removed.
*Residential* and *lot* still exist in the generator but no block uses
them.

Walls collide (compound walls, houses, shops, podiums, shafts, gates);
nothing else in the buildings does.

**Roundabouts** (`Roundabouts.luau`). Every boulevard crossing is a real
roundabout, built last. It carves a circle out of everything already laid
there, city and highway both: wide slabs (carriageways, verges) by
GeometryService subtraction, thin strips (markings, kerbs, LED lines, tyre
tracks) and the medians by clipping them arithmetically along their long
axis, props inside the ring removed whole. Medians are clipped rather than
carved because a carved union keeps its entire box as collision, and that
left an invisible 17 cm median lip across the ring. Then it lays a 48 m
ring (55 m at the gateway, which the highway's 79 m corridor runs into):
one Asphalt cylinder for the carriageway, a 1.5 m asphalt rim of 3 m
segments all the way round under the kerb, and a curved kerb of 3 m
segments between the approaches (a thin carved CSG ring rendered as filled
pale wedges, so it is segments). Each kerb arc ends exactly on the
centreline of the approach's own kerb, which is clipped to that same
circle, with a round post over the joint. The kerb stands 3 cm proud of the
lawn, and verges are carved to three quarters of the way under it with four
slightly turned cutters: a cylinder is a polygon both to the CSG kernel and
to the renderer, and with one cutter, a lawn level with the kerb and no rim,
the lawn z-fought the kerb, its cut edge poked out between facets and the
sand showed between the cylinder's corners and the kerb. The first row's
north verge also stops at the highway's outer kerb, so the highway kerb
runs on to the gateway ring. Then an edge line inside the kerb, dashed lane
lines, an island edge line, give-way teeth across every entering
carriageway, and a kerbed splitter nose with a lit keep-right bollard where
each median meets the ring. The island (22 m, 27 m at the gateway) has a
collidable kerb, an LED ring on it, lawn, a stone planter, a ring of date
palms each on an uplight, and scrub. The centrepiece turns round the grid:
a gold dallah, the Arabic coffee pot on a stepped plinth with LED lines on
each step, the way Gulf cities mark a roundabout; a KAFD-style obelisk of
four leaning glass pillars with LED edges, LED frames every 5 m and a lit
crystal; a lit fountain with a stone tier and a ring of jets. The gateway
gets two crossing parabolic steel ribbons with LED undersides over the
island and a stone name wall facing the highway, الرياض over RIYADH in
gold. Mesh lamp posts stand round every ring, arms over the carriageway.
Measured: the carve and build take 4.6 s of the world build; 1,944 sample
points across the nine rings are all level at 0.00 m.

**Saudi and futuristic detail on the buildings.** Shops carry a mashrabiya
(a timber lattice screen: frame, dark backing, slats both ways) over a
third-storey window on half of them, a row of Najdi diamond vents under
the parapet on just over half, on top of the crenellations, Arabic signs
and blade signs. Box towers get the skyline's LED language up close: a
strip up each corner and lit rings at random floors, in the skyline's
weighted palette. Mesh towers do not: their bounding box is not their
walls, and strips at its corners floated off the facade.

**Furniture** (`Furniture.luau`). Palms down every boulevard median (two
meshes, date and fan) and on the islands; street lamps on both pavements
every 45 m and one side of side streets every 60 m, which are the
highway's cobra-head mesh post at 0.85 (a 9 m boulevard post, arm over the
road, warm-white lens tagged for the twelve-light manager; the owner found
the old low-poly bracket lamp poor); a traffic
signal (boxes) where each side street meets a boulevard; parked cars (two
unbranded bodies from a low-poly pack plus its wheel mesh, five parts each)
in the parking lanes at 18% of slots; bins and benches (meshes) along the
pavements; clipped hedges between the median palms; realistic date palms (the owner's pick for the city, 2026-12-16; see "Palms") along the
shop fronts; bus shelters on the boulevards; zebra crossings across every
side-street mouth; bollards and planters round the plaza. Nothing here
collides.

**Counts.** City streets 691, street detail 1,660, buildings 6,013
(1,588 facade textures), furniture 5,605; skyline 1,145 parts (696
textures). Whole world 17,963 parts. The city is streamed; the highway
road, its palms and the skyline stay Persistent.

**Verified.** A raycast sweep every 2 m down the highway's right
carriageway into the gateway and on down the central boulevard (500
samples), and earlier along a boulevard through three roundabouts, a side
street and the plaza: no gaps, the surface within 5 cm everywhere except
the roundabout islands.

**Mesh buildings.** Two in five shop slots and half the tower spots take a
textured store mesh instead of a box: three office buildings from one pack
(a 71 m curtain-wall tower on a podium, a 37 m grey block, a 27 m cream
block with green glass), the plain modern offices a Riyadh business
district is full of. Each
is one MeshPart, cloned from a template loaded once by id, so nothing from
the store model itself ships. A block is scaled so its long side fills the
slot's frontage and its front sits on the shops' setback line, turned so
its long axis runs along the street; a tower is scaled within a per-mesh
range and never wider than a podium slot. This is where the real facades,
recessed windows and plant rooms come from; the box buildings around them
carry the tiled textures below.

**No Russian.** The owner saw Russian words in the city. They came from a
second facade pack whose blocks are St Petersburg streets with the shop
signs baked into the texture (СУПЕРМАРКЕТ, КАФЕ, ИГРОВОЙ). All of that pack
is out, along with its Soviet five-storey block, the slab tower (loose
wires and spikes round its base) and one classical European facade
texture. A pass over every TextLabel in the built world finds no Cyrillic,
and no rejected texture id is left on any part.

**Facade textures.** Every building body in the city and the skyline
carries a tiled window-grid texture on its four sides, three storeys a
tile, tinted toward the wall colour, with a random tile offset per
building so neighbours never line up: five mid-rise grids and five glass
grids from the Creator Store, all put on boards in the viewport and
looked at (no brands, no text). A decal id from the store does not load in
a Texture; the image behind it does, and the only way to get that id was
`InsertService:LoadAsset` on the decal inside Studio and reading
`Decal.Texture` (the public asset-delivery endpoint wants a login). The
textures replaced the window-band and mullion parts: city buildings went
from 9,046 parts to 6,013, and the skyline lost its per-floor bands too.
The lit window strip parts are now off in the city (litChance 0).

**Assets vetted and rejected.** In `AssetRegistry.luau`. The traffic light
and satellite dish listings were plain-part builds with scripts and are
built from boxes instead; the car pack's Cybertruck and Rimac are brands
and are not used; "Pacifico Parked Cars" are named after real models. Of
twenty-five "mesh building", "highway sign" and "desert bush" listings put
in the viewport for that pass, eight buildings, five plant clumps and one
tree were real single meshes; the rest were hundreds of plain parts, a
1.7 m prop titled as a building, or a green box. Five of the eight
buildings were later pulled for being European (see above). No paid kit
was needed.

**Scrub and trees.** The verge scrub draws from five desert grass and
shrub clumps (two free foliage sets that share meshes) plus the old bush,
all coloured to one olive, placed in clusters of one to three every 13 m
because desert scrub grows where the last plant held the sand; and an
acacia-style tree (a textured crown over a trunk) stands on the verge
every 150 m or so, the one thing besides the palms that breaks the horizon
at a driver's eye height.

**Frame rate.** Not measured from a focused window: the Studio window
cannot be focused from the MCP session and throttles to 15 fps unfocused.
The shadow caster count is the number to watch on a phone (about 900 in
the whole city, of which a few hundred are in view at once); `shadows` in
CityConfig turns palms or buildings off per type.


## Palms

The owner picked two palms on 2026-12-16 from photographs of eleven Creator
Store palms (the rejects and why are in AssetRegistry's rejected list):

- **Date palm** (`datePalm`, cube3D, store 89463346483188): textured trunk
  and a crown of fronds, 16 m at scale 1. Every palm in the city: medians,
  verges and roundabouts (thinned 2026-12-17 from 550 to 155, the shop-front
  row off; TUNING.md `furniture.medianPalmSpacingM`).
- **Slim palm** (`slimPalm`, Narrakin, store 471214939): one mesh, 15 m at
  scale 1. The palms outside the city: the highway's verges, the dunes, the
  meet, and the highway's median (date palms there were tried and taken out
  on 2026-12-25).
  (Earlier on 2026-12-16 the two were mixed 70/30, then briefly the other
  way round.)

The count is the same as before the swap; the date palm's crown is wider
(8.9 m across at scale 1, against 6.6 m for the old date palm and 6.8 m for
the slim palm), so the city's palms fill more of the view than the old ones.

Each piece wears its store model's SurfaceAppearance, shipped as instances
in `World/SurfaceLooks.model.json` because a game script cannot set a
SurfaceAppearance's maps (Plugin capability). With only the colour map as
TextureID the date palm's fronds rendered black on their shaded side.

Placement and counts did not change (the keys swapped, the random draws did
not): Scatter 270, DuneLife 124, city 550, meet 3, roundabouts 76.

Measured from the driver's seat at the spawn, Scatter's palms on screen:

| | Before (RewqNeveraH date + fan) | After (date + slim) |
|---|---|---|
| Triangles per date palm | ~490 | ~460 |
| Triangles per second palm | ~2,000 (fan) | ~525 (slim) |
| Scene at the spawn | 603 draw calls / ~700k triangles (fan palms on), 511 / ~276k (date only) | 610 / ~500k |

The scene number moves by ±100k with what has streamed in; the per-palm
figures are the reliable ones. The fan-palm figure is from the earlier
0a66751 measurement (91 fan palms, ~187k).

## Performance

**The twelve lights.** (Plus one: the exhaust pops' flash, a single PointLight per client that ExhaustPops moves to the newest pop within 60 m and fades in about 0.1 s; `ExhaustStyles`, 2026-10-05.) No lamp carries a Light instance. The server tags each
Neon head and the client keeps a pool of exactly `maxLiveLights` PointLights,
moving them to the nearest tagged heads every `lightUpdateInterval` (0.25 s).
The pool is a fixed size, so the cap is structural rather than a policy
something can violate. Measured at 12 live lights with 34 lamps streamed in.

**Shadows are counted, not sized.** Shadow cost scales with the number of
casters. An earlier pass with a kilometre of barrier casting put 643 casters
in frustum at once and cost 45 fps. The rule is few and tall: lamps, gantries
and palms cast because their long raking shadows are what make the hour
read; markings, scrub, rocks and the skyline do not.

**Guard rail posts.** Real posts are about 2 m apart. At 2.2 km that is 1,100
posts a side. `railPostSpacingM` is 12 m; it is the most expensive single
number in the config.

**The road's paint streams; the road does not.** Road is Persistent so the
car always has a surface, and a child of a Persistent model is Persistent
too, which meant every client held all twelve hundred dashes and tyre
tracks at all times. They now live in a sibling `RoadDetail` model that
streams like any decoration. None of it is physics.

**Streaming and client-side physics.** The client owns its car's physics, so
the suspension raycast runs against whatever the *client* has. A car at
240 km/h outruns the streamer, finds no road under it and falls out of the
world — which is what happened before `roadPersistent` was turned on. The road
is `ModelStreamingMode.Persistent`. The skyline is Persistent too, so
the horizon never pops. Everything else streams.

**Every scenery part** is Anchored, `CanTouch = false`, `CanQuery = false` and
`CanCollide = false`. The exceptions are the road surface, shoulders, kerbs,
ground, which need collision and queries so the
car can find them.

**Nothing loops.** The world is built once and never rebuilt. The only thing
still running is the light manager, on a timed loop with an exit flag.

## Measured

Whole world, `testRoad` preset, six lanes each way in a 64 m corridor with an
8 m median (measured before the corridor went to 72 m, then 80 m):

| system | parts | of which meshes |
|---|---|---|
| road (carriageways, median, shoulders, ground, bay) | 483 | 0 |
| road detail (markings, wear; streamed) | 1,603 | 0 |
| lamps (both shoulders, and the median at twice the density) | 794 | 0 |
| cityscape (two rings, downtown, two landmarks; Persistent) | 2,071 | 0 |
| signage | 40 | 0 |
| scatter (palms, scrub, rocks, dunes, camps, camels) | 629 | ~520 |
| dune field (sheets, ridges, seifs, crescents, mounds, outcrops, scrub; Persistent) | 1,011 | ~90 |
| relief: near desert, berm and crest (terrain, not parts) | 4.5 M cells | 0 |
| relief walls (invisible, collide) | 10 | 0 |
| **total** | **5,620** | **~520** |

The skyline is the biggest change from the first pass, which was ninety
boxes in one ring at 2.6 km and read as a bar chart. It is now two rings
(1,350 m and 1,900 m) of blocks and towers with tiers, lit crowns, antennas
and per-floor window segments, a dense downtown cluster of 44 slim towers
in the sector the road points at, and two landmark towers in that cluster:
a Kingdom-Centre style arch (slab, two pillars, sky bridge) and a Faisaliah
style pyramid from four corner wedges with a globe near the tip. All boxes
and wedges, no meshes, about 25,000 triangles, all Persistent so the horizon
never pops. A CornerWedgePart's tall corner is at its local (+X, -Z), found
by raycast; the docs do not say.

In frustum from the driver's seat, primitives only (mesh triangles are not
countable, see below):

| | parts | mesh pieces | primitive tris | shadow casters |
|---|---|---|---|---|
| parked at the start line | 1,178 | 59 | 13,400 | 95 |
| 105 km/h | 1,041 | 20 | 12,200 | 33 |
| 161 km/h | 838 | 0 | 10,000 | 0 |

That last row is why the palms are now Persistent: with the default streaming
radius nothing planted was in view at speed.

Only the asphalt, median, shoulders, pad, bay, spawn and sand collide. The
build-time audit printed exactly those names and nothing else.

**The phone pass (2026-09-19).** Measured in Play on the Mac: 27,725 parts,
61,063 client instances after join, 305 draw calls and 356k triangles at the
desert spawn, 115 to 211 draw calls in the city. Geometry is inside a phone's
budget; what is not is see-through surface and the join.

| | Before | After |
|---|---|---|
| Semi-transparent parts | 8,203 | 4,505 (the skyline windows and lamp heads, which need it) |
| Shadow casters | 5,515 | 2,496 |
| Client boots (HUD, menu) | after the world build | at join, behind a cover |

Road dashes, edge lines, city street paint and roundabout ring lines carried
their wear as Transparency: 3,700 parts the renderer had to sort and draw one
by one. The same fraction of `renderedAsphaltColor` mixed into the colour
looks the same and is opaque. The fence (2,503 casters, 700 m out) no longer
casts, and dune life casts only within `shadows.sceneryReachM` of the road.

**The join.** A full build is 16 to 28 s on the Mac (terrain is most of it)
and runs when a server starts, which for a solo tester is every join. The
server now creates `Remotes` before the build and sets the ReplicatedStorage
attribute `WorldReady` after it; the client boots at once, shows
`LoadCover` (since 2027-01-02 the loading screen, `src/first`) until the flag is true, and starts `WorldLights` only then
(it reads `WorldSettings`, which the build creates). Terrain chunks are written
nearest the spawn first. Shadow stats read 0 in Edit, so shadow cost can only
be measured in Play.

**The join, 2026-12-16.** The player no longer waits for the scenery.
`World.build` builds the road, lamps, skyline, signs, station and garage
and returns; the terrain, fence, scatter, dune life and city are built
after it in a background thread (`build.deferScenery`), the terrain
nearest the bay first (it was nearest the start line, 1.3 km from the
spawn) and yielding every 15 ms of work. The prop meshes all start loading
at the top of the build, side by side, with three tries each: one at a
time they took 22 s, and a single failed fetch had turned every lamp into
its stand-in. Measured in Play: WorldReady at 2.7 s after boot (was about
18 s), the scenery complete at 20.8 s, one server frame over 0.25 s while
it built (0.99 s). `ReplicatedStorage.WorldComplete` turns true when the
scenery is done.

**The join, 2027-01-02** (the owner: "when in game some things spawn in later
and take a while"). Since the old road the scenery took over a minute on a
fresh server. Same world, built sooner:

- The terrain is worked out by `build.reliefWorkers` Actors side by side
  (`ReliefWorker.server.luau`; `Relief.survey` is the plan both they and the
  main thread read, and it must stay pure). Written with
  `WriteVoxelChannels`, whose rounding differs from `WriteVoxels`: the
  occupancy is rounded first, or the sand lies 1.5 cm lower. Workers that
  stall are given up and their share is done on the main thread.
- All cuts of one roundabout at once. The city goes up last (beside the sand
  for some hours: the two held each other up, its roundabouts 19 s against 4
  to 8 alone, and the trees and fence waited for both). The fence, scatter, old road and dune life still wait for the sand: they
  raycast it (`Relief.surfaceY`). `City.sweep` then takes scatter off the
  rings.
- For the first `build.rushSeconds` the builder takes longer turns.
- On the client the far dunes and Riyadh's towers are cut side by side
  (they were cut one after another).

| Studio, fresh server, seconds from the client's start | Before | After |
|---|---|---|
| Sand, fence, trees, camels | 61 | 20 to 27 |
| WorldComplete | 69 | 24 to 28 |
| Far dunes and skyline, server already built | about 20 | 7 |

Single runs on a Mac that was short of memory (the same code varied by 2x).
Checked equal to the old build: every folder's part count and a hash of its
positions, 19,364,046 terrain cells and a sample of their occupancy. A server
that is already running has all of it; only the first player in sees it
arrive. Not measured on a phone or a live server.

Then, the same day, the scenery waits for the loading screen (the owner: "the
other parts can load in within a couple secconds of us joinning"). The spawn
and the sand within `build.nearM` of it are laid at once; the attribute
`SceneryHold` then stops the workers until the first client says its screen has
lifted (remote `Loaded`, `World.letGo`) or `build.holdSeconds` have passed.
After the lift, in Studio: sand, fence and trees 13 to 18 s, the whole world 16
to 24 s, which a new player spends picking a car. Same part count (29,664) and
terrain cells.

**Draw calls at the spawn, 2026-12-16** (driver's seat, in the kit car):
about 557, of which the engine's own passes (sky, atmosphere, shadows)
are some 270 wherever the camera is, the car about 80 to 100, the skyline
about 180 before this pass, the scatter 34, the station 9, the lamps 5.
The skyline's aura was split into 288 gradient frames and cost about 136
of them; at six fade strips it is 128 frames and about 58. The facades no
longer texture the backs of the skyline's buildings (474 Textures no one
could see). The city itself is 266 to 290 in total, lighter than the
spawn.

**Shadows and shop windows, 2027-01-01** (branch `temp-optimize`; the owner:
"optimize the map without visually chaning or braking anything"). Shadows were
half or more of the draws nearly everywhere, and nearly all of them were the
cars', not the scenery's. What changed, none of it meant to be seen:
- a car casts from the pieces that make its outline (`Shared.CarShadows`, made
  by `tools/carbody/shadows.py`): the Kamri 41 pieces for 90, the Kruzer 80
  41 for 73, the Shabah 28 for 49;
- whoever sits in a car casts none, and neither does a player's own car while
  it waits under the road (client `CarShade`). First person has all of the
  cabin's shadows back;
- the shop windows' shelves are drawn after all the panes (City/Buildings):
  220 draws from 31 shopfronts became about 120;
- the menu's blur is off, not at size 0, while no menu is open.

Shadow draws from the driver's view, the two car changes switched off and on
in one session (two turns each, 16 readings a turn; the windows are already in
both columns):

| Spot | Shadow draws before | after | All draws before | after |
|---|---|---|---|---|
| The spawn | 356 | 252 | 699 | 669 |
| The bay, looking to the old road | 281 | 224 | 642 | 623 |
| Highway at 600 m, to the city | 374 | 152 | 746 | 540 |
| The hamlet on the old road | 367 | 199 | 704 | 554 |
| Into the city | 337 | 162 | 718 | 549 |
| Middle of the city | 353 | 167 | 665 | 472 |

Another player nearby should save about the same again. Not measured on a phone, nor
with a second player. Left alone because it would show or is risky: the
terrain, the streaming distances, the lamps' lights.

Triangle counts for the meshes are the honest gap. Roblox does not expose
them to Lua, and `EditableMesh` refuses assets the place owner did not upload,
so the date palms, scrub and rocks cannot be counted from here. Read them from
Studio's Asset Manager, or from the render stats with the window focused.

Frame rate cannot be read from an MCP session: Studio throttles an unfocused
window to a flat 15 fps regardless of load (hiding every scenery part changed
nothing), and a scripted click into the viewport does not take focus. The
debug panel now shows FPS on its first line; press play, click the viewport,
and read it there.
