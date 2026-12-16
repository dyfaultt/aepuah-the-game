# AEPUAH! playtest archive

These notes preserve the original local workflows, historical screenshots and version-specific experiments. Some links require files outside the GitHub checkout. Start with the [current README](README.md) and [game design document](GAME_DESIGN.md) for the maintained rules and commands.

**Solo campus playtest · 0.16.1 · macOS**

[Download the Mac build](https://github.com/dyfaultt/aepuah-the-game/releases/download/v0.16.1/AEPUAH-v0.16.1-macOS.zip) or open **AEPUAH! The Game 0.16.1.app** in this folder. Use **Play AEPUAH.command** to run the editable project with Godot 4.5.1.

![Dylan J, Iggy, Braeden and Dylan M in the Heroic lineup](previews/portraits/Heroic-lineup.jpg)

The source checkout includes the game, the Heroic character generator and the test scripts. Earlier builds, comparison galleries and reference photos linked in the development notes live in the original workspace.

## Orange Circle

[Watch the map tour](previews/fixed/Orange-Circle.mp4) · [See the full map and routes](ORANGE.md)

Press **V** on the roster to enter Plaza Park on foot. Hold **Tab** for the map, press **L** for dusk or use **T** on the roster for a guided look around all 15 locations.

## Combo Lab

[Watch the comparison](previews/combos/Combo-Lab.mp4) · [Try the routes and compare timing](COMBOS.md) · [Mac ZIP](../AEPUAH-v0.15.0-macOS.zip)

Choose a fighter and press **C** on the roster. With Dylan J, tap **Q**, hold **left click** on approach, press **F** on the jab and jump with **Space** as the uppercut connects. Keep holding attack. In the lab, press **C** to switch timing, **B** to change defense, **T** for distance and **P** to reset. Regular matches use Standard.

## Iggy’s Triple Twister

[Watch the launch](previews/Triple-Twister.mp4) · [Play the Mac build](AEPUAH!%20Triple%20Twister.app)

Select **Iggy** and fill the ultimate meter. Aim at a rival in the open. When the blue **TWISTER** marker appears, press **R** or **LT**. Iggy jumps once and clicks his heels three times. The instant he lands, a tornado pulls the marked rival up, spins them around and flings them to the far side of the playable area. The rival takes damage on landing. The throw gets shorter as the storm closes in.

If there’s no target, you keep your charge. If Iggy targets you, dodge as his feet touch down or get behind cover before he lands.

## The four playable characters

All four characters use **Heroic** from Cast Atelier. The models share the game's existing movement and ability controls. The new shaders handle muscle flexion, facial motion and fabric as each character moves. Iggy's Triple Twister now registers floor contact on the same frame as the pickup after his third heel click.

[Heroic portraits](previews/portraits/Heroic-heads.jpg) · [Rebuild the Heroic models](heroic/README.md)

### Earlier character releases

The [Graphic app](AEPUAH!%20Graphic.app) and [Mac ZIP](AEPUAH-Graphic-CCCC-macOS.zip) pair the earlier CCCC lineup with the 0.15.0 gameplay snapshot. [Compare Graphic models](previews/directions/index.html) · [Character Lab](character_lab/README.md)

[Compare the character models](previews/anatomy/index.html) · [See the four faces](previews/anatomy/after-portraits.jpg) · [Watch the movement comparison](previews/anatomy/Movement.mp4) · [Gameplay camera](previews/anatomy/Play.mp4) · [Review notes](previews/anatomy/PROGRESS.md) · [Mac ZIP](../AEPUAH-v0.13.1-macOS.zip)

The character release updates Dylan J, Iggy, Braeden and Dylan M. The new elbow and knee surfaces meet through the bend. Wrist rotation gradually turns the forearm, and the clothing follows the new contours. Compare each face at rest, smiling, in three-quarter view and in profile. Braeden keeps his flies and haze.

The [0.13.1 snapshot](versions/0.13.1/README.md) includes the editable Blender cast and preserves 0.13 gameplay. The working project can also contain newer changes to abilities or the campus. Use `tools/review-anatomy.sh` to compare the working cast against 0.13 in a fresh folder. The [earlier wardrobe comparison](previews/wardrobe/index.html) and [0.13 source](versions/0.13/README.md) remain available.

## Hit range and rooftop routes

[Review gameplay](previews/traversal/index.html) · [Watch melee and pet attacks](previews/traversal/Targets.mp4) · [Watch the climb and dashes](previews/traversal/Rooftop-run.mp4)

**Before attacking**, look at the brackets and words by your opponent. Green means your next hit reaches them now. The cyan paw marks the pet’s own zone. **PET ONLY** means your companion can reach them while your strike falls short. A **PET HIT** marks a successful pet attack. The damage pops beside the target. Amber tells you when to close the gap, aim again, jump higher or wait for a clear shot. The preview updates as both fighters move. They can still dodge or guard before contact.

**To climb**, jump toward an edge and hold Space or A, or tap jump again in midair. Get roughly half your body above the edge. You need headroom and a place to stand. Try jumping from a car to the low side of a nearby garage roof, then run up the pitch. A hit that knocks you back can interrupt your climb.

**To dash**, tap Shift twice within 0.30 seconds. Steer with WASD or leave the movement keys up to dash where you’re looking. A single held Shift still sprints. Ctrl and gamepad B work with one press.

## Dylan J’s web swing

[Launch AEPUAH! Dylan J](/Users/dylanj/Applications/AEPUAH!%20Dylan%20J.app) · [Get the separate Mac playtest](Dylan%20J/AEPUAH-Dylan-J-macOS.zip) · [Compare the original and revised swings](previews/dylan/index.html)

[Watch ten linked swings](previews/dylan/Chapman-Grand.mp4) · [Watch the rooftop combo](previews/dylan/Rooftop-combo.mp4) · [Movement and combat notes](DYLAN_J.md)

Select **Dylan J** on the roster and press **P** or **X** on a gamepad for **Swing Practice**. Start on Chapman Grand, run off the roof and jump. A training partner waits on the street. Practice has free web starts, a speedometer, a chain counter and no storm or match timer. Press the same key to reset or pause and return to the roster.

Aim with the mouse, arrow keys or right stick. The white ring snaps to a nearby roof, wall, tree or lamp with a clear line of sight. **Hold Q or LB** to fire at the ring. If there’s no ring yet, keep holding and look up. Dylan fires when he finds a target. A miss costs no charge.

The ring turns orange when you commit to a point. Look around freely and steer with WASD or the left stick. Keep holding to swing back, or **release Q or LB** to let go. Release near the bottom for forward speed or on the upswing for height.

While **LINK** is lit, grab another point before touching down. Each new catch keeps the chain alive. Returning to the ground ends the chain. Normal matches charge for the initial launch.

**Tap Q or LB** when mint brackets appear on a rival. Dylan closes to punching range. Press **F or RB** just before arrival to queue Leg Day. On the ground it’s an uppercut. In the air it’s a stomp. Land an uppercut, jump immediately and use Leg Day again during the yellow bar for a follow-up stomp. You can also queue a regular attack during the approach.

## Portraits and hands

[Compare faces, profiles and hands](previews/portraits/index.html) · [Watch the new models in motion](previews/portraits/Meet-the-cast.mp4) · [See the four on campus](previews/portraits/on-campus-cast.jpg)

Drag across any studio view to compare the 0.11 models with the new ones. Each character has a separate Blender sculpt for his face and hair. Dylan J has a swept center part, Iggy a broad grin and loose fringe, Braeden dark curls and a septum ring, and Dylan M a longer nape and silver chain. Dylan M goes without his optional glasses to match the photos.

The models blink and curl their fingers as they move. Watch Dylan J close his raised fist, Iggy grip his microphone, Braeden turn his palm up and Dylan M turn his hands over the keyboard.

## Meet the cast in 0.11

[Compare the original and updated models](previews/cast/index.html) · [Watch the turntable](previews/cast/Meet-the-cast.mp4) · [See the lineup on campus](previews/cast/on-campus-cast.jpg) · [Gameplay view](previews/cast/on-campus-mall.jpg)

Dylan J, Iggy, Braeden and Dylan M have new facial contours, individually sculpted locks and curls, shaped fingers, and fitted clothes and sneakers. Drag across any studio portrait in the gallery to compare the two models under the same lights. The video shows the in-game idles and roster poses.

## Movement and health in 0.11

[Walk, jog and sprint](previews/weight/Movement-release.mp4) · [Damage and healing](previews/weight/Health-release.mp4) · [Pickup guide](previews/healing/guide.jpg) · [Review gallery](previews/weight/index.html)

Hold **Option** while moving to walk. A light tilt on the left stick does the same. Regular movement is a jog and Shift or left stick click sprints. The game now places each shoe at ground speed, rolls it from heel to toe and transfers weight over that leg. The hips and shoulders turn in opposite directions. Footfalls and dust follow the shoe touching the ground.

On your HUD and over rivals, red means damage and green means healing. Check the yellow part of the health bar to see how much you just lost. It holds for about half a second and drains away over the next 0.82 seconds. Each hit sends its own damage number to the side. Gold marks heavy hits and red marks incoming damage. Green numbers show how much health actually came back. Health and damage can appear at the same time.

## Motion and neighborhood in 0.10

[Watch both idles and Dylan M’s companions](previews/motion/Idle-animations.mp4) · [Watch all four combos](previews/motion/Attack-combos.mp4) · [Compare the neighborhood with 0.9](previews/motion/index.html)

Stand still for about three seconds after the countdown. [Dylan J flips up and hangs from a web](previews/motion/match-0.jpg). [Braeden turns to play on his controller](previews/motion/match-2.jpg). Move or attack to interrupt either pose. [Dylan M’s two companions](previews/motion/merged-spirits.jpg) have animated faces and tails. Their marks use the [LobeHub icon library](https://github.com/lobehub/lobe-icons) under its [MIT license](game/companions/LICENSE.txt).

The four main models have new body contours, fabric folds and stitching. Shoulders, elbows, hips and knees bend the clothing. Hands, head and legs ease into each new action at different rates. The animation mixer keeps some of the last pose’s motion even when you interrupt a transition. The timing of hits still comes from combat.

All six destinations outside the quad and the houses along the connecting streets have new detail. Look for roof trim, tiled walks, flower beds, grass, street lamps and weathered asphalt. This update retained the 0.9 HUD and map display. The two videos above use in-engine review cameras. The idle video skips some waiting time. The combo clip uses a held attack and one power per fighter on four generated streets.

## Williams Mall and the four brothers in 0.9

[Compare the game to the supplied art or version 0.8](previews/art-direction/index.html) · [Web launch](previews/art-direction/final-mall.jpg) · [Lineup](previews/art-direction/final-cast.jpg) · [Watch the swing](previews/art-direction/Quad-Run-09.mp4)

Version 0.9 brings the camera closer over the shoulder and widens the view during fights and jumps. The cast has new faces, hairstyles, clothes, shoes and poses. The quad has new masonry, palms, jacarandas, planters and signs. Students on the steps and benches are decorative and never join a match. The 0.8 HUD and map are unchanged.

The stills arrange the camera, characters, loot and storm to match the reference. The 11-second clip uses scripted movement on the quad and shows the swing at half speed. In the older version shown here, each round drew a fresh map, starting positions and supplies. The painted references stay outside the 3D scene.

## Find your way around

Hold **Tab** or **View** in a match or in free walk to open the map. The gold diamond marks the current check-in spot during a match. The match clock keeps running while you look.

The 384 × 384 m arena has a single street plan centered on Orange Circle. All 24 fighters and the loot get fresh placements each round. See the [overhead view](previews/fixed/blocks.jpg), [free-walk map](previews/fixed/center/town/walk-map.jpg) and [match map](previews/fixed/center/town/match-map.jpg).

## Campus tour

Select **Campus Tour** on the roster or press **T** (Y on a controller). Use the arrow keys or D-pad to visit all 15 locations. Space or A cycles three views at each stop. L or X toggles dusk. Esc or B returns to your chosen character.

- **Bibber** has a curved walk, a red door and a diamond window. **Hell House** has a rose-colored garage and a white gable.
- Look for the tile roofs and stone entry at **Villa** and the low stucco frontage and palm at **Cambridge**.
- **Chapman Grand** has an angular corner entrance and balconies. **Chapman Court** has a central arch and dark awnings.
- **Chapman University** has three tour views covering Memorial Hall at Williams Mall, Attallah Piazza and Leatherby Libraries.

[Compare the reference photos with 21 game views](references/index.html). Each location folder has a REFERENCE.md file with credits, Maps links and notes on approximations. Reference photos stay outside the game bundle.

## First match

Choose a brother with 1–4 or the arrow keys and press Enter. Your starting spot is random. If you choose Dylan J, tap Space as the yellow seam crosses the center mark three times, or press Tab to skip his timing challenge. The arena waits for you.

The lift rises 34 meters from a dark shaft. Press Space, click or tap A on a controller to jump to the surface. Everyone stays put for the voiced five-second countdown. Movement, damage, looting and the match clock start on **GO**.

[Watch Braeden’s lift and victory](previews/arena/Victory.mp4) · [Iggy’s opening and a sample podium](previews/AEPUAH-0.8.mp4) · [Lift](previews/arena/shaft.jpg) · [The hatch](previews/arena/overhead.jpg) · [Countdown](previews/arena/five.jpg)

Press **E** to open a chest, then **E** to take the item or **Z** to leave it. Click a card if you find a chapter upgrade. The fight keeps going while you choose. Green plus signs mark healing pads. Pick up a heal with E, switch stacks with J and use the selected item with H. During the party, follow the purple minimap diamond to Cambridge for extra loot. Get within eight meters of each gold objective to check in and earn health and charge. The circle on your map shows the safe area. Outside it, paper fines drain your health.

Stay clear of the Registrar’s red circle. Jump or dodge as the inner ring expands. The last of 24 fighters standing wins. You face the other three named brothers and [20 numbered rookies](previews/neighborhood/jerseys.png). Rivals explore their own blocks and look for nearby supplies. The safe circle narrows continuously through four phases, ending near the quad. A full match usually takes about five minutes. Your run ends when you are eliminated. Iggy’s blue echo is a temporary decoy.

| Action | Keyboard and mouse | Gamepad |
| --- | --- | --- |
| Move and look | WASD and mouse or arrows | Left and right sticks |
| Walk | Hold Option while moving | Tilt the left stick gently |
| Sprint | Hold Shift | Hold left stick click |
| Jump or mantle | Space, hold or tap again at a ledge | A, hold or tap again |
| Dylan J’s web swing | Hold Q, release to let go | Hold LB, release to let go |
| Dylan J’s rival grapple | Tap Q on a marked rival | Tap LB on a marked rival |
| Dylan J’s uppercut or aerial stomp | F | RB |
| Swing Practice or return to roof | P | X |
| Roll or air dash | Double-tap Shift or press Ctrl | B |
| Attack | Left click | RT |
| Guard | Hold right click | Hold Y |
| Open, inspect, take or swap | E | X |
| Leave an item on the ground | Z | D-pad right |
| Choose an upgrade | Click a card, Q / F / R or 1 / 2 / 3 | LB / RB / LT or D-pad and A |
| Dismiss upgrade cards | Esc or Z | X |
| Use cape or send cops | G | D-pad left |
| Use selected heal | H | D-pad up |
| Select next heal | J | D-pad down |
| Loot guide while paused | I | X |
| First and second powers | Q and F | LB and RB |
| Ultimate at full charge | R | LT |
| Neighborhood map | Hold Tab | Hold View |
| Pause and controls | Esc | Start |
| Music or full screen | N or F11 | — |
| Restart from results | Enter | A |
| Roster from pause or results | M | Y |

## Chests and chapter upgrades

All [sealed chests](previews/loot/loot-chest.png) look alike. Open one to [reveal its contents](previews/loot/loot-open.png). A swap leaves your old item in the open chest. Carry one active item, one pet and one stack of each healing item. Collect as many different passives as you like. Press **Esc** then **I**, or **Start** then **X**, to check equipped items in the [loot guide](previews/healing/guide.jpg).

Each of your two powers and your ultimate starts at **level 1**. Take a chapter collectible to see [three upgrade cards](previews/loot/loot-choice.png). Each card shows two base stats before and after the upgrade. Click one to add a level, up to **level 3**. A [beam and glow](previews/loot/loot-level.png) mark the change. The three pips under each power show its level for the rest of the match.

**The fight stays live.** You can move, guard or dodge while choosing. Rivals can still hurt you. The item stays reserved while the cards are open. Leaving the pickup area, dismissing the cards or getting eliminated frees it for anyone to take. You can also choose with the arrow keys and Enter.

The nine chapter collectibles are the Rush Bid, Founder's Pin, House Key, Chapter Gavel, Pledge Book, Rush Pennant, Alumni Ring, Chapter Charter and Formal Invitation. All nine appear every match. All nine equipment items also appear every round. Look near porches, garages and campus paths. The first chest you face holds an upgrade. The Cambridge party adds two caches around the property. Eliminated rivals can leave a visible item if there is room. Random chest rolls have a 38% chance to contain a chapter item.

| Fighter | Q | F | R |
| --- | --- | --- | --- |
| Dylan J | 1 / 2 / 3 starts, 7 / 6 / 5 seconds per recharge, free airborne links | Stronger uppercut and wider, stronger stomp | Longer Beast Mode with a larger speed bonus |
| Iggy | Wider, stronger sound wave | Longer decoy life and wider lure radius | 18 / 22 / 26 m targeting range and 38 / 48 / 58 landing damage |
| Braeden | 5.2 / 6.5 / 8 m cloud for 5 / 6 / 7 seconds | More damage and longer stun | Longer double cloud and stronger ticks |
| Dylan M | Longer cover and more damage blocked | Longer target range and more damage | Faster casts and more damage per cast |

Activating an ultimate replaces the radar for one second with a narrow diagonal portrait and speed lines along the edges. See [Dylan J](previews/loot/ultimate-0.png), [Iggy](previews/Triple-Twister.mp4), [Braeden](previews/loot/ultimate-2.png) and [Dylan M](previews/loot/ultimate-3.png).

## Equipment and healing

| Rarity | Active items | Passives and pets | Other loot |
| --- | --- | --- | --- |
| Rare · blue | — | Slightly Less Cheesy Pizza, Leia, PUAH Shark | Pupperonies |
| Epic · purple | — | Fogel's Stick, Kiara, Dolphins Jersey | Joint, Protein Powder, chapter collectibles |
| Legendary · gold | Superman's Cape, Homelander Cape, Charles's Harddrive | — | Shrooms |

The first equipment pickup from a chest restores stamina, cuts four seconds off both power cooldowns and gives 20, 28 or 38 ultimate charge by rarity. The damage boost is 20% for 7, 10 or 14 seconds. Swapping the contents again gives no extra bonus.

### Active items

- **Superman's Cape** lets you [fly](previews/loot/loot-sky.png) where you look. Move forward and aim down to descend. Touching down [slams the ground](previews/loot/flight-slam.png) for 42 base damage in a 7.5 m radius. Press the same button again for a quick dive. The cape takes 11 seconds to recharge.
- **Homelander Cape** lifts you up with a [flag trail](previews/loot/flight-trail.png), then automatically fires [twin eye beams](previews/loot/flight-laser.png). Aim for up to six hits over 2.4 seconds. You land automatically. The beams reach 32 m and recharge in 9 seconds. Each cape has an original music theme.
- **Charles's Harddrive** puts a [marker over the target](previews/loot/loot-lock.png) when you aim at a visible rival within 36 m. Press G to send two officers after them. Each has 100 HP and uses the rookie combo. They pursue that rival until defeated or the rival dies. A successful call starts a 120-second cooldown.

### Passives and pets

**Fogel's Stick** automatically adds 30% reach to combos, ranged abilities, area effects and pet attacks. You can use a cape or the harddrive at the same time.

[Kiara, Leia and PUAH Shark](previews/loot/pet-group.png) follow you and attack on each beat of your basic combo. Each beat picks an angle for the [extra hit zone](previews/traversal/Pet-reach.png) and keeps that angle from preview through windup while you aim at the same opponent. Leia swipes in a square. Kiara and the shark hit in a circle. The pet can connect even when your own attack misses. Equip Kiara and the slam cape together to get [Krypto Kiara](previews/loot/pet-frost.png). Her frost breath traps rivals in ice for just under a second, even when the cape is folded.

**Dolphins Jersey** adds damage in proportion to missing health. Half health gives +15%, rising toward +30% as your HP falls. **Slightly Less Cheesy Pizza** has a 10% chance per damaging hit to splash [Easy on the Cheese](previews/loot/loot-pizza.png) along the edges of the target’s screen for 1.35 seconds. Affected bots also have trouble spotting distant targets.

### Healing pads

Look for [green crosses along sidewalks](previews/traversal/supply-street.jpg) near the starting lifts and destinations. The 57 pads include 32 [Pupperonies pairs](previews/traversal/supply-pair.jpg), 16 Joints, 8 Protein Powders and 1 Shrooms. A pair restores 30 HP across two uses. If you already have three, [take one](previews/traversal/supply-take-one.jpg) and [the other stays](previews/traversal/supply-remainder.jpg). A full stack leaves the pickup on the ground. Taking a new item selects it. Emptying a stack selects the next available one.

| Item | Carry limit | Effect |
| --- | ---: | --- |
| [Pupperonies](previews/healing/pupperonies.jpg) | 4 | Instantly restores 15 HP, up to your current maximum. |
| [Joint](previews/healing/joint.jpg) | 2 | Restores 1 HP every half second for 60 seconds, capped at 100 HP. Two effects can run together. Each keeps its own clock. |
| [Protein Powder](previews/healing/protein.jpg) | 1 | Instantly restores full HP, including any extra maximum HP. |
| [Shrooms](previews/healing/shrooms.jpg) | 1 | Restores full HP and grants five seconds of immunity, including protection from fines. |

Pupperonies and Protein Powder stay in your inventory at full health. The green timer above your items shows the current healing rate and the time until the next Joint expires. Time at full health still counts.

### Shrooms

[Orbiting mushrooms and bright trails](previews/weight/shrooms-rival.jpg) identify an affected fighter. They turn [gold for a good trip or red for a bad trip](previews/weight/shrooms-outcome.jpg).

- **Normal, 80%**. The effects end after five seconds.
- **Good trip, 10%**. You gain a 10% stat boost for the rest of the match. It increases maximum HP and stamina, stamina recovery, movement speed, damage, charge gain and power recharge speed.
- **Bad trip, 10%**. [Evil mushrooms](previews/loot/loot-fear.png) close in and your next damaging hit within 10 seconds deals double damage. A [dark double](previews/loot/cops.png) always appears and hunts you with rookie attacks for up to 18 seconds. If it lands the finishing blow, the results screen reads [Ego Death](previews/loot/loot-death.png).

The gameplay previews use staged positions and inputs in the game engine.

## Combo timing

**Use an ability during a combo.** Press **Q, F or R** on the keyboard or **LB, RB or LT** on a controller while a hit is in progress. The current strike makes contact before the power takes over. The last available power you pressed gets the opening. Hold left click or RT to keep the sequence going. You can also tap attack during the power or within **0.30 seconds** of recovery to queue the rest. A web swing waits for release and a slam waits for landing. A finisher completes its recovery before the power starts.

Tap the attack button for two hits, or hold it for a quarter second or tap again to queue the third hit and the finisher. The full sequence costs 43 stamina. An empty stamina bar or a well-timed enemy block can cut it short. A new chain takes a fresh press. A short hit count appears above your portrait during a combo.

Keep moving with WASD or the left stick while attacking. The floor marking follows you until contact. A wedge shows a swinging arc, a rectangle shows a straight lane, and a circle marks either a spin around the fighter or a slam farther ahead. An [airborne attack](previews/loot/loot-air.png) shows the strike at your height and its footprint below. An opponent’s body can overlap the edge of an attack even when their center is outside. Obstacles block hits. For an expanding shockwave, dodge through the moving edge or stay beyond the outer marking.

**Perfect parry.** Face an incoming attack and start blocking in the final 0.21 seconds before contact. A perfect parry cancels the attacker’s combo and stuns them for one second. Watch for spinning stars above their head. A held block absorbs most incoming damage from the front. The [shield bubble](previews/loot/loot-block.png) [cracks](previews/loot/loot-cracks.png) as hits drain stamina and [shatters](previews/loot/loot-break.png) when your guard breaks. Release block to recover stamina.

**Air dash.** Jump with Space, steer with WASD and double-tap Shift for one midair dash. A dash costs 18 stamina in the air and 22 on the ground. Ground dodges and air dashes protect you through the entire animation. Touch down to reset the air dash. You can attack during a jump, jump during a combo, or press attack while dashing to strike on exit. Dashing out of an airborne combo cancels the current move. Both ground dodges and air dashes leave brief, color-coded echoes of your actual movement.

### Who to pick

- **Dylan J** swings two dumbbells, then squats and throws a barbell down an 8.2 m lane. The weights hit as they travel. Hold Q on a white ring to swing or tap Q on a rival to grapple. Press F to uppercut or use it in the air for a landing shockwave. Beast Mode restores stamina and refreshes web swings on landing.
- **Iggy** starts with a narrow High Note, sweeps the mic, kicks straight ahead and finishes with a 3.8 m spin in all directions. His dodge is a turning hop. He pushes rivals back with a note, then sends a singing decoy to lure bots away. Triple Twister launches the marked rival across the map.
- **Braeden** swats, releases a cloud around himself, kicks down a lane and slams a 2.2 m circle centered 2.55 m ahead with Rage Quit. He slides low to dodge. Q spreads a damaging odor. F marks a spot with a swarm. Lord of the Flies creates a second cloud near the last mark.
- **Dylan M** directs two spirits from his keyboard. His combo alternates straight lines and forward bursts, ending with Deploy at 6.55 m. His ground dodge is a quick sidestep. He projects an amber guard and sends a teal helper toward opponents. Run in Parallel does both. Stand still to keep it running.

### Victory ceremony

The winner lifts the cup between the last two opponents eliminated. Each finalist has two pages of results. Press Tab, controller X or **More Stats** to switch pages. Damage excludes overkill and hits against summoned fighters. Assists include damage during the 12 seconds before a rival falls. Dodges and parries count when they stop a hit. Distance tracks horizontal movement.

[Podium and match totals](previews/arena/podium.jpg) · [More stats](previews/arena/stats.jpg)

Use Enter or controller A to play another match. Press M or controller Y to return to the roster.

### Scope

The arena places landmarks from Orange and Anaheim in a fictional neighborhood. Saved Google Maps street views in references/ informed the palm-lined streets, driveways, curbs, utility poles and houses. Interiors, hidden sides, roof details and proportions are artistic estimates. Equipment and stat boosts last for one match. The game is single-player and has no save system. The cast uses articulated Blender models, vertex shadows and a fabric shader. Some poses can clip, and the models and architecture are stylized approximations. The current architecture shots live in previews/locations/. Earlier gameplay captures show the previous arena. The 0.8 reels combine scripted openings, short landmark shots and separate simulated matches’ final standings. The Braeden clip uses the winning lineup from previews/arena/finalists.json. During the lift the model travels in a shaft while the physics body waits at the surface. A perspective transition joins the last meter to the street. The combat clip in previews/AEPUAH-0.3.mp4 uses scripted inputs and opponents placed for visibility in the game engine.

## Project files

[Performance measurements and release tests](PERFORMANCE.md)

- Godot 4.5.1, standard build, native Metal rendering. The entry point is game/project.godot. Godot launches directly through its command line.
- Blender 4.5.5 LTS. Use [heroic/blender/actors.py](heroic/blender/actors.py) to regenerate the current cast. The legacy generator in blender/actors.py also provides helper functions for blender/rookies.py. Godot imports GLBs on rescan and poses their joints in game/avatar.gd.
- game/locomotion.gd handles foot placement, stride timing, hip rotation and arm swing. game/health_feedback.gd tracks actual HP changes for game/hud.gd and game/health_marker.gd. game/healing_props.gd builds the healing pickups. game/trip_effect.gd manages the orbiting mushrooms.
- game/web_aim.gd checks the camera ray, snap points and line of sight. game/web_swing.gd applies the tether and game/web_tuning.gd holds its parameters. game/dylan_pose.gd, game/dylan_camera.gd and game/dylan_combat.gd drive Dylan’s animation, view and abilities. See [the review](DYLAN_J.md) for replay and test commands.
- game/pose_blend.gd blends the rig poses. game/garment_fit.gd supplies rotations to the clothing and outline shaders. game/hand_props.gd builds the controller and web, and game/assistant_model.gd builds the companions. tools/motion_test.gd and tools/weave_test.gd cover transitions and input timing.
- game/neighborhood.gd defines a fixed street grid and property list. game/campus.gd builds the campus, places the homes and residence halls from game/locations/ and registers collision geometry. game/neighborhood_map.gd caches the street and building map for each layout. The tour and tools/location_photos.gd use the same camera presets in game/locations/tour.gd.
- game/main.gd owns events, inputs, AI decisions and match flow. game/rival.gd handles movement and abilities. game/iggy_ultimate.gd handles the heel clicks, tornado pickup and flight. game/powers.gd supplies the stats for both combat and the upgrade cards. game/melee.gd defines the shapes, ranges and timings. game/toss.gd handles the traveling barbell, game/gym_props.gd builds the gym equipment and game/afterimages.gd records dodge poses. game/round_layout.gd chooses starting positions, caches and storm centers. game/intro.gd and game/launch_lift.gd stage the opening. game/podium.gd, game/podium_cast.gd and game/podium_stage.gd handle the ceremony. game/show.gd and game/action_fx.gd handle effects and sound. game/hud.gd draws menus, icons and the live minimap. game/ultimate_cut_in.gd masks the face portraits. game/guard_shell.gd builds the breakable shield. game/finishing_fx.gd fades the web, echo, assistants and stage light.
- The 24 fighter bodies retain their colliders and rigs between matches. game/crowd_skin.gd combines each rookie rig into a single skinned mesh. Distant pose updates are staggered while movement and hits run at full speed. The game reuses effects, loot, decoys and projectiles. Large displays use a scaled 3D render with a native-resolution interface.
- game/loot.gd lists the item names, tiers and effects. game/gear.gd manages each fighter’s inventory and timed effects. game/flight.gd controls both capes. game/companion.gd and game/companion_mesh.gd animate the three pets. game/summons.gd creates and retires officers and doubles.
- tools/sound.py and tools/cape_music.py synthesize the music and effects locally. The opening uses a recorded synthetic announcer in game/sound/launch_count.wav. No speech service is needed during play. The portraits use the approved roster art. The Anton font license is in game/art/Anton-LICENSE.txt.
- The Applications copy is a local snapshot. Future edits should be tested from source, exported and then installed. This build is locally signed and has not been notarized for distribution.

### Rebuild from this folder

```sh
# Optional. The Heroic export goes to heroic/variants/C for review.
CAST_DIRECTION=C "$HOME/Applications/Blender.app/Contents/MacOS/Blender" --background --factory-startup --python-exit-code 1 -P heroic/blender/actors.py
# The rookie generator replaces the four rookie models in game/models.
"$HOME/Applications/Blender.app/Contents/MacOS/Blender" --background --factory-startup --python-exit-code 1 -P blender/rookies.py
# Check 12 rounds, controls, combat, loot, pets, flight, summons and four matches before export.
./tools/check-and-build.sh
# Uncapped Metal stress run. Omit -- --packed for the regular layout.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --disable-vsync --script ../tools/benchmark.gd -- --packed
# Capture staged item previews in /private/tmp.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --resolution 1440x810 --script ../tools/loot_photos.gd
# Refresh the lift shots and replay the winning stats saved with the gallery.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --script ../tools/arena_photos.gd
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --script ../tools/arena_reel.gd -- --stills
# Update the idle poses and test their exits on the chase camera.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 --script ../tools/motion_review.gd -- merged
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --resolution 1280x720 --script ../tools/live_idles.gd
# Refresh the current portraits and hands while keeping the 0.11 comparisons.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --resolution 1760x990 --script ../tools/cast_review.gd -- detailed
# Capture the current cast and web launch without replacing the 0.9 gallery.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --resolution 1672x942 --script ../tools/art_review.gd -- current
# Refresh gameplay and reference previews.
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --script ../tools/neighborhood_photos.gd
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --path game --audio-driver Dummy --fixed-fps 60 --resolution 1440x810 --script ../tools/location_photos.gd
```

The build script uses the installed Godot macOS template and creates the local bundle in this folder. No editor plug-in, API key, live AI, or online service is needed to play.
