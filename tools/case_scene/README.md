# The case room's layers

The daily case opening plays the owner's scene (`workspace.CaseScene`, their
CaseOpening timeline) inside layers made from an enhance concept, the way the
welcome's starter scene matched its concept (client `CaseLook.luau`, numbers in
`CaseConfig.look`, TUNING.md "The case room"). How the layers were made:

1. **The room painted from the game's own camera.** `case_plate_game_cam` in
   `tools/concepts/case_layers_jobs.json`: the emulator capture of the reveal
   (`refs/current/emu/case_owner_card.png`) repainted in `case_D`'s look with the
   toolbox and card taken out.
2. **Extended for the earlier beats**, which look further left and up:
   `swift compose.swift canvas.png 3168 1344 0.5 0.5 0.5 plate_game_cam.png 1358 230 1810 768`
   puts it on a grey canvas at the place the beats need (the reveal frame is the
   box 1358, 230, 1810 x 768 of 3168 x 1344); `case_plate_extend` fills the grey.
   The wrench where the box stands was painted out with
   `swift patch.swift plate_extend.png plate_extend_clean.png 1735 922 195 36 230 0 14`.
   A dark radiator painted against the right wall was painted out the same way
   (2026-11-19: it stood beside the drop's card as a black square), into
   `plate_extend_clean2.png`, which the room's last column of tiles is cut from:
   `patch ... 2750 660 340 125 0 -150 12`, then `2750 780 340 58 0 -130 10`
   and `2880 832 215 24 0 -130 8`.
3. **Tone-corrected.** An unlit SurfaceGui in this scene does not show as stored:
   the world's exposure, the case's grade (`CaseConfig.look.grade`) and Roblox's tone
   curve crush the darks. `ramp.swift` makes a 16-step grey strip; shown on an unlit
   panel in front of the camera and read back with `mean.swift`, it gives the curve
   that `lut.swift` inverts (and pre-saturates against the grade). Every cut goes
   through `./lut in out` before upload. Change the grade or the exposure and redo it.
4. **Cut.** The room in 4 x 2 tiles of 792 x 672 (an upload is shrunk to 1024 across,
   and a SurfaceGui canvas past about 2048 px draws nothing); the bench with
   `swift mask.swift plate_extend_clean.png front.png 760 1197 861 3168 778 3168 1344 822 1344`
   (rows from 760, the polygon is the painted bench top) in four 792 x 584 columns.
5. **The rest.** `cutout.swift` cut the generated chrome swatch face to its rounded
   shape; `slant.swift` makes the card's leaning button shape; `ao.swift` the box's
   contact shadow; `shadow.swift` the card's soft shadow; `glow.swift` a soft ellipse
   (plume, spill, halos); `nebula.swift` the open box's violet inside; `dot.swift` the
   dust and glitter.
6. **The show (2026-11-19).** `fx.swift <kind> out W H` draws the effect textures
   (`rays`, `ring`, `pillar`, `star`, `puff`, `vignette`), white with alpha;
   `chip.swift` splits the generated chrome swatch into the gloss a polished pillow
   adds to any colour under it (`hi` white where it is bright, `lo` black where it
   is dark; an optional preview on a given colour):
   `swift chip.swift swatch_chrome.png chip_hi.png chip_lo.png 140 110 1512 2096 0.29 512 710 preview.png 120 40 220`.
   Ids: `CaseConfig.show.images`, `CaseConfig.look.swatch`.

Uploads go through Studio's `upload_image` from a local http server
(`python3 -m http.server <port> --bind 127.0.0.1` in the folder of cuts).

## The dealership's floor look

The same method (client `DealerRoom.luau`, `GarageConfig.dealer.room`): the empty
showroom captured from the fixed eye (`refs/current/emu/dealer_empty_eye.png`),
repainted in dealership_A's look (`tools/concepts/dealer_layers_jobs.json`,
`dealer_plate_eye`), extended (`dealer_plate_extend`), cut in 4 x 2 wall tiles, and
its floor projected onto the floor plane with
`swift floorbake.swift plate_extend.png out -0.107 -40 52 -40.3 21.4` (writes four
1024 cuts in a Top-face SurfaceGui's own axes). Every cut goes through
`dealerlut.swift` (the showroom's measured curve and its grades' tint).
