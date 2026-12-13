# Hajwala (Roblox)

A Roblox game about Saudi hajwala: highway drifting and two-wheel ("natl") driving. It runs on a desert highway that leads into a small Riyadh-style city.

## Read first
- **`BEHAVIOURS.md`:** general rules of thumb for Roblox development: engine traps, terrain, atmosphere, assets, performance, verification, working with the owner. Follow it, and add to it when the engine surprises you.
- **`WORLD.md`:** how this world is built and why, with measured numbers.
- **`TUNING.md`:** every config field, what it does and which way to move it.
- **`ref/INDEX.md`:** the owner's four general design references and when to read each (`STORE_DESIGN.md` before store work). Beside them, `ref/garage-store-presentation.md` (2026-11-11): how the garage, the store and a reveal should look, sound and feel; read it before presentation work, then UI_SYSTEM.md "Garage and store presentation" for what of it is built and what was left out on purpose. Read the matching reference first; project docs and the owner's words win over them.
- **`UI_SYSTEM.md`:** the UI's design tokens (`src/shared/UITheme.luau`) and the rules for using them: one sodium accent, bilingual titles, tap targets, shop item states.
- **`DESIGN.md`:** the vehicle model (suspension, tyres).
- **`RIG_SPEC.md`:** the car rig and body contract.
- **`tools/carbody/README.md`:** the store-car standard: how every car is split, named and debadged, which store-script features we keep (engine sounds, ignition, horn; the car's own lamp parts driven by our `CarLamps`), and the steps to add a car. Keep it current when the standard changes.
- **Design docs:** `hajwala-game-design.md`, `hajwala-niche-thesis.md`, `hajwala-project-phases.md`.
- **`BRANCH_STATUS.md`:** branch layout, and what is parked and why.

## Layout
One line per folder; UI_SYSTEM.md "Code map" has each folder's full history and every look attribute.
| Path | Maps to | What lives there |
|---|---|---|
| `src/server` | ServerScriptService/Server | Spawning, rigs, scoring, economy |
| `src/server/World` | ServerScriptService/Server/World | The world build: RoadNetwork, Relief (terrain dunes and the shared `Relief.border` lookup), Fence, Scatter, DuneLife, Cityscape (skyline and aura), Station, Garage (the walk-in workshop), Lighting, City (`City/`). See WORLD.md |
| `src/client` | StarterPlayerScripts/Client | Input, camera, vehicle controller, effects, car looks, the HUD (`HudLab/`), the menu (`Menu/`), the top row (`TopBar`), the garage (`Garage/`), the dealership (`Dealer`) and the UI kit (`UI/`). See UI_SYSTEM.md "Code map" |
| `src/case` | ReplicatedStorage (`CaseOpening`, `CaseCard`), StarterPlayerScripts (`CaseClient`) | The owner's daily case scripts; `CaseLook` and `CaseFx` in `src/client` dress the opening. See UI_SYSTEM.md "The daily case opening" |
| `src/shared` | ReplicatedStorage/Shared | CarConfig, CarCatalog, VehicleSim, VehicleRig, UITheme, CosmeticsConfig, GarageConfig, CarLook, tests |

UI rules from the map:
- **Touch controls:** hide Roblox's own through `TouchControls` only. Never set `ModalEnabled` directly.
- **A new car needs a painting** from `Make.painted` for the car menu (UI_SYSTEM.md "The car menu").
- **Look attributes** on the LocalPlayer (`StoreToday`, `GarageFrame`, `CarsLook`, `TopRow`, `CashLook`, `SettingsLook` and the rest) switch between looks the owner is choosing from. See UI_SYSTEM.md "Code map" for each one's values.

Where the settings live (details in UI_SYSTEM.md "Code map", "Where the settings live"):
- **World:** `src/server/World/WorldConfig.luau` and `City/CityConfig.luau`. See WORLD.md and TUNING.md.
- **Car:** `src/shared/CarConfig.luau` and `CarCatalog.luau`, with the drive (`CarConfig.arcade`, `ArcadeFeels`), first person (`CarCockpits`, `CarDashes`), paint (`PaintLooks`), drift modes (`DriftStyles`) and flames (`ExhaustStyles`) beside them. See TUNING.md.
- **Store and economy:** `StoreConfig`, `ShopConfig`, `PlateConfig.roll`, `CaseConfig`, and each item's `drop` / `robux` / `productId` in `CosmeticsConfig`. Product and pass ids are 0 until the owner makes them in the Creator Dashboard. `CaseConfig.unlimited` must be false before launch.
- **Garage and UI:** `WorldConfig.garage` (the building), `GarageConfig` (the view), `GarageThemes` (the interior's looks; TUNING.md "The indoor looks"), `CosmeticsConfig` (items), `UI/Theme.luau` and `UITheme.luau` (tokens), `UI/Strings.csv` (strings).

World code works in metres; convert with `ctx.s(m)` (studs = m / 0.28). The road starts at the origin and runs along -Z; +X is the road's right; the sunset is on the left.

## Commands
- **Type check:** `bash scripts/analyze.sh` (strict luau-lsp). `World/init.luau` and `Station.luau` have known baseline errors, so only new errors in touched files matter. The uncommitted car-rig changes add BodyBuilder errors.
- **Specs:** in Studio Edit, swap a fresh clone in as `Shared` for the run, because server modules under test (Economy, PlateRegistry) require `ReplicatedStorage.Shared` by path and Edit caches the old one: `local o = game.ReplicatedStorage.Shared; local c = o:Clone(); o.Name = "Shared_orig"; c.Parent = game.ReplicatedStorage; task.wait(1); local ok, p, f = pcall(require(c.Tests)); c:Destroy(); o.Name = "Shared"; return p.." "..f`, all in one `execute_luau`. A plain `require(game.ReplicatedStorage.Shared:Clone().Tests)()` gave 9 false EconomyCodec.spec failures (stale CosmeticsConfig without tint) on 2026-09-28. 14 VehicleRig.spec failures come from the uncommitted car-rig changes.
- **Rojo:** `rojo serve` (Rojo 7.7 via Rokit).

## Studio workflow (MCP)
- **Studio id:** changes between sessions (it was `9a8b2d85-e643-4b20-81cd-c7a90005d565` on 2026-09-15); call `list_roblox_studios` each session.
- **Sync with Rojo, not HTTP:** newer Studio MCP builds run executed code without the Network capability, so `HttpService:GetAsync` (the `scripts/mcp_sync.py` + loader route) and `VirtualInputManager` both fail. Run `rojo serve` and connect the Rojo plugin; Rojo syncs into the **Edit** tree, so a running Play session keeps the old modules until Play is restarted.
- **Driving the UI:** the MCP `user_mouse_input` / `user_keyboard_input` tools send real input (`instance_path` aims at a GuiObject). Mouse drags do **not** scroll a ScrollingFrame (only touch does); use `scrollUp`/`scrollDown` to test scrolling.
- **Phone UI without a device:** set the LocalPlayer attribute `ForceTouch = true`; the menu and the garage re-lay out in touch metrics. To see a phone's proportions in Studio's taller viewport, also set `ScreenSim` to a Vector2 (the owner's phone under the top bar is about `724, 354`): they are drawn for that size at the viewport's top left (`Parts.screen`). Clear it after.
- **Phone UI in Studio's device emulator** (the owner turned it on 2026-11-12; prefer it to `ScreenSim`, which moves only the menus): it is a Studio toolbar control, so ask the owner to switch it on or change the device; executed code cannot. In it `screen_capture` shows the whole phone screen (the notch's strips too) but not Roblox's own top-left buttons, `UserInputService.TouchEnabled` is true, and a click from `user_mouse_input` lands as a touch. Send clicks by coordinates, not `instance_path` (which lands a notch's width off and ignores the top inset): `x = AbsolutePosition.X + AbsoluteSize.X / 2 + the left safe inset` (59 on the emulated phone: the capture's width over its scale, less `ViewportSize.X`, shows it), `y = AbsolutePosition.Y + AbsoluteSize.Y / 2` as it is, negative for the top row. Captures of every page as of that day: `assets/generated/ui/refs/current/emu/`.
- **Drive menus with real input, not `require`:** a module required from `execute_luau` is a separate instance, so `require(...SpawnMenu).openTab()` opens nothing; click with `user_mouse_input` (the top bar's buttons, the menu's words) and read the PlayerGui.
- **When the Rojo plugin has dropped and the owner is away** (it shows a WebSocket error after `rojo serve` restarts, and only a click on Connect brings it back): `python3 scripts/studio_patch.py init`, then `plan` writes the edits since the baseline as `chunk_N.luau` line patches (in `$STUDIO_PATCH_DIR` or the temp folder); run each with `execute_luau` in Edit, then `commit`. Each patch checks the Source's byte length before and after. A chunk is sent as the call's `code`, so it costs its size in tokens: keep syncs small. Tell the owner the plugin still needs its click.
- **Old HTTP sync (only where executed code still has Network):** `python3 scripts/mcp_sync.py --manifest` with `python3 -m http.server 8765 --bind 127.0.0.1` in the repo root, then run `scripts/studio_loader.luau` via `execute_luau` in Edit.
- **Either way, server or world code needs Play stopped and started again.**
- **World preview in Edit:**
  1. Clone `ServerScriptService.Server.World` into ServerStorage as `WorldPreview` and call `require(clone).build()`.
  2. Move `workspace.CurrentCamera` (CFrame and Focus) to the spot for a few seconds, then `screen_capture`.
  3. Clean up: destroy workspace `World`, `Road`, `RoadDetail` and `City`, run `Terrain:Clear()`, and destroy the clone.
- **Driving harness** (Client datamodel):
  - Set `InputOverride = true` on the LocalPlayer, then `OvThrottle`, `OvSteer`, `OvBrake` (numbers) and `OvHandbrake`, `OvLeanLeft`, `OvLeanRight` (booleans).
  - Spawn with `ReplicatedStorage.Remotes.SpawnCar:FireServer(id)`; the car is `Humanoid.SeatPart.Parent.Parent`.
  - Reset the car from the client with `PivotTo` and zeroed velocities, and turn `InputOverride` off afterwards.
  - Live config reload: set `OvReload = true` from the Client datamodel.
  - Trying drift numbers live: set the LocalPlayer attribute `DriftLab` to a JSON partial config (`{"line":{"hold":0.8}}`); it is merged over the car's styled config at once (Studio only), and `""` turns it off. `DriftStyleAny` forces a mode on any car.
  - The override bypasses the keyboard's steer ramp (4/s out, 8/s back); ramp `OvSteer` per frame to measure what a keyboard player gets.
  - Framing speed effects: set the LocalPlayer attribute `SpeedFeelKmh` (Studio only) to the speed the camera's view, shake, speed lines and wind should read, anchor the car, then capture. `screen_capture` of a moving car takes about 30 s, so the car must stay on the 3.6 km straight that long.
- **Trying sky values live:** the client resets `Lighting.ClockTime`, `Brightness` and `ExposureCompensation` to the player's Sunset/Night choice (`SkyConfig`, `client/Sky.luau`). In Studio, tick the LocalPlayer attribute `SkyFree` (Client view: Players > you > Attributes) to stop that; untick to restore. Tell the owner about it when they want to experiment with the sky.
- **Debug readouts:** `Dbg*` attributes on the LocalPlayer, updated at 30 Hz.
- **The kit cars (branch `drive-test`):** since 2026-12-13 the switch holds 1.6 Loose and, for the owner to compare, its three size fits (1.6 Drawn Wheels: the kit unseen and unchanged, the full-size car's wheels in its arches copying the kit's, smoke and tyre marks moved under them, a mode's `drawnWheels`; 1.6 Small Body: the body drawn at real size, a mode's `trueSizeLook`; 1.6 Big Kit: the kit grown 1.2 times with its size numbers, a mode's `kitScale`; TUNING.md "The kit and our cars' size"); a fifth car, 1.6 Quick Swing, is 1.6 Drawn Wheels made easier to swing round (a mode's `swingShare`, server `KitCar.swingWeight`; TUNING.md "1.6 Quick Swing"); the driver sits in our car's driver's seat, not the kit's middle (`KitTune.driverSeat`, done by server `KitCar` on the seat weld) (1.6 Before and 1.6 Control are parked), wearing our own HUD and engine sound through a pretend gearbox that never touches the drive (client `KitHud`, `Shared.KitGearbox`, `KitTune.gearbox`; TUNING.md "1.6 Loose alone"), and on a phone our own controls in place of KitTouch's (client `KitPad`, `KitTune.ownControls`; every kit panel hidden and every kit sound silenced, our engine, screech and wind in their place). Earlier that day the switch held only 1.6 Before (1.6 Loose as it was before the tap clip's round, for the owner to compare), 1.6 Loose and 1.6 Control (1.6 Loose with a catch, a slide-depth ease and a limit on how fast a slide closes, all in client `KitCounterSteer`; try its numbers live with the LocalPlayer attribute `KitSteerLab`; TUNING.md "1.6 Control"); the kit camera zooms by pinch or wheel, swings round the car by a drag (our `FreeLook`) and has our first person on V or the top row's CAMERA (client `KitCockpit`, attribute `KitView`; TUNING.md "The kit camera moves by a drag, and has first person"); every other kit car named below is set up but off it (`KitTune.parked`; move an id to `KitTune.order` to bring it back), and the DRIFT, FWD and CLIPS tabs are off (`ArcadeFeels.phoneButton`, `PhysicsModes.button`, `ClipModes.button` = false), by the owner's "remove all the irrelevant drift options for right now". the blue KIT tab while driving (Z on a keyboard) builds a real A-Chassis 6.81T car (the old 2017 kit, front-wheel drive, set to the owner's two recordings of the other game) ahead of yours, then gives your own back. The old kit has no phone buttons and a desktop dial, so on a touch screen client `KitTouch` hides its panels and draws ours (arrows, GAS, BRAKE, LEVER, D / R, a small readout; `KitTune.touch`). Numbers in `src/shared/KitTune.luau`, built by server `KitCar`, dressed and switched by client `KitCar`. The kit itself is in the place, not in git: `ServerStorage.AChassis681T` (Creator Store asset 1218274008), with `scripts/kit_patch.luau` run on it once in Edit. Without it there is no KIT tab. To try numbers without stopping Play: the player's attribute `KitLab` on the server, JSON `{"tune":{...},"tires":{...}}`, then switch to the kit car again. To drive it from the harness: fire the kit's `A-Chassis Interface.Drive.VirtualInput` in the PlayerGui with `({KeyCode, UserInputState, UserInputType = Keyboard}, false)`. TUNING.md "The kit car" has what was measured. Since 2026-12-12 the tab steps four cars (`KitTune.modes`): Kit Classic, then three free Creator Store hajwala cars as published (`ServerStorage.Kit_StorePack`, `Kit_StoreSedan`, `Kit_StoreTune`, made once in Edit by `scripts/kit_store.luau` from the inserted `Read_*` assets; a missing one is left off the switch). The other game is really built on the newer kits (its controls panel says A-Chassis 1.6 / 1.7): the first car is **1.6 Step** (the stock 1.6 kit with the straight-line numbers read off the owner's three 1.6 clips, nothing for turning yet; TUNING.md "1.6 Step" also has the turning runs that were measured and not saved), then **1.6 Loose** (1.6 Step with the fade off, a looser rear and a counter-steer of ours, client `KitCounterSteer`, a mode's `counterSteer` field: the other game's 1.6 panel lists ToggleCS, the official 1.6.6 kit has none), then **1.7 Step** and **1.7 Loose** (1.7 Step with the steering fade off and a looser rear, built from it in code) (the stock 1.7 kit physically, a mode's `bare = true`, with the straight-line numbers read off the recordings laid on one at a time; TUNING.md "1.7 Step"), the next two are the official kits exactly as they ship (**1.7 Stock**, **1.6 Stock**: a mode's `stock = true`, nothing laid on them, only our look drawn over and our phone buttons), then **AC 1.7**, the tuned one (`ServerStorage.Kit_AC172`, and `Kit_AC166` for a 1.6 car that is not on the switch yet; both made once in Edit by `scripts/kit_new.luau` from `AChassis172_Official` and `AChassis166_Read`). Their keys are Up / Left / Right / Space, their tyre numbers go on `Plugins.Tires.Tune`, and on a phone their lever latches (`leverLatch`). Every kit car has the other game's camera (`KitTune.camera`, client `KitCamera`: it looks along the direction of travel, not the car's nose; nil gives Roblox's back). Two more are tuned toward the recordings: Kit Match (the Pack's car) and Sedan Match (the Sedan's car on its own fixed-grip wheels, a mode's `wheels` field; `"wheels":{"rear":0.14}` in `KitLab`). On a phone a LOOK chip steps the controls' looks (player attribute `KitButtons`: dark, addon, plain, own). Two store cars start with the engine off: press their Start button, or set `IsOn.Value = true` on the interface from the harness. Emulator touches needed `y + 20` that day; check with a `UserInputService.InputBegan` print before trusting a miss.
- **Focus Studio first** (`osascript -e 'tell application "RobloxStudio" to activate'`) before builds, captures or timing.
- **Check `DriverSeat.Occupant` before taking the car:** the owner often leaves Play running to test by hand.

## Conventions
- **Strict Luau.** `--!strict` on every file.
- **No invented or deprecated APIs.**
- **Tunables live in the config modules**, never inline. Comment the why, including the owner's request history, next to each number.
- **Shared lookups:** terrain, fence, props and dune life all read `Relief.border` (`heightAt`, `layersAt`, `insideFence`, `clearOf`, the city circle). Keep them agreeing through it.
- **Scenery** is anchored and non-colliding unless the car must hit it; anything that collides is also queryable.
- **No real brands.** The sedan is the "Kamri".
- **Docs travel with the change:** update WORLD.md or TUNING.md in the same commit, with measured numbers. Print build cost in `[World]` report lines.

## What the owner expects
- **Measure in Studio and report before and after numbers in a table.**
  - Drive with the harness, never a scripted driver.
  - Never tune to pass a test.
  - Leave feel calls to the owner and name the knob.
- **Show screenshots for visual changes**, from the driver's view where it matters.
- **Subtle means subtle.** Remove means remove completely. Distances: err generous. Scenery: calm, natural, sparse, never in lines.
- **Driving feel targets:**
  - 360s easy, chained tricks keep speed, 720s may stay hard.
  - Nothing feels like ice; launch is quick "off rip".
  - Natl: "first tap gets it up, later taps keep it".
  - Steering lock stays 38 degrees unless argued for.
- **Keep every step committed and working.** The owner redirects mid-task.

## Git
- **Stage specific files only.** The working tree holds uncommitted car-rig changes that are not ours: RIG_SPEC.md, RigBuilder, CarCatalog, VehicleRig, VehicleRig.spec, tools/carbody (`kamri.py`, `meshkit.py`; `plate.py` and `apply_catalog.py` deleted). Do not commit or discard them without being asked.
- **End commits** with the session's Co-Authored-By and Claude-Session trailers.
- **Give the owner a link for every commit:** `https://github.com/shivupl/sunset_drift_roblox/commit/<sha>`. A link only works once the branch is pushed; ask before pushing.
- **Branches:** `main`, plus parked local branches listed in BRANCH_STATUS.md (the exhaust backfire). Work on `main` or a short-lived branch merged back into it, and record a parked branch there.
- **Switching branches with the owner's uncommitted CarCatalog:** back the file up, `git stash push -- src/shared/CarCatalog.luau`, switch or merge, `git stash pop`, then `cmp` against the backup. Then check Studio got it back: Rojo can miss the pop (2026-10-06: Studio kept the committed catalog, 132,163 bytes against the working copy's 130,893, and the 14 VehicleRig failures vanished). Compare `#game.ReplicatedStorage.Shared.CarCatalog.Source` with the file's byte count; if they differ, write `git show HEAD:` over the file, wait 2 s, write the backup back, wait, `cmp` again (rewriting identical content sends nothing). To commit our own CarCatalog lines, build the staged file from `HEAD` with only our car's entry block swapped in from the working copy, then `git hash-object -w` it and `git update-index --cacheinfo`; check `git diff --stat` then shows only the owner's lines unstaged. (A hand-made `--unidiff-zero` hunk patch once put a pure insertion in the wrong table.)
