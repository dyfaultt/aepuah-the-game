# AEPUAH! 0.13.0 characters

[Four-character comparison](previews/wardrobe/index.html) · [Motion reel](previews/wardrobe/Movement.mp4) · [Review history and remaining issues](previews/wardrobe/PROGRESS.md)

The installed app completed four automated matches with one survivor each. Simulated durations were 301.48, 301.88, 298.65 and 294.93 seconds, averaging 299.24 seconds. The player won the second match. These are completion checks, too few to judge game balance.

The release passed 264,660 checks in 35 groups and the separate controls test. That includes 9,198 avatar checks, 68,060 fabric and pose checks, 82,056 motion checks, 20,832 stride checks and 336 swing-practice launch checks. The fixed-step source matches had the same outcomes as the installed app. The new banked turn checks examine 840 same-side arm and thigh pairs and check that the opposite hand leads during knee lift. The 3 mm straight-line support point limit remains in place.

## Crowded campus

All runs used Godot 4.5.1, Metal on Apple M2 Pro, a 1600 × 900 window, 0.971 render scale, 24 fighters, HUD and effects, and the same scripted ability counts. Each run warmed up for 120 frames before measuring 360. The table averages the individual runs, including their frame-time percentiles. Both the 90 FPS cap and vertical sync were disabled for measurement.

| Configuration | Runs | Mean FPS | Mean frame | 95th percentile | 99th percentile | Simulation |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original 0.12 | 4 | 106.35 | 9.40 ms | 9.90 ms | 10.32 ms | 2.32 ms |
| 0.12 campus and gameplay with updated character systems | 4 | 103.75 | 9.64 ms | 10.18 ms | 10.54 ms | 2.68 ms |
| Full 0.13 project with the newer campus | 2 | 100.85 | 9.92 ms | 10.47 ms | 10.95 ms | 2.74 ms |

The first two rows isolate the character changes, including the shared crowd updates made before the scope narrowed. The alternating run order was original, updated, updated, original, then the reverse. The original ran at 106.5, 106.3, 106.2 and 106.4 FPS. The updated characters ran at 104.0, 103.3, 103.6 and 104.1 FPS. That added about 0.24 ms per frame, a 2.4% drop in uncapped throughput. An earlier pair of runs during other testing varied widely, from 81.3 to 105.3 FPS, so the matched series was repeated after the other tests finished.

The full game ran at 100.2 and 101.5 FPS. The newer campus and other gameplay changes make it a separate measurement. Actual performance depends on the scene, device and other work running on the computer.

## Mesh density

These are full-resolution triangle counts in the four source GLBs, including their attached accessories. Level of detail, camera culling, outlines and shadow passes affect what the game draws.

| Character | 0.12 triangles | 0.13 triangles | 0.13 vertices |
| --- | ---: | ---: | ---: |
| Dylan J | 128,816 | 142,556 | 73,557 |
| Iggy | 175,202 | 194,048 | 101,960 |
| Braeden | 176,166 | 186,616 | 98,345 |
| Dylan M | 167,478 | 197,036 | 103,563 |

The four exports contained valid indices and matching vertex counts for every attribute. All floating-point attributes were finite. None of the models embeds a photo. A clean Godot import reproduced all four scene files byte for byte. A lower-powered GPU would be the most useful next performance check, particularly when all four players share the frame.

## Build verification

The installed app and a clean ZIP extraction passed strict signature verification. The local Desktop copy passes normal verification. Its file provider reapplies Finder metadata that the strict check rejects. The app launched with graphics and headlessly. The archive contains the game without the personal reference photos.

[Mac ZIP](../AEPUAH-v0.13.0-macOS.zip) · SHA-256 361d9b3e793284a459ef35ed9f67bfcb2819965527d93b5b02de26be6a22db99

# AEPUAH! 0.12.0 combat and traversal

[Review clips and pickup examples](previews/traversal/index.html). The 60 Hz simulation uses staged opponents and inputs. The 30 fps rooftop clip slows down the pull-up for inspection. The pet markers read the current pose and reach. During windup, the target can still move, guard or dodge.

The signed app installed in Applications completed four full matches in 297.22, 297.60, 302.98 and 299.78 seconds. Each ended with one survivor, averaging **299.40 seconds** per match. The player lost all four automated matches. These runs check completion and pacing. They are too few to measure character balance.

