# Orange · studio, market and park

## Final walkthrough

All three sites are in the native Godot world. These are in-game photos. Each location has a fixed parcel, with local +Z facing the road. Survey targets are QA waypoints and add no gameplay marker.

| Stop | Approach | Details along the route |
| --- | --- | --- |
| Marion Knott Studios, north at (−52, 0, −167) | [Cypress](previews/world/orange/Dodge-Cypress.jpg) · [Palm](previews/world/orange/Dodge-Palm.jpg) · [Roof layout](previews/world/orange/Dodge-aerial.jpg) | [Lobby](previews/world/orange/dodge-lobby.jpg) · [Folino](previews/world/orange/dodge-Folino.jpg) · [Foley](previews/world/orange/dodge-Foley.jpg) · [Lighting demo](previews/world/orange/dodge-class.jpg) · [Submissions](previews/world/orange/dodge-submissions.jpg) |
| Citrus Liquor & Market, north at (35, 0, −167) | [Parking](previews/world/orange/Market-blade.jpg) · [Window special](previews/world/orange/Market-advert.jpg) | [Cold drinks](previews/world/orange/market-soda.jpg) · [Counter](previews/world/orange/market-register.jpg) · [Bulletin board](previews/world/orange/market-community.jpg) · [Receiving exit](previews/world/orange/market-exit0.jpg) |
| Orange recreation, east at (169, 0, 0) | [Basketball](previews/world/orange/Park-wide.jpg) · [Skate plaza](previews/world/orange/Park-skate.jpg) | [Sideline](previews/world/orange/Park-benches.jpg) · [Picnic tables](previews/world/orange/park-picnic.jpg) · [714 mural](previews/world/orange/park-mural.jpg) · [Bank](previews/world/orange/park-west%20deck.jpg) |

### Review and limitations

