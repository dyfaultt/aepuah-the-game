# Dylan J movement and combat review

## Play and compare

[Open the installed playtest](/Users/dylanj/Applications/AEPUAH!%20Dylan%20J.app) · [Mac build archive](Dylan%20J/AEPUAH-Dylan-J-macOS.zip) · [Replay gallery with slow motion and frame stepping](previews/dylan/index.html) · [Gameplay references](DYLAN_REFERENCES.md)

Open **AEPUAH! Dylan J** in your user Applications folder. Your regular game and earlier recordings are preserved. The playtest uses a fixed snapshot of the map and wardrobe taken while those systems were still changing. The project folder contains the editable gameplay changes. The app retains the snapshot’s 0.12 version string.

The installed build and a fresh extraction of the ZIP passed strict code signature verification. The installed executable also passed a [startup check](Dylan%20J/Checks/Startup.txt). The project’s Desktop copy has the same game data, but the Desktop file provider adds Finder metadata which fails strict verification there. This is a locally signed game for this Mac.

| Move | Keyboard | Gamepad |
|---|---|---|
| Start practice from Dylan J’s roster card or return to the roof | P | X |
| Aim and steer | Mouse or arrows, WASD | Right stick, left stick |
| Jump, including early pursuit after a hit | Space | A |
| Shoot at the white ring and swing | Hold Q | Hold LB |
| Let go, then catch another point in the air | Release Q, then hold again | Release LB, then hold again |
| Grapple to the opponent in mint brackets | Tap Q | Tap LB |
| Leg Day, including a buffered attack during approach | F | RB |
| Queue a regular melee attack | Left click | RT |

Try **P → run and jump → hold Q → release as the feet swing forward → hold Q on the next ring**. Release earlier to cover ground, later to climb. Keep holding to swing back around the same point. A held input can wait for the first clear grip. If the white ring disappears, aim back toward a visible upper wall, roofline, tree or pole.

To fight, **release → tap Q at a marked rival → press F during the last quarter second of the approach**. A grounded arrival gives an uppercut. Jump during the early launch, then press F when the opponent begins falling to meet them with the shockwave. A successful launch opens one follow-up stomp at 55% damage. A miss or guard gives no bonus. Pressing F immediately after a swing release also works as a standalone aerial stomp. While pursuing an airborne rival, a tap grapple can lead into a normal aerial strike.

## Mechanics and tuning

The environmental web flies from the selected wrist. The reticle and shot share one point. The camera and Dylan’s chest must both see it. A direct valid wall hit takes priority. When the camera misses, [the aim solver](game/web_aim.gd) scores nearby grips by screen position, visibility, height, existing lock and the direction of travel. Moving doors and proxy shapes are excluded. Lower rooflines across the street can be useful after jumping off Grand. Ground immediately below the player is ineligible.

When the strand reaches the point, [the tether](game/web_swing.gd) takes up spare line as Dylan moves closer. It limits outward movement at full extension while gravity and steering continue. Speed through the arc depends on the starting velocity, the drop and the stick. Ground push-off, a dive cushion, a short upward tuck and glancing turns at walls are deliberate assists. A fast backward catch can pay out a short length. Release leaves velocity unchanged. Airborne transfers remain available until landing or interruption. Regular matches still use 1, 2 or 3 ground starts with a 7, 6 or 5 second recharge.

| File | Main settings in the playtest |
|---|---|
| [Web tuning](game/web_tuning.gd) | 26–43 m base reach, snap window 24% of screen height plus directional assistance, 197 m/s tip with 52–159 ms travel |
| [Swing forces](game/web_tuning.gd) | Gravity 23 m/s², supported speed limit 28 m/s, 0.18 s start push, pump 10.5, steering 16, air control 8 m/s² |
| [Clearance](game/web_tuning.gd) | 2.75 m minimum line, up to 4 m initial payout, 1.2 m target clearance and 0.36 m emergency skim setting |
| [Camera](game/dylan_camera.gd) | Speed response from 6 to 26 m/s, wide lens up to 66°, maximum 0.61 m drift, three rays at corners, extra headroom during launch |
| [Combat](game/dylan_combat.gd) | 26 m base grip range, 2 s independent recharge, 37 m/s peak, 1.32 m stop, 0.26 s attack buffer |
| [Leg Day](game/dylan_combat.gd) | Contact at 11/60 s, launch at 14.25 m/s, 1.65 s pursuit window, 55% follow-up damage, 0.11 s stomp preparation, 31 m/s terminal dive, 12 s regular cooldown |
| [Levels](game/powers.gd) | 30 / 36 / 44 base damage and 6.3 / 7.4 / 8.6 m slam radius |

