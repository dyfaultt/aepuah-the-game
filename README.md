# AEPUAH! The Game

**Heroic cast · Godot 4.5.1 · Solo campus brawler and LAN for 1–4 players**

**[Join a friend on Mac or Windows](docs/JOIN.md)** · [Host a game](#lan-play) · [Solo 0.16.1 for macOS](https://github.com/dyfaultt/aepuah-the-game/releases/download/v0.16.1/AEPUAH-v0.16.1-macOS.zip) · [Game design document](GAME_DESIGN.md) · [Character reference](docs/CHARACTERS.md) · [Match rules](docs/MATCH_RULES.md) · [Agent instructions](AGENTS.md)

![From left to right, Dylan J, Iggy, Braeden and Dylan M in the Heroic game models](previews/portraits/Heroic-lineup.jpg)

**LAN play** lets two to four friends fight across all 384 × 384 meters of Orange. Each player controls a different brother. Only the chosen fighters spawn. The last one standing wins. Open a room alone to practice with any fighter.

**Play Solo** pits you against 23 rivals in a condensed version of Orange and the Chapman campus. Take the chapter upgrade in front of you, follow an opponent into a fight or head straight for the first check-in. The same route that gets you to a chest can leave you exposed when the safe circle moves.

**Every playable character has four basic attacks in order, two abilities and one ultimate.** A single attack button drives the four moves. Abilities can change with the situation. Dylan J can tap Q to grapple a rival or hold Q to swing from scenery. Both actions use his first ability slot.

## Playtest Dylan M · The Vibe Coder

[Run this checkout](#run-the-source) or open **AEPUAH! The Vibe Coder.app** from a [Mac export](#mac-export-and-release) of this revision. The separate export starts with Dylan M selected. The v0.16.1 download above has his earlier kit.

Press **4** on the roster, then **C** for Combo Lab. Each attempt starts with a full ultimate meter and one Protein Powder pickup. **P** resets the attempt. For a normal match, press **Enter** on the roster instead.

1. Open the laptop with **X**, type a command and press **Enter**. You stand still and can take as long as you need. Damage interrupts typing, and **Esc** cancels. Use `shield` to block one hit within 12 s, `seek` to fetch a visible pickup within 90 m or `attack` to send Codex after a visible rival within 65 m for up to six hits (42 base damage). Press **E** to claim delivered loot.
2. Reset with **P** to free Codex. Press **F** for [Quick Hacks](docs/CHARACTERS.md#quick-hacks). You can move while choosing a hack on the nearest visible rival within 38 m. Pick **1** to steal health, **2** for six seconds of damage or **3** for a single heavy hit. Choose within 4 s or cancel with **Esc**. Each choice starts an 18 s cooldown. In the lab, press **K** to compare hack levels.
3. Reset with **P** and press **R** for [Codex Overdrive](docs/CHARACTERS.md#codex-overdrive). It requires a full ultimate meter and a free Codex. The armor assembles for 1.5 s, then you get **12 s of flight**. Basics hit 35% harder. Ultimate levels 1 / 2 / 3 grant 30 / 36 / 42 temporary HP. The suit powers down over 0.45 s. It uses the ultimate meter with no separate cooldown.
   - Aim with the mouse and hold **W** to fly where you look. **S** reverses, **A / D** strafe and **Shift** boosts. **Space** climbs and **Ctrl** descends. Release movement to hover.
   - Close to within **4.5 m** of a visible rival. Press **E** to grab, fly to a drop point and press **E** again to release. The same rival gets 1.5 s of protection against another grab. Release them before using **Q**.
   - Press **R** again for three homing ChatGPT missiles at the nearest visible rival within 38 m. You get three volleys, 1.6 s apart. **F** still opens Quick Hacks. The laptop stays closed until shutdown.
4. Hold attack, then press **Q** while moving. A queued blink keeps the direction you held when you pressed **Q**. Try **W** to close a gap or **S + D** to escape diagonally. With no movement input you blink backward. At level 1, the blink covers up to 14 m and deals damage within 4 m of both ends.

## Find your starting point

| I want to… | Start here |
| --- | --- |
| Play with friends or practice alone | [Download and join](docs/JOIN.md), [host a game](#lan-play) or [read the rules](docs/MATCH_RULES.md#lan-play) |
| Play solo | [Launch](#launch), [first match](#first-match), [controls](#controls) and [practice modes](#modes-and-shortcuts) |
| Learn a character or check a damage value | [Roster and moves](#roster-and-moves) and [all attacks, abilities and upgrades](docs/CHARACTERS.md) |
| Decide whether a proposed mechanic fits | [Design rules and worked examples](GAME_DESIGN.md) |
| Understand chests, bots, check-ins and standings | [Match rules](docs/MATCH_RULES.md) |
| Work on the code | [First session for contributors](#first-session-for-contributors), [runtime map](#runtime-map), [common changes](#common-changes) and [tests](#testing) |
| Diagnose a problem | [Troubleshooting](#troubleshooting) and [tests by change](#choose-tests-by-the-change) |
| Change the models | [Heroic art pipeline](#heroic-art-pipeline) |
| Change the streets or interiors | [World authoring](#world-authoring) |
| Package a build | [LAN builds](#lan-builds), [Windows builds](#windows-builds) or [Mac export and release](#mac-export-and-release) |
| Understand an older decision | [Project history](#project-history) |

## Launch

### LAN play

**Check for LAN 7 / FULL CITY in the top right on every computer.** To play across Orange with Dylan M’s Quick Hacks and Codex Overdrive, [run the same source revision](#run-the-source) or use [matching LAN or Vibe Coder builds](#lan-builds) on Mac and Windows. This playtest uses protocol 7. Older rooms won’t appear in the list.

1. Connect to the same trusted Wi-Fi or wired network and allow local network access if prompted. The LAN packages open **Play With Friends**. From the source or Vibe Coder roster, press **L** or choose **LAN 1–4**.
2. One player chooses **Host Game** (**H**) and shares the **ORANGE** room name and **Manual join address** from the bottom left of the lobby. Wait for all your friends to join before you ready up.
3. Guests choose **Join** (**Enter**) under **Nearby Games**. Use the arrows to switch rooms. If yours is missing, [join by address](docs/JOIN.md#join-by-address). If you see **Search unavailable**, [check network access](docs/JOIN.md#check-network-access).
4. Click a portrait or press **1–4** to pick a different fighter on each computer. Press **Space** to lock your choice. Once everyone in the room is ready and loaded, the three-second countdown begins. Empty slots stay empty.

**Practicing alone?** Press **H**, choose a fighter and press **Space**. You can explore and try moves without opponents, a closing ring or a time limit. Press **Esc**, then **C** to reopen the room for friends. To try Dylan M’s flight and grabs alone, use [Combo Lab](#playtest-dylan-m--the-vibe-coder) for a full meter and a training partner.

![LAN 4 lobby with Iggy ready and the host about to start as Dylan M](docs/lan-lobby.png)

**If someone picks Dylan J**, he rides up inside the outhouse. Everyone else can fight at **GO** while he plays **The Big Push**. Hold **Space**, **Enter**, left click or controller **A**, then release in the green three times. The third success or the automatic flush after 12 seconds starts his 1.28-second exit. He stays protected until he steps out. There’s no skip in LAN. If nobody picks Dylan J, the match starts without the outhouse.

Use **WASD** to move, the mouse to aim, left click to attack, right click to guard, **Space** to jump, **Shift** to sprint and **Ctrl** to dodge. **Q / F** use your abilities and **R** activates your ultimate at full charge. Everyone starts with level 1 powers. Dylan M’s Quick Hacks reach level 2 after 50 s and level 3 after 100 s. A rematch resets Quick Hacks to level 1. There are no chapter cards or check-ins. **Esc** opens your own menu while combat continues.

**Find the fight.** Hold **Tab** or controller **View** to see all 15 landmarks, the ring and each player. The roster shows a direction and distance to each rival. Run toward the fountain for an early fight or head out for supplies. Green crosses restore up to 15 HP and gold bolts add up to 20 ultimate charge. Walk over a marker to claim it. It returns after 35 seconds. The whole city is safe for 40 seconds. The ring closes to the south path at 4:30.

**Tune your laptop.** Open **Esc** and click **Graphics** or press **F4** to cycle Auto, Performance and Quality. Auto adjusts 3D resolution and shadow distance during sustained slowdowns. Performance keeps the lowest budget, and Quality uses the solo settings. **Stats** or **F3** shows FPS, guest round-trip time and 3D scale. The map and HUD stay sharp. Run one copy per laptop, let the first launch finish compiling shaders and press **F11** to switch to a window if needed.

After elimination, press **Space** to switch between survivors. Keep the host app open even when the host is out. At results, choose **Play Again** (**Enter**). A unanimous vote restarts with the same fighters. The host can choose **Change Fighters** (**C**) to return everyone to the room.

Anyone who can reach the host with a compatible build can join an open room. A guest leaving ends the round, returns the remaining players to the lobby and clears everyone’s ready votes. The remaining players can ready up immediately or wait for another guest. The host leaving closes the room. There is no internet matchmaking or mid-round rejoin. See [connection troubleshooting](#troubleshooting) and [the LAN rules](docs/MATCH_RULES.md#lan-play).

**Previous release · [LAN 4](https://github.com/dyfaultt/aepuah-the-game/releases/tag/v0.16.1-lan.4).** These ZIPs support 1–4 players in the fountain arena with Dylan M’s earlier kit. Only LAN 4 players can join those rooms. The filenames still say “Four Player” for compatibility. The v0.16.1 solo release has no LAN lobby.

| Download | What to open |
| --- | --- |
| [Mac ZIP · Apple silicon and Intel](https://github.com/dyfaultt/aepuah-the-game/releases/download/v0.16.1-lan.4/AEPUAH-Four-Player-LAN-macOS.zip) | Unzip and open **AEPUAH! Four Player LAN.app**. The app is locally signed and has not been notarized by Apple. |
| [Windows x64 ZIP](https://github.com/dyfaultt/aepuah-the-game/releases/download/v0.16.1-lan.4/AEPUAH-Four-Player-LAN-Windows-x64.zip) | Choose **Extract All** and open **AEPUAH-Four-Player-LAN.exe** in the extracted folder. Keep the `.pck` file beside it. The executable is unsigned. Frame rates on Windows GPUs are still unmeasured. |

### Play the Windows build

Extract the complete **Windows ZIP**, then open **AEPUAH.exe**. Keep **AEPUAH.pck** and any included DLLs beside the executable. The build targets 64-bit Windows and uses Godot's Forward+ renderer, which requires a Vulkan-capable graphics driver. No Godot installation is needed to play an exported build.

Download the **AEPUAH-Windows-x64** artifact for the revision you want from the [Windows build workflow](https://github.com/dyfaultt/aepuah-the-game/actions/workflows/windows-build.yml). Extract the Windows ZIP inside the artifact. See [Windows builds](#windows-builds) for local packaging and release automation.

### Play the Mac build

Download the **macOS ZIP** attached to [v0.16.1](https://github.com/dyfaultt/aepuah-the-game/releases/tag/v0.16.1), unzip it and open **AEPUAH! The Game 0.16.1.app**. The included executable supports Apple silicon and Intel Macs running macOS 13 or later. It has an ad hoc signature and has not been notarized by Apple. If macOS blocks the app, use the source workflow below.

The v0.16.1 app runs its own exported game pack. To try Dylan M’s new kit or Dylan J’s outhouse minigame, Double Jump and web tricks, [run the source](#run-the-source) or [join a LAN 7 room](docs/JOIN.md).

### Run the source

The standard Godot 4.5.1 build is sufficient. The repository includes the meshes, shaders, textures, audio and font. Blender is only needed to regenerate models. The export presets target Windows x86_64 and universal macOS. Both use Forward+. The Metal driver setting applies only to macOS.

1. Clone the repository with the command below.
2. In Godot's Project Manager, import [game/project.godot](game/project.godot). Wait for the first asset import to complete.
3. Press **F5** to run the project. The roster should show a rotating full-size character. Use **1–4** to check all four models.

For a fresh terminal checkout, start in the directory where you want the project. For LAN 7, select the same revision with the full city and Codex Overdrive on every computer before importing. If you already cloned it, start at `godot --version` from the repository root. If your executable is named `godot4`, use that in place of `godot` in these examples.

```sh
git clone https://github.com/dyfaultt/aepuah-the-game.git
cd aepuah-the-game
godot --version
godot --headless --path game --import
godot --path game
```

On macOS, [Play AEPUAH.command](Play%20AEPUAH.command) looks for Godot in `~/Applications` and then `/Applications`. It imports when `game/.godot/imported` is missing. After replacing models or textures in an existing checkout, run the import explicitly. A Mac without a `godot` command can use the binary directly.

```sh
engine="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
if [ ! -x "$engine" ]; then engine="/Applications/Godot.app/Contents/MacOS/Godot"; fi
"$engine" --headless --path game --import
"$engine" --path game
```

To launch straight into the lobby from source, run `godot --path game -- --lan`. Godot resolves `res://` inside `game/`. The test scripts are one directory above it. This is why a command issued at the repository root uses both `--path game` and `--script ../tools/combat_test.gd`.

## First match

1. **Choose a fighter for Play Solo.** Try Iggy for a straightforward first match. Pick Dylan J to learn aerial movement. Press Enter or controller A to start.
2. **Ride the lift.** Space, left click or controller A skips the ascent. Dylan J’s countdown runs on the way up. At **GO** the match starts while he’s still in the outhouse. Rivals can already fight and take loot. For **The Big Push**, hold Space, left click or A to build pressure, then release in the green. Get three releases in 12 seconds. In solo play, Tab or controller B skips the challenge. You take control as soon as Dylan steps out.
3. **Take an upgrade.** The opening camera faces a chest with a chapter item. Walk up, press E to reveal it and E again to see the three cards. Choose a power with Q, F or R. A chapter adds one level for this round. Rivals keep moving while you choose.
4. **Read the next hit.** Face a rival and watch the projected shape and range label. Tap attack for a short opening or hold to continue. Save stamina for an escape. The cyan pet marker can reach a target outside your own attack.
5. **Play the map.** Hold Tab to orient yourself. Check in near each gold destination for health and ultimate charge. The purple Cambridge marker points to extra loot. Green crosses mark healing supplies. Stay inside the shrinking circle and move out of the Registrar's red warning.
6. **Finish the round.** Survival determines the winner. Your run ends if you're eliminated. A win brings up the podium. Use Enter to retry or M to return to the roster. Gear and power levels reset on the next start.

### Modes and shortcuts

| From the roster | Keyboard | Controller | What to expect |
| --- | --- | --- | --- |
| Choose | 1–4, A/D or left/right | D-pad left/right | The preview, name, power hints and colors change together. |
| Play Solo | Enter or Space | A | One player, three other named fighters and twenty rookies. |
| LAN 1–4 | L | — | [Host or join](#lan-play) a citywide match, or practice alone. |
| Combo Lab | C | D-pad up | Two fighters on the Memorial Hall walk. Change timing, defense and starting range. |
| Swing Practice | P with Dylan J | X with Dylan J | Start on Chapman Grand with a street partner. P or X returns you to the roof. |
| Free walk | V | — | Explore from Plaza Park without a normal round. Hold Tab for the map. L changes the light. |
| Campus Tour | T | Y | Fifteen stops, three angles each. Left/right changes stops. Space or controller A cycles angles. L or controller X toggles dusk. Esc or controller B leaves. |

**Combo Lab drill.** Pick Dylan J, press C and keep Far, Standard and Counter selected. Tap Q on the marked rival, hold attack as you approach, press F on the jab, then jump as the uppercut lands. Keep attacking. Watch when the defender can act again. Compare the result with Dodge selected. A late hit can deal damage after the defender had a chance to escape. The longest uninterrupted combo and the damage total answer different questions.

Inside the lab, **C / D-pad up** cycles Quick, Standard and Long. **B / D-pad down** cycles Counter, Block, Dodge and Stand. **T / D-pad right** changes distance. **P** restarts the attempt. Controller **X** also resets unless Dylan M is suited up, when it grabs or drops a rival. With Dylan M selected, **K** cycles the level of Quick Hacks and restarts the trial. Returning to normal play restores Standard.

## Controls

Movement, attacks, defense and powers work in both modes. Hold Tab or View for the map in either mode. Inventory, camera switching and pause apply to solo play. See [LAN play](#lan-play) for lobby, spectator and rematch controls.

| In a solo match | Keyboard and mouse | Controller |
| --- | --- | --- |
| Move and look | WASD, mouse or arrow keys to look | Left and right sticks |
| Walk slowly / sprint | Hold Alt or Option / hold Shift | Light left-stick tilt / hold left-stick click |
| Jump / catch a ledge | Space, hold or press again near the lip | A, hold or press again |
| Double Jump (Dylan J only) | Tap Space in open air | Tap A in open air |
| Roll / air dash | Ctrl or double-tap Shift within 300 ms | B |
| Basic attack sequence | Left click, press again or hold | RT |
| Frontal guard / timed parry | Hold right click, start just before contact to parry | Hold Y |
| First ability / second ability | Q / F | LB / RB |
| Dylan M’s laptop | X, type a command, then Enter | Keyboard required for typing |
| Quick Hacks · open / choose / cancel | F / 1, 2 or 3 / Esc | RB / D-pad left, up or right / B |
| Codex Overdrive · suit up / fire a volley | R at full charge / R during flight | LT at full charge / LT during flight |
| Codex Overdrive · fly toward aim / grab or drop | Aim and hold W / E | Aim and push left stick forward / X |
| Codex Overdrive · climb / descend / boost | Space / Ctrl / Shift | A / B / left-stick click |
| Ultimate at full charge | R | LT |
| Reveal, take, inspect or swap | E | X |
| Leave an item | Z | D-pad right |
| Select a chapter upgrade | Click, Q/F/R, 1/2/3 or arrows and Enter | LB/RB/LT or D-pad and A |
| Dismiss chapter cards | Esc or Z | X |
| Use active equipment | G | D-pad left |
| Consume selected heal / cycle heals | H / J | D-pad up / down |
| Map | Hold Tab | Hold View / Back |
| Change camera | V | — |
| Pause / open loot guide while paused | Esc / I | Start / X |
| Return to roster from pause or results | M | Y |
| Retry from results | Enter | A |
| Music / fullscreen | N / F11 | — |

Controller X grabs or drops a rival during Overdrive. Outside the suit it resets Combo Lab or Swing Practice, picks up items or dismisses upgrade cards. Keyboard X opens Dylan M’s laptop outside the suit. While typing, letter keys go to the prompt, including C and T in the lab. Check [the input dispatcher](game/main.gd) when changing button prompts.

**Try Dylan J’s Double Jump in Swing Practice.** Run forward and press Jump again at the top of your leap. Dylan does a gainer, flipping backward as he travels forward. The trail clears as he winks, flashes a peace sign and shouts “BOOYAH!” You can also use the flip after releasing a web. You get one flip before landing and can still air dash.

**Try a high web release.** Let go of Q or LB high above the street and watch Dylan flip, spin or work a puzzle cube while he cracks a joke. You can interrupt the trick with Double Jump or your next swing.

## Roster and moves

| Choice | Combat identity | Four basics in order | Q / LB | F / RB | R / LT |
| --- | --- | --- | --- | --- | --- |
| 1 · Dylan J | Close distance, launch, chase | Iron Jab → DB Cross → Power Hook → Squat Toss | Web Swing | Leg Day | Beast Mode |
| 2 · Iggy | Create space, distract, displace | High Note → Mic Sweep → Two Step → Curtain Call | Sound Check | Throw Your Voice | Triple Twister |
| 3 · Braeden | Control space around two points | Fly Swat → Funk Cloud → Tilt Kick → Rage Quit | Personal Space | Review Bomb | Lord of the Flies |
| 4 · Dylan M | Delegate tasks, blink and fly | Input → Output → Recompile → Deploy | Cut & Paste | Quick Hacks | Codex Overdrive |

- **Dylan J** can grapple a marked rival with a tap or swing from an anchor with a hold. On foot F launches, in the air F stomps. A successful pursuit can earn a reduced-damage follow-up during cooldown.
- **Iggy** needs a marked target in the open before committing Triple Twister. The same target can escape by dodging at touchdown. The three heel clicks are a timing cue.
- **Braeden** can place Review Bomb away from himself and use the ultimate to threaten both positions. Overlapping clouds give coverage without doubling the tick on one target.
- **Dylan M** automatically targets visible rivals. Claude and Codex remain targetable during flight. They each have 25 HP, recover 2.5 HP per second while active and reboot five seconds after a knockout. His four basics reach 4.55, 4.96, 6.20 and 6.55 m. Overdrive raises damage to 135%. Outside the suit, one free assistant leaves you at 70% damage. With neither free, **WEAK MELEE** signals that Dylan’s laptop swings reach only 1.8–2.1 m. See [Dylan M’s kit](docs/CHARACTERS.md#dylan-m--kind-3) for agent availability, cooldowns and counters.

The [character reference](docs/CHARACTERS.md) lists damage, duration, reach, shape, resource costs, all three power levels and the difference between a manual and automatic hit. The [match reference](docs/MATCH_RULES.md) covers the ring, bot behavior, gear, healing, summons, scoring and resets.

## First session for contributors

### Branches and review

Run `git fetch origin`, switch to your own branch, then confirm it with `git status --short --branch` before editing.

| GitHub login | Switch to your branch | Push your commits |
| --- | --- | --- |
| `dylanmassaro` | `git switch work/dylanmassaro` | `git push origin work/dylanmassaro` |
| `bcootey` | `git switch work/bcootey` | `git push origin work/bcootey` |

Push your commits to your branch and open a pull request into `main`. If you don't have write access, use a branch in your own fork. Describe what changed, how to reproduce it and which tests passed. Push revisions to the same branch.

**Only @dyfaultt can merge into `main`.** [CODEOWNERS](.github/CODEOWNERS) assigns every file to @dyfaultt. Other contributors can review changes, but their reviews cannot satisfy the [branch rules](https://github.com/dyfaultt/aepuah-the-game/rules). New commits dismiss previous approvals.

### Before you edit

Start with [AGENTS.md](AGENTS.md) and the [game design document](GAME_DESIGN.md). Use the references for details and the implementation for the behavior of the current checkout. The release tag identifies a specific build. Check the current branch before assuming it has the same values as the release.

1. **Read the task in terms of what a player can observe.** For example, “the hook looks short” could be an animation issue, an incorrect marker or a reach change. Reproduce the case before increasing reach.
2. **Locate the rule and the systems that explain it.** For a move, check the data, the fighter, the opponent, the HUD, the pose and the tests. For a street, also check collision, navigation, map baking, cameras, spawning and traversal.
3. **Pick the shortest repeatable scenario.** Use the lab to test an interrupt, Swing Practice to test a release and free walk to check a door. Return to a real match to catch interactions with AI, loot and the storm.
4. **Preserve unrelated work.** Inspect `git status --short --branch` and the current diff. Keep changes focused and review generated files separately. When the task spans multiple contributors, agree on ownership of shared files such as `main.gd`, `rival.gd` and `hud.gd`.
5. **Leave evidence for the next person.** Describe the change, conditions, expected result, tests run and anything still unverified. When behavior changes, update the affected rule and reference. When a discrepancy predates the change, record the baseline.

### How the documents fit together

| Document | Use it for |
| --- | --- |
| [Game design](GAME_DESIGN.md) | Core rules, permissible variations, player decisions, counterplay and examples of changes that affect several systems |
| [Characters](docs/CHARACTERS.md) | Attack data, power level tables, cooldowns, guard, parry, movement links and combo escape |
| [Match rules](docs/MATCH_RULES.md) | Participants, clocks, safe zone, loot odds, pickups, bots, summons and standings |
| [Heroic export](heroic/README.md) | Blender inputs and outputs, applying approved meshes, shader checks and portraits |
| [World authoring](WORLD_API.md) | Existing room builder conventions, dimensions, doors, stairs and route registration |
| [Playtest notes](PLAYTEST_NOTES.md) | Earlier experiments, local media, past controls and the development history. Check for version drift. |

The design guide describes what an ordinary change should preserve. The runtime shows what the player gets today. Tests are reproducible examples of expected behavior. If they disagree, identify the point of disagreement and reproduce it. An old screenshot or a passing test of a different mode cannot settle the question alone.

## Runtime map

[main.tscn](game/main.tscn) contains a `Node3D` named `Campus` with [main.gd](game/main.gd) attached. Most of what appears in the game is built at runtime. In `_ready()` the game builds the town, sets up paths, creates the effects layer and camera, and adds the HUD, lift and podium. There is no need to hand-place 24 actors in the editor.

### A normal round in code

The flow below describes solo play. For LAN, `open_lan()` opens the room browser and `begin_lan()` selects the local hero. The multiplayer branch of `start()` passes control to [lan_match.gd](game/lan_match.gd) before the solo layout, bots or loot are created.

1. **Selection.** `menu()` and `select_hero()` reuse a preview for each hero. Selection changes `kind`. The same order drives names, colors, cards, stats and GLBs.
2. **Start.** `start()` calls `clear_round()`, resets doors and match state, requests a new [round layout](game/round_layout.gd), assigns actors and deals items. The existing campus stays in place. Practice and free walk branch here.
3. **Input.** `_input()` handles physical buttons, presses and releases. `drive(dt)` reads continuous movement, aim, sprint and guard. `command()` routes HUD actions. An input change often needs all three paths plus the corresponding glyph.
4. **Simulation.** `_physics_process(dt)` dispatches by mode. `tick(dt)` updates rooms and controls, routes special modes, advances the phase and Registrar, advances fighters, updates summons, checks survivors and resolves the round.
5. **Fighter actions.** [rival.gd](game/rival.gd) owns the body, resources, active moves, damage, attribution and recovery. This script runs for the player too. [avatar.gd](game/avatar.gd) poses the visible model around the body.
6. **Feedback.** `update_hud()` assembles the current display data. [hud.gd](game/hud.gd) draws the interface, [show.gd](game/show.gd) manages world effects and audio, and [target_read.gd](game/target_read.gd) predicts the next contact.
7. **Result.** `finalists()` combines the surviving participant and elimination history. The [podium](game/podium.gd) runs on a human win. A retry reuses the same actor pool with a fresh round.

### Find the file that owns a change

All paths in this table are relative to `game/`.

| Area | First files to inspect | Typical second check |
| --- | --- | --- |
| Modes, physical input, targeting and camera | [main.gd](game/main.gd), [hud.gd](game/hud.gd) | Key-up over pause or cards, gamepad equivalents, focus loss |
| LAN rooms, character selection and ready votes | [lan_lobby.gd](game/lan_lobby.gd), [lan_session.gd](game/lan_session.gd) | [Nearby games](game/lan_discovery.gd), address entry, disconnects and rematches |
| LAN simulation and presentation | [lan_match.gd](game/lan_match.gd), [lan_input.gd](game/lan_input.gd) | [Guest views](game/lan_replica.gd), [scoreboard and spectator UI](game/lan_overlay.gd), host and guest camera aim |
| LAN city and rendering | [lan_map.gd](game/lan_map.gd), [lan_pickups.gd](game/lan_pickups.gd), [lan_video.gd](game/lan_video.gd) | Live navigation, shared pads and local graphics budgets |
| Attack geometry and projected range | [melee.gd](game/melee.gd), [rival.gd](game/rival.gd), [target_read.gd](game/target_read.gd) | [Traveling finisher](game/toss.gd), [contact effects](game/action_fx.gd), [pet zone](game/companion.gd) |
| Power values and upgrades | [powers.gd](game/powers.gd), [rival.gd](game/rival.gd) | `main.gd` choice handling and AI, `hud.gd` card labels and hints |
| Hit confirmation and interruptions | [hit_chain.gd](game/hit_chain.gd), [combo_practice.gd](game/combo_practice.gd) | Attacker recovery, guard, hit pause, airborne follow and combo meter |
| Dylan J movement | [Double Jump](game/rival.gd), [web aim](game/web_aim.gd), [tuning](game/web_tuning.gd), [swing physics](game/web_swing.gd) | [Camera](game/dylan_camera.gd), [pose](game/dylan_pose.gd), [tricks](game/swing_tricks.gd), [comic bubbles](game/dylan_callout.gd), [combat grapple](game/dylan_combat.gd), [practice](game/swing_practice.gd) |
| Iggy's ultimate | [iggy_ultimate.gd](game/iggy_ultimate.gd), [style_iggy.gd](game/style_iggy.gd), [iggy_tornado.gd](game/iggy_tornado.gd) | Locked target, floor contact, safe destination, release on death |
| Braeden | `specials()` and `advance_waves()` in [rival.gd](game/rival.gd) | [Cloud visuals](game/braeden_aura.gd), [swarm](game/braeden_swarm.gd) |
| Dylan M | [Commands and assistants](game/vibe_coder.gd), [powers](game/vibe_powers.gd), [Quick Hacks](game/quick_hacks.gd), [suit and missiles](game/codex_suit.gd), [grab and drop](game/airlift.gd), [replication](game/vibe_replica.gd) | [armor](game/codex_armor.gd), [hack effects](game/hack_fx.gd), [HUD](game/vibe_hud.gd), [animated titles](game/vibe_titles.gd), [effects](game/vibe_fx.gd), [symbols](game/assistant_model.gd), [audio](game/vibe_audio.gd) |
| Loot and healing | [loot.gd](game/loot.gd), [gear.gd](game/gear.gd), [treasure.gd](game/treasure.gd) | `collect`, `claim` and `choose` in `main.gd`, [healing props](game/healing_props.gd), [trip effects](game/trip_effect.gd) |
| Temporary allies, pets and equipment | [summons.gd](game/summons.gd), [companion.gd](game/companion.gd), [flight.gd](game/flight.gd) | Owner and target lifetime, credit and count of roster survivors |
| Health, damage and defense | [health_feedback.gd](game/health_feedback.gd), [health_marker.gd](game/health_marker.gd), [guard_shell.gd](game/guard_shell.gd) | `take`, `restore`, `fined`, `die` and [damage numbers](game/damage_bursts.gd) |
| Locomotion and animation | [avatar.gd](game/avatar.gd), [locomotion.gd](game/locomotion.gd), [pose_blend.gd](game/pose_blend.gd), [mantle.gd](game/mantle.gd) | Hand props, foot plants, interruption poses, equipment and distance detail |
| Campus and streets | [campus.gd](game/campus.gd), [neighborhood.gd](game/neighborhood.gd), [world/](game/world/), [locations/](game/locations/) | [Round placement](game/round_layout.gd), [minimap](game/neighborhood_map.gd), [tour cameras](game/locations/tour.gd) |
| Intro, portraits and results | [intro.gd](game/intro.gd), [launch_lift.gd](game/launch_lift.gd), [outhouse_intro.gd](game/outhouse_intro.gd), [ultimate_cut_in.gd](game/ultimate_cut_in.gd), [podium_cast.gd](game/podium_cast.gd) | Visibility restoration, roster order, camera handoff, rematch |
| Music and sound | [show.gd](game/show.gd), [sound/](game/sound/), [room ambience](game/world/air.gd) | [Base sounds](tools/sound.py), [cape music](tools/cape_music.py), [gainer shout](tools/booyah.py), [swing lines](tools/swing_voice.py), [outhouse effects](tools/outhouse_sound.py), pause and mute behavior |

### Data and state that are easy to confuse

- **Identity.** Use `player` for the local fighter. In solo play, `player == fighters[0]`. In LAN, only the selected heroes appear, sorted by kind. Use `lan_match.by_hero[kind]` for a chosen character and `fighters[actor.number]` for a round slot. With Braeden and Dylan M, slot 0 is kind 2 and slot 1 is kind 3. Kinds 0–3 mean Dylan J, Iggy, Braeden and Dylan M. A solo player choosing Iggy has `number == 0`, `kind == 1` and a body in `actor_pool[1]`. Rookies use kinds 4–7 and share melee style 4. The live solo fighter list can grow when summons appear. Use roster eligibility for standings.
- **Array indexes.** The basic attack index is 0–3. The power slot is 0–2. The displayed power level is 1–3. A stat row stores its unit at index 0 and the three values at indexes 1–3. `power(slot, label)` uses the exact text key. Changing a label in one place can break a call site.
- **Attack timing.** `combo` tracks the attacker's current beat. `target.hit_chain` tracks the defender's response window. `hits` on the stats sheet can count damage outside a confirmed chain. Keep those numbers separate in UI and tests.
- **Round lifetime.** `clear_round()` retires temporary objects. `setup()` and `_reset_state()` refresh pooled bodies. Add new state to the correct reset path. Test switching heroes, a quick retry and a transition from practice back to a normal match.
- **Modes.** `game` includes solo and LAN play, exploration and practice modes. Check `lan_match`, `exploring`, `combo_practice` and `swing_practice` before assuming that every actor, pickup or clock exists. Solo `upgrade` and `stall` keep the match running. Solo `pause` stops it. In LAN, the host keeps the round running through the outhouse challenge and local menus. A world effect that runs on wall-clock time can drift across pause.
- **Coordinates.** Use X and Z for horizontal distance. A map `Vector2` stores world X and Z. Y is height. The main camera is offset from the body. A cursor over a visible target can still have an obstructed route from the fighter.

## Common changes

### Tune a basic attack

Start in `melee.gd`. A row contains `[name, duration, reach, shape, shape_parameter, damage, limb]`. Keep the geometry in the row and let `Footprint.configure` apply reach bonuses. Check the hit at the boundary, just outside it, at height, against cover and with a pet. Confirm the projected marker, contact limb, damage and finisher recovery all agree. For the traveling throw, check a rival who moves after release.

### Revise a power or add a contextual variant

Read the [kit rules](GAME_DESIGN.md#1-what-belongs-in-a-character-kit). Write down the input, valid target, failed attempt, cost, cooldown, level values and defender response. Update the appropriate row in `powers.gd` if its displayed stats change. Follow the request through `cast`, `_power_ready`, `_prepare_cast` and `_activate`. Character-specific code can resolve the effect later. Check the card, hints, AI behavior and the moment resources are actually spent.

### Add a pickup

Pick a category and check the parallel IDs, names, tiers, descriptions and icon ordering in `loot.gd` and the HUD. Decide whether the item is guaranteed, randomly rolled, dropped on elimination or placed on a pad. Check `gear.wants`, inventory limits, swapping, a full inventory, bot use, saving the old item at the pickup and clearing effects on death. A new healing item also needs a carry limit, selection order, pickup quantity and use conditions.

### Fix a reported bug

Record character, mode, device, map location, target, level, gear, input sequence and whether it reproduces after a retry. Reduce it to one short scenario in `tools/` where possible. For example, Iggy's pickup once happened with three confirmed airborne clicks before Godot reported floor contact. The relevant check is the floor state **on the pickup frame**. Checking a frame later misses the fault. [twister_test.gd](tools/twister_test.gd) exercises that sequence.

## Heroic art pipeline

![Face shapes, hair and clothing on the four selected Heroic rigs](previews/portraits/Heroic-heads.jpg)

**Heroic is the selected playable set.** The game loads `game/models/actor0.glb` through `actor3.glb` in roster order. Slots 4–7 supply the rookie bodies. The HUD uses a separate [illustrated portrait sheet](game/art/cast.png). A model edit will appear in the 3D preview and in the world. It will not automatically redraw the HUD portraits.

The [Heroic guide](heroic/README.md) contains the Blender 4.5 commands. Use [heroic/blender/actors.py](heroic/blender/actors.py) with `CAST_DIRECTION=C`. This creates an editable cast and GLBs under `heroic/variants/C/` for review. The source maps are in [heroic/runtime/fibres/](heroic/runtime/fibres/). The generated variant folder is local. Copy only reviewed GLBs into the game and reimport before testing. Keep existing `.import` and `.uid` files alongside tracked resources.

**Watch the two generators.** The older [blender/actors.py](blender/actors.py) supplies functions to [rookies.py](blender/rookies.py). Executing that older actor generator directly can replace the four Heroic game meshes. The earlier Character Lab used the letter C for Graphic. Select the generator by path as well as by letter.

When changing a rig, preserve `Rig{index}Root` and the part names in `avatar.gd`. Limb pairs, parents, prop attachments, face UVs and material names all have consumers. Braeden uses the Flies node and Dylan M uses Laptop. Test the [surface shader](game/cast_surface.gdshader), [garment deformation](game/garment_fit.gdshaderinc), [cloth motion](game/fabric_motion.gd) and silhouette passes together. Check an interrupted attack and a sprint, as well as a neutral pose. The [crowd skin](game/crowd_skin.gd) handles the combined rookie bodies.

To capture a new lineup without overwriting the selected Heroic screenshots, choose a unique label. This example writes files prefixed with `Review01-` under `previews/portraits/`.

```sh
godot --path game --resolution 1920x1080 --fixed-fps 60 --audio-driver Dummy \
  --script ../tools/cast_review.gd -- Review01
```

Open the resulting images and inspect the console for shader errors. A saved image can still show fallback materials. Check a face, a seam at full bend, a hand carrying a prop, and a normal chase-camera view.

## World authoring

The town occupies a 384 × 384 m square. Positive X points east and positive Z points south. Orange Circle's fountain is at the world origin. The campus offset is `(0, −94)` in map coordinates. A building's local +Z axis points toward its frontage. Convert through the registered transform before placing a landmark camera, actor, pickup or door.

The city plan has ID `160714`. [neighborhood.gd](game/neighborhood.gd) lays out streets, lots and named sites. [campus.gd](game/campus.gd) creates the visible and physical world. [round_layout.gd](game/round_layout.gd) spreads solo starts and pickups over it. A solo retry changes the opening positions and loot while preserving the street plan. LAN uses four fixed street starts 56 m from the fountain and 44 shared supplies. Static map geometry is cached by layout ID. Check the cache when changing the plan.

For an interior, follow [the room conventions](WORLD_API.md) and the live signatures in [rooms.gd](game/world/rooms.gd). Use a unique site ID and one `begin` / `end` pair in a stable local frame. Register rooms and continuous walking routes. Keep clear door openings, stairs, landings and headroom. The authoring guide calls for at least 1.3 m of path width, 1.5 m through doors and 2.4 m of headroom. The tallest regular fighter is 2.1 m tall.

Check four views of a world change.

1. **Player.** Walk in and out, turn the camera, try the stairs both ways and test a tall character. Inspect the same route at dusk.
2. **Simulation.** Confirm collision, exterior footprint, web anchors and sightlines. The outdoor path grid expands obstacles by 0.64 m. A decorative collider can cut a route the player expects to use.
3. **Round.** Check arrival clearance, nearby chest placement, healing pads, a route to the active objective and a retry. A wide road is not a pickup location.
4. **Presentation.** Check the map, approach from the street, three tour angles and lighting. A tour shot moves the camera directly. The walking checks move the fighter through physical space.

## Testing

Run commands from the repository root. Start with a fresh import after asset changes or on a new checkout. A five-frame launch checks that the project can construct its roster. It does not exercise a match.

```sh
godot --headless --path game --import
godot --headless --path game --quit-after 5
godot --headless --path game --fixed-fps 60 --script ../tools/combat_test.gd
godot --headless --path game --fixed-fps 60 --script ../tools/playtest.gd --quit-after 12500
```

Look for `AEPUAH! The Game | native 3D | ready`, a combat summary ending with `failed []` and four lines like `Tested character 3. Issues so far []` for indices 0 through 3. Inspect the log for `SCRIPT ERROR`, shader failures and `ERROR:`. A frame cap can end a process before the checks finish. A success status without the expected summary is inconclusive.

### Choose tests by the change

Entries below are script stems under [tools/](tools/). Append `.gd`. For example, `world/field` means `../tools/world/field.gd` after `--path game`.

| Change | Relevant tests |
| --- | --- |
| Controls, keyboard and controller transitions | `playtest`, `chapter_input_test`, `weave_test`, `combo_escape_test` |
| Hit areas, guard and preview | `combat_test`, `guard_test`, `target_test`, `air_fx_test` |
| Combo timing, escape and UI | `hit_chain_test`, `combo_timing`, `combo_practice_test`, `combo_meter_test`, `combo_escape_test` |
| Dylan J movement and grapple | `traversal_test`, `web_test`, `duel_test`, `practice_test`, `practice_launch`, `duel_practice`, `duel_rates`, `pendulum_probe`, `pendulum_rates`, `pendulum_chain`, `dylan_route`, `dylan_pose_test` |
| Iggy and ultimates | `twister_test`, `ultimate_photos`, `upgrades_test` |
| Dylan M, laptop, Quick Hacks, suit, targeting and grab | `vibe_test`, `vibe_powers_test`, `airlift_test`, `lan_input_test`, `weave_test`, `upgrades_test` |
| Loot, gear, heals and helpers | `loot_test`, `upgrades_test`, `pet_test`, `flight_test`, `summons_test`, `health_test`, `healing_test`, `trip_test` |
| Rigs, clothing and animation | `anatomy_test`, `avatar_test`, `maps_test`, `fabric_test`, `motion_test`, `stride_test` |
| Map and traversal | `locations_test`, `traversal_test`, `surfaces_test`, `world/field`, `world/circle_test` |
| Lifetimes, pooling and results | `effects_test`, `standings_test`, `locations_test` and four-match verification |

A focused combat pass can run independently of the export tools.

```sh
for suite in combat_test hit_chain_test combo_timing combo_escape_test upgrades_test
do
  godot --headless --path game --fixed-fps 60 --quit-after 12500 \
    --script "../tools/$suite.gd" || exit 1
done
```

For a timing change, compare the `TRIAL` columns for contacts, longest uninterrupted chain, first free time and damage. Look for `DODGE` lines at 30, 60 and 120 Hz. For a wider regression, run the four-match simulation below. Its completion marker is `ALL FOUR MATCHES COMPLETE`. The selected character can die before an automated match ends.

```sh
godot --headless --path game --fixed-fps 60 --quit-after 95000 -- --verify
```

`--verify` and `--survey` are user arguments after the separator. Both seed the simulation and suppress normal input. Survey drives a staged capture. It is useful for reproduction but will not tell you whether ordinary input, audio or automatic physics stepping works.

### LAN regression checks

After importing the project, run [test-lan.sh](tools/test-lan.sh) on macOS. Use the first command for source or the second for a packaged Mac app. The runner sets `AEPUAH_LAN_TEST=1` so the headless processes use loopback ports 38584 and 38585 without disturbing a live room.

```sh
./tools/test-lan.sh
./tools/test-lan.sh 'AEPUAH! Four Player LAN.app'
```

To check whether the Windows and Mac game data work together, pass the extracted Windows `.pck` as a second argument. One guest will load that file in Godot on the Mac. This checks the data only. The Windows executable still needs its own test.

```sh
win_dir="$(mktemp -d)"
unzip -q AEPUAH-Four-Player-LAN-Windows-x64.zip -d "$win_dir"
./tools/test-lan.sh 'AEPUAH! Four Player LAN.app' "$win_dir/AEPUAH-Four-Player-LAN.pck"
```

The runner checks discovery, votes, disconnects, input, jitter, graphics adaptation, map controls, spawn routes and pickup placement. It then runs solo practice, a duel without Dylan J, a trio without Iggy and two full rooms with Dylan J as guest and host. Each multiplayer group plays two rounds. Look for 14 `LAN MATCH CHECKS` summaries ending in `failed []`. These cover selected spawns, cameras, shared healing across four peers, last-survivor results, spectating, rematches, storm damage and a return to the 24-fighter solo game. The Windows build script also runs a full room and rematch using the extracted executable.

Run `OVERDRIVE_TEST=1 ./tools/test-lan.sh` for a separate four-process flight test. The host fills the guest pilot’s meter. While Dylan J is in the outhouse, the pilot suits up with R, climbs, descends, fires an R volley and opens Quick Hacks with F. The pilot then picks up a rival, flies toward the crosshair and drops the passenger. All four peers check the carry, damage, overhealth, recovery, Corrupt after landing and timed Quick Hacks upgrades. Look for four passing `LAN MATCH CHECKS` summaries in this run.

Verify that an unselected Dylan J leaves no outhouse and that his challenge returns on rematches when selected as host or guest. Other players should be able to move at GO. Check both three successful releases and a timeout.

These processes communicate over loopback on one computer. On separate computers, verify Wi-Fi discovery, direct IP join, permission prompts, aiming, movement under real latency and matching results. Check the pilot’s altitude, grab prompt, passenger, drop point and volley damage on every screen. Verify that a rematch clears the suit and returns Quick Hacks to level 1. Include Windows x64 and macOS in the same room.

#### Measure LAN frame times on Mac

Run [benchmark-lan.sh](tools/benchmark-lan.sh) on an idle Mac. Pass the exported app to test a download, or omit the app path to use the imported project.

```sh
./tools/benchmark-lan.sh 'AEPUAH! Four Player LAN.app' --sunset
```

The script opens one muted 1280 × 720 window at a time with the normal graphics settings and frame cap. The host and guest runs each connect four local processes, three of which run without graphics. The script stages a plaza fight, warms up for three game seconds and samples eight seconds of frame times. It also runs solo as a separate reference. Solo has 20 rookies, different opponent behavior and a larger ring, so the difference in FPS cannot isolate networking cost.

Look for the average FPS, the 95th and 99th percentile frame times, frames over 33 ms and the guest's update rate. The printed folder holds logs and screenshots. Use `--city` for actual street spawns, `--all-active` to wait until Dylan J has exited, `--stats` to show the live readings and `--performance` to force the Performance preset. After timing, `--map` captures the city and options. On the host, `--sunset` captures the late ring. To repeat one view, prefix the command with `ROLE=guest`, `ROLE=host` or `ROLE=solo`. Use `RESOLUTION=1920x1080` for a larger window. The optional `--uncapped` turns off VSync and the frame cap in the measured window.

### World and visual checks

```sh
godot --headless --path game --fixed-fps 60 --script ../tools/world/field.gd
godot --headless --path game --fixed-fps 60 --script ../tools/world/circle_test.gd
godot --headless --path game --fixed-fps 60 --script ../tools/world/fixed_routes.gd -- sprint
godot --headless --path game --fixed-fps 60 --script ../tools/world/walk.gd -- all - 345123 walk both 0 wide corner
```

Check for `FIELD CHECKS` with no failures, `CIRCLE CHECK` with zero failures, and `FINISH` lines showing completed routes with `failures=0`. To inspect the visible pavement beneath the player, use a graphics driver. Then compare a regular and a crowded frame-time run on the same machine.

```sh
godot --path game --fixed-fps 60 --resolution 640x360 \
  --script ../tools/world/fixed_routes.gd -- surface
godot --path game --audio-driver Dummy --disable-vsync --script ../tools/benchmark.gd
godot --path game --audio-driver Dummy --disable-vsync --script ../tools/benchmark.gd -- --packed
```

Leave `--fixed-fps` off the benchmark. It measures wall time and rendering, including the HUD and effects. Report the device, viewport, render scale, regular or packed placement and frame times. `scale_world()` may reduce 3D resolution on large displays while keeping the interface sharp. Compare like-for-like settings before attributing a difference to a model.

### Writing a regression test

Use [combat_test.gd](tools/combat_test.gd) for a focused fighter scenario and [chapter_input_test.gd](tools/chapter_input_test.gd) for input that crosses UI modes. Instantiate the real scene, set a repeatable seed, isolate the actors involved, step the relevant clock and assert the result a player would notice. Check the failure path as well as the successful one. If pause or release ordering matters, exercise the actual input or physics dispatcher. End with a clear summary and a failing exit code for broken expectations.

For a manual pass, try the same action after changing hero, opening and dismissing cards, pausing mid-effect, returning to the roster and retrying. For a visual change, compare an ordinary camera angle and the crowded case. Headless checks cannot catch a hidden icon, an occluded face, poor audio timing or a shader fallback.

## LAN builds

The [LAN presets](game/export_presets.cfg) enable `lan_lobby` so the packaged games open directly in **Play With Friends**. Build both from the same revision with Godot 4.5.1. On Windows, run `./tools/build-windows.ps1 -Godot $godot -Lan` with the path to the console editor in `$godot`. The Windows CI artifact for LAN is **AEPUAH-LAN-Windows-x64**. On macOS use the scripts below.

| Target | Build command | Requirements |
| --- | --- | --- |
| macOS | [`./tools/build-lan-mac.sh`](tools/build-lan-mac.sh) | On a Mac, reuse the universal runtime from **AEPUAH! The Game 0.16.1.app** in the repository root or install the matching macOS export templates. The script exports the current game pack, signs the separate LAN app and checks startup. |
| Windows x64 | [`./tools/build-lan-windows.sh`](tools/build-lan-windows.sh) | Install the Godot 4.5.1 Windows x64 release template. The script uses the **Windows LAN** preset, checks the executable architecture and launches the exported game pack with the Mac engine. Testing the executable requires Windows. |

For the **Windows Vibe Coder** preset, run `VIBE_CODER=1 ./tools/build-lan-windows.sh`. This creates **AEPUAH-Vibe-Coder-Windows-x64.zip** for the playtest. Extract the ZIP and open **AEPUAH-Vibe-Coder.exe** with its matching `.pck` beside it. Pair it with the [Vibe Coder Mac build](#mac-export-and-release) from the same revision.

See the [joining guide](docs/JOIN.md) for launch instructions, [LAN play](#lan-play) for hosting and [LAN regression checks](#lan-regression-checks) for the local test workflow.

## Windows builds

Install the standard **Godot 4.5.1** Windows editor and its matching export templates. Run the following command in **PowerShell 7 or later** at the repository root.

```powershell
./tools/build-windows.ps1 -Godot 'C:\Tools\Godot\Godot_v4.5.1-stable_win64_console.exe'
```

The script imports the project, checks the roster and combat, exports the **Windows Desktop** preset, and smoke-tests the exported game before packaging. It writes the playable build to `build/windows/` and the ZIP to `dist/AEPUAH-v<project-version>-Windows.zip`. The ZIP contains the executable, its separate game pack and the required notices. Extract the whole archive before playing. Build output and logs stay out of Git.

The [Windows workflow](.github/workflows/windows-build.yml) tests both presets for branch pushes and pull requests to `main`. For a solo release, tag the exact `v<config/version>` from [project.godot](game/project.godot). The workflow attaches the solo Windows ZIP. For LAN, use `v<config/version>-lan.<number>`. The workflow checks the LAN package, and the maintainer publishes the tested Mac and Windows ZIPs together.

## Mac export and release

For **The Vibe Coder** playtest, run [`./tools/build-vibe-mac.sh`](tools/build-vibe-mac.sh) from the repository root. It exports fresh game resources, signs and checks **AEPUAH! The Vibe Coder.app**, then creates **AEPUAH-Vibe-Coder-macOS.zip**. With a local **AEPUAH! The Game 0.16.1.app** in the output folder, the script reuses a copy of that player. Otherwise it uses the installed macOS export template. The original app stays intact.

The [macOS preset](game/export_presets.cfg) targets a universal app. It requires Godot 4.5.1 export templates. The [check-and-build script](tools/check-and-build.sh) is a macOS zsh workflow. It runs a long series of tests and autoplay, **writes the app at the preset's export path** and checks its signature. Use individual tests for work that needs no export.

```sh
./tools/check-and-build.sh
```

The script prints its temporary log folder. If it stops on a summary check, inspect the corresponding log before diagnosing the exporter. For a new release, keep `config/version` in [project.godot](game/project.godot), both version fields and `export_path` in the preset, the script's final signature check, and the release links synchronized.

For the original v0.16.1 release, these commands verify and package an existing local export. Choose a fresh destination to preserve previous packages.

```sh
app='AEPUAH! The Game 0.16.1.app'
archive='AEPUAH-v0.16.1-macOS.zip'
codesign --verify --deep --verbose "$app" &&
  test ! -e "$archive" &&
  ditto --norsrc -c -k --keepParent "$app" "$archive" &&
  unzip -tq "$archive" &&
  shasum -a 256 "$archive"
```

When releasing a requested build, verify the unzipped app launches, tag the tested commit and attach the package to the GitHub release. Check the remote asset's size and digest against the local ZIP. Source and packages have separate lifecycles. Editing a README does not require replacing the game build.

## Troubleshooting

| Symptom | Check first |
| --- | --- |
| The editor shows one empty-looking node | Run the project. `main.gd` builds the campus and characters in `_ready()`. |
| A fresh clone reports missing imported textures or GLBs | Confirm `--path game`, run the import and read the first resource error. Check the tracked GLB, texture and import metadata. |
| Changes are missing from the game | Launch the checkout you edited. An installed app runs an exported pack. Reimport after replacing assets. |
| The nearby room does not appear | Confirm matching builds and local network permissions. Allow a few seconds for UDP 28405 discovery. Some Wi-Fi networks isolate devices. Try [Join by Address](docs/JOIN.md#join-by-address) with the host’s local IP. |
| Direct IP fails | Check that everyone is using the same build and the host is still in the lobby with a free slot. Enter only the IP address. [Check network access on Mac or Windows](docs/JOIN.md#check-network-access). The host must be reachable on UDP 28404. A private LAN address usually only works on that network. The game has no relay. |
| A model looks like an older study | Check the generator path, actor order, imported GLBs, extracted textures and matching shaders. Run `maps_test` and capture the lineup. |
| A hit indicator and outcome disagree | Compare the same simulation frame. Check facing, height, body radius, cover, dodge, guard, gear reach and pet geometry. |
| Movement or attacks stop responding | Check mode, held-button release, focus, stamina, recovery, guard, targeting and whether survey or autoplay is active. |
| A test exits with no pass line | Read its log for a parse error, missing resource or a frame cap. Check whether it requires a graphics driver or a user argument after `--`. |
| An old comparison script cannot find its baseline | `review-anatomy.sh` defaults to the local 0.13 snapshot. Supply a baseline game directory. `review-wardrobe.sh after 2` runs a current-only example without the 0.12 snapshot. |

## Project history

The older notes preserve useful reasoning, experiments and local capture paths. Some links in them point to galleries, reference material or old builds that are only present in the original workspace.

| Topic | Where to look | What carries forward |
| --- | --- | --- |
| Current release | [0.16.1](https://github.com/dyfaultt/aepuah-the-game/releases/tag/v0.16.1) and [Heroic](heroic/README.md) | Four selected Heroic rigs, matching surface and garment shaders, grounded Triple Twister pickup |
| Orange Circle | [ORANGE.md](ORANGE.md) | Fixed street plan, routes, landmarks and tour views |
| Why Standard timing | [COMBOS.md](COMBOS.md) | Timing comparisons and the defender's escape. The last two proposals are unimplemented. |
| Dylan J | [Movement notes](DYLAN_J.md) and [reference notes](DYLAN_REFERENCES.md) | Swing, aiming, aerial transitions and chase camera design |
| Earlier town work | [World report](WORLD_REPORT.md), [Orange](WORLD_ORANGE.md), [homes](WORLD_HOMES.md), [apartments](WORLD_APARTMENTS.md), [progress](WORLD_PROGRESS.md) | Interiors, landmarks, clearances, route checks and older alternatives |
| Earlier playtests | [Development archive](PLAYTEST_NOTES.md) and [performance notes](PERFORMANCE.md) | Prior versions, controls, capture commands, measurements and design history. Older randomized street descriptions predate the fixed town. |

### Repository boundaries and credits

This repository is public. Keep source, tracked art, tests, usage notes and required notices together. The original photo references, Cast Atelier comparison workspace, past snapshots, generated Blender files, app bundles and ZIPs stay outside the source commit. [The ignore file](.gitignore) also excludes Godot caches and local credential files. Check the staged file list before sharing changes.

Keep the [Anton font license](game/art/Anton-LICENSE.txt), [companion asset license](game/companions/LICENSE.txt) and [neutral head mesh notice](heroic/blender/neutral/NOTICE.md) with the corresponding assets. The export presets include the first two. The Windows Desktop packaging script also copies the neutral head mesh notice into the ZIP.
