# Orange on foot · AEPUAH! The Game 0.14.2

[Latest Mac ZIP](../AEPUAH-v0.14.2-macOS.zip) · [Photo guide](previews/world/index.html) · [Full walking test](previews/world/logs/sprint/grounded/walk-345123-0.log) · [Patch checksums](previews/world/logs/sprint/sha256.txt)

**0.14.2 collision update.** The street now catches feet when the physics engine misses a ground contact. The sloping collision boxes at Dodge end between the handrail posts. The app is installed alongside 0.14.1. The clean export, extracted ZIP and installed copy passed signature verification. The walkthrough launcher uses 0.14.2. The gallery, six-layout review, match results and rendering costs below describe 0.14.1. The patch changes collision only.

In the photographed layout the new walking pass reached **438 checkpoints**, crossed **177 doors** and traversed **17 stair runs** in both directions. At maximum running speed [Dylan J](previews/world/logs/sprint/grounded/345123-0.log) and [Iggy](previews/world/logs/sprint/grounded/345123-1.log) passed. [Braeden](previews/world/logs/sprint/grounded/345123-2.log) clipped a corner at the park and [Dylan M](previews/world/logs/sprint/grounded/345123-3.log) caught furniture in house 560. Releasing sprint a metre before each turn exposed two more tight lines downstairs at [Dodge](previews/world/logs/sprint/grounded/brake-345123-3.log) and inside [Antiques](previews/world/logs/sprint/grounded/brake-345123-2.log). The automated runner tries the same direction for 39 ticks before failing. These are open issues at speed. Walk around the corners for now.

Across [all six updated walking runs and eight sprint tests](previews/world/logs/sprint/patch.csv), five walking runs passed outright. All six reached all 2,628 checkpoints and recorded 1,062 two-way doors and 102 stair runs in both directions. On the return in [layout seed 130152](previews/world/logs/sprint/grounded/walk-130152-0.log), the runner caught the corner of an antique store display. A [repeat on the same layout](previews/world/logs/sprint/wide-130152-0.log) moved the walking line 42 cm further into the aisle. The runner then completed all 444 checkpoints, 180 two-way doors and 17 staircases without a failure. The furniture remains in place. Leave a little extra room on that turn.

**All four fighters completed the wider sprint route.** The runner kept clear of the desk, used the open side of the plaza around the bike rack and tree, and gave the display and study more room. Each fighter reached 438 points, passed 177 doors twice and traveled up and down 17 staircases without a failure. See [Dylan J](previews/world/logs/sprint/plaza-345123-0.log), [Iggy](previews/world/logs/sprint/plaza-345123-1.log), [Braeden](previews/world/logs/sprint/plaza-345123-2.log) and [Dylan M](previews/world/logs/sprint/plaza-345123-3.log). Only steering changed on this repeat. The original narrow approaches can still catch a sprinting player.

The patch passed [73,533 location](previews/world/logs/sprint/locations.log), [3,300 surface](previews/world/logs/sprint/surfaces.log), [52 traversal](previews/world/logs/sprint/traversal.log) and [1,069 combat checks](previews/world/logs/sprint/combat.log). The [updated launcher test](previews/world/logs/sprint/guide.log) verified all 54 arrival positions and held W through each of the 52 building entrances. The game pack in the installed app matched the [frozen project](versions/0.14.2/README.md) export byte for byte. Use the installed app or ZIP on Mac. Desktop sync adds Finder metadata to the intermediate app inside the project.

## 0.14.1 world review

