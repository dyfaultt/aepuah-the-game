# Playable characters and combat

[Project guide](../README.md) · [Game design](../GAME_DESIGN.md) · [Match rules](MATCH_RULES.md)

**AEPUAH! · Vibe Coder playtest on the 0.16.1 baseline · Heroic cast**

**Jump to** [Basic attacks](#basic-attacks) · [Abilities and ultimates](#abilities-and-ultimates) · [Defense](#defense-charge-and-damage) · [Combo limits](#what-keeps-a-combo-fair) · [Test a change](#reproduce-and-extend)

Every playable fighter has **four basic attacks in an ordered sequence, two abilities and one ultimate**. The player uses one attack button to advance through the sequence. An ability can have different outcomes on the ground and in the air. Both outcomes belong to the same slot.

![Dylan J, Iggy, Braeden and Dylan M in roster order](../previews/portraits/Heroic-lineup.jpg)

## What counts as a move

| Action | Mouse and keyboard | Controller | Contract |
| --- | --- | --- | --- |
| Basic attacks 1–4 | Left click | RT | Tap for the first two beats. Press again during the sequence or hold to continue. Beat four finishes the sequence. |
| First ability | Q | LB | Slot 0. Dylan J distinguishes a tap on a rival from a hold on scenery. |
| Second ability | F | RB | Slot 1. Dylan J checks whether he is grounded. Dylan M opens Quick Hacks. During Overdrive this input fires a homing volley. |
| Dylan M’s passive | X, then a command and Enter | Keyboard required | Prompt Engineering assigns one task at a time to a free assistant. The `flight` command equips the suit and has its own cooldown. |
| Ultimate | R | LT | Slot 2. Requires a full meter and no active ultimate. |
| Guard and parry | Hold right click | Hold Y | Shared defense. Face the incoming attack. |
| Dodge | Ctrl or double-tap Shift within 0.30 s | B | Roll on the ground or dash once before landing. |
| Jump or climb | Space | A | Hold or press again near a ledge to mantle. In open air, press again for Dylan J’s Double Jump. |

An equipped item, a pet strike, a second effect from an ability and a contextual follow-up do not add slots. A combo can register more than four hits because an ability can land between basic attacks. Rookies use a shared four-beat sequence and cannot cast or upgrade named powers. Named bots share kit data with the player. Their decision logic selects a subset of the available actions. For example, bot Dylan J uses Leg Day and Beast Mode and does not request Web Swing or grapple.

The numbered roster choices 1–4 map to `kind` values 0–3. Keep the same order across [input and AI](../game/main.gd), [fighter state](../game/rival.gd), [HUD](../game/hud.gd), [character assets](../heroic/README.md) and the tables below. The player is fighter number 0 regardless of which character they pick.

## Basic attacks

These are the base player values in [`melee.gd`](../game/melee.gd). Duration covers a full beat. Reach measures to the **far edge**. Arc angles are half-angles, line widths are half-widths and circle sizes are radii. A circle’s center sits `reach − radius` meters forward. For example, Deploy centers 3.63 m ahead, while Curtain Call centers on Iggy.

| Fighter | Beat | Move | Duration (s) | Damage | Reach (m) | Shape |
| --- | ---: | --- | ---: | ---: | ---: | --- |
| Dylan J | 1 | Iron Jab | 0.36 | 11 | 1.88 | Arc 43° |
| Dylan J | 2 | DB Cross | 0.41 | 14 | 2.70 | Line 0.71 m |
| Dylan J | 3 | Power Hook | 0.46 | 16 | 2.21 | Arc 84° |
| Dylan J | 4 | Squat Toss | 0.84 | 25 | 8.20 | Line 1.12 m |
| Iggy | 1 | High Note | 0.35 | 10 | 3.90 | Line 0.63 m |
| Iggy | 2 | Mic Sweep | 0.43 | 12 | 2.67 | Arc 95° |
| Iggy | 3 | Two Step | 0.44 | 15 | 3.25 | Line 0.86 m |
| Iggy | 4 | Curtain Call | 0.65 | 23 | 3.80 | Circle 3.80 m |
| Braeden | 1 | Fly Swat | 0.38 | 12 | 1.80 | Arc 69° |
| Braeden | 2 | Funk Cloud | 0.41 | 12 | 2.53 | Circle 2.53 m |
| Braeden | 3 | Tilt Kick | 0.49 | 15 | 2.94 | Line 0.80 m |
| Braeden | 4 | Rage Quit | 0.68 | 25 | 4.75 | Circle 2.20 m |
| Dylan M | 1 | Input | 0.36 | 10 | 4.55 | Line 0.58 m |
| Dylan M | 2 | Output | 0.40 | 11 | 4.96 | Circle 2.03 m |
| Dylan M | 3 | Recompile | 0.46 | 15 | 6.20 | Line 0.81 m |
| Dylan M | 4 | Deploy | 0.63 | 22 | 6.55 | Circle 2.92 m |
| Rookie | 1 | Jab | 0.42 | 10 | 1.84 | Arc 37° |
| Rookie | 2 | Cross | 0.46 | 12 | 2.10 | Line 0.66 m |
| Rookie | 3 | Hook | 0.51 | 14 | 2.09 | Arc 54° |
| Rookie | 4 | Boot | 0.68 | 18 | 2.56 | Line 0.83 m |

### How a beat resolves

1. The opener needs at least 17 stamina. Beats spend **8, 9, 11 and 15** as they start. Each continuation checks its own cost. The third beat normally carries into the finisher even on a miss. A held button completes one sequence. Release and press again to open a new one.
2. The fighter shows the area and tracks aim through windup. At **46%** of the beat, the game tests hits or launches [Squat Toss](../game/toss.gd). That throw takes up to 0.43 s to travel, stops at scenery and can hit each rival in its path once.
3. Ordinary melee checks line of sight and overlap with a 0.34 m body radius. Targets can be up to 2.10 m higher, 1.65 m lower when the attacker is grounded or 2.85 m lower when airborne. The throw checks its own trajectory. [Target indicators](../game/target_read.gd) should predict the same geometry. A pet uses a [separate area](../game/companion.gd).
4. During a player attack, one pending power can activate after contact at **62%** of beats 1–3. Beat four must finish first. Recheck readiness and targeting before spending resources. A rejected cast leaves the normal continuation available. After a successful cast, queued beats resume when the action permits, with 0.30 s for a fresh follow-up. A swing must release first. A linked stomp waits another 7/60 s after landing.
5. Ordinary player recovery after stopping early is 0.16 s, or 0.34 s after the finisher. AI beats last 1.13 times the listed duration and add 0.20–0.47 s to recovery.

The attack sequence and the defender’s hit counter are separate. See `strike`, `begin_beat`, `melee_step`, `_next_beat`, `_resume_weave` and `smack` in [`rival.gd`](../game/rival.gd).

## Abilities and ultimates

Read slash-separated values as **level 1 / 2 / 3**. Each slot starts at level 1 every match. One chapter collectible raises one eligible slot by one level, up to level 3. The three slots can receive six upgrades in total. The world keeps moving while the cards are open. Q/F/R, 1/2/3 and LB/RB/LT select cards in that context.

Use [`powers.gd`](../game/powers.gd) for names and card values. [`rival.gd`](../game/rival.gd) handles readiness, costs, cooldowns, targeting and effect lifetimes. Standard abilities occupy 0.35 s of casting time and most ultimates occupy 0.52 s. A longer effect can continue after the caster regains control. Dylan J’s movement and Iggy’s jump have their own timing.

### Dylan J · kind 0

**Opening · The Big Push.** In a normal match, Dylan is still in the outhouse at **GO**. He stays untargetable while his inputs control the [pressure gauge](MATCH_RULES.md#round-flow-and-clocks). In solo, rivals can already take loot. In [four-player LAN](MATCH_RULES.md#four-player-lan), the other players can fight and Dylan cannot skip the challenge. Movement and combat controls return when he steps out.

**Passive · Double Jump.** After a jump, a step off a ledge or a web release, tap Jump in open air. Dylan flips backward, setting his upward speed to 11.4 m/s while preserving horizontal velocity. The second jump adds about 2.7 m of height in open air. It costs no stamina and leaves the air dash unchanged. Only landing restores Double Jump. A valid mantle takes priority. Dylan must be free to act and cannot flip during a swing or cape flight.

| Slot | Base values | Behavior |
| --- | --- | --- |
| Q · Web Swing | 1 / 2 / 3 starts, 7 / 6 / 5 s per recharge | Hold toward valid scenery and release to coast. Reach increases from 26 to 43 m with height or speed. A clean airborne release allows another link without spending a new start. Recharge restores one start at a time. |
| F · Leg Day | 12 s cooldown, 30 / 36 / 44 damage, 6.3 / 7.4 / 8.6 m slam radius | On foot, uppercut one visible target within a 1.65 m arc. In air, stomp and send out a wave on touchdown. The slam radius applies to the wave. |
| R · Beast Mode | 8 / 10 / 12 s, +35 / 45 / 55% movement speed | Refill stamina and web starts and clear Leg Day’s cooldown on activation. Landings refill stamina and starts. A successful dodge also refills starts. |

**Web release tricks.** With enough clearance below him, Dylan can do a backflip, frontflip or aerial spin, or turn the layers of a puzzle cube. Short quips rotate through a comic speech bubble. These [poses](../game/dylan_pose.gd) leave his momentum and Double Jump intact. A new action interrupts the trick.

**Grapple.** When Q begins over a valid rival, release within the 0.16 s tap window to close to about 1.32 m. The same rival must still qualify. The lock range starts at 1.72 m and extends to 26 m before gear. Grapple has its own 2 s cooldown, spends no swing start and deals no damage. An attack followed by F can be queued during approach.

**Uppercut follow-up.** The 0.46 s uppercut hits at 11/60 s. A buffered jump or attack can cancel recovery from 0.28 s. Launching a surviving rival opens a 1.65 s pursuit window for the player. Jump and use F in the air to stomp during cooldown at **55%** damage without restarting that cooldown.

Sources include [tap and hold routing](../game/main.gd), [grapple and Leg Day](../game/dylan_combat.gd), [anchor selection](../game/web_aim.gd), [swing physics](../game/web_swing.gd) and [web tuning](../game/web_tuning.gd).

### Iggy · kind 1

| Slot | Base values | Behavior |
| --- | --- | --- |
| Q · Sound Check | 8 s cooldown, 9 / 10.5 / 12 m radius, 21 / 26 / 32 damage | Send out a knockback wave centered on Iggy. |
| F · Throw Your Voice | 14 s cooldown, 7 / 9 / 11 s lifetime, 15 / 20 / 25 m lure radius | Place a singing decoy up to 6 m ahead. It distracts eligible AI rivals. Bots urgently seeking the zone and those with fighter numbers divisible by three ignore the lure. |
| R · Triple Twister | 18 / 22 / 26 m target range, 38 / 48 / 58 landing damage | Lock one visible rival with overhead clearance. No eligible target means no charge spent. The throw aims for safe ground on the far side of the remaining zone. |

The [heel animation](../game/style_iggy.gd) and [Twister simulation](../game/iggy_ultimate.gd) share one jump. Takeoff is at 0.15 s, clicks at 0.40, 0.65 and 0.90 s, and pickup at touchdown from 1.15 s. A timely dodge, immunity or loss of sight can defeat a committed cast. Never redirect it to a bystander. Iggy regains control while the target spins for 1.45 s and then travels for 1.00–2.42 s. Only the final landing deals damage, bypassing normal guard.

### Braeden · kind 2

| Slot | Base values | Behavior |
| --- | --- | --- |
| Q · Personal Space | 14 s cooldown, 5.2 / 6.5 / 8 m radius, 5 / 6 / 7 s duration | Carry a cloud that deals 6 damage every 0.44 s and bypasses normal guard. |
| F · Review Bomb | 10 s cooldown, 18 / 24 / 30 damage, 0.34 / 0.55 / 0.80 s stun | Target the closest eligible rival in front within 12 m, otherwise aim up to 8 m ahead. A 3.4 m wave spreads from the can. |
| R · Lord of the Flies | 8 / 10 / 12 s, 6 / 8 / 10 damage per tick | Run two clouds using Q’s radius. The second follows the last can location, falling back to 4 m ahead if absent or beyond 23 m. Overlap deals one tick per target. |

Cloud ticks require clear sight and a height difference of at most 1.24 m. They cannot refresh a combo. Upgrading Q also updates an active cloud. See `refresh_cloud` and `specials` in [`rival.gd`](../game/rival.gd).

### Dylan M · kind 3

**The Vibe Coder** delegates to two targetable symbols. Claude (orange) and Codex (blue) each have **25 HP**, regenerate **2.5 HP per second** even on assignment and reboot after **5 s**. A knocked-out assistant cannot respond to commands or use its power. An assistant already chasing or fetching also cannot take another assignment.

**Basic attacks.** Dylan automatically aims at a visible opponent in range, favoring a recent target for 2.4 s. Each beat checks how many assistants are free when it starts. During Overdrive, Dylan always uses the full sequence at 135% damage.

| Free assistants | Attack | Maximum reach by beat | Base damage by beat |
| --- | --- | --- | --- |
| Both | Input → Output → Recompile → Deploy | 4.55 / 4.96 / 6.20 / 6.55 m | 10 / 11 / 15 / 22 |
| One | The same four attacks at 70% damage | 4.55 / 4.96 / 6.20 / 6.55 m | 7 / 7.7 / 10.5 / 15.4 |
| Neither | Tap → Clack → Crack → Close Lid | 1.8 / 1.9 / 2 / 2.1 m | 6 / 7 / 8 / 12 |

Outside Overdrive and Night Shift, the HUD shows **100% DMG** with two free assistants and **70% DMG** with one. If both are busy or offline, **WEAK MELEE** shows the laptop opener’s reach. The weaker swings keep the same timing and stamina costs. A Q or F cooldown alone leaves the assistant available for basics.

#### Prompt Engineering

Press **X** during combat to open the laptop. Take as long as you like to type. Dylan stands still, combat continues and damage interrupts typing. Use **Backspace** to correct a typo, **Enter** to submit or **Esc** to cancel. A successful command closes the laptop. You can reopen it immediately unless Overdrive is active. All four commands work offline.

| Command | Assistant | Result |
| --- | --- | --- |
| `shield` | Claude | The shield lasts up to 12 s and breaks on the first hit, blocking damage, knockback and stun. It can stop Triple Twister at pickup. It cannot stack or prevent fines. |
| `seek` | Either free assistant, Claude first | Fetch the nearest eligible, visible pickup within 90 m. The assistant flies out at up to 36 m/s and carries the loot back at up to 14 m/s. Press **E** to claim it on delivery. See [claim rules](MATCH_RULES.md#how-a-claim-works). |
| `attack` | Codex | Codex travels at 45 m/s toward a visible opponent within 65 m. On arrival, he strikes up to six times, 0.6 s apart, for 7 damage each (42 total). The 6 s limit includes travel. Losing sight or losing the target ends the pursuit. |
| `flight` | Codex | Equip [Codex Overdrive](#codex-overdrive). The suit has its own 45 s cooldown after shutdown. |

#### Combat powers

| Slot | Base values | Behavior |
| --- | --- | --- |
| Q · Cut & Paste | 14 / 17 / 20 m, 10 / 9 / 8 s cooldown, 0.18 s immunity | Dylan blinks in the direction held when you press Q or LB, including diagonals. A queued blink keeps that direction even if you release movement. With no movement input he blinks backward. Both work in midair. Each endpoint deals 8 / 10 / 12 damage in a 4 / 4.5 / 5 m radius. Solid scenery shortens the blink. Under 0.5 m of clear travel cancels it for free. |
| F · Quick Hacks | 38 m, 4 s to choose, 18 s cooldown | Choose [Siphon, Corrupt or Crash](#quick-hacks). During Overdrive, F fires a [homing volley](#codex-overdrive). |
| R · Night Shift | 8 s, 24 m turret range, 4 / 5 / 6 damage per shot every 1 / 0.9 / 0.8 s | Six agents work while Dylan steers his hovering throne. Q remains available. Activation ends the basic sequence. |

#### Quick Hacks

With Codex free, press **F / RB** to lock onto the nearest visible rival within 38 m. Summons are excluded. You can keep moving while you choose. The menu closes after 4 s, or you can cancel with **Esc / B**. If the rival leaves range or breaks line of sight, you lose the lock. Committing a choice starts the 18 s cooldown. After you choose Corrupt, Codex stays busy for the effect and the damage follows the original target even behind cover. See [Quick Hacks](../game/quick_hacks.gd).

| Key | D-pad | Hack | Effect at levels 1 / 2 / 3 |
| --- | --- | --- | --- |
| 1 | Left | Siphon | Steal 12 / 15 / 18 HP. You heal at most the damage you actually deal. |
| 2 | Up | Corrupt | Hit once per second for 6 / 7 / 8 damage, starting after 1 s. Six hits total 36 / 42 / 48 damage. |
| 3 | Right | Crash | Deal 24 / 28 / 32 damage immediately. |

Upgrade Quick Hacks with chapter cards in solo. In [four-player matches](MATCH_RULES.md#four-player-lan), Quick Hacks level up after 50 and 100 seconds. In Combo Lab, press **K** to cycle levels and **P** to reset. These upgrades affect only the three hacks.

#### Codex Overdrive

With Codex free, press **X**, type `flight` and press **Enter**. This is the only way to equip the suit. It grants 30 temporary HP and takes 0.75 s to assemble. You get 12 s of flight followed by a 0.45 s shutdown at every level. Unspent overhealth disappears and the suit’s separate 45 s cooldown begins. Cast `shield` beforehand to absorb one hit before spending overhealth.

- **Fly.** Steer with WASD or the left stick at 10 m/s. Hold Shift or left-stick click to boost to 15 m/s. Space / A climbs, Ctrl / B descends and releasing both holds altitude. Vertical speed reaches 8 m/s. Solid scenery still blocks movement.
- **Fight.** Basics hit for 135% of their normal damage. Press **F / RB** for a volley of three homing ChatGPT missiles. Each deals 6 base damage. You have three volleys, with 1.6 s between launches. The suit locks onto the nearest visible rival within 38 m, excluding summons. You keep the volley if the suit cannot lock on. Cover and dodges can stop individual hits.
- **Coordinate.** Codex is protected inside the suit. Both assistants continue to regenerate. You can still blink with Claude, guard and attack. The laptop and Night Shift become available again after shutdown.

Siphon and Crash free Codex as soon as you hit. Try Crash followed by `flight` while Quick Hacks recharges. During Overdrive, missile volleys leave the hack cooldown running. See [flight and missile rules](../game/codex_suit.gd) and [armor animation](../game/codex_armor.gd).

#### Night Shift

Dylan rises on a powered throne. The lift is visual. He remains grounded and vulnerable, and jumping and cape flight are unavailable during the shift. Night Shift requires both main assistants online and a full meter. Finish any courier job, `attack`, Corrupt or Overdrive first, and land if using a cape. Claude grants a single-hit shield lasting up to 3 s, with at least 4 s between grants. Codex fires at visible rivals within 24 m. Four helpers with 12 HP each intercept rivals within 5 m, fetch loot within 34 m, infect an opponent and pursue a target. A defeated helper stays down for the rest of that ultimate.

Only Cut & Paste can spend the normal manual power extension. If both bursts catch the same opponent they can both deal damage, but only one counts toward the chain. Quick Hacks, prompt attacks, Overdrive missiles and Night Shift jobs, including the separate infection ticks, never extend it. See [assistant state](../game/vibe_coder.gd) and [power resolution](../game/vibe_powers.gd).

## Defense, charge and damage

- **Guard.** Face the source and hold guard with more than 2 stamina. The first 0.21 s parries a guardable hit, nullifies its damage and stuns the attacker for 1 s. Later blocks spend 1.33 times incoming base damage in stamina. A surviving block lets 14% damage and 28% push through. Reaching 2 stamina or less breaks guard, applies 1.02 s of stun and loses the normal block reduction.
- **Dodge.** A manual ground roll costs 22 stamina and lasts 0.45 s. An air dash costs 18 and lasts 0.275 s. The first avoided attack per dodge restores 19 stamina and gives 10 charge. A missed dodge earns neither reward.
- **Ultimate meter.** The human starts at 30 and AI starts between 0 and 25. A successful ultimate spends the full meter. Gains pause while the ultimate timer runs. Base gains include 0.82 per damage dealt, 0.35 per damage received through `take`, 14 per perfect parry, 18 per credited player elimination and 28 per objective check-in. A fresh equipment pickup grants 20 / 28 / 38 by rarity. The meter caps at 100.
- **Modifiers.** The tables describe unmodified attacks. [Gear](../game/gear.gd) changes reach, damage and stats. Fogel’s Stick multiplies applicable ranges by 1.30. Fresh equipment grants a temporary 20% damage bonus. AI attacks against a manually controlled player scale to 82%. AI damage to other AI scales to 34 / 40 / 61 / 96% by phase. Check [`main.gd`](../game/main.gd) for rewards and [`rival.gd`](../game/rival.gd) for `take`, `gain` and `die`.

## What keeps a combo fair

[`hit_chain.gd`](../game/hit_chain.gd) tracks one attacker **on the defender**. Regular matches use Standard. The other timing options are for [Combo Lab](../game/combo_practice.gd).

| Timing | Basic response window | Initial total stun budget |
| --- | ---: | ---: |
| Quick | 0.36 s | 1.05 s |
| Standard | 0.53 s | 1.60 s |
| Long | 0.72 s | 1.95 s |

The first eligible clean hit interrupts the defender. Each connected basic refreshes the window up to the remaining budget. One subsequent manual damaging power from the same attacker can extend that budget by 0.50 s. Its window is at least the basic window plus 0.19 s, subject to the budget. An opening uppercut or Review Bomb instead uses its own stun. Other attackers can deal damage without taking ownership. Pets, automatic helpers, cloud ticks and summons cannot extend the chain.

A finisher closes the chain with up to 0.16 s of remaining lock. Release gives 0.30 s of protection from another combo lock. Damage can still land. Airborne basic contact can link the two fighters’ vertical movement briefly. A miss alone cannot sustain a juggle. Wall bounce and timed relaunch in [the historical Combo Lab notes](../COMBOS.md) are ideas only.

## Reproduce and extend

**Quick manual test.** Choose Dylan J and press C or D-pad up. Keep Far, Counter and Standard. Tap Q on the marked rival, hold attack during approach, press F on the jab and jump as the uppercut connects. Keep holding attack. The first four damaging contacts total **71** before gear (11 + 30 + 14 + 16). A defender can air-dodge the subsequent 25-damage finisher. Compare the longest uninterrupted chain with total damage.

In the lab, C / D-pad up cycles timing, B / D-pad down changes defense, T / D-pad right switches distance and P / X restarts. Leaving restores Standard. For [Swing Practice](../game/swing_practice.gd), choose Dylan J and press P / X on the roster. That mode refills swing starts between swings and preserves ordinary combat cooldowns.

When changing a character, keep these behaviors testable.

1. Edit move geometry and base damage in [`melee.gd`](../game/melee.gd). Keep the windup cue, [range preview](../game/target_read.gd), animation and actual collision in agreement.
2. Keep all three levels and two displayed stats per power in [`powers.gd`](../game/powers.gd). Update the consuming string keys, [HUD hints](../game/hud.gd), AI, effects and this reference together. Account for taps, holds, failed targets, interruptions, cooldowns, controller input and match reset.
3. Preserve the distinction between manual and automatic hits when calling `take`. Check whether a new effect can lock a defender, trigger charge twice or outlive a round. A change to slot count, roster size or defender escape rules affects multiple systems and belongs in the design document as well.
4. From the repository root, run the relevant Godot 4.5.1 checks. Look for each suite’s summary ending in `failed []` and inspect output for script errors.

```sh
godot --headless --path game --import
for suite in combat_test guard_test weave_test hit_chain_test combo_practice_test \
  combo_timing combo_escape_test duel_test web_test twister_test upgrades_test vibe_test vibe_powers_test
do
  godot --headless --path game --fixed-fps 60 --script "../tools/$suite.gd" || exit 1
done
```

The [timing trials](../tools/combo_timing.gd) distinguish successful contact from unavoidable hits. The [input tests](../tools/weave_test.gd) check each kit on mouse and controller. The [build script](../tools/check-and-build.sh) lists the broader regression and export sequence.