All 193,777 assertions passed across the release suites, plus the four-character controls test. Coverage includes 65 melee and pet preview checks, 52 traversal checks, 2,788 surface checks on four layouts, 73,854 location checks on 12 layouts and 1,616 healing checks. The sprint test uses the original 3 mm limit on movement of a planted sole. All 20,832 stride checks passed with the forefoot correction on the updated rigs.

| M2 Pro · Metal · 1280 × 720 · 24 fighters | Mean FPS | Mean frame | 95th percentile | 99th percentile | Mean simulation |
| --- | ---: | ---: | ---: | ---: | ---: |
| Normal | 126.8 | 7.89 ms | 9.15 ms | 10.44 ms | 1.68 ms |
| Crowded quad | 127.4 | 7.85 ms | 8.52 ms | 9.84 ms | 2.17 ms |

These are single uncapped Godot runs of tools/benchmark.gd with full HUD, effects and scripted casts. Normal gameplay is capped at 90 FPS. The slight difference in average FPS is within expected run-to-run variation. Walkable surfaces use the visible roof slopes, shared car hulls, continuous stair ramps and grouped bushes. Fine trim, leaves and skyline scenery beyond the arena stay decorative.

# AEPUAH! 0.11.0 movement and healing

[Review the footage and compare strides](previews/weight/index.html). The movement clip switches from a side camera to the regular chase camera. Both it and the combat clip use scripted inputs on a 60 Hz simulation, recorded at 30 FPS.

The installed app passed strict signature verification and finished all four test rounds with one survivor each. They lasted 298.37, 296.73, 300.25 and 301.00 seconds, averaging **299.09 seconds**. The last ended in a player victory. The build includes the four character meshes updated during release testing.

All 20,832 stride checks passed across eight rigs at 30, 60 and 120 Hz. The straight-line test covers walking, intermediate movement, jogging and sprinting. It checks shoe clearance, hip movement and cadence, with an upper bound of 3 mm of movement per sample at the supporting point of the sole. It does not measure skidding on abrupt changes of direction. For Dylan J at 60 Hz, the maximum measured displacement during a steady sprint was 0.54 mm per sample. The updated models also passed 9,155 avatar checks, 82,056 motion checks, 1,157 combat checks and 301 checks of combos and powers.

Health feedback passed 156 checks. The inventory and timers passed 676 healing checks, and the external shroom effect passed 91 checks. Updated placement passed 45,072 checks on 12 maps and 135,066 more on 36 maps using another seed. The item, pet, flight, summons, upgrade, effects, guard, ultimate, standings and control tests also passed.

| 24 fighters · M2 Pro · Metal · 1280 × 720 | Mean FPS | Mean frame | 95th percentile | 99th percentile | Mean draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| Standard, first run | 104.2 | 9.60 ms | 15.92 ms | 47.55 ms | 1,267 |
| Standard, repeat | 130.8 | 7.64 ms | 9.46 ms | 10.21 ms | 1,282 |
| Crowded quad, first run | 126.9 | 7.88 ms | 9.44 ms | 10.65 ms | 1,400 |
| Crowded quad, repeat | 125.8 | 7.95 ms | 10.00 ms | 10.92 ms | 1,395 |

These tests use the final four character assets. Each Godot 4.5.1 run sampled 360 frames after 120 warmup frames and included the HUD and 31 casts. The first standard run had visible frame-time spikes. These did not recur at the same magnitude on the repeat. Normal play keeps a 90 FPS limit and display synchronization.

# AEPUAH! 0.10.1 performance and pacing

The exported and installed games finished the same four simulations in **298.82, 304.65, 298.82 and 309.72 seconds**. The mean was **303.0 seconds** before rounding individual times. Each match ended with one survivor. Both copies passed signature verification and have identical game packs.

| M2 Pro · Metal · 1280 × 720 | Average FPS | Mean frame | 95th percentile | 99th percentile | Mean draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| 24 fighters, normal stress scene | 120.0 | 8.33 ms | 8.86 ms | 9.23 ms | 1,308 |
| 24 fighters packed on the quad | 120.0 | 8.33 ms | 8.95 ms | 9.21 ms | 1,455 |