[Mac release](../AEPUAH-v0.14.1-macOS.zip) · [64-second film](previews/world/Orange-on-foot.mp4) · [Walk the photographed layout](Walk%20the%20photo%20map.command) · [Photo map](previews/world/index.html) · [Compare 28 views](previews/world/index.html#compare/0) · [Every address](previews/world/sites.csv) · [Every door crossing](previews/world/doors.csv) · [Source snapshot](versions/0.14.1/README.md)

At the roster, choose any fighter and press **V**. You start on campus in first person with no AI, storm, timer or combat HUD. Use **WASD** and the mouse, **Shift** to run, **Alt** to walk slowly and **Space** to jump. Nearby doors swing open automatically. **L** switches daylight and dusk on a walk. **V** changes perspective, including in matches. **Esc** pauses and **M** returns to the roster from pause. The ordinary match controls and HUD are preserved.

**To follow the photos**, open the [local launcher](Walk%20the%20photo%20map.command) on this Mac. It uses the included project and Godot 4.5.1. Press **V** at the roster before starting a match. Type **10** and press **Return** for Dodge, **3** for Grand and the stairs to Unit 201, or **315** for the record collector. Brackets cycle through addresses in number order. Only this launcher provides numbered shortcuts. The installed game keeps randomized rounds.

The [walking loop](previews/world/index.html#memorial/Arrival/walk) starts at Memorial Hall. Follow the white line around the map or use the gold segment and distance to the next stop. The [route list](previews/world/circuit.csv) follows walking order. Each arrival photo shows the direction you face on arrival via the launcher. The guide runs in a browser alongside the game and leaves the HUD alone.

**A good first walk** starts in Memorial Hall. Go behind the curtain, take the stairs to the dress circle, then head north to the red carpet at Dodge. Follow the same road east to Citrus Market. Walk around the east edge to the skate park, then south to the fountain and the two shops. The train platform and café are on the west edge. The seven original destinations move between rounds. The new stops stay on the perimeter and have no new game markers.

The playable square grew from 312 to 384 metres across, a **51.5% increase in area**. The photographed round contains **52 enterable buildings**, including the detached railway workshop, 38 bungalows and five new buildings. An outdoor park and a street circuit bring the test register to 54 sites. No registered building was inaccessible in the six release layouts. The apartment towers have authored suites and public floors. Repeated facade windows do not each lead to a separate apartment.

![The offline map and the Dodge lobby](previews/world/guide.png)

## Building register

Use the names to open each gallery. Each line gives the minimum documented design passes for that site or shared building family before the release sweep. The 17 numbered joint review folders cover different subsets. The six final layout tests are separate from those reviews. Door counts include internal doors. The controller passed **every listed door in both directions** and climbed and descended each stair run. Open passages do not add to the door counts.

|Location and owner|Passes|Doors / stair runs / checkpoints|What to find|
|---|---:|---:|---|
|[Memorial Hall](previews/world/index.html#memorial) · Lead|4+|3 / 3 / 9|Three entry routes, auditorium and stage, organ pipes, rehearsal piano, green room, gallery and balcony.|
|[Leatherby Libraries](previews/world/index.html#library) · Lead|4+|1 / 2 / 9|Three floors from the rotunda and card catalogue to the reading tables, atlases and first edition.|
|[Van Bibber](previews/world/index.html#bibber) · homes13|4|4 / 0 / 9|Ranch with a diamond bay, reading nook, seed archive, pressed flowers, citrus kitchen, bedroom, bath and paths to the grove.|
|[Bibber workshop](previews/world/index.html#garage) · homes13|4|1 / 0 / 3|Enter the detached garage from the side. Look for the delivery bike, paint bench and derailed fruit wagon.|
|[Villa](previews/world/index.html#villa) · homes13|4|5 / 0 / 11|Terracotta court, sale, kiln and throwing studio. The sketches reappear in the finished ware. Bedroom, bathroom, kitchen and rear arbor.|
|[Cambridge](previews/world/index.html#cambridge) · homes13|4|6 / 0 / 11|A garage ping-pong match, Cambridge FM, study notes, laundry and a club picnic beyond the kitchen.|
|[Hell House](previews/world/index.html#hell) · homes13|4|5 / 0 / 12|Embers behind a dark grate, record and ticket stubs, suspicious dinner menu and scorched pie. Guitars occupy the garage and the rear patio is shaded.|
|[Grand](previews/world/index.html#grand) · apartments13|4|7 / 3 / 26|Four floors, reception, parcels, laundry, Unit 201, recording suite, pool room, film night and rear parking.|
|[Court](previews/world/index.html#court) · apartments13|4|6 / 4 / 22|Five floors of tea service, clay, performance, a shared residential suite and an indoor citrus garden. Look for the seed exchange.|
|[Dodge College](previews/world/index.html#dodge) · dodge13|5+|12 / 2 / 28|Marion Knott Studios, screening theater, red-carpet lobby, edit and Foley rooms, storyboard lab, sets, green cove, faculty and student spaces. Three levels and a rear service route.|
|[Citrus Liquor & Market](previews/world/index.html#market) · dodge13|4+|3 / 0 / 12|Worn storefront, glowing window signs, parking stops, snack aisles, glass coolers, fountain drinks, till, returns and receiving.|
|[Orange depot café](previews/world/index.html#depot) · homes13|4|5 / 0 / 16|Clay arcade, ticket hall, coffee bar, forgotten luggage, cook line, jukebox, washroom and train platform.|
|[Citrus Soda Fountain](previews/world/index.html#soda) · apartments13|3|3 / 0 / 8|An old pharmacy converted into a shake shop with cherry booths, counter, jukebox, kitchen and storage.|
|[Orchard Antique Mall](previews/world/index.html#antiques) · apartments13|3|2 / 0 / 10|An antique dealer's repair bench behind the clock booths, appraisal area, gramophone, record bins and vintage den.|
|[Bungalows 00–37](previews/world/sites.csv) · Lead|4+|114 / 0 / 228|Each has two exterior doors, one internal door, parlor, bedroom, bath, kitchen, hobby workshop and a yard. Each bungalow has eight walkthrough views and an arrival photo.|
|[Recreation park](previews/world/index.html#park) · dodge13|3+|0 / 3 / 13|Outdoor courts, bleachers, practice cart, picnic area, stickered rails, curved banks and the 714 mural.|
|[Streets and Plaza](previews/world/index.html#boulevard) · Lead|5+|0 / 0 / 11|Cypress, parking, railway, Old Towne storefronts, walking circle and fountain. This entry groups several outdoor routes.|

### Jackson's Shithole · Grand, second floor, Unit 201

From the front desk take the first stairs and follow the door sign. The kitchen has a stained wall behind the [sink](previews/world/walks/final/grand-Dish%20pile.jpg), dirty dishes, spills, a loaded fridge, leftovers, piled trash and flies. The [lounge](previews/world/walks/final/grand-Couch%20surf.jpg) has crushed cans, upholstery stains, clothing, cables and a TV. The [tape collector](previews/world/walks/final/grand-Tape%20collector.jpg) and [gamer](previews/world/walks/final/grand-Respawn%20room.jpg) have separate bedrooms, laundry, beds, desks and storage. Check the [bathroom](previews/world/walks/final/grand-Mildew%20bath.jpg) for residue, tired towels and the shower curtain. The mess sits off the main walking line. This apartment and its occupants are fictional.

### Evidence by address

[All 54 sites](previews/world/sites.csv) includes each bungalow's house number, hobby, yard, map center, checkpoint count and gallery address. The bungalow numbers correspond to the photographed seed only. The photo guide serves the full set of **620 first-person views**, including 54 arrivals and 566 walkthrough photos. It works offline. The optional real-world source links open online.

|Original and replacement views|v0.12.0|v0.14.1|
|---|---|---|
|Overall layout|[Before](previews/world/before/aerial.jpg)|[After](previews/world/after/aerial.jpg)|
|A residential parcel|[Before](previews/world/before/bungalow-0.jpg)|[After](previews/world/after/bungalow-0.jpg)|
|Hell House|[Before](previews/world/before/hell_house-1.jpg)|[After](previews/world/after/hell_house-1.jpg)|
|Grand|[Before](previews/world/before/chapman_grand-1.jpg)|[After](previews/world/after/chapman_grand-1.jpg)|
|University|[Before](previews/world/before/chapman_university-1.jpg)|[After](previews/world/after/chapman_university-1.jpg)|

The [slider](previews/world/index.html#compare/0) covers all 28 pairs, including three camera angles at each original destination and six bungalows. Both overhead frames disable distance limits for legibility. New buildings and previously sealed rooms have no matching original interior. [Home and depot reviews](WORLD_HOMES.md), [apartments and shops](WORLD_APARTMENTS.md), [film school, market and park](WORLD_ORANGE.md) and [the work log](WORLD_PROGRESS.md) include earlier submissions, corrections and more photos.

There are also **190 room and entrance comparisons** between 0.14.0 and 0.14.1. Open the [record collector's parlor](previews/world/index.html#home01/parlor/compare) and drag the slider across the curtains, low table, rug and record. All 38 bungalows have this view plus the porch, bedroom, kitchen and bathroom. The [film](previews/world/Orange-on-foot.mp4) cuts between 21 in-engine scenes. The [playback test](previews/world/logs/playback.log) decoded a sample from every scene and checked both 64-second tracks.

## Real Orange and the changes made for play

- **Dodge.** [Chapman](https://www.chapman.edu/dodge/contact-us/index.aspx) identifies Marion Knott Studios at 283 N Cypress. I compared the [May 2025 street approach](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=33.7911433,-117.8563822&heading=115&pitch=12), [architect's gallery](https://bastienarchitects.com/projects/chapman-university-marion-knott-studios-2/) and [renovated lobby](https://www.thepanthernewspaper.org/getting-settled-at-chapman/extreme-makeover-dodge-lobby-edition) to the [in-game entrance](previews/world/orange/Dodge-Cypress.jpg), [roofline](previews/world/orange/Dodge-aerial.jpg) and [lobby](previews/world/walks/final/dodge-lobby.jpg). Revisions restored the stepped sign, lettering, glass bays, palm, planters, barrel roofs, canopy and marquee. The plan compresses an estimated 80 × 55 m footprint to a 68 × 30 m block. The stair is mirrored and the theater capacity, upper floors, sets, parking and nearby streets are interpretations. The [angle-by-angle comparison](references/orange/Dodge.md) links the original photographs.
- **Old Towne.** Compare the [Orange Circle fountain](https://commons.wikimedia.org/wiki/File:Orange_Circle_Central_Fountain-15.jpg) with the [in-game fountain](previews/world/walks/final/boulevard-Fountain.jpg). The low basin, raised centerpiece, lamps, paths and planting sit on a smaller island. The [city's historic standards](https://www.cityoforange.org/home/showpublisheddocument/1946/637707834200900000#page=2) informed the storefront rhythm and residential setbacks. The [city depot plan](https://www.cityoforange.org/home/showpublisheddocument/290/637698181487070000#page=21) informed the [arcade and station](previews/world/homes/review4/inspection/depot_street.jpg). The shops, café, market, park and their occupants are original.
- **Houses.** Your supplied photos guided Bibber's gray siding, red door and diamond glazing, Villa's stone entry and clay roofs, Cambridge's sunburst garage, palm and front paving, and Hell House's pink projecting garage. See the [four street comparisons](WORLD_HOMES.md). Rear elevations, interiors, hobbies and personal stories are artistic interpretations. No measured floor plans were available.

## Streets, cars, light and sound

The inner layout keeps its shuffled blocks and connections. The perimeter adds back lanes, signed intersections, crosswalks, spaced road markings, segmented sidewalks, drains, planters, overhead infrastructure, citrus rows and irrigation, a rail line and a ring of foothills in place of the dummy skyline. The fountain and two shops anchor the south. The five yard types include laundry, seed beds, cards, hammocks and work yards. Ten resident themes range from a swim coach and tailor to a photographer and astronomer.

[Pickup](previews/world/walks/final/boulevard-Pick%20up.jpg) · [SUV](previews/world/walks/final/boulevard-Sport%20utility.jpg) · [Rear parking](previews/world/walks/final/grand-Parking%20aisle.jpg) · [Vehicle profiles](versions/0.14.1/game/world/fleet.gd)

The sample has 62 parked vehicles. Other tested layouts had 61–64. The eight shared shapes cover sedans, crossovers, older student cars, pickups, hatchbacks, vans, compacts and coupes. The chassis and glass follow the profile used for collision. Bodywork has clearcoat, tinted windows, seat backs, handles, mirrors, layered wheel rims, light clusters, license lettering and scuff details. Parking follows curb orientation, driveways, rear lanes and commercial spaces, with checks to keep intersections clear. Cars are stationary.

Interior finishes use textured floors and walls, fabric and grime shaders, framed prints, window trim, contact shading and room-specific colors. Nearby light sources share a pool. Outdoor detail and small furnishings fade with distance. A low synthesized room tone changes by location and fades outdoors. Background music keeps its existing control.

## Verification

The [route runner](versions/0.14.1/tools/world/walk.gd) places a real fighter at each route's outdoor start. It feeds movement vectors into the game tick and uses normal collision to follow the path, then runs the route backwards. This is automated controller driving. The camera turns to frame each photographed detail. The separate [input check](previews/world/logs/field14m.log) exercised the actual keyboard event path for all four fighters, the two views, free walk, lighting, pause, menu return and transition to a match.

|Seed and run log|Buildings|Checkpoints reached|Doors, both ways|Stairs, both ways|Cars|Failed|
|---|---:|---:|---:|---:|---:|---:|
|[345123 · photographed](previews/world/logs/sh-release.log)|52|438|177|17|62|0|
|[130152](previews/world/logs/w13-release-130152.log)|53|444|180|17|63|0|
|[1912345](previews/world/logs/w13-release-1912345.log)|52|438|177|17|62|0|
|[24](previews/world/logs/w13-release-24.log)|53|444|180|17|63|0|
|[4976991](previews/world/logs/w13-release-4976991.log)|48|414|165|17|61|0|
|[714283](previews/world/logs/w13-release-714283.log)|54|450|183|17|64|0|

Across [six layouts](previews/world/layouts.csv), 764,789 movement steps reached 2,628 checkpoints and passed 1,062 door instances in both directions. Checkpoints include rooms, props, stairs and outdoor views. Some rooms have several checkpoints. A checkpoint must be within 29 cm horizontally and 42 cm vertically. A door needs an actual change of side within its opening while open. Each stair needs travel through the middle in both directions. The [door register](previews/world/doors.csv) includes the building ID, number, width, local position in metres, exterior flag and directional results. In the photographed layout the engine marks 102 as exterior and 75 as internal. Door coordinates follow the building's rotated frame. The detached workshop shares Bibber's origin.

Earlier failures exposed a narrow bedroom, an obstructed Court route and a rare fall through the upper floor at Dodge. Moving furniture, separating collision bodies and catching missed floor crossings resolved the tested failures. The final Dodge endurance checks for [Dylan J](previews/world/logs/w13-end-0.log), [Iggy](previews/world/logs/w13-end-1.log), [Braeden](previews/world/logs/w13-end-2.log) and [Dylan M](previews/world/logs/w13-end-3.log) ran 174,080 additional steps. On the measured upper-level flat segments, the largest downward deviation was under 8 mm. Earlier diagnostic logs remain in [iteration](previews/world/logs/iteration).

[Suite A](previews/world/logs/regression/riga.txt) and [Suite B](previews/world/logs/regression/rigb.txt) passed 263,087 checks across 28 suites, plus a [four-fighter control test](previews/world/logs/regression/controls.log). The [installed Mac app](previews/world/logs/installed.log) completed four headless simulated matches in 301.5, 301.9, 298.7 and 294.9 seconds of game time, each with one survivor and a podium result. Mean duration was 299.2 seconds.

### From the sidewalk to the rooms

- **The whole neighborhood.** The [route planner](versions/0.14.1/tools/world/circuit.gd) uses a half-metre grid and favors streets. Starting at Memorial Hall, each fighter walked all 54 outdoor legs and returned to the start without repositioning. Each run took 28,990 movement steps over 2,383.1–2,383.2 m. The largest single step was under 9.5 cm. See [Dylan J](previews/world/logs/circuit-0.log), [Iggy](previews/world/logs/circuit-1.log), [Braeden](previews/world/logs/circuit-2.log) and [Dylan M](previews/world/logs/circuit-3.log).
- **From the photo guide.** Both the [headless](previews/world/logs/guide-entry.log) and [rendered](previews/world/logs/guide-metal.log) passes checked ground contact at all 54 shortcuts. At each of the 52 buildings the test held W from the arrival point until the fighter crossed the entrance. These separate tests start afresh at each stop.
- **Alternate fighters.** The [nine additional walkthroughs](previews/world/roster.csv) cover Iggy, Braeden and Dylan M in the photographed layout and the smallest and largest tested layouts. They reached another 3,906 checkpoints in 1,140,959 steps and passed all registered doors and staircases in both directions.
- **Vehicles.** The [parking tests](previews/world/fleet.csv) checked 375 parked vehicles of eight types across the six layouts. A fighter landed near each roof center and walked a short distance laterally in both directions. Maximum height error was about 2 mm. The [sample log](previews/world/logs/parking/345123.log) shows the vehicle mix. These checks cover the central roof surface only.

### Sprint stress after the release

[Guide controls](previews/world/logs/guide-ui.log) passed all 54 pins and forward and reverse legs, 620 gallery entries and 218 comparisons. The first [full-speed pass](previews/world/logs/sprint/345123-0.log) exposed a loss of ground contact at the skater’s bungalow (497) and a tight return by the Dodge rail. On [Iggy’s braking pass](previews/world/logs/sprint/braking/345123-1.log) the controller also went below street level by the plaza. These failures are specific to later stress tests. The walking results above still apply. The 0.14.1 archive predates those findings.

## Rendering cost

Apple M2 Pro, Godot 4.5.1, Metal Forward+, 1280 × 720, native scale. The [benchmark](versions/0.14.1/tools/benchmark.gd) disables the game's 90 FPS cap and requests VSync off. It simulates 24 fighters with abilities and HUD for 480 frames, discarding the first 120. These are wall-clock measurements. New-build values are medians across three runs of each case. The baseline is one run of each case.

|Run|FPS|Mean ms|95th percentile ms|99th percentile ms|Draw calls|Primitives|Nodes|
|---|---:|---:|---:|---:|---:|---:|---:|
|[0.12 normal](previews/world/logs/orange13-before-normal.log)|128.0|7.82|8.60|9.31|1,267|4.21M|3,421|
|[0.14.1 normal](previews/world/logs/orange14-verify2-normal.log)|117.6|8.50|9.23|9.78|1,337|4.40M|12,316|
|[0.12 crowded](previews/world/logs/orange13-before-packed.log)|127.0|7.87|8.75|9.80|1,378|4.85M|3,412|
|[0.14.1 crowded](previews/world/logs/orange14-verify1-packed.log)|114.1|8.76|9.54|9.80|1,449|5.08M|12,261|

Normal throughput fell **8.1%** and crowded throughput **10.2%**. Both averages remained over the ordinary 90 FPS cap on this Mac. [Normal 1](previews/world/logs/orange14-verify1-normal.log), [normal 3](previews/world/logs/orange14-verify3-normal.log), [crowded 2](previews/world/logs/orange14-verify2-packed.log) and [crowded 3](previews/world/logs/orange14-verify3-packed.log) complete the runs. A slower intermediate build ran at 111.7 and 102.0 FPS. The team batched interiors by address, reused materials and collision shapes, limited distant grass and props, pooled lights, updated nearby doors only, and retired detached collision bodies immediately on rebuild. These changes recovered part of the lost throughput.

The [solo sweep](previews/world/logs/inside14.log) rotated through 18 first-person views. Each had 60 warm-up frames, then 180 samples. Room averages ranged from 118.0 to 120.1 FPS, clustering around display refresh. The depot coffee view showed a 17.44 ms 99th percentile. Solo camera tests omit enemies and sound. They cannot predict crowded indoor combat or slower hardware.

## Remaining limits and next priorities

1. **Stress movement in real matches.** No blocked building or failed flight remained on the registered routes. These tests cover selected paths at walking speeds across six layouts. Opposing players squeezing through one moving door, knockback on stairs, high-speed movement, every roof seam and every possible seed still need stress tests. Bots rely on outdoor routing. They do not yet purposefully clear a building floor by floor.
2. **Broaden residential plans.** The cottages share four plan variants, ten occupation themes and five yards. Matching room families are still visible, especially bathrooms and workshops. Garage shutters are fixed. Access uses pedestrian or internal doors. The two tower interiors cover representative suites and common areas, with no private apartment behind every decorative window.
3. **Profile older hardware.** Interior geometry remains resident and collision bodies raise node count. Distant shelf detail fades, some glass is stylized and Metal reports an unsupported sampler LOD bias. Check memory, load times, indoor crowd frame times and shadow transitions on another GPU. This release has only been measured on the M2 Pro.
4. **Enrich the edges.** Add a loading crew or equipment in the long Dodge service aisle, more study materials upstairs at Leatherby, more varied market packs, and signs of wear at the soda counter. The court and skate park, theater projection, shop registers, fixed vehicles and train line are scenery. The new neighborhoods have no independent pedestrian schedules.

## What shipped

The [zip](../AEPUAH-v0.14.1-macOS.zip) contains the game. The [version directory](versions/0.14.1) keeps the corresponding Godot source, tools and app. The guide and reports live in this project. The app is ad hoc signed for local use. Signature verification passed before packaging, after extraction and after installation. [SHA-256 values](previews/world/logs/sha256.txt) cover the archive and game pack. Apple notarization was not performed.

The 0.14.1 build is installed next to the previous builds. I kept the world release separate from the parallel character and swing-practice work. It includes the character state from the release snapshot. Subsequent changes in that separate effort are excluded. The active project's version metadata was left alone. Use the version directory to reproduce this handoff.
