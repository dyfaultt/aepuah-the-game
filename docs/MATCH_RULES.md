# Match rules

[Project guide](../README.md) · [Game design](../GAME_DESIGN.md) · [Character kits](CHARACTERS.md)

**Vibe Coder playtest** · AEPUAH! 0.16.1 baseline, solo and LAN for 1–4 players, Orange Circle, Heroic cast. Distances are in meters, times are in simulation seconds, and damage values are base amounts unless marked otherwise. When a change deliberately alters a rule, update the corresponding behavior, player-facing explanation and tests together.

[LAN play](#lan-play) · [Solo round flow](#round-flow-and-clocks) · [World](#fixed-world-and-changing-placements) · [Storm and objectives](#phases-objectives-and-hazards) · [Loot](#loot-upgrades-and-inventory) · [Healing](#healing) · [Scoring](#health-attribution-and-standings) · [Bots](#bot-behavior-and-temporary-fighters) · [Tests](#regression-checks-by-change)

## What decides a round

The last roster fighter alive wins in both modes. A player can win with zero eliminations. **LAN play** supports two to four human fighters. A host alone enters practice with no winner. **Play Solo** has one local player and 23 computer-controlled opponents. The table below describes the solo roster.

| Participant | Count | What counts toward the result |
| --- | ---: | --- |
| Named fighters | 4 | Dylan J, Iggy, Braeden and Dylan M appear once each. The chosen fighter belongs to the player. All four can earn chapter upgrades. |
| Rookies | 20 | Five groups of four visual variants fill the remaining roster slots. Each rookie competes independently, can use equipment and can win. Rookies have the shared basic combo and cannot spend chapter upgrades. |
| Officers and shadow doubles | Temporary | They have health, collision and attacks. They never earn a placement, drop loot, take objectives or contribute to the survivor count. |
| Pets, Iggy's echoes and Dylan M's helpers | Attachments or effects | These belong to a fighter. Claude and Codex remain visible and targetable during Overdrive. Knocking out either assistant leaves the survivor count unchanged and awards no elimination. |

Use `player` for the local fighter. In solo play, this is `fighters[0]`. `kind` selects a character or rookie model, `number` identifies an actor in this round, and the persistent pool slot identifies the reusable body. The three values can differ. For example, a solo Iggy has number 0 and kind 1. The live `fighters` array can grow beyond 24 when summons join. Count only living actors with an empty `summon_type` for standings.

Sources include [main.gd](../game/main.gd) (`start`, `tick`, `finalists`), [rival.gd](../game/rival.gd) (`setup`, `can_hit`, `die`) and [summons.gd](../game/summons.gd).

## LAN play

Use the [joining guide](JOIN.md) and [host instructions](../README.md#lan-play) with matching builds on the same network. The full-city playtest with Codex Overdrive uses protocol 7. The published `v0.16.1-lan.4` builds use protocol 4, the fountain arena and Dylan M’s earlier kit. Local room discovery uses UDP 28405. **Join by Address** connects directly to the host’s IP over UDP 28404. Each guest needs a route to the host. The game has no relay.

The host plays and resolves movement, combat, pickups, the ring and the result. Guests send movement and aim at 60 Hz. Discrete actions and prompt commands use reliable delivery. The text Dylan M types stays on the guest’s computer. The host sends 30 Hz snapshots plus critical updates. Guests smooth opponents using host timestamps. They preview up to six unacknowledged walking inputs with collision checks and a 0.95 m limit. The host confirms all hits, abilities and health changes.

All peers sort the selected fighters by hero kind. Each fighter’s `number` indexes the round’s `fighters` array. The local fighter is `lan_match.by_hero[kind]`. Unselected heroes have no entries.

1. **Lobby.** Each connected player takes a different hero. The host assigns a free hero when a preferred one is taken. Players can swap unlocked picks. Ready locks a fighter. Wait for friends before readying up. The last vote among the connected players starts loading. The host starts the three-second countdown when all connected players have loaded their first frame. A load wait over 45 seconds returns the group to the lobby. A host alone starts practice without bots, a closing ring or a win condition. Esc followed by C reopens the room.
2. **Opening.** Spawn only the selected fighters at their assigned positions. Dylan J starts at (0, 56), Iggy at (56, 0), Braeden at (0, −56) and Dylan M at (−56, 0), all facing the fountain. Each begins with 100 HP, 100 stamina, 30 ultimate charge and level 1 powers. The ordinary attack and defense rules apply. LAN omits rookies, gear, check-ins and the Registrar. The 22 green and 22 gold [supply pads](../game/lan_pickups.gd) give up to 15 HP and 20 ultimate charge respectively. The nearest eligible player within 1.65 m and in clear sight takes the pad. A full meter leaves its pad for someone else. Gold pads also stay available to others during an active ultimate. A spent pad returns after 35 seconds. Walk over a pad to claim it. Dylan M’s `seek` command only fetches inventory loot in solo play and Combo Lab.
3. **[The Big Push](../game/outhouse_intro.gd).** Only a selected Dylan J rides up inside the outhouse during the countdown. **GO** lets everyone else fight immediately. The clock runs during the challenge. Only Dylan J remains protected and unable to fight. Hold Space, Enter, left click or controller A, then release in the green three times. The bands match solo play at 43–71%, 59–82% and 71–90%. You cannot skip The Big Push in LAN. The third success or the automatic flush at 12 seconds starts a 1.28-second exit. Dylan joins the ongoing fight when the exit ends.
4. **Ring in matches with opponents.** The 274 m radius covers the entire town until 40 seconds. It reaches 156 m at 100 seconds, 82 m at 165 seconds, 32 m at 215 seconds and 0.35 m at 270 seconds. The center drifts from the fountain to (0, 7) between 165 and 215 seconds. Daylight fades to sunset between 100 and 215 seconds. Fines start at 3 HP every 1.55 seconds, rise to 5 HP at 100 seconds and 8 HP at 165 seconds, then reach 13 HP every 1.30 seconds at 215 seconds. From 270 seconds onward, the ring holds and fines deal 24 HP every 1.30 seconds until the fight ends.
5. **Survival.** Esc or losing focus releases local controls while the match continues. Eliminated players spectate and switch survivors with Space or controller A. Hold Tab or View to open the live map while playing or spectating. Even if the host is eliminated, its laptop runs the remaining fight. One survivor wins. Zero survivors after a simulation step means a draw. All screens show the result, KOs and damage.
6. **Rematch or exit.** Each player can cast or cancel a **Play Again** vote. Unanimous votes restart the round with the same picks, including the outhouse if Dylan J is present. The host can choose **Change Fighters** to reopen selection. A guest disconnect during play or results sends everyone else to the lobby and clears ready votes. The remaining players can start again immediately or let more people join. A host disconnect closes the room. There is no AI replacement.

**Dylan M online.** With Codex free, press **F / RB** for [Quick Hacks](CHARACTERS.md#quick-hacks) on the nearest visible rival within 38 m, excluding summons. Choose within 4 s. This also works in flight. A full ultimate meter and a free Codex let you suit up with **R / LT**. [Codex Overdrive](CHARACTERS.md#codex-overdrive) gives you 12 s of control after a 1.5 s assembly. The suit shuts down over 0.45 s and has no separate cooldown. Aim and hold **W** or push the left stick forward. Release movement to hover. Press **R / LT** again to fire a homing volley.

**Carrying a rival.** Press **E / controller X** to grab a visible opponent within 4.5 m. The host favors nearby rivals in front of you and checks eligibility again on the press. A frontal guard, dodge or cover can foil the grab. A passenger cannot move or cast. Press **E / controller X** again to drop them before blinking with **Q**. A broken sightline, interruption, loss of pilot input or the end of flight can also release them. A released rival gets 1.5 s of protection against another grab. The host resolves both bodies’ movement, collision and damage. Guests display the host’s grab target and passenger. The roster shows remaining overhealth above Dylan’s HP.

Without chapter cards, Dylan M’s Quick Hacks reach level 2 after 50 s and level 3 after 100 s. Each rematch resets them to level 1. Other powers remain at level 1. Overdrive always gives 12 s of flight and 30 overhealth.

See [grab rules](../game/airlift.gd), [suit synchronization](../game/vibe_replica.gd), [session and votes](../game/lan_session.gd), [match simulation](../game/lan_match.gd), [controls](../game/lan_input.gd), [guest updates](../game/lan_replica.gd) and [results](../game/lan_overlay.gd).

## Round flow and clocks

The remaining round, placement, objective, loot and bot rules describe **Play Solo**.

1. **Roster.** Choose a hero. A normal start resets the round, assigns opponents, places all 24 fighters, deals loot and turns the camera toward the opening chest.
2. **Lift and countdown.** The model rides the 34 m lift while its collision body waits at spawn. Dylan J’s countdown runs over the final five seconds of the eight-second ascent. Reaching the street or skipping the lift starts his match immediately at **GO** in `stall` mode. The other three heroes count down for five seconds after riding or skipping the lift.
3. **[The Big Push](../game/outhouse_intro.gd).** Dylan J has 12 seconds to release three times in the green. Hold Space, Enter, left click or controller A to build pressure. The target bands are 43–71%, 59–82% and 71–90%. A miss preserves earlier successes. Success, timeout and skip (Tab, Esc, controller B or Start, or the Skip button) all trigger a 1.28 s exit. If the app loses focus, pressure drops. If it’s still in the background when Dylan steps out, the local game pauses.
4. **Live play.** The match clock, storm, bots and loot advance throughout `stall`, including the exit. Dylan counts as alive, stays untargetable and can only use the outhouse controls. Stepping out hands control directly to `game` without a second countdown or reset. In `game` and `upgrade`, reading the map and choosing a card leave the player vulnerable. Focus loss during either mode invokes pause. Pausing stops match simulation, including consumable and flight timers.
5. **Result.** A human elimination ends normal play immediately after that simulation step. Place equals the remaining roster count plus one on defeat. A win requires the player to be alive and triggers the three-person podium. Retry starts a fresh round. Returning to the roster clears the previous encounter.

The normal physics step updates rooms, reads movement, runs phase events and the Registrar, advances fighters, processes summon arrivals and removals, counts survivors, rechecks an open upgrade and resolves the camera and result. Queue new summons through [summons.gd](../game/summons.gd) so they join after the current fighter iteration. A fighter's brief hit pause leaves gear timers running. A menu pause stops the simulation for everyone.

The exceptional modes have separate entry points in [main.gd](../game/main.gd). Preserve their differences when changing the main match.

| Mode | Behavior to preserve |
| --- | --- |
| [Campus Tour](../game/locations/tour.gd) | Fifteen stops, three views each, optional dusk, no active match. |
| Free walk | One player on the south walk of Plaza Park, first-person view initially, ordinary movement, doors and map, no normal encounter or match clock. |
| [Swing Practice](../game/swing_practice.gd) | Dylan J starts on Chapman Grand. The Iggy training partner returns after at least 2.25 seconds once the player moves clear of the respawn point. Practice replenishes web starts between swings. |
| [Combo Lab](../game/combo_practice.gd) | Two fighters, no storm or random loot. Dylan M starts with 100 charge and a single Protein Powder pickup for Seek. Press F to choose a hack or R to equip Overdrive. K cycles Quick Hacks levels and resets the trial. P resets the attempt. Controller X also resets outside Overdrive and grabs or drops a rival during flight. A knockout restarts the trial after 2.3 seconds. Leaving restores Standard timing. |
| `--verify` | Seeded autoplay cycles through the four heroes and skips the lift. It follows each round to the last survivor even if the selected fighter dies early. |
| `--survey` | The capture harness steps the game explicitly. To test whether pause really stops the clock, exercise `_physics_process` as [loot_test.gd](../tools/loot_test.gd) does. |

The opening sequence lives in [intro.gd](../game/intro.gd) and [launch_lift.gd](../game/launch_lift.gd). The victory presentation uses [podium.gd](../game/podium.gd).

## Fixed world and changing placements

The playable square is 384 × 384 m. Map coordinates are world **(X, Z)**, with positive X east, positive Z south and Y up. The fountain is at (0, 0). The campus offset is (0, −94). Use the registered transforms for locations and their cameras. A tour camera's local coordinates can be far from its final position.

- [neighborhood.gd](../game/neighborhood.gd) owns plan `160714`, streets, lots and landmark frontages. [campus.gd](../game/campus.gd) builds the world, collision, site transforms and traversal anchors. The current road network has 63 rectangles including outer routes. The [map](../game/neighborhood_map.gd) bakes static geometry once per layout ID and overlays changing positions and zone information.
- The first build supplies static surfaces, doors and a 1 m navigation grid. Retry reuses that city. [rooms.gd](../game/world/rooms.gd) closes doors, resets focus and hides pooled local lights. The game also reuses the 24 bodies, rigs and colliders. Clear inventory, levels, active effects, targets, contributor history, timers and transient controls before their next round.
- [round_layout.gd](../game/round_layout.gd) chooses and shuffles spread-out street starts. It checks scenery clearance, keeps the central plaza clear of ordinary pickups and reserves positions before they are used. The location tests expect at least 34 m between starts. Reserved pickups stay off traffic lanes, at least 6 m from entries and 11 m from one another. Dropped items have separate spacing rules.
- After a geometry change, check the visible floor, physical collisions, roof access, nearby doors, bot routing, map, spawn clearance, check-in access and lines of sight. A clear camera angle alone cannot establish that a route is playable.

## Phases, objectives and hazards

The match opens with a **274 m radius** centered on the fountain. The four scheduled phases take **315 seconds (5 min 15 s)** if everyone keeps fighting. Survival can end a match earlier. Phase four can continue into overtime.

| Phase | Scheduled duration | Check-in (X, Z) | Radius at phase end | Outside fine |
| --- | ---: | --- | ---: | --- |
| Rush at Bibber | 87 s | (75, 98) | 156 m | 3 HP every 1.55 s |
| Brotherhood at Villa | 82 s | (93, −127) | 119 m | 5 HP every 1.55 s |
| Cleanup at Cambridge | 86 s | (148, −39) | 82 m | 8 HP every 1.55 s |
| Final Chapter | 60 s | (0, −105) | 2 m | 13 HP every 1.30 s |
| Overtime | Until resolution | Same final objective | Shrinks by 0.29 m/s to 0.12 m | 24 HP every 1.30 s |

**Check-ins.** Each roster fighter can earn one per phase. The player must come within 8 m horizontally, a bot within 9 m. Award up to 15 HP and 28 base ultimate charge. Normal caps and charge rules apply. A full-health check-in still counts. The marker is optional, and skipping it carries no separate penalty.

**Safe zone.** For the first three phases, the layout computes a center that leaves the check-in at least 16 m inside the final radius. The last center equals the final check-in. The center eases into place by 94% of each phase. Radius contraction begins after 8% of the phase. The outside test uses horizontal distance, so altitude cannot evade the storm. Being inside resets the next fine timer to 0.25 seconds. A dodge, invulnerability or Shrooms immunity can prevent a fine.

**Cambridge party.** Just after 16 seconds in phase one, two premium chests appear at Cambridge and the party marker turns on. The marker and lights end with phase one. Unclaimed chests remain. The “3X LOOT” announcement describes the extra caches around the property.

**Registrar.** From 32 seconds onward, the Registrar follows the nearest active roster fighter. Within 9 m and after its cooldown, it marks a fixed point for 1.58 seconds. At impact, active roster fighters within 3.6 m of the point and below world Y = 1 risk a 10 HP fine. Move out, jump high enough or time a dodge. The initial cooldown is 3 seconds and subsequent cooldowns are 6.8 seconds. Fines bypass guard and have no attacking fighter.

**Lighting.** The normal day-to-dusk transition runs from 80 to 248 seconds. Free walk and the tour have manual toggles.

Look in [main.gd](../game/main.gd) for `setup_paths`, `events`, `auto_outside` and `office_hours`, [round_layout.gd](../game/round_layout.gd) for the stops and [rival.gd](../game/rival.gd) for `advance` and `fined`.

## Loot, upgrades and inventory

### What appears

The layout aims for **45 sealed opening chests**. [locations_test.gd](../tools/locations_test.gd) accepts 28–45 before triggering the party and requires exactly two additional caches. A log reporting 47 includes those two. Start with a shuffled deck containing all nine equipment types and all nine chapter items. Reserve one chapter item for the first chest the camera faces. The layout prefers a clear sightline and can choose a farther chest over an obstructed one.

For extra random slots, roll a chapter item with probability **38%**. Otherwise choose equipment using the conditional odds below. Ordinary opening positions get a 16% premium roll, which affects randomly filled slots. Predetermined deck entries keep their assigned item.

| Equipment roll | Rare | Epic | Legendary |
| --- | ---: | ---: | ---: |
| Ordinary | 60% | 30% | 10% |
| Premium | 0% | 70% | 30% |

Eliminated nonhuman roster fighters may leave a **revealed loose item** in a clear spot at least 6 m from other unused pickups. Preference goes to the active item, then pet, then first passive, then a random roll. Salvage adds no sealed chest. Practice skips it.

### How a claim works

1. Find the nearest eligible pickup strictly within **2.72 m** in 3D with clear sight. Opening a sealed chest reveals it and counts one chest opened. Only the claim grants the item. A human opening a useful item gets a four-second inspection reservation against bots.
2. Taking a chapter collectible opens three live upgrade cards. A successful choice raises exactly one ability or ultimate by one level, from 1 to a maximum of 3. A fully upgraded hero has spent six upgrades. A capped choice cannot consume an item. Rookies cannot upgrade. Eligible hero bots choose a random uncapped slot.
3. The open picker reserves its item while the player remains active, near and in sight. Movement, guard and dodge still work. Clicking a card cannot start a basic attack. Power shortcuts select a card without casting. Cancel, move away, lose sight or die to release the item without spending it.
4. A fighter can hold one active item, one pet, each distinct passive once, and a separate stack of each healing item. Swapping an active item or pet leaves the old one available at the pickup. A used spot cannot pay out another fresh-equipment bonus through swaps.

**Dylan M’s courier.** Type `seek` to fetch the nearest visible, eligible, unreserved pickup within 90 m. A free assistant flies out at up to 36 m/s. A rival can still claim the pickup before the courier arrives. The courier opens any sealed chest and carries the loot back in view at up to 14 m/s. While in transit, the item is unavailable. If the courier is knocked out or the route becomes blocked, the item becomes available again at its source. A completed delivery leaves the item beside Dylan with a 3 s reservation. Press **E** outside Overdrive to take it. Normal inventory limits, swaps, upgrade choices and one-time bonuses still apply.

For each fresh **equipment** claim, refill stamina, subtract four seconds from both ordinary ability cooldowns down to zero, and apply a 20% outgoing damage bonus. Rarity determines the base charge award and new bonus timer. The timer is assigned again on a new claim. Chapter items and medicine do not grant this bonus.

| Rarity | Base charge | Bonus duration |
| --- | ---: | ---: |
| Rare | 20 | 7 s |
| Epic | 28 | 10 s |
| Legendary | 38 | 14 s |

See [loot.gd](../game/loot.gd) for the catalogue, [main.gd](../game/main.gd) for `collect`, `choose` and `claim`, [gear.gd](../game/gear.gd) for eligibility and [powers.gd](../game/powers.gd) for upgrade card values.

### Equipment effects

| Item | Slot and rarity | Current rule |
| --- | --- | --- |
| Superman's Cape | Active, legendary | Steer flight with movement and aim. Activate again to dive. Natural or forced touchdown gives one expanding 7.5 m, 42-damage wave and an 11 s cooldown. |
| Homelander Cape | Active, legendary | Rise for 0.70 s, aim six possible 7.5-damage pulses over 2.4 s at up to 32 m, then descend. The 9 s cooldown starts at landing. Human targeting checks the camera and eye paths. |
| Charles's Harddrive | Active, legendary | Aim at a visible roster rival within 36 m. Successful dispatch creates two officers and starts a 120 s cooldown. An invalid mark spends nothing. |
| Fogel's Stick | Passive, epic | Applies a 1.30 reach multiplier to attacks and effects that use `gear.reach()`, including pet zones, landing waves and beams. The Harddrive uses its own fixed range. |
| Dolphins Jersey | Passive, epic | Adds 30% times the fraction of health missing to the damage multiplier. Half health yields +15%. |
| Slightly Less Cheesy Pizza | Passive, rare | Each damaging hit has a 10% chance to obscure the opponent's screen or limit bot detection for 1.35 s. A parry deals zero and cannot trigger it. |
| Kiara | Pet, epic | Circular leap. Equipping the slam cape also enables frost breath while the cape is folded. Frost deals 5 base damage and freezes a surviving damaged rival for 0.94 s. |
| Leia | Pet, rare | Square swipe. |
| PUAH Shark | Pet, rare | Circular lunge. |

The pet previews its own area, follows the fighter through windup, then commits to a fixed spot at release. Contact occurs 0.133 s later. Normal pet hits deal 4 base damage, or 7 on the finisher. The pet can connect when the fighter misses. Check height and cover for the pet separately. A pet acquired mid-strike waits until the next telegraphed attack.

Source details live in [flight.gd](../game/flight.gd), [companion.gd](../game/companion.gd), [summons.gd](../game/summons.gd) and [gear.gd](../game/gear.gd).

### Healing

The separate **57-pad** deck places medicine in plain sight. Taking a stack selects it. A partial claim leaves the remainder. Full stacks leave the pickup in the world. Using the last item selects the next available type.

| Item | Pads | Carry limit | Effect per use |
| --- | ---: | ---: | --- |
| Pupperonies | 32 pairs | 4 | Restore up to 15 HP. Each pad holds two uses. |
| Joint | 16 | 2 | Restore 1 HP every 0.5 s for 60 s, up to 100 HP even with a boosted maximum. Two independent effects can run together. Time at full HP still counts. |
| Protein Powder | 8 | 1 | Restore to the current maximum HP. |
| Shrooms | 1 | 1 | Restore to the current maximum and grant 5 s immunity to attacks and fines, then resolve one outcome. |

Pupperonies and Protein Powder remain in inventory at full HP. A third concurrent Joint cannot be consumed. Shrooms cannot be used during an active trip or nightmare.

- **80% ordinary.** Immunity ends with no further effect.
- **10% good trip.** Add 0.10 to the round's stat multiplier and grant 10 HP and stamina. The new multiplier affects maximum HP and stamina, stamina recovery, movement, damage, charge gain and ordinary ability recharge.
- **10% bad trip.** Double the next damaging hit within 10 s. A miss or parry preserves that opportunity. A shadow double attacks its original for up to 18 s. A finishing blow on the human by their own shadow produces **Ego Death**.

## Health, attribution and standings

Each fighter starts with **100 HP and 100 stamina**. The human starts with 30 ultimate charge. Bot starts range from 0 to 25. Charge caps at 100 and stops accumulating during an active ultimate. A normal ground sprint drains 10 stamina per second. Base recovery is 21 per second when eligible. Holding guard, dodging and the early part of attack recovery prevent ordinary regeneration.

Use [rival.gd](../game/rival.gd) for `take`, `restore`, `fined` and `die`. Keep the following distinctions when adding an effect.

- Damage and healing statistics count actual HP changes. Hitting an opponent with 3 HP for 40 records 3 damage. Healing 95 HP to a maximum of 100 records 5 healing. [Health feedback](../game/health_feedback.gd) and [floating values](../game/damage_bursts.gd) use the same loss.
- Ordinary hit charge uses the post-modifier damage value before the remaining-HP cap. The source gains 0.82 times damage, the receiver 0.35 times damage. An effective dodge earns 10 charge and 19 stamina once per dodge. A perfect parry earns 14 charge. A credited human elimination grants 18 charge. Fines have a separate damage path.
- Officer damage and kills against roster fighters credit the summoner. A shadow cannot score a roster kill for its owner. Damaging a temporary fighter gives no roster damage, hit, elimination or assist credit.
- A different roster contributor earns an assist if their most recent damaging hit on the victim came within **12 seconds** of death. A fine can eliminate without a killer while still leaving eligible assists. Track contributors by actor and timestamp, then clear them on reuse.
- The podium ranks by survival order, with the winner first, then the last two eliminated. It tracks horizontal distance, survival time, actual damage and healing, opened chests, upgrades and check-ins separately. A high damage total cannot change placement.

## Bot behavior and temporary fighters

Ordinary bots reevaluate goals every 0.115–0.205 s. They begin near their own lift and drift toward separate points inside the shrinking circle. [main.gd](../game/main.gd) splits that logic across `patrol`, `think`, `duel`, `steer` and `route_direction`.

- Sight and distance influence target choice. Base search distances by phase are 8, 10, 12 and 19 m, plus the actor number modulo three. Storm urgency, low health, nearby loot and Iggy's decoy can change the goal. Bots close in during the final seconds.
- Bots normally leave medicine until at or below 75% health and carry one healing stack at a time. They try a selected heal below 47% health. They replace equipped items only for a higher rarity and respect the player's inspection reservation.
- Bots share one new path search per simulation step. They reuse paths, check both sides before cutting a corner and separate near other active fighters. The navigation grid expands scenery footprints by 0.64 m and disallows diagonals past obstructions.
- Bot Dylan M favors Crash to finish a low-health rival, Siphon when his own health is low and Corrupt otherwise. Only human players type Prompt Engineering commands. During Overdrive, bot Dylan M fires volleys automatically when a target comes into range.
- Bot attacks against the live human use a 0.82 damage multiplier. Other bot attacks use 0.34, 0.40, 0.61 and 0.96 by phase. Autoplay uses phase scaling for everyone. Test a real human-versus-bot interaction before drawing balance conclusions from autoplay.
- Officers pursue only the original marked rival until defeated or that rival dies. Other fighters can attack them except the summoner. A shadow and its original can attack one another. Summons bypass loot, check-ins, decoys, fines and the ordinary goal selection, while sharing rookie movement and combat.

## Regression checks by change

Run from the repository root using Godot 4.5.1. Start with a clean import when assets or scripts change. The example exercises the live picker and inventory.

```sh
godot --headless --path game --import
godot --headless --path game --fixed-fps 60 --script ../tools/loot_test.gd
```

Read the final check line for `failed []` and inspect the log for script errors. The individual scripts below follow the same invocation pattern. For a full simulation, use `godot --headless --path game --fixed-fps 60 --quit-after 95000 -- --verify` and look for `ALL FOUR MATCHES COMPLETE`.

For multiplayer changes, run [the LAN test script](../tools/test-lan.sh) from the repository root on macOS. It checks [room discovery](../tools/lan_discovery_test.gd), [assignment, votes and disconnects](../tools/lan_session_test.gd), [camera and input handling](../tools/lan_input_test.gd), [guest motion](../tools/lan_motion_test.gd), [graphics settings](../tools/lan_video_test.gd), [map controls](../tools/lan_map_test.gd), [supply pads](../tools/lan_pickups_test.gd) and [one through four participants and rematches](../tools/lan_match_test.gd). Set `OVERDRIVE_TEST=1` for a separate four-process test of Dylan M’s ultimate, steering, grab, drop, missile volley and Quick Hacks both in flight and after landing. Follow the [LAN regression guide](../README.md#lan-regression-checks) for packaged and physical laptop checks.

| Changed behavior | Useful checks |
| --- | --- |
| Map, placements, reset and collision | [Locations](../tools/locations_test.gd), [surfaces](../tools/surfaces_test.gd), [traversal](../tools/traversal_test.gd) |
| Loot and level selection | [Loot](../tools/loot_test.gd), [chapter input](../tools/chapter_input_test.gd), [upgrades](../tools/upgrades_test.gd) |
| HP, healing, immunity and outcomes | [Health](../tools/health_test.gd), [healing](../tools/healing_test.gd), [trips](../tools/trip_test.gd) |
| Dylan M’s prompts, hacks and flight | [Controls](../tools/vibe_test.gd), [powers](../tools/vibe_powers_test.gd), [grab and drop](../tools/airlift_test.gd) |
| Active gear, pets, temporary fighters | [Flight](../tools/flight_test.gd), [pets](../tools/pet_test.gd), [summons](../tools/summons_test.gd) |
| Results, stats, replay, inputs | [Standings](../tools/standings_test.gd), [four-character playtest](../tools/playtest.gd) |