Godot 4.5.1 ran the same 360-frame samples after 120 warmup frames with the engine cap and VSync disabled. Each run included the HUD and 31 casts. The simulation and HUD took 1.44 and 1.74 ms per frame on average. The regular game retains its 90 FPS cap. Both averages dropped from 0.9 with more geometry and draw calls. These two stress tests cover this Mac and resolution only.

The release passed 30,417 layout checks on 12 maps and 91,388 on another 36. The motion suite passed 82,056 checks at 30, 60 and 120 Hz, including prop attachment, interrupted transitions and reuse after a retry. The input suite passed 301 checks covering keyboard, mouse and controller events, cooldowns and all twelve powers. The default game camera captured both idles and both broke on an attack. The avatar, combat, effects, loot, control, upgrade, guard, flight, summon, standings and ultimate suites also passed. The HUD, map display and app icon sources match 0.9 byte for byte.

[Compare scenes or watch the transitions](previews/motion/index.html)

# AEPUAH! 0.9 performance and pacing

The four simulated rounds lasted **298.82, 304.65, 298.82 and 309.72 seconds**, an average of **303.0 seconds**. Each reached the final phase with one survivor. The signed, installed app reproduced all four results. The match clock excludes the lift and countdown.

The release passed 30,417 layout checks across 12 maps and 91,388 more on 36 maps from a second seed. All 8,987 character checks, 1,157 combat checks and 94 effect pool checks passed, along with the control, item, companion, flight, upgrade, summon, guard, ultimate and standings tests. The installed game pack matched the exported pack. The HUD and neighborhood map sources match version 0.8 byte for byte.

| M2 Pro · Metal · 1280 × 720 | Average FPS | Mean frame | 95th percentile | 99th percentile | Mean draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| 24 fighters, normal stress scene | 140.9 | 7.10 ms | 8.73 ms | 9.98 ms | 1,162 |
| 24 fighters packed on the quad | 135.3 | 7.39 ms | 9.38 ms | 10.77 ms | 1,317 |

These uncapped Godot 4.5.1 runs sample 360 frames after 120 warmup frames. Both include the HUD and 31 ability casts. The two scenes take 1.23 and 1.46 ms on average for simulation and HUD preparation. Regular play retains display synchronization and a 90 FPS cap. The packed run drew more geometry and averaged fewer frames per second than 0.8. The changed camera and visible scenery also affect this comparison.

The 24 fighters retain their pooled rigs. Decorative students share four cached mesh sections with shader movement. The web strands and their short flash share one surface. The close camera uses the same pose data as gameplay. [View the captures](previews/art-direction/index.html).

## 0.8 performance and pacing

The four full simulations lasted **304.68, 301.13, 304.75 and 298.00 seconds**. The mean was 302.14 seconds. All ended with one survivor in the final phase. The signed Applications copy reproduced those four seeded matches. These are full bot-controlled rounds. The lift, countdown, and any pre-lift timing challenge are outside the match clock. A human can be knocked out earlier.

On 12 generated maps, the closest starting pair ranged from 49.3 to 55.7 meters apart. The layout test ran 30,417 checks including reachable landmarks, clear physics footprints, new streets on retry, fighter-pool reuse, and pickup separation. Chests and medical pads were at least 11 meters apart, including both Cambridge party chests. Loose items left after eliminations have their own six-meter spacing check.

An additional 36 neighborhoods passed 91,388 layout checks with a second seed. Across the combined 48 neighborhoods, no two fighters started closer than 48.3 meters. To repeat the extended pass, run the locations script with `--quit-after 240 -- 36 71294`.

The release also passed the keyboard and controller scenarios, 1,157 combat checks, 8,987 avatar checks and the loot, pets, summons, flight, effects, powers, guard and input suites. A separate 39-check test exercised the scoreboard and resets through the live hit, healing, chest and elimination code. The install was verified with a strict local signature check and a byte comparison of the game packs.

| M2 Pro · Metal · 1280 × 720 | Average FPS | Average frame | 95th percentile | 99th percentile | Mean draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| 24 fighters, normal stress scene | 132.5 | 7.55 ms | 10.53 ms | 11.37 ms | 866 |
| 24 fighters packed on the quad | 148.7 | 6.72 ms | 9.29 ms | 10.18 ms | 959 |

