# AEPUAH! The Game · Game design document

**Vibe Coder playtest · v0.16.1 baseline · LAN for 1–4 players · Orange Circle · Heroic cast**

[Project guide](README.md) · [Move and power tables](docs/CHARACTERS.md) · [Match, loot and AI rules](docs/MATCH_RULES.md) · [Working instructions](AGENTS.md)

**Jump to** [Core rules](#core-rules) · [Character kits](#1-what-belongs-in-a-character-kit) · [Combat](#2-combat-and-counterplay) · [Movement](#3-movement-camera-and-space) · [Economy](#4-the-round-and-its-economy) · [World and AI](#5-the-world-and-opponents) · [Art and UI](#6-communication-and-visual-identity) · [Example decisions](#7-worked-decisions-for-future-changes)

## The game in one round

In **Play Solo**, a player picks one of four brothers, lands somewhere on a familiar campus and tries to be the last of 24 fighters standing. A shrinking circle forces encounters. Check-ins, upgrades and loot give the player reasons to take risks before the circle forces a move. Better positioning can beat a stronger inventory.

An opening choice illustrates the intended trade-off. The player can spend a few seconds upgrading a power at the first chest, pursue a nearby rival, or sprint toward Bibber. The upgrade screen leaves the world running. Sprinting can cost the stamina needed for a roll. Fighting early can put a wounded rival between the player and the next safe route. Each choice has a consequence the player can see.

In **[LAN play](README.md#lan-play)**, two to four friends each pick a different brother. Only their chosen fighters spawn, on four streets leading toward Orange Circle. The whole city is open. Players can rush the fountain, take a side street for health or build ultimate charge before the ring closes. Everyone starts with level 1 powers. Dylan M’s Quick Hacks level up after 50 and 100 seconds. No AI fills an empty slot. A host alone can practice moves without the ring.

### How to use these rules

Use **core rules** as the default for ordinary changes. A request to tune damage, improve an animation or design a new character should preserve them. An explicit request to redesign a core rule changes the scope. In that case, describe the new rule, update its consumers and replace the old expectations in the same change.

**Current tuning** records the numbers and implementation in the playtest. A balance change can alter them. **Examples** illustrate how to apply the rules. They are not a backlog. The character and match references contain the complete numerical tables. Preserve the distinction when updating these documents.

## Core rules

| Area | Preserve in ordinary work | A change that would redesign the system |
| --- | --- | --- |
| Playable character | Four ordered basic attacks on one input, two abilities and one ultimate. Dylan M also has a typed passive. | A fifth basic, another independent power slot or a second ultimate |
| Solo encounter | One human against 23 AI competitors, including the three other named characters and twenty rookies | Teams, respawns or victory by kill count |
| LAN encounter | One host can practice. Two to four humans fight on separate computers, one per chosen hero. Empty slots stay empty. | Duplicate fighters, AI substitutes, mid-round entry or a local menu that freezes other players |
| Progress | Power levels, gear, consumables and temporary boosts belong to the current round | Permanent combat advantages or inventory carried into a rematch |
| Counterplay | A visible threat, a bounded effect and a way to avoid, interrupt, block or outlast it | Indefinite hit lock, guaranteed looping launches or an invisible damaging area |
| Space | A fixed, learnable town. Solo varies arrivals and pickups. LAN uses fixed street starts and shared supplies. | Shuffling streets or moving a landmark between retries |
| Evidence | Combat resolves in the simulation. The map, effects, animation, audio and HUD explain the result. | An animation, screen overlay or camera angle that independently awards a hit |
| Art direction | The current four playable rigs use Cast Atelier's Heroic set, with recognizable silhouettes and props | Silently replacing the selected cast with an earlier study or changing collision to fit a costume |

## 1. What belongs in a character kit

**Four basic attacks + two abilities + one ultimate.** This is the rule for every playable character, including a proposed new one. The four basics form one ordered sequence. The first three establish the attack pattern. The fourth is the finisher with a distinct payoff and recovery.

| Part | Player action | What belongs here |
| --- | --- | --- |
| Basic 1 | Left click / RT | A readable opener with a clear effective range |
| Basic 2 | Automatic continuation when able | The second beat of the tap sequence |
| Basic 3 | Continue by holding or queueing another press | A commitment to the longer sequence |
| Basic 4 | Complete the sequence if able | The finisher. The current cast uses a traveling throw, a centered burst or a forward burst. |
| Ability 1 | Q / LB, slot 0 | One named power with three levels. It can use charges or a cooldown. |
| Ability 2 | F / RB, slot 1 | A second named power with three levels. It can change based on stance or movement. |
| Ultimate | R / LT, slot 2 | A signature action with three levels, paid for with a full ultimate meter. |
| Dylan M’s passive | Keyboard X, type, Enter | Prompt Engineering shares Claude and Codex with the combat kit. Typing has no time limit. Each task needs a free assistant. The laptop closes on successful submission and stays unavailable during Overdrive. |

### What counts toward the limit

- **Count the available actions.** A contextual branch belongs to the original slot when it shares that slot's input, identity and upgrade choice. Dylan J's tap grapple has its own short timer, while holding the same button spends web starts. Both are part of Web Swing.
- **Dylan M trades safety for delegation.** He must stand still and type `shield`, `seek` or `attack` while the fight continues. Damage interrupts entry. Each active assistant recovers 2.5 HP per second up to 25 HP. A knockout takes the assistant offline for five seconds before a full reboot. Outside Overdrive, each basic checks availability as it starts. One free assistant preserves each attack’s full reach (4.55 / 4.96 / 6.20 / 6.55 m) but deals 70% damage. With both busy or offline, the HUD shows **WEAK MELEE** and Dylan switches to 1.8–2.1 m laptop swings. Prompt Engineering has no chapter upgrade. Quick Hacks and Overdrive both need Codex free at activation. The F cooldown and the R meter are independent.
- **Count basic moves separately from impacts.** An area attack can hit several rivals. A pet can hit after its owner misses. An ability can land between beats. None creates a fifth basic attack.
- **Keep ordinary movement and defense available to every playable character.** Walking, sprinting, jumping, mantling, rolling, air dashing, guarding and parrying are shared systems. Dylan J’s Double Jump passive extends the shared jump input without taking a power or equipment slot.
- **Keep equipment in the inventory.** A cape uses the shared active-item input. A pet, passive, heal, timed effect or summoned helper occupies its existing category. Giving a hero a permanent independent cast through an item key would change the kit even if the HUD still displayed three power cards.
- **Separate competitors from effects.** AI rivals have the same named kits, but use a subset of the player's options. For example, bot Dylan J can use Leg Day and Beast Mode. His decision routine never requests a swing or grapple. Rookies share a four-beat basic sequence and cannot buy or cast named powers. Pets, decoys, assistants, officers and doubles never become extra contestants.

### Character identities

| Hero | What the player is trying to do | What an opponent can read or exploit |
| --- | --- | --- |
| Dylan J | Close a gap, turn a grounded hit into an aerial chase and use scenery to leave | Deny the approach with cover, contest the first strike, or save an air dash for the end of the link |
| Iggy | Control spacing with a wave and decoy, then move one exposed opponent across the arena | Break sight, move under cover or time a dodge with the landing after three heel clicks |
| Braeden | Make a chosen area expensive to occupy, then threaten two places at once | Step outside the visible clouds, change elevation or put cover between the fighter and the source |
| Dylan M | Delegate tasks, blink to control distance and take flight for a short attack window | Interrupt typing, knock out Codex before launch, break missile sightlines and watch both ends of the blink. |

Use the [full character sheet](docs/CHARACTERS.md) when changing the roster. It contains all sixteen playable basics, the four rookie basics, the twelve named powers and their levels.

## 2. Combat and counterplay

### Decide what actually connected

A press starts an action only when the fighter can perform it. Check the resource, state and target again when a buffered action activates. A failed target check before activation should not consume the meter. An opponent who evades a committed action has earned the miss. Iggy's ultimate is a useful reference for that distinction.

A basic move has a duration, reach, shape, shape parameter, damage and contact limb. In [melee.gd](game/melee.gd), reach measures to the far edge of the shape. An arc uses a half-angle, a line uses a half-width and a circle uses a radius. A forward burst is centered at `reach − radius`. Its marker and its collision need the same offset.

The normal attack goes through these steps.

1. Reserve stamina and show the windup. Track the aim while the attack is still winding up.
2. At the release point, test the actual body against the shape, height limits and cover. A grazing overlap can count even when the rival's center lies outside the shape. A traveling throw must still make the journey.
3. Resolve defense, damage, credit, charge and hit reactions. A blocked hit can chip health without starting a confirmed combo. A parry cancels a guardable hit and punishes the attacker.
4. Show the actual outcome. Use the existing range labels, pet marker, health trail, hit numbers and reaction effects. The player should be able to tell whether a miss came from range, aim, height, cover or defense.
5. Recover, accept a valid queued action or release control. Remove any stale target, cue, held input or pending action after cancellation.

Use [rival.gd](game/rival.gd) for action state, [target_read.gd](game/target_read.gd) for player feedback and [toss.gd](game/toss.gd) for the traveling finisher. A longer-looking limb, a new particle effect or a wider camera does not change the attack's range.

### Keep a real escape

An attacker owns an animation sequence. Each defender owns a separate [hit chain](game/hit_chain.gd). Only a qualifying contact can refresh the defender's response window. The current attacker can spend one manual damaging power extension. A third fighter can damage the defender without taking over that window. Automatic helpers, pets and repeated cloud ticks cannot keep the chain open.

Cut & Paste can hit a rival at both ends of a short blink. Count at most one contact toward the chain for that rival. Quick Hacks, Overdrive missiles, grabs and Prompt Engineering grant no extensions.

**[Quick Hacks](docs/CHARACTERS.md#quick-hacks)** gives Dylan 4 s to choose an effect while moving. F / RB locks onto the nearest visible rival within 38 m, excluding summons. Siphon steals up to 12 / 15 / 18 HP, capped by damage dealt. Corrupt deals six hits of 6 / 7 / 8 damage at one-second intervals, starting after 1 s. Crash deals 24 / 28 / 32 damage immediately. Choose with 1, 2 or 3 on the keyboard or left, up or right on the D-pad. Esc / B cancels. The 18 s cooldown starts when Dylan chooses a hack.

**[Codex Overdrive](docs/CHARACTERS.md#codex-overdrive)** uses the full ultimate meter. With Codex free, R / LT assembles the suit over 1.5 s. The flight clock starts after assembly, giving 12 s of control at every rank. The suit grants 30 / 36 / 42 temporary HP and 35% stronger basics. W follows the camera in three dimensions, S reverses and strafing holds altitude. Release movement to hover. Space climbs, Ctrl descends and Shift boosts.

During flight, E / controller X grabs one visible rival within 4.5 m. A dodge or a guard facing Dylan can stop the grab. Press again to release the rival into a normal fall, with 1.5 s of protection against a repeat grab. A hit that interrupts the pilot, an obstruction that separates them or the end of flight also releases the rider. Both capsules respect the play area. Blink becomes available again after release.

F still opens Quick Hacks. Each additional R press can fire a volley of three homing missiles at the nearest visible rival within 38 m, excluding summons. Each hit deals 6 base damage. A missing target costs no volley. Allow three volleys at least 1.6 s apart. After the 0.45 s shutdown, remaining overhealth expires and the ultimate meter can build again.

The finisher closes the link. Release briefly protects the defender against being locked into another chain. The defender can still take damage during that protection. Airborne follow-ups require real contact and still respect floors, walls and ceilings.

**Current Standard tuning**

| Measurement | Baseline | Why it matters |
| --- | ---: | --- |
| Stamina required to open | 17 | Pays for the first two attacks at 8 and 9 stamina |
| Third and fourth attack costs | 11 and 15 | A full sequence costs 43 before recovery |
| Basic release | 46% of the beat | Synchronizes the windup with contact or projectile launch |
| Earliest queued power on beats 1–3 | 62% of the beat | Contact precedes the transition. The fourth beat finishes recovery first. |
| Initial response window / total budget | 0.53 s / 1.60 s | Limits how long successive basic contacts can deny a response |
| One qualifying extension | +0.50 s to the budget | Allows a manual follow-up without unlimited resets |
| Finisher lock / protection after release | Up to 0.16 s / 0.30 s | Separates one confirmed sequence from the next |
| Frontal perfect parry | First 0.21 s of guard | Rewards timing. Holding longer spends stamina on blocks. |

**A reproducible balance example.** In [the timing trials](tools/combo_timing.gd), Dylan J grapples, lands Iron Jab, launches with Leg Day and follows with DB Cross and Power Hook. Those four contacts deal 11 + 30 + 14 + 16 = **71** before gear. The grapple itself does no damage. Squat Toss can raise the total to 96. On Standard, a defender who air-dashes at the first opportunity escapes the last 25. The scripted 30, 60 and 120 Hz dodge trials reproduce that escape. A change that makes all 96 unavoidable has changed the opponent's options even if every damage number stayed the same.

Quick and Long are comparison settings in Combo Lab. Returning to an ordinary match restores Standard. Wall bounce and timed relaunch in [the earlier lab notes](COMBOS.md) remain experiments on paper.

## 3. Movement, camera and space

Movement gives the player three ways to handle pressure. Close distance to contest a move, change height to alter the angle, or leave and recover. Ground movement, aerial actions and defense draw on the same stamina economy. A dash cannot become an unlimited source of airtime.

- A normal roll costs 22 stamina. An air dash costs 18 and has one use before a grounded reset. A normal jump costs 9. The first avoided hit during a dodge pays a reward once.
- **Double Jump** gives Dylan J one free midair jump between landings, independent of his air dash. A fresh press of Jump triggers the flip unless Dylan can mantle. The flip deals no damage and grants no invulnerability.
- Only manually controlled players initiate mantles. A mantle needs a reachable lip, headroom and a clear path for the fighter's actual capsule. Test the top and both sides of an obstruction. A pose that clears the edge while the body clips the roof is a failed route.
- Web Swing attaches to a valid point on scenery. A grapple tracks a qualified rival. Keep target selection, camera marks, line of sight and release behavior consistent. Releasing the button during pause or an upgrade must not leave a pending cast.
- Dylan J can perform a trick on a high web release. The pose and speech bubble leave his trajectory, resources and controls unchanged. His next action interrupts the trick.
- Dylan M’s Cut & Paste uses the movement direction held when Q is pressed. With no movement input he blinks backward. Test forward, reverse and diagonal movement on open ground and near cover. Queue Q during a basic, release movement before the blink fires and verify that Dylan keeps the original direction. At levels 1–3, travel reaches 14 / 17 / 20 m and each endpoint has a 4 / 4.5 / 5 m damage radius.
- A hit or interruption can occur during a traversal action. Exercise cancellation, landing and an immediate second input. Check a low ceiling, a sloped surface and an open street.
- Camera and effects can change to improve visibility. Keep the player, threat, intended target and escape direction legible. Compare first-person, chase camera, close interiors and the ordinary fighting distance.

[Traversal](game/mantle.gd), [swing movement](game/web_swing.gd), [rival grapple](game/dylan_combat.gd) and [the player camera](game/main.gd) share the same world geometry.

## 4. The round and its economy

**Win by being the last roster fighter alive.** Damage, assists, distance traveled, objectives and eliminations tell the story of a match. They never override survival order. A player can win without eliminating anyone. A surviving pet or summoned officer cannot keep a defeated player in contention.

### LAN play

Everyone in the room uses the same build. Guests discover nearby rooms or connect by IP to a host reachable over UDP 28404. No relay sits between them. Each computer has independent controls, aim, camera and feedback. The host plays and resolves combat, including Quick Hacks, flight, grabs, drops, missile locks and overhealth.

Everyone uses Standard timing and starts with level 1 powers. With no chapter cards available, Dylan M’s Quick Hacks reach level 2 after 50 s and level 3 after 100 s. A rematch resets them to level 1. An effect such as Iggy’s decoy can still fool a player, but it never adds a competitor.

When all connected players are ready and loaded, a three-second countdown starts. If selected, Dylan J rides up inside the outhouse. **GO** starts the fight for every other participant. Only Dylan J is protected while he plays The Big Push. Three releases in the green or a 12-second timeout start his 1.28-second exit. The challenge also runs when practicing as Dylan J. If nobody chose him, the outhouse never appears.

In a match, the first 40 seconds are safe citywide. A single ring closes toward the path south of the fountain by 4:30. Hold Tab or View to see live rivals, landmarks and supplies, including while spectating. A green pickup restores up to 15 HP and a gold pickup grants up to 20 ultimate charge. Each returns after 35 seconds. The fight continues after the host’s elimination if multiple players remain. A simultaneous elimination with no survivors is a draw. Everyone must vote to restart. Practice has no winner or closing ring. See [LAN match rules](docs/MATCH_RULES.md#lan-play) and [regression checks](README.md#lan-regression-checks).

### Solo progression

| Part of the round | Decision for the player | Design consequence |
| --- | --- | --- |
| Roster and opening | Pick a kit and learn the starting location | Dylan J’s match starts at street level while he’s still in the outhouse. Rivals can take loot while he plays The Big Push. Finishing or skipping early gets him into the fight sooner. |
| First chest | Spend time upgrading now or move immediately | The chest the camera initially faces contains a chapter item. It gets a brief reservation on inspection. |
| Early routes | Look for equipment, check in or contest the Cambridge party | The event creates a reason to cross the map. Ordinary movement must still reach objectives. |
| Contraction | Fight, detour for healing or rotate inside the circle | Gold objectives reward a check-in. The circle and the Registrar apply different kinds of pressure. |
| Final chapter | Use cover, height, stamina and remaining gear to survive | The zone keeps contracting in overtime. A clock expiring cannot award the win to a damage leader. |
| Results and retry | Review the run and try another route | Reuse the city and fighter bodies. Reset the round's resources, effects and actions. |

The scheduled phases are **Bibber → Villa → Cambridge → Final Chapter**. Their current durations add up to 315 seconds. A match can finish early or continue into overtime. See [phases and hazards](docs/MATCH_RULES.md#phases-objectives-and-hazards) for destinations, circle radii, check-in distances, fines and event clocks.

### What a pickup can change

- **Chapters** improve an existing power. All three slots begin at level 1 and cap at level 3. That leaves six possible upgrades for one named fighter. One collectible raises one eligible slot by one level. Show the current and next values, including units, from the data used at runtime.
- **Active equipment** occupies one shared slot. Replacing an active leaves the old item behind. **Pets** also use one slot and have their own attack areas. **Passives** can coexist once per distinct item.
- **Healing** uses a separate stack per item. A partial pickup leaves the remainder on the ground. A consumed stack should advance selection to another usable inventory entry. Healing and damage readouts report what changed after applying caps.
- **Resource rewards** are deliberate. Count a fresh equipment bonus once, even when items are swapped repeatedly at the same spot. Do not let a summon inflate the elimination or hit statistics for the round.
- **Temporary effects** need an owner, start, end and cleanup. Define what happens when an actor dies, a target vanishes, a menu opens, a replacement is equipped or a round restarts.

The [match reference](docs/MATCH_RULES.md#loot-upgrades-and-inventory) distinguishes guaranteed deck entries from random rolls. Adding an item requires a source in the world, a category, a pickup decision, a readable effect and an end condition.

## 5. The world and opponents

**The town stays familiar.** Orange Circle anchors the street plan. Buildings, doors, landmarks, web anchors and the map must agree. Solo play reshuffles starting positions and pickups on retry. LAN keeps the four approaches to the fountain clear and repeatable. Learnable shortcuts and sightlines give value to practice and exploration.

- Make a new destination reachable on foot with all four characters. An optional roof or swing route can give one character an advantage. Verify a route back to the street, overhead space and a path for rivals.
- Check both the visible mesh and collision. Register a building's footprint for outdoor navigation and pickup exclusion. Place a door in a real opening, keep its approach clear and check every interior route from outside.
- Give bots a way to notice and respond to significant new mechanics. A lure needs eligible targets, a duration and a return to ordinary behavior. A new danger needs an avoidance or recovery path. Bots can have different reaction cadence and damage scaling. Compare a human playtest with autoplay.
- A temporary fighter needs a target and a rule for what happens when that target disappears. Use a distinct actor identity while any effect can still refer to it. Do not count decoys, pets, assistants or summons as survivors or objective participants.

### Which clocks keep running

| Context | What advances |
| --- | --- |
| The Big Push and Dylan J’s exit | The match runs from GO. Dylan counts as alive and stays untargetable until the exit ends. In solo, bots can take loot. In LAN, the other selected players can fight. |
| Solo play, expanded map or upgrade choice | The active encounter, including the storm, enemies, pickups, hazards and effect timers |
| Solo pause or focus loss | Pause stops match simulation. If focus is lost during The Big Push, pause takes effect after Dylan exits if the app is still in the background. |
| LAN options, expanded map, focus loss or spectating | The host keeps advancing the fight. Opening a local menu releases controls and grants no protection. |
| Hit pause | The affected fighter pauses part of its action. The rest of the encounter continues. Gear timers can still run. |
| Free walk | The player, rooms and camera update without a normal encounter. |
| Campus Tour | The player moves between preset views and lighting states. No round runs. |
| Combo Lab and Swing Practice | Both use live movement and combat without the ordinary round’s hazards or loot deck. Dylan M’s lab starts with full charge and one Protein Powder pickup for Seek. F opens Quick Hacks and R equips Overdrive. K cycles hack levels and P resets the attempt. |
| Results | Match simulation ends. A victory presentation can continue. |

## 6. Communication and visual identity

The chosen **Heroic** cast makes each silhouette readable at chase-camera distance. Dylan J has orange training gear and a broad upper body. Iggy has a blue jacket and microphone. Braeden has headphones, a fly print and a swarm. Dylan M has a laptop and two assistants. Preserve the prop handoffs, facial expressions and body proportions when polishing movement.

![Heroic portraits in character order](previews/portraits/Heroic-heads.jpg)

- Show the important decision before the effect resolves. Triple Twister marks a single rival and gives three audible and visible cues. The Registrar marks the ground before the fine. A pet previews its own contact area.
- Pair color with shape, label or motion. A player should be able to distinguish **OFF AIM**, **OUT OF RANGE**, **GUARD**, **DODGE**, **IMMUNE** and **PET ONLY** without memorizing the palette.
- Keep roster portraits, power descriptions, button glyphs and upgrade cards aligned with the current hero. Check keyboard, controller, a change of input device, a crowded fight and a large display.
- Time pose transitions to the action. The feet, prop, cue and contact should agree at normal speed. A presentation change should leave the simulation's release and recovery times intact unless timing itself is the design change.
- Preserve the game's campus humor and use short, direct prompts during action. The player should be able to act on the warning before it disappears.

## 7. Worked decisions for future changes

| Proposed work | How to handle it |
| --- | --- |
| Give a fighter a different airborne F animation | Fits the current layout. Preserve the F slot and existing landing behavior. Check interruption, movement and the pose at contact. |
| Add an airborne F variant with its own effect | Fits the layout if the context is clear and it uses the existing level choice. Define cooldown sharing, resource spending, counterplay and AI use. This is a gameplay change. |
| Give a pet a strike on the fourth beat | Fits the pet system. Predict its area independently, resolve it once and leave the defender's power extension untouched. |
| Increase a basic's reach | Tune the source row, then check preview, grazing contacts, gear scaling, elevation, obstacles, bot use and escape timing. Changing only the decal would mislead the player. |
| Let a player hold the upgrade screen to avoid the storm | Would change a live risk into a pause. Keep the encounter active under the current rules. |
| Add a second manual combo reset, carry levels across rounds or award points for killing a double | Each changes a core rule. Handle it as a deliberate redesign with revised examples and tests. |
| Add a fifth playable hero | The hero still needs four basics, two abilities and one ultimate. The roster, HUD, models, AI setup, LAN assignments, spawn positions, podium and tests currently assume four named characters. Design the revised roster composition explicitly. |

### A short design note for a new move

Before implementation, answer the questions that affect the requested change. A one-line animation adjustment usually needs only the affected pose and a way to verify it.

| Decision | What the next contributor needs |
| --- | --- |
| Purpose | Which character, slot and player decision change? Which existing action does it replace or extend? |
| Input | Which keyboard and controller commands trigger it? What happens on tap, hold, release, repeat, pause or a conflicting mode? |
| Space and timing | Where does it start? What marks the target? When is it committed? What can block, evade, cancel or interrupt it? |
| Cost and scaling | What is spent on success, rejection and a committed miss? What changes at levels 1, 2 and 3 or with gear? |
| Contact | Who can be hit, how often, from which direction and through which geometry? How does it affect the defender's chain? |
| Feedback | What does each side see and hear before, during and after the effect? How do the bot and HUD read it? |
| Lifecycle | What clears on knockout, retry, leaving practice, replacing gear or losing the target? |
| Evidence | Which test covers a success, a failed attempt, an interruption and a fresh round? What needs a rendered playtest? |

See [the test guide](README.md#testing) for commands and [the implementation map](README.md#runtime-map) for the files behind these decisions.
