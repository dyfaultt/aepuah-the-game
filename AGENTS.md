# Working on AEPUAH! The Game

Start with the [README](README.md) for setup, file ownership and test commands. Read the [game design document](GAME_DESIGN.md) before changing gameplay. The [character reference](docs/CHARACTERS.md) contains attack, power and timing tables. The [match reference](docs/MATCH_RULES.md) covers progression, the world, inventory, bots and scoring.

## Branches and review

Use your own work branch. The shared starting branches are `work/dylanmassaro` and `work/bcootey`. Check the current branch before committing. Open a pull request against `main` with a description of the change, tests and any remaining concerns. Leave approval and merging into `main` to @dyfaultt. Do not push directly to `main` or update someone else's branch.

## Preserve the current design

- Each playable character has **four ordered basic attacks on one input, two abilities and one ultimate**. Contextual actions stay in their existing slots. Gear and pets are separate. Four basic moves do not guarantee four uninterrupted hits.
- Ordinary matches use Standard timing. A defender owns the hit chain and has a limited escape window. Keep automatic helper hits, pets and lingering effects from granting extra combo extensions.
- A normal match has one human, three other named fighters and twenty rookies. Temporary fighters never count toward victory. The city is fixed. Starting positions and pickups change. Gear and levels are round-local.
- Upgrade cards and the map leave combat running. Pause stops the match. Check input releases, target loss, cancellation, death and retry when adding state.
- These are defaults for the current game. If the task explicitly changes one, update the affected design rule, player-facing explanation and regression coverage together.

## Start in the right place

- Run commands at the repository root with Godot 4.5.1. `game/` is `res://`. The [main scene](game/main.tscn) builds the world at runtime through [main.gd](game/main.gd). [rival.gd](game/rival.gd) drives both player and AI fighters.
- `fighters[0]` is the player. `kind` selects the kit. Power slots use indexes 0–2, while power levels use 1–3. Use [melee.gd](game/melee.gd) for basic attacks and [powers.gd](game/powers.gd) for the values shared by cards and combat.
- The current playable models are **Heroic**. Use [the Heroic generator](heroic/README.md) for actors 0–3. Running the legacy `blender/actors.py` directly can overwrite the selected cast. Keep import metadata and asset notices.
- For interiors read [WORLD_API.md](WORLD_API.md) alongside [rooms.gd](game/world/rooms.gd). Verify collision, navigation, map, camera and walking routes.
- Treat [playtest notes](PLAYTEST_NOTES.md) and version-specific reports as history. A fresh checkout does not contain personal reference photos, comparison galleries, old snapshots or exported apps.

## Verify the work

```sh
godot --headless --path game --import
godot --headless --path game --fixed-fps 60 --script ../tools/combat_test.gd
```

Choose relevant suites from [Testing](README.md#testing). Confirm each summary and inspect errors. Use a rendered run for visuals. The Mac check-and-build script also writes an app. For documentation-only changes, check file links, anchors, source values and examples. Keep unrelated changes intact and leave generated caches, credentials and personal media out of Git. Report what changed, what passed and what remains untested.