- **Dodge.** Compare the [Cypress entrance on Street View](https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=33.7911433,-117.8563822&heading=115&pitch=12), [architect’s gallery](https://bastienarchitects.com/projects/chapman-university-marion-knott-studios-2/) and [renovated lobby](https://www.thepanthernewspaper.org/getting-settled-at-chapman/extreme-makeover-dodge-lobby-edition) with the game in the [side-by-side index](references/orange/Dodge.md#image-comparison). The 68 × 30 m lot compresses the wings and theater and puts the stair on the other side. The road layout, distance from campus and room arrangements are fictional. All exterior references stay at their sources.
- **Citrus.** Final pass added branded drinks behind gasketed cooler doors, a neon window accent, a custom citrus illustration, staining and litter along the storefront. Some product rows still repeat. The register and vending equipment are scenery.
- **Park.** The final pass added a mural, shade, planting, worn surface details, skater stickers and belongings at the tables and bleachers. The controller walks over the banks. The park has no separate skating or basketball mode. Future passes could add ambient game sounds here and a playable projection at Folino.

### Last review cycle

Owner `dodge13` carried all three parcels through the lead's round 16 review. The code is frozen. All photos in the table below use the real game camera. The earlier column preserves the lead's previous review state.

| Area | Earlier pass | Latest pass and changes |
| --- | --- | --- |
| Entrance | [Pass 9](previews/world/orange/pass-9/Dodge-Cypress.jpg) | [Curved marquee](previews/world/orange/Dodge-crown.jpg) · [Bin pair and entrance](previews/world/orange/Dodge-Cypress.jpg) · [Verge](previews/world/orange/Dodge-verge.jpg). New raised metal lettering bends to match the canopy. Raised the upper drum, varied tree widths and pulled fronds clear of lobby glass. |
| Lobby and teaching | [Lobby](previews/world/orange/pass-9/dodge-lobby.jpg) · [Writers](previews/world/orange/pass-9/dodge-writers.jpg) | [Festival queue](previews/world/orange/dodge-lobby.jpg) · [Three-act planning](previews/world/orange/dodge-storyboard.jpg) · [Script notes](previews/world/orange/dodge-screenplay.jpg) · [Grading desk](previews/world/orange/dodge-grading.jpg). Student film awards sit under the stairs. Individual study areas have their own drafts, photographs, grading sheets and props. |
| Stages and post | [Set](previews/world/orange/pass-9/dodge-set.jpg) · [Cove](previews/world/orange/pass-9/dodge-chroma.jpg) · [Edit](previews/world/orange/pass-9/dodge-edit%20A.jpg) | [Sunset flat](previews/world/orange/dodge-set.jpg) · [Chroma shoot](previews/world/orange/dodge-chroma.jpg) · [Lens inventory](previews/world/orange/dodge-lenses.jpg) · [Edit lab](previews/world/orange/dodge-assembly.jpg). Corrected the green cove panel slopes. A practical amber window, boom and suspended miniature identify two separate shoots. The workstations show grading, cutting and titles. |
| Back of house | [Service door](previews/world/orange/pass-9/Dodge-service.jpg) | [Studio entrance](previews/world/orange/Dodge-return.jpg) · [Rear aisle](previews/world/orange/dodge-rear%20walk.jpg) · [Bike rack](previews/world/orange/dodge-Palm%20racks.jpg). Added door canopy stays, rain leaders, meters and condenser pads. The long rear wall could use more evidence of a crew loading or packing out. |
| Market | [Stock](previews/world/orange/pass-9/market-stock.jpg) | [Morning shipment](previews/world/orange/market-stock.jpg) · [Bottle returns](previews/world/orange/market-returns.jpg) · [Apron](previews/world/orange/Market-dock.jpg). Replaced the repeated box piles with pallet loads, crates and staff reminders. The paired staff door leaves keep the center of the stock room clear. |
| Park | [Transition](previews/world/orange/pass-9/park-transition.jpg) | [Practice cart](previews/world/orange/park-practice.jpg) · [Wheel marks](previews/world/orange/park-transition.jpg). Introduced Saturday pickup games on the schedule and paired wear lines on each curved surface. |

### Verification

On Godot 4.5.1, the native Metal Forward+ walk on Apple M2 Pro used seed 714283. A second [headless walk](previews/world/orange/qa/verified.log) used 130152. Each run reached all 53 survey targets in 11,618 controller steps with zero traversal failures. Dodge passed 28/28 points, including a separate route around the service lane, Citrus 12/12, and the park 13/13. All 15 doors registered crossings and all five stair runs registered travel in both directions. The parking paths thread between cars. The park has no doors. Some of the survey points are outdoor views or prop checks within a room.

An earlier full-world walk with seed 130152 intermittently lost gallery floor contact by the edit door. We reproduced it with a trace and isolated all five upper floor shapes on a dedicated static body while keeping the slabs in place. The gallery passed the repeated full-world walk. [Three rebuild tests](previews/world/orange/qa/rebuild.log) verified the old body was freed and each replacement carried five shapes. The scene now retires its separate static bodies on rebuild.

Run from the project folder with the Godot executable on the path. The native run saves the controller photos in `previews/world/walks/orange`. The high and angled exterior shots in this report are additional cameras set in the same game world.

```sh
godot --path game --fixed-fps 60 --script ../tools/world/walk.gd --quit-after 3000 -- dodge,market,park orange 714283 walk
godot --path game --headless --fixed-fps 60 --script ../tools/world/walk.gd --quit-after 3000 -- dodge,market,park - 130152 walk
```

### Rendering cost

These are full-frame Godot RenderingServer counters on the same isolated project, with the same seed 345123, camera positions, 60° field of view, 1280 × 720 resolution and HUD hidden. [Earlier output](previews/world/orange/qa/profile-before.log) uses the pass 9 versions of these three sites. [Current output](previews/world/orange/qa/profile-final.log) uses the frozen versions. The counts include the rest of the visible world and vary with camera position. The fixed simulation rate cannot establish playable frame rate.

| View | Draw calls before → after | Primitives before → after |
| --- | --- | --- |
| Cypress entrance | 390 → 395 | 909,470 → 909,178 |
| Studio flat | 131 → 136 | 623,692 → 651,474 |
| Market front | 329 → 334 | 695,138 → 621,670 |
| Market interior | 172 → 178 | 578,106 → 518,424 |
| Skate park | 198 → 199 | 804,358 → 800,210 |

Small merchandise, piping and trim now share dedicated distance-limited batches that skip shadow rendering. Bottles and fittings reuse the city's eight-sided cylinder. Larger architecture and furniture retain shadows. The studio added around 4.5% more submitted primitives. There is room to split the next interiors by wing so the unused stages can leave the draw list.

## First reviews

These early counts and next steps are kept for comparison. Shared code for paving, exterior fixtures and doors lives in `game/world/orange_site.gd`.

| Address | Round | Interior and access | Evidence | Next check |
| --- | --- | --- | --- | --- |
| Marion Knott Studios | 1, reviewed by lead | 14/14 survey targets, 12/12 doors, 2 stairs up and down, exits at both ends. | [Exterior](previews/world/orange/dodge-01/Dodge-Cypress.jpg), [lobby](previews/world/orange/dodge-01/dodge-lobby.jpg), [production set](previews/world/orange/dodge-01/dodge-set.jpg), [Folino](previews/world/orange/dodge-01/dodge-Folino.jpg), [sources](references/orange/Dodge.md) | Improve tower sign, apron, marquee, specialize editing B, teaching board, darken dailies. |
| Citrus Liquor & Market | 1, submitted | 7/7 survey targets, 3/3 doors, public entrance to rear receiving, 4 double-sided aisles. | [Front](previews/world/orange/market-01/Market-Cypress.jpg), [snacks](previews/world/orange/market-01/market-snacks.jpg), [coolers](previews/world/orange/market-01/market-coolers.jpg) | Vary package shapes, fix register occlusion, supply real fixtures for window offers, inspect with cars. |

## Review log

1. Surveyed the building from satellite and street views, then checked the architect's gallery against the later campus newspaper lobby photo. The game uses the newer marquee and red carpet with the older double-height lobby and steel rail. The stair is straightened, on the right from the main door, so it fits a playable upper wing with a clear theater aisle. The [research notes](references/orange/Dodge.md) explain the scale reduction and fictional rooms. The market is an original design inspired by Southern California citrus growers and the 714 area code.
2. First integrated walk exposed a frame reset after a courtyard bench helper. Rebuilt that bench directly in the lot. The second native walk passed both Dodge approaches, theater, two studio spaces, lounge, teaching and equipment areas, editing and faculty rooms, both flights and the upper wing. Exterior comparison showed a too-tall blade legend, broken marquee line and paving over the radial red carpet. The lead confirmed the issues and requested more recognizable teaching and audio spaces.
3. The market's first complete native walk passed immediately. Inspection showed a monitor stand obscuring the display and chips that looked like boxes. Coolers need stronger reflections. The side sign loses contrast obliquely. All screenshots here are game renders, with the initial two sets captured before the vehicle integration.

## Testing and cost

The first tests ran in an isolated copy on a fixed seed. Run Godot with `--path game --fixed-fps 60 --script ../tools/world/walk.gd --quit-after 3000 -- dodge,market orange` from the project folder to capture new first-person waypoints. This steers the actual player collider, starting outside. A separate check in the temporary copy counted each crossing of an open door's local Z plane within half of its width and 0.38 m of its floor. The first combined result was 4,958 controller updates, 21/21 waypoints, 15/15 crossings, 0 failures.

The first passes used 2,501 interior instances at Dodge and 2,587 at Citrus. These are shared batches with per-fixture collision instead of individual product colliders. The isolated map's physics shape count rose from 1,172 to 1,603 when Dodge was enabled and to 1,707 with Citrus. These counts are for this specific baseline. Check door nodes, larger-site draw distances, glass panels and local lighting on the final map before comparing frame rates.

## Subsequent passes

- **Dodge, lead reviews 5 and 6.** [Cypress approach](previews/world/orange/Dodge-Cypress.jpg), [newer lobby](previews/world/orange/dodge-lobby.jpg), [Foley booth](previews/world/orange/dodge-Foley.jpg), [rough cut](previews/world/orange/dodge-dailies.jpg), [festival](previews/world/orange/dodge-submissions.jpg). Improved tower lettering, fascia, clear glass, pots, steps, carpet and wayfinding. Replaced the duplicate edit room with acoustic treatment, mixing console, boom mic and sound waveform. The lighting classroom includes a demonstration rig, and a student project about parking ties the lobby to the screening room and the market corkboard. [Photo comparisons and scale limitations](references/orange/Dodge.md#image-comparison). Fixed at (−52, 0, −167), on the north perimeter, with invented road relationships.
- **Citrus, lead reviews 3 and 6.** [With cars](previews/world/orange/Market-Cypress.jpg), [new register](previews/world/orange/market-register.jpg), [campus notices](previews/world/orange/market-community.jpg), [fountain](previews/world/orange/market-fountain.jpg), [unobstructed receiving](previews/world/orange/market-exit0.jpg). Split a remaining strip of wall trim across the receiving doorway. Added till display, receipts, an ATM and soda fountain, a glass freezer pane, varied goods, box straps, a dolly and tear-off tabs. Fixed at (35, 0, −167). The till, ATM and food are environmental props.
- **Orange recreation, dodge13, lead review 8.** Outdoor zone at (169, 0, 0), facing toward the road. A full court and half court, shaded bleachers, central picnic area, a skate plaza, two curved banks, coping, stairs, rails and manual pads. [Orange's Grijalva skatepark design brief](https://cityoforange.legistar.com/ViewReport.ashx?GID=789&GUID=55B2F592-133E-42A5-A3CC-2408423FBCDE&ID=6759216&M=R&N=Text&Title=Legislation+Text#page=2) informed the features. This is an original public park. The bank shapes use their actual vertices for collision. The existing player can traverse them. Skateboards and basketballs are scenery. [Initial court](previews/world/orange/park-01/park-court.jpg), [transitions](previews/world/orange/park-01/park-west%20deck.jpg) and [street course](previews/world/orange/park-01/park-funbox.jpg). The lead identified spare tables and the exposed rear edge.
- **Access and vehicle checks.** The combined native walk passed 33/33 viewpoints, 15/15 door crossings, 5/5 staircases in both directions, and 9,771 controller updates. The two added outdoor lanes weave around parked vehicles and between parking stops. The park walk enters from the court, climbs and descends both bleachers, crosses the shaded picnic area, enters the west deck, transitions to the east deck, rides over the funbox on foot, goes up and down the stairs, then up the left bank and down the right bank to the street. Earlier test paths deliberately revealed where a direct line would hit wheel stops and the center rail. Subsequent paths follow the visible gaps. For this pass add park to the comma-separated walk filter. The park is a survey address and has no building or minimap marker.