Only a press over a valid opponent needs the 0.16 s tap decision. An ordinary web starts on press. The grapple revalidates its original target and accelerates Dylan toward their near side. It brakes relative to a runner and uses the ordinary collision sweep. Loss of sight, death or a blocked approach cancels the move and discards queued combat. The uppercut requires input. A short surface check tolerates tiny gaps on arrival, while an actual jump or airborne approach keeps the stomp.

[Procedural posing](game/dylan_pose.gd) chooses a shoulder for each cast. The wrist reaches along the strand using the arm joints. Under load the shoulder extends, the second arm can brace, and the torso and hips turn under the line. Knee lead, heel height and bracing use the measured velocity, acceleration, input, tension and floor gap. A rising release carries a tuck into a rapid recast. A descending one opens toward landing. The combat poses use the actual impact and recovery timers. Existing fabric motion reads the moving limbs. There is no separate hair simulation.

The [braided strand](game/web_strands.gd) uses a tapering core and filaments, hand tracking, a traveling tip, sag, a contact flash and a short release tail. The [sound generator](tools/dylan_sound.py) creates ten original clips for cast, catch, tension, release, wind, uppercut, launch, stomp preparation, impact and landing.

## Round 1 · baseline and assignment

The starting build is [0.12](versions/0.12/README.md). The [original six-second take](previews/traversal/Web-swing.mp4) shows a launch past the quad palm. The camera pulls out abruptly at 2.0 s, Dylan hangs nearly upright around 2.7 s and returns to an ordinary jump at 4.0 s. His charge is unavailable after release. The solver reels the line in by 13–23 m/s, adds speed directly toward the mark and caps speed each frame from the shortening radius. The old grounded Leg Day launches Dylan into his own stomp.

| Responsibility | Owner | Work delivered |
|---|---|---|
| Swing physics and targeting | Motion | Built the tether, transfers, clearance and banking. Exposed tension, slack, acceleration and clearance for animation. Tested catches, launches and physics rates. |
| Rig and animation | Rig | Created the grip, brace, release, flight, landing and combat poses. Compared wrists, shoulders and leg motion on consecutive frames. |
| Reference analysis | Lead with Rig and Motion | Inspected public footage and compared the order of movement, camera framing and poses with local takes. Recorded observed timing separately from game tuning. |
| Combat and abilities | Duel | Built rival selection, pursuit, braking, buffered attacks, knock-up, stomp and follow-up rules. Tested moving, obscured and interrupted targets. |
| Camera, sound, effects and controls | Lead | Integrated press and release, reticles, camera, sound, effects, practice and the full roof-to-street combo. |
| QA | Specialists and independent lead review | Reproduced failures, retested the fixes, reviewed rendered takes and ran the game’s packaged data and native executable. |

These six responsibilities were shared by three specialist agents and the lead. The eight rounds below include the audit, integration, visual review and several returns to the same mechanics.

### Implementation log

The first integration pass gives Dylan a free transfer after releasing a caught web in the air. It ends on landing or interruption. Ground launches retain the normal stock, upgrade and recharge rules. Physics and rig use the same movement data. Combat uses a separate target and cooldown so a swing can lead straight into a grapple.

## Round 2 · integrated controls, animation and physics

[Reference study and timestamps](DYLAN_REFERENCES.md). The first side capture showed parallel shins and little hip variation through the downstroke. Rig revised the knee lead, planted the feet ahead of the hips on ascent and began bracing the second hand under heavy load. The release now starts from the last supported pose. Reverse holds and the precise uppercut contact remain under review.

Motion replaced the automatic reel with passive take-up and a one-way limit. The first chain covered 286 m but ran out of street after nine shots. A revised route crossed ten distinct anchors in 225.56 m, with a 1.44 m minimum and 28 m/s peak. The fast low arcs need more height variation. Check the later-release line and a corner next.

Duel added rival selection, a 26 m tap grapple with a separate two-second recharge, a 0.26 s approach buffer and input-driven ground and air Leg Day. A held attack expired before arrival. An early pursuit stomp missed at some simulation rates because the shockwave had already passed under its victim. Refresh the held input and let the launch victim meet the wave during its existing 0.38 s lifetime.

