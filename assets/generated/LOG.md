# Generated art log

Every Replicate run for the UI (docs/ui-direction.md, Phase 4). Concepts are reference pictures
to build from (the owner, 2026-11-11: "create a detailed concept through a generated image and
then replicate that image exactly into roblox"); they are not shipped in the game.

The first four (HUD drafts) shared one style block and described the game's scene in words; no
reference image was sent. From then on `tools/concepts/replicate_concepts.py` sends references
itself (jobs in `tools/concepts/*_jobs.json`) and appends a row here per run.

| Date | Model | Prediction | Output | What |
|---|---|---|---|---|
| 2026-11-11 | google/nano-banana-2, 21:9 1K | qnzcfxzh95rmy0d1sv0b340rmm | ui/hud/drafts/A_classic_tach.png | Phone drive HUD, layout A: round tach bottom centre, chain plate top centre |
| 2026-11-11 | google/nano-banana-2, 21:9 1K | fqcyazgt2drmy0d1sv0sr3c7qg | ui/hud/drafts/B_speed_over_pedals.png | Layout B: segmented speed arc over the pedals, chain on the left edge |
| 2026-11-11 | google/nano-banana-2, 21:9 1K | rr8dth20knrmy0d1sv0re0rh64 | ui/hud/drafts/C_one_strip.png | Layout C: speed, chain and cash in one top strip, bottom only controls |
| 2026-11-11 | google/nano-banana-2, 21:9 1K | 4wmmz6k9fxrmr0d1sv0rf3kccw | ui/hud/drafts/D_chain_hero.png | Layout D: big gold chain over the car, small speed tab bottom centre |
| 2026-11-12 | google/nano-banana-2, 21:9 | kz3wxh1caxrmy0d1sv6vcrp950 | ui/hud/drafts2/phone_A_tach.png | Phone drive HUD A: round tach bottom centre, chain plate top centre (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png, Screenshot 2026-11-11 at 6.19.20 PM.png, Screenshot 2026-11-11 at 6.20.03 PM.png) |
| 2026-11-12 | google/nano-banana-2, 16:9 | 7xf4nhp1dsrmw0d1sv6trnhtsw | ui/hud/drafts2/pc_C_centre_cluster.png | PC drive HUD C: one cluster bottom centre (speed, gear, chain) (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png, Screenshot 2026-11-11 at 6.19.27 PM.png) |
| 2026-11-12 | google/nano-banana-2, 16:9 | c0ne5fxx7nrmr0d1sv6tstzs1c | ui/hud/drafts2/pc_B_two_corners.png | PC drive HUD B: chain gauge bottom left, speed gauge bottom right (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.20.41 PM.png, Screenshot 2026-11-11 at 6.20.53 PM.png) |
| 2026-11-12 | google/nano-banana-2, 16:9 | d7q0hfp2q1rmy0d1sv6vj4kh30 | ui/hud/drafts2/pc_D_minimal.png | PC drive HUD D: minimal, speed and chain as bare type, no panels (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png, Screenshot 2026-11-11 at 6.19.20 PM.png) |
| 2026-11-12 | google/nano-banana-2, 16:9 | fynsf6wdehrmr0d1sv6t4hejqm | ui/hud/drafts2/pc_A_corner_dial.png | PC drive HUD A: dial bottom right, keycap guide bottom left (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.20 PM.png, Screenshot 2026-11-11 at 6.19.27 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | 0wgqgzcdksrmw0d1sv6vyge4xc | ui/hud/drafts2/phone_C_strip.png | Phone drive HUD C: speed, chain and cash in one top strip, bottom only controls (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png, Screenshot 2026-11-11 at 6.27.04 PM.png, Screenshot 2026-11-11 at 6.20.03 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | 10mawtzhshrmt0d1sv6ttgk1hm | ui/hud/drafts2/foot_B_resource_bar.png | On-foot HUD B: one resource bar across the top, daily case as a chip (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.27.04 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | 2qe055hgrxrmw0d1sv7b6crx5w | ui/hud/drafts2/drift_D_banked.png | Drift moment D: the chain banked, points turning into cash (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | bxvq5zg1b5rmr0d1sv7b69e974 | ui/hud/drafts2/drift_A_stamp.png | Drift moment A: move stamped left of the car, chain plate top centre (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | genj7tmdmsrmw0d1sv6szb9rym | ui/hud/drafts2/phone_B_speed_right.png | Phone drive HUD B: segmented speed arc over the pedals, chain on the left edge (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.20.53 PM.png, Screenshot 2026-11-11 at 6.19.27 PM.png, Screenshot 2026-11-11 at 6.20.03 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | hhmy4eefnnrmy0d1sv6szxc0q4 | ui/hud/drafts2/foot_A_prompt.png | On-foot HUD A: today's top row, a DRIVE prompt over the parked car (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.23.46 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | hxbyvfmdahrmw0d1sv6vwe2cq0 | ui/hud/drafts2/phone_D_chain.png | Phone drive HUD D: big gold chain over the car, small speed tab bottom centre (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.19.04 PM.png, Screenshot 2026-11-11 at 6.20.03 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | pjnqhf1b7xrmw0d1sv7akatj48 | ui/hud/drafts2/drift_C_ticker.png | Drift moment C: move list ticking down the left side under the chain (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.20.41 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | v4htgxfwvdrmy0d1sv6rexj4t4 | ui/hud/drafts2/foot_D_minimal.png | On-foot HUD D: minimal, one menu button and the cash (refs: game_scene.jpg, style_store.jpg, Screenshot 2026-11-11 at 6.23.46 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | wj7jqsha1srmy0d1sv7bg3acxw | ui/hud/drafts2/drift_B_centre.png | Drift moment B: big centred chain with the multiplier ring, move word over it (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.20.53 PM.png) |
| 2026-11-12 | google/nano-banana-2, 21:9 | z1gcwnqpqhrmw0d1sv6vhjw518 | ui/hud/drafts2/foot_C_big_drive.png | On-foot HUD C: one giant orange DRIVE button bottom right (refs: game_scene.jpg, style_car_menu.jpg, Screenshot 2026-11-11 at 6.27.07 PM.png) |
