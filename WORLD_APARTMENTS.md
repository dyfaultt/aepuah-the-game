# Chapman residences and Plaza shops

## Current handoff

**Four buildings, 62 camera checkpoints, 18 working doors and seven stair flights.** The separate rear parking routes add four more checkpoints for a total of 66 in free walk. Each of the four playable characters entered and exited all four buildings in the same map and one alternate layout. The tests crossed every registered door and climbed and descended every registered flight. No route failed in the eight final runs.

| Building | Street view | Interior highlights | Final route |
| --- | --- | --- | --- |
| Chapman Grand | [Front](previews/world/apartments/front4/grand-street.jpg) · [Corner](previews/world/apartments/front4/grand-corner.jpg) · [Rear](previews/world/apartments/front4/grand-rear.jpg) | [Jackson's Shithole](previews/world/apartments/pass4/grand-Unit%20201.jpg) · [Sink](previews/world/apartments/pass4/grand-Dish%20pile.jpg) · [Bedroom](previews/world/apartments/pass4/grand-Gamers%20bed.jpg) · [Pool room](previews/world/apartments/pass4/grand-The%20lookout.jpg) | 4 floors, 24 checkpoints, 7 doors |
| Chapman Court | [Front](previews/world/apartments/front4/court-street.jpg) · [Corner](previews/world/apartments/front4/court-corner.jpg) · [Rear](previews/world/apartments/front4/court-rear.jpg) | [Tea counter](previews/world/apartments/pass4/court-Counter%20seats.jpg) · [Ceramics](previews/world/apartments/pass4/court-Kiln.jpg) · [Recital](previews/world/apartments/pass4/court-Performance.jpg) · [Seed exchange](previews/world/apartments/pass4/court-Seed%20exchange.jpg) | 5 floors, 20 checkpoints, 6 doors |
| Orchard Antique Mall | [Front](previews/world/apartments/front4/antiques-plaza.jpg) · [Windows](previews/world/apartments/front4/antiques-windows.jpg) | [Clocks](previews/world/apartments/shops3/antiques-Clock%20booth.jpg) · [Records](previews/world/apartments/shops3/antiques-Vinyl.jpg) · [Gramophone](previews/world/apartments/shops3/antiques-Gramophone.jpg) | 1 floor, 10 checkpoints, 2 doors |
| Citrus Soda Fountain | [Front](previews/world/apartments/front4/soda-plaza.jpg) · [Both shops](previews/world/apartments/front4/soda-pair.jpg) | [Milkshakes](previews/world/apartments/shops3/soda-Lunch%20rush.jpg) · [Booths](previews/world/apartments/shops3/soda-Cherry%20booths.jpg) · [Jukebox](previews/world/apartments/shops3/soda-Hits%2045.jpg) | 1 floor, 8 checkpoints, 3 doors |

The apartment team designed both stores as fictional additions. Placement is compressed for the game. The façades use procedural geometry without image billboards. The street views show the integrated map on the same seed used for the walking captures. Doorways and interiors are part of the game world. Only the close-up camera for screenshots is detached.

## Original audit

Owner **apartments13**. Grand occupies 22.6 × 10.4 m over four stories. Court occupies 23 × 10.02 m over five. At baseline both were solid cuboids with opaque glass plates. Ground-level entrances, windows, and balconies suggested living spaces that did not exist. The low stone bands on Court and the stepped floor band on Grand were full-depth boxes. They would intersect anyone walking through otherwise hollow rooms.

[Grand before](previews/world/apartments/before/chapman_grand-1.jpg) · [Court before](previews/world/apartments/before/chapman_court-1.jpg)

## Round one

| Site | Inspected references | Keep | Repair and test |
| --- | --- | --- | --- |
| Grand | [Housing photo](references/chapman_grand/exterior-1.jpg) | Dark cladding returns, white casements, offset canopy, clipped hedges and repeated balcony baskets | Glazed front door, public lobby, three stair flights, apartment entries, rooms and windows. Keep the right-hand lobby on the approach axis. |
| Court | [Dusk reference](references/chapman_court/exterior.jpeg) | Brick tower, cypress trees, finials, arch and iron balcony rails | Open the arch without losing its fanlight, four stair flights and colorful communal rooms. Exterior towers should retain their day and dusk silhouette. |

The game compresses the campuses. Interior plans and residents are fictional. Jackson’s apartment uses the west wing of Grand’s first upper floor. The bathroom and both bedrooms open off an east-west entrance hall. A short media wall screens the seating area without closing off the hall. The main route must stay clear even when the surfaces and corners are buried in trash. The stair cores use stacked flights with a full landing and side passage on each level.

## First in-game review

| Site | Continuous player route | Evidence | Findings and next pass |
| --- | --- | --- | --- |
| Grand | All 19 checkpoints, 7 doors, 3 flights, 90 legs and 4,352 simulation steps. Returned to the street. | [Front entrance](previews/world/apartments/pass1/grand-porch0.jpg) · [Kitchen](previews/world/apartments/pass1/grand-Expired%20kitchen.jpg) · [Stairs](previews/world/apartments/pass1/grand-Landing%203.jpg) · [Bedroom](previews/world/apartments/pass1/grand-Respawn%20room.jpg) | A sofa caught a shoulder in the fourth-floor aisle in the initial headless run. Moved it, aligned the rug and screen, then passed. Reviewer independently walked the building. The kitchen needs rougher finishes, less orderly piles and a stronger sense of neglect. Add blinds, directional signs and a second bedroom joke. |
| Court | All 19 checkpoints, 6 doors, 4 flights, 89 legs and 4,728 simulation steps. Returned to the street. | [Tea arcade](previews/world/apartments/pass1/court-Tea%20arcade.jpg) · [Recital](previews/world/apartments/pass1/court-Keyboard.jpg) | The 2.61 m story height needs extra attention around stair landings and fixtures. |

The first Grand capture revealed jacaranda branches occupying two stair flights and much of a bedroom. The two trees at each address now grow along the property line with narrow crowns. Shared material batches contain 3,785 interior parts in Grand and 2,977 at Court. These counts cover the entire towers. They warrant a frame-time check on low-end devices. No physics nodes were added for individual food scraps, flies, dishes, decorative tiles or piano keys.

The entry halls, central stair core and footprint are derived from the existing exterior. The upper floors are fictional. Grand has a reception desk, resident mailboxes, laundry, Jackson's complete 201 apartment, a recording loft and a billiards apartment. Court has a tea arcade, a ceramics studio and bedroom, a recital room and dressing area, a two-bed suite and an orchard where residents share seeds.

## Second in-game review

The 24 Grand checkpoints and 19 Court checkpoints all passed in continuous walks. Grand now uses one extra nearby MultiMesh for Jackson's dirt, grime and grease. Its shader reuses the city's patina. Visible surfaces carry weathering without hundreds of individual materials, texture loads or extra collision bodies. The tower centers, roof planes and entrances stayed in place.

| Area | What changed | Next criticism |
| --- | --- | --- |
| [Grand 201](previews/world/apartments/pass2/grand-Unit%20201.jpg) | [Stained sink](previews/world/apartments/pass2/grand-Dish%20pile.jpg), [odorous leftovers](previews/world/apartments/pass2/grand-Expired%20kitchen.jpg), [tape collector](previews/world/apartments/pass2/grand-World%20tour.jpg), [mildew](previews/world/apartments/pass2/grand-Mildew%20bath.jpg). The bedroom reveals a small tour that sold one ticket. | Improve the shadows under the trash. Rumple the bedding and hang laundry. |
| [Grand stair](previews/world/apartments/pass2/grand-Landing%203.jpg) | Assigned a color, a floor number, a wall map, signs, inlays, posters and a corner prop to each landing. Protected the side of the downhill opening at intermediate floors. | Watch the camera on the shorter risers with tall characters. |
| [Court reception](previews/world/apartments/pass2/court-Orange%20desk.jpg) | Reset the decorative mosaic into the reception desk, covered the entry floor and strengthened the visual distinction between landings. | Improve café seating. |
| [Court upper levels](previews/world/apartments/pass2/court-Kiln.jpg) | Added [recital advertisements](previews/world/apartments/pass2/court-Dressing%20room.jpg), instrument cases, art, numbered glazes, cabinets, towels and toiletries. | [Casa bath](previews/world/apartments/pass2/court-Casa%20bath.jpg) needs window privacy and laundry. |

Parent walks independently passed both addresses again. The first clone emitted GPU errors for the pre-existing clothing shader. They were absent from the later full-world clone. Both walkthroughs use the main game's controller, front-door triggers, active collision and environment. They do not prove every possible jump into a furnished corner is recoverable.

## Plaza pair · follow-up assignment

Two new independent businesses face the Plaza sidewalk in the southern district. They are fictional, draw on Old Towne architecture and do not add markers to the HUD. The antiques booths draw on [Orange Circle Antique Mall](https://orangecircleantiquemall.com/pages/visit.html) and the multi-dealer format. The soda fountain's old pharmacy cabinet, wood, counter, tile and printed advertising draw on [Orange Plaza Review](https://orangereview.com/article/470/watsons-soda-fountain-cafe) and the [Los Angeles Times retrospective](https://www.latimes.com/archives/la-xpm-1989-07-01-li-2450-story.html). Watson's [closed in 2022](https://www.latimes.com/socal/daily-pilot/entertainment/story/2022-07-27/watsons-soda-fountain-cafe-closes-in-old-towne-orange). The new name marks an invented shop. The Library of Congress [archive entry](https://www.loc.gov/pictures/collection/highsm/item/2013633274/) identified a historic photograph but its image endpoint was unavailable in this environment.

## Earlier review

**Grand, third pass.** The reviewer asked for a stronger sense of contact beneath loose debris, more bedding and a clothesline. The weathering pass now includes contact shading under cans, bottles, takeout, bins and trash bags. Jerseys cross a bedroom window above the twisted comforter. The routes reached the long living room, the sink, both bedrooms, bathroom vanity and apartment threshold. [First bedroom](previews/world/apartments/pass1/grand-Respawn%20room.jpg) · [Latest bedroom](previews/world/apartments/pass3/grand-Gamers%20bed.jpg) · [Living room](previews/world/apartments/pass3/grand-Couch%20surf.jpg)

**Court, third pass.** The west arcade gained brass-footed counter seats. A blind covers the bathroom window and a hamper sits by the towels. A full-town test found that approaching the lobby sofa from the west could catch a shoulder. Moved the sofa 0.508 m toward the back and shifted the planter. Confirmed the fix in the full-town walk and the final focused runs. [Bathroom](previews/world/apartments/pass3/court-Casa%20bath.jpg) · [Lobby](previews/world/apartments/pass3/court-Orange%20desk.jpg)

**Antiques, second pass.** The initial orderly rows of clocks and bookshelves needed dealer character. Added a leaning clock with clearance slips, valve radios, stacked luggage, a gramophone and overlapping gilt frames. The new clock first blocked a through aisle. Widened the gap and repeated the controller walk from the street through all booths, into the repair area and back. [Before](previews/world/apartments/shops1/antiques-Clock%20booth.jpg) · [After](previews/world/apartments/shops2/antiques-Clock%20booth.jpg)

**Soda fountain, second pass.** Added checker strips, wall menus, tipped glasses, cherries, dirty plates, outdoor tables and a continuous sidewalk apron. Raised the pharmacy board above the fridge. The route passes through both back doors and visits the customer and server sides of the counter. [Before](previews/world/apartments/shops1/soda-Till.jpg) · [After](previews/world/apartments/shops2/soda-Till.jpg)

The lead reviewer independently revisited the residences, then both shops. The first three rounds on the residences and two rounds on the stores each concluded with inspection, criticism and another work assignment or test.

## Final visual review

The next inspection brought the game camera into the corners behind the furniture, looked along the narrow service aisles and checked the shop façades after dusk. These captures use the game’s geometry and lights. The original compositions are in [audit4-before](previews/world/apartments/audit4-before). Their replacements and five extra views are in [audit4-after](previews/world/apartments/audit4-after). The [apartment](previews/world/apartments/verification/towers4.log) and [shop](previews/world/apartments/verification/shops3.log) walkthroughs reached every checkpoint again. The lead reviewer walked the rooms again and approved these passes.

### Chapman Grand, fourth pass

The first two quilt tests looked like the same blanket twice. Jackson now has a dirty blue plaid comforter in one room and orange fleece rolled back at the corner in the other. Pinched pillow centers, wrinkled undersides, piles of laundry, stained window jambs and a sink with a grease line help the apartment tell its story. The upper floors looked too similar to neighboring buildings, especially the wall pictures. The music space now has a guitar, records in metal frames, a sleeve cabinet and pinned film prints. The lead reviewer suggested the frames after an earlier version appeared to have albums taped directly to the wall.

[Before bedding](previews/world/apartments/audit4-before/grand-bed%20B.jpg) · [Plaid](previews/world/apartments/audit4-after/grand-bed%20A.jpg) · [Rolled fleece](previews/world/apartments/audit4-after/grand-bed%20B.jpg) · [Vinyl library](previews/world/apartments/audit4-after/grand-vinyl%20library.jpg) · [Guitar](previews/world/apartments/audit4-after/grand-guitar.jpg) · [Desk](previews/world/apartments/audit4-after/grand-music%20desk.jpg)

### Chapman Court, fourth pass

Shared artwork and hard-edged seating made the dressing area, ceramics room and residence hard to tell apart. Custom masks, patterned plates, curved pots, a working artist’s easel and a small trellis are part of the architecture now. The apartment has its own pair of quilts, and the tea arcade has citrus tile and hanging lights.

[Before ceramics](previews/world/apartments/audit4-before/court-pottery.jpg) · [Wheel room](previews/world/apartments/audit4-after/court-pottery.jpg) · [Masks](previews/world/apartments/audit4-after/court-masks.jpg) · [Upper beds](previews/world/apartments/audit4-after/court-residence.jpg) · [Garden](previews/world/apartments/audit4-after/court-garden.jpg)

### Orchard Antique Mall, third pass

The service wall and backs of the stalls were nearly blank, the restoration benches were interchangeable and the two shops had the same silhouette. The mall now has a deep green canvas shade with brass eyelets, hanging stays, downlights and service windows. Inside, artwork changes by dealer. A row of box cameras sits next to the till. The watchmaker has work lights, parts drawers, loosely assembled gears and a set of hanging tools.

[Before repairs](previews/world/apartments/audit4-before/antiques-restoration.jpg) · [Repair benches](previews/world/apartments/audit4-after/antiques-restoration.jpg) · [Box cameras](previews/world/apartments/shops3/antiques-Appraisal.jpg) · [Wall art](previews/world/apartments/shops3/antiques-Vintage%20den.jpg) · [Dusk](previews/world/apartments/audit4-after/antiques-dusk.jpg)

### Citrus Soda Fountain, third pass

The booths used ordinary living-room sofas, and neither the pantry nor the service lane gave a strong impression of a working restaurant. The diner now has buttoned two-tone banquettes with chrome rails, order slips, mixers, prep stations, copper pans, dark server mats and citrus cut for the next batch. Outside, curved striped awnings face the sidewalk. Both shops have new high windows over the work areas, cast metal utility equipment and citrus medallions along the back lane.

[Before booths](previews/world/apartments/audit4-before/soda-lunch.jpg) · [Banquettes](previews/world/apartments/audit4-after/soda-lunch.jpg) · [Prep tables](previews/world/apartments/audit4-after/soda-pantry.jpg) · [Service side](previews/world/apartments/audit4-after/soda-server.jpg) · [Before rear](previews/world/apartments/audit4-before/soda-alley.jpg) · [Service lane](previews/world/apartments/audit4-after/soda-alley.jpg)

### Materials and cost controls

The fabric builder stores the five clean bed variants as packed vertex arrays. A site uses one mesh for all its upholstery, pillows, covers and curtains, with a 31 m display range and 3 m margin. The dirt and fabric shaders share the town’s existing weathering texture. Small details share the room batches. Dishware, records, lamp switches and paper slips do not create physics bodies. A single collision box represents each diner bench. The final room batches reported 4,833 parts at Grand, 4,949 at Court, 2,444 at the mall and 2,094 at the soda fountain. Those counts describe interior instances, excluding the shells, cloth surfaces and glass.

## Verification and cost

The project was copied into isolated test directories on macOS. The walk harness drove the real player controller at 60 simulation steps per second, with one placement per route at its outside start. The storefront and apartment poses are actual game captures with HUD and fighter meshes hidden for visibility. The character tests used copies of the walk harness with its player selection changed and printed for confirmation. Earlier clones caught work in progress in Braeden and park scripts, and a shop paint pass briefly had an ambiguous variable type. The tests linked here used the corrected scripts. One additional [free walk](previews/world/apartments/verification/v4-free.log) includes two parking checks at each tower. Both use an independent start in the rear fire lane.

| Player | Standard map 2841031568 | Alternate input seed | Alternate generated map |
| --- | --- | --- | --- |
| Dylan J | [Pass](previews/world/apartments/verification/v4-fixed-0.log) | 539294 | [3342247812](previews/world/apartments/verification/v4-alternate-0.log) |
| Iggy | [Pass](previews/world/apartments/verification/v4-fixed-1.log) | 539868 | [135752632](previews/world/apartments/verification/v4-alternate-1.log) |
| Braeden | [Pass](previews/world/apartments/verification/v4-fixed-2.log) | 540442 | [122274201](previews/world/apartments/verification/v4-alternate-2.log) |
| Dylan M | [Pass](previews/world/apartments/verification/v4-fixed-3.log) | 541016 | [4223919820](previews/world/apartments/verification/v4-alternate-3.log) |

Godot 4.5.1, Metal, Apple M2 Pro. Counts from [fixed camera views](previews/world/apartments/verification/v4-frame-counts.log) after three render frames per view, at a measured viewport of 1014 × 571. They include everything the renderer submitted for the view, including the rest of town. They do not measure play FPS or isolate a single building.

| View | Draw calls | Primitives |
| --- | ---: | ---: |
| Grand kitchen | 376 | 1,064,050 |
| Court recital | 1,110 | 2,565,546 |
| Antique record stall | 205 | 531,440 |
| Soda counter | 281 | 829,172 |
| Both storefronts from across the street | 189 | 492,180 |

**Remaining work.** Profile Court's recital camera first. Investigate culling behind the stage and between stories, then check window displays at the interior visibility cutoff. Diner seat backs and pastry shelves are still a bit spotless. Add small wear marks near the end seats and pastry crumbs on the back bar in a future pass. The current walking tests cover the authored routes. They do not exhaust every collision edge, rooftop jump or camera position. Decorative rails, balconies, cabinets and drawers do not imply secondary entrances or interactive storage.