Lead split tap and hold only when targeting a rival. The first shoulder capture obscured the uppercut. Added lateral framing, three clearance rays and damping as the camera clears a wall. Added speed-based lens and follow-through, load-based strand sag and thickness, slimmer trails and ten original sounds from tools/dylan_sound.py. Resolved a shared shader name collision observed during Metal recording. Changes to the map in progress temporarily blocked the quad. Recheck against the combined world.

First checks passed for 38 swing, 306 combo, 1,020 upgrade, 1,069 combat and 94 pooled effects assertions. Updated the airborne combo and slam upgrade cases to start from a real jump. New duel input tests passed for both simulated keyboard and gamepad. Release build checks must also reject script errors even if assertions pass.

## Round 3 · continuous play

The director's first uncut run in tools/dylan_route.gd started on Chapman Grand. The web caught across the avenue from 13.92 m, dipped to 2.00 m and reached 28 m/s. On the rise the player released at +9.02 m/s, tapped a rival while 3.84 m above the street, buffered Leg Day and arrived 1.38 m away. The rival peaked at 4.53 m. Jump pursuit into a timed stomp dealt 46.5 total at level one. All eleven checks passed both during a headless run and while writing Metal frames. Review the live camera for overlap, ground visibility and audio balance.

## Round 4 · high speed, hands and combat

The [continuous combo](previews/dylan/Rooftop-combo.mp4) showed the melee floor graphic crossing both fighters and twin speed trails that read like spare strands. Suppressed the ground guide during aerial pursuit and shortened the streaks. A moving target now contributes its lateral speed while the grapple brakes. Armour, dodges, cover, interruption and cancellation still apply. The launch victim can connect with the active stomp wave on descent. The approach keeps a held melee press fresh. Single taps still expire.

Rig revised loaded shoulders and planted heels. On fast exchanges the next cast started only eight physics ticks after release, well before the knee tuck had crested. The [arm comparison](previews/dylan/regrip.jpg) and [knee comparison](previews/dylan/knee.jpg) show the earlier take above the revision. The hand aims immediately while the old leg lead carries over. The largest single-tick thigh turn dropped from 0.446 to 0.232 radians in the measured sequence. A seven-second hold checked the transition through a reversal. Rig checks passed 1,579 assertions.

## Round 5 · play for as long as you like

The [roster](previews/dylan/roster.jpg) now offers [Swing Practice](previews/dylan/roof.jpg). Lead added the roof reset, free starts, speed readout, chain count and passive street partner. Duel repeated the combo on seven extra layouts. Two accelerated 20-minute simulations covered 120 launches, 60 partner knockouts, both input paths and one uninterrupted hold. That hold exposed an invalid normal after about 16 minutes. Motion handled near-zero heading explicitly. Reruns passed 650 hold, 1,125 reset and 85 extra layout checks, with two fighters and 43 effect props throughout the long runs. Reset now clears the web solver as well as the visual line. The practice smoke test passed 70 checks on six layouts after this change.

## Round 6 · late catches, trees and regression

Motion measured a hard brake when catching behind the body. Limited line payout now spreads this over several ticks. A last-second catch can turn descent along the road before contact. Four rapid backward regrabs cleared the ground at all tested simulation rates. 184 swing rate checks cover 30, 60, 120 and a changing timestep. The 305 m [ten-swing route](previews/dylan/Chapman-Grand.mp4) had ten different grips, 1.47 m minimum height and no blocked hand-to-anchor rays. A tree still obscured the camera at 8.9 s. Lead added a narrow opening through the leaves between camera and player and verified the same frame. The door on the facade test became movable during map development. A precise shot now targets the fixed lintel above it. Recheck the integrated build against a consistent map snapshot.

## Round 7 · rehearsal and camera

Starting the camera straight out from the roof found a good grip in only 20 of 48 casual first jumps. Motion reproduced this with 12 layouts, keyboard and controller events, four input delays and small pitch changes. Lead added a one-time search from the settled standing position. The player can override it immediately. All 48 then had a clear across-street catch within nine ticks at 60 Hz. The full-length take also showed the opponent’s health bar slipping off the top of the image. The revised uppercut frames both characters by raising and backing up the camera during pursuit. It leaves the player’s chosen yaw and pitch intact.

## Round 8 · release checks and alternate layouts

