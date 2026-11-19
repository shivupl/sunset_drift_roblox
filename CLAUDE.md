# Hajwala (Roblox)

A Roblox game about Saudi hajwala: highway drifting and two-wheel ("natl") driving. It runs on a desert highway that leads into a small Riyadh-style city.

## Read first
- **`BEHAVIOURS.md`:** general rules of thumb for Roblox development: engine traps, terrain, atmosphere, assets, performance, verification, working with the owner. Follow it, and add to it when the engine surprises you.
- **`WORLD.md`:** how this world is built and why, with measured numbers.
- **`TUNING.md`:** every config field, what it does and which way to move it.
- **`ref/INDEX.md`:** the owner's four general design references and when to read each (`STORE_DESIGN.md` before store work). Beside them, `ref/garage-store-presentation.md` (2026-11-11): how the garage, the store and a reveal should look, sound and feel; read it before presentation work, then UI_SYSTEM.md "Garage and store presentation" for what of it is built and what was left out on purpose.
- **`UI_SYSTEM.md`:** the UI's design tokens (`src/shared/UITheme.luau`) and the rules for using them: one sodium accent, bilingual titles, tap targets, shop item states.
- **`DESIGN.md`:** the vehicle model (suspension, tyres).
- **`RIG_SPEC.md`:** the car rig and body contract.
- **`tools/carbody/README.md`:** the store-car standard: how every car is split, named and debadged, which store-script features we keep (engine sounds, ignition, horn; the car's own lamp parts driven by our `CarLamps`), and the steps to add a car. Keep it current when the standard changes.
- **Design docs:** `hajwala-game-design.md`, `hajwala-niche-thesis.md`, `hajwala-project-phases.md`.
- **`BRANCH_STATUS.md`:** branch layout, and what is parked and why.

## Layout
| Path | Maps to | What is in it |
|---|---|---|
| `src/server` | ServerScriptService/Server | Spawning, rigs, scoring, economy |
| `src/server/World` | ServerScriptService/Server/World | The world build: RoadNetwork, Relief (terrain dunes and the shared `Relief.border` lookup), Fence, Scatter, DuneLife, Cityscape (skyline and aura), Station, Garage (the walk-in workshop), Lighting, City (`City/`) |
| `src/client` | StarterPlayerScripts/Client | Input, camera, HUD, the menu (`Menu/`: CARS, the store's TODAY, PLATES, CASE and PASSES, SETTINGS; the store's pages draw through `UI/Screens/Store`), the dealership's showroom (`Dealer`: the + card in MY CARS opens the garage's view as a showroom with a car you do not own on the turntable, drawn by `UI/Screens/Dealer`; the LocalPlayer attribute `DealerLook` picks "floor" / "inside" / "list", the last being the menu's own list: UI_SYSTEM.md "The dealership as a showroom"), the driving HUD (`HudLab/`: SUNSET is the version in use, `SunsetHud`, `SunsetControls`, `SunsetTop`; the older versions stay switchable), the daily case's opening (the owner's own scripts, `src/case/`: `ReplicatedStorage.CaseOpening` and `CaseCard`, played in the place's `workspace.CaseScene` by OPEN on CASE, inside `CaseLook` (its painted room, the sun as its lamp, the drop's chip) with `CaseFx` playing the show round it (black in and out, sound, light in the drop's tier colour; `CaseConfig.show`; in Studio the LocalPlayer attributes `CaseRate`, `CaseSeek` and `CaseTier` hold, move and recolour it); UI_SYSTEM.md "The daily case opening"), the store's pop-outs (`Popouts`, `PopoutConfig`), who hides Roblox's own touch controls (`TouchControls`: a drive, the menu, the garage and the welcome each say so; never set `ModalEnabled` directly), the overhaul's UI (`UI/`: `Loc` strings, `Motion`, `Sound`, `Chrome` (the title block and the cash every screen wears), `Components/` (Button, ItemCard, ItemRow, CarCard, PosterCard, TabBar, Modal, Toast, RevealPlayer...), `Screens/` (Garage, Store, StoreShelf, Cars: the car menu, a painted road across the whole screen with each car a painting from `Make.painted`, so a new car needs one (UI_SYSTEM.md "The car menu"); WelcomeCars: the welcome's starter cars as a scene; WelcomePlate: the first plate rolled beside the car in that scene, the plate fitted on its bumper; the LocalPlayer attributes `StoreToday` ("polish" / "push" / "open": TODAY's looks; "strip": the whole store on one sideways rail, every page built at once, UI_SYSTEM.md "Two more looks with the game behind"), `WelcomeCars` ("cards"), `WelcomePlate` ("panel"; "row": the scene's pane with its cards four across), `WelcomeBack` ("corner" / "tab" / "title": where the plate step's way back to the cars stands; a Studio chip beside SKIP walks them) and `CarsLook` ("open" / "side" / "low": the car menu over the game instead of its painted road, walked by its LAYOUT chip; "stage": the menu before it) pick between looks the owner is choosing from or bring an earlier one back; in Studio `WelcomeRate` is the welcome scene's clock: 0.1 a tenth of the speed, 0 still, for judging or capturing its motion); the theme is `src/shared/UI/Theme.luau`, the strings `src/shared/UI/Strings.csv`; docs/ui-direction.md), vehicle controller, effects, car looks (`CarCosmetics`), the garage view and panel (`Garage/`; `Garage/Looks` are the older layouts the menu's CARS and SETTINGS still draw through; `Garage/Rev` the held REV) |
| `src/shared` | ReplicatedStorage/Shared | CarConfig, CarCatalog, VehicleSim, VehicleRig, UITheme, CosmeticsConfig, GarageConfig, CarLook, tests |

Where the settings live:
- **World:** `src/server/World/WorldConfig.luau` and `City/CityConfig.luau`.
- **Car:** `src/shared/CarConfig.luau` and `CarCatalog.luau` (each car's `drivetrain.layout`); the drive is `CarConfig.arcade` (`VehicleSim/Arcade.luau`, replaces the tyre model and its drift assists; its side variants in `ArcadeFeels.luau`, I in Studio, the top row's DRIFT tab on a phone while `ArcadeFeels.phoneButton`); first person (the DRIVER camera view, `CarConfig.camera.firstPerson`; each car's eye and turning steering wheel in `CarCockpits.luau`; the working dash gauges in `CarDashes.luau`); how paint catches the light in `PaintLooks.luau` (each garage finish as painted outdoors and the sunset sun's hour; B cycles its variants in Studio); drift modes per drivetrain in `DriftStyles.luau` (bought and fitted as tyres in the garage, `CosmeticsConfig` category `tyre`; placeholders since the arcade drive, which ignores them: UI_SYSTEM.md "Tyres are placeholders"; O / Shift+O in Studio; L reloads them; the line that keeps a held slide on the highway is `CarConfig.line`); exhaust flame styles in `ExhaustStyles.luau` (garage flames, category `flame`; P in Studio).
- **Store and economy:** `src/shared/StoreConfig.luau` (the shelf: the daily drops, the weekly sets, the reset hour, the Robux ladder; `Store.luau` deals it from the clock, the same on every server), `ShopConfig.luau` (car prices, the three starter cars a new player picks from, the two passes; no cash is sold), `PlateConfig.roll` (the first plate's free roll; both are the welcome, `client/Welcome.luau`, which every Studio Play shows: SKIP (STUDIO), bottom left of its first screen, takes the default car), `CaseConfig.luau` (the free daily case; `unlimited` holds its one-a-day limit off everywhere for testing: false before launch), `PopoutConfig.luau` (the store's pop-outs on the HUD: which kinds, how long, how far apart), and each item's `drop` / `robux` / `productId` in `CosmeticsConfig.luau`. Product and pass ids are 0 until the owner makes them in the Creator Dashboard. `ref/` holds the owner's general design references (store, game design, feel, living world): read the matching one first; project docs and the owner's words win over them.
- **Garage and UI:** `WorldConfig.garage` (the building), `src/shared/GarageConfig.luau` (the view), `GarageThemes.luau` (the interior's looks, Sundown main since 2026-11-12: a brick bay with two open doors, the view's eye on the car's left; and the view's lights, sky and grading; T cycles them in Studio while the view is open; a look's `env.sun` brings the real sun in through its doors while the view is open, since under ShadowMap lamps cannot shape a car: TUNING.md "The garage's sun"; `showroom` is the dealership's room, forced while it is open and not one of the garage's looks; `GarageConfig.dealer` is its framing and its cabin view), `CosmeticsConfig.luau` (items and how looks are drawn), `UITheme.luau` (UI tokens). A PC's pointer and keyboard are `src/client/Hover.luau` and `Garage/Looks/Keys.luau` (UI_SYSTEM.md "The PC pass"); the menu is SHOWROOM (`Menu/Looks/Showroom.luau`; a PC's size is `Showroom.PC`, 95% picked 2026-11-10; no key legend), the plate shop the SHELF (`Menu/Plates.luau`), the garage SHOWCASE on a PC and GLASS on a phone (`Garage/Looks/Layouts.luau`): one look each since the owner's picks of 2026-11-09.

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
