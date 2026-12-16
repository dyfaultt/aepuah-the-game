# Playable characters and combat

[Project guide](../README.md) · [Game design](../GAME_DESIGN.md) · [Match rules](MATCH_RULES.md)

**AEPUAH! 0.16.1 · Heroic cast**

**Jump to** [Basic attacks](#basic-attacks) · [Abilities and ultimates](#abilities-and-ultimates) · [Defense](#defense-charge-and-damage) · [Combo limits](#what-keeps-a-combo-fair) · [Test a change](#reproduce-and-extend)

Every playable fighter has **four basic attacks in an ordered sequence, two abilities and one ultimate**. The player uses one attack button to advance through the sequence. An ability can have different outcomes on the ground and in the air. Both outcomes belong to the same slot. Braeden's ultimate temporarily replaces his four basics and Q/F with a swarm moveset on those same inputs.

![Dylan J, Iggy, Braeden and Dylan M in roster order](../previews/portraits/Heroic-lineup.jpg)

## What counts as a move

| Action | Mouse and keyboard | Controller | Contract |
| --- | --- | --- | --- |
| Basic attacks 1–4 | Left click | RT | Tap for the first two beats. Press again during the sequence or hold to continue. Beat four finishes the sequence. |
| First ability | Q | LB | Slot 0. Dylan J distinguishes a tap on a rival from a hold on scenery. |
| Second ability | F | RB | Slot 1. Dylan J checks whether he is grounded. |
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
| Braeden · swarm | 1 | Fly Claw | 0.32 | 13 | 2.40 | Arc 70° |
| Braeden · swarm | 2 | Wing Sweep | 0.38 | 16 | 3.40 | Arc 105° |
| Braeden · swarm | 3 | Brood Rush | 0.44 | 18 | 4.20 | Line 0.90 m |
| Braeden · swarm | 4 | Devour | 0.64 | 29 | 5.10 | Circle 2.50 m |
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

**Opening · The Big Push.** In a normal match, Dylan is still in the outhouse at **GO**. He stays untargetable while his inputs control the [pressure gauge](MATCH_RULES.md#round-flow-and-clocks). Rivals can already take loot. Movement and combat controls return when he steps out.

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
| Q · Personal Space | 14 s cooldown, 5.2 / 6.5 / 8 m radius, 5 / 6 / 7 s duration | Activate damage around Braeden and his placed F cloud: 6 damage every 0.44 s, bypassing normal guard. Overlap deals one tick per target. |
| F · Funk Double | 10 s cooldown, 8 / 9 / 10 s cloud life, 18 / 21 / 24 m placement and swap range | Place a second cloud, then recast once to exchange positions with it. Cooldown starts on placement; the swap remains available during cooldown and preserves the cloud's remaining lifetime. |
| R · Lord of the Flies | 3 s shared arrival, then 20 s at every level; 18 / 22 / 26% lifesteal | Become the Dark Reaper with the swarm basic chain, Q/F and passive. Press R once more during the form to call the flood and command giant strikes. |

**Normal passive · Funk Buildup.** Clean basic hits add one Funk stack. Normal clouds also add one, at most once per second per target across both clouds. Stacks cap at three and expire after 5 s without an application. At three stacks, the **next clean basic hit** consumes all three for **18 bonus damage**, without applying a new stack on that hit. Cloud ticks never consume stacks. Visible flies trail an affected target. Combat retains the original three ability tiles, with cooldowns, the ultimate timer and the F swap indicator.

Cloud ticks require clear sight and a height difference of at most 1.24 m. They cannot refresh a combo. Upgrading Q also updates an active cloud. A swap is movement, not an invulnerability or invisibility effect.

**F destination cue.** Placing a normal F cloud reveals a small destination marker while that cloud remains available to swap to. It follows the cloud's readiness and disappears when the cloud expires or after the swap's short arrival pulse. Swarm F shows its committed destination through the cast and briefly after landing. Mint marks a ready or accepted action; amber marks an unavailable attempt. The marker remains readable at long range but has no distance text, guide lines or extra HUD panel. Ordinary play without an active F cloud or cast has no marker.

**Dark Reaper form.** A giant Reaper arrives through god rays in a three-second scene shown to everyone in the match. Movement, combat, match clocks and the twenty-second form timer wait for the arrival to finish. Braeden then uses **Fly Claw → Wing Sweep → Brood Rush → Devour**, Hive Spear and Cyclone Shift in his Reaper body. Stamina costs and defender escape rules remain the same. Entry removes the normal cloud and swap anchor; normal cooldowns resume counting down in the background after the arrival. Each form retains its own cooldowns.

| Swarm slot | Base values | Behavior |
| --- | --- | --- |
| Q · Hive Spear | 6 s cooldown, 14 / 16 / 18 m range, 26 / 32 / 38 damage | Project a spear of flies along the aimed attack. |
| F · Cyclone Shift | 7 s cooldown, 12 / 15 / 18 m blink range, 28 / 34 / 40 arrival damage | Blink and burst in a 3.4 m radius at arrival. Leave a small swarm at departure for 3 s: 2.5 m radius, 4 damage every 0.44 s. |

**Swarm passive · Lifesteal.** Restore 18 / 22 / 26% of actual direct damage dealt by swarm basics, Hive Spear and Cyclone Shift's arrival blast. For a hit affecting several enemies, the largest damage contribution heals at the full rate and the remaining victims contribute at 25% of that rate. Only HP actually removed counts: prevented damage and overkill add no healing. Residual swarms and other automatic damage grant no lifesteal and cannot extend the hit chain. For example, at level 1, a direct attack that removes 20 HP from one victim and 20 HP from another heals **4.5 HP**: `20 × 0.18 + 20 × 0.18 × 0.25`.

**R recast · The Flood.** Recast once with at least three seconds of the form remaining. The warning **“PREPARE FOR THE FLOOD — GET TO HIGH GROUND”** lasts two seconds while Braeden rises to 65 m. These seconds count toward the existing ultimate duration; the recast never refills it. Beer reaches world Y = **1.1 m**. Opponents whose feet are below it lose **1 HP per second**; higher ground is safe, and shared dodge, immunity and trip protection still apply. The caster is safe from his own flood. Flood damage grants no lifesteal.

The aerial view replaces ground movement and Q/F/basic inputs with command controls. Click a point to order a giant fist or foot; **WASD** pans the view and the wheel adjusts its height. On a controller, the left stick pans, the right stick aims and the right trigger issues a strike.

| Command effect | Values and counterplay |
| --- | --- |
| Giant strike | One command per **1.1 s**, at most **3 pending**, **0.9 s** ground warning, **3.6 m** radius. Fist and foot alternate. Leaving the marked area, cover, guard, parry, dodge or immunity can prevent the grab. |
| Grab and crush | A clean initial hit deals **24 damage**. An eligible victim is held for **0.30 s**, then takes **8 more damage**. Release grants a **0.6 s** escape window and the victim receives **3 s** of grab immunity. A healthy opponent keeps their character and continues playing. |
| Fly echoes | At most **one copy per strike**, **one per victim**, and **three active copies**. A victim has a **10 s** recruitment cooldown. Each echo lasts at most **8 s**, deals **2 damage per 1.5 s**, and grants neither lifesteal nor combo extensions. Echoes never count as contestants. |

Expiry, caster death or a round reset removes the flood, queued strikes, captures and fly echoes and restores the caster's ground position and normal camera. The twenty-second form is the outer limit for every effect. The elevated commander still takes the ordinary storm fines outside the safe zone. In LAN, the host owns these decisions; guests submit commands and display the same authoritative phases and effects.

Q/F upgrade levels apply to both their normal and swarm versions. The upgrade cards display the current form's names and values. See [`powers.gd`](../game/powers.gd), [`melee.gd`](../game/melee.gd), [`rival.gd`](../game/rival.gd) and [`braeden_apocalypse.gd`](../game/braeden_apocalypse.gd).

### Dylan M · kind 3

| Slot | Base values | Behavior |
| --- | --- | --- |
| Q · Claude, Cover Me | 12 s cooldown, 3 / 4 / 5 s duration, 82 / 88 / 94% blocked | Reduce damage and push from covered directions. Facing still matters. This protection is separate from manual guard. |
| F · ChatGPT, Handle This | 10 s cooldown, 16 / 20 / 24 m target range, 28 / 34 / 40 damage | Send an assistant to a chosen point. Without a target, aim to 75% of range, stopping short of cover. Travel takes 0.34–0.46 s before a 2.9 m wave. |
| R · Run in Parallel | 8 s maximum, one cast every 1.10 / 0.94 / 0.78 s, 16 / 19 / 22 damage per cast | Apply Q’s directional protection and automatically send assistants using F’s range. Movement input above 0.22 after casting cancels the channel for a human player. |

Manual F can extend a combo. The automatic version cannot. In [`rival.gd`](../game/rival.gd), `send_helper` captures the endpoint and `specials` resolves arrival. Shared expanding waves reach full radius in 0.38 s. Each checks cover and a 1 m height tolerance and normally passes each target once.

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

The first eligible clean hit interrupts the defender. Each connected basic refreshes the window up to the remaining budget. One subsequent manual damaging power from the same attacker can extend that budget by 0.50 s. Its window is at least the basic window plus 0.19 s, subject to the budget. An opening uppercut instead uses its own stun. Other attackers can deal damage without taking ownership. Pets, automatic helpers, cloud ticks and summons cannot extend the chain. Braeden's Funk bonus belongs to its triggering basic hit; it does not create a second hit-chain extension.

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
  combo_timing combo_escape_test duel_test web_test twister_test upgrades_test
do
  godot --headless --path game --fixed-fps 60 --script "../tools/$suite.gd" || exit 1
done
```

The [timing trials](../tools/combo_timing.gd) distinguish successful contact from unavoidable hits. The [input tests](../tools/weave_test.gd) check each kit on mouse and controller. The [build script](../tools/check-and-build.sh) lists the broader regression and export sequence.