The full [regression summary](Dylan%20J/Checks/Game.txt) covers 261,915 assertions across 35 counted suites, input checks on all four fighters and four full matches. This ran on a fixed map and art snapshot. An earlier run caught a missing jersey on a shadow copy. Fabric now handles the separate mesh rig. Another run exhausted the engine’s physics identifiers when the combo test built dozens of whole neighborhoods inside one frame. The test now lets the engine release each batch. The clean rerun includes 306 attack sequence checks. Duel updated the surface probes for the new interiors and verified 444 attachment points across 148 houses and garages.

An expanded trial of 160 first launches on 40 more map layouts found three slow catches over low roofs. The final practice change checks a shallower viewing angle if the first pass only sees low grips. The [two problem streets](Dylan%20J/Checks/Opening.txt) now find an across-street point in 6–9 ticks. The 12-layout and 40-layout reruns both reached every point within 0.15 seconds. No extra camera steering runs during a swing. The full regression preceded this last practice-only refinement.

### Evidence and repeatable runs

The final signed app passed [48 initial attempts](Dylan%20J/Checks/practice_launch.log) and [160 additional attempts](Dylan%20J/Checks/extended.log), 70 practice checks, 72 combat practice checks, 11 rooftop combo checks and 17 ten-swing checks. Each of the [four simulated matches](Dylan%20J/Checks/Matches.txt) finished with one survivor. The captured 305.10 m run crossed ten distinct grips and peaked at 28 m/s. The recorded combo dropped from 13.92 m to 2.00 m, released upward at 9.02 m/s and started the uppercut 1.38 m from the rival. The target peaked at 4.53 m.

* [Playtest source archive](Dylan%20J/Playtest-source.zip) contains the Godot project and tools matching the playtest. Open game/project.godot in Godot 4.5.1. Use the archive to replay this exact campus revision. Assets import on first open.
* [Ten transfers](Dylan%20J/Checks/finish.log), [rapid regrabs](Dylan%20J/Checks/rapid.log), [one-line corner](Dylan%20J/Checks/corner.log), [rate comparisons](Dylan%20J/Checks/pendulum_rates.log), [duel timing](Dylan%20J/Checks/duel_rates.log), [continuous combo](Dylan%20J/Checks/dylan_route.log), [uninterrupted hold](Dylan%20J/Checks/hold.log), [repeated starts](Dylan%20J/Checks/long.log) and [match results](Dylan%20J/Checks/Matches.txt).
* [Before](previews/dylan/pose-before.jpg) and [intermediate](previews/dylan/pose-study.jpg) pose sheets, then [final side view](previews/dylan/Side-view.mp4). The gallery’s quad comparison uses the earlier unedited 0.12 capture and the new quad run. The recordings use in-game physics and scripted inputs. The side view deliberately follows the body for inspection.

From the game project’s parent directory, run these without the app open. The trace prints position, velocity and line load. All diagnostics are off during normal play.

```sh
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
"$engine" --headless --path game --fixed-fps 60 --script ../tools/pendulum_chain.gd -- --finish --trace
"$engine" --headless --path game --fixed-fps 60 --script ../tools/dylan_route.gd -- --trace
"$engine" --headless --path game --fixed-fps 60 --script ../tools/practice_launch.gd -- --extended
"$engine" --headless --path game --fixed-fps 60 --script ../tools/duel_practice.gd -- --hold
take="$(mktemp -d)"
"$engine" --path game --resolution 1280x720 --fixed-fps 30 --write-movie "$take/round.png" --script ../tools/dylan_route.gd -- --capture
swift tools/encode-reel.swift "$take" "$take/combo.mp4" --trim-scene
```

### Open review items

1. Play the roof route by hand on mouse and controller. The tests inject real input events and measure the result. They do not measure a person’s sense of comfort, aiming difficulty, device latency or sustained rendering performance. The 20-minute checks use simulated time. This version has solo opponents and no networked multiplayer to check.
2. Try more abrupt changes of direction in dense alleys. The rope is a single span. Initial visibility and the recorded ten-grip line were checked. A held web does not wrap around arbitrary corners. Large foreground objects and very shallow side pulls deserve another visual pass.
3. Balance pursuit in live fights. The successful combo dealt 46.5 damage across the tested physics rates. A very early stomp can still pass underneath a high opponent. Impact around 0.8 seconds after the punch worked well in the recorded sequence. The rate probes showed small differences in peak height and held melee timing. Repeat the same routes as map and costume changes land.