Godot 4.5.1 used 2× MSAA, a 4096-pixel directional shadow atlas and the new scenery. Each test samples 360 frames after 120 warmup frames and repeatedly casts all three power slots. Each scene has a different view and workload. These short uncapped runs establish headroom on this Mac. Normal play uses a 90 FPS limit and display synchronization.

## 0.5 performance check

Godot 4.5.1 ran the editable project on an Apple M2 Pro with Metal at 1280 × 720. Both versions rendered the same scripted sequence for the first eight fighters. The other 16 in 0.5 used their combat AI. The packed run moved those 16 onto the quad before the first tick. All three runs included all four ultimates, the HUD, and repeated casts of both other powers on every hero.

| Build and scene | Fighters | Average FPS | Average frame | 95th percentile | 99th percentile | Mean draw calls |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 0.4 combat | 8 | 120.3 | 8.31 ms | 9.70 ms | 10.18 ms | 1,768 |
| 0.5 combat | 24 | 141.1 | 7.09 ms | 12.30 ms | 13.75 ms | 813 |
| 0.5 packed quad | 24 | 138.5 | 7.22 ms | 11.20 ms | 12.33 ms | 933 |

The 0.5 combat test averaged 54% fewer draw calls. Its slowest frames took longer, with a 2.60 ms increase at the 95th percentile. In the packed scene the simulation, ability updates and HUD preparation averaged 1.20 ms of CPU time per step. Frame times include rendering.

Each sample measures 360 wall-clock intervals following 120 warmup frames. The script advances one 1/60 second simulation step per rendered frame and disables audio, the frame cap and vertical sync. These are individual short stress runs. The installed game uses display synchronization and a 90 FPS cap. At large display sizes the 3D layer scales independently of the HUD. On this Mac Godot also reported its Metal sampler LOD bias warning in both builds.

## Reproduce from the project folder

```sh
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
"$engine" --path game --audio-driver Dummy --disable-vsync --resolution 1280x720 --script ../tools/benchmark.gd
"$engine" --path game --audio-driver Dummy --disable-vsync --resolution 1280x720 --script ../tools/benchmark.gd -- --packed
```

## Release checks

The build script tested 12 generated neighborhoods, keyboard and mouse actions for all four heroes, 179 combat checks, 8,987 pose and avatar checks, and 78 effect pool checks. All four automated matches reached the final phase and ended with a single winner. The layout suite checked 5,950 conditions, including reachability of landmarks, clear spawn positions, party loot, changed roads and reuse of the same fighter bodies, models and colliders.

## 0.6 loot release

The packed-quad benchmark on the same Apple M2 Pro at 1280 × 720 averaged 133.6 FPS with loot, companions and item powers enabled. The mean frame was 7.48 ms, the 95th percentile was 9.73 ms and the 99th percentile was 10.98 ms. The mean simulation step took 1.46 ms. The run averaged 1,026 draw calls. This is a single uncapped run with scripted inputs.

The release build passed 6,680 layout checks across 12 neighborhoods, including healing-pad placement. All four control sequences passed. The combat, avatar and effect suites passed 179, 8,987 and 78 checks respectively. The new tests passed 73 inventory and effect checks, 41 pet checks, 19 headless flight checks and 62 summons checks. The Metal flight run passed all 22 checks with music enabled. All four autonomous matches ended with one surviving roster member in the final phase.

## 0.7 combat and upgrades

The 24-fighter packed-quad benchmark averaged **138.5 FPS** at 1280 × 720 on the Apple M2 Pro with the new shaders. The mean frame took 7.22 ms, the 95th percentile took 10.90 ms and the 99th percentile took 11.55 ms. The simulation step averaged 1.45 ms and the renderer averaged 933 draw calls. This is a single uncapped, scripted run with a 120-frame warmup and 360 measured frames.

The release checks covered 12 layouts, controls for all four heroes and four full automated matches. Each match ended with one survivor in the final phase. Additional tests covered the live upgrade picker, 12 abilities across three levels, held mouse input, dodge timing, stamina and guard breaks, aerial hit zones, effect fades and the one-second portrait. Native Metal captures passed 35 cape checks and 29 ultimate checks.
