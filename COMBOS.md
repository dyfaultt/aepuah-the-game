# Combo Lab · 0.15.0

[Watch the comparison](previews/combos/Combo-Lab.mp4) · [Download the Mac playtest](../AEPUAH-v0.15.0-macOS.zip) · [Open the release project](versions/0.15.0/README.md)

Pick any fighter on the roster and press **C** or **D-pad up**. The lab puts a single opponent on the Memorial Hall walk. Rounds outside the lab use **Standard**.

## Dylan M in the Vibe Coder playtest

These drills use the [Vibe Coder build](README.md#mac-export-and-release). The 0.15.0 comparisons below record the earlier kits.

1. Choose **4**, then **C**. Press **P** between drills to restore the agents, full ultimate meter and one Protein Powder pickup.
2. Press **X** and take as long as you need to type. Combat continues and damage interrupts typing. Submit with **Enter**, then press **X** immediately to give another free assistant a task. Try these commands in the lab.
   - `seek` searches up to 90 m. Watch the assistant fly out and return more slowly with the Protein Powder. Press **E** to claim it.
   - For `attack`, press **B** until the partner is set to **Stand**. Codex can reach a visible rival within 65 m and land six hits for 42 base damage.
   - Select **Counter** and **Close**, use `shield`, then tap attack once. The shield blocks the first reply and expires after 12 s if unused.
3. With **Close** selected and no movement keys held, tap attack and press **Q** during the first hit to blink backward. Reset and queue **Q** with **W** held, then try **W + D**. Release movement before the blink fires. Dylan keeps the direction you held when you pressed **Q**. At level 1 he travels up to 14 m. Both 4 m bursts can damage a rival, but only one can extend the chain.
4. Set **Far** with **T** and **Stand** with **B**. Press **R** for [Codex Overdrive](docs/CHARACTERS.md#codex-overdrive). Once your visor locks, aim up and hold **W**, then release to hover. Press **R** again for a volley. All three hits together deal 18 base damage. Try a second volley after 1.6 s.
5. Hold **Ctrl** to descend. Boost toward the partner with **Shift + W**, release and tap attack in reach. Compare the armored opener’s 13.5 base damage to the usual 10.
6. Press **P** to reset the suit and restore the meter. Set **Stand** and **Far**. Press **F** to open [Quick Hacks](docs/CHARACTERS.md#quick-hacks), strafe and choose **2** within 4 s. Corrupt starts after 1 s and hits six times for 36 base damage. Check that the hits leave the combo window unchanged.
7. Press **P** between attempts and compare **F → 1** for Siphon and **F → 3** for Crash. Try **F → Esc** or let the 4 s timer expire. Only a choice starts the 18 s cooldown. Press **K** to cycle hack levels. At level 3, Crash deals 32 base damage and a full Corrupt deals 48. The suit still gives 12 s of flight and 30 temporary HP.
8. Switch to **Stand** and **Close**. Send Codex with `attack` and look for **70% DMG**. With Claude alone, your four basics still reach 4.55, 4.96, 6.20 and 6.55 m. Open **X** again and use `seek` before Codex returns. Watch for **WEAK MELEE** and tap attack before Claude returns. These swings reach only 1.8–2.1 m.
9. Reset with **P** and choose **Close**. Press **R**, wait for ignition and press **E** to lift your partner. Aim over the walkway and hold **W**. Stop, look down, check the marker and tap **E** again. Try **F → 3** on the way down. Your partner cannot be grabbed again for 1.5 s.

## Try Dylan J

1. Leave the partner on **Far** and **Counter**. Aim at the mint grapple brackets, then tap and release **Q** or **LB**.
2. Hold **left click** or **RT** as you close in. Tap **F** or **RB** right after the jab. You can also queue the punch and uppercut in that order during the approach.
3. Press **Space** or **A** as the uppercut connects. Keep holding attack to follow up in the air. The first air hit briefly brings both fighters to a similar height.
4. Watch the opponent's meter. **RESET** means the ability bought another opening. **AIR** marks a juggle. When the timer turns red, less than a quarter of this opening remains.

| In the lab | Keyboard | Controller |
| --- | --- | --- |
| Cycle Quick, Standard and Long | C | D-pad up |
| Choose counterattack, block, dodge or stand | B | D-pad down |
| Switch close and far | T | D-pad right |
| Restart the attempt | P | X |

The lab keeps a best chain for each timing, distance and defense during this visit. Switch timings twice to fill in the comparison. Blocks and dodges test the opener. Counter tests the first gap. A defender can still get hit while starting a counterattack.

## What changes with timing

The same inputs were replayed against a defender scripted to counter at the first opportunity. These are **uninterrupted hit counts** at 60 physics ticks per second. The time in the last column starts at Dylan J’s first damaging jab, after the grapple.

| Timing | Basic window | One tap | Hold attack | Grapple, jab, uppercut, air follow-ups | First chance to respond |
| --- | ---: | ---: | ---: | ---: | ---: |
| Quick | 360 ms | 1 | 1 | 3 | 0.98 s |
| **Standard** | **530 ms** | **2** | **3** | **4** | **1.62 s** |
| Long | 720 ms | 2 | 4 | 5 | 1.95 s |

**Why Standard** — Quick left time to interrupt even the basic second punch. Long let the whole five-hit route connect for 96 damage against a 100 HP practice opponent. On Standard, the first four hits dealt 71 damage. A defender who started a swing still took the last 25. An air dodge on the first free tick escaped it at 30, 60 and 120 Hz. These scripted trials establish the timing. Player reactions, terrain, positioning, upgrades and other fighters can change the result.

[42 timing trials](previews/combos/timing.csv) · [Air dodge results](previews/combos/logs/combo_timing.log) · [Keyboard and controller checks](previews/combos/logs/combo_escape_test.log) · [Four full matches from the Mac ZIP](previews/combos/logs/bundle.log)

In the CSV, hero IDs 0–3 are Dylan J, Iggy, Braeden and Dylan M. `contacts` includes hits after the defender could act. `longest` counts only the longest uninterrupted sequence. The three air-dodge replays are listed separately under `DODGE` in the log. The comparison clip uses normal speed for the three ground trials, then half speed for the Standard grapple.

## Reset and escape rules

- The first clean strike can interrupt a swing or queued ability. A dodge, parry or held frontal guard stops the combo from starting. Guard break has its own stun. A grapple closes distance and leaves the first punch contestable.
- Each connected melee hit refreshes the short window up to a time limit. On Standard, the initial limit is 1.60 seconds of stun. One damaging ability from the same fighter can refill the window and add 0.50 seconds to that limit. The countdown shows the time actually available, including any clip at the limit.
- When a launcher or Review Bomb opens the fight it uses its own stun duration. The 0.15.0 trials used **Leg Day** with Dylan J, **Sound Check** with Iggy, **Review Bomb** with Braeden or **ChatGPT, Handle This** with Dylan M. The ability has to land. Pets, automatic helpers, lingering effects and other fighters cannot refill your timer.
- A finisher closes the chain. After release, the defender gets 0.30 seconds of protection against a new combo lock. Damage still applies. Attacking in the air softens a fall briefly. Missing repeatedly cannot suspend you indefinitely.
- Every impact gets its own number. Gold marks outgoing hits of at least 20, cream marks smaller hits and red shows incoming damage. The yellow health trail records recent loss. Green shows healing.

## Two other resets worth testing

**Wall bounce.** Let a launcher that hits a wall spend the same single reset. This would reward aiming toward a building, at the cost of making open lawns less useful.

**Timed relaunch.** Let a precisely timed first air strike spend the reset before the opponent starts to fall. This would give all four fighters a way to extend a combo while powers recharge. Both ideas would share the existing limit so they couldn't stack with the ability reset. Neither is active in this build.
